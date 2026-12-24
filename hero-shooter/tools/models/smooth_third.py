"""Hephaestus, Loki, Chang'e, Ah Puch, Charon, Xochipilli, Khepri"""
from smooth import *
RED=(206,48,46);REDD=(132,28,42);TQ=(48,190,200)
def spin(sh,c,k):   # flatten a shape along z round c
    c=A(*c);return Sh((lambda u:lambda p:u((p-c)*A(1,1,k)+c)/(1+(k-1)*.6))(sh),sh.lo,sh.hi)
@fig
def hephaestus():
    s=Person("hephaestus",(196,122,84),bulk=1.5,hips=.98,shoulder=2.45,fist=1.3,tall=.90);AP=(120,74,48);n,S,P=s.neck,s.sho,s.pel;H=(62,42,40);HOT=(255,150,50)
    s.arms();s.legs(boot=(92,60,46),high=2.2,hide=4.35);s.chest(s.skin,"skin")
    # one leg of bronze: he made it himself
    s.add("shin_left","brace",mirror(both(grow(s.calf,.13),slab(1.7,3.6),.1)),BRONZE,"metal");s.add("shin_left","brace_rings",mirror(union([band(s.calf,y,y+.2,.24) for y in(1.8,2.6,3.4)],0)),GOLD,"metal",cell=.09);s.add("shin_left","brace_knee",ball((-s.hx*1.02,s.knee,-.45),(.42,.42,.26)),GOLD,"metal",cell=.08)
    skirt(s,"tunic",(184,64,46),(120,40,42),4.0,(2.35,1.75),(1.95,1.38),(11,.10),hem_tall=.28)
    ap=both(both(grow(s.trunk,.16),slab(P,S-.9),.1),both(half((0,0,1),-.35),slab(-9,99),.1),.1);s.add("body","apron_top",ap,AP,"leather");s.add("body","apron",curve([(0,P+.1,-1.65),(0,P-1.4,-2.15),(0,P-3.1,-2.3)],[1.0,1.15,1.1]) if 0 else both(shell(tube((0,P-1.5,0),(-2.0,0,2.0),(2.45,2.2,1.75),(2.12,1.85,1.42),.1),.20,.10),both(half((0,0,1),-.75),slab(P-3.3,P+.6),.1),.12),AP,"leather",to=(84,50,40),cell=.11)
    s.add("body","apron_mark",union([box((0,P-1.25,s.front(0,P-1.25,tube((0,P-1.5,0),(-2.0,0,2.0),(2.45,2.2,1.75),(2.12,1.85,1.42),.1))-.17),(.55,.14,.07),.06),box((0,P-1.6,-2.18),(.24,.32,.07),.06),box((0,P-1.95,-2.24),(.42,.11,.07),.05)],.05),GOLD,"metal",cell=.06)
    s.add("body","straps",both(both(grow(s.trunk,.15),union([limb((q*.95,S-1.6,-3),(q*.95,S+.4,-3),.17,.17) for q in(1,-1)],0) if 0 else Sh(lambda p:np.abs(np.abs(p[:,0])-.95)-.17,(-3,S-2.2,-3),(3,S+.8,3)),.05),slab(S-2.0,S+.7),.05),(84,52,42),"leather",cell=.09)
    belt(s,(84,52,42),"leather",out=.30);s.add("body","buckle",box((0,P+.38,-1.82),(.42,.32,.10),.1),GOLD,"metal",cell=.07)
    s.add("body","tongs",union([curve([(1.95,P+.4,-.9),(2.25,P-.6,-1.1),(2.3,P-1.8,-1.1)],[.10,.10,.08]),curve([(2.1,P+.4,-.7),(2.3,P-.6,-.8),(2.3,P-1.8,-.95)],[.10,.10,.08])],.0),IRON,"metal",cell=.06)
    s.add("arm_left","pauldron_big",mirror(union([both(ball((s.sx+.1,S,0),(1.18,1.02,1.12)),slab(S-.5,S+3),.12),ring((s.sx+.1,S-.42,0),1.08,.13)],.1)),BRONZE,"metal");s.add("arm_left","pauldron_rivets",union([ball((-(s.sx+.1)-1.12*math.cos(a),S-.18,1.06*math.sin(a)),.12) for a in(-1.2,-.6,0,.6,1.2)],0),GOLD,"metal",cell=.06)
    s.both("arm_%s","glove",union([both(grow(s.lower,.15),slab(s.wri-.1,s.wri+1.3),.1),band(s.lower,s.wri+1.05,s.wri+1.35,.28)],.1),(98,62,46),"leather");s.hands((110,70,50),"leather",1.08)
    # a little furnace on his back
    s.add("body","furnace",union([box((0,S-1.6,2.1),(1.35,1.45,.75),.35),ball((0,S-.35,2.1),(1.1,.55,.7))],.3),IRON,"metal",cell=.14);s.add("body","furnace_door",ring((0,S-1.75,2.86),.72,.12,(90,0,0)),GOLD,"metal",cell=.08);s.add("body","furnace_fire",ball((0,S-1.75,2.80),(.64,.64,.14)),HOT,"glow",cell=.08)
    s.add("body","pipes",pair(union([curve([(.85,S-.3,2.3),(1.0,S+.5,2.4),(1.02,S+1.35,2.35)],[.28,.26,.26]),ring((1.02,S+1.35,2.35),.28,.10)],.05)),IRON,"metal",cell=.09);s.add("body","embers",pair(ball((1.02,S+1.36,2.35),(.24,.08,.24))),HOT,"glow",cell=.06)
    pouch(s,98,(112,72,48),1.25);pouch(s,-98,(112,72,48),1.25,'pouch_b')
    s.head(brows=(2.6,.04,-.02,1.),iris=(200,110,40),brow=H,jaw=1.15,wide=1.1,smile=.06,nose=1.45,age=1.4)
    bd=[ball((0,n+.32,-.72),(.86,.62,.56)),pair(ball((.86,n+.72,-.40),(.34,.62,.46)),.1)]+[lock([(x,n+.3,-.95),(x*1.15,n-.55,-1.32),(x*.8,n-1.05,-1.15)],.42,.12) for x in(-.6,0,.6)]
    s.add("head","beard",whiskers(n,union(bd[:2],.2),1.75,.0,.86,.36,(.36,.12,.45)),H,"hair",to=(150,66,36),fade=.4,cell=.08);s.add("head","moustache",pair(lock([(.03,n+.84,-1.36),(.45,n+.76,-1.30),(.90,n+.50,-1.0)],.15,.05)),H,"hair",cell=.055)
    s.add("head","hair",union([s.cap(.1,.5),ball((0,n+.9,.85),(.95,.7,.5))],.3),H,"hair");cp=both(ball((0,n+1.60,.12),(1.36,1.32,1.40)),slab(n+1.86,n+9),.12);s.add("head","cap",cp,(150,92,56),"leather");s.add("head","cap_rim",ring((0,n+1.98,.12),1.33,(.11,.15),(5,0,0),(1,1.03)),(98,62,46),"leather",cell=.09)
    gz=-1.33;s.add("head","goggles",pair(union([ring((.48,n+2.24,gz+.10),.36,.10,(66,-16,0))],0)),GOLD,"metal",cell=.06);s.add("head","goggle_glass",pair(ball((.48,n+2.24,gz+.13),(.34,.34,.16),(-24,-16,0))),(255,196,90),"gloss",cell=.06)
    s.grip();x,y,z=shaft(s,1.9,3.6,.19);s.add("weapon","hammer",union([box((x,y+4.2,z+.1),(.72,.80,1.45),.22),box((x,y+4.2,z+1.35),(.84,.92,.28),.16),box((x,y+4.2,z-1.15),(.84,.92,.28),.16)],.08),IRON,"metal",cell=.11);s.add("weapon","hammer_bands",box((x,y+4.2,z+.1),(.80,.88,.22),.12),GOLD,"metal",cell=.09);s.add("weapon","hot",box((x,y+4.2,z-1.48),(.66,.74,.14),.12),HOT,"glow",cell=.08);return s
@fig
def loki():
    s=Person("loki",(238,192,164),bulk=.88,slim=0.85,soft=.35,hips=.8,fist=.94);s.trim="braid";G=(44,122,82);GD=(22,66,60);K=(52,46,66);OR=(240,112,40);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(skin=K,boot=(70,52,60),high=3.0);s.chest(G,"cloth",waist=.92)
    skirt(s,"tunic",G,GD,4.6,(1.75,1.22),(1.42,.94),(9,.10),hem_tall=.26);belt(s,(60,46,56),"leather",out=.17);s.add("body","buckle",ball((0,P+.38,-1.08),(.30,.24,.12)),GOLD,"metal",cell=.06)
    s.both("arm_%s","sleeve",band(s.upper,S-2.3,S+.9,.07),G,"cloth",to=GD);bracers(s,(120,74,50),"leather",y1=1.6);s.both("arm_%s","bracer_rim",band(s.lower,s.wri+1.45,s.wri+1.62,.16),GOLD,"metal",cell=.08)
    s.add("body","vest",both(both(grow(s.trunk,.12),slab(P+.5,S-.3),.08),Sh(lambda p:np.abs(p[:,0]+(p[:,1]-S+1.6)*.42)-.42,(-9,)*3,(20,)*3),.06),(84,168,96),"cloth",cell=.1)
    s.cape_trim=GOLD;emblem(s,*SNAKE,y=6.8,size=1.2);cape(s,G,GD,2.0,.85)
    r=[ball((math.sin(a)*1.42,S+.18+.12*math.sin(a*3),-math.cos(a)*1.02+.1),(.50,.42,.48)) for a in np.arange(12)*math.pi/6];s.add("body","fur",union(r,.12),OR,"hair",to=(180,70,34),cell=.1)
    # a small green serpent round his neck
    P_=[(-1.5,S+.35,-.9),(-.6,S+.55,-1.25),(.5,S+.55,-1.22),(1.45,S+.55,-.55),(1.3,S+.75,.65),(0,S+.85,1.05),(-1.35,S+.8,.6),(-1.75,S+.95,-.35),(-1.45,S+1.15,-1.0)];s.add("body","snake",curve(P_,[.06,.16,.19,.20,.20,.20,.20,.18,.15]),(124,204,84),"gloss",to=(70,150,70),cell=.075);s.add("body","snake_head",ball((-1.38,S+1.18,-1.15),(.24,.17,.32),(0,-25,0)),(124,204,84),"gloss",cell=.055);s.add("body","snake_eyes",union([ball((-1.38+q*.15,S+1.28,-1.28),.055) for q in(1,-1)],0),(255,220,90),"glow",cell=.025)
    pouch(s,58,(84,62,60),.95);pouch(s,96,(84,62,60),.8,'pouch_b')
    s.head(brows=(1.05,.17,.20,1.08),young=.3,iris=(104,206,96),brow=(172,66,28),lip=(178,92,84),lash=(80,40,36),jaw=.86,eye=1.02,smile=.13,nose=1.0)
    H=OR;M=dict(mid=(0,n+1.4,.1),flat=1.35);hr=[scalp(s.cap(.13,.58),(0,n+2.6,.2)),strand([(0,n+2.2,1.1),(0,n+1.3,1.42),(0,n+.5,1.3)],.55,**M)]+[strand([(q*1.0,n+2.0,-.2),(q*1.22,n+1.2,-.30),(q*1.1,n+.35,-.45),(q*1.3,n+.0,-.55)],.27,**M) for q in(1,-1)]
    for x,zz,l,b in((0,-.55,1.5,.5),(.55,-.35,1.25,.4),(-.55,-.35,1.25,.4),(.3,.35,1.45,.9),(-.3,.35,1.45,.9),(.85,.2,.95,.8),(-.85,.2,.95,.8),(0,1.0,1.0,1.1)):hr.append(strand([(x,n+2.2,zz),(x*1.2,n+2.75,zz+b*.1),(x*1.35+.1,n+2.35+l,zz+b*.75)],.44,**M))
    s.add("head","hair",hairdo(hr),H,"hair",to=(196,64,30))
    s.add("head","horns",pair(curve([(.92,n+2.0,-.45),(1.55,n+2.45,-.75),(1.78,n+3.6,-.55),(1.35,n+4.9,.15)],[.25,.25,.20,.03])),GOLD,"metal",cell=.08);s.add("head","band",curve([(-1.18,n+1.95,-.2),(-.75,n+2.05,-.98),(0,n+1.92,-1.26),(.75,n+2.05,-.98),(1.18,n+1.95,-.2)],[.09,.12,.17,.12,.09]),GOLD,"metal",cell=.07)
    s.grip();x,y,z=s.at["weapon"]
    for k,nd in((1,"weapon"),(-1,"arm_left")):
        x=k*abs(x);s.add(nd,"knife_%d"%(k>0),both(spin(union([curve([(x,y+.05,z-1.0),(x,y+.10,z-2.6),(x,y+.62,z-4.4)],[.36,.40,.03])],0),(0,0,0),1) ,box((x,y,z-2.6),(.10,2,2.2),.06),.05),(206,232,220),"metal",cell=.07);s.add(nd,"knife_grip_%d"%(k>0),limb((x,y,z+.55),(x,y,z-.75),.15,.15),(60,46,56),"leather",cell=.07);s.add(nd,"knife_guard_%d"%(k>0),union([ball((x,y,z-.85),(.20,.46,.16)),ball((x,y,z+.62),.21)],0),GOLD,"metal",cell=.06)
    return s
@fig
def chang_e():
    s=Person("chang_e",(246,208,186),bulk=.80,slim=1,soft=1.,hips=.78,fist=.88);s.trim="wave";W=(246,246,255);B=(110,138,226);BL=(176,200,250);LI=(214,176,240);n,S,P=s.neck,s.sho,s.pel;H=(36,30,50)
    s.arms();s.legs(boot=W,high=.7,hide=3.0);s.chest(W,"cloth",waist=.86)
    skirt(s,"gown",BL,(92,112,214),.75,(2.35,1.22),(2.05,.96),(12,.16),hem_col=W,hem_tall=.3,cell=.14);s.add("body","bodice",both(grow(s.trunk,.09),slab(P,S-1.0),.1),B,"cloth",to=BL)
    s.add("body","lapels",both(both(grow(s.trunk,.12),Sh(lambda p:np.abs(np.abs(p[:,0])-(p[:,1]-(S-1.9))*.52)-.17,(-3,S-2.1,-3),(3,S+.8,3)),.05),slab(S-1.75,S+.7),.05),B,"cloth",cell=.085);s.add("body","sash",band(s.trunk,P+.25,P+1.05,.14),LI,"cloth");s.add("body","sash_knot",union([ball((0,P+.65,-1.0),(.28,.24,.16)),curve([(-.05,P+.6,-1.02),(-.25,P-.8,-1.5),(-.2,P-2.4,-1.85)],[.13,.19,.12]),curve([(.05,P+.6,-1.02),(.22,P-.6,-1.48),(.35,P-1.8,-1.75)],[.13,.18,.10])],.06),(236,92,120),"cloth",cell=.075)
    # wide moon sleeves
    X=s.sx;s.both("arm_%s","sleeve",cut(union([band(s.upper,S-1.9,S+.9,.10),curve([(X+.18,s.elb+.3,.1),(X+.25,s.wri+1.0,-.02),(X+.30,s.wri-.15,.05)],[.50,.78,1.02])],.25),union([ball((X+.30,s.wri-.55,-.15),(.85,1.1,.85)),slab(-9,s.wri-.35)],.1),.1),W,"cloth",to=BL,fade=.6,cell=.1)
    s.both("arm_%s","sleeve_rim",ring((X+.30,s.wri-.27,.05),1.0,(.15,.2)),B,"cloth",cell=.07)
    s.head(brows=(1.7,.04,.02,.52),iris=(96,120,214),brow=(50,42,66),lip=(222,64,84),lash=(34,28,48),jaw=.84,eye=1.18,smile=.05,nose=.72)
    s.add("head","mark",union([ball((0,n+1.92,s.front(0,n+1.92)-.0),(.06,.14,.04)),pair(ball((.09,n+1.86,s.front(.09,n+1.86)),(.05,.09,.04),(0,0,-35)))],.02),(230,70,96),"gloss",cell=.025)
    M=dict(mid=(0,n+1.4,.1));hr=[scalp(s.cap(.12,.62),(0,n+2.7,-.5))]   # sleek and straight, two long locks before the ears
    hr+=strands([(.04,n+2.66,-.70),(.62,n+2.26,-1.10),(1.08,n+1.55,-.86),(1.13,n+.7,-.62),(1.04,n-.2,-.62),(1.0,n-1.0,-.62)],.23,**M)+strands([(.04,n+2.78,-.3),(.88,n+2.38,-.55),(1.24,n+1.4,-.30),(1.20,n+.3,.05),(1.16,n-1.0,.45),(1.0,n-2.2,.8)],.32,**M)
    hr+=strands([(.04,n+2.76,.2),(.86,n+2.3,.55),(1.12,n+1.0,.90),(1.02,n-.7,1.12),(.92,n-2.4,1.30),(.66,n-3.7,1.5)],.42,**M)+[strand([(0,n+2.6,.75),(0,n+1.8,1.25),(0,n+.3,1.45),(0,n-1.6,1.50),(0,n-4.1,1.70)],.50,**M)]
    s.add("head","hair",hairdo(hr),H,"hair",to=(58,52,88));s.add("head","loops",union([pair(ring((.72,n+3.25,.18),.52,.17,(90,0,-24))),ball((0,n+2.95,.2),(.46,.40,.44))],.15),H,"hair",cell=.085)
    s.add("head","comb",union([spin(cut(disc((0,n+2.95,-.55),.62,.12,.06,(90,0,0)),disc((0,n+3.28,-.55),.52,.3,.05,(90,0,0)),.05),(0,0,-.55),1),ball((0,n+2.55,-.82),(.16,.16,.12))],.05),GOLD,"metal",cell=.06);s.add("head","pins",pair(union([limb((1.0,n+2.55,-.1),(1.75,n+2.85,-.1),.05,.05),ball((1.78,n+2.87,-.1),.15)],0)),GOLD,"metal",cell=.05)
    s.add("head","moon_ring",ring((0,n+2.0,1.25),2.25,.10,(90,0,0)),(255,236,170),"glow",cell=.09)
    # the jade rabbit on her shoulder
    c=A(-1.55,S+.55,.10);s.add("body","rabbit",union([ball(c,(.40,.38,.50)),ball(c+A(-.02,.42,-.38),(.31,.30,.33)),limb(c+A(-.12,.66,-.32),c+A(-.20,1.30,-.10),.10,.08),limb(c+A(.10,.66,-.32),c+A(.14,1.30,-.10),.10,.08),ball(c+A(0,.02,.52),.16)],.12),W,"hair",cell=.07);s.add("body","rabbit_eyes",union([ball(c+A(q*.21-.02,.50,-.60),.06) for q in(1,-1)],0),(214,60,90),"gloss",cell=.03)
    s.at["ribbon"]=A(0,S+.2,1.2);rb=[curve([(q*1.35,S-1.6,-.9),(q*2.4,S-1.0,.1),(q*2.35,S+1.6,1.3),(q*1.0,S+3.1,1.9),(0,S+3.5,2.0)],[.10,.26,.28,.26,.24]) for q in(1,-1)]+[curve([(q*2.4,S-1.0,.1),(q*2.9,P,.4),(q*2.7,P-2.6,.6),(q*3.2,P-4.4,.3)],[.24,.28,.24,.05]) for q in(1,-1)]
    s.add("ribbon","ribbon",union(rb,.05),LI,"cloth",to=(236,190,232),cell=.1)
    s.grip();x,y,z=s.at["weapon"];C=A(x,y,z-1.0)
    moon=[(math.cos(a)*2.55,math.sin(a)*2.55) for a in np.linspace(-1.95,1.95,9)];s.add("weapon","moon",Sh((lambda u:lambda p:u((p-A(x,0,0))*A(2.4,1,1)+A(x,0,0))/1.8)(curve([(x,y+b,z-.2-a+.0) for a,b in moon],[.03,.32,.50,.62,.66,.62,.50,.32,.03])),(x-.4,y-3.4,z-3.9),(x+.4,y+3.4,z+2)),(236,244,255),"metal",cell=.085)
    s.add("weapon","grip",limb((x,y,z+.5),(x,y,z-2.0),.14,.16),(120,140,226),"leather",cell=.075);s.add("weapon","moon_gem",ball((x,y,z-2.65),(.30,.36,.36)),(140,196,255),"glow",cell=.07);return s
@fig
def ah_puch():
    B=(238,230,208);BD=(186,172,160);s=Person("ah_puch",B,bulk=.80,hips=.86,shoulder=1.85,fist=.95);s.trim="fret";GR=(120,220,80);TE=(44,150,120);n,S,P=s.neck,s.sho,s.pel
    # bones for limbs: slim shafts, big knuckled ends
    k=s.k;x=s.sx;s.upper=union([limb((x+.05,S-.1,0),(x+.2,s.elb,.12),.24,.22),ball((x+.04,S-.05,0),.42),ball((x+.2,s.elb,.12),.33)],.22);s.lower=union([limb((x+.2,s.elb,.12),(x+.28,s.wri,-.42),.21,.18),ball((x+.28,s.wri,-.42),.27)],.2)
    s.both("arm_%s","arm",union([s.upper,s.lower],.1),B,"stone",to=BD,cell=.09);s.hands(B,"stone",1.05)
    h=s.hx;s.thigh=union([limb((h,s.hipy,0),(h*1.02,s.knee,-.05),.32,.26),ball((h*1.02,s.knee,-.05),.40)],.2);s.calf=union([limb((h*1.02,s.knee,-.05),(h*1.05,.6,.08),.25,.21),ball((h*1.05,.6,.08),.30)],.2)
    s.both("leg_%s","thigh",s.thigh,B,"stone",cell=.09);s.both("shin_%s","shin",s.calf,B,"stone",cell=.09);X=h*1.05;s.both("shin_%s","foot",cut(union([ball((X,.35,.25),(.34,.34,.36))]+[limb((X+d,.30,-.1),(X+d*1.6,.18,-.95),.17,.14) for d in(-.2,0,.2)],.12),slab(-9,.02),.04),B,"stone",cell=.08);s.both("shin_%s","anklet",ring((X,1.05,.08),.36,.12),GOLD,"metal",cell=.07);s.both("arm_%s","wristlet",ring((x+.27,s.wri+.32,-.36),.32,.11,(-14,0,0)),GOLD,"metal",cell=.07)
    s.trunk=union([ball((0,S-1.1,.0),(1.35,1.25,.85)),limb((0,P,0),(0,S-1,0),.6,.7),ball((0,P+.2,0),(1.05,.6,.72))],.5)
    s.add("body","spine",union([ball((0,P+.3+.42*i,.28),(.26,.24,.26)) for i in range(9)],.12),B,"stone",cell=.085);s.add("body","heart",union([pair(ball((.20,S-1.45,-.18),(.32,.34,.28)),.15),ball((0,S-1.75,-.2),(.28,.40,.26))],.2),GR,"glow",cell=.075)
    rb=[]
    for i in range(4):
        y=S-.55-.50*i;w=1.22-.12*i-(.1 if i==0 else 0);rb.append(pair(curve([(.12,y+.12,.42),(w*.85,y+.10,.42),(w,y-.05,-.15),(w*.72,y-.22,-.70),(.12,y-.26,-.84)],[.13,.15,.15,.15,.12],5)))
    s.add("body","ribs",union(rb+[limb((0,S-.6,-.80),(0,S-2.2,-.78),.15,.11)],.05),B,"stone",to=BD,cell=.085);s.add("body","clavicle",pair(curve([(.05,S-.15,-.55),(.9,S+.12,-.35),(1.6,S+.02,0)],[.14,.14,.20])),B,"stone",cell=.08);s.add("body","pelvis",union([ball((0,P+.15,0),(1.0,.48,.66)),pair(ball((.66,P+.40,.05),(.42,.42,.32)))],.25),B,"stone",cell=.1)
    s.add("body","neck",union([ball((0,S+.05+.32*i,.1),(.24,.20,.24)) for i in range(4)],.1),B,"stone",cell=.075)
    belt(s,GOLD,out=.12);skirt(s,"skirt",TE,(24,86,80),4.2,(1.85,1.22),(1.5,.92),(9,.12),hem_tall=.3);s.add("body","flap",curve([(0,P+.1,-1.12),(0,P-1.7,-1.55),(0,P-3.7,-1.75)],[.42,.50,.12]),(150,190,80),"cloth",to=(88,130,60),cell=.1)
    fc=[curve([(xx*.8,S+.2,.55),(xx*1.1,S-1.8,1.25),(xx*1.25,P-.6,1.5)],[.35,.52,.12]) for xx in(-1.5,-.9,-.3,.3,.9,1.5)];hang(s,union(fc,.14),(104,78,70),(62,46,52),cell=.13);s.add("body","cloak_collar",union([ball((math.sin(a)*1.45,S+.18,-math.cos(a)*.95+.15),(.40,.28,.40)) for a in np.linspace(1.0,2*math.pi-1.0,10)],.12),(130,98,82),"cloth",cell=.1)
    # the skull
    sk=union([ball((0,n+1.55,.12),(1.24,1.20,1.24)),ball((0,n+.88,-.55),(.72,.52,.62)),pair(ball((.78,n+1.02,-.62),(.30,.22,.34)))],.32);sock=pair(ball((.46,n+1.34,-1.12),(.36,.36,.42)),0);sk=cut(cut(sk,sock,.12),pair(ball((.09,n+.98,-1.22),(.09,.16,.24),(0,0,14))),.06)
    s.add("head","head",sk,B,"stone",to=BD,cell=.085);s.face=s.skull=sk;s.eye=n+1.34;s.add("head","sockets",pair(ball((.46,n+1.34,-.78),(.33,.33,.22))),(40,34,48),"stone",cell=.07);s.add("head","eyes",pair(ball((.45,n+1.36,-.98),(.17,.17,.12))),GR,"glow",cell=.045)
    s.add("head","jaw",union([curve([(.72,n+.85,-.05),(.60,n+.30,-.55),(0,n+.18,-1.0),(-.60,n+.30,-.55),(-.72,n+.85,-.05)],[.15,.18,.24,.18,.15])],0),B,"stone",cell=.08);s.add("head","teeth",union([box((d,n+.55+q*.10,-1.12+.45*d*d),(.075,.12,.07),.04) for d in(-.42,-.25,-.08,.08,.25,.42) for q in(1,-1)],0),(255,250,232),"gloss",cell=.045)
    s.add("head","headdress",ring((0,n+2.12,.12),1.24,(.20,.28),(-6,0,0)),TE,"gloss",cell=.1);s.add("head","owl_eyes",pair(ring((.40,n+2.38,-1.24),.26,.10,(80,-14,0))),GOLD,"metal",cell=.06);s.add("head","owl_pupils",pair(ball((.40,n+2.38,-1.22),(.18,.18,.10))),(40,34,48),"gloss",cell=.05);s.add("head","owl_beak",ball((0,n+2.16,-1.42),(.13,.24,.16)),GOLD,"metal",cell=.05)
    for i in range(7):a=(i-3)*.40;d=A(math.sin(a),math.cos(a),0);b=A(0,n+2.1,.42+.06*(i%2));l=2.7-.2*abs(i-3);s.add("head","plume_%d"%i,spin(curve([b+d*.6,b+d*l*.6,b+d*l+A(0,0,.55)],[.18,.38,.07]),b,2.2),[(120,90,78),(86,64,64)][i%2],"cloth",to=(224,206,170),fade=.3,cell=.09)
    pouch(s,66,(96,72,62),.95,clasp=(236,226,204))
    s.grip();x,y,z=shaft(s,4.4,7.4,.13,(96,68,58));c=A(x,y+8.3,z);s.add("weapon","staff_skull",cut(union([ball(c,(.72,.70,.70)),box(c+A(0,-.55,-.18),(.38,.26,.36),.12)],.2),union([ball(c+A(q*.27,-.02,-.62),(.19,.21,.3)) for q in(1,-1)],0),.07),B,"stone",cell=.075);s.add("weapon","staff_eyes",union([ball(c+A(q*.27,-.02,-.40),.15) for q in(1,-1)],0),GR,"glow",cell=.055)
    s.add("weapon","staff_bar",curve([(x-1.35,y+6.9,z),(x-.7,y+7.35,z),(x,y+7.4,z),(x+.7,y+7.35,z),(x+1.35,y+6.9,z)],[.09,.12,.14,.12,.09]),(96,68,58),"wood",cell=.07);s.add("weapon","bells",union([union([tube((x+q*1.35,y+6.25,z),(-.38,0,.36),(.42,.30,.10),(.42,.30,.10),.05),ball((x+q*1.35,y+5.85,z),.11)],0) for q in(1,-1)],0),GOLD,"metal",cell=.06);return s
@fig
def charon():
    s=Person("charon",(158,178,186),bulk=.92,slim=0.4,hips=.8,shoulder=1.9,fist=1.05,tall=.95);s.trim="wave";K=(62,68,104);KD=(34,36,62);GL=(120,240,230);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.chest(K,"cloth");skirt(s,"robe",K,KD,1.4,(2.3,1.35),(1.95,1.08),(11,.17),hem_col=None,cell=.14)
    X=s.sx;s.both("arm_%s","sleeve",cut(union([band(s.upper,S-2.2,S+.9,.12),curve([(X+.18,s.elb+.3,.1),(X+.25,s.wri+1.1,-.02),(X+.30,s.wri+.1,-.05)],[.50,.68,.88])],.25),union([ball((X+.30,s.wri-.35,-.2),(.72,1.0,.72)),slab(-9,s.wri-.1)],.1),.1),K,"cloth",to=KD,cell=.1)
    s.add("body","belt",band(s.trunk,P+.15,P+.5,.16),(130,92,58),"leather");s.add("body","coins",union([disc((dx,S-1.35-dy,s.front(dx,S-1.35-dy,s.trunk)-.12),.30,.07,.05,(80,0,0)) for dx,dy in((-.85,.0),(-.45,.42),(0,.58),(.45,.42),(.85,.0))],0),GOLD,"metal",cell=.06)
    cape(s,K,KD,1.7,.95)
    s.legs(hide=.01) if 0 else None
    pouch(s,52,(92,74,86),1.05,clasp=(120,220,220))
    s.head(brows=(1.7,.03,-.16,1.12),iris=None,white=GL,glow=True,brow=(210,220,230),jaw=.9,smile=-.06,nose=1.35,age=1,ears=False)
    BD=(222,230,240);s.add("head","moustache",pair(lock([(.02,n+.80,-1.27),(.36,n+.73,-1.22),(.62,n+.42,-1.02)],.12,.04)),BD,"hair",cell=.05);s.add("head","beard",whiskers(n,ball((0,n+.30,-.74),(.66,.44,.46)),2.7,.06,.40,.27,(.30,.10,.45),.625),BD,"hair",to=(150,170,190),cell=.075)
    ho=union([ball((0,n+1.5,.32),(1.62,1.66,1.62)),lock([(0,n+2.2,.9),(0,n+2.75,1.6),(0,n+2.3,2.3)],.9,.1),limb((0,n+.3,.5),(0,n-.3,.55),1.35,1.45)],.5);ho=cut(ho,union([ball((0,n+1.25,-1.15),(1.08,1.42,1.65)),ball((0,n+1.2,.0),(1.22,1.38,1.25))],.3),.18);s.add("head","hood",ho,K,"cloth",to=KD,cell=.12)
    # his boat, which he rides everywhere
    bo=A(0,1.3,0);hull=union([Sh((lambda p:((np.sqrt((p[:,0]/np.maximum(2.15*np.sqrt(np.maximum(1-(p[:,2]/5.9)**2,.02)),.3))**2+((p[:,1]-2.5)/2.3)**2)-1)*1.6)),(-2.4,.05,-6.0),(2.4,2.5,6.0))],0)
    hull=both(both(hull,slab(.12,2.3),.12),Sh(lambda p:np.abs(p[:,2])-5.6,(-9,-9,-5.7),(9,9,5.7)),.15);hl=cut(hull,both(grow(hull,-.28),slab(.9,9),.1),.06) if 0 else hull
    s.at["boat"]=A(0,.56,0);s.add("boat","boat",cut(hl,ball((0,2.9,0),(1.65,1.35,4.9)),.15),(134,90,60),"wood",to=(84,54,46),cell=.16);rimc=[(math.sin(a)*2.12*(1 if abs(math.cos(a))<.95 else .6),2.32+.35*abs(math.cos(a))**4,-math.cos(a)*5.55) for a in np.linspace(0,2*math.pi,17)]
    s.add("boat","rim",curve(rimc,[.19]*17,4),(164,114,74),"wood",cell=.13);s.add("boat","prow",curve([(0,1.5,-5.2),(0,3.4,-6.3),(0,5.4,-6.5),(0,6.6,-5.7),(0,6.5,-5.0)],[.34,.30,.24,.20,.14]),(134,90,60),"wood",cell=.12);s.add("boat","stern",curve([(0,1.5,5.2),(0,3.0,6.1),(0,4.3,6.0)],[.34,.28,.14]),(134,90,60),"wood",cell=.12)
    s.add("boat","lantern_cage",union([ring((0,5.95,-5.0),.42,.07),ring((0,4.95,-5.0),.42,.09),limb((0,6.5,-5.0),(0,6.0,-5.0),.05,.05)]+[limb((math.sin(a)*.42,4.95,-5+math.cos(a)*.42),(math.sin(a)*.42,5.95,-5+math.cos(a)*.42),.05,.05) for a in np.arange(4)*math.pi/2],.02),GOLD,"metal",cell=.06);s.add("boat","lantern",ball((0,5.42,-5.0),(.33,.42,.33)),GL,"glow",cell=.075)
    s.grip();x,y,z=shaft(s,4.6,6.2,.16,(134,90,60),name="oar",grips=GOLD);s.add("weapon","blade",box((x,y-5.6,z),(.70,1.35,.12),.11),(164,114,74),"wood",cell=.09);s.add("weapon","oar_crook",union([curve([(x,y+6.1,z),(x,y+7.1,z-.1),(x,y+7.5,z-.7),(x,y+7.,z-1.25)],[.16,.17,.15,.1]),ring((x,y+6.75,z-1.25),.34,.06),ring((x,y+5.75,z-1.25),.34,.08)]+[limb((x+math.sin(a)*.34,y+5.75,z-1.25+math.cos(a)*.34),(x+math.sin(a)*.34,y+6.75,z-1.25+math.cos(a)*.34),.045,.045) for a in np.arange(4)*math.pi/2],.03),GOLD,"metal",cell=.06);s.add("weapon","oar_light",ball((x,y+6.2,z-1.25),(.28,.4,.28)),GL,"glow",cell=.06)
    s.J["nodes"]=s.J["nodes"];return s
@fig
def xochipilli():
    s=Person("xochipilli",(190,112,78),bulk=1.0,slim=0.55,soft=.2,hips=.88,fist=1.);s.trim="fret";MG=(226,62,142);OR=(252,164,52);T2=(40,186,170);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=(236,120,84),high=1.1,hide=5.0);s.chest(s.skin,"skin");collar(s,(OR,MG,T2,OR),1.66,.24,.66,.84)
    s.add("body","flower_heart",flower((0,S-1.55,-1.12),.42,None,6),MG,"cloth",cell=.055);s.add("body","flower_core",ball((0,S-1.55,-1.2),.13),OR,"gloss",cell=.045)
    skirt(s,"skirt",T2,(24,120,130),4.7,(2.0,1.4),(1.7,1.08),(8,.10),hem_col=None);pet=[]
    base=grow(tube((0,P-1.0,0),(-1.55,0,1.4),(1.95,1.68,1.38),(1.66,1.36,1.06),.1),.12)
    for i in range(8):a=math.radians(45*i+22);d=A(math.sin(a),0,-math.cos(a));pet.append(both(curve([A(0,P+.3,0)+d*1.1,A(0,P-.9,0)+d*1.65,A(0,P-2.3,0)+d*1.9],[.42,.62,.08]),shell(base,.1,.1),.06))
    s.add("body","petals_a",union(pet[::2],0),MG,"cloth",to=OR,fade=.45,cell=.09);s.add("body","petals_b",union(pet[1::2],0),OR,"cloth",to=(240,96,70),fade=.45,cell=.09);belt(s,GOLD,out=.24)
    s.add("body","flap",curve([(0,P+.1,-1.45),(0,P-1.7,-1.85),(0,P-3.9,-1.95)],[.36,.44,.10]),(250,206,90),"cloth",to=OR,cell=.1)
    fc=[curve([(xx*.8,S+.15,.7),(xx*1.05,S-1.8,1.35),(xx*1.2,P-1.4+.25*abs(xx),1.75)],[.35,.52,.12]) for xx in(-1.45,-.87,-.29,.29,.87,1.45)]
    for i,f in enumerate(fc):hang(s,f,[MG,OR,T2][min(i,5-i)],(190,40,120) if min(i,5-i)==0 else None,name="cloak_%d"%i,cell=.12)
    s.both("arm_%s","cuff",both(grow(s.lower,.14),slab(s.wri+.05,s.wri+.95),.08),OR,"cloth");s.both("arm_%s","cuff_rim",band(s.lower,s.wri+.9,s.wri+1.1,.20),T2,"gloss",cell=.08);s.both("arm_%s","armlet",band(s.upper,S-1.55,S-1.2,.09),GOLD,"metal",cell=.085);s.both("shin_%s","anklet",union([ball((s.hx*1.04+math.sin(a)*.44,1.35,math.cos(a)*.44+.08),.15) for a in np.arange(8)*math.pi/4],.03),OR,"cloth",cell=.07)
    gourd(s,74,(232,150,60),(48,190,180))
    s.head(brows=(1.3,.11,-.13,1.),young=.45,iris=(52,176,160),brow=(48,30,34),lip=(196,72,76),jaw=.98,eye=1.12,smile=.13,nose=1.05)
    s.add("head","cheek_paint",pair(union([ball((.74,n+1.0-.16*i,s.front(.70,n+1.0-.16*i)+.03),(.17,.045,.06),(0,-30,0)) for i in range(2)],0)),OR,"cloth",cell=.035)
    s.add("head","hair",union([s.cap(.14,.55),pair(limb((1.08,n+1.4,.1),(1.05,n+.4,.05),.30,.24)),ball((0,n+.8,.85),(.85,.85,.45))],.2),(44,32,42),"hair");s.add("head","ear_spools",pair(disc((1.36,n+.95,-.10),.30,.10,.08,(0,0,90))),T2,"gloss",cell=.06)
    s.add("head","band",ring((0,n+2.08,.10),1.24,(.14,.20),(5,0,0)),GOLD,"metal",cell=.09);s.add("head","brow_flower",flower((0,n+2.25,-1.42),.44,(8,0,0),6),MG,"cloth",cell=.055);s.add("head","brow_core",ball((0,n+2.25,-1.50),.13),OR,"gloss",cell=.045)
    for i in range(9):a=(i-4)*.38;d=A(math.sin(a),math.cos(a),0);b=A(0,n+2.0,.42+.07*(i%2));l=3.0-.18*abs(i-4);s.add("head","plume_%d"%i,spin(curve([b+d*.7,b+d*l*.62+A(0,0,.1),b+d*l+A(0,-.05,.6)],[.18,.38,.08]),b,2.2),[MG,OR,T2][i%3],"cloth",to=GOLD,fade=.25,cell=.09)
    s.grip();x,y,z=shaft(s,4.0,5.2,.14,(140,88,58));c=A(x,y+6.5,z);h=union([ball(c+A(-.48,.36,0),(.66,.66,.42)),ball(c+A(.48,.36,0),(.66,.66,.42)),limb(c+A(0,-.1,0),c+A(0,-1.15,0),.55,.10)],.35);s.add("weapon","heart",h,(238,70,90),"gloss",cell=.08);s.add("weapon","heart_ring",ring((x,y+5.25,z),.24,.11),GOLD,"metal",cell=.06)
    s.add("weapon","heart_plume",union([curve([c+A(0,.6,.1),c+A(d*.6,1.8,.15),c+A(d*1.5,2.7,.3)],[.14,.28,.05]) for d in(-.6,0,.6)],.04),T2,"cloth",to=OR,cell=.08);s.add("weapon","ribbon",curve([(x,y+5.1,z),(x+.55,y+4.2,z+.25),(x+.3,y+3.1,z+.35),(x+.8,y+2.2,z+.3)],[.10,.18,.17,.05]),MG,"cloth",cell=.08);return s
@fig
def khepri():
    s=Person("khepri",(178,112,74),bulk=1.02,slim=0.35,hips=.86,fist=1.);s.trim="lotus";T=(30,122,140);TD=(18,70,96);BL=(44,84,190);W=(248,242,230);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=GOLD,kind="metal",high=1.0,hide=5.0);s.chest(s.skin,"skin");collar(s,(GOLD,BL,TQ,GOLD),1.64,.24,.66,.84)
    s.add("body","corselet",both(grow(s.trunk,.10),slab(P+.4,S-1.7),.1),GOLD,"metal");belt(s,GOLD,out=.22);skirt(s,"kilt",W,(214,204,206),4.0,(2.0,1.34),(1.65,1.04),(14,.08),hem_tall=.28);s.add("body","flap",curve([(0,P+.1,-1.25),(0,P-1.4,-1.62),(0,P-3.2,-1.8)],[.36,.42,.36]),BL,"cloth",cell=.1);s.add("body","flap_hem",ball((0,P-3.4,-1.82),(.34,.22,.28)),TQ,"gloss",cell=.07)
    bracers(s,GOLD,y1=1.1);s.both("arm_%s","armlet",band(s.upper,S-1.55,S-1.2,.09),TQ,"gloss",cell=.085)
    # a scarab for a head: smooth shell above, a gentle face below
    pouch(s,68,(44,84,150),.85)
    s.head(brows=(1.3,.05,.06,1.),iris=(255,196,80),white=(50,40,58),brow=(40,30,44),jaw=.98,smile=.07,nose=.95,eye=1.22,ears=False)
    sh=union([ball((0,n+1.85,.22),(1.62,1.34,1.52)),limb((0,n+1.2,.45),(0,n+.3,.5),1.2,1.0)],.4);sh=cut(sh,union([box((0,n+.75,-1.4),(1.02,1.18,1.45),.5)],0),.2);sh=cut(sh,limb((0,n+3.6,-1.6),(0,n+3.4,2.2),.42,.42),.1)
    s.add("head","shell",sh,T,"gloss",to=TD,cell=.1);s.add("head","shell_rim",curve([(-1.28,n+.75,-.55),(-1.22,n+1.75,-1.02),(-.6,n+2.12,-1.28),(0,n+2.16,-1.38),(.6,n+2.12,-1.28),(1.22,n+1.75,-1.02),(1.28,n+.75,-.55)],[.08,.13,.14,.16,.14,.13,.08]),GOLD,"metal",cell=.07)
    s.add("head","feelers",pair(curve([(.62,n+2.5,-1.15),(1.15,n+3.2,-1.55),(1.85,n+3.55,-1.35),(2.15,n+3.3,-1.1)],[.14,.12,.10,.17])),T,"gloss",cell=.065)
    s.add("head","sun",ball((0,n+4.35,.25),(.98,.98,.34)),(255,204,90),"glow",cell=.1);s.add("head","sun_ring",ring((0,n+4.35,.25),1.02,.15,(90,0,0)),GOLD,"metal",cell=.08);s.add("head","sun_arms",pair(curve([(.72,n+2.75,.1),(1.45,n+3.4,.2),(1.42,n+4.4,.25),(1.12,n+4.9,.25)],[.19,.17,.14,.05])),T,"gloss",cell=.075)
    for k,g in((1,"right"),(-1,"left")):
        o=A(k*.42,S-.2,1.15);s.at["wing_"+g]=o;s.add("wing_"+g,"case_"+g,cut(ball(o+A(k*.62,-2.9,.55),(1.05,3.3,.62),(6,0,k*7)),limb(o+A(k*.75,0,1.2),o+A(k*.9,-6,1.35),.10,.10),.12),T,"gloss",to=TD,cell=.12);s.add("wing_"+g,"case_rim_"+g,curve([o+A(k*.1,-.1,.3),o+A(k*1.25,-1.4,.62),o+A(k*1.72,-3.4,.75),o+A(k*1.2,-5.6,.9)],[.14,.13,.12,.05]),GOLD,"metal",cell=.075)
        s.add("wing_"+g,"glass_"+g,spin(ball(o+A(k*.95,-3.6,.08),(1.15,3.4,.16),(4,0,k*12)),o,1),(170,236,240),"gloss",cell=.12)
    s.grip();x,y,z=shaft(s,4.0,5.3,.15,(120,72,50));c=A(x,y+6.9,z);s.add("weapon","dawn",ball(c,1.02),(255,196,80),"glow",cell=.1);s.add("weapon","cradle",union([curve([(x+q*.1,y+5.3,z),(x+q*1.05,y+5.75,z),(x+q*1.42,y+6.9,z),(x+q*1.1,y+7.9,z)],[.18,.18,.15,.04]) for q in(1,-1)]+[ring(c,1.10,.09,(0,0,18))],.05),GOLD,"metal",cell=.075);return s
