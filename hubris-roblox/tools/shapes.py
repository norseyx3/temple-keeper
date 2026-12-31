"""Turns the game's .glb champions into plain Roblox shapes (balls, blocks, cylinders), so they can be shown without uploading any mesh.
python3 tools/shapes.py MODELS_DIR OUT.json hades,achilles,..."""
import sys,json,struct,io
import numpy as np
from PIL import Image
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import ConvexHull
MOST=70
def load(p):
    b=open(p,'rb').read();n=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+n]);d=b[20+n+8:]
    def acc(i):
        a=j['accessors'][i];v=j['bufferViews'][a['bufferView']];t={5126:'f4',5123:'u2',5125:'u4',5121:'u1'}[a['componentType']]
        k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']];o=v.get('byteOffset',0)+a.get('byteOffset',0);w=int(t[1])*k;s=v.get('byteStride',w)
        raw=np.frombuffer(d,'u1',count=s*(a['count']-1)+w,offset=o)
        r=np.stack([raw[q:q+w] for q in range(0,s*a['count'],s)]) if s!=w else raw.reshape(-1,w)
        r=np.frombuffer(r.tobytes(),'<'+t).reshape(-1,k).astype(float)
        if a.get('normalized'): r/= {'u1':255,'u2':65535}[t]
        return r
    v=j['bufferViews'][j['images'][0]['bufferView']];img=np.asarray(Image.open(io.BytesIO(d[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']])).convert('RGBA')).astype(float)
    return j,acc,img
def quat(R):
    m=np.eye(4);m[:3,:3]=R
    from scipy.spatial.transform import Rotation
    return Rotation.from_matrix(R).as_quat()
def fit(P,vol):
    """best ball, block or cylinder round these points: kind, middle, axes, size, how well it fills"""
    c=P.mean(0);w,A=np.linalg.eigh(np.cov((P-c).T)+np.eye(3)*1e-9);A=A[:,::-1]
    if np.linalg.det(A)<0:A[:,2]*=-1
    best=None
    for R in (np.eye(3),A):
        q=P@R;lo,hi=q.min(0),q.max(0);s=np.maximum(hi-lo,0.008);m=R@((lo+hi)/2);v=s.prod()
        for kind,f in (('b',1.0),('s',np.pi/6),('c',np.pi/4)):
            S,Q=s,R
            if kind=='c':   # along its x
                k=int(np.argmax(s));o=[k,(k+1)%3,(k+2)%3];S=s[o];Q=R[:,o]
                if max(S[1],S[2])>1.35*min(S[1],S[2]):continue
            e=abs(np.log(max(vol,1e-9)/(v*f)))
            if R is A:e+=0.08
            if best is None or e<best[-1]:best=(kind,m,Q,S,e)
    return best
def pieces(V,F,C,depth=0):
    try:vol=ConvexHull(V).volume
    except Exception:vol=1e-7
    t=V[F];solid=abs(np.einsum('ij,ij->i',t[:,0],np.cross(t[:,1],t[:,2])).sum()/6)
    k=fit(V,vol);ext=np.ptp(V,axis=0).max()
    hollow=solid<vol*0.45 or k[-1]>0.45
    if depth<2 and hollow and ext>0.09 and len(F)>60:   # bent or hollow: cut it across its longest side
        w,A=np.linalg.eigh(np.cov(V.T));q=V@A[:,2];cut=np.median(q);fm=q[F].mean(1);out=[]
        for side in (fm<=cut,fm>cut):
            G=F[side]
            if len(G)<4:continue
            u,inv=np.unique(G,return_inverse=True);out+=pieces(V[u],inv.reshape(-1,3),C[u],depth+1)
        return out
    return [(k,np.median(C,axis=0),vol)]
def run(p):
    j,acc,img=load(p);N=j['nodes'];joints=[];out=[];top=0
    def walk(i,par,off):
        nonlocal top
        x=N[i];t=np.array(x.get('translation',[0,0,0]),float)
        if 'mesh' in x:
            assert 'rotation' not in x
            for pr in j['meshes'][x['mesh']]['primitives']:
                V=acc(pr['attributes']['POSITION'])+t;uv=acc(pr['attributes']['TEXCOORD_0']);col=acc(pr['attributes']['COLOR_0'])[:,:3] if 'COLOR_0' in pr['attributes'] else np.ones((len(V),3));F=acc(pr['indices']).astype(int).reshape(-1,3)
                h,w=img.shape[:2];px=img[np.clip((uv[:,1]%1*h).astype(int),0,h-1),np.clip((uv[:,0]%1*w).astype(int),0,w-1)]
                C=px[:,:3]/255*np.clip(col**(1/2.2),0,1)
                key=np.round(V,4);u,inv=np.unique(key,axis=0,return_inverse=True);inv=inv.reshape(-1);G=inv[F];nC=np.zeros((len(u),3));np.add.at(nC,inv,C);nC/=np.bincount(inv)[:,None]
                g=coo_matrix((np.ones(len(G)*2),(np.r_[G[:,0],G[:,1]],np.r_[G[:,1],G[:,2]])),shape=(len(u),len(u)));_,lab=connected_components(g,False)
                for l in np.unique(lab):
                    S=G[lab[G[:,0]]==l]
                    if len(S)<4:continue
                    q,iv=np.unique(S,return_inverse=True)
                    for k,c,vol in pieces(u[q],iv.reshape(-1,3),nC[q]):out.append((par,k,c,vol,x.get('name','')))
            for c in x.get('children',[]):walk(c,par,off+t)
            return
        me=len(joints);joints.append([x.get('name',''),par]+[round(float(v),4) for v in t])
        for c in x.get('children',[]):walk(c,me,off)
    for r in j['scenes'][0]['nodes']:walk(r,-1,0)
    size=lambda o:np.sort(o[1][3])[1]*np.sort(o[1][3])[2]*(6 if any(z in o[4] for z in('face','eye','muzzle')) else 1)
    out.sort(key=size,reverse=True)
    S=[]
    for par,(kind,m,R,s,e),c,vol,name in out[:MOST]:
        q=quat(R);S.append([par,kind]+[round(float(v),4) for v in m]+[round(float(v),3) for v in q]+[round(float(v),4) for v in s]+[int(round(v*255)) for v in np.clip(c,0,1)])
    return {'joints':joints,'shapes':S,'all':len(out)}
if __name__=='__main__':
    res={}
    for h in sys.argv[3].split(','):
        res[h]=run(f'{sys.argv[1]}/{h}.glb');print(h,res[h]['all'],len(res[h]['shapes']))
    json.dump(res,open(sys.argv[2],'w'))
