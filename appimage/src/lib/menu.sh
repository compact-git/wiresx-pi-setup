#!/usr/bin/env bash
# Menu items, the WIRES-X submenu, and the other files the kit puts in your home folder
#   menu.sh install   … create them (also used when updating)
#   menu.sh remove    … remove exactly the files listed in the record (installed-files)
# Only the kit's own files are created; other applications' menu items and settings are not touched.
#   ~/.local/share/applications/wiresx-lab-*.desktop          menu items
#   ~/.config/menus/applications-merged/wiresx.menu           the WIRES-X submenu (freedesktop "merged" menu)
#   ~/.local/share/desktop-directories/wiresx.directory       its name and icon
#   ~/.local/share/icons/hicolor/scalable/apps/wiresx-lab.svg
#   ~/.config/wireplumber/…/…wiresx-hri200…                  HRI-200 audio device name for WIRES-X (that device only)
#   ~/.local/bin/wiresx, wx-…                                 commands (only where no other file has the name)
set -uo pipefail
# shellcheck source=common.sh
. "$(dirname "$(readlink -f "$0")")/common.sh"
REC="$WX_ROOT/installed-files"
APPS="$HOME/.local/share/applications"

put() {   # $1 = destination; the content comes from stdin. Recorded for removal.
  mkdir -p "$(dirname "$1")"
  cat >"$1"
  grep -qxF "$1" "$REC" 2>/dev/null || echo "$1" >>"$REC"
}

do_install() {
  touch "$REC"
  local f name icon_line keep
  for f in "$WX_SHARE"/applications/*.desktop.in; do
    name=$(basename "${f%.in}")
    keep=""
    # Keep WIRES-X's own icon taken by wx-install-wiresx
    if [ "$name" = wiresx-lab-wiresx.desktop ] && [ -f "$APPS/$name" ]; then
      icon_line=$(sed -n 's/^Icon=//p' "$APPS/$name" | head -1)
      [ -f "$icon_line" ] && keep="$icon_line"
    fi
    sed -e "s|@BIN@|$WX_BIN|g" -e "s|@ICON@|${keep:-wiresx-lab}|g" "$f" | put "$APPS/$name"
  done
  put "$HOME/.local/share/icons/hicolor/scalable/apps/wiresx-lab.svg" <"$WX_SHARE/icons/wiresx-lab.svg"
  put "$HOME/.config/menus/applications-merged/wiresx.menu" <"$WX_SHARE/menu/wiresx.menu"
  put "$HOME/.local/share/desktop-directories/wiresx.directory" <"$WX_SHARE/menu/wiresx.directory"
  # HRI-200: WIRES-X looks for its audio device by this exact name (WirePlumber 0.5 and 0.4)
  put "$HOME/.config/wireplumber/wireplumber.conf.d/50-wiresx-hri200.conf" <"$WX_SHARE/audio/50-wiresx-hri200.conf"
  put "$HOME/.config/wireplumber/main.lua.d/51-wiresx-hri200.lua" <"$WX_SHARE/audio/51-wiresx-hri200.lua"
  # Commands in ~/.local/bin (often in PATH). A file that is not the kit's is left alone.
  mkdir -p "$HOME/.local/bin"
  for name in wiresx wx-check wx-settings wx-install-wiresx wx-autostart wx-prefix wx-wine wx-wineserver wx-uninstall; do
    f="$HOME/.local/bin/$name"
    if [ -e "$f" ] || [ -L "$f" ]; then
      case "$(readlink "$f" 2>/dev/null)" in "$WX_BIN/"*) ;; *) continue ;; esac
    fi
    ln -sfn "$WX_BIN/$name" "$f"
    grep -qxF "$f" "$REC" || echo "$f" >>"$REC"
  done
  command -v update-desktop-database >/dev/null && update-desktop-database -q "$APPS" 2>/dev/null
  command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q -t "$HOME/.local/share/icons/hicolor" 2>/dev/null
  command -v xdg-desktop-menu >/dev/null && xdg-desktop-menu forceupdate 2>/dev/null
  return 0
}

do_remove() {
  [ -f "$REC" ] || return 0
  local f
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    case "$f" in "$HOME"/*) rm -f "$f" ;; esac
  done <"$REC"
  rm -f "$REC"
  command -v update-desktop-database >/dev/null && update-desktop-database -q "$APPS" 2>/dev/null
  command -v xdg-desktop-menu >/dev/null && xdg-desktop-menu forceupdate 2>/dev/null
  return 0
}

case "${1:-}" in
  install) do_install ;;
  remove) do_remove ;;
  *) sed -n '2,4p' "$0"; exit 2 ;;
esac
