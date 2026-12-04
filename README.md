<p align="center">
  <img src="docs/images/banner.svg" alt="XFCE-CRD — XFCE 4.18 di Chrome Remote Desktop" width="900">
</p>

<p align="center">
  <a href="https://github.com/ArchDityaa/xfce-crd/actions/workflows/lint.yml"><img src="https://github.com/ArchDityaa/xfce-crd/actions/workflows/lint.yml/badge.svg" alt="Lint"></a>
  <a href="https://github.com/ArchDityaa/xfce-crd/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License: MIT"></a>
  <img src="https://img.shields.io/badge/runner-ubuntu--24.04-E95420.svg" alt="Runner: ubuntu-24.04">
  <img src="https://img.shields.io/badge/session-maks%206%20jam-orange.svg" alt="Session: maks 6 jam">
  <img src="https://img.shields.io/badge/desktop-XFCE%204.18-4A86CF.svg" alt="Desktop: XFCE 4.18">
  <img src="https://img.shields.io/badge/mode-performance--first-2563EB.svg" alt="Mode: performance-first">
  <img src="https://img.shields.io/badge/access-Chrome%20Remote%20Desktop-4285F4.svg" alt="Access: Chrome Remote Desktop">
  <img src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg" alt="PRs welcome">
</p>

Jalankan **desktop XFCE ringan** di cloud, gratis — cukup copy repo ini.
Akses dari browser lewat Chrome Remote Desktop — tanpa install apa pun di
komputer Anda.

> [!IMPORTANT]
> **Repo private tetap disarankan; repo publik diizinkan dengan konfirmasi
> risiko.** Workflow menampilkan URL form otorisasi yang mengandung token di
> log dan Job Summary. Di repo publik, siapa pun bisa membacanya — orang lain
> bisa mendaftarkan desktop Anda ke akun Google-nya dan **membajak sesi**.
> Karena itu:
>
> - Repo **private** → workflow langsung berjalan (aman).
> - Repo **publik** → hanya berjalan setelah Anda mencentang
>   **`confirm_public`** saat *Run workflow* dan membuat secret
>   **`CRD_PIN`** non-default (PIN `123456` ditolak — validasi fail-fast di
>   awal job). Window otorisasi dipangkas 30 → 10 menit, dan **seluruh
>   risiko Anda tanggung sendiri**.
>
> **Fork dari repo publik tetap publik** dan tidak bisa dijadikan private —
> itu jalur publik yang sah asalkan risikonya dipahami. Untuk jalur aman,
> gunakan **Use this template → Create a new repository → Private**. Lihat
> [Visibilitas repo](#visibilitas-repo-private-disarankan-publik-dengan-risiko).

[English version →](README.en.md)

> ✅ **Terverifikasi 4 Desember 2026:** **XFCE 4.18 (X11)** berhasil
> didaftarkan dan diakses lewat Chrome Remote Desktop — device `xfce`, user
> `runner`, compositor off, daemon minim (run
> [47286242123](https://github.com/ArchDityaa/xfce-crd/actions/runs/47286242123)).
> Baseline performa (RAM, top CPU, daemon) tercetak otomatis di **Job Summary**
> setiap run. Detail tuning: [**docs/performance.md**](docs/performance.md).

## Daftar Isi

- [Visibilitas repo: private disarankan, publik dengan risiko](#visibilitas-repo-private-disarankan-publik-dengan-risiko)
- [Cocok untuk](#cocok-untuk)
- [Alur singkat](#alur-singkat)
- [Apa yang Anda dapatkan](#apa-yang-anda-dapatkan)
- [Varian & keluarga](#varian--keluarga)
- [Persyaratan](#persyaratan)
- [Cara pakai (5 langkah)](#cara-pakai-5-langkah)
- [Setelah terhubung](#setelah-terhubung)
- [Batasan & catatan penting](#batasan--catatan-penting)
- [Troubleshooting singkat](#troubleshooting-singkat)
- [Struktur repo](#struktur-repo)
- [Kontribusi](#kontribusi)
- [Kredit](#kredit)
- [Pengembang](#pengembang)

---

## Visibilitas repo: private disarankan, publik dengan risiko

Saat desktop siap, workflow membuka form otorisasi Chrome Remote Desktop lewat
tunnel (Cloudflare quick tunnel, dengan fallback `localhost.run`/`serveo.net`).
URL form mengandung **token acak 128-bit** yang berlaku sebagai kredensial
sementara. Siapa pun yang membuka URL itu bisa mengirim perintah registrasi ke
desktop Anda.

URL tersebut sengaja ditampilkan di **log Actions** dan **Job Summary** agar Anda
bisa membukanya. Di repo publik, keduanya bisa dibaca siapa saja — termasuk URL
bertoken tadi. Karena itu:

| | **Repo private (disarankan)** | **Repo publik (dengan konfirmasi)** |
|---|---|---|
| Menit Actions | pakai kuota (gratis: 2.000 mnt/bulan) | **tidak terbatas** (runner publik) |
| Window otorisasi | ±30 menit | **±10 menit** |
| PIN default `123456` | boleh (tak disarankan) | **ditolak** — wajib secret `CRD_PIN` |
| URL form | hanya Anda (dan collaborator) | **terbaca siapa pun** |
| Risiko pembajakan sesi | kecil | **nyata** — risiko Anda tanggung sendiri |
| Support bila dibajak | didukung | issue ditutup (`won't fix`) |

Kapan repo publik masuk akal? Bila workflow tidak bisa berjalan di repo
private Anda — kuota menit Actions habis, Actions nonaktif karena kebijakan
org, atau Anda terlanjur memakai fork (fork dari repo publik
[tidak bisa dijadikan private](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/about-permissions-and-visibility-of-forks)).
Di mode publik, workflow menuntut konfirmasi eksplisit: centang
**`confirm_public`** pada form *Run workflow*, dan mitigasi otomatis aktif
(window 10 menit, PIN non-default wajib, rate-limit submit, banner risiko di
form).

> Log repo private tetap sensitif. Jangan bagikan log, artifact, atau Job
> Summary yang memuat URL form. Tutup tab form setelah selesai.

---

## Cocok untuk

- Desktop cloud paling ringan di keluarga *-crd — sesi dibangun untuk kelancaran:
  daemon minim, compositor off, tuning kernel
- Menguji / menjalankan tools GUI ringan (Terminal, Thunar, VS Code, Chrome)
- Belajar terminal & Linux tanpa mengorbankan mesin sendiri
- Eksperimen XFCE (panel, tema, shortcut)

## Alur singkat

<p align="center">
  <img src="docs/images/workflow-id.svg" alt="Alur workflow: fork repo, aktifkan Actions, run workflow, runner, form URL, authorize, paste perintah, device terdaftar, connect, desktop aktif" width="900">
</p>

> **Penting:** kode auth Chrome Remote Desktop **tidak lagi diambil di awal**.
> Workflow menunggu desktop siap, baru menampilkan form web. Kode yang Anda buat
> setelah itu langsung dipakai, jadi tidak kedaluwarsa selama instalasi.

---

## Apa yang Anda dapatkan

Satu virtual machine **Ubuntu 24.04** (4 vCPU / 16 GB RAM) dengan desktop
**XFCE 4.18 (X11)** yang sudah dikonfigurasi untuk performa, hidup sampai
**6 jam**, lalu otomatis mati. Setiap run adalah lingkungan bersih — selesai,
hilang.

| Sudah Terpasang | Keterangan |
|---|---|
| **XFCE 4.18 Desktop** | Sesi penuh `xfce4-session` (X11): panel + Whisker Menu, Thunar, `xfce4-terminal` |
| **Google Chrome** | Bisa langsung dipakai login akun Google |
| **VS Code** | `code` |
| **OpenCode CLI + Desktop** | CLI di `/usr/local/bin/opencode`, plus app desktop |
| **Chrome Remote Desktop** | Jalur akses utamanya |
| **safe-upgrade** | Pengganti `apt upgrade` yang tidak memutus sesi (+ shortcut Desktop) |
| **Tuning performa** | sysctl, `irqbalance`, compositor off, daemon minim |

Plus: timezone **WIB (Asia/Jakarta)**, screensaver/DPMS/lock dimatikan
(`xset`), resolusi `1024x768` (mode native driver `dummy`), dan **tema vanilla
dark** (`Adwaita-dark`) tanpa unduhan tema.

Trade-off yang disengaja demi performa: **compositor xfwm4 off** (tanpa
bayangan/transisi), **trash/network Thunar nonaktif** (tanpa `gvfs`), tanpa
screensaver daemon, dan tanpa `virt-manager` bawaan (akses KVM tetap
disediakan). Detail & cara revert: [docs/performance.md](docs/performance.md).

### Varian & keluarga

Repo ini hanya punya **satu workflow** (fokus, sederhana). Ia adalah varian
**performance-first** dari keluarga `*-crd`:

| | **xfce-crd** (repo ini) | **gnome-crd** |
|---|---|---|
| Workflow | `xfce24.yml` | `gnome24.yml`, `cinnamon.yml`, `gnome26-wayland-beta.yml` |
| Desktop | XFCE 4.18 (X11) | GNOME 24.04, Cinnamon 26, GNOME 26 Wayland |
| Filosofi | performance-first | fitur lengkap / variasi desktop |
| Compositor | **off** | aktif (GNOME) / bawaan (Cinnamon) |
| Tema | vanilla dark | Catppuccin Macchiato + wallpaper |
| Device CRD | `xfce` | `gnome` / `cinnamon` |

Keduanya memakai alur otorisasi web yang sama (form + PIN). Pilih XFCE bila
prioritasnya ringan dan responsif; pilih gnome-crd bila ingin tampilan lengkap.

---

<!-- SCREENSHOTS: blok ini sengaja dikomentari sampai gambar asli tersedia.
     Cara mengambil dan mengunggah gambar: docs/adding-screenshots.md
     Setelah file tersedia di docs/images/, hapus baris pembuka komentar ini
     beserta baris penutupnya, lalu uncomment masing-masing baris.

     Gambar yang dibutuhkan:
       - docs/images/desktop.png      — Desktop XFCE (panel, Whisker Menu)
       - docs/images/apps.png         — VS Code dan Chrome di sesi CRD
       - docs/images/safe-upgrade.png — Menjalankan sudo safe-upgrade
       - docs/images/access-page.png  — Halaman Remote Access dengan device xfce
-->

## Persyaratan

- Akun **GitHub** (gratis). Runner publik = menit Actions tidak terbatas.
- Akun **Google** (untuk Chrome Remote Desktop).
- Browser Chrome/Chromium (untuk membuka halaman Remote Access).
- Tidak perlu akun Cloudflare — tunnel dibuat otomatis oleh workflow (dengan
  provider cadangan bila quick tunnel dibatasi).

Tidak perlu kartu kredit, tidak perlu server, tidak perlu self-hosted runner.

---

## Cara pakai (5 langkah)

### 1. Siapkan repo — private (disarankan) atau publik (dengan risiko)

**Jalur aman:** klik **Use this template** → **Create a new repository** →
pilih **Private**. Atau buat repo private kosong, lalu push/import kode repo
ini ke sana.

**Jalur publik:** fork atau repo publik juga bisa dipakai — tapi Anda harus
mencentang **`confirm_public`** saat menjalankan workflow dan menanggung
risikonya sendiri (lihat
[Visibilitas repo](#visibilitas-repo-private-disarankan-publik-dengan-risiko)).

### 2. Aktifkan Actions di repo Anda

**Ini langkah yang paling sering terlewat.** GitHub bisa menonaktifkan workflow
pada repo baru.

> **Settings** → **Actions** → **General** → pilih **Allow all actions and reusable
> workflows** → **Save**.

### 3. Buat secret `CRD_PIN` — WAJIB untuk repo publik

**Repo publik — buat secret `CRD_PIN` DULU sebelum Run.** Workflow memvalidasi
PIN di awal job dan berhenti dalam hitungan detik bila secret belum ada
(menolak PIN default `123456`). Bila Anda skip ini, run gagal cepat — tidak
usah menunggu instalasi.

Buat di **Settings → Secrets and variables → Actions → New repository secret**
(nilai: minimal 6 digit, bukan `123456`). Di repo private, PIN default
`123456` tetap dipakai bila secret tidak diisi.

> Secret bersifat *write-only* — nilainya tidak bisa dibaca kembali. Simpan PIN
> Anda di tempat aman; bila lupa, set nilai baru lalu re-run.

### 4. Jalankan workflow

1. Buka tab **Actions** di repo Anda.
2. Pilih **XFCE 24.04** di sidebar kiri.
3. Klik **Run workflow** (kanan atas). **Repo publik:** centang dulu
   **`confirm_public`** — tanpa itu workflow berhenti dengan pesan konfirmasi.
4. Klik **Run workflow** (hijau).

### 5. Buka form otorisasi & connect

Setelah instalasi selesai (**±5–10 menit** pada run dengan cache; run pertama
bisa lebih lama), log akan menampilkan:

```
[OK] FORM OTORISASI SIAP
```

URL form juga muncul di **Job Summary** run tersebut. Buka URL itu (bisa dari HP
atau jaringan lain). Kalau muncul error Cloudflare **1033/502**, tunggu ±15
detik lalu refresh — tunnel sedang warm-up.

Lalu:

1. Di tab lain, buka <https://remotedesktop.google.com/headless> dan login akun
   Google Anda.
2. Klik **Begin** → **Next** → **Authorize**.
3. Di bagian **"Set up another computer" / "Debian Linux"**, copy **SELURUH**
   perintah yang muncul. Bentuknya seperti:

   ```bash
   DISPLAY= /opt/google/chrome-remote-desktop/start-host --code="4/0Ab..." --redirect-url="https://remotedesktop.google.com/_/oauthredirect" --name=$(hostname)
   ```

4. Paste perintah itu ke form, lalu submit.

Form menampilkan status secara live. Kalau registrasi gagal (kode salah,
kedaluwarsa, atau sudah terpakai), **ambil kode BARU** di halaman headless lalu
submit lagi ke form yang sama — **tidak perlu re-run workflow** selama window
otorisasi masih berjalan (±30 menit di repo private, ±10 menit di repo publik;
di repo publik submit dibatasi maksimal 3x per run).

Tampilan form: layout dua kolom yang responsif, tema **grayscale monokrom**
dengan mode **Auto / Light / Dark**, dan toggle bahasa **ID / EN**. Panduan 4
langkah, status, hitung mundur, progress bar, serta validasi format perintah
tampil langsung. Gunakan **Paste**, **Clear**, atau **Copy device name** untuk
mempercepat pengisian, dan <kbd>Ctrl</kbd>/<kbd>Cmd</kbd>+<kbd>Enter</kbd>
untuk submit. Perintah dan kode OAuth **tidak** disimpan di browser; hanya
preferensi bahasa/tema (`crd.lang`, `crd.theme`) yang disimpan di `localStorage`.

> **Jangan bagikan URL form.** URL itu mengandung token acak dan berlaku sebagai
> kredensial sementara selama window otorisasi (±30 menit di repo private,
> ±10 menit di repo publik).

Setelah log menunjukkan:

```
[OK] CHROME REMOTE DESKTOP READY
```

buka <https://remotedesktop.google.com/access>, pilih device bernama **`xfce`**,
lalu masukkan PIN.

| | |
|---|---|
| **User** | `runner` (sudo tanpa password; password OS acak per run) |
| **PIN** | `123456` (atau secret `CRD_PIN` Anda) |
| **Device** | `xfce` |
| **Durasi** | sampai ±6 jam, lalu VM dimatikan otomatis |

---

## Setelah terhubung

- **Terminal:** Whisker Menu → **Terminal** (`xfce4-terminal`), atau
  <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>T</kbd> bila shortcut aktif.
- **File manager:** **Thunar**. Trash dan network browsing nonaktif (tanpa
  `gvfs`) — sengaja demi daemon minimal.
- **Upgrade paket dengan aman:**

  ```bash
  sudo safe-upgrade
  ```

  Ada juga shortcut **Safe Upgrade** di Desktop. **Jangan** pakai
  `sudo apt upgrade -y` polos — itu bisa me-restart Chrome Remote Desktop dan
  memutus sesi Anda.
- **Compositor / tema:** compositor sengaja off. Aktifkan kembali (opsional):

  ```bash
  xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s true
  xfconf-query -c xfwm4 -p /general/vblank_mode -n -t int -s 1
  ```

  Ganti tema: `xfconf-query -c xsettings -p /Net/ThemeName -s Greybird-dark`.
  Detail: [performance.md](docs/performance.md).
- **VM (KVM):** `/dev/kvm` tersedia untuk `runner`, tetapi **virt-manager tidak
  dipasang**. Pasang sendiri bila perlu: `sudo apt install virt-manager`.
- **Resolusi:** 1024x768 (mode native driver `dummy`). Ubah lewat **Settings →
  Display** (sementara).
- **Baseline performa:** lihat **Job Summary** run Anda (RAM, top CPU, daemon).

---

> ⚠ **Peringatan Keamanan Penting**
>
> URL form otorisasi mengandung **token acak 128-bit** yang berlaku sebagai
> kredensial sementara (±30 menit di repo private, ±10 menit di repo publik).
> Siapa pun yang membuka URL tersebut dapat mengirim perintah registrasi ke
> desktop Anda. **Jangan bagikan URL form** kepada siapa pun, dan tutup tab
> form setelah selesai.
>
> **Repo private tetap disarankan.** Repo publik diizinkan hanya setelah
> konfirmasi risiko (centang `confirm_public` saat *Run workflow*); di repo
> publik URL di log/Job Summary terbaca siapa saja dan sesi bisa dibajak —
> **risiko ditanggung sendiri**.

## Batasan & catatan penting

- **Maksimal 6 jam per run.** Ini batas job GitHub-hosted. Simpan hasil ke
  GitHub/cloud, karena VM akan hilang setelahnya.
- **Instance sekali pakai.** Tidak ada penyimpanan permanen antar-run.
- **Performance-first berarti trade-off visual:** compositor xfwm4 OFF (tanpa
  bayangan/transisi), tema vanilla dark, trash/network Thunar nonaktif (tanpa
  `gvfs`), tanpa screensaver/lock daemon (diganti `xset`), tanpa
  `virt-manager` bawaan.
- **Tunnel tidak punya SLA.** Quick tunnel Cloudflare bisa dibatasi (HTTP 429);
  workflow otomatis fallback ke `localhost.run` lalu `serveo.net`. URL acak dan
  bisa perlu di-refresh saat pertama dibuka.
- **Window otorisasi terbatas** dan dihitung **dari saat tunnel siap**: ±30
  menit (private) / ±10 menit (publik). Kalau habis, workflow gagal dan perlu
  dijalankan ulang (cache `.deb` membuat re-run lebih cepat).
- **Satu sesi per repo.** Concurrency group `crd-desktop-xfce` membuat run
  kedua menunggu run pertama selesai (menghindari device duplikat).
- **Gunakan sesuai ToS GitHub Actions.** GitHub mengizinkan Actions untuk
  *production, testing, deployment, atau publication* software. Repo ini
  ditujukan untuk **eksperimen dan pengujian tools**; jangan dipakai sebagai
  hosting/komputasi umum atau untuk penambangan kripto.
- **Keamanan kredensial:**
  - URL form mengandung **token acak 128-bit**. Jangan bagikan URL, dan tutup
    tab form setelah selesai.
  - **Repo private disarankan; repo publik = risiko sendiri.** Mode publik
    memaksa konfirmasi (`confirm_public`), window 10 menit, PIN non-default
    wajib, dan submit dibatasi; risikonya tetap tidak bisa dihilangkan dan
    **tidak didukung** bila sesi dibajak.
  - Kode OAuth (`--code=...`) tetap **sekali pakai**. Kode dibuat setelah
    desktop siap, jadi tidak kedaluwarsa selama instalasi.
  - Ganti PIN default `123456`. Akses CRD tetap butuh login akun Google Anda,
    tapi PIN kuat tetap disarankan — dan **wajib** di repo publik.
- **Hemat:** private copy tidak menerima update otomatis. Tarik perubahan dari
  repo sumber secara manual (`git pull` / import ulang) untuk mengambil
  perbaikan terbaru.

---

## Troubleshooting singkat

| Masalah | Penyebab & solusi |
|---|---|
| Workflow tidak muncul di tab Actions | Actions belum di-*enable* → **Settings → Actions → General → Allow all actions**. |
| Workflow berhenti dengan "Konfirmasi diperlukan" | Repo publik tanpa konfirmasi risiko. Centang **`confirm_public`** di form *Run workflow* (risiko ditanggung sendiri), atau pakai private copy (**Use this template → Private**). |
| Workflow berhenti "Mode publik menuntut CRD_PIN non-default" | Repo publik menolak PIN `123456`. Buat secret **`CRD_PIN`** (min. 6 digit, bukan 123456), lalu re-run. |
| URL form tidak muncul | Cek log step **Authorize & Register Chrome Remote Desktop (Web UI)**. Bila semua provider tunnel gagal, jalankan ulang workflow (cache `.deb` terpakai). |
| Halaman form menampilkan error Cloudflare 1033/502 | Tunnel sedang warm-up. Tunggu ±15 detik lalu refresh. |
| Registrasi via form gagal | Kode OAuth sudah kedaluwarsa/terpakai. Ambil perintah **baru** di <https://remotedesktop.google.com/headless>, lalu submit lagi ke form yang sama. |
| Submit ditolak "Terlalu banyak percobaan"/"Batas percobaan" | Anda di repo publik: submit di-rate-limit (10/menit) dan dibatasi 3x per run. Tunggu ±1 menit, atau re-run workflow. |
| Window otorisasi habis | Workflow berhenti. Jalankan ulang; cache `.deb` membuat instalasi jauh lebih cepat. |
| Device tidak muncul di daftar Remote Access | Tunggu sampai log `[OK] CHROME REMOTE DESKTOP READY`. Refresh halaman; cek `systemctl status chrome-remote-desktop@runner`. |
| Sesi terputus saat update paket | Anda memakai `apt upgrade` polos. Pakai `sudo safe-upgrade`. |
| Layar blank/hitam setelah connect | Cek `xset -q` (screensaver/DPMS harus off) dan `systemctl status chrome-remote-desktop@runner`; tunggu ±1 menit lalu reconnect. |
| Panel XFCE hilang | `xfce4-panel -r` (restart panel). |
| Resolusi aneh / layar kecil | Dikunci ke `1024x768` (mode native driver `dummy`); ubah lewat *Settings → Displays*. |
| CRD gagal dipasang: `libxtst6 (>= 2:1.2.5)` | Workflow menanganinya otomatis (ambil `libxtst6` dari questing + retry). Lihat [troubleshooting #16](docs/troubleshooting.md#16-chrome-remote-desktop-gagal-dipasang-libxtst6). |
| `virt-manager`: "Permission denied" pada libvirt | `virt-manager` tidak dipasang bawaan; pasang sendiri, lalu logout/login sesi agar grup `kvm` berlaku. |
| Compositor off / tema terlihat datar | Disengaja demi performa. Cara mengaktifkan: [performance.md](docs/performance.md#6-rendering--compositor). |

Panduan lengkap: [`docs/troubleshooting.md`](docs/troubleshooting.md) ·
Pertanyaan umum: [`docs/faq.md`](docs/faq.md) ·
Performa & tuning: [`docs/performance.md`](docs/performance.md) ·
Cara menambah screenshot: [`docs/adding-screenshots.md`](docs/adding-screenshots.md) ·
Panduan pengembangan: [**Wiki**](https://github.com/ArchDityaa/xfce-crd/wiki)

---

## Struktur repo

```
.
├── .github/
│   ├── workflows/
│   │   ├── xfce24.yml             # workflow utama XFCE (Ubuntu 24.04, X11)
│   │   └── lint.yml               # CI: actionlint + yamllint + shellcheck
│   ├── ISSUE_TEMPLATE/
│   └── dependabot.yml
├── scripts/
│   ├── xfce/                      # 1 skrip per step workflow XFCE
│   │   └── lib/                   # logging.sh + xfconf-set.py
│   ├── crd-web-auth.py            # server form otorisasi (token + status)
│   └── safe-upgrade.sh            # helper anti-putus-sesi
├── assets/
│   └── xfce/                      # session, apt pin, .desktop, autostart
├── tests/
│   └── test_crd_web_auth.py
├── docs/
│   ├── images/                    # banner, diagram, badge, foto pengembang
│   ├── faq.md
│   ├── troubleshooting.md
│   ├── performance.md
│   └── adding-screenshots.md
├── README.md / README.en.md
├── CHANGELOG.md
└── LICENSE
```

Setiap blok `run:` substantif di workflow hanya memanggil satu skrip di
`scripts/xfce/`. Isi statis (template sesi, pin apt, `.desktop`, autostart)
disimpan di `assets/xfce/` supaya YAML tetap ringkas.

---

## Kontribusi

Pull request sangat diterima. Semua YAML, workflow, dan skrip divalidasi
otomatis oleh CI **Lint** pada setiap push ke `main` dan setiap pull request.

Jalankan linter yang sama secara lokal sebelum push:

```bash
pip install yamllint
yamllint .
# shellcheck membaca aturan repo dari .shellcheckrc (SC2016/SC2034/SC2012
# memang disengaja); -x mengikuti file yang di-source.
find scripts assets -name '*.sh' -print0 | xargs -0 shellcheck -x
python3 -m py_compile scripts/crd-web-auth.py scripts/xfce/lib/xfconf-set.py
python3 -m unittest discover -s tests
# actionlint: https://github.com/rhysd/actionlint
actionlint -ignore SC2016 -ignore SC2034 -ignore SC2012
```

Panduan pengembangan (arsitektur, keputusan, roadmap): lihat
[**Wiki**](https://github.com/ArchDityaa/xfce-crd/wiki).

---

## Kredit

- [XFCE](https://xfce.org) — desktop environment
- Google Chrome Remote Desktop
- [Ubuntu](https://ubuntu.com) — base image runner
- [Simple Icons](https://simpleicons.org/) — ikon sosial (CC0)
- Proyek saudara: [gnome-crd](https://github.com/ArchDityaa/gnome-crd)

---

## Pengembang

<div align="center">
  <a href="https://github.com/ArchDityaa" title="GitHub: ArchDityaa"><img src="docs/images/archdityaa.png" width="96" height="96" alt="ArchDityaa"></a>
  <h3>ArchDityaa</h3>
  <p><sub>Developer &amp; maintainer · <a href="https://masadityaaa.vercel.app" title="Portfolio: masadityaaa.vercel.app">masadityaaa.vercel.app</a></sub></p>
  <p>
    <a href="https://github.com/ArchDityaa" title="GitHub: ArchDityaa"><img src="docs/images/badges/github.svg" height="34" alt="GitHub: ArchDityaa"></a>
    <a href="https://www.instagram.com/aaaditz_/" title="Instagram: aaaditz_"><img src="docs/images/badges/instagram.svg" height="34" alt="Instagram: aaaditz_"></a>
    <a href="https://www.tiktok.com/@kiraadityaa" title="TikTok: kiraadityaa"><img src="docs/images/badges/tiktok.svg" height="34" alt="TikTok: kiraadityaa"></a>
    <a href="https://wa.me/6281553362795" title="WhatsApp: 0815-5336-2795"><img src="docs/images/badges/whatsapp.svg" height="34" alt="WhatsApp: 0815-5336-2795"></a>
  </p>
  <p><sub>© ArchDityaa · <a href="LICENSE">MIT License</a> · <a href="#daftar-isi">Kembali ke atas ↑</a></sub></p>
</div>
