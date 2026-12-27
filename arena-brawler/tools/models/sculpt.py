# Turns box models into smooth, painted ones: every part is subdivided (Catmull-Clark, with edges that stay a little firm),
# the grit is taken out of the paint, and soft shade and light are baked into the vertex colours.
# Nodes, joints and clips stay exactly as they were, so nothing that poses a model has to know.
# Run: python3 sculpt.py OUT_DIR model.glb [...]      (reads box models, never writes over its input)
import zlib,json,struct,sys,os,io,math,re
from collections import defaultdict
import numpy as np
from PIL import Image
import paint
FIRM=.62          # how much of a hard edge survives: 0 an egg, 1 a rounded box, 2 and more nearly a box
LEVELS=3
VIVID=1.36       # how much stronger the colours get
def read(p):
    b=open(p,"rb").read();n=struct.unpack("<I",b[12:16])[0];return json.loads(b[20:20+n]),b[28+n:]
def get(j,B,i):
    a=j["accessors"][i];v=j["bufferViews"][a["bufferView"]];o=v.get("byteOffset",0)+a.get("byteOffset",0);c={"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4}[a["type"]];t={5126:"<f4",5123:"<u2",5125:"<u4"}[a["componentType"]]
    return np.frombuffer(B,t,a["count"]*c,o).reshape(-1,c)
def polys(P,T,I):   # welded points, and faces with a paint coordinate for each corner; pairs of triangles become the quad they came from
    V=[];at=[]
    for p in P:   # points closer than a hair are one, or rings tear where they close
        k=next((i for i,v in enumerate(V) if abs(v[0]-p[0])<4e-4 and abs(v[1]-p[1])<4e-4 and abs(v[2]-p[2])<4e-4),None)
        if k is None:k=len(V);V.append(np.array(p,float))
        at.append(k)
    I=I.reshape(-1,3).tolist();F=[];i=0
    while i<len(I):
        a=I[i];q=a
        if i+1<len(I) and I[i+1][0]==a[0] and I[i+1][1]==a[2] and I[i+1][2] not in a:q=a+[I[i+1][2]];i+=1
        i+=1;f=[];u=[]
        for x in q:
            if at[x] not in f:f.append(at[x]);u.append(np.array(T[x],float))
        if len(f)>2:F.append((f,u))
    return V,untwist(V,close(V,F))
def close(V,F):   # a ring that starts and ends at the same place, with a lid on each end: lift both lids and sew the ends together
    C=[(k,np.mean([V[a] for a in f],0),max(np.linalg.norm(V[f[0]]-V[f[2]]),1e-6)) for k,(f,_) in enumerate(F) if len(f)==4];n=0
    if len(F)<30:return F
    for i,(a,ca,wa) in enumerate(C):
        for b,cb,wb in C[i+1:]:
            if F[a] is None or F[b] is None or np.linalg.norm(ca-cb)>.3*wa or set(F[a][0])&set(F[b][0]):continue
            fa,fb=F[a][0],F[b][0];na,nb=(np.cross(V[f[2]]-V[f[0]],V[f[3]]-V[f[1]]) for f in(fa,fb))
            if na@nb>-.8*np.linalg.norm(na)*np.linalg.norm(nb) or (cb-ca)@na/np.linalg.norm(na)<-.004:continue   # (the two sides of a thin sheet look away from each other)
            to={x:min(fa,key=lambda y:np.linalg.norm(V[x]-V[y])) for x in fb}
            if len(set(to.values()))<4 or max(np.linalg.norm(V[x]-V[y]) for x,y in to.items())>.5*wa:continue
            for x,y in to.items():V[y]=(V[x]+V[y])/2;V[x]=V[y]
            F[a]=F[b]=None;F=[None if e is None else ([to.get(q,q) for q in e[0]],e[1]) for e in F];n+=1
    return [e for e in F if e]
def untwist(V,F):   # some rings were closed with one piece turned over, which tears once it is smoothed: take it out and bridge the gap straight
    def ends(F):
        c={}
        for f,_ in F:
            for a,b in zip(f,f[1:]+f[:1]):c.setdefault((min(a,b),max(a,b)),[]).append((a,b))
        return {v[0][1]:v[0][0] for v in c.values() if len(v)==1},c   # against the way the neighbour runs
    _,c=ends(F);net=defaultdict(set)
    for (a,b),v in c.items():
        if len(v)==1:net[a].add(b);net[b].add(a)
    for f,_ in F:
        if set(f)<=set(net):
            for a in f:net[a]|=set(f)-{a}
    left=set(net)
    while left:
        st=[left.pop()];got=set(st)
        while st:
            for b in net[st.pop()]:
                if b not in got:got.add(b);left.discard(b);st.append(b)
        gone=[k for k,(f,_) in enumerate(F) if set(f)<=got];G=[x for k,x in enumerate(F) if k not in gone]
        if len(got)!=8 or not gone:continue
        go_,_=ends(G);loops=[];rest=set(go_)&got
        while rest:
            a=min(rest);l=[]
            while a in rest:rest.discard(a);l.append(a);a=go_[a]
            loops.append(l)
        if [len(l) for l in loops]!=[4,4]:continue
        A,Z=loops;Z=min(([Z[(k-i)%4] for i in range(4)] for k in range(4)),key=lambda z:sum(np.linalg.norm(V[a]-V[b]) for a,b in zip(A,z)));near=next(u for f,u in G if len(f)==4 and set(A)&set(f))
        F[:]=G+[([A[i],A[(i+1)%4],Z[(i+1)%4],Z[i]],near) for i in range(4)]
    return F
def firm(V,F,FIRM=FIRM,hem=False):
    E=defaultdict(list)
    for i,(f,_) in enumerate(F):
        for a,b in zip(f,f[1:]+f[:1]):E[(min(a,b),max(a,b))].append(i)
    N=[]
    for f,_ in F:
        n=np.zeros(3)
        for a,b in zip(f,f[1:]+f[:1]):n+=np.cross(V[a],V[b])
        N.append(n/(np.linalg.norm(n) or 1))
    S={};low=min(v[1] for v in V)+.02
    for e,fs in E.items():
        if len(fs)!=2:S[e]=9.;continue
        d=float(N[fs[0]]@N[fs[1]]);S[e]=FIRM*min(1,max(0,(.94-d)/.5 if FIRM<1 else (.78-d)/.45))   # what is hard keeps its corners, not the bends of a round rim
        if hem and V[e[0]][1]<low and V[e[1]][1]<low:S[e]=max(S[e],2.6)   # cloth ends in an edge, not in a cushion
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
def grit(a,face):   # one side of a box at a time: patches with ragged edges are grit and go into the paint around them; bands, blocks and dark dots stay
    y0,y1,x0,x1=face;c=a[y0:y1,x0:x1,:3].astype(float);h,w=c.shape[:2];mark=-np.ones((h,w),int);S=[];M=[]
    for y in range(h):
        for x in range(w):
            if mark[y,x]>=0:continue
            n=len(S);st=[(y,x)];mark[y,x]=n;got=[]
            while st:
                p,q=st.pop();got.append((p,q))
                for s,t in((p+1,q),(p-1,q),(p,q+1),(p,q-1)):
                    if 0<=s<h and 0<=t<w and mark[s,t]<0 and np.abs(c[s,t]-c[y,x]).max()<14:mark[s,t]=n;st.append((s,t))
            S.append(len(got));M.append(np.mean([c[g] for g in got],0))
    while len(set(mark.ravel()))>1:
        edge={}
        for A,B in((mark[1:],mark[:-1]),(mark[:,1:],mark[:,:-1])):
            for p,q in zip(A[A!=B],B[A!=B]):e=(min(p,q),max(p,q));edge[e]=edge.get(e,0)+1
        best=None
        for (p,q),n in edge.items():
            if S[p]>S[q]:p,q=q,p
            d=np.abs(M[p]-M[q]).max();ys,xs=np.nonzero(mark==p);tall,wide=np.ptp(ys)+1,np.ptp(xs)+1
            neat=S[p]==tall*wide and(tall==h or wide==w or min(tall,wide)>2);dot=M[p].max()<60 and S[p]<=6
            if d<(18 if neat or dot else 60)and(best is None or(S[p],d)<best[:2]):best=(S[p],d,p,q)
        if best is None:break
        _,_,p,q=best;M[q]=(M[q]*S[q]+M[p]*S[p])/(S[p]+S[q]);S[q]+=S[p];mark[mark==p]=q
    a[y0:y1,x0:x1,:3]=np.array(M)[mark]
def sheet(todo,im,body):   # every side of every box gets its own patch, large enough to paint on; returns the sheet and moves the paint coordinates there
    src=np.array(im.convert("RGB")).astype(float)/255;sh,sw=src.shape[:2]
    def size(q,k):
        a=(np.linalg.norm(q[1]-q[0])+np.linalg.norm(q[2]-q[3 if len(q)>3 else 0]))/2*16;b=(np.linalg.norm(q[-1]-q[0])+np.linalg.norm(q[2]-q[1]))/2*16;return max(4,min(250,int(round(a*k))+2)),max(4,min(250,int(round(b*k))+2))
    dens=14.
    while True:   # rows of patches, tallest first
        L=sorted(((size(np.array([V[a] for a in f]),dens),i,k) for i,(pt,V,F) in enumerate(todo) for k,(f,u) in enumerate(F)),key=lambda e:(-e[0][1],-e[0][0]));x=y=row=0;at={}
        for (w,h),i,k in L:
            w+=2*PAD;h+=2*PAD
            if x+w>SHEET:x=0;y+=row;row=0
            at[i,k]=(x,y,w,h);x+=w;row=max(row,h)
        if y+row<=SHEET:break
        dens*=.94
    out=np.zeros((SHEET,SHEET,3))
    for i,(pt,V,F) in enumerate(todo):
        clean=None;rows=CLEAN.get((body["me"],pt.name))
        if rows:   # what colour most of the part has at each height
            seen=[[] for _ in range(rows)]
            for f,u in F:
                q=np.array([V[a] for a in f]);u=np.array(u);n=len(f);w=np.random.default_rng(1).dirichlet(np.ones(n),160);k=max(1,int(round(np.linalg.norm(np.cross(q[1]-q[0],q[-1]-q[0]))*256)));w=np.tile(w,(min(k,30),1))
                c=src[np.clip((w@u[:,1]*sh).astype(int),0,sh-1),np.clip((w@u[:,0]*sw).astype(int),0,sw-1)]
                for b,v in zip(np.minimum((pt.along(w@q*16)*rows).astype(int),rows-1),c):seen[b].append(tuple(v.round(3)))
            clean=[max(set(s),key=s.count) if s else None for s in seen];clean=np.array([c or next(x for x in clean if x) for c in clean])
        near={};nn=[]
        for k,(f,u) in enumerate(F):
            q=np.array([V[a] for a in f]);n=np.cross(q[2]-q[0],q[-1]-q[1]);nn.append(n/(np.linalg.norm(n) or 1))
            for a,b in zip(f,f[1:]+f[:1]):near.setdefault((min(a,b),max(a,b)),[]).append(k)
        for k,(f,u) in enumerate(F):
            hard=[float(np.min([nn[g]@nn[k] for g in near[min(a,b),max(a,b)]]))<.72 or len(near[min(a,b),max(a,b)])<2 for a,b in zip(f,f[1:]+f[:1])]
            x,y,w,h=at[i,k];x+=PAD;y+=PAD;w-=2*PAD;h-=2*PAD;q=np.array([V[a] for a in f])*16;t=np.array(u);four=len(q)>3
            if not four:q=np.concatenate([q,[q[0]+q[2]-q[1]]]);t=np.concatenate([t,[t[0]+t[2]-t[1]]])   # a triangle is half a patch
            a=np.clip((np.arange(w)-.5)/(w-2),0,1)[None,:,None];b=np.clip((np.arange(h)-.5)/(h-2),0,1)[:,None,None];mix=lambda c:(c[0]*(1-a)+c[1]*a)*(1-b)+(c[3]*(1-a)+c[2]*a)*b
            P=mix(q);n=np.cross(q[2]-q[0],q[3]-q[1]);n=n/(np.linalg.norm(n) or 1)
            lo,hi=t.min(0)*[sw,sh],t.max(0)*[sw,sh];T=mix(t)*[sw,sh];ix=np.clip(np.floor(T).astype(int),np.floor(lo+.02).astype(int),np.maximum(np.ceil(hi-.02).astype(int)-1,np.floor(lo+.02).astype(int)))
            get_=lambda d:src[np.minimum(np.clip(ix[...,1]+d[1],int(lo[1]+.02),max(int(np.ceil(hi[1]-.02))-1,int(lo[1]+.02))),sh-1),np.minimum(np.clip(ix[...,0]+d[0],int(lo[0]+.02),max(int(np.ceil(hi[0]-.02))-1,int(lo[0]+.02))),sw-1)]
            C=get_((0,0));fr=T-np.floor(T);ink=np.full((h,w),9.)
            for d,dist in(((-1,0),fr[...,0]),((1,0),1-fr[...,0]),((0,-1),fr[...,1]),((0,1),1-fr[...,1])):ink=np.minimum(ink,np.where(np.abs(get_(d)-C).max(-1)>.13,dist,9))
            wd,hg=(np.linalg.norm(q[1]-q[0])+np.linalg.norm(q[2]-q[3]))/2,(np.linalg.norm(q[3]-q[0])+np.linalg.norm(q[2]-q[1]))/2
            if clean is not None:   # only the bands of the whole part, from its foot to its top: no flecks of the old pixel paint
                C=clean[np.minimum((pt.along(P)*len(clean)).astype(int),len(clean)-1)];ink=np.full((h,w),9.)
            A=a[...,0]*wd;Bb=b[...,0]*hg;edge=np.full((h,w),9.)
            for z,e in zip((Bb,wd-A,hg-Bb,A) if four else (Bb,wd-A),hard):edge=np.minimum(edge,z) if z.size and e else edge   # only where the box really turns
            if clean is not None and len(clean)==1:edge=np.full((h,w),9.)   # a disc has no corners
            out[y-PAD:y+h+PAD,x-PAD:x+w+PAD]=np.pad(pt.paint(C.copy(),P,n,edge,ink,body,min(wd,hg)>3.5),((PAD,PAD),(PAD,PAD),(0,0)),'edge')
            c=[(x+1,y+1),(x+w-1,y+1),(x+w-1,y+h-1),(x+1,y+h-1)][:len(f)];F[k]=(f,[np.array([p/SHEET,r/SHEET]) for p,r in c])
    return Image.fromarray((out*255).round().astype("uint8"),"RGB").convert("RGBA")
CASK=re.compile(r"^(cuff|gaunt|sleeve|pestle_head|pound|quiver|staff_skull|mortar)(_|$)")   # what goes round a limb, or is turned on a wheel
CLEAN={("morana","overskirt"):6,("eitri","bellows"):1,("eitri","bellows_back"):1,("hou_yi","last_sun"):1,("chang_e","halo"):1,("zeus","cape"):20,("xiuhtecuhtli","collar"):4,("heimdall","cape"):9}   # in how many bands
SHEET=1024;PAD=3   # paint past the edge of every patch, so that no neighbour shows through from afar
def calm(im,faces):   # flat colours, a little richer and lighter than the old pixel paint, to stand out from the ground
    o=np.array(im.convert("RGBA")).astype(int);h,w=o.shape[:2]
    for f in sorted(faces):grit(o,f)
    a=o.copy();done=np.zeros((h,w),bool)
    for y in range(h):   # then sides that differ by a breath become one
        for x in range(w):
            if done[y,x] or a[y,x,3]<20:continue
            seed=a[y,x,:3];st=[(y,x)];done[y,x]=True;got=[]
            while st:
                p,q=st.pop();got.append((p,q))
                for s,t in((p+1,q),(p-1,q),(p,q+1),(p,q-1)):
                    if 0<=s<h and 0<=t<w and not done[s,t] and a[s,t,3]>=20 and abs(a[s,t,:3]-a[p,q,:3]).max()<26 and abs(a[s,t,:3]-seed).max()<34:done[s,t]=True;st.append((s,t))
            ys,xs=zip(*got);o[list(ys),list(xs),:3]=a[list(ys),list(xs),:3].mean(0)
    c=o[...,:3]/255.;g=c@[.3,.59,.11];c=g[...,None]+(c-g[...,None])*VIVID;c=np.clip(c,0,1)**.88;o[...,:3]=(c*255).round()
    return Image.fromarray(o.astype("uint8"),"RGBA")
RAYS=[]
for i in range(20):   # even over the half sphere, more of them near the normal
    r=math.sqrt((i+.5)/20);t=i*2.399963;RAYS.append((r*math.cos(t),r*math.sin(t),math.sqrt(1-r*r)))
def shade(P,N,tri,far):   # how much of the sky each point sees past the model's own shape
    A=tri[:,0];e1=tri[:,1]-A;e2=tri[:,2]-A;t=np.where(abs(N[:,1:2])<.9,[[0,1,0]],[[1,0,0]]);x=np.cross(t,N);x/=np.linalg.norm(x,axis=1)[:,None]+1e-9;y=np.cross(N,x);O=P+N*far*.035;dark=np.zeros(len(P))
    for a,b,c in RAYS:
        d=x*a+y*b+N*c;h=np.cross(d[:,None],e2[None]);k=(h*e1).sum(-1);ok=abs(k)>1e-9;k=np.where(ok,k,1);s=O[:,None]-A[None];u=(s*h).sum(-1)/k;q=np.cross(s,e1[None]);v=(q*d[:,None]).sum(-1)/k;z=(q*e2).sum(-1)/k
        z=np.where(ok&(u>=0)&(v>=0)&(u+v<=1)&(z>0)&(z<far),z,far).min(1);dark+=1-z/far
    return 1-dark/len(RAYS)
SOFT="dionysus hermaphroditus antinous ganymede zephyrus asushunamir tiresias cu_chulainn galahad guinevere lakapati persephone hyacinthus xochipilli tuer_shen caer_ibormeith khione sequana calliope pythia chang_e siren geshtinanna morana patroclus freya ishtar khepri quetzalcoatl".split()   # who looks at you kindly; everybody else has a stern lid
SLIM="hermaphroditus asushunamir ganymede zephyrus tiresias morgan guinevere bastet lakapati persephone chang_e siren geshtinanna morana freya ishtar calliope pythia sequana khione caer_ibormeith medusa arachne hecate skadi lilith atalanta itzpapalotl hyacinthus".split()   # a waist, and no hard belly
LIGHT="hermaphroditus asushunamir ganymede zephyrus tiresias dionysus morgan guinevere bastet lakapati merlin persephone chang_e siren geshtinanna morana freya calliope pythia sequana khione caer_ibormeith medusa arachne hecate lilith ishtar itzpapalotl hyacinthus loki thoth ne_zha xochipilli tuer_shen zurvan ah_puch baba_yaga mephisto".split()   # three builds: slender arms and shoulders,
LEAN="antinous dionysus cu_chulainn lancelot mordred galahad skadi atalanta quetzalcoatl ra khepri wukong barbatos hou_yi ek_chuah itztlacoliuhqui camazotz hun_batz set horus uriel patroclus".split()   # fit but not heavy; everybody else is strong
BARE="morgan persephone khione ishtar freya pythia ra quetzalcoatl khepri camazotz itzpapalotl".split()   # they fight with magic, wings or claws: what the box model holds stays out of their hand
DROP={"ra":["eye_right","eye_left"],"horus":["eye_right","eye_left"],"thoth":["eye_right","eye_left"],"set":["eye_right","eye_left"],"camazotz":["eye_right","eye_left"],"asag":["eye_1","eye_2"],"polyphemus":["eye","pupil"],"ek_chuah":["pupil_right","pupil_left","ring_right","ring_left","lip","nose"],"dullahan":["own_eye_1","own_eye_2"],"fafnir":["eye_right","eye_left","nasal"],"tiamat":["eye_right","eye_left"],"loki":["smile"],"xochipilli":["mouth"],"itzpapalotl":["teeth"],"lilith":["mouth"],"raijin":["chest","jaw"],"morana":["eye_1","eye_2"],"khepri":["eye_right","eye_left"],"quetzalcoatl":["mask","eye_right","eye_left","hat_eye"]}   # parts that the smooth model does better without: wide mouths laid over the face, a plate over a bare chest
LAYERED="caer_ibormeith ishtar itzpapalotl lilith uriel".split()
def mend(me,name,V):   # what one champion's box model needs before it is smoothed, in old pixels
    V=[np.array(v,float)*16 for v in V]
    if me=="ne_zha" and name=="torso":   # hips, down to the legs
        lo=min(v[1] for v in V);V=[v-[0,2.1*(v[1]<lo+.3),0] for v in V]
    if me=="sequana" and name=="veil":V=[v+[0,0,.5] for v in V]   # behind the hair, which bulges once it is round
    if me=="skadi" and name=="braid":V=[v+[1.0,0,.2] for v in V]   # beside the face, not over an eye
    if me=="raijin" and name.startswith("tusk"):   # two small fangs, at the corners of the mouth
        x0=.7 if "right" in name else -.7;V=[np.array([x0*.6+(v[0]-x0)*.62,.36+(v[1]-.6)*.5,v[2]+.32]) for v in V]
    if me=="itzpapalotl" and name.startswith("socket"):   # a dark ring on the bone, with the eye inside it
        c=sum(V)/len(V);V=[np.array([c[0]+(v[0]-c[0])*1.12,c[1]+(v[1]-c[1])*1.12,max(v[2],-1.47)]) for v in V]
    if me=="dullahan" and name=="grin":V=[np.array([v[0],-4.72+(v[1]+4.75)*(.55+.5*abs(v[0]+.1)),v[2]+.18]) for v in V]   # thin, and up at the corners
    if me=="medusa" and name=="hips":   # widens from the waist down to the coils
        V=[v*[1,1,.92] if v[1]>0 else np.array([v[0]*1.12,v[1]-.4,v[2]*1.12]) for v in V]
    if me=="medusa" and name.startswith("coil"):   # wide enough to rest on
        k={"coil_1":1.42,"coil_2":1.25}.get(name,1.1);V=[v*[k,1,k] for v in V]
    if me=="barbatos" and name=="beard":   # below the nose, and fuller towards the chin
        V=[np.array([v[0]*(1.02 if v[1]<0 else .92),min(v[1],.36),v[2]]) for v in V]
    if (me,name) in (("chang_e","halo"),("thoth","cloak")) or me=="thoth" and name.startswith("scroll_"):V=[v+[0,0,.75 if me=="chang_e" else .5] for v in V]   # clear of the ribbon, the collar and the kilt
    if me=="medusa" and name.startswith("cobra"):V=[np.array([v[0]*.74,(v[1]+.1)*.74-.9,v[2]]) for v in V]   # a hood behind the neck: the snakes show above it
    if me=="barbatos" and name=="lace":V=[np.array([v[0]*.72,v[1]*.72+.35,v[2]+.28]) for v in V]   # a cravat under the beard, not a cup before the chin
    if me=="khepri" and name=="face":   # a whole face under the wing cases, wide enough for a look
        V=[np.array([v[0]*1.32,.1+(v[1]-.3)*1.42,v[2]]) for v in V]
    if me=="khepri" and name.startswith("feeler"):V=[np.array([v[0]*1.1,2.9-(v[1]+.3)*.9+.9,v[2]+.35]) for v in V]   # up from the brow
    if me=="quetzalcoatl" and name.startswith("bill"):V=[np.array([v[0]*.95,v[1]-.1,-1.3+(v[2]+1.8)*.72]) for v in V]   # out of the face itself, short enough to see past
    if me=="fafnir" and name=="helm":V=[np.array([v[0]*.9,v[1],-.1+(v[2]+.1)*.9]) for v in V]   # inside its golden band
    if me=="fafnir" and name=="jaw":V=[v+[0,.34,.1] for v in V]   # closed, or nearly
    if me=="baba_yaga" and name=="nose":V=[np.array([v[0]*.85,.1+(v[1]+.3)*.56,-1.5+(v[2]+1.6)*.62]) for v in V]   # long, but below the eyes
    if me=="baba_yaga" and name.startswith("tuft"):V=[v+[.45*np.sign(v[0]),0,.45] for v in V]   # hair beside the face
    if me=="morana" and name.startswith("cheek"):   # small, and below the eyes
        c=sum(V)/len(V);s=np.sign(c[0]);V=[c+(v-c)*[.62,.5,.7]+[.12*s,-.42,.1] for v in V]
    if me=="hephaestus" and name=="strap":V=[v+[0,0,.9] for v in V]   # under the apron and the beard, or it cuts them in two
    if me=="hephaestus" and name=="moustache":V=[v*[1.05,1.25,1]+[0,-.5,-.28] for v in V]   # on the beard, not over the mouth
    elif name in ("beard","moustache") and me in "hades heimdall hephaestus hou_yi poseidon thor zeus zurvan".split():   # below the eyes
        V=[np.array([v[0],min(v[1],.45 if name=="beard" else .6),v[2]]) for v in V]
    if me=="hecate" and name=="mantle":V=[v*[1,1,.62 if v[2]>0 else 1] for v in V]   # in under the hair that hangs over it
    if me=="eitri" and name in ("beard","moustache","beard_ring","clasp"):   # the beard hangs from the jaw, the moustache from under the nose: both eyes over them
        V=[np.array([v[0]*(.86 if name=="moustache" else 1),min(v[1],.5) if name=="beard" else v[1]-.35 if name=="moustache" else v[1],v[2]+.55]) for v in V]
    if me=="morana" and name=="overskirt":lo=min(v[1] for v in V);hi=max(v[1] for v in V);V=[v*[1.08+.16*(hi-v[1])/(hi-lo),1,1.08+.16*(hi-v[1])/(hi-lo)] for v in V]   # over the straw all the way round
    if (me,name) in (("heimdall","skirt"),("hun_batz","loincloth"),("wukong","skirt"),("loki","tunic"),("thor","tunic"),("camazotz","loincloth"),("hephaestus","tunic")):lo=min(v[1] for v in V);hi=max(v[1] for v in V);V=[v*[1.04+.12*(hi-v[1])/(hi-lo),1,1.04+.24*(hi-v[1])/(hi-lo)] for v in V]
    if (me,name) in (("heimdall","tabard"),("hun_batz","loin_flap"),("wukong","skirt_flap"),("camazotz","loin_flap")):V=[v+[0,0,-.7 if me=="wukong" else -.4] for v in V]
    if me in ("polyphemus","heimdall","tuer_shen","hun_batz","wukong","loki","thor","camazotz","hephaestus") and name.startswith(("leg_","greave_")):lo=min(v[1] for v in V);hi=max(v[1] for v in V);V=[v*[1-.12*(v[1]-lo)/(hi-lo),1,1-.38*(v[1]-lo)/(hi-lo)] for v in V]   # stays under the kilt
    if (me,name) in (("heimdall","cape"),("patroclus","cloak")):lo=min(v[1] for v in V);hi=max(v[1] for v in V);V=[v+[0,0,.55*(hi-v[1])/(hi-lo)] for v in V]   # falls clear of the belt and the kilt
    if me=="xiuhtecuhtli" and name=="crown":   # the steps of the box model become one slope up to the point
        for v in V:
            for x,y,X,Y in ((1.5,3.3,1.9,3.8),(.8,4.3,1.15,4.75)):
                if abs(abs(v[0])-x)<.08 and abs(v[1]-y)<.08:v[0],v[1]=math.copysign(X,v[0]),Y
    if me=="thor" and name.startswith("glove"):c=sum(V)/len(V);V=[c+(v-c)*[1.24,1,1.24] for v in V]   # iron over the hand, not in it
    if me=="patroclus" and name=="hair":c=sum(V)/len(V);V=[c+(v-c)*[.93,1.,.95]+[0,.1,0] for v in V]
    if me=="patroclus" and name.startswith("curl_"):   # a head of curls, and not a loaf with buns on it
        c=sum(V)/len(V);V=[c+(v-c)*1.24+np.array([c[0]*.02,-.32,-.12 if c[2]<0 else 0]) for v in V]
    if me=="set" and name=="snout":lo=min(v[2] for v in V);hi=max(v[2] for v in V);V=[v*[.86,1,1]+[0,1.35*((hi-v[2])/(hi-lo))**1.3,0] for v in V]   # long and curved, but held up: he is no elephant
    if me=="quetzalcoatl" and name in("bill_up","bill_low"):lo=min(v[2] for v in V);hi=max(v[2] for v in V);V=[v*[1-.45*(hi-v[2])/(hi-lo),1,1]+[0,(-.12 if name=="bill_up" else .3)*(hi-v[2])/(hi-lo),0] for v in V]   # a duck's bill that is nearly shut
    if me=="patroclus" and name=="cowl":c=sum(V)/len(V);V=[c+(v-c)*[1.0,.78,1.06]-[0,.34,0] for v in V]   # low enough to leave him a chin
    if me=="achilles" and name.startswith("spaulder"):c=sum(V)/len(V);V=[c+(v-c)*[1.12,1.25,1.3]+[0,.25,0] for v in V]
    if me=="patroclus" and name=="brooch":V=[v-[0,.42,.12] for v in V]
    if me=="loki" and name=="fur":V=[v*[1,1,1.12]-[0,.3,.1] for v in V]   # off the mouth
    if me=="raijin" and name=="brow":V=[np.array([v[0],1.9+(v[1]-1.9)*.6-.25,v[2]]) for v in V]   # over the eyes, not up in the hair
    if me in LAYERED:   # players see champions from behind: the inner layers of a wing come out on both faces of it
        k=re.match(r"(?:wing_(?:right|left)_|)(back|mid|near|heart|mark|spot2?)(?:_right|_left|)$",name)
        if k and not (k[1]=="back" and me!="itzpapalotl"):
            out={"back":1.05,"mid":1.1,"near":1.4,"heart":1.4,"mark":1.35}.get(k[1],1.5);z1=max(v[2] for v in V);V=[np.array([v[0],v[1],out if v[2]>z1-.1 else v[2]]) for v in V]
    return [v/16 for v in V]
def twins(boxes):   # a horn whose sides were read wrongly is given the sides of the one across from it
    by={n.get("name"):k for k,(n,*_) in enumerate(boxes)}
    for a,k in by.items():
        if "right" not in a or a.replace("right","left") not in by:continue
        q=by[a.replace("right","left")];A,B=boxes[k],boxes[q]
        if len(A[2])!=len(B[2]) or len(A[3])==len(B[3]):continue
        bad,good=(A,B) if len(A[3])>len(B[3]) else (B,A);P=np.array(bad[2]);to=[int(np.argmin(((P-np.array(v)*[-1,1,1])**2).sum(1))) for v in good[2]]
        if len(set(to))<len(to):continue
        bad[3][:]=[([to[i] for i in reversed(f)],list(reversed(u))) for f,u in good[3]];print("  sides of",a,"taken from its twin")
INWARD={"eitri":.84}   # arms that hang too far from a round body
STRIP=8           # rows added under the paint for the eyes: dark, white, spark, iris, pupil
def irises():     # each champion's own colour, for their eyes
    t=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"../../scripts/heroes.gd")).read();o={}
    for m in re.finditer(r'^\t"(\w+)": \{.*?"color": Color\(([^)]*)\)',t,re.M|re.S):
        q=m[2]
        if m[1] in o:continue
        c=[int(q.strip('"#')[k:k+2],16)/255 for k in(0,2,4)] if '"' in q else [float(x) for x in q.split(",")[:3]]
        o[m[1]]=np.array(c)
    o.update({k:np.array(v) for k,v in EYES.items()});return o
EYES={"dionysus":(.6,.32,.72),"caeneus":(.2,.72,.8),"hermaphroditus":(.25,.55,.95),"antinous":(.42,.28,.2),"ganymede":(.35,.6,.42),"zephyrus":(.25,.72,.55),"gilgamesh":(.55,.34,.16),"enkidu":(.5,.72,.25),"asushunamir":(.85,.3,.65),"cu_chulainn":(.35,.62,.55),"riastrad":(1.,.85,.3),"guinevere":(.42,.62,.4),"arthur":(.3,.52,.85),"galahad":(.35,.6,.9),"bastet":(1.,.8,.25),"lakapati":(.62,.4,.2),"merlin":(.35,.6,1.)}   # where the champion's own colour would be an odd one for eyes
def lands():
    t=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"../../scripts/heroes.gd")).read();return {m[2]:m[1] for m in re.finditer(r'"from": "([^"]*)".*?"model": "(\w+)"',t)}
def eyes(F0,V,im):   # the two dark dots painted on a head: painted over, and given back as round eyes that follow the face
    w,h=im.size;a=np.array(im.convert("RGB")).astype(int);best=None
    for f,u in F0:
        q=np.array([V[k] for k in f]);n=np.cross(q[1]-q[0],q[2]-q[1])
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
PLACE={"tiresias":None,"tuer_shen":(.05,.134),"itzpapalotl":(.041,.097),"horus":(.066,.128,42),"thoth":(.05,.13,42),"ra":(.066,.128,42),"charon":None}   # eyes that a snout, a beak or a smile would cover sit beside or above it; Charon has only the two lights under his hood
PAINTLESS={"bastet":(.046,.112,16),"ek_chuah":(.042,.108),"quetzalcoatl":(.062,.122,34),"set":(.058,.15,38),"camazotz":(.052,.125,12)}   # heads whose box had beads for eyes: they get eyes like everybody else
OWN={"asag":("head_m",((-.028,.094),(.066,.094)),.046,.052,0),"polyphemus":("head_m",((0,.119),),.115,.13,0),"dullahan":("own_head_m",((-.043,-.238),(.03,-.238)),.034,.05,0)}   # which part, where, how wide and tall, how far out: one great eye, a head carried under the arm
BEAST={"fafnir":(.061,.178,60),"tiamat":(.061,.318,60)}   # dragons: one on each side of the long skull
MASKED={"hun_batz":(.048,.118),"wukong":(.044,.115),"khepri":(.05,.118)}   # a face laid over the head hides the painted dots: where the eyes go on it
def lids(at,px,tall,front,H,soft=False,skull=False):   # points, normals, paint and triangles of both eyes, layer over layer
    P=[];N=[];T=[];I=[];mid=sum(e[0] for e in at)/2
    def z(x,y):
        d=((front[:,:2]-[x,y])**2).sum(1);k=np.argsort(d)[:5];w=1/(d[k]+1e-8);return (front[k,2]*w).sum()/w.sum()
    for x,y,*turn in at:
        s=1 if x>mid else -1;tn=math.radians(turn[0]) if turn else 0;z0=z(x,y) if turn else 0
        for slot,wide,high,dx,dy,out in[(0,1.12,.84,.02,.08 if soft else .06,.0),(1,1.0,.72,0,-.02,.05),(3,.82,.72,-.03,-.02,.1),(4,.44,.46,-.03,-.02,.15),(2,.17,.15,.07,.13,.2)]:
            if skull and slot==0:wide,high,dx,dy=1.62,1.3,.04,0   # deep sockets
            cx=x+(dx if slot==2 else dx*s)*px;cy=y+dy*tall;b=len(P);u=((slot+.5)/8,(H+STRIP*.5)/(H+STRIP));rings=[(0,1),(1,16)] if slot>1 else [(0,1),(.6,16),(1,16)]
            for rr,n in rings:
                for k in range(n):
                    t=2*math.pi*k/16;vx=cx+math.cos(t)*rr*wide*px/2;vy=cy+math.sin(t)*rr*high*tall/2;up=px*(.08+out*2.6+.1*(1-rr*rr))*(.55 if tn>.9 else 1);P.append((x+math.cos(tn)*(vx-x)+s*math.sin(tn)*(up+.12*px),vy,z0+s*math.sin(tn)*(vx-x)-math.cos(tn)*(up+.12*px)) if turn else (vx,vy,z(vx,vy)-up));N.append((math.cos(t)*rr*.45+s*math.tan(tn),math.sin(t)*rr*.45,-1));T.append(u)
            for k in range(16):
                I+=[b,b+1+(k+1)%16,b+1+k]
                if len(rings)>2:I+=[b+1+k,b+1+(k+1)%16,b+17+(k+1)%16,b+1+k,b+17+(k+1)%16,b+17+k]
    N=np.array(N);return np.array(P),N/np.linalg.norm(N,axis=1)[:,None],T,I
SKULL=["ah_puch"]
NOMOUTH="bastet ah_puch dullahan asag baba_yaga camazotz charon hecate horus hun_batz khepri polyphemus quetzalcoatl ra set thoth tiamat tuer_shen wukong xiuhtecuhtli fafnir dummy".split()   # a beak, a mask, a snout or a mouth of their own
NOBROW="bastet achilles mephisto raijin polyphemus asag ah_puch camazotz charon horus hun_batz khepri quetzalcoatl ra set thoth tiamat tuer_shen wukong fafnir dummy itzpapalotl".split()
def features(at,px,tall,front,H,who,soft):   # eyebrows and a small mouth, drawn on the one simple face that everybody shares; the brows are each champion's own
    P=[];N=[];T=[];I=[];mid=sum(e[0] for e in at)/2;ey=sum(e[1] for e in at)/len(at);low=front[:,1].min();v=zlib.crc32(who.encode());thick=(.13 if soft else .19)+.05*(v%5)/4;tilt=(-.1-.12*(v//5%4)/3) if soft else .06+.18*(v//5%5)/4;arch=.12+.16*(v//25%4)/3
    def z(x,y):
        d=((front[:,:2]-[x,y])**2).sum(1);k=np.argsort(d)[:5];w=1/(d[k]+1e-8);return (front[k,2]*w).sum()/w.sum()
    def stroke(pts,wide,slot):   # a ribbon with round ends that lies on the face
        b=len(P);n=len(pts);u=((slot+.5)/8,(H+STRIP*.5)/(H+STRIP))
        for k,(x,y) in enumerate(pts):
            a=np.array(pts[max(k-1,0)]);c=np.array(pts[min(k+1,n-1)]);g=c-a;g=g/(np.linalg.norm(g)+1e-9);m=np.array([-g[1],g[0]])*wide(k/(n-1))
            for q,up in((1,.05),(0,.14),(-1,.05)):P.append((x+m[0]*q,y+m[1]*q,min(z(x+m[0]*q,y+m[1]*q),z(x,y))-(up+(.3 if slot==6 else 0))*px));N.append((m[0]*q*.5/(abs(wide(.5))+1e-9),m[1]*q*.5/(abs(wide(.5))+1e-9),-1));T.append(u)
        for k in range(n-1):
            for q in(0,1):
                i=b+k*3+q;I.extend([i+3,i+1,i,i+3,i+4,i+1])
    if who not in NOBROW:
        for x,y,*_ in at:
            s=1 if x>mid else -1;stroke([(x+s*(t-.42)*1.5*px,y+tall*(.58+tilt*(t-.4)+arch*math.sin(math.pi*t))) for t in np.linspace(0,1,9)],lambda t:tall*thick*.5*(.35+.65*math.sin(math.pi*min(1,.25+t*.75))),5)
    if who in SKULL:   # a hollow nose, and teeth with nothing over them
        for s in(-1,1):stroke([(mid+s*(.1+.12*t)*px,ey-tall*(.52+.42*t)) for t in np.linspace(0,1,5)],lambda t:tall*(.05+.08*t),0)
        y=ey-(ey-low)*.68;stroke([(mid+t*px*1.05,y+tall*.1*t*t) for t in np.linspace(-1,1,9)],lambda t:tall*.05,0)
        for t in np.linspace(-.8,.8,5):stroke([(mid+t*px*1.05,y+tall*(.1*t*t+u)) for u in np.linspace(-.24,.24,4)],lambda q:tall*.04,0)
    if who not in NOMOUTH:
        y=ey-(ey-low)*.52;w=.34*px*(1 if soft else 1.15);bend=.1 if soft else .03+.03*(v//100%3)   # one small mouth; a wide one makes a muzzle of the face
        stroke([(mid+t*w,y+tall*bend*t*t) for t in np.linspace(-1,1,9)],lambda t:tall*.058*(.45+.55*math.sin(math.pi*t)),6)
    if not P:return None
    N=np.array(N);return np.array(P),N/np.linalg.norm(N,axis=1)[:,None],T,I
def sides(F,size):   # where on the sheet each side of a box is painted
    out=set()
    for _,u in F:
        u=np.array(u)*size;x0,y0=np.floor(u.min(0)+.02).astype(int);x1,y1=np.ceil(u.max(0)-.02).astype(int)
        if x1>x0 and y1>y0:out.add((max(y0,0),y1,max(x0,0),x1))
    return out
BALL=re.compile(r"^(orb|glow_\d|abdomen|eye_\d|mark_\d+|bead|dawn|stick(_2)?_knob|topknot|curl_\d+|bun(_right|_left)?|tassel|blossom_heart|rabbit|rabbit_head|lamb|lamb_tuft|discus_hub|lantern|lamp|globe|pearl|knot_\d+|eye_(right|left))$")
DISC=re.compile(r"^(sun|owl_eye_(right|left)|mark|ring_(right|left)|moon|last_sun|halo|drum_\d+|skin_\d+|conch|goggle_(right|left)|lens_(right|left)|eye|pupil|discus|spool|spool_rim_\d|spot\d?_(right|left)|ear_shell_(right|left)|disc|disc_rim)$")
SOFTEN=.6
ROUND=re.compile(r"^(headdress|hatband|cap_band|bun_band|circlet|band|red_crown|wreath|hat_band|helm_band|crown|tumpline)$")   # worn round the head
def barrel(V,ball=0.):   # any lump: round from above, and by `ball` round from the side as well
    lo,hi=V.min(0),V.max(0);c=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-6);p=(V-c)/h;q=p[:,[0,2]];r=np.maximum(np.linalg.norm(q,axis=1),1e-6);p=p.copy();p[:,[0,2]]=q*(np.abs(q).max(1)/r)[:,None]
    n=np.maximum(np.linalg.norm(p,axis=1),1e-6);return c+h*(p*(1-ball)+p/n[:,None]*np.abs(p).max(1)[:,None]*ball)
def wheel(V,axes=(1,2),full=1.):   # what goes round something is a circle, not eight-sided; axes: the plane it lies in, full: how far to go
    k=list(axes);m=((V.min(0)+V.max(0))/2)[k];h=((V.max(0)-V.min(0))/2)[k];q=(V[:,k]-m)/h;r=np.maximum(np.linalg.norm(q,axis=1),1e-6);H=np.linspace(-np.pi,np.pi,97)[:-1];on=q@np.array([np.cos(H),np.sin(H)]);R=on.max(0);to=(on/R).max(1)/r;V=V.copy();V[:,k]=m+h*q*(1+(to-1)*full)[:,None];return V
def adder(V):   # a snake for a lock of hair: thin behind the head, a wide head, a blunt nose
    n=np.linalg.norm(V,axis=1);tip=V[n>n.max()*.86].mean(0);root=V[n<n.min()*1.25].mean(0);u=tip-root;L=np.linalg.norm(u);u=u/L;t=np.clip((V-root)@u/L,0,1.2);out=V-root-((V-root)@u)[:,None]*u
    k=np.interp(t,[0,.35,.58,.8,.95,1.1],[1,.88,.72,1.22,1.0,.62]);return root+((V-root)@u)[:,None]*u+out*k[:,None]
HANG=re.compile(r"^(flap|loin_flap|apron|tabard|kilt_flap|panel|skirt_front|robe_front|gown_front|fold_[12]|pelt_flap|skirt_flap|sash|sash_tail|sash_end)$")
def hang(V,P0,clear=0.):   # a cloth hanging down the front: thin, as wide as it was cut, with two folds and a hem that swings out; smoothing alone makes a tongue of it
    V=np.array(V)*16;P0=np.array(P0)*16;lo,hi=P0.min(0),P0.max(0)
    if hi[1]-lo[1]<2.5 or hi[2]>0:return V/16
    c=(lo[0]+hi[0])/2;ys=np.unique(P0[:,1].round(2));cut=np.interp(V[:,1],ys,[np.abs(P0[np.abs(P0[:,1]-y)<.02,0]-c).max() for y in ys]);t=(V[:,1]-lo[1])/(hi[1]-lo[1])
    front=np.interp(V[:,1],ys,[P0[np.abs(P0[:,1]-y)<.02,2].min() for y in ys])   # the line it was cut along: some follow a wide skirt
    b=np.clip((t*22).astype(int),0,21);at=np.array([np.abs(V[b==k,0]-c).max() if (b==k).any() else np.nan for k in range(22)]);ok=~np.isnan(at);now=np.interp(t*22-.5,np.arange(22)[ok],at[ok])
    x=np.clip((V[:,0]-c)/np.maximum(now,.3*cut.max()),-1,1);V[:,0]=c+x*np.maximum(cut,.12*cut.max())*(.9+.18*(1-t))
    near,deep=(np.array([f(V[b==k,2]) if (b==k).any() else 0. for k in range(22)])[b] for f in(np.min,np.max));d=np.clip((V[:,2]-near)/np.maximum(deep-near,.15),0,1);V[:,2]=front+.1-clear*(.3+.7*(1-t))+d*.24+.24*x**2*(1-clear)-(1-t)*.17*np.cos(x*np.pi*1.5)-.22*np.clip(1-t,0,1)**2;return V/16
def bunch(V):   # a bunch of grapes: narrow at the foot, a grape at every knob
    V=barrel(V,.8);lo,hi=V.min(0),V.max(0);c=(lo+hi)/2;h=(hi-lo)/2;p=(V-c)/h;p[:,[0,2]]*=(.72+.28*np.clip(p[:,1]+.6,0,1))[:,None]
    n=p/np.maximum(np.linalg.norm(p,axis=1),1e-6)[:,None];G=[];rows=((-.95,1),(-.55,5),(-.05,7),(.45,6),(.88,3))
    for j,(y,m) in enumerate(rows):
        for i in range(m):a=2*math.pi*(i+.5*(j%2))/m;w=math.sqrt(1-y*y);G.append((w*math.cos(a),y,w*math.sin(a)))
    near=np.arccos(np.clip(n@np.array(G).T,-1,1)).min(1);return c+h*p*(.86+.3*np.sqrt(np.clip(1-(near/.5)**2,0,1)))[:,None]
def round_(name,V,P0):   # what is round in life: suns, drums and goggles become discs, beads and lamps balls
    lo,hi=V.min(0),V.max(0);c=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-6);p=(V-c)/h
    if BALL.match(name):return c+h*p/np.maximum(np.linalg.norm(p,axis=1),1e-6)[:,None]
    if name.startswith("coil_"):   # a snake's own body: round from above, and thickest half way up
        q=p[:,[0,2]];r=np.linalg.norm(q,axis=1);most=np.maximum(np.maximum(np.abs(q[:,0]),np.abs(q[:,1]))/np.maximum(r,1e-6),1e-6);p=p.copy();p[:,[0,2]]=q*most[:,None]*np.where(r>.5,np.sqrt(np.maximum(1-(.72*p[:,1])**2,.1))/np.maximum(np.sqrt(np.maximum(1-(.72*p[:,1])**2,.1)).max(),1e-6),1)[:,None];return c+h*p
    if DISC.match(name):
        t=2 if name.startswith("spot") else int(np.argmin(h));k=[i for i in range(3) if i!=t];q=p[:,k];r=np.linalg.norm(q,axis=1);a=np.arctan2(q[:,1],q[:,0]);n=24;bins=((a+np.pi)/(2*np.pi)*n).astype(int)%n;top=np.zeros(n);np.maximum.at(top,bins,r);u=(a+np.pi)/(2*np.pi)*n-.5;i=np.floor(u).astype(int);f=u-i
        far=np.maximum(top[i%n]*(1-f)+top[(i+1)%n]*f,1e-6);p=p.copy();s=np.minimum(r/far,1.);s=np.where(s>.94,1.,s);p[:,k]=q*(s/np.maximum(r,1e-6))[:,None]
        if h[k].min()>.12:p[:,t]=np.sign(p[:,t])*np.minimum(np.abs(p[:,t]),1)**.5*(.5+.5*np.sqrt(np.maximum(1-s**4,0)))   # the large ones are gently domed, so that no crease shows at the rim
        return c+h*p
    if len(P0)<=8 and min(h[0],h[2])>.034 and max(h[0],h[2])<2.3*min(h[0],h[2]):   # bodies, limbs, heads and what goes round them: seen from above, half way from a box to a barrel
        q=p[:,[0,2]];r=np.linalg.norm(q,axis=1);a=np.arctan2(q[:,1],q[:,0]);m=r>1e-4;most=np.ones(len(p));bins=((a+np.pi)/(2*np.pi)*36).astype(int)%36;top=np.zeros(36);np.maximum.at(top,bins,r);top=np.maximum(top,1.0)
        t=(a+np.pi)/(2*np.pi)*36-.5;i=np.floor(t).astype(int);f=t-i;most=top[i%36]*(1-f)+top[(i+1)%36]*f;k=1-SOFTEN*(1-1/most);p=p.copy();p[:,0]*=k;p[:,2]*=k;return c+h*p
    return V
BEARD={"caeneus":1.4,"gilgamesh":1.45,"enkidu":1.5,"arthur":1.45,"gawain":1.6,"merlin":1.5,"barbatos":1.45,"charon":1.3,"eitri":2.0,"hades":2.1,"heimdall":1.45,"hephaestus":1.62,"poseidon":2.1,"thor":1.62,"zurvan":1.7}   # how far round the jaw a beard reaches, in old pixels
def beard(V,far):   # a slab before the chin becomes hair that grows from ear to ear, leaves the mouth free and is fullest in the middle
    V=V*16;lo,hi=V.min(0),V.max(0);half=max(abs(lo[0]),abs(hi[0]));u=V[:,0]/half;t=np.clip((V[:,1]-lo[1])/(hi[1]-lo[1]),0,1);up=np.clip((t-.45)/.55,0,1);up=up*up*(3-2*up)
    V[:,0]*=1+(far/half-1)*up
    V[:,1]+=up*(1.25*np.abs(u)**2.6-.12)
    V[:,2]+=up*1.25*np.abs(u)**2.4-(1-u*u)*np.sin(np.pi*t)*.32
    return V/16
DOME={"achilles":("helmet",1.75),"hades":("helm",3.1),"fafnir":("helm",3.6)}   # a helmet that was a box: from this height up, in old pixels, it closes over the skull
def dome(V,y0):
    V=V*16;hi=V[:,1].max();mid=(V.min(0)+V.max(0))/2;up=np.clip((V[:,1]-y0)/(hi-y0),0,1);x=(V[:,0]-mid[0])/np.abs(V[:,0]-mid[0]).max();z=(V[:,2]-mid[2])/np.abs(V[:,2]-mid[2]).max()
    r=np.maximum(np.hypot(x,z),1e-6);square=np.maximum(np.abs(x),np.abs(z))/r;k=1+(square*1.04-1)*np.clip(up*2.2,0,1)   # square below, round above
    wide=np.sqrt(np.clip(1-(up*.93)**2.6,0,1));over=np.maximum(np.abs(x),np.abs(z));lid=np.clip((over-.0),0,1)
    V[:,1]=np.where(up>.93,hi-(hi-y0)*.16*over**2,V[:,1]);shrink=np.where(up>.93,.62,np.maximum(wide,.62))
    V[:,0]=mid[0]+(V[:,0]-mid[0])*k*shrink;V[:,2]=mid[2]+(V[:,2]-mid[2])*k*shrink;return V/16
def bend(V,hub):   # a straight piece of a ring follows the circle around its hub
    q=V[:,:2]-hub;m=(V[:,:2].min(0)+V[:,:2].max(0))/2-hub;m=m/np.linalg.norm(m);r=np.linalg.norm(q,axis=1);far=q@m;turn=np.arccos(np.clip(far/np.maximum(r,1e-6),-1,1)).max();V=V.copy();V[:,:2]=hub+q/np.maximum(r,1e-6)[:,None]*(far/math.cos(turn*.6))[:,None];return V
def normals(V,F):
    Q=np.array([f for f,_ in F]);n=np.cross(V[Q[:,2]]-V[Q[:,0]],V[Q[:,3]]-V[Q[:,1]]);N=np.zeros_like(V)
    for c in range(4):np.add.at(N,Q[:,c],n)
    return N/(np.linalg.norm(N,axis=1)[:,None]+1e-12)
SKIN=re.compile(r"(torso|chest|cuirass|hips|neck_skin|neck|arm_(right|left)|leg_(right|left)|greave_(right|left))$")
WORN=re.compile(r"(cowl|collar|mail|cuirass|spaulder|pauldron|gaunt|glove|tunic|skirt|kilt|belt|cape|cloak|sash|robe|shawl|boot|bracer|band|cuff|vest|coat|mantle|wrap|fur|scarf|apron|girdle|dress|gown|ruff|yoke|obi)")
def tuck(parts,boxes):   # what is worn over something stays over it: skin and cloth that would come through the piece around them move in under it
    was=[np.array(b[2])+b[1] for b in boxes];m=.13/16;moved=0
    for i,(_,oa,A,_) in enumerate(parts):
        if not SKIN.match(boxes[i][4].name) or len(A)<20:continue
        lo,hi=was[i].min(0),was[i].max(0)
        for k,(_,ob,V,F) in list(enumerate(parts))*2:
            if k==i or not WORN.match(boxes[k][4].name) or boxes[i][4].name[:3]=='arm' and not re.match('cuff|gaunt|glove|bracer|spaulder|pauldron|sleeve',boxes[k][4].name):continue   # hands hang beside a gown, not under it
            l,h=was[k].min(0),was[k].max(0);e=.02/16
            if (lo[[0,2]]<l[[0,2]]-e).any() or (hi[[0,2]]>h[[0,2]]+e).any() or min(hi[1],h[1])-max(lo[1],l[1])<.5/16 or (h-l)[[0,2]].min()<1/16 or ((h-l)-(hi-lo))[[0,2]].min()<.05/16:continue
            n0=moved
            W=V+ob;N=normals(V,F);N[:,1]*=np.abs(N[:,1])>.7;a=A+oa;ix=np.where((a[:,1]>l[1]+.1/16)&(a[:,1]<h[1]-.1/16))[0]
            for c in range(0,len(ix),400):
                j=ix[c:c+400];d=((a[j][:,None]-W[None])**2).sum(-1).argmin(1);n=N[d];out=((a[j]-W[d])*n).sum(1);go_=(out>-m)&(out<1.1/16)&(np.abs(n[:,1])<=.7)
                A[j[go_]]-=(n*(out+m)[:,None])[go_];moved+=go_.sum()
            if moved>n0 and os.environ.get('WHY'):print('  ',boxes[i][4].name,'under',boxes[k][4].name,moved-n0,'of',len(A))
    return moved
def go(src,dst):
    j,B=read(src);par={}
    for i,n in enumerate(j["nodes"]):
        for c in n.get("children",[]):par[c]=i
    def where(i):
        o=np.zeros(3)
        while i is not None:o+=j["nodes"][i].get("translation",[0,0,0]);i=par.get(i)
        return o
    parts=[];tris=[];look={};faces=set();raw=Image.open(io.BytesIO(B[(v:=j["bufferViews"][j["images"][0]["bufferView"]]).get("byteOffset",0):v.get("byteOffset",0)+v["byteLength"]])).convert("RGBA");H=SHEET
    me=os.path.basename(src)[:-4];boxes=[];body={"me":me,"soft":me in SOFT,"slim":me in SLIM,"hem":paint.hem(lands().get(me,"")),"build":.62 if me in LIGHT else .8 if me in LEAN else 1.}
    if me=="ek_chuah":   # brown like the people who prayed to him. The old pictures have him painted black with a great red lip, which today is a cruel caricature
        q=np.array(raw).astype(float);d=(q[...,:3].max(-1)<78)&(np.ptp(q[...,:3],axis=-1)<20);q[d,:3]=np.clip(np.array([148,94,60])*(q[d,:3].mean(-1,keepdims=True)/46),0,255);raw=Image.fromarray(q.astype(np.uint8))
    for n in j["nodes"]:
        if n.get("name") in("arm_right","arm_left"):t=list(n["translation"]);t[0]*=INWARD.get(me,.88 if body["build"]<.7 else .94 if body["build"]<1 else 1);n["translation"]=t
        if n.get("name")=="weapon" and me in BARE:
            for c in n.get("children",[]):j["nodes"][c].pop("mesh",None)
    for i,n in enumerate(j["nodes"]):
        if n.get("name","")[:-2] in DROP.get(me,()):n.pop("mesh",None)
        if "mesh" not in n:continue
        o=where(i);p=j["meshes"][n["mesh"]]["primitives"][0];P=get(j,B,p["attributes"]["POSITION"]);I=get(j,B,p["indices"]).astype(int);V,F=polys(P,get(j,B,p["attributes"]["TEXCOORD_0"]),I);V=mend(me,n.get("name","")[:-2],V)
        faces.update(sides(F,raw.size));boxes.append((n,o,V,F,paint.Part(j["meshes"][n["mesh"]]["name"],V,len(boxes)*1.7,me)))
    twins(boxes)
    def dye(names,front=False):   # the colour most of the named part has
        for n,o,V,F,pt in boxes:
            if not re.match(names,n.get("name","")):continue
            c=[raw.getpixel((int(min(max(u[:,0].mean(),0),.999)*raw.size[0]),int(min(max(u[:,1].mean(),0),.999)*raw.size[1])))[:3] for f,u in((f,np.array(u)) for f,u in F) if not front or np.cross(np.subtract(V[f[1]],V[f[0]]),np.subtract(V[f[2]],V[f[1]]))[2]<0]
            if c:return np.median(np.array(c),0)/255
        return None
    skin=dye("head_m",True);locks=dye("(own_)?hair_m|fringe_m|beard_m")
    skin=np.array([.6,.42,.32]) if skin is None else skin;brow=skin*.42 if locks is None else locks*.62;lip=skin*np.array([.5,.36,.36])
    for n,o,V,F,pt in boxes:   # how broad the chest is and how far out the arms hang, in old pixels
        if n.get("name")=="torso_m":body["torso"]=np.abs(np.array(V)[:,0]).max()*16*(.8+.2*body["build"])
        if n.get("name")=="arm_right_m":body["reach"]=abs(o[0])*16;body["wide"]=np.ptp(np.array(V)[:,0])*8*body["build"]
    if "torso" in body and "reach" in body:body["in"]=float(np.clip(body["reach"]-body["wide"]-body["torso"]*.8+.45*body["wide"],0,1.5*body["wide"]))
    for n,o,V,F,pt in boxes:   # eyes first: they are read from the old paint, and painted out of it
        if n.get("name")=="head_m":
            look[n["mesh"]]=eyes(F,np.array(V),raw)
            if look[n["mesh"]]:body["face"]=look[n["mesh"]][0][0][1]*16
    im=calm(raw,faces);flat=np.array(im.convert("RGB")).astype(float)/255
    def mean(F,V,face):   # the colour most of a side has
        got=[]
        for f,u in F:
            q=np.array([V[a] for a in f]);m=np.cross(q[1]-q[0],q[2]-q[1])
            if face and m[2]>-.9*np.linalg.norm(m):continue
            for y0,y1,x0,x1 in sides([(f,u)],raw.size):got.append(flat[y0:y1,x0:x1].reshape(-1,3))
        if not got:return None
        got=np.concatenate(got);k,c=np.unique((got*16).astype(int),axis=0,return_counts=True);return got[((got*16).astype(int)==k[c.argmax()]).all(1)].mean(0)
    for n,o,V,F,pt in boxes:
        if pt.name=="head":body["skin"]=mean(F,V,True)
    for n,o,V,F,pt in boxes:
        if pt.name in("torso","chest") and body.get("skin") is not None:c=mean(F,V,True);body["bare"]=1. if c is not None and np.abs(c-body["skin"]).max()<.13 else 0.
    for n,o,V,F,pt in boxes:pt.main=mean(F,V,False)
    old=[(V,[(list(f),u) for f,u in F]) for _,_,V,F,_ in boxes];im=sheet([(pt,V,F) for _,_,V,F,pt in boxes],im,body)
    for (n,o,V,F,pt),was in zip(boxes,old):
        box=was;tris.append(np.array([[V[f[0]],V[f[m]],V[f[m+1]]] for f,_ in F for m in range(1,len(f)-1)])+o);S=firm(V,F,paint.FIRMS[pt.kind],pt.kind=="cloth");lo,hi=np.min(V,0),np.max(V,0);big=(hi-lo).max()
        many=LEVELS+1 if pt.kind in("cloth","hair","stone") and big>.4 and len(F)<=10 else LEVELS if big>.3 else 2
        for _ in range(many):V,F,S=smooth(V,F,S)
        V=np.array(V);l2,h2=V.min(0),V.max(0);V=(V-(l2+h2)/2)*np.where(h2-l2>1e-6,((hi-lo)*.985)/np.maximum(h2-l2,1e-6),1)+(lo+hi)/2;V=round_(pt.name,V,box[0])
        if me=="dullahan" and pt.name=="neck_ring":V=wheel(V,(0,2))
        if me=="xiuhtecuhtli" and pt.name in("ear_right","ear_left"):V=wheel(V)   # round plugs of turquoise
        if ROUND.match(pt.name) and me!='pythia' and max(hi[0]-lo[0],hi[2]-lo[2])>.15:V=wheel(V,(0,2),.7);k=1.03 if me in('horus','barbatos','ek_chuah','ah_puch') else 1.09;V=V*[k,1,k]   # and clear of the hair
        if me=="eitri" and pt.name in ("bellows","fold_1","bellows_back"):V=wheel(V,(0,1),.6)
        if me=="raijin" and pt.name.startswith("drum_"):V=wheel(V,(0,1))
        if me=="thor" and pt.name.startswith("glove"):V=barrel(V,.35);c=(V.min(0)+V.max(0))/2;V=c+(V-c)*[1.14,1.08,1.14]
        if me in ('polyphemus','ah_puch','camazotz','quetzalcoatl','tuer_shen') and pt.name in ('head','skull'):W=barrel(V,.35);V=V+(W-V)*np.clip((V[:,2:]-V[:,2].mean())/(V[:,2].max()-V[:,2].mean()),0,1)**.5   # the back of it; the face stays
        if CASK.match(pt.name) and len(box[0])>8:V=barrel(V,.2);c=(V.min(0)+V.max(0))/2;V=c+(V-c)*[1.1,1,1.1]   # and clear of the wrist inside it
        if HANG.match(pt.name):V=hang(V,box[0],.5 if me in('hecate','chang_e','calliope','hephaestus','horus','khepri') else 0.)   # a gown has folds of its own to stay clear of
        if me=="medusa" and pt.name.startswith("snake"):V=adder(V);z=paint.SNAKE_AT[int(pt.name[-1])-1][2]/16;V[:,2]-=np.clip((z-V[:,2])*16/.6,0,1.2)*.5/16   # and a snout
        if me=="ek_chuah" and pt.name=="knot":V=barrel(V,.75);c=(V.min(0)+V.max(0))/2;V=c+(V-c)*[1.05,.85,1.05]-[0,.012,-.02]   # hair tied up, not a hat
        if me=="ek_chuah" and re.match(r"tail_\d$",pt.name):V=round_("orb",V,box[0])
        if me=="achilles" and pt.name=="shield":V=wheel(V)
        if me=="geshtinanna" and pt.name.startswith("cluster"):V=bunch(V)
        if me=="zurvan" and re.match(r"(ring|hoop)_\d",pt.name):
            mids=np.array([(np.min(v,0)+np.max(v,0))[:2]/2+at[:2] for _,at,v,_,x in boxes if x.name.split("_")[0]==pt.name.split("_")[0]]);V=bend(V,(mids.min(0)+mids.max(0))/2-o[:2])
        if pt.name=="beard" and me in BEARD:V=beard(V,BEARD[me])
        if me in DOME and pt.name==DOME[me][0]:V=dome(V,DOME[me][1])
        if re.match(r"(spaulder|pauldron)_(right|left)$",pt.name) or me=="asag" and pt.name=="hill":y=V[:,1]*16;V=dome(V,y.min()+(y.max()-y.min())*.12)   # plate over a shoulder is a cap, not a box
        body["at"]=np.array(o)*16;V=pt.shape(V,normals(V,F),body);parts.append((n["mesh"],o,V,F))
        if n.get("name")=="head_m" and look.get(n["mesh"]):look[n["mesh"]]=(*look[n["mesh"]][:3],V[V[:,2]<V[:,2].mean()])
        if n.get("name")=="head_m" and me in PLACE and look[n["mesh"]]:x,y,*turn=PLACE[me] or (0,0);look[n["mesh"]]=PLACE[me] and ([(-x,y,*turn),(x,y,*turn)],*look[n["mesh"]][1:])   # a third number turns them outward, round the side of a narrow head
        if n.get("name")=="head_m" and me in PAINTLESS:x,y,*turn=PAINTLESS[me];look[n["mesh"]]=[(-x,y,*turn),(x,y,*turn)],.033,.05,V[V[:,2]<V[:,2].mean()]
        if me in OWN and n.get("name")==OWN[me][0]:_,at,px,tall,off=OWN[me];look[n["mesh"]]=list(at),px,tall,V[V[:,2]<V[:,2].mean()]-[0,0,off]
        if n.get("name")=="skull_m" and me in BEAST:x,y,turn=BEAST[me];look[n["mesh"]]=[(-x,y,turn),(x,y,turn)],.036,.055,V[V[:,2]<V[:,2].mean()]
        if n.get("name")=="face_m" and me in MASKED:x,y=MASKED[me];look[n["mesh"]]=[(-x,y),(x,y)],.033,.05,V[V[:,2]<V[:,2].mean()]
    tuck(parts,boxes)
    tris=np.concatenate(tris);top=tris[...,1].max();far=top*.2;new=bytearray();views=[];acc=[]
    full=Image.new("RGBA",(im.size[0],H+STRIP));full.paste(im);c=irises().get(os.path.basename(src)[:-4],np.array([.4,.3,.25]));c=(c/max(c.max(),.01))**1.7*.62*.85+np.array([.36,.24,.19])*.15
    for k,q in enumerate([(.27,.16,.16),(.86,.83,.8),(1,1,1),c,(.13,.09,.11),brow,lip]):full.paste(tuple(int(x*255) for x in q)+(255,),(k*full.size[0]//8,H,(k+1)*full.size[0]//8,H+STRIP))
    im=full
    def add(a,ty,ct,mm=False):
        while len(new)%4:new.append(0)
        d=a.tobytes();views.append({"buffer":0,"byteOffset":len(new),"byteLength":len(d)});new.extend(d);x={"bufferView":len(views)-1,"componentType":ct,"count":len(a),"type":ty}
        if mm:x["min"],x["max"]=a.min(0).tolist(),a.max(0).tolist()
        if ct==5121:x["normalized"]=True
        acc.append(x);return len(acc)-1
    for k,o,V,F in parts:
        Q=np.array([f for f,_ in F]);N=normals(V,F);W=V+o;ao=shade(W,N,tris,far)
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
            p2,n2,t2,i2=lids(*look[k],H,me in SOFT,me in SKULL);idx+=[x+len(PP) for x in i2];PP=np.concatenate([PP,p2]);NN=np.concatenate([NN,n2]);uv+=t2;CC=np.concatenate([CC,np.ones((len(p2),4))])
            more=features(*look[k],H,me,me in SOFT)
            if more:p2,n2,t2,i2=more;idx+=[x+len(PP) for x in i2];PP=np.concatenate([PP,p2]);NN=np.concatenate([NN,n2]);uv+=t2;CC=np.concatenate([CC,np.ones((len(p2),4))])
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
    kept=sorted({n["mesh"] for n in j["nodes"] if "mesh" in n});j["meshes"]=[j["meshes"][k] for k in kept]   # what nobody carries any more goes
    for n in j["nodes"]:
        if "mesh" in n:n["mesh"]=kept.index(n["mesh"])
    t=json.dumps(j).encode();t+=b" "*(-len(t)%4);open(dst,"wb").write(struct.pack("<III",0x46546C67,2,28+len(t)+len(new))+struct.pack("<II",len(t),0x4E4F534A)+t+struct.pack("<II",len(new),0x004E4942)+bytes(new))
    print(os.path.basename(dst),sum(len(x[3]) for x in parts)*2,"triangles",len(new)//1024,"KB")
if __name__=="__main__":
    from multiprocessing import Pool
    os.makedirs(sys.argv[1],exist_ok=True)
    with Pool(4) as p:p.starmap(go,[(m,os.path.join(sys.argv[1],os.path.basename(m))) for m in sys.argv[2:]])
