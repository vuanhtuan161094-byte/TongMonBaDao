"""Run inside the private R17 bake workspace with R18 directory as argument."""
import sys,struct
from pathlib import Path
import numpy as np
from scipy.spatial.transform import Rotation,Slerp
from PIL import Image
from io import BytesIO
from build import sizes
from render import render
order=[0,14,13,12,2,3,1,15,4,5,6,7,8,9,10,11]
edges=list(dict.fromkeys(list(zip(order,order[1:]))+[(a,b) for a in [1,3] for b in [1,3,4,5,6,7,8,15] if a!=b]+[(a,1) for a in [4,5,6,7,8,9,10,15]]))
root=Path(sys.argv[1])
def read(n):
 t=sum(sizes[:9])
 return np.memmap(f'data/{n}.poses',dtype='f',mode='r').reshape(-1,t+(sizes[10] if n==14 else 281 if n==13 else 0),3)[:,:t]
clips=list(map(read,range(16)))
def between(a,b):
 A=clips[a][-1].astype(float)
 B=clips[b][0].astype(float)
 blade=slice(10556,10837)
 x=A[blade];y=B[blade]
 r=Rotation.align_vectors(y-y[0],x-x[0])[0]
 interp=Slerp([0,1],Rotation.from_matrix([np.eye(3),r.as_matrix()]))
 for j in range(5):
  t=(j+1)/6;t=t*t*(3-2*t)
  v=A*(1-t)+B*t
  v[blade]=interp(t).apply(x-x[0])+v[blade][0]
  yield np.split(v.astype('f'),np.cumsum(sizes[:8]))
if __name__=='__main__':
 k=int(sys.argv[2])
 for z,(a,b) in enumerate(edges):
  with open(root/f'{20+z:02}_{k}.bin','wb') as f:
   f.write(struct.pack('<HH',176,5))
   for pos in between(a,b):
    img=Image.fromarray(render(pos,-45*k,16,0,.75,640/176,768,640,2))
    l,t,r,bottom=img.getbbox()
    assert min(l,t,768-r,640-bottom)>=2
    buf=BytesIO();img.crop((l-2,t-2,r+2,bottom+2)).save(buf,'WEBP',quality=97,method=1)
    raw=buf.getvalue()
    f.write(struct.pack('<hhI',l-386,t-454,len(raw)));f.write(raw)
 if k==0:(root/'edges.txt').write_text(str([a*16+b for a,b in edges]))
