import bpy,math,numpy as np
from mathutils import Vector as V, Matrix as M
from pathlib import Path
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
bpy.ops.import_scene.fbx(filepath=str(next(Path('.').glob('*.FBX')).resolve()),use_image_search=False,automatic_bone_orientation=False,use_anim=False)
assert len(s.objects)==324 and all(o.type=='MESH' for o in s.objects)
offset=V(np.load('trans.npy'))
def mat(name,c):
 m=bpy.data.materials.new(name);m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*c,1);p.inputs['Roughness'].default_value=.62
 return m
base=mat('clay',(.52,.59,.69));hair=mat('hair',(.19,.25,.33));metal=mat('trim',(.45,.32,.16))
for o in list(s.objects):
 if o.name not in ['DrawCall_'+i for i in ['0908.001','0914','0947','0979','0993']]:
  bpy.data.objects.remove(o,do_unlink=True);continue
 o.matrix_world=M.Translation(offset)@M.Scale(.01,4)@o.matrix_world.copy()
 o.data.materials.clear();o.data.materials.append(hair if '0908' in o.name else metal if '0947' in o.name or '0914' in o.name else base)
assert len(s.objects)==5
s.world=bpy.data.worlds.new('studio');s.world.color=(.028,.043,.07)
center=V((-.058,-.06,.844))
for p,power,c,size in [((-2,-3,3.5),280,(1,.91,.83),2),((2,-1,2),145,(.63,.8,1),2),((.5,1.6,2.7),295,(.87,.95,1),1.4)]:
 bpy.ops.object.light_add(type='AREA',location=p);l=bpy.context.object;l.data.energy=power;l.data.color=c;l.data.shape='DISK';l.data.size=size;l.rotation_euler=(center-V(p)).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add();cam=s.camera=bpy.context.object;cam.data.type='ORTHO';cam.data.ortho_scale=2.0
s.render.engine='CYCLES';s.cycles.samples=10;s.cycles.use_denoising=False;s.cycles.max_bounces=2;s.render.resolution_percentage=100;s.render.image_settings.file_format='PNG';s.render.use_persistent_data=True
s.render.resolution_x=552;s.render.resolution_y=672
for i in range(48):
 a=math.tau*i/48;v=V((math.sin(a),-math.cos(a),.045)).normalized()
 cam.location=center+v*8;cam.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler()
 s.render.filepath=str(Path('frames',f'raw{i}.png').resolve());bpy.ops.render.render(write_still=True)
