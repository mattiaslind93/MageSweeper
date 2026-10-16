#!/bin/zsh
set -eu
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-/Users/mattiaslind/Applications/Godot-4.7.2.app/Contents/MacOS/Godot}"
exec "$GODOT_BIN" --path "$PROJECT_DIR"
