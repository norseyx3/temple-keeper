#!/bin/bash
# cards.sh : takes the pictures of the arenas again, art/ui/arena_<name>.png. Run it after changing how an arena looks
cd "$(dirname "$0")/.."; mkdir -p art/ui; D=$(mktemp -d); for m in "olympus;card:xibalba" "asphodel;card:kunlun" "duat;card:yggdrasil"; do tools/shot.sh "card:$m" "$D/${m%%;*}" | grep ERROR & sleep 1; done; wait
python3 - "$D" <<'P'
import glob, sys
from PIL import Image
for f in glob.glob(sys.argv[1] + "/*/*_card_*.png"): Image.open(f).convert("RGB").resize((640, 360), Image.LANCZOS).quantize(256, dither=Image.FLOYDSTEINBERG).save("art/ui/arena_" + f.rsplit("_card_")[1])
P
