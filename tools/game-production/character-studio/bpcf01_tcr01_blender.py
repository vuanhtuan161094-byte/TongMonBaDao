import bpy,sys,math,json,hashlib
from pathlib import Path
from mathutils import Vector
models,out=map(Path,sys.argv[sys.argv.index("--")+1:])
for v in json.loads((models/"reconstruction_receipt.json").read_text())["variants"]:
 p=models/(v["id"]+".glb");assert hashlib.sha256(p.read_bytes()).hexdigest()==v["sha256"]
 bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=str(p))
 scene=bpy.context.scene; meshes=[o for o in scene.objects if o.type=="MESH"];assert len(meshes)==1
 pts=[o.matrix_world@x.co for o in meshes for x in o.data.vertices];lo=Vector([min(x[i] for x in pts) for i in range(3)]);hi=Vector([max(x[i] for x in pts) for i in range(3)]);target=(lo+hi)/2;h=hi.z-lo.z
 assert h>0
 def aim(o):o.rotation_euler=(target-o.location).to_track_quat("-Z","Y").to_euler()
 scene.render.engine="CYCLES";scene.cycles.samples=24;scene.cycles.use_denoising=False;scene.render.threads_mode="FIXED";scene.render.threads=4
 scene.render.resolution_x=512;scene.render.resolution_y=512;scene.render.resolution_percentage=100;scene.render.film_transparent=True;scene.render.image_settings.color_mode="RGBA"
 scene.world=bpy.data.worlds.new("neutral");scene.world.use_nodes=True;scene.world.node_tree.nodes["Background"].inputs[1].default_value=.35
 for name,off,power in [("key",(-1,-2,2),140),("fill",(2,-1,1),70),("rim",(0,2,2),120)]:
  d=bpy.data.lights.new(name,"AREA");d.energy=power*h*h;d.size=h;o=bpy.data.objects.new(name,d);scene.collection.objects.link(o);o.location=target+Vector(off)*h;aim(o)
 d=bpy.data.cameras.new("review");o=bpy.data.objects.new("review",d);scene.collection.objects.link(o);scene.camera=o;d.type="ORTHO";d.ortho_scale=h*1.35
 for label,az,el in [("front",0,0),("game",45,31.3)]:
  a,e=map(math.radians,(az,el));o.location=target+Vector((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e)))*h*3;aim(o);scene.render.filepath=str(out/(v["id"]+"_blender_"+label+".png"));bpy.ops.render.render(write_still=True)
 bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(out/(v["id"]+".blend")))
