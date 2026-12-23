import bpy,sys,pathlib,json
from mathutils import Vector
src,out=map(pathlib.Path,sys.argv[sys.argv.index("--")+1:])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=str(src/"character.fbx"),use_anim=False)
sc=bpy.context.scene;rigs=[o for o in sc.objects if o.type=="ARMATURE"];meshes=[o for o in sc.objects if o.type=="MESH"]
r={"scope":"author reference, not premium approval","clips":[],"renders":[]}
def save():(out/"render_receipt.json").write_text(json.dumps(r,indent=2))
r["rigs"]=[{"name":o.name,"bones":len(o.data.bones)} for o in rigs];r["meshes"]=[{"name":o.name,"verts":len(o.data.vertices),"weighted":sum(bool(v.groups) for v in o.data.vertices)} for o in meshes];save()
assert len(rigs)==1 and any(x["weighted"] for x in r["meshes"])
rig=rigs[0];sig=lambda a:{b.name:(b.parent.name if b.parent else None) for b in a.data.bones}
for im in bpy.data.images:
 if im.source=="FILE" and not im.packed_file:
  p=src/"character.fbm"/pathlib.Path(im.filepath.replace("\\","/")).name
  if p.is_file():im.filepath=str(p);im.reload()
bpy.context.view_layer.update();pts=[o.matrix_world@Vector(v) for o in meshes for v in o.bound_box]
lo=Vector([min(p[i] for p in pts) for i in range(3)]);hi=Vector([max(p[i] for p in pts) for i in range(3)]);c=(lo+hi)/2;h=hi.z-lo.z
assert h>0
sc.render.engine="CYCLES";sc.cycles.device="CPU";sc.cycles.samples=16;sc.cycles.use_denoising=True;sc.render.resolution_x=640;sc.render.resolution_y=640;sc.render.resolution_percentage=100;sc.world=bpy.data.worlds.new("World");sc.world.use_nodes=True;sc.world.node_tree.nodes["Background"].inputs[0].default_value=(.15,.18,.22,1)
def aim(o):o.rotation_euler=(c-o.location).to_track_quat("-Z","Y").to_euler()
bpy.ops.object.camera_add(location=c+Vector((3,-6,2.4))*h);cam=bpy.context.object;aim(cam);cam.data.type="ORTHO";cam.data.ortho_scale=h*1.4;cam.data.clip_end=max(100,h*30);sc.camera=cam
for p,power in [((2,-3,4),800),((-3,-2,2),400),((1,3,3),900)]:
 bpy.ops.object.light_add(type="AREA",location=c+Vector(p)*h);o=bpy.context.object;o.data.energy=power*h*h;o.data.size=3*h;aim(o)
def render(n):
 sc.render.filepath=str(out/n);bpy.ops.render.render(write_still=True);r["renders"].append(n);save()
render("source.png")
for name in ("idle","attack"):
 old=set(sc.objects);bpy.ops.import_scene.fbx(filepath=str(src/(name+".fbx")),use_anim=True);new=[o for o in sc.objects if o not in old];donors=[o for o in new if o.type=="ARMATURE"];item={"name":name,"status":"REJECTED"};r["clips"].append(item)
 if len(donors)==1:
  donor=donors[0];ad=donor.animation_data;ac=ad.action if ad else None
  same=sig(donor)==sig(rig);err=max((abs(rig.data.bones[b.name].matrix_local[i][j]-b.matrix_local[i][j]) for b in donor.data.bones if b.name in sig(rig) for i in range(4) for j in range(4)),default=999)
  item.update(same_hierarchy=same,rest_error=err)
  if same and err<.0001 and ac and ac.frame_range[1]-ac.frame_range[0]>1:
   rig.animation_data_create();rig.animation_data.action=ac
   if ad.action_slot:rig.animation_data.action_slot=ad.action_slot
   item.update(status="NATIVE",frame_range=list(ac.frame_range))
 for o in new:bpy.data.objects.remove(o,do_unlink=True)
 save()
 if item["status"]=="NATIVE":
  a,b=item["frame_range"]
  for i in range(8):
   t=a+(b-a)*i/7;sc.frame_set(int(t),subframe=t-int(t));render(f"{name}_{i:02}.png")
