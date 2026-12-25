"""Black Myth editor-source repair and existing Character Studio review.
Reuses verified PSKX artifact. No rig inference, no geometry regeneration.
"""
import sys,pathlib,json,hashlib,os,struct,math
mode,prior_name,out_name,*rest=sys.argv[sys.argv.index("--")+1:]
prior=pathlib.Path(prior_name);out=pathlib.Path(out_name);out.mkdir(parents=True,exist_ok=True)
old=json.loads(next(prior.rglob("receipt.json")).read_text(encoding="utf-8"))
receipt={"source_run":51708430931,"status":"PARTIAL","source_pin":old["pin"],"files":[],"motion":"NOT_RECOVERED"}
def save(): (out/"receipt.json").write_text(json.dumps(receipt,ensure_ascii=False,indent=2),encoding="utf-8")
if mode in ("source","texture"):
 import io,urllib.request,urllib.parse,subprocess,zipfile
 import lz4.block,blake3
 from PIL import Image
 source=out.parent/"source-data"; source.mkdir(exist_ok=True)
 pngdir=out/"textures"; pngdir.mkdir(exist_ok=True)
 repo=old["source"];pin=old["pin"]
 def download(url,path,size,sha):
  path.parent.mkdir(parents=True,exist_ok=True)
  with urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"TMB-native-source-review"}),timeout=90) as f:raw=f.read(size+1)
  assert len(raw)==size and hashlib.sha256(raw).hexdigest()==sha
  path.write_bytes(raw);return raw
 oodle=None
 if mode=="texture":
  import ctypes
  oz=out.parent/"oodle-release.zip"
  download("https://github.com/WorkingRobot/OodleUE/releases/download/2026-06-04-1357/clang-cl-x64-release.zip",oz,5286990,"37f816a3e8f5a65a11f6defc8c28c0508287602767741ba4803c6a21a62a877b")
  with zipfile.ZipFile(oz) as z:z.extract("bin/oodle-data-shared.dll",out.parent/"oodle")
  dll=out.parent/"oodle/bin/oodle-data-shared.dll"
  lib=ctypes.CDLL(str(dll))
  oodle=lib.OodleLZ_Decompress
  oodle.argtypes=[ctypes.c_void_p,ctypes.c_ssize_t,ctypes.c_void_p,ctypes.c_ssize_t,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_void_p,ctypes.c_ssize_t,ctypes.c_void_p,ctypes.c_void_p,ctypes.c_void_p,ctypes.c_ssize_t,ctypes.c_int]
  oodle.restype=ctypes.c_ssize_t
  receipt["oodle_release"]={"tag":"2026-06-04-1357","zip_sha256":"37f816a3e8f5a65a11f6defc8c28c0508287602767741ba4803c6a21a62a877b","dll_sha256":hashlib.sha256(dll.read_bytes()).hexdigest()}
 def decode_buffer(raw,offset):
  magic,crc,method,comp,level,exp,count,n,total,h=struct.unpack_from(">IIBBBBIQQ32s",raw,offset)
  if magic!=0xb7756362 or not (64<=total<=len(raw)-offset) or not(0<n<=256*1024*1024) or count>65536:raise ValueError("invalid compressed buffer bounds")
  data=raw[offset+64:offset+total]
  if method==0:
   decoded=data
  elif method==4 or (method==3 and oodle is not None):
   if not(0<=exp<=26 and 1<=count<=65536 and len(data)>=count*4):raise ValueError("invalid LZ4 block table")
   sizes=struct.unpack_from(">"+str(count)+"I",data);pos=count*4;pieces=[]
   for i,size in enumerate(sizes):
    want=min(1<<exp,n-i*(1<<exp))
    if want<=0 or size<=0 or pos+size>len(data):raise ValueError("invalid compressed block")
    part=data[pos:pos+size];pos+=size
    if size==want:pieces.append(part)
    elif method==4:pieces.append(lz4.block.decompress(part,uncompressed_size=want))
    else:
     srcbuf=ctypes.create_string_buffer(part); dstbuf=ctypes.create_string_buffer(want)
     actual=oodle(srcbuf,size,dstbuf,want,1,0,0,None,0,None,None,None,0,3)
     if actual!=want:raise ValueError("Oodle length mismatch: "+str(actual))
     pieces.append(dstbuf.raw[:want])
   if pos!=len(data):raise ValueError("trailing compressed bytes")
   decoded=b"".join(pieces)
  else:raise NotImplementedError("compressed buffer method "+str(method))
  if len(decoded)!=n or blake3.blake3(decoded).digest()!=h:raise ValueError("raw BLAKE3 mismatch")
  return decoded,method
 rows=[]
 for x in old["files"]:
  p=x["path"]; name=pathlib.PurePosixPath(p).stem
  # Only editor source texture and animations: reuse already exported mesh.
  if ("/CZ/" in p and x["bytes"]>100000) or (mode=="source" and ("/动作/" in p or name.endswith("_Skeleton"))):
   rows.append(x)
 for x in rows:
  p=x["path"];name=pathlib.PurePosixPath(p).stem
  actor="Erlang" if "/杨戬/" in p else "Wukong"
  info={"path":p,"actor":actor,"source_sha256":x["sha256"],"payloads":[]}
  receipt["files"].append(info)
  try:
   raw=download("https://media.githubusercontent.com/media/"+repo+"/"+pin+"/"+urllib.parse.quote(p,safe="/"),source/p,x["bytes"],x["sha256"])
   if "/CZ/" in p:
    pos=0;found=False
    while True:
     off=raw.find(bytes.fromhex("b7756362"),pos)
     if off<0:break
     pos=off+4
     if off+64>len(raw):continue
     try:
      decoded,m=decode_buffer(raw,off)
      d={"offset":off,"method":m,"bytes":len(decoded),"raw_hash_verified":True}
      info["payloads"].append(d)
      # Only decode a complete, self-describing source image, never infer dimensions.
      try:im=Image.open(io.BytesIO(decoded));im.load()
      except Exception:
       if mode=="texture":
        rp=out.parent/"verified-raw"/actor/(name+".bin");rp.parent.mkdir(parents=True,exist_ok=True);rp.write_bytes(decoded)
        d["raw_path"]=str(rp);d["raw_sha256"]=hashlib.sha256(decoded).hexdigest()
       raise
      if im.width<64 or im.height<64:raise ValueError("not a production texture")
      dest=pngdir/actor/(name+".png");dest.parent.mkdir(parents=True,exist_ok=True);im.save(dest)
      d.update({"image":str(dest.relative_to(out)),"size":list(im.size),"source_format":im.format,"png_sha256":hashlib.sha256(dest.read_bytes()).hexdigest()})
      found=True;break
     except Exception as e:
      if len(info["payloads"])<10:info["payloads"].append({"offset":off,"error":str(e)})
    info["status"]="SOURCE_IMAGE_RECOVERED" if found else "NO_VERIFIED_IMAGE"
   else:info["status"]="SOURCE_PACKAGE_VERIFIED"
  except Exception as e:info["status"]="BLOCKED";info["error"]=str(e)
  save()
 # Use the pinned CLI to inspect *all exports* of the source animation packages, including editor data models.
 try:
  tool=out.parent/"cue-release.zip"
  download("https://github.com/joric/CUE4Parse.CLI/releases/download/cli-0.2.0/CUE4Parse.CLI-0.2.0-Win64-bin.zip",tool,17133627,"547f3c584fafb9ea0e0628eceb6a680f9ef0d71814605f4a8896612adaf8347e")
  with zipfile.ZipFile(tool) as z:z.extractall(out.parent/"cue-release")
  exe=next((out.parent/"cue-release").rglob("cue4parse.exe")); meta=out/"animation-json";meta.mkdir(exist_ok=True)
  for x in rows:
   if "/动作/" not in x["path"]:continue
   name=pathlib.PurePosixPath(x["path"]).name
   r=subprocess.run([str(exe),"-i",str(source/"BlackMyth"),"-g","GAME_UE5_4","-p","*/"+name,"-f","json","-o",str(meta),"-v"],capture_output=True,timeout=180)
   (out/(name+".log")).write_bytes(r.stdout+b"\n"+r.stderr)
  receipt["animation_json"]=[{"path":str(p.relative_to(out)),"bytes":p.stat().st_size} for p in meta.rglob("*.json")]
  if mode=="texture":
   # A raw pixel buffer is accepted only with the exact source format, dimensions and byte count.
   for actor in ("Wukong","Erlang"):
    pattern="*/悟空人物/CZ/*" if actor=="Wukong" else "*/杨戬/CZ/*"
    rr=subprocess.run([str(exe),"-i",str(source/"BlackMyth"),"-g","GAME_UE5_4","-p",pattern,"-f","json","-o",str(out/"texture-meta"),"-v"],capture_output=True,timeout=240)
    (out/(actor+"-texture-meta.log")).write_bytes(rr.stdout+b"\n"+rr.stderr)
   metadata={}
   for p in (out/"texture-meta").rglob("*.json"):
    try:
     for obj in json.loads(p.read_text(encoding="utf-8-sig")):
      if obj.get("Type")=="Texture2D":metadata[obj["Name"].casefold()]=obj.get("Properties",{})
    except Exception:pass
   for row in receipt["files"]:
    name=pathlib.PurePosixPath(row["path"]).stem;actor=row["actor"]
    if row.get("status")=="SOURCE_IMAGE_RECOVERED":continue
    for d in row.get("payloads",[]):
     if not d.get("raw_path"):continue
     try:
      md=metadata[name.casefold()];src=md["Source"]
      if isinstance(src,dict) and isinstance(src.get("Properties"),dict):src=src["Properties"]
      sx=int(src["SizeX"]);sy=int(src["SizeY"]);mips=int(src.get("NumMips",1));layers=int(src.get("NumLayers",1));slices=int(src.get("NumSlices",1))
      fmt=str(src["Format"]).split("::")[-1];compression=str(src.get("CompressionFormat","TSCF_None")).split("::")[-1]
      assert 1<=mips<=16 and layers==slices==1 and 64<=sx<=16384 and 64<=sy<=16384
      assert compression in ("TSCF_None","None","0"),compression
      specs={"TSF_BGRA8":(4,"RGBA","BGRA"),"TSF_RGBA8":(4,"RGBA","RGBA"),"TSF_G8":(1,"L","L"),"TSF_BGRX8":(4,"RGB","BGRX")}
      bpp,mode_px,raw_mode=specs[fmt];rawbytes=pathlib.Path(d["raw_path"]).read_bytes()
      assert hashlib.sha256(rawbytes).hexdigest()==d["raw_sha256"]
      assert len(rawbytes)==sum(max(1,sx>>i)*max(1,sy>>i)*bpp for i in range(mips))
      im=Image.frombytes(mode_px,(sx,sy),rawbytes[:sx*sy*bpp],"raw",raw_mode)
      dest=pngdir/actor/(name+".png");dest.parent.mkdir(parents=True,exist_ok=True);im.save(dest)
      d.update({"image":str(dest.relative_to(out)),"size":list(im.size),"source_format":fmt,"png_sha256":hashlib.sha256(dest.read_bytes()).hexdigest()})
      row["status"]="SOURCE_IMAGE_RECOVERED";break
     except Exception as e:d["pixel_decode_error"]=str(e)
 except Exception as e:receipt["animation_probe_error"]=str(e)
 receipt["status"]="EDITOR_12_TEXTURE_RECOVERY" if mode=="texture" else "EDITOR_SOURCE_PROBE_COMPLETE"
 receipt["recovered_textures"]=sum(f.get("status")=="SOURCE_IMAGE_RECOVERED" for f in receipt["files"])
 save()
 if mode=="texture" and not receipt["recovered_textures"]:raise SystemExit(1)
elif mode in ("render","motion-render"):
 import bpy,zipfile,re
 from mathutils import Vector
 actor,addon_dir,tex_dir,*motion_dirs=rest
 addon_dir=pathlib.Path(addon_dir);tex_dir=pathlib.Path(tex_dir)
 wheel=next(addon_dir.glob("io_scene_psk_psa/wheels/*.whl"))
 unpack=out.parent/"wheel-unpacked"
 with zipfile.ZipFile(wheel) as z:z.extractall(unpack)
 sys.path[:0]=[str(unpack),str(addon_dir)]
 import io_scene_psk_psa as addon
 addon.register()
 from psk_psa_py.psk.reader import read_psk_from_file
 from io_scene_psk_psa.psk.importer import PskImportOptions,import_psk
 src=max((prior/"export"/actor).rglob("*.pskx"),key=lambda p:p.stat().st_size)
 assert src.stat().st_size>1_000_000
 bpy.ops.wm.read_factory_settings(use_empty=True)
 s=bpy.context.scene;s.render.fps=60
 psk=read_psk_from_file(str(src));opts=PskImportOptions();opts.bone_orientation="ORIGINAL";opts.scale=.01
 res=import_psk(psk,bpy.context,actor,opts)
 mesh=res.mesh_object;arm=res.armature_object
 assert mesh and arm and len(mesh.data.vertices)>100000 and len(arm.data.bones)>=200 and any(m.type=="ARMATURE" for m in mesh.modifiers)
 receipt.update({"actor":actor,"source_mesh_sha256":hashlib.sha256(src.read_bytes()).hexdigest(),"vertices":len(mesh.data.vertices),"faces":len(mesh.data.polygons),"bones":len(arm.data.bones),"warnings":res.warnings,"blender":bpy.app.version_string,"materials":[]})
 images={p.stem.casefold():p for p in (tex_dir/"textures"/actor).glob("*.png")}
 for m in mesh.data.materials:
  if not m:continue
  name=re.sub(r"\.\d{3}$","",m.name)
  key=name.removesuffix("CZ").casefold()
  f=images.get(key)
  m.use_nodes=True;nt=m.node_tree
  bs=next(n for n in nt.nodes if n.type=="BSDF_PRINCIPLED")
  bs.inputs["Base Color"].default_value=(.48,.48,.48,1);bs.inputs["Roughness"].default_value=.5
  if f:
   t=nt.nodes.new("ShaderNodeTexImage");t.image=bpy.data.images.load(str(f),check_existing=True)
   nt.links.new(t.outputs["Color"],bs.inputs["Base Color"])
  receipt["materials"].append({"slot":m.name,"exact_diffuse":f.name if f else None})
 receipt["status"]="IMPORTED_PENDING_REVIEW";save()
 bpy.context.view_layer.update()
 points=[mesh.matrix_world@Vector(v) for v in mesh.bound_box]
 lo=Vector([min(v[i] for v in points) for i in range(3)]);hi=Vector([max(v[i] for v in points) for i in range(3)])
 center=(lo+hi)/2;h=hi.z-lo.z
 assert h>0
 s.render.resolution_x=1280;s.render.resolution_y=720;s.render.resolution_percentage=100
 try:s.render.engine="BLENDER_EEVEE_NEXT"
 except:s.render.engine="BLENDER_EEVEE"
 s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB"
 s.world=bpy.data.worlds.new("Native source review");s.world.use_nodes=True
 s.world.node_tree.nodes["Background"].inputs[0].default_value=(.17,.19,.23,1);s.world.node_tree.nodes["Background"].inputs[1].default_value=.6
 def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
 camd=bpy.data.cameras.new("Native review");cam=bpy.data.objects.new("Native review",camd);s.collection.objects.link(cam);s.camera=cam;camd.type="ORTHO";camd.clip_end=max(100,h*20)
 lights=[]
 for name,xyz,power in [("Key",(-1,-1.8,1.5),650),("Fill",(1,-.7,.7),250),("Rim",(.2,1.5,1.4),400)]:
  d=bpy.data.lights.new(name,"AREA");o=bpy.data.objects.new(name,d);s.collection.objects.link(o);d.energy=power*(h/1.75)**2;d.size=h*.9;lights.append((o,Vector(xyz)))
 for deg in (0,90,180,270):
  a=math.radians(deg);rot=lambda v:Vector((math.cos(a)*v.x-math.sin(a)*v.y,math.sin(a)*v.x+math.cos(a)*v.y,v.z))
  cam.location=center+rot(Vector((0,-1,.08)))*h*3;aim(cam,center)
  for light,v in lights:light.location=center+rot(v)*h;aim(light,center)
  q=cam.rotation_euler.to_matrix();right=q@Vector((1,0,0));up=q@Vector((0,1,0))
  xs=[v.dot(right) for v in points];ys=[v.dot(up) for v in points]
  cam.location+=right*((min(xs)+max(xs))/2-cam.location.dot(right))+up*((min(ys)+max(ys))/2-cam.location.dot(up))
  camd.ortho_scale=1.12*max(max(xs)-min(xs),(max(ys)-min(ys))*1280/720)
  s.render.filepath=str(out/("view_%03d.png"%deg));bpy.ops.render.render(write_still=True)
 receipt["status"]="STATIC_REVIEW_ONLY_NO_NATIVE_MOTION";save()
 if mode=="motion-render":
  import numpy as np,subprocess
  from psk_psa_py.psa.reader import PsaReader
  from io_scene_psk_psa.psa.importer import PsaImportOptions,import_psa
  motiondir=pathlib.Path(motion_dirs[0])
  b=src.read_bytes();off=0;braw=None
  while off+32<=len(b):
   name,flag,size,count=struct.unpack_from("<20siii",b,off);off+=32
   assert size>=0 and count>=0 and off+size*count<=len(b)
   if name.rstrip(b"\0")==b"REFSKELT":
    assert size==120;braw=b[off:off+size*count];break
   off+=size*count
  assert braw
  bones=[struct.unpack_from("<64siii4f3f",braw,i) for i in range(0,len(braw),120)]
  names=[x[0].split(b"\0")[0].decode("utf-8") for x in bones]
  assert len(set(names))==len(names) and set(names)==set(arm.data.bones.keys())
  bp=np.array([x[8:11] for x in bones]);bq=np.array([x[4:8] for x in bones]);nb=len(names)
  def cv(curve,frames):
   ts=curve["Times"];vs=curve["Values"];assert len(ts)==len(vs)
   if not ts:
    assert curve["bHasDefaultValue"];return np.full(len(frames),curve["DefaultValue"],dtype=float)
   xs=np.array([x["Value"] for x in ts]);ys=np.array([x["Value"] for x in vs])
   assert np.all(np.diff(xs)>0) and np.isfinite(ys).all()
   assert len(xs)<2 or np.max(np.diff(xs))<=1,"sparse curve needs exact interpolation"
   return np.interp(frames,xs,ys)
  def ue_q(rot):
   r,p,y=np.moveaxis(np.radians(rot)*.5,-1,0);sr,sp,sy=np.sin(r),np.sin(p),np.sin(y);cr,cp,cy=np.cos(r),np.cos(p),np.cos(y)
   return np.stack([cr*sp*sy-sr*cp*cy,-cr*sp*cy-sr*cp*sy,cr*cp*sy-sr*sp*cy,cr*cp*cy+sr*sp*sy],axis=-1)
  def chunk(name,size,count,raw):
   assert len(raw)==size*count
   return struct.pack("<20siii",name.encode(),20090127 if name=="ANIMHEAD" else 0,size,count)+raw
  receipt["clips"]={}
  ad=arm.animation_data_create()
  for clip in (["AS_Wukong_V4_stand","AS_Wukong_V2_dash","AS_Wukong_V3_q1"] if actor=="Wukong" else ["AS_mgd_yangjian_01_bstd_01"]):
   jpath=next(motiondir.rglob(clip+".json"));raw=jpath.read_bytes();d={x["Type"]:x.get("Properties",{}) for x in json.loads(raw)}
   assert d["FKControlRig"]["ApplyMode"].endswith("::Direct") and d["MovieScene"]["TickResolution"]["Numerator"]==30
   cc=d["MovieSceneControlRigParameterSection"]["TransformParameterNamesAndCurves"];cm={x["ParameterName"].removesuffix("_CONTROL"):x for x in cc}
   assert len(cm)==len(cc) and set(cm)<=set(names)
   missing=sorted(set(names)-set(cm))
   # Preserve unmatched converter-generated bones at bind; flag partial motion explicitly.
   n=round(d["AnimSequence"]["SequenceLength"]*30)+1;frames=np.arange(n)
   t=np.broadcast_to(bp,(n,nb,3)).copy();q=np.broadcast_to(bq,(n,nb,4)).copy();sc=np.ones_like(t)
   for i,name in enumerate(names):
    if name not in cm:continue
    x=cm[name];v=lambda k:np.stack([cv(x[k+(f"[{a}]" if a else "")],frames) for a in range(3)],axis=-1)
    t[:,i]=v("Translation");t[:,i,1]*=-1;q[:,i]=ue_q(v("Rotation"));q[:,i,1]*=-1
    if i==0:q[:,i,3]*=-1
    sc[:,i]=v("Scale")
   for f in range(1,n):
    flip=np.sum(q[f]*q[f-1],axis=1)<0;q[f,flip]*=-1
   key=np.concatenate([t,q,np.ones((n,nb,1))],axis=-1).astype("<f4").tobytes()
   scale=np.concatenate([sc,np.ones((n,nb,1))],axis=-1).astype("<f4").tobytes()
   info=struct.pack("<64s64s4i3f3i",clip.encode(),b"None",nb,0,0,n*nb,0.,float(n),30.,0,0,n)
   psa=out/(clip+".psa");psa.write_bytes(chunk("ANIMHEAD",0,0,b"")+chunk("BONENAMES",120,nb,braw)+chunk("ANIMINFO",168,1,info)+chunk("ANIMKEYS",32,n*nb,key)+chunk("SCALEKEYS",16,n*nb,scale))
   before=set(bpy.data.actions)
   with PsaReader.from_path(str(psa)) as reader:
    po=PsaImportOptions(sequence_names=list(reader.sequences),fps_custom=60,fps_source="CUSTOM",translation_scale=.01,should_use_fake_user=True,should_write_metadata=False)
    result=import_psa(bpy.context,reader,arm,po)
   action=next(a for a in bpy.data.actions if a not in before);ad.action=action;ad.action_slot=action.slots[0]
   for tr in ad.nla_tracks:tr.mute=True
   start,end=map(int,action.frame_range);assert end>start
   # Full source action is preserved; short 60fps preview is intentionally bounded.
   last=min(end,start+89);s.frame_start=start;s.frame_end=last
   def animated_points(f):
    s.frame_set(f);bpy.context.view_layer.update();ev=mesh.evaluated_get(bpy.context.evaluated_depsgraph_get())
    return [ev.matrix_world@Vector(v) for v in ev.bound_box]
   pts=animated_points(start)+animated_points((start+last)//2)+animated_points(last)
   low=Vector([min(v[i] for v in pts) for i in range(3)]);high=Vector([max(v[i] for v in pts) for i in range(3)])
   c=(low+high)/2;hh=max(.1,high.z-low.z)
   cam.location=c+Vector((2.6,-1.8,.22))*hh;aim(cam,c)
   qcam=cam.rotation_euler.to_matrix();right=qcam@Vector((1,0,0));up=qcam@Vector((0,1,0))
   xs=[v.dot(right) for v in pts];ys=[v.dot(up) for v in pts]
   cam.location+=right*((min(xs)+max(xs))/2-cam.location.dot(right))+up*((min(ys)+max(ys))/2-cam.location.dot(up))
   camd.ortho_scale=1.14*max(max(xs)-min(xs),(max(ys)-min(ys))*1280/720)
   for light,v in lights:light.location=c+v*hh;aim(light,c)
   s.frame_set(start);s.render.filepath=str(out/(clip+"_pose.png"));bpy.ops.render.render(write_still=True)
   fd=out.parent/("frames-"+actor+"-"+clip);fd.mkdir(exist_ok=True)
   s.render.filepath=str(fd/"frame_");bpy.ops.render.render(animation=True)
   mp4=out/(clip+".mp4")
   subprocess.run(["ffmpeg","-y","-v","error","-framerate","60","-start_number",str(start),"-i",str(fd/"frame_%04d.png"),"-c:v","libx264","-pix_fmt","yuv420p","-crf","20","-movflags","+faststart",str(mp4)],check=True)
   subprocess.run(["ffmpeg","-v","error","-i",str(mp4),"-f","null","-"],check=True)
   receipt["clips"][clip]={"source_sha256":hashlib.sha256(raw).hexdigest(),"psa_sha256":hashlib.sha256(psa.read_bytes()).hexdigest(),"source_frames":n,"rendered_frames":last-start+1,"fps":60,"missing_controls_at_bind":missing,"warnings":result.warnings,"visual_approval":False}
   save()
  receipt["status"]="MOTION_RENDERED_PENDING_VISUAL";save()
  bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(out/(actor+"_review.blend")))
else:raise ValueError(mode)
