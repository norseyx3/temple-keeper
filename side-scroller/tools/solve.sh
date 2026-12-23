#!/bin/sh
# Checks that every room can be crossed. Run from side-scroller/.
set -e
B=${TMPDIR:-/tmp}/bloom_solve
mkdir -p "$B"
[ "$B/solve" -nt tools/solve.cpp ] || rm -rf "$B/cache"
[ "$B/solve" -nt tools/solve.cpp ] || g++ -O2 -std=c++17 -pthread tools/solve.cpp -o "$B/solve"
python3 - > "$B/rooms.txt" <<'P'
import json, glob
for f in sorted(glob.glob("rooms/*.json")):
    r = json.load(open(f))
    print("room", r["id"], r["x"], r["y"], r["w"], r["h"])
    print("\n".join(r["rows"]))
    for i, t in enumerate(r["things"], 1):
        print("thing", i, t["k"], t["v"] or "-", t["x"], t["y"], t.get("if", "-"))
P
if [ "$1" = drift ]; then
  godot --headless --script res://tests/drift.gd -- "$B/drift.txt" > /dev/null 2>&1
  "$B/solve" replay "$B/drift.txt" < "$B/rooms.txt"
else
  mkdir -p "$B/cache"; "$B/solve" "$B/cache" < "$B/rooms.txt"
fi
