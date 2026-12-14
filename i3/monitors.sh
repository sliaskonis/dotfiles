#!/bin/sh
# Arranges the screens, then (re)starts polybar so every screen gets its bar.
# i3 runs this at login and on restart (Win+Shift+r); Win+p runs it too.

arrange_screens() {
    # 1. A layout you saved with "autorandr --save <name>" wins when it matches.
    if [ -n "$(autorandr --detected 2>/dev/null)" ]; then
        autorandr --change
        return
    fi

    # 2. Desk layout when both Dell monitors are plugged into the dock:
    #    left Dell (DP-2-1-1) | middle Dell (DP-2-8, main) | laptop (eDP-1).
    #    The names come from the dock ports, so they stay the same as long as the cables do.
    #    On another computer these screens aren't there, so step 3 is used instead.
    #    To set up a fixed layout there: arrange screens with arandr, then run
    #    "autorandr --save home" and step 1 picks it up from then on.
    #    Tries 120 Hz first and falls back to the default refresh rate.
    LEFT=DP-2-1-1
    MIDDLE=DP-2-8
    connected=$(xrandr --query | awk '/ connected/ {print $1}')
    if echo "$connected" | grep -qx "$LEFT" && echo "$connected" | grep -qx "$MIDDLE"; then
        xrandr --output "$LEFT" --mode 1920x1080 --rate 120 --pos 0x0 \
               --output "$MIDDLE" --primary --mode 1920x1080 --rate 120 --pos 1920x0 \
               --output eDP-1 --mode 1920x1080 --pos 3840x0 ||
        xrandr --output "$LEFT" --mode 1920x1080 --pos 0x0 \
               --output "$MIDDLE" --primary --mode 1920x1080 --pos 1920x0 \
               --output eDP-1 --mode 1920x1080 --pos 3840x0
    else
        # 3. Anything else (laptop alone, a projector...): turn on what's connected.
        xrandr --auto
    fi
}

arrange_screens

# Bars: polybar, one per screen. (Delete this line to go back to i3's own bar.)
~/.config/polybar/launch.sh
