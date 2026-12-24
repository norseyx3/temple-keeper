"""Polyphemus, Camazotz, Heimdall, Quetzalcoatl"""
from smooth import *
from smooth_fourth import panel,plumes
from smooth_fifth import thin
from smooth_sixth import scales,step,fin
RED=(206,48,46);REDD=(132,28,42);TQ=(48,190,200)
def fur_(parts,k=.12):return union(parts,k)
@fig
def polyphemus():
    SK=(196,168,140);s=Person("polyphemus",SK,bulk=1.72,tall=1.0,hips=1.02,shoulder=2.85,fist=1.45);s.trim="zig";LE=(120,78,54);LD=(78,50,44);WO=(240,232,214);WD=(196,178,170);n,S,P=s.neck,s.sho,s.pel;HO=(232,214,178)
    s.arms();s.legs(boot=LE,high=1.9,hide=4.6);s.chest(SK,"skin");s.add("body","belly",both(grow(s.trunk,.10),ball((0,P+1.15,-.75),(1.55,1.45,1.35)),.35),SK,"skin",cell=.10)
    belt(s,LD,"leather",y1=.72,out=.34);s.add("body","buckle",union([ring((0,P+.40,-2.06),.42,.11,(90,0,0)),limb((-.38,P+.40,-2.10),(.38,P+.40,-2.10),.07,.07)],.03),IRON,"metal",cell=.07);skirt(s,"kilt",LE,LD,3.7,(2.6,1.95),(2.25,1.62),(9,.13),hem_col=None)
    s.add("body","patch",both(shell(tube((0,(P+.35+3.7)/2,0),(-(P+.35-3.7)/2,0,(P+.35-3.7)/2),(2.6,2.33,1.95),(2.25,1.96,1.62),.09,wave=(9,.13)),.12,.03),box((1.05,P-1.6,-1.8),(.55,.55,1.2),.12,(0,0,9)),.05),(168,124,82),"leather",cell=.08)
    # a sheepskin over his shoulders
    fl=[ball((math.sin(a)*2.35,S+.10-.55*max(math.cos(a),0)+.07*math.sin(a*5),-math.cos(a)*1.50+.12),(.78,.66,.70)) for a in np.arange(16)*math.pi/8]+[ball((math.sin(a)*1.9,S-.75+.1*math.sin(a*4),math.cos(a)*1.35+.35),(.75,.70,.62)) for a in(-.9,-.45,0,.45,.9)]+[ball((q*1.25,S+.55,.35),(.8,.45,.8)) for q in(1,-1)]
    s.add("body","fur",union(fl,.10),WO,"hair",to=WD,cell=.12);s.add("body","knot",union([limb((-.75,S-.95,-1.85),(.75,S-1.05,-1.90),.17,.17),ball((0,S-1.0,-1.98),(.30,.28,.20)),curve([(.1,S-1.1,-1.98),(.35,S-1.6,-1.95),(.25,S-2.1,-1.88)],[.13,.17,.05])],.05),LE,"leather",cell=.07)
    s.both("arm_%s","wrap",union([band(s.lower,s.wri+h,s.wri+h+.30,.13,(q,0)) for h,q in((.10,.10),(.50,-.08),(.90,.12))],.04),LE,"leather",cell=.08);s.both("shin_%s","lacing",union([band(s.calf,h,h+.16,.22,(q,0)) for h,q in((.95,.2),(1.45,-.2))],.02),LD,"leather",cell=.07)
    # one great eye in a broad, good-humoured face
    s.eye=n+1.42;fc=union([ball((0,n+1.40,.10),(1.20,1.22,1.18)),ball((0,n+.62,-.38),(1.02,.72,.80)),pair(ball((.52,n+.80,-.66),(.44,.38,.38)),0),ball((0,n+.30,-.80),(.40,.28,.28))],.45);s.face=cut(fc,ball((0,s.eye,-1.62),(.66,.60,.46)),.25)
    Z=lambda x,y:s.front(x,y);ez=Z(0,s.eye);nose=union([ball((0,n+.76,Z(0,n+.76)-.06),(.25,.19,.24)),pair(ball((.20,n+.72,Z(.2,n+.72)-.02),(.14,.12,.15)))],.08);f=union([s.face,nose,pair(cut(ball((1.20,n+1.05,.12),(.24,.42,.28),(0,-18,8)),ball((1.42,n+1.07,-.04),(.15,.25,.14)),.08))],.10);m=n+.42
    up=curve([(x,m+.07*(x/.4)**2+.05,Z(x,m)-.01) for x in(-.44,-.22,0,.22,.44)],[.03,.07,.08,.07,.03],3);lo=curve([(x,m+.07*(x/.4)**2-.08,Z(x,m-.08)-.03) for x in(-.36,-.18,0,.18,.36)],[.03,.09,.11,.09,.03],3);f=cut(union([f,up,lo],.05),curve([(x,m+.07*(x/.4)**2,Z(x,m)-.07) for x in(-.46,-.23,0,.23,.46)],[.02,.035,.035,.035,.02],3),.03)
    def face_(p,q,c):
        x,y,z=p.T;c=c+(A(206,128,112)-c)*(np.exp(-(((np.abs(x)-.72)/.26)**2+((y-n-.86)/.18)**2))*(z<-.3)*.45+np.exp(-((x/.24)**2+((y-n-.74)/.16)**2))*(z<-1.)*.45)[:,None];c=c+(A(150,112,104)-c)*(np.exp(-((np.hypot(x/.78,(y-s.eye)/.70)-1)/.22)**2)*(z<-.6)*.40)[:,None]
        return c+(A(110,66,60)-c)*(np.exp(-((y-m-.07*(x/.4)**2)/.028)**2)*(np.abs(x)<.46)*(z<-.8)*.8)[:,None]
    s.add("head","head",f,SK,"skin",cell=.075,paint=face_);s.skull=f;eb=ball((0,s.eye,ez+.26),(.60,.54,.44));s.add("head","eyes",eb,(238,230,218),"gloss",cell=.05,paint=s.look((206,134,50),.025,2.15,(248,240,226)))
    s.add("head","eyelid",union([both(ball((0,s.eye,ez+.26),(.66,.60,.50)),half((0,-1,0),-(s.eye+.30)),.03),both(ball((0,s.eye,ez+.26),(.65,.59,.49)),half((0,1,0),s.eye-.40),.03)],0),tuple(int(v*.90) for v in SK),"skin",cell=.055)
    s.add("head","brow",curve([(x,s.eye+.72-.16*(x/.6)**2,Z(x,s.eye+.70)-.05) for x in np.linspace(-.78,.78,7)],[.06,.14,.17,.18,.17,.14,.06]),(92,62,52),"hair",cell=.055);s.add("head","tusks",pair(curve([(.36,m-.02,Z(.36,m)-.02),(.39,m+.13,Z(.36,m)-.10),(.37,m+.34,Z(.36,m)-.08)],[.09,.085,.02])),HO,"gloss",cell=.035)
    s.add("head","horn",curve([(0,n+2.35,-.72),(0,n+2.85,-.98),(0,n+3.45,-.95)],[.34,.24,.03]),HO,"gloss",to=(250,240,216),cell=.06);s.add("head","horn_rings",union([ring((0,n+2.62+.24*i,-.88-.04*i),.27-.05*i,.045,(-20,0,0)) for i in range(2)],0),(196,168,130),"gloss",cell=.045)
    M=dict(mid=(0,n+1.4,.1));hr=[strand([(x,n+2.42,.05),(x*1.4,n+2.55,.55),(x*1.6,n+1.9,1.15),(x*1.5,n+.9,1.32),(x*1.8,n+.0,1.35)],.36,**M) for x in(-.75,-.25,.25,.75)]+strands([(.85,n+2.10,.35),(1.28,n+1.75,.62),(1.30,n+.9,.75),(1.45,n+.1,.80)],.32,**M);s.add("head","hair",hairdo(hr),(98,66,54),"hair",to=(70,46,44))
    # his favourite sheep rides along
    c=A(-2.35,S+1.05,.35);s.add("body","sheep",union([ball(c+A(math.sin(a)*.42,.10*math.cos(a*2),math.cos(a)*.58),(.42,.44,.42)) for a in np.arange(8)*math.pi/4]+[ball(c+A(0,.22,0),(.52,.46,.66))],.05),(250,246,238),"cloth",to=(214,204,212),cell=.075)
    s.add("body","sheep_head",union([ball(c+A(.05,.30,-.98),(.25,.28,.34)),pair_x(ball(c+A(.33,.36,-.82),(.20,.08,.12),(0,0,-24)),c[0]+.05)],.06),(72,58,64),"skin",cell=.045);s.add("body","sheep_eyes",pair_x(ball(c+A(.20,.38,-1.16),.06),c[0]+.05),(250,240,220),"gloss",cell=.025);s.add("body","sheep_curl",union([ball(c+A(.05+x,.58,-.86),.17) for x in(-.13,.13)]+[ball(c+A(.05,.68,-.80),.17)],.04),(250,246,238),"cloth",cell=.05)
    # a whole tree trunk for a club
    s.grip();x,y,z=s.at["weapon"];cl=union([limb((x,y-2.2,z),(x,y+1.2,z),.27,.34),limb((x,y+1.0,z),(x,y+6.2,z),.36,.92),ball((x,y+6.4,z),(.92,.62,.92)),limb((x+.5,y+4.3,z),(x+1.25,y+5.0,z-.1),.28,.17),limb((x-.4,y+5.2,z+.3),(x-1.05,y+5.6,z+.6),.26,.16),ball((x,y-2.3,z),.38)],.18)
    s.add("weapon","club",cl,(134,92,62),"wood",to=(104,68,50),cell=.10);s.add("weapon","club_cuts",union([ball((x+1.27,y+5.02,z-.1),(.10,.17,.17),(0,0,43)),ball((x-1.07,y+5.62,z+.62),(.10,.16,.16))],0),(226,190,140),"wood",cell=.05);s.add("weapon","club_bands",union([band(cl,y+h,y+h+.30,.08) for h in(2.4,5.55)],0),IRON,"metal",cell=.08)
    s.add("weapon","club_studs",union([ball((x+math.sin(a)*r,y+h+.15,z+math.cos(a)*r),.12) for h,r in((2.4,.62),(5.55,.92)) for a in np.arange(7)*math.tau/7],0),GOLD,"metal",cell=.05);s.add("weapon","club_wrap",band(cl,y-.8,y+.8,.05),LD,"leather",cell=.06);return s
def pair_x(sh,x):return union([sh,moved(mirror(sh),(2*x,0,0))],0)
@fig
def camazotz():
    F=(112,58,76);FD=(68,34,54);s=Person("camazotz",F,bulk=.98,slim=.45,hips=.86,shoulder=2.0,fist=1.05,tall=.96);s.trim="fret";T=(40,164,148);TD=(24,102,104);BO=(240,228,204);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(high=1.);s.chest(F,"hair");s.add("body","fur",union([ball((math.sin(a)*1.10,S+.02-.45*max(math.cos(a),0)+.05*math.sin(a*5),-math.cos(a)*.80+.08),(.48,.42,.46)) for a in np.arange(13)*math.tau/13],.10),FD,"hair",cell=.08)
    s.add("body","necklace",union([ball((math.sin(a)*.98,S-.62-.55*math.cos(a),s.front(math.sin(a)*.98,S-.62-.55*math.cos(a),s.trunk)-.14),(.13,.17,.11)) for a in np.linspace(-1.15,1.15,7) if abs(a)>.1],0),T,"gloss",cell=.045);sk=A(0,S-1.28,s.front(0,S-1.28,s.trunk)-.18)
    s.add("body","skull",cut(union([ball(sk,(.34,.32,.24)),box(sk+A(0,-.30,-.02),(.19,.15,.15),.06)],.08),union([ball(sk+A(q*.13,-.02,-.22),(.09,.10,.10)) for q in(1,-1)]+[ball(sk+A(0,-.17,-.22),(.04,.06,.06))],0),.02),BO,"gloss",cell=.04)
    belt(s,GOLD,out=.18);t=skirt(s,"loincloth",T,TD,P-1.6,(1.85,1.35),(1.52,1.08),(9,.09),hem_tall=.26);panel(s,t,.46,P-1.75,RED,REDD,((P-1.6,.22),));s.both("arm_%s","armlet",band(s.upper,S-1.65,S-1.35,.10),GOLD,"metal",cell=.07);bracers(s,GOLD,y1=.75);s.both("shin_%s","anklet",band(s.calf,.95,1.35,.12),GOLD,"metal",cell=.07)
    s.both("shin_%s","claws",union([curve([(s.hx*1.05+x,.32,-1.02),(s.hx*1.05+x*1.15,.34,-1.28),(s.hx*1.05+x*1.2,.10,-1.46)],[.12,.11,.02]) for x in(-.22,.04,.30)],0),BO,"gloss",cell=.045)
    # a leaf-nosed bat
    s.eye=n+1.52;s.face=union([ball((0,n+1.42,.08),(1.10,1.08,1.06)),ball((0,n+.92,-.72),(.62,.50,.56)),pair(ball((.50,n+1.02,-.52),(.42,.42,.44)),0)],.30);Z=lambda x,y:s.front(x,y);m=n+.70
    fc=cut(s.face,union([pair(ball((.50,s.eye,-1.22),(.30,.26,.24))),curve([(x,m+.10*(x/.4)**2,Z(x,m)-.02) for x in(-.42,-.2,0,.2,.42)],[.02,.05,.06,.05,.02],3)],0),.08)
    def tone(p,q,c):x,y,z=p.T;c=c+(A(176,104,108)-c)*(np.exp(-((x/.62)**2+((y-n-.92)/.42)**2))*(z<-.5)*.75)[:,None];return c+(A(58,22,40)-c)*(np.exp(-((y-m-.10*(x/.4)**2)/.05)**2)*(np.abs(x)<.44)*(z<-.8)*.9)[:,None]
    s.add("head","head",fc,F,"skin",cell=.065,paint=tone);s.skull=s.face
    s.add("head","leaf",thin(union([curve([(0,n+1.00,Z(0,n+1.05)-.04),(0,n+1.40,Z(0,n+1.40)-.12),(0,n+1.98,Z(0,n+1.80)-.16)],[.20,.24,.03]),pair(ball((.15,n+1.02,Z(.15,n+1.02)-.02),(.16,.13,.13)))],.08),Z(0,n+1.2)-.06,1.4),(214,112,112),"skin",cell=.045);s.add("head","nostrils",pair(ball((.12,n+1.03,Z(.12,n+1.02)-.15),(.045,.06,.05))),(70,26,40),"skin",cell=.025)
    ex=.50;ez=Z(ex,s.eye);R=A(.27,.25,.20);an=(0,-14,0);s.add("head","eyes",pair(ball((ex,s.eye,ez+.15),R,an)),(240,220,190),"gloss",cell=.045,paint=s.look((236,150,44),ex,1.12,(250,226,176)));s.add("head","eyelid",pair(both(ball((ex,s.eye,ez+.15),R+.05,an),half((.22,-1,0),-(s.eye+.12)+.22*ex),.02)),FD,"skin",cell=.04)
    s.add("head","fangs",pair(curve([(.20,m+.01,Z(.2,m)-.03),(.205,m-.14,Z(.2,m)-.06),(.20,m-.32,Z(.2,m)-.02)],[.075,.06,.01])),(252,246,232),"gloss",cell=.028)
    fr=union([both(grow(ball((0,n+1.42,.08),(1.10,1.08,1.06)),.12),half((0,-.3,-1),.12-.3*(n+1.4)),.15)]+[lock([(q*.95,n+.95,-.35),(q*1.18,n+.45,-.35),(q*1.05,n-.05,-.50)],.36,.05) for q in(1,-1)]+[lock([(x,n+2.35,-.35),(x*1.4,n+2.72,-.45),(x*1.9,n+2.95,-.20)],.28,.05) for x in(-.3,0,.3)],.12);s.add("head","fur",fr,FD,"hair",cell=.075)
    for k,g in((1,"right"),(-1,"left")):
        P_=[(k*.78,n+2.05,.10),(k*1.20,n+2.95,.12),(k*1.42,n+3.85,.20),(k*1.62,n+4.75,.35)];ea=thin(curve(P_,[.42,.62,.46,.04]),.15,1.8);inn=thin(moved(curve(P_,[.24,.42,.28,.02]),(0,-.05,-.25)),-.10,1.8)
        s.add("head","ear_"+g,cut(ea,moved(inn,(0,0,-.10)),.08),F,"skin",to=F,cell=.065);s.add("head","ear_in_"+g,both(moved(inn,(0,0,.03)),grow(ea,-.03),.03),(224,116,116),"skin",cell=.06)
    s.add("head","crown",ring((0,n+2.10,.06),1.20,(.12,.20),(-6,0,0)),GOLD,"metal",cell=.07);s.add("head","crown_jade",ball((0,n+2.22,-1.24),(.24,.24,.13)),T,"gloss",cell=.05)
    for i in range(5):a=(i-2)*.26;d=A(math.sin(a),math.cos(a),0);b=A(0,n+2.15,.55+.05*(i%2));l=2.35-.22*abs(i-2);s.add("head","plume_%d"%i,thin(curve([b+d*.5,b+d*l*.6+A(0,0,.1),b+d*l+A(0,-.05,.55)],[.15,.31,.05]),b[2],2.),[T,(60,120,176)][i%2],"cloth",to=GOLD,fade=.35,cell=.065)
    # wings: long fingers with skin between them
    for k,g in((1,"right"),(-1,"left")):
        o=A(k*.70,S-.30,1.15);s.at["wing_"+g]=o;w=o+A(k*1.9,1.9,.55);tp=[w+A(k*2.2,.10,.35),w+A(k*2.35,-2.2,.50),w+A(k*1.35,-4.1,.45),w+A(k*-.25,-5.0,.30)]
        bone=[curve([o,o+A(k*1.0,1.25,.2),w],[.24,.20,.17])]+[curve([w,(w+t)/2+A(k*.16,.14,.10),t],[.15,.11,.03]) for t in tp]+[curve([w,w+A(k*.05,.45,-.1),w+A(k*-.10,.85,-.05)],[.13,.10,.02])]
        s.add("wing_"+g,"wing_bones_"+g,union(bone,.06),FD,"skin",cell=.075);L=[o+A(k*.15,-1.9,.12)]+tp[::-1];mem=[];a0=[o]+[w]*4
        def tri(a,b,c,th=.11):   # a thin three-cornered skin
            nn_=np.cross(b-a,c-a);nn_=nn_/length(nn_);E=[(np.cross(nn_,v-u)/length(v-u),u) for u,v in((a,b),(b,c),(c,a))];f=lambda p:np.maximum(np.abs((p-a)@nn_)-th,-np.min([(p-u)@e for e,u in E],0));P0=np.stack([a,b,c]);return Sh(f,P0.min(0)-.15,P0.max(0)+.15)
        T_=[tri(o,w,L[0]),tri(L[0],w,L[1])]+[tri(w,L[i],L[i+1]) for i in range(1,4)];sk_=union(T_,.10);hol=[ball((L[i]+L[i+1])/2+((L[i]+L[i+1])/2-w)*.13,(length(L[i]-L[i+1])*.40,)*3) for i in range(0,4)]
        s.add("wing_"+g,"wing_skin_"+g,cut(sk_,union(hol,0),.05),(178,58,72),"skin",to=(112,34,62),cell=.075)
    # a sacrificial flint: a leaf of chipped stone with a wrapped grip
    s.grip();x,y,z=s.at["weapon"];s.add("weapon","blade",Sh((lambda u:lambda p:u((p-A(x,0,0))*A(2.6,1,1)+A(x,0,0))/1.8)(both(curve([(x,y+.7,z),(x,y+2.1,z-.1),(x,y+3.9,z+.05)],[.34,.62,.04]),slab(y+.6,y+9),.04)),A(x-.4,y+.5,z-.8),A(x+.4,y+4.1,z+.8)),(206,172,140),"stone",to=(170,92,80),cell=.055)
    s.add("weapon","handle",limb((x,y-1.0,z),(x,y+.75,z),.18,.20),(120,60,50),"leather",cell=.055);s.add("weapon","fittings",union([ball((x,y-1.12,z),.25),ring((x,y+.72,z),.21,.09)],0),GOLD,"metal",cell=.05);s.add("weapon","turquoise",union([ball((x+q*.20,y+.72,z),.10) for q in(1,-1)],0),T,"gloss",cell=.03);return s
@fig
def heimdall():
    SK=(220,164,126);s=Person("heimdall",SK,bulk=1.40,hips=.97,shoulder=2.35,fist=1.16);s.trim="braid";W=(240,238,244);WD=(188,190,214);PL=(214,218,234);n,S,P=s.neck,s.sho,s.pel;H=(238,206,130);HD=(196,144,78);RB=[(226,76,74),(240,146,62),(246,210,84),(100,190,106),(74,140,220),(140,98,206)]
    s.arms();s.legs(skin=(150,146,168),boot=PL,kind="metal",high=2.8,hide=4.7);s.chest(W,"cloth");cu=both(grow(s.trunk,.15),slab(P+.55,S-.06),.12);cu=cut(cu,union([limb((0,S-1.5,-2.0),(0,P+.8,-2.0),.09,.07)]+[curve([(q*.10,P+1.25+h,-2.),(q*.75,P+1.05+h,-2.),(q*1.45,P+1.35+h,-1.6)],[.05,.06,.03]) for q in(1,-1) for h in(0,.55)],.03),.12)
    s.add("body","cuirass",cu,PL,"metal",cell=.09);s.add("body","cuirass_rims",both(grow(s.trunk,.21),union([slab(P+.52,P+.72),slab(S-.34,S-.14)],0),.05),GOLD,"metal",cell=.08);s.add("body","eye_mark",union([ball((0,S-1.15,s.front(0,S-1.15,cu)-.02),(.62,.28,.10)),],0),GOLD,"metal",cell=.05);s.add("body","eye_gem",ball((0,S-1.15,s.front(0,S-1.15,cu)-.12),(.22,.22,.12)),(120,220,250),"glow",cell=.045)
    belt(s,(150,104,66),"leather",y1=.70,out=.27);s.add("body","buckle",disc((0,P+.38,-1.78),.42,.12,.09,(90,0,0)),GOLD,"metal",cell=.06);t=skirt(s,"tunic",W,WD,4.2,(2.3,1.70),(1.92,1.34),(11,.10),hem_tall=.34)
    s.add("body","tassets",pair(both(shell(t,.17,.02),union([box((1.35,P-1.0,-1.2),(.62,1.05,1.0),.15,(0,-30,4))],0),.06)),PL,"metal",cell=.09);pauldrons(s,PL,r=1.18,rim=GOLD,drop=.42);s.both("arm_%s","pauldron_crest",both(shell(ball((s.sx+.08,S-.12,0),(1.09,1.01,1.09)),.09,.02),box((s.sx+.3,S+.4,0),(.9,1.2,.16),.05),.03),GOLD,"metal",cell=.07);bracers(s,PL,y1=1.5);s.both("arm_%s","bracer_rims",union([band(s.lower,s.wri+h,s.wri+h+.18,.18) for h in(.06,1.34)],0),GOLD,"metal",cell=.07)
    # Bifrost, worn as a cloak
    s.cape_trim=None;w=1.08;y=S+.2;low_=1.4;cp=union([curve([(x*.8*w,y,.8),(x*1.0*w,y-2.2,1.45),(x*1.15*w,(y+low_)/2-1.,1.85),(x*1.3*w,low_,2.35)],[.32,.42,.46,.40]) for x in(-1.35,-.45,.45,1.35)],1.2)
    def bow(p,m,c):
        v=np.clip((p[:,0]/(1.25+.115*(S-p[:,1]))+1.0)/2,0,.999)*6;i=v.astype(int);f=v-i;C=np.array(RB,float);col=C[i]+(C[np.minimum(i+1,5)]-C[i])*step(.86,1.,f)[:,None];l=np.clip(c.mean(1)/max(np.median(c.mean(1)),1),.6,1.25)[:,None];return col*l
    s.fold=s.sho-(s.sho-low_)*.5;s.cape_lo,s.cape_hi=low_-.4,cp.hi[1];s.joint("cape","body",(0,s.sho+.15,.95));s.joint("cape_tip","cape",(0,s.fold,1.5));s.add("cape","cape",both(cp,slab(s.fold-.3,99),.03),(230,230,236),"cloth",cell=.15,paint=bow);s.add("cape_tip","cape_tip",both(cp,slab(-99,s.fold+.3),.03),(230,230,236),"cloth",cell=.15,paint=bow)
    r=[ball((math.sin(a)*1.85,S+.20+.07*math.sin(a*3),-math.cos(a)*1.18+.15),(.60,.46,.56)) for a in np.arange(14)*math.pi/7 if math.cos(a)<.75];s.add("body","fur",union(r,.12),(250,246,240),"hair",to=(204,200,220),cell=.10)
    s.head(brows=(2.0,.06,.02,1.08),iris=(232,176,60),brow=HD,jaw=1.12,wide=1.04,smile=.05,nose=1.2,age=.7)
    bd=union([ball((0,n+.34,-.72),(.82,.60,.52)),pair(ball((.83,n+.72,-.40),(.33,.62,.45)),.1)],.2);s.add("head","beard",whiskers(n,bd,1.25,.04,.72,.34,(.35,.12,.45)),H,"hair",to=HD,cell=.075);s.add("head","moustache",pair(lock([(.03,n+.85,-1.35),(.46,n+.76,-1.30),(.86,n+.46,-1.04),(1.0,n+.56,-.85)],.155,.04)),H,"hair",cell=.055)
    M=dict(mid=(0,n+1.4,.1));hr=[scalp(s.cap(.10,.62),(0,n+2.6,-.6))]+strands([(.98,n+1.75,-.42),(1.20,n+1.2,-.40),(1.14,n+.55,-.45),(1.28,n+.0,-.50)],.24,**M)+strands([(1.05,n+1.5,.45),(1.22,n+.8,.70),(1.12,n-.1,.85),(1.30,n-.8,.95)],.38,**M)+strands([(.45,n+1.5,1.12),(.50,n+.6,1.32),(.42,n-.4,1.40),(.55,n-1.2,1.50)],.42,**M);s.add("head","hair",hairdo(hr),H,"hair",to=HD)
    he=both(ball((0,n+1.60,.10),(1.38,1.40,1.42)),slab(n+1.92,n+9),.10);s.add("head","helm",he,PL,"metal",cell=.08);s.add("head","helm_rim",ring((0,n+1.99,.10),1.36,(.12,.18),(4,0,0),(1.,1.04)),GOLD,"metal",cell=.07);s.add("head","helm_ridge",curve([(0,n+2.12,-1.36),(0,n+2.78,-.88),(0,n+3.08,.1),(0,n+2.78,1.0),(0,n+2.1,1.46)],[.13,.16,.17,.16,.12]),GOLD,"metal",cell=.065)
    # a ram's horns: he was called the ram, and the white god
    hp=[(1.10,n+2.25,-.25),(1.42,n+2.62,.45),(1.62,n+2.15,1.15),(1.75,n+1.25,1.12),(1.88,n+.82,.40),(2.02,n+1.15,-.30),(2.14,n+1.62,-.18),(2.18,n+1.72,.12)]
    s.add("head","horns",pair(curve(hp,[.32,.36,.35,.32,.27,.20,.12,.04],5)),(236,214,172),"gloss",to=(206,170,120),cell=.06,paint=lambda p,m,c:c*(1-.16*step(.35,.8,np.sin(np.arctan2(p[:,1]-n-1.7,p[:,2]-.45)*18)))[:,None])
    # his sword, and Gjallarhorn at his side
    s.grip();x,y,z=s.at["weapon"];s.add("weapon","blade",union([thin(both(both(box((x,y+4.6,z),(.42,3.9,.42),.05),Sh(lambda p:np.abs(p[:,0]-x)*.9+(p[:,1]-(y+8.3))*.55,(x-1,y,z-1),(x+1,y+9,z+1)),.04),slab(y+.7,y+9),.03),z,3.6)],0),(222,230,246),"metal",cell=.07);s.add("weapon","fuller",box((x,y+3.8,z),(.09,2.6,.15),.05),(150,226,250),"glow",cell=.05)
    s.add("weapon","hilt",limb((x,y-1.1,z),(x,y+.6,z),.17,.18),(150,104,66),"leather",cell=.055);s.add("weapon","guard",union([curve([(x-1.1,y+.95,z),(x-.5,y+.68,z),(x+.5,y+.68,z),(x+1.1,y+.95,z)],[.12,.17,.17,.12]),ball((x,y+.70,z),(.30,.26,.25)),ball((x,y-1.28,z),(.28,.26,.28))],.05),GOLD,"metal",cell=.06)
    c=A(-s.hand[0]-.05,s.wri-.55,-.65);gh=[c+A(0,.25,.95),c+A(-.05,-.25,.35),c+A(-.05,-.10,-.75),c+A(0,.75,-1.55),c+A(.05,1.85,-1.85)];hn=curve(gh,[.12,.20,.32,.46,.64]);s.add("arm_left","horn",cut(hn,ball(gh[-1]+A(.02,.62,-.08),(.52,.75,.52)),.05),(240,222,182),"gloss",to=(206,166,112),cell=.07);s.add("arm_left","horn_bands",union([ring(gh[-1]+A(.02,.10,-.03),.62,.12,(-14,0,0)),ring(gh[3],.47,.09,(-40,0,0)),ball(gh[0],.17)],0),GOLD,"metal",cell=.06);return s
@fig
def quetzalcoatl():
    SK=(56,164,150);SD=(32,112,122);s=Person("quetzalcoatl",SK,bulk=1.02,slim=.35,hips=.86,shoulder=2.0,fist=1.0);s.trim="fret";G=(52,176,108);GD=(24,112,92);W=(248,240,226);BE=(240,218,150);n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=GOLD,high=.9,hide=4.2);s.chest(SK,"skin");sc=scales(.30,.80)
    for k in(1,-1):
        g="right" if k>0 else "left";M_=(lambda u:u) if k>0 else mirror
        s.add("arm_"+g,"arm_scales_"+g,M_(both(grow(union([s.upper,s.lower],.12),.03),slab(s.wri+.3,S+.8),.05)),SK,"skin",to=SD,cell=.075,paint=sc);s.add("shin_"+g,"shin_scales_"+g,M_(both(grow(s.calf,.03),slab(1.1,3.9),.05)),SK,"skin",to=SD,cell=.075,paint=sc)
    s.add("body","belly",both(grow(s.trunk,.05),ball((0,(S+P)/2,-1.5),(.86,2.2,1.15)),.10),BE,"skin",cell=.08,paint=lambda p,m,c:c*(1-.20*step(.32,.44,np.abs((p[:,1]*2.6)%1-.5)))[:,None])
    collar(s,(GOLD,RED,TQ,GOLD),1.55);s.add("body","wind_jewel",union([ring((0,S-1.50,s.front(0,S-1.5,grow(s.trunk,.18))-.02),.36,.12,(82,0,0)),ball((0,S-1.50,s.front(0,S-1.5,grow(s.trunk,.18))-.04),(.17,.17,.12))]+[ball((.44*math.sin(a),S-1.5+.44*math.cos(a),s.front(0,S-1.5,grow(s.trunk,.18))),(.13,.13,.10)) for a in np.arange(5)*math.tau/5],.03),(252,240,226),"gloss",cell=.045)
    belt(s,GOLD,out=.20);t=skirt(s,"kilt",W,(214,204,196),3.9,(1.95,1.38),(1.62,1.05),(13,.09),hem_col=RED,hem_tall=.32);panel(s,t,.50,3.4,G,GD,((3.55,.26),(P-1.2,.22)));bracers(s,GOLD,y1=.95);s.both("arm_%s","cuff_plumes",union([curve([(s.sx+.28+math.cos(a)*.36,s.wri+1.0,-.35+math.sin(a)*.36),(s.sx+.26+math.cos(a)*.62,s.wri+1.5,-.25+math.sin(a)*.62),(s.sx+.24+math.cos(a)*.80,s.wri+2.1,-.15+math.sin(a)*.80)],[.10,.17,.03]) for a in np.arange(9)*math.tau/9],.02),RED,"cloth",cell=.055)
    # the feathered serpent's head: a blunt muzzle, a red tongue, a ruff of plumes
    s.eye=n+1.55;s.face=union([ball((0,n+1.45,.10),(1.05,1.05,1.12)),limb((0,n+.2,.1),(0,n+1.0,.05),.62,.76),ball((0,n+1.12,-.92),(.72,.46,.84)),ball((0,n+1.10,-1.45),(.55,.36,.42)),ball((0,n+.68,-.78),(.60,.26,.80)),pair(ball((.60,n+1.85,-.62),(.34,.22,.46),(0,0,-14)),.1)],.22);Z=lambda x,y:s.front(x,y);m=n+.84
    fc=cut(s.face,union([curve([(q*.02,m-.02,-2.0),(q*.52,m-.0,-1.55),(q*.74,m+.05,-.95),(q*.80,m+.16,-.45)],[.05,.05,.045,.02]) for q in(1,-1)],0),.04);bl=scales(.26,.82,BE,lambda p,q:step(m+.02,m-.10,p[:,1])*step(.45,.1,p[:,2]))
    s.add("head","head",fc,SK,"skin",cell=.07,paint=bl);s.skull=s.face;s.add("head","nostrils",pair(ball((.20,n+1.30,-1.80),(.075,.06,.06))),(20,62,72),"skin",cell=.03)
    ex=.80;an=(0,-52,0);ey=A(.70,s.eye,-.72);d_=A(math.sin(math.radians(52)),0,-math.cos(math.radians(52)));s.add("head","eyes",pair(ball(ey,(.24,.23,.18),an)),(250,206,84),"gloss",to=(240,140,50),cell=.04);s.add("head","pupil",pair(ball(ey+d_*.135,(.055,.17,.06),an)),(28,20,30),"gloss",cell=.024);s.add("head","glint",pair(ball(ey+d_*.19+A(.02,.08,0),.03)),(250,246,238),"glow",cell=.018)
    s.add("head","eyelid",pair(both(ball(ey,(.29,.28,.23),an),half((0,-1,0),-(s.eye+.10)),.02)),SD,"skin",cell=.04);s.add("head","fangs",pair(curve([(.34,m+.02,-1.66),(.35,m-.12,-1.70),(.34,m-.27,-1.66)],[.07,.055,.01])),(252,246,232),"gloss",cell=.028);s.add("head","tongue",union([limb((0,m-.02,-1.7),(0,m-.10,-2.15),.075,.06)]+[limb((0,m-.10,-2.13),(q*.13,m-.16,-2.42),.05,.02) for q in(1,-1)],.02),(224,62,72),"skin",cell=.035)
    s.add("head","band",band(union([s.face,ball((0,n+1.62,.1),(1.12,1.0,1.12))],.1),n+2.00,n+2.24,.07,(0,-.05),.04),GOLD,"metal",cell=.06);s.add("head","band_gem",ball((0,n+2.14,-1.10),(.20,.20,.12)),RED,"gloss",cell=.045)
    for i in range(9):a=(i-4)*.33;d=A(math.sin(a),math.cos(a),0);b=A(0,n+1.95,.42+.07*(i%2));l=3.1-.17*abs(i-4);s.add("head","plume_%d"%i,thin(curve([b+d*.8,b+d*l*.62+A(0,0,.15),b+d*l+A(0,-.05,.85)],[.17,.36,.05]),b[2],2.),[G,(36,150,150)][i%2],"cloth",to=(212,226,96),fade=.25,cell=.07)
    s.add("head","ruff",union([thin(curve([(math.sin(a)*.95,n+1.25+math.cos(a)*.9,.45),(math.sin(a)*1.45,n+1.2+math.cos(a)*1.25,.75),(math.sin(a)*1.75,n+1.1+math.cos(a)*1.5,1.15)],[.18,.24,.04]),.75,1.5) for a in np.linspace(1.45,math.tau-1.45,11)],.03),RED,"cloth",to=REDD,cell=.065)
    s.top=n+2.7
    for k,g in((1,"right"),(-1,"left")):   # quetzal wings, folded
        o=A(k*.50,S-.30,1.10);s.at["wing_"+g]=o;plumes(s,g,k,o,(("long",7,1.25,6.6,.44,-.05,(40,150,140),(24,84,112)),("mid",6,.95,4.2,.42,.26,G,GD),("small",6,.7,2.1,.40,.50,RED,REDD)))
    s.at["tail"]=A(0,P-.55,1.0);s.at["tail_tip"]=A(0,P-2.9,3.9);un=lambda p,q:step(-.2,-.6,q[:,1]);s.add("tail","tail_a",curve([(0,P-.5,.6),(0,P-1.3,1.7),(0,P-2.4,2.8),(0,P-2.95,3.9)],[.62,.52,.42,.34]),SK,"skin",to=SD,cell=.08,paint=scales(.28,.80,BE,un))
    s.add("tail_tip","tail_b",curve([(0,P-2.93,3.85),(0,P-3.0,4.9),(0,P-2.2,5.7)],[.34,.27,.18]),SK,"skin",to=SD,cell=.075,paint=scales(.26,.80,BE,un));s.add("tail_tip","tail_plumes",union([curve([(0,P-2.3,5.6),(x*.6,P-1.75+.1*abs(x),6.15),(x*1.3,P-1.0-.35*abs(x),6.75)],[.13,.24,.04]) for x in(-.9,-.45,0,.45,.9)],.03),G,"cloth",to=(212,226,96),cell=.065)
    # a staff that curls like the wind
    s.grip();x,y,z=shaft(s,4.8,5.4,.14,(120,74,54));c=A(x,y+6.75,z);cu=[c+A(math.sin(t)*r,-math.cos(t)*r,0) for t,r in zip(np.linspace(0,7.6,18),np.linspace(1.25,.34,18))];s.add("weapon","curl",curve([(x,y+5.2,z)]+cu,[.16]+list(np.linspace(.22,.09,18)),4),TQ,"gloss",to=(36,110,170),cell=.06);s.add("weapon","wind_heart",ball(c,(.30,.30,.26)),(214,255,244),"glow",cell=.05)
    s.add("weapon","staff_plumes",union([curve([(x,y+5.2,z),(x+q*.45,y+4.75,z+.15),(x+q*.62,y+3.8,z+.25)],[.12,.20,.03]) for q in(1,-1)]+[curve([(x,y+5.2,z+.1),(x,y+4.6,z+.45),(x,y+3.6,z+.55)],[.12,.20,.03])],.03),G,"cloth",to=GD,cell=.06);return s
