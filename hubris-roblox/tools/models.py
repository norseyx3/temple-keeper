"""Packs each champion for Roblox: smaller meshes with their paint baked into the corners, plain shapes as a stand-in, and movements.
python3 tools/models.py MODELS_DIR SHAPES.json CLIPS.json OUT_DIR hades,achilles,... [TRIANGLES]"""
import sys,json,base64,os
import numpy as np, fast_simplification
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import shapes
MOST=int(sys.argv[6]) if len(sys.argv)>6 else 7000
SCALE=8000.0
def b64(a):return base64.b64encode(a.tobytes()).decode()
def weld(V,F,C,N):
    u,inv=np.unique(np.round(V,4),axis=0,return_inverse=True);inv=inv.reshape(-1);k=np.bincount(inv)[:,None]
    c=np.zeros((len(u),3));np.add.at(c,inv,C);n=np.zeros((len(u),3));np.add.at(n,inv,N);G=inv[F]
    ok=(G[:,0]!=G[:,1])&(G[:,1]!=G[:,2])&(G[:,0]!=G[:,2]);return u,G[ok],c/k,n
def mesh(p):
    j,acc,img=shapes.load(p);Nd=j['nodes'];parts={}
    def walk(i,par,off):
        x=Nd[i];t=np.array(x.get('translation',[0,0,0]),float)
        if 'mesh' in x:
            for pr in j['meshes'][x['mesh']]['primitives']:
                a=pr['attributes'];V=acc(a['POSITION'])+t;uv=acc(a['TEXCOORD_0']);col=acc(a['COLOR_0'])[:,:3];F=acc(pr['indices']).astype(int).reshape(-1,3)
                h,w=img.shape[:2];px=img[np.clip((uv[:,1]%1*h).astype(int),0,h-1),np.clip((uv[:,0]%1*w).astype(int),0,w-1)]
                C=px[:,:3]/255*np.clip(col,0,1)**(1/2.2)
                parts.setdefault(par,[]).append(weld(V,F,C,acc(a['NORMAL'])))
            for c in x.get('children',[]):walk(c,par,off+t)
            return
        me=len(joints);joints.append(x.get('name',''))
        for c in x.get('children',[]):walk(c,me,off)
    joints=[]
    for r in j['scenes'][0]['nodes']:walk(r,-1,0)
    total=sum(len(m[1]) for l in parts.values() for m in l);keep=min(1.0,MOST/total);out=[];n=0
    for par,l in parts.items():
        VV,FF,CC,NN=[],[],[],[];o=0
        for V,F,C,N in l:
            g=coo_matrix((np.ones(len(F)*2),(np.r_[F[:,0],F[:,1]],np.r_[F[:,1],F[:,2]])),shape=(len(V),len(V)));_,lab=connected_components(g,False)
            for k in np.unique(lab[F[:,0]]):   # each loose piece on its own, so that small ones (eyes) survive
                S=F[lab[F[:,0]]==k];u,iv=np.unique(S,return_inverse=True);v,f=u.size,iv.reshape(-1,3);P=V[u]
                want=max(min(len(f),60),int(len(f)*keep))
                if want<len(f):
                    P2,f2=fast_simplification.simplify(P.astype('f4'),f.astype('i4'),target_count=want,agg=4)
                    if len(f2)<4:P2,f2=P,f
                else:P2,f2=P,f
                _,q=cKDTree(P).query(P2,k=1)
                VV.append(P2);FF.append(np.asarray(f2)+o);CC.append(C[u][q]);NN.append(N[u][q]);o+=len(P2)
        V,F,C,N=np.concatenate(VV),np.concatenate(FF),np.concatenate(CC),np.concatenate(NN);N/=np.linalg.norm(N,axis=1)[:,None]+1e-9
        n+=len(F);lo,hi=V.min(0),V.max(0);mid=(lo+hi)/2
        out.append((par,len(V),len(F),mid,hi-lo,b64(np.round((V-mid)*SCALE).astype('<i2')),b64(np.round(np.clip(C,0,1)*255).astype('u1')),b64(np.round(N*127).astype('i1')),b64(F.astype('<u2'))))
    return joints,out,n,total
if __name__=='__main__':
    S=json.load(open(sys.argv[2]));L=json.load(open(sys.argv[3]));os.makedirs(sys.argv[4],exist_ok=True)
    f4=lambda l:'{'+','.join(('"%s"'%v if isinstance(v,str) else '%g'%v) for v in l)+'}'
    for h in sys.argv[5].split(','):
        J,M,n,t=mesh(f'{sys.argv[1]}/{h}.glb');assert J==L[h]['names'],(h,J,L[h]['names'])
        o=['--!nocheck','-- Made by tools/models.py. Do not edit.','return {','joints={'+','.join(f4(x) for x in S[h]['joints'])+'},','scale=%g,'%(1/SCALE),'left=%s,'%str(L[h]['left']).lower()]
        o.append('shapes={'+','.join(f4(x) for x in S[h]['shapes'])+'},')
        o.append('meshes={'+',\n'.join('{joint=%d,verts=%d,faces=%d,mid=%s,size=%s,\nv="%s",\nc="%s",\nn="%s",\nf="%s"}'%(p,a,b,f4(m),f4(s),v,c,nn,f) for p,a,b,m,s,v,c,nn,f in M)+'},')
        o.append('clips={')
        for k,c in L[h]['clips'].items():
            o.append('%s={len=%g,n=%d,%sjoints=%s,q="%s"%s},'%(k,c['len'],c['n'],'hit=%.4g,'%c['hit'] if 'hit' in c else '',f4(c['joints']),b64(np.array(c['q'],'i1')),',move="%s"'%b64(np.array(c['move'],'i1')) if c['move'] else ''))
        o.append('}}');s='\n'.join(o);open(f'{sys.argv[4]}/{h}.luau','w').write(s);print(h,t,'->',n,len(M),'meshes',len(s)//1000,'KB')
