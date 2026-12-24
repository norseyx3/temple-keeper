# The four Flashpoint maps: 61 by 61 squares, a different ground round each of the five altars. Run it, and scripts/maps.gd is rewritten.
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from land import land
CW={'^':'>','>':'v','v':'<','<':'^'}
N=61
def canvas(w,h,ch='.'): return [[ch]*w for _ in range(h)]
def kit(g):
    def R(c0,r0,c1,r1,ch):
        for r in range(r0,r1+1):
            for c in range(c0,c1+1): g[r][c]=ch
    def P(ch,*cs):
        for c,r in cs: g[r][c]=ch
    return R,P
def turn(g,k):
    for _ in range(k%4): g=[[CW.get(g[len(g)-1-r][c],g[len(g)-1-r][c]) for r in range(len(g))] for c in range(len(g[0]))]
    return g
def flip(g): return [[{'<':'^','^':'<','>':'v','v':'>'}.get(g[c][r],g[c][r]) for c in range(len(g))] for r in range(len(g))]   # over the diagonal: the outer sides stay outside
def base():
    g=canvas(27,27); R,P=kit(g); R(0,0,26,1,'#'); R(0,0,1,26,'#'); R(2,2,4,4,'#'); return g
# --- ground round an altar. The walls of the world are above and to the left; the altar is at 13,13
def temple():      # up on a platform, with a drop beside each stair
    g=base(); R,P=kit(g)
    R(8,8,18,18,'2'); R(19,12,22,14,'<'); R(12,19,14,22,'^'); R(19,16,21,18,'_'); R(16,19,18,21,'_'); R(19,8,20,10,'_')
    P('B',(10,16),(16,10),(10,11),(15,17)); P('J',(7,10),(10,7),(7,16)); R(3,12,4,16,'#'); R(13,3,17,4,'#'); R(8,8,9,9,'3'); R(10,8,12,9,'<')
    P('b',(5,8),(5,9),(9,5),(4,19),(20,5),(23,17),(9,22),(24,22),(10,24)); P('c',(5,22),(22,7)); P('h',(5,6),(3,21)); R(20,21,23,23,'#'); return g
def well():        # an island in a moat a bunny hop clears
    g=base(); R,P=kit(g)
    R(7,7,19,19,'_'); R(10,10,16,16,'p'); R(17,12,19,14,'.'); R(12,17,14,19,'.'); R(7,12,9,13,'.')
    R(2,7,4,17,'2'); R(2,18,4,21,'^'); R(9,2,18,3,'2'); R(19,2,22,3,'<'); P('J',(5,12),(12,4)); R(2,5,4,6,'.'); P('B',(4,14),(15,3)); R(2,7,4,8,'3'); R(2,9,3,11,'^')
    P('c',(10,10),(16,16),(22,10),(8,23)); P('b',(16,10),(21,15),(21,16),(9,21),(10,21),(22,7),(6,23),(18,22),(5,20)); P('h',(6,5)); R(20,20,22,22,'2'); R(23,20,25,22,'<'); P('J',(19,21)) if g[21][19]=='.' else P('J',(21,23)); P('B',(20,20)); return g
def court():       # inside broken walls, with one way in over a balcony
    g=base(); R,P=kit(g)
    for q in ((7,7,10,7),(16,7,19,7),(7,7,7,10),(7,16,7,19),(19,7,19,10),(19,16,19,19),(7,19,10,19),(16,19,19,19)): R(*q,'#')
    R(11,4,15,7,'v'); R(10,8,16,9,'2'); P('J',(9,9)); P('B',(12,9)); R(11,11,15,15,'p'); R(12,10,14,16,'p'); R(10,12,16,14,'p')
    R(21,4,24,9,'_'); R(3,20,8,23,'_'); R(5,20,6,23,'.')
    R(3,9,5,13,'2'); R(3,14,5,17,'^'); P('J',(6,11)); P('B',(5,10))
    P('b',(9,16),(9,17),(17,11),(13,18),(17,17),(22,13),(22,14),(12,22),(13,22),(6,6),(21,20)); P('c',(17,14),(10,17),(23,18),(17,23)); P('h',(4,6),(20,3)); R(21,20,23,22,'2'); R(21,23,23,25,'^'); P('J',(20,21)); P('B',(21,20)); return g
def cliff():       # open to the drop on two sides, and overlooked from a third
    g=base(); R,P=kit(g)
    R(2,2,25,4,'_'); R(2,2,4,25,'_'); R(5,5,7,7,'_'); R(8,5,8,6,'_'); R(5,8,6,8,'_')
    R(9,9,17,17,'p'); R(20,7,23,16,'2'); R(20,17,23,20,'^'); R(22,7,23,8,'3'); R(22,9,23,11,'^'); P('J',(19,10)); P('B',(20,15),(20,8))
    R(9,20,13,22,'#'); R(6,13,7,15,'2'); P('J',(8,14))
    P('b',(10,7),(11,7),(17,8),(8,10),(8,18),(18,15),(18,16),(15,19),(6,20),(16,23)); P('c',(14,8),(9,17),(17,20),(6,23)); P('h',(25,6),(7,24)); R(19,22,22,24,'#'); return g
# --- the ways from the four gates to the middle, 7 wide and 20 long, gate at the top
def street(kind):
    g=canvas(7,20); R,P=kit(g); R(0,0,6,1,',')
    if kind=='river': R(0,9,6,10,'~'); P('b',(1,5),(5,13),(3,16)); P('c',(5,5),(1,13)); P('T',(3,3))
    if kind=='pit': R(2,8,4,11,'_'); P('b',(3,5),(1,14),(5,14)); P('c',(3,15)); P('T',(3,2))
    if kind=='ridge': R(2,5,4,8,'v'); R(2,9,4,13,'2'); R(2,14,4,17,'^'); P('B',(4,9)); P('J',(1,11)); P('b',(5,6),(0,16)); 
    if kind=='bridge': R(0,8,6,11,'_'); R(2,8,4,11,'.'); P('b',(1,5),(2,5),(5,14)); P('c',(5,5),(1,14)); P('T',(3,3))
    return g
# --- the middle, 13 by 13, altar at 6,6
def middle(kind):
    g=canvas(13,13); R,P=kit(g)
    if kind=='dais': R(4,4,8,8,'1'); R(5,3,7,3,'v'); R(5,9,7,9,'^'); R(3,5,3,7,'>'); R(9,5,9,7,'<'); P('b',(1,1),(11,11),(11,1),(1,11)); P('c',(2,2),(10,10),(10,2),(2,10))
    if kind=='well': R(0,0,12,12,'_'); R(3,3,9,9,'p'); R(5,0,7,2,'.'); R(5,10,7,12,'.'); R(0,5,2,7,'.'); R(10,5,12,7,'.'); P('c',(3,3),(9,9),(9,3),(3,9))
    if kind=='houses': R(3,3,9,9,'p'); R(0,0,2,2,'#'); R(10,10,12,12,'#'); R(10,0,12,2,'_'); R(0,10,2,12,'_'); P('b',(3,2),(9,10),(9,3),(3,9))
    if kind=='roots': R(3,4,9,8,'p'); R(4,3,8,9,'p'); P('b',(1,3),(11,9),(9,1),(3,11)); P('_',(1,1),(11,11),(11,1),(1,11))
    P('A',(6,6)); return g
def build(corners,streets,mid):
    G=canvas(N,N,'#')
    def put(g,c,r):
        for y,l in enumerate(g):
            for x,ch in enumerate(l): G[r+y][c+x]=ch
    at=[(0,0),(34,0),(34,34),(0,34)]
    for k,(fn,fl) in enumerate(corners):
        g=fn(); g[13][13]='A' if fn!=None else '.'
        if fl: g=flip(g)
        put(turn(g,k),*at[k])
    st=[(27,4),(37,27),(27,37),(4,27)]
    for k in range(4): put(turn(street(streets[k]),k),*st[k])
    R,P=kit(G)
    for k in range(4):   # each gate, and a house on both sides of its street
        t=canvas(N,N,None); r_,p_=kit(t); r_(27,0,33,3,'S'); r_(27,0,33,0,'#'); r_(23,0,26,5,'#'); r_(34,0,37,5,'#'); r_(24,9,26,14,'#'); r_(34,9,36,14,'#')
        t=turn(t,k)
        for y in range(N):
            for x in range(N):
                if t[y][x]: G[y][x]=t[y][x]
    put(middle(mid),24,24)
    for k in range(4):   # each room has a second way out, round the back of the house beside it
        t=turn(G,(4-k)%4); free=lambda cs: sum(t[r][c] in '.bch' for c in cs for r in (2,3,4))
        right=free((38,39,40))>=free((20,21,22)); near=(38,39,40) if right else (20,21,22)
        for r in (2,3):
            for c in (range(34,38) if right else range(23,27)): t[r][c]='s'
            for c in near: t[r][c]='.'
        for y,l in enumerate(turn(t,k)): G[y][:]=l
    if mid=='roots':   # each root of the world ash comes down into a wall
        for c,r in ((25,22),(22,35),(38,25),(35,38)): R(c-1,r-1,c+1,r+1,'#')
        R(35,40,36,40,'.'); R(37,38,37,39,'2')
    return [''.join(l) for l in land(G)]
MAPS={
 'five_altars':build([(cliff,0),(temple,0),(court,0),(well,0)],['ridge','river','pit','bridge'],'dais'),
 'houses':build([(well,1),(cliff,1),(court,1),(temple,0)],['pit','ridge','ridge','pit'],'houses'),
 'yggdrasil':build([(temple,1),(court,0),(well,0),(cliff,1)],['bridge','bridge','ridge','river'],'roots'),
 'rivers':build([(cliff,0),(well,0),(temple,1),(court,1)],['river','river','bridge','river'],'well'),
}
DEEP={'five_altars':'Color(0.95, 0.45, 0.2)','houses':'Color(0.1, 0.75, 0.7)','yggdrasil':'Color(0.25, 0.6, 1.0)','rivers':'Color(0.55, 0.45, 0.95)'}
if __name__=='__main__':
    p=os.path.dirname(os.path.abspath(__file__))+'/../../scripts/maps.gd'; s=open(p).read()
    for n,rows in MAPS.items():
        a=s.index('\t"%s": {'%n); s=s[:a]+s[a:].replace('"turn": 4','"turn": 1',1); b=s.index('"rows": [',a); e=s.index('\t\t],',b)
        extra='' if '"deep"' in s[a:b] else '"deep": [%s, %s], "wall": 8.0,\n\t\t'%(DEEP[n],DEEP[n])
        s=s[:b]+extra+'"rows": [\n'+''.join('\t\t\t"%s",\n'%r for r in rows)+s[e:]
    open(p,'w').write(s)
