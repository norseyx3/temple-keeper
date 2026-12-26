#!/bin/bash
# net_test.sh [seconds] [delay ms each way] [percent lost] : a host and two guests on this machine, one joining late; bots press the buttons
cd "$(dirname "$0")/.."; export HUBRIS_TEST=net HUBRIS_SECS=${1:-30}; export HOME=$(mktemp -d); G="$(command -v godot || echo /root/.local/bin/godot)"
[ -n "$2" ] && { python3 tools/bad_line.py $2 ${3:-0} $((HUBRIS_SECS + 5)) & export HUBRIS_AT=127.0.0.1:24600; }
for w in ${WHO:-host:1 guest:thoth guest:wukong:9}; do mkdir -p $HOME/$w; HOME=$HOME/$w HUBRIS_NET=$w timeout $((HUBRIS_SECS + 20)) $G --headless 2>&1 | head -c 200000 | awk '!s[$0]++' | grep -v "^Godot\|^$" | head -30 | cut -c1-240 | sed "s/^/[$w] /" & done; wait
