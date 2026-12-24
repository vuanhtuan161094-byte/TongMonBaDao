import bpy,numpy as np,os
from mathutils import Vector
from pathlib import Path
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.abspath('deer.glb'))
s=bpy.context.scene
r=next(o for o in s.objects if o.type=='ARMATURE')
m=next(o for o in s.objects if o.type=='MESH')
print([(a.name,list(a.frame_range)) for a in bpy.data.actions],flush=True)
print(m.name,len(m.data.vertices),m.matrix_world,[(p.name,(r.matrix_world@p.head)[:]) for p in r.pose.bones if p.name in ['head','chest','hips','spine_03','spine_02']],flush=True)
print([(n.image.name,n.image.size[:]) for n in m.data.materials[0].node_tree.nodes if n.type=='TEX_IMAGE'],flush=True)
for tr in r.animation_data.nla_tracks:tr.mute=True
r.animation_data.action=next(a for a in bpy.data.actions if a.name.lower().startswith('idle'))
a,b=r.animation_data.action.frame_range
def points():
 e=m.evaluated_get(bpy.context.evaluated_depsgraph_get())
 x=np.empty((len(e.data.vertices),3),'f');e.data.vertices.foreach_get('co',x.ravel());M=np.array(m.matrix_world);return (x@M[:3,:3].T+M[:3,3]).astype('f')
s.frame_set(1);np.save('rest.npy',points())
