# Unpainted base models for Zeus's units -> Blockbench .bbmodel. Units: 16 = one tile, faces -Z, right hand +X.
import json,base64,io,math,random,uuid,sys
from PIL import Image
import anim2
REF=json.load(open(__import__("os").path.dirname(__import__("os").path.abspath(__file__))+"/reference_acolyte.bbmodel"))
def nrm(p):
    n=[0,0,0]
    for i in range(len(p)):
        a,c=p[i],p[(i+1)%len(p)];n[0]+=(a[1]-c[1])*(a[2]+c[2]);n[1]+=(a[2]-c[2])*(a[0]+c[0]);n[2]+=(a[0]-c[0])*(a[1]+c[1])
    l=math.sqrt(sum(x*x for x in n));return[x/(l or 1) for x in n],l/2
def side(n):
    x,y,z=n;return max((abs(z)+.02,"south" if z>0 else"north"),(abs(x)+.01,"east" if x>0 else"west"),(abs(y),"up" if y>0 else"down"))[1]
class M:
    def __init__(s):s.v={};s.vv=[];s.f=[];s.isl=None
    def p(s,c):
        c=tuple(round(x,3) for x in c)
        if c not in s.v:s.v[c]=len(s.vv);s.vv.append(c)
        return s.v[c]
    def q(s,pts,uv=None):
        ids=[];uu=[]
        for i,c in enumerate(pts):
            k=s.p(c)
            if k not in ids:ids.append(k);uu.append(uv[i] if uv else None)
        if len(ids)<3 or nrm([s.vv[i] for i in ids])[1]<1e-3:return
        if len(ids)==4:   # Blockbench twists dented quads, so split those along the inner diagonal
            P=[s.vv[i] for i in ids];N=nrm(P)[0];dt=lambda t:sum(x*y for x,y in zip(nrm([P[i] for i in t])[0],N))*(nrm([P[i] for i in t])[1]>1e-4)
            if any(dt(t)<.2 for t in((0,1,2),(1,2,3),(2,3,0),(3,0,1))):
                A,B=((0,1,2),(0,2,3)),((1,2,3),(1,3,0));best=max((A,B),key=lambda p:min(dt(t) for t in p))
                for t in best:
                    if nrm([P[i] for i in t])[1]>1e-4:s.f.append(([ids[i] for i in t],[uu[i] for i in t] if uv else None))
                return
        s.f.append((ids,uu if uv else None))
    def loft(s,rings):
        n=len(rings[0])
        for a in range(len(rings)-1):
            for i in range(n):
                j=(i+1)%n;s.q([rings[a][i],rings[a+1][i],rings[a+1][j],rings[a][j]])
        for r,rev in((rings[0],0),(rings[-1],1)):
            i,j=0,n-1
            while j-i>=2:
                q=[r[i],r[i+1],r[j-1],r[j]];s.q(q[::-1] if rev else q);i+=1;j-=1
        return s
    def fix(s):
        v=0
        for ids,_ in s.f:
            p=[s.vv[i] for i in ids]
            for i in range(1,len(p)-1):
                a,q,c=p[0],p[i],p[i+1];v+=a[0]*(q[1]*c[2]-q[2]*c[1])-a[1]*(q[0]*c[2]-q[2]*c[0])+a[2]*(q[0]*c[1]-q[1]*c[0])
        if v<0:s.f=[(i[::-1],u[::-1] if u else None) for i,u in s.f]
        return s
ROUND=[False]
def disc(f,*a):   # shield, hat brim, bowl, orb: eight hard sides
    ROUND[0]=True
    try:return f(*a)
    finally:ROUND[0]=False
def crisp(rows):   # turn soft, multi-step ends into a clean edge or one angled cut
    rows=[list(x) for x in rows]
    for _ in(0,1):
        end=rows[-1][0];k=len(rows)-1
        while k>1 and abs(rows[k-1][0]-end)<=1.0 and rows[k][1]<rows[k-1][1]-1e-6:k-=1
        if k<len(rows)-1 and rows[-1][1]>.3:
            b=rows[k];run=abs(end-b[0]);f=1 if run<=.4 else .8
            z=rows[-1][4:] ;rows=rows[:k+1] if run>.4 else rows[:k];rows.append([end,b[1]*f,b[2]*f,0]+(list(b[4:]) if b[4:] else []))
        rows=rows[::-1]
    return rows
def oct_(hx,hz,c):
    if not ROUND[0]:return[(-hx,-hz),(hx,-hz),(hx,hz),(-hx,hz)]
    c=min(c,hx*.95,hz*.95);return[(-hx+c,-hz),(hx-c,-hz),(hx,-hz+c),(hx,hz-c),(hx-c,hz),(-hx+c,hz),(-hx,hz-c),(-hx,-hz+c)]
def lathe(rows,cx=0,cz=0,soft=False):   # rows: y,half width,half depth,corner[,z shift]
    if not soft and not ROUND[0]:rows=crisp(rows)
    return M().loft([[(cx+x,r[0],cz+z+(r[4] if len(r)>4 else 0)) for x,z in oct_(r[1],r[2],r[3])] for r in rows]).fix()
def xlathe(rows,cy,cz):      # same, along X (shields)
    return M().loft([[(r[0],cy+a,cz+b) for a,b in oct_(r[1],r[1],r[1]*.59)] for r in rows]).fix()
def zlathe(rows,cx=0):       # z,cy,half width,half height,corner
    return M().loft([[(cx+a,r[1]+b,r[0]) for a,b in oct_(r[2],r[3],r[4])] for r in rows]).fix()
def rod(pts):                # (x,y,z,r) points, octagonal tube
    R=[]
    for i,p in enumerate(pts):
        a,b=pts[max(0,i-1)],pts[min(len(pts)-1,i+1)];d=[b[k]-a[k] for k in range(3)];l=math.sqrt(sum(x*x for x in d));d=[x/l for x in d]
        u=(1,0,0) if abs(d[0])<.7 else(0,1,0);k=sum(u[i]*d[i] for i in range(3));u=[u[i]-k*d[i] for i in range(3)];l=math.sqrt(sum(x*x for x in u));u=[x/l for x in u]
        w=[d[1]*u[2]-d[2]*u[1],d[2]*u[0]-d[0]*u[2],d[0]*u[1]-d[1]*u[0]]
        R.append([tuple(p[k]+a*u[k]+b*w[k] for k in range(3)) for a,b in oct_(p[3],p[3],p[3]*.59)])
    return M().loft(R).fix()
def slab(poly,axis,rows):    # flat outline given thickness; rows: (offset, inset scale) ; poly in the other two axes
    cx=sum(p[0] for p in poly)/len(poly);cy=sum(p[1] for p in poly)/len(poly);R=[]
    for o,s in rows:
        r=[]
        for a,b in poly:
            a,b=cx+(a-cx)*s,cy+(b-cy)*s;r.append((o,a,b) if axis=="x" else (a,b,o))
        R.append(r)
    return M().loft(R).fix()
def shell(A,zs,base,slope=0,thick=.86,deep=.45):
    # hood / helmet: arch outline A (x,y) from left foot over the top to right foot; zs: (z, scale), front first
    m=M();n=len(A)
    top=max(y for _,y in A)
    outer=[[(x*s,base+(y-base)*s,z+(slope*(1-(y-base)/(top-base)) if i==0 else 0)) for x,y in A] for i,(z,s) in enumerate(zs)]
    zin=zs[0][0]+(zs[-1][0]-zs[0][0])*deep
    inn=[[(x*thick,base+(y-base)*(1-(1-thick)*.5),z) for x,y,z in outer[0]],[(x*thick,base+(y-base)*(1-(1-thick)*.5),zin) for x,y,_ in outer[1]]]
    for a in range(len(outer)-1):
        for i in range(n-1):m.q([outer[a][i],outer[a][i+1],outer[a+1][i+1],outer[a+1][i]])
    L=sum(math.dist(A[i],A[i+1]) for i in range(n-1));dep=abs(zin-zs[0][0]);m.isl=(L,dep+1)   # inside unfolds to its own strip: rim row, then lining
    t=[0]
    for i in range(n-1):t.append(t[-1]+math.dist(A[i],A[i+1]))
    H=dep+1
    for i in range(n-1):
        a,b=t[i]/L,t[i+1]/L
        m.q([inn[0][i],inn[0][i+1],outer[0][i+1],outer[0][i]],[(a,.45/H),(b,.45/H),(b,.05/H),(a,.05/H)])
        m.q([inn[1][i],inn[1][i+1],inn[0][i+1],inn[0][i]],[(a,1-.5/H),(b,1-.5/H),(b,.5/H),(a,.5/H)])
    h=n//2
    def wall(r,rev,uv):
        for i in range(h):
            q=[r[i],r[i+1],r[n-2-i],r[n-1-i]] if i<h-1 else[r[h-1],r[h],r[h+1]]
            m.q(q[::-1] if rev else q,[(.5+.4*(k%2),1-.4/H*(k//2)) for k in range(len(q))] if uv else None)
    wall(outer[-1],False,False);wall(inn[1],True,True)
    for a in range(len(outer)-1):
        m.q([outer[a][0],outer[a+1][0],outer[a+1][-1],outer[a][-1]],[(.1,1-.4/H),(.1,1),(.9,1),(.9,1-.4/H)])
    return m.fix()
def arch(w,y0,y1,round_=.5,ridge=0):
    h=y1-y0;c=w*.42;A=[(-w,y0),(-w,y0+h*.35),(-w,y0+h*.6),(-w,y1-c-ridge),(-w+c,y1-ridge),(0,y1)]
    return A+[(-x,y) for x,y in A[:-1][::-1]]
mir=lambda f:(f(1),f(-1))
# ---- shared body parts ----
def arm(cx,top,hand,w,d,sleeve,flare=1.0,cuff=True):
    y=sleeve;return lathe([(hand,w*.56,d*.65,.25),(hand+.25,w*.75,d*.8,.3),(y-.1,w*.75,d*.8,.3),(y,w*flare,d*flare,.3),(top-.9,w,d,.3),(top-.3,w*.88,d*.85,.3),(top,w*.56,d*.55,.25)],cx)
def leg(cx,top,w,d,cz=0,boot=1.0):
    return lathe([(0,w*1.08*boot,d*1.12*boot,.3,-.1),(.2,w*1.25*boot,d*1.25*boot,.35,-.1),(.9,w*1.25*boot,d*1.25*boot,.35,-.1),(1.2,w,d,.3),(top,w,d,.3)],cx,cz)
def head(y,h,w,d,cz=0):return lathe([(y,w*.8,d*.8,.4),(y+h*.13,w,d,.45),(y+h*.83,w,d,.45),(y+h,w*.73,d*.73,.4)],0,cz)
def spear(x,z,y0,y1,r=.25):
    return[("shaft",rod([(x,y0,z,r*.6),(x,y0+.4,z,r),(x,y1,z,r)])),("spear_tip",lathe([(y1-.2,.35,.35,.2),(y1+.3,.4,.4,.2),(y1+.9,.7,.3,.15),(y1+2.6,.08,.08,.02)],x,z,True))]
U={}
# U[name]=(groups{g:(parent,pivot)}, parts[(name,group,mesh)], height scale info)
def person(n,hip=3,wst=4.5,sh=7.5,neck=8,ax=2.7,lx=1,wy=5,wz=0,wside=1,extra={}):
    G={n:(None,(0,0,0)),"body":(n,(0,wst-.5,0)),"head":("body",(0,neck,0)),"arm_right":("body",(ax,sh,0)),"arm_left":("body",(-ax,sh,0)),"leg_right":(n,(lx,hip,0)),"leg_left":(n,(-lx,hip,0))}
    G["weapon"]=("arm_right" if wside>0 else"arm_left",(ax*wside,wy,wz));G.update(extra);return G
def limbs(ax,armf,lx,legf):return[("arm_right","arm_right",armf(ax)),("arm_left","arm_left",armf(-ax)),("leg_right","leg_right",legf(lx)),("leg_left","leg_left",legf(-lx))]
# HOPLITE
P=limbs(2.75,lambda c:arm(c,8.1,4.5,.85,1.0,6.3,1.12),1,lambda c:lathe([(0,.7,1.0,.3,-.1),(.2,.8,1.1,.35,-.1),(.8,.78,1.0,.35,-.05),(1.1,.68,.8,.3),(2.7,.8,.92,.3),(3.0,.6,.75,.3),(3.4,.6,.75,.3)],c))
P+=[("kilt","body",lathe([(2.6,2.55,1.7,.55),(2.9,2.5,1.65,.55),(5,2.05,1.35,.55)])),("belt","body",lathe([(4.6,2.1,1.4,.6),(4.8,2.3,1.6,.6),(5.3,2.3,1.6,.6),(5.5,2.1,1.4,.6)])),
 ("cuirass","body",lathe([(5,1.95,1.35,.5),(6.4,2.15,1.6,.55),(7.4,2.2,1.65,.6),(7.9,1.9,1.35,.55),(8.3,1.2,.95,.45)])),
 ("head","head",head(8,3,1.45,1.45)),
 ("helmet","head",shell(arch(1.85,8.0,11.7),[(-1.95,1),(-.6,1.0),(1.3,1),(1.95,.84)],8.0,.35)),
 ("nose_guard","head",lathe([(8.9,.16,.16,.08),(9.1,.24,.2,.1),(10.9,.3,.2,.1)],0,-2.0)),
 ("crest","head",slab([(y,z) for z,y in [(-2.0,11.4),(-2.0,12.6),(-1.0,12.6),(-1.0,13.2),(1.4,13.2),(1.4,12.6),(2.4,12.6),(2.4,11.6),(2.9,11.6),(2.9,9.2),(2.0,9.2),(2.0,11.4)]],"x",[(-.4,1),(.4,1)])),
 ("shield","arm_left",disc(xlathe,[(-3.75,3.2),(-4.25,3.2),(-4.25,2.5),(-4.6,2.5),(-4.6,1.0),(-5.0,1.0)],5.9,-.2))]
P+=[(a,"weapon",m) for a,m in spear(3.0,-1.05,.3,17.2)]
U["hoplite"]=(person("hoplite",wy=5,wz=-1.05),P)
# ORACLE: robe to the floor, tall hood, wide sleeves, staff with an orb
P=limbs(2.7,lambda c:lathe([(4.3,.45,.6,.25),(4.5,.55,.72,.3),(5.2,.55,.72,.3),(5.0,1.05,1.3,.4),(5.3,1.1,1.35,.4),(7.0,.85,1.05,.35),(7.7,.7,.85,.3),(8,.45,.55,.25)],c),.95,lambda c:leg(c,2.6,.6,.8))
P+=[("robe","body",lathe([(.7,2.6,2.0,.8),(1.0,2.7,2.1,.8),(3,2.35,1.75,.7),(5.2,1.9,1.35,.55)])),("sash","body",lathe([(4.7,2.0,1.45,.6),(4.9,2.2,1.65,.6),(5.6,2.15,1.6,.6),(5.8,1.95,1.4,.55)])),("sash_tail","body",slab([(-.75,5.0),(.75,5.0),(.85,1.8),(0,1.2),(-.85,1.8)],"z",[(-1.72,1),(-2.1,.96)])),
 ("torso","body",lathe([(5.4,1.9,1.35,.5),(7.1,1.95,1.45,.55),(7.6,1.8,1.3,.6),(8.1,1.2,.95,.45)])),("head","head",head(8,2.9,1.4,1.4)),
 ("hood","head",shell(arch(2.0,7.9,12.5,.8,.7),[(-1.9,1),(-.4,1),(1.3,.98),(2.6,.6)],7.9,.9)),
 ("staff","weapon",rod([(3.0,.1,-1.0,.18),(3.0,.5,-1.0,.26),(3.0,12.4,-1.0,.26),(3.0,12.9,-1.0,.5),(3.0,13.2,-1.0,.5)])),
 ("orb","weapon",lathe([(12.9,.3,.3,.2),(13.8,.95,.95,.5),(14.7,.3,.3,.2)],3.0,-1.0,True))]
U["oracle"]=(person("oracle",hip=2.6,wy=5,wz=-1),P)
# ARCHER: wide hat, quiver, bow in the left hand
P=limbs(2.65,lambda c:lathe([(4.5,.45,.62,.25),(4.75,.58,.76,.3),(5.3,.58,.76,.3),(5.45,.72,.9,.3),(6.4,.72,.9,.3),(6.5,.82,1.0,.3),(7.2,.8,1.0,.3),(7.7,.7,.85,.3),(8,.45,.55,.25)],c),1,lambda c:lathe([(0,.68,.95,.3,-.1),(.2,.78,1.05,.35,-.1),(.8,.76,1.0,.35,-.05),(2.1,.72,.9,.35),(2.3,.6,.78,.3),(3.3,.58,.76,.3)],c))
P+=[("tunic","body",lathe([(2.7,2.35,1.6,.55),(3.0,2.3,1.55,.55),(5,1.95,1.3,.5)])),("belt","body",lathe([(4.6,2.0,1.35,.55),(4.75,2.15,1.5,.55),(5.2,2.15,1.5,.55),(5.35,2.0,1.35,.55)])),
 ("torso","body",lathe([(5,1.85,1.3,.5),(7,1.95,1.45,.55),(7.6,1.8,1.3,.6),(8.1,1.2,.95,.45)])),
 ("quiver","body",rod([(-.7,3.9,1.75,.55),(-.6,4.1,1.8,.75),(1.1,8.0,2.35,.85),(1.2,8.3,2.4,.85)])),("arrows","body",rod([(1.1,8.1,2.35,.5),(1.45,9.0,2.45,.5),(1.6,9.35,2.5,.3)])),
 ("head","head",head(8,2.9,1.4,1.4)),("hair","head",lathe([(8.5,1.45,1.0,.5),(8.8,1.65,1.1,.5),(10.4,1.65,1.15,.5)],0,.65)),
 ("hat","head",disc(lathe,[(10.0,3.2,3.2,1.3),(10.5,3.2,3.2,1.3),(10.5,1.8,1.8,.6),(11.9,1.5,1.5,.5)]))]
bow=[(-3.1+0,y,z) for y,z in[(-.4,.9),(.6,-.6),(2.6,-1.75),(4.2,-1.75),(5.0,-1.5),(5.8,-1.75),(7.4,-1.75),(9.4,-.6),(10.4,.9)]];rr=[.14,.2,.28,.32,.36,.32,.28,.2,.14]
P+=[("bow","weapon",rod([(x-.0,y,z,r) for (x,y,z),r in zip(bow,rr)])),("bowstring","weapon",rod([(-3.1,-.3,.85,.08),(-3.1,10.3,.85,.08)]))]
U["archer"]=(person("archer",wy=5,wz=-1.6,wside=-1),P)
# SUPPLICANT: simple tunic, shawl, stick and offering bowl
P=limbs(2.55,lambda c:lathe([(4.6,.42,.58,.25),(4.8,.55,.72,.3),(6.2,.55,.72,.3),(6.1,.8,1.0,.3),(7.1,.76,.95,.3),(7.6,.65,.8,.3),(7.9,.42,.5,.25)],c),.95,lambda c:leg(c,3.2,.55,.75))
P+=[("tunic","body",lathe([(1.8,2.35,1.55,.6),(2.1,2.3,1.5,.6),(4.9,1.8,1.25,.5)])),("rope_belt","body",lathe([(4.6,1.85,1.3,.5),(4.7,2.0,1.45,.55),(5.0,2.0,1.45,.55),(5.1,1.85,1.3,.5)])),("torso","body",lathe([(4.9,1.75,1.25,.5),(6.9,1.85,1.35,.55),(7.5,1.7,1.25,.55),(7.9,1.15,.9,.45)])),
 ("shawl","body",lathe([(6.5,2.25,1.75,.8),(6.75,2.35,1.85,.8),(7.6,2.0,1.6,.75),(8.3,1.35,1.2,.55)])),("head","head",head(7.9,2.9,1.4,1.4)),
 ("hair","head",lathe([(8.7,1.5,1.05,.5,.55),(9.0,1.65,1.2,.55,.5),(10.2,1.65,1.6,.6,.12),(10.9,1.3,1.25,.55,.1),(11.2,.7,.7,.35,.1)])),
 ("bowl","arm_left",disc(lathe,[(4.9,.7,.7,.3),(5.7,1.35,1.35,.55),(5.7,1.05,1.05,.42),(5.3,.8,.8,.32)],-2.55,-1.55)),
 ("stick","weapon",rod([(2.85,.1,-1.0,.2),(2.8,3,-1.0,.25),(2.95,6,-1.0,.27),(2.8,8.6,-1.0,.3),(2.9,9.6,-1.15,.36),(2.9,10.0,-1.4,.25)]))]
U["supplicant"]=(person("supplicant",wy=5.1,wz=-1),P)
# CYCLOPS
P=limbs(5.0,lambda c:lathe([(4.6,.95,1.15,.5),(5.0,1.35,1.5,.6),(6.2,1.35,1.5,.6),(6.5,1.1,1.2,.5),(8.4,1.35,1.45,.6),(10.8,1.5,1.7,.7),(12,1.35,1.5,.65),(12.6,.8,.9,.4)],c),1.9,lambda c:lathe([(0,1.15,1.7,.5,-.3),(.3,1.3,1.85,.55,-.3),(1.2,1.25,1.6,.55,-.15),(1.7,1.1,1.25,.5),(3.6,1.25,1.4,.55),(5.4,1.3,1.45,.55)],c))
P+=[("loincloth","body",lathe([(3.8,3.5,2.5,.9),(4.2,3.45,2.45,.9),(6.8,3.2,2.3,.9)])),("belt","body",lathe([(6.2,3.3,2.5,1),(6.4,3.55,2.75,1),(7.2,3.55,2.75,1),(7.4,3.3,2.5,1)])),
 ("torso","body",lathe([(6.8,3.1,2.4,1),(8.2,3.35,2.75,1.1),(10,3.5,2.6,1.1),(11.6,3.9,2.5,1.1),(12.5,3.2,2.0,.9),(13,1.7,1.4,.6)])),
 ("apron","body",slab([(-2.1,11.2),(2.1,11.2),(2.7,8.0),(2.6,4.4),(2.1,3.6),(-2.1,3.6),(-2.6,4.4),(-2.7,8.0)],"z",[(-2.45,1),(-3.05,1),(-3.2,.95)])),
 ("head","head",lathe([(12.6,1.6,1.5,.6,-.2),(13.1,2.1,2.0,.7,-.3),(14.2,2.2,2.1,.75,-.25),(16,2.05,2.0,.8,-.1),(16.9,1.3,1.3,.6)])),
 ("brow","head",rod([(-1.9,15.9,-2.2,.42),(1.9,15.9,-2.2,.42)])),
 ("eye","head",zlathe([(-2.0,14.75,1.1,.9,.4),(-2.75,14.75,1.1,.9,.4)])),("nose","head",lathe([(13.2,.35,.3,.16),(13.35,.45,.45,.2),(13.75,.35,.35,.16)],0,-2.3)),
 ("ear_right","head",lathe([(13.9,.2,.3,.1),(14.2,.32,.5,.15),(15.0,.3,.45,.15),(15.4,.12,.2,.08)],2.25,-.1)),("ear_left","head",lathe([(13.9,.2,.3,.1),(14.2,.32,.5,.15),(15.0,.3,.45,.15),(15.4,.12,.2,.08)],-2.25,-.1)),
 ("hammer_handle","weapon",rod([(5.2,1.2,-1.7,.35),(5.2,1.6,-1.7,.45),(5.2,13.6,-1.7,.42)])),
 ("hammer_head","weapon",zlathe([(-4.6,12.9,1.3,1.3,.4),(-4.3,12.9,1.55,1.55,.45),(-3.3,12.9,1.55,1.55,.45),(-3.0,12.9,1.25,1.25,.4),(-.4,12.9,1.25,1.25,.4),(-.1,12.9,1.55,1.55,.45),(.9,12.9,1.55,1.55,.45),(1.2,12.9,1.3,1.3,.4)],5.2))]
U["cyclops"]=(person("cyclops",hip=5.2,wst=7,sh=11.6,neck=12.8,ax=5.0,lx=1.9,wy=5.6,wz=-1.7),P)
# CENTAUR: human part over the front legs, z = -4
Z=-4.0;mv=lambda m:(setattr(m,"vv",[(x,round(y,3),round(z+Z,3)) for x,y,z in m.vv]),m)[1]
def hoof(c,cz):return lathe([(0,.75,.95,.35,-.1),(.2,.85,1.05,.4,-.1),(.9,.72,.85,.35),(1.0,.5,.6,.22),(2.7,.5,.6,.22),(3.2,.62,.75,.28),(4.2,.82,1.1,.4),(6.2,.88,1.35,.5)],c,cz)
P=[("arm_right","arm_right",mv(arm(2.75,13.1,9.5,.82,.95,11.2,1.12))),("arm_left","arm_left",mv(arm(-2.75,13.1,9.5,.82,.95,11.2,1.12)))]
P+=[(g,g,hoof(c,z)) for g,c,z in(("leg_right",1.25,-4.1),("leg_left",-1.25,-4.1),("leg_back_right",1.3,4.3),("leg_back_left",-1.3,4.3))]
P+=[("horse","horse",zlathe([(-5.9,7.3,1.2,1.4,.7),(-5.3,7.2,2.0,2.2,.95),(-3.4,7.1,2.35,2.5,1.05),(0,6.9,2.2,2.2,1.0),(3.2,7.1,2.4,2.4,1.05),(5.0,7.2,2.2,2.2,1.0),(6.0,7.2,1.2,1.3,.7)])),
 ("tail","tail",rod([(0,8.4,5.7,.35),(0,8.5,6.7,.6),(0,7.2,7.6,.8),(0,4.9,8.0,.65),(0,3.4,7.9,.2)])),
 ("sash","body",mv(lathe([(8.6,2.0,1.7,.7),(8.8,2.2,1.9,.75),(9.5,2.15,1.8,.75),(9.7,1.95,1.6,.65)]))),("torso","body",mv(lathe([(8.4,1.75,1.5,.6),(10.4,1.9,1.4,.55),(12.0,2.15,1.55,.6),(12.8,1.9,1.35,.55),(13.2,1.15,.95,.45)]))),
 ("head","head",mv(head(13,3,1.45,1.45))),("hair","head",mv(lathe([(12.6,1.2,.8,.4,1.0),(13.2,1.6,1.05,.5,.8),(15.3,1.7,1.55,.6,.25),(16.1,1.35,1.3,.55,.15),(16.4,.7,.7,.35,.15)]))),("beard","head",mv(lathe([(12.3,.4,.35,.2,-1.35),(12.9,1.0,.6,.35,-1.2),(13.9,1.45,.8,.4,-.85)],0,0,True))),
 ("wreath","head",mv(lathe([(14.9,1.75,1.6,.7,.05),(15.05,2.0,1.95,.85,.05),(15.55,2.0,1.95,.85,.05),(15.7,1.75,1.6,.7,.05)])))]
P+=[(a if a!="shaft" else"lance",("weapon"),mv(m)) for a,m in spear(3.05,-1.0,1.6,18.4,.28)]
U["centaur"]=({"centaur":(None,(0,0,0)),"horse":("centaur",(0,7,0)),"tail":("horse",(0,8.4,5.7)),"body":("centaur",(0,9,Z)),"head":("body",(0,13,Z)),"arm_right":("body",(2.75,12.6,Z)),"arm_left":("body",(-2.75,12.6,Z)),"weapon":("arm_right",(2.95,10,Z-1)),
 "leg_right":("centaur",(1.25,6,-4.1)),"leg_left":("centaur",(-1.25,6,-4.1)),"leg_back_right":("centaur",(1.3,6,4.3)),"leg_back_left":("centaur",(-1.3,6,4.3))},P)
# ZEUS
P=limbs(4.0,lambda c:lathe([(6.6,.65,.85,.35),(7,.9,1.1,.45),(8.3,.9,1.1,.45),(8.5,1.05,1.25,.45),(9.6,1.05,1.25,.45),(9.8,.92,1.05,.42),(11.6,1.2,1.35,.5),(12.5,1.05,1.2,.45),(13,.65,.75,.35)],c),1.5,lambda c:leg(c,5.4,.85,1.1))
P+=[("robe","body",lathe([(1.3,3.5,2.5,1),(1.7,3.55,2.55,1),(4.5,3.2,2.2,.9),(8,2.7,1.85,.75)])),("belt","body",lathe([(7.4,2.8,2.0,.8),(7.6,3.05,2.25,.85),(8.5,3.05,2.25,.85),(8.7,2.8,2.0,.8)])),
 ("torso","body",lathe([(8,2.6,1.8,.7),(10,2.85,2.0,.8),(12,3.2,2.2,.85),(12.9,2.7,1.8,.8),(13.5,1.5,1.2,.5)])),
 ("sash","body",slab([(2.0,8.2),(-.4,8.2),(-3.3,12.2),(-2.9,13.2),(-1.6,13.4)],"z",[(-1.7,1),(-2.4,1),(-2.55,.94)])),
 ("cape","body",M().loft([[(-w,y,z),(-w*.45,y,z+b),(w*.45,y,z+b),(w,y,z),(w*.96,y,z+.45),(w*.45,y,z+b+.45),(-w*.45,y,z+b+.45),(-w*.96,y,z+.45)] for y,w,z,b in((1.2,3.9,3.1,.7),(1.6,3.9,3.05,.7),(6,3.5,2.4,.5),(11,3.2,1.95,.35),(13.2,2.6,1.3,.3))]).fix()),
 ("head","head",head(13.2,4.2,1.95,1.9)),("hair","head",lathe([(12.6,1.7,.9,.5,1.5),(13.4,2.2,1.3,.7,1.25),(16.2,2.3,1.95,.8,.45),(17.5,1.95,1.8,.8,.2),(18.1,1.0,1.0,.5,.2)])),
 ("beard","head",lathe([(11.2,.35,.3,.18,-2.3),(12.2,1.05,.7,.35,-2.1),(13.5,1.75,1.05,.5,-1.65),(14.5,1.95,1.1,.5,-1.45),(14.8,1.8,.9,.4,-1.4)],0,0,True)),
 ("crown","head",lathe([(16.1,2.25,1.95,.8,.4),(16.2,2.5,2.2,.9,.35),(16.65,2.5,2.2,.9,.35),(16.75,2.1,1.9,.8,.35)])),]
P+=[("bolt_top","weapon",slab([(5.3,13.6),(3.0,8.2),(3.4,6.6),(5.0,7.4),(4.9,9.2)],"z",[(-1.6,.85),(-1.75,1),(-2.45,1),(-2.6,.85)])),("bolt_bottom","weapon",slab([(2.9,1.2),(3.5,5.2),(3.4,6.9),(5.0,8.0),(5.1,6.4)],"z",[(-1.54,.85),(-1.69,1),(-2.51,1),(-2.66,.85)]))]
U["zeus"]=(person("zeus",hip=5.2,wst=8,sh=12.4,neck=13.3,ax=4.0,lx=1.5,wy=7.3,wz=-2.1),P)

LAY={}
GREY=[200,186,212,176,194,206,182]
def build(n,out):
    rnd=random.Random(n);uid=lambda:str(uuid.UUID(int=rnd.getrandbits(128),version=4))
    G,parts=U[n];names=[p[0] for p in parts];assert len(set(names))==len(names)
    # texture layout: six sides per part, 2 pixels per unit, whole pixels
    J=[]
    for nm,_,m in parts:
        lo=[min(v[i] for v in m.vv) for i in range(3)];hi=[max(v[i] for v in m.vv) for i in range(3)];d=[max(1,math.ceil(2*(hi[i]-lo[i])-.2)) for i in range(3)]
        for k,w,h in(("north",d[0],d[1]),("south",d[0],d[1]),("east",d[2],d[1]),("west",d[2],d[1]),("up",d[0],d[2]),("down",d[0],d[2])):
            J.append((nm,k,w,h))
        if m.isl:J.append((nm,"in",math.ceil(2*m.isl[0]),math.ceil(2*m.isl[1])))
        m.lo,m.hi=lo,hi
    used={(nm,side(nrm([m.vv[i] for i in ids])[0])) for nm,_,m in parts for ids,u in m.f if u is None}|{(nm,"in") for nm,_,m in parts if m.isl}
    J=[j for j in J if j[:2] in used]
    def pack(W):
        # skyline, parts kept together: biggest parts first
        sky=[0]*W;R={};area={}
        for nm,k,w,h in J:area[nm]=area.get(nm,0)+w*h
        for nm,k,w,h in sorted(J,key=lambda j:(-j[3],-area[j[0]],j[0])):
            y,x=min((max(sky[x:x+w]),x) for x in range(W-w+1))
            if y+h>W:return None
            R[nm,k]=(x,y,w,h);sky[x:x+w]=[y+h]*w
        return R
    W=next(w for w in(64,128,256) if pack(w));R=pack(W)
    LAY[n]=R
    img=Image.new("RGBA",(W,W),(0,0,0,0))
    for (nm,k),(x,y,w,h) in R.items():
        g=GREY[names.index(nm)%len(GREY)]+{"up":10,"down":-26,"in":-34,"south":-8,"east":-4,"west":-4}.get(k,0);img.paste((g,g,g,255),(x,y,x+w,y+h))
    GU={g:uid() for g in G};EL=[];tree={g:[] for g in G};key=lambda i,p,L:p+"".join("abcdefghijklmnopqrstuvwxyz0123456789"[i//36**j%36] for j in range(L-1,-1,-1))
    for nm,g,m in parts:
        o=G[g][1];F={}
        for fi,(ids,uv) in enumerate(m.f):
            pts=[m.vv[i] for i in ids];k="in" if uv else side(nrm(pts)[0]);x0,y0,w,h=R[nm,k];us={}
            for j,(i,p) in enumerate(zip(ids,pts)):
                if uv:u,v=uv[j]
                else:
                    f=[(p[a]-m.lo[a])/((m.hi[a]-m.lo[a]) or 1) for a in range(3)];x,y,z=f
                    u,v={"north":(1-x,1-y),"south":(x,1-y),"east":(1-z,1-y),"west":(z,1-y),"up":(x,z),"down":(x,1-z)}[k]
                u=min(1-.02/w,max(.02/w,u));v=min(1-.02/h,max(.02/h,v));us[key(i,"v",3)]=[round((x0+u*w)/2,4),round((y0+v*h)/2,4)]
            F[key(fi,"f",7)]={"uv":us,"vertices":[key(i,"v",3) for i in ids],"texture":0}
        u=uid();tree[g].append(u)
        EL.append({"name":nm,"color":names.index(nm)%8,"origin":list(o),"rotation":[0,0,0],"export":True,"visibility":True,"locked":False,"render_order":"default","allow_mirror_modeling":True,"shading":"flat","vertices":{key(i,"v",3):[round(p[j]-o[j],4) for j in range(3)] for i,p in enumerate(m.vv)},"faces":F,"type":"mesh","uuid":u})
    gs=[]
    for i,(g,(par,piv)) in enumerate(G.items()):
        x=json.loads(json.dumps(REF["groups"][1]));x.update(name=g,uuid=GU[g],origin=list(piv),color=i%8,children=[]);gs.append(x)
    def node(g):return{"uuid":GU[g],"isOpen":True,"children":[node(c) for c in G if G[c][0]==g]+tree[g]}
    b=json.loads(json.dumps(REF));t=b["textures"][1];buf=io.BytesIO();img.save(buf,"PNG")
    t.update(name=n+".png",id="0",width=W,height=W,uv_width=W//2,uv_height=W//2,uuid=uid(),source="data:image/png;base64,"+base64.b64encode(buf.getvalue()).decode());t.pop("relative_path",None)
    b.update(name=n,elements=EL,groups=gs,outliner=[node(n)],textures=[t],animations=[],resolution={"width":W//2,"height":W//2})
    anim2.apply(b,n)
    json.dump(b,open(out,"w"),separators=(",",":"));H=max(v[1] for _,g,m in parts if g!="weapon" for v in m.vv)
    print(n,"parts",len(parts),"faces",sum(len(m.f) for *_,m in parts),"texture",W,"height %.1f"%H,"filled %d%%"%(100*sum(w*h for _,_,w,h in R.values())/W/W))
if __name__=="__main__":
    for n in U:build(n,f"/tmp/u/sharp/{n}.bbmodel")
