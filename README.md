# XFCE-CRD

<p align="center">
  <a href="https://github.com/ArchDityaa/xfce-crd/actions/workflows/lint.yml"><img src="https://github.com/ArchDityaa/xfce-crd/actions/workflows/lint.yml/badge.svg" alt="Lint"></a>
  <a href="https://github.com/ArchDityaa/xfce-crd/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License: MIT"></a>
  <img src="https://img.shields.io/badge/runner-ubuntu--24.04-E95420.svg" alt="Runner: ubuntu-24.04">
  <img src="https://img.shields.io/badge/session-maks%206%20jam-orange.svg" alt="Session: maks 6 jam">
  <img src="https://img.shields.io/badge/desktop-XFCE-4A86CF.svg" alt="Desktop: XFCE">
  <img src="https://img.shields.io/badge/access-Chrome%20Remote%20Desktop-4285F4.svg" alt="Access: Chrome Remote Desktop">
  <img src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg" alt="PRs welcome">
</p>

Jalankan **desktop XFCE ringan** di cloud, gratis — cukup copy repo ini.
Akses dari browser lewat Chrome Remote Desktop — tanpa install apa pun di
komputer Anda.

> [!NOTE]
> **Status proyek: fase awal.** Infrastruktur (CI lint, form otorisasi,
> test) sudah siap; workflow `xfce24.yml` sedang dibangun dan belum dirilis.
> Pantau [Releases](https://github.com/ArchDityaa/xfce-crd/releases) untuk
> rilis pertama. Versi performa-first dari
> [gnome-crd](https://github.com/ArchDityaa/gnome-crd).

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

[Versi Bahasa Indonesia →](README.md) · [English version](README.en.md)

## Daftar Isi

- [Visibilitas repo: private disarankan, publik dengan risiko](#visibilitas-repo-private-disarankan-publik-dengan-risiko)
- [Cocok untuk](#cocok-untuk)
- [Apa yang Anda dapatkan](#apa-yang-anda-dapatkan)
- [Persyaratan](#persyaratan)
- [Cara pakai (5 langkah)](#cara-pakai-5-langkah)
- [Batasan & catatan penting](#batasan--catatan-penting)
- [Struktur repo](#struktur-repo)
- [Kontribusi](#kontribusi)

---

## Visibilitas repo: private disarankan, publik dengan risiko

Saat desktop siap, workflow membuka form otorisasi Chrome Remote Desktop lewat
Cloudflare quick tunnel. URL form mengandung **token acak 128-bit** yang berlaku
sebagai kredensial sementara. Siapa pun yang membuka URL itu bisa mengirim
perintah registrasi ke desktop Anda.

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

> Log repo private tetap sensitif. Jangan bagikan log, artifact, atau Job
> Summary yang memuat URL form. Tutup tab form setelah selesai.

## Cocok untuk

- Desktop cloud paling ringan di keluarga *-crd — sesi dibangun untuk kelancaran:
  daemon minim, compositor off, tuning kernel
- Menguji / menjalankan tools GUI ringan (Terminal, Thunar, VS Code, Chrome)
- Belajar terminal & Linux tanpa mengorbankan mesin sendiri
- Eksperimen XFCE (panel, tema, shortcut)

## Apa yang Anda dapatkan

Satu virtual machine **Ubuntu 24.04** (4 vCPU / 16 GB RAM) dengan desktop
**XFCE 4.18 (X11)** yang sudah dikonfigurasi untuk performa, hidup sampai
**6 jam**, lalu otomatis mati. Setiap run adalah lingkungan bersih.

| Sudah Terpasang | Keterangan |
|---|---|
| **XFCE 4.18 Desktop** | Sesi penuh `xfce4-session` (X11), panel + Whisker Menu, Thunar, xfce4-terminal |
| **Google Chrome** | Bisa langsung dipakai login akun Google |
| **VS Code** | `code` |
| **OpenCode CLI + Desktop** | CLI di `/usr/local/bin/opencode`, plus app desktop |
| **Chrome Remote Desktop** | Jalur akses utamanya |
| **safe-upgrade** | Pengganti `apt upgrade` yang tidak memutus sesi |
| **Tuning performa** | sysctl (swappiness, cache pressure, dirty ratios) + `irqbalance` |

## Persyaratan

- Akun **GitHub** (gratis). Repo publik = menit Actions tidak terbatas.
- Akun **Google** (untuk Chrome Remote Desktop).
- Browser Chrome/Chromium (untuk membuka halaman Remote Access).
- Tidak perlu akun Cloudflare — tunnel quick dibuat otomatis oleh workflow.

## Cara pakai (5 langkah)

### 1. Siapkan repo — private (disarankan) atau publik (dengan risiko)

**Jalur aman:** klik **Use this template** → **Create a new repository** →
pilih **Private**.

**Jalur publik:** fork atau repo publik juga bisa dipakai — tapi Anda harus
mencentang **`confirm_public`** saat menjalankan workflow dan menanggung
risikonya sendiri.

### 2. Aktifkan Actions di repo Anda

> **Settings** → **Actions** → **General** → pilih **Allow all actions and reusable
> workflows** → **Save**.

### 3. Buat secret `CRD_PIN` — WAJIB untuk repo publik

Buat secret **`CRD_PIN`** di **Settings → Secrets and variables → Actions →
New repository secret** (nilai: minimal 6 digit, bukan `123456`).
**Repo publik menolak PIN default** — validasi fail-fast di awal job
menggagalkan run dalam hitungan detik bila secret belum ada.

### 4. Jalankan workflow

1. Buka tab **Actions** di repo Anda.
2. Pilih **XFCE 24.04** di sidebar kiri.
3. Klik **Run workflow** (kanan atas). **Repo publik:** centang dulu
   **`confirm_public`**.
4. Klik **Run workflow** (hijau).

### 5. Buka form otorisasi & connect

Setelah log menampilkan `[OK] FORM OTORISASI SIAP`, buka URL form (juga muncul
di **Job Summary**), lalu di tab lain buka
<https://remotedesktop.google.com/headless> → **Begin → Next → Authorize** →
copy **SELURUH** perintah "Debian Linux" → paste ke form → submit.
Setelah `[OK] CHROME REMOTE DESKTOP READY`, buka
<https://remotedesktop.google.com/access> dan pilih device **`xfce`**.

> **Jangan bagikan URL form.** URL itu mengandung token acak dan berlaku
> sebagai kredensial sementara selama window otorisasi (±30 menit di repo
> private, ±10 menit di repo publik).

## Batasan & catatan penting

- **Maksimal 6 jam per run.** VM hilang setelahnya — simpan hasil ke
  GitHub/cloud.
- **Instance sekali pakai.** Tidak ada penyimpanan permanen antar-run.
- **Performa-first berarti trade-off visual:** compositor xfwm4 OFF (tanpa
  bayangan/transisi), tema vanilla dark, trash Thunar nonaktif (tanpa gvfs),
  tanpa screensaver daemon (diganti `xset`).
- **Keamanan kredensial:** URL form mengandung token acak 128-bit. Jangan
  bagikan URL, tutup tab form setelah selesai. Repo publik = risiko
  pembajakan sesi ditanggung sendiri (lihat
  [Visibilitas repo](#visibilitas-repo-private-disarankan-publik-dengan-risiko)).
- **Gunakan sesuai ToS GitHub Actions** — untuk eksperimen & pengujian tools;
  bukan hosting/komputasi umum atau penambangan kripto.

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
│   ├── crd-web-auth.py            # server form otorisasi (token + status)
│   └── safe-upgrade.sh            # helper anti-putus-sesi
├── assets/
│   └── xfce/                      # session, xfconf, .desktop, autostart
├── tests/
│   └── test_crd_web_auth.py
├── docs/                          # faq, troubleshooting
├── README.md / README.en.md
└── CHANGELOG.md
```

## Kontribusi

Pull request sangat diterima. Semua YAML, workflow, dan skrip divalidasi
otomatis oleh CI **Lint** pada setiap push ke `main` dan setiap pull request.
Jalankan linter yang sama secara lokal sebelum push:

```bash
pip install yamllint
yamllint .
find scripts assets -name '*.sh' -print0 | xargs -0 shellcheck -x
python3 -m py_compile scripts/crd-web-auth.py
python3 -m unittest discover -s tests
# actionlint: https://github.com/rhysd/actionlint
actionlint -ignore SC2016 -ignore SC2034 -ignore SC2012
```

---

## Lisensi & kredit

- [MIT License](LICENSE)
- Chrome Remote Desktop — Google
- XFCE — [xfce.org](https://xfce.org)
- Proyek saudara: [gnome-crd](https://github.com/ArchDityaa/gnome-crd)
