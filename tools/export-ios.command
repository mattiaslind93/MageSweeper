#!/bin/zsh
# Generates an unsigned Xcode project in a NEW folder; never overwrites an export.
set -eu
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-/Users/mattiaslind/Applications/Godot-4.7.2.app/Contents/MacOS/Godot}"
EXPORT_DIR="$PROJECT_DIR/build/ios-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$EXPORT_DIR"
"$GODOT_BIN" --headless --path "$PROJECT_DIR" --export-debug iOS "$EXPORT_DIR/MageSweeper.zip"
print "Xcode project: $EXPORT_DIR/MageSweeper.xcodeproj"
print 'Before physical-device Run: replace REPLACEME1 with your signing Team and choose a unique bundle identifier.'
