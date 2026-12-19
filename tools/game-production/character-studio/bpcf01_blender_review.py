"""BPCF01 isolated source inspection, not a new Studio or approved master.
Run inside Blender with -- <candidate> <input glTF binary> <output dir>.
No topology/UV/armature mutation, no custom model geometry, no external add-on.
"""
import bpy, sys, json, math, hashlib, struct, os
from pathlib import Path
from mathutils import Vector
from collections import Counter

candidate, input_name, output_name = sys.argv[sys.argv.index("--")+1:]
src = Path(input_name).resolve()
out = Path(output_name).resolve()
out.mkdir(parents=True, exist_ok=True)
registry = json.loads(Path(__file__).with_name("bpcf01_sources.json").read_text())
entry = registry[candidate]
data = src.read_bytes()
assert len(data) >= 20 and data[:4] == b"glTF"
magic, version, length = struct.unpack_from("<4sII", data)
assert version == 2 and length == len(data)
json_len, json_type = struct.unpack_from("<II", data, 12)
assert json_type == 0x4E4F534A
doc = json.loads(data[20:20+json_len].decode("utf-8"))
digest = hashlib.sha256(data).hexdigest()
if "sha1" in entry:
    assert len(data) == entry["bytes"]
    assert hashlib.sha1(b"blob "+str(len(data)).encode()+b"\0"+data).hexdigest() == entry["sha1"]
if "sha256" in entry:
    assert digest == entry["sha256"], "Content address mismatch"
if "expected_bytes" in entry:
    tri = 0
    for mesh in doc.get("meshes", []):
        for primitive in mesh.get("primitives", []):
            assert primitive.get("mode", 4) == 4, "Unexpected primitive mode"
            idx = primitive.get("indices", primitive["attributes"]["POSITION"])
            tri += doc["accessors"][idx]["count"] // 3
    facts = {"bytes":len(data), "triangles":tri, "meshes":len(doc.get("meshes",[])),
             "materials":len(doc.get("materials",[])), "textures":len(doc.get("textures",[]))}
    (out/"source_facts.json").write_text(json.dumps({"actual":facts, "sha256_observed":digest,
        "verification":"publisher metadata, not independently published hash"},indent=2))
    for k,v in facts.items():
        assert v == entry["expected_"+k], "Publisher file fact mismatch: "+k

assert all("uri" not in x or x["uri"].startswith("data:") for x in doc.get("images", [])), "Unexpected external texture"
assert all("uri" not in x or x["uri"].startswith("data:") for x in doc.get("buffers", [])), "Unexpected external buffer"
original = out / ("original."+entry["format"])
original.write_bytes(data)
# VRM is a GLB container. Import its standard glTF mesh/material fallback.
# MToon semantics are not asserted identical; original VRM is preserved.
glb = out / "import.glb"
glb.write_bytes(data)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(glb))
# Bone custom-shape helper is not character geometry (observed Icosphere in VRM audit).
helpers = {pb.custom_shape for arm in bpy.context.scene.objects if arm.type == "ARMATURE" for pb in arm.pose.bones if pb.custom_shape}
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH" and o not in helpers and not o.hide_render and not (entry["format"]=="vrm" and o.name=="Icosphere" and len(o.data.vertices)==42)]
for o in helpers:
    o.hide_render = True
for o in bpy.context.scene.objects:
    if entry["format"]=="vrm" and o.type=="MESH" and o.name=="Icosphere" and len(o.data.vertices)==42:
        o.hide_render=True
assert meshes, "No imported meshes"
bpy.context.view_layer.update()
deps = bpy.context.evaluated_depsgraph_get()
points = []
for o in meshes:
    ev=o.evaluated_get(deps)
    points.extend(ev.matrix_world @ v.co for v in ev.data.vertices)
assert all(math.isfinite(c) for v in points for c in v)
lo = Vector([min(p[i] for p in points) for i in range(3)])
hi = Vector([max(p[i] for p in points) for i in range(3)])
h = hi.z-lo.z
assert h > 0.001 and h < 10000
center = (lo+hi)*0.5
rows = []
for obj in meshes:
    m = obj.data
    m.calc_loop_triangles()
    edges = Counter(tuple(sorted(e)) for p in m.polygons for e in p.edge_keys)
    rows.append({"name":obj.name, "vertices":len(m.vertices), "faces":len(m.polygons),
                 "triangles":len(m.loop_triangles), "boundary_edges":sum(v==1 for v in edges.values()),
                 "nonmanifold_gt2":sum(v>2 for v in edges.values()),
                 "uv_layers":[u.name for u in m.uv_layers],
                 "materials":[x.name if x else None for x in m.materials],
                 "vertex_groups":len(obj.vertex_groups)})
imgs = [{"name":i.name,"size":list(i.size),"colorspace":i.colorspace_settings.name,
         "packed":bool(i.packed_file),"source":i.source} for i in bpy.data.images if i.source not in ("GENERATED","VIEWER")]
missing = [i["name"] for i in imgs if min(i["size"]) <= 0]
mat_rows = []
for m in bpy.data.materials:
    nodes = list(m.node_tree.nodes) if m.use_nodes and m.node_tree else []
    mat_rows.append({"name":m.name,"image_nodes":[{"node":n.name,"image":n.image.name if n.image else None} for n in nodes if n.type=="TEX_IMAGE"]})
receipt={"status":"IMPORTED_PENDING_VISUAL", "candidate":candidate, "role":entry["role"], "source":entry, "sha256":digest,
         "source_glb":{"meshes":len(doc.get("meshes",[])), "materials":len(doc.get("materials",[])),
                       "textures":len(doc.get("textures",[])), "skins":len(doc.get("skins",[])),
                       "animations":len(doc.get("animations",[])), "extensions":doc.get("extensionsUsed",[])},
         "blender":bpy.app.version_string,"mesh_objects":rows, "materials":mat_rows,"images":imgs,
         "missing_images":missing,"bounds":[list(lo),list(hi)],"armatures":sum(o.type=="ARMATURE" for o in bpy.context.scene.objects),
         "face_framing":"top 22% of bounds; manual face landmark/identity review pending",
         "weapon_separated":False,"new_costume_authored":False,"master_approved":False,"runtime_activation":False,
         "material_note":"Standard glTF fallback; VRM MToon renderer equivalence not established.", "renders":[]}
def save_receipt():
    (out/"receipt.json").write_text(json.dumps(receipt,ensure_ascii=False,indent=2))
save_receipt()
assert not missing, "Missing texture data"
scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = 48
# Ubuntu Blender package has no OpenImageDenoiser (CI50520239007).
scene.cycles.use_denoising = False
scene.cycles.use_adaptive_sampling = True
scene.cycles.adaptive_threshold = 0.025
scene.cycles.max_bounces = 4
scene.render.threads_mode = "FIXED"
scene.render.threads = 4
scene.render.resolution_percentage = 100
scene.render.film_transparent = True
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
scene.view_settings.view_transform = "Standard"
scene.view_settings.exposure = 0.0
scene.world = bpy.data.worlds.new("BPCF neutral studio")
scene.world.use_nodes = True
scene.world.node_tree.nodes.get("Background").inputs[0].default_value = (0.72,0.78,0.86,1)
scene.world.node_tree.nodes.get("Background").inputs[1].default_value = 0.22
camdata = bpy.data.cameras.new("BPCF audit camera")
cam = bpy.data.objects.new("BPCF audit camera",camdata)
scene.collection.objects.link(cam)
camdata.type = "ORTHO"
camdata.clip_end = max(100,h*20)
scene.camera = cam
def point(obj,target):
    obj.rotation_euler = (target-obj.location).to_track_quat("-Z","Y").to_euler()
lights = []
for name, xyz, strength, size, color in [
    ("Key",(-0.9,-1.5,1.4),420,1.2,(1.0,0.94,0.86)),
    ("Fill",(1.1,-0.5,0.7),220,1.5,(0.84,0.91,1.0)),
    ("Rim",(0.2,1.4,1.5),320,1.0,(1.0,0.98,0.94))]:
    ld=bpy.data.lights.new(name,"AREA")
    ld.energy=strength*0.20*(h/1.75)**2
    ld.shape="DISK"
    ld.size=size*h/1.75
    ld.color=color
    light=bpy.data.objects.new(name,ld)
    scene.collection.objects.link(light)
    light.location=center+Vector(xyz)*h
    point(light,center)
    lights.append((light,Vector(xyz)))
clay=bpy.data.materials.new("BPCF geometry inspection clay")
clay.use_nodes=True
bs=clay.node_tree.nodes.get("Principled BSDF")
bs.inputs["Base Color"].default_value=(0.32,0.32,0.32,1)
bs.inputs["Roughness"].default_value=0.82
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(out/"editable_source.blend"))
# Source model unchanged. Clay override intentionally reveals opaque hair-card geometry.
# Camera and lights rotate together, preserving comparable lighting per direction.
views = [("az000",0),("az090",90),("az180",180),("az270",270)]
if entry["role"]=="STATIC_COSTUME_REFERENCE":
    views=[("az000",0),("az045",45)]
front_offset=180 if entry["format"]=="vrm" else 0
receipt["review_revision"]="R4 exposure and camera correction"
receipt["front_offset_degrees"]=front_offset
receipt["excluded_helpers"]=[o.name for o in bpy.context.scene.objects if o.type=="MESH" and o not in meshes]
face_obj=next((o for o in meshes if o.name=="Face"),None)
face_points=[]
if face_obj:
    ev=face_obj.evaluated_get(deps)
    face_points=[ev.matrix_world @ v.co for v in ev.data.vertices]
def fit_camera(points,margin=1.15):
    # fit actual projected vertices with correct camera aspect in portrait or square.
    q=cam.rotation_euler.to_matrix();right=q@Vector((1,0,0));up=q@Vector((0,1,0))
    xs=[v.dot(right) for v in points];ys=[v.dot(up) for v in points]
    dx=(min(xs)+max(xs))/2-cam.location.dot(right)
    dy=(min(ys)+max(ys))/2-cam.location.dot(up)
    cam.location+=right*dx+up*dy
    aspect=scene.render.resolution_x/scene.render.resolution_y
    camdata.ortho_scale=margin*max((max(xs)-min(xs))/min(1,aspect),(max(ys)-min(ys))*max(1,aspect))
for label, angle in views:
    a=math.radians(angle+front_offset)
    rot=lambda v:Vector((math.cos(a)*v.x-math.sin(a)*v.y,math.sin(a)*v.x+math.cos(a)*v.y,v.z))
    for lamp, offset in lights:
        lamp.location=center+rot(offset)*h
        point(lamp,center)
    for framing in ("body","head"):
        target=center.copy()
        if framing=="head": target.z=hi.z-h*.12
        else: target.z=lo.z+h*.5
        direction=rot(Vector((0,-1,0)))
        cam.location=target+direction*h*2.8
        point(cam,target)
        if framing=="body":
            scene.render.resolution_x=512
            scene.render.resolution_y=768
            fit_camera(points)
        else:
            scene.render.resolution_x=512
            scene.render.resolution_y=512
            if face_points:
                fit_camera(face_points,1.65)
            else:
                camdata.ortho_scale=h*.30
        for mode in ("material","clay"):
            bpy.context.view_layer.material_override=clay if mode=="clay" else None
            scene.view_settings.view_transform="Standard" if mode=="material" and entry["format"]=="vrm" else "AgX"
            name=f"{label}_{framing}_{mode}.png"
            scene.render.filepath=str(out/name)
            bpy.ops.render.render(write_still=True)
            f=out/name
            assert f.is_file() and f.stat().st_size>1000
            receipt["renders"].append({"file":name,"sha256":hashlib.sha256(f.read_bytes()).hexdigest(),"mode":mode})
            save_receipt()
bpy.context.view_layer.material_override=None
# map-angle sample, same orthographic elevation as TMB environment (visual only).
target=center.copy()
az=math.radians(45+front_offset); el=math.radians(31.3)
scene.view_settings.view_transform="Standard" if entry["format"]=="vrm" else "AgX"
cam.location=target+Vector((math.sin(az)*math.cos(el),-math.cos(az)*math.cos(el),math.sin(el)))*h*3
point(cam,target)
scene.render.resolution_x=512; scene.render.resolution_y=768
fit_camera(points)
scene.render.filepath=str(out/"game_angle_material.png")
bpy.ops.render.render(write_still=True)
f=out/"game_angle_material.png"
receipt["renders"].append({"file":f.name,"sha256":hashlib.sha256(f.read_bytes()).hexdigest(),"mode":"material"})
receipt["status"]="RENDERED_PENDING_VISUAL"
save_receipt()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/"editable_source.blend"))
glb.unlink()
print(json.dumps({"candidate":candidate,"status":receipt["status"],"renders":len(receipt["renders"]),"runtime_activation":False}))
