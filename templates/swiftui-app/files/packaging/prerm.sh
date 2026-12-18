#!/bin/sh
# Unregister the app icon before the files are removed (not on upgrade).
APP="@PREFIX@/Applications/__NAME__.app"
case "$1" in
  remove|purge)
    UICACHE="$(command -v uicache 2>/dev/null || echo @PREFIX@/usr/bin/uicache)"
    if [ -x "$UICACHE" ]; then "$UICACHE" -u "$APP" || true; fi ;;
esac
exit 0
