#!/bin/bash
# Keeps a copy of the source as it stands, one zip per hour.
cd "$(dirname "$0")/../.."
OUT=/mnt/project-files/dating-sim/hourly; mkdir -p $OUT
V=$(grep config/version dating-sim/project.godot | cut -d'"' -f2)
F=votive-hearts-$(date -u +%Y-%m-%d_%H00)-v$V.zip
rm -f /tmp/$F; zip -q -r /tmp/$F dating-sim -x '*/.godot/*' '*/build/*'; cp /tmp/$F $OUT/; ls -la $OUT | tail -3
