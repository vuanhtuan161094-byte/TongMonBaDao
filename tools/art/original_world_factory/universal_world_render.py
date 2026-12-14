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
def rock(x,y,h,r,rng):
    n=10
    vs=[]
    for k in range(5):
        f=k/4
        for j in range(n):
            a=j*2*pi/n+0.08*k
            rr=r*(1-.6*f)*rng.uniform(.78,1.19)
            vs.append((x+rr*math.cos(a)+.20*h*f,y+rr*.8*math.sin(a),max(.01,h*f+rng.uniform(-.07,.07)*h)))
    faces=[tuple(reversed(range(n)))]+[(k*n+j,k*n+(j+1)%n,(k+1)*n+(j+1)%n,(k+1)*n+j) for k in range(4) for j in range(n)]+[tuple(range(4*n,5*n))]
    o=mesh("layered weathered rock",vs,faces,"rock")
    b=o.modifiers.new("weathered arris","BEVEL"); b.width=.025; b.segments=2
    ellipsoids("moss at foot",[(x-r*.42,y-r*.37,.08,r*.55,r*.35,.09)],"moss",10,6)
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
            vs=[];fs=[]
            for j in range(12):
                z=1.95-j*.16; y=-.11-.42*(j/11)**2
                vs.extend([(-.24,y,z),(.19,y-.025,z)])
                if j: fs.append((2*j-2,2*j-1,2*j+1,2*j))
            mesh("water curtain geometry",vs,fs,"water_fall",True)
            ellipsoids("foam and wet stones",[(0,-.62,.075,.48,.22,.065)],"water_fall",12,6)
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
                blades(x+.1,y,h*.16,7,rng)
                # explicit high foliage, never separate flat cutout
                ellipsoids("bamboo leaf cluster",[(x+.15,y,h*z,.22,.12,.09),(x-.2,y+.12,h*z-.14,.19,.12,.08)],"leaf",10,5)
    elif kind=="pine":
        g["pine"](0,0,3.5,208);g["pine"](-.9,.45,2.1,209)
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
    scene.cycles.samples=20;scene.cycles.adaptive_threshold=.045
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
          sha256=hashlib.sha256(path.read_bytes()).hexdigest()))
    (out/"raw.json").write_text(json.dumps(records,indent=2))
    print("UWL_RENDERED",prefix,flush=True)
