"""Paints a sculpted fighter. The shapes are unwrapped into one picture (xatlas), and for every dot of that picture we know
where on the body it lies, so folds, strands of hair, worn edges and patterned hems are painted straight onto the body, together
with the height they stand out (the relief picture).      pip install xatlas pillow scipy"""
import io,math,numpy as np,xatlas
from PIL import Image
from scipy import ndimage as nd
A=lambda *v:np.array(v,float)
SIZE=2048
# ---------- noise ----------
_R=np.random.RandomState(7).rand(1<<16).astype(np.float32)
def _h(i,j,k,s):return _R[(i*73856093^j*19349663^k*83492791^s*2654435761)&0xffff]
def noise(p,f,seed=0):   # smooth, 0..1; f: how fine, may differ by direction
    q=np.asarray(p,np.float32)*np.asarray(f,np.float32)+np.float32(seed*17.13);i=np.floor(q).astype(np.int64);t=q-i;t=t*t*(3-2*t);x,y,z=i[:,0],i[:,1],i[:,2];a,b,c=t[:,0],t[:,1],t[:,2]
    L=lambda u,v,w:u+(v-u)*w
    return L(L(L(_h(x,y,z,seed),_h(x+1,y,z,seed),a),L(_h(x,y+1,z,seed),_h(x+1,y+1,z,seed),a),b),L(L(_h(x,y,z+1,seed),_h(x+1,y,z+1,seed),a),L(_h(x,y+1,z+1,seed),_h(x+1,y+1,z+1,seed),a),b),c)
def crease(p,kind):   # 0 along the lines where cloth folds or a lock of hair ends, 1 between them. The shapes are cut along the same lines (sculpt.py)
    if kind=="hair":q=p+(noise(p,.6,8)[:,None]-.5)*.5;return np.abs(noise(q,(1.9,.22,1.9),7)*2-1)
    q=p+(noise(p,.35,9)[:,None]-.5)*.5;return np.abs(noise(q,(1.25,.07,1.25),3)*2-1)
def step(a,b,x):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
# ---------- borders, as little drawings ----------
MOTIF={
 "key":["#####.","#...#.","#.###.","#.....","######"],
 "fret":["#.......","##......","###..###","####...#","######.#","########"],
 "wave":["..###...",".#...#..","#..#..#.","#...##.#","#......."],
 "square":["#######.","#.....#.","#.###.#.","#.#...#.","#.#####."],
 "lotus":["#...#...","##.##.#.","##.##.#.",".###..#.","..#...#."],
 "braid":["##...##.",".##.##..","..###...",".##.##..","##...##."],
 "zig":["#.......",".#.....#","..#...#.","...#.#..","....#..."],
}
_M={}
def motif(name,u,v):   # u goes round in whole drawings, v from 0 (bottom) to 1
    if name not in _M:
        a=np.array([[c=="#" for c in r] for r in MOTIF[name]],float);a=np.kron(a,np.ones((16,16)));_M[name]=step(.38,.62,nd.gaussian_filter(a,2.2,mode=("constant","wrap")))
    m=_M[name];h,w=m.shape;x=((u%1)*w).astype(int)%w;y=np.clip(((1-v)*h).astype(int),0,h-1);return m[y,x]*((v>0)&(v<1))
# ---------- colour ----------
def calmer(c,k=.86):
    c=np.asarray(c,float);g=(c*A(.3,.59,.11)).sum(-1,keepdims=True);return g+(c-g)*k
def dark(c,k):return c+(c*A(.42,.36,.52)-c)*np.clip(k,0,1)[:,None]      # towards a cool shadow
def flush(c,k):return c+(c*A(.74,.52,.50)-c)*np.clip(k,0,1)[:,None]   # skin in shadow stays warm
def light(c,k):return c+(np.minimum(c*1.16+A(38,32,20),255)-c)*np.clip(k,0,1)[:,None]   # towards a warm light
def coat(kind,name,p,n,c,t,ao,edge,part):
    """colour and height of each dot. p,n: place and direction; t: 0 at the foot of the piece, 1 at its top; ao: how hidden; edge: >0 on a ridge, <0 in a crease"""
    h=np.zeros(len(p));blot=noise(p,1.1,1)-.5;fine=noise(p,5.,2)-.5
    if kind=="cloth":
        # folds: a thin dark line, lit on its way out of it, and softer strokes between
        d=np.clip(1.25-t,.35,1) if part.get("falls") else .42;x=crease(p,kind);f2=noise(p+(noise(p,.7,9)[:,None]-.5)*.5,(3.4,.30,3.4),4);r2=1-np.abs(f2*2-1)
        c=dark(c,(np.exp(-(x/.10)**2)*.62+step(.40,.0,x)*.22+step(.35,.0,r2)*.16)*d);c=light(c,(np.exp(-((x-.30)/.12)**2)*.34+step(.82,1.,r2)*.16)*d)
        h+=(np.minimum(x,.4)*.22+r2*.03)*d;c=c*(1+blot*.12+fine*.05)[:,None]
        c=light(dark(c,step(-.15,-1.6,edge)*.35),step(.5,2.6,edge)*.4)
    elif kind=="hair" and part.get("flow"):   # made of locks: strands run along each, dark where one goes under the next, a band of light across
        u,w,v,i,gap=part["flow"](p);x=np.clip(gap/.34,0,1);i=i*7.3;s=noise(np.stack([v*7+i,u*.8,i],-1),1.,5);s2=noise(np.stack([v*16+i,u*1.2,i],-1),1.,6);g=noise(np.stack([i,i*0,i*0],-1),1.,9)
        c=c*(1+(g-.5)*.22)[:,None];c=dark(c,np.exp(-(x/.22)**2)*.58+step(.45,.1,s)*.36+step(.16,.0,w)*.10);c=light(c,step(.58,.9,s)*.26+step(.62,.9,s2)*.18+np.exp(-((w-.40-(s-.5)*.12)/.11)**2)*(.18+.40*step(.35,.8,s)))
        h+=np.minimum(x,.6)*.16+s*.07+s2*.02
    elif kind=="hair":
        x=crease(p,kind);q=p+(noise(p,.9,8)[:,None]-.5)*.7;s=noise(q,(6.5,.6,6.5),5);s2=noise(q,(15,.9,15),6)
        c=dark(c,np.exp(-(x/.12)**2)*.75+step(.45,.0,x)*.25+step(.42,.1,s)*.45);c=light(c,np.exp(-((x-.42)/.2)**2)*.28+step(.6,.9,s)*.35+step(.66,.9,s2)*.25)
        c=light(c,np.exp(-((n[:,1]-.45)/.22)**2)*.35*step(.3,.75,s));h+=np.minimum(x,.5)*.12+s*.05+s2*.014
    elif kind=="skin":
        c=c*(1+blot*.05)[:,None];red=np.asarray(c)*A(1.02,.86,.82);k=step(.25,1.3,edge)*.3;c=c+(red-c)*k[:,None]
        c=light(flush(c,step(-.05,-.8,edge)*.50),step(.4,1.,n[:,1])*.16+step(.3,1.4,edge)*.10)
    elif kind=="fur":   # short tufts, lighter at their ends
        q=p+(noise(p,1.2,8)[:,None]-.5)*.5;x=np.abs(noise(q,(2.6,.8,2.6),7)*2-1);s=noise(q,(8,1.5,8),5);s2=noise(q,(17,3,17),6)
        c=dark(c,np.exp(-(x/.16)**2)*.40+step(.42,.1,s)*.45+step(-.1,-.9,edge)*.4);c=light(c,step(.58,.9,s)*.38+step(.62,.9,s2)*.25+step(.4,1.6,edge)*.2);h+=np.minimum(x,.4)*.08+s*.05+s2*.02
    elif kind=="feather":
        m=p.mean(0);q=(p-m)[::max(1,len(p)//4000)];w,V=np.linalg.eigh(q.T@q);long,wide=V[:,2],V[:,1];long=long*np.sign(long[1] or 1);u=(p-m)@long;v=(p-m)@wide
        if w[2]>3.2*w[1]:   # one feather: a quill and barbs that lean towards the tip
            b=(np.floor(u*7)*0+u-np.abs(v)*.9)*5.5;f=np.abs(b%1-.5)*2;g=noise(np.stack([np.floor(b),np.sign(v)*2,u*0],-1),1.,21);k=np.exp(-(v/.045)**2)
            c=c*(1+(g-.5)*.34)[:,None];c=dark(c,step(.35,.0,f)*.5);c=light(c,step(.6,1.,f)*.18+k*.7);h+=np.minimum(f,.5)*.05+k*.05
        else:
            x=noise(p,(2.4,.3,2.4),7);f=noise(p,(8,.8,8),5);b=np.abs((p[:,1]*3.2+noise(p,1.4,3)*1.2)%1-.5)*2;c=dark(c,step(.4,.1,f)*.45+step(.25,.0,b)*.28+step(-.1,-1.2,edge)*.5);c=light(c,step(.6,.9,f)*.35+step(.4,1.8,edge)*.35);h+=f*.05+x*.05+b*.02
    elif kind=="metal":
        # painted reflections: a dark band under the middle, a bright one above it
        y=n[:,1]+blot*.35;c=dark(c,np.exp(-((y+.28)/.22)**2)*.55+step(-.4,-1.,y)*.30);c=light(c,np.exp(-((y-.42)/.20)**2)*.65)
        dent=noise(p,(3.,3.,3.),11);scr=noise(p,(2.,30.,2.),12)*noise(p,1.7,13);c=c*(1+(dent-.5)*.14)[:,None];c=dark(c,step(.62,.75,scr)*.25)
        c=light(c,step(.7,2.4,edge+fine*1.2)*.8);c=dark(c,step(-.1,-1.,edge)*.5);h+=dent*.02-step(.62,.75,scr)*.006
    elif kind=="leather":
        b=noise(p,2.4,14);c=c*(1+(b-.5)*.14+fine*.10)[:,None];c=light(c,step(.5,2.,edge+fine)*.55);c=dark(c,step(-.1,-1.,edge)*.45+step(.30,.1,b)*.12);h+=noise(p,9.,15)*.012+b*.02
    elif kind=="wood":
        g=noise(p+(noise(p,.8,16)[:,None]-.5)*.3,(9,.6,9),17);c=light(dark(c,step(.45,.15,g)*.5),step(.6,.9,g)*.4);h+=g*.03
    elif kind=="stone":
        # broad brushed patches, a few cracks, light on worn edges
        q=p+(noise(p,1.,8)[:,None]-.5)*.8;b=noise(q,(.8,1.5,.8),18);g=noise(p,2.6,20);k=np.abs(noise(q,(.55,.4,.55),22)*2-1);k=np.exp(-(k/.035)**2)*step(.56,.72,noise(p,.45,23))
        c=c*(1+(b-.5)*.24+(g-.5)*.05)[:,None];c=light(dark(c,step(-.05,-.9,edge)*.6+step(.36,.2,b)*.16+k*.55),step(.25,1.3,edge+(g-.5)*.5)*.6);h+=b*.03+g*.01-k*.05
    elif kind=="leaf":   # petals, leaves, moss: broad soft strokes, sunlit towards the edges, no seams
        s=noise(p+(noise(p,.9,8)[:,None]-.5)*.6,(3.2,1.1,3.2),19);c=c*(1+blot*.22)[:,None];c=light(dark(c,step(.45,.12,s)*.42+step(-.1,-1.1,edge)*.45),step(.58,.9,s)*.34+step(.3,1.5,edge)*.38);h+=s*.05
    elif kind=="gloss":c=light(dark(c,step(.1,-.9,n[:,1])*.35),np.exp(-((n[:,1]-.6)/.2)**2)*.3)
    return c,h
def border(p,c,h,at,y0,y1,name,gold,ink=None,cell=None):   # a woven border between two heights, all the way round
    v=(p[:,1]-y0)/np.maximum(y1-y0,1e-6);m=MOTIF[name];a=np.arctan2(p[:,0]-at[0],p[:,2]-at[2]);r=float(np.median(np.hypot(p[:,0]-at[0],p[:,2]-at[2])));tall=float(np.median(y1-y0));w=tall*.66*len(m[0])/len(m)
    reps=max(4,round(2*math.pi*r/w));on=(v>=0)&(v<=1);g=np.asarray(gold,float);k=np.asarray(ink if ink is not None else g*A(.46,.36,.42),float)
    line=((v<.09)|(v>.91));b=np.maximum(motif(name,a/(2*math.pi)*reps,(v-.17)/.66),0);l=np.clip((c/np.maximum(c.mean(0),1)).mean(-1),.55,1.35)[:,None]
    col=np.where(line[:,None],g*1.12,k+(g-k)*b[:,None])*l;c=np.where(on[:,None],np.minimum(col,255),c);h=np.where(on,h+.02+.025*np.maximum(b,line),h);return c,h
def curved_border(p,c,h,low,tall,name,gold,ink,x_per):   # along the lower edge of a cloak: low gives the edge's height
    v=(p[:,1]-low)/tall;m=MOTIF[name];w=tall*.66*len(m[0])/len(m);on=(v>=0)&(v<=1);line=(v<.12)|(v>.90);b=motif(name,p[:,0]/w,(v-.19)/.62);l=np.clip((c/np.maximum(c.mean(0),1)).mean(-1),.6,1.3)[:,None]
    g=np.asarray(gold,float);k=np.asarray(ink,float);col=np.where(line[:,None],g*1.1,k+(g-k)*b[:,None])*l;return np.where(on[:,None],np.minimum(col,255),c),np.where(on,h+.02+.02*np.maximum(b,line),h)
def stamp(p,n,c,h,at,size,pic,gold,back=True):   # an emblem on the back of a cloak: pic(u,v) -> 0..1
    u,v=(p[:,0]-at[0])/size,(p[:,1]-at[1])/size;on=(np.abs(u)<1)&(np.abs(v)<1)&((n[:,2]>.2) if back else (n[:,2]<-.2));k=np.zeros(len(p));k[on]=pic(-u[on] if back else u[on],v[on])
    l=np.clip((c/np.maximum(c.mean(0),1)).mean(-1),.6,1.3)[:,None];return c+(np.asarray(gold,float)*l-c)*k[:,None],h+k*.05
def drawing(polys,cuts=(),n=512):   # polygons and circles between -1 and 1
    from PIL import ImageDraw
    im=Image.new("L",(n,n),0);d=ImageDraw.Draw(im);P=lambda q:[((x+1)/2*n,(1-y)/2*n) for x,y in q]
    for L,f in((polys,255),(cuts,0)):
        for q in L:
            if len(q)==3 and not hasattr(q[0],"__len__"):x,y,r=q;d.ellipse([((x-r+1)/2*n),((1-y-r)/2*n),((x+r+1)/2*n),((1-y+r)/2*n)],fill=f)
            else:d.polygon(P(q),fill=f)
    a=nd.gaussian_filter(np.asarray(im,float)/255,1.5);return lambda u,v:a[np.clip(((1-v)/2*n).astype(int),0,n-1),np.clip(((u+1)/2*n).astype(int),0,n-1)]
# ---------- unwrapping and filling ----------
def unwrap(parts,size=SIZE):
    at=xatlas.Atlas()
    for q in parts:at.add_mesh((q["p"]*q.get("fine",1.)).astype(np.float32),q["f"].astype(np.uint32),q["n"].astype(np.float32))
    co=xatlas.ChartOptions();co.max_iterations=2;co.normal_deviation_weight=1.6;co.max_cost=6.
    area=sum(q["area"]*q.get("fine",1.)**2 for q in parts);po=xatlas.PackOptions();po.padding=4;po.resolution=size;po.bilinear=True
    lo=None;d=math.sqrt(size*size*.62/area)
    for _ in range(5):
        po.texels_per_unit=d;at.generate(co,po) if lo is None else at.generate(co,po);lo=1
        if at.atlas_count==1 and max(at.width,at.height)<=size:break
        d*=.92
    W,H=at.width,at.height;out=[]
    for i in range(len(parts)):vm,f,uv=at[i];out.append((vm,f,uv*A(W,H)/size))   # one square picture, whatever xatlas made of it
    return out,d
def fill(uv,f,size):   # which dots lie in which triangle, and where in it
    q=uv[f]*size-.5;lo=np.floor(q.min(1)).astype(int);hi=np.ceil(q.max(1)).astype(int);n=hi-lo+1;cnt=n[:,0]*n[:,1];T=[];X=[];Y=[];B=[]
    for part in np.array_split(np.arange(len(f)),max(1,int(cnt.sum()//4_000_000)+1)):
        c=cnt[part];t=np.repeat(part,c);k=np.arange(c.sum())-np.repeat(np.cumsum(c)-c,c);x=lo[t,0]+k%n[t,0];y=lo[t,1]+k//n[t,0]
        a,b,d=q[t,0],q[t,1],q[t,2];den=(b[:,1]-d[:,1])*(a[:,0]-d[:,0])+(d[:,0]-b[:,0])*(a[:,1]-d[:,1]);den=np.where(np.abs(den)<1e-12,1e-12,den)
        u=((b[:,1]-d[:,1])*(x-d[:,0])+(d[:,0]-b[:,0])*(y-d[:,1]))/den;v=((d[:,1]-a[:,1])*(x-d[:,0])+(a[:,0]-d[:,0])*(y-d[:,1]))/den;w=1-u-v
        ok=(np.minimum(np.minimum(u,v),w)>=-.02)&(x>=0)&(y>=0)&(x<size)&(y<size);T.append(t[ok]);X.append(x[ok]);Y.append(y[ok]);B.append(np.stack([u,v,w],-1)[ok])
    return np.concatenate(T),np.concatenate(X),np.concatenate(Y),np.concatenate(B)
def paint(parts,tops,size=SIZE):
    """parts: dicts with p,n,f,ao,edge (one per corner), node, name, col(p,n,t)->colour, kind, at. Returns meshes with uv, and two pictures"""
    for q in parts:
        a,b,c=(q["p"][q["f"][:,i]] for i in range(3));q["area"]=float(np.linalg.norm(np.cross(b-a,c-a),axis=1).sum()/2)
    un,dens=unwrap(parts,size);img=np.zeros((size,size,3),np.float32);hgt=np.zeros((size,size),np.float32);who=np.full((size,size),-1,np.int32);out=[];grain=np.array([q.get("fine",1.) for q in parts]+[1.],np.float32)*dens
    for i,(q,(vm,f,uv)) in enumerate(zip(parts,un)):
        t,x,y,b=fill(uv,f.astype(int),size);ids=vm[f.astype(int)[t]];mix=lambda v:(v[ids]*(b[...,None] if v.ndim>1 else b)).sum(1)
        p,n,ao,edge=mix(q["p"]),mix(q["n"]),mix(q["ao"]),mix(q["edge"]);n/=np.maximum(np.linalg.norm(n,axis=1),1e-6)[:,None];Y=q["p"][:,1];lo,hi=q.get("span") or (Y.min(),Y.max());tt=(p[:,1]-lo)/max(hi-lo,1e-6)
        c=q["col"](p,n,tt)
        if q["kind"]=="glow":
            h=np.zeros(len(p))
            if q.get("lit"):   # things of light have a shape too: deeper underneath and in the folds, paler on top
                k=q.get("pat",1.);s_=noise(p*k+(noise(p*k,.9,8)[:,None]-.5)*.8,(1.6,.8,1.6),24);deep=np.clip(step(.35,-1.,n[:,1])*.34+np.clip(ao,0,.8)*.42+step(-.1,-1.1,edge)*.35+step(.45,.15,s_)*.16,0,.75)[:,None]
                c=c+(c*A(.55,.42,.66)-c)*deep;c=c+(np.minimum(c*1.1+42,255)-c)*np.clip(step(.35,1.,n[:,1])*.45+step(.35,1.6,edge)*.35+step(.62,.9,s_)*.18,0,.8)[:,None]
        else:
            c=calmer(c,{"skin":.80,"hair":.82,"metal":.80,"gloss":.82}.get(q["kind"],.72))*(A(.97,.90,.82) if q["kind"]=="metal" else 1);c,h=coat(q.get("coat") or q["kind"],q["name"],p*q.get("pat",1.),n,c,tt,ao,edge*(.35 if q["name"]=="head" else 1.),q)
            if q["name"]=="head":h=h*.4
            tch,rim=mix(q["touch"]),mix(q["rim"])
            if q["kind"] in("cloth","leather") and q["name"] not in("head","fur") and not q.get("coat"):   # a folded edge: raised, lighter, with a seam behind it
                on=1-step(.17,.21,rim);seam=np.exp(-((rim-.225)/.028)**2);st_=np.exp(-((rim-.125)/.016)**2)*(np.sin((p[:,0]+p[:,1]+p[:,2])*30)>-.2)
                c=light(c,on*.22);c=dark(c,seam*.60+st_*.34);h=h+on*.035-seam*.02
            c=(flush if q["kind"]=="skin" else dark)(c,step(.12,1.,tch)*((.40 if q["name"]=="head" else .15 if q["name"]=="eyelid" else .62) if q["kind"]=="skin" else .6))
            for w in q["work"]:c,h=w(p,n,c,h)
            c=(flush if q["kind"]=="skin" else dark)(c,np.clip(ao*.95,0,.9)*(.42 if q["name"] in("head","eyelid") else .72 if q["col"].pale else 1.));c=light(c,np.clip(n[:,1],0,1)*.16);c=c*(.84+.16*np.clip(p[:,1]/max(tops,1)*1.3,0,1))[:,None]
        img[y,x]=np.clip(c,0,255);hgt[y,x]=h;who[y,x]=i;out.append((vm,f,uv))
    # relief: slopes in the picture's own directions; none across the edge of a piece
    def slope(ax):
        a,b=np.roll(hgt,-1,ax),np.roll(hgt,1,ax);ok=(np.roll(who,-1,ax)==who)&(np.roll(who,1,ax)==who)&(who>=0);return np.where(ok,(a-b)*.5*grain[who],0)
    sx,sy=np.clip(slope(1),-1.2,1.2),np.clip(slope(0),-1.2,1.2);k=1/np.sqrt(sx*sx+sy*sy+1);N=np.stack([-sx*k,sy*k,k],-1)*.5+.5
    empty=who<0;j=nd.distance_transform_edt(empty,return_distances=False,return_indices=True);img=img[j[0],j[1]];N=N[j[0],j[1]]   # colour runs on past the edges, so no seams show from afar
    def pack(a,s,q):
        o=io.BytesIO();m=Image.fromarray(a.astype(np.uint8))
        if s!=size:m=m.resize((s,s),Image.BOX)
        m.save(o,"JPEG",quality=q,subsampling=0);return o.getvalue()
    return out,pack(img,size,90),pack(N*255,size//2,92),float((~empty).mean())
