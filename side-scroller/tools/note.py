#!/usr/bin/env python3
"""tools/note.py 0.2.0 "Title" < bullet points     sets the version, adds a changelog entry"""
import re, sys, datetime
v, title = sys.argv[1:3]
p = "scripts/game.gd"; s = open(p).read()
open(p, "w").write(re.sub(r'const VERSION := ".*"', f'const VERSION := "{v}"', s))
p = "CHANGELOG.md"; s = open(p).read()
entry = f"## v{v}: {title} ({datetime.datetime.now(datetime.UTC):%Y-%m-%d})\n{sys.stdin.read().strip()}\n\n"
i = s.index("## v"); open(p, "w").write(s[:i] + entry + s[i:])
