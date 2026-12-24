import hashlib
from pathlib import Path
assert hashlib.sha256(Path('r6/components.json').read_bytes()).hexdigest()=='c14e3e3e15edb153150df90c971278157902297ee2051315e790e0232688e6a5'
import bpy, numpy as np,json,math
from mathutils import Vector as V,Matrix as M,Quaternion as Q
from pathlib import Path
s=bpy.context.scene
r=bpy.data.objects['JX3_R2_CP_Rig'];b=r.pose.bones
m=bpy.data.objects['DrawCall_0979'];c=json.load(open('r6/components.json'))[m.name]
w=next(o for o in s.objects if o.name.startswith('JX3_Auth'))
h=b['hand.R'].bone.matrix_local.copy()
s.frame_set(1)
def points(o):
 e=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
 return np.array([tuple(e.matrix_world@v.co) for v in e.data.vertices])

import bpy,json,numpy as np
m=bpy.data.objects['DrawCall_0979'];c=json.load(open('r6/components.json'))[m.name]
for z in [.72]:
 g={i:set() for i in c[0]['idx'] if m.data.vertices[i].co.z<z}
 for e in m.data.edges:
  a,b=e.vertices
  if a in g and b in g:g[a].add(b);g[b].add(a)
 out=[]
 while g:
  todo={next(iter(g))};vs=[]
  while todo:
   v=todo.pop()
   if v in g:todo.update(g.pop(v));vs.append(v)
  out.append(vs)

legs={};soles={}
for g in out:
 if len(g) not in (105,20):continue
 side='R' if np.mean([m.data.vertices[i].co.x for i in g])<-.05 else 'L'
 (legs if len(g)==105 else soles)[side]=g
cloth=[v.index for v in m.data.vertices if any(m.vertex_groups[g.group].name.startswith(('panel.','edge.')) and g.weight>0 for g in v.groups)]
leg=set(sum(legs.values(),[])+sum(soles.values(),[])+sum([c[k]['idx'] for k in [5,9,10,22,41,42,43,50,56,57,79]],[]))
from mathutils.bvhtree import BVHTree
def tris(ids):return [tuple(t.vertices) for t in m.data.loop_triangles if all(i in ids for i in t.vertices)]
tl=tris(leg);tc=tris(set(cloth))
def overlaps(a):
 x=a.tolist()
 return BVHTree.FromPolygons(x,tc,all_triangles=True).overlap(BVHTree.FromPolygons(x,tl,all_triangles=True))
b=r.pose.bones


tips={'index':[3794,3795,3796,3808,3809,3811],'middle':[3840,3841,3850,3851,3839,3852],'ring':[3783,3788,3785,3789,3784,3787],'little':[3741,3742,3743,3745,3771],'thumb':[1584,1586,1587,1589,1591]}
tree=BVHTree.FromObject(w,bpy.context.evaluated_depsgraph_get())
def contact(a):
 inv=w.matrix_world.inverted()
 def dist(i):
  p=inv@V(a[i]);near,n,_,d=tree.find_nearest(p)
  return round(d*1000*(1 if (p-near).dot(n)>0 else -1),3)
 return {k:[dist(i) for i in ids] for k,ids in tips.items()}

# The pad sample uses barycentric points across the triangles touching each distal vertex set.
th=tris(set(c[1]['idx']));tw=[tuple(t.vertices) for t in w.data.loop_triangles]
o=bpy.data.objects['DrawCall_0947'];tb=[tuple(t.vertices) for t in o.data.loop_triangles];tm=[tuple(t.vertices) for t in m.data.loop_triangles]
def bvh(a,t):return BVHTree.FromPolygons(a.tolist(),t,all_triangles=True)
uv=np.array([[i/8,j/8,(8-i-j)/8] for i in range(9) for j in range(9-i)])
D=[];ref=None
for f in range(1,81):
 s.frame_set(f);a=points(m);wp=points(w)
 va=bvh(a,th);vw=bvh(wp,tw);vb=bvh(points(o),tb)
 tip_samples={}
 for n,vs in tips.items():
  tr=np.array([t for t in th if any(i in vs for i in t)])
  tip_samples[n]=round(min(vw.find_nearest(V(p))[3] for p in (uv@a[tr]).reshape(-1,3))*1000,4)
 inv=np.array(w.matrix_world.inverted())
 frame=a[c[1]['idx']]@inv[:3,:3].T+inv[:3,3]
 if ref is None:ref=frame
 pad_ids=list(set(sum(tips.values(),[])))
 along=(a[pad_ids]@inv[:3,:3].T+inv[:3,3])[:,1]
 D.append(dict(frame=f,cloth_leg=len(overlaps(a)),hand_sword=len(va.overlap(vw)),back_body=len(vb.overlap(bvh(a,tm))),back_weapon=len(vb.overlap(vw)),min_pad_mm=tip_samples,lowest_cloth_mm=float(a[cloth,2].min()*1000),axial_mm=[float(along.min()*1000),float(along.max()*1000)],grip_drift_mm=(w.location-b['hilt.R'].head).length*1000,angles_deg={n:math.degrees(b[n].rotation_quaternion.angle) for n in ['loop','pin','dropR','dropL'] if n in b}))
tag='R8' if len(b)>42 else 'R7'
Path(tag+'-audit.json').write_text(json.dumps(D,indent=1))
for k in ['cloth_leg','hand_sword','back_body','back_weapon']:
 print(k,sum(i[k]>0 for i in D),sum(i[k] for i in D),max(i[k] for i in D))
print('pad mm',np.min([list(d['min_pad_mm'].values()) for d in D],axis=0),np.max([list(d['min_pad_mm'].values()) for d in D],axis=0))
print('axial mm',D[0]['axial_mm'],'low',min(d['lowest_cloth_mm'] for d in D),'socket',max(d['grip_drift_mm'] for d in D))
print('head',np.max([list(d['angles_deg'].values()) for d in D],axis=0))
