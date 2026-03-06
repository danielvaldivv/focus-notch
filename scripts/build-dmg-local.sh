#!/usr/bin/env bash
# Build a local (unsigned) DMG for layout testing.
# Usage: bash scripts/build-dmg-local.sh
set -euo pipefail

VERSION=$(defaults read "$(pwd)/FocusNotch.xcodeproj/project.pbxproj" MARKETING_VERSION 2>/dev/null || echo "1.0")
EXPORT_DIR="build/export"
DMG_PATH="build/FocusNotch-${VERSION}-unsigned.dmg"
BG="scripts/dmg-background.png"

echo "→ Generating DMG background…"
swift scripts/make-dmg-background.swift

echo "→ Building FocusNotch (Release, no signing)…"
xcodebuild build \
  -project FocusNotch.xcodeproj \
  -scheme FocusNotch \
  -configuration Release \
  -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO

APP_PATH=$(find build/DerivedData -name "FocusNotch.app" -type d | head -1)
echo "→ App built at: $APP_PATH"

mkdir -p "$EXPORT_DIR"
rm -rf "$EXPORT_DIR/FocusNotch.app"
cp -R "$APP_PATH" "$EXPORT_DIR/"

echo "→ Creating DMG…"
rm -f "$DMG_PATH"
create-dmg \
  --volname "FocusNotch $VERSION" \
  --window-pos 200 120 \
  --window-size 560 340 \
  --icon-size 128 \
  --icon "FocusNotch.app" 140 170 \
  --hide-extension "FocusNotch.app" \
  --app-drop-link 420 170 \
  --background "$BG" \
  "$DMG_PATH" \
  "$EXPORT_DIR/"

echo "✓ Done: $DMG_PATH"
open "$(dirname "$DMG_PATH")"
