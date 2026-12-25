"""Xiuhtecuhtli, the thirty-third"""
from smooth import *
from smooth_fourth import panel
from smooth_fifth import thin
from smooth_sixth import step
TQ=(44,186,182);TD=(20,112,128);SH=(250,238,214);RD=(206,64,46);INK=(38,30,38);FL=(255,168,56);FH=(255,232,150)
def tiles(size=.30,dark=.80,at=None):   # turquoise mosaic: small set stones, no two quite the same shade
    def run(p,m,c):
        q=np.stack([np.arctan2(p[:,0],-p[:,2])*1.4 if at is None else p[:,at],p[:,1]],1)/size;i=np.floor(q);f=np.abs(q-i-.5).max(1)
        h=np.sin(i[:,0]*12.9+i[:,1]*78.2)*43758.5;h-=np.floor(h);return c*((.80+.36*h)*(1-(1-dark)*step(.41,.49,f)))[:,None]
    return run
def tongue(b,h,w,lean=(0,0,0)):b=A(*b);l=A(*lean);return curve([b,b+A(0,h*.38,0)-l*.25,b+A(0,h,0)+l],[w*.75,w,.03])
@fig
def xiuhtecuhtli():
    SK=(172,76,58);s=Person("xiuhtecuhtli",SK,bulk=1.42,hips=.98,shoulder=2.38,fist=1.16);s.trim="fret";n,S,P=s.neck,s.sho,s.pel
    s.arms();s.legs(boot=SH,high=.95,hide=4.9);s.chest(SK,"skin")
    s.both("shin_%s","greave",both(band(s.calf,1.5,2.7,.12),half((0,0,1),9),.05),TQ,"gloss",cell=.07);s.both("shin_%s","greave_rims",union([band(s.calf,h,h+.16,.17) for h in(1.42,2.62)],0),GOLD,"metal",cell=.07)
    collar(s,(GOLD,SH,TQ,TD,GOLD),1.98,.24,.80,.86);hole=s.front(0,S-1.75,grow(s.trunk,.10))
    # the fire butterfly on his chest
    z=hole-.05;wing=lambda q:[(q*.10,S-1.72),(q*.95,S-1.22),(q*1.12,S-1.62),(q*.78,S-1.92),(q*.86,S-2.30),(q*.42,S-2.36)]
    def leaf_(q,k,d):P_=[(x*k,(y-S+1.8)*k+S-1.8) for x,y in wing(q)];return union([limb((P_[i][0],P_[i][1],z+.30*abs(P_[i][0])-d),(P_[j][0],P_[j][1],z+.30*abs(P_[j][0])-d),.20*k,.20*k) for i,j in((0,1),(1,2),(2,3),(3,4),(4,5),(5,0),(0,3),(0,2))],.14)
    s.add("body","butterfly",union([thin(leaf_(q,1.,0),z,1.7) for q in(1,-1)],.03),TQ,"gloss",cell=.055,paint=tiles(.22,.80,0));s.add("body","butterfly_mark",union([ball((q*.62,S-1.60,z-.12),(.20,.16,.12)) for q in(1,-1)]+[ball((q*.52,S-2.12,z-.10),(.13,.12,.10)) for q in(1,-1)]+[limb((0,S-1.42,z-.10),(0,S-2.36,z-.10),.11,.07)],0),GOLD,"metal",cell=.05)
    belt(s,INK,"leather",y1=.74,out=.27);s.add("body","belt_studs",union([ball(on_belt(s,a,.40,-.02)[0],.15) for a in np.arange(12)*30+15],0),TQ,"gloss",cell=.06)
    t=skirt(s,"kilt",SH,(214,196,170),4.5,(2.3,1.72),(1.95,1.36),(11,.11),hem_col=TQ,hem_tall=.40);panel(s,t,.62,3.1,TQ,TD,((3.45,.30),(P-1.3,.24)),point=.35);s.add("body","buckle",union([disc((0,P+.42,-1.86),.50,.13,.10,(90,0,0)),],0),GOLD,"metal",cell=.06);s.add("body","buckle_gem",ball((0,P+.42,-1.98),(.26,.26,.12)),RD,"gloss",cell=.05)
    bracers(s,TQ,"gloss",y1=1.45,out=.13);s.both("arm_%s","bracer_rims",union([band(s.lower,s.wri+h,s.wri+h+.18,.20) for h in(.04,1.32)],0),GOLD,"metal",cell=.07);s.both("arm_%s","armlet",band(s.upper,S-1.62,S-1.20,.12),GOLD,"metal",cell=.08)
    # shoulders: shells with tongues of flame rising from them
    pauldrons(s,TQ,"gloss",1.14,rim=GOLD,drop=.34);x=s.sx+.08
    # the face: bands of black across the eyes and the chin
    keep=s.add;E=s.eye
    def add(node,name,sh,col,kind="cloth",**k):
        if name=="head":
            q=k["paint"]
            def bands(p,nn,c):
                c=q(p,nn,c);y=p[:,1];fr=step(.35,.15,p[:,2]);w=(step(E-.30,E-.26,y)*step(E+.24,E+.20,y)+step(n+.10,n+.14,y)*step(n+.47,n+.43,y))*fr;return c+(A(*INK)*(.80+.28*c.mean(1)/max(float(np.median(c.mean(1))),1.))[:,None]-c)*np.clip(w,0,1)[:,None]*.93
            k["paint"]=bands
        if name=="eyelid":col=(58,46,54)
        return keep(node,name,sh,col,kind,**k)
    s.add=add;s.head(brows=(1.7,.05,.10,1.05),iris=(255,176,60),brow=(30,24,30),jaw=1.12,wide=1.05,smile=.03,nose=1.2,age=.5,lip=(150,62,52));s.add=keep
    s.add("head","nose_plug",union([limb((-.17,n+.87,-1.36),(.17,n+.87,-1.36),.05,.05),pair(ball((.19,n+.87,-1.35),.075))],.02),TQ,"gloss",cell=.03);s.add("head","ear_spools",pair(disc((1.34,n+.98,-.10),.36,.13,.10,(0,0,90))),TQ,"gloss",cell=.055);s.add("head","ear_gold",pair(disc((1.46,n+.98,-.10),.18,.10,.06,(0,0,90))),GOLD,"metal",cell=.045)
    s.add("head","hair",hairdo([scalp(s.cap(.13,.62),(0,n+2.6,-.5))]+strands([(1.02,n+1.75,-.30),(1.22,n+1.1,-.05),(1.18,n+.35,.05),(1.30,n-.35,.0)],.27,mid=(0,n+1.4,.1))+strands([(1.0,n+1.5,.5),(1.18,n+.7,.70),(1.08,n-.2,.85),(1.2,n-.9,.95)],.38,mid=(0,n+1.4,.1))+strands([(.42,n+1.5,1.12),(.48,n+.5,1.30),(.40,n-.5,1.35),(.5,n-1.2,1.45)],.42,mid=(0,n+1.4,.1))),INK,"hair")
    # the stepped crown of turquoise
    cr=lambda w,lo,hi,o=0.:both(shell(ball((0,n+1.60,.10),(1.42+o,2.6,1.46+o)),.13,.02),both(box((0,(lo+hi)/2,-1.3),(w,(hi-lo)/2,1.35),.05),slab(lo,hi),.03),.03)
    s.add("head","crown_band",union([ring((0,n+2.02,.10),1.33,(.15,.24),(5,0,0),(1.,1.03))],0),GOLD,"metal",cell=.07);fz=lambda y:-1.32+.10*(y-n-2.)
    tier=[box((0,n+2.45,fz(n+2.45)),(1.22,.32,.15),.05,(-5,0,0)),box((0,n+2.95,fz(n+2.95)),(.84,.34,.15),.05,(-5,0,0)),box((0,n+3.45,fz(n+3.45)),(.48,.36,.15),.05,(-5,0,0)),both(box((0,n+3.95,fz(n+3.95)),(.48,.50,.15),.04,(-5,0,0)),Sh(lambda p:(np.abs(p[:,0])*1.+(p[:,1]-(n+4.38)))*.7,(-1,n+3,-3),(1,n+5,1)),.03)]
    s.add("head","crown",union(tier,.03),TQ,"gloss",to=TD,cell=.06,paint=tiles(.24,.80,0));s.add("head","crown_studs",union([ball((q*xx,n+yy,fz(n+yy)-.16),.10) for q in(1,-1) for xx,yy in((1.05,2.55),(.68,3.05),(.33,3.55))]+[ball((0,n+3.9,fz(n+3.9)-.16),.12)],0),GOLD,"metal",cell=.045)
    s.add("head","crown_gem",ball((0,n+2.62,fz(n+2.62)-.14),(.32,.38,.16)),RD,"gloss",cell=.05)
    s.add("head","crown_sides",pair(union([box((1.22,n+2.42,-.55),(.13,.32,.42),.05,(0,-22,0)),box((1.36,n+2.34,.18),(.12,.25,.38),.05,(0,0,0))],.03)),TQ,"gloss",cell=.06,paint=tiles(.24,.80,2))
    # Xiuhcoatl on his back: a serpent of turquoise tiles that climbs over his left shoulder, fire along its spine, its nose curled back
    pts=[(.9,P-1.9,2.2),(1.75,P-.6,2.15),(1.2,P+.9,1.95),(-.6,P+1.75,2.0),(-1.75,P+2.7,2.05),(-1.7,S+.45,2.0),(-1.75,S+1.55,1.35),(-2.0,S+2.0,.25)];R=[.16,.34,.46,.56,.60,.60,.54,.50]
    L=[0.]
    for a,b in zip(pts[:-1],pts[1:]):L.append(L[-1]+float(np.linalg.norm(A(*a)-A(*b))))
    s.add("body","coatl",curve(pts,R,6),TQ,"gloss",to=TD,cell=.075,paint=tiles(.34,.80));seg=[]
    from math import atan2
    s.add("body","coatl_tail",union([thin(tongue((.75+d,P-3.1+.2*abs(d),2.25),1.35,.17,(0,0,0)),2.25,1.4) for d in(-.3,0,.3)],.03),FL,"glow",cell=.06)
    fp=[(1.55,P+.55,2.35,(-.1,.5)),(.35,P+1.75,2.45,(0,.55)),(-1.0,P+2.55,2.55,(0,.55)),(-1.85,P+3.3,2.55,(0,.55)),(-1.85,S+.9,2.35,(0,.6)),(-1.85,S+1.75,1.65,(0,.6))]
    s.add("body","coatl_flames",union([tongue((a,b-.15,c),1.0,.22,(l[0],0,l[1])) for a,b,c,l in fp],0),FL,"glow",cell=.06)
    h=A(-2.05,S+2.15,-.35);hd=union([ball(h,(.60,.50,.72)),ball(h+A(0,-.12,-.75),(.46,.30,.60)),pair_h(h,.30,.28,-.1,.22)],.18);hd=cut(hd,union([curve([h+A(q*.10,-.30,-1.45),h+A(q*.44,-.26,-.9),h+A(q*.50,-.14,-.3)],[.05,.055,.02]) for q in(1,-1)],0),.04)
    s.add("body","coatl_head",hd,TQ,"gloss",cell=.06,paint=tiles(.22,.80));s.add("body","coatl_nose",curve([h+A(0,.02,-1.10),h+A(0,.35,-1.55),h+A(0,.95,-1.50),h+A(0,1.20,-1.02),h+A(0,.92,-.75)],[.26,.25,.21,.16,.08],5),TQ,"gloss",to=FL,cell=.055)
    s.add("body","coatl_eyes",union([ball(h+A(q*.42,.20,-.28),(.15,.13,.18)) for q in(1,-1)],0),FL,"glow",cell=.045);s.add("body","coatl_lids",union([both(ball(h+A(q*.42,.20,-.28),(.21,.20,.26)),half((0,-1,0),-(h[1]+.24)),.02) for q in(1,-1)],0),TD,"gloss",cell=.04);s.add("body","coatl_pupils",union([ball(h+A(q*.58,.20,-.34),(.05,.12,.05)) for q in(1,-1)],0),INK,"gloss",cell=.03);s.add("body","coatl_fangs",union([curve([h+A(q*.24,-.28,-1.18),h+A(q*.25,-.55,-1.25),h+A(q*.22,-.72,-1.15)],[.08,.06,.01]) for q in(1,-1)],0),SH,"gloss",cell=.03);s.add("body","coatl_crest",union([tongue(h+A(d,.35,.15+.12*i),.85-.12*i,.17,(d*.6,0,.3)) for i,d in enumerate((0,-.28,.28))],.02),FL,"glow",cell=.05)
    # the fire drill, alight
    s.grip();x,y,z=shaft(s,5.0,5.2,.17,(116,74,52));s.add("weapon","drill_wrap",limb((x,y+3.9,z),(x,y+5.0,z),.27,.30),TQ,"gloss",cell=.06,paint=tiles(.22,.80));s.add("weapon","drill_cup",union([limb((x,y+5.05,z),(x,y+5.55,z),.24,.50),ring((x,y+5.55,z),.48,.12)],.04),GOLD,"metal",cell=.06)
    s.add("weapon","flame",union([tongue((x,y+5.5,z),3.1,.36,(.16,0,.1))]+[tongue((x+.27*math.sin(a),y+5.45,z+.27*math.cos(a)),1.35+.75*(i%2),.20,(.42*math.sin(a),0,.42*math.cos(a))) for i,a in enumerate(np.arange(6)*math.tau/6)],.05),FL,"glow",cell=.07);s.add("weapon","flame_blue",union([ball((x,y+5.72,z),(.50,.34,.50))],0),(70,226,214),"glow",cell=.06)
    s.add("weapon","drill_foot",limb((x,y-5.1,z),(x,y-4.6,z),.10,.24),INK,"wood",cell=.05);s.add("weapon","drill_ribbons",union([curve([(x,y+3.95,z),(x+q*.42,y+3.3,z+.22),(x+q*.30,y+2.5,z+.30),(x+q*.62,y+1.8,z+.34)],[.10,.18,.16,.04]) for q in(1,-1)],.02),RD,"cloth",cell=.07);return s
def pair_h(h,dx,y,z,r):return union([ball(h+A(q*dx,y,z),r) for q in(1,-1)],0)
