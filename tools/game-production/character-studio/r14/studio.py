"""Bind the R14 visual copy to a new FK skeleton. Run on a private R8 copy."""
import bpy,numpy as np,json,os
from mathutils import Matrix
from pathlib import Path
d=np.load('rig.npz');bones=json.load(open('bones.json'));names=list(bones)
s=bpy.context.scene
mats=[next(o for o in s.objects if o.type=='MESH' and 'DrawCall' in o.name and code in o.name).data.materials[0] for code in ['0979','0908','0914','0993','0947','0411']]
for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
for m in list(s.timeline_markers):s.timeline_markers.remove(m)
for name,color in [('Sleeves.R',(.068,.04,.151,1)),('Sleeves.L',(.068,.04,.151,1)),('Lining',(.055,.036,.114,1))]:
 mat=bpy.data.materials.new(name);mat.diffuse_color=color;mats.append(mat)
s.render.fps=30;s.render.fps_base=1;s.frame_start=1;s.frame_end=len(d['tracks'])
for f,name in zip(np.cumsum([1,*d['lengths']]),'Idle Ready Walk Run Cut Sweep Reverse Spin Heavy Evade Hit Fall Meditation SwordFlight StagRide SwordCommand'.split()):
 s.timeline_markers.new(name,frame=int(f))
arm=bpy.data.armatures.new('R14.FK');r=bpy.data.objects.new('R14.Rig',arm);s.collection.objects.link(r)
bpy.context.view_layer.objects.active=r;r.select_set(True);bpy.ops.object.mode_set(mode='EDIT')
for name,(a,b,parent) in bones.items():
 bone=arm.edit_bones.new(name);bone.head=a;bone.tail=b
 if parent:bone.parent=arm.edit_bones[parent]
bpy.ops.object.mode_set(mode='OBJECT');arm.display_type='STICK';r.show_in_front=False
mesh=bpy.data.meshes.new('R14.Skin');mesh.from_pydata(d['V'].tolist(),[],d['F'].tolist());mesh.update()
o=bpy.data.objects.new('R14.JX3-04',mesh);s.collection.objects.link(o)
for m in mats:mesh.materials.append(m)
mesh.polygons.foreach_set('material_index',d['mat'].astype(np.int32))
mesh.polygons.foreach_set('use_smooth',np.ones(len(mesh.polygons),bool))
uv=mesh.uv_layers.new(name='UVMap')
uv.data.foreach_set('uv',np.ascontiguousarray(d['uv'],np.float32).ravel())
for name,w in zip(names,d['weights'].T):
 g=o.vertex_groups.new(name=name)
 for idx in np.flatnonzero(w):g.add([int(idx)],float(w[idx]),'REPLACE')
cache=o.modifiers.new('Surface correctives in bind space','MESH_CACHE')
cache.cache_format='MDD';cache.filepath=os.path.abspath('private/R14.mdd');cache.frame_start=1;cache.forward_axis='POS_Y';cache.up_axis='POS_Z';cache.interpolation='NONE'
skin=o.modifiers.new('R14 normalized weights','ARMATURE');skin.object=r
act=bpy.data.actions.new('R14 | Sword study');r.animation_data_create();r.animation_data.action=act
tracks=d['tracks'];count=len(tracks)
for j,name in enumerate(names):
 b=r.pose.bones[name];b.rotation_mode='QUATERNION'
 bind=np.array(b.bone.matrix_local);pose=np.tile(np.eye(4),(count,1,1))
 pose[:,:3,:3]=tracks[:,j,:,:3]@bind[:3,:3];pose[:,:3,3]=tracks[:,j,:,3]
 if b.parent:
  par=np.array(b.parent.bone.matrix_local)
  k=names.index(b.parent.name);p=np.tile(np.eye(4),(count,1,1))
  p[:,:3,:3]=tracks[:,k,:,:3]@par[:3,:3];p[:,:3,3]=tracks[:,k,:,3]
  local=np.linalg.inv(bind)@par@np.linalg.inv(p)@pose
 else:local=np.linalg.inv(bind)@pose
 qs=np.array([Matrix(row.tolist()).to_quaternion()[:] for row in local])
 for t in range(1,count):
  if qs[t-1]@qs[t]<0:qs[t]*=-1
 for prop,values in [('location',local[:,:3,3]),('rotation_quaternion',qs)]:
  for channel,y in enumerate(values.T):
   curve=act.fcurves.new(b.path_from_id(prop),index=channel,action_group=name)
   pts=curve.keyframe_points;pts.add(count)
   pts.foreach_set('co',np.column_stack([np.arange(1,count+1),y]).astype('f').ravel())
   for key in pts:key.interpolation='LINEAR'
   curve.update()
exec(open('mount.inc').read())
for area in bpy.context.screen.areas:
 if area.type=='VIEW_3D':
  a=area.spaces.active;a.overlay.show_overlays=False;a.shading.color_type='TEXTURE';a.region_3d.view_location=(0,0,.82);a.region_3d.view_distance=2.6
bpy.ops.file.pack_all()
cache.filepath=os.path.abspath('private/R14.mdd')
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('private/JX3-R14.blend'),relative_remap=True,compress=True)
