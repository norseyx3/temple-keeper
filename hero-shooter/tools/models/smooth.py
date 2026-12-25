"""The sixteen, rounded. python3 tools/models/smooth.py [names]  then  godot --headless --import"""
import sys,os,math,numpy as np
from sculpt import *
HERE=os.path.dirname(os.path.abspath(__file__));FIGS={}
def fig(f):FIGS[f.__name__]=f;return f
GOLD=(232,178,72);BRONZE=(196,128,70);STEEL=(168,178,196);IRON=(92,94,112);LEATHER=(120,76,48);WOOD=(126,84,54);BONE=(236,226,204)
SWAY=("chiton","strip","skirt","petals","robe","tabard","kilt","tunic","loincloth","gown","flap","apron","tasset")   # what hangs from the belt and has to give way to the legs
class Person(Fig):
    """A body with good proportions, five and a half heads tall. bulk: how broad, soft: rounder hips and slimmer arms"""
    def __init__(s,name,skin,bulk=1.,soft=0.,tall=1.,hips=.85,shoulder=None,fist=1.,slim=0.):   # slim: narrow shoulders, thin arms and neck, small hands, no muscles showing
        super().__init__(HERE+"/rigs/%s.glb"%name);s.name=name;s.skin=skin;s.k=bulk;s.soft=soft;b=bulk;L=tall
        s.hipy=7.0*L;s.pel=7.3*L;s.sho=11.05*L;s.neck=11.75*L;s.slim=slim;s.sx=(shoulder or 1.55+.45*b)-.30*slim;s.hx=hips*(.75+.25*b);s.fist=fist*(1-.17*slim)
        s.elb=s.sho-2.05*L;s.wri=s.sho-3.95*L;s.knee=3.75*L;s.top=s.neck+2.65;s.eye=s.neck+1.28
        a=s.at;a["body"]=A(0,s.pel,0);a["head"]=A(0,s.neck,0)
        for k,g in((1,"right"),(-1,"left")):
            a["arm_"+g]=A(k*s.sx,s.sho,0);a["leg_"+g]=A(k*s.hx,s.hipy,0);s.joint("shin_"+g,"leg_"+g,(k*s.hx*1.02,s.knee,-.05))
        s.hand=A(s.sx+.28,s.wri-.55,-.62)
    painted=True;trim="key";emblem=None;cape_trim=None
    def finish(s,node,name,kind,p):
        import paint as Paint;W=[];y0,y1=p[:,1].min(),p[:,1].max();at=s.at["body"]
        if name.endswith("_hem") or name=="strip":W.append(lambda p,n,c,h:Paint.border(p,c,h,at,y0,y1,s.trim,c.mean(0)))
        if node=="cape_tip" and s.cape_trim:
            m=p[:,1]<y0+1.6;lowx=p[m];xs=np.linspace(p[:,0].min(),p[:,0].max(),25);ed=[lowx[np.abs(lowx[:,0]-x)<.25][:,1].min() if (np.abs(lowx[:,0]-x)<.25).any() else y0 for x in xs];ed=np.convolve(np.pad(ed,2,"edge"),np.ones(5)/5,"valid")
            W.append(lambda p,n,c,h:Paint.curved_border(p,c,h,np.interp(p[:,0],xs,ed)+.22,.62 if s.k>1.2 else .5,s.trim,s.cape_trim,np.asarray(s.cape_trim)*A(.40,.32,.42),1))
        if node in("cape","cape_tip") and s.emblem:pic,at_,size,ink=s.emblem;W.append(lambda p,n,c,h:Paint.stamp(p,n,c,h,at_,size,pic,ink))
        co="hair" if s.name=="achilles" and name=="plume" else "fur" if s.name in("hun_batz","sun_wukong") and kind in("skin","hair") and node!="head" or name=="fur" else "feather" if kind in("cloth","hair") and name.split("_")[0] in("plume","feather","feathers") and s.name!="achilles" or (s.name in("ah_puch","xochipilli") and node in("cape","cape_tip")) else None
        return {"lit":kind=="glow" and node!="head","work":W,"sway":s if node=="body" and name.split("_")[0] in SWAY else None,"coat":co,"span":(s.cape_lo,s.cape_hi) if node in("cape","cape_tip") else None,"falls":node in("cape","cape_tip") or name in("robe","skirt","chiton","petals","tabard")}
    def grip(s,side=1,at=None):s.at["weapon"]=at if at is not None else s.hand*A(side,1,1)
    def fix(s):   # joints were moved: write them back
        N=s.J["nodes"];ids={n["name"]:i for i,n in enumerate(N) if "mesh" not in n};par={c:i for i,n in enumerate(N) for c in n.get("children",[])};moved={}
        for n,i in ids.items():
            t=s.at[n]-(s.at[N[par[i]]["name"]] if i in par else 0);N[i]["translation"]=(t/16).tolist();moved[i]=t/16
        # position tracks were written around the old joint
        for a in s.J["animations"]:
            for c in a["channels"]:
                assert c["target"]["path"]!="translation" or c["target"]["node"] not in par,(s.name,a["name"],N[c["target"]["node"]]["name"])
    def save(s,out,detail=.6):s.fix();return super().save(out,detail)
    # ----- limbs -----
    def arms(s,skin=None,fore=None,upper=None):   # muscles meet in creases (small joins), so light has something to catch
        k=s.k;so=s.soft;f=1-.18*so;x=s.sx;S,E,W=s.sho,s.elb,s.wri;sk=skin or s.skin;m=.10+.22*so+.16*s.slim;F=k*f*(1-.27*s.slim)
        up=union([ball((x-.02,S-.24,0),(.68*F,.82*F,.70*F),(0,0,14)),ball((x-.34*F,S-.06,.04),(.55*F,.46*F,.50*F),(0,0,-14)),limb((x+.10,S-.4,0),(x+.2,E,.12),.42*F,.33*F),ball((x+.14,S-1.18,-.20*F),(.42*F,.74,.40*F)),ball((x+.18,S-1.05,.24*F),(.42*F,.82,.38*F)),ball((x+.2,E,.16),(.36*F,.34,.36*F))],m)
        lo=union([limb((x+.2,E,.12),(x+.28,W,-.42),.34*F,.25*F),ball((x+.34,E-.62,-.02),(.36*F,.84,.40*F),(8,0,0)),ball((x+.10,E-.70,-.10),(.32*F,.74,.36*F),(10,0,0))],m)
        s.upper=up;s.lower=lo;s.both("arm_%s","arm",union([up,lo],.12),sk,"skin",cell=.1)
        s.hands(sk)
    def hands(s,col,kind="skin",big=1.):   # broad, with flat knuckles and separate fingers
        q=s.fist*big*(1.02+.18*s.k)*(1-.14*s.soft);c=s.hand;s.own_hand=(col,kind,q)
        p=[box(c+A(.03,.06,.14)*q,A(.25,.37,.30)*q,.13*q,(0,0,-4)),box(c+A(.20,.10,-.04)*q,A(.11,.36,.24)*q,.09*q)]
        fi=[]
        for i in range(4):
            y=c[1]+(.29-.195*i)*q;x=c[0];r=(1.,1.05,1.,.86)[i];fi.append(curve([(x+.27*q,y+.05*q,c[2]+.02*q),(x+.27*q,y,c[2]-.30*q),(x+.02*q,y-.02*q,c[2]-.43*q),(x-.20*q,y-.02*q,c[2]-.24*q)],[.112*q*r,.118*q*r,.108*q*r,.09*q*r],4))
        t=curve([(c[0]-.14*q,c[1]+.30*q,c[2]+.16*q),(c[0]-.32*q,c[1]+.26*q,c[2]-.12*q),(c[0]-.20*q,c[1]+.18*q,c[2]-.42*q)],[.15*q,.14*q,.10*q],4)
        s.both("arm_%s","hand",union([union(p,.06),union(fi,.012),t],.045),col,kind,cell=.07)
    def legs(s,skin=None,hide=None,boot=None,kind="leather",shin=True,high=1.6,sole=None):
        k=s.k*(1-.12*s.slim);so=s.soft;f=1+.06*so;x=s.hx;H,K=s.hipy,s.knee;sk=skin or s.skin;m=.12+.2*so+.12*s.slim
        s.thigh=union([limb((x,H-.1,0),(x*1.02,K,-.05),.64*k*f,.38*k),ball((x+.12,H-1.45,-.16),(.52*k*f,1.45,.52*k*f)),ball((x-.10,H-1.5,.14),(.50*k*f,1.4,.50*k*f))],m)
        s.calf=union([limb((x*1.02,K,-.05),(x*1.05,.55,.08),.38*k,.23*k),ball((x*1.03,K-1.0,.22),(.42*k,.92,.42*k)),ball((x*1.02,K-.02,-.22),(.29*k,.34,.24*k)),limb((x*1.03,K-.4,-.24),(x*1.05,.9,-.10),.17*k,.13*k)],m)
        s.both("leg_%s","thigh",s.thigh if hide is None else both(s.thigh,slab(-9,hide),.1),sk,"skin")   # nothing under a skirt that could poke through it
        if shin:s.both("shin_%s","shin",s.calf,sk,"skin",cell=.1)
        c=boot or sk;kd=kind if boot else "skin";X=x*1.05;g=.98+.12*k;sandal=boot and kind=="leather" and high<=1.05 and so<.5
        foot=union([ball((X,.42,.30),A(.36,.42,.42)*g),ball((X+.03,.34,-.44),A(.40,.32,.62)*g),box((X+.04,.24,-.86),A(.37,.20,.30)*g,.17),limb((X,.5,.14),(X,1.1,.1),.33*g,.27*k)],.22);foot=cut(foot,slab(-9,.10),.03)
        s.foot=foot;under=both(union([ball((X,.1,.30),A(.44,.6,.50)*g),box((X+.04,.1,-.55),A(.46,.5,.72)*g,.36)],.15),slab(-.02,.15),.03);dk=sole or tuple(int(v*.55) for v in c)
        if sandal:   # bare foot, sole and straps
            s.boot=foot
            if shin:s.both("shin_%s","foot",foot,sk,"skin",cell=.08)
            else:s.both("shin_%s","foot",union([foot,both(s.calf,slab(.5,1.75),.1)],.15),sk,"skin",cell=.08)
            s.both("shin_%s","sole",under,dk,kd,cell=.08)
            st=[both(grow(foot,.07),slab(z0-.13,z0+.13,(0,sl)),.03) for z0,sl in((.98,.15),)]+[both(grow(foot,.07),half((0,a,1),b),.03) for a,b in()]
            st+=[both(both(grow(foot,.075),box((X,.5,z0),(1.,1.,.13),.03,(tl,0,0)),.03),slab(.05,3),.02) for z0,tl in((-.72,0),(-.30,-14))]+[both(both(grow(foot,.075),box((X,.7,-.12),(.11,.9,.75),.03),.03),half((0,0,1),.15),.02),both(both(grow(foot,.075),box((X,.55,.62),(.16,.7,.4),.03),.03),slab(.05,1.1),.02)]
            s.both("shin_%s","boot",union(st,.02),c,kd,cell=.07)
        elif boot:
            bt=union([foot,both(grow(s.calf,.11),slab(.4,high),.05)],.14);cuff=both(grow(s.calf,.20),slab(high-.30,high+.02),.04);s.boot=bt
            s.both("shin_%s","boot",bt,c,kd,cell=.1);s.both("shin_%s","sole",under,dk,kd,cell=.08)
            if high>.9:s.both("shin_%s","cuff",cuff,tuple(min(255,int(v*1.18+8)) for v in c),kd,cell=.08)
            s.both("shin_%s","strap",both(grow(bt,.05),slab(.78,1.0,(0,-.35)),.03),dk,kd,cell=.07)
        else:s.both("shin_%s","foot",foot,c,kd,cell=.08)
    def chest(s,col,kind="cloth",bust=None,waist=1.):
        k=s.k;so=s.soft;S,P=s.sho,s.pel;x=s.sx;lean=1-.13*(1-so)   # broad above, narrow at the waist
        p=[ball((0,S-.95,.04),((x-.22),1.2,.86*k)),ball((0,P+.30,0),((1.02+.10*so)*(.72+.28*k),.90,.78*k)),limb((0,P+.4,0),(0,S-.6,0),.88*k*waist*(1-.12*so)*lean,1.0*k),limb((-x+.22,S-.24,.10),(x-.22,S-.24,.10),.50*k*(1-.22*s.slim),.50*k*(1-.22*s.slim))]
        s.trunk=union(p,.55)
        if so>.3:s.trunk=union([s.trunk,pair(ball((.46,S-1.12,-.62),(.50,.48,.46)),.25)],.3)
        else:
            e=1-.35*s.slim;s.trunk=union([s.trunk,pair(ball((.60*k,S-.90,-.50*k),(.70*k*e,.50*e,.42*k*e),(0,0,-10)),.04+.3*s.slim),pair(ball((.95*k,S-1.3,.20),(.52*k*e,1.0,.62*k*e),(0,0,-8)),0)],.10+.3*s.slim)   # chest and back muscles
            if kind=="skin" and s.slim<.4:
                g=[limb((0,S-.55,-1.3*k),(0,P+.75,-1.15*k),.09,.07)]+[limb((-.42*k,y,-1.22*k),(.42*k,y,-1.22*k),.06,.06) for y in(S-1.95,S-2.5)]
                fr=union([s.trunk,pair(ball((.23*k,(S+P)/2-.25,-.62*k),(.27*k,1.15,.40*k)),.02)],.08);s.trunk=cut(fr,union([moved(q,(0,0,.0)) for q in g],.03),.10)
        s.add("body","torso",s.trunk,col,kind,cell=.1 if kind=="skin" else None);s.throat=limb((0,S-.1,.08),(0,s.neck+.5,.0),.46*(.8+.2*k)*(1-.16*so)*(1-.17*s.slim),.40*(.8+.2*k)*(1-.14*so)*(1-.17*s.slim))
        nk=[s.throat,ball((0,S+.02,.06),(.95*k,.34*(1-.3*s.slim),.52*k))]
        s.add("body","neck_skin",union([union(nk,.4),pair(limb((.12,S-.02-.05*s.slim,-(.42-.06*s.slim)*k),((.95-.2*s.slim)*k,S+.16-.17*s.slim,-(.34-.08*s.slim)*k),.10,.08),0),pair(limb((.12,S,-.36*k),(.34,s.neck+.55,.05),.10,.10),0)],.10),s.skin,"skin",cell=.09)
    # ----- the head -----
    def front(s,x,y,sh=None,z0=-3.5):   # where the face is, straight ahead of (x,y)
        sh=sh or s.face;z=z0
        for _ in range(60):
            d=float(sh(A([x,y,z]))[0])
            if d<.004:break
            z+=d*.8
            if z>.4:return .4   # beside it
        return z
    def look(s,iris,ex,eye=1.,white=(250,248,244)):
        def look(p,nn,c):   # the whole eye is painted on one smooth ball: no ring stands out of it
            st=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1));mix=lambda c,t,k:c+(np.asarray(t,float)-c)*np.clip(k,0,1)[:,None]
            g=sum(iris)/3;col=A(*[g+(v-g)*.78 for v in iris]);X=(np.abs(p[:,0])-ex+.025);Y=p[:,1]-s.eye+.012;sx=np.sign(p[:,0]);r=np.hypot(X/(.178*eye),Y/(.200*eye));top=st(-.02,.17,Y/eye)
            c=np.tile(np.asarray(white,float)*A(.93,.91,.91),(len(p),1));c=mix(c,A(150,122,132),top*.55+st(.17,.27,np.abs(X)/eye)*.35)      # the white, in the lid's shade
            low=st(.10,-.16,Y/eye)[:,None];ir=col*A(.50,.46,.52)*(1-low)+np.minimum(col*1.12+26,255)*low;ir=ir*(1-.42*st(.72,1.,r))[:,None]
            c=mix(c,ir,st(1.06,.94,r));c=mix(c,A(34,26,36),st(.60,.46,r))
            c=mix(c,A(255,252,246),st(.052,.036,np.hypot(X*sx-.055*eye,Y-.070*eye)/eye));return mix(c,np.minimum(col*1.3+70,255),st(.034,.014,np.hypot(X*sx+.055*eye,Y+.075*eye)/eye)*.55)
        return look
    def head(s,iris=(90,130,60),brow=(60,40,34),lip=None,jaw=1.,wide=1.,lash=None,age=0,nose=1.,eye=1.,smile=.06,skin=None,brow_tilt=.05,ears=True,white=(250,248,244),glow=False,young=0.,brows=(1.2,.09,.04,1.)):
        n=s.neck;w=wide;sk=skin or s.skin;so=s.soft;hard=1-so;E=s.eye;J=jaw;hard=hard*(1-young)
        # one simple, soft face for everyone (Hya: like Kiriko and Juno, alike until the hair and brows are on). What a fighter asks for only nudges it
        hard=.22*(1-so)*(1-young);w=1+(wide-1)*.4;J=.93+(jaw-.95)*.22+.04*hard;nose=.62+(nose-.9)*.22;eye=1.10+(eye-1.05)*.35;age=age*.35;smile=.035+smile*.45;E=s.eye
        skull=ball((0,n+1.50,.12),(1.05*w,1.17,1.13));mid=ball((0,n+1.0,-.28),(.82*w,.80,.83));cheek=pair(ball((.40*w,n+.82,-.58),(.42*J,.36,.38)),0)
        chin=A(.10*J,n+.29,-.80);jawl=pair(limb((.62*w*J,n+.68,-.10),chin,.22,.17),0);ch=ball((0,n+.29,-.83),(.20*J,.18,.19))
        f0=union([skull,mid,cheek,jawl,ch],.50);f0=union([f0,pair(limb((.16,E+.34,-1.00),(.70*w,E+.36,-.76),.09+.05*hard,.08),0)],.25)
        s.face=cut(f0,pair(ball((.45*w,E,-1.32),(.32*eye,.27*eye,.30))),.22)
        zr=s.front(0,E+.02);zt=s.front(0,n+.98)-.16*nose/.62
        nose_=union([curve([(0,E+.10,zr+.09),(0,E-.10,zr+.02),(0,n+.985,zt)],[.06,.065,.125*nose],5),pair(ball((.115*nose,n+.945,zt+.10),(.085*nose,.07*nose,.10*nose))),ball((0,n+.965,zt+.02),(.13*nose,.10*nose,.12*nose))],.07)
        f=union([s.face,nose_],.15)
        # lips: an upper one with a dip, a fuller lower one, and the line between them
        m=n+.625;W=.215;full=.62 if lip else .46;ly=lambda x:m+smile*(x/W)**2;zz=lambda x,y:s.front(x,y,s.face)
        up=curve([(x,ly(x)+.042*full,zz(x,ly(x)+.04)+.012+.03*(abs(x)/W)**2) for x in(-W,-W*.5,-W*.2,0,W*.2,W*.5,W)],[.02,.058*full,.07*full,.055*full,.07*full,.058*full,.02],3)
        lo=curve([(x,ly(x)-.062*full,zz(x,ly(x)-.06)+.012+.03*(abs(x)/W)**2) for x in(-W*.8,-W*.4,0,W*.4,W*.8)],[.02,.072*full,.082*full,.072*full,.02],3)
        f=union([f,union([up,lo],.01)],.035);f=cut(f,curve([(x,ly(x)-.004,zz(x,ly(x))-.075*full+.05*(abs(x)/W)**2) for x in(-W*1.02,-W*.5,0,W*.5,W*1.02)],[.018,.026,.026,.026,.018],3),.025)
        if ears:f=union([f,pair(cut(ball((1.05*w,n+1.12,.12),(.15,.33,.24),(0,-18,8)),ball((1.24*w,n+1.14,-.02),(.10,.19,.12)),.08),0)],.1)
        col=np.array(sk,float);lc=np.array(lip,float)*.45+col*A(.90,.70,.68)*.55 if lip else col*A(.88,.70,.66)
        def paint(p,nn,c):
            x,y,z=p.T;ax=np.abs(x);fr=np.clip((-z-.35)/.3,0,1);st=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1));mixin=lambda c,t,k:c+(np.asarray(t,float)-c)*np.clip(k,0,1)[:,None]
            bl=np.exp(-(((ax-.62*w)/.24)**2+((y-n-1.0)/.17)**2))*fr;c=mixin(c,col*A(1.03,.80,.77),bl*(.30+.14*so))                                   # cheeks
            c=mixin(c,col*A(1.0,.78,.74),np.exp(-((x/.16)**2+((y-n-.96)/.13)**2))*st(-.95,-1.15,z)*.45)                                              # tip of the nose
            c=mixin(c,col*A(.70,.52,.52),np.exp(-(((ax-.45*w)/.34)**2+((y-E-.12)/.20)**2))*fr*.30)                                        # the hollow over the eye
            c=mixin(c,col*A(.80,.64,.64),np.exp(-(((ax-.44*w)/.25)**2+((y-E+.29)/.055)**2))*fr*(.10+.22*min(age,1.5)))                            # under it
            if False:c=mixin(c,col*A(.80,.76,.80),st(n+.62,n+.34,y)*fr*.30)                                                          # a trace of beard
            for q,k in((.30,age*.30),(.42,age*.24)):c=mixin(c,col*A(.62,.46,.44),np.exp(-((ax-q*(1+.6*(n+.95-y)))/.022)**2)*st(n+.5,n+.65,y)*st(n+1.0,n+.85,y)*fr*k)   # lines beside the mouth
            u=np.clip(x/W,-1.2,1.2);l=m+smile*u*u;arch=np.maximum(1-u*u,0)**.55;top=.115*full*arch*(1-.24*np.exp(-(u/.13)**2));bot=.150*full*arch;d=y-l
            k=(st(top+.012,top-.012,d)*(d>=0)+st(-bot-.012,-bot+.012,d)*(d<0))*(np.abs(u)<1)*fr;tone=lc*(np.where(d>0,.84,1.06)+.10*np.exp(-((d+.075*full)/.03)**2))[:,None];c=c+(tone-c)*(k*(.92 if lip else .62))[:,None]
            c=mixin(c,lc*A(.40,.30,.32),np.exp(-(d/.013)**2)*st(1.06,.98,np.abs(u))*fr*.9);c=mixin(c,col*A(.45,.32,.32),np.exp(-(((ax-.075*nose)/.035)**2+((y-n-.895)/.022)**2))*(nn[:,1]<.1)*fr*.35)   # the mouth's line, nostrils
            return c
        s.add("head","head",f,sk,"skin",cell=.062,paint=paint);s.skull=f
        # calm eyes: lids rest on the iris, the colour is soft and little white shows
        ex=.45*w;ez=s.front(ex,s.eye);h=.245*eye*(1+.08*so);R=A(.28*eye,h,.21);ball_=pair(ball((ex,s.eye,ez+.13),R,(0,-14,0)))
        s.add("head","eyes",ball_,white if glow else tuple(int(v*.93) for v in white),"glow" if glow else "gloss",cell=.045,paint=None if glow or not iris else s.look(iris,ex,eye,white))
        edge=s.eye+.150*eye;up=pair(both(ball((ex,s.eye,ez+.13),R+.045,(0,-14,0)),half((.10,-1,0),-(edge)+.10*ex),.02))
        if not glow:s.add("head","eyelid",up,tuple(int(v*.94) for v in sk),"skin",cell=.045)
        # the line of the lashes, along the lid's edge
        lid=[(ex-.29*eye,s.eye+.0*eye),(ex-.13*eye,edge),(ex+.12*eye,edge+.02),(ex+.30*eye,s.eye+.045*eye)]
        big=union([s.face,pair(ball((ex,s.eye,ez+.13),R+.045,(0,-14,0)))],.02);P=[(x,y,s.front(x,y,big)-.012) for x,y in lid];r=.030 if lash is None else .042
        if lash:P[-1]=(P[-1][0]+.10,P[-1][1]+.05,P[-1][2]+.06)
        s.add("head","lids",pair(curve(P,[.02,r,r*1.1,.02])),lash or (58,38,40),"skin",cell=.032)
        if brow:
            # the brows tell faces apart: how thick, how arched, how much they rise outwards, how long
            t,arch,rise,L=brows;t*=.060;B=[(ex-.29+.65*L*u,s.eye+.40+t*.5+arch*(1-((u-.62)/(.62 if u<.62 else .50))**2)+rise*(u-.35)) for u in np.linspace(0,1,8)]
            s.add("head","brow",pair(curve([(x,y,s.front(x,y)-t*.45) for x,y in B],[t*.8,t,t*1.1,t*1.1,t,t*.85,t*.6,t*.25],3)),brow,"hair",cell=.036)

    def cap(s,out=.22,line=.35,back=-.2,side=.1):   # hair close to the skull: how far out, the hair line, how low at the back
        n=s.neck;sk=ball((0,n+1.52,.12),(1.10+out,1.20+out,1.18+out));front=half((0,-.42,-1),.62 -.42*(n+1.5)+line*0);
        return cut(sk,both(box((0,n+.35+line,-1.3),(1.0,1.15,1.35),.45),slab(-9,n+1.98),.2),.22)
# ---------- hair made of locks: broad flat ribbons that lie over each other. Each knows which way it runs, so the strands are painted along it
def strand(pts,w,tip=.03,flat=1.7,mid=(0,0,0),n=5,root=.8):
    k=len(pts);line=curve(pts,[w*(root if i==0 else 1.) if i<k-1 else tip for i in range(k)],n);Q,R=line.line;c=A(*mid);L=np.r_[0,np.cumsum(length(Q[1:]-Q[:-1]))]
    T=np.gradient(Q,axis=0);T/=length(T)[:,None];O=Q-np.stack([np.full(len(Q),c[0]),np.minimum(Q[:,1],c[1]),np.full(len(Q),c[2])],1);O-=T*(O*T).sum(1)[:,None];O/=np.maximum(length(O),1e-6)[:,None];S=np.cross(T,O)
    def run(p):   # distance, how far along (and as a part of the whole), how far round. Directions turn smoothly from joint to joint, so no steps show
        best=None
        for i in range(len(Q)-1):
            ba=Q[i+1]-Q[i];t=np.clip((p-Q[i])@ba/max(ba@ba,1e-9),0,1);v=p-Q[i]-t[...,None]*ba;mix=lambda X:(v@X[i])*(1-t)+(v@X[i+1])*t
            a,b,e=mix(S),mix(O),mix(T);d=(np.sqrt(a*a+(b*flat)**2+e*e)-(R[i]+(R[i+1]-R[i])*t))/(.5+.5*flat);new=(d,L[i]+t*(L[i+1]-L[i]),a+np.where(b<0,np.sign(a)*np.abs(b),0))
            if best is None:best=new
            else:q=d<best[0];best=[np.where(q,x,y) for x,y in zip(new,best)]
        return best[0],best[1],best[1]/L[-1],best[2]
    s=Sh(lambda p:run(p)[0],line.lo-.05,line.hi+.05);s.run=run;return s
def strands(pts,w,**k):return [strand([(q*x,y,z) for x,y,z in pts],w,**k) for q in(1,-1)]
def plait(pts,w,m=8,side=(1,0,0),end=.7):   # a braid: locks that cross over each other in turn. end: how much thinner it gets
    Q=curve(pts,[w]*len(pts),10).line[0];X=A(*side);at=lambda t:A(*[np.interp(t/m*(len(Q)-1),np.arange(len(Q)),Q[:,i]) for i in range(3)]);P=[]
    for i in range(m):
        k=w*(1-(1-end)*i/m);q=(-1)**i;c=at(i+.8);P.append(strand([at(i-.15)+X*q*k*.62,at(i+.55)+X*q*k*.52,at(i+1.25)+X*q*k*.02,at(min(i+1.8,m))-X*q*k*.34],k*.72,tip=k*.34,flat=1.3,mid=tuple(c+A(0,0,-3*np.sign(c[2]) if abs(c[2])>.1 else 1)),root=.7))
    return P
def scalp(sh,top):   # hair close to the head, combed away from the crown
    def run(p):v=p-A(*top);r=np.hypot(v[...,0],v[...,2]);u=np.arctan2(r,-v[...,1]+2.2)*1.6;return sh(p),u,np.full(r.shape,.15),np.arctan2(v[...,0],v[...,2])*1.3
    sh.run=run;return sh
def combed(n,rows,r=1.25,swirl=0.,seed=3,flat=1.7):   # short hair, in rows of locks that fan out from the crown. A row: (azimuths, root and tip in degrees from the crown, width, flick outwards)
    out=[];rng=np.random.RandomState(seed)
    def at(a,f,k):a,f=math.radians(a),math.radians(f);return (math.sin(a)*math.sin(f)*k*.98,n+1.5+math.cos(f)*k*1.04,-math.cos(a)*math.sin(f)*k*1.04+.12)
    for az,f0,f1,w,fl in rows:
        for a in az:
            j=rng.uniform(-1,1);e=f1+j*5;t=swirl*(1 if j>-.3 else -1);out.append(strand([at(a-t*.7,f0,r-.10),at(a-t*.25,f0+(e-f0)*.38,r+.07),at(a+t*.25,f0+(e-f0)*.74,r+.07),at(a+t*1.1,e,r+fl)],w*(1+.12*j),mid=(0,n+1.4,.1),flat=flat))
    return out
def hairdo(parts,k=.05):
    s=union(parts,k)
    def flow(p):   # along, part of the whole, round, which lock, and how near the next lock is
        D=[x.run(p) for x in parts];d=np.stack([x[0] for x in D]);i=d.argmin(0);o=np.sort(d,0);g=np.take_along_axis;return tuple(g(np.stack([x[j] for x in D]),i[None],0)[0] for j in(1,2,3))+(i,o[1]-o[0])
    s.flow=flow;return s
def whiskers(n,base,long,wave=0.,close=.6,w=.30,mouth=(.34,.11,.45),at=.60):   # locks from the cheeks and the chin. long: how far down, close: how much they draw together, wave: how much they wind
    M=dict(mid=(0,n+.6,.3),root=.4);P=[scalp(base,(0,n+.9,-.4))]
    for x,y,z,l in((.20,.40,-1.08,1.),(.56,.46,-.98,.86),(.86,.66,-.66,.62),(1.02,1.02,-.34,.34)):
        e=n+y-long*l;m=(n+y+e)/2;c=1-(1-close)*l;P+=strands([(x,n+y,z),(x*1.04+wave,m+(n+y-m)*.4,z-.30*l),(x*(1+c)/2-wave,m-(m-e)*.35,z-.40*l),(x*c+wave*.8,e,z*.96-.12*l)],w*(1-.12*(x>.9)),**M)
    P.append(strand([(0,n+.35,-1.12),(wave*.6,n-.1-long*.25,-1.46),(-wave,n-.1-long*.66,-1.50),(wave*.5,n+.1-long*1.08,-1.30)],w*1.05,**M))
    h=hairdo(P,.06);c=cut(h,ball((0,n+at,-1.35),mouth),.1);c.flow=h.flow;return c
def lock(pts,r,tip=.03,flat=None):   # a lock of hair, thick in the middle
    n=len(pts);return curve(pts,[r*(.75 if i==0 else 1.) if i<n-1 else tip for i in range(n)])
def leaf(c,l,w,ang,thick=.06):return both(ball(c,(w,l,thick*2),ang),ball(c,(w,l,thick*2),ang),0)
def flower(c,r,ang=None,n=5,lift=.35):   # petals round a middle, facing along -Z before turning
    M=rot(*(ang or(0,0,0)));P=[]
    for i in range(n):
        a=2*math.pi*i/n;d=M@A(math.sin(a)*r*.62,math.cos(a)*r*.62,-lift*r*.3);P.append(ball(A(*c)+d,(r*.46,r*.46,r*.24),ang))
    return union(P,.06*r)

def skirt(s,name,col,to,low,rx=(1.9,1.35),rz=(1.6,1.02),wave=(13,.12),hem=None,hem_col=GOLD,hem_tall=.36,cell=.12):   # from the belt down to `low`
    y0=s.pel+.35;c=(y0+low)/2;h=(y0-low)/2;t=tube((0,c,0),(-h,-h*.1,h),(rx[0],(rx[0]+rx[1])*.53,rx[1]),(rz[0],(rz[0]+rz[1])*.53,rz[1]),.09,wave=wave)
    s.add("body",name,t,col,"cloth",to=to,fade=.8,cell=cell)
    if hem_col:s.add("body",name+"_hem",both(grow(t,.05),slab(low+.03,low+.03+hem_tall),.05),hem_col,"cloth",cell=.1)
    return t
def hang(s,f,col,to,part=.5,name="cape",**k):   # a cloak in two halves: one swings from the shoulders, the other from the first. fighter_model.gd moves them
    if "cape" not in s.at:
        s.cape_lo,s.cape_hi=max(f.lo[1],0.),f.hi[1]
        s.fold=s.sho-(s.sho-max(f.lo[1],0.))*part;s.joint("cape","body",(0,s.sho+.15,.95));s.joint("cape_tip","cape",(0,s.fold,1.5))
    s.add("cape",name,both(f,slab(s.fold-.3,99),.03),col,"cloth",to=to,fade=.8,**k)
    s.add("cape_tip",name+"_tip",both(f,slab(-99,s.fold+.3),.03),col,"cloth",to=to,fade=.8,**k)
def emblem(s,polys,cuts=(),y=6.6,size=1.4,ink=(250,212,110)):   # painted on the back of the cloak; call before cape()
    import paint as Paint;s.emblem=(Paint.drawing(polys,cuts),(0,y),size,ink)
SKULL=([(0,.22,.62),[(-.36,-.2),(.36,-.2),(.30,-.78),(-.30,-.78)]],[(-.25,.12,.18),(.25,.12,.18),[(0,-.02),(-.09,-.24),(.09,-.24)],[(-.13,-.5),(-.09,-.5),(-.09,-.8),(-.13,-.8)],[(.13,-.5),(.09,-.5),(.09,-.8),(.13,-.8)]])
SUN=([(0,0,.42)]+[[(math.sin(a-.16)*.5,math.cos(a-.16)*.5),(math.sin(a)*.97,math.cos(a)*.97),(math.sin(a+.16)*.5,math.cos(a+.16)*.5)] for a in np.arange(12)*math.pi/6],[])
SNAKE=([(math.sin(a)*.72,math.cos(a)*.72,.05+.13*(a/5.6)) for a in np.linspace(0,5.6,90)]+[[(-.70,.36),(-.50,.86),(-.10,.70),(-.36,.40)]],[(-.38,.62,.06)])
def cape(s,col,to,low=1.2,wide=1.,top=None,y=None):
    y=y or s.sho+.2;w=wide;P=[curve([(x*.8*w,y,.8),(x*1.0*w,y-2.2,1.45),(x*1.15*w,(y+low)/2-1.,1.85),(x*1.3*w,low,2.35)],[.32,.42,.46,.40]) for x in(-1.35,-.45,.45,1.35)]
    hang(s,union(P,1.2),col,to,cell=.17)
def collar(s,cols,R=1.62,step=.25,neck=.72,down=.92):   # broad collar: rings of colour round an open neck
    hole=ball((0,s.sho+.42,-.4),(neck,neck*1.05,9))
    for i,c in enumerate(cols):
        r=R-step*i;s.add("body","collar_%d"%i,cut(both(both(grow(s.trunk,.12+.045*i),ball((0,s.sho+.12,-.05),(r*1.12,r*down,9)),.05),slab(s.sho-3,s.sho+.9),.05),hole,.05),c,"metal" if tuple(c)==GOLD else "gloss",cell=.07)
def belt(s,col=GOLD,kind="metal",y0=.12,y1=.62,out=.2):s.add("body","belt",band(s.trunk,s.pel+y0,s.pel+y1,out),col,kind)
def on_belt(s,ang,y=.1,out=.0):   # a spot on the hips: ang 0 is the front, positive to the fighter's right
    a=math.radians(ang);d=A(math.sin(a),0,-math.cos(a));o=A(0,s.pel+y,0);t=3.2
    for _ in range(50):
        k=float(s.trunk((o+d*t)[None])[0])
        if k<.01:break
        t-=k*.8
    return o+d*(t+.14+out),(0,-ang,0)
def pouch(s,ang,col=LEATHER,r=1.,name="pouch",clasp=GOLD):   # a small bag with a flap and a clasp
    c,t=on_belt(s,ang,-.12,.16);M=rot(*t);dk=tuple(int(v*.72) for v in col)
    s.add("body",name,box(c,(.36*r,.36*r,.20*r),.12*r,t),col,"leather",cell=.06);s.add("body",name+"_flap",box(c+M@A(0,.15*r,-.05*r),(.40*r,.24*r,.21*r),.10*r,t),dk,"leather",cell=.06)
    s.add("body",name+"_clasp",ball(c+M@A(0,-.05*r,-.27*r),(.09*r,.11*r,.06*r),t),clasp,"metal",cell=.035)
def gourd(s,ang,col,cord,name="gourd"):
    c,t=on_belt(s,ang,-.1,.22);s.add("body",name,union([ball(c+A(0,-.48,0),(.33,.36,.33)),ball(c+A(0,.02,0),(.21,.24,.21)),limb(c+A(0,.2,0),c+A(0,.36,0),.08,.07)],.12),col,"gloss",cell=.055)
    s.add("body",name+"_cord",union([ring(c+A(0,-.16,0),.19,.05),limb(c+A(0,.0,.1),c+A(0,.42,.12),.035,.035)],.03),cord,"cloth",cell=.04)
def scabbard(s,ang,long,col,metal=GOLD,r=.17,name="scabbard",tilt=22):   # a sheathed blade, hilt forward
    c,t=on_belt(s,ang,.15,.22);d=A(0,-math.cos(math.radians(tilt)),math.sin(math.radians(tilt)));e=c+d*long;h=c-d*.55
    s.add("body",name,limb(c,e,r,r*.72),col,"leather",cell=.06);s.add("body",name+"_fit",union([ball(e,r*1.0),limb(c-d*.02,c+d*.16,r*1.25,r*1.25)],0),metal,"metal",cell=.05)
    s.add("body",name+"_hilt",limb(c-d*.12,h,r*.55,r*.5),(70,48,40),"leather",cell=.045);s.add("body",name+"_guard",union([box(c-d*.10,(r*.6,.07,r*1.9),.05,(-tilt,0,0)),ball(h-d*.06,r*.85)],0),metal,"metal",cell=.045)
def keys(s,ang,name="keys"):
    c,t=on_belt(s,ang,-.18,.16);R=rot(*t);s.add("body",name+"_ring",ring(c,.24,.045,(90,-ang,0)),GOLD,"metal",cell=.035);P=[]
    for i,x in enumerate((-.17,0,.17)):b=c+R@A(x,-.24,-.03*i);e=b+R@A(x*.5,-.62-.08*(i%2),0);P+=[limb(b,e,.042,.042),limb(e+A(0,.05,0),e+A(0,.05,0)+R@A(.14,0,0),.04,.04),limb(e+A(0,.17,0),e+A(0,.17,0)+R@A(.11,0,0),.04,.04),ball(b,.075)]
    s.add("body",name,union(P,.02),IRON,"metal",cell=.035)
def pauldrons(s,col=GOLD,kind="metal",r=1.,rim=None,drop=.3):
    x,S=s.sx+.08,s.sho;s.both("arm_%s","pauldron",both(ball((x,S-.12,0),(.92*r,.86*r,.92*r)),slab(S-drop-.12,S+3),.12),col,kind)
    s.both("arm_%s","pauldron_rim",ring((x,S-drop-.05,0),.88*r,.10*r),rim or col,kind,cell=.09)
def bracers(s,col=GOLD,kind="metal",y0=.08,y1=1.3,out=.11):s.both("arm_%s","bracer",band(s.lower,s.wri+y0,s.wri+y1,out),col,kind)
def shaft(s,lo,hi,r=.15,col=WOOD,kind="wood",name="shaft",grips=GOLD):
    x,y,z=s.at["weapon"];l=limb((x,y-lo,z),(x,y+hi,z),r,r);s.add("weapon",name,l,col,kind,cell=.1)
    if grips:s.add("weapon",name+"_rings",union([band(l,y+h,y+h+.2,.08) for h in(-lo+.1,-1.0,.9,hi-.35)],0),grips,"metal",cell=.07)
    return x,y,z
def fist(n,s):   # the hand you see on your own screen: closed round something upright, back of the hand to +X, wrist to +Z, thumb on top
    import paint as Paint
    col,kind,q=s.own_hand;f=Fig();f.name="fist_"+n;f.painted=True;f.thin=.05;f.top=.1;f.finish=lambda node,name,kind_,p:{"work":[],"coat":"fur" if n in("hun_batz","sun_wukong") and name=="fist" else None};bone=n=="ah_puch"
    w=.80 if bone else 1.-.10*s.soft;Q=lambda *v:tuple(x*q for x in v);P=lambda pts,r:curve([Q(*p) for p in pts],[x*q for x in r],5)
    fi=[]
    for i in range(4):
        y=.315-.205*i;r=(1.,1.06,1.,.86)[i]*w;k=(0,.03,.01,-.05)[i];fi.append(P([(.31,y*.94,.02),(.33,y,-.20-k),(.20,y,-.40-k),(-.08,y-.01,-.44-k),(-.31,y-.02,-.27),(-.30,y-.02,-.04)],[.13*r,.128*r,.124*r,.116*r,.112*r,.09*r]))
    kn=union([ball(Q(.355,(.315-.205*i),-.17),q*.112*w) for i in range(4)],0)
    if bone:palm=union([P([(.30,.295-.19*i,-.10),(.25,.22-.14*i,.30),(.12,.12-.08*i,.66)],[.075,.06,.07]) for i in range(4)]+[ball(Q(.10,0,.72),Q(.20,.24,.18))],.05)
    else:palm=union([box(Q(.25,.0,.20),Q(.135*w,.385*w,.32),.13*q,(0,8,0)),ball(Q(.06,.14,.36),Q(.20*w,.26*w,.28)),ball(Q(.08,-.18,.32),Q(.17*w,.22*w,.28)),limb(Q(.13,-.01,.42),Q(.12,-.02,.86),.255*q*w,.225*q*w)],.16*q)
    th=P([(.08,.26,.42),(-.18,.42,.24),(-.37,.40,-.02),(-.37,.33,-.26)],[.16*w,.15*w,.135*w,.10*w])
    h=union([union([palm,kn],.10*q),union(fi,.012*q),th],.045*q)
    if not bone:h=cut(h,union([curve([Q(.10,.315-.205*i,-.565),Q(.02,.315-.205*i,-.575),Q(-.06,.315-.205*i,-.565)],[.012*q]*3) for i in range(4)],0),.03)
    def tone(p,nn,c):   # knuckles and fingertips warmer
        k=np.zeros(len(p))
        for i in range(4):
            for a in((.36,.315-.205*i,-.20),(-.33,.30-.205*i,-.20)):k=np.maximum(k,np.exp(-((p/q-A(*a))**2).sum(1)/.012))
        k=np.maximum(k,np.exp(-((p/q-A(-.40,.34,-.22))**2).sum(1)/.02));return c+(np.asarray(col,float)*A(1.02,.76,.70)-c)*(k*.42)[:,None]
    f.add("root","fist",h,col,kind,cell=.045*q,paint=tone if kind=="skin" else None)
    if kind=="skin" and n not in("hun_batz","sun_wukong"):f.add("root","nail",both(ball(Q(-.462,.36,-.235),Q(.05,.062,.09),(0,-14,0)),half((0,0,1),9),.01),tuple(min(255,int(v*1.02+14)) for v in col),"gloss",cell=.02*q)
    keep=Paint.SIZE;Paint.SIZE=1024;f.save(HERE+"/../../art/models/fist_%s.glb"%n);Paint.SIZE=keep
def one(n):
    F=FIGS[n]();tr=F.save(HERE+"/../../art/models/%s.glb"%n);import merge;merge.merge(HERE+"/../../art/models/%s.glb"%n)
    if hasattr(F,"own_hand"):fist(n,F)
    return n,F.top,F.eye,tr
def main():
    import smooth_first,smooth_second,smooth_third,smooth_fourth,smooth_fifth,smooth_sixth,smooth_seventh,smooth_eighth
    here=HERE;out=here+"/../../art/models";f=here+"/../../scripts/heroes.gd"
    from multiprocessing import Pool
    with Pool(4) as po:done=po.map(one,sys.argv[1:] or list(FIGS),1)
    for n,top,eye,tr in done:
        t=open(f).read();i=t.index('\t"%s": {'%n);j=t.index('"top": ',i);k=t.index(",\n",j)
        t=t[:j]+'"top": %g, "eye": %g'%(round(top,2),round(eye,2))+t[k:];open(f,"w").write(t);print(n,tr,"triangles")
if __name__=="__main__":
    sys.modules["smooth"]=sys.modules["__main__"];main()
