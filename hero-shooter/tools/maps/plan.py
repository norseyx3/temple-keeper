# plan.py MAP OUT.png : a flat plan of a map from its letters, to talk about or draw on
import re,sys
from PIL import Image,ImageDraw,ImageFont
import os
s=open(os.path.dirname(os.path.abspath(__file__))+'/../../scripts/maps.gd').read()
a=s.index('\t"%s": {'%sys.argv[1]); a=s.index('"rows": [',a); rows=re.findall(r'"([^"]+)"',s[a+7:s.index('],',a)])
C={'#':(38,40,52),'.':(196,190,178),',':(214,192,150),'_':(120,24,18),'2':(128,112,196),'3':(180,150,250),'4':(158,130,224),'5':(196,170,255),'p':(150,146,140),'1':(150,146,140),'A':(255,210,80),'S':(80,150,240),'s':(120,180,245),'s':(120,180,245),'~':(90,170,220),'b':(110,84,60),'B':(110,84,60),'c':(60,60,60),'T':(60,60,60),'J':(120,240,220),'h':(90,220,110),'H':(90,220,110)}
k=20; W=len(rows[0]);H=len(rows); im=Image.new('RGB',(W*k,H*k+70),(38,40,52)); d=ImageDraw.Draw(im)
f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',22)
for r,l in enumerate(rows):
    for c,ch in enumerate(l):
        x,y=c*k,r*k
        if ch in '^v<>':
            d.rectangle([x,y,x+k-1,y+k-1],fill=(168,150,206))
            for i in range(0,k,5): d.line([x+i,y,x+i,y+k] if ch in '<>' else [x,y+i,x+k,y+i],fill=(110,92,150),width=2)
        elif ch in 'cTJhHbB3' and ch!='3':
            under='2' if ch=='B' else '.'; d.rectangle([x,y,x+k-1,y+k-1],fill=C[under])
            (d.rectangle if ch in 'bB' else d.ellipse)([x+2,y+2,x+k-3,y+k-3],fill=C[ch])
        else: d.rectangle([x,y,x+k-1,y+k-1],fill=C.get(ch,(196,190,178)))
for q in re.findall(r'\[([\d., -]+)\]',(re.findall(r'"decks": \[(.*?)\]\]',s[s.index('\t"%s": {'%sys.argv[1]):a]+']]') or [''])[0]+']'):   # bridges
    c0,r0,c1,r1,w=map(float,q.split(',')); d.line([(c0+.5)*k,(r0+.5)*k,(c1+.5)*k,(r1+.5)*k],fill=(70,190,120),width=int(w*k/2))
for m in sys.argv[3:]:
    t,c,r=m.split('@')[0],*map(float,m.split('@')[1].split(',')); w=d.textlength(t,font=f); d.rectangle([c*k-w/2-6,r*k-4,c*k+w/2+6,r*k+28],fill=(20,20,28)); d.text((c*k-w/2,r*k),t,font=f,fill=(255,255,255))
x=16
for t,q in [('floor',C['.']),('high ground',C['2']),('higher',C['3']),('stairs',(168,150,206)),('pit',C['_']),('cover',C['b']),('column',C['c']),('spring',C['J']),('healing',C['h']),('spawn',C['S'])]:
    d.rectangle([x,H*k+22,x+24,H*k+46],fill=q); d.text((x+32,H*k+22),t,font=f,fill=(235,235,235)); x+=48+d.textlength(t,font=f)
im.save(sys.argv[2])
