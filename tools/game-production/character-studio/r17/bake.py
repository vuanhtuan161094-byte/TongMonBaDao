from build import *
from render import lib,ptr,ct
from PIL import Image,ImageFilter
from io import BytesIO
import struct,sys
P=176
tilt=np.radians(16)
def draw(k,v):
 d=src[k];f=d['F'];uv=d['uv'];tex=d['tex']
 v=np.ascontiguousarray(v,'f')
 lib.draw(len(v),ptr(v),len(f),ptr(f),ptr(uv),tex.shape[1],tex.shape[0],ptr(tex),k)
def bake(n,k,test=False):
 ids=list(range(9))+([10] if n==14 else [11] if n==13 else [])
 groups=[sizes[i] for i in ids]
 a=np.memmap(f'data/{n}.poses',dtype='f',mode='r').reshape(-1,sum(groups),3)
 angle=-k*np.pi/4
 right=np.array([np.cos(angle),np.sin(angle),0],'f')
 up=np.array([-np.sin(angle)*np.sin(tilt),np.cos(angle)*np.sin(tilt),np.cos(tilt)],'f')
 if n==14:
  deer=np.memmap('data/deer.bin',dtype='f',mode='r').reshape(13,-1,3)
 filename=Path(f'pack/{n:02}_{k}.bin')
 if not test and filename.exists() and filename.stat().st_mtime > max(Path(f"data/{n}.poses").stat().st_mtime,Path("ink.so").stat().st_mtime,Path(__file__).stat().st_mtime):return
 f=open(str(filename)+'.tmp','wb')
 f.write(struct.pack('<HH',P,len(a)))
 last=None
 for i in ([len(a)//2] if test else range(len(a))):
  v=a[i]
  pos=np.split(v,np.cumsum(groups)[:-1])
  if n==14:
   x,y,w,h=-372,-546,744,702
  else:
   X=v@right;Y=v@up
   x=int(np.floor(P*X.min()))-6;y=int(np.floor(-P*Y.max()))-6
   w=int(np.ceil(P*X.max()))+6-x;h=int(np.ceil(-P*Y.min()))+6-y
  lib.init(w*2,h*2,*map(ct.c_float,[angle,tilt,2*P,(x+w*.5)/P,-(y+h*.5)/P]))
  if n==14:
   j=i-56
   if j<=0 or j>=119:
    if last=='rest':lib.restore()
    else:draw(9,deer[0]);lib.snapshot();last='rest'
   else:
    draw(9,mix(deer[0],deer[1+j%12],curve(min(j,119-j)/12)))
  for g,b in zip(ids,pos):draw(g,b)
  buf=np.empty((h,w,4),np.uint8);lib.finish(ptr(buf),2)
  img=Image.fromarray(buf)
  l,t,r,b=img.getbbox()
  assert min(l,t,w-r,h-b)>1,(n,k,i,l,t,w-r,h-b)
  img=img.crop((l-2,t-2,r+2,b+2))
  if test:img.save(f's{n}_{k}.png');continue
  stream=BytesIO();img.save(stream,'WEBP',quality=97,method=1)
  raw=stream.getvalue()
  f.write(struct.pack('<hhI',x+l-2,y+t-2,len(raw)));f.write(raw)
 f.close()
 if not test:Path(str(filename)+'.tmp').replace(filename)
if __name__=='__main__':
 for job in sys.argv[1:]:
  p=job.split(':');bake(int(p[0]),int(p[1]),len(p)>2)
