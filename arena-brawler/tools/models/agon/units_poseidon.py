# Poseidon's units, same sharp style as units_sharp.py, base colours from Hya's Poseidon tiles
import sys,json,base64,io,copy,math

import units_sharp as S,anim2
from PIL import Image
lathe,rod,slab,zlathe,xlathe,disc,shell,arch,arm,leg,head,limbs,person=(getattr(S,k) for k in"lathe rod slab zlathe xlathe disc shell arch arm leg head limbs person".split())
C=anim2.C;wave=anim2.wave;flat=anim2.flat
NAVY,BLUE,DEEP,TEAL,SEA,FOAM,GOLD,BRONZE,CREAM=(39,49,63),(47,71,97),(63,120,135),(83,151,153),(111,183,171),(161,185,167),(205,183,95),(157,130,87),(213,211,193)
CORAL,SKIN,DARK,WOOD,IRON,INK=(201,110,92),(187,139,76),(31,25,25),(112,80,55),(151,164,144),(31,25,25)
U,COL,EYES={}, {}, {}
def ears(P):   # cut a dented outline into triangles
    I=list(range(len(P)));ar=sum(P[i][0]*P[(i+1)%len(P)][1]-P[(i+1)%len(P)][0]*P[i][1] for i in I);sg=1 if ar>0 else -1;T=[]
    cr=lambda a,b,c:sg*((P[b][0]-P[a][0])*(P[c][1]-P[a][1])-(P[b][1]-P[a][1])*(P[c][0]-P[a][0]))
    while len(I)>3:
        best=None
        for k in range(len(I)):
            a,b,c=I[k-1],I[k],I[(k+1)%len(I)]
            if cr(a,b,c)<=1e-9 or any(min(cr(a,b,q),cr(b,c,q),cr(c,a,q))>=-1e-9 for q in I if q not in(a,b,c)):continue
            d=math.dist(P[a],P[c])
            if best is None or d<best[0]:best=(d,k,(a,b,c))
        assert best,P
        T.append(best[2]);I.pop(best[1])
    return T+[tuple(I)]
def slab(poly,axis,rows):
    cx=sum(p[0] for p in poly)/len(poly);cy=sum(p[1] for p in poly)/len(poly);m=S.M();R=[]
    for o,k in rows:R.append([(o,cx+(a-cx)*k,cy+(b-cy)*k) if axis=="x" else(cx+(a-cx)*k,cy+(b-cy)*k,o) for a,b in poly])
    n=len(poly)
    for a in range(len(R)-1):
        for i in range(n):j=(i+1)%n;m.q([R[a][i],R[a+1][i],R[a+1][j],R[a][j]])
    for t in ears(poly):m.q([R[0][i] for i in t]);m.q([R[-1][i] for i in t[::-1]])
    return m.fix()
def fin(pts,x0,x1):return slab(pts,"x",[(x0,1),(x1,1)])          # flat fin, outline in (y,z)
def plate(pts,z0,z1):return slab(pts,"z",[(z0,1),(z1,1)])        # flat shape facing front, outline in (x,y)
def sub(P,**kw):return[(n,g,kw[n]) if n in kw else(n,g,m) for n,g,m in P]
def zeus(u,*drop):return[(n,g,copy.deepcopy(m)) for n,g,m in S.U[u][1] if n not in drop]
def harpoon(x,z,y0,y1,n="harpoon"):
    return[(n,"weapon",rod([(x,y0,z,.25),(x,y1,z,.25)])),(n+"_head","weapon",plate([(x-.25,y1-.1),(x+.25,y1-.1),(x+.3,y1+.8),(x+1.0,y1+.2),(x+.75,y1+1.4),(x,y1+2.7),(x-.75,y1+1.4),(x-1.0,y1+.2),(x-.3,y1+.8)],z-.18,z+.18))]
hand=lambda cut,sleeve,trim=None:[(cut,SKIN)]+([(cut+.95,trim)] if trim else[])+[(99,sleeve)]
# TIDE RAIDER: the Hoplite's build, fin crest, scale skirt, barbed harpoon, small shell shield
P=zeus("hoplite","helmet","crest","nose_guard","shaft","spear_tip","shield")
P+=[("cap","head",lathe([(10.0,1.75,1.75,0),(11.0,1.75,1.75,0),(11.6,1.2,1.2,0)])),("cheek_right","head",fin([(8.3,-1.3),(10.2,-1.75),(10.2,.9),(8.8,.6)],1.5,1.75)),("cheek_left","head",fin([(8.3,-1.3),(10.2,-1.75),(10.2,.9),(8.8,.6)],-1.75,-1.5)),
 ("crest","head",fin([(10.6,-1.9),(12.4,-1.5),(14.2,.4),(13.0,.9),(13.4,2.4),(11.9,2.0),(11.4,3.2),(9.4,1.7)],-.22,.22)),
 ("shoulder_fin_right","arm_right",slab([(3.4,7.7),(3.4,6.4),(4.7,7.4),(4.4,8.4)],"z",[(-.5,1),(.5,1)])),("shoulder_fin_left","arm_left",slab([(-3.4,7.7),(-3.4,6.4),(-4.7,7.4),(-4.4,8.4)],"z",[(-.5,1),(.5,1)])),
 ("shield","arm_left",disc(xlathe,[(-3.75,2.1),(-4.15,2.1),(-4.15,1.4),(-4.6,.9)],5.6,-.2))]+harpoon(3.0,-1.05,.3,13.4)
U["tide_raider"]=(person("tide_raider",wy=5,wz=-1.05),P)
COL["tide_raider"]=dict(arm_right=hand(5.6,TEAL),arm_left=hand(5.6,TEAL),leg_right=[(1.1,NAVY),(2.9,TEAL),(9,SKIN)],leg_left=[(1.1,NAVY),(2.9,TEAL),(9,SKIN)],kilt=[(3.1,CORAL),(9,DEEP)],belt=NAVY,cuirass=TEAL,head=SKIN,cap=DEEP,cheek_right=DEEP,cheek_left=DEEP,crest=CORAL,shoulder_fin_right=SEA,shoulder_fin_left=SEA,shield=SEA,harpoon=WOOD,harpoon_head=IRON)
# TIDE PRIEST: the Oracle's robe, stepped conch mitre, shell collar, trident-topped staff
P=zeus("oracle","hood","staff","orb")
P+=[("collar","body",lathe([(7.3,2.35,1.8,0),(7.9,2.6,2.1,0),(8.4,1.5,1.4,0)])),("mitre","head",M:=lathe([(10.0,1.8,1.8,0),(11.4,1.8,1.8,0),(11.4,1.45,1.45,0,.1),(12.6,1.45,1.45,0,.1),(12.6,1.05,1.05,0,.25),(13.7,1.05,1.05,0,.25),(13.7,.65,.65,0,.45),(15.3,.12,.12,0,.8)],0,0,True)),
 ("veil","head",plate([(-1.75,10.6),(1.75,10.6),(1.9,7.6),(1.1,6.6),(-1.1,6.6),(-1.9,7.6)],1.45,1.8)),
 ("staff","weapon",rod([(3.0,.1,-1,.26),(3.0,12.2,-1,.26)])),("staff_fork","weapon",plate([(2.6,11.6),(3.4,11.6),(4.7,12.4),(4.7,14.6),(4.1,14.2),(4.1,12.9),(3.35,12.9),(3.35,14.6),(3.0,15.4),(2.65,14.6),(2.65,12.9),(1.9,12.9),(1.9,14.2),(1.3,14.6),(1.3,12.4)],-1.2,-.8)),("staff_pearl","weapon",lathe([(10.9,.35,.35,0),(11.3,.6,.6,0),(11.7,.35,.35,0)],3.0,-1,True))]
U["tide_priest"]=(person("tide_priest",hip=2.6,wy=5,wz=-1),P)
COL["tide_priest"]=dict(arm_right=[(5.0,SKIN),(5.6,GOLD),(99,SEA)],arm_left=[(5.0,SKIN),(5.6,GOLD),(99,SEA)],leg_right=NAVY,leg_left=NAVY,robe=[(1.2,GOLD),(9,SEA)],sash=BLUE,sash_tail=[(2.2,GOLD),(9,BLUE)],torso=SEA,head=SKIN,collar=CREAM,mitre=[(11.4,CORAL),(12.6,(224,164,146)),(13.7,CORAL),(99,(224,164,146))],veil=DEEP,staff=WOOD,staff_fork=GOLD,staff_pearl=CREAM)
# HARPOONER: the Archer's build, sea-leather cap, spare harpoons on the back, rope at the hip
P=zeus("archer","hat","hair","quiver","arrows","bow","bowstring")
P+=[("cap","head",lathe([(9.9,1.95,1.95,0),(10.5,1.95,1.95,0),(10.5,1.6,1.6,0),(11.9,1.3,1.3,0)],0,0,True)),("cap_flap","head",plate([(-1.8,10.3),(1.8,10.3),(1.95,8.2),(-1.95,8.2)],1.45,1.85)),
 ("bundle","body",rod([(-.9,4.3,1.9,.75),(.9,8.6,2.2,.75)])),("spares","body",S.M().loft([[(x+dx,y,z) for x,z in((-.6,1.85),(.6,1.85),(.6,2.55),(-.6,2.55))] for y,dx in((8.3,.8),(12.2,2.3))]).fix()),
 ("rope","body",disc(xlathe,[(-2.75,1.15),(-2.2,1.15)],4.0,-.2))]+harpoon(2.95,-1.0,.4,12.2)
U["harpooner"]=(person("harpooner",wy=5,wz=-1.0),P)
COL["harpooner"]=dict(arm_right=[(5.4,SKIN),(6.45,DARK),(99,BLUE)],arm_left=[(5.4,SKIN),(6.45,DARK),(99,BLUE)],leg_right=[(2.2,NAVY),(9,SKIN)],leg_left=[(2.2,NAVY),(9,SKIN)],tunic=[(3.2,SEA),(9,BLUE)],belt=WOOD,torso=BLUE,head=SKIN,cap=NAVY,cap_flap=NAVY,bundle=WOOD,spares=IRON,rope=CREAM,harpoon=WOOD,harpoon_head=IRON)
# SIREN: slim, fish-scale skirt that flares like a tail, hair to the waist, shell lyre
P=limbs(2.35,lambda c:lathe([(4.5,.5,.6,0),(5.3,.5,.6,0),(5.3,.58,.7,0),(5.8,.58,.7,0),(5.8,.5,.6,0),(7.8,.62,.75,0)],c,0,True),.8,lambda c:leg(c,2.4,.5,.7))
P+=[("tail_skirt","body",lathe([(.5,2.7,1.9,0),(1.3,2.3,1.6,0),(2.4,1.45,1.15,0),(4.9,1.75,1.25,0)],0,0,True)),("shell_belt","body",lathe([(4.7,1.95,1.45,0),(5.3,1.95,1.45,0)])),("torso","body",lathe([(5.2,1.45,1.05,0),(6.9,1.75,1.3,0),(7.9,1.5,1.1,0)],0,0,True)),
 ("head","head",head(7.9,2.9,1.35,1.35)),("hair","head",lathe([(8.6,1.65,1.05,0,.75),(10.2,1.65,1.75,0,.1),(11.3,1.25,1.3,0,.15)],0,0,True)),("hair_long","head",plate([(-1.7,10.4),(1.7,10.4),(2.0,6.8),(1.5,4.0),(.6,4.6),(0,3.4),(-.7,4.5),(-1.5,3.8),(-2.0,6.8)],1.5,2.3)),
 ("shell_clip","head",plate([(1.0,10.2),(1.7,9.9),(2.1,10.9),(1.5,11.6),(.8,11.1)],-1.95,-1.6)),
 ("lyre","weapon",plate([(-3.3,4.6),(-1.7,4.6),(-1.2,5.6),(-1.0,7.8),(-1.5,7.9),(-1.8,6.1),(-3.2,6.1),(-3.5,7.9),(-4.0,7.8),(-3.8,5.6)],-1.55,-1.05)),("lyre_bar","weapon",lathe([(7.2,1.4,.12,0),(7.55,1.4,.12,0)],-2.5,-1.3)),("strings","weapon",plate([(-2.95,6.0),(-2.05,6.0),(-2.05,7.3),(-2.95,7.3)],-1.35,-1.25))]
U["siren"]=(person("siren",hip=2.4,wst=5,sh=7.4,neck=7.9,ax=2.35,lx=.8,wy=4.8,wz=-1.3,wside=-1),P)
COL["siren"]=dict(arm_right=[(5.3,SKIN),(5.8,GOLD),(99,SKIN)],arm_left=[(5.3,SKIN),(5.8,GOLD),(99,SKIN)],leg_right=DEEP,leg_left=DEEP,tail_skirt=[(1.2,SEA),(99,TEAL)],shell_belt=GOLD,torso=[(7.2,CORAL),(99,SKIN)],head=SKIN,hair=(66,128,106),hair_long=(66,128,106),shell_clip=CORAL,lyre=CREAM,lyre_bar=GOLD,strings=GOLD)
# WALL BREAKER: heavy build, barnacle shoulder plates, two-handed coral maul
P=limbs(3.6,lambda c:lathe([(4.2,1.0,1.2,0),(5.6,1.0,1.2,0),(5.6,.85,1.0,0),(7.6,1.0,1.2,0),(9.0,1.1,1.25,0)],c,0,True),1.35,lambda c:lathe([(0,1.05,1.45,0,-.15),(1.2,1.0,1.25,0,-.05),(1.2,.85,1.05,0),(3.8,.95,1.1,0)],c,0,True))
P+=[("kilt","body",lathe([(2.8,2.9,2.0,0),(5.4,2.5,1.7,0)])),("belt","body",lathe([(4.9,2.75,1.95,0),(5.7,2.75,1.95,0)])),("torso","body",lathe([(5.5,2.35,1.65,0),(7.6,2.75,1.95,0),(9.3,2.3,1.5,0)],0,0,True)),
 ("pauldron_right","arm_right",lathe([(7.7,1.5,1.7,0),(8.6,1.5,1.7,0),(9.6,.9,1.0,0)],3.75,0,True)),("pauldron_left","arm_left",lathe([(7.7,1.5,1.7,0),(8.6,1.5,1.7,0),(9.6,.9,1.0,0)],-3.75,0,True)),
 ("head","head",head(9.2,2.8,1.5,1.5)),("helm","head",lathe([(10.9,1.85,1.85,0),(11.6,1.85,1.85,0),(12.6,1.2,1.2,0)],0,0,True)),("helm_ridge","head",fin([(11.3,-2.1),(12.9,-1.4),(13.3,.4),(12.9,1.6),(11.3,2.1)],-.3,.3)),("jaw_guard","head",lathe([(9.1,1.75,.5,0),(9.9,1.75,.5,0)],0,-1.35)),
 ("maul_handle","weapon",rod([(3.8,.8,-1.5,.35),(3.8,11.0,-1.5,.35)])),("maul_head","weapon",zlathe([(-3.9,10.6,1.0,1.0,0),(-3.0,10.6,1.35,1.35,0),(0,10.6,1.35,1.35,0),(.9,10.6,1.0,1.0,0)],3.8)),
 ("coral_spike_top","weapon",lathe([(11.7,.5,.5,0),(13.2,.15,.15,0)],3.8,-1.0,True)),("coral_spike_front","weapon",zlathe([(-5.0,10.8,.15,.15,0),(-3.7,10.6,.55,.55,0)],3.8))]
U["wall_breaker"]=(person("wall_breaker",hip=3.7,wst=5.5,sh=8.7,neck=9.2,ax=3.6,lx=1.35,wy=4.8,wz=-1.5),P)
COL["wall_breaker"]=dict(arm_right=[(5.6,SKIN),(99,DEEP)],arm_left=[(5.6,SKIN),(99,DEEP)],leg_right=[(1.2,NAVY),(99,DEEP)],leg_left=[(1.2,NAVY),(99,DEEP)],kilt=[(3.4,SEA),(99,BLUE)],belt=WOOD,torso=DEEP,pauldron_right=FOAM,pauldron_left=FOAM,head=SKIN,helm=NAVY,helm_ridge=SEA,jaw_guard=NAVY,maul_handle=WOOD,maul_head=CORAL,coral_spike_top=(224,164,146),coral_spike_front=(224,164,146))
# POSEIDON: Zeus's body, taller spiked crown, longer forked beard, trident
P=zeus("zeus","crown","bolt_top","bolt_bottom","sash","beard")
P+=[("beard","head",plate([(-1.9,14.8),(1.9,14.8),(1.75,12.9),(1.3,10.9),(.7,11.5),(0,10.2),(-.7,11.5),(-1.3,10.9),(-1.75,12.9)],-2.75,-1.6)),("crown","head",lathe([(16.4,2.6,2.3,0,.3),(17.2,2.6,2.3,0,.3)])),
 ("scale_sash","body",slab([(2.2,8.2),(.2,8.2),(-3.1,12.0),(-2.9,13.2),(-1.6,13.4)],"z",[(-2.3,1),(-1.6,1)])),
 ("shell_clasp","body",plate([(-2.9,12.0),(-1.9,11.7),(-1.3,12.5),(-1.8,13.5),(-2.8,13.4),(-3.3,12.7)],-2.75,-2.2)),
 ("trident","weapon",rod([(4.25,.3,-2.1,.3),(4.25,17.4,-2.1,.3)])),("trident_fork","weapon",plate([(3.8,16.6),(4.7,16.6),(6.4,17.4),(6.4,19.6),(6.7,19.6),(6.05,21.2),(5.4,19.6),(5.7,19.6),(5.7,18.1),(4.6,18.1),(4.6,20.4),(4.95,20.4),(4.25,22.2),(3.55,20.4),(3.9,20.4),(3.9,18.1),(2.8,18.1),(2.8,19.6),(3.1,19.6),(2.45,21.2),(1.8,19.6),(2.1,19.6),(2.1,17.4)],-2.35,-1.85))]
for i,(x,z,h) in enumerate(((0,-1.75,3.0),(-2.2,-1.4,2.0),(2.2,-1.4,2.0),(-2.2,2.0,2.0),(2.2,2.0,2.0))):P.append((f"crown_spike_{i+1}","head",lathe([(17.1,.42,.42,0),(17.1+h,.1,.1,0)],x,z,True)))
U["poseidon"]=(person("poseidon",hip=5.2,wst=8,sh=12.4,neck=13.3,ax=4.0,lx=1.5,wy=7.3,wz=-2.1),P)
COL["poseidon"]=dict(arm_right=[(8.4,SKIN),(9.7,GOLD),(99,SKIN)],arm_left=[(8.4,SKIN),(9.7,GOLD),(99,SKIN)],leg_right=[(1.2,BRONZE),(99,SKIN)],leg_left=[(1.2,BRONZE),(99,SKIN)],robe=[(2.4,GOLD),(3.4,SEA),(99,DEEP)],belt=GOLD,torso=SKIN,cape=[(2.6,SEA),(99,BLUE)],head=SKIN,hair=FOAM,beard=FOAM,crown=GOLD,scale_sash=TEAL,shell_clasp=CREAM,trident=BRONZE,trident_fork=GOLD,**{f"crown_spike_{i}":CORAL if i==1 else GOLD for i in range(1,6)})
# HIPPOCAMP RIDER: sea-horse mount with flippers and a curled fish tail
P=[("mount","horse",zlathe([(-4.6,5.2,1.3,1.6,0),(-3.4,5.0,2.0,2.4,0),(1.6,4.4,1.9,2.1,0),(4.2,3.6,1.4,1.6,0)])),
 ("neck","neck",rod([(0,5.6,-3.6,1.5),(0,8.4,-5.6,1.2),(0,10.6,-5.9,1.0)])),("mount_head","neck",zlathe([(-9.6,10.3,.75,.7,0),(-7.6,10.7,1.0,1.05,0),(-5.2,11.2,1.15,1.3,0)])),("mane","neck",fin([(6.2,-1.6),(8.2,-3.2),(9.6,-3.0),(10.6,-3.8),(12.2,-3.4),(13.4,-5.4),(11.6,-6.2),(9.0,-5.0)],-.25,.25)),
 ("ear_right","neck",fin([(11.9,-5.2),(13.3,-4.2),(12.0,-4.4)],.7,1.05)),("ear_left","neck",fin([(11.9,-5.2),(13.3,-4.2),(12.0,-4.4)],-1.05,-.7)),
 ("flipper_right","flipper_right",slab([(1.6,4.8),(1.6,3.0),(3.6,.2),(4.8,.2),(3.4,3.2)],"z",[(-3.9,1),(-2.7,1)])),("flipper_left","flipper_left",slab([(-1.6,4.8),(-1.6,3.0),(-3.6,.2),(-4.8,.2),(-3.4,3.2)],"z",[(-3.9,1),(-2.7,1)])),
 ("tail_base","tail",rod([(0,3.7,3.6,1.45),(0,2.0,6.0,1.15),(0,1.6,7.8,.9)])),("tail_tip","tail_tip",rod([(0,1.6,7.4,.88),(0,3.0,9.4,.65),(0,5.0,9.8,.45)])),("tail_fin","tail_tip",plate([(-.4,4.6),(.4,4.6),(2.8,7.6),(.9,6.7),(0,7.4),(-.9,6.7),(-2.8,7.6)],9.5,9.95)),
 ("saddle","body",lathe([(6.6,2.2,1.9,0),(7.4,1.9,1.6,0)],0,0,True)),("torso","body",lathe([(7.2,1.55,1.15,0),(9.4,1.8,1.35,0),(10.4,1.5,1.05,0)],0,0,True)),
 ("arm_right","arm_right",lathe([(7.0,.5,.65,0),(7.9,.5,.65,0),(7.9,.7,.85,0),(10.2,.65,.8,0)],2.35,0,True)),("arm_left","arm_left",lathe([(7.0,.5,.65,0),(7.9,.5,.65,0),(7.9,.7,.85,0),(10.2,.65,.8,0)],-2.35,0,True)),
 ("leg_right","leg_right",lathe([(2.6,.6,1.1,0,-.4),(3.5,.6,.9,0,-.3),(7.3,.75,1.0,0)],2.5,0,True)),("leg_left","leg_left",lathe([(2.6,.6,1.1,0,-.4),(3.5,.6,.9,0,-.3),(7.3,.75,1.0,0)],-2.5,0,True)),
 ("head","head",head(10.3,2.8,1.35,1.35)),("cap","head",lathe([(12.1,1.6,1.6,0),(12.9,1.6,1.6,0),(13.5,1.1,1.1,0)],0,0,True)),("crest","head",fin([(12.5,-1.7),(14.2,-.9),(15.2,.6),(14.0,1.0),(13.9,2.2),(12.0,1.7)],-.2,.2))]
P+=[("lance","weapon",rod([(2.5,3.0,-1.1,.26),(2.5,17.0,-1.1,.26)])),("lance_tip","weapon",lathe([(16.8,.5,.4,0),(17.6,.7,.35,0),(19.6,.1,.1,0)],2.5,-1.1,True))]
H="hippocamp_rider"
U[H]=({H:(None,(0,0,0)),"horse":(H,(0,4.4,0)),"neck":("horse",(0,5.8,-3.4)),"flipper_right":("horse",(1.6,4.2,-3.3)),"flipper_left":("horse",(-1.6,4.2,-3.3)),"tail":("horse",(0,3.7,3.6)),"tail_tip":("tail",(0,1.6,7.6)),
 "body":("horse",(0,7.0,0)),"head":("body",(0,10.3,0)),"arm_right":("body",(2.35,9.8,0)),"arm_left":("body",(-2.35,9.8,0)),"weapon":("arm_right",(2.5,7.4,-1.1)),"leg_right":("body",(2.4,7.0,0)),"leg_left":("body",(-2.4,7.0,0))},P)
COL[H]=dict(mount=TEAL,neck=TEAL,mount_head=TEAL,mane=CORAL,ear_right=SEA,ear_left=SEA,flipper_right=SEA,flipper_left=SEA,tail_base=TEAL,tail_tip=DEEP,tail_fin=CORAL,saddle=NAVY,torso=BLUE,arm_right=[(7.9,SKIN),(99,BLUE)],arm_left=[(7.9,SKIN),(99,BLUE)],leg_right=[(3.5,NAVY),(99,BLUE)],leg_left=[(3.5,NAVY),(99,BLUE)],head=SKIN,cap=DEEP,crest=SEA,lance=WOOD,lance_tip=IRON)
# TIDEWYRM: coils on the ground, raised neck, crested head
seg=lambda pts:rod(pts)
P=[("coil","body",zlathe([(-2.6,2.6,2.2,2.6,0),(-1.6,2.9,3.0,2.9,0),(2.4,2.7,2.9,2.7,0),(3.4,2.4,2.2,2.3,0)])),("belly_fin","body",fin([(5.2,-.4),(7.0,1.4),(5.6,1.6),(6.2,3.2),(4.6,3.0)],-.25,.25)),
 ("tail_1","tail",rod([(0,2.3,2.6,2.2),(.9,2.0,5.4,1.95)])),("tail_2","tail_mid",rod([(.8,2.0,5.0,1.75),(-.6,1.6,8.4,1.45)])),("tail_3","tail_tip",rod([(-.5,1.6,8.0,1.25),(.5,1.2,11.0,.85),(.4,1.4,13.0,.4)])),("tail_fin","tail_tip",plate([(-.1,1.1),(.9,1.1),(3.0,3.9),(1.2,3.1),(.4,4.4),(-.4,3.1),(-2.2,3.9)],12.4,12.9)),
 ("neck_low","neck",rod([(0,3.4,-.6,2.35),(0,9.0,.6,2.0)])),("neck_high","neck_top",rod([(0,8.4,.5,1.8),(0,15.0,-1.2,1.5),(0,18.4,-1.6,1.45)])),("neck_fin","neck_top",fin([(9.0,2.0),(11.0,3.8),(11.8,2.2),(14.0,3.2),(14.6,1.3),(17.0,1.9),(17.2,-.2),(10.0,1.0)],-.25,.25)),
 ("head","head",zlathe([(-8.0,18.6,1.15,.7,0),(-6.4,19.0,1.5,1.1,0),(-3.4,19.6,2.2,1.7,0),(.2,19.5,2.0,1.6,0)])),("jaw","jaw",zlathe([(-7.3,17.5,.95,.35,0),(-3.0,17.6,1.7,.5,0),(-1.2,17.8,1.5,.5,0)])),
 ("crest","head",fin([(20.8,-4.0),(22.4,-2.6),(24.6,-.4),(23.0,.4),(23.4,2.4),(21.4,1.8),(20.0,2.6),(18.8,.1)],-.25,.25)),("frill_right","head",slab([(1.9,20.6),(1.9,18.2),(4.6,17.2),(3.9,19.0),(5.2,20.4),(3.8,20.8),(4.2,22.2)],"z",[(-1.0,1),(-.5,1)])),("frill_left","head",slab([(-1.9,20.6),(-1.9,18.2),(-4.6,17.2),(-3.9,19.0),(-5.2,20.4),(-3.8,20.8),(-4.2,22.2)],"z",[(-1.0,1),(-.5,1)])),
 ("eye_right","head",lathe([(19.7,.25,.55,0),(20.5,.25,.55,0)],1.95,-4.0)),("eye_left","head",lathe([(19.7,.25,.55,0),(20.5,.25,.55,0)],-1.95,-4.0))]
W="tidewyrm"
U[W]=({W:(None,(0,0,0)),"body":(W,(0,2.6,0)),"tail":("body",(0,2.4,2.6)),"tail_mid":("tail",(.8,2.0,5.2)),"tail_tip":("tail_mid",(-.5,1.6,8.2)),"neck":("body",(0,3.4,-.4)),"neck_top":("neck",(0,8.7,.5)),"head":("neck_top",(0,18.3,-1.4)),"jaw":("head",(0,17.9,-1.4))},P)
COL[W]=dict(coil=[(1.6,FOAM),(99,DEEP)],belly_fin=CORAL,tail_1=[(1.0,FOAM),(99,DEEP)],tail_2=[(.9,FOAM),(99,DEEP)],tail_3=DEEP,tail_fin=CORAL,neck_low=DEEP,neck_high=DEEP,neck_fin=CORAL,head=DEEP,jaw=FOAM,crest=CORAL,frill_right=SEA,frill_left=SEA,eye_right=GOLD,eye_left=GOLD)
S.U.update(U)
# ---------- animations ----------
ZC=anim2.clips;L=lambda *k:C(list(k))
ALIAS={"tide_raider":"hoplite","tide_priest":"oracle","tide_digger":"acolyte","wall_breaker":"cyclops","poseidon":"zeus"}
FELL=.6
def fall(up,ax="rx",a=90):
    c=C([(0,0,0),(.14,-5*(a/90),0),(.36,a*.2,a*2.2),(.62,a,a*3.6),(.72,a*.92,0),(.82,a,0),(1.2,a,0)]);c.hard=(.62,-a*1.2);return{ax:c,"py":C([(0,0,0),(.14,-.05,0),(.62,up,.5),(1.2,up,0)])}
def clips(n,G):
    if n in ALIAS:return ZC(ALIAS[n],G)
    hold=lambda want,*bs:{"rx":anim2.minus(want,*bs)}
    if n=="harpooner":   # spear drill from the Hoplite; the attack is an overhand throw
        A=ZC("hoplite",G);T=.7;ar,bo=L((0,0),(.18,172),(.31,70),(.4,62),(T,0)),L((0,0),(.18,10),(.31,-16),(.41,-12),(T,0))
        A["attack"]=(T,0,{"arm_right":{"rx":ar},"arm_left":{"rx":L((0,0),(.18,70),(.32,-12),(T,0))},"body":{"rx":bo,"ry":L((0,0),(.18,-14),(.31,12),(.41,9),(T,0))},"head":{"rx":L((0,0),(.18,-4),(.33,8),(T,0)),"ry":L((0,0),(.18,9),(.31,-8),(T,0))},"leg_right":{"rx":L((0,0),(.31,-10),(.41,-10),(T,0))},"leg_left":{"rx":L((0,0),(.31,10),(.41,10),(T,0))},"weapon":hold(L((0,0),(.18,-84),(.31,-94),(.4,-90),(T,0)),ar,bo)});return A
    if n=="siren":       # lyre held up in the left hand, right hand plays
        A=ZC("supplicant",dict(G));out={}
        for c,(T,lp,tr) in A.items():
            tr=dict(tr)
            if c=="die":tr["weapon"]={"rx":flat(T,0)}
            else:
                up=48;b=tr["body"]["rx"]
                if c in("idle","walk"):la=wave(T,up,2,.1);ra=wave(T,36,7,.1,3 if c=="idle" else 2);tr["arm_right"]={"rx":ra,"rz":wave(T,-9,6,.2,3 if c=="idle" else 2)}
                elif c=="work":la=wave(T,up+6,3);tr["body"]={"rx":wave(T,3,3),"rz":wave(T,0,3,.25)};b=tr["body"]["rx"];tr["arm_right"]={"rx":wave(T,46,10,0,4),"rz":wave(T,-10,8,.2,4)};tr["head"]={"rx":wave(T,8,5),"ry":wave(T,0,6,.25)}
                else:   # the song: draw breath, lean out, sweep the arm at the target
                    T=.8;la=L((0,up),(.2,up+16),(.36,up-6),(T,up));tr["body"]={"rx":L((0,0),(.2,9),(.36,-12),(.5,-10),(T,0))};b=tr["body"]["rx"];tr["arm_right"]={"rx":L((0,36),(.2,60),(.38,104),(.52,98),(T,36)),"rz":L((0,-9),(.2,-24),(.38,14),(.52,12),(T,-9))};tr["head"]={"rx":L((0,0),(.2,12),(.38,16),(.52,12),(T,0))};tr["leg_right"]={"rx":L((0,0),(.36,-4),(T,0))};tr["leg_left"]={"rx":L((0,0),(.36,4),(T,0))}
                if c=="walk":tr["leg_right"]={"rx":wave(T,0,7)};tr["leg_left"]={"rx":wave(T,0,7,.5)}
                tr["arm_left"]={"rx":la};tr["weapon"]=hold(flat(T,0),la,b)
            out[c]=(T,lp,{g:t for g,t in tr.items() if t})
        return out
    A={}
    if n=="hippocamp_rider":
        for c,T,s in(("idle",2.4,1),("walk",.9,2.6)):
            w=c=="walk";hr=wave(T,0,1.2*s,0);br=wave(T,-4 if w else -1,-1.4*s,.08);ar=wave(T,14,3*s,.15)
            A[c]=(T,1,{"root":{"py":wave(T,.1*s,.1*s)},"horse":{"rx":hr},"neck":{"rx":wave(T,-4 if w else 0,2.6*s,.15)},"tail":{"ry":wave(T,0,5*s,.2),"rx":wave(T,0,2*s,.1)},"tail_tip":{"ry":wave(T,0,9*s,.38),"rx":wave(T,0,3*s,.25)},
              "flipper_right":{"rx":wave(T,0,8*s),"rz":wave(T,2,4*s,.2)},"flipper_left":{"rx":wave(T,0,8*s,.5 if w else 0),"rz":wave(T,-2,-4*s,.2)},"body":{"rx":br},"head":{"rx":wave(T,1,1.3*s,.2),**({} if w else{"ry":wave(T,0,5,.3)})},"arm_right":{"rx":ar},"arm_left":{"rx":wave(T,46,3*s,.12)},"leg_right":{"rx":wave(T,8,1.5*s)},"leg_left":{"rx":wave(T,8,1.5*s)},"weapon":hold(flat(T,-22 if w else -6),ar,br,hr)})
        for c,T,lp in(("work",1.0,1),("attack",.6,0)):
            k=T/.6 if lp else 1;z=lambda a,b,cc,d=None:L((0,a),(.13*k,b),(.26*k,cc),(.35*k,cc*.9 if d is None else d),(T,a))
            base=30 if lp else 14;ar,br,hr=z(base,-6,82,76),z(-1,6,-11),z(0,8,-6)
            A[c]=(T,lp,{"horse":{"rx":hr},"neck":{"rx":z(0,-6,8)},"tail":{"rx":z(0,-6,8)},"tail_tip":{"rx":z(0,-10,14)},"flipper_right":{"rx":z(0,26,-14)},"flipper_left":{"rx":z(0,26,-14)},"body":{"rx":br,"ry":z(0,-9,9)},"head":{"rx":z(1,-3,8)},"arm_right":{"rx":ar},"arm_left":{"rx":z(46,54,40)},"leg_right":{"rx":z(8,12,4)},"leg_left":{"rx":z(8,12,4)},"weapon":hold(z(-70 if lp else -6,-76,-93,-90),ar,br,hr)})
        t={"root":fall(1.9,"rz"),"neck":{"rx":L((0,0),(.2,10),(.62,-22),(1.2,-14))},"tail":{"ry":L((0,0),(.4,18),(.8,-8),(1.2,4))},"tail_tip":{"ry":L((0,0),(.45,26),(.85,-10),(1.2,6))},"body":{"rx":L((0,0),(.15,-10),(.62,12),(1.2,6))},"head":{"rx":L((0,0),(.15,-12),(.62,14),(.8,-4),(1.2,0))}}
        for g,a in(("arm_right",50),("arm_left",70),("leg_right",18),("leg_left",24),("flipper_right",30),("flipper_left",-20)):t[g]={"rx":L((0,0),(.2,a*.6),(.62,a),(.78,a*.1),(1.2,a*.2))}
        t["weapon"]={"rx":L((0,0),(.62,20),(1.2,8))};A["die"]=(1.2,0,t);return A
    # tidewyrm: one wave runs from the tail to the head
    for c,T,s in(("idle",2.8,1),("walk",1.2,2.2),("work",1.6,1.5)):
        A[c]=(T,1,{"body":{"ry":wave(T,0,2.5*s)},"tail":{"ry":wave(T,0,7*s,.15)},"tail_mid":{"ry":wave(T,0,10*s,.32)},"tail_tip":{"ry":wave(T,0,14*s,.5),"rx":wave(T,3,3,.3)},"neck":{"rx":wave(T,-2*s,2*s,.1) if c!="work" else wave(T,-8,9),"rz":wave(T,0,2.5*s,.2)},"neck_top":{"rx":wave(T,-1*s,2.5*s,.22) if c!="work" else wave(T,-10,14,.08),"rz":wave(T,0,3*s,.35)},"head":{"rx":wave(T,3*s,3*s,.4),"ry":wave(T,0,3*s,.5)},"jaw":{"rx":wave(T,-5,4,.1) if c!="work" else wave(T,-13,12,.45)}})
    T=.9;A["attack"]=(T,0,{"body":{"rx":L((0,0),(.22,4),(.36,-5),(T,0))},"tail":{"ry":L((0,0),(.24,14),(.42,-10),(T,0))},"tail_mid":{"ry":L((0,0),(.28,18),(.48,-14),(T,0))},"tail_tip":{"ry":L((0,0),(.32,24),(.54,-18),(T,0))},"neck":{"rx":L((0,0),(.22,18),(.36,-30),(.48,-26),(T,0))},"neck_top":{"rx":L((0,0),(.22,24),(.37,-42),(.49,-36),(T,0))},"head":{"rx":L((0,0),(.22,-26),(.37,48),(.5,42),(T,0))},"jaw":{"rx":L((0,0),(.2,-34),(.33,-38),(.39,2),(.5,0),(T,0))}})
    T=1.2;n1=L((0,0),(.14,10),(.4,-20),(.64,-62),(.74,-56),(.86,-62),(T,-62));A["die"]=(T,0,{"body":{"rz":L((0,0),(.2,-6),(.64,14),(T,12))},"neck":{"rx":n1,"rz":L((0,0),(.3,10),(.64,24),(T,24))},"neck_top":{"rx":L((0,0),(.2,16),(.64,-26),(.76,-20),(T,-24))},"head":{"rx":L((0,0),(.18,-22),(.5,30),(.64,72),(.76,64),(T,70)),"rz":L((0,0),(.64,8),(T,10))},"jaw":{"rx":L((0,0),(.18,-36),(.64,-12),(T,-8))},"tail":{"ry":L((0,0),(.3,16),(.6,-10),(T,2))},"tail_mid":{"ry":L((0,0),(.35,20),(.7,-12),(T,4))},"tail_tip":{"ry":L((0,0),(.4,26),(.8,-10),(T,6))}});return A
anim2.clips=clips
# ---------- build, then colour ----------
def colour(path,n):
    b=json.load(open(path));t=b["textures"][0];im=Image.open(io.BytesIO(base64.b64decode(t["source"].split(",")[1]))).convert("RGBA");px=im.load();cols=COL[n];miss={p[0] for p in S.U[n][1]}^set(cols)
    assert not miss,(n,miss)
    f=lambda c,k:tuple(max(0,min(255,round(v*k))) for v in c)+(255,);done=set();eyes=0
    for e in b["elements"]:
        spec=cols[e["name"]];bands=spec if isinstance(spec,list) else[(1e9,spec)];o=e["origin"];ys=[v[1]+o[1] for v in e["vertices"].values()];lo,hi=min(ys),max(ys)
        for (nm,k),(x0,y0,w,h) in S.LAY[n].items():
            if nm!=e["name"]:continue
            for j in range(h):
                y=hi-(j+.5)/h*(hi-lo) if k in("north","south","east","west") else hi-1e-6 if k in("up","in") else lo+1e-6
                c=next(c for m,c in bands if y<m)
                for i in range(w):
                    px[x0+i,y0+j]=f(c,.5) if k=="in" else f(c,1)
            if nm=="head" and k=="north" and n!="tidewyrm":   # two eyes like Hya's acolyte
                m=w//2;r=y0+max(1,round(h*.42))
                for x in(m-2,m+1):
                    for y in(r,r+1):px[x0+x,y]=INK+(255,)
    q=io.BytesIO();im.save(q,"PNG");t["source"]="data:image/png;base64,"+base64.b64encode(q.getvalue()).decode();json.dump(b,open(path,"w"),separators=(",",":"))
def digger(out):
    b=json.load(open("/tmp/u/sharp/acolyte.bbmodel"));t=b["textures"][1];im=Image.open(io.BytesIO(base64.b64decode(t["source"].split(",")[1]))).convert("RGBA");px=im.load();seen=set()
    lum=lambda c:.3*c[0]+.59*c[1]+.11*c[2];hue=lambda c:"teal" if c[2]>c[0]+25 else"cream" if c[1]>c[0]*.86 and c[0]>150 and c[2]>95 else"brown" if c[0]<165 and c[0]>c[2] else"other"
    BASE={"cream":(207,199,136),"teal":(83,151,153),"brown":(143,100,67),"belt":(92,58,44)}
    for e in b["elements"]:
        for f in e["faces"].values():
            u=[f["uv"][k] for k in f["vertices"]];x0,x1=int(min(p[0] for p in u)*2),math.ceil(max(p[0] for p in u)*2);y0,y1=int(min(p[1] for p in u)*2),math.ceil(max(p[1] for p in u)*2)
            for y in range(y0,min(64,y1)):
                for x in range(x0,min(64,x1)):
                    if(x,y) in seen or px[x,y][3]==0:continue
                    seen.add((x,y));c=px[x,y][:3];n=e["name"];h=hue(c);to=None
                    if n=="hood":to,bs=DEEP,"brown"
                    elif n=="belt" and h=="brown":to,bs=NAVY,"belt"
                    elif h=="cream" and n!="pick_head":to,bs=FOAM,"cream"
                    elif h=="teal":to,bs=CORAL,"teal"
                    elif n.startswith("leg") and h=="brown":to,bs=BLUE,"brown"
                    if to:k=lum(c)/lum(BASE[bs]);px[x,y]=tuple(max(0,min(255,round(v*k))) for v in to)+(255,)
    q=io.BytesIO();im.save(q,"PNG");t=b["textures"][1];t["source"]="data:image/png;base64,"+base64.b64encode(q.getvalue()).decode();t["name"]="tide_digger.png";t.pop("relative_path",None);t["path"]="";t["uuid"]="7d1de600-0000-4000-8000-000000000001"
    b["textures"][0].pop("relative_path",None);b["textures"][0]["path"]="";b["name"]="tide_digger"
    for g in b["groups"]:
        if g["name"]=="acolyte":g["name"]="tide_digger"
    for a in b["animations"]:
        for x in a["animators"].values():
            if x["name"]=="acolyte":x["name"]="tide_digger"
    json.dump(b,open(out,"w"),separators=(",",":"))
if __name__=="__main__":
    for n in U:p=f"/tmp/p/m/{n}.bbmodel";S.build(n,p);colour(p,n)
    digger("/tmp/p/m/tide_digger.bbmodel")
