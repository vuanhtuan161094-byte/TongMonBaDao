"""Source poses and authored transitions, 60 Hz. World axes +X anatomical left, -Y forward."""
import numpy as np,json,math
from scipy.spatial.transform import Rotation
from scipy.interpolate import CubicSpline
from pathlib import Path
def unit(x):return x/(np.linalg.norm(x)+1e-12)
def rot(axis,deg):return Rotation.from_rotvec(np.radians(deg)*unit(np.array(axis))).as_matrix()
X,Y,Z=np.eye(3);I=np.eye(3)
def basis(x,z):
 z=unit(z);y=unit(np.cross(z,x));return np.stack([np.cross(y,z),y,z],1)
def aim(a,b):
 a,b=unit(a),unit(b)
 return rot(np.cross(a,b),np.degrees(np.arccos(np.clip(a@b,-1,1))))
def ramp(x,a,b):
 t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def bump(t,a,b,c):return ramp(t,a,b)*ramp(t,c,b)
def swing(m,x):return Rotation.from_rotvec(Rotation.from_matrix(m).as_rotvec()*x).as_matrix()
seq={};N=list(np.load('Sword.npz')['N'])
for k in ['Ready','Walk','Run','Sword']:
 d=np.load(k+'.npz');assert N==list(d['N']);p=d['P']
 tip=np.load(k+'tip.npy')[:,0]
 p=np.concatenate((p,tip[:,None]),1)
 seq[k]=CubicSpline(np.arange(len(p)),p)
lengths=[156,180,144,132,76,80,84,144,144,90,82,152]
def pose(num,i):
 t=np.clip(i/(lengths[num]-1),0,1)
 base=seq['Ready'](t*64);idle=seq['Ready'](0)
 shift=np.zeros(3);fall=0;lean=0
 if num==0:
  p=base.copy();p[N.index('RightHand')]+=[-.04,.06,-.065]
  p[N.index('LeftHand')]+=[.02,-.054*math.sin(t*math.pi),.085*math.sin(t*math.pi)]
  p[-1]=p[N.index('RightHand')]+[-.56,-.62,-.42-.03*math.cos(t*6.28)]
 elif num==1:p=seq['Ready'](t*130)
 elif num in [2,3]:
  name='Walk' if num==2 else 'Run';last=35 if num==2 else 21
  p=seq[name]((t*(2 if num==2 else 3)%1)*last)
 elif num in [4,5,6]:
  start,end=[(0,31),(31.36,58),(58.34,88)][num-4]
  p=seq['Sword'](start+(end-start)*t)
 elif num==7:
  p=seq['Sword'](51+67*t)
 elif num==8:
  p=seq['Sword'](101+62*t)
 elif num==9:
  a=bump(t,.0,.22,.48);b=bump(t,.18,.46,.78);c=bump(t,.45,.71,.99)
  p=base.copy();shift=np.array([-.61*ramp(t,.15,.68),0,-.125*a+.055*b-.105*c])
  for j,n in enumerate(N):
   if 'Foot' in n or 'Toe' in n:
    p[j]+=[(-.24 if 'Right' in n else .225)*b,0,.12*(b if 'Right' in n else c)]
  lean=-23*a+13*c
  p[-1]+=np.array([-.32,-.04,.22])*b
 elif num==10:
  p=base.copy()
  hit=bump(t,.04,.23,.78);lean=-27*hit+8*bump(t,.34,.65,.96)
  shift=np.array([.06*hit,.18*hit,-.11*hit])
  p[-1]+=np.array([-.7,.25,-.63])*hit
  p[N.index('LeftHand')]+=[.17*hit,0,.24*hit]
 else:
  p=base.copy()
  a=ramp(t,.08,.52);fall=90*ramp(t,.24,.81)-4*bump(t,.80,.88,.97)
  lean=19*bump(t,.03,.22,.55)
  shift=np.array([0,.19*a,-.22*bump(t,.08,.37,.71)])
  for j,n in enumerate(N):
   if 'Foot' in n or 'Toe' in n:p[j]+=[0,-.22*a,.08*a]
   if 'Hand' in n or 'ForeArm' in n:p[j]+=[(.24 if 'Left' in n else -.24)*a,.08*a,-.06*a]
  p[-1]=p[-1]*(1-a)+a*(p[N.index('RightHand')]+np.array([-.83,.02,.29]))
 return dict(zip(N+['tip'],p)),shift,lean,fall

# Sample integer time on a half-open clip. Crossfade the head and tail of
# non-looping breathing takes, keeping natural source velocity across the seam.
raw=pose
period=[156,180,72,44]
def pose(num,i):
 if num>=4:return raw(num,i)
 L=period[num];t=(i%L)/L
 if num>=2:
  k,last=('Walk',35) if num==2 else ('Run',21)
  p=seq[k](last*t)
 else:
  track=seq['Ready'];duration=[64,130][num]
  play=duration*.86;u=play*t;fade=ramp(u,0,duration-play)
  p=track(u)*fade+track(min(duration,u+play))*(1-fade)
  if num==0:
   p[N.index('RightHand')]+=[-.04,.06,-.065]
   p[N.index('LeftHand')]+=.5*(1-math.cos(t*2*math.pi))*np.array([.02,-.054,.085])
   p[-1]=p[N.index('RightHand')]+[-.56,-.62,-.42-.03*math.cos(t*2*math.pi)]
 return dict(zip(N+['tip'],p)),np.zeros(3),0,0

# Sharpen the principal cuts and lengthen preparation and recovery.
from scipy.interpolate import PchipInterpolator
lengths.extend([240,240,240])
oldpose=pose
def pose(n,i):
 if 4<=n<=8:
  t=i/(lengths[n]-1)
  a,b=[(0,31),(31.36,58),(58.34,88),(51,118),(101,163)][n-4]
  w=PchipInterpolator([0,.26,.42,.62,.8,1],[0,.19,.31,.71,.9,1])(t)
  p=seq['Sword'](a+(b-a)*w)
  return dict(zip(N+['tip'],p)),np.zeros(3),0,0
 return oldpose(n,i)
lengths.append(210)
