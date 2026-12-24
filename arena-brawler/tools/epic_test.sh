#!/bin/bash
# epic_test.sh fails : what players are told when Epic's service lets them down
# epic_test.sh [seconds] [delay ms each way] [percent lost] : net_test.sh, but everybody meets by room code through a stand-in for Epic's plugin
# Neither talks to Epic: that takes the plugin, the ids in epic.cfg and two computers.
cd "$(dirname "$0")/.."; T=$(mktemp -d)
if [ "$1" = fails ]; then HOME=$T timeout 60 "$(command -v godot || echo /root/.local/bin/godot)" --headless --script res://tests/epic.gd 2>&1 | grep -v "^Godot\|^$"; exit; fi
export HUBRIS_ROOM=$T/room HUBRIS_EPIC=$T
[ -n "$2" ] && { python3 tools/bad_line.py $2 ${3:-0} $((${1:-30} + 15)) 24655 & export HUBRIS_AT=127.0.0.1:24600; }
tools/net_test.sh ${1:-30}
