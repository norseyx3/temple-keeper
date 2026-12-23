#!/bin/bash
# guide_pics.sh PACK: the overview pictures in the art guide, from the unpacked art pack
cd "$(dirname "$0")/.."; P=$1; IC=(); PO=()
for h in $(sed -n '/^const ORDER/,/\]/p' scripts/heroes.gd | grep -o '"[a-z_]*"' | tr -d '"'); do
	for s in m1 m2 space q e r ex1 ex2 f; do IC+=($P/icons/${h}_$s.png); done; PO+=(-label $h $P/portraits/$h.png)
done
montage "${IC[@]}" -tile 18x -filter point -geometry 42x42+4+4 -background '#1b1f2e' docs/art_icons.png
montage -background '#1b1f2e' -fill '#e8e4d8' "${PO[@]}" -tile 8x -filter point -geometry 80x80+5+5 docs/art_portraits.png
