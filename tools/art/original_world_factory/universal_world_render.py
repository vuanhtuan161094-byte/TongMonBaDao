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

# Premium source rebuild: all original UWL IDs, identical native projection and raster consumer.
# The source is editable 3D geometry. No imported meshes, texture sheets, Source A or map placement.
TAU=2*pi
sin,cos=math.sin,math.cos
def ramp_material(name,colors,scale,stretch=(1,1,1),rough=.83,bump=.12,moss=False):
    m=mat(name,colors[1],rough)
    n=m.node_tree.nodes;l=m.node_tree.links;p=n.get("Principled BSDF")
    p.inputs["Metallic"].default_value=0
    if p.inputs.get("Specular IOR Level"):p.inputs["Specular IOR Level"].default_value=.24
    tex=n.new("ShaderNodeTexCoord")
    mul=n.new("ShaderNodeVectorMath");mul.operation="MULTIPLY";mul.inputs[1].default_value=stretch
    l.new(tex.outputs["Object"],mul.inputs[0])
    noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=scale;noise.inputs["Detail"].default_value=4;noise.inputs["Roughness"].default_value=.72
    l.new(mul.outputs["Vector"],noise.inputs["Vector"])
    ramp=n.new("ShaderNodeValToRGB");e=ramp.color_ramp.elements
    e[0].position=.19;e[0].color=(*colors[0],1);e[1].position=.81;e[1].color=(*colors[2],1)
    e.new(.49).color=(*colors[1],1);l.new(noise.outputs["Fac"],ramp.inputs["Fac"])
    color=ramp.outputs["Color"]
    if moss:
        # Coherent upward-facing lichen, mixed with the stone strata rather than pasted spheres.
        normal=n.new("ShaderNodeNewGeometry");dot=n.new("ShaderNodeVectorMath");dot.operation="DOT_PRODUCT";dot.inputs[1].default_value=(0,0,1)
        l.new(normal.outputs["Normal"],dot.inputs[0])
        mul2=n.new("ShaderNodeMath");mul2.operation="MULTIPLY";l.new(dot.outputs["Value"],mul2.inputs[0]);l.new(noise.outputs["Fac"],mul2.inputs[1])
        mask=n.new("ShaderNodeValToRGB");mask.color_ramp.elements[0].position=.31;mask.color_ramp.elements[0].color=(0,0,0,1);mask.color_ramp.elements[1].position=.66;mask.color_ramp.elements[1].color=(.80,.80,.80,1)
        l.new(mul2.outputs[0],mask.inputs["Fac"])
        mix=n.new("ShaderNodeMixRGB");mix.blend_type="MIX";mix.inputs[2].default_value=((.12,.19,.038) if realm==1 else (.075,.13,.055) if realm==2 else (.065,.14,.08))+(1,)
        l.new(mask.outputs["Color"],mix.inputs[0]);l.new(color,mix.inputs[1]);color=mix.outputs[0]
    l.new(color,p.inputs["Base Color"])
    fine=n.new("ShaderNodeTexNoise");fine.inputs["Scale"].default_value=39;fine.inputs["Detail"].default_value=3
    l.new(mul.outputs["Vector"],fine.inputs["Vector"])
    bn=n.new("ShaderNodeBump");bn.inputs["Strength"].default_value=bump;bn.inputs["Distance"].default_value=.055
    l.new(fine.outputs["Fac"],bn.inputs["Height"]);l.new(bn.outputs["Normal"],p.inputs["Normal"])
    return m
def palette():
    g["palette"]("jade" if realm!=2 else "slate")
    stone=[((.055,.079,.060),(.16,.21,.145),(.32,.35,.23)),((.060,.086,.099),(.145,.198,.207),(.31,.36,.34)),((.025,.052,.049),(.083,.135,.121),(.21,.28,.23))][realm-1]
    ramp_material("slate",stone,3.2,(1.2,1.2,4.6),.86,.28,True)
    ramp_material("stonework",((.065,.076,.060),(.22,.25,.19),(.40,.41,.31)),3.8,(1,1,2.4),.85,.21,True)
    ramp_material("stone_break",(stone[0],tuple(v*.70 for v in stone[1]),stone[1]),5,(1,1,3.5),.92,.24)
    ramp_material("bark",((.035,.022,.013),(.10,.061,.029),(.25,.15,.067)),4.0,(6,6,.48),.91,.25)
    ramp_material("timber",((.060,.037,.016),(.20,.12,.049),(.37,.23,.090)),4.0,(9,.40,5),.84,.20)
    ramp_material("wood_end",((.09,.047,.019),(.29,.17,.067),(.46,.30,.13)),8,(1,1,1),.84,.16)
    ramp_material("culm",((.024,.080,.034),(.10,.235,.063),(.28,.37,.10)),3.4,(4,4,.38),.63,.07)
    mat("node",(.17,.28,.080),.75)
    for k,col in enumerate([(.025,.105,.047),(.054,.205,.085),(.11,.31,.11),(.21,.37,.105)] if realm!=2 else [(.022,.075,.045),(.045,.145,.082),(.091,.23,.14),(.19,.31,.16)]):
        ramp_material("leaf"+str(k),(tuple(c*.64 for c in col),col,tuple(c*1.28 for c in col)),7,(1,1,1),.82,.06)
    mat("moss_dark",(.055,.115,.028),.94);mat("moss_light",(.16,.25,.052),.92)
    mat("seed",(.31,.185,.062),.92);mat("dry",(.26,.19,.068),.87);mat("leaf_litter",(.30,.17,.052),.92)
    mat("crevice",(.038,.049,.034),.94);mat("relief",(.29,.30,.20),.86,0,.22)
    mat("bronze_pat",(.24,.19,.07),.64,.23,.23)
    mat("petal",(.63,.24,.29),.68,0,.10);mat("petal_light",(.89,.60,.54),.73,0,.10)
    mat("heart",(.47,.40,.095),.8);mat("fungus",(.41,.25,.13),.81,0,.15)
    mat("wet_silt",(.105,.116,.065),.87,0,.22);mat("foam",(.61,.71,.63),.52,0,.10)
    mat("glint",(.22,.46,.37),.43,0,.13)
class Batch:
    # Consolidated editable meshes: bounded authoring object count with material variation per blade.
    def __init__(self):
        self.v=[];self.f=[];self.m=[]
    def append(self,v,f,k):
        o=len(self.v);self.v.extend(tuple(x) for x in v);self.f.extend(tuple(o+i for i in q) for q in f);self.m.extend([k]*len(f))
    def tube(self,pts,rs,matname,n=8):
        pts=[Vector(p) for p in pts];v=[];f=[]
        for i,p in enumerate(pts):
            tangent=pts[min(i+1,len(pts)-1)]-pts[max(0,i-1)]
            if tangent.length<1e-7:return
            tangent.normalize();u=tangent.cross(Vector((0,0,1)))
            if u.length<.0001:u=tangent.cross(Vector((0,1,0)))
            u.normalize();w=tangent.cross(u)
            for j in range(n):v.append(p+rs[i]*(cos(j*TAU/n)*u+sin(j*TAU/n)*w))
        f.append(tuple(reversed(range(n))))
        for i in range(len(pts)-1):
            for j in range(n):
                a=i*n+j;b=i*n+(j+1)%n;f.append((a,b,b+n,a+n))
        f.append(tuple(range((len(pts)-1)*n,len(pts)*n)));self.append(v,f,matname)
    def blade(self,p,vec,width,k,droop=0.0):
        p=Vector(p);v=Vector(vec)
        if v.length<.0001:return
        d=v.normalized();side=d.cross(Vector((0,0,1)))
        if side.length<.001:side=d.cross(Vector((0,1,0)))
        side.normalize();mid=p+v*.43;tip=p+v+Vector((0,0,-droop))
        self.append([p,mid+side*width,mid+Vector((0,0,width*.25)),mid-side*width,tip],
                    [(0,1,2),(0,2,3),(1,4,2),(2,4,3)],k)
    def finish(self,name,smooth=True):
        if not self.f:return None
        keys=list(dict.fromkeys(self.m));o=mesh(name,self.v,self.f,keys[0],smooth)
        for k in keys[1:]:o.data.materials.append(M[k])
        ids={k:i for i,k in enumerate(keys)}
        for i,p in enumerate(o.data.polygons):p.material_index=ids[self.m[i]]
        return o
def rock(x,y,h,r,rng,elong=1.0,tilt=0.0):
    # Irregular weathered sedimentary ribs, not decimated spheres.
    n=16;levels=[0,.075,.23,.32,.47,.55,.72,.83,1.]
    taper=[.91,1,.96,.82,.87,.74,.67,.56,.30]
    yaw=rng.uniform(0,TAU);rr=[rng.uniform(.72,1.24) for _ in range(n)]
    vs=[]
    for k,f in enumerate(levels):
        for j in range(n):
            a=yaw+TAU*j/n+.035*k
            rad=r*taper[k]*rr[j]*rng.uniform(.90,1.10)
            vs.append((x+cos(a)*rad+tilt*f,y+sin(a)*rad*elong+.08*h*f,
                       max(.003,h*(f+rng.uniform(-.018,.018)))))
    faces=[tuple(reversed(range(n)))]+[(k*n+j,k*n+(j+1)%n,(k+1)*n+(j+1)%n,(k+1)*n+j) for k in range(len(levels)-1) for j in range(n)]+[tuple(range((len(levels)-1)*n,len(levels)*n))]
    o=mesh("sculpted sedimentary rock",vs,faces,"slate")
    o.data.materials.append(M["stone_break"])
    for f in o.data.polygons:
        if f.index and (f.index-1)//n in (2,4) and rng.random()<.28:f.material_index=1
    b=o.modifiers.new("Eroded soft fracture edges","BEVEL");b.width=min(.036,r*.065);b.segments=2
    # Small moss fringe follows the rock base, with visual gaps.
    moss=[]
    for j in range(12):
        a=rng.uniform(0,TAU);q=r*rng.uniform(.07,.20);d=r*rng.uniform(.65,.95)
        moss.append((x+d*cos(a),y+d*elong*sin(a),.03,q,q*.60,q*.18))
    ellipsoids("broken ground moss",moss,"moss_dark",8,5)
    return o
def bamboo(cx,cy,count,height,rng,linear=False):
    stems=Batch();twigs=Batch();leaves=Batch()
    for i in range(count):
        a=rng.uniform(0,TAU);r=rng.uniform(.08,.64)
        x=cx+((i-(count-1)/2)*.14 if linear else r*cos(a));y=cy+r*sin(a)*(.36 if linear else .77)
        h=height*rng.uniform(.68,1.18);bend=Vector((rng.uniform(-.43,.43),rng.uniform(-.28,.28),0))
        pts=[Vector((x,y,h*j/13))+bend*(j/13)**1.8 for j in range(14)]
        radius=rng.uniform(.032,.056)
        stems.tube(pts,[radius*(1-.48*j/13) for j in range(14)],"culm",10)
        for j in range(1,13):
            p=pts[j];d=(pts[j+1]-pts[j]).normalized();r2=radius*(1-.48*j/13)
            stems.tube([p-d*.008,p+d*.008],[r2*1.17,r2*1.17],"node",10)
        for j in (6,8,10,11,12):
            a2=a+j*2.399+rng.uniform(-.25,.25);d=Vector((cos(a2),sin(a2),.10))
            p=pts[j];q=p+d*rng.uniform(.25,.38);end=q+d*rng.uniform(.19,.33)+Vector((0,0,-.07))
            twigs.tube([p,q,end],[.013,.008,.003],"culm",6)
            for k in range(10):
                at=p.lerp(end,(k+1)/11);th=a2+(-1)**k*rng.uniform(.40,1.18);l=rng.uniform(.20,.37)
                leaves.blade(at,(cos(th)*l,sin(th)*l,rng.uniform(-.08,.075)),l*.10,"leaf"+str(rng.choices(range(4),[.17,.47,.29,.07])[0]),.055)
    stems.finish("tapered bamboo culms and nodes");twigs.finish("bamboo branch fans");leaves.finish("layered individual lanceolate leaves")
def pine(cx,cy,h,rng):
    # Distinct mountain pine silhouette: crooked root, long asymmetrical shelf branches.
    wood=Batch();needles=Batch()
    pts=[Vector((cx,cy,.025)),Vector((cx+.12*h,cy-.06*h,.25*h)),Vector((cx+.035*h,cy+.08*h,.53*h)),Vector((cx-.09*h,cy+.10*h,.79*h)),Vector((cx+.01*h,cy+.12*h,h))]
    wood.tube(pts,[h*.075,h*.059,h*.038,h*.022,h*.007],"bark",12)
    for i in range(6):
        a=i*TAU/6+rng.uniform(-.2,.2);r=h*rng.uniform(.10,.17)
        wood.tube([pts[0]+Vector((0,0,.11)),(cx+r*.56*cos(a),cy+r*.56*sin(a),.085),(cx+r*cos(a),cy+r*sin(a),.018)],[h*.032,h*.018,.014],"bark",8)
    for j in range(10):
        f=.30+.064*j;angle=j*2.399+rng.uniform(-.35,.35);L=h*(.38-.022*j)*rng.uniform(.84,1.14)
        segment=min(3,int(f*4));c=pts[segment].lerp(pts[segment+1],f*4-segment)
        d=Vector((cos(angle),sin(angle),0))
        mid=c+d*L*.44+Vector((0,0,-.06*h));tip=c+d*L+Vector((0,0,.035*h))
        wood.tube([c,mid,tip],[.023*h*(1-j*.055),.012*h,.004*h],"bark",8)
        for k in range(9):
            at=mid.lerp(tip,k/8);th=angle+(-1)**k*rng.uniform(.55,1.24);s=h*rng.uniform(.11,.18)
            end=at+Vector((cos(th)*s,sin(th)*s,.045*h))
            wood.tube([at,end],[.006*h,.0018*h],"bark",6)
            for m in range(27):
                base=at.lerp(end,rng.uniform(.25,1.0));a=th+rng.uniform(-1.8,1.8);l=h*rng.uniform(.055,.105)
                needles.blade(base,(cos(a)*l,sin(a)*l,h*rng.uniform(.018,.06)),h*.0065,"leaf"+str(rng.choices(range(4),[.23,.42,.30,.05])[0]),h*.012)
    for j in range(85):
        a=j*2.399;l=h*rng.uniform(.045,.13)
        needles.blade(pts[-1]-Vector((0,0,h*rng.uniform(0,.13))),(l*cos(a),l*sin(a),h*.028),h*.0065,"leaf1")
    wood.finish("gnarled pine trunk roots and branches");needles.finish("dense layered pine needle fans")
def fern(cx,cy,h,rng,count=9):
    stem=Batch();leafs=Batch()
    for j in range(count):
        a=j*TAU/count+rng.uniform(-.28,.28);hh=h*rng.uniform(.72,1.2);d=Vector((cos(a),sin(a),0));p=Vector((cx,cy,.027))
        pts=[p+d*hh*.86*k/12+Vector((0,0,hh*.73*sin(pi*.78*k/12))) for k in range(13)]
        stem.tube(pts,[.013*(1-.82*k/12) for k in range(13)],"leaf2",5)
        for k in range(1,12):
            f=k/12;l=hh*.34*sin(pi*(.10+.86*f))
            for sign in (-1,1):
                b=a+sign*(.65+.42*(1-f))
                leafs.blade(pts[k],(cos(b)*l,sin(b)*l,.02*hh),max(.008,l*.20),"leaf"+str(rng.choices(range(4),[.13,.37,.41,.09])[0]),hh*.035)
    stem.finish("curved fern rachises");leafs.finish("pinnate fronds")
def reedbed(cx,cy,h,rng,count=26):
    stem=Batch();leaves=Batch();seeds=[]
    for i in range(count):
        a=rng.uniform(0,TAU);r=rng.uniform(.035,.52);x=cx+r*cos(a);y=cy+r*sin(a);height=h*rng.uniform(.55,1.15)
        lean=Vector((cos(a),sin(a),0))*height*.21
        pts=[Vector((x,y,height*j/8))+lean*(j/8)**2 for j in range(9)]
        stem.tube(pts,[.012*(1-.7*j/8) for j in range(9)],"leaf1",6)
        for j in (2,4,6):
            ang=a+(-1)**j*.72;l=height*rng.uniform(.33,.60)
            leaves.blade(pts[j],(cos(ang)*l,sin(ang)*l,.16*height),.035,"leaf"+str(i%3),.13*height)
        if i%4==0:
            p=pts[-1];seeds.append((p.x,p.y,p.z+.055,.028,.028,.105))
    stem.finish("curved reed stems");leaves.finish("arching long reeds")
    if seeds:ellipsoids("reed seed spikes",seeds,"seed",9,6)
def litter(cx,cy,r,rng,count=35):
    b=Batch()
    for i in range(count):
        a=rng.uniform(0,TAU);rad=r*math.sqrt(rng.random());x=cx+rad*cos(a);y=cy+rad*sin(a);th=rng.uniform(0,TAU);l=rng.uniform(.075,.18)
        b.blade((x,y,.018),(l*cos(th),l*sin(th),.009),l*.18,"leaf_litter" if i%3 else "dry")
    b.finish("scattered fallen leaves",False)
def slab(name,c,w,d,h,rng,material="stonework",angle=0.0):
    # Hand-shaped chamfered block with chipped edge profiles and actual thickness.
    shape=[(-.5,-.34),(-.35,-.5),(.34,-.5),(.5,-.34),(.5,.34),(.33,.5),(-.34,.5),(-.5,.33)]
    vs=[];x,y,z=c
    for layer,scale in [(0,.90),(.12,1),(.88,.98),(1,.85)]:
        for u,v in shape:
            a=w*u*scale+rng.uniform(-.022,.022)*w;b=d*v*scale+rng.uniform(-.022,.022)*d
            vs.append((x+a*cos(angle)-b*sin(angle),y+a*sin(angle)+b*cos(angle),z+h*layer+rng.uniform(-.02,.02)*h))
    n=8;fs=[tuple(reversed(range(n)))]+[(k*n+j,k*n+(j+1)%n,(k+1)*n+(j+1)%n,(k+1)*n+j) for k in range(3) for j in range(n)]+[tuple(range(3*n,4*n))]
    o=mesh(name,vs,fs,material);bevel=o.modifiers.new("worn bevel","BEVEL");bevel.width=min(.015,h*.10);bevel.segments=2
    return o
def monument(cx,cy,h,rng,broken=False):
    slab("buried foundation",(cx,cy,.015),.92,.70,.17,rng,"slate")
    slab("eroded lower plinth",(cx,cy,.17),.67,.50,.16,rng)
    slab("ancient carved monument",(cx,cy,.30),.51,.36,h,rng)
    if not broken:
        slab("ornamental cap",(cx,cy,.30+h),.69,.48,.15,rng)
        slab("weathered crown",(cx,cy,.45+h),.46,.39,.075,rng,"slate")
    # Original carved cloud geometry, not an invented inscription or text.
    y=cy-.18;z0=.42;z1=.30+h-.11
    batch=Batch()
    for x in (cx-.17,cx+.17):batch.tube([(x,y,z0),(x,y,z1)],[.012,.012],"crevice",6)
    for z in (z0,z1):batch.tube([(cx-.17,y,z),(cx+.17,y,z)],[.012,.012],"crevice",6)
    for row in range(3):
        z=.53+row*h*.22
        vv=[(cx+.105*cos(a),y-.010,z+.065*sin(a)) for a in [k*pi/9 for k in range(19)]]
        batch.tube(vv,[.014]*len(vv),"relief",6)
        batch.tube([(cx-.06,y-.012,z),(cx+.060,y-.012,z)],[.012,.012],"crevice",6)
    batch.finish("original weathered cloud relief")
    rock(cx-.47,cy-.27,.17,.27,rng,.75);fern(cx+.37,cy-.20,.23,rng,5)
def water_mat(name,colors,radial=False):
    # Opaque colored water bake. No transparent ray paths or mixed winding rings.
    m=mat(name,colors[1],.42)
    n=m.node_tree.nodes;l=m.node_tree.links;p=n.get("Principled BSDF")
    p.inputs["Metallic"].default_value=0
    if p.inputs.get("Specular IOR Level"):p.inputs["Specular IOR Level"].default_value=.18
    if p.inputs.get("Emission Color"):p.inputs["Emission Color"].default_value=(*colors[0],1)
    if p.inputs.get("Emission Strength"):p.inputs["Emission Strength"].default_value=.24
    tex=n.new("ShaderNodeTexCoord")
    r=n.new("ShaderNodeValToRGB")
    if radial:
        v=n.new("ShaderNodeVectorMath");v.operation="MULTIPLY";v.inputs[1].default_value=(1,1,0);l.new(tex.outputs["Generated"],v.inputs[0])
        d=n.new("ShaderNodeVectorMath");d.operation="DISTANCE";d.inputs[1].default_value=(.50,.50,0);l.new(v.outputs["Vector"],d.inputs[0]);l.new(d.outputs["Value"],r.inputs["Fac"])
        r.color_ramp.elements[0].position=.08;r.color_ramp.elements[1].position=.61;r.color_ramp.elements.new(.38).color=(*colors[1],1)
    else:
        v=n.new("ShaderNodeVectorMath");v.operation="MULTIPLY";v.inputs[1].default_value=(5,5,.35);l.new(tex.outputs["Object"],v.inputs[0])
        noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=8;noise.inputs["Detail"].default_value=3
        l.new(v.outputs["Vector"],noise.inputs["Vector"]);l.new(noise.outputs["Fac"],r.inputs["Fac"]);r.color_ramp.elements.new(.50).color=(*colors[1],1)
    r.color_ramp.elements[0].color=(*colors[0],1);r.color_ramp.elements[1].color=(*colors[2],1)
    # Baked illustration uses a bounded diffuse/emissive mix, not a mirror-like
    # reflection of the large studio lights. This retains painted depth colors
    # and readable flow without a white reflection ring or white curtain.
    diffuse=n.new("ShaderNodeBsdfDiffuse");diffuse.inputs["Roughness"].default_value=.65
    emission=n.new("ShaderNodeEmission");emission.inputs["Strength"].default_value=.75
    l.new(r.outputs["Color"],diffuse.inputs["Color"])
    l.new(r.outputs["Color"],emission.inputs["Color"])
    mix=n.new("ShaderNodeMixShader");mix.inputs[0].default_value=.38
    l.new(diffuse.outputs[0],mix.inputs[1]);l.new(emission.outputs[0],mix.inputs[2])
    l.new(mix.outputs[0],n.get("Material Output").inputs["Surface"])
    return m
def disk(name,c,rx,ry,material,rng,n=76,irregular=True):
    x,y,z=c;vs=[(x,y,z)];edge=[]
    for i in range(n):
        a=i*TAU/n;r=1+.10*cos(3*a+.7)+.065*sin(5*a)+.035*cos(9*a) if irregular else 1.
        edge.append((x+r*rx*cos(a),y+r*ry*sin(a),z))
    vs.extend(edge);o=mesh(name,vs,[(0,i+1,(i+1)%n+1) for i in range(n)],material,False)
    assert all(f.normal.z>.99 for f in o.data.polygons),(name,"non-upward water face")
    return edge
def ripple(cx,cy,rx,ry,start,span,w,z,k):
    vs=[];fs=[];n=24
    for i in range(n+1):
        a=start+span*i/n
        for s in (-1,1):vs.append((cx+(rx+s*w)*cos(a),cy+(ry+s*w*.62)*sin(a),z))
        if i:fs.append((2*i-2,2*i,2*i+1,2*i-1))
    mesh("thin broken surface glint",vs,fs,k,False)
def pond(rng):
    water_mat("pond_water",[(.018,.075,.068),(.043,.155,.125),(.115,.215,.135)],True)
    # Two separate non-coplanar surfaces: a single upward fan over a thin irregular wet bank.
    disk("underlying wet silt bank",(0,0,.014),2.65,1.75,"wet_silt",rng)
    edge=disk("continuous opaque pond surface",(0,0,.036),2.50,1.61,"pond_water",rng)
    for start,num in [(6,4),(28,3),(52,5),(69,2)]:
        for j in range(num):
            x,y,_=edge[(start+2*j)%len(edge)];q=rng.uniform(.11,.29)
            rock(x*.99,y*.99,q*.58,q,rng,.76)
    for x,y in [(-1.99,.45),(1.88,.73),(1.1,-1.23)]:reedbed(x,y,.57,rng,12)
    for j in range(13):
        x0,y0=((-1.13,.31) if j<7 else (.98,-.45));x=x0+rng.uniform(-.53,.53);y=y0+rng.uniform(-.36,.36);r=rng.uniform(.12,.27)
        # Fan has an open notch; no inverted ring faces.
        v=[(x,y,.058)]+[(x+r*cos(k*TAU/28),y+r*.91*sin(k*TAU/28),.061+.005*sin(k*.8)) for k in range(1,27)]
        mesh("individual lotus leaf",v,[(0,k,k+1) for k in range(1,len(v)-1)],"leaf2",True)
        if j in (1,7,11):
            b=Batch()
            for k in range(12):
                a=k*TAU/12;l=.105 if k%2 else .132
                b.blade((x+.022*cos(a),y+.022*sin(a),.092),(l*cos(a),l*sin(a),.065),.040,"petal" if k%2 else "petal_light")
            b.finish("layered lotus petals");g["sphere"]("lotus heart",(x,y,.126),.036,"heart")
    for i in range(11):
        x=rng.uniform(-1.6,1.6);y=rng.uniform(-.78,.78);r=rng.uniform(.12,.40)
        ripple(x,y,r,r*.55,rng.uniform(0,pi),rng.uniform(.8,2.1),.0045,.040,"glint")
def falls(rng):
    water_mat("flow",[(.025,.115,.13),(.075,.255,.285),(.24,.45,.46)])
    water_mat("plunge",[(.022,.09,.083),(.055,.19,.17),(.135,.25,.16)],True)
    # Break the symmetrical doorway shape: offset tiers and a broad curved cascade.
    for x,y,h,r,e in [(-.92,.34,1.62,.78,.82),(.50,.50,2.06,.79,.77),(-.32,.91,1.94,.64,.82),(.91,-.20,1.02,.54,.76),(-.62,-.48,.52,.48,.9)]:
        rock(x,y,h,r,rng,e,.15 if x>0 else -.16)
    slab("natural crest ledge",(-.14,.24,1.53),.85,.56,.17,rng,"slate",.14)
    rows,cols=42,20;vs=[];fs=[]
    def wp(t,u):
        w=.62+.35*t+.06*sin(pi*t)
        return (-.13+u*w*.5+.11*t+.025*sin(t*8),
                .11-.92*t*t-.19*t+.018*sin(u*13+t*17)*sin(pi*t),
                1.72*(1-t)+.055+.011*sin(u*10+t*18))
    for j in range(rows+1):
        for i in range(cols+1):vs.append(wp(j/rows,2*i/cols-1))
    for j in range(rows):
        for i in range(cols):
            k=j*(cols+1)+i;fs.append((k,k+cols+1,k+cols+2,k+1))
    o=mesh("continuous broad falling sheet",vs,fs,"flow",True)
    for j in range(16):
        u=rng.uniform(-.90,.90);t0=rng.uniform(.015,.85);t1=min(.99,t0+rng.uniform(.09,.25));w=rng.uniform(.008,.024)
        vv=[];ff=[]
        for k in range(11):
            t=t0+(t1-t0)*k/10
            for s in (-1,1):
                x,y,z=wp(t,max(-1,min(1,u+s*w)));vv.append((x,y-.008,z+.005))
            if k:ff.append((2*k-2,2*k,2*k+1,2*k-1))
        mesh("discontinuous highlights on falling sheet",vv,ff,"glint" if t0<.72 or j%3 else "foam",True)
    disk("wet rock basin",(0,-1.05,.024),1.0,.59,"wet_silt",rng)
    disk("continuous plunge water",(0,-1.05,.041),.89,.49,"plunge",rng)
    for r in (.19,.34,.49,.67):
        ripple(.03,-1.05,r,r*.53,rng.uniform(0,1.6),rng.uniform(2.0,4.1),.008,.048,"glint")
    blobs=[]
    for j in range(37):
        x=rng.uniform(-.42,.42);y=rng.uniform(-1.05,-.78);q=rng.uniform(.018,.059);blobs.append((x,y,.058,q,q*.69,q*.13))
    ellipsoids("fine foam on impact",blobs,"foam",8,5)
    fern(-.91,-.25,.37,rng,6);reedbed(.84,-.52,.46,rng,10)
def log(rng):
    b=Batch();p=[Vector((-1.25,-.22,.25)),Vector((-.49,-.04,.29)),Vector((.36,.16,.32)),Vector((1.18,.32,.41))]
    b.tube(p,[.24,.215,.18,.12],"bark",15)
    for j in range(5):
        a=p[j%3].lerp(p[j%3+1],.48);ang=j*2.399;end=a+Vector((.14,cos(ang)*.27,.18+abs(sin(ang))*.17))
        b.tube([a,end],[.081,.030],"bark",9)
    for j in range(15):
        a=j*TAU/15
        vv=[x+Vector((0,r*cos(a),r*sin(a))) for x,r in zip(p,[.23,.205,.172,.112])]
        b.tube(vv,[.009]*4,"crevice",5)
    b.finish("broken fallen tree trunk and longitudinal bark cracks")
    # Cut face with non-overlapping concentric ring strips, perpendicular to trunk.
    end=p[0];axis=(p[0]-p[1]).normalized();u=axis.cross(Vector((0,0,1))).normalized();v=axis.cross(u)
    for i in range(6):
        radius=.22*(1-i/6);next_r=.22*(1-(i+1)/6);vv=[];ff=[]
        for j in range(40):
            a=j*TAU/40;rad=radius*(1+.028*sin(5*a));r2=next_r*(1+.02*sin(5*a))
            for r in (rad,r2):vv.append(end+axis*.004+(cos(a)*u+sin(a)*v)*r)
        for j in range(40):ff.append((2*j,2*((j+1)%40),2*((j+1)%40)+1,2*j+1))
        mesh("tree age ring",vv,ff,"wood_end" if i%2==0 else "timber",False)
    moss=[]
    for j in range(17):
        t=rng.uniform(.09,.92);q=p[0].lerp(p[-1],t);moss.append((q.x,q.y-.025,q.z+.15,.12,.065,.037))
    ellipsoids("scattered bark moss",moss,"moss_light",8,5)
    for x,y in [(-.69,-.26),(-.52,-.31),(-.39,-.28)]:
        rod((x,y,.02),(x,y,.12),.018,"dry",n=7);ellipsoids("tiny shelf fungus",[(x,y,.13,.085,.057,.035)],"fungus",10,6)
    fern(-.69,.35,.38,rng,7)
def build(kind,rng):
    palette()
    if kind=="bamboo_court":
        bamboo(-.92,.26,9,3.0,rng);bamboo(.92,.55,8,3.25,rng);bamboo(-.60,-.67,5,2.25,rng)
        for i in range(4):slab("partly buried stepping stone",(.04,-1.20+.55*i,.009),.52,.41,.085,rng,"slate",rng.uniform(-.17,.17))
        fern(-1.03,-.45,.40,rng,7);litter(0,-.35,1.3,rng,43)
    elif kind=="bamboo":
        bamboo(0,.15,14,2.85,rng,True);fern(-.64,-.29,.28,rng,6);litter(0,-.21,.85,rng,26)
    elif kind=="rock":
        if realm==1:positions=[(-.67,.15,.75,.68,.79),(.17,.26,1.20,.87,.71),(.91,-.18,.42,.47,.80)]
        else:positions=[(-.76,.13,.60,.72,.92),(.16,.33,.98,.91,.84),(.90,-.12,.51,.53,.91)]
        for x,y,h,r,e in positions:rock(x,y,h,r,rng,e,.12)
        for x,y in [(-.85,-.40),(.55,-.35)]:fern(x,y,.28,rng,5)
        litter(0,-.28,.91,rng,19)
    elif kind=="fern":
        for x,y,h in [(-.48,.06,.58),(.39,.21,.72),(0,-.35,.48)]:fern(x,y,h,rng,11)
        litter(0,0,.71,rng,22)
        if realm==2:rock(.45,.47,.27,.32,rng,.73)
    elif kind=="pine":
        pine(.05,.06,3.55,rng);pine(-.91,.44,2.05,rng);rock(.75,-.24,.45,.47,rng,.80)
        fern(.37,-.53,.30,rng,6);litter(0,-.26,1.1,rng,32)
    elif kind=="cloud_rockery":
        for x,y,h,r,e in [(-1.05,.30,1.74,.67,.65),(-.23,.58,2.66,.76,.70),(.71,.28,1.83,.67,.62),(1.1,-.30,.77,.55,.83)]:
            rock(x,y,h,r,rng,e,.19 if x>0 else -.14)
        pine(-.83,.17,2.42,rng);pine(.93,.55,1.61,rng)
        fern(-.55,-.56,.34,rng,6)
    elif kind=="cliff":
        for x,y,h,r,e in [(-1.03,.25,1.58,.73,.67),(-.28,.43,2.46,.77,.76),(.52,.38,2.12,.69,.75),(1.14,-.02,1.35,.62,.78),(.20,-.47,.52,.58,.83)]:
            rock(x,y,h,r,rng,e,.13)
        rock(-.96,-.54,.38,.41,rng,.70);fern(-.31,-.53,.31,rng,6);litter(.14,-.51,.78,rng,18)
    elif kind=="stela":
        monument(0,0,1.29 if realm==1 else 1.10,rng,realm==3)
        litter(0,-.25,.72,rng,22)
        if realm==3:reedbed(.48,.10,.62,rng,10)
    elif kind=="gate":
        monument(-.81,0,1.47,rng);monument(.84,.05,1.04,rng,True)
        slab("fallen architrave",(.05,-.08,.13),1.45,.36,.28,rng,"stonework",.38)
        slab("broken arch fragment",(.61,.28,.09),.57,.36,.24,rng,"slate",-.44)
        fern(-.25,-.38,.28,rng,6);litter(.10,.05,1.06,rng,23)
    elif kind=="trail":
        for j in range(6):
            y=(j-2.5)*.49;x=rng.uniform(-.08,.08)
            slab("aged uneven timber board",(x,y,.025),.91,rng.uniform(.41,.46),.105,rng,"timber",rng.uniform(-.055,.055))
            for sign in (-1,1):
                ellipsoids("dark pegged joints",[(x+sign*.33,y,.132,.020,.020,.009)],"bronze_pat",8,5)
        litter(-.49,0,.41,rng,14);litter(.49,.45,.42,rng,11)
    elif kind=="steps":
        for j in range(6):
            y=(j-2.5)*.51;x=rng.uniform(-.06,.06);z=.02+.065*j
            slab("irregular worn mountain stair",(x,y,z),.96,rng.uniform(.43,.50),.14,rng,"stonework",rng.uniform(-.06,.06))
            if j%2==0:rock(x+.48,y,.14,.14,rng,.69)
        fern(-.48,-.86,.18,rng,4)
    elif kind=="moon_lotus_pond":pond(rng)
    elif kind=="reeds":
        reedbed(-.46,.13,1.10,rng,23);reedbed(.43,.25,1.31,rng,24);fern(.03,-.38,.31,rng,6)
        rock(.61,-.32,.18,.24,rng,.84)
    elif kind=="log":log(rng)
    elif kind=="falls":falls(rng)
    else:raise ValueError(kind)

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
    objects=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    assert len(objects)>0
    g["sanitize_render_geometry"](objects)
    for obj in objects:
        if obj.name.startswith("continuous opaque pond surface"):
            assert all(f.normal.z>.99 for f in obj.data.polygons),"pond surface winding changed during sanitization"
    lo,hi=g["bounds"](objects)
    root=bpy.data.objects.new("Original environment root",None);bpy.context.scene.collection.objects.link(root)
    for o in objects:
        w=o.matrix_world.copy();o.parent=root;o.matrix_world=w
    extent=hi-lo
    n=max(512,math.ceil((max((extent.x+extent.y)*50,(extent.x+extent.y)*26+extent.z*g["PPU"]*math.cos(g["EL"]))+170)/128)*128)
    assert n<=1536,(name,n)
    scene,cam=g["scene_setup"](lo,hi,n)
    scene.cycles.samples=52;scene.cycles.adaptive_threshold=.027
    for light in bpy.data.lights:
        light.energy*= {"Key":.94,"Fill":.45,"Rim":.78}.get(light.name,.75)
    scene.world.node_tree.nodes.get("Background").inputs["Strength"].default_value=.34
    scene.view_settings.exposure=-.16
    # Maintain the exact native projection; reject clipping in the existing packer.
    a=g["screen"](scene,cam,(1,0,0),n);b=g["screen"](scene,cam,(0,-1,0),n);p0=g["screen"](scene,cam,(0,0,0),n)
    assert all(abs((q[i]-p0[i])/2-t[i])<.015 for q,t in [(a,(25,13)),(b,(-25,13))] for i in range(2))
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
          sha256=hashlib.sha256(path.read_bytes()).hexdigest(),blend_sha256=hashlib.sha256(blend.read_bytes()).hexdigest(),art_revision="PREMIUM_R4_WATER_POLISH" if kind in ("moon_lotus_pond","falls") else "PREMIUM_R4"))
    records.sort(key=lambda r:(order[r["family"]],r["rotation"]))
    (out/"raw.json").write_text(json.dumps(records,indent=2))
    print("UWL_RENDERED",prefix,flush=True)

assert len({r["family"] for r in records})==6
