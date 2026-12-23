#!/bin/bash
# clicks and plays through every screen like a person would. Run before every release. Exit 0 only if clean.
cd "$(dirname "$0")/.."; O=$(mktemp)
HOME=$(mktemp -d) HUBRIS_TEST=hands timeout 110 xvfb-run -a -s "-screen 0 1280x720x24" "$(command -v godot)" --fixed-fps 60 --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 > "$O" 2>&1
grep -hE "^ok|FAIL|fails|rror" "$O" | grep -v "ok    on screen" | head -100; grep -qx "fails: 0" "$O" && ! grep -q "SCRIPT ERROR" "$O" && echo CLEAN
