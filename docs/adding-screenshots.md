# Menambahkan screenshot ke README

README repo ini punya slot screenshot yang **belum diaktifkan** (sengaja
dikomentari) sampai ada gambar asli. Panduan ini menjelaskan cara mengambil
screenshot dari sesi XFCE lewat Chrome Remote Desktop dan memasukkannya ke repo.

---

## 1. Ambil screenshot di dalam sesi CRD

| Cara | Perintah / tombol |
|---|---|
| Tombol | <kbd>Print Screen</kbd> (seluruh layar) |
| GUI | Menu aplikasi → **Screenshot** (`xfce4-screenshooter`) |
| Terminal | `xfce4-screenshooter -f -s ~/Pictures/desktop.png` |
| Terminal (delay 5 dtk) | `sleep 5; xfce4-screenshooter -f -s ~/Pictures/apps.png` |
| WM alternatif | `import -window root ~/Pictures/desktop.png` (ImageMagick) |

Hasilnya tersimpan di `~/Pictures`.

> Tips: sesi ini **tanpa compositor** (tanpa bayangan/transisi) dan bertema
> gelap vanilla (`Adwaita-dark`). Screenshot akan merepresentasikan tampilan
> default repo — itu memang yang diinginkan untuk dokumentasi.

---

## 2. Bawa keluar dari sesi CRD

Runner mati saat sesi berakhir, jadi **pindahkan gambar sebelum logout**.

### Cara A — lewat Chrome di dalam sesi (paling mudah, tanpa token)

1. Buka Google Chrome **di dalam sesi CRD**.
2. Masuk ke repo GitHub Anda → buka `README.md` → klik ikon pensil
   (**Edit this file**).
3. Dari **Thunar**, drag & drop file PNG dari `~/Pictures` ke area teks editor.
   GitHub meng-upload dan menyisipkan link
   `https://user-images.githubusercontent.com/...` otomatis.
4. Simpan (commit) langsung ke `main`.

Cara ini tidak butuh PAT dan tidak perlu `git`.

### Cara B — lewat git + Personal Access Token

```bash
git clone https://github.com/<USER>/xfce-crd.git
cd xfce-crd
cp ~/Pictures/*.png docs/images/
git checkout -b docs/screenshots
git add docs/images/*.png
git commit -m "docs: tambah screenshot desktop XFCE"
git push -u origin docs/screenshots
# lalu buka Pull Request di GitHub
```

Saat `git push` diminta password, masukkan **Personal Access Token**
(scope `repo`) — bukan password akun. Buat di
<https://github.com/settings/tokens>.

### Cara C — kirim ke pemelihara repo

Lampirkan gambar ke chat/issue/PR, lalu pemelihara yang memasangnya.

---

## 3. Standar gambar

- **Format:** PNG atau WebP.
- **Lebar:** maksimal ~1600 px (CRD berjalan 1024x768 — sudah pas).
- **Ukuran file:** usahakan < 500 KB per gambar.
- **Lokasi:** `docs/images/`.
- **Penamaan:** huruf kecil, pakai tanda hubung.

Nama yang sudah disiapkan di README:

| Nama file | Isi yang disarankan |
|---|---|
| `docs/images/desktop.png` | Tampilan utama: panel XFCE, Whisker Menu, terminal terbuka |
| `docs/images/apps.png` | VS Code dan/atau Chrome sedang dipakai |
| `docs/images/access-page.png` | Halaman `remotedesktop.google.com/access` dengan device **xfce** |
| `docs/images/safe-upgrade.png` | Terminal menjalankan `sudo safe-upgrade` |

Screenshot `access-page.png` diambil dari komputer lokal (bukan dari sesi),
cukup browser + halaman Remote Access.

---

## 4. Aktifkan slot di README

Di `README.md` dan `README.en.md` ada blok yang dikomentari:

```html
<!-- SCREENSHOTS ...
## Tangkapan layar
...
-->
```

Setelah file gambar tersedia di `docs/images/`, hapus pembuka
`<!-- SCREENSHOTS` dan penutup `-->` pada blok tersebut. Commit, lalu README
menampilkan galeri screenshot.

---

## 5. Tautan langsung (tanpa file)

Kalau tidak mau menaruh file di repo, pakai URL hasil upload GitHub
(`https://user-images.githubusercontent.com/...`) langsung di dalam blok
`<img src="...">`. Cara A menghasilkan URL seperti itu secara otomatis.
