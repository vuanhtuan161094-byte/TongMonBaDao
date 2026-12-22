"""GV: new missing connectors and ecological specimens only. Existing World Factory, no map/activation."""
import ast, math, random, json, sys, hashlib
from pathlib import Path
import bpy
from mathutils import Vector
D=Path(__file__).resolve().parent
sys.path.insert(0,str(D))
from professional_blender_craft import source_pbr, noise, mix, bump, mathnode, ramp, node_image
base,em,out=map(lambda s:Path(s).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with open(p,"rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
# Import only the proven lighting, bounds and render functions, never the old production loop.
tree=ast.parse((D/"pve_pxt06_architecture_review.py").read_text())
exec(compile(ast.Module(body=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name in {"meshes","bounds","light","setup","render"}],type_ignores=[]),str(D/"pve_pxt06_architecture_review.py"),"exec"),globals())
source=base/"pxt06-source/terrain.blend"
assert sha(source)=="448440e82c11186b58c2febc75d0834be3d081feecc0256ab34e42847153a429"
prov=json.loads((base/"pxt06-assets/provenance.json").read_text())
assert prov["license"]=="CC0"
em_rows={r["id"]:r for r in json.loads((em/"source_receipt.json").read_text())}
assert set(em_rows)=={"EM%02d"%i for i in range(1,13)}
assert sha(em/"EM03.glb")==em_rows["EM03"]["sha256"]
bpy.ops.wm.open_mainfile(filepath=str(source))
images=source_pbr(base/"pxt06-assets",prov)
models={}
for o in bpy.context.scene.objects:
    if o.type=="MESH":
        for name in ("rock_moss_set_01","fern_02","weed_plant_02","shrub_02","shrub_04"):
            if o.name.startswith(name+"_") and o.data not in models.setdefault(name,[]):models[name].append(o.data)
assert all(models.get(k) for k in ("rock_moss_set_01","fern_02","weed_plant_02","shrub_02"))
def clear_scene():
    for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
clear_scene()
# Exact JX3D oak mesh pair from EM03, retained as original geometry, transformed only at instance level.
bpy.ops.import_scene.gltf(filepath=str(em/"EM03.glb"))
oak=[o for o in meshes() if o.name.startswith("Oak ")]
assert len(oak)==2,[o.name for o in meshes()]
lo,hi=bounds(oak)
center=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,0))
oak_data=[(o.name,o.data,o.matrix_world.copy(),center.copy()) for o in oak]
clear_scene()
def clamp(x):return max(0.,min(1.,x))
def smooth(a,b,x):
    q=clamp((x-a)/(b-a));return q*q*(3-2*q)
def pathx(y):return .65*math.sin(y*.62)-.12*y
def patch(x,y):return .5+.24*math.sin(x*2.18+y*.68)+.19*math.sin(y*2.8-x*.84)
def mat(name):
    m=bpy.data.materials.new(name);m.use_nodes=True
    return m,m.node_tree,m.node_tree.nodes.get("Principled BSDF")
def new_mesh(name,verts,faces,mats,ids=None,smooth_faces=False):
    me=bpy.data.meshes.new(name);me.from_pydata(verts,[],faces);me.update()
    for m in mats:me.materials.append(m)
    for i,p in enumerate(me.polygons):
        p.use_smooth=smooth_faces
        if ids is not None:p.material_index=ids[i]
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);return o
def uv_channel(t,aid,channel,vec,default):
    im=images.get((aid,channel))
    if im is None:return default
    n=t.nodes.new("ShaderNodeTexImage");n.image=im;t.links.new(vec,n.inputs["Vector"])
    return n.outputs["Color"]
def field_attr(t,name):
    n=t.nodes.new("ShaderNodeAttribute");n.attribute_name=name;return n.outputs["Fac"]
def terrain_material():
    m,t,bs=mat("GV physical soil / leaf litter / stone transition")
    uv=t.nodes.new("ShaderNodeUVMap");uv.uv_map="Physical UV"
    pos=t.nodes.new("ShaderNodeNewGeometry").outputs["Position"]
    dirt=field_attr(t,"GVDirt");forest=field_attr(t,"GVForest");rock=field_attr(t,"GVRock")
    def channel(key,default):
        q=uv_channel(t,"leafy_grass",key,uv.outputs["UV"],default)
        for aid,weight in (("forest_floor",forest),("grass_path_2",dirt),("mossy_rock",rock)):
            q=mix(t,q,uv_channel(t,aid,key,uv.outputs["UV"],default),weight)
        return q
    col=channel("diff",(.25,.30,.15,1));fine,_=noise(t,pos,4.2,3,.64)
    tint=ramp(t,fine,[(.15,(.77,.79,.69,1)),(.87,(1,.99,.94,1))])
    mult=t.nodes.new("ShaderNodeMixRGB");mult.blend_type="MULTIPLY";mult.inputs[0].default_value=.38
    t.links.new(col,mult.inputs[1]);t.links.new(tint,mult.inputs[2]);t.links.new(mult.outputs[0],bs.inputs["Base Color"])
    t.links.new(channel("rough",(.86,.86,.86,1)),bs.inputs["Roughness"])
    n=t.nodes.new("ShaderNodeNormalMap");n.uv_map="Physical UV";n.inputs["Strength"].default_value=.58
    t.links.new(channel("nor_gl",(.5,.5,1,1)),n.inputs["Color"])
    bump(t,bs,fine,.18,.025,n.outputs["Normal"]);return m
def ground(name,height,masks,w=12.,d=10.):
    nx,ny=112,96;vs=[];fs=[];fields=[[],[],[]]
    for j in range(ny+1):
        y=d*(j/ny-.5)
        for i in range(nx+1):
            x=w*(i/nx-.5);vs.append((x,y,height(x,y)))
            for a,v in zip(fields,masks(x,y)):a.append(clamp(v))
    for j in range(ny):
        for i in range(nx):
            a=j*(nx+1)+i;fs.append((a,a+1,a+nx+2,a+nx+1))
    o=new_mesh(name,vs,fs,[terrain_material()],smooth_faces=True)
    uv=o.data.uv_layers.new(name="Physical UV")
    for lp in o.data.loops:
        v=o.data.vertices[lp.vertex_index].co;uv.data[lp.index].uv=(v.x*.45,v.y*.45)
    for key,values in zip(("GVDirt","GVForest","GVRock"),fields):
        a=o.data.attributes.new(name=key,type="FLOAT",domain="POINT");a.data.foreach_set("value",values)
    return o
def stone_materials():
    result=[]
    for i,basecol in enumerate(((.29,.33,.31,1),(.38,.40,.36,1),(.25,.29,.28,1),(.41,.40,.35,1),(.19,.24,.21,1))):
        m,t,bs=mat("GV hand-hewn limestone "+str(i));pos=t.nodes.new("ShaderNodeNewGeometry").outputs["Position"]
        broad,_=noise(t,pos,1.6,3);fine,_=noise(t,pos,18.,3)
        raw=node_image(t,images[("mossy_rock","diff")],pos,.65)
        col=mix(t,basecol,raw,.48)
        damp=ramp(t,broad,[(.15,(.60,.66,.53,1)),(.8,(1,1,.96,1))])
        mul=t.nodes.new("ShaderNodeMixRGB");mul.blend_type="MULTIPLY";mul.inputs[0].default_value=.55;t.links.new(col,mul.inputs[1]);t.links.new(damp,mul.inputs[2]);t.links.new(mul.outputs[0],bs.inputs["Base Color"])
        bs.inputs["Roughness"].default_value=.86
        if ("mossy_rock","rough") in images:t.links.new(node_image(t,images[("mossy_rock","rough")],pos,.65),bs.inputs["Roughness"])
        bump(t,bs,fine,.29,.035)
        result.append(m)
    return result
class Slabs:
    def __init__(self,seed):self.r=random.Random(seed);self.v=[];self.f=[];self.ids=[]
    def add(self,x,y,w,d,top,h,angle=0,idx=None):
        r=self.r;c=min(w,d)*r.uniform(.07,.17);b=min(.045,h*.19,w*.075,d*.075)
        shape=[(-w/2+c,-d/2),(w/2-c,-d/2),(w/2,-d/2+c),(w/2,d/2-c),(w/2-c,d/2),(-w/2+c,d/2),(-w/2,d/2-c),(-w/2,-d/2+c)]
        shape=[(u+r.uniform(-.018,.018)*w,v+r.uniform(-.018,.018)*d) for u,v in shape]
        start=len(self.v);co,si=math.cos(angle),math.sin(angle);dz=[r.uniform(-.007,.007) for _ in shape]
        for z,scale in ((top-h,.98),(top-b,1.),(top,max(.80,1-b/min(w,d)*2))):
            for j,(u,v) in enumerate(shape):
                u*=scale;v*=scale;self.v.append((x+u*co-v*si,y+u*si+v*co,z+dz[j]))
        index=r.randrange(4) if idx is None else idx
        self.f.append(tuple(start+j for j in reversed(range(8))));self.ids.append(index)
        for ring in range(2):
            for j in range(8):
                a=start+ring*8;self.f.append((a+j,a+(j+1)%8,a+8+(j+1)%8,a+8+j));self.ids.append(index)
        self.f.append(tuple(start+16+j for j in range(8)));self.ids.append(index)
    def build(self,name):return new_mesh(name,self.v,self.f,stone_materials(),self.ids)
def instance(kind,x,y,z,width,r,variant=0):
    me=models[kind][variant%len(models[kind])];o=bpy.data.objects.new("Reused "+kind,me);bpy.context.scene.collection.objects.link(o)
    o.location=(x,y,z);o.scale=(width,width,width);o.rotation_euler.z=r.uniform(0,math.tau);return o
def shrubs(r,height,points):
    for i,(x,y,w,kind) in enumerate(points):instance(kind,x,y,height(x,y)-.012,w,r,i)
def grass_material():
    m,t,bs=mat("GV curved living blades — no alpha cards")
    a=t.nodes.new("ShaderNodeVertexColor");a.layer_name="BladeTint"
    t.links.new(a.outputs["Color"],bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value=.78
    return m
def grasses(name,height,masks,seed,count,region=None):
    r=random.Random(seed);verts=[];faces=[];colors=[];tufts=0
    for i in range(count):
        x,y=r.uniform(-5.75,5.75),r.uniform(-4.75,4.75)
        if region and not region(x,y):continue
        dirt,forest,rock=masks(x,y)
        density=(1-smooth(.22,.72,dirt))*(1-smooth(.30,.85,rock))*(.22+.78*patch(x,y))*(1-.30*forest)
        if r.random()>density:continue
        tufts+=1;size=r.uniform(.10,.24)*(1-.38*forest)
        for j in range(r.randint(5,10)):
            a=r.uniform(0,math.tau);h=size*r.uniform(.64,1.65);l=h*r.uniform(.36,.96);w=r.uniform(.009,.023)
            ox,oy=x+r.uniform(-.08,.08),y+r.uniform(-.08,.08);z=height(ox,oy)-.013
            start=len(verts);c=r.choice(((.105,.19,.038),(.17,.25,.062),(.24,.31,.085),(.12,.22,.06),(.27,.30,.10)))
            for k in range(6):
                t=k/5;u=l*t*t;zz=z+h*(t-.32*t**3);ww=w*(1-t)**.65+.0005
                for side in (-1,0,1):
                    verts.append((ox+math.cos(a)*u-math.sin(a)*side*ww,oy+math.sin(a)*u+math.cos(a)*side*ww,zz+(1-abs(side))*ww*.22))
                    gain=(.54+.67*t)*(1-.10*abs(side));colors.append((*[min(1,q*gain) for q in c],1))
            for k in range(5):
                a0=start+3*k;faces.extend(((a0,a0+3,a0+4,a0+1),(a0+1,a0+4,a0+5,a0+2)))
    if not faces:raise RuntimeError("No blades "+name)
    o=new_mesh(name,verts,faces,[grass_material()],smooth_faces=True)
    c=o.data.color_attributes.new(name="BladeTint",type="FLOAT_COLOR",domain="POINT")
    c.data.foreach_set("color",[q for v in colors for q in v])
    return tufts
def terrain_flat(x,y):return .026*math.sin(x*1.3+y*.43)*math.cos(y*.8)
def gv01():
    # New height transition: raised court, stone risers and staggered landing.
    def h(x,y):return -.02+.74*smooth(-1.2,1.0,y)
    def m(x,y):return (1-smooth(1.6,2.65,abs(x)),.18,.12*smooth(1.5,3.5,abs(x)))
    ground("Terrace soil and turf",h,m)
    s=Slabs(5101)
    # Six broad treads (height follows step; underlying grade stays below walking faces).
    for j in range(6):
        cy=-1.55+j*.47;top=.055+(j+1)*.145
        for i in range(5):
            x=(i-2)*.66;s.add(x,cy,.64,.465,top,.22,0)
    # Short connection sample, not another full EM01 courtyard.
    for j in range(4):
        for i in range(6):s.add((i-2.5)*.61,.95+j*.68,.59,.66,.90,.18)
    for side in (-1,1):
        for j in range(6):
            s.add(side*1.92,-1.55+j*.47,.32,.45,.16+(j+1)*.145,.30,0,4)
    s.build("New stone riser and landing kit")
    r=random.Random(15)
    shrubs(r,h,[(-2.75,-.7,.65,"fern_02"),(2.7,.4,.75,"shrub_02"),(-2.8,1.9,1.1,"rock_moss_set_01"),(2.65,2.2,.7,"fern_02")])
    n=grasses("Edge grass",h,m,101,1300,lambda x,y:abs(x)>2.18)
    return {"new":"stair/retaining-edge/landing module","reuse":["PXT06 PBR","fern_02","shrub_02","rock_moss_set_01"],"tufts":n}
def gv02():
    def h(x,y):return terrain_flat(x,y)
    def m(x,y):
        d=abs(x-pathx(y));return (1-smooth(.78,2.05,d+.17*math.sin(y*2.3)),.25*smooth(2,4,d),0)
    ground("Continuous road / meadow transition",h,m)
    s=Slabs(5102);r=random.Random(42)
    for j in range(17):
        y=-4.7+j*.55;cx=pathx(y)
        for i in range(3):
            x=cx+(i-1)*.57+r.uniform(-.10,.10)
            if r.random()<(.18 if i==1 else .44):continue
            w=r.uniform(.38,.62);d=r.uniform(.36,.58)
            s.add(x,y+r.uniform(-.09,.09),w,d,h(x,y)+r.uniform(.045,.075),.09,r.uniform(-.15,.15))
    s.build("New broken paving with exposed earth")
    for j in range(9):
        y=-4.1+j*.99;x=pathx(y)+(-1 if j%2 else 1)*r.uniform(2.1,3.1)
        instance("fern_02" if j%3 else "shrub_02",x,y,h(x,y),r.uniform(.36,.68),r,j)
    n=grasses("Feathered verge blades",h,m,102,2300)
    return {"new":"irregular broken stepping-stone route, clear center","reuse":["PXT06 PBR","fern_02","shrub_02"],"tufts":n}
def gv03():
    def h(x,y):return terrain_flat(x,y)*1.8
    def m(x,y):
        d=abs(x-pathx(y));return (.75*(1-smooth(.6,1.5,d)),.68*smooth(1.8,4.9,d),0)
    ground("Meadow and leaf-litter swatches",h,m)
    r=random.Random(13);points=[(-3.6,-1.6,.88,"fern_02"),(-2.6,2.2,.65,"weed_plant_02"),(3.0,-2.5,.76,"fern_02"),(3.7,1.9,1.1,"shrub_02"),(4.5,1.0,.7,"weed_plant_02"),(-4.1,2.3,.9,"shrub_02")]
    shrubs(r,h,points)
    n=grasses("New multi-segment tapered grass meadow",h,m,103,3700)
    return {"new":"true curved blades; clustered cover and exposed litter","reuse":["PXT06 PBR","fern_02","shrub_02","weed_plant_02"],"tufts":n}
def gv04():
    def h(x,y):
        # A compact hillside connector, no whole map. Preserve a level strip on the low side.
        return .02+.88*smooth(-.3,3.9,x)+.10*math.sin(y*.85)*smooth(.5,3.5,x)
    def m(x,y):return (1-smooth(.2,1.7,abs(x+2.8)),.58*smooth(-1,1.8,x),.66*smooth(.5,2.2,x))
    ground("Rock ledge-to-soil grade",h,m)
    r=random.Random(109)
    # Reuse scanned rock meshes; asymmetry, overlapping silhouette, decreasing size at foot.
    for i,(x,y,wid) in enumerate([(2.4,-2.7,2.25),(3.5,-.5,2.6),(2.6,1.7,1.8),(4.35,3.2,2.2),(1.25,-1.7,.72),(1.1,.9,.85),(1.5,3.3,.9),(.25,-3.2,.55),(.8,2.5,.55)]):
        instance("rock_moss_set_01",x,y,h(x,y)-wid*.18,wid,r,i)
    shrubs(r,h,[(.0,-1.2,.65,"fern_02"),(1.4,1.1,.8,"fern_02"),(2.0,3.8,.7,"shrub_02"),(4.4,-3.9,1.0,"shrub_02")])
    n=grasses("Sparse slope-aware grasses",h,m,104,2200)
    return {"new":"rock-shelf / soil / low route ecological junction","reuse":["PXT06 PBR","rock_moss_set_01","fern_02","shrub_02"],"tufts":n}
def gv05():
    def h(x,y):return terrain_flat(x,y)
    cx,cy=-2.65,.8
    def m(x,y):
        d=math.hypot(x-cx,y-cy);return (1-smooth(1.,2.0,abs(x-1.3)),.93*(1-smooth(1.5,3.25,d)),0)
    ground("Tree foot litter and courtyard margin",h,m)
    # Reuse real Oak trunk + alpha crown unchanged; new base treatment only.
    for name,me,matrix,center in oak_data:
        o=bpy.data.objects.new("EM03 reused "+name,me);bpy.context.scene.collection.objects.link(o)
        o.matrix_world=matrix.copy();o.location+=Vector((cx-center.x,cy-center.y,h(cx,cy)))
    s=Slabs(5105);r=random.Random(17)
    # Broken curved boundary around the tree root zone, not a perfect ornamental circle.
    for i in range(13):
        a=-.95+i*.18;rr=2.0+.12*math.sin(i*.7)
        x,y=cx+rr*math.cos(a),cy+rr*math.sin(a);s.add(x,y,.31,.39,h(x,y)+.105,.13,a)
    for j in range(12):
        y=-4.5+j*.76
        for i in range(3):
            x=.65+i*.69
            if r.random()<.10:continue
            s.add(x,y,.66,.72,h(x,y)+.045,.11,r.uniform(-.035,.035))
    s.build("New tree-apron boundary and short slab connector")
    shrubs(r,h,[(-4.25,-.25,.8,"fern_02"),(-3.8,2.4,.9,"shrub_02"),(-1.3,2.6,.55,"fern_02"),(-4.4,-1.65,.62,"rock_moss_set_01")])
    n=grasses("Root-zone and path-margin groundcover",h,m,105,1900,lambda x,y:math.hypot(x-cx,y-cy)>.85 and x<.30 or x>2.6)
    return {"new":"root apron / litter / curved edge module","reuse":["EM03 Oak exact source mesh","PXT06 PBR","fern_02","shrub_02","rock_moss_set_01"],"tufts":n}
rows=[]
for i,build in enumerate((gv01,gv02,gv03,gv04,gv05),1):
    clear_scene()
    id="GV%02d"%i;rec=build();objs=meshes();assert objs
    lo,hi=bounds(objs);width=max(hi-lo);center=(lo+hi)/2
    s,cam=setup(width)
    floor=bpy.data.objects.get("REVIEW_GROUND");floor.location.z=lo.z-.06
    for o in s.objects:
        if o.type=="LIGHT":
            factor=max(1.,width/8);o.location=center+o.location*factor;o.data.energy*=factor**2;o.data.size*=factor
            o.rotation_euler=(center-o.location).to_track_quat("-Z","Y").to_euler()
    s.cycles.samples=40;s.cycles.adaptive_threshold=.035
    elevation=math.asin(26/50);direction=Vector((math.cos(elevation)/math.sqrt(2),-math.cos(elevation)/math.sqrt(2),math.sin(elevation)))
    cam.location=center+direction*max(35.,width*3);cam.rotation_euler=(center-cam.location).to_track_quat("-Z","Y").to_euler()
    right=cam.rotation_euler.to_matrix()@Vector((1,0,0));up=cam.rotation_euler.to_matrix()@Vector((0,1,0))
    corners=[Vector((x,y,z))-center for x in (lo.x,hi.x) for y in (lo.y,hi.y) for z in (lo.z,hi.z)]
    cam.data.ortho_scale=1.13*max(2*max(abs(v.dot(right)) for v in corners),2*max(abs(v.dot(up)) for v in corners)*1280/720)
    # Source materials and assets are not edited; only instances and new meshes.
    for o in objs:o.data.calc_loop_triangles()
    pic=out/(id+".png");blend=out/(id+".blend")
    s.render.filepath=str(pic);bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(blend))
    render(s,pic)
    rows.append({"id":id,**rec,"blender":bpy.app.version_string,"triangles":sum(len(o.data.loop_triangles) for o in objs),"mesh_objects":len(objs),"bounds":[list(lo),list(hi)],"camera_ortho_scale":cam.data.ortho_scale,"image_sha256":sha(pic),"blend_sha256":sha(blend),"em03_sha256":em_rows["EM03"]["sha256"] if i==5 else None,"source_pbr_blend_sha256":sha(source),"canonical_activation":False,"owner_accepted":False})
    (out/"review_receipt.json").write_text(json.dumps(rows,indent=2))
