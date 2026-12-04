# FAQ

## Apakah ini benar-benar gratis?

Ya. Yang Anda pakai adalah VM GitHub selama maksimal **6 jam per run**.
Biayanya bergantung visibilitas repo:

- **Repo publik** → runner publik **tidak memakai kuota menit** — gratis dan
  tidak terbatas. Namun URL form otorisasi bertoken tampil di log/Job Summary
  publik: workflow menuntut konfirmasi **`confirm_public`** saat *Run
  workflow*, menerapkan mitigasi (window 10 menit, PIN non-default wajib,
  submit dibatasi), dan **risiko pembajakan sesi Anda tanggung sendiri**.
- **Repo private** → run memakai kuota menit gratis akun Anda (2.000
  menit/bulan untuk akun gratis). Satu run 6 jam = 360 menit, jadi sekitar
  5–6 run per bulan. Jalur ini **lebih aman** dan tetap disarankan.

## Workflow saya tidak jalan di repo private, kenapa?

Cek tiga penyebab paling umum, berurutan:

1. **Actions nonaktif.** Repo baru sering kali Actions-nya mati. Buka
   **Settings → Actions → General → Allow all actions and reusable workflows →
   Save**. Gejalanya: tab Actions kosong / workflow tidak bisa di-*Run*.
2. **Kuota menit Actions habis.** Akun gratis punya 2.000 menit/bulan untuk
   repo private; instalasi ±5–10 menit + sesi sampai 6 jam. Kalau kuota habis,
   run baru tidak bisa dimulai. Tunggu reset bulanan atau upgrade plan.
3. **Anda memakai fork.** Fork dari repo publik **tetap publik** dan tidak bisa
   dijadikan private — itu bukan masalah workflow.

Kalau ketiganya menghalangi, ada dua jalan keluar:

- **Tetap private:** buat repo baru lewat **Use this template → Create a new
  repository → Private**, aktifkan Actions, lalu jalankan.
- **Publik dengan risiko:** buat dulu secret **`CRD_PIN`** non-default
  (min. 6 digit, bukan `123456` — validasi **fail-fast** di awal job menolak
  run tanpa secret ini, jadi gagal dalam hitungan detik, bukan setelah
  instalasi), lalu jalankan workflow di repo publik dengan centang
  **`confirm_public`**, dan pahami bahwa URL form di log publik bisa dipakai
  orang lain untuk membajak sesi Anda (lihat README bagian *Visibilitas repo*).

## Berapa lama sesi bisa hidup?

Maksimum **6 jam** per run (batas job GitHub-hosted). Workflow mengatur
`timeout-minutes: 360` dan menghitung sisa waktu dari awal job, lalu runner
dimatikan. Window otorisasi (±30 menit di repo private, ±10 menit di repo
publik) memakai bagian dari waktu tersebut dan **baru dihitung setelah tunnel
siap**, jadi percobaan tunnel cadangan tidak memakan jatah Anda.

## Apakah data saya tersimpan?

Tidak. Setiap run adalah VM baru dari nol. Apa pun yang Anda buat akan hilang
saat sesi berakhir. Simpan hasil ke GitHub, Google Drive, atau layanan cloud
lainnya.

## Bolehkah saya memakainya untuk mining / hosting / komputasi umum?

**Tidak.** GitHub Actions hanya boleh dipakai untuk aktivitas yang berkaitan
dengan *production, testing, deployment, atau publication* sebuah proyek
software. Repo ini ditujukan untuk **eksperimen dan pengujian tools**.
Pelanggaran dapat menyebabkan akun Anda dibatasi.

## Kenapa XFCE, bukan GNOME/Cinnamon?

Repo ini adalah varian **performance-first** dari
[gnome-crd](https://github.com/ArchDityaa/gnome-crd): XFCE 4.18 dipilih karena
paling ringan dan stabil di sesi CRD X11. Yang diminimalkan: daemon (tanpa
`gvfs`, power-manager, screensaver, `nm-applet`), compositor (off), dan tema
(vanilla dark, tanpa unduhan). CPU/RAM sebanyak mungkin disediakan untuk
aplikasi Anda, bukan untuk desktopnya.

## Mengapa compositor off dan tanpa tema kustom?

Sesi CRD memakai software rendering (llvmpipe, tanpa GPU). Compositor
(bayangan/transisi) dan tema besar menambah biaya repaint di CPU. Dengan
compositor off + tema vanilla, redraw paling tipis dan input terasa paling
responsif di klien. Ini trade-off yang disengaja. Cara mengaktifkan kembali
ada di [performance.md](performance.md#6-rendering--compositor) dan
[troubleshooting](troubleshooting.md).

## Bagaimana cara mengubah PIN?

Buat repository secret bernama `CRD_PIN` dengan nilai minimal 6 digit
(**Settings → Secrets and variables → Actions → New repository secret**).
Kalau tidak diisi, PIN default `123456`. **Di repo publik, secret ini wajib dan
PIN `123456` ditolak** — validasi fail-fast di awal job menggagalkan run dalam
hitungan detik bila secret belum ada atau masih default.

> Secret bersifat *write-only*: setelah disimpan, nilainya tidak bisa dibaca
> kembali dari GitHub. Simpan PIN Anda di tempat aman; kalau lupa, set nilai
> baru lalu re-run.

## Kenapa nama device-nya "xfce"?

Workflow sengaja meng-override `--name` menjadi `xfce` supaya mudah dikenali di
daftar perangkat Remote Access. Kalau tidak, namanya akan berupa hostname acak
milik runner.

## Kenapa kode auth baru diminta setelah desktop siap?

Kode `--code=...` dari halaman `headless` bersifat **sekali pakai** dan cepat
kedaluwarsa. Instalasi desktop memakan beberapa menit, jadi kalau kode diambil
di awal, kode bisa mati saat registrasi.

Workflow menunggu desktop siap, lalu menampilkan **form web**. Anda membuat
kode setelah itu, lalu langsung paste ke form — kode segar saat dipakai.

## Bagaimana cara authorize di workflow XFCE 24.04?

1. Jalankan workflow **XFCE 24.04** tanpa input auth.
2. Tunggu sampai log menampilkan `[OK] FORM OTORISASI SIAP` (±5–10 menit pada
   run dengan cache; run pertama bisa lebih lama).
3. Buka URL form dari log atau **Job Summary**.
4. Di tab lain, buka <https://remotedesktop.google.com/headless>, lalu
   **Begin → Next → Authorize**.
5. Copy **seluruh** perintah **Debian Linux**, paste ke form, submit.
6. Setelah `[OK] CHROME REMOTE DESKTOP READY`, buka
   <https://remotedesktop.google.com/access> dan pilih device `xfce`.

## Fitur apa saja yang ada di form web?

Form web memakai layout responsif dua kolom dengan tema **grayscale monokrom**
(Auto / Light / Dark) dan toggle bahasa **ID / EN**. Panduan 4 langkah, status
registrasi, hitung mundur, progress bar, dan validasi format perintah tampil
langsung di halaman. Tersedia tombol **Paste**, **Clear**, **Copy device name**,
serta shortcut <kbd>Ctrl</kbd>/<kbd>Cmd</kbd>+<kbd>Enter</kbd> untuk submit.
Setelah berhasil, form diganti panel sukses berisi nama device dan tautan Remote
Access. Preferensi bahasa/tema disimpan di `localStorage`; perintah dan kode
OAuth tidak disimpan di browser.

## Kalau kode auth gagal, apakah harus re-run workflow?

**Tidak**, selama window otorisasi masih berjalan (±30 menit repo private,
±10 menit repo publik — di repo publik submit dibatasi maksimal 3x per run).
Setelah registrasi gagal, form aktif lagi. Ambil kode **baru** di halaman
headless, lalu submit lagi ke form yang sama. Workflow akan mencoba
mendaftarkan kode baru tanpa re-run.

Re-run baru diperlukan kalau:

- window otorisasi habis,
- tunnel gagal dibuat di semua provider,
- atau workflow sudah berhenti.

## Apa itu form web dan tunnel? Perlu akun Cloudflare?

Form web adalah halaman kecil yang dijalankan workflow di dalam runner
(`127.0.0.1`) dan diekspos lewat **tunnel**. Fungsinya supaya Anda bisa
mengirim perintah CRD dari HP/jaringan lain setelah desktop siap.

**Tidak perlu akun apa pun.** Workflow memakai **Cloudflare quick tunnel**
(URL acak `https://....trycloudflare.com`). Quick tunnel tidak punya SLA dan
kadang dibatasi (HTTP 429) pada IP runner bersama; karena itu workflow punya
**provider cadangan**: `localhost.run` (`*.app.lhr.life`) dan `serveo.net`
(`*.serveousercontent.com`). Log akan menyebut provider yang aktif
(`[OK] Tunnel aktif via ...`). URL bisa perlu ±15 detik untuk aktif saat
pertama dibuka.

## Apakah form web aman? Siapa yang bisa submit?

URL form mengandung **token acak 128-bit**. Tanpa token, server mengembalikan
404. Server hanya mendengarkan di `127.0.0.1`; satu-satunya jalan masuk adalah
tunnel. Perintah yang masuk juga divalidasi ketat (harus `start-host`, tidak
boleh mengandung metakarakter shell). Validasi yang sama dijalankan di browser
sebagai peringatan awal, tetapi server tetap menjadi penentu akhir. Perintah dan
kode OAuth tidak disimpan di `localStorage`.

Tetap ada risiko: **siapa pun yang melihat URL itu selama window otorisasi bisa
mengirim perintah**. Di repo **publik**, URL terlihat di log dan Job Summary
publik selama run. Karena itu:

- **repo private tetap disarankan** — URL hanya terlihat oleh Anda;
- di repo publik, workflow **mewajibkan konfirmasi** `confirm_public`,
  memangkas window jadi ±10 menit, **menolak PIN default**, membatasi submit
  (10/menit, maks 3 per run), dan menampilkan banner risiko di halaman form —
  tapi risikonya tidak bisa dihilangkan dan **Anda yang menanggung**;
- jangan bagikan URL form, dan tutup tab setelah selesai.

Akses CRD tetap memerlukan login akun Google Anda **dan** PIN.

## Apakah orang lain bisa masuk ke desktop saya?

Tidak tanpa akses ke akun Google yang dipakai untuk registrasi **dan** PIN.
Namun, kalau seseorang sempat memakai URL form untuk mendaftarkan device ke akun
Google **miliknya**, device itu menjadi miliknya. Karena itu URL form harus
dirahasiakan selama window otorisasi — dan di repo publik (URL terbaca siapa
pun) risiko ini **nyata dan ditanggung sendiri**.

## Bisakah menjalankan lebih dari satu sesi sekaligus?

Bisa, tapi **di repo yang sama workflow memakai concurrency group
`crd-desktop-xfce`**: run kedua akan menunggu run pertama selesai, karena dua
sesi dengan device `xfce` akan duplikat dan kode otorisasi saling menimpa.
Untuk sesi paralel, gunakan repo/fork terpisah. Setiap run adalah mesin
terpisah.

## Kenapa resolusi terkunci 1024x768?

Mode native driver grafis `dummy` pada sesi CRD headless adalah `1024x768`.
Mode ini dipilih agar stabil dan **tahan saat sesi di-reload**. Ubah lewat
**Settings → Display** untuk kebutuhan sementara.

## Bagaimana memperbarui private copy saya dengan perbaikan terbaru?

Private copy tidak menerima update otomatis. Tarik perubahan dari repo sumber:

```bash
git remote add upstream https://github.com/ArchDityaa/xfce-crd.git
git fetch upstream
git merge upstream/main
```

Perubahan pada `.github/workflows/`, `scripts/`, `assets/`, dan `docs/` ikut
masuk.

## Kenapa build pertama lama, dan kenapa re-run cepat?

Build pertama mengunduh dan memasang desktop XFCE, Chrome, VS Code, OpenCode,
CRD, serta paket sistem. Dua optimasi menjaga waktunya tetap wajar:

- **cache `.deb`** disimpan antar-run (restore/save di workflow) sehingga
  re-run tidak mengunduh ulang;
- **probe mirror paralel + upgrade beranggaran** (lihat
  [performance.md](performance.md#8-apt-mirror-cepat--upgrade-beranggaran))
  memilih mirror tercepat dan tidak pernah “macet” lama di unduhan.

Dengan cache, run berikutnya biasanya **±5–10 menit** sampai form otorisasi.

## Apa beda repo ini dengan gnome-crd?

| | **xfce-crd** (repo ini) | **gnome-crd** |
|---|---|---|
| Desktop | XFCE 4.18 (X11) | GNOME 24.04, Cinnamon 26, GNOME 26 Wayland |
| Filosofi | performance-first | fitur lengkap / variasi desktop |
| Compositor | off | aktif (GNOME) / perilaku bawaan (Cinnamon) |
| Tema | vanilla dark | Catppuccin Macchiato + wallpaper |
| Daemon | minimal | lengkap |
| Device CRD | `xfce` | `gnome` / `cinnamon` |

Keduanya memakai alur otorisasi web yang sama. Pilih XFCE bila prioritasnya
ringan dan responsif; pilih gnome-crd bila ingin tampilan lengkap.

## Apakah bisa diakses lewat VNC/RDP, bukan Chrome Remote Desktop?

Bisa, tapi tidak disiapkan default. Sesi X11 sudah berjalan headless; Anda
tinggal memasang `x11vnc`/`tigervnc` di dalam sesi dan meneruskan portnya.
Di luar cakupan repo ini.

## Sesi saya putus saat menjalankan `apt upgrade`, kenapa?

`apt upgrade` memicu needrestart yang me-restart `chrome-remote-desktop@runner`
dan memutus sesi. Gunakan `sudo safe-upgrade` (sudah dipasang; ada shortcut
**Safe Upgrade** di Desktop) yang mencegah restart otomatis.

## Apakah audio ikut lewat Chrome Remote Desktop?

Ya. CRD modern membawa PipeWire untuk audio; aplikasi di sesi mengirim suara ke
sink CRD lalu diteruskan lewat WebRTC. Plugin tray `xfce4-pulseaudio-plugin`
disediakan untuk kontrol volume. Pastikan ikon audio di klien CRD tidak mute
dan volume desktop tidak 0.

## Apakah bisa menjalankan VM (KVM) di dalam sesi?

Runner x86 punya `/dev/kvm`. Workflow menambahkan udev rule agar user `runner`
dapat mengaksesnya (dan menambahkan `runner` ke grup `kvm`/`libvirt`).
**virt-manager/libvirt tidak dipasang** untuk menjaga sesi ringan — pasang
sendiri bila perlu:

```bash
sudo apt install virt-manager
```

## Kenapa Thunar tidak punya trash / network browsing?

`gvfs` sengaja tidak dipasang agar daemon `gvfsd*` tidak berjalan. Thunar tetap
berfungsi penuh untuk file lokal. Bila butuh trash/network, pasang
`gvfs-backends` (menambah daemon idle) — lihat
[performance.md](performance.md#10-mengembalikan-revert).

## Kenapa tidak ada screensaver atau lock screen?

`xfce4-screensaver` dan `light-locker` dipurge; blanking/DPMS dimatikan lewat
`xset s off -dpms s noblank` di sesi. Ini mencegah layar terkunci saat sesi CRD
idle (dan menghilangkan satu daemon). Konsekuensi: jangan tinggalkan sesi
terbuka tanpa pengawasan.

## Berapa konsumsi RAM/CPU sesi ini?

Target desain: **CPU idle proses sesi ~0%** dan **RAM baseline < ~1.5 GB**.
Angka aktual dicetak setiap run oleh step *Verify Installation* ke **Job
Summary** (tabel “📊 Baseline performa sesi XFCE”): RAM terpakai, proses CPU
tertinggi, status compositor, dan daftar daemon non-esensial (harus kosong).
