#!/bin/sh
# Build a TrollStore-style .tipa (zip with Payload/__NAME__.app) from the Theos build.
# Usage: sh packaging/make_tipa.sh   (run after `make package` / `make stage`)
# Documented helper only: it never installs anything.
set -eu
cd "$(dirname "$0")/.."
APP="$(find .theos/_ -maxdepth 4 -name '__NAME__.app' -type d | head -n 1)"
[ -n "$APP" ] || { echo "run 'make package' (or 'make stage') first" >&2; exit 1; }
OUT="packages/__NAME__.tipa"
TMP="$(mktemp -d)"
mkdir -p "$TMP/Payload" packages
cp -R "$APP" "$TMP/Payload/"
# TrollStore re-signs on install with its own fake-signature (ldid/CoreTrust bypass);
# entitlements must already be embedded:  ldid -S__NAME__.entitlements Payload/__NAME__.app/__NAME__
( cd "$TMP" && zip -qry "$OLDPWD/$OUT" Payload )
rm -rf "$TMP"
echo "wrote $OUT"
