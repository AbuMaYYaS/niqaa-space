#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WIN_DIR="$ROOT_DIR/windows"
DIST_DIR="$ROOT_DIR/dist/windows"

echo "=== Preparing Niqaa for Windows ==="
cd "$WIN_DIR"

mkdir -p "$DIST_DIR"

# Package portable source package and zip
ZIP_PATH="$DIST_DIR/Niqaa-Windows-Portable.zip"
rm -f "$ZIP_PATH"

echo "Creating Windows distribution archive..."
COPYFILE_DISABLE=1 ditto -c -k --norsrc --noextattr "$WIN_DIR" "$ZIP_PATH"

echo "Windows release package ready at: $ZIP_PATH"
