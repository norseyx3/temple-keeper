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
MADE=["persephone","hades"]

if __name__=="__main__":
    here=os.path.dirname(os.path.abspath(__file__));out=here+"/box";bb=here+"/bbmodel";os.makedirs(bb,exist_ok=True);conv.RATE=60.
    P.COL.update(COL)
    for n in sys.argv[1:] or MADE:
        H.now[0]=n;p=f"{bb}/{n}.bbmodel";S.build(n,p);P.colour(p,n);grit(p);conv.conv(p,f"{out}/{n}.glb")
