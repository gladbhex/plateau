#!/usr/bin/env bash
# build.sh — Release build of Plateau (universal when the toolchain allows).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

CONFIGURATION="${CONFIGURATION:-Release}"
SCHEME="${SCHEME:-Plateau}"
PROJECT="${PROJECT:-Plateau.xcodeproj}"
DERIVED="${DERIVED_DATA_PATH:-$ROOT/build/DerivedData}"
ARCHIVE_DIR="$ROOT/build"

mkdir -p "$ARCHIVE_DIR"

# Clear Finder/resource-fork xattrs that break codesign.
find "$ROOT/Plateau" -xattrname com.apple.FinderInfo -print0 2>/dev/null | xargs -0 xattr -d com.apple.FinderInfo 2>/dev/null || true
xattr -cr "$ROOT/Plateau" 2>/dev/null || true

SIGN_ID="${CODE_SIGN_IDENTITY:--}"

# Build unsigned first — iCloud/FileProvider "com.apple.provenance" xattrs on this
# machine break Xcode's in-build codesign step ("resource fork … not allowed").
echo "==> Building $SCHEME ($CONFIGURATION) (unsigned, then manual codesign)"
xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -destination 'generic/platform=macOS' \
  -derivedDataPath "$DERIVED" \
  ONLY_ACTIVE_ARCH=NO \
  CODE_SIGNING_ALLOWED=NO \
  build

APP="$DERIVED/Build/Products/$CONFIGURATION/Plateau.app"
if [[ ! -d "$APP" ]]; then
  echo "error: expected app missing at $APP" >&2
  exit 1
fi

xattr -cr "$APP" 2>/dev/null || true
codesign --force --deep --sign "$SIGN_ID" "$APP"
codesign --verify --verbose=2 "$APP"

echo "==> Built: $APP"
echo "==> Version: $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist") ($(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$APP/Contents/Info.plist"))"
echo "==> Architectures:"
lipo -info "$APP/Contents/MacOS/Plateau" || true
echo "==> codesign:"
codesign -dv --verbose=2 "$APP" 2>&1 | sed -n '1,20p' || true

# Copy a stable path for packaging
rm -rf "$ARCHIVE_DIR/Plateau.app"
ditto "$APP" "$ARCHIVE_DIR/Plateau.app"
xattr -cr "$ARCHIVE_DIR/Plateau.app" 2>/dev/null || true
codesign --force --deep --sign "$SIGN_ID" "$ARCHIVE_DIR/Plateau.app"
echo "==> Copied to $ARCHIVE_DIR/Plateau.app"
