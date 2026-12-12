#!/usr/bin/env python3
"""ENV-R1: re-render immutable CI272 source geometry at higher pixel density.
Never upscale the old RGB, overwrite the canonical pack, or save the blend."""
import argparse, ast, hashlib, json, math, sys
from pathlib import Path
SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
BASE="c9f529f7c098330e525315cf4934fb7e1287236445b81716e6f5fdb11fac9552"
LIVING="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
SCHEMA="tmb.map01.environment_r1.candidate.v1"
GROUND={"ground_2_1.png","ground_3_1.png"}
GROUPS={"common_hall":2,"scenery_2_0":1.5,"scenery_1_0":1.5,"scenery_2_1":1.5}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def load(p): return json.loads(Path(p).read_text())
def dump(p,d): Path(p).write_text(json.dumps(d,indent=2,ensure_ascii=False))
def plan(a):
    assert sha(a.native/"manifest.json")==BASE and sha(a.living/"complete_manifest.json")==LIVING
    m,c=load(a.native/"manifest.json"),load(a.living/"complete_manifest.json")
    assert m["source_blend_sha256"]==c["source_blend_sha256"]==SOURCE and m["world"]["core_grid"]==[184,160]
    g=m["world"]["layers"]["ground"];ts={}
    for t in g["tiles"]:
        if t["file"] in GROUND:
            x,y,w,h=t["rect"]
            ts[t["file"]]=dict(kind="ground",size=[w,h],scale=2,anchor=[g["origin_px"][0]-x,g["origin_px"][1]-y],origin=[0,0,0],axes=g["axes_px"][:2],base_sha=t["sha256"],members=g["source_objects"])
    h=m["sites"]["main_hall"]["A"];f=c["reused_features"]["main_hall"];x,y,z=h["source_origin_xyz"]
    assert h["sha256"]==f["sha256"]
    ts[h["file"]]=dict(kind="hall",size=h["size"],scale=2,anchor=h["anchor"],origin=[x,-y,z],axes=h["projection"],base_sha=h["sha256"],members=f["members"],digest=h["source_mesh_names_sha256"])
    for k,s in GROUPS.items():
        t=c["groups"][k]
        ts["living/"+t["file"]]=dict(kind=t["kind"],size=t["size"],scale=s,anchor=t["world_zero_px"],origin=[0,0,0],axes=[[25,13],[-25,13]],base_sha=t["sha256"],members=t["members"])
    assert len(ts)==7
    assert sum(round(max(t["size"])*t["scale"])**2 for t in ts.values())<=45000000
    for p,t in ts.items():
        assert max(t["size"])*t["scale"]<=4096
        assert sha(a.living/Path(p).name if p.startswith("living/") else a.native/p)==t["base_sha"],p
    return ts
def materials(bpy):
    """Material-slot identity, independent of composite pixel colors.
    Keep existing material graph and geometry; bake new relief and tonal detail."""
    changed={}
    for m in bpy.data.materials:
        name=m.name.split(".")[0]
        if name in {"imperial_meadow","moss"}: role,f,w,bump,stretch="grass",5,.36,.09,(1,1,1)
        elif name in {"imperial_axis_stone","imperial_lane_stone","imperial_bridge_stone","stone","cream_marble","stone_dark","stone_lit","lantern_stone"}: role,f,w,bump,stretch="stone",6.5,.28,.12,(1,1,1)
        elif name in {"wood","wood_light","bark","lantern_wood","vermillion"}: role,f,w,bump,stretch="wood",5.5,.4,.11,(3.2,3.2,.2)
        elif name in {"pine_dark","pine_lit","pink_dark","pink_lit","white_dark","white_lit","willow_dark","willow_lit","bamboo_dark","bamboo_lit","gold_dark","gold_lit"}: role,f,w,bump,stretch="foliage",9,.34,.06,(1,1,1)
        else: continue
        if not m.use_nodes or not m.node_tree: continue
        n,l=m.node_tree.nodes,m.node_tree.links
        bs=next((x for x in n if x.type=="BSDF_PRINCIPLED"),None)
        if bs is None: continue
        tc=n.new("ShaderNodeTexCoord");v=n.new("ShaderNodeVectorMath");v.operation="MULTIPLY";v.inputs[1].default_value=stretch;l.new(tc.outputs["Object"],v.inputs[0])
        noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=f;noise.inputs["Detail"].default_value=3;l.new(v.outputs["Vector"],noise.inputs["Vector"])
        ramp=n.new("ShaderNodeValToRGB");ramp.color_ramp.elements[0].position=.2;ramp.color_ramp.elements[0].color=(.53,.53,.53,1);ramp.color_ramp.elements[1].position=.8;ramp.color_ramp.elements[1].color=(1,1,1,1);l.new(noise.outputs["Fac"],ramp.inputs[0])
        color=bs.inputs["Base Color"];prior=color.links[0].from_socket if color.is_linked else None
        mix=n.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";mix.inputs[0].default_value=w
        if prior is not None: l.new(prior,mix.inputs[1])
        else: mix.inputs[1].default_value=color.default_value
        l.new(ramp.outputs["Color"],mix.inputs[2]);l.new(mix.outputs[0],color)
        normal=bs.inputs["Normal"];prior=normal.links[0].from_socket if normal.is_linked else None
        relief=n.new("ShaderNodeBump");relief.inputs["Strength"].default_value=bump;relief.inputs["Distance"].default_value=.026;l.new(noise.outputs["Fac"],relief.inputs["Height"])
        if prior is not None: l.new(prior,relief.inputs["Normal"])
        l.new(relief.outputs["Normal"],normal);changed[m.name]=role
    assert {"grass","stone","wood","foliage"}<=set(changed.values()),changed
    return changed
def render(a):
    import bpy,bmesh
    from mathutils import Vector
    from bpy_extras.object_utils import world_to_camera_view
    ts=plan(a);src=Path(bpy.data.filepath);assert sha(src)==SOURCE
    rec=load(src.with_name("art_receipt.json"))
    assert rec["architecture_unchanged"] and rec["core_grid"]==[184,160] and rec["placement_checks"]["placements"]==825
    scene=bpy.context.scene;old=scene.camera
    assert old.data.type=="ORTHO" and (scene.render.resolution_x,scene.render.resolution_y)==(4608,2688)
    ppu_ground=4608/old.data.ortho_scale
    rot=old.rotation_euler.copy();R=rot.to_matrix();right,up,toward=(R@Vector(v) for v in ((1,0,0),(0,1,0),(0,0,1)))
    scenery={"_".join(o.name.split("_",2)[:2]):o for o in bpy.data.collections["IMPERIAL_NATIVE_SCENERY"].objects};assert len(scenery)==825
    hall=ts["main_hall_0.png"];names=set(hall["members"])
    ordered=[o.name for o in bpy.data.collections["CI261_hall"].objects if o.type=="MESH" and o.name in names]
    assert len(ordered)==920 and hashlib.sha256(json.dumps(ordered,ensure_ascii=False).encode()).hexdigest()==hall["digest"]
    changed=materials(bpy)
    cam=bpy.data.objects.new("ENV_R1_CAMERA",bpy.data.cameras.new("ENV_R1_CAMERA"));scene.collection.objects.link(cam);cam.rotation_euler=rot;cam.data.type="ORTHO";cam.data.clip_end=1000;scene.camera=cam
    hidden={o.name:o.hide_render for o in scene.objects}
    scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.samples=8;scene.cycles.use_denoising=True;scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.12;scene.cycles.max_bounces=4
    scene.render.threads_mode="FIXED";scene.render.threads=4;scene.render.film_transparent=True;scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA";scene.render.resolution_percentage=100;scene.render.use_border=False
    out=dict(schema=SCHEMA,source_blend_sha256=SOURCE,base_manifest_sha256=BASE,living_manifest_sha256=LIVING,materials=changed,variants={},source_unchanged=False)
    for i,(p,t) in enumerate(ts.items()):
        allowed={scenery[k].name for k in t["members"]} if t["kind"]=="scenery" else set(t["members"])
        assert allowed<={o.name for o in scene.objects},p
        for o in scene.objects:
            if o.type not in {"CAMERA","LIGHT"}:o.hide_render=hidden[o.name] or o.name not in allowed
        if t["kind"]=="hall":
            # Same sanitation function used in the native source bake; in-memory only.
            factory=Path(__file__).with_name("factory.py")
            fn=next(n for n in ast.parse(factory.read_text()).body if isinstance(n,ast.FunctionDef) and n.name=="sanitize_render_geometry")
            env={"bpy":bpy,"bmesh":bmesh,"math":math}
            exec(compile(ast.Module(body=[fn],type_ignores=[]),str(factory),"exec"),env)
            env["sanitize_render_geometry"]([bpy.data.objects[n] for n in ordered])
        w,h=t["size"];n=max(w,h);N=round(n*t["scale"]);ppu=ppu_ground if t["kind"]=="ground" else 25*math.sqrt(2)
        origin=Vector(t["origin"]);ax,ay=t["anchor"]
        cam.data.ortho_scale=n/ppu;cam.location=origin+right*((n/2-ax)/ppu)+up*((ay-n/2)/ppu)+toward*200
        scene.render.resolution_x=N;scene.render.resolution_y=N;bpy.context.view_layer.update()
        def px(v):
            q=world_to_camera_view(scene,cam,v);return (q.x*n,(1-q.y)*n)
        zero=px(origin);assert math.dist(zero,t["anchor"])<.05,(p,zero,t["anchor"])
        for d,expected in zip(((1,0,0),(0,-1,0)),t["axes"]):
            q=px(origin+Vector(d));assert math.dist((q[0]-zero[0],q[1]-zero[1]),expected)<.06,(p,q,expected)
        raw=a.out/("raw_%02d.png"%i);scene.render.filepath=str(raw);bpy.ops.render.render(write_still=True);assert raw.is_file()
        out["variants"][p]=dict(raw=raw.name,raw_sha=sha(raw),raw_size=[N,N],size=[round(w*t["scale"]),round(h*t["scale"])],base_sha=t["base_sha"],anchor=t["anchor"],axes=t["axes"],objects=len(allowed))
        dump(a.out/"render_receipt.json",out);print("ENV_R1_SOURCE_BAKED",p,N,len(allowed),flush=True)
    assert sha(src)==SOURCE;out["source_unchanged"]=True;dump(a.out/"render_receipt.json",out)
def pack(a):
    from PIL import Image,ImageChops
    ts=plan(a);rec=load(a.out/"render_receipt.json")
    assert rec["schema"]==SCHEMA and rec["source_unchanged"] and rec["source_blend_sha256"]==SOURCE and rec["base_manifest_sha256"]==BASE and rec["living_manifest_sha256"]==LIVING
    assert set(rec["variants"])==set(ts) and {"grass","stone","wood","foliage"}<=set(rec["materials"].values())
    assert not a.pack.exists();a.pack.mkdir(parents=True);out={}
    for p,t in ts.items():
        row=rec["variants"][p];raw=a.out/row["raw"];assert sha(raw)==row["raw_sha"] and row["base_sha"]==t["base_sha"]
        expected=[round(d*t["scale"]) for d in t["size"]];assert row["size"]==expected
        with Image.open(raw) as image:
            assert image.mode=="RGBA" and list(image.size)==row["raw_size"]
            im=image.crop((0,0,*expected))
        with Image.open(a.living/Path(p).name if p.startswith("living/") else a.native/p) as image:old=image.convert("RGBA")
        aa=old.getchannel("A").point(lambda v:255 if v>=128 else 0);bb=im.getchannel("A").resize(old.size,Image.Resampling.LANCZOS).point(lambda v:255 if v>=128 else 0)
        union=ImageChops.lighter(aa,bb).histogram()[255];overlap=ImageChops.darker(aa,bb).histogram()[255];iou=overlap/max(1,union)
        assert union and iou>=.96,(p,"silhouette moved",iou)
        dest=a.pack/p;dest.parent.mkdir(parents=True,exist_ok=True);im.save(dest,compress_level=5)
        out[p]=dict(size=expected,sha256=sha(dest),base_sha256=t["base_sha"],scale=t["scale"],alpha_iou=round(iou,6))
        print("ENV_R1_VARIANT_VERIFIED",p,expected,round(iou,6),flush=True)
    dump(a.pack/"manifest.json",dict(schema=SCHEMA,source_blend_sha256=SOURCE,base_manifest_sha256=BASE,living_manifest_sha256=LIVING,variants=out,materials=rec["materials"],source_unchanged=True,scope="CI392 palace approach candidate; rest unchanged"))
    print("ENV_R1_SOURCE_PACK_PASS",len(out),flush=True)
if __name__=="__main__":
    argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    ap=argparse.ArgumentParser()
    for key in ("native","living","out"):ap.add_argument("--"+key,type=Path,required=True)
    ap.add_argument("--pack",type=Path);ap.add_argument("--plan-only",action="store_true")
    a=ap.parse_args(argv);a.out.mkdir(parents=True,exist_ok=True)
    if a.plan_only:print("ENV_R1_PLAN_PASS",len(plan(a)),flush=True)
    elif a.pack:pack(a)
    else:render(a)
