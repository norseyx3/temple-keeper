#!/bin/sh
# tools/templates.sh OUT     every drawing in the game as a PNG to paint over
cd "$(dirname "$0")/.."; mkdir -p "$1"
timeout 300 xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy --script res://tests/templates.gd -- "$(realpath "$1")" 2>&1 | grep -E "ERROR|at:|templates|pose" | grep -v "clear (core" | head -20
