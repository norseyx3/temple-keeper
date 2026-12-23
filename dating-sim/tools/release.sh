#!/bin/bash
# Usage: tools/release.sh 0.1.1 "Title"  < notes.md
# Bumps the version, adds the notes to CHANGELOG.md, tests, exports, and copies everything out.
set -e
cd "$(dirname "$0")/.."
V=$1; TITLE=$2; OUT=${OUT:-/mnt/project-files/dating-sim}
sed -i "s|^config/version=.*|config/version=\"$V\"|" project.godot
{ head -4 CHANGELOG.md; echo; echo "## $V: $TITLE ($(date -u +'%Y-%m-%d %H:%MZ'))"; echo; cat; tail -n +5 CHANGELOG.md; } > /tmp/cl.md && cp /tmp/cl.md CHANGELOG.md
godot --headless --import >/dev/null 2>&1 || true
godot --headless --script res://tests/check.gd 2>&1 | grep -E "FAIL|people" ; test ${PIPESTATUS[0]} -eq 0
rm -rf build; mkdir -p build/windows build/linux build/web
godot --headless --export-release Windows >/tmp/ew.log 2>&1 & godot --headless --export-release Web >/tmp/eweb.log 2>&1 & godot --headless --export-release Linux >/tmp/el.log 2>&1; wait
build/linux/VotiveHearts.x86_64 --headless -- --selfcheck | grep selfcheck
ls build/web/index.wasm build/web/index.pck >/dev/null
mkdir -p "$OUT/play"
(cd build/windows && zip -q -r ../VotiveHearts-windows.zip .) & (cd build/linux && zip -q -r ../VotiveHearts-linux.zip .); wait
cp build/VotiveHearts-*.zip "$OUT/play/"; cp CHANGELOG.md "$OUT/CHANGELOG.md"
cd ..; git add dating-sim; git commit -q -m "Votive Hearts $V: $TITLE

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01YGQGGM7ayBnd9weft7dANw"
git push -q -u origin claude/project-thread-btdooi
echo "released $V"
