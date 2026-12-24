import bpy,numpy as np,json
from pathlib import Path
from mathutils import Matrix
s=bpy.context.scene;s.frame_set(1)
b=bpy.data.objects['JX3_R2_CP_Rig'].pose.bones
hand=b['hand.R'];inv=hand.bone.matrix_local@hand.matrix.inverted()
for o in s.objects:
 if o.type!='MESH' or 'DrawCall' not in o.name:continue
 d=o.data;d.calc_loop_triangles();e=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
 v=np.array([p.co[:] for p in d.vertices]);nm=o.name[-4:]
 if '0411' in o.name:
  nm='0411';v=np.array([inv@o.matrix_world@p.co for p in e.data.vertices])
  np.save('local.npy',np.array(inv@o.matrix_world));print('sword',v.min(0),v.max(0))
 if nm=='0979':
  g=np.array([inv@p.co for p in e.data.vertices]);np.save('fist.npy',g)
  print('hand',hand.bone.head_local,inv)
 f=np.array([t.vertices[:] for t in d.loop_triangles]);uv=np.array([[d.uv_layers.active.data[i].uv[:] for i in t.loops] for t in d.loop_triangles])
 mat=d.materials[0];imgs=[n.image for n in mat.node_tree.nodes if n.type=='TEX_IMAGE']
 for n in mat.node_tree.nodes:
  if n.type=='MATH': print(nm,n.name,n.operation,[i.default_value for i in n.inputs])
 for j,img in enumerate(imgs):
  x,y=img.size;raw=np.empty(x*y*4,np.float32);img.pixels.foreach_get(raw)
  if j==0:
   rgba=raw.reshape(y,x,4).copy()
  elif 'spec' in img.name:np.save(nm+'_alpha.npy',raw.reshape(y,x,4)[:,:,3])
 print(nm,len(f),np.percentile(rgba[:,:,3],[0,20,50,90,100]),uv.min(),uv.max())
 np.savez(nm+'.npz',V=v,F=f,uv=uv,tex=rgba)
for path in sorted(Path('.').glob('KBS*fbx')):
 bpy.ops.wm.read_factory_settings(use_empty=True)
 s=bpy.context.scene;s.render.fps=60
 bpy.ops.import_scene.fbx(filepath=str(path.resolve()),use_anim=True)
 r=next(o for o in s.objects if o.type=='ARMATURE')
 a=r.animation_data.action;names=[p.name for p in r.pose.bones]
 frames=[]
 for f in range(int(a.frame_range[0]),int(a.frame_range[1])+1):
  s.frame_set(f)
  frames.append([list(r.matrix_world@p.head) for p in r.pose.bones])
 print(path,len(frames),names[:6])
 np.savez(path.stem.split('_')[1]+'.npz',P=np.array(frames),N=names)
