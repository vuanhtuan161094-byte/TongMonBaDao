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

o=bpy.data.objects['DrawCall_0947']
back=b['weapon_back']
print('parent',back.parent.name)
card=w.data.shape_keys.key_blocks['Pendant_swing']
pivot=(w.data.vertices[225].co+w.data.vertices[226].co)*.5
anchor=V((-.028,.105,.001))
for i in range(224,232):
 card.data[i].co=anchor+Q((0,0,1),-1.14)@(w.data.vertices[i].co-pivot)
center=V((-.065,.024,1.036))
angles=Q((1,0,0),.46)@Q((0,1,0),.90)@Q((0,0,1),-.30)
for f in range(1,81):
 s.frame_set(f)
 torso=b['chest'];offset=torso.matrix@torso.bone.matrix_local.inverted()
 pos=M.Translation(V((-.058,.15,1.074)))@angles.to_matrix().to_4x4()@M.Translation(-center)
 back.matrix=offset@pos@back.bone.matrix_local
 for name in ['rotation_quaternion','location']:back.keyframe_insert(name,frame=f)
s.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=str(Path('JX3-R8.blend').resolve()),compress=True)
