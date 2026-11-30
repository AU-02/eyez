#!/bin/bash
#
# eyez installer: symlinks the transparency script and Hyprland binding
# into place so edits in this repo take effect directly.
#
#   ./install.sh            # install / repair links
#   ./install.sh uninstall  # remove links and the require line

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DST="$HOME/.local/bin/window-transparency"
LUA_DST="$HOME/.config/hypr/eyez.lua"
BINDINGS="$HOME/.config/hypr/bindings.lua"
REQUIRE_LINE='require("hypr.eyez")'

link() { # src dst
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mv "$dst" "$dst.bak.$(date +%s)"
    echo "backed up existing $dst"
  fi
  ln -sfn "$src" "$dst"
  echo "linked $dst -> $src"
}

case "${1:-install}" in
  install)
    link "$REPO/bin/window-transparency" "$BIN_DST"
    link "$REPO/hypr/eyez.lua" "$LUA_DST"
    if ! grep -qxF "$REQUIRE_LINE" "$BINDINGS" 2>/dev/null; then
      printf '\n-- eyez: window transparency (SUPER+BACKSPACE). See ~/Projects/eyez.\n%s\n' "$REQUIRE_LINE" >>"$BINDINGS"
      echo "added $REQUIRE_LINE to $BINDINGS"
    fi
    ;;
  uninstall)
    [ -L "$BIN_DST" ] && rm "$BIN_DST" && echo "removed $BIN_DST"
    [ -L "$LUA_DST" ] && rm "$LUA_DST" && echo "removed $LUA_DST"
    if [ -f "$BINDINGS" ]; then
      sed -i '/^-- eyez: window transparency/d; /^require("hypr\.eyez")$/d' "$BINDINGS"
      echo "removed require line from $BINDINGS"
    fi
    ;;
  *)
    echo "usage: $0 [install|uninstall]" >&2
    exit 1
    ;;
esac

if command -v hyprctl >/dev/null; then
  hyprctl reload >/dev/null
  errs=$(hyprctl configerrors)
  if [ -n "$errs" ] && [ "$errs" != "no errors" ]; then
    echo "Hyprland config errors:" >&2
    echo "$errs" >&2
    exit 1
  fi
  echo "Hyprland reloaded OK"
fi
