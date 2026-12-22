"""Realm30 derivative of owner-approved Golden A/B/C Blender authoring. No canonical activation."""
import sys, math, json, hashlib, random, shutil, os
from pathlib import Path
import bpy
import numpy as np
from mathutils import Vector
sys.path.insert(0,str(Path(__file__).resolve().parent))
from pve_pxt06_layout import W,H,field,smooth
from pve_pxt06_ingest import fetch,choose,download,basename,keys_ci
tag,orig,ag03,ag04,ag05,out=sys.argv[sys.argv.index("--")+1:]
orig,ag03,ag04,ag05,out=map(lambda p:Path(p).resolve(),(orig,ag03,ag04,ag05,out))
assert tag.startswith("R") and 1<=int(tag[1:])<=30
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with open(p,"rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
pins={"AG03":"4cdf327a2a00469e7cc90b4e311d93b9e80bae5d3a71c3ac64a81b36c4925860","AG04":"3e2abb7d97ccb9c13de34c56bc9b66f795a01108cd0d5070cf17e08e30761d8f","AG05":"af4be962144b11eafe96b0d707cfa6eeb8ff122eebd00901b059c49da7625e73"}
old=json.loads((orig/"pxt06-source/scene_receipt.json").read_text())
assert old["art_only"] and not old["physical_activation"]
assert sha(orig/"pxt06-source/terrain.blend")==old["blend_sha256"]=="448440e82c11186b58c2febc75d0834be3d081feecc0256ab34e42847153a429"
prov=json.loads((orig/"pxt06-assets/provenance.json").read_text())
assert prov["license"]=="CC0" and all(x["license"]=="CC0" for x in prov["assets"].values())
receipts={}
for k,p in (("AG03",ag03),("AG04",ag04),("AG05",ag05)):
    r=json.loads((p/"receipt.json").read_text())
    assert r["art_only"] and not r["physical_activation"] and r["source_blend_sha256"]==old["blend_sha256"]
    assert sha(p/"studio.blend")==r["blend_sha256"]==pins[k] and sha(p/"studio.png")==r["studio_sha256"]
    receipts[k]=r
# Small approved external CC0 material, use existing Poly Haven ingest and integrity checks.
# Failure remains visible; do not silently substitute an unverified asset.
# Offline exact approved material from original A archive.
ext=Path("approved-a/source_cc0").resolve()
source_manifest=json.loads((ext/"provenance.json").read_text())
leafpath=ext/"forest_leaves_02_diffuse_2k.jpg"
assert source_manifest["license"]=="CC0" and leafpath.is_file()
assert sha(Path("approved-a/GOLDEN_A.blend"))=="2ac01919731c49c7de63976b3f1326a82db0ec65835a6aab99ba33c33ca17fa3"
bpy.ops.wm.open_mainfile(filepath=str(orig/"pxt06-source/terrain.blend"))
s=bpy.context.scene;cam=s.camera
assert cam and cam.data.type=="ORTHO"
camera={"location":list(cam.location),"rotation":list(cam.rotation_euler),"ortho_scale":cam.data.ortho_scale}
# Recover original packed material images by their actual linked source sockets.
oldmat=bpy.data.materials["PXT06 curated terrain PBR"]
source_images={}
for n in oldmat.node_tree.nodes:
    if n.bl_idname=="ShaderNodeHueSaturation" and n.inputs["Color"].is_linked:
        image=getattr(n.inputs["Color"].links[0].from_node,"image",None)
        if image:
            for key in ("leafy_grass","forest_floor","grass_path_2","mossy_rock","grassy_cobblestone"):
                if key in (image.name+" "+image.filepath).lower():source_images[key]=image
assert len(source_images)==5,source_images.keys()
source_images["forest_leaves_02"]=bpy.data.images.load(str(leafpath),check_existing=True)
source_images["forest_leaves_02"].pack()
from professional_blender_craft import source_pbr,terrain_finish,fluid_finish,photo_rock_collection
pbr_images=source_pbr(orig/"pxt06-assets",prov)
models={}
for o in list(s.objects):
    if o.type=="MESH":
        for k in ("rock_moss_set_01","fern_02","weed_plant_02","shrub_02"):
            if o.name.startswith(k+"_") and o.data not in models.setdefault(k,[]):models[k].append(o.data)
assert all(models.get(k) for k in ("rock_moss_set_01","fern_02","weed_plant_02","shrub_02"))
for o in list(s.objects):
    if o.type not in ("CAMERA","LIGHT"):bpy.data.objects.remove(o,do_unlink=True)
# All three use the same orthographic camera and frame. Positions are ART-domain
# only, not the live Godot route/spawn/footprint system.
# New independent production recipes, using the original A/B/C authoring functions.
catalog=json.loads((Path(__file__).parent/"realm30_blender_catalog.json").read_text())
profile=next(x for x in catalog["maps"] if x["id"]==tag)
biome=profile["biome"];layout=profile["layout"];hero=profile["hero"];wet=profile["water"];rng=random.Random(profile["seed"])
# Owner approved the existing art style: composition only, independently authored
# route/clearing/focal hierarchy for each realm. Do not alter asset geometry or shaders.
composition_catalog=json.loads((Path(__file__).parent/"realm30_composition_v2.json").read_text())
cfg=composition_catalog["maps"][tag]
assert cfg["name"]==profile["name"]
craft_mode=os.environ.get("TMB_JX3D_CANDIDATE","")
if craft_mode:
    import pve_pxt06_jx3d_transfer as craft
    profile,cfg=craft.recipe(craft_mode,tag,profile,cfg)
    biome=profile["biome"];layout=profile["layout"];hero=profile["hero"];wet=profile["water"];rng=random.Random(profile["seed"])
lake=cfg["lake"]
def catmull(points):
    q=[np.asarray(p,dtype=float) for p in points];out=[]
    for i in range(len(q)-1):
        a=q[max(i-1,0)];b=q[i];c=q[i+1];d=q[min(i+2,len(q)-1)]
        for t in np.linspace(0,1,12,endpoint=False):
            v=.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t*t*t)
            out.append(tuple(v))
    return out+[tuple(q[-1])]
route=catmull(cfg["path"]);branch=catmull(cfg["branch"]);river=catmull(cfg["river"]) if cfg["river"] else []
extra_routes=[catmull(q) for q in cfg.get("extra_routes",[])]
def radial(u,v,g):return np.sqrt(((u-g[0])/g[2])**2+((v-g[1])/g[3])**2)
def eval_fields(u,v):
    u,v=np.asarray(u),np.asarray(v)
    pd,_=field(u,v,route);bd,_=field(u,v,branch)
    d=np.minimum(pd,bd*1.32)
    for extra in extra_routes:
        ed,_=field(u,v,extra);d=np.minimum(d,ed*1.25)
    edge=3.0*np.sin(u*.049+v*.027)+2.0*np.sin(v*.061-u*.021)
    road=smooth((cfg["road_width"]-d+edge)/19)
    wood=np.zeros(np.broadcast_shapes(u.shape,v.shape))
    for g in cfg["groves"]:wood=np.maximum(wood,smooth((1.25-radial(u,v,g))/.55))
    court_spec=cfg["court"]
    court_distance=radial(u,v,court_spec)
    if layout in ("court","terrace","chamber"):
        # Rounded rectangular precinct, rather than a circular patch under a building.
        court_distance=(((np.abs((u-court_spec[0])/court_spec[2]))**4)+((np.abs((v-court_spec[1])/court_spec[3]))**4))**.25
    c=smooth((1.04-court_distance)/.18)
    for extra in cfg.get("extra_courts",[]):
        e=radial(u,v,extra)
        c=np.maximum(c,smooth((1.04-e)/.18))
    clearing=smooth((1.13-radial(u,v,cfg["clear"]))/.30)
    height=.72+.06*np.sin(u*.012)*np.cos(v*.017)+.025*np.sin(u*.046+v*.034)
    for x,y,rx,ry,h in cfg["ridges"]:height+=h*np.exp(-2.1*(((u-x)/rx)**2+((v-y)/ry)**2))
    # Local shallow slope-dependent erosion; never displace authored road/court/clearing.
    erosion=(.058*np.sin(u*.036+v*.018)*np.sin(v*.053-u*.012)+.034*np.sin(u*.093+v*.076))
    protected=np.maximum.reduce([road,c,clearing])
    if craft_mode:
        lots=craft.lot_mask(u,v,cfg,smooth)
        protected=np.maximum(protected,lots)
        height+=craft.relief(u,v,cfg,protected)
        height=height*(1-lots)+.74*lots
    height+=erosion*(1-protected)*(.45+.55*wood)
    height=height*(1-road*.78)+.72*road*.78
    height=height*(1-clearing*.72)+.72*clearing*.72
    # real continuous terrain, separate low stone court terrace for C
    floor=1.02 if layout in ("court","terrace") else .74
    height=height*(1-c)+floor*c
    shore=np.zeros_like(height);depth=np.zeros_like(height)
    if river:
        rd,rw=field(u,v,river);rw=np.maximum(24,rw+5*np.sin(v*.019)+3*np.sin(v*.064))
        bank=smooth((rw+28-rd)/32)
        bed=-.26+.08*np.sin(v*.024)
        height=height*(1-bank)+bed*bank
        shore=smooth((rw+45-rd)/25)
        depth=np.clip((.30-height)/.65,0,1)
    if lake:
        ld=radial(u,v,lake)+.07*np.sin(u*.025+v*.012)
        bank=smooth((1.15-ld)/.25)
        height=height*(1-bank)-.32*bank
        shore=np.maximum(shore,smooth((1.26-ld)/.20))
        depth=np.clip((.30-height)/.65,0,1)
    wood*=1-np.maximum.reduce([road,c,clearing*.80,shore*.85])
    if craft_mode:wood*=1-lots
    return height,road,wood,shore,c,depth,d
def xyz(u,v,z=None):
    if z is None:z=float(eval_fields(u,v)[0])
    return ((u-W/2)/50+(v-H/2)/26,(u-W/2)/50-(v-H/2)/26,z)
# Broad heightfield with smooth roads and real river incision; no legacy terrain.
xs=np.arange(-240,W+241,8);ys=np.arange(-320,H+321,8);U,V=np.meshgrid(xs,ys);Z,road,wood,shore,court,depth,_=eval_fields(U,V)
nx=len(xs);ny=len(ys)
verts=np.stack(((U-W/2)/50+(V-H/2)/26,(U-W/2)/50-(V-H/2)/26,Z),axis=-1).reshape(-1,3)
faces=[(j*nx+i,(j+1)*nx+i,(j+1)*nx+i+1,j*nx+i+1) for j in range(ny-1) for i in range(nx-1)]
def meshobj(name,vs,fs):
    me=bpy.data.meshes.new(name);me.from_pydata(vs,[],fs);me.update()
    o=bpy.data.objects.new(name,me);s.collection.objects.link(o);return o
ground=meshobj("GOLDEN "+tag+" continuous landscape",verts.tolist(),faces)
for p in ground.data.polygons:p.use_smooth=True
for name,a in (("route",road),("woodland",wood),("shore",shore),("court",court)):
    at=ground.data.attributes.new(name,"FLOAT","POINT");at.data.foreach_set("value",np.ascontiguousarray(a.ravel(),dtype=np.float32))
def rgb(h):
    c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return tuple(x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in c)+(1,)
def mat(name):
    m=bpy.data.materials.new(name);m.use_nodes=True;return m,m.node_tree,next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
def link(t,a,b):t.links.new(a,b)
def mix(t,a,b,f,label):
    n=t.nodes.new("ShaderNodeMixRGB");n.label=label
    for inp,val in ((n.inputs[0],f),(n.inputs[1],a),(n.inputs[2],b)):
        if isinstance(val,(int,float,tuple,list)):inp.default_value=val
        else:link(t,val,inp)
    return n.outputs[0]
def ramp(t,f,stops,label):
    n=t.nodes.new("ShaderNodeValToRGB");n.label=label
    r=n.color_ramp;r.interpolation="EASE"
    for i,(p,c) in enumerate(stops):
        e=r.elements[i] if i<2 else r.elements.new(p);e.position=p;e.color=rgb(c)
    link(t,f,n.inputs["Fac"]);return n.outputs["Color"]
m,t,bs=mat("Golden biome PBR and art pigments "+tag)
geo=t.nodes.new("ShaderNodeNewGeometry");pos=geo.outputs["Position"]
def noise(scale,detail):
    n=t.nodes.new("ShaderNodeTexNoise");n.inputs["Scale"].default_value=scale;n.inputs["Detail"].default_value=detail;link(t,pos,n.inputs["Vector"]);return n.outputs["Fac"]
macro=noise(.20,1.8);meso=noise(1.1,2)
def tex(key,scale):
    q=t.nodes.new("ShaderNodeVectorMath");q.operation="SCALE";q.inputs["Scale"].default_value=scale;link(t,pos,q.inputs[0])
    n=t.nodes.new("ShaderNodeTexImage");n.image=source_images[key];n.projection="BOX";n.projection_blend=.15;link(t,q.outputs["Vector"],n.inputs["Vector"]);return n.outputs["Color"]
def tone(key,stops,weight,scale):
    a=ramp(t,macro,stops,key+" macro pigments");b=tex(key,scale)
    return mix(t,a,b,weight,key+" real source surface")
a0,a1,a2=profile["palette"]
ground_source="leafy_grass" if biome in ("bamboo","pine","willow","jade","wind") else "mossy_rock"
grass=tone(ground_source,[(.08,a0),(.54,a1),(.91,a2)],.38 if ground_source=="leafy_grass" else .20,.37)
floor=tone("forest_leaves_02" if ground_source=="leafy_grass" else "mossy_rock",[(.08,a0),(.53,a1),(.94,a2)],.38 if ground_source=="leafy_grass" else .19,.44)
path=tone("grass_path_2",[(.08,"977C56"),(.55,"BDA47C"),(.95,"D4BF9C")],.46,.43)
stone=tone("grassy_cobblestone",[(.1,"787E72"),(.55,"A1A391"),(.95,"BCBCAE")],.66,.40)
bank=tone("mossy_rock",[(.08,"4D6455"),(.55,"829078"),(.94,"B4B09A")],.46,.43)
def attr(name):
    n=t.nodes.new("ShaderNodeAttribute");n.attribute_name=name;return n.outputs["Fac"]
color=mix(t,grass,floor,attr("woodland"),"forest floor transitions")
color=mix(t,color,stone if layout in ("court","terrace","chamber") else path,attr("route"),"authored circulation")
color=mix(t,color,bank,attr("shore"),"damp natural edge")
color=mix(t,color,stone,attr("court"),"landmark court")
link(t,color,bs.inputs["Base Color"]);bs.inputs["Roughness"].default_value=.84
bump=t.nodes.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.18;bump.inputs["Distance"].default_value=.045
link(t,meso,bump.inputs["Height"]);link(t,bump.outputs["Normal"],bs.inputs["Normal"]);ground.data.materials.append(m)
terrain_finish(t,bs,pos,color,attr,pbr_images,ground_source,biome)
# Import exact standalone source collections (not studio floors, cameras or scenes).
names3=("AG03_BAMBOO_FULL","AG03_BAMBOO_YOUNG","AG03_BAMBOO_LEAN","AG03_PLUM","AG03_TUFT_0","AG03_TUFT_1","AG03_TUFT_2","AG03_TUFT_3")
names5=("AG05_PAVILION","AG05_BRIDGE","AG05_LANTERN","AG05_STELA")
collections={};heights={}
for group,p,names in (("AG03",ag03,names3),("AG05",ag05,names5)):
    with bpy.data.libraries.load(str(p/"studio.blend"),link=False) as (available,loaded):
        assert all(n in available.collections for n in names)
        loaded.collections=list(names)
    for name,col in zip(names,loaded.collections):
        assert col is not None
        row=next(a for a in receipts[group]["assets"] if a["collection"]==name)
        col.instance_offset=Vector(row["origin"]);collections[name]=col
        vv=[o.matrix_world@Vector(v) for o in col.all_objects if o.type=="MESH" for v in o.bound_box]
        assert vv,name;heights[name]=max(v.z for v in vv)-min(v.z for v in vv)
# Retain source bamboo, plum, water and pavilion collections. Create new biome
# geometry through existing World Factory functions, never use 2D atlas sprites.
import ast
factory=Path(__file__).parent/"factory.py"
tree=ast.parse(factory.read_text())
nodes=[n for n in tree.body if isinstance(n,(ast.Import,ast.ImportFrom,ast.FunctionDef)) or isinstance(n,ast.Assign) and all(isinstance(t,ast.Name) and t.id in {"PPU","EL","M"} for t in n.targets)]
F={"__name__":"realm30_world_geometry"}
exec(compile(ast.Module(body=nodes,type_ignores=[]),str(factory),"exec"),F)
def register_geometry(name,fn):
    before=set(s.objects);fn();bpy.context.view_layer.update()
    objs=[o for o in s.objects if o not in before]
    assert objs,name
    col=bpy.data.collections.new(name)
    for o in objs:
        col.objects.link(o)
        for c0 in list(o.users_collection):
            if c0!=col:c0.objects.unlink(o)
    vv=[o.matrix_world@Vector(v) for o in objs if o.type=="MESH" for v in o.bound_box]
    assert vv,name
    col.instance_offset=Vector((0,0,min(v.z for v in vv)))
    collections[name]=col;heights[name]=max(v.z for v in vv)-min(v.z for v in vv)
# Shared premium biome geometry. Local deterministic seeds leave map placement RNG unchanged.
from premium_environment_assets import build as premium_build
def tree_asset(kind,i):
    asset=("pine" if kind in ("pine","wind","jade","snow") else
           "willow" if kind=="willow" else
           "deadwood" if kind in ("waste","ash","blood","ruin") else "rock")
    if kind in ("cave","volcanic"):
        photo_rock_collection(models["rock_moss_set_01"],s,i,kind)
    else:
        premium_build(F,asset,i,kind)
if biome!="bamboo":
    grove_names=tuple("AG03_REALM_"+str(i) for i in range(3))
    for i,n in enumerate(grove_names):register_geometry(n,lambda i=i:tree_asset(biome,i))
else:
    # Original high-detail bamboo is the approved Golden source, not the placeholder pine.
    grove_names=names3[:3]
def replace_master(name,kind,variant=0):
    # Fit the new reusable master to the existing source footprint. Keep original
    # collection origin conventions and placement/rotation/scale in the map.
    old_col=collections[name]
    old_bounds=[o.matrix_world@Vector(v) for o in old_col.all_objects if o.type=="MESH" for v in o.bound_box]
    assert old_bounds,name
    span=[max(v[i] for v in old_bounds)-min(v[i] for v in old_bounds) for i in range(3)]
    register_geometry(name,lambda:premium_build(F,kind,variant,biome))
    col=collections[name]
    new_bounds=[o.matrix_world@Vector(v) for o in col.all_objects if o.type=="MESH" for v in o.bound_box]
    extent=[max(v[i] for v in new_bounds)-min(v[i] for v in new_bounds) for i in range(3)]
    from mathutils import Matrix
    scale=min(span[i]/max(extent[i],1e-5) for i in range(2))
    assert .05<scale<20,(name,span,extent)
    center=Vector(((max(v.x for v in new_bounds)+min(v.x for v in new_bounds))/2,(max(v.y for v in new_bounds)+min(v.y for v in new_bounds))/2,min(v.z for v in new_bounds)))
    transform=Matrix.Scale(scale,4)@Matrix.Translation(-center)
    for obj in col.all_objects:obj.matrix_world=transform@obj.matrix_world
    col.instance_offset=Vector((0,0,0));heights[name]=extent[2]*scale
for name,kind in (("AG05_PAVILION","pavilion"),("AG05_BRIDGE","bridge"),("AG05_LANTERN","lantern"),("AG05_STELA","stela")):
    replace_master(name,kind)
for i,name in enumerate(names3[4:]):replace_master(name,"grass",i)
if hero!="pavilion":register_geometry("AG05_REALM_HERO",lambda:premium_build(F,hero,int(tag[1:]),biome))
# These collections replace low-detail undergrowth and tiny non-green biome props.
for name,kind in (("AG03_PREMIUM_GRASS","grass"),("AG03_PREMIUM_SHRUB","shrub"),("PREMIUM_DEBRIS","debris")):
    register_geometry(name,lambda kind=kind:premium_build(F,kind,0,biome))

if craft_mode:
    for name,kind in (("AG05_JX_WORKSHOP","workshop"),("AG05_JX_STOREHOUSE","storehouse"),("AG05_JX_DWELLING","dwelling"),("AG05_JX_HERB_PLOT","herbs"),("AG05_JX_RUIN","ruin")):
        if any(a[0]==name for a in cfg["accents"]):register_geometry(name,lambda kind=kind:craft.build(F,kind))

def instance(name,u,v,scale=1,rot=0,z=None):
    o=bpy.data.objects.new(name+" placement",None);o.instance_type="COLLECTION";o.instance_collection=collections[name]
    s.collection.objects.link(o);o.location=xyz(u,v,z);o.scale=(scale,)*3;o.rotation_euler.z=rot;return o
def place_model(key,u,v,width,angle):
    data=rng.choice(models[key]) # preserve original placement RNG sequence
    if key=="rock_moss_set_01" and width>=.8:
        # Retain the original curated real rock meshes for the larger rock accents.
        o=bpy.data.objects.new("GOLDEN "+key,data);s.collection.objects.link(o);o.location=xyz(u,v);o.scale=(width,)*3;o.rotation_euler.z=angle;return o
    name="PREMIUM_DEBRIS" if key=="rock_moss_set_01" else ("AG03_PREMIUM_SHRUB" if key=="shrub_02" else "AG03_PREMIUM_GRASS")
    # Scale small detail in proportion to the old scatter width.
    return instance(name,u,v,width,angle)
def safe(u,v,clearance=0):
    z,r,w,sh,c,dp,d=eval_fields(u,v)
    # Reserve the authored monument footprints, including secondary landmarks.
    if any(math.hypot(u-a[1],v-a[2])<100*a[3]+clearance for a in cfg["accents"]):return False
    if math.hypot(u-cfg["focus"][0],v-cfg["focus"][1])<125+clearance:return False
    return float(d)>cfg["road_width"]+13+clearance and float(c)<.07 and float(dp)<.01 and float(sh)<.48 and radial(u,v,cfg["clear"])>1
# Bamboo belts: sample only authored habitat masses; clearance excludes routes, court,
# water and quiet clearing. Vary group size and orientation within a coherent canopy.
anchors=[];groups=[[],[],[]]
for g in cfg["groves"]:
    local=[]
    for trial in range(230):
        u=g[0]+rng.uniform(-1,1)*g[2];v=g[1]+rng.uniform(-1,1)*g[3]
        if radial(u,v,g)>1 or not safe(u,v,8) or any(math.hypot(u-a[0],v-a[1])<48 for a in anchors):continue
        k=rng.choices((0,1,2),(5,2,3))[0];h=g[4]*rng.uniform(.76,1.13)
        a=(u,v,h,k);anchors.append(a);local.append(a);groups[k].append(a)
        if len(local)>=cfg["grove_limit"]:break
assert len(anchors)>=12
def gn_group(name,items):
    mesh=bpy.data.meshes.new(name+" points");mesh.from_pydata([xyz(a[0],a[1],float(eval_fields(a[0],a[1])[0])-.025) for a in items],[],[]);mesh.update()
    sc=mesh.attributes.new("bwf_scale","FLOAT_VECTOR","POINT");ro=mesh.attributes.new("bwf_rotation","FLOAT_VECTOR","POINT")
    for i,a in enumerate(items):
        k=a[2]/heights[name];sc.data[i].vector=(k*.84,k*.84,k*.70) if biome in ("cave","volcanic","astral","storm") else (k,k,k);ro.data[i].vector=(0,0,rng.uniform(-1.0,1.0))
    o=bpy.data.objects.new("GOLDEN "+name,mesh);s.collection.objects.link(o)
    ng=bpy.data.node_groups.new("GOLDEN "+name,"GeometryNodeTree")
    for d in ("INPUT","OUTPUT"):ng.interface.new_socket(name="Geometry",in_out=d,socket_type="NodeSocketGeometry")
    n=ng.nodes;l=ng.links;ip=n.new("NodeGroupInput");op=n.new("NodeGroupOutput")
    points=n.new("GeometryNodeMeshToPoints");points.mode="VERTICES";ci=n.new("GeometryNodeCollectionInfo");ci.inputs["Collection"].default_value=collections[name];ci.inputs["Separate Children"].default_value=False
    inst=n.new("GeometryNodeInstanceOnPoints")
    l.new(ip.outputs["Geometry"],points.inputs["Mesh"]);l.new(points.outputs["Points"],inst.inputs["Points"]);l.new(ci.outputs["Instances"],inst.inputs["Instance"])
    for key,socket in (("bwf_scale","Scale"),("bwf_rotation","Rotation")):
        at=n.new("GeometryNodeInputNamedAttribute");at.data_type="FLOAT_VECTOR";at.inputs["Name"].default_value=key
        if socket=="Rotation":
            r=n.new("FunctionNodeEulerToRotation");l.new(at.outputs["Attribute"],r.inputs[0]);l.new(r.outputs[0],inst.inputs[socket])
        else:l.new(at.outputs["Attribute"],inst.inputs[socket])
    l.new(inst.outputs["Instances"],op.inputs["Geometry"]);o.modifiers.new("Authored grove instances","NODES").node_group=ng
for name,items in zip(grove_names,groups):
    if items:gn_group(name,items)
# Explicit hierarchy: hero landmark, two or three small framed accents, no props
# throughout the arena. Grass clusters follow habitat/road edges, not a uniform grid.
fx,fy=cfg["focus"]
hero_scale=cfg.get("hero_scale",1.12 if hero in ("hall","pagoda","gate") else 1.25)
if tag=="R30":hero_scale*=.90 # fit existing landmark within locked camera
instance("AG05_PAVILION" if hero=="pavilion" else "AG05_REALM_HERO",fx,fy,hero_scale,0)
for u,v in ((fx-85,fy+75),(fx+83,fy+72)):instance("AG05_LANTERN" if biome in ("bamboo","pine","jade","willow","wind") else "AG05_STELA",u,v,.76)
if biome in ("bamboo","jade","willow"):
    for u,v in ((fx-115,fy-5),(fx+135,fy+10)):
        if float(eval_fields(u,v)[5])<.01:instance("AG03_PLUM",u,v,.95)
for name,u,v,scale,rot in cfg["accents"]:
    assert name in collections,name
    if float(eval_fields(u,v)[5])<.01:
        instance(name,u,v,scale,rot)
if river:
    u,v,rot=cfg["bridge"]
    instance("AG05_BRIDGE",u,v,1.05,rot,z=.72)
# Small habitat-edge colonies from existing tuft and photo mesh library.
under=[];rocks=[]
for trial in range(1800):
    u=rng.uniform(0,W);v=rng.uniform(70,H-60);z,r,w,sh,c,dp,d=map(float,eval_fields(u,v))
    if c>.09 or dp>.01 or d<cfg["road_width"] or radial(u,v,cfg["clear"])<1.02:continue
    if any(math.hypot(u-a[1],v-a[2])<85*a[3] for a in cfg["accents"]):continue
    if math.hypot(u-fx,v-fy)<110:continue
    nearwood=.17<w<.78;nearpath=cfg["road_width"]+3<d<cfg["road_width"]+33 and rng.random()<.17;nearbank=river and .22<sh<.86
    if not (nearwood or nearpath or nearbank) or any(math.hypot(u-a[0],v-a[1])<24 for a in under):continue
    under.append((u,v))
    if biome not in ("bamboo","pine","jade","willow","wind"):place_model("rock_moss_set_01",u,v,rng.uniform(.25,.65),rng.uniform(0,6.28))
    elif rng.random()<.72:instance(rng.choice(names3[4:]),u,v,rng.uniform(.72,1.4),rng.uniform(0,6.28))
    else:place_model(rng.choice(("fern_02","weed_plant_02","shrub_02")),u,v,rng.uniform(.45,1.0),rng.uniform(0,6.28))
    if len(under)>=(110 if biome in ("bamboo","pine","jade","willow","wind") else 55):break
# Secondary low groundcover patches use real photo mesh material/UV. Independent RNG:
# keep existing macro anchor sampling unchanged. Reserve the combat and architecture.
cover_rng=random.Random(profile["seed"]+7141);cover=[]
if biome in ("bamboo","pine","jade","willow","wind","snow"):
    for attempt in range(1600):
        u=cover_rng.uniform(40,W-40);v=cover_rng.uniform(85,H-70)
        z,r,w,sh,c,dp,d=map(float,eval_fields(u,v))
        if dp>.005 or c>.04 or d<cfg["road_width"]+7 or radial(u,v,cfg["clear"])<1.10:continue
        if math.hypot(u-fx,v-fy)<145 or any(math.hypot(u-a[1],v-a[2])<100*a[3] for a in cfg["accents"]):continue
        patch=(.18+.82*w)*(.5+.5*math.sin(u*.018+v*.022)**2)
        if cover_rng.random()>patch*.60 or any(math.hypot(u-a[0],v-a[1])<19 for a in cover):continue
        cover.append((u,v))
        name="AG03_PREMIUM_GRASS" if cover_rng.random()<.78 else "AG03_PREMIUM_SHRUB"
        instance(name,u,v,cover_rng.uniform(.45,.85),cover_rng.uniform(0,6.28))
        if len(cover)>=180:break
for u,v,h,k in anchors[::5]:
    u+=rng.uniform(-28,28);v+=rng.uniform(-22,22)
    if safe(u,v):place_model("rock_moss_set_01",u,v,rng.uniform(.8,1.9),rng.uniform(0,6.28));rocks.append((u,v))
if river or lake:
    # The recovered AG04 material is compatible with a new curved bed via WaterDepth.
    with bpy.data.libraries.load(str(ag04/"studio.blend"),link=False) as (a,b):
        assert "brook_water" in a.materials;b.materials=["brook_water"]
    watermat=b.materials[0];assert watermat
    wb=next(n for n in watermat.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
    wb.inputs["Roughness"].default_value=.22;wb.inputs["Transmission Weight"].default_value=.28
    for n in watermat.node_tree.nodes:
        if n.type=="BUMP":n.inputs["Strength"].default_value=.12;n.inputs["Distance"].default_value=.025
    waterverts=[];waterfaces=[];colors=[];waterdepth=[];lookup={}
    # exact actual bed intersection, pad one mesh-cell beyond shoreline, no painted strip.
    for j in range(ny-1):
        for i in range(nx-1):
            corners=((j,i),(j+1,i),(j+1,i+1),(j,i+1))
            if min(float(Z[y,x]) for y,x in corners)>.40:continue
            face=[]
            for y,x in corners:
                if (y,x) not in lookup:
                    lookup[(y,x)]=len(waterverts);waterverts.append(xyz(float(U[y,x]),float(V[y,x]),.30))
                    d=float(depth[y,x]);waterdepth.append(d);wc={1:("A0C4A2","237C75"),2:("F7A246","B92D12"),3:("B07573","632A42"),4:("D0E7EA","81B7CD"),5:("A0B5D5","495C99")}[wet];a=rgb(wc[0]);b0=rgb(wc[1]);colors.append(tuple(a[k]*(1-d)+b0[k]*d for k in range(4)))
                face.append(lookup[(y,x)])
            waterfaces.append(tuple(face))
    water=meshobj("GOLDEN "+tag+" shallow curved river",waterverts,waterfaces);water.data.materials.append(watermat)
    if wet==2:
        wb.inputs["Transmission Weight"].default_value=0
        wb.inputs["Emission Color"].default_value=rgb("E44912");wb.inputs["Emission Strength"].default_value=.45
    at=water.data.color_attributes.new(name="WaterDepth",type="FLOAT_COLOR",domain="POINT")
    at.data.foreach_set("color",np.ascontiguousarray(colors,dtype=np.float32).ravel())
    da=water.data.attributes.new("CraftDepth","FLOAT","POINT");da.data.foreach_set("value",np.asarray(waterdepth,dtype=np.float32))
    fluid_finish(watermat,wet)
    # Natural pebble and plant colonies, away from bridge and road.
    for trial in range(500):
        u=rng.uniform(0,W);v=rng.uniform(70,H-60);z,r,w,sh,c,dp,d=map(float,eval_fields(u,v))
        if not (.24<sh<.95 and dp<.22 and d>73) or any(math.hypot(u-a[0],v-a[1])<28 for a in rocks):continue
        place_model("rock_moss_set_01",u,v,rng.uniform(.27,.70),rng.uniform(0,6.28));rocks.append((u,v))
        if len(rocks)>=30:break
# Readable natural lighting, not heavy fog or blanket stylization.
s.view_settings.view_transform="AgX";s.view_settings.look="AgX - Medium High Contrast";s.view_settings.exposure=.45
bg=s.world.node_tree.nodes.get("Background");bg.inputs["Strength"].default_value=.70;bg.inputs["Color"].default_value=(.82,.91,1,1)
sun=bpy.data.lights["warm late morning"];sun.energy=2.8;sun.color=(1,.96,.86);sun.angle=math.radians(9)
s.render.engine="CYCLES";s.cycles.device="CPU";s.cycles.samples=48;s.cycles.use_denoising=True;s.cycles.adaptive_threshold=.035
s.render.threads_mode="FIXED";s.render.threads=4
s.render.resolution_x=1280;s.render.resolution_y=720;s.render.resolution_percentage=100
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB"
assert camera=={"location":list(cam.location),"rotation":list(cam.rotation_euler),"ortho_scale":cam.data.ortho_scale}
bpy.context.view_layer.update()
bpy.ops.file.pack_all()
png=out/("GOLDEN_"+tag+".png");blend=out/("GOLDEN_"+tag+".blend")
s.render.filepath=str(png);bpy.ops.wm.save_as_mainfile(filepath=str(blend));bpy.ops.render.render(write_still=True)
from PIL import Image
assert Image.open(png).size==(1280,720)
r={"candidate":tag,"name":cfg["name"],"art_only":True,"physical_activation":False,"owner_visual_accepted":False,"blender":bpy.app.version_string,"camera":camera,"dimensions":[1280,720],"composition":cfg,"asset_revision":"PROFESSIONAL_CRAFT_V2","craft_groundcover_anchors":cover,"craft_pbr_channels":sorted([list(k) for k in pbr_images]),"craft_rock_source":"PXT06 recovered CC0 glTF meshes for cave and volcanic biomes","craft_research_commit":"da79dfe15135854646b9d3bc7bf195d64ed2d3bf","composition_revision":cfg.get("revision","V2_OWNER_STYLE_LOCK"),"realm_profile":profile,"grove_anchors":anchors,"understory_anchors":under,"rock_anchors":rocks,"source_blend_sha256":old["blend_sha256"],"collection_pins":pins,"source_license":prov["license"],"external_material":source_manifest,"files":{p.name:sha(p) for p in (png,blend)}}
if craft_mode:
    r.update(asset_revision=craft.REV,craft_candidate=craft_mode,source_jx3d_tree=craft.SOURCE_TREE,source_method="independent implementation, retained PXT06/07 CC0 and TMB masters",canonical_activation=False)
(out/"receipt.json").write_text(json.dumps(r,indent=2));print("GOLDEN_RECEIPT",tag,len(anchors),len(under),len(rocks),flush=True)
