"""Skins: what each takes off a champion, repaints and puts on. Writes src/shared/Skins/<champion>.luau. python3 tools/gear.py
Pieces are numbered (mesh, piece) as tools/pieces.py lists them. Lengths are the models' own units; forward is -z, up is y."""
import os,sys,base64,math,numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import pieces
A=np.array
class Kit:
    def __init__(s):s.j={};s.rough=[]
    def add(s,joint,V,F,C):
        l=s.j.setdefault(joint,[[],[],[],0]);l[0].append(V);l[1].append(F+l[3]);l[2].append(C);l[3]+=len(V)
    def limb(s,joint,path,wide,thick,cols,sides=7,flat=(0,0,1)):
        """a tapering tube along a path; wide and thick: half sizes along it; cols: colours along it; flat: the way its thin side faces"""
        P=A(path,float);n=len(P);at=np.linspace(0,1,n);u=lambda l:np.interp(at,np.linspace(0,1,len(l)),l)
        W,T=u(wide),u(thick);K=A(cols,float)/255;C=np.stack([np.interp(at,np.linspace(0,1,len(K)),K[:,i]) for i in range(3)],1)
        V,Q=[],[]
        for i in range(n):
            d=P[min(i+1,n-1)]-P[max(i-1,0)];d/=np.linalg.norm(d)+1e-9;z=A(flat,float);z-=d*(z@d)
            if np.linalg.norm(z)<1e-3:z=np.cross(d,[1,0,0])
            z/=np.linalg.norm(z);x=np.cross(d,z)
            for k in range(sides):
                a=2*math.pi*k/sides;V.append(P[i]+x*math.cos(a)*W[i]+z*math.sin(a)*T[i]);Q.append(C[i]*(0.86+0.14*math.sin(a+.8)))
        V+= [P[0],P[-1]];Q+=[C[0]*.8,C[-1]];F=[]
        for i in range(n-1):
            for k in range(sides):
                a,b,c,d=i*sides+k,i*sides+(k+1)%sides,(i+1)*sides+k,(i+1)*sides+(k+1)%sides;F+=[(a,b,c),(b,d,c)]
        for k in range(sides):F+=[(n*sides,(k+1)%sides,k),(n*sides+1,(n-1)*sides+k,(n-1)*sides+(k+1)%sides)]
        V=A(V);F=A(F);c=V.mean(0)
        if np.einsum('ij,ij->i',V[F[:,0]],np.cross(V[F[:,1]],V[F[:,2]])).sum()-c@np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]).sum(0)<0:F=F[:,::-1]
        s.add(joint,V,F,np.clip(A(Q),0,1));e=P[-1]-P[0];s.rough.append((joint,'b',(P[0]+P[-1])/2,e,max(W)*1.5,max(max(T)*1.5,.012),K.mean(0)))
    def ball(s,joint,at,r,col,n=6):
        r=A(r if hasattr(r,'__len__') else (r,)*3,float);at=A(at,float);V,C,F=[],[],[];m=n+2
        for i in range(n+1):
            for k in range(m):
                a,b=math.pi*i/n,2*math.pi*k/m;d=A([math.sin(a)*math.cos(b),math.cos(a),math.sin(a)*math.sin(b)]);V.append(at+d*r);C.append(A(col)/255*(.85+.15*d[1]))
        for i in range(n):
            for k in range(m):
                a,b,c,d=i*m+k,i*m+(k+1)%m,(i+1)*m+k,(i+1)*m+(k+1)%m
                if i>0:F.append((a,b,c))
                if i<n-1:F.append((b,d,c))
        s.add(joint,A(V),A(F),np.clip(A(C),0,1));s.rough.append((joint,'s',at,None,r*2,0,A(col)/255))
    def spike(s,joint,a,b,r,cols,flat=1,sides=6):s.limb(joint,[a,(A(a)+A(b))/2,b],[r,r*.7,.002],[r*flat,r*.7*flat,.002],cols,sides)
    def leaf(s,joint,a,b,w,t,cols,face=(0,0,1),bend=0,n=6):   # a petal or feather from a to b, widest in the middle
        a,b=A(a,float),A(b,float);f=A(face,float);P=[a+(b-a)*k+f*bend*math.sin(math.pi*k)for k in np.linspace(0,1,n)]
        s.limb(joint,P,[w*.35,w*.85,w,w*.8,.004],[t,t,t,t*.7,.002],cols,6,face)
    def ring(s,joint,at,r,thick,col,n=22,tilt=0,rz=None):
        rz=rz or r;P=[A(at)+A([math.cos(a)*r,math.sin(a)*rz*math.sin(tilt),math.sin(a)*rz*math.cos(tilt)])for a in np.linspace(0,2*math.pi,n)]
        s.limb(joint,P,[thick]*2,[thick]*2,[col,col],6,(0,1,0))
    def curl(s,joint,base,side,r,turns,w,cols,out=.06,n=15,start=2.0):   # a horn wound like a ram's
        P=[]
        for k in np.linspace(0,1,n):
            a=start-k*turns*2*math.pi;q=r*(1-k*.55);P.append(A(base)+A([side*(out*k*1.6),math.sin(a)*q,-math.cos(a)*q+0.0]))
        s.limb(joint,P,[w,w*.95,w*.7,w*.35,.004],[w,w*.95,w*.7,w*.35,.004],cols,7,(side,0,0))
BODY,HEAD=1,2
def around(n,r,rz=None,a0=0,span=2*math.pi):
    for k in range(n):a=a0+span*k/(n if span>6.2 else n-1);yield A([math.sin(a)*r,0,-math.cos(a)*(rz or r)]),a
def hades(k):
    ob,em=(34,32,46),(255,170,60)
    for i,(p,a) in enumerate(around(11,.145,.15)):
        h=.34 if i==0 else (.27 if i%2==0 else .18);k.spike(HEAD,p+A([0,.24,.015]),p*1.42+A([0,.24+h,.015]),.026,[ob,(58,52,74),em],.7)
    k.ring(HEAD,(0,.25,.015),.152,.02,(188,194,212))
    k.ball(HEAD,(0,.262,-.15),(.026,.034,.018),em)
    for s in (-1,1):
        for j,(x,y,h) in enumerate([(.15,.37,.12),(.2,.38,.2),(.26,.35,.15)]):k.spike(BODY,(s*x,y,.0),(s*(x+.07),y+h,.03),.03,[ob,(60,54,78),em])
        k.ring(BODY,(s*.19,.3,0),.115,.013,(188,194,212),16)
def achilles(k):
    d,m,l=(112,58,22),(176,104,38),(232,170,86)
    for row,(n,r0,r1,y,z) in enumerate([(17,.115,.235,.11,.035),(14,.10,.19,.12,-.005)]):
        for i in range(n):
            a=2*math.pi*(i+row*.5)/n;c,s=math.cos(a),math.sin(a);q=1+.12*math.sin(i*2.4)
            if row and s<-.75:continue
            k.leaf(HEAD,(c*r0,y+s*r0,z),(c*r1*q,y+s*r1*q-.01,z+.07-row*.03),.036,.016,[d,m,l]if row==0 else[m,l,l],(0,0,1),-.02)
    for i in range(7):k.leaf(HEAD,((i-3)*.028,.2,.05),((i-3)*.05,-.09-.03*(i%2),.17),.036,.02,[m,d,m],(0,0,1),.05)
    k.ball(HEAD,(0,.15,.035),(.128,.115,.115),m);k.ball(HEAD,(0,.225,-.04),(.105,.055,.1),m);k.ball(HEAD,(0,.215,-.13),(.05,.036,.045),l);k.ball(HEAD,(0,.232,-.17),(.02,.014,.014),(60,34,28))
    for s in(-1,1):
        k.ball(HEAD,(s*.085,.285,-.01),(.032,.036,.018),m);k.ball(HEAD,(s*.085,.285,-.022),(.018,.022,.012),(236,190,150))
        k.ball(HEAD,(s*.042,.25,-.115),(.012,.014,.01),(255,220,90));k.spike(HEAD,(s*.03,.2,-.155),(s*.028,.155,-.158),.009,[(250,244,226)]*2)
def zeus(k):
    iv,g=(246,240,222),(240,186,60)
    for s in(-1,1):
        P=[(s*.1,.24,0),(s*.2,.27,-.01),(s*.29,.33,-.03),(s*.32,.43,-.06),(s*.28,.52,-.09)];k.limb(HEAD,P,[.042,.04,.032,.02,.003],[.042,.04,.032,.02,.003],[iv,iv,iv,g,g],8)
        k.ring(HEAD,(s*.115,.245,0),.001,.046,g,4)
        k.leaf(HEAD,(s*.13,.16,.02),(s*.27,.12,.05),.036,.014,[(214,204,196),(246,240,234),(232,190,190)],(0,0,1))
    fl=[(250,160,190),(255,244,250),(255,206,110)]
    def flower(j,p,c,r):
        for i in range(5):a=i*1.257;k.ball(j,A(p)+A([math.cos(a)*r,math.sin(a)*r,-.004]),(r*.72,r*.72,r*.45),c,4)
        k.ball(j,A(p)+A([0,0,-r*.6]),(r*.5,)*3,(255,196,60),4)
    for i,(p,a) in enumerate(around(9,.135,.135,-1.6,3.2)):flower(HEAD,p+A([0,.225+.02*math.cos(a),0]),fl[i%2],.021)
    for i in range(9):
        x=(i-4)/4;flower(BODY,(x*.17,.31-.11*(1-x*x),-.12-.035*(1-x*x)),fl[(i+1)%2],.022)
        k.leaf(BODY,(x*.17,.3-.11*(1-x*x),-.11-.03*(1-x*x)),(x*.2,.24-.12*(1-x*x),-.12-.035*(1-x*x)),.016,.006,[(70,130,70),(120,180,90)])
def medusa(k):
    pk,pe,co=(250,176,170),(250,240,236),(255,110,96)
    for i in range(11):
        a=math.pi*(-.08+1.16*i/10);c,s=math.cos(a),math.sin(a);k.leaf(HEAD,(c*.03,.04+s*.03,.13),(c*.27,.06+s*.3,.17),.05,.014,[pe,pk,(236,120,132)],(0,0,1),.03);k.ball(HEAD,(c*.262,.06+s*.292,.165),.017,pe,5)
    r=np.random.RandomState(4)
    for s in(-1,1):
        for j,(x,h) in enumerate([(.035,.2),(.085,.15)]):
            b=A([s*x,.19,-.06]);t=b+A([s*(.02+x*.5),h,.0]);k.limb(HEAD,[b,(b+t)/2+A([s*.012,0,0]),t],[.016,.012,.006],[.016,.012,.006],[co,co,pk])
            for q,d in((.45,1),(.7,-1)):p=b+(t-b)*q;k.limb(HEAD,[p,p+A([d*s*.03,.025,0]),p+A([d*s*.04,.07,0])],[.011,.008,.005],[.011,.008,.005],[co,co,pk])
    for i,(p,a) in enumerate(around(13,.1,.1,-1.7,3.4)):k.ball(BODY,p+A([0,.235-.035*math.cos(a),0]),.0165 if i!=6 else .026,pe,5)
def wukong(k):
    bl,g,cr=(36,72,168),(240,184,62),(250,240,214)
    for i,(x,t) in enumerate([(-.075,.42),(-.028,.13),(.028,-.13),(.075,-.42)]):
        b=A([x,.12,.12]);d=A([-math.sin(t),math.cos(t),.12]);e=b+d*.62;k.limb(BODY,[b,e],[.008]*2,[.008]*2,[(120,78,46)]*2,6);k.spike(BODY,e,e+d*.07,.018,[g,g])
        o=A([1 if x>0 else -1,0,0.]);n=5
        for j in range(n):   # a stepped flag, longest at the top
            p=b+d*(.6-j*.052);w=.185-.026*j;k.limb(BODY,[p,p+o*w*.5+A([0,-.012,.012]),p+o*w+A([0,-.03,0])],[.036]*3,[.006]*3,[g if j in(0,4) else bl]*2+[g],6)
    for s in(-1,1):
        for i in range(3):k.leaf(BODY,(s*.1,.235,-.02+i*.02),(s*(.24+.02*i),.25-.05*i,-.03+.04*i),.036,.012,[g,cr,bl],(0,1,0),.02)
    k.ball(HEAD,(0,.235,-.118),(.022,.022,.012),(90,220,255));k.ring(BODY,(0,.245,0),.1,.018,cr,18)
def thor(k):
    h0,h1=(74,58,46),(222,198,150)
    for s in(-1,1):k.curl(HEAD,(s*.115,.2,.035),s,.125,1.12,.042,[h1,(190,158,112),h0,(50,40,36)],.075,18,1.5)
    fu=[(66,48,38),(122,92,66),(196,168,130)]
    for row,(n,r,y,dr,dy) in enumerate([(18,.13,.29,.13,-.09),(15,.09,.31,.1,-.03)]):
        for i,(p,a) in enumerate(around(n,1,1)):
            q=A([p[0]*r*1.25,y,p[2]*r*.8]);e=A([p[0]*(r*1.25+dr),y+dy-.02*(i%2),p[2]*(r*.8+dr*.55)]);k.leaf(BODY,q,e,.036,.018,fu,(0,1,0),.02,5)
    for s in(-1,1):k.ball(BODY,(s*.05,.2,-.15),.022,(240,190,70),5)
def persephone(k):
    b,v,c=(34,18,44),(96,34,110),(214,36,66)
    for i in range(9):
        a=math.pi*(.02+.96*i/8);x,s=math.cos(a),math.sin(a);k.leaf(BODY,(x*.07,.17+s*.03,.07),(x*.27,.24+s*.29,.15),.052,.01,[b,v,c],(0,0,1),.04)
    for i,(p,a) in enumerate(around(9,.112,.115,-1.9,3.8)):
        h=.17-.045*abs(a);k.spike(HEAD,p+A([0,.17,0]),p*1.18+A([0,.2+h,0]),.014,[b,v,(150,60,150)],.7)
        if i%2==0:k.ball(HEAD,p*1.06+A([0,.185,0]),.022,c,5);k.spike(HEAD,p*1.06+A([0,.2,0]),p*1.08+A([0,.226,0]),.01,[c,(240,120,80)])
    k.ring(HEAD,(0,.17,0),.114,.012,b)
def quetzalcoatl(k):
    g,w,s_=(246,196,70),(255,252,236),(150,214,255)
    for i in range(16):
        a=2*math.pi*i/16;c,s=math.cos(a),math.sin(a);l=.4 if i%4==0 else(.32 if i%2==0 else .22);z=.075
        k.limb(HEAD,[(c*.13,.17+s*.13,z),(c*(.13+l*.45),.17+s*(.13+l*.45),z+.01),(c*(.1+l),.17+s*(.1+l),z)],[.034,.03,.003],[.012,.01,.003],[g,w,w if i%2==0 else s_],6)
    P=[(math.cos(a)*.15,.17+math.sin(a)*.15,.07)for a in np.linspace(0,2*math.pi,26)];k.limb(HEAD,P,[.02]*2,[.02]*2,[g,g],6);k.limb(HEAD,[(x*1.4,.17+(y-.17)*1.4,z+.004)for x,y,z in P],[.009]*2,[.009]*2,[w,w],5)
    for i in range(8):a=2*math.pi*i/8+math.pi/2;l=.075 if i%2==0 else .04;k.spike(HEAD,(0,.25,-.125),(math.cos(a)*l,.25+math.sin(a)*l,-.13),.013,[w,s_],.6,5)
    k.ball(HEAD,(0,.25,-.13),.019,w,5)
def poseidon(k):
    w,f,t=(250,252,250),(196,236,232),(70,168,176)
    for s in(-1,1):
        k.leaf(HEAD,(s*.085,.22,-.02),(s*.13,.43,-.03),.036,.022,[w,w,f],(0,0,1),-.015);k.leaf(HEAD,(s*.087,.245,-.04),(s*.125,.4,-.05),.02,.012,[(240,180,170),(250,206,196)],(0,0,1),-.01)
    for i in range(9):   # the mane, from the brow over the head and down the back
        a=-.55+i*.34;b=A([0,.12+math.cos(a)*.17,.03+math.sin(a)*.15]);o=A([0,math.cos(a),math.sin(a)])
        for s in(-1,1):k.leaf(HEAD,b,b+o*.13+A([s*(.05+.012*i),-.03-.012*i,.05]),.045,.022,[w,f,t],(1,0,0),.02*s)
    for i in range(3):k.leaf(HEAD,((i-1)*.03,.29,-.08),((i-1)*.045,.2,-.155),.022,.014,[w,w,f],(0,0,1),-.03)
    k.ball(HEAD,(0,.22,-.155),(.028,.028,.012),(238,184,84))
    for s in(-1,1):
        for j,(z,r) in enumerate([(-.06,.07),(.05,.085)]):   # breaking waves
            P=[];n=12
            for i in range(n):q=i/(n-1);a=2.9-q*5.2;u=r*(1-.62*q);P.append((s*(.27+math.cos(a)*-u),.42+math.sin(a)*u,z))
            k.limb(BODY,P,[.04,.04,.032,.018,.006],[.03,.03,.024,.014,.006],[t,t,f,w],7)
def arthur(k):
    r,d,g=(196,32,42),(116,16,30),(238,186,72)
    k.ball(HEAD,(0,.165,.008),(.14,.098,.136),r,8);k.ball(HEAD,(0,.235,-.09),(.05,.036,.075),r);k.ball(HEAD,(0,.222,-.15),(.034,.022,.04),r)
    for s in(-1,1):
        k.ball(HEAD,(s*.036,.258,-.1),(.014,.013,.016),(255,226,110),5);k.ball(HEAD,(s*.017,.238,-.18),(.008,.008,.008),d,4)
        k.limb(HEAD,[(s*.04,.262,-.05),(s*.075,.32,.0),(s*.085,.4,.07)],[.02,.015,.003],[.02,.015,.003],[g,g,(255,236,180)]);k.spike(HEAD,(s*.026,.208,-.165),(s*.026,.178,-.17),.008,[(255,250,235)]*2)
        for i in range(4):   # a wing: bones and skin between them
            a=.35+i*.36;b=A([s*.1,.18,.05]);e=b+A([s*math.cos(a)*(.21+.025*i),math.sin(a)*(.21+.025*i),.05]);k.limb(HEAD,[b,(b+e)/2+A([0,.02,0]),e],[.014,.01,.003],[.014,.01,.003],[g,g])
            if i<3:a+=.18;q=.2+.025*i;P=[b+A([s*math.cos(a)*q*t,math.sin(a)*q*t,.052*t])for t in(0,.5,.85,1)];k.limb(HEAD,P,[.008,.032+.006*i,.05+.006*i,.03],[.006]*2,[d,r,(236,84,60)],6)
    for i in range(6):a=-.35+i*.42;b=A([0,.15+math.cos(a)*.1,math.sin(a)*.12]);k.spike(HEAD,b,b+A([0,math.cos(a)*.075,math.sin(a)*.075+.02]),.022,[g,(255,232,160)],.5)
    for s in(-1,1):
        for i in range(3):k.leaf(BODY,(s*.15,.25,-.02+.02*i),(s*(.27+.012*i),.225-.05*i,-.03+.04*i),.05,.016,[(226,230,240),(190,198,216),g],(0,1,0),.02)
def loki(k):
    b,c,w=(96,70,50),(168,132,94),(238,222,190)
    k.ball(HEAD,(0,.128,.024),(.135,.128,.122),b,8)
    k.limb(HEAD,[(0,.2,-.075),(0,.195,-.135),(0,.14,-.17)],[.034,.026,.003],[.03,.022,.003],[(250,196,70),(250,196,70),(84,70,66)],7,(0,1,0))
    for s in(-1,1):
        k.ball(HEAD,(s*.055,.19,-.078),(.027,.027,.016),(255,206,70));k.ball(HEAD,(s*.057,.19,-.092),(.014,.015,.008),(26,20,26),5)
        for i in range(4):k.leaf(HEAD,(s*(.03+.02*i),.225-.012*i,-.02),(s*(.07+.045*i),.33-.045*i,.09),.028,.01,[b,c,w],(0,0,1),.02)
    for i in range(3):k.leaf(HEAD,((i-1)*.02,.23,-.03),((i-1)*.04,.36-.02*abs(i-1),.1),.026,.01,[b,c,w],(0,0,1),.02)
    for row,(n,r,y,l,sp) in enumerate([(13,.15,.16,.36,.1),(12,.145,.2,.25,.085),(11,.13,.235,.14,.07)]):   # the falcon's coat, longest feathers lowest
        for i in range(n):
            a=math.pi*(-.18+1.36*i/(n-1));x,z=math.cos(a),math.sin(a);q=.8+.2*abs(x);k.leaf(BODY,(x*r,y,z*r*.72+.01),(x*(r+sp),y-l*q-.012*(i%2),z*(r+sp)*.8+.012),.034,.01,[b,c if(i+row)%2 else(124,94,68),w if i%2 else c],(x,0,z+.01),.015)
def bastet(k):
    g,o,rd,bl=(244,192,70),(255,128,40),(196,44,44),(20,150,170)
    k.ball(HEAD,(0,.345,.0),(.105,.105,.02),o,10);P=[(math.cos(a)*.108,.345+math.sin(a)*.108,0)for a in np.linspace(0,2*math.pi,26)];k.limb(HEAD,P,[.013]*2,[.016]*2,[g,g],6)
    k.limb(HEAD,[(0,.19,-.1),(0,.23,-.125),(0,.265,-.11),(0,.295,-.13)],[.018,.02,.028,.01],[.012,.012,.012,.008],[g,g,bl,g],7)
    for row,(n,r,l,c) in enumerate([(22,.13,.085,(rd,g)),(20,.105,.065,(bl,g)),(18,.085,.045,(g,g))]):
        for i,(p,a) in enumerate(around(n,1,1)):q=A([p[0]*r,.225+.008*row,p[2]*r*.8]);k.leaf(BODY,q,q+A([p[0]*l,-.035,p[2]*l*.9]),.02,.008,[c[0],c[0],c[1]],(0,1,0),.012,4)
    for i in range(7):a=i*.9;k.leaf(7,(-.045,.17,.005),(-.06+math.cos(a)*.045,.29+.01*(i%2),math.sin(a)*.045),.026,.02,[(150,96,48),(96,56,32),(70,40,26)],(0,0,1),0,5)
    for s in(-1,1):
        for i in range(4):k.leaf(HEAD,(s*.085,.1-.03*i,.02),(s*(.15-.012*i),.09-.05*i,.05),.03,.016,[(196,136,70),(232,186,116)],(0,0,1),.01)
def ra(k):
    b,t,g,o=(28,60,150),(40,176,190),(244,192,70),(255,132,44)
    k.ball(HEAD,(0,.265,.02),(.085,.075,.075),b,8);k.ball(HEAD,(0,.34,-.005),(.056,.04,.045),(20,42,110));k.limb(HEAD,[(0,.2,-.04),(0,.27,-.055),(0,.335,-.03)],[.006]*2,[.006]*2,[g,g],5);k.ring(HEAD,(0,.31,.005),.06,.01,g,16)
    k.ball(HEAD,(0,.5,0),(.105,.105,.03),o,10);P=[(math.cos(a)*.11,.5+math.sin(a)*.11,0)for a in np.linspace(0,2*math.pi,26)];k.limb(HEAD,P,[.013]*2,[.018]*2,[g,g],6)
    for s in(-1,1):
        k.limb(HEAD,[(s*.045,.33,0),(s*.13,.38,0),(s*.13,.45,0),(s*.095,.5,0)],[.014,.014,.011,.007],[.014,.014,.011,.007],[(20,42,110),b])
        k.limb(HEAD,[(s*.07,.28,.0),(s*.15,.27,-.02),(s*.16,.21,-.04)],[.012,.01,.004],[.012,.01,.004],[(20,42,110),b])
        for row,(n,l,z,cs) in enumerate([(8,.37,.135,[b,t,g]),(6,.24,.12,[(24,120,160),(120,224,214),o]),(4,.15,.105,[g,(230,80,50),(230,80,50)])]):
            for i in range(n):a=-.42+1.28*i/(n-1);k.leaf(BODY,(s*.05,.17,z),(s*(.05+math.cos(a)*l*(1-.1*abs(i-n/2)/n)),.17+math.sin(a)*l,z+.03),.04-.006*row,.009,cs,(0,0,1),.03)
def merlin(k):
    a0,a1,g,m=(96,68,46),(222,200,164),(94,146,60),(66,96,46)
    k.ball(HEAD,(0,.12,.012),(.112,.082,.108),(168,154,138),8)
    for s in(-1,1):   # a stag's antlers
        P=A([(s*.055,.18,0),(s*.13,.28,.03),(s*.2,.38,.02),(s*.2,.5,-.03),(s*.16,.6,-.05)]);k.limb(HEAD,P,[.022,.02,.016,.012,.003],[.022,.02,.016,.012,.003],[a0,a0,a1,a1])
        for p,e in((P[1],(s*.1,.37,-.09)),(P[2],(s*.31,.46,.0)),(P[2]*.4+P[3]*.6,(s*.3,.57,-.02)),(P[3],(s*.12,.5,-.12))):k.spike(HEAD,p,e,.014,[a0,a1])
    for i,(p,a) in enumerate(around(16,.112,.11)):
        q=p+A([0,.155,.01]);k.leaf(HEAD,q,q+A([p[0]*.55,.045+.02*(i%2),p[2]*.55]),.022,.008,[m,g,(170,196,84)if i%3 else(214,140,52)],(0,1,0),.01,5)
        if i%4==1:k.ball(HEAD,q*1.02+A([0,.012,0]),.014,(206,52,50),5)
    for row,(n,r,y) in enumerate([(15,.135,.2),(13,.11,.235)]):
        for i,(p,a) in enumerate(around(n,1,1)):q=A([p[0]*r,y,p[2]*r*.85]);k.leaf(BODY,q,q+A([p[0]*.075,-.075-.02*(i%2),p[2]*.07]),.036,.01,[m,g,(196,176,70)if(i+row)%3==0 else(140,178,76)],(p[0],.6,p[2]),.012,5)
    for i in range(7):a=i*2.1;y=.1+.065*i;c,s=math.cos(a),math.sin(a);k.leaf(4,(c*.015,y,s*.015),(c*.075,y+.045,s*.075),.024,.007,[m,g,(170,200,90)],(0,1,0),.01,5)
def hecate(k):
    g,w,f0,f1=(240,188,74),(255,248,228),(60,214,206),(214,255,244)
    k.ring(HEAD,(0,.2,.005),.118,.022,g);k.ring(HEAD,(0,.245,.005),.122,.01,w)
    for i in range(7):   # torches for a crown, the middle one tallest
        t=(i-3)*.42;c,s=math.cos(t),math.sin(t);h=.17-.025*abs(i-3);b=A([s*.115,.23,-.0+.03]);e=b+A([s*h*.75,c*h+.02,0]);k.limb(HEAD,[b,e],[.009,.015],[.009,.015],[(130,84,50),g],6);d=(e-b)/np.linalg.norm(e-b);k.limb(HEAD,[e,e+d*.035,e+d*(.11 if i==3 else .085)],[.012,.026,.002],[.012,.026,.002],[f0,f0,f1])
    for s in(-1,1):   # two great keys crossed on the back
        a=A([-s*.2,-.16,.15]);e=A([s*.24,.36,.17]);d=(e-a)/np.linalg.norm(e-a);n=A([d[1],-d[0],0]);k.limb(BODY,[a,e],[.013]*2,[.013]*2,[g,g],6)
        P=[e+d*.055+d*math.cos(t)*.055+n*math.sin(t)*.055 for t in np.linspace(0,2*math.pi,18)];k.limb(BODY,P,[.013]*2,[.013]*2,[g,(255,226,140),g],6)
        for q,l in((.015,.085),(.065,.06),(.115,.085)):k.limb(BODY,[a+d*q,a+d*q+n*s*l],[.015]*2,[.01]*2,[g,g],6)
    for s in(-1,1):k.ball(BODY,(s*.09,.235,-.085),(.022,.022,.012),f0,5)
def arachne(k):
    wd,g=(128,84,50),(240,188,74)
    for s in(-1,1):k.limb(BODY,[(s*.24,-.08,.15),(s*.24,.56,.17)],[.017,.015],[.017,.015],[wd,(160,110,68)],7);k.ball(BODY,(s*.24,.57,.17),.024,g,6)
    k.limb(BODY,[(-.29,.52,.168),(.29,.52,.168)],[.017]*2,[.017]*2,[wd,(166,116,72)],7);k.limb(BODY,[(-.27,-.03,.152),(.27,-.03,.152)],[.012]*2,[.012]*2,[wd,wd],7)
    for i in range(15):x=-.196+.028*i;k.limb(BODY,[(x,.51,.167),(x,.0,.153)],[.003]*2,[.003]*2,[(244,236,220)]*2,3);k.ball(BODY,(x,-.012-.012*(i%2),.153),(.011,.018,.011),(190,120,84),4)
    bands=[(122,24,92),(238,186,72),(122,24,92),(222,70,96),(250,232,206),(40,130,150),(250,232,206),(222,70,96),(122,24,92),(238,186,72)]
    for i,c in enumerate(bands):k.limb(BODY,[(-.21,.485-.03*i,.166),(.21,.485-.03*i,.166)],[.0165]*2,[.007]*2,[c,c],6)
    for i in range(9):   # the pattern: a row of small diamonds on the blue band
        k.ball(BODY,(-.176+.044*i,.335,.157),(.013,.013,.006),(255,206,96),4)
    for s in(-1,1):k.limb(HEAD,[(s*.02,.2,.09),(s*.17,.31,.06)],[.007,.004],[.007,.004],[g,g],6);k.ball(HEAD,(s*.17,.31,.06),.02,(222,70,96),5)
    for i,(p,a) in enumerate(around(9,.108,.105,-1.5,3.0)):k.ball(HEAD,p+A([0,.185,.0]),.013 if i!=4 else .021,g,5)
# off: pieces taken away; paint: pieces and their colour (or colour at the bottom, colour at the top)
SKINS=dict(
 hades=dict(gear=hades,off=[(0,17),(0,18),(0,19),(0,20),(0,21),(0,23),(0,24)],paint={(0,14):(44,42,56),(0,15):(58,56,72),(0,25):(40,38,52),(0,16):(200,206,224),(0,22):(188,194,212),(4,0):((236,128,40),(34,32,44)),(4,1):(180,186,204),(4,2):(74,74,92),(4,3):((214,98,30),(28,26,36)),(4,4):(255,180,70),(4,5):(46,44,58),(4,6):(46,44,58)},whole={1:((52,48,64),(255,176,70))}),
 achilles=dict(gear=achilles,off=[(0,14),(0,15),(0,16)],paint={(4,0):((92,48,26),(150,92,46)),(4,1):(96,56,32),(4,2):(226,216,192),(4,3):((120,66,28),(196,134,64)),(4,4):(206,190,158),(4,5):(206,190,158),(0,12):(214,204,180),(0,13):(230,220,196)},whole={3:(196,150,84)}),
 zeus=dict(gear=zeus,off=[(0,16),(0,17),(0,18),(0,19),(4,6),(4,7)],paint={(4,0):((214,160,60),(246,242,234)),(4,1):(226,170,56),(4,3):((250,246,240),(70,158,176)),(4,4):(92,176,190),(4,5):(92,176,190)}),
 medusa=dict(gear=medusa,off=[(1,15),(1,16)],paint={(1,0):(150,196,198),(1,14):(92,150,164),(1,17):(250,232,226),(4,0):(150,196,198),(4,1):(250,226,220),(4,2):(246,150,150),(4,3):(58,134,152)},whole={0:(240,116,106),2:(150,196,198),3:(150,196,198),5:(48,122,146),6:(56,132,152),7:(52,126,148),8:(48,118,142)}),
 wukong=dict(gear=wukong,off=[],paint={(1,29):(38,74,170),(7,0):(236,226,200),(7,1):(38,74,170),(7,3):(34,64,150),(7,5):(232,222,196),(7,6):(232,222,196),(7,7):(40,78,176),(7,8):((236,186,66),(30,56,140))}),
 thor=dict(gear=thor,off=[(0,19),(0,20),(4,6)],paint={(0,17):(120,104,86),(4,0):(74,98,84),(4,3):(60,96,82),(4,4):(168,122,74),(4,5):((214,204,180),(46,84,74))}),
 persephone=dict(gear=persephone,off=[(0,k)for k in range(18,30)]+[(0,17)],paint={(0,14):(58,28,40),(0,15):(58,28,40),(0,16):(58,28,40),(0,42):((120,28,52),(50,24,36)),(3,0):(66,32,78),(3,1):(40,24,50),(3,2):(36,18,46),(3,10):(120,30,62),(3,11):(120,30,62),**{(3,k):((196,34,70)if k%2 else(120,44,130),(44,20,54))for k in range(3,10)},**{(0,k):(206,40,72)for k in range(30,42)}}),
 quetzalcoatl=dict(gear=quetzalcoatl,off=[(0,k)for k in range(15,23)],paint={(0,0):(232,226,210),(0,11):(240,190,80),(0,13):(244,238,222),(0,14):(236,184,66),(7,0):(244,238,224),(7,1):((150,204,246),(250,246,234)),(7,3):(226,220,206),(7,4):(120,186,240),(7,5):(240,190,80)},whole={1:(228,222,208),2:(228,222,208),3:((150,206,250),(255,248,228)),4:((150,206,250),(255,248,228)),5:(250,238,206),6:(228,222,208),8:(228,222,208),9:(228,222,208)}),
 poseidon=dict(gear=poseidon,off=[(0,k)for k in(17,18,19,20,21)]+[(4,6),(4,7)],paint={(0,1):(226,240,238),(0,8):(226,240,238),(0,14):((196,234,232),(250,252,250)),(0,15):((180,226,226),(246,250,248)),(0,16):(222,164,78),(4,0):((210,240,236),(26,104,118)),(4,3):((236,250,248),(22,112,124)),(4,4):(222,164,78),(4,5):(222,164,78),(4,1):(222,164,78)}),
 arthur=dict(gear=arthur,off=[(0,k)for k in range(16,27)],paint={(0,14):(150,92,48),(4,0):(206,214,228),(4,1):(206,214,228),(4,2):((206,212,226),(150,24,36)),(4,3):((248,240,226),(176,28,40)),(4,6):(214,220,232),(4,7):(238,186,72),(4,8):((214,48,46),(104,14,30)),(4,9):(222,226,236),(4,10):(238,186,72),(1,0):(130,20,32)},whole={2:(206,212,228),3:(206,212,228)}),
 loki=dict(gear=loki,off=[(0,k)for k in(16,17,18,19,20,21,22,23,24,25)]+[(4,8)],paint={(0,14):(104,62,38),(0,15):(104,62,38),(4,0):((190,156,110),(92,68,50)),(4,1):(206,176,128),(4,2):(206,176,128),(4,3):(70,52,42),(4,4):(110,122,136),(4,5):(226,206,168),(4,6):(196,160,112),(4,7):(150,116,82)}),
 bastet=dict(gear=bastet,off=[],paint={**{(0,q):(216,160,92)for q in(0,13,17)},(0,11):(246,220,172),(0,14):(250,214,176),(0,18):(250,214,176),(0,22):(255,128,40),(2,0):(206,150,88),(3,0):(206,150,88),(6,0):((250,226,170),(186,34,42)),(6,1):(244,192,70),(6,3):((186,34,42),(226,72,56)),(6,4):(214,158,92),(6,5):(255,150,50),(1,0):(180,34,42)},whole={4:(150,100,56),5:(214,158,92),7:(206,150,88),8:(206,150,88)}),
 ra=dict(gear=ra,off=[(0,19),(0,20)],paint={(0,0):(40,150,170),(0,1):(96,190,196),(0,13):((40,176,190),(24,54,140)),(0,16):((244,192,70),(24,54,140)),(0,17):((244,192,70),(24,54,140)),(3,0):((60,190,200),(250,244,224)),(3,1):(28,64,156),(3,2):(244,192,70),(3,4):((244,192,70),(30,120,170))}),
 merlin=dict(gear=merlin,off=[(0,k)for k in range(17,24)],paint={(0,14):((150,130,108),(196,184,168)),(0,15):((134,150,96),(196,184,168)),(0,16):(196,184,168),(0,1):(150,136,120),(0,8):(150,136,120),(2,0):(104,92,60),(3,0):(104,92,60),(4,0):((62,84,42),(122,98,64)),(4,1):((94,146,60),(150,120,76)),(4,3):(104,88,58),(4,4):(86,72,50),(1,2):(170,240,90)}),
 hecate=dict(gear=hecate,off=[(0,20),(0,15),(0,16),(0,17),(0,18),(0,19)],paint={(0,14):((255,214,120),(255,246,224)),(2,0):(250,196,88),(3,0):(250,196,88),(4,0):((226,104,30),(252,190,70)),(4,1):((255,250,232),(255,226,150)),(4,4):(246,168,54),(4,5):(255,244,218),(1,2):(60,214,206),(3,3):(60,214,206),(1,3):(214,255,244),(3,4):(214,255,244)},whole={5:(236,150,60),6:(236,150,60)}),
 arachne=dict(gear=arachne,off=[(5,k)for k in range(4,11)],paint={(0,14):(74,34,30),(0,15):(74,34,30),(5,0):((238,186,72),(122,24,92)),(5,2):((150,34,108),(196,50,120)),(5,3):(250,226,196),(4,0):((90,20,60),(150,34,96)),(4,1):(240,188,74),(1,1):(222,70,96)},whole={6:(128,36,84),7:(128,36,84)}))
def quat(d):   # turns +y onto d
    d=d/(np.linalg.norm(d)+1e-9);a=np.cross([0,1,0],d);w=1+d[1]
    if w<1e-5:return (1,0,0,0)
    q=A([*a,w]);return q/np.linalg.norm(q)
if __name__=='__main__':
    b=pieces.base64.b64encode;f=lambda l:'{'+','.join('%g'%round(float(x),4)for x in l)+'}'
    os.makedirs('src/shared/Skins',exist_ok=True)
    for h,s in SKINS.items():
        M=pieces.meshes(h);k=Kit();s['gear'](k);n=sum(len(x)for g in k.j.values()for x in g[1])
        off={};paint={}
        for m,p in s['off']:i=M[m]['pieces'][p]['faces'];off.setdefault(m,[]).append((i[0],i[-1]))
        def tint(m,v,c):
            two=hasattr(c[0],'__len__');lo,hi=c if two else(c,c);mean=np.maximum(M[m]['C'][v].max(1).mean(),.05);y=M[m]['V'][v][:,1]
            paint.setdefault(m,[]).append([v[0],v[-1],*[x/255 for x in lo],*[x/255 for x in hi],mean,y.min(),y.max()]);assert len(v)==v[-1]-v[0]+1
        for (m,p),c in s['paint'].items():tint(m,M[m]['pieces'][p]['v'],c)
        for m,c in s.get('whole',{}).items():
            if m<len(M):tint(m,np.arange(len(M[m]['V'])),c)
        o=['--!nocheck','-- Made by tools/gear.py. Do not edit.','return {','off={'+','.join('[%d]={%s}'%(m+1,','.join('{%d,%d}'%x for x in l))for m,l in off.items())+'},','paint={'+','.join('[%d]={%s}'%(m+1,','.join(f(x)for x in l))for m,l in paint.items())+'},','meshes={']
        for j,(V,F,C,_) in k.j.items():
            V,F,C=np.concatenate(V),np.concatenate(F),np.concatenate(C);t=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);N=np.zeros_like(V)
            for i in range(3):np.add.at(N,F[:,i],t)
            N/=np.linalg.norm(N,axis=1)[:,None]+1e-9;lo,hi=V.min(0),V.max(0);mid=(lo+hi)/2
            e=lambda x:b(x.tobytes()).decode();o.append('{joint=%d,verts=%d,faces=%d,mid=%s,v="%s",c="%s",n="%s",f="%s"},'%(j,len(V),len(F),f(mid),e(np.round((V-mid)*8000).astype('<i2')),e(np.round(C*255).astype('u1')),e(np.round(N*127).astype('i1')),e(F.astype('<u2'))))
        o.append('},shapes={')
        for j,t,at,d,w,th,c in sorted(k.rough,key=lambda x:-(np.linalg.norm(x[3])*x[4]if x[3] is not None else x[4][0]**2))[:26]:
            q=quat(d)if d is not None else(0,0,0,1);z=(w,np.linalg.norm(d),th)if d is not None else w
            o.append('{%d,"%s",%s},'%(j,t,f([*at,*q,*z])[1:-1]+','+','.join(str(int(x*255))for x in c)))
        t='\n'.join(o)+'}}\n';open(f'src/shared/Skins/{h}.luau','w').write(t);print(h,n,'triangles',len(t)//1000,'KB')
