#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
DMG_PATH="$DIST_DIR/NiqaaSpace.dmg"

if [ -z "${DEVELOPER_ID_APPLICATION:-}" ]; then
  echo "Missing DEVELOPER_ID_APPLICATION, for example: Developer ID Application: Name (TEAMID)" >&2
  exit 2
fi

if [ -n "${NOTARY_KEYCHAIN_PROFILE:-}" ]; then
  NOTARY_ARGS=(--keychain-profile "$NOTARY_KEYCHAIN_PROFILE")
else
  : "${APPLE_ID:?Missing APPLE_ID}"
  : "${APP_SPECIFIC_PASSWORD:?Missing APP_SPECIFIC_PASSWORD}"
  : "${TEAM_ID:?Missing TEAM_ID}"
  NOTARY_ARGS=(--apple-id "$APPLE_ID" --password "$APP_SPECIFIC_PASSWORD" --team-id "$TEAM_ID")
fi

"$ROOT_DIR/Scripts/build_app.sh"

xcrun notarytool submit "$DMG_PATH" "${NOTARY_ARGS[@]}" --wait
xcrun stapler staple "$DMG_PATH"
spctl -a -vv --type open "$DMG_PATH"

echo "Signed and notarized: $DMG_PATH"
