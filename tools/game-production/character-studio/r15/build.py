from actor import *
import stag
from scipy.spatial.transform import Slerp
from pathlib import Path
from render import src
root=Path('../r14/out')
data=Path('data');data.mkdir(exist_ok=True)
# Saddle with contoured brocade skirt, gold binding, cantle and padded seat.
def saddle():
 vs=[];fs=[];uv=[]
 def patch(nx,ny,f,c):
  start=len(vs)
  for j,y in enumerate(np.linspace(-1,1,ny)):
   for i,x in enumerate(np.linspace(-1,1,nx)):
    vs.append(f(x,y))
    if i*j:
     a=start+j*nx+i
     fs.extend([(a,a-1,a-nx),(a-1,a-nx-1,a-nx)])
     uv.extend([[[.1+.2*c(x,y),.5]]*3]*2)
 patch(45,41,lambda x,y:[.438*np.sin(1.54*x),.31*y,.03-.505*abs(x)**2.2+.085*y*y*abs(x)],lambda x,y:1 if max(abs(x),abs(y))>.9 or .73<max(abs(x),abs(y))<.80 else 2 if abs(x)>.48 and (int((y+1)*9+x*13)%3==0) else 0)
 patch(33,29,lambda x,y:[.341*x,.267*y,.114-.227*x*x+.135*y**4],lambda x,y:1 if .86<max(abs(x),abs(y))<.97 else 3)
 for k in (-1,1):
  patch(29,17,lambda x,y:[.272*x,k*(.258+.043*np.cos(np.pi*y)),.208-.14*x*x+.052*np.sin(np.pi*y)],lambda x,y:1 if abs(x)>.83 else 4)
 tex=np.array([[[34,59,90,1],[242,188,84,1],[138,56,65,1],[91,46,32,1],[149,59,36,1]]],'f')
 return np.array(vs),dict(F=np.array(fs,'i'),uv=np.array(uv,'f'),tex=tex)
pad,padmat=saddle()
src.extend([padmat,src[5]])
sizes=[3859,619,153,5633,292,281,240,240,1380,208774,len(pad),281]
def meshes():
 for j,m in enumerate(src):
  # Preserve corner UV splits while keeping a compact vertex stream.
  v,u=m['F'].flatten(),m['uv'].reshape(-1,2)
  _,first,idx=np.unique(np.column_stack([v,u]),axis=0,return_index=True,return_inverse=True)
  t=m['tex'].copy();t[:,:,3]*=255
  with open(data/f'{j}.meshbin','wb') as f:
   for a in [np.array([len(first),len(v),t.shape[1],t.shape[0]],'i'),v[first].astype('i'),u[first].astype('f'),idx.flatten().astype('i'),np.clip(t,0,255).astype('uint8')]:a.tofile(f)
A=[np.load(root/('%02d.npy'%n),mmap_mode='r') for n in range(16)]
R=[np.load(root/('b%02d.npz'%n))['r'] for n in range(16)]
names=list(np.load(root/'b00.npz')['names']);hand=names.index('RightHand');el=names.index('RightForeArm')
grip=R[1][0,hand];ids=limbs['Right'][0];palm=(A[1][0,ids]-grip[:,3])@grip[:,:3]
blade=(A[1][0,10556:10837]-grip[:,3])@grip[:,:3]
rest=np.load('rest.npy');rest[:,2]+=.006
sit=rest[stag.patch].mean(0)
def mix(x,y,w):return x+(y-x)*w
def curve(x):return ramp(x,0,1)
def build(n):
 N=len(A[n]);pre={12:36,13:42,14:56}.get(n,0)
 with open(data/f'{n}.poses','wb') as file:
  for i in range(-pre,N+pre):
   idx=min(N-1,max(0,i));x=A[n][idx].copy()
   t=i/N;w=curve(min(i+pre,N+pre-1-i)/pre) if pre else 1.
   aux=x[10556:10837].copy()
   if n<12:
    x.astype('f').tofile(file);continue
   mounted=n==14
   target=R[n][idx,hand,:,3].copy()
   h=R[n][idx,0,:,3]
   start=A[0][0].copy()
   offset=np.zeros(3)
   if mounted:
    j=idx*2%24
    run=curve(min(i,N-1-i)/12)
    surface=mix(sit,stag.seat[j]+[0,0,.017],run)
    offset=surface+[0,0,.186]-h
    start+=sit* [1,1,0]+[.74,0,0]
   x+=offset;target+=offset
   if w<1:
    x=mix(start,x,w)
    s=math.sin(np.pi*w)
    center=mix(start[10556],target,w)
    add=np.zeros(3)
    if mounted:
     add=[.16*s,-.12*s,.58*s]
     for side,sg in [('Left',1),('Right',-1)]:
      leg=limbs[side][1];x[leg]+=np.outer(ramp(V[leg,2],.6,.14),[.14*sg*s,.29*s if sg<0 else -.12*s,.42*s if sg<0 else .21*s])
     drape=np.setdiff1d(np.where(V[:,2]<.8)[0],np.r_[limbs['Left'][1],limbs['Right'][1]])
     x[drape,1]+=.12*s*ramp(V[drape,2],.75,.12)
    if n==13:
     add=[0,0,.31*s];aux[:,2]-=(1-w)*.41
    if n==12:
     add=[0,0,-.042*s]
     x[:3859,2]+=ramp(V[:,2],.57,.15)*.043*s
    x+=add;target=mix(R[0][0,hand,:,3]+(start[0]-A[0][0,0]),target,w)+add
   # A physical blade is separate from the flight platform or remote projectile.
   d=unit({12:[-.94,-.31,.28],13:[-.48,.86,.18],14:[-.74,-.6,.22],15:[-.73,.64,.22]}[n])
   guide=unit(R[n][idx,hand,:,3]-R[n][idx,el,:,3])
   m=basis(d,np.cross(d,guide))@basis(W[:3,1],np.cross(W[:3,1],W[:3,3]-M['RightHand'])).T
   m=Slerp([0,1],Rotation.from_matrix([R[0][0,hand,:,:3],m]))(w).as_matrix()
   x[ids]=comb(x[ids],palm@m.T+target,ramp(V[ids,2],.949,.853))
   x[10556:10837]=blade@m.T+target
   x.astype('f').tofile(file)
   if n==14:(pad+surface).astype('f').tofile(file)
   if n in (13,15):aux.astype('f').tofile(file)
if __name__=='__main__':
 meshes()
 np.concatenate([rest[None],stag.animals[::2]+np.array([0,0,.017],'f')]).astype('f').tofile(data/'deer.bin')
 for n in range(16):build(n)
