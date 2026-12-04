# Troubleshooting

Panduan untuk masalah yang paling sering muncul saat menjalankan
**XFCE 24.04** (desktop + Chrome Remote Desktop). Dokumen ini baru kerangka —
entri lengkap menyusul bersama rilis pertama workflow `xfce24.yml`.

> **Jangan pernah paste** URL form (mengandung token), kode OAuth
> (`--code=...`), atau PIN Anda ke issue/log publik. Cukup potongan log yang
> relevan.
>
> **Repo private tetap disarankan.** Workflow menampilkan URL form bertoken di
> log/Job Summary. Repo publik diizinkan hanya setelah konfirmasi risiko
> (centang `confirm_public` saat *Run workflow*) — di repo publik URL terbaca
> siapa pun dan risiko pembajakan sesi **Anda yang tanggung**.

## 1. Workflow tidak muncul di tab Actions

**Gejala:** tab Actions kosong, atau muncul banner "Workflows aren't being run
on this repository".

**Penyebab:** GitHub menonaktifkan workflow pada repo baru.

**Solusi:** **Settings → Actions → General → Allow all actions and reusable
workflows → Save**. Lalu refresh tab Actions.

> **Kalau workflow berhenti cepat (detik pertama) dengan pesan
> "CRD_PIN wajib di mode publik":** repo publik menolak PIN default `123456`
> sebelum instalasi berjalan. Buat secret `CRD_PIN` (min. 6 digit, bukan
> 123456) di **Settings → Secrets and variables → Actions**, lalu re-run.

> **Kalau workflow berhenti dengan pesan "Konfirmasi diperlukan":** repo Anda
> publik dan input `confirm_public` belum dicentang saat *Run workflow*.

## 2. Masalah umum (menyusul entri XFCE)

- **Compositor off → tanpa bayangan/transisi.** Disengaja demi performa
  (llvmpipe). Cara aktifkan kembali:
  `xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s true`.
- **Thunar: trash/network tidak aktif.** Disengaja (tanpa `gvfs-backends`
  agar daemon minim).
- **Layar blank/hitam.** Cek `xset -q` (screensaver/DPMS harus off) dan
  `systemctl status chrome-remote-desktop@runner`.
