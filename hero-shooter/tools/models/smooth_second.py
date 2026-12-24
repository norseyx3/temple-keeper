"""Achilles, Hou Yi, Horus, Hun Batz, Atalanta, Zeus"""
from smooth import *
RED=(206,48,46);REDD=(132,28,42)
@fig
def achilles():
    s=Person("achilles",(224,164,124),bulk=1.2,hips=.92,fist=1.06);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=(142,92,58),high=.9,hide=4.95);s.chest((150,96,60),"leather")
    s.both("shin_%s","greave",both(grow(s.calf,.10),both(slab(1.1,3.7),half((0,0,1),.45),.1),.08),GOLD,"metal");s.both("shin_%s","kneecap",ball((s.hx*1.02,3.75,-.42),(.40,.44,.24)),GOLD,"metal")
    cu=both(grow(s.trunk,.15),slab(P+.55,S-.12),.12);cu=cut(cu,union([limb((0,S-1.65,-1.9),(0,P+.9,-1.9),.10,.08)]+[limb((-.55,y,-1.9),(.55,y,-1.9),.07,.07) for y in(S-2.0,S-2.6)],.05),.12)
    s.add("body","cuirass",cu,GOLD,"metal");s.add("body","cuirass_neck",ring((0,S-.02,.02),.80,.12,None,(1.1,.9)),(196,140,54),"metal",cell=.09)
    belt(s,(120,66,44),"leather",out=.24);s.add("body","buckle",disc((0,P+.38,-1.32),.36,.1,.08,(90,0,0)),GOLD,"metal")
    skirt(s,"kilt",RED,REDD,4.6,(1.95,1.42),(1.65,1.10),(12,.10))
    st=[]
    for i in range(12):
        a=math.radians(30*i);d=A(math.sin(a),0,-math.cos(a));st.append(box(A(0,P-.75,0)+d*A(1.78,0,1.46),(.30,.98,.08),.07,(-9*math.cos(a)*-1 if 0 else 0,-30*i,0)))
    s.add("body","pteruges",union(st,.02),(150,90,54),"leather",cell=.09);s.add("body","studs",union([ball(A(0,P-1.55,0)+A(math.sin(math.radians(30*i)),0,-math.cos(math.radians(30*i)))*A(1.86,0,1.54),.13) for i in range(12)],0),GOLD,"metal",cell=.06)
    pauldrons(s,rim=(196,140,54));bracers(s);s.cape_trim=GOLD;emblem(s,*SUN,y=6.6,size=1.15);cape(s,RED,REDD,1.5);s.add("body","cape_pins",pair(ball((1.15,S+.18,-.62),(.24,.24,.14))),GOLD,"metal",cell=.07)
    scabbard(s,-78,2.6,(120,44,40))
    s.head(brows=(1.4,.05,.07,1.),iris=(70,140,190),brow=(150,98,44),smile=.03,jaw=1.08,ears=False)
    s.add("head","hair",union([lock([(x,n+1.0,.9),(x*1.15,n+.2,1.12),(x*1.2,n-.45,1.05)],.36,.12) for x in(-.75,-.25,.25,.75)],.2),(206,150,70),"hair")
    sh=union([ball((0,n+1.50,.10),(1.42,1.44,1.52)),limb((-0,n+.9,.30),(0,n+.35,.42),1.30,1.26)],.4)
    op=union([box((0,n+1.12,-1.5),(.80,.42,1.3),.3),box((0,n+.2,-1.5),(.40,1.1,1.3),.2)],.16);he=cut(both(sh,slab(n+.24,n+9),.1),union([op,ball((0,n+.2,.1),(1.02,1.0,1.10))],.1),.1)
    s.add("head","helmet",he,GOLD,"metal",cell=.1);s.add("head","helmet_brow",both(both(grow(sh,.07),slab(n+1.66,n+1.86),.05),half((0,0,1),.3),.05),(196,140,54),"metal",cell=.085)
    pl=[curve([(0,n+2.75,-1.25),(0,n+3.95,-.95),(0,n+4.35,.4),(0,n+3.7,1.75),(0,n+2.2,2.35),(0,n+.6,2.25)],[.34,.58,.70,.68,.52,.16])]
    ridge=union(pl,0);ridge=Sh((lambda u:lambda p:u(p*A(1.5,1,1))/1.3)(ridge),ridge.lo,ridge.hi)
    s.add("head","plume",ridge,RED,"cloth",to=REDD);s.add("head","plume_base",curve([(0,n+2.6,-1.28),(0,n+3.15,-.6),(0,n+3.2,.4),(0,n+2.6,1.35)],[.15,.17,.17,.12]),GOLD,"metal",cell=.09)
    s.grip();x,y,z=shaft(s,5.2,8.2,.16);s.add("weapon","spear_tip",union([both(ball((x,y+9.3,z),(.52,1.5,.17)),slab(y+8.3,y+12),.08),limb((x,y+8.0,z),(x,y+8.6,z),.24,.2)],.12),STEEL,"metal",cell=.08);s.add("weapon","spear_ribbon",curve([(x,y+7.9,z),(x+.2,y+7.2,z+.5),(x+.05,y+6.3,z+.7)],[.13,.18,.05]),RED,"cloth",cell=.08)
    c=A(-s.hand[0]-.42,s.wri+.55,-.75);an=(0,0,78);s.add("arm_left","shield",both(ball(c+A(.75,0,0),(1.35,2.35,2.35)),half((1,0,0),c[0]+.30),.12),RED,"metal",cell=.13)
    s.add("arm_left","shield_rim",ring(c+A(.24,0,0),2.18,.17,(0,0,90)),GOLD,"metal",cell=.1);s.add("arm_left","shield_boss",ball(c+A(-.56,0,0),(.22,.62,.62)),GOLD,"metal",cell=.09)
    s.add("arm_left","shield_star",union([limb(c+A(-.55,0,0),c+A(-.40,1.5*math.cos(a),1.5*math.sin(a)),.15,.05) for a in np.arange(8)*math.pi/4],.05),GOLD,"metal",cell=.08);return s
@fig
def hou_yi():
    s=Person("hou_yi",(226,172,128),bulk=1.32,hips=.95,shoulder=2.25,fist=1.1);s.trim="square";K=(52,46,66);TE=(58,134,140);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(skin=K,boot=(74,58,66),high=2.6);s.chest(RED,"cloth")
    # lamellar: rows of small rounded plates
    rows=[]
    for j in range(5):
        y=S-.75-.52*j
        for i in range(-3,4):
            xx=(i+(.5 if j%2 else 0))*.52
            if abs(xx)>1.75:continue
            z=s.front(xx,y,grow(s.trunk,.10));rows.append(box((xx,y,z+.05),(.25,.31,.10),.09,(6,-xx*20,0)))
    s.add("body","plates",union(rows,.0),(222,66,50),"metal",to=(170,36,40),cell=.085)
    s.add("body","cuirass_rim",both(grow(s.trunk,.18),union([slab(S-.42,S-.18),slab(P+.62,P+.86)],0),.06),GOLD,"metal",cell=.1)
    belt(s,(150,96,48),"leather",out=.26);s.add("body","sun_buckle",disc((0,P+.38,-1.48),.44,.1,.08,(90,0,0)),GOLD,"metal")
    skirt(s,"tunic",TE,(34,84,100),5.0,(2.05,1.5),(1.75,1.18),(10,.08),hem_col=None)
    s.add("body","tassets",pair(union([box((1.05,P-1.0,-1.42),(.72,1.25,.12),.11,(-10,-22,3)),box((1.95,P-1.0,-.1),(.14,1.25,.80),.11,(0,0,8))],.05)),RED,"metal",to=REDD,cell=.11)
    s.add("body","tasset_rims",pair(union([box((1.08,P-2.18,-1.64),(.74,.10,.14),.08,(-10,-22,3)),box((2.12,P-2.18,-.1),(.16,.10,.82),.08,(0,0,8))],.05)),GOLD,"metal",cell=.085)
    pauldrons(s,RED,r=1.16,rim=GOLD,drop=.45);bracers(s,GOLD,y1=1.5);s.cape_trim=GOLD;cape(s,RED,REDD,1.6,1.1)
    s.add("body","sun_mark",both(curve([(0,S-3.2,2.2),(0,S-3.2,2.2)],[1.0,1.0]),shell(union([curve([(x*.88,S+.2,.8),(x*1.1,S-2.0,1.45),(x*1.26,(S+1.8)/2-1.,1.85),(x*1.43,1.6,2.35)],[.36,.55,.65,.55]) for x in(-1.35,-.45,.45,1.35)],1.2),.06,.1),.05),GOLD,"cloth",cell=.09)
    gourd(s,66,(206,132,60),(190,50,44))
    s.head(brows=(1.5,.0,.26,1.08),iris=(96,62,40),brow=(36,28,34),jaw=1.12,smile=0,nose=1.1);H=(40,32,42)
    s.add("head","hair",union([s.cap(.14,.55),ball((0,n+1.0,.95),(.8,.6,.4))],.3),H,"hair");s.add("head","beard",union([lock([(0,n+.42,-1.02),(0,n+.02,-1.16),(0,n-.45,-1.05)],.22)],.04),H,"hair",cell=.055)
    he=both(ball((0,n+1.62,.10),(1.36,1.42,1.42)),slab(n+1.95,n+9),.1);s.add("head","helm",he,RED,"metal");s.add("head","helm_rim",ring((0,n+2.0,.1),1.33,(.12,.17),None,(1,1.04)),GOLD,"metal",cell=.09)
    s.add("head","helm_guard",pair(both(both(shell(ball((0,n+1.4,.12),(1.34,1.7,1.36)),.1,.12),slab(n+.2,n+2.0),.08),half((0,0,-1),-.15),.08)),RED,"metal",cell=.1)
    s.add("head","helm_sun",union([disc((0,n+2.75,-1.32),.42,.09,.07,(70,0,0))]+[limb((math.sin(a)*.45,n+2.75+math.cos(a)*.45,-1.30+.15*math.cos(a)),(math.sin(a)*.74,n+2.75+math.cos(a)*.74,-1.32+.22*math.cos(a)),.09,.02) for a in np.arange(8)*math.pi/4],.05),GOLD,"metal",cell=.06)
    s.add("head","helm_spike",union([limb((0,n+2.9,.1),(0,n+3.7,.1),.18,.06),ball((0,n+3.05,.1),(.30,.16,.30))],.1),GOLD,"metal",cell=.08);s.add("head","tassel",curve([(0,n+3.7,.1),(.1,n+3.75,.7),(.05,n+3.0,1.3)],[.1,.26,.06]),RED,"cloth",cell=.08)
    # the great bow, longer than he is tall
    s.grip(-1);x,y,z=s.at["weapon"]
    b=curve([(x,y-7.4,z+2.7),(x,y-6.6,z+1.5),(x,y-4.2,z+.35),(x,y-1.0,z-.10),(x,y+1.0,z-.10),(x,y+4.2,z+.35),(x,y+6.6,z+1.5),(x,y+7.4,z+2.7)],[.13,.20,.24,.20,.20,.24,.20,.13]);s.add("weapon","bow",b,RED,"wood",to=RED,cell=.1)
    s.add("weapon","bow_rings",union([band(b,y+h-.12,y+h+.12,.07) for h in(-5.4,-3.0,-1.2,1.2,3.0,5.4)],0),GOLD,"metal",cell=.075);s.add("weapon","bow_tips",union([ball((x,y+q*7.4,z+2.7),.24) for q in(1,-1)],0),GOLD,"metal",cell=.07)
    s.add("weapon","bowstring",limb((x,y-7.3,z+2.75),(x,y+7.3,z+2.75),.04,.04),(250,240,214),"cloth",cell=.06);return s
@fig
def horus():
    s=Person("horus",(186,118,78),bulk=1.25,hips=.92,shoulder=2.2,fist=1.06);s.trim="lotus";BL=(44,84,190);TQ=(48,190,200);WH=(248,242,230);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=GOLD,kind="metal",high=2.4,hide=4.3);s.chest(s.skin,"skin")
    s.add("body","corselet",both(grow(s.trunk,.14),slab(P+.4,S-1.35),.1),GOLD,"metal")
    s.add("body","corselet_wings",both(both(grow(s.trunk,.20),union([limb((0,S-2.3,-1),(1.6,S-1.55,-1),.32,.18),limb((0,S-2.3,-1),(-1.6,S-1.55,-1),.32,.18)],.1),.05),half((0,0,1),0),.05),BL,"gloss",cell=.09)
    collar(s,(GOLD,BL,TQ,GOLD))
    belt(s,GOLD,out=.24);skirt(s,"kilt",WH,(214,200,196),3.9,(2.15,1.45),(1.75,1.12),(16,.08),hem_tall=.3)
    s.add("body","flap",curve([(0,P+.1,-1.35),(0,P-1.4,-1.72),(0,P-3.4,-1.95)],[.42,.46,.40]),BL,"cloth",cell=.12);s.add("body","flap_bands",union([band(curve([(0,P+.1,-1.35),(0,P-1.4,-1.72),(0,P-3.4,-1.95)],[.42,.46,.40]),P-h,P-h+.3,.06) for h in(1.0,2.2,3.5)],0),TQ,"cloth",cell=.085)
    pauldrons(s,r=1.02,rim=BL);bracers(s,GOLD,y1=1.2)
    # the falcon
    FE=(240,232,216);DK=(66,52,60);hd=union([ball((0,n+1.45,.0),(1.02,1.10,1.12)),ball((0,n+1.10,-.62),(.66,.62,.66)),limb((0,n+.2,.1),(0,n+1.0,.05),.62,.72)],.4)
    def hood(p,nn,c):   # a dark crown, and the falcon's dark tear running down from the eye
        y=p[:,1]-n;ax=np.abs(p[:,0]);z=p[:,2];st=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1))
        k=st(1.60,1.74,y+.10*np.cos(z*3)-.18*z);cx=.74+.10*(1.3-y);tear=st(.17,.06,np.hypot(ax-cx,(z+.62-.34*(1.3-y))*.9)*(1.25-.45*np.clip(y-.4,0,1)))*st(.42,.75,y)*st(1.62,1.40,y);k=np.maximum(k,tear)
        ring_=st(.42,.30,np.sqrt((ax-.66)**2+(y-1.40)**2+((z+.88)*.8)**2));c=c+(A(150,120,96)-c)*(st(1.35,.2,y)*.28*(.5+.5*np.sin(p[:,0]*17)*np.sin(y*23)))[:,None]
        k=np.maximum(k,ring_*.92);return c+(A(*DK)-c)*k[:,None]
    s.face=hd;s.skull=hd;s.add("head","head",hd,FE,"cloth",cell=.085,paint=hood)
    s.add("head","beak",union([curve([(0,n+1.32,-1.05),(0,n+1.30,-1.52),(0,n+1.02,-1.80),(0,n+.70,-1.78)],[.32,.27,.16,.03]),ball((0,n+.98,-1.22),(.24,.14,.34))],.08),(248,196,70),"gloss",cell=.055);s.add("head","beak_tip",ball((0,n+.74,-1.79),(.07,.13,.07)),DK,"gloss",cell=.04)
    ex,ez=.62,s.front(.62,n+1.38);an=(0,-24,0);R=A(.235,.215,.20);s.add("head","eyes",pair(ball((ex,n+1.38,ez+.10),R,an)),(214,150,54),"gloss",cell=.04,to=(244,196,96),fade=.8)
    s.add("head","pupil",pair(ball((ex-.045,n+1.385,ez-.055),(.125,.135,.07),an)),(24,18,26),"gloss",cell=.028);s.add("head","glint",union([ball((q*(ex-.045)+.04,n+1.435,ez-.115),.028) for q in(1,-1)],0),(250,244,236),"glow",cell=.018)
    s.add("head","eyelid",pair(both(ball((ex,n+1.38,ez+.10),R+.045,an),half((-.34,-1,0),-(n+1.455)-.34*ex),.02)),DK,"skin",cell=.04)
    s.add("head","brow",pair(curve([(.34,n+1.60,s.front(.34,n+1.60)-.02),(.72,n+1.72,s.front(.72,n+1.72)-.04),(.98,n+1.58,s.front(.96,n+1.58))],[.06,.10,.04])),DK,"cloth",cell=.045)
    w=union([both(shell(ball((0,n+1.45,.18),(1.36,1.42,1.30)),.04,.16),half((0,-.5,-1),.15-.5*(n+1.5)) if 0 else union([half((0,0,-1),.15),slab(n+2.0,n+9)],.2),.1)]+[limb((q*1.18,n+1.3,.10),(q*1.02,n-.75,-.55),.34,.30) for q in(1,-1)]+[limb((0,n+1.0,.95),(0,n-.6,.95),.75,.6)],.25)
    s.add("head","wig",w,BL,"cloth",cell=.11);s.add("head","wig_bands",union([band(limb((q*1.18,n+1.3,.10),(q*1.02,n-.75,-.55),.34,.30),n-.55+h,n-.40+h,.06) for q in(1,-1) for h in(0,.45,.9)],0),GOLD,"metal",cell=.07);s.add("head","band",ring((0,n+2.02,.12),1.22,(.13,.12),(-8,0,0),(1,1.02)),GOLD,"metal",cell=.08)
    # the double crown
    s.add("head","crown_red",cut(tube((0,n+2.85,.16),(-.8,0,.8),(1.12,1.12,1.32),(1.14,1.14,1.32),.12),box((0,n+3.3,-1.0),(2,.5,.9),.3),.2),RED,"cloth",cell=.11);s.add("head","crown_back",curve([(0,n+3.2,1.15),(0,n+4.6,1.45)],[.42,.30]),RED,"cloth",cell=.1)
    s.add("head","crown_white",union([tube((0,n+3.6,.05),(-1.0,.2,1.1),(.86,.80,.42),(.86,.80,.42),.2),ball((0,n+5.0,.05),(.36,.34,.36))],.3),WH,"cloth",cell=.1);s.add("head","uraeus",curve([(0,n+2.1,-1.18),(0,n+2.5,-1.45),(0,n+2.95,-1.30),(0,n+3.05,-1.62)],[.12,.17,.14,.07]),GOLD,"metal",cell=.06)
    s.top=n+2.75;s.eye=n+1.4
    # wings folded behind him: three rows of rounded feathers
    for k,g in((1,"right"),(-1,"left")):
        o=A(k*.75,S-.35,1.35);s.at["wing_"+g]=o;big,mid,small=[],[],[]
        for i in range(7):
            t=i/6;a=o+A(k*(.4+2.3*math.sin(t*1.5)),1.5-.6*t*t*3.0,.25);b=a+A(k*(2.2-2.0*t),-4.6-1.4*math.sin(t*2.4),.55-.3*t);big.append(curve([a,(a+b)/2+A(k*.35,0,.15),b],[.26,.42,.12]))
            if i<6:b2=a+A(k*(1.5-1.2*t),-3.0-.6*math.sin(t*2.4),.2);mid.append(curve([a,(a+b2)/2+A(k*.2,0,.05),b2],[.26,.38,.12]))
            if i<6:b3=a+A(k*(.7-.6*t),-1.5,.05);small.append(curve([a,(a+b3)/2,b3],[.30,.36,.14]))
        fl=lambda L,dz:Sh((lambda u:lambda p:u((p-A(0,0,o[2]+dz))*A(1,1,2.2)+A(0,0,o[2]+dz))/1.6)(union(L,.04)),np.min([q.lo for q in L],0),np.max([q.hi for q in L],0))
        s.add("wing_"+g,"feathers_long_"+g,fl(big,.4),BL,"cloth",to=(28,50,130),cell=.12);s.add("wing_"+g,"feathers_mid_"+g,fl(mid,.12),TQ,"cloth",to=(30,130,160),cell=.12);s.add("wing_"+g,"feathers_small_"+g,union([fl(small,-.1),curve([o,o+A(k*.6,1.5,.1),o+A(k*2.2,.6,.15),o+A(k*2.9,-.6,.1)],[.3,.34,.30,.15])],.1),GOLD,"metal",cell=.11)
    s.grip();x,y,z=shaft(s,4.8,7.4,.15,(120,72,50));s.add("weapon","tip",union([both(ball((x,y+8.9,z),(.62,1.9,.16)),slab(y+7.4,y+12),.08),curve([(x-.75,y+8.0,z),(x-.4,y+7.45,z),(x+.4,y+7.45,z),(x+.75,y+8.0,z)],[.06,.18,.18,.06])],.12),GOLD,"metal",cell=.08);s.add("weapon","tip_gem",ball((x,y+7.7,z-.15),(.20,.26,.16)),TQ,"gloss",cell=.05)
    c=A(-s.hand[0]-.4,s.wri+.5,-.75);s.add("arm_left","disc",union([both(ball(c+A(.3,0,0),(.75,1.75,1.75)),half((1,0,0),c[0]+.25),.1),ring(c+A(.1,0,0),1.62,.16,(0,0,90))],.08),GOLD,"metal",cell=.12);s.add("arm_left","disc_eye",ball(c+A(-.42,0,0),(.12,.55,.75)),(255,214,110),"glow",cell=.08);return s
@fig
def hun_batz():
    F=(122,74,46);FD=(84,48,36);FL=(222,170,120);JA=(44,170,132);s=Person("hun_batz",F,bulk=1.06,hips=1.0,shoulder=2.05,fist=1.18,tall=.80);s.trim="fret";n,S,P=s.neck,s.sho,s.pel
    s.elb=S-1.9;s.wri=S-3.75;s.hand=A(s.sx+.28,s.wri-.55,-.62);s.arms();s.hands((196,142,100))if 0 else None;s.legs(skin=F,high=1.);s.chest(F,"hair")
    s.add("body","belly",both(grow(s.trunk,.05),ball((0,P+1.5,-1.3),(.95,1.5,1.0)),.25),FL,"hair",cell=.1)
    collar(s,(GOLD,JA,(214,60,52)),1.55,.27,.62,.80)
    s.add("body","jade",disc((0,S-1.35,s.front(0,S-1.35,grow(s.trunk,.15))-.02),.42,.12,.1,(80,0,0)),JA,"gloss",cell=.07)
    belt(s,GOLD);skirt(s,"loincloth",(206,56,50),(150,34,46),P-1.75,(2.05,1.55),(1.62,1.18),(8,.08),hem_tall=.26);s.add("body","flap",curve([(0,P+.1,-1.25),(0,P-1.2,-1.62),(0,P-2.6,-1.72)],[.45,.52,.40]),JA,"cloth",to=(24,110,100),cell=.11);s.add("body","flap_hem",ball((0,P-2.75,-1.74),(.42,.18,.34)),GOLD,"cloth",cell=.08)
    bracers(s,JA,"gloss",y1=.55);s.both("shin_%s","anklet",band(s.calf,.85,1.3,.12),GOLD,"metal",cell=.08)
    # a howler monkey's head: big ruff, pale face, quick eyes
    hd=union([ball((0,n+1.42,.05),(1.18,1.16,1.12)),pair(ball((1.18,n+1.35,.05),(.30,.42,.22)),.1)],.2);s.face=union([ball((0,n+1.52,-.62),(.86,.62,.55)),ball((0,n+.82,-.88),(.70,.52,.62))],.28)
    s.add("head","fur",union([hd,ball((0,n+.75,.15),(1.32,.85,1.05)),lock([(0,n+2.3,-.5),(0,n+2.85,-.35),(.1,n+3.0,.3)],.35,.1)],.35),F,"hair",to=FD,fade=.5);s.add("head","ears",pair(ball((1.24,n+1.35,-.10),(.16,.27,.12))),FL,"skin",cell=.06)
    s.eye=n+1.60;s.skull=s.face;m=n+.66;Z=lambda x,y:s.front(x,y)
    def muz(p,nn,c):k=np.clip((1.18-(p[:,1]-n))*3,0,1)[:,None];return c+(A(236,190,146)-c)*k
    my=lambda x:m+.10*np.abs(x)**1.6+.02
    def face_(p,nn,c):   # pale muzzle, warm skin round the eyes, a quiet mouth with one corner up
        c=muz(p,nn,c);x,y,z=p.T;c=c+(A(150,96,66)-c)*(np.exp(-(((np.abs(x)-.36)/.34)**2+((y-s.eye)/.36)**2))*(z<-.5)*.55)[:,None]
        d=y-my(x)-.05*x;k=np.exp(-(d/.020)**2)*np.clip((.56-np.abs(x))/.06,0,1)*(z<-.7);c=c+(A(84,46,44)-c)*(k*.95)[:,None];lo=np.exp(-((d+.07)/.045)**2)*np.clip((.42-np.abs(x))/.1,0,1)*(z<-.7);return c+(A(206,140,116)-c)*(lo*.5)[:,None]
    s.add("head","head",s.face,(204,146,100),"skin",cell=.06,paint=face_);s.add("head","nostrils",pair(ball((.13,n+1.12,Z(.13,n+1.12)+.02),(.075,.055,.06))),(60,34,34),"skin",cell=.03)
    ex=.36;ez=Z(ex,s.eye);R=A(.27,.265,.20);an=(0,-10,0);s.add("head","eyes",pair(ball((ex,s.eye,ez+.11),R,an)),(236,228,214),"gloss",cell=.045);iz=s.front(ex,s.eye-.02,pair(ball((ex,s.eye,ez+.11),R,an)))
    s.add("head","iris",pair(ball((ex-.01,s.eye-.02,iz+.045),(.18,.195,.075),an)),(118,74,36),"gloss",cell=.033,to=(164,108,52),fade=.7);s.add("head","pupil",pair(ball((ex-.01,s.eye-.02,iz),(.095,.11,.06),an)),(30,20,24),"gloss",cell=.028);s.add("head","glint",union([ball((q*ex+.045,s.eye+.045,iz-.045),.032) for q in(1,-1)],0),(248,244,236),"glow",cell=.018)
    s.add("head","eyelid",pair(both(ball((ex,s.eye,ez+.11),R+.045,an),half((.08,-1,0),-(s.eye+.085)+.08*ex),.02)),(172,116,80),"skin",cell=.04)
    s.add("head","brow",pair(curve([(.06,n+1.92,Z(.06,n+1.92)-.02),(.38,n+2.03,Z(.38,n+2.0)-.03),(.74,n+1.86,Z(.74,n+1.86))],[.08,.11,.06])),FD,"hair",cell=.05)
    s.add("head","crown",ring((0,n+2.12,.05),1.16,(.14,.22),(-6,0,0)),GOLD,"metal",cell=.09);s.add("head","crown_jade",ball((0,n+2.2,-1.22),(.28,.28,.14)),JA,"gloss",cell=.06)
    for i in range(7):
        a=(i-3)*.42;d=A(math.sin(a),math.cos(a),0);b=A(0,n+2.2,.45+.05*(i%2));l=2.6-.18*abs(i-3)*1.2;c=[JA,(36,130,170)][i%2];s.add("head","plume_%d"%i,Sh((lambda u:lambda p:u((p-b)*A(1,1,2.4)+b)/1.7)(curve([b+d*.6,b+d*l*.6+A(0,.1,.2),b+d*l+A(0,-.1,.75)],[.16,.38,.07])),b-3.4,b+3.4),c,"cloth",to=GOLD,fade=.35,cell=.09)
    s.at["tail"]=A(0,P-.35,1.0);s.at["tail_tip"]=A(0,P+.6,4.0);s.add("tail","tail_a",curve([(0,P-.35,.8),(0,P-1.1,2.0),(0,P-.6,3.3),(0,P+.6,4.0)],[.34,.30,.27,.25]),F,"hair",cell=.1);s.add("tail_tip","tail_b",curve([(0,P+.6,4.0),(0,P+2.2,4.4),(0,P+3.6,3.7),(0,P+3.5,2.8),(0,P+2.7,2.9)],[.25,.24,.22,.18,.12]),FD,"hair",cell=.1)
    pouch(s,72,(60,120,100),.9)
    s.grip();x,y,z=shaft(s,1.3,2.4,.17,(150,96,58));s.add("weapon","chisel_blade",union([both(ball((x,y+3.8,z),(.72,1.9,.24)),slab(y+2.4,y+9),.1)],0),(56,50,74),"gloss",cell=.08);s.add("weapon","chisel_band",ball((x,y+2.4,z),(.36,.30,.36)),JA,"gloss",cell=.07);return s
@fig
def atalanta():
    s=Person("atalanta",(206,142,102),bulk=.95,soft=.75,hips=.84,fist=.98);G=(94,142,74);GD=(58,96,60);H=(178,78,40);HD=(122,48,34);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=(118,72,46),high=2.9,hide=5.5);s.chest(G,"cloth",waist=.92)
    s.both("shin_%s","boot_cuff",both(grow(s.calf,.26),slab(2.7,3.1),.1),(226,206,176),"cloth",cell=.09);s.both("shin_%s","boot_lace",union([band(s.calf,y,y+.13,.17,(.35*q,0)) for y in(1.4,2.1) for q in(1,-1)],0),(226,190,130),"leather",cell=.075)
    skirt(s,"tunic",G,GD,5.0,(1.78,1.30),(1.50,.98),(11,.10),hem_tall=.26);belt(s,(120,72,46),"leather",out=.18);s.add("body","apple",union([ball((.95,P+.05,-1.12),(.36,.34,.34)),limb((.95,P+.3,-1.12),(1.0,P+.52,-1.1),.05,.03)],.06),GOLD,"metal",cell=.06)
    s.add("body","strap",both(both(grow(s.trunk,.14),slab(-.24,.24,(0,0)) if 0 else Sh(lambda p:np.abs((p[:,0]*.75+(p[:,1]-(S-1.6))*.66))-.24,(-9,)*3,(20,)*3),.06),slab(P+.5,S+.6),.05),(130,82,52),"leather",cell=.09)
    # the boar's pelt over her shoulders, tusks at the throat
    pel=union([curve([(-1.75,S-.05,-.25),(-1.35,S+.28,.45),(0,S+.42,.80),(1.35,S+.28,.45),(1.75,S-.05,-.25)],[.42,.50,.56,.50,.42]),limb((-1.2,S+.15,-.45),(-.25,S-.45,-.98),.38,.22),limb((1.2,S+.15,-.45),(.25,S-.45,-.98),.38,.22)]+[lock([(x,S+.2,.95),(x*1.1,S-.7,1.35),(x,S-1.4,1.40)],.42,.08) for x in(-1.0,-.35,.35,1.0)],.25)
    s.add("body","boar_pelt",pel,(104,66,48),"hair",to=(74,44,36));s.add("body","tusks",pair(curve([(.08,S-.55,-1.18),(.42,S-.72,-1.32),(.62,S-.45,-1.36)],[.11,.10,.02])),BONE,"gloss",cell=.05)
    bracers(s,(130,82,52),"leather",y1=1.5);s.both("arm_%s","bracer_rim",union([band(s.lower,s.wri+.08,s.wri+.22,.15),band(s.lower,s.wri+1.38,s.wri+1.52,.15)],0),GOLD,"metal",cell=.07)
    scabbard(s,74,1.5,(110,70,46),(190,190,200),.13)
    s.head(brows=(1.45,.05,.11,.95),iris=(84,150,84),brow=(110,48,32),lip=(190,92,84),lash=(56,30,30),jaw=.92,eye=1.08,smile=.05,nose=.92)
    s.add("head","freckles",union([ball((q*x,n+y,s.front(x,n+y)-.0),.028) for q in(1,-1) for x,y in((.42,.98),(.56,.92),(.62,1.04),(.50,.84))],0),(160,92,66),"skin",cell=.02)
    M=dict(mid=(0,n+1.4,.1));hr=[scalp(s.cap(.12,.62),(0,n+2.7,-.4))]   # swept to one side, the ends loose; the rest goes into the braid
    hr+=[strand(q,w,**M) for q,w in(([(.42,n+2.62,-.62),(-.20,n+2.50,-1.10),(-.80,n+2.10,-1.12),(-1.16,n+1.45,-.80),(-1.10,n+.80,-.72)],.30),([(.46,n+2.64,-.55),(.88,n+2.28,-.92),(1.16,n+1.60,-.72),(1.08,n+.90,-.62)],.24),([(.40,n+2.74,-.35),(-.50,n+2.66,-.62),(-1.16,n+2.05,-.45),(-1.28,n+1.2,-.10),(-1.0,n+.6,.55)],.34),([(.44,n+2.74,-.3),(1.08,n+2.30,-.30),(1.28,n+1.40,.0),(.98,n+.65,.60)],.34),([(-1.14,n+1.2,-.55),(-1.18,n+.8,-.62),(-1.02,n+.3,-.72)],.13))]
    hr+=strands([(.2,n+2.8,.1),(.9,n+2.35,.55),(.98,n+1.45,1.0),(.30,n+.70,1.36)],.40,**M)+[strand([(.1,n+2.8,.3),(.05,n+2.35,1.0),(0,n+1.5,1.35),(0,n+.7,1.42)],.42,**M)]
    s.add("head","hair",hairdo(hr),H,"hair",to=HD);br=[ball((.14*(-1)**i,n+.75-.52*i,1.42+.10*min(i,3)),(.36-.02*i,.36,.32)) for i in range(7)];s.add("head","braid",union(br,.08),H,"hair",to=HD,cell=.09);s.add("head","braid_tie",ring((0,n-2.55,1.72),.22,.08),GOLD,"metal",cell=.06);s.add("head","braid_tip",lock([(0,n-2.5,1.72),(.05,n-2.95,1.78),(0,n-3.4,1.72)],.24),H,"hair",cell=.08)
    s.add("head","circlet",ring((0,n+2.02,.08),1.25,(.07,.10),(2,0,0),(1,1.03)),GOLD,"metal",cell=.07);s.add("head","feather",Sh((lambda u:lambda p:u((p-A(1.2,n+2.6,.5))*A(2.2,1,1)+A(1.2,n+2.6,.5))/1.6)(curve([(1.2,n+1.9,.45),(1.35,n+3.0,.75),(1.25,n+4.1,1.1)],[.08,.30,.03])),(.4,n+1.6,0),(2.0,n+4.4,1.6)),(250,244,232),"cloth",to=(200,70,54),fade=.4,cell=.07)
    q=limb((.95,P-.1,1.55),(-.75,S+.55,1.95),.52,.56);s.add("body","quiver",q,(130,82,52),"leather");s.add("body","quiver_rim",union([ball((-.72,S+.48,1.94),(.62,.22,.62),(0,0,32)),ball((.92,P-.05,1.55),(.58,.2,.58),(0,0,32))],0),GOLD,"metal",cell=.08)
    for i,(dx,dz) in enumerate(((0,0),(.25,.15),(-.2,.2))):b=A(-.8+dx,S+.7,1.95+dz);s.add("body","arrow_%d"%i,limb(b,b+A(-.45,1.05,.1),.05,.05),WOOD,"wood",cell=.06);s.add("body","fletch_%d"%i,ball(b+A(-.42,.95,.1),(.09,.42,.24),(0,0,23)),[(214,60,52),(250,244,232),(214,60,52)][i],"cloth",cell=.06)
    s.grip(-1);x,y,z=s.at["weapon"];b=curve([(x,y-5.4,z+2.35),(x,y-5.1,z+1.9),(x,y-3.6,z+.75),(x,y-1.7,z+.35),(x,y,z-.02),(x,y+1.7,z+.35),(x,y+3.6,z+.75),(x,y+5.1,z+1.9),(x,y+5.4,z+2.35)],[.07,.13,.18,.17,.15,.17,.18,.13,.07]);s.add("weapon","bow",b,(136,88,56),"wood",to=(136,88,56),cell=.08);s.add("weapon","bow_wrap",union([band(b,y-.45,y+.45,.06)]+[band(b,y+q*3.4-.1,y+q*3.4+.1,.06) for q in(1,-1)],0),GOLD,"metal",cell=.065)
    s.add("weapon","bowstring",limb((x,y-5.35,z+2.36),(x,y+5.35,z+2.36),.035,.035),(250,244,226),"cloth",cell=.055);return s
@fig
def zeus():
    s=Person("zeus",(226,166,128),bulk=1.32,hips=.95,shoulder=2.25,fist=1.12);W=(246,242,236);WD=(196,196,222);B=(66,112,204);BD=(40,66,150);n,S,P=s.neck,s.sho,s.pel;H=(244,244,250)
    s.arms();s.legs(boot=(150,104,62),high=1.0,hide=2.6,shin=False);s.chest(s.skin,"skin")
    skirt(s,"robe",W,WD,1.7,(2.2,1.5),(1.85,1.16),(13,.15),hem_tall=.42,cell=.14);belt(s,GOLD,out=.22);s.add("body","buckle",disc((0,P+.38,-1.48),.42,.11,.09,(90,0,0)),(120,190,255),"gloss")
    top=both(grow(s.trunk,.13),half((.85,1,0),S-1.05),.1);s.add("body","toga",top,W,"cloth",to=WD);s.add("body","sash",both(both(grow(s.trunk,.22),half((.85,1,0),S-1.0),.06),half((-.85,-1,0),-(S-1.75)),.06),B,"cloth",cell=.1)
    s.cape_trim=GOLD;emblem(s,[[(.18,.95),(-.42,-.02),(-.02,.06),(-.25,-.95),(.45,.18),(.04,.12),(.42,.95)]],y=6.6,size=1.5)
    cape(s,B,BD,1.5,1.05)
    s.add("body","pin",disc((-1.5,S+.05,-.95),.32,.1,.08,(75,-15,0)),GOLD,"metal",cell=.07)
    # clouds rest on his shoulders
    s.both("arm_%s","cloud",union([ball((s.sx+.1+dx,S+.25+dy,dz),r) for dx,dy,dz,r in((0,.1,0,.68),(.55,-.05,-.2,.48),(-.45,.05,-.35,.46),(.1,.0,-.62,.46),(.15,.05,.62,.50),(-.4,.1,.4,.44))],.12),(250,250,255),"cloth",to=(196,206,240),fade=.5,cell=.1);bracers(s,GOLD,y1=1.1);s.both("arm_%s","armlet",band(s.upper,S-1.6,S-1.25,.08),GOLD,"metal",cell=.09)
    s.head(brows=(2.5,.08,.12,1.1),iris=(70,170,250),brow=(226,226,238),jaw=1.12,wide=1.03,smile=.04,nose=1.2,age=1.5)
    bd=[ball((0,n+.35,-.72),(.80,.62,.52)),pair(ball((.80,n+.72,-.42),(.32,.66,.46)),.1)]+[lock([(x,n+.4,-.95),(x*1.25,n-.55,-1.35),(x*.9+.12*math.copysign(1,x),n-1.35,-1.42),(x*.7,n-1.75,-1.2)],.36,.08) for x in(-.7,-.25,.25,.7)]
    s.add("head","beard",whiskers(n,union(bd[:2],.2),2.5,.09,.62,.33),H,"hair",to=(196,200,224),cell=.08);s.add("head","moustache",pair(lock([(.03,n+.82,-1.32),(.45,n+.76,-1.27),(.85,n+.48,-1.0),(1.0,n+.62,-.85)],.145,.04)),H,"hair",cell=.055)
    M=dict(mid=(0,n+1.4,.1));hr=[scalp(s.cap(.14,.62),(0,n+2.6,-.6))]   # swept back from the brow, in waves
    hr+=strands([(.16,n+2.42,-1.02),(.62,n+2.72,-.72),(1.02,n+2.42,-.1),(1.34,n+1.6,.1),(1.30,n+.7,.12),(1.52,n+.05,.0)],.34,**M)+strands([(.62,n+2.22,-1.0),(1.10,n+2.10,-.55),(1.30,n+1.4,-.38),(1.26,n+.75,-.32),(1.42,n+.3,-.38)],.25,**M)
    hr+=strands([(.10,n+2.62,-.8),(.44,n+2.94,-.2),(.86,n+2.45,.65),(1.12,n+1.3,.95),(1.10,n+.2,.95),(1.40,n-.55,.85)],.40,**M)+strands([(.05,n+2.8,-.3),(.34,n+2.78,.55),(.50,n+1.8,1.20),(.46,n+.6,1.32),(.62,n-.6,1.30)],.42,**M)
    s.add("head","hair",hairdo(hr),H,"hair",to=(200,204,228));lv=[]
    for i in range(-5,6):
        a=i*.27;c=A(math.sin(a)*1.58,n+2.14+.05*abs(i)*.6,-math.cos(a)*1.42+.12);lv.append(ball(c+A(0,.12,0),(.13,.36,.08),(0,-math.degrees(a),-22*np.sign(i) if i else 0)))
    s.add("head","laurel",union(lv+[ring((0,n+2.05,.12),1.34,(.05,.08),(-5,0,0),(1.15,1.03))],.02),GOLD,"metal",cell=.065)
    s.grip();x,y,z=s.at["weapon"];Y=(255,226,96)
    zz=[(x-.35,y-4.6,z),(x+.55,y-1.7,z),(x-.5,y-1.2,z),(x+.5,y+1.4,z),(x-.55,y+1.9,z),(x+.55,y+5.6,z)];bolt=union([limb(zz[0],zz[1],.03,.42),limb(zz[1],zz[2],.42,.42),limb(zz[2],zz[3],.40,.42),limb(zz[3],zz[4],.42,.42),limb(zz[4],zz[5],.42,.03)],.06)
    s.add("weapon","bolt_mid",Sh(lambda p:bolt((p-A(0,0,z))*A(1,1,1.7)+A(0,0,z))/1.35,bolt.lo,bolt.hi),Y,"glow",cell=.09,to=(255,176,60),fade=.75);s.add("weapon","bolt_core",Sh(lambda p:(bolt((p-A(0,0,z))*A(1,1,.72)+A(0,0,z))+.17)/1.3,bolt.lo-1,bolt.hi+1),(255,252,222),"glow",cell=.08);return s
