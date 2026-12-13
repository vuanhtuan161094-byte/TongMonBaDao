#!/usr/bin/env python3
"""KK-R2: editable mine cutaway geometry on the exact Imperial R1 parcel.
Offline source production. Never edit the original .blend, route receipt,
canonical map, economy or Save. A new geometry check is not gameplay proof.
blender -b R1.blend -t 4 --python-exit-code 1 --python this.py -- LIVING OUT
"""
import bpy, hashlib, json, math, random, sys
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from bpy_extras.object_utils import world_to_camera_view

ROOT=Path(__file__).resolve().parent
LIVING,OUT=map(Path,sys.argv[sys.argv.index("--")+1:])
OUT.mkdir(parents=True,exist_ok=True)
SOURCE=Path(bpy.data.filepath)
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def load(p):return json.loads(Path(p).read_text(encoding="utf-8"))
SOURCE_HASH="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
MANIFEST_HASH="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
assert sha(SOURCE)==SOURCE_HASH and sha(LIVING/"complete_manifest.json")==MANIFEST_HASH
manifest=load(LIVING/"complete_manifest.json")
plan_path=ROOT/"imperial_technical_plan.json"
assert sha(plan_path)=="429e081c5c063a598e5ee1121770092f92da2f30d5b9e97a93082e047ed9626f"
plan=load(plan_path)
plot=plan["plots"]["mining"]
assert plan["grid"]==[184,160] and plot["placement"]["origin"]==[154,-130,0.32]
ox,oy,oz=map(float,plot["placement"]["origin"])
assert sha(LIVING/"worker_slots.json")==manifest["worker_slots"]["sha256"]
source_slots=load(LIVING/"worker_slots.json")["roles"]["mining"]
assert len(source_slots)==5
source_feature=manifest["reused_features"]["mine"]
assert source_feature["zone"]=="mining"
feature_names=set(source_feature["members"])
common_names=set(manifest["groups"]["common_mining"]["members"])
assert not feature_names & common_names
source_collection=bpy.data.collections["CI261_mining"]
original_mine={o.name:o for o in source_collection.objects if o.type=="MESH"}
assert set(original_mine)==feature_names|common_names
original=list(bpy.context.scene.objects)
source_visibility={o.name:o.hide_render for o in original}
scene=bpy.context.scene
rot=scene.camera.rotation_euler.to_matrix()
right,up,toward=(rot@Vector(a) for a in [(1,0,0),(0,1,0),(0,0,1)])
# Local coordinates are the exact original parcel axes, not a V4 grid.
# Excavation replaces only the selected feature in the proposed OPEN state.
# The CLOSED state uses the unmodified original source, including its shell.
candidate=bpy.data.collections.new("KK_R2_MINE_INTERIOR")
scene.collection.children.link(candidate)
new_objects=[]
walkables=[]
rng=random.Random(436)
def point(x,y,z):return Vector((ox+x,oy+y,oz+z))
def finish(o,name,mat):
    o.name=name
    for c in list(o.users_collection):c.objects.unlink(o)
    candidate.objects.link(o)
    o.data.materials.append(mat)
    new_objects.append(o)
    return o
def material(name,color,metal=0.0,rough=.72,emission=0.0):
    m=bpy.data.materials.new("KK_"+name);m.diffuse_color=(*color,1)
    m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value=(*color,1)
    bs.inputs["Metallic"].default_value=metal
    bs.inputs["Roughness"].default_value=rough
    if emission:
        ec=bs.inputs.get("Emission Color") or bs.inputs.get("Emission")
        es=bs.inputs.get("Emission Strength")
        if ec:ec.default_value=(*color,1)
        if es:es.default_value=emission
    return m
stone=material("slate",(.115,.158,.17))
slate=material("floor",(.205,.245,.25))
edge=material("dressed_stone",(.30,.34,.33))
dark=material("basalt",(.068,.10,.115))
strata=material("strata",(.15,.21,.22))
wood=material("dark_timber",(.16,.077,.039))
wood_top=material("timber_edge",(.31,.168,.075))
metal=material("antique_brass",(.47,.29,.10),.65,.34)
iron=material("rail",(.22,.27,.29),.70,.39)
amber=material("lantern",(.95,.46,.075),0,.35,.75)
ore_materials={
 "thanh_thiet":material("iron_vein",(.22,.49,.50),.55,.38,.08),
 "ore_r01_c2":material("pale_vein",(.52,.68,.75),.38,.27,.13),
 "huyen_thiet":material("dark_vein",(.18,.095,.34),.58,.33,.10),
 "ore_r02_c2":material("amber_vein",(.74,.39,.095),.45,.34,.12)}
# Visual differentiation only: canonical IDs, unlocks and output unchanged.
def cube(name,x,y,z,sx,sy,sz,mat,bevel=0.0,walk=False):
    bpy.ops.mesh.primitive_cube_add(size=1,location=point(x,y,z))
    o=bpy.context.object;o.dimensions=(sx,sy,sz)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    finish(o,"KK_"+name,mat)
    if bevel:
        mod=o.modifiers.new("Stone edge","BEVEL");mod.width=bevel;mod.segments=2
    if walk:walkables.append(o)
    return o
def rock(name,x,y,z,r,h,mat,seed):
    rd=random.Random(seed);n=7
    a=[i*2*math.pi/n for i in range(n)]
    radii=[r*rd.uniform(.73,1.0) for _ in a]
    vertices=[(rr*math.cos(t)*s,rr*math.sin(t)*s,zz)
              for s,zz in [(0.78,0),(1,h*.31),(.60,h*.82)] for rr,t in zip(radii,a)]
    vertices.append((r*.10,-r*.12,h))
    faces=[tuple(reversed(range(n)))]
    for j in range(2):
        for i in range(n):
            k=(i+1)%n;faces.append((j*n+i,j*n+k,(j+1)*n+k,(j+1)*n+i))
    faces.extend((2*n+i,2*n+(i+1)%n,3*n) for i in range(n))
    mesh=bpy.data.meshes.new("KK_"+name);mesh.from_pydata(vertices,[],faces);mesh.update()
    o=bpy.data.objects.new("KK_"+name,mesh);candidate.objects.link(o)
    o.location=point(x,y,z);o.data.materials.append(mat);new_objects.append(o)
    return o
def crystal(name,x,y,z,r,h,mat,lean=0):
    n=6;verts=[]
    for height,radius,offset in [(0,r*.67,0),(h*.34,r,lean*.34),(h*.82,r*.77,lean*.82)]:
        verts.extend((radius*math.cos(i*math.tau/n)+offset,radius*math.sin(i*math.tau/n),height) for i in range(n))
    verts.append((lean,0,h));faces=[tuple(reversed(range(n)))]
    for j in range(2):
        for i in range(n):
            k=(i+1)%n;faces.append((j*n+i,j*n+k,(j+1)*n+k,(j+1)*n+i))
    faces.extend((2*n+i,2*n+(i+1)%n,3*n) for i in range(n))
    mesh=bpy.data.meshes.new("KK_"+name);mesh.from_pydata(verts,[],faces);mesh.update()
    o=bpy.data.objects.new("KK_"+name,mesh);candidate.objects.link(o);o.location=point(x,y,z)
    o.data.materials.append(mat);new_objects.append(o);return o
# Sectioned quarry floor: level shared walkable surface, carved retaining
# walls on the far side, low foreground retaining walls for camera clearance.
# World placement stays within original central mine feature.
floor_z=.42
# CI437 OPEN/DETAIL: the old landing overlapped the main floor by .30
# source units at exactly the same Z, producing a black seam. Use one
# manifold extrusion with a continuous entrance tongue, not two coplanar slabs.
outline=[(-8.4,3.9),(-2.0,3.9),(-2.0,3.2),(2.0,3.2),(2.0,3.9),(8.4,3.9),(8.4,17.9),(-8.4,17.9)]
n=len(outline)
verts=[tuple(point(x,y,z)) for z in (.06,floor_z) for x,y in outline]
faces=[tuple(reversed(range(n))),tuple(range(n,n*2))]
faces.extend((i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n))
floor_mesh=bpy.data.meshes.new("KK_continuous_floor")
floor_mesh.from_pydata(verts,[],faces);floor_mesh.update()
floor=bpy.data.objects.new("KK_continuous_floor_and_landing",floor_mesh)
candidate.objects.link(floor)
floor.data.materials.append(slate)
new_objects.append(floor);walkables.append(floor)
# Verify closed manifold edge incidence, not just the visual seam.
from collections import Counter
edges=Counter(tuple(sorted((face[i],face[(i+1)%len(face)]))) for face in faces for i in range(len(face)))
assert all(v==2 for v in edges.values()), "KK floor must be one closed solid"
# Floor patterns are below the walking surface; do not add invisible obstacles.
for side in (-1,1):
    cube("low_cut_edge",side*8.04,10.9,.58,.52,13.8,.32,edge,.055)
    for i in range(6):
        yy=5.0+i*2.2
        h=2.6+(.35*(i%3)) if side==-1 else .65+.13*(i%3)
        rock("section_rock",side*7.4,yy,floor_z,.85,h,stone if i%2==0 else strata,200+i+side*50)
    for j in range(5):
        # Side timber braces outside all route envelopes.
        yy=5.6+j*2.5
        height=2.8 if side==-1 else .78
        cube("side_support",side*7.1,yy,floor_z+height/2,.30,.34,height,wood,.025)
        cube("support_foot",side*7.1,yy,floor_z+.11,.57,.60,.22,dark,.035)
        cube("support_cap",side*7.1,yy,floor_z+height,.43,.47,.15,wood_top,.025)
        if side==-1:
            cube("lantern_mount",side*6.8,yy,floor_z+1.8,.20,.30,.20,metal,.02)
            cube("lantern_body",side*6.65,yy,floor_z+1.62,.27,.27,.38,amber,.04)
            cube("lantern_top",side*6.65,yy,floor_z+1.86,.39,.39,.08,metal,.025)
    cube("side_rail_foot",side*6.9,10.9,floor_z+.055,.13,12.5,.11,iron,.012)
for i in range(7):
    x=-6.8+i*2.25
    rock("rear_quarry_face",x,17.0,floor_z,1.4,2.5+(.47*(i%3)),dark if i%2==0 else stone,320+i)
    cube("rear_retaining_block",x,16.73,floor_z+.32,2.1,.55,.64,edge,.05)
# Two central timber hoist frames at the far end, outside the clear work aisle.
for side in (-1,1):
    for dx in (-.67,.67):
        cube("hoist_post",side*4.3+dx,16.3,floor_z+1.05,.23,.23,2.1,wood,.025)
    cube("hoist_beam",side*4.3,16.3,floor_z+2.16,1.82,.42,.32,wood_top,.045)
    cube("ore_bin",side*4.3,16.55,floor_z+.32,1.25,.82,.64,wood,.04)
    for dx in (-.43,.43):
        cube("bin_band",side*4.3+dx,16.55,floor_z+.32,.065,.89,.70,metal,.01)
# Ten physical art stations, not an increase in gameplay slot capacity.
# The original four ore IDs are used as appearance keys. No new ore source.
anchors=[];routes=[]
ore_ids=list(ore_materials)
for row in range(5):
    yy=5.4+row*2.35
    for col,side in enumerate((-1,1)):
        sid="mine_station_%02d"%(row*2+col+1)
        ore=ore_ids[(row+col)%len(ore_ids)]
        mat=ore_materials[ore]
        x=side*5.45
        h=.73 if side==1 else 1.12
        rock(sid+"_host",x,yy,floor_z,1.08,h,stone,400+row*3+col)
        for k,(dx,dy,rr,hh) in enumerate([(-.42,-.21,.26,.60),(.08,.28,.30,.86),(.45,-.24,.20,.49)]):
            crystal(sid+"_vein_"+str(k),x+dx,yy+dy,floor_z+.28,rr,hh*(.78 if side==1 else 1.0),mat,side*.10)
        # Tool stand and ore samples beside, not on, the work route.
        cube(sid+"_sample_tray",side*6.5,yy+.5,floor_z+.15,.60,.50,.30,wood,.03)
        crystal(sid+"_sample",side*6.5,yy+.5,floor_z+.30,.12,.26,mat)
        foot=point(side*3.25,yy,floor_z)
        anchors.append({"id":sid,"xyz":[foot.x,-foot.y,foot.z],"local":[side*3.25,yy,floor_z],"ore_appearance":ore,
                        "facing":"left" if side==-1 else "right","status":"ART_ANCHOR_NOT_CANONICAL_JOB"})
        routes.append({"id":"aisle_to_"+sid,"waypoints_local":[[0,3.45,floor_z],[0,4.3,floor_z],[0,yy,floor_z],[side*3.25,yy,floor_z]]})
# Render registration and verification use real evaluated triangles.
# Include any original common mining object overlapping the new work envelope.
bpy.context.view_layer.update()
def bounds(o):
    pts=[o.matrix_world@Vector(v) for v in o.bound_box]
    return tuple(min(v[i] for v in pts) for i in range(3)),tuple(max(v[i] for v in pts) for i in range(3))
# CI437 CONTEXT: the historical feature selection window cut through both
# side hoists. The central portal is at local x=0; the two hoists are at
# local x=+/-13.6. Preserve feature-owned hoist pieces with common scenery.
# No broad name-only deletion: classify only the already locked members.
roof_parts=("curving hip seam","Natural split mountain stone","curved glazed roof",
            "eave edge","glazed tile ribs","bronze ridge pearl","ridge ornament",
            "round timber","upturned ridge fin","gilded upturned eave","ridge cap")
retained_feature=set()
for name in feature_names:
    ob=original_mine[name];lo,hi=bounds(ob)
    mid_x=(lo[0]+hi[0])/2-ox
    if name.startswith(roof_parts) and not name.startswith("Natural split mountain stone") and abs(mid_x)>8.0:
        retained_feature.add(name)
# The four round timber members belong to the side hoists, never the portal.
timbers={n for n in feature_names if n.startswith("round timber")}
assert len(timbers)==4 and timbers<=retained_feature
assert any((sum(bounds(original_mine[n])[i][0] for i in (0,1))/2-ox)<-8 for n in retained_feature)
assert any((sum(bounds(original_mine[n])[i][0] for i in (0,1))/2-ox)>8 for n in retained_feature)
replacement_names=feature_names-retained_feature
assert retained_feature and replacement_names and not retained_feature&replacement_names
assert replacement_names|retained_feature==feature_names
assert all(name in replacement_names for name in feature_names if name.startswith(("mine shadow portal","mine stone buttress","mine heavy lintel","cut quarry terrace","Natural split mountain stone")))
open_preserved=common_names|retained_feature
near_common=[]
for name in open_preserved:
    o=original_mine[name];lo,hi=bounds(o)
    if hi[0]>=ox-8.5 and lo[0]<=ox+8.5 and hi[1]>=oy+3.1 and lo[1]<=oy+18 and hi[2]>=oz+.3:
        near_common.append(o)
def bvh(objects):
    dg=bpy.context.evaluated_depsgraph_get();verts=[];faces=[];owners=[]
    for o in objects:
        ev=o.evaluated_get(dg);mesh=ev.to_mesh()
        try:
            off=len(verts);verts.extend(tuple(ev.matrix_world@v.co) for v in mesh.vertices)
            mesh.calc_loop_triangles()
            for tri in mesh.loop_triangles:
                faces.append(tuple(off+i for i in tri.vertices));owners.append(o.name)
        finally:ev.to_mesh_clear()
    return BVHTree.FromPolygons(verts,faces,all_triangles=True),owners
tree,owners=bvh(new_objects+near_common)
walk_names={o.name for o in walkables}
radius=.24;body_height=1.6
def support(p):
    origin=p+Vector((0,0,.4))
    hit,norm,idx,dist=tree.ray_cast(origin,Vector((0,0,-1)),.8)
    return hit is not None and owners[idx] in walk_names and norm.z>.9 and abs(hit.z-p.z)<.025
def clearance(p):
    offsets=[(0,0),(.24,0),(-.24,0),(0,.24),(0,-.24)]
    if not all(support(p+Vector((dx,dy,0))) for dx,dy in offsets):return False
    # Body-height and horizontal eight-direction capsule-envelope probes.
    for dx,dy in offsets:
        q=p+Vector((dx,dy,.05))
        if tree.ray_cast(q,Vector((0,0,1)),body_height-.05)[0] is not None:return False
    for h in (.24,.60,1.1,1.5):
        q=p+Vector((0,0,h))
        for i in range(8):
            t=i*math.tau/8
            if tree.ray_cast(q,Vector((math.cos(t),math.sin(t),0)),radius)[0] is not None:return False
    return True
def camera_clear(p):
    for h in (.5,1.15):
        q=p+Vector((0,0,h))+toward*.025
        if tree.ray_cast(q,toward,50)[0] is not None:return False
    return True
for a in anchors:
    p=point(*a["local"])
    a["foot_and_body_clear"]=clearance(p)
    a["camera_clear"]=camera_clear(p)
    a["status"]="SOURCE_CLEAR" if a["foot_and_body_clear"] and a["camera_clear"] else "HOLD_GEOMETRY"
for route in routes:
    checks=[]
    for a,b in zip(route["waypoints_local"],route["waypoints_local"][1:]):
        count=max(1,math.ceil(math.dist(a,b)/.10))
        for j in range(count+1):
            v=Vector(a).lerp(Vector(b),j/count)
            checks.append({"local":list(v),"clear":clearance(point(*v))})
    route["sample_count"]=len(checks)
    route["blocked"]=[r["local"] for r in checks if not r["clear"]]
    route["status"]="SOURCE_CLEAR" if not route["blocked"] else "HOLD_GEOMETRY"
# Every authored mesh stays within the original mining parcel. All original
# transforms/meshes remain untouched; no terrain or route manifest overwritten.
for o in new_objects:
    lo,hi=bounds(o)
    assert 132<=lo[0]<=hi[0]<=176 and -149<=lo[1]<=hi[1]<=-111,(o.name,lo,hi)
assert len(anchors)==len(routes)==10
receipt={"schema":"tmb.mining.architecture.r2","status":"SOURCE_CANDIDATE_NOT_RUNTIME",
         "source_sha256":SOURCE_HASH,"complete_manifest_sha256":MANIFEST_HASH,
         "source_feature_members":sorted(feature_names),"preserved_common_members":sorted(common_names),
         "open_retained_feature_members":sorted(retained_feature),"open_replacement_members":sorted(replacement_names),
         "entry_floor":{"single_manifold_solid":True,"outline_local":outline,"first_route_y":3.45,"previous_route_y":4.3},
         "local_origin_blender":[ox,oy,oz],"parcel":plot["rect"],"native_projection":[25,13],
         "new_meshes":len(new_objects),"existing_exterior_slots":source_slots,
         "candidate_anchors":anchors,"candidate_routes":routes,
         "near_common_collision_objects":sorted(o.name for o in near_common),
         "probe_radius":radius,"body_height":body_height,"route_spacing_max":.10,
         "clear_anchors":sum(a["status"]=="SOURCE_CLEAR" for a in anchors),
         "clear_routes":sum(a["status"]=="SOURCE_CLEAR" for a in routes),
         "renders":{},"limits":["OPEN is proposed new cutaway geometry; CLOSED is the original locked quarry feature.",
         "Candidate routes include the continuous entrance landing and local aisle only. No connection to the existing certified exterior/warehouse network or worker capacity granted.",
         "OPEN geometry layer excludes original hoist fragments; the context preserves them. Future runtime staging must retain both side hoists as original objects using the explicit replacement and retained lists.",
         "Four appearance keys are illustrative new material samples, not gameplay nodes or availability claims.",
         "Ray probes are evaluated-mesh source evidence, not full continuous swept collision, actual Godot navigation, or hand contact.",
         "No runtime activation, Save, economy, or map registration changes."]}
def dump():
    (OUT/"mining_architecture_receipt.json").write_text(json.dumps(receipt,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
dump()
# Export actual independent 3D geometry, not a painted room or a flattened map.
bpy.ops.object.select_all(action="DESELECT")
for o in new_objects:o.select_set(True)
bpy.context.view_layer.objects.active=new_objects[0]
model=OUT/"Imperial_Mine_R2.glb"
bpy.ops.export_scene.gltf(filepath=str(model),export_format="GLB",use_selection=True,export_apply=True)
assert model.stat().st_size>10000
receipt["model"]={"file":model.name,"sha256":sha(model),"coordinate_system":"Blender source coordinates; glTF Y-up export"}
# Aligned closed/open native layers at 25:13 and a higher-density close-up.
# The old source is kept intact; output is independently addressable.
cam=bpy.data.objects.new("KK_R2_CAMERA",bpy.data.cameras.new("KK_R2_CAMERA"))
scene.collection.objects.link(cam);cam.rotation_euler=rot.to_euler();cam.data.type="ORTHO";cam.data.clip_end=1000;scene.camera=cam
scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.samples=16
scene.cycles.use_denoising=True;scene.cycles.max_bounces=4
scene.render.threads_mode="FIXED";scene.render.threads=4
scene.render.film_transparent=True
scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA";scene.render.resolution_percentage=100
feature=[original_mine[n] for n in feature_names]
pts=[o.matrix_world@Vector(v) for o in feature+new_objects for v in o.bound_box]
def frame(points,ppu):
    xx=[v.dot(right) for v in points];yy=[v.dot(up) for v in points]
    n=max(128,math.ceil((max(max(xx)-min(xx),max(yy)-min(yy))*ppu+100)/64)*64)
    assert n<=4096,n
    scene.render.resolution_x=n;scene.render.resolution_y=n;cam.data.ortho_scale=n/ppu
    cam.location=right*((min(xx)+max(xx))/2)+up*((min(yy)+max(yy))/2)+toward*200
    bpy.context.view_layer.update()
    return n
def px(v):
    q=world_to_camera_view(scene,cam,Vector(v))
    return [q.x*scene.render.resolution_x,(1-q.y)*scene.render.resolution_y]
def render(name,objects,ppu,context=False):
    allowed={o.name for o in objects}
    for o in original:
        if o.type not in {"LIGHT","CAMERA"}:o.hide_render=source_visibility[o.name] or o.name not in allowed
    for o in new_objects:o.hide_render=o.name not in allowed
    bpy.context.view_layer.update()
    n=scene.render.resolution_x
    zero=px((0,0,0));ax=px((1,0,0));ay=px((0,-1,0));factor=ppu/(25*math.sqrt(2))
    assert abs(ax[0]-zero[0]-25*factor)<.07 and abs(ax[1]-zero[1]-13*factor)<.07
    assert abs(ay[0]-zero[0]+25*factor)<.07 and abs(ay[1]-zero[1]-13*factor)<.07
    path=OUT/(name+".png");scene.render.filepath=str(path)
    bpy.ops.render.render(write_still=True)
    assert path.stat().st_size>1000
    receipt["renders"][name]={"file":path.name,"sha256":sha(path),"size":[n,n],"world_zero_px":zero,
                              "pixels_per_source_unit":ppu,"source_context":context}
    dump()
native_ppu=25*math.sqrt(2)
frame(pts,native_ppu)
render("mine_R2_CLOSED_original",feature,native_ppu)
render("mine_R2_OPEN_geometry",new_objects,native_ppu)
detail_pts=[o.matrix_world@Vector(v) for o in new_objects for v in o.bound_box]
frame(detail_pts,native_ppu*1.8)
render("mine_R2_OPEN_detail",new_objects,native_ppu*1.8)
# Same exact parcel with preserved surrounding mining compound for seam review.
context_objects=[original_mine[n] for n in sorted(open_preserved)]+new_objects
context_pts=[o.matrix_world@Vector(v) for o in context_objects for v in o.bound_box]
frame(context_pts,native_ppu)
render("mine_R2_OPEN_context",context_objects,native_ppu,True)
assert sha(SOURCE)==SOURCE_HASH and sha(LIVING/"complete_manifest.json")==MANIFEST_HASH
receipt["source_unchanged"]=True
receipt["complete"]=True
receipt["geometry_gate"]="PASS_SOURCE_PROBES" if receipt["clear_anchors"]==10 and receipt["clear_routes"]==10 else "HOLD_BLOCKED_ANCHORS_OR_ROUTES"
receipt["preserved_side_hoist_feature_count"]=len(retained_feature)
receipt["seam_correction"]="single continuous manifold floor; visual review of revised render required"
dump()
print("KK_R2_ARCHITECTURE_COMPLETE",receipt["new_meshes"],receipt["clear_anchors"],receipt["clear_routes"],receipt["geometry_gate"],flush=True)
# Keep artifact even if a physical route fails. CI must not advertise success.
assert receipt["geometry_gate"]=="PASS_SOURCE_PROBES", "KK_R2 source geometry requires clearance correction"
