#!/bin/bash
#
# eyez installer: symlinks the transparency script and the key bindings
# into place so edits in this repo take effect directly.
#
#   ./install.sh            # install / repair links (setup detected automatically)
#   ./install.sh uninstall  # remove links and the lines eyez added
#
# Supported setups:
#   hyprland  Omarchy (Hyprland with Lua config)
#   bspwm     bspwm + sxhkd, with a compositor such as picom
#
# Force one with: EYEZ_SETUP=hyprland|bspwm ./install.sh

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DST="$HOME/.local/bin/window-transparency"

# hyprland
LUA_DST="$HOME/.config/hypr/eyez.lua"
BINDINGS="$HOME/.config/hypr/bindings.lua"
REQUIRE_LINE='require("hypr.eyez")'
HYPR_MARK_LINE='-- eyez: window transparency (SUPER+BACKSPACE). See ~/Projects/eyez.'

# bspwm
SXHKD_DST="$HOME/.config/sxhkd/eyez.sxhkdrc"
BSPWMRC="$HOME/.config/bspwm/bspwmrc"
BSPWM_MARK='# eyez: window transparency'
BSPWM_MARK_LINE="$BSPWM_MARK (super+BackSpace). See ~/Projects/eyez."
BSPWM_LINE='pgrep -u "$(id -u)" -xf "sxhkd -c $HOME/.config/sxhkd/eyez.sxhkdrc" >/dev/null || sxhkd -c "$HOME/.config/sxhkd/eyez.sxhkdrc" &'
# Launcher line written by older versions; uninstall still removes it.
BSPWM_LINE_OLD='pgrep -f "sxhkd -c .*eyez.sxhkdrc" >/dev/null || sxhkd -c "$HOME/.config/sxhkd/eyez.sxhkdrc" &'

# Matches only the sxhkd that eyez started: this user, this exact command line.
SXHKD_PAT="^(.*/)?sxhkd -c $(printf '%s' "$SXHKD_DST" | sed 's/[^[:alnum:]/_-]/\\&/g')\$"
eyez_pgrep() { pgrep -u "$(id -u)" -f "$SXHKD_PAT" "$@"; }
eyez_pkill() { pkill -u "$(id -u)" -f "$SXHKD_PAT" "$@"; }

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

is_omarchy() { # hypr/eyez.lua uses Omarchy's Lua helpers (o.bind)
  [ -d /usr/share/omarchy ] || [ -d "$HOME/.local/share/omarchy" ]
}

# Removes exact lines from a file. Writes through "cat >" so a symlinked
# config (common in dotfiles setups) stays a symlink, and the file keeps its
# permissions. "sed -i" would replace the link with a plain file.
remove_lines() { # file line...
  local file="$1" kept args=()
  shift
  for l in "$@"; do args+=(-e "$l"); done
  kept=$(grep -vxF "${args[@]}" "$file" || true)
  printf '%s\n' "$kept" | cat >"$file"
}

detect_setup() {
  if [ -n "${EYEZ_SETUP:-}" ]; then
    echo "$EYEZ_SETUP"
  elif [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || [ -f "$BINDINGS" ]; then
    echo hyprland
  elif pgrep -x bspwm >/dev/null || [ -f "$BSPWMRC" ]; then
    echo bspwm
  else
    echo unknown
  fi
}

need() { # warn about missing commands
  local missing=()
  for c in "$@"; do command -v "$c" >/dev/null || missing+=("$c"); done
  if [ ${#missing[@]} -gt 0 ]; then
    echo "warning: missing ${missing[*]}; install before using eyez" >&2
  fi
}

# ---------------------------------------------------------------- hyprland ---

hyprland_install() {
  need hyprctl jq awk
  link "$REPO/hypr/eyez.lua" "$LUA_DST"
  if ! grep -qxF "$REQUIRE_LINE" "$BINDINGS" 2>/dev/null; then
    printf '\n%s\n%s\n' "$HYPR_MARK_LINE" "$REQUIRE_LINE" >>"$BINDINGS"
    echo "added $REQUIRE_LINE to $BINDINGS"
  fi
}

hyprland_uninstall() {
  [ -L "$LUA_DST" ] && rm "$LUA_DST" && echo "removed $LUA_DST"
  if [ -f "$BINDINGS" ]; then
    remove_lines "$BINDINGS" "$HYPR_MARK_LINE" "$REQUIRE_LINE"
    echo "removed require line from $BINDINGS"
  fi
}

hyprland_reload() {
  command -v hyprctl >/dev/null || return 0
  [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || return 0
  hyprctl reload >/dev/null
  local errs
  errs=$(hyprctl configerrors)
  if [ -n "$errs" ] && [ "$errs" != "no errors" ]; then
    echo "Hyprland config errors:" >&2
    echo "$errs" >&2
    exit 1
  fi
  echo "Hyprland reloaded OK"
}

# ------------------------------------------------------------------- bspwm ---

bspwm_install() {
  need sxhkd xprop awk
  command -v picom >/dev/null || echo "warning: picom not found; transparency needs a compositor" >&2
  link "$REPO/bspwm/eyez.sxhkdrc" "$SXHKD_DST"
  if [ ! -f "$BSPWMRC" ]; then
    echo "warning: $BSPWMRC not found; start eyez yourself with:" >&2
    echo "  $BSPWM_LINE" >&2
  elif ! grep -qF "$BSPWM_MARK" "$BSPWMRC"; then
    printf '\n%s\n%s\n' "$BSPWM_MARK_LINE" "$BSPWM_LINE" >>"$BSPWMRC"
    echo "added eyez sxhkd launcher to $BSPWMRC"
  fi
}

bspwm_uninstall() {
  eyez_pkill 2>/dev/null && echo "stopped eyez sxhkd" || true
  [ -L "$SXHKD_DST" ] && rm "$SXHKD_DST" && echo "removed $SXHKD_DST"
  if [ -f "$BSPWMRC" ]; then
    # Remove only the exact lines eyez wrote; leave the user's own lines alone.
    remove_lines "$BSPWMRC" "$BSPWM_MARK_LINE" "$BSPWM_LINE" "$BSPWM_LINE_OLD"
    echo "removed eyez lines from $BSPWMRC"
  fi
}

bspwm_reload() {
  [ -n "${DISPLAY:-}" ] && command -v sxhkd >/dev/null || return 0
  if eyez_pgrep >/dev/null; then
    eyez_pkill -USR1
    echo "eyez sxhkd reloaded"
  else
    (sxhkd -c "$SXHKD_DST" >/dev/null 2>&1 &)
    echo "eyez sxhkd started"
  fi
}

# -------------------------------------------------------------------- main ---

setup=$(detect_setup)
case "$setup" in
  hyprland | bspwm) ;;
  *)
    echo "could not detect Hyprland or bspwm; set EYEZ_SETUP=hyprland or EYEZ_SETUP=bspwm" >&2
    exit 1
    ;;
esac
echo "setup: $setup"

case "${1:-install}" in
  install)
    if [ "$setup" = hyprland ] && ! is_omarchy; then
      echo "eyez supports Hyprland only on Omarchy, and no Omarchy install was found." >&2
      echo "Plain Hyprland is not supported yet. Nothing was changed." >&2
      exit 1
    fi
    link "$REPO/bin/window-transparency" "$BIN_DST"
    "${setup}_install"
    "${setup}_reload"
    ;;
  uninstall)
    [ -L "$BIN_DST" ] && rm "$BIN_DST" && echo "removed $BIN_DST"
    "${setup}_uninstall"
    if [ "$setup" = hyprland ]; then hyprland_reload; fi
    ;;
  *)
    echo "usage: $0 [install|uninstall]" >&2
    exit 1
    ;;
esac
