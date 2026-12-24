from build import *
from render import render
from PIL import Image
import sys
n=int(sys.argv[1])
ids=list(range(9))+([9,10] if n==14 else [11] if n==13 else [])
if n==13:src[9]=src[11]
a=np.memmap(f'data/{n}.poses',dtype='f',mode='r').reshape(-1,sum(sizes[k] for k in ids if k!=9),3)
if n==14:deer=np.fromfile('data/deer.bin','f').reshape(13,-1,3)
W,H=(320,256) if n==14 else (304,224) if n==13 else (240,192)
sheet=Image.new('RGBA',(W*12,H*((len(a)+11)//12)))
for i,v in enumerate(a):
 pos=list(np.split(v,np.cumsum([sizes[k] for k in ids if k!=9])[:-1]))
 if n==14:
  j=i-56
  pos.insert(9,mix(deer[0],deer[1+j%12],curve(min(j,119-j)/12)))
 angle=63 if n==14 else 56 if n in (13,15) else 36
 img=Image.fromarray(render(pos,angle,18,0,(H/2-32)/74,H/74,W,H,3))
 x,y,r,b=img.getbbox()
 if min(x,y,W-r,H-b)<1: print('EDGE',n,i,x,y,r,b,flush=True)
 sheet.paste(img,(i%12*W,i//12*H))
sheet.save(f'sheets/{n}.webp',quality=93,method=4)
