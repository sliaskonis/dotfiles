#!/bin/sh
# Arranges the screens, then (re)starts polybar so every screen gets its bar.
# i3 runs this at login and on restart (Win+Shift+r); Win+p runs it too.
#
# For a fixed layout (say, a monitor at home with the laptop screen off):
# arrange the screens with arandr, then run "autorandr --save <name>". That
# layout is used from then on whenever the same screens are connected.
# Otherwise every connected screen is turned on.
if [ -n "$(autorandr --detected 2>/dev/null)" ]; then
    autorandr --change
else
    xrandr --auto
fi

~/.config/polybar/launch.sh
