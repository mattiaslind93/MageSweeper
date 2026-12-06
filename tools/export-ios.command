#!/bin/zsh
# Generates an unsigned Xcode project in a NEW folder; never overwrites an export.
set -eu
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-}"
if [ -z "$GODOT_BIN" ]; then
  if command -v godot >/dev/null 2>&1; then
    GODOT_BIN="$(command -v godot)"
  elif [ -x "/Applications/Godot.app/Contents/MacOS/Godot" ]; then
    GODOT_BIN="/Applications/Godot.app/Contents/MacOS/Godot"
  else
    echo "Set GODOT_BIN to your Godot 4.7.2 executable." >&2
    exit 1
  fi
fi
EXPORT_DIR="$PROJECT_DIR/build/ios-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$EXPORT_DIR"
"$GODOT_BIN" --headless --path "$PROJECT_DIR" --export-debug iOS "$EXPORT_DIR/MageSweeper.zip"
print "Xcode project: $EXPORT_DIR/MageSweeper.xcodeproj"
print 'Before physical-device Run: replace REPLACEME1 with your signing Team and choose a unique bundle identifier.'
