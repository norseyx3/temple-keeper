"""The first of the rounded: Hyacinthus, Persephone, Hades"""
from smooth import *
@fig
def hyacinthus():
    s=Person("hyacinthus",(222,158,118),bulk=.98,slim=0.6);V=(112,92,214);VD=(74,58,160);VL=(160,146,240);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=(150,104,62),high=1.0,hide=4.75);s.chest(s.skin,"skin")   # his right shoulder and half his chest are bare
    # sandals laced up the calf
    for i,y in enumerate((1.5,2.1,2.7)):s.both("shin_%s","lace%d"%i,band(s.calf,y,y+.2,.09,(.25*(-1)**i,0)),GOLD,"leather",cell=.08)
    # chiton: over one shoulder, folds below the belt
    top=both(grow(s.trunk,.12),half((.85,1,0),S-.62),.1);s.add("body","chiton_top",top,V,"cloth",to=VD)
    s.add("body","chiton",tube((0,P-1.2,0),(-1.75,0,1.6),(1.92,1.5,1.12),(1.68,1.3,.98),.09,wave=(13,.13)),V,"cloth",to=VD,fade=.8,cell=.11)
    s.add("body","strip",both(grow(tube((0,P-1.2,0),(-1.75,0,1.6),(1.92,1.5,1.12),(1.68,1.3,.98),.09,wave=(13,.13)),.05),slab(P-2.98,P-2.62),.05),GOLD,"cloth",cell=.1)
    s.add("body","belt",band(s.trunk,P+.15,P+.62,.2),GOLD,"metal");s.add("body","buckle",disc((0,P+.38,-1.18),.34,.09,.08,(90,0,0)),(150,120,240),"gloss")
    # the short cloak, pinned at the left shoulder
    cl=union([curve([(-1.5,S+.1,.35),(-1.0,S-1.4,1.25),(-.75,P-.2,1.5),(-.65,P-2.0,1.75)],[.25,.5,.62,.72]),curve([(-.9,S+.22,.6),(.1,S-1.2,1.25),(.35,P-.2,1.45),(.35,P-1.7,1.7)],[.2,.45,.6,.7])],.9)
    hang(s,cl,VL,VD);s.add("body","drape",curve([(-1.75,S+.2,.4),(-1.45,S+.38,-.25),(-.7,S-.35,-.92),(.35,S-1.35,-1.02)],[.3,.34,.27,.1]),VL,"cloth")
    s.add("body","pin",disc((-1.35,S+.16,-.62),.3,.1,.08,(70,-20,0)),GOLD,"metal")
    s.both("arm_%s","wrist",band(s.lower,s.wri+.1,s.wri+.75,.09),(150,104,62),"leather")
    pouch(s,70,(140,96,66),.85)
    s.head(brows=(1.35,.06,-.09,1.),young=.6,iris=(120,84,220),brow=(70,42,34),smile=.09,jaw=.98,eye=1.06)
    H=(98,58,42)   # tousled: rows of short locks that curl out at their ends
    hr=[scalp(s.cap(.13,.55),(0,n+2.7,.4))]+combed(n,[((98,128,158,190,220,246,264),66,124,.28,.24),((78,108,140,172,202,232,258,284),42,98,.31,.26),((70,-70),50,84,.17,.20),((-44,-16,12,38),30,65,.27,.30),((20,62,104,148,192,236,280,322),16,62,.32,.34),((0,90,180,270),2,36,.32,.26)],swirl=36,flat=1.12,r=1.29)
    s.add("head","hair",hairdo(hr),H,"hair",to=(66,36,32),fade=.5)
    # hyacinths in his hair
    for i,a in enumerate((-78,-44,42,76,128,180,-128)):
        t=math.radians(a);c=(math.sin(t)*1.30,n+2.12-.06*abs(i-3),-math.cos(t)*1.30+.1);an=(0,-a,0);col=((140,112,240),(180,160,255))[i%2]
        s.add("head","bloom%d"%i,flower(c,.40,an),col,"cloth",cell=.06);s.add("head","heart%d"%i,ball((c[0]*1.09,c[1],c[2]*1.09),.10),(255,226,130),"cloth",cell=.05)
    for i,a in enumerate((-95,-61,-20,20,60,96,150,-150)):
        t=math.radians(a);s.add("head","leaf%d"%i,ball((math.sin(t)*1.34,n+2.06,-math.cos(t)*1.34+.1),(.15,.32,.06),(0,-a,35*(-1)**i)),(84,158,84),"cloth",cell=.06)
    # the discus
    s.grip();g=s.at["weapon"];c=g+A(.18,-.35,-.1)
    s.add("weapon","discus",union([disc(c,1.42,.12,.1,(0,0,90)),ball(c,(.30,.95,.95))],.25),GOLD,"metal",cell=.09)
    s.add("weapon","discus_ring",ring(c,1.14,.075,(0,0,90)),(150,120,240),"gloss",cell=.07);s.add("weapon","discus_hub",ball(c,(.36,.36,.36)),(180,160,255),"gloss",cell=.07)
    return s
@fig
def persephone():
    s=Person("persephone",(232,172,140),bulk=.84,slim=1,soft=1.,hips=.8,fist=.92);PK=(246,150,190);PD=(206,92,146);CR=(255,240,236);LF=(96,172,96);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=LF,high=.75,hide=4.6);s.chest((250,168,204),"cloth",waist=.86)
    s.add("body","collar_skin",both(grow(s.trunk,.03),half((0,-1,.32),-(S-.42)),.1),s.skin,"skin")
    s.add("body","neckline",both(both(grow(s.trunk,.09),half((0,-1,.32),-(S-.60)),.05),half((0,1,-.32),S-.40),.05),CR,"cloth",cell=.09)
    # a skirt like an upturned flower: white underskirt, pink petals over it
    sk=tube((0,P-2.0,0),(-2.2,-.6,2.3),(1.95,1.65,.86),(1.85,1.55,.78),.1,wave=(10,.12));s.add("body","skirt",sk,CR,"cloth",to=(250,196,216),fade=.5,cell=.13)
    pet=[]
    for i in range(6):
        a=math.radians(60*i+30);d=A(math.sin(a),0,-math.cos(a));b=[A(0,P+.35,0)+d*.62,A(0,P-.9,0)+d*1.42,A(0,P-2.4,0)+d*1.95,A(0,P-3.55,0)+d*2.0]
        pet.append((curve(b,[.32,.62,.66,.08]),i))
    big=grow(tube((0,P-2.0,0),(-2.2,-.6,2.3),(1.95,1.65,.86),(1.85,1.55,.78),.1),.10)
    s.add("body","petals",union([both(p,shell(big,.20,.02),.08) for p,i in pet],.0),PK,"cloth",to=PD,fade=.6,cell=.1)
    s.add("body","sash",band(s.trunk,P+.12,P+.55,.16),(112,58,120),"cloth");s.add("body","sash_bloom",flower((.72,P+.35,-1.0),.34,(0,-30,0)),(255,206,226),"cloth",cell=.055)
    s.add("body","ribbon_back",pair(curve([(.12,P+.3,1.0),(.45,P-.7,1.75),(.35,P-1.9,2.15)],[.16,.26,.10])),(112,58,120),"cloth")
    s.both("arm_%s","sleeve",union([ball((s.sx+.04,S-.20,0),(.58,.50,.58)),band(s.upper,S-.85,S-.62,.10)],.12),CR,"cloth",to=(250,196,216))
    s.both("arm_%s","bracelet",band(s.lower,s.wri+.08,s.wri+.26,.09),LF,"cloth",cell=.07)
    s.head(brows=(1.0,.08,-.12,.95),iris=(78,160,90),brow=(150,72,44),lip=(222,92,112),lash=(70,34,40),jaw=.88,eye=1.16,smile=.08,nose=.82)
    H=(186,84,48);HD=(140,54,40);n=s.neck
    M=dict(mid=(0,n+1.4,.1));parts=[scalp(s.cap(.12,.62),(0,n+2.7,-.5))]   # parted in the middle, in long waves
    parts+=strands([(.10,n+2.66,-.62),(.70,n+2.30,-1.06),(1.10,n+1.60,-.90),(1.17,n+.85,-.62),(1.02,n+.1,-.70),(1.16,n-.55,-.62)],.27,**M)+strands([(.10,n+2.76,-.25),(.92,n+2.34,-.55),(1.28,n+1.40,-.36),(1.22,n+.5,-.10),(1.36,n-.5,-.02),(1.12,n-1.5,.2)],.34,**M)
    parts+=strands([(.08,n+2.80,.15),(1.0,n+2.25,.20),(1.30,n+1.1,.45),(1.18,n-.2,.75),(1.34,n-1.5,.95),(1.02,n-2.7,1.25)],.42,**M)+strands([(.06,n+2.72,.55),(.72,n+2.2,.98),(.92,n+.9,1.30),(.74,n-.7,1.38),(.94,n-2.1,1.45),(.60,n-3.2,1.62)],.46,**M)
    parts.append(strand([(0,n+2.6,.75),(.05,n+1.9,1.25),(-.08,n+.5,1.44),(.10,n-1.1,1.50),(-.10,n-2.5,1.58),(.05,n-3.5,1.75)],.44,**M))
    s.add("head","hair",hairdo(parts),H,"hair",to=HD,fade=.7)
    cr=ring((0,n+2.05,.08),1.30,(.10,.09),(3,0,0),(1,1.04));s.add("head","wreath",cr,LF,"cloth",cell=.07)
    for i,a in enumerate((-100,-62,-24,24,62,100,150,-150)):
        t=math.radians(a);y=n+2.05+.22*math.cos(t);c=(math.sin(t)*1.36,y,-math.cos(t)*1.40+.08);col=[(255,170,204),(255,244,238),(246,120,170)][i%3]
        s.add("head","bloom%d"%i,flower(c,.36 if abs(a)<30 else .31,(8,-a,0)),col,"cloth",cell=.055);s.add("head","heart%d"%i,ball((c[0]*1.07,c[1],c[2]*1.07),.085),(255,218,110),"cloth",cell=.04)
    # the branch: a living staff with one great blossom
    s.grip();g=s.at["weapon"];x,y,z=g
    s.add("weapon","branch",curve([(x,y-4.6,z+.12),(x+.10,y-2.2,z-.05),(x,y,z),(x-.06,y+2.6,z),(x+.12,y+4.9,z-.02),(x-.05,y+6.5,z-.1)],[.10,.15,.16,.16,.14,.12]),WOOD,"wood",cell=.08)
    s.add("weapon","vine",curve([(x+.17*math.cos(t*1.3),y+.8+t*.62,z+.17*math.sin(t*1.3)) for t in range(0,9)],[.05]*9,5),LF,"cloth",cell=.055)
    for i,(a,h) in enumerate(((60,3.0),(-70,4.1),(150,1.9))):t=math.radians(a);s.add("weapon","leaf_%d"%i,ball((x+math.sin(t)*.40,y+h+.2,z-math.cos(t)*.40),(.17,.40,.06),(25,-a,-20)),LF,"cloth",cell=.065)
    T=A(x-.05,y+6.9,z-.1);out=[];inn=[]
    for i in range(6):
        a=math.radians(60*i);d=A(math.sin(a),0,math.cos(a));out.append(curve([T,T+d*.62+A(0,.28,0),T+d*1.05+A(0,.95,0)],[.22,.40,.10]))
        a+=math.radians(30);d=A(math.sin(a),0,math.cos(a));inn.append(curve([T+A(0,.15,0),T+d*.34+A(0,.6,0),T+d*.42+A(0,1.2,0)],[.2,.32,.08]))
    s.add("weapon","bloom",union(out,.05),PK,"cloth",to=PD,cell=.085);s.add("weapon","bloom_in",union(inn,.05),(255,206,226),"cloth",to=PK,cell=.085);s.add("weapon","bloom_heart",ball(T+A(0,.95,0),(.24,.34,.24)),(255,222,120),"glow",cell=.07)
    return s
@fig
def hades():
    s=Person("hades",(156,152,178),bulk=1.52,tall=1.04,hips=.95,shoulder=2.55,fist=1.28);s.trim="zig";K=(58,54,78);VI=(108,66,168);VD=(66,38,112);OR=(246,128,52);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=IRON,kind="metal",high=3.2,hide=2.6);s.chest(K,"cloth")
    # breastplate and belt of skulls
    s.add("body","plate",both(both(grow(s.trunk,.16),slab(S-2.0,S-.25),.1),half((0,0,-1),-.05+.0),.1),IRON,"metal")
    s.add("body","plate_rim",both(both(grow(s.trunk,.24),slab(S-2.12,S-1.86),.06),half((0,0,-1),0),.05),GOLD,"metal",cell=.1)
    s.add("body","belt",band(s.trunk,P+.05,P+.72,.22),GOLD,"metal")
    def skull(c,k,node,name):
        c=A(*c);b=union([ball(c,(.62*k,.60*k,.55*k)),box(c+A(0,-.52*k,-.08*k),(.34*k,.24*k,.32*k),.1*k)],.2*k);b=cut(b,pair(moved(ball((.24*k,0,0),(.17*k,.18*k,.24*k)),(0,0,0))) if 0 else union([ball(c+A(q*.24*k,-.02*k,-.52*k),(.17*k,.18*k,.26*k)) for q in(1,-1)],0),.06*k)
        s.add(node,name,b,BONE,"stone",cell=.07);s.add(node,name+"_eyes",union([ball(c+A(q*.24*k,-.02*k,-.36*k),.12*k) for q in(1,-1)],0),OR,"glow",cell=.05)
    skull((0,P+.42,-1.75),.8,"body","buckle")
    robe=tube((0,P-2.7,0),(-2.9,-.6,2.9),(2.75,2.2,1.62),(2.35,1.9,1.35),.12,wave=(12,.16));robe=cut(robe,box((0,P-4.2,-2.4),(.75,3.2,1.4),.5),.2)
    s.add("body","robe",robe,K,"cloth",to=(40,34,56),cell=.16);s.add("body","robe_hem",both(grow(robe,.06),slab(P-5.55,P-5.1),.06),OR,"cloth",cell=.14)
    s.add("body","tabard",curve([(0,P,-1.6),(0,P-1.5,-2.0),(0,P-3.3,-2.2),(0,P-4.7,-2.25)],[.55,.62,.62,.1]),VI,"cloth",to=VD)
    cape=[curve([(x*.9,S+.35,.9),(x*1.2,S-2.2,1.75),(x*1.35,P-1.2,2.15),(x*1.5,.9,2.7)],[.42,.55,.6,.5]) for x in(-1.7,-.6,.6,1.7)]
    emblem(s,*SKULL,y=6.9,size=1.35,ink=(226,214,196));s.cape_trim=OR
    hang(s,union(cape,1.6),VI,VD,cell=.2);s.add("body","collar",curve([(-1.7,S+.25,-.85),(-1.95,S+.75,.3),(-1.0,S+1.1,1.25),(0,S+1.2,1.45),(1.0,S+1.1,1.25),(1.95,S+.75,.3),(1.7,S+.25,-.85)],[.25,.42,.5,.5,.5,.42,.25]),K,"cloth")
    # Cerberus on both shoulders
    for k,g in((1,"right"),(-1,"left")):
        x=k*(s.sx+.15);c=A(x,S+.42,-.05)
        s.add("arm_"+g,"pauldron_"+g,union([both(ball((x,S+.05,0),(1.22,1.05,1.2)),slab(S-.35,S+3),.12),ring((x,S-.28,0),1.15,.13)],.12),IRON,"metal")
        dog=union([ball(c+A(0,.45,-.25),(.62,.56,.66)),box(c+A(0,.24,-1.05),(.30,.24,.48),.18),limb(c+A(.34,.85,0),c+A(.46,1.45,.1),.22,.05),limb(c+A(-.34,.85,0),c+A(-.46,1.45,.1),.22,.05)],.28)
        s.add("arm_"+g,"hound_"+g,dog,(70,62,92),"cloth",cell=.1);s.add("arm_"+g,"hound_eyes_"+g,union([ball(c+A(q*.27,.55,-.82),(.12,.09,.10)) for q in(1,-1)],0),OR,"glow",cell=.045);s.add("arm_"+g,"hound_nose_"+g,ball(c+A(0,.36,-1.52),(.14,.10,.10)),(24,20,30),"gloss",cell=.05)
    s.both("arm_%s","bracer",both(grow(s.lower,.13),slab(s.wri+.05,s.elb-.35),.1),IRON,"metal");s.both("arm_%s","bracer_rim",band(s.lower,s.wri+.05,s.wri+.25,.22),GOLD,"metal",cell=.09)
    keys(s,62)
    s.head(brows=(2.1,.02,.17,1.05),iris=(255,150,60),brow=(38,32,46),jaw=1.16,wide=1.08,eye=.95,smile=-.05,nose=1.3,white=(255,214,150),age=1)
    B=(44,38,54);beard=[union([ball((0,n+.35,-.75),(.72,.55,.5)),pair(ball((.72,n+.62,-.45),(.36,.62,.45)),.1)],.3)]
    beard+=[lock([(x,n+.35,-.95),(x*1.15,n-.55,-1.32),(x*.8,n-1.5,-1.38)],.34) for x in(-.62,-.22,.22,.62)];bb=whiskers(n,union(beard[:2],.2),2.2,-.03,.42,.34,(.36,.12,.45))
    s.add("head","beard",bb,B,"hair",cell=.08);s.add("head","moustache",pair(lock([(.03,n+.80,-1.30),(.42,n+.70,-1.25),(.78,n+.40,-1.0)],.13)),B,"hair",cell=.06)
    s.add("head","hair",union([s.cap(.12,.4)]+[lock([(x,n+1.4,1.0),(x*1.2,n+.2,1.3),(x*1.3,n-.8,1.2)],.45,.1) for x in(-.8,0,.8)],.3),B,"hair")
    # helm with ram's horns and a skull at the brow
    hel=ball((0,n+1.62,.10),(1.42,1.40,1.46));hel=both(hel,slab(n+1.84,n+9),.1);s.add("head","helm",hel,IRON,"metal");s.add("head","helm_rim",ring((0,n+1.92,.10),1.42,(.13,.17),(4,0,0),(1,1.03)),GOLD,"metal",cell=.09)
    s.add("head","helm_ridge",curve([(0,n+1.9,-1.42),(0,n+2.85,-1.0),(0,n+3.12,.1),(0,n+2.75,1.15)],[.10,.16,.18,.10]),GOLD,"metal",cell=.09);skull((0,n+2.22,-1.42),.62,"head","brow_skull")
    s.add("head","horns",pair(curve([(1.25,n+2.1,.1),(2.0,n+2.35,.25),(2.45,n+3.0,.15),(2.35,n+3.9,-.15)],[.36,.34,.25,.05])),GOLD,"metal",to=(170,110,50),cell=.1)
    s.top=n+3.0
    s.grip();x,y,z=s.at["weapon"]
    s.add("weapon","bident",limb((x,y-6.4,z),(x,y+6.4,z),.17,.17),(52,46,70),"wood",cell=.1);s.add("weapon","bident_grip",union([band(limb((x,y-6.4,z),(x,y+6.4,z),.17,.17),y+h,y+h+.22,.1) for h in(-6.2,-1.2,1.0,5.9)],0),GOLD,"metal",cell=.07)
    fork=[curve([(x,y+6.4,z),(x+q*.85,y+7.0,z),(x+q*1.12,y+8.3,z),(x+q*.80,y+10.3,z)],[.26,.27,.23,.03]) for q in(1,-1)];s.add("weapon","bident_fork",union(fork+[ball((x,y+6.45,z),(.42,.42,.36))],.2),GOLD,"metal",cell=.09)
    s.add("weapon","bident_gem",ball((x,y+6.5,z-.28),(.22,.26,.2)),OR,"glow",cell=.06)
    return s
