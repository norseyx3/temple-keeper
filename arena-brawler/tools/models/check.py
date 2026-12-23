import json,math
for n in "hoplite oracle archer supplicant cyclops centaur zeus".split():
    b=json.load(open(f"/tmp/u/{n}.bbmodel"));W=b["textures"][0]["width"];over=0;own={};bad=0;worst={}
    ids=[]
    def w(l):
        for c in l:
            if isinstance(c,dict):w(c["children"])
            else:ids.append(c)
    w(b["outliner"]);assert sorted(ids)==sorted(e["uuid"] for e in b["elements"])
    for e in b["elements"]:
        for k,f in e["faces"].items():
            p=[f["uv"][v] for v in f["vertices"]];p=[(2*x,2*y) for x,y in p]
            if any(not(0<=c<=W) for q in p for c in q):bad+=1
            for t in ([p[0],p[1],p[2]],[p[0],p[2],p[3]]) if len(p)==4 else ([p[0],p[1],p[2]],):
                d=(t[1][0]-t[0][0])*(t[2][1]-t[0][1])-(t[2][0]-t[0][0])*(t[1][1]-t[0][1])
                if abs(d)<1e-6:continue
                for y in range(int(min(q[1] for q in t)),int(max(q[1] for q in t))+1):
                    for x in range(int(min(q[0] for q in t)),int(max(q[0] for q in t))+1):
                        c=(x+.5,y+.5);a=((t[1][0]-c[0])*(t[2][1]-c[1])-(t[2][0]-c[0])*(t[1][1]-c[1]))/d;g=((t[2][0]-c[0])*(t[0][1]-c[1])-(t[0][0]-c[0])*(t[2][1]-c[1]))/d
                        if min(a,g,1-a-g)>.02:own.setdefault((x,y),set()).add((e["name"],k))
    for s in own.values():
        if len(s)>1:
            q={a for a,_ in s};worst[tuple(q)]=worst.get(tuple(q),0)+1
    print(n,"pixels used",len(own),"outside",bad,"shared",worst)
