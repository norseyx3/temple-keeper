#!/bin/sh
# All checks at once: routes, movement copy, and scenes in the real game.
cd "$(dirname "$0")/.."
B=${TMPDIR:-/tmp}/bloom_test; mkdir -p "$B"
godot --headless --import > "$B/import.txt" 2>&1
grep -E "SCRIPT ERROR|Parse Error" "$B/import.txt"
./tools/solve.sh > "$B/solve.txt" 2>&1; S=$?
./tools/solve.sh drift > "$B/drift.txt" 2>&1 & P1=$!
timeout 40 godot --headless --fixed-fps 60 --script res://tests/checks.gd > "$B/checks.txt" 2>&1 & P2=$!
wait $P1; D=$?; wait $P2; C=$?
tail -4 "$B/solve.txt"; cat "$B/drift.txt"
grep -vE "^Godot|^$|leaked|at: (_free_rids|cleanup)" "$B/checks.txt" | awk '!seen[$0]++' | head -40
grep -q "ERROR" "$B/checks.txt" && C=2
[ $S = 0 ] && [ $D = 0 ] && [ $C = 0 ] && echo ALL PASSED || { echo "FAILED (routes $S, copy $D, scenes $C)"; exit 1; }
