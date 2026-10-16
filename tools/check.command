#!/bin/zsh
set -eu
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-/Users/mattiaslind/Applications/Godot-4.7.2.app/Contents/MacOS/Godot}"
"$GODOT_BIN" --headless --path "$PROJECT_DIR" --editor --import --quit
"$GODOT_BIN" --headless --path "$PROJECT_DIR" --script res://tests/test_rules.gd
"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_playthrough.gd

"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_camera.gd

"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_leaf_reset.gd

"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_art_environment.gd

"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_storybook.gd

"$GODOT_BIN" --path "$PROJECT_DIR" --audio-driver Dummy --resolution 430x860 --script res://tests/test_action_queue.gd
