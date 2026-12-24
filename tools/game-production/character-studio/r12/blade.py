import bpy,numpy as np
from pathlib import Path
for path in Path('.').glob('KBS*.fbx'):
 bpy.ops.wm.read_factory_settings(use_empty=True)
 s=bpy.context.scene
 bpy.ops.import_scene.fbx(filepath=str(path.resolve()),use_anim=True)
 print([(o.name,o.type,o.parent_bone) for o in s.objects])
 r=next(o for o in s.objects if o.type=='ARMATURE')
 w=next(o for o in s.objects if 'Sword' in o.name and o.type=='MESH')
 a=np.array([v.co[:] for v in w.data.vertices]);h=r.pose.bones['RightHand'];print(a.min(0),a.max(0))
 s.frame_set(1);p=np.array([w.matrix_world@v.co for v in w.data.vertices]);q=np.array(r.matrix_world@h.head)
 i=np.argmax(np.linalg.norm(p-q,axis=1));tip=w.data.vertices[int(i)].co
 print(path,p.min(0),p.max(0),q,p[i])
 arr=[]
 for f in range(1,int(r.animation_data.action.frame_range[1])+1):
  s.frame_set(f);arr.append([list(w.matrix_world@tip),list(r.matrix_world@h.head)])
 np.save(path.stem.split('_')[1]+'tip.npy',np.array(arr))
