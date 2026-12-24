"""The sixteen, rounded. python3 tools/models/smooth.py [names]  then  godot --headless --import"""
import sys,os,math,numpy as np
from sculpt import *
HERE=os.path.dirname(os.path.abspath(__file__));FIGS={}
def fig(f):FIGS[f.__name__]=f;return f
GOLD=(232,178,72);BRONZE=(196,128,70);STEEL=(168,178,196);IRON=(92,94,112);LEATHER=(120,76,48);WOOD=(126,84,54);BONE=(236,226,204)
SWAY=("chiton","strip","skirt","petals","robe","tabard","kilt","tunic","loincloth","gown","flap","apron","tasset")   # what hangs from the belt and has to give way to the legs
class Person(Fig):
    """A body with good proportions, five and a half heads tall. bulk: how broad, soft: rounder hips and slimmer arms"""
    def __init__(s,name,skin,bulk=1.,soft=0.,tall=1.,hips=.85,shoulder=None,fist=1.):
        super().__init__(HERE+"/rigs/%s.glb"%name);s.name=name;s.skin=skin;s.k=bulk;s.soft=soft;b=bulk;L=tall
        s.hipy=7.0*L;s.pel=7.3*L;s.sho=11.05*L;s.neck=11.75*L;s.sx=shoulder or 1.55+.45*b;s.hx=hips*(.75+.25*b);s.fist=fist
        s.elb=s.sho-2.05*L;s.wri=s.sho-3.95*L;s.knee=3.75*L;s.top=s.neck+2.65;s.eye=s.neck+1.28
        a=s.at;a["body"]=A(0,s.pel,0);a["head"]=A(0,s.neck,0)
        for k,g in((1,"right"),(-1,"left")):
            a["arm_"+g]=A(k*s.sx,s.sho,0);a["leg_"+g]=A(k*s.hx,s.hipy,0);s.joint("shin_"+g,"leg_"+g,(k*s.hx*1.02,s.knee,-.05))
        s.hand=A(s.sx+.28,s.wri-.55,-.62)
    painted=True;trim="key";emblem=None;cape_trim=None
    def finish(s,node,name,kind,p):
        import paint as Paint;W=[];y0,y1=p[:,1].min(),p[:,1].max();at=s.at["body"]
        if name.endswith("_hem") or name=="strip":W.append(lambda p,n,c,h:Paint.border(p,c,h,at,y0,y1,s.trim,c.mean(0)))
        if node=="cape_tip" and s.cape_trim:
            m=p[:,1]<y0+1.6;lowx=p[m];xs=np.linspace(p[:,0].min(),p[:,0].max(),25);ed=[lowx[np.abs(lowx[:,0]-x)<.25][:,1].min() if (np.abs(lowx[:,0]-x)<.25).any() else y0 for x in xs];ed=np.convolve(np.pad(ed,2,"edge"),np.ones(5)/5,"valid")
            W.append(lambda p,n,c,h:Paint.curved_border(p,c,h,np.interp(p[:,0],xs,ed)+.22,.62 if s.k>1.2 else .5,s.trim,s.cape_trim,np.asarray(s.cape_trim)*A(.40,.32,.42),1))
        if node in("cape","cape_tip") and s.emblem:pic,at_,size,ink=s.emblem;W.append(lambda p,n,c,h:Paint.stamp(p,n,c,h,at_,size,pic,ink))
        co="hair" if s.name=="achilles" and name=="plume" else "fur" if s.name=="hun_batz" and kind in("skin","hair") and node!="head" or name=="fur" else "feather" if kind in("cloth","hair") and name.split("_")[0] in("plume","feather","feathers") and s.name!="achilles" or (s.name in("ah_puch","xochipilli") and node in("cape","cape_tip")) else None
        return {"work":W,"sway":s if node=="body" and name.split("_")[0] in SWAY else None,"coat":co,"span":(s.cape_lo,s.cape_hi) if node in("cape","cape_tip") else None,"falls":node in("cape","cape_tip") or name in("robe","skirt","chiton","petals","tabard")}
    def grip(s,side=1,at=None):s.at["weapon"]=at if at is not None else s.hand*A(side,1,1)
    def fix(s):   # joints were moved: write them back
        N=s.J["nodes"];ids={n["name"]:i for i,n in enumerate(N) if "mesh" not in n};par={c:i for i,n in enumerate(N) for c in n.get("children",[])};moved={}
        for n,i in ids.items():
            t=s.at[n]-(s.at[N[par[i]]["name"]] if i in par else 0);N[i]["translation"]=(t/16).tolist();moved[i]=t/16
        # position tracks were written around the old joint
        for a in s.J["animations"]:
            for c in a["channels"]:
                assert c["target"]["path"]!="translation" or c["target"]["node"] not in par,(s.name,a["name"],N[c["target"]["node"]]["name"])
    def save(s,out,detail=.6):s.fix();return super().save(out,detail)
    # ----- limbs -----
    def arms(s,skin=None,fore=None,upper=None):   # muscles meet in creases (small joins), so light has something to catch
        k=s.k;so=s.soft;f=1-.18*so;x=s.sx;S,E,W=s.sho,s.elb,s.wri;sk=skin or s.skin;m=.10+.22*so;F=k*f
        up=union([ball((x-.02,S-.24,0),(.68*F,.82*F,.70*F),(0,0,14)),ball((x-.34*F,S-.06,.04),(.55*F,.46*F,.50*F),(0,0,-14)),limb((x+.10,S-.4,0),(x+.2,E,.12),.42*F,.33*F),ball((x+.14,S-1.18,-.20*F),(.42*F,.74,.40*F)),ball((x+.18,S-1.05,.24*F),(.42*F,.82,.38*F)),ball((x+.2,E,.16),(.36*F,.34,.36*F))],m)
        lo=union([limb((x+.2,E,.12),(x+.28,W,-.42),.34*F,.25*F),ball((x+.34,E-.62,-.02),(.36*F,.84,.40*F),(8,0,0)),ball((x+.10,E-.70,-.10),(.32*F,.74,.36*F),(10,0,0))],m)
        s.upper=up;s.lower=lo;s.both("arm_%s","arm",union([up,lo],.12),sk,"skin",cell=.1)
        s.hands(sk)
    def hands(s,col,kind="skin",big=1.):   # broad, with flat knuckles and separate fingers
        q=s.fist*big*(1.02+.18*s.k)*(1-.14*s.soft);c=s.hand;p=[box(c+A(.03,.06,.14)*q,A(.25,.37,.30)*q,.13*q,(0,0,-4)),box(c+A(.20,.10,-.04)*q,A(.11,.36,.24)*q,.09*q)]
        fi=[]
        for i in range(4):
            y=c[1]+(.29-.195*i)*q;x=c[0];r=(1.,1.05,1.,.86)[i];fi.append(curve([(x+.27*q,y+.05*q,c[2]+.02*q),(x+.27*q,y,c[2]-.30*q),(x+.02*q,y-.02*q,c[2]-.43*q),(x-.20*q,y-.02*q,c[2]-.24*q)],[.112*q*r,.118*q*r,.108*q*r,.09*q*r],4))
        t=curve([(c[0]-.14*q,c[1]+.30*q,c[2]+.16*q),(c[0]-.32*q,c[1]+.26*q,c[2]-.12*q),(c[0]-.20*q,c[1]+.18*q,c[2]-.42*q)],[.15*q,.14*q,.10*q],4)
        s.both("arm_%s","hand",union([union(p,.06),union(fi,.012),t],.045),col,kind,cell=.07)
    def legs(s,skin=None,hide=None,boot=None,kind="leather",shin=True,high=1.6,sole=None):
        k=s.k;so=s.soft;f=1+.06*so;x=s.hx;H,K=s.hipy,s.knee;sk=skin or s.skin;m=.12+.2*so
        s.thigh=union([limb((x,H-.1,0),(x*1.02,K,-.05),.64*k*f,.38*k),ball((x+.12,H-1.45,-.16),(.52*k*f,1.45,.52*k*f)),ball((x-.10,H-1.5,.14),(.50*k*f,1.4,.50*k*f))],m)
        s.calf=union([limb((x*1.02,K,-.05),(x*1.05,.55,.08),.38*k,.23*k),ball((x*1.03,K-1.0,.22),(.42*k,.92,.42*k)),ball((x*1.02,K-.02,-.22),(.29*k,.34,.24*k)),limb((x*1.03,K-.4,-.24),(x*1.05,.9,-.10),.17*k,.13*k)],m)
        s.both("leg_%s","thigh",s.thigh if hide is None else both(s.thigh,slab(-9,hide),.1),sk,"skin")   # nothing under a skirt that could poke through it
        if shin:s.both("shin_%s","shin",s.calf,sk,"skin",cell=.1)
        c=boot or sk;kd=kind if boot else "skin";X=x*1.05;g=.98+.12*k;sandal=boot and kind=="leather" and high<=1.05 and so<.5
        foot=union([ball((X,.42,.30),A(.36,.42,.42)*g),ball((X+.03,.34,-.44),A(.40,.32,.62)*g),box((X+.04,.24,-.86),A(.37,.20,.30)*g,.17),limb((X,.5,.14),(X,1.1,.1),.33*g,.27*k)],.22);foot=cut(foot,slab(-9,.10),.03)
        s.foot=foot;under=both(union([ball((X,.1,.30),A(.44,.6,.50)*g),box((X+.04,.1,-.55),A(.46,.5,.72)*g,.36)],.15),slab(-.02,.15),.03);dk=sole or tuple(int(v*.55) for v in c)
        if sandal:   # bare foot, sole and straps
            s.boot=foot
            if shin:s.both("shin_%s","foot",foot,sk,"skin",cell=.08)
            else:s.both("shin_%s","foot",union([foot,both(s.calf,slab(.5,1.75),.1)],.15),sk,"skin",cell=.08)
            s.both("shin_%s","sole",under,dk,kd,cell=.08)
            st=[both(grow(foot,.07),slab(z0-.13,z0+.13,(0,sl)),.03) for z0,sl in((.98,.15),)]+[both(grow(foot,.07),half((0,a,1),b),.03) for a,b in()]
            st+=[both(both(grow(foot,.075),box((X,.5,z0),(1.,1.,.13),.03,(tl,0,0)),.03),slab(.05,3),.02) for z0,tl in((-.72,0),(-.30,-14))]+[both(both(grow(foot,.075),box((X,.7,-.12),(.11,.9,.75),.03),.03),half((0,0,1),.15),.02),both(both(grow(foot,.075),box((X,.55,.62),(.16,.7,.4),.03),.03),slab(.05,1.1),.02)]
            s.both("shin_%s","boot",union(st,.02),c,kd,cell=.07)
        elif boot:
            bt=union([foot,both(grow(s.calf,.11),slab(.4,high),.05)],.14);cuff=both(grow(s.calf,.20),slab(high-.30,high+.02),.04);s.boot=bt
            s.both("shin_%s","boot",bt,c,kd,cell=.1);s.both("shin_%s","sole",under,dk,kd,cell=.08)
            if high>.9:s.both("shin_%s","cuff",cuff,tuple(min(255,int(v*1.18+8)) for v in c),kd,cell=.08)
            s.both("shin_%s","strap",both(grow(bt,.05),slab(.78,1.0,(0,-.35)),.03),dk,kd,cell=.07)
        else:s.both("shin_%s","foot",foot,c,kd,cell=.08)
    def chest(s,col,kind="cloth",bust=None,waist=1.):
        k=s.k;so=s.soft;S,P=s.sho,s.pel;x=s.sx;lean=1-.13*(1-so)   # broad above, narrow at the waist
        p=[ball((0,S-.95,.04),((x-.22),1.2,.86*k)),ball((0,P+.30,0),((1.02+.10*so)*(.72+.28*k),.90,.78*k)),limb((0,P+.4,0),(0,S-.6,0),.88*k*waist*(1-.12*so)*lean,1.0*k),limb((-x+.22,S-.24,.10),(x-.22,S-.24,.10),.50*k,.50*k)]
        s.trunk=union(p,.55)
        if so>.3:s.trunk=union([s.trunk,pair(ball((.46,S-1.12,-.62),(.50,.48,.46)),.25)],.3)
        else:
            s.trunk=union([s.trunk,pair(ball((.60*k,S-.90,-.50*k),(.70*k,.50,.42*k),(0,0,-10)),.04),pair(ball((.95*k,S-1.3,.20),(.52*k,1.0,.62*k),(0,0,-8)),0)],.10)   # chest and back muscles
            if kind=="skin":
                g=[limb((0,S-.55,-1.3*k),(0,P+.75,-1.15*k),.09,.07)]+[limb((-.42*k,y,-1.22*k),(.42*k,y,-1.22*k),.06,.06) for y in(S-1.95,S-2.5)]
                fr=union([s.trunk,pair(ball((.23*k,(S+P)/2-.25,-.62*k),(.27*k,1.15,.40*k)),.02)],.08);s.trunk=cut(fr,union([moved(q,(0,0,.0)) for q in g],.03),.10)
        s.add("body","torso",s.trunk,col,kind,cell=.1 if kind=="skin" else None);s.throat=limb((0,S-.1,.08),(0,s.neck+.5,.0),.46*(.8+.2*k)*(1-.16*so),.40*(.8+.2*k)*(1-.14*so))
        nk=[s.throat,ball((0,S+.02,.06),(.95*k,.34,.52*k))]
        s.add("body","neck_skin",union([union(nk,.4),pair(limb((.12,S-.02,-.42*k),(.95*k,S+.16,-.34*k),.10,.08),0),pair(limb((.12,S,-.36*k),(.34,s.neck+.55,.05),.10,.10),0)],.10),s.skin,"skin",cell=.09)
    # ----- the head -----
    def front(s,x,y,sh=None,z0=-3.5):   # where the face is, straight ahead of (x,y)
        sh=sh or s.face;z=z0
        for _ in range(60):
            d=float(sh(A([x,y,z]))[0])
            if d<.004:break
            z+=d*.8
            if z>.4:return .4   # beside it
        return z
    def head(s,iris=(90,130,60),brow=(60,40,34),lip=None,jaw=1.,wide=1.,lash=None,age=0,nose=1.,eye=1.,smile=.06,skin=None,brow_tilt=.05,ears=True,white=(250,248,244),glow=False):
        n=s.neck;w=wide;sk=skin or s.skin;so=s.soft
        skull=ball((0,n+1.48,.10),(1.06*w,1.18,1.14));j=union([ball((0,n+.72,-.20),(.80*w*jaw,.66,.80)),ball((0,n+.38,-.62),(.34*jaw,.26,.30))],.45)
        cheek=pair(ball((.56*w,n+.92,-.62),(.36,.32,.32)),.1);brw=pair(ball((.42*w,n+1.60,-.90),(.36,.16,.20)),.15)
        s.face=union([skull,j,cheek,brw],.42);s.face=cut(s.face,pair(ball((.45*w,s.eye,-1.32),(.30*eye,.27*eye,.30))),.22)
        nz=s.front(0,n+1.02);f=union([s.face,limb((0,n+1.32,nz+.06),(0,n+.98,nz-.19*nose),.085,.125*nose),pair(ball((.10*nose,n+.93,nz-.05*nose),.085*nose),.05)],.14)
        if ears:f=union([f,pair(cut(ball((1.05*w,n+1.12,.12),(.15,.33,.24),(0,-18,8)),ball((1.24*w,n+1.14,-.02),(.10,.19,.12)),.08),0)],.1)
        col=np.array(sk,float)
        def paint(p,nn,c):
            for x in(-.6,.6):
                d=length((p-A(x*w,n+.86,-.95))/A(.42,.30,.5));c=c+(col*A(1.04,.80,.76)-c)*(np.clip(1-d,0,1)*(.55+.3*so))[:,None]
            return c
        s.add("head","head",f,sk,"skin",cell=.085,paint=paint);s.skull=f
        # calm eyes: lids rest on the iris, the colour is soft and little white shows
        ex=.45*w;ez=s.front(ex,s.eye);h=.27*eye*(1+.08*so);R=A(.28*eye,h,.21);ball_=pair(ball((ex,s.eye,ez+.13),R,(0,-14,0)))
        s.add("head","eyes",ball_,white if glow else tuple(int(v*.93) for v in white),"glow" if glow else "gloss",cell=.05)
        if iris:
            g=sum(iris)/3;soft=tuple(int((g+(v-g)*.62)*.80) for v in iris);iz=s.front(ex-.02,s.eye-.02,ball_)
            s.add("head","iris",pair(ball((ex-.02,s.eye-.02,iz+.045),(.175*eye,.20*eye,.075),(0,-12,0))),soft,"gloss",cell=.035,to=tuple(min(255,int(v*1.22+16)) for v in soft),fade=.7)
            s.add("head","pupil",pair(ball((ex-.02,s.eye-.02,iz+.0),(.092*eye,.112*eye,.06),(0,-12,0))),(38,30,40),"gloss",cell=.03)
            s.add("head","glint",union([ball((k*ex+.045,s.eye+.045*eye,iz-.045),(.032*eye,.036*eye,.03)) for k in(1,-1)],0),(244,240,236),"glow",cell=.02)
        edge=s.eye+.095*eye;up=pair(both(ball((ex,s.eye,ez+.13),R+.045,(0,-14,0)),half((.10,-1,0),-(edge)+.10*ex),.02))
        if not glow:s.add("head","eyelid",up,tuple(int(v*.94) for v in sk),"skin",cell=.045)
        # the line of the lashes, along the lid's edge
        lid=[(ex-.29*eye,s.eye+.0*eye),(ex-.13*eye,edge),(ex+.12*eye,edge+.02),(ex+.30*eye,s.eye+.045*eye)]
        big=union([s.face,pair(ball((ex,s.eye,ez+.13),R+.045,(0,-14,0)))],.02);P=[(x,y,s.front(x,y,big)+.01) for x,y in lid];r=.036 if lash is None else .055
        if lash:P[-1]=(P[-1][0]+.10,P[-1][1]+.05,P[-1][2]+.06)
        s.add("head","lids",pair(curve(P,[.02,r,r*1.1,.02])),lash or tuple(int(v*.46) for v in sk),"skin",cell=.032)
        if brow:
            tl=brow_tilt*.35;B=[(ex-.28,s.eye+.45-tl),(ex+.02,s.eye+.545),(ex+.36,s.eye+.45+tl*.4)];t=.062*(1-.35*so)+.018*age
            s.add("head","brow",pair(curve([(x,y,s.front(x,y)-.02) for x,y in B],[t,t*1.1,t*.5])),brow,"hair",cell=.045)
        m=n+.60;W=.27*(1-.1*so);L=[(-W,m+smile),(-W*.45,m),(W*.45,m),(W,m+smile)];Q=[(x,y,s.front(x,y,f)+.012) for x,y in L]
        if lip:
            s.add("head","lips",union([curve([(x,y+.035,z) for x,y,z in Q],[.02,.065,.065,.02]),curve([(x*.8,y-.055,z-.0) for x,y,z in Q],[.02,.08,.08,.02])],.03),lip,"skin",cell=.035)
        s.add("head","mouth",curve([(x,y,z-(.045 if lip else 0)) for x,y,z in Q],[.018,.032,.032,.018]),tuple(int(v*.4) for v in (lip or sk)),"skin",cell=.025)
    def cap(s,out=.22,line=.35,back=-.2,side=.1):   # hair close to the skull: how far out, the hair line, how low at the back
        n=s.neck;sk=ball((0,n+1.52,.12),(1.10+out,1.20+out,1.18+out));front=half((0,-.42,-1),.62 -.42*(n+1.5)+line*0);
        return cut(sk,both(box((0,n+.35+line,-1.3),(1.0,1.15,1.35),.45),slab(-9,n+1.98),.2),.22)
def lock(pts,r,tip=.03,flat=None):   # a lock of hair, thick in the middle
    n=len(pts);return curve(pts,[r*(.75 if i==0 else 1.) if i<n-1 else tip for i in range(n)])
def leaf(c,l,w,ang,thick=.06):return both(ball(c,(w,l,thick*2),ang),ball(c,(w,l,thick*2),ang),0)
def flower(c,r,ang=None,n=5,lift=.35):   # petals round a middle, facing along -Z before turning
    M=rot(*(ang or(0,0,0)));P=[]
    for i in range(n):
        a=2*math.pi*i/n;d=M@A(math.sin(a)*r*.62,math.cos(a)*r*.62,-lift*r*.3);P.append(ball(A(*c)+d,(r*.46,r*.46,r*.24),ang))
    return union(P,.06*r)

def skirt(s,name,col,to,low,rx=(1.9,1.35),rz=(1.6,1.02),wave=(13,.12),hem=None,hem_col=GOLD,hem_tall=.36,cell=.12):   # from the belt down to `low`
    y0=s.pel+.35;c=(y0+low)/2;h=(y0-low)/2;t=tube((0,c,0),(-h,-h*.1,h),(rx[0],(rx[0]+rx[1])*.53,rx[1]),(rz[0],(rz[0]+rz[1])*.53,rz[1]),.09,wave=wave)
    s.add("body",name,t,col,"cloth",to=to,fade=.8,cell=cell)
    if hem_col:s.add("body",name+"_hem",both(grow(t,.05),slab(low+.03,low+.03+hem_tall),.05),hem_col,"cloth",cell=.1)
    return t
def hang(s,f,col,to,part=.5,name="cape",**k):   # a cloak in two halves: one swings from the shoulders, the other from the first. fighter_model.gd moves them
    if "cape" not in s.at:
        s.cape_lo,s.cape_hi=max(f.lo[1],0.),f.hi[1]
        s.fold=s.sho-(s.sho-max(f.lo[1],0.))*part;s.joint("cape","body",(0,s.sho+.15,.95));s.joint("cape_tip","cape",(0,s.fold,1.5))
    s.add("cape",name,both(f,slab(s.fold-.3,99),.03),col,"cloth",to=to,fade=.8,**k)
    s.add("cape_tip",name+"_tip",both(f,slab(-99,s.fold+.3),.03),col,"cloth",to=to,fade=.8,**k)
def emblem(s,polys,cuts=(),y=6.6,size=1.4,ink=(250,212,110)):   # painted on the back of the cloak; call before cape()
    import paint as Paint;s.emblem=(Paint.drawing(polys,cuts),(0,y),size,ink)
SKULL=([(0,.22,.62),[(-.36,-.2),(.36,-.2),(.30,-.78),(-.30,-.78)]],[(-.25,.12,.18),(.25,.12,.18),[(0,-.02),(-.09,-.24),(.09,-.24)],[(-.13,-.5),(-.09,-.5),(-.09,-.8),(-.13,-.8)],[(.13,-.5),(.09,-.5),(.09,-.8),(.13,-.8)]])
SUN=([(0,0,.42)]+[[(math.sin(a-.16)*.5,math.cos(a-.16)*.5),(math.sin(a)*.97,math.cos(a)*.97),(math.sin(a+.16)*.5,math.cos(a+.16)*.5)] for a in np.arange(12)*math.pi/6],[])
SNAKE=([(math.sin(a)*.72,math.cos(a)*.72,.05+.13*(a/5.6)) for a in np.linspace(0,5.6,90)]+[[(-.70,.36),(-.50,.86),(-.10,.70),(-.36,.40)]],[(-.38,.62,.06)])
def cape(s,col,to,low=1.2,wide=1.,top=None,y=None):
    y=y or s.sho+.2;w=wide;P=[curve([(x*.8*w,y,.8),(x*1.0*w,y-2.2,1.45),(x*1.15*w,(y+low)/2-1.,1.85),(x*1.3*w,low,2.35)],[.32,.42,.46,.40]) for x in(-1.35,-.45,.45,1.35)]
    hang(s,union(P,1.2),col,to,cell=.17)
def collar(s,cols,R=1.62,step=.25,neck=.72,down=.92):   # broad collar: rings of colour round an open neck
    hole=ball((0,s.sho+.42,-.4),(neck,neck*1.05,9))
    for i,c in enumerate(cols):
        r=R-step*i;s.add("body","collar_%d"%i,cut(both(both(grow(s.trunk,.12+.045*i),ball((0,s.sho+.12,-.05),(r*1.12,r*down,9)),.05),slab(s.sho-3,s.sho+.9),.05),hole,.05),c,"metal" if tuple(c)==GOLD else "gloss",cell=.1)
def belt(s,col=GOLD,kind="metal",y0=.12,y1=.62,out=.2):s.add("body","belt",band(s.trunk,s.pel+y0,s.pel+y1,out),col,kind)
def pauldrons(s,col=GOLD,kind="metal",r=1.,rim=None,drop=.3):
    x,S=s.sx+.08,s.sho;s.both("arm_%s","pauldron",both(ball((x,S-.12,0),(.92*r,.86*r,.92*r)),slab(S-drop-.12,S+3),.12),col,kind)
    s.both("arm_%s","pauldron_rim",ring((x,S-drop-.05,0),.88*r,.10*r),rim or col,kind,cell=.09)
def bracers(s,col=GOLD,kind="metal",y0=.08,y1=1.3,out=.11):s.both("arm_%s","bracer",band(s.lower,s.wri+y0,s.wri+y1,out),col,kind)
def shaft(s,lo,hi,r=.15,col=WOOD,kind="wood",name="shaft",grips=GOLD):
    x,y,z=s.at["weapon"];l=limb((x,y-lo,z),(x,y+hi,z),r,r);s.add("weapon",name,l,col,kind,cell=.1)
    if grips:s.add("weapon",name+"_rings",union([band(l,y+h,y+h+.2,.08) for h in(-lo+.1,-1.0,.9,hi-.35)],0),grips,"metal",cell=.07)
    return x,y,z
def one(n):F=FIGS[n]();tr=F.save(HERE+"/../../art/models/%s.glb"%n);return n,F.top,F.eye,tr
def main():
    import smooth_first,smooth_second,smooth_third
    here=HERE;out=here+"/../../art/models";f=here+"/../../scripts/heroes.gd"
    from multiprocessing import Pool
    with Pool(4) as po:done=po.map(one,sys.argv[1:] or list(FIGS),1)
    for n,top,eye,tr in done:
        t=open(f).read();i=t.index('\t"%s": {'%n);j=t.index('"top": ',i);k=t.index(",\n",j)
        t=t[:j]+'"top": %g, "eye": %g'%(round(top,2),round(eye,2))+t[k:];open(f,"w").write(t);print(n,tr,"triangles")
if __name__=="__main__":
    sys.modules["smooth"]=sys.modules["__main__"];main()
