# Hubris' own fighters: Raijin, Thoth and Xochipilli. Shapes, paint and clips; the rest comes from units_heroes.py.
# Run: python3 units_brawl.py [name ...]  -> ../../art/models/<name>.glb (Blockbench files land in bbmodel/)
import sys,os,math
import units_heroes as H
from units_heroes import *
wave=anim2.wave
NEW={}
# ---------- RAIJIN: thunder's drummer. Red oni, wild white hair, a wheel of drums at his back ----------
def brawn(c):return lathe([(4.3,.8,.9,0),(5.0,.8,.9,0),(5.0,.95,1.1,0),(6.0,.95,1.1,0),(6.0,.78,.95,0),(8.6,1.15,1.3,0),(9.4,.8,.9,0)],c,0,True)
A=limbs(3.35,brawn,1.25,lambda c:lathe([(0,.85,1.3,0,-.25),(.8,.85,1.2,0,-.2),(.8,.7,.85,0),(1.5,.7,.85,0),(1.5,.85,1.0,0),(3.8,1.05,1.2,0)],c,0,True))
A+=[("pelt","body",lathe([(2.9,2.5,1.8,0),(5.2,2.1,1.5,0)],0,0,True)),("pelt_flap","body",plate([(-1.1,5.2),(1.1,5.2),(1.3,2.6),(.5,1.5),(-.2,2.2),(-.9,1.4),(-1.3,2.6)],-2.1,-1.65)),("belt","body",lathe([(4.9,2.35,1.7,0),(5.6,2.35,1.7,0)])),
 ("torso","body",lathe([(5.4,1.9,1.4,0),(7.4,2.55,1.8,0),(9.0,2.5,1.6,0),(9.6,1.3,1.1,0)],0,0,True)),("chest","body",plate([(-1.9,8.8),(1.9,8.8),(1.7,7.5),(.2,7.2),(-.2,7.2),(-1.7,7.5)],-1.95,-1.5)),
 ("scarf_right","body",slab([(2.6,9.3),(3.6,11.2),(5.6,12.0),(6.6,10.6),(5.4,11.0),(4.2,10.2),(3.4,8.8)],"z",[(.7,1),(1.1,1)])),("scarf_left","body",slab([(-2.6,9.3),(-3.6,11.2),(-5.6,12.0),(-6.6,10.6),(-5.4,11.0),(-4.2,10.2),(-3.4,8.8)],"z",[(.7,1),(1.1,1)])),
 ("head","head",head(9.5,3.1,1.5,1.5)),("jaw","head",lathe([(9.4,1.2,.5,0),(10.2,1.3,.5,0)],0,-1.3,True)),("tusk_right","head",lathe([(10.1,.18,.18,0),(10.9,.05,.05,0)],.7,-1.75,True)),("tusk_left","head",lathe([(10.1,.18,.18,0),(10.9,.05,.05,0)],-.7,-1.75,True)),
 ("brow","head",plate([(-1.4,11.9),(-.1,11.4),(.1,11.4),(1.4,11.9),(1.4,12.3),(0,11.9),(-1.4,12.3)],-1.85,-1.45)),("hair","head",lathe([(10.0,1.8,1.0,0,.8),(12.0,1.95,1.9,0,.15),(13.0,1.5,1.5,0,.2)],0,0,True)),
 ("horn_right","head",lathe([(12.6,.42,.42,0),(13.8,.3,.3,0),(14.8,.06,.06,0)],.9,-.9,True)),("horn_left","head",lathe([(12.6,.42,.42,0),(13.8,.3,.3,0),(14.8,.06,.06,0)],-.9,-.9,True))]
for i,(x,y,z,dx,dy,dz) in enumerate(((1.6,12.2,.4,2.0,1.6,.6),(-1.6,12.2,.4,-2.0,1.6,.6),(.6,12.8,.6,.8,2.3,1.2),(-.6,12.8,.6,-.8,2.3,1.2),(1.7,11.0,.9,2.0,.3,.9),(-1.7,11.0,.9,-2.0,.3,.9),(0,12.2,1.6,0,1.0,2.2))):
    A.append((f"spike_{i+1}","head",rod([(x-dx*.2,y-dy*.2,z-dz*.2,.6),(x+dx*.5,y+dy*.45,z+dz*.5,.45),(x+dx,y+dy,z+dz,.06)])))
R,CY=5.6,9.4;pts=[(R*math.cos(a),CY+R*math.sin(a),2.6) for a in [math.radians(-50+280*i/10) for i in range(11)]]
A.append(("hoop","drums",rod([(x,y,z,.24) for x,y,z in pts])))
for i in range(6):
    a=math.radians(-42+264*i/5);x,y=R*math.cos(a),CY+R*math.sin(a)
    A+=[(f"drum_{i+1}","drums",disc(zlathe,[(1.8,y,1.15,1.15,.45),(3.4,y,1.15,1.15,.45)],x)),(f"skin_{i+1}","drums",disc(zlathe,[(1.62,y,.9,.9,.35),(1.85,y,.9,.9,.35)],x))]
A+=[("stick","weapon",rod([(3.35,4.6,.6,.25),(3.35,4.6,-3.6,.28)])),("stick_knob","weapon",zlathe([(-4.4,4.6,.5,.5,0),(-3.4,4.6,.5,.5,0)],3.35)),("stick_2","arm_left",rod([(-3.35,4.6,.6,.25),(-3.35,4.6,-3.6,.28)])),("stick_2_knob","arm_left",zlathe([(-4.4,4.6,.5,.5,0),(-3.4,4.6,.5,.5,0)],-3.35))]
NEW["raijin"]=(person("raijin",hip=3.6,wst=5.2,sh=9.0,neck=9.5,ax=3.35,lx=1.25,wy=4.6,wz=0,extra={"drums":("body",(0,9.4,2.6))}),A);ALIAS["raijin"]="supplicant"
ONI,ONI2,WHITE,TIGER,STRIPE,SKY,LACQ=(186,70,58),(206,92,72),(232,230,220),(226,170,78),(64,46,42),(120,200,236),(120,38,44)
al=[(5.0,ONI),(6.0,GOLD),(99,ONI)];lg=[(.8,ONI),(1.5,GOLD),(99,ONI)]
COL["raijin"]=dict(arm_right=al,arm_left=al,leg_right=lg,leg_left=lg,pelt=[(3.3,TIGER),(3.7,STRIPE),(4.4,TIGER),(4.8,STRIPE),(99,TIGER)],pelt_flap=[(2.1,TIGER),(2.6,STRIPE),(3.4,TIGER),(3.9,STRIPE),(99,TIGER)],belt=SKY,torso=ONI,chest=ONI2,scarf_right=SKY,scarf_left=SKY,head=ONI,jaw=ONI2,tusk_right=WHITE,tusk_left=WHITE,brow=WHITE,hair=WHITE,horn_right=GOLD,horn_left=GOLD,hoop=GOLD,stick=WOOD,stick_2=WOOD,stick_knob=GOLD,stick_2_knob=GOLD,
 **{f"spike_{i}":WHITE for i in range(1,8)},**{f"drum_{i}":LACQ for i in range(1,7)},**{f"skin_{i}":CREAM for i in range(1,7)})
# ---------- THOTH: ibis-headed scribe of the moon, reed pen as tall as he is, palette in the other hand ----------
BLACK,SAND,LINEN,LAPIS,TURQ,MOON,BRN=(52,50,62),(206,176,120),(228,222,204),(52,84,156),(76,176,172),(244,236,196),(150,102,72)
A=limbs(2.55,slim,.95,lambda c:shin(c,.95,3.2))
A+=[("kilt","body",lathe([(1.9,2.25,1.7,0),(4.9,1.7,1.25,0)],0,0,True)),("kilt_flap","body",plate([(-.9,4.9),(.9,4.9),(.7,1.4),(-.7,1.4)],-2.0,-1.45)),("belt","body",lathe([(4.6,1.95,1.45,0),(5.2,1.95,1.45,0)])),("torso","body",lathe([(5.0,1.5,1.1,0),(7.2,1.95,1.35,0),(8.1,1.6,1.1,0)],0,0,True)),
 ("collar","body",lathe([(7.0,2.35,1.75,0),(7.5,2.35,1.75,0),(8.3,1.3,1.1,0)],0,0,True)),("cloak","body",plate([(-2.2,8.1),(2.2,8.1),(2.8,4.6),(2.3,1.3),(-2.3,1.3),(-2.8,4.6)],1.3,1.75)),
 ("neck","head",lathe([(8.0,.75,.75,0),(9.0,.65,.7,0,-.1),(9.6,.8,.85,0,-.2)],0,0,True)),("head","head",lathe([(9.2,.95,1.15,0,-.25),(10.6,1.2,1.45,0,-.25),(11.5,.9,1.05,0,-.1)],0,0,True)),
 ("wig","head",lathe([(7.4,1.55,.8,0,.75),(10.4,1.5,1.0,0,.6),(11.8,1.35,1.3,0,.2)],0,0,True)),("lappet_right","head",plate([(1.0,10.4),(1.7,10.4),(1.7,7.2),(.9,7.2)],-1.0,-.4)),("lappet_left","head",plate([(-1.0,10.4),(-1.7,10.4),(-1.7,7.2),(-.9,7.2)],-1.0,-.4)),
 ("beak","head",rod([(0,10.4,-1.2,.45),(0,10.3,-2.6,.36),(0,9.7,-3.9,.27),(0,8.6,-4.8,.17),(0,7.9,-5.0,.06)])),("eye_right","head",plate([(1.05,10.4),(1.3,10.4),(1.3,10.9),(1.05,10.9)],-1.2,-.6)),("eye_left","head",plate([(-1.05,10.4),(-1.3,10.4),(-1.3,10.9),(-1.05,10.9)],-1.2,-.6)),
 ("band","head",lathe([(11.0,1.5,1.5,0,.1),(11.5,1.5,1.5,0,.1)])),("moon","head",disc(zlathe,[(-.1,13.9,1.25,1.25,.5),(.3,13.9,1.25,1.25,.5)])),("crescent","head",plate([(-.5,11.5),(.5,11.5),(1.7,12.4),(2.3,13.8),(2.1,15.0),(1.5,13.6),(.6,12.7),(-.6,12.7),(-1.5,13.6),(-2.1,15.0),(-2.3,13.8),(-1.7,12.4)],-.35,.4)),
 ("pen","weapon",rod([(2.75,.6,-1.1,.24),(2.75,12.6,-1.1,.24)])),("pen_nib","weapon",lathe([(-.7,.05,.05,0),(.7,.36,.36,0),(1.3,.36,.36,0)],2.75,-1.1,True)),("feather","weapon",slab([(2.5,9.0),(3.0,9.0),(4.0,11.6),(4.0,14.6),(3.0,16.2),(2.2,14.4),(2.0,11.6)],"z",[(-1.3,1),(-.9,1)])),("feather_rib","weapon",slab([(2.7,9.0),(2.95,9.0),(3.15,15.0),(2.95,15.0)],"z",[(-1.42,1),(-.78,1)])),
 ("palette","arm_left",slab([(-3.3,3.4),(-2.1,3.4),(-2.1,6.9),(-3.3,6.9)],"z",[(-1.2,1),(-.75,1)])),("ink_1","arm_left",plate([(-3.0,5.9),(-2.4,5.9),(-2.4,6.4),(-3.0,6.4)],-1.35,-1.1)),("ink_2","arm_left",plate([(-3.0,5.0),(-2.4,5.0),(-2.4,5.5),(-3.0,5.5)],-1.35,-1.1))]
NEW["thoth"]=(person("thoth",hip=3.2,wst=4.8,sh=7.6,neck=8.0,ax=2.55,lx=.95,wy=4.6,wz=-1.1),A);ALIAS["thoth"]="oracle"
al=[(5.3,BRN),(6.0,LAPIS),(99,BRN)]
COL["thoth"]=dict(arm_right=al,arm_left=al,leg_right=[(.8,GOLD),(99,BRN)],leg_left=[(.8,GOLD),(99,BRN)],kilt=[(2.4,GOLD),(99,LINEN)],kilt_flap=[(2.0,GOLD),(3.0,LAPIS),(4.0,GOLD),(99,LAPIS)],belt=GOLD,torso=BRN,collar=[(7.3,TURQ),(7.7,GOLD),(99,LAPIS)],cloak=[(2.0,GOLD),(99,LAPIS)],neck=LINEN,head=LINEN,wig=[(8.0,GOLD),(9.0,BLACK),(9.4,GOLD),(99,BLACK)],lappet_right=[(7.8,GOLD),(99,BLACK)],lappet_left=[(7.8,GOLD),(99,BLACK)],beak=BLACK,eye_right=BLACK,eye_left=BLACK,band=GOLD,moon=MOON,crescent=GOLD,pen=WOOD,pen_nib=BLACK,feather=[(11.4,LINEN),(14.2,TURQ),(99,LAPIS)],feather_rib=GOLD,palette=SAND,ink_1=(176,54,48),ink_2=BLACK)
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
    a=TAU=math.tau*i/8;x,z=math.sin(a),math.cos(a);A.append((f"petal_{i+1}","body",lathe([(1.7,.35,.35,0),(2.4,.75,.6,0),(3.9,.5,.4,0)],x*2.05,z*1.55,True)))
for s,w in((1,"right"),(-1,"left")):A.append((f"cuff_{w}",f"arm_{w}",lathe([(4.8,.85,.95,0),(5.5,.95,1.05,0)],s*2.5,0,True)));A.append((f"anklet_{w}",f"leg_{w}",lathe([(.9,.85,1.0,0),(1.6,.95,1.1,0)],s*.95,0,True)))
NEW["xochipilli"]=(person("xochipilli",hip=3.2,wst=4.8,sh=7.6,neck=8.0,ax=2.5,lx=.95,wy=4.6,wz=-1.1),A);ALIAS["xochipilli"]="oracle"
al=[(6.4,CLAY),(7.0,TEAL2),(99,CLAY)]
COL["xochipilli"]=dict(arm_right=al,arm_left=al,leg_right=CLAY,leg_left=CLAY,skirt=TEAL2,sash=[(1.8,MARI),(3.4,MAG),(99,MARI)],belt=GOLD,torso=CLAY,collar=[(7.4,MARI),(7.8,CORAL2),(99,TEAL2)],head=[(9.3,CLAY),(9.7,CORAL2),(99,CLAY)],hair=(48,36,42),ear_right=TEAL2,ear_left=TEAL2,mouth=MARI,band=GOLD,jewel=TEAL2,staff=WOOD,heart=CORAL2,heart_plume=[(14.2,MARI),(99,PLUME)],ribbon=MAG,cuff_right=MARI,cuff_left=MARI,anklet_right=CORAL2,anklet_left=CORAL2,
 **{f"plume_{i}":[(13.2,(MAG,MARI)[i%2]),(99,(PLUME,TEAL2)[i%2])] for i in range(1,7)},**{f"flower_{i}":(MAG,MARI)[i%2] for i in range(1,5)},**{f"petal_{i}":(CORAL2,MAG)[i%2] for i in range(1,9)})
# ---------- TU'ER SHEN: the Rabbit God, who looks after love between men. Red robe, long ears, the moon rabbit's pestle and a spool of red thread ----------
FURW,EARP,ROBE,ROBE2,THREAD=(240,234,226),(236,170,176),(178,44,52),(226,92,84),(224,52,64)
A=limbs(2.5,lambda c:lathe([(4.5,.5,.62,0),(5.1,.5,.62,0),(5.1,1.15,1.05,0),(6.2,.95,.95,0),(8.0,.66,.8,0)],c,0,True),.95,lambda c:lathe([(0,.8,1.35,0,-.35),(.8,.75,1.2,0,-.25),(.8,.6,.72,0),(3.2,.75,.9,0)],c,0,True))
A+=[("robe","body",lathe([(1.0,2.5,1.9,0),(4.9,1.7,1.25,0)],0,0,True)),("robe_front","body",plate([(-.7,5.0),(.7,5.0),(1.0,1.1),(-1.0,1.1)],-2.05,-1.25)),("belt","body",lathe([(4.6,1.95,1.45,0),(5.3,1.95,1.45,0)])),("knot","body",plate([(-.6,5.3),(.6,5.3),(.8,4.8),(.3,4.4),(.5,2.6),(.1,3.6),(-.1,3.6),(-.5,2.6),(-.3,4.4),(-.8,4.8)],-2.35,-1.9)),
 ("torso","body",lathe([(5.0,1.6,1.15,0),(7.1,1.95,1.4,0),(8.1,1.5,1.1,0)],0,0,True)),("lapel","body",plate([(-1.2,8.1),(-.3,8.1),(.9,5.4),(.2,5.3)],-1.6,-1.25)),("lapel_2","body",plate([(1.2,8.1),(.3,8.1),(-.5,6.4),(.1,6.0)],-1.55,-1.2)),("ruff","body",lathe([(7.5,1.7,1.3,0),(8.3,1.5,1.25,0)],0,0,True)),("tail","body",lathe([(2.8,.7,.6,0),(4.0,.8,.7,0),(4.5,.5,.4,0)],0,1.95,True)),
 ("head","head",lathe([(8.0,1.2,1.1,0,-.1),(8.8,1.55,1.5,0,-.1),(10.4,1.5,1.5,0),(11.1,1.1,1.1,0,.1)],0,0,True)),("muzzle","head",zlathe([(-2.15,9.0,.6,.45,0),(-1.4,9.1,.85,.6,0)])),("nose","head",plate([(-.25,9.5),(.25,9.5),(0,9.15)],-2.3,-2.1)),("cheek_right","head",plate([(.95,9.3),(1.4,9.3),(1.4,9.0),(.95,9.0)],-1.72,-1.5)),("cheek_left","head",plate([(-.95,9.3),(-1.4,9.3),(-1.4,9.0),(-.95,9.0)],-1.72,-1.5)),
 ("ear_right","ear_r",slab([(.35,10.8),(1.15,10.8),(1.75,13.6),(1.6,16.0),(1.1,16.6),(.65,15.6),(.4,13.4)],"z",[(-.35,1),(.15,1)])),("ear_in_right","ear_r",slab([(.6,11.4),(1.0,11.4),(1.4,13.6),(1.3,15.4),(.95,15.2),(.7,13.4)],"z",[(-.45,1),(-.3,1)])),("ear_left","ear_l",slab([(-.35,10.8),(-1.15,10.8),(-1.75,13.6),(-1.6,16.0),(-1.1,16.6),(-.65,15.6),(-.4,13.4)],"z",[(-.35,1),(.15,1)])),("ear_in_left","ear_l",slab([(-.6,11.4),(-1.0,11.4),(-1.4,13.6),(-1.3,15.4),(-.95,15.2),(-.7,13.4)],"z",[(-.45,1),(-.3,1)])),
 ("cap","head",lathe([(10.7,1.3,1.3,0,.1),(11.4,1.0,1.0,0,.1)])),("cap_gem","head",plate([(-.3,11.2),(0,11.6),(.3,11.2),(0,10.7)],-1.4,-1.1)),
 ("pestle","weapon",rod([(2.7,2.6,-1.1,.26),(2.7,9.6,-1.1,.26)])),("pestle_head","weapon",lathe([(9.2,.75,.75,0),(9.8,.95,.95,0),(12.2,.85,.85,0),(12.7,.55,.55,0)],2.7,-1.1,True)),("pestle_foot","weapon",lathe([(1.8,.5,.5,0),(3.0,.5,.5,0)],2.7,-1.1,True)),("wrap","weapon",lathe([(5.6,.4,.4,0),(8.4,.4,.4,0)],2.7,-1.1,True)),
 ("spool","arm_left",disc(xlathe,[(-3.25,.7),(-3.1,.7),(-3.1,1.05),(-2.0,1.05),(-2.0,.7),(-1.85,.7)],4.3,-.9)),("spool_rim_1","arm_left",disc(xlathe,[(-3.45,1.3),(-3.15,1.3)],4.3,-.9)),("spool_rim_2","arm_left",disc(xlathe,[(-1.95,1.3),(-1.65,1.3)],4.3,-.9)),("thread","arm_left",rod([(-2.5,3.6,-1.7,.12),(-2.6,2.2,-1.9,.12),(-2.2,.9,-1.5,.12)]))]
NEW["tuer_shen"]=(person("tuer_shen",hip=3.2,wst=4.8,sh=7.6,neck=8.0,ax=2.5,lx=.95,wy=4.6,wz=-1.1,extra={"ear_r":("head",(.75,10.8,0)),"ear_l":("head",(-.75,10.8,0))}),A);ALIAS["tuer_shen"]="oracle"
al=[(5.1,FURW),(5.6,GOLD),(99,ROBE)]
COL["tuer_shen"]=dict(arm_right=al,arm_left=al,leg_right=[(.8,INK),(99,FURW)],leg_left=[(.8,INK),(99,FURW)],robe=[(1.7,GOLD),(99,ROBE)],robe_front=[(1.7,GOLD),(99,ROBE2)],belt=GOLD,knot=THREAD,torso=ROBE,lapel=CREAM,lapel_2=CREAM,ruff=FURW,tail=FURW,head=FURW,muzzle=FURW,nose=EARP,cheek_right=EARP,cheek_left=EARP,ear_right=FURW,ear_left=FURW,ear_in_right=EARP,ear_in_left=EARP,cap=ROBE,cap_gem=GOLD,pestle=WOOD,pestle_head=(206,176,136),pestle_foot=(206,176,136),wrap=THREAD,spool=THREAD,spool_rim_1=WOOD,spool_rim_2=WOOD,thread=THREAD)
S.U.update(NEW)
# ---------- SUN WUKONG: the Monkey King. Golden fur, heart-shaped face, phoenix-feather cap, tiger skirt, red scarf, the iron staff with gold ends ----------
WFUR,WFACE,WRED,WGOLD,WIRON=(196,132,62),(238,196,158),(190,48,44),(240,196,84),(58,54,72)
A=limbs(2.6,lambda c:lathe([(3.6,.6,.72,0),(4.5,.62,.75,0),(4.5,.85,.95,0),(5.6,.8,.9,0),(5.6,.62,.75,0),(8.0,.78,.95,0)],c,0,True),1.0,lambda c:lathe([(0,.8,1.35,0,-.3),(.9,.8,1.15,0,-.2),(.9,.9,1.05,0),(2.1,.85,1.0,0),(2.1,.65,.8,0),(3.3,.8,.95,0)],c,0,True))
A+=[("skirt","body",lathe([(1.9,2.3,1.7,0),(4.9,1.75,1.3,0)],0,0,True)),("skirt_flap","body",plate([(-.8,4.9),(.8,4.9),(1.0,1.6),(0,.9),(-1.0,1.6)],-1.95,-1.5)),("belt","body",lathe([(4.6,2.0,1.5,0),(5.3,2.0,1.5,0)])),("torso","body",lathe([(5.0,1.6,1.2,0),(7.0,2.0,1.45,0),(8.1,1.6,1.2,0)],0,0,True)),("armour","body",plate([(-1.4,7.7),(1.4,7.7),(1.5,6.2),(0,5.4),(-1.5,6.2)],-1.75,-1.3)),
 ("pauldron_right","body",lathe([(7.0,1.1,1.25,0),(7.8,1.1,1.25,0),(8.5,.5,.6,0)],2.35,0,True)),("pauldron_left","body",lathe([(7.0,1.1,1.25,0),(7.8,1.1,1.25,0),(8.5,.5,.6,0)],-2.35,0,True)),
 ("scarf","body",lathe([(7.7,1.75,1.45,0),(8.5,1.5,1.35,0)],0,0,True)),("scarf_tail","body",slab([(-.4,8.2),(.8,8.3),(3.2,6.6),(4.6,4.4),(3.2,5.0),(2.0,5.8),(1.0,6.6)],"z",[(1.4,1),(1.75,1)])),
 ("head","head",lathe([(8.2,1.3,1.25,0,-.1),(10.3,1.6,1.55,0,0),(11.1,1.1,1.2,0,.1)],0,0,True)),("face","head",plate([(0,10.3),(.55,10.65),(1.15,10.3),(1.2,9.4),(.7,8.5),(-.7,8.5),(-1.2,9.4),(-1.15,10.3),(-.55,10.65)],-1.8,-1.35)),("muzzle","head",zlathe([(-2.45,8.9,.6,.45,0),(-1.6,9.0,.8,.6,0)])),
 ("cheek_right","head",slab([(1.3,10.2),(2.3,9.6),(2.0,8.4),(1.2,8.2)],"z",[(-.6,1),(.4,1)])),("cheek_left","head",slab([(-1.3,10.2),(-2.3,9.6),(-2.0,8.4),(-1.2,8.2)],"z",[(-.6,1),(.4,1)])),("ear_right","head",lathe([(9.5,.25,.45,0),(10.5,.25,.45,0)],1.8,0,True)),("ear_left","head",lathe([(9.5,.25,.45,0),(10.5,.25,.45,0)],-1.8,0,True)),
 ("circlet","head",lathe([(10.5,1.75,1.7,0),(11.2,1.75,1.7,0)])),("circlet_front","head",plate([(-.7,10.6),(0,10.3),(.7,10.6),(.45,11.9),(0,12.3),(-.45,11.9)],-2.0,-1.65)),("cap","head",lathe([(11.0,1.35,1.35,0),(12.2,.9,.9,0,.1)],0,0,True)),
 ("feather_right","plumes",rod([(.7,11.8,.2,.28),(1.5,14.6,.5,.3),(2.7,16.9,1.7,.28),(4.0,17.6,3.6,.22),(5.0,16.8,5.2,.08)])),("feather_left","plumes",rod([(-.7,11.8,.2,.28),(-1.5,14.6,.5,.3),(-2.7,16.9,1.7,.28),(-4.0,17.6,3.6,.22),(-5.0,16.8,5.2,.08)])),
 ("tail_a","tail",rod([(0,3.6,1.3,.38),(0,2.8,3.0,.35),(.3,3.6,4.6,.33)])),("tail_b","tail_tip",rod([(.3,3.5,4.5,.33),(.6,5.6,5.4,.3),(.3,7.2,4.8,.28),(0,7.0,3.9,.22)])),
 ("staff","weapon",rod([(2.8,-.6,-1.2,.3),(2.8,12.6,-1.2,.3)])),("staff_top","weapon",lathe([(11.4,.5,.5,0),(13.6,.5,.5,0)],2.8,-1.2,True)),("staff_foot","weapon",lathe([(-1.4,.5,.5,0),(.8,.5,.5,0)],2.8,-1.2,True))]
G=person("wukong",hip=3.2,wst=4.8,sh=7.6,neck=8.2,ax=2.6,lx=1.0,wy=4.2,wz=-1.2,extra={"tail":("body",(0,3.6,1.3)),"tail_tip":("tail",(.3,3.5,4.5)),"plumes":("head",(0,11.8,.2))})
NEW["wukong"]=(G,A);ALIAS["wukong"]="oracle"
al=[(4.4,WFACE),(5.7,WGOLD),(6.1,WRED),(99,WFUR)]
COL["wukong"]=dict(arm_right=al,arm_left=al,leg_right=[(.9,INK),(2.2,WRED),(99,WFUR)],leg_left=[(.9,INK),(2.2,WRED),(99,WFUR)],skirt=[(2.4,TIGER),(2.8,STRIPE),(3.5,TIGER),(3.9,STRIPE),(99,TIGER)],skirt_flap=[(1.6,WGOLD),(99,WRED)],belt=WGOLD,torso=WRED,armour=WGOLD,pauldron_right=WGOLD,pauldron_left=WGOLD,scarf=WRED,scarf_tail=WRED,head=WFUR,face=WFACE,muzzle=WFACE,cheek_right=WFUR,cheek_left=WFUR,ear_right=WFACE,ear_left=WFACE,circlet=WGOLD,circlet_front=WGOLD,cap=WRED,
 feather_right=[(13,WRED),(14.5,CORAL),(16,WRED),(99,CORAL)],feather_left=[(13,WRED),(14.5,CORAL),(16,WRED),(99,CORAL)],tail_a=WFUR,tail_b=WFUR,staff=WIRON,staff_top=WGOLD,staff_foot=WGOLD)
S.U.update(NEW)
# ---------- clips ----------
old_habit,old_stance,old_pick,old_leap,old_cast,old_jab=H.habit,H.stance,H.pick,H.leap,H.cast,H.jab
def habit(n,G):
    b={"raijin":(2.4,dict(arm_right={"rx":[(0,0),(.3,120),(.45,84),(.6,124),(1.0,120),(1.15,84),(1.3,122),(1.6,80),(2.4,0)]},arm_left={"rx":[(0,0),(.4,96),(.6,122),(.75,84),(.9,122),(1.3,120),(1.45,80),(2.4,0)]},body={"rx":[(0,0),(.3,6),(.45,-3),(.75,4),(1.15,-4),(1.6,-8),(2.4,0)],"rz":[(0,0),(.45,5),(.75,-5),(1.15,5),(2.4,0)]},head={"rx":[(0,0),(.45,10),(.6,-4),(.75,10),(1.15,12),(1.3,-6),(2.4,0)]},drums={"rz":[(0,0),(1.6,60),(2.4,60)]})),
     "thoth":(3.0,dict(arm_left={"rx":[(0,0),(.6,78),(2.2,80),(3.0,0)],"rz":[(0,0),(.6,18),(2.2,18),(3.0,0)]},arm_right={"rx":[(0,0),(.7,52),(1.0,60),(1.3,50),(1.6,60),(1.9,50),(2.2,56),(3.0,0)],"ry":[(0,0),(.7,26),(1.0,36),(1.3,24),(1.6,36),(1.9,24),(3.0,0)]},head={"rx":[(0,0),(.7,-20),(2.0,-20),(2.4,10),(3.0,0)],"ry":[(0,0),(2.1,0),(2.4,22),(3.0,0)]},body={"rx":[(0,0),(.7,-4),(2.1,-4),(3.0,0)]})),
     "tuer_shen":(2.6,dict(arm_left={"rx":[(0,0),(.5,74),(1.9,74),(2.6,0)],"rz":[(0,0),(.5,22),(1.9,22),(2.6,0)]},head={"rx":[(0,0),(.5,-14),(1.3,-14),(1.6,8),(2.6,0)],"rz":[(0,0),(.7,10),(1.3,-10),(1.7,0),(2.6,0)],"ry":[(0,0),(.6,16),(1.4,16),(1.8,-12),(2.6,0)]},ear_r={"rx":[(0,0),(.4,24),(.6,0),(.8,24),(1.0,0),(2.6,0)]},ear_l={"rx":[(0,0),(1.4,0),(1.55,-30),(1.7,0),(1.85,-30),(2.0,0),(2.6,0)]},body={"rx":[(0,0),(.6,-6),(1.6,-6),(2.6,0)]})),
     "wukong":(2.4,dict(arm_left={"rx":[(0,0),(.4,150),(1.5,150),(2.4,0)],"rz":[(0,0),(.4,14),(1.5,14),(2.4,0)]},head={"ry":[(0,0),(.5,26),(.9,26),(1.2,-26),(1.6,-26),(2.4,0)],"rx":[(0,0),(.5,-6),(1.6,-6),(2.4,0)]},body={"rx":[(0,0),(.4,-10),(1.6,-10),(2.4,0)],"ry":[(0,0),(.6,8),(1.4,-8),(2.4,0)]},plumes={"rx":[(0,0),(.4,12),(.8,-8),(1.4,8),(2.4,0)]},tail={"ry":[(0,0),(.5,30),(1.1,-30),(1.7,24),(2.4,0)]},root={"py":[(0,0),(.4,-.3),(1.6,-.3),(2.4,0)]},leg_right={"rx":[(0,0),(.5,30),(1.5,30),(2.4,0)]})),
     "xochipilli":(2.4,dict(root={"ry":[(0,0),(.5,-20),(1.3,366),(1.6,356),(2.4,360)],"py":[(0,0),(.5,-.4),(.9,0),(1.3,-.3),(2.4,0)]},arm_right={"rx":[(0,0),(.5,40),(1.0,60),(2.4,0)],"rz":[(0,0),(.5,30),(1.2,70),(2.4,0)]},arm_left={"rx":[(0,0),(.5,60),(1.0,40),(2.4,0)],"rz":[(0,0),(.5,-40),(1.2,-80),(2.4,0)]},head={"rz":[(0,0),(.5,14),(1.3,-14),(2.4,0)]},leg_right={"rx":[(0,0),(.8,40),(1.4,0),(2.4,0)]}))}
    if n not in b:return old_habit(n,G)
    a,t=b[n];return a,0,steady(n,G,a,blend(a,**t),None)
def stance(n,G):
    T,l,t=old_stance(n,G)
    if n=="raijin":t["drums"]={"rz":C2([(0,-5),(T/2,5),(T,-5)])};t["body"]["rx"]=wave(T,-6,3,0,2);t["arm_right"]["rx"]=wave(T,38,6,.12,2);t["arm_left"]["rx"]=wave(T,38,-6,.12,2);t["weapon"]={"rx":flat(T,0)}
    if n=="wukong":t["plumes"]={"rx":wave(T,0,6,.3,2),"rz":wave(T,0,3,.2)};t["tail"]={"ry":wave(T,0,18,.1)};t["tail_tip"]={"ry":wave(T,0,26,.25)};t["leg_right"]["rx"]=wave(T,8,1,.25);t["leg_left"]["rx"]=wave(T,-8,-1,.25)
    if n=="tuer_shen":t["ear_r"]={"rx":wave(T,-4,6,.2),"rz":wave(T,-3,4,.3)};t["ear_l"]={"rx":wave(T,-4,6,.5),"rz":wave(T,3,4,.6)}
    if n=="xochipilli":t["body"]["rz"]=wave(T,0,5,.25);t["head"]["rz"]=wave(T,0,-6,.3);t["arm_left"]["rz"]=wave(T,-26,-8,.35,2);t["arm_left"]["rx"]=wave(T,20,10,.1,2)
    return T,l,t
def pick(n,G):
    A=old_pick(n,G)
    if n=="raijin":
        for c,(T,lp,tr) in A.items():
            if c in("idle","walk"):tr["drums"]={"rz":C2([(0,-6),(T/2,6),(T,-6)])}
            tr.pop("weapon",None)
        T=.6;A["attack"]=(T,0,blend(T,arm_right={"rx":[(0,38),(.12,170),(.26,30),(.34,42),(T,38)]},arm_left={"rx":[(0,38),(.2,60),(.3,150),(.4,40),(T,38)]},body={"rx":[(0,-6),(.12,12),(.26,-24),(.4,-20),(T,-6)],"ry":[(0,0),(.12,-14),(.26,16),(T,0)]},head={"rx":[(0,4),(.12,-6),(.26,18),(T,4)]},drums={"rz":[(0,0),(.26,40),(T,60)]},leg_right={"rx":[(0,0),(.26,-14),(T,0)]},leg_left={"rx":[(0,0),(.26,14),(T,0)]}))
    if n=="tuer_shen":   # ears stream behind a run, and the pestle comes down hard
        A["walk"][2]["ear_r"]={"rx":wave(A["walk"][0],-26,9,0,2)};A["walk"][2]["ear_l"]={"rx":wave(A["walk"][0],-26,9,.2,2)}
        A["attack"][2]["ear_r"]={"rx":L((0,0),(.16,20),(.3,-34),(.7,0))};A["attack"][2]["ear_l"]={"rx":L((0,0),(.16,20),(.3,-34),(.7,0))}
    if n=="wukong":tailed(A);A["walk"][2]["plumes"]={"rx":wave(A["walk"][0],-22,8,0,2)}
    if n in("xochipilli","wukong"):   # a whirl of the staff
        T=.6;t=blend(T,arm_right={"rx":[(0,0),(.1,70),(.24,88),(.36,80),(T,0)],"ry":[(0,0),(.1,-60),(.24,40),(.36,60),(T,0)]},arm_left={"rx":[(0,0),(.24,-30),(T,0)],"rz":[(0,0),(.24,-50),(T,0)]},body={"rx":[(0,0),(.24,-10),(T,0)],"ry":[(0,0),(.1,-26),(.24,30),(.36,36),(T,0)]},head={"ry":[(0,0),(.1,20),(.24,-24),(T,0)]},leg_right={"rx":[(0,0),(.24,-20),(T,0)]},leg_left={"rx":[(0,0),(.24,20),(T,0)]});A["attack"]=(T,0,steady(n,G,T,t,C2([(0,0),(.1,-40),(.24,-82),(.36,-76),(T,0)])))
    return A
def loose(f):   # Raijin's sticks point ahead, they are not held upright
    def g(n,G):
        T,l,t=f(n,G)
        if n=="raijin":t.pop("weapon",None)
        return T,l,t
    return g
H.habit,H.stance,H.pick,H.leap,H.cast,H.jab=loose(habit),stance,pick,loose(old_leap),loose(old_cast),loose(old_jab)
if __name__=="__main__":
    here=os.path.dirname(os.path.abspath(__file__));out=here+"/../../art/models";bb=here+"/bbmodel";os.makedirs(bb,exist_ok=True);conv.RATE=60.
    P.COL.update(COL)
    for n in sys.argv[1:] or NEW:
        H.now[0]=n;p=f"{bb}/{n}.bbmodel";S.build(n,p);P.colour(p,n);grit(p);conv.conv(p,f"{out}/{n}.glb");print(n)
