# i3 desktop setup (dotfiles)

My i3 setup.

## Install

```bash
cd ~/Desktop/dotfiles
./install.sh
```

It asks for your password once (for apt), then:

1. installs the packages in `packages.txt`
2. copies every config file below into place. Existing files that differ are kept as `<name>.bak-<date>`
3. sets the battery name for polybar, the wallpaper, IBus keyboard layouts and dark mode, and adds you to the `video` group so the brightness keys work
4. installs kitty with its official installer (skipped if kitty is already there)
5. builds picom 13 from source into `~/.local/bin` (skipped if already built)

Then log out, click your name, pick **i3** from the gear icon and log in.

To copy only the config files (no sudo, no downloads): `./install.sh --configs-only`

Don't want a part? Delete its folder here: the installer skips anything that's missing.

## What's in here

| Folder | Goes to | What it is |
|---|---|---|
| `i3/` | `~/.config/i3/` | Window manager. `config` is the main file; `monitors.sh` arranges screens and starts the bars; `touchpad.sh` turns on tap-to-click and natural scrolling; `wallpaper-picker.sh` is a wallpaper picker (run it from a terminal); `frame-extents.py` lets picom round the window borders |
| `polybar/` | `~/.config/polybar/` | The bar at the top of each screen. `launch.sh` starts one per screen |
| `picom/` | `~/.config/picom/picom.conf` | Compositor: shadows, fades, animations, rounded corners, transparency. `build-picom.sh` builds picom 13 |
| `rofi/` | `~/.config/rofi/`, theme to `~/.local/share/rofi/themes/` | App launcher (Win+d) and window switcher (Win+Tab), everforest theme |
| `kitty/` | `~/.config/kitty/` | Terminal (Win+Enter): see-through background, theme, starts fish |
| `fish/` | `~/.config/fish/` | Shell, with the fisher, fzf.fish and tide (prompt) plugins included |
| `xdg-desktop-portal/` | `~/.config/xdg-desktop-portal/` | Tells browsers and other apps to use dark mode in i3 |
| `applications/` | `~/.local/share/applications/` | "Settings" entry for Win+d (GNOME Settings, also Win+i) |
| `wallpaper/` | `~/Pictures/` | The wallpaper |

## Things that depend on the computer

- **Screens:** `i3/monitors.sh` has the work desk's three-screen layout. On any other computer it turns on whatever screens are connected. For a fixed layout, arrange the screens with `arandr`, then run `autorandr --save home`; it's applied automatically from then on (and on Win+p).
- **Workspaces 1–3** are pinned to the work monitors' names in `i3/config`. On other screens those lines do nothing.
- **Battery:** `install.sh` fills in the right battery name for polybar. On a computer without a battery, remove `battery` from the `modules-right` lines in `~/.config/polybar/config.ini`.
- **Keyboard layouts:** US, French and Greek, switched with Alt+Shift. Change them on the `setxkbmap` line in `i3/config`.

## Shortcuts (Win = the Windows key)

| Keys | Does |
|---|---|
| Win+Enter | Terminal (kitty) |
| Win+d | App launcher (type "Settings" for GNOME Settings) |
| Win+Tab | Switch to an open window |
| Win+Shift+q | Close window |
| Win+arrows (or j k l ;) | Move focus |
| Win+Shift+arrows | Move window |
| Win+1 … 0 | Go to workspace |
| Win+Shift+1 … 0 | Send window to workspace |
| Win+Ctrl+arrows | Move workspace to another screen |
| Win+f | Fullscreen |
| Win+h / Win+v | Next window opens beside / below |
| Win+e / Win+s / Win+w | Side-by-side / stacked / tabbed |
| Win+Shift+Space | Float / tile window |
| Win+Space | Jump between floating and tiled windows |
| Win+r | Resize mode (arrows, then Enter) |
| Win+Shift+minus / Win+minus | Hide window in scratchpad / show it |
| Win+i | Settings (Wi-Fi, Bluetooth, sound, printers) |
| Win+p | Re-arrange screens (after docking / undocking) |
| Win+l | Lock screen (also locks by itself after 5 min) |
| Print | Screenshot (flameshot) |
| Alt+Shift | Next keyboard layout |
| Win+Shift+r | Restart i3 (keeps windows; reapplies screens, keyboard, wallpaper) |
| Win+Shift+c | Reload i3 config only |
| Win+Shift+e | Log out of i3 |

## Changing things

- **Bar:** `~/.config/polybar/config.ini`. Polybar reloads by itself when you save.
- **Effects and animations:** `~/.config/picom/picom.conf`. picom reloads by itself when you save. All options, with videos of the animations: https://picom.app
- **Wallpaper:** run `~/.config/i3/wallpaper-picker.sh` (arrows to browse, Enter to set), or `feh --bg-fill /path/to/picture.jpg`.

## Updating picom

Ubuntu's updates don't touch picom 13. To build a newer release:

```bash
~/Desktop/dotfiles/picom/build-picom.sh v14
pkill picom
```

Then press Win+Shift+r.
