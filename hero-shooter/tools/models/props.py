"""Smooth, rounded things: cups, altars, skulls, lanterns, the scenery. Same shapes and shading as the fighters.
  python3 tools/models/props.py [NAMES]     then  godot --headless --import
Units: 16 to the metre. Each is written to art/models/NAME.glb, where Art.prop finds it."""
import sys,os,time,random
from multiprocessing import Pool
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sculpt import *
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),"../../art/models")
GOLD=(236,184,78);STONE=(196,190,178);DARK=(74,70,82);BONE=(222,210,184);JADE=(120,255,176);BRONZE=(196,132,74);WOOD=(116,78,52);LEAF=(96,146,84);NIGHT=(48,42,58)
ALL={}
def thing(f):ALL[f.__name__]=f;return f
def rough(a,amp,freq=1.,seed=0):   # weathered: the surface wanders a little
    rng=np.random.RandomState(seed);W=[(rng.randn(3)*freq,rng.rand()*6.28,1.) for _ in range(5)]+[(rng.randn(3)*freq*2.4,rng.rand()*6.28,.4) for _ in range(4)]
    return Sh(lambda p:a(p)-amp*sum(np.sin(p@w+o)*k for w,o,k in W)/3.,a.lo-amp,a.hi+amp)
def ang(n,start=0.):return [start+2*math.pi*i/n for i in range(n)]
def spun(sh,a):   # turned round the upright axis
    c,s=math.cos(a),math.sin(a);M=A([c,0,s],[0,1,0],[-s,0,c]);K=np.array([[x,y,z] for x in(sh.lo[0],sh.hi[0]) for y in(sh.lo[1],sh.hi[1]) for z in(sh.lo[2],sh.hi[2])])@M.T
    return Sh(lambda p:sh(p@M),K.min(0),K.max(0))
def profile(ys,rs,round=.3):return tube((0,0,0),ys,rs,rs,round)
def stretched(a,k):k=A(*k);m=k.min();return Sh(lambda p:a(p/k)*m,a.lo*k,a.hi*k)

@thing
def cup(s):   # a two-handled cup, brim-full
    bowl=cut(union([ball((0,1.5,0),(6.2,5.4,6.2)),profile((-8.6,-7.8,-6.5,-3.),(3.6,3.4,1.2,1.5),.25)],1.2),union([slab(2.8,40),ball((0,2.4,0),(5.4,4.6,5.4))],.1),.3)
    s.add("root","bowl",bowl,GOLD,"metal",cell=.24,to=(190,120,56),fade=.6);s.add("root","rim",ring((0,2.8,0),5.8,.45),(255,226,140),"metal",cell=.2)
    s.add("root","nectar",disc((0,2.0,0),5.4,.5),(255,214,96),"glow",cell=.3)
    s.add("root","handles",pair(curve([(5.6,2.6,0),(8.6,3.4,0),(8.6,-.6,0),(5.0,-1.4,0)],[.6,.55,.55,.6])),GOLD,"metal",cell=.2)
    s.add("root","band",union([ball((math.sin(a)*6.05,.6,math.cos(a)*6.05),.62) for a in ang(12)],0),(230,96,80),"gloss",cell=.2)
@thing
def altar(s):
    s.add("root","step",rough(tube((0,2.4,0),(-2.4,2.4),(10.4,9.8),(10.4,9.8),.9),.08,.5),STONE,"stone",cell=.42)
    drum=tube((0,10,0),(-6,-5,0,5,6),(8.2,7.2,6.2,7.2,8.4),(8.2,7.2,6.2,7.2,8.4),.4,wave=None);fl=union([limb((math.sin(a)*7.6,5.4,math.cos(a)*7.6),(math.sin(a)*7.6,14.6,math.cos(a)*7.6),.75,.75) for a in ang(16)],0)
    s.add("root","drum",cut(drum,fl,.3),STONE,"stone",cell=.36)
    s.add("root","bowl",cut(tube((0,17.2,0),(-1.6,0,1.6),(6.,9.2,10.2),(6.,9.2,10.2),.4),ball((0,20.4,0),(8.8,3.,8.8)),.3),GOLD,"metal",cell=.36,to=(180,116,60),fade=.7)
    s.add("root","ring",ring((0,5.0,0),8.3,.6),GOLD,"metal",cell=.3);s.add("root","embers",disc((0,17.7,0),8.3,.5),(255,150,64),"glow",cell=.6)
    R=np.random.RandomState(3);C=[]   # charred lumps, with the fire showing between them
    for i in range(38):
        r=7.4*math.sqrt((i+.5)/38);a=i*2.4;C.append(spun(ball((r*math.sin(a)*1.,18.3+R.uniform(0,.9)+(1-r/7.4)*.9,r*math.cos(a)),(R.uniform(.95,1.45),R.uniform(.7,1.05),R.uniform(.8,1.2))),0))
    s.add("root","coals",rough(union(C,.0),.22,.8),(74,58,60),"stone",cell=.26,to=(150,74,46),fade=.35)
def skull_(s,k=1.,at=(0,0,0),turn=0.):
    f=lambda sh:moved(spun(stretched(sh,(k,k,k)),turn),at)
    head=union([ball((0,2.4,.6),(7.2,6.4,7.6)),box((0,-2.6,-2.6),(4.6,3.2,4.2),1.6),pair(ball((5.,-1.2,-3.4),(2.2,1.6,2.6)))],1.8)
    holes=union([pair(ball((3.,.9,-7.),(2.3,2.2,3.)),0),ball((0,-2.3,-7.2),(1.,1.5,1.6)),pair(ball((7.4,-1.6,.4),(1.6,3.,3.)))],0)
    s.add("root","skull",f(cut(head,holes,.7)),BONE,"stone",cell=.36*k,to=(170,146,124),fade=.7)
    s.add("root","jaw",f(cut(box((0,-7.,-2.),(4.2,1.7,4.4),1.),box((0,-6.2,0),(2.8,2.,5.2),.6),.4)),(204,188,160),"stone",cell=.36*k)
    s.add("root","teeth",f(union([ball((x*1.45,-5.6,-6.3+abs(x)*.42),(.66,1.1,.6)) for x in(-2.4,-1.45,-.5,.5,1.45,2.4)],0)),(244,236,214),"gloss",cell=.24*k)
    s.add("root","eyes",f(pair(ball((3.,.9,-5.),1.35))),JADE,"glow",cell=.3*k)
@thing
def skull(s):skull_(s)
def spiral(c,r,turns=1.6,th=.32,flip=1,z=0):return curve([(c[0]+flip*math.cos(t)*r*(1-t/(turns*6.9)),c[1]+math.sin(t)*r*(1-t/(turns*6.9)),z) for t in np.linspace(0,turns*6.28,14)],[th]*14,3)
@thing
def stela(s):   # a carved stone with a skull on top
    s.big=100;s.add("root","foot",rough(box((0,4,0),(13,4,13),1.6),.25,.3),(118,122,104),"stone",cell=.7)
    slabs=[box((0,42,0),(9.6,34.5,7.6),2.)];s.add("root","stone",cut(rough(slabs[0],.3,.25,3),union([box((0,42,z*8.4),(7.6,31,1.3),1.) for z in(-1,1)],0),.5),(146,148,126),"stone",cell=.62,to=(92,104,84),fade=.5)
    G=[]
    for z in(-1,1):
        for i,y in enumerate((20,33,46,59)):G+= [moved(spiral((0,0),5.,1.4,.55,1 if i%2 else -1),(0,y,z*7.2))]
        G+=[box((x*6.4,42,z*7.),(.45,29,.5),.3) for x in(-1,1)]
    s.add("root","marks",union(G,0),JADE,"glow",cell=.5);s.add("root","cap",rough(box((0,75.5,0),(12,2.4,10),1.2),.15,.3),(150,150,130),"stone",cell=.6);skull_(s,1.05,(0,87.4,0))
@thing
def runestone(s):   # leaning a little, broken at the top
    s.big=120;b=box((0,38,0),(10.5,40,7.4),4.);b=both(b,half((.35,1,.1),74),1.);b=both(b,half((-1,.18,0),15.5),1.5);b=both(b,half((1,.12,.2),14),1.5)
    s.add("root","stone",rough(b,.55,.22,5),(118,128,146),"stone",cell=.72,to=(78,84,108),fade=.6)
    s.add("root","moss",both(grow(rough(b,.55,.22,5),.35),union([ball((-6,2,-6),(9,7,7)),ball((8,0,5),(8,9,7)),ball((-3,72,3),(9,4,8))],1.),.6),(112,150,96),"cloth",cell=.7)
    L=[]
    for z in(-1,1):
        x=.75 if z<0 else -.75
        for q in([(-2,18),(-2,56)],[(-2,55),(4.5,47)],[(-2,46),(4.5,38)],[(-2,30),(4,24)]):L.append(limb((q[0][0]*x*1.3,q[0][1],z*7.6),(q[1][0]*x*1.3,q[1][1],z*7.6),.75,.75))
    s.add("root","rune",union(L,0),(150,240,255),"glow",cell=.5)
@thing
def obelisk(s):
    s.big=130;s.add("root","foot",box((0,4,0),(13,4,13),1.2),(226,196,148),"stone",cell=.7);b=box((0,52,0),(10,45,10),.9)
    for n in((1,.045,0),(-1,.045,0),(0,.045,1),(0,.045,-1)):b=both(b,half(n,10.2),.5)
    s.add("root","shaft",b,(236,208,160),"stone",cell=.75,to=(196,152,112),fade=.4)
    t=box((0,102,0),(7,9,7),.3)
    for n in((1,.42,0),(-1,.42,0),(0,.42,1),(0,.42,-1)):t=both(t,half(n,47.),.4)
    s.add("root","tip",t,(255,212,104),"metal",cell=.5);G=[]
    for z in(-1,1):
        G+=[ring((0,78,z*6.6),2.6,.5,(90,0,0)),limb((-4,70,z*7.),(4,70,z*7.),.5,.5),curve([(-4,60,z*7.4),(0,63,z*7.4),(4,60,z*7.4),(0,57.4,z*7.4),(-4,60,z*7.4)],[.45]*5),ball((0,60.2,z*7.4),1.2),limb((0,48,z*8.),(0,40,z*8.3),.5,.5),limb((-3,45,z*8.),(3,45,z*8.),.5,.5),ring((0,50.5,z*7.9),2.,.5,(90,0,0))]
        G+=[curve([(x,28,z*8.9),(x+1.6,29.4,z*8.9),(x+3.2,28,z*8.9)],[.45]*3) for x in(-5,-1.6,1.8)]+[curve([(x,24.5,z*9.1),(x+1.6,25.9,z*9.1),(x+3.2,24.5,z*9.1)],[.45]*3) for x in(-5,-1.6,1.8)]
    s.add("root","signs",union(G,0),(70,130,160),"stone",cell=.42);s.add("root","collar",box((0,93.6,0),(6.9,1.,6.9),.5),(70,130,160),"gloss",cell=.5)
@thing
def lantern(s):   # round, of red paper, with a tassel
    s.add("root","paper",tube((0,0,0),(-5,-3.4,0,3.4,5),(2.6,4.9,5.9,4.9,2.6),(2.6,4.9,5.9,4.9,2.6),.5,wave=(12,.0)),(255,132,72),"glow",cell=.4,to=(255,190,110),fade=1.)
    s.add("root","ribs",union([curve([(math.sin(a)*r,y,math.cos(a)*r) for r,y in((2.7,5),(5.,3.4),(6.,0),(5.,-3.4),(2.7,-5))],[.22]*5,4) for a in ang(8)],0),(196,70,44),"cloth",cell=.26)
    s.add("root","caps",union([disc((0,5.4,0),2.9,.7,.3),disc((0,-5.4,0),2.9,.7,.3),limb((0,6,0),(0,9,0),.35,.35)],.1),GOLD,"metal",cell=.26);s.add("root","tassel",tube((0,-9.4,0),(-3,0,3),(1.5,1.1,.5),(1.5,1.1,.5),.2,wave=(7,.16)),(216,58,52),"cloth",cell=.24)
@thing
def moonroof(s):   # a small roof with rising corners
    s.big=70
    def f(p):
        x,z=np.abs(p[...,0]),np.abs(p[...,2]);m=np.maximum(x,z);c=np.minimum(x,z)/np.maximum(m,1e-6);y=p[...,1]-.05*m*c**3*np.minimum(m,24)*.42
        w=3.+21.*(1-np.clip((y-2.6)/10.4,0,1))**1.9;a=(m-w)*.62;b=np.maximum(-y,y-13);q=np.clip(.9-np.abs(a-b),0,None)/.9;d=np.maximum(a,b)+q*q*.225;t=np.sin(np.where(x>z,p[...,2],p[...,0])*1.5)*.32*(y>.4);return d-t*.6*np.clip(y/3-.5,0,1)
    s.add("root","tiles",Sh(f,(-25,-.5,-25),(25,26,25)),(66,112,146),"gloss",cell=.42,to=(48,78,118),fade=.6);s.add("root","under",box((0,-1.2,0),(17,1.3,17),.6),(66,66,112),"wood",cell=.6)
    s.add("root","knob",union([ball((0,14.6,0),2.4),ball((0,18,0),1.5),disc((0,12.8,0),3.4,.7)],.6),GOLD,"metal",cell=.35)
@thing
def torch(s):   # held off the wall by an iron ring
    s.add("root","staff",rough(limb((0,-7,0),(0,5.4,0),1.,1.6),.12,.9),WOOD,"wood",cell=.28);s.add("root","basket",cut(tube((0,7.6,0),(-3,0,2.8),(1.8,3.9,4.4),(1.8,3.9,4.4),.4),ball((0,11.4,0),(3.7,3.4,3.7)),.3),(82,76,88),"metal",cell=.3)
    s.add("root","rings",union([ring((0,4.4,0),1.9,.45),ring((0,-3.,0),1.6,.4),ring((0,10.2,0),4.3,.5)],0),GOLD,"metal",cell=.26)
@thing
def basin(s):   # a spring's round pool, level with the floor
    s.add("root","rim",rough(ring((0,.6,0),13.4,(2.,1.5)),.12,.4),STONE,"stone",cell=.36);s.add("root","tile",ring((0,1.3,0),11.4,(.8,.7)),(70,176,190),"gloss",cell=.3);s.add("root","pool",disc((0,.8,0),11.6,.6),(190,255,244),"glow",cell=.6)
@thing
def spire(s):   # hangs from a cave's roof, ten metres long and two and a half wide
    s.big=400;P=[limb((0,4,0),(1,-150,2),20,2.2),limb((13,4,5),(12,-88,7),13,1.8),limb((-12,4,-7),(-15,-64,-6),14,1.6),limb((3,4,-14),(5,-46,-15),12,1.5)]
    r=rough(union(P,6.),1.2,.09,8);s.add("root","rock",Sh(lambda p:r(p)-.35*np.sin(p[...,1]*.16+np.sin(p[...,0]*.13+p[...,2]*.1)*2),r.lo-1,r.hi+1),(78,72,86),"stone",cell=2.,to=(120,96,120),fade=.4)
@thing
def crystal(s):
    s.big=100
    def c(h,r,a,tilt):
        b=box((0,h*.5,0),(r,h*.5,r),.12)
        for t in ang(6):b=both(b,half((math.cos(t),0,math.sin(t)),r*.86),.05);b=both(b,half((math.cos(t),.62,math.sin(t)),r*.3+h*.52),.05)
        M=rot(tilt,0,0);q=Sh(lambda p:b(p@M),(-h*.6-r,-r,-h-r),(h*.6+r,h+r,h+r));return spun(q,a)
    s.add("root","shards",union([c(30,4.4,0,4),c(20,3.2,2.,26),c(17,2.8,4.2,30),c(12,2.4,5.6,40),c(14,2.4,1.,44)],0),(130,244,190),"glow",cell=.55,to=(64,130,140),fade=.8)
@thing
def scorpion(s):
    c=(96,58,52);s.add("root","body",union([ball((0,1.4,-1),(2.,1.1,2.8)),ball((0,1.5,2.),(1.7,1.,1.6)),curve([(0,1.6,3.2),(0,2.8,5.2),(0,5.4,5.2),(0,6.6,3.)],[1.,.8,.65,.5]),pair(curve([(1.4,1.2,-2.6),(3.6,1.4,-3.8),(3.2,1.4,-6.)],[.5,.45,.8])),pair(union([limb((3.4,1.4,-6),(2.6,1.4,-8.2),.75,.2),limb((3.5,1.4,-6),(4.3,1.4,-8.),.6,.2)],.2))],.5),c,"gloss",cell=.26)
    s.add("root","legs",pair(union([path([(1.4,1.2,z),(3.6,2.2,z*1.4),(4.8,0,z*1.8)],[.35,.3,.18]) for z in(-1.6,-.4,.8,2.)],0)),(70,42,44),"gloss",cell=.24);s.add("root","sting",limb((0,6.6,3.),(0,5.8,1.2),.6,.1),(255,120,90),"glow",cell=.2)
@thing
def lotus_pad(s):
    d=cut(tube((0,0,0),(-.35,.45),(7.4,8.2),(7.4,8.2),.3),union([limb((0,0,-1),(-2.4,0,-9.5),.1,1.),limb((0,0,-1),(2.4,0,-9.5),.1,1.),box((0,0,-8),(1.6,2,4))],.6),.3);s.add("root","pad",d,(86,140,92),"gloss",cell=.4)
def petals(n,r,lean,w,h,start=0.):   # pointed, standing round the middle and leaning outwards
    b=both(ball((w*.5,h*.5,0),(w,h*.56,w*.62)),ball((-w*.5,h*.5,0),(w,h*.56,w*.62)),.1);M=rot(-lean,0,0);one=Sh(lambda p:b((p-A(0,.2,-r))@M),(-w,-1,-r-h-w),(w,h+1,1));return [spun(one,a) for a in ang(n,start)]
def lotus_(s,a,b):
    s.add("root","outer",union(petals(9,1.5,62,1.7,5.),.15),a,"cloth",cell=.26,to=b,fade=.7);s.add("root","inner",union(petals(7,.9,30,1.5,4.6,.4),.15),tuple(min(255,int(v*1.08)) for v in a),"cloth",cell=.26,to=b,fade=.6);s.add("root","heart",ball((0,2.,0),(1.,1.2,1.)),(255,214,96),"glow",cell=.26)
@thing
def lotus_blue(s):lotus_(s,(176,200,255),(96,120,220))
@thing
def lotus_white(s):lotus_(s,(255,240,246),(244,168,196))
def bloom(s,a,b,tall=8.):
    s.add("root","stem",union([curve([(0,0,0),(.5,tall*.5,.2),(0,tall,0)],[.28,.24,.22]),ball((1.5,tall*.3,.2),(1.7,.3,.7),(0,0,35)),ball((-1.4,tall*.45,0),(1.6,.3,.7),(0,20,-35))],.3),LEAF,"cloth",cell=.3)
    s.add("root","petals",union([ball((math.sin(t)*1.35,tall+.3,math.cos(t)*1.35),(1.15,.42,1.15)) for t in ang(5)],.25),a,"cloth",cell=.27,to=b,fade=.8);s.add("root","heart",ball((0,tall+.6,0),(.75,.5,.75)),(255,212,100),"glow",cell=.27)
@thing
def bloom_pink(s):bloom(s,(250,150,180),(214,90,140))
@thing
def bloom_violet(s):bloom(s,(178,150,240),(120,92,200),6.)
@thing
def bloom_gold(s):bloom(s,(250,206,110),(224,140,70),7.)
@thing
def bloom_white(s):bloom(s,(244,240,250),(186,180,214),9.)
@thing
def jaguar(s):   # the gate to Xibalba: an upper jaw with teeth over your head, thirteen metres wide
    s.big=300;st=(132,128,102);R=lambda a,k=0:rough(a,.7,.07,k)
    head=union([box((0,118,0),(70,24,34),14),box((0,92,0),(48,10,33),7),ball((0,144,0),(56,22,34)),*[union([ball((x*54,122,z*22),(24,26,20)),box((0,106,z*34),(21,11,12),7),ball((x*18,100,z*36),(15,10,9))],6.) for x in(-1,1) for z in(-1,1)]],9.)
    eyes=union([ball((x*42,122,z*38),(17,11,10),(0,0,-x*z*0-x*12)) for x in(-1,1) for z in(-1,1)],0);nose=union([ball((x*8,106,z*47),(4.4,3.8,5)) for x in(-1,1) for z in(-1,1)],0)
    s.add("root","head",R(cut(head,union([eyes,nose],0),2.)),st,"stone",cell=1.9,to=(82,90,68),fade=.4)
    s.add("root","brows",R(union([curve([(x*20,128,z*42),(x*42,139,z*40),(x*64,130,z*32)],[5,6.5,4]) for x in(-1,1) for z in(-1,1)],0)),(160,152,120),"stone",cell=1.5)
    s.add("root","eyes",union([ball((x*41,121,z*33),(11,8,8)) for x in(-1,1) for z in(-1,1)],0),(255,190,84),"glow",cell=1.2);s.add("root","slits",union([ball((x*40,121,z*40.4),(2.2,7,2.)) for x in(-1,1) for z in(-1,1)],0),(50,16,28),"gloss",cell=.7)
    s.add("root","ears",R(union([union([ball((x*62,154,z*8),(15,17,8)) for x in(-1,1)],0) for z in(-1,1)],3.)),st,"stone",cell=1.8)
    s.add("root","spots",union([ring((x,y,z*k),r,1.4,(90,0,0)) for z in(-1,1) for x,y,k,r in((-66,112,37,5),(66,112,37,5),(-24,152,27,6),(24,152,27,6),(0,158,26,5),(-46,150,24,5),(46,150,24,5))],0),JADE,"glow",cell=.9)
    s.add("root","gums",union([box((0,83,z*32),(47,5,6),4) for z in(-1,1)],0),(150,52,60),"gloss",cell=1.5)
    T=[]
    for z in(-1,1):
        for i in range(8):
            x=(i-3.5)*12.2;fang=i in(1,6);T.append(limb((x,82,z*33),(x*(.97 if fang else 1.),50 if fang else 68,z*(35 if fang else 33)),5.2 if fang else 4.6,1. if fang else 2.4))
    for x in(-1,1):
        for z in(-1,1):T.append(curve([(x*45,0,z*39),(x*46,18,z*40),(x*43,38,z*38)],[6.5,5,1.2]))
    s.add("root","teeth",union(T,0),(240,228,200),"gloss",cell=1.2,to=(206,178,140),fade=.5)
    s.add("root","crest",union([ball((math.sin(a)*46,156+math.cos(a)*34,0),(6.5,20,5),(0,0,-math.degrees(a))) for a in np.linspace(-1.05,1.05,9)],2.),(70,168,130),"cloth",cell=1.5,to=(196,70,64),fade=.35)
@thing
def bat(s):
    s.add("root","body",union([ball((0,0,0),(2.,1.9,3.4)),ball((0,.8,-3.6),(1.8,1.6,1.7)),pair(limb((1.,1.8,-3.4),(1.7,4.,-3.),.8,.15))],.8),(72,52,78),"hair",cell=.32);s.add("root","eyes",pair(ball((.7,1.1,-5.1),.38)),(255,120,90),"glow",cell=.18)
@thing
def bat_wing(s):   # the right one, held out along +X
    w=both(tube((8,0,0),(-.3,.3),(9,9),(5.6,5.6),.2),union([box((8,0,0),(9,2,6))]),0);w=cut(w,union([ball((x,0,6.4),(3.,3,3.)) for x in(3.6,9.2,14.6)],0),.4)
    s.add("root","skin",w,(110,66,96),"leather",cell=.4);s.add("root","bones",union([curve([(0,.2,-1),(6,.7,-4.4),(16.4,.2,-1)],[.6,.5,.25])]+[limb((6,.6,-4.2),(x,.2,3.6),.4,.2) for x in(6.4,12.)],0),(72,52,78),"leather",cell=.3)
@thing
def ash(s):   # the world tree: four roots that rest on the walls, a trunk, and a crown wider than the court. 85 metres across
    s.big=2000;S=16.;W=[];L=[];rng=np.random.RandomState(4)
    for k in range(4):
        a=math.atan2(-15,-9)-k*math.pi/2;d=lambda r,h,t=0.:(math.cos(a+t)*r*S,h*S,math.sin(a+t)*r*S)
        for o,u in((.11,0),(-.12,.9),(0,2.2)):W.append(curve([d(18.2,3.7,o*.5),d(15,7.4+u,o*1.7),d(10.6,11.2+u,-o*2.6),d(6.4,16.4+u,o*4.),d(2.6,25,o*3)],[x*S for x in(.5,.72,.95,1.25,1.9)],5))   # three roots wound round each other
        W.append(curve([d(1.,30,.4),d(7,36,.5),d(17,40.5,.55),d(29,42.5,.42)],[x*S for x in(3.,2.,1.4,.7)],5));W.append(curve([d(9,37,.5),d(15,43,.95),d(22,46,1.15)],[x*S for x in(1.4,1.,.5)],4))
        for r,h,t,b in((29,44.5,.42,8.5),(18,45.5,.6,8.),(22,48.5,1.15,8.5),(9,47,.9,8.)):
            for j in range(4):q=rng.randn(3)*A(.42,.2,.42);c=A(*d(r,h,t))+q*b*S*.9;L.append(ball(c,A(1,.62,1)*b*S*rng.uniform(.5,.78)))
    W.append(tube((0,27*S,0),(-13*S,-4*S,5*S,12*S),[x*S for x in(3.6,3.3,3.6,5.)],[x*S for x in(3.6,3.3,3.6,5.)],1.,wave=None));W+=[limb((0,15.5*S,0),(0,30*S,0),3.9*S,4.*S)];t=union(W,34.)
    bark=Sh(lambda p:t(p)-2.2*np.sin(np.arctan2(p[...,0],p[...,2])*17+np.sin(p[...,1]*.02)*2)*np.clip(1-length(p[...,::2])/260,0,1)-1.6*np.sin(p@A(.05,.02,.04)),t.lo,t.hi)
    s.add("root","bark",bark,(124,98,84),"wood",cell=7.5,to=(92,74,92),fade=.3);s.add("root","leaves",rough(union(L,30.),6.,.03,2),(96,156,120),"cloth",cell=15.,to=(52,92,106),fade=.8)
    M=[ball((math.sin(a)*(5.1+.5*math.sin(a*3))*S,(18.6+.8*math.sin(a*5))*S,math.cos(a)*(5.1+.5*math.sin(a*3))*S),A(1.7,1.25,1.7)*S) for a in ang(20)]
    V=[curve([(math.sin(a)*5.4*S,18.4*S,math.cos(a)*5.4*S),(math.sin(a+.08)*5.7*S,(16.5-h*.5)*S,math.cos(a+.08)*5.7*S),(math.sin(a)*5.5*S,(16.-h)*S,math.cos(a)*5.5*S)],[.34*S,.26*S,.2*S],4) for a,h in zip(ang(18,.1),(1.,3.4,2.,4.4,.6,2.8,4.,1.4,3.,.8,4.2,2.2,3.6,1.2,2.6,4.6,1.8,3.2))]
    s.add("root","garland",rough(union(M+V,12.),4.,.035,4),(112,176,124),"cloth",cell=5.,to=(66,118,112),fade=.8)   # hangs all round, where the roots part
    s.add("root","lamps",union([ball((math.sin(a)*5.5*S,(15.7-h)*S,math.cos(a)*5.5*S),(5,6.5,5)) for a,h in zip(ang(18,.1),(1.,3.4,2.,4.4,.6,2.8,4.,1.4,3.,.8,4.2,2.2,3.6,1.2,2.6,4.6,1.8,3.2))],0),(255,226,140),"glow",cell=2.4)
    G=[]
    for k in range(4):
        a=math.atan2(-15,-9)-k*math.pi/2
        for r,h in((29,38),(18,38.5),(22,41)):G.append(ball((math.cos(a+.6)*r*S,h*S,math.sin(a+.6)*r*S),(8,11,8)))
    s.add("root","fruit",union(G,0),(255,222,130),"glow",cell=3.)
# ---------- the jungle of Xibalba ----------
MOSS=(104,148,84);DEEPLEAF=(34,84,62);OLD=(150,150,132)
@thing
def bigleaf(s):   # broad leaves on stalks, up to the hip
    s.big=100;L=[];V=[]
    for i,a in enumerate(ang(7,.4)):
        h=11+5*(i%3);r=7+3*((i*2)%3);x,z=math.sin(a),math.cos(a);V.append(curve([(0,0,0),(x*r*.4,h*.7,z*r*.4),(x*r,h,z*r)],[.7,.6,.5]))
        leaf=union([ball((x*(r+4),h-1.2,z*(r+4)),(5.2,.7,7.4),(16,math.degrees(a),0)),ball((x*(r+9),h-3.6,z*(r+9)),(2.6,.55,4.4),(30,math.degrees(a),0))],1.6);L.append(leaf)
    s.add("root","leaves",union(L,.1),(72,150,92),"cloth",cell=.6,to=(30,92,74),fade=.7);s.add("root","stalks",union(V,.4),(94,120,70),"wood",cell=.6)
@thing
def vine(s):   # hangs from the lip of a wall, four metres long, flat against -Z
    s.big=160;R=np.random.RandomState(8);W=[];L=[]
    for x,l in((-15,44),(-8,62),(0,36),(7,66),(14,50)):
        P=[(x,1.,2.5),(x+R.randn()*.8,0.,-1.6)]+[(x+math.sin(j*1.3+x)*1.3,-l*j/4.,-1.4) for j in range(1,5)];W.append(curve(P,[.8]*5+[.4],4))
        for j in range(int(l/4.6)):
            y=-1.5-j*4.6;q=1 if j%2 else -1;L.append(ball((x+math.sin(-y/l*5.2+x)*1.3+q*2.1,y,-2.4),(2.7,2.1,.75),(0,0,q*34)))
    for i in range(11):L.append(ball((-18+i*3.6,.6+R.rand(),-.8+R.randn()*.6),(3.4,2.2,2.8)))
    s.add("root","stems",union(W,.3),(96,104,62),"wood",cell=.75);s.add("root","leaves",union(L,.3),(92,158,84),"cloth",cell=.75,to=(42,104,70),fade=.7)
@thing
def ceiba(s):   # the Maya world tree: a pale trunk on wall-like roots, a flat wide crown. Twenty metres tall
    s.big=600;W=[tube((0,120,0),(-120,-90,-30,60,112),(30,21,15,13,16),(30,21,15,13,16),2.,wave=None)]
    for i,a in enumerate(ang(6,.3)):
        x,z=math.sin(a),math.cos(a);l=44+12*(i%2);W.append(curve([(x*8,62,z*8),(x*16,30,z*16),(x*30,9,z*30),(x*l,-2,z*l)],[7,7.5,6,3.4],5))
        b=a+.5;x,z=math.sin(b),math.cos(b);W.append(curve([(x*4,205,z*4),(x*36,240,z*36),(x*82,256+6*(i%2),z*82)],[10,7,3.5],4))
    s.add("root","bark",rough(union(W,9.),1.,.12),(150,146,124),"wood",cell=3.,to=(92,96,84),fade=.7)
    R=np.random.RandomState(6);L=[ball((0,286,0),(64,24,64))]
    for i,a in enumerate(ang(9)):k=84+10*(i%2);L.append(ball((math.sin(a)*k,258+10*(i%3),math.cos(a)*k),(40+6*(i%2),19,40+6*(i%2))))
    s.add("root","leaves",rough(union(L,12.),3.4,.075,5),(86,150,86),"cloth",cell=3.6,to=(30,84,68),fade=.9)
    s.add("root","creepers",union([curve([(math.sin(a)*k,246,math.cos(a)*k),(math.sin(a+.05)*k,246-l*.5,math.cos(a+.05)*k),(math.sin(a)*k,246-l,math.cos(a)*k)],[2.,1.6,1.],3) for a,k,l in((.2,70,70),(1.1,92,54),(1.9,60,90),(2.8,86,60),(3.7,74,84),(4.6,94,50),(5.5,66,76))],0),(84,132,74),"wood",cell=2.4)
@thing
def palm(s):   # the trunk, eight metres and leaning. Its leaves are drawn by scripts/jungle.gd
    s.big=300;P=[(0,-4,0),(3,40,0),(9,84,2),(20,128,4)];s.add("root","trunk",rough(curve(P,[7,5,4.4,4.2],6),.5,.5),(150,126,96),"wood",cell=1.5,to=(98,88,72),fade=.6)
    s.add("root","nuts",union([ball((20+math.sin(a)*6,122,4+math.cos(a)*6),(3.4,4.,3.4)) for a in ang(4)],0),(150,96,56),"wood",cell=1.)
@thing
def roots(s):   # a strangler fig that has come down over a wall: nine metres high, flat against -Z, spread at the foot
    s.big=300;R=np.random.RandomState(5);W=[]
    for i,(x0,x1,r) in enumerate(((-4,-34,4.2),(3,-14,5.),(-2,5,5.6),(6,22,4.8),(1,40,3.8),(-7,-24,3.),(8,12,3.2),(-9,-6,2.8))):
        P=[(x0*1.5,152,14),(x0*1.3,146,-1)]
        for t in np.linspace(.12,.86,6):P.append((x0*1.2+(x1-x0)*t**2.2+math.sin(t*7+i*1.7)*3.2,146*(1-t),-2.6+math.sin(t*9+i)*1.0))
        W.append(curve(P+[(x1*1.05,4,-5),(x1*1.3,-3,-11)],[r*1.25,r*1.2]+[r*(1-.09*j) for j in range(6)]+[r*.62,r*.3],5))
    W+=[limb((-9,104,-2.6),(6,86,-2.6),1.8,1.6),limb((9,66,-3),(-12,52,-2.8),1.8,1.4),limb((4,128,-2),(-8,116,-2.4),2.,1.6)]
    s.add("root","bark",rough(union(W,2.6),.5,.2),(150,138,112),"wood",cell=1.5,to=(96,98,76),fade=.6)
    s.add("root","moss",union([ball((-7,148,2),(12,4.4,9)),ball((8,149,3),(11,4.2,9)),ball((-30,2,-6),(6,2.4,4)),ball((20,2,-6),(6,2.2,4)),ball((0,150,6),(18,4,9))],3.),(92,146,78),"cloth",cell=1.4,to=(50,104,62),fade=.7)
@thing
def serpent_head(s):   # a feathered serpent of stone, as at the foot of the great stairs. Two metres long, looks along -Z
    s.big=120;b=union([box((0,9,4),(9,8.4,12),3.),box((0,12.5,-12),(7.6,4.6,9),2.6),pair(ball((6.,17.6,-5),(3.4,3.2,4.6)))],2.4);jaw=box((0,3.2,-9),(7.,2.7,10.5),1.8)
    s.add("root","stone",rough(cut(union([b,jaw],.6),box((0,7.2,-15),(9.4,1.9,10),1.),.5),.18,.35),OLD,"stone",cell=.62,to=(104,116,98),fade=.6)
    s.add("root","ruff",rough(union([ball((math.sin(a)*13,11+math.cos(a)*12,12),(2.7,5.6,2.2),(0,0,-math.degrees(a))) for a in [(i-4)*.42 for i in range(9)]],.2),.12,.4),(96,150,122),"stone",cell=.6,to=(74,112,98),fade=.6)
    s.add("root","fangs",pair(union([limb((5.6,9.,-19),(5.5,4.,-20),1.3,.3),limb((2.,9.,-20.4),(2.,5.2,-21),1.,.3),limb((5.9,8.8,-12),(5.9,5.6,-12.6),1.,.3)],0)),BONE,"gloss",cell=.45)
    s.add("root","eyes",pair(ball((7.4,18.2,-7.4),(2.1,2.,2.6))),JADE,"glow",cell=.4);s.add("root","tongue",union([curve([(0,6.4,-12),(0,6.,-20),(1.8,2.,-25)],[1.3,1.2,.4]),curve([(0,6.4,-12),(0,6.,-20),(-1.8,2.,-25)],[1.3,1.2,.4])],.2),(176,84,64),"stone",cell=.5)
@thing
def sunstone(s):   # a carved wheel of the sun, four metres across, face along -Z
    s.big=120;d=lambda r,h,z:disc((0,0,z),r,h,.4,(90,0,0));s.add("root","stone",rough(cut(d(32,2.4,0),union([ring((0,0,-2.8),R,.8,(90,0,0)) for R in(27.6,19.4,11.6)],0),.3),.14,.3),OLD,"stone",cell=.8,to=(112,118,100),fade=.5)
    rays=union([both(moved(box((0,0,0),(3.2,5.4,1.),.4,(0,0,0)),(0,0,0)),half((1,.62,0),2.6),.2)],0)
    G=[box((math.sin(a)*23.5,math.cos(a)*23.5,-2.6),(1.9,2.4,1.1),.5,(0,0,-math.degrees(a))) for a in ang(20)]+[limb((math.sin(a)*13.4,math.cos(a)*13.4,-2.6),(math.sin(a)*(19 if i%2 else 30),math.cos(a)*(19 if i%2 else 30),-2.4),2.5,.5) for i,a in enumerate(ang(8))]
    s.add("root","signs",union(G,0),(196,170,104),"stone",cell=.62,to=(150,136,96),fade=.5)
    s.add("root","face",cut(union([ball((0,0,-2.4),(9.4,9.6,3.4)),ball((0,-.6,-5.6),(1.6,2.6,1.6)),pair(ball((4.6,6.2,-4.8),(3.4,1.,1.2),(0,0,-10)))],.7),union([pair(ball((3.7,2.6,-6.),(2.,1.5,1.6))),ball((0,-5.,-5.6),(3.4,1.5,1.6))],0),.3),(184,164,112),"stone",cell=.5)
    s.add("root","eyes",pair(ball((3.7,2.6,-4.5),(1.3,1.,.8))),JADE,"glow",cell=.4);s.add("root","tongue",ball((0,-7.4,-5.2),(1.5,3.2,.8)),(182,92,66),"stone",cell=.4)
@thing
def skullrack(s):   # a tzompantli: rows of skulls carved out of one wall. Four metres by two, face along -Z
    s.big=200;s.add("root","stone",rough(union([box((0,16,2),(32,16,2.4),1.),box((0,1.6,0),(34,2.4,5),1.),box((0,32,0),(34,2.2,5),1.)]+[box((x,16,-.4),(1.4,15,1.6),.5) for x in(-31,-15.5,0,15.5,31)],.3),.16,.3),OLD,"stone",cell=.85,to=(100,112,96),fade=.6)
    H=[];E=[]
    for j,y in enumerate((9.4,23.4)):
        for x in(-23.2,-7.8,7.8,23.2):
            H.append(cut(union([ball((x,y+1.2,-1.),(5.2,4.8,4.4)),box((x,y-3.4,-2.2),(3.2,2.,2.6),1.)],1.2),union([ball((x-2.1,y+.8,-5.2),(1.6,1.5,2.)),ball((x+2.1,y+.8,-5.2),(1.6,1.5,2.)),ball((x,y-1.4,-5.2),(.7,.9,1.2))],0),.4))
            E+=[ball((x+q*2.1,y+.8,-3.8),(.8,.8,.6)) for q in(-1,1)]
    s.add("root","skulls",union(H,0),(206,196,166),"stone",cell=.6,to=(150,150,124),fade=.5);s.add("root","eyes",union(E,0),JADE,"glow",cell=.5)
# ---------- seen from far off; drawn small and set down large ----------
@thing
def far_temple(s):   # 18 metres long when set down at size 1
    s.big=400;c=(236,226,206);s.add("root","steps",union([box((0,4+i*6,0),(150-i*8,4,92-i*8),1.5) for i in range(3)],0),c,"stone",cell=2.6,to=(190,176,176))
    P=[limb((x,20,z),(x,88,z),7.,5.8) for x in np.linspace(-118,118,7) for z in(-60,60)]+[limb((x,20,z),(x,88,z),7.,5.8) for x in(-118,118) for z in(-20,20)]
    s.add("root","columns",union(P,0),c,"stone",cell=2.4,to=(206,190,190),fade=.5);s.add("root","inside",box((0,54,0),(88,36,36),2),(176,150,150),"stone",cell=3.)
    s.add("root","beam",box((0,96,0),(134,8,76),2),c,"stone",cell=2.4);r=both(both(box((0,124,0),(140,24,82),1),half((0,1,.52),141.),1.),half((0,1,-.52),141.),1.);s.add("root","roof",r,(196,104,78),"stone",cell=2.8,to=(164,80,72))
@thing
def cypress(s):s.big=300;s.add("root","tree",rough(tube((0,78,0),(-66,-40,0,72),(10,17,15,2),(10,17,15,2),2.),2.,.12),(74,118,84),"cloth",cell=2.6,to=(42,74,72),fade=.8);s.add("root","trunk",limb((0,0,0),(0,16,0),4,3.6),(110,80,66),"wood",cell=1.6)
@thing
def pine(s):
    s.big=300;s.add("root","tree",union([tube((0,38+i*30,0),(-15,-11,22),(36-i*8,32-i*7.4,3),(36-i*8,32-i*7.4,3),2.,wave=(9,2.4)) for i in range(4)],3.),(84,128,118),"cloth",cell=2.4,to=(44,76,96),fade=.8);s.add("root","snow",union([tube((0,44+i*30,0),(-8,18),(24-i*5.4,3.4),(24-i*5.4,3.4),2.,wave=(9,2.4)) for i in range(4)],0),(236,244,255),"cloth",cell=2.4);s.add("root","trunk",limb((0,0,0),(0,26,0),6,5),(96,74,70),"wood",cell=2.)
@thing
def jungle(s):   # a clump of round trees
    s.big=300;R=np.random.RandomState(3);s.add("root","crowns",rough(union([ball((x,y,z),(r,r*.72,r)) for x,y,z,r in((0,62,0,40),(-42,48,12,30),(40,46,-10,32),(10,42,38,30),(-12,44,-38,30),(18,82,-6,24))],10.),2.2,.09),(70,136,96),"cloth",cell=3.2,to=(30,66,72),fade=.8);s.add("root","trunks",union([limb((x,0,z),(x*.8,44,z*.8),5,4) for x,z in((0,0),(-40,12),(38,-10),(10,36),(-12,-36))],0),(92,72,66),"wood",cell=2.4)
@thing
def far_pyramid(s):
    s.big=400;b=box((0,60,0),(140,100,140),1.)
    for n in((1,1.1,0),(-1,1.1,0),(0,1.1,1),(0,1.1,-1)):b=both(b,half(n,132.),1.2)
    s.add("root","stone",Sh(lambda p:b(p)-.8*np.sin(p[...,1]*.8),b.lo-1,b.hi+1),(196,154,104),"stone",cell=3.2,to=(168,120,88));t=box((0,111,0),(13,9,13),.5)
    for n in((1,1.1,0),(-1,1.1,0),(0,1.1,1),(0,1.1,-1)):t=both(t,half(n,133.6),.6)
    s.add("root","tip",t,(255,214,110),"metal",cell=1.2)
@thing
def maya_pyramid(s):
    s.big=400;c=(150,160,150);s.add("root","steps",rough(union([box((0,9+i*17,0),(110-i*15,8.6,110-i*15),2.5) for i in range(6)],0),.8,.1),c,"stone",cell=2.8,to=(86,104,108));s.add("root","stairs",union([both(both(box((0,50,0),(18 if x else 118,60,118 if x else 18),1),half((0 if x else 1,1.15,1 if x else 0),119.),1.),half((0 if x else -1,1.15,-1 if x else 0),119.),1.) for x in(0,1)],0),(176,180,166),"stone",cell=2.6)
    s.add("root","house",cut(union([box((0,118,0),(26,14,22),2),box((0,136,0),(30,5,26),2),box((0,148,0),(20,9,6),2)],0),box((0,114,0),(8,10,40),1),1.),c,"stone",cell=1.8);s.add("root","fire",ball((0,114,0),(8,9,14)),(255,170,90),"glow",cell=2.4)
@thing
def bare_tree(s):
    s.big=300;s.add("root","wood",union([curve([(0,0,0),(3,30,2),(-2,60,0)],[8,5.4,4.4])]+[curve([(-1,52,0),(math.sin(a)*22,76+h,math.cos(a)*22),(math.sin(a+.4)*38,98+h*2,math.cos(a+.4)*38)],[4.4,3.,1.9]) for a,h in((0.,4),(1.6,-6),(3.,2),(4.5,8))]+[curve([(math.sin(a)*18,72,math.cos(a)*18),(math.sin(a-.5)*32,74,math.cos(a-.5)*32),(math.sin(a-.7)*44,86,math.cos(a-.7)*44)],[2.8,2.3,1.7]) for a in(.2,1.9,3.3,4.7)],3.),(196,186,206),"wood",cell=2.,to=(128,112,148))
@thing
def pavilion(s):   # on the moon: two roofs, one above the other
    s.big=400
    def roof(y0,w,h):
        def f(p):
            x,z=np.abs(p[...,0]),np.abs(p[...,2]);m=np.maximum(x,z);c=np.minimum(x,z)/np.maximum(m,1e-6);y=p[...,1]-y0-.3*c**3*np.minimum(m,w)*.5
            r=w*(.12+.88*(1-np.clip((y-h*.2)/(h*.8),0,1))**1.8);a=(m-r)*.62;b=np.maximum(-y,y-h);k=2.6;q=np.clip(k-np.abs(a-b),0,None)/k;return np.maximum(a,b)+q*q*k*.25
        return Sh(f,(-w-1,y0-1,-w-1),(w+1,y0+h+w*.2,w+1))
    s.add("root","roofs",union([roof(70,96,34),roof(126,68,40)],0),(74,116,160),"gloss",cell=1.9,to=(52,76,128));s.add("root","walls",union([box((0,46,0),(56,28,56),2),box((0,112,0),(40,18,40),2)],0),(255,214,150),"glow",cell=3.)
    # paper windows behind a wooden lattice, on both floors, and a railing round the upper one
    def sides(w,xs,ys,y0,y1,t=1.7,bold=()):
        b=[]
        for q in(1,-1):
            for x in xs:h=t*(1.9 if x in bold else 1);b+=[box((x,(y0+y1)/2,q*w),(h,(y1-y0)/2,2.2),.5),box((q*w,(y0+y1)/2,x),(2.2,(y1-y0)/2,h),.5)]
            for y in ys:b+=[box((0,y,q*w),(w,t,2.2),.5),box((q*w,y,0),(2.2,t,w),.5)]
        return b
    s.add("root","lattice",union(sides(57,(-54,-36,-18,0,18,36,54),(20,34,48,70),18,74,1.7,(-54,-18,18,54))+sides(41,(-39,-26,-13,0,13,26,39),(97,106,114,127),94,130,1.5,(-39,-13,13,39)),0),(62,62,108),"wood",cell=1.9)
    s.add("root","rail",union([limb((x,96,z),(x,107,z),1.7,1.7) for x in(-54,-27,0,27,54) for z in(-54,54)]+[limb((z,96,x),(z,107,x),1.7,1.7) for x in(-27,0,27) for z in(-54,54)]+[limb((q*54,107,-54),(q*54,107,54),1.6,1.6) for q in(1,-1)]+[limb((-54,107,q*54),(54,107,q*54),1.6,1.6) for q in(1,-1)],0),GOLD,"metal",cell=1.8)
    s.add("root","posts",union([limb((x,10,z),(x,74,z),5,5) for x in(-66,-24,24,66) for z in(-66,66)]+[limb((z,10,x),(z,74,x),5,5) for x in(-24,24) for z in(-66,66)],0),(74,76,130),"wood",cell=2.2);s.add("root","floor",box((0,6,0),(92,8,92),2),(210,214,236),"stone",cell=3.);s.add("root","knob",union([ball((0,168,0),8),ball((0,180,0),5)],3.),GOLD,"metal",cell=1.6)
# ---------- things fighters make ----------
@thing
def sentry_legs(s):
    s.add("root","legs",union([path([(math.cos(a)*2.,12.6,math.sin(a)*2.),(math.cos(a)*6.,8.4,math.sin(a)*6.),(math.cos(a)*7.6,.6,math.sin(a)*7.6)],[1.2,1.3,.8]) for a in ang(3,.5)]+[ball((0,12.6,0),(2.8,1.6,2.8))],.4),(104,82,82),"metal",cell=.36);s.add("root","feet",union([disc((math.cos(a)*7.6,.6,math.sin(a)*7.6),1.7,.6,.3) for a in ang(3,.5)]+[ball((math.cos(a)*6.,8.4,math.sin(a)*6.),1.7) for a in ang(3,.5)],0),GOLD,"metal",cell=.3)
@thing
def sentry_head(s):   # a little bronze owl of a machine
    b=union([ball((0,.6,.4),(5.,4.2,5.4)),box((0,-1.4,0),(3.8,2.,4.4),1.2)],1.4);s.add("root","shell",cut(b,pair(ball((2.1,1.2,-5.4),(1.8,1.8,1.8))),.4),BRONZE,"metal",cell=.32,to=(140,84,60),fade=.6)
    s.add("root","eyes",pair(ball((2.1,1.2,-4.5),1.25)),(255,190,96),"glow",cell=.28);s.add("root","rings",union([pair(ring((2.1,1.2,-4.6),1.75,.45,(90,0,0))),band(b,-.6,.6,.22),pair(ring((2.4,-1.4,-11.6),1.15,.4,(90,0,0)))],0),GOLD,"metal",cell=.24)
    s.add("root","barrels",pair(cut(limb((2.4,-1.4,-3),(2.4,-1.4,-11.4),1.2,1.),limb((2.4,-1.4,-10),(2.4,-1.4,-13),.6,.6),.1)),(88,74,80),"metal",cell=.3);s.add("root","ears",pair(union([ball((4.2,4.8,1.6),(1.,3.,2.),(0,0,-24)),ball((4.7,3.,3.6),(.8,2.4,1.7),(20,0,-30))],.5)),(226,164,90),"metal",cell=.3)
@thing
def briar(s):   # a thorny root, one metre tall, bent over at the tip
    s.add("root","root",union([curve([(0,-3,0),(-1.6,4,.4),(.4,9.6,0),(4.4,14.4,-.6),(6.8,13.4,-1.)],[2.2,1.9,1.4,.8,.15]),curve([(-1.,2,0),(-4.,5.,1.6),(-4.4,9.,2.6)],[1.4,.9,.15])],.8),(112,150,84),"wood",cell=.42,to=(98,74,66),fade=.7);s.add("root","thorns",union([limb((-1.4,5,0),(-4.,6.6,-1.4),.7,.1),limb((-.4,8,.4),(2.4,7.4,2.6),.7,.1),limb((1.4,11,0),(-.4,13.4,.6),.6,.1),limb((-1.6,3.4,0),(.8,3.,-3.),.7,.1)],0),(236,150,170),"gloss",cell=.34)
@thing
def shard(s):   # broken floor, thrown up
    b=box((0,4,0),(4.4,9,4),.8)
    for n,d in(((1,.35,.2),5.2),((-1,.5,.1),5.4),((.1,.5,1),5.6),((-.2,.3,-1),4.6),((.4,1,-.3),10.4)):b=both(b,half(n,d),.5)
    s.add("root","rock",rough(b,.2,.5,2),(134,124,122),"stone",cell=.6,to=(92,80,92),fade=.7)
HD=(74,62,92)
@thing
def hound_body(s):
    s.big=80;b=union([ball((0,28,-6),(15,14,16)),ball((0,27,14),(12.5,12,15)),ball((0,34,-13),(17,9,9)),pair(ball((9,24,22),(6,9,8))),pair(ball((10,24,-9),(6,10,8)))],7.);s.add("root","body",b,HD,"hair",cell=.8,to=(46,36,62),fade=.7)
    s.add("root","mane",union([limb((x,40-abs(x)*.3+z*-.1,z),(x*1.2,47-abs(x)*.5+rz,z+7),3.4,.4) for x in(-10,-5,0,5,10) for z,rz in((-14,0),(-6,-1.5),(2,-4))],.8),(120,84,160),"hair",cell=.7,to=HD,fade=.6)
    s.add("root","tail",curve([(0,33,26),(0,38,36),(0,46,42),(0,53,39)],[3.4,3.,2.4,.5]),HD,"hair",cell=.6)
@thing
def hound_head(s):   # origin where the neck begins, looking along -Z
    s.big=60;h=union([limb((0,-2,6),(0,0,-6),8,7.4),ball((0,1.5,-9),(7.4,6.8,7.4)),box((0,.4,-18),(4.2,3.,6.5),2.4),ball((0,2.4,-23.4),(2.4,1.8,1.8))],3.4);s.add("root","head",h,HD,"hair",cell=.55,to=(52,42,70),fade=.6)
    s.add("root","jaw",box((0,-5.8,-16.4),(3.5,1.3,6.6),1.2,(14,0,0)),(60,48,78),"hair",cell=.5);s.add("root","tongue",box((0,-3.9,-17),(2.2,.5,5.4),.4,(12,0,0)),(226,84,96),"gloss",cell=.4)
    s.add("root","teeth",union([limb((x*3.2,-2.2,z),(x*3.3,-5.2,z-.3),.8,.15) for x in(-1,1) for z in(-22,-18.6,-15.6)]+[limb((x*2.8,-6.2,-21.6),(x*2.9,-3.4,-22),.7,.15) for x in(-1,1)],0),(246,238,216),"gloss",cell=.3)
    s.add("root","eyes",pair(ball((4.4,4.2,-14.2),(1.7,1.2,1.4),(0,0,20))),(255,150,70),"glow",cell=.3);s.add("root","ears",pair(limb((5.,6.5,-7),(8.,16,-3),3.2,.4)),(58,46,76),"hair",cell=.45);s.add("root","collar",ring((0,-1.4,2.4),8.8,1.3,(74,0,0)),GOLD,"metal",cell=.45)
@thing
def hound_leg(s):   # hangs from the hip
    s.add("root","leg",union([limb((0,2,0),(0,-9,1.6),5.,3.4),limb((0,-9,1.6),(0,-17,-.4),3.3,2.8),ball((0,-17.4,-2.2),(3.8,2.,4.8))],1.6),(62,50,80),"hair",cell=.55,to=(40,32,54),fade=.5);s.add("root","claws",union([limb((x,-17.8,-6),(x*1.1,-18.8,-8.2),.9,.2) for x in(-2.2,0,2.2)],0),(236,226,206),"gloss",cell=.3)
def pet(n,c,k):return union([ball((math.cos(t)*k*.55,math.sin(t)*k*.55,0),(k*.5,k*.5,k*.26)) for t in ang(n)],.25)
@thing
def shot_blossom(s):s.add("root","petals",pet(5,0,4.6),(255,130,190),"glow",cell=.36);s.add("root","heart",ball((0,0,0),(1.5,1.5,1.5)),(255,226,120),"glow",cell=.3)
@thing
def shot_monkey(s):   # a howler's head with a wisp for a tail
    c=(120,240,190);s.add("root","head",union([ball((0,0,0),(3.4,3.2,3.2)),pair(ball((3.7,.7,.2),(1.1,1.4,.6))),curve([(0,1,2.6),(0,2.6,6),(0,1.4,9.4)],[1.5,1.,.2])],.6),c,"glow",cell=.36,to=(60,170,150),fade=.7);s.add("root","face",union([ball((0,-1.1,-2.6),(1.9,1.4,1.2)),pair(ball((1.2,.9,-2.7),(1.,1.,.7)))],.3),(226,255,236),"glow",cell=.3);s.add("root","eyes",union([pair(ball((1.2,.9,-3.3),.45)),ball((0,-1.5,-3.6),(.9,.6,.4))],0),(24,60,66),"gloss",cell=.2)
@thing
def shot_arrow(s):
    s.add("root","shaft",limb((0,0,-7),(0,0,8),.34,.34),(170,124,80),"wood",cell=.2);s.add("root","head",both(ball((0,0,-8.6),(1.5,.5,3.2)),half((0,0,1),-6.6),.1),(240,244,250),"glow",cell=.22);s.add("root","feathers",union([ball((math.sin(t)*.9,math.cos(t)*.9,6.6),(.16+abs(math.sin(t))*.8,.16+abs(math.cos(t))*.8,2.2)) for t in ang(3)],0),(170,255,130),"glow",cell=.2)
@thing
def shot_sunarrow(s):
    s.add("root","shaft",limb((0,0,-9),(0,0,11),.55,.55),(170,62,50),"wood",cell=.26);s.add("root","sun",union([ball((0,0,-11),(1.9,1.9,3.4)),ring((0,0,-8.4),2.2,.5,(90,0,0))],.2),(255,206,90),"glow",cell=.26);s.add("root","feathers",union([ball((math.sin(t)*1.5,math.cos(t)*1.5,9.4),(.25+abs(math.sin(t))*1.4,.25+abs(math.cos(t))*1.4,3.)) for t in ang(3)],0),(240,90,70),"cloth",cell=.26)
@thing
def shot_moon(s):
    s.add("root","moon",cut(disc((0,0,0),5.6,.9,.6),tube((0,0,3.2),(-3,3),(5.,5.),(5.,5.),.1),.4),(206,224,255),"glow",cell=.32)
@thing
def shot_coin(s):s.add("root","coin",union([disc((0,0,0),2.5,.42,.2,(0,0,90)),ring((0,0,0),2.3,.4,(0,0,90))],.1),(255,214,104),"glow",cell=.22);s.add("root","face",pair(ball((.45,0,0),(.2,1.1,1.1))),(214,140,60),"metal",cell=.18)
@thing
def shot_slag(s):s.add("root","lump",rough(ball((0,0,0),(2.9,2.6,3.2)),.5,.9,3),(255,150,70),"glow",cell=.3);s.add("root","crust",both(rough(ball((0,0,.4),(3.1,2.8,3.3)),.7,1.1,4),half((0,-.5,-1),-.2),.5),(92,54,54),"stone",cell=.3)
@thing
def shot_discus(s):s.add("root","disc",tube((0,0,0),(-.7,0,.7),(3.4,5.2,3.4),(3.4,5.2,3.4),.3),(238,190,96),"metal",cell=.28);s.add("root","mark",union([ring((0,0,0),2.7,(.4,.95)),ball((0,0,0),(1.2,1.,1.2))],0),(190,120,240),"glow",cell=.24)

@thing
def owl(s):   # Xibalba's messenger: flies along -Z, wings are owl_wing
    c=(150,112,82);s.add("root","body",union([ball((0,0,1.2),(2.8,2.9,4.4),(24,0,0)),ball((0,2.8,-2.4),(3.1,2.7,2.7)),pair(limb((1.7,4.4,-2.6),(2.7,6.4,-2.),.9,.15)),ball((0,-.6,6.2),(1.9,.5,2.6),(14,0,0))],1.),c,"hair",cell=.32,to=(104,74,62),fade=.7)
    s.add("root","face",union([pair(ball((1.25,2.9,-4.5),(1.35,1.45,.7))),ball((0,-.9,-1.9),(1.9,2.1,1.4))],.3),(236,212,170),"hair",cell=.26);s.add("root","eyes",pair(ball((1.25,3.,-5.),(.8,.85,.5))),(255,206,84),"glow",cell=.2)
    s.add("root","marks",union([pair(ball((1.25,3.,-5.4),(.38,.42,.25))),limb((0,2.4,-5.1),(0,1.5,-5.7),.55,.15)],0),(52,36,44),"gloss",cell=.15)
@thing
def owl_wing(s):   # from the shoulder outwards, along +X
    s.add("root","wing",union([ball((3.2,0,-.4),(3.6,.5,1.9))]+[ball((4.6+i*1.1,-.05,.9+(3-i)*.35),(2.7,.32,.85),(0,-52+i*13,0)) for i in range(4)],.45),(132,96,74),"hair",cell=.26,to=(92,64,58),fade=.6);s.add("root","tips",union([ball((5.6+i*1.15,.05,3.-i*.35),(1.,.36,.55),(0,-52+i*13,0)) for i in range(4)],.1),(236,212,170),"hair",cell=.22)
@thing
def scarab(s):
    s.add("root","shell",cut(ball((0,.4,1.4),(3.3,2.1,4.2)),box((0,2.6,2.6),(.16,1.6,4.4),.1),.15),(52,186,172),"gloss",cell=.26,to=(30,96,130),fade=.7);s.add("root","head",union([ball((0,.3,-3.4),(2.2,1.4,1.5)),pair(limb((1.,.4,-4.4),(1.7,.8,-6.1),.45,.2))],.3),(40,140,146),"gloss",cell=.22)
    s.add("root","gold",union([band(ball((0,.4,1.4),(3.3,2.1,4.2)),.0,.55,.14),ring((0,2.3,-1.),1.1,.28)],0),GOLD,"metal",cell=.2);s.add("root","legs",union([pair(path([(2.2,-.6,z),(3.7,-1.2,z+.4),(3.9,-2.6,z+1.)],[.42,.36,.15])) for z in(-1.8,.6,3.)],0),(38,78,96),"gloss",cell=.2);s.add("root","eyes",pair(ball((1.4,.8,-4.2),.42)),(255,214,110),"glow",cell=.16)
@thing
def scarab_wing(s):s.add("root","wing",ball((3.9,.2,1.),(4.1,.28,1.8),(0,-16,0)),(170,246,232),"glow",cell=.26);s.add("root","veins",union([limb((.4,.45,.6),(7.,.45,1.+z),.2,.08) for z in(.2,1.5,2.5)],0),(70,190,176),"gloss",cell=.18)
@thing
def nest_body(s):
    s.add("root","nest",union([ring((0,2.,0),6.,1.9),ring((.4,4.2,0),4.6,1.6),ball((0,1.6,0),(6,1.8,6))],.5),(104,134,78),"gloss",cell=.4,to=(70,92,66),fade=.7);s.add("root","spots",union([ball((math.sin(a)*7.2,2.6,math.cos(a)*7.2),(.9,.6,.9)) for a in ang(9)],0),(196,206,110),"gloss",cell=.3)
@thing
def nest_snake(s):   # rears up, looking along -Z
    s.add("root","snake",union([curve([(0,-1,0),(1.2,3,.8),(-.6,7,1.),(0,10.6,0)],[1.5,1.4,1.2,1.1]),ball((0,11.2,-1.3),(1.8,1.3,2.8))],.5),(110,164,88),"gloss",cell=.28,to=(78,118,80),fade=.6);s.add("root","eyes",pair(ball((1.2,11.8,-2.4),.5)),(255,226,90),"glow",cell=.18);s.add("root","tongue",limb((0,10.7,-3.6),(0,10.5,-6.),.25,.1),(236,80,96),"gloss",cell=.15)
@thing
def shot_apple(s):s.add("root","apple",cut(cut(union([ball((0,.35,0),(3.25,2.75,3.25)),ball((0,-1.1,0),(2.45,2.3,2.45))],1.2),ball((0,3.6,0),(1.0,1.15,1.0)),.9),ball((0,-3.7,0),(.7,.6,.7)),.5),(255,206,74),"metal",cell=.3,to=(232,130,50),fade=.7);s.add("root","stem",limb((0,2.2,0),(.5,4.2,0),.35,.3),(110,72,50),"wood",cell=.18);s.add("root","leaf",ball((1.7,3.9,0),(1.5,.3,.8),(0,0,22)),(120,190,86),"skin",cell=.2)
@thing
def left_petal(s):   # moonlight Chang'e leaves standing: three petals round a pearl
    s.add("root","petals",union(petals(3,.9,24,1.9,8.2),.2),(226,234,255),"glow",cell=.3,to=(150,170,250),fade=.7);s.add("root","pearl",ball((0,2.4,0),1.5),(255,248,222),"glow",cell=.24)
@thing
def left_seed(s):   # the pomegranate Persephone can come back to
    s.add("root","fruit",cut(ball((0,4.2,0),(4.2,4.,4.2)),ball((0,4.4,-4.4),(2.4,2.7,2.2)),.3),(206,58,84),"gloss",cell=.34,to=(150,30,64),fade=.7);s.add("root","crown",union([limb((math.sin(a)*.7,7.6,math.cos(a)*.7),(math.sin(a)*1.8,9.8,math.cos(a)*1.8),.7,.15) for a in ang(5)],.2),(222,116,84),"gloss",cell=.22);s.add("root","seeds",union([ball((x,y,-2.7+abs(x)*.25),.85) for x,y in((0,4.4),(1.35,5.1),(-1.35,5.1),(.75,3.1),(-.75,3.1),(0,6.))],0),(255,92,130),"glow",cell=.2)
@thing
def shade(s):   # one of the dead: a hood with nothing in it but eyes, thinning to a wisp
    s.add("root","shroud",cut(union([ball((0,20,0),(4.2,4.8,4.4)),curve([(0,18,0),(0,12,.6),(.4,6,2.4),(-.6,1.4,5.4),(.4,-1,9)],[3.6,4.4,3.,1.5,.2])],1.4),ball((0,19.6,-4.),(2.7,3.4,2.6)),.5),(150,120,226),"glow",cell=.5,to=(92,70,176),fade=.9)
    s.add("root","sleeves",pair(curve([(3.2,15,0),(5.4,12.4,-3),(5.,11.6,-6.6)],[1.7,1.6,1.9])),(170,142,240),"glow",cell=.4);s.add("root","dark",ball((0,19.6,-2.2),(2.5,3.1,1.9)),(44,32,84),"glow",cell=.36);s.add("root","eyes",pair(ball((1.05,20,-4.),(.55,.75,.4))),(226,206,255),"glow",cell=.18)
@thing
def handmaid(s):   # one of the golden women Hephaestus made to walk beside him
    g=(226,160,62)
    s.add("root","gown",union([tube((0,0,0),(0,12),(4.2,1.9),(4.2,1.7),.5),tube((0,0,0),(11.6,17.4),(1.9,2.6),(1.6,1.9),.7)],.7),g,"metal",cell=.36,to=(170,96,44),fade=.8);s.add("root","folds",union([limb((math.sin(a)*4.1,.4,math.cos(a)*4.1),(math.sin(a)*1.7,11.6,math.cos(a)*1.5),.55,.2) for a in ang(9)],0),(240,184,88),"metal",cell=.26)
    s.add("root","head",union([limb((0,17,0),(0,19,0),.8,.8),ball((0,21,0),(1.9,2.3,2.)),ball((0,22.4,1.6),(1.7,1.5,1.5))],.4),(238,178,84),"metal",cell=.26);s.add("root","eyes",pair(ball((.75,21.2,-1.75),(.34,.42,.3))),(255,250,220),"glow",cell=.14)
    s.add("root","arms",pair(union([curve([(2.5,16.6,0),(4.2,14.2,-.6),(5.2,16.2,-3.4)],[.95,.8,.6]),ball((5.3,16.8,-4.),.8)],.3)),(238,176,82),"metal",cell=.26);s.add("root","belt",ring((0,11.8,0),1.85,.42,(0,0,0),(1,.92)),(190,96,60),"metal",cell=.2)
@thing
def shot_spear(s):s.add("root","shaft",limb((0,0,-18),(0,0,19),.62,.55),(146,92,62),"wood",cell=.28);s.add("root","head",both(ball((0,0,-20.5),(1.9,.55,5.6)),half((0,0,1),-17.),.2),(250,244,226),"glow",cell=.26);s.add("root","bands",union([limb((0,0,-17.4),(0,0,-15.6),1.1,.9),limb((0,0,17),(0,0,20),.8,1.),limb((0,0,-3),(0,0,3),.8,.8)],0),GOLD,"metal",cell=.24)
@thing
def shot_rock(s):
    b=ball((0,0,0),(8.4,8.,8.4))
    for n,d in(((1,.3,.2),6.6),((-1,.4,.3),6.8),((.1,.2,1),6.6),((-.2,.3,-1),6.8),((.3,1,-.2),6.4),((-.4,-1,.2),6.6)):b=both(b,half(n,d),1.2)
    s.add("root","rock",rough(b,.4,.4,5),(150,136,118),"stone",cell=.55,to=(104,92,96),fade=.7)
@thing
def shot_lullaby(s):s.add("root","note",union([ball((-1.,0,0),(3.4,2.5,1.8),(0,0,24)),limb((1.9,.8,0),(1.9,12.4,0),.6,.6),curve([(1.9,12.4,0),(4.4,10.4,0),(6.2,8.8,0),(5.8,6.4,0)],[1.1,1.2,.8,.2])],.5),(196,170,255),"glow",cell=.3)
@thing
def shot_chain(s):s.add("root","links",union([ring((0,0,i*3.5),(1.9),.52,(0,0,90*(i%2)),(1,1.35)) for i in range(5)],0),(188,170,226),"metal",cell=.24);s.add("root","hook",union([curve([(0,0,-1.6),(0,0,-5.),(0,-2.6,-6.6),(0,-4.2,-4.6)],[.8,.8,.6,.1]),curve([(0,0,-4.6),(0,2.6,-6.2),(0,4.2,-4.6)],[.7,.6,.1])],.3),(206,156,255),"glow",cell=.24)
@thing
def shot_knife(s):s.add("root","blade",both(ball((0,0,-3.4),(.42,1.5,6.)),half((0,0,1),.4),.15),(206,255,196),"glow",cell=.22);s.add("root","guard",box((0,0,.8),(.7,2.,.5),.3),GOLD,"metal",cell=.2);s.add("root","grip",union([limb((0,0,1.),(0,0,4.8),.65,.6),ball((0,0,5.3),.9)],.1),(66,96,74),"cloth",cell=.22)
def orb_(s,c,c2):s.add("root","orb",ball((0,0,0),(2.4,2.4,2.4)),c,"glow",cell=.3);s.add("root","wisps",union([curve([(math.cos(a)*1.4,math.sin(a)*1.4,.6),(math.cos(a+.7)*1.9,math.sin(a+.7)*1.9,4.),(math.cos(a+1.6)*.9,math.sin(a+1.6)*.9,8.)],[1.1,.8,.1]) for a in ang(3)],.4),c2,"glow",cell=.28)
@thing
def shot_rot(s):   # a bad green lump with bubbles, dripping behind
    s.add("root","lump",rough(union([ball((0,0,0),(2.3,2.2,2.4)),ball((1.3,1.1,.8),1.1),ball((-1.3,-.6,1.),1.2)],.5),.25,1.1,5),(186,232,96),"glow",cell=.3,to=(96,150,60),fade=.8);s.add("root","drips",union([curve([(.8,-.6,1.4),(1.1,-1.1,4.),(.6,-1.4,7.)],[1.,.7,.1]),curve([(-.9,.6,1.4),(-1.3,.7,4.4),(-.7,.3,8.4)],[1.1,.7,.1]),ball((.3,.2,9.6),.55)],.3),(128,186,74),"glow",cell=.26);s.add("root","eyes",union([ball((-.8,.7,-1.9),.6),ball((.9,.2,-2.),.45)],0),(56,74,40),"glow",cell=.18)
@thing
def shot_ink(s):s.add("root","blob",union([ball((0,0,0),(2.5,2.4,2.7)),curve([(.3,.6,1.),(.9,1.1,4.),(.2,.6,8.)],[1.5,.9,.1]),curve([(-.5,-.6,1.),(-1.2,-.9,3.6),(-.6,-.4,6.4)],[1.4,.8,.1]),ball((1.6,-1.2,5.2),.6),ball((-.4,1.8,6.6),.45)],.5),(52,44,92),"gloss",cell=.3);s.add("root","shine",ball((-.9,1.5,-1.3),(.75,.45,.6)),(170,160,240),"glow",cell=.18)
@thing
def shot_bolt(s):
    Z=[(0,1.8,-11.),(0,-1.7,-2.9),(0,1.9,-4.6),(0,-1.9,4.),(0,1.8,2.4),(0,-1.4,11.)];W=[.1,.72,.72,.66,.62,.08]
    b=union([limb(Z[i],Z[i+1],W[i],W[i+1]) for i in range(5)],.15);s.add("root","edge",b,(255,222,92),"glow",cell=.24,to=(255,172,60),fade=.75);s.add("root","core",Sh(lambda p:(b(p*A(.55,1,1))+.28)/1.3,b.lo-1,b.hi+1),(255,252,226),"glow",cell=.2)
@thing
def shot_thorn(s):s.add("root","thorn",union([limb((0,0,-4.4),(0,0,1.6),.06,.72),curve([(0,0,1.),(.1,.3,3.),(0,.9,4.6)],[.72,.5,.1])],.2),(255,150,206),"glow",cell=.16,to=(150,214,110),fade=.8);s.add("root","leaf",ball((.8,.3,1.8),(.95,.16,.5),(0,0,18)),(130,206,96),"glow",cell=.12)
@thing
def shot_quill(s):   # a feather of light, point first
    s.add("root","vane",both(cut(ball((0,0,.6),(1.75,.26,5.6)),union([limb((.4,0,3.4),(2.4,0,4.6),.05,.35),limb((-.4,0,1.6),(-2.4,0,2.8),.05,.3)],0),.05),half((0,0,1),4.9),.1),(255,214,100),"glow",cell=.2,to=(64,150,236),fade=.8);s.add("root","shaft",limb((0,0,-6.6),(0,0,7.4),.16,.42),(255,250,226),"glow",cell=.14)
@thing
def shot_chisel(s):s.add("root","blade",both(box((0,0,-2.),(.85,.32,3.4),.12),half((0,.9,-.55),1.75),.1),(84,74,128),"gloss",cell=.18);s.add("root","edge",box((0,-.12,-5.),(.88,.14,.5),.1),(196,184,255),"glow",cell=.12);s.add("root","grip",union([limb((0,0,1.),(0,0,4.4),.55,.5),ring((0,0,1.),.62,.2,(90,0,0))],.05),(58,190,166),"wood",cell=.16)
@thing
def shot_ember(s):s.add("root","ember",union([ball((0,0,-.6),(1.1,1.1,1.5)),limb((0,0,0),(0,.2,4.2),.9,.08)],.3),(255,210,110),"glow",cell=.18,to=(255,110,50),fade=.7)
@thing
def shot_dawn(s):   # a small rising sun: a ball with soft rays all round
    s.add("root","sun",ball((0,0,0),(2.1,2.1,2.1)),(255,246,196),"glow",cell=.26);s.add("root","rays",union([limb((math.sin(a)*1.9,math.cos(a)*1.9,.2),(math.sin(a)*(3.7 if i%2 else 3.),math.cos(a)*(3.7 if i%2 else 3.),1.3),.75,.12) for i,a in enumerate(ang(10))],.15),(255,184,88),"glow",cell=.24);s.add("root","tail",curve([(0,0,1.2),(.3,.3,4.),(0,0,6.6)],[1.3,.8,.1]),(255,206,120),"glow",cell=.24)
@thing
def shot_sun(s):s.add("root","disc",tube((0,0,0),(-.8,0,.8),(4.6,5.6,4.6),(4.6,5.6,4.6),.3),(255,226,120),"glow",cell=.34);s.add("root","rays",union([limb((math.sin(a)*5.,0,math.cos(a)*5.),(math.sin(a+.28)*7.7,0,math.cos(a+.28)*7.7),1.1,.12) for a in ang(10)],.1),(255,160,66),"glow",cell=.32);s.add("root","mark",ball((0,0,0),(2.4,1.25,2.4)),(255,252,226),"glow",cell=.3)
@thing
def shot_soul(s):orb_(s,(226,190,255),(164,104,240))
@thing
def shot_orb(s):orb_(s,(206,255,232),(96,214,170))
@thing
def shot_flame(s):s.add("root","heart",union([ball((0,0,-.6),(2.1,2.1,2.6)),limb((0,0,0),(0,.4,6),1.6,.2)],.4),(255,226,130),"glow",cell=.3);s.add("root","fire",union([curve([(math.cos(a)*1.7,math.sin(a)*1.7,-.2),(math.cos(a+.4)*2.5,math.sin(a+.4)*2.5,3.),(math.cos(a+.9)*1.4,math.sin(a+.9)*1.4,7.)],[1.3,1.,.1]) for a in ang(4)],.3),(255,130,50),"glow",cell=.3)
@thing
def shot_spore(s):s.add("root","cap",both(ball((0,0,0),(4.,4.,3.6)),half((0,0,1),.8),.5),(222,130,240),"glow",cell=.3);s.add("root","spots",union([ball((math.cos(a)*2.5,math.sin(a)*2.5,-2.5),.75) for a in ang(5)]+[ball((0,0,-3.6),.8)],0),(255,240,214),"glow",cell=.22);s.add("root","stalk",limb((0,0,.4),(0,0,5.4),1.3,1.6),(246,232,210),"glow",cell=.26)
@thing
def shot_sunball(s):   # rolled along by Khepri
    s.big=80;b=ball((0,0,0),14.);s.add("root","ball",rough(b,.5,.22,4),(255,190,80),"glow",cell=1.,to=(244,120,50),fade=.8);s.add("root","flares",union([curve([(math.cos(a)*13.,math.sin(a)*13.,math.sin(a*3)*3),(math.cos(a+.2)*16.6,math.sin(a+.2)*16.6,math.sin(a*3)*4),(math.cos(a+.5)*17.6,math.sin(a+.5)*17.6,math.sin(a*3)*3)],[2.6,1.7,.2]) for a in ang(9)],.8),(255,226,130),"glow",cell=.8)
@thing
def shot_water(s):   # a lance of water: a clear head, and streams that wind round behind it
    c=(120,206,250);s.add("root","head",union([ball((0,0,-3.6),(1.7,1.7,3.2)),limb((0,0,-2),(0,0,5.5),1.4,.3)],.6),c,"glow",cell=.24,to=(62,130,226),fade=.8);s.add("root","streams",union([curve([(math.cos(a+i*.9)*(1.7-i*.22),math.sin(a+i*.9)*(1.7-i*.22),-3.+i*2.6) for i in range(5)],[.5,.62,.5,.36,.1]) for a in ang(3)],.1),(226,246,255),"glow",cell=.2);s.add("root","drops",union([ball((1.5,.9,5.6),.5),ball((-1.2,-1.1,7.),.4),ball((.3,1.3,8.2),.3)],0),c,"glow",cell=.2)
@thing
def shot_wave(s):   # a breaker that comes at you, its crest curling over
    def crest(x,k):return curve([(x,-4.5*k,3.4),(x,0,2.6),(x,4.6*k,1.),(x,7.*k,-1.8),(x,5.6*k,-4.)],[2.6*k,2.2*k,1.7*k,1.2*k,.3])
    X=[(-8,.55),(-4.6,.8),(0,1.),(4.6,.8),(8,.55)];s.add("root","water",union([crest(x,k) for x,k in X],2.6),(74,158,232),"glow",cell=.5,to=(40,92,190),fade=.7)
    s.add("root","foam",union([ball((x+dx,7.2*k+dy,-2.+dz),r*k) for x,k in X for dx,dy,dz,r in((0,0,0,1.5),(1.9,-.3,.5,1.2),(-1.9,-.2,-.6,1.2),(.6,-1.5,-2.,1.))],.5),(240,252,255),"glow",cell=.4)
@thing
def shot_note(s):s.add("root","note",union([ball((-.5,0,0),(1.7,1.25,1.1),(0,0,24)),limb((.9,.4,0),(.9,6.,0),.36,.36),curve([(.9,6.,0),(2.2,5.1,0),(3.1,4.2,0),(2.9,3.1,0)],[.6,.62,.42,.12])],.25),(170,250,226),"glow",cell=.16,to=(70,190,190),fade=.8)
@thing
def shot_venom(s):   # a snake's spit: a sharp green drop
    s.add("root","drop",union([ball((0,0,-.8),(1.15,1.15,1.6)),curve([(0,0,0),(.2,.3,2.4),(-.1,.1,5.)],[1.05,.55,.08])],.3),(196,240,96),"glow",cell=.17,to=(84,170,70),fade=.8);s.add("root","beads",union([ball((.9,.5,3.4),.36),ball((-.7,-.4,4.6),.28)],0),(224,255,150),"glow",cell=.14)
@thing
def shot_flint(s):   # a chipped stone point, bound to its stub
    b=ball((0,0,-.8),(.62,1.9,4.2))
    for x,y,z in((.5,1.5,-1.6),(-.5,1.4,.2),(.5,-1.4,-.4),(-.5,-1.5,-2.),(.55,.2,-2.8),(-.55,-.1,-.8)):b=cut(b,ball((x*1.9,y*1.15,z),(.75,.8,1.)),.12)
    s.add("root","flint",b,(120,220,214),"gloss",cell=.15,to=(54,120,150),fade=.7);s.add("root","cord",union([ring((0,0,2.2+i*.55),.62,.24,(90,0,0)) for i in range(3)],.05),(206,66,62),"leather",cell=.14);s.add("root","stub",limb((0,0,1.8),(0,0,5.),.55,.42),(150,100,66),"wood",cell=.16)
@thing
def shot_javelin(s):
    s.add("root","shaft",limb((0,0,-12),(0,0,14),.52,.4),(156,100,66),"wood",cell=.24);s.add("root","head",both(ball((0,0,-14.),(1.35,.42,4.4)),half((0,0,1),-11.4),.12),(244,236,214),"glow",cell=.2);s.add("root","collar",union([ring((0,0,-11.4),.7,.3,(90,0,0)),ring((0,0,-9.9),.66,.22,(90,0,0))],0),GOLD,"metal",cell=.18)
    s.add("root","grip",limb((0,0,-2.4),(0,0,2.4),.68,.68),(178,58,52),"leather",cell=.22);s.add("root","ribbon",curve([(0,.4,3.),(.5,1.2,5.4),(-.2,1.,8.),(.4,1.8,11.)],[.34,.5,.42,.08]),(206,66,60),"cloth",cell=.2)
@thing
def shot_dart(s):   # Freya's: a needle of light between two falcon feathers
    s.add("root","needle",limb((0,0,-5.6),(0,0,3.4),.1,.44),(196,228,255),"glow",cell=.15,to=(120,170,250),fade=.7);s.add("root","feathers",pair(ball((1.15,0,3.6),(.62,.2,2.6),(0,18,0))),(250,238,212),"hair",cell=.16,to=(206,150,92),fade=.8);s.add("root","ring",ring((0,0,1.6),.62,.24,(90,0,0)),GOLD,"metal",cell=.13)
@thing
def shot_sand(s):   # a gout of the red land's sand, streaming back
    c=(240,180,104);s.add("root","sand",rough(union([ball((0,0,-1.2),(1.5,1.3,2.)),curve([(0,.2,0),(.6,.7,2.8),(.1,.4,6.4)],[1.2,.7,.08]),curve([(0,-.3,0),(-.7,-.5,2.4),(-.3,-.8,5.2)],[1.1,.6,.08])],.4),.28,1.6,7),c,"glow",cell=.18,to=(196,92,58),fade=.8);s.add("root","grains",union([ball((math.cos(a)*1.7,math.sin(a)*1.5,1.+i*1.1),.26) for i,a in enumerate(ang(5,.4))],0),(255,224,160),"glow",cell=.13)
@thing
def shot_silk(s):   # a dart of wound thread, sharp at the nose, three loose ends streaming
    s.add("root","dart",union([limb((0,0,-4.6),(0,0,-1.),.08,.95),limb((0,0,-1.),(0,0,2.6),.95,.3)],.3),(240,232,255),"glow",cell=.15,to=(176,150,232),fade=.7);s.add("root","turns",union([ring((0,0,-2.4+i*.8),(.55,.82,.98,.9,.68,.5)[i],.17,(78,16*(i%2)-8,0)) for i in range(6)],0),(255,255,255),"glow",cell=.12)
    s.add("root","threads",union([curve([(0,0,2.),(math.cos(a)*1.1,math.sin(a)*1.1,4.6),(math.cos(a+.9)*.7,math.sin(a+.9)*.7,7.6),(math.cos(a+1.8)*1.3,math.sin(a+1.8)*1.3,11.)],[.24,.2,.16,.05]) for a in ang(3)],0),(228,216,255),"glow",cell=.13)
@thing
def shot_hoop(s):   # Ne Zha's ring of heaven and earth
    s.add("root","hoop",ring((0,0,0),8.8,.85),(255,206,96),"metal",cell=.34);s.add("root","fire",union([curve([(math.sin(a)*8.8,0,math.cos(a)*8.8),(math.sin(a+.16)*10.2,.3,math.cos(a+.16)*10.2),(math.sin(a+.4)*10.8,.1,math.cos(a+.4)*10.8)],[1.,.75,.08]) for a in ang(9)],.1),(255,150,64),"glow",cell=.3,to=(236,72,48),fade=.6)
    s.add("root","bands",union([ball((math.sin(a)*8.8,0,math.cos(a)*8.8),(1.25,1.25,1.25)) for a in ang(4,.35)],0),(206,60,54),"gloss",cell=.26)
@thing
def shot_sash(s):   # red silk that runs out like a snake and flutters behind
    P=[(math.sin(i*.95)*(.5+i*.16),math.cos(i*.95)*(.4+i*.1),-3.+i*3.) for i in range(11)]
    s.add("root","silk",union([curve([(x+d,y,z) for x,y,z in P],[.3]+[.42]*8+[.34,.1]) for d in(-1.1,-.4,.4,1.1)],.6),(226,62,62),"cloth",cell=.3,to=(170,30,54),fade=.7);s.add("root","hem",pair(curve([(x+1.75,y,z) for x,y,z in P],[.2]+[.26]*8+[.2,.08])),(255,206,96),"metal",cell=.2)
@thing
def shot_cat(s):   # one of Freya's two: leaping, ears back
    c=(150,150,176);s.add("root","body",union([ball((0,0,-2.4),(2.7,2.9,3.6)),ball((0,.2,3.2),(2.7,2.9,3.6)),ball((0,.2,.4),(2.3,2.4,4.)),ball((0,2.6,-7.),(2.8,2.6,2.7)),limb((0,1.2,-3.8),(0,2.2,-6.),2.2,2.),pair(limb((1.6,4.4,-6.8),(2.1,6.9,-5.8),1.1,.15)),ball((0,1.9,-9.),(1.4,1.05,1.2))],1.),c,"hair",cell=.3,to=(98,98,132),fade=.7)
    s.add("root","legs",union([pair(path([(1.6,-1.2,-3.6),(2.,-3.,-6.6),(2.,-2.6,-9.6)],[1.2,.9,.95])),pair(path([(1.7,-1.,4.6),(2.1,-3.2,6.4),(2.1,-3.,10.)],[1.5,.95,.95]))],.3),c,"hair",cell=.28);s.add("root","tail",curve([(0,1.4,6.2),(0,3.2,9.4),(.8,4.8,12.4),(.2,7.,14.6)],[.9,1.25,1.5,.5]),(232,232,246),"hair",cell=.3)
    s.add("root","chest",ball((0,-.6,-5.2),(2.1,2.2,1.8)),(236,236,248),"hair",cell=.26);s.add("root","eyes",pair(ball((1.15,3.1,-9.1),(.55,.6,.4))),(255,214,96),"glow",cell=.14);s.add("root","nose",ball((0,2.3,-10.1),(.4,.3,.3)),(226,120,130),"gloss",cell=.12);s.add("root","collar",ring((0,1.6,-4.8),2.35,.4,(66,0,0)),GOLD,"metal",cell=.2)
@thing
def shot_plume(s):   # a quetzal's long tail feather, tip of red
    s.add("root","vane",cut(union([ball((0,0,.4),(1.5,.24,4.4)),curve([(0,0,3.),(.3,.2,6.),(-.2,.3,9.)],[.9,.6,.08])],.3),union([limb((.3,0,2.),(2.4,0,3.4),.05,.3),limb((-.3,0,.4),(-2.4,0,1.8),.05,.3)],0),.05),(70,214,140),"hair",cell=.18,to=(28,140,150),fade=.7)
    s.add("root","tip",both(ball((0,0,-3.),(1.15,.32,2.4)),half((0,0,1),-2.),.2),(236,84,84),"hair",cell=.16);s.add("root","rib",limb((0,.18,-5.),(0,.18,5.4),.2,.12),(255,246,210),"glow",cell=.11)
@thing
def shot_hammer(s):   # Mjolnir, spinning end over end: a short grip, a squat head
    def head(k,z):return box((0,0,z),(3.4*k,3.4*k,5.4),.7)
    s.add("root","head",head(1.,0),(150,162,182),"metal",cell=.32,to=(104,114,140),fade=.6);s.add("root","bands",union([cut(box((0,0,z),(3.75,3.75,.75),.35),box((0,0,z),(2.6,2.6,2.),.1),.05) for z in(-3.7,3.7)],0),GOLD,"metal",cell=.24);s.add("root","rune",pair(union([limb((3.45,1.7,-1.2),(3.45,-.1,.6),.36,.36),limb((3.45,-.1,.6),(3.45,.5,-.9),.36,.36),limb((3.45,.5,-.9),(3.45,-1.7,1.),.36,.36)],.05)),(126,214,255),"glow",cell=.17)
    s.add("root","grip",limb((0,-3.,0),(0,-10.,0),.95,.85),(120,74,54),"leather",cell=.24);s.add("root","pommel",union([ball((0,-10.6,0),(1.3,1.1,1.3)),ring((0,-3.9,0),1.25,.35)],0),GOLD,"metal",cell=.2)
@thing
def shot_serpent(s):   # Quetzalcoatl's own shape: open jaws, a ruff of plumes, a winding body
    s.big=160;c=(48,176,130);P=[(math.sin(i*.8)*9.6,math.cos(i*.65)*6.4-3.2,8+i*11.5) for i in range(11)];P=[(0,1,-4)]+P;W=[7.]+[7.6-i*.55 for i in range(10)]+[.6]
    s.add("root","body",curve(P,W),c,"cloth",cell=.9,to=(30,104,132),fade=.8)
    s.add("root","skull",union([ball((0,5.,-10),(8.4,5.4,9.)),ball((0,4.4,-20),(6.2,3.4,8.)),pair(ball((5.4,8.4,-11),(2.8,2.4,4.)))],2.4),c,"cloth",cell=.7,to=(30,120,120),fade=.7);s.add("root","jaw",union([ball((0,-4.8,-9),(6.6,2.4,7.)),ball((0,-7.4,-18),(5.,1.8,7.4))],1.6),(36,140,112),"cloth",cell=.6)
    s.add("root","tongue",curve([(0,-3.6,-10),(0,-4.8,-20),(0,-3.4,-29)],[1.9,1.7,.3]),(236,78,92),"gloss",cell=.45);s.add("root","fangs",pair(union([limb((4.2,2.4,-23.5),(4.,-2.8,-25),1.1,.12),limb((3.4,-6.,-22),(3.4,-2.6,-23),.8,.1),limb((5.,1.8,-17),(4.8,-1.2,-17.8),.8,.1)],0)),(255,248,226),"gloss",cell=.35)
    s.add("root","eyes",pair(ball((7.1,8.2,-13.4),(1.3,1.6,2.1))),(255,214,92),"glow",cell=.35)
    def ruff(k,r,l,w,z):return union([ball((math.sin(a)*(r+l*.5),4+math.cos(a)*(r+l*.5),z+abs(math.sin(a))*2),(w,l*.62,.9),(0,0,-math.degrees(a))) for a in [(i-3)*.46+(.23 if k else 0) for i in range(6 if k else 7)]],.2)
    s.add("root","ruff",ruff(0,6,17,2.7,0),(236,84,82),"hair",cell=.6,to=(255,196,84),fade=.6);s.add("root","ruff_back",ruff(1,6,20,3.,3.),(64,210,150),"hair",cell=.6,to=(40,130,200),fade=.6)
    s.add("root","crest",union([ball((P[i][0],P[i][1]+W[i]+1.6,P[i][2]+2),(.8,3.6-.16*i,3.4),(-34,0,0)) for i in range(2,11)],.2),(255,204,92),"hair",cell=.6,to=(236,100,72),fade=.6)

@thing
def shot_coatl(s):   # Xiuhcoatl, the fire serpent: turquoise plates, a nose that curls back, flames down the spine. Flies towards -Z
    s.big=60;c=(56,206,196);P=[(0,.4,-3.)]+[(math.sin(i*.95)*2.3,math.cos(i*.8)*1.1-.8,1.5+i*3.7) for i in range(8)];W=[2.3,2.4,2.3,2.1,1.9,1.6,1.2,.8,.15]
    s.add("root","body",curve(P,W),c,"gloss",cell=.34,to=(24,116,136),fade=.8);s.add("root","bands",union([ring((P[i][0],P[i][1],P[i][2]),W[i]*.98,.26,(90,0,0)) for i in range(2,7)],0),(250,196,86),"metal",cell=.22)
    s.add("root","skull",union([ball((0,.7,-5.),(2.7,2.1,3.)),ball((0,.5,-8.),(1.9,1.2,2.4))],.8),c,"gloss",cell=.26);s.add("root","jaw",union([ball((0,-1.7,-4.8),(2.1,.8,2.4)),ball((0,-2.3,-7.4),(1.5,.6,2.2))],.6),(34,140,146),"gloss",cell=.24)
    s.add("root","nose",curve([(0,1.,-9.6),(0,2.8,-11.6),(0,5.4,-11.2),(0,6.,-8.8),(0,4.8,-7.8)],[1.1,1.05,.9,.65,.3]),c,"gloss",cell=.22,to=(255,190,90),fade=.7);s.add("root","eyes",pair(ball((2.2,1.7,-6.),(.7,.85,.95))),(255,214,92),"glow",cell=.2)
    s.add("root","fangs",pair(limb((1.2,-.1,-9.2),(1.2,-1.9,-9.6),.38,.06)),(255,248,226),"gloss",cell=.16);s.add("root","tongue",curve([(0,-1.,-5.),(0,-1.3,-9.),(0,-.7,-12.)],[.6,.55,.1]),(255,110,60),"glow",cell=.2)
    s.add("root","flames",union([curve([(P[i][0],P[i][1]+W[i]*.7,P[i][2]),(P[i][0],P[i][1]+W[i]+1.5,P[i][2]+1.3),(P[i][0]*1.1,P[i][1]+W[i]+3.4-.2*i,P[i][2]+3.6)],[1.,.8,.08]) for i in range(0,8)]+[curve([(q*1.6,2.,-3.4),(q*2.9,3.6,-1.4),(q*3.,4.4,1.4)],[.9,.7,.08]) for q in(1,-1)],0),(255,214,96),"glow",cell=.26,to=(255,110,46),fade=.7)
@thing
def left_hearth(s):   # the three stones of the hearth, set on the first day of the world
    s.big=40
    for i,a in enumerate(ang(3,.5)):
        x,z=math.sin(a)*8.6,math.cos(a)*8.6;s.add("root","stone_%d"%i,rough(both(ball((x,3.2,z),(4.6,5.4,4.2)),slab(0,9.4),.8),.35,.5,i),(150,146,158),"stone",cell=.5,to=(104,98,120),fade=.6)
        s.add("root","sign_%d"%i,union([ring((x*1.42,4.4,z*1.42),1.6,.34,(90,math.degrees(a),0)),ball((x*1.42,4.4,z*1.42),.7)],0),(70,226,214),"glow",cell=.26)
    s.add("root","logs",union([limb((math.sin(a)*4.6,.9,math.cos(a)*4.6),(-math.sin(a)*2.,2.6,-math.cos(a)*2.),.95,.8) for a in ang(4,.2)],.05),(96,58,44),"wood",cell=.35);s.add("root","coals",ball((0,.5,0),(5.4,1.1,5.4)),(255,150,66),"glow",cell=.4)

@thing
def barque(s):   # the boat the sun crosses the sky in: a crescent of bound reeds, its ends curled into flowers. The prow is at -Z
    s.big=60;Z=[i*3.1 for i in range(-7,8)];rise=lambda z:.0165*z*z+.0000022*z**4*abs(z)/9
    W=[4.3*max(.13,math.cos(z/23.5*math.pi/2))**.8 for z in Z]
    hull=cut(curve([(0,rise(z),z) for z in Z],W),curve([(0,rise(z)+2.7,z) for z in Z[2:-2]],[w*.93 for w in W[2:-2]]),.3)
    s.add("root","hull",hull,(238,188,84),"wood",cell=.42,to=(196,122,52),fade=.6)
    s.add("root","bands",union([curve([(math.sin(a)*w,rise(z)-math.cos(a)*w,z) for a in [-1.75+.35*k for k in range(11)]],[.34]*11) for z,w in list(zip(Z,W))[1:-1:2]],0),(38,96,168),"gloss",cell=.26)
    s.add("root","deck",ball((0,1.0,0),(3.1,.7,11.)),(150,96,58),"wood",cell=.4)
    s.add("root","ends",union([curve([(0,rise(21.5)-.2,q*21.3),(0,rise(21.5)+3.2,q*23.4),(0,rise(21.5)+6.4,q*23.0),(0,rise(21.5)+8.2,q*20.8)],[.75,.68,.62,.8]) for q in(-1,1)],.1),(66,164,118),"gloss",cell=.26)
    s.add("root","flowers",union([ball((math.sin(a)*1.25,rise(21.5)+8.5+math.cos(a)*1.0-abs(math.sin(a))*.2,q*(19.4-.3*math.cos(a))),(.62,.62,1.7)) for q in(-1,1) for a in ang(6)],.35),(250,214,116),"hair",cell=.22,to=(236,120,70),fade=.6)

@thing
def nimbus(s):   # the somersault cloud, as it is painted in old scrolls: a soft flat top to stand on and curls all round
    s.big=60;R=random.Random(4)
    puffs=[ball((0,-5.5,0),(17.,6.5,17.))]+[ball((math.sin(a)*15.5,-5.6+R.uniform(-1.,1.),math.cos(a)*15.5),(R.uniform(7.2,8.8),R.uniform(5.6,6.8),R.uniform(7.2,8.8))) for a in ang(9)]+[ball((math.sin(a)*8.5,-11.5,math.cos(a)*8.5),(8.2,5.6,8.2)) for a in ang(5,.3)]+[ball((0,-15.,0),(6.,4.,6.))]
    s.add("root","cloud",both(union(puffs,1.6),half((0,1,0),0),1.6),(250,250,255),"skin",cell=.7,to=(150,176,232),fade=1.)
    def curl(a,k,m):
        c=(math.sin(a)*19.8,-6.2,math.cos(a)*19.8);q=[]
        for i in range(12):
            b=i*.62*m;r=(5.4-.42*i)*k;w=2.2+.16*i;q.append((c[0]+math.sin(a)*w+math.cos(a)*math.sin(b)*r,c[1]+math.cos(b)*r*.9,c[2]+math.cos(a)*w-math.sin(a)*math.sin(b)*r))
        return curve(q,[(1.5-.07*i)*k for i in range(12)])
    s.add("root","curls",union([curl(a,R.uniform(.85,1.05),1 if i%2 else -1) for i,a in enumerate(ang(9,.35))],.2),(255,252,246),"skin",cell=.5,to=(176,200,244),fade=.7)

@thing
def hair_snake(s):   # one of Medusa's own, as she sees it: the head looks along -Z, the neck runs back, up and out of sight
    s.big=40;P=[(0,0,0),(0,.2,3.),(.9,1.6,6.4),(2.2,5.0,8.8),(2.4,9.4,10.4),(1.2,14.,12.6),(1.,19.,16.),(2.,24.,20.)]
    s.add("root","neck",union([curve(P,[1.35,1.3,1.5,1.8,2.1,2.4,2.7,3.]),ball((0,.25,-1.7),(2.1,1.25,2.5)),ball((0,.1,-4.1),(1.3,.85,1.7)),pair(ball((1.25,.75,-2.2),(.85,.75,1.1)))],.7),(150,212,96),"gloss",cell=.3,to=(104,170,84),fade=.5)
    s.add("root","belly",union([curve([(x*.98,y-.75,z-.35) for x,y,z in P],[.95,.9,1.1,1.3,1.6,1.9,2.2,2.5]),ball((0,-.75,-3.1),(1.35,.5,2.4))],.4),(222,222,150),"skin",cell=.24)
    s.add("root","eyes",pair(ball((1.55,1.05,-2.9),(.5,.55,.6))),(255,206,70),"glow",cell=.14);s.add("root","slits",pair(ball((1.98,1.08,-3.05),(.12,.42,.18))),(30,26,20),"gloss",cell=.1)
    s.add("root","fangs",pair(limb((.75,-.3,-5.),(.72,-1.5,-5.3),.24,.05)),(255,250,230),"gloss",cell=.1);s.add("root","tongue",union([limb((0,-.35,-5.4),(0,-.5,-7.4),.17,.14),pair(limb((0,-.5,-7.4),(.5,-.35,-8.4),.13,.05))],.05),(226,66,86),"gloss",cell=.1)

THIN={"bigleaf":.16,"vine":.16,"serpent_head":.2,"sunstone":.2,"skullrack":.2,"palm":.2,"ceiba":.2,"roots":.2,"lotus_pad":.32,"bat_wing":.26,"basin":.3}   # drawn many times over
DETAIL={"ceiba":.3,"roots":.35,"palm":.3,"vine":.5,"bigleaf":.5,"serpent_head":.35,"sunstone":.35,"skullrack":.35,**{n:.6 for n in("cypress","pine","jungle","far_temple","maya_pyramid","pavilion","far_pyramid")},"ash":1.,"jaguar":1.,"spire":1.,"hound_body":.8,"hound_head":.8,"moonroof":.8}
CLOTH=("ribs","tassel","ribbon","banner","cloth")   # everything else made of "cloth" grows
COAT={**{n:"fur" for n in("body","legs","tail","chest")},**{n:"feather" for n in("feathers","vane","tip","ruff","ruff_back","crest")}}
NOW=[""]
def finish(node,name,kind,p):return {"work":[],**({"coat":COAT[name]} if kind=="hair" and NOW[0] in("shot_cat","shot_dart","shot_plume","shot_serpent") else {"coat":"leaf"} if kind=="cloth" and name not in CLOTH else {"lit":True} if kind=="glow" else {})}
def make(n):
    import paint as Paint
    t=time.time();f=Fig();f.name=n;f.thin=.26;f.finish=finish;NOW[0]=n;ALL[n](f)
    lo=np.min([q[2].lo for q in f.parts],0);hi=np.max([q[2].hi for q in f.parts],0);wide=(hi-lo).max()
    f.painted=True;f.pat=min(1.,(36/wide)**.62)*(.5 if n in("jungle","cypress","pine","ash","ceiba","palm") else 1.);f.top=max(hi[1],1.);f.thin=THIN.get(n,.13 if wide<24 else .26);Paint.SIZE=512 if wide<9 else 1024 if wide<90 else 2048
    k=f.save(os.path.join(OUT,n+".glb"),DETAIL.get(n,1. if wide<40 else .7));return "%-14s %7d triangles %5.1f s"%(n,k,time.time()-t)
if __name__=="__main__":
    names=sys.argv[1:] or list(ALL)
    with Pool(4) as p:
        for l in p.imap_unordered(make,names):print(l,flush=True)
