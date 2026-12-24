"""Isolate the existing Hem_* corrections on the archived R8 strike."""
import bpy,numpy as np,json
from mathutils import Vector as V
from pathlib import Path
s=bpy.context.scene;m=bpy.data.objects['DrawCall_0979'];cam=s.camera
keys=[k for k in m.data.shape_keys.key_blocks if k.name.startswith('Hem_')]
assert len(keys)==80
print('Modifiers',[(o.name,[q.type for q in o.modifiers]) for o in s.objects if o.type=='MESH'],flush=True)
def sample(frame,mute):
 s.frame_set(frame)
 for k in keys:k.mute=mute
 m.data.update();bpy.context.view_layer.update()
 e=m.evaluated_get(bpy.context.evaluated_depsgraph_get())
 return np.array([tuple(e.matrix_world@v.co) for v in e.data.vertices])
stats=[]
for i in range(1,81):
 d=np.linalg.norm(sample(i,True)-sample(i,False),axis=1)*1000
 stats.append(dict(frame=i,max_mm=round(float(d.max()),3),over_1mm=int(sum(d>1))))
Path('cloth.json').write_text(json.dumps(stats,indent=1))
print('Peak',max(stats,key=lambda k:k['max_mm']),flush=True)
s.render.engine='CYCLES';s.cycles.samples=6;s.cycles.use_denoising=False;s.cycles.max_bounces=2;s.render.resolution_percentage=100;s.render.image_settings.file_format='PNG';s.render.use_persistent_data=True
s.render.resolution_x=448;s.render.resolution_y=404;s.render.film_transparent=False
d=V((.65,-1,.16));cam.rotation_mode='QUATERNION';cam.rotation_quaternion=(-d).to_track_quat('-Z','Y')
cam.location=V((-.05,-.03,.49))+d.normalized()*9;cam.data.ortho_scale=1.44
for j,i in enumerate(range(1,81,2)):
 for label,mute in [('off',True),('on',False)]:
  sample(i,mute)
  s.render.filepath=str(Path('frames',f'{label}{j}.png').resolve());bpy.ops.render.render(write_still=True)
