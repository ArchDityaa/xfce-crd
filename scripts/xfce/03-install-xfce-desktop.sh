#!/usr/bin/env bash
# Baru (xfce-crd) -- step: Install XFCE Desktop
# Paket minimal, performance-first (r2): tanpa xfce4-goodies,
# tanpa power-manager/screensaver (diganti xset), tanpa gvfs-backends
# (trash/jaringan Thunar nonaktif), tanpa nm-applet.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

C_CYAN='\033[1;36m'; C_GREEN='\033[1;32m'; C_YELLOW='\033[1;33m'; C_NC='\033[0m'
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=l
export NEEDRESTART_SUSPEND=1

echo ""
echo "------------------------------------------------------------"
echo -e "${C_CYAN}[STEP 03/18] INSTALL XFCE DESKTOP${C_NC}"
echo "------------------------------------------------------------"

# Blokir snapd + deb transisi (thunderbird/firefox -> snap) — pola yang
# sama dengan gnome24. Ketiganya hanya Recommends, jadi aman di-skip.
sudo install -D -m 0644 "$REPO_ROOT/assets/xfce/apt/99-no-snap.pref" /etc/apt/preferences.d/99-no-snap.pref

echo -e "${C_YELLOW}[INFO] Installing minimal XFCE desktop (performance-first)...${C_NC}"
sudo apt-get install -y \
  -o Dpkg::Options::="--force-confdef" \
  -o Dpkg::Options::="--force-confold" \
  -o Dpkg::Use-Pty=0 \
  xfce4 \
  xfce4-terminal \
  thunar \
  xfce4-whiskermenu-plugin \
  xfce4-pulseaudio-plugin \
  dbus-x11 \
  xdg-user-dirs \
  x11-xserver-utils \
  adwaita-icon-theme

# Daemon non-esensial di headless CRD (r2): tugasnya digantikan `xset`
# di session script; gvfs (trash/jaringan Thunar) hanya menambah daemon
# gvfsd*; nm-applet hanya makan tray+CPU. Purge bila Recommends
# menariknya ikut terpasang (Thunar tetap jalan tanpa gvfs).
echo -e "${C_YELLOW}[INFO] Purging screensaver/power/gvfs daemons (daemon minim, 0% CPU idle)...${C_NC}"
sudo apt-get purge -y light-locker xfce4-power-manager xfce4-screensaver \
  gvfs-daemons gvfs-backends gvfs-fuse network-manager-gnome || true
sudo apt-get autoremove -y || true

echo -e "${C_YELLOW}[INFO] Installed XFCE packages:${C_NC}"
dpkg-query -W -f='  ${Package}\t${Version}\n' \
  xfce4-session xfwm4 xfce4-panel xfdesktop4 thunar xfce4-terminal 2>/dev/null || true

# Fail-fast ringan: komponen inti wajib ada.
for bin in /usr/bin/xfce4-session /usr/bin/xfwm4 /usr/bin/xfce4-panel /usr/bin/thunar; do
  if [ ! -x "$bin" ]; then
    echo -e "${C_RED}[FAIL] $bin tidak ada setelah install.${C_NC}"
    exit 1
  fi
done

echo -e "${C_GREEN}[OK] Minimal XFCE desktop installed (no goodies/power-manager/screensaver/gvfs).${C_NC}"
