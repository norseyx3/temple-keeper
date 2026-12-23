#!/bin/sh
# tools/ship.sh "Title" [hourly]   commit, push, build. Run tools/note.py first.
set -e
cd "$(dirname "$0")/.."
V=$(sed -n 's/^const VERSION := "\(.*\)"/\1/p' scripts/game.gd)
git add . && git commit -qm "Bloom Below v$V: $1

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01YGQGGJq7hqMQqfEi9Hcnk6"
git push -q -u origin claude/project-thread-g27x7k 2>&1 | grep -iE "error|reject" || true
tools/release.sh $2 | grep -E "released|hourly|ERROR"
