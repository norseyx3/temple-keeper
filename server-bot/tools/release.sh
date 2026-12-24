#!/bin/sh
# Test, then refresh the ready-to-run download. Usage: tools/release.sh OUTPUT_FOLDER
set -e
cd "$(dirname "$0")/.."
out=${1%/}
version=$(sed -n 's/^__version__ = "\(.*\)"/\1/p' doorkeeper/__init__.py)
python3 -m pytest -q --tb=short -n 4
mkdir -p "$out/versions" dist
python3 tools/package.py source dist/source.zip
python3 tools/package.py windows dist/windows.zip
cp dist/source.zip "$out/versions/doorkeeper-v$version.zip"
cp dist/windows.zip "$out/Doorkeeper-windows.zip"
cp CHANGELOG.md SETUP.txt "$out/"
