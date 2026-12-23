#!/bin/bash
# net_test.sh [mode] [seconds] : a host and two guests on this machine, each played by a bot
cd "$(dirname "$0")/.."; export AGON_SECS=${2:-25}
for w in host:2:${1:-koth}:$3 guest:${4:-medusa}:0 guest:hyacinthus:1; do AGON_NET=$w timeout $((AGON_SECS + 25)) godot --headless 2>&1 | head -c 200000 | awk '!s[$0]++' | head -40 | cut -c1-260 | sed "s/^/[${w:0:9}] /" & done; wait
