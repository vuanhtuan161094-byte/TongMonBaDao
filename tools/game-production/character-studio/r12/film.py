from actor import *
import subprocess,sys
angles=[39,26,53,61,-25,-25,-25,34,-39,12,41,-49]
spans=[2.04,2.025,2.03,2.1,2.45,2.45,2.45,2.4,2.4,2.1,2.045,2.31]
n=int(sys.argv[1]);L=lengths[n]
out=Path('takes');out.mkdir(exist_ok=True)
def camera(n,i):
  t=i/(L-1)
  span=spans[n]
  angle=angles[n]
  tilt=11 if n!=11 else 24
  cx=-.02;cz=.795
  if n==0:angle=39-16*t;cx=-.11
  if n==1:angle=26+18*t
  if n in [4,5,6]:cz=.91
  if n==7:cz=.89
  if n==8:cz=.91
  if n==9:cx=-.303
  if n==11:cx=-.30*ramp(t,.33,.81);cz=.753-.44*ramp(t,.36,.82)
  return angle,tilt,cx,cz,span
fps=60
def pipe(name):
 return subprocess.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','1280x720','-r','60','-i','-','-c:v','libx264','-threads','2','-preset','veryfast','-crf','13','-pix_fmt','yuv420p','-an',str(out/(name+'.mp4'))],stdin=subprocess.PIPE)
movie=pipe('%02d'%n)
audit=[];cache=[]
for i in range(L):
 pos=frame(n,i);angle,tilt,cx,cz,span=camera(n,i)
 a,b=np.radians([angle,tilt]);right=np.array([np.cos(a),np.sin(a),0]);up=np.array([-np.sin(a)*np.sin(b),np.cos(a)*np.sin(b),np.cos(b)])
 p=np.concatenate(pos)
 screen=(p@np.stack([right,up],1)-[cx,cz])/span
 margin=(np.array([8/9,.5])-np.abs(screen)).min(0)
 assert np.isfinite(p).all()
 audit.append([i,*margin,float(pos[5][:,2].min()),float(np.linalg.norm(pos[5][0]-pos[5][90]))])
 cache.append(p.astype('f'))
 movie.stdin.write(render(pos,angle,tilt,cx,cz,span,1280,720,2).tobytes())
movie.stdin.close();assert movie.wait()==0
np.save(out/('%02d.npy'%n),np.stack(cache))
np.savetxt(out/('%02d.csv'%n),audit,delimiter=',')
print(n,L,np.min(audit,0),flush=True)
