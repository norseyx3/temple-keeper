#!/bin/bash
# Every check, in five parts at once. Prints only what failed.
cd "$(dirname "$0")/.."; o=$(mktemp -d)
run() { env $1 timeout 115 godot --headless --fixed-fps 60 --script res://tests/checks.gd 2>&1 | head -c 2000000 > "$o/$2"; }
run PART=1/2 a & run PART=2/2 b & run ONLY_PAIRS=1 c & run ONLY_SIEGE=1 d & wait
run ONLY_TECH=1 e
for f in a b c d e; do grep -E "^FAIL|SCRIPT ERROR|Parse Error" "$o/$f" | sort | uniq -c | head -8; echo "part $f: $(grep -c ^ok "$o/$f") ok, $(grep "^fails" "$o/$f" || echo DID NOT FINISH)"; done
