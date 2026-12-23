#!/bin/sh
# tools/shots.sh spec...   pictures into shots/ (see tests/shot.gd), up to 3 at a time
cd "$(dirname "$0")/.."; mkdir -p shots
printf '%s\n' "$@" | xargs -P 3 -n "$(( ($# + 2) / 3 ))" sh -c 'timeout 100 xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --script res://tests/shot.gd -- "$PWD/shots" "$@" 2>&1 | grep -A4 "SCRIPT ERROR"' _
true
