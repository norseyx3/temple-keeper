#!/bin/bash
# pack.sh : makes Agon-art-pack.zip again from the game as it is, with the pictures and tables in ART_GUIDE.md
cd "$(dirname "$0")/.."; P=/tmp/Agon-art-pack; O=/mnt/project-files/hero-shooter/art-pack; mkdir -p $P/models $O
xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy --script res://tools/art_pack.gd -- $P 2>&1 | grep -E "ERROR" | head -5
rm -rf $P/models $P/surfaces; mkdir -p $P/models $P/surfaces; cp art/models/*.glb $P/models/; cp art/surfaces/*.png $P/surfaces/
python3 tools/art_sheets.py $P; python3 tools/guide_tables.py
cp ART_GUIDE.md $P/; rm -f /tmp/Agon-art-pack.zip; (cd /tmp && zip -qr Agon-art-pack.zip Agon-art-pack); cp /tmp/Agon-art-pack.zip $O/; ls -la $O
