"""Three independent art-only landscape compositions, not BWF03 iterations.
Reuse verified PXT06/07 source objects, no gameplay coordinates or runtime writes.
"""
import sys, math, json, hashlib, random, shutil
from pathlib import Path
import bpy
import numpy as np
from mathutils import Vector
sys.path.insert(0,str(Path(__file__).resolve().parent))
from pve_pxt06_layout import W,H,field,smooth
from pve_pxt06_ingest import fetch,choose,download,basename,keys_ci
tag,orig,ag03,ag04,ag05,out=sys.argv[sys.argv.index("--")+1:]
orig,ag03,ag04,ag05,out=map(lambda p:Path(p).resolve(),(orig,ag03,ag04,ag05,out))
assert tag in ("A","B","C")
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
ext=out/"source_cc0";ext.mkdir(exist_ok=True)
aid="forest_leaves_02"
raw=json.loads(fetch("https://api.polyhaven.com/files/"+aid))
if "data" in raw and isinstance(raw["data"],dict):raw=raw["data"]
# Match the actual case-insensitive provider Diffuse/diff schema.
raw=keys_ci(raw)
alias=next((key for key in ("diff","diffuse") if key in raw),None)
if alias is None:raise ValueError(f"Missing diffuse map for {aid}: {list(raw)}")
entry,res=choose(raw,alias,("jpg","png"))
files=[];leafpath=download(ext,basename(entry),entry,files)
source_manifest={"provider":"Poly Haven","license":"CC0","license_url":"https://polyhaven.com/license","asset":aid,"source":"https://polyhaven.com/a/"+aid,"resolution":res,"files":files}
(ext/"provenance.json").write_text(json.dumps(source_manifest,indent=2))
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
specs={
 "A":{"name":"Thanh Truc U Coc","path":[(-130,780),(190,690),(380,550),(610,530),(810,610),(1100,540),(1660,250)],"branch":[(865,595),(970,455),(1070,380)],"focus":(1070,365),"groves":[(200,170,245,175,5.2),(520,215,245,150,5.1),(1290,180,230,175,4.9),(1370,810,210,160,5.3),(320,940,285,140,4.7)],"ridges":[(200,120,350,240,1.5),(1400,160,300,260,1.3),(1450,900,220,170,.9)],"court":(1070,365,96,72),"river":[],"clear":(760,755,255,150)},
 "B":{"name":"Bich Khe Truc Uyen","path":[(-140,690),(230,585),(480,540),(760,535),(1030,535),(1270,480),(1660,460)],"branch":[(1030,535),(1120,375),(1230,300)],"focus":(1230,285),"groves":[(200,160,245,165,5.3),(350,860,235,140,4.7),(1030,125,215,160,4.9),(1410,710,240,200,5.2),(1230,940,195,145,4.7)],"ridges":[(150,160,280,200,1.1),(1480,870,260,220,.8)],"court":(1230,285,92,66),"river":[(310,-160,52),(415,100,66),(625,285,82),(740,445,48),(760,535,46),(825,700,86),(1120,1090,58)],"clear":(1020,730,190,110)},
 "C":{"name":"Thanh Van Co Dinh","path":[(245,1100),(430,860),(670,730),(780,570),(805,420),(820,320)],"branch":[(-130,600),(270,625),(480,700),(670,730),(1090,760),(1640,650)],"focus":(820,300),"groves":[(270,140,240,180,5.1),(1300,185,260,155,5.2),(180,825,165,170,4.8),(1380,800,225,185,4.9),(1120,430,145,125,4.0)],"ridges":[(90,130,300,200,1.1),(1420,160,280,220,1.2)],"court":(815,455,200,156),"river":[],"clear":(820,680,190,120)}}
cfg=specs[tag];rng=random.Random(19122026+ord(tag))
def catmull(points):
    q=[np.asarray(p,dtype=float) for p in points];out=[]
    for i in range(len(q)-1):
        a=q[max(i-1,0)];b=q[i];c=q[i+1];d=q[min(i+2,len(q)-1)]
        for t in np.linspace(0,1,12,endpoint=False):
            v=.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t*t*t)
            out.append(tuple(v))
    return out+[tuple(q[-1])]
route=catmull(cfg["path"]);branch=catmull(cfg["branch"]);river=catmull(cfg["river"]) if cfg["river"] else []
def radial(u,v,g):return np.sqrt(((u-g[0])/g[2])**2+((v-g[1])/g[3])**2)
def eval_fields(u,v):
    u,v=np.asarray(u),np.asarray(v)
    pd,_=field(u,v,route);bd,_=field(u,v,branch)
    d=np.minimum(pd,bd*1.32)
    edge=3.0*np.sin(u*.049+v*.027)+2.0*np.sin(v*.061-u*.021)
    road=smooth((49-d+edge)/19)
    wood=np.zeros(np.broadcast_shapes(u.shape,v.shape))
    for g in cfg["groves"]:wood=np.maximum(wood,smooth((1.25-radial(u,v,g))/.55))
    c=smooth((1.04-radial(u,v,cfg["court"]))/.18)
    clearing=smooth((1.13-radial(u,v,cfg["clear"]))/.30)
    height=.72+.06*np.sin(u*.012)*np.cos(v*.017)+.025*np.sin(u*.046+v*.034)
    for x,y,rx,ry,h in cfg["ridges"]:height+=h*np.exp(-2.1*(((u-x)/rx)**2+((v-y)/ry)**2))
    height=height*(1-road*.78)+.72*road*.78
    height=height*(1-clearing*.72)+.72*clearing*.72
    # real continuous terrain, separate low stone court terrace for C
    floor=1.02 if tag=="C" else .74
    height=height*(1-c)+floor*c
    shore=np.zeros_like(height);depth=np.zeros_like(height)
    if river:
        rd,rw=field(u,v,river);rw=np.maximum(24,rw+5*np.sin(v*.019)+3*np.sin(v*.064))
        bank=smooth((rw+28-rd)/32)
        bed=-.26+.08*np.sin(v*.024)
        height=height*(1-bank)+bed*bank
        shore=smooth((rw+45-rd)/25)
        depth=np.clip((.30-height)/.65,0,1)
    wood*=1-np.maximum.reduce([road,c,clearing*.80,shore*.45])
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
grass=tone("leafy_grass",[(.08,"497D40"),(.54,"86AD58"),(.91,"A9BD74")],.38,.37)
floor=tone("forest_leaves_02",[(.08,"365C35"),(.53,"648747"),(.94,"8DA05A")],.48,.44)
path=tone("grass_path_2",[(.08,"977C56"),(.55,"BDA47C"),(.95,"D4BF9C")],.46,.43)
stone=tone("grassy_cobblestone",[(.1,"787E72"),(.55,"A1A391"),(.95,"BCBCAE")],.66,.40)
bank=tone("mossy_rock",[(.08,"4D6455"),(.55,"829078"),(.94,"B4B09A")],.46,.43)
def attr(name):
    n=t.nodes.new("ShaderNodeAttribute");n.attribute_name=name;return n.outputs["Fac"]
color=mix(t,grass,floor,attr("woodland"),"forest floor transitions")
color=mix(t,color,stone if tag=="C" else path,attr("route"),"authored circulation")
color=mix(t,color,bank,attr("shore"),"damp natural edge")
color=mix(t,color,stone,attr("court"),"landmark court")
link(t,color,bs.inputs["Base Color"]);bs.inputs["Roughness"].default_value=.84
bump=t.nodes.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.18;bump.inputs["Distance"].default_value=.045
link(t,meso,bump.inputs["Height"]);link(t,bump.outputs["Normal"],bs.inputs["Normal"]);ground.data.materials.append(m)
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
def instance(name,u,v,scale=1,rot=0,z=None):
    o=bpy.data.objects.new(name+" placement",None);o.instance_type="COLLECTION";o.instance_collection=collections[name]
    s.collection.objects.link(o);o.location=xyz(u,v,z);o.scale=(scale,)*3;o.rotation_euler.z=rot;return o
def place_model(key,u,v,width,angle):
    data=rng.choice(models[key]);o=bpy.data.objects.new("GOLDEN "+key,data);s.collection.objects.link(o);o.location=xyz(u,v);o.scale=(width,)*3;o.rotation_euler.z=angle;return o
def safe(u,v,clearance=0):
    z,r,w,sh,c,dp,d=eval_fields(u,v)
    return float(d)>62+clearance and float(c)<.07 and float(dp)<.01 and float(sh)<.48 and radial(u,v,cfg["clear"])>1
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
        if len(local)>=14:break
assert len(anchors)>=24
def gn_group(name,items):
    mesh=bpy.data.meshes.new(name+" points");mesh.from_pydata([xyz(a[0],a[1],float(eval_fields(a[0],a[1])[0])-.025) for a in items],[],[]);mesh.update()
    sc=mesh.attributes.new("bwf_scale","FLOAT_VECTOR","POINT");ro=mesh.attributes.new("bwf_rotation","FLOAT_VECTOR","POINT")
    for i,a in enumerate(items):
        k=a[2]/heights[name];sc.data[i].vector=(k,k,k);ro.data[i].vector=(0,0,rng.uniform(-1.0,1.0))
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
for name,items in zip(names3[:3],groups):gn_group(name,items)
# Explicit hierarchy: hero landmark, two or three small framed accents, no props
# throughout the arena. Grass clusters follow habitat/road edges, not a uniform grid.
fx,fy=cfg["focus"];instance("AG05_PAVILION",fx,fy,1.20 if tag=="C" else 1.08,0)
if tag=="B":instance("AG05_BRIDGE",760,535,1.0,0,z=.72)
if tag=="C":
    for u,v in ((665,315),(985,345),(570,480)):instance("AG03_PLUM",u,v,1.12 if u==665 else .90,rng.uniform(-.5,.5))
    for u,v in ((695,520),(935,520),(710,610),(900,610)):instance("AG05_LANTERN",u,v,.92,0)
    instance("AG05_STELA",545,480,1.05)
else:
    for u,v in ((fx-85,fy+54),(fx+83,fy+50)):instance("AG05_LANTERN",u,v,.85)
    if tag=="A":instance("AG05_STELA",fx-120,fy-10,1.0);instance("AG03_PLUM",fx+125,fy-15,1.02)
# Small habitat-edge colonies from existing tuft and photo mesh library.
under=[];rocks=[]
for trial in range(1800):
    u=rng.uniform(0,W);v=rng.uniform(70,H-60);z,r,w,sh,c,dp,d=map(float,eval_fields(u,v))
    if c>.09 or dp>.01 or d<47 or radial(u,v,cfg["clear"])<1.02:continue
    nearwood=.17<w<.78;nearpath=51<d<82 and rng.random()<.22;nearbank=river and .22<sh<.86
    if not (nearwood or nearpath or nearbank) or any(math.hypot(u-a[0],v-a[1])<24 for a in under):continue
    under.append((u,v))
    if rng.random()<.72:instance(rng.choice(names3[4:]),u,v,rng.uniform(.72,1.4),rng.uniform(0,6.28))
    else:place_model(rng.choice(("fern_02","weed_plant_02","shrub_02")),u,v,rng.uniform(.45,1.0),rng.uniform(0,6.28))
    if len(under)>=125:break
for u,v,h,k in anchors[::5]:
    u+=rng.uniform(-28,28);v+=rng.uniform(-22,22)
    if safe(u,v):place_model("rock_moss_set_01",u,v,rng.uniform(.8,1.9),rng.uniform(0,6.28));rocks.append((u,v))
if river:
    # The recovered AG04 material is compatible with a new curved bed via WaterDepth.
    with bpy.data.libraries.load(str(ag04/"studio.blend"),link=False) as (a,b):
        assert "brook_water" in a.materials;b.materials=["brook_water"]
    watermat=b.materials[0];assert watermat
    wb=next(n for n in watermat.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
    wb.inputs["Roughness"].default_value=.22;wb.inputs["Transmission Weight"].default_value=.28
    for n in watermat.node_tree.nodes:
        if n.type=="BUMP":n.inputs["Strength"].default_value=.12;n.inputs["Distance"].default_value=.025
    waterverts=[];waterfaces=[];colors=[];lookup={}
    # exact actual bed intersection, pad one mesh-cell beyond shoreline, no painted strip.
    for j in range(ny-1):
        for i in range(nx-1):
            corners=((j,i),(j+1,i),(j+1,i+1),(j,i+1))
            if min(float(Z[y,x]) for y,x in corners)>.40:continue
            face=[]
            for y,x in corners:
                if (y,x) not in lookup:
                    lookup[(y,x)]=len(waterverts);waterverts.append(xyz(float(U[y,x]),float(V[y,x]),.30))
                    d=float(depth[y,x]);a=rgb("A0C4A2");b0=rgb("237C75");colors.append(tuple(a[k]*(1-d)+b0[k]*d for k in range(4)))
                face.append(lookup[(y,x)])
            waterfaces.append(tuple(face))
    water=meshobj("GOLDEN B shallow curved river",waterverts,waterfaces);water.data.materials.append(watermat)
    at=water.data.color_attributes.new(name="WaterDepth",type="FLOAT_COLOR",domain="POINT")
    at.data.foreach_set("color",np.ascontiguousarray(colors,dtype=np.float32).ravel())
    # Natural pebble and plant colonies, away from bridge and road.
    for trial in range(500):
        u=rng.uniform(0,W);v=rng.uniform(70,H-60);z,r,w,sh,c,dp,d=map(float,eval_fields(u,v))
        if not (.32<sh<.97 and dp<.33 and d>73) or any(math.hypot(u-a[0],v-a[1])<28 for a in rocks):continue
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
r={"candidate":tag,"name":cfg["name"],"art_only":True,"physical_activation":False,"owner_visual_accepted":False,"blender":bpy.app.version_string,"camera":camera,"dimensions":[1280,720],"composition":cfg,"grove_anchors":anchors,"understory_anchors":under,"rock_anchors":rocks,"source_blend_sha256":old["blend_sha256"],"collection_pins":pins,"source_license":prov["license"],"external_material":source_manifest,"files":{p.name:sha(p) for p in (png,blend)}}
(out/"receipt.json").write_text(json.dumps(r,indent=2));print("GOLDEN_RECEIPT",tag,len(anchors),len(under),len(rocks),flush=True)
