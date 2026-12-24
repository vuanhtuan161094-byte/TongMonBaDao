import bpy,numpy as np,json,math
from mathutils import Quaternion
s=bpy.context.scene;s.frame_set(157);r=bpy.data.objects['R13.Rig'];o=bpy.data.objects['R13.JX3-04']
r.animation_data_clear()
weights=np.zeros((len(o.data.vertices),len(o.vertex_groups)))
for v in o.data.vertices:
 for g in v.groups:weights[v.index,g.group]=g.weight
assert np.max(abs(weights.sum(1)-1))<1e-6
def points():
 bpy.context.view_layer.update()
 v=np.empty((12697,3),np.float32)
 o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.vertices.foreach_get('co',v.ravel())
 return v
v=points()
print('WEIGHTS',len(v),np.max(abs(weights.sum(1)-1)),np.count_nonzero(weights,axis=1).max())
for side in ['Left','Right']:
 opp=weights[:,o.vertex_groups[('Right' if side=='Left' else 'Left')+'Hand'].index]>.999
 for part in ['Clavicle','Arm','ForeArm','Hand','UpLeg','Leg','Foot']:
  b=r.pose.bones[side+part];store=b.rotation_quaternion.copy()
  b.rotation_quaternion=store@Quaternion((1,0,0),math.radians(15))
  delta=np.linalg.norm(points()-v,axis=1)*1000
  print(side+part,int((delta>.1).sum()),delta[opp].max(),delta[10556:10837].max())
  assert (delta>.1).sum()>0 and delta[opp].max()<.01
  b.rotation_quaternion=store
assert np.max(abs(points()-v))<.00001
