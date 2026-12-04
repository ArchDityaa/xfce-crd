#!/usr/bin/env bash
# Copied from gnome-crd v1.1.0 (scripts/gnome24/08) -- step: Install Chrome Remote Desktop
# Adaptasi noble (24.04): CRD >= 159 menuntut libxtst6 >= 2:1.2.5,
# sedangkan noble hanya punya 2:1.2.3 — fallback berjenjang di bawah.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

C_CYAN='\033[1;36m'; C_GREEN='\033[1;32m'; C_YELLOW='\033[1;33m'; C_RED='\033[1;31m'; C_NC='\033[0m'

echo ""
echo "------------------------------------------------------------"
echo -e "${C_CYAN}[STEP 09/18] INSTALL CHROME REMOTE DESKTOP${C_NC}"
echo "------------------------------------------------------------"

echo -e "${C_YELLOW}[INFO] Adding Google CRD repository...${C_NC}"

wget -qO- \
  https://dl.google.com/linux/linux_signing_key.pub \
  | gpg --dearmor \
  | sudo tee /etc/apt/keyrings/google-linux.gpg > /dev/null

echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/google-linux.gpg] http://dl.google.com/linux/chrome-remote-desktop/deb/ stable main" \
  | sudo tee /etc/apt/sources.list.d/chrome-remote-desktop.list > /dev/null

sudo apt-get update

install_crd() {
  local extra=()
  if [ "${1:-}" = "norecommends" ]; then
    extra=(--no-install-recommends)
  fi
  sudo NEEDRESTART_MODE=l DEBIAN_FRONTEND=noninteractive apt-get install -y \
    "${extra[@]}" \
    -o Dpkg::Options::="--force-confdef" \
    -o Dpkg::Options::="--force-confold" \
    -o Dpkg::Use-Pty=0 \
    chrome-remote-desktop
}

echo -e "${C_YELLOW}[INFO] Installing chrome-remote-desktop...${C_NC}"
if ! install_crd; then
  # ---- Fallback: rejimen apt berubah (run 47277335036) ----
  # CRD 159 menaikkan minimum libxtst6 ke 2:1.2.5; candidate di noble
  # cuma 2:1.2.3. Solusi: pasang libxtst6 dari suite Ubuntu berikutnya
  # (questing/26.04) secara bedah — satu .deb, soname sama, semua
  # Depends-nya (libc6/libx11-6/libxext6/x11-common) terpenuhi di noble.
  # Versi & path dicari dinamis dari Packages questing supaya tahan bila
  # 26.04 me-release 1.2.6. apt tidak akan menurunkan versinya kembali.
  echo -e "${C_YELLOW}[WARN] apt gagal memasang CRD (dep libxtst6 kemungkinan terlalu lama di noble).${C_NC}"
  echo -e "${C_YELLOW}[INFO] Mencari libxtst6 di questing (26.04)...${C_NC}"
  PKG_URL=$(curl -fsSL --retry 3 \
    "http://azure.archive.ubuntu.com/ubuntu/dists/questing/main/binary-amd64/Packages.gz" \
    | zcat \
    | grep -A20 '^Package: libxtst6$' \
    | grep -m1 '^Filename: ' \
    | awk '{print $2}')
  if [ -z "$PKG_URL" ]; then
    echo -e "${C_RED}[FAIL] libxtst6 tidak ditemukan di index questing.${C_NC}"
    exit 1
  fi
  echo -e "${C_YELLOW}[INFO] Mengunduh ${PKG_URL}...${C_NC}"
  curl -fsSL --retry 3 -o /tmp/libxtst6-upgrade.deb \
    "http://azure.archive.ubuntu.com/ubuntu/${PKG_URL}"
  sudo dpkg -i /tmp/libxtst6-upgrade.deb
  rm -f /tmp/libxtst6-upgrade.deb
  echo -e "${C_YELLOW}[INFO] libxtst6 terpasang: $(dpkg-query -W -f='${Version}' libxtst6).${C_NC}"
  echo -e "${C_YELLOW}[INFO] Coba pasang chrome-remote-desktop lagi...${C_NC}"
  if ! install_crd; then
    echo -e "${C_YELLOW}[WARN] Masih gagal (kemungkinan Recommends pipewire tak terpenuhi di noble). Coba tanpa Recommends...${C_NC}"
    install_crd norecommends
  fi
fi

# Fail-fast final: launcher utama wajib ada. Sejak CRD 159 binary ada di
# /opt/google/chrome-remote-desktop/ (tidak ada lagi /usr/bin/...).
CRD_BIN=/opt/google/chrome-remote-desktop/chrome-remote-desktop
test -x "$CRD_BIN" || {
  echo -e "${C_RED}[FAIL] $CRD_BIN tidak ada setelah install.${C_NC}"
  exit 1
}

echo -e "${C_GREEN}[OK] Chrome Remote Desktop installed: $(dpkg-query -W -f='${Version}' chrome-remote-desktop).${C_NC}"
