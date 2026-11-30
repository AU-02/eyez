# eyez controls

All controls act on the **active (focused) window**.

## Quick reference

| Key | Where | Action |
|-----|-------|--------|
| `SUPER+BACKSPACE` | anywhere | Toggle transparency and enter adjust mode |
| `RIGHT` | adjust mode | More transparent (step `0.05`, down to `0.30`) |
| `LEFT` | adjust mode | Less transparent (step `0.05`; back to normal at full opacity) |
| `0` | adjust mode | Reset window to normal opacity |
| `SUPER+BACKSPACE` | adjust mode | Toggle transparency again |
| `ESC` / `ENTER` / `BACKSPACE` | adjust mode | Leave adjust mode |

## How it works

1. Press `SUPER+BACKSPACE`.
   - If the window is normal, it becomes transparent at opacity `0.75`.
   - If the window is already transparent, it goes back to normal.
2. You are now in **adjust mode** (the Hyprland `transparency` submap).
   Use `LEFT`, `RIGHT` and `0` to fine-tune the window.
3. Press `ESC`, `ENTER` or `BACKSPACE` to leave adjust mode.

Adjust mode does not end by itself. While it is active, your other
`SUPER` shortcuts do not work. Leave adjust mode first.

## Opacity steps

| Action | Result |
|--------|--------|
| Toggle on | opacity `0.75` |
| `RIGHT` (more transparent) | current opacity − `0.05`, never below `0.30` |
| `LEFT` (less transparent) | current opacity + `0.05`; at `0.99` or above the window returns to normal |
| `0` / toggle off | window returns to normal opacity |

Normal opacity is Omarchy's default: `0.985 0.96` (active/inactive) for most
windows and `1.0 0.985` for windows tagged as browsers.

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

## Changing the values

Edit the variables at the top of `bin/window-transparency`:

```bash
TRANSPARENT_OPACITY="0.75"   # opacity applied by "toggle"
STEP="0.05"                  # step size for more/less
MIN="0.30"                   # most transparent you can step to
```

The change takes effect on the next key press. No reload is needed.

## Changing the keys

Edit `hypr/eyez.lua`, then run:

```bash
hyprctl reload
```

The main binding is the `o.bind("SUPER + BACKSPACE", ...)` line. The
adjust-mode keys are inside `hl.define_submap("transparency", ...)`.

If a key stops working, see [TROUBLESHOOTING.md](TROUBLESHOOTING.md).
