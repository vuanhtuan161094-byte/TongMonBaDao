"""L01: 16 families; 15 new isolated isometric specimens + exact GV04 evidence.
Reuse original source data; no maps, no interior, no activation."""
import ast,bpy,math,random,sys,json,hashlib,shutil,traceback
from pathlib import Path
from mathutils import Vector,Matrix
from mathutils.noise import noise as n3
from mathutils.bvhtree import BVHTree
D=Path(__file__).resolve().parent;sys.path.insert(0,str(D))
from professional_blender_craft import source_pbr,node_image,mathnode,noise,ramp,mix,bump
root,out=map(lambda x:Path(x).resolve(),sys.argv[sys.argv.index("--")+1:-1])
group=sys.argv[-1];assert group in ("M","W")
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with open(p,"rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def defs(path,names):
    t=ast.parse(path.read_text())
    exec(compile(ast.Module(body=[n for n in t.body if isinstance(n,ast.FunctionDef) and n.name in names],type_ignores=[]),str(path),"exec"),globals())
defs(D/"pve_pxt06_architecture_review.py",{"meshes","bounds","light","setup","render"})
defs(D/"pve_pxt06_natural_environment.py",{"clamp","smooth","jitter","mesh","mat","position","attr","vecmath","remap","pbr","linkval","clone","model","bvh","top_at","source_ground","z_at","heightfield"})
base=root/"pbr";em=root/"em";cliffs=root/"cliffs"
src=base/"pxt06-source/terrain.blend"
assert sha(src)=="448440e82c11186b58c2febc75d0834be3d081feecc0256ab34e42847153a429"
prov=json.loads((base/"pxt06-assets/provenance.json").read_text());assert prov["license"]=="CC0"
bpy.ops.wm.open_mainfile(filepath=str(src));scratch=bpy.context.scene;scratch.name="L01 scratch"
images=source_pbr(base/"pxt06-assets",prov)
models={}
for o in scratch.objects:
    if o.type=="MESH":
        for name in ("rock_moss_set_01","fern_02","shrub_02","weed_plant_02"):
            if o.name.startswith(name+"_") and o.data not in models.setdefault(name,[]):models[name].append(o.data)
assert all(models.get(n) for n in ("rock_moss_set_01","fern_02","shrub_02","weed_plant_02"))
for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
templates={};pins={};source_bounds={}
def imported(id,path):
    before=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=str(path));bpy.context.view_layer.update()
    obs=[o for o in bpy.data.objects if o not in before];obs_mesh=[o for o in obs if o.type=="MESH"]
    assert obs_mesh,id
    lo,hi=bounds(obs_mesh)
    templates[id]=[(o.name,o.data,o.matrix_world.copy()) for o in obs_mesh]
    source_bounds[id]=[list(lo),list(hi)]
    for o in obs:bpy.data.objects.remove(o,do_unlink=True)
er={x["id"]:x for x in json.loads((em/"source_receipt.json").read_text())}
for id in ("EM02","EM03","EM11"):
    path=em/(id+".glb");assert sha(path)==er[id]["sha256"];pins[id]=sha(path);imported(id,path)
cr=json.loads((cliffs/"cliff_receipt.json").read_text());assert len(cr)==3
for id,row in cr.items():
    for f in row["files"]:
        path=cliffs/id/f["path"];assert path.stat().st_size==f["bytes"] and sha(path)==f["sha256"],path
    path=cliffs/row["model"];pins[id]=sha(path);imported(id,path)
bot={}
if group=="W":
    bpath=root/"botany/TMB_IMPERIAL_VEGETATION_R1.blend"
    assert sha(bpath)=="f9c744ddd6ec096740b8186b0ce62a242ede46071971f39387eb27a3e563b04d"
    with bpy.data.libraries.load(str(bpath),link=False) as (data,dst):
        names={}
        for kind in ("lotus","reed"):
            candidates=sorted(n for n in data.objects if n.startswith("BOT_R3_") and kind in n.lower())
            assert candidates,(kind,"retained template unavailable")
            names[kind]=candidates[0]
        dst.objects=list(names.values())
    for kind,o in zip(names,dst.objects):
        assert o and o.type=="MESH";bot[kind]=o.data
        pins[kind]=sha(bpath)
        bpy.data.objects.remove(o,do_unlink=True)
def multiply(t,a,b,f=1.):
    n=t.nodes.new("ShaderNodeMixRGB");n.blend_type="MULTIPLY"
    linkval(t,n.inputs[0],f);linkval(t,n.inputs[1],a);linkval(t,n.inputs[2],b);return n.outputs[0]
def rock_material():
    m,t,bs=mat("L01 fractured bedrock — retained PBR")
    p=position(t);v=t.nodes.new("ShaderNodeVectorMath");v.operation="MULTIPLY";t.links.new(p,v.inputs[0]);v.inputs[1].default_value=(.65,.65,4.5)
    bands,_=noise(t,v.outputs[0],1.15,3);fine,_=noise(t,p,14,4)
    base=pbr(t,"mossy_rock","diff",p,.66,(.23,.25,.19,1))
    tint=ramp(t,bands,[(.17,(.42,.48,.43,1)),(.47,(.80,.82,.72,1)),(.84,(1,.98,.89,1))])
    t.links.new(multiply(t,base,tint,.78),bs.inputs["Base Color"])
    linkval(t,bs.inputs["Roughness"],pbr(t,"mossy_rock","rough",p,.66,.83))
    bump(t,bs,mathnode(t,"ADD",mathnode(t,"MULTIPLY",bands,.56),mathnode(t,"MULTIPLY",fine,.44)),.46,.095)
    return m
bedrock=rock_material()
used=[]
def scan(id,x,y,z,w,d,h,angle=0.):
    # Transform exact scan data, including UVs/textures. No new scan topology.
    lo,hi=map(Vector,source_bounds[id]);span=hi-lo
    scale=Matrix.Diagonal(Vector((w/max(span.x,.01),d/max(span.y,.01),h/max(span.z,.01),1.)))
    center=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
    xf=Matrix.Translation(Vector((x,y,z)))@Matrix.Rotation(angle,4,"Z")@scale@Matrix.Translation(-center)
    for name,me,m in templates[id]:
        o=bpy.data.objects.new(id+" | "+name,me);bpy.context.scene.collection.objects.link(o);o.matrix_world=xf@m
    used.append({"asset":id,"position":[x,y,z],"size":[w,d,h],"angle_deg":math.degrees(angle),"source_mesh_reused":True})
def mass(name,x,y,z,w,d,h,seed,style="cliff"):
    # Irregular closed geological volume: distinct silhouette, terraces and fracture bands.
    # Real scanned faces are then placed as major exposed surfaces; not an isolated smooth dome.
    rng=random.Random(seed);phase=rng.uniform(0,math.tau);N,R=72,36;vs=[];fs=[]
    for j in range(R+1):
        t=j/R
        if style=="tower":r=(1-.20*t)*(1-.75*smooth(.86,1.,t))*(1+.11*math.sin(t*13+phase))
        elif style=="island":r=(.12+.88*t**.65)*(1-.14*smooth(.92,1,t))
        else:r=(1-.19*t)*(1-.86*smooth(.72,1.,t))*(1+.09*math.sin(t*16+phase))
        for i in range(N):
            a=i*math.tau/N;u=math.cos(a);v=math.sin(a)
            # Angular ribs, broken ledges; multi-frequency geological surface.
            angular=1+.13*math.sin(5*a+phase)+.09*math.cos(9*a-phase)+.07*jitter(u*3.1,v*3.1,t*5+seed)
            layer=.035*math.sin(t*74+u*2.1+v*1.9)+.055*jitter(u*3.3,v*3.3,t*14+seed)
            zz=z+h*(t+.025*math.sin(a*3+phase)*math.sin(math.pi*t))
            vs.append((x+w*.5*(r*angular+layer)*u+.12*w*t*math.sin(phase),y+d*.5*(r*angular+layer)*v+.10*d*t*math.cos(phase),zz))
    for j in range(R):
        for i in range(N):
            a=j*N+i;b=j*N+(i+1)%N;fs.append((a,b,b+N,a+N))
    fs.extend([tuple(reversed(range(N))),tuple(R*N+i for i in range(N))])
    o=mesh(name,vs,fs,bedrock)
    # Coarse rock break facets remain, smooth on micro detail only.
    return o
def rock(x,y,z,w,seed):return model("rock_moss_set_01",x,y,z,w,seed)
def green(x,y,z,w,seed):return model(("fern_02","shrub_02","weed_plant_02")[seed%3],x,y,z,w,seed)
def ground(width=18,angle=0):
    obs=clone("EM02",width=width,angle=angle)
    g=next(o for o in obs if "dry ground" in o.name.lower() or "static color" in o.name.lower())
    tree=bvh([g]);return lambda x,y:z_at(tree,x,y)
def tree(x,y,z,width,kind="Oak"):
    clone("EM03",x,y,z,width=width,select=lambda n:n.startswith(kind+" "))
def foot(points,hz,seed):
    rng=random.Random(seed)
    for i,(x,y,w) in enumerate(points):
        rock(x,y,hz(x,y)-.13*w,w,seed+i)
        if i%2==0:green(x+.34,y-.35,hz(x+.34,y-.35),rng.uniform(.38,.75),seed+i)
def m01():
    hz=ground(20)
    mass("Layered rear cliff body",-1.8,2.0,-.30,12,8,6.4,101)
    scan("rock_face_02",-2.8,-.2,-.12,7.8,2.8,5.1,-.08)
    scan("rock_face_01",2.7,1.7,-.18,4.7,3.9,4.8,math.pi/2)
    scan("coastal_cliff_01",-5.5,2.8,-.20,4.2,5.0,4.1,-math.pi/2)
    foot([(-6,-1.9,2.0),(-3.3,-2,1.4),(0,-1.9,2.3),(3.8,.2,1.8),(4.4,2,1.1)],hz,1010)
    tree(-6.0,4.4,hz(-6,4.4),2.9);return "Layered escarpment: real scan surfaces, coherent strata and talus foot"
def m02():
    hz=ground(22)
    for i,(x,y,w,d,h) in enumerate([(-4.2,3.1,4.3,4.6,10.6),(.8,4.4,3.1,3.2,8.6),(4.9,2.4,3.8,3.6,11.3),(-.5,-.4,2.3,2.1,6.4)]):
        mass("Karst limestone tower "+str(i),x,y,-.18,w,d,h,202+i,"tower")
        scan(("rock_face_01","rock_face_02")[i%2],x+.16,y-d*.28,.10,w*.82,d*.48,h*.85,i*.28)
        scan("rock_face_02",x+w*.29,y+.10,.15,w*.38,d*.73,h*.74,math.pi/2)
        # Sparse growth at the foot; no trees on unsupported crown.
        rock(x-.25,y-d*.53,hz(x,y-d*.53)-.15,w*.52,220+i)
        green(x+w*.42,y-d*.52,hz(x+w*.42,y-d*.52),.85,240+i)
    tree(-7,-2,hz(-7,-2),3.1);tree(6,-3,hz(6,-3),2.5,"Maple")
    return "Four unequal vertical karst pillars, distinct tall silhouette and visible rock scans"
def m04():
    hz=ground(22,math.pi/2)
    for side in (-1,1):
        for i,y in enumerate((-1.7,3.0)):
            x=side*(4.9+.45*i);hh=5.1+i*1.6+(side<0)*.8
            mass("Ravine shoulder",x,y,-.25,5.5,7.2,hh,410+i+side)
            scan("rock_face_02",x-side*1.65,y,-.10,3.2,6.1,hh*.91,side*math.pi/2)
            scan("rock_face_01",x,y-2.3,-.12,4.5,2.3,hh*.78,.05*side)
    foot([(-3,-4.1,1.3),(3.3,-3.8,1.4),(-3.2,.1,1.1),(3.0,1.1,1.1),(-3.2,4.1,.9),(3.4,4.6,1.0)],hz,4100)
    return "Two irregular ravine shoulders; open central visible corridor, not a tunnel"
def dark_material():
    m,t,b=mat("L01 portal recessed shadow");b.inputs["Base Color"].default_value=(.018,.025,.020,1);b.inputs["Roughness"].default_value=.96
    return m
shadow=dark_material()
def m05():
    hz=ground(19,math.pi/2);z=hz(0,-2.8)
    # The mouth is assembled from separate scanned rock shoulders and an overhead slab.
    # It is deliberately short, backed by shadow; no interior or first-person geometry.
    mass("Left mountain shoulder",-3.0,1.4,-.25,5.3,7,5.8,501)
    mass("Right mountain shoulder",3.1,1.6,-.25,5.6,7.5,6.4,502)
    mass("Rear mountain buttress",0,3.6,-.35,8.4,5,6.7,503)
    scan("rock_face_02",-3.0,-1.3,-.12,4.0,3.3,5.6,-.12)
    scan("rock_face_01",3.0,-1.0,-.12,4.2,3.4,5.9,.17)
    scan("coastal_cliff_01",0,-.30,z+2.5,4.2,3.8,2.9,.04)
    # Backing closes the mouth behind the visible opening.
    mesh("Short dark portal backing",[(-1.35,-.55,z-.12),(1.35,-.55,z-.12),(1.35,-.55,z+2.65),(-1.35,-.55,z+2.65)],[(0,1,2,3)],shadow)
    foot([(-2.5,-3.1,1.5),(2.65,-3.0,1.7),(-4.8,-1.6,1.7),(4.9,-.8,1.6)],hz,5100)
    return "Exterior cave landmark: scan shoulders and lintel, short shadow reveal only"
def m06():
    hz=ground(22,math.pi/2)
    for i,(x,y,w,h) in enumerate([(-5.1,2.8,6.8,6.2),(-5.5,-1.2,5.6,3.8),(5.8,3.8,5.8,4.4),(6.3,.0,4.5,2.8)]):
        mass("Descending ridge",x,y,-.25,w,6,h,600+i)
        scan("rock_face_01",x+(-.25 if x>0 else .5),y-1.2,-.14,w*.82,3.0,h*.8,.15*i)
    foot([(-3.5,-3.3,1.5),(-3.2,.5,1.2),(3.8,2.1,1.3),(4.2,-2,1.1)],hz,6100)
    tree(-5.4,-4.6,hz(-5.4,-4.6),2.8);tree(6.3,4.8,hz(6.3,4.8),2.6)
    return "Asymmetric mountain pass with descending ridge and clear worn route"
def m07():
    hz=ground(17,math.pi/2);z=hz(0,0)
    # A freestanding natural arch, rugged uneven piers and a discontinuous silhouette.
    mass("Weathered west pier",-2.8,1.0,-.18,3.0,3.6,4.9,701,"tower")
    mass("Weathered east pier",2.8,1.1,-.18,3.2,3.5,5.6,702,"tower")
    scan("rock_face_01",-2.8,.4,-.14,2.8,2.6,4.65,.20)
    scan("rock_face_02",2.8,.4,-.14,2.9,2.4,5.0,-.16)
    # Thin arch span built with two interlocking massive scanned ledges.
    scan("coastal_cliff_01",-1.1,1.1,z+3.9,4.5,2.5,1.85,.15)
    scan("rock_face_02",1.3,1.15,z+4.15,3.8,2.3,1.55,-.22)
    foot([(-3.7,-.8,1.6),(3.7,-.6,1.5),(-2.1,2.6,.9),(3.4,2.5,1.0)],hz,7100)
    return "Freestanding asymmetrical stone arch with visible opening and actual scanned span"
def m08():
    # Floating island requires no ground plane in the master; neutral distant review only.
    mass("Floating island inverted rock body",0,0,2.0,10.5,8.4,8.0,801,"island")
    scan("rock_face_02",-2.1,-1.8,5.8,5.5,3.1,4.3,-.08)
    scan("rock_face_01",2.3,-1.3,5.9,4.6,3.3,4.1,.15)
    scan("coastal_cliff_01",3.1,1.8,6.6,3.5,4.7,3.0,math.pi/2)
    # Crown plateau: independent organically shaped grass surface with rock fringe.
    vs=[(0,0,10.1)];N=80
    for i in range(N):
        a=i*math.tau/N;r=1+.07*math.sin(a*5)+.04*math.cos(a*9)
        vs.append((4.0*r*math.cos(a),3.05*r*math.sin(a),9.95+.13*math.sin(a*3)))
    m,t,b=mat("L01 island crown turf");linkval(t,b.inputs["Base Color"],pbr(t,"leafy_grass","diff",position(t),.63,(.22,.32,.12,1)));b.inputs["Roughness"].default_value=.86
    mesh("Open green crown",vs,[(0,1+i,1+(i+1)%N) for i in range(N)],m)
    for i,(x,y,w) in enumerate([(-2.8,1.3,1.3),(2.7,1.1,1.7),(1.9,-1.8,1.2),(-1.7,-2.1,.9)]):
        rock(x,y,9.92,w,820+i);green(x*.9,y*.9,10.05,.7,850+i)
    tree(-1.4,.9,10.0,2.8,"Maple");tree(1.4,1.1,10.0,2.4)
    return "Floating inverted rock mass and green crown; no interior"
# Water surfaces and substrates share one signed distance and physical water level.
def bank_material():
    m,t,b=mat("L01 bank / wet silt / gravel with exact PBR")
    p=position(t);a=attr(t,"Bank");wet=attr(t,"Wet")
    grass=pbr(t,"leafy_grass","diff",p,.55,(.14,.27,.08,1))
    soil=pbr(t,"grass_path_2","diff",p,.65,(.36,.28,.16,1))
    rockc=pbr(t,"mossy_rock","diff",p,.85,(.22,.25,.19,1))
    c=mix(t,grass,soil,a);c=mix(t,c,rockc,mathnode(t,"MULTIPLY",wet,.44))
    n,_=noise(t,p,.78,4);micro,_=noise(t,p,18,3)
    c=multiply(t,c,ramp(t,n,[(.14,(.58,.67,.46,1)),(.52,(.89,.98,.82,1)),(.85,(1,1,.91,1))]),.60)
    c=multiply(t,c,(.58,.72,.69,1),mathnode(t,"MULTIPLY",wet,.63))
    t.links.new(c,b.inputs["Base Color"])
    rough=pbr(t,"forest_floor","rough",p,.7,.86)
    t.links.new(mix(t,rough,(.28,.28,.28,1),wet),b.inputs["Roughness"])
    bump(t,b,micro,.36,.038);return m
bankmat=bank_material()
def water_material(name,fall=False):
    m,t,b=mat(name);p=position(t);dep=attr(t,"Depth");foam=attr(t,"Foam")
    def stretch(scale):
        n=t.nodes.new("ShaderNodeVectorMath");n.operation="MULTIPLY";t.links.new(p,n.inputs[0]);n.inputs[1].default_value=scale;return n.outputs[0]
    # Different directional wave bands, not uniformly tinted flat water.
    n1,_=noise(t,stretch((1.2,4.5,.42) if not fall else (7.,1.1,.42)),3.9,3)
    n2,_=noise(t,stretch((4.1,1.0,.6) if not fall else (3.1,1.,.7)),8.0,2)
    wav=mathnode(t,"ADD",mathnode(t,"MULTIPLY",n1,.66),mathnode(t,"MULTIPLY",n2,.34))
    color=ramp(t,dep,[(0.,(.65,.84,.68,1)),(.32,(.24,.60,.49,1)),(1.,(.035,.25,.24,1))])
    if fall:color=mix(t,(.23,.52,.55,1),(.80,.92,.93,1),remap(t,n1,.34,.72))
    broken=mathnode(t,"MULTIPLY",foam,remap(t,wav,.49,.68))
    t.links.new(mix(t,color,(.87,.95,.92,1),broken),b.inputs["Base Color"])
    t.links.new(mix(t,(.08,.08,.08,1),(.43,.43,.43,1),broken),b.inputs["Roughness"])
    t.links.new(mix(t,(.82,.82,.82,1) if not fall else (.45,.45,.45,1),(.13,.13,.13,1),broken),b.inputs["Transmission Weight"])
    b.inputs["IOR"].default_value=1.333;b.inputs["Coat Weight"].default_value=.28;b.inputs["Coat Roughness"].default_value=.08
    bump(t,b,wav,.27,.019 if not fall else .028);return m
watermat=water_material("L01 transparent depth-water")
fallmat=water_material("L01 falling sheet with longitudinal fiber",True)
def field_sheet(name,dist,level,bed,w,d,mat=watermat,nx=100,ny=84,foam_extra=None):
    # Clip each grid triangle at the same shoreline used for ground geometry.
    # No independent flat rectangular colored sheet protruding beyond the bank.
    vs=[];fs=[];depth=[];fo=[]
    def add(poly):
        if len(poly)<3:return
        start=len(vs)
        for x,y,sd in poly:
            z=level(x,y) if callable(level) else level
            vs.append((x,y,z+.012+.005*jitter(x*5,y*5,7)))
            depth.append(clamp((z-bed(x,y))/1.35))
            f=.72*(1-smooth(.035,.55,-sd))
            if foam_extra:f=max(f,foam_extra(x,y))
            fo.append(clamp(f))
        fs.append(tuple(start+i for i in range(len(poly))))
    def cut(tri):
        result=[]
        for a,b in zip(tri,tri[1:]+tri[:1]):
            ain=a[2]<=0;bin=b[2]<=0
            if ain:result.append(a)
            if ain!=bin:
                t=a[2]/(a[2]-b[2]);result.append((a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,0.))
        add(result)
    grid=[[(x,y,dist(x,y)) for i in range(nx+1) for x in [w*(i/nx-.5)]] for j in range(ny+1) for y in [d*(j/ny-.5)]]
    for j in range(ny):
        for i in range(nx):
            a,b,c,e=grid[j][i],grid[j][i+1],grid[j+1][i+1],grid[j+1][i]
            cut([a,b,c]);cut([a,c,e])
    assert fs,name
    return mesh(name,vs,fs,mat,{"Depth":depth,"Foam":fo})
def natural_bed(dist,depth=1.1,level=0.):
    def h(x,y):
        d=dist(x,y)
        if d<0:return level-depth*smooth(0,1.35,-d)-.018*max(0.,jitter(x*1.7,y*1.7,1))*smooth(0,.20,-d)
        return level+.43*smooth(0,1.55,d)+.13*jitter(x*.65,y*.71,4)*smooth(0,.85,d)
    def masks(x,y):
        d=dist(x,y);return (1-smooth(.20,1.75,d),1-smooth(-.45,.45,d))
    return h,masks
def botanical(kind,x,y,z,width,seed):
    me=bot[kind];lo=Vector(tuple(min(v.co[i] for v in me.vertices) for i in range(3)));hi=Vector(tuple(max(v.co[i] for v in me.vertices) for i in range(3)))
    scale=width/max(hi.x-lo.x,hi.y-lo.y,1e-6)
    o=bpy.data.objects.new("Exact retained "+kind,me);bpy.context.scene.collection.objects.link(o)
    o.matrix_world=Matrix.Translation(Vector((x,y,z)))@Matrix.Rotation(random.Random(seed).uniform(0,math.tau),4,"Z")@Matrix.Scale(scale,4)@Matrix.Translation(-Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z)))
def scatter_banks(dist,h,w,d,seed,wetland=False):
    rng=random.Random(seed)
    # Stratified shoreline sample, many small gravel points plus few anchor rocks.
    rocks=plants=0
    for i in range(260):
        x=rng.uniform(-w*.46,w*.46);y=rng.uniform(-d*.46,d*.46);sd=dist(x,y)
        if -.24<sd<.87 and rocks<38 and rng.random()<.68:
            size=rng.uniform(.16,.51)*(2.3 if rocks%8==0 else 1.)
            rock(x,y,h(x,y)-size*.19,size,seed+i);rocks+=1
        elif .42<sd<2.35 and plants<30 and rng.random()<.44:
            if wetland:botanical("reed",x,y,h(x,y)-.03,rng.uniform(.47,.83),seed+i)
            else:green(x,y,h(x,y)-.02,rng.uniform(.40,.87),seed+i)
            plants+=1
    return {"rock_instances":rocks,"bank_plants":plants}
def water_study(id,dist,w,d,depth,seed,wetland=False,lotus=False):
    h,masks=natural_bed(dist,depth)
    heightfield(id+" continuous carved bed / banks",w,d,h,masks,bankmat,nx=124,ny=104)
    field_sheet(id+" clipped optical surface",dist,0.,h,w,d)
    counts=scatter_banks(dist,h,w,d,seed,wetland)
    if lotus:
        rng=random.Random(seed+89);added=0
        for i in range(250):
            x=rng.uniform(-w*.38,w*.38);y=rng.uniform(-d*.38,d*.38)
            if -.95<dist(x,y)<-.16 and abs(x)>1.25 and added<24:
                botanical("lotus",x,y,.026,rng.uniform(.45,.79),seed+i);added+=1
        counts["lotus_instances"]=added
        # Reuse bridge over a narrow inlet at the southern margin, not across deep lake.
        clone("EM11",0,-d*.28,.12,width=4.3,angle=math.pi/2)
    return h,counts
def w01():
    center=lambda y:.65*math.sin(y*.48)+.20*math.sin(y*1.3)
    dist=lambda x,y:abs(x-center(y))-(1.07+.21*math.cos(y*.72))+.09*jitter(x*.95,y*.85,6)
    h,c=water_study("W01",dist,13,13,.73,1101)
    tree(-4.4,3.9,h(-4.4,3.9),2.8)
    return {"purpose":"Clear rocky brook, shallow bed, interrupted foam","counts":c}
def w02():
    center=lambda y:1.85*math.sin(y*.30+.6)
    dist=lambda x,y:abs(x-center(y))-(2.0+.42*math.cos(y*.58))+.10*jitter(x*.7,y*.8,8)
    h,c=water_study("W02",dist,19,15,1.48,1202)
    tree(-6,3.9,h(-6,3.9),3.2);tree(6,-3.9,h(6,-3.9),3.1,"Maple")
    return {"purpose":"Broad winding river, asymmetric shoals and grouped shoreline","counts":c}
def w03():
    dist=lambda x,y:(math.hypot((x+.27*math.sin(y*.65))/4.6,(y-.24*math.sin(x*.7))/3.8)-1)*4+.18*jitter(x*.75,y*.72,3)
    h,c=water_study("W03",dist,15,13,1.65,1303)
    tree(-5.0,3.5,h(-5,3.5),2.7);rock(4.8,2.8,h(4.8,2.8)-.2,1.9,1381)
    return {"purpose":"Natural deep lake with visible shallow rim and irregular shore","counts":c}
def cascade(tiers,seed):
    # Shared levels and exact lip coordinates drive terrain, surface and curtain.
    lips=[1.55] if tiers==1 else [2.9,-.65]
    levels=[3.30,0.] if tiers==1 else [4.65,2.20,0.]
    w,d=15.,15.
    center=lambda y:.38*math.sin(y*.48)
    def half(y):
        if y<-2.4:return 1.35+1.55*math.exp(-((y+4.6)/2.0)**2)
        return 1.36+.16*math.cos(y*.62)
    def level(y):
        for i,lip in enumerate(lips):
            if y>=lip:return levels[i]
        return levels[-1]
    def signed(x,y):return abs(x-center(y))-half(y)
    def h(x,y):
        sd=signed(x,y);l=level(y)
        # Bed below actual surface, broad side terraces, stronger cliff shoulders.
        if sd<0:return l-.44*smooth(0,1.0,-sd)-.05
        return l+.60*smooth(0,1.5,sd)+.28*smooth(1.1,3.4,sd)+.12*jitter(x*.71,y*.67,2)*smooth(0,.8,sd)
    def masks(x,y):
        sd=signed(x,y);return (1-smooth(.25,1.9,sd),1-smooth(-.45,.50,sd))
    heightfield("Continuous stepped stream bed",w,d,h,masks,bankmat,nx=142,ny=160)
    # Surface per reach. All reaches stop/start exactly at the physical lip.
    edges=[d/2]+lips+[-d/2]
    for i,l in enumerate(levels):
        low,high=edges[i+1],edges[i]
        def clip(x,y,low=low,high=high):return max(signed(x,y),low-y,y-high)
        def extra(x,y,low=low,high=high,i=i):
            return .84*math.exp(-((y-high+.45)/.57)**2) if i>0 else .28*math.exp(-((y-low-.10)/.24)**2)
        field_sheet("Water reach "+str(i),clip,l,h,w,d,nx=100,ny=140,foam_extra=extra)
    for j,lip in enumerate(lips):
        up,down=levels[j],levels[j+1];N,M=64,44;vs=[];fs=[];fo=[]
        for i in range(N+1):
            t=i/N
            y=lip+.025-.92*t**1.45
            z=down+.032+(up-down)*(1-t**1.65)
            for q in range(M+1):
                u=2*q/M-1;x=center(lip)+u*half(lip)*(.97+.13*t)
                vs.append((x,y+.045*math.sin(u*21)*math.sin(math.pi*t),z+.025*math.sin(u*16+t*7)*math.sin(math.pi*t)))
                fo.append(clamp(.32+.55*smooth(.67,1,t)+.16*smooth(.78,1,abs(u))))
        for i in range(N):
            for q in range(M):
                a=i*(M+1)+q;fs.append((a,a+1,a+M+2,a+M+1))
        mesh("Connected falling sheet "+str(j),vs,fs,fallmat,{"Depth":[.38]*len(vs),"Foam":fo})
        # Scanned vertical rock faces flank the actual lip, no geometry across water curtain.
        for side in (-1,1):
            x=center(lip)+side*3.25
            scan("rock_face_02",x,lip-.30,down-.18,3.1,1.7,up-down+.88,.14*side)
            rock(x-side*.48,lip-1.2,down+.14,1.5,seed+j*4+side)
    c=scatter_banks(signed,h,w,d,seed)
    return {"purpose":"Single connected lip / falling sheet / plunge pool" if tiers==1 else "Two distinct linked cascades with intermediate basin","counts":c,"water_levels":levels,"lip_y":lips}
def w04():return cascade(1,1404)
def w05():return cascade(2,1505)
def w06():
    # Exposed gravel bar is a positive island in the same signed field.
    coast=lambda x,y:abs(x-.7*math.sin(y*.44))-2.9
    bar=lambda x,y:(math.hypot((x-.65)/1.18,(y+.35)/2.6)-1)*1.18
    dist=lambda x,y:max(coast(x,y),-bar(x,y))+.05*jitter(x*1.5,y*1.2,6)
    h,c=water_study("W06",dist,14,13,.62,1606)
    rng=random.Random(16061)
    for i in range(35):
        x=.65+rng.uniform(-.85,.85);y=-.35+rng.uniform(-1.9,1.9)
        if dist(x,y)>.025:rock(x,y,h(x,y)-.035,rng.uniform(.10,.24),16070+i)
    return {"purpose":"Shallow gravel bar and wet shingle edge","counts":c}
def w07():
    dist=lambda x,y:(math.hypot(x/4.4,(y-.55)/3.7)-1)*3.7+.13*jitter(x*.8,y*.9,9)
    h,c=water_study("W07",dist,15,13,.95,1707,lotus=True)
    tree(-5.3,3.0,h(-5.3,3),2.7,"Blossom")
    return {"purpose":"Lotus pond with exact retained lotus meshes and EM11 bridge","counts":c}
def w08():
    # Three shallow pools join through a low wet swale; higher islands remain dry.
    def ellipse(x,y,cx,cy,rx,ry):return (math.hypot((x-cx)/rx,(y-cy)/ry)-1)*min(rx,ry)
    dist=lambda x,y:min(ellipse(x,y,-1.6,-1.3,2.7,2.15),ellipse(x,y,1.9,1.4,2.8,2.35),ellipse(x,y,-2.1,3.1,1.7,1.4))+.18*jitter(x*1.1,y*1.1,8)
    h,c=water_study("W08",dist,15,13,.44,1808,wetland=True)
    tree(-5.0,3.7,h(-5,3.7),2.4)
    return {"purpose":"Reed wetland, shallow interconnected pools and retained reed geometry","counts":c}
def frame_scene(id,objs):
    lo,hi=bounds(objs);c=(lo+hi)/2;width=max(hi-lo)
    s,cam=setup(width)
    # Resolve only the floor belonging to the current scene.
    floor=next(o for o in s.objects if o.name.startswith("REVIEW_GROUND"))
    floor.location.z=lo.z-(2.5 if id=="M08" else .085)
    for o in s.objects:
        if o.type=="LIGHT":
            f=max(1.,width/8);o.location=c+o.location*f;o.data.energy*=f*f;o.data.size*=f
            o.rotation_euler=(c-o.location).to_track_quat("-Z","Y").to_euler()
    s.cycles.samples=32;s.cycles.adaptive_threshold=.045
    el=math.asin(26/50);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
    cam.location=c+direction*max(35,width*3);cam.rotation_euler=(c-cam.location).to_track_quat("-Z","Y").to_euler()
    right=cam.rotation_euler.to_matrix()@Vector((1,0,0));up=cam.rotation_euler.to_matrix()@Vector((0,1,0))
    corners=[Vector((x,y,z))-c for x in (lo.x,hi.x) for y in (lo.y,hi.y) for z in (lo.z,hi.z)]
    cam.data.ortho_scale=1.09*max(2*max(abs(v.dot(right)) for v in corners),2*max(abs(v.dot(up)) for v in corners)*1280/720)
    cam.data.clip_end=max(500,width*8)
    return s,cam,lo,hi
builders={"M01":m01,"M02":m02,"M04":m04,"M05":m05,"M06":m06,"M07":m07,"M08":m08} if group=="M" else {"W01":w01,"W02":w02,"W03":w03,"W04":w04,"W05":w05,"W06":w06,"W07":w07,"W08":w08}
rows=[];errors=[];scenes={}
def receipt():
    (out/"review_receipt.json").write_text(json.dumps(sorted(rows,key=lambda r:r["id"]),indent=2))
    (out/"errors.json").write_text(json.dumps(errors,indent=2))
if group=="M":
    old=root/"gv";rr=next(r for r in json.loads((old/"review_receipt.json").read_text()) if r["id"]=="GV04")
    assert sha(old/"GV04.png")==rr["image_sha256"]
    shutil.copy2(old/"GV04.png",out/"M03.png")
    rows.append({"id":"M03","status":"REUSED_COMPONENT_LOCK","purpose":"Exact GV04 R2 scan-rock shelf composition","image_sha256":sha(out/"M03.png"),"source_review_artifact":17536236672,"source_editable_artifact":17535573678,"source_blend_sha256":"4bfa7b7d73588196449bbb8bd39f2e5973076d147a67257b801030846dcbfccc","rendered_this_run":False,"canonical_activation":False})
    receipt()
for id,author in builders.items():
    s=bpy.data.scenes.new(id);bpy.context.window.scene=s;used=[]
    try:
        spec=author();spec={"purpose":spec} if isinstance(spec,str) else spec
        objs=meshes();assert objs,id
        for o in objs:o.data.calc_loop_triangles()
        scene,cam,lo,hi=frame_scene(id,objs)
        row={"id":id,**spec,"status":"CANDIDATE_REVIEW","scan_instances":used,"triangles":sum(len(o.data.loop_triangles) for o in objs),"mesh_objects":len(objs),"bounds":[list(lo),list(hi)],"camera_ortho_scale":cam.data.ortho_scale,"rendered_this_run":False,"canonical_activation":False,"owner_accepted":False,"static_only":True}
        rows.append(row);scenes[id]=scene
        print("L01_BUILT",id,row["triangles"],flush=True);receipt()
    except Exception as e:
        errors.append({"id":id,"phase":"build","error":str(e),"trace":traceback.format_exc()});print(traceback.format_exc(),flush=True);receipt()
        bpy.context.window.scene=scratch
        for o in list(s.objects):bpy.data.objects.remove(o,do_unlink=True)
        bpy.data.scenes.remove(s)
assert scenes
# Save a shared editable library BEFORE expensive renders, preserve independently built scenes.
bpy.context.window.scene=next(iter(scenes.values()));bpy.data.scenes.remove(scratch)
bpy.ops.file.pack_all();blend=out/("L01_"+group+"_shared.blend");bpy.ops.wm.save_as_mainfile(filepath=str(blend))
(out/"library_receipt.json").write_text(json.dumps({"blend":blend.name,"sha256":sha(blend),"scenes":list(scenes),"source_pins":pins,"source_scan_receipt":cr,"pbr_sha256":sha(src),"canonical_activation":False,"static_only":True,"snow_owner_lock":"NE01 R3 unchanged; not loaded or rendered"},indent=2))
for row in rows:
    id=row["id"]
    if id not in scenes:continue
    try:
        scene=scenes[id];bpy.context.window.scene=scene
        pic=out/(id+".png");render(scene,pic);row.update({"image_sha256":sha(pic),"rendered_this_run":True,"blender":bpy.app.version_string})
        print("L01_RENDERED",id,flush=True)
    except Exception as e:
        errors.append({"id":id,"phase":"render","error":str(e),"trace":traceback.format_exc()});row["status"]="HOLD_RENDER_ERROR";print(traceback.format_exc(),flush=True)
    receipt()
assert not errors,errors
assert len(rows)==8 and all("image_sha256" in r for r in rows)
