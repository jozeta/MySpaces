#!/bin/bash
# Builds build/MySpaces.app. Usage: scripts/build-app.sh [release|debug] (default release:
# the overlay does per-frame image work that is 100x slower unoptimised)
# Signs with MYSPACES_SIGN_IDENTITY (default "Apple Development") so TCC grants survive rebuilds.
set -euo pipefail
CONFIG="${1:-release}"
IDENTITY="${MYSPACES_SIGN_IDENTITY:-Apple Development}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

swift build -c "$CONFIG" --product MySpaces
BIN="$(swift build -c "$CONFIG" --show-bin-path)/MySpaces"

APP="build/MySpaces.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/MySpaces"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --options runtime --sign "$IDENTITY" "$APP"
codesign --verify --strict "$APP"
echo "$ROOT/$APP"
