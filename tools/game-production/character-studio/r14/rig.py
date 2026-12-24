"""Generate skin groups and a pre-armature corrective stream in bind space."""
from actor import *
import struct
d=np.load('out/b00.npz')
names=list(d['names'])
bones={}
def add(name,head,tail,parent=''):bones[name]=[list(head),list(tail),parent]
add('Hips',pel,pel+[0,0,.09])
add('Spine',pel,chest,'Hips')
add('Chest',chest,neck,'Spine')
add('Head',neck,neck+[0,0,.21],'Chest')
for side,sg in [('Right',-1),('Left',1)]:
 S,E,T,A,K,L,O=[M[side+n] for n in ['Arm','ForeArm','Hand','UpLeg','Leg','Foot','ToeBase']]
 add(side+'Clavicle',neck+[sg*.021,.006,-.045],S,'Chest')
 add(side+'Arm',S,E,side+'Clavicle')
 add(side+'ForeArm',E,T,side+'Arm')
 add(side+'Hand',T,W[:3,3] if sg<0 else T-.082*Z,side+'ForeArm')
 add(side+'UpLeg',A,K,'Hips')
 add(side+'Leg',K,L,side+'UpLeg')
 add(side+'Foot',L,O,side+'Leg')
assert list(bones)==names
rest=np.array([v[0] for v in bones.values()])
z=V[:,2]
wt=np.zeros((12697,len(names)))
def setgroup(idx,group,f=1):
 f=np.asarray(f)[...,None];wt[idx]*=1-f;wt[idx,names.index(group)]+=f[...,0]
allbody=np.arange(len(V))
setgroup(allbody,'Hips')
setgroup(allbody,'Spine',ramp(z,.88,1.06))
setgroup(allbody,'Chest',ramp(z,1.02,1.19))
setgroup(allbody,'Head',ramp(z,1.33,1.41))
for side,sg in [('Right',-1),('Left',1)]:
 cap=ramp((V[:,0]+.057)*sg,.068,.138)*ramp(z,1.163,1.245)*ramp(z,1.354,1.31)
 setgroup(allbody,side+'Clavicle',cap)
 setgroup(allbody,side+'Arm',cap*.76*ramp(z,1.327,1.244))
 arm,leg=limbs[side]
 setgroup(arm,side+'Arm')
 setgroup(arm,side+'ForeArm',ramp(z[arm],1.10,1.013))
 turn=ramp(z[arm],M[side+'Hand'][2]+.066,M[side+'Hand'][2]-.031)
 # Retain a dominant influence even at 180 degree wrist twist.
 turn=np.where(turn>.5,.25+turn*.75,turn*.75)
 setgroup(arm,side+'Hand',turn)
 setgroup(leg,side+'UpLeg')
 setgroup(leg,side+'Leg',ramp(z[leg],.503,.36))
 setgroup(leg,side+'Foot',ramp(z[leg],.183,.121))
 setgroup(C[2 if sg<0 else 3],side+'Arm')
setgroup(slice(3859,10264),'Head')
setgroup(slice(10264,10556),'Chest')
setgroup(slice(10556,10837),'RightHand')
setgroup(slice(10837,11077),'RightArm')
setgroup(slice(11077,11317),'LeftArm')
setgroup(slice(11317,None),'Hips')
assert np.all(wt>=0) and abs(wt.sum(1)-1).max()<1.e-7
offsets=np.cumsum([0,3859,619,153,5633,292,281,240,240,1380])
faces=np.concatenate([d['F']+o for d,o in zip(src,offsets)])
uv=np.concatenate([d['uv'] for d in src])
mat=np.concatenate([np.full(len(d['F']),i) for i,d in enumerate(src)])
tracks=np.concatenate([np.load('out/b%02d.npz'%n)['r'] for n in range(16)])
rotations=tracks[:,:,:,:3]
translations=tracks[:,:,:,3]-np.einsum('fnij,nj->fni',rotations,rest)
affine=np.concatenate([rotations,translations[:,:,:,None]],3)
def inverse(t,p):
 a=(wt@affine[t].reshape(len(names),12)).reshape(-1,3,4)
 return np.linalg.solve(a[:,:,:3],(p-a[:,:,3])[:,:,None])[:,:,0]
path=Path('private');path.mkdir(exist_ok=True)
with open(path/'R14.mdd','wb') as file:
 file.write(struct.pack('>ii',len(tracks),len(wt)))
 file.write((np.arange(len(tracks))/30).astype('>f4').tobytes())
 t=0
 for n in range(16):
  for p in np.load('out/%02d.npy'%n,mmap_mode='r'):
   q=inverse(t,p)
   if t==0:base=q
   assert np.isfinite(q).all() and np.max(abs(q))<5
   file.write(q.astype('>f4').tobytes());t+=1
np.savez('rig.npz',tracks=tracks,V=base,F=faces,uv=uv,mat=mat,weights=wt,lengths=np.array(lengths)//2)
Path('bones.json').write_text(json.dumps(bones))
print(t,len(wt),len(faces),np.count_nonzero(wt,axis=1).max())
