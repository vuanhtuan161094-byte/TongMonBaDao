"""Read-only Blender bake of owner-approved A/B/C; never save modified .blend."""
import bpy,sys,math,json,hashlib,shutil
from pathlib import Path
tag,source,out=sys.argv[sys.argv.index("--")+1:]
source,out=Path(source).resolve(),Path(out).resolve();out.mkdir(parents=True,exist_ok=True)
pins={
"A":("2ac01919731c49c7de63976b3f1326a82db0ec65835a6aab99ba33c33ca17fa3","d54d70e95ccf28fdcc2993b163b86f7887537eb5545a054fbe837e10d0bdfee3"),
"B":("ef2925d05bd0c3b23164714c098b3058744ea5ec9a246e3f9301082c0cc22d1d","9baaef062a03d3ce824ab8f774fe4c2dffd535650fdb212fced89336ec46bb3b"),
"C":("ecde67eb077d0d29ddba8e8724e937bb645bd90be4b3f09009a54ef230a906d6","7a932447ac7f344a56625b8743ffcf4c4d3d91bd38640ea57e4f7382634e1cd4")}
def sha(p):
    with open(p,"rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
blend=source/f"GOLDEN_{tag}.blend";png=source/f"GOLDEN_{tag}.png"
r=json.loads((source/"receipt.json").read_text())
assert r["candidate"]==tag and r["art_only"] and not r["physical_activation"]
assert (sha(blend),sha(png))==pins[tag]
assert r["files"][blend.name]==pins[tag][0] and r["files"][png.name]==pins[tag][1]
shutil.copyfile(png,out/"approved_master.png")
bpy.ops.wm.open_mainfile(filepath=str(blend))
s=bpy.context.scene;cam=s.camera
camera={"location":list(cam.location),"rotation":list(cam.rotation_euler),"ortho_scale":cam.data.ortho_scale}
assert camera==r["camera"] and cam.data.type=="ORTHO"
assert (s.render.resolution_x,s.render.resolution_y,s.render.resolution_percentage)==(1280,720,100)
ground=bpy.data.objects[f"GOLDEN {tag} continuous landscape"]
water=bpy.data.objects.get("GOLDEN B shallow curved river") if tag=="B" else None
surface={ground}
if tag=="B":assert water;surface.add(water)
# Object pass is diagnostic categorization; depth difference is authoritative for visible occlusion.
for o in bpy.data.objects:
    o.pass_index=5
    if o.name.startswith(("GOLDEN AG03","AG03_","GOLDEN fern_","GOLDEN weed_","GOLDEN shrub_")):o.pass_index=3
    elif o.name.startswith("AG05_"):o.pass_index=4
for c in bpy.data.collections:
    index=3 if c.name.startswith("AG03_") else (4 if c.name.startswith("AG05_") else 0)
    if index:
        for o in c.all_objects:o.pass_index=index
ground.pass_index=1
if water:water.pass_index=2
for layer in s.view_layers:
    layer.use_pass_z=True;layer.use_pass_object_index=True
# Preserve original renderer, camera, color and scene. Lower samples are only for derived passes.
s.cycles.device="CPU";s.cycles.samples=12;s.render.threads_mode="FIXED";s.render.threads=4
fmt=s.render.image_settings
# Blender 5 partitions formats by media_type; legacy interleaved EXR is needed by InputFile.
if hasattr(fmt,"media_type"):fmt.media_type="MULTI_LAYER_IMAGE"
fmt.file_format="OPEN_EXR_MULTILAYER"
if hasattr(fmt,"use_exr_interleave"):fmt.use_exr_interleave=True
fmt.color_depth="32";fmt.exr_codec="ZIP"
s.render.filepath=str(out/"full_depth.exr");bpy.ops.render.render(write_still=True)
# Surface-only diagnostic render: remove props from visibility, not from the source file.
# Approved RGB retains all original contact/cast shadows and indirect light.
for o in s.objects:
    if o.type not in ("CAMERA","LIGHT") and o not in surface:o.hide_render=True
bpy.context.view_layer.update()
s.render.filepath=str(out/"surface_depth.exr");bpy.ops.render.render(write_still=True)
if hasattr(fmt,"media_type"):fmt.media_type="IMAGE"
fmt.file_format="PNG";fmt.color_mode="RGB";fmt.color_depth="8"
bpy.data.images["Render Result"].save_render(str(out/"surface_only.png"),scene=s)
assert (sha(blend),sha(png))==pins[tag]
info={"candidate":tag,"art_only":True,"physical_activation":False,"owner_art_lock_commit":"209412c969ea5ddf46a491d80faef2071d81bea3","source_blend_sha256":pins[tag][0],"master_png_sha256":pins[tag][1],"camera":camera,"dimensions":[1280,720],"unit_per_pixel":cam.data.ortho_scale/1280,"elevation":math.asin(26/50),"blender":bpy.app.version_string,"passes":"full scene Z+IndexOB and surface-only Z+IndexOB; approved original RGB is never rerendered for display","render_samples_derived":12}
(out/"bake_receipt.json").write_text(json.dumps(info,indent=2))
print("GOLDEN_BAKE",json.dumps(info),flush=True)
