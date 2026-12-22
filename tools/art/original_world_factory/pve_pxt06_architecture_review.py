"""Existing World Factory isolated architecture comparison. No canonical assets written."""
import ast,bpy,math,sys,json,hashlib
from pathlib import Path
from mathutils import Vector,Matrix
D=Path(__file__).resolve().parent
sys.path.insert(0,str(D))
source,out=map(lambda p:Path(p).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
receipt={r["id"]:r for r in json.loads((source/"source_receipt.json").read_text())}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def meshes():
    return [o for o in bpy.context.scene.objects if o.type=="MESH"]
def bounds(objs):
    bpy.context.view_layer.update()
    pts=[o.matrix_world@Vector(v) for o in objs for v in o.bound_box]
    assert pts
    return Vector([min(v[i] for v in pts) for i in range(3)]),Vector([max(v[i] for v in pts) for i in range(3)])
def normalize(objs,width):
    lo,hi=bounds(objs);span=hi-lo
    assert max(span.x,span.y)>0
    scale=width/max(span.x,span.y)
    xform=Matrix.Scale(scale,4)@Matrix.Translation(-Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z)))
    # Transform the roots only; preserve the imported hierarchy.
    roots=set()
    for o in objs:
        while o.parent:o=o.parent
        roots.add(o)
    for o in roots:o.matrix_world=xform@o.matrix_world
    bpy.context.view_layer.update()
    return list(span),scale
def build_old(kind):
    nodes=ast.parse((D/"factory.py").read_text()).body
    nodes=[n for n in nodes if isinstance(n,(ast.Import,ast.ImportFrom,ast.FunctionDef)) or isinstance(n,ast.Assign) and all(isinstance(t,ast.Name) and t.id in {"PPU","EL","M"} for t in n.targets)]
    F={"__name__":"architecture_comparison_factory"}
    exec(compile(ast.Module(body=nodes,type_ignores=[]),str(D/"factory.py"),"exec"),F)
    if kind=="hall":
        from premium_environment_assets import build
        build(F,"hall",12,"jade")
    else:
        from pve_pxt06_jx3d_transfer import build
        build(F,kind)
def restore_bump(row):
    restored=[]
    for m in bpy.data.materials:
        strength=row.get("bump",{}).get(m.name)
        if strength is None or not m.use_nodes:continue
        t=m.node_tree
        bs=next((n for n in t.nodes if n.type=="BSDF_PRINCIPLED"),None)
        tex=next((n for n in t.nodes if n.type=="TEX_IMAGE" and n.image),None)
        if not bs or not tex:continue
        im=tex.image.copy();im.name=tex.image.name+" height interpretation";im.colorspace_settings.name="Non-Color"
        height=t.nodes.new("ShaderNodeTexImage");height.image=im
        if tex.inputs["Vector"].is_linked:t.links.new(tex.inputs["Vector"].links[0].from_socket,height.inputs["Vector"])
        bump=t.nodes.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.6;bump.inputs["Distance"].default_value=float(strength)
        t.links.new(height.outputs["Color"],bump.inputs["Height"]);t.links.new(bump.outputs["Normal"],bs.inputs["Normal"])
        restored.append(m.name)
    return restored
def light(name,loc,energy,size,color):
    data=bpy.data.lights.new(name,"AREA");data.energy=energy;data.shape="DISK";data.size=size;data.color=color
    o=bpy.data.objects.new(name,data);bpy.context.scene.collection.objects.link(o);o.location=loc;o.rotation_euler=(-o.location+Vector((0,0,1))).to_track_quat("-Z","Y").to_euler()
def setup(width):
    s=bpy.context.scene
    s.world=bpy.data.worlds.new("Neutral warm sky");s.world.use_nodes=True
    bg=s.world.node_tree.nodes.get("Background");bg.inputs["Color"].default_value=(.78,.83,.92,1);bg.inputs["Strength"].default_value=.58
    # Neutral ground only for contact shadows, not an architecture component.
    bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.015))
    ground=bpy.context.object;ground.name="REVIEW_GROUND"
    mat=bpy.data.materials.new("Neutral review floor");mat.diffuse_color=(.28,.28,.25,1);mat.use_nodes=True
    mat.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value=(.28,.28,.25,1)
    mat.node_tree.nodes.get("Principled BSDF").inputs["Roughness"].default_value=.9;ground.data.materials.append(mat)
    light("Key",(-7,-9,13),1700,7,(1,.88,.73));light("Fill",(8,-3,7),650,9,(.77,.86,1));light("Rim",(1,8,12),1100,6,(1,.95,.84))
    cam=bpy.data.objects.new("Locked review camera",bpy.data.cameras.new("Locked review camera"));s.collection.objects.link(cam);s.camera=cam;cam.data.type="ORTHO";cam.data.clip_end=500
    s.render.engine="CYCLES";s.cycles.device="CPU";s.cycles.samples=40;s.cycles.use_denoising=True;s.cycles.adaptive_threshold=.035
    s.render.threads_mode="FIXED";s.render.threads=4
    s.render.resolution_x=1280;s.render.resolution_y=720;s.render.resolution_percentage=100
    s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB"
    s.view_settings.view_transform="AgX"
    return s,cam
def camera(cam,width,close):
    elevation=math.asin(26/50)
    direction=Vector((math.cos(elevation)/math.sqrt(2),-math.cos(elevation)/math.sqrt(2),math.sin(elevation)))
    target=Vector((0,0,width*.16));cam.location=target+direction*35
    cam.rotation_euler=(target-cam.location).to_track_quat("-Z","Y").to_euler();cam.data.ortho_scale=width*(1.8 if close else 3.2)
    return {"location":list(cam.location),"rotation":list(cam.rotation_euler),"ortho_scale":cam.data.ortho_scale}
def render(s,p):
    s.render.filepath=str(p);bpy.ops.render.render(write_still=True)
    assert p.is_file() and p.stat().st_size>1000
summary=[]
for id,kind,width in (("AM01","workshop",6.),("AM02","hall",8.),("AM03","ruin",6.)):
    for variant in ("old","source"):
        reset()
        row=receipt[id]
        if variant=="old":build_old(kind);restored=[]
        else:
            glb=source/(id+".glb");assert sha(glb)==row["sha256"]
            bpy.ops.import_scene.gltf(filepath=str(glb));restored=restore_bump(row)
        objs=meshes();assert objs
        triangles=sum(len(o.data.loop_triangles) for o in objs if not o.data.calc_loop_triangles())
        vertex_colors=sum(bool(o.data.color_attributes) for o in objs)
        uv_meshes=sum(bool(o.data.uv_layers) for o in objs)
        if variant=="source":
            assert vertex_colors>0
            if id=="AM01":assert uv_meshes>0
        span,scale=normalize(objs,width)
        lo,hi=bounds(objs)
        s,cam=setup(width)
        prefix=id+"_"+variant
        cams={}
        for view in ("game","close"):
            cams[view]=camera(cam,width,view=="close")
            if variant=="source" and view=="game":
                bpy.ops.file.pack_all()
                bpy.ops.wm.save_as_mainfile(filepath=str(out/(id+".blend")))
            render(s,out/(prefix+"_"+view+".png"))
        summary.append({"id":id,"variant":variant,"blender":bpy.app.version_string,"triangles":triangles,"mesh_count":len(objs),"vertex_color_meshes":vertex_colors,"uv_meshes":uv_meshes,"source_span":span,"uniform_scale":scale,"review_bounds":[list(lo),list(hi)],"cameras":cams,"restored_bump_materials":restored,"source_commit":row["source_commit"] if variant=="source" else None,"owner_accepted":False,"canonical_activation":False,"files":{p.name:sha(p) for p in out.glob(prefix+"_*.png")}})
    (out/"review_receipt.json").write_text(json.dumps(summary,indent=2))
# optional CC0 hall: separate reference, not a fourth selected master.
mint=source/"mint_hall.glb"
if mint.is_file():
    reset();bpy.ops.import_scene.gltf(filepath=str(mint));objs=meshes();span,scale=normalize(objs,8.)
    s,cam=setup(8.)
    for view in ("game","close"):
        camera(cam,8.,view=="close");render(s,out/("AM02_mint_"+view+".png"))
    (out/"mint_receipt.json").write_text(json.dumps({"provider":"Mint","license_claim":"CC0","sha256":sha(mint),"source_span":span,"scale":scale,"owner_accepted":False,"canonical_activation":False},indent=2))
