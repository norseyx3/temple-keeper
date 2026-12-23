#!/bin/bash
# shot.sh "title;fight:raijin:12" [out dir] : pictures without a screen
cd "$(dirname "$0")/.."; HUBRIS_TEST=shots HUBRIS_SHOT="$1" HUBRIS_OUT=${2:-/tmp/shots} timeout 110 xvfb-run -a -s "-screen 0 1600x900x24" godot --rendering-driver opengl3 --audio-driver Dummy --resolution 1600x900 --fixed-fps 60 2>&1 | grep -E "ERROR|shot |at:" | sort | uniq -c | sort -rn | head -${N:-24}
