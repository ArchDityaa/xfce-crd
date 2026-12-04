#!/usr/bin/env bash
# Baru (xfce-crd) -- pola gnome24/10 -- step: Configure CRD XFCE Session
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

C_CYAN='\033[1;36m'; C_GREEN='\033[1;32m'; C_YELLOW='\033[1;33m'; C_RED='\033[1;31m'; C_NC='\033[0m'

echo ""
echo "------------------------------------------------------------"
echo -e "${C_CYAN}[STEP 11/18] CONFIGURE CRD XFCE SESSION${C_NC}"
echo "------------------------------------------------------------"

echo -e "${C_YELLOW}[INFO] Available X sessions...${C_NC}"
ls /usr/share/xsessions/*.desktop || true
grep -h "^Exec=" /usr/share/xsessions/*.desktop || true

echo -e "${C_YELLOW}[INFO] Fail-fast: binary wajib harus ada...${C_NC}"
test -x /usr/bin/xfce4-session || { echo -e "${C_RED}[FAIL] /usr/bin/xfce4-session missing.${C_NC}"; exit 1; }
test -x /usr/bin/xfwm4 || { echo -e "${C_RED}[FAIL] /usr/bin/xfwm4 missing.${C_NC}"; exit 1; }

RUNNER_UID=$(id -u runner)
echo -e "${C_YELLOW}[INFO] runner UID=$RUNNER_UID${C_NC}"
sudo mkdir -p "/run/user/$RUNNER_UID"
sudo chown runner:runner "/run/user/$RUNNER_UID"
sudo chmod 700 "/run/user/$RUNNER_UID"

echo -e "${C_YELLOW}[INFO] Writing .chrome-remote-desktop-session (direct absolute-path exec + xset + retry xrandr)...${C_NC}"
sed -e "s|@RUNNER_UID@|$RUNNER_UID|g" \
  "$REPO_ROOT/assets/xfce/session/chrome-remote-desktop-session.in" \
  | sudo -u runner tee /home/runner/.chrome-remote-desktop-session > /dev/null

sudo chown runner:runner \
  /home/runner/.chrome-remote-desktop-session

sudo chmod +x \
  /home/runner/.chrome-remote-desktop-session

echo -e "${C_YELLOW}[INFO] Creating autostart fallback (set-resolution.sh re-apply 1024x768 after session start)...${C_NC}"
sudo install -D -m 0755 "$REPO_ROOT/scripts/xfce/set-resolution.sh" /usr/local/bin/set-resolution.sh
sudo chmod +x /usr/local/bin/set-resolution.sh
sudo -u runner mkdir -p /home/runner/.config/autostart
sudo install -D -m 0644 -o runner -g runner "$REPO_ROOT/assets/xfce/autostart/set-resolution.desktop" /home/runner/.config/autostart/set-resolution.desktop

echo "------------------------------------------------------------"
cat /home/runner/.chrome-remote-desktop-session || true
echo "------------------------------------------------------------"
echo -e "${C_YELLOW}[INFO] Final check: no Xsession/lightdm wrapper allowed...${C_NC}"
if grep -q "Xsession\|lightdm" /home/runner/.chrome-remote-desktop-session; then
  echo -e "${C_RED}[FAIL] session file masih mengandung Xsession/lightdm.${C_NC}"
  exit 1
fi

echo -e "${C_YELLOW}[INFO] Final check: env software rendering + xset wajib ada...${C_NC}"
for needle in "LIBGL_ALWAYS_SOFTWARE=1" "vblank_mode=0" "xset s off -dpms s noblank" "exec /usr/bin/xfce4-session"; do
  if ! grep -qF "$needle" /home/runner/.chrome-remote-desktop-session; then
    echo -e "${C_RED}[FAIL] session file tidak mengandung: $needle${C_NC}"
    exit 1
  fi
done

echo -e "${C_GREEN}[OK] XFCE session configured for CRD (direct exec xfce4-session).${C_NC}"
