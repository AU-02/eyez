# eyez troubleshooting and relinking

eyez works through two symlinks and one line in your Hyprland config:

| Link / line | Points to |
|-------------|-----------|
| `~/.local/bin/window-transparency` | `~/Projects/eyez/bin/window-transparency` |
| `~/.config/hypr/eyez.lua` | `~/Projects/eyez/hypr/eyez.lua` |
| `require("hypr.eyez")` at the end of `~/.config/hypr/bindings.lua` | loads `eyez.lua` |

Most problems come from one of these going missing or pointing to the wrong place.

## Quick fix: relink everything

This fixes most problems. It is safe to run any number of times.

```bash
~/Projects/eyez/install.sh
```

It recreates both symlinks, adds the `require` line if it is missing, then
reloads Hyprland and checks for config errors. If a real file (not a link)
already sits at a link location, it is renamed to `<name>.bak.<timestamp>` first.

## Check the current state

```bash
# Both should show "->" pointing into ~/Projects/eyez
ls -l ~/.local/bin/window-transparency ~/.config/hypr/eyez.lua

# Should print: require("hypr.eyez")
grep -n 'hypr.eyez' ~/.config/hypr/bindings.lua

# Should print: no errors
hyprctl configerrors

# Should list "Toggle window transparency"
hyprctl binds -j | jq -r '.[] | select(.key=="BACKSPACE") | .description'
```

A link shown in red, or `ls` saying "No such file or directory", means the link is broken.

## Common problems

### Super+Backspace does nothing, or does Omarchy's old toggle

1. Run `~/Projects/eyez/install.sh`.
2. If that does not help, check that `require("hypr.eyez")` is the **last**
   transparency-related line in `~/.config/hypr/bindings.lua`. eyez must load
   after Omarchy's defaults so its `hl.unbind("SUPER + BACKSPACE")` takes effect.

### I moved or renamed the eyez folder

The symlinks still point to the old location, so they break. From the new location run:

```bash
/path/to/new/eyez/install.sh
```

`install.sh` works out its own location, so the links follow the folder.
Also update the `~/Projects/eyez` mentions in `README.md`, this file,
`hypr/eyez.lua`, and the comment above the `require` line in `bindings.lua`.

### I edited `hypr/eyez.lua` but nothing changed

Hyprland may not notice changes behind a symlink. Reload it yourself:

```bash
hyprctl reload && hyprctl configerrors
```

### I edited the script but nothing changed

Script edits apply on the next key press; no reload is needed. Check that it is still executable:

```bash
chmod +x ~/Projects/eyez/bin/window-transparency
```

### Hyprland shows a config error after an edit

```bash
hyprctl configerrors
```

The error names the file and line. Fix it in `~/Projects/eyez/hypr/eyez.lua`
(or `bindings.lua`), then `hyprctl reload`. To get going again fast, run
`~/Projects/eyez/install.sh uninstall` to unload eyez until it is fixed.

### Stuck in adjust mode (arrow keys or 0 behave strangely)

Press `ESC`, `ENTER` or `BACKSPACE`. If that does not work:

```bash
hyprctl dispatch 'hl.dsp.submap("reset")'
```

(The old `hyprctl dispatch submap reset` form fails on Lua-config Hyprland.)

### A window stays transparent or will not reset

Focus that window and run:

```bash
window-transparency reset
```

Per-window state lives in `$XDG_RUNTIME_DIR/window-transparency/`. It is
cleared on logout, and it is safe to delete:

```bash
rm -rf "$XDG_RUNTIME_DIR/window-transparency"
```

### `window-transparency: command not found`

`~/.local/bin` is missing from your `PATH`, or the link is broken. Run
`~/Projects/eyez/install.sh`, then open a new terminal.

### Nothing happens at all, even from a terminal

The script needs `hyprctl`, `jq` and `awk`. Check with:

```bash
command -v hyprctl jq awk
```

Install anything missing with `omarchy pkg add jq`.

### After an Omarchy update

Updates do not touch `~/.config/hypr/` or `~/.local/bin/`, so eyez should survive.
If the binding stops working, run `~/Projects/eyez/install.sh`. If Omarchy changes
its Hyprland Lua API, check `hyprctl configerrors` for the line that broke.

## bspwm

On bspwm, eyez uses one symlink, one line in `bspwmrc`, and its own sxhkd process:

| Link / line | Points to |
|-------------|-----------|
| `~/.local/bin/window-transparency` | `~/Projects/eyez/bin/window-transparency` |
| `~/.config/sxhkd/eyez.sxhkdrc` | `~/Projects/eyez/bspwm/eyez.sxhkdrc` |
| `# eyez: window transparency` line in `~/.config/bspwm/bspwmrc` | starts `sxhkd -c ~/.config/sxhkd/eyez.sxhkdrc` |

Relink everything with `~/Projects/eyez/install.sh` (add `EYEZ_SETUP=bspwm`
in front if detection picks the wrong setup).

### Check the current state

```bash
ls -l ~/.local/bin/window-transparency ~/.config/sxhkd/eyez.sxhkdrc
grep -n eyez ~/.config/bspwm/bspwmrc
pgrep -af eyez.sxhkdrc          # should show one sxhkd process
pgrep -x picom                  # compositor must be running
```

### Keys do nothing

1. Check that the eyez sxhkd is running: `pgrep -af eyez.sxhkdrc`. If not,
   run `~/Projects/eyez/install.sh`. It starts sxhkd for you.
2. Another sxhkd binding may already use `super + BackSpace`. Two sxhkd
   processes cannot grab the same key. Remove or change one of the bindings.

### Keys work but the window does not change

The compositor is missing or ignores the opacity setting.

- Start `picom`, and add it to `bspwmrc` so it starts with bspwm.
- An `opacity-rule` in `picom.conf` can override eyez for matching windows.
  Remove or narrow the rule.
- Check that eyez set the value: `xprop _NET_WM_WINDOW_OPACITY`, then click the window.

### Edited `bspwm/eyez.sxhkdrc` but nothing changed

```bash
pkill -USR1 -f eyez.sxhkdrc
```

### Stuck in adjust mode

Press `ESC`.

### Remove eyez from bspwm

```bash
~/Projects/eyez/install.sh uninstall
```

This stops the eyez sxhkd, removes both links and the `bspwmrc` lines.

## Manual relink (if install.sh will not run)

```bash
ln -sfn ~/Projects/eyez/bin/window-transparency ~/.local/bin/window-transparency
ln -sfn ~/Projects/eyez/hypr/eyez.lua ~/.config/hypr/eyez.lua
grep -qxF 'require("hypr.eyez")' ~/.config/hypr/bindings.lua \
  || echo 'require("hypr.eyez")' >> ~/.config/hypr/bindings.lua
hyprctl reload && hyprctl configerrors
```

## Remove eyez and go back to Omarchy's default

```bash
~/Projects/eyez/install.sh uninstall
```

This removes both links and the `require` line, then reloads Hyprland.
Omarchy's own Super+Backspace toggle comes back. The `~/Projects/eyez` folder is kept.

## Backups made when eyez was set up

- `~/.config/hypr/bindings.lua.bak.1796039638` (2026-11-30): `bindings.lua` just before eyez was split out
- `~/.local/bin/window-transparency.pre-eyez`: the original script

`bindings.lua.bak.1788839168` (2026-09-08) is older and unrelated to eyez.

To restore the original setup entirely:

```bash
~/Projects/eyez/install.sh uninstall
cp ~/.config/hypr/bindings.lua.bak.1796039638 ~/.config/hypr/bindings.lua
cp ~/.local/bin/window-transparency.pre-eyez ~/.local/bin/window-transparency
hyprctl reload
```
