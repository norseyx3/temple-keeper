#!/bin/bash
# clicks through every screen like a person, checks that the mouse turns the view, then crosses the ways through the game (a match ending under an open menu). Exit 0 only if all five parts ran to the end clean.
cd "$(dirname "$0")/.."; D=$(mktemp -d)
run() { env $1 timeout 280 xvfb-run -a -s "-screen 0 480x270x24" godot --rendering-driver opengl3 --audio-driver Dummy $3 --resolution $2 > $D/$1 2>&1; }
run AGON_HANDS=1 480x270 & run AGON_HANDS=2 480x270 & run AGON_MOUSE=1 480x270 & run AGON_FLOWS=1 160x90 "--fixed-fps 20" & run AGON_FLOWS=2 160x90 "--fixed-fps 20" & wait
grep -hE "^ok|FAIL|fails|rror" $D/* | head -100
N=$(grep -lx "fails: 0" $D/* | wc -l); [ $N = 5 ] && echo "ALL PARTS CLEAN" || { echo "NOT CLEAN: $N of 5 parts passed"; exit 1; }
