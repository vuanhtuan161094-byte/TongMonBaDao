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
r.animation_data.action=next(a for a in bpy.data.actions if a.name.lower().startswith('run'))
a,b=r.animation_data.action.frame_range
def points():
 e=m.evaluated_get(bpy.context.evaluated_depsgraph_get())
 x=np.empty((len(e.data.vertices),3),'f');e.data.vertices.foreach_get('co',x.ravel());M=np.array(m.matrix_world);return (x@M[:3,:3].T+M[:3,3]).astype('f')
poses=[]
for i in range(24):
 f=a+(b-a)*i/24;s.frame_set(int(f),subframe=f-int(f))
 v=points();poses.append(v)
 if i%6==0:print(i,v.min(0),v.max(0),flush=True)
d=m.data;d.calc_loop_triangles();F=np.empty((len(d.loop_triangles),3),'i');loops=F.copy()
d.loop_triangles.foreach_get('vertices',F.ravel());d.loop_triangles.foreach_get('loops',loops.ravel())
u=np.empty((len(d.loops),2),'f');d.uv_layers.active.data.foreach_get('uv',u.ravel())
img=next(n.image for n in d.materials[0].node_tree.nodes if n.type=='TEX_IMAGE' and n.image.colorspace_settings.name=='sRGB')
x,y=img.size;pixels=np.empty((y,x,4),'f');img.pixels.foreach_get(pixels.ravel())
np.savez('stag.npz',V=poses,F=F,uv=u[loops],tex=(np.clip(pixels,0,1)*255).astype('uint8'))
