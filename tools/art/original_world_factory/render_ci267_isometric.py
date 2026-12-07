#!/usr/bin/env python3
"""Camera-only review of the EXACT saved CI267 Blender scene.
blender -b TMB_IMPERIAL_NATIVE_MASTERPLAN.blend -t 4 --python-exit-code 1 --python render_ci267_isometric.py -- /path/to/output
No procedural rebuild, image generation, world changes, or source .blend save.
Use the identical transient architecture render sanitation from CI267.
"""
import ast
import bpy
import bmesh
import hashlib
import json
import math
import sys
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view

OUT = Path(sys.argv[sys.argv.index("--")+1]).resolve()
OUT.mkdir(parents=True, exist_ok=True)
ROOT = Path(__file__).resolve().parent
SOURCE = Path(bpy.data.filepath).resolve()
def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

source_hash = "c81297c6ca67ca9fcee7a640119314aef2f9ea97fd5ef151401a685fce69d071"
assert SOURCE.name == "TMB_IMPERIAL_NATIVE_MASTERPLAN.blend"
assert sha(SOURCE) == source_hash, "not exact CI267 Blender bytes"
manifest_path = SOURCE.with_name("native_plan_receipt.json")
assert sha(manifest_path) == "16c51f4e28dec530671ed36aeecfc56959e1cb4d9cce49109ffea6cf5939e939"
original = json.loads(manifest_path.read_text())
assert original["rendered"] and original["grid"] == [184,160]
assert original["hashes"][SOURCE.name] == source_hash
scene = bpy.context.scene
assert scene.camera.name == "NORTH_UP_PLAN"
arch = []
for name, record in original["compounds"].items():
    col = bpy.data.collections["CI265_guidance" if name == "guidance" else "CI261_"+name]
    members = [o for o in col.objects if o.type == "MESH"]
    assert len(members) == record["mesh_count"], name
    assert record["scale"] == 1
    arch.extend(members)
assert len(arch) == 11631+325
scenery = bpy.data.collections["APPROVED_SCENERY_INSTANCES"]
assert len(scenery.objects) == 254

# Fingerprint object transforms, render visibility, material assignments and mesh
# cardinalities. Camera-only setup must not change any non-camera object.
def inventory():
    data = []
    for o in sorted(scene.objects, key=lambda x: x.name):
        if o.type == "CAMERA":
            continue
        data.append([o.name,o.type,[list(row) for row in o.matrix_world],
            o.hide_render,[m.name if m else None for m in getattr(o.data,"materials",[])],
            [len(o.data.vertices),len(o.data.polygons)] if o.type=="MESH" else None,
            o.instance_collection.name if o.instance_collection else None])
    return hashlib.sha256(json.dumps(data,ensure_ascii=False,separators=(",",":")).encode()).hexdigest()
bpy.context.view_layer.update()
before = inventory()
cam = scene.camera
el = math.asin(13/25)
direction = Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
cam.rotation_euler = (-direction).to_track_quat("-Z","Y").to_euler()
quat = cam.rotation_euler.to_quaternion()
right = quat @ Vector((1,0,0))
up = quat @ Vector((0,1,0))
# Use evaluated scene and collection-instance bounding boxes, not approximated lots.
dg = bpy.context.evaluated_depsgraph_get()
mins = [float("inf")]*3
maxs = [-float("inf")]*3
count = 0
for instance in dg.object_instances:
    o = instance.object
    if o.type != "MESH" or o.hide_render:
        continue
    for v in o.bound_box:
        p = instance.matrix_world @ Vector(v)
        coords = [p.dot(right),p.dot(up),p.dot(direction)]
        for i,x in enumerate(coords):
            mins[i]=min(mins[i],x)
            maxs[i]=max(maxs[i],x)
    count += 1
assert count >= len(arch)
width,height = 4608,2688
scene.render.resolution_x=width
scene.render.resolution_y=height
scene.render.resolution_percentage=100
aspect=width/height
mid=[(a+b)/2 for a,b in zip(mins,maxs)]
target = right*mid[0]+up*mid[1]+direction*mid[2]
cam.location = target+direction*400
cam.data.type="ORTHO"
cam.data.ortho_scale = max((maxs[0]-mins[0])/.92, (maxs[1]-mins[1])*aspect/.90)
cam.data.clip_end=1000
bpy.context.view_layer.update()
assert inventory() == before, "camera setup changed non-camera objects"
def px(v):
    p=world_to_camera_view(scene,cam,Vector(v))
    return Vector((p.x*width,(1-p.y)*height))
p0=px((0,0,0))
a=px((1,0,0))-p0
b=px((0,-1,0))-p0
assert a.x>0 and b.x<0
assert abs(a.y/a.x-13/25)<.0001 and abs(b.y/b.x+13/25)<.0001, (a[:],b[:])
assert scene.render.engine=="CYCLES"
# The saved editable CI267 .blend is PRE sanitation. Execute the exact original
# sanitizer on the same 11,956 architecture meshes in memory only, as CI267 did.
factory=ROOT/"factory.py"
raw=factory.read_bytes()
assert hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()=="9ce46f58daa4f89950585c97538e6d48e501e04c"
node=next(n for n in ast.parse(raw).body if isinstance(n,ast.FunctionDef) and n.name=="sanitize_render_geometry")
exec(compile(ast.Module(body=[node],type_ignores=[]),str(factory),"exec"),globals())
transforms={o.name:tuple(tuple(r) for r in o.matrix_world) for o in arch}
sanitize_render_geometry(arch)
assert all(tuple(tuple(r) for r in o.matrix_world)==transforms[o.name] for o in arch)
assert sha(SOURCE)==source_hash

png=OUT/"TMB_IMPERIAL_CI267_ISOMETRIC.png"
scene.render.filepath=str(png)
receipt={
    "status":"EXACT_CI267_CAMERA_ONLY_REVIEW",
    "source_run_id":47746271840,
    "source_artifact_id":16027784396,
    "source_commit":"87e1612aa31574a656bcba59d562e2e425ec36a4",
    "source_blend_sha256":source_hash,
    "source_receipt_sha256":sha(manifest_path),
    "non_camera_inventory_sha256_before_after_camera_setup":before,
    "ci261_meshes":11631,"guidance_meshes":325,"scenery_instances":254,
    "evaluated_mesh_instances":count,"grid":original["grid"],
    "projection":[list(a),list(b)],"camera_elevation_degrees":math.degrees(el),
    "camera_location":list(cam.location),"camera_rotation":list(cam.rotation_euler),
    "orthographic_scale":cam.data.ortho_scale,"render_size":[width,height],
    "render_engine":scene.render.engine,"samples":scene.cycles.samples,
    "blender":bpy.app.version_string,"source_blend_unchanged":True,
    "sanitation":"Identical pinned CI267 transient architecture sanitizer; no persistent mesh edits.",
    "limits":"Camera and output framing only. No redesigned scene, ImageGen, new material, runtime, or Save. Not final art acceptance.",
    "rendered":False}
(OUT/"isometric_receipt.json").write_text(json.dumps(receipt,indent=2)+"\n")
bpy.ops.render.render(write_still=True)
assert png.is_file() and png.stat().st_size>0
assert sha(SOURCE)==source_hash
receipt["rendered"]=True
receipt["image_sha256"]=sha(png)
(OUT/"isometric_receipt.json").write_text(json.dumps(receipt,indent=2)+"\n")
print("EXACT_CI267_ISOMETRIC_COMPLETE",json.dumps(receipt),flush=True)
