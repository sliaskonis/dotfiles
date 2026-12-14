# i3 desktop setup (dotfiles)

A minimal i3 desktop for Ubuntu 24.04: i3, polybar, picom, rofi, kitty, fish, dunst.

## Install

From this folder:

```bash
./install.sh
```

It asks for your password once (for apt), then:

1. installs the packages in `packages.txt`
2. copies the config files below into place. Existing files that differ are kept as `<name>.bak-<date>`
3. fills in the battery name for polybar and adds you to the `video` group so the brightness keys work
4. installs kitty with its official installer (skipped if kitty is already there)
5. installs the fish plugins (fisher, fzf.fish, tide) without touching your own `config.fish`
6. builds picom 13 from source into `~/.local/bin` (skipped if already built)

Then log out, click your name, pick **i3** from the gear icon and log in.

To copy only the config files (no sudo, no downloads): `./install.sh --configs-only`

Don't want a part? Delete its folder here: the installer skips anything that's missing.

## What's in here

| Folder | Goes to | What it is |
|---|---|---|
| `i3/` | `~/.config/i3/` | Window manager. `config` is the main file; `monitors.sh` arranges screens and starts the bars; `frame-extents.py` lets picom round the window borders |
| `polybar/` | `~/.config/polybar/` | The bar at the top of each screen. `launch.sh` starts one per screen; `notify.py` shows notifications in the middle of the bar |
| `dunst/` | `~/.config/dunst/dunstrc` | Notifications: instead of popping up, each one shows in the bar for a few seconds. Win+n shows the last one in full |
| `picom/` | `~/.config/picom/picom.conf` | Compositor: shadows, fades, animations, rounded corners, transparency. `build-picom.sh` builds picom 13 |
| `rofi/` | `~/.config/rofi/`, theme to `~/.local/share/rofi/themes/` | App launcher (Win+d) and window switcher (Win+Tab), everforest theme |
| `kitty/` | `~/.config/kitty/` | Terminal (Win+Enter): see-through background, Eldritch theme, starts fish |
| `fish/` | (runs once) | `setup.fish` installs the fish plugins and sets the tide prompt style |

## This computer only

Things that differ between computers stay out of the dotfiles:

- **Keyboard layouts, workspaces on a given screen, extra keys:** put them in `~/.config/i3/config.d/local.conf` (any `*.conf` there is loaded at the end of the i3 config). For example:
  ```
  exec_always --no-startup-id setxkbmap -layout us,gr -option grp:alt_shift_toggle
  workspace 1 output DP-1
  ```
- **Screens:** every connected screen is turned on. For a fixed layout (say a monitor at home with the laptop screen off), arrange the screens with `arandr`, then run `autorandr --save home`. It's used from then on whenever those screens are connected (also on Win+p).
- **Wallpaper:** `feh --bg-fill /path/to/picture.jpg`. It's remembered in `~/.fehbg`.
- **Battery:** on a computer without one, remove `battery` from the `modules-right` lines in `~/.config/polybar/config.ini`.

## Shortcuts (Win = the Windows key)

| Keys | Does |
|---|---|
| Win+Enter | Terminal (kitty) |
| Win+d | App launcher |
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
| Win+p | Re-arrange screens (after plugging in a monitor) |
| Win+l | Lock screen (also locks by itself after 5 min) |
| Win+n | Show the last notification in full (again for older ones) |
| Print | Screenshot (flameshot) |
| Win+Shift+r | Restart i3 (keeps windows; reapplies screens and wallpaper) |
| Win+Shift+c | Reload i3 config only |
| Win+Shift+e | Log out of i3 |

## Changing things

- **Bar:** `~/.config/polybar/config.ini`. Polybar reloads by itself when you save.
- **Effects and animations:** `~/.config/picom/picom.conf`. picom reloads by itself when you save. All options, with videos of the animations: https://picom.app
- **Notifications:** colors and how long they stay at the top of `~/.config/polybar/notify.py`; the Win+n popup in `~/.config/dunst/dunstrc` (then `pkill dunst`).
- **Terminal theme:** `kitten themes`. **Prompt:** `tide configure`.

## Updating picom

Ubuntu's updates don't touch picom 13. To build a newer release, from this folder:

```bash
./picom/build-picom.sh v14
pkill picom
```

Then press Win+Shift+r.
