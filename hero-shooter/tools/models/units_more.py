# The fighters added on 2026-12-23: gods and heroes of China, Egypt, Greece, Mexico and the North.
# Loaded by units_heroes.py, whose helpers and tables it fills. Xochipilli's shape comes from the arena brawler.
import sys,math
H=sys.modules.get("units_heroes") or sys.modules["__main__"]
globals().update({k:v for k,v in vars(H).items() if not k.startswith("__")})
_slab=slab
def slab(poly,axis,rows):return _slab([(b,a) for a,b in poly] if axis=="x" else poly,axis,rows)   # side views are written (z, y)
def both(name,grp,fn,col=None):   # a part for the right side and its mirror
    return[(f"{name}_right",grp.replace("*","right"),fn(1)),(f"{name}_left",grp.replace("*","left"),fn(-1))]
def loin(lo=1.9,w=2.25,d=1.7,flap=True):
    r=[("kilt","body",lathe([(lo,w,d,0),(4.9,1.7,1.25,0)],0,0,True)),("belt","body",lathe([(4.6,1.95,1.45,0),(5.2,1.95,1.45,0)]))]
    return r+([("kilt_flap","body",plate([(-.8,4.9),(.8,4.9),(.7,lo-.5),(-.7,lo-.5)],-2.0,-1.45))] if flap else[])
def bust(w=1.95,d=1.35):return[("torso","body",lathe([(5.0,1.5,1.1,0),(7.2,w,d,0),(8.1,w-.35,d-.25,0)],0,0,True))]
def small(n,**k):return person(n,**{**dict(hip=3.2,wst=4.8,sh=7.6,neck=8.0,ax=2.5,lx=.95,wy=4.6,wz=-1.1),**k})
def collar(r=2.3):return("collar","body",lathe([(7.0,r,r*.74,0),(7.5,r,r*.74,0),(8.3,1.3,1.1,0)],0,0,True))
def sunny(y,r,z=.1):return disc(zlathe,[(z-.2,y,r,r,r*.4),(z+.2,y,r,r,r*.4)])
def ringed(cx,cy,cz,r,t,axis="z",n=12):
    pts=[]
    for i in range(n+1):
        a=math.tau*i/n;u,v=r*math.cos(a),r*math.sin(a)
        pts.append((cx+u,cy+v,cz,t) if axis=="z" else(cx,cy+v,cz+u,t) if axis=="x" else(cx+u,cy,cz+v,t))
    return rod(pts)
def falcon(crown):   # hooked beak, dark cheek marks, a striped cloth behind
    A=[("neck","head",lathe([(7.9,.95,.9,0),(9.2,.9,.95,0)],0,0,True)),("head","head",lathe([(8.7,1.15,1.35,0,-.75),(10.1,1.45,1.6,0,-.8),(11.2,1.05,1.3,0,-.5)],0,0,True)),
     ("beak","head",rod([(0,9.9,-2.1,.6),(0,9.8,-3.0,.46),(0,9.1,-3.6,.26),(0,8.5,-3.5,.08)])),("wig","head",lathe([(7.2,1.75,.8,0,.75),(10.4,1.7,1.05,0,.6),(11.7,1.45,1.4,0,.15)],0,0,True))]
    A+=both("eye","head",lambda s:slab([(-2.0,9.9),(-1.25,9.8),(-1.25,10.5),(-2.0,10.35)],"x",[(s*1.38 if s>0 else -1.52,1),(1.52 if s>0 else -1.38,1)]))
    A+=both("mark","head",lambda s:plate([(s*.7,9.8),(s*1.15,9.8),(s*1.2,8.6),(s*.85,8.9)],-2.2,-1.5))+both("lappet","head",lambda s:plate([(s*1.05,10.2),(s*1.8,10.2),(s*1.8,6.8),(s*.95,6.8)],-1.0,-.4))
    return A+crown
# ---------- CHANG'E: lady of the moon. Looped hair, pale gown, a floating ribbon, a crescent in her hand and the jade rabbit on her shoulder ----------
MOON,ICE,NIGHT,SILV,JADE2,INKH=(246,240,214),(196,214,238),(92,104,168),(206,212,226),(128,196,166),(46,42,62)
A=limbs(2.45,lambda c:lathe([(4.3,.45,.58,0),(5.0,.45,.58,0),(5.0,1.35,1.2,0),(6.3,1.0,1.0,0),(8.0,.66,.8,0)],c,0,True),.9,lambda c:shin(c,.88,2.6))
A+=[("gown","body",lathe([(.4,2.7,2.1,0),(2.6,2.0,1.55,0),(6.0,1.6,1.2,0)],0,0,True)),("gown_front","body",plate([(-.6,5.9),(.6,5.9),(1.0,.6),(-1.0,.6)],-2.2,-1.15)),("belt","body",lathe([(5.4,1.8,1.35,0),(6.3,1.8,1.35,0)])),("torso","body",lathe([(6.0,1.5,1.1,0),(7.1,1.75,1.3,0),(8.1,1.45,1.05,0)],0,0,True)),
 ("head","head",head(8.0,2.9,1.35,1.35)),("hair","head",lathe([(8.4,1.65,.9,0,.85),(10.4,1.7,1.7,0,.15),(11.4,1.3,1.35,0,.15)],0,0,True)),("hair_long","head",plate([(-1.6,10.4),(1.6,10.4),(1.7,6.0),(.9,2.6),(-.9,2.6),(-1.7,6.0)],1.45,2.1)),
 ("comb","head",plate([(-1.1,11.0),(1.1,11.0),(1.3,11.8),(.6,12.4),(-.6,12.4),(-1.3,11.8)],-1.35,-1.0)),("mark","head",plate([(-.2,10.35),(.2,10.35),(0,10.0)],-1.55,-1.3))]
A+=both("loop","head",lambda s:ringed(s*1.25,13.0,.3,1.15,.3))
A+=[("ribbon","ribbon",rod([(-3.4,4.0,-.6,.2),(-3.5,6.6,1.0,.24),(-2.6,9.6,2.6,.26),(0,11.4,3.2,.26),(2.6,9.6,2.6,.26),(3.5,6.6,1.0,.24),(3.7,4.0,-.6,.2)])),("ribbon_end_right","ribbon",slab([(3.3,4.2),(4.0,4.2),(4.7,2.0),(4.2,.6),(3.6,2.0)],"z",[(-.75,1),(-.45,1)])),("ribbon_end_left","ribbon",slab([(-3.2,4.2),(-3.9,4.2),(-4.6,2.0),(-4.1,.6),(-3.5,2.0)],"z",[(-.75,1),(-.45,1)])),
 ("moon","weapon",slab([(-5.4,4.3),(-4.6,2.9),(-3.2,2.0),(-1.6,1.9),(-.2,2.7),(-1.6,2.9),(-2.9,3.4),(-3.8,4.4),(-4.2,5.6),(-3.9,7.0),(-3.2,8.0),(-1.9,8.8),(-.4,9.1),(-1.8,9.7),(-3.4,9.4),(-4.8,8.3),(-5.5,6.6)],"x",[(2.4,1),(2.85,1)])),("grip","weapon",rod([(2.62,4.6,-.6,.26),(2.62,4.6,-4.0,.26)])),
 ("rabbit","body",lathe([(7.7,.55,.6,0),(8.4,.7,.7,0),(9.0,.45,.5,0)],-2.0,.1,True)),("rabbit_head","body",lathe([(8.8,.45,.45,0),(9.3,.55,.55,0),(9.8,.35,.35,0)],-2.0,-.35,True)),("rabbit_ear_1","body",lathe([(9.6,.16,.14,0),(10.9,.12,.1,0,.2)],-1.8,-.2,True)),("rabbit_ear_2","body",lathe([(9.6,.16,.14,0),(10.8,.12,.1,0,.3)],-2.25,-.2,True))]
U["chang_e"]=(small("chang_e",ax=2.45,lx=.9,hip=2.6,extra={"ribbon":("body",(0,8,1.5))}),A);ALIAS["chang_e"]="oracle"
al=[(5.0,SKIN),(5.6,NIGHT),(6.6,ICE),(99,MOON)]
COL["chang_e"]=dict(arm_right=al,arm_left=al,leg_right=SKIN,leg_left=SKIN,gown=[(1.2,NIGHT),(2.4,(136,150,206)),(4.0,ICE),(99,MOON)],gown_front=[(1.3,NIGHT),(99,JADE2)],belt=NIGHT,torso=ICE,head=SKIN,hair=INKH,hair_long=INKH,comb=GOLD,mark=(206,70,84),loop_right=INKH,loop_left=INKH,ribbon=(214,170,206),ribbon_end_right=(214,170,206),ribbon_end_left=(214,170,206),moon=MOON,grip=NIGHT,rabbit=(244,242,236),rabbit_head=(244,242,236),rabbit_ear_1=(240,190,196),rabbit_ear_2=(240,190,196))
# ---------- HOU YI: the archer who shot down nine suns. Lacquered armour, topknot, a great red bow, and one captured sun on his back ----------
A=base("archer","hat","hair","quiver","arrows","bow","bowstring")
A+=[("hair","head",lathe([(8.6,1.6,1.0,0,.75),(10.2,1.65,1.7,0,.1),(11.2,1.25,1.3,0,.1)],0,0,True)),("topknot","head",lathe([(11.0,.55,.55,0),(11.8,.75,.75,0),(12.6,.45,.45,0)],0,.3,True)),("pin","head",rod([(-1.3,11.7,.3,.12),(1.3,11.7,.3,.12)])),("beard","head",plate([(-.7,8.9),(.7,8.9),(.5,8.0),(0,7.3),(-.5,8.0)],-1.65,-1.3)),("band","head",lathe([(9.9,1.75,1.8,0,.05),(10.4,1.75,1.8,0,.05)])),
 ("cuirass","body",lathe([(5.3,2.0,1.5,0),(7.2,2.35,1.75,0),(8.2,1.6,1.3,0)],0,0,True)),("mirror","body",disc(zlathe,[(-2.05,7.0,.8,.8,.3),(-1.6,7.0,.8,.8,.3)]))]
A+=both("pauldron","body",lambda s:lathe([(6.9,1.3,1.4,0),(7.4,1.35,1.45,0),(8.3,.7,.8,0)],s*2.6,0,True))+both("tasset","body",lambda s:plate([(s*.4,4.8),(s*2.1,4.8),(s*2.4,2.4),(s*.6,2.0)],-2.0,-1.6))
A+=[("sun","body",disc(zlathe,[(1.9,6.6,1.7,1.7,.7),(2.5,6.6,1.7,1.7,.7)]))]
for i in range(8):
    a=math.tau*i/8;c,s_=math.cos(a),math.sin(a);A.append((f"ray_{i+1}","body",slab([(c*1.7-s_*.4,6.6+s_*1.7+c*.4),(c*1.7+s_*.4,6.6+s_*1.7-c*.4),(c*2.9,6.6+s_*2.9)],"z",[(2.05,1),(2.35,1)])))
yz=[(-3.0,1.5),(-1.6,.2),(.8,-1.4),(3.4,-2.1),(5.0,-1.6),(6.6,-2.1),(9.2,-1.4),(11.6,.2),(13.0,1.5)];rr=[.16,.26,.38,.44,.5,.44,.38,.26,.16]
A+=[("bow","weapon",rod([(-3.1,y,z,r) for (y,z),r in zip(yz,rr)])),("bowstring","weapon",rod([(-3.1,-2.9,1.45,.09),(-3.1,12.9,1.45,.09)])),("bow_tip_1","weapon",lathe([(12.6,.35,.35,0),(13.5,.2,.2,0)],-3.1,1.5,True)),("bow_tip_2","weapon",lathe([(-3.5,.2,.2,0),(-2.6,.35,.35,0)],-3.1,1.5,True))]
U["hou_yi"]=(ren("archer","hou_yi"),A);ALIAS["hou_yi"]="archer"
LACQ,TEALG,EMBR=(158,40,44),(46,92,98),(244,158,62)
COL["hou_yi"]=dict(arm_right=[(5.4,TAN),(6.45,GOLD),(99,LACQ)],arm_left=[(5.4,TAN),(6.45,GOLD),(99,LACQ)],leg_right=[(2.2,INKB),(9,TEALG)],leg_left=[(2.2,INKB),(9,TEALG)],tunic=[(3.2,GOLD),(9,TEALG)],belt=GOLD,torso=LACQ,head=TAN,hair=INKH,topknot=INKH,pin=GOLD,beard=INKH,band=LACQ,cuirass=[(5.9,GOLD),(7.6,LACQ),(99,GOLD)],mirror=GOLD,pauldron_right=[(7.3,GOLD),(99,LACQ)],pauldron_left=[(7.3,GOLD),(99,LACQ)],tasset_right=[(2.8,GOLD),(99,LACQ)],tasset_left=[(2.8,GOLD),(99,LACQ)],sun=EMBR,bow=LACQ,bowstring=CREAM,bow_tip_1=GOLD,bow_tip_2=GOLD,**{f"ray_{i}":GOLD for i in range(1,9)})
# ---------- PATROCLUS: Achilles' beloved, bareheaded, blue cloak, bronze on loan and a javelin ----------
SKYB,CURL=(86,136,190),(116,72,46)
A=base("hoplite","helmet","nose_guard","crest","shield")
A+=[("hair","head",lathe([(8.7,1.6,1.0,0,.7),(10.2,1.75,1.75,0,.1),(11.2,1.35,1.4,0,.1)],0,0,True))]
for i,(x,y,z) in enumerate(((1.3,11.0,-.9),(-1.3,11.0,-.9),(0,11.3,-1.1),(1.6,10.4,.6),(-1.6,10.4,.6),(0,11.5,.6),(.9,9.6,1.6),(-.9,9.6,1.6))):A.append((f"curl_{i+1}","head",lathe([(y-.55,.45,.45,0),(y,.7,.7,0),(y+.55,.4,.4,0)],x,z,True)))
A+=[("cloak","body",plate([(-2.4,8.3),(2.4,8.3),(2.9,4.4),(2.4,1.2),(-2.4,1.2),(-2.9,4.4)],1.5,1.95)),("brooch","body",disc(zlathe,[(-1.9,7.9,.45,.45,.2),(-1.5,7.9,.45,.45,.2)],1.4)),("shield","arm_left",disc(xlathe,[(-4.1,1.0),(-3.8,1.9),(-3.4,2.1)],5.0,-.5)),("boss","arm_left",disc(xlathe,[(-4.35,.5),(-4.0,.7)],5.0,-.5)),("javelins","body",rod([(-1.6,3.6,2.3,.2),(1.5,11.6,2.5,.2)])),("javelins_2","body",rod([(-.9,3.4,2.4,.2),(2.3,11.2,2.6,.2)]))]
U["patroclus"]=(ren("hoplite","patroclus"),A);ALIAS["patroclus"]="hoplite"
COL["patroclus"]=dict({k:v for k,v in COL["achilles"].items() if k not in("helmet","nose_guard","crest")},kilt=[(3.1,GOLD),(9,SKYB)],cuirass=BRONZE,leg_right=[(.5,WOOD),(2.9,BRONZE),(9,TAN)],leg_left=[(.5,WOOD),(2.9,BRONZE),(9,TAN)],hair=CURL,cloak=[(1.8,GOLD),(99,SKYB)],brooch=GOLD,shield=[(99,SKYB)],boss=GOLD,javelins=WOOD,javelins_2=WOOD,**{f"curl_{i}":CURL for i in range(1,9)})
# ---------- HEPHAESTUS: the smith. Broad arms, soot-dark beard, leather apron, one leg of his own making ----------
def brawn(c):return lathe([(4.1,.85,.95,0),(5.0,.85,.95,0),(5.0,1.0,1.15,0),(6.0,1.0,1.15,0),(6.0,.82,1.0,0),(8.4,1.2,1.35,0),(9.2,.8,.9,0)],c,0,True)
SOOT,LEATH,HOT=(74,60,58),(132,84,52),(255,176,70)
A=limbs(3.25,brawn,1.25,lambda c:lathe([(0,.85,1.35,0,-.25),(.9,.85,1.2,0,-.2),(.9,.75,.9,0),(3.8,1.05,1.2,0)],c,0,True))
A+=[("tunic","body",lathe([(2.6,2.5,1.85,0),(5.2,2.1,1.5,0)],0,0,True)),("apron","body",plate([(-1.5,7.8),(1.5,7.8),(2.0,5.0),(1.9,1.6),(-1.9,1.6),(-2.0,5.0)],-2.3,-1.8)),("belt","body",lathe([(4.9,2.4,1.9,0),(5.6,2.4,1.9,0)])),("tongs","body",rod([(2.3,5.2,-1.2,.18),(2.6,2.6,-1.4,.18)])),
 ("torso","body",lathe([(5.4,2.0,1.45,0),(7.4,2.65,1.85,0),(8.9,2.55,1.65,0),(9.5,1.3,1.1,0)],0,0,True)),("strap","body",slab([(-2.0,9.2),(-1.2,9.4),(1.6,5.4),(.8,5.2)],"z",[(-2.15,1),(-1.85,1)])),
 ("head","head",head(9.4,3.0,1.5,1.5)),("beard","head",plate([(-1.6,10.6),(1.6,10.6),(1.7,9.2),(1.0,7.4),(0,6.8),(-1.0,7.4),(-1.7,9.2)],-2.0,-1.1)),("hair","head",lathe([(9.8,1.8,1.0,0,.8),(11.8,1.85,1.8,0,.1),(12.8,1.3,1.4,0,.1)],0,0,True)),("cap","head",lathe([(11.7,1.95,1.95,0,.05),(12.4,1.9,1.9,0,.05),(13.6,1.0,1.0,0,.5)],0,0,True)),("moustache","head",plate([(-1.1,10.5),(1.1,10.5),(1.3,9.9),(0,10.2),(-1.3,9.9)],-2.15,-1.9)),
 ("brace_1","leg_right",lathe([(.9,1.0,1.15,0),(1.5,1.0,1.15,0)],1.25,0,True)),("brace_2","leg_right",lathe([(2.6,1.2,1.35,0),(3.2,1.2,1.35,0)],1.25,0,True)),("brace_rod","leg_right",rod([(2.35,1.0,0,.18),(2.5,3.2,0,.18)])),
 ("handle","weapon",rod([(3.35,2.6,-1.2,.28),(3.35,9.4,-1.2,.28)])),("hammer","weapon",slab([(-2.9,8.2),(.5,8.2),(.5,10.6),(-2.9,10.6)],"x",[(2.35,1),(4.35,1)])),("hot","weapon",slab([(-3.35,8.4),(-2.85,8.4),(-2.85,10.4),(-3.35,10.4)],"x",[(2.5,1),(4.2,1)]))]
U["hephaestus"]=(person("hephaestus",hip=3.6,wst=5.2,sh=8.9,neck=9.4,ax=3.25,lx=1.25,wy=4.6,wz=-1.2),A);ALIAS["hephaestus"]="supplicant"
al=[(5.0,TAN),(6.0,LEATH),(99,TAN)]
COL["hephaestus"]=dict(arm_right=al,arm_left=al,leg_right=BRONZE,leg_left=[(.9,WOOD),(99,TAN)],tunic=(150,66,48),apron=[(2.4,SOOT),(99,LEATH)],belt=SOOT,tongs=IRON,torso=TAN,strap=LEATH,head=TAN,beard=SOOT,hair=SOOT,cap=LEATH,moustache=SOOT,brace_1=GOLD,brace_2=GOLD,brace_rod=GOLD,handle=WOOD,hammer=IRON,hot=HOT)
# ---------- ARACHNE: the weaver. A woman to the waist, a spider below, spindle in hand ----------
SPID,SPID2,VIO=(62,48,70),(110,72,112),(150,92,160)
A=[("arm_right","arm_right",slim(2.4)),("arm_left","arm_left",slim(-2.4))]
for s,k in((1,"right"),(-1,"left")):
    for i,(z0,z1) in enumerate(((-.9,-4.2),(-.1,-1.5),(.7,1.6),(1.4,4.4))):
        A.append((f"spider_{k}_{i+1}","leg_"+k,rod([(s*1.0,3.3,z0,.42),(s*2.9,5.2-.3*i,z0+(z1-z0)*.4,.38),(s*4.4,2.8,z0+(z1-z0)*.8,.28),(s*5.0,0,z1,.1)])))
A+=[("thorax","body",lathe([(2.4,1.4,1.7,0),(3.4,2.0,2.2,0),(4.9,1.6,1.4,0)],0,0,True)),("abdomen","abdomen",zlathe([(1.4,3.7,1.0,.9,0),(3.0,4.3,2.2,1.9,0),(5.2,4.5,2.3,2.0,0),(6.8,4.1,1.2,1.1,0),(7.4,3.8,.3,.3,0)])),("mark","abdomen",plate([(-1.0,6.0),(1.0,6.0),(.25,5.2),(1.0,4.4),(-1.0,4.4),(-.25,5.2)],7.0,7.0+.01) if 0 else lathe([(6.0,1.0,1.4,0),(6.65,.8,1.1,0)],0,4.2,True)),
 ("belt","body",lathe([(4.6,1.8,1.4,0),(5.2,1.8,1.4,0)])),("torso","body",lathe([(5.0,1.4,1.05,0),(7.0,1.75,1.3,0),(8.1,1.45,1.05,0)],0,0,True)),("shawl","body",lathe([(6.7,2.2,1.65,0),(7.5,2.2,1.65,0),(8.3,1.3,1.1,0)],0,0,True)),
 ("head","head",head(8.0,2.9,1.35,1.35)),("hair","head",lathe([(8.4,1.65,.95,0,.8),(10.4,1.7,1.7,0,.15),(11.4,1.3,1.35,0,.15)],0,0,True)),("bun","head",lathe([(11.0,.8,.8,0),(11.8,1.05,1.05,0),(12.6,.6,.6,0)],0,.7,True)),("needle","head",rod([(-1.7,12.6,.7,.12),(1.7,11.2,.7,.12)])),
 ("spindle","weapon",rod([(2.6,1.6,-1.1,.18),(2.6,9.4,-1.1,.18)])),("wool","weapon",lathe([(5.6,.4,.4,0),(7.0,1.0,1.0,0),(8.4,.4,.4,0)],2.6,-1.1,True)),("whorl","weapon",disc(lathe,[(2.4,1.1,1.1,.4),(3.0,1.1,1.1,.4)],2.6,-1.1))]
for i,(x,y) in enumerate(((.35,10.6),(-.35,10.6),(.85,10.75),(-.85,10.75))):A.append((f"eye_{i+1}","head",plate([(x-.16,y-.16),(x+.16,y-.16),(x+.16,y+.16),(x-.16,y+.16)],-1.6,-1.3)))
U["arachne"]=(small("arachne",ax=2.4,lx=1.0,extra={"abdomen":("body",(0,3.7,1.4))}),A);ALIAS["arachne"]="oracle"
al=[(5.3,SKIN),(6.0,VIO),(99,SKIN)]
COL["arachne"]=dict(arm_right=al,arm_left=al,thorax=SPID,abdomen=SPID,mark=VIO,belt=GOLD,torso=VIO,shawl=CREAM,head=SKIN,hair=(58,40,48),bun=(58,40,48),needle=GOLD,spindle=WOOD,wool=CREAM,whorl=GOLD,**{f"eye_{i}":(210,60,90) for i in range(1,5)},**{f"spider_{k}_{i}":[(1.2,SPID2),(2.6,SPID),(3.2,SPID2),(99,SPID)] for k in("right","left") for i in range(1,5)})
# ---------- CHARON: the ferryman, standing in his skiff. Hood, grey beard, lantern eyes, a long oar and a string of fares ----------
RAG,RAG2,GREY,GHOST=(74,78,92),(48,52,66),(150,154,150),(130,226,206)
A=limbs(2.5,bony,.9,lambda c:shin(c,.8,2.6))
A+=[("robe","body",lathe([(1.0,2.4,1.9,0),(5.0,1.7,1.3,0)],0,0,True)),("belt","body",rod([(-1.7,5.1,-1.2,.2),(0,4.8,-1.6,.2),(1.7,5.1,-1.2,.2)])),("torso","body",lathe([(4.9,1.7,1.3,0),(7.2,2.1,1.5,0),(8.2,1.6,1.3,0)],0,0,True)),
 ("head","head",head(8.0,2.7,1.25,1.25)),("beard","head",plate([(-.9,9.0),(.9,9.0),(.8,7.4),(.2,5.6),(-.2,5.6),(-.8,7.4)],-1.7,-1.2)),("hood","head",lathe([(7.9,1.95,1.6,0,.45),(10.2,1.9,1.55,0,.5),(11.6,1.3,1.2,0,.6),(12.4,.4,.5,0,1.1)],0,0,True)),
 ("boat","boat",lathe([(.0,1.1,3.0,0),(.7,1.9,4.4,0),(1.7,2.3,5.2,0)],0,0,True)),("rim","boat",lathe([(1.5,2.5,5.4,0),(1.95,2.5,5.4,0)],0,0,True)),("prow","boat",rod([(0,1.2,-4.8,.5),(0,3.2,-6.0,.4),(0,4.8,-6.0,.35),(0,5.4,-5.2,.25)])),("stern","boat",rod([(0,1.2,4.8,.5),(0,2.8,5.8,.35)])),("lantern","boat",lathe([(3.4,.3,.3,0),(3.7,.55,.55,0),(4.6,.55,.55,0),(5.0,.2,.2,0)],0,-5.1,True)),
 ("oar","weapon",rod([(2.75,-.6,-1.1,.24),(2.75,13.6,-1.1,.24)])),("blade","weapon",slab([(2.35,-3.2),(3.15,-3.2),(3.5,-.8),(3.1,.8),(2.4,.8),(2.0,-.8)],"z",[(-1.3,1),(-.9,1)]))]
A+=both("eye","head",lambda s:plate([(s*.3,9.7),(s*.8,9.7),(s*.8,10.1),(s*.3,10.1)],-1.5,-1.2))
for i,(x,y) in enumerate(((1.1,7.2),(.4,6.8),(-.4,6.8),(-1.1,7.2))):A.append((f"coin_{i+1}","body",disc(zlathe,[(-1.75,y,.42,.42,.18),(-1.5,y,.42,.42,.18)],x)))
U["charon"]=(small("charon",hip=2.8,lx=.9,extra={"boat":("charon",(0,.4,0))}),A);ALIAS["charon"]="oracle"
al=[(4.9,GREY),(99,RAG)]
COL["charon"]=dict(arm_right=al,arm_left=al,leg_right=RAG2,leg_left=RAG2,robe=[(1.8,RAG2),(99,RAG)],belt=WOOD,torso=RAG,head=GREY,beard=(200,204,200),hood=RAG2,boat=[(.7,DARK),(99,WOOD)],rim=(150,102,66),prow=(150,102,66),stern=(150,102,66),lantern=GHOST,oar=WOOD,blade=(150,102,66),eye_right=GHOST,eye_left=GHOST,**{f"coin_{i}":GOLD for i in range(1,5)})
# ---------- KHEPRI: the sun at dawn. A scarab where his head should be, wing cases down his back, the new sun over all ----------
BRNZ,SHELL,SHELL2,LINEN2,LAPI,TURQU=(142,92,62),(38,82,92),(62,138,132),(230,224,204),(48,80,152),(74,176,172)
A=limbs(2.5,slim,.95,lambda c:shin(c,.95,3.2))+loin()+bust()+[collar()]
A+=[("neck","head",lathe([(7.9,.8,.8,0),(9.0,.8,.8,0)],0,0,True)),("shell","head",lathe([(8.6,1.3,1.0,0),(9.4,1.95,1.35,0),(11.2,1.9,1.35,0),(12.2,1.3,1.0,0)],0,0,True)),("face","head",plate([(-.9,10.2),(.9,10.2),(1.2,9.2),(.8,8.3),(-.8,8.3),(-1.2,9.2)],-1.75,-1.2)),("seam","head",plate([(-.12,12.1),(.12,12.1),(.12,10.2),(-.12,10.2)],-1.5,-1.2)),
 ("sun","head",disc(zlathe,[(-.3,14.0,1.5,1.5,.6),(.4,14.0,1.5,1.5,.6)]))]
A+=both("eye","head",lambda s:lathe([(8.9,.3,.3,0),(9.5,.35,.35,0),(9.9,.2,.2,0)],s*1.15,-1.5,True))+both("claw","head",lambda s:rod([(s*1.4,11.6,-.4,.3),(s*2.3,12.8,-.5,.26),(s*2.0,14.4,-.4,.2),(s*1.5,15.0,-.3,.08)]))+both("feeler","head",lambda s:rod([(s*.6,8.5,-1.6,.16),(s*1.2,7.9,-2.4,.18),(s*1.7,8.2,-2.8,.1)]))
A+=both("case","wing_*",lambda s:slab([(s*.15,8.0),(s*1.5,7.8),(s*2.2,5.6),(s*1.8,2.8),(s*.3,1.8)],"z",[(1.4,1),(2.0,.8)]))+both("glass","wing_*",lambda s:slab([(s*.3,7.2),(s*1.6,7.2),(s*2.4,4.6),(s*1.6,1.6),(s*.4,1.2)],"z",[(1.2,1),(1.35,1)]))
A+=[("staff","weapon",rod([(2.7,.8,-1.1,.22),(2.7,10.6,-1.1,.22)])),("dawn","weapon",lathe([(10.4,.6,.6,0),(11.4,1.15,1.15,0),(12.4,.6,.6,0)],2.7,-1.1,True)),("cradle","weapon",plate([(1.4,11.6),(1.7,10.3),(2.7,9.7),(3.7,10.3),(4.0,11.6),(4.4,10.4),(3.6,9.2),(1.8,9.2),(1.0,10.4)],-1.35,-.85))]
WG=lambda s:("body",(s*.4,7.8,1.4))
U["khepri"]=(small("khepri",extra={"wing_right":WG(1),"wing_left":WG(-1)}),A);ALIAS["khepri"]="oracle"
al=[(5.3,BRNZ),(6.0,GOLD),(99,BRNZ)];lg=[(.8,GOLD),(99,BRNZ)];DAWN=(255,190,96)
COL["khepri"]=dict(arm_right=al,arm_left=al,leg_right=lg,leg_left=lg,kilt=[(2.4,GOLD),(99,LINEN2)],kilt_flap=[(2.2,GOLD),(3.4,TURQU),(99,LAPI)],belt=GOLD,torso=BRNZ,collar=[(7.3,TURQU),(7.7,GOLD),(99,LAPI)],neck=SHELL,shell=[(9.4,SHELL),(10.2,SHELL2),(99,SHELL)],face=SHELL2,seam=GOLD,sun=DAWN,eye_right=GOLD,eye_left=GOLD,claw_right=SHELL,claw_left=SHELL,feeler_right=SHELL2,feeler_left=SHELL2,case_right=[(3.0,GOLD),(99,SHELL2)],case_left=[(3.0,GOLD),(99,SHELL2)],glass_right=(206,190,140),glass_left=(206,190,140),staff=WOOD,dawn=DAWN,cradle=GOLD)
# ---------- SET: lord of the red land. The strange beast's head, square ears, a forked tail, the was-sceptre ----------
REDL,DUSK,SANDY=(170,58,44),(66,46,50),(214,172,112)
A=limbs(2.6,lambda c:slim(c,1.12),1.0,lambda c:shin(c,1.0,3.2))+loin(lo=2.2)+bust(2.1,1.45)+[collar(2.4)]
A+=[("neck","head",lathe([(7.9,1.0,1.0,0),(9.2,.95,1.1,0,-.1)],0,0,True)),("head","head",lathe([(8.9,1.15,1.35,0,-.2),(10.4,1.25,1.45,0,-.1),(11.2,.95,1.0,0,.1)],0,0,True)),("snout","head",rod([(0,10.2,-1.2,.85),(0,9.9,-2.4,.68),(0,9.2,-3.6,.52),(0,8.2,-4.4,.4),(0,7.7,-4.5,.2)])),("mane","head",lathe([(7.4,1.5,.8,0,.8),(10.4,1.45,1.0,0,.6),(11.6,1.0,1.0,0,.3)],0,0,True))]
A+=both("ear","head",lambda s:slab([(s*.4,11.0),(s*1.0,11.0),(s*1.6,14.2),(s*1.7,15.2),(s*.6,15.2),(s*.5,14.2)],"z",[(-.3,1),(.3,1)]))+both("eye","head",lambda s:slab([(-1.5,10.3),(-.9,10.3),(-.9,10.75),(-1.5,10.6)],"x",[(1.12 if s>0 else -1.32,1),(1.32 if s>0 else -1.12,1)]))
A+=both("cuff","arm_*",lambda s:lathe([(4.9,.8,.95,0),(5.9,.85,1.0,0)],s*2.6,0,True))
A+=[("tail_a","tail",rod([(0,3.8,1.2,.34),(0,3.2,2.8,.3),(0,4.4,4.6,.28)])),("tail_b","tail_tip",rod([(0,4.3,4.5,.28),(0,6.4,5.4,.26)])),("fork_1","tail_tip",rod([(0,6.2,5.4,.24),(.7,7.6,5.8,.12)])),("fork_2","tail_tip",rod([(0,6.2,5.4,.24),(-.7,7.6,5.8,.12)])),
 ("staff","weapon",rod([(2.8,.4,-1.1,.24),(2.8,12.6,-1.1,.24)])),("was_head","weapon",rod([(2.8,12.4,-.5,.5),(2.8,12.9,-1.4,.5),(2.8,12.5,-2.6,.38),(2.8,11.8,-3.4,.2)])),("was_ears","weapon",slab([(-.8,13.0),(-.3,13.0),(.1,14.6),(-.5,14.6)],"x",[(2.4,1),(3.2,1)])),("was_fork","weapon",plate([(2.4,1.0),(3.2,1.0),(3.6,-.6),(3.1,-.6),(2.8,.3),(2.5,-.6),(2.0,-.6)],-1.3,-.9))]
U["set"]=(small("set",ax=2.6,lx=1.0,extra={"tail":("body",(0,3.8,1.2)),"tail_tip":("tail",(0,4.3,4.5))}),A);ALIAS["set"]="oracle"
al=DUSK;lg=[(.8,GOLD),(99,DUSK)]
COL["set"]=dict(arm_right=al,arm_left=al,leg_right=lg,leg_left=lg,kilt=[(2.7,GOLD),(99,REDL)],kilt_flap=[(2.3,GOLD),(99,SANDY)],belt=GOLD,torso=DUSK,collar=[(7.3,GOLD),(7.7,REDL),(99,GOLD)],neck=DUSK,head=DUSK,snout=DUSK,mane=REDL,ear_right=[(13.9,DUSK),(99,REDL)],ear_left=[(13.9,DUSK),(99,REDL)],eye_right=HOT,eye_left=HOT,cuff_right=GOLD,cuff_left=GOLD,tail_a=DUSK,tail_b=DUSK,fork_1=REDL,fork_2=REDL,staff=INKB,was_head=GOLD,was_ears=GOLD,was_fork=GOLD)
# ---------- HORUS: the falcon king. Double crown, great wings, spear, the winged sun on his arm ----------
def feather(s):
    P1=(s*.9,7.6);tips=[(6.6,10.8),(7.0,8.2),(6.6,5.8),(5.7,3.8),(4.4,2.4),(3.0,1.8),(1.6,2.0)];pts=[P1,(s*3.4,10.2)]
    for i,(x,y) in enumerate(tips):
        pts.append((s*x,y))
        if i<len(tips)-1:nx,ny=tips[i+1];pts.append((s*((x+nx)/2-.6),(y+ny)/2+.5))
    return slab(pts,"z",[(1.6,1),(1.95,1)])
def down(s):return slab([(s*.8,7.8),(s*3.3,10.0),(s*5.2,9.8),(s*4.6,7.6),(s*3.0,5.6),(s*1.4,4.8)],"z",[(1.4,1),(1.62,1)])
crown=[("red_crown","head",lathe([(11.0,1.6,1.6,0,.1),(12.4,1.9,1.9,0,.1),(12.6,1.7,1.7,0,.1)],0,0,True)),("red_back","head",plate([(-.7,12.2),(.7,12.2),(.6,15.6),(-.6,15.6)],1.3,1.9)),("white_crown","head",lathe([(12.0,1.3,1.3,0),(14.0,1.15,1.15,0),(15.4,.6,.6,0),(16.2,.7,.7,0),(16.7,.3,.3,0)],0,.1,True)),("cobra","head",rod([(0,11.6,-1.7,.3),(0,12.6,-2.2,.36),(0,13.2,-1.9,.16)]))]
A=limbs(2.7,lambda c:slim(c,1.25),1.05,lambda c:shin(c,1.08,3.2))+loin(lo=1.8,w=2.4,d=1.8)+bust(2.3,1.55)+[collar(2.55)]+falcon(crown)
A+=[("plate_","body",lathe([(5.4,1.85,1.45,0),(7.0,2.4,1.7,0)],0,0,True))]+both("cuff","arm_*",lambda s:lathe([(4.8,.85,1.0,0),(5.9,.9,1.05,0)],s*2.7,0,True))+both("wing","wing_*",feather)+both("down","wing_*",down)
A+=[("shaft","weapon",rod([(2.95,-.4,-1.1,.26),(2.95,14.0,-1.1,.26)])),("tip","weapon",plate([(2.4,13.6),(3.5,13.6),(3.9,15.2),(2.95,17.8),(2.0,15.2)],-1.35,-.85)),("disc","arm_left",disc(xlathe,[(-4.0,.8),(-3.75,1.7),(-3.4,1.7)],5.0,-.6)),("disc_wing_1","arm_left",slab([(-2.1,5.6),(-5.0,6.8),(-4.6,5.2),(-3.8,4.4),(-2.1,4.4)],"x",[(-3.75,1),(-3.45,1)])),("disc_wing_2","arm_left",slab([(.9,5.6),(3.8,6.8),(3.4,5.2),(2.6,4.4),(.9,4.4)],"x",[(-3.75,1),(-3.45,1)]))]
U["horus"]=(small("horus",ax=2.7,lx=1.05,wy=4.6,wz=-1.1,extra={"wing_right":("body",(.9,7.4,1.5)),"wing_left":("body",(-.9,7.4,1.5))}),A);ALIAS["horus"]="hoplite"
WHT,PLUM2,FALC=(236,232,218),(60,92,150),(126,92,66)
al=[(4.8,BRNZ),(6,GOLD),(99,BRNZ)];wing=[(4.6,LAPI),(6.6,TURQU),(99,GOLD)]
COL["horus"]=dict(arm_right=al,arm_left=al,leg_right=[(1.6,GOLD),(99,BRNZ)],leg_left=[(1.6,GOLD),(99,BRNZ)],kilt=[(2.3,GOLD),(99,WHT)],kilt_flap=[(2.0,GOLD),(3.2,TURQU),(99,LAPI)],belt=GOLD,torso=BRNZ,plate_=GOLD,collar=[(7.3,TURQU),(7.7,GOLD),(99,LAPI)],neck=WHT,head=[(9.8,WHT),(99,FALC)],beak=INKB,wig=[(8.2,GOLD),(99,LAPI)],eye_right=HOT,eye_left=HOT,mark_right=INKB,mark_left=INKB,lappet_right=[(7.4,GOLD),(99,LAPI)],lappet_left=[(7.4,GOLD),(99,LAPI)],red_crown=RED,red_back=RED,white_crown=WHT,cobra=GOLD,cuff_right=GOLD,cuff_left=GOLD,wing_right=wing,wing_left=wing,down_right=GOLD,down_left=GOLD,shaft=WOOD,tip=GOLD,disc=EMBR,disc_wing_1=GOLD,disc_wing_2=GOLD)
# ---------- RA: the sun at noon. A falcon's head under a sun too bright for a crown, robes of gold ----------
crown=[("band","head",lathe([(11.0,1.55,1.55,0,.05),(11.6,1.55,1.55,0,.05)])),("sun","head",disc(zlathe,[(-.35,14.4,2.7,2.7,1.1),(.35,14.4,2.7,2.7,1.1)])),("sun_ring","head",ringed(0,14.4,0,2.9,.3)),("cobra","head",rod([(0,11.4,-1.5,.3),(0,12.4,-2.0,.36),(0,13.0,-1.7,.16)]))]
A=limbs(2.55,slim,.95,lambda c:shin(c,.95,2.6))+[("robe","body",lathe([(.7,2.6,2.0,0),(4.9,1.7,1.25,0)],0,0,True)),("robe_front","body",plate([(-.8,4.9),(.8,4.9),(1.1,.8),(-1.1,.8)],-2.15,-1.3)),("belt","body",lathe([(4.6,1.95,1.45,0),(5.3,1.95,1.45,0)]))]+bust()+[collar(2.5)]+falcon(crown)
A+=both("sleeve","arm_*",lambda s:plate([(s*2.0,7.6),(s*3.2,7.6),(s*3.6,5.6),(s*3.3,3.6),(s*2.0,5.0)],-.2,.5))
A+=[("staff","weapon",rod([(2.75,.4,-1.1,.24),(2.75,11.0,-1.1,.24)])),("ankh","weapon",ringed(2.75,13.3,-1.1,1.05,.3)),("ankh_bar","weapon",rod([(1.4,11.6,-1.1,.32),(4.1,11.6,-1.1,.32)])),("ankh_heart","weapon",lathe([(12.7,.3,.3,0),(13.3,.55,.55,0),(13.9,.3,.3,0)],2.75,-1.1,True))]
U["ra"]=(small("ra",ax=2.55,hip=2.8),A);ALIAS["ra"]="oracle"
SUNG,AMB=(255,206,92),(228,138,54)
al=[(5.3,BRNZ),(6.0,GOLD),(99,BRNZ)]
COL["ra"]=dict(arm_right=al,arm_left=al,leg_right=BRNZ,leg_left=BRNZ,robe=[(1.4,RED),(2.0,GOLD),(99,WHT)],robe_front=[(1.6,RED),(2.6,GOLD),(3.8,AMB),(99,GOLD)],belt=RED,torso=BRNZ,collar=[(7.3,AMB),(7.7,GOLD),(99,RED)],neck=AMB,head=[(9.8,WHT),(99,AMB)],beak=INKB,wig=[(8.2,GOLD),(99,RED)],eye_right=INKB,eye_left=INKB,mark_right=INKB,mark_left=INKB,lappet_right=[(7.4,GOLD),(99,RED)],lappet_left=[(7.4,GOLD),(99,RED)],band=GOLD,sun=SUNG,sun_ring=AMB,cobra=GOLD,sleeve_right=GOLD,sleeve_left=GOLD,staff=GOLD,ankh=GOLD,ankh_bar=GOLD,ankh_heart=SUNG)
# ---------- FREYA: chooser of the slain. Gold braids, the falcon cloak, Brisingamen at her throat ----------
WHEAT,AMBER,NBLUE,DOWNY=(226,184,96),(240,160,60),(68,94,140),(140,110,86)
A=limbs(2.5,slim,.95,lambda c:shin(c,.98,3.2))
A+=[("skirt","body",lathe([(1.4,2.4,1.85,0),(4.9,1.7,1.25,0)],0,0,True)),("skirt_front","body",plate([(-.7,4.9),(.7,4.9),(.9,1.5),(-.9,1.5)],-2.05,-1.4)),("belt","body",lathe([(4.6,1.95,1.45,0),(5.3,1.95,1.45,0)])),("torso","body",lathe([(5.0,1.5,1.1,0),(7.1,1.85,1.35,0),(8.1,1.5,1.1,0)],0,0,True)),("mail","body",lathe([(5.2,1.75,1.35,0),(6.8,2.0,1.5,0)],0,0,True)),("necklace","body",lathe([(7.3,1.85,1.6,0),(7.8,1.75,1.45,0)],0,-.05,True)),("gem","body",plate([(-.45,7.6),(0,7.9),(.45,7.6),(0,6.9)],-1.95,-1.6)),
 ("head","head",head(8.0,2.9,1.35,1.35)),("hair","head",lathe([(8.4,1.65,.95,0,.8),(10.4,1.7,1.7,0,.15),(11.4,1.3,1.35,0,.15)],0,0,True)),("circlet","head",lathe([(10.1,1.75,1.75,0,.05),(10.5,1.75,1.75,0,.05)]))]
A+=both("braid","head",lambda s:rod([(s*1.45,10.0,-.5,.5),(s*1.75,8.2,-1.1,.48),(s*1.45,6.4,-1.6,.42),(s*1.35,5.0,-1.7,.18)]))+both("wingtip","head",lambda s:slab([(s*1.55,10.2),(s*1.8,11.4),(s*2.6,13.2),(s*2.7,11.6),(s*2.3,10.2)],"z",[(-.3,1),(.1,1)]))
def cloak(s):return slab([(s*.1,8.1),(s*2.5,8.2),(s*3.6,6.0),(s*3.9,3.4),(s*3.2,2.6),(s*3.0,1.4),(s*2.2,1.8),(s*1.8,.5),(s*1.0,1.3),(s*.1,.7)],"z",[(1.5,1),(1.95,1)])
A+=both("cloak","wing_*",cloak)+[("mantle","body",lathe([(6.9,2.6,1.85,0),(7.7,2.6,1.85,0),(8.4,1.4,1.2,0)],0,.1,True))]
A+=[("wand","weapon",rod([(2.7,1.6,-1.1,.24),(2.7,10.4,-1.1,.24)])),("cage","weapon",lathe([(9.8,.4,.4,0),(11.2,1.05,1.05,0),(12.6,.4,.4,0),(13.4,.12,.12,0)],2.7,-1.1,True)),("wand_ring","weapon",lathe([(9.2,.55,.55,0),(9.8,.55,.55,0)],2.7,-1.1,True))]
U["freya"]=(small("freya",extra={"wing_right":("body",(.3,8.0,1.5)),"wing_left":("body",(-.3,8.0,1.5))}),A);ALIAS["freya"]="oracle"
ck=[(2.0,(206,184,150)),(4.0,DOWNY),(5.2,(206,184,150)),(6.6,DOWNY),(99,(108,82,64))]
COL["freya"]=dict(arm_right=[(5.0,SKIN),(6.2,GOLD),(99,NBLUE)],arm_left=[(5.0,SKIN),(6.2,GOLD),(99,NBLUE)],leg_right=LEATH,leg_left=LEATH,skirt=[(2.0,GOLD),(99,NBLUE)],skirt_front=[(2.1,GOLD),(99,CREAM)],belt=LEATH,torso=NBLUE,mail=SILV,necklace=GOLD,gem=AMBER,head=SKIN,hair=WHEAT,circlet=GOLD,braid_right=[(5.6,GOLD),(99,WHEAT)],braid_left=[(5.6,GOLD),(99,WHEAT)],wingtip_right=WHT,wingtip_left=WHT,cloak_right=ck,cloak_left=ck,mantle=(206,184,150),wand=IRON,cage=AMBER,wand_ring=GOLD)
# ---------- LOKI: sly one. Hair like a flame, stitched smile, fox fur, two knives and a small snake for company ----------
FLAME,PINE,PINE2,FOX=(214,92,40),(52,92,72),(88,132,92),(196,112,62)
A=limbs(2.45,lambda c:slim(c,.95),.95,lambda c:shin(c,.92,3.2))
A+=[("tunic","body",lathe([(2.2,2.1,1.6,0),(4.9,1.6,1.2,0)],0,0,True)),("tail_right","body",plate([(.2,4.9),(1.9,4.9),(2.4,1.0),(1.2,2.0)],1.2,1.6)),("tail_left","body",plate([(-.2,4.9),(-1.9,4.9),(-2.4,1.0),(-1.2,2.0)],1.2,1.6)),("belt","body",lathe([(4.6,1.85,1.4,0),(5.2,1.85,1.4,0)])),("torso","body",lathe([(5.0,1.45,1.05,0),(7.1,1.8,1.3,0),(8.1,1.45,1.05,0)],0,0,True)),("vest","body",plate([(-1.3,7.8),(-.3,7.8),(.6,5.2),(-1.2,5.2)],-1.65,-1.2)),("fur","body",lathe([(7.0,2.35,1.75,0),(7.9,2.3,1.7,0),(8.6,1.4,1.2,0)],0,.1,True)),
 ("head","head",head(8.0,2.9,1.3,1.35)),("hair","head",lathe([(8.6,1.6,.9,0,.85),(10.4,1.65,1.6,0,.2),(11.2,1.35,1.4,0,.2)],0,0,True)),("chin","head",plate([(-.35,8.4),(.35,8.4),(0,7.5)],-1.6,-1.25)),("smile","head",plate([(-.8,9.15),(0,8.85),(.8,9.15),(.7,8.8),(0,8.6),(-.7,8.8)],-1.55,-1.3))]
for i,(x,z,dx,dy,dz) in enumerate(((0,-.7,.3,2.6,.4),(.9,-.3,1.3,2.2,.5),(-.9,-.3,-.9,2.4,.5),(.4,.8,.7,2.4,1.5),(-.5,.8,-.9,2.0,1.6),(1.3,.6,1.7,1.0,1.0),(-1.3,.6,-1.7,1.0,1.0))):A.append((f"lick_{i+1}","head",rod([(x,10.6,z,.6),(x+dx*.5,10.8+dy*.55,z+dz*.5,.42),(x+dx,10.8+dy,z+dz,.06)])))
for n,g,x in(("knife","weapon",2.6),("knife_2","arm_left",-2.6)):
    A+=[(n,g,slab([(-1.9,4.35),(-1.9,4.95),(-4.0,5.0),(-5.4,4.4),(-4.0,4.1)],"x",[(x-.14,1),(x+.14,1)])),(n+"_grip",g,rod([(x,4.6,.3,.24),(x,4.6,-1.7,.24)])),(n+"_guard",g,slab([(-1.95,4.0),(-1.65,4.0),(-1.65,5.2),(-1.95,5.2)],"x",[(x-.35,1),(x+.35,1)]))]
A+=[("snake","body",rod([(-2.4,7.0,-1.2,.2),(-2.7,8.2,-.4,.26),(-1.9,8.9,.9,.28),(0,9.0,1.6,.28),(1.7,8.8,1.0,.28),(2.3,8.6,-.4,.28),(2.0,8.9,-1.4,.34),(1.9,9.0,-2.0,.2)]))]
U["loki"]=(small("loki",ax=2.45,wz=-.6),A);ALIAS["loki"]="supplicant"
al=[(5.0,SKIN),(6.1,LEATH),(99,PINE)]
COL["loki"]=dict(arm_right=al,arm_left=al,leg_right=[(2.4,INKB),(99,DUSK)],leg_left=[(2.4,INKB),(99,DUSK)],tunic=[(2.7,GOLD),(99,PINE)],tail_right=PINE2,tail_left=PINE2,belt=INKB,torso=PINE,vest=PINE2,fur=[(7.4,CREAM),(99,FOX)],head=SKIN,hair=FLAME,chin=FLAME,smile=INKB,knife=(214,220,226),knife_2=(214,220,226),knife_grip=INKB,knife_2_grip=INKB,knife_guard=GOLD,knife_2_guard=GOLD,snake=(136,190,96),**{f"lick_{i}":[(12.2,FLAME),(99,(250,170,70))] for i in range(1,8)})
# ---------- THOR: red beard, belt of strength, iron gloves, bear fur and Mjolnir ----------
REDB,FUR3,STEEL=(196,86,48),(112,82,62),(150,160,176)
A=limbs(3.2,brawn,1.2,lambda c:lathe([(0,.9,1.4,0,-.25),(1.0,.9,1.25,0,-.2),(2.4,1.0,1.15,0),(2.4,.85,1.0,0),(3.8,1.05,1.2,0)],c,0,True))
A+=[("tunic","body",lathe([(2.6,2.5,1.85,0),(5.2,2.1,1.5,0)],0,0,True)),("belt","body",lathe([(4.8,2.45,1.85,0),(5.8,2.45,1.85,0)])),("buckle","body",disc(zlathe,[(-2.2,5.3,.75,.75,.3),(-1.8,5.3,.75,.75,.3)])),("torso","body",lathe([(5.4,2.0,1.45,0),(7.4,2.6,1.8,0),(8.9,2.5,1.6,0),(9.5,1.3,1.1,0)],0,0,True)),("mail","body",lathe([(5.8,2.25,1.65,0),(7.4,2.75,1.95,0),(8.2,2.7,1.85,0)],0,0,True)),
 ("fur","body",lathe([(7.9,3.3,2.2,0),(8.9,3.2,2.1,0),(9.8,1.6,1.4,0)],0,.15,True)),("cape","body",plate([(-2.5,9.0),(2.5,9.0),(3.2,5.0),(2.7,1.3),(-2.7,1.3),(-3.2,5.0)],1.9,2.4)),
 ("head","head",head(9.4,3.0,1.5,1.5)),("beard","head",plate([(-1.6,10.2),(1.6,10.2),(1.7,8.8),(1.0,7.2),(.4,7.6),(0,6.4),(-.4,7.6),(-1.0,7.2),(-1.7,9.0)],-2.05,-1.1)),("moustache","head",plate([(-1.1,10.3),(1.1,10.3),(1.5,9.4),(0,9.9),(-1.5,9.4)],-2.2,-1.95)),("hair","head",lathe([(8.6,1.8,.95,0,1.0),(11.8,1.9,1.85,0,.15),(12.9,1.3,1.4,0,.15)],0,0,True)),("band","head",lathe([(11.8,1.95,1.95,0,.1),(12.4,1.9,1.9,0,.1)])),
 ("handle","weapon",rod([(3.3,3.4,-1.2,.28),(3.3,8.6,-1.2,.28)])),("mjolnir","weapon",slab([(-3.3,8.0),(.9,8.0),(.9,10.6),(-3.3,10.6)],"x",[(2.2,1),(4.4,1)])),("mjolnir_band_1","weapon",slab([(-2.9,7.85),(-2.3,7.85),(-2.3,10.75),(-2.9,10.75)],"x",[(2.05,1),(4.55,1)])),("mjolnir_band_2","weapon",slab([(-.1,7.85),(.5,7.85),(.5,10.75),(-.1,10.75)],"x",[(2.05,1),(4.55,1)])),("rune","weapon",slab([(-1.4,8.6),(-1.0,8.6),(-1.0,10.0),(-1.4,10.0)],"x",[(2.1,1),(4.5,1)])),("strap","weapon",ringed(3.3,3.0,-1.2,.5,.13))]
A+=both("glove","arm_*",lambda s:lathe([(4.0,1.0,1.1,0),(5.9,1.1,1.25,0)],s*3.2,0,True))
U["thor"]=(person("thor",hip=3.6,wst=5.2,sh=8.9,neck=9.4,ax=3.2,lx=1.2,wy=4.6,wz=-1.2),A);ALIAS["thor"]="supplicant"
COL["thor"]=dict(arm_right=SKIN,arm_left=SKIN,leg_right=[(2.4,FUR3),(99,INKB)],leg_left=[(2.4,FUR3),(99,INKB)],tunic=[(3.1,GOLD),(99,NBLUE)],belt=LEATH,buckle=GOLD,torso=NBLUE,mail=STEEL,fur=FUR3,cape=[(2.0,GOLD),(99,CRIMSON)],head=SKIN,beard=REDB,moustache=REDB,hair=REDB,band=GOLD,handle=LEATH,mjolnir=STEEL,mjolnir_band_1=GOLD,mjolnir_band_2=GOLD,rune=(170,226,255),strap=LEATH,glove_right=IRON,glove_left=IRON)
# ---------- NE ZHA: the lotus-born boy. Two topknots, red sash, universe ring, fire-tipped spear, a burning wheel at each heel ----------
LOTUS,LOTUS2,SASH=(240,150,170),(250,206,206),(208,46,52)
A=limbs(2.4,lambda c:slim(c,.95),.95,lambda c:shin(c,.9,3.2))
A+=[("belt","body",lathe([(4.6,1.75,1.35,0),(5.2,1.75,1.35,0)])),("torso","body",lathe([(4.9,1.45,1.05,0),(7.0,1.75,1.3,0),(8.1,1.4,1.05,0)],0,0,True)),("dudou","body",plate([(-.6,8.0),(.6,8.0),(1.6,6.6),(1.3,5.0),(-1.3,5.0),(-1.6,6.6)],-1.7,-1.2)),("lotus","body",plate([(-.5,6.9),(0,7.4),(.5,6.9),(.7,6.2),(-.7,6.2)],-1.85,-1.6)),
 ("head","head",head(8.0,3.0,1.45,1.45)),("hair","head",lathe([(9.2,1.7,.95,0,.75),(10.6,1.75,1.75,0,.15),(11.5,1.35,1.4,0,.1)],0,0,True)),("fringe","head",plate([(-1.2,11.2),(1.2,11.2),(1.0,10.3),(.3,10.6),(0,10.2),(-.3,10.6),(-1.0,10.3)],-1.7,-1.35)),("dot","head",plate([(-.2,10.15),(.2,10.15),(0,9.8)],-1.62,-1.4)),
 ("ring","body",ringed(0,6.6,0,2.9,.3)) if 0 else("ring","body",rod([(1.9*math.cos(a)*1.0+0,6.4+2.6*math.sin(a),2.0*math.cos(a)*.9,.28) for a in[math.tau*i/14 for i in range(15)]])),
 ("sash","ribbon",rod([(-2.2,5.0,1.0,.24),(-3.2,7.6,2.2,.28),(-2.2,10.6,3.0,.3),(0,12.6,3.2,.3),(2.2,10.6,3.0,.3),(3.2,7.6,2.2,.28),(2.2,5.0,1.0,.24)])),("sash_right","ribbon",slab([(1.8,5.2),(2.6,5.2),(4.2,3.0),(4.6,.8),(3.4,2.2)],"z",[(.9,1),(1.2,1)])),("sash_left","ribbon",slab([(-1.8,5.2),(-2.6,5.2),(-4.2,3.0),(-4.6,.8),(-3.4,2.2)],"z",[(.9,1),(1.2,1)])),
 ("shaft","weapon",rod([(2.6,-.6,-1.1,.2),(2.6,12.4,-1.1,.2)])),("tip","weapon",plate([(2.1,12.0),(3.1,12.0),(3.4,13.2),(2.6,15.4),(1.8,13.2)],-1.3,-.9)),("tassel","weapon",lathe([(11.0,.75,.75,0),(12.1,.35,.35,0)],2.6,-1.1,True)),("flame_1","weapon",plate([(1.7,12.6),(1.0,13.6),(1.3,15.2),(.9,16.4),(2.0,15.0),(1.9,13.4)],-1.25,-.95)),("flame_2","weapon",plate([(3.5,12.6),(4.2,13.6),(3.9,15.2),(4.3,16.4),(3.2,15.0),(3.3,13.4)],-1.25,-.95))]
for i in range(8):
    a=math.tau*i/8;x,z=math.sin(a),math.cos(a);A.append((f"petal_{i+1}","body",lathe([(2.0,.35,.35,0),(2.9,.8,.65,0),(4.6,.5,.4,0)],x*1.8,z*1.35,True)))
A+=both("bun","head",lambda s:lathe([(11.0,.6,.6,0),(11.9,.95,.95,0),(12.7,.5,.5,0)],s*1.25,.2,True))+both("bun_tie","head",lambda s:lathe([(10.9,.75,.75,0),(11.3,.75,.75,0)],s*1.25,.2,True))
A+=both("wheel","leg_*",lambda s:ringed(s*2.0,.9,0,1.25,.28,"x"))+both("spoke","leg_*",lambda s:disc(xlathe,[(s*2.0-.12,.55),(s*2.0+.12,.55)],.9,0))
for s,k in((1,"right"),(-1,"left")):
    for i,(z,y) in enumerate(((1.3,1.8),(2.0,.9),(1.4,.0))):A.append((f"burn_{k}_{i+1}","leg_"+k,slab([(z,y-.3),(z,y+.4),(z+1.7,y+.5)],"x",[(s*2.0-.15,1),(s*2.0+.15,1)])))
U["ne_zha"]=(small("ne_zha",ax=2.4,extra={"ribbon":("body",(0,6,1.2))}),A);ALIAS["ne_zha"]="oracle"
al=[(5.2,SKIN),(6.0,GOLD),(99,SKIN)]
COL["ne_zha"]=dict(arm_right=al,arm_left=al,leg_right=[(1.2,SASH),(99,SKIN)],leg_left=[(1.2,SASH),(99,SKIN)],belt=GOLD,torso=SKIN,dudou=[(5.4,GOLD),(99,SASH)],lotus=LOTUS2,head=SKIN,hair=INKH,fringe=INKH,dot=SASH,ring=GOLD,sash=SASH,sash_right=SASH,sash_left=SASH,shaft=(150,46,44),tip=(230,234,238),tassel=SASH,flame_1=HOT,flame_2=HOT,bun_right=INKH,bun_left=INKH,bun_tie_right=SASH,bun_tie_left=SASH,wheel_right=GOLD,wheel_left=GOLD,spoke_right=SASH,spoke_left=SASH,**{f"petal_{i}":(LOTUS,LOTUS2)[i%2] for i in range(1,9)},**{f"burn_{k}_{i}":HOT for k in("right","left") for i in(1,2,3)})
# ---------- XOCHIPILLI: prince of flowers, song and dance. Crest of plumes, petals at the hip, the heart staff ----------
CLAY,MARI,CORAL2,MAG,TEAL2,LEAF2,PLUME=(178,104,74),(244,172,56),(236,102,84),(210,70,130),(56,168,160),(98,158,82),(70,176,120)
A=limbs(2.5,slim,.95,lambda c:shin(c,.95,3.2))
A+=[("skirt","body",lathe([(2.6,2.3,1.75,0),(5.0,1.65,1.2,0)],0,0,True)),("sash","body",plate([(-.6,5.0),(.6,5.0),(.9,1.2),(0,.6),(-.9,1.2)],-2.05,-1.6)),("belt","body",lathe([(4.6,1.95,1.45,0),(5.2,1.95,1.45,0)])),("torso","body",lathe([(5.0,1.5,1.1,0),(7.1,1.9,1.35,0),(8.1,1.5,1.1,0)],0,0,True)),
 ("collar","body",lathe([(7.1,2.3,1.7,0),(7.6,2.4,1.8,0),(8.3,1.3,1.1,0)],0,0,True)),("head","head",head(8.0,2.9,1.38,1.38)),("hair","head",lathe([(8.0,1.65,.8,0,.85),(10.2,1.7,1.5,0,.3),(11.2,1.4,1.4,0,.1)],0,0,True)),("ear_right","head",disc(xlathe,[(1.45,.65),(1.8,.65)],9.2,-.1)),("ear_left","head",disc(xlathe,[(-1.8,.65),(-1.45,.65)],9.2,-.1)),
 ("mouth","head",plate([(-.75,8.9),(0,8.6),(.75,8.9),(.65,8.4),(0,8.5),(-.65,8.4)],-1.6,-1.35)),("band","head",lathe([(10.3,1.75,1.75,0),(11.3,1.75,1.75,0)])),("jewel","head",disc(zlathe,[(-2.1,10.9,.6,.6,.25),(-1.7,10.9,.6,.6,.25)])),
 ("staff","weapon",rod([(2.7,.6,-1.1,.22),(2.7,10.6,-1.1,.22)])),("heart","weapon",plate([(2.7,9.6),(4.2,11.4),(4.2,12.7),(3.4,13.2),(2.7,12.6),(2.0,13.2),(1.2,12.7),(1.2,11.4)],-1.6,-.6)),("heart_plume","weapon",slab([(2.3,12.8),(3.1,12.8),(3.7,15.0),(2.7,16.6),(1.7,15.0)],"z",[(-1.3,1),(-.9,1)])),("ribbon","weapon",slab([(2.9,9.2),(4.0,8.6),(4.4,6.4),(3.7,7.0),(3.5,8.0),(2.9,8.4)],"z",[(-1.25,1),(-.95,1)]))]
for i,a in enumerate((-64,-38,-13,13,38,64)):
    r=math.radians(a);f=lambda s,h:(math.sin(r)*h+math.cos(r)*s,11.0+math.cos(r)*h-math.sin(r)*s)
    q=4.6 if abs(a)<20 else 4.1 if abs(a)<50 else 3.4
    A.append((f"plume_{i+1}","head",slab([f(-.35,0),f(.35,0),f(.75,q*.7),f(0,q),f(-.75,q*.7)],"z",[(.1+.12*(i%2),1),(.5+.12*(i%2),1)])))
for i,(x,z) in enumerate(((1.45,-1.2),(-1.45,-1.2),(1.9,.3),(-1.9,.3))):A.append((f"flower_{i+1}","head",lathe([(10.9,.5,.5,0),(11.6,.65,.65,0),(11.9,.25,.25,0)],x,z,True)))
for i in range(8):
    a=math.tau*i/8;x,z=math.sin(a),math.cos(a);A.append((f"petal_{i+1}","body",lathe([(1.7,.35,.35,0),(2.4,.75,.6,0),(3.9,.5,.4,0)],x*2.05,z*1.55,True)))
for s,w in((1,"right"),(-1,"left")):A.append((f"cuff_{w}",f"arm_{w}",lathe([(4.8,.85,.95,0),(5.5,.95,1.05,0)],s*2.5,0,True)));A.append((f"anklet_{w}",f"leg_{w}",lathe([(.9,.85,1.0,0),(1.6,.95,1.1,0)],s*.95,0,True)))
U["xochipilli"]=(person("xochipilli",hip=3.2,wst=4.8,sh=7.6,neck=8.0,ax=2.5,lx=.95,wy=4.6,wz=-1.1),A);ALIAS["xochipilli"]="oracle"
al=[(6.4,CLAY),(7.0,TEAL2),(99,CLAY)]
COL["xochipilli"]=dict(arm_right=al,arm_left=al,leg_right=CLAY,leg_left=CLAY,skirt=TEAL2,sash=[(1.8,MARI),(3.4,MAG),(99,MARI)],belt=GOLD,torso=CLAY,collar=[(7.4,MARI),(7.8,CORAL2),(99,TEAL2)],head=[(9.3,CLAY),(9.7,CORAL2),(99,CLAY)],hair=(48,36,42),ear_right=TEAL2,ear_left=TEAL2,mouth=MARI,band=GOLD,jewel=TEAL2,staff=WOOD,heart=CORAL2,heart_plume=[(14.2,MARI),(99,PLUME)],ribbon=MAG,cuff_right=MARI,cuff_left=MARI,anklet_right=CORAL2,anklet_left=CORAL2,
 **{f"plume_{i}":[(13.2,(MAG,MARI)[i%2]),(99,(PLUME,TEAL2)[i%2])] for i in range(1,7)},**{f"flower_{i}":(MAG,MARI)[i%2] for i in range(1,5)},**{f"petal_{i}":(CORAL2,MAG)[i%2] for i in range(1,9)})
# ---------- what each of them does when nothing is happening ----------
MH=H.MORE_HABITS
def arms(T,r,l,**k):return T,dict(arm_right=r,arm_left=l,**k)
Z=lambda T,*k:[(0,0),*k,(T,0)]
MH["chang_e"]=arms(3.0,{"rx":Z(3,(.6,30),(2.2,34)),"rz":Z(3,(.8,34),(2.2,38))},{"rx":Z(3,(.8,120),(1.2,132),(1.6,120),(2.0,132)),"rz":Z(3,(.8,16),(2,20))},body={"rz":Z(3,(.8,-5),(2,-6)),"rx":Z(3,(.8,-6),(2,-6))},head={"rz":Z(3,(.8,12),(2,14)),"ry":Z(3,(.8,18),(2,22))})   # strokes the rabbit
MH["hou_yi"]=arms(2.8,{"rx":Z(2.8,(.6,152),(1.9,156)),"rz":Z(2.8,(.6,-20),(1.9,-20))},{"rx":Z(2.8,(.7,14),(2,14))},head={"rx":Z(2.8,(.7,16),(1.9,18)),"ry":Z(2.8,(.8,-14),(1.8,16))},body={"rx":Z(2.8,(.7,7),(1.9,7))})   # shades his eyes to count the suns
MH["patroclus"]=arms(2.4,{"rx":Z(2.4,(.5,30),(.9,56),(1.1,30),(1.4,58),(1.7,28))},{"rx":Z(2.4,(.5,26),(1.8,30))},head={"ry":Z(2.4,(.6,-20),(1.2,20),(1.9,0)),"rx":Z(2.4,(.6,-4),(1.8,4))},body={"ry":Z(2.4,(.7,-8),(1.5,8))})
MH["hephaestus"]=arms(2.8,{"rx":Z(2.8,(.4,110),(.65,40),(1.0,112),(1.25,40),(1.6,112),(1.85,40))},{"rx":Z(2.8,(.4,58),(2.0,58))},body={"rx":Z(2.8,(.4,5),(.65,-12),(1.0,5),(1.25,-12),(1.6,5),(1.85,-12))},head={"rx":Z(2.8,(.4,-16),(2.0,-18))},root={"py":Z(2.8,(.65,-.3),(1.0,0),(1.25,-.3),(1.6,0),(1.85,-.3))})   # hammers an anvil only he can see
MH["arachne"]=arms(2.6,{"rx":Z(2.6,(.4,60),(2.0,62)),"rz":Z(2.6,(.4,-20),(.7,-8),(1.0,-22),(1.3,-8),(1.6,-22),(2.0,-14))},{"rx":Z(2.6,(.4,78),(.7,66),(1.0,82),(1.3,66),(1.6,82),(2.0,70)),"rz":Z(2.6,(.4,24),(2.0,24))},head={"rx":Z(2.6,(.5,-16),(2,-18))},body={"rx":Z(2.6,(.5,-5),(2,-6))})   # spins
MH["charon"]=arms(3.0,{"rx":Z(3,(.8,34),(1.5,8),(2.2,34))},{"rx":Z(3,(.8,82),(2.1,84)),"rz":Z(3,(.8,-6),(1.4,4),(2.1,-6))},body={"rx":Z(3,(.8,-7),(1.5,3),(2.2,-6)),"ry":Z(3,(.8,-9),(2.2,9))},head={"rx":Z(3,(.8,-8),(2.1,-8)),"rz":Z(3,(1.0,-9),(2.0,9))})   # holds out a hand for the fare
MH["khepri"]=arms(2.8,{"rx":Z(2.8,(.8,86),(2.0,90))},{"rx":Z(2.8,(.8,96),(2.0,98)),"rz":Z(2.8,(.8,-20),(2.0,-24))},body={"rx":Z(2.8,(.8,9),(2.0,10))},head={"rx":Z(2.8,(.8,18),(2.0,20))})   # lifts the sun
MH["set"]=arms(2.4,{"rx":Z(2.4,(.5,26),(.75,2),(1.6,6))},{"rx":Z(2.4,(.9,60),(1.7,64)),"rz":Z(2.4,(.9,-30),(1.7,-34))},head={"rz":Z(2.4,(.5,14),(1.0,-14),(1.7,10)),"rx":Z(2.4,(.6,-10),(1.6,-12))},body={"rx":Z(2.4,(.6,-8),(1.6,-8))})
MH["horus"]=arms(2.8,{"rx":Z(2.8,(.6,24),(1.9,24))},{"rx":Z(2.8,(.8,40),(1.8,42))},head={"ry":Z(2.8,(.35,34),(.8,34),(1.0,-30),(1.5,-30),(1.7,10),(2.2,10)),"rz":Z(2.8,(.8,8),(1.5,-10))},body={"rx":Z(2.8,(.6,5),(2,5))})
MH["ra"]=arms(3.0,{"rx":Z(3,(.9,20),(2.1,20)),"rz":Z(3,(.9,26),(2.1,28))},{"rx":Z(3,(.9,24),(2.1,26)),"rz":Z(3,(.9,-58),(2.1,-62))},head={"rx":Z(3,(.9,14),(2.1,16))},body={"rx":Z(3,(.9,7),(2.1,8))})
MH["freya"]=arms(2.6,{"rx":Z(2.6,(.6,22),(1.8,20))},{"rx":Z(2.6,(.6,118),(1.0,108),(1.4,120),(1.8,110)),"rz":Z(2.6,(.6,22),(1.8,24))},head={"rz":Z(2.6,(.6,-12),(1.8,-14)),"ry":Z(2.6,(.6,14),(1.8,-10))},body={"rz":Z(2.6,(.6,4),(1.8,-4))})
MH["loki"]=arms(2.4,{"rx":Z(2.4,(.3,40),(.5,88),(1.1,86),(1.3,40)),"ry":Z(2.4,(.5,0),(.8,360),(1.1,360),(1.11,0))},{"rx":Z(2.4,(.6,-20),(1.6,-22)),"rz":Z(2.4,(.6,-26),(1.6,-26))},head={"rz":Z(2.4,(.6,16),(1.5,-14)),"ry":Z(2.4,(.6,-12),(1.6,20))},body={"rx":Z(2.4,(.6,-5),(1.6,-8))})
MH["thor"]=arms(2.6,{"rx":Z(2.6,(.4,20),(.7,150),(1.6,154))},{"rx":Z(2.6,(.7,30),(1.6,34)),"rz":Z(2.6,(.7,-30),(1.6,-32))},body={"rx":Z(2.6,(.4,-6),(.75,9),(1.6,10))},head={"rx":Z(2.6,(.75,16),(1.6,18))})
MH["ne_zha"]=arms(2.2,{"rx":Z(2.2,(.4,40),(.8,90),(1.4,90)),"ry":Z(2.2,(.5,20),(.8,-26),(1.1,26),(1.4,-20))},{"rx":Z(2.2,(.5,-24),(1.5,-24)),"rz":Z(2.2,(.5,-40),(1.5,-44))},head={"rz":Z(2.2,(.5,-10),(1.0,10),(1.5,-10))},body={"rz":Z(2.2,(.5,5),(1.0,-5),(1.5,5))},root={"py":Z(2.2,(.3,.5),(.5,0),(.8,.5),(1.0,0),(1.3,.5),(1.5,0))})
MH["xochipilli"]=arms(2.6,{"rx":Z(2.6,(.4,34),(.7,18),(1.0,36),(1.3,18),(1.6,36),(1.9,18))},{"rx":Z(2.6,(.5,96),(1.1,84),(1.7,98)),"rz":Z(2.6,(.5,-34),(1.1,-10),(1.7,-34))},body={"rz":Z(2.6,(.5,7),(1.1,-7),(1.7,7)),"ry":Z(2.6,(.6,9),(1.4,-9))},head={"rz":Z(2.6,(.5,-13),(1.1,13),(1.7,-13)),"rx":Z(2.6,(.6,8),(1.8,8))},root={"py":Z(2.6,(.4,.4),(.6,0),(1.0,.4),(1.2,0),(1.6,.4),(1.8,0))})
