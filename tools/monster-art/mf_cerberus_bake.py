import bpy,sys,math,json,hashlib,re,os
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
args=sys.argv[sys.argv.index('--')+1:];src=Path(args[0]);out=Path(args[1]);out.mkdir(parents=True,exist_ok=True);mode=args[2] if len(args)>2 else 'bake'
if mode!='audit' and any((out/'frames').rglob('*.png')): raise SystemExit('Refuse to mix existing bake frames: use a fresh output directory')
sha=hashlib.sha256(src.read_bytes()).hexdigest();assert sha=='334e9b7c2f3a226ff2a7c335f1bdd4f3620a81166c8ead2e12fad390c18926f3'
bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.fbx(filepath=str(src));sc=bpy.context.scene;arm=next(o for o in sc.objects if o.type=='ARMATURE');meshes=[o for o in sc.objects if o.type=='MESH' and not o.hide_render];assert len(meshes)==1;ad=arm.animation_data
for t in ad.nla_tracks:t.mute=True
clips={a.name.split('|')[1]:a for a in bpy.data.actions};expected={'idle','run','attack_1','attack_2','skill_1','hit_1','dead'};assert set(clips)==expected
spec={'idle':('idle',4,True),'run':('run',6,True),'attack':('attack_1',6,False),'cast':('skill_1',6,False),'hit':('hit_1',2,False),'die':('dead',5,False)}
# Actual source FPS and clip ranges. Sample loop endpoints without duplicated terminal pose.
sourcefps=sc.render.fps/sc.render.fps_base
print('SOURCE_FPS',sourcefps,flush=True)
def activate(a,f):
 ad.action=a;ad.action_slot=a.slots[0];sc.frame_set(math.floor(f),subframe=f-math.floor(f));bpy.context.view_layer.update()
def corners():
 dg=bpy.context.evaluated_depsgraph_get();return [o.evaluated_get(dg).matrix_world@Vector(v) for o in meshes for v in o.evaluated_get(dg).bound_box]
frames={};allcorn=[];bounds={}
for action,(clip,n,loop) in spec.items():
 a=clips[clip];start,end=a.frame_range;times=[start+(end-start)*i/(n if loop else max(1,n-1)) for i in range(n)];
 if action=="attack":times[-1]=start+(end-start)*.9
 if action=="hit":times=[start+(end-start)*.28,start+(end-start)*.64]
 frames[action]=times;ps=[]
 for f in times:activate(a,f);ps.extend(corners())
 allcorn.extend(ps);bounds[action]=[[min(x[i] for x in ps) for i in range(3)],[max(x[i] for x in ps) for i in range(3)]]
activate(clips['idle'],sum(clips['idle'].frame_range)/2);ip=corners();idle_lo=Vector([min(x[i] for x in ip) for i in range(3)]);idle_hi=Vector([max(x[i] for x in ip) for i in range(3)]);pivot=(idle_lo+idle_hi)/2;pivot.z=idle_lo.z
span=max(idle_hi-idle_lo);center=(idle_lo+idle_hi)/2
camd=bpy.data.cameras.new('MF native camera');cam=bpy.data.objects.new('MF native camera',camd);sc.collection.objects.link(cam);sc.camera=cam;camd.type='ORTHO';camd.clip_start=max(span*.001,.0001);camd.clip_end=span*100+100
# Center and scale fixed for each direction across all source actions.
def aim(o,p):o.rotation_euler=(p-o.location).to_track_quat('-Z','Y').to_euler()
def orient(az):
 a=math.radians(az);cam.location=center+Vector((math.sin(a)*3,-math.cos(a)*3,1.65))*span;aim(cam,center);bpy.context.view_layer.update();q=cam.rotation_euler.to_matrix();return q@Vector((1,0,0)),q@Vector((0,1,0))
common_scale=0
for az in (40,140):
 right,up=orient(az);xs=[(p-pivot).dot(right) for p in allcorn];ys=[(p-pivot).dot(up) for p in allcorn];common_scale=max(common_scale,max(abs(min(xs)),abs(max(xs)))/.46,-min(ys)/.31,max(ys)/.61)
def setup_view(az):
 right,up=orient(az);camd.ortho_scale=common_scale;new=pivot+up*(.15*common_scale);cam.location+=new-center;aim(cam,new);bpy.context.view_layer.update();v=world_to_camera_view(sc,cam,pivot);return [round(v.x*256),round((1-v.y)*256)]
for name,offset,e,c,s in [('key',(2,-3,4),900,(1,.91,.81),2.5),('fill',(-3,-1,2),360,(.73,.85,1),3),('rim',(1,3,3),950,(.78,.9,1),2)]:
 d=bpy.data.lights.new(name,'AREA');o=bpy.data.objects.new(name,d);sc.collection.objects.link(o);o.location=center+Vector(offset)*span;d.energy=e*span**2;d.color=c;d.shape='DISK';d.size=s*span;aim(o,center)
sc.world=bpy.data.worlds.new('MF neutral world');sc.world.use_nodes=True;sc.world.node_tree.nodes['Background'].inputs[0].default_value=(.14,.17,.21,1);sc.world.node_tree.nodes['Background'].inputs[1].default_value=.4
sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=4;sc.cycles.use_denoising=True;sc.render.film_transparent=True;sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA';sc.render.resolution_x=256;sc.render.resolution_y=256;sc.render.resolution_percentage=100;sc.view_settings.view_transform='AgX';sc.render.threads_mode='FIXED';sc.render.threads=4
records=[];pivots={};
for direction,az in [('se',40),('ne',140)]:
 pivots[direction]=setup_view(az)
 print('PIVOT',direction,pivots[direction], 'SCALE',camd.ortho_scale,flush=True)
 if mode=='audit' or (mode in ('se','ne') and direction!=mode):continue
 for action,(clip,n,loop) in spec.items():
  p=out/'frames'/direction/action;p.mkdir(parents=True,exist_ok=True);a=clips[clip]
  for k,f in enumerate(frames[action]):
   activate(a,f);dest=p/f'{k:02d}.png';sc.render.filepath=str(dest);
   bpy.ops.render.render(write_still=True)
   records.append({'direction':direction,'action':action,'source_clip':clip,'source_frame':f,'frame':k,'path':str(dest.relative_to(out)),'pivot':pivots[direction],'sha256':hashlib.sha256(dest.read_bytes()).hexdigest()})
# Save editable imported source and authored cameras only; never change runtime.
if mode=='bake':
 activate(clips['idle'],1);setup_view(40);bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(out/'GM06_review.blend'),compress=True)
report={'status':'CANDIDATE_ONLY','model_sha256':sha,'blender':bpy.app.version_string,'fps':sourcefps,'clip_ranges':{k:list(v.frame_range) for k,v in clips.items()},'bounds':bounds,'pivots':pivots,'clip_map':spec,'records':records,'source_framing':'fixed per direction across sampled action bounds; no runtime approval','attack_2':'retained in editable source, not baked into six-action atlas'};(out/('receipt_'+mode+'.json')).write_text(json.dumps(report,indent=2));print('MF_RESULT',json.dumps({'frames':len(records),'fps':sourcefps,'bounds':bounds,'pivots':pivots}),flush=True)
