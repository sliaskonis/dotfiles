#!/usr/bin/env python3
"""Make i3's window borders follow picom's rounded corners.

picom can only draw a border along a rounded corner if it knows how thick the
border is. Window managers normally publish that in the _NET_FRAME_EXTENTS
window property, but i3 doesn't. This script sets it on every window and keeps
it up to date (borders appear and disappear as windows open and close, because
of `hide_edge_borders smart`).

i3 starts it at login (see the "Looks" section of ~/.config/i3/config).
"""
import fcntl
import json
import os
import subprocess
import time

# i3 events that can change a window's border. Title changes are skipped:
# they happen constantly (terminals) and never change borders.
EVENTS = ["window", "workspace", "binding", "output"]
SKIP_WINDOW_CHANGES = {"title", "mark", "urgent"}

last = {}  # window id -> extents we set


def windows(node):
    if node.get("window") and node.get("type") in ("con", "floating_con"):
        yield node
    for child in node.get("nodes", []) + node.get("floating_nodes", []):
        yield from windows(child)


def update():
    out = subprocess.run(["i3-msg", "-t", "get_tree"], capture_output=True, text=True)
    if out.returncode != 0:
        return
    seen = set()
    for w in windows(json.loads(out.stdout)):
        rect, inner = w["rect"], w["window_rect"]
        left, top = inner["x"], inner["y"]
        right = rect["width"] - inner["x"] - inner["width"]
        bottom = rect["height"] - inner["y"] - inner["height"]
        ext = tuple(max(v, 0) for v in (left, right, top, bottom))
        wid = w["window"]
        seen.add(wid)
        if last.get(wid) != ext:
            subprocess.run(
                ["xprop", "-id", str(wid), "-f", "_NET_FRAME_EXTENTS", "32c",
                 "-set", "_NET_FRAME_EXTENTS", ",".join(map(str, ext))],
                stderr=subprocess.DEVNULL,
            )
            last[wid] = ext
    for wid in list(last):
        if wid not in seen:
            del last[wid]


def main():
    # Only one copy at a time: i3 runs this again on every restart.
    lock = open(os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "i3-frame-extents.lock"), "w")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        return
    failures = 0
    while failures < 10:
        update()
        started = time.monotonic()
        sub = subprocess.Popen(
            ["i3-msg", "-t", "subscribe", "-m", json.dumps(EVENTS)],
            stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True,
        )
        for line in sub.stdout:
            try:
                event = json.loads(line)
            except ValueError:
                continue
            if event.get("change") in SKIP_WINDOW_CHANGES:
                continue
            update()
        sub.wait()
        # The connection ends when i3 restarts (Win+Shift+r): reconnect.
        # If i3 is gone for good (logged out), give up after a few tries.
        failures = failures + 1 if time.monotonic() - started < 5 else 0
        time.sleep(1)


if __name__ == "__main__":
    main()
