# shellcheck shell=bash
# Dialog helpers (from the Raspberry Pi kit's lib/ui.sh)
#   yad (GTK3): the host's yad first, then the yad bundled in the kit (uses the host's GTK3).
#   Without yad, zenity is used (some screens are simplified). Without either, ui_have is false
#   and the scripts ask in the terminal instead.
#   Callers set UI_CLASS (window name) and UI_TITLE (title) before sourcing.
# Needs common.sh (WX_RUNTIME, _t).
UI_CLASS="${UI_CLASS:-wiresx-lab}"
UI_TITLE="${UI_TITLE:-WIRES-X}"
UI_ICON="${UI_ICON:-wiresx-lab}"
wx_display_fix

# Which yad to use (empty = none). The bundled one is used only if it starts (it needs GTK3).
wx_find_yad() {
  local y v
  y=$(command -v yad 2>/dev/null || true)
  # (yad --version exits with 252 even when it works, so look at its output)
  if [ -z "$y" ] && [ -x "$WX_RUNTIME/tools/yad" ] && [ -n "${DISPLAY:-}" ]; then
    v=$("$WX_RUNTIME/tools/yad" --version 2>/dev/null || true)
    [[ "$v" =~ ^[0-9] ]] && y="$WX_RUNTIME/tools/yad"
  fi
  echo "$y"
}
WX_YAD=$(wx_find_yad)   # not exported: the AppImage's yad disappears when the installer ends
WX_ZENITY=$(command -v zenity 2>/dev/null || true)

ui_have() { [ -n "${DISPLAY:-}" ] && { [ -n "$WX_YAD" ] || [ -n "$WX_ZENITY" ]; }; }
ui_yad() { [ -n "${DISPLAY:-}" ] && [ -n "$WX_YAD" ]; }
# UI_ONTOP=1 keeps the window in front of the others
# GTK cannot read UTF-8 text under a non-UTF-8 locale (e.g. LANG=C); use C.UTF-8 for the dialogs then
WX_UI_ENV=()
case "$(locale charmap 2>/dev/null)" in UTF-8|utf8) ;; *) WX_UI_ENV=(LC_ALL=C.UTF-8) ;; esac
_yad() { env "${WX_UI_ENV[@]}" "$WX_YAD" --class="$UI_CLASS" --name="$UI_CLASS" --window-icon="$UI_ICON" --title="$UI_TITLE" --center ${UI_ONTOP:+--on-top} "$@" 2>>"${UI_ERRLOG:-/dev/null}"; }
_zen() { env "${WX_UI_ENV[@]}" "$WX_ZENITY" --title="$UI_TITLE" "$@" 2>/dev/null; }
_esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }
_escl() { printf '%s' "$1" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }   # list columns (they do not convert \)

# ui_info / ui_warn / ui_error "text"
_msg() {
  local img="$1" text="$2"
  if [ -n "$WX_YAD" ]; then _yad --image="$img" --text="$(_esc "$text")" --width=460 --button="$(_t ui_ok):0" --fixed
  else case "$img" in dialog-error) _zen --error --width 460 --text "$text" ;; dialog-warning) _zen --warning --width 460 --text "$text" ;; *) _zen --info --width 460 --text "$text" ;; esac; fi
}
ui_info() { _msg dialog-information "$1"; }
ui_warn() { _msg dialog-warning "$1"; }
ui_error() { _msg dialog-error "$1"; }

# ui_question "text" "yes button" "no button" → 0 for yes
ui_question() {
  local text="$1" ok="${2:-$(_t ui_yes)}" ng="${3:-$(_t ui_no)}"
  if [ -n "$WX_YAD" ]; then _yad --image=dialog-question --text="$(_esc "$text")" --width=480 --fixed \
      --button="$ng:1" --button="$ok:0"
  else _zen --question --width 480 --text "$text" --ok-label "$ok" --cancel-label "$ng"; fi
}

# ui_file "title" "start folder" → path
ui_file() {
  local t="$UI_TITLE" rc; UI_TITLE="$1"
  if [ -n "$WX_YAD" ]; then _yad --file --filename="$2" --width=760 --height=520 --button="$(_t ui_cancel):1" --button="$(_t ui_select):0"
  else _zen --file-selection --filename "$2"; fi
  rc=$?; UI_TITLE="$t"; return $rc
}

# Progress: pipe the output of a command   cmd 2>&1 | ui_progress "text"
ui_progress() {
  if [ -n "$WX_YAD" ]; then sed -u 's/^/#/' | _yad --progress --pulsate --auto-close --no-buttons --width=560 --text="$(_esc "$1")"
  else sed -u 's/^/# /' | _zen --progress --pulsate --auto-close --no-cancel --width 560 --text "$1"; fi
}

# Long text (a file) with an OK button: ui_textfile "explanation" file
ui_textfile() {
  if [ -n "$WX_YAD" ]; then _yad --text-info --filename="$2" --text="$(_esc "$1")" --width=760 --height=520 --fontname="Monospace 10" --button="$(_t ui_close):0"
  else _zen --text-info --filename "$2" --width 760 --height 520; fi
}

# Checklist: ui_checklist "text" TRUE|FALSE "item" … → the chosen items, one per line
#   returns 1 when cancelled
ui_checklist() {
  local text="$1"; shift
  if [ -n "$WX_YAD" ]; then
    _yad --list --checklist --text="$(_esc "$text")" --width=720 --height=360 --column="" --column="$(_t ui_item)" \
      --print-column=2 --separator="" --button="$(_t ui_cancel):1" --button="$(_t ui_ok):0" "$@"
  else
    _zen --list --checklist --width 720 --height 360 --text "$text" --column "" --column "$(_t ui_item)" --separator=$'\n' "$@"
  fi
}
