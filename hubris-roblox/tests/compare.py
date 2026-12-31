import sys,collections
a=open(sys.argv[1]).read().split('\n');b=open(sys.argv[2]).read().split('\n')
bad=collections.OrderedDict();n=0
def same(x,y):
    if x==y: return True
    for p,q in zip(x.split(),y.split()):
        if p==q: continue
        try:
            if abs(float(p)-float(q))>0.06: return False
        except ValueError: return False
    return len(x.split())==len(y.split())
for x,y in zip(a,b):
    n+=1
    if not same(x,y): bad.setdefault(x.split()[0],[]).append((x,y))
print(f"{n} lines, {sum(map(len,bad.values()))} differ, in {len(bad)} abilities (lengths {len(a)} {len(b)})")
for k,l in bad.items(): print(k,len(l));print('  godot',l[0][0]);print('  luau ',l[0][1])
