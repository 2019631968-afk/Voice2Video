#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO_ROOT="$(cd "$ROOT/.." && pwd)"
APP_NAME="配音转视频"
BUILD_DIR="$ROOT/build"
APP_DIR="$BUILD_DIR/$APP_NAME.app"
OUTPUTS="$REPO_ROOT/dist"
DESKTOP_APP="/Users/lijihua/Desktop/$APP_NAME.app"

osascript -e 'tell application "配音转视频" to quit' >/dev/null 2>&1 || true
osascript -e 'tell application "音频分离" to quit' >/dev/null 2>&1 || true
pkill -x "$APP_NAME" >/dev/null 2>&1 || true
pkill -x "音频分离" >/dev/null 2>&1 || true
sleep 0.4

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources" "$OUTPUTS"

python3 "$ROOT/Scripts/make_icon.py" >/dev/null
iconutil -c icns "$BUILD_DIR/AppIcon.iconset" -o "$APP_DIR/Contents/Resources/AppIcon.icns"

cp "$ROOT/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"

swiftc \
  -target arm64-apple-macos13.0 \
  -parse-as-library \
  -O \
  "$ROOT"/Sources/*.swift \
  -o "$APP_DIR/Contents/MacOS/$APP_NAME" \
  -framework SwiftUI \
  -framework AppKit \
  -framework UniformTypeIdentifiers \
  -framework AVFoundation \
  -framework CoreVideo \
  -framework CoreMedia

chmod +x "$APP_DIR/Contents/MacOS/$APP_NAME"
"$ROOT/Scripts/bundle_ai_runtime.sh" \
  "$APP_DIR/Contents/Resources/AIService"
codesign --force --deep --sign - "$APP_DIR" >/dev/null

rm -rf "$OUTPUTS/$APP_NAME.app"
rm -rf "$OUTPUTS/音频分离.app"
cp -R "$APP_DIR" "$OUTPUTS/$APP_NAME.app"
cp "$BUILD_DIR/AppIcon-preview.png" "$OUTPUTS/AppIcon-preview.png"

if [ "${INSTALL_DESKTOP:-1}" = "1" ] && [ -d "/Users/lijihua/Desktop" ]; then
  rm -rf "/Users/lijihua/Desktop/音频分离.app"
  rm -rf "$DESKTOP_APP"
  cp -R "$OUTPUTS/$APP_NAME.app" "$DESKTOP_APP"
fi

echo "$OUTPUTS/$APP_NAME.app"
