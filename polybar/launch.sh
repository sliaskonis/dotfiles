#!/bin/sh
# Starts one polybar per screen: "main" (with the tray icons) on the main screen,
# "side" on the others. Called by ~/.config/i3/monitors.sh, so it runs at login,
# on i3 restart (Win+Shift+r) and on Win+p.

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

# Logs, if a bar misbehaves: /run/user/<id>/polybar-<screen>.log
logdir="${XDG_RUNTIME_DIR:-/tmp}"
for m in $monitors; do
    if [ "$m" = "$primary" ]; then bar=main; else bar=side; fi
    MONITOR="$m" polybar --reload "$bar" >"$logdir/polybar-$m.log" 2>&1 &
done
