#!/bin/sh
# Starts one polybar per screen: "main" (with the tray icons) on the main screen,
# "side" on the others. i3 runs it at login and on restart (Win+Shift+r).

# One run at a time, in case something else starts it at the same moment.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/polybar-launch.lock"
flock -w 10 9

# Stop the bars that are running and wait (up to 5 s) until they're gone.
pkill -u "$(id -u)" -x polybar
i=0
while pgrep -u "$(id -u)" -x polybar >/dev/null && [ "$i" -lt 25 ]; do
    sleep 0.2
    i=$((i + 1))
done

monitors=$(polybar --list-monitors | cut -d: -f1)
primary=$(polybar --list-monitors | awk -F: '/\(primary\)/ {print $1; exit}')
[ -n "$primary" ] || primary=$(echo "$monitors" | head -n 1)

# Text size: X's Xft.dpi if this computer sets one (for scaling), else 96.
DPI=$(xrdb -query | awk '/^Xft.dpi:/ {print $2}')
export DPI="${DPI:-96}"

# Logs, if a bar misbehaves: /run/user/<id>/polybar-<screen>.log
logdir="${XDG_RUNTIME_DIR:-/tmp}"
for m in $monitors; do
    if [ "$m" = "$primary" ]; then bar=main; else bar=side; fi
    MONITOR="$m" polybar --reload "$bar" >"$logdir/polybar-$m.log" 2>&1 9>&- &
done
