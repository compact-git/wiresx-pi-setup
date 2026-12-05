# shellcheck shell=bash
# Messages in Japanese and English (share/i18n/ja.msg, en.msg)
#   File format: one "key=text" per line, no quotes. Lines starting with # are comments.
#   The text is a printf format: \n is a line break, % itself is written %%.
#   _t key [args...]   prints the text (no trailing newline)
#   _tl key [args...]  prints the text and a newline
# The UI language is decided once, before any script changes LANG / LC_ALL for Wine,
# and is exported as WX_UI_LANG so that child scripts use the same language.

wx_ui_lang() {
  local v=""
  case "${WX_UI_LANG:-}" in ja|en) echo "$WX_UI_LANG"; return ;; esac
  if [ -f "$HOME/.config/wiresx-lab/ui.conf" ]; then
    v=$(sed -n 's/^WX_UI_LANG="\{0,1\}\([a-z]*\)"\{0,1\}$/\1/p' "$HOME/.config/wiresx-lab/ui.conf" | tail -1)
    case "$v" in ja|en) echo "$v"; return ;; esac
  fi
  for v in "${LC_ALL:-}" "${LC_MESSAGES:-}" "${LANG:-}"; do
    [ -n "$v" ] || continue
    case "$v" in ja*) echo ja ;; *) echo en ;; esac
    return
  done
  echo en
}

declare -gA WXMSG=()
wx_load_msgs() {
  local f line
  WXMSG=()
  for f in "$WX_SHARE/i18n/en.msg" "$WX_SHARE/i18n/$WX_UI_LANG.msg"; do
    [ -f "$f" ] || continue
    while IFS= read -r line || [ -n "$line" ]; do
      case "$line" in '' | '#'*) continue ;; esac
      WXMSG["${line%%=*}"]="${line#*=}"
    done <"$f"
  done
}

# shellcheck disable=SC2059
_t() { local k="$1"; shift; printf -- "${WXMSG[$k]:-$k}" "$@"; }
# A message on its own line. On a terminal (or WX_COLOR=1; NO_COLOR turns it off) the marks are coloured
# like the Raspberry Pi kit: headings (===) cyan, [OK] green, [!] / [注意] / [Note] yellow, [NG] / [Error] red
_tl() {
  local m; m=$(_t "$@")
  if [ -z "${NO_COLOR:-}" ] && { [ -t 1 ] || [ "${WX_COLOR:-}" = 1 ]; }; then
    case "$m" in
      ===*) m=$'\e[96m'"$m"$'\e[0m' ;;
      *"[OK]"*) m="${m/\[OK\]/$'\e[32m'[OK]$'\e[0m'}" ;;
      *"[NG]"*) m="${m/\[NG\]/$'\e[31m'[NG]$'\e[0m'}" ;;
      *"[Error]"*) m="${m/\[Error\]/$'\e[31m'[Error]$'\e[0m'}" ;;
      *"[!]"*) m="${m/\[!\]/$'\e[33m'[!]$'\e[0m'}" ;;
      *"[注意]"*) m="${m/\[注意\]/$'\e[33m'[注意]$'\e[0m'}" ;;
      *"[Note]"*) m="${m/\[Note\]/$'\e[33m'[Note]$'\e[0m'}" ;;
    esac
  fi
  printf '%s\n' "$m"
}

WX_UI_LANG=$(wx_ui_lang)
export WX_UI_LANG
wx_load_msgs
