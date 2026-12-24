# Agon's fighters. Reuses the Temple Keeper unit shapes and palettes, adds new bodies and colours.
# Run: python3 units_heroes.py [name ...]  -> ../../art/models/<name>.glb (and .bbmodel in ../../../../tmp build dir)
import sys,os,json,base64,io,copy,random,math
import units_poseidon as P,units_sharp as S,anim2,conv
from PIL import Image
lathe,rod,slab,zlathe,xlathe,disc,shell,arch,head,limbs,person=(getattr(S,k) for k in"lathe rod slab zlathe xlathe disc shell arch head limbs person".split())
fin,plate,slab=P.fin,P.plate,P.slab
C,wave,flat=anim2.C,anim2.wave,anim2.flat;L=lambda *k:C(list(k))
NAVY,BLUE,DEEP,TEAL,SEA,FOAM,GOLD,BRONZE,CREAM,CORAL,SKIN,DARK,WOOD,IRON,INK=(getattr(P,k) for k in"NAVY BLUE DEEP TEAL SEA FOAM GOLD BRONZE CREAM CORAL SKIN DARK WOOD IRON INK".split())
MARBLE,STORM,RED,CRIMSON,OLIVE,MOSS,SCALE,BELLY,HAIR,TAN,PURPLE,LILAC,BONE=(214,210,190),(74,104,150),(176,62,54),(128,42,46),(98,116,66),(72,92,58),(92,138,82),(196,190,128),(92,58,44),(207,159,96),(98,72,128),(170,146,196),(222,214,190)
U,COL,ALIAS={}, {}, {}
base=lambda u,*drop:[(n,g,copy.deepcopy(m)) for n,g,m in S.U[u][1] if n not in drop]
def ren(u,n):   # same groups as unit u, root renamed
    G=S.U[u][0];return{(n if g==u else g):((n if par==u else par),pv) for g,(par,pv) in G.items()}
# ZEUS: Temple Keeper's Zeus in marble white, storm blue and gold
U["zeus"]=(S.U["zeus"][0],base("zeus"));skin2=[(8.4,SKIN),(9.7,GOLD),(99,SKIN)]
COL["zeus"]=dict(arm_right=skin2,arm_left=skin2,leg_right=[(1.2,BRONZE),(99,SKIN)],leg_left=[(1.2,BRONZE),(99,SKIN)],robe=[(2.4,GOLD),(99,MARBLE)],belt=GOLD,torso=SKIN,sash=STORM,cape=[(2.4,GOLD),(99,STORM)],head=SKIN,hair=(226,226,220),beard=(226,226,220),crown=GOLD,bolt_top=(250,220,110),bolt_bottom=(250,220,110))
# ACHILLES: the Hoplite in bronze with a red crest and a round red shield
U["achilles"]=(ren("hoplite","achilles"),base("hoplite"));ALIAS["achilles"]="hoplite"
COL["achilles"]=dict(arm_right=[(5.4,TAN),(6.2,BRONZE),(99,TAN)],arm_left=[(5.4,TAN),(6.2,BRONZE),(99,TAN)],leg_right=[(.5,WOOD),(2.9,GOLD),(9,TAN)],leg_left=[(.5,WOOD),(2.9,GOLD),(9,TAN)],kilt=[(3.1,GOLD),(9,CRIMSON)],belt=WOOD,cuirass=GOLD,head=TAN,helmet=GOLD,nose_guard=GOLD,crest=RED,shield=RED,shaft=WOOD,spear_tip=IRON)
# ATALANTA: the Archer without the hat, long braid, olive hunting tunic
A=base("archer","hat","hair")
A+=[("hair","head",lathe([(8.6,1.6,1.05,0,.75),(10.2,1.65,1.75,0,.1),(11.4,1.25,1.3,0,.15)],0,0,True)),("braid","head",rod([(0,10.6,1.6,.6),(.2,8.6,2.4,.62),(.1,6.2,2.7,.5),(0,4.6,2.7,.25)])),("circlet","head",lathe([(9.9,1.75,1.8,0,.05),(10.3,1.75,1.8,0,.05)])),
 ("boar_pelt","body",lathe([(6.7,2.2,1.75,0),(7.7,2.3,1.8,0),(8.3,1.5,1.3,0)],0,0,True)),("tusk","body",plate([(-1.4,6.9),(-.6,6.4),(.6,6.4),(1.4,6.9),(.5,6.8),(-.5,6.8)],-2.1,-1.8))]
U["atalanta"]=(ren("archer","atalanta"),A);ALIAS["atalanta"]="archer"
COL["atalanta"]=dict(arm_right=[(5.4,SKIN),(6.45,WOOD),(99,SKIN)],arm_left=[(5.4,SKIN),(6.45,WOOD),(99,SKIN)],leg_right=[(2.2,WOOD),(9,SKIN)],leg_left=[(2.2,WOOD),(9,SKIN)],tunic=[(3.2,GOLD),(9,OLIVE)],belt=WOOD,torso=OLIVE,quiver=WOOD,arrows=CREAM,head=SKIN,hair=(150,72,40),braid=(150,72,40),circlet=GOLD,boar_pelt=HAIR,tusk=BONE,bow=WOOD,bowstring=CREAM)
# PYTHIA: the Oracle in saffron and purple, glowing orb
U["pythia"]=(ren("oracle","pythia"),base("oracle"));ALIAS["pythia"]="oracle"
COL["pythia"]=dict(arm_right=[(5.0,TAN),(5.6,GOLD),(99,PURPLE)],arm_left=[(5.0,TAN),(5.6,GOLD),(99,PURPLE)],leg_right=WOOD,leg_left=WOOD,robe=[(1.2,GOLD),(99,(226,206,150))],sash=PURPLE,sash_tail=[(2.0,GOLD),(9,PURPLE)],torso=PURPLE,head=TAN,hood=PURPLE,staff=WOOD,orb=(140,232,196))
# POLYPHEMUS: the Cyclops as a shepherd: fleece over the shoulders, tree-trunk club
A=base("cyclops","hammer_handle","hammer_head","apron","brow","eye")
A+=[("fleece","body",lathe([(9.4,3.9,3.0,0),(10.4,4.3,3.1,0),(12.2,4.1,2.8,0),(13.2,2.2,1.9,0)],0,0,True)),("brow","head",lathe([(15.7,2.1,.6,0),(16.4,1.8,.5,0)],0,-1.9,True)),("eye","head",zlathe([(-2.0,14.7,1.15,.95,0),(-2.6,14.7,1.15,.95,0)])),("pupil","head",zlathe([(-2.55,14.7,.45,.5,0),(-2.75,14.7,.45,.5,0)])),
 ("horn","head",lathe([(16.6,.6,.6,0),(17.8,.4,.4,0,.1),(18.8,.1,.1,0,.4)],0,0,True)),
 ("club","weapon",rod([(5.2,1.4,-1.7,.55),(5.2,6.5,-1.7,.65),(5.2,10.4,-1.7,1.2),(5.2,14.4,-1.7,1.75),(5.2,15.6,-1.7,1.2)])),("club_band","weapon",lathe([(11.2,1.65,1.65,0),(12.0,1.75,1.75,0)],5.2,-1.7,True)),
 ("knot_1","weapon",lathe([(13.2,.5,.5,0),(14.0,.35,.35,0)],6.9,-1.7,True)),("knot_2","weapon",lathe([(12.8,.5,.5,0),(13.8,.3,.3,0)],5.2,-3.4,True))]
SK=(158,150,118)
U["polyphemus"]=(ren("cyclops","polyphemus"),A);ALIAS["polyphemus"]="cyclops"
COL["polyphemus"]=dict(arm_right=[(6.2,SK),(7.2,WOOD),(99,SK)],arm_left=[(6.2,SK),(7.2,WOOD),(99,SK)],leg_right=[(1.2,WOOD),(99,SK)],leg_left=[(1.2,WOOD),(99,SK)],loincloth=HAIR,belt=WOOD,torso=SK,fleece=(224,218,200),head=SK,brow=HAIR,eye=(240,232,200),pupil=INK,horn=BONE,nose=SK,ear_right=SK,ear_left=SK,club=WOOD,club_band=IRON,knot_1=(92,66,46),knot_2=(92,66,46))
# MEDUSA: woman to the waist, serpent below, snakes for hair
def arm2(c):return lathe([(5.5,.5,.6,0),(6.3,.5,.6,0),(6.3,.6,.72,0),(6.9,.6,.72,0),(6.9,.5,.6,0),(8.8,.62,.75,0)],c,0,True)
A=[("arm_right","arm_right",arm2(2.35)),("arm_left","arm_left",arm2(-2.35)),("torso","body",lathe([(5.2,1.35,1.0,0),(7.9,1.75,1.3,0),(8.9,1.5,1.1,0)],0,0,True)),("belt","body",lathe([(5.2,1.75,1.4,0),(5.9,1.75,1.4,0)])),("wrap","body",lathe([(6.9,1.85,1.4,0),(8.0,1.9,1.45,0)],0,0,True)),
 ("hips","body",lathe([(2.6,1.9,1.9,0,.2),(5.3,1.6,1.25,0)],0,0,True)),("head","head",head(8.9,2.9,1.35,1.35)),("scalp","head",lathe([(10.0,1.55,1.1,0,.6),(11.6,1.55,1.55,0,.1),(12.1,1.1,1.1,0,.1)],0,0,True)),
 ("coil_1","coil",zlathe([(-2.4,1.6,1.7,1.6,0),(1.2,1.6,2.2,1.6,0),(3.0,1.5,1.7,1.4,0)])),("coil_2","tail",rod([(0,1.4,2.4,1.5),(1.6,1.2,4.8,1.25)])),("coil_3","tail_mid",rod([(1.5,1.2,4.4,1.15),(-.4,.95,7.4,.9)])),("coil_4","tail_tip",rod([(-.3,.9,7.0,.8),(1.0,.7,9.4,.5),(.6,1.3,11.4,.15)]))]
for i,(x,y,z,dx,dy,dz) in enumerate(((1.0,11.8,-.8,1.2,1.5,-1.4),(-1.0,11.8,-.8,-1.2,1.5,-1.4),(0,12.0,-.4,0,2.4,-1.0),(1.5,11.0,.2,2.0,.4,-.2),(-1.5,11.0,.2,-2.0,.4,-.2),(.9,11.8,1.0,1.0,1.4,1.5),(-.9,11.8,1.0,-1.0,1.4,1.5),(1.3,10.2,1.2,1.4,-1.0,1.2),(-1.3,10.2,1.2,-1.4,-1.0,1.2))):
    A.append((f"snake_{i+1}","snakes",rod([(x,y,z,.42),(x+dx*.5,y+dy*.75,z+dz*.35,.4),(x+dx,y+dy,z+dz,.5),(x+dx*1.05,y+dy*.92,z+dz-.65,.22)])))
U["medusa"]=({"medusa":(None,(0,0,0)),"body":("medusa",(0,4.6,0)),"head":("body",(0,8.9,0)),"snakes":("head",(0,11,0)),"arm_right":("body",(2.35,8.4,0)),"arm_left":("body",(-2.35,8.4,0)),"coil":("medusa",(0,1.6,0)),"tail":("coil",(0,1.4,2.4)),"tail_mid":("tail",(1.5,1.2,4.6)),"tail_tip":("tail_mid",(-.3,.9,7.2))},A)
GR=(150,168,110);band=[(6.3,GR),(6.9,GOLD),(99,GR)]
COL["medusa"]=dict(arm_right=band,arm_left=band,torso=GR,belt=GOLD,wrap=PURPLE,hips=SCALE,head=GR,scalp=MOSS,coil_1=[(.8,BELLY),(99,SCALE)],coil_2=[(.5,BELLY),(99,SCALE)],coil_3=[(.4,BELLY),(99,SCALE)],coil_4=SCALE,**{f"snake_{i}":(SCALE if i%2 else MOSS) for i in range(1,10)})
# ---------- Hya's five ----------
def slim(c,w=1.0):return lathe([(4.5,.5*w,.62*w,0),(5.3,.5*w,.62*w,0),(5.3,.6*w,.74*w,0),(6.0,.6*w,.74*w,0),(6.0,.52*w,.64*w,0),(8.0,.66*w,.8*w,0)],c,0,True)
def shin(c,w=1.0,top=3.3):return lathe([(0,.68*w,1.0*w,0,-.12),(.8,.68*w,.95*w,0,-.1),(.8,.55*w,.7*w,0),(top,.68*w,.85*w,0)],c,0,True)
PALE,INKB,VIOLET,ASH,EMBER=(168,160,164),(44,38,54),(92,64,122),(86,82,96),(232,120,60)
# HADES: heavier and darker than his brothers: spiked helm of darkness, black beard, bident
A=base("zeus","crown","bolt_top","bolt_bottom","sash","beard","hair")
A+=[("hair","head",lathe([(11.6,1.9,.8,0,1.6),(13.4,2.25,1.2,0,1.3),(16.4,2.3,1.95,0,.4),(17.4,1.9,1.8,0,.2)],0,0,True)),("beard","head",plate([(-1.8,14.8),(1.8,14.8),(1.6,13.0),(.9,11.4),(0,10.6),(-.9,11.4),(-1.6,13.0)],-2.7,-1.6)),
 ("helm","head",lathe([(16.0,2.55,2.3,0,.25),(17.6,2.55,2.3,0,.25),(18.6,1.7,1.6,0,.3)],0,0,True)),("helm_guard","head",plate([(-.35,17.0),(.35,17.0),(.25,14.4),(0,14.0),(-.25,14.4)],-2.45,-2.1)),
 ("horn_right","head",slab([(2.3,16.4),(2.4,17.6),(3.9,18.8),(3.9,21.4),(4.8,18.6),(3.4,16.4)],"z",[(-.1,1),(.7,1)])),("horn_left","head",slab([(-2.3,16.4),(-2.4,17.6),(-3.9,18.8),(-3.9,21.4),(-4.8,18.6),(-3.4,16.4)],"z",[(-.1,1),(.7,1)])),
 ("pauldron_right","body",lathe([(12.0,1.5,1.8,0),(13.0,1.6,1.9,0),(14.2,.6,.7,0)],3.5,0,True)),("pauldron_left","body",lathe([(12.0,1.5,1.8,0),(13.0,1.6,1.9,0),(14.2,.6,.7,0)],-3.5,0,True)),
 ("sash_skull","body",plate([(-.8,8.9),(.8,8.9),(1.0,7.9),(.5,7.0),(-.5,7.0),(-1.0,7.9)],-2.7,-2.2)),
 ("bident","weapon",rod([(4.25,.3,-2.1,.3),(4.25,16.8,-2.1,.3)])),("bident_fork","weapon",plate([(3.8,16.2),(4.7,16.2),(6.0,17.4),(6.0,20.4),(5.4,22.0),(5.2,20.2),(5.2,18.0),(4.25,17.2),(3.3,18.0),(3.3,20.2),(3.1,22.0),(2.5,20.4),(2.5,17.4)],-2.4,-1.8))]
U["hades"]=(ren("zeus","hades"),A);ALIAS["hades"]="zeus";sk=[(8.4,PALE),(9.7,ASH),(99,PALE)]
COL["hades"]=dict(arm_right=sk,arm_left=sk,leg_right=[(1.2,INKB),(99,PALE)],leg_left=[(1.2,INKB),(99,PALE)],robe=[(2.0,EMBER),(2.6,VIOLET),(99,INKB)],belt=GOLD,torso=[(11.6,INKB),(99,PALE)],cape=[(2.4,EMBER),(99,VIOLET)],head=PALE,hair=DARK,beard=DARK,helm=ASH,helm_guard=ASH,horn_right=GOLD,horn_left=GOLD,pauldron_right=ASH,pauldron_left=ASH,sash_skull=BONE,bident=INKB,bident_fork=GOLD)
# PERSEPHONE: spring above, underworld at the hem; flower crown, flowering branch
A=limbs(2.5,slim,.9,lambda c:shin(c,.9,2.6))
A+=[("gown","body",lathe([(.5,2.8,2.2,0),(2.6,2.1,1.6,0),(5.1,1.55,1.15,0)],0,0,True)),("gown_front","body",plate([(-.7,5.0),(.7,5.0),(1.1,.7),(-1.1,.7)],-2.25,-1.1)),("belt","body",lathe([(4.8,1.75,1.3,0),(5.4,1.75,1.3,0)])),("torso","body",lathe([(5.3,1.45,1.05,0),(7.0,1.75,1.3,0),(8.1,1.5,1.1,0)],0,0,True)),
 ("head","head",head(8.0,2.9,1.35,1.35)),("hair","head",lathe([(8.5,1.7,1.05,0,.75),(10.4,1.7,1.75,0,.1),(11.5,1.3,1.35,0,.15)],0,0,True)),("hair_long","head",plate([(-1.7,10.4),(1.7,10.4),(2.1,6.4),(1.3,3.8),(.4,4.4),(-.5,3.4),(-1.4,4.2),(-2.1,6.4)],1.45,2.2)),
 ("crown","head",lathe([(10.4,1.9,1.95,0,.1),(11.0,1.9,1.95,0,.1)]))]
for i,(x,z) in enumerate(((0,-2.0),(1.6,-1.4),(-1.6,-1.4),(1.95,.4),(-1.95,.4),(0,2.1))):A.append((f"flower_{i+1}","head",lathe([(10.6,.55,.55,0),(11.4,.7,.7,0),(11.7,.3,.3,0)],x,z+.1,True)))
A+=[("branch","weapon",rod([(2.8,1.0,-1.1,.2),(2.7,6,-1.1,.25),(3.0,11.5,-1.1,.22),(2.6,13.4,-1.2,.15)])),("bloom","weapon",disc(lathe,[(12.6,.3,.3,.1),(13.6,1.3,1.3,.5),(14.2,.9,.9,.4)],2.7,-1.15)),("bloom_heart","weapon",lathe([(13.8,.45,.45,0),(14.6,.35,.35,0)],2.7,-1.15,True)),
 ("leaf_1","weapon",slab([(2.9,8.0),(4.2,8.8),(4.4,9.8),(3.2,9.2)],"z",[(-1.25,1),(-.95,1)])),("leaf_2","weapon",slab([(2.7,10.0),(1.4,10.6),(1.2,11.6),(2.5,11.0)],"z",[(-1.25,1),(-.95,1)]))]
PINK,ROSE,LEAF,AUB=(232,150,176),(206,84,120),(104,160,84),(70,42,72)
U["persephone"]=(person("persephone",hip=2.6,wst=5,sh=7.6,neck=8.0,ax=2.5,lx=.9,wy=4.8,wz=-1.1),A);ALIAS["persephone"]="oracle"
al=[(5.3,SKIN),(6.0,GOLD),(99,SKIN)]
COL["persephone"]=dict(arm_right=al,arm_left=al,leg_right=SKIN,leg_left=SKIN,gown=[(1.3,AUB),(2.0,(110,62,92)),(3.0,(150,124,98)),(99,(176,204,142))],gown_front=[(1.4,AUB),(99,CREAM)],belt=GOLD,torso=[(7.4,(176,204,142)),(99,SKIN)],head=SKIN,hair=(122,62,40),hair_long=(122,62,40),crown=LEAF,branch=WOOD,bloom=PINK,bloom_heart=GOLD,leaf_1=LEAF,leaf_2=LEAF,**{f"flower_{i}":(PINK if i%2 else ROSE) for i in range(1,7)})
# HUN BATZ: howler monkey scribe: long arms, tail, jade collar, quetzal plumes, great obsidian chisel
FUR,FUR2,JADE,FACE,OBS=(92,56,40),(134,80,48),(72,160,118),(196,150,104),(40,42,54)
def mon(c):return lathe([(3.4,.75,.9,0),(4.6,.75,.9,0),(4.6,.6,.72,0),(5.6,.6,.72,0),(5.6,.72,.85,0),(8.0,.85,1.0,0)],c,0,True)
A=limbs(2.7,mon,1.05,lambda c:lathe([(0,.8,1.3,0,-.25),(.7,.8,1.2,0,-.2),(.7,.62,.8,0),(3.2,.8,1.0,0)],c,0,True))
A+=[("loincloth","body",lathe([(2.3,2.0,1.5,0),(4.6,1.9,1.4,0)])),("loin_flap","body",plate([(-.9,4.6),(.9,4.6),(.9,1.4),(-.9,1.4)],-1.85,-1.45)),("belt","body",lathe([(4.2,2.15,1.6,0),(5.0,2.15,1.6,0)])),("torso","body",lathe([(4.8,1.7,1.3,0),(6.8,2.1,1.6,0),(8.0,1.8,1.35,0)],0,0,True)),("belly","body",plate([(-1.1,7.4),(1.1,7.4),(1.3,5.6),(.9,5.0),(-.9,5.0),(-1.3,5.6)],-1.75,-1.2)),
 ("collar","body",lathe([(7.2,2.3,1.85,0),(7.8,2.4,1.95,0),(8.3,1.5,1.3,0)],0,0,True)),
 ("head","head",lathe([(8.0,1.5,1.4,0,-.2),(10.4,1.6,1.6,0,0),(11.2,1.1,1.2,0,.1)],0,0,True)),("face","head",plate([(-1.15,10.2),(1.15,10.2),(1.25,9.2),(.8,8.3),(-.8,8.3),(-1.25,9.2)],-1.85,-1.4)),("muzzle","head",zlathe([(-2.7,8.8,.65,.5,0),(-1.6,8.9,.9,.65,0)])),("ruff","head",lathe([(7.6,1.9,1.1,0,.6),(9.4,2.0,1.2,0,.5),(10.6,1.5,1.0,0,.5)],0,0,True)),
 ("ear_right","head",lathe([(9.2,.25,.4,0),(10.2,.25,.45,0)],1.8,-.2,True)),("ear_left","head",lathe([(9.2,.25,.4,0),(10.2,.25,.45,0)],-1.8,-.2,True)),("band","head",lathe([(10.5,1.75,1.75,0),(11.2,1.75,1.75,0)])),
 ("plume_1","head",slab([(-.5,11.0),(.5,11.0),(.7,14.6),(0,15.6),(-.7,14.6)],"z",[(-.5,1),(-.1,1)])),("plume_2","head",slab([(.6,11.0),(1.5,11.0),(3.0,13.8),(2.6,14.8),(1.8,14.2)],"z",[(-.3,1),(.1,1)])),("plume_3","head",slab([(-.6,11.0),(-1.5,11.0),(-3.0,13.8),(-2.6,14.8),(-1.8,14.2)],"z",[(-.3,1),(.1,1)])),
 ("tail_a","tail",rod([(0,3.6,1.3,.45),(0,3.0,3.2,.4),(0,4.4,4.8,.38)])),("tail_b","tail_tip",rod([(0,4.2,4.7,.38),(0,6.6,5.2,.36),(0,8.0,4.2,.32),(0,7.4,3.2,.25)])),
 ("chisel","weapon",rod([(2.85,3.0,-1.2,.32),(2.85,7.6,-1.2,.32)])),("chisel_blade","weapon",plate([(2.4,7.4),(3.3,7.4),(3.7,9.0),(3.0,11.2),(2.1,9.4)],-1.4,-1.0)),("chisel_band","weapon",lathe([(6.9,.5,.5,0),(7.6,.5,.5,0)],2.85,-1.2,True))]
G=person("hun_batz",hip=3.0,wst=4.8,sh=7.6,neck=8.0,ax=2.7,lx=1.05,wy=4.0,wz=-1.2,extra={"tail":("body",(0,3.6,1.3)),"tail_tip":("tail",(0,4.3,4.7))})
U["hun_batz"]=(G,A);ALIAS["hun_batz"]="supplicant";ar=[(4.6,FACE),(5.6,JADE),(99,FUR)]
COL["hun_batz"]=dict(arm_right=ar,arm_left=ar,leg_right=[(.7,FACE),(1.4,GOLD),(99,FUR)],leg_left=[(.7,FACE),(1.4,GOLD),(99,FUR)],loincloth=RED,loin_flap=[(2.0,GOLD),(99,RED)],belt=GOLD,torso=FUR,belly=FUR2,collar=JADE,head=FUR,face=FACE,muzzle=FACE,ruff=FUR2,ear_right=FACE,ear_left=FACE,band=GOLD,plume_1=JADE,plume_2=(60,132,120),plume_3=(60,132,120),tail_a=FUR,tail_b=FUR2,chisel=WOOD,chisel_blade=OBS,chisel_band=JADE)
# AH PUCH: bones and spots, collar of eyes, owl-feather mantle, staff hung with bells
BONE2,ROT,SPOT,OWL=(216,210,184),(118,140,84),(74,64,70),(120,92,70)
def bony(c):return lathe([(4.2,.55,.7,0),(4.9,.55,.7,0),(4.9,.32,.4,0),(6.0,.32,.4,0),(6.0,.5,.55,0),(6.5,.5,.55,0),(6.5,.36,.42,0),(8.0,.45,.5,0)],c,0,True)
A=limbs(2.4,bony,.95,lambda c:lathe([(0,.6,1.0,0,-.15),(.5,.6,.95,0,-.1),(.5,.32,.4,0),(1.9,.5,.55,0),(2.3,.5,.55,0),(2.3,.38,.44,0),(3.6,.45,.5,0)],c,0,True))
A+=[("skirt","body",lathe([(2.0,2.1,1.6,0),(4.6,1.6,1.2,0)],0,0,True)),("flap","body",plate([(-.8,4.6),(.8,4.6),(1.0,1.2),(0,.7),(-1.0,1.2)],-1.8,-1.35)),("belt","body",lathe([(4.3,1.8,1.35,0),(4.9,1.8,1.35,0)])),("spine","body",lathe([(4.8,.55,.55,0,.3),(8.0,.5,.5,0,.3)],0,0,True))]
for i,(y,w) in enumerate(((5.4,1.2),(6.2,1.45),(7.0,1.6))):A.append((f"rib_{i+1}","body",lathe([(y,w,1.0,0),(y+.45,w,1.0,0)])))
A+=[("shoulders","body",lathe([(7.6,1.9,1.0,0),(8.2,1.7,.9,0)])),("mantle","body",plate([(-2.7,8.4),(2.7,8.4),(3.1,6.0),(2.3,3.4),(1.3,4.2),(0,3.0),(-1.3,4.2),(-2.3,3.4),(-3.1,6.0)],1.05,1.7)),
 ("head","head",lathe([(8.3,.85,.95,0,-.25),(9.2,1.05,1.2,0,-.15),(9.2,1.45,1.45,0),(11.4,1.5,1.55,0),(12.0,1.05,1.1,0)],0,0,True)),("nose_hole","head",plate([(-.2,9.6),(.2,9.6),(0,10.1)],-1.55,-1.4)),("jaw","head",lathe([(8.2,.95,.5,0),(8.7,.95,.5,0)],0,-.9,True)),
 ("headdress","head",lathe([(11.2,1.8,1.8,0),(12.0,1.8,1.8,0)])),("owl_beak","head",plate([(-.35,12.2),(.35,12.2),(0,11.2)],-2.2,-1.75)),("owl_eye_right","head",plate([(.4,12.2),(1.3,12.2),(1.3,13.1),(.4,13.1)],-2.05,-1.7)),("owl_eye_left","head",plate([(-.4,12.2),(-1.3,12.2),(-1.3,13.1),(-.4,13.1)],-2.05,-1.7)),("owl","head",lathe([(11.9,1.6,1.6,0),(13.3,1.6,1.5,0),(13.6,1.2,1.1,0)],0,0,True)),
 ("tuft_right","head",slab([(.7,13.2),(1.6,13.0),(1.9,15.2)],"z",[(-.8,1),(-.3,1)])),("tuft_left","head",slab([(-.7,13.2),(-1.6,13.0),(-1.9,15.2)],"z",[(-.8,1),(-.3,1)])),
 ("staff","weapon",rod([(2.7,.1,-1.1,.22),(2.7,13.0,-1.1,.22)])),("staff_bar","weapon",lathe([(12.4,1.5,.2,0),(12.8,1.5,.2,0)],2.7,-1.1,True)),("staff_skull","weapon",lathe([(13.0,.5,.55,0),(13.5,.8,.85,0),(14.6,.8,.85,0),(14.9,.5,.5,0)],2.7,-1.1,True)),
 ("bell_1","weapon",lathe([(11.0,.4,.4,0),(11.8,.3,.3,0),(12.4,.08,.08,0)],1.4,-1.1,True)),("bell_2","weapon",lathe([(11.0,.4,.4,0),(11.8,.3,.3,0),(12.4,.08,.08,0)],4.0,-1.1,True))]
for i,(x,z) in enumerate(((0,-1.45),(1.1,-1.3),(-1.1,-1.3),(2.0,-.5),(-2.0,-.5))):A.append((f"eye_{i+1}","body",lathe([(7.5,.38,.38,0),(8.2,.38,.38,0)],x,z,True)))
U["ah_puch"]=(person("ah_puch",hip=3.4,wst=4.8,sh=7.6,neck=8.2,ax=2.4,lx=.95,wy=4.6,wz=-1.1),A);ALIAS["ah_puch"]="oracle"
bn=[(4.9,BONE2),(5.3,GOLD),(6.3,BONE2),(7.2,SPOT),(99,BONE2)]
COL["ah_puch"]=dict(arm_right=bn,arm_left=bn,leg_right=[(1.4,BONE2),(2.0,SPOT),(99,BONE2)],leg_left=[(2.4,BONE2),(2.9,SPOT),(99,BONE2)],skirt=[(2.5,GOLD),(99,(64,84,72))],flap=[(1.6,GOLD),(99,ROT)],belt=GOLD,spine=BONE2,rib_1=BONE2,rib_2=BONE2,rib_3=BONE2,shoulders=BONE2,mantle=[(4.6,(84,64,52)),(6.2,OWL),(99,(84,64,52))],head=[(11.0,BONE2),(11.3,SPOT),(99,BONE2)],nose_hole=INK,jaw=BONE2,headdress=JADE,owl=OWL,owl_beak=GOLD,owl_eye_right=(250,214,96),owl_eye_left=(250,214,96),tuft_right=OWL,tuft_left=OWL,staff=WOOD,staff_bar=WOOD,staff_skull=BONE2,bell_1=GOLD,bell_2=GOLD,**{f"eye_{i}":(240,236,220) if i%2 else ROT for i in range(1,6)})
# CAMAZOTZ: death bat of Xibalba: great ears, leaf nose, wings on his back, a sacrificial flint in his fist
BAT,BAT2,HIDE,FLINT=(58,44,58),(96,68,76),(128,52,58),(226,206,160)
A=limbs(2.5,mon,1.0,lambda c:lathe([(0,.7,1.3,0,-.3),(.6,.7,1.2,0,-.25),(.6,.5,.7,0),(3.2,.75,.95,0)],c,0,True))
A+=[("loincloth","body",lathe([(2.4,1.8,1.4,0),(4.6,1.75,1.3,0)])),("loin_flap","body",plate([(-.8,4.6),(.8,4.6),(.6,1.6),(0,1.0),(-.6,1.6)],-1.8,-1.4)),("belt","body",lathe([(4.2,2.0,1.5,0),(4.9,2.0,1.5,0)])),("torso","body",lathe([(4.8,1.5,1.2,0),(6.8,2.05,1.55,0),(8.0,1.75,1.3,0)],0,0,True)),
 ("ruff","body",lathe([(6.9,2.3,1.8,0),(7.7,2.45,1.95,0),(8.5,1.5,1.35,0)],0,0,True)),("bones","body",plate([(-1.2,7.0),(1.2,7.0),(.8,6.0),(-.8,6.0)],-2.0,-1.6)),
 ("head","head",lathe([(8.1,1.35,1.35,0,-.1),(10.2,1.55,1.5,0,0),(11.1,1.1,1.1,0,.1)],0,0,True)),("snout","head",zlathe([(-2.5,9.0,.6,.5,0),(-1.4,9.1,.9,.75,0)])),("nose_leaf","head",plate([(-.5,9.2),(.5,9.2),(.35,10.4),(0,11.2),(-.35,10.4)],-2.55,-2.2)),
 ("eye_right","head",plate([(.55,9.8),(1.2,10.0),(1.15,10.45),(.55,10.3)],-1.75,-1.4)),("eye_left","head",plate([(-.55,9.8),(-1.2,10.0),(-1.15,10.45),(-.55,10.3)],-1.75,-1.4)),("fang_right","head",plate([(.2,8.7),(.55,8.7),(.38,8.0)],-2.4,-2.1)),("fang_left","head",plate([(-.2,8.7),(-.55,8.7),(-.38,8.0)],-2.4,-2.1)),
 ("ear_right","head",slab([(.5,10.6),(1.7,10.0),(2.9,12.6),(2.7,14.6),(1.5,13.0)],"z",[(-.35,1),(.25,1)])),("ear_left","head",slab([(-.5,10.6),(-1.7,10.0),(-2.9,12.6),(-2.7,14.6),(-1.5,13.0)],"z",[(-.35,1),(.25,1)])),
 ("inner_right","head",plate([(.9,11.0),(1.6,10.8),(2.45,12.7),(2.35,13.7),(1.6,12.6)],-.5,-.3)),("inner_left","head",plate([(-.9,11.0),(-1.6,10.8),(-2.45,12.7),(-2.35,13.7),(-1.6,12.6)],-.5,-.3)),
 ("flint","weapon",plate([(2.2,4.6),(3.2,4.6),(3.6,7.0),(2.9,9.6),(2.0,7.2)],-1.4,-1.0)),("grip","weapon",rod([(2.7,2.9,-1.2,.32),(2.7,4.8,-1.2,.32)])),("grip_band","weapon",lathe([(4.3,.5,.5,0),(4.9,.5,.5,0)],2.7,-1.2,True))]
for s,k in((1,"right"),(-1,"left")):
    A+=[(f"wing_{k}_skin",f"wing_{k}",plate([(s*x,y) for x,y in((.9,7.4),(3.0,10.4),(7.2,9.8),(8.0,6.0),(6.2,6.9),(5.0,4.2),(3.7,5.7),(2.2,3.2),(1.0,4.8))],1.45,1.7)),(f"wing_{k}_bone",f"wing_{k}",rod([(s*.9,7.2,1.6,.34),(s*3.0,10.5,1.6,.3),(s*7.3,9.9,1.6,.2)])),
        (f"wing_{k}_claw",f"wing_{k}",rod([(s*3.0,10.4,1.6,.26),(s*3.1,11.7,1.3,.08)]))]
G=person("camazotz",hip=3.0,wst=4.8,sh=7.6,neck=8.1,ax=2.5,lx=1.0,wy=4.0,wz=-1.2,extra={"wing_right":("body",(.9,7.2,1.5)),"wing_left":("body",(-.9,7.2,1.5))})
U["camazotz"]=(G,A);ALIAS["camazotz"]="supplicant";ar=[(4.6,BAT2),(5.6,GOLD),(99,BAT)]
COL["camazotz"]=dict(arm_right=ar,arm_left=ar,leg_right=[(.6,BAT2),(1.3,GOLD),(99,BAT)],leg_left=[(.6,BAT2),(1.3,GOLD),(99,BAT)],loincloth=JADE,loin_flap=[(2.2,GOLD),(99,HIDE)],belt=GOLD,torso=BAT,ruff=BAT2,bones=BONE2,head=BAT,snout=BAT2,nose_leaf=HIDE,eye_right=(255,196,72),eye_left=(255,196,72),fang_right=BONE2,fang_left=BONE2,ear_right=BAT,ear_left=BAT,inner_right=HIDE,inner_left=HIDE,flint=FLINT,grip=WOOD,grip_band=RED,
 **{f"wing_{k}_{p}":c for k in("right","left") for p,c in(("skin",HIDE),("bone",BAT),("claw",BONE2))})
# HYACINTHUS: Spartan prince, short violet chiton, curls, wreath of his own flowers, bronze discus
HY,HY2=(112,96,196),(164,148,232)
A=limbs(2.55,slim,.98,lambda c:shin(c))
A+=[("chiton","body",lathe([(2.5,2.25,1.65,0),(4.9,1.7,1.25,0)],0,0,True)),("belt","body",lathe([(4.6,1.95,1.45,0),(5.2,1.95,1.45,0)])),("torso","body",lathe([(5.0,1.6,1.2,0),(7.1,1.95,1.4,0),(8.1,1.5,1.1,0)],0,0,True)),("strap","body",plate([(-1.7,8.1),(-.6,8.2),(1.6,5.3),(.6,5.2)],-1.6,-1.3)),
 ("scarf","body",plate([(-2.0,8.2),(-.6,8.2),(-.8,5.0),(-1.5,3.4),(-2.4,4.4)],1.25,1.7)),("head","head",head(8.0,2.9,1.38,1.38)),("hair","head",lathe([(8.9,1.65,1.05,0,.7),(10.3,1.75,1.8,0,.1),(11.6,1.5,1.5,0,.05),(12.0,.9,.9,0,.05)],0,0,True)),("curl_1","head",lathe([(10.3,.45,.4,0),(11.2,.45,.4,0)],1.0,-1.6,True)),("curl_2","head",lathe([(10.5,.45,.4,0),(11.4,.45,.4,0)],-.3,-1.65,True)),("curl_3","head",lathe([(8.2,.45,.45,0),(9.2,.45,.45,0)],-1.5,1.0,True)),("curl_4","head",lathe([(8.2,.45,.45,0),(9.2,.45,.45,0)],1.5,1.0,True)),
 ("discus","weapon",disc(xlathe,[(2.75,.7),(2.95,1.9),(3.15,1.9),(3.35,.7)],4.1,-.6)),("discus_hub","weapon",disc(xlathe,[(2.65,.5),(3.45,.5)],4.1,-.6))]
for i,(x,z) in enumerate(((1.5,-1.3),(-1.4,-1.35),(1.9,.2),(-1.9,.2),(1.2,1.7),(-1.2,1.7),(.4,-1.9))):A.append((f"petal_{i+1}","head",lathe([(11.0,.42,.42,0),(11.7,.5,.5,0),(12.0,.2,.2,0)],x,z,True)))
U["hyacinthus"]=(person("hyacinthus",hip=3.2,wst=4.8,sh=7.6,neck=8.0,ax=2.55,lx=.98,wy=4.6,wz=-.6),A);ALIAS["hyacinthus"]="supplicant"
hl=[(5.3,SKIN),(6.0,WOOD),(99,SKIN)]
COL["hyacinthus"]=dict(arm_right=hl,arm_left=hl,leg_right=[(1.6,WOOD),(99,SKIN)],leg_left=[(1.6,WOOD),(99,SKIN)],chiton=[(3.0,GOLD),(99,HY)],belt=GOLD,torso=[(7.0,HY),(99,SKIN)],strap=HY,scarf=HY2,head=SKIN,hair=(70,44,36),curl_1=(70,44,36),curl_2=(70,44,36),curl_3=(70,44,36),curl_4=(70,44,36),discus=[(99,(214,164,84))],discus_hub=(150,104,60),**{f"petal_{i}":(HY if i%2 else HY2) for i in range(1,8)})
# reused as they are
for n in("poseidon","siren"):U[n]=S.U[n];COL[n]=P.COL[n]

# ---------- animations ----------
base_clips=anim2.clips
def snake_clips():
    A={}
    for c,T,s in(("idle",2.6,1),("walk",.9,2.2)):
        w=c=="walk"
        A[c]=(T,1,{"body":{"rx":wave(T,-7 if w else 0,1.5),"ry":wave(T,0,4*s),"rz":wave(T,0,2*s,.2)},"head":{"rx":wave(T,5 if w else 1,1.5,.2),"ry":wave(T,0,-3*s,.05)},"snakes":{"rx":wave(T,0,6,.1),"rz":wave(T,0,5,.35)},
          "arm_right":{"rx":wave(T,12,6*s,.1),"rz":wave(T,8,3)},"arm_left":{"rx":wave(T,12,6*s,.6),"rz":wave(T,-8,3)},"coil":{"ry":wave(T,0,6*s,.1)},"tail":{"ry":wave(T,0,10*s,.3)},"tail_mid":{"ry":wave(T,0,14*s,.5)},"tail_tip":{"ry":wave(T,0,17*s,.7)}})
    T=.5;k=lambda a,b,d:L((0,a),(.1,b),(.2,d),(.3,d*.9),(T,a))
    A["attack"]=(T,0,{"body":{"rx":k(0,6,-12),"ry":k(0,-8,8)},"head":{"rx":k(0,-6,10)},"snakes":{"rx":k(0,14,-22)},"arm_right":{"rx":k(12,40,95)},"arm_left":{"rx":k(12,30,80)}})
    A["work"]=(1.2,1,{"arm_right":{"rx":wave(1.2,100,8)},"arm_left":{"rx":wave(1.2,100,8,.5)},"snakes":{"rx":wave(1.2,-10,12)}})
    A["die"]=(1.2,0,{"body":{"rx":L((0,0),(.15,10),(.6,-78),(.7,-70),(.8,-78),(1.2,-78))},"head":{"rx":L((0,0),(.6,-14),(1.2,0))},"arm_right":{"rx":L((0,0),(.3,70),(.6,120),(1.2,100))},"arm_left":{"rx":L((0,0),(.3,60),(.6,110),(1.2,90))},"snakes":{"rx":L((0,0),(.6,20),(1.2,10))},"tail_tip":{"ry":L((0,0),(.4,30),(.8,-12),(1.2,0))}})
    return A
SPECIAL={"medusa":snake_clips}
def tailed(A,T2={"idle":(2.4,7),"walk":(.8,14)}):
    for c,(T,lp,tr) in A.items():
        s=6 if c not in T2 else T2[c][1];tr["tail"]={"ry":wave(T,0,s)};tr["tail_tip"]={"ry":wave(T,0,s*1.3,.2)}
    return A
def pick(n,G):
    if n in SPECIAL:return SPECIAL[n]()
    A=(P.ZC if ALIAS.get(n,n) in("zeus","hoplite","archer","oracle","cyclops","supplicant") else base_clips)(ALIAS.get(n,n),G)
    return tailed(A) if "tail" in G and n=="hun_batz" else A

# ---------- the clips only this game has: a livelier stance, a habit, a jump, a cast and a melee for each fighter ----------
LEFTY=("atalanta","siren","hou_yi")          # these hold their weapon in the left hand
def blend(T,**tr):return{g.rstrip("_"):{a:(L(*v) if isinstance(v,list) else v) for a,v in t.items()} for g,t in tr.items()}
def steady(n,G,T,tr,want=None):    # keep the weapon upright (or at `want`) however the arm and chest turn
    if "weapon" in G:
        arm="arm_left" if n in LEFTY else"arm_right"
        tr.setdefault("weapon",{})["rx"]=anim2.minus(want or anim2.flat(T,0),*(tr[g]["rx"] for g in(arm,"body") if "rx" in tr.get(g,{})))
    return{g:t for g,t in tr.items() if g in G or g=="root"}
BIG=("hades","zeus","poseidon","polyphemus","thor","hephaestus","horus","ra","heimdall")
def stance(n,G):   # breath, weight moving from foot to foot, eyes wandering
    T=3.6 if n in BIG else 3.2;k={"polyphemus":1.3,"hun_batz":1.5,"persephone":1.2,"siren":1.4,"ah_puch":1.2,"camazotz":1.4}.get(n,1.0);w=n in LEFTY
    t={"body":{"rx":wave(T,-2,1.6*k,0,2),"rz":wave(T,0,1.8*k,.25),"ry":wave(T,0,2.6*k,.3)},"head":{"rx":wave(T,2,-1.8*k,.1,2),"ry":wave(T,0,5*k,.45),"rz":wave(T,0,-1.6*k,.3)},
       "arm_right":{"rx":wave(T,4,3.4*k,.12,2),"rz":wave(T,3 if w else 1.5,1.5,.3)},"arm_left":{"rx":wave(T,4,3.4*k,.2,2),"rz":wave(T,-3 if not w else -1.5,-1.8,.35)},
       "leg_right":{"rx":wave(T,2,.8,.25)},"leg_left":{"rx":wave(T,-2,-.8,.25)},"root":{"py":C2([(0,0),(T/4,-.12),(T/2,0),(3*T/4,-.12),(T,0)])}}
    if n=="hun_batz":t["tail"]={"ry":wave(T,0,16,.1),"rx":wave(T,0,5,.3,2)};t["tail_tip"]={"ry":wave(T,0,24,.25)}
    return T,1,steady(n,G,T,t)
def C2(k):return anim2.C(k)
def habit(n,G):
    """something each one does when nothing is happening"""
    a,b={
     "hades":(2.6,dict(arm_right={"rx":[(0,0),(.5,26),(.72,26),(.86,4),(1.0,10),(1.2,6),(2.6,0)]},body={"rx":[(0,0),(.5,3),(.88,-6),(1.3,-4),(2.6,0)],"ry":[(0,0),(1.4,-7),(2.0,-7),(2.6,0)]},head={"rx":[(0,0),(.9,-9),(1.3,6),(2.0,6),(2.6,0)],"ry":[(0,0),(1.3,14),(2.0,14),(2.6,0)]},arm_left={"rx":[(0,0),(1.2,30),(2.0,30),(2.6,0)]},root={"py":[(0,0),(.88,-.25),(1.2,0),(2.6,0)]})),
     "poseidon":(2.6,dict(arm_right={"rx":[(0,0),(.6,70),(1.5,74),(2.1,20),(2.6,0)]},body={"rx":[(0,0),(.7,6),(1.5,7),(2.6,0)]},head={"rx":[(0,0),(.7,12),(1.5,12),(2.6,0)],"ry":[(0,0),(.9,-12),(1.5,10),(2.6,0)]},arm_left={"rx":[(0,0),(.7,-14),(1.5,-14),(2.6,0)],"rz":[(0,0),(.7,-22),(1.5,-22),(2.6,0)]})),
     "zeus":(2.8,dict(arm_right={"rx":[(0,0),(.6,96),(1.9,92),(2.8,0)],"ry":[(0,0),(.9,20),(1.3,-16),(1.8,14),(2.8,0)]},body={"rx":[(0,0),(.7,4),(2,3),(2.8,0)],"ry":[(0,0),(.8,-6),(1.8,6),(2.8,0)]},head={"rx":[(0,0),(.7,8),(1.9,8),(2.8,0)],"ry":[(0,0),(.7,-16),(1.9,-16),(2.8,0)]},arm_left={"rx":[(0,0),(.8,34),(1.9,34),(2.8,0)]})),
     "achilles":(2.4,dict(arm_left={"rx":[(0,0),(.4,62),(.7,62),(.95,48),(1.2,62),(1.4,48),(1.6,60),(2.4,0)]},arm_right={"rx":[(0,0),(.4,22),(.72,36),(.95,46),(1.1,32),(1.36,46),(1.6,30),(2.4,0)],"rz":[(0,0),(.5,-14),(1.5,-14),(2.4,0)]},body={"rx":[(0,0),(.95,-6),(1.15,-2),(1.4,-6),(2.4,0)]},head={"rx":[(0,0),(.6,8),(1.6,8),(2.4,0)],"rz":[(0,0),(1.7,9),(2.0,-9),(2.4,0)]})),
     "polyphemus":(3.2,dict(arm_right={"rx":[(0,0),(.7,60),(1.0,128),(2.2,132),(3.2,0)]},arm_left={"rx":[(0,0),(1.0,140),(1.4,146),(2.0,150),(3.2,0)],"rz":[(0,0),(1.1,-24),(2.0,-28),(3.2,0)]},body={"rx":[(0,0),(1.1,12),(2.1,15),(2.6,-5),(3.2,0)]},head={"rx":[(0,0),(1.1,22),(2.1,26),(2.6,-6),(3.2,0)]})),
     "hyacinthus":(2.2,dict(arm_right={"rx":[(0,0),(.35,24),(.6,104),(.85,96),(1.1,104),(1.4,96),(2.2,0)],"ry":[(0,0),(.6,0),(.85,28),(1.1,-24),(1.4,14),(2.2,0)]},body={"rx":[(0,0),(.6,4),(2.2,0)],"ry":[(0,0),(.7,9),(1.4,6),(2.2,0)]},head={"rx":[(0,0),(.6,8),(1.4,10),(2.2,0)],"rz":[(0,0),(.8,-9),(1.4,-9),(2.2,0)]},arm_left={"rx":[(0,0),(.6,-16),(1.4,-16),(2.2,0)],"rz":[(0,0),(.6,-18),(1.4,-18),(2.2,0)]})),
     "hun_batz":(2.4,dict(arm_left={"rx":[(0,0),(.4,166),(.6,158),(.75,170),(.9,158),(1.05,170),(1.2,158),(1.35,168),(2.0,10),(2.4,0)],"rz":[(0,0),(.4,18),(1.35,18),(2.4,0)]},head={"rz":[(0,0),(.4,-16),(1.4,-16),(2.4,0)],"ry":[(0,0),(1.5,0),(1.7,24),(2.0,24),(2.4,0)],"rx":[(0,0),(.5,-6),(1.4,-6),(2.4,0)]},body={"rx":[(0,0),(.5,-8),(1.4,-8),(2.4,0)],"rz":[(0,0),(.5,-6),(1.4,-6),(2.4,0)]},tail={"ry":[(0,0),(.5,34),(1.1,-30),(1.7,30),(2.4,0)]},tail_tip={"ry":[(0,0),(.6,44),(1.2,-40),(1.8,40),(2.4,0)]},root={"py":[(0,0),(.5,-.35),(1.4,-.35),(2.4,0)]})),
     "camazotz":(2.6,dict(arm_right={"rx":[(0,0),(.5,92),(.75,84),(1.0,94),(1.25,84),(1.5,92),(2.6,0)],"rz":[(0,0),(.5,-20),(1.5,-20),(2.6,0)]},arm_left={"rx":[(0,0),(1.6,0),(1.9,40),(2.6,0)]},head={"rz":[(0,0),(.6,16),(1.4,16),(1.8,-18),(2.1,-18),(2.6,0)],"rx":[(0,0),(.6,-8),(1.4,-8),(2.6,0)],"ry":[(0,0),(1.7,0),(1.9,26),(2.1,26),(2.6,0)]},body={"rx":[(0,0),(.6,-6),(1.5,-6),(2.6,0)]},root={"py":[(0,0),(.6,-.3),(1.5,-.3),(2.6,0)]})),
     "atalanta":(2.6,dict(arm_right={"rx":[(0,0),(.5,146),(1.7,146),(2.6,0)],"rz":[(0,0),(.5,-22),(1.7,-22),(2.6,0)]},head={"ry":[(0,0),(.6,24),(1.1,24),(1.6,-26),(2.0,-20),(2.6,0)],"rx":[(0,0),(.6,4),(1.7,4),(2.6,0)]},body={"ry":[(0,0),(.7,8),(1.7,-9),(2.6,0)],"rx":[(0,0),(.6,-5),(1.7,-5),(2.6,0)]},arm_left={"rx":[(0,0),(.6,-10),(2.0,-10),(2.6,0)]},root={"py":[(0,0),(.6,-.2),(1.8,-.2),(2.6,0)]})),
     "medusa":(2.4,dict(body={"rx":[(0,0),(.6,8),(1.0,-14),(1.7,-12),(2.4,0)],"ry":[(0,0),(.9,-10),(1.7,14),(2.4,0)]},head={"rz":[(0,0),(1.0,14),(1.7,-12),(2.4,0)],"rx":[(0,0),(1.0,10),(1.7,10),(2.4,0)]},snakes={"rx":[(0,0),(.5,-14),(.95,24),(1.1,12),(1.25,24),(1.4,12),(1.7,18),(2.4,0)],"rz":[(0,0),(.8,16),(1.5,-16),(2.4,0)]},arm_right={"rx":[(0,12),(1.0,52),(1.7,46),(2.4,12)]},arm_left={"rx":[(0,12),(1.0,40),(1.7,50),(2.4,12)]},tail_tip={"ry":[(0,0),(.4,34),(.7,-30),(1.0,34),(1.3,-30),(1.6,30),(2.4,0)]})),
     "persephone":(2.8,dict(arm_right={"rx":[(0,0),(.7,58),(1.9,60),(2.8,0)],"rz":[(0,0),(.7,-12),(1.9,-12),(2.8,0)]},head={"rx":[(0,0),(.8,-16),(1.4,-18),(1.9,8),(2.3,8),(2.8,0)],"ry":[(0,0),(.8,-14),(1.5,-14),(2.8,0)]},body={"rx":[(0,0),(.8,-7),(1.4,-8),(1.9,4),(2.8,0)],"rz":[(0,0),(.9,3),(1.9,-3),(2.8,0)]},arm_left={"rx":[(0,0),(.8,64),(1.6,64),(2.8,0)],"rz":[(0,0),(.8,14),(1.6,14),(2.8,0)]})),
     "ah_puch":(2.4,dict(arm_right={"rx":[(0,0),(.4,34),(.55,20),(.7,36),(.85,20),(1.0,36),(1.15,20),(1.3,32),(2.4,0)]},head={"rz":[(0,0),(.5,18),(1.2,18),(1.45,-20),(1.9,-18),(2.4,0)],"ry":[(0,0),(1.4,-14),(1.9,-14),(2.4,0)]},body={"rx":[(0,0),(.5,-7),(1.3,-5),(2.4,0)],"rz":[(0,0),(.5,4),(1.4,-5),(2.4,0)]},arm_left={"rx":[(0,0),(.5,40),(1.4,30),(2.4,0)],"rz":[(0,0),(.5,-34),(1.4,-20),(2.4,0)]})),
     "pythia":(2.8,dict(arm_right={"rx":[(0,0),(.8,46),(1.9,50),(2.8,0)]},arm_left={"rx":[(0,0),(.8,78),(1.2,88),(1.6,76),(2.0,86),(2.8,0)],"rz":[(0,0),(.8,12),(1.4,-12),(2.0,12),(2.8,0)]},body={"rx":[(0,0),(.8,7),(1.9,9),(2.8,0)],"rz":[(0,0),(.9,-5),(1.7,5),(2.8,0)]},head={"rx":[(0,0),(.9,18),(1.9,20),(2.8,0)],"rz":[(0,0),(.9,8),(1.8,-8),(2.8,0)]})),
     "siren":(2.6,dict(arm_left={"rx":[(0,0),(.5,40),(2.0,42),(2.6,0)]},arm_right={"rx":[(0,0),(.5,64),(.8,48),(1.0,66),(1.25,48),(1.5,66),(1.8,50),(2.6,0)],"rz":[(0,0),(.5,-26),(1.8,-26),(2.6,0)]},body={"rz":[(0,0),(.7,6),(1.4,-6),(2.0,5),(2.6,0)],"ry":[(0,0),(.8,6),(1.5,-6),(2.6,0)]},head={"rz":[(0,0),(.7,-12),(1.4,12),(2.0,-8),(2.6,0)],"rx":[(0,0),(.6,8),(2.0,10),(2.6,0)]})),
    }.get(n) or MORE_HABITS[n]
    t=blend(a,**b);w=None
    if n=="zeus":w=C2([(0,0),(.6,-50),(1.9,-46),(a,0)])
    if n=="polyphemus":w=C2([(0,0),(1.0,60),(2.2,64),(a,0)])
    if n=="hyacinthus":w=C2([(0,0),(.6,-80),(1.4,-76),(a,0)])
    return a,0,steady(n,G,a,t,w)
def leap(n,G):   # held while in the air
    T=.8;t=blend(T,body={"rx":wave(T,-7,1.5)},head={"rx":wave(T,6,-1.5)},arm_right={"rx":wave(T,26,4),"rz":wave(T,12,3)},arm_left={"rx":wave(T,-18,5,.2),"rz":wave(T,-26,-4)},leg_right={"rx":wave(T,34,3)},leg_left={"rx":wave(T,-26,3,.3)},
        snakes={"rx":wave(T,-18,6)},tail={"rx":wave(T,-20,6)},tail_mid={"ry":wave(T,0,16)},coil={"rx":wave(T,8,2)})
    if n=="hun_batz":t["tail"]={"rx":wave(T,24,8)}
    return T,1,steady(n,G,T,t)
def cast(n,G):   # the free hand throws the ability out
    T=.65;f,h=("arm_right","arm_left") if n in LEFTY else("arm_left","arm_right");s=-1 if n in LEFTY else 1
    t=blend(T,**{f:{"rx":[(0,0),(.08,-22),(.2,104),(.34,98),(T,0)],"rz":[(0,0),(.2,s*8),(.34,s*8),(T,0)]},h:{"rx":[(0,0),(.2,-20),(.36,-16),(T,0)]},"body":{"rx":[(0,0),(.08,5),(.2,-12),(.34,-9),(T,0)],"ry":[(0,0),(.08,s*12),(.2,-s*20),(.34,-s*16),(T,0)]},"head":{"rx":[(0,0),(.2,10),(.34,8),(T,0)],"ry":[(0,0),(.08,-s*10),(.2,s*17),(.34,s*13),(T,0)]},"snakes":{"rx":[(0,0),(.08,14),(.2,-20),(T,0)]},"tail":{"ry":[(0,0),(.2,26),(T,0)]}})
    return T,0,steady(n,G,T,t)
def jab(n,G):
    """quick melee: lands at .14 s of .55"""
    T=.55;hold,free=("arm_left","arm_right") if n in LEFTY else("arm_right","arm_left");s=-1 if n in LEFTY else 1;w=None
    step=dict(leg_right={"rx":[(0,0),(.14,s*-16),(.26,s*-14),(T,0)]},leg_left={"rx":[(0,0),(.14,s*16),(.26,s*14),(T,0)]},root={"py":[(0,0),(.14,-.35),(.26,-.3),(T,0)]})
    if n in("achilles","polyphemus","zeus","patroclus","horus","hou_yi"):   # shield, fist or shoulder from the free side
        t=blend(T,arm_left={"rx":[(0,0),(.06,-36),(.14,98),(.24,90),(T,0)],"rz":[(0,0),(.06,-14),(.14,10),(.26,8),(T,0)]},arm_right={"rx":[(0,0),(.14,-28),(.28,-22),(T,0)]},body={"rx":[(0,0),(.06,4),(.14,-15),(.26,-11),(T,0)],"ry":[(0,0),(.06,20),(.14,-34),(.26,-28),(T,0)]},head={"rx":[(0,0),(.14,10),(.26,8),(T,0)],"ry":[(0,0),(.06,-16),(.14,28),(.26,23),(T,0)]},**step)
    elif n=="medusa":   # every snake at once
        t=blend(T,body={"rx":[(0,0),(.06,16),(.14,-36),(.25,-30),(T,0)]},head={"rx":[(0,0),(.06,10),(.14,14),(.25,10),(T,0)]},snakes={"rx":[(0,0),(.06,30),(.14,-58),(.25,-46),(T,0)]},arm_right={"rx":[(0,12),(.14,-40),(.28,-30),(T,12)]},arm_left={"rx":[(0,12),(.14,-40),(.28,-30),(T,12)]},root={"rx":[(0,0),(.14,-5),(.26,-4),(T,0)]})
    elif n=="hun_batz":   # a whirl of the tail
        t=blend(T,root={"ry":[(0,0),(.05,-18),(.3,330),(.4,362),(T,360)],"py":[(0,0),(.14,-.5),(.3,-.3),(T,0)]},body={"rx":[(0,0),(.14,-16),(.3,-12),(T,0)]},head={"rx":[(0,0),(.14,12),(T,0)]},arm_right={"rx":[(0,0),(.14,30),(.3,24),(T,0)],"rz":[(0,0),(.14,46),(.3,40),(T,0)]},arm_left={"rx":[(0,0),(.14,30),(.3,24),(T,0)],"rz":[(0,0),(.14,-46),(.3,-40),(T,0)]},tail={"rx":[(0,0),(.12,-22),(.3,-18),(T,0)]},tail_tip={"rx":[(0,0),(.12,-34),(.3,-28),(T,0)]})
    else:   # what they hold, swept across
        t=blend(T,**{hold:{"rx":[(0,0),(.06,52),(.14,78),(.24,70),(T,0)],"ry":[(0,0),(.06,-s*52),(.14,s*30),(.24,s*46),(T,0)]},free:{"rx":[(0,0),(.14,-26),(.28,-20),(T,0)],"rz":[(0,0),(.14,-s*22),(.28,-s*18),(T,0)]},"body":{"rx":[(0,0),(.06,3),(.14,-12),(.26,-9),(T,0)],"ry":[(0,0),(.06,-s*24),(.14,s*22),(.24,s*32),(T,0)]},"head":{"rx":[(0,0),(.14,9),(.26,7),(T,0)],"ry":[(0,0),(.06,s*20),(.14,-s*18),(.24,-s*26),(T,0)]}},**step)
        w=C2([(0,0),(.06,-30),(.14,-78),(.24,-72),(T,0)])
    return T,0,steady(n,G,T,t,w)
def winged(A):   # folded on the back, spread and beating in the air
    for c,(T,lp,tr) in A.items():
        for s,k in((1,"right"),(-1,"left")):
            if c=="jump":t={"ry":wave(T,s*-8,s*10,.1),"rz":wave(T,s*12,s*34)}
            elif c in("cast","melee","attack"):t={"ry":L((0,s*-62),(T*.28,s*-6),(T*.5,s*-12),(T,s*-62)),"rz":L((0,s*-14),(T*.28,s*24),(T,s*-14))}
            elif c=="habit":t={"ry":L((0,s*-62),(1.7,s*-62),(1.95,s*-4),(2.15,s*-10),(T,s*-62)),"rz":L((0,s*-14),(1.7,s*-14),(1.95,s*22),(T,s*-14))}
            else:t={"ry":wave(T,s*-62,s*(9 if c=="walk" else 4),.1),"rz":wave(T,s*-14,s*(6 if c=="walk" else 3))}
            tr["wing_"+k]=t
    if "jump" in A:T,lp,tr=A["jump"];tr["root"]={"py":wave(T,0,-.5)}
    return A
MORE_HABITS={}
LOOSE=("khepri","freya","chang_e","ne_zha","arachne","charon","set","sun_wukong","quetzalcoatl")
def trailing(A,G):   # cloaks, ribbons, tails, a spider's body and a small boat follow the rest
    for c,(T,lp,tr) in A.items():
        s=2.2 if c in("walk","jump") else 1
        tr["ribbon"]={"rz":wave(T,0,3*s,.2),"rx":wave(T,4*s,3*s,.35)};tr["boat"]={"rz":wave(T,0,2.5*s,.1),"rx":wave(T,2 if c=="walk" else 0,1.8*s,.3)};tr["abdomen"]={"rx":wave(T,3,3.5*s,.25),"ry":wave(T,0,5*s,.1)}
        tr["tail"]={"ry":wave(T,0,8*s)};tr["tail_tip"]={"ry":wave(T,0,11*s,.2)}
        for k,g in((1,"right"),(-1,"left")):tr["wing_"+g]={"rz":wave(T,k*(26 if c=="jump" else 3),k*3*s,.2),"rx":wave(T,34 if c=="jump" else 7*s,4*s,.3),"ry":wave(T,k*(-10 if c=="jump" else 0),0)}
        if c=="walk":tr["wing_right"]["rx"]=tr["wing_left"]["rx"]=wave(T,16,5,.3)
        for g in("ribbon","boat","abdomen","tail","tail_tip","wing_right","wing_left"):
            if g not in G or now[0]=="quetzalcoatl" and "wing" in g:tr.pop(g,None)
    return A
def full(n,G):
    A=pick(n,G);me=now[0]
    if me!="medusa":A["idle"]=stance(me,G)
    A.update(habit=habit(me,G),jump=leap(me,G),cast=cast(me,G),melee=jab(me,G))
    if me in("camazotz","horus","quetzalcoatl"):winged(A)
    if me in LOOSE:trailing(A,G)
    return A
now=[""]
anim2.clips=full
def grit(path):   # clumps one shade up or down, so flat colours read as pixel art
    b=json.load(open(path));t=b["textures"][0];im=Image.open(io.BytesIO(base64.b64decode(t["source"].split(",")[1]))).convert("RGBA");px=im.load();r=random.Random(path.split("/")[-1])
    f=[[r.random() for _ in range(im.width+2)] for _ in range(im.height+2)]
    for y in range(im.height):
        for x in range(im.width):
            c=px[x,y]
            if c[3]==0 or c[:3]==INK:continue
            v=(f[y][x]*2+f[y+1][x]+f[y][x+1]+f[y+1][x+1])/5;k=1.07 if v>.62 else .92 if v<.36 else 1
            px[x,y]=tuple(min(255,round(a*k)) for a in c[:3])+(255,)
    q=io.BytesIO();im.save(q,"PNG");t["source"]="data:image/png;base64,"+base64.b64encode(q.getvalue()).decode();json.dump(b,open(path,"w"),separators=(",",":"))
import units_more   # fills the tables above
import rich,gear    # their builds, bespoke gear and painted pixels
if __name__=="__main__":
    here=os.path.dirname(os.path.abspath(__file__));out=here+"/../../art/models";bb=here+"/bbmodel";os.makedirs(bb,exist_ok=True);conv.RATE=60.
    P.COL.update(COL);S.U.update(U)
    tops={}
    for n in sys.argv[1:] or U:
        now[0]=n;p=f"{bb}/{n}.bbmodel";tops[n]=rich.make(n,U,COL,p);conv.conv(p,f"{out}/{n}.glb")
    f=here+"/../../scripts/heroes.gd";t=open(f).read()   # the game scales a fighter by the top of the skull, so crests and crowns stand clear of it
    for n,(top,eye) in tops.items():
        i=t.index('\t"%s": {'%n);j=t.index('"top": ',i);k=t.index(",\n",j);t=t[:j]+'"top": %s, "eye": %s'%(top,eye)+t[k:]
    open(f,"w").write(t)
