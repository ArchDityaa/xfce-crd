# Changelog

Semua perubahan penting pada repo ini didokumentasikan di sini.
Format mengikuti [Keep a Changelog](https://keepachangelog.com/id/1.1.0/).

## [Unreleased]

### Added

- **Scaffold fase 0** — infrastruktur proyek disalin dari `gnome-crd` v1.1.0
  (performance-first):
  - `scripts/crd-web-auth.py` — server form otorisasi Chrome Remote Desktop
    (token 128-bit, bind 127.0.0.1, validasi ketat, hardening mode publik:
    rate-limit submit 10/menit, cap 3/run, banner risiko ID/EN).
  - `scripts/safe-upgrade.sh` — helper upgrade anti-putus-sesi.
  - `tests/test_crd_web_auth.py` — unit test validasi perintah + mode publik.
  - `.github/workflows/lint.yml` — CI actionlint + yamllint + shellcheck +
    py_compile + unittest.
  - `.github/ISSUE_TEMPLATE/`, `.github/dependabot.yml`, `.shellcheckrc`,
    `.yamllint.yml`, `.gitignore`, `LICENSE` (MIT).
  - README ID/EN: kebijakan visibilitas (private disarankan, publik dengan
    konfirmasi `confirm_public` + `CRD_PIN` fail-fast) sejak hari pertama.
- **Workflow `xfce24.yml`** — XFCE 4.18 di runner `ubuntu-24.04` (X11),
  device CRD `xfce`, concurrency `crd-desktop-xfce`, sesi maks 6 jam:
  - Kebijakan visibilitas v1.1.0 lengkap sejak hari-1: guard `confirm_public`,
    himbauan + banner `[!CAUTION]`, validasi `CRD_PIN` fail-fast sebelum
    checkout, window otorisasi 30/10 menit, rate-limit & cap submit di form.
  - Cache apt split restore/save (`if: always()`) agar re-run tidak unduh ulang.
- **`scripts/xfce/` — 18 step + helper** (performance-first):
  - Tuning kernel (sysctl + irqbalance) — copy dari Wayland BETA.
  - Paket XFCE minimal: tanpa `xfce4-goodies`, `xfce4-power-manager`,
    `xfce4-screensaver` (diganti `xset`), tanpa gvfs (daemon `gvfsd*` off),
    tanpa `nm-applet`.
  - Session CRD: `exec /usr/bin/xfce4-session` langsung + software rendering
    (`LIBGL_ALWAYS_SOFTWARE=1`, `vblank_mode=0`) + `xset s off -dpms s noblank`
    + retry xrandr 1024x768.
  - Compositor xfwm4 OFF + vsync OFF + event sounds OFF via xfconf
    (`scripts/xfce/lib/xfconf-set.py`, backing store XML system-wide).
  - Tema vanilla dark (`Adwaita-dark`, fallback `Greybird-dark`/`Xfce-dark`)
    tanpa unduhan tema.
  - Watchdog keep-alive: `xfce4-session` + `xfwm4`, toleransi 2 cek.
  - Baseline performa di step verify: RAM, top-5 CPU, daemon check → log +
    Job Summary.

### Performance

- **Pemilihan mirror APT otomatis (probe paralel)** di step Prepare System:
  probe `dists/noble/Release` dari 6 mirror resmi Ubuntu **secara
  bersamaan** (total ~4 detik), pilih yang tercepat, tulis ke sumber apt
  (deb822 + legacy), lalu validasi `apt-get update`; gagal → rollback ke
  konfigurasi semula. Latar: run 47279690119 `apt-get upgrade` 12 menit.
- **Upgrade beranggaran waktu**: fase unduh dibatasi `UPGRADE_DL_BUDGET`
  (default 300s); bila lewat, full upgrade dilewati (install berikutnya
  tetap menarik versi terbaru). Fase pasang selalu `--no-download` dari
  cache — cepat dan tidak mungkin timeout di tengah dpkg.
- **apt-daily/unattended-upgrades dimatikan** (cegah rebutan lock dpkg +
  bandwidth); `99-speed.conf` diperkuat: `ForceIPv4`, `Queue-Mode=host`,
  timeout https.

### Fixed

- **Tunnel form otorisasi (run 47284254184)**: trycloudflare membalas
  HTTP 429 (rate limit IP runner bersama) → step Authorize gagal. Kini:
  cloudflared quic/http2 dengan backoff 2 putaran, lalu fallback
  `localhost.run` (`*.app.lhr.life`) dan `serveo.net`
  (`*.serveousercontent.com`) via SSH; jendela 10 menit dihitung dari
  saat tunnel SIAP. Pola URL tiap provider diuji terhadap output nyata.
- **`xfconf-set.py` PermissionError (run 47283233285)**: step 12/14
  menulis `/etc/xdg/...` (milik root) sebagai user `runner` →
  `Permission denied`. Semua pemanggilan helper kini via `sudo`.
- **`libxtst6` untuk Chrome Remote Desktop di noble (run 47277335036)**:
  CRD 159 menuntut `libxtst6 >= 2:1.2.5`, candidate noble hanya `2:1.2.3`.
  Step install CRD kini ber-fallback berjenjang: pasang `libxtst6` 2:1.2.5
  dari questing (26.04, path dicari dinamis dari Packages index), lalu
  retry; bila Recommends (`pipewire`) masih menghalangi, retry terakhir
  tanpa Recommends.
