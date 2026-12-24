"""The detailed look of Agon's fighters: a build of their own, gear of their own (gear.py) and painted pixels.
Everything is written in the old units (hip about 3, neck 8 on a common body); `warp` then gives each one their build.
units_heroes.py calls make(name) after filling U and COL."""
import math,json,random,uuid,io,base64,re
from PIL import Image
import units_sharp as S,anim2
D=5                       # pixels per unit
INK=(40,32,46)
def lum(c):return .3*c[0]+.59*c[1]+.11*c[2]
def sh(c,l):              # one step darker leans to violet, one step lighter to gold
    k=1+.115*l;r,g,b=(v*k for v in c)
    if l<0:r+=l*1.5;g+=l*3.0;b-=l*2.2
    else:r+=l*4;g+=l*2.5;b-=l*1.5
    return tuple(max(0,min(255,round(v))) for v in(r,g,b))
def mix(a,b,t):return tuple(round(x+(y-x)*t) for x,y in zip(a,b))
# ---------- builds: legs, torso, head, waist, shoulders, arms ----------
BUILD={"_":(1.5,1.08,.86,.92,1.05,1.12)}
def build_of(n):return BUILD.get(n,BUILD["_"])
class Warp:
    def __init__(w,n,G):
        w.ls,w.ts,w.hs,w.ww,w.sw,w.as_=build_of(n);w.G=G
        w.neck=G["head"][1][1] if "head" in G else 8;w.sh=G["arm_right"][1][1] if "arm_right" in G else w.neck;w.ax=G["arm_right"][1][0] if "arm_right" in G else 2.5
        w.hip=G["leg_right"][1][1] if "leg_right" in G else 0.
        w.wst=(w.hip+w.neck)*.45+.8
    def y(w,y):
        if y<=w.hip:return y*w.ls
        return w.hip*w.ls+(y-w.hip)*w.ts
    def wide(w,y):
        if y<=w.hip:return 1.
        if y<=w.wst:return 1+(w.ww-1)*(y-w.hip)/(w.wst-w.hip)
        if y<=w.sh:return w.ww+(w.sw-w.ww)*(y-w.wst)/(w.sh-w.wst)
        return w.sw
    def kind(w,g):
        while g is not None:
            if g in("head","arm_right","arm_left","weapon"):return g if g!="weapon" else "weapon"
            if g.startswith("leg_"):return "leg"
            p=w.G[g][0]
            if p is None or g=="body":return "body"
            g=p
        return "body"
    def pt(w,g,p):
        x,y,z=p;k=w.kind(g)
        if k=="head":return(x*w.hs,w.y(w.neck)+(y-w.neck)*w.hs,z*w.hs)
        if k in("arm_right","arm_left"):
            s=1 if k=="arm_right" else -1;return(x+s*w.ax*(w.sw-1),w.y(w.sh)+(y-w.sh)*w.as_,z)
        if k=="weapon":
            arm=w.G["weapon"][0];o=w.G["weapon"][1];q=w.pt(arm,o);return tuple(p[i]+q[i]-o[i] for i in range(3))
        if k=="leg":return(x,y*w.ls,z)
        f=w.wide(y);return(x*f,w.y(y),z*(1+(f-1)*.6))
# ---------- what a thing is made of ----------
METAL=[(231,190,86),(214,164,84),(206,212,226),(150,160,176),(160,160,170)]
HAIRY=re.compile("hair|beard|moustache|braid|curl|lick|mane|topknot|^bun|loop|fringe|ruff|fur|fleece|pelt|tail_|tail$|chin$|brow|lock|tuft")
CLOTH=re.compile("robe|gown|cape|cloak|kilt|skirt|tunic|sash|chiton|flap|scarf|mantle|hood|shawl|sleeve|lappet|wig|loincloth|loin|torso|wrap|veil|ribbon|dudou|vest|apron|stole|peplos|drape|trouser|turban|cowl")
FEATH=re.compile("wing|plume|feather|owl|down|crest|quill")
SCALY=re.compile("coil|hips|snake|scale|fin|fish")
def close(a,b,t=40):return sum(abs(x-y) for x,y in zip(a,b))<t
def is_metal(c):
    from units_poseidon import GOLD,BRONZE,IRON
    return any(close(c,m,26) for m in(GOLD,BRONZE,IRON,(206,212,226),(150,160,176),(214,164,84)))
STYLE={}                  # name -> {part: style}
SKINS={}                  # name -> colours that are skin
CULT={}                   # name -> pattern of the hems
FACE={}                   # name -> dict(eye=, brow=, lip=, lash=, marks=[...], none=True)
DECAL={}                  # name -> [(part, side, across 0..1, up 0..1, glyph, colours)]
def style(n,part,c):
    s=STYLE.get(n,{}).get(part)
    if s:return s
    if any(close(c,k,14) for k in SKINS.get(n,())):return "skin"
    if HAIRY.search(part):return "fur" if re.search("fur|fleece|pelt|ruff|tuft",part) else "hair"
    if SCALY.search(part):return "scale"
    if FEATH.search(part):return "feather"
    if CLOTH.search(part):return "cloth"
    if is_metal(c):return "metal"
    if close(c,(112,78,52),36):return "wood"
    if lum(c)>195 and max(c)-min(c)<50:return "bone"
    return "plain"
HEM={"greek":["1111111.","1.....1.","1.111.1.","1...1.1.","11111.11"],"egypt":["11.1","11.1","11.1","11.1"],"maya":["1......1","11....11","111..111","11....11","1......1"],
 "norse":["1...1...",".1.1.1.1","..1...1.",".1.1.1.1","1...1..."],"china":[".11..","1..1.","1.11.","1....",".1111"],"sea":["..11....",".1..1...","1.....11","........"],"thorn":["..1..",".111.","11.11","....."],"star":["..1...",".111..","..1...","......"]}
GLYPH={}
def rnd(*a):   # steady noise
    h=2166136261
    for x in a:
        for b in str(x).encode():h=((h^b)*16777619)&0xffffffff
    h^=h>>13;h=(h*0x5bd1e995)&0xffffffff;h^=h>>15
    return h/4294967296.
def bands(spec):return spec if isinstance(spec,list) else[(1e9,spec)]
CALM=.62           # how strongly folds, scales and fur stand out: 1 is loud. Quiet paint keeps the big shapes readable
def paint(n,part,grp,k,i,j,w,h,pos,lo,hi,spec,seed):
    """one pixel. pos: across, up (both in units); spec: bands already in warped height"""
    a,y=pos;b0=-1e9
    for top,c in spec:
        if y<top:break
        b0=top
    inner=top<1e8 or b0>-1e8;yy=(y-lo[1])/max(.01,hi[1]-lo[1]);st=style(n,part,c);l=0.;edge=min(i,w-1-i)
    flat=k in("up","down")
    if k=="down":l-=1.6
    if k=="up":l+=.7
    if not flat:l+=(yy-.5)*1.5*min(1,(hi[1]-lo[1])/2)          # light from above
    if not flat and k!="north":l-=.35
    line=not flat and inner and (0<=y-b0<1./D or (top<1e8 and 0<=top-y<1./D))
    N=rnd(seed,k,i//2,j//2)
    if st=="cloth":
        if is_metal(c) and inner and not flat:                  # a woven hem
            t=HEM[CULT.get(n,"greek")];r=int((min(top,hi[1])-y)*D);bh=max(1,int((min(top,hi[1])-max(b0,lo[1]))*D))
            if bh>=4:
                q=r-(bh-len(t))//2
                if 0<=q<len(t) and t[q][i%len(t[q])]=="1":l-=2.6
            elif i%3==0:l-=1.6
            if line:l-=1.2
        else:
            f=math.sin(a*3.1+seed%7+math.sin(y*.55+seed%5)*.8)+.45*math.sin(a*7.3+seed%11);d=.35+.9*(1-yy)
            if hi[1]-lo[1]<1.2:d*=.4
            l+=(1.1 if f>.75 else -1.5 if f<-.8 else -.5 if f<-.25 else 0)*d
            if line:l-=1.8
            if j==h-1 and not flat:l-=1.
    elif st=="metal":
        g=(a*1.1+y*1.7+seed%9)%5.2;l+=1.9 if g<.35 else 1. if g<.8 else -.8 if 2.4<g<3.2 else 0
        if not flat and w>4 and (i==0 or i==w-1):l-=1.1
        if not flat and h>4 and j==0:l+=1.6
        if not flat and h>5 and j==h-1:l-=1.8
        if line:l-=1.8
        if h>=7 and w>=9 and not flat and j in(2,h-3) and i%5==2:l+=2.2 if j==2 else -2
    elif st=="skin":
        l*=.75;l+=.5 if N>.86 else 0
        if part.startswith("arm") and not flat:
            if .60<yy<.66:l-=.9                                 # under the shoulder muscle
            if yy<.11 and k in("north","south") and i%2==1 and h>12:l-=2.2      # fingers
            if .11<=yy<.14:l-=.8
        if part.startswith("leg") and not flat:
            if k=="north" and .44<yy<.52:l+=.9 if edge>1 else 0
            if k=="north" and .40<yy<=.44:l-=1.2
            if yy<.07 and k=="north" and i%2==1:l-=2
        if part=="torso" and not flat and w>8:
            x=abs(a)/max(.01,(hi[0]-lo[0])/2) if k in("north","south") else 1
            if k=="north":
                if x<.07:l-=1.5
                if .60<yy<.65 and .1<x<.75:l-=2
                if .66<yy<.80 and .15<x<.6:l+=.7
                if yy<.55 and x<.42 and int(yy*18)%3==0:l-=1.3
            elif k=="south":
                if x<.07:l-=1.8
                if .62<yy<.8 and .3<x<.38:l-=1.3
        if line:l-=1.2
    elif st=="hair":
        s=rnd(seed,k,int(a*D+math.sin(y*.9+seed%6)*1.2));l+=1.4 if s>.78 else -1.5 if s<.3 else -.4 if s<.5 else .2
        if not flat and .62<yy<.72 and s>.35:l+=1.1
        if not flat and j==h-1 and i%2:l-=1.6
    elif st=="fur":
        r=j//3;s=rnd(seed,k,(i+r*2)//3,r);e=(i+r*2)%3;l+=(s-.5)*2.6
        if j%3==2 and e!=1:l-=1.6
        if j%3==0 and e==1:l+=1.1
    elif st=="feather":
        r=j//4;e=(i+(r%2)*2)%4;l+=(rnd(seed,k,(i+(r%2)*2)//4,r)-.5)*1.4
        if e==0:l-=1.3
        if e==2 and j%4<3:l+=1.
        if j%4==3:l-=1.7
    elif st=="scale":
        if (i+j)%6==0 or (i-j)%6==0:l-=1.5                       # lozenges, like a snake
        elif (i+j)%6 in(2,3,4) and (i-j)%6 in(3,):l+=1.4
        elif N>.8:l+=.6
    elif st=="plate":                                           # scale mail and lacquered plates
        r=j//4;e=(i+(r%2)*2)%4
        if j%4==3:l-=2.2
        elif e==0:l-=1.
        elif j%4==0:l+=1.3
        if e==2 and j%4==1:l+=1.4
    elif st=="mail":l+=1.2 if (i+j)%2==0 else -1.4
    elif st=="wood":
        s=rnd(seed,k,i,int(y*1.1+i*.3));l+=1. if s>.75 else -1.3 if s<.28 else 0
        if int(y*D)%11==0 and rnd(seed,int(y*D))>.5:l-=1.2
    elif st=="bone":
        l+=(-1.6 if rnd(seed,k,i,j//2)>.93 else 0)+(.5 if N>.8 else -.5 if N<.15 else 0)
        if line:l-=1
    elif st=="leather":
        l+=.7 if N>.8 else -.8 if N<.2 else 0
        if not flat and (j in(1,h-2) if h>5 else False) and i%3!=2:l+=2
        if not flat and (i==0 or i==w-1 or j==h-1):l-=1.4
    elif st=="web":
        if (i+j)%6==0 or (i-j)%6==0:l-=2
    elif st=="star":
        s=rnd(seed,k,i,j);l+=0
        if s>.965:return (250,244,214)
        if s>.93:return sh(c,3)
    elif st=="lava":
        g=math.sin(a*2.3+seed)+math.sin(y*2.9+a*1.3);l+=0
        if abs(g)<.22:return (255,168,60)
        if abs(g)<.4:return (214,84,40)
    elif st=="glow":
        l=1.2*math.sin(y*2.5+a*1.5)+.8
    elif st=="stripe":
        if int((y+100)*D)%6<2:l-=2.4
    else:
        l+=.8 if N>.8 else -.8 if N<.2 else 0
        if line:l-=1.2
    if not flat and w>7 and st in("cloth","skin","plain","fur","scale","plate","mail") and edge==0:l-=.7
    if st not in("glow","lava"):l*=CALM
    l=max(-4,min(4,round(l*1.5)/1.5))
    return sh(c,l)
def face(n,put,w,h,skin):
    F=FACE.get(n,{})
    if F.get("none"):return
    m=w/2;eye=F.get("eye",(70,48,38));brow=F.get("brow",(70,46,36));lip=F.get("lip");lash=F.get("lash",INK)
    r=round(h*.40);wd=3 if w>=11 else 2;gap=F.get("gap",2 if w>=11 else 1)
    for s in(1,-1):
        def X(q):return int(m+q) if s>0 else int(m-1-q)       # q pixels out from the middle
        for q in range(gap,gap+wd):put(X(q),r-1,lash)
        if F.get("lashes"):put(X(gap+wd),r-1,lash);put(X(gap+wd),r-2,lash)
        if F.get("glow"):
            for q in range(gap,gap+wd):
                for t in(0,1):put(X(q),r+t,eye if t==0 else sh(eye,1))
        else:
            for q in range(gap,gap+wd):
                for t in(0,1):put(X(q),r+t,(244,240,230))
            for t in(0,1):put(X(gap+(1 if wd==3 else 0)),r+t,eye if t else sh(eye,-2))
        if wd==3 and not F.get("glow"):put(X(gap),r+2,sh(skin,-1.2));put(X(gap+1),r+2,sh(skin,-1.2))
        t=F.get("stern",0)
        for q in range(gap-(1 if t else 0),gap+wd):put(X(q),r-3+(1 if t and q<gap+1 else 0),brow)
        if F.get("bushy"):
            for q in range(gap,gap+wd):put(X(q),r-4,brow)
        if F.get("shade"):
            for q in range(gap,gap+wd):put(X(q),r-2,F["shade"])
        for(q,t,c) in F.get("marks",()):put(X(q),r+t,c)        # both cheeks, mirrored
    for(q,t,c) in F.get("mid",()):put(int(m+q),r+t,c)
    if not F.get("nonose"):put(int(m),r+3,sh(skin,-1.8));put(int(m)-1,r+3,sh(skin,-1.2));put(int(m)-1,r+2,sh(skin,1.2))
    y=r+round(h*.29)
    if not F.get("nomouth"):
        c=lip or sh(skin,-2.6);q=1 if w<12 else 2
        for x in range(-q,q):put(int(m+x),y,c)
        if lip:
            for x in range(-q+1,q-1) if q>1 else range(-1,1):put(int(m+x),y+1,sh(lip,1.2))
        if F.get("smile"):put(int(m+q),y-1,c);put(int(m-q-1),y-1,c)
        if F.get("frown"):put(int(m+q),y+1,c);put(int(m-q-1),y+1,c)
        if F.get("fangs"):put(int(m+q)-1,y+1,(250,246,230));put(int(m-q),y+1,(250,246,230))
def pack(J):
    for W in(128,192,256,320,384,512):
        sky=[0]*W;R={};area={};ok=True
        for nm,k,w,h in J:area[nm]=area.get(nm,0)+w*h
        for nm,k,w,h in sorted(J,key=lambda j:(-j[3],-area[j[0]],j[0])):
            if w>W:ok=False;break
            best=None
            for x in range(W-w+1):
                t=max(sky[x:x+w])
                if best is None or t<best[0]:best=(t,x)
            y,x=best
            if y+h>W:ok=False;break
            R[nm,k]=(x,y,w,h);sky[x:x+w]=[y+h]*w
        if ok:return W,R
def make(n,U,COL,out):
    G,parts=U[n];wp=Warp(n,G);cols=COL[n]
    if n not in SKINS:SKINS[n]=[bands(cols['arm_right'])[0][1]]
    miss={p[0] for p in parts}^set(cols);assert not miss,(n,miss)
    G={g:(par,wp.pt(g,pv) if par is not None else pv) for g,(par,pv) in G.items()}
    rn=random.Random(n);uid=lambda:str(uuid.UUID(int=rn.getrandbits(128),version=4));names=[p[0] for p in parts];assert len(set(names))==len(names),[x for x in names if names.count(x)>1]
    new=[];spec={}
    for nm,g,m in parts:
        m.vv=[tuple(wp.pt(g,p)) for p in m.vv];new.append((nm,g,m))
        cx=sum(p[0] for p in m.vv)/len(m.vv)
        spec[nm]=[(wp.pt(g,(0,t,0))[1] if t<98 and g else 1e9,c) for t,c in bands(cols[nm])];spec[nm][-1]=(1e9,spec[nm][-1][1])
    parts=new;J=[]
    for nm,_,m in parts:
        lo=[min(v[i] for v in m.vv) for i in range(3)];hi=[max(v[i] for v in m.vv) for i in range(3)];d=[max(1,math.ceil(D*(hi[i]-lo[i])-.3)) for i in range(3)];m.lo,m.hi=lo,hi
        for k,w,h in(("north",d[0],d[1]),("south",d[0],d[1]),("east",d[2],d[1]),("west",d[2],d[1]),("up",d[0],d[2]),("down",d[0],d[2])):J.append((nm,k,w,h))
        if m.isl:J.append((nm,"in",math.ceil(2*m.isl[0]),math.ceil(2*m.isl[1])))
    used={(nm,S.side(S.nrm([m.vv[i] for i in ids])[0])) for nm,_,m in parts for ids,u in m.f if u is None}|{(nm,"in") for nm,_,m in parts if m.isl}
    W,R=pack([j for j in J if j[:2] in used]);img=Image.new("RGBA",(W,W),(0,0,0,0));px=img.load();by={p[0]:p for p in parts}
    for (nm,k),(x0,y0,w,h) in R.items():
        _,g,m=by[nm];lo,hi=m.lo,m.hi;seed=int(rnd(n,nm)*1000);dx,dy,dz=(hi[i]-lo[i] for i in range(3))
        for j in range(h):
            for i in range(w):
                f=(i+.5)/w;v=(j+.5)/h
                if k=="in":px[x0+i,y0+j]=sh(spec[nm][-1][1],-3.5)+(255,);continue
                y=hi[1]-v*dy if k in("north","south","east","west") else hi[1]-1e-6 if k=="up" else lo[1]+1e-6
                a={"north":hi[0]-f*dx,"south":lo[0]+f*dx,"east":hi[2]-f*dz,"west":lo[2]+f*dz,"up":lo[0]+f*dx,"down":lo[0]+f*dx}[k]
                px[x0+i,y0+j]=paint(n,nm,g,k,i,j,w,h,(a,y),lo,hi,spec[nm],seed)+(255,)
        def put(x,y,c):
            if 0<=x<w and 0<=y<h:px[x0+x,y0+y]=tuple(c)+(255,)
        if nm=="head" and k=="north":face(n,put,w,h,spec[nm][0][1])
        for part,sd,ca,cu,gl,pal in DECAL.get(n,()):
            if part!=nm or sd!=k:continue
            r=GLYPH[gl];gw=max(len(q) for q in r);ox=round(ca*w-gw/2);oy=round((1-cu)*h-len(r)/2)
            for jj,q in enumerate(r):
                for ii,ch in enumerate(q):
                    if ch in pal:put(ox+ii,oy+jj,pal[ch])
    GU={g:uid() for g in G};EL=[];tree={g:[] for g in G};key=lambda i,p,L:p+"".join("abcdefghijklmnopqrstuvwxyz0123456789"[i//36**j%36] for j in range(L-1,-1,-1))
    for nm,g,m in parts:
        o=G[g][1];F={}
        for fi,(ids,uv) in enumerate(m.f):
            pts=[m.vv[i] for i in ids];k="in" if uv else S.side(S.nrm(pts)[0]);x0,y0,w,h=R[nm,k];us={}
            for q,(i,p) in enumerate(zip(ids,pts)):
                if uv:u,v=uv[q]
                else:
                    x,y,z=[(p[a]-m.lo[a])/((m.hi[a]-m.lo[a]) or 1) for a in range(3)]
                    u,v={"north":(1-x,1-y),"south":(x,1-y),"east":(1-z,1-y),"west":(z,1-y),"up":(x,z),"down":(x,1-z)}[k]
                u=min(1-.02/w,max(.02/w,u));v=min(1-.02/h,max(.02/h,v));us[key(i,"v",3)]=[round((x0+u*w)/2,4),round((y0+v*h)/2,4)]
            F[key(fi,"f",7)]={"uv":us,"vertices":[key(i,"v",3) for i in ids],"texture":0}
        u=uid();tree[g].append(u)
        EL.append({"name":nm,"color":names.index(nm)%8,"origin":list(o),"rotation":[0,0,0],"export":True,"visibility":True,"locked":False,"render_order":"default","allow_mirror_modeling":True,"shading":"flat","vertices":{key(i,"v",3):[round(p[q]-o[q],4) for q in range(3)] for i,p in enumerate(m.vv)},"faces":F,"type":"mesh","uuid":u})
    REF=S.REF;gs=[]
    for i,(g,(par,piv)) in enumerate(G.items()):
        x=json.loads(json.dumps(REF["groups"][1]));x.update(name=g,uuid=GU[g],origin=list(piv),color=i%8,children=[]);gs.append(x)
    def node(g):return{"uuid":GU[g],"isOpen":True,"children":[node(c) for c in G if G[c][0]==g]+tree[g]}
    b=json.loads(json.dumps(REF));t=b["textures"][1];buf=io.BytesIO();img.save(buf,"PNG")
    t.update(name=n+".png",id="0",width=W,height=W,uv_width=W//2,uv_height=W//2,uuid=uid(),source="data:image/png;base64,"+base64.b64encode(buf.getvalue()).decode());t.pop("relative_path",None)
    b.update(name=n,elements=EL,groups=gs,outliner=[node(n)],textures=[t],animations=[],resolution={"width":W//2,"height":W//2})
    keep=S.U.get(n);S.U[n]=(G,parts);anim2.apply(b,n)
    json.dump(b,open(out,"w"),separators=(",",":"))
    hd=by.get("head") or by.get("shell");top=max(v[1] for v in hd[2].vv);eye=hd[2].lo[1]+(top-hd[2].lo[1])*.56
    print(n,"parts",len(parts),"faces",sum(len(m.f) for *_,m in parts),"texture",W,"top %.1f eye %.1f"%(top,eye),"all %.1f"%max(v[1] for _,g,m in parts if g!="weapon" for v in m.vv))
    return round(top,1),round(eye,1)
