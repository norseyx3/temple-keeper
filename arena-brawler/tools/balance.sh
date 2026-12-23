#!/bin/bash
# balance.sh [matches per process] [size] [skill] [seed] : four batches of bot matches at once, added up
cd "$(dirname "$0")/.."; T=$(mktemp -d)
for i in 1 2 3 4; do timeout 500 godot --headless --script res://tests/sim.gd -- ${1:-10} ${2:-3} ${3:-2} $((i + ${4:-0})) > $T/$i 2>&1 & done; wait
grep -h -E "matches|ERROR" $T/* | sort | uniq -c | head; python3 - $T <<'P'
import sys,glob,re
t={};u={}
for f in glob.glob(sys.argv[1]+"/*"):
    for l in open(f):
        m=re.match(r"(\w+)\s+n\s+(\d+)\s+won\s+(\d+)%\s+dmg\s+(\d+)\s+heal\s+(\d+)\s+kills\s+([\d.]+)\s+falls\s+([\d.]+)",l)
        if m:
            n=int(m[2]);x=t.setdefault(m[1],[0]*6);x[0]+=n
            for i,v in enumerate(m.groups()[2:]):x[i+1]+=float(v)*n
        m=re.match(r"(\w+)  (m1:.*)",l)
        if m:u.setdefault(m[1],[]).append([float(p.split(":")[1]) for p in m[2].split()])
for h,x in t.items():
    n=max(1,x[0]);print(f"{h:11} n {n:3}  won {x[1]/n:3.0f}%  dmg {x[2]/n:5.0f}  heal {x[3]/n:5.0f}  kills {x[4]/n:4.1f}  falls {x[5]/n:4.1f}",*(("| uses "+" ".join(f"{s}:{sum(c)/len(c):.0f}" for s,c in zip("m1 m2 space q e r ex1 ex2 f".split(),zip(*u[h])))),) if h in u else ())
P
rm -r $T
