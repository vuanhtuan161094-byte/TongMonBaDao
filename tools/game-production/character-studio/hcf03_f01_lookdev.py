"""HCF03: F01 commercial face and hair lookdev.
No production activation. No face remap, no fused Hanfu, no new Studio.
"""
import bpy, sys, importlib, json, math, hashlib
from pathlib import Path
from mathutils import Vector
from collections import Counter

args=sys.argv[sys.argv.index("--")+1:]
assets,out,baseline=map(lambda p:Path(p).resolve(),args)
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
parts=[(asset("high-poly.mhclo"),"Eyes"),(asset("eyebrow001.mhclo"),"Eyebrows"),(asset("eyelashes01.mhclo"),"Eyelashes"),(asset("long01.mhclo"),"Hair")]
# Same adult phenotype, same topology, same skin and lighting: only authored morphs differ.
macro=Target.get_default_macro_info_dict()
macro.update(gender=0.0,age=.50,weight=.44,muscle=.38,height=.53,proportions=.57)
macro["race"]={"asian":.85,"caucasian":.15,"african":0.0}
# Exact F01 macro and original topology; absolute weights replace rather than stack.
# References: JX3 official face guide and Justice developer face customization:
# https://jx3.xoyo.com/show-3999-118-1.html
# https://www.taptap.cn/moment/414060420395958791
common={}
variants={"F01_lookdev":{"head/head-oval":0.57,"chin/chin-width-decr":0.38,"nose/nose-greek-incr":0.3,"mouth/mouth-angles-up":0.14,"nose/nose-scale-horiz-decr":0.26,"nose/nose-point-width-decr":0.29,"mouth/mouth-upperlip-volume-incr":0.19,"mouth/mouth-lowerlip-volume-incr":0.19,"mouth/mouth-upperlip-middle-down":0.28,"mouth/mouth-lowerlip-middle-up":0.32,"mouth/mouth-cupidsbow-incr":0.19,"nose/nose-nostrils-width-decr":0.22,"nose/nose-scale-depth-incr":0.13,"nose/nose-point-up":0.015,"chin/chin-height-decr":0.13,"eyes/l-eye-scale-incr":0.36,"eyes/l-eye-eyefold-up":0.31,"eyes/l-eye-corner1-up":0.17,"eyes/l-eye-height1-incr":0.21,"eyes/l-eye-height2-incr":0.12,"eyes/l-eye-bag-decr":0.07,"cheek/l-cheek-bones-incr":0.23,"eyes/r-eye-scale-incr":0.36,"eyes/r-eye-eyefold-up":0.31,"eyes/r-eye-corner1-up":0.17,"eyes/r-eye-height1-incr":0.21,"eyes/r-eye-height2-incr":0.12,"eyes/r-eye-bag-decr":0.07,"cheek/r-cheek-bones-incr":0.23,"eyebrows/eyebrows-angle-up":0.12,"eyebrows/eyebrows-trans-down":0.08,"eyes/l-eye-height3-incr":0.08,"cheek/l-cheek-volume-incr":0.07,"eyes/r-eye-height3-incr":0.08,"cheek/r-cheek-volume-incr":0.07}}
reference=json.loads((baseline/"receipt.json").read_text())
original=next(v for v in reference["variants"] if v["id"]=="F01_calm")
assert original["topology_sha256"]=="1f78e347f544c2377abee83216f297dc9499b73b7a149bd8b8d849b5553d95db"
assert reference["macro"]==macro
source_blend=baseline/"F01_calm/F01_calm.blend"
assert hashlib.sha256(source_blend.read_bytes()).hexdigest()==original["blend_sha256"]
# Read the original front camera from the accepted technical artifact, not a new framing.
with bpy.data.libraries.load(str(source_blend),link=False) as (src,dst):
    camera_names=[n for n in src.objects if n.startswith("Face audit orthographic")]
    assert len(camera_names)==1,camera_names
    dst.objects=camera_names
ref_camera=dst.objects[0]
ref_target=ref_camera.location.copy()+Vector((0,1.0,0))
ref_scale=ref_camera.data.ortho_scale
bpy.data.objects.remove(ref_camera,do_unlink=True)
receipt={"status":"PENDING_VISUAL","blender":bpy.app.version_string,"mpfb_pin":"d0a32e57a7f915cb2f2b95410e2117648c7bbb7e",
"macro":macro,"skin_source":Path(skin).name,"part_sources":[[Path(p).name,t] for p,t in parts],"master_approved":False,"runtime_activation":False,"baseline_run":50634026901,"baseline_commit":"c52f7bcf3676a03a2773d98ac76128625b0e0e9c","review_revision":"HCF03_LOOKDEV","review_source_run":50641415041,"lookdev":[],"variants":[]}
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
    part_objects={kind:Human.add_mhclo_asset(path,body,asset_type=kind) for path,kind in parts}
    # Work on real material inputs, not arbitrary material names or texture replacement.
    def principled(obj):
        for m in obj.data.materials:
            if m and m.use_nodes:
                for n in m.node_tree.nodes:
                    if n.type=="BSDF_PRINCIPLED":yield m,n
    def adjust_socket(m,n,key,value):
        socket=n.inputs.get(key)
        if socket is None:return
        if socket.is_linked:return
        socket.default_value=value
        receipt["lookdev"].append({"material":m.name,"input":key,"value":value})
    for m,n in principled(body):
        tree=m.node_tree; socket=n.inputs["Base Color"]
        if socket.is_linked:
            old_link=socket.links[0];source=old_link.from_socket
            tree.links.remove(old_link)
            hsv=tree.nodes.new("ShaderNodeHueSaturation");hsv.label="HCF02 warm natural skin"
            hsv.inputs["Saturation"].default_value=1.20 if m.name.endswith(".lips") else 1.07
            hsv.inputs["Value"].default_value=.78 if m.name.endswith(".lips") else .91
            tree.links.new(source,hsv.inputs["Color"]);tree.links.new(hsv.outputs["Color"],socket)
            receipt["lookdev"].append({"material":m.name,"operation":"linked source color preserved; separate lip and skin adjustment","saturation":hsv.inputs["Saturation"].default_value,"value":hsv.inputs["Value"].default_value})
        adjust_socket(m,n,"Subsurface Weight",.035)
        adjust_socket(m,n,"Subsurface Scale",.012)
        adjust_socket(m,n,"Roughness",.39 if m.name.endswith(".lips") else .54)
        adjust_socket(m,n,"Specular IOR Level",.32)
    # Replace the orange iris shader, not just the tint. Retain the fitted MPFB eye mesh.
    bpy.context.view_layer.update()
    eye=part_objects["Eyes"]
    pts=[eye.matrix_world@v.co for v in eye.data.vertices]
    mid=(min(v.x for v in pts)+max(v.x for v in pts))/2
    coords=eye.data.attributes.new("HCF_eye_coord","FLOAT_VECTOR","POINT")
    centers=[]
    for left in (True,False):
        ids=[i for i,p in enumerate(pts) if (p.x<mid)==left]
        assert len(ids)>10
        lo=Vector([min(pts[i][k] for i in ids) for k in range(3)])
        hi=Vector([max(pts[i][k] for i in ids) for k in range(3)])
        c=(hi+lo)*.5;r=(hi-lo)*.5
        assert all(.003<x<.04 for x in r),(c,r)
        centers.append((c,r))
        for i in ids:
            d=pts[i]-c
            coords.data[i].vector=(d.x/r.x,d.z/r.z,-d.y/r.y)
    m=mat("HCF03 dark tea iris",(.68,.62,.57),.32)
    nt=m.node_tree;ns=nt.nodes;links=nt.links
    bs=ns.get("Principled BSDF");bs.inputs["Specular IOR Level"].default_value=.25
    at=ns.new("ShaderNodeAttribute");at.attribute_name=coords.name
    sep=ns.new("ShaderNodeSeparateXYZ");links.new(at.outputs["Vector"],sep.inputs[0])
    def calc(op,a,b=None):
        n=ns.new("ShaderNodeMath");n.operation=op
        for k,val in enumerate((a,b)):
            if val is None:continue
            if isinstance(val,(int,float)):n.inputs[k].default_value=val
            else:links.new(val,n.inputs[k])
        return n.outputs[0]
    rad=calc("SQRT",calc("ADD",calc("MULTIPLY",sep.outputs["X"],sep.outputs["X"]),calc("MULTIPLY",sep.outputs["Y"],sep.outputs["Y"])))
    ramp=ns.new("ShaderNodeValToRGB");cr=ramp.color_ramp;cr.interpolation="EASE"
    stops=[(0,(.003,.002,.002,1)),(.19,(.003,.002,.002,1)),(.23,(.055,.032,.022,1)),(.36,(.093,.055,.037,1)),(.46,(.026,.017,.012,1)),(.49,(.013,.009,.007,1)),(.53,(.70,.64,.59,1)),(1,(.70,.64,.59,1))]
    cr.elements[0].color=stops[0][1];cr.elements[1].color=stops[-1][1]
    for pos,col in stops[1:-1]:cr.elements.new(pos).color=col
    links.new(rad,ramp.inputs["Fac"])
    mix=ns.new("ShaderNodeMixRGB");mix.inputs[1].default_value=(.70,.64,.59,1)
    links.new(calc("GREATER_THAN",sep.outputs["Z"],.45),mix.inputs[0])
    links.new(ramp.outputs["Color"],mix.inputs[2]);links.new(mix.outputs[0],bs.inputs["Base Color"])
    eye.data.materials.clear();eye.data.materials.append(m)
    for face in eye.data.polygons:face.material_index=0
    receipt["lookdev"].append({"operation":"fitted eye geometry; independent dark pupil, iris, limbal ring, sclera","eyes":[{"center":list(c),"radius":list(r)} for c,r in centers]})
    # Anatomically localized material masks; do not paint over geometry.
    mods=[(m,m.show_viewport) for m in body.modifiers]
    for m,_ in mods:m.show_viewport=False
    bpy.context.view_layer.update()
    ev=body.evaluated_get(bpy.context.evaluated_depsgraph_get())
    assert len(ev.data.vertices)==len(body.data.vertices)
    shaped=[ev.matrix_world@v.co for v in ev.data.vertices]
    for m,v in mods:m.show_viewport=v
    upper=body.data.attributes.new("HCF_upper_lid","FLOAT","POINT")
    blush=body.data.attributes.new("HCF_cheek_blush","FLOAT","POINT")
    for i,p in enumerate(shaped):
        u=b=0.0
        for c,r in centers:
            front=max(0,min(1,(c.y-p.y+.006)/.012))
            x=(p.x-c.x)/r.x;z=(p.z-c.z)/r.z
            u=max(u,front*math.exp(-((x/1.25)**2+((z-.65)/.48)**2)))
            side=1 if c.x>mid else -1
            b=max(b,front*math.exp(-(((x-side*.5)/1.5)**2+((z+2.15)/1.15)**2)))
        upper.data[i].value=u;blush.data[i].value=b
    for m,n in principled(body):
        if not (m.name.endswith(".body") or m.name.endswith(".lips")):continue
        tree=m.node_tree;sock=n.inputs["Base Color"]
        if not sock.is_linked:continue
        link=sock.links[0];source=link.from_socket;tree.links.remove(link)
        if m.name.endswith(".lips"):
            mix=tree.nodes.new("ShaderNodeMixRGB");mix.inputs[0].default_value=.32;mix.inputs[2].default_value=(.38,.095,.082,1)
            tree.links.new(source,mix.inputs[1]);source=mix.outputs[0]
        else:
            for name,color,strength in [("HCF_upper_lid",(.19,.085,.065,1),.42),("HCF_cheek_blush",(.54,.22,.19,1),.23)]:
                at=tree.nodes.new("ShaderNodeAttribute");at.attribute_name=name
                power=tree.nodes.new("ShaderNodeMath");power.operation="MULTIPLY";power.inputs[1].default_value=strength
                tree.links.new(at.outputs["Fac"],power.inputs[0])
                mix=tree.nodes.new("ShaderNodeMixRGB");mix.inputs[2].default_value=color
                tree.links.new(power.outputs[0],mix.inputs[0]);tree.links.new(source,mix.inputs[1]);source=mix.outputs[0]
        tree.links.new(source,sock)
    receipt["lookdev"].append({"operation":"localized upper eyelid, cheek and separate lip tone; original UV preserved"})
    hair=part_objects["Hair"]
    for m,n in principled(hair):
        tree=m.node_tree;sock=n.inputs["Base Color"]
        if sock.is_linked:
            link=sock.links[0];source=link.from_socket;tree.links.remove(link)
            tint=tree.nodes.new("ShaderNodeMixRGB");tint.blend_type="MULTIPLY";tint.inputs[0].default_value=1
            tint.inputs[2].default_value=(.26,.18,.14,1)
            tree.links.new(source,tint.inputs[1]);tree.links.new(tint.outputs[0],sock)
        else:sock.default_value=(.018,.012,.009,1)
        adjust_socket(m,n,"Roughness",.42)
    receipt["lookdev"].append({"operation":"fitted long01 dark hair, preserve existing alpha and strand textures","vertices":len(hair.data.vertices)})
    for kind in ("Eyebrows","Eyelashes"):
        for m,n in principled(part_objects[kind]):
            tree=m.node_tree
            if kind=="Eyebrows":
                socket=n.inputs["Base Color"]
                if socket.is_linked:
                    link=socket.links[0];source=link.from_socket;tree.links.remove(link)
                    tint=tree.nodes.new("ShaderNodeMixRGB");tint.blend_type="MULTIPLY";tint.inputs[0].default_value=1
                    tint.inputs[2].default_value=(.43,.36,.31,1)
                    tree.links.new(source,tint.inputs[1]);tree.links.new(tint.outputs[0],socket)
                alpha=n.inputs.get("Alpha")
                if alpha and alpha.is_linked:
                    link=alpha.links[0];source=link.from_socket;tree.links.remove(link)
                    power=tree.nodes.new("ShaderNodeMath");power.operation="POWER";power.inputs[1].default_value=.76
                    tree.links.new(source,power.inputs[0]);tree.links.new(power.outputs[0],alpha)
                receipt["lookdev"].append({"material":m.name,"operation":"darken existing brow color and strengthen connected alpha only"})
            adjust_socket(m,n,"Roughness",.65 if kind=="Eyebrows" else .38)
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
    assert topo==original["topology_sha256"]
    sc,cam=render_setup()
    target=ref_target.copy()
    cam.data.ortho_scale=ref_scale
    clay=mat("Neutral clay",(.34,.34,.34))
    # Retain eye mesh geometry but use clay only for skin; eyelashes/eyebrows
    # stay hidden in clay so they do not become opaque masks.
    body_mats=list(body.data.materials)
    eye=part_objects["Eyes"]
    eye_mats=list(eye.data.materials)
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
                for i in range(len(eye_mats)):eye.data.materials[i]=clay
                for o in other:o.hide_render=(o in (part_objects["Eyebrows"],part_objects["Eyelashes"],part_objects["Hair"]))
            else:
                for i,m in enumerate(body_mats):body.data.materials[i]=m
                for i,m in enumerate(eye_mats):eye.data.materials[i]=m
                for o in other:o.hide_render=False
            f=dst/(label+"_"+mode+".png");sc.render.filepath=str(f)
            bpy.ops.render.render(write_still=True)
            assert f.stat().st_size>1000
            row["renders"].append({"file":str(f.relative_to(out)),"sha256":sha(f)});write()
    # Two close-ups in the same lighting; do not call these approved.
    cam.location=target+Vector((0,-1,0));aim(cam,target)
    cam.data.ortho_scale=ref_scale*.75
    for l,off in lights:l.location=target+off;aim(l,target)
    for mode in ("material","clay"):
        for i,m in enumerate(body_mats):body.data.materials[i]=clay if mode=="clay" else m
        for i,m in enumerate(eye_mats):eye.data.materials[i]=clay if mode=="clay" else m
        for o in other:o.hide_render=(mode=="clay" and o in (part_objects["Eyebrows"],part_objects["Eyelashes"],part_objects["Hair"]))
        f=dst/("close_"+mode+".png");sc.render.filepath=str(f)
        bpy.ops.render.render(write_still=True)
        assert f.stat().st_size>1000
        row["renders"].append({"file":str(f.relative_to(out)),"sha256":sha(f)});write()
    cam.data.ortho_scale=ref_scale
    for i,m in enumerate(body_mats):body.data.materials[i]=m
    for i,m in enumerate(eye_mats):eye.data.materials[i]=m
    for o in other:o.hide_render=False
    hair.hide_render=True
    f=dst/"front_without_hair_material.png";sc.render.filepath=str(f)
    bpy.ops.render.render(write_still=True)
    assert f.stat().st_size>1000
    row["renders"].append({"file":str(f.relative_to(out)),"sha256":sha(f)});write()
    hair.hide_render=False
    # Save at front portrait, with real UVs, retained morphs and packed materials.
    cam.location=target+Vector((0,-1,0));aim(cam,target)
    bpy.ops.file.pack_all()
    bpy.context.preferences.filepaths.save_version=0
    blend=dst/(name+".blend")
    bpy.ops.wm.save_as_mainfile(filepath=str(blend))
    row["blend_sha256"]=sha(blend);write()
assert len({v["topology_sha256"] for v in receipt["variants"]})==1
assert sum(len(v["renders"]) for v in receipt["variants"])==9
receipt["status"]="RENDERED_PENDING_VISUAL";write()
