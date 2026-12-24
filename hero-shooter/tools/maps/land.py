# A stair that runs down into a wall gives up its last square, so there is ground to turn on.
D={'^':(0,-1),'v':(0,1),'<':(-1,0),'>':(1,0)}
def land(g):
    at=lambda c,r: g[r][c] if 0<=r<len(g) and 0<=c<len(g[r]) else '#'
    feet=[(c,r) for r in range(len(g)) for c in range(len(g[r])) if at(c,r) in D and at(c-D[at(c,r)][0],r-D[at(c,r)][1])=='#' and at(c+D[at(c,r)][0],r+D[at(c,r)][1])==at(c,r)]
    for c,r in feet: g[r][c]='.'
    return g
