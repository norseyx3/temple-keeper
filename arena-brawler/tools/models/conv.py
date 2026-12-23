# reads any .bbmodel (meshes, groups, its own animations) -> .glb, one texture
import json,sys,base64,struct,math
def conv(src,out):
    b=json.load(open(src));S=16.;tx=b["textures"][-1];UW,UH=tx["uv_width"],tx["uv_height"];G={g["uuid"]:g for g in b["groups"]};E={e["uuid"]:e for e in b["elements"]}
    B=bytearray();views=[];acc=[];nodes=[];meshes=[];gi={}
    def add(d,n,ty,ct,mm=None):
        while len(B)%4:B.append(0)
        views.append({"buffer":0,"byteOffset":len(B),"byteLength":len(d)});B.extend(d);a={"bufferView":len(views)-1,"componentType":ct,"count":n,"type":ty}
        if mm:a["min"],a["max"]=mm
        acc.append(a);return len(acc)-1
    fl=lambda r:bytes().join(struct.pack("<%df"%len(x),*x) for x in r);mm=lambda r:([min(c) for c in zip(*r)],[max(c) for c in zip(*r)])
    def mesh(e,o):
        P,N,T,I=[],[],[],[]
        for f in e["faces"].values():
            p=[[e["vertices"][k][i]+e["origin"][i] for i in range(3)] for k in f["vertices"]]
            n=[0,0,0]
            for i in range(len(p)):
                a,c=p[i],p[(i+1)%len(p)];n[0]+=(a[1]-c[1])*(a[2]+c[2]);n[1]+=(a[2]-c[2])*(a[0]+c[0]);n[2]+=(a[0]-c[0])*(a[1]+c[1])
            l=math.sqrt(sum(x*x for x in n));n=[x/l for x in n];s=len(P);P+=[[(v[i]-o[i])/S for i in range(3)] for v in p];N+=[n]*len(p);T+=[(f["uv"][k][0]/UW,f["uv"][k][1]/UH) for k in f["vertices"]]
            I+=[s,s+1,s+2]+([s,s+2,s+3] if len(p)==4 else[])
        meshes.append({"name":e["name"],"primitives":[{"attributes":{"POSITION":add(fl(P),len(P),"VEC3",5126,mm(P)),"NORMAL":add(fl(N),len(N),"VEC3",5126),"TEXCOORD_0":add(fl(T),len(T),"VEC2",5126)},"indices":add(struct.pack("<%dH"%len(I),*I),len(I),"SCALAR",5123),"material":0}]})
    def walk(n,po):
        g=G[n["uuid"]];i=len(nodes);nodes.append({"name":g["name"],"translation":[(g["origin"][k]-po[k])/S for k in range(3)],"children":[]});gi[n["uuid"]]=i
        for c in n["children"]:
            if isinstance(c,dict):nodes[i]["children"].append(walk(c,g["origin"]))
            else:mesh(E[c],g["origin"]);nodes.append({"name":E[c]["name"]+"_m","mesh":len(meshes)-1});nodes[i]["children"].append(len(nodes)-1)
        return i
    roots=[walk(n,(0,0,0)) for n in b["outliner"]];an=[]
    def quat(v):   # Blockbench order: X, then Y, then Z
        x,y,z=(math.radians(k)/2 for k in v);cx,cy,cz,sx,sy,sz=math.cos(x),math.cos(y),math.cos(z),math.sin(x),math.sin(y),math.sin(z)
        return(sx*cy*cz-cx*sy*sz,cx*sy*cz+sx*cy*sz,cx*cy*sz-sx*sy*cz,cx*cy*cz+sx*sy*sz)
    def val(ks,t,i):   # same reading of straight and bezier keys as Blockbench
        V=lambda k:float(k["data_points"][0]["xyz"[i]])
        if t<=ks[0]["time"]:return V(ks[0])
        for a,c in zip(ks,ks[1:]):
            if t<=c["time"]:
                g=c["time"]-a["time"];h=lambda k,f:(k[f][i] if k["interpolation"]=="bezier" else 0)
                if a["interpolation"]!="bezier" and c["interpolation"]!="bezier":return V(a)+(V(c)-V(a))*(t-a["time"])/g
                X=[a["time"],a["time"]+min(g,max(0,h(a,"bezier_right_time"))),c["time"]+max(-g,min(0,h(c,"bezier_left_time"))),c["time"]];Y=[V(a),V(a)+h(a,"bezier_right_value"),V(c)+h(c,"bezier_left_value"),V(c)]
                B3=lambda P,s:(1-s)**3*P[0]+3*s*(1-s)**2*P[1]+3*s*s*(1-s)*P[2]+s**3*P[3];lo,hi=0.,1.
                for _ in range(40):
                    m=(lo+hi)/2
                    if B3(X,m)<t:lo=m
                    else:hi=m
                return B3(Y,(lo+hi)/2)
        return V(ks[-1])
    for a in b["animations"]:
        sm,ch=[],[]
        for u,x in a["animators"].items():
            for c in("rotation","position"):
                ks=sorted((k for k in x.get("keyframes",[]) if k["channel"]==c),key=lambda k:k["time"])
                if not ks:continue
                ts=sorted({round(k["time"],5) for k in ks})
                if any(k["interpolation"]=="bezier" for k in ks):ts=sorted(set(ts)|{q for q in(i/RATE for i in range(int(a["length"]*RATE)+1)) if all(abs(q-k)>.4/RATE for k in ts)})
                v=[[val(ks,t,i) for i in range(3)] for t in ts];tt=[(t,) for t in ts];t0=nodes[gi[u]]["translation"]
                o=add(fl([quat(q) for q in v]),len(v),"VEC4",5126) if c=="rotation" else add(fl([[t0[i]+q[i]/S for i in range(3)] for q in v]),len(v),"VEC3",5126)
                sm.append({"input":add(fl(tt),len(tt),"SCALAR",5126,mm(tt)),"output":o});ch.append({"sampler":len(sm)-1,"target":{"node":gi[u],"path":"rotation" if c=="rotation" else"translation"}})
        an.append({"name":a["name"],"samplers":sm,"channels":ch})
    d=base64.b64decode(tx["source"].split(",")[1])
    while len(B)%4:B.append(0)
    views.append({"buffer":0,"byteOffset":len(B),"byteLength":len(d)});B.extend(d)
    while len(B)%4:B.append(0)
    J={"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":roots}],"nodes":[{k:v for k,v in n.items() if v!=[]} for n in nodes],"meshes":meshes,"accessors":acc,"bufferViews":views,"buffers":[{"byteLength":len(B)}],"images":[{"mimeType":"image/png","bufferView":len(views)-1}],"samplers":[{"magFilter":9728,"minFilter":9728,"wrapS":33071,"wrapT":33071}],"textures":[{"sampler":0,"source":0}],"materials":[{"pbrMetallicRoughness":{"baseColorTexture":{"index":0},"metallicFactor":0,"roughnessFactor":1},"alphaMode":"MASK","alphaCutoff":.05}],"animations":an}
    j=json.dumps(J).encode();j+=" ".encode()*(-len(j)%4)
    open(out,"wb").write(struct.pack("<III",0x46546C67,2,28+len(j)+len(B))+struct.pack("<II",len(j),0x4E4F534A)+j+struct.pack("<II",len(B),0x004E4942)+B)
if __name__=="__main__":
    RATE=float(sys.argv[1])
    for p in sys.argv[3:]:conv(p,sys.argv[2]+"/"+p.split("/")[-1].replace(".bbmodel",".glb"))
