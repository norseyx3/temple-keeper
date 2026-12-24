# What sets each champion of Hubris apart from above: one or two large shapes and colours of their own, on top of the shared bodies.
# This builds every model in the game except Heimdall and Quetzalcoatl (agon/two.py). Run: python3 units_looks.py [name ...]  -> ../../art/models/<name>.glb (Blockbench files land in bbmodel/)
import sys,os,math
import units_brawl as B,units_more
from units_heroes import *
H=B.H;TURQ=B.TURQ;S.U.update(H.U);S.U.update(B.NEW)
ALL="raijin xochipilli wukong hades poseidon achilles patroclus polyphemus camazotz hou_yi ne_zha set horus loki thor hyacinthus thoth zeus atalanta medusa hun_batz chang_e hephaestus ra freya persephone ah_puch tuer_shen pythia siren khepri arachne charon".split()
def look(n,parts=(),drop=(),**paint):   # parts: (name, group, shape, colour); paint: new colours for what was there
    G,A=S.U[n];C=dict(COL[n] if n in COL else P.COL[n]);A=[p for p in A if p[0] not in drop]
    for d in drop:C.pop(d)
    C.update(paint)
    for nm,g,m,c in parts:A.append((nm,g,m));C[nm]=c
    S.U[n]=(G,A);COL[n]=C
def two(nm,g,f,c):return[(nm+"_right",g.replace("*","right"),f(1),c),(nm+"_left",g.replace("*","left"),f(-1),c)]
def puff(x,y,z,r,h=None):h=h or r*.8;return lathe([(y-h,r*.6,r*.6,0),(y-h*.3,r,r,0),(y+h*.4,r,r,0),(y+h,r*.55,r*.55,0)],x,z,True)
def flat(pts,s,z0,z1):return plate([(x*s,y) for x,y in pts],z0,z1)
def spike(x0,y0,z0,x1,y1,z1,r):return rod([(x0,y0,z0,r),((x0+x1)/2,(y0+y1)/2,(z0+z1)/2,r*.75),(x1,y1,z1,.06)])
def edge(pts,x0,x1):return fin([(y,z) for z,y in pts],x0,x1)   # a flat shape seen from the side, outline in (z, y)
def turn(pts,a,cx=0,cy=0):   # a flat outline turned about a point
    c,s=math.cos(a),math.sin(a);return[(cx+(x-cx)*c-(y-cy)*s,cy+(x-cx)*s+(y-cy)*c) for x,y in pts]
def fan(nm,g,n,wide,cx,cy,shape,z,c,step=.12):   # n outlines spread like a hand of cards
    return[(f"{nm}_{i+1}",g,plate(turn(shape,math.radians(wide*(i/(n-1)-.5)),cx,cy),z+step*(i%2),z+step*(i%2)+.4),c[i%len(c)] if isinstance(c,tuple) and isinstance(c[0],(tuple,list)) else c) for i in range(n)]

CLOUD,CLOUD2,BOLT,ICEB=(196,206,226),(120,136,176),(255,226,92),(150,214,255)
# ZEUS wears the storm: clouds on his shoulders, a crown of lightning, spare bolts on his back
look("zeus",[(f"cloud_{i+1}","body",puff(x,y,z,r),CLOUD if i%2 else CLOUD2) for i,(x,y,z,r) in enumerate(((3.6,13.0,-.9,1.35),(-3.6,13.0,-.9,1.35),(4.3,13.3,1.0,1.5),(-4.3,13.3,1.0,1.5),(2.5,13.2,2.7,1.6),(-2.5,13.2,2.7,1.6),(0,12.8,3.3,1.7)))]
 +[(f"flash_{i+1}","head",plate([(x-.75,16.6),(x+.55,16.6),(x+.2,18.2),(x+.95,18.2),(x+dx,18.2+h),(x-.05,18.9),(x-.65,18.9)],z,z+.4),BOLT) for i,(x,z,dx,h) in enumerate(((0,-2.2,0,3.2),(1.9,-1.4,.6,2.3),(-1.9,-1.4,-.6,2.3),(1.8,1.9,.7,2.3),(-1.8,1.9,-.7,2.3)))]
 +[(f"spare_{i+1}","body",plate(turn([(-.5,5),(.3,5),(1.0,10),(.3,10),(.9,16.5),(0,20),(-.2,14.5),(-.9,14.5),(-1.0,9.3),(-.2,9.3)],a,0,8),4.3+.3*i,4.7+.3*i),BOLT) for i,a in enumerate((-.62,.62))],
 cape=[(2.4,GOLD),(99,(52,84,168))],sash=(52,84,168),crown=BOLT,hair=(240,240,236),beard=(240,240,236))
# POSEIDON: shell pauldrons, branching coral, a wave breaking behind him
COR,FOAMY,DEEPB=(240,112,96),(206,240,236),(28,92,132)
look("poseidon",two("shell","body",lambda s:lathe([(11.8,1.75,2.0,0),(12.6,1.8,2.05,0),(13.6,1.2,1.4,0),(14.2,.4,.5,0)],s*3.9,0,True),[(12.3,GOLD),(13.2,(250,214,190)),(99,FOAMY)])
 +two("coral","body",lambda s:rod([(s*4.2,13.8,.5,.42),(s*4.9,15.8,.7,.36),(s*4.5,17.6,.8,.14)]),COR)+two("twig","body",lambda s:rod([(s*4.8,15.4,.7,.32),(s*6.3,16.4,.9,.28),(s*6.7,17.9,1.0,.1)]),COR)
 +two("wave","body",lambda s:flat([(.4,8),(3.4,9),(5.6,11.6),(6.4,14.2),(5.9,16.6),(4.2,17.4),(3.4,16.3),(4.6,16.0),(4.9,14.8),(3.8,13.0),(2.0,12.0),(.4,11.6)],s,4.0,4.6),[(11.4,DEEPB),(14.6,(56,150,176)),(99,FOAMY)]),
 cape=[(2.4,FOAMY),(3.4,(88,190,196)),(99,DEEPB)])
# HADES: ghost fire where a plume should be, and burning at the hem
GF,GF2=(90,236,190),(196,255,226)
look("hades",[(f"fire_{i+1}","head",plate(turn([(-.8,18),(.8,18),(1.1,19.6),(.4,h-1),(0,h),(-.6,h-1.6),(-1.1,19.4)],a,0,18),z,z+.45),[(19.8,GF2),(99,GF)]) for i,(a,z,h) in enumerate(((0,-.9,22.6),(.45,-.2,21.8),(-.45,-.2,21.8),(.2,.7,22.4),(-.3,1.4,21.6)))]
 +two("lamp","body",lambda s:plate([(s*4.3,14.0),(s*3.0,14.0),(s*3.0,15.0),(s*3.6,16.4),(s*4.4,15.2)],-.4,.4),GF)
 +[(f"lick_{i+1}","body",plate([(x-.9,1.0),(x+.9,1.0),(x+.7,2.6),(x,4.6),(x-.6,2.8)],4.0,4.4),GF) for i,x in enumerate((-2.7,-.9,.9,2.7))],
 robe=[(2.0,GF),(2.6,(40,96,96)),(99,INKB)],cape=[(2.2,GF),(3.4,(48,82,104)),(99,(58,42,86))],sash_skull=BONE)
# ACHILLES: a crest like a horse's mane, a red cloak, the sun on his shield
SUNB=(244,196,88)
look("achilles",[("mane","head",edge([(-2.4,10.6),(-2.9,12.6),(-1.4,14.8),(1.0,15.6),(3.2,14.6),(4.4,12.2),(4.6,8.6),(3.6,6.0),(2.9,8.6),(2.5,10.8),(1.2,11.8),(-.8,11.6)],-.6,.6),[(8,(120,24,30)),(99,(230,50,46))]),
 ("cloak","body",plate([(-2.4,8.3),(2.4,8.3),(3.3,4.0),(2.9,.9),(1.4,1.5),(0,.8),(-1.4,1.5),(-2.9,.9),(-3.3,4.0)],1.8,2.3),[(1.9,SUNB),(99,(196,36,40))]),
 ("star","arm_left",disc(xlathe,[(-5.35,.6),(-4.95,1.4)],5.9,-.2),SUNB)]+two("brow","head",lambda s:edge([(-1.6,10.2),(.4,9.8),(2.6,11.6),(2.9,13.0),(.6,11.8)],s*2.05-.12,s*2.05+.12),(255,238,176))
 +two("spaulder","body",lambda s:lathe([(6.9,1.15,1.3,0),(7.7,1.2,1.35,0),(8.4,.6,.7,0)],s*2.8,0,True),[(7.3,(196,36,40)),(99,SUNB)]),
 drop=("crest",),cuirass=SUNB,helmet=SUNB,nose_guard=SUNB,shield=(196,36,40))
# PATROCLUS: sky blue from hood to hem, a wreath of green laurel, honey-coloured curls
SKYC=(74,146,222);HONEY,LAUR=(206,146,74),(110,190,92)
look("patroclus",[("cowl","body",lathe([(6.8,2.7,2.1,0,.1),(7.6,2.8,2.2,0,.2),(8.5,1.7,1.6,0,.3)],0,0,True),SKYC)]
 +[(f"leaf_{i+1}","head",plate([(x+px,y+py) for x,y in turn([(-.4,0),(.4,0),(.6,.9),(0,2.0),(-.6,.9)],a)],z,z+.35),LAUR) for i,(px,py,z,a) in enumerate(((1.5,10.8,-1.9,-.7),(-1.5,10.8,-1.9,.7),(2.0,10.8,-.4,-.9),(-2.0,10.8,-.4,.9),(2.0,10.6,1.2,-1.0),(-2.0,10.6,1.2,1.0),(.6,11.4,-2.0,-.35),(-.6,11.4,-2.0,.35)))],
 cloak=[(1.8,GOLD),(99,SKYC)],shield=[(99,SKYC)],kilt=[(3.1,(240,240,230)),(9,SKYC)],hair=HONEY,**{f"curl_{i}":HONEY for i in range(1,9)})
# POLYPHEMUS: one of his flock rides on his shoulder
look("polyphemus",[("lamb","body",puff(-4.0,14.2,.6,1.5,1.2),(250,246,232)),("lamb_head","body",lathe([(14.6,.55,.6,0),(15.6,.75,.75,0),(16.2,.45,.5,0)],-4.0,-1.2,True),(54,46,50)),("lamb_tuft","body",puff(-4.0,16.3,-.9,.55,.4),(250,246,232)),
 ("lamb_ear_1","body",rod([(-3.4,15.7,-1.2,.25),(-2.6,15.4,-1.2,.12)]),(54,46,50)),("lamb_ear_2","body",rod([(-4.6,15.7,-1.2,.25),(-5.4,15.4,-1.2,.12)]),(54,46,50))]
 +[(f"wool_{i+1}","body",puff(x,12.6,z,1.25,.9),(240,234,214)) for i,(x,z) in enumerate(((3.9,-1.2),(3.9,1.4),(1.6,2.9),(-1.4,2.9)))],fleece=(240,234,214),eye=(255,214,110))
# HOU YI: the one sun he left in the sky, plain and round behind his shoulders
SUNO=(255,170,60)
look("hou_yi",[("last_sun","body",disc(zlathe,[(2.3,8.0,3.3,3.3,1.35),(2.8,8.0,3.3,3.3,1.35)]),(255,190,70))],
 drop=tuple(f"ray_{i}" for i in range(1,9))+("sun","mirror","tasset_right","tasset_left","bow_tip_1","bow_tip_2"),tunic=[(3.2,GOLD),(9,(28,60,72))])
# NE ZHA: born again from a lotus, still wearing it
LOT,LOT2=(255,170,196),(255,214,224)
look("ne_zha",[(f"lotus_{i+1}","body",rod([(math.sin(a)*1.5,7.6,math.cos(a)*1.2,.6),(math.sin(a)*2.9,7.9,math.cos(a)*2.4,.75),(math.sin(a)*3.7,9.2,math.cos(a)*3.1,.12)]),(LOT,LOT2)[i%2]) for i,a in enumerate(math.tau*k/8 for k in range(8))])
# SET: a mane of red desert, a storm of sand about his shoulders
look("set",[(f"ridge_{i+1}","head" if y>8.5 else "body",edge([(z-.4,y-1.2),(z+.5,y-1.4),(z+2.4,y+.9),(z+.2,y+.5)],-.45,.45),(226,72,48)) for i,(y,z) in enumerate(((11.6,.5),(10.2,1.1),(8.7,1.3),(7.0,1.2),(5.4,1.2)))]
 +two("sand","body",lambda s:lathe([(6.8,1.2,1.5,0),(7.5,1.7,1.9,0),(8.5,.8,1.0,0)],s*2.7,.1,True),[(7.3,(196,60,42)),(99,(232,184,112))]),collar=[(7.3,GOLD),(7.7,(196,60,42)),(99,GOLD)],mane=(226,72,48),kilt=[(2.7,GOLD),(99,(196,60,42))])
# LOKI: the horns, and a green cloak that is never quite still
look("loki",two("horn","head",lambda s:rod([(s*1.2,10.6,-1.2,.42),(s*2.3,12.0,-1.9,.38),(s*2.6,14.0,-1.4,.32),(s*2.0,15.8,.2,.24),(s*1.3,16.9,1.9,.07)]),(248,204,92))
 +[("circlet","head",lathe([(10.0,1.75,1.75,0,.05),(10.7,1.75,1.75,0,.05)]),(248,204,92)),("cloak","body",plate([(-2.2,8.2),(2.2,8.2),(3.4,4.6),(3.0,1.6),(1.7,2.6),(.6,1.0),(-.8,2.4),(-2.2,.9),(-3.3,4.0)],1.9,2.3),[(2.2,(120,230,120)),(99,(28,128,84))])],tunic=[(2.7,GOLD),(99,(24,92,66))],snake=(150,236,110))
# THOR: a steel helm under white wings, a great pale fur, sparks round the hammer
look("thor",[("helm","head",lathe([(11.5,2.0,2.0,0,.05),(12.6,1.95,1.95,0,.05),(13.7,1.2,1.3,0,.1),(14.3,.4,.4,0,.1)],0,0,True),(178,190,210)),("helm_ridge","head",edge([(-2.1,11.4),(-1.7,13.0),(0,14.7),(1.8,13.2),(2.1,11.4)],-.22,.22),GOLD)]
 +two("pinion","head",lambda s:edge([(-.9,11.6),(1.0,11.4),(3.2,14.0),(3.8,16.4),(2.0,15.2),(1.6,16.2),(.2,14.2)],s*2.15-.15,s*2.15+.15),(248,248,250))
 +[(f"ruff_{i+1}","body",puff(x,9.1,z,1.25,.9),(222,214,200)) for i,(x,z) in enumerate(((3.1,-.8),(-3.1,-.8),(3.0,1.2),(-3.0,1.2),(1.2,2.2),(-1.2,2.2)))]
 +[(f"spark_{i+1}","weapon",plate([(x,y),(x+.5,y+.9),(x+.2,y+1.0),(x+.8,y+2.1),(x-.2,y+1.2),(x+.1,y+1.1),(x-.3,y+.3)],z,z+.25),ICEB) for i,(x,y,z) in enumerate(((1.4,10.3,-2.6),(4.4,10.4,-.4),(4.3,8.0,-3.4)))],drop=("band","fur"),mjolnir=(150,166,196))
# HYACINTHUS: the flower itself, opening behind him
look("hyacinthus",fan("bloom","body",7,210,0,7.2,[(-.5,8.6),(.5,8.6),(1.25,11.2),(.9,12.8),(0,14.0),(-.9,12.8),(-1.25,11.2)],1.75,((126,96,232),(178,150,255)))
 +[(f"skirt_{i+1}","body",rod([(math.sin(a)*1.6,4.7,math.cos(a)*1.2,.4),(math.sin(a)*2.4,3.4,math.cos(a)*1.9,.75),(math.sin(a)*3.0,2.2,math.cos(a)*2.5,.12)]),((126,96,232),(178,150,255))[i%2]) for i,a in enumerate(math.tau*k/8 for k in range(8))],chiton=[(3.0,GOLD),(99,(244,240,250))],torso=[(7.0,(244,240,250)),(99,SKIN)],strap=(126,96,232),scarf=(126,96,232),
 discus=[(99,(255,206,96))],discus_hub=(230,120,60))
# THOTH: a scribe's scrolls across his back
PAPY=(240,222,170)
look("thoth",[(f"scroll_{i+1}","body",rod([(x0,4.2,2.3,.55),(x1,10.6,2.4+.2*i,.55)]),[(5.0,(190,60,52)),(5.5,GOLD),(9.3,PAPY),(9.8,GOLD),(99,(190,60,52))]) for i,(x0,x1) in enumerate(((-1.4,-2.9),(1.4,2.9),(-.1,.1)))]
 +[(f"glyph_{i+1}","body",plate([(x-.4,y-.4),(x+.4,y-.4),(x+.4,y+.4),(x-.4,y+.4)],-1.95,-1.6),TURQ) for i,(x,y) in enumerate(((.9,6.2),(-.9,6.2)))],cloak=[(2.0,GOLD),(99,(44,96,196))],moon=(255,248,214))
# ATALANTA: the Calydonian boar, worn as a hood
BOAR,BOAR2=(108,72,56),(74,48,44)
look("atalanta",[("boar","head",lathe([(9.6,1.75,1.0,0,1.0),(10.8,2.0,2.0,0,.1),(12.4,1.7,1.9,0,-.1),(13.2,.9,1.2,0,0)],0,0,True),BOAR),("boar_snout","head",zlathe([(-4.2,11.5,.75,.6,0),(-3.6,11.5,.8,.7,0),(-1.6,11.8,1.3,1.0,0)]),BOAR),("boar_nose","head",zlathe([(-4.5,11.5,.6,.5,0),(-4.15,11.5,.6,.5,0)]),(226,150,140))]
 +two("tusk","head",lambda s:rod([(s*.7,11.0,-3.6,.24),(s*1.35,11.5,-4.1,.2),(s*1.3,12.7,-4.2,.05)]),(250,244,224))+two("boar_ear","head",lambda s:plate([(s*.9,12.4),(s*1.7,12.0),(s*2.3,14.2),(s*1.4,13.6)],-.3,.2),BOAR2)+two("boar_eye","head",lambda s:plate([(s*.5,12.3),(s*1.0,12.3),(s*1.0,12.7),(s*.5,12.7)],-2.15,-1.7),(255,210,90))
 +[(f"bristle_{i+1}","head" if y>8.4 else "body",edge([(z-.5,y-.8),(z+.6,y-.9),(z+1.7,y+1.0),(z,y+.6)],-.35,.35),BOAR2) for i,(y,z) in enumerate(((13.3,-.6),(12.6,.9),(11.2,1.8)))]+[("skin","body",plate([(-2.3,8.2),(2.3,8.2),(2.8,4.6),(1.9,3.0),(1.0,4.0),(0,2.4),(-1.0,4.0),(-1.9,3.0),(-2.8,4.6)],3.2,3.6),BOAR)],
 drop=("circlet","tusk","quiver","arrows"),tunic=[(3.2,GOLD),(9,(120,176,72))],torso=(120,176,72),boar_pelt=BOAR,hair=(214,96,44),braid=(214,96,44))
# MEDUSA: a cobra's hood behind the snakes, gold at her brow
look("medusa",[("cobra","head",plate([(-.9,8.8),(.9,8.8),(2.8,10.0),(3.7,12.2),(3.2,14.4),(1.5,15.8),(-1.5,15.8),(-3.2,14.4),(-3.7,12.2),(-2.8,10.0)],2.4,2.9),[(9.6,(70,120,60)),(99,(110,184,84))]),("cobra_rim","head",plate([(-.7,9.4),(.7,9.4),(2.2,10.4),(2.9,12.2),(2.5,13.9),(1.2,15.0),(-1.2,15.0),(-2.5,13.9),(-2.9,12.2),(-2.2,10.4)],2.15,2.5),(236,208,110)),
 ("diadem","head",plate([(-1.5,11.0),(1.5,11.0),(1.1,11.8),(.4,11.7),(0,12.7),(-.4,11.7),(-1.1,11.8)],-1.9,-1.5),GOLD)]+two("spot","head",lambda s:plate([(s*.9,12.6),(s*1.7,11.9),(s*2.3,12.8),(s*1.6,13.6)],2.8,3.05),(236,70,80)),hips=(76,150,78),wrap=(150,60,150))
# HUN BATZ: great ear spools and his book folded on his back
look("hun_batz",two("spool","head",lambda s:disc(xlathe,[(min(s*1.9,s*2.5),1.05),(max(s*1.9,s*2.5),1.05)],9.4,-.2),(84,214,168))+two("spool_gem","head",lambda s:disc(xlathe,[(min(s*2.4,s*2.75),.5),(max(s*2.4,s*2.75),.5)],9.4,-.2),(236,72,66))
 +[(f"page_{i+1}","body",slab([(-1.7,4.9),(1.7,4.9),(1.7,8.4),(-1.7,8.4)],"z",[(1.65+.42*i,1),(1.95+.42*i,1)]),c) for i,c in enumerate((PAPY,(206,70,60),PAPY))]
 +[(f"pot_{i+1}","body",lathe([(3.5,.5,.5,0),(4.3,.6,.6,0),(4.7,.4,.4,0)],x,-1.6,True),c) for i,(x,c) in enumerate(((1.7,(70,120,220)),(-1.7,(236,72,66))))]+two("quill","head",lambda s:plate([(s*1.6,10.9),(s*2.3,10.6),(s*4.6,12.2),(s*4.6,13.4),(s*3.2,12.9)],.1,.45),(236,72,66)),plume_1=(70,214,150),plume_2=(56,170,200),plume_3=(56,170,200))
# CHANG'E: the full moon follows her
look("chang_e",[("halo","body",disc(zlathe,[(2.9,10.6,3.7,3.7,1.5),(3.3,10.6,3.7,3.7,1.5)]),(255,250,222)),("halo_rim","body",units_more.ringed(0,10.6,3.1,3.8,.22),(150,176,240))]+[(f"crater_{i+1}","body",disc(zlathe,[(2.75,y,r,r,r*.4),(3.0,y,r,r,r*.4)],x),(226,222,200)) for i,(x,y,r) in enumerate(((2.2,12.2,.6),(-2.4,10.2,.5),(-1.4,13.0,.45)))])
# HEPHAESTUS: his forge goes with him, lit
SOOT2,EMB=(66,64,76),(255,150,50)
look("hephaestus",[("forge","body",slab([(-2.4,4.6),(2.4,4.6),(2.6,9.0),(-2.6,9.0)],"z",[(1.7,1),(4.4,.92)]),SOOT2),("forge_lid","body",lathe([(9.0,2.7,1.5,0),(9.7,2.2,1.1,0)],0,3.0,True),(196,140,70)),("grate","body",plate([(-1.6,5.4),(1.6,5.4),(1.6,7.8),(-1.6,7.8)],4.2,4.55),EMB)]
 +[(f"bar_{i+1}","body",plate([(x-.14,5.4),(x+.14,5.4),(x+.14,7.8),(x-.14,7.8)],4.5,4.7),SOOT2) for i,x in enumerate((-.8,0,.8))]
 +two("stack","body",lambda s:lathe([(9.0,.7,.7,0),(13.4,.55,.55,0),(13.4,.85,.85,0),(14.2,.85,.85,0)],s*1.6,3.2,True),[(13.3,SOOT2),(99,(196,140,70))])+two("glow","body",lambda s:lathe([(14.1,.6,.6,0),(15.0,.75,.75,0),(16.2,.1,.1,0)],s*1.6,3.2,True),[(15.0,(255,220,110)),(99,EMB)])
 +two("goggle","head",lambda s:disc(zlathe,[(-2.3,12.5,.7,.7,.28),(-1.8,12.5,.7,.7,.28)],s*.85),(196,140,70))+two("lens","head",lambda s:disc(zlathe,[(-2.45,12.5,.45,.45,.18),(-2.2,12.5,.45,.45,.18)],s*.85),(120,226,255)),beard=(196,84,40),hair=(196,84,40),moustache=(196,84,40),cap=(92,62,48))
# FREYA: a collar of falcon feathers
look("freya",fan("feather","body",7,170,0,7.0,[(-.5,8.2),(.5,8.2),(.85,11.4),(.35,13.2),(0,13.6),(-.35,13.2),(-.85,11.4)],2.0,((250,244,230),(186,140,92))),cage=(255,170,50),skirt=[(2.0,GOLD),(99,(60,110,196))],mantle=(250,244,230))
# PERSEPHONE: a girl gathering flowers: long loose hair, one blossom tucked in it, a soft dress like an upturned flower
ROSEP,BLUSH,HAIRP=(244,132,172),(255,206,222),(150,74,48)
look("persephone",[("gown","body",lathe([(.4,3.1,2.6,0),(1.4,2.7,2.2,0),(3.2,1.8,1.45,0),(5.2,1.1,.9,0)],0,0,True),[(1.2,BLUSH),(99,ROSEP)]),
 ("torso","body",lathe([(5.1,1.1,.9,0),(6.6,1.5,1.2,0),(7.3,1.45,1.1,0),(8.1,.9,.8,0)],0,0,True),[(7.3,ROSEP),(99,SKIN)]),("belt","body",lathe([(4.9,1.25,1.05,0),(5.4,1.25,1.05,0)]),(104,160,84)),
 ("hair_long","head",lathe([(2.8,.7,.3,0,2.1),(4.6,1.7,.6,0,1.9),(8.0,2.0,.7,0,1.5),(10.6,1.6,.6,0,1.2)],0,0,True),HAIRP)]
 +two("lock","head",lambda s:rod([(s*1.55,10.0,-.9,.4),(s*1.75,8.0,-1.1,.42),(s*1.5,6.0,-1.3,.12)]),HAIRP)
 +[("wreath","head",lathe([(10.1,1.95,1.95,0,.1),(10.6,1.95,1.95,0,.1)]),(104,160,84))]
 +[(f"blossom_{i+1}","head",rod([(1.3,11.1,-1.0,.35),(1.3+.8*math.cos(a),11.2+.5*math.sin(a),-1.1-.6*math.sin(a),.5),(1.3+1.6*math.cos(a),11.5+.9*math.sin(a),-1.2-1.2*math.sin(a),.12)]),BLUSH) for i,a in enumerate(math.tau*k/5+.3 for k in range(5))]
 +[("blossom_heart","head",puff(1.3,11.7,-1.3,.5,.4),GOLD),("stem","weapon",rod([(2.8,2.4,-1.1,.2),(2.8,9.4,-1.1,.2)]),(104,160,84)),("tulip","weapon",lathe([(9.2,.4,.4,0),(10.2,1.05,1.05,0),(11.6,.85,.85,0),(12.2,.3,.3,0)],2.8,-1.1,True),ROSEP)],
 drop=("gown","gown_front","torso","belt","hair_long","crown","branch","bloom","bloom_heart","leaf_1","leaf_2")+tuple(f"flower_{i}" for i in range(1,7)),hair=HAIRP)
# AH PUCH: the owl opens its wings over him
look("ah_puch",two("owl_wing","head",lambda s:flat([(1.2,12.2),(3.0,14.4),(5.4,15.0),(5.8,13.4),(4.9,13.6),(5.0,12.2),(4.0,12.6),(3.8,11.2),(2.9,11.8),(2.4,10.9),(1.4,11.4)],s,.2,.65),[(12.4,(84,64,52)),(13.8,(150,112,82)),(99,(206,168,120))])
 +[(f"wisp_{i+1}","body",rod([(x,1.0,z,.4),(x*1.25,2.6,z*1.2,.32),(x*1.1,4.2,z*1.4,.06)]),(150,230,90)) for i,(x,z) in enumerate(((2.0,-1.2),(-2.0,-1.2),(2.1,1.4),(-2.1,1.4)))],owl_eye_right=(255,196,40),owl_eye_left=(255,196,40),skirt=[(2.5,(150,230,90)),(99,(44,70,60))],flap=[(1.6,GOLD),(99,(110,170,70))])
# TU'ER SHEN: the red thread, looped about him and never knotted
look("tuer_shen",[("loop","body",rod([(3.5*math.sin(a),5.6+1.1*math.sin(a*2),3.2*math.cos(a),.2) for a in (math.tau*k/16 for k in range(17))]),(255,60,80)),("loop_2","body",rod([(3.9*math.sin(a+.6),4.6-1.0*math.sin(a*2),3.5*math.cos(a+.6),.17) for a in (math.tau*k/16 for k in range(17))]),(255,130,140)),
 ("moon","body",disc(zlathe,[(2.6,9.6,2.6,2.6,1.05),(3.0,9.6,2.6,2.6,1.05)]),(255,232,170))])
# PYTHIA: the python over her shoulders, laurel on her hood
PYT,PYT2=(120,200,90),(236,226,120)
look("pythia",[("python","body",rod([(-2.6,3.0,-1.9,.3),(-2.9,5.2,-1.6,.55),(-3.0,7.6,.2,.7),(-1.6,8.4,2.0,.75),(1.4,8.4,2.2,.75),(3.0,8.0,.6,.72),(3.1,8.4,-1.4,.66),(3.4,10.2,-2.0,.6),(3.5,11.8,-1.8,.55)]),[(5.0,PYT2),(7.7,PYT),(8.4,PYT2),(99,PYT)]),("python_head","body",zlathe([(-3.6,12.2,.45,.3,0),(-2.9,12.3,.85,.5,0),(-1.5,12.1,.7,.55,0)],3.5),PYT),
 ("tongue","body",rod([(3.5,12.0,-3.5,.12),(3.5,11.7,-4.6,.05)]),(236,60,70))]+[(f"bay_{i+1}","head",rod([(math.sin(a)*2.0,11.0,math.cos(a)*2.1+.3,.42),(math.sin(a)*2.7,11.9,math.cos(a)*2.8+.3,.5),(math.sin(a+.25)*3.1,12.9,math.cos(a+.25)*3.2+.3,.07)]),(250,210,90)) for i,a in enumerate(math.tau*(k+.5)/10 for k in range(10))]
 +[("sight","head",plate([(-.9,11.3),(0,10.8),(.9,11.3),(0,11.9)],-2.15,-1.8),(255,250,230)),("sight_iris","head",plate([(-.3,11.05),(.3,11.05),(.3,11.65),(-.3,11.65)],-2.3,-2.1),(60,196,160))],hood=(132,70,190),torso=(132,70,190),orb=(150,255,214))
# THELXI THE SIREN: coral hair, great fins for ears, a fin down her back
FINA,FINB=(90,230,214),(255,206,120)
look("siren",two("earfin","head",lambda s:flat([(1.3,9.0),(2.6,8.6),(4.4,9.6),(3.5,10.2),(4.9,11.4),(3.5,11.5),(4.2,13.4),(2.6,12.4),(1.4,11.0)],s,.1,.4),[(10.0,FINB),(99,FINA)])+[("dorsal","body",edge([(1.6,8.0),(3.6,8.6),(3.1,7.0),(4.4,6.2),(3.3,5.2),(4.2,3.8),(2.4,3.4),(1.6,4.0)],-.18,.18),[(4.6,FINB),(99,FINA)]),
 ("crest","head",edge([(-1.7,11.0),(-1.2,13.2),(0,12.4),(.8,14.0),(1.6,12.4),(2.8,13.2),(2.4,11.0)],-.2,.2),FINA)]+two("fluke","body",lambda s:flat([(1.4,1.6),(3.6,2.4),(5.0,1.6),(4.0,.4),(1.6,.5)],s,.8,1.3),[(1.0,FINB),(99,FINA)])+[(f"pearl_{i+1}","body",puff(x,7.5,-1.5,.38,.38),(252,246,240)) for i,x in enumerate((-1.1,-.4,.4,1.1))],hair=(255,112,96),hair_long=(255,112,96))
# KHEPRI: the wing cases stand open
IRI,IRI2=(40,190,170),(90,120,230)
look("khepri",two("open_case","wing_*",lambda s:flat([(.4,8.2),(2.4,9.6),(4.6,9.4),(5.4,7.6),(4.6,5.4),(2.8,4.0),(1.0,4.6)],s,1.95,2.45),[(5.6,IRI2),(7.4,IRI),(8.8,(120,236,190)),(99,GOLD)])+two("gauze","wing_*",lambda s:flat([(.5,6.6),(3.2,5.6),(4.6,3.6),(4.2,1.8),(2.6,1.0),(.9,2.2)],s,1.5,1.7),(236,224,170)),case_right=[(3.0,GOLD),(99,IRI)],case_left=[(3.0,GOLD),(99,IRI)],sun=(255,170,50),dawn=(255,170,50))
# ARACHNE: a web spun between her shoulders
SILK=(240,236,250)
look("arachne",[(f"strand_{i+1}","body",rod([(0,7.2,1.9,.14),(4.4*math.cos(a),7.6+4.4*math.sin(a),2.6,.12)]),SILK) for i,a in enumerate(math.radians(15+37.5*k) for k in range(5))]
 +[(f"ring_{j+1}","body",rod([(r*math.cos(a),7.5+r*math.sin(a),2.2+.1*r,.13) for a in (math.radians(15+37.5*k) for k in range(5))]),SILK) for j,r in enumerate((1.8,3.0,4.1))],mark=(255,70,130),torso=(190,80,190),**{f"eye_{i}":(255,70,110) for i in range(1,5)})
# CHARON: the ferry's lamp held high on its pole, coins on his eyes
look("charon",[("pole","boat",rod([(1.6,1.6,4.6,.26),(1.8,9.0,4.8,.22),(1.2,13.2,4.4,.2),(-.6,13.8,3.6,.14)]),(150,102,66)),("lamp","boat",lathe([(10.8,.5,.5,0),(11.2,.95,.95,0),(12.7,.95,.95,0),(13.3,.3,.3,0)],-.6,3.6,True),[(11.2,GOLD),(12.7,(120,255,226)),(99,GOLD)])]
 +[(f"soul_{i+1}","boat",rod([(x,2.0,z,.5),(x*1.1,3.2,z+.2,.4),(x*.8,4.6,z+.5,.06)]),(150,240,226)) for i,(x,z) in enumerate(((1.5,-3.2),(-1.5,-2.6),(-1.4,3.4)))],hood=(58,62,88),robe=[(1.8,(40,44,64)),(99,(74,82,112))])
# RAIJIN: storm marks on every drum
def octo(rows,cx=0,cz=0):   # an eight-sided drum lying flat: (height, half width)
    m=deck([(x,z) for x,z in [(2.0,.85),(.85,2.0),(-.85,2.0),(-2.0,.85),(-2.0,-.85),(-.85,-2.0),(.85,-2.0),(2.0,-.85)]],[(y,w/2.) for y,w in rows]);m.vv=[(x+cx,y,z+cz) for x,y,z in m.vv];m.v={c:i for i,c in enumerate(m.vv)};return m
def deck(pts,rows):   # a flat outline seen from above, in (x, z), at the heights in rows
    m=slab(pts,"z",rows);m.vv=[(x,z,y) for x,y,z in m.vv];m.v={c:i for i,c in enumerate(m.vv)};return m.fix()
look("raijin",[(f"mark_{i+1}","drums",disc(zlathe,[(1.45,CY+R*math.sin(a),.45,.45,.18),(1.65,CY+R*math.sin(a),.45,.45,.18)],R*math.cos(a)),(40,60,150)) for i,a in enumerate(math.radians(-42+264*k/5) for k in range(6)) for CY,R in((9.4,5.6),)],scarf_right=(90,210,255),scarf_left=(90,210,255),belt=(90,210,255))
# LESS: from above, small pieces turn into noise. Each champion keeps one or two large shapes; whatever only filled the gaps between them goes
def n_(s,a,b):return tuple(f"{s}_{i}" for i in range(a,b+1))
LEAFG=(110,190,92)
def band(y,r,z=0):return lathe([(y,r,r,0,z),(y+.55,r,r,0,z)])
look("zeus",drop=("cloud_1","cloud_2","cloud_5","cloud_6","cloud_7","flash_4","flash_5","sash"))
look("poseidon",drop=("coral_right","coral_left","twig_right","twig_left","scale_sash","shell_clasp"))
look("hades",drop=("fire_4","fire_5","lamp_right","lamp_left")+n_("lick",1,4))
look("raijin",drop=n_("mark",1,6)+("spike_5","spike_6","spike_7"))
look("ne_zha",drop=n_("petal",1,8)+("flame_1","flame_2","spoke_right","spoke_left","lotus"))
look("thor",[("fur","body",lathe([(8.0,3.6,2.4,0,.5),(8.9,3.9,2.7,0,.5),(9.9,2.2,1.7,0,.5)],0,0,True),(222,214,200))],drop=n_("ruff",1,6)+n_("spark",1,3)+("rune","strap"))
look("patroclus",[("wreath","head",band(10.1,2.05,.1),LEAFG)],drop=tuple(p[0] for p in S.U["patroclus"][1] if p[0].startswith("leaf_")))
look("pythia",[("wreath","head",band(10.5,2.3,.35),(250,214,96))],drop=n_("bay",1,10)+("sight","sight_iris"))
look("hyacinthus",drop=n_("skirt",1,8)+n_("petal",3,7))
# She sits where the oracle sat: in the bowl of a bronze tripod, over the crack in the rock; ivory and laurel, so that purple is Hecate's
IVORY,LAUREL,BRONZ=(246,238,214),(88,164,84),(196,124,62)
look("pythia",[("bowl","body",octo([(1.9,2.0),(2.6,3.2),(3.7,3.7),(4.1,3.3)]),[(3.6,BRONZ),(99,GOLD)])]
 +[(f"tripod_{i+1}","body",rod([(math.sin(a)*3.2,3.2,math.cos(a)*3.0,.42),(math.sin(a)*4.0,.2,math.cos(a)*3.8,.34)]),BRONZ) for i,a in enumerate((math.pi/3,math.pi,-math.pi/3))]
 +two("leaf","head",lambda s:plate([(s*.6,10.8),(s*2.0,11.2),(s*3.2,13.2),(s*2.0,12.7),(s*1.8,14.0),(s*1.0,12.7),(s*.5,13.4)],-2.0,-1.55),LAUREL),
 hood=IVORY,torso=IVORY,sash=LAUREL,sash_tail=[(2.0,GOLD),(9,LAUREL)],robe=[(1.2,LAUREL),(99,IVORY)],arm_right=[(5.0,(214,160,120)),(5.6,GOLD),(99,IVORY)],arm_left=[(5.0,(214,160,120)),(5.6,GOLD),(99,IVORY)])
look("xochipilli",drop=n_("petal",1,8)+n_("flower",1,4)+("ribbon",))
look("chang_e",drop=n_("crater",1,3)+("halo_rim","ribbon_end_right","ribbon_end_left"))
look("tuer_shen",drop=("loop_2","moon","wrap"))
look("ah_puch",drop=n_("wisp",1,4)+("bell_1","bell_2","eye_4","eye_5"))
# A ginger howler with a lion's ruff, so that he is no second Xochipilli
GING,GING2,SOOT=(206,112,44),(244,164,72),(52,38,42)
look("hun_batz",[(f"mane_{i+1}","head",rod([(math.sin(a)*1.5,9.9+math.cos(a)*1.4,.1,.75),(math.sin(a)*2.9,9.9+math.cos(a)*2.7,.5,.8),(math.sin(a)*3.9,9.9+math.cos(a)*3.7,.9,.1)]),(GING2,GING)[i%2]) for i,a in enumerate(math.tau*k/10 for k in range(10))],
 drop=("page_2","page_3","pot_1","pot_2","quill_right","quill_left","plume_1","plume_2","plume_3","spool_right","spool_left","spool_gem_right","spool_gem_left","ruff"),
 torso=GING,belly=GING2,head=GING,face=SOOT,muzzle=(96,66,60),ear_right=SOOT,ear_left=SOOT,collar=GOLD,arm_right=[(4.6,SOOT),(5.6,GOLD),(99,GING)],arm_left=[(4.6,SOOT),(5.6,GOLD),(99,GING)],leg_right=[(.7,SOOT),(1.4,GOLD),(99,GING)],leg_left=[(.7,SOOT),(1.4,GOLD),(99,GING)],tail_a=GING,tail_b=GING2,loincloth=(240,226,196),loin_flap=[(2.0,(206,60,52)),(99,(240,226,196))])
look("thoth",drop=("glyph_1","glyph_2","scroll_3"))
look("siren",drop=n_("pearl",1,4)+("fluke_right","fluke_left"))
look("arachne",drop=("ring_1","eye_3","eye_4"))
look("charon",drop=n_("soul",1,3))
look("polyphemus",drop=n_("wool",1,4))
look("medusa",drop=("spot_right","spot_left"))
# THE DUMMY: straw and sackcloth on a post, for the practice range
STRAW,SACK,ROPE,POST=(214,178,96),(196,166,122),(120,84,56),(112,80,55)
S.U["dummy"]=(B.person("dummy",hip=3.2,wst=4.8,sh=7.6,neck=8.0,ax=2.5,lx=.95,wy=4.6,wz=-1.1),[
 ("post","leg_right",lathe([(0,.55,.55,0),(5.2,.55,.55,0)]),POST),("foot","leg_left",lathe([(0,2.0,2.0,0),(.7,1.7,1.7,0)]),ROPE),
 ("trunk","body",lathe([(3.4,1.6,1.3,0),(4.4,2.2,1.7,0),(7.4,2.3,1.8,0),(8.3,1.3,1.1,0)],0,0,True),[(4.0,STRAW),(99,SACK)]),("rope","body",lathe([(5.2,2.35,1.85,0),(5.8,2.35,1.85,0)]),ROPE),
 ("ring_1","body",disc(zlathe,[(-2.0,6.6,1.5,1.5,.6),(-1.7,6.6,1.5,1.5,.6)]),(240,236,224)),("ring_2","body",disc(zlathe,[(-2.15,6.6,.95,.95,.4),(-1.9,6.6,.95,.95,.4)]),(206,60,52)),("ring_3","body",disc(zlathe,[(-2.3,6.6,.4,.4,.16),(-2.05,6.6,.4,.4,.16)]),(240,236,224)),
 ("head","head",lathe([(8.2,1.2,1.2,0),(9.0,1.6,1.6,0),(10.6,1.6,1.6,0),(11.4,.9,.9,0)],0,0,True),SACK),("tie","head",lathe([(8.1,1.35,1.35,0),(8.6,1.35,1.35,0)]),ROPE),("tuft","head",lathe([(11.2,.7,.7,0),(12.6,1.0,1.0,0)],0,0,True),STRAW)]
 +two("arm","arm_*",lambda s:slab([(s*1.8,6.8),(s*4.4,6.8),(s*4.4,7.8),(s*1.8,7.8)],"z",[(-.5,1),(.5,1)]),SACK)
 +two("hand","arm_*",lambda s:slab([(s*4.3,6.7),(s*5.3,6.4),(s*5.3,8.2),(s*4.3,7.9)],"z",[(-.6,1),(.6,1)]),STRAW))
COL["dummy"]={p[0]:p[3] for p in S.U["dummy"][1]};S.U["dummy"]=(S.U["dummy"][0],[p[:3] for p in S.U["dummy"][1]])
H.ALIAS["dummy"]="hoplite";H.MORE_HABITS["dummy"]=H.MORE_HABITS["patroclus"];ALL.append("dummy")
# EITRI: the dwarf who forged Mjolnir. Broad as a door and half as high; a copper beard to his knees, the bellows on his back, a hammer the size of his chest
COPPER,HIDE,COAL,STEELY=(222,112,44),(136,88,56),(70,64,74),(150,160,178)
def stout(c):return lathe([(3.0,1.1,1.25,0),(4.0,1.1,1.25,0),(4.0,1.35,1.5,0),(5.2,1.35,1.5,0),(5.2,1.1,1.25,0),(7.2,1.55,1.65,0),(8.0,1.0,1.1,0)],c,0,True)
S.U["eitri"]=(B.person("eitri",hip=2.4,wst=3.8,sh=7.6,neck=8.0,ax=3.9,lx=1.5,wy=3.6,wz=-1.3),[
 ("arm_right","arm_right",stout(3.9),[(4.0,(232,178,140)),(5.2,GOLD),(99,(232,178,140))]),("arm_left","arm_left",stout(-3.9),[(4.0,(232,178,140)),(5.2,GOLD),(99,(232,178,140))]),
 ("leg_right","leg_right",lathe([(0,1.2,1.7,0,-.3),(1.0,1.2,1.5,0,-.2),(1.0,1.0,1.1,0),(2.7,1.2,1.3,0)],1.5,0,True),[(1.0,COAL),(99,HIDE)]),("leg_left","leg_left",lathe([(0,1.2,1.7,0,-.3),(1.0,1.2,1.5,0,-.2),(1.0,1.0,1.1,0),(2.7,1.2,1.3,0)],-1.5,0,True),[(1.0,COAL),(99,HIDE)]),
 ("torso","body",lathe([(2.2,2.8,2.1,0),(4.4,3.0,2.3,0),(6.8,3.3,2.3,0),(7.9,2.7,1.8,0),(8.4,1.5,1.2,0)],0,0,True),[(4.0,HIDE),(99,(94,72,116))]),("belt","body",lathe([(3.5,3.15,2.45,0),(4.3,3.15,2.45,0)]),COAL),
 ("bellows","body",slab([(-2.3,3.4),(2.3,3.4),(3.0,8.2),(0,10.6),(-3.0,8.2)],"z",[(2.0,1),(2.5,1)]),HIDE),("fold_1","body",slab([(-2.0,3.8),(2.0,3.8),(2.6,8.0),(0,10.0),(-2.6,8.0)],"z",[(2.5,1),(3.1,.9),(3.1,1),(3.7,.9)]),(236,190,120)),("bellows_back","body",slab([(-2.3,3.4),(2.3,3.4),(3.0,8.2),(0,10.6),(-3.0,8.2)],"z",[(3.7,1),(4.2,1)]),HIDE),("nozzle","body",lathe([(10.2,.55,.55,0),(11.8,.4,.4,0),(11.8,.6,.6,0),(12.4,.6,.6,0)],0,3.1,True),[(11.7,GOLD),(99,EMB)]),
 ("head","head",head(8.0,2.8,1.7,1.6),(232,178,140)),("nose","head",lathe([(8.9,.3,.4,0),(9.4,.42,.55,0),(9.8,.3,.35,0)],0,-1.75,True),(214,140,108)),
 ("beard","head",plate([(-1.9,9.3),(-.6,8.9),(.6,8.9),(1.9,9.3),(2.1,7.4),(1.5,4.4),(.5,2.6),(-.5,2.6),(-1.5,4.4),(-2.1,7.4)],-3.0,-1.7),COPPER),("ring_low","head",plate([(-1.1,4.0),(1.1,4.0),(1.0,3.3),(-1.0,3.3)],-3.2,-1.6),GOLD),("ring_mid","head",plate([(-1.95,6.2),(1.95,6.2),(1.8,5.5),(-1.8,5.5)],-3.2,-1.6),GOLD),
 ("moustache","head",plate([(-.2,9.3),(.2,9.3),(2.5,8.5),(2.9,7.5),(1.2,8.2),(0,8.6),(-1.2,8.2),(-2.9,7.5),(-2.5,8.5)],-3.3,-2.9),(248,150,70)),("cap","head",lathe([(10.0,1.95,1.9,0,.05),(10.7,1.9,1.85,0,.05),(11.8,1.0,1.0,0,.2)],0,0,True),COAL),("cap_band","head",lathe([(10.0,2.05,2.0,0,.05),(10.5,2.05,2.0,0,.05)],0,0,True),GOLD),
 ("handle","weapon",rod([(4.0,1.2,-1.3,.34),(4.0,10.6,-1.3,.34)]),HIDE),("maul","weapon",slab([(8.6,-4.2),(8.6,1.6),(12.2,1.6),(12.2,-4.2)],"x",[(2.3,1),(5.7,1)]),STEELY),("maul_band","weapon",slab([(8.35,-2.0),(8.35,-.6),(12.45,-.6),(12.45,-2.0)],"x",[(2.05,1),(5.95,1)]),GOLD),("hot","weapon",slab([(8.9,-4.9),(8.9,-4.2),(11.9,-4.2),(11.9,-4.9)],"x",[(2.6,1),(5.4,1)]),EMB)])
COL["eitri"]={p[0]:p[3] for p in S.U["eitri"][1]};S.U["eitri"]=(S.U["eitri"][0],[p[:3] for p in S.U["eitri"][1]])
H.ALIAS["eitri"]="supplicant";H.MORE_HABITS["eitri"]=H.MORE_HABITS["hephaestus"];ALL.append("eitri")
def whole(n,G,A,alias,habit):   # a champion built here from nothing: parts carry their colours
    S.U[n]=(G,[p[:3] for p in A]);COL[n]={p[0]:p[3] for p in A};H.ALIAS[n]=alias;H.MORE_HABITS[n]=H.MORE_HABITS[habit];ALL.append(n)
# URIEL: white robe, bronze skin, two great wings of fire, and the sword that turned every way
BRZ,WHITE,FL1,FL2,FL3=(156,98,66),(246,240,228),(255,236,150),(255,164,62),(226,78,40)
def limb(c):return lathe([(4.3,.68,.82,0),(5.4,.68,.82,0),(5.4,.8,.95,0),(6.3,.8,.95,0),(6.3,.66,.8,0),(8.0,.88,1.0,0)],c,0,True)
FIREW=[(.5,6.4),(1.6,9.0),(3.4,12.0),(5.2,13.8),(8.0,14.6),(6.7,12.9),(8.6,12.6),(6.9,11.0),(8.5,10.0),(6.5,9.2),(7.7,7.6),(5.6,7.6),(6.3,5.6),(4.2,6.4),(4.2,4.4),(2.4,5.4)]
whole("uriel",B.person("uriel",hip=3.0,wst=4.9,sh=7.8,neck=8.2,ax=2.65,lx=1.0,wy=4.6,wz=-1.1,extra={"wing_right":("body",(.9,7.2,1.5)),"wing_left":("body",(-.9,7.2,1.5))}),
 [(f"arm_{k}",f"arm_{k}",limb(s*2.65),[(5.4,BRZ),(6.3,GOLD),(99,BRZ)]) for s,k in((1,"right"),(-1,"left"))]+[(f"leg_{k}",f"leg_{k}",shin(s*1.0,1.0,3.2),[(.8,GOLD),(99,BRZ)]) for s,k in((1,"right"),(-1,"left"))]
 +[("robe","body",lathe([(1.4,2.7,2.1,0),(3.0,2.2,1.7,0),(5.2,1.65,1.25,0)],0,0,True),[(2.0,FL2),(99,WHITE)]),("sash","body",lathe([(4.7,1.9,1.45,0),(5.5,1.9,1.45,0)]),FL3),("sash_end","body",plate([(-.6,5.0),(.7,5.0),(1.0,1.2),(-.3,1.7)],-2.4,-2.0),FL3),
  ("torso","body",lathe([(5.2,1.6,1.2,0),(7.2,2.1,1.45,0),(8.2,1.6,1.15,0)],0,0,True),WHITE),("collar","body",lathe([(7.4,2.35,1.7,0),(7.9,2.25,1.6,0),(8.4,1.2,1.05,0)],0,0,True),GOLD),("hand_mark","body",plate([(-.7,5.9),(.7,5.9),(.8,6.9),(0,7.5),(-.8,6.9)],-1.95,-1.4),FL2),
  ("head","head",head(8.2,2.8,1.4,1.4),BRZ),("hair","head",lathe([(9.0,1.6,1.1,0,.7),(10.7,1.7,1.75,0,.1),(11.7,1.3,1.35,0,.2)],0,0,True),(62,38,34))]
 +[(f"flame_{i+1}","head",plate([(x-.5,11.0),(x+.5,11.0),(x+.55,12.0),(x+dx,h),(x-.45,12.1)],z,z+.45),[(11.8,FL3),(12.8,FL2),(99,FL1)]) for i,(x,z,dx,h) in enumerate(((0,-1.0,0,14.4),(.9,-.3,.4,13.6),(-.9,-.3,-.4,13.6),(.4,.7,.2,14.0),(-.4,1.0,-.2,13.8)))]
 +[("halo","head",units_more.ringed(0,11.4,2.0,2.6,.2),FL1)]
 +[(f"wing_{k}_{p}",f"wing_{k}",plate([(s*(.9+(x-.9)*q),7.2+(y-7.2)*q) for x,y in FIREW],z,z+.3),c) for s,k in((1,"right"),(-1,"left")) for p,q,z,c in(("back",1.0,1.95,FL3),("mid",.8,1.65,FL2),("heart",.55,1.35,FL1))]
 +[("grip","weapon",rod([(2.85,2.6,-1.1,.26),(2.85,5.2,-1.1,.26)]),(120,78,50)),("guard","weapon",plate([(1.4,5.1),(4.3,5.1),(4.7,6.0),(3.4,5.7),(2.3,5.7),(1.0,6.0)],-1.45,-.75),GOLD),
  ("blade","weapon",plate([(2.2,5.6),(3.5,5.6),(4.0,7.2),(3.4,8.8),(4.1,10.6),(3.4,12.2),(3.9,13.8),(2.85,16.6),(1.9,13.8),(2.4,12.2),(1.7,10.6),(2.4,8.8),(1.8,7.2)],-1.3,-.9),[(7.4,FL2),(99,FL3)]),("core","weapon",plate([(2.5,5.7),(3.2,5.7),(3.2,13.0),(2.85,14.6),(2.5,13.0)],-1.45,-.75),FL1)],"oracle","ra")
# MEPHISTO: red doublet, a black cloak with a red lining, a cock's feather in his cap, a long sword and one hoof
DEVR,BLK,PALEM,LIN=(204,34,48),(38,30,42),(226,196,176),(150,20,40)
def sleeve(c):return lathe([(4.4,.5,.6,0),(5.0,.5,.6,0),(5.0,.72,.85,0),(5.6,.72,.85,0),(5.6,.56,.7,0),(6.7,.62,.76,0),(6.7,1.0,1.1,0),(8.0,.95,1.05,0)],c,0,True)
whole("mephisto",B.person("mephisto",hip=3.7,wst=5.1,sh=7.9,neck=8.3,ax=2.45,lx=.9,wy=4.7,wz=-1.1),
 [(f"arm_{k}",f"arm_{k}",sleeve(s*2.45),[(5.0,PALEM),(5.6,GOLD),(6.7,DEVR),(99,BLK)]) for s,k in((1,"right"),(-1,"left"))]
 +[("leg_right","leg_right",shin(.9,.95,3.8),[(1.4,(92,58,40)),(99,DEVR)]),("leg_left","leg_left",lathe([(0,.95,1.1,0,-.1),(.8,.8,.95,0),(.8,.45,.55,0,.2),(1.9,.5,.6,0,.3),(3.8,.75,.9,0)],-.9,0,True),[(.8,(24,20,26)),(1.9,(92,66,58)),(99,DEVR)]),
  ("breeches","body",lathe([(3.0,2.0,1.6,0),(3.9,2.15,1.75,0),(5.0,1.5,1.2,0)],0,0,True),BLK),("belt","body",lathe([(4.8,1.65,1.3,0),(5.4,1.65,1.3,0)]),GOLD),("torso","body",lathe([(5.0,1.45,1.1,0),(7.2,1.95,1.35,0),(8.3,1.4,1.05,0)],0,0,True),DEVR),("front","body",plate([(-.35,5.4),(.35,5.4),(.7,8.0),(-.7,8.0)],-1.75,-1.2),BLK),
  ("cloak","body",plate([(-1.6,8.3),(1.6,8.3),(3.4,6.6),(3.7,3.4),(4.0,.8),(2.5,1.4),(1.3,.6),(0,1.3),(-1.3,.6),(-2.5,1.4),(-4.0,.8),(-3.7,3.4),(-3.4,6.6)],1.75,2.15),BLK),("lining","body",plate([(-1.5,8.0),(1.5,8.0),(3.0,6.4),(3.3,3.4),(3.5,1.4),(-3.5,1.4),(-3.3,3.4),(-3.0,6.4)],1.45,1.75),LIN),
  ("collar_right","body",plate([(.5,7.8),(2.4,7.9),(3.3,10.6),(1.9,9.8)],.5,1.0),[(99,LIN)]),("collar_left","body",plate([(-.5,7.8),(-2.4,7.9),(-3.3,10.6),(-1.9,9.8)],.5,1.0),[(99,LIN)]),
  ("head","head",head(8.3,2.8,1.3,1.35),PALEM),("hair","head",lathe([(9.2,1.45,1.0,0,.65),(10.9,1.5,1.55,0,.1),(11.4,1.3,1.35,0,.1)],0,0,True),BLK),("beard","head",plate([(-.55,9.0),(.55,9.0),(.25,8.0),(0,7.2),(-.25,8.0)],-1.75,-1.3),BLK),("brow_right","head",plate([(.15,10.0),(1.1,10.6),(1.15,10.95),(.15,10.35)],-1.65,-1.3),BLK),("brow_left","head",plate([(-.15,10.0),(-1.1,10.6),(-1.15,10.95),(-.15,10.35)],-1.65,-1.3),BLK),
  ("horn_right","head",rod([(1.0,11.4,-1.0,.36),(1.5,12.4,-1.4,.26),(1.4,13.2,-1.7,.08)]),(230,206,170)),("horn_left","head",rod([(-1.0,11.4,-1.0,.36),(-1.5,12.4,-1.4,.26),(-1.4,13.2,-1.7,.08)]),(230,206,170)),
  ("cap","head",lathe([(11.0,2.0,2.0,0,.1),(11.5,2.0,2.0,0,.1),(11.5,1.5,1.5,0,.2),(12.5,1.1,1.1,0,.4)],0,0,True),[(11.5,BLK),(99,DEVR)]),("feather","head",edge([(.2,11.6),(1.2,12.0),(2.6,14.0),(4.4,14.9),(6.0,14.2),(4.9,13.7),(5.3,13.0),(3.8,12.8),(3.7,12.0),(2.2,11.5)],1.3,1.6),(255,64,60)),
  ("hilt","weapon",rod([(2.6,3.4,-1.1,.22),(2.6,5.0,-1.1,.22)]),BLK),("guard","weapon",plate([(1.4,4.9),(3.8,4.9),(3.8,5.4),(1.4,5.4)],-1.6,-.6),GOLD),("rapier","weapon",rod([(2.6,5.2,-1.1,.24),(2.6,12.0,-1.1,.2),(2.6,14.2,-1.1,.06)]),(214,220,232))],"oracle","set")
# HECATE: three faces under one crescent crown, a dark robe over saffron, a torch in each hand, keys at her belt
DUSKP,PLUM,SAFF,PURF=(62,44,98),(104,62,146),(238,178,66),(206,120,255)
def torch(s):x=s*2.5;return[("rod",rod([(x,2.4,-1.3,.24),(x,8.6,-1.3,.34)]),(104,70,48)),("cup",lathe([(8.4,.5,.5,0),(9.5,.8,.8,0)],x,-1.3,True),GOLD),("fire",lathe([(9.4,.7,.7,0),(10.6,.95,.95,0),(12.0,.5,.5,0),(13.2,.08,.08,0)],x,-1.3,True),PURF),("wick",lathe([(9.5,.4,.98,0),(10.8,.45,1.05,0),(11.6,.1,.4,0)],x,-1.3,True),(255,224,130))]
SK3=(214,172,142)
whole("hecate",B.person("hecate",hip=2.6,wst=5,sh=7.6,neck=8.0,ax=2.5,lx=.9,wy=4.8,wz=-1.1),
 [(f"arm_{k}",f"arm_{k}",slim(s*2.5),[(5.3,SK3),(6.0,GOLD),(99,PLUM)]) for s,k in((1,"right"),(-1,"left"))]+[(f"leg_{k}",f"leg_{k}",shin(s*.9,.9,2.6),DUSKP) for s,k in((1,"right"),(-1,"left"))]
 +[("robe","body",lathe([(.4,2.9,2.4,0),(2.6,2.2,1.7,0),(5.1,1.6,1.2,0)],0,0,True),[(1.1,PURF),(99,DUSKP)]),("robe_front","body",plate([(-.9,5.0),(.9,5.0),(1.5,.7),(-1.5,.7)],-2.45,-1.1),[(1.3,GOLD),(99,SAFF)]),("belt","body",lathe([(4.8,1.8,1.35,0),(5.4,1.8,1.35,0)]),GOLD),
  ("key_1","body",plate([(1.0,4.8),(1.35,4.8),(1.35,2.9),(1.9,2.9),(1.9,2.4),(1.0,2.4)],-2.4,-2.1),GOLD),("torso","body",lathe([(5.3,1.45,1.05,0),(7.0,1.75,1.3,0),(8.1,1.5,1.1,0)],0,0,True),PLUM),("mantle","body",lathe([(6.6,2.5,1.9,0,.1),(7.5,2.5,1.9,0,.1),(8.4,1.4,1.3,0,.2)],0,0,True),[(7.0,GOLD),(99,DUSKP)]),
  ("head","head",head(8.0,2.9,1.35,1.35),SK3),("hair","head",lathe([(8.5,1.6,1.0,0,.7),(10.6,1.7,1.7,0,.15),(11.5,1.3,1.35,0,.15)],0,0,True),(38,28,56)),("hair_long","head",plate([(-1.6,10.4),(1.6,10.4),(2.2,6.2),(1.2,3.4),(0,4.2),(-1.2,3.4),(-2.2,6.2)],1.45,2.1),(38,28,56))]
 +[(f"face_{k}","head",lathe([(8.4,.75,.85,0),(10.4,.85,.95,0),(11.0,.6,.7,0)],s*1.75,.45,True),(236,226,240)) for s,k in((1,"right"),(-1,"left"))]+[(f"eye_{k}","head",slab([(9.4,-.1),(10.0,-.1),(10.0,.8),(9.4,.8)],"x",[(s*2.5,1),(s*2.75,1)] if s>0 else [(-2.75,1),(-2.5,1)]),PURF) for s,k in((1,"right"),(-1,"left"))]
 +[("crown","head",lathe([(10.8,2.0,2.0,0,.1),(11.4,2.0,2.0,0,.1)]),GOLD),("crescent","head",plate([(0,11.4),(1.3,11.8),(2.3,13.0),(2.5,14.8),(1.6,13.6),(.6,12.9),(-.6,12.9),(-1.6,13.6),(-2.5,14.8),(-2.3,13.0),(-1.3,11.8)],-.5,-.05),(244,236,255))]
 +[("t_"+n,"weapon",g,c) for n,g,c in torch(1)]+[("l_"+n,"arm_left",g,c) for n,g,c in torch(-1)],"oracle","chang_e")
# KHIONE: white braids, a fur collar, a gown like a snowbank with blue ice at the hem, a staff with a single great flake
SNOW,ICE1,ICE2,FUR,FAIR=(196,216,236),(118,190,232),(58,124,190),(238,244,250),(226,176,160)
def flake(cx,cy,r):
    A=[]
    for i in range(3):
        a=math.pi*i/3+math.pi/2;c,s_=math.cos(a),math.sin(a);A.append((f"flake_{i+1}","weapon",plate(turn([(-.22,-r),(.22,-r),(.22,r),(-.22,r)],math.pi*i/3,0,0) and [(cx+x,cy+y) for x,y in turn([(-.22,-r),(.22,-r),(.22,r),(-.22,r)],math.pi*i/3)],-1.35-.08*i,-.95+.08*i),SNOW if i else ICE1))
    for i in range(6):
        t_=turn([(-.75,r*.62),(0,r*.36),(.75,r*.62),(.55,r*.78),(0,r*.56),(-.55,r*.78)],math.pi*i/3);A.append((f"barb_{i+1}","weapon",plate([(cx+x,cy+y) for x,y in t_],-1.3,-1.0),ICE1))
    return A
whole("khione",B.person("khione",hip=2.6,wst=5,sh=7.6,neck=8.0,ax=2.5,lx=.9,wy=4.8,wz=-1.1),
 [(f"arm_{k}",f"arm_{k}",sleeve(s*2.45),[(5.0,FAIR),(5.6,FUR),(6.7,ICE2),(99,SNOW)]) for s,k in((1,"right"),(-1,"left"))]+[(f"leg_{k}",f"leg_{k}",shin(s*.9,.9,2.6),ICE2) for s,k in((1,"right"),(-1,"left"))]
 +[("gown","body",lathe([(.4,3.0,2.5,0),(1.6,2.8,2.3,0),(3.2,1.95,1.55,0),(5.1,1.5,1.15,0)],0,0,True),[(1.0,ICE2),(1.9,ICE1),(99,SNOW)]),("belt","body",lathe([(4.8,1.7,1.3,0),(5.4,1.7,1.3,0)]),ICE2),("torso","body",lathe([(5.2,1.45,1.05,0),(7.0,1.8,1.3,0),(8.1,1.5,1.1,0)],0,0,True),ICE1),("fur","body",lathe([(7.0,2.5,1.9,0,.1),(7.8,2.7,2.1,0,.1),(8.6,1.8,1.6,0,.3)],0,0,True),FUR),
  ("head","head",head(8.0,2.9,1.35,1.35),FAIR),("hair","head",lathe([(8.5,1.7,1.05,0,.75),(10.4,1.75,1.8,0,.1),(11.6,1.3,1.35,0,.15)],0,0,True),(158,186,220))]
 +[(f"braid_{k}","head",rod([(s*1.55,10.0,-.3,.5),(s*2.0,7.6,-1.3,.55),(s*1.8,5.2,-1.7,.48),(s*1.8,4.0,-1.7,.2)]),(158,186,220)) for s,k in((1,"right"),(-1,"left"))]
 +[(f"ice_{i+1}","head",plate([(x-.42,11.0),(x+.42,11.0),(x+dx,h)],z,z+.45),ICE1 if i%2 else ICE2) for i,(x,z,dx,h) in enumerate(((0,-1.7,0,14.6),(1.0,-1.3,.25,13.7),(-1.0,-1.3,-.25,13.7),(1.7,-.4,.5,12.9),(-1.7,-.4,-.5,12.9)))]
 +[("staff","weapon",rod([(2.75,.8,-1.1,.24),(2.75,11.6,-1.1,.24)]),ICE2)]+flake(2.75,13.0,2.4),"oracle","freya")
# SKADI: a white parka with a deep fur hood, two long skis, her bow, wolf-grey braid
PARK,PARK2,WOLFG,STRAPB,SKIW=(62,104,170),(40,68,122),(232,236,240),(112,74,50),(226,170,92)
SKB=[(-3.4,-1.3,.12),(-2.7,-2.5,.24),(.4,-3.3,.34),(4.6,-2.5,.42),(8.8,-3.3,.34),(11.9,-2.5,.24),(12.6,-1.3,.12)]
whole("skadi",B.person("skadi",hip=3.3,wst=5,sh=7.8,neck=8.2,ax=2.6,lx=1.1,wy=4.7,wz=-1.1,wside=-1),
 [(f"arm_{k}",f"arm_{k}",sleeve(s*2.6),[(5.0,STRAPB),(5.6,WOLFG),(99,PARK)]) for s,k in((1,"right"),(-1,"left"))]+[(f"leg_{k}",f"leg_{k}",shin(s*1.1,1.0,3.5),[(1.8,STRAPB),(99,PARK2)]) for s,k in((1,"right"),(-1,"left"))]
 +[(f"ski_{k}",f"leg_{k}",edge([(-6.2,1.5),(-5.6,1.7),(-4.4,.5),(5.0,.35),(5.0,-.05),(-4.6,-.05),(-5.7,.6)],s*1.1-.65,s*1.1+.65),SKIW) for s,k in((1,"right"),(-1,"left"))]
 +[("skirt","body",lathe([(2.6,2.4,1.9,0),(3.4,2.5,2.0,0),(5.1,1.7,1.3,0)],0,0,True),[(3.3,WOLFG),(99,PARK)]),("belt","body",lathe([(4.7,1.85,1.45,0),(5.3,1.85,1.45,0)]),STRAPB),("buckle","body",plate([(-.5,4.6),(.5,4.6),(.5,5.4),(-.5,5.4)],-1.75,-1.4),ICEB),
  ("torso","body",lathe([(5.2,1.6,1.25,0),(7.2,2.05,1.5,0),(8.3,1.6,1.2,0)],0,0,True),PARK),("ruff","body",lathe([(7.3,2.5,2.0,0,.2),(8.2,2.7,2.2,0,.2),(8.9,2.0,1.8,0,.4)],0,0,True),WOLFG),
  ("head","head",head(8.2,2.8,1.35,1.35),(236,190,166)),("hood","head",lathe([(8.4,1.7,1.0,0,.95),(10.6,1.95,1.75,0,.35),(12.0,1.6,1.55,0,.35),(12.8,.7,.8,0,.6)],0,0,True),PARK),("trim","head",units_more.ringed(0,10.0,1.65,2.35,.35),WOLFG),("fringe","head",plate([(-1.3,11.4),(1.3,11.4),(1.4,10.7),(.3,10.9),(-.4,10.5),(-1.4,10.8)],-1.65,-1.3),(210,216,226)),
  ("braid","head",rod([(1.0,9.0,-1.5,.42),(1.4,7.4,-2.3,.48),(1.3,5.6,-2.4,.4),(1.3,4.6,-2.3,.15)]),(210,216,226)),
  ("quiver","body",rod([(1.6,4.6,2.0,.75),(-1.2,9.6,2.3,.85)]),STRAPB)]+[(f"fletch_{i+1}","body",rod([(-1.0-.35*i,9.4,2.1+.25*i,.12),(-1.7-.45*i,11.4,2.2+.3*i,.24)]),ICEB) for i in range(3)]
 +[("bow","weapon",rod([(-2.8,y,z,r) for y,z,r in SKB]),(240,240,236)),("bow_grip","weapon",rod([(-2.8,3.8,-2.6,.52),(-2.8,5.4,-2.6,.52)]),STRAPB),("bowstring","weapon",rod([(-2.8,-3.3,-1.3,.08),(-2.8,12.5,-1.3,.08)]),ICEB)],"archer","freya")
# ITZTLACOLIUHQUI: bound eyes, a tall cap bent over like a blade, the sun's arrow through it, a hooked blade of black glass and a broom of straw
MASK,NIGHT,FROSTC,STRAWC,CLOTH,SUNR=(214,224,226),(34,38,52),(126,216,220),(232,196,110),(248,244,232),(255,150,50)
whole("itztlacoliuhqui",B.person("itztlacoliuhqui",hip=3.4,wst=5,sh=7.9,neck=8.3,ax=2.75,lx=1.05,wy=4.7,wz=-1.1),
 [(f"arm_{k}",f"arm_{k}",limb(s*2.75),[(5.4,NIGHT),(6.3,FROSTC),(7.0,MASK),(7.4,NIGHT),(99,MASK)]) for s,k in((1,"right"),(-1,"left"))]+[(f"leg_{k}",f"leg_{k}",shin(s*1.05,1.05,3.6),[(.8,STRAPB),(1.6,FROSTC),(2.3,MASK),(2.8,NIGHT),(99,MASK)]) for s,k in((1,"right"),(-1,"left"))]
 +[("kilt","body",lathe([(2.4,2.4,1.9,0),(3.6,2.2,1.7,0),(5.0,1.7,1.35,0)],0,0,True),[(2.9,FROSTC),(99,CLOTH)]),("apron","body",plate([(-.9,5.0),(.9,5.0),(1.1,1.4),(0,.8),(-1.1,1.4)],-2.35,-1.9),[(2.0,FROSTC),(99,NIGHT)]),("belt","body",lathe([(4.7,1.9,1.5,0),(5.4,1.9,1.5,0)]),NIGHT),
  ("torso","body",lathe([(5.2,1.65,1.25,0),(7.2,2.2,1.5,0),(8.3,1.7,1.2,0)],0,0,True),[(5.9,MASK),(6.5,NIGHT),(99,MASK)]),("collar","body",lathe([(7.2,2.7,2.0,0,.1),(8.0,2.6,1.9,0,.1),(8.5,1.3,1.2,0,.1)],0,0,True),[(7.5,NIGHT),(99,FROSTC)]),
  ("mantle","body",plate([(-2.2,8.2),(2.2,8.2),(3.2,4.4),(2.9,1.0),(1.0,1.8),(-1.0,.8),(-2.9,1.5),(-3.2,4.4)],1.8,2.2),[(1.9,FROSTC),(99,NIGHT)]),
  ("head","head",head(8.3,2.9,1.5,1.5),[(9.3,MASK),(99,NIGHT)]),("blindfold","head",lathe([(9.5,1.75,1.75,0),(10.6,1.75,1.75,0)]),CLOTH),("knot_1","head",plate([(.1,10.4),(.9,10.4),(1.9,7.4),(1.0,7.0)],1.7,2.0),CLOTH),("knot_2","head",plate([(-.1,10.4),(-.9,10.4),(-1.5,8.0),(-.7,7.6)],1.7,2.0),CLOTH),
  ("cap","head",edge([(-1.9,10.7),(1.9,10.7),(2.4,13.0),(3.6,15.0),(5.6,16.2),(7.4,15.4),(8.4,13.4),(7.0,14.2),(5.6,13.8),(5.0,12.0)][:1]+[(-1.6,13.2),(-.4,15.6),(1.8,17.2),(4.6,17.4),(6.8,15.8),(7.6,13.2),(5.8,14.8),(3.8,15.0),(2.4,13.6),(2.0,10.7)],-.95,.95),[(11.6,FROSTC),(13.0,CLOTH),(13.7,NIGHT),(15.2,CLOTH),(15.9,NIGHT),(99,CLOTH)]),
  ("shaft","head",rod([(-4.6,13.6,-.2,.24),(4.4,12.0,-.2,.24)]),SUNR),("point","head",rod([(4.2,12.05,-.2,.62),(5.8,11.75,-.2,.06)]),(255,232,140)),("vane","head",plate([(-4.0,13.1),(-5.8,13.4),(-5.4,13.75),(-5.9,14.4),(-4.1,14.1)],-.45,.05),(214,60,52)),
  ("haft","weapon",rod([(2.75,1.2,-1.1,.28),(2.75,9.6,-1.1,.28)]),STRAPB),("hook","weapon",edge([(-.5,8.6),(-.4,12.2),(-1.6,14.4),(-3.8,15.2),(-6.0,14.2),(-7.2,11.8),(-5.4,13.0),(-3.8,13.0),(-2.4,11.8),(-1.8,9.8),(-1.8,8.6)],2.5,3.0),NIGHT),("keen","weapon",edge([(-7.4,11.4),(-5.4,12.7),(-3.8,12.7),(-2.5,11.6),(-2.0,9.8),(-2.3,9.8),(-2.9,11.2),(-3.9,12.1),(-5.3,12.1)],2.6,2.9),FROSTC),("bind","weapon",rod([(2.75,8.4,-1.1,.5),(2.75,9.4,-1.1,.5)]),CLOTH),
  ("stick","arm_left",rod([(-2.75,4.0,-1.1,.24),(-2.75,10.2,-1.1,.24)]),STRAPB),("tie","arm_left",rod([(-2.75,3.7,-1.1,.55),(-2.75,4.3,-1.1,.55)]),FROSTC),("straw","arm_left",lathe([(.3,1.35,.9,0),(2.2,1.1,.75,0),(4.0,.45,.45,0)],-2.75,-1.1,True),STRAWC)],"oracle","set")
# BABA YAGA: a great wooden mortar she rides in, a hump, a red kerchief, a very long nose, a pestle, and a skull lantern
WOODM,WOODD,KERCH,SHAWL,MOSS,OLDSK,BONEW,WITCHG=(166,112,66),(104,66,42),(206,44,48),(74,104,66),(134,158,78),(196,190,142),(240,234,212),(180,255,90)
whole("baba_yaga",B.person("baba_yaga",hip=2.6,wst=5,sh=7.6,neck=8.0,ax=2.5,lx=.8,wy=4.8,wz=-1.1),
 [(f"arm_{k}",f"arm_{k}",sleeve(s*2.6),[(5.0,OLDSK),(5.6,BONEW),(99,SHAWL)]) for s,k in((1,"right"),(-1,"left"))]+[(f"leg_{k}",f"leg_{k}",lathe([(1.0,.6,.7,0),(2.6,.6,.7,0)],s*.8,0,True),WOODD) for s,k in((1,"right"),(-1,"left"))]
 +[("mortar","baba_yaga",lathe([(.3,2.0,2.0,0),(1.0,2.2,2.2,0),(1.0,1.6,1.6,0),(1.6,1.6,1.6,0),(4.6,3.1,3.1,0),(5.2,3.3,3.3,0),(5.2,2.6,2.6,0),(4.6,2.4,2.4,0)],0,0,True),[(1.0,WOODD),(4.5,WOODM),(99,WOODD)]),("hoop","baba_yaga",lathe([(2.6,2.35,2.35,0),(3.1,2.6,2.6,0)],0,0,True),GOLD),
  ("dress","body",lathe([(4.6,2.3,2.0,0),(5.4,1.9,1.6,0),(7.4,2.1,1.7,0,.2),(8.2,1.5,1.3,0,.1)],0,0,True),(120,60,70)),("shawl","body",lathe([(6.4,2.7,2.2,0,.4),(7.4,2.6,2.3,0,.5),(8.6,1.5,1.5,0,.6)],0,0,True),[(6.9,MOSS),(99,SHAWL)]),("hump","body",lathe([(6.2,1.6,1.1,0),(7.6,1.8,1.5,0),(9.2,1.0,.9,0)],0,1.9,True),SHAWL),
  ("head","head",head(8.0,2.8,1.4,1.4,-.3),OLDSK),("nose","head",edge([(-1.6,10.1),(-3.0,9.6),(-4.0,8.4),(-3.9,7.7),(-3.0,8.4),(-1.6,8.9)],-.34,.34),(214,150,112)),("chin","head",edge([(-1.4,8.5),(-2.5,8.0),(-2.7,8.6),(-1.4,8.9)],-.45,.45),OLDSK),
  ("kerchief","head",lathe([(8.2,1.65,1.0,0,.6),(10.2,1.85,1.65,0,.1),(11.4,1.5,1.5,0,.1),(12.0,.7,.8,0,.2)],0,0,True),KERCH),("band","head",plate([(-1.75,10.9),(1.75,10.9),(1.5,11.5),(-1.5,11.5)],-1.95,-1.4),BONEW),("tail","head",plate([(-1.5,10.6),(1.5,10.6),(.9,7.8),(0,6.8),(-.9,7.8)],1.7,2.1),KERCH)]
 +[(f"tuft_{k}","head",rod([(s*1.4,10.3,-1.2,.4),(s*2.2,8.9,-1.5,.36),(s*2.6,7.4,-1.3,.08)]),(222,222,214)) for s,k in((1,"right"),(-1,"left"))]
 +[("pestle","weapon",rod([(2.7,2.6,-1.1,.34),(2.7,10.4,-1.1,.34)]),WOODM),("pound","weapon",lathe([(10.0,.5,.5,0),(10.6,.95,.95,0),(13.0,1.15,1.15,0),(13.8,.7,.7,0)],2.7,-1.1,True),[(10.7,GOLD),(99,WOODD)]),("butt","weapon",lathe([(1.8,.6,.6,0),(2.8,.6,.6,0)],2.7,-1.1,True),WOODD),
  ("lantern_rod","arm_left",rod([(-2.7,4.7,-.4,.18),(-2.7,5.4,-3.0,.18)]),WOODD),("skull","arm_left",lathe([(3.0,.6,.6,0),(3.7,.65,.75,0),(3.7,1.0,1.0,0),(5.0,1.05,1.1,0),(5.5,.6,.7,0)],-2.7,-3.2,True),BONEW),("glow_1","arm_left",plate([(-3.4,4.1),(-2.85,4.1),(-2.85,4.7),(-3.4,4.7)],-4.45,-4.1),WITCHG),("glow_2","arm_left",plate([(-2.55,4.1),(-2.0,4.1),(-2.0,4.7),(-2.55,4.7)],-4.45,-4.1),WITCHG)],"oracle","chang_e")
# SEQUANA: a crowned lady standing in a small boat with a duck's head for a prow, a jug on her arm that never empties
RIV,RIV2,FOAMC,BRONZE,DUCKG=(44,150,160),(28,100,122),(214,246,244),(206,142,70),(34,128,86)
whole("sequana",B.person("sequana",hip=2.8,wst=5,sh=7.6,neck=8.0,ax=2.5,lx=.9,wy=4.8,wz=-1.1),
 [(f"arm_{k}",f"arm_{k}",slim(s*2.5),[(5.3,FAIR),(6.0,BRONZE),(99,FAIR)]) for s,k in((1,"right"),(-1,"left"))]+[(f"leg_{k}",f"leg_{k}",lathe([(1.0,.6,.7,0),(2.8,.6,.7,0)],s*.8,0,True),RIV2) for s,k in((1,"right"),(-1,"left"))]
 +[("hull","sequana",deck([(-1.6,-3.6),(0,-4.8),(1.6,-3.6),(2.7,-1.0),(2.7,1.8),(1.5,4.0),(-1.5,4.0),(-2.7,1.8),(-2.7,-1.0)],[(.3,.72),(1.3,.95),(2.3,1.04)]),[(.9,(92,58,40)),(99,(166,108,62))]),("gunwale","sequana",deck([(-1.6,-3.6),(0,-4.8),(1.6,-3.6),(2.7,-1.0),(2.7,1.8),(1.5,4.0),(-1.5,4.0),(-2.7,1.8),(-2.7,-1.0)],[(2.2,1.1),(2.65,1.1)]),BRONZE),
  ("duck_neck","sequana",rod([(0,1.6,-4.3,.75),(0,3.4,-5.4,.66),(0,5.0,-5.2,.62)]),DUCKG),("duck_ring","sequana",rod([(0,3.2,-5.3,.8),(0,3.7,-5.45,.8)]),FOAMC),("duck_head","sequana",lathe([(4.6,.8,.95,0),(5.2,1.0,1.2,0),(6.0,.95,1.1,0),(6.5,.5,.6,0)],0,-5.4,True),DUCKG),("bill","sequana",edge([(-6.3,5.5),(-8.0,5.0),(-8.0,4.7),(-6.3,4.7)],-.5,.5),(255,190,60)),("ball","sequana",puff(0,4.9,-8.1,.5,.45),(250,240,200)),("stern","sequana",edge([(3.2,2.0),(4.3,2.4),(5.4,4.6),(4.4,4.2),(3.2,2.8)],-.7,.7),DUCKG),
  ("gown","body",lathe([(1.4,2.3,2.0,0),(3.0,1.9,1.55,0),(5.1,1.5,1.15,0)],0,0,True),[(2.8,FOAMC),(3.4,RIV2),(99,RIV)]),("belt","body",lathe([(4.8,1.7,1.3,0),(5.3,1.7,1.3,0)]),BRONZE),("torso","body",lathe([(5.2,1.45,1.05,0),(7.0,1.8,1.3,0),(8.1,1.5,1.1,0)],0,0,True),RIV),("drape","body",plate([(-1.9,8.0),(-1.0,8.2),(1.9,5.4),(1.5,4.6)],-1.75,-1.2),FOAMC),
  ("veil","head",plate([(-1.5,11.0),(1.5,11.0),(2.4,7.0),(2.5,3.6),(1.0,4.3),(-.6,3.4),(-2.5,4.0),(-2.4,7.0)],1.5,1.9),FOAMC),("head","head",head(8.0,2.8,1.35,1.35),FAIR),("hair","head",lathe([(8.5,1.65,1.0,0,.7),(10.4,1.75,1.75,0,.1),(11.4,1.3,1.35,0,.15)],0,0,True),(150,82,50)),("diadem","head",plate([(-1.9,10.5),(1.9,10.5),(1.7,11.3),(.9,11.5),(0,12.9),(-.9,11.5),(-1.7,11.3)],-1.95,-1.55),(255,212,104)),
  ("pole","weapon",rod([(2.6,.6,-1.1,.22),(2.6,10.4,-1.1,.22)]),(166,108,62)),("blade_low","weapon",plate([(1.8,9.6),(3.4,9.6),(3.5,12.6),(2.6,13.6),(1.7,12.6)],-1.3,-.9),[(10.2,BRONZE),(99,RIV)]),
  ("jug","arm_left",lathe([(3.0,.5,.5,0),(3.6,1.05,1.05,0),(4.9,1.15,1.15,0),(5.5,.5,.5,0),(6.1,.75,.75,0)],-2.6,-1.7,True),BRONZE),("pouring","arm_left",rod([(-2.6,5.9,-2.2,.4),(-2.6,4.6,-3.1,.4),(-2.6,2.6,-3.3,.32),(-2.6,1.6,-3.3,.1)]),(150,236,244))],"oracle","chang_e")
def lift(m,dy,dz=0):   # the same shape, higher up or further back
    m.vv=[(x,y+dy,z+dz) for x,y,z in m.vv];m.v={c:i for i,c in enumerate(m.vv)};return m
# ASAG: a heap of boulders that got up, sick yellow light in the cracks, a jaw like a lion's, a hill growing on one shoulder
ROCK,ROCK2,ROCK3,FEVER,TUSK,LICHEN=(122,112,104),(88,80,78),(150,140,126),(206,255,70),(240,228,190),(112,128,62)
def boulder(cx,cy,cz,w,h,d):return lathe([(cy-h,w*.62,d*.62,.35),(cy-h*.45,w,d,.45),(cy+h*.4,w*.94,d*.94,.45),(cy+h,w*.5,d*.5,.35)],cx,cz)
whole("asag",B.person("asag",hip=3.2,wst=4.6,sh=8.4,neck=8.4,ax=4.1,lx=1.6,wy=3.0,wz=-1.0),
 [q for s,k in((1,"right"),(-1,"left")) for q in((f"upper_{k}",f"arm_{k}",boulder(s*4.1,7.4,0,1.35,1.4,1.35),ROCK),(f"vein_{k}",f"arm_{k}",lathe([(5.6,.8,.8,.3),(6.4,.8,.8,.3)],s*4.2,-.1),FEVER),(f"fist_{k}",f"arm_{k}",boulder(s*4.3,3.9,-.4,1.75,2.0,1.8),[(3.2,ROCK2),(99,ROCK3)]),(f"leg_{k}",f"leg_{k}",boulder(s*1.7,1.6,0,1.35,1.6,1.5),ROCK2))]
 +[("belly","body",boulder(0,4.5,0,2.6,1.6,2.1),ROCK2),("crack_low","body",lathe([(5.4,2.3,1.85,.4),(6.0,2.3,1.85,.4)]),FEVER),("chest","body",boulder(0,7.6,.1,3.6,2.0,2.5),[(6.8,ROCK),(99,ROCK3)]),("crack","body",plate([(-.3,9.0),(.5,8.4),(0,7.7),(1.1,7.0),(.6,6.2),(-.4,7.1),(.1,7.6),(-.8,8.4)],-2.75,-2.3),FEVER),
  ("hill","body",boulder(-2.7,9.9,.8,1.7,1.3,1.6),[(9.8,ROCK),(99,LICHEN)]),("peak","body",lathe([(10.8,1.1,1.1,.3),(13.2,.12,.12,.05)],-2.9,.9),ROCK3),("crag_1","body",lathe([(9.0,1.0,1.0,.3),(11.2,.1,.1,.05)],2.7,1.2),ROCK),("crag_2","body",lathe([(8.2,1.1,1.0,.3),(11.0,.1,.1,.05)],.6,2.3),ROCK2),
  ("head","head",lathe([(8.6,1.3,1.3,.4),(9.4,1.65,1.6,.45),(10.6,1.5,1.4,.45),(11.2,.9,.9,.3)],.3,-1.6),ROCK3),("brow","head",plate([(-1.4,10.2),(2.0,10.2),(1.7,11.0),(-1.1,11.0)],-3.6,-2.9),ROCK2),("jaw","head",lathe([(7.8,1.2,1.1,.3),(8.7,1.55,1.35,.35)],.3,-2.3),ROCK2),("maw","head",plate([(-.9,8.7),(1.5,8.7),(1.4,9.3),(-.8,9.3)],-3.5,-2.8),FEVER)]
 +[(f"eye_{k}","head",plate([(x-.32,9.65),(x+.32,9.65),(x+.32,10.15),(x-.32,10.15)],-3.4,-2.9),FEVER) for k,x in((1,-.45),(2,1.05))]+[(f"tusk_{k}","head",rod([(x,8.5,-3.5,.26),(x*1.1,9.8,-3.9,.05)]),TUSK) for k,x in((1,-.75),(2,1.35))],"golem" if "golem" in H.ALIAS.values() else "oracle","ra")
# GEB: the green earth, a goose standing on his head, barley growing along his back and shoulders, a long mattock
EARTHG,EARTHD,SOIL,BARLEY,GOOSEW,LINEN,BILL=(92,164,82),(58,118,60),(112,78,52),(246,206,96),(250,246,236),(248,240,220),(255,150,50)
def ear(x,z,y,h,dx,dz):return rod([(x,y,z,.13),(x+dx*.5,y+h*.6,z+dz*.5,.13),(x+dx*.6,y+h*.62,z+dz*.6,.36),(x+dx,y+h,z+dz,.08)])
whole("geb",B.person("geb",hip=3.3,wst=5,sh=7.9,neck=8.3,ax=3.0,lx=1.15,wy=4.7,wz=-1.1),
 [(f"arm_{k}",f"arm_{k}",limb(s*3.0),[(5.4,EARTHG),(6.3,BARLEY),(99,EARTHG)]) for s,k in((1,"right"),(-1,"left"))]+[(f"leg_{k}",f"leg_{k}",shin(s*1.15,1.15,3.5),[(.9,SOIL),(99,EARTHG)]) for s,k in((1,"right"),(-1,"left"))]
 +[("kilt","body",lathe([(1.9,2.6,2.0,0),(3.4,2.4,1.8,0),(5.0,1.8,1.4,0)],0,0,True),LINEN),("apron","body",plate([(-.8,5.0),(.8,5.0),(1.2,1.5),(-1.2,1.5)],-2.5,-1.9),[(2.2,BARLEY),(99,EARTHD)]),("belt","body",lathe([(4.7,2.0,1.6,0),(5.4,2.0,1.6,0)]),SOIL),
  ("torso","body",lathe([(5.2,1.8,1.4,0),(7.2,2.5,1.7,0),(8.4,1.9,1.3,0)],0,0,True),EARTHG),("collar","body",lathe([(7.4,2.85,2.0,0,.1),(8.0,2.6,1.9,0,.1),(8.6,1.3,1.2,0,.1)],0,0,True),[(7.7,SOIL),(99,BARLEY)]),
  ("head","head",head(8.3,2.8,1.45,1.45),EARTHG),("wig","head",lathe([(8.0,1.75,1.0,0,.8),(10.4,1.8,1.75,0,.15),(11.3,1.5,1.5,0,.15)],0,0,True),(34,54,46)),("beard","head",rod([(0,8.7,-1.5,.4),(0,7.2,-1.9,.46),(0,6.6,-2.3,.2)]),(34,54,46)),
  ("goose","head",lathe([(11.2,.9,1.7,0),(12.0,1.35,2.1,0),(12.9,1.1,1.7,0,.2),(13.4,.4,.8,0,.3)],0,.5,True),GOOSEW),("goose_neck","head",rod([(0,12.4,-1.1,.55),(0,14.0,-1.9,.42),(0,15.0,-1.8,.42)]),GOOSEW),("goose_head","head",lathe([(14.6,.5,.7,0),(15.3,.6,.8,0),(15.8,.35,.5,0)],0,-2.1,True),GOOSEW),("bill","head",edge([(-2.8,14.8),(-4.1,14.75),(-4.0,15.05),(-2.8,15.4)],-.3,.3),BILL),("goose_tail","head",edge([(2.0,12.2),(3.6,13.6),(2.2,13.2)],-.7,.7),(150,120,92))]
 +[(f"goose_wing_{k}","head",edge([(-.9,12.0),(1.6,11.7),(3.2,12.4),(1.4,13.1),(-.7,13.0)],*sorted((s*1.2,s*1.5))),(188,160,124)) for s,k in((1,"right"),(-1,"left"))]
 +[(f"barley_{i+1}","body",ear(x,z,7.6,h,dx,dz),BARLEY) for i,(x,z,h,dx,dz) in enumerate(((2.3,.6,3.0,1.0,.5),(-2.3,.6,3.0,-1.0,.5),(1.3,1.6,3.9,.6,1.2),(-1.3,1.6,3.9,-.6,1.2),(0,1.8,3.4,0,1.7)))]
 +[("haft","weapon",rod([(3.1,1.0,-1.1,.28),(3.1,12.0,-1.1,.28)]),SOIL),("blade","weapon",edge([(-.6,10.6),(-3.8,9.4),(-4.7,8.0),(-3.3,8.4),(-.8,9.2)],2.3,3.9),[(8.9,(224,210,180)),(99,(176,124,70))]),("lash","weapon",lathe([(9.4,.55,.55,0),(11.0,.55,.55,0)],3.1,-1.1,True),EARTHD)],"oracle","ra")
# DULLAHAN: a rider with nothing above the collar, his own grinning head held out like a lantern, a whip made of a spine, on a black horse
COACHB,COAT,GRAVEG,ROTTEN,MANE,BONES=(40,36,50),(74,40,66),(170,255,120),(206,214,140),(64,86,72),(240,232,206)
def hoofs(z):return [q for s in(1,-1) for q in((f"shank_{s+1}_{z>0}",rod([(s*1.05,4.6,z,.8),(s*1.1,2.6,z-.2,.5),(s*1.1,.9,z+.15,.42)]),COACHB),(f"hoof_{s+1}_{z>0}",lathe([(0,.62,.75,0,-.1),(1.0,.48,.55,0)],s*1.1,z+.1,True),GRAVEG))]
DG=B.person("dullahan",hip=6.2,wst=6.8,sh=10.0,neck=10.6,ax=2.6,lx=1.05,wy=6.9,wz=-1.1)
for k,z in(("leg_right",-2.9),("leg_left",2.9)):DG[k]=(DG[k][0],(0,4.8,z))
whole("dullahan",DG,
 [(f"arm_{k}",f"arm_{k}",lift(sleeve(s*2.6),2.1),[(7.1,COACHB),(7.7,BONES),(99,COAT)]) for s,k in((1,"right"),(-1,"left"))]+[(n,"leg_right",g,c) for n,g,c in hoofs(-2.9)]+[(n,"leg_left",g,c) for n,g,c in hoofs(2.9)]
 +[("barrel","dullahan",edge([(-3.7,5.2),(-3.4,4.0),(0,3.7),(3.0,4.1),(4.0,5.2),(3.8,6.5),(2.2,7.0),(-1.4,6.6),(-3.2,7.0)],-1.45,1.45),COACHB),("horse_neck","dullahan",edge([(-2.2,6.4),(-3.9,5.4),(-5.4,8.4),(-5.2,10.2),(-4.0,10.2),(-3.2,8.6)],-.72,.72),COACHB),("horse_head","dullahan",edge([(-4.0,10.4),(-5.4,10.5),(-7.6,8.6),(-7.8,7.7),(-6.9,7.5),(-5.0,8.7)],-.6,.6),(56,50,68)),
  ("mane","dullahan",edge([(-4.2,10.9),(-3.0,10.6),(-1.9,8.6),(-1.3,6.8),(-2.3,6.6),(-3.4,8.8),(-4.3,10.2)],-.25,.25),GRAVEG),("horse_eye","dullahan",edge([(-5.9,9.3),(-5.4,9.3),(-5.4,9.75),(-5.9,9.6)],-.68,.68),GRAVEG),("ear_r","dullahan",rod([(.4,10.2,-4.7,.24),(.5,11.2,-4.7,.05)]),COACHB),("ear_l","dullahan",rod([(-.4,10.2,-4.7,.24),(-.5,11.2,-4.7,.05)]),COACHB),
  ("horse_tail","dullahan",edge([(3.7,6.4),(5.4,5.9),(6.3,3.6),(5.9,1.4),(5.0,2.6),(4.6,4.6),(3.6,5.4)],-.3,.3),GRAVEG),("cloth","dullahan",lathe([(4.4,1.75,1.7,0),(6.6,1.75,1.7,0),(7.0,1.2,1.4,0)],0,.5,True),[(5.0,BONES),(99,COAT)]),
  ("thigh_right","dullahan",rod([(.9,7.0,.2,.75),(1.9,5.4,-1.0,.6),(1.9,3.2,-.4,.45)]),COAT),("thigh_left","dullahan",rod([(-.9,7.0,.2,.75),(-1.9,5.4,-1.0,.6),(-1.9,3.2,-.4,.45)]),COAT),
  ("coat","body",lathe([(6.4,1.9,1.6,0),(7.4,1.55,1.25,0),(9.4,2.05,1.45,0),(10.4,1.7,1.2,0)],0,0,True),COAT),("buttons","body",plate([(-.3,7.0),(.3,7.0),(.45,10.0),(-.45,10.0)],-1.75,-1.2),BONES),("cape","body",plate([(-1.9,10.4),(1.9,10.4),(3.4,7.6),(3.2,4.6),(1.2,5.6),(-.4,4.4),(-2.2,5.6),(-3.4,4.9),(-3.3,7.6)],1.6,2.0),COACHB),
  ("neck_ring","head",lathe([(10.3,1.5,1.35,0),(11.3,2.0,1.8,0),(12.0,1.8,1.6,0),(11.6,1.1,1.0,0)],0,.1,True),COACHB),("stump","head",lathe([(10.6,.75,.75,0),(11.5,.65,.65,0)],0,0,True),(188,40,48)),("mist","head",rod([(0,11.4,0,.42),(.35,12.6,.2,.3),(-.2,13.8,.5,.06)]),GRAVEG),
  ("own_head","arm_left",lathe([(4.4,.9,.9,0),(5.0,1.25,1.25,0),(6.6,1.3,1.3,0),(7.2,.9,.9,0)],-2.7,-2.4,True),ROTTEN),("grin","arm_left",plate([(-3.7,5.5),(-3.2,5.0),(-2.2,5.0),(-1.7,5.5),(-2.2,5.35),(-3.2,5.35)],-3.9,-3.4),(120,20,30)),("own_eye_1","arm_left",plate([(-3.45,5.9),(-2.9,5.9),(-2.9,6.4),(-3.45,6.4)],-3.9,-3.4),(255,250,140)),("own_eye_2","arm_left",plate([(-2.5,5.9),(-1.95,5.9),(-1.95,6.4),(-2.5,6.4)],-3.9,-3.4),(255,250,140)),("own_hair","arm_left",lathe([(6.5,1.4,1.4,0,.2),(7.3,1.1,1.1,0,.1),(8.0,.3,.3,0)],-2.7,-2.4,True),MANE),
  ("grip","weapon",rod([(2.6,5.8,-1.1,.3),(2.6,7.8,-1.1,.3)]),COAT)]+[(f"spine_{i+1}","weapon",lathe([(8.0+i*.95,.5-.03*i,.5-.03*i,0),(8.7+i*.95,.36-.02*i,.36-.02*i,0)],2.6+.12*i*i*.35,-1.1-.1*i,True),BONES) for i in range(7)]
 +[(f"rib_{i+1}","weapon",plate([(1.7+.12*i*i*.35,8.2+i*.95),(3.5+.12*i*i*.35,8.2+i*.95),(3.3+.12*i*i*.35,8.5+i*.95),(1.9+.12*i*i*.35,8.5+i*.95)],-1.4-.1*i,-.9-.1*i),GRAVEG) for i in range(0,7,2)],"oracle","set")
# ISHTAR: a tall horned crown, wings folded down to her ankles in bars of red, gold and lapis, an eight-pointed star on a long staff
LAPIS,LAPIS2,CARN,ISGOLD,ISSKIN=(44,72,168),(28,46,118),(214,84,52),(255,206,92),(172,112,78)
def star(cx,cy,r,n=8,q=.42):return[(cx+math.sin(math.pi*i/n)*(r if i%2==0 else r*q),cy+math.cos(math.pi*i/n)*(r if i%2==0 else r*q)) for i in range(2*n)]
FOLDW=[(.7,7.9),(2.3,8.9),(3.6,8.0),(4.2,5.6),(4.1,2.8),(3.4,.3),(2.4,1.6),(1.4,4.0)]
whole("ishtar",B.person("ishtar",hip=3.2,wst=5,sh=7.7,neck=8.1,ax=2.4,lx=.95,wy=4.8,wz=-1.1,extra={"wing_right":("body",(.9,7.4,1.4)),"wing_left":("body",(-.9,7.4,1.4))}),
 [(f"arm_{k}",f"arm_{k}",slim(s*2.4),[(5.3,ISSKIN),(6.0,ISGOLD),(7.1,ISSKIN),(7.4,LAPIS),(99,ISSKIN)]) for s,k in((1,"right"),(-1,"left"))]+[(f"leg_{k}",f"leg_{k}",shin(s*.95,.95,3.4),[(.9,ISGOLD),(99,ISSKIN)]) for s,k in((1,"right"),(-1,"left"))]
 +[("skirt","body",lathe([(2.6,2.3,1.75,0),(3.9,2.0,1.55,0),(5.1,1.45,1.15,0)],0,0,True),[(3.1,ISGOLD),(3.5,CARN),(99,LAPIS)]),("train","body",plate([(-1.4,4.9),(1.4,4.9),(1.9,.5),(-1.9,.5)],1.0,1.5),[(1.0,ISGOLD),(1.6,CARN),(99,LAPIS2)]),("belt","body",lathe([(4.8,1.65,1.3,0),(5.4,1.65,1.3,0)]),ISGOLD),("belt_star","body",plate(star(0,5.1,1.0),-1.75,-1.3),CARN),
  ("torso","body",lathe([(5.3,1.4,1.05,0),(7.0,1.75,1.3,0),(8.1,1.5,1.1,0)],0,0,True),LAPIS),("necklace","body",lathe([(7.0,2.0,1.5,0,.05),(7.6,2.0,1.5,0,.05),(8.3,1.1,1.0,0,.05)],0,0,True),[(7.4,CARN),(99,ISGOLD)]),
  ("head","head",head(8.0,2.8,1.32,1.35),ISSKIN),("hair","head",lathe([(7.2,1.75,.9,0,.95),(9.4,1.8,1.2,0,.6),(10.6,1.7,1.7,0,.1),(11.2,1.3,1.35,0,.1)],0,0,True),(30,24,44)),("crown","head",lathe([(10.5,1.6,1.6,0),(11.1,1.6,1.6,0),(12.4,1.0,1.0,0),(13.6,.25,.25,0)],0,0,True),[(11.1,LAPIS),(99,ISGOLD)])]
 +[(f"horn_{j}_{k}","head",rod([(s*.7,y,-1.1,.32),(s*(2.5-.5*j),y+.2,-.8,.32),(s*(2.9-.5*j),y+1.7,-.8,.07)]),(255,240,200)) for s,k in((1,"right"),(-1,"left")) for j,y in((1,11.2),(2,12.4))]
 +[(f"wing_{k}_{p}",f"wing_{k}",plate([(s*(.9+(x-.9)*q),8.0+(y-8.0)*q) for x,y in FOLDW],z,z+.28),c) for s,k in((1,"right"),(-1,"left")) for p,q,z,c in(("back",1.0,1.95,CARN),("mid",.74,1.67,ISGOLD),("near",.46,1.4,LAPIS))]
 +[("staff","weapon",rod([(2.55,.8,-1.1,.2),(2.55,12.0,-1.1,.2)]),ISGOLD),("star","weapon",plate(star(2.55,13.2,2.4),-1.45,-.75),[(99,(255,232,150))]),("eye_star","weapon",plate(star(2.55,13.2,1.1),-1.7,-.5),CARN)],"oracle","freya")
# TIAMAT: the salt sea with a neck. A horned serpent's head on a long throat, fins, clawed arms, coils that never quite leave the water
SEA,SEA2,SEALT,FOAMT,HORNT,MAWT=(38,86,176),(24,54,120),(92,186,226),(226,248,255),(255,208,110),(255,104,92)
whole("tiamat",B.person("tiamat",hip=2.4,wst=4.6,sh=7.6,neck=8.0,ax=2.9,lx=.8,wy=4.6,wz=-1.1),
 [q for s,k in((1,"right"),(-1,"left")) for q in((f"arm_{k}",f"arm_{k}",limb(s*2.9),[(5.4,SEALT),(6.3,HORNT),(99,SEA)]),(f"fin_{k}",f"arm_{k}",edge([(.6,8.0),(2.6,8.8),(2.2,7.0),(2.9,5.6),(.8,5.6)],*sorted((s*3.1,s*3.4))),SEALT),(f"leg_{k}",f"leg_{k}",lathe([(.8,.6,.7,0),(2.4,.6,.7,0)],s*.8,0,True),SEA2))]
 +[(f"claw_{k}_{i}",f"arm_{k}",rod([(s*(2.9+(i-1)*.45),4.6,-.6,.2),(s*(2.9+(i-1)*.6),3.6,-1.2,.04)]),HORNT) for s,k in((1,"right"),(-1,"left")) for i in range(3)]
 +[("sea","tiamat",octo([(.0,3.7),(.5,3.4),(.9,2.6)]),[(.3,FOAMT),(99,SEALT)]),("coil_low","tiamat",octo([(.5,2.7),(1.3,3.1),(2.2,2.7)],0,.3),SEA2),("coil_mid","tiamat",octo([(2.0,2.2),(2.8,2.5),(3.6,2.0)],.2,.2),SEA),
  ("tail","tiamat",rod([(2.6,1.2,2.4,1.0),(4.4,2.2,3.4,.8),(4.9,4.6,3.8,.55),(4.3,6.6,3.6,.3)]),SEA),("fluke","tiamat",plate([(4.3,6.2),(6.2,8.8),(4.6,8.0),(4.1,9.6),(3.7,8.0),(2.2,8.6)],3.3,3.7),SEALT),
  ("belly","body",lathe([(3.2,1.9,1.6,0),(5.0,1.7,1.45,0),(7.2,2.2,1.7,0),(8.2,1.5,1.3,0)],0,0,True),SEA),("scutes","body",plate([(-.9,3.4),(.9,3.4),(1.2,7.6),(-1.2,7.6)],-2.0,-1.2),[(4.2,FOAMT),(4.6,SEALT),(5.6,FOAMT),(6.0,SEALT),(99,FOAMT)]),
  ("spine","body",edge([(1.2,8.4),(3.2,9.0),(2.4,7.4),(3.5,6.4),(2.3,5.4),(2.9,4.0),(1.2,3.6)],-.22,.22),SEALT),
  ("throat","head",rod([(0,7.4,.1,1.35),(0,9.4,.5,1.1),(0,11.2,.2,.95),(0,12.2,-.6,.95)]),SEA),("throat_front","head",rod([(0,8.0,-.9,.6),(0,9.6,-.35,.55),(0,11.0,-.6,.5)]),FOAMT),
  ("skull","head",edge([(1.2,12.0),(1.4,13.6),(-.2,14.4),(-2.2,13.9),(-4.6,12.9),(-4.8,12.3),(-2.0,12.1),(-.4,11.4)],-1.15,1.15),SEA),("under_jaw","head",edge([(-.2,11.3),(-1.8,11.2),(-4.2,11.2),(-4.4,11.6),(-2.0,11.9)],-.85,.85),SEALT),("tongue","head",edge([(-1.6,11.85),(-4.6,11.75),(-4.6,11.95),(-1.6,12.15)],-.4,.4),MAWT)]
 +[q for s,k in((1,"right"),(-1,"left")) for q in((f"horn_{k}","head",rod([(s*.8,13.8,.2,.46),(s*1.7,15.2,1.0,.34),(s*1.6,16.8,.7,.06)]),HORNT),(f"eye_{k}","head",edge([(-1.3,13.0),(-2.2,12.85),(-2.1,13.4),(-1.2,13.55)],*sorted((s*1.0,s*1.3))),MAWT),(f"gill_{k}","head",plate([(s*.9,13.6),(s*3.4,14.2),(s*2.6,12.9),(s*3.2,11.4),(s*1.9,11.8),(s*1.0,10.8)],.3,.6),SEALT))]
 +[("bead","weapon",puff(3.0,4.2,-1.9,.8,.8),FOAMT)],"oracle","chang_e")
# MORANA: a straw woman in white linen and red ribbons, a wreath that is thorns on one side and flowers on the other, a sickle
STRAW2,LINENW,RIBB,LEAFM,BLOOM1,BLOOM2,THORN=(230,186,92),(250,246,236),(222,48,66),(96,180,78),(255,140,170),(255,224,110),(94,104,130)
whole("morana",B.person("morana",hip=2.6,wst=5,sh=7.6,neck=8.0,ax=2.5,lx=.8,wy=4.8,wz=-1.1),
 [q for s,k in((1,"right"),(-1,"left")) for q in((f"arm_{k}",f"arm_{k}",lathe([(5.0,.5,.55,0),(8.0,.7,.8,0)],s*2.5,0,True),STRAW2),(f"cuff_{k}",f"arm_{k}",lathe([(4.0,.95,.95,0),(4.9,.5,.5,0),(5.0,.62,.62,0),(5.5,.62,.62,0)],s*2.5,0,True),[(4.95,STRAW2),(99,RIBB)]),(f"sleeve_{k}",f"arm_{k}",lathe([(6.2,1.2,1.25,0),(8.1,.95,1.05,0)],s*2.5,0,True),[(6.6,RIBB),(99,LINENW)]),(f"leg_{k}",f"leg_{k}",lathe([(0,.8,.9,0),(1.2,.45,.5,0),(2.6,.6,.7,0)],s*.8,0,True),[(.9,STRAW2),(1.3,RIBB),(99,STRAW2)]))]
 +[("straw_skirt","body",lathe([(1.0,3.1,2.8,0),(2.6,2.4,2.0,0),(5.0,1.3,1.1,0)],0,0,True),STRAW2),("overskirt","body",lathe([(2.4,2.75,2.35,0),(3.6,2.2,1.8,0),(5.2,1.4,1.15,0)],0,0,True),[(2.8,RIBB),(3.2,LINENW),(3.5,RIBB),(99,LINENW)]),("sash","body",lathe([(4.8,1.55,1.3,0),(5.5,1.55,1.3,0)]),RIBB),("torso","body",lathe([(5.4,1.35,1.05,0),(7.0,1.75,1.3,0),(8.1,1.4,1.05,0)],0,0,True),LINENW),("stitch","body",plate([(-.45,5.6),(.45,5.6),(.6,7.9),(-.6,7.9)],-1.65,-1.2),RIBB),
  ("head","head",head(8.0,2.8,1.4,1.4),LINENW),("eye_1","head",plate([(-.85,9.5),(-.45,9.1),(-.05,9.5),(-.45,9.35)],-1.6,-1.3),(70,50,60)),("eye_2","head",plate([(.05,9.5),(.45,9.1),(.85,9.5),(.45,9.35)],-1.6,-1.3),(70,50,60)),("cheek_1","head",plate([(-1.1,8.6),(-.6,8.6),(-.6,9.0),(-1.1,9.0)],-1.6,-1.3),RIBB),("cheek_2","head",plate([(.6,8.6),(1.1,8.6),(1.1,9.0),(.6,9.0)],-1.6,-1.3),RIBB),
  ("braid_1","head",rod([(1.5,9.8,-.2,.48),(1.9,7.4,-1.2,.52),(1.8,5.0,-1.6,.42),(1.8,4.0,-1.6,.6)]),[(4.6,STRAW2),(5.2,RIBB),(99,STRAW2)]),("braid_2","head",rod([(-1.5,9.8,-.2,.48),(-1.9,7.4,-1.2,.52),(-1.8,5.0,-1.6,.42),(-1.8,4.0,-1.6,.6)]),[(4.6,STRAW2),(5.2,RIBB),(99,STRAW2)]),("hair","head",lathe([(8.8,1.65,.9,0,.8),(10.4,1.65,1.65,0,.1),(11.1,1.3,1.3,0,.1)],0,0,True),STRAW2),("wreath","head",lathe([(10.3,2.1,2.1,0),(11.2,2.1,2.1,0)],0,0,True),LEAFM)]
 +[(f"flower_{i+1}","head",puff(x,11.2+.3*(i%2),z,.75,.62),(BLOOM1,BLOOM2,RIBB)[i%3]) for i,(x,z) in enumerate(((.5,-1.9),(1.6,-1.3),(2.1,0),(1.6,1.3)))]+[(f"thorn_{i+1}","head",rod([(x*.95,11.0,z*.95,.34),(x*1.35,h,z*1.3,.05)]),THORN) for i,(x,z,h) in enumerate(((-.5,-1.9,13.4),(-1.5,-1.4,13.9),(-2.0,-.2,14.2),(-1.6,1.1,13.6)))]
 +[(f"ribbon_{i+1}","head",plate([(x-.32,10.8),(x+.32,10.8),(x+dx+.32,y),(x+dx-.32,y+.5)],1.9+.1*i,2.15+.1*i),c) for i,(x,dx,y,c) in enumerate(((-1.1,-1.3,3.4,THORN),(-.4,-.4,2.2,LINENW),(.4,.4,2.8,RIBB),(1.1,1.3,3.8,LEAFM)))]
 +[("haft","weapon",rod([(2.6,3.4,-1.1,.26),(2.6,6.6,-1.1,.26)]),(128,82,52)),("sickle","weapon",edge([(-.8,6.3),(-.6,8.4),(-1.6,10.6),(-3.6,11.8),(-5.8,11.2),(-7.0,9.2),(-5.4,10.0),(-3.7,10.0),(-2.5,9.0),(-1.7,7.6),(-1.5,6.3)],2.42,2.78),(216,226,240)),("sickle_edge","weapon",edge([(-7.0,9.2),(-5.4,10.0),(-3.7,10.0),(-2.5,9.0),(-1.7,7.6),(-2.1,7.5),(-2.9,8.6),(-3.8,9.4),(-5.3,9.5)],2.5,2.7),BLOOM1)],"oracle","chang_e")
def arcs(cx,cy,r0,r1,n,z0,z1):   # a standing ring in n pieces, open in the middle
    P_=lambda r,i:(cx+math.cos(2*math.pi*i/n)*r,cy+math.sin(2*math.pi*i/n)*r)
    return [plate([P_(r0,i),P_(r1,i),P_(r1,i+1),P_(r0,i+1)],z0,z1) for i in range(n)]
SIDES=((1,"right"),(-1,"left"))
def pair(f):return [q for s,k in SIDES for q in f(s,k)]   # the same thing on both sides
def plait(s,x,y0,y1,c,z=-1.4,w=.45):return rod([(s*x,y0,-.2,w),(s*(x+.35),(y0+y1)/2,z,w*1.1),(s*(x+.25),y1,z-.2,w*.4)])
# FAFNIR: a dragon lying on his gold. Long low body, a crowned helm with horns, a coin or two stuck to his belly, wings he never uses
DRG,DRG2,BELLY,COIN,HELMF,EYEF=(66,104,62),(44,72,50),(214,176,84),(255,206,74),(150,160,178),(255,90,60)
whole("fafnir",B.person("fafnir",hip=2.8,wst=4.2,sh=6.6,neck=7.6,ax=2.7,lx=1.7,wy=3.0,wz=-1.4),
 pair(lambda s,k:[(f"fore_{k}",f"arm_{k}",rod([(s*2.6,6.4,-.4,1.05),(s*3.2,4.6,-.6,.85),(s*2.9,2.6,-1.5,.75)]),DRG),(f"paw_{k}",f"arm_{k}",lathe([(1.6,1.0,1.1,0,-1.8),(2.8,.8,.9,0,-1.6)],s*2.9,0,True),DRG2)]+[(f"claw_{k}_{i}",f"arm_{k}",rod([(s*2.9+(i-1)*.6,2.2,-2.7,.24),(s*2.9+(i-1)*.7,1.3,-3.6,.05)]),HELMF) for i in range(3)]
  +[(f"thigh_{k}",f"leg_{k}",lathe([(1.2,.9,1.1,0,1.2),(3.2,1.25,1.7,0,1.2),(4.2,.8,1.1,0,1.2)],s*2.1,0,True),DRG),(f"foot_{k}",f"leg_{k}",lathe([(0,1.0,1.5,0,.5),(1.3,.8,1.0,0,.9)],s*2.2,0,True),DRG2),
   (f"horn_{k}","head",rod([(s*1.0,12.0,.2,.42),(s*2.0,13.0,1.2,.34),(s*2.1,14.4,1.6,.08)]),HELMF),(f"wing_{k}","body",plate([(s*1.2,7.0),(s*3.6,10.6),(s*5.6,10.2),(s*4.9,8.8),(s*5.4,7.4),(s*4.2,7.2),(s*4.0,5.8),(s*2.6,6.2)],1.6,1.95),[(7.6,BELLY),(99,DRG2)]),(f"eye_{k}","head",edge([(-1.6,10.35),(-2.4,10.2),(-2.3,10.75),(-1.5,10.9)],*sorted((s*1.0,s*1.32))),EYEF)])
 +[("hoard","fafnir",octo([(0,3.7),(.5,3.4),(.9,2.2)],0,.3),COIN)]+[(f"coin_{i}","fafnir",octo([(.75+.12*(i%3),.5),(.98+.12*(i%3),.5)],x,z),[(99,(255,232,130))] ) for i,(x,z) in enumerate(((2.3,-2.2),(-2.6,-1.6),(-1.6,2.9),(2.6,2.0),(.2,-3.0)))]
 +[("belly","body",lathe([(2.2,2.3,2.4,0,.8),(4.2,2.7,2.7,0,.8),(6.4,2.3,2.0,0,.4),(7.6,1.4,1.3,0,.1)],0,0,True),DRG),("scutes","body",plate([(-1.2,2.4),(1.2,2.4),(1.4,6.0),(-1.4,6.0)],-2.02,-1.2),[(3.2,BELLY),(3.5,COIN),(4.6,BELLY),(4.9,COIN),(99,BELLY)]),
  ("ridge","body",edge([(1.0,8.2),(2.4,8.4),(2.6,7.2),(4.0,7.0),(3.7,5.6),(4.7,4.8),(3.4,4.2),(1.4,6.4)],-.24,.24),COIN),("tail","fafnir",rod([(0,3.0,2.8,1.35),(2.4,1.6,4.2,1.0),(4.6,1.2,2.6,.7),(5.2,1.4,.2,.4),(4.9,2.0,-1.4,.1)]),DRG),
  ("neck","head",rod([(0,6.8,.2,1.4),(0,8.4,.1,1.2),(0,9.8,-.4,1.1)]),DRG),("neck_front","head",rod([(0,7.0,-1.0,.7),(0,8.6,-1.1,.65),(0,9.6,-1.4,.5)]),BELLY),("skull","head",edge([(1.0,9.6),(1.1,11.2),(-.6,11.8),(-2.4,11.2),(-4.6,10.2),(-4.8,9.4),(-2.0,9.2)],-1.15,1.15),DRG),("jaw","head",edge([(-.4,9.2),(-1.6,8.4),(-4.3,8.5),(-4.4,8.9),(-2.0,9.1)],-.9,.9),BELLY),
  ("helm","head",lathe([(11.0,1.45,1.5,0,-.1),(12.0,1.3,1.35,0,-.1),(12.9,.5,.6,0,-.1)],0,0,True),HELMF),("helm_band","head",lathe([(10.8,1.6,1.6,0,-.1),(11.35,1.6,1.6,0,-.1)],0,0,True),COIN),("nasal","head",edge([(-1.5,11.6),(-3.4,10.9),(-3.3,10.5),(-1.5,10.9)],-.3,.3),HELMF),("lump","weapon",octo([(2.0,.3),(2.3,.3)],2.9,-2.9),COIN)],"oracle","ra")
# XIUHTECUHTLI: red lord of fire, black bands across the face, a stepped turquoise crown, the fire serpent riding on his back, a burning drill
TURQ,TURQ2,FIRR,FACEB,SHELLW,FLAMEX=(48,196,188),(24,130,136),(206,72,44),(32,26,34),(250,240,214),(255,170,52)
whole("xiuhtecuhtli",B.person("xiuhtecuhtli",hip=3.4,wst=5,sh=8.0,neck=8.4,ax=3.0,lx=1.15,wy=4.7,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",limb(s*3.0),[(5.4,FIRR),(6.3,TURQ),(99,FIRR)]),(f"leg_{k}",f"leg_{k}",shin(s*1.15,1.15,3.6),[(.9,SHELLW),(1.8,FIRR),(2.6,TURQ),(99,FIRR)]),(f"ear_{k}","head",octo([(9.0,.6),(10.2,.6)],s*1.75,-.1),TURQ)])
 +[("cloth","body",lathe([(2.6,2.4,1.9,0),(3.8,2.3,1.8,0),(5.0,1.8,1.4,0)],0,0,True),[(3.1,TURQ),(99,SHELLW)]),("apron","body",plate([(-1.0,5.0),(1.0,5.0),(1.3,1.6),(0,.9),(-1.3,1.6)],-2.5,-1.9),[(2.0,FLAMEX),(2.8,FACEB),(99,TURQ2)]),("belt","body",lathe([(4.7,2.0,1.6,0),(5.5,2.0,1.6,0)]),FACEB),
  ("torso","body",lathe([(5.2,1.8,1.35,0),(7.2,2.45,1.6,0),(8.4,1.9,1.3,0)],0,0,True),FIRR),("collar","body",lathe([(7.2,2.95,2.1,0,.1),(8.0,2.8,2.0,0,.1),(8.7,1.4,1.2,0,.1)],0,0,True),[(7.5,SHELLW),(99,TURQ)]),("butterfly","body",plate([(0,6.0),(1.3,6.7),(1.5,7.6),(.5,7.2),(0,7.6),(-.5,7.2),(-1.5,7.6),(-1.3,6.7)],-2.35,-1.7),TURQ2),
  ("head","head",head(8.4,2.8,1.45,1.45),[(9.1,FIRR),(9.5,FACEB),(10.0,FIRR),(10.4,FACEB),(99,FIRR)]),("crown","head",plate([(-2.2,10.6),(2.2,10.6),(2.3,11.7),(1.5,11.7),(1.5,12.7),(.8,12.7),(0,14.6),(-.8,12.7),(-1.5,12.7),(-1.5,11.7),(-2.3,11.7)],-1.75,-1.1),[(11.1,SHELLW),(99,TURQ)]),("hair","head",lathe([(9.0,1.6,1.0,0,.8),(10.6,1.65,1.65,0,.05),(11.5,1.3,1.35,0,.1)],0,0,True),FACEB),
  ("snake_1","body",rod([(-1.0,4.0,2.4,.9),(1.4,5.6,2.6,1.0),(-.8,7.6,2.5,1.0),(-2.2,9.6,2.2,.95),(-2.6,11.6,1.4,.9)]),TURQ),("snake_head","body",edge([(2.2,11.0),(1.8,13.2),(.2,13.4),(-1.6,12.6),(-1.8,11.8),(.2,11.4)],-3.5,-1.7),TURQ2),("snout","body",edge([(-.8,12.8),(-1.2,14.4),(-.2,15.2),(.4,14.6),(-.2,14.2),(.2,13.2)],-2.9,-2.3),FLAMEX),("snake_eye","body",edge([(-.2,12.4),(-.9,12.2),(-.9,12.8),(-.2,12.9)],-3.7,-3.4),(255,240,150)),
  ("spine_1","body",edge([(3.2,5.0),(4.4,6.4),(3.4,7.0),(4.4,8.6),(3.2,9.0),(3.8,10.8),(2.4,10.4),(2.4,5.0)],-1.0,-.5),FLAMEX),
  ("drill","weapon",rod([(3.1,.8,-1.1,.26),(3.1,12.0,-1.1,.26)]),(120,80,52)),("wrap","weapon",octo([(9.4,.55),(11.2,.55)],3.1,-1.1),TURQ),("flame","weapon",lathe([(11.4,.7,.7,0),(12.8,1.15,1.15,0),(14.4,.6,.6,0),(15.8,.06,.06,0)],3.1,-1.1,True),[(12.8,FIRR),(99,FLAMEX)]),("flame_heart","weapon",lathe([(11.5,.4,1.2,0),(13.0,.55,1.25,0),(14.2,.1,.3,0)],3.1,-1.1,True),(255,240,150))],"oracle","set")
# ITZPAPALOTL: a skull face, jaguar claws, black wings with an edge of glass knives
OBS,OBS2,GLASSE,BONEI,JAG,HEARTR=(44,34,62),(84,60,132),(206,190,255),(244,236,216),(236,164,72),(226,52,72)
BWING=[(.6,7.6),(2.6,10.4),(5.4,12.6),(7.8,12.8),(8.2,10.6),(6.6,8.8),(5.2,8.0),(6.6,6.0),(6.4,3.6),(4.6,2.8),(2.8,4.0),(1.2,6.0)]
whole("itzpapalotl",B.person("itzpapalotl",hip=3.3,wst=5,sh=7.7,neck=8.1,ax=2.4,lx=.95,wy=4.7,wz=-1.1,extra={"wing_right":("body",(.8,7.4,1.4)),"wing_left":("body",(-.8,7.4,1.4))}),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",slim(s*2.4),[(5.3,JAG),(6.0,HEARTR),(99,BONEI)]),(f"leg_{k}",f"leg_{k}",shin(s*.95,1.0,3.5),[(2.0,JAG),(2.4,HEARTR),(99,OBS2)])]+[(f"claw_{k}_{i}",f"arm_{k}",rod([(s*2.4+(i-1)*.42,4.6,-.4,.2),(s*2.4+(i-1)*.62,3.0,-1.1,.04)]),GLASSE) for i in range(3)]
  +[(f"wing_{k}_{p}",f"wing_{k}",plate([(s*(.6+(x-.6)*q),7.6+(y-7.6)*q) for x,y in BWING],z,z+.28),c) for p,q,z,c in(("edge",1.0,1.95,GLASSE),("back",.9,1.66,OBS),("mark",.5,1.38,OBS2))]+[(f"spot_{k}",f"wing_{k}",plate([(s*5.6,9.8),(s*6.8,10.4),(s*6.5,11.6),(s*5.3,11.2)],1.2,1.66),HEARTR),(f"spot2_{k}",f"wing_{k}",plate([(s*4.6,4.2),(s*5.6,4.4),(s*5.5,5.6),(s*4.5,5.4)],1.2,1.66),JAG),
   (f"feeler_{k}","head",rod([(s*.5,11.0,-1.0,.17),(s*1.3,13.2,-1.6,.14),(s*2.2,13.9,-2.0,.3)]),JAG),(f"socket_{k}","head",plate([(s*.25,9.2),(s*1.1,9.3),(s*1.1,10.1),(s*.3,10.0)],-1.75,-1.35),OBS)])
 +[("skirt","body",lathe([(2.6,2.2,1.7,0),(3.8,2.0,1.5,0),(5.1,1.4,1.1,0)],0,0,True),[(3.0,GLASSE),(99,OBS)]),("panel","body",plate([(-.8,5.0),(.8,5.0),(1.0,1.8),(0,1.0),(-1.0,1.8)],-2.1,-1.6),[(2.2,GLASSE),(99,HEARTR)]),("ribs_dark","body",lathe([(5.0,1.35,1.0,0),(7.0,1.75,1.25,0),(8.1,1.4,1.05,0)],0,0,True),[(5.6,OBS),(5.9,BONEI),(6.3,OBS),(6.6,BONEI),(7.0,OBS),(7.3,BONEI),(99,OBS)]),
  ("head","head",head(8.1,2.8,1.35,1.4),BONEI),("nose","head",plate([(-.22,8.9),(.22,8.9),(0,9.4)],-1.75,-1.35),OBS),("teeth","head",plate([(-.8,8.2),(.8,8.2),(.8,8.7),(-.8,8.7)],-1.7,-1.35),HEARTR),("hair","head",lathe([(7.6,1.6,.9,0,.95),(10.2,1.7,1.5,0,.25),(11.3,1.2,1.25,0,.2)],0,0,True),OBS),("band","head",plate([(-1.6,10.2),(1.6,10.2),(1.4,11.2),(.5,11.0),(0,12.4),(-.5,11.0),(-1.4,11.2)],-1.8,-1.4),[(10.6,HEARTR),(99,GLASSE)]),("palm_knife","weapon",rod([(2.4,4.8,-1.0,.2),(2.4,4.0,-1.2,.05)]),GLASSE)],"oracle","freya")
# LILITH: owl's wings folded, long black hair to her knees, a red gown torn at the hem, owl's feet, a crescent on her brow
NIGHTR,WINE,HAIRB,OWLB,OWLC,PALEL=(176,30,58),(108,18,46),(28,20,34),(120,84,66),(222,190,146),(238,206,186)
OWLW=[(.6,7.9),(2.4,9.6),(4.4,9.8),(5.4,8.0),(5.6,5.4),(5.0,2.6),(4.2,.9),(3.6,2.4),(2.9,1.6),(2.3,3.4),(1.6,3.0),(1.0,5.4)]
whole("lilith",B.person("lilith",hip=3.0,wst=5,sh=7.7,neck=8.1,ax=2.35,lx=.9,wy=4.8,wz=-1.1,extra={"wing_right":("body",(.8,7.4,1.4)),"wing_left":("body",(-.8,7.4,1.4))}),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",slim(s*2.35),[(5.0,WINE),(6.0,PALEL),(99,PALEL)]),(f"leg_{k}",f"leg_{k}",shin(s*.9,.8,3.2),[(1.6,JAG),(99,PALEL)])]+[(f"toe_{k}_{i}",f"leg_{k}",rod([(s*.9+(i-1)*.35,.5,-.6,.26),(s*.9+(i-1)*.7,.1,-2.0,.06)]),HAIRB) for i in range(3)]
  +[(f"nail_{k}_{i}",f"arm_{k}",rod([(s*2.35+(i-1)*.4,4.7,-.4,.17),(s*2.35+(i-1)*.5,3.5,-1.0,.03)]),NIGHTR) for i in range(3)]
  +[(f"wing_{k}_{p}",f"wing_{k}",plate([(s*(.6+(x-.6)*q),7.9+(y-7.9)*q) for x,y in OWLW],z,z+.3),c) for p,q,z,c in(("back",1.0,1.9,OWLB),("mid",.74,1.6,OWLC),("near",.45,1.3,OWLB))])
 +[("gown","body",lathe([(2.2,2.0,1.6,0),(3.8,1.8,1.4,0),(5.1,1.35,1.05,0)],0,0,True),[(2.8,WINE),(99,NIGHTR)]),("tear_1","body",plate([(-2.0,3.2),(-.6,3.4),(-1.2,.6)],-1.7,-1.2),WINE),("tear_2","body",plate([(.3,3.4),(1.9,3.2),(1.5,1.2)],-1.7,-1.2),NIGHTR),("tear_3","body",plate([(-1.7,3.4),(1.7,3.4),(2.3,.6),(.6,1.6),(-.6,.3),(-2.1,1.4)],1.1,1.5),WINE),("belt","body",lathe([(4.8,1.5,1.2,0),(5.3,1.5,1.2,0)]),HAIRB),
  ("torso","body",lathe([(5.2,1.35,1.0,0),(6.8,1.7,1.25,0),(7.4,1.6,1.15,0)],0,0,True),NIGHTR),("chest","body",lathe([(7.3,1.55,1.1,0),(8.2,1.3,1.0,0)],0,0,True),PALEL),("collar_bones","body",lathe([(7.2,1.75,1.3,0),(7.5,1.75,1.3,0)]),HAIRB),
  ("head","head",head(8.1,2.8,1.32,1.35),PALEL),("hair","head",lathe([(8.6,1.65,1.0,0,.75),(10.4,1.75,1.75,0,.1),(11.5,1.35,1.4,0,.15)],0,0,True),HAIRB),("hair_long","head",plate([(-1.7,10.8),(1.7,10.8),(2.5,7.0),(2.1,3.4),(1.1,4.6),(.2,2.6),(-.9,4.4),(-2.0,3.0),(-2.5,7.0)],1.45,2.3),HAIRB),("lock_r","head",plate([(1.0,10.8),(1.85,10.4),(2.1,7.0),(1.7,5.0),(1.3,7.4)],-1.5,-.6),HAIRB),("lock_l","head",plate([(-1.0,10.8),(-1.85,10.4),(-2.1,7.0),(-1.7,5.0),(-1.3,7.4)],-1.5,-.6),HAIRB),
  ("brow_moon","head",plate([(0,10.9),(.9,11.2),(1.6,12.2),(1.7,13.6),(1.0,12.6),(0,12.1),(-1.0,12.6),(-1.7,13.6),(-1.6,12.2),(-.9,11.2)],-1.75,-1.35),(255,226,190)),("mouth","head",plate([(-.4,8.75),(.4,8.75),(.25,9.0),(-.25,9.0)],-1.55,-1.3),NIGHTR),("thumb","weapon",rod([(2.0,4.8,-.6,.16),(1.9,4.0,-1.0,.03)]),NIGHTR)],"oracle","freya")
# EK CHUAH: black skin, a hooked lower lip, eyes ringed white, a tall pack hung from his brow, a spear, a scorpion's tail over the top
SOOT,PACKC,CORD,CACAO,LEAFQ,STINGC=(48,42,48),(206,164,104),(122,78,48),(126,66,38),(44,186,120),(255,176,70)
whole("ek_chuah",B.person("ek_chuah",hip=3.4,wst=5,sh=7.9,neck=8.3,ax=2.7,lx=1.05,wy=4.7,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",limb(s*2.7),[(5.4,SOOT),(6.3,STINGC),(99,SOOT)]),(f"leg_{k}",f"leg_{k}",shin(s*1.05,1.05,3.6),[(.8,CORD),(1.6,SOOT),(2.2,WHITE),(99,SOOT)]),(f"ring_{k}","head",plate([(s*.2,9.5),(s*1.2,9.5),(s*1.2,10.5),(s*.2,10.5)],-1.75,-1.35),WHITE),(f"pupil_{k}","head",plate([(s*.5,9.75),(s*.95,9.75),(s*.95,10.25),(s*.5,10.25)],-1.9,-1.6),SOOT)])
 +[("loin","body",lathe([(2.8,2.2,1.7,0),(5.0,1.7,1.3,0)],0,0,True),[(3.4,STINGC),(99,WHITE)]),("flap","body",plate([(-.8,5.0),(.8,5.0),(.9,1.4),(-.9,1.4)],-2.2,-1.7),[(2.0,STINGC),(2.6,CACAO),(99,LEAFQ)]),("belt","body",lathe([(4.7,1.85,1.45,0),(5.3,1.85,1.45,0)]),CACAO),("torso","body",lathe([(5.2,1.65,1.25,0),(7.2,2.15,1.5,0),(8.3,1.7,1.2,0)],0,0,True),SOOT),("beads","body",lathe([(7.3,2.35,1.75,0,.05),(8.0,2.2,1.6,0,.05)],0,0,True),LEAFQ),
  ("head","head",head(8.3,2.8,1.4,1.4),SOOT),("nose","head",edge([(-1.4,10.4),(-2.6,9.4),(-2.4,9.0),(-1.4,9.2)],-.32,.32),SOOT),("lip","head",edge([(-1.3,9.0),(-2.2,8.5),(-2.3,7.7),(-1.6,8.0),(-1.2,8.4)],-.6,.6),(196,80,62)),("tumpline","head",lathe([(10.4,1.6,1.6,0),(11.2,1.6,1.6,0)]),PACKC),("knot","head",lathe([(11.1,1.1,1.1,0),(12.0,.7,.7,0),(12.8,.9,.9,0)],0,.2,True),SOOT),
  ("pack","body",lathe([(4.6,2.0,1.1,0),(6.0,2.4,1.3,0),(10.2,2.5,1.4,0),(11.4,1.9,1.1,0)],0,2.7,True),[(6.4,PACKC),(6.9,CORD),(9.2,PACKC),(9.7,CORD),(99,PACKC)]),("bale","body",octo([(11.3,1.2),(12.6,1.2)],-.7,2.6),STINGC),("cord_r","body",rod([(1.6,10.9,-.6,.16),(1.9,11.0,1.6,.16)]),CORD),("cord_l","body",rod([(-1.6,10.9,-.6,.16),(-1.9,11.0,1.6,.16)]),CORD),("pod_1","body",rod([(2.7,8.4,2.4,.2),(3.0,7.4,2.4,.62),(2.9,6.0,2.4,.15)]),CACAO),("pod_2","body",rod([(-2.7,9.2,2.4,.2),(-3.0,8.2,2.4,.62),(-2.9,6.8,2.4,.15)]),(196,96,46))]
 +[(f"tail_{i}","body",octo([(y,r_),(y+1.0,r_*.86)],x,z),(CACAO if i%2 else SOOT)) for i,(x,y,z,r_) in enumerate(((0,3.6,2.4,.8),(1.0,3.4,4.0,.8),(1.7,4.6,5.0,.78),(1.9,6.2,5.5,.74),(1.9,7.8,5.5,.7),(1.8,9.4,5.2,.66),(1.6,11.0,4.5,.62),(1.4,12.4,3.4,.58),(1.2,13.4,2.0,.55)))]
 +[("stinger","body",rod([(1.1,14.2,1.6,.6),(1.0,14.4,-.2,.5),(1.0,13.0,-1.6,.06)]),STINGC),("shaft","weapon",rod([(2.8,.4,-1.1,.2),(2.8,12.4,-1.1,.2)]),CORD),("point","weapon",plate([(2.2,12.0),(3.4,12.0),(3.6,13.0),(2.8,15.4),(2.0,13.0)],-1.35,-.85),(196,206,214)),("tassel","weapon",lathe([(10.8,.6,.6,0),(12.0,.3,.3,0)],2.8,-1.1,True),LEAFQ)],"oracle","set")
# BARBATOS: a duke in hunting green, wide hat with a long feather, antlers through the brim, a long gun, a curled horn at his hip
HGREEN,HGREEN2,BUFF,GUNW,GUNM,BRASSB,DEVS=(70,112,58),(40,70,44),(226,204,158),(122,74,44),(96,102,118),(236,186,84),(186,92,74)
whole("barbatos",B.person("barbatos",hip=3.6,wst=5.1,sh=7.9,neck=8.3,ax=2.5,lx=.95,wy=4.7,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",sleeve(s*2.5),[(5.0,DEVS),(5.6,BUFF),(99,HGREEN)]),(f"leg_{k}",f"leg_{k}",shin(s*.95,1.05,3.8),[(2.6,GUNW),(3.0,BUFF),(99,BUFF)]),(f"tail_{k}","body",plate([(s*.3,5.2),(s*1.9,5.2),(s*2.7,1.2),(s*.8,1.8)],1.0,1.5),[(1.8,BRASSB),(99,HGREEN2)]),
  (f"antler_{k}","head",rod([(s*1.3,11.8,.1,.3),(s*2.6,13.4,.4,.28),(s*3.0,15.4,.2,.2),(s*2.6,16.8,0,.05)]),BUFF),(f"tine_{k}","head",rod([(s*2.6,13.4,.3,.24),(s*4.2,14.6,0,.05)]),BUFF),(f"tine2_{k}","head",rod([(s*2.95,15.0,.2,.2),(s*4.0,16.2,0,.05)]),BUFF)])
 +[("coat","body",lathe([(2.8,2.3,1.8,0),(4.0,2.1,1.6,0),(5.2,1.55,1.2,0)],0,0,True),[(3.2,BRASSB),(99,HGREEN)]),("belt","body",lathe([(4.8,1.75,1.35,0),(5.4,1.75,1.35,0)]),GUNW),("torso","body",lathe([(5.2,1.55,1.2,0),(7.2,2.0,1.4,0),(8.3,1.5,1.1,0)],0,0,True),HGREEN),("waistcoat","body",plate([(-.6,5.4),(.6,5.4),(.9,8.0),(-.9,8.0)],-1.8,-1.25),BUFF),("lace","body",plate([(-.8,8.4),(.8,8.4),(.6,7.2),(0,6.6),(-.6,7.2)],-2.0,-1.4),WHITE),("baldric","body",plate([(-1.9,8.0),(-1.2,8.3),(1.9,5.5),(1.5,4.9)],-1.95,-1.5),GUNW),
  ("horn_curl","body",rod([(-1.7,5.4,-1.6,.2),(-2.6,4.4,-1.9,.42),(-2.2,3.2,-2.0,.6),(-1.1,3.0,-2.1,.9)]),BRASSB),("head","head",head(8.3,2.8,1.35,1.4),DEVS),("beard","head",plate([(-1.1,9.3),(1.1,9.3),(.9,8.0),(0,6.9),(-.9,8.0)],-1.75,-1.3),GUNW),("hair","head",lathe([(7.8,1.7,.9,0,.95),(10.6,1.65,1.65,0,.1)],0,0,True),GUNW),
  ("brim","head",octo([(10.8,3.1),(11.2,3.0)],0,0),HGREEN2),("crown","head",octo([(11.1,1.75),(12.9,1.5)],0,0),HGREEN2),("hatband","head",octo([(11.2,1.85),(11.7,1.85)],0,0),BRASSB),("feather","head",edge([(.6,11.6),(2.0,13.0),(4.4,13.6),(6.6,12.6),(5.4,12.4),(5.8,11.6),(3.8,11.8),(1.6,11.2)],-1.9,-1.6),(236,82,56)),
  ("stock","weapon",edge([(-.6,3.4),(-1.8,3.0),(-1.9,5.4),(-1.4,8.2),(-.7,8.2)],2.3,3.0),GUNW),("barrel","weapon",rod([(2.65,5.6,-1.2,.3),(2.65,15.4,-1.2,.27)]),GUNM),("muzzle","weapon",octo([(15.0,.45),(15.8,.55)],2.65,-1.2),BRASSB),("lock","weapon",edge([(-.6,6.2),(-.1,7.0),(-.6,7.4),(-1.2,6.8)],2.0,3.2),BRASSB)],"archer","ra")
# ZURVAN: endless time. A tall robe bright on one side and dark on the other, a white beard to the belt, a great ring of twelve marks behind him
DAYC,NITE,TGOLD,TBEARD,TSKIN,NITEG=(248,236,206),(50,38,84),(244,200,106),(238,238,244),(196,146,112),(158,112,236)
def half(y0,w0,y1,w1,s,z0,z1):return plate([(0,y0),(s*w0,y0),(s*w1,y1),(0,y1)],z0,z1)
whole("zurvan",B.person("zurvan",hip=2.8,wst=5,sh=8.0,neck=8.4,ax=2.6,lx=.9,wy=4.8,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",sleeve(s*2.6),[(5.0,TSKIN),(5.6,TGOLD),(99,DAYC if s>0 else NITE)]),(f"leg_{k}",f"leg_{k}",shin(s*.9,.9,2.8),DAYC if s>0 else NITE),
  (f"robe_{k}","body",lathe([(.4,1.45,2.3,0),(2.8,1.15,1.75,0),(5.2,.85,1.3,0)],s*1.42,0,True),[(1.0,TGOLD),(99,DAYC if s>0 else NITE)]),(f"chest_{k}","body",lathe([(5.2,.8,1.2,0),(7.2,1.05,1.5,0),(8.4,.8,1.1,0)],s*.95,0,True),DAYC if s>0 else NITE),(f"mantle_{k}","body",plate([(0,8.4),(s*2.0,8.4),(s*3.5,6.6),(s*3.1,1.0),(0,1.4)],1.5,1.95),NITEG if s<0 else TGOLD)])
 +[("belt","body",lathe([(4.8,1.95,1.5,0),(5.5,1.95,1.5,0)]),TGOLD),("head","head",head(8.4,2.8,1.4,1.4),TSKIN),("beard","head",plate([(-1.25,9.6),(1.25,9.6),(1.3,7.4),(.7,5.2),(0,4.2),(-.7,5.2),(-1.3,7.4)],-2.0,-1.35),TBEARD),("hair","head",lathe([(7.8,1.75,.9,0,.95),(10.6,1.7,1.7,0,.1),(11.4,1.3,1.35,0,.1)],0,0,True),TBEARD),("tiara","head",octo([(10.8,1.75),(12.6,2.1),(13.0,1.6)],0,0),[(11.4,TGOLD),(99,NITE)]),("tiara_day","head",plate([(0,11.5),(1.6,11.5),(1.8,12.9),(0,12.9)],-2.3,-1.7),DAYC),
  ("spoke","body",plate([(-.2,4.0),(.2,4.0),(.2,14.2),(-.2,14.2)],2.2,2.5),TGOLD)]
 +[(f"ring_{i+1}","body",m,TGOLD) for i,m in enumerate(arcs(0,9.0,5.0,5.6,12,2.2,2.6))]
 +[(f"mark_{i+1}","body",plate([(x+math.cos(a)*5.4,9.0+y+math.sin(a)*5.4) for x,y in turn([(-.55,-.75),(.55,-.75),(.55,.75),(-.55,.75)],a-math.pi/2)],2.1,2.6),DAYC if math.cos(a)>.01 else NITEG) for i in range(12) for a in [math.pi*(i+.5)/6]]
 +[(f"hoop_{i+1}","weapon",m,(255,226,130) if i%2 else NITEG) for i,m in enumerate(arcs(2.6,3.9,1.1,1.75,8,-1.5,-1.0))],"oracle","chang_e")
# CALLIOPE: gold crown, saffron gown and a blue mantle, a stylus like a spear and a long scroll that flows over her shoulder
SAFFR,MANTB,CREAMC,CROWNG,SCROLL,CHEST=(250,196,92),(70,116,196),(255,246,224),(255,214,96),(255,238,196),(146,84,48)
whole("calliope",B.person("calliope",hip=2.6,wst=5,sh=7.6,neck=8.0,ax=2.45,lx=.85,wy=4.8,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",slim(s*2.45),[(5.3,FAIR),(6.0,CROWNG),(7.0,FAIR),(99,SAFFR)]),(f"leg_{k}",f"leg_{k}",shin(s*.85,.85,2.6),FAIR),(f"laurel_{k}","head",plate([(s*.6,10.6),(s*1.8,11.2),(s*2.7,12.6),(s*1.8,12.4),(s*1.7,13.4),(s*1.0,12.4),(s*.5,13.2),(s*.2,11.4)],-1.7,-1.3),CROWNG)])
 +[("gown","body",lathe([(.4,2.8,2.3,0),(2.6,2.1,1.65,0),(5.1,1.5,1.15,0)],0,0,True),[(1.0,MANTB),(1.4,CROWNG),(99,SAFFR)]),("fold_1","body",plate([(-1.2,5.0),(-.5,5.0),(-.8,.7),(-1.8,.7)],-2.4,-1.2),CREAMC),("fold_2","body",plate([(.3,5.0),(1.0,5.0),(1.5,.7),(.5,.7)],-2.4,-1.2),CREAMC),("belt","body",lathe([(4.8,1.7,1.3,0),(5.4,1.7,1.3,0)]),CROWNG),("torso","body",lathe([(5.3,1.45,1.05,0),(7.0,1.78,1.3,0),(8.1,1.5,1.1,0)],0,0,True),SAFFR),("mantle","body",plate([(-2.0,8.2),(-.8,8.4),(2.1,4.9),(2.0,3.0),(.9,3.6)],-1.85,-1.35),MANTB),
  ("head","head",head(8.0,2.85,1.35,1.35),FAIR),("hair","head",lathe([(8.5,1.7,1.0,0,.75),(10.4,1.75,1.75,0,.1),(11.4,1.3,1.35,0,.15)],0,0,True),CHEST),("bun","head",puff(0,10.4,2.3,1.1,1.0),CHEST),("bun_band","head",lathe([(9.9,1.3,1.3,0),(10.3,1.3,1.3,0)],0,1.9,True),CROWNG),
  ("scroll_up","body",plate([(-2.9,11.6),(-1.0,12.4),(1.4,11.4),(2.4,9.2),(3.9,8.6),(3.7,6.8),(1.7,7.6),(.4,9.8),(-1.2,10.6),(-2.7,9.8)],1.9,2.25),SCROLL),("scroll_down","body",plate([(3.9,8.6),(3.7,6.8),(3.0,4.4),(3.8,1.6),(5.3,2.2),(4.6,4.6),(5.0,7.4)],1.9,2.25),SCROLL),("roll_end","body",octo([(9.4,.55),(12.2,.55)],-3.0,2.1),CHEST),("roll_foot","body",rod([(3.3,1.7,2.1,.55),(5.7,1.9,2.1,.55)]),CHEST),("line_1","body",plate([(-1.8,11.3),(.6,11.2),(.5,10.9),(-1.7,11.0)],1.6,1.9),CHEST),
  ("stylus","weapon",rod([(2.6,2.8,-1.1,.24),(2.6,10.6,-1.1,.3)]),CROWNG),("nib","weapon",rod([(2.6,2.9,-1.1,.26),(2.6,1.2,-1.1,.04)]),(80,70,90)),("spade","weapon",plate([(2.1,10.4),(3.1,10.4),(3.5,12.4),(1.7,12.4)],-1.3,-.9),MANTB),
  ("tablet","arm_left",plate([(-3.9,3.4),(-1.5,3.4),(-1.5,6.8),(-3.9,6.8)],-1.9,-1.45),CHEST),("wax","arm_left",plate([(-3.6,3.7),(-1.8,3.7),(-1.8,6.5),(-3.6,6.5)],-2.05,-1.85),(196,60,50))],"oracle","chang_e")
# CAER IBORMEITH: half a swan already. Great white wings, a swan's neck curled over her shoulder, silver chain, a lake-blue gown
SWANW,SWANS,LAKEB,LAKED,SILV,BILLO,FAIRH=(222,230,240),(160,184,216),(96,150,214),(52,86,150),(206,220,240),(255,150,60),(250,214,140)
SWW=[(.6,7.8),(2.2,10.6),(4.6,12.2),(6.6,11.8),(7.0,9.6),(6.4,7.0),(5.6,4.4),(4.8,2.6),(4.2,4.2),(3.5,3.0),(2.9,4.8),(2.2,4.0),(1.2,6.2)]
whole("caer_ibormeith",B.person("caer_ibormeith",hip=2.6,wst=5,sh=7.6,neck=8.0,ax=2.4,lx=.85,wy=4.8,wz=-1.1,extra={"wing_right":("body",(.8,7.4,1.4)),"wing_left":("body",(-.8,7.4,1.4))}),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",slim(s*2.4),[(5.3,FAIR),(6.0,SILV),(7.2,FAIR),(99,LAKEB)]),(f"leg_{k}",f"leg_{k}",shin(s*.85,.8,2.6),SILV)]+[(f"wing_{k}_{p}",f"wing_{k}",plate([(s*(.6+(x-.6)*q),7.8+(y-7.8)*q) for x,y in SWW],z,z+.3),c) for p,q,z,c in(("back",1.0,1.95,SWANS),("mid",.82,1.65,SWANW),("near",.5,1.35,SWANS))])
 +[("gown","body",lathe([(.4,2.7,2.3,0),(2.4,2.0,1.6,0),(5.1,1.45,1.1,0)],0,0,True),[(1.0,SWANW),(2.2,LAKED),(99,LAKEB)]),("feathers","body",lathe([(3.4,2.3,1.8,0),(4.4,1.9,1.5,0),(5.0,1.55,1.2,0)],0,0,True),SWANW),("chain_belt","body",lathe([(4.9,1.7,1.35,0),(5.4,1.7,1.35,0)]),SILV),("chain_hang","body",plate([(-.3,5.0),(.3,5.0),(.3,1.8),(-.3,1.8)],-2.35,-1.7),[(2.3,SILV),(2.6,LAKED),(3.2,SILV),(3.5,LAKED),(4.1,SILV),(4.4,LAKED),(99,SILV)]),("torso","body",lathe([(5.3,1.4,1.05,0),(7.0,1.75,1.3,0),(8.1,1.45,1.05,0)],0,0,True),LAKEB),("ruff","body",lathe([(7.2,2.3,1.8,0,.1),(8.0,2.4,1.9,0,.1),(8.5,1.5,1.3,0,.2)],0,0,True),SWANW),
  ("head","head",head(8.0,2.8,1.32,1.35),FAIR),("hair","head",lathe([(8.5,1.65,1.0,0,.75),(10.4,1.7,1.7,0,.1),(11.4,1.3,1.35,0,.15)],0,0,True),FAIRH),("plait_r","head",plait(1,1.4,9.8,4.4,FAIRH),FAIRH),("plait_l","head",plait(-1,1.4,9.8,4.4,FAIRH),FAIRH),
  ("swan_neck","head",rod([(0,10.8,1.4,.7),(0,12.6,1.9,.62),(0,14.4,1.0,.55),(0,14.9,-.4,.55),(0,14.2,-1.4,.5)]),SWANW),("swan_head","head",edge([(-.6,15.4),(-2.2,14.9),(-2.6,13.9),(-1.6,13.3),(-.6,13.9)],-.62,.62),SWANW),("swan_bill","head",edge([(-2.3,14.5),(-3.7,13.4),(-3.6,13.0),(-2.2,13.6)],-.36,.36),BILLO),("swan_eye","head",edge([(-1.5,14.4),(-1.95,14.3),(-1.9,14.7),(-1.5,14.75)],-.72,.72),(40,40,60)),("cap","head",octo([(10.6,1.7),(11.3,1.6),(11.7,1.0)],0,.2),SWANW)]
 +[(f"link_{i+1}","weapon",(octo([(4.4-i*.95,.42),(4.75-i*.95,.42)],2.4,-1.1) if i%2 else lathe([(3.9-i*.95,.2,.5,0),(4.9-i*.95,.2,.5,0)],2.4,-1.1,True)),SILV if i%2 else (150,172,206)) for i in range(4)],"oracle","freya")
# GESHTINANNA: a crown of vine and grapes, a flounced Sumerian skirt in wine and clay, a clay tablet as big as a shield, a cut reed
WINEG,WINE2,CLAY,CLAY2,VINEG,GRAPE,SUMSK=(140,46,104),(92,28,74),(206,146,102),(158,100,66),(92,160,72),(120,50,150),(190,128,92)
whole("geshtinanna",B.person("geshtinanna",hip=2.6,wst=5,sh=7.6,neck=8.0,ax=2.5,lx=.85,wy=4.8,wz=-1.1),
 pair(lambda s,k:[(f"arm_{k}",f"arm_{k}",slim(s*2.5),[(5.3,SUMSK),(6.0,ISGOLD),(99,SUMSK)]),(f"leg_{k}",f"leg_{k}",shin(s*.85,.85,2.6),SUMSK),(f"curl_{k}","head",rod([(s*1.4,10.2,-.4,.55),(s*1.9,8.4,-.9,.6),(s*1.9,6.4,-1.1,.5),(s*1.7,5.4,-1.2,.62)]),(40,28,38)),(f"cluster_{k}","head",lathe([(9.0,.35,.4,0),(10.0,.85,.85,0),(11.0,.95,.95,0),(11.5,.5,.5,0)],s*2.2,-.3,True),GRAPE)])
 +[(f"flounce_{i+1}","body",lathe([(y,w,w*.82,0),(y+1.25,w-.55,(w-.55)*.8,0)],0,0,True),[(y+.3,ISGOLD),(99,WINEG if i%2 else WINE2)]) for i,(y,w) in enumerate(((.4,2.9),(1.5,2.6),(2.6,2.3),(3.7,2.0)))]
 +[("belt","body",lathe([(4.8,1.65,1.3,0),(5.4,1.65,1.3,0)]),ISGOLD),("torso","body",lathe([(5.3,1.45,1.05,0),(7.0,1.75,1.3,0),(8.1,1.5,1.1,0)],0,0,True),WINEG),("sash","body",plate([(-1.9,8.1),(-.9,8.3),(1.8,5.4),(1.3,4.7)],-1.8,-1.3),CLAY),("beads","body",lathe([(7.4,1.8,1.4,0,.05),(8.1,1.6,1.25,0,.05)],0,0,True),[(7.7,(60,110,190)),(99,ISGOLD)]),
  ("head","head",head(8.0,2.85,1.35,1.35),SUMSK),("hair","head",lathe([(7.6,1.75,.9,0,.95),(10.2,1.75,1.7,0,.15),(11.3,1.3,1.35,0,.15)],0,0,True),(40,28,38)),("vine","head",octo([(10.5,1.95),(11.2,1.95)],0,0),VINEG),("leaf_1","head",plate([(-1.2,11.0),(0,10.7),(1.2,11.0),(1.5,12.2),(.6,12.2),(0,13.6),(-.6,12.2),(-1.5,12.2)],-2.1,-1.7),VINEG),("leaf_2","head",plate([(.9,11.2),(2.2,11.2),(3.0,12.6),(2.0,12.6),(1.6,13.4),(1.0,12.4)],-.6,-.2),VINEG),("leaf_3","head",plate([(-.9,11.2),(-2.2,11.2),(-3.0,12.6),(-2.0,12.6),(-1.6,13.4),(-1.0,12.4)],-.6,-.2),VINEG),
  ("tablet","arm_left",plate([(-4.4,2.6),(-4.0,2.2),(-1.2,2.2),(-.9,2.6),(-.9,7.4),(-1.2,7.8),(-4.0,7.8),(-4.4,7.4)],-2.1,-1.3),CLAY)]
 +[(f"row_{i+1}","arm_left",plate([(-4.0,2.9+i*.95),(-1.4-.4*(i%2),2.9+i*.95),(-1.4-.4*(i%2),3.3+i*.95),(-4.0,3.3+i*.95)],-2.25,-2.05),CLAY2) for i in range(5)]
 +[("reed","weapon",rod([(2.6,3.2,-1.1,.3),(2.6,12.6,-1.1,.24)]),(214,190,110)),("joint_1","weapon",octo([(6.6,.42),(7.0,.42)],2.6,-1.1),VINEG),("joint_2","weapon",octo([(9.6,.4),(10.0,.4)],2.6,-1.1),VINEG),("cut","weapon",plate([(2.2,3.4),(3.0,3.4),(3.0,2.6),(2.2,1.6)],-1.3,-.9),CLAY2),("reed_leaf","weapon",plate([(2.7,10.2),(4.4,12.4),(4.8,14.2),(3.4,12.8),(2.6,11.4)],-1.2,-1.0),VINEG)],"oracle","chang_e")
if __name__=="__main__":
    here=os.path.dirname(os.path.abspath(__file__));out=here+"/../../art/models";bb=here+"/bbmodel";os.makedirs(bb,exist_ok=True);conv.RATE=60.
    P.COL.update(COL)
    for n in sys.argv[1:] or ALL:
        H.now[0]=n;p=f"{bb}/{n}.bbmodel";S.build(n,p);P.colour(p,n);grit(p);conv.conv(p,f"{out}/{n}.glb")
