"""HCF01: three editable adult female head studies from MPFB2's own basemesh.
No production activation. No face remap, no fused Hanfu, no new Studio.
"""
import bpy, sys, importlib, json, math, hashlib
from pathlib import Path
from mathutils import Vector
from collections import Counter

args=sys.argv[sys.argv.index("--")+1:]
assets,out=map(lambda p:Path(p).resolve(),args)
out.mkdir(parents=True,exist_ok=True)
assert bpy.app.version >= (4,2,0)
# The extension is enabled by Blender CLI before this script.
def service(module,name):
    found=next((k for k in list(sys.modules) if k.endswith("mpfb.services."+module)),None)
    assert found, "MPFB service missing: "+module
    return getattr(importlib.import_module(found),name)
Human=service("humanservice","HumanService")
Target=service("targetservice","TargetService")
Location=service("locationservice","LocationService")
targets=Path(Location.get_mpfb_data("targets"))
def asset(name):
    paths=sorted(assets.rglob(name))
    assert paths, "System asset missing: "+name
    return str(paths[0])
skin=asset("young_asian_female.mhmat")
parts=[(asset("high-poly.mhclo"),"Eyes"),(asset("eyebrow001.mhclo"),"Eyebrows"),(asset("eyelashes01.mhclo"),"Eyelashes")]
# Same adult phenotype, same topology, same skin and lighting: only authored morphs differ.
macro=Target.get_default_macro_info_dict()
macro.update(gender=0.0,age=.50,weight=.44,muscle=.38,height=.53,proportions=.57)
macro["race"]={"asian":.85,"caucasian":.15,"african":0.0}
common={"head/head-oval":.27,"nose/nose-scale-horiz-decr":.17,"nose/nose-point-width-decr":.13,
        "chin/chin-width-decr":.19,"mouth/mouth-upperlip-volume-incr":.12}
variants={
"F01_calm":{"head/head-oval":.42,"chin/chin-width-decr":.25,"nose/nose-greek-incr":.14,"mouth/mouth-angles-up":.08},
"F02_soft":{"head/head-round":.21,"chin/chin-height-decr":.18,"mouth/mouth-lowerlip-volume-incr":.19,"mouth/mouth-angles-up":.22},
"F03_sharp":{"head/head-diamond":.28,"chin/chin-width-decr":.33,"nose/nose-scale-depth-incr":.12,"mouth/mouth-scale-horiz-decr":.11}}
for name,d in variants.items():
    for side in ("l","r"):
        d[f"eyes/{side}-eye-scale-incr"]={"F01_calm":.15,"F02_soft":.22,"F03_sharp":.08}[name]
        d[f"eyes/{side}-eye-eyefold-up"]={"F01_calm":.12,"F02_soft":.15,"F03_sharp":.07}[name]
        d[f"cheek/{side}-cheek-bones-incr"]={"F01_calm":.12,"F02_soft":.07,"F03_sharp":.27}[name]
        if name=="F02_soft":d[f"cheek/{side}-cheek-volume-incr"]=.15
        if name=="F03_sharp":d[f"eyes/{side}-eye-corner1-up"]=.14
receipt={"status":"PENDING_VISUAL","blender":bpy.app.version_string,"mpfb_pin":"d0a32e57a7f915cb2f2b95410e2117648c7bbb7e",
"macro":macro,"skin_source":Path(skin).name,"part_sources":[[Path(p).name,t] for p,t in parts],"master_approved":False,"runtime_activation":False,"variants":[]}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write():
    (out/"receipt.json").write_text(json.dumps(receipt,indent=2))
write()
def mat(name,col,rough=.70):
    m=bpy.data.materials.new(name);m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF");bs.inputs["Base Color"].default_value=(*col,1)
    bs.inputs["Roughness"].default_value=rough
    return m
def aim(o,p):o.rotation_euler=(Vector(p)-o.location).to_track_quat("-Z","Y").to_euler()
def render_setup():
    sc=bpy.context.scene
    sc.render.engine="CYCLES";sc.cycles.device="CPU";sc.cycles.samples=40
    sc.cycles.use_denoising=False;sc.cycles.use_adaptive_sampling=True;sc.cycles.adaptive_threshold=.035
    sc.cycles.max_bounces=5;sc.render.threads_mode="FIXED";sc.render.threads=4
    sc.render.resolution_x=640;sc.render.resolution_y=640;sc.render.resolution_percentage=100
    sc.render.film_transparent=True;sc.render.image_settings.file_format="PNG";sc.render.image_settings.color_mode="RGBA"
    sc.view_settings.view_transform="AgX"
    sc.world=bpy.data.worlds.new("HCF neutral environment");sc.world.use_nodes=True
    sc.world.node_tree.nodes["Background"].inputs[0].default_value=(.8,.86,1,1)
    sc.world.node_tree.nodes["Background"].inputs[1].default_value=.26
    cd=bpy.data.cameras.new("Face audit orthographic");cam=bpy.data.objects.new(cd.name,cd);sc.collection.objects.link(cam);sc.camera=cam;cd.type="ORTHO"
    return sc,cam
def clear_scene():
    for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
    bpy.context.view_layer.update()
for name,edits in variants.items():
    clear_scene()
    dst=out/name;dst.mkdir(exist_ok=True)
    body=Human.create_human(macro_detail_dict=macro,mask_helpers=True)
    body.name=name+" | MPFB editable base"
    weights=dict(common);weights.update(edits)
    for key,w in weights.items():
        path=targets/(key+".target.gz")
        assert path.is_file(), str(path)
        Target.load_target(body,str(path),weight=w)
    bpy.context.view_layer.update()
    Human.set_character_skin(skin,body,skin_type="MAKESKIN")
    for path,kind in parts:Human.add_mhclo_asset(path,body,asset_type=kind)
    bpy.context.view_layer.update()
    # Keep native shape keys and UVs. Subdivision is nondestructive.
    sub=body.modifiers.new("Face surface preview subdivision","SUBSURF");sub.levels=1;sub.render_levels=2
    for obj in bpy.context.scene.objects:
        if obj.type=="MESH":
            for poly in obj.data.polygons:poly.use_smooth=True
    faces=body.data.polygons
    topo=hashlib.sha256(json.dumps([list(p.vertices) for p in faces],separators=(",",":")).encode()).hexdigest()
    # Use evaluated body with masked helper geometry, not armature/helper bounds.
    deps=bpy.context.evaluated_depsgraph_get();ev=body.evaluated_get(deps)
    pts=[ev.matrix_world@v.co for v in ev.data.vertices]
    lo=Vector([min(v[i] for v in pts) for i in range(3)]);hi=Vector([max(v[i] for v in pts) for i in range(3)])
    h=hi.z-lo.z;assert .8<h<2.6, (lo,hi)
    head=[v for v in pts if v.z>hi.z-h*.155]
    assert head
    # Determine anterior direction from nose tip protrusion around facial midline.
    mid=(lo.x+hi.x)/2
    band=[v for v in head if abs(v.x-mid)<h*.021 and hi.z-h*.103<v.z<hi.z-h*.048]
    assert band
    # MPFB's standard coordinate convention: front -Y. Include reverse side view for verification.
    target=Vector((mid,(min(v.y for v in head)+max(v.y for v in head))/2,hi.z-h*.083))
    row={"id":name,"topology_sha256":topo,"vertices":len(body.data.vertices),"polygons":len(faces),
         "quads":sum(len(p.vertices)==4 for p in faces),"uv_layers":[u.name for u in body.data.uv_layers],
         "shape_keys":len(body.data.shape_keys.key_blocks),"weights":weights,"bounds":[list(lo),list(hi)],"renders":[]}
    receipt["variants"].append(row);write()
    sc,cam=render_setup()
    cam.data.ortho_scale=h*.197
    clay=mat("Neutral clay",(.34,.34,.34))
    # Retain eye mesh geometry but use clay only for skin; eyelashes/eyebrows
    # stay hidden in clay so they do not become opaque masks.
    body_mats=list(body.data.materials)
    meshes=[o for o in sc.objects if o.type=="MESH"]
    other=[o for o in meshes if o!=body]
    lights=[]
    for label,offset,power,size in [
        ("Key",(-.42,-.68,.40),32,.50),("Fill",(.50,-.40,.12),16,.55),("Rim",(.12,.53,.45),23,.40)]:
        ld=bpy.data.lights.new(label,"AREA");ld.energy=power;ld.shape="DISK";ld.size=size
        l=bpy.data.objects.new(label,ld);sc.collection.objects.link(l);lights.append((l,Vector(offset)))
    for az,label in [(0,"front"),(45,"threequarter"),(90,"profile")]:
        a=math.radians(az)
        def rot(v):return Vector((math.cos(a)*v.x-math.sin(a)*v.y,math.sin(a)*v.x+math.cos(a)*v.y,v.z))
        cam.location=target+rot(Vector((0,-1.0,0)));aim(cam,target)
        for l,off in lights:l.location=target+rot(off);aim(l,target)
        for mode in ["material","clay"]:
            if mode=="clay":
                for i in range(len(body.data.materials)):body.data.materials[i]=clay
                for o in other:
                    # Hide textured eyebrow/lash cards in geometry-only view.
                    o.hide_render=("brow" in o.name.lower() or "lash" in o.name.lower())
            else:
                for i,m in enumerate(body_mats):body.data.materials[i]=m
                for o in other:o.hide_render=False
            f=dst/(label+"_"+mode+".png");sc.render.filepath=str(f)
            bpy.ops.render.render(write_still=True)
            assert f.stat().st_size>1000
            row["renders"].append({"file":str(f.relative_to(out)),"sha256":sha(f)});write()
    for i,m in enumerate(body_mats):body.data.materials[i]=m
    for o in other:o.hide_render=False
    # Save at front portrait, with real UVs, retained morphs and packed materials.
    cam.location=target+Vector((0,-1,0));aim(cam,target)
    bpy.ops.file.pack_all()
    bpy.context.preferences.filepaths.save_version=0
    blend=dst/(name+".blend")
    bpy.ops.wm.save_as_mainfile(filepath=str(blend))
    row["blend_sha256"]=sha(blend);write()
assert len({v["topology_sha256"] for v in receipt["variants"]})==1
assert sum(len(v["renders"]) for v in receipt["variants"])==18
receipt["status"]="RENDERED_PENDING_VISUAL";write()
