#!/bin/zsh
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
"$GODOT_BIN" --headless --path "$PROJECT_DIR" --editor --import --quit
"$GODOT_BIN" --headless --path "$PROJECT_DIR" --script res://tests/test_rules.gd
"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_playthrough.gd

"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_camera.gd

"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_leaf_reset.gd

"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_art_environment.gd

"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_storybook.gd

"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_action_queue.gd
