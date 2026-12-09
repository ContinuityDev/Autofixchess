#!/bin/bash
# Usage: run_fight_shots.sh <prefix>  -> <repo>/shots/<prefix>_f0*.png (needs xvfb-run)
set -euo pipefail
PREFIX=${1:-fight}
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${GODOT:-$(command -v godot || true)}"
if [[ -z "$GODOT" && -x "$HOME/bin/godot" ]]; then
  GODOT="$HOME/bin/godot"
fi
if [[ -z "$GODOT" ]]; then
  echo "godot not found; set GODOT=..." >&2
  exit 1
fi
mkdir -p "$ROOT/shots"
xvfb-run -a -s "-screen 0 1920x1080x24" "$GODOT" --path "$ROOT/godot" \
  --rendering-driver opengl3 --resolution 1920x1080 --script "$ROOT/tools/fight_shot_driver.gd" -- "$PREFIX"
