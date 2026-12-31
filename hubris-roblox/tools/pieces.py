"""The loose pieces of a champion's packed meshes. python3 tools/pieces.py hades : lists them (used to choose what a skin takes off)"""
import re,base64,sys,numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
def meshes(h):
    s=open(f'src/shared/Models/{h}.luau').read();o=[]
    for m in re.finditer(r'\{joint=(\d+),verts=(\d+),faces=\d+,mid=\{([^}]*)\},size=\{[^}]*\},\nv="([^"]*)",\nc="([^"]*)",\nn="[^"]*",\nf="([^"]*)"',s):
        d=lambda i,t:np.frombuffer(base64.b64decode(m[i]),t).reshape(-1,3)
        V=d(4,'<i2')/8000+np.array([float(x) for x in m[3].split(',')]);C=d(5,'u1')/255;F=d(6,'<u2').astype(int)
        _,lab=connected_components(coo_matrix((np.ones(len(F)*2),(np.r_[F[:,0],F[:,1]],np.r_[F[:,1],F[:,2]])),shape=(len(V),len(V))),False)
        l=[]
        for k in dict.fromkeys(lab[F[:,0]]):
            i=np.where(lab[F[:,0]]==k)[0];v=np.unique(F[i]);l.append(dict(faces=i,lo=V[v].min(0),hi=V[v].max(0),col=C[v].mean(0),v=v))
        o.append(dict(joint=int(m[1]),V=V,F=F,C=C,pieces=l))
    return o
if __name__=='__main__':
    for h in sys.argv[1:]:
        for i,m in enumerate(meshes(h)):
            if m['joint'] in (1,2,3) and len(m['pieces'])>0:
                for k,p in enumerate(m['pieces']):
                    i0=p['faces'];print(h,'mesh',i,'joint',m['joint'],'#',k,len(i0),'whole' if i0[-1]-i0[0]+1==len(i0) else 'SCATTERED',np.round(p['lo'],2).tolist(),np.round(p['hi'],2).tolist(),np.round(p['col']*255).astype(int).tolist())
