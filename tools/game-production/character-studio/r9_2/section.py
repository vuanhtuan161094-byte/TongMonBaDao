import bpy,numpy as np,json
m=bpy.data.objects['DrawCall_0979'];b=bpy.data.objects['JX3_R2_CP_Rig'].data.bones
v=np.array([p.co[:] for p in m.data.vertices])*1000
reg=json.load(open('../regions.json'))
from pathlib import Path
out={}
for side in 'RL':
 for name in ['upper_arm','forearm','hand','thigh','shin','foot','toe']:
  n=name+'.'+side;h=np.array(b[n].head_local)*1000
  ids=set(reg[side+('_arm' if name in ['upper_arm','forearm','hand'] else '_leg')])
  pts=[]
  for edge in m.data.edges:
   i,j=edge.vertices
   if i not in ids or j not in ids:continue
   x,y=sorted([v[i],v[j]],key=lambda p:p[2])
   if x[2]<=h[2]<y[2]:pts.append(x+(y-x)*((h[2]-x[2])/(y[2]-x[2])))
  p=np.unique(np.round(pts,3),axis=0)
  d=out[n]=dict(crossings=len(p))
  if len(p)>=3:
   lo,hi=p.min(0)[:2],p.max(0)[:2]
   d.update(midpoint_delta_xy_mm=np.round((lo+hi)/2-h[:2],2).tolist(),offset_mm=round(float(np.linalg.norm((lo+hi)/2-h[:2])),2),outside_bounding_box=bool(np.any((h[:2]<lo)|(h[:2]>hi))))
  print(n,d)
Path('sections.json').write_text(json.dumps(out,indent=2))
