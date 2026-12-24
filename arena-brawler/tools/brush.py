# The short downward dabs on everything the game shapes by itself (animals, helpers, what is thrown): one grey picture that repeats without a seam.
# Run: python3 tools/brush.py      (writes art/effects/brush.png)
import os
import numpy as np
from PIL import Image
N=256;R=np.random.default_rng(7);a=np.full((N,N),.86);y,x=np.mgrid[0:N,0:N]
for k in range(520):
    cx,cy=R.uniform(0,N,2);w,h=R.uniform(4,8),R.uniform(16,34);dx=(x-cx+N/2)%N-N/2;dy=(y-cy+N/2)%N-N/2;dx=dx-dy*R.uniform(-.18,.18)
    r=w*np.clip(1-(dy/h)*.8,0,1.6)*.6;m=np.clip((r-np.abs(dx))/1.6,0,1)*np.clip((h-np.abs(dy))/3,0,1);under=np.clip((dy-h*.55)/(h*.45),0,1);t=R.uniform(.8,1.)-.2*under;a=a*(1-m*.8)+m*.8*t
Image.fromarray((np.clip(a,0,1)*255).astype("uint8"),"L").save(os.path.join(os.path.dirname(os.path.abspath(__file__)),"../art/effects/brush.png"))
