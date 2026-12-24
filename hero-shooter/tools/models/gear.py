"""What each fighter wears and carries, beyond the plain shapes in units_heroes.py and units_more.py. Old units; see rich.py."""
import sys,math
H=sys.modules.get("units_heroes") or sys.modules["__main__"]
globals().update({k:v for k,v in vars(H).items() if not k.startswith("__")})
import rich,units_more as X
from rich import STYLE,SKINS,CULT,FACE,DECAL,GLYPH,BUILD
both,ringed,slab=X.both,X.ringed,X.slab
globals().update({k:v for k,v in vars(X).items() if k.isupper() and k not in globals()})
# ---------- helpers ----------
def add(n,parts,**c):
    U[n][1].extend(parts)
    for k,v in c.items():
        if k.endswith("_2") and any(p[0]==k[:-2]+"_right" for p in U[n][1]):COL[n][k[:-2]+"_right"]=v;COL[n][k[:-2]+"_left"]=v
        else:COL[n][k]=v
def drop(n,*names):
    U[n][1][:]=[p for p in U[n][1] if p[0] not in names]
    for k in names:COL[n].pop(k,None)
def tone(n,new,*old):     # a skin of their own
    f=lambda c:new if tuple(c) in [tuple(o) for o in old] else c
    for k,v in COL[n].items():COL[n][k]=[(y,f(c)) for y,c in v] if isinstance(v,list) else f(v)
    SKINS[n]=[new]
def box(x0,x1,y0,y1,z0,z1):return slab([(x0,y0),(x1,y0),(x1,y1),(x0,y1)],"z",[(z0,1),(z1,1)])
def cut(*r,x=0,z=0):return lathe(list(r),x,z,True)      # hard-cornered block from rows of (y, half width, half depth, 0[, z shift])
def anatomy(n,skin,y=8.0,w=1.35,ears=True,nose=True,hands=True):
    A=[]
    if nose:A.append(("nose","head",cut((y+w*.86,.24*w/1.35,.22,0),(y+w*1.02,.24*w/1.35,.26,0),(y+w*1.38,.1,.08,0),z=-w-.12)))
    if ears:A+=both("ear_skin","head",lambda s:box(min(s*w,s*(w+.22)),max(s*w,s*(w+.22)),y+w*.85,y+w*1.4,-.15,.3))
    A.append(("neck_skin","body",cut((y-.9,w*.62,w*.6,0),(y+.35,w*.56,w*.55,0))))
    add(n,A,neck_skin=skin,**({"nose":skin} if nose else {}),**({"ear_skin_2":skin} if ears else {}))
    if hands:
        G=U[n][0];ax=G["arm_right"][1][0];lo=min(v[1] for p in U[n][1] if p[0]=="arm_right" for v in p[2].vv);k=w/1.35
        add(n,both("thumb","arm_*",lambda s:box(min(s*(ax-.62*k),s*(ax-.3*k)),max(s*(ax-.62*k),s*(ax-.3*k)),lo+.12,lo+.85*k,-.98*k,-.45*k)),thumb_2=skin)
    SKINS.setdefault(n,[skin])
def straps(skin,leather,to=2.4,sole=.28):              # sandals laced up the shin
    b=[(sole,leather)];y=sole+.42
    while y<to:b+=[(y,skin),(y+.22,leather)];y+=.62
    return b+[(99,skin)]
def strips(n,c,c2,top,lo,w,d,k=4,grp="body",name="strip"):  # a soldier's skirt of leather strips
    A=[];kk={}
    for i in range(k):
        x=-w+(i+.5)*2*w/k;q=w/k*.82
        for z,s in((-d,"f"),(d,"b")):A.append((f"{name}_{s}{i}",grp,plate([(x-q,top),(x+q,top),(x+q*1.12,lo+.25),(x,lo),(x-q*1.12,lo+.25)],z-.12,z+.12)));kk[f"{name}_{s}{i}"]=[(lo+.55,c2),(99,c)]
    for i in range(2):
        z=-d*.5+i*d
        for x,s in((w,"r"),(-w,"l")):A.append((f"{name}_{s}{i}",grp,slab([(z-d*.42,top),(z+d*.42,top),(z+d*.45,lo+.25),(z,lo),(z-d*.45,lo+.25)],"x",[(x-.1,1),(x+.1,1)])));kk[f"{name}_{s}{i}"]=[(lo+.55,c2),(99,c)]
    add(n,A,**kk)
def spikes(n,name,grp,pts,c):                            # pts: list of point lists for rod
    add(n,[(f"{name}_{i}",grp,rod(p)) for i,p in enumerate(pts)],**{f"{name}_{i}":(c[i%len(c)] if isinstance(c,list) and isinstance(c[0],tuple) and len(c[0])==3 else c) for i in range(len(pts))})
def studs(n,name,grp,pts,c,r=.3):add(n,[(f"{name}_{i}",grp,cut((y-r,r*.8,r*.8,0),(y,r,r,0),(y+r,r*.7,r*.7,0),x=x,z=z)) for i,(x,y,z) in enumerate(pts)],**{f"{name}_{i}":(c[i%len(c)] if isinstance(c,list) else c) for i in range(len(pts))})
def skull(n,name,grp,x,y,z,s=1,c=BONE,eye=(40,30,46)):   # a small skull that faces forward
    add(n,[(name,grp,cut((y-.75*s,.42*s,.4*s,0),(y-.35*s,.5*s,.5*s,0),(y-.3*s,.72*s,.7*s,0),(y+.45*s,.72*s,.7*s,0),(y+.75*s,.45*s,.45*s,0),x=x,z=z))]+[(f"{name}_e{i}",grp,box(x+q*s-.17*s,x+q*s+.17*s,y-.16*s,y+.2*s,z-.76*s,z-.6*s)) for i,q in enumerate((-.32,.32))],**{name:c,f"{name}_e0":eye,f"{name}_e1":eye})
def leaves(n,name,y,w,c,k=5,h=1.0):                      # a wreath of leaves either side of the brow
    A=[]
    for s in(1,-1):
        for i in range(k):
            z=-w+.1+i*(2*w)/(k-1);A.append((f"{name}_{'r' if s>0 else 'l'}{i}","head",slab([(z-.1,y-.25),(z+.45,y+.05),(z+.55,y+.75*h),(z-.15,y+.45*h)],"x",[(s*(w+.12)-.09,1),(s*(w+.22)+.09,1)] if s>0 else [(s*(w+.22)-.09,1),(s*(w+.12)+.09,1)])))
    add(n,A,**{a[0]:c for a in A});
    for a in A:STYLE.setdefault(n,{})[a[0]]="plain" if not rich.is_metal(c) else "metal"
GLYPH.update(
 bolt=["....###","...###.","..###..",".#####.","...###.","..##...",".##....","#......"],skull=[".#####.","#######","#..#..#","#..#..#","###.###",".#####.",".#.#.#."],
 trident=["#..#..#","#..#..#","##.#.##",".#####.","...#...","...#...","...#...","...#..."],lam=["...#...","..###..","..#.#..",".##.##.",".#...#.","##...##","#.....#"],
 eye=["..#####..",".#.###.#.","#..###..#",".#######.","...#.#...","..#...#..",".#.....##"],sun=["...#...",".#.#.#.","..ooo..","##ooo##","..ooo..",".#.#.#.","...#..."],
 moon=["..###..",".##....","##.....","##.....","##.....",".##..#.","..###.."],ankh=["..##..",".#..#.",".#..#.","..##..","######","..##..","..##..","..##.."],
 beetle=["#.....#",".#ooo#.","..ooo..","#######",".##.##.","###.###",".##.##.","#.###.#"],knot=["...#...","..#.#..",".#...#.","#######",".#.#.#.","..#.#..",".#...#.","#######"],
 raven=["..##....",".####...","######..","..######","..######","...####.","....##..","...#.#.."],lotus=["...#...",".#.#.#.","##.#.##","###o###",".#ooo#.","..###.."],
 web=["#..#..#",".#.#.#.","..###..","#######","..###..",".#.#.#.","#..#..#"],flower=["..##..",".#oo#.","#oooo#","#oooo#",".#oo#.","..##.."],snake=[".####.","#....#","#.....",".###..","....#.","#...#.",".###.."],
 lyre=["#.....#","#.....#",".#o#o#.",".#o#o#.",".#####.","..###..","..###.."],heart=[".#.#.","#####","#####",".###.","..#.."],anvil=["#######.","########",".######.","...##...","..####..",".######."],
 paw=[".#.#.#.",".#.#.#.",".......","..###..",".#####.",".#####."],spiral=[".####..","#....#.","#.##..#","#.#.#.#","#.....#",".#...#.","..###.."],star=["...#...","...#...",".#####.","..###..",".##.##.",".#...#."],
 chest=["##.....##",".##...##.","..#####..","...###...","..#####..",".##...##.","##.....##"],step=["...#...","..###..",".##.##.","##...##",".##.##.","..###..","...#..."],flame=["...#...","..##...","..###..",".####..",".##o##.","##ooo##",".#ooo#.","..###.."],ship=["...#....","...##...","...###..","...#....","########",".######."])
def eyes(n,**k):FACE[n]=k
W1,DK=(250,246,232),(44,34,48)
# BUILD: legs, torso, head, waist, shoulders, arms
BUILD.update(zeus=(1.22,1.02,.84,.86,1.1,1.06),poseidon=(1.25,1.02,.82,.9,1.12,1.08),hades=(1.3,1.0,.82,.84,1.12,1.1),polyphemus=(1.0,1.02,1.0,1.14,1.06,1.12),achilles=(1.55,1.12,.84,.84,1.14,1.12),patroclus=(1.6,1.08,.82,.86,1.04,1.1),
 atalanta=(1.85,1.02,.8,.8,.94,1.08),pythia=(1.6,1.1,.84,.84,.92,1.05),medusa=(1.0,1.22,.86,.74,.96,1.2),siren=(1.6,1.1,.84,.78,.92,1.05),hyacinthus=(1.75,1.05,.82,.8,1.02,1.1),persephone=(1.75,1.08,.8,.74,.9,1.05),
 hun_batz=(1.1,1.02,1.0,1.0,1.1,1.3),ah_puch=(1.7,1.05,.95,.8,.98,1.18),camazotz=(1.35,1.1,.95,.8,1.12,1.22),chang_e=(1.85,1.1,.78,.72,.86,1.05),hou_yi=(1.5,1.08,.82,.95,1.14,1.1),hephaestus=(1.15,1.02,.9,1.1,1.14,1.12),
 ne_zha=(1.25,1.0,1.02,.9,.94,1.02),arachne=(1.2,1.12,.82,.74,.92,1.12),charon=(1.4,1.12,.88,.9,.96,1.1),khepri=(1.6,1.1,.88,.84,1.06,1.1),set=(1.8,1.12,.84,.8,1.08,1.16),horus=(1.6,1.14,.86,.82,1.14,1.12),ra=(1.8,1.1,.82,.8,1.0,1.08),
 freya=(1.75,1.08,.8,.78,.98,1.06),loki=(1.9,1.06,.8,.78,.92,1.14),thor=(1.3,1.06,.86,.96,1.16,1.14),xochipilli=(1.6,1.08,.84,.82,.98,1.08))
CULT.update({n:"egypt" for n in("ra","horus","set","khepri")},**{n:"maya" for n in("hun_batz","ah_puch","camazotz","xochipilli")},**{n:"norse" for n in("thor","loki","freya")},**{n:"china" for n in("chang_e","hou_yi","ne_zha")},poseidon="sea",siren="sea",hades="thorn",persephone="thorn",charon="sea",arachne="star",pythia="star")
OLD=[SKIN,TAN]
# ================= the brothers =================
Z1=(222,172,120);tone("zeus",Z1,*OLD);anatomy("zeus",Z1,13.2,1.95);eyes("zeus",eye=(90,190,240),brow=(214,214,208),glow=True,stern=1,bushy=1)
CLOUD=(208,214,226)
drop("zeus","sash","bolt_top","bolt_bottom")
add("zeus",[("beard_low","head",plate([(-1.3,12.4),(1.3,12.4),(1.1,10.4),(.5,8.9),(.2,9.8),(-.4,8.4),(-1.0,10.2)],-2.75,-1.9)),("moustache","head",plate([(-1.5,14.9),(0,15.2),(1.5,14.9),(1.9,13.9),(.6,14.4),(0,14.6),(-.6,14.4),(-1.9,13.9)],-2.5,-2.0)),
 ("drape","body",slab([(3.1,8.2),(.2,8.2),(-3.4,11.6),(-3.3,13.5),(-1.4,13.7)],"z",[(-2.6,1),(-1.7,1)])),("drape_fall","body",slab([(-3.5,13.2),(-1.6,13.4),(-1.7,8.6),(-2.3,7.0),(-3.7,7.8)],"z",[(1.7,1),(3.4,1)])),
 ("clasp","body",disc(zlathe,[(-2.95,12.4,.75,.75,.3),(-2.5,12.4,.75,.75,.3)],-2.4)),("buckle","body",disc(zlathe,[(-2.6,8.0,.9,.8,.3),(-2.1,8.0,.9,.8,.3)])),
 ("tabard","body",plate([(-1.0,7.4),(1.0,7.4),(1.2,1.6),(-1.2,1.6)],-2.85,-2.3)),
 ("eagle","body",cut((13.3,.5,.7,0),(14.4,.75,.95,0),(15.0,.45,.5,0),x=3.6,z=.2)),("eagle_head","body",cut((14.8,.42,.45,0),(15.7,.4,.45,0),x=3.6,z=-.35)),("eagle_beak","body",rod([(3.6,15.3,-.7,.22),(3.6,15.2,-1.15,.16),(3.6,14.85,-1.25,.05)])),("eagle_wing_a","body",slab([(3.9,14.7),(5.4,16.6),(6.2,16.4),(5.6,15.0),(4.4,13.8)],"z",[(.1,1),(.4,1)])),("eagle_wing_b","body",slab([(3.3,14.7),(2.6,16.8),(2.0,17.0),(1.9,15.6),(2.8,13.9)],"z",[(.4,1),(.7,1)])),
 ("bolt_mid","weapon",slab([(4.2,2.0),(5.6,7.0),(4.7,7.2),(6.4,12.8),(3.4,8.0),(4.4,7.7),(2.6,3.6)],"z",[(-2.6,.8),(-2.35,1),(-1.85,1),(-1.6,.8)])),("bolt_up","weapon",slab([(5.2,12.0),(6.6,12.4),(5.9,14.0),(7.6,18.0),(4.2,13.6),(5.1,13.2)],"z",[(-2.5,1),(-1.7,1)])),("bolt_down","weapon",slab([(3.9,3.6),(2.6,3.2),(3.2,1.8),(1.6,-2.6),(4.8,1.6),(3.9,2.0)],"z",[(-2.5,1),(-1.7,1)]))]
 +both("puff","body",lambda s:cut((12.6,1.5,1.5,0),(13.4,1.8,1.7,0),(14.1,1.1,1.0,0),x=s*2.9,z=1.2)),
 beard_low=(226,226,220),moustache=(236,236,232),drape=STORM,drape_fall=STORM,clasp=GOLD,buckle=GOLD,tabard=[(2.6,GOLD),(99,STORM)],eagle=(112,78,54),eagle_head=W1,eagle_beak=GOLD,eagle_wing_a=(96,66,48),eagle_wing_b=(96,66,48),bolt_mid=(255,232,130),bolt_up=(255,232,130),bolt_down=(255,232,130),puff_2=CLOUD)
STYLE["zeus"]=dict(bolt_mid="glow",bolt_up="glow",bolt_down="glow",puff_right="fur",puff_left="fur",eagle="feather");leaves("zeus","laurel",16.7,2.35,GOLD,6,1.5)
COL["zeus"].update(leg_right=straps(Z1,GOLD,3.6,.35),leg_left=straps(Z1,GOLD,3.6,.35),arm_right=[(8.0,Z1),(8.4,GOLD),(9.4,STORM),(9.8,GOLD),(99,Z1)],arm_left=[(8.0,Z1),(8.4,GOLD),(9.4,STORM),(9.8,GOLD),(99,Z1)])
DECAL["zeus"]=[("cape","south",.5,.6,"bolt",{"#":(255,226,120)}),("tabard","north",.5,.55,"bolt",{"#":(255,226,120)})]
P1=(150,116,92);tone("poseidon",P1,*OLD);anatomy("poseidon",P1,13.2,1.95);eyes("poseidon",eye=(110,226,214),brow=(120,150,140),glow=True,stern=1,bushy=1)
CORR,SEAW=(226,108,92),(74,130,98)
spikes("poseidon","coral","body",[[(3.4,13.2,.2,.6),(4.4,14.6,.2,.45),(4.3,16.0,.0,.3)],[(4.1,13.8,.3,.4),(5.6,14.6,.4,.32),(6.0,15.8,.4,.18)],[(3.2,13.4,.8,.4),(3.0,15.0,1.2,.25)],[(4.8,14.2,-.2,.3),(5.4,13.6,-1.2,.18)]],CORR)
spikes("poseidon","weed","head",[[(-1.2,12.2,-2.4,.3),(-1.5,10.4,-2.7,.28),(-1.1,8.8,-2.6,.12)],[(1.1,12.2,-2.4,.3),(1.3,10.0,-2.8,.28),(.8,8.4,-2.6,.12)],[(0,11.4,-2.6,.35),(.1,9.4,-2.9,.3),(-.2,7.8,-2.7,.12)],[(-2.2,15.6,.6,.35),(-2.8,12.6,1.0,.32),(-2.5,10.4,1.3,.14)],[(2.2,15.6,.6,.35),(2.8,12.6,1.0,.32),(2.5,10.4,1.3,.14)]],[SEAW,(161,185,167)])
add("poseidon",both("greave","leg_*",lambda s:cut((1.2,1.25,1.5,0),(4.6,1.3,1.5,0),x=s*1.5))+both("fin_leg","leg_*",lambda s:slab([(.9,2.0),(2.9,3.8),(1.3,4.4)],"x",[(s*1.5-.15,1),(s*1.5+.15,1)]))+both("bracer","arm_*",lambda s:cut((7.8,1.15,1.3,0),(10.0,1.2,1.4,0),x=s*4.0))+both("fin_arm","arm_*",lambda s:slab([(1.2,7.9),(3.1,9.9),(2.7,10.9),(1.2,10.2)],"x",[(s*4.0-.12,1),(s*4.0+.12,1)]))
 +[("scale_apron","body",plate([(-1.7,7.6),(1.7,7.6),(2.0,3.6),(0,2.0),(-2.0,3.6)],-2.9,-2.2)),("pearl","body",disc(zlathe,[(-2.75,8.05,.65,.65,.3),(-2.2,8.05,.65,.65,.3)])),("fork_gem","weapon",cut((15.8,.55,.55,0),(16.7,.75,.75,0),(17.6,.5,.5,0),x=4.25,z=-2.1)),("horn_shell","body",rod([(-2.8,7.6,-1.9,.75),(-3.5,6.6,-2.0,.6),(-3.6,5.6,-1.7,.35),(-3.2,5.0,-1.5,.12)]))],
 greave_2=(83,151,153),bracer_2=(83,151,153),fin_leg_2=CORR,fin_arm_2=CORR,scale_apron=[(2.6,GOLD),(99,(83,151,153))],pearl=(240,236,240),fork_gem=(130,240,226),horn_shell=(236,206,180))
STYLE["poseidon"]=dict(greave_right="scale",greave_left="scale",bracer_right="scale",bracer_left="scale",scale_apron="scale",scale_sash="scale",fork_gem="glow",horn_shell="stripe",pearl="glow",**{f"weed_{i}":"hair" for i in range(5)})
DECAL["poseidon"]=[("cape","south",.5,.6,"trident",{"#":(130,226,214)})]
SKINS["hades"]=[PALE];anatomy("hades",PALE,13.2,1.95,nose=False);eyes("hades",eye=(255,150,60),brow=DARK,glow=True,stern=1,shade=(96,88,104))
add("hades",[("cloak_collar","body",slab([(-3.4,12.6),(-4.4,16.4),(-2.6,15.6),(0,14.4),(2.6,15.6),(4.4,16.4),(3.4,12.6)],"z",[(2.0,1),(2.4,1)])),("tabard","body",plate([(-1.2,7.6),(1.2,7.6),(1.5,1.4),(0,.6),(-1.5,1.4)],-2.95,-2.4)),("ring","body",ringed(-2.9,6.9,-2.3,.7,.12)),("key_1","body",box(-3.2,-2.95,4.6,6.4,-2.45,-2.25)),("key_2","body",box(-2.75,-2.5,4.2,6.4,-2.45,-2.25)),("key_bit_1","body",box(-3.6,-2.95,4.6,5.1,-2.44,-2.26)),("key_bit_2","body",box(-2.75,-2.1,4.2,4.7,-2.44,-2.26)),
 ("ribcage","body",plate([(-2.2,12.6),(2.2,12.6),(1.6,9.2),(-1.6,9.2)],-2.4,-1.8))]
 +both("dog","body",lambda s:cut((13.6,.95,1.1,0),(14.9,1.0,1.1,0),(15.3,.7,.8,0),x=s*3.9,z=-.3))+both("dog_snout","body",lambda s:box(s*3.9-.5,s*3.9+.5,13.6,14.4,-2.5,-1.3))+both("dog_ear_a","body",lambda s:slab([(s*3.9+.3,15.1),(s*3.9+.9,15.0),(s*3.9+.9,16.3)],"z",[(-.3,1),(.1,1)]))+both("dog_ear_b","body",lambda s:slab([(s*3.9-.3,15.1),(s*3.9-.9,15.0),(s*3.9-.9,16.3)],"z",[(-.3,1),(.1,1)]))+both("dog_eye","body",lambda s:box(s*3.9-.6,s*3.9+.6,14.5,14.8,-1.5,-1.35))
 +both("greave","leg_*",lambda s:cut((.9,1.3,1.55,0),(4.4,1.3,1.5,0),(5.0,1.0,1.2,0),x=s*1.5)),
 cloak_collar=[(13.4,VIOLET),(99,INKB)],tabard=[(1.9,GOLD),(99,VIOLET)],ring=GOLD,key_1=GOLD,key_2=GOLD,key_bit_1=GOLD,key_bit_2=GOLD,ribcage=INKB,dog_2=(62,54,70),dog_snout_2=(78,68,84),dog_ear_a_2=(62,54,70),dog_ear_b_2=(62,54,70),dog_eye_2=EMBER,greave_2=ASH)
skull("hades","helm_skull","head",0,17.4,-2.5,.95);STYLE["hades"]=dict(helm="metal",helm_guard="metal",pauldron_right="metal",pauldron_left="metal",greave_right="metal",greave_left="metal",dog_right="fur",dog_left="fur",dog_eye_right="glow",dog_eye_left="glow",bident="metal",cloak_collar="cloth")
DECAL["hades"]=[("cape","south",.5,.62,"skull",{"#":BONE}),("ribcage","north",.5,.5,"chest",{"#":BONE}),("tabard","north",.5,.6,"skull",{"#":GOLD})]
# ================= Troy and the hunt =================
A1=(226,178,128);tone("achilles",A1,*OLD);anatomy("achilles",A1,ears=False);eyes("achilles",eye=(76,140,90),brow=(190,140,60),stern=1);drop("achilles","crest")
strips("achilles",(142,84,52),GOLD,4.9,2.4,2.25,1.75)
add("achilles",[("plume","head",slab([(-2.6,11.6),(-2.7,13.4),(-1.2,14.8),(1.2,15.2),(3.2,14.2),(4.2,11.8),(4.3,8.6),(3.6,6.4),(2.9,8.0),(2.6,10.4),(1.8,11.6)],"x",[(-.42,1),(.42,1)])),("plume_base","head",slab([(-2.3,11.2),(-2.3,11.9),(1.9,12.1),(2.6,10.6),(2.3,9.2),(1.9,9.4),(1.7,11.2)],"x",[(-.55,1),(.55,1)])),
 ("cape","body",plate([(-2.2,8.2),(2.2,8.2),(2.9,4.6),(2.6,1.0),(1.0,.6),(-.4,1.1),(-2.6,.7),(-2.9,4.6)],1.7,2.15)),("cape_roll","body",rod([(-2.5,8.0,-.9,.4),(-2.2,8.3,1.3,.5),(0,8.2,1.8,.5),(2.2,8.3,1.3,.5),(2.5,8.0,-.9,.4)])),("medal","body",disc(zlathe,[(-2.0,6.9,.75,.75,.3),(-1.55,6.9,.75,.75,.3)]))]
 +both("shoulder","body",lambda s:cut((6.7,.95,1.2,0),(7.6,1.05,1.3,0),(8.3,.6,.85,0),x=s*2.55))+both("cheek","head",lambda s:plate([(s*.75,9.6),(s*1.75,9.8),(s*1.75,8.0),(s*1.1,7.6),(s*.7,8.4)],-2.15,-1.85))+both("knee","leg_*",lambda s:disc(zlathe,[(-1.05,2.75,.5,.5,.2),(-.75,2.75,.5,.5,.2)],s*1.0))+[("heel_wing_a","leg_left",slab([(.7,.7),(2.2,1.9),(1.9,1.2),(2.3,1.1),(1.3,.4)],"x",[(-1.9,1),(-1.75,1)])),("heel_wing_b","leg_left",slab([(.7,.7),(2.2,1.9),(1.9,1.2),(2.3,1.1),(1.3,.4)],"x",[(-.25,1),(-.1,1)]))],
 plume=[(9.0,(120,26,34)),(99,(206,52,48))],plume_base=GOLD,cape=[(1.5,GOLD),(99,CRIMSON)],cape_roll=CRIMSON,medal=GOLD,shoulder_2=GOLD,cheek_2=GOLD,knee_2=GOLD,heel_wing_a=W1,heel_wing_b=W1,shaft=(112,70,46))
STYLE["achilles"]=dict(plume="hair",cape_roll="cloth",heel_wing_a="feather",heel_wing_b="feather",shield="metal",belt="leather",cuirass="metal",**{f"strip_{s}{i}":"leather" for s in "fbrl" for i in range(4)})
DECAL["achilles"]=[("shield","west",.5,.5,"lam",{"#":GOLD}),("cuirass","north",.5,.45,"chest",{"#":(150,104,44)}),("cape","south",.5,.6,"lam",{"#":GOLD})]
PT=(206,150,104);tone("patroclus",PT,*OLD);anatomy("patroclus",PT);eyes("patroclus",eye=(84,56,40),brow=CURL,smile=1)
strips("patroclus",(150,96,62),(214,164,84),4.9,2.6,2.2,1.7)
add("patroclus",[("bandage","arm_right",cut((6.2,.95,1.08,0),(7.0,1.0,1.12,0),x=2.75)),("satchel","body",cut((2.8,.5,.85,0),(4.3,.55,.9,0),x=-2.5,z=.2)),("satchel_strap","body",slab([(2.0,8.3),(1.4,8.4),(-2.3,4.6),(-1.8,4.2)],"z",[(-1.85,1),(-1.6,1)])),("lyre_a","body",rod([(-.9,3.6,2.4,.2),(-1.5,5.4,2.4,.2),(-1.0,6.8,2.4,.16)])),("lyre_b","body",rod([(.9,3.6,2.4,.2),(1.5,5.4,2.4,.2),(1.0,6.8,2.4,.16)])),("lyre_box","body",box(-1.1,1.1,2.8,4.0,2.1,2.7)),("lyre_bar","body",box(-1.4,1.4,6.3,6.6,2.3,2.5)),("stubble","head",plate([(-1.0,8.9),(1.0,8.9),(.8,8.0),(-.8,8.0)],-1.46,-1.3)),("band","head",cut((10.0,1.66,1.66,0),(10.4,1.66,1.66,0),z=.05))]
 +both("shoulder","body",lambda s:cut((6.9,.9,1.15,0),(7.6,.95,1.2,0),(8.2,.55,.8,0),x=s*2.55)),bandage=CREAM,satchel=LEATH,satchel_strap=LEATH,lyre_a=(196,150,90),lyre_b=(196,150,90),lyre_box=(150,96,62),lyre_bar=GOLD,stubble=(168,116,82),band=SKYB,shoulder_2=(214,164,84))
STYLE["patroclus"]=dict(satchel="leather",satchel_strap="leather",stubble="plain",bandage="stripe",belt="leather",**{f"strip_{s}{i}":"leather" for s in "fbrl" for i in range(4)})
DECAL["patroclus"]=[("shield","west",.5,.5,"star",{"#":GOLD}),("cloak","south",.5,.72,"star",{"#":GOLD})]
AT=(198,138,92);tone("atalanta",AT,*OLD);anatomy("atalanta",AT);eyes("atalanta",eye=(116,150,70),brow=(130,60,34),lashes=1,lip=(176,88,76),marks=[(3,3,(196,60,48)),(4,3,(196,60,48)),(3,5,(196,60,48)),(4,5,(196,60,48))])
add("atalanta",[("boar_head","body",cut((7.3,.8,.9,0),(8.4,.85,1.0,0),(8.9,.5,.6,0),x=2.6,z=-.2)),("boar_snout","body",box(2.2,3.0,7.4,8.0,-2.0,-1.0)),("boar_tusk_a","body",rod([(2.1,7.5,-1.7,.14),(1.9,8.1,-2.0,.06)])),("boar_tusk_b","body",rod([(3.1,7.5,-1.7,.14),(3.3,8.1,-2.0,.06)])),("pelt_fall","body",plate([(-1.8,8.0),(1.9,8.0),(2.2,5.0),(1.3,3.0),(.6,4.2),(-.4,2.6),(-1.2,4.0),(-2.0,5.0)],1.5,1.8)),
 ("apple","body",cut((3.4,.4,.4,0),(3.9,.6,.6,0),(4.5,.4,.4,0),x=1.7,z=-1.6)),("knife_sheath","leg_right",box(1.7,2.0,1.2,3.0,-.3,.4)),("feather_a","head",slab([(-1.7,10.4),(-2.2,12.6),(-2.6,13.6),(-2.9,12.4),(-2.2,10.2)],"z",[(.5,1),(.7,1)])),("feather_b","head",slab([(-1.7,10.2),(-3.0,11.8),(-3.7,12.2),(-3.5,11.2),(-2.2,9.8)],"z",[(.8,1),(1.0,1)])),("skirt_split","body",plate([(-2.2,4.8),(-.8,4.8),(-1.0,2.0),(-1.7,1.4),(-2.5,2.2)],-1.75,-1.45)),("fletch_a","body",box(-1.6,-1.2,8.6,10.2,1.9,2.4)),("fletch_b","body",box(-.9,-.5,8.4,9.8,2.1,2.6)),("fletch_c","body",box(-1.3,-.9,8.5,10.6,2.4,2.8)),("forelock","head",plate([(-1.3,11.2),(1.2,11.2),(1.4,9.8),(.6,10.4),(-.4,9.8),(-1.4,9.2)],-1.75,-1.4))],
 boar_head=HAIR,boar_snout=(148,108,84),boar_tusk_a=BONE,boar_tusk_b=BONE,pelt_fall=HAIR,apple=(255,206,80),knife_sheath=LEATH,feather_a=W1,feather_b=(196,72,52),skirt_split=OLIVE,fletch_a=(196,72,52),fletch_b=CREAM,fletch_c=(196,72,52),forelock=(150,72,40))
COL["atalanta"].update(leg_right=straps(AT,LEATH,2.9),leg_left=straps(AT,LEATH,2.9),arm_left=[(5.2,AT),(7.0,LEATH),(99,AT)])
STYLE["atalanta"]=dict(boar_head="fur",pelt_fall="fur",knife_sheath="leather",apple="glow",quiver="leather",belt="leather")
# ================= Delphi, the shore, the cave =================
PY=(172,120,84);tone("pythia",PY,*OLD);anatomy("pythia",PY,ears=False);eyes("pythia",eye=(170,255,226),brow=(60,40,52),glow=True,lashes=1,lip=(150,64,84),mid=[(0,-6,GOLD),(-1,-6,GOLD),(0,-7,(170,255,226)),(-1,-7,(170,255,226))])
PYS=(116,158,74)
spikes("pythia","python","body",[[(2.9,5.2,-1.2,.3),(3.2,7.2,-.6,.42),(2.2,8.6,1.2,.5),(0,8.8,1.9,.5),(-2.2,8.5,1.0,.5),(-2.5,7.4,-1.3,.46),(-1.0,6.4,-1.9,.42),(.8,7.0,-1.9,.42),(1.4,8.0,-2.0,.5),(1.1,8.7,-2.4,.3)]],PYS)
add("pythia",[("stole_r","body",plate([(.6,7.8),(1.6,7.8),(1.9,1.4),(.8,1.4)],-2.35,-1.5)),("stole_l","body",plate([(-.6,7.8),(-1.6,7.8),(-1.9,1.4),(-.8,1.4)],-2.35,-1.5)),("veil","head",plate([(-1.6,11.4),(1.6,11.4),(2.4,6.0),(2.0,2.4),(.6,3.0),(-.6,2.2),(-2.0,3.0),(-2.4,6.0)],2.3,2.7)),("lock_r","head",plate([(1.0,10.8),(1.6,10.6),(1.6,7.0),(1.1,6.2)],-1.6,-1.2)),("lock_l","head",plate([(-1.0,10.8),(-1.6,10.6),(-1.6,7.0),(-1.1,6.2)],-1.6,-1.2)),("bowl","weapon",disc(lathe,[(11.0,.4,.4,.2),(12.2,1.5,1.5,.6),(12.6,1.5,1.5,.6)],2.95,-1.0))]
 +both("tripod","weapon",lambda s:rod([(2.95+s*1.3,12.4,-1.0,.16),(2.95+s*1.7,14.6,-1.0,.12),(2.95+s*1.1,15.6,-1.0,.05)])),
 stole_r=[(2.2,GOLD),(99,PURPLE)],stole_l=[(2.2,GOLD),(99,PURPLE)],veil=[(3.2,GOLD),(99,(170,140,200))],lock_r=(52,36,44),lock_l=(52,36,44),bowl=BRONZE,tripod_2=GOLD)
STYLE["pythia"]=dict(python_0="scale",orb="glow");leaves("pythia","laurel",11.0,1.75,(120,170,92),5,1.2);DECAL["pythia"]=[("veil","south",.5,.45,"eye",{"#":GOLD}),("stole_r","north",.5,.5,"sun",{"#":GOLD,"o":W1}),("stole_l","north",.5,.5,"moon",{"#":W1})]
SI=(150,196,180);tone("siren",SI,*OLD);anatomy("siren",SI,7.9,1.35,ears=False);eyes("siren",eye=(255,214,96),brow=(40,90,84),glow=True,lashes=1,lip=(226,84,96),marks=[(4,3,(110,240,220)),(5,2,(110,240,220)),(5,4,(110,240,220))])
SF=(226,120,110);SG=lambda s:("body",(s*.6,7.2,1.3))
U["siren"][0].update(wing_right=SG(1),wing_left=SG(-1))
def finwing(s):return slab([(s*.4,7.6),(s*3.0,10.4),(s*5.8,11.2),(s*4.6,8.8),(s*5.6,8.0),(s*4.0,6.8),(s*4.4,5.2),(s*2.6,5.4),(s*1.6,3.8),(s*.5,5.4)],"z",[(1.5,1),(1.75,1)])
add("siren",both("finwing","wing_*",finwing)+both("finray","wing_*",lambda s:rod([(s*.5,7.2,1.62,.26),(s*3.2,9.8,1.62,.2),(s*5.7,11.1,1.62,.08)]))+both("earfin","head",lambda s:slab([(s*1.35,9.8),(s*2.4,11.4),(s*2.2,10.0),(s*2.9,9.8),(s*1.35,8.8)],"z",[(-.2,1),(0,1)]))+both("tailfin","body",lambda s:slab([(s*.3,1.6),(s*2.2,1.4),(s*3.6,.1),(s*1.8,.3),(s*.8,-.1)],"z",[(1.8,1),(2.05,1)]))
 +[("dorsal","head",slab([(-1.6,11.0),(-1.0,13.0),(.4,12.4),(.8,13.6),(1.8,12.2),(2.4,10.6),(1.6,10.8)],"x",[(-.12,1),(.12,1)])),("pearls","body",ringed(0,7.7,0,1.45,.2,"y")),("apron","body",plate([(-.9,4.9),(.9,4.9),(1.2,2.6),(0,1.4),(-1.2,2.6)],-2.0,-1.4)),("star","body",slab([(0,5.8),(.25,5.2),(.85,5.1),(.4,4.7),(.55,4.1),(0,4.4),(-.55,4.1),(-.4,4.7),(-.85,5.1),(-.25,5.2)],"z",[(-1.75,1),(-1.4,1)]))]+both("wave_lock","head",lambda s:rod([(s*1.3,10.4,-1.1,.42),(s*1.75,8.8,-1.3,.42),(s*1.4,7.2,-1.6,.38),(s*1.7,5.8,-1.6,.14)])),
 finwing_2=[(6.0,(110,210,200)),(8.6,(90,150,190)),(99,SF)],finray_2=(66,128,126),earfin_2=SF,tailfin_2=SF,dorsal=SF,pearls=W1,apron=(111,183,171),star=GOLD,wave_lock_2=(66,128,106))
STYLE["siren"]=dict(tail_skirt="scale",apron="scale",finwing_right="stripe",finwing_left="stripe",hair_long="hair",pearls="glow",wave_lock_right="hair",wave_lock_left="hair")
SK2=(150,140,112);SKINS["polyphemus"]=[SK];eyes("polyphemus",none=True);anatomy("polyphemus",SK,13.4,1.9,ears=False,nose=False)
add("polyphemus",[("iris","head",disc(zlathe,[(-2.7,14.7,.8,.8,.3),(-2.5,14.7,.8,.8,.3)])),("mouth","head",plate([(-1.3,12.9),(1.3,12.9),(1.0,12.1),(-1.0,12.1)],-2.35,-1.8)),("beard","head",plate([(-1.9,12.6),(1.9,12.6),(1.6,11.0),(.8,9.8),(-.4,10.4),(-1.5,10.6)],-2.3,-1.4)),("belly","body",cut((6.0,2.6,.5,0),(8.4,3.0,.8,0),(10.0,2.2,.4,0),z=-2.2)),("rope","body",slab([(3.2,11.8),(2.4,12.2),(-3.2,6.6),(-2.6,6.0)],"z",[(-3.15,1),(-2.8,1)])),("cheese","body",disc(zlathe,[(-3.6,7.0,1.0,1.0,.4),(-2.7,7.0,1.0,1.0,.4)],-2.4)),
 ("lamb","body",cut((12.6,1.0,1.4,0),(14.0,1.1,1.5,0),(14.6,.7,1.0,0),x=-3.8,z=.2)),("lamb_head","body",cut((13.8,.5,.6,0),(14.9,.5,.55,0),x=-3.8,z=-1.5)),("lamb_ear_a","body",box(-4.7,-4.2,14.3,14.6,-1.6,-1.3)),("lamb_ear_b","body",box(-3.4,-2.9,14.3,14.6,-1.6,-1.3)),("lamb_eyes","body",box(-4.15,-3.45,14.4,14.6,-2.15,-2.05)),("patch","body",plate([(-1.2,4.6),(.4,4.8),(.6,3.2),(-1.0,3.0)],-2.9,-2.3)),("club_leaf","weapon",slab([(6.6,14.0),(8.2,15.0),(8.4,16.2),(6.9,15.4)],"z",[(-1.8,1),(-1.6,1)])),("horn_2","head",cut((16.4,.35,.35,0),(17.4,.12,.12,0),x=1.3,z=-.4))]
 +both("tusk","head",lambda s:rod([(s*.9,12.3,-2.4,.24),(s*1.1,13.3,-2.6,.08)]))+both("wrap","leg_*",lambda s:cut((.8,1.75,1.85,0),(2.0,1.8,1.9,0),x=s*[abs(v[0]) for v in[U["polyphemus"][0]["leg_right"][1]]][0])),
 iris=(206,120,44),mouth=(70,34,36),beard=(110,84,64),belly=SK2,rope=(196,160,106),cheese=(240,206,110),lamb=W1,lamb_head=(72,62,62),lamb_ear_a=(72,62,62),lamb_ear_b=(72,62,62),lamb_eyes=(250,220,120),patch=(150,96,62),club_leaf=LEAF,horn_2=BONE,tusk_2=BONE,wrap_2=(206,190,160))
STYLE["polyphemus"]=dict(fleece="fur",lamb="fur",loincloth="fur",club="wood",knot_1="wood",knot_2="wood",rope="stripe",patch="leather",iris="glow",belly="skin",wrap_right="stripe",wrap_left="stripe",beard="hair",eye="plain",mouth="plain")
DECAL["polyphemus"]=[("belly","north",.5,.55,"spiral",{"#":(96,84,120)}),("arm_left","west",.5,.75,"step",{"#":(96,84,120)}),("arm_right","east",.5,.75,"step",{"#":(96,84,120)})]
import gear_more
