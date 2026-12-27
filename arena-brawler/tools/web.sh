#!/bin/bash
# web.sh : the browser version in build/web, cut into pieces no bigger than 24 MB, and build/Hubris-web.zip for itch.io. It needs a web server: opening the file by itself does not work.
set -e; cd "$(dirname "$0")/.."; T=$(mktemp -d); mkdir -p build/web build/webraw
godot --headless --export-release Web build/webraw/index.html > /tmp/hub_web.log 2>&1; grep -E "^ERROR|SCRIPT ERROR" /tmp/hub_web.log | sort | uniq -c | head -5 || true
python3 - "$T" <<'P'
import gzip,sys,os,json,shutil,zipfile
t=sys.argv[1]; raw='build/webraw/'; out='build/web/'; parts={}; whole=0
for f in ['index.wasm','index.pck']:
    b=gzip.compress(open(raw+f,'rb').read(),7,mtime=0); parts[f]=[]
    for i in range(0,len(b),24<<20):
        n=f"{f.replace('.','_')}_{i//(24<<20)}.bin"; open(f'{t}/{n}','wb').write(b[i:i+(24<<20)]); parts[f].append([n,len(b[i:i+(24<<20)])]); whole+=parts[f][-1][1]
s=open(raw+'index.html').read().replace('$PIECES',json.dumps(parts)).replace('$PARTS',str(sum(map(len,parts.values())))).replace('$SIZE',str(round(whole/1e6)))
open(t+'/index.html','w').write(s)
for a in ['index.js','index.audio.worklet.js','index.audio.position.worklet.js']: shutil.copy(raw+a,t)
shutil.copy('fonts/CinzelDecorative-Bold.ttf',t+'/title.ttf'); shutil.copy('tools/web/cover.jpg',t)
for f in os.listdir(out):
    if os.path.isfile(out+f): os.remove(out+f)
z=zipfile.ZipFile('build/Hubris-web.zip','w',zipfile.ZIP_DEFLATED,compresslevel=1)
for f in sorted(os.listdir(t)): shutil.copy(t+'/'+f,out+f); z.write(out+f,f)
z.close(); print(sorted((os.path.getsize(out+f),f) for f in os.listdir(out)))
P
