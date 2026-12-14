#!/usr/bin/python3
"""Shows a notification as one line in the middle of polybar for a few seconds.

dunst runs this for every notification (the [to-polybar] rule in
~/.config/dunst/dunstrc) as:  notify.py appname summary body icon urgency
It puts the text in polybar's "notify" module, then clears it again unless a
newer notification has replaced it in the meantime.
"""
import html
import os
import re
import subprocess
import sys
import time

# How long a notification stays in the bar, in seconds, and its title color
# (polybar's dim / accent / alert colors).
SECONDS = {"LOW": 4, "NORMAL": 6, "CRITICAL": 15}
COLOR = {"LOW": "#7f849c", "NORMAL": "#89b4fa", "CRITICAL": "#f38ba8"}
# Longer notifications are cut off with "…" (Win+n shows them in full).
MAX_CHARS = 80


def clean(text):
    text = re.sub(r"<[^>]*>", "", text)  # markup such as <b> or <a href=...>
    text = html.unescape(text)
    text = " ".join(text.split())  # line breaks, tabs, repeated spaces
    return text.replace("%{", "% {")  # so text can't act as a polybar format tag


def shorten(text, n):
    return text if len(text) <= n else text[: max(n - 1, 0)] + "…"


def bar(*args):
    subprocess.run(["polybar-msg", "action", "notify", *args],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


_, _app, summary, body, _icon, urgency = (sys.argv + [""] * 6)[:6]
urgency = urgency.upper() if urgency.upper() in SECONDS else "NORMAL"
summary, body = clean(summary), clean(body)

if not summary:
    summary, body = body, ""
summary = shorten(summary, MAX_CHARS)
body = shorten(body, MAX_CHARS - len(summary) - 2)
text = "%{F" + COLOR[urgency] + "}" + summary + "%{F-}"
if body:
    text += "  " + body

# Remember which notification is showing, so this one's timer doesn't clear a newer one.
state = os.path.join(os.environ.get("XDG_RUNTIME_DIR") or "/tmp", f"polybar-notify-{os.getuid()}")
me = str(time.time_ns())
with open(state, "w") as f:
    f.write(me)

bar("send", text)
time.sleep(SECONDS[urgency])
try:
    with open(state) as f:
        if f.read() == me:
            bar("hook", "0")  # clear
except OSError:
    pass
