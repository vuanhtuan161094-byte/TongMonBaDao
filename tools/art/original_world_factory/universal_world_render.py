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
def build(kind,rng):
    if kind in ("bamboo_court","cloud_rockery","moon_lotus_pond"):
        g["build_world"](kind)
        return
    g["palette"]("jade" if realm!=2 else "slate");g["landscape_mats"]()
    mat("leaf",[(.11,.29,.075),(.10,.20,.11),(.14,.27,.095)][realm-1],.85,0,.2)
    mat("reed_stem",(.39,.28,.095),.77,0,.16)
    mat("wet_rock",(.13,.18,.18),.48,0,.26)
    mat("water_fall",(.24,.61,.65),.3,0,.12)
    if kind in ("rock","cliff","falls"):
        for x,y,h,r in [(-.80,.15,1.3,.65),(.13,.38,2.15 if kind!="rock" else 1.0,.84),(.93,.2,1.5,.64),(-.30,-.52,.45,.48)]:
            rock(x,y,h,r,rng)
        if kind=="falls":
            mat("foam",(.43,.60,.55),.46,0,.18)
            for i in range(9):
                vs=[];fs=[];x=-.28+i*.06;w=rng.uniform(.036,.075)
                for j in range(18):
                    t=j/17;z=1.92*(1-t)+.03;y=-.16-.48*t*t;shift=.028*math.sin(11*t+i)
                    vs.extend([(x+shift-w*.5,y,z),(x+shift+w*.5,y-.014,z)])
                    if j:fs.append((2*j-2,2*j-1,2*j+1,2*j))
                mesh("individual broken water strands",vs,fs,"foam" if i%4==0 else "water_fall",True)
            vv=[(0,-.78,.027)]+[(.64*math.cos(2*pi*k/40),-.78+.36*math.sin(2*pi*k/40),.029) for k in range(40)]
            mesh("shallow splash pool",vv,[(0,k+1,(k+1)%40+1) for k in range(40)],"water")
            for i in range(23):
                x=rng.uniform(-.38,.38);y=rng.uniform(-.89,-.62);q=rng.uniform(.025,.065)
                ellipsoids("foam specks",[(x,y,.048,q,q*.7,q*.18)],"foam",8,5)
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
records=[]
for index,(name,kind) in enumerate(families[realm]):
    bpy.ops.wm.read_factory_settings(use_empty=True); M.clear()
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
    (out/"raw.json").write_text(json.dumps(records,indent=2))
    print("UWL_RENDERED",prefix,flush=True)
