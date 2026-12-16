"""Standalone F10 art study. Python 3.11+, Pillow, numpy and ffmpeg.
Run python f10.py from this folder. No game hooks. R2 card clock in seconds.
"""
from PIL import Image,ImageDraw,ImageFilter
from pathlib import Path
import numpy as np, subprocess as sp, random, multiprocessing as mp
from math import *
root=Path(__file__).resolve().parent
assets=root.parent/'modular_r2'/'masters'
def crop(file,i):
 im=Image.open((assets if assets.exists() else root)/file).convert('RGBA')
 x,y=i%4,i//4
 return im.crop(tuple(round(v*im.width/4) for v in (x,y,x+1,y+1)))
star,ice,shard,gold=[crop('AT01_ENERGY.png',10),crop('AT01_ENERGY.png',11),crop('AT06_IMPACT.png',13),crop('AT06_IMPACT.png',12)]
W,H=1280,720
A,B,C=.55,1.30,1.70
def sat(x):return max(0,min(1,x))
def ease(x):
 x=sat(x);return x*x*(3-2*x)
def polar(a,r):return complex(cos(a),sin(a))*r
def xy(z):return (round(z.real),round(z.imag))
def project(z,h=0):return 838+437j+z.real+1j*(z.imag*.62-h)
def bg():
 y,x=np.indices((H,W));rng=np.random.default_rng(45)
 v=np.exp(-((x-680)**2+(y-290)**2)/260000)+rng.normal(0,.018,(H,W))
 for n in [8,20,48,99]:
  v+=np.asarray(Image.fromarray(rng.normal(0,.073,(n,n)).astype('f')).resize((W,H)))
 b=Image.fromarray(np.clip(4+v[:,:,None]*[17,31,51],0,255).astype('uint8'))
 d=ImageDraw.Draw(b,'RGBA')
 for i in range(-13,14):
  for s in [1,-1]:
   x=838+i*146
   d.line((x-705*s,0,x+457*s,720),(117,163,202,22))
 for r in (297,301,460,491,493,680):
  d.ellipse((838-r,437-r*.62,838+r,437+r*.62),outline=(149,177,202,39))
 return np.array(b)
base=bg()
def frame(args):
 t,giant=args
 rng=random.Random(871)
 im=Image.new('RGB',(W,H));d=ImageDraw.Draw(im)
 light=np.zeros_like(base,dtype='float32')
 def col(c,f):return tuple(int(min(255,k*sat(f))) for k in c)
 def line(z,c,f,w=1):d.line([xy(p) for p in z],col(c,f),w,joint='curve')
 def poly(z,c,f):d.polygon([xy(p) for p in z],col(c,f))
 def flare(src,z,size,alpha,angle=0):
  if alpha<=0 or size<2:return
  p=src.resize((int(size),int(size)),Image.Resampling.BILINEAR)
  if angle:p=p.rotate(angle,Image.Resampling.BILINEAR,expand=True)
  x,y=xy(z-complex(p.width,p.height)/2);i=max(x,0);j=max(y,0);k=min(W,x+p.width);l=min(H,y+p.height)
  if i>=k or j>=l:return
  a=np.asarray(p.crop((i-x,j-y,k-x,l-y)),dtype='f')
  light[j:l,i:k]+=a[:,:,:3]*(a[:,:,3:]/255)**2.3*alpha*.28
 G=(255,184,68);F=(255,246,193);L=(111,151,255);V=(105,76,223)
 def seal(o,r,a,f,n,tilt=.62):
  if f<=.01:return
  def p(u,v):return o+complex(cos(u),tilt*sin(u))*v*r
  for h,color in [(1,G),(.975,F),(.84,L),(.68,G)]:
   line([p(a+i*tau/192,h) for i in range(193)],color,f*(.9 if h==1 else .44),2 if h==1 else 1)
  for i in range(n):
   u=a+tau*i/n;w=pi/n
   line([p(u-w,.84),p(u,.71),p(u+w,.84)],G,f)
   line([p(u,.66),p(u-.19*w,.82),p(u,1.04),p(u+.19*w,.82),p(u,.66)],F,f,2)
   line([p(u,.74),p(u,.95)],G,f,3)
   for j in range(1,10):
    b=u+w*j/5
    line([p(b,.96),p(b,.89 if j%2 else .93)],G,f)
   b=-a*1.8+tau*i/n
   line([p(b,.62),p(b+4*w,.62)],L,f*.46)
   line([p(b,.58),p(b,.67)],F,f)
   flare(star,p(u,.83),r*.21,f*.95)
 def blade(o,u,r,f,roll,big=False):
  # Rotating diamond section, gilt spine, two swept quillons, pommel
  v=u*1j;wid=(.068 if big else .087)*r
  def p(x,y,z=0):return o+u*(x*r)+v*wid*(y*cos(roll)+z*sin(roll))
  tip=p(.68,0);a=p(-.14,0,.43);b=p(.44,0,.31)
  for s in (-1,1):
   poly([tip,p(.39,s*.61),p(-.09,s),p(-.16,s*.53),a,b],F if s==1 else L,f)
   line([tip,p(.39,s*.61),p(-.09,s),p(-.16,s*.53)],F,f,2 if big else 1)
   poly([p(-.25,s*.35),p(-.17,s*1.8),p(.05,s*2.38),p(-.10,s*1.37),p(-.14,0)],G,f)
   line([p(-.22,0),p(-.16,s*1.73),p(.05,s*2.38)],F,f,2 if big else 1)
   if big:
    poly([p(-.11,s*.7),p(.36,s*.35),p(.5,0),p(-.03,0)],(35,61,146),f)
    line([p(-.17,0),p(.05,s*1.2),p(.25,s*.17),tip],G,f,2)
    for j in range(6):
     x=j*.058
     line([p(x,s*.27),p(x+.023,0),p(x+.045,s*.27)],F,f,2)
  line([p(-.32,0),a,b,tip],F,f,3 if big else 1)
  poly([p(-.19,-.5),p(-.25,0),p(-.19,.5),p(-.08,0)],L,f)
  flare(star,p(-.17,0),r*.34,f*.42)
  if big:
   for s in [-1,1]:
    line([p(-.17,s*1.1),p(-.06,s*1.97),p(.29,s*.96),tip],L,f*.8,2)
    line([p(-.17,s*1.1),p(-.32,s*1.62),p(-.09,s*2.4)],G,f*.86,2)
   flare(ice,p(-.16,0),r*.22,f*.65,43)
 O=-548+0j;origin=project(O);center=project(0);q=t-C
 prep=ease(t/.42)*(1-ease((t-A)/.31))
 seal(origin,145*ease(t/.37),t*1.8,prep,9)
 flare(star,origin-38j,350,prep*1.3)
 active=ease((t-.47)/.48)*(1-ease((t-1.45)/.3))
 seal(center,231,-.23+t*.41,active*.79,12)
 seal(center,116+31*ease((t-.65)/.55),-t*.87,active*.67,6)
 seal(center,(96 if giant else 308)*ease((t-B)/.16),t*.29,ease((t-B)/.08)*(1-ease(q/.26)),12)
 for i in range(170):
  angle=rng.random()*tau;life=(rng.random()+t*.43)%1
  pos=project(polar(angle,70+540*rng.random()),life*210)
  line([pos,pos+1j*(1+life*4)],G if i%3 else L,sin(pi*life)*.64)
 for i in range(12):
  a=tau*i/12;way=polar(a,231);out=way-O;flight=abs(out)/1540
  def at(time):
   if time<A:return project(O+polar(a,142*ease(time/.37)*(1-ease((time-.49)/.06))),40*ease(time/.31))
   if time<B:
    s=sat((time-A)/flight)
    return project(O+out*s,40+37*sin(pi*s)+5*sin(9*time+a)*s)
   s=sat((time-B)/.15)
   return project(way*(1-s),40*(1-s))
  if t>=1.49:continue
  z=at(t);strength=ease((t-i%3*.045)/.28)*(1-ease((t-1.396)/.086))
  phase=lambda x:atan2(x.imag,x.real)
  start=phase(at(A+flight)-at(A));end=phase(center-project(way,40))
  ang=a-pi/2+(start-a+pi/2)*ease((t-.30)/.25) if t<A else start+atan2(sin(end-start),cos(end-start))*ease((t-A-flight)/.21)
  u=polar(ang,1)
  if t>A:
   for j in range(20,0,-1):
    b=at(t-j*.008);e=at(t-(j-1)*.008)
    if abs(e-b)<.8:continue
    line([b,e],V,(1-j/21)*.73,9);line([b,e],G,(1-j/21)*.86,3);line([b,e],F,(1-j/21),1)
  for k in [-1,1,0]:
   blade(z+k*1j*u*13-abs(k)*u*12,u,(61 if not k else 44)*(.78+.22*ease(t/.35)),strength*(1 if not k else .84),.45*sin(7*t+a+k))
  flare(star,z,82,strength*(.09+.43*exp(-((t-1.28)/.06)**2)))
 if 1.27<t<1.7:
  pulse=ease((t-1.27)/.14)*(1-ease((t-1.58)/.12))
  for m in range(72):
   a=m*2.399+t*2.1; rr=(1-sat((t-1.27)/.43))*(200+50*sin(m))
   pos=project(polar(a,rr),35+(m%7)*6)
   line([pos,pos+polar(a-.42,19)],G if m%3 else L,pulse*.87,2)
  if not giant:
   seal(center,75+125*ease((t-1.4)/.3),-t*2.7,pulse,6)
   flare(star,center,265,pulse)
 if giant and 1.35<t<2.1:
  g=ease((t-1.35)/.14)*(1-ease(q/.37));drop=ease((t-1.56)/.14)
  r=346*g**.35;tip=center-1j*(78*(1-drop))
  blade(tip-.68j*r,1j,r,g,.31*sin(t*14),True)
  flare(star,tip,174,g*.65)
  for i in range(20):
   x=rng.uniform(-68,68);y=(rng.random()+t*2)%1
   line([tip+x-1j*y*420,tip+x-1j*(y*420+60)],G,g*.43)
 flare(star,center,285,.95*exp(-((t-1.46)/.088)**2))
 if q>=0:
  power=exp(-q*6);rad=1-exp(-q*12)
  flare(star,center,505,power*1.65)
  flare(ice,center,385,power*1.45,45)
  for i in range(114):
   a=rng.random()*tau;distance=rng.uniform(47,345);h=rng.uniform(60,322)
   pos=project(polar(a,distance*rad),max(0,h*4*q-1350*q*q))
   fade=(1-ease(q/rng.uniform(.27,.84)))
   if i%4==0:flare(gold if i%8 else shard,pos,19+distance*.15,fade*1.4,45-degrees(a))
   else:line([pos,pos-polar(a,2+distance*.1*power)],F if i%3 else L,fade,2)
  for j in range(2):
   r=(110 if giant else 310)*(1-exp(-q*(12+j*9)))
   line([project(polar(i*tau/120,r)) for i in range(121)],F if j else L,power,2)
 src=np.array(im,dtype='f')+light
 lum=Image.fromarray(np.minimum(src,255).astype('uint8')).resize((426,240))
 for blur,gain in [(1.6,.46),(7,.62),(22,.66)]:
  src+=np.asarray(lum.filter(ImageFilter.GaussianBlur(blur)).resize((W,H)),dtype='f')*gain
 return np.minimum(255,base+src*[1,.94,.84]+56*exp(-((t-C)/.033)**2)).astype('uint8').tobytes()
if __name__=='__main__':
 with mp.Pool(5) as pool:
  for mode in [True,False]:
   name='ThienKiem' if mode else 'QuyTong'
   p=sp.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','1280x720','-r','60','-i','-','-c:v','libx264','-threads','3','-crf','15','-pix_fmt','yuv420p','-movflags','faststart',name+'.mp4'],stdin=sp.PIPE)
   for b in pool.imap(frame,[(i/60,mode) for i in range(162)]):p.stdin.write(b)
   p.stdin.close();assert p.wait()==0
