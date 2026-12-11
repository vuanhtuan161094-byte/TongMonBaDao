#!/usr/bin/env python3
"""V9 source transfer and Blender visual gate, NOT runtime activation."""
import hashlib,json,math,sys,struct
from pathlib import Path
import bpy
# CI375: Debian/Ubuntu Blender glTF importer needs the system NumPy package.
# Fail before any costly render if the dependency is missing.
import numpy
from mathutils import Vector,Matrix
from bpy_extras.object_utils import world_to_camera_view

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def load(p):
    return json.loads(Path(p).read_text())
args=sys.argv[sys.argv.index("--")+1:]
packet,complete,out=map(Path,args)
out.mkdir(parents=True,exist_ok=True)
model=packet/"Huyen_Ngoc_Linh_Vien_V9.glb"
layout=load(packet/"layout.json")
replace=load(packet/"source_replacement_members.json")
receipt=load(packet/"receipt.json")
source=Path(bpy.data.filepath)
assert sha(source)==replace["source_blend_sha256"]=="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
assert sha(model)==receipt["model_sha256"]=="a53828f6fc805d843de216502fb2e50dbcc3e0b4920f62b5bc9f9a0c549433bc"
assert sha(complete)=="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
manifest=load(complete)
old=manifest["groups"]["common_agroforestry"]
excluded=set(replace["exclude_from_common_agroforestry"])
preserve=set(replace["preserve_shared_crossing"])
primary=set(replace["replace_primary_feature"])
members=set(old["members"])
assert len(members)==682 and len(excluded)==247 and excluded<=members
assert len(preserve)==2 and preserve<=members-excluded
assert primary==set(manifest["reused_features"]["spirit_field"]["members"]) and len(primary)==16
remaining=members-excluded
assert len(remaining)==435
assert all(bpy.data.objects.get(n) is not None for n in members|primary)
scene=bpy.context.scene
oldcam=scene.camera
rot=oldcam.rotation_euler.to_matrix()
cam=bpy.data.objects.new("FIELD_V9_CAMERA",bpy.data.cameras.new("FIELD_V9_CAMERA"))
scene.collection.objects.link(cam)
cam.data.type="ORTHO"
cam.data.clip_end=1000
scene.camera=cam
scene.render.engine="CYCLES"
scene.cycles.device="CPU"
scene.cycles.samples=16
scene.cycles.use_denoising=True
scene.cycles.max_bounces=4
scene.cycles.transparent_max_bounces=24
scene.render.threads_mode="FIXED"
scene.render.threads=4
scene.render.film_transparent=True
scene.render.image_settings.file_format="PNG"
scene.render.image_settings.color_mode="RGBA"
scene.render.resolution_percentage=100
ppu=25*math.sqrt(2)
original=list(scene.objects)
saved={o.name:o.hide_render for o in original}
results={"status":"BLENDER_SOURCE_GATE_ONLY","source_blend_sha256":sha(source),
         "model_sha256":sha(model),"original_complete_manifest_sha256":sha(complete),
         "excluded_common":sorted(excluded),"excluded_primary":sorted(primary),
         "preserved_shared":sorted(preserve),"runtime":"HOLD","renders":{}}
def dump():
    (out/"field_v9_blender_receipt.json").write_text(json.dumps(results,indent=2))
def set_camera(rotation,n,cx,cy):
    cam.rotation_euler=rotation.to_euler()
    right=rotation@Vector((1,0,0));up=rotation@Vector((0,1,0));toward=rotation@Vector((0,0,1))
    scene.render.resolution_x=n;scene.render.resolution_y=n
    cam.data.ortho_scale=n/ppu
    cam.location=right*cx+up*cy+toward*200
    bpy.context.view_layer.update()
def px(v):
    q=world_to_camera_view(scene,cam,Vector(v))
    return [q.x*scene.render.resolution_x,(1-q.y)*scene.render.resolution_y]
def native_assert():
    zero=px((0,0,0));ax=px((1,0,0));ay=px((0,-1,0))
    assert abs(ax[0]-zero[0]-25)<.04 and abs(ax[1]-zero[1]-13)<.04
    assert abs(ay[0]-zero[0]+25)<.04 and abs(ay[1]-zero[1]-13)<.04
def render(name):
    path=out/(name+".png")
    scene.render.filepath=str(path)
    bpy.ops.render.render(write_still=True)
    assert path.stat().st_size>1000
    results["renders"][name]={"file":path.name,"sha256":sha(path),
                              "size":[scene.render.resolution_x,scene.render.resolution_y],
                              "world_zero_px":px((0,0,0))}
    dump()
# Preserve exactly the old group rectangle, not a painted-over residual.
for o in original:
    if o.type not in {"CAMERA","LIGHT"}:
        o.hide_render=saved[o.name] or o.name not in remaining
n=old["size"][0];zx,zy=old["world_zero_px"]
assert old["size"]==[n,n]
set_camera(rot,n,(n/2-zx)/ppu,(zy-n/2)/ppu)
native_assert()
assert max(abs(a-b) for a,b in zip(px((0,0,0)),[zx,zy]))<.04
render("common_agroforestry_residual")
# Import the verified original V9 GLB; use exact native coordinate mapping.
for o in original:
    if o.type not in {"LIGHT","CAMERA"}:
        o.hide_render=True
before=set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=str(model))
new=[o for o in bpy.data.objects if o not in before]
mesh={o.name:o for o in new if o.type=="MESH"}
raw=model.read_bytes();size=struct.unpack_from("<I",raw,12)[0]
gltf=json.loads(raw[20:20+size])
expected={n["name"] for n in gltf["nodes"] if "mesh" in n}
assert set(mesh)==expected and len(mesh)==receipt["reopened_nodes"],(len(mesh),len(expected),sorted(expected-set(mesh))[:10])
bpy.context.view_layer.update()
shift=Matrix.Translation(Vector((16.5,-124,.395)))
matrices={k:shift@o.matrix_world.copy() for k,o in mesh.items()}
for o in mesh.values():
    o.parent=None
for k,o in mesh.items():
    o.matrix_world=matrices[k]
bpy.context.view_layer.update()
base=mesh["BASE_V9"]
base.hide_render=True
crops={k for k in mesh if k.startswith("plot_") and "_crop_" in k}
for i in range(1,9):
    assert sum(k.startswith("plot_%d_crop_"%i) for k in crops)==receipt["independent_plot_counts"][i-1]
anchors=layout["interior"]["anchors"]
assert len(anchors)==20 and sum(v["type"]=="actual" for v in anchors.values())==4
# Organic sprite planes are reoriented by the actual view; fixed architecture is not rotated.
organic=crops|{k for k in mesh if k.startswith(("SCENERY_","FLOWER_"))}
pivots={}
for k in organic:
    pts=[matrices[k]@v.co for v in mesh[k].data.vertices]
    zlo=min(v.z for v in pts);zhi=max(v.z for v in pts)
    low=[v for v in pts if abs(v.z-zlo)<1e-4]
    high=[v for v in pts if abs(v.z-zhi)<1e-4]
    bottom=sum(low,Vector((0,0,0)))/len(low)
    top=sum(high,Vector((0,0,0)))/len(high)
    pivots[k]=bottom.lerp(top,.09 if k in crops and not k.startswith("plot_8_") else .08)
for i,label in enumerate("ABCD"):
    turn=Matrix.Rotation(-i*math.pi/2,4,"Z")
    viewrot=(turn.to_3x3()@rot)
    for k,o in mesh.items():
        o.matrix_world=(Matrix.Translation(pivots[k])@turn@Matrix.Translation(-pivots[k])@matrices[k]) if k in organic else matrices[k]
    bpy.context.view_layer.update()
    right=viewrot@Vector((1,0,0));up=viewrot@Vector((0,1,0))
    pts=[o.matrix_world@Vector(v) for k,o in mesh.items() if k!="BASE_V9" for v in o.bound_box]
    xx=[v.dot(right) for v in pts]; yy=[v.dot(up) for v in pts]
    n=max(128,math.ceil((max(max(xx)-min(xx),max(yy)-min(yy))*ppu+80)/64)*64)
    assert n<=4096
    set_camera(viewrot,n,(min(xx)+max(xx))/2,(min(yy)+max(yy))/2)
    if label=="A":native_assert()
    assert all(2<=q[0]<=n-2 and 2<=q[1]<=n-2 for q in map(px,pts))
    hide=set(layout["interior"]["open_hide_meshes_by_view"][label])
    assert hide<=set(mesh)
    for state in ("closed","open"):
        for k,o in mesh.items():
            o.hide_render=k=="BASE_V9" or (state=="open" and k in hide)
        render("V9_"+label+"_"+state)
    if label=="A":
        # Empty geometry is independent of illustrative crops, for later live binding.
        for state in ("closed","open"):
            for k,o in mesh.items():
                o.hide_render=k=="BASE_V9" or k in crops or (state=="open" and k in hide)
            render("V9_A_empty_"+state)
results["complete"]=True
results["anchor_count"]=len(anchors)
results["plot_count"]=len(layout["plots"])
results["source_unchanged"]=sha(source)==replace["source_blend_sha256"]
assert results["source_unchanged"]
dump()
print("FIELD_V9_BLENDER_SOURCE_GATE_COMPLETE; runtime remains HOLD",flush=True)
