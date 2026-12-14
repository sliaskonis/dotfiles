#!/bin/sh
# Wallpaper picker: browse pictures with the arrow keys, press Enter to make
# the one shown your wallpaper, press q to close.
# feh saves your choice in ~/.fehbg, which i3 runs at login and on Win+Shift+r.
# Folders to browse can also be given: wallpaper-picker.sh ~/Downloads
if [ $# -eq 0 ]; then
    set -- "$HOME/Pictures" "$HOME/.local/share/backgrounds" /usr/share/backgrounds
fi
exec feh --quiet --scale-down --auto-zoom --draw-actions \
    --title 'Wallpaper picker: arrows = browse, Enter = set as wallpaper, q = close' \
    --action ';[Set as wallpaper]feh --bg-fill %F' "$@"
