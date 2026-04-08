#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CACHE_DIR="$ROOT_DIR/.cache/clang"
OUTPUT_DIR="$ROOT_DIR/Build/Validation"
OUTPUT_BIN="$OUTPUT_DIR/MyHidBarValidation"

mkdir -p "$CACHE_DIR" "$OUTPUT_DIR"

/usr/bin/env CLANG_MODULE_CACHE_PATH="$CACHE_DIR" \
    /Library/Developer/CommandLineTools/usr/bin/swiftc \
    -sdk /Library/Developer/CommandLineTools/SDKs/MacOSX15.4.sdk \
    -target arm64-apple-macos14.0 \
    "$ROOT_DIR/Sources/HidBarCore/AppConfiguration.swift" \
    "$ROOT_DIR/Sources/HidBarCore/GlobalShortcut.swift" \
    "$ROOT_DIR/Sources/HidBarCore/OverlayLayout.swift" \
    "$ROOT_DIR/Scripts/ValidationMain.swift" \
    -o "$OUTPUT_BIN"

"$OUTPUT_BIN"
