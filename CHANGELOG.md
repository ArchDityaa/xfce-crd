# Changelog

Semua perubahan penting pada repo ini didokumentasikan di sini.
Format mengikuti [Keep a Changelog](https://keepachangelog.com/id/1.1.0/).

## [Unreleased]

## [1.0.0] - 2026-12-04

Rilis pertama: desktop **XFCE 4.18 (X11)** di `ubuntu-24.04`, diakses lewat
Chrome Remote Desktop, dengan fokus performa (daemon minim, compositor off,
tuning kernel). Terverifikasi end-to-end (run 47286242123): registrasi sukses,
device `xfce` dapat diakses.

### Added

- **Workflow `xfce24.yml`** — 18 step, device CRD `xfce`, user `runner`,
  concurrency `crd-desktop-xfce`, timeout 360 menit:
  - Kebijakan visibilitas v1.1.0 penuh sejak hari-1: guard `confirm_public`,
    himbauan + banner `[!CAUTION]`, validasi `CRD_PIN` fail-fast sebelum
    checkout, window otorisasi 30/10 menit, rate-limit & cap submit di form.
  - Cache apt split restore/save (`if: always()`) agar re-run tidak unduh ulang.
- **`scripts/xfce/` — 18 step + helper** (performance-first):
  - Tuning kernel (sysctl + irqbalance).
  - Paket XFCE minimal: tanpa `xfce4-goodies`, `xfce4-power-manager`,
    `xfce4-screensaver` (diganti `xset`), tanpa gvfs, tanpa `nm-applet`.
  - Sesi CRD: `exec /usr/bin/xfce4-session` langsung + software rendering
    (`LIBGL_ALWAYS_SOFTWARE=1`, `vblank_mode=0`) + `xset s off -dpms s noblank`
    + retry `xrandr` 1024x768.
  - Compositor xfwm4 OFF + vsync OFF + event sounds OFF via xfconf
    (`scripts/xfce/lib/xfconf-set.py`, backing store system-wide).
  - Tema vanilla dark (`Adwaita-dark`, fallback `Greybird-dark`/`Xfce-dark`).
  - Watchdog keep-alive: `xfce4-session` + `xfwm4`, toleransi 2 cek.
  - Baseline performa di step verify: RAM, top-5 CPU, daemon check → log +
    Job Summary.
- **Aset `assets/xfce/`** — template sesi, pin apt (`99-no-snap.pref`,
  `99-speed.conf`), shortcut Safe Upgrade, autostart set-resolution.
- **Infrastruktur** — `scripts/crd-web-auth.py` (form otorisasi), `safe-upgrade`,
  unit test, CI Lint (actionlint + yamllint + shellcheck + py_compile +
  unittest), ISSUE_TEMPLATE, dependabot.
- **Dokumentasi** — README ID/EN direstrukturisasi menyerupai `gnome-crd`
  (banner, diagram alur, tabel fitur, “Setelah terhubung”, troubleshooting
  singkat, kredit, pengembang, slot screenshot); `docs/faq.md`,
  `docs/troubleshooting.md`, `docs/performance.md`,
  `docs/adding-screenshots.md`; aset `docs/images/` (banner, diagram ID/EN,
  badge sosial, foto pengembang); 5 halaman Wiki.

### Performance

- **Pemilihan mirror APT otomatis (probe paralel)**: probe
  `dists/noble/Release` dari 6 mirror resmi Ubuntu **secara bersamaan** (total
  ~4 detik), pilih yang tercepat, tulis ke sumber apt (deb822 + legacy), lalu
  validasi `apt-get update`; gagal → rollback. Latar: run 47279690119
  `apt-get upgrade` 12 menit.
- **Upgrade beranggaran waktu**: fase unduh dibatasi `UPGRADE_DL_BUDGET`
  (default 300 s); bila lewat, full upgrade dilewati. Fase pasang selalu
  `--no-download` dari cache — cepat dan tidak mungkin timeout di tengah dpkg.
- **apt-daily/unattended-upgrades dimatikan** (cegah rebutan lock dpkg +
  bandwidth); `99-speed.conf`: `ForceIPv4`, `Queue-Mode=host`, timeout https.

### Fixed

- **Tunnel form otorisasi (run 47284254184)**: trycloudflare membalas HTTP 429
  (rate limit IP runner bersama) → step Authorize gagal. Kini: cloudflared
  quic/http2 dengan backoff 2 putaran, lalu fallback `localhost.run`
  (`*.app.lhr.life`) dan `serveo.net` (`*.serveousercontent.com`) via SSH;
  jendela otorisasi dihitung dari saat tunnel **siap**. Pola URL tiap provider
  diuji terhadap output nyata.
- **`xfconf-set.py` PermissionError (run 47283233285)**: step 12/14 menulis
  `/etc/xdg/...` (milik root) sebagai user `runner` → `Permission denied`.
  Semua pemanggilan helper kini via `sudo`.
- **`libxtst6` untuk Chrome Remote Desktop di noble (run 47277335036)**: CRD 159
  menuntut `libxtst6 >= 2:1.2.5`, candidate noble hanya `2:1.2.3`. Step install
  CRD kini ber-fallback berjenjang: pasang `libxtst6` 2:1.2.5 dari questing
  (26.04, path dicari dinamis dari Packages index), lalu retry; bila Recommends
  (`pipewire`) masih menghalangi, retry terakhir tanpa Recommends.
- **Path binary CRD 159**: launcher ada di
  `/opt/google/chrome-remote-desktop/chrome-remote-desktop` (bukan
  `/usr/bin/...`); fail-fast & verifikasi memakai path tersebut.
