"""One static alpha render from exact Dasheng R3 master. No animation, lookdev or rig edit."""
import bpy, pathlib, sys, hashlib, json
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
import numpy as np
src,out=map(pathlib.Path,sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.file_digest(p.open("rb"),"sha256").hexdigest()
receipt={"scope":"private static in-game candidate; no animation or release clearance","master_artifact":17825208798,"master_sha256":sha(src),"status":"STARTED","native_motion":False}
def save(): (out/"receipt.json").write_text(json.dumps(receipt,indent=2))
save()
assert receipt["master_sha256"]=="0c0398335529f359f9a9ff11ae9c03b5de667723a836491f1300eedd30881c2f"
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False)
s=bpy.context.scene
parts=[o for o in s.objects if o.type=="MESH" and not o.hide_render and any(m.type=="ARMATURE" for m in o.modifiers)]
assert len(parts)==4
bones=sorted(len(next(m.object for m in o.modifiers if m.type=="ARMATURE").data.bones) for o in parts)
assert bones==[61,66,193,321],bones
assert s.camera and s.camera.data.type=="ORTHO"
# Preserve the packed R3 camera, light and material. Only use transparent film,
# smaller review resolution and bounded Cycles sampling for one static sprite.
s.render.engine="CYCLES";s.cycles.samples=8;s.cycles.use_denoising=True
s.render.film_transparent=True
s.render.resolution_x=800;s.render.resolution_y=450;s.render.resolution_percentage=100
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGBA"
s.render.filepath=str(out/"dasheng_raw.png")
bpy.context.view_layer.update()
points=[]
for o in parts:
 ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
 arr=np.empty(3*len(ev.data.vertices),np.float32);ev.data.vertices.foreach_get("co",arr)
 M=np.array(ev.matrix_world);points.append(arr.reshape(-1,3)@M[:3,:3].T+M[:3,3])
pts=np.concatenate(points);lo=pts.min(0);hi=pts.max(0)
feet=pts[pts[:,2]<=lo[2]+(hi[2]-lo[2])*.025]
foot=Vector((float(np.median(feet[:,0])),float(np.median(feet[:,1])),float(lo[2])))
v=world_to_camera_view(s,s.camera,foot)
receipt["foot_pixel"]=[float(v.x*800),float((1-v.y)*450)]
receipt["bones"]=bones;receipt["blender"]=bpy.app.version_string;save()
bpy.ops.render.render(write_still=True)
receipt["raw_png_sha256"]=sha(out/"dasheng_raw.png");receipt["status"]="STATIC_ALPHA_RENDERED";save()
