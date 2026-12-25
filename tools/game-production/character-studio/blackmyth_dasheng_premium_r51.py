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
src,motion,conversion,out=map(Path,sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
rp=out/"motion_receipt.json"
sha=lambda p:hashlib.file_digest(p.open("rb"),"sha256").hexdigest()
r={"status":"RETARGET_DIAGNOSTIC","native_motion":False,"source_fps":30,"sprite_fps":30,"master_sha256":sha(src),"scope":"private R5 controlled retarget plus original staff geometry/trajectory; no native claim","clips":{},"weapon_grip_verified":False,"cloth_physics_restored":False}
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
clips={"idle":("AS_Wukong_stand01",None),"walk":("AS_Wukong_V2_bwalk_fwd",60),"dash":("AS_Wukong_V2_dash",None),"cast":("AS_Wukong_dingshenshu_01_start",None),"attack_q1":("AS_Wukong_V3_q1",None),"attack_q2":("AS_Wukong_V3_q2",None),"attack_q3":("AS_Wukong_V3_q3",None)}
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
def fk(q,t,sc=None):
 m=np.zeros((254,4,4));m[:,3,3]=1
 for i in range(254):
  x,y,z,w=q[i];qq=Quaternion((w,x,y,z))
  if i:qq.conjugate()
  m[i,:3,:3]=np.array(qq.to_matrix());m[i,:3,3]=t[i]
  if sc is not None:m[i,:3,:3]*=sc[i][None,:]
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
def pose(k,sc):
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
 weapon_pose(k,sc)
 bpy.context.view_layer.update()

# Original source staff: material slot 11, exact PSKX topology and weights.
psk=max((conversion/"export"/"Wukong").rglob("*.pskx"),key=lambda p:p.stat().st_size)
assert sha(psk)=="d705864867537694a0bb9a7384d4174243f269f31dbf9d16a923956e6216a810"
cc=chunks(psk.read_bytes());assert cc["REFSKELT"][2]==raw
mats=cc["MATT0000"];assert mats[1]==18 and b"JGB_01_DCZ" in mats[2][11*mats[0]:11*mats[0]+64]
fs=np.frombuffer(cc["FACE3200"][2],dtype=[("w","<i4",(3,)),("mat","u1"),("aux","u1"),("sm","<u4")])
wed=np.frombuffer(cc["VTXW0000"][2],dtype=[("p","<i4"),("uv","<f4",(2,)),("mat","u1"),("res","u1"),("pad","<u2")])
staff_idx=np.unique(wed["p"][fs["w"][fs["mat"]==11].ravel()])
assert len(staff_idx)==4678 and int((fs["mat"]==11).sum())==8686
points=np.frombuffer(cc["PNTS0000"][2],dtype="<f4").reshape(-1,3)
ww=np.frombuffer(cc["RAWWEIGHTS"][2],dtype=[("w","<f4"),("v","<i4"),("b","<i4")])
sw=ww[np.isin(ww["v"],staff_idx)]
vi=np.searchsorted(staff_idx,sw["v"])
local=np.einsum("nij,nj->ni",np.linalg.inv(bind)[sw["b"]],np.column_stack([points[sw["v"]],np.ones(len(sw))]))
assert np.max(np.abs(np.bincount(vi,weights=sw["w"],minlength=len(staff_idx))-1))<.001
hidden=next(o for o in s.objects if o.type=="MESH" and len(o.data.vertices)==len(points) and o.hide_render and any(m.type=="ARMATURE" and m.object==source for m in o.modifiers))
hmesh=hidden.data
faces=[p for p in hmesh.polygons if p.material_index==11]
assert len(faces)==8686 and set(v for p in faces for v in p.vertices)==set(staff_idx.tolist())
lut={int(x):i for i,x in enumerate(staff_idx)}
mesh=bpy.data.meshes.new("WK_JGB_original_section")
mesh.from_pydata([tuple(points[i]) for i in staff_idx],[],[[lut[v] for v in p.vertices] for p in faces])
mesh.update()
assert len(mesh.vertices)==4678 and len(mesh.polygons)==8686
for uv in hmesh.uv_layers:
 dest=mesh.uv_layers.new(name=uv.name)
 for p,q in zip(faces,mesh.polygons):
  for i,j in zip(p.loop_indices,q.loop_indices):dest.data[j].uv=uv.data[i].uv
for p,q in zip(faces,mesh.polygons):q.use_smooth=p.use_smooth
assert hmesh.materials[11] is not None
mesh.materials.append(hmesh.materials[11])
staff_obj=bpy.data.objects.new("Dasheng_R5_JGB_original_mesh",mesh);s.collection.objects.link(staff_obj)
r["weapon"]={"source_pskx_sha256":sha(psk),"material_slot":11,"material_source":"T_HGS_WuKong_JGB_01_DCZ","vertices":4678,"triangles":8686,"source_weight_bones":[names[int(x)] for x in np.unique(sw["b"])],"attachment":"source skinned vertices transferred through measured right palm frame; candidate only"}
save()
def palm_frame(p):
 # Right hand wrist and original knuckle joints. No guessed weapon socket.
 hand,ind,mid,ring,pinky=p
 x=mid-hand;x=x/np.linalg.norm(x)
 y=ind-pinky;y=y-x*np.dot(y,x);y=y/np.linalg.norm(y)
 z=np.cross(x,y)
 return (hand+ind+mid+ring)/4,np.column_stack((x,y,z))
def axis_measure(v,p):
 center=v.mean(0)
 _,_,vt=np.linalg.svd(v-center,full_matrices=False)
 a=vt[0];t=(v-center)@a
 near=center+a*np.clip((p-center)@a,t.min(),t.max())
 return float(np.linalg.norm(p-near)),float(np.ptp(t))
palm_names=lambda side:["hand_"+side,"index_01_"+side,"middle_01_"+side,"ring_01_"+side,"pinky_01_"+side]
def target_palm(side):
 p=[]
 for sem in palm_names(side):
  assert len(pair[sem])==1
  a,n=pair[sem][0];p.append(np.array(a.matrix_world@a.pose.bones[n].head))
 return palm_frame(np.array(p))
last_weapon={}
def weapon_pose(k,sc):
 g=fk(k[:,3:7],k[:,:3],sc)
 v=np.einsum("nij,nj->ni",g[sw["b"],:3,:],local)*sw["w"][:,None]
 rawv=np.stack([np.bincount(vi,weights=v[:,j],minlength=len(staff_idx)) for j in range(3)],axis=-1)
 srcworld=rawv@basis.T*units
 joints=g[:,:3,3]@basis.T*units
 srcp,srcaxes=palm_frame(joints[[index[n] for n in palm_names("r")]])
 dstp,dstaxes=target_palm("r")
 outv=(srcworld-srcp)@srcaxes@dstaxes.T+dstp
 assert np.isfinite(outv).all()
 gap,length=axis_measure(srcworld,srcp)
 newgap,newlength=axis_measure(outv,dstp)
 leftsrc,_=palm_frame(joints[[index[n] for n in palm_names("l")]])
 leftdst,_=target_palm("l")
 ls,_=axis_measure(srcworld,leftsrc);ld,_=axis_measure(outv,leftdst)
 last_weapon.clear();last_weapon.update(source_right_axis_gap_m=gap,target_right_axis_gap_m=newgap,source_staff_length_m=length,target_staff_length_m=newlength,source_left_axis_gap_m=ls,target_left_axis_gap_m=ld)
 # Preserved source trajectory and length are necessary, not visual grip approval.
 if abs(length-newlength)>.001 or newgap>.10 or (ls<.10 and ld>.18):raise ValueError("weapon geometry or two-hand grip gate")
 mesh.vertices.foreach_set("co",outv.astype(np.float32).ravel());mesh.update()

def evaluate():
 stats=[]
 for o,(ed,lens) in zip(parts,edge_samples):
  v=verts(o);assert np.isfinite(v).all()
  rat=np.linalg.norm(v[ed[:,0]]-v[ed[:,1]],axis=1)/lens
  stats.append({"part":o.name,"edge_p01":float(np.quantile(rat,.01)),"edge_p99":float(np.quantile(rat,.99))})
 gap=max(abs((a.matrix_world@a.pose.bones[n].head-b.matrix_world@b.pose.bones[m].head).length-d) for _,a,n,b,m,d in seams)
 return {"weapon":dict(last_weapon),"edge_ratios":stats,"seam_joint_delta_over_height":float(gap/height),"gate":gap/height<.045 and all(x["edge_p01"]>.40 and x["edge_p99"]<2.0 for x in stats)}

# R3 geometry gate retained. Every source frame tested before bake, not just
# a successful import. The cast clip is the source start, not a full spell.
data={}
for key,(name,limit) in clips.items():
 p=motion/"Wukong"/(name+".psa");assert sha(p)==sr[name]["sha256"]
 c=chunks(p.read_bytes());assert c["BONENAMES"][2]==raw
 k=np.frombuffer(c["ANIMKEYS"][2],dtype="<f4").reshape(-1,254,8)
 sc=np.frombuffer(c["SCALEKEYS"][2],dtype="<f4").reshape(-1,254,4)[...,:3]
 end=len(k)-1 if limit is None else min(limit,len(k)-1)
 row={"source":name,"sha256":sha(p),"source_frames":len(k),"review_range":[0,end],"samples":[],"tested_frames":0}
 r["clips"][key]=row;save()
 try:
  for f in range(end+1):
   last_weapon.clear()
   pose(k[f],sc[f]);ev=evaluate();ev["source_frame"]=f
   row["tested_frames"]+=1
   if f in [0,end//4,end//2,3*end//4,end] or not ev["gate"]:row["samples"].append(ev)
   if not ev["gate"]:raise ValueError("R3 deformation/seam threshold at source frame "+str(f))
  row["status"]="GEOMETRY_AND_STAFF_LENGTH_GATE_PASS_VISUAL_PENDING";data[key]=(k,sc,end)
 except Exception as ex:row.update(status="BLOCKED_OR_REWORK",error=repr(ex),failed_source_frame=f,weapon_at_failure=dict(last_weapon))
 save()
# Retain each fully passing clip; do not relax any geometry/grip threshold.
attack=next((x for x in ("attack_q1","attack_q2","attack_q3") if x in data),None)
r["selected_attack_source"]=r["clips"][attack]["source"] if attack else None
r["attack_selection_policy"]="first complete original q1/q2/q3 passing unchanged gates"
if attack:
 data["attack"]=data[attack];r["clips"]["attack"]=dict(r["clips"][attack])
for key in ("attack_q1","attack_q2","attack_q3"):data.pop(key,None)
r["combat_eligible"]=all(x in data for x in ("idle","walk","attack"))
if "idle" not in data:
 r["status"]="REWORK_IDLE_GATE";r["geometry_rig_uv_weight_after"]=sig();save();sys.exit(0)
save()
# Build editable original-rig action candidates and staff cache. MDD stores
# actual evaluated world-space weapon vertices at source 30fps. It is NOT
# a new rig. Candidate BLEND includes the staff in the verified idle pose;
# clip-specific MDD files are separate synchronized review inputs.
cache=out/"weapon_cache";cache.mkdir(exist_ok=True)
for key,(k,sc,end) in data.items():
 for a in arms:
  a.animation_data_create();a.animation_data.action=None
 cp=cache/(key+".mdd")
 with cp.open("wb") as mf:
  mf.write(struct.pack(">2i",end+1,len(staff_idx)))
  mf.write((np.arange(end+1,dtype=np.float32)/30).astype(">f4").tobytes())
  for f in range(end+1):
   pose(k[f],sc[f])
   vv=np.empty(len(staff_idx)*3,np.float32);mesh.vertices.foreach_get("co",vv);mf.write(vv.astype(">f4").tobytes())
   for a in arms:
    for pb in a.pose.bones:
     pb.rotation_mode="QUATERNION"
     pb.keyframe_insert("rotation_quaternion",frame=f,group=pb.name)
     pb.keyframe_insert("location",frame=f,group=pb.name)
 for a in arms:
  act=a.animation_data.action
  if act:act.name="Dasheng_R5_"+key+"_"+a.name;act.use_fake_user=True
  a.animation_data.action=None
 r["clips"][key]["weapon_cache"]={"file":cp.relative_to(out).as_posix(),"sha256":sha(cp),"fps":30,"space":"world"}
r["geometry_rig_uv_weight_after"]=sig();assert r["geometry_rig_uv_weight_after"]==before
k,sc,end=data["idle"];pose(k[0],sc[0])
s.render.fps=30;s.render.fps_base=1
bpy.ops.wm.save_as_mainfile(filepath=str(out/"Dasheng_R51_staff_candidate.blend"),compress=True)
r["candidate_blend_sha256"]=sha(out/"Dasheng_R51_staff_candidate.blend");save()
# Render exactly at game density. Crown-to-foot reference from measured R3
# static artwork is ~62.2% of full plume silhouette, NOT a 300px full height.
# Keep camera orientation and pixel-per-world-unit fixed; reframe the canvas
# around actual animated bounding boxes without changing world scale/pivot.
cam=s.camera;rot=cam.rotation_euler.to_matrix();right=rot@Vector((1,0,0));up=rot@Vector((0,1,0));forward=rot@Vector((0,0,1))
refheight=float(np.ptp(allv@np.array(up)))*.6222
body_pixels=345.0
ppu=body_pixels/refheight
feet=allv[allv[:,2]<=lo[2]+height*.025];foot=Vector((float(np.median(feet[:,0])),float(np.median(feet[:,1])),float(lo[2])))
s.render.engine="CYCLES";s.cycles.samples=4;s.cycles.use_denoising=True
s.render.film_transparent=True;s.render.resolution_percentage=100
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGBA"
manifest={"fps":30,"source_fps":30,"body_reference_px":body_pixels,"body_reference_method":"estimated crown-to-foot from prior measured R3 frame; excludes plumes and weapon; visual review required","single_camera_orientation":True,"fixed_world_pixel_density":ppu,"clips":{}}
started=time.monotonic()
for key,(k,sc,end) in data.items():
 folder=out/"motion"/key;folder.mkdir(parents=True,exist_ok=True);files=[]
 for f in range(end+1):
  if time.monotonic()-started>2100:
   r["status"]="PARTIAL_BAKE_TIME_BUDGET";save();sys.exit(0)
  pose(k[f],sc[f])
  pts=np.concatenate([verts(o) for o in parts]+[verts(staff_obj)])
  xx=pts@np.array(right);yy=pts@np.array(up);zz=pts@np.array(forward)
  res=int(math.ceil((max(float(np.ptp(xx)),float(np.ptp(yy)))*ppu+24)/16))*16
  if not 64<=res<=1536:
   r["status"]="BLOCKED_SPRITE_EXTENT";save();sys.exit(0)
  span=res/ppu
  cam.location=right*float((xx.min()+xx.max())/2)+up*float((yy.min()+yy.max())/2)+forward*float(zz.max()+span*3)
  cam.data.ortho_scale=span;s.render.resolution_x=res;s.render.resolution_y=res
  v=world_to_camera_view(s,cam,foot);anchor=[float(v.x*res),float((1-v.y)*res)]
  p=folder/("%04d.png"%f);s.render.filepath=str(p)
  bpy.ops.render.render(write_still=True)
  files.append({"file":p.relative_to(out).as_posix(),"source_frame":f,"anchor":anchor,"canvas":[res,res],"sha256":sha(p)})
 manifest["clips"][key]={"frames":files,"source_range":[0,end],"source":r["clips"][key]["source"]}
 (out/"motion_manifest.partial.json").write_text(json.dumps(manifest,indent=2))
 (out/"motion_manifest_raw.json").write_text(json.dumps(manifest,indent=2))
 r["complete_baked_clips"]=list(manifest["clips"]);save()
assert before==sig()
(out/"motion_manifest_raw.json").write_text(json.dumps(manifest,indent=2))
r["status"]="R51_RAW_SPRITES_RENDERED_VISUAL_PENDING" if r["combat_eligible"] else "R51_PARTIAL_MOTION_RENDERED_ATTACK_BLOCKED";save()
