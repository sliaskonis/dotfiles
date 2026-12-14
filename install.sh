#!/usr/bin/env bash
# Sets up this i3 desktop on an Ubuntu 24.04 computer.
#
# Usage:  ./install.sh                 everything (asks for your password for apt)
#         ./install.sh --configs-only  only copy the config files: no sudo, no downloads
#
# Existing config files that differ are kept next to the new ones as
# <name>.bak-<date>, so nothing is lost. Safe to run again.
set -euo pipefail

DOT="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
CONFIGS_ONLY=0
[ "${1:-}" = "--configs-only" ] && CONFIGS_ONLY=1

say() { printf '\n==> %s\n' "$*"; }

# put <file> <destination>: copy, backing up a different existing file.
# <file> is relative to this folder, or an absolute path. Files you deleted
# from this folder are skipped.
put() {
    local src="$1" dest="$2"
    [ "${src#/}" = "$src" ] && src="$DOT/$src"
    if [ ! -e "$src" ]; then echo "   skipped ${src#"$DOT"/} (not in this folder)"; return 0; fi
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] && ! cmp -s "$src" "$dest"; then
        mv "$dest" "$dest.bak-$STAMP"
        echo "   kept your old $dest as $(basename "$dest").bak-$STAMP"
    fi
    cp "$src" "$dest"
}

# ---------------------------------------------------------------------------
if [ "$CONFIGS_ONLY" = 0 ]; then
    say "Installing packages (apt will ask for your password)"
    sudo apt update
    # shellcheck disable=SC2046
    sudo apt install -y $(grep -vE '^\s*(#|$)' "$DOT/packages.txt")
fi

# ---------------------------------------------------------------------------
say "Copying config files"
C="$HOME/.config"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# Polybar's battery module needs this laptop's battery and charger names
# (BAT0, BAT1, AC, ADP1...). Filled in before copying, so a rerun only backs
# up real changes.
cp "$DOT/polybar/config.ini" "$TMP/polybar-config.ini"
bat=$(ls /sys/class/power_supply 2>/dev/null | grep -m1 -E '^BAT' || true)
ac=$(ls /sys/class/power_supply 2>/dev/null | grep -m1 -E '^(AC|ADP|ACAD)' || true)
if [ -n "$bat" ] && [ -n "$ac" ]; then
    sed -i -E "s/^battery = .*/battery = $bat/; s/^adapter = .*/adapter = $ac/" "$TMP/polybar-config.ini"
    echo "   polybar battery: $bat, charger: $ac"
else
    echo "   no laptop battery found: remove 'battery' from modules-right in ~/.config/polybar/config.ini"
fi

put i3/config                    "$C/i3/config"
put i3/monitors.sh               "$C/i3/monitors.sh"
put i3/frame-extents.py          "$C/i3/frame-extents.py"
put "$TMP/polybar-config.ini"    "$C/polybar/config.ini"
put polybar/launch.sh            "$C/polybar/launch.sh"
put polybar/notify.py            "$C/polybar/notify.py"
put dunst/dunstrc                "$C/dunst/dunstrc"
put picom/picom.conf             "$C/picom/picom.conf"
put rofi/config.rasi             "$C/rofi/config.rasi"
put rofi/themes/squared-everforest.rasi "$HOME/.local/share/rofi/themes/squared-everforest.rasi"
put kitty/kitty.conf             "$C/kitty/kitty.conf"
put kitty/current-theme.conf     "$C/kitty/current-theme.conf"
for f in "$C/i3/monitors.sh" "$C/i3/frame-extents.py" "$C/polybar/launch.sh" "$C/polybar/notify.py"; do
    [ -e "$f" ] && chmod +x "$f"
done

[ "$CONFIGS_ONLY" = 1 ] && { say "Config files copied (--configs-only: nothing else was changed)"; exit 0; }

# ---------------------------------------------------------------------------
say "Brightness keys"
# They need permission to change the backlight (takes effect at next login).
sudo usermod -aG video "$USER"

# ---------------------------------------------------------------------------
if ! command -v kitty >/dev/null 2>&1 && [ ! -x "$HOME/.local/kitty.app/bin/kitty" ]; then
    say "Installing kitty (terminal) with its official installer"
    curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin launch=n
    mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications"
    ln -sf "$HOME/.local/kitty.app/bin/kitty" "$HOME/.local/kitty.app/bin/kitten" "$HOME/.local/bin/"
    cp "$HOME/.local/kitty.app/share/applications/kitty.desktop" \
       "$HOME/.local/kitty.app/share/applications/kitty-open.desktop" "$HOME/.local/share/applications/"
    sed -i "s|Icon=kitty|Icon=$HOME/.local/kitty.app/share/icons/hicolor/256x256/apps/kitty.png|g; \
            s|Exec=kitty|Exec=$HOME/.local/kitty.app/bin/kitty|g" \
        "$HOME/.local/share/applications/kitty"*.desktop
fi

# ---------------------------------------------------------------------------
if [ -e "$DOT/fish/setup.fish" ]; then
    say "Fish plugins (fisher, fzf.fish, tide)"
    fish "$DOT/fish/setup.fish"
fi

# ---------------------------------------------------------------------------
if [ ! -x "$HOME/.local/bin/picom" ]; then
    say "Building picom 13 (takes a minute or two)"
    bash "$DOT/picom/build-picom.sh"
fi

# ---------------------------------------------------------------------------
say "Done"
cat <<'EOF'
Next:
  1. Log out. On the login screen click your name, then the gear icon at the
     bottom right, choose "i3", and log in.
  2. Wallpaper: feh --bg-fill /path/to/picture.jpg (remembered from then on).
  3. Settings for this computer only (keyboard layouts, a fixed screen
     layout...): see "This computer only" in README.md.
EOF
