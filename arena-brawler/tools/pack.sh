#!/bin/bash
# pack.sh : the art pack for whoever wants to draw over the game's pieces, and the overview pictures in the guide
cd "$(dirname "$0")/.."; W=$(mktemp -d); P=$W/Hubris-art-pack; mkdir -p $P/{models,surfaces,music,ui} docs
xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy --script res://tools/art_pack.gd -- $P 2>&1 | grep -E "^icons|ERROR"
cp art/models/*.glb tools/models/bbmodel/*.bbmodel $P/models/; cp art/music/*.ogg $P/music/; cp art/surfaces/*.png $P/surfaces/; cp ART_GUIDE.md $P/
[ -d tools/ui ] && cp tools/ui/*.png $P/ui/
tools/guide_pics.sh $P; O=/mnt/project-files/arena-brawler/art-pack; mkdir -p $O; (cd $W && zip -qr pack.zip Hubris-art-pack) && cp $W/pack.zip $O/Hubris-art-pack.zip; for d in $P/*/; do echo "$(ls $d | wc -l) $(basename $d)"; done; rm -r "$W"
