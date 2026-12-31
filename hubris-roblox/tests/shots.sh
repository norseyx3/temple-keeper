#!/bin/bash
# tests/shots.sh FOLDER GODOT_PROJECT: pictures of the dumps in FOLDER (made by: lune run tests/play.luau hades 40 FOLDER), world and screens on top of each other.
D=$1; HERE=$(cd "$(dirname "$0")" && pwd); cp "$HERE/gui.js" "$D/"
shopt -s nullglob; A=(); for f in "$D"/${3:-*}.json; do A+=("$f" "${f%.json}.png"); done
[ ${#A[@]} = 0 ] && { echo "no dumps match"; exit 1; }
(cd "$2" && xvfb-run -a godot --rendering-driver opengl3 --script "$HERE/look.gd" -- "${A[@]}" 2>&1 | grep -E "SCRIPT ERROR|Parse" | head)
python3 - "$D" <<'P'
import sys,glob,re
from PIL import Image
for f in glob.glob(sys.argv[1]+'/img*.rgba'):
    i,w,h=map(int,re.search(r'img(\d+)_(\d+)x(\d+)',f).groups()); Image.frombytes('RGBA',(w,h),open(f,'rb').read()).save(f'{sys.argv[1]}/img{i}.png')
P
cat > /tmp/shots$$.js <<J
const {chromium}=require('playwright'),fs=require('fs');(async()=>{const b=await chromium.launch(),p=await b.newPage({viewport:{width:1600,height:900}});
for(const f of fs.readdirSync('$D').filter(f=>f.endsWith('.html')&&fs.existsSync('$D/'+f.replace('.html','.png')))){await p.goto('file://$D/'+f);await p.evaluate(n=>{document.body.style.background='url('+n+')'},f.replace('.html','.png'));await p.waitForTimeout(100);await p.screenshot({path:'$D/'+f.replace('.html','.jpg'),type:'jpeg',quality:80});const o=await p.evaluate(()=>window.OVER||[]);if(o.length)console.log(f,'words too large:',[...new Set(o)].slice(0,12).join(' | '))}
await b.close()})()
J
node /tmp/shots$$.js
