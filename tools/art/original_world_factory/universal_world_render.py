"""Independent original environment raster authoring, R1-R3. No gameplay or Source A."""
import ast, json, math, random, sys, hashlib
from pathlib import Path
import bpy
from mathutils import Vector, Matrix

here=Path(__file__).resolve().parent
# Reuse existing original, editable geometry functions without running its old CLI.
factory=here/"factory.py"
tree=ast.parse(factory.read_text())
nodes=[n for n in tree.body if isinstance(n,(ast.Import,ast.ImportFrom,ast.FunctionDef))
       or isinstance(n,ast.Assign) and all(isinstance(t,ast.Name) and t.id in {"PPU","EL","M"} for t in n.targets)]
g={"__name__":"universal_original_geometry"}
exec(compile(ast.Module(body=nodes,type_ignores=[]),str(factory),"exec"),g)
args=sys.argv[sys.argv.index("--")+1:]
realm=int(args[0]); out=Path(args[1]).resolve(); out.mkdir(parents=True,exist_ok=True)
assert realm in (1,2,3)
pi=math.pi
families={
 1:[("bamboo_grove","bamboo_court"),("moss_rock","rock"),("fern_bank","fern"),("ancient_stela","stela"),("bamboo_screen","bamboo"),("wooden_trail","trail")],
 2:[("mist_pine","pine"),("scholar_crag","cloud_rockery"),("cliff_face","cliff"),("mountain_fern","fern"),("broken_gate","gate"),("stone_steps","steps")],
 3:[("lotus_pool","moon_lotus_pond"),("reed_bed","reeds"),("wet_boulder","rock"),("waterside_stela","stela"),("fallen_tree","log"),("waterfall_rock","falls")]}
M=g["M"]; mat=g["mat"]; mesh=g["mesh"]; rod=g["rod"]; cube=g["cube"]; ellipsoids=g["ellipsoids"]

def finish_materials():
    # Restrained shaded natural palette, multiscale grain and bump; no imported textures.
    colors={"rock":(.18,.22,.19),"stone":(.26,.28,.23),"wood":(.13,.078,.043),"wood_light":(.20,.12,.065),"moss":(.075,.16,.042),"pine_dark":(.035,.11,.060),"pine_light":(.075,.19,.080),"leaf":(.07,.19,.065),"water":(.045,.20,.17),"water_fall":(.095,.29,.31)}
    for key,color in colors.items():
        if key not in M:continue
        m=M[key];m.diffuse_color=(*color,1);n=m.node_tree.nodes;l=m.node_tree.links;p=n.get("Principled BSDF")
        p.inputs["Metallic"].default_value=0;p.inputs["Roughness"].default_value=.32 if key in ("water","water_fall") else .82
        noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=11;noise.inputs["Detail"].default_value=4
        ramp=n.new("ShaderNodeValToRGB");ramp.color_ramp.elements[0].color=(*(v*.57 for v in color),1);ramp.color_ramp.elements[1].color=(*(v*1.4 for v in color),1)
        l.new(noise.outputs["Fac"],ramp.inputs["Fac"]);l.new(ramp.outputs["Color"],p.inputs["Base Color"])
        fine=n.new("ShaderNodeTexNoise");fine.inputs["Scale"].default_value=55;fine.inputs["Detail"].default_value=2
        b=n.new("ShaderNodeBump");b.inputs["Strength"].default_value=.22 if key=="rock" else .13;b.inputs["Distance"].default_value=.08
        l.new(fine.outputs["Fac"],b.inputs["Height"]);l.new(b.outputs["Normal"],p.inputs["Normal"])
def leaf(vs,fs,p,v,width):
    p=Vector(p);v=Vector(v);side=v.normalized().cross(Vector((0,0,1)))
    if side.length<.001:side=v.normalized().cross(Vector((0,1,0)))
    side.normalize();side*=width;mid=p+v*.43;i=len(vs)
    vs.extend([tuple(p),tuple(mid+side),tuple(mid+Vector((0,0,width*.12))),tuple(mid-side),tuple(p+v)])
    fs.extend([(i,i+1,i+2),(i,i+2,i+3),(i+1,i+4,i+2),(i+2,i+4,i+3)])
def needles(cx,cy,h,seed):
    # Replaces round canopy balls with crooked trunk and real folded needle fans.
    rng=random.Random(seed);vs=[];fs=[]
    pts=[Vector((cx,cy,.025)),Vector((cx+.09*h,cy-.04*h,.34*h)),Vector((cx-.035*h,cy+.06*h,.68*h)),Vector((cx+.04*h,cy+.08*h,h))]
    for j in range(3):rod(pts[j],pts[j+1],h*.065*(1-.26*j),"wood",n=10)
    for j in range(5):
        a=j*2*pi/5;rod(pts[0]+Vector((0,0,.10)),(cx+.34*math.cos(a),cy+.3*math.sin(a),.018),h*.023,"wood",n=7)
    for j in range(11):
        a=j*2.399+rng.uniform(-.24,.24);z=h*(.32+j*.057);r=h*(.38-.024*j)
        start=Vector((cx+.04*h*math.sin(j),cy+.04*h*math.cos(j),z))
        tip=start+Vector((math.cos(a)*r,math.sin(a)*r,.11*h))
        rod(start,tip,.024*h*(1-j*.056),"wood",n=8)
        for q in range(8):
            at=start.lerp(tip,.38+q*.075);th=a+(-1)**q*rng.uniform(.5,1.22)
            end=at+Vector((math.cos(th)*h*.13,math.sin(th)*h*.13,h*.035));rod(at,end,h*.006,"wood",n=6)
            for k in range(17):
                pos=at.lerp(end,rng.uniform(.26,1.0));angle=th+rng.uniform(-1.7,1.7);length=h*rng.uniform(.065,.12)
                leaf(vs,fs,pos,(math.cos(angle)*length,math.sin(angle)*length,h*rng.uniform(.018,.07)),h*.008)
    for j in range(48):
        a=j*2.399;l=h*rng.uniform(.06,.13)
        leaf(vs,fs,pts[-1]-Vector((0,0,h*rng.uniform(0,.14))),(math.cos(a)*l,math.sin(a)*l,h*.035),h*.007)
    o=mesh("layered pine needle fans",vs,fs,"pine_dark",True);o.data.materials.append(M["pine_light"])
    for i in range(0,len(o.data.polygons),4):
        shade=1 if rng.random()<.24 else 0
        for f in o.data.polygons[i:i+4]:f.material_index=shade
# Existing rockery author calls this original revised pine helper.
g["pine"]=needles
def bamboo_leaves(x,y,z,h,rng):
    vs=[];fs=[]
    for j in range(7):
        a=j*2.399+rng.uniform(-.2,.2);start=Vector((x,y,z));end=start+Vector((math.cos(a)*.31,math.sin(a)*.31,.085))
        rod(start,end,.009,"leaf",n=6)
        for k in range(7):
            p=start.lerp(end,(k+1)/8);th=a+(-1)**k*rng.uniform(.45,1.2);l=rng.uniform(.19,.34)
            leaf(vs,fs,p,(math.cos(th)*l,math.sin(th)*l,rng.uniform(-.095,.035)),l*.095)
    mesh("folded bamboo leaves",vs,fs,"leaf",True)

def rock(x,y,h,r,rng):
    n=13
    vs=[];radius=[rng.uniform(.74,1.25) for _ in range(n)];angle=rng.uniform(0,pi)
    for k in range(7):
        f=k/6
        for j in range(n):
            a=j*2*pi/n+angle+0.045*k
            rr=r*[1,.97,.85,.87,.65,.59,.37][k]*radius[j]*rng.uniform(.89,1.10)
            vs.append((x+rr*math.cos(a)+.20*h*f,y+rr*.8*math.sin(a),max(.01,h*f+rng.uniform(-.07,.07)*h)))
    faces=[tuple(reversed(range(n)))]+[(k*n+j,k*n+(j+1)%n,(k+1)*n+(j+1)%n,(k+1)*n+j) for k in range(6) for j in range(n)]+[tuple(range(6*n,7*n))]
    o=mesh("layered weathered rock",vs,faces,"rock")
    b=o.modifiers.new("weathered arris","BEVEL"); b.width=.025; b.segments=2
    for i in range(9):
        a=rng.uniform(0,2*pi);rr=r*rng.uniform(.45,.90);q=r*rng.uniform(.10,.24)
        ellipsoids("moss fringe",[(x+rr*math.cos(a),y+rr*.78*math.sin(a),.035,q,q*.73,q*.18)],"moss",9,5)
def blades(cx,cy,height,count,rng,reed=False):
    vs=[];fs=[]
    for j in range(count):
        a=rng.uniform(0,2*pi); rr=rng.uniform(0,.43); x=cx+rr*math.cos(a); y=cy+rr*math.sin(a)
        h=height*rng.uniform(.48,1.13); w=rng.uniform(.035,.085)*(1 if reed else 1.55)
        d=Vector((math.cos(a),math.sin(a),0)); side=Vector((-d.y,d.x,0))
        p=Vector((x,y,.025)); k=len(vs)
        vs.extend([tuple(p-side*w*.25),tuple(p+side*w*.25),tuple(p+d*h*.22+Vector((0,0,h*.54))+side*w),tuple(p+d*h*.62+Vector((0,0,h))),tuple(p+d*h*.22+Vector((0,0,h*.54))-side*w)])
        fs.extend([(k,k+1,k+2,k+4),(k+4,k+2,k+3)])
        if reed and j%4==0:
            end=p+Vector((0,0,h*1.24)); rod(p,end,.013,"reed_stem",n=6)
            ellipsoids("reed seed head",[(end.x,end.y,end.z,.037,.037,.11)],"reed_stem",8,5)
    o=mesh("individual foliage blades",vs,fs,"leaf",True); mod=o.modifiers.new("leaf thickness","SOLIDIFY");mod.thickness=.006
def ripple(cx,cy,rx,ry,start,span,width,z,material):
    vs=[];fs=[];n=24
    for i in range(n+1):
        a=start+span*i/n
        for s in (-1,1):
            vs.append((cx+(rx+s*width)*math.cos(a),cy+(ry+s*width*.65)*math.sin(a),z))
        if i:fs.append((2*i-2,2*i-1,2*i+1,2*i))
    mesh("broken surface ripple",vs,fs,material,True)
def water_materials():
    mat("deep_water",(.025,.12,.105),.27,0,.28)
    mat("shallows",(.075,.22,.155),.35,0,.28)
    mat("silt",(.145,.155,.087),.84,0,.26)
    mat("ripple",(.19,.39,.31),.32,0,.15)
    mat("water_body",(.055,.23,.24),.29,0,.29)
    mat("water_glint",(.23,.44,.43),.30,0,.18)
    mat("soft_foam",(.49,.60,.54),.48,0,.16)
    # Static water preview only; subtle anisotropic micro-normal and no fake flow animation.
    for key in ("deep_water","shallows","water_body","water_glint"):
        m=M[key];n=m.node_tree.nodes;l=m.node_tree.links;p=n.get("Principled BSDF")
        noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=16
        noise.inputs["Detail"].default_value=3
        coord=n.new("ShaderNodeTexCoord");mapping=n.new("ShaderNodeVectorMath");mapping.operation="MULTIPLY"
        mapping.inputs[1].default_value=(2.4,2.4,.35) if key.startswith("water_") else (1.0,2.8,1.0)
        l.new(coord.outputs["Generated"],mapping.inputs[0]);l.new(mapping.outputs["Vector"],noise.inputs["Vector"])
        bump=n.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.14;bump.inputs["Distance"].default_value=.025
        l.new(noise.outputs["Fac"],bump.inputs["Height"]);l.new(bump.outputs["Normal"],p.inputs["Normal"])
def natural_pond(rng):
    # Irregular bank, water depth bands, clustered shore stones instead of a decorative ring.
    water_materials();n=90
    edge=[]
    for i in range(n):
        a=2*pi*i/n;r=1+.12*math.cos(3*a+.3)+.085*math.sin(5*a)+.045*math.cos(9*a)
        edge.append((2.65*r*math.cos(a),1.76*r*math.sin(a)))
    vs=[(0,0,.031)]
    radii=[.63,.83,.96,1.0,1.06]
    for k,r in enumerate(radii):
        for x,y in edge:vs.append((r*x,r*y,.031 if k<4 else .009))
    fs=[(0,i+1,(i+1)%n+1) for i in range(n)]
    for k in range(4):
        for i in range(n):
            a=1+k*n+i;b=1+k*n+(i+1)%n
            fs.append((a,b,b+n,a+n))
    o=mesh("continuous irregular wetland surface",vs,fs,"deep_water",True)
    o.data.materials.append(M["shallows"]);o.data.materials.append(M["silt"])
    for f in o.data.polygons:
        if f.index>=4*n:f.material_index=2
        elif f.index>=2*n:f.material_index=1
    for start,num in [(5,4),(28,3),(55,5),(75,3)]:
        for j in range(num):
            idx=(start+j*2)%n;x,y=edge[idx];q=rng.uniform(.13,.31)
            ellipsoids("scattered angular shoreline stones",[(x*.99,y*.99,.055,q,q*rng.uniform(.57,.87),q*.50)],"rock",9,6)
            if j%2==0:
                ellipsoids("wet bank moss",[(x*1.015,y*1.015,.04,q*.78,q*.51,.045)],"moss",10,6)
    for j in range(16):
        x0,y0=((-1.10,.18) if j<8 else (1.08,-.49))
        x=x0+rng.uniform(-.58,.58);y=y0+rng.uniform(-.39,.39);r=rng.uniform(.12,.26)
        vv=[(x,y,.052)]+[(x+r*math.cos(2*pi*k/28),y+r*.89*math.sin(2*pi*k/28),.055+.006*math.sin(k*.8)) for k in range(1,27)]
        mesh("asymmetric notched lotus leaf",vv,[(0,k,k+1) for k in range(1,len(vv)-1)],"leaf",True)
        if j in (2,8,12):
            petals=[]
            for k in range(10):
                a=k*2*pi/10;petals.append((x+.065*math.cos(a),y+.065*math.sin(a),.10,.060,.034,.043))
            ellipsoids("lotus flower petals",petals,"lotus",10,6);g["sphere"]("lotus center",(x,y,.14),.034,"paper")
    for x,y in [(-2.12,.53),(1.93,.66),(1.38,-1.13)]:
        blades(x,y,.53,10,rng,True)
    for j in range(10):
        x=rng.uniform(-1.5,1.5);y=rng.uniform(-.75,.75);r=rng.uniform(.13,.42)
        ripple(x,y,r,r*.55,rng.uniform(0,pi),rng.uniform(.70,2.25),.006,.036,"ripple")
def natural_falls(rng):
    water_materials()
    # The crest connects to its actual rock lip; continuous body with integrated glints.
    for x,y,h,r in [(-.78,.15,1.83,.64),(.72,.29,2.08,.68),(.08,.75,1.78,.72),(-.58,-.47,.44,.46),(.63,-.49,.49,.42)]:
        rock(x,y,h,r,rng)
    cube("water source rock lip",(0,.30,1.68),(.61,.53,.18),"rock",.065)
    rows=40;cols=18;vs=[];fs=[]
    def wp(t,u):
        w=.52+.21*t+.05*math.sin(t*pi)
        x=u*w*.5+.031*math.sin(t*5.7)
        y=.22-.97*t*t-.10*t+.024*math.cos(u*14+t*11)*math.sin(pi*t)
        z=1.78*(1-t)+.045+.014*math.sin(u*10+t*16)
        return (x,y,z)
    for j in range(rows+1):
        for i in range(cols+1):vs.append(wp(j/rows,2*i/cols-1))
    for j in range(rows):
        for i in range(cols):
            k=j*(cols+1)+i;fs.append((k,k+1,k+cols+2,k+cols+1))
    obj=mesh("continuous waterfall body",vs,fs,"water_body",True)
    # Water body remains connected; glints are discontinuous narrow surface features, not strings.
    for j in range(17):
        u=rng.uniform(-.94,.94);t0=rng.uniform(.04,.86);t1=min(.98,t0+rng.uniform(.08,.24));w=rng.uniform(.012,.037)
        vv=[];ff=[]
        for k in range(9):
            t=t0+(t1-t0)*k/8
            for s in (-1,1):
                x,y,z=wp(t,max(-1,min(1,u+s*w)));vv.append((x,y-.007,z+.002))
            if k:ff.append((2*k-2,2*k-1,2*k+1,2*k))
        mesh("intermittent flow highlight",vv,ff,"water_glint",True)
    v=[(0,-.99,.027)]
    for k in range(64):
        a=2*pi*k/64;r=1+.09*math.cos(3*a)+.06*math.sin(5*a)
        v.append((.80*r*math.cos(a),-.99+.48*r*math.sin(a),.029))
    mesh("connected plunge pool",v,[(0,k+1,(k+1)%64+1) for k in range(64)],"shallows",True)
    for j in range(26):
        x=rng.uniform(-.43,.43);y=rng.uniform(-.99,-.70);q=rng.uniform(.022,.075)
        ellipsoids("scattered foam",[(x,y,.042,q,q*.63,q*.11)],"soft_foam",8,5)
    for r in (.18,.31,.48,.66):
        ripple(0,-.99,r,r*.52,rng.uniform(.7,1.5),rng.uniform(2.5,4.4),.009,.034,"ripple")
def build(kind,rng):
    if kind in ("bamboo_court","cloud_rockery"):
        g["build_world"](kind)
        return
    g["palette"]("jade" if realm!=2 else "slate");g["landscape_mats"]()
    mat("leaf",[(.11,.29,.075),(.10,.20,.11),(.14,.27,.095)][realm-1],.85,0,.2)
    mat("reed_stem",(.39,.28,.095),.77,0,.16)
    mat("wet_rock",(.13,.18,.18),.48,0,.26)
    mat("water_fall",(.24,.61,.65),.3,0,.12)
    if kind=="moon_lotus_pond":
        natural_pond(rng)
    elif kind=="falls":
        natural_falls(rng)
    elif kind in ("rock","cliff"):
        for x,y,h,r in [(-.80,.15,1.3,.65),(.13,.38,2.15 if kind!="rock" else 1.0,.84),(.93,.2,1.5,.64),(-.30,-.52,.45,.48)]:
            rock(x,y,h,r,rng)
    elif kind in ("fern","reeds"):
        for x,y in [(-.45,.1),(.38,.24),(0,-.44)]:
            blades(x,y,1.35 if kind=="reeds" else .66,30,rng,kind=="reeds")
    elif kind=="bamboo":
        for j in range(13):
            x=rng.uniform(-1,1); y=rng.uniform(-.6,.6); h=rng.uniform(1.8,3.6)
            for k in range(9):
                a=(x+.12*k/9,y,h*k/9);b=(x+.12*(k+1)/9,y,h*(k+1)/9)
                rod(a,b,.048,"moss",n=9)
                rod(b,(b[0],b[1],b[2]+.018),.061,"leaf",n=9)
            for z in (.58,.78,.94):
                bamboo_leaves(x+.1,y,h*z,h,rng)
    elif kind=="pine":
        needles(0,0,3.5,208);needles(-.9,.45,2.1,209)
        rock(.78,-.3,.42,.43,rng)
    elif kind in ("stela","gate"):
        for x in ([-.83,.83] if kind=="gate" else [0]):
            cube("weathered foundation",(x,0,.12),(.82,.64,.24),"rock",.06)
            cube("stone monument",(x,0,.96),(.48,.36,1.49),"stone",.10)
            cube("beveled cap",(x,0,1.76),(.64,.49,.17),"rock",.06)
            for j in range(4):
                cube("inset weathered incision",(x,-.184,.64+j*.20),(.16,.014,.026),"ink",.004)
        if kind=="gate":
            beam=cube("fallen lintel",(.1,0,.36),(1.65,.34,.32),"stone",.08);beam.rotation_euler.z=.32
        for x,y in [(-.6,-.37),(.6,.36)]:rock(x,y,.30,.30,rng)
    elif kind in ("trail","steps"):
        for j in range(6):
            x=rng.uniform(-.10,.10); y=(j-2.5)*.52;z=.08+j*.075 if kind=="steps" else .07
            o=cube("individual laid step",(x,y,z),(.88,.49,.13),"stone" if kind=="steps" else "wood_light",.065)
            o.rotation_euler.z=rng.uniform(-.055,.055)
    elif kind=="log":
        rod((-1.15,-.2,.28),(1.05,.32,.40),.22,"wood",n=16)
        for j in range(4):
            x=-.85+j*.48; rod((x,.03,.35),(x+.17,.37,.63),.06,"wood",n=8)
        ellipsoids("moss along fallen timber",[(0,.08,.52,.82,.16,.07)],"moss",12,6)
        blades(-.72,.37,.45,18,rng)
    else: raise ValueError(kind)
# Scoped reuse requires exact CI02 source manifests and verifies every retained payload.
only=set(args[2].split(",")) if len(args)>2 else set()
records=[]
if only:
    assert only.issubset({name for name,_ in families[realm]})
    old=json.loads((out/"raw.json").read_text())
    for r in old:
        assert hashlib.sha256((out/r["raw"]).read_bytes()).hexdigest()==r["sha256"]
        assert hashlib.sha256((out/r["blend"]).read_bytes()).hexdigest()==r["blend_sha256"]
        if r["family"].split("_",1)[1] not in only:records.append(r)
order={f"r{realm:02d}_{name}":i for i,(name,_) in enumerate(families[realm])}
for index,(name,kind) in enumerate(families[realm]):
    if only and name not in only:continue
    bpy.ops.wm.read_factory_settings(use_empty=True); M.clear()
    bpy.context.preferences.filepaths.save_version=0
    build(kind,random.Random(1000*realm+index))
    finish_materials()
    objects=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    assert len(objects)>0
    g["sanitize_render_geometry"](objects)
    lo,hi=g["bounds"](objects)
    root=bpy.data.objects.new("Original environment root",None);bpy.context.scene.collection.objects.link(root)
    for o in objects:
        w=o.matrix_world.copy();o.parent=root;o.matrix_world=w
    extent=hi-lo
    n=max(512,math.ceil((max((extent.x+extent.y)*50,(extent.x+extent.y)*26+extent.z*g["PPU"]*math.cos(g["EL"]))+170)/128)*128)
    assert n<=1536,(name,n)
    scene,cam=g["scene_setup"](lo,hi,n)
    scene.cycles.samples=36;scene.cycles.adaptive_threshold=.035
    for light in bpy.data.lights:light.energy*=.76
    scene.world.node_tree.nodes.get("Background").inputs["Strength"].default_value=.52
    scene.render.threads_mode="FIXED";scene.render.threads=2
    scene.cycles.use_denoising=False
    anchor=g["screen"](scene,cam,(0,0,0),n)
    prefix=f"r{realm:02d}_{name}"
    blend=out/(prefix+".blend")
    bpy.ops.wm.save_as_mainfile(filepath=str(blend))
    # Four real rotations only for asymmetric structural landmarks; organic modules use one authored view.
    turns=range(4) if kind in ("stela","gate","steps","trail") else range(1)
    for r in turns:
        root.matrix_world=Matrix.Rotation(-r*pi/2,4,"Z");bpy.context.view_layer.update()
        path=out/(prefix+f"_r{r}.png");scene.render.filepath=str(path)
        bpy.ops.render.render(write_still=True)
        records.append(dict(id=prefix+f"_r{r}",family=prefix,realm=realm,rotation=r,raw=path.name,
          blend=blend.name,anchor=anchor,mesh_objects=len(objects),source_kind=kind,
          layer="ground_detail" if kind in ("trail","steps") else "depth_object",
          sha256=hashlib.sha256(path.read_bytes()).hexdigest(),blend_sha256=hashlib.sha256(blend.read_bytes()).hexdigest()))
    records.sort(key=lambda r:(order[r["family"]],r["rotation"]))
    (out/"raw.json").write_text(json.dumps(records,indent=2))
    print("UWL_RENDERED",prefix,flush=True)

assert len({r["family"] for r in records})==6
