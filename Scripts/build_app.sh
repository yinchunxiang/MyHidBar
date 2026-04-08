#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CACHE_DIR="$ROOT_DIR/.cache/clang"
SCRATCH_DIR="$ROOT_DIR/.build-release"
APP_DIR="$ROOT_DIR/Build/MyHidBar.app"
EXECUTABLE_PATH="$SCRATCH_DIR/arm64-apple-macosx/release/MyHidBar"

mkdir -p "$CACHE_DIR" "$ROOT_DIR/Build"

/usr/bin/env \
    CLANG_MODULE_CACHE_PATH="$CACHE_DIR" \
    SWIFTPM_MODULECACHE_OVERRIDE="$CACHE_DIR" \
    swift build \
    --configuration release \
    --disable-sandbox \
    --scratch-path "$SCRATCH_DIR"

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$EXECUTABLE_PATH" "$APP_DIR/Contents/MacOS/MyHidBar"

cat > "$APP_DIR/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>MyHidBar</string>
    <key>CFBundleIdentifier</key>
    <string>com.codex.MyHidBar</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>MyHidBar</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>NSScreenCaptureUsageDescription</key>
    <string>MyHidBar captures the menu bar background so hidden icons blend seamlessly into macOS.</string>
</dict>
</plist>
PLIST

/usr/bin/codesign --force --deep --sign - "$APP_DIR" >/dev/null 2>&1 || true

echo "Built app bundle at: $APP_DIR"
