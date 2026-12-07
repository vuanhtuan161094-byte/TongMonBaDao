#!/usr/bin/env python3
"""Original procedural motion studies; not Blender/Godot acceptance. Dependencies numpy, opencv-python, Pillow, ffmpeg."""
import argparse, hashlib, json, math, subprocess, pathlib
import numpy as np
from egl_shader import Shader
import cv2
from PIL import Image, ImageDraw, ImageFont
W,H=768,432
FPS,N=16,48
PI=math.pi; TAU=2*PI
ROOT=pathlib.Path(__file__).resolve().parent
SKILLS=[
 ('01_sword','Van Kiem Quy Tong','tmb.skill.sword.ngu_kiem.ultimate.human','damage','circle',3,1.1,('#164D47','#35BBA6','#8CE5D5','#F0FFF2')),
 ('02_thunder','Cuu Thien Van Loi Phu','tmb.skill.talisman.loi_phu.ultimate.human','damage','line',3,1.05,('#34365D','#7463C7','#B9A9FF','#F8F4FF')),
 ('03_fire','Van Phu Phan Thien','tmb.skill.talisman.hoa_phu.ultimate.human','damage','circle',3,1.05,('#612C2B','#C74C33','#FFAE4F','#FFF5BB')),
 ('04_frost','Cuu Han Phong Nguyet','tmb.skill.palm.han_ngoc_chuong.ultimate.human','slow','single_target',1,.9,('#26445E','#5297C7','#A8E8F4','#F5FFFF')),
 ('05_formation','Cuu Cung Phong Tuyet Tran','tmb.skill.formation.phong_toa_tran.ultimate.human','slow','circle',3,1.1,('#344260','#747BB8','#B8C6F5','#F0F4FF')),
 ('06_curse','Van Hon Phe Linh','tmb.skill.curse.phe_linh_chu.ultimate.human','mark','circle',3,1.,('#273C3B','#537D68','#A9D0A0','#E5FCE1'))]
def sat(x):return min(1,max(0,x))
def smooth(x):x=sat(x);return x*x*(3-2*x)
def ease(t,a,b):return smooth((t-a)/(b-a))
def env(t,a,b,c,d):return ease(t,a,b)*(1-ease(t,c,d))
def rgb(h):return tuple(int(h[i:i+2],16) for i in (1,3,5))
def P(x,y,z=0):return np.array([384+x+.36*y,300+.36*y-z],float)
def v(x,y):return np.array([x,y],float)
def point(a):return tuple(float(x) for x in a)
def rgba(c,a):return tuple(int(x) for x in c)+(int(255*sat(a)),)
class Art:
 def __init__(self,pal):
  self.pal=list(map(rgb,pal));self.body=Image.new('RGBA',(W,H));self.light=Image.new('RGB',(W,H));self.d=ImageDraw.Draw(self.body);self.l=ImageDraw.Draw(self.light)
 def poly(self,ps,c,a=1,edge=None):
  if a<.005:return
  ps=list(map(point,ps));self.d.polygon(ps,fill=rgba(c,a))
  if edge:self.d.line(ps+[ps[0]],fill=rgba(edge,a),width=1,joint='curve')
 def line(self,ps,c,a=1,w=1,glow=0):
  if a<.005 or len(ps)<2:return
  ps=list(map(point,ps));self.d.line(ps,fill=rgba(c,a),width=max(1,round(w)),joint='curve')
  if glow:self.l.line(ps,fill=tuple(round(x*sat(a*glow)) for x in c),width=max(1,round(w*2)),joint='curve')
 def dot(self,p,r,c,a=1,glow=.5):
  if a<.01 or r<.2:return
  x,y=p;box=(x-r,y-r,x+r,y+r);self.d.ellipse(box,fill=rgba(c,a))
  if glow:self.l.ellipse(box,fill=tuple(round(x*sat(a*glow)) for x in c))
 def streak(self,ps,a,width=9):
  if a<.01:return
  ps=np.asarray(ps);tan=np.gradient(ps,axis=0);lens=np.linalg.norm(tan,axis=1)+1e-6;side=np.stack([-tan[:,1]/lens,tan[:,0]/lens],axis=1)
  ww=width*np.sin(PI*np.linspace(0,1,len(ps)))**.65;self.poly(np.vstack((ps+side*ww[:,None],(ps-side*ww[:,None])[::-1])),self.pal[1],a*.73)
  self.line(ps,self.pal[2],a*.9,2,.7);self.line(ps[len(ps)//3:],self.pal[3],a*.75,1,.4)
 def finish(self):
  b=np.asarray(self.body).astype(np.float32)/255;em=np.asarray(self.light).astype(np.float32)/255
  g=cv2.GaussianBlur(em,(0,0),3)*1.15+cv2.GaussianBlur(em,(0,0),12)*1.7
  ga=np.clip(g.max(axis=2)*.85,0,.66);ba=b[:,:,3];alpha=ba+ga*(1-ba);prem=b[:,:,:3]*ba[:,:,None]+g*(1-ba[:,:,None]);out=np.zeros_like(b)
  out[:,:,:3]=np.clip(prem/np.maximum(alpha[:,:,None],1e-6),0,1);out[:,:,3]=alpha;out[alpha<.004]=0
  return Image.fromarray((out*255+.5).astype('uint8'),'RGBA'),self.light

def orbit(cx,cy,rx,ry,theta,z=0):return P(cx+rx*math.cos(theta),cy+ry*math.sin(theta),z)
def arc(cx,cy,r,z,a,b,n=48):return [orbit(cx,cy,r,r,th,z) for th in np.linspace(a,b,n)]
def sword(A,p,d,length,a):
 d=np.array(d);d=d/(np.linalg.norm(d)+1e-6);n=np.array([-d[1],d[0]]);w=length*.07
 def q(x,y):return p+d*x*length+n*y*w
 A.poly([q(-.34,-.72),q(.54,-.72),q(.69,0),q(.54,.72),q(-.34,.72)],A.pal[1],a,A.pal[2]);A.poly([q(-.34,0),q(.69,0),q(.54,-.72),q(-.34,-.72)],A.pal[2],a*.90)
 A.line([q(-.29,0),q(.63,0)],A.pal[3],a,1.5,.85);A.line([q(-.23,.35),q(.44,.35)],A.pal[0],a*.86,1);A.line([q(-.31,-.65),q(.52,-.65),q(.68,0)],A.pal[3],a*.7,1,.3);A.poly([q(-.4,-1.8),q(-.3,-1.05),q(-.27,0),q(-.3,1.05),q(-.4,1.8),q(-.43,0)],(222,181,102),a,A.pal[3]);A.line([q(-.62,0),q(-.4,0)],(168,139,91),a,max(2,w*.75));A.dot(q(-.64,0),w*.5,A.pal[2],a,.5)
def talisman(A,p,d,size,a):
 d=np.array(d);d=d/(np.linalg.norm(d)+1e-6);n=np.array([-d[1],d[0]])
 def q(x,y):return p+size*(d*x+n*y)
 A.poly([q(-.55,-.29),q(.43,-.33),q(.58,.18),q(.32,.33),q(-.52,.28)],(238,189,119),a,(255,235,165));A.line([q(-.42,-.19),q(.28,-.2),q(.35,.15),q(-.42,.16),q(-.42,-.19)],(132,63,48),a,1)
 for x in [-.24,.02,.23]:A.line([q(x,-.16),q(x,.16),q(x+.09,.04)],A.pal[1],a,2,.5)
 A.line([q(-.29,0),q(.29,0)],A.pal[3],a,1,.8)
def crystal(A,p,d,length,a):
 d=np.array(d);d=d/(np.linalg.norm(d)+1e-6);n=np.array([-d[1],d[0]]);w=length*.17;q=lambda x,y:p+d*length*x+n*w*y
 A.poly([q(-.45,0),q(-.23,-1),q(.22,-.8),q(.58,0),q(.16,1),q(-.21,.8)],A.pal[1],a,A.pal[2]);A.poly([q(-.45,0),q(.58,0),q(.22,-.8),q(-.23,-1)],A.pal[2],a*.95);A.poly([q(-.45,0),q(.58,0),q(.16,1),q(-.21,.8)],A.pal[0],a*.85);A.line([q(-.45,0),q(.58,0)],A.pal[3],a,1.4,.85);A.line([q(-.23,-.9),q(-.08,0),q(.16,1)],A.pal[3],a*.45,1,.25);A.line([q(.22,-.8),q(.05,0),q(.16,1)],A.pal[2],a*.55,1,.3)
def sparks(A,t,seed,center,count=90,start=1.42,spread=160):
 rng=np.random.default_rng(seed)
 for i in range(count):
  th=rng.uniform(0,TAU);speed=rng.uniform(.3,1);delay=rng.uniform(0,.22);life=rng.uniform(.35,1.15);size=rng.uniform(.6,2.3);q=(t-start-delay)/life
  if q<=0 or q>=1:continue
  d=spread*speed*(1-(1-q)**2);p=center+v(math.cos(th)*d,math.sin(th)*d*.42-62*math.sin(PI*q)*speed);A.line([p-v(math.cos(th)*size*5,math.sin(th)*size*2),p],A.pal[2],(1-q)**1.5,size,.65)
def swords(A,t):
 a=env(t,.12,.65,1.75,2.55)
 for i in range(27):
  ang=i*2.39996+min(t,1.25)*1.8;rad=68+(i%3)*35;z=90+(i%4)*23;start=P(-120+rad*math.cos(ang),rad*math.sin(ang),z*ease(t,.05,.8));target=P(110+36*math.cos(i*2.4),28*math.sin(i*2.4),6)
  fly=ease(t,1.02+(i%7)*.055,1.6+(i%7)*.065);p=start*(1-fly)+target*fly+v(0,-60*math.sin(PI*fly));dr=target-start+v(0,-60*PI*math.cos(PI*fly))
  if .03<fly<.99:A.streak([start*(1-q)+target*q+v(0,-60*math.sin(PI*q)) for q in np.linspace(max(0,fly-.35),fly,18)],a*.85,4+(i%3)*2)
  sword(A,p,dr if fly>.02 else v(math.cos(ang),math.sin(ang)*.4+.28),48+(i%4)*9,a*(1-ease(fly,.88,1)))
 for i in range(3):
  th=1.45+i*2.1;A.line(arc(106,0,22+80*ease(t,1.52,2.25),3,th,th+1.7),A.pal[2],env(t,1.48,1.65,1.82,2.38),2,.65)
 sparks(A,t,1,P(110,0),130,1.45,185)
def bolt(A,p,q,seed,a,width=3,depth=0):
 rng=np.random.default_rng(seed);p=np.array(p);q=np.array(q);delta=q-p;ln=np.linalg.norm(delta);normal=np.array([-delta[1],delta[0]])/(ln+1e-5);ps=[p,q]
 for level in range(5 if depth==0 else 3):
  seg=[]
  for l,r in zip(ps[:-1],ps[1:]):
   d=r-l;ort=np.array([-d[1],d[0]]);seg.extend((l,(l+r)*.5+ort*rng.uniform(-.35,.35)))
  ps=seg+[ps[-1]]
 A.line(ps,A.pal[1],a,width*4,.8);A.line(ps,A.pal[2],a,width*1.8,.9);A.line(ps,A.pal[3],a,width,.8)
 if depth==0:
  for i in (5,11,17,23,28):bolt(A,ps[i],ps[i]+normal*rng.uniform(-75,75)+delta*.17,seed+i,a*.56,max(1,width*.30),1)
def thunder(A,t):
 a=env(t,.12,.56,1.4,2.3)
 for i in range(7):
  theta=i*TAU/7+t*2.5;pos=orbit(-125,0,48+26*ease(t,.2,.9),60,theta,45+92*ease(t,.1,.85));talisman(A,pos,v(math.sin(theta),-math.cos(theta)),34,a*(1-ease(t,1.45,1.85)))
  if t>.6:A.line([pos,P(-125,0,110)],A.pal[2],a*.5,1,.8)
 for j in range(3):
  local=t-1.13-j*.15;strength=env(local,0,.08,.17,.48)
  if strength>0:
   x=-34+j*94;p=P(x,0,270);q=P(x,0,3);bolt(A,p,q,110+j+int(local*13)*40,strength,1.9);A.dot(q,8*(1-ease(local,.1,.4)),A.pal[3],strength,1)
  sparks(A,t,50+j,P(-34+j*94,0),55,1.26+j*.15,84)
def flame(A,base,theta,age,scale,seed,a):
 rng=np.random.default_rng(seed);n=21;u=np.linspace(0,1,n)
 for i in range(4):
  off=(i-1.5)*7*scale;ph=rng.uniform(0,TAU);p=np.array([base+v(off+math.cos(theta+q*1.7)*q*scale*55+math.sin(q*7+ph+age*8)*9*scale*q,-q*scale*(65+i*10)) for q in u]);wd=scale*(14-i*2)*np.sin(PI*u)**.78;side=np.stack((wd,np.zeros(n)),axis=1)
  A.poly(np.vstack((p+side,(p-side)[::-1])),A.pal[min(2,i//2+1)],a*(.22+i*.05));A.line(p[:13],A.pal[3],a*.46,max(1,scale*1.2),.55)
def fire(A,t):
 a=env(t,.1,.55,1.67,2.65)
 for i in range(8):
  th=i*TAU/8+t*1.7;start=orbit(-120,0,65,65,th,65);end=orbit(110,0,64,64,i*TAU/8,5);f=ease(t,1+i*.028,1.62+i*.021);p=start*(1-f)+end*f+v(0,-72*math.sin(PI*f));talisman(A,p,v(1,.12+math.sin(th)*.3),31,a*(1-ease(f,.87,1)))
 for i in range(14):
  q=env(t,1.36+i%3*.055,1.62+i%3*.055,1.96,2.65);th=i*TAU/14;rr=28+(i%2)*42+20*ease(t,1.4,2.2);p=orbit(110,0,rr,rr,th,0);flame(A,p,th,t,(.75+(i%4)*.14)*q,70+i,q)
 sparks(A,t,8,P(110,0,10),175,1.45,150)
def frost(A,t):
 a=env(t,.1,.56,2.15,2.85);f=ease(t,.9,1.45);p=P(-130,0,60)*(1-f)+P(105,0,65)*f;rot=t*.7
 for i in range(15):
  th=-1.25+i*.17+rot*.35;pos=p+v(math.cos(th)*60,math.sin(th)*82);crystal(A,pos,v(-math.sin(th),math.cos(th)),(18+30*math.sin(PI*i/14))*a,a*(1-ease(t,1.48,1.9)))
 for i in range(12):
  th=i*2.39996;r=14+(i%3)*24;rise=env(t,1.34+i%3*.04,1.68,2.2,2.85);pos=orbit(105,0,r,r,th,8+32*rise);crystal(A,pos,v(math.cos(th)*.3,-1),rise*(54+(i%4)*17),rise)
 for i in range(6):A.line([P(105,0),orbit(105,0,52,52,i*TAU/6)],A.pal[2],env(t,1.42,1.65,2.2,2.7)*.65,1,.45)
 sparks(A,t,12,P(105,0,28),62,1.48,90)
def pillar(A,x,y,h,a):
 p=P(x,y);q=P(x,y,h);dx=v(5,2);dy=v(-5,2);A.poly([p-dx,p+dy,q+dy,q-dx],A.pal[0],a,A.pal[2]);A.poly([p+dy,p+dx,q+dx,q+dy],A.pal[1],a,A.pal[2]);A.line([p+dy,q+dy],A.pal[3],a,1,.7);A.poly([q+v(0,-10),q+v(9,-2),q+v(0,7),q+v(-9,-2)],(208,191,137),a,A.pal[3]);A.dot(q+v(0,-5),3,A.pal[3],a,1)
 for f in [.08,.19,.77,.9]:
  c=p+(q-p)*f;A.poly([c+v(-8,-2),c+v(0,-5),c+v(8,-2),c+v(0,3)],(172,149,103),a*.88,A.pal[2])
 for j in range(3):
  c=p+(q-p)*(.35+j*.12);A.line([c+v(-2,-2),c+v(2,0),c+v(-2,2)],A.pal[3],a*.85,1,.4)
def formation(A,t):
 a=env(t,.15,.7,2.28,2.89);pts=[(95+i*50,j*62) for j in [-1,0,1] for i in [-1,0,1]]
 for j,(x,y) in enumerate(pts):
  q=env(t,.22+j*.05,.9+j*.04,2.28,2.86);p=P(x,y);A.poly([p+v(0,-7),p+v(15,0),p+v(0,7),p+v(-15,0)],A.pal[1],q*.7,A.pal[2]);pillar(A,x,y,73*q,q)
 for y in [-1,0,1]:
  for i in [-1,0]:A.line([P(95+i*50,y*62),P(95+(i+1)*50,y*62)],A.pal[2],a,2,.8)
 for x in [-1,0,1]:
  for j in [-1,0]:A.line([P(95+x*50,j*62),P(95+x*50,(j+1)*62)],A.pal[2],a,2,.8)
 seal=env(t,1.12,1.45,2.23,2.82);corners=[(45,-62),(145,-62),(145,62),(45,62)]
 for i,(x,y) in enumerate(corners):
  nx,ny=corners[(i+1)%4];p=P(x,y);q=P(nx,ny);top=P(x,y,73);top2=P(nx,ny,73);A.poly([p,q,top2,top],A.pal[1],seal*.09)
  for j in range(1,5):A.line([p*(1-j/5)+q*j/5,top*(1-j/5)+top2*j/5],A.pal[2],seal*.42,1,.45)
  A.line([top,top2],A.pal[2],seal*.65,1,.65)
  for f in [.25,.75]:
   A.line([p*(1-f)+q*f, top2*(1-f)+top*f],A.pal[2],seal*.35,1,.3)
 for i in range(3):
  p=P(68+i*27,0,25);A.line([p+v(-7,0),p+v(0,8),p+v(7,0),p+v(0,-8),p+v(-7,0)],A.pal[3],seal,2,.6)
def curse(A,t):
 a=env(t,.12,.65,2.2,2.86)
 for i in range(9):
  th=i*TAU/9+t*1.8;f=ease(t,.9+i*.025,1.55+i*.025);start=orbit(-118,0,55,55,th,70+20*math.sin(th));end=P(65+(i%3)*40,0,40);p=start*(1-f)+end*f+v(0,-42*math.sin(PI*f));d=end-start
  if f<.99:
   A.streak([start*(1-q)+end*q+v(math.sin(q*12+i)*12,-42*math.sin(PI*q)) for q in np.linspace(max(0,f-.44),f,30)],a*.75,6);ang=math.atan2(d[1],d[0]);dr=v(math.cos(ang),math.sin(ang));nr=v(-dr[1],dr[0]);body=[p+dr*(16-52*q)+nr*(math.sin(q*7+i)*8*q) for q in np.linspace(0,1,25)];A.streak(body,a*(1-ease(f,.85,1)),8);A.dot(p+dr*8,4,A.pal[2],a*(1-ease(f,.85,1)),.8);A.dot(p+dr*9,1.5,A.pal[3],a*(1-ease(f,.85,1)),.8)
 for i in range(3):
  p=P(65+i*40,0,45);q=env(t,1.35+i*.07,1.58+i*.07,2.27,2.83);s=12*q;A.line([p+v(-s,-s),p+v(s,-s),p+v(s*.45,0),p+v(s,s),p+v(-s,s),p+v(-s*.45,0),p+v(-s,-s)],A.pal[2],q,2,.9);A.line([p+v(0,-s),p+v(0,s)],A.pal[3],q,1,.7)
  for k in range(4):
   th=k*TAU/4+t*2;A.dot(p+v(math.cos(th)*20,math.sin(th)*13),1.7,A.pal[2],q,.8)
FUN=[swords,thunder,fire,frost,formation,curse]
def backdrop():
 y,x=np.mgrid[0:H,0:W];r=((x-395)/530)**2+((y-250)/320)**2;base=np.zeros((H,W,3),np.float32);base[:]=[12,20,25];base+=np.exp(-r*2)[...,None]*np.array([12,19,21]);base+=np.random.default_rng(111).normal(0,.65,(H,W,1));im=Image.fromarray(np.clip(base,0,255).astype('uint8'),'RGB');d=ImageDraw.Draw(im)
 for i in range(-8,9):d.line([point(P(i*70,-140)),point(P(i*70,250))],fill=(34,45,49),width=1)
 for j in range(-3,6):d.line([point(P(-480,j*70)),point(P(480,j*70))],fill=(34,45,49),width=1)
 return im

def run(out,only=None):
 cv2.setNumThreads(1);shader=Shader();print(shader.info,flush=True);out.mkdir(parents=True,exist_ok=True);bg=backdrop();thumbs=[];manifest=[];font=ImageFont.truetype('DejaVuSans.ttf',13);small=ImageFont.truetype('DejaVuSans.ttf',10)
 for i,skill in enumerate(SKILLS):
  key,name,sid,effect,shape,cap,cast,pal=skill;path=out/key;path.mkdir(exist_ok=True);frames=[];source=path/'rgba';source.mkdir(exist_ok=True)
  if only is not None and i not in only:continue
  for k in range(N):
   t=k/FPS;A=Art(pal);FUN[i](A,t);im,em=A.finish();tex=shader.render(i,t).resize((W,H),Image.Resampling.BICUBIC);im=Image.alpha_composite(tex,im);im.save(source/f'{k:03}.png',compress_level=2)
   if k in (10,22,28,38):
    em.save(path/f'emission_{k:03}.png');tex.save(path/f'texture_{k:03}.png')
   comp=bg.copy();comp.paste(im,(0,0),im);d=ImageDraw.Draw(comp);d.text((17,14),f'{i+1:02d} / {name.upper()}',font=font,fill=(230,237,233));d.text((17,34),'PROCEDURAL MOTION STUDY   /   ART CANDIDATE',font=small,fill=(144,166,166));d.text((17,H-24),f'{effect.upper()}  /  {shape.upper()}  /  MAX {cap}   |   t={t:0.2f}s  (preview only)',font=small,fill=(158,179,178));d.rectangle((0,H-3,int(W*k/(N-1)),H),fill=rgb(pal[2]));frames.append(comp)
  ff=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-c:v','libx264','-threads','2','-crf','17','-pix_fmt','yuv420p','-movflags','+faststart',str(path/'preview.mp4')],stdin=subprocess.PIPE)
  for frame in frames:ff.stdin.write(frame.tobytes())
  ff.stdin.close();assert ff.wait()==0
  subprocess.run(['ffmpeg','-v','error','-y','-filter_complex_threads','1','-i',str(path/'preview.mp4'),'-vf','fps=12,scale=576:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=192[p];[b][p]paletteuse=dither=bayer:bayer_scale=3','-loop','0',str(path/'preview.gif')],check=True)
  peak=[21,22,28,28,27,26][i];frames[peak].save(path/'peak.jpg',quality=93);print(key,'rendered',flush=True)
 for i,skill in enumerate(SKILLS):
  key,name,sid,effect,shape,cap,cast,pal=skill;path=out/key;source=path/'rgba';peak=[21,22,28,28,27,26][i];thumbs.append(Image.open(path/'peak.jpg').copy());manifest.append({'id':sid,'name_ascii':name,'effect':effect,'shape':shape,'target_limit':cap,'canonical_cast_seconds':cast,'palette':pal,'preview_seconds':N/FPS,'preview_fps':FPS,'frame_count':N,'preview_peak_frame':peak,'art_status':'PROCEDURAL_MOTION_STUDY_NOT_G3_NOT_RUNTIME','source_origin':'original Python procedural geometry and GLSL, no external asset copied','files':{str(f.relative_to(out)):hashlib.sha256(f.read_bytes()).hexdigest() for f in [path/'preview.mp4',path/'preview.gif',path/'peak.jpg']+sorted(path.glob('texture_*.png'))+sorted(path.glob('emission_*.png'))},'rgba_frames_sha256':[hashlib.sha256(f.read_bytes()).hexdigest() for f in sorted(source.glob('*.png'))]})
 board=Image.new('RGB',(W*2,H*3),(12,20,25))
 for i,im in enumerate(thumbs):board.paste(im,((i%2)*W,(i//2)*H))
 board.save(out/'contact_sheet.jpg',quality=94);(out/'manifest.json').write_text(json.dumps({'schema':'tmb.imperial.motion.study.v1','baseline':'3d11f6b4d824db9e3080a724040b12b3482d544f','runtime_hold':True,'renderer':'Python Pillow/OpenCV, projected geometry, headless EGL GLSL animated textures and procedural emission; no Blender runtime','shader_driver':shader.info,'assets':manifest},indent=2),encoding='utf8');(out/'concat.txt').write_text(''.join(f"file '{s[0]}/preview.mp4'\n" for s in SKILLS));subprocess.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i',str(out/'concat.txt'),'-c','copy','-movflags','+faststart',str(out/'imperial_reel.mp4')],check=True)
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--out',type=pathlib.Path,default=ROOT/'renders');p.add_argument('--only',nargs='*',type=int);args=p.parse_args();run(args.out.resolve(),args.only)
