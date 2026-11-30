<div align="center">

# eyez&nbsp; O_O

**Stronger per-window transparency for Hyprland on Omarchy and for bspwm.**

Make any window see-through with one key, then fine-tune it with the arrow keys.
Works on Chrome, Firefox and video apps too.

![Hyprland](https://img.shields.io/badge/Hyprland-58E1FF?style=flat-square&logo=hyprland&logoColor=black)
![Omarchy](https://img.shields.io/badge/Omarchy-1793D1?style=flat-square&logo=archlinux&logoColor=white)
![bspwm](https://img.shields.io/badge/bspwm-333333?style=flat-square&logo=x.org&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=flat-square&logo=gnubash&logoColor=white)

[Why](#why) · [Quick start](#quick-start) · [Controls](#controls) · [Customize](#customize) · [Troubleshooting](TROUBLESHOOTING.md)

![eyez demo: a Chromium window fading to transparent and back](https://github.com/user-attachments/assets/1bc55426-958a-4373-90af-3a12f45cad74)

</div>

---

## \o/&nbsp; Features

- **One key:** `SUPER+BACKSPACE` toggles transparency on the focused window.
- **Fine control:** adjust in steps of `0.05`, from fully opaque down to `0.30`.
- **Works everywhere:** on Omarchy it overrides window rules, so browsers and video players obey too.
- **Per window:** each window keeps its own setting.
- **Auto-detect:** one installer for Hyprland and bspwm. Uninstall in one command.

<a name="why"></a>

## <3&nbsp; Why I built this

Stark, solid window backgrounds gave me eye strain, and I found text much easier
to read once I lowered my terminal opacity. It helped me concentrate too. I only
use tiling window managers, so nothing hides behind my windows. It's not about
peeking at other apps. It just helps me see :)

I spend long hours coding with Chrome and VS Code side by side. Omarchy's
built-in transparency was nice, but it didn't apply to either of them. I wanted
that same comfort everywhere: VS Code, browsers and video apps, without manually
editing window rules every time.

So I made eyez: one key that works on every window, with arrow keys to dial in
exactly how much. Everyone's eyes are different, so pick whatever opacity feels
right for you, then snap back to the normal view in one keypress when the work
gets more engaging :)

## :O&nbsp; Screenshots

| Normal | Toggled (`0.75`) | Most transparent (`0.30`) |
|:------:|:----------------:|:-------------------------:|
| ![Normal window](https://github.com/user-attachments/assets/b2abec1f-5721-4ae9-b7fd-ef2b621e869b) | ![Window at 0.75 opacity](https://github.com/user-attachments/assets/695e1d73-a9c4-42c9-a639-5bff0e201d8a) | ![Window at 0.30 opacity](https://github.com/user-attachments/assets/814de194-c000-47b4-8122-a13ab3896b85) |

## [o_o]&nbsp; Supported setups

| Setup | Needs |
|-------|-------|
| Omarchy (Hyprland, Lua config) | `hyprctl`, `jq`, `awk` |
| bspwm | `sxhkd`, `xprop`, `awk`, and a compositor such as `picom` |

Plain Hyprland outside Omarchy, GNOME, KDE and other Wayland desktops are not
supported yet.

<a name="quick-start"></a>

## :D&nbsp; Quick start

```bash
git clone https://github.com/AU-02/eyez.git ~/Projects/eyez
cd ~/Projects/eyez
./install.sh
```

That's it. Focus any window and press `SUPER+BACKSPACE`.

The installer detects Hyprland or bspwm. If it picks the wrong one, force it:

```bash
EYEZ_SETUP=bspwm ./install.sh      # or EYEZ_SETUP=hyprland
```

What the installer does:

| Setup | Links | Adds |
|-------|-------|------|
| Hyprland | `~/.local/bin/window-transparency`, `~/.config/hypr/eyez.lua` | `require("hypr.eyez")` to `~/.config/hypr/bindings.lua` |
| bspwm | `~/.local/bin/window-transparency`, `~/.config/sxhkd/eyez.sxhkdrc` | a line to `~/.config/bspwm/bspwmrc` that starts a separate sxhkd for eyez |

Existing files are backed up as `*.bak.<timestamp>` before they are replaced.

<a name="controls"></a>

## <->&nbsp; Controls

### Hyprland (Omarchy)

Press `SUPER+BACKSPACE` to toggle transparency. This also enters **adjust mode**:

| Key | Action |
|-----|--------|
| `→` `RIGHT` | More transparent |
| `←` `LEFT` | Less transparent |
| `0` | Reset to normal |
| `SUPER+BACKSPACE` | Toggle again |
| `ESC` / `ENTER` / `BACKSPACE` | Leave adjust mode |

> [!IMPORTANT]
> Your other `SUPER` shortcuts do not work while adjust mode is active.
> Press `ESC` to leave it.

### bspwm

| Key | Action |
|-----|--------|
| `SUPER+BACKSPACE` | Toggle transparency |
| `SUPER+SHIFT+BACKSPACE` | Enter adjust mode |

In adjust mode: `RIGHT` more transparent, `LEFT` less transparent, `0` reset,
`BACKSPACE` toggle, `ESC` leave.

### >_&nbsp; Command line

Both setups call the same script. Run it directly or bind it to other keys:

```bash
window-transparency toggle   # normal <-> 0.75
window-transparency more     # step more transparent
window-transparency less     # step less transparent
window-transparency reset    # back to normal
```

Full reference: [CONTROLS.md](CONTROLS.md).

<a name="customize"></a>

## o_O&nbsp; Customize

Edit the values at the top of [`bin/window-transparency`](bin/window-transparency):

| Setting | Default | Meaning |
|---------|---------|---------|
| `TRANSPARENT_OPACITY` | `0.75` | Opacity set by `toggle` |
| `STEP` | `0.05` | Change per arrow-key press |
| `MIN` | `0.30` | Most transparent allowed |

Changes to the script take effect at once, because the installed files are
symlinks into this repo. After editing the bindings, reload them:

- Hyprland: `hyprctl reload`
- bspwm: `pkill -USR1 -f eyez.sxhkdrc`

## [=]&nbsp; Project layout

```
eyez/
├── bin/window-transparency   # the script: toggle | more | less | reset (Hyprland or X11 backend)
├── hypr/eyez.lua             # Hyprland keybinding and adjust-mode submap
├── bspwm/eyez.sxhkdrc        # sxhkd keybindings for bspwm
├── install.sh                # detects the setup, install / uninstall
├── CONTROLS.md               # full key and command reference
├── TROUBLESHOOTING.md        # fixes when something breaks
└── LICENSE                   # MIT
```

## :'(&nbsp; Uninstall

```bash
./install.sh uninstall
```

This removes the links and the lines eyez added. On Omarchy, Hyprland reloads
and the default `SUPER+BACKSPACE` toggle comes back.

> [!TIP]
> Reset any transparent windows first (`0` in adjust mode). After uninstall the
> `window-transparency` command is gone, so leftover windows may stay transparent until you close them.

## x_x&nbsp; Troubleshooting

Something not working? See [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

## (c)&nbsp; License

[MIT](LICENSE). Use it, change it, share it :)
