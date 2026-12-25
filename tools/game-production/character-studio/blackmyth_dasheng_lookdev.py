"""Great Sage wardrobe only. Preserve native part rig/weights and packed WK master.
Static visual acceptance, not production animation approval.
"""
import bpy,sys,pathlib,zipfile,json,hashlib,math,re,struct
import numpy as np
from mathutils import Vector
src,intake,addon,out=map(pathlib.Path,sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def save(): (out/"receipt.json").write_text(json.dumps(rec,ensure_ascii=False,indent=2),encoding="utf-8")
rec={"status":"INTAKE_PENDING","outfit":"衣19 / dashengtao","source_blend_sha256":sha(src),"native_rigs_preserved":True,"original_shader_restored":False,"parts":[],"materials":[]}
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False)
s=bpy.context.scene
basearm=next(o for o in s.objects if o.type=="ARMATURE" and len(o.data.bones)==254)
base=next(o for o in s.objects if o.type=="MESH" and len(o.data.vertices)==668081 and any(m.type=="ARMATURE" for m in o.modifiers))
assert basearm.animation_data and basearm.animation_data.action
s.frame_set(0);bpy.context.view_layer.update()
wheel=next(addon.glob("io_scene_psk_psa/wheels/*.whl"));unpack=out.parent/"dasheng-wheel"
with zipfile.ZipFile(wheel) as z:z.extractall(unpack)
sys.path[:0]=[str(unpack),str(addon)]
import io_scene_psk_psa as plugin
plugin.register()
from psk_psa_py.psk.reader import read_psk_from_file
from io_scene_psk_psa.psk.importer import PskImportOptions,import_psk
def chunks(raw):
 d={};o=0
 while o<len(raw):
  k,f,z,n=struct.unpack_from("<20siii",raw,o);o+=32
  assert z>=0 and n>=0 and o+z*n<=len(raw)
  d[k.rstrip(b"\0").decode()]=(z,n,raw[o:o+z*n]);o+=z*n
 return d
data=json.loads((intake/"intake_receipt.json").read_text(encoding="utf8"))
# Reuse verified intake artifact: the earlier receipt omitted two .psk files.
expected={"arm":"965d23e8f1e583575829f149816955c1a56663a4fc4ff825e0e013a7f116f49b","body":"eb4aad510b08e2b7100208c9eda278e1216b2695dcf19ec44516317003c4415e","foot":"93e1d69891efa9051a60a3844630f8f86c33358c3d32e74d8a12f417c0485388","head":"cfdecfca588e55a5e51ec46bcb3f31d19441f9d6e6aacb67f11518b28bf4a566"}
data["mesh_exports"]=[]
for part,digest in expected.items():
 candidates=[p for p in (intake/"mesh"/part).rglob("*") if p.suffix.lower() in (".psk",".pskx")]
 assert len(candidates)==1,part
 p=candidates[0];assert sha(p)==digest,part
 c=chunks(p.read_bytes())
 assert c["PNTS0000"][1] and c["RAWWEIGHTS"][1] and c["REFSKELT"][1]
 assert sum(v[1] for k,v in c.items() if k.startswith("FACE"))>0
 data["mesh_exports"].append({"part":part,"path":p.relative_to(intake).as_posix(),"sha256":digest})
tex_receipt=json.loads((intake/"decoded"/"receipt.json").read_text(encoding="utf8"))
verified=[]
for row in tex_receipt["files"]:
 for d in row.get("payloads",[]):
  if not d.get("image"):continue
  p=intake/"decoded"/d["image"].replace("\\","/")
  assert d["raw_hash_verified"] and sha(p)==d["png_sha256"],p
  verified.append(p.name)
assert len(set(verified))==27
rec.update(source_artifact=17823542933,verified_textures=len(set(verified)),art_direction="R2 antique champagne gold, oxblood silk, subdued peacock russet, neutral studio")
parts=[];compatible=True
for row in data["mesh_exports"]:
 p=intake/row["path"];assert sha(p)==row["sha256"]
 c=chunks(p.read_bytes());m=c["MATT0000"];names=[m[2][i*m[0]:i*m[0]+64].split(b"\0")[0].decode("utf-8","replace") for i in range(m[1])]
 opts=PskImportOptions();opts.bone_orientation="ORIGINAL";opts.scale=.01;opts.should_reuse_materials=False
 result=import_psk(read_psk_from_file(str(p)),bpy.context,"Dasheng_"+row["part"],opts)
 arm,mesh=result.armature_object,result.mesh_object
 assert arm and mesh and len(mesh.data.vertices)>0 and any(m.type=="ARMATURE" for m in mesh.modifiers)
 # Check exact shared native rest hierarchy and transforms. Never retarget different rigs.
 shared=set(arm.data.bones.keys())&set(basearm.data.bones.keys())
 mismatch=[];matched=[]
 for name in sorted(shared):
  a=arm.data.bones[name];b=basearm.data.bones[name]
  pa=a.parent.name if a.parent else None;pb=b.parent.name if b.parent else None
  delta=np.max(np.abs(np.array(a.matrix_local)-np.array(b.matrix_local)))
  if pa!=pb or delta>.01:mismatch.append({"bone":name,"delta":float(delta),"parent_match":pa==pb})
  else:matched.append(name)
 # Missing equipment-only tracks remain native bind relative to their original parent.
 missing=sorted(set(arm.data.bones.keys())-shared)
 compatible=compatible and not mismatch and bool(shared)
 rec["parts"].append({"part":row["part"],"mesh_sha256":row["sha256"],"vertices":len(mesh.data.vertices),"faces":len(mesh.data.polygons),"bones":len(arm.data.bones),"source_materials":names,"shared_bones":len(shared),"mismatch":mismatch,"equipment_only_bones_at_bind":missing,"warnings":result.warnings})
 parts.append((row["part"],arm,mesh,names,matched))
save()
# Static wardrobe acceptance; preserve original body/action without copying mismatched rest transforms.
for part,arm,mesh,names,matched in parts:
 for pb in arm.pose.bones:pb.matrix_basis.identity()
base.hide_render=True;base.hide_set(True)
rec["pose"]="four native outfit meshes in bind pose; no retarget or weapon placement"
rec["original_default_outfit_hidden"]=True
rec["native_animation_compatibility"]=compatible
bpy.context.view_layer.update()
images={p.stem.casefold():p for p in (intake/"decoded"/"textures"/"Wukong").glob("*.png")}
def rgb(h):
 def l(x):return x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4
 return tuple(l(int(h[i:i+2],16)/255) for i in (0,2,4))+(1,)
packed={pathlib.Path(im.name).stem.casefold():im for im in bpy.data.images if im.type=="IMAGE" and im.packed_file}
def node_image(nt,key,noncolor=False):
 p=images.get(key.casefold())
 im=bpy.data.images.load(str(p),check_existing=True) if p else packed.get(key.casefold())
 if not im:return None
 im.alpha_mode="CHANNEL_PACKED"
 if noncolor:im.colorspace_settings.name="Non-Color"
 n=nt.nodes.new("ShaderNodeTexImage");n.image=im;return n
def map_key(name):
 # Source slots have CZ suffixes, use exact texture basename.
 n=re.sub(r"\.\d{3}$","",name)
 return re.sub(r"(?i)(_d)C[XZ]+$","\\1",n)
for part,arm,mesh,names,matched in parts:
 for i,name in enumerate(names):
  if i>=len(mesh.data.materials):continue
  material=mesh.data.materials[i];key=map_key(name);low=key.lower()
  kind="gold"
  if "yifu" in low:kind="silk"
  elif "shengzi" in low:kind="rope"
  elif "touguanmao" in low:kind="plume"
  elif any(x in low for x in ("head_d","body_d","mouth_d")):kind="skin"
  elif "hair" in low or "头发" in name or "眉毛" in name:kind="fur";key="HairTexture_basecolor"
  elif "eye" in low or "眼睛" in name:kind="eye";key=key if key.casefold() in packed else "T_EyeIrisBaseColor"
  elif low=="none":kind="other"
  pal={"gold":("49321d","a17c43","d7b875",.78,.34),"silk":("2c0b14","7b1928","b84243",.01,.48),"rope":("533a20","a17c48","d4b77a",.10,.58),"plume":("34251e","80482f","b58b61",.02,.56),"skin":("63432f","af8769","d6b28d",0,.56),"fur":("33251c","785638","b08a5a",0,.61),"eye":("38291d","966b38","c5a36a",0,.25),"other":("34291f","7a6751","aa987a",.05,.65)}
  lo,mid,hi,metal,rough=pal[kind]
  material.use_nodes=True;nt=material.node_tree;nt.nodes.clear()
  o=nt.nodes.new("ShaderNodeOutputMaterial");bs=nt.nodes.new("ShaderNodeBsdfPrincipled");nt.links.new(bs.outputs["BSDF"],o.inputs["Surface"])
  bs.inputs["Base Color"].default_value=rgb(mid);bs.inputs["Metallic"].default_value=metal;bs.inputs["Roughness"].default_value=rough
  tx=node_image(nt,key)
  normalkey=key[:-2]+"_n" if key.lower().endswith("_d") else "HairTexture_normal" if kind=="fur" else ""
  normal=node_image(nt,normalkey,True) if normalkey else None
  alpha=None
  # All color/metal masks below are artist-directed from visible source luminance.
  # Do not guess the proprietary packed P texture channel semantics.
  if tx:
   g=nt.nodes.new("ShaderNodeRGBToBW");nt.links.new(tx.outputs["Color"],g.inputs[0])
   cr=nt.nodes.new("ShaderNodeValToRGB");nt.links.new(g.outputs[0],cr.inputs[0])
   ramp=cr.color_ramp;ramp.elements[0].position=0;ramp.elements[0].color=rgb(lo)
   ramp.elements[1].position=.65;ramp.elements[1].color=rgb(hi)
   ramp.elements.new(.12 if kind!="skin" else .19).color=rgb(mid);ramp.interpolation="EASE"
   nt.links.new(cr.outputs["Color"],bs.inputs["Base Color"])
   if kind=="gold":
    # Dark recesses less reflective; broad satin gold specular instead of yellow paint.
    metalmap=nt.nodes.new("ShaderNodeMapRange");metalmap.clamp=True;metalmap.inputs["From Min"].default_value=.025;metalmap.inputs["From Max"].default_value=.25;metalmap.inputs["To Min"].default_value=.24;metalmap.inputs["To Max"].default_value=.92
    nt.links.new(g.outputs[0],metalmap.inputs["Value"]);nt.links.new(metalmap.outputs[0],bs.inputs["Metallic"])
    roughmap=nt.nodes.new("ShaderNodeMapRange");roughmap.clamp=True;roughmap.inputs["From Min"].default_value=.02;roughmap.inputs["From Max"].default_value=.5;roughmap.inputs["To Min"].default_value=.49;roughmap.inputs["To Max"].default_value=.29
    nt.links.new(g.outputs[0],roughmap.inputs["Value"]);nt.links.new(roughmap.outputs[0],bs.inputs["Roughness"])
   if kind=="plume":
    nt.links.new(tx.outputs["Alpha"],bs.inputs["Alpha"]);alpha=tx
  if kind=="fur" and ("透明" in name or "眉毛" in name):
   alpha=node_image(nt,"T_wukong_hair_alpha",True)
   if alpha:nt.links.new(alpha.outputs["Color"],bs.inputs["Alpha"])
  if alpha and hasattr(material,"surface_render_method"):material.surface_render_method="DITHERED"
  if normal:
   nm=nt.nodes.new("ShaderNodeNormalMap");nm.inputs["Strength"].default_value=.55 if kind=="gold" else .30;nt.links.new(normal.outputs["Color"],nm.inputs["Color"]);nt.links.new(nm.outputs[0],bs.inputs["Normal"])
  if kind=="silk":bs.inputs["Sheen Weight"].default_value=.26;bs.inputs["Coat Weight"].default_value=.06
  if kind=="gold":bs.inputs["Coat Weight"].default_value=.08;bs.inputs["Coat Roughness"].default_value=.31
  if kind=="skin":
   bs.inputs["Subsurface Weight"].default_value=.06;bs.inputs["Subsurface Radius"].default_value=(1,.42,.23)
  if kind=="fur":bs.inputs["Sheen Weight"].default_value=.12
  rec["materials"].append({"part":part,"slot":i,"source":name,"palette":kind,"diffuse":tx.image.name if tx else None,"normal":normal.image.name if normal else None,"alpha":alpha.image.name if alpha else None,"fallback":tx is None})
# Render only the equipped character. Preserve existing lights but update frame for crown and spear.
visible=[x[2] for x in parts]
bpy.context.view_layer.update()
allpts=[]
for ob in visible:
 if not len(ob.data.polygons):continue
 ev=ob.evaluated_get(bpy.context.evaluated_depsgraph_get());p=np.empty(len(ev.data.vertices)*3,dtype="f4");ev.data.vertices.foreach_get("co",p);p=p.reshape(-1,3)
 M=np.array(ob.matrix_world);allpts.append(p@M[:3,:3].T+M[:3,3])
pts=np.concatenate(allpts);lo=pts.min(0);hi=pts.max(0);center=Vector((lo+hi)/2);h=float(hi[2]-lo[2]);assert .5<h<6,h
for ob in list(s.objects):
 if ob.type=="LIGHT":bpy.data.objects.remove(ob,do_unlink=True)
def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
s.world.use_nodes=True;s.world.node_tree.nodes["Background"].inputs[0].default_value=(.22,.25,.30,1);s.world.node_tree.nodes["Background"].inputs[1].default_value=.48
for name,xyz,power,color,size in [("Silk softbox",(1.4,-1.6,1.0),1100,(1,.96,.90),1.25),("Front fill",(1.3,1.1,.35),680,(.93,.96,1),1.1),("Gold rim",(-1,.25,1.1),850,(1,.88,.70),.8),("Face light",(1.0,-.1,.15),250,(1,.98,.95),.75),("Cool edge",(-.6,-1.3,.7),300,(.78,.87,1),.85)]:
 d=bpy.data.lights.new(name,"AREA");o=bpy.data.objects.new(name,d);s.collection.objects.link(o);d.energy=power*(h/1.8)**2;d.color=color;d.size=h*size;o.location=center+Vector(xyz)*h;aim(o,center)
s.render.engine="CYCLES";s.cycles.samples=24;s.cycles.use_denoising=True;s.render.resolution_x=1600;s.render.resolution_y=900;s.render.resolution_percentage=100;s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB";s.view_settings.view_transform="AgX";s.view_settings.exposure=.05
cam=s.camera;cam.data.type="ORTHO";cam.data.clip_end=100
def shot(angle,close=False):
 target=center.copy()
 if close:
  ar=next(x[1] for x in parts if x[0]=="head")
  head=ar.pose.bones.get("head8") or ar.pose.bones.get("head")
  if head:target=ar.matrix_world@head.head+Vector((0,0,-.06))
 cam.location=target+Vector((math.cos(angle),math.sin(angle),.07))*h*3;aim(cam,target)
 if close:cam.data.ortho_scale=h*.52
 else:
  rot=cam.rotation_euler.to_matrix();right=np.array(rot@Vector((1,0,0)));up=np.array(rot@Vector((0,1,0)));xs=pts@right;ys=pts@up
  cam.location+=Vector(right)*((xs.min()+xs.max())/2-cam.location.dot(Vector(right)))+Vector(up)*((ys.min()+ys.max())/2-cam.location.dot(Vector(up)))
  cam.data.ortho_scale=1.12*max(float(np.ptp(xs)),float(np.ptp(ys))*16/9)
shot(-.5);rec["status"]="ASSEMBLED_PENDING_VISUAL";save();bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(out/"WK_Dasheng_R2_review.blend"),compress=True)
for name,a,close in [("WK_Dasheng_R2_full",-.48,False),("WK_Dasheng_R2_face",-.35,True)]:
 shot(a,close);s.render.filepath=str(out/(name+".png"));bpy.ops.render.render(write_still=True)
 rec.setdefault("renders",[]).append({"file":name+".png","sha256":sha(out/(name+".png"))});save()
rec["status"]="OUTFIT_RENDERED_PENDING_VISUAL";save()
