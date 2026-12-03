# shellcheck shell=bash
# Shared by every script of the AppImage edition (installed under ~/.local/share/wiresx)
#   Paths, messages (i18n.sh), the radio cable / HRI-200 lookup, and small helpers.
#   Nothing here touches the host system: everything stays in the user's home.

# Always where this file is (never taken from the environment: the AppImage's copy and the installed copy differ)
WX_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WX_BIN="$WX_ROOT/bin"
WX_SHARE="$WX_ROOT/share"
WX_RUNTIME="$WX_ROOT/runtime"
WX_CONF_DIR="$HOME/.config/wiresx-lab"
LAB="$HOME/wiresx-lab"
LOGS="$LAB/logs"
WX_STATE_DIR="$HOME/.cache/wiresx-lab"
export WX_ROOT

# Wine / box64 settings left in the user's shell (WINEDLLOVERRIDES, BOX64_DYNAREC, ...) must not change
# how WIRES-X runs. They are dropped once, when the first kit script starts; settings that the kit's own
# scripts pass to each other afterwards are kept (WX_ENV_CLEAN=1). WX_KEEP_ENV=1 keeps them (for debugging).
if [ "${WX_ENV_CLEAN:-0}" != 1 ] && [ "${WX_KEEP_ENV:-0}" != 1 ]; then
  for _v in $(compgen -e); do
    case "$_v" in WINE* | BOX64_* | BOX86_*) unset "$_v" ;; esac
  done
  unset _v
fi
export WX_ENV_CLEAN=1

# The WIRES-X folder (Wine prefix) is always ~/.wine-wiresx, the same as the Raspberry Pi kit.
# A WINEPREFIX left in the user's shell settings is ignored on purpose.
export WINEPREFIX="${WX_WINEPREFIX:-$HOME/.wine-wiresx}"

# COM port names inside the WIRES-X folder (the same as the Raspberry Pi kit)
COM_PORT="COM3"   # PDN (Prolific USB serial cable)
COM_HRI="COM4"    # HRI-200

# shellcheck source=i18n.sh
. "$WX_ROOT/lib/i18n.sh"

# When started from SSH and the like, show windows on the local screen (:0)
wx_display_fix() {
  if [ -z "${DISPLAY:-}" ] && [ -S /tmp/.X11-unix/X0 ]; then
    export DISPLAY=:0
    [ -z "${XAUTHORITY:-}" ] && [ -f "$HOME/.Xauthority" ] && export XAUTHORITY="$HOME/.Xauthority"
  fi
}

wx_version() { cat "$WX_SHARE/VERSION" 2>/dev/null || echo "?"; }

# ---------------------------------------------------------------- radio cable / HRI-200
# USB vendor ID of a tty device (lowercase, e.g. 067b), empty when it is not a USB device
wx_tty_vid() {
  local n p i
  n=$(basename "$(readlink -f "$1" 2>/dev/null || echo "$1")")
  p=$(readlink -f "/sys/class/tty/$n/device" 2>/dev/null) || return 0
  for i in 1 2 3 4 5 6; do
    [ -n "$p" ] && [ "$p" != / ] || return 0
    if [ -f "$p/idVendor" ]; then tr '[:upper:]' '[:lower:]' <"$p/idVendor"; return 0; fi
    p=$(dirname "$p")
  done
}

# Path to use for a device kind (pdn / hri200). Order (agreed with the Raspberry Pi kit):
#   1. /dev/wiresx (PDN) or /dev/wiresx-hri (HRI-200)  … fixed names made by udev, if any
#   2. /dev/serial/by-id/…                            … fixed names made from the product and serial number
#   3. /dev/ttyUSB* / /dev/ttyACM*
# PDN: a Prolific cable (067b) first; with no Prolific cable, any other USB serial that is not the HRI-200.
# Prints nothing when the device is not connected.
wx_find_port() {
  local kind="$1" fixed vid l t v first=""
  case "$kind" in
    pdn) fixed=/dev/wiresx; vid=067b ;;
    hri200) fixed=/dev/wiresx-hri; vid=26aa ;;
    *) return 2 ;;
  esac
  [ -e "$fixed" ] && { echo "$fixed"; return 0; }
  for l in /dev/serial/by-id/*; do
    [ -e "$l" ] || continue
    v=$(wx_tty_vid "$l")
    [ "$v" = "$vid" ] && { echo "$l"; return 0; }
    [ "$kind" = pdn ] && [ -z "$first" ] && [ "$v" != 26aa ] && [ -n "$v" ] && first="$l"
  done
  for t in /dev/ttyUSB* /dev/ttyACM*; do
    [ -e "$t" ] || continue
    v=$(wx_tty_vid "$t")
    [ "$v" = "$vid" ] && { echo "$t"; return 0; }
    [ "$kind" = pdn ] && [ -z "$first" ] && [ "$v" != 26aa ] && [ -n "$v" ] && first="$t"
  done
  [ -n "$first" ] && echo "$first"
  return 0
}
wx_have_hri() { [ -n "$(wx_find_port hri200)" ] || grep -qsx 26aa /sys/bus/usb/devices/*/idVendor; }
wx_have_pdn() { [ -n "$(wx_find_port pdn)" ]; }

# Group that owns serial ports on this distribution (dialout on Debian/Fedora/openSUSE, uucp on Arch)
wx_serial_group() {
  local g t
  for t in /dev/ttyUSB0 /dev/ttyACM0 /dev/ttyS0; do
    [ -e "$t" ] || continue
    g=$(stat -c %G "$t" 2>/dev/null)
    [ -n "$g" ] && [ "$g" != root ] && { echo "$g"; return; }
  done
  for g in dialout uucp; do getent group "$g" >/dev/null 2>&1 && { echo "$g"; return; }; done
  echo dialout
}

# ---------------------------------------------------------------- Wine's language for WIRES-X
# The Japanese WIRES-X needs ja_JP.UTF-8, the international (English) WIRES-X uses en_US.UTF-8.
# wx-install-wiresx records which one was installed in ~/.config/wiresx-lab/wine.conf.
wx_wine_lang() {
  local v=""
  [ -f "$WX_CONF_DIR/wine.conf" ] && v=$(sed -n 's/^WX_WINE_LANG="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' "$WX_CONF_DIR/wine.conf" | tail -1)
  if [ -z "$v" ]; then
    if [ "$WX_UI_LANG" = ja ]; then v=ja_JP.UTF-8; else v=en_US.UTF-8; fi
  fi
  echo "$v"
}
wx_locale_ok() {   # $1 = ja_JP.UTF-8 など
  local want; want=$(echo "${1%%.*}" | tr '[:upper:]' '[:lower:]')
  locale -a 2>/dev/null | tr '[:upper:]' '[:lower:]' | grep -q "^${want}\.utf-\{0,1\}8$"
}

# ---------------------------------------------------------------- misc
wx_running() { pgrep -if 'wires-x\.exe' >/dev/null 2>&1; }
wx_have_python() { command -v python3 >/dev/null 2>&1; }
wx_xwin() { python3 "$WX_SHARE/x11/wxwin.py" "$@"; }   # X11 window helper (no xdotool / wmctrl needed)

# ---------------------------------------------------------------- continuing after a restart
# Some settings (Raspberry Pi 5's 4K page kernel, the X11 desktop for Japanese input) work only after a
# restart. A login entry runs wx-resume once after it: it reports whether they worked and continues.
WX_RESUME_ENTRY="$HOME/.config/autostart/wiresx-lab-resume.desktop"
wx_resume_pending() { [ -f "$WX_RESUME_ENTRY" ]; }
wx_resume_reasons() { cat "$WX_STATE_DIR/resume" 2>/dev/null || true; }
wx_page_ok() { [ "$(uname -m)" = x86_64 ] || [ "$(getconf PAGESIZE)" = 4096 ]; }
