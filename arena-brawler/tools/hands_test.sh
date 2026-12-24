#!/bin/bash
# clicks and plays through every screen like a person would, in two halves at once. Run before every release. Exit 0 only if clean.
cd "$(dirname "$0")/.."; D=$(mktemp -d); G="$(command -v godot)"
for p in alone friends; do mkdir $D/$p; HOME=$D/$p HUBRIS_PART=$p HUBRIS_TEST=hands timeout ${LIMIT:-280} xvfb-run -a -s "-screen 0 1280x720x24" "$G" --fixed-fps 60 --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 > $D/$p.txt 2>&1 & done; wait
grep -hE "^ok|FAIL|fails|rror" $D/*.txt | grep -v "ok    on screen" | head -100
[ "$(grep -lx "fails: 0" $D/*.txt | wc -l)" = 2 ] && ! grep -q "SCRIPT ERROR" $D/*.txt && echo CLEAN
