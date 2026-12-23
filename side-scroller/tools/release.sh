#!/bin/sh
# tools/release.sh        build the current version and put it in the project files
# tools/release.sh hourly also keep a dated copy of builds' source and changelog
set -e
cd "$(dirname "$0")/.."
OUT=/mnt/project-files/side-scroller
V=$(sed -n 's/^const VERSION := "\(.*\)"/\1/p' scripts/game.gd)
sed -i "s/^config\/version=.*/config\/version=\"$V\"/" project.godot
mkdir -p build/windows build/linux "$OUT/play" "$OUT/hourly"
godot --headless --export-release Windows build/windows/BloomBelow.exe > /tmp/ex1.txt 2>&1
godot --headless --export-release Linux build/linux/BloomBelow.x86_64 > /tmp/ex2.txt 2>&1
! grep -hE "SCRIPT ERROR|ERROR: Cannot" /tmp/ex1.txt /tmp/ex2.txt
(cd build/windows && rm -rf art ../w.zip && mkdir -p art && cp ../../docs/ART_GUIDE.md art/ && zip -qr ../w.zip BloomBelow.exe art)
(cd build/linux && rm -rf art ../l.zip && mkdir -p art && cp ../../docs/ART_GUIDE.md art/ && zip -qr ../l.zip BloomBelow.x86_64 art)
cp build/w.zip "$OUT/play/BloomBelow-windows.zip"
cp build/l.zip "$OUT/play/BloomBelow-linux.zip"
cp CHANGELOG.md README.md docs/ART_GUIDE.md "$OUT/"
if [ "$1" = hourly ]; then
  N="$OUT/hourly/bloom-below-$(date -u +%Y-%m-%d_%H%M)-v$V.zip"
  rm -f /tmp/src.zip; zip -qr /tmp/src.zip . -x '.godot/*' 'build/*' 'shots/*'
  cp /tmp/src.zip "$N"; echo "$N"
fi
echo "released v$V"; ls -la "$OUT/play"
