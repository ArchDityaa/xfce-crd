#!/usr/bin/env bash
# Baru (xfce-crd, r2) -- step: Configure XFCE Performance
#
# Compositor xfwm4 OFF + vsync OFF + event/input sounds OFF via xfconf.
# Sesi CRD memakai software rendering (llvmpipe): compositor memaksa
# repaint berlapis (bayangan/transisi) = paling boros CPU. Compositor
# off = redraw paling tipis, mouse terasa paling responsif di stream.
#
# Nilai ditulis ke backing store XML system-wide
# (/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/) via scripts/xfce/lib/
# xfconf-set.py — file distro yang sudah ada di-edit di tempat, jadi
# default Ubuntu lain tetap. xfconfd membacanya saat sesi start.
#
# Konsekuensi (disengaja & didokumentasikan): tanpa bayangan/transisi.
# Cara aktifkan kembali dari dalam sesi:
#   xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s true
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

C_CYAN='\033[1;36m'; C_GREEN='\033[1;32m'; C_YELLOW='\033[1;33m'; C_RED='\033[1;31m'; C_NC='\033[0m'

echo ""
echo "------------------------------------------------------------"
echo -e "${C_CYAN}[STEP 12/18] CONFIGURE XFCE PERFORMANCE${C_NC}"
echo "------------------------------------------------------------"

XFCONF_SET="$SCRIPT_DIR/lib/xfconf-set.py"
test -f "$XFCONF_SET" || { echo -e "${C_RED}[FAIL] lib/xfconf-set.py tidak ditemukan.${C_NC}"; exit 1; }

echo -e "${C_YELLOW}[INFO] Compositor xfwm4 OFF (redraw tipis di llvmpipe)...${C_NC}"
python3 "$XFCONF_SET" xfwm4 general/use_compositing bool false
python3 "$XFCONF_SET" xfwm4 general/vblank_mode int 0

echo -e "${C_YELLOW}[INFO] Event/input sounds OFF (tanpa daemon suara aktif)...${C_NC}"
python3 "$XFCONF_SET" xsettings Net/EnableEventSounds bool false
python3 "$XFCONF_SET" xsettings Net/EnableInputFeedbackSounds bool false

echo -e "${C_YELLOW}[INFO] Readback backing store...${C_NC}"
for needle in \
  'name="use_compositing" type="bool" value="false"' \
  'name="vblank_mode" type="int" value="0"' \
  'name="EnableEventSounds" type="bool" value="false"' \
  'name="EnableInputFeedbackSounds" type="bool" value="false"'; do
  if ! grep -rqF "$needle" /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/; then
    echo -e "${C_RED}[FAIL] properti tidak tersimpan: $needle${C_NC}"
    exit 1
  fi
done

echo -e "${C_GREEN}[OK] XFCE performance config tersimpan (compositor off, vsync off, sounds off).${C_NC}"
