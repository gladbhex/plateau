#!/usr/bin/env bash
# package.sh — Create a drag-to-Applications DMG from the Release app.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

CONFIGURATION="${CONFIGURATION:-Release}"
"$ROOT/scripts/build.sh"

APP_SRC="$ROOT/build/Plateau.app"
if [[ ! -d "$APP_SRC" ]]; then
  echo "error: missing $APP_SRC — run scripts/build.sh first" >&2
  exit 1
fi

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP_SRC/Contents/Info.plist")"
BUILD="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$APP_SRC/Contents/Info.plist")"
NAME="Plateau-${VERSION}-build${BUILD}"

DIST="$ROOT/dist"
STAGE="$ROOT/build/dmg-stage"
DMG_RW="$ROOT/build/${NAME}-rw.dmg"
DMG_OUT="$DIST/${NAME}.dmg"

rm -rf "$STAGE"
mkdir -p "$STAGE" "$DIST"

echo "==> Staging DMG contents"
cp -R "$APP_SRC" "$STAGE/Plateau.app"
ln -s /Applications "$STAGE/Applications"

# Final distribution app copy
rm -rf "$DIST/Plateau.app"
cp -R "$APP_SRC" "$DIST/Plateau.app"

echo "==> Creating disk image"
rm -f "$DMG_RW" "$DMG_OUT"
hdiutil create \
  -volname "Plateau" \
  -srcfolder "$STAGE" \
  -ov \
  -format UDRW \
  "$DMG_RW" >/dev/null

# Compact to compressed read-only
hdiutil convert "$DMG_RW" -format ULMO -o "$DMG_OUT" >/dev/null
rm -f "$DMG_RW"
rm -rf "$STAGE"

echo "==> Checksum"
shasum -a 256 "$DMG_OUT" | tee "$DMG_OUT.sha256"

echo "==> Verifying mount"
MOUNT_POINT="$(hdiutil attach "$DMG_OUT" -nobrowse | awk '/\/Volumes\//{print $3; exit}')"
if [[ -z "${MOUNT_POINT:-}" || ! -d "$MOUNT_POINT/Plateau.app" ]]; then
  echo "error: DMG mount verification failed" >&2
  hdiutil detach "$MOUNT_POINT" >/dev/null 2>&1 || true
  exit 1
fi
if [[ ! -L "$MOUNT_POINT/Applications" ]]; then
  echo "error: Applications shortcut missing" >&2
  hdiutil detach "$MOUNT_POINT" >/dev/null 2>&1 || true
  exit 1
fi
echo "    mounted at $MOUNT_POINT"
echo "    app version $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$MOUNT_POINT/Plateau.app/Contents/Info.plist") ($(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$MOUNT_POINT/Plateau.app/Contents/Info.plist"))"
lipo -info "$MOUNT_POINT/Plateau.app/Contents/MacOS/Plateau" || true
codesign -dv "$MOUNT_POINT/Plateau.app" 2>&1 | head -5 || true
hdiutil detach "$MOUNT_POINT" >/dev/null

echo "==> Packaged:"
echo "    $DIST/Plateau.app"
echo "    $DMG_OUT"
echo "    $DMG_OUT.sha256"
