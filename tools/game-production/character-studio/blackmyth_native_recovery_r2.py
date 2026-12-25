"""Scoped WK native recovery R2. Offline research, no runtime/rig/lookdev changes.
Public CI carries encrypted review bundles only; no source or rendered pixels in clear.
"""
import pathlib, sys, json, hashlib, subprocess, shutil, zipfile, struct, os, urllib.request, urllib.parse
from pathlib import Path
PIN="8af668bc9c1f0f6302520570de29cd619cd753e2"
ROOT="BlackMyth/Content/BlackMythWukong/人物/悟空人物/悟空衣服/衣/衣19/"
SOURCE_ROWS=[
("arm","PhysicsAsset",7958,"8bf2b318e4e472c72813e2e5ff34d00a7faed33fa330ce56a12e4952d8df0fc1"),
("arm","Skeleton",19783,"ea76a05bb1f33cc7bcf3d01624fc7b37a084c07d3ecccebcf1c0288cc8b3c6af"),
("body","PhysicsAsset",20282,"9fa1075005b81967a070e53fa8fd62290608a97ded9dda91e222c16e6c06249f"),
("body","Skeleton",43846,"7808db9e65f3557e3b1e946f50576c948f9dc78ce3b7a09206bc052805313a6b"),
("foot","PhysicsAsset",9722,"a760aa529980a85be3dac6e4b1b561d8f1f2bb20036594c6f41ef0f1d7d0e0ab"),
("foot","Skeleton",21314,"d3e38d5e85dcea866aef6f3edf709f3365803e924361e0964fc82fd675dfb232"),
("head","PhysicsAsset",13150,"127996a1f90680ec9a7e5c80a47836a4697126295a46675c6c65fc02838dff68"),
("head","Skeleton",72398,"819f57bd4110b36a24a797b5f9ce2ba58461ea38db311a0c5305089b76f75df2"),
]
def digest(p):return hashlib.file_digest(p.open("rb"),"sha256").hexdigest()
def save(p,d):p.write_text(json.dumps(d,ensure_ascii=False,indent=2),encoding="utf-8")
def get(url,n,sha):
 with urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"TMB-WK-native-R2"}),timeout=90) as r:b=r.read(n+1)
 assert len(b)==n and hashlib.sha256(b).hexdigest()==sha,"source length/hash mismatch"
 return b
def source(out):
 out.mkdir(parents=True,exist_ok=True)
 receipt={"status":"SOURCE_RECOVERY_IN_PROGRESS","pin":PIN,"scope":"research only; no distribution clearance","packages":[],"native_binding_proven":False}
 rows=[(ROOT+"衣19_SK_wukong_"+p+"_dashengtao_mo_"+k+".uasset",n,h) for p,k,n,h in SOURCE_ROWS]
 rows += [
 ("BlackMyth/Content/BlackMythWukong/人物/悟空人物/悟空人/悟空_SK_Wukong_LOD0_001_Skeleton.uasset",69186,"e91adeefcb2d93c64b2b1315a8accc6d865982ea1ad2daecdcf044e159bde5d7"),
 ("BlackMyth/Content/_BlackMythGame/Blueprints/Characters/ABP_Wukong.uasset",305924,"a971ccb21ff7b99bcf37d3257688d34ed02c69991489d94392123cea9fa69032"),
 ("BlackMyth/Content/_BlackMythGame/Blueprints/Characters/BP_Wukong.uasset",66809,"8036e8746fdcdb47a32b75c3179c04cd19c849b03e520392395ae89560c83421"),
 ("BlackMyth/Content/_BlackMythGame/Blueprints/Characters/BP_WukongClone.uasset",42999,"59176dacd65be9acd718957552a12ad155d1643223ef6943711751fbc9722070")]
 for path,n,h in rows:
  info={"path":path,"expected_bytes":n,"expected_sha256":h};receipt["packages"].append(info)
  try:
   b=get("https://media.githubusercontent.com/media/wendaining/BlackMyth_Wukong/"+PIN+"/"+urllib.parse.quote(path,safe="/"),n,h)
   assert b[:4]==bytes.fromhex("c1832a9e")
   p=out/"packages"/path;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(b)
   info.update(status="BINARY_VERIFIED",sha256=digest(p),bytes=len(b))
   terms=["LeaderPose","MasterPose","CopyPose","CopyPoseFromMesh","SetLeaderPoseComponent","SetMasterPoseComponent","Retarget","dashengtao","Skeleton","AnimBlueprint","SkeletalMesh","PhysicsAsset"]
   info["literal_strings_only"]=[t for t in terms if t.encode() in b or t.encode("utf-16le") in b]
  except Exception as e:info.update(status="BLOCKED",error=repr(e))
  save(out/"receipt.json",receipt)
 # Same pinned CUE4Parse CLI previously used for editor package JSON. No claim that a
 # successful package parse proves blueprint runtime semantics.
 try:
  raw=get("https://github.com/joric/CUE4Parse.CLI/releases/download/cli-0.2.0/CUE4Parse.CLI-0.2.0-Win64-bin.zip",17133627,"547f3c584fafb9ea0e0628eceb6a680f9ef0d71814605f4a8896612adaf8347e")
  cli=out.parent/"wk-r2-cli";cli.mkdir(exist_ok=True);z=cli/"cli.zip";z.write_bytes(raw)
  with zipfile.ZipFile(z) as f:f.extractall(cli)
  exe=next(cli.rglob("cue4parse.exe"))
  for row in receipt["packages"]:
   if row["status"]!="BINARY_VERIFIED":continue
   name=Path(row["path"]).name; dest=out/"parsed"/Path(name).stem;dest.mkdir(parents=True,exist_ok=True)
   try:
    r=subprocess.run([str(exe),"-i",str(out/"packages"/"BlackMyth"),"-g","GAME_UE5_4","-p","*/"+name,"-f","json","-o",str(dest),"-v"],capture_output=True,timeout=120)
    (dest/"parse.log").write_bytes(r.stdout+b"\n"+r.stderr)
    files=[p for p in dest.rglob("*.json")]
    row["parse_returncode"]=r.returncode;row["json_files"]=len(files)
    row["parsed_exports"]=[]
    for p in files:
     obj=json.loads(p.read_bytes())
     if isinstance(obj,list):
      row["parsed_exports"].extend([{"type":x.get("Type"),"name":x.get("Name"),"property_keys":list(x.get("Properties",{}))} for x in obj if isinstance(x,dict)])
    row["parse_status"]="JSON_RECOVERED_REQUIRES_BIND_REVIEW" if files else "NO_JSON"
   except Exception as e:row["parse_status"]="BLOCKED";row["parse_error"]=repr(e)
   save(out/"receipt.json",receipt)
 except Exception as e:receipt["decoder_error"]=repr(e)
 receipt["status"]="BINARY_RECOVERY_REVIEW" if all(x["status"]=="BINARY_VERIFIED" for x in receipt["packages"]) else "PARTIAL_SOURCE_RECOVERY"
 save(out/"receipt.json",receipt)
 print(json.dumps({"status":receipt["status"],"packages_verified":sum(x["status"]=="BINARY_VERIFIED" for x in receipt["packages"]),"packages_with_json":sum(x.get("json_files",0)>0 for x in receipt["packages"]),"native_binding_proven":False}))
def chunks(raw):
 d={};o=0
 while o<len(raw):
  k,f,s,n=struct.unpack_from("<20siii",raw,o);o+=32
  assert s>=0 and n>=0 and o+s*n<=len(raw)
  d[k.rstrip(b"\0").decode()]=(s,n,raw[o:o+s*n]);o+=s*n
 assert o==len(raw)
 return d
def benchmark(master,conversion,motion,addon,out):
 import bpy, numpy as np
 from mathutils import Quaternion,Vector
 out.mkdir(parents=True,exist_ok=True)
 receipt={"status":"STARTED","source_fps":30,"render_fps":60,"scope":"default outfit only; research only","dasheng_playback":False,"clips":[],"renders":[]}
 def checkpoint():save(out/"receipt.json",receipt)
 checkpoint()
 assert digest(master)=="6a78e8300057976d921c6a72c2643012464dbbd3c993e4f235dea4785a259797"
 src=max((conversion/"export"/"Wukong").rglob("*.pskx"),key=lambda p:p.stat().st_size)
 assert digest(src)=="d705864867537694a0bb9a7384d4174243f269f31dbf9d16a923956e6216a810"
 c=chunks(src.read_bytes());braw=c["REFSKELT"][2];nb=c["REFSKELT"][1];assert nb==254
 bones=[struct.unpack_from("<64siii4f3f",braw,i) for i in range(0,len(braw),120)]
 names=[b[0].split(b"\0")[0].decode() for b in bones];parents=[b[3] for b in bones]
 bp=np.array([b[8:11] for b in bones]);bq=np.array([b[4:8] for b in bones])
 pts=np.frombuffer(c["PNTS0000"][2],dtype="<f4").reshape(-1,3)
 w=np.frombuffer(c["RAWWEIGHTS"][2],dtype=[("w","<f4"),("v","<i4"),("b","<i4")])
 missing=[i for i,n in enumerate(names) if n.endswith("(mirrored)")]
 affected=np.unique(w["v"][np.isin(w["b"],missing)])
 sample=np.unique(np.r_[np.arange(0,len(pts),128),affected[::max(1,len(affected)//2048)]])
 sw=w[np.isin(w["v"],sample)];vi=np.searchsorted(sample,sw["v"])
 def world(q,t,sc):
  m=np.zeros((nb,4,4));m[:,3,3]=1
  for i in range(nb):
   x,y,z,a=q[i];qq=Quaternion((a,x,y,z))
   if i:qq.conjugate()
   m[i,:3,:3]=np.array(qq.to_matrix())*sc[i][None,:];m[i,:3,3]=t[i]
   if i:m[i]=m[parents[i]]@m[i]
  return m
 bind=world(bq,bp,np.ones_like(bp))
 local=np.einsum("nij,nj->ni",np.linalg.inv(bind)[sw["b"]],np.column_stack([pts[sw["v"]],np.ones(len(sw))]))
 def expected(k,sc):
  g=world(k[:,3:7],k[:,:3],sc)
  v=np.einsum("nij,nj->ni",g[sw["b"],:3,:],local)*sw["w"][:,None]
  return np.stack([np.bincount(vi,weights=v[:,j],minlength=len(sample)) for j in range(3)],axis=-1)
 bpy.ops.wm.open_mainfile(filepath=str(master),load_ui=False)
 s=bpy.context.scene;arm=next(o for o in s.objects if o.type=="ARMATURE" and len(o.data.bones)==254)
 mesh=next(o for o in s.objects if o.type=="MESH" and len(o.data.vertices)==len(pts) and any(m.type=="ARMATURE" and m.object==arm for m in o.modifiers))
 assert set(names)==set(arm.data.bones.keys())
 rest=np.empty(3*len(pts),np.float32);mesh.data.vertices.foreach_get("co",rest)
 assert np.max(np.abs(rest.reshape(-1,3)-pts))<.001
 assert not mesh.hide_render,"default source mesh hidden"
 wheel=next(addon.glob("io_scene_psk_psa/wheels/*.whl"));unpack=out.parent/"wk-r2-wheel"
 with zipfile.ZipFile(wheel) as z:z.extractall(unpack)
 sys.path[:0]=[str(unpack),str(addon)]
 import io_scene_psk_psa as plugin
 plugin.register()
 from psk_psa_py.psa.reader import PsaReader
 from io_scene_psk_psa.psa.importer import PsaImportOptions,import_psa
 ad=arm.animation_data_create()
 for tr in ad.nla_tracks:tr.mute=True
 source_receipt=json.loads((motion/"receipt.json").read_text(encoding="utf-8"))
 rows={r["clip"]:r for r in source_receipt["rows"] if r.get("actor")=="Wukong" and r.get("psa")}
 files=sorted((motion/"Wukong").glob("*.psa"));assert len(files)==26
 receipt.update(master_sha256=digest(master),mesh_sha256=digest(src),skeleton_sha256=hashlib.sha256(braw).hexdigest(),sample_vertices=len(sample),missing_mirrored_weighted_vertices=len(affected),blender=bpy.app.version_string)
 selected=["AS_Wukong_stand01","AS_Wukong_V2_bwalk_fwd","AS_Wukong_V2_dash","AS_Wukong_V3_q1","AS_Wukong_V3_q2","AS_Wukong_V3_q3","AS_Wukong_chuimaoshu_01"]
 try:s.render.engine="BLENDER_EEVEE_NEXT"
 except:s.render.engine="BLENDER_EEVEE"
 s.render.resolution_x=1280;s.render.resolution_y=720;s.render.resolution_percentage=100;s.render.fps=60;s.render.fps_base=1
 s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB"
 cam=s.camera;assert cam and cam.data.type=="ORTHO";cam_rot=cam.rotation_euler.copy()
 basis=cam_rot.to_matrix();right=basis@Vector((1,0,0));up=basis@Vector((0,1,0));forward=basis@Vector((0,0,1))
 def eval_at(frame):
  s.frame_set(frame);bpy.context.view_layer.update()
  return mesh.evaluated_get(bpy.context.evaluated_depsgraph_get())
 for psa in files:
  row={"clip":psa.stem,"sha256":digest(psa),"status":"IN_PROGRESS"}
  receipt["clips"].append(row);checkpoint()
  action=None
  try:
   raw=psa.read_bytes();ac=chunks(raw)
   assert ac["BONENAMES"][2]==braw
   srcrow=rows[psa.stem];assert row["sha256"]==srcrow["sha256"]
   k=np.frombuffer(ac["ANIMKEYS"][2],dtype="<f4").reshape(-1,nb,8)
   sc=np.frombuffer(ac["SCALEKEYS"][2],dtype="<f4").reshape(-1,nb,4)[...,:3]
   row.update(source_frames=len(k),missing_controls=srcrow.get("missing_controls_at_bind",[]),root_range_source_units=np.ptp(k[:,0,:3],axis=0).tolist())
   before=set(bpy.data.actions)
   ad.action=None
   with PsaReader.from_path(str(psa)) as reader:
    opt=PsaImportOptions(action_name_prefix="WK_R2_",sequence_names=list(reader.sequences),fps_custom=60,fps_source="CUSTOM",translation_scale=1.0,should_use_config_file=False,should_write_metadata=False)
    res=import_psa(bpy.context,reader,arm,opt)
   new=[a for a in bpy.data.actions if a not in before];assert len(new)==1
   action=new[0];ad.action=action;ad.action_slot=action.slots[0]
   assert abs(action.frame_range[0])<.01 and abs(action.frame_range[1]-2*(len(k)-1))<.01
   row["sample_errors"]=[]
   for f in sorted(set([0,len(k)//2,len(k)-1])):
    ev=eval_at(2*f);v=np.empty(len(pts)*3,np.float32);ev.data.vertices.foreach_get("co",v)
    e=np.linalg.norm(v.reshape(-1,3)[sample]-expected(k[f],sc[f]),axis=1)
    assert np.isfinite(e).all()
    row["sample_errors"].append({"source_frame":f,"p99_source_units":float(np.quantile(e,.99)),"mean_source_units":float(e.mean())})
   row["warnings"]=list(res.warnings)
   row["status"]="BLENDER_FK_SAMPLE_MATCH_PARTIAL_SOURCE" if max(e["p99_source_units"] for e in row["sample_errors"])<=1.0 else "BLENDER_FK_MISMATCH"
   checkpoint()
   if psa.stem in selected and row["status"]=="BLENDER_FK_SAMPLE_MATCH_PARTIAL_SOURCE":
    first=0;last=min(2*(len(k)-1),89);points=[]
    for f in sorted(set([first,last//4,last//2,3*last//4,last])):
     ev=eval_at(f);points.extend([ev.matrix_world@Vector(v) for v in ev.bound_box])
    xx=[x.dot(right) for x in points];yy=[x.dot(up) for x in points];zz=[x.dot(forward) for x in points]
    cam.rotation_euler=cam_rot
    span=max(max(xx)-min(xx),(max(yy)-min(yy))*16/9)
    cam.location=right*((max(xx)+min(xx))/2)+up*((max(yy)+min(yy))/2)+forward*(max(zz)+max(5,span*3))
    cam.data.ortho_scale=span*1.22
    s.frame_start=first;s.frame_end=last
    frames=out.parent/("frames-"+psa.stem);frames.mkdir(exist_ok=True)
    s.render.filepath=str(frames/"frame_")
    bpy.ops.render.render(animation=True)
    mp4=out/(psa.stem+".mp4")
    subprocess.run(["ffmpeg","-y","-v","error","-framerate","60","-start_number","0","-i",str(frames/"frame_%04d.png"),"-c:v","libx264","-pix_fmt","yuv420p","-crf","20","-movflags","+faststart",str(mp4)],check=True)
    probe=json.loads(subprocess.check_output(["ffprobe","-v","error","-select_streams","v:0","-show_entries","stream=width,height,r_frame_rate,nb_frames","-of","json",str(mp4)]))["streams"][0]
    assert probe["width"]==1280 and probe["height"]==720 and probe["r_frame_rate"]=="60/1" and int(probe["nb_frames"])==last+1
    receipt["renders"].append({"clip":psa.stem,"file":mp4.name,"sha256":digest(mp4),"source_range":[0,last/2],"render_frames":last+1,"visual_approval":False})
    shutil.rmtree(frames)
  except Exception as e:row.update(status="BLOCKED_OR_REWORK",error=repr(e))
  finally:
   ad.action=None
   if action:bpy.data.actions.remove(action)
   checkpoint()
 if receipt["renders"]:
  concat=out.parent/"wk-r2-concat.txt"
  order={n:i for i,n in enumerate(selected)}
  video=sorted(receipt["renders"],key=lambda r:order[r["clip"]])
  concat.write_text("\n".join("file '"+(out/r["file"]).resolve().as_posix()+"'" for r in video)+"\n")
  subprocess.run(["ffmpeg","-y","-v","error","-f","concat","-safe","0","-i",str(concat),"-c","copy","-movflags","+faststart",str(out/"WK_default_native_R2_reel.mp4")],check=True)
 receipt["status"]="BLENDER_BENCHMARK_REVIEW_PENDING" if receipt["renders"] else "NO_RENDER_REWORK"
 checkpoint()
 print(json.dumps({"status":receipt["status"],"clips":len(receipt["clips"]),"fk_sample_matches":sum(r["status"]=="BLENDER_FK_SAMPLE_MATCH_PARTIAL_SOURCE" for r in receipt["clips"]),"rendered_clips":len(receipt["renders"]),"dasheng_playback":False}))
def seal(out,cert,dest):
 # No plaintext evidence in public Actions artifacts. Only recipient-encrypted CMS.
 assert out.is_dir() and (out/"receipt.json").is_file()
 z=out.parent/(out.name+".zip")
 with zipfile.ZipFile(z,"w",compression=zipfile.ZIP_DEFLATED,compresslevel=3) as f:
  for p in sorted(out.rglob("*")):
   if p.is_file():f.write(p,p.relative_to(out))
 openssl=shutil.which("openssl") or r"C:\Program Files\Git\usr\bin\openssl.exe"
 dest.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run([openssl,"cms","-encrypt","-binary","-aes256","-in",str(z),"-outform","DER","-out",str(dest),str(cert)],check=True)
 print(json.dumps({"encrypted_bytes":dest.stat().st_size,"encrypted_sha256":digest(dest)}))
 z.unlink()
if __name__=="__main__":
 a=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
 mode=a[0];p=list(map(Path,a[1:]))
 if mode=="source":source(*p)
 elif mode=="benchmark":benchmark(*p)
 elif mode=="seal":seal(*p)
 else:raise ValueError(mode)
