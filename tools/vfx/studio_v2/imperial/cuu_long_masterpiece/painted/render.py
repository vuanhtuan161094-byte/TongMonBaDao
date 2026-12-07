"""Painted RGBA assets + actual OpenGL GLSL + 2D deformable mesh choreography."""
from gl_base import *
import production_motion as m
from math import atan2
A=P/'assets'; names=['head','torso','mane','tail','cloud','water','vortex','lightning','wisps','seal','core','spear','impact','torso_straight']
textures={n:texture(A/(n+'.png')) for n in names};sizes={n:Image.open(A/(n+'.png')).size for n in names}
bg=texture(P/'jade_ground.png');actor=texture(P/'actor_preview.png')
WHITE=(1.,1.,1.); BLUE=(.16,.65,1.); GOLD=(1.,.68,.24)
TINTS=[(.76,.94,1.0),(.58,1.0,.92),(.85,.85,1.),(.78,.95,1.),(.70,1.,.88),(.80,.88,1.),(.92,.99,1.),(.74,.91,1.),(.88,.99,1.)]
def state(mode,opacity,tint,tex=None):
 G.glUniform1i(loc['mode'],mode);G.glUniform1f(loc['opacity'],max(0.,min(1.,opacity)));G.glUniform3f(loc['tint'],*tint)
 if tex is not None:G.glBindTexture(0x0DE1,tex)
def vert(xy,uv):G.glTexCoord2f(float(uv[0]),float(uv[1]));G.glVertex2f(float(xy[0]/640-1),float(1-xy[1]/360))
def quad(c,w,h,mode,opacity=1.,tint=WHITE,tex=None,angle=0.,flip=False):
 if opacity<.002 or w<.1 or h<.1:return
 state(mode,opacity,tint,tex);cx,cy=c;cs=cos(angle);sn=sin(angle);G.glBegin(7)
 for x,y,s,v in [(-w/2,-h/2,0,0),(w/2,-h/2,1,0),(w/2,h/2,1,1),(-w/2,h/2,0,1)]:vert((cx+x*cs-y*sn,cy+x*sn+y*cs),(1-s if flip else s,v))
 G.glEnd()
def art(n,c,w,opacity=1.,angle=0.,mode=6,tint=WHITE,flatten=1.,flip=False):quad(c,w,w*sizes[n][1]/sizes[n][0]*flatten,mode,opacity,tint,textures[n],angle,flip)
def unit(v):return v/max(1e-7,float(np.linalg.norm(v)))
def resample(p,n=64):
 p=np.asarray(p);s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))];keep=np.r_[True,np.diff(s)>1e-4];s=s[keep];p=p[keep]
 if len(s)<2:return np.repeat(p[-1][None,:],n,axis=0),0.
 q=np.linspace(0,s[-1],n);return np.stack([np.interp(q,s,p[:,i]) for i in (0,1)],axis=1),float(s[-1])
def strip(pts,width,opacity,mode=6,tex=None,tint=WHITE,profile=None):
 if opacity<.002:return
 p=np.asarray(pts);v=np.gradient(p,axis=0);l=np.maximum(.001,np.linalg.norm(v,axis=1));norm=np.stack([-v[:,1]/l,v[:,0]/l],axis=1)
 state(mode,opacity,tint,tex);G.glBegin(5)
 for k,xy in enumerate(p):
  a=k/(len(p)-1);w=width*(profile(a) if profile else (.22+.78*a**.55));vert(xy-norm[k]*w,(a,0));vert(xy+norm[k]*w,(a,1))
 G.glEnd()
def ribbon(n,p,w,o,tint=WHITE,profile=None):strip(p,w,o,6,textures[n],tint,profile)
def angle(v):return atan2(float(v[1]),float(v[0]))
def light(c,w,h,o,tint=BLUE):
 G.glBlendFunc(1,1);quad(c,w,h,2,o,tint);G.glBlendFunc(1,0x0303)
def dragon(j,t,single=False):
 vis=m.visible(j,t)
 if vis<.004:return
 pts,length=resample(m.points(j,t),76)
 p=pts[-1];d=unit(p-pts[-4]);
 if np.linalg.norm(d)<.1:d=m.AXIS
 if j==8 and t>=4.22:d=unit(d*(1-m.ease(4.22,4.78,t))+m.AXIS*m.ease(4.22,4.78,t))
 scale=(1.0+.30*(j==8));headw=(118+10*(j//3))*scale
 if j==8:headw+=80*m.ease(3.7,4.9,t)+40*m.ease(5.3,5.8,t)
 headw*=.66+.34*m.ease(m.birth(j),m.birth(j)+.9,t)
 # Never render a giant detached head in the birth phase.
 headw*=min(1.,.45+length/95.)
 neck=p-d*headw*.17
 # Body ends behind jaw; blend the terminal texture beneath the painted neck.
 pts=pts+(neck-p)[None,:]*np.linspace(0,1,len(pts))[:,None]**2
 pts,length=resample(pts,76)
 tint=TINTS[j];w=headw*.225
 if length>6:
  # Colored atmospheric volume behind opaque scale belt; soft, not neon wire.
  G.glBlendFunc(1,1);strip(pts,w*2.2,vis*.47,5,None,(.07,.43,.83));G.glBlendFunc(1,0x0303)
  ribbon('cloud',pts,w*1.22,vis*.28,tint)
  ribbon('water',pts,w*1.5,vis*.45,tint)
  # Single continuous mesh samples one straightened torso texture; tail overlaps soft neck and belt edges.
  a=pts[:34];b=pts[27:];ribbon('tail',a,w*.89,vis*.93,tint,lambda u:.20+.80*u**.68)
  ribbon('torso_straight',b,w*.91,vis*.99,tint,lambda u:.72+.28*u)
  # Long painted hair deforms with the body, animated UVs in GLSL.
  off=np.gradient(pts,axis=0);norm=np.stack([-off[:,1],off[:,0]],axis=1)/np.maximum(.01,np.linalg.norm(off,axis=1))[:,None]
  mane=pts-norm*w*.53; ribbon('mane',mane,w*.49,vis*.60,tint)
  if length>110:ribbon('wisps',pts[:48],w*1.15,vis*.21,tint)
 # Keep dorsal silhouette upright, with horizontal mirror on leftward motion.
 th=angle(d);flip=d[0]<0
 if flip:th=angle(-d)
 th=max(-1.05,min(1.05,th))
 # Head source anchor is the left-neck area; the dragon's snout leads by about 45% width.
 art('head',neck+d*headw*.15,headw,vis,th,6,tint,flip=flip)
 if j==8 and t>4.45:light(neck,headw*.90,headw*.7,vis*.16,(.18,.62,1.))
def draw(t,single=False,isolated=False):
 G.glUniform1f(loc['time'],t);G.glClearColor(.025,.045,.066,0. if isolated else 1.);G.glClear(0x4000)
 if not isolated:
  quad((640,360),1280,720,0,1,tex=bg)
 q=m.ease(0,.6,t)*(1-m.ease(6.8,7.96,t))
 if not single:
  light(m.CAST,330,164,q*.29,(.10,.57,.85));light(m.FOCUS+[0,120],850,270,q*.18,(.09,.38,.74))
  # Formation texture is painted front-on; flatten to 25:13 ground aspect after correcting the cropped proportions.
  form=m.ease(.04,.65,t)*(1-m.ease(5.2,6.8,t));quad(m.CAST,270,140.4,6,form*.65,WHITE,textures['seal'],.06*sin(t))
  quad(m.FOCUS+[0,155],580,301.6,6,form*.16,WHITE,textures['seal'],-.09*sin(t))
 if not isolated:quad(m.CAST+[0,-42],60,88,0,1,tex=actor)
 if not single:
  ch=m.ease(.0,.45,t)*(1-m.ease(4.7,5.3,t))
  if ch>.003:
   art('vortex',m.START,135+35*sin(t*1.5),ch*.64,-t*.9,7)
   for k in range(18):
    th=2*pi*k/18+t*1.1;a=(k*.173+t*.46)%1.;r=160*(1-a)+12;pp=m.CAST+[r*cos(th),r*.52*sin(th)-30-42*a];light(pp,8+9*a,8+9*a,ch*(.15+.29*a),GOLD if k%4==0 else BLUE)
  gather=m.ease(3.74,4.62,t)*(1-m.ease(5.27,5.49,t))
  if gather>.003:
   c=m.FOCUS-m.AXIS*22*m.ease(4.8,5.25,t)
   art('vortex',c,400*(1-.44*m.ease(4.3,5.28,t)),gather*.65,-t*1.6,7)
   art('core',c,100+105*m.ease(4.1,4.86,t),gather*.9,t*1.1,7);light(c,290,235,gather*.27,BLUE)
   for k in range(9):
    a=np.linspace(0,1,33);th=2*pi*k/9+t*2.0+(1-a)*1.5;r=(1-a)*(210-98*m.ease(4.3,5.2,t));p=c+np.stack([r*np.cos(th),r*.73*np.sin(th)],1);strip(p,9,gather*.46,3,None,GOLD if k%3==0 else BLUE,lambda u:.15+.85*sin(pi*u)**.5)
 for j in ([8] if single else sorted(range(9),key=lambda j:(j==8,m.pos(j,t)[1]))):
  if not single and j==8 and 5.26<t<6.64:continue
  dragon(j,t,single)
 if not single:
  peak=m.ease(5.26,5.43,t)*(1-m.ease(6.00,6.64,t));line=np.linspace(m.START,m.END,90);th=angle(m.AXIS);L=np.linalg.norm(m.END-m.START)
  if peak>.003:
   # Exact line-shaped release, no additional gameplay projectile.
   G.glBlendFunc(1,1);strip(line,96,peak*.54,5,None,BLUE,lambda u:.18+.82*sin(pi*u)**.4);G.glBlendFunc(1,0x0303)
   quad((m.START+m.END)/2,L*1.03,175,7,peak*.84,WHITE,textures['spear'],th)
   for side in [-1,1]:
    a=np.linspace(0,1,len(line));p=line+m.NORMAL[None,:]*(side*55*np.sin(pi*a)*np.sin(a*2.9*pi-t*5))[:,None];ribbon('water',p,23,peak*.58,WHITE,lambda u:.18+.82*sin(pi*u)**.6)
   art('lightning',(m.START+m.END)/2,L*.81,peak*.50,th,7)
  if 5.26<t<6.64:
   dragon(8,t)
  hit=m.ease(5.74,5.98,t)*(1-m.ease(6.26,6.91,t))
  if hit>.003:
   art('impact',m.END+[-26,-34],230+175*m.ease(5.76,6.45,t),hit,.08,7);light(m.END,320,220,hit*.42,GOLD)
  fade=m.ease(6.1,6.42,t)*(1-m.ease(7.1,7.98,t))
  if fade>.003:
   for k in range(6):
    u=(k+.5)/6;pp=m.START+(m.END-m.START)*u+m.NORMAL*(18+44*(t-6.1))*sin(k*2.1);art('wisps',pp,125+65*sin(k*1.6)**2,fade*.5,th+.12*sin(k+t),7)
   art('cloud',m.END+[-56,18],250,fade*.45,.06,7)
 G.glFinish();arr=np.empty((H,W,3),np.uint8);G.glPixelStorei(0x0D05,1);G.glReadPixels(0,0,W,H,0x1907,0x1401,arr.ctypes.data_as(C.c_void_p));return np.ascontiguousarray(arr[::-1])
def render(name,ts,single=False):
 enc=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-c:v','libx264','-preset','ultrafast','-threads','3','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(P/name)],stdin=subprocess.PIPE)
 keys={36:'charge',120:'flight',180:'orbit',234:'converge',306:'hold',345:'release',365:'impact',396:'fade',479:'clear'}
 for k,t in enumerate(ts):
  frame=draw(float(t),single);enc.stdin.write(frame.tobytes())
  if not single and k in keys:Image.fromarray(frame).resize((1280,720),Image.Resampling.LANCZOS).save(P/'stills'/(keys[k]+'.jpg'),quality=94)
  if k%60==0:print(name,k,flush=True)
 enc.stdin.close();assert enc.wait()==0
if __name__=='__main__':
 if '--still' in sys.argv:
  for t in [1.7,2.8,3.9,4.9,5.75,6.15,6.7]:Image.fromarray(draw(t)).resize((1280,720)).save(P/('check_'+str(t)+'.jpg'),quality=94)
  Image.fromarray(draw(2.8,True)).resize((1280,720)).save(P/'single_review.jpg',quality=95)
 elif '--single' in sys.argv:render('single_dragon.mp4',np.linspace(1.5,4.5,180,endpoint=False),True)
 else:render('master.mp4',np.arange(480)/60.)
