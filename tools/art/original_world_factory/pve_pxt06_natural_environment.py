"""Natural environment gap-only master studies. No canonical map or gameplay output."""
import bpy, math, random, ast, json, hashlib, sys
from pathlib import Path
from mathutils import Vector, Matrix
from mathutils.noise import noise as n3
from mathutils.bvhtree import BVHTree
D=Path(__file__).resolve().parent
sys.path.insert(0,str(D))
from professional_blender_craft import source_pbr, node_image, mathnode, noise, ramp, mix, bump
base,em,out=map(lambda s:Path(s).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with open(p,"rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
tree=ast.parse((D/"pve_pxt06_architecture_review.py").read_text())
exec(compile(ast.Module(body=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name in {"meshes","bounds","light","setup","render"}],type_ignores=[]),str(D/"pve_pxt06_architecture_review.py"),"exec"),globals())
src=base/"pxt06-source/terrain.blend"
assert sha(src)=="448440e82c11186b58c2febc75d0834be3d081feecc0256ab34e42847153a429"
prov=json.loads((base/"pxt06-assets/provenance.json").read_text());assert prov["license"]=="CC0"
bpy.ops.wm.open_mainfile(filepath=str(src))
scratch=bpy.context.scene;scratch.name="NE source scratch"
images=source_pbr(base/"pxt06-assets",prov)
models={}
for o in scratch.objects:
    if o.type=="MESH":
        for name in ("rock_moss_set_01","fern_02","shrub_02","weed_plant_02"):
            if o.name.startswith(name+"_") and o.data not in models.setdefault(name,[]):models[name].append(o.data)
assert all(models.get(k) for k in ("rock_moss_set_01","fern_02","shrub_02","weed_plant_02"))
for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
receipts={r["id"]:r for r in json.loads((em/"source_receipt.json").read_text())}
templates={};pins={}
for id in ("EM01","EM02","EM03"):
    path=em/(id+".glb");assert sha(path)==receipts[id]["sha256"]
    before=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=str(path));bpy.context.view_layer.update()
    obs=[o for o in bpy.data.objects if o not in before]
    templates[id]=[(o.name,o.data,o.matrix_world.copy()) for o in obs if o.type=="MESH"];assert templates[id]
    pins[id]=sha(path)
    for o in obs:bpy.data.objects.remove(o,do_unlink=True)
def clamp(q):return max(0.,min(1.,q))
def smooth(a,b,q):
    t=clamp((q-a)/(b-a));return t*t*(3-2*t)
def jitter(x,y,z=0):return n3(Vector((x,y,z)))
def mesh(name,vs,fs,mat,fields=None):
    me=bpy.data.meshes.new(name);me.from_pydata(vs,[],fs);me.update()
    if mat:me.materials.append(mat)
    for p in me.polygons:p.use_smooth=True
    if fields:
        for key,values in fields.items():
            assert len(values)==len(vs)
            a=me.attributes.new(name=key,type="FLOAT",domain="POINT");a.data.foreach_set("value",values)
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);return o
def mat(name):
    m=bpy.data.materials.new(name);m.use_nodes=True;return m,m.node_tree,m.node_tree.nodes.get("Principled BSDF")
def position(t):return t.nodes.new("ShaderNodeNewGeometry").outputs["Position"]
def attr(t,key):
    n=t.nodes.new("ShaderNodeAttribute");n.attribute_name=key;return n.outputs["Fac"]
def vecmath(t,op,a,b):
    n=t.nodes.new("ShaderNodeVectorMath");n.operation=op;t.links.new(a,n.inputs[0])
    if isinstance(b,tuple):n.inputs[1].default_value=b
    else:t.links.new(b,n.inputs[1])
    return n.outputs["Value"] if op=="DOT_PRODUCT" else n.outputs["Vector"]
def remap(t,q,a,b):
    n=t.nodes.new("ShaderNodeMapRange");n.interpolation_type="SMOOTHSTEP";n.clamp=True
    t.links.new(q,n.inputs["Value"]);n.inputs["From Min"].default_value=a;n.inputs["From Max"].default_value=b
    return n.outputs["Result"]
def pbr(t,key,ch,pos,scale,default):
    im=images.get((key,ch))
    return node_image(t,im,pos,scale) if im else default
def linkval(t,socket,v):
    if isinstance(v,(int,float,tuple,list)):socket.default_value=v
    else:t.links.new(v,socket)
def clone(id,x=0,y=0,z=0,width=None,select=None,angle=0):
    data=[v for v in templates[id] if select is None or select(v[0])];assert data,(id,select)
    rot=Matrix.Rotation(angle,4,"Z")
    pts=[]
    for _,me,m in data:
        lo=[min(v.co[i] for v in me.vertices) for i in range(3)];hi=[max(v.co[i] for v in me.vertices) for i in range(3)]
        pts.extend(rot@m@Vector((a,b,c)) for a in (lo[0],hi[0]) for b in (lo[1],hi[1]) for c in (lo[2],hi[2]))
    lo=Vector(tuple(min(v[i] for v in pts) for i in range(3)));hi=Vector(tuple(max(v[i] for v in pts) for i in range(3)))
    s=width/max(hi.x-lo.x,hi.y-lo.y) if width else 1.
    t=Matrix.Translation(Vector((x,y,z)))@Matrix.Scale(s,4)@Matrix.Translation(-Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z)))@rot
    obs=[]
    for name,me,m in data:
        o=bpy.data.objects.new(id+" "+name,me);bpy.context.scene.collection.objects.link(o);o.matrix_world=t@m;obs.append(o)
    bpy.context.view_layer.update();return obs
def model(kind,x,y,z,width,seed=0):
    me=models[kind][seed%len(models[kind])]
    lo=Vector(tuple(min(v.co[i] for v in me.vertices) for i in range(3)));hi=Vector(tuple(max(v.co[i] for v in me.vertices) for i in range(3)))
    s=width/max(hi.x-lo.x,hi.y-lo.y,1e-6)
    o=bpy.data.objects.new("Retained "+kind,me);bpy.context.scene.collection.objects.link(o)
    o.matrix_world=Matrix.Translation(Vector((x,y,z)))@Matrix.Rotation(random.Random(seed).uniform(0,math.tau),4,"Z")@Matrix.Scale(s,4)@Matrix.Translation(-Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z)))
    return o
def bvh(obs):
    bpy.context.view_layer.update();vs=[];fs=[]
    for o in obs:
        off=len(vs);vs.extend(o.matrix_world@v.co for v in o.data.vertices);fs.extend(tuple(off+i for i in p.vertices) for p in o.data.polygons)
    return BVHTree.FromPolygons(vs,fs)
def top_at(b,x,y):
    return b.ray_cast(Vector((x,y,60)),Vector((0,0,-1)),100)
def source_ground(id,width):
    obs=clone(id,width=width)
    terrain=next(o for o in obs if "dry ground" in o.name.lower() or "static color" in o.name.lower())
    return obs,terrain,bvh([terrain])
def z_at(b,x,y):
    p,_,_,_=top_at(b,x,y);return p.z if p is not None else 0.
def surface_material(name,bed=False):
    m,t,bs=mat(name);pos=position(t);n,_=noise(t,pos,3.8,4)
    bank=attr(t,"Bank");wet=attr(t,"Wet")
    grass=pbr(t,"leafy_grass","diff",pos,.58,(.17,.24,.09,1))
    soil=pbr(t,"grass_path_2","diff",pos,.72,(.29,.23,.13,1))
    rocky=pbr(t,"mossy_rock","diff",pos,.68,(.21,.24,.17,1))
    base=mix(t,grass,soil,bank);base=mix(t,base,rocky,wet)
    macro=ramp(t,n,[(.13,(.66,.71,.56,1)),(.87,(1,.98,.91,1))])
    mul=t.nodes.new("ShaderNodeMixRGB");mul.blend_type="MULTIPLY";mul.inputs[0].default_value=.55;t.links.new(base,mul.inputs[1]);t.links.new(macro,mul.inputs[2]);t.links.new(mul.outputs[0],bs.inputs["Base Color"])
    rough=pbr(t,"forest_floor","rough",pos,.66,(.83,.83,.83,1))
    t.links.new(mix(t,rough,(.31,.31,.31,1),wet),bs.inputs["Roughness"])
    micro,_=noise(t,pos,24,3);bump(t,bs,micro,.28,.032)
    return m
def heightfield(name,w,d,height,masks,material,nx=124,ny=100):
    vs=[];fs=[];bank=[];wet=[]
    for j in range(ny+1):
        y=d*(j/ny-.5)
        for i in range(nx+1):
            x=w*(i/nx-.5);vs.append((x,y,height(x,y)));a,b=masks(x,y);bank.append(clamp(a));wet.append(clamp(b))
    for j in range(ny):
        for i in range(nx):
            a=j*(nx+1)+i;fs.append((a,a+1,a+nx+2,a+nx+1))
    return mesh(name,vs,fs,material,{"Bank":bank,"Wet":wet})
def snow_material():
    m,t,bs=mat("NE powder snow — coarse crust and microcrystal")
    pos=position(t);n,_=noise(t,pos,15,3);micro,_=noise(t,pos,83,2)
    t.links.new(ramp(t,n,[(.12,(.60,.73,.83,1)),(.57,(.82,.90,.96,1)),(.87,(.96,.97,1,1))]),bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value=.81;bs.inputs["Subsurface Weight"].default_value=.065;bump(t,bs,micro,.18,.012)
    return m
snow=snow_material()
def snow_cover(o,blockers=None,coverage=.8,road=False):
    # Object-local copied graph, original data/material never modified.
    me=o.data.copy();o.data=me
    if blockers:
        values=[]
        for v in me.vertices:
            q=o.matrix_world@v.co
            hit,_,_,_=top_at(blockers,q.x,q.y);values.append(0. if hit is not None and hit.z>q.z+.16 else 1.)
        a=me.attributes.new(name="SkyExposure",type="FLOAT",domain="POINT");a.data.foreach_set("value",values)
    for i,original in enumerate(list(me.materials)):
        if not original or not original.use_nodes:continue
        m=original.copy();m.name="NE snow variant "+original.name;me.materials[i]=m
        t=m.node_tree;bs=next((n for n in t.nodes if n.type=="BSDF_PRINCIPLED"),None)
        if not bs:continue
        base=bs.inputs["Base Color"].links[0].from_socket if bs.inputs["Base Color"].is_linked else tuple(bs.inputs["Base Color"].default_value)
        pos=position(t);geo=t.nodes.new("ShaderNodeNewGeometry")
        up=vecmath(t,"DOT_PRODUCT",geo.outputs["Normal"],(0,0,1));slope=remap(t,up,.31,.86)
        macro,_=noise(t,pos,.70,3);fine,_=noise(t,pos,5.3,3)
        q=mathnode(t,"ADD",mathnode(t,"MULTIPLY",macro,.68),mathnode(t,"MULTIPLY",fine,.32))
        if road and not isinstance(base,tuple):
            sep=t.nodes.new("ShaderNodeSeparateColor");t.links.new(base,sep.inputs[0])
            warm=mathnode(t,"SUBTRACT",sep.outputs["Red"],sep.outputs["Green"])
            q=mathnode(t,"SUBTRACT",q,mathnode(t,"MULTIPLY",remap(t,warm,.025,.13),.23))
        q=mathnode(t,"ADD",q,coverage-.65)
        f=mathnode(t,"MULTIPLY",remap(t,q,.37,.62),slope)
        if blockers:f=mathnode(t,"MULTIPLY",f,attr(t,"SkyExposure"))
        t.links.new(mix(t,base,(.85,.91,.97,1),f),bs.inputs["Base Color"])
        rr=bs.inputs["Roughness"].links[0].from_socket if bs.inputs["Roughness"].is_linked else bs.inputs["Roughness"].default_value
        t.links.new(mix(t,(rr,rr,rr,1) if isinstance(rr,float) else rr,(.86,.86,.86,1),f),bs.inputs["Roughness"])
def snow_caps(o):
    # Sample real exposed scan surface; only connected, upward cells become rounded snow geometry.
    lo,hi=bounds([o]);tree=bvh([o]);n=48;vs=[];valid=[];fs=[]
    for j in range(n+1):
        y=lo.y+(hi.y-lo.y)*j/n
        for i in range(n+1):
            x=lo.x+(hi.x-lo.x)*i/n;hit,no,_,_=top_at(tree,x,y)
            q=.55+.37*jitter(x*2,y*2,4)+.18*jitter(x*7,y*7,9)
            ok=hit is not None and no.z>.48 and q>.35
            vs.append((x,y,hit.z+.018+.105*smooth(.35,.86,q)*smooth(.48,.92,no.z) if ok else lo.z))
            valid.append(ok)
    for j in range(n):
        for i in range(n):
            a=j*(n+1)+i;ids=(a,a+1,a+n+2,a+n+1)
            if all(valid[k] for k in ids) and max(vs[k][2] for k in ids)-min(vs[k][2] for k in ids)<.34:fs.append(ids)
    if not fs:return
    # Strip unused vertices so review bounds stay physical.
    used=sorted({i for f in fs for i in f});lut={i:j for j,i in enumerate(used)}
    cap=mesh("NE geometry snow cap on exact scan",[vs[i] for i in used],[tuple(lut[i] for i in f) for f in fs],snow)
    solid=cap.modifiers.new("Snow edge thickness","SOLIDIFY");solid.thickness=.025
def wet_variant(o):
    o.data=o.data.copy()
    for i,orig in enumerate(list(o.data.materials)):
        if not orig or not orig.use_nodes:continue
        m=orig.copy();m.name="NE wet "+orig.name;o.data.materials[i]=m
        t=m.node_tree;bs=next((n for n in t.nodes if n.type=="BSDF_PRINCIPLED"),None)
        if not bs:continue
        pos=position(t);macro,_=noise(t,pos,.62,3);fine,_=noise(t,pos,6.4,3)
        pool=remap(t,mathnode(t,"ADD",mathnode(t,"MULTIPLY",macro,.78),mathnode(t,"MULTIPLY",fine,.22)),.49,.66)
        base=bs.inputs["Base Color"].links[0].from_socket if bs.inputs["Base Color"].is_linked else tuple(bs.inputs["Base Color"].default_value)
        mul=t.nodes.new("ShaderNodeMixRGB");mul.blend_type="MULTIPLY";mul.inputs[0].default_value=1.;linkval(t,mul.inputs[1],base);t.links.new(mix(t,(.73,.75,.78,1),(.35,.42,.47,1),pool),mul.inputs[2]);t.links.new(mul.outputs[0],bs.inputs["Base Color"])
        t.links.new(mix(t,(.42,.42,.42,1),(.075,.075,.075,1),pool),bs.inputs["Roughness"])
        bs.inputs["Coat Weight"].default_value=.45;bs.inputs["Coat Roughness"].default_value=.11
def water_material(name,fall=False):
    m,t,bs=mat(name);pos=position(t)
    depth=attr(t,"Depth");shore=attr(t,"Foam")
    if fall:
        vec=t.nodes.new("ShaderNodeVectorMath");vec.operation="MULTIPLY";t.links.new(pos,vec.inputs[0]);vec.inputs[1].default_value=(4.5,3.0,.36);pos=vec.outputs["Vector"]
    wave,_=noise(t,pos,5.3 if fall else 3.9,3);fine,_=noise(t,pos,18,2)
    col=ramp(t,depth,[(0.,(.25,.46,.40,1)),(.25,(.075,.30,.27,1)),(1.,(.022,.13,.17,1))])
    if fall:col=mix(t,(.09,.32,.35,1),(.68,.81,.82,1),remap(t,wave,.28,.73))
    foam=mathnode(t,"MULTIPLY",shore,remap(t,wave,.31,.63))
    col=mix(t,col,(.76,.88,.87,1),foam)
    t.links.new(col,bs.inputs["Base Color"]);t.links.new(mix(t,(.15,.15,.15,1),(.49,.49,.49,1),foam),bs.inputs["Roughness"])
    bs.inputs["IOR"].default_value=1.333
    bs.inputs["Transmission Weight"].default_value=.19 if fall else .32
    bs.inputs["Coat Weight"].default_value=.32;bs.inputs["Coat Roughness"].default_value=.13
    bump(t,bs,fine,.26,.025);return m
def river_surface(name,center,half,y0,y1,z,depthfn,mat,n=106,m=42,foamfn=None):
    vs=[];fs=[];depth=[];foam=[]
    for j in range(n+1):
        y=y0+(y1-y0)*j/n
        for i in range(m+1):
            u=2*i/m-1;x=center(y)+u*half(y)
            zz=z(x,y) if callable(z) else z
            vs.append((x,y,zz+.008*jitter(x*3,y*4,8)))
            depth.append(clamp(depthfn(x,y)))
            f=foamfn(x,y,u) if foamfn else .72*smooth(.74,.99,abs(u))
            foam.append(clamp(f))
    for j in range(n):
        for i in range(m):
            a=j*(m+1)+i;fs.append((a,a+1,a+m+2,a+m+1))
    return mesh(name,vs,fs,mat,{"Depth":depth,"Foam":foam})
def ribbon(name,points,width,mat,foam=.8):
    vs=[];fs=[]
    for i,p in enumerate(points):
        p=Vector(p);d=Vector(points[min(len(points)-1,i+1)])-Vector(points[max(0,i-1)])
        side=Vector((-d.y,d.x,0));side.normalize()
        q=width*(.35+.65*math.sin(math.pi*i/max(1,len(points)-1)))*(.8+.2*math.sin(i*2.3))
        vs.extend([tuple(p-side*q),tuple(p+side*q)])
    for i in range(len(points)-1):a=2*i;fs.append((a,a+1,a+3,a+2))
    return mesh(name,vs,fs,mat,{"Depth":[.06]*len(vs),"Foam":[foam]*len(vs)})
def ne01():
    obs,ground,bed=source_ground("EM02",18)
    rocks=[]
    for i,(x,y,w) in enumerate([(-5.8,2.7,2.8),(-4.2,3.5,1.9),(5.5,1.9,2.1),(5.9,3.5,3.2),(-6.1,-2.3,1.5)]):
        rocks.append(model("rock_moss_set_01",x,y,z_at(bed,x,y)-.13,w,120+i))
    canopy=clone("EM03",-4.8,4.0,z_at(bed,-4.8,4.0),width=4.0,select=lambda n:n.startswith("Oak "))
    opaque=bvh(rocks)
    snow_cover(ground,opaque,.85,True)
    for o in rocks:snow_cover(o,coverage=.88);snow_caps(o)
    # Leaf cards retain original cutout alpha; only snow pigment is mixed in.
    for o in canopy:snow_cover(o,coverage=.64)
    for o in obs:
        if o!=ground:snow_cover(o,coverage=.64)
    return {"purpose":"snow accumulation and thaw on exact EM02 road and scan rocks","source":["EM02","EM03","rock_moss_set_01"],"new":["slope / sky exposure / path wear mask","actual sampled snow-cap geometry"],"static":True}
def ne02():
    obs,ground,bed=source_ground("EM01",16)
    for o in obs:wet_variant(o)
    for i,(x,y,w) in enumerate([(-5.3,3.9,1.2),(5.5,3.4,1.45),(-5.9,-2.9,.9)]):
        o=model("rock_moss_set_01",x,y,z_at(bed,x,y)-.08,w,190+i);wet_variant(o)
    clone("EM03",-5.6,4.4,z_at(bed,-5.6,4.4),width=3.5,select=lambda n:n.startswith("Blossom "))
    return {"purpose":"post-rain stone and soil optical study on exact EM01","source":["EM01","EM03","rock_moss_set_01"],"new":["wet darkening / localized low roughness / clear coat"],"static":True}
def cave_material():
    m,t,bs=mat("NE cave weathered limestone / damp strata")
    pos=position(t);p=pbr(t,"mossy_rock","diff",pos,.64,(.22,.23,.20,1))
    v=t.nodes.new("ShaderNodeVectorMath");v.operation="MULTIPLY";t.links.new(pos,v.inputs[0]);v.inputs[1].default_value=(.46,.55,5.2)
    layers,_=noise(t,v.outputs["Vector"],2.3,4)
    shade=ramp(t,layers,[(.15,(.34,.38,.38,1)),(.53,(.67,.72,.66,1)),(.83,(.94,.92,.80,1))])
    mul=t.nodes.new("ShaderNodeMixRGB");mul.blend_type="MULTIPLY";mul.inputs[0].default_value=.72;linkval(t,mul.inputs[1],p);t.links.new(shade,mul.inputs[2]);t.links.new(mul.outputs[0],bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value=.72
    micro,_=noise(t,pos,15,4);bump(t,bs,micro,.39,.07);return m
cavemat=cave_material()
def cavern():
    # Variable-radius continuous inner/outer arch shell along a bent corridor.
    # Entrance and inner chamber are true open space, not stacked-rock illusion.
    ns,na=94,64;vs=[];fs=[]
    def shape(y,a,outer):
        t=(y+5.5)/13.;cx=.56*math.sin(t*3.8)
        rx=(2.10+1.38*math.exp(-((y-1.5)/3.0)**2))*(1-.62*smooth(5.5,7.5,y))
        rz=(2.75+1.12*math.exp(-((y-1.5)/3.5)**2))*(1-.65*smooth(5.5,7.5,y))
        q=.16*jitter(y*.69,math.cos(a)*2.5,math.sin(a)*2.5)+.07*jitter(y*2.3,math.cos(a)*7,math.sin(a)*7)
        thick=(.72+.30*math.sin(a)**2+.16*math.sin(y*.8)) if outer else 0
        xx=cx+(rx+thick)*(1+q)*math.cos(a)
        zz=.06+(rz+thick)*(1+q)*math.sin(a)
        zz+=.11*math.sin(y*.9)*math.sin(a)
        return (xx,y,zz)
    for outer in (False,True):
        for j in range(ns+1):
            y=-5.5+13*j/ns
            for i in range(na+1):vs.append(shape(y,math.pi*i/na,outer))
    stride=na+1;off=(ns+1)*stride
    for layer in (0,off):
        for j in range(ns):
            for i in range(na):
                a=layer+j*stride+i;f=(a,a+1,a+stride+1,a+stride);fs.append(f if layer else tuple(reversed(f)))
    for j in (0,ns):
        for i in range(na):
            a=j*stride+i;fs.append((a,a+off,a+off+1,a+1))
    for i in (0,na):
        for j in range(ns):
            a=j*stride+i;fs.append((a,a+stride,a+stride+off,a+off))
    shell=mesh("NE continuous irregular cave shell",vs,fs,cavemat)
    def h(x,y):return -.06+.11*jitter(x*.6,y*.6,1)+.06*jitter(x*1.7,y*1.8,2)-.24*math.exp(-((x-1.8)/.8)**2-((y-.9)/2.1)**2)
    ground=heightfield("NE cave floor",12,16,h,lambda x,y:(.78,.35 if y>0 else .16),surface_material("NE cave floor moss and silt"))
    for i,(x,y,w) in enumerate([(-3.5,-4.9,2.3),(3.4,-4.7,2.0),(-4.0,-2.8,2.0),(4.0,-1.9,2.3),(-1.9,-.1,.85),(2.3,3.2,1.1)]):
        model("rock_moss_set_01",x,y,h(x,y)-.14,w,300+i)
    for i,(x,y,w) in enumerate([(-3.4,-5.6,.8),(3.0,-5.8,.7),(-3.2,-3.7,.6)]):model("fern_02",x,y,h(x,y),w,320+i)
    # Depositional taper follows actual inside roof height, not floating cones.
    tree=bvh([shell]);rng=random.Random(602);vv=[];ff=[]
    for i in range(17):
        x=rng.uniform(-1.7,1.7);y=rng.uniform(-3.7,5.5)
        hit,_,_,_=tree.ray_cast(Vector((x,y,.22)),Vector((0,0,1)),10)
        if hit is None or hit.z<1.6:continue
        length=rng.uniform(.34,.93);rad=rng.uniform(.08,.23);start=len(vv);n=11
        for j in range(8):
            t=j/7
            for k in range(n):
                a=math.tau*k/n;r=rad*(1-t)**.75*(1+.17*math.sin(k*2.2+j*.9))+.006
                vv.append((x+r*math.cos(a)+.05*t*t,y+r*math.sin(a),hit.z+.045-length*t))
        for j in range(7):
            for k in range(n):
                a=start+j*n+k;ff.append((a,start+j*n+(k+1)%n,start+(j+1)*n+(k+1)%n,a+n))
        ff.append(tuple(start+7*n+k for k in range(n)))
    if ff:mesh("NE mineral dripstone roof deposits",vv,ff,cavemat)
    poolmat=water_material("NE cave seepage pool")
    river_surface("NE small seep pool",lambda y:1.65,lambda y:max(.05,.55*math.sqrt(max(.01,1-((y-.9)/1.55)**2))),-.64,2.44,-.15,lambda x,y:.4,poolmat,n=44,m=24,foamfn=lambda x,y,u:.04)
    return {"purpose":"true 3D cave entrance and interior chamber","source":["rock_moss_set_01","fern_02","PXT06 CC0 PBR"],"new":["continuous variable cross-section cave shell","dripstone","seepage pool"],"static":True}
def ne04():
    center=lambda y:.74*math.sin(y*.39)+.25*math.sin(y*.87)
    half=lambda y:1.75+.55*math.cos(y*.39+.65)+.22*math.sin(y*.8)
    def dist(x,y):return abs(x-center(y))-half(y)+.14*jitter(x*.8,y*1.1,5)
    def h(x,y):
        d=dist(x,y)
        return .35*smooth(0,1.75,d)-.82*smooth(0,1.7,-d)+.14*jitter(x*.65,y*.7,3)*smooth(0,1.2,d)
    def masks(x,y):
        d=dist(x,y);return (1-smooth(.3,1.9,d),1-smooth(-.3,.68,d))
    heightfield("NE shared river bed and banks",16,14,h,masks,surface_material("NE river bank — wet silt to meadow"))
    wm=water_material("NE depth-colored river water")
    river_surface("NE river surface",center,lambda y:half(y)+.12,-7,7,.015,lambda x,y:-h(x,y)/.82,wm,foamfn=lambda x,y,u:.65*smooth(.74,.99,abs(u)))
    rng=random.Random(404)
    for side in (-1,1):
        for i in range(12):
            y=-6.2+i*1.07+rng.uniform(-.26,.26);x=center(y)+side*(half(y)+rng.uniform(.24,1.15));size=rng.uniform(.26,.86)
            if i in (2,7):size*=1.9
            model("rock_moss_set_01",x,y,h(x,y)-size*.12,size,450+i+side*12)
        for i in range(15):
            y=rng.uniform(-6.4,6.4);x=center(y)+side*(half(y)+rng.uniform(.75,2.5));kind=rng.choice(["fern_02","shrub_02","weed_plant_02"])
            model(kind,x,y,h(x,y)-.02,rng.uniform(.45,.93),520+i+side*15)
        for j in range(5):
            y0=-6+j*2.6+rng.uniform(-.2,.2)
            pts=[(center(y)+side*(half(y)-.10-.04*math.sin(k*.7)),y,.043) for k in range(14) for y in [y0+k*.08]]
            ribbon("NE interrupted shore foam",pts,.035,wm,.95)
    clone("EM03",-5.4,4.1,h(-5.4,4.1),width=3.1,select=lambda n:n.startswith("Willow palette "))
    return {"purpose":"continuous river / shore / wet bank system","source":["PXT06 rock and botanical masters","EM03"],"new":["shared signed shoreline field","depth-color water","broken foam ribbons"],"static":True}
def ne05():
    # Elevated channel, broken ledge, plunge pool. Same profile determines ground and water.
    def high(y):return 2.85*smooth(-.25,1.25,y)
    def center(y):return .28*math.sin(y*.64)
    def channel(y):return 1.05+.17*math.sin(y*.74)
    def pool(x,y):return math.hypot((x-.2)/2.9,(y+3.15)/2.55)
    def h(x,y):
        u=abs(x-center(y));p=pool(x,y)
        low=-.76*(1-smooth(.58,1.02,p))
        z=high(y)+low+.10*jitter(x*.9,y*.8,2)
        z+=.53*smooth(1.2,3.4,u)*smooth(-2.1,1.7,y)
        if y>1.25:z-=.43*(1-smooth(.6,1.3,u))
        return z
    def masks(x,y):
        u=abs(x-center(y));return (1-smooth(1.0,3.1,u),max((1-smooth(.9,1.15,pool(x,y))),.92*smooth(-1,0.6,y)*(1-smooth(1.,2.8,u))))
    heightfield("NE carved stepped escarpment and plunge basin",14,14,h,masks,surface_material("NE waterfall ledge and moist earth"))
    for i,(x,y,w) in enumerate([(-2.0,.15,2.3),(2.0,.45,2.5),(-3.6,1.1,2.8),(3.9,.9,3.1),(-2.75,-1.5,1.8),(2.9,-1.5,1.7),(-1.9,1.9,1.2),(2.5,2.4,1.3)]):
        model("rock_moss_set_01",x,y,h(x,y)-w*.32,w,650+i)
    water=water_material("NE upper stream and plunge pool")
    river_surface("NE upper water channel",center,lambda y:channel(y),1.30,7,2.62,lambda x,y:.55,water,foamfn=lambda x,y,u:.42*smooth(.8,1,abs(u)))
    river_surface("NE lower plunge pool",lambda y:.2,lambda y:2.65*math.sqrt(max(.001,1-((y+3.15)/2.46)**2)),-5.60,-.70,.015,lambda x,y:-h(x,y)/.76,water,n=72,m=52,foamfn=lambda x,y,u:max(.55*smooth(.78,1,abs(u)),.9*math.exp(-((y+1.3)/.62)**2)))
    fallmat=water_material("NE falling water longitudinal fiber",True)
    vs=[];fs=[];foam=[];dep=[];N,M=72,38
    for j in range(N+1):
        t=j/N
        y=1.42-2.62*t+.46*math.sin(math.pi*t)
        z=2.62*(1-t**1.65)+.035
        for i in range(M+1):
            u=2*i/M-1;x=center(y)+u*(1.04+.17*t)
            zz=z+.055*math.sin(u*16+t*6)*(math.sin(math.pi*t))
            vs.append((x,y,zz));foam.append(clamp(.38+.50*smooth(.72,1,t)+.25*smooth(.78,1,abs(u))));dep.append(.28)
    for j in range(N):
        for i in range(M):
            a=j*(M+1)+i;fs.append((a,a+1,a+M+2,a+M+1))
    mesh("NE continuous waterfall curtain from lip to impact",vs,fs,fallmat,{"Depth":dep,"Foam":foam})
    rng=random.Random(705)
    for i in range(14):
        a=rng.uniform(0,math.tau);rad=rng.uniform(.48,1.75);cx=.15;cy=-1.48
        pts=[(cx+rad*math.cos(a+k*.065),cy+rad*.54*math.sin(a+k*.065),.045) for k in range(rng.randint(9,21))]
        ribbon("NE fragmented plunge foam arcs",pts,.038,water,.95)
    for i in range(17):
        x=rng.choice([-1,1])*rng.uniform(3.3,5.6);y=rng.uniform(-5.1,5.8);model(rng.choice(["fern_02","shrub_02","weed_plant_02"]),x,y,h(x,y),rng.uniform(.5,1.1),760+i)
    return {"purpose":"waterfall lip, continuous falling sheet, plunge pool and rock bank","source":["PXT06 rock and botanical masters"],"new":["connected height / flow profile","water curtain","impact foam arcs"],"static":True}
def frame(scene,objs):
    lo,hi=bounds(objs);center=(lo+hi)/2;width=max(hi-lo)
    s,cam=setup(width);bpy.data.objects.get("REVIEW_GROUND").location.z=lo.z-.07
    for o in s.objects:
        if o.type=="LIGHT":
            f=max(1.,width/8);o.location=center+o.location*f;o.data.energy*=f*f;o.data.size*=f;o.rotation_euler=(center-o.location).to_track_quat("-Z","Y").to_euler()
    s.cycles.samples=36;s.cycles.adaptive_threshold=.045
    el=math.asin(26/50);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
    cam.location=center+direction*max(35,width*3);cam.rotation_euler=(center-cam.location).to_track_quat("-Z","Y").to_euler()
    right=cam.rotation_euler.to_matrix()@Vector((1,0,0));up=cam.rotation_euler.to_matrix()@Vector((0,1,0))
    corners=[Vector((x,y,z))-center for x in (lo.x,hi.x) for y in (lo.y,hi.y) for z in (lo.z,hi.z)]
    cam.data.ortho_scale=1.11*max(2*max(abs(v.dot(right)) for v in corners),2*max(abs(v.dot(up)) for v in corners)*1280/720)
    return s,cam,lo,hi
def point(name,loc,power,color,radius):
    d=bpy.data.lights.new(name,"POINT");d.energy=power;d.color=color;d.shadow_soft_size=radius
    o=bpy.data.objects.new(name,d);bpy.context.scene.collection.objects.link(o);o.location=loc
rows=[]
for i,build in enumerate((ne01,ne02,cavern,ne04,ne05),1):
    id="NE%02d"%i;scene=bpy.data.scenes.new(id);bpy.context.window.scene=scene
    rec=build();objs=meshes();assert objs
    s,cam,lo,hi=frame(scene,objs)
    if i==1:
        s.world.node_tree.nodes.get("Background").inputs["Color"].default_value=(.72,.83,1,1)
    if i==3:
        point("Cave cool bounce",(0,-2.5,1.8),105,(.65,.79,1),1.3)
        point("Cave reflected pool",(1.4,2.1,1.05),50,(.32,.68,.78),.9)
    if i==5:
        # Slightly more frontal view so falling water and basin read as a single subject.
        center=(lo+hi)/2;cam.location=center+Vector((.45,-1,.66)).normalized()*max(35,max(hi-lo)*3);cam.rotation_euler=(center-cam.location).to_track_quat("-Z","Y").to_euler()
        cam.data.ortho_scale*=1.10
    for o in objs:o.data.calc_loop_triangles()
    pic=out/(id+".png");render(s,pic)
    files={pic.name:sha(pic)}
    if i==3:
        inside=bpy.data.objects.new("NE03 interior review camera",bpy.data.cameras.new("NE03 interior review camera"));s.collection.objects.link(inside)
        inside.data.type="PERSP";inside.data.lens=26;inside.data.clip_start=.05;inside.location=(0,-5.0,1.42);inside.rotation_euler=(Vector((.15,3.8,1.85))-inside.location).to_track_quat("-Z","Y").to_euler()
        s.camera=inside;s.cycles.samples=48
        inside_pic=out/"NE03_interior.png";render(s,inside_pic);files[inside_pic.name]=sha(inside_pic);s.camera=cam
    rows.append({"id":id,**rec,"blender":bpy.app.version_string,"triangles":sum(len(o.data.loop_triangles) for o in objs),"mesh_objects":len(objs),"bounds":[list(lo),list(hi)],"files":files,"canonical_activation":False,"owner_accepted":False})
    (out/"review_receipt.json").write_text(json.dumps(rows,indent=2))
bpy.data.scenes.remove(scratch);bpy.context.window.scene=bpy.data.scenes["NE01"]
bpy.ops.file.pack_all()
blend=out/"NE_shared.blend";bpy.ops.wm.save_as_mainfile(filepath=str(blend))
(out/"library_receipt.json").write_text(json.dumps({"blend":blend.name,"sha256":sha(blend),"source_pins":pins,"pbr_source":sha(src),"scenes":[r["id"] for r in rows],"static_only":True,"canonical_activation":False,"rights":"JX3D source study only"},indent=2))
