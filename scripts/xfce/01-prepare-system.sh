#!/usr/bin/env bash
# Copied 1:1 from gnome-crd v1.1.0 (scripts/gnome24/01) -- step: Prepare System
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

C_CYAN='\033[1;36m'; C_GREEN='\033[1;32m'; C_YELLOW='\033[1;33m'; C_RED='\033[1;31m'; C_NC='\033[0m'

echo ""
echo "------------------------------------------------------------"
echo -e "${C_CYAN}[STEP 01/18] PREPARE SYSTEM${C_NC}"
echo "------------------------------------------------------------"

# Simpan waktu mulai job. Dipakai STEP 19 (Keep Alive) untuk menghitung
# sisa waktu, supaya sleep tidak menabrak timeout job 360 menit.
echo "JOB_START_EPOCH=$(date +%s)" >> "$GITHUB_ENV"

# ============================================================
# TIMEZONE -> ASIA/JAKARTA (WIB, UTC+7)
#
# Runner GitHub default-nya UTC, jadi jam di GNOME/CRD meleset 7 jam
# dari waktu Indonesia. Di-set sedini mungkin di step ini supaya
# semua log, timestamp file, dan jam desktop sesi CRD langsung WIB.
#
# Catatan penting: `timedatectl set-timezone` memperbarui
# /etc/localtime + state systemd, TAPI TIDAK memperbarui
# /etc/timezone. Tool lama (dpkg/tzdata dsb.) membaca /etc/timezone,
# jadi keduanya harus disamakan supaya tidak "balik" ke UTC.
# ============================================================
TZ_TARGET="Asia/Jakarta"

echo -e "${C_YELLOW}[INFO] Setting timezone to $TZ_TARGET (WIB, UTC+7)...${C_NC}"

if [ ! -e "/usr/share/zoneinfo/$TZ_TARGET" ]; then
  echo -e "${C_RED}[FAIL] zoneinfo $TZ_TARGET tidak tersedia.${C_NC}"
  exit 1
fi

# 1) Cara utama (systemd). Gagal pun tidak masalah -> ada fallback.
sudo timedatectl set-timezone "$TZ_TARGET" 2>/dev/null || true

# 2) Fallback/jaminan: /etc/timezone + symlink /etc/localtime
#    (cara ini juga benar untuk environment tanpa systemd).
echo "$TZ_TARGET" | sudo tee /etc/timezone > /dev/null
sudo ln -sf "/usr/share/zoneinfo/$TZ_TARGET" /etc/localtime

# 3) Sinkronkan metadata debconf tzdata agar tidak ditanya lagi dan
#    tidak kembali ke UTC saat package tzdata di-upgrade nanti.
sudo DEBIAN_FRONTEND=noninteractive dpkg-reconfigure -f noninteractive tzdata > /dev/null 2>&1 || true

# 4) Tegaskan ulang symlink sesudah reconfigure, lalu verifikasi.
sudo ln -sf "/usr/share/zoneinfo/$TZ_TARGET" /etc/localtime
if [ "$(cat /etc/timezone 2>/dev/null)" != "$TZ_TARGET" ] || [ "$(date +%z)" != "+0700" ]; then
  echo -e "${C_RED}[FAIL] timezone tidak ter-set ke $TZ_TARGET.${C_NC}"
  cat /etc/timezone || true
  ls -l /etc/localtime || true
  date || true
  exit 1
fi
echo -e "${C_GREEN}[OK] Timezone: $(date +'%Z %z') | $(date)${C_NC}"

__prepare_start=$(date +%s)

echo -e "${C_YELLOW}[INFO] Disabling needrestart entirely (no noisy logs, no auto-restart)...${C_NC}"
# Matikan apt hook needrestart SEBELUM operasi apt apa pun, supaya
# setiap install/upgrade tidak menampilkan 'Scanning processes...'
# dan tidak mencoba me-restart service (yang bisa memutus sesi CRD).
# Di Ubuntu 24.04/26.04 hook asli needrestart ada di 99needrestart
# (memanggil /usr/lib/needrestart/apt-pinvoke), bukan 20needrestart
# (nama legacy 22.04). Hapus keduanya supaya tidak ada banner
# "Scanning processes..." setelah setiap apt install/upgrade,
# termasuk dari terminal sesi CRD.
sudo rm -f /etc/apt/apt.conf.d/99needrestart || true
sudo rm -f /etc/apt/apt.conf.d/20needrestart || true
sudo mkdir -p /etc/needrestart/needrestart.conf.d || true
echo '$nrconf{restart} = '"'"'l'"'"';' | sudo tee /etc/needrestart/needrestart.conf.d/99-no-restart.conf > /dev/null
echo '$nrconf{kernelhints} = 0;' | sudo tee -a /etc/needrestart/needrestart.conf.d/99-no-restart.conf > /dev/null
echo '$nrconf{check} = 0;' | sudo tee -a /etc/needrestart/needrestart.conf.d/99-no-restart.conf > /dev/null

echo -e "${C_YELLOW}[INFO] Disabling apt-daily/unattended-upgrades (hindari rebutan lock dpkg + bandwidth)...${C_NC}"
# Di runner, timer background ini bisa memegang lock dpkg saat kita
# meng-install (apt lalu menunggu tanpa batas) dan ikut memakan
# bandwidth mirror. Matikan total: tidak ada gunanya di CI ephemeral.
sudo systemctl stop unattended-upgrades.service apt-daily.service apt-daily-upgrade.service 2>/dev/null || true
sudo systemctl disable --now apt-daily.timer apt-daily-upgrade.timer 2>/dev/null || true
sudo pkill -9 -f unattended-upgr 2>/dev/null || true

echo -e "${C_YELLOW}[INFO] Tuning apt for speed (retries, pipelining, minimal index languages)...${C_NC}"
sudo install -D -m 0644 "$REPO_ROOT/assets/xfce/apt/99-speed.conf" /etc/apt/apt.conf.d/99-speed

# Pakai .deb dari cache GitHub (jika ada) agar upgrade/install
# tidak mengunduh ulang (hemat ~GB saat re-run setelah gagal register).
echo -e "${C_YELLOW}[INFO] Seeding /var/cache/apt/archives from GitHub apt cache...${C_NC}"
sudo mkdir -p /var/cache/apt/archives/partial
sudo cp -a /home/runner/apt-archives/. /var/cache/apt/archives/ 2>/dev/null || true

# ============================================================
# MIRROR APT TERCEPAT — probe latensi PARALEL, validasi, rollback
#
# Latar (run 47279690119): mirror default (azure.archive.ubuntu.com)
# bisa sangat lambat — `apt-get upgrade` saja 12 menit. Logika:
#   1. Probe file kecil `dists/noble/Release` dari beberapa mirror
#      SECARA BERSAMAAN (total waktu = mirror tercepat-terlambat yang
#      dipakai, bukan jumlah semua probe).
#   2. Pilih yang tercepat; tulis ke sumber apt (deb822 + legacy).
#   3. VALIDASI dengan `apt-get update`. Gagal? Kembalikan konfigurasi
#      semula dan update ulang — tidak pernah meninggalkan repo rusak.
# Semua mirror kandidat adalah mirror resmi Ubuntu (arsip + security).
# ============================================================
CANDIDATES=(
  "http://azure.archive.ubuntu.com/ubuntu"
  "http://archive.ubuntu.com/ubuntu"
  "https://mirrors.edge.kernel.org/ubuntu"
  "http://mirror.math.princeton.edu/pub/ubuntu"
  "http://mirrors.ocf.berkeley.edu/ubuntu"
  "http://ftp.ussg.iu.edu/linux/ubuntu"
)
PROBE_FILE="dists/noble/Release"

probe_mirror() {  # $1=base url -> cetak "<ms> <base>" (999999 bila gagal)
  local base="$1" t0 t1
  t0=$(date +%s%N)
  if curl -4 -fsS --connect-timeout 4 --max-time 8 -o /dev/null "$base/$PROBE_FILE"; then
    t1=$(date +%s%N)
    printf '%s %s\n' $(( (t1 - t0) / 1000000 )) "$base"
  else
    printf '999999 %s\n' "$base"
  fi
}

echo -e "${C_YELLOW}[INFO] Probing ${#CANDIDATES[@]} mirror Ubuntu secara paralel...${C_NC}"
PROBE_DIR=$(mktemp -d)
trap 'rm -rf "$PROBE_DIR"' EXIT
pids=()
for idx in "${!CANDIDATES[@]}"; do
  probe_mirror "${CANDIDATES[$idx]}" > "$PROBE_DIR/$idx" &
  pids+=("$!")
done
for pid in "${pids[@]}"; do
  wait "$pid" || true
done
sort -n "$PROBE_DIR"/[0-9]* > "$PROBE_DIR/sorted"

head -n 3 "$PROBE_DIR/sorted" | while read -r ms base; do
  if [ "$ms" -lt 999999 ]; then
    echo -e "  ${C_GREEN}$(printf '%5s' "$ms")ms${C_NC}  $base"
  fi
done

BEST_MS=$(head -n 1 "$PROBE_DIR/sorted" | awk '{print $1}')
BEST_BASE=$(head -n 1 "$PROBE_DIR/sorted" | awk '{print $2}')

shopt -s nullglob
APT_SRC_CANDIDATES=(/etc/apt/sources.list /etc/apt/sources.list.d/*.sources /etc/apt/sources.list.d/*.list)
shopt -u nullglob
APT_SRC_FILES=()
for f in "${APT_SRC_CANDIDATES[@]}"; do
  [ -f "$f" ] && APT_SRC_FILES+=("$f")
done

if [ -n "$BEST_BASE" ] && [ "$BEST_MS" -lt 999999 ] && [ "${#APT_SRC_FILES[@]}" -gt 0 ]; then
  echo -e "${C_YELLOW}[INFO] Mirror terpilih: $BEST_BASE (${BEST_MS}ms)${C_NC}"

  SS_BACKUP="$PROBE_DIR/sources-backup"
  mkdir -p "$SS_BACKUP"
  for f in "${APT_SRC_FILES[@]}"; do
    sudo cp -a "$f" "$SS_BACKUP/$(printf '%s' "$f" | tr '/' '_')"
  done

  sudo sed -i -E \
    "s#https?://(azure\.archive\.ubuntu\.com|[a-z0-9-]+\.archive\.ubuntu\.com|archive\.ubuntu\.com|security\.ubuntu\.com)/ubuntu#${BEST_BASE}#g" \
    "${APT_SRC_FILES[@]}" 2>/dev/null || true

  echo -e "${C_YELLOW}[INFO] Memvalidasi mirror dengan apt-get update...${C_NC}"
  if ! sudo apt-get update; then
    echo -e "${C_YELLOW}[WARN] Mirror $BEST_BASE gagal — rollback ke konfigurasi semula.${C_NC}"
    for f in "${APT_SRC_FILES[@]}"; do
      sudo cp -a "$SS_BACKUP/$(printf '%s' "$f" | tr '/' '_')" "$f"
    done
    sudo apt-get update
  fi
else
  echo -e "${C_YELLOW}[WARN] Semua probe gagal — pakai konfigurasi mirror default.${C_NC}"
  sudo apt-get update
fi

echo -e "${C_YELLOW}[INFO] Removing unnecessary packages...${C_NC}"
sudo apt-get remove -y --purge \
  man-db \
  firewalld \
  ufw \
  || true

sudo apt-get autoremove -y || true

# Hapus snapd + paket transisi snap SEBELUM upgrade. Image runner
# Ubuntu membawa firefox/snapd; upgrade paket transisi firefox bisa
# memicu "Installing the firefox snap" dan menunggu snap store lama.
# Hold mencegah paket ini ikut terpasang lagi oleh apt berikutnya.
echo -e "${C_YELLOW}[INFO] Removing snapd + snap transitional packages before upgrade...${C_NC}"
sudo systemctl stop snapd.service snapd.socket 2>/dev/null || true
sudo apt-get purge -y snapd thunderbird firefox || true
sudo apt-mark hold snapd thunderbird firefox
sudo rm -rf /snap /var/snap /var/lib/snapd /root/snap /home/runner/snap 2>/dev/null || true
command -v snap >/dev/null 2>&1 && echo -e "${C_YELLOW}[WARN] snap masih ada sebelum upgrade.${C_NC}" || echo -e "${C_GREEN}[OK] snapd dihapus sebelum upgrade.${C_NC}"

# Full upgrade di BUILD-TIME (aman, sebelum CRD/session jalan) dengan
# ANGGARAN WAKTU pada FASE UNDUH (default 300s, bisa diatur lewat env
# UPGRADE_DL_BUDGET). Logika dua fase:
#   1. `apt-get upgrade -d` (unduh saja) dibatasi `timeout`. Bila mirror
#      lambat / paket besar melebihi anggaran, kita BERHENTI mengunduh
#      dan MELEWATI full upgrade — bukan memaksa sampai selesai seperti
#      run 47279690119 (12 menit). Paket tetap aman: langkah install
#      berikutnya menarik sendiri versi terbaru yang dibutuhkannya.
#   2. Fase pasang (`--no-download`) hanya jalan bila SEMUA .deb sudah
#      ada di cache: cepat (disk/CPU-bound) dan tidak mungkin timeout
#      di tengah dpkg (menghindari sistem setengah-terkonfigurasi).
# Jangan `apt upgrade` manual dari dalam sesi CRD — itu me-restart
# chrome-remote-desktop/systemd dan memutus sesi. Untuk itu pakai
# `safe-upgrade` (scripts/safe-upgrade.sh).
UPGRADE_DL_BUDGET="${UPGRADE_DL_BUDGET:-300}"
echo -e "${C_YELLOW}[INFO] Full upgrade: unduh (anggaran ${UPGRADE_DL_BUDGET}s) lalu pasang dari cache...${C_NC}"
if timeout "$UPGRADE_DL_BUDGET" sudo NEEDRESTART_MODE=l DEBIAN_FRONTEND=noninteractive \
     apt-get upgrade -y -d \
     -o Dpkg::Options::="--force-unsafe-io" \
     -o Dpkg::Use-Pty=0; then
  sudo NEEDRESTART_MODE=l DEBIAN_FRONTEND=noninteractive apt-get upgrade -y --no-download \
    -o Dpkg::Options::="--force-unsafe-io" \
    -o Dpkg::Use-Pty=0
else
  echo -e "${C_YELLOW}[WARN] Unduhan upgrade melebihi anggaran ${UPGRADE_DL_BUDGET}s — full upgrade dilewati (install berikutnya tetap mengambil versi terbaru yang dibutuhkan).${C_NC}"
fi

__prepare_end=$(date +%s)
echo -e "${C_GREEN}[OK] System prepared. (Elapsed: $((__prepare_end-__prepare_start))s)${C_NC}"
