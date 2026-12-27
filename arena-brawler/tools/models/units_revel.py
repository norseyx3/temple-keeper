# The box models of champions 72 to 81: seven Greeks, a god from the Nile, Gilgamesh and Enkidu, and Asushunamir.
# Run: python3 units_revel.py [name ...]  -> box/<name>.glb, then sculpt.py turns those into the smooth ones in art/models
import sys,os,math
import units_camelot as Q
from units_camelot import *
from units_camelot import np_,plated
OLIVE,TAWNY,CLAYS,BRONZES,LOCKS=(226,178,140),(206,150,110),(196,120,84),(214,150,92),(52,38,44)
MARB,INKY=(252,248,240),(40,34,52)
curl=lambda nm,pts,c,r=.55:[(f"{nm}_{i+1}","head",puff(x,y,z,r*k,r*k),c) for i,(x,y,z,k) in enumerate(pts)]
CROWNC=[(-1.45,10.6,-.75,1),(-.85,11.05,-1.15,1),(0,11.2,-1.3,1.05),(.85,11.05,-1.15,1),(1.45,10.6,-.75,1),(-1.65,10.0,.2,1),(1.65,10.0,.2,1),(-1.2,11.4,-.1,1.15),(0,11.8,-.3,1.2),(1.2,11.4,-.1,1.15),(-.6,11.7,.8,1.15),(.7,11.7,.8,1.15),(0,10.9,1.5,1.3),(-1.2,10.4,1.1,1.2),(1.2,10.4,1.1,1.2),(0,9.6,1.45,1.2)]
def arms(ax,rows,f=limb):return pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",f(s*ax),rows)])
def legs(lx,w,top,rows):return pair(lambda s,k:[(f"leg_{k}",f"leg_{k}",shin(s*lx,w,top),rows)])
def grapes(nm,g,x,y,z,c,r=.3):return[(f"{nm}_{i+1}",g,puff(x+a,y-b,z+d,r,r),c) for i,(a,b,d) in enumerate(((-.3,0,0),(.3,0,0),(0,.05,-.25),(-.17,.45,-.05),(.2,.45,-.05),(0,.9,0)))]

# DIONYSUS: soft and heavy-haired, ivy and grapes round his head, a leopard's skin across violet robes, a staff with a pine cone
VIO,VIOD,IVY,GRAPEC,LEOP=(150,78,196),(96,44,136),(94,160,70),(122,58,170),(240,190,104)
whole("dionysus",B.person("dionysus",hip=2.8,wst=5,sh=7.8,neck=8.2,ax=2.55,lx=.95,wy=4.8,wz=-1.1),
 arms(2.55,[(5.3,OLIVE),(6.1,KGOLD),(99,OLIVE)])+legs(.95,.9,2.9,[(.8,KGOLD),(99,OLIVE)])
 +[("robe","body",lathe([(.5,2.75,2.2,0),(1.8,2.4,1.95,0),(3.6,1.95,1.55,0),(5.2,1.6,1.25,0)],0,0,True),[(1.2,KGOLD),(99,VIO)]),("fold_1","body",plate([(-1.5,5.1),(.5,5.1),(1.5,1.0),(-.7,.7)],-2.3,-1.75),VIOD),("belt","body",lathe([(4.7,1.78,1.4,0),(5.3,1.78,1.4,0)]),IVY),
  ("torso","body",lathe([(5.2,1.5,1.15,0),(7.0,1.95,1.4,0),(8.1,1.45,1.05,0)],0,0,True),OLIVE),
  ("pelt","body",rod([(1.5,8.0,.3,.5),(1.15,7.75,-.95,.62),(.1,6.75,-1.45,.68),(-1.0,5.75,-1.3,.6),(-1.6,5.2,-.4,.4)]),LEOP),("pelt_flap","body",plate([(-1.9,5.3),(-.5,5.3),(-.4,3.8),(-1.1,2.3),(-2.1,3.6)],-1.95,-1.6),LEOP),("pelt_paw","body",rod([(1.3,7.9,-.9,.4),(1.75,7.0,-1.35,.32),(1.8,6.3,-1.45,.24)]),LEOP)]
 +[(f"spot_{i+1}","body",puff(x,y,z,.2,.2),(110,64,40)) for i,(x,y,z) in enumerate(((.95,7.75,-1.6),(.35,6.75,-2.05),(-.1,7.1,-1.95),(-.65,5.95,-1.95),(-.95,4.7,-2.0),(-1.55,4.2,-2.0),(-1.1,3.3,-2.0),(1.75,6.95,-1.65)))]
 +[("cape","body",lathe([(.8,2.5,.8,0,1.6),(4.4,2.1,.6,0,1.55),(7.7,1.75,.45,0,1.2)],0,0,True),[(1.4,KGOLD),(99,VIOD)]),
  ("head","head",head(8.2,2.8,1.34,1.36),OLIVE)]+cap(LOCKS,8.4,11.4,1.64)
 +[("hair_long","head",lathe([(5.0,.6,.4,0,1.75),(6.6,1.6,.75,0,1.45),(8.6,1.9,.8,0,1.1),(10.4,1.5,.6,0,1.0)],0,0,True),LOCKS)]+[(f"lock_{k}_{i+1}","head",puff(s*x,y,z,r,r),LOCKS) for s,k in SIDES for i,(x,y,z,r) in enumerate(((1.6,9.4,-.75,.42),(1.72,8.6,-.85,.42),(1.65,7.8,-1.0,.38),(1.55,7.1,-1.15,.3)))]
 +[("wreath","head",lathe([(10.6,1.84,1.84,0,.05),(11.05,1.84,1.84,0,.05)]),IVY)]+[(f"ivy_leaf_{i+1}","head",petal(math.tau*i/10+.3,[(10.4,1.7,.3),(11.0,2.0,.62),(11.8,2.25,.4),(12.4,2.3,.06)]),IVY if i%2 else (126,190,84)) for i in range(10)]
 +grapes("grape_r","head",1.75,10.6,-1.1,GRAPEC)+grapes("grape_l","head",-1.75,10.6,-1.1,(176,96,220))
 +[("staff","weapon",rod([(2.55,0,-1.1,.2),(2.55,13.0,-1.1,.22)]),(196,160,96)),("cone_fir","weapon",lathe([(12.6,.45,.45,0),(13.3,1.0,1.0,0),(14.3,.9,.9,0),(15.4,.4,.4,0),(16.0,.08,.08,0)],2.55,-1.1,True),(176,112,60))]
 +[(f"leaf_{i+1}","weapon",petal(math.tau*i/6,[(12.3,.3,.2),(12.7,.9,.48),(13.0,1.5,.34),(13.0,2.0,.05)],2.55,-1.1),IVY) for i in range(6)]+[("ribbon","weapon",plate([(2.6,12.4),(3.1,12.3),(3.9,10.2),(3.4,8.6),(3.3,10.2)],-1.25,-1.0),VIO)],"oracle","chang_e")

# CAENEUS: polished bronze all over, a crest like a wave, a sea-green cloak, and the points that broke on him still lying in his belt
SEA,SEAD,SEAL=(40,176,190),(22,104,130),(176,240,240)
whole("caeneus",B.person("caeneus",hip=3.5,wst=5,sh=8.1,neck=8.5,ax=2.95,lx=1.12,wy=4.7,wz=-1.1),
 arms(2.95,[(5.3,BRONZES),(6.3,KGOLD),(99,BRONZES)])+legs(1.12,1.08,3.6,[(.7,(120,76,48)),(2.4,KGOLD),(99,BRONZES)])
 +[(f"pteryge_{i+1}","body",petal(math.tau*i/11,[(5.1,1.55,.44),(4.0,1.9,.52),(2.7,2.1,.52),(2.4,2.1,.3)],squash=.8),SEA if i%2 else MARB) for i in range(11)]
 +[("belt","body",lathe([(4.7,1.95,1.5,0),(5.5,1.95,1.5,0)]),KGOLD),("torso","body",lathe([(5.2,1.7,1.3,0),(6.5,2.0,1.45,0),(7.6,2.4,1.65,0),(8.3,1.8,1.25,0),(8.7,1.1,.95,0)],0,0,True),BRONZES),
  ("strap","body",plate([(-2.0,7.9),(-1.4,8.3),(1.7,5.7),(1.2,5.2)],-1.95,-1.45),SEAD),("brooch_gem","body",puff(-1.35,7.7,-1.75,.42,.42),SEAL),
  ("cape","body",lathe([(.8,2.8,.95,0,1.75),(4.2,2.45,.7,0,1.7),(7.8,2.05,.5,0,1.3),(8.5,1.5,.4,0,1.05)],0,0,True),[(1.3,MARB),(1.9,SEAL),(99,SEAD)]),("mantle","body",lathe([(7.5,2.6,1.75,0,.25),(8.2,2.3,1.6,0,.28),(8.8,1.4,1.2,0,.25)],0,0,True),SEA),
  ("head","head",head(8.5,2.8,1.4,1.4),BRONZES),("hair","head",lathe([(8.7,1.6,.95,0,.72),(10.4,1.7,1.6,0,.15),(11.2,1.3,1.3,0,.15)],0,0,True),INKY),("beard","head",lathe([(7.9,.35,.3,0,-1.15),(8.6,1.05,.6,0,-.95),(9.3,1.4,.7,0,-.6)],0,0,True),INKY),
  ("helm","head",lathe([(10.75,1.7,1.7,0,.1),(11.7,1.55,1.55,0,.12),(12.5,.95,1.0,0,.15),(12.7,.3,.3,0,.15)],0,0,True),KGOLD),("helm_band","head",lathe([(10.6,1.8,1.8,0,.1),(11.05,1.8,1.8,0,.1)]),SEAD),
  ("plume","head",rod([(0,12.4,-1.4,.3),(0,13.7,-.9,.6),(0,14.3,.5,.72),(0,13.6,2.0,.72),(0,11.8,2.9,.6),(0,9.8,3.0,.42),(0,8.4,2.5,.1)]),[(10.4,SEAL),(99,SEA)])]
 +[(f"point_belt_{i+1}","body",plate([(x-.22,5.3),(x+.22,5.3),(x+.28,4.3),(x,3.5),(x-.28,4.3)],-1.95,-1.65),STL) for i,x in enumerate((-1.0,-.35,1.0))]
 +[("haft","weapon",rod([(2.95,.4,-1.1,.22),(2.95,13.6,-1.1,.22)]),(150,100,62)),("cuff_haft","weapon",lathe([(12.6,.38,.38,0),(13.5,.38,.38,0)],2.95,-1.1),SEA),("tip","weapon",plate([(2.65,13.4),(3.25,13.4),(3.8,14.8),(2.95,17.4),(2.1,14.8)],-1.3,-.9),STL)]
 +[("shield","arm_left",units_more.ringed(-3.2,5.6,-1.5,1.9,.3,n=18),KGOLD),("shield_face","arm_left",plate([(-3.2+1.9*math.cos(math.tau*i/18),5.6+1.9*math.sin(math.tau*i/18)) for i in range(18)],-1.68,-1.3),SEAD),("shield_boss","arm_left",plate(star(-3.2,5.6,1.35,8,.5),-1.95,-1.4),SEAL)],"oracle","set")

# TIRESIAS: a cloth over the eyes, silver hair, a robe that is green on one side and lilac on the other, two snakes on the staff, a bird that tells
SAGE,SAGED,LILAC,LILACD,SILVH=(128,190,146),(70,122,96),(192,158,224),(124,92,164),(226,226,236)
whole("tiresias",B.person("tiresias",hip=2.6,wst=5,sh=7.6,neck=8.0,ax=2.5,lx=.88,wy=4.8,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",lathe([(4.4,.42,.55,0),(5.0,.45,.58,0),(5.0,1.1,1.35,0),(5.6,1.05,1.3,0),(7.2,.78,.95,0),(8.0,.68,.82,0)],s*2.5,0,True),[(5.0,TAWNY),(5.6,KGOLD),(99,SAGE if s>0 else LILAC)]),(f"leg_{k}",f"leg_{k}",shin(s*.88,.86,2.6),(116,78,54))])
 +[("robe","body",lathe([(.4,2.7,2.2,0),(1.3,2.5,2.0,0),(3.4,1.95,1.55,0),(5.2,1.55,1.2,0)],0,0,True),[(1.0,KGOLD),(99,SAGE)]),("robe_front","body",plate([(-1.7,5.1),(.1,5.1),(.5,.6),(-2.5,.6)],-2.35,-1.5),LILAC),("belt","body",lathe([(4.7,1.75,1.36,0),(5.25,1.75,1.36,0)]),KGOLD),("torso","body",lathe([(5.2,1.5,1.15,0),(7.0,1.85,1.35,0),(8.1,1.35,1.0,0)],0,0,True),SAGE),
  ("mantle","body",lathe([(6.3,2.5,1.8,0,.15),(7.5,2.2,1.6,0,.15),(8.4,1.25,1.1,0,.15)],0,0,True),[(6.8,KGOLD),(99,LILACD)]),("cape","body",lathe([(1.0,2.4,.75,0,1.55),(4.4,2.0,.6,0,1.5),(7.4,1.8,.45,0,1.2)],0,0,True),[(1.6,KGOLD),(99,SAGED)]),
  ("head","head",head(8.0,2.8,1.32,1.34),TAWNY)]+cap(SILVH,8.2,11.3,1.62)
 +[("hair_long","head",lathe([(3.4,.4,.3,0,1.95),(5.2,1.2,.5,0,1.8),(8.2,1.7,.7,0,1.35),(10.3,1.5,.6,0,1.05)],0,0,True),SILVH),("lock_r","head",rod([(1.55,10.4,-.5,.32),(1.85,8.8,-.7,.32),(1.7,6.0,-1.2,.08)]),SILVH),("lock_l","head",rod([(-1.55,10.4,-.5,.32),(-1.85,8.8,-.7,.32),(-1.7,6.0,-1.2,.08)]),SILVH),
  ("blindfold","head",lathe([(8.75,1.6,1.6,0),(9.75,1.66,1.66,0)]),MARB),("blindfold_end","head",plate([(.5,9.9),(1.0,10.0),(1.9,7.6),(1.1,7.2)],1.75,2.0),MARB),("circlet","head",lathe([(10.5,1.78,1.78,0,.05),(10.85,1.78,1.78,0,.05)]),KGOLD),("gem_brow","head",puff(0,10.7,-1.8,.34,.36),(150,255,190))]
 +[("owl_body","body",rod([(-2.5,7.9,.6,.26),(-2.55,8.9,.25,.6),(-2.5,9.8,-.1,.48),(-2.5,10.1,-.55,.34)]),(92,158,142)),("wing_perch_1","body",plate([(-3.25,9.6),(-2.85,9.8),(-2.7,8.1),(-3.2,7.0)],-.2,1.0),(140,206,170)),("beak","body",rod([(-2.5,10.1,-.8,.18),(-2.5,9.95,-1.5,.04)]),KGOLD),("bead","body",puff(-2.28,10.25,-.75,.11,.11),INKY),("bead_2","body",puff(-2.72,10.25,-.75,.11,.11),INKY)]
 +[("staff","weapon",rod([(2.5,0,-1.1,.22),(2.5,14.2,-1.1,.24)]),(140,100,68)),("glow_orb","weapon",puff(2.5,14.9,-1.1,.62,.62),KGOLD)]
 +[(f"snake_{z+1}","weapon",rod([(2.5+(.62-.012*i)*math.cos(i*.62+z*math.pi),6.4+i*.32,-1.1+(.62-.012*i)*math.sin(i*.62+z*math.pi),.24 if i>2 else .08+.05*i) for i in range(23)]+[(2.5+(1.0-2*z),13.9,-1.4,.34),(2.5+(1.35-2.7*z),13.9,-1.9,.12)]),((96,196,120),(178,130,226))[z]) for z in range(2)],"oracle","chang_e")

# HERMAPHRODITUS: hair to the hip with water lilies in it, rose cloth low on the hips and blue at the breast, wings at the ankles, the spring following their hands
ROSEH,ROSEL,SPRG,SPRGD,HONEY,FAIRH=(240,130,172),(255,204,222),(92,178,250),(44,110,196),(196,132,72),(250,212,186)
whole("hermaphroditus",B.person("hermaphroditus",hip=3.0,wst=5,sh=7.6,neck=8.0,ax=2.4,lx=.9,wy=4.8,wz=-1.1),
 arms(2.4,[(5.3,FAIRH),(6.0,KGOLD),(6.9,FAIRH),(7.25,SPRG),(99,FAIRH)],slim)+legs(.9,.82,3.1,[(.9,KGOLD),(99,FAIRH)])
 +pair(lambda s,k:[(f"foot_feather_{k}_{i+1}",f"leg_{k}",plate([(s*(1.4),.8+.3*i),(s*(1.7),1.2+.35*i),(s*(2.6+.25*i),1.7+.8*i),(s*(2.0),.9+.35*i)],.1,.35),MARB) for i in range(2)])
 +[("gown","body",lathe([(.5,2.7,2.2,0),(1.8,2.2,1.8,0),(3.6,1.75,1.4,0),(4.6,1.55,1.2,0)],0,0,True),[(1.1,ROSEL),(99,ROSEH)]),("fold_1","body",plate([(-.9,4.7),(.6,4.8),(.9,1.0),(-.1,.8)],-2.3,-1.55),ROSEL),("sash","body",lathe([(4.2,1.72,1.34,0),(4.9,1.66,1.3,0)]),SPRG),("sash_end","body",plate([(1.0,4.7),(1.7,4.6),(2.3,1.9),(1.5,1.6)],-1.95,-1.6),SPRG),
  ("torso","body",lathe([(4.8,1.32,1.02,0),(6.6,1.6,1.2,0),(7.6,1.62,1.15,0),(8.1,1.2,.95,0)],0,0,True),FAIRH),("chest","body",lathe([(6.3,1.68,1.3,0),(7.4,1.78,1.34,0)]),SPRG),("strap","body",plate([(-1.4,7.2),(-.9,7.2),(-.6,8.1),(-1.1,8.2)],-1.4,-1.0),SPRGD),("necklace","body",lathe([(7.75,1.5,1.12,0),(8.05,1.42,1.06,0)]),KGOLD),
  ("head","head",head(8.0,2.8,1.3,1.34),FAIRH)]+cap(HONEY,8.2,11.3,1.62)
 +[("hair_long","head",lathe([(2.6,.4,.3,0,2.2),(4.4,1.4,.6,0,2.0),(7.8,1.9,.75,0,1.5),(10.4,1.55,.6,0,1.1)],0,0,True),[(4.6,SPRG),(99,HONEY)]),("lock_r","head",rod([(1.4,10.5,-.5,.34),(1.8,8.8,-.45,.36),(1.9,7.0,-.7,.28),(2.0,5.6,-.9,.07)]),[(6.4,SPRG),(99,HONEY)]),("lock_l","head",rod([(-1.4,10.5,-.5,.34),(-1.8,8.8,-.45,.36),(-1.9,7.0,-.7,.28),(-2.0,5.6,-.9,.07)]),[(6.4,SPRG),(99,HONEY)]),("band","head",lathe([(10.55,1.74,1.74,0,.05),(10.85,1.74,1.74,0,.05)]),(120,190,110))]
 +bloom("lily","head",1.35,11.1,-1.05,.95,(255,250,255),KGOLD,(.5,.45,-.7))+bloom("lily_b","head",-1.5,10.7,-.85,.7,ROSEL,KGOLD,(-.65,.3,-.65))+bloom("lily_c","head",0,9.2,2.45,.75,(255,250,255),KGOLD,(0,.15,1))
 +[("glow_orb","weapon",puff(2.4,3.7,-1.5,.85,.85),(150,214,255)),("water_ribbon","weapon",rod([(1.4,4.6,-1.9,.08),(1.6,3.2,-2.4,.28),(2.6,2.6,-2.5,.34),(3.6,3.3,-1.9,.34),(3.7,4.7,-1.1,.3),(3.4,6.2,-.6,.2),(3.6,7.3,-.6,.05)]),SPRG)],"oracle","freya")

# ANTINOUS: thick curls low on the brow under a wreath of red lotus, a god's gold collar over bare shoulders, white linen, a hunting spear
ROSEA,ROSEAD,LEAFA,CURLA=(240,84,110),(170,40,74),(96,166,104),(92,60,46)
whole("antinous",B.person("antinous",hip=3.4,wst=5,sh=7.9,neck=8.3,ax=2.7,lx=1.0,wy=4.7,wz=-1.1),
 arms(2.7,[(5.3,OLIVE),(6.2,KGOLD),(6.9,OLIVE),(7.2,ROSEA),(99,OLIVE)])+legs(1.0,.98,3.5,[(1.0,(150,100,62)),(99,OLIVE)])
 +[("kilt","body",lathe([(2.2,2.3,1.8,0),(3.8,1.95,1.5,0),(5.1,1.6,1.25,0)],0,0,True),[(2.7,KGOLD),(99,MARB)]),("sash_end","body",plate([(-.7,5.0),(.7,5.0),(1.0,1.9),(0,1.3),(-1.0,1.9)],-2.05,-1.6),[(2.2,KGOLD),(99,ROSEA)]),("belt","body",lathe([(4.7,1.8,1.4,0),(5.4,1.8,1.4,0)]),KGOLD),("torso","body",lathe([(5.2,1.5,1.18,0),(6.8,1.95,1.42,0),(7.7,2.1,1.45,0),(8.4,1.35,1.05,0)],0,0,True),OLIVE),
  ("collar","body",lathe([(7.1,2.3,1.68,0),(7.6,2.2,1.6,0),(8.5,1.2,1.05,0)],0,0,True),[(7.35,KGOLD),(7.65,ROSEA),(7.95,KGOLD),(99,(70,170,190))]),("cape","body",lathe([(1.2,2.5,.8,0,1.6),(4.6,2.1,.6,0,1.55),(7.6,1.8,.45,0,1.2)],0,0,True),[(1.8,KGOLD),(99,ROSEAD)]),
  ("head","head",head(8.3,2.8,1.38,1.38),OLIVE),("hair","head",lathe([(8.7,1.62,1.0,0,.75),(10.4,1.72,1.66,0,.15),(11.5,1.3,1.35,0,.15)],0,0,True),CURLA)]+curl("curl",CROWNC,CURLA,.6)
 +[("wreath","head",lathe([(11.0,1.98,1.98,0,.05),(11.35,1.98,1.98,0,.05)]),LEAFA)]+[(f"lotus_{q}_{i+1}","head",petal(a+(i-1)*.2,[(11.0,1.9,.16),(11.8,2.2,.34),(12.5,2.35,.24),(13.0,2.4,.05)]),ROSEA if i==1 else (255,150,160)) for q,a in enumerate((0,.85,-.85,1.75,-1.75,2.65,-2.65)) for i in range(3)]
 +[("haft","weapon",rod([(2.7,.6,-1.1,.2),(2.7,13.8,-1.1,.2)]),(150,96,60)),("ribbon","weapon",plate([(2.8,12.9),(3.2,12.9),(4.0,10.9),(3.5,9.6),(3.4,11.0)],-1.25,-1.0),ROSEA),("wing_guard","weapon",rod([(1.8,13.9,-1.1,.1),(2.7,13.5,-1.1,.24),(3.6,13.9,-1.1,.1)]),KGOLD),("tip","weapon",plate([(2.45,13.6),(2.95,13.6),(3.3,15.0),(2.7,17.4),(2.1,15.0)],-1.28,-.92),STL)]
 +bloom("lotus_hand","arm_left",-2.7,4.2,-1.2,.85,ROSEA,KGOLD,(0,.4,-1)),"oracle","chang_e")

# GANYMEDE: a red cap with its point tipped forward, white and gold, a cloak of eagle's feathers, the jug in one hand and the cup in the other
REDG,REDGD,EAGLE,EAGLEL,CURLG=(226,62,58),(150,30,42),(132,84,52),(214,164,96),(226,160,84)
whole("ganymede",B.person("ganymede",hip=3.2,wst=5,sh=7.5,neck=7.9,ax=2.4,lx=.92,wy=4.7,wz=-1.1),
 arms(2.4,[(5.3,FAIRS),(6.0,KGOLD),(99,FAIRS)],slim)+legs(.92,.86,3.3,[(1.5,REDG),(1.8,KGOLD),(99,FAIRS)])
 +[("tunic","body",lathe([(2.5,2.15,1.7,0),(3.8,1.85,1.45,0),(5.1,1.4,1.1,0)],0,0,True),[(3.0,KGOLD),(99,MARB)]),("belt","body",lathe([(4.7,1.58,1.25,0),(5.3,1.58,1.25,0)]),REDG),("sash_end","body",plate([(.3,5.0),(1.0,5.0),(1.4,2.7),(.6,2.4)],-1.75,-1.45),REDG),("torso","body",lathe([(5.2,1.38,1.05,0),(6.8,1.75,1.28,0),(7.8,1.35,1.02,0)],0,0,True),MARB),("vest","body",plate([(-1.5,7.6),(-.9,8.0),(1.4,5.6),(.9,5.2)],-1.55,-1.15),KGOLD),("brooch_gem","body",puff(-1.2,7.6,-1.3,.36,.36),REDG)]
 +[(f"feather_{r}_{i+1}","body",petal(math.tau*(i/(9-2*r)*.5+.5-.25),[(8.1-.2*r,1.1,.4),(6.6-.8*r,1.85+.2*r,.6),(4.4-1.7*r,2.3+.25*r,.58),(2.9-2.2*r,2.5+.2*r,.08)],cz=.25,thick=.24,squash=.86),EAGLEL if (i+r)%2 else EAGLE) for r in(1,0) for i in range(10-2*r)]
 +[("collar","body",lathe([(7.3,1.95,1.45,0,.25),(7.9,1.8,1.4,0,.3),(8.3,1.25,1.05,0,.3)],0,0,True),(252,240,214)),
  ("head","head",head(7.9,2.8,1.32,1.34),FAIRS),("hair","head",lathe([(8.3,1.6,.95,0,.72),(10.0,1.68,1.6,0,.12),(10.8,1.3,1.32,0,.12)],0,0,True),CURLG)]+curl("curl",[(x,y-.45,z,k*.9) for x,y,z,k in CROWNC[:7]]+[(-1.6,9.0,.6,.9),(1.6,9.0,.6,.9)],CURLG,.55)
 +[("hat","head",rod([(0,10.4,.2,1.72),(0,11.4,.35,1.5),(0,12.5,.2,1.12),(0,13.0,-.9,.8),(0,12.6,-2.1,.62),(0,11.9,-2.7,.42)]),[(10.9,KGOLD),(99,REDG)]),("cap_flap_r","head",plate([(1.2,10.6),(1.9,10.6),(2.0,8.0),(1.5,7.2),(1.3,8.6)],-.2,.5),REDGD),("cap_flap_l","head",plate([(-1.2,10.6),(-1.9,10.6),(-2.0,8.0),(-1.5,7.2),(-1.3,8.6)],-.2,.5),REDGD),("star_mark","head",plate(star(1.0,11.5,.5,5,.42),-1.45,-.9),KGOLD)]
 +[("jug","weapon",lathe([(2.2,.45,.45,0),(2.8,.95,.95,0),(3.8,1.15,1.15,0),(4.9,.6,.6,0),(5.6,.45,.45,0),(6.1,.7,.7,0)],2.4,-1.5,True),[(3.2,KGOLD),(3.7,REDG),(99,KGOLD)]),("jug_handle","weapon",rod([(3.0,5.8,-1.5,.14),(3.9,5.2,-1.5,.16),(3.5,3.9,-1.5,.14)]),KGOLD)]
 +[("cup","arm_left",lathe([(3.6,.6,.6,0),(3.75,.2,.2,0),(4.6,.2,.2,0),(4.9,.75,.75,0),(5.9,1.0,1.0,0)],-2.4,-1.4,True),KGOLD),("cup_wine","arm_left",lathe([(5.75,.85,.85,0),(6.0,.8,.8,0)],-2.4,-1.4,True),(255,206,90))],"oracle","chang_e")

# ZEPHYRUS: mint and white, two pairs of light wings, hair blown forward with the spring's first flowers in it, feet that touch nothing
MINT,MINTD,MINTL,BLOND=(140,232,192),(64,162,132),(226,255,242),(252,226,170)
def wingz(s,y,n,long,z,up):   # a fan of long feathers, seen from the front
    out=[]
    for i in range(n):
        a=up-.27*i;L=long*(1-.09*i);x0,y0=s*(1.0+.1*i),y-.2*i;dx,dy=s*math.cos(a),math.sin(a);px,py=-dy*.55,dx*.55
        out.append((i,plate([(x0-px*.4,y0-py*.4),(x0+dx*L*.6-px,y0+dy*L*.6-py),(x0+dx*L,y0+dy*L),(x0+dx*L*.6+px,y0+dy*L*.6+py),(x0+px*.4,y0+py*.4)],z+.07*i,z+.07*i+.16)))
    return out
whole("zephyrus",B.person("zephyrus",hip=3.1,wst=5,sh=7.6,neck=8.0,ax=2.4,lx=.9,wy=4.8,wz=-1.1,extra={"wing_right":("body",(.9,7.0,1.4)),"wing_left":("body",(-.9,7.0,1.4))}),
 arms(2.4,[(5.3,FAIRS),(6.0,KGOLD),(99,FAIRS)],slim)+legs(.9,.84,3.2,[(.7,KGOLD),(99,FAIRS)])
 +pair(lambda s,k:[(f"feather_{k}_{i+1}",f"wing_{k}",m,(MARB,MINTL,MINT)[i%3]) for i,m in wingz(s,7.6,6,7.6,1.5,1.05)]+[(f"feather_low_{k}_{i+1}",f"wing_{k}",m,(MINT,MINTL)[i%2]) for i,m in wingz(s,6.2,5,5.4,1.95,-.1)]+[(f"wing_bone_{k}",f"wing_{k}",rod([(s*.8,6.4,1.4,.3),(s*1.8,8.2,1.45,.42),(s*3.2,10.4,1.45,.32),(s*4.2,12.2,1.45,.1)]),MARB)])
 +[("tunic","body",lathe([(1.8,2.3,1.8,0),(3.4,1.85,1.45,0),(5.1,1.38,1.08,0)],0,0,True),[(2.3,MINT),(99,MARB)]),("fold_1","body",plate([(-1.4,5.0),(.2,5.0),(-.6,1.2),(-2.6,2.2)],-1.95,-1.5),MINT),("fold_2","body",plate([(.2,5.0),(1.4,5.0),(2.0,2.2),(.6,1.6)],-1.9,-1.45),MINTD),("belt","body",lathe([(4.7,1.55,1.22,0),(5.2,1.55,1.22,0)]),KGOLD),("torso","body",lathe([(5.1,1.36,1.04,0),(6.8,1.74,1.28,0),(7.9,1.35,1.02,0)],0,0,True),FAIRS),("drape","body",plate([(-1.8,7.5),(-1.0,8.1),(1.6,5.6),(1.0,5.1),(-.8,5.6)],-1.6,-1.1),MINT),
  ("ribbon_scarf","body",rod([(-1.3,8.0,-.8,.24),(0,8.25,1.1,.26),(1.5,7.9,-.3,.26),(2.6,8.4,1.8,.26),(4.0,7.6,3.0,.2),(5.0,8.2,3.8,.05)]),MINTD),
  ("head","head",head(8.0,2.8,1.32,1.34),FAIRS)]+cap(BLOND,8.4,11.2,1.62)
 +[(f"spike_{i+1}","head",rod([(x,10.7,z,.5),(x+dx*.5,11.7+h*.3,z+.6,.44),(x+dx,11.2+h,z+1.6,.05)]),BLOND) for i,(x,z,dx,h) in enumerate(((-1.0,-.8,-.5,1.5),(0,-1.0,.1,2.1),(1.0,-.8,.6,1.5),(-1.3,.3,-1.1,.9),(1.3,.3,1.1,.9),(0,.5,0,1.7)))]
 +bloom("flower_a","head",1.4,10.7,-1.15,.72,(255,150,190),KGOLD,(.6,.3,-.7))+bloom("flower_b","head",-1.45,10.7,-1.1,.62,(255,244,170),(255,170,80),(-.65,.3,-.7))+bloom("flower_c","head",.1,11.3,-1.5,.6,(200,180,255),KGOLD,(0,.5,-.8))
 +[("glow_orb","weapon",puff(2.4,4.0,-1.5,.5,.5),MINTL),("wind_ribbon","weapon",rod([(1.5,3.4,-1.6,.06),(2.0,2.8,-2.2,.2),(3.1,3.1,-2.3,.24),(3.5,4.3,-1.7,.22),(2.6,5.0,-1.0,.16),(1.6,4.6,-1.0,.04)]),MINT)],"oracle","freya")

# GILGAMESH: a king's beard in rows of curls, lapis and gold and fringes, a lion's skin on his back with the head at his shoulder, a great axe and a dagger
LAPIS,LAPISD,LIONS,LIONM,BEARDK=(48,78,190),(28,44,120),(226,168,88),(150,84,40),(44,34,44)
def petal_z(cx,cy,z,a,r0,r1,w):   # one tuft of a mane, seen from the front
    s,c=math.sin(a),math.cos(a);q=lambda r,u:(cx+s*r+c*u,cy+c*r-s*u);return plate([q(r0,-w*.6),q((r0+r1)*.5,-w),q(r1,0),q((r0+r1)*.5,w),q(r0,w*.6)],z-.35,z+.1)
whole("gilgamesh",B.person("gilgamesh",hip=3.4,wst=5,sh=8.1,neck=8.5,ax=2.95,lx=1.15,wy=4.7,wz=-1.1),
 arms(2.95,[(5.3,TAWNY),(6.3,KGOLD),(7.0,TAWNY),(7.35,KGOLD),(99,TAWNY)])+legs(1.15,1.08,3.5,[(.8,KGOLD),(99,TAWNY)])
 +[("kilt","body",lathe([(1.5,2.5,1.9,0),(3.4,2.2,1.65,0),(5.2,1.85,1.4,0)],0,0,True),LAPIS)]+[(f"fringe_{r}_{i+1}","body",petal(math.tau*i/14+.22*r,[(3.0+1.7*r,2.2-.2*r,.34),(2.0+1.7*r,2.5-.2*r,.42),(1.3+1.7*r,2.6-.2*r,.2)],squash=.78,thick=.16),KGOLD if r==0 else (250,232,200)) for r in(0,1) for i in range(14)]
 +[("belt","body",lathe([(4.7,2.0,1.55,0),(5.5,2.0,1.55,0)]),KGOLD),("star_mark","body",plate(star(0,5.1,.72,8,.5),-2.0,-1.5),(255,90,80)),("torso","body",lathe([(5.2,1.75,1.32,0),(6.6,2.1,1.5,0),(7.7,2.45,1.65,0),(8.5,1.6,1.2,0)],0,0,True),TAWNY),("vest","body",plate([(-2.2,7.9),(-1.4,8.5),(1.9,5.8),(1.3,5.2)],-2.0,-1.45),LAPIS),("necklace","body",lathe([(7.9,2.0,1.45,0,.05),(8.35,1.75,1.3,0,.05)]),KGOLD),
  ("pelt","body",lathe([(1.4,2.5,.85,0,1.7),(4.4,2.35,.7,0,1.65),(7.8,2.1,.55,0,1.3),(8.5,1.6,.45,0,1.05)],0,0,True),LIONS),("mantle_fur","body",lathe([(7.5,2.7,1.8,0,.3),(8.3,2.5,1.75,0,.35),(8.9,1.5,1.3,0,.3)],0,0,True),LIONM),
  ("lion_head","body",lathe([(7.6,.6,.7,0),(8.2,1.05,1.05,0),(9.0,1.0,1.0,0),(9.5,.5,.5,0)],-2.95,-.35,True),LIONS),*[(f"lion_mane_{i+1}","body",petal_z(-2.95,8.55,.1,math.tau*i/10,.75,1.75,.42),LIONM if i%2 else (184,108,52)) for i in range(10)],("lion_muzzle","body",puff(-2.95,8.05,-1.35,.55,.45),(250,214,150)),("lion_nose","body",puff(-2.95,8.35,-1.8,.22,.16),(110,50,50)),("lion_ear_1","body",puff(-3.6,9.3,-.75,.24,.26),LIONS),("lion_ear_2","body",puff(-2.3,9.3,-.75,.24,.26),LIONS),("lion_eye_1","body",puff(-3.35,8.75,-1.25,.14,.14),INKY),("lion_eye_2","body",puff(-2.55,8.75,-1.25,.14,.14),INKY),
  ("head","head",head(8.5,2.8,1.42,1.4),TAWNY)]+cap(BEARDK,8.5,11.6,1.72)+[("hair_bun","head",puff(0,9.4,1.9,.95,.85),BEARDK),
  ("beard","head",lathe([(5.6,.85,.5,0,-1.5),(6.4,1.1,.6,0,-1.4),(7.9,1.2,.7,0,-1.1),(8.95,1.4,.75,0,-.65)],0,0,True),BEARDK)]+[(f"beard_row_{j+1}","head",lathe([(6.0+.85*j,1.08+.13*j,.66+.05*j,0,-1.42+.17*j),(6.25+.85*j,1.12+.13*j,.68+.05*j,0,-1.4+.17*j)]),KGOLD) for j in range(2)]
 +[("crown","head",lathe([(10.8,1.86,1.86,0,.08),(11.7,1.86,1.86,0,.08),(12.6,1.5,1.5,0,.08),(13.2,.5,.5,0,.08)],0,0,True),[(11.7,KGOLD),(99,LAPIS)]),("gem_front","head",puff(0,11.3,-1.86,.36,.38),(255,90,80))]+pair(lambda s,k:[(f"crown_horn_{k}","head",rod([(s*1.2,11.5,-1.3,.3),(s*2.4,11.7,-.7,.34),(s*2.7,12.8,-.4,.24),(s*2.0,13.6,-.4,.05)]),KGOLD)])
 +[("haft","weapon",rod([(2.95,.8,-1.1,.27),(2.95,13.0,-1.1,.3)]),(104,64,44)),("cuff_haft","weapon",lathe([(8.6,.44,.44,0),(9.4,.44,.44,0)],2.95,-1.1),LAPIS),("axe_blade","weapon",plate([(3.05,10.2),(3.05,12.6),(4.2,13.2),(5.4,14.4),(6.5,13.2),(6.9,11.4),(6.5,9.6),(5.4,8.4),(4.2,9.6)],-1.38,-.82),(236,176,90)),("blade_core","weapon",plate([(5.4,14.5),(6.65,13.3),(7.1,11.4),(6.65,9.5),(5.4,8.3),(6.3,9.9),(6.5,11.4),(6.3,12.9)],-1.44,-.76),(255,244,206)),("axe_back","weapon",puff(2.2,11.4,-1.1,.7,.6),LAPIS),("tip","weapon",rod([(2.95,12.8,-1.1,.32),(2.95,14.4,-1.1,.05)]),KGOLD)]
 +[("dagger_grip","arm_left",rod([(-2.95,4.1,-1.6,.2),(-2.95,4.1,-.6,.2)]),LAPIS),("dagger_guard","arm_left",puff(-2.95,4.1,-1.7,.42,.36),KGOLD),("dagger","arm_left",rod([(-2.95,4.1,-1.8,.34),(-2.95,4.1,-3.2,.3),(-2.95,4.1,-4.4,.04)]),(255,222,150))],"oracle","ra")

# ENKIDU: made of river clay, hair to his waist like a field of barley, fur round his hips, a gazelle's horns, green growing in the cracks
CLAYD,CLAYL,FURE,MANE,SPROUT=(148,82,58),(228,160,118),(128,88,56),(84,54,40),(150,206,84)
whole("enkidu",B.person("enkidu",hip=3.3,wst=5,sh=8.2,neck=8.5,ax=3.2,lx=1.2,wy=4.2,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",lathe([(3.6,.95,1.05,0),(4.5,1.02,1.12,0),(5.4,.86,.96,0),(6.7,1.05,1.15,0),(8.0,1.1,1.2,0),(8.7,.7,.8,0)],s*3.2,0,True),[(4.6,CLAYD),(99,CLAYS)]),(f"leg_{k}",f"leg_{k}",shin(s*1.2,1.18,3.4),[(1.7,CLAYD),(99,CLAYS)]),(f"cord_{k}",f"arm_{k}",lathe([(5.5,1.0,1.1,0),(5.9,1.02,1.12,0)],s*3.2),SPROUT),(f"crack_{k}",f"arm_{k}",plate([(s*2.9,7.9),(s*3.15,7.9),(s*3.45,7.0),(s*3.2,6.4),(s*3.25,7.0)],-1.35,-.9),CLAYD)])
 +[(f"fur_{r}_{i+1}","body",petal(math.tau*i/10+.3*r,[(5.1-.9*r,1.7+.15*r,.45),(3.7-.9*r,2.2+.15*r,.66),(2.6-.9*r,2.35+.15*r,.1)],squash=.82,thick=.3),FURE if (i+r)%2 else (160,114,72)) for r in(1,0) for i in range(10)]
 +[("belt","body",lathe([(4.7,2.05,1.6,0),(5.4,2.05,1.6,0)]),(190,150,90)),("torso","body",lathe([(5.2,1.9,1.42,0),(6.6,2.35,1.65,0),(7.8,2.7,1.8,0),(8.6,1.8,1.3,0)],0,0,True),CLAYS),("crack_1","body",plate([(-1.9,7.9),(-1.6,8.0),(-.8,6.9),(-1.1,6.2),(-.2,5.6),(-.5,5.5),(-1.4,6.2),(-1.1,6.9)],-2.05,-1.5),CLAYD),("crack_2","body",plate([(1.0,8.1),(1.3,8.0),(1.0,7.3),(1.7,6.8),(1.6,6.6),(.7,7.3)],-2.05,-1.5),CLAYD)]
 +[(f"leaf_{i+1}","body",plate([(x,y),(x+.32*s,y+.45),(x+.2*s,y+1.1),(x-.1*s,y+.6)],-2.1,-1.85),SPROUT) for i,(x,y,s) in enumerate(((-.8,6.9,1),(-1.1,6.3,-1),(1.5,6.8,1),(1.0,7.4,-1)))]
 +[("head","head",head(8.5,2.9,1.46,1.42),CLAYS),("hair","head",lathe([(8.2,1.95,1.0,0,.85),(10.4,2.0,1.8,0,.15),(11.7,1.5,1.55,0,.15)],0,0,True),MANE),("hair_long","head",lathe([(3.0,.7,.45,0,2.5),(4.6,2.2,.9,0,2.2),(7.6,2.7,1.1,0,1.6),(10.2,2.1,.9,0,1.1)],0,0,True),MANE)]
 +[(f"lock_{k}_{i+1}","head",rod([(s*(1.5+.3*i),10.8-.3*i,-.5+.6*i,.42),(s*(2.2+.35*i),9.0,-.5+.6*i,.46),(s*(2.5+.4*i),6.8,-.9+.7*i,.38),(s*(2.4+.55*i),5.0,-1.2+.8*i,.06)]),MANE if i else (112,74,50)) for s,k in SIDES for i in range(3)]
 +[("beard","head",lathe([(7.0,.4,.35,0,-1.2),(7.9,1.1,.7,0,-1.05),(8.9,1.4,.75,0,-.65)],0,0,True),MANE)]+two("horn","head",lambda s:rod([(s*.9,11.4,-.6,.34),(s*1.3,12.8,-.3,.3),(s*1.2,14.2,.4,.22),(s*1.7,15.6,.6,.04)]),[(12.6,(120,86,60)),(99,(250,226,180))])
 +[("wreath","head",lathe([(10.8,2.02,1.95,0,.08),(11.2,2.0,1.95,0,.08)]),SPROUT)]+[(f"ear_shell_{i+1}","head",petal(math.tau*i/8+.4,[(10.9,1.9,.2),(11.6,2.25,.4),(12.3,2.45,.06)]),(232,196,96) if i%2 else SPROUT) for i in range(8)]
 +[("cuff_hand","weapon",lathe([(5.0,1.08,1.18,0),(5.4,1.08,1.18,0)],3.2,0),(190,150,90))],"oracle","asag")

# ASUSHUNAMIR: made to be looked at. A star for a crown, a veil of beads, a skirt in seven tiers, a mirror in one hand and a drum in the other
PINKA,PINKD,TURQA,TURQD,NIGHTH=(255,116,204),(190,52,140),(70,206,214),(28,130,150),(58,36,70)
whole("asushunamir",B.person("asushunamir",hip=2.8,wst=5,sh=7.6,neck=8.0,ax=2.4,lx=.88,wy=4.8,wz=-1.1),
 arms(2.4,[(5.2,TAWNY),(5.5,KGOLD),(5.75,TURQA),(6.0,KGOLD),(6.8,TAWNY),(7.15,KGOLD),(99,TAWNY)],slim)+legs(.88,.82,2.9,[(.8,KGOLD),(99,TAWNY)])
 +[(f"tier_{i+1}","body",lathe([(.5+.62*i,2.75-.21*i,2.2-.17*i,0),(1.2+.62*i,2.45-.21*i,1.95-.17*i,0),(1.35+.62*i,2.2-.2*i,1.75-.16*i,0)],0,0,True),(PINKA,KGOLD,TURQA)[i%3] if i%3!=1 else (255,232,240)) for i in range(7)]
 +[("belt","body",lathe([(4.7,1.55,1.22,0),(5.25,1.55,1.22,0)]),KGOLD),("sash_end","body",plate([(-.4,5.0),(.4,5.0),(.8,1.6),(0,1.0),(-.8,1.6)],-2.35,-1.4),TURQD),("torso","body",lathe([(5.1,1.34,1.02,0),(6.8,1.72,1.26,0),(7.9,1.32,1.0,0)],0,0,True),PINKD),("vest","body",plate([(-.35,5.3),(.35,5.3),(.9,7.6),(-.9,7.6)],-1.6,-1.15),TURQA),
  ("collar","body",lathe([(6.8,2.1,1.55,0),(7.3,2.05,1.5,0),(8.1,1.15,1.0,0)],0,0,True),[(7.0,KGOLD),(7.3,TURQA),(7.6,KGOLD),(99,PINKA)]),("cape","body",lathe([(.6,2.5,.8,0,1.65),(4.2,2.0,.6,0,1.55),(7.5,1.6,.42,0,1.2)],0,0,True),[(1.2,KGOLD),(99,TURQD)]),
  ("head","head",head(8.0,2.8,1.3,1.34),TAWNY)]+cap(NIGHTH,8.2,11.3,1.64)
 +[("hair_long","head",lathe([(4.2,.6,.4,0,1.9),(5.8,1.7,.75,0,1.7),(8.2,1.95,.8,0,1.3),(10.4,1.55,.6,0,1.05)],0,0,True),NIGHTH)]+[(f"lock_{k}_{i+1}","head",puff(s*x,y,z,r,r),NIGHTH if i%2 else (96,56,110)) for s,k in SIDES for i,(x,y,z,r) in enumerate(((1.62,9.5,-.7,.42),(1.78,8.7,-.8,.44),(1.75,7.85,-.95,.42),(1.68,7.0,-1.1,.38),(1.6,6.3,-1.2,.3)))]
 +pair(lambda s,k:[(f"earring_{k}","head",units_more.ringed(s*1.62,8.5,-.95,.42,.13),KGOLD),(f"bead_{k}","head",puff(s*1.62,7.9,-1.4,.22,.26),TURQA)])
 +[("circlet","head",lathe([(10.45,1.76,1.76,0,.05),(10.95,1.76,1.76,0,.05)]),KGOLD),("gem_brow","head",puff(0,10.7,-1.8,.3,.32),PINKA),("star_crown","head",plate(star(0,12.6,1.9,8,.46),-1.0,-.6),KGOLD),("star_inner","head",plate(star(0,12.6,1.05,8,.5),-1.15,-.5),PINKA),("gem_star","head",puff(0,12.6,-1.15,.32,.32),(255,250,220))]+[(f"drop_{i+1}","head",puff((i-2)*.62,10.15+.1*abs(i-2),-1.62+.12*abs(i-2),.15,.18),KGOLD if i%2 else TURQA) for i in range(5)]
 +[("mirror_grip","weapon",rod([(2.4,3.4,-1.2,.2),(2.4,5.8,-1.2,.22)]),PINKD),("mirror_rim","weapon",units_more.ringed(2.4,7.4,-1.2,1.45,.26,n=18),KGOLD),("mirror","weapon",plate([(2.4+1.4*math.cos(math.tau*i/18),7.4+1.4*math.sin(math.tau*i/18)) for i in range(18)],-1.32,-1.08),(226,248,255)),("mirror_star","weapon",plate(star(2.4,9.3,.62,5,.42),-1.35,-1.05),PINKA)]
 +[("drum_rim","arm_left",units_more.ringed(-2.7,4.6,-1.4,1.35,.34,n=18),PINKD),("drum_skin","arm_left",plate([(-2.7+1.3*math.cos(math.tau*i/18),4.6+1.3*math.sin(math.tau*i/18)) for i in range(18)],-1.5,-1.25),(255,240,214))]+[(f"coin_drum_{i+1}","arm_left",puff(-2.7+1.5*math.cos(a),4.6+1.5*math.sin(a),-1.55,.24,.24),KGOLD) for i in range(6) for a in(math.tau*i/6,)],"oracle","freya")

REVEL="dionysus caeneus tiresias hermaphroditus antinous ganymede zephyrus gilgamesh enkidu asushunamir".split()
if __name__=="__main__":
    here=os.path.dirname(os.path.abspath(__file__));out=here+"/box";bb=here+"/bbmodel";os.makedirs(bb,exist_ok=True);conv.RATE=60.
    P.COL.update(COL)
    for n in sys.argv[1:] or REVEL:
        H.now[0]=n;p=f"{bb}/{n}.bbmodel";S.build(n,p);P.colour(p,n);Q.grit(p);conv.conv(p,f"{out}/{n}.glb")
