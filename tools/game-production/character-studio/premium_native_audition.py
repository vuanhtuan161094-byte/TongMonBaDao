"""Offline native character audition. Existing Character Studio only.
No rig creation, retarget, generated geometry, or gameplay changes.
Run in Blender: blender -b -t 4 -P this.py -- C01 OUT
"""
import bpy, sys, pathlib, urllib.request, hashlib, struct, json, math, subprocess
from mathutils import Vector
from copy import deepcopy

PIN = "2ee53e24537dd6b5d9ca4cc8d68a55e694e4ad33"
BASE = "https://raw.githubusercontent.com/495696116/slash-the-abyss/" + PIN + "/"
HASHES = {
 "C01":"088b84f26a5e2670a5fc2ae1dcc95480e88848c6",
 "C02":"573caa86f96e1a8b4dc969873889de8896e6253a",
 "C03":"bd99c5bb2455c137cc09d64c484af3edb66e5f4f",
 "C04":"e6c704165cfbb4ceebacc934a0f7de5eb12a25b0",
 "C05":"8277b73bacd724a1329094fe9435fadc333dded6",
 "C06":"02e587be70da625b443b9adb39da00b3ddffc7e5",
}
PACKS = {
 "C01":[("public/assets/v2/mocap/C01/C01-v8-mocap.glb","7878e1bdc589ede8c0cf134b2927f48881a47279")],
 "C02":[("public/assets/v2/mocap/C02/C02_mocap_pack.glb","23e4c8789a977ebcbb7a17b1c3b1853de979f25e"),("public/assets/models/C02-run.glb","c90d2c5d46c499a9b15b0d92aabeae48d7159c72")],
 "C03":[("public/assets/v2/mocap/C03/C03_mocap_pack.glb","544acc71bfda8222d4f4be75f58df1f3f52bf537"),("public/assets/models/C03-run.glb","eece6900b37834365603dec5dad9b8bdf729288c")],
}
actor, dst = sys.argv[sys.argv.index("--")+1:]
out = pathlib.Path(dst).resolve(); out.mkdir(parents=True, exist_ok=True)
tmp = out.parent / ("tmp-"+actor); tmp.mkdir(exist_ok=True)
receipt={"actor":actor,"source_commit":PIN,"source_files":[],"clips":{},"rejected_packs":[],"status":"INTAKE","weapon":"not attached in this isolated body-motion audition","rights":"review only, no release clearance","native_no_retarget":True}
def save():
 (out/"receipt.json").write_text(json.dumps(receipt,indent=2))
def load(p,sha):
 with urllib.request.urlopen(BASE+p,timeout=90) as r: raw=r.read()
 assert hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()==sha,p
 assert raw[:4]==b"glTF" and struct.unpack_from("<I",raw,4)[0]==2
 n=struct.unpack_from("<I",raw,12)[0]
 j=json.loads(raw[20:20+n]); bn,bt=struct.unpack_from("<II",raw,20+n)
 assert bt==0x004e4942
 receipt["source_files"].append({"path":p,"sha256":hashlib.sha256(raw).hexdigest(),"blob":sha})
 return j,bytearray(raw[28+n:28+n+bn])
def parents(j):
 return {c:i for i,n in enumerate(j["nodes"]) for c in n.get("children",[])}
def merge(j,b,p,pb,label):
 # Only append original channels mapped to the identical authored rig.
 names={}
 for i,n in enumerate(j["nodes"]):
  if n.get("name"): names.setdefault(n["name"],[]).append(i)
 pp=parents(p); jp=parents(j); mapping={}
 used={c["target"]["node"] for a in p.get("animations",[]) for c in a["channels"]}
 for i in used:
  n=p["nodes"][i]; key=n.get("name")
  assert key in names and len(names[key])==1,("ambiguous node",key)
  k=names[key][0]; dst=j["nodes"][k]; mapping[i]=k
  pn=p["nodes"][pp[i]].get("name") if i in pp else None
  dn=j["nodes"][jp[k]].get("name") if k in jp else None
  assert pn==dn,("hierarchy",key,pn,dn)
  for field,default,tol in [("translation",[0,0,0],0.03),("rotation",[0,0,0,1],0.003),("scale",[1,1,1],0.003)]:
   x=n.get(field,default);y=dst.get(field,default)
   err=max(abs(a-c) for a,c in zip(x,y))
   if field=="rotation": err=min(err,max(abs(a+c) for a,c in zip(x,y)))
   assert err<tol,("rest mismatch",key,field,err)
 off=len(b); assert off%4==0
 vi=len(j["bufferViews"]); ai=len(j["accessors"])
 for v in p["bufferViews"]:
  w=deepcopy(v); assert w["buffer"]==0; w["byteOffset"]=w.get("byteOffset",0)+off; j["bufferViews"].append(w)
 for a in p["accessors"]:
  w=deepcopy(a); assert "sparse" not in w
  if "bufferView" in w:w["bufferView"]+=vi
  j["accessors"].append(w)
 for a in p["animations"]:
  w=deepcopy(a)
  if label=="run": w["name"]="native_run_"+w.get("name","clip")
  for s in w["samplers"]:s["input"]+=ai;s["output"]+=ai
  for c in w["channels"]:c["target"]["node"]=mapping[c["target"]["node"]]
  j.setdefault("animations",[]).append(w)
 b.extend(pb)
 j["buffers"][0]["byteLength"]=len(b)
def write_glb(j,b,path):
 j["buffers"][0]["byteLength"]=len(b)
 s=json.dumps(j,separators=(",",":")).encode();s+=b" "*((-len(s))%4)
 b+=b"\0"*((-len(b))%4)
 path.write_bytes(struct.pack("<4sII",b"glTF",2,28+len(s)+len(b))+struct.pack("<II",len(s),0x4e4f534a)+s+struct.pack("<II",len(b),0x004e4942)+b)
j,b=load("public/assets/models/"+actor+".glb",HASHES[actor])
receipt["mesh_count"]=len(j["meshes"]); receipt["joint_count"]=len(j["skins"][0]["joints"])
receipt["image_count"]=len(j["images"])
assert receipt["joint_count"]==24 and all("JOINTS_0" in p["attributes"] and "WEIGHTS_0" in p["attributes"] for m in j["meshes"] for p in m["primitives"])
for p,sha in PACKS.get(actor,[]):
 try:
  pj,pb=load(p,sha); copy=deepcopy(j); bb=bytearray(b);merge(copy,bb,pj,pb,"run" if "-run.glb" in p else "pack");j,b=copy,bb
 except Exception as e: receipt["rejected_packs"].append({"path":p,"error":str(e)})
# WebP conversion retains source pixels and makes Blender glTF import portable.
# Use ffmpeg rather than alter mesh/material topology.
for ti,t in enumerate(j.get("textures",[])):
 ext=t.get("extensions",{}).pop("EXT_texture_webp",None)
 if not ext:continue
 idx=ext["source"];t["source"]=idx; im=j["images"][idx]
 if im.get("mimeType")!="image/webp":continue
 view=j["bufferViews"][im["bufferView"]];o=view.get("byteOffset",0)
 src=tmp/("texture"+str(idx)+".webp"); png=src.with_suffix(".png")
 src.write_bytes(b[o:o+view["byteLength"]])
 subprocess.run(["ffmpeg","-y","-v","error","-i",str(src),"-frames:v","1",str(png)],check=True)
 data=png.read_bytes();b+=b"\0"*((-len(b))%4)
 im["bufferView"]=len(j["bufferViews"]);im["mimeType"]="image/png"
 j["bufferViews"].append({"buffer":0,"byteOffset":len(b),"byteLength":len(data)})
 b.extend(data);b+=b"\0"*((-len(b))%4)
for k in ("extensionsUsed","extensionsRequired"):
 if k in j:j[k]=[x for x in j[k] if x!="EXT_texture_webp"]
glb=tmp/"source.glb";write_glb(j,b,glb);save()
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene;s.render.fps=60
bpy.ops.import_scene.gltf(filepath=str(glb))
arms=[o for o in s.objects if o.type=="ARMATURE"]; meshes=[o for o in s.objects if o.type=="MESH"]
assert len(arms)==1 and meshes
arm=arms[0]; assert len(arm.data.bones)>=24
assert any(o.vertex_groups and any(m.type=="ARMATURE" for m in o.modifiers) for o in meshes)
ad=arm.animation_data_create()
for tr in ad.nla_tracks:tr.mute=True
actions=list(bpy.data.actions)
receipt["imported_actions"]=[a.name for a in actions];receipt["blender"]=bpy.app.version_string
def choose(patterns):
 for p in patterns:
  for a in actions:
   if p.lower() in a.name.lower():return a
 return None
selection={"guard":choose(["Combat_Stance"]),"run":choose(["Lean_Forward_Sprint_inplace","run_fast_2_inplace","native_run_"]),"strike":choose(["Right_Hand_Sword_Slash","Charged_Slash","Double_Combo_Attack","Thrust_Slash","Attack"])}
if actor=="C03" and selection["strike"]:receipt["strike_note"]="native Attack, weapon type unverified"
if not any(selection.values()): selection["unclassified_native"]=actions[0] if actions else None
def assign(a):
 ad.action=a
 if hasattr(ad,"action_slot") and hasattr(a,"slots") and len(a.slots):
  sl=next((sl for sl in a.slots if sl.target_id_type=="OBJECT"),a.slots[0]);ad.action_slot=sl
def points():
 bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get()
 vs=[]
 for o in meshes:
  ev=o.evaluated_get(dg); vs.extend(ev.matrix_world@Vector(v) for v in ev.bound_box)
 return vs
# Frame all native poses using sampled world bounds, no model transformation.
samples=[]
for key,a in selection.items():
 if not a:continue
 assign(a)
 start,end=map(float,a.frame_range)
 for f in range(13):
  t=start+(end-start)*f/12;s.frame_set(int(t),subframe=t-int(t));samples+=points()
if not samples:samples=points()
lo=Vector([min(v[i] for v in samples) for i in range(3)]);hi=Vector([max(v[i] for v in samples) for i in range(3)])
center=(lo+hi)/2;h=hi.z-lo.z
assert h>1e-5
s.render.resolution_x=1280;s.render.resolution_y=720;s.render.resolution_percentage=100
# EEVEE on the runner under Xvfb/Mesa. No invented character shading.
try:s.render.engine="BLENDER_EEVEE_NEXT"
except:s.render.engine="BLENDER_EEVEE"
if hasattr(s,"eevee") and hasattr(s.eevee,"taa_render_samples"):s.eevee.taa_render_samples=8
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB"
s.world=bpy.data.worlds.new("Audition neutral");s.world.use_nodes=True
bg=s.world.node_tree.nodes.get("Background");bg.inputs[0].default_value=(.19,.22,.27,1);bg.inputs[1].default_value=.45
def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
camd=bpy.data.cameras.new("Audition");cam=bpy.data.objects.new("Audition",camd);s.collection.objects.link(cam);s.camera=cam
camd.type="ORTHO";camd.clip_end=max(100,h*20);camd.clip_start=max(.0001,h*.0001)
def camera(deg):
 az=math.radians(deg);cam.location=center+Vector((math.sin(az),-math.cos(az),.15))*h*3;aim(cam,center)
 q=cam.rotation_euler.to_matrix();right=q@Vector((1,0,0));up=q@Vector((0,1,0))
 xs=[v.dot(right) for v in samples];ys=[v.dot(up) for v in samples]
 cam.location+=right*((min(xs)+max(xs))/2-cam.location.dot(right))+up*((min(ys)+max(ys))/2-cam.location.dot(up))
 camd.ortho_scale=1.18*max(max(xs)-min(xs),(max(ys)-min(ys))*1280/720)
for name,xyz,energy in [("Key",(-1,-1.8,1.8),650),("Fill",(1,-.6,.7),250),("Rim",(.2,1.5,1.4),450)]:
 d=bpy.data.lights.new(name,"AREA");o=bpy.data.objects.new(name,d);s.collection.objects.link(o)
 o.location=center+Vector(xyz)*h;aim(o,center);d.energy=energy*(h/1.75)**2;d.size=h*.9
camera(25)
for key,a in selection.items():
 if a is None:receipt["clips"][key]={"status":"SOURCE_MISSING"};continue
 assign(a);start,end=map(float,a.frame_range)
 s.frame_set(math.ceil(start));s.render.filepath=str(out/(key+".png"));bpy.ops.render.render(write_still=True)
 # Preserve frame rate and source duration; cap only long previews, not playback speed.
 s.frame_start=math.ceil(start);s.frame_end=min(math.floor(end),s.frame_start+179)
 if s.frame_end<s.frame_start:s.frame_end=s.frame_start
 frames=tmp/key;frames.mkdir(exist_ok=True);s.render.filepath=str(frames/"frame_")
 bpy.ops.render.render(animation=True)
 target=out/(key+".mp4")
 subprocess.run(["ffmpeg","-y","-v","error","-framerate","60","-start_number",str(s.frame_start),"-i",str(frames/"frame_%04d.png"),"-c:v","libx264","-crf","18","-pix_fmt","yuv420p","-movflags","+faststart",str(target)],check=True)
 subprocess.run(["ffmpeg","-v","error","-i",str(target),"-f","null","-"],check=True)
 receipt["clips"][key]={"status":"RENDERED_PENDING_VISUAL","source_action":a.name,"frames":s.frame_end-s.frame_start+1,"fps":60,"source_frame_range":[start,end]}
 save()
a=selection.get("guard") or next((x for x in selection.values() if x),None)
if a:assign(a);s.frame_set(math.ceil(a.frame_range[0]))
for key,angle in [("front",25),("side",90)]:
 camera(angle);s.render.filepath=str(out/(key+".png"));bpy.ops.render.render(write_still=True)
receipt["status"]="RENDERED_PENDING_VISUAL";save()
