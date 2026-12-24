"""Freya, Thor, Ra, Set"""
from smooth import *
from smooth_second import falcon
RED=(206,48,46);REDD=(132,28,42);TQ=(48,190,200)
def plumes(s,g,k,o,rows,joint=None):   # rows of rounded feathers from the shoulder down, longest behind. A row: (name, how many, reach out, reach down, width, depth, colours)
    for name,m,out,down,w,dz,col,to in rows:
        L=[]
        for i in range(m):
            t=i/(m-1);a=o+A(k*(.15+1.75*t),.35-.75*t*t,.15-.35*t);b=a+A(k*(.35+out*t),-down*(1-.30*t*t),.75-.75*t);L.append(curve([a,(a+b)/2+A(k*.22,0,.24),b],[w*.7,w,.10]))
        u=union(L,.03);z=o[2]+dz;f=Sh((lambda u,z:lambda p:u((p-A(0,0,z))*A(1,1,1.7)+A(0,0,z-dz))/1.4)(u,z),np.min([q.lo for q in L],0)-.4,np.max([q.hi for q in L],0)+.4)
        s.add(joint or "wing_"+g,"feathers_%s_%s"%(name,g),f,col,"cloth",to=to,cell=.11)
def panel(s,t,w,low,col,to,bands=(),ink=GOLD,point=0.):   # a strip of cloth that hangs over the front of a skirt and follows its folds
    P=s.pel;sh=Sh(lambda p:np.abs(p[:,0])-w*(1+.10*(P-p[:,1])/4),(-w*1.6,low-.2,-9),(w*1.6,P+.4,0));f=both(both(shell(t,.15,.03),sh,.05),both(half((0,0,1),-.3),slab(low,P+.3),.05),.05)
    s.add("body","flap",f,col,"cloth",to=to,cell=.085)
    for i,(y,h) in enumerate(bands):s.add("body","flap_band_%d"%i,both(grow(f,.035),slab(y,y+h),.03),ink,"cloth",cell=.07)
@fig
def freya():
    s=Person("freya",(242,194,164),bulk=.90,slim=0.6,soft=1.,hips=.82,fist=.94);s.trim="braid";B=(52,92,176);BD=(34,56,124);CR=(246,236,220);AM=(255,168,58);BR=(128,86,58);n,S,P=s.neck,s.sho,s.pel;H=(244,196,96);HD=(204,140,62)
    s.arms();s.legs(skin=(74,60,70),boot=(116,76,52),high=2.5,hide=4.6);s.chest(B,"cloth",waist=.88)
    s.both("shin_%s","boot_fur",union([ball((s.hx*1.05+math.sin(a)*.42,2.55,math.cos(a)*.42+.02),(.20,.20,.20)) for a in np.arange(8)*math.pi/4],.08),CR,"hair",cell=.07)
    # a corselet of small gold scales over the blue
    rows=[]
    for j in range(4):
        y=P+1.55-.36*j
        for i in range(-3,4):
            x=(i+(.5 if j%2 else 0))*.36
            if abs(x)<1.12:rows.append(box((x,y,s.front(x,y,grow(s.trunk,.09))+.05),(.18,.24,.08),.08,(8,-x*32,0)))
    s.add("body","corselet",both(grow(s.trunk,.09),slab(P+.35,P+1.78),.08),(186,126,52),"metal",cell=.09);s.add("body","scales",union(rows,0),GOLD,"metal",to=(224,152,60),cell=.055)
    t=skirt(s,"skirt",B,BD,3.4,(1.95,1.36),(1.72,1.08),(9,.13),hem_tall=.40);belt(s,(120,76,52),"leather",out=.17);s.add("body","buckle",disc((0,P+.38,-1.12),.30,.09,.07,(90,0,0)),GOLD,"metal",cell=.06)
    panel(s,t,.62,3.0,(222,206,184),(190,160,136),((3.05,.34),),GOLD)
    s.both("arm_%s","sleeve",band(s.upper,S-2.3,S+.9,.08),B,"cloth",to=BD);bracers(s,GOLD,y0=.1,y1=1.0,out=.10);s.both("arm_%s","armlet",band(s.upper,S-1.75,S-1.45,.15),GOLD,"metal",cell=.08)
    pouch(s,72,(116,76,52),.9)
    # Brisingamen: the one bright thing she wears
    N=[(math.sin(a)*1.02,S-.30-.72*math.cos(a)*(math.cos(a)>0)+.12,0) for a in np.linspace(-1.35,1.35,9)];N=[(x,y,s.front(x,y,grow(s.trunk,.10))-.02) for x,y,_ in N]
    s.add("body","necklace",curve(N,[.09]*9),GOLD,"metal",cell=.05);s.add("body","amber",union([ball((x,y-.06,z-.08),(.17,.21,.13)) for i,(x,y,z) in enumerate(N) if i not in(0,4,8)],0),AM,"gloss",to=(224,96,40),cell=.045);x,y,z=N[4];s.add("body","amber_drop",ball((x,y-.18,z-.10),(.27,.36,.18)),AM,"glow",to=(236,110,40),cell=.05)
    # the falcon cloak: two wings of feathers, a soft fur at the neck
    r=[ball((math.sin(a)*1.34,S+.20+.05*math.sin(a*3),-math.cos(a)*.95+.16),(.44,.38,.42)) for a in np.arange(14)*math.pi/7 if math.cos(a)<.80];s.add("body","fur",union(r,.10),CR,"hair",to=(206,182,158),cell=.09)
    for k,g in((1,"right"),(-1,"left")):
        o=A(k*.45,S-.25,1.15);s.at["wing_"+g]=o;plumes(s,g,k,o,(("long",7,.95,7.4,.46,-.05,BR,(78,52,48)),("mid",6,.75,4.7,.44,.26,(226,196,154),(176,128,92)),("small",6,.6,2.4,.42,.50,BR,(98,64,52))))
    s.head(brows=(1.05,.10,.05,1.),iris=(70,140,210),brow=(186,128,66),lip=(206,88,92),lash=(90,54,40),jaw=.9,eye=1.12,smile=.07,nose=.86)
    M=dict(mid=(0,n+1.4,.1));hr=[scalp(s.cap(.12,.62),(0,n+2.7,-.5))]
    hr+=strands([(.08,n+2.68,-.62),(.66,n+2.34,-1.05),(1.10,n+1.62,-.86),(1.16,n+.95,-.55),(1.05,n+.45,-.45)],.28,**M)+strands([(.10,n+2.78,-.25),(.92,n+2.34,-.50),(1.26,n+1.40,-.30),(1.16,n+.55,-.18)],.32,**M)
    hr+=strands([(.08,n+2.80,.15),(1.0,n+2.25,.22),(1.28,n+1.1,.40),(1.05,n-.1,.62)],.42,**M)+strands([(.06,n+2.72,.55),(.72,n+2.2,.98),(.86,n+.9,1.22),(.62,n-.4,1.25)],.46,**M)+[strand([(0,n+2.6,.75),(.05,n+1.9,1.25),(-.05,n+.6,1.40),(0,n-.5,1.35)],.46,**M)]
    s.add("head","hair",hairdo(hr),H,"hair",to=HD,fade=.6)
    pl=plait([(1.12,n+.75,-.42),(1.22,n-.15,-.86),(1.05,n-1.2,-1.32),(.98,n-2.6,-1.36)],.36,9);s.add("head","plait_right",hairdo(pl),H,"hair",to=HD,fade=.8,cell=.06)
    s.add("head","plait_left",mirror_flow(hairdo(pl)),H,"hair",to=HD,fade=.8,cell=.06);s.add("head","plait_ties",pair(ring((.98,n-2.62,-1.36),.20,.09)),GOLD,"metal",cell=.05);s.add("head","plait_tips",pair(lock([(.98,n-2.62,-1.36),(1.0,n-3.0,-1.36),(.96,n-3.4,-1.28)],.24)),HD,"hair",cell=.06)
    s.add("head","circlet",band(union(hr,.05),n+1.98,n+2.16,.045,(0,-.16),.04),GOLD,"metal",cell=.06);s.add("head","circlet_amber",ball((0,n+2.18,-1.36),(.17,.23,.12)),AM,"gloss",cell=.045)
    for k,g in((1,"right"),(-1,"left")):s.add("head","feather_"+g,union([(curve([(k*1.30,n+1.95,.05),(k*(1.62+.16*i),n+2.65-.1*i,.35+.28*i),(k*(1.62+.22*i),n+3.7-.62*i,.75+.55*i)],[.13,.26,.04])) for i in range(3)],.02),CR,"cloth",to=(198,160,124),cell=.055)
    # the seidr staff: iron, with a cage of gold round an amber flame
    s.grip();x,y,z=shaft(s,4.6,5.2,.14,(118,80,58));T=A(x,y+6.6,z)
    s.add("weapon","cage",union([curve([T+A(0,-1.35,0),T+A(math.sin(a)*.62,-.35,math.cos(a)*.62),T+A(math.sin(a)*.52,.65,math.cos(a)*.52),T+A(0,1.55,0)],[.12,.085,.08,.10]) for a in np.arange(4)*math.pi/2+math.pi/4]+[ring(T+A(0,-.05,0),.62,.075),ball(T+A(0,-1.35,0),(.27,.22,.27)),limb(T+A(0,1.5,0),T+A(0,2.15,0),.14,.03)],.05),GOLD,"metal",cell=.06)
    s.add("weapon","flame",curve([T+A(0,-.75,0),T+A(0,-.05,0),T+A(0,.95,0)],[.22,.40,.05]),AM,"glow",to=(255,226,140),cell=.07);return s
def mirror_flow(h):
    m=mirror(h);m.flow=lambda p:h.flow(p*A(-1,1,1));return m
@fig
def thor():
    s=Person("thor",(232,170,138),bulk=1.46,hips=.98,shoulder=2.4,fist=1.22,tall=.98);s.trim="braid";ST=(120,136,164);B=(58,84,142);BD=(38,52,102);BR=(112,72,50);H=(214,88,38);HD=(164,54,30);SK=(110,200,255);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(skin=(92,72,66),boot=BR,high=2.7,hide=4.9);s.both("shin_%s","boot_fur",union([ball((s.hx*1.05+math.sin(a)*.58,2.75,math.cos(a)*.58+.02),(.27,.26,.27)) for a in np.arange(9)*math.pi/4.5],.10),(206,184,158),"hair",cell=.08);s.chest(B,"cloth")
    # mail: rows of small rings, and a leather harness over it
    s.add("body","mail",both(grow(s.trunk,.10),slab(P+.2,S-.05),.08),ST,"metal",to=(84,98,130),cell=.10)
    rg=[]
    for j in range(9):
        y=S-.75-.30*j
        for i in range(-6,7):
            x=(i+(.5 if j%2 else 0))*.30
            if abs(x)<1.62:rg.append(ball((x,y,s.front(x,y,grow(s.trunk,.10))),(.125,.115,.055),(6,-x*18,0)))
    s.add("body","rings",union(rg,0),(158,174,200),"metal",cell=.05)
    X=lambda q:Sh(lambda p:np.abs(p[:,0]*q+(p[:,1]-S+1.55)*.95)-.20,(-4,P,-4),(4,S+1,4));s.add("body","harness",both(both(grow(s.trunk,.22),union([X(1),X(-1)],0),.05),slab(P+.4,S+.4),.05),BR,"leather",cell=.09)
    s.add("body","brooch",disc((0,S-1.55,s.front(0,S-1.55,grow(s.trunk,.22))-.02),.48,.12,.1,(84,0,0)),GOLD,"metal",cell=.07);s.add("body","brooch_gem",ball((0,S-1.55,s.front(0,S-1.55,grow(s.trunk,.22))-.13),(.22,.22,.10)),SK,"glow",cell=.045)
    # Megingjord, the belt that doubles his strength
    skirt(s,"tunic",B,BD,4.5,(2.35,1.75),(1.95,1.38),(10,.09),hem_tall=.36);belt(s,BR,"leather",y0=.0,y1=.80,out=.27);s.add("body","belt_rims",union([band(s.trunk,P-.02,P+.12,.33),band(s.trunk,P+.68,P+.82,.33)],0),GOLD,"metal",cell=.08);s.add("body","buckle",union([box((0,P+.40,-1.86),(.62,.50,.12),.14),ring((0,P+.40,-1.98),.32,.08,(90,0,0))],.03),GOLD,"metal",cell=.07)
    s.cape_trim=GOLD;emblem(s,[[(-.62,.62),(.62,.62),(.62,.10),(.14,.10),(.14,-.72),(-.14,-.72),(-.14,.10),(-.62,.10)],(0,-.80,.20)],y=6.4,size=1.25);cape(s,RED,REDD,1.4,1.08)
    r=[ball((math.sin(a)*1.95,S+.22+.08*math.sin(a*3),-math.cos(a)*1.22+.15),(.66,.52,.60)) for a in np.arange(14)*math.pi/7];s.add("body","fur",union(r,.12),(150,108,78),"hair",to=(98,66,54),cell=.11)
    s.both("arm_%s","sleeve",band(s.upper,S-1.6,S+1.6,.07),B,"cloth",to=BD);s.both("arm_%s","armlet",band(s.upper,S-1.72,S-1.38,.13),GOLD,"metal",cell=.09)
    # iron gloves
    s.both("arm_%s","glove",union([both(grow(s.lower,.13),slab(s.wri-.1,s.wri+1.5),.1),band(s.lower,s.wri+1.22,s.wri+1.5,.26)],.08),(96,108,134),"metal");s.both("arm_%s","glove_rim",band(s.lower,s.wri+.10,s.wri+.32,.19),GOLD,"metal",cell=.08);s.hands((104,116,142),"metal",1.06)
    s.head(brows=(1.9,.09,.05,1.05),iris=(84,176,236),brow=(176,68,32),jaw=1.14,wide=1.06,smile=.06,nose=1.25,age=.5)
    bd=[ball((0,n+.34,-.72),(.84,.62,.55)),pair(ball((.84,n+.72,-.40),(.34,.64,.46)),.1)]
    s.add("head","beard",whiskers(n,union(bd,.2),1.55,.03,.70,.36,(.35,.12,.45)),H,"hair",to=HD,cell=.075);s.add("head","moustache",pair(lock([(.03,n+.85,-1.35),(.46,n+.76,-1.31),(.88,n+.42,-1.08),(1.0,n+.02,-1.05)],.17,.04)),H,"hair",cell=.055)
    pl=plait([(.42,n-.45,-1.36),(.46,n-1.0,-1.62),(.44,n-1.9,-1.78)],.27,6);s.add("head","plait_right",hairdo(pl),H,"hair",to=HD,cell=.055);s.add("head","plait_left",mirror_flow(hairdo(pl)),H,"hair",to=HD,cell=.055);s.add("head","plait_ties",pair(ring((.44,n-1.86,-1.78),.17,.08)),GOLD,"metal",cell=.05);s.add("head","plait_tips",pair(lock([(.44,n-1.88,-1.78),(.45,n-2.2,-1.80),(.42,n-2.45,-1.74)],.19)),H,"hair",cell=.05)
    M=dict(mid=(0,n+1.4,.1));hr=[scalp(s.cap(.14,.60),(0,n+2.6,-.6))]   # blown back, wild at the ends
    hr+=strands([(.14,n+2.48,-1.0),(.62,n+2.90,-.72),(1.10,n+2.52,-.05),(1.42,n+1.6,.15),(1.30,n+.7,.10),(1.66,n+.0,.05)],.36,**M)+strands([(.62,n+2.24,-1.0),(1.14,n+2.14,-.55),(1.34,n+1.4,-.34),(1.26,n+.75,-.28),(1.52,n+.22,-.40)],.27,**M)
    hr+=strands([(.10,n+2.68,-.75),(.48,n+3.08,-.15),(.94,n+2.55,.70),(1.18,n+1.3,.98),(1.12,n+.3,.95),(1.55,n-.40,.95)],.42,**M)+strands([(.05,n+2.85,-.3),(.36,n+2.90,.60),(.52,n+1.8,1.24),(.48,n+.6,1.34),(.70,n-.45,1.45)],.44,**M)+[strand([(0,n+2.5,-1.05),(.06,n+3.05,-.65),(0,n+3.10,.15),(-.05,n+2.7,.95)],.34,**M)]
    s.add("head","hair",hairdo(hr),H,"hair",to=HD)
    s.add("head","band",band(union(hr,.05),n+1.96,n+2.24,.05,(0,-.14),.04),(150,164,190),"metal",cell=.07);s.add("head","band_plate",box((0,n+2.26,-1.40),(.30,.27,.09),.09,(8,0,0)),GOLD,"metal",cell=.05)
    # Mjolnir: a short handle, a great head
    s.grip();x,y,z=shaft(s,1.5,2.4,.20,BR,"leather");c=A(x,y+3.15,z);HI=(150,164,188)
    s.add("weapon","hammer",union([box(c,(.86,.80,1.30),.20),box(c+A(0,0,-1.42),(.70,.64,.32),.20),box(c+A(0,0,1.42),(.70,.64,.32),.20)],.10),HI,"metal",to=(104,118,150),cell=.09)
    s.add("weapon","hammer_bands",union([box(c+A(0,0,q*.98),(.95,.89,.14),.12) for q in(1,-1)]+[box(c+A(0,-.86,0),(.42,.16,.42),.08)],0),GOLD,"metal",cell=.07)
    s.add("weapon","rune",union([limb(c+A(q*.87,a,b),c+A(q*.87,a2,b2),.075,.075) for q in(1,-1) for a,b,a2,b2 in((-.45,0,.45,0),(.45,0,.10,-.42),(.45,0,.10,.42))],.02),SK,"glow",cell=.045);s.add("weapon","pommel",union([ball((x,y-1.6,z),.27),ring((x,y-2.0,z),.24,.07,(90,90,0))],.05),GOLD,"metal",cell=.06);return s
@fig
def ra():
    s=Person("ra",(166,98,62),bulk=1.12,hips=.88,shoulder=2.05);s.trim="lotus";WH=(250,240,220);OR=(246,138,44);SU=(255,196,72);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=GOLD,kind="leather",high=1.0,hide=2.8,shin=False);s.chest(s.skin,"skin")
    collar(s,(GOLD,RED,SU,GOLD),1.58);belt(s,GOLD,out=.22);s.add("body","buckle",disc((0,P+.38,-1.32),.40,.11,.09,(90,0,0)),RED,"gloss",cell=.06)
    t=skirt(s,"robe",WH,(226,190,150),1.9,(2.1,1.38),(1.78,1.06),(18,.10),hem_col=RED,hem_tall=.50,cell=.13)
    panel(s,t,.62,1.6,RED,REDD,[(P-h,.26) for h in(1.2,2.6,4.0,5.3)])
    s.cape_trim=GOLD;emblem(s,*SUN,y=6.4,size=1.35);cape(s,OR,RED,1.6,.95);bracers(s,GOLD,y1=1.35);s.both("arm_%s","armlet",band(s.upper,S-1.65,S-1.3,.09),GOLD,"metal",cell=.08);pauldrons(s,r=1.02,rim=RED)
    falcon(s,(226,122,58),(92,36,34),(58,42,52),(250,190,60),(255,226,130))
    # a striped headcloth, open at the front
    w=union([both(shell(ball((0,n+1.45,.18),(1.38,1.44,1.32)),.05,.17),union([half((0,0,-1),.15),slab(n+2.0,n+9)],.2),.1)]+[limb((q*1.22,n+1.35,.10),(q*1.10,n-1.05,-.62),.36,.40) for q in(1,-1)]+[limb((0,n+1.0,.95),(0,n-.6,.95),.78,.6)]+[ball((q*1.28,n+.75,.35),(.42,.95,.52),(0,0,q*10)) for q in(1,-1)],.28)
    s.add("head","cloth",w,RED,"cloth",cell=.10,paint=lambda p,nn,c:np.where((np.mod(p[:,1]-n+.22*np.abs(p[:,0]),.46)<.17)[:,None],c.mean(0)*0+A(250,196,92)*np.clip(c.mean(1)/max(c.mean(),1),.6,1.2)[:,None],c))
    s.add("head","band",ring((0,n+2.0,.12),1.30,(.13,.14),(-6,0,0),(1.02,1.03)),GOLD,"metal",cell=.07)
    # the sun, with the cobra round it
    c=A(0,n+4.25,.25);s.add("head","sun",ball(c,(1.32,1.32,.34)),(255,150,52),"glow",to=(244,96,40),cell=.09);s.add("head","sun_heart",ball(c,(1.0,1.0,.52)),(255,226,132),"glow",to=(255,176,70),cell=.055);s.add("head","sun_rim",ring(c,1.36,.17,(90,0,0)),GOLD,"metal",cell=.075);s.add("head","sun_seat",union([limb((0,n+2.45,.2),(0,n+2.95,.25),.62,.34),pair(curve([(.3,n+2.75,.2),(1.0,n+3.0,.24),(1.45,n+3.55,.25)],[.18,.17,.05]))],.1),GOLD,"metal",cell=.08)
    s.add("head","uraeus",union([curve([(0,n+2.1,-1.22),(0,n+2.55,-1.50),(0,n+3.05,-1.28),(0,n+3.25,-1.62)],[.13,.19,.18,.08]),ball((0,n+2.85,-1.36),(.34,.42,.13),(-12,0,0))],.08),SU,"metal",cell=.05)
    s.top=n+2.9;s.eye=n+1.4
    # the staff: an ankh with a small sun in its eye
    s.grip();x,y,z=shaft(s,4.8,5.0,.14,GOLD,"metal",grips=RED);T=A(x,y+6.9,z)
    s.add("weapon","ankh",union([ring(T,.78,.17,(90,0,0),(1,1.18)),limb(T+A(0,-.95,0),T+A(0,-1.9,0),.20,.24),limb(T+A(-.95,-1.22,0),T+A(.95,-1.22,0),.20,.20),ball(T+A(-.98,-1.22,0),(.15,.29,.22)),ball(T+A(.98,-1.22,0),(.15,.29,.22))],.08),GOLD,"metal",cell=.07);s.add("weapon","small_sun",ball(T,(.52,.60,.30)),(255,214,110),"glow",to=(255,150,50),cell=.07);return s
@fig
def set():
    SK=(84,58,78);s=Person("set",SK,bulk=1.14,hips=.88,shoulder=2.1);s.trim="square";DK=(52,36,54);SA=(236,186,120);n,S,P=s.neck,s.sho,s.pel;R=(200,56,40);RD=(128,28,40)
    s.arms();s.legs(boot=GOLD,kind="metal",high=2.3,hide=4.4);s.chest(SK,"skin");collar(s,(GOLD,R,(60,44,60),GOLD),1.56)
    belt(s,GOLD,out=.22);t=skirt(s,"kilt",R,RD,4.0,(2.0,1.40),(1.68,1.08),(12,.10),hem_tall=.30);panel(s,t,.58,3.6,SA,(204,136,80),[(P-h,.24) for h in(1.0,2.1,3.2)],R)
    bracers(s,GOLD,y1=1.25);s.both("arm_%s","armlet",band(s.upper,S-1.65,S-1.3,.09),GOLD,"metal",cell=.08);pauldrons(s,r=1.06,rim=R)
    # a cloak torn by the desert wind
    s.cape_trim=None;P_=[curve([(x*.8*.95,S+.2,.8),(x*.95,S-2.0,1.45),(x*1.1,5.0,1.85),(x*1.25,l,2.35)],[.32,.42,.44,.10]) for x,l in((-1.5,2.4),(-.9,1.2),(-.3,2.0),(.3,1.1),(.9,2.3),(1.5,1.5))];hang(s,union(P_,.55),R,RD,cell=.14)
    # the beast's head: a long curved muzzle and square-tipped ears
    hd=union([ball((0,n+1.45,.10),(.98,1.06,1.10)),limb((0,n+.2,.1),(0,n+1.0,.05),.60,.72),curve([(0,n+1.42,-.70),(0,n+1.30,-1.35),(0,n+.92,-1.95),(0,n+.34,-2.30)],[.62,.46,.34,.25]),pair(ball((.42,n+1.05,-.50),(.40,.48,.50)),.1),curve([(0,n+.62,-.62),(0,n+.52,-1.30),(0,n+.12,-1.86)],[.40,.24,.13])],.22)
    hd=cut(hd,union([curve([(q*.50,n+.86,-1.0),(q*.33,n+.66,-1.62),(q*.10,n+.20,-2.06)],[.03,.045,.05]) for q in(1,-1)],0),.05)
    def coat(p,nn,c):
        y=p[:,1]-n;z=p[:,2];st=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1));k=st(-1.15,-2.1,z)*.55+st(1.9,2.4,y)*.45;c=c+(A(*DK)-c)*k[:,None]
        return c+(A(150,104,108)-c)*(st(.62,.38,y)*st(-.6,-1.0,z)*.40)[:,None]
    s.face=hd;s.skull=hd;s.add("head","head",hd,SK,"skin",cell=.075,paint=coat);s.add("head","nose",union([ball((0,n+.42,-2.42),(.20,.15,.13)),pair(ball((.10,n+.36,-2.48),(.06,.05,.05)))],.03),(36,26,38),"gloss",cell=.04)
    ex=.58;ez=s.front(ex,n+1.55);an=(0,-30,0);Q=A(.27,.23,.20);s.add("head","eyes",pair(ball((ex,n+1.55,ez+.09),Q,an)),(255,196,74),"gloss",cell=.04,to=(255,140,50));s.add("head","pupil",pair(ball((ex-.05,n+1.55,ez-.055),(.06,.17,.06),an)),(28,16,24),"gloss",cell=.025);s.add("head","glint",union([ball((q*(ex-.05)+.05,n+1.61,ez-.10),.026) for q in(1,-1)],0),(250,244,236),"glow",cell=.018)
    s.add("head","eyelid",pair(both(ball((ex,n+1.55,ez+.09),Q+.05,an),half((-.34,-1,0),-(n+1.65)-.34*ex),.02)),DK,"skin",cell=.035);s.add("head","brow",pair(curve([(.24,n+1.70,s.front(.24,n+1.70)-.02),(.60,n+1.90,s.front(.60,n+1.90)-.05),(.90,n+1.93,s.front(.86,n+1.93))],[.07,.10,.03])),R,"hair",cell=.045)
    for k,g in((1,"right"),(-1,"left")):
        e=union([curve([(k*.62,n+2.05,.10),(k*.80,n+3.2,.12),(k*.98,n+4.35,.15)],[.26,.30,.38])],0);e=both(e,slab(-9,n+4.45,(k*.10,0)),.10);flat=lambda u:Sh((lambda u:lambda p:u((p-A(0,0,.12))*A(1,1,1.8)+A(0,0,.12))/1.45)(u),u.lo,u.hi)
        s.add("head","ear_"+g,flat(e),SK,"skin",to=SK,cell=.065);s.add("head","ear_in_"+g,moved(flat(curve([(k*.66,n+2.3,.10),(k*.81,n+3.2,.12),(k*.95,n+4.05,.14)],[.12,.18,.22])),(0,0,-.13)),(196,92,84),"skin",cell=.06);s.add("head","ear_tip_"+g,both(grow(flat(e),.03),slab(n+3.85,n+9),.05),R,"hair",cell=.06)
    # a red mane down the back of the neck
    M=dict(mid=(0,n+1.2,0));hr=[strand([(q*.26,n+2.46,-.25),(q*.42,n+2.62,.3),(q*.55,n+1.9,1.10),(q*.50,n+.6,1.30),(q*.75,n-.5,1.25)],.40,**M) for q in(1,-1)]+[strand([(q*.75,n+2.0,.35),(q*1.0,n+1.3,.85),(q*.92,n+.3,.95),(q*1.15,n-.5,.85)],.36,**M) for q in(1,-1)]+[strand([(0,n+2.40,-.45),(0,n+2.80,-.10),(0,n+2.72,.60),(.05,n+1.7,1.35),(0,n+.2,1.45),(0,n-1.0,1.55)],.44,**M)]
    s.add("head","hair",hairdo(hr),R,"hair",to=RD);s.add("head","band",band(union([hd,union(hr,.05)],.05),n+1.92,n+2.14,.05,(0,.10),.04),GOLD,"metal",cell=.06)
    s.top=n+2.75;s.eye=n+1.5
    # a forked tail, stiff as an arrow
    s.at["tail"]=A(0,P-.35,1.0);s.at["tail_tip"]=A(0,P+.7,3.4);s.add("tail","tail_a",curve([(0,P-.35,.8),(0,P-.75,1.8),(0,P-.25,2.8),(0,P+.7,3.4)],[.27,.22,.19,.17]),SK,"skin",cell=.08)
    s.add("tail_tip","tail_b",curve([(0,P+.7,3.4),(0,P+1.7,3.75),(0,P+2.6,3.8)],[.17,.16,.17]),SK,"skin",cell=.08);s.add("tail_tip","tail_fork",pair(curve([(.02,P+2.5,3.8),(.26,P+3.1,3.85),(.58,P+3.9,3.75)],[.19,.20,.04])),R,"hair",cell=.07)
    # the was sceptre
    s.grip();x,y,z=shaft(s,4.7,5.6,.14,(74,48,62));s.add("weapon","was",union([curve([(x,y+5.5,z),(x,y+6.4,z+.05),(x,y+7.0,z-.15),(x,y+6.95,z-.95),(x,y+6.45,z-1.65)],[.18,.24,.36,.27,.10]),pair_at(curve([(x+.16,y+7.1,z+.05),(x+.28,y+7.8,z+.25),(x+.32,y+8.4,z+.55)],[.13,.13,.05]),x)],.08),GOLD,"metal",cell=.065)
    s.add("weapon","was_eyes",union([ball((x+q*.27,y+7.08,z-.36),(.09,.09,.12)) for q in(1,-1)],0),(255,110,50),"glow",cell=.035);s.add("weapon","was_fork",union([curve([(x,y-4.5,z),(x,y-5.0,z+q*.32),(x,y-5.6,z+q*.42)],[.15,.15,.05]) for q in(1,-1)],.05),GOLD,"metal",cell=.06);return s
def pair_at(sh,x):return union([sh,moved(mirror(sh),(2*x,0,0))],0)
