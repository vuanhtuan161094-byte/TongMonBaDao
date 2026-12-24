import numpy as np,json
from scipy.spatial import cKDTree
a=np.load('raw.npz');t=np.load('target.npz')
src=a['DrawCall_0979']*.01;ref=t['DrawCall_0979'];tree=cKDTree(ref)
trans=(ref.min(0)+ref.max(0)-src.min(0)-src.max(0))/2
for i in range(8):
 d,ids=tree.query(src+trans);trans=np.median(ref[ids]-src,0)
report=dict(offset=trans.tolist(),scale=.01,meshes={})
for k in t:
 name=k+('.001' if k.endswith('908') else '')
 p=a[name]*.01+trans
 report['meshes'][k]=dict(raw=name,raw_vertices=len(p),fit_vertices=len(t[k]),max_fit_to_raw_mm=float(max(cKDTree(p).query(t[k])[0])*1000),max_raw_to_fit_mm=float(max(cKDTree(t[k]).query(p)[0])*1000))
assert report['meshes']['DrawCall_0979']['max_fit_to_raw_mm']<.001
np.save('trans.npy',trans)
with open('compare.json','w') as f:json.dump(report,f,indent=2)
