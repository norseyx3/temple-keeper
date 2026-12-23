# Smooth animations for any Temple Keeper unit .bbmodel. Curves are cubic with a slope at every key,
# written as Blockbench bezier keyframes (handles at a third of the gap = exactly the same curve).
import math,json,uuid,random
class C:   # keys: (time,value[,slope]); slope left out = eased automatically
    def __init__(s,ks,T=None):
        s.k=[]
        for i,k in enumerate(ks):
            if len(k)>2:s.k.append(tuple(k));continue
            m=0
            if 0<i<len(ks)-1:
                a,b=ks[i-1],ks[i+1];d0=(k[1]-a[1])/(k[0]-a[0]);d1=(b[1]-k[1])/(b[0]-k[0])
                if d0*d1>0:m=max(-3*min(abs(d0),abs(d1)),min(3*min(abs(d0),abs(d1)),(b[1]-a[1])/(b[0]-a[0])))
            s.k.append((k[0],k[1],m))
    def at(s,t):
        k=s.k
        if t<=k[0][0]:return k[0][1],(k[0][2] if t==k[0][0] else 0)
        for a,b in zip(k,k[1:]):
            if t<=b[0]+1e-9:
                h=b[0]-a[0];x=(t-a[0])/h;p=(2*x**3-3*x*x+1)*a[1]+(x**3-2*x*x+x)*h*a[2]+(3*x*x-2*x**3)*b[1]+(x**3-x*x)*h*b[2]
                d=((6*x*x-6*x)*a[1]+(3*x*x-4*x+1)*h*a[2]+(6*x-6*x*x)*b[1]+(3*x*x-2*x)*h*b[2])/h;return p,d
        return k[-1][1],0
def wave(T,mid,amp,lag=0,n=1):   # mid + amp*cos, n cycles per loop, lag = share of one cycle
    w=2*math.pi*n/T;q=4*n;return C([(T*i/q,mid+amp*math.cos(w*T*i/q-2*math.pi*lag),-amp*w*math.sin(w*T*i/q-2*math.pi*lag)) for i in range(q+1)])
flat=lambda T,v:C([(0,v),(T,v)])
def minus(a,*bs):   # a - b - c as one curve
    ts=sorted({round(k[0],5) for c in(a,)+bs for k in c.k});o=[]
    for t in ts:
        v,d=a.at(t)
        for b in bs:x=b.at(t);v-=x[0];d-=x[1]
        o.append((t,v,d))
    return C(o)
def clips(n,G):
    """-> {clip:(length,loop,{group:{'rx','ry','rz','px','py','pz':C}})}"""
    big=n in("cyclops","zeus");four="horse" in G;robe=n in("oracle","zeus");hold="weapon" in G;arm="arm_left" if n=="archer" else"arm_right";A={}
    hip=G["leg_right"]
    def put(clip,T,loop,tr,want=None):
        # Only the whole figure may change position. Godot zeroes a part's position in every clip that doesn't also move it.
        for g in("body","horse"):
            p=tr.get(g,{}).pop("py",None)
            if p and "py" not in tr.setdefault("root",{}):
                top=max(k[1] for k in p.k);tr["root"]["py"]=C([(k[0],k[1]-top,k[2]) for k in p.k])   # dip, never float
        tr={g:t for g,t in tr.items() if t}
        if hold:
            tr.setdefault("weapon",{})["rx"]=minus(want or flat(T,0),*(tr[g]["rx"] for g in(arm,"body") if "rx" in tr.get(g,{})))
        A[clip]=(T,loop,{g:t for g,t in tr.items() if g in G or g=="root"})
    # idle: slow breath, chest first, then arms and head a moment later
    T=2.8 if big else 2.4;h=1.5 if big else 1
    t={"body":{"rx":wave(T,-1.2,1.2),"rz":wave(T,0,.7,.25),"py":wave(T,.06*h,-.06*h)},"head":{"rx":wave(T,1.2,1.6,.12),"ry":wave(T,0,2.5,.3)},"arm_right":{"rx":wave(T,2,2.2,.15),**({} if arm=="arm_right" else{"rz":wave(T,2,1.2,.1)})},
       "arm_left":{"rx":wave(T,2,2.2,.2),**({} if arm=="arm_left" else{"rz":wave(T,-2,-1.2,.1)})},"leg_right":{"rx":wave(T,0,.5)},"leg_left":{"rx":wave(T,0,.5)}}
    if four:t.update(tail={"rx":wave(T,5,5,.1),"rz":wave(T,0,6,.35)},horse={"py":wave(T,.05,.05)},leg_back_right={"rx":wave(T,0,.5)},leg_back_left={"rx":wave(T,0,.5)})
    if n=="supplicant":t["arm_left"].pop("rz")
    put("idle",T,1,t)
    # walk: legs swing, hips drop on each footfall and rise in between, shoulders turn against the legs
    T=1.05 if n=="cyclops" else.95 if n=="zeus" else.8;s=17 if robe else 24 if big else 28
    drop=hip*(1-math.cos(math.radians(s)));sw=.4 if hold else.5;bowl=n=="supplicant"
    t={"root":{"py":wave(T,-drop/2,-drop/2,0,2)},"leg_right":{"rx":wave(T,0,s)},"leg_left":{"rx":wave(T,0,-s)},
       "body":{"rx":wave(T,-4,1.2,.1,2),"ry":wave(T,0,5 if not four else 3,.03),"rz":wave(T,0,2.2 if big else 1.5,.2)},"head":{"rx":wave(T,2,-1.5,.2,2),"ry":wave(T,0,-4 if not four else -2,.05)},
       "arm_right":{"rx":wave(T,2,-s*sw,.06)},"arm_left":{"rx":wave(T,2,s*(.15 if bowl else.25 if n=="hoplite" else.75),.06)}}
    if arm=="arm_left":t["arm_right"],t["arm_left"]={"rx":wave(T,2,-s*.75,.06)},{"rx":wave(T,2,s*sw,.06)}
    if four:t.update(leg_right={"rx":wave(T,0,s)},leg_left={"rx":wave(T,0,s,.5)},leg_back_right={"rx":wave(T,0,s,.72)},leg_back_left={"rx":wave(T,0,s,.22)},horse={"rx":wave(T,0,1.5,.1,2)},tail={"rx":wave(T,10,7,.2,2),"rz":wave(T,0,8,.1)})
    put("walk",T,1,t)
    L=lambda *k:C(list(k))
    stance=lambda T,v:{} if four else{"leg_right":{"rx":flat(T,-v)},"leg_left":{"rx":flat(T,v)}}
    # work
    if n=="acolyte":   # dig: slow lift, quick strike, small bounce out of the rock, reset
        T=.9;put("work",T,1,{"arm_right":{"rx":L((0,112),(.14,118),(.34,12),(.42,20),(.5,17),(T,112))},"arm_left":{"rx":L((0,104),(.15,112),(.35,10),(.43,17),(.51,14),(T,104))},
          "body":{"rx":L((0,7),(.12,9),(.35,-17),(.44,-13),(.52,-14),(T,7)),"ry":L((0,-4),(.12,-5),(.35,5),(T,-4)),"py":L((0,.1),(.12,.15),(.35,-.25),(.45,-.15),(T,.1))},"head":{"rx":L((0,-4),(.16,-6),(.38,9),(.5,6),(T,-4))},
          "leg_right":{"rx":L((0,-9),(.35,-12),(T,-9))},"leg_left":{"rx":L((0,9),(.35,12),(T,9))}})
    elif n in("hoplite","centaur"):   # spear drill
        T=1.0;t={"arm_right":{"rx":L((0,22),(.18,12),(.36,78),(.46,72),(.56,74),(T,22))},"arm_left":{"rx":L((0,34),(.36,24),(T,34)) if n=="hoplite" else L((0,8),(.2,14),(.36,-12),(T,8))},
          "body":{"rx":L((0,3),(.18,6),(.37,-12),(.48,-10),(T,3)),"ry":L((0,-6),(.18,-10),(.36,10),(T,-6))},"head":{"rx":L((0,-2),(.38,8),(T,-2)),"ry":L((0,5),(.18,8),(.36,-8),(T,5))},**stance(T,14)}
        if four:t["tail"]={"rx":L((0,5),(.4,16),(T,5)),"rz":wave(T,0,5)}
        put("work",T,1,t,L((0,-80),(.18,-78),(.36,-92),(T,-80)))
    elif n=="archer":
        T=1.3;put("work",T,1,{"arm_left":{"rx":L((0,86),(.2,90),(.75,90),(.82,94),(T,86))},"arm_right":{"rx":L((0,70),(.18,90),(.62,56),(.75,55),(.84,66),(T,70))},"body":{"rx":L((0,0),(.7,4),(.8,-2),(T,0)),"ry":L((0,0),(.65,-9),(.75,-9),(.84,2),(T,0))},
          "head":{"rx":L((0,0),(.7,-3),(.82,1),(T,0)),"ry":L((0,0),(.65,8),(.75,8),(.86,-1),(T,0))},**stance(T,12)})
    elif n=="oracle":
        T=2.4;put("work",T,1,{"arm_right":{"rx":wave(T,115,-10,.06)},"arm_left":{"rx":wave(T,128,-13,0),"rz":wave(T,-6,5)},"body":{"rx":wave(T,5,-3),"rz":wave(T,0,2,.25),"py":wave(T,.1,-.1)},"head":{"rx":wave(T,9,-5,.08),"ry":wave(T,0,4,.25)},"leg_right":{"rx":wave(T,0,-.5)},"leg_left":{"rx":wave(T,0,-.5)}},wave(T,0,2,.3))
    elif n=="supplicant":
        T=2.0;put("work",T,1,{"arm_right":{"rx":wave(T,20,-6,.05)},"arm_left":{"rx":wave(T,55,-18,.04)},"body":{"rx":wave(T,-14,9)},"head":{"rx":wave(T,-5,5,.08)},"leg_right":{"rx":wave(T,0,.5)},"leg_left":{"rx":wave(T,0,.5)}})
    elif n=="cyclops":   # forge hammer: heavy lift, fall, bounce
        T=1.3;put("work",T,1,{"arm_right":{"rx":L((0,122),(.2,130),(.46,40),(.56,52),(.68,46),(T,122))},"arm_left":{"rx":L((0,16),(.46,32),(T,16))},"body":{"rx":L((0,7),(.2,9),(.47,-17),(.58,-12),(T,7)),"ry":L((0,-5),(.2,-7),(.46,7),(T,-5)),"py":L((0,.1),(.2,.2),(.47,-.35),(T,.1))},
          "head":{"rx":L((0,-3),(.5,9),(T,-3))},**stance(T,8)},L((0,28),(.2,36),(.46,-95),(.56,-84),(.68,-88),(T,28)))
    else:
        T=2.4;put("work",T,1,{"arm_right":{"rx":wave(T,157,-7,.05)},"arm_left":{"rx":wave(T,0,5,.1),"rz":wave(T,-5,-3)},"body":{"rx":wave(T,6,-2),"rz":wave(T,0,1.2,.25)},"head":{"rx":wave(T,7,-3,.06),"ry":wave(T,0,5,.25)},"leg_right":{"rx":wave(T,0,.5)},"leg_left":{"rx":wave(T,0,.5)}},wave(T,0,4,.2))
    # attack: wind up, hit, overshoot, settle
    lean=lambda a,b,e,x:L((0,0),(a,x),(b,-2*x),(b+.1,-1.6*x),(e,0));turn=lambda a,b,e,x:L((0,0),(a,-x),(b,x),(b+.1,.8*x),(e,0));nod=lambda a,b,e:L((0,0),(a,-3),(b+.02,8),(e,0))
    def hit(a,b,e,ar,al,want=None,x=8,y=9,step=8,**o):
        t={"arm_right":{"rx":ar},"arm_left":{"rx":al},"body":{"rx":lean(a,b,e,x),"ry":turn(a,b,e,y)},"head":{"rx":nod(a,b,e),"ry":turn(a,b,e,-y*.7)}}
        if not four:t.update(leg_right={"rx":L((0,0),(b,-step),(b+.1,-step),(e,0))},leg_left={"rx":L((0,0),(b,step),(b+.1,step),(e,0))})
        else:t["tail"]={"rx":L((0,0),(b,16),(e,0))}
        put("attack",e,0,t,want)
    if n=="acolyte":hit(.14,.26,.6,L((0,0),(.14,125),(.26,14),(.34,24),(.6,0)),L((0,0),(.14,30),(.28,-10),(.6,0)))
    elif n in("hoplite","centaur"):hit(.13,.25,.6,L((0,0),(.13,-18),(.25,86),(.34,78),(.6,0)),L((0,0),(.14,28),(.27,8),(.6,0)),L((0,0),(.13,-78),(.25,-93),(.36,-90),(.6,0)),7)
    elif n=="archer":hit(.24,.34,.7,L((0,0),(.12,88),(.26,54),(.29,54),(.36,72),(.7,0)),L((0,0),(.13,90),(.3,90),(.36,95),(.7,0)),None,3,-8,8)
    elif n=="oracle":hit(.16,.3,.7,L((0,0),(.16,118),(.3,58),(.4,66),(.7,0)),L((0,0),(.17,62),(.32,18),(.7,0)),L((0,0),(.16,18),(.3,-68),(.4,-60),(.7,0)),7,8,4)
    elif n=="supplicant":hit(.15,.28,.65,L((0,0),(.15,118),(.28,36),(.37,46),(.65,0)),L((0,0),(.29,-10),(.65,0)),L((0,0),(.15,26),(.28,-97),(.37,-88),(.65,0)),7)
    elif n=="cyclops":hit(.24,.4,.9,L((0,0),(.24,142),(.4,34),(.5,46),(.9,0)),L((0,0),(.24,32),(.42,-12),(.9,0)),L((0,0),(.24,42),(.4,-102),(.5,-90),(.9,0)),10,9,8)
    else:hit(.18,.31,.7,L((0,0),(.18,162),(.31,64),(.4,72),(.7,0)),L((0,0),(.18,48),(.33,-16),(.7,0)),L((0,0),(.18,62),(.31,-82),(.4,-74),(.7,0)),9,10,5)
    # die: flinch, topple with gathering speed, bounce, settle; arms and head trail behind
    up={"hoplite":2.2,"oracle":2.4,"archer":3,"supplicant":2,"cyclops":2.8,"zeus":3.6,"acolyte":2,"centaur":2.6}[n];f=.72 if big or four else.6;ax="rz" if four else"rx"
    fall=C([(0,0,0),(.14,-7 if not four else -4,0),(.34,18,190/(f/.6)),(f,90,300/(f/.6)),(f,90,0)][:-1]+[(f+.1,83,0),(f+.2,90,0),(1.2,90,0)])
    # the landing is a hard stop: arrive fast, leave upward
    fall.hard=(f,-110)
    t={"root":{ax:fall,"py":C([(0,0,0),(.14,-.05,0),(f,up,.5),(1.2,up,0)])},"arm_right":{"rx":L((0,0),(.18,35),(f,60),(f+.12,-6),(f+.26,4),(1.2,0))},"arm_left":{"rx":L((0,0),(.2,45),(f,70),(f+.13,-8),(f+.27,5),(1.2,0))},
       "head":{"rx":L((0,0),(.15,-12),(f,16),(f+.1,-6),(f+.25,2),(1.2,0))},"body":{"rx":L((0,0),(.14,-9),(f,5),(1.2,0))},"leg_right":{"rx":L((0,0),(.3,6),(f,22),(f+.18,-2),(1.2,0))},"leg_left":{"rx":L((0,0),(.3,-4),(f,12),(f+.15,-1),(1.2,0))}}
    if four:t.update(leg_back_right={"rx":L((0,0),(f,18),(f+.2,0),(1.2,0))},leg_back_left={"rx":L((0,0),(f,-14),(f+.2,0),(1.2,0))},tail={"rx":L((0,0),(f,25),(1.2,0))})
    put("die",1.2,0,t,L((0,0),(f,12),(1.2,0)))
    return A
def apply(b,name):
    """replace the five clips in a loaded .bbmodel; shapes and paint are not touched"""
    GR={g["name"]:g for g in b["groups"]};H={g:x["origin"][1] for g,x in GR.items()};rnd=random.Random(name+"smooth");uid=lambda:str(uuid.UUID(int=rnd.getrandbits(128),version=4))
    root=b["outliner"][0]["uuid"];rootname=next(g for g,x in GR.items() if x["uuid"]==root)
    mine={p+c for p in("","loop_") for c in("idle","walk","work","attack","die","habit","jump","cast","melee")}
    keep=[a for a in b.get("animations",[]) if a["name"] not in mine and any(x.get("keyframes") for x in(a.get("animators")or{}).values())]
    out=[]
    for c,(T,loop,tr) in clips(name,H).items():
        assert all(g=="root" or not any(k[0]=="p" for k in t) for g,t in tr.items())
        an={}
        for g,ax in tr.items():
            gn=rootname if g=="root" else g;x=an.setdefault(GR[gn]["uuid"],{"name":gn,"type":"bone","rotation_global":False,"quaternion_interpolation":False,"keyframes":[]})
            for ch,p in(("rotation","r"),("position","p")):
                cs={a:ax[p+a] for a in"xyz" if p+a in ax}
                if not cs:continue
                ts=sorted({round(k[0],5) for q in cs.values() for k in q.k})
                for i,t in enumerate(ts):
                    v=[cs[a].at(t) if a in cs else(0,0) for a in"xyz"];l=(t-ts[i-1])/3 if i else.1;r=(ts[i+1]-t)/3 if i<len(ts)-1 else.1
                    sr=[cs[a].hard[1] if a in cs and getattr(cs[a],"hard",(None,))[0]==t else v[j][1] for j,a in enumerate("xyz")]
                    x["keyframes"].append({"channel":ch,"data_points":[dict(zip("xyz",(str(round(q[0],3)) for q in v)))],"uuid":uid(),"time":t,"color":-1,"interpolation":"bezier","bezier_linked":sr==[q[1] for q in v],
                        "bezier_left_time":[round(-l,5)]*3,"bezier_left_value":[round(-q[1]*l,4) for q in v],"bezier_right_time":[round(r,5)]*3,"bezier_right_value":[round(q*r,4) for q in sr]})
        out.append({"uuid":uid(),"name":("loop_" if loop else"")+c,"loop":"loop" if loop else"hold" if c=="die" else"once","override":False,"length":T,"snapping":24,"selected":False,"anim_time_update":"","blend_weight":"","start_delay":"","loop_delay":"","animators":an})
    b["animations"]=keep+out;return b
if __name__=="__main__":
    import sys
    src,dst,name=sys.argv[1:4];json.dump(apply(json.load(open(src)),name),open(dst,"w"),separators=(",",":"))
