#!/bin/bash
# balance.sh N : 4 processes x N matches, merged table
cd "$(dirname "$0")/.."; rm -f /tmp/b*.json
for i in 1 2 3 4; do M=$([ $((i%2)) = 0 ] && echo koth || echo flash); SIM_OUT=/tmp/b$i.json tools/run.sh ${T:-115} --headless --fixed-fps 60 --script res://tests/sim.gd -- $1 $M ${D:-1} > /tmp/sim$i.log & done; wait
grep -hE "ERROR|scripts/" /tmp/sim?.log | sort | uniq -c | head
python3 - <<'P'
import json,glob
W={};S={};sd=[0,0];T={}
for f in glob.glob('/tmp/b?.json'):
    d=json.load(open(f));sd=[a+b for a,b in zip(sd,d['sides'])];T.setdefault(d['mode'],[]).extend(d['times'])
    for h,(a,b) in d['wins'].items():w=W.setdefault(h,[0,0]);w[0]+=a;w[1]+=b
    for h,s in d['stats'].items():
        for k,v in s.items():S.setdefault(h,{}).setdefault(k,0);S[h][k]+=v
print('sides',sd,{m:(len(t),round(sum(t)/max(1,len(t)))) for m,t in T.items()})
for h in "hades poseidon achilles polyphemus hou_yi horus heimdall xiuhtecuhtli hyacinthus hun_batz zeus atalanta medusa camazotz patroclus hephaestus chang_e ne_zha set ra freya loki thor sun_wukong persephone ah_puch pythia siren khepri arachne xochipilli charon quetzalcoatl".split():
    if h in S:s=S[h];k=s['mins'];print(f"{h:11} win {100*W[h][0]/max(1,W[h][1]):3.0f}% of {W[h][1]:3.0f}  dmg {s['dmg']/k:5.0f} heal {s['heal']/k:5.0f} blk {s['blocked']/k:4.0f}  k {s['kills']/k:.2f} d {s['deaths']/k:.2f} a {s['assists']/k:.2f} pt {s['point']/k:4.0f} ult/min {s['ults']/k:.2f}")
t={k:sum(s[k] for s in S.values()) for k in ('mins','deaths','ults','dmg','heal')}
if t['mins']: print('everyone: %.0f s between deaths, %.0f s between ultimates, dmg %.0f heal %.0f a minute'%(60*t['mins']/max(1,t['deaths']),60*t['mins']/max(1,t['ults']),t['dmg']/t['mins'],t['heal']/t['mins']))
P
