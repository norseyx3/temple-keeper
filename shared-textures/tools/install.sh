#!/bin/bash
# install.sh GAME_FOLDER PAINTED_FOLDER [names] : puts the painted surfaces, shaders and script into a Godot project, with mipmaps and compression set
set -e; here="$(cd "$(dirname "$0")/.." && pwd)"; game="$(realpath "$1")"; from="$(realpath "$2")"; shift 2
mkdir -p "$game/art/surfaces"; cp "$here"/godot/*.gdshader "$game/art/surfaces/"; cp "$here"/godot/*.gd "$game/scripts/"
[ $# = 0 ] && set -- $(cd "$from"; ls *_orm.png | sed 's/_orm.png//')
for n in "$@"; do for k in "" _n _orm; do cp "$from/$n$k.png" "$game/art/surfaces/"
nm=2; [ "$k" = _n ] && nm=1
cat > "$game/art/surfaces/$n$k.png.import" <<X
[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://art/surfaces/$n$k.png"

[params]

compress/mode=2
compress/high_quality=false
compress/normal_map=$nm
mipmaps/generate=true
detect_3d/compress_to=0
X
done; done
(cd "$game" && godot --headless --import >/dev/null 2>&1; cd "$game" && godot --headless --import 2>&1 | grep -iE "error" | head -5) || true
