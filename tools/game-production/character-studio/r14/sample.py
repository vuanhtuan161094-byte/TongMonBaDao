from actor import *
import sys
n=int(sys.argv[1])
p=[];rig=[]
for i in range(0,lengths[n],2):
 tr={};q=frame(n,i,tr)
 if not len(q[5]):
  # Park the hand blade as a zero-area mesh inside the torso in the non-sword poses.
  q[5]=np.tile(tr['Chest'][:,3],(281,1))
 p.append(np.concatenate(q[:9]).astype('f'));rig.append(np.stack(list(tr.values())))
assert np.isfinite(p).all()
np.save('out/%02d.npy'%n,np.stack(p))
np.savez('out/b%02d.npz'%n,r=rig,names=list(tr))
