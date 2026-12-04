#!/usr/bin/env bash
# Baru (xfce-crd, r2) -- step: Configure Dark Theme (vanilla)
#
# Pengganti step Catppuccin gnome24: tema vanilla + dark OTOMATIS via
# xfconf — TANPA unduhan tema, TANPA icon theme besar (Papirus ±100 MB).
# GTK theme: Adwaita-dark (fallback Greybird-dark / Xfce-dark / Adwaita /
# Xfce bila tidak ada). Ikon & kursor: default. xfwm4 theme mengikuti
# nama yang sama (bila xfwm4 tidak punya tema dengan nama itu, xfwm4
# memakai tema default-nya — aman).
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

C_CYAN='\033[1;36m'; C_GREEN='\033[1;32m'; C_YELLOW='\033[1;33m'; C_RED='\033[1;31m'; C_NC='\033[0m'

echo ""
echo "------------------------------------------------------------"
echo -e "${C_CYAN}[STEP 14/18] CONFIGURE DARK THEME (vanilla)${C_NC}"
echo "------------------------------------------------------------"

XFCONF_SET="$SCRIPT_DIR/lib/xfconf-set.py"
test -f "$XFCONF_SET" || { echo -e "${C_RED}[FAIL] lib/xfconf-set.py tidak ditemukan.${C_NC}"; exit 1; }

THEME=""
for t in Adwaita-dark Greybird-dark Xfce-dark Adwaita Xfce; do
  if [ -d "/usr/share/themes/$t" ]; then
    THEME="$t"
    break
  fi
done

if [ -z "$THEME" ]; then
  echo -e "${C_RED}[FAIL] tidak ada tema dikenal di /usr/share/themes.${C_NC}"
  ls /usr/share/themes || true
  exit 1
fi
echo -e "${C_YELLOW}[INFO] Tema dipilih: $THEME${C_NC}"

python3 "$XFCONF_SET" xsettings Net/ThemeName string "$THEME"
python3 "$XFCONF_SET" xfwm4 general/theme string "$THEME"

# Ikon & kursor: default distro (sengaja tidak di-set — r2 vanilla).
echo -e "${C_YELLOW}[INFO] Ikon/kursor: default (tanpa unduhan tema).${C_NC}"

echo -e "${C_YELLOW}[INFO] Readback backing store...${C_NC}"
SAVED=$(grep -oP '(?<=name="ThemeName" type="string" value=")[^"]+' \
  /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml 2>/dev/null || true)
if [ "$SAVED" = "$THEME" ]; then
  echo -e "${C_GREEN}[OK] Dark theme '$THEME' tersimpan di xfconf (GTK + xfwm4).${C_NC}"
else
  echo -e "${C_RED}[FAIL] ThemeName tidak tersimpan dengan benar (dapat: '${SAVED:-kosong}').${C_NC}"
  cat /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml || true
  exit 1
fi
