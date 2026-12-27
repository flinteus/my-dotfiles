#!/bin/sh
# startx from a local TTY after logging in with elogind.
exec dbus-run-session -- "$HOME/.local/bin/bspwm-session"
