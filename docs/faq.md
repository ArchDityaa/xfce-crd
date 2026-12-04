# FAQ

Dokumen ini baru kerangka — entri lengkap menyusul bersama rilis pertama
workflow `xfce24.yml`.

## Apakah ini benar-benar gratis?

Ya. Yang Anda pakai adalah VM GitHub selama maksimal **6 jam per run**.

- **Repo publik** → runner publik **tidak memakai kuota menit** — gratis dan
  tidak terbatas. Namun URL form otorisasi bertoken tampil di log/Job Summary
  publik: workflow menuntut konfirmasi **`confirm_public`** saat *Run
  workflow* dan secret **`CRD_PIN`** non-default (validasi fail-fast), dan
  **risiko pembajakan sesi Anda tanggung sendiri**.
- **Repo private** → run memakai kuota menit gratis akun Anda (2.000
  menit/bulan untuk akun gratis). Jalur ini **lebih aman** dan tetap
  disarankan.

## Kenapa XFCE, bukan GNOME/Cinnamon?

XFCE adalah desktop environment paling ringan dan paling stabil di sesi
CRD/RDP X11. Repo ini adalah varian **performance-first** dari
[gnome-crd](https://github.com/ArchDityaa/gnome-crd): daemon minim,
compositor off, tema vanilla dark, tuning kernel — CPU/RAM sebanyak mungkin
disediakan untuk aplikasi Anda, bukan untuk desktopnya.

## Mengapa compositor off dan tanpa tema kustom?

Sesi CRD memakai software rendering (llvmpipe, tanpa GPU). Compositor
(bayangan/transisi) dan tema besar menambah biaya repaint di CPU. Dengan
compositor off + tema vanilla, redraw paling tipis dan input terasa
paling responsif di klien. Cara mengaktifkan kembali ada di
[troubleshooting](troubleshooting.md).

## Bagaimana cara mengubah PIN?

Buat repository secret bernama `CRD_PIN` dengan nilai minimal 6 digit
(**Settings → Secrets and variables → Actions → New repository secret**).
Kalau tidak diisi, PIN default `123456`. **Di repo publik, secret ini wajib dan
PIN `123456` ditolak** — validasi fail-fast di awal job menggagalkan run dalam
hitungan detik bila secret belum ada atau masih default.
