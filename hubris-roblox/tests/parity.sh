#!/bin/bash
# Casts every ability of every champion in both games and compares what happened: tests/parity.sh PATH/TO/arena-brawler
# About ten seconds. Differences in abilities that scatter shots at random are expected.
[ -d "$1" ] || { echo "tell me where the Godot game is"; exit 1; }
cd "$(dirname "$0")/.."; G=$1; T=$(mktemp -d); cp tests/trace.gd "$G/tests/trace_rbx.gd"
i=0; for w in hades,achilles,poseidon,arthur wukong,thor,loki,bastet zeus,medusa,ra,merlin persephone,quetzalcoatl,hecate,arachne; do i=$((i+1))
(cd "$G"; godot --headless --script res://tests/trace_rbx.gd -- $T/a$i $w 2>&1 | grep -E "ERROR") & done; wait
i=0; for w in hades,achilles,poseidon,arthur wukong,thor,loki,bastet zeus,medusa,ra,merlin persephone,quetzalcoatl,hecate,arachne; do i=$((i+1)); [ -z "$NOLUA" ] && lune run tests/trace.luau $T/b$i $w & done; wait
for i in 1 2 3 4; do cat $T/a$i; echo; done > /tmp/a.txt; for i in 1 2 3 4; do cat $T/b$i; echo; done > /tmp/b.txt
rm -r $T "$G/tests/trace_rbx.gd"; python3 tests/compare.py /tmp/a.txt /tmp/b.txt
