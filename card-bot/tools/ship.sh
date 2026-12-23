#!/bin/sh
# Release, commit and push. Usage: tools/ship.sh OUTPUT_FOLDER "What changed"
set -e
cd "$(dirname "$0")/.."
tools/release.sh "$1"
git add -A .
git commit -qm "$2" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01YGQGGJGaNVSByLjUmpdR5z"
git push -q
git status -sb | head -3
