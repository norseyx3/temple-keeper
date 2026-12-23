#!/bin/bash
# clicks through every screen like a person, then checks that the mouse turns the view. Exit 0 only if both parts ran to the end clean.
cd "$(dirname "$0")/.."; D=$(mktemp -d)
for t in AGON_HANDS AGON_MOUSE; do env $t=1 timeout 100 xvfb-run -a -s "-screen 0 800x450x24" godot --rendering-driver opengl3 --audio-driver Dummy --resolution 800x450 > $D/$t 2>&1 & done; wait
grep -hE "^ok|FAIL|fails|rror" $D/* | head -100
N=$(grep -lx "fails: 0" $D/* | wc -l); [ $N = 2 ] && echo "BOTH PARTS CLEAN" || { echo "NOT CLEAN: $N of 2 parts passed"; exit 1; }
