"""CF02: sculpt on existing CC0 artist topology; bounded Fuxi reference face conformity.
No generated human primitives, grafted neck, new rig, production wardrobe, or gameplay.
"""
import bpy, math, json, hashlib, sys, pathlib
from mathutils import Vector
from mathutils.bvhtree import BVHTree
body,ref,out=map(pathlib.Path,sys.argv[sys.argv.index("--")+1:]);out.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(body)=="43b1426b76268ee33e0c52cde4d32015bfa509bebc6eb6713e9f4a239d4824ca"
bpy.ops.wm.open_mainfile(filepath=str(body.resolve()))
sc=bpy.context.scene
src=next(o for o in sc.objects if o.type=="MESH" and o.name=="GEO-body_female_realistic")
assert len(src.data.vertices)==10582 and len(src.data.polygons)==10590
eyes=[o for o in sc.objects if o.type=="MESH" and ".eye." in o.name]
assert len(eyes)==2
world=[src.matrix_world@v.co for v in src.data.vertices]
lo=Vector([min(v[i] for v in world) for i in range(3)]);hi=Vector([max(v[i] for v in world) for i in range(3)])
h=hi.z-lo.z;xc=(lo.x+hi.x)/2;yc=-.03267348
offset=Vector((xc,yc,lo.z));base=[v-offset for v in world]
assert 1.60<h<1.68
def smooth(a,b,x):
 t=max(0.,min(1.,(x-a)/(b-a)));return t*t*(3-2*t)
def bump(a,b,c,d,x):return smooth(a,b,x)*(1-smooth(c,d,x))
def bbox(v):return [[min(p[k] for p in v) for k in range(3)],[max(p[k] for p in v) for k in range(3)]]
# Geometry-based proportions: fixed feet, add 58mm gradual leg length, preserve upper limb proportions.
# Narrow waist 5% only in torso, no changes to fingers, knees or pelvic topology.
leg_add=.058
def prop(p):
 t=p.z/h
 leg=smooth(.015,.53,t)
 core=(1-smooth(.13*h,.18*h,abs(p.x)))
 waist=bump(.49,.57,.62,.70,t)*core
 return Vector((p.x*(1-.055*waist),p.y*(1-.025*waist),p.z+leg_add*leg))
propv=[prop(v) for v in base]
# Source head: actual Fuxi OBJ face group, rigid axis conversion and one uniform fitting scale.
rv=[];rf=[];g=""
for l in ref.read_text().splitlines():
 a=l.split()
 if not a:continue
 if a[0]=="v":
  x,y,z=map(float,a[1:4]);rv.append(Vector((x/100,-z/100,y/100)))
 elif a[0]=="g":g=a[1]
 elif a[0]=="f" and g=="face_face":rf.append(tuple(int(x.split("/")[0])-1 for x in a[1:]))
assert len(rv)==8520 and len(rf)==11482
ids=sorted({i for f in rf for i in f});rg=[rv[i] for i in ids];rlo,rhi=map(Vector,bbox(rg))
head=[v for v in base if v.z>h*.875];blo,bhi=map(Vector,bbox(head))
# Align original facial reference to upper-head width and crown; no head replacement.
scale=(bhi.x-blo.x)/(rhi.x-rlo.x)
scale=max(.85,min(1.25,scale))
shift=Vector(((blo.x+bhi.x)/2-scale*(rlo.x+rhi.x)/2,blo.y-scale*rlo.y,bhi.z-scale*rhi.z))
aligned=[v*scale+shift for v in rv]
bvh=BVHTree.FromPolygons(aligned,rf,all_triangles=True)
# Preserve eyelids, lip seam, ears and neck. Ray-conform cheeks/nose/forehead along front-depth only.
adj=[set() for _ in base]
for e in src.data.edges:
 i,j=e.vertices;adj[i].add(j);adj[j].add(i)
delta=[0.0]*len(base);mask=[0.0]*len(base)
head_h=bhi.z-blo.z
for i,v in enumerate(base):
 t=(v.z-blo.z)/max(head_h,1e-5)
 front=(1-smooth(blo.y+.025,blo.y+.085,v.y))
 center=1-smooth(.045,.072,abs(v.x))
 reg=bump(.02,.13,.83,.97,t)
 # Keep delicate eye and mouth regions original.
 eyesafe=1-.90*bump(.41,.49,.58,.65,t)*bump(.010,.017,.040,.049,abs(v.x))
 lipsafe=1-.85*bump(.08,.17,.26,.34,t)*(1-smooth(.018,.035,abs(v.x)))
 w=front*center*reg*eyesafe*lipsafe
 if v.z<h*.875 or w<.01:continue
 hit,normal,_,dist=bvh.ray_cast(Vector((v.x,blo.y-.4,v.z)),Vector((0,1,0)),.65)
 if hit is None:continue
 d=max(-.007,min(.007,hit.y-v.y))
 delta[i]=d*w*.75;mask[i]=w
for k in range(5):
 delta=[(.65*delta[i]+.35*sum(delta[j] for j in adj[i])/len(adj[i])) if mask[i]>.01 and adj[i] else 0. for i in range(len(base))]
# Edge-wise reference displacement limiter: preserve delicate original face topology.
edges=[tuple(e.vertices) for e in src.data.edges]
for iteration in range(24):
 for i,j in edges:
  L=(base[i]-base[j]).length
  if L<1e-8:continue
  lim=.19*L;d=delta[i]-delta[j]
  if abs(d)<=lim:continue
  extra=d-math.copysign(lim,d)
  if mask[i]>.01 and mask[j]>.01:delta[i]-=extra*.5;delta[j]+=extra*.5
  elif mask[i]>.01:delta[i]-=extra
  elif mask[j]>.01:delta[j]+=extra
factor=1.
for i,j in edges:
 L=(base[i]-base[j]).length;d=abs(delta[i]-delta[j])
 if L>1e-8 and d>.19*L:factor=min(factor,.19*L/d)
delta=[d*factor for d in delta]
final=[p+Vector((0,delta[i],0)) for i,p in enumerate(propv)]
# Preserve artist UV, original vertex order and face topology exactly.
mesh=src.data.copy();mesh.name="CF02 preserved artist topology"
eye_data=[(e.name,e.data.copy(),[e.matrix_world@v.co-offset for v in e.data.vertices]) for e in eyes]
for o in list(sc.objects):bpy.data.objects.remove(o,do_unlink=True)
for v,p in zip(mesh.vertices,base):v.co=p
mesh.update()
master=bpy.data.objects.new("CF02_BODY_MASTER_CANDIDATE",mesh);sc.collection.objects.link(master)
master.shape_key_add(name="Basis")
k=master.shape_key_add(name="CF02 proportion sculpt")
for v,p in zip(k.data,propv):v.co=p
k.value=1
k=master.shape_key_add(name="CF02 Fuxi bounded face reference")
for i,v in enumerate(k.data):v.co=base[i]+Vector((0,delta[i],0))
k.value=1
master.hide_render=True;master.hide_set(True)
# Review layer only: opaque matte fitting suit, not an independent sewn garment.
# Smooth chest/pelvis details locally on review copy; editable body master remains intact.
preview=mesh.copy();preview.name="CF02 opaque fitting review geometry"
if preview.shape_keys:
 tmp=bpy.data.objects.new("review",preview);sc.collection.objects.link(tmp)
 tmp.shape_key_clear()
else:
 tmp=bpy.data.objects.new("review",preview);sc.collection.objects.link(tmp)
pv=[v.copy() for v in final]
for k in range(3):
 nxt=[p.copy() for p in pv]
 for i,p in enumerate(pv):
  z=base[i].z/h
  w=(bump(.43,.48,.52,.56,z)+bump(.63,.67,.74,.78,z))*(1-smooth(.07,.16,abs(base[i].x)))
  if w>.01 and adj[i]:
   avg=sum((pv[j] for j in adj[i]),Vector())/len(adj[i]);nxt[i]=p.lerp(avg,min(.6,w*.48))
 pv=nxt
for v,p in zip(preview.vertices,pv):v.co=p
preview.update()
def mat(name,col,rough):
 m=bpy.data.materials.new(name);m.use_nodes=True;b=m.node_tree.nodes.get("Principled BSDF");b.inputs["Base Color"].default_value=(*col,1);b.inputs["Roughness"].default_value=rough;return m
skin=mat("Neutral warm sculpt",(.48,.32,.255),.58);bs=skin.node_tree.nodes.get("Principled BSDF");bs.inputs["Subsurface Weight"].default_value=.07
suit=mat("Opaque slate fitting suit (review only)",(.063,.092,.12),.72)
eyemat=mat("Neutral eye reference",(.25,.24,.22),.34)
# Continuous world-space fitting-review mask; no jagged polygon boundaries.
nt=suit.node_tree;nodes=nt.nodes;links=nt.links;pbs=nodes.get("Principled BSDF")
geo=nodes.new("ShaderNodeNewGeometry");xyz=nodes.new("ShaderNodeSeparateXYZ");links.new(geo.outputs["Position"],xyz.inputs[0])
def op(operation,a,b=None):
 n=nodes.new("ShaderNodeMath");n.operation=operation
 for i,v in enumerate((a,b)):
  if v is None:continue
  if isinstance(v,(int,float)):n.inputs[i].default_value=v
  else:links.new(v,n.inputs[i])
 return n.outputs[0]
X=op("ABSOLUTE",xyz.outputs["X"]);Z=xyz.outputs["Z"]
neck=op("GREATER_THAN",Z,h*.862+leg_add)
wrist=op("GREATER_THAN",op("ADD",X,op("MULTIPLY",op("SUBTRACT",.90,Z),.45)),.35)
wrist=op("MULTIPLY",wrist,op("GREATER_THAN",X,.26))
wrist=op("MULTIPLY",wrist,op("GREATER_THAN",Z,.65))
skinmask=op("MAXIMUM",neck,wrist)
mix=nodes.new("ShaderNodeMixRGB");mix.blend_type="MIX";links.new(skinmask,mix.inputs[0]);mix.inputs[1].default_value=(.063,.092,.12,1);mix.inputs[2].default_value=(.48,.32,.255,1)
links.new(mix.outputs[0],pbs.inputs["Base Color"])
preview.materials.clear();preview.materials.append(suit)
for f in preview.polygons:f.material_index=0;f.use_smooth=True
sub=tmp.modifiers.new("Review surface smoothing","SUBSURF");sub.levels=1;sub.render_levels=2
for name,em,coords in eye_data:
 for v,p in zip(em.vertices,coords):v.co=prop(p)
 em.materials.clear();em.materials.append(eyemat)
 for f in em.polygons:f.use_smooth=True
 o=bpy.data.objects.new(name,em);sc.collection.objects.link(o)
# Technical facts; neck and topology intact, no fabricated premium or skin/rig claim.
ratios=[]
for e in mesh.edges:
 i,j=e.vertices;old=(base[i]-base[j]).length;new=(final[i]-final[j]).length
 if old>1e-7:ratios.append(new/old)
r={"status":"BODY_CANDIDATE_REVIEW_ONLY","source_body_sha256":sha(body),"reference_sha256":sha(ref),"original_vertices":len(base),"original_polygons":len(mesh.polygons),"uv_layers":len(mesh.uv_layers),"head_neck":"continuous original mesh; no cuts or grafts","height_before":h,"height_after":max(v.z for v in final)-min(v.z for v in final),"leg_length_increment":leg_add,"waist_local_x_scale":.945,"face_reference_scale":scale,"face_changed_vertices":sum(abs(d)>1e-6 for d in delta),"face_max_depth_delta":max(map(abs,delta)),"edge_ratio_min":min(ratios),"edge_ratio_max":max(ratios),"review_layer":"continuous opaque fitting mask and smoothed review geometry; not actual separate clothing","limitations":["No hair or finished face/eye texture","No rig or motion","No artistic approval","Reference geometry used for study only"],"renders":[]}
assert len(mesh.vertices)==10582 and len(mesh.polygons)==10590 and len(mesh.uv_layers)>0
assert min(ratios)>.72 and max(ratios)<1.35, (min(ratios),max(ratios))
def save():(out/"receipt.json").write_text(json.dumps(r,indent=2))
save()
# Actual Blender studio renders from one fixed model.
H=r["height_after"];center=Vector((0,0,H*.5))
sc.render.engine="CYCLES";sc.cycles.device="CPU";sc.cycles.samples=24;sc.cycles.use_denoising=True;sc.cycles.max_bounces=5
sc.render.resolution_x=768;sc.render.resolution_y=1100;sc.render.resolution_percentage=100;sc.render.image_settings.file_format="PNG";sc.render.film_transparent=False
sc.world=bpy.data.worlds.new("CF02 studio");sc.world.use_nodes=True;sc.world.node_tree.nodes["Background"].inputs[0].default_value=(.10,.13,.17,1);sc.world.node_tree.nodes["Background"].inputs[1].default_value=.45
sc.view_settings.view_transform="AgX"
def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
for name,p,power,size in [("Key",(-2,-3,3),430,2),("Fill",(2,-2,1.5),200,2.1),("Rim",(1,2,3),550,1.7)]:
 ld=bpy.data.lights.new(name,"AREA");ld.energy=power;ld.shape="DISK";ld.size=size
 o=bpy.data.objects.new(name,ld);sc.collection.objects.link(o);o.location=center+Vector(p);aim(o,center)
floor=mat("Studio floor",(.095,.12,.15),.8)
 # No finite-floor horizon in neutral full-body review
cd=bpy.data.cameras.new("Review camera");cam=bpy.data.objects.new("Review camera",cd);sc.collection.objects.link(cam);sc.camera=cam;cd.type="ORTHO";cd.ortho_scale=H*1.14;cd.clip_end=100
for name,ang in [("CF02_front",0),("CF02_side",90),("CF02_back",180),("CF02_three_quarter",35)]:
 a=math.radians(ang);cam.location=center+Vector((math.sin(a)*5,-math.cos(a)*5,.025));aim(cam,center)
 path=out/(name+".png");sc.render.filepath=str(path);bpy.ops.render.render(write_still=True);r["renders"].append({"name":path.name,"sha256":sha(path)});save()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/"CF02_candidate.blend"));r["blend_sha256"]=sha(out/"CF02_candidate.blend");save()
