"""Black Myth editor-source repair and existing Character Studio review.
Reuses verified PSKX artifact. No rig inference, no geometry regeneration.
"""
import sys,pathlib,json,hashlib,os,struct,math
mode,prior_name,out_name,*rest=sys.argv[sys.argv.index("--")+1:]
prior=pathlib.Path(prior_name);out=pathlib.Path(out_name);out.mkdir(parents=True,exist_ok=True)
old=json.loads(next(prior.rglob("receipt.json")).read_text(encoding="utf-8"))
receipt={"source_run":51708430931,"status":"PARTIAL","source_pin":old["pin"],"files":[],"motion":"NOT_RECOVERED"}
def save(): (out/"receipt.json").write_text(json.dumps(receipt,ensure_ascii=False,indent=2),encoding="utf-8")
if mode=="source":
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
 def decode_buffer(raw,offset):
  magic,crc,method,comp,level,exp,count,n,total,h=struct.unpack_from(">IIBBBBIQQ32s",raw,offset)
  if magic!=0xb7756362 or not (64<=total<=len(raw)-offset) or not(0<n<=256*1024*1024) or count>65536:raise ValueError("invalid compressed buffer bounds")
  data=raw[offset+64:offset+total]
  if method==0:
   decoded=data
  elif method==4:
   if not(0<=exp<=26 and 1<=count<=65536 and len(data)>=count*4):raise ValueError("invalid LZ4 block table")
   sizes=struct.unpack_from(">"+str(count)+"I",data);pos=count*4;pieces=[]
   for i,size in enumerate(sizes):
    want=min(1<<exp,n-i*(1<<exp))
    if want<=0 or size<=0 or pos+size>len(data):raise ValueError("invalid compressed block")
    part=data[pos:pos+size];pos+=size
    pieces.append(part if size==want else lz4.block.decompress(part,uncompressed_size=want))
   if pos!=len(data):raise ValueError("trailing compressed bytes")
   decoded=b"".join(pieces)
  else:raise NotImplementedError("compressed buffer method "+str(method))
  if len(decoded)!=n or blake3.blake3(decoded).digest()!=h:raise ValueError("raw BLAKE3 mismatch")
  return decoded,method
 rows=[]
 for x in old["files"]:
  p=x["path"]; name=pathlib.PurePosixPath(p).stem
  # Only editor source texture and animations: reuse already exported mesh.
  if "/CZ/" in p and x["bytes"]>100000 or "/动作/" in p or name.endswith("_Skeleton"):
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
      im=Image.open(io.BytesIO(decoded));im.load()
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
 except Exception as e:receipt["animation_probe_error"]=str(e)
 receipt["status"]="EDITOR_SOURCE_PROBE_COMPLETE"
 receipt["recovered_textures"]=sum(f.get("status")=="SOURCE_IMAGE_RECOVERED" for f in receipt["files"])
 save()
elif mode=="render":
 import bpy,zipfile,re
 from mathutils import Vector
 actor,addon_dir,tex_dir=rest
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
else:raise ValueError(mode)
