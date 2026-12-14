#!/usr/bin/env python3
"""LK09/LK10 B2: author a cutaway from the exact CI272 Imperial workshop.
Run in Blender on the immutable source .blend:
  blender -b TMB_IMPERIAL_TOTAL_ART.blend -t 4 --python-exit-code 1 \
    --python render_forge_physical_b2.py -- LIVING CI291_ROUTES OUT
No gameplay capacity, transaction, Save or geometry changes outside the forge.
The output is a source candidate until the sampled clearance gate and native
Godot consumer both pass. Never use an unverified route as a runtime path.
"""
import hashlib, json, math, sys
from pathlib import Path
from collections import Counter
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from bpy_extras.object_utils import world_to_camera_view

SOURCE_SHA="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
COMPLETE_SHA="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
ROUTES_SHA="5b0d357d80937c183cd11e14a57d6c8784f6f15d5d689c274843f40052bccec1"
RADIUS,HEIGHT,STEP,MAX_SPREAD,MAX_STEP=.24,1.6,.10,.28,.30
FLOOR=1.5
AISLE=-85.55
SOURCE=Path(bpy.data.filepath)
LIVING,ROUTES,OUT=map(Path,sys.argv[sys.argv.index("--")+1:])
OUT.mkdir(parents=True,exist_ok=True)
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def read(p):return json.loads(Path(p).read_text(encoding="utf-8"))
def write(p,v):Path(p).write_text(json.dumps(v,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
assert sha(SOURCE)==SOURCE_SHA and sha(LIVING/"complete_manifest.json")==COMPLETE_SHA and sha(ROUTES)==ROUTES_SHA
manifest=read(LIVING/"complete_manifest.json")
routes=read(ROUTES)
assert manifest["source_blend_sha256"]==SOURCE_SHA and manifest["source_unchanged"]
assert routes["complete"] and len(routes["records"])==58
assert routes["source_blend_sha256"]==SOURCE_SHA and routes["complete_manifest_sha256"]==COMPLETE_SHA
approach=next(r for r in routes["records"] if r["id"]=="approach:forge")
assert approach["status"]=="EVALUATED_SAMPLED_CLEAR" and not approach["holds"]
entry=approach["samples_xyz"][-1]
assert abs(entry[0]-143)<.001 and abs(entry[1]-90.825)<.001 and abs(entry[2]-.875)<.03
scene=bpy.context.scene
oldcam=scene.camera
assert oldcam is not None
bpy.context.view_layer.update()
original=list(scene.objects)
vis={o.name:o.hide_render for o in original}
features=set(manifest["reused_features"]["forge"]["members"])
common=set(manifest["groups"]["common_manufacturing"]["members"])
assert len(features)==235 and not features&common
arch={o.name:o for o in original if o.type=="MESH"}
assert features<=arch.keys() and common<=arch.keys()
feature=[arch[n] for n in sorted(features)]
def bounds(o):
    pts=[o.matrix_world@Vector(v) for v in o.bound_box]
    return [min(v[i] for v in pts) for i in range(3)],[max(v[i] for v in pts) for i in range(3)]
def near(o):
    lo,hi=bounds(o)
    return hi[0]>=134 and lo[0]<=152 and hi[1]>=-93 and lo[1]<=-78 and hi[2]>=.0
assert sum(1 for o in feature if o.name.startswith("marble hall threshold"))==1
threshold=next(o for o in feature if o.name.startswith("marble hall threshold"))
lo,hi=bounds(threshold)
assert abs(hi[2]-FLOOR)<.02 and lo[0]<137 and hi[0]>149 and lo[1]<-89.3 and hi[1]>-81.7

# Only the OPEN layer is cut away. CLOSED still uses every original feature
# member and original transform. Keep the real podium, west/rear enclosure,
# exterior kiln bodies and both chimney silhouettes.
base_prefix=("raised hall podium","projecting marble podium cornice","marble hall threshold",
             "balustrade square foot","carved marble post","post cornice","carved finial")
kiln_prefix=("kiln ","tall furnace chimney","chimney cap","furnace reinforced bronze hoop")
roof_prefix=("curved glazed roof","curving hip seam","glazed tile ribs","ridge cap","ridge ornament",
             "upturned ridge fin","bronze ridge pearl","eave edge","gilded upturned eave","dougong bracket",
             "continuous main lintel","return lintel","gold frieze","capital")
def retain(o):
    n=o.name
    if n.startswith(base_prefix+kiln_prefix):return True
    if n.startswith(roof_prefix+("Dressed stone entrance stair","grand double doors","golden door divider","door brass bosses","silk lantern")):return False
    lo,hi=bounds(o);x=(lo[0]+hi[0])/2;y=(lo[1]+hi[1])/2
    # Preserve rear and far-side structure. Camera looks from +X/-Y.
    return y>=-83.22 or (x<=138.35 and y>=-88.3)
kept=[o for o in feature if retain(o)]
removed=[o for o in feature if not retain(o)]
assert set(o.name for o in kept)|set(o.name for o in removed)==features
assert not set(o.name for o in kept)&set(o.name for o in removed)
assert threshold in kept and len(removed)>50
collection=bpy.data.collections.new("LK_B2_PHYSICAL_FORGE")
scene.collection.children.link(collection)
props=[]
walks={threshold.name}
def mat(name,color,rough=.62,metal=0.,glow=0.,pattern="grain",tones=None):
    m=bpy.data.materials.new("LK_B2_"+name);m.diffuse_color=(*color,1);m.use_nodes=True
    p=m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value=(*color,1)
    p.inputs["Metallic"].default_value=metal
    p.inputs["Roughness"].default_value=rough
    if glow:
        p.inputs["Emission Color"].default_value=(*color,1)
        p.inputs["Emission Strength"].default_value=glow
    # FA01: world-space material detail remains a shader, not displacement.
    n=m.node_tree.nodes;links=m.node_tree.links
    pos=n.new("ShaderNodeNewGeometry").outputs["Position"]
    grain=n.new("ShaderNodeVectorMath");grain.operation="MULTIPLY"
    grain.inputs[1].default_value=(2.4,17.,3.5) if pattern=="wood" else ((11.,11.,2.) if pattern=="lacquer" else (1.,1.,1.))
    links.new(pos,grain.inputs[0])
    noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=8 if pattern!="wood" else 3
    noise.inputs["Detail"].default_value=3;noise.inputs["Roughness"].default_value=.72
    links.new(grain.outputs["Vector"],noise.inputs["Vector"])
    palette=n.new("ShaderNodeValToRGB")
    dark,light=tones or (tuple(v*.58 for v in color),tuple(min(1.,v*1.28) for v in color))
    palette.color_ramp.elements[0].position=.22;palette.color_ramp.elements[0].color=(*dark,1)
    palette.color_ramp.elements[1].position=.79;palette.color_ramp.elements[1].color=(*light,1)
    links.new(noise.outputs["Fac"],palette.inputs["Fac"])
    color_out=palette.outputs["Color"];height_out=noise.outputs["Fac"]
    if pattern=="floor":
        tiles=n.new("ShaderNodeTexBrick");tiles.offset=.5;tiles.offset_frequency=2
        tiles.inputs["Scale"].default_value=1.
        tiles.inputs["Brick Width"].default_value=1.12;tiles.inputs["Row Height"].default_value=.82
        tiles.inputs["Mortar Size"].default_value=.022;tiles.inputs["Mortar Smooth"].default_value=.006
        tiles.inputs["Color1"].default_value=(*dark,1);tiles.inputs["Color2"].default_value=(*light,1)
        tiles.inputs["Mortar"].default_value=(.105,.135,.125,1)
        links.new(pos,tiles.inputs["Vector"])
        mix=n.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";mix.inputs[0].default_value=.28
        links.new(tiles.outputs["Color"],mix.inputs[1]);links.new(palette.outputs["Color"],mix.inputs[2])
        color_out=mix.outputs[0]
        # A negative micro-bevel in the mortar, still exactly the same mesh.
        height_out=tiles.outputs["Fac"]
    elif pattern=="paper":
        rulings=n.new("ShaderNodeTexWave");rulings.wave_type="BANDS";rulings.bands_direction="X"
        rulings.inputs["Scale"].default_value=10.;rulings.inputs["Distortion"].default_value=.18
        links.new(pos,rulings.inputs["Vector"])
        ink=n.new("ShaderNodeValToRGB");ink.color_ramp.elements[0].position=.08;ink.color_ramp.elements[0].color=(.14,.20,.17,1)
        ink.color_ramp.elements[1].position=.17;ink.color_ramp.elements[1].color=(.74,.58,.30,1)
        links.new(rulings.outputs["Fac"],ink.inputs["Fac"]);color_out=ink.outputs["Color"]
    links.new(color_out,p.inputs["Base Color"])
    if glow:links.new(color_out,p.inputs["Emission Color"])
    bump=n.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.23 if pattern=="floor" else .19
    bump.inputs["Distance"].default_value=.026 if pattern=="floor" else .018
    bump.invert=pattern=="floor"
    links.new(height_out,bump.inputs["Height"]);links.new(bump.outputs["Normal"],p.inputs["Normal"])
    return m
stone=mat("worked basalt",(.19,.23,.22),.81,tones=((.10,.13,.12),(.32,.37,.34)))
wood=mat("oil finished aged rosewood",(.20,.095,.043),.52,pattern="wood",tones=((.055,.023,.012),(.31,.145,.052)))
edge=mat("antique engraved bronze",(.47,.28,.10),.34,.72,tones=((.20,.095,.025),(.68,.43,.17)))
steel=mat("tempered steel",(.25,.31,.33),.28,.82,tones=((.075,.11,.14),(.47,.57,.59)))
hot=mat("heterogeneous live embers",(.72,.12,.018),.67,0.,2.1,tones=((.08,.013,.004),(.95,.28,.035)))
coal=mat("charcoal",(.035,.033,.027),.96,tones=((.014,.012,.01),(.10,.076,.044)))
paper=mat("ruled parchment",(.65,.49,.25),.85,pattern="paper")
water=mat("blue green quench water",(.065,.17,.16),.23,.12)
floor_mat=mat("honed green grey stone tiles",(.34,.39,.34),.71,pattern="floor",tones=((.29,.34,.30),(.51,.55,.47)))
panel_mat=mat("deep jade lacquered screen",(.045,.115,.10),.52,pattern="lacquer",tones=((.014,.040,.036),(.095,.19,.15)))
pillar_mat=mat("red lacquered hardwood",(.31,.075,.035),.50,pattern="lacquer",tones=((.11,.026,.013),(.44,.12,.055)))
kiln_mat=mat("heat aged firebrick",(.25,.16,.11),.83,tones=((.09,.065,.05),(.35,.23,.15)))
# Only OPEN gets original-mesh material overrides after the unchanged CLOSED
# reference render. Shared data is copied; no transform, shape or route edits.
def premium_original_surfaces():
    for o in kept:
        name=o.name
        material=None
        if name.startswith(("marble hall threshold",)):material=floor_mat
        elif name.startswith(("raised hall podium","projecting marble podium cornice","carved marble post","carved column plinth","post cornice","balustrade square foot","carved finial","kiln masonry base")):material=stone
        elif name.startswith(("recessed screen","recessed side screen","kiln dark recessed hatch")):material=panel_mat
        elif name.startswith(("golden lattice upright","lattice transom","side transom","side upright","furnace reinforced bronze hoop","kiln copper collar","kiln gilded lintel","chimney cap")):material=edge
        elif name.startswith("round timber"):material=pillar_mat
        elif name.startswith("tall furnace chimney"):material=kiln_mat
        if material is not None:
            o.data=o.data.copy()
            o.data.materials.clear();o.data.materials.append(material)
def finish(o,name,m):
    o.name="LK_B2_"+name
    for c in list(o.users_collection):c.objects.unlink(o)
    collection.objects.link(o);o.data.materials.append(m);props.append(o);return o
def cube(name,x,y,z,w,d,h,m,bevel=.035):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z))
    o=bpy.context.object;o.dimensions=(w,d,h)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bevel:
        b=o.modifiers.new("Physical softened edge","BEVEL");b.width=min(bevel,w/5,d/5,h/5);b.segments=2
        o.modifiers.new("Weighted corner normals","WEIGHTED_NORMAL")
    return finish(o,name,m)
def cyl(name,x,y,z,r,h,m,n=24):
    bpy.ops.mesh.primitive_cylinder_add(vertices=n,radius=r,depth=h,location=(x,y,z))
    return finish(bpy.context.object,name,m)
def mesh(name,vertices,faces,m):
    data=bpy.data.meshes.new("LK_B2_"+name);data.from_pydata(vertices,[],faces);data.update()
    o=bpy.data.objects.new("LK_B2_"+name,data);collection.objects.link(o);o.data.materials.append(m);props.append(o);return o

# An OPEN-only solid stone ramp connects the exact CI291 approach endpoint
# to the original threshold. A flat entry lip prevents the first foot ring
# from straddling a gap. No original exterior is replaced in CLOSED.
# CI469: all five entry routes hit the original threshold bevel at
# y=-89.1526316. Extend the ramp over the bevel by 0.75 m, keeping
# the landing slightly above the original floor to avoid coincident faces.
# Preserve the CI291 entry, original CLOSED geometry and every probe limit.
sections=[(-91.18,.880),(-90.825,.880),(-89.40,FLOOR+.025),(-88.65,FLOOR+.025)]
verts=[]
for y,z in sections:verts += [(141.45,y,.79),(144.55,y,.79),(141.45,y,z),(144.55,y,z)]
end=(len(sections)-1)*4
faces=[(0,2,3,1),(end,end+1,end+3,end+2)]
for i in range(len(sections)-1):
    j=i*4;k=j+4
    faces += [(j,k,k+2,j+2),(j+1,j+3,k+3,k+1),(j,j+1,k+1,k),(j+2,k+2,k+3,j+3)]
ramp=mesh("entry stone ramp",verts,faces,stone)
# Correct outward normals for the closed manifold.
import bmesh
bm=bmesh.new();bm.from_mesh(ramp.data);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(ramp.data);bm.free()
walks.add(ramp.name)

def table(prefix,x,y,w=1.75,d=.72,h=.72):
    for dx in (-w*.40,w*.40):
        for dy in (-d*.32,d*.32):
            cube(prefix+" leg",x+dx,y+dy,FLOOR+h*.42,.14,.14,h*.84,wood)
    cube(prefix+" work surface",x,y,FLOOR+h,w,d,.13,wood)
    cube(prefix+" brass edge",x,y-d*.50,FLOOR+h,.95*w,.04,.10,edge)
    return FLOOR+h+.065
def anvil(prefix,x,y):
    cyl(prefix+" timber stump",x,y,FLOOR+.29,.32,.58,wood)
    cube(prefix+" steel foot",x,y,FLOOR+.63,.65,.44,.13,steel)
    cube(prefix+" waist",x,y,FLOOR+.76,.38,.30,.22,steel)
    cube(prefix+" striking face",x,y,FLOOR+.92,.92,.40,.13,steel)
    mesh(prefix+" horn",[(x+.45,y-.19,FLOOR+.86),(x+.45,y+.19,FLOOR+.86),(x+.45,y,FLOOR+1.0),(x+.79,y,FLOOR+.92)],[(0,2,1),(0,1,3),(0,3,2),(1,2,3)],steel)
def hearth(prefix,x,y):
    cube(prefix+" stone footing",x,y,FLOOR+.15,1.7,1.03,.30,stone)
    cube(prefix+" forge body",x,y,FLOOR+.47,1.55,.93,.37,stone)
    cube(prefix+" coal bed",x,y,FLOOR+.69,1.25,.68,.09,coal)
    # Irregular charcoal and glowing seams, inside the exact old coal bed.
    for i in range(7):
        for j in range(4):
            phase=i*2.31+j*1.73
            xx=x-.54+i*.18+.024*math.sin(phase)
            yy=y-.25+j*.165+.018*math.cos(phase)
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=1,location=(xx,yy,FLOOR+.747))
            o=bpy.context.object;o.scale=(.085+.018*math.sin(phase),.078+.012*math.cos(phase),.043)
            o.rotation_euler.z=phase
            bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
            finish(o,prefix+" irregular charcoal",hot if (i+2*j)%4==0 else coal)
    for dx in (-.77,.77):cube(prefix+" copper rim",x+dx,y,FLOOR+.72,.08,.95,.13,edge)
    for dy in (-.43,.43):cube(prefix+" bronze retaining lip",x,y+dy,FLOOR+.70,1.43,.052,.075,edge,.01)
    # Recessed dark mouth and trim on the existing front face.
    cube(prefix+" dark firebox door",x,y-.474,FLOOR+.47,.64,.025,.22,coal,.015)
    cube(prefix+" copper latch",x+.17,y-.493,FLOOR+.48,.16,.028,.035,edge,.006)
def vat(prefix,x,y):
    cyl(prefix+" vat",x,y,FLOOR+.25,.37,.5,wood)
    cyl(prefix+" water",x,y,FLOOR+.505,.32,.025,water)
    cyl(prefix+" band",x,y,FLOOR+.18,.38,.055,edge)
    cyl(prefix+" band",x,y,FLOOR+.46,.38,.045,edge)
def ingots(prefix,x,y,z):
    for i in range(3):cube(prefix+" ingot",x+(i-1)*.23,y,z+.045,.17,.30,.09,steel)
# Low foreground furniture allows a real disciple silhouette to remain
# readable at the original 25:13 isometric projection.
hearth("F01 smelting",139.60,-83.72)
vat("F01 quench",140.88,-83.77)
anvil("F02 smith",143.00,-83.72)
z=table("F03 finishing bench",146.35,-83.70)
ingots("F03 finish",146.35,-83.70,z)
# All new props sit inside existing tabletops / anvil footprints.
cube("F03 sharpening block",146.92,-83.73,z+.045,.28,.28,.09,stone,.012)
for i in range(2):
    cube("F03 file handle",145.78+i*.12,-83.93,z+.026,.09,.12,.052,wood,.008)
    cube("F03 steel file",145.78+i*.12,-83.78,z+.023,.043,.23,.046,steel,.004)
z=table("F04 blueprint desk",139.60,-87.47,w=1.6,h=.60)
cube("F04 unmarked plan",139.60,-87.47,z+.012,.64,.42,.018,paper,.002)
roll=cyl("F04 rolled plan",140.16,-87.49,z+.054,.054,.27,paper)
roll.rotation_euler.y=math.pi/2
cube("F04 bound ledger",139.05,-87.53,z+.037,.27,.32,.074,panel_mat,.006)
cube("F04 ledger gold spine",138.932,-87.53,z+.039,.026,.30,.078,edge,.004)
cyl("F04 ink stone",140.13,-87.70,z+.035,.087,.07,stone,16)
cyl("F04 black ink well",140.13,-87.70,z+.073,.051,.01,coal,16)
brush=cube("F04 bamboo brush",139.94,-87.25,z+.019,.25,.028,.038,wood,.005)
brush.rotation_euler.z=.18
anvil("F05 tool maker",146.35,-87.47)
# Toolmaker has a small fixed vise on the rear half of its striking face.
cube("F05 vise base",146.06,-87.43,FLOOR+1.006,.24,.26,.043,steel,.006)
for dy in (-.065,.065):
    cube("F05 vise jaw",146.06,-87.43+dy,FLOOR+1.067,.24,.063,.12,steel,.006)
cube("F05 vise brass screw",146.06,-87.43,FLOOR+1.048,.045,.33,.045,edge,.005)
# Decoration remains inside the approved hall footprint and outside routes.
for x,y in ((138.80,-87.25),(147.04,-83.75)):
    cube("banded material crate",x,y,FLOOR+.20,.45,.42,.40,wood)
    cube("crate strap",x,y,FLOOR+.405,.06,.43,.025,edge)

stations=[
 {"id":"F01","activity":["material"],"label":"Hearth / material refinement","xy":[139.60,-84.98]},
 {"id":"F02","activity":["craft","enhance"],"label":"Anvil / smithing","xy":[143.00,-84.98]},
 {"id":"F03","activity":["enhance","craft"],"label":"Finishing bench","xy":[146.35,-84.98]},
 {"id":"F04","activity":["study"],"label":"Blueprint desk","xy":[139.60,-86.17]},
 {"id":"F05","activity":["craft","enhance"],"label":"Tool maker","xy":[146.35,-86.17]}]
# FA02–05: contact points are the tops of the existing furniture, not new
# feet, work slots, actors or paths. y in the receipt is native-positive.
contacts={"F01":[139.60,83.72,FLOOR+.79],"F02":[143.,83.72,FLOOR+.985],
          "F03":[146.35,83.70,FLOOR+.785],"F04":[139.60,87.47,FLOOR+.685],
          "F05":[146.35,87.47,FLOOR+.985]}
for row in stations:row["contact_xyz"]=contacts[row["id"]]
bpy.context.view_layer.update()
for o in props:
    lo,hi=bounds(o)
    assert 136.45<=lo[0]<=hi[0]<=149.55 and -91.25<=lo[1]<=hi[1]<=-81.5,(o.name,lo,hi)
# Physical probes include all nearby source meshes, retained original
# walls/furnaces, and every new prop; original removed OPEN members excluded.
nearby=[o for o in original if o.type=="MESH" and not vis[o.name] and o.name not in features and near(o)]
open_objs=kept+props
dg=bpy.context.evaluated_depsgraph_get()
verts=[];tris=[];owners=[]
for o in open_objs+nearby:
    e=o.evaluated_get(dg);data=e.to_mesh()
    try:
        off=len(verts);verts.extend(tuple(e.matrix_world@v.co) for v in data.vertices)
        data.calc_loop_triangles()
        for tri in data.loop_triangles:tris.append(tuple(off+i for i in tri.vertices));owners.append(o.name)
    finally:e.to_mesh_clear()
tree=BVHTree.FromPolygons(verts,tris,all_triangles=True)
support_prefix=("raised hall podium","projecting marble podium cornice","marble hall threshold",
                "Imperial stone paving union","landscaped court","local review foundation",
                "Approved 0.5-cell terrain","PLAN_main","PLAN_service","PLAN_external_entries")
ring=[(0,0)]+[(RADIUS*math.cos(i*math.tau/8),RADIUS*math.sin(i*math.tau/8)) for i in range(8)]
down=Vector((0,0,-1));up=Vector((0,0,1))
toward=oldcam.rotation_euler.to_matrix()@up
def floor(x,y):
    top=Vector((x,y,4.2))
    loc,n,idx,_=tree.ray_cast(top,down,5.)
    if loc is None:return None,"no support"
    name=owners[idx]
    if (name not in walks and not name.startswith(support_prefix)) or n.z<.80:return None,name
    return float(loc.z),""
def clear(x,y):
    floors=[floor(x+dx,y+dy) for dx,dy in ring]
    bad=next((reason for z,reason in floors if z is None),None)
    if bad is not None:return None,bad
    z=floors[0][0]
    if max(abs(a[0]-z) for a in floors)>MAX_SPREAD:return None,"foot spread"
    for (dx,dy),(v,_) in zip(ring,floors):
        q=Vector((x+dx,y+dy,max(v,z)+.055))
        hit,n,idx,_=tree.ray_cast(q,up,max(.01,z+HEIGHT-q.z))
        if hit is not None:return None,owners[idx]
    for h in (.35,.8,1.25,1.55):
        for dx,dy in ring[1:]:
            hit,n,idx,_=tree.ray_cast(Vector((x,y,z+h)),Vector((dx,dy,0)).normalized(),RADIUS)
            if hit is not None:return None,owners[idx]
    return z,""
def camera_clear(x,y,z):
    for h in (.55,1.15):
        hit,n,idx,_=tree.ray_cast(Vector((x,y,z+h))+toward*.025,toward,30)
        if hit is not None:return False,owners[idx]
    return True,""
for row in stations:
    x,y=row.pop("xy");z,why=clear(x,y)
    visible,occluder=camera_clear(x,y,z) if z is not None else (False,why)
    row.update(xyz=[x,-y,z],foot_body_clear=z is not None,camera_clear=visible,
               hold=why or occluder,status="SOURCE_CLEAR" if z is not None and visible else "HOLD_GEOMETRY")
def sample_route(id,points):
    sampled=[];holds=[];prev=None
    for a,b in zip(points,points[1:]):
        if math.dist(a,b)<1e-8:continue
        n=max(1,math.ceil(math.dist(a,b)/STEP))
        for i in range(n+1):
            if sampled and i==0:continue
            x=a[0]+(b[0]-a[0])*i/n;y=a[1]+(b[1]-a[1])*i/n
            z,why=clear(x,y)
            if z is None:
                holds.append({"xy":[x,-y],"reason":why});prev=None;continue
            if prev is not None and abs(z-prev)>MAX_STEP:holds.append({"xy":[x,-y],"reason":"step discontinuity"})
            sampled.append([x,-y,z]);prev=z
    return {"id":id,"samples_xyz":sampled,"holds":holds,"status":"SOURCE_SAMPLED_CLEAR" if not holds and len(sampled)>1 else "HOLD_GEOMETRY"}
entry_xy=(entry[0],-entry[1])
local=[]
for r in stations:
    x,y=r["xyz"][:2];y=-y
    local.append(sample_route("entry:"+r["id"],[entry_xy,(143.,-89.25),(143.,AISLE),(x,AISLE),(x,y)]))
pairs=[]
for i,a in enumerate(stations):
    for b in stations[i+1:]:
        x,y=a["xyz"][:2];u,v=b["xyz"][:2]
        pairs.append(sample_route(a["id"]+":"+b["id"],[(x,-y),(x,AISLE),(u,AISLE),(u,-v)]))
# Do not silently register a gap between the old verified approach and ramp.
for r in local:
    if not r["samples_xyz"] or math.dist(r["samples_xyz"][0],entry)>.035:
        r["holds"].append({"reason":"CI291 entrance join mismatch"});r["status"]="HOLD_GEOMETRY"
clear_stations=sum(r["status"]=="SOURCE_CLEAR" for r in stations)
clear_routes=sum(r["status"]=="SOURCE_SAMPLED_CLEAR" for r in local+pairs)
receipt={"schema":"tmb.forge.physical.b2","source_sha256":SOURCE_SHA,"complete_manifest_sha256":COMPLETE_SHA,
         "ci291_routes_sha256":ROUTES_SHA,"source_unchanged":sha(SOURCE)==SOURCE_SHA,
         "closed_members":sorted(features),"open_retained_members":sorted(o.name for o in kept),
         "open_removed_members":sorted(o.name for o in removed),"new_meshes":len(props),
         "probe_radius":RADIUS,"body_height":HEIGHT,"sample_step":STEP,"max_step":MAX_STEP,"max_spread":MAX_SPREAD,
         "premium_art":{"revision":"FA01-08-R2","material_only":False,"same_geometry":True,"contact_profiles":5,"no_item_variants":True},
         "entry_xyz":entry,"stations":stations,"entry_routes":local,"pair_routes":pairs,
         "clear_stations":clear_stations,"clear_routes":clear_routes,"capacity_unchanged":True,
         "geometry_gate":"PASS_SOURCE_SAMPLED_CLEAR" if clear_stations==5 and clear_routes==15 else "HOLD_GEOMETRY",
         "layers":{},"limits":["5 physical presentation stations, not gameplay capacity.","No warehouse haul or new resource transaction.","Actual source sampled body/foot clearance, not a continuous capsule sweep or Godot runtime proof."]}
write(OUT/"forge_physical_receipt.json",receipt)
print("FORGE_B2_GEOMETRY",clear_stations,clear_routes,receipt["geometry_gate"],flush=True)
# Preserve camera orientation, original illumination, and native scale.
rot=oldcam.rotation_euler.copy();R=rot.to_matrix()
right=R@Vector((1,0,0));upcam=R@Vector((0,1,0));toward=R@Vector((0,0,1))
cam=bpy.data.objects.new("LK_B2_TRANSFER_CAMERA",bpy.data.cameras.new("LK_B2_TRANSFER_CAMERA"))
scene.collection.objects.link(cam);cam.rotation_euler=rot;cam.data.type="ORTHO";cam.data.clip_end=1000;scene.camera=cam
scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.use_denoising=True;scene.cycles.use_adaptive_sampling=True
scene.cycles.max_bounces=4;scene.render.threads_mode="FIXED";scene.render.threads=4
scene.render.film_transparent=True;scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA";scene.render.resolution_percentage=100
def render(key,objects,frame_objects,factor):
    names={o.name for o in objects}
    for o in original:
        if o.type not in {"LIGHT","CAMERA"}:o.hide_render=vis[o.name] or o.name not in names
    for o in props:o.hide_render=o.name not in names
    pts=[o.matrix_world@Vector(v) for o in frame_objects for v in o.bound_box]
    xx=[v.dot(right) for v in pts];yy=[v.dot(upcam) for v in pts]
    ppu=25*math.sqrt(2)*factor
    n=max(256,math.ceil((max(max(xx)-min(xx),max(yy)-min(yy))*ppu+80)/64)*64)
    assert n<=4096,(key,n)
    scene.render.resolution_x=n;scene.render.resolution_y=n;cam.data.ortho_scale=n/ppu
    cam.location=right*((min(xx)+max(xx))/2)+upcam*((min(yy)+max(yy))/2)+toward*200
    bpy.context.view_layer.update()
    def px(v):
        p=world_to_camera_view(scene,cam,Vector(v));return [p.x*n,(1-p.y)*n]
    zero=px((0,0,0));ax=px((1,0,0));ay=px((0,-1,0))
    assert abs(ax[0]-zero[0]-25*factor)<.07 and abs(ax[1]-zero[1]-13*factor)<.07
    assert abs(ay[0]-zero[0]+25*factor)<.07 and abs(ay[1]-zero[1]-13*factor)<.07
    scene.cycles.samples=56 if factor>1 else 32;scene.cycles.adaptive_threshold=.035 if factor>1 else .06
    path=OUT/("forge_"+key+".png");scene.render.filepath=str(path);bpy.ops.render.render(write_still=True)
    assert path.stat().st_size>1000
    receipt["layers"][key]={"file":path.name,"sha256":sha(path),"size":[n,n],"native_rect":[-zero[0]/factor,-zero[1]/factor,n/factor,n/factor],"pixel_scale":factor}
    write(OUT/"forge_physical_receipt.json",receipt)
    print("FORGE_B2_RENDER",key,n,flush=True)
frame_objects=feature+props
render("closed",feature,frame_objects,1.0)
premium_original_surfaces()
render("open",open_objs,frame_objects,1.0)
render("detail",open_objs,frame_objects,2.4)
# Context is review only; never duplicate common manufacturing in runtime.
context=[arch[n] for n in sorted(common)]+open_objs
render("context",context,context,1.0)
# Save one editable source candidate. Original source .blend never overwritten.
for o in original:
    if o.type not in {"LIGHT","CAMERA"}:o.hide_render=vis[o.name] or o.name not in {p.name for p in context}
for o in props:o.hide_render=False
scene["forge_b2_candidate"]=True
candidate=OUT/"forge_physical_b2.blend"
bpy.ops.wm.save_as_mainfile(filepath=str(candidate),copy=True,compress=True)
receipt["editable_source"]={"file":candidate.name,"sha256":sha(candidate)}
assert sha(SOURCE)==SOURCE_SHA and sha(LIVING/"complete_manifest.json")==COMPLETE_SHA and sha(ROUTES)==ROUTES_SHA
receipt["complete"]=True;write(OUT/"forge_physical_receipt.json",receipt)
assert receipt["geometry_gate"]=="PASS_SOURCE_SAMPLED_CLEAR","Forge B2 source clearance HOLD; preserve evidence, do not stage."
