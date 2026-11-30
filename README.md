# eyez

Stronger per-window transparency for Hyprland on Omarchy and for bspwm.
On Omarchy it replaces the default `SUPER+BACKSPACE` toggle and also works on
Chrome, Firefox and video apps.

## Supported setups

| Setup | Needs |
|-------|-------|
| Omarchy (Hyprland, Lua config) | `hyprctl`, `jq`, `awk` |
| bspwm | `sxhkd`, `xprop`, `awk`, and a compositor such as `picom` |

Plain Hyprland outside Omarchy, GNOME, KDE and other Wayland desktops are not
supported yet.

## Keys

### Hyprland (Omarchy)

`SUPER+BACKSPACE` toggles transparency on the active window and enters adjust mode:

| Key | Action |
|-----|--------|
| `LEFT` | less transparent |
| `RIGHT` | more transparent |
| `0` | reset to normal |
| `SUPER+BACKSPACE` | toggle again |
| `ESC` / `ENTER` / `BACKSPACE` | leave adjust mode |

### bspwm

| Key | Action |
|-----|--------|
| `SUPER+BACKSPACE` | toggle transparency |
| `SUPER+SHIFT+BACKSPACE` | enter adjust mode |

In adjust mode: `LEFT` less transparent, `RIGHT` more transparent, `0` reset,
`BACKSPACE` toggle, `ESC` leave.

Full details, opacity values and CLI usage: [CONTROLS.md](CONTROLS.md).

## Layout

- `bin/window-transparency` — the script (`toggle | more | less | reset`).
  Picks the Hyprland or X11 backend automatically.
  Tune `TRANSPARENT_OPACITY`, `STEP` and `MIN` at the top.
- `hypr/eyez.lua` — Hyprland binding and `transparency` submap.
- `bspwm/eyez.sxhkdrc` — sxhkd bindings for bspwm.
- `install.sh` — detects the setup and symlinks everything into place.
- `CONTROLS.md` — full key and command reference.
- `TROUBLESHOOTING.md` — relinking and fixes when something breaks.

## Install

```bash
./install.sh            # detects Hyprland or bspwm and installs
./install.sh uninstall  # removes the links and the lines eyez added
```

If detection picks the wrong setup, force it:

```bash
EYEZ_SETUP=bspwm ./install.sh
```

What the installer does:

| Setup | Links | Adds |
|-------|-------|------|
| Hyprland | `~/.local/bin/window-transparency`, `~/.config/hypr/eyez.lua` | `require("hypr.eyez")` to `~/.config/hypr/bindings.lua` |
| bspwm | `~/.local/bin/window-transparency`, `~/.config/sxhkd/eyez.sxhkdrc` | a line to `~/.config/bspwm/bspwmrc` that starts a separate sxhkd for eyez |

Edits in this repo take effect directly through the symlinks. After editing
the bindings, reload them:

- Hyprland: `hyprctl reload`
- bspwm: `pkill -USR1 -f eyez.sxhkdrc`
