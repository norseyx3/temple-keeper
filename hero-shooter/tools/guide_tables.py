"""Rewrites the table of icon names in ART_GUIDE.md from the game's own list of abilities."""
import re
h=open('scripts/heroes.gd').read();g=open('ART_GUIDE.md').read()
D={}
for m in re.finditer(r'\n\t"(\w+)": \{"name": "([^"]+)"(.*?)\n\t\}',h,re.S):
    D[m[1]]=(m[2],{k:v for k,v in re.findall(r'"(fire|alt|shift|e|q)": \{"name": "([^"]+)"',m[3])},m[3])
a=g.index('| Fighter |');b=g.index('![The current icons]')
T='| Fighter | Left mouse | Right mouse | Shift | E | Q |\n|---|---|---|---|---|---|\n'
for n in re.search(r'const ORDER := \[(.*?)\]',h,re.S)[1].replace('\n','').replace('\t','').replace('"','').split(','):
    n=n.strip();nm,s,_=D[n];T+=f'| {nm} | '+' | '.join(f'`{n}_{k}` {s[k]}' for k in('fire','alt','shift','e','q'))+' |\n'
g=g[:a]+T+'\nTwo more, shared by everyone: `melee` and `fall` (down a pit). These pictures also tell who fell to what, in the corner and on the screen after a fall.\n\n'+g[b:]
open('ART_GUIDE.md','w').write(g)
