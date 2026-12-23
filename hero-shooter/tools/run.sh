#!/bin/bash
# run.sh SECS args... : godot with capped, de-duplicated output
T=$1; shift
cd "$(dirname "$0")/.."
timeout $T godot "$@" 2>&1 | head -c 3000000 | awk '!s[$0]++' | grep -v "GDScript::reload (res://.*:0)" | head -${LINES_MAX:-45} | cut -c1-230
