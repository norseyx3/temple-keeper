"""Rewrites the table of icon names in ART_GUIDE.md from the game's own list of abilities."""
import re
h=open('scripts/heroes.gd').read();g=open('ART_GUIDE.md').read();D={}
for b in re.split(r'\n\t(?="\w+": \{)',h)[1:]:
    m=re.match(r'"(\w+)": \{\s*"name": "([^"]+)"',b)
    if m:D[m[1]]=(m[2],dict(re.findall(r'"(fire|alt|shift|e|q)": \{"name": "([^"]+)"',b)))
a=g.index('| Fighter |',g.index('## Ability icons'));b=g.index('![The current icons]')
T='| Fighter | Left mouse | Right mouse | Shift | E | Q |\n|---|---|---|---|---|---|\n'
for n in re.search(r'const ORDER := \[(.*?)\]',h,re.S)[1].replace('"','').split(','):
    n=n.strip();nm,s=D[n];T+=f'| {nm} | '+' | '.join(f'`{n}_{k}` {s[k]}' for k in('fire','alt','shift','e','q'))+' |\n'
g=g[:a]+T+'\nTwo more, shared by everyone: `melee` and `fall` (down a pit). These pictures also tell who fell to what, in the corner and on the screen after a fall.\n\n'+g[b:]
open('ART_GUIDE.md','w').write(g)
