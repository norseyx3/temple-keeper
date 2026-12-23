#!/bin/sh
# tools/fights.sh [RUNS]   a computer player fights every boss; prints petals lost, time, and what did it
cd "$(dirname "$0")/.."
printf '%s\n' monychus inspector scholiast macuil zephyrus lethe namtar | xargs -P 3 -I{} timeout 100 godot --headless --fixed-fps 60 --script res://tests/fight.gd -- {} "${1:-3}" 2>&1 | grep -E "petals|ERROR|at:" | grep -v _free_rids | head -40
