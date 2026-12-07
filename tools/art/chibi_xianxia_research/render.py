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
def render(name,kind,angle=pi/4,frame=None,elevation=None,anchor=None,relative_lights=False):
 place_camera(angle,el=math.asin(.52) if elevation is None else elevation)
 if relative_lights:
  rot=Matrix.Rotation(angle,4,"Z")
  for light_name,offset in (("key",(-3,-4,5)),("fill",(4,-2,3)),("rim",(-2,4,4.5))):
   o=bpy.data.objects[light_name]
   o.location=target+rot@Vector(offset)
   o.rotation_euler=(target-o.location).to_track_quat("-Z","Y").to_euler()
 if frame is not None:s.frame_set(int(math.floor(frame)),subframe=frame%1)
 bpy.context.view_layer.update()
 lo,hi=scene_bounds()
 a=world_to_camera_view(s,cam,Vector((0,0,0)) if anchor is None else anchor)
 p=out/(name+".png");s.render.filepath=str(p.resolve());bpy.ops.render.render(write_still=True)
 metadata["renders"].append({"file":p.name,"kind":kind,"frame":frame,"angle_deg":math.degrees(angle),"anchor_px":[a.x*s.render.resolution_x,(1-a.y)*s.render.resolution_y],"anchor_semantics":"comparison_center" if anchor is None else "measured_boot_sole_center","resolution":[s.render.resolution_x,s.render.resolution_y],"camera_elevation_deg":math.degrees(math.asin(.52) if elevation is None else elevation),"bounds_min":list(lo),"bounds_max":list(hi),"sha256":digest(p)})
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
   positions.append([[float(q) for row in b.matrix for q in row] for b in a.pose.bones])
  metadata["pose_changed"]=any(abs(v-positions[0][j][k])>1e-5 for pose in positions[1:] for j,b in enumerate(pose) for k,v in enumerate(b))
  metadata["distinct_action_render_hashes"]=len({r["sha256"] for r in metadata["renders"] if r["kind"]=="SOURCE_ACTION"})
  metadata["pose_changed"]=metadata["pose_changed"] and metadata["distinct_action_render_hashes"]>1
  metadata["animation_status"]="SOURCE_ACTION_SAMPLED" if metadata["pose_changed"] else "HOLD_NO_MEASURED_BONE_MOTION"
 else:metadata["animation_status"]="HOLD_NO_BOUND_ACTION"
else:metadata["animation_status"]="STATIC_ONLY_NO_ARMATURE"
# Controlled A/B research derivative, always from the immutable AT10 original.
# No new rig, mesh generation, production assets, or runtime resolution decisions.
if ident=="AT10":
 assert metadata["source_sha256"]=="1f5057a3ae14da11cec9073d06386680e8a60e95affbf617cd63c56087c3a7c6","unexpected AT10 source"
 def vertices_world(o):
  bpy.context.view_layer.update()
  ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
  return [ev.matrix_world@v.co for v in ev.data.vertices]
 def bounds_objects(objects):
  pts=[p for o in objects for p in vertices_world(o)]
  assert pts,"empty mesh selection"
  return Vector([min(p[i] for p in pts) for i in range(3)]),Vector([max(p[i] for p in pts) for i in range(3)])
 boot_names=("Soft boot -1","Soft boot 1")
 boots=[bpy.data.objects.get(n) for n in boot_names]
 assert all(o is not None and o.type=="MESH" for o in boots),"exact AT10 boots missing"
 soles=[]
 for o in boots:
  pts=vertices_world(o);z=min(p.z for p in pts)
  contact=[p for p in pts if p.z<=z+.025]
  soles.append(Vector((sum(p.x for p in contact)/len(contact),sum(p.y for p in contact)/len(contact),z)))
 anchor=(soles[0]+soles[1])*.5
 anchor.z=min(p.z for p in soles)
 face=bpy.data.objects["Sculpted face and cranium"]
 flo,fhi=bounds_objects([face])
 metadata["research_ab"]={"scope":"AT10 derived study, not AS48 or a production asset","source_sha256":metadata["source_sha256"],"sole_centers_world":[list(p) for p in soles],"ground_anchor_world":list(anchor),"face_height_before":fhi.z-flo.z,"body_height_before":scene_bounds()[1].z-anchor.z,"angle_deg":[45,135,225,315],"elevation_deg":22,"orthographic_scale":2.85,"resolution":[640,640],"cycles_samples":24,"style_status":"OWNER_REVIEW_REQUIRED"}
 old_target=target.copy()
 old_lights={n:bpy.data.objects[n].matrix_world.copy() for n in ("key","fill","rim")}
 def research_camera():
  global target
  target=Vector((anchor.x,anchor.y,1.0))
  camdata.ortho_scale=2.85
  s.render.resolution_x=640;s.render.resolution_y=640
  s.cycles.samples=24
 def legacy_camera():
  global target
  target=old_target.copy()
  camdata.ortho_scale=3.7
  s.render.resolution_x=384;s.render.resolution_y=384
  s.cycles.samples=12
  for n,m in old_lights.items():bpy.data.objects[n].matrix_world=m
 research_camera()
 for i in range(4):render("compare_base_%02d"%i,"RESEARCH_AB_BASE",angle=pi/4+i*pi/2,elevation=math.radians(22),anchor=anchor,relative_lights=True)
 legacy_camera()
 def material_set(name,color,roughness=None,metallic=None):
  m=bpy.data.materials.get(name)
  if not m:return False
  m.diffuse_color=color
  p=next((n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED"),None) if m.use_nodes and m.node_tree else None
  if p:
   for l in list(p.inputs["Base Color"].links):m.node_tree.links.remove(l)
   p.inputs["Base Color"].default_value=color
   if roughness is not None:p.inputs["Roughness"].default_value=roughness
   if metallic is not None:p.inputs["Metallic"].default_value=metallic
  return True
 # Retain the historical blue experiment as a separately labeled comparison.
 changes={"robe":(.025,.045,.085,1),"robe_light":(.055,.15,.23,1),"robe_dark":(.012,.022,.045,1),"thread":(.7,.46,.14,1),"silk":(.18,.29,.32,1)}
 metadata["material_variant"]={}
 for name,color in changes.items():
  if material_set(name,color):metadata["material_variant"][name]=list(color)
 render("variant_dark_blue","MATERIAL_EXPERIMENT")
 # Premium experiment: separate readable dark cloth, warm gold, ivory and hair highlights.
 palette={
  "robe":((.020,.042,.080,1),.60,0.0),
  "robe_light":((.070,.14,.22,1),.55,0.0),
  "robe_dark":((.008,.013,.026,1),.65,0.0),
  "thread":((.72,.44,.12,1),.42,.25),
  "silk":((.73,.65,.46,1),.55,0.0),
  "hair":((.013,.021,.037,1),.37,0.0),
  "hair_high":((.033,.060,.10,1),.34,0.0),
  "gold":((.76,.46,.12,1),.30,.72),
  "bronze":((.31,.18,.055,1),.43,.65),
  "jade":((.055,.35,.25,1),.32,.10),
  "iris":((.43,.19,.035,1),.33,0.0),
  "steel":((.43,.52,.64,1),.30,.72),
  "steel_ridge":((.70,.78,.86,1),.28,.68),
 }
 applied={}
 for name,(color,rough,metal) in palette.items():
  if material_set(name,color,rough,metal):applied[name]={"color":list(color),"roughness":rough,"metallic":metal}
 # Test a small chibi proportion correction coherently across existing head pieces.
 # This is an experiment, not an approved character ratio. All weapons/body remain untouched.
 head_prefixes=("Sculpted face and cranium","Ear ","Almond sclera ","Warm iris ","Pupil ","Eye reflection ","Upper eyelash ","Sculpted eyebrow ","Inner ear ","Small stylized nose","Gentle mouth","Sculpted continuous combed hair cap","Broad sculpted swept fringe ","Tapered temple lock ","Topknot","Wide flowing back hair ","Central swept hair curtain","Crown jade inlay","Jade hairpin","Hairpin jade finial")
 head_objects=[o for o in meshes if o.name.startswith(head_prefixes)]
 assert face in head_objects and len(head_objects)>=20,"AT10 head parts mismatch"
 nlo,nhi=bounds_objects([bpy.data.objects["Neck"]])
 pivot=(nlo+nhi)*.5;pivot.z=nhi.z
 factor=1.08
 transform=Matrix.Translation(pivot)@Matrix.Scale(factor,4)@Matrix.Translation(-pivot)
 matrices={o.name:transform@o.matrix_world.copy() for o in head_objects}
 def depth(o):
  n=0
  while o.parent is not None:n+=1;o=o.parent
  return n
 for o in sorted(head_objects,key=depth):
  o.matrix_world=matrices[o.name]
  bpy.context.view_layer.update()
 blo,bhi=bounds_objects([face])
 metadata["research_ab"].update({"premium_palette":applied,"head_scale_experiment":factor,"head_pivot_world":list(pivot),"head_parts":[o.name for o in head_objects],"face_height_after":bhi.z-blo.z,"body_height_after":scene_bounds()[1].z-anchor.z})
 assert abs((bhi.z-blo.z)/(fhi.z-flo.z)-factor)<.01,"head transform measurement mismatch"
 research_camera()
 for i in range(4):render("compare_premium_%02d"%i,"RESEARCH_AB_PREMIUM",angle=pi/4+i*pi/2,elevation=math.radians(22),anchor=anchor,relative_lights=True)
 bpy.ops.wm.save_as_mainfile(filepath=str((out/"AT10_research_variant.blend").resolve()),compress=True)
write_receipt()
print("LAB_REAL_BLENDER_COMPLETE",ident,metadata["animation_status"],flush=True)
