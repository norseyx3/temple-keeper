#!/bin/sh
# Test, then save this hour's copy and refresh the ready-to-run download.
# Usage: tools/release.sh OUTPUT_FOLDER
set -e
cd "$(dirname "$0")/.."
out=${1%/}
version=$(sed -n 's/^__version__ = "\(.*\)"/\1/p' votive/__init__.py)
python3 -m pytest -q --tb=short -n 4
mkdir -p "$out/hourly" dist
python3 tools/package.py source dist/source.zip
python3 tools/package.py windows dist/windows.zip 2>/dev/null
cp dist/source.zip "$out/hourly/votive-$(date -u +%Y-%m-%d_%H00)-v$version.zip"
cp dist/windows.zip "$out/Votive-windows.zip"
cp CHANGELOG.md SETUP.txt "$out/"
