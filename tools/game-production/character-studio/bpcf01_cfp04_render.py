import bpy, pathlib,sys,json,math
from mathutils import Vector
root,out=map(pathlib.Path,sys.argv[sys.argv.index("--")+1:]);out.mkdir(exist_ok=True)
rows=json.loads((root/"source_receipt.json").read_text());receipts=[]
for row in rows:
 if not row["status"].startswith("ACQUIRED_"):continue
 name=row["name"]
 try:
  bpy.ops.wm.read_factory_settings(use_empty=True)
  bpy.ops.import_scene.gltf(filepath=str(root/(name+".glb")))
  sc=bpy.context.scene;sc.frame_set(0);bpy.context.view_layer.update()
  deps=bpy.context.evaluated_depsgraph_get();meshes=[o for o in sc.objects if o.type=="MESH"]
  assert meshes
  if row["status"]=="ACQUIRED_SKINNED_ANIMATED":assert any(o.type=="ARMATURE" for o in sc.objects)
  pts=[o.matrix_world@Vector(v) for m in meshes for o in [m.evaluated_get(deps)] for v in o.bound_box]
  lo=Vector([min(v[i] for v in pts) for i in range(3)]);hi=Vector([max(v[i] for v in pts) for i in range(3)]);c=(lo+hi)/2;h=max(hi-lo);assert h>0
  sc.render.engine="CYCLES";sc.cycles.device="CPU";sc.cycles.samples=16;sc.cycles.use_denoising=True;sc.cycles.max_bounces=3
  sc.render.resolution_x=900;sc.render.resolution_y=700;sc.render.resolution_percentage=100;sc.render.film_transparent=True
  sc.render.image_settings.file_format="PNG";sc.render.image_settings.color_mode="RGBA"
  sc.world=bpy.data.worlds.new("Review");sc.world.use_nodes=True;sc.world.node_tree.nodes["Background"].inputs[0].default_value=(.5,.5,.5,1);sc.world.node_tree.nodes["Background"].inputs[1].default_value=.6
  def aim(o):o.rotation_euler=(c-o.location).to_track_quat("-Z","Y").to_euler()
  # GLTF +Z faces Blender -Y.
  bpy.ops.object.camera_add(location=c+Vector((3,-5,3))*h);cam=bpy.context.object;cam.data.type="ORTHO";cam.data.ortho_scale=h*1.45;cam.data.clip_start=h*.001;cam.data.clip_end=h*30;aim(cam);sc.camera=cam
  q=cam.rotation_euler.to_quaternion().inverted();projected=[q@(v-c) for v in pts];w=max(v.x for v in projected)-min(v.x for v in projected);height=max(v.y for v in projected)-min(v.y for v in projected);cam.data.ortho_scale=max(w,height*900/700)*1.18
  for pos,power,size in [((2,-3,4),260,3),((-3,-2,1),100,3),((1,3,3),220,3)]:
   bpy.ops.object.light_add(type="AREA",location=c+Vector(pos)*h);o=bpy.context.object;o.data.energy=power*h*h;o.data.size=size*h;aim(o)
  sc.render.filepath=str(out/(name+".png"));bpy.ops.render.render(write_still=True)
  receipts.append({"name":name,"status":"BLENDER_RENDERED_REFERENCE","image":name+".png","mesh_objects":len(meshes),"actions":[a.name for a in bpy.data.actions]})
 except Exception as e:receipts.append({"name":name,"status":"RENDER_FAILED","error":repr(e)})
 (out/"render_receipt.json").write_text(json.dumps(receipts,indent=2))
