"""Transparent camera-scale cliff sprite, no map or hidden geometry."""
import bpy,sys,json,math,hashlib
from pathlib import Path
from mathutils import Vector
root,out=map(Path,sys.argv[sys.argv.index("--")+1:])
receipt=json.loads((out/"source_receipt.json").read_text())
row=next((r for r in receipt["sources"] if r["id"]=="mountainside"),None)
if row is None:raise RuntimeError("mountainside source unavailable; texture candidates retained")
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str((root/row["model"]).resolve()))
s=bpy.context.scene;obs=[o for o in s.objects if o.type=="MESH"];assert obs
bpy.context.view_layer.update()
pts=[o.matrix_world@Vector(v) for o in obs for v in o.bound_box]
lo=Vector(tuple(min(v[i] for v in pts) for i in range(3)));hi=Vector(tuple(max(v[i] for v in pts) for i in range(3)));center=(lo+hi)/2;span=max(hi-lo);assert span>0
s.render.engine="CYCLES";s.cycles.samples=24;s.cycles.use_denoising=True
s.render.resolution_x=768;s.render.resolution_y=768;s.render.resolution_percentage=100
s.render.film_transparent=True;s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGBA"
s.world=bpy.data.worlds.new("Soft natural light");s.world.use_nodes=True;s.world.node_tree.nodes["Background"].inputs[0].default_value=(.70,.77,.85,1);s.world.node_tree.nodes["Background"].inputs[1].default_value=.45
for name,offset,power,size in [("Sunlit cliff",(-3,-4,7),950,5),("Fill",(4,-2,4),260,4)]:
    d=bpy.data.lights.new(name,"AREA");d.energy=power*(span/8)**2;d.size=size*span/8;o=bpy.data.objects.new(name,d);s.collection.objects.link(o);o.location=center+Vector(offset)*span/8;o.rotation_euler=(center-o.location).to_track_quat("-Z","Y").to_euler()
d=bpy.data.cameras.new("TMB orthographic");d.type="ORTHO";d.clip_end=max(1000,span*10);cam=bpy.data.objects.new("TMB orthographic",d);s.collection.objects.link(cam);s.camera=cam
outrows=[]
for i,az in enumerate((45,135),1):
    az=math.radians(az);el=math.asin(26/50)
    direction=Vector((math.cos(el)*math.sin(az),-math.cos(el)*math.cos(az),math.sin(el)))
    cam.location=center+direction*span*3;cam.rotation_euler=(center-cam.location).to_track_quat("-Z","Y").to_euler()
    rt=cam.rotation_euler.to_matrix()@Vector((1,0,0));up=cam.rotation_euler.to_matrix()@Vector((0,1,0))
    d.ortho_scale=2.14*max(max(abs((p-center).dot(rt)) for p in pts),max(abs((p-center).dot(up)) for p in pts))
    pic=out/("mountainside_iso_%02d.png"%i);s.render.filepath=str(pic.resolve());bpy.ops.render.render(write_still=True)
    outrows.append({"file":pic.name,"sha256":hashlib.sha256(pic.read_bytes()).hexdigest(),"bytes":pic.stat().st_size,"dimensions":[768,768],"azimuth_deg":math.degrees(az),"elevation_deg":math.degrees(el),"status":"CANDIDATE_REVIEW","runtime_geometry_triangles":2,"alpha":True})
    (out/"cliff_receipt.json").write_text(json.dumps(outrows,indent=2))
