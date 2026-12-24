"""Heimdall and Quetzalcoatl for Hubris. Their shapes come from the hero shooter (the other files here are copies of its tools);
this gives them Hubris's plainer paint and squatter build, and a large shape each that reads from above.
Run: python3 two.py [name ...]  -> ../../../art/models/<name>.glb"""
import sys,os,math
from units_heroes import *
import units_heroes as H,units_poseidon as P,units_sharp as S,conv
from units_heroes import U,COL
def show(n):
    for nm,g,m in U[n][1]:
        a=[(round(min(v[i] for v in m.vv),1),round(max(v[i] for v in m.vv),1)) for i in range(3)];print(n,nm,g,a,COL[n].get(nm))
def look(n,parts,drop=(),**paint):
    G,A=U[n];C=dict(COL[n]);A=[p for p in A if p[0] not in drop]
    for d in drop:C.pop(d,None)
    C.update(paint)
    for nm,g,m,c in parts:A.append((nm,g,m));C[nm]=c
    U[n]=(G,A);COL[n]=C
def arc(r,y0,z,w,a0,a1,k):return rod([(r*math.cos(math.radians(a0+(a1-a0)*i/k)),y0+r*math.sin(math.radians(a0+(a1-a0)*i/k)),z,w) for i in range(k+1)])
if "-l" in sys.argv:show("heimdall");show("quetzalcoatl");sys.exit()
# HEIMDALL: the rainbow bridge stands behind him
RED,YEL,GRN,BLU=(232,70,72),(250,206,80),(90,196,110),(80,146,232)
look("heimdall",[(f"bow_{i+1}","body",arc(5.6-.68*i,8.6,2.9,.37,-12,192,14),c) for i,c in enumerate((RED,YEL,GRN,BLU))],drop=("teeth","fuller","pauldron_wing_right","pauldron_wing_left"),
 beard=(214,150,70),skirt=[(2.8,GOLD),(99,(64,92,170))],torso=(64,92,170),leg_right=(64,92,170),leg_left=(64,92,170),helm=GOLD,helm_back=GOLD,helm_crest=(250,246,232),ram_right=(250,240,214),ram_left=(250,240,214))
# QUETZALCOATL: brighter quetzal green, red breast
Q1,Q2,Q3=(40,176,150),(70,214,140),(28,132,120)
look("quetzalcoatl",[],drop=("arm_plume_right","arm_plume_left"),**{f"crown_{i}":[(11.6,RED),(12.6,GOLD),(99,(Q1,Q2)[i%2])] for i in range(8)},
 torso=Q1,arm_right=Q1,arm_left=Q1,leg_right=Q1,leg_left=Q1,head=Q1,tail_a=[(2.2,(240,222,170)),(99,Q1)],tail_b=Q1,belly=RED,wing_right=[(4.8,RED),(6.6,GOLD),(8.6,Q2),(99,Q1)],wing_left=[(4.8,RED),(6.6,GOLD),(8.6,Q2),(99,Q1)],wing_low_right=(150,240,190),wing_low_left=(150,240,190))
here=os.path.dirname(os.path.abspath(__file__));bb=here+"/../bbmodel";os.makedirs(bb,exist_ok=True);conv.RATE=60.;P.COL.update(COL)
for n in sys.argv[1:] or ["heimdall","quetzalcoatl"]:
    S.U[n]=U[n];H.now[0]=n;p=f"{bb}/{n}.bbmodel";S.build(n,p);P.colour(p,n);grit(p);conv.conv(p,f"{here}/../../../art/models/{n}.glb")
