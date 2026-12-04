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
- Workflow `xfce24.yml` dan `scripts/xfce/` menyusul di fase berikutnya
  (XFCE 4.18, runner `ubuntu-24.04`, X11, device CRD `xfce`, performance-first:
  daemon minim, compositor off, tuning kernel).
