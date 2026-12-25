"""R3 controlled retarget pilot. Original meshes, bones, weights and lookdev remain untouched.
Only source-driven rotation deltas plus bounded pelvis translation. No native claim.
"""
import bpy, sys, json, re, math, hashlib, time
from pathlib import Path
import numpy as np
from mathutils import Matrix, Vector, Quaternion
from bpy_extras.object_utils import world_to_camera_view
sys.path.insert(0,str(Path(__file__).parent))
from blackmyth_native_recovery_r2 import chunks
src,motion,out=map(Path,sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
rp=out/"motion_receipt.json"
sha=lambda p:hashlib.file_digest(p.open("rb"),"sha256").hexdigest()
r={"status":"RETARGET_DIAGNOSTIC","native_motion":False,"source_fps":30,"sprite_fps":10,"master_sha256":sha(src),"scope":"private controlled transfer only","clips":{},"weapon_grip_verified":False,"cloth_physics_restored":False}
def save():rp.write_text(json.dumps(r,ensure_ascii=False,indent=2),encoding="utf8")
save()
assert r["master_sha256"]=="0c0398335529f359f9a9ff11ae9c03b5de667723a836491f1300eedd30881c2f"
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False)
s=bpy.context.scene
source=next(o for o in s.objects if o.type=="ARMATURE" and len(o.data.bones)==254)
parts=[o for o in s.objects if o.type=="MESH" and not o.hide_render and any(m.type=="ARMATURE" for m in o.modifiers)]
arms=[next(m.object for m in o.modifiers if m.type=="ARMATURE") for o in parts]
assert sorted(len(a.data.bones) for a in arms)==[61,66,193,321]
for a in arms:
 a.animation_data_clear()
 for pb in a.pose.bones:pb.matrix_basis.identity()
bpy.context.view_layer.update()
def sig():
 h=hashlib.sha256()
 for o,a in sorted(zip(parts,arms),key=lambda pair:pair[1].name):
  v=np.empty(len(o.data.vertices)*3,np.float32);o.data.vertices.foreach_get("co",v);h.update(v.tobytes())
  for x in o.data.vertices:
   for w in x.groups:h.update(("%d:%d:%.9g;"%(x.index,w.group,w.weight)).encode())
  for b in a.data.bones:h.update(b.name.encode());h.update(np.array(b.matrix_local,dtype=np.float32).tobytes())
  for uv in o.data.uv_layers:
   u=np.empty(len(uv.data)*2,np.float32);uv.data.foreach_get("uv",u);h.update(u.tobytes())
 return h.hexdigest()
before=sig();r["geometry_rig_uv_weight_before"]=before;save()
def verts(o):
 ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
 v=np.empty(len(ev.data.vertices)*3,np.float32);ev.data.vertices.foreach_get("co",v)
 m=np.array(ev.matrix_world);return v.reshape(-1,3)@m[:3,:3].T+m[:3,3]
restverts=[verts(o) for o in parts];allv=np.concatenate(restverts);lo=allv.min(0);hi=allv.max(0);height=float(hi[2]-lo[2]);assert height>0
edge_samples=[]
for o,v in zip(parts,restverts):
 ed=np.empty(len(o.data.edges)*2,np.int32);o.data.edges.foreach_get("vertices",ed);ed=ed.reshape(-1,2)
 ed=ed[::max(1,len(ed)//3500)]
 lens=np.linalg.norm(v[ed[:,0]]-v[ed[:,1]],axis=1);good=lens>height*.0005
 edge_samples.append((ed[good],lens[good]))
clips={"idle":("AS_Wukong_stand01",None),"walk":("AS_Wukong_V2_bwalk_fwd",60),"dash":("AS_Wukong_V2_dash",None),"attack":("AS_Wukong_V3_q1",None)}
receipts=json.loads((motion/"receipt.json").read_text(encoding="utf8"))
sr={x["clip"]:x for x in receipts["rows"] if x.get("actor")=="Wukong" and x.get("psa")}
first=motion/"Wukong"/(clips["idle"][0]+".psa")
ac=chunks(first.read_bytes())
raw=ac["BONENAMES"][2];assert ac["BONENAMES"][1]==254
import struct
bones=[struct.unpack_from("<64siii4f3f",raw,i) for i in range(0,len(raw),120)]
names=[x[0].split(b"\0")[0].decode() for x in bones];parents=[x[3] for x in bones]
assert set(names)==set(source.data.bones.keys())
index={n:i for i,n in enumerate(names)}
def fk(q,t):
 m=np.zeros((254,4,4));m[:,3,3]=1
 for i in range(254):
  x,y,z,w=q[i];qq=Quaternion((w,x,y,z))
  if i:qq.conjugate()
  m[i,:3,:3]=np.array(qq.to_matrix());m[i,:3,3]=t[i]
  if i:m[i]=m[parents[i]]@m[i]
 return m
bind=fk(np.array([x[4:8] for x in bones]),np.array([x[8:11] for x in bones]))
# Derive coordinate basis from all original default-rig rest joints, not suffix guesses.
A=bind[:,:3,3];B=np.array([source.matrix_world@source.data.bones[n].head_local for n in names])
a=A-A.mean(0);b=B-B.mean(0);U,S,Vt=np.linalg.svd(a.T@b);basis=Vt.T@U.T;units=float(S.sum()/(a*a).sum())
errs=np.linalg.norm((a@basis.T)*units-b,axis=1)
r["source_basis"]={"units":units,"det":float(np.linalg.det(basis)),"p95_world":float(np.quantile(errs,.95)),"target_height":height};save()
if np.quantile(errs,.95)>height*.015:
 r["status"]="BLOCKED_SOURCE_BASIS";save();sys.exit(0)
# Deliberately restricted semantic map. Extra apparel/face/control bones follow
# their original parent in reference-local space; no invented cloth tracks.
core=["root","pelvis","spine_01","spine_02","spine_03","neck_01","head"]
for side in ("l","r"):
 core += [x+"_"+side for x in ("clavicle","upperarm","lowerarm","hand","thigh","calf","foot","ball")]
 core += [finger+"_%02d_"%n+side for finger in ("thumb","index","middle","ring","pinky") for n in (1,2,3)]
core=[x for x in core if x in index]
maps=[];pair={}
for a in arms:
 mapping={}
 for k in core:
  found=[b for b in a.data.bones if b.name==k or re.fullmatch(re.escape(k)+r"\d+",b.name)]
  if len(found)==1:mapping[found[0].name]=k
 # Every mapped non-root joint must have a consistent mapped ancestor chain.
 rejected=[]
 for bn,k in list(mapping.items()):
  pb=a.data.bones[bn].parent
  while pb and pb.name not in mapping:pb=pb.parent
  if pb:
   j=index[k];anc=set()
   while j>0:j=parents[j];anc.add(names[j])
   if mapping[pb.name] not in anc:
    rejected.append((bn,k));mapping.pop(bn)
 maps.append(mapping)
 for bn,k in mapping.items():pair.setdefault(k,[]).append((a,bn))
 r.setdefault("mapping",[]).append({"armature":a.name,"bones":len(a.data.bones),"mapped":mapping,"rejected":rejected,"unmapped":len(a.data.bones)-len(mapping)})
save()
if not all("pelvis" in m.values() and "root" in m.values() for m in maps) or not all(k in pair for k in ["head","hand_l","hand_r","foot_l","foot_r","spine_03"]):
 r["status"]="BLOCKED_SEMANTIC_COVERAGE";save();sys.exit(0)
# Measure rest seam-joint distances across all overlapping part rigs.
seams=[]
for k,pairs in pair.items():
 for i,(a,n) in enumerate(pairs):
  for b,m in pairs[i+1:]:
   d=(a.matrix_world@a.data.bones[n].head_local-b.matrix_world@b.data.bones[m].head_local).length
   if d<height*.06:seams.append((k,a,n,b,m,d))
r["seam_joint_pairs"]=len(seams);save()
if len(seams)<6:r["status"]="BLOCKED_NO_SHARED_JOINT_EVIDENCE";save();sys.exit(0)
def pose(k):
 g=fk(k[:,3:7],k[:,:3])
 d=g[:,:3,:3]@np.transpose(bind[:,:3,:3],(0,2,1))
 d=basis@d@basis.T
 pi=index["pelvis"];ri=index["root"]
 displacement=(g[pi,:3,3]-g[ri,:3,3])-(bind[pi,:3,3]-bind[ri,:3,3])
 offset=Vector(basis@displacement*units)
 if offset.length>height*.35:raise ValueError("pelvis translation exceeds safe pilot bound")
 for a,mapping in zip(arms,maps):
  armq=a.matrix_world.to_quaternion();pm={}
  def walk(b):
   if b.name in pm:return pm[b.name]
   rest=b.matrix_local
   ref=walk(b.parent)@b.parent.matrix_local.inverted()@rest if b.parent else rest.copy()
   pb=a.pose.bones[b.name]
   mat=Matrix.Identity(4)
   if b.name in mapping:
    sem=mapping[b.name];j=index[sem]
    target=Matrix(d[j]).to_quaternion()@(a.matrix_world@rest).to_quaternion()
    local=ref.to_quaternion().inverted()@armq.inverted()@target
    mat=local.to_matrix().to_4x4()
    if sem=="pelvis":
     mat.translation=ref.to_3x3().inverted()@a.matrix_world.to_3x3().inverted()@offset
   pb.matrix_basis=mat;pm[b.name]=ref@mat
   return pm[b.name]
  for b in a.data.bones:walk(b)
 bpy.context.view_layer.update()
def evaluate():
 stats=[]
 for o,(ed,lens) in zip(parts,edge_samples):
  v=verts(o);assert np.isfinite(v).all()
  rat=np.linalg.norm(v[ed[:,0]]-v[ed[:,1]],axis=1)/lens
  stats.append({"part":o.name,"edge_p01":float(np.quantile(rat,.01)),"edge_p99":float(np.quantile(rat,.99))})
 gap=max(abs((a.matrix_world@a.pose.bones[n].head-b.matrix_world@b.pose.bones[m].head).length-d) for _,a,n,b,m,d in seams)
 return {"edge_ratios":stats,"seam_joint_delta_over_height":float(gap/height),"gate":gap/height<.045 and all(x["edge_p01"]>.40 and x["edge_p99"]<2.0 for x in stats)}
data={}
for key,(name,limit) in clips.items():
 p=motion/"Wukong"/(name+".psa");assert sha(p)==sr[name]["sha256"]
 c=chunks(p.read_bytes());assert c["BONENAMES"][2]==raw
 k=np.frombuffer(c["ANIMKEYS"][2],dtype="<f4").reshape(-1,254,8)
 end=len(k)-1 if limit is None else min(limit,len(k)-1)
 row={"source":name,"sha256":sha(p),"source_frames":len(k),"review_range":[0,end],"samples":[]}
 r["clips"][key]=row;save()
 try:
  for f in sorted(set([0,end//4,end//2,3*end//4,end])):
   pose(k[f]);ev=evaluate();ev["source_frame"]=f;row["samples"].append(ev);save()
  row["status"]="GEOMETRY_GATE_PASS_VISUAL_PENDING" if all(x["gate"] for x in row["samples"]) else "REWORK_DEFORMATION"
  if row["status"].startswith("GEOMETRY_GATE_PASS"):data[key]=(k,end)
 except Exception as ex:row.update(status="BLOCKED",error=repr(ex))
 save()
# Stop all animation bake if any of the required three groups violates the
# geometric/seam gate. Static boss-scale evidence is generated separately.
if not all(x in data for x in ("idle","walk","attack")):
 r["status"]="REWORK_MOTION_GATE";r["geometry_rig_uv_weight_after"]=sig();save();sys.exit(0)
assert before==sig()
# Candidate actions saved as separate editable recovery payload; do not overwrite R3.
for key,(k,end) in data.items():
 for a in arms:
  a.animation_data_create();a.animation_data.action=None
 for f in range(end+1):
  pose(k[f])
  for a in arms:
   for pb in a.pose.bones:
    pb.rotation_mode="QUATERNION"
    pb.keyframe_insert("rotation_quaternion",frame=f,group=pb.name)
    pb.keyframe_insert("location",frame=f,group=pb.name)
 for a in arms:
  act=a.animation_data.action
  if act:act.name="Dasheng_R3_"+key+"_"+a.name;act.use_fake_user=True
  a.animation_data.action=None
r["geometry_rig_uv_weight_after"]=sig();assert r["geometry_rig_uv_weight_after"]==before;save()
for a in arms:
 for pb in a.pose.bones:pb.matrix_basis.identity()
s.render.fps=30;s.render.fps_base=1
bpy.ops.wm.save_as_mainfile(filepath=str(out/"Dasheng_R3_transfer_candidate.blend"),compress=True)
r["candidate_blend_sha256"]=sha(out/"Dasheng_R3_transfer_candidate.blend");save()
# Same R3 materials/lights. Smaller transparent sprite capture, 10 actual cels/s;
# no frame-by-frame 720p beauty render. One fixed review camera, no new lookdev.
cam=s.camera;rot=cam.rotation_euler.to_matrix();right=rot@Vector((1,0,0));up=rot@Vector((0,1,0));forward=rot@Vector((0,0,1))
corners=allv;xx=corners@np.array(right);yy=corners@np.array(up);zz=corners@np.array(forward)
span=max(float(np.ptp(xx)),float(np.ptp(yy)))*1.55
cam.location=right*float((xx.min()+xx.max())/2)+up*float((yy.min()+yy.max())/2)+forward*float(zz.max()+span*3)
cam.data.ortho_scale=span
s.render.engine="CYCLES";s.cycles.samples=4;s.cycles.use_denoising=True
s.render.film_transparent=True;s.render.resolution_x=512;s.render.resolution_y=512;s.render.resolution_percentage=100
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGBA"
feet=allv[allv[:,2]<=lo[2]+height*.025];foot=Vector((float(np.median(feet[:,0])),float(np.median(feet[:,1])),float(lo[2])))
v=world_to_camera_view(s,cam,foot);anchor=[float(v.x*512),float((1-v.y)*512)]
manifest={"fps":10,"source_fps":30,"anchor":anchor,"base_pixel_height":float(np.ptp(yy)*512/span),"single_camera":True,"clips":{}}
started=time.monotonic()
for key,(k,end) in data.items():
 folder=out/"motion"/key;folder.mkdir(parents=True,exist_ok=True);files=[]
 for f in range(0,end+1,3):
  if time.monotonic()-started>900:
   r["status"]="PARTIAL_BAKE_TIME_BUDGET";save();sys.exit(0)
  pose(k[f]);p=folder/("%04d.png"%f);s.render.filepath=str(p)
  bpy.ops.render.render(write_still=True)
  files.append({"file":p.relative_to(out).as_posix(),"source_frame":f,"sha256":sha(p)})
 manifest["clips"][key]={"frames":files,"source_range":[0,end],"source":r["clips"][key]["source"]}
 (out/"motion_manifest.partial.json").write_text(json.dumps(manifest,indent=2))
assert before==sig()
(out/"motion_manifest.json").write_text(json.dumps(manifest,indent=2))
r["status"]="RETARGET_SPRITES_RENDERED_VISUAL_PENDING";save()
