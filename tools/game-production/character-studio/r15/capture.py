from build import *
from render import render,ct,lib,save
import sys,subprocess
def batch(n,test):
 ids=list(range(9))+([9,10] if n==14 else [11] if n in (13,15) else [])
 groups=[sizes[k] for k in ids]
 if n in (13,15):src[9]=src[11]
 a=np.memmap(f'out/{n}.bin',dtype='f',mode='r').reshape(-1,5+sum(groups)*3)
 if not test:
  pipe=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-s','1280x720','-pix_fmt','rgb24','-r','30','-i','-','-c:v','libx264','-threads','2','-preset','veryfast','-crf','14','-pix_fmt','yuv420p',f'out/v{n:02d}.mp4'],stdin=subprocess.PIPE)
 for f in (np.linspace(0,len(a)-1,9,dtype=int) if test else range(len(a))):
  row=a[f]
  pos=np.split(row[5:].reshape(-1,3),np.cumsum(groups)[:-1])
  lib.stage(ct.c_float(f/30),ct.c_float(n))
  img=render(pos,*row[:5],*([384,216,1] if test else [1280,720,2]))
  if test:save(f'p{n}_{f:03}',img)
  else:pipe.stdin.write(img.tobytes())
 if not test:pipe.stdin.close();assert pipe.wait()==0
batch(int(sys.argv[1]),len(sys.argv)>2)
