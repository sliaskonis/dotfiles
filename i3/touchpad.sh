#!/bin/sh
# Touchpad: tap-to-click and natural scrolling, on whatever touchpad this
# computer has. Only touchpads have the "Tapping Enabled" setting, so mice
# are left alone. i3 runs this at login and on restart (Win+Shift+r).
for id in $(xinput list --id-only 2>/dev/null); do
    if xinput list-props "$id" 2>/dev/null | grep -q "libinput Tapping Enabled ("; then
        xinput set-prop "$id" "libinput Tapping Enabled" 1
        xinput set-prop "$id" "libinput Natural Scrolling Enabled" 1
    fi
done
