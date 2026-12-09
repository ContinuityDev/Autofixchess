#!/bin/bash
# Usage: run_shots.sh <prefix>   (e.g. baseline | sprites). Writes /workspace/pac-port/shots/<prefix>_*.png
PREFIX=${1:-baseline}
xvfb-run -a -s "-screen 0 1920x1080x24" /workspace/tools/godot --path /workspace/pac-port/godot \
  --rendering-driver opengl3 --resolution 1920x1080 --script /workspace/pac-port/tools/shot_driver.gd -- "$PREFIX"
