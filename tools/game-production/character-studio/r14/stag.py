import numpy as np
from render import src
from scipy.ndimage import gaussian_filter1d
data=np.load('stag.npz')
animals=data['V']
# Sample the dorsal surface just behind withers, with a cyclic filter on the seat.
points=animals[0]
patch=np.where((abs(points[:,0])<.084)&(abs(points[:,1]-.112)<.083)&(points[:,2]>1.495))[0]
assert len(patch)>12
seat=gaussian_filter1d(animals[:,patch].mean(1),.85,axis=0,mode='wrap')
body=dict(F=data['F'],uv=data['uv'],tex=data['tex'].astype('f'))
body['tex'][:,:,3]=1
src.append(body)
def gallop(i):
 j=i%24
 p=animals[j].copy();p[:,2]+=.017
 return p,seat[j]+[0,0,.138]
