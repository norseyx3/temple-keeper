import sys,re,collections
def load(fs):
    t=collections.defaultdict(lambda:[0]*6)
    for f in fs:
        for l in open(f):
            if 'matches' in l: print(f,l.strip())
            m=re.match(r"(\w+)\s+n\s+(\d+)\s+won\s+(\d+)%\s+dmg\s+(\d+)\s+heal\s+(\d+)\s+kills\s+([\d.]+)\s+falls\s+([\d.]+)",l)
            if m:
                n=int(m[2]);x=t[m[1]];x[0]+=n
                for i,v in enumerate(m.groups()[2:]):x[i+1]+=float(v)*n
    return t
a,b=load(sys.argv[1].split(',')),load(sys.argv[2].split(','))
print(f"{'':13}   godot: n won dmg heal kills falls   |  roblox")
for h in b: print(f"{h:13}",*(f"{x[0]:4} {x[1]/max(1,x[0]):4.0f}% {x[2]/max(1,x[0]):5.0f} {x[3]/max(1,x[0]):5.0f} {x[4]/max(1,x[0]):4.1f} {x[5]/max(1,x[0]):4.1f}  |" for x in (a[h],b[h])))
