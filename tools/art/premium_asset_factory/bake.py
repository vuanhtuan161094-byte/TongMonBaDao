"""Blender offline MAP01 baker. Reads downloaded real models only."""
import bpy, math, json, pathlib, sys, hashlib, traceback
from mathutils import Vector, Matrix
from bpy_extras.object_utils import world_to_camera_view
GROUP=sys.argv[sys.argv.index("--")+1]
ROOT=pathlib.Path("premium_models")/GROUP
OUT=pathlib.Path("premium_output")/GROUP
OUT.mkdir(parents=True,exist_ok=True)
sources=json.loads((ROOT/"sources.json").read_text())
rejected=json.loads((ROOT/"rejected.json").read_text())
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
def setup_scene(height):
    s=bpy.context.scene
    s.render.engine="CYCLES"
    s.cycles.device="CPU"
    s.cycles.samples=64
    s.cycles.use_denoising=False
    s.cycles.use_adaptive_sampling=True
    s.cycles.adaptive_threshold=0.035
    s.cycles.max_bounces=6
    s.render.resolution_x=N
    s.render.resolution_y=N
    s.render.resolution_percentage=100
    s.render.film_transparent=True
    s.render.image_settings.file_format="PNG"
    s.render.image_settings.color_mode="RGBA"
    s.render.image_settings.color_depth="8"
    s.world=bpy.data.worlds.new("Soft ambient")
    s.world.use_nodes=True
    s.world.node_tree.nodes.get("Background").inputs["Color"].default_value=(0.84,0.9,1.0,1)
    s.world.node_tree.nodes.get("Background").inputs["Strength"].default_value=0.8
    s.view_settings.view_transform="AgX"
    try: s.view_settings.look="AgX - Medium High Contrast"
    except Exception: pass
    s.view_settings.exposure=0.25
    for name,pos,power,size in [("Key",(-6,-8,12),2300,8),("Fill",(7,1,8),950,9),("Rim",(-4,6,9),900,7)]:
        d=bpy.data.lights.new(name,"AREA");d.energy=power;d.shape="DISK";d.size=size
        d.color={"Key":(1.0,0.87,0.70),"Fill":(0.73,0.86,1.0),"Rim":(1.0,0.94,0.81)}[name]
        o=bpy.data.objects.new(name,d);s.collection.objects.link(o);o.location=pos
        o.rotation_euler=(-o.location).to_track_quat("-Z","Y").to_euler()
    cam=bpy.data.cameras.new("MAP01_ortho")
    cam.type="ORTHO";cam.ortho_scale=N/PPU;cam.clip_end=200
    o=bpy.data.objects.new("MAP01_ortho",cam);s.collection.objects.link(o)
    target=Vector((0,0,height*0.45))
    direction=Vector((math.cos(EL)/math.sqrt(2),-math.cos(EL)/math.sqrt(2),math.sin(EL)))
    o.location=target+20*direction
    o.rotation_euler=(target-o.location).to_track_quat("-Z","Y").to_euler()
    s.camera=o
    bpy.context.view_layer.update()
    return s,o
def screen(s,c,p):
    v=world_to_camera_view(s,c,Vector(p))
    return [v.x*N,(1-v.y)*N]

def stylize(meshes,source):
    """Retain original PBR textures; gentle art-direction, no painted VFX."""
    changes=[]
    materials={m for o in meshes for m in o.data.materials if m is not None}
    for m in materials:
        if not m.use_nodes: continue
        nt=m.node_tree
        for n in list(nt.nodes):
            if n.type!="BSDF_PRINCIPLED": continue
            base=n.inputs.get("Base Color");rough=n.inputs.get("Roughness")
            if base is not None and base.is_linked:
                link=base.links[0]
                original=link.from_socket
                hsv=nt.nodes.new("ShaderNodeHueSaturation")
                hsv.inputs["Saturation"].default_value=1.10 if source["palette"] in ("jade","pink","bronze","imperial") else 1.03
                hsv.inputs["Value"].default_value=1.035
                nt.links.remove(link);nt.links.new(original,hsv.inputs["Color"]);nt.links.new(hsv.outputs["Color"],base)
            elif base is not None:
                c=list(base.default_value);mid=sum(c[:3])/3
                base.default_value=tuple(max(0,min(1,mid+(x-mid)*1.06)) for x in c[:3])+(c[3],)
            if rough is not None and not rough.is_linked: rough.default_value=max(0.30,min(0.82,rough.default_value))
            emission=n.inputs.get("Emission Strength")
            if emission is not None:
                for link in list(emission.links): nt.links.remove(link)
                emission.default_value=0
        changes.append(m.name)
    return changes
records=[]
for source in sources:
    try:
        root,meshes=load(pathlib.Path(source["file"]))
        lo,hi=bounds(meshes);size=hi-lo
        if min(size.x,size.y,size.z)<=1e-6: raise ValueError("degenerate bounds")
        scale=min(source["target_tiles"]/max(size.x,size.y),8.0/size.z)
        extent=size*scale
        center=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
        normal=Matrix.Scale(scale,4) @ Matrix.Translation(-center)
        # Canvas sizing from rotated ground envelope and vertical height. Pixel density never changes.
        width=(extent.x+extent.y)*50
        height=(extent.x+extent.y)*26+extent.z*PPU*math.cos(EL)
        N=max(256,int(math.ceil((max(width,height)+120)/128))*128)
        if N>1536: raise ValueError("canvas too large")
        materials=stylize(meshes,source)
        s,cam=setup_scene(extent.z)
        origin=screen(s,cam,(0,0,0))
        a=screen(s,cam,(1,0,0));b=screen(s,cam,(0,-1,0))
        delta=[[(a[i]-origin[i])/SS for i in range(2)],[(b[i]-origin[i])/SS for i in range(2)]]
        assert all(abs(delta[j][i]-((25,13),(-25,13))[j][i])<0.015 for j in range(2) for i in range(2)),delta
        local=[]
        for angle in (0,90,180,270):
            root.matrix_world=Matrix.Rotation(math.radians(angle),4,"Z") @ normal
            bpy.context.view_layer.update()
            low,high=bounds(meshes)
            assert abs(low.z)<0.001,(source["id"],angle,low.z)
            file=source["id"]+"_"+str(angle)+".png"
            s.render.filepath=str((OUT/file).resolve())
            bpy.ops.render.render(write_still=True)
            local.append({"asset":source["id"],"angle":angle,"raw_file":file,"ground_anchor_2x":origin,"projection_tile_delta":delta,"scale_factor":scale,"envelope_tiles":[float(high.x-low.x),float(high.y-low.y)],"min_z":float(low.z),"source_sha256":source["sha256"],"materials":materials,"mesh_objects":len(meshes),"renderer":bpy.app.version_string})
        records.extend(local)
        print("BAKED_FOUR",source["id"],flush=True)
    except Exception as exc:
        rejected.append({"id":source["id"],"stage":"render","reason":str(exc)})
        traceback.print_exc()
    (OUT/"raw_manifest.json").write_text(json.dumps(records,indent=2))
    (OUT/"rejected.json").write_text(json.dumps(rejected,indent=2))
(OUT/"raw_manifest.json").write_text(json.dumps(records,indent=2))
(OUT/"rejected.json").write_text(json.dumps(rejected,indent=2))
(OUT/"sources.json").write_text(json.dumps(sources,indent=2))
