#!/bin/bash
# epic_setup.sh PLUGIN.zip : puts the plugin for Epic Online Services (EOSG, from its GitHub releases page) in place. Neither it nor epic.cfg goes into git.
set -e
Z=$(realpath "$1"); cd "$(dirname "$0")/.."; T=$(mktemp -d); unzip -q "$Z" -d "$T"
P=$(find "$T" -type d -path "*addons/epic-online-services-godot" | head -1); [ -n "$P" ] || { echo "There is no addons/epic-online-services-godot in that zip"; exit 1; }
mkdir -p addons; rm -rf addons/epic-online-services-godot; cp -r "$P" addons/; rm -rf "$T"
B=addons/epic-online-services-godot/bin; rm -rf $B/android $B/ios $B/macos; find $B -name "*.pdb" -delete; find $B -iname "*arm64*" -delete   # Hubris runs on Windows and Linux only; the rest is 400 MB
du -sh $B; ls addons/epic-online-services-godot/bin
[ -f epic.cfg ] || { printf '[epic]\nproduct_id=""\nsandbox_id=""\ndeployment_id=""\nclient_id=""\nclient_secret=""\n' > epic.cfg; echo "Now fill in epic.cfg"; }
godot --headless --import 2>&1 | grep -iE "eosg|epic" | head -5 || true
