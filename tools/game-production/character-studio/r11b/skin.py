import numpy as np,json
from scipy.sparse import csr_matrix,diags
d=np.load('shell.npz');V=d['V'];F=d['F']
N=list(np.load('donor.npz')['N']);J={k:np.array(a[0]) for k,a in json.load(open('rig.json')).items()}
# Regularize nearly degenerate triangles left by iso-surface simplification.
e=np.vstack([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]])
p=csr_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(len(V),len(V)))
p=diags(1/np.maximum(1,p.sum(axis=1).A1))@p
for _ in range(5):
    smooth=.52*np.where((V[:,2]>1.20)&(abs(V[:,0]+.057)>.48),.25,1)[:,None]
    V=V+smooth*(p@V-V)
V[:,2]=np.maximum(V[:,2],0)
x,y,z=V.T;C=-.057
W={n:np.zeros(len(V)) for n in N}
def ramp(x,l,h):
    p=np.clip((x-l)/(h-l),0,1)
    return p*p*(3-2*p)
# Reconcile thorax with the narrow clearance between the measured hanging arms.
rib=(1-ramp(abs(x-C),.141,.21))*ramp(z,1.04,1.17)*(1-ramp(z,1.231,1.293))
V[:,0]=C+(x-C)*(1-.17*rib)
def dist(a,b):
    u=b-a;t=np.clip(np.sum((V-a)*u,axis=1)/np.dot(u,u),0,1)
    return np.linalg.norm((V-a)-t[:,None]*u,axis=1)
available=np.ones(len(V))
for side,sg in [('Left',1),('Right',-1)]:
    A,E,H,U,K,L,T=[J[side+n] for n in ('Arm','ForeArm','Hand','UpLeg','Leg','Foot','ToeBase')]
    # Partition shoulders and pelvis first, then blend along anatomical segments.
    ax=(x-A[0])*sg
    shoulder=np.maximum(ramp(ax,.04,.08),ramp(ax,-.103,-.012)*ramp(z,1.150,1.226)*(1-ramp(z,1.344,1.388)))
    arm=ramp(ax,-.044,.071)*np.maximum(ramp(z,1.212,1.272),ramp(ax,.012,.077))
    elbow=ramp((x-E[0])*sg,-.046,.042)
    wrist=ramp((x-H[0])*sg,-.026,.023)
    W[side+'Shoulder']=shoulder*(1-arm)
    roll=ramp(ax,.012,.185)
    W[side+'Arm']=shoulder*arm*(1-elbow)*(.3+.7*roll)
    W[side+'ArmRoll']=shoulder*arm*(1-elbow)*(.7-.7*roll)
    roll=ramp((x-E[0])*sg,-.004,.120)
    W[side+'ForeArm']=elbow*(1-wrist)*(1-.92*roll)
    W[side+'ForeArmRoll']=elbow*(1-wrist)*.92*roll
    # Label digits by nearest articulated segment, restricting cross-finger diffusion.
    dn=[];ds=[]
    for finger in ['Thumb','Index','Middle','Ring','Pinky']:
        names=[side+'Hand'+finger+str(i) for i in range(1,5)]
        for n,t in zip(names,names[1:]):
            dn.append(n);ds.append(dist(J[n],J[t]))
    distances=np.stack(ds,1);thumb=distances[:,:3].min(1)<distances[:,3:].min(1)
    digit=wrist*ramp((x-H[0])*sg,np.where(thumb,.018,.056),np.where(thumb,.044,.080))
    phi=np.exp(-(distances**2-distances.min(1)[:,None]**2)/(.006**2))
    phi/=phi.sum(1,keepdims=True)
    for i,n in enumerate(dn):W[n]=digit*phi[:,i]
    W[side+'Hand']=wrist-digit
    available-=shoulder
    leg=(1-ramp(z,.658,.915))*ramp((x-C)*sg,-.012,.012+.070*ramp(z,.566,.775))
    knee=1-ramp(z,K[2]-.061,K[2]+.060)
    ankle=1-ramp(z,L[2]-.034,L[2]+.036)
    toe=1-ramp(y,T[1]-.018,T[1]+.023)
    roll=1-ramp(z,.52,.76)
    W[side+'UpLeg']=leg*(1-knee)*(1-.86*roll)
    W[side+'UpLegRoll']=leg*(1-knee)*.86*roll
    roll=1-ramp(z,.14,.38)
    W[side+'Leg']=leg*knee*(1-ankle)*(1-.86*roll)
    W[side+'LegRoll']=leg*knee*(1-ankle)*.86*roll
    W[side+'Foot']=leg*ankle*(1-toe)
    W[side+'ToeBase']=leg*ankle*toe
    available-=leg
for name,a,b in [('Hips',.855,.998),('Spine',.984,1.113),('Spine1',1.105,1.231),('Spine2',1.297,1.375),('Neck',1.37,1.428)]:
    W[name]=available*(1-ramp(z,a,b))
    available-=W[name]
W['Head']=available
w=np.stack(list(W.values()),axis=1)
e=np.vstack([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]])
p=csr_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(len(V),len(V)))
p=diags(1/np.maximum(1,p.sum(axis=1).A1))@p
assert np.min(w)>-1e-5
for _ in range(5):w=.68*w+.32*(p@w)
w[w<.001]=0
assert np.min(w.sum(1))>.98
w/=w.sum(1,keepdims=True)
np.savez('skin.npz',V=V,N=N,W=w,F=F)
print('min per-group peak',w.max(0).min(),'max influences',(w>0).sum(1).max())
