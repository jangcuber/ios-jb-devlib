#!/bin/sh
# Register the app with SpringBoard/LaunchServices after install/upgrade.
# The PREFIX token is replaced by the Makefile at package time ("/var/jb" rootless, "" rootful).
APP="@PREFIX@/Applications/__NAME__.app"
UICACHE="$(command -v uicache 2>/dev/null || echo @PREFIX@/usr/bin/uicache)"
if [ -x "$UICACHE" ]; then "$UICACHE" -p "$APP" || true; fi
exit 0
