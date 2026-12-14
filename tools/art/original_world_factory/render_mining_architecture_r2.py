#!/usr/bin/env python3
"""KK-R6.1: continuous weathered cliff material and sculpted crown correction on the verified R6 source layout.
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
candidate=bpy.data.collections.new("KK_R6_1_MINE_INTERIOR")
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
# Material art is evaluated at world scale, so floor and stone details do not
# become oversized or discontinuous when the existing camera reaches 240%.
# Rendered PNGs are the native art target. The editable Blender collection
# preserves the shader graphs; GLB has explicit simple PBR fallback swatches.
def nodes(m):
    tree=m.node_tree
    return tree.nodes,tree.links,tree.nodes.get("Principled BSDF")
def ramp(m,signal,stops,label):
    n,l,bs=nodes(m)
    node=n.new("ShaderNodeValToRGB");node.label=label
    r=node.color_ramp;r.interpolation="LINEAR"
    while len(r.elements)>2:r.elements.remove(r.elements[-1])
    for i,(p,c) in enumerate(stops):
        el=r.elements[i] if i<2 else r.elements.new(p)
        el.position=p;el.color=(*c,1)
    l.new(signal,node.inputs["Fac"])
    return node.outputs["Color"]
def coords(m,stretch=(1,1,1)):
    n,l,bs=nodes(m);g=n.new("ShaderNodeNewGeometry")
    v=n.new("ShaderNodeVectorMath");v.operation="MULTIPLY"
    l.new(g.outputs["Position"],v.inputs[0]);v.inputs[1].default_value=stretch
    return v.outputs["Vector"]
def noise(m,vec,scale,detail=3.0,roughness=.67,label=""):
    n,l,bs=nodes(m);q=n.new("ShaderNodeTexNoise");q.label=label
    q.inputs["Scale"].default_value=scale;q.inputs["Detail"].default_value=detail
    q.inputs["Roughness"].default_value=roughness;l.new(vec,q.inputs["Vector"])
    return q.outputs["Fac"]
def multiply(m,a,b,factor):
    n,l,bs=nodes(m);q=n.new("ShaderNodeMixRGB");q.blend_type="MULTIPLY"
    q.inputs[0].default_value=factor;l.new(a,q.inputs[1]);l.new(b,q.inputs[2])
    return q.outputs["Color"]
def bump(m,signal,strength,distance,normal=None):
    n,l,bs=nodes(m);q=n.new("ShaderNodeBump")
    q.inputs["Strength"].default_value=strength;q.inputs["Distance"].default_value=distance
    l.new(signal,q.inputs["Height"])
    if normal is not None:l.new(normal,q.inputs["Normal"])
    return q.outputs["Normal"]
def mineral_surface(m,colors,strata_strength=.34,scale=2.4):
    n,l,bs=nodes(m);v=coords(m)
    broad=noise(m,v,scale,4.5,.69,"Mineral colour variation")
    pigment=ramp(m,broad,[(.16,colors[0]),(.52,colors[1]),(.83,colors[2])],"Three hand-painted stone tones")
    band=n.new("ShaderNodeTexWave");band.wave_type="BANDS";band.bands_direction="Z"
    band.inputs["Scale"].default_value=1.08
    band.inputs["Distortion"].default_value=8.0
    band.inputs["Detail"].default_value=4.0
    band.inputs["Detail Scale"].default_value=1.1
    l.new(v,band.inputs["Vector"])
    bands=ramp(m,band.outputs["Fac"],[(.12,(.42,.45,.48)),(.48,(.70,.72,.72)),(.85,(1,1,1))],"Fractured sediment bands")
    pigment=multiply(m,pigment,bands,strata_strength)
    fine=noise(m,v,36.0,2.2,.7,"Mineral grain")
    rough=ramp(m,fine,[(.15,(.53,.53,.53)),(.85,(.88,.88,.88))],"Dry stone roughness")
    l.new(pigment,bs.inputs["Base Color"]);l.new(rough,bs.inputs["Roughness"])
    fractured=noise(m,v,8.2,3.2,.72,"Broken cleavage and weathering")
    nrm=bump(m,band.outputs["Fac"],.15,.025)
    nrm=bump(m,fractured,.32,.055,nrm)
    l.new(bump(m,fine,.26,.018,nrm),bs.inputs["Normal"])
def flagstone_surface(m):
    n,l,bs=nodes(m);v=coords(m,(1,1,.15))
    broad=noise(m,v,1.2,4.0,.68,"Uneven slate floor")
    pigment=ramp(m,broad,[(.10,(.045,.062,.068)),(.48,(.105,.145,.15)),(.86,(.245,.255,.215))],"Warm and cool worn stone")
    cracks=n.new("ShaderNodeTexVoronoi");cracks.feature="DISTANCE_TO_EDGE"
    cracks.inputs["Scale"].default_value=1.65;l.new(v,cracks.inputs["Vector"])
    seams=ramp(m,cracks.outputs["Distance"],[(.006,(.17,.19,.19)),(.035,(.46,.49,.49)),(.071,(1,1,1))],"Irregular shallow floor joints")
    # Eroded seams fade in compacted mine dust, instead of a regular tiled plaza.
    dust=noise(m,v,.48,3.4,.70,"Compacted mineral dust patches")
    seam_mix=n.new("ShaderNodeMixRGB");seam_mix.blend_type="MULTIPLY"
    fade=ramp(m,dust,[(.20,(.015,.015,.015)),(.46,(.06,.06,.06)),(.74,(.25,.25,.25))],"Discontinuous dust-covered fractures")
    l.new(fade,seam_mix.inputs[0]);l.new(pigment,seam_mix.inputs[1]);l.new(seams,seam_mix.inputs[2])
    pigment=seam_mix.outputs["Color"]
    silt=ramp(m,dust,[(.16,(.47,.52,.51)),(.50,(.81,.79,.69)),(.85,(1.0,.91,.74))],"Stone dust and ochre")
    pigment=multiply(m,pigment,silt,.38)
    grain=noise(m,v,24.0,3,.72,"Chipped surface")
    l.new(pigment,bs.inputs["Base Color"])
    l.new(bump(m,grain,.34,.018,bump(m,cracks.outputs["Distance"],.045,.008)),bs.inputs["Normal"])
    # No displacement: the exact support surface and route clearance remain.
    bs.inputs["Roughness"].default_value=.83
def timber_surface(m,vertical):
    n,l,bs=nodes(m);v=coords(m,(4.5,4.5,.30) if vertical else (.30,4.5,4.5))
    grain=noise(m,v,4.0,4.0,.68,"Long timber grain")
    pigment=ramp(m,grain,[(.10,(.037,.016,.008)),(.46,(.17,.072,.028)),(.79,(.38,.19,.075))],"Oiled dark wood")
    l.new(pigment,bs.inputs["Base Color"])
    l.new(bump(m,grain,.24,.023),bs.inputs["Normal"])
    bs.inputs["Roughness"].default_value=.66
mineral_surface(stone,[(.035,.051,.062),(.104,.155,.168),(.29,.33,.30)],.25)
mineral_surface(strata,[(.048,.067,.064),(.135,.185,.163),(.32,.325,.24)],.34)
mineral_surface(dark,[(.014,.022,.032),(.047,.075,.093),(.14,.18,.20)],.20)
mineral_surface(edge,[(.13,.145,.14),(.28,.30,.265),(.44,.43,.36)],.18,4.0)
flagstone_surface(slate)
timber_surface(wood,True);timber_surface(wood_top,False)
cavity=material("deep_cave_recess",(.025,.038,.048),0,.91)
mineral_surface(cavity,[(.007,.012,.018),(.022,.035,.045),(.065,.087,.097)],.14)
seam_stone=material("oxidized_cleavage",(.23,.15,.075),0,.82)
mineral_surface(seam_stone,[(.047,.044,.028),(.145,.12,.064),(.31,.25,.13)],.20)
# R6 review: abrupt per-cell color changes look like triangular tiles.
# One world-space continuous stone shader across the two cliff masses;
# softly varying iron-oxide patches and fractured strata, not material IDs.
cliff_rock=material("coherent_mountain_stone",(.125,.164,.169),0,.84)
mineral_surface(cliff_rock,[(.035,.052,.061),(.118,.162,.166),(.285,.317,.292)],.27,1.75)
cn,cl,cb=nodes(cliff_rock)
cv=coords(cliff_rock,(.76,.76,1.35))
oxides=noise(cliff_rock,cv,.72,3.4,.66,"Broad oxidized strata")
oxide_mask=ramp(cliff_rock,oxides,[(.36,(0,0,0)),(.60,(.045,.045,.045)),(.84,(.32,.32,.32))],"Subtle weathered iron stain")
old_pigment=cb.inputs["Base Color"].links[0].from_socket
blend=cn.new("ShaderNodeMixRGB");blend.blend_type="MIX"
cl.new(oxide_mask,blend.inputs[0]);cl.new(old_pigment,blend.inputs[1])
blend.inputs[2].default_value=(.20,.145,.085,1)
cl.new(blend.outputs["Color"],cb.inputs["Base Color"])
for node in cn:
    if node.type=="BUMP":
        node.inputs["Strength"].default_value*=.72
        node.inputs["Distance"].default_value*=.78
# Names and IDs verified against BuildingSystem.MINE_ORE_OPTIONS and
# ResourceRegistry. Art-only shape codes, never a new resource or unlock.
ORE_PROFILES={
 "thanh_thiet":{"name":"Thanh Thiet","shape":"broad_steel_lodes","color":(.18,.31,.40),"light":(.55,.69,.80),"dark":(.045,.085,.13),"metal":.74,"rough":.30,"emission":0.0,"sides":6,"twist":.04,"rings":[.78,1,.83],"cap":.92,"count":4},
 "ore_r01_c2":{"name":"Xich Dong","shape":"angular_copper_nuggets","color":(.60,.255,.092),"light":(.91,.55,.22),"dark":(.21,.073,.032),"metal":.76,"rough":.38,"emission":0.0,"sides":5,"twist":.24,"rings":[.70,1,.48],"cap":.74,"count":6},
 "huyen_thiet":{"name":"Huyen Thiet","shape":"black_obsidian_blades","color":(.08,.072,.16),"light":(.39,.25,.61),"dark":(.015,.018,.043),"metal":.63,"rough":.24,"emission":0.0,"sides":4,"twist":.12,"rings":[.46,.78,.38],"cap":.97,"count":3},
 "ore_r02_c2":{"name":"Truc Cot Sa","shape":"pale_bone_sand_nodules","color":(.65,.53,.29),"light":(.96,.88,.56),"dark":(.29,.23,.12),"metal":.18,"rough":.67,"emission":0.0,"sides":7,"twist":.40,"rings":[.84,1,.52],"cap":.66,"count":9},
 "than_mach_tinh":{"name":"Than Mach Tinh","shape":"jade_star_crystal_cluster","color":(.085,.53,.30),"light":(.55,.93,.60),"dark":(.018,.16,.065),"metal":.28,"rough":.21,"emission":.19,"sides":6,"twist":0.0,"rings":[.64,.89,.82],"cap":.86,"count":5}}
ore_materials={};ore_facets={}
for key,p in ORE_PROFILES.items():
    base=material(key,p["color"],p["metal"],p["rough"],p["emission"])
    facet=material(key+"_cut_light",p["light"],p["metal"],max(.19,p["rough"]-.06),p["emission"]*.45)
    shade=material(key+"_fracture",p["dark"],p["metal"]*.74,min(.9,p["rough"]+.18))
    n,l,bs=nodes(base);v=coords(base)
    q=noise(base,v,9.0,3.0,.63,"Ore micro-fractures")
    l.new(ramp(base,q,[(.15,p["dark"]),(.48,p["color"]),(.88,p["light"])],"Mineral body"),bs.inputs["Base Color"])
    l.new(bump(base,q,.18,.012),bs.inputs["Normal"])
    ore_materials[key]=base;ore_facets[key]=(facet,shade)
assert set(ore_materials)=={"thanh_thiet","ore_r01_c2","huyen_thiet","ore_r02_c2","than_mach_tinh"}
# Separate narrow exposed lode cores from oxidized fracture borders.
vein_materials={}
for key,p in ORE_PROFILES.items():
    # Actual irregular mineral pigment; suppress the bright continuous cable
    # appearance of the R5 review. Keep distinct canonical ore colors.
    mid=tuple(.62*a+.38*b for a,b in zip(p["color"],p["light"]))
    core=material(key+"_lode_core",mid,p["metal"]*.58,max(.43,p["rough"]),.12 if key=="than_mach_tinh" else 0)
    n,l,bs=nodes(core);v=coords(core);q=noise(core,v,23.0,2.5,.68,"Irregular mineral flecks")
    l.new(ramp(core,q,[(.18,p["dark"]),(.48,p["color"]),(.78,mid),(.92,p["light"])],"Weathered mineral core"),bs.inputs["Base Color"])
    l.new(bump(core,q,.26,.008),bs.inputs["Normal"])
    vein_materials[key]=(ore_facets[key][1],ore_materials[key],core)
wall_mica=material("wall_mica_seam",(.19,.25,.21),.19,.72)
wall_jade=material("wall_jade_trace",(.13,.31,.21),.10,.58,.035)
wall_ochre=material("wall_ochre_seam",(.28,.15,.065),.12,.76)
# Mineral traces are mottled/weathered, not luminous painted cables.
mineral_surface(wall_mica,[(.07,.10,.09),(.19,.25,.21),(.28,.35,.28)],.13,11.0)
mineral_surface(wall_jade,[(.035,.075,.053),(.13,.31,.21),(.31,.48,.30)],.10,14.0)
mineral_surface(wall_ochre,[(.064,.042,.024),(.20,.11,.047),(.42,.25,.11)],.12,13.0)
fibre=material("basket_fibre",(.29,.17,.075),0,.86)
fibre_dark=material("basket_dark_binding",(.115,.07,.035),0,.82)
rope_mat=material("hemp_rope",(.36,.27,.16),0,.91)
tool_steel=material("worn_pick_steel",(.25,.32,.37),.78,.30)
tool_edge=material("polished_pick_edge",(.55,.65,.69),.85,.25)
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
def crystal(name,x,y,z,r,h,ore,lean=0,angle=0):
    p=ORE_PROFILES[ore];n=p["sides"];verts=[]
    # Same height/radius envelope; different facets and proportions.
    for j,(height,scale,offset) in enumerate([(0,p["rings"][0],0),(h*.30,p["rings"][1],lean*.3),(h*p["cap"],p["rings"][2],lean*p["cap"])]):
        verts.extend((r*scale*math.cos(angle+i*math.tau/n+j*p["twist"])+offset,
                      r*scale*math.sin(angle+i*math.tau/n+j*p["twist"]),height) for i in range(n))
    verts.append((lean,0,h));faces=[tuple(reversed(range(n)))]
    for j in range(2):
        for i in range(n):
            k=(i+1)%n;faces.append((j*n+i,j*n+k,(j+1)*n+k,(j+1)*n+i))
    faces.extend((2*n+i,2*n+(i+1)%n,3*n) for i in range(n))
    mesh=bpy.data.meshes.new("KK_"+name);mesh.from_pydata(verts,[],faces);mesh.update()
    o=bpy.data.objects.new("KK_"+name,mesh);candidate.objects.link(o);o.location=point(x,y,z)
    o.data.materials.append(ore_materials[ore])
    for m in ore_facets[ore]:o.data.materials.append(m)
    for poly in mesh.polygons:
        poly.material_index=2 if poly.index==0 or poly.index%7==3 else (1 if poly.index%5==1 or poly.index>2*n else 0)
    new_objects.append(o);return o
# Real local light sources; disabled for the immutable CLOSED source view.
art_lights=[]
def point_light(name,x,y,z,color,power,radius):
    data=bpy.data.lights.new("KK_"+name,"POINT");data.color=color;data.energy=power;data.shadow_soft_size=radius
    ob=bpy.data.objects.new("KK_"+name,data);candidate.objects.link(ob);ob.location=point(x,y,z)
    art_lights.append(ob);return ob
# Art tools use real mesh geometry and remain part of the source BVH.
def mesh_local(name,vertices,faces,materials,indices=None):
    mesh=bpy.data.meshes.new("KK_"+name);mesh.from_pydata([tuple(point(*v)) for v in vertices],[],faces);mesh.update()
    for m in materials:mesh.materials.append(m)
    if indices is not None:
        assert len(indices)==len(mesh.polygons)
        for p,i in zip(mesh.polygons,indices):p.material_index=i
    o=bpy.data.objects.new("KK_"+name,mesh);candidate.objects.link(o);new_objects.append(o)
    return o
def rod(name,a,b,r,mat,sides=10):
    a,b=Vector(a),Vector(b);delta=b-a
    bpy.ops.mesh.primitive_cylinder_add(vertices=sides,radius=r,depth=delta.length,location=point(*((a+b)/2)))
    o=bpy.context.object;o.rotation_euler=delta.to_track_quat("Z","Y").to_euler()
    return finish(o,"KK_"+name,mat)
def pickaxe(sid,side,y,z):
    x=side*6.52
    a=(x,y-.75,z+.08);b=(x-side*.12,y-.29,z+.87)
    rod(sid+"_pick_handle",a,b,.045,wood_top)
    rod(sid+"_pick_grip",a,(x-side*.035,y-.62,z+.30),.052,fibre_dark)
    rod(sid+"_pick_socket",(b[0],b[1]-.015,b[2]-.13),(b[0],b[1]+.02,b[2]+.045),.078,tool_steel)
    # A curved pointed pick and opposed broad adze share one physical head.
    profile=[(-.38,-.13),(-.28,.045),(-.12,.075),(.15,.075),(.34,.015),(.29,-.095),(.09,-.045),(-.16,-.025)]
    verts=[(b[0]+dx,b[1]+yy,b[2]+zz) for dx in (-.045,.045) for yy,zz in profile]
    n=len(profile);faces=[tuple(reversed(range(n))),tuple(range(n,n*2))]
    faces.extend((i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n))
    return mesh_local(sid+"_pick_forged_head",verts,faces,[tool_steel,tool_edge],[0,0]+[1 if i in (0,4,5) else 0 for i in range(n)])
def ore_basket(sid,x,y,z):
    # Hollow tapered woven container: outside, rim, inner wall and base.
    n=16;verts=[];faces=[];mi=[]
    rings=[(.15,.02),(.24,.34),(.19,.34),(.115,.075)]
    for r,h in rings:
        verts.extend((x+r*math.cos(i*math.tau/n),y+r*math.sin(i*math.tau/n),z+h) for i in range(n))
    for j in range(3):
        for i in range(n):
            k=(i+1)%n;faces.append((j*n+i,j*n+k,(j+1)*n+k,(j+1)*n+i));mi.append(1 if j==1 or i%4==0 else 0)
    faces.extend([tuple(reversed(range(n))),tuple(range(3*n,4*n))]);mi.extend([1,1])
    o=mesh_local(sid+"_woven_ore_basket",verts,faces,[fibre,fibre_dark],mi)
    for j,(r,h) in enumerate(((.165,.085),(.207,.23),(.246,.335))):
        # Horizontal woven bands, actual tubes rather than painted lines.
        bpy.ops.mesh.primitive_torus_add(major_segments=16,minor_segments=5,location=point(x,y,z+h),major_radius=r,minor_radius=.014)
        finish(bpy.context.object,"KK_"+sid+"_basket_band_"+str(j),rope_mat)
    return o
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
        h=.62+(.17*(i%3)) if side==-1 else .46+.13*(i%3)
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
            # Brass cage and warm localized pools, not an emissive wash.
            for dx in (-.145,.145):
                for dy in (-.145,.145):
                    cube("lantern_cage",side*6.65+dx,yy+dy,floor_z+1.62,.035,.035,.40,metal,.007)
            point_light("lantern_glow",side*6.44,yy,floor_z+1.62,(1.0,.48,.16),100,.26)
    cube("side_rail_foot",side*6.9,10.9,floor_z+.055,.13,12.5,.11,iron,.012)
for i in range(7):
    x=-6.8+i*2.25
    # Irregular retaining fragments, not seven freestanding identical boulders.
    # The middle recess is deliberately left open to view, with a barrier below.
    if abs(x)>1.7:
        cube("rear_retaining_block",x,16.73,floor_z+.23,1.64,.48,.46,edge,.06)
        for j in range(3):
            rock("stratified_rear_scree",x+(j-1)*.42,16.45+(j%2)*.13,floor_z+.10,.27+.055*j,.28+.065*j,strata,920+i*5+j)
# Connected deep cave geology: two closed, faceted relief solids meet behind
# the existing work banks. They taper at the cutaway edge. No ceiling above
# any worker or route, no displacement of the certified floor.
def cliff_relief(name,axis,lo,hi,columns,seed):
    import bmesh
    rd=random.Random(seed)
    levels=(0.0,.095,.20,.31,.43,.55,.67,.78,.90,1.0)
    rows=len(levels);verts=[];faces=[];mat_ids=[]
    # Sculpted coherent mountain ridges, uneven profiles and a rounded blind
    # alcove. The inner wall stays on the far side of the R5.1 work envelope.
    # Keep the same outer wall footprint; increase visual depth vertically.
    for shell in (0,1):
        for i in range(columns+1):
            u=i/columns;t=lo+(hi-lo)*u
            if axis=="rear":
                height=3.75+1.85*math.exp(-((u-.27)/.20)**2)+1.30*math.exp(-((u-.72)/.16)**2)
                height+=.46*math.sin(math.tau*2.2*u+.3)+.26*math.sin(math.tau*5.1*u)
            else:
                height=2.20+3.04*u+1.05*math.exp(-((u-.78)/.19)**2)
                height+=.40*math.sin(math.tau*2.5*u+.4)+.22*math.sin(math.tau*5.5*u)
            height+=.105*math.sin(i*2.31)
            for j,v in enumerate(levels):
                z=floor_z-.19+height*v
                if j not in (0,rows-1):z+=.07*math.sin(i*.77+j*1.24)+rd.uniform(-.035,.035)
                ridge=.12*math.sin(math.tau*3.0*u+.64*j)+.055*math.sin(i*1.89+j*2.17)
                # Alternating exposed strata are physically sculpted, not a
                # checkerboard of disconnected triangular material swatches.
                cleavage=.075*math.sin(math.tau*(3.4*v+.21*u+.12*math.sin(u*math.tau*1.6)))
                if axis=="rear":
                    # Concave alcove beneath an irregular stone crown. It is
                    # closed at the back and remains barred/non-navigable.
                    recess=max(0.0,1.0-(t/2.55)**2)
                    local_z=z-floor_z
                    arch=max(0.0,1.0-(max(0.0,local_z)/3.15)**2)
                    relief=1.22*recess*arch
                    if shell==0:
                        depth=16.98+relief+ridge+cleavage
                        depth=min(18.43,max(16.62,depth))
                    else:
                        depth=18.68+.065*math.sin(i*.91+j*.41)
                    x,y=t,depth
                else:
                    if shell==0:
                        depth=min(-7.23,max(-7.85,-7.53+ridge+cleavage))
                    else:
                        depth=-8.58-.035*math.sin(i*.77+j*.65)
                    x,y=depth,t
                verts.append(tuple(point(x,y,z)))
    stride=(columns+1)*rows
    def ix(shell,i,j):return shell*stride+i*rows+j
    # R6 has a single flat extruded cap across the cliff thickness. Replace
    # that cap with two irregular ridge rows, without changing the front
    # wall, existing footprint, alcove, projected veins, or work surface.
    for i in range(columns+1):
        u=i/columns
        k=ix(1,i,rows-1)
        q=Vector(verts[k]);q.z+=.10*math.sin(math.tau*2.2*u+.9)+.095*math.sin(math.tau*4.3*u)
        verts[k]=tuple(q)
    crown_start=len(verts)
    for i in range(columns+1):
        u=i/columns
        a=Vector(verts[ix(0,i,rows-1)]);b=Vector(verts[ix(1,i,rows-1)])
        # Broad asymmetrical crest broken up by secondary ridges. Every
        # new vertex stays between the original front and rear XY edges.
        t=.29+.075*math.sin(math.tau*2.3*u+.7)
        w=.69+.06*math.sin(math.tau*3.1*u+1.2)
        c=a.lerp(b,t);e=a.lerp(b,w)
        c.z+=.20+.16*(.5+.5*math.sin(math.tau*2.1*u+.5))+.045*math.sin(i*1.7)
        e.z+=.10+.13*(.5+.5*math.sin(math.tau*3.2*u+1.6))+.038*math.sin(i*2.0)
        verts.extend([tuple(c),tuple(e)])
    def crest(i):
        return (ix(0,i,rows-1),crown_start+i*2,crown_start+i*2+1,ix(1,i,rows-1))
    def emit(face,mat):
        faces.append(face);mat_ids.append(mat)
    for shell in (0,1):
        for i in range(columns):
            for j in range(rows-1):
                a,b,c,e=ix(shell,i,j),ix(shell,i+1,j),ix(shell,i+1,j+1),ix(shell,i,j+1)
                # Continuous world-space shader handles strata and oxidation;
                # the physical recess and local lights provide real darkness.
                mat=0
                if (i+j)%2:
                    emit((a,b,e),mat);emit((b,c,e),mat)
                else:
                    emit((a,b,c),mat);emit((a,c,e),mat)
    for i in range(columns):
        emit((ix(0,i,0),ix(0,i+1,0),ix(1,i+1,0),ix(1,i,0)),1)
        a=crest(i);b=crest(i+1)
        for k in range(3):
            # Triangulated irregular 3D crown instead of the flat top strip.
            if (i+k)%2:
                emit((a[k],b[k],a[k+1]),0);emit((b[k],b[k+1],a[k+1]),0)
            else:
                emit((a[k],b[k],b[k+1]),0);emit((a[k],b[k+1],a[k+1]),0)
    for i in (0,columns):
        for j in range(rows-1):
            emit((ix(0,i,j),ix(0,i,j+1),ix(1,i,j+1),ix(1,i,j)),0)
        a=crest(i)
        emit((a[0],a[1],a[2]),0);emit((a[0],a[2],a[3]),0)
    mesh=bpy.data.meshes.new("KK_"+name);mesh.from_pydata(verts,[],faces);mesh.update()
    for m in (cliff_rock,dark):mesh.materials.append(m)
    for p,mi in zip(mesh.polygons,mat_ids):p.material_index=mi
    bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    assert all(e.is_manifold for e in bm.edges),name
    # Angle-limited normals remove tiny triangulation shading boundaries
    # while retaining hard geological breaks. Physical triangles unchanged.
    for f in bm.faces:f.smooth=True
    for e in bm.edges:e.smooth=e.calc_face_angle(0.0)<math.radians(38)
    bm.to_mesh(mesh);bm.free();mesh.update()
    o=bpy.data.objects.new("KK_"+name,mesh);candidate.objects.link(o);new_objects.append(o)
    return o
rear_cliff=cliff_relief("rear_continuous_geological_mass","rear",-8.2,8.2,48,4811)
side_cliff=cliff_relief("left_continuous_geological_mass","left",4.15,17.65,40,4812)
# Rockfall and closed timber barrier signal a blind, non-navigable recess.
# All props lie beyond the last worker waypoint at y14.8.
for i,x in enumerate((-1.52,1.52)):
    rock("alcove_buttress",x,17.12,floor_z,.61,2.35+.22*i,dark,5100+i)
    cube("closed_adit_post",x,16.48,floor_z+.70,.18,.22,1.40,wood,.025)
for h in (.48,1.02):
    cube("closed_adit_crossrail",0,16.48,floor_z+h,3.15,.20,.15,wood_top,.022)
for i in range(5):
    rock("closed_adit_scree",-.95+i*.48,17.10,floor_z,.24+.035*(i%2),.36+.08*(i%3),dark,5130+i)
# Separate cool mineral bounce from amber working lanterns.
point_light("deep_recess_cool_bounce",0,17.34,floor_z+1.55,(.16,.46,.59),42,.51)
# Low-power mineral bounce at the back wall; no global emissive wash.
point_light("lingmai_recess_reflection",-2.40,16.35,floor_z+2.05,(.18,.66,.43),24,.45)
point_light("warm_hoist_task_fill",4.65,15.95,floor_z+1.62,(1.0,.57,.30),34,.36)
for yy in (7.75,12.45):
    cube("foreground_lamp_plinth",6.73,yy-.58,floor_z+.26,.36,.36,.52,dark,.025)
    cube("foreground_lamp",6.73,yy-.58,floor_z+.65,.23,.23,.29,amber,.03)
    cube("foreground_lamp_cap",6.73,yy-.58,floor_z+.83,.34,.34,.08,metal,.02)
    point_light("foreground_warm_pool",6.48,yy-.58,floor_z+.78,(1,.50,.23),82,.35)
# All new cliff triangles participate in the unchanged source BVH probes.
# Two central timber hoist frames at the far end, outside the clear work aisle.
for side in (-1,1):
    for dx in (-.67,.67):
        cube("hoist_post",side*4.3+dx,16.3,floor_z+1.05,.23,.23,2.1,wood,.025)
    cube("hoist_beam",side*4.3,16.3,floor_z+2.16,1.82,.42,.32,wood_top,.045)
    cube("ore_bin",side*4.3,16.55,floor_z+.32,1.25,.82,.64,wood,.04)
    for dx in (-.43,.43):
        cube("bin_band",side*4.3+dx,16.55,floor_z+.32,.065,.89,.70,metal,.01)
# Connected ore-bearing ridges grow from the floor behind each station.
# The aisle and worker envelopes are outside all ridge vertices (abs(x)>=4.70).
def ore_bank(side):
    vertices=[];faces=[];indices=[]
    n=26;profile=6
    for i in range(n+1):
        y=4.48+11.15*i/n;u=i/n
        h=(.62 if side==1 else .92)+.18*math.sin(u*math.tau*3.1)+.10*math.sin(i*2.3)
        front=4.94+.13*math.sin(i*.83)+.065*math.sin(i*2.2)
        # A sloping outcrop blends into each host rather than a string of
        # separate display pedestals. Same side-bank envelope.
        ring=[(front,-.06),(front+.21,h*.30),(5.48,h*.76),(5.90,h),(6.16,h*.47),(6.22,-.06)]
        vertices.extend((side*x,y,floor_z+z) for x,z in ring)
    for i in range(n):
        for j in range(profile):
            k=(j+1)%profile;a=i*profile+j;b=i*profile+k;c=(i+1)*profile+k;e=(i+1)*profile+j
            faces.extend([(a,b,c),(a,c,e)]);indices.extend([1 if j==2 and i%7<4 else 0,1 if j==2 and i%7<4 else 0])
    faces.extend([tuple(reversed(range(profile))),tuple(range(n*profile,(n+1)*profile))]);indices.extend([2,2])
    o=mesh_local("continuous_ore_bank_"+str(side),vertices,faces,[stone,strata,dark],indices)
    import bmesh
    bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    assert all(e.is_manifold for e in bm.edges)
    bm.to_mesh(o.data);bm.free();o.data.update()
    return o
bank_meshes=[ore_bank(-1),ore_bank(1)]
# Project mineral ribbons onto actual host/cliff triangles. Each cross-section
# follows the surface, with low relief, weathered narrow core and fracture borders.
# No texture decals, fake floating streaks or new ore/gameplay IDs.
vein_receipts=[]
def surface_tree(o):
    bpy.context.view_layer.update()
    verts=[tuple(o.matrix_world@v.co) for v in o.data.vertices]
    o.data.calc_loop_triangles()
    return BVHTree.FromPolygons(verts,[tuple(t.vertices) for t in o.data.loop_triangles],all_triangles=True)
def top_project(tree,x,y,z):
    hit,norm,idx,dist=tree.ray_cast(point(x,y,z),Vector((0,0,-1)),5.0)
    assert hit is not None,("missing ore host surface",x,y,z)
    return hit,norm
def vein_ribbon(name,controls,project,materials,width):
    samples=[]
    for a,b in zip(controls,controls[1:]):
        n=max(1,math.ceil(math.dist(a,b)/.038))
        for i in range(n):samples.append((a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n))
    samples.append(controls[-1]);verts=[];faces=[];mi=[]
    cross=(-1.0,-.45,.34,1.0)
    for i,p in enumerate(samples):
        a=samples[max(0,i-1)];b=samples[min(len(samples)-1,i+1)]
        tangent=Vector((b[0]-a[0],b[1]-a[1])).normalized()
        normal=Vector((-tangent.y,tangent.x))
        t=i/(len(samples)-1)
        # Taper the ends and vary the width without extending the old envelope.
        w=width*(.13+.87*math.sin(math.pi*t)**.75)*(.68+.26*math.sin(i*.82)+.06*math.sin(i*2.71))
        w=max(width*.035,w)
        for k,c in enumerate(cross):
            q=Vector(p)+normal*w*c
            hit,nrm=project(q.x,q.y)
            # Very thin relief; dense reprojection limits bridging sharp facets.
            # Slightly broken mineral cores avoid the uniformly raised strip.
            v=hit+nrm*(.006 if k in (0,3) else .012)
            verts.append((v.x-ox,v.y-oy,v.z-oz))
    for i in range(len(samples)-1):
        for k in range(3):
            a=i*4+k;b=a+1;c=b+4;e=a+4
            faces.extend([(a,b,c),(a,c,e)])
            # Interrupt the high-value vein core with weathered rock-colored
            # mineral patches; keep every triangle in the existing BVH gate.
            exposed=(math.sin(i*.71)+.53*math.sin(i*1.77))>-.47
            m=(2 if exposed else 1) if k==1 else (0 if k==0 else 1);mi.extend([m,m])
    o=mesh_local(name,verts,faces,materials,mi)
    vein_receipts.append({"mesh":o.name,"cross_sections":len(samples),"surface_hits":len(verts)})
    return o
def wall_project(tree,x,z):
    hit,norm,idx,dist=tree.ray_cast(point(x,15.65,floor_z+z),Vector((0,1,0)),4.0)
    assert hit is not None,("missing rear cliff surface",x,z)
    return hit,norm
rear_tree=surface_tree(rear_cliff)
for name,controls,mat,w in (
    ("jade_lingmai_rear",[(-6.65,2.30),(-5.80,2.64),(-4.90,2.42),(-4.03,2.82),(-3.26,2.70),(-2.25,2.95)],(cavity,wall_mica,wall_jade),.090),
    ("jade_lingmai_branch",[(-4.90,2.42),(-4.75,2.10),(-4.25,1.84),(-3.65,1.72)],(cavity,wall_mica,wall_jade),.055),
    ("oxidized_rear_seam",[(2.22,2.50),(3.18,2.23),(4.16,2.59),(5.26,2.34),(6.48,2.65)],(dark,seam_stone,wall_ochre),.085)):
    vein_ribbon(name,controls,lambda x,z:wall_project(rear_tree,x,z),mat,w)
# Secondary veins on the exposed mountain, including a side-wall seam that
# follows actual rock triangles. These are non-interactive decorative art.
def side_project(tree,y,z):
    hit,norm,idx,dist=tree.ray_cast(point(-6.80,y,floor_z+z),Vector((-1,0,0)),3.0)
    assert hit is not None,("missing side cliff surface",y,z)
    return hit,norm
left_tree=surface_tree(side_cliff)
for name,controls,mat,w in (
    ("jade_lingmai_upper_fork",[(-4.03,2.82),(-3.90,3.10),(-3.60,3.38),(-3.24,3.48)],(cavity,wall_mica,wall_jade),.065),
    ("jade_lingmai_lower_fork",[(-3.26,2.70),(-3.15,2.37),(-2.93,2.13),(-2.64,1.98)],(cavity,wall_mica,wall_jade),.051)):
    vein_ribbon(name,controls,lambda x,z:wall_project(rear_tree,x,z),mat,w)
for name,controls,w in (
    ("left_mica_strata",[(7.0,1.65),(8.1,1.82),(9.4,1.68),(10.7,2.0),(12.2,1.86),(13.6,2.15)],.072),
    ("left_mica_fork",[(10.7,2.0),(11.2,2.34),(12.05,2.50),(13.25,2.77)],.046)):
    vein_ribbon(name,controls,lambda y,z:side_project(left_tree,y,z),(dark,wall_mica,wall_ochre),w)
# Crystalline growths embedded into the rear seam, along the surface normal
# (no floating vertical crystals and no additional mineable resource node).
def embedded_shard(name,x,z,r,length,angle):
    hit,n=wall_project(rear_tree,x,z);n=n.normalized()
    # The projection front normal faces the aisle; force inward-facing ray
    # convention for closed solid if a triangulated normal flips.
    if n.y>0:n=-n
    u=n.cross(Vector((0,0,1))).normalized()
    if u.length<.1:u=Vector((1,0,0))
    v=n.cross(u).normalized();p=hit-n*.075
    vs=[];faces=[];mi=[];count=6
    for scale,height in ((1.0,0.0),(.84,length*.65),(.48,length*.89)):
        for i in range(count):
            a=angle+i*math.tau/count
            q=p+n*height+u*(r*scale*math.cos(a))+v*(r*scale*math.sin(a))
            vs.append((q.x-ox,q.y-oy,q.z-oz))
    q=p+n*length;vs.append((q.x-ox,q.y-oy,q.z-oz))
    faces.append(tuple(reversed(range(count))));mi.append(0)
    for j in range(2):
        for i in range(count):
            k=(i+1)%count;faces.append((j*count+i,j*count+k,(j+1)*count+k,(j+1)*count+i));mi.append(1 if i%3==0 else 0)
    for i in range(count):faces.append((2*count+i,2*count+(i+1)%count,3*count));mi.append(1)
    return mesh_local(name,vs,faces,[ore_materials["than_mach_tinh"],ore_facets["than_mach_tinh"][0]],mi)
decorative_shards=[]
for i,(x,z,r,h) in enumerate(((-3.92,2.84,.095,.30),(-3.75,2.94,.072,.23),(-3.63,3.08,.08,.28),(-3.45,3.36,.105,.33),(-3.25,2.70,.12,.37),(-3.11,2.53,.065,.22))):
    decorative_shards.append(embedded_shard("rear_lingmai_shard_"+str(i),x,z,r,h,i*.9))
# Hoists gain a winding drum, axle rings and hemp rope, not new machinery.
for side in (-1,1):
    x=side*4.3;z=floor_z+1.63;y=16.3
    rod("hoist_wood_drum",(x-.43,y,z),(x+.43,y,z),.19,wood_top,14)
    for offset in (-.43,.43):
        rod("hoist_drum_flange",(x+offset-.035,y,z),(x+offset+.035,y,z),.245,iron,14)
    for k in range(7):
        t=x-.30+.10*k
        bpy.ops.mesh.primitive_torus_add(major_segments=16,minor_segments=5,location=point(t,y,z),rotation=(0,math.pi/2,0),major_radius=.194,minor_radius=.023)
        finish(bpy.context.object,"KK_hoist_hemp_coil",rope_mat)
    rod("hoist_hanging_rope",(x,y+.19,z),(x,y+.19,floor_z+.68),.032,rope_mat,8)
# Irregular rooted ore outcrop with cleavage ledges, not a separate pointed
# display boulder. The prior max radius/height remain the upper bounds.
def ore_host(name,x,y,z,side,r,h,seed):
    rd=random.Random(seed);n=14;verts=[];faces=[];mi=[]
    angles=[i*math.tau/n for i in range(n)]
    radial=[r*(.89+.10*rd.random()) for i in range(n)]
    for j,(scale,level) in enumerate(((.90,-.025),(1,.23),(.89,.53),(.68,.78),(.43,.94))):
        for i,t in enumerate(angles):
            rr=radial[i]*scale
            xx=rr*math.cos(t)
            yy=rr*math.sin(t)
            zz=h*level
            if j not in (0,4):zz+=.045*h*math.sin(i*1.31+j*.9)
            if j==4:zz+=.025*h*math.sin(i*1.8)
            verts.append((x+xx,y+yy,z+zz))
    faces.append(tuple(reversed(range(n))));mi.append(2)
    for j in range(4):
        for i in range(n):
            k=(i+1)%n
            faces.extend([(j*n+i,j*n+k,(j+1)*n+k),(j*n+i,(j+1)*n+k,(j+1)*n+i)])
            m=1 if j==2 else (2 if j==0 else 0);mi.extend([m,m])
    faces.append(tuple(range(4*n,5*n)));mi.append(0)
    ob=mesh_local(name,verts,faces,[stone,strata,dark],mi)
    import bmesh
    bm=bmesh.new();bm.from_mesh(ob.data);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    assert all(e.is_manifold for e in bm.edges),name
    bm.to_mesh(ob.data);bm.free();ob.data.update()
    return ob
# Ten physical art stations, not an increase in gameplay slot capacity.
# All five canonical ore IDs are represented twice. No new ore source.
anchors=[];routes=[]
ore_ids=list(ore_materials)
ore_review_centres={}
station_mesh_names={}
for row in range(5):
    yy=5.4+row*2.35
    for col,side in enumerate((-1,1)):
        sid="mine_station_%02d"%(row*2+col+1)
        ore=ore_ids[(row+col)%len(ore_ids)]
        x=side*5.45
        h=.94+.09*(row%3) if side==1 else 1.30+.10*(row%3)
        first=len(new_objects)
        host=ore_host(sid+"_host",x,yy,floor_z,side,1.08,h,400+row*3+col)
        # Attach lode ribbons to evaluated host triangles, then seed crystals
        # from actual rock hits. The host overlaps the continuous ore bank.
        ht=surface_tree(host)
        def host_project(u,v):return top_project(ht,x+side*u,yy+v,floor_z+h+2.0)
        main=[(-.35,-.51),(-.27,-.33),(-.39,-.13),(-.16,.10),(-.29,.29),(.02,.53)]
        branch=[(-.16,.10),(.04,.03),(.26,.16),(.47,.28)]
        vein_ribbon(sid+"_primary_lode",main,host_project,vein_materials[ore],.105 if ore=="than_mach_tinh" else .080)
        vein_ribbon(sid+"_branch_lode",branch,host_project,vein_materials[ore],.060)
        p=ORE_PROFILES[ore];count=p["count"]
        for k in range(count):
            u=k/max(1,count-1)
            dy=(u-.5)*1.04
            dx=-side*(.32+.10*math.sin(k*2.4))
            width=(.18+.075*(k%3)) if ore!="ore_r02_c2" else (.105+.035*(k%3))
            height=(.46+.26*(1-abs(u-.48)*1.7)) if ore!="ore_r02_c2" else (.17+.12*(k%3))
            if ore=="huyen_thiet":width*=.75;height*=1.16
            if ore=="than_mach_tinh":height*=1.38;width*=.78
            if ore=="ore_r01_c2":height*=.70;width*=1.20
            hit,_=top_project(ht,x+dx,yy+dy,floor_z+h+2.0)
            base_z=hit.z-oz-min(.22,height*.43)
            crystal(sid+"_vein_"+str(k),x+dx,yy+dy,base_z,width,height,ore,-side*.07*math.cos(k*1.9),k*1.7)
        for k in range(4):
            # Small mineral debris at the toe of the bank, no new path object.
            crystal(sid+"_chip_"+str(k),side*(4.65+.09*(k%2)),yy-.48+.29*k,floor_z,.075+.015*(k%3),.09+.028*(k%3),ore,side*.022,k*1.4)
        # Each station has a physical pick; alternating bins and hollow baskets
        # give distinct worksite silhouettes without touching the worker path.
        pickaxe(sid,side,yy,floor_z)
        if (row+col)%2==0:
            ore_basket(sid,side*6.50,yy+.50,floor_z)
            for k in range(3):
                crystal(sid+"_basket_ore_"+str(k),side*6.50+(.09*math.cos(k*2.1)),yy+.50+.09*math.sin(k*2.1),floor_z+.11,.072,.17+.025*k,ore,0,k*2.1)
        else:
            cube(sid+"_sample_tray",side*6.5,yy+.5,floor_z+.15,.60,.50,.30,wood,.03)
            crystal(sid+"_sample",side*6.5,yy+.5,floor_z+.30,.12,.26,ore)
        if ore=="than_mach_tinh":
            point_light(sid+"_crystal_bounce",side*4.9,yy,floor_z+.70,(.26,.92,.66),18,.32)
        station_mesh_names[sid]=[ob.name for ob in new_objects[first:]]
        if ore not in ore_review_centres or side==1:
            ore_review_centres[ore]={"station":sid,"centre":point(x-side*.18,yy,floor_z+h*.72)}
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
# R2 coordinate invariants: all original roots and waypoints stay exact.
# Preserve the corrected entrance extension and never change capacity.
for i,(a,route) in enumerate(zip(anchors,routes)):
    row=i//2;side=-1 if i%2==0 else 1;yy=5.4+row*2.35
    assert a["local"]==[side*3.25,yy,.42]
    assert route["waypoints_local"]==[[0,3.45,.42],[0,4.3,.42],[0,yy,.42],[side*3.25,yy,.42]]
assert Counter(a["ore_appearance"] for a in anchors)==dict.fromkeys(ORE_PROFILES,2)
assert len(vein_receipts)==27 and all(v["surface_hits"]==4*v["cross_sections"] for v in vein_receipts)
assert len(decorative_shards)==6
receipt={"schema":"tmb.mining.architecture.r6.1","status":"SOURCE_CANDIDATE_NOT_RUNTIME",
         "art_revision":"R6_1_FOCUSED_CROWN_MATERIAL_RENDER_CORRECTION",
         "r2_roots_and_waypoints_unchanged":True,
         "ore_profiles":ORE_PROFILES,"ore_station_counts":dict(Counter(a["ore_appearance"] for a in anchors)),
         "station_mesh_names":station_mesh_names,"local_light_count":len(art_lights),
         "material_policy":"sculpted asymmetrical layered mountain masses, rooted ore outcrops, projected lode network and embedded jade shards, warm/cool localized light; retained R5.1 floor and tools; no floor displacement",
         "ore_bank_meshes":[o.name for o in bank_meshes],
         "projected_veins":vein_receipts,
         "surface_projection_hits":sum(v["surface_hits"] for v in vein_receipts),
         "r5_1_visual_correction":{"relief_border":.006,"relief_core":.012,"projection_spacing_max":.038,"broken_weathered_core":True,"floor_bump_only":True},
         "tool_art":{"picks":10,"baskets":5,"hoist_drums":2,"scope":"static physical art only, not worker animation or new gameplay"},
         "wall_veins":"seven decorative surface-projected lode segments, no additional mineable node",
         "master_cave_art":{"rear_columns":48,"side_columns":40,"vertical_levels":10,"ore_host_profiles":10,"embedded_decorative_shards":[o.name for o in decorative_shards],"unchanged_work_surface":True,"source_cutaway_only":True},
         "r6_1_focused_visual_correction":{"crest_rows":2,"unchanged_inner_wall":True,"continuous_cliff_material":True,"normal_break_degrees":38,"high_density_cycles_samples":80,"high_density_adaptive_threshold":.028},
         "cave_relief_meshes":[rear_cliff.name,side_cliff.name],
         "blind_recess":"physical recessed rear mass, closed timber barrier; no navigable adit or new job route",
         "standalone_lighting":"original light energy x0.48 and world background x0.58; local warm task and cool mineral bounce; CLOSED and context use original fill",
         "detail_pixel_factor":2.4,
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
         "Five canonical appearance keys are material samples, not gameplay nodes, ore unlocks or availability claims.",
         "Ray probes are evaluated-mesh source evidence, not full continuous swept collision, actual Godot navigation, or hand contact.",
         "GLB is geometry and basic PBR fallback; the editable Blender collection and baked PNG layers retain the complete procedural material appearance.",
         "No runtime activation, Save, economy, or map registration changes."]}
def dump():
    (OUT/"mining_architecture_receipt.json").write_text(json.dumps(receipt,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
dump()
# Export actual independent 3D geometry, not a painted room or a flattened map.
bpy.ops.object.select_all(action="DESELECT")
for o in new_objects:o.select_set(True)
bpy.context.view_layer.objects.active=new_objects[0]
model=OUT/"Imperial_Mine_R6_1.glb"
bpy.ops.export_scene.gltf(filepath=str(model),export_format="GLB",use_selection=True,export_apply=True)
assert model.stat().st_size>10000
receipt["model"]={"file":model.name,"sha256":sha(model),"coordinate_system":"Blender source coordinates; glTF Y-up export","material_scope":"basic PBR fallback; use native baked PNGs or editable shader collection for full look"}
# Save a standalone appendable collection with dependent material graphs and
# lights, not a second copy of the locked 184x160 master scene.
source_model=OUT/"Imperial_Mine_R6_1_editable.blend"
bpy.data.libraries.write(str(source_model),{candidate},fake_user=True,compress=True)
assert source_model.stat().st_size>10000
receipt["editable_source"]={"file":source_model.name,"sha256":sha(source_model),"collection":candidate.name,"kind":"appendable Blender collection with shader graphs and local lights"}
dump()
# Aligned closed/open native layers at 25:13 and a higher-density close-up.
# The old source is kept intact; output is independently addressable.
cam=bpy.data.objects.new("KK_R6_1_CAMERA",bpy.data.cameras.new("KK_R6_1_CAMERA"))
scene.collection.objects.link(cam);cam.rotation_euler=rot.to_euler();cam.data.type="ORTHO";cam.data.clip_end=1000;scene.camera=cam
scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.samples=40
scene.cycles.use_denoising=True;scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.055;scene.cycles.max_bounces=4
scene.render.threads_mode="FIXED";scene.render.threads=4
scene.render.film_transparent=True
scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA";scene.render.resolution_percentage=100
# Preserve the original CLOSED and context lighting. Standalone cave views
# lower ambient fill to reveal actual local light and occlusion.
source_light_energy={o.name:o.data.energy for o in original if o.type=="LIGHT"}
world_fill=[]
if scene.world and scene.world.use_nodes:
    world_fill=[(n,n.inputs["Strength"].default_value) for n in scene.world.node_tree.nodes if n.type=="BACKGROUND"]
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
    open_lighting=bool(allowed&{ob.name for ob in new_objects})
    for o in art_lights:o.hide_render=not open_lighting
    cave_view=open_lighting and not context
    for o in original:
        if o.type=="LIGHT":
            o.data.energy=source_light_energy[o.name]*(.48 if cave_view else 1.0)
    for n,strength in world_fill:n.inputs["Strength"].default_value=strength*(.58 if cave_view else 1.0)
    bpy.context.view_layer.update()
    n=scene.render.resolution_x
    zero=px((0,0,0));ax=px((1,0,0));ay=px((0,-1,0));factor=ppu/(25*math.sqrt(2))
    assert abs(ax[0]-zero[0]-25*factor)<.07 and abs(ax[1]-zero[1]-13*factor)<.07
    assert abs(ay[0]-zero[0]+25*factor)<.07 and abs(ay[1]-zero[1]-13*factor)<.07
    # R6 close-ups retained visible sampling grain. Budget additional
    # Cycles samples only for genuine 240% review images; CLOSED/context
    # retain original settings and lighting. Never post-filter evidence.
    high_density=ppu>25*math.sqrt(2)*1.5
    scene.cycles.samples=80 if high_density else 40
    scene.cycles.adaptive_threshold=.028 if high_density else .055
    if hasattr(scene.cycles,"adaptive_min_samples"):
        scene.cycles.adaptive_min_samples=16 if high_density else 0
    path=OUT/(name+".png");scene.render.filepath=str(path)
    bpy.ops.render.render(write_still=True)
    assert path.stat().st_size>1000
    receipt["renders"][name]={"file":path.name,"sha256":sha(path),"size":[n,n],"world_zero_px":zero,
                              "pixels_per_source_unit":ppu,"source_context":context,"new_local_lights":open_lighting,"standalone_cave_lighting":cave_view,"cycles_samples":scene.cycles.samples,"adaptive_threshold":scene.cycles.adaptive_threshold}
    dump()
native_ppu=25*math.sqrt(2)
frame(pts,native_ppu)
render("mine_R6_1_CLOSED_original",feature,native_ppu)
render("mine_R6_1_OPEN_geometry",new_objects,native_ppu)
detail_pts=[o.matrix_world@Vector(v) for o in new_objects for v in o.bound_box]
frame(detail_pts,native_ppu*2.4)
render("mine_R6_1_OPEN_detail_240",new_objects,native_ppu*2.4)
# Five actual camera crops at native 240% scale (not enlarged screenshots,
# thumbnails, generated concept art or synthetic sprite sheets).
for ore,p in ore_review_centres.items():
    centre=p["centre"];ppu=native_ppu*2.4;n=512
    scene.render.resolution_x=n;scene.render.resolution_y=n;cam.data.ortho_scale=n/ppu
    cam.location=right*centre.dot(right)+up*centre.dot(up)+toward*200
    bpy.context.view_layer.update()
    render("ore_240_"+ore,new_objects,ppu)
    receipt["renders"]["ore_240_"+ore]["station"]=p["station"]
    dump()
# Native-density close-up of the actual new winch and rope assembly.
ppu=native_ppu*2.4;n=384;centre=point(4.30,16.3,floor_z+1.25)
scene.render.resolution_x=n;scene.render.resolution_y=n;cam.data.ortho_scale=n/ppu
cam.location=right*centre.dot(right)+up*centre.dot(up)+toward*200
bpy.context.view_layer.update()
render("mine_R6_1_hoist_detail_240",new_objects,ppu)
# Additional native-density evidence of the actual blind alcove and lodes.
ppu=native_ppu*2.4;n=640;centre=point(-2.4,17.0,floor_z+2.55)
scene.render.resolution_x=n;scene.render.resolution_y=n;cam.data.ortho_scale=n/ppu
cam.location=right*centre.dot(right)+up*centre.dot(up)+toward*200
bpy.context.view_layer.update()
render("mine_R6_1_lingmai_recess_240",new_objects,ppu)
# Same exact parcel with preserved surrounding mining compound for seam review.
context_objects=[original_mine[n] for n in sorted(open_preserved)]+new_objects
context_pts=[o.matrix_world@Vector(v) for o in context_objects for v in o.bound_box]
frame(context_pts,native_ppu)
render("mine_R6_1_OPEN_context",context_objects,native_ppu,True)
assert sha(SOURCE)==SOURCE_HASH and sha(LIVING/"complete_manifest.json")==MANIFEST_HASH
receipt["source_unchanged"]=True
receipt["complete"]=True
receipt["geometry_gate"]="PASS_SOURCE_PROBES" if receipt["clear_anchors"]==10 and receipt["clear_routes"]==10 else "HOLD_BLOCKED_ANCHORS_OR_ROUTES"
receipt["preserved_side_hoist_feature_count"]=len(retained_feature)
receipt["seam_correction"]="single continuous manifold floor; visual review of revised render required"
dump()
print("KK_R6_1_PREMIUM_CAVE_ARCHITECTURE_COMPLETE",receipt["new_meshes"],receipt["clear_anchors"],receipt["clear_routes"],receipt["ore_station_counts"],receipt["geometry_gate"],flush=True)
# Keep artifact even if a physical route fails. CI must not advertise success.
assert receipt["geometry_gate"]=="PASS_SOURCE_PROBES", "KK_R2 source geometry requires clearance correction"
