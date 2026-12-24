from actor import *
import sys
n=int(sys.argv[1])
Path('out').mkdir(exist_ok=True)
poses=[];rig=[]
for i in range(lengths[n]):
 track={};q=frame(n,i,track)
 poses.append(np.concatenate(q).astype('f'))
 rig.append(np.stack(list(track.values())))
p=np.stack(poses)
if n in (2,3):
 from scipy.ndimage import gaussian_filter1d
 # Smooth the outer floating hem periodically, excluding both legs and tassel arms.
 excluded=np.concatenate([*sum([list(pair) for pair in limbs.values()],[]),C[2],C[3]])
 ids=np.setdiff1d(np.where(V[:,2]<.71)[0],excluded)
 a=p[:,ids];weight=ramp(V[ids,2],.71,.25)[None,:,None]
 p[:,ids]=a+weight*(gaussian_filter1d(a,2.35,axis=0,mode='wrap')-a)
assert np.isfinite(p).all()
np.save('out/%02d.npy'%n,p)
np.savez('out/b%02d.npz'%n,names=list(track),r=rig)
print(n,'blade',p[:,10556:10837,2].min(),'maxJump',np.linalg.norm(np.diff(p,axis=0),axis=2).max(),flush=True)
