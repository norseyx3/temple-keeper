#!/bin/bash
# release.sh VERSION "Title" < changelog bullet lines (skip them with /dev/null for v0.1.0). Run tools/hands_test.sh first.
set -e
V=$1; T=$2; cd "$(dirname "$0")/.."; O=/mnt/project-files/arena-brawler; mkdir -p $O/{play,versions,hourly,docs}
BODY=$(cat)
if [ -n "$BODY" ]; then python3 - "$V" "$T" "$BODY" <<'P'
import sys,datetime
v,t,b=sys.argv[1:];s=open('CHANGELOG.md').read();h="# Hubris changelog\n"
open('CHANGELOG.md','w').write(s.replace(h,h+f"\n## v{v} ({datetime.datetime.now(datetime.timezone.utc):%Y-%m-%d %H:%M} UTC): {t}\n{b}\n",1))
P
fi
sed -i "s/^const VERSION := .*/const VERSION := \"$V\"/" scripts/main.gd; sed -i "s/^config\/version=.*/config\/version=\"$V\"/" project.godot
godot --headless --import >/dev/null 2>&1 || true
A=addons/epic-online-services-godot; K=""   # without its five ids Epic's plugin is of no use, so it stays out of the zips
if [ -d $A ] && [ "$(grep -cE '="[^"]+"' epic.cfg 2>/dev/null)" != 5 ]; then K=$(mktemp -d); mv $A $K/; trap 'mv $K/epic-online-services-godot addons/' EXIT; godot --headless --import >/dev/null 2>&1 || true; fi
rm -rf build; mkdir -p build/windows build/linux
godot --headless --export-release Windows build/windows/Hubris.exe > /tmp/hub_exp.log 2>&1; godot --headless --export-release Linux build/linux/Hubris.x86_64 >> /tmp/hub_exp.log 2>&1
grep -E "^ERROR|SCRIPT ERROR" /tmp/hub_exp.log | sort | uniq -c | head -5 || true
for D in windows linux; do   # the art folder beside the game: empty, ready for drawings (see ART_GUIDE.md)
	cp README.md build/$D/README.txt; cp ART_GUIDE.md build/$D/
	for a in surfaces models icons portraits ui sounds music; do mkdir -p build/$D/art/$a; echo "Put your $a here. Names and sizes: ART_GUIDE.md" > build/$D/art/$a/README.txt; done
done
tools/web.sh > /tmp/hub_web2.log; (cd build/windows && zip -qr ../Hubris-windows.zip *); (cd build/linux && zip -qr ../Hubris-linux.zip *)
timeout 30 ./build/linux/Hubris.x86_64 --headless --quit-after 200 2>&1 | grep -E "ERROR" | head -5 || true
[ -z "$K" ] || { mv $K/epic-online-services-godot addons/; trap - EXIT; }
cd ..; git add arena-brawler; git commit -qm "Hubris v$V: $T

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01YGQGGM6isu6pqwSDpvq8zS"; git push -q -u origin claude/project-thread-fc2eds 2>&1 | grep -v "^remote" || true
git archive --format=zip -o /tmp/hubris-src.zip HEAD:arena-brawler
# every version is in git; only the hourly copies are kept as files, to spare the project's storage
cp arena-brawler/build/Hubris-*.zip $O/play/; cp arena-brawler/{CHANGELOG,README,AI_DISCLOSURE,ART_GUIDE}.md $O/; cp arena-brawler/docs/art_*.png $O/docs/
H=$(date -u +%Y-%m-%d_%H00); ls $O/hourly | grep -q "$H" || cp /tmp/hubris-src.zip $O/hourly/hubris-${H}-v$V.zip
ls $O/hourly/hubris-*.zip | sort | head -n -12 | xargs -r rm -f   # the newest twelve stay
git fetch -q origin claude/project-thread-fc2eds; [ "$(git rev-parse HEAD)" = "$(git rev-parse FETCH_HEAD)" ] && echo "pushed"
sleep 8; ls -la $O/play; ls $O/hourly | tail -2
