"""Actual Blender only. No canonical asset, game or runtime writes."""
import bpy,sys,pathlib,json,math,hashlib
from mathutils import Vector, Matrix
from bpy_extras.object_utils import world_to_camera_view
from math import sin,cos,pi
source,dest,ident=sys.argv[sys.argv.index("--")+1:]
source=pathlib.Path(source);out=pathlib.Path(dest);out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
if source.suffix.lower()==".blend":
 bpy.ops.wm.open_mainfile(filepath=str(source),load_ui=False,use_scripts=False)
elif source.suffix.lower() in {".glb",".gltf"}:
 bpy.ops.import_scene.gltf(filepath=str(source))
elif source.suffix.lower()==".fbx":
 bpy.ops.import_scene.fbx(filepath=str(source))
else:raise RuntimeError("unsupported format")
s=bpy.context.scene
for o in list(s.objects):
 if o.type in {"CAMERA","LIGHT"}:bpy.data.objects.remove(o,do_unlink=True)
meshes=[o for o in s.objects if o.type=="MESH"]
arms=[o for o in s.objects if o.type=="ARMATURE"]
assert meshes,"no actual meshes"
def scene_bounds():
 bpy.context.view_layer.update()
 dg=bpy.context.evaluated_depsgraph_get()
 pts=[o.evaluated_get(dg).matrix_world@Vector(c) for o in meshes for c in o.evaluated_get(dg).bound_box]
 return Vector([min(p[i] for p in pts) for i in range(3)]),Vector([max(p[i] for p in pts) for i in range(3)])
def digest(p):
 h=hashlib.sha256()
 with p.open("rb") as f:
  for b in iter(lambda:f.read(1048576),b""):h.update(b)
 return h.hexdigest()
def mesh_info(o):
 m=o.data;m.calc_loop_triangles()
 edge_counts={}
 for p in m.polygons:
  for a,b in zip(p.vertices,list(p.vertices[1:])+[p.vertices[0]]):
   k=tuple(sorted((a,b)));edge_counts[k]=edge_counts.get(k,0)+1
 skinned=any(x.type=="ARMATURE" and x.object for x in o.modifiers)
 groups={x.index:x.name for x in o.vertex_groups}
 bones={b.name for x in o.modifiers if x.type=="ARMATURE" and x.object for b in x.object.data.bones}
 weights=[sum(g.weight for g in v.groups if groups.get(g.group) in bones) for v in m.vertices] if skinned else []
 return {"name":o.name,"vertices":len(m.vertices),"faces":len(m.polygons),"triangles":len(m.loop_triangles),"boundary_edges":sum(v==1 for v in edge_counts.values()),"nonmanifold_edges_gt2":sum(v>2 for v in edge_counts.values()),"uv_layers":len(m.uv_layers),"materials":[x.name if x else None for x in m.materials],"modifiers":[x.type for x in o.modifiers],"skinned":skinned,"zero_weight":sum(x<1e-6 for x in weights),"weight_sum_error_gt_1pct":sum(abs(x-1)>.01 for x in weights)}
metadata={"source_id":ident,"source_sha256":digest(source),"source_bytes":source.stat().st_size,"blender":bpy.app.version_string,"scope":"RESEARCH ONLY","meshes":[mesh_info(o) for o in meshes],"armatures":[{"name":a.name,"bones":[{"name":b.name,"parent":b.parent.name if b.parent else None,"head":list(b.head_local),"tail":list(b.tail_local)} for b in a.data.bones]} for a in arms],"actions":[{"name":a.name,"frame_range":list(a.frame_range)} for a in bpy.data.actions],"materials":[{"name":m.name,"nodes":[n.type for n in m.node_tree.nodes] if m.use_nodes and m.node_tree else []} for m in bpy.data.materials],"images":[{"name":i.name,"size":list(i.size)} for i in bpy.data.images],"renders":[]}
lo,hi=scene_bounds()
metadata["original_world_bounds"]=[list(lo),list(hi)]
height=hi.z-lo.z
assert math.isfinite(height) and height>1e-5,"invalid character height"
root=bpy.data.objects.new("LAB_RESEARCH_NORMALIZATION",None);s.collection.objects.link(root)
for o in list(s.objects):
 if o!=root and o.parent is None:
  m=o.matrix_world.copy();o.parent=root;o.matrix_world=m
# Common height for research comparison only; source front may differ, so all four views are rendered.
scale=2.0/height
root.matrix_world=Matrix.Translation(Vector((-(lo.x+hi.x)*.5*scale,-(lo.y+hi.y)*.5*scale,-lo.z*scale)))@Matrix.Scale(scale,4)
base=root.matrix_world.copy()
bpy.context.view_layer.update()
target=Vector((0,0,1.0));camdata=bpy.data.cameras.new("Research camera")
camdata.type="ORTHO";camdata.ortho_scale=3.7;camdata.clip_end=100
cam=bpy.data.objects.new("Research camera",camdata);s.collection.objects.link(cam);s.camera=cam
def place_camera(angle,el=math.asin(.52)):
 d=Vector((sin(angle)*cos(el),-cos(angle)*cos(el),sin(el)))
 cam.location=target+12*d
 cam.rotation_euler=(target-cam.location).to_track_quat("-Z","Y").to_euler()
s.render.engine="CYCLES";s.cycles.device="CPU";s.cycles.samples=12
s.cycles.use_denoising=True;s.cycles.max_bounces=5
s.render.resolution_x=384;s.render.resolution_y=384;s.render.resolution_percentage=100
s.render.film_transparent=True;s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGBA"
s.world=bpy.data.worlds.new("Lab world");s.world.use_nodes=True
s.world.node_tree.nodes.get("Background").inputs["Color"].default_value=(.8,.85,.95,1)
s.world.node_tree.nodes.get("Background").inputs["Strength"].default_value=.45
s.view_settings.view_transform="AgX"
for name,p,power,size,color in [("key",(-3,-4,6),500,3,(1,.88,.76)),("fill",(4,-2,3),210,3,(.8,.9,1)),("rim",(-2,4,5),420,2.5,(.8,.9,1))]:
 d=bpy.data.lights.new(name,"AREA");d.energy=power;d.shape="DISK";d.size=size;d.color=color
 o=bpy.data.objects.new(name,d);s.collection.objects.link(o);o.location=Vector(p);o.rotation_euler=(target-o.location).to_track_quat("-Z","Y").to_euler()
def render(name,kind,angle=pi/4,frame=None):
 place_camera(angle)
 if frame is not None:s.frame_set(int(math.floor(frame)),subframe=frame%1)
 bpy.context.view_layer.update()
 lo,hi=scene_bounds()
 a=world_to_camera_view(s,cam,Vector((0,0,0)))
 p=out/(name+".png");s.render.filepath=str(p.resolve());bpy.ops.render.render(write_still=True)
 metadata["renders"].append({"file":p.name,"kind":kind,"frame":frame,"angle_deg":math.degrees(angle),"anchor_px":[a.x*384,(1-a.y)*384],"bounds_min":list(lo),"bounds_max":list(hi),"sha256":digest(p)})
 print("ACTUAL_RENDER",p.name,flush=True)
def write_receipt():
 (out/"receipt.json").write_text(json.dumps(metadata,indent=2))
write_receipt()
for i in range(4):render("turn_%02d"%i,"STATIC_TURNTABLE",angle=pi/4+i*pi/2)
metadata["static_status"]="RENDERED_NOT_VISUALLY_ACCEPTED"
# Only animate source Actions that have an actual armature binding. No fake animation.
if arms:
 candidates=[]
 for a in arms:
  ad=a.animation_data
  if ad:
   if ad.action:candidates.append((a,ad.action,tuple(ad.action.frame_range),None))
   for tr in ad.nla_tracks:
    for st in tr.strips:
     if st.action:candidates.append((a,st.action,(st.frame_start,st.frame_end),tr))
 if candidates:
  preferred=sorted(candidates,key=lambda x:(not any(k in x[1].name.lower() for k in ("attack","slash","sword","walk","idle")),x[1].name))
  a,act,(start,end),track=preferred[0]
  ad=a.animation_data
  if track:
   ad.action=None
   for tr in ad.nla_tracks:tr.mute=(tr!=track)
  else:
   for tr in ad.nla_tracks:tr.mute=True
  metadata["sampled_action"]={"name":act.name,"armature":a.name,"frame_range":[start,end]}
  positions=[]
  for i in range(8):
   f=start+(end-start)*i/7
   render("anim_%02d"%i,"SOURCE_ACTION",frame=f)
   positions.append([[float(q) for q in b.matrix.translation] for b in a.pose.bones])
  metadata["pose_changed"]=any(abs(v-positions[0][j][k])>1e-5 for pose in positions[1:] for j,b in enumerate(pose) for k,v in enumerate(b))
  metadata["animation_status"]="SOURCE_ACTION_SAMPLED" if metadata["pose_changed"] else "HOLD_NO_MEASURED_BONE_MOTION"
 else:metadata["animation_status"]="HOLD_NO_BOUND_ACTION"
else:metadata["animation_status"]="STATIC_ONLY_NO_ARMATURE"
# AT10 is our historical editable source; make a research-only material variant, not AS48.
if ident=="AT10":
 changes={"robe":(.025,.045,.085,1),"robe_light":(.055,.15,.23,1),"robe_dark":(.012,.022,.045,1),"thread":(.7,.46,.14,1),"silk":(.18,.29,.32,1)}
 metadata["material_variant"]={}
 for name,color in changes.items():
  m=bpy.data.materials.get(name)
  if not m:continue
  m.diffuse_color=color
  p=m.node_tree.nodes.get("Principled BSDF") if m.use_nodes else None
  if p:
   for l in list(p.inputs["Base Color"].links):m.node_tree.links.remove(l)
   p.inputs["Base Color"].default_value=color
  metadata["material_variant"][name]=list(color)
 render("variant_dark_blue","MATERIAL_EXPERIMENT")
 bpy.ops.wm.save_as_mainfile(filepath=str((out/"AT10_research_variant.blend").resolve()),compress=True)
write_receipt()
print("LAB_REAL_BLENDER_COMPLETE",ident,metadata["animation_status"],flush=True)
