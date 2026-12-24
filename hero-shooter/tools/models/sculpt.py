"""Smooth, rounded fighters. A figure is a list of soft shapes (balls, limbs, rounded boxes, shells) that melt into each
other; this file turns them into meshes with soft shading in their colours. The skeleton and the clips come from the .glb
that units_heroes.py makes, so every animation still fits.
  python3 tools/models/smooth.py NAMES      (the figures themselves live in smooth_*.py)
Units: 16 to the metre before the game scales them. The face looks along -Z and the right hand is at +X."""
import json,struct,math,numpy as np
A=lambda *v:np.array(v,float)
length=lambda q:np.sqrt((q*q).sum(-1))
# ---------- shapes: each returns a distance for many points at once ----------
def rot(rx=0,ry=0,rz=0):
    a,b,c=(math.radians(v) for v in(rx,ry,rz))
    X=A([1,0,0],[0,math.cos(a),-math.sin(a)],[0,math.sin(a),math.cos(a)]);Y=A([math.cos(b),0,math.sin(b)],[0,1,0],[-math.sin(b),0,math.cos(b)]);Z=A([math.cos(c),-math.sin(c),0],[math.sin(c),math.cos(c),0],[0,0,1])
    return Z@Y@X
class Sh:
    """a distance and the box it lives in"""
    def __init__(s,f,lo,hi):s.f=f;s.lo=np.array(lo,float);s.hi=np.array(hi,float)
    def __call__(s,p):return s.f(p)
def turned(c,r,ang,f,ext):
    c=A(*c);M=rot(*ang) if ang else None;e=np.abs(M)@ext if ang else ext
    return Sh((lambda p:f((p-c)@M)) if ang else (lambda p:f(p-c)),c-e,c+e)
def ball(c,r,ang=None):
    r=A(*r) if hasattr(r,"__len__") else A(r,r,r);m=r.min()
    def f(q):
        k0=length(q/r);k1=length(q/(r*r));return np.where(k1<1e-9,-m,k0*(k0-1)/np.maximum(k1,1e-9))
    return turned(c,r,ang,f,r)
def box(c,half,round=.2,ang=None):
    h=A(*half);r=min(round,h.min()*.98)
    def f(q):
        d=np.abs(q)-(h-r);return length(np.maximum(d,0))+np.minimum(d.max(-1),0)-r
    return turned(c,h,ang,f,h)
def limb(a,b,ra,rb):   # a rounded cone from a to b
    a,b=A(*a),A(*b);ba=b-a;l2=ba@ba;m=max(ra,rb)
    def f(p):
        t=np.clip((p-a)@ba/l2,0,1);return length(p-a-t[...,None]*ba)-(ra+(rb-ra)*t)
    return Sh(f,np.minimum(a,b)-m,np.maximum(a,b)+m)
def path(pts,rs):      # a limb with bends
    s=[limb(pts[i],pts[i+1],rs[i],rs[i+1]) for i in range(len(pts)-1)]
    return union(s,.08)
def curve(pts,rs,n=6): # a smooth line through the points
    P=[A(*p) for p in pts];out=[];R=[]
    for i in range(len(P)-1):
        a=P[max(i-1,0)];b=P[i];c=P[i+1];d=P[min(i+2,len(P)-1)]
        for k in range(n):
            t=k/n;out.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3));R.append(rs[i]+(rs[i+1]-rs[i])*t)
    out.append(P[-1]);R.append(rs[-1]);Q=np.array(out);R=np.array(R)
    def f(p):
        best=None
        for i in range(len(Q)-1):
            ba=Q[i+1]-Q[i];t=np.clip((p-Q[i])@ba/max(ba@ba,1e-9),0,1);d=length(p-Q[i]-t[...,None]*ba)-(R[i]+(R[i+1]-R[i])*t);best=d if best is None else np.minimum(best,d)
        return best
    s=Sh(f,Q.min(0)-R.max(),Q.max(0)+R.max());s.line=(Q,R);return s
def ring(c,R,r,ang=None,sq=(1,1)):   # lies flat; sq stretches it to an oval, r may be (across, up)
    ru,rv=(r,r) if not hasattr(r,"__len__") else r
    def f(q):
        x=q[...,0]/sq[0];z=q[...,2]/sq[1];d=np.sqrt(x*x+z*z)-R;u,v=d/ru,q[...,1]/rv;return (np.sqrt(u*u+v*v)-1)*min(ru,rv)
    return turned(c,None,ang,f,A(R*sq[0]+ru,rv,R*sq[1]+ru))
def tube(c,ys,rx,rz,round=.1,ang=None,wave=None):   # a skirt or a vase: half widths at each height, smoothly joined. wave=(folds, depth at the hem)
    ys=np.array(ys,float);o=np.argsort(ys);ys=ys[o];X=np.array(rx,float)[o];Z=np.array(rz,float)[o]
    def sm(y,V):
        i=np.clip(np.searchsorted(ys,y)-1,0,len(ys)-2);t=np.clip((y-ys[i])/(ys[i+1]-ys[i]),0,1);t=t*t*(3-2*t) if len(ys)>2 else t;return V[i]+(V[i+1]-V[i])*t
    def f(q):
        y=q[...,1];x,z=sm(y,X),sm(y,Z);k=np.sqrt((q[...,0]/x)**2+(q[...,2]/z)**2);m=np.minimum(x,z);d=(k-1)*m
        if wave:
            t=np.clip((ys[-1]-y)/(ys[-1]-ys[0]),0,1);d=d-np.cos(np.arctan2(q[...,0]/x,q[...,2]/z)*wave[0])*wave[1]*t
        d=d*.8+round;e=np.maximum(y-ys[-1],ys[0]-y)+round
        return np.sqrt(np.maximum(d,0)**2+np.maximum(e,0)**2)+np.minimum(np.maximum(d,e),0)-round
    w=wave[1] if wave else 0
    return turned(c,None,ang,f,A(X.max()+w,np.abs(ys).max()+.01,Z.max()+w))
def disc(c,r,h,round=.08,ang=None):   # a coin, lying flat
    return tube(c,(-h,h),(r,r),(r,r),round,ang)
# ---------- putting shapes together ----------
def smin(a,b,k):
    if k<=0:return np.minimum(a,b)
    h=np.maximum(k-np.abs(a-b),0)/k;return np.minimum(a,b)-h*h*k*.25
def union(s,k=.3):
    def f(p):
        d=s[0](p)
        for x in s[1:]:d=smin(d,x(p),k)
        return d
    return Sh(f,np.min([x.lo for x in s],0)-k*.25,np.max([x.hi for x in s],0)+k*.25)
def cut(a,b,k=.1):return Sh(lambda p:-smin(-a(p),b(p),k),a.lo,a.hi)
def both(a,b,k=.08):return Sh(lambda p:-smin(-a(p),-b(p),k),np.maximum(a.lo,b.lo),np.minimum(a.hi,b.hi))
def grow(a,x):return Sh(lambda p:a(p)-x,a.lo-x,a.hi+x)
def shell(a,out,inn=.12):return Sh(lambda p:np.maximum(a(p)-out,-(a(p)+inn)),a.lo-out,a.hi+out)
def slab(y0,y1,tilt=(0,0),big=1e4):   # everything between two heights, tilted by a slope along x and z
    def f(p):
        y=p[...,1]-p[...,0]*tilt[0]-p[...,2]*tilt[1];return np.maximum(y-y1,y0-y)
    t=(abs(tilt[0])+abs(tilt[1]))*8;return Sh(f,(-big,y0-t,-big),(big,y1+t,big))
def half(n,d,big=1e4):   # the side of a plane that n points away from
    n=A(*n);k=np.sqrt(n@n);return Sh(lambda p:(p@n-d)/k,(-big,)*3,(big,)*3)
def band(a,y0,y1,out=.12,tilt=(0,0),k=.07):return both(grow(a,out),slab(y0,y1,tilt),k)   # a belt or a hem on any shape
def mirror(a):
    f=A(-1,1,1);return Sh(lambda p:a(p*f),A(-a.hi[0],a.lo[1],a.lo[2]),A(-a.lo[0],a.hi[1],a.hi[2]))
def pair(a,k=0):return union([a,mirror(a)],k)
def moved(a,v):v=A(*v);return Sh(lambda p:a(p-v),a.lo+v,a.hi+v)
# ---------- meshing (surface nets, then every point is slid onto the true surface) ----------
def grad(f,p,e=.01):
    return np.stack([f(p+A(*(e if i==j else 0 for j in range(3))))-f(p-A(*(e if i==j else 0 for j in range(3)))) for i in range(3)],-1)/(2*e)
def mesh(s,cell):
    lo=s.lo-cell*1.5;n=np.ceil((s.hi+cell*1.5-lo)/cell).astype(int)+1
    ax=[lo[i]+np.arange(n[i])*cell for i in range(3)];P=np.stack(np.meshgrid(*ax,indexing="ij"),-1)
    D=s(P.reshape(-1,3)).reshape(n);I=D<0
    if not I.any():return None
    c=n-1;num=np.zeros(c);cnt=np.zeros(tuple(c)+(3,));V=lambda a,b,d:D[a:n[0]-1+a,b:n[1]-1+b,d:n[2]-1+d]
    for ax_ in range(3):
        for u in(0,1):
            for v in(0,1):
                a=[0,0,0];o=[i for i in range(3) if i!=ax_];a[o[0]]=u;a[o[1]]=v;b=list(a);b[ax_]=1
                x,y=V(*a),V(*b);h=(x<0)!=(y<0);t=np.where(h,x/np.where(h,x-y,1),0);num+=h
                for i in range(3):cnt[...,i]+=np.where(h,a[i]+(t if i==ax_ else 0),0)
    act=num>0;idx=-np.ones(c,int);idx[act]=np.arange(act.sum());cc=np.argwhere(act)
    p=lo+(cc+cnt[act]/num[act][:,None])*cell
    for _ in range(3):
        g=grad(s,p);g2=(g*g).sum(-1);d=s(p);p-=np.clip(d/np.maximum(g2,.2),-cell*.5,cell*.5)[:,None]*g
    F=[]
    for ax_ in range(3):
        o=[(1,2),(2,0),(0,1)][ax_];sl=[slice(None)]*3;sl[ax_]=slice(0,-1);sh=[slice(None)]*3;sh[ax_]=slice(1,None)
        a,b=I[tuple(sl)],I[tuple(sh)];e=np.argwhere(a!=b);e=e[(e[:,o[0]]>0)&(e[:,o[1]]>0)&(e[:,o[0]]<n[o[0]]-1)&(e[:,o[1]]<n[o[1]]-1)];inside=a[tuple(e.T)]
        q=[]
        for u,v in((1,1),(0,1),(0,0),(1,0)):
            k=e.copy();k[:,o[0]]-=u;k[:,o[1]]-=v;q.append(idx[tuple(k.T)])
        q=np.stack(q,-1);q[~inside]=q[~inside][:,::-1];F.append(q)
    q=np.concatenate(F);a,b=length(p[q[:,0]]-p[q[:,2]]),length(p[q[:,1]]-p[q[:,3]])
    f=np.where((a<b)[:,None],np.stack([q[:,0],q[:,1],q[:,2],q[:,0],q[:,2],q[:,3]],-1).reshape(len(q),6),np.stack([q[:,1],q[:,2],q[:,3],q[:,1],q[:,3],q[:,0]],-1).reshape(len(q),6)).reshape(-1,3)
    g=grad(s,p,.02);return p,g/np.maximum(length(g),1e-6)[:,None],f
# ---------- colour ----------
def shade(c,l):   # darker leans to violet, lighter to warm cream; l is one number for each point
    c=np.asarray(c,float);l=np.asarray(l)[...,None];dark=c*A(.52,.44,.62);light=np.minimum(c*1.12+A(26,20,8),255)
    return np.where(l<0,c+(dark-c)*np.minimum(-l,1),c+(light-c)*np.minimum(l,1))
KIND={"skin":(0,.72),"cloth":(0,.92),"hair":(0,.6),"leather":(0,.7),"metal":(.45,.36),"stone":(0,.95),"wood":(0,.8),"gloss":(0,.18),"glow":(0,.6)}
def sways(s,p,n,f):
    """how cloth hanging from the belt gives way when a leg swings 45 degrees: forward, back, out, and the shin kicked back. sway.gd mixes them"""
    st=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1));out=[]
    def normals(v):
        g=np.zeros_like(v);c=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
        for i in range(3):np.add.at(g,f[:,i],c)
        return g/np.maximum(length(g),1e-9)[:,None]
    base=normals(p)
    for k,g in((1,"right"),(-1,"left")):
        side=st(-1.1*s.hx,.9*s.hx,k*p[:,0]);d=np.maximum(s.hipy+.25-p[:,1],0);low=np.maximum(s.knee+.2-p[:,1],0);z=p[:,2]
        for what in("fore","back","out","kick"):
            v=np.zeros_like(p)
            if what=="fore":w=side*(.30+.85*(1-st(-.1,1.4,z)));v[:,2]=-.82*d*w;v[:,1]=.16*d*w
            if what=="back":w=side*(.22+.78*st(-.9,.5,z));v[:,2]=.74*d*w;v[:,1]=.16*d*w
            if what=="out":w=side*(.25+.90*st(-.2,.9,k*p[:,0]));v[:,0]=k*.84*d*w;v[:,1]=.12*d*w
            if what=="kick":w=side*(.10+.90*st(-.4,.7,z));v[:,2]=.74*low*w;v[:,1]=.16*low*w
            out.append((what+"_"+g,v,normals(p+v)-base))
    return out
class Fig:
    """what a figure is made of: add(node, name, shape, colour, kind)"""
    pat=1.          # how fine the painted strokes are: below 1 for things much larger than a fighter
    painted=False   # a painted picture (paint.py) instead of one colour for each corner
    def finish(s,node,name,kind,p):return {"work":[]}   # what else is painted on a piece: borders, emblems
    big=40;thin=.105   # the largest part allowed, and how fine thin parts are cut
    def __init__(s,src=None):
        s.at={};s.parts=[];s.new={}
        if src is None:   # a thing with no bones: everything hangs on "root"
            s.J={"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"name":"root"}],"accessors":[],"bufferViews":[],"animations":[]};s.B=b"";s.at["root"]=A(0,0,0);return
        d=open(src,"rb").read();l=struct.unpack("<I",d[12:16])[0];s.J=json.loads(d[20:20+l]);s.B=d[28+l:];s.at={};s.parts=[];s.new={}
        def w(i,o):
            n=s.J["nodes"][i];p=o+A(*n.get("translation",(0,0,0)))*16
            if "mesh" not in n:
                s.at[n["name"]]=p
                for c in n.get("children",[]):w(c,p)
        for r in s.J["scenes"][0]["nodes"]:w(r,A(0,0,0))
    def joint(s,name,parent,at):s.at[name]=A(*at);s.new[name]=parent
    def add(s,node,name,sh,col,kind="cloth",cell=None,to=None,fade=.35,paint=None):
        """to: a second colour towards the bottom. paint: f(points, normals, colours) -> colours"""
        s.parts.append((node,name,sh,col,kind,cell,to,fade,paint))
    def both(s,node,name,sh,col,kind="cloth",**k):   # for limbs: node "leg_%s" at the right, mirrored at the left
        s.add(node%"right",name+"_right",sh,col,kind,**k);s.add(node%"left",name+"_left",mirror(sh),col,kind,**k)
    def save(s,out,detail=1.):
        whole={}
        for p in s.parts:whole.setdefault(p[0],[]).append(p[2])
        B=bytearray();views=[];acc=[];J=s.J;keep=set();old=J["accessors"]
        def add(a,ty,ct,mm=False):
            while len(B)%4:B.append(0)
            d=a.tobytes();views.append({"buffer":0,"byteOffset":len(B),"byteLength":len(d)});B.extend(d);x={"bufferView":len(views)-1,"componentType":ct,"count":len(a),"type":ty}
            if mm:x["min"]=np.atleast_1d(a.min(0)).tolist();x["max"]=np.atleast_1d(a.max(0)).tolist()
            acc.append(x);return len(acc)-1
        def carry(i):   # an accessor of the old file, for the clips
            a=dict(old[i]);v=J["bufferViews"][a["bufferView"]]
            while len(B)%4:B.append(0)
            views.append({"buffer":0,"byteOffset":len(B),"byteLength":v["byteLength"]});B.extend(s.B[v.get("byteOffset",0):v.get("byteOffset",0)+v["byteLength"]]);a["bufferView"]=len(views)-1;acc.append(a);return len(acc)-1
        for a in J["animations"]:
            for m in a["samplers"]:m["input"]=carry(m["input"]);m["output"]=carry(m["output"])
        # bones only; the numbers clips point at must not move
        N=[n if "mesh" not in n else {"name":"gone%d"%i} for i,n in enumerate(J["nodes"])];where={n["name"]:i for i,n in enumerate(N)}
        for n in N:
            if "children" in n:n["children"]=[c for c in n["children"] if "mesh" not in J["nodes"][c]]
        for name,parent in s.new.items():
            N.append({"name":name,"translation":((s.at[name]-s.at[parent])/16).tolist()});where[name]=len(N)-1;N[where[parent]].setdefault("children",[]).append(len(N)-1)
        mats=[];mi={};meshes=[];tris=0;todo=[];extra={}
        for node,name,sh,col,kind,cell,to,fade,paint in s.parts:
            ext=(sh.hi-sh.lo).max();cell_=(cell or max(.085,min(.24,ext/34)))/detail
            if (sh.hi-sh.lo).min()<1. and ext>1.5:cell_=min(cell_,s.thin)
            if s.painted and node=="head":cell_=min(cell_,.085 if kind=="hair" else max(cell or .08,.03))   # heads are looked at from close by
            elif s.painted and kind in("metal","gloss") and ext<4.6:cell_=min(cell_,(cell or .09)*1.05)
            assert ext<s.big,(s.name,name,sh.lo,sh.hi)
            if s.painted and kind=="hair" and name not in("brow","lids","moustache") and not hasattr(sh,"flow") or kind=="cloth" and node in("cape","cape_tip"):
                import paint as Paint
                deep=.17 if kind=="hair" else .15;whole_=sh;sh=Sh(lambda p,a=whole_,d=deep,k=kind:a(p)+d*np.exp(-(Paint.crease(p.reshape(-1,3),k).reshape(p.shape[:-1])/.2)**2)*.8,sh.lo,sh.hi)
            r=mesh(sh,cell_)
            if r is None:print("  nothing left of",name);continue
            p,n,f=r;tris+=len(f)
            # soft shadow in the creases: how much room there is above each point
            near=[x for x in whole[node] if (x.lo-1.2/s.pat<sh.hi).all() and (x.hi+1.2/s.pat>sh.lo).all()];ao=np.zeros(len(p))
            for h in(.22,.5,.95):
                d=np.min([x(p+n*h/s.pat) for x in near],0)*s.pat;ao+=np.clip(1-d/h,0,1)*{.22:.42,.5:.33,.95:.25}[h]
            if s.painted:   # the colours are painted dot by dot afterwards
                e=.16/s.pat;lap=sum(sh(p+A(*(e*k if i==j else 0 for j in range(3)))) for i in range(3) for k in(1,-1))-6*sh(p);lap=np.clip(lap/(e*e*s.pat),-4,4)
                import scipy.sparse as sp;a=np.concatenate([f[:,0],f[:,1],f[:,2]]);b=np.concatenate([f[:,1],f[:,2],f[:,0]]);M=sp.coo_matrix((np.ones(2*len(a)),(np.r_[a,b],np.r_[b,a])),(len(p),)*2).tocsr();M.data[:]=1;g=np.maximum(np.asarray(M.sum(1)).ravel(),1)
                for _ in range(3):ao=.4*ao+.6*(M@ao)/g   # no lone dark specks
                for _ in range(2):lap=.4*lap+.6*(M@lap)/g
                touch=np.zeros(len(p))   # a dark line where another piece lies on this one, whatever joint that hangs on
                if kind!="glow":
                    for o in s.parts:
                        x=o[2]
                        if x is sh or o[1]==name or {node,o[0]}=={"cape","cape_tip"} or o[4]=="glow" or (kind!="skin" and o[4]=="skin") or (name=="head" and (o[4] in("gloss","skin") or o[1]=="brow")) or not((x.lo-.5/s.pat<p.max(0)).all() and (x.hi+.5/s.pat>p.min(0)).all()):continue
                        near_=((p>x.lo-.5/s.pat)&(p<x.hi+.5/s.pat)).all(1)
                        if near_.any():d=x(p[near_])*s.pat;touch[near_]=np.maximum(touch[near_],np.where(d>-.25,np.exp(-np.maximum(d,0)/(.10 if kind=="skin" else .09)),.6))
                    for _ in range(1):touch=.6*touch+.4*(M@touch)/g
                rim=np.full(len(p),9.)
                if kind in("cloth","leather") and name!="torso" and len(p)>400 and not s.finish(node,name,kind,p).get("falls") and not s.finish(node,name,kind,p).get("sway"):   # how far the nearest edge of the cloth is, along the cloth
                    from scipy.sparse.csgraph import dijkstra
                    src=np.flatnonzero((lap>1.9)&(touch<.75))
                    if 0<len(src)<len(p)*.4:
                        W=sp.coo_matrix((length(p[a]-p[b]),(a,b)),(len(p),)*2).tocsr();W=W.maximum(W.T);rim=np.minimum(dijkstra(W,indices=src,min_only=True,limit=1.2),1.2)
                        for _ in range(3):rim=.4*rim+.6*(M@rim)/g
                if len(f)>1500:   # flat places need fewer corners than curved ones: thin them out and carry over what was worked out
                    import fast_simplification as fs;from scipy.spatial import cKDTree
                    P2,F2=fs.simplify(p.astype(np.float32),f.astype(np.int32),target_reduction=.58,agg=3);P2=P2.astype(float);F2=F2.astype(int);u=np.unique(F2);re=-np.ones(len(P2),int);re[u]=np.arange(len(u));P2=P2[u];F2=re[F2]
                    d,j=cKDTree(p).query(P2,k=3);w=1/np.maximum(d,1e-5);w/=w.sum(1,keepdims=True);car=lambda v:(v[j]*(w[...,None] if v.ndim>2-1 and v.ndim>1 else w)).sum(1)
                    ao,lap,touch,rim=(car(v) for v in(ao,lap,touch,rim));n=car(n);n/=np.maximum(length(n),1e-6)[:,None];p,f=P2,F2
                tris+=len(f)-len(r[2]);todo.append((node,name,sh,col,kind,to,fade,paint,p,n,f,ao,lap,touch,rim));continue
            y=p[:,1];t=(y-y.min())/max(np.ptp(y),1e-6);c=np.repeat(np.asarray(col,float)[None],len(p),0)
            if to is not None:k=np.clip(1-t/max(fade,.01),0,1)[:,None];k=k*k*(3-2*k);c=c+(np.asarray(to,float)-c)*k
            if paint:c=paint(p,n,c)
            if kind!="glow":c=shade(c,.20*n[:,1]+.10*(t-.5)-.85*ao)
            C=np.concatenate([np.clip(c,0,255)/255,np.ones((len(p),1))],-1).astype("<f4")
            if kind not in mi:
                me,ro=KIND[kind];mt={"name":"smooth_"+kind,"pbrMetallicRoughness":{"metallicFactor":me,"roughnessFactor":ro,"baseColorFactor":[1,1,1,1]}}
                mi[kind]=len(mats);mats.append(mt)
            P=((p-s.at[node])/16).astype("<f4");ty,ct=("<u2",5123) if len(p)<65535 else ("<u4",5125)
            meshes.append({"name":name,"primitives":[{"attributes":{"POSITION":add(P,"VEC3",5126,True),"NORMAL":add(n.astype("<f4"),"VEC3",5126),"COLOR_0":add(C,"VEC4",5126)},"indices":add(f.reshape(-1).astype(ty),"SCALAR",ct),"material":mi[kind]}]})
            N.append({"name":name+"_m","mesh":len(meshes)-1});N[where[node]].setdefault("children",[]).append(len(N)-1)
        if todo:
            import paint as Paint
            def colour(col,to,fade,paint):
                def f(p,n,t):
                    c=np.repeat(np.asarray(col,float)[None],len(p),0)
                    if to is not None:k=np.clip(1-t/max(fade,.01),0,1)[:,None];k=k*k*(3-2*k);c=c+(np.asarray(to,float)-c)*k
                    return paint(p,n,c) if paint else c
                f.pale=min(col)>200;return f
            P_=[dict(flow=getattr(o[2],"flow",None),node=o[0],name=o[1],kind=o[4],col=colour(o[3],*o[5:8]),p=o[8],n=o[9],f=o[10],ao=o[11],edge=o[12],touch=o[13],rim=o[14],pat=s.pat,fine=3. if o[1]=="head" else 3.5 if o[1]=="eyes" else 1.7 if o[0]=="head" else 1.,**s.finish(o[0],o[1],o[4],o[8])) for o in todo]
            un,pic,relief,full=Paint.paint(P_,getattr(s,"top",16),Paint.SIZE);imgs=[]
            for d in(pic,relief):
                while len(B)%4:B.append(0)
                views.append({"buffer":0,"byteOffset":len(B),"byteLength":len(d)});B.extend(d);imgs.append({"bufferView":len(views)-1,"mimeType":"image/jpeg","name":("paint","relief")[len(imgs)]})
            extra=dict(images=imgs,samplers=[{"magFilter":9729,"minFilter":9987,"wrapS":33071,"wrapT":33071}],textures=[{"sampler":0,"source":0},{"sampler":0,"source":1}]);print("   picture %d%% full"%(full*100))
            for o,(vm,f,uv) in zip(P_,un):
                kind=o["kind"]
                if kind not in mi:
                    me,ro=KIND[kind];mi[kind]=len(mats);mats.append({"name":"smooth_"+kind,"pbrMetallicRoughness":{"metallicFactor":me,"roughnessFactor":ro,"baseColorFactor":[1,1,1,1],"baseColorTexture":{"index":0}},"normalTexture":{"index":1}})
                P=((o["p"][vm]-s.at[o["node"]])/16).astype("<f4");ty,ct=("<u2",5123) if len(P)<65535 else ("<u4",5125)
                meshes.append({"name":o["name"],"primitives":[{"attributes":{"POSITION":add(P,"VEC3",5126,True),"NORMAL":add(o["n"][vm].astype("<f4"),"VEC3",5126),"TEXCOORD_0":add(uv.astype("<f4"),"VEC2",5126)},"indices":add(f.reshape(-1).astype(ty),"SCALAR",ct),"material":mi[kind]}]})
                if o.get("sway"):
                    T=sways(o["sway"],o["p"],o["n"],o["f"]);meshes[-1]["primitives"][0]["targets"]=[{"POSITION":add((d[vm]/16).astype("<f4"),"VEC3",5126,True),"NORMAL":add(q[vm].astype("<f4"),"VEC3",5126)} for _,d,q in T]
                    meshes[-1]["weights"]=[0]*len(T);meshes[-1]["extras"]={"targetNames":[t[0] for t in T]}
                N.append({"name":o["name"]+"_m","mesh":len(meshes)-1});N[where[o["node"]]].setdefault("children",[]).append(len(N)-1)
        for n in N:
            if n.get("children")==[]:n.pop("children")
        J.update(nodes=N,meshes=meshes,materials=mats,accessors=acc,bufferViews=views,buffers=[{"byteLength":len(B)}])
        for k in("images","textures","samplers"):J.pop(k,None)
        J.update(extra)
        if not J.get("animations"):J.pop("animations",None)
        while len(B)%4:B.append(0)
        J["buffers"][0]["byteLength"]=len(B);j=json.dumps(J).encode();j+=b" "*(-len(j)%4)
        open(out,"wb").write(struct.pack("<III",0x46546C67,2,28+len(j)+len(B))+struct.pack("<II",len(j),0x4E4F534A)+j+struct.pack("<II",len(B),0x004E4942)+bytes(B));return tris
