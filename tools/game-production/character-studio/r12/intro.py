from actor import *
import subprocess,sys
cache=np.load('takes/01.npy',mmap_mode='r')
def shot(i,w,h):
 t=ramp(i,0,107)
 q=np.split(cache[i+35],np.cumsum([3859,619,153,5633,292,281,240,240]))
 return render(q,6+38*t,6,-.185,1.2,1.06+.12*t,w,h,2)
if len(sys.argv)>1:
 for i in [0,54,107]:save('intro'+str(i),shot(i,640,360))
else:
 movie=subprocess.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','1280x720','-r','60','-i','-','-c:v','libx264','-threads','2','-preset','veryfast','-crf','13','-pix_fmt','yuv420p','-an','takes/intro.mp4'],stdin=subprocess.PIPE)
 for i in range(108):movie.stdin.write(shot(i,1280,720).tobytes())
 movie.stdin.close();assert movie.wait()==0
