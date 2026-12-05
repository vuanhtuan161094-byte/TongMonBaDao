"""Blender offline MAP01 baker. Reads downloaded real models only."""
import bpy, math, json, pathlib
from mathutils import Vector, Matrix
from bpy_extras.object_utils import world_to_camera_view
ROOT=pathlib.Path("pilot_models")
OUT=pathlib.Path("pilot_output")
OUT.mkdir(exist_ok=True)
sources=json.loads((ROOT/"sources.json").read_text())
N=1024
SS=2
PPU=25*math.sqrt(2)*SS
EL=math.asin(26/50)
def bounds(objects):
    points=[obj.matrix_world @ Vector(c) for obj in objects for c in obj.bound_box]
    if not points: raise RuntimeError("No mesh geometry")
    return Vector(tuple(min(p[i] for p in points) for i in range(3))),Vector(tuple(max(p[i] for p in points) for i in range(3)))
def load(path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ext=path.suffix.lower()
    if ext in (".glb",".gltf"):
        bpy.ops.import_scene.gltf(filepath=str(path.resolve()))
    elif ext==".fbx":
        bpy.ops.import_scene.fbx(filepath=str(path.resolve()))
    elif ext==".obj":
        bpy.ops.wm.obj_import(filepath=str(path.resolve()))
    elif ext==".blend":
        # Link object data only; never open a source startup scene or run scripts.
        with bpy.data.libraries.load(str(path.resolve()),link=False) as (src,dst):
            dst.objects=src.objects
        for o in dst.objects:
            if o is not None: bpy.context.scene.collection.objects.link(o)
    else: raise ValueError(ext)
    for o in list(bpy.context.scene.objects):
        if o.type in ("CAMERA","LIGHT"): bpy.data.objects.remove(o,do_unlink=True)
    bpy.context.view_layer.update()
    meshes=[o for o in bpy.context.scene.objects if o.type=="MESH" and not o.hide_render]
    if not meshes: raise RuntimeError("No renderable mesh")
    root=bpy.data.objects.new("MAP01_ModelRoot",None)
    bpy.context.scene.collection.objects.link(root)
    for o in list(bpy.context.scene.objects):
        if o!=root and o.parent is None:
            mat=o.matrix_world.copy()
            o.parent=root
            o.matrix_world=mat
    return root,meshes
def setup_scene():
    s=bpy.context.scene
    s.render.engine="CYCLES"
    s.cycles.device="CPU"
    s.cycles.samples=64
    s.cycles.use_denoising=False
    s.cycles.use_adaptive_sampling=True
    s.cycles.adaptive_threshold=0.035
    s.render.resolution_x=N
    s.render.resolution_y=N
    s.render.resolution_percentage=100
    s.render.film_transparent=True
    s.render.image_settings.file_format="PNG"
    s.render.image_settings.color_mode="RGBA"
    s.render.image_settings.color_depth="8"
    s.world=bpy.data.worlds.new("Soft ambient")
    s.world.use_nodes=True
    s.world.node_tree.nodes.get("Background").inputs["Color"].default_value=(0.75,0.83,1.0,1)
    s.world.node_tree.nodes.get("Background").inputs["Strength"].default_value=0.65
    s.view_settings.view_transform="AgX"
    for name,pos,power,size in [("Key",(-4,-6,10),1400,7),("Fill",(6,2,7),650,8),("Rim",(-4,5,8),500,6)]:
        d=bpy.data.lights.new(name,"AREA");d.energy=power;d.shape="DISK";d.size=size
        o=bpy.data.objects.new(name,d);s.collection.objects.link(o);o.location=pos
        o.rotation_euler=(-o.location).to_track_quat("-Z","Y").to_euler()
    cam=bpy.data.cameras.new("MAP01_ortho")
    cam.type="ORTHO";cam.ortho_scale=N/PPU;cam.clip_end=200
    o=bpy.data.objects.new("MAP01_ortho",cam);s.collection.objects.link(o)
    target=Vector((0,0,1.25))
    direction=Vector((math.cos(EL)/math.sqrt(2),-math.cos(EL)/math.sqrt(2),math.sin(EL)))
    o.location=target+20*direction
    o.rotation_euler=(target-o.location).to_track_quat("-Z","Y").to_euler()
    s.camera=o
    bpy.context.view_layer.update()
    return s,o
def screen(s,c,p):
    v=world_to_camera_view(s,c,Vector(p))
    return [v.x*N,(1-v.y)*N]
records=[]
for source in sources:
    root,meshes=load(pathlib.Path(source["file"]))
    lo,hi=bounds(meshes)
    scale=1/source["meters_per_tile"]
    # CC0 archive unit scale may differ; report extent and stop rather than guess.
    extent=(hi-lo)*scale
    if max(extent.x,extent.y)>11 or min(extent.x,extent.y)<0.5 or extent.z>8:
        raise RuntimeError("Unexpected source scale: "+str(extent))
    center=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
    normal=Matrix.Scale(scale,4) @ Matrix.Translation(-center)
    s,cam=setup_scene()
    origin=screen(s,cam,(0,0,0))
    a=screen(s,cam,(1,0,0));b=screen(s,cam,(0,-1,0))
    delta=[[(a[i]-origin[i])/SS for i in range(2)],[(b[i]-origin[i])/SS for i in range(2)]]
    assert all(abs(delta[j][i]-((25,13),(-25,13))[j][i])<0.015 for j in range(2) for i in range(2)),delta
    for angle in (0,90,180,270):
        root.matrix_world=Matrix.Rotation(math.radians(angle),4,"Z") @ normal
        bpy.context.view_layer.update()
        low,high=bounds(meshes)
        assert abs(low.z)<0.001,(source["id"],angle,low.z)
        file=source["id"]+"_"+str(angle)+".png"
        s.render.filepath=str((OUT/file).resolve())
        bpy.ops.render.render(write_still=True)
        record={"asset":source["id"],"angle":angle,"raw_file":file,"ground_anchor_2x":origin,"projection_tile_delta":delta,"scale_meters_per_tile":source["meters_per_tile"],"envelope_tiles":[float(high.x-low.x),float(high.y-low.y)],"min_z":float(low.z),"source_sha256":source["sha256"],"mesh_objects":len(meshes),"renderer":bpy.app.version_string}
        records.append(record)
        print("BAKED",json.dumps(record),flush=True)
(OUT/"raw_manifest.json").write_text(json.dumps(records,indent=2))
