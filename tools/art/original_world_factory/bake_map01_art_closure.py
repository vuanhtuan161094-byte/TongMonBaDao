#!/usr/bin/env python3
"""MAP01 ART-C1: source-material rebake, no new terrain/placement authority.
Immutable CI272 / CI282 / CI285. CI399 and Field V9 are not render inputs."""
import argparse, ast, hashlib, json, math, shutil, sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from redesign_vegetation_r1 import geometry_digest
SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
BASE="c9f529f7c098330e525315cf4934fb7e1287236445b81716e6f5fdb11fac9552"
GEOMETRY="d7537a8bdaed3b70d4d98f2a6af068dc78e7c5c60e8be03e5847f4067dc2d14a"
LIVING="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
SCHEMA="tmb.map01.art_closure.candidate.v1"
EXCLUDED={"spirit_field_0.png","living/common_agroforestry.png"}
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def load(p):return json.loads(Path(p).read_text())
def dump(p,x):Path(p).write_text(json.dumps(x,indent=2,sort_keys=True),encoding="utf-8")
def check(p,h):assert p.is_file() and sha(p)==h,p
def original(a,rel):
    return a.living/Path(rel).name if rel.startswith("living/") else a.native/rel
def inventory(a):
    check(a.native/"manifest.json",BASE);check(a.native/"world_geometry.json",GEOMETRY);check(a.living/"complete_manifest.json",LIVING)
    m=load(a.native/"manifest.json");g=load(a.native/"world_geometry.json");c=load(a.living/"complete_manifest.json")
    assert m["source_blend_sha256"]==g["source_blend_sha256"]==c["source_blend_sha256"]==SOURCE
    assert m["world"]["core_grid"]==g["core_grid"]==[184,160] and len(g["scenery_placements"])==825
    assert sum(map(len,g["architecture"].values()))==11956
    rows={}
    for layer in ("ground","bridge_occluders"):
        v=m["world"]["layers"][layer]
        assert len(v["tiles"])==15
        for t in v["tiles"]:
            x,y,w,h=t["rect"];p=t["file"]
            rows[p]={"kind":layer,"size":[w,h],"scale":2,"anchor":[v["origin_px"][0]-x,v["origin_px"][1]-y],"origin":[0,0,0],"axes":v["axes_px"][:2],"base_sha256":t["sha256"],"members":v["source_objects"]}
    for k,feature in c["reused_features"].items():
        t=m["sites"][k]["A"];p=t["file"]
        if p in EXCLUDED:continue
        assert p==feature["file"] and t["sha256"]==feature["sha256"]
        x,y,z=t["source_origin_xyz"]
        rows[p]={"kind":"site","size":t["size"],"scale":2,"anchor":t["anchor"],"origin":[x,-y,z],"axes":t["projection"],"base_sha256":t["sha256"],"members":feature["members"],"zone":feature["zone"],"digest":t["source_mesh_names_sha256"]}
    for k,t in c["groups"].items():
        p="living/"+t["file"]
        if t["kind"]!="architecture" or p in EXCLUDED:continue
        n=t["size"][0];assert t["size"]==[n,n] and t["projection"]==[25,13]
        scale=2 if n<=1024 else 1.25
        rows[p]={"kind":"architecture","size":t["size"],"scale":scale,"anchor":t["world_zero_px"],"origin":[0,0,0],"axes":[[25,13],[-25,13]],"base_sha256":t["sha256"],"members":t["members"]}
    assert len(rows)==55 and sum(v["kind"]=="site" for v in rows.values())==11 and sum(v["kind"]=="architecture" for v in rows.values())==14
    for p,t in rows.items():
        check(original(a,p),t["base_sha256"])
        assert all(round(d*t["scale"])<=4096 for d in t["size"])
    return g,rows
def plan(a):
    from PIL import Image
    _,rows=inventory(a)
    empty=[]
    for p,t in rows.items():
        with Image.open(original(a,p)) as im:
            assert im.mode=="RGBA" and list(im.size)==t["size"]
            if im.getchannel("A").getbbox() is None:empty.append(p)
    assert len(empty)==17 and all(rows[p]["kind"] in ("ground","bridge_occluders") for p in empty)
    rec={"schema":SCHEMA,"source_blend_sha256":SOURCE,"base_manifest_sha256":BASE,"geometry_sha256":GEOMETRY,"living_manifest_sha256":LIVING,"rows":rows,"empty":sorted(empty),"excluded":sorted(EXCLUDED)}
    dump(a.out/"plan.json",rec)
    print("MAP01_ART_C1_PLAN_PASS 55 registered / 38 nonempty / 17 empty / 25 architecture",flush=True)
def materials(bpy):
    """Layer pigments at material identity, with world-continuous road seams.
    Existing shader colors remain the underlying art; no geometry displacement."""
    roles={
        "grass":{"imperial_meadow","lawn","moss"},
        "paving":{"imperial_axis_stone","imperial_lane_stone","imperial_bridge_stone","paving_stone"},
        "stone":{"stone","cream_marble","stone_dark","stone_lit","ivory","lantern_stone","rock"},
        "wood":{"wood","wood_light","vermillion","lattice_shadow"},
        "roof":{"tile","rib","ridge","glazed_jade"},
        "water":{"imperial_water","water"},
    }
    changed={}
    for m in bpy.data.materials:
        name=m.name.split(".")[0]
        role=next((k for k,v in roles.items() if name in v),None)
        if role is None or not m.use_nodes or not m.node_tree:continue
        n,l=m.node_tree.nodes,m.node_tree.links
        bs=next((x for x in n if x.type=="BSDF_PRINCIPLED"),None)
        if bs is None:continue
        geo=n.new("ShaderNodeNewGeometry")
        tc=n.new("ShaderNodeTexCoord")
        def noise(scale,detail,stretch,world=False):
            v=n.new("ShaderNodeVectorMath");v.operation="MULTIPLY";v.inputs[1].default_value=stretch
            l.new(geo.outputs["Position"] if world else tc.outputs["Object"],v.inputs[0])
            q=n.new("ShaderNodeTexNoise");q.inputs["Scale"].default_value=scale;q.inputs["Detail"].default_value=detail
            l.new(v.outputs["Vector"],q.inputs["Vector"]);return q.outputs["Fac"]
        def ramp(fac,lo,hi,low=.22,high=.78):
            r=n.new("ShaderNodeValToRGB");r.color_ramp.elements[0].position=low;r.color_ramp.elements[0].color=(*lo,1)
            r.color_ramp.elements[1].position=high;r.color_ramp.elements[1].color=(*hi,1)
            l.new(fac,r.inputs[0]);return r.outputs["Color"]
        def multiply(socket,factor,weight):
            prior=socket.links[0].from_socket if socket.is_linked else None
            mix=n.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";mix.inputs[0].default_value=weight
            if prior is not None:l.new(prior,mix.inputs[1])
            else:mix.inputs[1].default_value=socket.default_value
            l.new(factor,mix.inputs[2]);l.new(mix.outputs[0],socket)
        def bump(fac,strength,distance,invert=False):
            prior=bs.inputs["Normal"].links[0].from_socket if bs.inputs["Normal"].is_linked else None
            q=n.new("ShaderNodeBump");q.invert=invert;q.inputs["Strength"].default_value=strength;q.inputs["Distance"].default_value=distance
            l.new(fac,q.inputs["Height"])
            if prior is not None:l.new(prior,q.inputs["Normal"])
            l.new(q.outputs["Normal"],bs.inputs["Normal"])
        color=bs.inputs["Base Color"]
        if role=="grass":
            # Broad jade/olive patches and smaller broken pigment strokes;
            # absolute world coordinates prevent tile-local repetition/seams.
            broad=noise(.52,3,(1,1,1),True)
            multiply(color,ramp(broad,(.57,.70,.58),(1.06,1.0,.87)),.85)
            fine=noise(5.8,2,(1.8,1,.7),True)
            multiply(color,ramp(fine,(.60,.73,.58),(1.04,1.02,.94),.32,.68),.68)
            bump(fine,.23,.038)
        elif role=="paving":
            # Horizontal, staggered dressed slabs; visible narrow joints.
            brick=n.new("ShaderNodeTexBrick");brick.offset=.5;brick.offset_frequency=2
            brick.inputs["Scale"].default_value=1.0
            brick.inputs["Brick Width"].default_value=1.7
            brick.inputs["Row Height"].default_value=.86
            brick.inputs["Mortar Size"].default_value=.025
            brick.inputs["Mortar Smooth"].default_value=.008
            brick.inputs["Color1"].default_value=(.78,.80,.76,1)
            brick.inputs["Color2"].default_value=(1,.98,.93,1)
            brick.inputs["Mortar"].default_value=(.42,.48,.46,1)
            l.new(geo.outputs["Position"],brick.inputs["Vector"])
            multiply(color,brick.outputs["Color"],.75)
            bump(brick.outputs["Fac"],.28,.045,True)
            fine=noise(7,2,(1,1,1),True)
            multiply(color,ramp(fine,(.70,.74,.72),(1,1,1)),.28);bump(fine,.12,.019)
        elif role=="stone":
            q=noise(3.0,3,(1.2,1.1,2.3))
            multiply(color,ramp(q,(.65,.70,.67),(1,.98,.92)),.72)
            fine=noise(12,2,(1,1,1));multiply(color,ramp(fine,(.72,.75,.71),(1,1,1)),.24);bump(fine,.16,.026)
        elif role=="wood":
            q=noise(4.2,3,(3.6,3.6,.22))
            multiply(color,ramp(q,(.55,.63,.62),(1,.94,.84)),.70);bump(q,.20,.022)
        elif role=="roof":
            q=noise(5,3,(1,1,2.5))
            multiply(color,ramp(q,(.62,.72,.78),(1,.98,.91)),.58);bump(q,.13,.015)
        elif role=="water":
            q=noise(.72,2,(1.0,2.0,.25),True)
            multiply(color,ramp(q,(.68,.84,.90),(1,.98,.87)),.48)
        changed[m.name]=role
    assert set(roles)<=set(changed.values()),changed
    return changed
def render(a):
    import bpy,bmesh
    from mathutils import Vector
    from bpy_extras.object_utils import world_to_camera_view
    g,rows=inventory(a);p=load(a.out/"plan.json")
    assert p["rows"]==rows and p["schema"]==SCHEMA and len(p["empty"])==17
    src=Path(bpy.data.filepath);check(src,SOURCE)
    scene=bpy.context.scene;old=scene.camera
    bpy.context.view_layer.update()
    assert old.data.type=="ORTHO" and (scene.render.resolution_x,scene.render.resolution_y)==(4608,2688)
    ppu_ground=4608/old.data.ortho_scale
    rot=old.rotation_euler.copy();R=rot.to_matrix();right,up,toward=(R@Vector(v) for v in ((1,0,0),(0,1,0),(0,0,1)))
    arch={k:[o for o in bpy.data.collections["CI265_guidance" if k=="guidance" else "CI261_"+k].objects if o.type=="MESH"] for k in g["architecture"]}
    assert sum(map(len,arch.values()))==11956
    protected=[bpy.data.objects[r["name"]] for rows0 in [*g["architecture"].values(),*g["environment"].values()] for r in rows0]
    scenic=list(bpy.data.collections["IMPERIAL_NATIVE_SCENERY"].objects)
    ids={"_".join(o.name.split("_",2)[:2]):o for o in scenic}
    assert len(ids)==825
    for r in g["scenery_placements"]:
        o=ids[r["id"]]
        assert o.instance_collection.name==r["template"] and max(abs(o.matrix_world[i][j]-r["matrix_world"][i][j]) for i in range(4) for j in range(4))<1e-5
    template_objects=[bpy.data.objects[r["name"]] for group in g["scenery_templates"].values() for r in group]
    protected+=scenic+template_objects
    digest=geometry_digest(protected)
    changed=materials(bpy);assert geometry_digest(protected)==digest
    cam=bpy.data.objects.new("ART_C1_CAMERA",bpy.data.cameras.new("ART_C1_CAMERA"));scene.collection.objects.link(cam);cam.rotation_euler=rot;cam.data.type="ORTHO";cam.data.clip_end=1000;scene.camera=cam
    hidden={o.name:o.hide_render for o in scene.objects}
    scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.samples=12;scene.cycles.use_denoising=True;scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.10;scene.cycles.max_bounces=4
    scene.render.threads_mode="FIXED";scene.render.threads=4;scene.render.film_transparent=True;scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA";scene.render.resolution_percentage=100;scene.render.use_border=False
    factory=Path(__file__).with_name("factory.py")
    fn=next(n for n in ast.parse(factory.read_text()).body if isinstance(n,ast.FunctionDef) and n.name=="sanitize_render_geometry")
    env={"bpy":bpy,"bmesh":bmesh,"math":math};exec(compile(ast.Module(body=[fn],type_ignores=[]),str(factory),"exec"),env)
    out={"schema":SCHEMA,"plan_sha256":sha(a.out/"plan.json"),"materials":changed,"geometry_digest":digest,"source_unchanged":False,"renders":{}}
    rawdir=a.out/"raw";rawdir.mkdir()
    for index,(rel,t) in enumerate(sorted(rows.items())):
        if rel in p["empty"]:continue
        allowed=set(t["members"]);assert allowed<={o.name for o in scene.objects},rel
        clones=[]
        if t["kind"]=="site":
            ordered=[o for o in arch[t["zone"]] if o.name in allowed]
            assert len(ordered)==len(allowed)
            assert hashlib.sha256(json.dumps([o.name for o in ordered],ensure_ascii=False).encode()).hexdigest()==t["digest"]
            # Native site exports sanitized evaluated geometry. Do so only
            # on temporary copies, not on the immutable authored objects.
            for ob in ordered:
                copy=ob.copy();scene.collection.objects.link(copy);copy.matrix_world=ob.matrix_world.copy()
                clones.append(copy)
            bpy.context.view_layer.update()
            env["sanitize_render_geometry"](clones)
        for ob in scene.objects:
            if ob.type not in {"CAMERA","LIGHT"}:
                ob.hide_render=hidden.get(ob.name,False) or ob.name not in allowed or bool(clones)
        for ob in clones:ob.hide_render=False
        w,h=t["size"];n=max(w,h);N=round(n*t["scale"])
        ppu=ppu_ground if t["kind"] in ("ground","bridge_occluders") else 25*math.sqrt(2)
        origin=Vector(t["origin"]);ax,ay=t["anchor"]
        cam.data.ortho_scale=n/ppu;cam.location=origin+right*((n/2-ax)/ppu)+up*((ay-n/2)/ppu)+toward*200
        scene.render.resolution_x=N;scene.render.resolution_y=N;bpy.context.view_layer.update()
        def px(v):
            q=world_to_camera_view(scene,cam,v);return (q.x*n,(1-q.y)*n)
        zero=px(origin);assert math.dist(zero,t["anchor"])<.05,(rel,zero,t["anchor"])
        for d,e in zip(((1,0,0),(0,-1,0)),t["axes"]):
            q=px(origin+Vector(d));assert math.dist((q[0]-zero[0],q[1]-zero[1]),e)<.06,rel
        path=rawdir/("%02d.png"%index);scene.render.filepath=str(path)
        bpy.ops.render.render(write_still=True);assert path.is_file()
        out["renders"][rel]={"raw":path.name,"raw_sha256":sha(path),"raw_size":[N,N],"size":[round(w*t["scale"]),round(h*t["scale"])]}
        dump(a.out/"render_receipt.json",out)
        for ob in clones:
            me=ob.data;bpy.data.objects.remove(ob,do_unlink=True)
            if me.users==0:bpy.data.meshes.remove(me)
        print("MAP01_ART_C1_BAKED",rel,N,len(out["renders"]),"/38",flush=True)
    for ob in scene.objects:ob.hide_render=hidden[ob.name]
    scene.camera=old;bpy.context.view_layer.update()
    assert geometry_digest(protected)==digest and sha(src)==SOURCE
    assert set(out["renders"])==set(rows)-set(p["empty"])
    out["source_unchanged"]=True
    dump(a.out/"render_receipt.json",out)
def pack(a):
    from PIL import Image,ImageChops,ImageDraw
    _,rows=inventory(a);p=load(a.out/"plan.json");r=load(a.out/"render_receipt.json")
    assert p["rows"]==rows and r["schema"]==SCHEMA and r["plan_sha256"]==sha(a.out/"plan.json")
    assert r["source_unchanged"] and set(r["renders"])==set(rows)-set(p["empty"])
    assert not a.pack.exists();a.pack.mkdir(parents=True)
    variants={}
    sheet=Image.new("RGB",(1500,((len(r["renders"])+3)//4)*190),(35,53,47));draw=ImageDraw.Draw(sheet)
    for i,(rel,t) in enumerate(sorted(rows.items())):
        if rel in p["empty"]:continue
        row=r["renders"][rel];raw=a.out/"raw"/row["raw"];check(raw,row["raw_sha256"])
        expected=[round(d*t["scale"]) for d in t["size"]]
        assert row["size"]==expected
        with Image.open(raw) as im:
            assert im.mode=="RGBA" and list(im.size)==row["raw_size"];hd=im.crop((0,0,*expected))
        with Image.open(original(a,rel)) as im:old=im.convert("RGBA")
        base=hd.resize(old.size,Image.Resampling.LANCZOS)
        aa=old.getchannel("A").point(lambda v:255 if v>=128 else 0);bb=base.getchannel("A").point(lambda v:255 if v>=128 else 0)
        union=ImageChops.lighter(aa,bb).histogram()[255];intersection=ImageChops.darker(aa,bb).histogram()[255]
        iou=intersection/max(1,union);assert union and iou>=.96,(rel,"alpha moved",iou)
        for dest,im in ((a.pack/rel,hd),(a.pack/"base"/rel,base)):
            dest.parent.mkdir(parents=True,exist_ok=True);im.save(dest,compress_level=5)
        variants[rel]={"kind":t["kind"],"size":expected,"scale":t["scale"],"sha256":sha(a.pack/rel),
            "base_sha256":t["base_sha256"],"base_file":"base/"+rel,"base_size":t["size"],
            "base_candidate_sha256":sha(a.pack/"base"/rel),"alpha_iou":round(iou,6)}
        idx=len(variants)-1;x=(idx%4)*375;y=(idx//4)*190
        draw.text((x+7,y+5),rel+" / "+str(round(iou,3)),fill="white")
        box=old.getchannel("A").getbbox()
        for j,im in enumerate((old,base)):
            q=im.crop(box);q.thumbnail((180,158),Image.Resampling.LANCZOS)
            bg=Image.new("RGBA",(184,158),(43,67,55,255));bg.alpha_composite(q,((184-q.width)//2,(158-q.height)//2))
            sheet.paste(bg.convert("RGB"),(x+j*186,y+23))
        print("MAP01_ART_C1_VERIFIED",rel,expected,round(iou,6),flush=True)
    assert len(variants)==38 and len(p["empty"])==17
    sheet.save(a.pack/"material-comparison.jpg",quality=88,optimize=True)
    dump(a.pack/"manifest.json",{"schema":SCHEMA,"source_blend_sha256":SOURCE,"base_manifest_sha256":BASE,
        "geometry_sha256":GEOMETRY,"living_manifest_sha256":LIVING,"source_unchanged":True,"placements":825,
        "core_grid":[184,160],"variants":variants,"empty_tiles":p["empty"],"excluded":sorted(EXCLUDED),
        "materials":r["materials"],"geometry_digest":r["geometry_digest"],"source_render_receipt_sha256":sha(a.out/"render_receipt.json"),
        "comparison_sha256":sha(a.pack/"material-comparison.jpg"),"registered_count":55,"baked_count":38})
    shutil.copyfile(a.out/"render_receipt.json",a.pack/"render_receipt.json")
    print("MAP01_ART_C1_PACK_PASS 38 / 55; 17 exact empty; 2 Field V9 exclusions; 825 positions preserved",flush=True)
def stage(a):
    # Called in the exact same workflow run, after successful source job.
    # Do not edit original CI399, ENV-R1, V9 or native manifest assets.
    from PIL import Image
    _,rows=inventory(a);m=load(a.pack/"manifest.json")
    assert m["schema"]==SCHEMA and m["source_blend_sha256"]==SOURCE and m["source_unchanged"]
    assert m["base_manifest_sha256"]==BASE and m["geometry_sha256"]==GEOMETRY and m["living_manifest_sha256"]==LIVING
    assert m["placements"]==825 and m["core_grid"]==[184,160] and set(m["excluded"])==EXCLUDED
    assert set(m["variants"])|set(m["empty_tiles"])==set(rows) and len(m["variants"])==38 and len(m["empty_tiles"])==17
    assert not(set(m["variants"])&set(m["empty_tiles"]))
    dst=a.native/"environment_closure";assert not dst.exists();dst.mkdir()
    for rel in m["empty_tiles"]:
        with Image.open(original(a,rel)) as im:assert im.getchannel("A").getbbox() is None
    for rel,row in m["variants"].items():
        t=rows[rel];assert row["base_sha256"]==t["base_sha256"] and row["base_size"]==t["size"]
        assert row["base_file"]=="base/"+rel and row["scale"]==t["scale"] and row["alpha_iou"]>=.96
        assert row["size"]==[round(d*t["scale"]) for d in t["size"]]
        for name,h,size in ((rel,row["sha256"],row["size"]),(row["base_file"],row["base_candidate_sha256"],row["base_size"])):
            check(a.pack/name,h)
            with Image.open(a.pack/name) as im:assert im.mode=="RGBA" and list(im.size)==size
            out=dst/name;out.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(a.pack/name,out);check(out,h)
    shutil.copyfile(a.pack/"manifest.json",dst/"manifest.json")
    check(a.native/"manifest.json",BASE);check(a.living/"complete_manifest.json",LIVING)
    print("MAP01_ART_C1_STAGE_PASS",len(m["variants"]),flush=True)
if __name__=="__main__":
    argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    ap=argparse.ArgumentParser()
    for k in ("native","living","out","pack"):ap.add_argument("--"+k,type=Path,required=True)
    ap.add_argument("--mode",choices=("plan","render","pack","stage"),required=True)
    a=ap.parse_args(argv);a.out.mkdir(parents=True,exist_ok=True)
    globals()[a.mode](a)
