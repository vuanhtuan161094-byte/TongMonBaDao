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
assert len(data["mesh_exports"])==4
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
if compatible:
 for part,arm,mesh,names,matched in parts:
  for name in matched:arm.pose.bones[name].matrix_basis=basearm.pose.bones[name].matrix_basis.copy()
 rec["pose"]="native shared rest match; copy original frame-zero basis, equipment-specific bones remain bind"
else:
 basearm.animation_data.action=None
 for b in basearm.pose.bones:b.matrix_basis.identity()
 rec["pose"]="bind assembly only: incompatible rest transforms, no retargeting"
bpy.context.view_layer.update()
# Hide only default outfit via a separate review instance; original source is preserved.
review=base.copy();review.data=base.data.copy();s.collection.objects.link(review);review.name="WK_FACE_AND_NATIVE_STAFF_REVIEW"
base.hide_render=True;base.hide_set(True)
all_names=[x.lower() for _,_,_,n,_ in parts for x in n]
has_face=any("wukong_head_d" in n for n in all_names)
has_eye=any("眼睛" in n or "eye" in n for n in all_names)
has_hair=any("头发" in n or "hair" in n for n in all_names)
keep=set()
if not has_face:keep.add(9)
if not has_eye:keep.add(12)
if not has_hair:keep.update([6,7,8,10,14,15,16])
if compatible:keep.add(11)
# Physically remove non-visible faces from review copy, not original.
import bmesh
bm=bmesh.new();bm.from_mesh(review.data);bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.material_index not in keep],context="FACES")
bm.to_mesh(review.data);bm.free();review.data.update()
rec["base_visible_slots"]=sorted(keep);rec["original_default_outfit_hidden"]=True
images={p.stem.casefold():p for p in (intake/"decoded"/"textures"/"Wukong").glob("*.png")}
def rgb(h):
 def l(x):return x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4
 return tuple(l(int(h[i:i+2],16)/255) for i in (0,2,4))+(1,)
def node_image(nt,key,noncolor=False):
 p=images.get(key.casefold())
 if not p:return None
 im=bpy.data.images.load(str(p),check_existing=True);im.alpha_mode="CHANNEL_PACKED"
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
  elif "head_d" in low or "body_d" in low:kind="skin"
  elif "hair" in low or "头发" in name:kind="fur"
  elif "eye" in low or "眼睛" in name:kind="eye"
  pal={"gold":("80501c","d5a548","fff0ab",.78,.29),"silk":("501019","b21c30","f06451",.02,.40),"rope":("785120","d8ac54","f8db92",.18,.48),"plume":("4b1421","b32e38","eaa16c",.02,.52),"skin":("86543a","bd8b63","edc99c",0,.52),"fur":("42291c","875f39","cda66b",0,.55),"eye":("432814","c28a31","f1cd74",0,.22)}
  lo,mid,hi,metal,rough=pal[kind]
  material.use_nodes=True;nt=material.node_tree;nt.nodes.clear()
  o=nt.nodes.new("ShaderNodeOutputMaterial");bs=nt.nodes.new("ShaderNodeBsdfPrincipled");nt.links.new(bs.outputs["BSDF"],o.inputs["Surface"])
  bs.inputs["Base Color"].default_value=rgb(mid);bs.inputs["Metallic"].default_value=metal;bs.inputs["Roughness"].default_value=rough
  tx=node_image(nt,key);normal=node_image(nt,key[:-2]+"_n",True) if low.endswith("_d") else None
  if tx:
   g=nt.nodes.new("ShaderNodeRGBToBW");nt.links.new(tx.outputs["Color"],g.inputs[0])
   cr=nt.nodes.new("ShaderNodeValToRGB");nt.links.new(g.outputs[0],cr.inputs[0]);cr.color_ramp.elements[0].color=rgb(lo);cr.color_ramp.elements[1].position=.72;cr.color_ramp.elements[1].color=rgb(hi);cr.color_ramp.elements.new(.16).color=rgb(mid)
   nt.links.new(cr.outputs["Color"],bs.inputs["Base Color"])
   # Preserve red textile accents in otherwise metallic armor; no guessed packed-channel convention.
   if kind=="gold":
    sep=nt.nodes.new("ShaderNodeSeparateColor");nt.links.new(tx.outputs["Color"],sep.inputs[0])
    delta=nt.nodes.new("ShaderNodeMath");delta.operation="SUBTRACT";nt.links.new(sep.outputs["Red"],delta.inputs[0]);nt.links.new(sep.outputs["Green"],delta.inputs[1])
    mask=nt.nodes.new("ShaderNodeMapRange");mask.clamp=True;mask.inputs["From Min"].default_value=.09;mask.inputs["From Max"].default_value=.32;nt.links.new(delta.outputs[0],mask.inputs["Value"])
    mix=nt.nodes.new("ShaderNodeMixRGB");nt.links.new(mask.outputs[0],mix.inputs[0]);nt.links.new(cr.outputs["Color"],mix.inputs[1]);mix.inputs[2].default_value=rgb("a51d28");nt.links.new(mix.outputs[0],bs.inputs["Base Color"])
    met=nt.nodes.new("ShaderNodeMapRange");met.inputs["To Min"].default_value=.78;met.inputs["To Max"].default_value=.05;nt.links.new(mask.outputs[0],met.inputs["Value"]);nt.links.new(met.outputs[0],bs.inputs["Metallic"])
  if normal:
   nm=nt.nodes.new("ShaderNodeNormalMap");nm.inputs["Strength"].default_value=.65 if kind=="gold" else .4;nt.links.new(normal.outputs["Color"],nm.inputs["Color"]);nt.links.new(nm.outputs[0],bs.inputs["Normal"])
  if kind=="silk":bs.inputs["Sheen Weight"].default_value=.32;bs.inputs["Coat Weight"].default_value=.08
  if kind=="gold":bs.inputs["Coat Weight"].default_value=.15;bs.inputs["Coat Roughness"].default_value=.25
  if kind=="skin":bs.inputs["Subsurface Weight"].default_value=.075
  rec["materials"].append({"part":part,"slot":i,"source":name,"palette":kind,"diffuse":tx.image.name if tx else None,"normal":normal.image.name if normal else None,"fallback":tx is None})
# Render only the equipped character. Preserve existing lights but update frame for crown and spear.
visible=[review]+[x[2] for x in parts]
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
s.world.use_nodes=True;s.world.node_tree.nodes["Background"].inputs[0].default_value=(.34,.39,.46,1);s.world.node_tree.nodes["Background"].inputs[1].default_value=.65
for name,xyz,power,color,size in [("Silk softbox",(1.4,-1.6,1.25),1250,(1,.94,.84),1.0),("Front fill",(1.3,1.1,.45),900,(.89,.95,1),.95),("Gold rim",(-1,.25,1.4),1400,(1,.78,.43),.6),("Face light",(1.0,-.1,.25),220,(1,.98,.94),.6),("Cool edge",(-.6,-1.3,.7),400,(.7,.83,1),.7)]:
 d=bpy.data.lights.new(name,"AREA");o=bpy.data.objects.new(name,d);s.collection.objects.link(o);d.energy=power*(h/1.8)**2;d.color=color;d.size=h*size;o.location=center+Vector(xyz)*h;aim(o,center)
s.render.engine="CYCLES";s.cycles.samples=24;s.cycles.use_denoising=True;s.render.resolution_x=1600;s.render.resolution_y=900;s.render.resolution_percentage=100;s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB";s.view_settings.view_transform="AgX";s.view_settings.exposure=.3
cam=s.camera;cam.data.type="ORTHO";cam.data.clip_end=100
def shot(angle,close=False):
 target=center.copy()
 if close:
  head=basearm.pose.bones.get("head")
  if head:target=basearm.matrix_world@head.head+Vector((0,0,.12))
 cam.location=target+Vector((math.cos(angle),math.sin(angle),.07))*h*3;aim(cam,target)
 if close:cam.data.ortho_scale=h*.85
 else:
  rot=cam.rotation_euler.to_matrix();right=np.array(rot@Vector((1,0,0)));up=np.array(rot@Vector((0,1,0)));xs=pts@right;ys=pts@up
  cam.location+=Vector(right)*((xs.min()+xs.max())/2-cam.location.dot(Vector(right)))+Vector(up)*((ys.min()+ys.max())/2-cam.location.dot(Vector(up)))
  cam.data.ortho_scale=1.12*max(float(np.ptp(xs)),float(np.ptp(ys))*16/9)
shot(-.5);rec["status"]="ASSEMBLED_PENDING_VISUAL";save();bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(out/"WK_Dasheng_review.blend"),compress=True)
for name,a,close in [("WK_Dasheng_threequarter",-.48,False),("WK_Dasheng_front",-.05,False),("WK_Dasheng_face",-.4,True)]:
 shot(a,close);s.render.filepath=str(out/(name+".png"));bpy.ops.render.render(write_still=True)
 rec.setdefault("renders",[]).append({"file":name+".png","sha256":sha(out/(name+".png"))});save()
rec["status"]="OUTFIT_RENDERED_PENDING_VISUAL";save()
