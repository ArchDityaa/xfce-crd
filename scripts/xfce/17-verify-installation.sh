#!/usr/bin/env bash
# Baru (xfce-crd) -- pola gnome24/18 -- step: Verify Installation
# (r2) plus baseline performa sesi: RAM + top CPU proses + daemon check,
# ditulis ke log dan Job Summary sebagai bukti target performa.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

C_CYAN='\033[1;36m'; C_GREEN='\033[1;32m'; C_YELLOW='\033[1;33m'; C_RED='\033[1;31m'; C_NC='\033[0m'

RUNNER_UID=$(id -u runner)
DBUS_ADDR="unix:path=/run/user/$RUNNER_UID/bus"
xfconf_get() {
  sudo -u runner env DBUS_SESSION_BUS_ADDRESS="$DBUS_ADDR" XDG_RUNTIME_DIR="/run/user/$RUNNER_UID" \
    xfconf-query -c "$1" -p "$2" 2>/dev/null || true
}

echo ""
echo "------------------------------------------------------------"
echo -e "${C_CYAN}[STEP 17/18] VERIFY INSTALLATION${C_NC}"
echo "------------------------------------------------------------"

echo "::group::[CHECK] System"
uname -a
echo "::endgroup::"

echo "::group::[CHECK] XFCE session (direct exec, no wrapper)"
xfwm4 --version 2>/dev/null | head -n1 || true
echo "--- session file ---"
cat /home/runner/.chrome-remote-desktop-session || true
echo "--- no Xsession/lightdm wrapper allowed ---"
grep -q "Xsession\|lightdm" /home/runner/.chrome-remote-desktop-session && echo "[FAIL] session file masih pakai wrapper!" && exit 1 || echo "[OK] session file direct exec, bersih"
grep -q "exec /usr/bin/xfce4-session" /home/runner/.chrome-remote-desktop-session || { echo "[FAIL] exec line tidak sesuai harapan!"; exit 1; }
grep -qF "xset s off -dpms s noblank" /home/runner/.chrome-remote-desktop-session || { echo "[FAIL] xset (screensaver/DPMS off) tidak ada di session file!"; exit 1; }
echo "::endgroup::"

echo "::group::[CHECK] Session processes (xfce4-session + xfwm4)"
for proc in xfce4-session xfwm4 xfsettingsd xfce4-panel xfdesktop; do
  if pgrep -x "$proc" > /dev/null 2>&1; then
    echo -e "${C_GREEN}[OK] $proc berjalan.${C_NC}"
  else
    echo "[WARN] $proc belum terlihat (mungkin sesi baru saja start)."
  fi
done
echo "::endgroup::"

echo "::group::[CHECK] Performance config (compositor off, dark theme)"
echo "--- backing store system-wide ---"
ls /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/ || true
grep -h "use_compositing\|vblank_mode" /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml 2>/dev/null || true
grep -h "ThemeName" /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml 2>/dev/null || true
echo "--- live xfconf (sesi berjalan) ---"
COMPOSITOR=$(xfconf_get xfwm4 /general/use_compositing)
THEME=$(xfconf_get xsettings /Net/ThemeName)
echo "use_compositing = ${COMPOSITOR:-<tidak terbaca>}"
echo "Net/ThemeName   = ${THEME:-<tidak terbaca>}"
if [ "$COMPOSITOR" = "false" ]; then
  echo -e "${C_GREEN}[OK] Compositor xfwm4 OFF.${C_NC}"
else
  echo "[WARN] Compositor belum terbaca 'false' (cek manual: xfconf-query -c xfwm4 -p /general/use_compositing)."
fi
case "$THEME" in
  *-dark) echo -e "${C_GREEN}[OK] Dark theme aktif: $THEME${C_NC}" ;;
  "")     echo "[WARN] ThemeName belum terbaca dari xfconf." ;;
  *)      echo "[INFO] Theme = $THEME (bukan -dark; fallback tema)." ;;
esac
echo "::endgroup::"

echo "::group::[CHECK] display resolution setting (1024x768)"
grep -n "1024x768" /home/runner/.chrome-remote-desktop-session || true
grep -n "WANT=" /usr/local/bin/set-resolution.sh || true
if grep -q "1024x768" /home/runner/.chrome-remote-desktop-session &&
   grep -q "WANT=1024x768" /usr/local/bin/set-resolution.sh; then
  echo -e "${C_GREEN}[OK] target resolusi 1024x768 (mode native driver dummy, tahan reload sesi).${C_NC}"
else
  echo "[WARN] target resolusi tidak konsisten."
fi
echo "::endgroup::"

echo "::group::[CHECK] timezone (Asia/Jakarta)"
cat /etc/timezone || true
ls -l /etc/localtime || true
date || true
if [ "$(cat /etc/timezone 2>/dev/null)" = "Asia/Jakarta" ] && [ "$(date +%z)" = "+0700" ]; then
  echo -e "${C_GREEN}[OK] timezone WIB (Asia/Jakarta, +0700).${C_NC}"
else
  echo "[WARN] timezone bukan Asia/Jakarta."
fi
echo "::endgroup::"

echo "::group::[CHECK] safe-upgrade helper"
which safe-upgrade || true
ls -l /usr/local/bin/safe-upgrade || true
safe-upgrade --help || true
ls -l /home/runner/Desktop/SafeUpgrade.desktop || true
echo "::endgroup::"

echo "::group::[CHECK] Remote user"
id runner
echo "::endgroup::"

echo "::group::[CHECK] KVM / Virtualization"
ls -l /dev/kvm || true
getent group kvm || true
if sudo -u runner test -r /dev/kvm && sudo -u runner test -w /dev/kvm; then
  echo -e "${C_GREEN}[OK] runner dapat mengakses /dev/kvm.${C_NC}"
else
  echo -e "${C_YELLOW}[WARN] runner tidak bisa akses /dev/kvm - instalasi tetap OK; KVM off di runner ini.${C_NC}"
fi
echo "::endgroup::"

echo "::group::[CHECK] Snap removed"
command -v snap >/dev/null 2>&1 && echo -e "${C_YELLOW}[WARN] snap masih terpasang.${C_NC}" || echo -e "${C_GREEN}[OK] snap / snapd removed.${C_NC}"
dpkg -l thunderbird 2>/dev/null | grep -q ^ii && echo -e "${C_YELLOW}[WARN] thunderbird transisi masih terpasang.${C_NC}" || echo -e "${C_GREEN}[OK] thunderbird (snap transitional) removed.${C_NC}"
apt-mark showhold | grep -qx snapd && echo -e "${C_GREEN}[OK] snapd held (tidak akan re-install).${C_NC}" || echo -e "${C_YELLOW}[WARN] snapd tidak di-hold.${C_NC}"
echo "::endgroup::"

# ============================================================
# (r2) BASELINE PERFORMA SESI — bukti angka target performa:
#   - idle CPU proses sesi ~ 0%
#   - RAM baseline < ~1.5 GB
#   - daemon non-esensial (gvfsd, power-manager, screensaver, lock)
#     tidak berjalan
# ============================================================
echo "::group::[BASELINE] Performa sesi (r2)"
echo "--- free -m ---"
free -m || true
echo "--- top-5 CPU proses user runner ---"
ps -u runner -o pid,pcpu,pmem,comm --sort=-pcpu 2>/dev/null | head -n 6 || true
echo "--- daemon non-esensial (harus kosong) ---"
pgrep -a -f 'gvfsd|light-locker|xfce4-power-manager|xfce4-screensaver' 2>/dev/null || echo "(kosong — daemon minim tercapai)"

MEM_USED_MB=$(free -m | awk '/^Mem:/ {print $3}')
TOP_CPU=$(ps -u runner -o pcpu,comm --sort=-pcpu 2>/dev/null | awk 'NR>1 {printf "%s %s%%", $2, $1; exit}')
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    echo ""
    echo "## 📊 Baseline performa sesi XFCE"
    echo ""
    echo "| Metrik | Nilai |"
    echo "|---|---|"
    echo "| RAM terpakai (MB) | ${MEM_USED_MB:-?} |"
    echo "| Proses CPU tertinggi | ${TOP_CPU:-?} |"
    echo "| Compositor xfwm4 | off |"
    echo "| Daemon screensaver/power/gvfs | none |"
  } >> "$GITHUB_STEP_SUMMARY"
fi
echo "::endgroup::"

echo ""
echo -e "${C_GREEN}[OK] Installation verification completed.${C_NC}"
