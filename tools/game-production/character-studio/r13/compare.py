from actor import *
import subprocess,sys
# Two renders use the same camera, lens, lighting, scale and sample index.
angles=[29,20,54,68,-25,-25,-25,32,-39,14,41,-49]
splits=np.cumsum([3859,619,153,5633,292,281,240,240])
def pair(n):
 return [np.load(folder+'/%02d.npy'%n,mmap_mode='r') for folder in ['../r12/takes','out']]
def projection(angle,tilt):
 a,b=np.radians([angle,tilt])
 return np.array([[np.cos(a),np.sin(a),0],[-np.sin(a)*np.sin(b),np.cos(a)*np.sin(b),np.cos(b)]]).T
def movie(j,test=False):
 n=[*range(12),1,4,3,11][j]
 P=pair(n)
 a=angles[n];tilt=11 if n!=11 else 27
 frames=list(range(lengths[n]))
 if j>=12:
  a=[-56,-18,63,-48][j-12]
  frames=[list(range(34,130)),list(range(5,56)),list(range(94,132))+list(range(54)),list(range(89,152))][j-12]
  if j==15:tilt=34
 proj=projection(a,tilt)
 if j<12:
  bounds=[]
  for pairn in (range(4,7) if n in [4,5,6] else [n]):
   for p in pair(pairn):
    v=p@proj;bounds.append([v.min((0,1)),v.max((0,1))])
  lo=np.min(bounds,0)[0];hi=np.max(bounds,0)[1]
  cx,cz=(lo+hi)/2
  span=max((hi-lo)*[1.065,1.12])
  print(j,'span',span,cx,cz,flush=True)
 if not test:
  pipe=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-s','1440x702','-pix_fmt','rgb24','-r','60','-i','-','-c:v','libx264','-threads','2','-preset','veryfast','-crf','13','-pix_fmt','yuv420p',f'out/v{j:02d}.mp4'],stdin=subprocess.PIPE)
 for k,i in enumerate(frames):
  if test and k!=len(frames)//2:continue
  if j>=12:
   if j in [12,15]:
    ids=np.array(labels['R_arm']);ids=ids[V[ids,2]<.84]
    center=np.mean([p[i,ids].mean(0) for p in P],0);span=.35 if j==12 else .83
    if j==15:center+=[.025,.054,.077]
   elif j==13:
    center=np.mean([p[i,4631:10264].mean(0) for p in P],0)+[-.06,0,-.16];span=.92
   else:center=np.array([0.,0.,.29]);span=1.09
   cx,cz=center@proj
  w,h=(360,351) if test else (720,702)
  imgs=[render(np.split(p[i],splits),a,tilt,cx,cz,span,w,h,2) for p in P]
  combined=np.concatenate(imgs,1)
  if test:save('look%02d'%j,combined)
  else:pipe.stdin.write(combined.tobytes())
 if not test:pipe.stdin.close();assert pipe.wait()==0
if __name__=='__main__':
 if sys.argv[1]=='test':
  for j in range(16):movie(j,True)
 else:movie(int(sys.argv[1]))
