import bpy,sys,math,json,hashlib,re
from pathlib import Path
from mathutils import Vector
args=sys.argv[sys.argv.index('--')+1:];gm,source,output=args[:3];mode=args[3] if len(args)>3 else 'still';src=Path(source);out=Path(output)/gm;out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
if src.suffix=='.blend':bpy.ops.wm.open_mainfile(filepath=str(src))
elif src.suffix in ('.glb','.gltf'):bpy.ops.import_scene.gltf(filepath=str(src))
elif src.suffix=='.fbx':bpy.ops.import_scene.fbx(filepath=str(src))
sc=bpy.context.scene
# GLTF importer may create tiny custom bone shape objects; exclude shapes and existing scenery.
shapes={p.custom_shape for o in sc.objects if o.type=='ARMATURE' for p in o.pose.bones if p.custom_shape}
meshes=[o for o in sc.objects if o.type=='MESH' and o not in shapes and not o.hide_render]
assert meshes, 'no visual mesh'
for o in list(sc.objects):
 if o.type in ('CAMERA','LIGHT') or (o.type=='MESH' and o not in meshes):o.hide_render=True
arms=[o for o in sc.objects if o.type=='ARMATURE'];actions=list(bpy.data.actions)
# Reuse actual authored clips; multi-slot sources already active on all imported nodes.
def choose(a):
 for o in arms:
  ad=o.animation_data
  if not ad:continue
  if ad.action==a:continue
  if len(a.slots)!=1:raise RuntimeError('multi-slot action selection requires explicit slot map')
  for tr in ad.nla_tracks:tr.mute=True
  ad.action=a;ad.action_slot=a.slots[0]
 # for one-action sources, preserve the existing action slots for all auxiliary objects
 for o in sc.objects:
  if o.animation_data:
   for tr in o.animation_data.nla_tracks:tr.mute=True

def frame(f):
 sc.frame_set(math.floor(f),subframe=f-math.floor(f));bpy.context.view_layer.update()
def bounds():
 dg=bpy.context.evaluated_depsgraph_get();corners=[o.evaluated_get(dg).matrix_world@Vector(p) for o in meshes for p in o.evaluated_get(dg).bound_box];return Vector(tuple(min(v[i] for v in corners) for i in range(3))),Vector(tuple(max(v[i] for v in corners) for i in range(3)))
preferred=next((a for a in actions if a.name.lower() in ('idle','wait') or '|idle|' in a.name.lower()),actions[0] if actions else None)
if preferred:choose(preferred);frame(sum(preferred.frame_range)/2)
lo,hi=bounds();size=hi-lo;center=(hi+lo)/2;span=max(size);assert span>0
# All imported models are Z-up in Blender. Camera orientations provisional (not active game mapping).
cam_data=bpy.data.cameras.new('MF review camera');cam=bpy.data.objects.new('MF review camera',cam_data);sc.collection.objects.link(cam);sc.camera=cam;cam_data.type='ORTHO';cam_data.ortho_scale=span*1.48;cam_data.clip_end=span*100+100;cam_data.clip_start=max(span*.001,.0001)
def aim(o,pt):o.rotation_euler=(pt-o.location).to_track_quat('-Z','Y').to_euler()
def view(az):
 az=math.radians(az);cam.location=center+Vector((math.sin(az)*3,-math.cos(az)*3,1.65))*span;aim(cam,center)
for name,offset,energy,color,scale in [('key',(2,-3,4),1200,(1,.91,.81),2.5),('fill',(-3,-1,2),650,(.73,.85,1),3),('rim',(1,3,3),1100,(.78,.9,1),2)]:
 data=bpy.data.lights.new('MF '+name,'AREA');ob=bpy.data.objects.new(data.name,data);sc.collection.objects.link(ob);ob.location=center+Vector(offset)*span;data.energy=energy*span**2;data.color=color;data.shape='DISK';data.size=scale*span;aim(ob,center)
sc.world=bpy.data.worlds.new('MF Neutral');sc.world.use_nodes=True;sc.world.node_tree.nodes['Background'].inputs[0].default_value=(.14,.17,.21,1);sc.world.node_tree.nodes['Background'].inputs[1].default_value=.6
sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=6;sc.cycles.use_denoising=True;sc.render.film_transparent=True;sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA';sc.render.resolution_x=512 if mode=='still' else 320;sc.render.resolution_y=sc.render.resolution_x;sc.render.resolution_percentage=100;sc.view_settings.view_transform='AgX';sc.render.threads_mode='FIXED';sc.render.threads=4
view(40)
if mode=='still':
 sc.render.filepath=str(out/'beauty.png');bpy.ops.render.render(write_still=True)
else:
 # 2 authored directions, no synthetic attack/hit/death substitutes. Preview all existing clips.
 if gm=='GM06': picked=[a for a in actions if any('|'+x+'|' in a.name.lower() for x in ('idle','run','attack_1','attack_2','skill_1','hit_1','dead'))]
 else:picked=actions
 for a in picked:
  choose(a);start,end=a.frame_range;slug=re.sub(r'[^a-zA-Z0-9_]+','_',a.name).strip('_');d=out/slug;d.mkdir(exist_ok=True)
  n=max(8,min(36,round((end-start)/(sc.render.fps/sc.render.fps_base)*12)))
  for k in range(n):
   frame(start+(end-start)*k/n);view(40);sc.render.filepath=str(d/f'{k:03d}.png');bpy.ops.render.render(write_still=True)
# Save review metadata without changing the original source.
(out/(mode+'_receipt.json')).write_text(json.dumps({'gm':gm,'source':src.name,'source_sha256':hashlib.sha256(src.read_bytes()).hexdigest(),'blender':bpy.app.version_string,'mode':mode,'camera_azimuth':40,'bounds':[list(lo),list(hi)],'actions':[{'name':a.name,'frame_range':list(a.frame_range)} for a in actions],'status':'CANDIDATE_RENDER_NOT_GAMEPLAY'},indent=2))
