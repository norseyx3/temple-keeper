"""Patroclus, Ne Zha, Arachne, Sun Wukong"""
from smooth import *
from smooth_second import monkey
from smooth_fourth import panel,mirror_flow
RED=(206,48,46);REDD=(132,28,42)
def thin(sh,z,k=2.):return Sh((lambda u:lambda p:u((p-A(0,0,z))*A(1,1,k)+A(0,0,z))/(1+(k-1)*.6))(sh),sh.lo,sh.hi)   # flat from front to back, round z
def flame(b,h,w,lean=(0,0,0)):b=A(*b);l=A(*lean);return curve([b,b+A(0,h*.35,0)+l*.2,b+A(0,h,0)+l],[w*.7,w,.03])
@fig
def patroclus():
    s=Person("patroclus",(168,108,74),bulk=1.02,slim=.35,hips=.88,shoulder=2.05);B=(74,132,206);BD=(44,78,150);LE=(142,92,60);LD=(98,62,46);n,S,P=s.neck,s.sho,s.pel;H=(70,44,36)
    s.arms();s.legs(boot=LD,high=1.0,hide=4.7);s.both("shin_%s","greave",both(grow(s.calf,.10),both(slab(1.15,3.5),half((0,0,1),.42),.1),.08),(196,142,74),"metal");s.chest(B,"cloth")
    cu=both(grow(s.trunk,.13),slab(P+.45,S-.10),.10);cu=cut(cu,union([limb((0,S-1.5,-1.8),(0,P+.8,-1.8),.07,.06)]+[limb((-.45,y,-1.8),(.45,y,-1.8),.05,.05) for y in(S-1.9,S-2.45)],.05),.10);s.add("body","cuirass",cu,LE,"leather",to=LD,cell=.09)
    s.add("body","cuirass_rims",both(grow(s.trunk,.18),union([slab(P+.42,P+.60),slab(S-.36,S-.20)],0),.05),GOLD,"metal",cell=.08)
    belt(s,LD,"leather",out=.20);s.add("body","buckle",disc((0,P+.38,-1.22),.30,.09,.07,(90,0,0)),GOLD,"metal",cell=.06)
    skirt(s,"kilt",B,BD,4.4,(1.85,1.30),(1.56,1.02),(12,.10));st=[]
    for i in range(12):a=math.radians(30*i);d=A(math.sin(a),0,-math.cos(a));st.append(box(A(0,P-.65,0)+d*A(1.66,0,1.36),(.26,.85,.07),.07,(0,-30*i,0)))
    s.add("body","pteruges",union(st,.02),LE,"leather",cell=.08);pauldrons(s,LE,"leather",r=.92,rim=GOLD);bracers(s,LD,"leather",y1=1.4);s.both("arm_%s","bracer_rim",band(s.lower,s.wri+1.2,s.wri+1.4,.17),GOLD,"metal",cell=.07)
    s.cape_trim=GOLD;emblem(s,[(0,0,.24)]+[[(math.sin(a-.24)*.34,math.cos(a-.24)*.34),(math.sin(a)*.95,math.cos(a)*.95),(math.sin(a+.24)*.34,math.cos(a+.24)*.34)] for a in np.arange(8)*math.pi/4],y=6.4,size=1.1);cape(s,B,BD,1.9,.90);s.add("body","cape_pins",pair(ball((1.0,S+.12,-.52),(.21,.21,.13))),GOLD,"metal",cell=.06)
    pouch(s,64,(196,176,146),1.05,clasp=(206,60,54));pouch(s,-62,LD,.85,"pouch_b")   # bandages and herbs: Chiron taught him too
    s.head(brows=(1.35,.07,-.10,1.02),iris=(120,76,44),brow=(56,36,32),jaw=.98,smile=.07,nose=1.1)
    R=combed(n,[(np.arange(0,360,60),6,44,.40,.10),(np.arange(-75,76,30),30,66,.36,.16),(np.arange(105,256,30),36,82,.40,.12),((-100,-80,80,100),50,96,.32,.12),(np.arange(115,246,26),70,114,.36,.14)],swirl=15,seed=11,flat=1.25);hr=[scalp(s.cap(.12,.62),(0,n+2.7,0))]+R
    s.add("head","hair",hairdo(hr),H,"hair",to=(104,66,46),fade=.5);s.add("head","band",band(union(hr,.05),n+1.98,n+2.16,.05,(0,-.20),.04),B,"cloth",cell=.06);s.add("head","band_tails",union([curve([(q*.12,n+1.75,1.52),(q*.35,n+1.1,1.86),(q*.30,n+.35,1.80)],[.10,.15,.05]) for q in(1,-1)],.03),B,"cloth",cell=.06)
    # two more javelins on his back
    jv=[((-.9,S-3.0,1.75),(1.0,S+2.5,1.95)),((-.45,S-3.2,1.95),(1.55,S+2.2,2.15))];s.add("body","spares",union([limb(a,b,.095,.095) for a,b in jv],0),WOOD,"wood",cell=.06);s.add("body","spare_tips",union([limb(b,A(*b)+(A(*b)-A(*a))*.13,.17,.03) for a,b in jv],0),STEEL,"metal",cell=.05)
    s.grip();x,y,z=shaft(s,4.6,6.6,.13);s.add("weapon","tip",union([both(ball((x,y+7.3,z),(.30,1.10,.13)),slab(y+6.7,y+12),.08),limb((x,y+6.4,z),(x,y+7.0,z),.20,.17)],.1),STEEL,"metal",cell=.07);s.add("weapon","cord",union([ring((x,y+h,z),.15,.06) for h in(-.75,-.62,.72,.85)],.02),RED,"cloth",cell=.05)
    c=A(-s.hand[0]-.36,s.wri+.5,-.72);s.add("arm_left","shield",both(ball(c+A(.62,0,0),(1.15,1.85,1.85)),half((1,0,0),c[0]+.26),.12),B,"metal",cell=.11);s.add("arm_left","shield_rim",ring(c+A(.20,0,0),1.70,.14,(0,0,90)),GOLD,"metal",cell=.08);s.add("arm_left","shield_boss",ball(c+A(-.46,0,0),(.18,.46,.46)),GOLD,"metal",cell=.07)
    s.add("arm_left","shield_mark",union([both(both(shell(ball(c+A(.62,0,0),(1.15,1.85,1.85)),.05,.05),half((1,0,0),c[0]+.12),.03),Sh(lambda p,q=q:np.abs((p[:,1]-c[1])*math.cos(q)+(p[:,2]-c[2])*math.sin(q))-.09,c-3,c+3),.03) for q in(math.pi/4,-math.pi/4)],0),(232,240,250),"cloth",cell=.07);return s
@fig
def ne_zha():
    s=Person("ne_zha",(248,206,178),bulk=.86,slim=.85,hips=.80,shoulder=1.80,fist=.95,tall=.84);s.trim="wave";PK=(246,150,180);PD=(212,88,136);W=(252,240,236);LF=(92,168,104);n,S,P=s.neck,s.sho,s.pel;H=(38,30,46);FI=(255,150,44)
    s.arms();s.legs(boot=RED,high=.85,hide=4.0);s.chest(W,"cloth",waist=.92)
    # a red bib with a lotus, a collar of lotus leaves
    s.add("body","bib",both(both(grow(s.trunk,.10),half((0,0,1),-.15),.05),union([ball((0,S-1.9,-1),(1.02,1.42,3))],0),.06),RED,"cloth",to=REDD,cell=.08);z=lambda x,y:s.front(x,y,grow(s.trunk,.10))
    s.add("body","bib_lotus",union([both(ball((x,y,z(x,y)-.01),(.13,l,.07),(0,0,a)),ball((x,y,z(x,y)-.01),(.13,l,.07),(0,0,a)),0) for x,y,l,a in((0,S-1.75,.36,0),(.20,S-1.84,.32,-32),(-.20,S-1.84,.32,32),(.32,S-2.02,.27,-62),(-.32,S-2.02,.27,62))],.02),(255,214,222),"cloth",cell=.045)
    s.add("body","leaves",union([thin(leaf((math.sin(a)*1.12,S+.02,-math.cos(a)*.78+.05),.52,.36,(-58*math.cos(a),-math.degrees(a),0),.09),0,1.) for a in np.arange(9)*math.tau/9],.06),LF,"cloth",to=(58,122,86),cell=.07)
    s.both("arm_%s","sleeve",band(s.upper,S-1.0,S+1.2,.08),W,"cloth",to=(246,206,214));bracers(s,GOLD,y1=.75)
    belt(s,RED,"cloth",out=.15);t=skirt(s,"skirt",W,(250,206,216),P-2.6,(1.72,1.12),(1.50,.94),(10,.08),hem_col=None);big=grow(tube((0,P-1.2,0),(-1.6,-.2,1.6),(1.72,1.42,1.0),(1.50,1.24,.86),.1),.12);pet=[]
    for i in range(8):a=math.radians(45*i+22.5);d=A(math.sin(a),0,-math.cos(a));pet.append(curve([A(0,P+.3,0)+d*.8,A(0,P-.8,0)+d*1.40,A(0,P-1.8,0)+d*1.68,A(0,P-2.5,0)+d*1.80],[.30,.56,.50,.06]))
    s.add("body","petals",union([both(p,shell(big,.17,.02),.07) for p in pet],0),PK,"cloth",to=PD,fade=.6,cell=.08)
    # the universe ring, worn across the body
    s.add("body","ring",ring((-.05,S-1.65,-.02),1.98,.13,(8,0,34),(1,.92)),GOLD,"metal",cell=.07)
    # the red sash that floats by itself
    s.at["ribbon"]=A(0,S-.9,1.0);rb=[curve([(q*.15,S-.6,1.05),(q*1.45,S+.5,1.75),(q*2.15,S+1.9,1.55),(q*1.35,S+3.3,1.45),(0,S+3.75,1.50)],[.13,.21,.22,.21,.20]) for q in(1,-1)]+[curve([(q*.15,S-.6,1.05),(q*1.3,S-1.6,1.9),(q*1.9,S-3.6,2.0),(q*2.9,S-5.0,2.5)],[.14,.24,.27,.05]) for q in(1,-1)]
    s.add("ribbon","sash",union(rb,.06),RED,"cloth",to=(240,96,70),cell=.085);s.add("ribbon","sash_knot",ball((0,S-.6,1.12),(.30,.26,.22)),REDD,"cloth",cell=.06)
    s.head(brows=(1.2,.08,.03,.9),young=1.,iris=(190,96,54),brow=H,lip=(214,104,98),jaw=.86,eye=1.20,smile=.12,nose=.76)
    M=dict(mid=(0,n+1.4,.1));hr=[scalp(s.cap(.11,.60),(0,n+2.7,0))]+[strand([(x*.5,n+2.62,-.55),(x*1.0,n+2.32,-1.05),(x*1.10,n+1.92,-1.16)],.25,**M) for x in(-.56,-.19,.19,.56)]
    hr+=strands([(.40,n+2.62,-.50),(1.02,n+2.1,-.72),(1.18,n+1.35,-.62),(1.06,n+.55,-.66),(1.14,n+.10,-.70)],.25,**M)+strands([(.3,n+2.7,.2),(1.02,n+2.1,.55),(1.12,n+1.3,.70),(.92,n+.65,.72)],.38,**M)+[strand([(0,n+2.6,.6),(0,n+1.9,1.25),(0,n+1.1,1.32),(0,n+.6,1.1)],.42,**M)]
    s.add("head","hair",hairdo(hr),H,"hair")
    bn=[]   # two buns, wound round
    for q in(1,):
        c=A(1.02,n+2.92,.25)
        for i in range(5):a=i*math.tau/5;u=lambda t:c+A(math.cos(a+t)*.40,.46-.42*t,math.sin(a+t)*.40)*A(1,1,1);bn.append(strand([u(0)*A(1,1,1)+A(0,.05,0),u(.8),u(1.6),u(2.3)],.30,tip=.14,flat=1.2,mid=tuple(c),root=.7))
        bn.append(scalp(ball(c,(.48,.50,.48)),tuple(c+A(0,.5,0))))
    b=hairdo(bn);s.add("head","bun_right",b,H,"hair",cell=.055);s.add("head","bun_left",mirror_flow(b),H,"hair",cell=.055)
    s.add("head","bun_ties",pair(union([ring((.98,n+2.52,.25),.42,.11,(0,0,-12)),curve([(1.35,n+2.5,.25),(1.72,n+2.1,.40),(1.78,n+1.2,.45)],[.10,.17,.04]),curve([(1.35,n+2.5,.35),(1.62,n+2.0,.72),(1.62,n+1.4,.80)],[.10,.15,.04])],.04)),RED,"cloth",cell=.055)
    s.add("head","mark",union([both(ball((x,n+1.94+dy,s.front(x*.6,n+1.92)-.01),(.05,.11,.04),(0,0,a)),slab(-9,99),0) for x,dy,a in((0,.03,0),(.075,-.01,-34),(-.075,-.01,34))],.02),(214,52,50),"cloth",cell=.022)
    # the wind-fire wheels
    X=s.hx*1.05+.62;c=A(X,.98,.05);s.both("shin_%s","wheel",union([ring(c,.86,.13,(0,0,90))]+[limb(c,c+A(0,.8*math.cos(a),.8*math.sin(a)),.06,.06) for a in np.arange(6)*math.pi/3]+[ball(c,(.16,.22,.22))],.03),GOLD,"metal",cell=.06)
    s.both("shin_%s","wheel_fire",union([curve([c+A(0,math.cos(a),math.sin(a))*.90,c+A(0,math.cos(a+.25),math.sin(a+.25))*1.18,c+A(0,math.cos(a+.62),math.sin(a+.62))*1.42],[.15,.13,.02]) for a in np.arange(7)*math.tau/7],0),FI,"glow",to=(255,214,96),cell=.055)
    s.grip();x,y,z=shaft(s,4.2,5.3,.13,RED,"wood");s.add("weapon","collar",union([ball((x,y+5.35,z),(.42,.22,.42)),ring((x,y+5.35,z),.36,.09)],.05),GOLD,"metal",cell=.06);s.add("weapon","blade",thin(union([both(ball((x,y+6.7,z),(.46,1.45,.40)),slab(y+5.4,y+12),.06)],0),z,2.2),STEEL,"metal",cell=.07)
    s.add("weapon","tassel",union([curve([(x+math.sin(a)*.2,y+5.2,z+math.cos(a)*.2),(x+math.sin(a)*.40,y+4.75,z+math.cos(a)*.40),(x+math.sin(a)*.34,y+4.1,z+math.cos(a)*.34)],[.13,.16,.03]) for a in np.arange(7)*math.tau/7],.04),RED,"cloth",to=REDD,cell=.06)
    s.add("weapon","fire",union([flame((x+q*.42,y+5.5,z),2.5 if q else 0.01,.22,(q*.35,0,0)) for q in(1,-1)]+[flame((x,y+7.5,z),1.9,.24)],.05),FI,"glow",to=(255,220,110),cell=.065);return s
@fig
def arachne():
    s=Person("arachne",(214,184,212),bulk=.82,soft=1.,slim=1.,hips=.8,fist=.92,tall=.86);s.trim="zig";V=(108,64,158);VD=(58,34,92);K=(54,38,70);KT=(134,84,164);SI=(236,230,248);n,S,P=s.neck,s.sho,s.pel;H=(52,34,58)
    s.arms();s.chest(V,"cloth",waist=.84);s.add("body","collar_skin",both(grow(s.trunk,.03),half((0,-1,.32),-(S-.42)),.1),s.skin,"skin");s.add("body","neckline",both(both(grow(s.trunk,.08),half((0,-1,.32),-(S-.60)),.05),half((0,1,-.32),S-.40),.05),GOLD,"cloth",cell=.07)
    # silk threads laced over the bodice
    s.add("body","web",union([both(shell(s.trunk,.09,.02),Sh(lambda p,m=m,b=b:np.abs(p[:,1]-(S-1.3+b)-m*np.abs(p[:,0]))/math.sqrt(1+m*m)-.035,(-3,P,-3),(3,S,.2)),.02) for m,b in((.7,0),(.7,-.5),(.7,-1.),(-2.2,.2))],0),SI,"cloth",cell=.05)
    s.both("arm_%s","glove",union([both(grow(s.lower,.08),slab(s.wri-.2,s.wri+1.45),.05),band(s.lower,s.wri+1.3,s.wri+1.5,.13)],.05),VD,"cloth",cell=.07);s.hands(VD,"cloth",1.08)
    # a silk shawl round the shoulders
    s.add("body","shawl",union([curve([(q*.12,S-.62,1.0),(q*1.35,S+.02,.72),(q*1.72,S-.05,-.10),(q*1.25,S-.50,-.90),(q*.30,S-1.15,-1.18)],[.22,.30,.30,.26,.14]) for q in(1,-1)],.10),SI,"cloth",to=(196,178,226),cell=.09);s.add("body","shawl_pin",ball((0,S-1.18,-1.28),(.22,.26,.13)),(222,64,110),"gloss",cell=.05)
    # below the waist, a spider
    th=union([ball((0,P-.95,.35),(1.25,1.05,1.45)),ball((0,P-.1,.05),(.95,.7,.85))],.5);s.add("body","thorax",th,K,"skin",cell=.10);s.add("body","sash",band(s.trunk,P+.12,P+.52,.16),(196,56,110),"cloth")
    t=tube((0,P-.7,0),(-1.05,0,1.0),(1.62,1.35,.95),(1.52,1.28,.84),.09,wave=(12,.10));s.add("body","skirt",t,V,"cloth",to=VD,cell=.10);s.add("body","skirt_hem",both(grow(t,.05),slab(P-1.72,P-1.45),.05),GOLD,"cloth",cell=.08)
    a0=A(0,P-.9,1.7);s.at["abdomen"]=a0;ab=union([ball(a0+A(0,.25,2.35),(1.95,1.72,2.35),(-14,0,0)),ball(a0+A(0,0,.1),(.7,.6,.7))],.5)
    def mark(p,nn,c):   # pale rings and a red hourglass on its back
        q=p-(a0+A(0,.25,2.35));r=np.hypot(q[:,0]/1.5,(q[:,2]-.1)/1.9);st=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1));up=st(.2,.9,q[:,1]);k=st(.09,.03,np.abs(r-.72-.05*np.cos(9*np.arctan2(q[:,0],q[:,2]))))*up;c=c+(A(*KT)-c)*(k*.85)[:,None]
        h=st(.05,-.03,np.abs(q[:,0])-(.10+.50*np.abs(q[:,2]-.1)))*st(.92,.82,np.abs(q[:,2]-.1))*up;return c+(A(222,58,104)-c)*h[:,None]
    s.add("abdomen","abdomen",ab,K,"skin",to=(84,56,104),cell=.11,paint=mark);s.add("abdomen","spinner",limb(a0+A(0,-.45,4.35),a0+A(0,-.75,4.95),.32,.10),SI,"cloth",cell=.07)
    for k,g in((1,"right"),(-1,"left")):
        up_,lo_,bd=[],[],[]
        for i,az in enumerate((28,64,104,142)):
            a=math.radians(az);d=A(k*math.sin(a),0,-math.cos(a));o=A(0,P-1.1,.35);r=(4.0,4.3,4.4,4.5)[i];hgt=P+.4+(.1,.35,.4,.2)[i];b=o+d*.95;kn=A(0,hgt,.35)+d*(r*.52);an=A(0,2.3,.35)+d*(r*.88);ft=A(0,.06,.35)+d*r
            up_.append(curve([b,(b+kn)/2+A(0,.45,0),kn],[.30,.27,.23]));lo_.append(curve([kn,(kn+an)/2+d*.22,an,ft],[.23,.21,.15,.05]));bd+=[ball(kn,.29),ball(an,(.20,.20,.20))]
        s.add("leg_"+g,"legs_up_"+g,union(up_,0),K,"skin",cell=.075);s.add("leg_"+g,"legs_low_"+g,union(lo_,0),KT,"skin",to=K,cell=.07);s.add("leg_"+g,"joints_"+g,union(bd,0),GOLD,"metal",cell=.06)
    s.head(brows=(.95,.12,.10,1.),iris=(196,70,128),brow=H,lip=(176,54,104),lash=(48,24,48),jaw=.86,eye=1.10,smile=.06,nose=.84)
    sm=[(.17,n+2.00,.075),(.42,n+2.08,.065),(.66,n+2.02,.055)];s.add("head","small_eyes",pair(union([ball((x,y,s.front(x,y)-.005),(r,r,r*.6)) for x,y,r in sm],0)),(122,30,74),"gloss",cell=.025)
    M=dict(mid=(0,n+1.4,.1));hr=[scalp(s.cap(.12,.40),(0,n+2.75,.5))]   # drawn up into a coil
    hr+=strands([(.05,n+2.05,-1.12),(.45,n+2.42,-.92),(.45,n+2.95,-.2),(.20,n+3.05,.4)],.27,**M)+strands([(.62,n+1.95,-1.02),(1.0,n+2.25,-.55),(.90,n+2.75,.05),(.35,n+3.0,.55)],.29,**M)+strands([(1.12,n+1.2,-.35),(1.24,n+1.9,.10),(.92,n+2.6,.42),(.30,n+2.95,.7)],.34,**M)+strands([(.75,n+.6,.92),(1.05,n+1.5,.95),(.80,n+2.4,.92),(.2,n+2.9,.75)],.40,**M)+[strand([(0,n+.5,1.15),(0,n+1.5,1.40),(0,n+2.4,1.12),(0,n+2.9,.75)],.42,**M)]
    hr+=strands([(1.02,n+1.75,-.62),(1.14,n+1.1,-.78),(1.02,n+.4,-.80),(1.16,n-.1,-.72)],.15,**M)
    s.add("head","hair",hairdo(hr),H,"hair",to=(94,58,100));c=A(0,n+3.12,.62)
    s.add("head","coil",hairdo([strand([c+A(math.cos(t+j*1.57)*.55*(1-.12*t),-.12+.17*t,math.sin(t+j*1.57)*.55*(1-.12*t)) for t in np.linspace(0,2.6,6)],.32,tip=.12,flat=1.1,mid=tuple(c-A(0,.6,0)),n=3) for j in range(4)]+[scalp(ball(c+A(0,.1,0),(.5,.52,.5)),tuple(c+A(0,.8,0)))]),H,"hair",to=(94,58,100),cell=.055)
    s.add("head","pins",union([limb(c+A(-1.25,.42,-.12),c+A(1.25,-.02,.12),.06,.06),limb(c+A(-1.15,-.08,.12),c+A(1.15,.48,-.12),.06,.06),ball(c+A(-1.25,.42,-.12),.13),ball(c+A(1.15,.48,-.12),.13)],0),GOLD,"metal",cell=.045)
    # her spindle, wound with silk
    s.grip();x,y,z=shaft(s,1.9,3.6,.10,(130,84,60),grips=None);s.add("weapon","silk",Sh((lambda u:lambda p:u(p)+.025*np.cos((p[:,1]+.35*np.sin(np.arctan2(p[:,0]-x,p[:,2]-z)))*22))(tube((x,y+2.1,z),(-1.1,-.25,1.1),(.24,.66,.22),(.24,.66,.22),.16)),A(x-1,y+.8,z-1),A(x+1,y+3.5,z+1)),SI,"cloth",to=(204,188,234),cell=.05)
    s.add("weapon","whorl",union([disc((x,y+.86,z),.52,.10,.07),ball((x,y-1.95,z),.16)],0),GOLD,"metal",cell=.055);s.add("weapon","needle",limb((x,y+3.4,z),(x,y+4.9,z),.11,.015),STEEL,"metal",cell=.05);return s
@fig
def sun_wukong():
    F=(196,122,56);FD=(142,78,42);s=Person("sun_wukong",F,bulk=.98,slim=.35,hips=.92,shoulder=1.95,fist=1.06,tall=.88);s.trim="square";n,S,P=s.neck,s.sho,s.pel;OR=(240,150,52)
    s.arms();s.legs(skin=(58,52,78),boot=(44,40,62),high=2.0);s.chest(F,"hair");s.both("shin_%s","boot_trim",band(s.calf,1.85,2.1,.23),GOLD,"metal",cell=.07)
    # golden mail over a red shirt
    s.add("body","shirt",both(grow(s.trunk,.09),slab(P,S+.05),.06),RED,"cloth",to=REDD);rows=[]
    for j in range(6):
        y=S-.70-.34*j
        for i in range(-4,5):
            x=(i+(.5 if j%2 else 0))*.38
            if abs(x)<1.28:rows.append(ball((x,y,s.front(x,y,grow(s.trunk,.12))),(.20,.23,.09),(10,-x*22,0)))
    s.add("body","mail",both(grow(s.trunk,.13),slab(P+.45,S-.42),.08),(188,124,44),"metal",cell=.09);s.add("body","scales",union(rows,0),GOLD,"metal",to=(232,160,58),cell=.05)
    # a red scarf, its ends flying behind
    sc=[ball((math.sin(a)*1.12,S+.22+.05*math.sin(a*4),-math.cos(a)*.84+.10),(.46,.30,.42)) for a in np.arange(12)*math.pi/6];s.add("body","scarf",union(sc,.12),RED,"cloth",cell=.08);s.add("body","scarf_ends",union([curve([(q*.25,S+.2,.95),(q*.8,S-.6,1.75),(q*1.0,S-2.0,2.05),(q*1.7,S-3.4,2.5)],[.20,.30,.32,.05]) for q in(1,-1)],.05),RED,"cloth",to=REDD,cell=.085)
    belt(s,RED,"cloth",out=.20);s.add("body","knot",union([ball((.0,P+.36,-1.26),(.28,.24,.17)),curve([(.05,P+.3,-1.25),(.30,P-.5,-1.62),(.25,P-1.3,-1.78)],[.11,.16,.05]),curve([(-.05,P+.3,-1.25),(-.20,P-.4,-1.60),(-.30,P-1.0,-1.72)],[.11,.15,.05])],.04),RED,"cloth",cell=.06)
    def tiger(p,nn,c):
        a=np.arctan2(p[:,0],-p[:,2]);y=P-p[:,1];w=np.sin(y*4.6+1.4*np.sin(a*3)+np.abs(((a*2.2)%2)-1)*2.4);k=np.clip((w-.52)/.16,0,1)*np.clip(np.abs(np.sin(a*3.3+.4))*3,0,1);c=c+(A(250,226,186)-c)*(np.clip((y-1.9)/.5,0,1)*.6)[:,None];return c+(A(64,40,44)-c)*(k*.92)[:,None]
    y0=P+.35;low=P-2.35;t=tube((0,(y0+low)/2,0),(-(y0-low)/2,0,(y0-low)/2),(1.92,1.62,1.25),(1.62,1.34,1.0),.09,wave=(9,.10));s.add("body","skirt",t,OR,"cloth",cell=.085,paint=tiger)
    pauldrons(s,r=.90,rim=RED);bracers(s,GOLD,y1=.95)
    monkey(s,F,FD,((250,222,188),(236,176,130),(206,78,54),(214,122,84),(226,164,50),.80))
    # the golden circlet, and a cap with two long pheasant feathers
    s.add("head","cap",both(ball((0,n+1.75,.08),(1.32,1.28,1.32)),slab(n+2.10,n+9),.10),RED,"cloth",to=REDD,cell=.08);s.add("head","circlet",ring((0,n+2.13,.05),1.28,(.12,.17),(-5,0,0)),GOLD,"metal",cell=.065)
    s.add("head","cap_plate",thin(union([curve([(0,n+2.15,-1.36),(0,n+2.7,-1.42),(0,n+3.45,-1.30)],[.36,.34,.04])]+[curve([(q*.15,n+2.22,-1.36),(q*.60,n+2.45,-1.26),(q*.92,n+2.95,-1.02)],[.20,.20,.04]) for q in(1,-1)],.08),-1.36,1.5),GOLD,"metal",cell=.06);s.add("head","cap_gem",ball((0,n+2.55,-1.66),(.17,.21,.11)),(96,214,232),"gloss",cell=.04)
    for k,g in((1,"right"),(-1,"left")):
        q=[(k*.55,n+2.85,-.25),(k*1.0,n+4.6,.15),(k*1.65,n+6.0,1.2),(k*2.3,n+6.2,2.9),(k*2.7,n+5.4,4.2)];pf=curve(q,[.09,.13,.14,.11,.02])
        def bars(p,nn,c,k=k):v=np.hypot(p[:,1]-n-2.8,p[:,2]+.2);return c+(A(92,40,36)-c)*(np.clip((np.sin(v*7.5)-.45)/.2,0,1)*.85)[:,None]
        s.add("head","feather_"+g,pf,(224,112,56),"cloth",to=(250,196,110),cell=.055,paint=bars)
    s.at["tail"]=A(0,P-.35,1.0);s.at["tail_tip"]=A(0,P+.4,3.3);s.add("tail","tail_a",curve([(0,P-.35,.8),(0,P-1.0,1.8),(0,P-.6,2.8),(0,P+.4,3.3)],[.26,.23,.21,.20]),F,"hair",cell=.08);s.add("tail_tip","tail_b",curve([(0,P+.4,3.3),(0,P+1.7,3.6),(0,P+2.8,3.1),(0,P+2.9,2.4)],[.20,.20,.19,.08]),FD,"hair",cell=.08)
    # the as-you-will staff
    s.grip();x,y,z=shaft(s,4.3,5.1,.17,RED,"gloss",grips=GOLD)
    for i,h in enumerate((-4.85,5.65)):s.add("weapon","end_%d"%i,union([limb((x,y+h-.62,z),(x,y+h+.62,z),.30,.30),ring((x,y+h-.62,z),.27,.10),ring((x,y+h+.62,z),.27,.10)],.03),GOLD,"metal",cell=.06)
    return s
