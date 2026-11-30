# eyez controls

All controls act on the **active (focused) window**.

## Hyprland (Omarchy)

| Key | Where | Action |
|-----|-------|--------|
| `SUPER+BACKSPACE` | anywhere | Toggle transparency and enter adjust mode |
| `RIGHT` | adjust mode | More transparent (step `0.05`, down to `0.30`) |
| `LEFT` | adjust mode | Less transparent (step `0.05`; back to normal at full opacity) |
| `0` | adjust mode | Reset window to normal opacity |
| `SUPER+BACKSPACE` | adjust mode | Toggle transparency again |
| `ESC` / `ENTER` / `BACKSPACE` | adjust mode | Leave adjust mode |

1. Press `SUPER+BACKSPACE`.
   - If the window is normal, it becomes transparent at opacity `0.75`.
   - If the window is already transparent, it goes back to normal.
2. You are now in **adjust mode** (the Hyprland `transparency` submap).
   Use `LEFT`, `RIGHT` and `0` to fine-tune the window.
3. Press `ESC`, `ENTER` or `BACKSPACE` to leave adjust mode.

Adjust mode does not end by itself. While it is active, your other
`SUPER` shortcuts do not work. Leave adjust mode first.

## bspwm

| Key | Where | Action |
|-----|-------|--------|
| `SUPER+BACKSPACE` | anywhere | Toggle transparency |
| `SUPER+SHIFT+BACKSPACE` | anywhere | Enter adjust mode |
| `RIGHT` | adjust mode | More transparent |
| `LEFT` | adjust mode | Less transparent |
| `0` | adjust mode | Reset window to normal opacity |
| `BACKSPACE` | adjust mode | Toggle transparency |
| `ESC` | adjust mode | Leave adjust mode |

Adjust mode is an sxhkd chord chain. It stays active until you press `ESC`.

On bspwm, toggling and entering adjust mode use separate keys. sxhkd cannot
reliably run a command on a key that also starts a chain.

Transparency on bspwm needs a running compositor that honours
`_NET_WM_WINDOW_OPACITY`, such as `picom`. Without one, the keys do nothing
visible.

## Opacity steps

| Action | Result |
|--------|--------|
| Toggle on | opacity `0.75` |
| More transparent | current opacity − `0.05`, never below `0.30` |
| Less transparent | current opacity + `0.05`; at `0.99` or above the window returns to normal |
| Reset / toggle off | window returns to normal opacity |

"Normal" depends on the setup:

- **Hyprland:** the exact opacity the window had before eyez touched it,
  including any custom window rules. eyez saves it when you first make a
  window transparent. If that saved value is lost, eyez falls back to
  `0.985 0.96` (active/inactive), or `1.0 0.985` for browsers.
- **bspwm:** eyez removes its opacity setting, so the window goes back to
  whatever your compositor normally shows.

Each window keeps its own setting. Changing one window does not affect others.

## Command line

The keys call `window-transparency`. You can run it directly or bind it to
other keys:

```bash
window-transparency toggle   # flip between normal and 0.75
window-transparency more     # step more transparent
window-transparency less     # step less transparent
window-transparency reset    # back to normal
```

The script picks its backend automatically: Hyprland when running under
Hyprland, X11 otherwise. Force one with `EYEZ_BACKEND=hyprland` or
`EYEZ_BACKEND=x11`.

## Changing the values

Edit the variables at the top of `bin/window-transparency`:

```bash
TRANSPARENT_OPACITY="0.75"   # opacity applied by "toggle"
STEP="0.05"                  # step size for more/less
MIN="0.30"                   # most transparent you can step to
```

The change takes effect on the next key press. No reload is needed.

## Changing the keys

**Hyprland:** edit `hypr/eyez.lua`, then run `hyprctl reload`. The main
binding is the `o.bind("SUPER + BACKSPACE", ...)` line. The adjust-mode keys
are inside `hl.define_submap("transparency", ...)`.

**bspwm:** edit `bspwm/eyez.sxhkdrc`, then run `pkill -USR1 -f eyez.sxhkdrc`.

If a key stops working, see [TROUBLESHOOTING.md](TROUBLESHOOTING.md).
