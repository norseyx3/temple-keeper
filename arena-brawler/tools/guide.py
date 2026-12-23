"""Rewrites the champion, thrown-thing, icon and sound tables in ART_GUIDE.md from the game's own data."""
import json,subprocess,re,os
os.chdir(os.path.dirname(os.path.abspath(__file__))+"/..")
o=subprocess.run(["xvfb-run","-a","godot","--rendering-driver","opengl3","--audio-driver","Dummy","--script","res://tools/guide_tables.gd"],capture_output=True,text=True,timeout=110).stdout
D=json.loads(next(l for l in o.splitlines() if l.startswith("JSON"))[4:]);s=open("ART_GUIDE.md").read()
LOOK=json.load(open("tools/guide_looks.json"))   # colour in menus, what they hold
def put(head,rows):   # replace the rows under a table's header line
    global s
    i=s.index(head);i=s.index("\n",s.index("\n",i)+1)+1;j=i
    while s[j:j+1]=="|":j=s.index("\n",j)+1
    s=s[:i]+"".join(r+"\n" for r in rows)+s[j:]
f=lambda x:f"{x:.1f}"
put("| File | Champion |",[f"| `{h['id']}.glb` | {h['name']}, {h['role'].lower()} | {f(h['top'])} | {f(h['eye'])} | {LOOK[h['id']][0]} | {LOOK[h['id']][1]} |" for h in D["heroes"]])
def by(l):
    g={}
    for x in l:
        a,b=x.split("|");g.setdefault(a,[])
        if b not in g[a]:g[a].append(b)
    return "; ".join(f"{a}, {' and '.join(b)}" for a,b in g.items())
miss=[k for k in D["sizes"] if k not in D["shots"]]
put("| File | Thrown by |",[f"| `shot_{k}.glb` | {by(v)} | {' x '.join(str(n) for n in D['sizes'][k])} |" for k,v in sorted(D["shots"].items(),key=lambda kv:list(D["sizes"]).index(kv[0]))])
put("| Champion | `m1` |",["| "+f"{h['name']} (`{h['id']}_`) | "+" | ".join(h["names"][k] for k in("m1","m2","space","q","e","r","ex1","ex2","f"))+" |" for h in D["heroes"]])
i=s.index("- **Raijin:** `");j=s.index("\n\n",i)
s=s[:i]+"\n".join(f"- **{h['name']}:** "+", ".join(f"`{x}`" for x in h["sounds"]) for h in D["heroes"])+s[j:]
open("ART_GUIDE.md","w").write(s);print(len(D["heroes"]),"champions,",len(D["shots"]),"shots; made but never thrown:",miss)
