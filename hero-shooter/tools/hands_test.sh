#!/bin/bash
# clicks through every screen like a person, checks that the mouse turns the view, then crosses the ways through the game (a match ending under an open menu). Exit 0 only if all three parts ran to the end clean.
cd "$(dirname "$0")/.."; D=$(mktemp -d)
for t in AGON_HANDS AGON_MOUSE AGON_FLOWS; do F=; [ $t = AGON_FLOWS ] && F="--fixed-fps 20"; env $t=1 timeout 280 xvfb-run -a -s "-screen 0 480x270x24" godot --rendering-driver opengl3 --audio-driver Dummy $F --resolution 480x270 > $D/$t 2>&1 & done; wait
grep -hE "^ok|FAIL|fails|rror" $D/* | head -100
N=$(grep -lx "fails: 0" $D/* | wc -l); [ $N = 3 ] && echo "ALL PARTS CLEAN" || { echo "NOT CLEAN: $N of 3 parts passed"; exit 1; }
