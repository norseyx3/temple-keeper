#!/bin/bash
# relay_test.sh fails : what players are told when it goes wrong
# relay_test.sh [seconds] [delay ms each way] [percent lost] : net_test.sh, but everybody meets through the relay with a room code
cd "$(dirname "$0")/.."; T=$(mktemp -d); python3 relay/server.py --port 24650 --bind 127.0.0.1 > $T/relay.txt & R=$!
if [ "$1" = fails ]; then sleep 0.5; timeout 60 godot --headless --script res://tests/relay.gd 2>&1 | tail -n +3; kill $R 2>/dev/null; exit; fi
export HUBRIS_ROOM=$T/room HUBRIS_RELAY=127.0.0.1:24650
[ -n "$2" ] && { python3 tools/bad_line.py $2 ${3:-0} $((${1:-30} + 15)) 24650 & export HUBRIS_RELAY=127.0.0.1:24600; }
tools/net_test.sh ${1:-30}; kill $R
