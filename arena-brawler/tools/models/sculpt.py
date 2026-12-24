# Turns box models into smooth, painted ones: every part is subdivided (Catmull-Clark, with edges that stay a little firm),
# the grit is taken out of the paint, and soft shade and light are baked into the vertex colours.
# Nodes, joints and clips stay exactly as they were, so nothing that poses a model has to know.
# Run: python3 sculpt.py OUT_DIR model.glb [...]      (reads box models, never writes over its input)
import json,struct,sys,os,io,math,re
from collections import defaultdict
import numpy as np
from PIL import Image
FIRM=.62          # how much of a hard edge survives: 0 an egg, 1 a rounded box, 2 and more nearly a box
LEVELS=3
VIVID=1.28       # how much stronger the colours get
def read(p):
    b=open(p,"rb").read();n=struct.unpack("<I",b[12:16])[0];return json.loads(b[20:20+n]),b[28+n:]
def get(j,B,i):
    a=j["accessors"][i];v=j["bufferViews"][a["bufferView"]];o=v.get("byteOffset",0)+a.get("byteOffset",0);c={"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4}[a["type"]];t={5126:"<f4",5123:"<u2",5125:"<u4"}[a["componentType"]]
    return np.frombuffer(B,t,a["count"]*c,o).reshape(-1,c)
def polys(P,T,I):   # welded points, and faces with a paint coordinate for each corner; pairs of triangles become the quad they came from
    key={};V=[];at=[]
    for p in P:
        k=tuple(np.round(p,5));
        if k not in key:key[k]=len(V);V.append(np.array(p,float))
        at.append(key[k])
    I=I.reshape(-1,3).tolist();F=[];i=0
    while i<len(I):
        a=I[i];q=a
        if i+1<len(I) and I[i+1][0]==a[0] and I[i+1][1]==a[2] and I[i+1][2] not in a:q=a+[I[i+1][2]];i+=1
        i+=1;f=[];u=[]
        for x in q:
            if at[x] not in f:f.append(at[x]);u.append(np.array(T[x],float))
        if len(f)>2:F.append((f,u))
    return V,F
def firm(V,F):
    E=defaultdict(list)
    for i,(f,_) in enumerate(F):
        for a,b in zip(f,f[1:]+f[:1]):E[(min(a,b),max(a,b))].append(i)
    N=[]
    for f,_ in F:
        n=np.zeros(3)
        for a,b in zip(f,f[1:]+f[:1]):n+=np.cross(V[a],V[b])
        N.append(n/(np.linalg.norm(n) or 1))
    S={}
    for e,fs in E.items():
        if len(fs)!=2:S[e]=9.;continue
        d=float(N[fs[0]]@N[fs[1]]);S[e]=FIRM*min(1,max(0,(.94-d)/.5))
    return S
def smooth(V,F,S):   # one round
    E=defaultdict(list);VF=defaultdict(list);VE=defaultdict(list)
    for i,(f,_) in enumerate(F):
        for a,b in zip(f,f[1:]+f[:1]):E[(min(a,b),max(a,b))].append(i)
        for a in f:VF[a].append(i)
    for e in E:VE[e[0]].append(e);VE[e[1]].append(e)
    fp=[sum(V[a] for a in f)/len(f) for f,_ in F];W=[None]*len(V);ei={};out=[]
    for v in range(len(V)):
        if not VE[v]:W[v]=V[v];continue
        n=len(VE[v]);q=sum(fp[i] for i in VF[v])/len(VF[v]);r=sum((V[a]+V[b])/2 for a,b in VE[v])/n;soft=(q+2*r+(n-3)*V[v])/n
        hard=sorted((e for e in VE[v] if S.get(e,0)>0),key=lambda e:-S[e])
        if len(hard)<2:W[v]=soft;continue
        o=lambda e:V[e[0] if e[1]==v else e[1]]
        c=V[v] if len(hard)>2 else V[v]*.75+(o(hard[0])+o(hard[1]))*.125
        k=min(1,sum(S[e] for e in hard)/len(hard));W[v]=soft*(1-k)+c*k
    T={}
    for e,fs in E.items():
        m=(V[e[0]]+V[e[1]])/2;s=min(1,S.get(e,0))
        if len(fs)==2:m=m*s+(1-s)*(V[e[0]]+V[e[1]]+fp[fs[0]]+fp[fs[1]])/4
        ei[e]=len(W);W.append(m);x=S.get(e,0)-1
        if x>0:T[(min(e[0],ei[e]),max(e[0],ei[e]))]=x;T[(min(e[1],ei[e]),max(e[1],ei[e]))]=x
    for i,(f,u) in enumerate(F):
        c=len(W);W.append(fp[i]);uc=sum(u)/len(u);n=len(f)
        for k in range(n):
            a,b,z=f[k],f[(k+1)%n],f[k-1]
            out.append(([a,ei[(min(a,b),max(a,b))],c,ei[(min(z,a),max(z,a))]],[u[k],(u[k]+u[(k+1)%n])/2,uc,(u[k-1]+u[k])/2]))
    return W,out,T
def calm(im):   # flat colours again: neighbours that differ only by grit become one patch
    a=np.array(im.convert("RGBA")).astype(int);h,w=a.shape[:2];done=np.zeros((h,w),bool);o=a.copy()
    for y in range(h):
        for x in range(w):
            if done[y,x] or a[y,x,3]<20:continue
            seed=a[y,x,:3];st=[(y,x)];done[y,x]=True;got=[]
            while st:
                p,q=st.pop();got.append((p,q))
                for s,t in((p+1,q),(p-1,q),(p,q+1),(p,q-1)):
                    if 0<=s<h and 0<=t<w and not done[s,t] and a[s,t,3]>=20 and abs(a[s,t,:3]-a[p,q,:3]).max()<26 and abs(a[s,t,:3]-seed).max()<34:done[s,t]=True;st.append((s,t))
            ys,xs=zip(*got);o[list(ys),list(xs),:3]=a[list(ys),list(xs),:3].mean(0)
    c=o[...,:3]/255.;g=c@[.3,.59,.11];c=g[...,None]+(c-g[...,None])*VIVID;c=np.clip(c,0,1)**.88;o[...,:3]=(c*255).round()   # a little richer and lighter than the old pixel paint, to stand out from the ground
    return Image.fromarray(o.astype("uint8"),"RGBA").resize((w*4,h*4),0)
RAYS=[]
for i in range(20):   # even over the half sphere, more of them near the normal
    r=math.sqrt((i+.5)/20);t=i*2.399963;RAYS.append((r*math.cos(t),r*math.sin(t),math.sqrt(1-r*r)))
def shade(P,N,tri,far):   # how much of the sky each point sees past the model's own shape
    A=tri[:,0];e1=tri[:,1]-A;e2=tri[:,2]-A;t=np.where(abs(N[:,1:2])<.9,[[0,1,0]],[[1,0,0]]);x=np.cross(t,N);x/=np.linalg.norm(x,axis=1)[:,None]+1e-9;y=np.cross(N,x);O=P+N*far*.035;dark=np.zeros(len(P))
    for a,b,c in RAYS:
        d=x*a+y*b+N*c;h=np.cross(d[:,None],e2[None]);k=(h*e1).sum(-1);ok=abs(k)>1e-9;k=np.where(ok,k,1);s=O[:,None]-A[None];u=(s*h).sum(-1)/k;q=np.cross(s,e1[None]);v=(q*d[:,None]).sum(-1)/k;z=(q*e2).sum(-1)/k
        z=np.where(ok&(u>=0)&(v>=0)&(u+v<=1)&(z>0)&(z<far),z,far).min(1);dark+=1-z/far
    return 1-dark/len(RAYS)
SOFT="persephone hyacinthus xochipilli tuer_shen caer_ibormeith khione sequana calliope pythia chang_e siren geshtinanna morana patroclus freya ishtar khepri quetzalcoatl".split()   # who looks at you kindly; everybody else has a stern lid
STRIP=8           # rows added under the paint for the eyes: dark, white, spark, iris, pupil
def irises():     # each champion's own colour, for their eyes
    t=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"../../scripts/heroes.gd")).read();o={}
    for m in re.finditer(r'^\t"(\w+)": \{.*?"color": Color\(([^)]*)\)',t,re.M|re.S):
        q=m[2]
        if m[1] in o:continue
        c=[int(q.strip('"#')[k:k+2],16)/255 for k in(0,2,4)] if '"' in q else [float(x) for x in q.split(",")[:3]]
        o[m[1]]=np.array(c)
    return o
def eyes(P,uvs,F0,V,im):   # the two dark dots painted on a head: painted over, and given back as round eyes that follow the face
    w,h=im.size;a=np.array(im.convert("RGB")).astype(int);best=None
    for f,u in F0:
        q=np.array([P[k] for k in f]);n=np.cross(q[1]-q[0],q[2]-q[1])
        if n[2]>-.9*np.linalg.norm(n) or len(f)!=4:continue
        t=np.array(u)*[w,h];lo=t.min(0).round().astype(int);hi=t.max(0).round().astype(int);g=a[lo[1]:hi[1],lo[0]:hi[0]].mean(-1)
        if g.size<6:continue
        d=g<np.median(g)-45;d[d.all(1)]=False;cols=np.where(d.any(0))[0]
        if len(cols)!=2 or cols[1]-cols[0]<2 or (d[:,cols[0]]!=d[:,cols[1]]).any():continue
        r=np.where(d[:,cols[0]])[0]
        if len(r)<=2:best=(q,t,lo,g.shape,cols,r)
    if best is None:return None
    q,t,lo,(gh,gw),cols,r=best;x0=q[:,0].min();x1=q[:,0].max();y0=q[:,1].min();y1=q[:,1].max()
    flip=(t[np.argmin(q[:,0]),0]>t[np.argmax(q[:,0]),0]);px=(x1-x0)/gw;py=(y1-y0)/gh;at=[]
    for c in cols:
        side=c-1 if c==cols[0] else c+1
        if not 0<=side<gw:side=c+1 if c==cols[0] else c-1
        for k in r:im.putpixel((int(lo[0]+c),int(lo[1]+k)),im.getpixel((int(lo[0]+side),int(lo[1]+k))))
        x=min(.78,max(.22,(c+.5)/gw));at.append((x1-(x1-x0)*x if flip else x0+(x1-x0)*x,y1-(r.mean()+(.5 if len(r)>1 else .1))*py))
    return at,px,py*max(1.7,len(r)),V[V[:,2]<V[:,2].mean()]
MASKED={"hun_batz":(.048,.118),"wukong":(.044,.115)}   # a face laid over the head hides the painted dots: where the eyes go on it
def lids(at,px,tall,front,H,soft=False):   # points, normals, paint and triangles of both eyes, layer over layer
    P=[];N=[];T=[];I=[];mid=sum(x for x,_ in at)/2
    def z(x,y):
        d=((front[:,:2]-[x,y])**2).sum(1);k=np.argsort(d)[:5];w=1/(d[k]+1e-8);return (front[k,2]*w).sum()/w.sum()
    for x,y in at:
        s=1 if x>mid else -1
        for slot,wide,high,dx,dy,out in[((0,1.42,.98,0,.15,.0) if soft else (0,1.62,1.2,.05,.07,.0)),(1,1.36,1.0,0,-.03,.05),(3,1.1 if soft else .98,.92 if soft else .88,-.1,-.02,.1),(4,.62 if soft else .56,.6,-.1,-.02,.15),(2,.34,.24,.1,.2,.2)]:
            cx=x+(dx if slot==2 else dx*s)*px;cy=y+dy*tall;b=len(P);u=((slot+.5)/8,(H+STRIP*.5)/(H+STRIP));rings=[(0,1),(1,16)] if slot>1 else [(0,1),(.6,16),(1,16)]
            for rr,n in rings:
                for k in range(n):
                    t=2*math.pi*k/16;vx=cx+math.cos(t)*rr*wide*px/2;vy=cy+math.sin(t)*rr*high*tall/2;P.append((vx,vy,z(vx,vy)-px*(.05+out+.1*(1-rr*rr))));N.append((math.cos(t)*rr*.45,math.sin(t)*rr*.45,-1));T.append(u)
            for k in range(16):
                I+=[b,b+1+(k+1)%16,b+1+k]
                if len(rings)>2:I+=[b+1+k,b+1+(k+1)%16,b+17+(k+1)%16,b+1+k,b+17+(k+1)%16,b+17+k]
    N=np.array(N);return np.array(P),N/np.linalg.norm(N,axis=1)[:,None],T,I
def go(src,dst):
    j,B=read(src);par={}
    for i,n in enumerate(j["nodes"]):
        for c in n.get("children",[]):par[c]=i
    def where(i):
        o=np.zeros(3)
        while i is not None:o+=j["nodes"][i].get("translation",[0,0,0]);i=par.get(i)
        return o
    parts=[];tris=[];look={};raw=Image.open(io.BytesIO(B[(v:=j["bufferViews"][j["images"][0]["bufferView"]]).get("byteOffset",0):v.get("byteOffset",0)+v["byteLength"]])).convert("RGBA");H=raw.size[1]*4
    for i,n in enumerate(j["nodes"]):
        if "mesh" not in n:continue
        o=where(i);p=j["meshes"][n["mesh"]]["primitives"][0];P=get(j,B,p["attributes"]["POSITION"]);I=get(j,B,p["indices"]).astype(int)
        tris.append((P[I.reshape(-1,3)]+o));V,F=polys(P,get(j,B,p["attributes"]["TEXCOORD_0"]),I);S=firm(V,F);lo,hi=np.min(V,0),np.max(V,0);big=(hi-lo).max();box=(V,F)
        for _ in range(LEVELS if big>.3 else 2):V,F,S=smooth(V,F,S)
        V=np.array(V);l2,h2=V.min(0),V.max(0);V=(V-(l2+h2)/2)*np.where(h2-l2>1e-6,((hi-lo)*.985)/np.maximum(h2-l2,1e-6),1)+(lo+hi)/2
        parts.append((n["mesh"],o,V,F))
        me=os.path.basename(src)[:-4]
        if n.get("name")=="head_m":look[n["mesh"]]=eyes(box[0],None,box[1],V,raw)
        if n.get("name")=="face_m" and me in MASKED:x,y=MASKED[me];look[n["mesh"]]=[(-x,y),(x,y)],.033,.05,V[V[:,2]<V[:,2].mean()]
    tris=np.concatenate(tris);top=tris[...,1].max();far=top*.2;new=bytearray();views=[];acc=[]
    im=calm(raw);full=Image.new("RGBA",(im.size[0],H+STRIP));full.paste(im);c=irises().get(os.path.basename(src)[:-4],np.array([.4,.3,.25]));c=c/max(c.max(),.01)*.62
    for k,q in enumerate([(.07,.05,.09),(.97,.96,.94),(1,1,1),c,(.05,.04,.07)]):full.paste(tuple(int(x*255) for x in q)+(255,),(k*full.size[0]//8,H,(k+1)*full.size[0]//8,H+STRIP))
    im=full
    def add(a,ty,ct,mm=False):
        while len(new)%4:new.append(0)
        d=a.tobytes();views.append({"buffer":0,"byteOffset":len(new),"byteLength":len(d)});new.extend(d);x={"bufferView":len(views)-1,"componentType":ct,"count":len(a),"type":ty}
        if mm:x["min"],x["max"]=a.min(0).tolist(),a.max(0).tolist()
        if ct==5121:x["normalized"]=True
        acc.append(x);return len(acc)-1
    for k,o,V,F in parts:
        Q=np.array([f for f,_ in F]);n=np.cross(V[Q[:,2]]-V[Q[:,0]],V[Q[:,3]]-V[Q[:,1]]);N=np.zeros_like(V)
        for c in range(4):np.add.at(N,Q[:,c],n)
        N/=np.linalg.norm(N,axis=1)[:,None]+1e-12;W=V+o;ao=shade(W,N,tris,far)
        for _ in range(6):   # few rays leave blotches: each point takes on some of its neighbours' shade
            m=np.zeros(len(V));z=np.zeros(len(V))
            for c in range(4):np.add.at(m,Q[:,c],ao[Q[:,(c+1)%4]]+ao[Q[:,c-1]]);np.add.at(z,Q[:,c],2)
            ao=ao*.4+m/np.maximum(z,1)*.6
        h=np.clip(W[:,1]/top,0,1);up=N[:,1]*.5+.5;g=(.8+.2*h**.7)*(.88+.16*up);d=(1-ao)
        col=np.stack([g*(1-d*.5),g*(1-d*.5),np.minimum(1.05*g,1)*(1-d*.34)],1)   # shade leans to violet, never to grey
        key={};idx=[];pi=[];uv=[]
        for f,u in F:
            r=[]
            for a,t in zip(f,u):
                q=(a,round(t[0],5),round(t[1],5))
                if q not in key:key[q]=len(pi);pi.append(a);uv.append(t)
                r.append(key[q])
            idx+=[r[0],r[1],r[2],r[0],r[2],r[3]]
        PP=V[pi];NN=N[pi];CC=np.concatenate([np.clip(col,0,1),np.ones((len(V),1))],1)[pi];uv=[(a,b*H/(H+STRIP)) for a,b in uv]
        if look.get(k):
            p2,n2,t2,i2=lids(*look[k],H,os.path.basename(src)[:-4] in SOFT);idx+=[x+len(PP) for x in i2];PP=np.concatenate([PP,p2]);NN=np.concatenate([NN,n2]);uv+=t2;CC=np.concatenate([CC,np.ones((len(p2),4))])
        big=len(PP)>65535
        j["meshes"][k]["primitives"][0].update(attributes={"POSITION":add(PP.astype("<f4"),"VEC3",5126,True),"NORMAL":add(NN.astype("<f4"),"VEC3",5126),"TEXCOORD_0":add(np.array(uv,"<f4"),"VEC2",5126),"COLOR_0":add((CC*255).round().astype("u1"),"VEC4",5121)},indices=add(np.array(idx,"<u4" if big else "<u2")[:,None],"SCALAR",5125 if big else 5123))
    seen={}
    def keep(i):
        if i not in seen:
            a=dict(j["accessors"][i]);x=get(j,B,i);seen[i]=add(np.array(x),a["type"],a["componentType"],"min" in a)
        return seen[i]
    for a in j["animations"]:
        for s in a["samplers"]:s["input"]=keep(s["input"]);s["output"]=keep(s["output"])
    f=io.BytesIO();im.save(f,"PNG");d=f.getvalue()
    while len(new)%4:new.append(0)
    views.append({"buffer":0,"byteOffset":len(new),"byteLength":len(d)});new.extend(d)
    while len(new)%4:new.append(0)
    j.update(accessors=acc,bufferViews=views,buffers=[{"byteLength":len(new)}],samplers=[{"magFilter":9729,"minFilter":9729,"wrapS":33071,"wrapT":33071}]);j["images"][0]["bufferView"]=len(views)-1
    t=json.dumps(j).encode();t+=b" "*(-len(t)%4);open(dst,"wb").write(struct.pack("<III",0x46546C67,2,28+len(t)+len(new))+struct.pack("<II",len(t),0x4E4F534A)+t+struct.pack("<II",len(new),0x004E4942)+bytes(new))
    print(os.path.basename(dst),sum(len(x[3]) for x in parts)*2,"triangles",len(new)//1024,"KB")
if __name__=="__main__":
    from multiprocessing import Pool
    os.makedirs(sys.argv[1],exist_ok=True)
    with Pool(4) as p:p.starmap(go,[(m,os.path.join(sys.argv[1],os.path.basename(m))) for m in sys.argv[2:]])
