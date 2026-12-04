# Performa: Tuning Runner & Sesi XFCE

Dokumen ini menjelaskan keputusan **performance-first** di repo ini: apa yang
diubah, mengapa, cara memverifikasi, dan cara mengembalikannya. Semua tuning
diterapkan **saat build / awal sesi**, tanpa mengorbankan koneksi Chrome Remote
Desktop (CRD).

> Runner GitHub-hosted bersifat **ephemeral**: seluruh pengaturan hilang setelah
> job selesai. Tuning hanya hidup selama sesi (maks. 6 jam).

---

## 1. Ringkasan target

| Metrik | Target desain | Cara baca |
|---|---|---|
| CPU idle proses sesi | ~0% | `ps -u runner -o pid,pcpu,pmem,comm --sort=-pcpu \| head` |
| RAM terpakai (baseline) | < ~1.5 GB | `free -m` |
| Daemon non-esensial | tidak ada | `pgrep -a -f 'gvfsd\|light-locker\|xfce4-power-manager\|xfce4-screensaver'` |
| Compositor | off | `xfconf-query -c xfwm4 -p /general/use_compositing` |

Angka aktual **dicetak otomatis** oleh step *Verify Installation* ke log dan
**Job Summary** setiap run (bagian “📊 Baseline performa sesi XFCE”), jadi
baseline selalu bisa diaudit dari run yang sedang berjalan.

---

## 2. Kapan tuning dijalankan

| Step | Skrip | Isi |
|---|---|---|
| System Performance Tuning | `scripts/xfce/02-system-performance-tuning.sh` | sysctl + `irqbalance` |
| Configure XFCE Performance | `scripts/xfce/12-configure-xfce-performance.sh` | compositor off, vsync off, event sounds off |
| Configure Dark Theme (vanilla) | `scripts/xfce/14-configure-dark-theme.sh` | tema gelap tanpa unduhan |
| Verify Installation | `scripts/xfce/17-verify-installation.sh` | baseline RAM/CPU/daemon |

`Prepare System` sudah menjalankan `apt-get update`, jadi `irqbalance` tidak
perlu update indeks sendiri (hemat ±10–20 detik). Tuning berjalan **sebelum**
desktop dipakai, sehingga seluruh sesi memakai pengaturan yang sama.

---

## 3. sysctl

| Parameter | Nilai | Alasan |
|---|---:|---|
| `vm.swappiness` | 10 | Turun dari 60. Pertahankan halaman di RAM; kurangi jeda swap selama RAM masih cukup. |
| `vm.vfs_cache_pressure` | 50 | Turun dari 100. Cache direktori/inode dipertahankan lebih lama. |
| `vm.dirty_background_ratio` | 5 | Turun dari 10. Flush latar dimulai lebih awal. |
| `vm.dirty_ratio` | 10 | Turun dari 20. Kurangi lonjakan I/O sinkron. |
| `vm.dirty_writeback_centisecs` | 300 | 5 s → 3 s. Penulisan periodik lebih merata. |
| `vm.dirty_expire_centisecs` | 2000 | 30 s → 20 s. Halaman kotor kedaluwarsa lebih cepat. |
| `vm.watermark_scale_factor` | 5 | Turun dari 10. Reclaim lebih responsif. |
| `net.core.netdev_max_backlog` | 2000 | Naik dari 1000. Tahan lonjakan paket (WebRTC/streaming CRD). |

Semua diterapkan **live** (`sysctl -w`) — tanpa restart, aman untuk proses CRD.

---

## 4. irqbalance

`irqbalance` menyebar interupsi (jaringan, disk) ke keempat vCPU supaya satu
core tidak kebanjiran interupsi. **Best-effort**: bila paket gagal dipasang,
build lanjut dan sesi tetap jalan.

```bash
sudo systemctl enable --now irqbalance
```

---

## 5. Minimalisasi daemon

Paket XFCE yang dipasang sengaja **minimal** (`xfce4`, `xfce4-terminal`,
`thunar`, Whisker Menu, pulseaudio plugin, `dbus-x11`, `xdg-user-dirs`,
`x11-xserver-utils`, `adwaita-icon-theme`). Yang **tidak** dipasang / dipurge:

| Komponen | Alasan | Pengganti |
|---|---|---|
| `xfce4-goodies` | Menarik banyak plugin/daemon | — |
| `xfce4-power-manager` | Tidak relevan di VM; daemon idle | — |
| `xfce4-screensaver`, `light-locker` | Daemon idle + bisa mengunci sesi | `xset s off -dpms s noblank` |
| `gvfs-daemons/backends/fuse` | `gvfsd*` hanya untuk trash/network Thunar | Thunar tetap jalan (tanpa trash) |
| `network-manager-gnome` (`nm-applet`) | Tray applet, tidak perlu di VM | — |

Efek samping yang disengaja: **trash & network browsing di Thunar nonaktif**,
tidak ada screensaver/lock. Lihat [troubleshooting](troubleshooting.md) untuk
mengaktifkan kembali bila perlu.

---

## 6. Rendering & compositor

Sesi CRD berjalan di Xorg driver `dummy` **tanpa GPU** (software rendering
llvmpipe). Karena itu:

- `LIBGL_ALWAYS_SOFTWARE=1` dan `vblank_mode=0` di
  `~/.chrome-remote-desktop-session`;
- **compositor xfwm4 OFF** (`/general/use_compositing=false`) — tanpa bayangan,
  transparansi, atau transisi; repaint paling tipis;
- event/input sounds OFF (tidak ada daemon suara yang sibuk);
- tema **vanilla dark** (`Adwaita-dark`, fallback `Greybird-dark`/`Xfce-dark`),
  ikon/kursor default — **tanpa unduhan tema** (hemat waktu build & RAM).

Aktifkan kembali compositor (tampilan lebih “hidup”, sedikit lebih berat):

```bash
xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s true
xfconf-query -c xfwm4 -p /general/vblank_mode -n -t int -s 1
```

---

## 7. Resolusi 1024x768

Mode native driver `dummy` adalah `1024x768`; dipilih agar resolusi **tidak
berubah saat sesi di-reload**. `set-resolution.sh` (autostart) mengulang
`xrandr` setelah sesi siap, dengan retry karena Xorg bisa belum siap saat
`~/.chrome-remote-desktop-session` dieksekusi. Ubah sementara lewat
**Settings → Display**.

---

## 8. apt: mirror cepat & upgrade beranggaran

Akar masalah run 47279690119: `apt-get upgrade` 12 menit karena mirror default
lambat. Perbaikan di `scripts/xfce/01-prepare-system.sh`:

1. **Probe paralel 6 mirror resmi Ubuntu** (file kecil `dists/noble/Release`,
   `curl -4 --connect-timeout 4 --max-time 8`). Total ±4 detik; dipilih yang
   tercepat.
2. Sumber apt ditulis ulang (deb822 `URIs:` + format `deb` legacy), lalu
   **divalidasi** dengan `apt-get update`; gagal → **rollback** ke konfigurasi
   semula (repo tidak pernah ditinggal rusak).
3. **Upgrade dua fase**: unduh dengan batas `UPGRADE_DL_BUDGET` (default 300 s);
   bila lewat, full upgrade dilewati (install berikutnya tetap menarik versi
   terbaru yang dibutuhkan). Fase pasang memakai `--no-download` dari cache —
   cepat dan tidak mungkin timeout di tengah `dpkg`.
4. `apt-daily`/`unattended-upgrades` dimatikan (tidak rebutan lock dpkg).
5. `99-speed.conf`: `Retries 5`, timeout 60 s, `Queue-Mode=host`,
   `ForceIPv4`, pipeline depth 10, tanpa terjemahan indeks.

Cache `.deb` disimpan antar-run (restore/save di workflow), jadi re-run tidak
mengunduh ulang paket besar.

---

## 9. Verifikasi cepat (di dalam sesi)

```bash
# sysctl
sysctl vm.swappiness vm.vfs_cache_pressure vm.dirty_background_ratio \
       vm.dirty_ratio vm.dirty_writeback_centisecs vm.dirty_expire_centisecs \
       vm.watermark_scale_factor net.core.netdev_max_backlog
systemctl is-active irqbalance

# sesi & compositor
xfconf-query -c xfwm4 -p /general/use_compositing
xfconf-query -c xfwm4 -p /general/vblank_mode
xfconf-query -c xsettings -p /Net/ThemeName

# beban
free -m
ps -u runner -o pid,pcpu,pmem,comm --sort=-pcpu | head
pgrep -a -f 'gvfsd|light-locker|xfce4-power-manager|xfce4-screensaver' || echo "(bersih)"
```

---

## 10. Mengembalikan (revert)

Perubahan bersifat runtime — reboot/runner baru mengembalikan default. Tanpa
reboot:

```bash
sudo sysctl -w vm.swappiness=60
sudo sysctl -w vm.vfs_cache_pressure=100
sudo sysctl -w vm.dirty_background_ratio=10
sudo sysctl -w vm.dirty_ratio=20
sudo sysctl -w vm.dirty_writeback_centisecs=500
sudo sysctl -w vm.dirty_expire_centisecs=3000
sudo sysctl -w vm.watermark_scale_factor=10
sudo sysctl -w net.core.netdev_max_backlog=1000
sudo systemctl disable --now irqbalance        # opsional

xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s true
xfconf-query -c xfwm4 -p /general/vblank_mode -n -t int -s 1
xfconf-query -c xsettings -p /Net/EnableEventSounds -n -t bool -s true
xfconf-query -c xsettings -p /Net/EnableInputFeedbackSounds -n -t bool -s true
```

Memasang kembali daemon yang dipurge (mis. `sudo apt install gvfs-backends`)
juga mengembalikan fitur trash/network Thunar — dengan biaya daemon idle.

---

## 11. Batasan

- **Tanpa GPU** → semua render lewat llvmpipe; video CRD tetap lancar karena
  encoding dilakukan host CRD, tetapi animasi/transisi berat tetap mahal.
- **4 vCPU / 16 GB** — tuning bukan pengganti sumber daya.
- CPU governor (`performance`) tidak diubah: VM cloud umumnya tidak
  mengekspos `cpufreq`.
- BBR tidak diaktifkan (modul `tcp_bbr` tidak selalu tersedia); default
  `cubic` dipertahankan.
- Trade-off visual adalah **pilihan sadar**: compositor off, tanpa tema kustom,
  tanpa screensaver, tanpa trash Thunar.

Lihat juga: [FAQ](faq.md) · [Troubleshooting](troubleshooting.md).
