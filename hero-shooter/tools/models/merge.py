"""Joins the pieces of a fighter that move together and share a material, so the game has far fewer to draw. Looks the same.
Run: python3 merge.py model.glb [...]     writes over each file; a joined file is left as it is. smooth.py does this by itself.
Pieces the game asks for by name (hands, bows, shields, what sits on a shoulder) and cloth that gives way stay apart."""
import json,struct,sys
import numpy as np
KIND={5120:"i1",5121:"u1",5122:"<i2",5123:"<u2",5125:"<u4",5126:"<f4"};WIDE={"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4,"MAT4":16}
SHOULDER=("pauldron","cloud","hound");HELD=("knife","shield","disc")
def sort_of(name):
    if any(w in name for w in("hand","fist","bow")):return name   # one of its own
    if name.startswith(SHOULDER):return "shoulder"
    for w in HELD:
        if name.startswith(w):return w
    return ""
def merge(path):
    b=open(path,"rb").read();n=struct.unpack("<I",b[12:16])[0];j=json.loads(b[20:20+n]);body=b[28+n:];A=j["accessors"];V=j["bufferViews"]
    def read(i):
        a=A[i];v=V[a["bufferView"]];t=np.dtype(KIND[a["componentType"]]);w=WIDE[a["type"]];at=v.get("byteOffset",0)+a.get("byteOffset",0);step=v.get("byteStride",0) or t.itemsize*w
        assert "sparse" not in a
        raw=np.lib.stride_tricks.as_strided(np.frombuffer(body,"u1",offset=at,count=step*(a["count"]-1)+t.itemsize*w),(a["count"],t.itemsize*w),(step,1))
        return np.ascontiguousarray(raw).view(t).reshape(a["count"],w)
    joined={};gone=set();N=j["nodes"]
    for node in N:
        groups={}
        for c in node.get("children",[]):
            x=N[c]
            if "mesh" not in x or x.get("children") or any(k in x for k in("skin","rotation","scale","matrix")) or any(x.get("translation",[0])):continue
            p=j["meshes"][x["mesh"]]["primitives"]
            if len(p)>1 or p[0].get("targets") or p[0].get("mode",4)!=4 or "indices" not in p[0]:continue
            sig=tuple((k,A[i]["componentType"],A[i]["type"],A[i].get("normalized",False)) for k,i in sorted(p[0]["attributes"].items()))
            groups.setdefault((p[0].get("material"),sort_of(x["name"]),sig),[]).append(c)
        for g in groups.values():
            if len(g)>1:joined[g[0]]=[j["meshes"][N[c]["mesh"]]["primitives"][0] for c in g];gone|=set(g[1:])
    if not joined:return 0
    out=bytearray();views=[];accs=[]
    def view(raw,extra={}):
        while len(out)%4:out.append(0)
        views.append({"buffer":0,"byteOffset":len(out),"byteLength":len(raw),**extra});out.extend(raw);return len(views)-1
    def put(x,like,box=False,target=None):
        a={"bufferView":view(x.tobytes(),{"target":target} if target else {}),"componentType":like["componentType"],"count":len(x),"type":like["type"]}
        if like.get("normalized"):a["normalized"]=True
        if box or "min" in like:a["min"]=x.min(0).tolist();a["max"]=x.max(0).tolist()
        accs.append(a);return len(accs)-1
    kept={}
    def keep(i,target=None):
        if i not in kept:kept[i]=put(read(i),A[i],target=target)
        return kept[i]
    meshes=[];nodes=[];number={}
    for i,x in enumerate(N):
        if i not in gone:number[i]=len(nodes);nodes.append(x)
    for i,x in enumerate(N):
        if i in gone or "mesh" not in x:continue
        m=dict(j["meshes"][x["mesh"]])
        if i in joined:
            ps=joined[i];p=dict(ps[0]);p["attributes"]={k:put(np.concatenate([read(q["attributes"][k]) for q in ps]),A[ps[0]["attributes"][k]],k=="POSITION",34962) for k in ps[0]["attributes"]}
            at=0;order=[]
            for q in ps:order.append(read(q["indices"]).astype("<u4")+at);at+=A[q["attributes"]["POSITION"]]["count"]
            p["indices"]=put(np.concatenate(order),{"componentType":5125,"type":"SCALAR"},target=34963);m["primitives"]=[p]
        else:
            m["primitives"]=[{**p,"attributes":{k:keep(a,34962) for k,a in p["attributes"].items()},**({"indices":keep(p["indices"],34963)} if "indices" in p else {}),**({"targets":[{k:keep(a) for k,a in t.items()} for t in p["targets"]]} if "targets" in p else {})} for p in m["primitives"]]
        x["mesh"]=len(meshes);meshes.append(m)
    for x in nodes:
        if "children" in x:x["children"]=[number[c] for c in x["children"] if c not in gone]
    for s in j["scenes"]:s["nodes"]=[number[c] for c in s["nodes"]]
    for an in j.get("animations",[]):
        for s in an["samplers"]:s["input"]=keep(s["input"]);s["output"]=keep(s["output"])
        for c in an["channels"]:c["target"]["node"]=number[c["target"]["node"]]
    assert not j.get("skins")
    for im in j.get("images",[]):
        if "bufferView" in im:v=V[im["bufferView"]];o=v.get("byteOffset",0);im["bufferView"]=view(body[o:o+v["byteLength"]])
    while len(out)%4:out.append(0)
    j.update(nodes=nodes,meshes=meshes,accessors=accs,bufferViews=views,buffers=[{"byteLength":len(out)}]);t=json.dumps(j,separators=(",",":")).encode();t+=b" "*(-len(t)%4)
    with open(path,"wb") as f:f.write(struct.pack("<4sII",b"glTF",2,28+len(t)+len(out))+struct.pack("<I4s",len(t),b"JSON")+t+struct.pack("<I4s",len(out),b"BIN\0")+out)
    return len(gone)
if __name__=="__main__":
    for p in sys.argv[1:]:print("%-40s %d pieces joined"%(p,merge(p)))
