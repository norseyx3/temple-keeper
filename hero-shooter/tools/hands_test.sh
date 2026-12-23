#!/bin/bash
# clicks through every screen like a person, then checks that the mouse turns the view
cd "$(dirname "$0")/.."
for t in AGON_HANDS AGON_MOUSE; do env $t=1 timeout 110 xvfb-run -a -s "-screen 0 800x450x24" godot --rendering-driver opengl3 --audio-driver Dummy --resolution 800x450 2>&1 | grep -E "^ok|FAIL|fails|rror" | head -50 & done; wait
