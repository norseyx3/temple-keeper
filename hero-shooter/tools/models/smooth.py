"""The sixteen, rounded. python3 tools/models/smooth.py [names]  then  godot --headless --import"""
import sys,os,math,numpy as np
from sculpt import *
HERE=os.path.dirname(os.path.abspath(__file__));FIGS={}
def fig(f):FIGS[f.__name__]=f;return f
GOLD=(232,178,72);BRONZE=(196,128,70);STEEL=(168,178,196);IRON=(92,94,112);LEATHER=(120,76,48);WOOD=(126,84,54);BONE=(236,226,204)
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
    def arms(s,skin=None,fore=None,upper=None):
        k=s.k;f=1-.18*s.soft;x=s.sx;S,E,W=s.sho,s.elb,s.wri;sk=skin or s.skin
        up=union([ball((x+.02,S-.12,0),(.62*k*f,.66*k*f,.62*k*f)),limb((x+.06,S-.3,0),(x+.2,E,.12),.50*k*f,.38*k*f),ball((x+.12,S-1.05,-.12),(.44*k*f,.75,.46*k*f))],.35)
        lo=union([limb((x+.2,E,.12),(x+.28,W,-.42),.38*k*f,.27*k*f),ball((x+.22,E-.6,-.02),(.41*k*f,.72,.42*k*f))],.3)
        s.upper=up;s.lower=lo;s.both("arm_%s","arm",union([up,lo],.25),sk,"skin")
        s.hands(sk)
    def hands(s,col,kind="skin",big=1.):
        q=s.fist*big*(.86+.16*s.k)*(1-.12*s.soft);c=s.hand;p=[ball(c+A(.02,.12,.12)*q,A(.27,.36,.33)*q)]
        for i in range(4):   # four fingers wrapped round what the hand holds
            y=c[1]+(.27-.185*i)*q;x=c[0];p.append(curve([(x+.24*q,y+.05*q,c[2]+.1*q),(x+.22*q,y,c[2]-.24*q),(x-.05*q,y-.02*q,c[2]-.36*q),(x-.22*q,y-.02*q,c[2]-.16*q)],[.115*q,.12*q,.115*q,.095*q],4))
        t=curve([(c[0]-.18*q,c[1]+.3*q,c[2]+.14*q),(c[0]-.3*q,c[1]+.22*q,c[2]-.12*q),(c[0]-.2*q,c[1]+.12*q,c[2]-.36*q)],[.13*q,.125*q,.1*q],4)
        s.both("arm_%s","hand",union([union(p,.07),t],.09),col,kind,cell=.075)
    def legs(s,skin=None,hide=None,boot=None,kind="leather",shin=True,high=1.6,sole=None):
        k=s.k;f=1+.06*s.soft;x=s.hx;H,K=s.hipy,s.knee;sk=skin or s.skin
        s.thigh=union([limb((x,H-.1,0),(x*1.02,K,-.05),.68*k*f,.44*k),ball((x,H-1.3,-.08),(.62*k*f,1.2,.62*k*f))],.3)
        s.calf=union([limb((x*1.02,K,-.05),(x*1.05,.55,.08),.43*k,.27*k),ball((x*1.03,K-1.05,.14),(.42*k,.95,.44*k))],.3)
        s.both("leg_%s","thigh",s.thigh if hide is None else both(s.thigh,slab(-9,hide),.1),sk,"skin")   # nothing under a skirt that could poke through it
        if shin:s.both("shin_%s","shin",s.calf,sk,"skin")
        c=boot or sk;kd=kind if boot else "skin";X=x*1.05;g=.92+.1*k
        foot=union([ball((X,.42,.28),A(.40,.42,.46)*g),ball((X+.03,.30,-.52),A(.44,.30,.66)*g),limb((X,.5,.12),(X,1.0,.1),.36*g,.34*k)],.35);foot=cut(foot,slab(-9,.02),.05)
        s.foot=foot
        if boot:
            s.boot=union([foot,both(grow(s.calf,.12),slab(.4,high),.1)],.2);s.both("shin_%s","boot",s.boot,c,kd)
            s.both("shin_%s","sole",both(grow(foot,.07),slab(-.02,.17),.05),sole or tuple(int(v*.55) for v in c),kd)
        else:s.both("shin_%s","foot",foot,c,kd)
    def chest(s,col,kind="cloth",bust=None,waist=1.):
        k=s.k;so=s.soft;S,P=s.sho,s.pel;x=s.sx
        p=[ball((0,S-.95,.02),((x-.28),1.25,.86*k)),ball((0,P+.35,0),((1.02+.10*so)*(.72+.28*k),.95,.80*k)),limb((0,P+.4,0),(0,S-.6,0),.92*k*waist*(1-.12*so),1.0*k),limb((-x+.45,S-.18,.05),(x-.45,S-.18,.05),.5*k,.5*k)]
        s.trunk=union(p,.7)
        if so>.3:s.trunk=union([s.trunk,pair(ball((.46,S-1.12,-.62),(.50,.48,.46)),.25)],.3)
        else:s.trunk=union([s.trunk,pair(ball((.55*k,S-.85,-.55*k),(.62*k,.48,.38*k)),.25)],.3)
        s.add("body","torso",s.trunk,col,kind);s.throat=limb((0,S-.1,.08),(0,s.neck+.5,.0),.46*(.8+.2*k)*(1-.16*so),.40*(.8+.2*k)*(1-.14*so))
        s.add("body","neck_skin",union([s.throat,ball((0,S+.02,.06),(.95*k,.34,.52*k))],.4),s.skin,"skin")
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
        ex=.45*w;ez=s.front(ex,s.eye);E=[];h=.31*eye*(1+.08*so);
        s.add("head","eyes",pair(ball((ex,s.eye,ez+.13),(.29*eye,h,.21),(0,-14,0))),white,"glow" if glow else "gloss",cell=.05)
        if iris:
            iz=s.front(ex-.02,s.eye,pair(ball((ex,s.eye,ez+.13),(.29*eye,h,.21),(0,-14,0))))
            s.add("head","iris",pair(ball((ex-.02,s.eye,iz+.045),(.17*eye,.21*eye,.075),(0,-12,0))),iris,"gloss",cell=.035,to=tuple(min(255,int(v*1.5+30)) for v in iris),fade=.7)
            s.add("head","pupil",pair(ball((ex-.02,s.eye,iz+.0),(.085*eye,.115*eye,.06),(0,-12,0))),(22,18,28),"gloss",cell=.03)
            s.add("head","glint",union([ball((k*ex+.045,s.eye+.085*eye,iz-.045),(.045*eye,.05*eye,.03)) for k in(1,-1)],0),(255,255,255),"glow",cell=.02)
        # upper lid: a dark curve over the eye, thicker with lashes
        lid=[(ex-.30*eye,s.eye+.05*eye),(ex-.12*eye,s.eye+.27*eye),(ex+.12*eye,s.eye+.28*eye),(ex+.31*eye,s.eye+.09*eye)]
        big=union([s.face,pair(ball((ex,s.eye,ez+.13),(.30*eye,h+.01,.22),(0,-14,0)))],.02);P=[(x,y,s.front(x,y,big)+.0) for x,y in lid];r=.055 if lash is None else .075
        if lash:P[-1]=(P[-1][0]+.12,P[-1][1]+.05,P[-1][2]+.06)
        s.add("head","lids",pair(curve(P,[.03,r,r*1.1,.03])),lash or tuple(int(v*.42) for v in sk),"skin",cell=.035)
        if brow:
            B=[(ex-.30,s.eye+.42-brow_tilt),(ex+.02,s.eye+.52),(ex+.36,s.eye+.42+brow_tilt*.6)];t=.075*(1-.35*so)+.02*age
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
        s.fold=s.sho-(s.sho-max(f.lo[1],0.))*part;s.joint("cape","body",(0,s.sho+.15,.95));s.joint("cape_tip","cape",(0,s.fold,1.5))
    s.add("cape",name,both(f,slab(s.fold-.3,99),.03),col,"cloth",to=tuple((a+b)//2 for a,b in zip(col,to)) if to else None,fade=.7,**k)
    s.add("cape_tip",name+"_tip",both(f,slab(-99,s.fold+.3),.03),tuple((a+b)//2 for a,b in zip(col,to)) if to else col,"cloth",to=to,fade=.8,**k)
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
