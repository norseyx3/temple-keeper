# What each part of a champion is made of, and how that is painted and shaped. sculpt.py calls it for every part of a box model.
# A part's name says what it is (robe: cloth, beard: hair, helm: metal ...). Each side of a box gets a patch of its own on a new, larger
# sheet and is painted there from where it is on the part, so that folds, strands and seams run on round the corners.
import re
import numpy as np
KIND=[   # the first that fits a name wins
    ("flame",r"^(fire|flame|lick|burn|[tl]_fire|glow_|hot$|core$)"),
    ("fur",r"^(boar(?!_(eye|nose|pelt|bristle|snout))|rabbit|ram_|owl$|skin$|goose|duck_(neck|head)|lamb(?!_tuft))"),
    ("metal",r"^(ice_|flake_|lens_|glass_|orb$|wheel_|cap_gem|jewel|bead$|wind_gem|goggle|sun_boss)"),
    ("hair",r"^(bun_(right|left)$|own_hair)"),
    ("skin",r"^(head|arm|leg|torso|neck|hand|foot|thigh|ear|nose|belly|chest|cheek|chin|jaw|thumb|toe|shin|hips|shoulders|lip|face|horse_head|horse_neck|muzzle|snout|barrel|shank|fist)"),
    ("feather",r"^(wing|feather|petal|leaf|tail_plume|leaves|plume_f|swan_(?!bill|eye)|goose_(?!neck|head)|owl_wing|earfin|fin|disc_wing|bloom|flower|lotus|tulip|fluke|staff_feather|butterfly|dorsal|gill|laurel|vine|blossom|cane)"),
    ("hair",r"^(hair|beard|mane|tail_a|tail_b|horse_tail|crest|helm_crest|braid|plait|curl|bun$|topknot|ruff|fur|pelt|moustache|brow$|wig|own_hair|tuft|lock|fleece|bristle|fringe|collar_fur|lamb|boar_pelt|whorl|wool|heart_plume|plume|straw|tassel|mantle_fur|mink)"),
    ("cloth",r"^(robe|skirt|kilt|gown|cape|cloak|tunic|chiton|dress|apron|sash|sleeve|hood|coat|tabard|shawl|scarf|cloth|loin|veil|mantle|hem|train|drape|underskirt|overskirt|flounce|tie|kerchief|cowl|ribbon|fold|wrap|flap|lapel|vest|waistcoat|straw_skirt|breeches|gauze|bale|pack|down|cap$|hat$|headdress|lappet|collar|neck_skin|tail_skirt|panel|buttons|stole|blindfold)"),
    ("metal",r"^(crown|helm|cuirass|pauldron|blade|bident|trident|shield|hammer|ring|buckle|spear_tip|tip|diadem|circlet|tiara|halo|hoop|greave|spaulder|armour|mail|guard|sickle|sword|rapier|mjolnir|maul|forge|grate|brace|bell|coin|gem|sun|moon|star|disc|discus|cobra|ankh|necklace|brooch|bolt|flash|chisel|point|spike|horn_band|band|cuff|anklet|gaunt|glove|key|chain|link|goggle|lyre|crescent|wand_ring|staff_head|boss|pommel|hilt|knife(?!_grip)|stinger|cup|l_cup|l_rod|t_rod|t_cup|loop|fork|prow|bar|tongs|nib|pen_nib|collar_metal|chest_plate|plate|vane|spool_rim|eye_ring|oar_blade|rim)"),
    ("wood",r"^(staff|shaft|bow|haft|handle|club|pole|stick|grip|post|trunk|stump|pestle|mortar|boat|oar|stern|hull|gunwale|spindle|reed|root|branch|broom|rod|lantern_rod|drum|spool|palm_knife|was_fork|javelins|tripod|plank|lute|antler|horn|tusk|fang|claw|tooth|teeth|beak|bill|spine|rib|bones|skull|stock|conch|shell|shuttle|tine|hoof)"),
    ("leather",r"^(belt|strap|baldric|quiver|boot|book|cover|bellows|tumpline|saddle|bag|scroll|case|pouch|bind|cord|rope|lash|skin_)"),
    ("scale",r"^(snake|tail|scutes|python|coil|gill|throat|under_jaw|maw|serpent|dragon|fish|cobra_|python_head|boar$)"),
]
HIDE={"asag":"stone","fafnir":"scale","tiamat":"scale","hun_batz":"fur","wukong":"fur","tuer_shen":"fur"}
SNAKE_AT=np.array([[2.2,2.3,-2.2],[-2.2,2.3,-2.2],[0,3.4,-1.4],[3.5,.4,0],[-3.5,.4,0],[1.9,2.2,2.5],[-1.9,2.2,2.5],[2.7,-1.8,2.4],[-2.7,-1.8,2.4]])   # where the heads of Medusa's snakes are
AS={"ek_chuah.knot":"hair","fafnir.fore_right":"scale","fafnir.fore_left":"scale","fafnir.thigh_right":"scale","fafnir.thigh_left":"scale","medusa.hips":"scale","medusa.cobra":"scale","baba_yaga.tail":"cloth","barbatos.tail_right":"cloth","barbatos.tail_left":"cloth","loki.tail_right":"cloth","loki.tail_left":"cloth","tuer_shen.tail":"fur","wukong.tail":"fur","hun_batz.tail":"fur","lilith.mouth":"skin"}   # where a name misleads   # who has no bare skin: what their body is instead
FIRMS={"flame":.6,"stone":1.3,"fur":.55,"skin":.55,"feather":.7,"hair":.8,"cloth":.6,"metal":1.7,"wood":.8,"leather":1.2,"scale":.6,"plain":.9}
HEM={   # woven borders, one for each part of the world: a small stitch pattern that repeats along the band
    "key":["111111.","1.....1","1.111.1","1.1.1.1","1.1...1","1.11111","1......"],"steps":["...1...","..111..",".11.11.","11...11","1..1..1","..111..",".11111."],"bars":["11.11.1","11.11.1","11.11.1",".......","1111111",".......","11.11.1"],
    "cloud":["..111..",".1...1.","1..1..1","1.1.1.1","1...1..",".1.1..1","..1..1."],"knot":["11...11",".11.11.","..111..","...1...","..111..",".11.11.","11...11"],"diamond":["...1...","..1.1..",".1.1.1.","1.111.1",".1.1.1.","..1.1..","...1..."]}
LAND=[("key","Greece Gaul"),("steps","Maya Mexica"),("bars","Egypt Babylon Sumer Persia Genesis Jewish"),("cloud","China Japan"),("knot","Norse North Ireland"),("diamond","Slavs Faust Lesser")]
def hem(land):return next((np.array([[c=="1" for c in r] for r in HEM[k]],float) for k,w in LAND if any(x in land for x in w.split())),None)
def kind(name):
    for k,p in KIND:
        if re.match(p,name):return k
    return "plain"
def wave(x):return np.sin(x)
def hsh(i,s=0.):
    v=np.sin(np.asarray(i,float)*127.1+s*311.7)*43758.5453;return v-np.floor(v)
def noise(x,s=0.):
    i=np.floor(x);f=x-i;f=f*f*(3-2*f);return hsh(i,s)*(1-f)+hsh(i+1,s)*f
def step(a,b,x):
    t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
DYE={("fafnir","jaw"):np.array([.42,.8,.95]),("barbatos","beard"):np.array([.52,.46,.44]),("barbatos","hair"):np.array([.52,.46,.44]),("patroclus","hair"):np.array([.5,.4,.36]),("patroclus","curl"):np.array([.5,.4,.36])}   # colours that were too close to the skin
def tone(c,s):   # darker leans to violet, lighter to warm
    s=s[...,None];d=np.clip(-s,0,1);l=np.clip(s,0,1);g=c@np.array([.3,.59,.11]);rich=np.clip(g[...,None]+(c-g[...,None])*1.18,0,1)
    lit=rich*1.34+np.array([.13,.11,.05])*(.4+.6*g[...,None])+np.clip(1-g*3.4,0,1)[...,None]*(np.array([.09,.1,.16])+c*.8);lit=lit/np.maximum(1,lit.max(-1,keepdims=True))
    warm=np.clip((c[...,0]-c[...,2])*2-.5,0,1)[...,None]*np.clip((c[...,1]-.45*c[...,0])*4,0,1)[...,None];dark=np.array([.5,.42,.6])*(1-warm)+np.array([.68,.44,.32])*warm   # gold and tan go brown in the shade, not green
    return c*(1-d-l)+d*rich*dark+l*lit
class Part:
    def __init__(s,name,V,seed=0,who=""):
        V=np.asarray(V);s.name=name;s.kind=kind(name);s.kind=HIDE.get(who,s.kind) if s.kind=="skin" or who=="asag" and s.kind=="plain" else s.kind;s.kind=AS.get(who+"."+name,s.kind);s.lo,s.hi=V.min(0)*16,V.max(0)*16;s.c=(s.lo+s.hi)/2;s.h=np.maximum((s.hi-s.lo)/2,1e-3);s.seed=seed
        z=s.h;s.ax=1 if s.kind in("cloth","skin") or z[1]>=.6*max(z) else int(np.argmax(z));o=[i for i in range(3) if i!=s.ax];s.o=o
        s.flat=min(z[o[0]],z[o[1]])<.3*max(z[o[0]],z[o[1]]);s.wide=o[0] if z[o[0]]>=z[o[1]] else o[1];s.r=(z[o[0]]+z[o[1]])/2;s.long=2*z[s.ax];s.main=None
    def along(s,P):return np.clip((P[...,s.ax]-s.lo[s.ax])/(2*s.h[s.ax]),0,1)       # 0 at the foot of the part, 1 at its top
    def round_(s,P):   # how far round the part, in steps of the old art's pixels
        if s.flat:return P[...,s.wide]-s.c[s.wide]
        q=(P-s.c)/s.h;return np.arctan2(q[...,s.o[0]],-q[...,s.o[1]])*s.r
    def turns(s,every):   # a number of folds or strands that meets itself behind
        if s.flat:return 2*np.pi/every
        n=max(3,round(2*np.pi*s.r/every));return n/s.r
    def folds(s,P):
        a=s.round_(P);t=s.along(P);k=s.turns(3.1 if s.r>3 else 2.4);n=.9*np.sin(a*k/2*2+s.seed) if False else 0
        f=np.sin(a*k+.55*np.sin(t*2.6+s.seed)+n+s.seed);deep=.25+.75*(1-t)**.8
        return f,deep
    def strands(s,P):
        a=s.round_(P);t=s.along(P);w=1.25 if s.r>1.6 else .8;k=s.turns(w)/(2*np.pi);x=(a+(0 if s.flat or s.r<1.7 else .3*np.sin(2*a+s.seed)+.16*np.sin(3*a+s.seed*2)))*k+(.34 if s.r>1.7 else .24)*np.sin(t*s.long*.5+s.seed);i=np.floor(x);n=np.round(2*np.pi*s.r*k);i=i if s.flat else np.mod(i,max(n,1));return x-np.floor(x),i,t
    def shape(s,V,N,body):   # V in metres; moves the skin of a finished part
        P=V*16;q=(P-s.c)/s.h;t=s.along(P);d=np.zeros(len(P));small=min(s.h)<.45
        if s.kind=="stone" and min(s.h)>.7 and np.ptp(P[P[:,1]>s.hi[1]-.12*s.h[1],0])>.7*s.h[0]:   # a boulder: the box it came from, with its corners and edges struck off flat
            z=np.random.default_rng(int(s.seed*100)+7);m=np.concatenate([np.eye(3),-np.eye(3),np.array([[x,y,w] for x in(-1,1) for y in(-1,1) for w in(-1,1)])*z.uniform(.55,1.25,(8,3))]);k=np.concatenate([np.ones(6)+z.uniform(-.07,.05,6),np.abs(m[6:]).sum(1)*z.uniform(.62,.86,8)])
            u=q/np.maximum(np.linalg.norm(q,axis=1),1e-6)[:,None];far=(np.maximum(u@m.T,0)/k)**22;q=u*(far.sum(1)**(-1/22))[:,None];return s.c/16+q*s.h/16
        if s.kind=="cloth" and max(s.h)>1.6 and not small or s.name in("cape","cloak"):
            f,deep=s.folds(P);side=1-np.abs(N[:,1])**2;amp=.42 if not s.flat else .3
            if s.h[1]>1.4:d+=amp*f*deep*side*min(1,s.h[1]/3)*(len(P)<9000)
        if s.name.startswith("braid") and s.kind=="hair":
            y=t*s.long*.8;d+=.26*np.abs(np.sin(np.pi*y))*(t>.06)-.1
        elif s.kind=="hair" and not small and max(s.h)>.9:
            x,i,_=s.strands(P);calm=1-.85*step(.7,.97,t)*(s.name in('hair','own_hair','wig'));d+=calm*((.34*(1-np.abs(2*x-1)**2)-.14)*min(1,s.r/1.8)+.3*(hsh(i,3.)-.5))
        if s.flat and d.any():   # a thin sheet waves as one: both its sides go the same way
            i=[a for a in s.o if a!=s.wide][0];P=P.copy();P[:,i]+=d/np.maximum(1-np.abs(N[:,1])**2,.2) if s.kind=="cloth" else 0
        elif d.any():P=P+N*d[:,None]
        if s.kind=="hair" and s.h[1]>.9 and not s.name.startswith(("crest","helm","plume","mane","topknot","tuft","bun")):   # it ends in points
            x,i,_=s.strands(P);P[:,1]-=((1-np.abs(2*x-1))*(.55 if s.name.startswith("beard") else .7)+.25*hsh(i,8.))*step(.45,.0,t)*(q[:,1]<0)
        if s.name in("hair","own_hair","wig") and min(s.h[0],s.h[2])>1.2:   # follows the skull instead of the box: a crown to the head, narrow in the neck
            k=np.sqrt(np.clip(1-.62*np.clip((t-.5)/.5,0,1)**2.4,.1,1))*(1-.1*step(.35,.0,t))
            for a in(0,2):P[:,a]=s.c[a]+(P[:,a]-s.c[a])*k
            P[:,1]+=.45*step(.8,1.,t)*np.clip(1-(q[:,0]**2+q[:,2]**2)*.6,0,1)
        if re.match(r"^leg(_|$)",s.name) and s.h[1]>1.6 and s.h[0]<3.2:   # a foot that points forward, an ankle, a calf
            foot=step(.3,.12,t);P[:,2]-=foot*1.15*(q[:,2]<0.2)*np.clip(-q[:,2]+.2,0,1);k=1-.13*np.exp(-((t-.36)/.1)**2)+.04*np.exp(-((t-.65)/.14)**2);P[:,0]=s.c[0]+(P[:,0]-s.c[0])*k;P[:,2]=np.where(t>.25,s.c[2]+(P[:,2]-s.c[2])*k,P[:,2])
        if s.name.startswith("shank_"):   # a horse's leg: heavy at the top, a knee, a thin cannon bone and the joint above the hoof
            y=np.clip((P[:,1]-s.lo[1])/(s.hi[1]-s.lo[1]),0,1);k=.56+.5*step(.42,.95,y)+.13*np.exp(-((y-.44)/.09)**2)+.12*np.exp(-((y-.06)/.07)**2)
            for a in(0,2):P[:,a]=s.c[a]+(P[:,a]-s.c[a])*k
            P[:,2]+=.3*np.exp(-((y-.62)/.2)**2)*(1 if s.name.endswith("True") else -.4)
        if s.name.startswith("hoof_"):
            y=np.clip((P[:,1]-s.lo[1])/(s.hi[1]-s.lo[1]),0,1);k=1.08-.34*y
            for a in(0,2):P[:,a]=s.c[a]+(P[:,a]-s.c[a])*k
            P[:,2]-=.22*(1-y)*(q[:,2]<0)
        if s.name=="horse_head":   # broad between the eyes, narrow at the nose, with a jaw
            z=np.clip((s.hi[2]-P[:,2])/(s.hi[2]-s.lo[2]),0,1);P[:,0]=s.c[0]+(P[:,0]-s.c[0])*(1.35-.45*step(.3,.8,z)+.12*np.exp(-((z-.95)/.1)**2))
        if s.name=="barrel":   # a deep chest, a tucked belly, a round rump
            z=(P[:,2]-s.lo[2])/(s.hi[2]-s.lo[2]);P[:,0]=s.c[0]+(P[:,0]-s.c[0])*(1.04-.14*np.exp(-((z-.5)/.2)**2)+.08*np.exp(-((z-.82)/.13)**2));P[:,1]+=.55*np.exp(-((z-.62)/.18)**2)*(q[:,1]<0)
        if re.match(r"^arm_",s.name) and s.h[1]>1.4 and s.h[1]>1.1*s.h[0] and s.h[0]<3.2:   # shoulder, elbow, wrist, fist
            k=1+.07*np.exp(-((t-.82)/.13)**2)-.09*np.exp(-((t-.54)/.09)**2)+.05*np.exp(-((t-.42)/.08)**2)-.13*np.exp(-((t-.215)/.055)**2)+.08*np.exp(-((t-.08)/.09)**2)
            k=k*np.sqrt(np.clip(1-(np.clip(t-.8,0,.2)/.27)**2,.05,1))
            g=body.get('build',1.);k=(1+(k-1)*(.45 if g<.7 else .8 if g<1 else 1.))*(1.1-.2*step(.75,.3,t)+.1*step(.2,.08,t))*(g+.1*(1-g)*step(.2,.08,t))   # slender, fit or strong
            for a in(0,2):P[:,a]=s.c[a]+(P[:,a]-s.c[a])*k
            out=1 if s.name.startswith("arm_right") else -1;w=s.h[0]*g   # it grows out of the shoulder, and hangs a little away from the hip
            if body.get("in"):P[:,0]-=out*body["in"]*step(.52,.98,t)
            P[:,0]+=out*.16*w*step(.75,.3,t);P[:,2]-=.22*w*step(.5,.1,t)
        if re.match(r"^(cuff|sleeve|gaunt|glove)_",s.name) and body.get("build",1.)<1:   # what goes round a slender arm fits it
            for a in(0,2):P[:,a]=s.c[a]+(P[:,a]-s.c[a])*(.25+.75*body["build"])
        if body.get("in") and re.match(r"^(spaulder|pauldron|shell|cloud|sand|sleeve|epaulet)",s.name) and abs(body["reach"]-abs(s.c[0]+body["at"][0]))<body["wide"]*1.6:   # what is worn on the shoulder comes along
            P[:,0]-=np.sign(s.c[0]+body["at"][0])*body["in"]*.75
        if s.name in("torso","ribs_dark","cuirass") and s.h[1]>1. and s.h[0]<4.5:   # shoulders that slope and a waist, instead of a barrel
            soft=body.get("slim");k=1-.2*step(.74,1.,t)**1.5-(.15 if soft else .07)*np.exp(-((t-.26)/.2)**2)+(0 if soft else .035)*np.exp(-((t-.68)/.14)**2);k=k*(.8+.2*body.get('build',1.));P[:,0]=s.c[0]+(P[:,0]-s.c[0])*k;P[:,2]=s.c[2]+(P[:,2]-s.c[2])*(.4+.6*k)
        if s.name in("shawl","boar_pelt","ruff","mantle","collar","cowl","fur","necklace") and body.get("me")!="geb" and s.h[0]>1.7 and s.h[2]>1 and s.h[1]<1.3:   # what lies on the shoulders slopes with them, and hangs lowest at the breastbone
            x=np.clip((P[:,0]-s.c[0])/s.h[0],-1,1);slim=body.get('build',1.)<.7;k=(1 if slim else 1.05)-(.26 if slim else .13)*step(.3,1.,t)**1.3;P[:,0]=s.c[0]+(P[:,0]-s.c[0])*k;P[:,2]=s.c[2]+(P[:,2]-s.c[2])*(.35+.65*k);P[:,1]-=(.55 if slim else .2)*s.h[1]*x**2*t;P[:,1]-=.4*(1-x**2)*(1-t)*(q[:,2]<-.2)
        waist=(.8+.2*body.get("build",1.))*(1-(.15 if body.get("slim") else .07))*1.05
        if s.name in("belt","girdle","sash","shell_belt","chain_belt") and min(s.h[0],s.h[2])>.9 and s.h[1]<.9:   # a belt hugs the waist; it is not a swimming ring
            P[:,0]=s.c[0]+(P[:,0]-s.c[0])*waist;P[:,2]=s.c[2]+(P[:,2]-s.c[2])*(.4+.6*waist)
        if s.name in("kilt","skirt","tunic","robe","gown","loin","dress") and s.kind=="cloth":   # and the skirt starts under it
            k=1-(1-waist*.98)*step(.45,.85,t);P[:,0]=s.c[0]+(P[:,0]-s.c[0])*k;P[:,2]=s.c[2]+(P[:,2]-s.c[2])*(.4+.6*k)
        if s.name in("scutes","neck_front","throat_front") and body.get("me") in("fafnir","tiamat"):   # the belly of a dragon: an oval of plates that overlap
            u=(P[:,1]-s.lo[1])/(2*s.h[1]);P[:,0]=s.c[0]+(P[:,0]-s.c[0])*np.sqrt(np.clip(1.06-np.abs(2*u-1)**2.6,.08,1));y=u*2*s.h[1]/.8;P[:,2]-=(.3*(1-(y-np.floor(y)))-.05)*(q[:,2]<0)*np.clip(1-q[:,0]**2*.6,0,1)
        if body.get("me") in("wukong","hun_batz") and s.name=="face":   # a monkey's face is a heart: two lobes over the eyes, narrow at the mouth
            x=(P[:,0]-s.c[0])/s.h[0];P[:,0]=s.c[0]+(P[:,0]-s.c[0])*(1.12-.3*step(.6,.0,t));P[:,1]+=(.42*np.exp(-((np.abs(x)-.5)/.32)**2)-.38*np.exp(-(x/.2)**2))*step(.55,1.,t)
        if body.get("me") in("wukong","hun_batz") and s.name=="muzzle":   # a short broad muzzle, not a ball on the nose
            P[:,0]=s.c[0]+(P[:,0]-s.c[0])*(1.28-.42*step(.45,1.,t));P[:,2]+=.42*(q[:,2]<0)*np.clip(-q[:,2],0,1)*(.55+.45*step(.4,1.,t));P[:,1]-=.12
        if s.name in("bolt_top","bolt_bottom"):   # each half of a thunderbolt runs out into a point
            up=s.name=="bolt_top";k=np.clip((1-t if up else t)*1.35+.03,.03,1.18);mid=s.c[0]+(.0 if up else .0);P[:,0]=mid+(P[:,0]-mid)*k;P[:,2]=s.c[2]+(P[:,2]-s.c[2])*(.45+.45*k)
        if s.name=="head" and body.get("face"):
            chin=step(.42,.0,t);P[:,0]=s.c[0]+(P[:,0]-s.c[0])*(1-.2*chin);P[:,2]+=.35*chin*(q[:,2]<0)*np.abs(q[:,2])   # a jaw
            y=body["face"];g=np.exp(-((P[:,0]-s.c[0])/.3)**2-((P[:,1]-y+.2*(y-s.lo[1]))/.34)**2)*(q[:,2]<-.4);P[:,2]-=g*.3   # a button of a nose
        if s.name in("torso","cuirass") and s.h[0]>1.7 and s.h[1]>1.4 and body.get("bare",0)>.3 or s.name=="cuirass":   # a chest, and what is under it
            front=(q[:,2]<-.3);x=(P[:,0]-s.c[0])/s.h[0];pec=np.exp(-((np.abs(x)-.42)/.34)**2-((t-.68)/.17)**2);P[:,2]-=front*.55*pec*min(1,s.h[2]/2);P[:,2]+=front*.22*np.exp(-(x/.09)**2)*step(.1,.3,t)
        return P/16
    def paint(s,C,P,n,edge,ink,body,wide=False):   # C the old colours, P where on the part (old pixels), n which way the side looks, edge how far to the box's own edge, ink how near another colour is
        C=C*DYE.get((body.get('me'),s.name.split('_')[0]),1.);t=s.along(P)
        if body.get("me")=="ne_zha" and (s.name=="torso" or s.name.startswith("leg_")):   # red trousers down to the knee
            C[(t<.55) if s.name=="torso" else (t>.42)]=np.array([.74,.1,.12])
        C0=C.copy()
        q=(P-s.c)/s.h;v=np.zeros(C.shape[:2]);k=s.kind;mx=C.max(-1);mn=C.min(-1);sat=(mx-mn)/np.maximum(mx,.01)
        gold=(C[...,0]>.52)&(C[...,0]>=C[...,1])&(C[...,1]>.7*C[...,0])&(C[...,2]<.62*C[...,0])
        dyed=body.get("me")=="heimdall" and s.name=="cape"   # the yellow of a rainbow is cloth, not gold thread
        if dyed:gold=np.zeros_like(gold)
        skin=np.abs(C-body["skin"]).max(-1)<.13 if body.get("skin") is not None else np.zeros(C.shape[:2],bool)
        blot=noise(P[...,0]*.35+P[...,1]*.22,s.seed)*.5+noise(P[...,1]*.4-P[...,2]*.3,s.seed+4)*.5-.5;v+=blot*.16      # a brush, not a spray can
        big=max(s.h)>.8
        if body.get("me")=="itztlacoliuhqui" and s.name=="head":   # justice is blindfolded here as well: a black band right round, no eyes to be seen
            y=P[...,1]-s.lo[1];on=step(.62,.7,y)*step(1.72,1.62,y);C=np.where((y<2.1)[...,None],np.array([.80,.83,.92])*(1-on[...,None])+np.array([.10,.10,.17])*on[...,None]*(1+.35*np.sin(y*9.)[...,None]),C)
        if body.get("me")=="tiresias" and s.name=="head":   # and so is the seer, in violet linen
            y=P[...,1]-s.lo[1];on=step(.62,.7,y)*step(1.85,1.75,y);C=C*(1-on[...,None])+np.array([.40,.24,.70])*on[...,None]*(1+.06*np.sin(y*16.)[...,None])
        if body.get("me") in("wukong","hun_batz") and s.name=="muzzle" and n[2]<-.5:   # two nostrils and a mouth that is about to say something
            x,y=q[...,0],q[...,1];dark=np.maximum(np.exp(-((np.abs(x)-.24)/.1)**2-((y-.42)/.13)**2),np.exp(-((y+.32-.28*x*x)/.075)**2)*(np.abs(x)<.72));C=C*(1-.72*np.clip(dark*1.3,0,1))[...,None]
        if k=="cloth" and big:
            f,deep=s.folds(P);side=1-abs(n[1]);v+=side*deep*(-.62*step(.25,.85,-f)+.34*step(.55,.95,f))+side*.1*(t-.4)
        elif k=="hair" and big and s.name.startswith("braid"):   # a plait: two rows of tufts that cross
            a=np.arctan2(P[...,0]-s.c[0],-(P[...,2]-s.c[2]));w=np.abs(np.mod(a/np.pi*2+.5,1)-.5)*2;y=t*s.long*.8+w*.6;f=y-np.floor(y);v+=-.6*step(.2,.0,f)+.3*step(.2,.5,f)*step(.95,.6,f)-.35*step(.12,.0,w)-.12*(1-t)
        elif k=="hair" and big:
            x,i,_=s.strands(P);m=np.abs(2*x-1);calm=1-.9*step(.68,.93,t)*(s.name in('hair','own_hair','wig'));v+=-.55*step(.7,.99,m)*calm+(hsh(i,1.)-.5)*.34*calm+.16*step(.66,.76,t)*step(.92,.82,t)*(s.name in('hair','own_hair','wig'))+.4*step(.55,.12,np.abs(x-.38)*2)*step(.35,.8,np.sin(t*5+hsh(i,2.)*2.4)*.5+.5)-.2*(1-t)
        elif k=="feather":
            a=s.round_(P);u=t*s.long;rib=np.abs(a)<.13;bar=np.sin((u+np.abs(a)*.9)*2.6);v+=-.34*step(.45,.95,bar)+.24*step(.6,1,-bar)-.3*(1-t)+.12
            if s.flat or s.r<2:v=np.where(rib,.42,v)
        elif k=="wood":
            a=s.round_(P);x=a*2.3+1.1*noise(t*s.long*.5,s.seed+2);v+=-.42*step(.62,.9,noise(x,s.seed+5))+.2*step(.7,.95,noise(x+7,s.seed+6))-.12*(1-t)
        elif k=="scale" and s.name.startswith("snake"):   # too thin for scales: soft bands and a pale belly
            v+=-.3*step(.55,.9,np.sin(t*s.long*2.2))+.22*step(.2,.9,-n[1]*.5-n[2]*.5)
        elif k=="scale" and big:
            a=s.round_(P)*.85;y=t*s.long*.9;r=np.floor(y);x=a+.5*np.mod(r,2);x=x-np.floor(x)-.5;f=y-r;d=np.sqrt((x*1.7)**2+(f-.0)**2);v+=-.45*step(.78,.95,d)+.28*step(.45,.7,d)*step(.8,.72,d)
        elif k=="flame":v+=.55*step(.75,.1,t)*step(.95,.3,np.abs(q[...,0]))-.3*step(.5,1.,t)+.15*np.sin(s.round_(P)*2.+t*5)
        elif k=="fur" and big:   # short dabs that lie downward, each row over the next
            a=s.round_(P)*1.1;y=t*s.long*.8;r=np.floor(y);x=a+.5*np.mod(r,2)+.3*hsh(r,5.);i=np.floor(x);x=np.abs(x-i-.5)*2;f=y-r;v+=-.4*step(.12,.0,f-.5*x)*step(.0,.3,f+.6)+.2*(hsh(i+r*7,6.)-.5)-.1*(1-t)
        elif k=="stone":   # broad chipped faces and a few cracks
            g=[noise(P[...,a]*.5+3.1*noise(P[...,(a+1)%3]*.33,s.seed+a),s.seed+a*3) for a in range(3)];w=np.round((g[0]+g[1]+g[2])/3*7)/7;v+=(w-.5)*1.5-.55*step(.05,.0,np.abs(g[0]-g[1]))+.2*(t-.5)+np.where(edge<.4,.4,0)
        hide=k in("skin","plain")
        metal=(gold&(k!="hair")&(k!="feather")&~skin)|((k=="metal")&~skin)
        if metal.any():   # light above, a dark line where the ground begins, the ground's own light below, and worn edges
            nb=np.sign(q)*np.abs(q)**3;nb=nb/np.maximum(np.linalg.norm(nb,axis=-1),1e-3)[...,None]*.8+np.array(n)*.2;y=nb[...,1]+.18*np.sin(P[...,0]*.5+P[...,2]*.4+s.seed)+.12*(t-.5)
            g=P[...,1]*.8+(P[...,0]+P[...,2])*.55+s.seed;m=.42*step(-.1,.6,y)-.42*step(.15,-.7,y)+.4*step(.86,.97,np.sin(g*.62))*step(-.6,.1,y)
            C=np.where((gold&~skin)[...,None],C*.45+.55*np.clip(C.max(-1)[...,None]*np.array([1.08,.72,.2]),0,1),C)
            if min(s.h[0]+s.h[2],s.h[1])>1.1:m=np.where(edge<.34,.75,m-(.3*step(.8,.4,edge) if wide else 0))
            v=np.where(metal,m+blot*.12,v)
        elif k in("leather","plain") and big:
            v+=np.where(edge<.3,.34,0)
            if s.name.startswith("bellows"):r=np.hypot(q[...,0],q[...,1]);v+=.4*step(.8,.84,r)-.3*step(.76,.8,r)*step(.84,.8,r)   # a sewn rim
        if hide:   # light from above on every limb, and soft shade where parts turn away
            v+=.16*(t-.45)-.16*step(.55,1.,np.abs(q[...,0]))*(abs(n[2])>.5)
        nm=s.name
        if nm.startswith("arm") and s.h[1]>1.4 and k not in("stone",):
            fing=(t<.13)&(abs(n[1])<.5);x=(P[...,2] if abs(n[0])>.5 else P[...,0])-s.c[2 if abs(n[0])>.5 else 0];h=s.h[2 if abs(n[0])>.5 else 0];g=np.mod(x/(h*.5)+.0,1.);v=np.where(fing,v-.6*step(.36,.48,np.abs(g-.5)),v);v+=np.where(skin,-.2*np.exp(-((t-.56)/.035)**2)-.25*np.exp(-((t-.2)/.03)**2)+.16*np.exp(-((t-.8)/.09)**2),0)
        if nm.startswith("leg") and s.h[1]>1.4:v+=np.where(skin,-.16*np.exp(-((t-.55)/.03)**2)+.14*np.exp(-((t-.62)/.06)**2),0);v-=.5*(t<.045)
        x=q[...,0];front=n[2]<-.5
        if nm in("torso","chest","cuirass") and s.h[0]>1.7 and front and s.h[1]>1.4:   # a chest painted on
            m=np.where((np.abs(C-body["skin"]).max(-1)<.13)if body.get("skin") is not None else False,1.,0.)
            if nm=="cuirass" or metal.mean()>.5:m=np.ones_like(m)
            low=.56-.1*np.cos(np.clip(np.abs(x)-.42,-.42,.5)*3.3)+.08;pec=np.exp(-((t-low)/.028)**2)*step(.86,.74,np.abs(x))
            v+=m*(-.55*pec-.4*np.exp(-(x/.035)**2)*step(.08,.2,t)*step(.95,.8,t)+.3*np.exp(-((np.abs(x)-.42)/.24)**2-((t-.72)/.09)**2))
            if body.get("build",1.)>.7:v+=m*(-.32)*sum(np.exp(-((t-b)/.02)**2) for b in(.22,.36))*step(.5,.36,np.abs(x))
        if nm=="head" and front and body.get("face"):   # warmth in the cheeks, shade under the brow; sculpt.features draws the mouth
            y=P[...,1]-body["face"];Y=body["face"]-s.lo[1];X=P[...,0]-s.c[0];bl=np.exp(-((np.abs(X)-s.h[0]*.6)/.9)**2-((y+.42*Y)/.6)**2)*skin;C=C*(1-bl[...,None]*.3)+bl[...,None]*.3*C*np.array([1.32,.72,.74])
            v-=skin*.2*step(.7,1.3,y);v+=skin*.16*np.exp(-(X/.22)**2-((y+.22*Y)/.3)**2)
        y0=P[...,1]-s.lo[1]
        if body.get("hem") is not None and s.main is not None and (k=="cloth" or nm in("belt","collar")) and abs(n[1])<.8 and big and not dyed:   # the border is woven, not only coloured
            band=(np.abs(C0-s.main).max(-1)>.13)&(gold|(y0<1)) if k=="cloth" and nm!="collar" else np.ones(C.shape[:2],bool);M=body["hem"];a=s.round_(P)*s.turns(1.)/(2*np.pi) if not s.flat else P[...,s.wide];y=P[...,1]-s.lo[1]
            cy=np.clip(((1-(y-np.floor(y+1e-4)))*9-1),-1,7.99);cx=(a-np.floor(a))*7;on=M[np.clip(cy.astype(int),0,6),np.clip(cx.astype(int),0,6)]*(cy>=0)*(cy<7);v=v+np.where(band,(-.42 if s.main.max()>.2 or k!="cloth" else .3)*on+.08,0)
        if nm in("scutes","neck_front","throat_front") and body.get("me") in("fafnir","tiamat"):
            y=(P[...,1]-s.lo[1])/.8;f=y-np.floor(y);v+=-.6*step(.16,.0,f)-.25*step(.75,1.,f)+.25*np.exp(-((f-.45)/.2)**2)
        if nm=="hoard":   # coins, lying over one another
            a,b=(P[...,0],P[...,2]) if abs(n[1])>.5 else (P[...,2] if abs(n[0])>.5 else P[...,0],P[...,1]*1.3);a=a/.95;b=b/.95;best=np.full(a.shape,9.);who=np.zeros(a.shape)
            for i in(-1,0,1):
                for j in(-1,0,1):
                    x=np.floor(a)+i;y=np.floor(b)+j;h=hsh(x*7.+y*13.,3.);g=hsh(x*5.-y*11.,8.);d=np.hypot(a-x-.5-.35*(h-.5),b-y-.5-.35*(g-.5))-.12*h;m=d<best;best=np.where(m,d,best);who=np.where(m,h,who)
            v=.35*(who-.4)+.35*np.exp(-((best-.36)/.05)**2)-.6*step(.42,.52,best)
        if nm=="duck_head" and abs(n[0])>.5:
            e=np.hypot(P[...,2]-s.c[2]+.35,P[...,1]-s.c[1]-.25);C=np.where((e<.3)[...,None],np.array([.05,.05,.08]),C);C=np.where((np.hypot(P[...,2]-s.c[2]+.43,P[...,1]-s.c[1]-.35)<.1)[...,None],np.array([.95,.95,.95]),C);v=np.where(e<.3,0,v)
        if body.get("me")=="medusa" and nm.startswith("snake"):   # each of them has a paler head
            tip=np.where(np.abs(s.lo)>np.abs(s.hi),s.lo,s.hi);far=np.linalg.norm(tip);u=tip/far
            d=(P@u)/far;pale=step(.6,.72,d)[...,None];C=C*(1-pale*.45)+pale*.45*np.array([.62,.82,.36])
            E=SNAKE_AT[int(nm[-1])-1]
            for o in((.5,.22,-.12),(-.5,.22,-.12)):e=1.2*np.linalg.norm((P-E-o)*[1,1.1,1],axis=-1);C=np.where((e<.34)[...,None],np.array([.98,.83,.25]),C);C=np.where(((np.abs(P[...,2]-E[2]-o[2])<.09)&(e<.3))[...,None],np.array([.05,.06,.05]),C);v=np.where(e<.34,0,v)
        if nm=="beak" and body.get("me") in("horus","ra"):   # a falcon's: yellow where it starts, dark at the hook
            f=(P[...,2]-s.lo[2])/(s.hi[2]-s.lo[2]);m=step(.42,.52,f)[...,None];C=np.array([.98,.72,.16])*m+np.array([.16,.15,.22])*(1-m)
        if nm=="head" and body.get("me") in("horus","ra"):   # white cheeks under a brown crown, and the dark streak that falls from the eye
            y=P[...,1]-s.lo[1];x=np.abs(P[...,0]);z=P[...,2]-s.lo[2];on=step(1.75,1.62,y+.18*np.sin(z*3.));C=np.array([.46,.28,.16] if body['me']=='horus' else [.93,.48,.12])*(1-on[...,None])+np.array([.95,.91,.84])*on[...,None]
        if body.get("me") in("ek_chuah","asag") and nm=="head" and front:C=np.ones_like(C)*body["skin"];ink=np.ones(C.shape[:2])*9;v=.2*(t-.45)   # the old painted dots were never its eyes
        if body.get("me")=="ek_chuah" and nm in("knot","head"):   # his own black hair, tied up over the band he carries his pack by
            m=np.ones(C.shape[:2]) if nm=="knot" else np.maximum(step(2.0,2.12,P[...,1]-s.lo[1]),step(-.35,-.2,P[...,2]-s.c[2])*step(.7,.85,P[...,1]-s.lo[1]));C=C*(1-m[...,None])+np.array([.13,.10,.12])*m[...,None]
        if nm=="python_head":
            for o in(.85,-.85):e=np.hypot(P[...,2]-s.lo[2]-.85,P[...,1]-s.hi[1]+.38);e=np.where((P[...,0]-s.c[0])*o>.3,e,9.);C=np.where((e<.27)[...,None],np.array([.98,.83,.25]),C);C=np.where(((np.abs(P[...,2]-s.lo[2]-.85)<.07)&(e<.24))[...,None],np.array([.05,.06,.05]),C);v=np.where(e<.27,0,v)
        if not metal.all():v-=np.where(metal,0,.5*step(.34,.1,ink))   # a fine dark seam wherever one thing ends and another starts
        return np.clip(tone(C,np.clip(v,-.85,.8)),0,1)
