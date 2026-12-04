# Troubleshooting

Panduan untuk masalah yang paling sering muncul saat menjalankan
**XFCE 24.04** (desktop + Chrome Remote Desktop).

> **Jangan pernah paste** URL form (mengandung token), kode OAuth
> (`--code=...`), atau PIN Anda ke issue/log publik. Cukup potongan log yang
> relevan.
>
> **Repo private tetap disarankan.** Workflow menampilkan URL form bertoken di
> log/Job Summary. Repo publik diizinkan hanya setelah konfirmasi risiko
> (centang `confirm_public` saat *Run workflow*) — di repo publik URL terbaca
> siapa pun dan risiko pembajakan sesi **Anda yang tanggung**.

---

## 1. Workflow tidak muncul di tab Actions

**Gejala:** tab Actions kosong, atau muncul banner “Workflows aren't being run
on this repository”.

**Penyebab:** GitHub menonaktifkan workflow pada repo baru/private copy.

**Solusi:** **Settings → Actions → General → Allow all actions and reusable
workflows → Save**. Lalu refresh tab Actions.

> Catatan: tombol **Run workflow** (`workflow_dispatch`) hanya tampil setelah
> workflow ada di branch default.

> **Kalau workflow langsung berhenti dengan “Konfirmasi diperlukan”:** repo
> publik dan `confirm_public` belum dicentang saat *Run workflow*. Centang
> input itu (risiko ditanggung sendiri), atau pakai private copy.

> **Kalau berhenti cepat (detik pertama) dengan “CRD_PIN wajib di mode
> publik”:** itu validasi fail-fast — repo publik menolak PIN default `123456`
> sebelum instalasi. Buat secret `CRD_PIN` (min. 6 digit, bukan 123456) di
> **Settings → Secrets and variables → Actions**, lalu re-run.

---

## 2. URL form otorisasi tidak muncul / error tunnel

**Gejala:** step *Authorize & Register* berjalan lama, lalu `[FAIL] Tunnel
tidak bisa dibuat`, atau halaman form menampilkan error Cloudflare
**1033/502**.

**Penyebab & solusi:**

- **Tunnel sedang warm-up.** URL quick tunnel kadang butuh ±15 detik. Tunggu
  lalu refresh.
- **Rate limit Cloudflare (HTTP 429).** Quick tunnel dari IP runner bersama
  bisa dibatasi. Workflow otomatis mencoba `cloudflared` (QUIC lalu http2)
  dengan backoff, kemudian **fallback** ke `localhost.run`
  (`*.app.lhr.life`) dan `serveo.net` (`*.serveousercontent.com`). Cari baris
  `[OK] Tunnel aktif via ...` di log untuk melihat provider yang dipakai.
- **Semua provider gagal.** Jalankan ulang workflow; cache `.deb` membuat
  re-run jauh lebih cepat. Bila berulang, laporkan dengan log step tersebut.

> Jendela otorisasi **dihitung dari saat tunnel siap**, jadi percobaan
> cadangan tidak memakan jatah 30/10 menit Anda.

---

## 3. Registrasi CRD gagal / kode auth bermasalah

**Gejala:** form menampilkan “Registrasi gagal”, log memuat error OAuth.

**Penyebab:** kode `--code=...` bersifat **sekali pakai** dan cepat kedaluwarsa;
bisa juga kode sudah terpakai, atau error jaringan transien.

**Solusi:** **tidak perlu re-run** selama window masih berjalan. Buka lagi
<https://remotedesktop.google.com/headless>, ambil perintah **baru**, lalu
submit ke form yang sama. Workflow mencoba registrasi ulang otomatis (hingga
3x untuk error transien). Di repo publik, submit dibatasi 3x per run.

**Kalau format perintah ditolak:** pastikan Anda menyalin **seluruh** perintah
“Debian Linux”, termasuk `DISPLAY=` di awal dan `--redirect-url=...` di akhir.
Jangan menambahkan teks lain.

---

## 4. Workflow “READY” tapi device tidak muncul di Remote Access

**Gejala:** log menunjukkan `[OK] CHROME REMOTE DESKTOP READY`, tetapi
<https://remotedesktop.google.com/access> tidak menampilkan device `xfce`.

**Solusi:**

1. Refresh halaman (kadang butuh ±30 detik).
2. Pastikan Anda login dengan **akun Google yang sama** saat registrasi.
3. Cek service di sesi/terminal:

   ```bash
   systemctl status chrome-remote-desktop@runner
   journalctl -u chrome-remote-desktop@runner -n 100 --no-pager
   ```

4. Cek proses sesi: `pgrep -u runner -x xfce4-session` dan `pgrep -u runner -x
   xfwm4`. Watchdog keep-alive akan me-restart daemon bila sesi hilang 2 cek
   berturut-turut (interval 5 menit).
5. Device **duplikat** bisa terjadi bila dua run berjalan bersamaan — workflow
   memakai concurrency group `crd-desktop-xfce`, jadi hindari run paralel di
   repo yang sama.

---

## 5. Tidak bisa connect / PIN ditolak

**Gejala:** device muncul, tetapi koneksi gagal atau PIN salah.

**Penyebab & solusi:**

- PIN default adalah `123456` **kecuali** Anda membuat secret `CRD_PIN`.
  Secret bersifat *write-only* — kalau lupa nilainya, set nilai baru lalu
  re-run.
- Di repo publik, PIN `123456` **ditolak**; wajib secret non-default.
- Akses tetap memerlukan login akun Google pemilik registrasi **dan** PIN.
- Kalau baru saja submit kode, tunggu beberapa detik sampai registrasi selesai
  (form menampilkan status sukses).

---

## 6. Sesi putus tiba-tiba

**Gejala:** koneksi CRD terputus saat Anda bekerja.

**Penyebab umum:**

- **Menjalankan `apt upgrade` polos** → needrestart me-restart
  `chrome-remote-desktop@runner`. Gunakan `sudo safe-upgrade` (atau shortcut
  **Safe Upgrade** di Desktop).
- **Crash sesi/window manager.** Watchdog keep-alive me-restart
  `chrome-remote-desktop@runner` bila `xfce4-session`/`xfwm4` hilang 2 cek
  berturut-turut. Tunggu ±1 menit lalu reconnect.
- **Jaringan klien.** Coba reconnect dari jaringan lain.

**Ambil bukti:**

```bash
journalctl -u chrome-remote-desktop@runner -n 150 --no-pager
tail -n 50 ~/.chrome-remote-desktop-session
```

---

## 7. Sesi berakhir sendiri setelah beberapa jam

**Penyebab:** batas job GitHub-hosted **6 jam** (`timeout-minutes: 360`).
Keep-alive berhenti ±1 menit sebelum batas agar job selesai bersih.

**Solusi:** simpan pekerjaan sebelum batas; jalankan ulang workflow untuk sesi
baru. Instance **tidak** menyimpan state antar-run.

---

## 8. Resolusi layar aneh / terlalu kecil

**Penyebab:** sesi memakai driver `dummy` dengan mode native `1024x768` agar
tahan reload sesi.

**Solusi:** ubah lewat **Settings → Display** (sementara). Kalau resolusi
kembali setelah reconnect, itu memang perilaku mode native driver `dummy` —
`set-resolution.sh` (autostart) menegakkan kembali 1024x768.

Cek:

```bash
xrandr
grep -n "1024x768" ~/.chrome-remote-desktop-session
grep -n "WANT=" /usr/local/bin/set-resolution.sh
```

---

## 9. KVM / virt-manager

Workflow **tidak memasang** virt-manager/libvirt (menjaga sesi ringan), tetapi
memberi akses KVM ke user `runner` lewat udev rule dan grup `kvm`.

**Cek KVM:**

```bash
ls -l /dev/kvm
getent group kvm
```

**Pasang sendiri bila perlu:**

```bash
sudo apt install virt-manager
```

**“Permission denied” pada libvirt:** logout/login sesi desktop agar
keanggotaan grup berlaku, atau jalankan VM lewat `qemu:///session`.

---

## 10. Tema tidak berubah / tampilan berbeda dari ekspektasi

**Penyebab:** tema **vanilla dark** (`Adwaita-dark`) dipilih sengaja; ikon dan
kursor memakai default distro; **compositor off** sehingga tidak ada
bayangan/transisi.

**Solusi:**

```bash
# tema saat ini
xfconf-query -c xsettings -p /Net/ThemeName
xfconf-query -c xfwm4 -p /general/theme

# ganti tema (contoh)
xfconf-query -c xsettings -p /Net/ThemeName -s Greybird-dark

# aktifkan compositor (opsional, sedikit lebih berat)
xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s true
```

Kalau `xfconf-query` mengeluh channel tidak ada saat sesi berjalan, pastikan
`DBUS_SESSION_BUS_ADDRESS` dan `XDG_RUNTIME_DIR` mengarah ke sesi user
`runner` (step verify melakukannya otomatis).

---

## 11. Cara mengambil log untuk laporan issue

1. Buka run di tab **Actions** → pilih job → unduh **log** (menu kanan atas)
   atau buka step yang gagal.
2. Sertakan **Job Summary** (bagian baseline performa, bila ada).
3. Di dalam sesi, ambil:

   ```bash
   journalctl -u chrome-remote-desktop@runner -n 150 --no-pager
   systemctl status chrome-remote-desktop@runner --no-pager
   cat ~/.chrome-remote-desktop-session
   free -m
   ps -u runner -o pid,pcpu,pmem,comm --sort=-pcpu | head
   ```

4. **Sensor** URL form, token, kode OAuth, dan PIN sebelum menempel ke issue.

---

## 12. Re-run cepat vs. run dari nol

Workflow menyimpan cache `.deb` (restore di awal, save di akhir dengan
`if: always()`). **Re-run** memakai cache → biasanya ±5–10 menit sampai form
otorisasi. Run dari nol (cache kedaluwarsa/dihapus) bisa lebih lama.

Kalau cache terasa korup (paket gagal dipasang berulang), hapus cache lewat
**Actions → Caches** lalu jalankan ulang.

---

## 13. Khusus XFCE

### 13.1 Layar blank / hitam setelah connect

- Cek screensaver/DPMS sudah off: `xset -q` (bagian *Screen Saver* dan *DPMS*
  harus `off`).
- Cek sesi: `pgrep -u runner -x xfce4-session`; `pgrep -u runner -x xfwm4`.
- Cek service: `systemctl status chrome-remote-desktop@runner`.
- Tunggu ±1 menit (watchdog bisa me-restart), lalu reconnect. Kalau persisten,
  restart manual:

  ```bash
  sudo systemctl restart chrome-remote-desktop@runner
  ```

### 13.2 Panel XFCE hilang

```bash
xfce4-panel -r          # restart panel
# atau, di sesi:
xfce4-panel --quit; xfce4-panel &
```

### 13.3 `xfwm4` crash / jendela tanpa dekorasi

```bash
xfwm4 --replace &
```

Watchdog keep-alive juga memantau `xfwm4` dan akan me-restart sesi bila perlu.

### 13.4 Thunar tanpa trash / network

Disengaja: `gvfs` tidak dipasang (daemon minim). Pasang bila butuh:

```bash
sudo apt install gvfs-backends
```

### 13.5 Tidak ada screensaver/lock

Disengaja (`xfce4-screensaver` & `light-locker` dipurge, `xset s off -dpms s
noblank`). Jangan tinggalkan sesi terbuka tanpa pengawasan.

---

## 14. Performa tidak seperti yang diharapkan

- Sesi memakai **software rendering (llvmpipe)** — tanpa GPU. Animasi berat
  tetap mahal; compositor sengaja off.
- Cek baseline di **Job Summary** run Anda (RAM, top CPU, daemon kosong).
- Pastikan tidak ada proses liar: `ps -u runner -o pid,pcpu,pmem,comm
  --sort=-pcpu | head`.
- Untuk mengaktifkan kembali compositor/tema: lihat
  [performance.md](performance.md#10-mengembalikan-revert).
- Tuning sysctl/`irqbalance` hanya membantu I/O & distribusi interupsi; bukan
  pengganti 4 vCPU / 16 GB.

---

## 15. apt lambat / “Could not get lock” / mirror bermasalah

- Workflow **mematikan** `apt-daily`/`unattended-upgrades` dan memilih mirror
  tercepat lewat probe paralel; bila mirror terpilih gagal, konfigurasi
  di-rollback otomatis.
- Kalau di dalam sesi muncul lock:

  ```bash
  sudo systemctl stop unattended-upgrades apt-daily apt-daily-upgrade
  sudo pkill -9 -f unattended-upgr || true
  sudo dpkg --configure -a
  sudo apt-get -f install
  ```

- Untuk upgrade aman di sesi: `sudo safe-upgrade` (jangan `apt upgrade` polos).

---

## 16. Chrome Remote Desktop gagal dipasang (`libxtst6`)

**Gejala:** `apt-get install chrome-remote-desktop` gagal dengan
`libxtst6 (>= 2:1.2.5)` — terjadi karena CRD 159 menuntut versi lebih baru
daripada yang tersedia di Ubuntu 24.04 (noble: `2:1.2.3`).

**Penanganan otomatis:** step *Install Chrome Remote Desktop* mendeteksi ini,
mengambil `libxtst6` 2:1.2.5 dari **questing** (26.04) dengan path yang dicari
dinamis dari indeks `Packages`, lalu mencoba ulang. Bila `Recommends`
(mis. `pipewire`) masih menghalangi, percobaan terakhir memakai
`--no-install-recommends`.

**Catatan:** CRD 159 tidak lagi menyediakan `/usr/bin/chrome-remote-desktop`;
binary ada di `/opt/google/chrome-remote-desktop/chrome-remote-desktop`. Step
verify dan watchdog memakai path tersebut.

Bila perlu manual di sesi:

```bash
dpkg -l | grep libxtst6
/opt/google/chrome-remote-desktop/chrome-remote-desktop --version
```

---

## 17. Keep-alive & batas 6 jam

Step **Keep Alive** berjalan sampai ±6 jam, memeriksa tiap 5 menit:

- `chrome-remote-desktop@runner` aktif?
- `xfce4-session` dan `xfwm4` milik user `runner` ada?

Bila service mati, atau sesi hilang **2 cek berturut-turut**, watchdog
me-restart `chrome-remote-desktop@runner` (dengan jeda minimum antar-restart).
**Jangan cancel workflow** selama sesi dipakai — cancel = mesin mati. Pada
akhir batas, keep-alive berhenti sendiri dan job selesai.

---

Lihat juga: [README](../README.md) · [FAQ](faq.md) ·
[Performa](performance.md) · [Menambah screenshot](adding-screenshots.md).
