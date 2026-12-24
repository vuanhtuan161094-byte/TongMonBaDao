import bpy,numpy as np,json
from mathutils import Vector as V
from pathlib import Path
s=bpy.context.scene;r=bpy.data.objects['JX3_R2_CP_Rig'];b=r.pose.bones
m=bpy.data.objects['DrawCall_0979'];labels=json.load(open('regions.json'))
rest=json.load(open('rest_audit.json'))['joints']
for o in list(s.objects):
 if o.type=='MESH':o.hide_render=True
def mat(name,color):
 t=bpy.data.materials.new(name);t.use_nodes=True
 n=t.node_tree.nodes.new('ShaderNodeEmission');n.inputs[0].default_value=(*color,1)
 t.node_tree.links.new(n.outputs[0],t.node_tree.nodes.get('Material Output').inputs[0]);return t
skin=mat('measured',(.36,.46,.53));active=mat('change',(.06,1,.69));estimated=mat('estimate',(1,.55,.12));prev=mat('R7',(1,.15,.12))
s.world=bpy.data.worlds.new('Inspection');s.world.color=(.014,.026,.046)
s.view_settings.view_transform='Standard';s.view_settings.look='None'
s.render.engine='CYCLES';s.cycles.samples=2;s.cycles.max_bounces=0;s.cycles.use_denoising=False
s.render.film_transparent=False;s.render.resolution_x=420;s.render.resolution_y=860;s.render.resolution_percentage=100;s.render.image_settings.file_format='PNG'
cam=s.camera;cam.data.ortho_scale=1.635
ids=set(labels['skin_mask_only'])
faces=[tuple(f.vertices) for f in m.data.polygons if all(i in ids for i in f.vertices)]
mesh=bpy.data.meshes.new('Diagnostic skin mask only')
mesh.from_pydata([v.co[:] for v in m.data.vertices],[],faces)
surface=bpy.data.objects.new('Diagnostic',mesh);s.collection.objects.link(surface);mesh.materials.append(skin)
def line(name,points,material,width):
 curve=bpy.data.curves.new(name,'CURVE');curve.dimensions='3D';curve.bevel_depth=width;curve.bevel_resolution=2;curve.use_fill_caps=True
 path=curve.splines.new('POLY');path.points.add(len(points)-1)
 for x,p in zip(path.points,points):x.co=(*p,1)
 ob=bpy.data.objects.new(name,curve);s.collection.objects.link(ob);curve.materials.append(material);return ob
directions={'front':V((0,-1,0)),'side':V((1,0,0)),'back':V((0,1,0)),'oblique':V((.71,-.71,0)).normalized()}
for view,dir in directions.items():
 cam.location=V((-.055,-.082,.736))+dir*6;cam.rotation_euler=(-dir).to_track_quat('-Z','Y').to_euler()
 highlights=[]
 for name in rest:
  if name=='neck':continue
  p=b[name]
  q=V(rest[name]['old'])
  if view!='oblique' and (p.head-q).length>.01:
   highlights.append(line('old',[q+dir*.5,q+dir*.526],prev,.010))
  col=estimated if name.split('.')[0] in ['spine','clavicle','pelvis','thigh','chest','upper_arm'] else active
  highlights.append(line('path',[p.head+dir*.6,p.tail+dir*.6],col,.0034))
  highlights.append(line('pivot',[p.head+dir*.62,p.head+dir*.65],col,.008))
 s.render.filepath=str(Path('joints',view+'.png').resolve());bpy.ops.render.render(write_still=True)
 for o in highlights:bpy.data.objects.remove(o,do_unlink=True)
cam.location=V((5,-.075,.715));cam.rotation_euler=V((-1,0,0)).to_track_quat('-Z','Y').to_euler()
cam.data.ortho_scale=1.69;s.render.resolution_x=440;s.render.resolution_y=700
for f in range(1,10):
 s.frame_set(f);bs=m.evaluated_get(bpy.context.evaluated_depsgraph_get())
 for v in mesh.vertices:v.co=bs.data.vertices[v.index].co
 mesh.update()
 s.render.filepath=str(Path('joints',f'isolated{f}.png').resolve());bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(surface,do_unlink=True)
for o in s.objects:
 if o.type=='MESH' and o.name!='DrawCall_0947':o.hide_render=False
cam.location=(3.8,-7.1,1.48);cam.rotation_euler=(V((-.06,-.07,.82))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.ortho_scale=1.96
s.render.resolution_x=400;s.render.resolution_y=560;s.cycles.samples=6;s.cycles.max_bounces=2;s.view_settings.view_transform='AgX'
for f in range(1,10):
 s.frame_set(f);s.render.filepath=str(Path('joints',f'bend{f}.png').resolve());bpy.ops.render.render(write_still=True)
