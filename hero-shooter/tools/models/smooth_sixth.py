"""Medusa, Poseidon, Thelxi the Siren, Pythia"""
from smooth import *
from smooth_fourth import panel,plumes
from smooth_fifth import thin
RED=(206,48,46);REDD=(132,28,42);TQ=(48,190,200)
step=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1))
def scales(size=.34,dark=.80,belly=None,where=None):   # small overlapping scales, painted; belly: a paler colour where the part faces down or forward
    def paint(p,n,c):
        q=p/size;a=q[:,0]*.9+q[:,2]*.6;b=q[:,1]+q[:,2]*.45;row=np.floor(b);u=(a+.5*np.mod(row,2))%1-.5;v=b%1;k=step(.10,.0,np.abs(np.hypot(u*1.1,v-.95)-.62)-.02)
        c=c*(1-(1-dark)*k)[:,None]*(1+.06*np.sin(row*7.3+np.floor(a+.5*np.mod(row,2))*3.1))[:,None]
        if belly is not None:w=where(p,n);bar=.86+.14*step(.10,.22,np.abs((p[:,1]*1.6+p[:,0]*.4+p[:,2]*.9)%1-.5));c=c+(A(*belly)*bar[:,None]-c)*w[:,None]
        return c
    return paint
def fin(o,tips,w=.16,web=.5,k=1.6):   # a fan of spines with skin between them
    o=A(*o);T=[A(*t) for t in tips];P=[limb(o,o+t,w,.05) for t in T]+[limb(o+(a*u+b*(1-u))*.12,o+(a*u+b*(1-u))*(.90-.10*(u==.5)),.09,.16*length(a-b)+.02) for a,b in zip(T,T[1:]) for u in(.25,.5,.75)];return thin(union(P,web),o[2],k)
@fig
def medusa():
    SK=(150,184,112);s=Person("medusa",SK,bulk=.88,soft=1.,slim=.8,hips=.82,fist=.92,tall=.97);[s.new.pop("shin_"+g) for g in("right","left")];s.trim="key";n,S,P=s.neck,s.sho,s.pel;V=(112,66,158);VD=(62,38,98);SC=(84,146,72);SCD=(48,100,66);BE=(222,214,150)
    s.arms();s.chest(V,"cloth",waist=.84);s.add("body","collar_skin",both(grow(s.trunk,.03),half((0,-1,.32),-(S-.46)),.1),SK,"skin");s.add("body","neckline",both(both(grow(s.trunk,.08),half((0,-1,.32),-(S-.64)),.05),half((0,1,-.32),S-.44),.05),GOLD,"cloth",cell=.07)
    s.add("body","strap",pair(curve([(.95,S-.62,-.78),(1.12,S+.02,-.35),(1.05,S+.02,.45),(.8,S-.7,.95)],[.14,.15,.15,.13])),V,"cloth",cell=.07);s.add("body","pins",pair(ball((1.12,S+.08,-.32),(.21,.21,.21))),GOLD,"metal",cell=.05)
    s.add("body","cord",union([both(shell(s.trunk,.09,.02),Sh(lambda p,m=m:np.abs(p[:,1]-(S-2.05)-m*p[:,0])/math.sqrt(1+m*m)-.06,(-3,P,-3),(3,S,3)),.02) for m in(.55,-.55)],0),GOLD,"cloth",cell=.055)
    s.both("arm_%s","armlet",curve([(s.sx+.16+.40*math.cos(t),S-1.95+.13*t,.02+.40*math.sin(t)) for t in np.linspace(0,8.5,16)],[.05]+[.085]*13+[.10,.06],3),GOLD,"metal",cell=.05);bracers(s,GOLD,y1=.7)
    for q,g in((1,"right"),(-1,"left")):s.add("arm_"+g,"forearm_"+g,(lambda u:u if q>0 else mirror(u))(both(grow(s.lower,.03),slab(s.wri+.5,s.wri+2.3),.05)),SC,"skin",to=SCD,cell=.07,paint=scales(.26))
    # the hips become a snake
    belt(s,GOLD,out=.17);s.add("body","buckle",ball((0,P+.36,-1.16),(.28,.28,.14)),(110,220,160),"gloss",cell=.05)
    t=tube((0,P-1.05,0),(-1.45,0,1.4),(1.52,1.36,1.02),(1.44,1.26,.90),.09,wave=(11,.10));sk=both(t,Sh(lambda p:(P-1.0-1.6*np.abs(np.sin(np.arctan2(p[:,0],p[:,2])*2.5)))-p[:,1],t.lo,t.hi),.08);s.add("body","skirt",sk,V,"cloth",to=VD,cell=.09)
    s.add("body","hips",union([ball((0,P-.2,0),(1.12,.9,.94)),limb((0,P-.4,0),(0,P-2.6,.12),1.10,1.12)],.4),SC,"skin",cell=.10,paint=scales(.36,.80,BE,lambda p,m:step(.35,.7,-m[:,2])))
    s.at["coil"]=A(0,2.0,0);low=lambda p,m:np.where(p[:,1]>2.4,step(.45,.75,-m[:,2]),step(-.25,-.6,m[:,1]))
    s.add("coil","coil",curve([(0,P-2.2,.10),(0,P-3.8,.25),(-.35,2.55,.95),(-1.45,1.25,.55),(-1.35,.98,-.95),(.25,.95,-1.75),(1.62,.93,-.85),(1.55,.90,.75),(.55,.88,1.9),(0,.86,2.4)],[1.12,1.16,1.14,1.05,.98,.96,.93,.90,.87,.85]),SC,"skin",to=SCD,cell=.11,paint=scales(.36,.78,BE,low))
    s.at["tail"]=A(0,.86,2.3);s.at["tail_mid"]=A(1.2,.70,4.2);s.at["tail_tip"]=A(-.3,.42,6.4);un=lambda p,m:step(-.3,-.65,m[:,1])
    s.add("tail","tail_a",curve([(0,.86,2.2),(.5,.80,3.0),(1.2,.70,3.8),(1.2,.70,4.25)],[.85,.80,.72,.68]),SC,"skin",to=SCD,cell=.09,paint=scales(.32,.78,BE,un));s.add("tail_mid","tail_b",curve([(1.2,.70,4.15),(1.0,.6,5.0),(.2,.5,5.9),(-.3,.42,6.45)],[.68,.60,.48,.40]),SC,"skin",to=SCD,cell=.08,paint=scales(.28,.78,BE,un))
    s.add("tail_tip","tail_c",curve([(-.3,.42,6.35),(-.7,.35,7.1),(-.4,.30,7.9),(.35,.45,8.4)],[.40,.30,.19,.03]),SC,"skin",to=(180,196,96),cell=.065,paint=scales(.24,.78,BE,un))
    s.head(brows=(1.05,.15,.10,1.05),iris=(204,170,48),brow=(44,78,54),lip=(110,54,104),lash=(34,52,44),jaw=.86,eye=1.12,smile=.05,nose=.84)
    # her hair: snakes, a calm crown of them, each looking its own way
    cap_=s.cap(.12,.62);s.add("head","scalp",cap_,SC,"skin",to=SCD,cell=.07,paint=scales(.24));s.at["snakes"]=A(0,n+1.8,0);long,hd,eyes,tg=[],[],[],[]
    W=[((.30,2.62,-.85),(.55,3.15,-1.25),(.95,3.35,-1.55),(1.15,3.05,-2.0)),((.72,2.35,-.85),(1.35,2.55,-1.15),(1.75,2.15,-1.35),(1.85,1.75,-1.75)),((1.0,2.35,-.25),(1.75,2.85,-.35),(2.25,2.75,-.6),(2.55,3.05,-.95)),((1.15,1.75,-.2),(1.65,1.55,-.3),(1.75,.75,-.55),(1.45,.15,-1.05)),((1.1,1.5,.45),(1.85,1.45,.7),(2.25,.75,.7),(2.45,.55,.2)),((.95,.9,.85),(1.45,.4,1.1),(1.35,-.45,1.05),(1.75,-.95,.75)),((.55,2.75,.1),(.95,3.55,.15),(1.35,3.85,-.05),(1.35,4.0,-.55)),((.75,2.3,.95),(1.35,2.65,1.45),(1.8,2.25,1.75),(2.2,2.4,1.55)),((.35,1.2,1.25),(.55,.4,1.7),(.35,-.6,1.55),(.7,-1.3,1.75))]
    for i,w in enumerate(W):
        for q in(1,-1):
            pts=[A(q*x,n+y+(.12 if q<0 and i%2 else 0),z) for x,y,z in w];long.append(curve(pts,[.26,.25,.21,.17]));d=pts[3]-pts[2];d/=length(d);h=pts[3]+d*.16;u=np.cross(d,A(0,1,0));u/=length(u);v=np.cross(u,d)
            hd+=[limb(h-d*.10,h+d*.26,.235,.15),ball(h,(.26,.20,.26))];eyes+=[ball(h+u*k*.16+v*.12+d*.08,.055) for k in(1,-1)]
            if i%3==0:tg.append(limb(h+d*.36,h+d*.66-v*.04,.035,.025))
    s.add("snakes","snakes",union(long,.04),SC,"skin",to=(116,172,84),cell=.075,paint=scales(.20,.80));s.add("snakes","snake_heads",union(hd,.04),(128,184,88),"skin",cell=.06);s.add("snakes","snake_eyes",union(eyes,0),(250,214,84),"gloss",cell=.03);s.add("snakes","tongues",union(tg,0),(214,64,84),"skin",cell=.03)
    s.add("head","tiara",union([band(cap_,n+1.92,n+2.12,.06,(0,-.18),.04),thin(curve([(0,n+2.05,-1.33),(0,n+2.45,-1.36),(0,n+2.75,-1.28)],[.24,.20,.03]),-1.34,1.8)],.05),GOLD,"metal",cell=.05);s.add("head","tiara_gem",ball((0,n+2.28,-1.52),(.12,.17,.09)),(110,220,160),"gloss",cell=.035);return s
@fig
def poseidon():
    SK=(196,132,96);s=Person("poseidon",SK,bulk=1.46,tall=1.02,hips=.96,shoulder=2.45,fist=1.24);s.trim="wave";T=(44,146,160);TD=(26,84,118);N=(36,70,132);ND=(22,40,86);CO=(238,110,92);SE=(214,234,228);SED=(122,186,186);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=(150,112,74),high=1.0,hide=2.6,shin=False);s.chest(SK,"skin");belt(s,GOLD,out=.24);s.add("body","buckle",union([disc((0,P+.38,-1.62),.46,.11,.09,(90,0,0))]+[limb((0,P+.12,-1.72),(.36*math.sin(a),P+.12+.50*math.cos(a),-1.70),.07,.10) for a in(-.9,-.45,0,.45,.9)],.03),(250,226,200),"gloss",cell=.055)
    t=skirt(s,"robe",T,TD,1.8,(2.35,1.65),(1.98,1.28),(13,.14),hem_tall=.46,cell=.14);panel(s,t,.72,1.4,N,ND,((1.45,.4),))
    # a net of rope across the chest, with a shell to pin it
    s.add("body","sash",both(both(grow(s.trunk,.16),half((.85,1,0),S-.92),.06),half((-.85,-1,0),-(S-1.82)),.06),N,"cloth",to=ND,cell=.10,paint=lambda p,m,c:c+(A(*SED)-c)*(step(.10,.04,np.minimum(np.abs((p[:,0]*1.9+p[:,1]*1.1)%.9-.45),np.abs((p[:,1]*1.9-p[:,0]*1.1)%.9-.45)))*.55)[:,None])
    s.both("arm_%s","shell",both(union([ball((s.sx+.08,S-.02,0),(1.10,.98,1.06))]+[limb((s.sx-.30,S+.62,0),(s.sx+.08+1.08*math.cos(a)*.98,S-.42,1.05*math.sin(a)),.15,.24) for a in np.linspace(-1.9,1.9,8)],.05),slab(S-.55,S+3),.10),(232,186,164),"gloss",to=(214,120,104),cell=.08)
    bracers(s,GOLD,y1=1.4);s.both("arm_%s","fin",fin((s.sx+.62,s.wri+1.5,.10),[(.75,.75,0),(1.0,.25,0),(.95,-.30,0),(.55,-.72,0)],.10,.18),CO,"skin",to=(250,166,128),cell=.055)
    s.cape_trim=SE;emblem(s,[[(-.09,-.95),(.09,-.95),(.09,.9),(-.09,.9)],[(-.55,.72),(-.42,.92),(-.36,.24),(.36,.24),(.42,.92),(.55,.72),(.50,.04),(-.50,.04)]],y=6.5,size=1.4,ink=(170,232,226));cape(s,N,ND,1.4,1.10)
    s.head(brows=(2.4,.06,.02,1.12),iris=(60,186,196),brow=(176,208,206),jaw=1.14,wide=1.04,smile=.04,nose=1.25,age=1.3)
    bd=union([ball((0,n+.34,-.72),(.84,.64,.54)),pair(ball((.84,n+.72,-.40),(.34,.66,.46)),.1)],.2)
    s.add("head","beard",whiskers(n,bd,2.7,.24,.80,.36,(.35,.12,.45)),SE,"hair",to=SED,cell=.08);s.add("head","moustache",pair(lock([(.03,n+.85,-1.35),(.48,n+.78,-1.30),(.90,n+.45,-1.02),(1.15,n+.62,-.85)],.16,.04)),SE,"hair",cell=.055)
    M=dict(mid=(0,n+1.4,.1));hr=[scalp(s.cap(.14,.62),(0,n+2.6,-.6))]   # like surf
    hr+=strands([(.14,n+2.44,-1.02),(.66,n+2.70,-.75),(1.20,n+2.10,-.35),(1.12,n+1.3,-.30),(1.48,n+.6,-.15),(1.28,n-.1,-.10),(1.62,n-.6,-.15)],.33,**M)
    hr+=strands([(.10,n+2.64,-.8),(.56,n+2.88,-.05),(1.16,n+2.15,.50),(1.05,n+1.2,.72),(1.45,n+.3,.90),(1.15,n-.7,1.0),(1.55,n-1.35,1.1)],.42,**M)+strands([(.05,n+2.8,-.3),(.40,n+2.70,.62),(.70,n+1.7,1.15),(.40,n+.6,1.40),(.75,n-.5,1.40),(.45,n-1.6,1.55)],.46,**M)
    s.add("head","hair",hairdo(hr),SE,"hair",to=SED)
    cr=band(union(hr,.05),n+1.98,n+2.28,.07,(0,-.12),.05);s.add("head","crown",union([cr]+[limb((math.sin(a)*1.30,n+2.2-.10*math.cos(a)*-1,-math.cos(a)*1.34+.12),(math.sin(a)*1.52,n+3.05+.30*(abs(a)<.1),-math.cos(a)*1.52+.12),.17,.05) for a in np.arange(-3,4)*.62],.08),GOLD,"metal",cell=.065)
    s.add("head","crown_pearls",union([ball((math.sin(a)*1.54,n+3.12+.30*(abs(a)<.1),-math.cos(a)*1.54+.12),.12) for a in np.arange(-3,4)*.62],0),(252,240,232),"gloss",cell=.045)
    s.grip();x,y,z=shaft(s,5.0,7.6,.17,(204,150,72),"metal",grips=TQ);t=A(x,y+7.7,z)
    s.add("weapon","trident",union([limb(t,t+A(0,2.7,0),.20,.15)]+[curve([t+A(0,.1,0),t+A(q*.75,.25,0),t+A(q*1.05,1.0,0),t+A(q*.95,2.2,0)],[.17,.19,.17,.14]) for q in(1,-1)]+[both(ball(t+A(q*.95 if q else 0,2.45+.45*(q==0),0),(.27,.80,.14)),slab(y+9.6+.45*(q==0),99),.05) for q in(-1,0,1)],.08),GOLD,"metal",cell=.075);s.add("weapon","trident_gem",ball(t,(.36,.42,.36)),(120,236,240),"glow",to=(40,150,190),cell=.06);return s
@fig
def siren():
    SK=(140,206,204);s=Person("siren",SK,bulk=.82,soft=1.,slim=1.,hips=.80,fist=.90);s.trim="wave";CO=(240,114,106);COD=(190,64,96);T=(46,158,158);TD=(34,92,140);PE=(250,240,232);n,S,P=s.neck,s.sho,s.pel;H=(52,142,120);HD=(30,92,112)
    s.arms();s.legs(boot=(70,170,170),high=.75,hide=3.0);s.chest(CO,"cloth",waist=.84);s.add("body","collar_skin",both(grow(s.trunk,.03),half((0,-1,.30),-(S-.62)),.1),SK,"skin");s.add("body","neckline",both(both(grow(s.trunk,.08),half((0,-1,.30),-(S-.80)),.05),half((0,1,-.30),S-.60),.05),PE,"cloth",cell=.07)
    s.add("body","pearls",union([ball((x,y,s.front(x,y,grow(s.trunk,.05))-.02),.105) for x,y in[(math.sin(a)*.86,S-.02-.50*math.cos(a)) for a in np.linspace(-1.2,1.2,9)]],0),PE,"gloss",cell=.04)
    # a skirt that opens like a tail fin
    sk=tube((0,P-2.6,0),(-2.9,-1.3,2.9),(2.15,1.38,.96),(1.95,1.30,.88),.09,wave=(9,.075));s.add("body","skirt",sk,T,"cloth",to=TD,cell=.11,paint=lambda p,m,c:scales(.36,.80)(p,m,c)+(A(*CO)-c)*(step(2.35,1.65,p[:,1])*.85)[:,None])
    s.add("body","sash",band(s.trunk,P+.10,P+.46,.16),PE,"cloth");s.add("body","sash_shell",union([limb((.62,P+.12,-1.06),(.62+.36*math.sin(a),P+.12+.46*math.cos(a),-1.10),.07,.11) for a in(-1.,-.5,0,.5,1.)],.03),(252,206,176),"gloss",cell=.05)
    s.add("body","hip_fins",pair(fin((1.05,P-.1,.25),[(1.15,.15,0),(1.30,-.55,0),(1.05,-1.25,0),(.55,-1.75,0)],.12,.22)),CO,"skin",to=(252,176,140),cell=.06)
    s.both("arm_%s","fin",fin((s.sx+.42,s.wri+1.3,.05),[(.52,.62,0),(.75,.10,0),(.62,-.42,0)],.08,.16),CO,"skin",to=(252,176,140),cell=.05);s.both("arm_%s","bangle",union([band(s.lower,s.wri+h,s.wri+h+.15,.09) for h in(.1,.36)],0),PE,"gloss",cell=.05)
    for k,g in((1,"right"),(-1,"left")):   # two long fins at her back
        o=A(k*.45,S-.5,1.05);s.at["wing_"+g]=o;f=fin(o,[(k*1.3,2.5,.0),(k*2.5,1.9,0),(k*3.2,.75,0),(k*3.1,-.55,0),(k*2.2,-1.7,0),(k*1.0,-2.3,0)],.15,.34,1.7)
        def tone(p,m,c,o=o):r=np.hypot(p[:,0]-o[0],p[:,1]-o[1])/3.2;a=np.arctan2(p[:,1]-o[1],np.abs(p[:,0]-o[0]));c=A(*T)+(A(*CO)-A(*T))*step(.45,.85,r)[:,None];c=c+(A(70,110,190)-c)*(np.exp(-((r-.56)/.10)**2)*.8)[:,None];return c*(.88+.12*np.cos(a*26))[:,None]
        s.add("wing_"+g,"fin_"+g,f,CO,"skin",cell=.075,paint=tone)
    s.head(brows=(.95,.13,.0,1.),iris=(232,176,70),brow=HD,lip=(206,76,104),lash=(24,66,86),jaw=.86,eye=1.16,smile=.06,nose=.80,ears=False)
    s.add("head","ear_fins",pair(fin((.98,n+1.12,.12),[(.62,.72,0),(.98,.30,0),(.95,-.18,0),(.55,-.50,0)],.10,.18)),CO,"skin",to=(252,176,140),cell=.05)
    M=dict(mid=(0,n+1.4,.1));hr=[scalp(s.cap(.12,.62),(0,n+2.7,-.5))]   # long and wavy, falling to one side
    hr+=strands([(.16,n+2.64,-.66),(.76,n+2.30,-1.02),(1.10,n+1.62,-.82),(1.02,n+1.0,-.62)],.27,**M)
    for q,l in((1,1.),(-1,.72)):hr+=[strand([(q*.10,n+2.76,-.25),(q*.94,n+2.34,-.50),(q*1.28,n+1.40,-.30),(q*1.02,n+.55,-.30),(q*1.32,n-.4*l,-.55),(q*.98,n-1.4*l,-.72),(q*1.22,n-2.5*l,-.75)],.36,**M)]
    hr+=strands([(.08,n+2.80,.15),(1.0,n+2.25,.22),(1.26,n+1.1,.45),(.98,n-.2,.80),(1.36,n-1.5,.95),(.92,n-2.9,1.3)],.42,**M)+strands([(.06,n+2.72,.55),(.72,n+2.2,.98),(.92,n+.9,1.30),(.62,n-.7,1.38),(.98,n-2.1,1.45),(.50,n-3.6,1.7)],.46,**M)+[strand([(0,n+2.6,.75),(.10,n+1.9,1.25),(-.12,n+.5,1.44),(.15,n-1.1,1.50),(-.15,n-2.6,1.60),(.05,n-4.0,1.85)],.44,**M)]
    s.add("head","hair",hairdo(hr),H,"hair",to=HD,fade=.6);cf=Sh((lambda u:lambda p:u((p-A(0,0,0))*A(1.9,1,1))/1.5)(union([limb((0,n+2.45,.1),(0,n+2.45+1.25*math.cos(a),.1+1.25*math.sin(a)),.17,.06) for a in(-.75,-.25,.25,.75,1.25)]+[limb((0,n+2.5+.6*math.cos(a),.1+.6*math.sin(a)),(0,n+2.5+.85*math.cos(a),.1+.85*math.sin(a)),.12,.08) for a in(-.5,0,.5,1.)],.20)),A(-.5,n+2.,-1.5),A(.5,n+4.,1.8));s.add("head","crest",cf,CO,"skin",to=(252,176,140),cell=.05)
    s.add("head","star",thin(union([limb((.98,n+2.22,-1.14),(.98+.30*math.sin(a),n+2.22+.30*math.cos(a),-1.14),.11,.05) for a in np.arange(5)*math.tau/5],.04),-1.14,1.3),(255,206,96),"gloss",cell=.035)
    # a lyre made of a shell and two horns of coral
    s.grip(-1);x,y,z=s.at["weapon"];c=A(x,y+.1,z-.25)
    s.add("weapon","shell",thin(union([limb(c+A(0,-.75,0),c+A(.92*math.sin(a),-.75+1.05*math.cos(a)*.75,0),.16,.25) for a in np.linspace(-1.35,1.35,7)],.05),c[2],1.5),(252,214,190),"gloss",to=(240,150,128),cell=.065)
    s.add("weapon","horns",union([curve([c+A(q*.62,-.35,0),c+A(q*1.12,.55,0),c+A(q*.86,1.55,0),c+A(q*1.15,2.30,-.05)],[.17,.17,.14,.07]) for q in(1,-1)]+[limb(c+A(-1.0,1.72,0),c+A(1.0,1.72,0),.10,.10)],.05),GOLD,"metal",cell=.06);s.add("weapon","strings",union([limb(c+A(q*.24,-.25,-.12),c+A(q*.30,1.72,-.02),.042,.042) for q in(-2,-1,0,1,2)],0),(214,250,244),"glow",cell=.035);return s
@fig
def pythia():
    SK=(146,92,66);s=Person("pythia",SK,bulk=.84,soft=1.,slim=.9,hips=.80,fist=.92,tall=.98);s.trim="key";V=(112,70,168);VD=(66,42,114);CR=(240,224,196);CRD=(204,176,150);LF=(120,178,84);n,S,P=s.neck,s.sho,s.pel;H=(48,34,44)
    s.arms();s.legs(boot=GOLD,high=.75,hide=2.2,shin=False);s.chest(CR,"cloth",waist=.86);t=skirt(s,"robe",CR,CRD,1.4,(2.05,1.25),(1.82,1.04),(14,.14),hem_col=V,hem_tall=.42,cell=.13);panel(s,t,.52,1.1,V,VD,((1.35,.32),(2.0,.12)))
    s.add("body","sash",band(s.trunk,P+.12,P+.50,.16),GOLD,"cloth")
    X=s.sx;s.both("arm_%s","sleeve",cut(union([band(s.upper,S-2.2,S+.9,.10),curve([(X+.14,s.elb+.3,.1),(X+.20,s.wri+1.5,-.02),(X+.24,s.wri+.7,-.05)],[.42,.58,.76])],.22),union([ball((X+.24,s.wri+.25,-.15),(.62,.95,.62)),slab(-9,s.wri+.55)],.1),.08),V,"cloth",to=VD,cell=.09)
    s.both("arm_%s","sleeve_hem",ring((X+.24,s.wri+.62,-.05),.72,.09),GOLD,"cloth",cell=.07);s.both("arm_%s","bangle",band(s.lower,s.wri+.05,s.wri+.22,.09),GOLD,"metal",cell=.05)
    # a mantle over the shoulders that runs into the hood
    mt=both(union([grow(s.trunk,.17),ball((0,S-.05,.05),(1.75,.60,1.12))],.35),slab(S-1.05,S+.34,(0,.35)),.08);s.add("body","mantle",mt,V,"cloth",to=VD,cell=.10);s.cape_trim=GOLD;emblem(s,*SUN,y=6.8,size=1.15);cape(s,V,VD,2.0,.82)
    s.head(brows=(1.1,.11,-.02,1.05),iris=(96,206,188),brow=H,lip=(156,58,70),lash=(34,22,32),jaw=.90,eye=1.14,smile=.05,nose=.95)
    M=dict(mid=(0,n+1.4,.1));hr=[scalp(s.cap(.10,.60),(0,n+2.6,-.5))]+strands([(.08,n+2.58,-.70),(.68,n+2.26,-1.04),(1.06,n+1.55,-.86),(1.08,n+.8,-.70),(.94,n+.05,-.78),(1.04,n-.7,-.92)],.27,**M);s.add("head","hair",hairdo(hr),H,"hair",to=(84,56,60))
    ho=union([ball((0,n+1.52,.30),(1.58,1.62,1.56)),lock([(0,n+2.2,.9),(0,n+2.2,1.45),(0,n+1.3,1.95)],.75,.2),limb((0,n+.4,.5),(0,n-.3,.45),1.30,1.38)],.45);op=union([ball((0,n+1.30,-1.15),(1.12,1.46,1.62)),ball((0,n+1.2,.0),(1.24,1.42,1.22)),box((0,n-.5,-1.6),(.75,1.2,1.1),.3)],.3)
    s.add("head","hood",cut(ho,op,.16),V,"cloth",to=VD,cell=.10);s.add("head","hood_trim",both(cut(grow(ho,.05),op,.03),grow(op,.13),.04),GOLD,"cloth",cell=.07)
    # laurel, and an eye of gold on her brow
    lv=[]
    for i in range(-5,6):a=i*.29;c=A(math.sin(a)*1.34,n+2.22-.05*abs(i),-math.cos(a)*1.38+.10);lv.append(ball(c+A(0,.10,0),(.12,.33,.08),(0,-math.degrees(a),-24*np.sign(i) if i else 0)))
    s.add("head","laurel",union(lv+[both(ring((0,n+2.05,.10),1.36,(.05,.07)),half((0,0,1),.2),.03)],.02),LF,"cloth",to=(86,142,72),cell=.055)
    # the python of Delphi, asleep round her shoulders
    p_=[(-1.85,S-1.35,-.95),(-1.72,S-.35,-.75),(-1.1,S+.42,-1.08),(0,S+.32,-1.22),(1.15,S+.45,-1.02),(1.72,S+.35,-.05),(1.5,S+.55,.95),(.2,S+.62,1.55),(-1.25,S+.62,1.12),(-1.95,S+.55,.10),(-1.75,S+.72,-.85),(-1.15,S+.92,-1.38)]
    s.add("body","python",curve(p_,[.05,.15,.20,.22,.23,.23,.23,.23,.23,.22,.20,.17]),(104,176,104),"skin",to=(74,140,96),cell=.06,paint=scales(.20,.80,(232,222,150),lambda p,m:step(-.2,-.6,m[:,1])));h=A(*p_[-1]);s.add("body","python_head",union([limb(h,h+A(.42,-.03,-.16),.25,.16),ball(h+A(.05,.02,0),(.28,.20,.26))],.05),(120,190,112),"skin",cell=.05);s.add("body","python_eyes",union([ball(h+A(.16,.13,-.20),.05),ball(h+A(.24,.13,.12),.05)],0),(250,210,84),"gloss",cell=.025)
    # her staff: a tripod bowl, with the vapours gathered over it
    s.grip();x,y,z=shaft(s,4.8,5.4,.13,(120,80,58));c=A(x,y+6.0,z)
    bw=cut(both(ball(c,(.95,.75,.95)),slab(-9,c[1]+.12),.06),ball(c+A(0,.35,0),(.78,.62,.78)),.05);s.add("weapon","bowl",union([bw,limb(c+A(0,-.9,0),c+A(0,-.5,0),.17,.34),ring(c+A(0,.12,0),.90,.09)],.05),GOLD,"metal",cell=.065);s.add("weapon","bowl_arms",union([curve([c+A(.88*math.sin(a),.1,.88*math.cos(a)),c+A(1.12*math.sin(a),.9,1.12*math.cos(a)),c+A(.72*math.sin(a),1.75,.72*math.cos(a)),c+A(.90*math.sin(a),2.2,.90*math.cos(a))],[.10,.09,.075,.04]) for a in(math.pi/6,math.pi*5/6,math.pi*1.5)],0),GOLD,"metal",cell=.05)
    s.add("weapon","vapour",union([ball(c+A(0,.75,0),(.52,.58,.52)),curve([c+A(.1,1.0,0),c+A(-.22,1.6,.05),c+A(.16,2.1,0),c+A(-.05,2.65,0)],[.34,.24,.16,.03])],.2),(196,250,236),"glow",to=(84,206,190),cell=.07);return s
