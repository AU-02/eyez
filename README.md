# eyez

Stronger per-window transparency for Hyprland on Omarchy. Replaces Omarchy's
default `SUPER+BACKSPACE` toggle and also works on Chrome, Firefox and video apps.

## Keys

`SUPER+BACKSPACE` toggles transparency on the active window and enters adjust mode:

| Key | Action |
|-----|--------|
| `LEFT` | less transparent |
| `RIGHT` | more transparent |
| `0` | reset to normal |
| `SUPER+BACKSPACE` | toggle again |
| `ESC` / `ENTER` / `BACKSPACE` | leave adjust mode |

Full details, opacity values and CLI usage: [CONTROLS.md](CONTROLS.md).

## Layout

- `bin/window-transparency` — the script (`toggle | more | less | reset`).
  Tune `TRANSPARENT_OPACITY`, `STEP` and `MIN` at the top.
- `hypr/eyez.lua` — Hyprland binding and `transparency` submap.
- `install.sh` — symlinks both into place.
- `CONTROLS.md` — full key and command reference.
- `TROUBLESHOOTING.md` — relinking and fixes when something breaks.

## Install

```bash
./install.sh            # links ~/.local/bin/window-transparency and ~/.config/hypr/eyez.lua,
                        # adds require("hypr.eyez") to ~/.config/hypr/bindings.lua
./install.sh uninstall  # removes the links and the require line
```

Edits in this repo take effect directly through the symlinks. Hyprland may not
notice a change behind a symlink, so run `hyprctl reload` after editing `hypr/eyez.lua`.
