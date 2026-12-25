#!/bin/bash
# Every check, in thirteen parts, four at a time. Prints only what failed.
cd "$(dirname "$0")/.."; o=$(mktemp -d)
run() { env $1 timeout 115 godot --headless --fixed-fps 60 --script res://tests/checks.gd 2>&1 | head -c 2000000 > "$o/$2"; }
run PART=1/2 a & run PART=2/2 b & run ONLY_PAIRS=1 c & run ONLY_SIEGE=1 d & wait
run ONLY_TECH=1 e & for i in 1 2 3; do run ONLY_DOORS=$i/3 f$i & done; wait
for i in 0 1 2 3; do PART=$i SECS=25 timeout 100 godot --headless --fixed-fps 60 --script res://tests/snaps.gd 2>&1 | head -c 2000000 > "$o/g$i" & done; wait   # everyone in the cast, ten at a time
timeout 100 godot --headless --fixed-fps 60 --script res://tests/quiet.gd 2>&1 | tail -9 > "$o/h"   # bots left alone look about them, and listen when spoken to
for f in a b c d e f1 f2 f3 g0 g1 g2 g3 h; do grep -E "^FAIL|SCRIPT ERROR|Parse Error" "$o/$f" | sort | uniq -c | head -8; echo "part $f: $(grep -c ^ok "$o/$f") ok, $(grep "^fails" "$o/$f" || echo DID NOT FINISH)"; done
