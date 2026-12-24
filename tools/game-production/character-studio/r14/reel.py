from actor import *
import sys,subprocess
def shot(n,i,small=False):
 if n==14:import stag
 t=i/lengths[n]
 q=frame(n,i)
 a=[38,31,53,64,-37,-37,-37,34,-48,18,37,-49,23,59,63,58][n]
 cx=-.03;cz=.79;tilt=10
 span=[1.94,1.98,2.01,2.03,2.47,2.47,2.47,2.75,2.62,2.1,2.04,2.22,1.39,3.08,3.09,2.55][n]
 if n in (0,1):a-=24*t
 if n in (4,5,6,7,8):cz=.91
 if n==7:cz=1.03
 if n==9:cx=-.30
 if n==11:cx=-.30*ramp(t,.33,.81);cz=.75-.43*ramp(t,.36,.82);tilt=25
 if n==12:cz=.433;tilt=12;a=34-60*t;span=1.52-.12*math.sin(t*np.pi)
 if n==13:cz=1.13;tilt=13;a=74-39*math.sin(t*np.pi);cx=-.05
 if n==15:cx=-.60-.55*bump(t,.33,.56,.84);cz=.96;tilt=9;a=49+10*t
 if n==14:cz=1.30;tilt=8;a=85-17*math.sin(t*np.pi);cx=.0
 from render import lib,ct
 lib.stage(ct.c_float(i/60),ct.c_float(n))
 return render(q,a,tilt,cx,cz,span,480 if small else 1280,270 if small else 720,1 if small else 2)
if __name__=='__main__':
 n=int(sys.argv[1])
 if n<0:
  for j,k in enumerate([12,13,14,4,7,8]):
   for f,t in enumerate([.08,.42,.73]):save('p%02d'%(3*j+f),shot(k,int(lengths[k]*t),True))
 else:
  movie=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-s','1280x720','-pix_fmt','rgb24','-r','30','-i','-','-c:v','libx264','-threads','2','-preset','veryfast','-crf','14','-pix_fmt','yuv420p',f'out/v{n:02d}.mp4'],stdin=subprocess.PIPE)
  for i in range(0,lengths[n],2):movie.stdin.write(shot(n,i).tobytes())
  movie.stdin.close();assert movie.wait()==0
