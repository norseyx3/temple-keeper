# The newest box models: Persephone and Hades remade, and King Arthur's court.
# Run: python3 units_camelot.py [name ...]  -> box/<name>.glb, then sculpt.py turns those into the smooth ones in art/models
import sys,os,math
from units_looks import *
import units_looks as K
from units_sharp import M
def petal(a,rows,cx=0,cz=0,thick=.2,squash=1.):   # a leaf bent outward: rows of (height, how far out, half as wide), seen from above at the angle a
    s,c=math.sin(a),math.cos(a);out=[]
    for y,r,w in rows:
        q=lambda u,v:(cx+s*(r+v)+c*u,y,cz+(-c*(r+v)+s*u)*squash)
        out.append([q(-w,0),q(-w*.5,thick*.7),q(w*.5,thick*.7),q(w,0),q(w*.5,-thick*.3),q(-w*.5,-thick*.3)])
    return M().loft(out).fix()
def ring(nm,g,n,rows,c,first=0.,**k):return[(f"{nm}_{i+1}",g,petal(first+math.tau*i/n,rows,**k),c[i%len(c)] if isinstance(c,list) and isinstance(c[0],tuple) and len(c[0])==3 else c) for i in range(n)]
def bloom(nm,g,x,y,z,r,c,heart=GOLD,tilt=(0,0,-1)):   # five petals round a heart, facing the way `tilt` points
    t=np_(tilt);a=np_((-t[2],0,t[0])) if abs(t[1])<.9 else (1,0,0);b=(t[1]*a[2]-t[2]*a[1],t[2]*a[0]-t[0]*a[2],t[0]*a[1]-t[1]*a[0]);out=[]
    for k in range(5):
        u=math.tau*k/5+.3;d=[a[i]*math.cos(u)+b[i]*math.sin(u) for i in range(3)]
        out.append((f"{nm}_{k+1}",g,rod([(x+d[0]*r*.25,y+d[1]*r*.25,z+d[2]*r*.25,r*.25),(x+d[0]*r*.75+t[0]*.12,y+d[1]*r*.75+t[1]*.12,z+d[2]*r*.75+t[2]*.12,r*.4),(x+d[0]*r*1.2+t[0]*.05,y+d[1]*r*1.2+t[1]*.05,z+d[2]*r*1.2+t[2]*.05,r*.1)]),c))
    return out+[(nm+"_heart",g,puff(x+t[0]*r*.3,y+t[1]*r*.3,z+t[2]*r*.3,r*.42,r*.36),heart)]
def np_(v):l=math.sqrt(sum(x*x for x in v));return tuple(x/l for x in v)

# PERSEPHONE, queen of two worlds: a flower upside down over a skirt the colour of dusk, hair to her knees with blossoms down it
DUSK,PLUM,ROSEQ,BLUSHQ,STEMG=(104,52,122),(74,36,96),(246,124,170),(255,186,212),(98,164,86)
look("persephone",[("gown","body",lathe([(.3,2.9,2.45,0),(1.6,2.35,1.95,0),(3.4,1.6,1.3,0),(5.1,1.1,.9,0)],0,0,True),[(1.0,(196,110,206)),(2.2,PLUM),(99,DUSK)])]
 +ring("petal","body",7,[(5.1,1.0,.42),(4.0,1.75,.95),(2.7,2.5,1.2),(1.6,3.1,.85),(.95,3.55,.08)],[ROSEQ,BLUSHQ],math.pi/7,squash=.86)
 +two("puff","body",lambda s:lathe([(6.9,.75,.85,0),(7.5,.95,1.05,0),(8.1,.5,.6,0)],s*2.2,0,True),BLUSHQ)
 +bloom("blossom","head",1.45,11.2,-1.0,1.0,BLUSHQ,GOLD,(.55,.35,-.75))+bloom("bud","head",-1.35,11.0,-1.2,.62,ROSEQ,GOLD,(-.55,.3,-.75))
 +bloom("pin","head",0,9.4,2.45,.7,BLUSHQ,GOLD,(0,.1,1))+bloom("clip","head",.35,6.6,2.75,.6,ROSEQ,GOLD,(0,.05,1))
 +[("hair_long","head",lathe([(2.4,.5,.25,0,2.3),(4.2,1.55,.6,0,2.05),(7.8,2.05,.75,0,1.55),(10.6,1.6,.6,0,1.2)],0,0,True),K.HAIRP)],
 drop=("gown","hair_long")+n_("blossom",1,5)+("blossom_heart",),belt=STEMG,torso=[(7.3,ROSEQ),(99,SKIN)],wreath=STEMG)
# HADES: a crown of pale fire swept back over dark iron, bone horns, gold at every edge, and fire caught between the prongs
IRON,IRONL,ASHSK,GHOST,GHOST2,KGOLD=(70,62,92),(104,94,132),(206,198,216),(70,226,190),(196,255,232),(244,190,84)
flick=lambda x,z,dx,h,b,r:rod([(x,17.6,z,r*.8),(x+dx*.4,19.2,z+b*.2,r),(x+dx,19.2+h*.55,z+b*.6,r*.7),(x+dx*1.15,19.2+h,z+b,.05)])
look("hades",[(f"fire_{i+1}","head",flick(*q),[(18.9,GHOST2),(99,GHOST)]) for i,q in enumerate(((0,-.9,0,3.6,1.0,.95),(.95,-.1,.7,2.8,1.4,.85),(-.95,-.1,-.7,2.8,1.4,.85),(.5,1.2,.35,2.7,2.6,.95),(-.5,1.2,-.35,2.7,2.6,.95)))]
 +[("helm_rim","head",lathe([(15.9,2.62,2.36,0,.25),(16.6,2.62,2.36,0,.25)]),KGOLD)]
 +two("horn","head",lambda s:rod([(s*2.1,17.0,.2,.72),(s*3.5,17.5,.1,.62),(s*4.4,18.9,-.1,.46),(s*4.5,20.6,-.4,.22),(s*4.2,21.8,-.7,.04)]),[(18.0,(150,120,110)),(99,(255,240,206))])
 +two("spaulder","body",lambda s:lathe([(11.7,1.75,2.1,0),(12.3,1.8,2.15,0),(13.3,1.5,1.75,0),(14.3,.5,.6,0)],s*3.6,0,True),[(12.2,KGOLD),(99,IRON)])
 +[("beard","head",lathe([(9.9,.25,.2,0,-2.1),(11.2,.95,.5,0,-2.0),(13.0,1.6,.6,0,-1.75),(14.8,1.75,.45,0,-1.5)],0,0,True),(46,38,62)),("glow_orb","weapon",lathe([(18.1,.1,.1,0),(18.8,.55,.55,0),(19.6,.45,.45,0),(21.2,.05,.05,0)],4.25,-2.1,True),GHOST)],
 drop=("fire_1","fire_2","fire_3","horn_right","horn_left","pauldron_right","pauldron_left","beard"),head=ASHSK,torso=[(11.6,(56,44,84)),(99,ASHSK)],arm_right=[(8.4,ASHSK),(9.7,IRONL),(99,ASHSK)],arm_left=[(8.4,ASHSK),(9.7,IRONL),(99,ASHSK)],
 helm=IRON,helm_guard=KGOLD,hair=(46,38,62),belt=KGOLD,robe=[(2.2,GHOST),(3.0,(52,110,122)),(99,(62,46,96))],cape=[(2.2,GHOST),(3.6,(60,96,130)),(99,(84,54,132))],leg_right=[(1.2,IRON),(99,ASHSK)],leg_left=[(1.2,IRON),(99,ASHSK)],bident=(84,70,116),bident_fork=KGOLD)

# ---------------- Arthur's court. Each has one colour of their own and one great shape: a crown, a cross, a lance, thorns, an axe, a hat, feathers, a banner.
STL,STLD,WHT,AZURE,AZURED,FAIRS,ROSYS,CRIM,CRIMD,EMER,EMERD,RAVEN,RAVENL=(206,214,230),(150,160,184),(250,246,238),(52,96,196),(34,58,132),(240,200,172),(232,184,156),(200,34,52),(122,20,40),(40,140,92),(20,82,62),(40,44,58),(74,86,104)
plated=lambda k,ax,skin,cuff,up:[(f"arm_{k}",f"arm_{k}",limb((1 if k=="right" else -1)*ax),[(5.4,skin),(6.3,cuff),(99,up)])]
def armour(ax,lx,hand,steel,trim,up,hip=3.3):   # sleeves of mail, steel shins, a round plate on each shoulder with a trimmed edge
    return [q for k in("right","left") for q in plated(k,ax,hand,steel,up)]+two("leg","leg_*",lambda s:shin(s*lx,1.05,hip),[(2.6,steel),(3.0,trim),(99,up)])+two("spaulder","body",lambda s:lathe([(7.0,1.0,1.2,0),(7.35,1.08,1.28,0),(8.0,.95,1.1,0),(8.6,.4,.45,0)],s*(ax+.15),0,True),[(7.3,trim),(99,steel)])
def blade(x,z,y0,y1,w,steel,fuller):return[("sword","weapon",plate([(x-w,y0),(x+w,y0),(x+w*.92,y1-1.4),(x,y1),(x-w*.92,y1-1.4)],z-.16,z+.16),steel),("blade_core","weapon",plate([(x-w*.3,y0),(x+w*.3,y0),(x+w*.25,y1-2.2),(x,y1-1.5),(x-w*.25,y1-2.2)],z-.26,z+.26),fuller)]
def cap(c,back=8.4,top=11.4,w=1.62):return[("hair","head",lathe([(back,w,1.0,0,.72),(10.3,w+.12,1.72,0,.12),(top,1.3,1.36,0,.15)],0,0,True),c)]
def coronet(y,r,n,h,c,gem,z=.05):return[("crown","head",lathe([(y,r,r,0,z),(y+.75,r+.06,r+.06,0,z)]),c)]+[(f"point_{i+1}","head",rod([(math.sin(math.tau*i/n)*r,y+.5,z-math.cos(math.tau*i/n)*r,.27),(math.sin(math.tau*i/n)*(r+.18),y+.5+h,z-math.cos(math.tau*i/n)*(r+.18),.09)]),c) for i in range(n)]+[("gem_front","head",puff(0,y+.42,z-r-.08,.3,.32),gem)]

# ARTHUR: gold over white and blue, a wide crown, a red-lined cape with a white collar, Excalibur, and the scabbard worth ten of it
whole("arthur",B.person("arthur",hip=3.4,wst=5,sh=8.0,neck=8.4,ax=2.85,lx=1.1,wy=4.7,wz=-1.1),
 armour(2.85,1.1,ROSYS,KGOLD,WHT,AZURE,3.5)
 +[("tabard","body",lathe([(2.0,2.15,1.6,0),(3.6,2.05,1.55,0),(5.2,1.75,1.35,0)],0,0,True),[(2.6,KGOLD),(99,WHT)]),("panel","body",plate([(-.95,5.1),(.95,5.1),(1.15,1.5),(0,.9),(-1.15,1.5)],-1.95,-1.6),[(1.9,KGOLD),(99,AZURE)]),("belt","body",lathe([(4.8,1.95,1.5,0),(5.5,1.95,1.5,0)]),(120,76,48)),("buckle","body",plate([(-.45,4.75),(.45,4.75),(.45,5.55),(-.45,5.55)],-1.9,-1.4),KGOLD),
  ("cuirass","body",lathe([(5.3,1.8,1.35,0),(7.0,2.2,1.6,0),(8.0,1.95,1.35,0),(8.5,1.1,.95,0)],0,0,True),[(5.9,KGOLD),(99,(255,214,120))]),("star_mark","body",plate(star(0,6.9,.95,5,.45),-1.95,-1.45),WHT),
  ("cape","body",lathe([(.5,3.1,1.1,0,1.7),(4.0,2.6,.75,0,1.75),(7.6,2.1,.55,0,1.35),(8.4,1.6,.45,0,1.1)],0,0,True),[(1.3,KGOLD),(99,AZURED)]),("collar","body",lathe([(7.7,2.5,1.75,0,.25),(8.5,2.2,1.6,0,.3),(8.9,1.5,1.2,0,.3)],0,0,True),WHT),
  ("scabbard_cover","body",rod([(-2.0,5.2,-.4,.34),(-2.9,2.6,1.2,.36),(-3.4,1.2,2.0,.2)]),(196,60,64)),("ring_top","body",rod([(-1.95,5.45,-.5,.42),(-2.15,4.9,-.2,.42)]),KGOLD),("ring_low","body",rod([(-3.2,1.75,1.7,.34),(-3.45,1.05,2.1,.2)]),KGOLD),
  ("head","head",head(8.4,2.9,1.42,1.4),ROSYS)]+cap((206,150,82),8.6,11.7,1.68)
 +[("beard","head",lathe([(7.6,.3,.25,0,-1.15),(8.3,1.05,.6,0,-.95),(9.1,1.4,.7,0,-.6)],0,0,True),(206,150,82))]+[("cap","head",lathe([(10.8,1.75,1.75,0,.05),(11.6,1.6,1.6,0,.05),(12.3,.9,.9,0,.05)],0,0,True),CRIM)]+coronet(10.75,1.92,8,1.25,KGOLD,(222,52,62))
 +[("grip","weapon",rod([(2.85,3.0,-1.1,.24),(2.85,5.2,-1.1,.24)]),AZURED),("pommel","weapon",puff(2.85,2.8,-1.1,.42,.4),KGOLD),("guard","weapon",rod([(1.35,5.75,-1.1,.2),(2.0,5.35,-1.1,.27),(3.7,5.35,-1.1,.27),(4.35,5.75,-1.1,.2)]),KGOLD)]+blade(2.85,-1.1,5.4,15.4,.62,(255,250,232),(255,220,130)),"oracle","ra")
# GALAHAD: all white, a red cross on his breast and on the tall shield, a ring of light behind his head
whole("galahad",B.person("galahad",hip=3.3,wst=5,sh=7.9,neck=8.3,ax=2.75,lx=1.05,wy=4.7,wz=-1.1),
 armour(2.75,1.05,FAIRS,STL,KGOLD,WHT,3.4)
 +[("tabard","body",lathe([(1.2,2.35,1.75,0),(3.4,2.05,1.55,0),(5.2,1.7,1.3,0)],0,0,True),[(1.9,CRIM),(99,WHT)]),("belt","body",lathe([(4.8,1.85,1.42,0),(5.4,1.85,1.42,0)]),KGOLD),("tunic","body",lathe([(5.2,1.7,1.28,0),(7.1,2.1,1.5,0),(8.2,1.6,1.15,0)],0,0,True),WHT),
  ("loin_cross","body",plate([(-.42,5.5),(.42,5.5),(.42,6.5),(1.25,6.5),(1.25,7.3),(.42,7.3),(.42,8.0),(-.42,8.0),(-.42,7.3),(-1.25,7.3),(-1.25,6.5),(-.42,6.5)],-1.95,-1.4),CRIM),
  ("cape","body",lathe([(.5,2.9,1.0,0,1.65),(4.0,2.4,.7,0,1.7),(7.6,2.0,.5,0,1.3),(8.3,1.5,.4,0,1.05)],0,0,True),[(1.2,KGOLD),(99,(236,238,250))]),("mail","body",lathe([(7.0,2.2,1.62,0,.1),(7.8,1.8,1.4,0,.15),(8.4,1.2,1.05,0,.15)],0,0,True),STL),
  ("head","head",head(8.3,2.8,1.36,1.36),FAIRS)]+cap((252,226,140),8.5,11.6)+[("tuft","head",rod([(-.4,11.2,-.9,.42),(.5,11.75,-1.2,.4),(1.3,11.5,-1.0,.12)]),(252,226,140)),("halo","head",units_more.ringed(0,10.7,1.9,2.5,.2,n=20),(255,232,150))]
 +[("shield","arm_left",plate([(-4.75,8.0),(-1.15,8.0),(-1.15,4.6),(-1.8,2.6),(-2.95,1.2),(-4.1,2.6),(-4.75,4.6)],-2.2,-1.75),WHT),("shield_rim","arm_left",plate([(-5.0,8.3),(-.9,8.3),(-.9,4.5),(-1.6,2.4),(-2.95,.8),(-4.3,2.4),(-5.0,4.5)],-1.95,-1.55),KGOLD),("shield_bar","arm_left",plate([(-3.4,8.0),(-2.5,8.0),(-2.5,1.8),(-2.95,1.3),(-3.4,1.8)],-2.42,-1.9),CRIM),("shield_arm","arm_left",plate([(-4.75,6.5),(-1.15,6.5),(-1.15,5.5),(-4.75,5.5)],-2.42,-1.9),CRIM)]
 +[("grip","weapon",rod([(2.75,3.2,-1.1,.24),(2.75,5.1,-1.1,.24)]),CRIM),("pommel","weapon",puff(2.75,3.0,-1.1,.38,.36),KGOLD),("guard","weapon",rod([(1.5,5.3,-1.1,.24),(4.0,5.3,-1.1,.24)]),KGOLD)]+blade(2.75,-1.1,5.3,13.8,.5,STL,WHT),"oracle","set")
# LANCELOT: blue steel cut close, a visor thrown back under a long blue plume, a striped lance twice his height, her sleeve on his arm
whole("lancelot",B.person("lancelot",hip=3.5,wst=5.1,sh=8.0,neck=8.4,ax=2.6,lx=1.0,wy=4.7,wz=-1.1),
 armour(2.6,1.0,FAIRS,STL,(96,150,236),STLD,3.6)
 +[("skirt","body",lathe([(2.9,2.15,1.65,0),(4.0,1.95,1.5,0),(5.2,1.6,1.25,0)],0,0,True),[(3.4,WHT),(99,AZURE)]),("belt","body",lathe([(4.8,1.75,1.35,0),(5.4,1.75,1.35,0)]),(110,72,50)),("cuirass","body",lathe([(5.2,1.55,1.2,0),(7.0,2.05,1.55,0),(7.9,1.8,1.3,0),(8.5,1.1,.95,0)],0,0,True),[(5.8,(96,150,236)),(99,STL)]),("ridge","body",plate([(-.16,5.5),(.16,5.5),(.3,7.9),(-.3,7.9)],-1.85,-1.3),(96,150,236)),
  ("cape","body",lathe([(1.6,2.5,.8,0,1.6),(4.6,2.1,.6,0,1.6),(7.6,1.8,.45,0,1.25),(8.4,1.4,.4,0,1.05)],0,0,True),[(2.2,WHT),(99,AZURE)]),("sleeve_favour","arm_left",lathe([(6.4,1.05,1.15,0),(6.9,1.2,1.3,0),(7.3,1.0,1.1,0)],-2.6,0,True),CRIM),("ribbon","arm_left",plate([(-3.7,6.8),(-3.3,6.8),(-3.5,3.9),(-4.3,3.3)],.3,.6),CRIM),
  ("head","head",head(8.4,2.8,1.32,1.34),FAIRS),("hair","head",lathe([(8.5,1.58,.95,0,.7),(10.2,1.62,1.5,0,.2),(11.0,1.3,1.3,0,.2)],0,0,True),(78,50,44)),
  ("helm","head",lathe([(10.5,1.78,1.78,0,.12),(11.3,1.7,1.72,0,.15),(12.1,1.05,1.15,0,.2),(12.4,.3,.35,0,.2)],0,0,True),STL),("helm_band","head",lathe([(10.4,1.9,1.9,0,.12),(10.9,1.9,1.9,0,.12)]),(96,150,236)),("guard_visor","head",plate([(-1.6,11.0),(1.6,11.0),(1.25,12.5),(0,13.2),(-1.25,12.5)],-1.85,-1.35),STLD),
  ("plume","head",rod([(0,12.2,.2,.42),(0,13.7,.9,.66),(0,13.6,2.3,.72),(0,11.9,3.3,.6),(0,9.8,3.6,.4),(0,8.2,3.3,.1)]),[(10.2,WHT),(99,(70,132,240))])]
 +[("lance_pole","weapon",rod([(2.6,1.2,-1.1,.24),(2.6,3.9,-1.1,.32),(2.6,5.6,-1.1,.32),(2.6,6.2,-1.1,.5),(2.6,17.6,-1.1,.14)]),[(3.4,WHT),(5.8,(70,120,220)),(7.6,WHT),(8.8,(70,120,220)),(10.2,WHT),(11.4,(70,120,220)),(12.8,WHT),(14.0,(70,120,220)),(99,WHT)]),("hammer_guard","weapon",lathe([(5.4,.4,.4,0),(5.7,1.15,1.15,0),(6.5,.6,.6,0)],2.6,-1.1,True),STL),("tip","weapon",rod([(2.6,17.2,-1.1,.26),(2.6,19.0,-1.1,.05)]),STL)],"oracle","set")
# MORDRED: black plate all thorns, a crown put on crooked, a cape torn to strips, a blade red along the edge
BLKP,BLKL,BLOOD=(58,52,68),(96,88,110),(206,30,50)
whole("mordred",B.person("mordred",hip=3.4,wst=5,sh=7.9,neck=8.3,ax=2.7,lx=1.05,wy=4.7,wz=-1.1),
 [q for k in("right","left") for q in plated(k,2.7,(222,200,200),BLKL,BLKP)]+two("leg","leg_*",lambda s:shin(s*1.05,1.02,3.5),[(2.4,BLKL),(2.8,BLOOD),(99,BLKP)])
 +two("pauldron","body",lambda s:lathe([(7.0,1.15,1.3,0),(7.4,1.25,1.4,0),(8.2,1.0,1.15,0),(8.7,.4,.5,0)],s*2.85,0,True),[(7.35,BLOOD),(99,BLKP)])
 +pair(lambda s,k:[(f"spike_{k}_{i+1}","body",spike(s*(2.7+.45*i),8.2-.25*i,.45-.5*i,s*(3.3+.9*i),10.6-.95*i,.8-.6*i,.38),BLKL) for i in range(3)]+[(f"thorn_{k}",f"arm_{k}",spike(s*3.3,5.9,.1,s*4.3,6.7,.9,.3),BLKL)])
 +[("skirt","body",lathe([(2.7,2.2,1.7,0),(4.0,2.0,1.5,0),(5.2,1.65,1.25,0)],0,0,True),[(3.2,BLOOD),(99,BLKP)]),("flap_1","body",plate([(-1.5,5.0),(-.2,5.0),(-.5,1.9),(-1.1,2.6),(-1.7,1.5)],-1.95,-1.6),CRIMD),("flap_2","body",plate([(.2,5.0),(1.5,5.0),(1.8,2.1),(1.2,2.8),(.5,1.4)],-1.95,-1.6),BLOOD),("belt","body",lathe([(4.8,1.8,1.4,0),(5.4,1.8,1.4,0)]),BLKL),
  ("cuirass","body",lathe([(5.2,1.6,1.22,0),(7.0,2.1,1.55,0),(8.0,1.8,1.3,0),(8.4,1.1,.95,0)],0,0,True),BLKP),("cuirass_scar","body",plate([(-1.2,7.7),(-.8,7.9),(1.1,5.9),(.8,5.6)],-1.85,-1.35),BLOOD),
  ("cape_1","body",plate([(-2.0,8.3),(-.4,8.4),(-.8,4.0),(-1.7,.8),(-2.2,2.4),(-3.2,.5),(-2.9,4.6)],1.45,1.8),CRIMD),("cape_2","body",plate([(-.9,8.4),(.9,8.4),(1.1,3.4),(.3,.4),(-.2,2.2),(-1.0,1.0)],1.75,2.1),BLOOD),("cape_3","body",plate([(.4,8.4),(2.0,8.3),(2.9,4.6),(3.4,1.3),(2.4,2.6),(1.6,.6),(.9,4.0)],1.45,1.8),CRIMD),
  ("head","head",head(8.3,2.8,1.32,1.34),(230,208,206)),("hair","head",lathe([(7.9,1.6,.9,0,.85),(10.2,1.74,1.7,0,.12),(11.3,1.3,1.35,0,.15)],0,0,True),(36,28,40)),("lock_r","head",rod([(.7,11.0,-1.2,.4),(1.5,10.0,-1.35,.34),(1.45,8.6,-1.2,.1)]),(36,28,40)),("lock_l","head",rod([(-.5,11.1,-1.2,.36),(-1.5,10.3,-1.25,.3),(-1.6,9.0,-1.1,.08)]),(36,28,40))]
 +[("crown","head",lathe([(10.9,1.8,1.8,0,.1),(11.6,1.9,1.9,0,.1)],.25,0),KGOLD)]+[(f"point_{i+1}","head",rod([(.25+math.sin(math.tau*i/7)*1.85,11.4,.1-math.cos(math.tau*i/7)*1.85,.3),(.45+math.sin(math.tau*i/7)*2.15,11.4+(2.4,1.3,2.0,.7,1.9,1.1,2.2)[i],.1-math.cos(math.tau*i/7)*2.15,.05)]),KGOLD) for i in range(7)]
 +[("grip","weapon",rod([(2.7,3.1,-1.1,.24),(2.7,5.1,-1.1,.24)]),CRIMD),("pommel","weapon",puff(2.7,2.9,-1.1,.38,.36),BLKL),("guard","weapon",rod([(1.3,6.1,-1.1,.08),(2.0,5.2,-1.1,.3),(3.4,5.2,-1.1,.3),(4.1,6.1,-1.1,.08)]),BLKL),
  ("sword","weapon",plate([(2.1,5.3),(3.3,5.3),(3.5,7.6),(3.2,8.0),(3.55,10.4),(3.2,10.8),(3.4,12.4),(2.7,14.6),(2.1,12.4),(2.3,8.0)],-1.28,-.92),(72,64,86)),("blade_core","weapon",plate([(2.95,5.4),(3.42,5.4),(3.62,7.6),(3.3,8.0),(3.66,10.4),(3.3,10.8),(3.5,12.4),(2.75,14.7),(3.0,12.0)],-1.2,-1.0),BLOOD)],"oracle","set")
# GAWAIN: broad, red-haired, the gold five-pointed star on red, the green girdle knotted at his hip and the green axe he was dealt with
GIRD=(66,196,84)
whole("gawain",B.person("gawain",hip=3.3,wst=5,sh=8.0,neck=8.3,ax=2.9,lx=1.15,wy=4.7,wz=-1.1),
 armour(2.9,1.15,ROSYS,STLD,KGOLD,(156,34,44),3.4)
 +[("tabard","body",lathe([(1.7,2.35,1.8,0),(3.6,2.2,1.65,0),(5.2,1.9,1.42,0)],0,0,True),[(2.3,KGOLD),(99,(206,40,48))]),("tunic","body",lathe([(5.2,1.9,1.4,0),(7.1,2.3,1.65,0),(8.2,1.7,1.2,0)],0,0,True),(206,40,48)),("star_mark","body",plate(star(0,6.85,1.25,5,.42),-2.1,-1.5),KGOLD),
  ("sash","body",lathe([(4.6,2.1,1.6,0),(5.6,2.1,1.6,0)]),GIRD),("sash_knot","body",puff(1.5,5.0,-1.45,.6,.55),GIRD),("sash_end","body",plate([(1.0,5.0),(1.7,5.0),(1.9,1.8),(1.0,2.2)],-1.95,-1.65),GIRD),("sash_tail","body",plate([(1.6,5.0),(2.3,4.9),(2.9,2.6),(2.0,2.9)],-1.8,-1.5),(44,150,66)),
  ("mantle_fur","body",lathe([(7.5,2.6,1.9,0,.2),(8.3,2.4,1.8,0,.25),(8.9,1.5,1.3,0,.25)],0,0,True),(122,84,58)),("cape","body",lathe([(1.0,2.7,.9,0,1.75),(4.4,2.4,.65,0,1.7),(7.8,2.0,.5,0,1.3)],0,0,True),[(1.7,KGOLD),(99,(44,110,64))]),
  ("head","head",head(8.3,2.9,1.45,1.42),ROSYS)]+cap((226,104,44),8.5,11.7,1.7)+[("hair_top","head",rod([(-.9,11.5,-.6,.5),(.2,12.2,-.5,.6),(1.1,11.6,-.2,.4)]),(226,104,44)),("beard","head",lathe([(6.9,.3,.3,0,-1.15),(8.0,1.25,.75,0,-1.0),(9.1,1.5,.75,0,-.6)],0,0,True),(226,104,44)),("beard_ring","head",lathe([(7.0,.5,.45,0,-1.15),(7.45,.6,.5,0,-1.12)]),KGOLD),("band","head",lathe([(10.6,1.86,1.86,0,.08),(11.05,1.86,1.86,0,.08)]),KGOLD)]
 +[("haft","weapon",rod([(2.9,1.0,-1.1,.27),(2.9,12.8,-1.1,.3)]),(120,78,46)),("cuff_haft","weapon",lathe([(8.8,.42,.42,0),(9.5,.42,.42,0)],2.9,-1.1),KGOLD),("axe_blade","weapon",plate([(3.0,10.4),(3.0,12.2),(4.4,13.1),(5.8,13.7),(6.4,11.4),(5.8,8.9),(4.4,9.6)],-1.35,-.85),(70,176,84)),("blade_core","weapon",plate([(5.5,13.8),(5.95,13.9),(6.7,11.4),(5.95,8.7),(5.5,8.9),(6.05,11.4)],-1.4,-.8),(222,255,214)),
  ("axe_back","weapon",plate([(2.8,10.8),(2.8,11.9),(2.1,12.2),(1.6,11.3),(2.1,10.5)],-1.32,-.88),(44,130,66)),("tip","weapon",rod([(2.9,12.6,-1.1,.32),(2.9,14.2,-1.1,.05)]),KGOLD)],"oracle","ra")
# MERLIN: a hat as tall as his patience, a beard to his belt, stars round the hem and a crooked staff with a light caught in it
MERB,MERD,STARY,SNOWB=(66,86,196),(40,48,122),(255,226,120),(240,242,250)
whole("merlin",B.person("merlin",hip=2.6,wst=5,sh=7.7,neck=8.1,ax=2.55,lx=.9,wy=4.8,wz=-1.1),
 two("arm","arm_*",lambda s:lathe([(4.4,.42,.55,0),(5.0,.45,.58,0),(5.0,1.05,1.3,0),(5.5,1.05,1.3,0),(7.2,.8,1.0,0),(8.0,.7,.85,0)],s*2.55,0,True),[(5.0,FAIRS),(5.6,STARY),(99,MERB)])+two("leg","leg_*",lambda s:shin(s*.9,.9,2.6),(116,78,54))
 +[("robe","body",lathe([(.4,2.75,2.25,0),(1.2,2.6,2.1,0),(3.4,2.05,1.6,0),(5.2,1.65,1.3,0)],0,0,True),[(1.2,STARY),(99,MERB)]),("robe_front","body",plate([(-.7,5.0),(.7,5.0),(1.1,.7),(-1.1,.7)],-2.35,-1.6),MERD),("belt","body",lathe([(4.7,1.85,1.45,0),(5.3,1.85,1.45,0)]),(140,92,60)),("torso","body",lathe([(5.2,1.6,1.22,0),(7.0,1.95,1.4,0),(8.1,1.4,1.05,0)],0,0,True),MERB),
  ("mantle","body",lathe([(6.6,2.5,1.85,0,.15),(7.6,2.2,1.65,0,.15),(8.5,1.3,1.15,0,.15)],0,0,True),[(7.0,STARY),(99,MERD)]),("pouch","body",puff(-1.6,4.4,-1.1,.6,.65),(140,92,60)),
  ("head","head",head(8.1,2.7,1.32,1.34),FAIRS),("hair","head",lathe([(7.0,1.75,.8,0,.95),(9.6,1.75,1.55,0,.2),(10.6,1.5,1.45,0,.15)],0,0,True),SNOWB),
  ("beard","head",lathe([(3.9,.12,.15,0,-1.85),(5.4,.75,.45,0,-1.75),(7.2,1.2,.7,0,-1.35),(8.6,1.36,.7,0,-.7)],0,0,True),SNOWB),("moustache","head",rod([(-1.5,8.1,-1.35,.1),(-.6,8.62,-1.62,.28),(.6,8.62,-1.62,.28),(1.5,8.1,-1.35,.1)]),(255,255,255)),
  ("hat_brim_cap","head",lathe([(10.75,2.75,2.75,0,.25),(11.05,2.8,2.8,0,.25),(11.3,1.8,1.8,0,.1)],0,0,True),MERD),("hat","head",rod([(0,10.7,.1,1.72),(0,12.2,.25,1.32),(.15,13.7,.7,.92),(.5,14.8,1.5,.55),(.7,15.0,2.6,.16)]),MERB),("band","head",lathe([(11.2,1.78,1.78,0,.1),(11.8,1.66,1.66,0,.12)]),STARY)]
 +[(f"star_{i+1}","head",plate(star(x,y,r,5,.42),z,z+.5),STARY) for i,(x,y,z,r) in enumerate(((0,12.6,-1.35,.62),(-.85,13.6,-.5,.34),(.95,13.4,-.55,.38)))]+[("star_tip","head",puff(.75,14.95,2.8,.36,.36),STARY)]
 +[(f"star_hem_{i+1}","body",plate(star(x,y,r,5,.42),z,z+.45),STARY) for i,(x,y,z,r) in enumerate(((-1.7,2.4,-1.85,.42),(1.7,3.0,-1.7,.36),(1.9,1.8,-2.0,.34)))]
 +[("staff","weapon",rod([(2.55,0,-1.1,.24),(2.7,3.0,-1.1,.3),(2.45,6.0,-1.1,.3),(2.75,9.4,-1.1,.34),(2.4,11.6,-1.1,.42),(1.6,13.0,-1.1,.36),(1.7,14.6,-1.1,.32),(2.9,15.2,-1.1,.27),(3.7,14.4,-1.1,.2),(3.5,13.6,-1.1,.08)]),(128,88,58)),("root_twig","weapon",rod([(2.7,9.6,-1.1,.24),(3.6,10.6,-1.0,.17),(3.8,11.6,-1.0,.05)]),(128,88,58)),("glow_orb","weapon",puff(2.75,13.5,-1.1,.78,.8),(190,220,255))],"oracle","chang_e")
# MORGAN LE FAY: emerald split over black, a mantle of raven feathers, a silver moon on her brow and a raven that rides her shoulder
whole("morgan",B.person("morgan",hip=2.8,wst=5,sh=7.7,neck=8.1,ax=2.4,lx=.88,wy=4.8,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",slim(s*2.4),[(5.0,FAIRS),(6.1,SILV),(6.9,EMERD),(99,FAIRS)]),(f"leg_{k}",f"leg_{k}",shin(s*.88,.8,3.0),[(1.8,RAVEN),(99,FAIRS)]),(f"sleeve_{k}",f"arm_{k}",plate([(s*2.0,6.3),(s*2.9,6.3),(s*3.6,3.6),(s*3.1,2.0),(s*2.5,3.8)],.2,.5),EMERD)])
 +[("gown","body",lathe([(.4,2.75,2.25,0),(1.8,2.3,1.85,0),(3.6,1.75,1.4,0),(5.1,1.3,1.0,0)],0,0,True),[(1.0,SILV),(99,EMER)]),("panel","body",plate([(-.5,4.9),(.5,4.9),(1.1,.6),(-1.1,.6)],-2.45,-1.3),RAVEN),("belt","body",lathe([(4.7,1.5,1.2,0),(5.2,1.5,1.2,0)]),SILV),("torso","body",lathe([(5.1,1.32,1.0,0),(6.8,1.72,1.28,0),(7.5,1.6,1.15,0)],0,0,True),EMER),("chest","body",lathe([(7.4,1.55,1.1,0),(8.2,1.25,1.0,0)],0,0,True),FAIRS),("necklace","body",lathe([(7.5,1.68,1.25,0),(7.8,1.6,1.2,0)]),SILV),("gem_heart","body",puff(0,7.35,-1.3,.34,.36),(120,255,170))]
 +[(f"feather_{r}_{i+1}","body",petal(math.tau*(i/(11-2*r)*.66+.5-.33),[(8.5-.3*r,1.2,.35),(7.4-.6*r,2.3+.25*r,.62),(5.6-1.3*r,2.75+.3*r,.6),(4.3-2.0*r,2.95+.2*r,.08)],cz=.25,thick=.24,squash=.86),RAVENL if (i+r)%2 else RAVEN) for r in(1,0) for i in range(12-2*r)]
 +[("head","head",head(8.1,2.8,1.3,1.34),FAIRS)]+cap((30,28,42),8.4,11.4,1.62)
 +[("hair_long","head",lathe([(2.4,.5,.3,0,2.1),(4.4,1.45,.55,0,1.95),(7.8,1.85,.7,0,1.5),(10.4,1.5,.6,0,1.1)],0,0,True),(30,28,42)),("lock_r","head",rod([(1.3,10.8,-.8,.36),(1.75,9.0,-.95,.36),(1.7,6.6,-1.25,.1)]),(30,28,42)),("lock_l","head",rod([(-1.3,10.8,-.8,.36),(-1.75,9.0,-.95,.36),(-1.7,6.6,-1.25,.1)]),(30,28,42)),
  ("circlet","head",lathe([(10.4,1.78,1.78,0,.05),(10.8,1.78,1.78,0,.05)]),SILV),("moon","head",plate([(0,10.6),(1.0,11.0),(1.75,12.2),(1.75,13.9),(1.0,12.7),(0,12.1),(-1.0,12.7),(-1.75,13.9),(-1.75,12.2),(-1.0,11.0)],-1.95,-1.55),SILV),("gem_moon","head",puff(0,11.25,-1.95,.32,.34),(120,255,170))]
 +[("owl_body","body",rod([(-2.5,8.3,.5,.3),(-2.55,9.3,.2,.68),(-2.5,10.3,-.1,.52),(-2.5,10.6,-.6,.38)]),RAVEN),("wing_perch_1","body",plate([(-3.35,10.0),(-2.9,10.2),(-2.7,8.4),(-3.3,7.2)],-.2,1.1),RAVENL),("beak","body",rod([(-2.5,10.6,-.85,.2),(-2.5,10.45,-1.6,.04)]),(150,150,150)),("bead","body",puff(-2.25,10.8,-.82,.12,.12),(120,255,170)),("bead_2","body",puff(-2.75,10.8,-.82,.12,.12),(120,255,170))]
 +[("knife","weapon",plate([(2.2,3.0),(2.6,3.0),(2.6,4.4),(2.2,4.4)],-1.2,-1.0),SILV)],"oracle","freya")
# GUINEVERE: crimson and ivory, gold crown, two long fair braids, and a banner on a pole taller than any knight in the room
IVORYG=(252,240,220)
whole("guinevere",B.person("guinevere",hip=2.7,wst=5,sh=7.6,neck=8.0,ax=2.4,lx=.86,wy=4.8,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",slim(s*2.4),[(5.0,FAIRS),(5.7,KGOLD),(99,IVORYG)]),(f"leg_{k}",f"leg_{k}",shin(s*.86,.82,2.7),CRIMD),(f"sleeve_{k}",f"arm_{k}",lathe([(3.4,.95,1.15,0,.35),(4.6,.95,1.15,0,.25),(6.4,.72,.88,0,.05)],s*2.45,0,True),[(3.9,KGOLD),(99,CRIM)])])
 +[("gown","body",lathe([(.3,2.95,2.45,0),(1.6,2.55,2.05,0),(3.6,1.85,1.45,0),(5.1,1.3,1.0,0)],0,0,True),[(1.1,KGOLD),(99,CRIM)]),("gown_front","body",plate([(-.55,5.0),(.55,5.0),(1.3,.5),(-1.3,.5)],-2.6,-1.3),IVORYG),("belt","body",lathe([(4.7,1.52,1.2,0),(5.3,1.52,1.2,0)]),KGOLD),("torso","body",lathe([(5.1,1.32,1.0,0),(6.8,1.74,1.28,0),(7.9,1.5,1.1,0)],0,0,True),CRIM),("vest","body",plate([(-.5,5.3),(.5,5.3),(1.0,7.8),(-1.0,7.8)],-1.65,-1.2),IVORYG),("necklace","body",lathe([(7.5,1.68,1.28,0),(7.9,1.55,1.2,0)]),KGOLD),
  ("cape","body",lathe([(.4,2.7,.9,0,1.8),(4.0,2.1,.6,0,1.7),(7.6,1.7,.4,0,1.2)],0,0,True),[(1.1,IVORYG),(99,CRIMD)]),("collar","body",lathe([(7.4,2.1,1.5,0,.25),(8.0,1.95,1.45,0,.3),(8.4,1.35,1.1,0,.3)],0,0,True),(255,252,246)),
  ("head","head",head(8.0,2.8,1.3,1.34),FAIRS)]+cap((248,204,104),8.4,11.3,1.62)+[(f"braid_{k}","head",rod([(s*1.35,9.8,-.4,.42),(s*1.75,8.0,-1.05,.46),(s*1.5,5.6,-1.6,.42),(s*1.4,3.6,-1.75,.3),(s*1.35,2.8,-1.75,.08)]),(248,204,104)) for s,k in SIDES]+[(f"ribbon_{k}","head",lathe([(3.5,.4,.4,0),(4.1,.4,.4,0)],s*1.42,-1.72,True),CRIM) for s,k in SIDES]
 +[("cap","head",lathe([(10.6,1.6,1.6,0,.05),(11.3,1.45,1.45,0,.05),(11.9,.8,.8,0,.05)],0,0,True),CRIM)]+coronet(10.5,1.74,6,.95,KGOLD,(222,52,72))
 +[("pole","weapon",rod([(2.4,0,-1.1,.2),(2.4,17.4,-1.1,.2)]),KGOLD),("tip","weapon",rod([(2.4,17.2,-1.1,.42),(2.4,18.8,-1.1,.04)]),KGOLD),("cloth_bar","weapon",rod([(2.3,16.6,-1.1,.17),(6.9,16.6,-1.1,.17)]),KGOLD),("cloth_banner","weapon",plate([(2.6,16.6),(6.7,16.6),(6.7,11.4),(5.65,10.0),(4.65,11.2),(3.6,10.0),(2.6,11.4)],-1.2,-1.0),CRIM),("panel_flag","weapon",plate([(3.0,16.2),(6.3,16.2),(6.3,12.0),(3.0,12.0)],-1.28,-.92),CRIMD),("crown_flag","weapon",plate([(3.6,12.9),(5.7,12.9),(5.9,15.2),(5.2,14.0),(4.65,15.5),(4.1,14.0),(3.4,15.2)],-1.38,-.82),KGOLD)],"oracle","chang_e")
# BASTET: a black cat's head with gold in the ears, white linen, a collar of turquoise and gold, a tail, and claws of bronze
CATB,CATL,TURQB,LINENB=(56,50,68),(92,84,108),(46,196,186),(252,246,230)
whole("bastet",B.person("bastet",hip=3.4,wst=5,sh=7.7,neck=8.1,ax=2.4,lx=.95,wy=4.7,wz=-1.1,extra={"tail":("body",(0,4.4,1.1)),"tail_tip":("tail",(.5,5.6,3.9))}),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",slim(s*2.4),[(5.2,CATB),(6.0,KGOLD),(6.6,TURQB),(6.9,KGOLD),(99,CATB)]),(f"leg_{k}",f"leg_{k}",shin(s*.95,.86,3.5),[(1.0,CATB),(1.6,KGOLD),(1.95,TURQB),(2.2,KGOLD),(99,CATB)])]+[(f"nail_{k}_{i+1}",f"arm_{k}",rod([(s*2.4+(i-1)*.42,4.6,-.5,.2),(s*2.4+(i-1)*.5,3.6,-1.2,.17),(s*2.4+(i-1)*.52,3.0,-1.9,.03)]),KGOLD) for i in range(3)])
 +[("skirt","body",lathe([(2.4,1.95,1.55,0),(3.8,1.85,1.45,0),(5.1,1.35,1.05,0)],0,0,True),[(2.8,KGOLD),(99,LINENB)]),("sash_end","body",plate([(-.55,5.0),(.55,5.0),(.75,1.7),(0,1.2),(-.75,1.7)],-1.85,-1.5),[(2.1,KGOLD),(99,TURQB)]),("belt","body",lathe([(4.7,1.55,1.22,0),(5.3,1.55,1.22,0)]),KGOLD),("torso","body",lathe([(5.2,1.32,1.0,0),(6.9,1.7,1.25,0),(7.9,1.45,1.08,0)],0,0,True),LINENB),
  ("collar","body",lathe([(6.9,2.15,1.6,0),(7.4,2.1,1.55,0),(8.2,1.15,1.0,0)],0,0,True),[(7.1,KGOLD),(7.45,TURQB),(7.75,KGOLD),(99,(214,70,60))]),("collar_eye","body",puff(0,6.7,-1.45,.42,.4),TURQB),
  ("head","head",lathe([(8.1,.95,.95,0),(8.9,1.5,1.4,0),(10.3,1.62,1.45,0),(11.2,1.15,1.1,0)],0,0,True),CATB),("muzzle","head",lathe([(8.5,.5,.4,0,-1.25),(9.0,.78,.6,0,-1.35),(9.5,.45,.35,0,-1.3)],0,0,True),CATL),("nose_tip","head",puff(0,9.42,-1.85,.2,.14),(226,130,140))]
 +pair(lambda s,k:[(f"ear_{k}","head",plate([(s*.35,10.6),(s*1.6,9.9),(s*1.95,13.4)],-.35,.25),CATB),(f"ear_in_{k}","head",plate([(s*.7,10.8),(s*1.45,10.4),(s*1.7,12.5)],-.5,-.2),(214,140,150)),(f"ring_{k}","head",units_more.ringed(s*1.95,11.3,-.1,.42,.13),KGOLD),(f"whisker_{k}","head",rod([(s*.5,9.1,-1.75,.05),(s*1.5,9.3,-1.8,.05),(s*2.2,9.1,-1.6,.02)]),LINENB)])
 +[("circlet","head",lathe([(10.5,1.68,1.52,0,0),(10.85,1.6,1.46,0,0)]),KGOLD),("scarab_gem","head",puff(0,10.9,-1.5,.36,.4),TURQB)]
 +[("fur_tail","tail",rod([(0,4.4,1.0,.3),(.2,4.0,2.4,.28),(.5,5.4,3.8,.26)]),CATB),("fur_tail_end","tail_tip",rod([(.5,5.4,3.8,.26),(.3,7.4,4.2,.25),(-.4,8.8,3.6,.12)]),CATB)]
 +[("grip","weapon",rod([(2.4,3.6,-1.1,.22),(2.4,5.2,-1.1,.22)]),TURQB),("sickle","weapon",plate([(2.1,5.1),(2.7,5.1),(2.8,7.0),(3.9,8.2),(4.2,10.0),(3.4,11.8),(3.5,10.0),(3.0,8.9),(2.1,7.6)],-1.25,-.95),(250,214,130))],"oracle","freya")
# LAKAPATI: a sun of ripe rice behind the head, one half dressed as a man of the fields and one as a woman, a net at the hip, a stalk of rice for a staff
PALAY,LEAFL,EARTHB,INDIGO,REDC,BROWNS=(255,214,104),(126,196,72),(150,92,56),(60,74,150),(214,64,58),(186,122,82)
whole("lakapati",B.person("lakapati",hip=3.0,wst=5,sh=7.7,neck=8.1,ax=2.5,lx=.92,wy=4.8,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",slim(s*2.5,1.06),[(5.2,BROWNS),(5.9,PALAY),(6.8,BROWNS),(7.2,PALAY),(99,BROWNS)]),(f"leg_{k}",f"leg_{k}",shin(s*.92,.9,3.2),[(1.0,BROWNS),(1.4,PALAY),(99,BROWNS)])])
 +[("skirt","body",lathe([(1.5,2.25,1.8,0),(3.4,1.9,1.5,0),(5.1,1.45,1.12,0)],0,0,True),[(1.9,PALAY),(2.7,REDC),(3.1,PALAY),(99,LEAFL)]),("flap","body",plate([(-.15,5.0),(1.35,5.0),(1.5,.9),(.7,.4),(-.1,.9)],-2.15,-1.55),[(1.5,PALAY),(99,INDIGO)]),("sash","body",lathe([(4.6,1.75,1.38,0),(5.4,1.75,1.38,0)]),REDC),("sash_end","body",plate([(-1.5,4.9),(-.7,4.9),(-1.0,1.8),(-1.8,2.3)],-2.05,-1.6),REDC),
  ("torso","body",lathe([(5.2,1.45,1.08,0),(7.0,1.85,1.32,0),(8.1,1.45,1.08,0)],0,0,True),[(7.3,INDIGO),(99,BROWNS)]),("sash_over","body",rod([(1.35,8.1,.1,.42),(1.05,7.7,-1.0,.5),(0,6.5,-1.45,.55),(-1.2,5.4,-1.1,.5),(-1.5,5.1,-.2,.4)]),LEAFL),("cord_trim","body",rod([(.75,8.0,-.95,.13),(-.35,6.75,-1.75,.16),(-1.45,5.75,-1.25,.13)]),PALAY),("necklace","body",lathe([(7.4,1.75,1.35,0),(7.85,1.6,1.25,0)]),PALAY),
  ("head","head",head(8.1,2.8,1.34,1.34),BROWNS)]+cap((40,30,38),8.4,11.4,1.64)+[("hair_long","head",lathe([(3.4,.5,.3,0,2.0),(5.2,1.35,.5,0,1.85),(8.4,1.7,.65,0,1.45),(10.4,1.5,.6,0,1.1)],0,0,True),(40,30,38)),("wreath","head",lathe([(10.3,1.8,1.8,0,.05),(10.9,1.8,1.8,0,.05)]),LEAFL)]
 +[q for i in range(9) for a in((i-4)*.36,) for q in((f"stick_{i+1}","head",rod([(math.sin(a)*1.0,10.6+math.cos(a)*.6,1.1,.14),(math.sin(a)*3.0,10.6+math.cos(a)*2.9,1.3,.12)]),LEAFL),(f"ear_shell_{i+1}","head",rod([(math.sin(a)*2.3,10.6+math.cos(a)*2.2,1.25,.18),(math.sin(a)*3.4,10.6+math.cos(a)*3.4,1.2,.44),(math.sin(a)*4.4+.25*math.sin(a),10.6+math.cos(a)*4.3,1.0,.08)]),PALAY))]
 +[(f"flower_{i+1}","head",puff(x,10.8,z,.42,.36),c) for i,(x,z,c) in enumerate(((-1.35,-1.15,WHT),(-1.75,-.4,REDC),(1.4,-1.1,WHT)))]
 +[("net_bag","body",puff(-1.9,3.9,.3,.95,1.1),(214,190,140)),("rope","body",rod([(-1.6,5.0,-.6,.12),(-2.1,4.6,.2,.12),(-1.6,5.0,1.0,.12)]),(150,110,70))]
 +[("staff","weapon",rod([(2.5,0,-1.1,.22),(2.5,9.0,-1.1,.26),(2.6,12.4,-1.1,.22),(3.2,14.4,-1.1,.16),(4.4,15.0,-1.1,.1)]),(170,150,70)),("leaf_1","weapon",plate([(2.6,8.6),(3.4,10.6),(3.7,13.2),(2.9,11.4),(2.4,9.4)],-1.25,-.95),LEAFL),("leaf_2","weapon",plate([(2.4,7.2),(1.4,9.0),(.9,11.4),(1.9,9.9),(2.6,8.2)],-1.25,-.95),LEAFL)]
 +[(f"ear_shell_s{i+1}","weapon",rod([(x,y,z,.16),(x+.5,y-.5,z,.38),(x+.75,y-1.7,z,.34),(x+.7,y-2.7,z,.06)]),PALAY) for i,(x,y,z) in enumerate(((2.9,14.0,-1.1),(3.6,14.8,-1.4),(3.6,14.8,-.8),(4.4,15.1,-1.1)))],"oracle","chang_e")
# CU CHULAINN: a boy of seventeen with hair of three colours, brown at the roots, red in the middle and gold at the tips, a crimson cloak on a gold brooch, a red spear and a small round shield
HAIR3=[(9.6,(96,58,42)),(11.6,(206,54,40)),(99,(255,206,92))]
def lock(x,z,dx,dz,h,r=.42,b=10.6):return rod([(x,b,z,r),(x+dx*.5,b+h*.55,z+dz*.5,r*.85),(x+dx,b+h,z+dz,.05)])
whole("cu_chulainn",B.person("cu_chulainn",hip=3.4,wst=5,sh=7.8,neck=8.2,ax=2.5,lx=.95,wy=4.7,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",limb(s*2.5),[(5.2,FAIRS),(6.0,KGOLD),(6.9,FAIRS),(99,WHT)]),(f"leg_{k}",f"leg_{k}",shin(s*.95,.98,3.5),[(2.2,(120,76,48)),(2.6,KGOLD),(99,FAIRS)])])
 +[("tabard","body",lathe([(2.5,2.1,1.6,0),(3.8,1.95,1.5,0),(5.1,1.55,1.2,0)],0,0,True),[(2.95,KGOLD),(3.4,CRIM),(99,WHT)]),("belt","body",lathe([(4.7,1.72,1.34,0),(5.35,1.72,1.34,0)]),(120,76,48)),("buckle","body",puff(0,5.02,-1.4,.45,.4),KGOLD),("tunic","body",lathe([(5.2,1.55,1.18,0),(7.0,1.95,1.42,0),(8.1,1.55,1.12,0)],0,0,True),WHT),("panel","body",plate([(-.36,5.4),(.36,5.4),(.42,7.9),(-.42,7.9)],-1.75,-1.3),CRIM),
  ("cape","body",lathe([(1.0,2.7,.9,0,1.6),(4.2,2.3,.65,0,1.6),(7.5,2.0,.5,0,1.25),(8.3,1.5,.4,0,1.0)],0,0,True),[(1.7,KGOLD),(99,(178,26,44))]),("mantle","body",lathe([(7.2,2.35,1.62,0,.1),(7.9,2.1,1.5,0,.12),(8.5,1.35,1.12,0,.1)],0,0,True),(200,34,50)),("brooch_ring","body",units_more.ringed(-1.05,7.6,-1.62,.55,.15),KGOLD),("brooch_gem","body",puff(-1.05,7.6,-1.7,.24,.22),(255,120,70)),
  ("head","head",head(8.2,2.8,1.36,1.36),FAIRS),("hair","head",lathe([(8.6,1.55,.95,0,.72),(10.2,1.66,1.6,0,.15),(11.3,1.28,1.3,0,.15)],0,0,True),HAIR3)]
 +[(f"spike_{i+1}","head",lock(*q),HAIR3) for i,q in enumerate(((-.9,-.8,-.7,-.5,1.7),(.1,-1.0,.5,-.6,2.0),(1.0,-.6,1.0,-.2,1.6),(-1.2,.4,-1.1,.5,1.8),(0,.3,-.2,.6,2.5,.5),(1.2,.5,1.0,.7,1.9),(-.6,1.3,-.6,1.4,1.6),(.7,1.3,.6,1.4,1.5)))]
 +[("torc","body",units_more.ringed(0,8.25,-.1,1.15,.2) if 0 else lathe([(8.05,1.3,1.15,0,0),(8.45,1.3,1.15,0,0)]),KGOLD)]
 +[("shield","arm_left",units_more.ringed(-2.75,5.2,-1.55,1.45,.28,n=16),KGOLD),("shield_face","arm_left",plate([(-2.75+1.45*math.cos(math.tau*i/14),5.2+1.45*math.sin(math.tau*i/14)) for i in range(14)],-1.7,-1.35),(178,26,44)),("shield_boss","arm_left",puff(-2.75,5.2,-1.85,.55,.5),KGOLD)]
 +[("haft","weapon",rod([(2.5,.8,-1.1,.2),(2.5,13.2,-1.1,.2)]),(170,40,40)),("cuff_haft","weapon",lathe([(12.2,.34,.34,0),(13.0,.34,.34,0)],2.5,-1.1),KGOLD),("tip","weapon",plate([(2.2,13.0),(2.8,13.0),(3.25,14.4),(2.5,16.8),(1.75,14.4)],-1.28,-.92),STL)],"oracle","set")
# RIASTRAD: the same boy in his warp spasm: twice the shoulders, skin gone red, every hair a thorn with a spark on it, a light like a blade out of his brow, the cloak in rags
RAGE,RAGED=(232,112,92),(190,58,58)
bulk=lambda c,w:lathe([(3.3,.95*w,1.05*w,0),(4.3,1.05*w,1.15*w,0),(5.4,.9*w,1.0*w,0),(6.6,1.12*w,1.2*w,0),(8.0,1.15*w,1.22*w,0),(8.7,.7*w,.8*w,0)],c,0,True)
SPIKE=[(10.6,(96,44,40)),(12.4,(214,36,36)),(99,(255,214,96))]
whole("riastrad",B.person("riastrad",hip=3.3,wst=5,sh=8.3,neck=8.5,ax=3.35,lx=1.2,wy=3.9,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",bulk(s*3.35,1.05),[(4.2,RAGED),(4.8,KGOLD),(5.5,(120,76,48)),(99,RAGE)]),(f"leg_{k}",f"leg_{k}",shin(s*1.2,1.2,3.4),[(1.6,RAGED),(2.0,KGOLD),(99,RAGE)])]+[(f"nail_{k}_{i+1}",f"arm_{k}",rod([(s*3.35+(i-1)*.55,3.5,-.6,.26),(s*3.35+(i-1)*.66,2.5,-1.2,.2),(s*3.35+(i-1)*.66,1.9,-1.8,.03)]),(255,226,170)) for i in range(3)])
 +[("tabard","body",lathe([(2.6,2.3,1.75,0),(3.9,2.15,1.65,0),(5.1,1.85,1.4,0)],0,0,True),[(3.0,CRIM),(99,(226,214,204))]),("belt","body",lathe([(4.7,2.0,1.55,0),(5.4,2.0,1.55,0)]),(120,76,48)),("buckle","body",puff(0,5.05,-1.6,.5,.45),KGOLD),
  ("torso","body",lathe([(5.2,1.85,1.4,0),(6.6,2.6,1.75,0),(7.8,2.85,1.85,0),(8.6,2.0,1.4,0),(9.0,1.2,1.0,0)],0,0,True),RAGE),("chest_mark","body",plate([(-1.7,8.0),(-.25,7.3),(-.25,6.9),(-1.9,7.3)],-2.05,-1.5),(120,20,40)),("chest_mark_b","body",plate([(1.7,8.0),(.25,7.3),(.25,6.9),(1.9,7.3)],-2.05,-1.5),(120,20,40)),
  ("cape","body",lathe([(3.0,2.9,.9,0,1.8),(5.4,2.7,.7,0,1.8),(7.9,2.4,.55,0,1.5),(8.8,1.8,.45,0,1.2)],0,0,True),(160,20,40))]
 +[(f"rag_{i+1}","body",plate([(x-.62,3.6),(x+.62,3.6),(x+.3,.7+.5*(i%2)),(x-.1,1.7)],2.3,2.6),(160,20,40)) for i,x in enumerate((-2.0,-.7,.7,2.0))]
 +[("torc","body",lathe([(8.5,1.5,1.3,0,0),(8.95,1.5,1.3,0,0)]),KGOLD),("head","head",head(8.5,2.8,1.4,1.38),RAGE),("hair","head",lathe([(9.0,1.6,.95,0,.72),(10.5,1.7,1.62,0,.15),(11.5,1.28,1.3,0,.15)],0,0,True),SPIKE)]
 +[(f"spike_{i+1}","head",lock(*q,b=11.),SPIKE) for i,q in enumerate(((-.9,-.7,-1.1,-.5,2.6,.42),(.0,-.9,.0,-.7,3.0,.42),(.9,-.7,1.1,-.5,2.6,.42),(-1.3,.2,-2.0,.2,2.4,.45),(1.3,.2,2.0,.2,2.4,.45),(-.5,.4,-.6,.5,3.8,.5),(.6,.4,.7,.5,3.6,.5),(-1.1,1.2,-1.7,1.6,2.3,.45),(1.1,1.2,1.7,1.6,2.3,.45),(0,1.4,0,2.2,2.8,.5)))]
 +[("light_blade","head",plate([(-.3,10.6),(.3,10.6),(.42,11.8),(0,14.2),(-.42,11.8)],-2.0,-1.6),(255,244,170)),("light_gem","head",puff(0,10.65,-1.75,.34,.36),(255,250,214))],"oracle","asag")
COURT="cu_chulainn riastrad arthur galahad lancelot mordred gawain bastet merlin morgan guinevere lakapati".split()
MADE=["persephone","hades"]+COURT

if __name__=="__main__":
    here=os.path.dirname(os.path.abspath(__file__));out=here+"/box";bb=here+"/bbmodel";os.makedirs(bb,exist_ok=True);conv.RATE=60.
    P.COL.update(COL)
    for n in sys.argv[1:] or MADE:
        H.now[0]=n;p=f"{bb}/{n}.bbmodel";S.build(n,p);P.colour(p,n);grit(p);conv.conv(p,f"{out}/{n}.glb")
