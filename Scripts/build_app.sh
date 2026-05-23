#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PRODUCT_NAME="Niqaa"
APP_NAME="Niqaa"
DIST_DIR="$ROOT_DIR/dist"
APP_PATH="$DIST_DIR/$APP_NAME.app"
DMG_STAGING_DIR="$DIST_DIR/dmg-root"
INFO_PLIST="$ROOT_DIR/Support/Info.plist"
ICONSET_PATH="$ROOT_DIR/Support/AppIcon.iconset"
ICON_PATH="$ROOT_DIR/Support/AppIcon.icns"
DHIKR_FONT_PATH="${NIQAA_DHIKR_FONT_PATH:-$ROOT_DIR/LocalAssets/Fonts/thmanyahserifdisplay-Medium.otf}"
DHIKR_FONT_NAME="thmanyahserifdisplay-Medium.otf"

cd "$ROOT_DIR"

swift build -c release --product "$PRODUCT_NAME"
BUILD_DIR="$(swift build -c release --show-bin-path)"

swift "$ROOT_DIR/Scripts/make_icon.swift" "$ICONSET_PATH"
iconutil -c icns "$ICONSET_PATH" -o "$ICON_PATH"

rm -rf "$APP_PATH" "$DIST_DIR/Niqaa Space.app" "$DIST_DIR/Niqaa Space 2.app"
mkdir -p "$APP_PATH/Contents/MacOS" "$APP_PATH/Contents/Resources"

cp "$BUILD_DIR/$PRODUCT_NAME" "$APP_PATH/Contents/MacOS/$PRODUCT_NAME"
cp "$INFO_PLIST" "$APP_PATH/Contents/Info.plist"
cp "$ICON_PATH" "$APP_PATH/Contents/Resources/AppIcon.icns"
if [ -f "$DHIKR_FONT_PATH" ]; then
  mkdir -p "$APP_PATH/Contents/Resources/Fonts"
  cp "$DHIKR_FONT_PATH" "$APP_PATH/Contents/Resources/Fonts/$DHIKR_FONT_NAME"
else
  echo "Optional dhikr font not bundled: $DHIKR_FONT_PATH"
fi
chmod +x "$APP_PATH/Contents/MacOS/$PRODUCT_NAME"

if command -v codesign >/dev/null 2>&1; then
  if [ -n "${DEVELOPER_ID_APPLICATION:-}" ]; then
    codesign --force --deep --options runtime --timestamp --sign "$DEVELOPER_ID_APPLICATION" "$APP_PATH" >/dev/null
  else
    codesign --force --deep --sign - --timestamp=none "$APP_PATH" >/dev/null
  fi
fi

rm -f \
  "$DIST_DIR/Niqaa-macOS.zip" \
  "$DIST_DIR/Niqaa.dmg" \
  "$DIST_DIR/NiqaaSpace-macOS.zip" \
  "$DIST_DIR/NiqaaSpace.dmg"
COPYFILE_DISABLE=1 ditto --norsrc --noextattr -c -k --keepParent "$APP_PATH" "$DIST_DIR/Niqaa-macOS.zip"

if command -v hdiutil >/dev/null 2>&1; then
  rm -rf "$DMG_STAGING_DIR"
  mkdir -p "$DMG_STAGING_DIR"
  cp -R "$APP_PATH" "$DMG_STAGING_DIR/$APP_NAME.app"
  ln -s /Applications "$DMG_STAGING_DIR/Applications"
  hdiutil create \
    -volname "$APP_NAME" \
    -srcfolder "$DMG_STAGING_DIR" \
    -ov \
    -format UDZO \
    "$DIST_DIR/Niqaa.dmg" >/dev/null
  rm -rf "$DMG_STAGING_DIR"
fi

echo "Built: $APP_PATH"
echo "ZIP:   $DIST_DIR/Niqaa-macOS.zip"
if [ -f "$DIST_DIR/Niqaa.dmg" ]; then
  echo "DMG:   $DIST_DIR/Niqaa.dmg"
fi
