#!/bin/bash
# release.sh VERSION "Title" < changelog bullet lines (skip body with /dev/null for v0.1.0)
set -e
V=$1; T=$2; cd /home/user/temple-keeper/hero-shooter; O=/mnt/project-files/hero-shooter; mkdir -p $O/{play,versions,hourly}
BODY=$(cat)
if [ -n "$BODY" ]; then python3 - "$V" "$T" "$BODY" <<'P'
import sys,datetime
v,t,b=sys.argv[1:];s=open('CHANGELOG.md').read();h="# Agon changelog\n"
open('CHANGELOG.md','w').write(s.replace(h,h+f"\n## v{v} ({datetime.datetime.utcnow():%Y-%m-%d %H:%M} UTC): {t}\n{b}\n",1))
P
fi
sed -i "s/^const VERSION := .*/const VERSION := \"$V\"/" scripts/main.gd; sed -i "s/^config\/version=.*/config\/version=\"$V\"/" project.godot
godot --headless --import >/dev/null 2>&1 || true
[ "$(python3 tools/press.py)" = 0 ] || godot --headless --import >/dev/null 2>&1 || true
godot --headless --script res://tools/hulls.gd >/dev/null 2>&1 || true
[ -z "$(find art/models -name "*.glb" -newer art/portraits/zeus.png | head -1)" ] || { xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy --script res://tools/portraits.gd >/dev/null 2>&1; godot --headless --import >/dev/null 2>&1; } || true
rm -rf build; mkdir -p build/windows build/linux
godot --headless --export-release Windows build/windows/Agon.exe > /tmp/exp.log 2>&1; godot --headless --export-release Linux build/linux/Agon.x86_64 >> /tmp/exp.log 2>&1
grep -E "^ERROR|SCRIPT ERROR" /tmp/exp.log | sort | uniq -c | head -5 || true
for D in windows linux; do   # the art folder beside the game: empty, ready for drawings (see ART_GUIDE.md)
	cp README.md build/$D/README.txt
	for a in tiles models icons portraits ui sounds music; do mkdir -p build/$D/art/$a; echo "Put your $a here. Names and sizes: ART_GUIDE.md in the project files." > build/$D/art/$a/README.txt; done
done
(cd build/windows && zip -qr ../Agon-windows.zip *); (cd build/linux && zip -qr ../Agon-linux.zip *)
timeout 20 ./build/linux/Agon.x86_64 --headless --quit-after 20 2>&1 | grep -E "ERROR" | head -5 || true
cd ..; git add hero-shooter; git commit -qm "Agon v$V: $T

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01YGQGGJVfvQHtFZwmEuwo3W"; git push -q -u origin claude/project-thread-94ci03 2>&1 | grep -v "^remote" || true
git archive --format=zip -o /tmp/agon-src.zip HEAD:hero-shooter
# every version is in git; only the hourly copies are kept as zips too
cp hero-shooter/build/Agon-*.zip $O/play/; cp hero-shooter/{CHANGELOG,README,AI_DISCLOSURE,ART_GUIDE}.md $O/; mkdir -p $O/docs; cp hero-shooter/docs/art_*.png $O/docs/
H=$(date -u +%Y-%m-%d_%H00); ls $O/hourly | grep -q "$H" || cp /tmp/agon-src.zip $O/hourly/agon-${H}-v$V.zip
# the shared folder holds 10 GB: only the newest eight hourly copies stay (Hya, 2026-12-24: old build zips may be deleted without asking). All of them are in git
ls $O/hourly/ | grep '^agon-.*\.zip$' | head -n -8 | while read -r D; do rm "$O/hourly/$D"; echo "removed the old copy $D"; done
sleep 8; ls -la $O/play $O/hourly $O/versions | tail -20
