"""Original PXT06 R1 environmental art, photo-derived CC0 PBR + modular sculpted architecture.
No old ground pigment, tree/rock generator, map atlas or gameplay authority.
"""
import sys,json,math
from pathlib import Path
import bpy,numpy as np
from mathutils import Vector,Matrix
from bpy_extras.object_utils import world_to_camera_view
sys.path.insert(0,str(Path(__file__).resolve().parent))
from pve_pxt06_layout import W,H,X0,Y0,STEP,NX,NY,K,REV,ROAD,BRANCH,CREEK,COURT,field,sample,sha
args=sys.argv[sys.argv.index("--")+1:];out=Path(args[0]).resolve();src=Path(args[1]).resolve()
rec=json.loads((out/"source.json").read_text());prov=json.loads((src/"provenance.json").read_text())
assert rec["revision"]==REV and not rec["physical_activation"]
assert rec["source_manifest_sha256"]==sha(src/"provenance.json")
for aid,a in prov["assets"].items():
    for f in a["files"]:assert sha(src/aid/f["path"])==f["sha256"]
bed=np.load(out/"relief.npz")["bed"]
bpy.ops.wm.read_factory_settings(use_empty=True)
def xyz(u,v,z=None):
    return Vector(((u-W/2)/50+(v-H/2)/26,(u-W/2)/50-(v-H/2)/26,float(sample(bed,u,v)) if z is None else z))
def uv(p):return (W/2+25*(p.x+p.y),H/2+13*(p.x-p.y))
M={}
def mat(name,c,rough=.72,metal=0):
    m=bpy.data.materials.new(name);m.use_nodes=True;m.diffuse_color=(*c,1)
    b=m.node_tree.nodes.get("Principled BSDF");b.inputs["Base Color"].default_value=(*c,1);b.inputs["Roughness"].default_value=rough;b.inputs["Metallic"].default_value=metal;M[name]=m;return m
def img_node(nodes,links,aid,key,vector=None,box=False):
    p=src/prov["assets"][aid]["maps"][key]
    im=bpy.data.images.load(str(p),check_existing=True)
    if key!="diff":im.colorspace_settings.name="Non-Color"
    t=nodes.new("ShaderNodeTexImage");t.image=im;t.extension="REPEAT";t.interpolation="Linear"
    if box:t.projection="BOX";t.projection_blend=.24
    if vector is not None:links.new(vector,t.inputs["Vector"])
    return t
def color_source(n,l,aid,vector,tint,saturation=.85,box=False):
    t=img_node(n,l,aid,"diff",vector,box);h=n.new("ShaderNodeHueSaturation");h.inputs["Saturation"].default_value=saturation;l.new(t.outputs["Color"],h.inputs["Color"])
    m=n.new("ShaderNodeMixRGB");m.blend_type="MULTIPLY";m.inputs[0].default_value=1;m.inputs[2].default_value=(*tint,1);l.new(h.outputs["Color"],m.inputs[1])
    return m.outputs[0]
def scale_vector(n,l,vec,scale):
    m=n.new("ShaderNodeVectorMath");m.operation="MULTIPLY";m.inputs[1].default_value=scale;l.new(vec,m.inputs[0]);return m.outputs[0]
def surface(name,aid,tint,scale=(1,1,1),rough=.7):
    m=mat(name,tint,rough);n=m.node_tree.nodes;l=m.node_tree.links;b=n.get("Principled BSDF")
    c=n.new("ShaderNodeTexCoord");v=scale_vector(n,l,c.outputs["Object"],scale)
    color=color_source(n,l,aid,v,tint,.8,True);l.new(color,b.inputs["Base Color"])
    b0=n.new("ShaderNodeBump");b0.inputs["Strength"].default_value=.31;b0.inputs["Distance"].default_value=.065;l.new(color,b0.inputs["Height"]);l.new(b0.outputs["Normal"],b.inputs["Normal"])
    if "rough" in prov["assets"][aid]["maps"]:l.new(img_node(n,l,aid,"rough",v,True).outputs["Color"],b.inputs["Roughness"])
    return m
surface("carved sandstone","mossy_rock",(.88,.88,.81),(.72,.72,.72))
surface("old stone steps","grassy_cobblestone",(.78,.84,.81),(.72,.72,.85))
surface("red lacquer wood","wood_planks",(.90,.35,.17),(.75,.75,.45),.46)
surface("dark timber","wood_planks",(.48,.34,.22),(.65,.65,.44),.74)
surface("bridge timber","wood_planks",(.83,.63,.42),(.6,.6,.5),.65)
for name,col,r,metal in [("jade glaze",(.055,.27,.23),.29,.04),("jade glaze light",(.083,.37,.29),.32,.04),("jade glaze dark",(.025,.13,.13),.35,.03),("antique gold",(.64,.38,.12),.38,.52),("vermilion",(.48,.095,.04),.46,0),("paper lantern",(.95,.53,.16),.52,0),("culm green",(.18,.33,.085),.56,0),("culm gold",(.39,.39,.10),.65,0),("culm ring",(.08,.18,.055),.63,0)]:
    mat(name,col,r,metal)
# Material zones use the authored composition mask + source textures rather than
# PXT05 brush-noise fields. Each material repeats at its physical scene scale.
verts=[xyz(X0+i*STEP,Y0+j*STEP,float(bed[j,i])) for j in range(NY) for i in range(NX)]
faces=[]
for j in range(NY-1):
    for i in range(NX-1):
        a=j*NX+i;faces.extend([(a,a+NX,a+1),(a+1,a+NX,a+NX+1)])
me=bpy.data.meshes.new("PXT06 sculpted art terrain");me.from_pydata(verts,[],faces);me.update()
terrain=bpy.data.objects.new("R1 ridge meadow and carved creek",me);bpy.context.collection.objects.link(terrain)
assert all(p.normal.z>0 for p in me.polygons)
uvl=me.uv_layers.new(name="Composition mask")
for loop in me.loops:
    j,i=divmod(loop.vertex_index,NX);uvl.data[loop.index].uv=(i/(NX-1),1-j/(NY-1))
phys=me.uv_layers.new(name="Physical UV")
for loop in me.loops:
    co=me.vertices[loop.vertex_index].co;phys.data[loop.index].uv=(co.x*.43,co.y*.43)
me.uv_layers.active_index=0
for p in me.polygons:p.use_smooth=True
m=mat("PXT06 curated terrain PBR",(.45,.5,.31),.9);me.materials.append(m);n=m.node_tree.nodes;l=m.node_tree.links;b=n.get("Principled BSDF")
c=n.new("ShaderNodeTexCoord");uvnode=n.new("ShaderNodeUVMap");uvnode.uv_map="Physical UV";v=uvnode.outputs["UV"]
mask=n.new("ShaderNodeTexImage");mask.image=bpy.data.images.load(str(out/"composition_mask.png"));mask.image.colorspace_settings.name="Non-Color";mask.image.alpha_mode="CHANNEL_PACKED";mask.extension="EXTEND";l.new(c.outputs["UV"],mask.inputs["Vector"])
# SeparateRGB was removed in Blender 5. Use the supported RGB-mode Separate Color node.
sep=n.new("ShaderNodeSeparateColor");sep.mode="RGB";l.new(mask.outputs["Color"],sep.inputs[0])
grass=color_source(n,l,"leafy_grass",v,(.89,1.08,.86),.88,False)
forest=color_source(n,l,"forest_floor",v,(.84,.96,.79),.78,False)
road=color_source(n,l,"grass_path_2",v,(1.03,.91,.73),.75,False)
bank=color_source(n,l,"mossy_rock",v,(.77,.86,.73),.70,False)
court=color_source(n,l,"grassy_cobblestone",v,(.87,.94,.86),.70,False)
def blend(a,b0,f):
    q=n.new("ShaderNodeMixRGB");l.new(f,q.inputs[0]);l.new(a,q.inputs[1]);l.new(b0,q.inputs[2]);return q.outputs[0]
col=blend(grass,forest,sep.outputs[2]);col=blend(col,road,sep.outputs[0]);col=blend(col,bank,sep.outputs[1]);col=blend(col,court,mask.outputs["Alpha"])
l.new(col,b.inputs["Base Color"])
def channel(aid,key,fallback):
    if key in prov["assets"][aid]["maps"]:return img_node(n,l,aid,key,v).outputs["Color"]
    rgb=n.new("ShaderNodeRGB");rgb.outputs[0].default_value=(*fallback,1);return rgb.outputs[0]
def zone_channels(key,default):
    val=channel("leafy_grass",key,default)
    for aid,mask_socket in (("forest_floor",sep.outputs[2]),("grass_path_2",sep.outputs[0]),("mossy_rock",sep.outputs[1]),("grassy_cobblestone",mask.outputs["Alpha"])):
        val=blend(val,channel(aid,key,default),mask_socket)
    return val
norm=n.new("ShaderNodeNormalMap");norm.uv_map="Physical UV";norm.inputs["Strength"].default_value=.72;l.new(zone_channels("nor_gl",(.5,.5,1)),norm.inputs["Color"]);l.new(norm.outputs["Normal"],b.inputs["Normal"])
l.new(zone_channels("rough",(.82,.82,.82)),b.inputs["Roughness"])
# Real source model library: normalize each imported mesh once and instantiate linked
# variants; imported model topology and photo textures replace generated boulders/leaves.
library={};model_counts={};placements=[]
for aid,a in prov["assets"].items():
    if a["kind"]!="model":continue
    before=set(bpy.data.objects.keys())
    bpy.ops.import_scene.gltf(filepath=str(src/a["model"]))
    bpy.context.view_layer.update()
    objs=[o for o in bpy.context.scene.objects if o.name not in before]
    meshobjs=[o for o in objs if o.type=="MESH" and len(o.data.vertices)>20]
    assert meshobjs,aid
    variants=[]
    for o in meshobjs:
        me=o.data.copy();me.transform(o.matrix_world)
        pts=[v.co for v in me.vertices];minv=Vector(tuple(min(p[i] for p in pts) for i in range(3)));maxv=Vector(tuple(max(p[i] for p in pts) for i in range(3)));size=maxv-minv
        width=max(size.x,size.y)
        if width<.001:continue
        shift=Vector(((maxv.x+minv.x)/2,(maxv.y+minv.y)/2,minv.z))
        me.transform(Matrix.Scale(1/width,4)@Matrix.Translation(-shift))
        me.name="PXT06_CC0_"+aid+"_"+str(len(variants));variants.append(me)
    assert variants,aid
    for o in objs:
        if o.name in bpy.data.objects:bpy.data.objects.remove(o,do_unlink=True)
    library[aid]=variants;model_counts[aid]={"variants":len(variants),"source_vertices":sum(len(m.vertices) for m in variants),"instances":0}
def instance(aid,u,v,width,angle=0,z=None,variant=0,footprint=None):
    data=library[aid][variant%len(library[aid])];o=bpy.data.objects.new(aid+"_"+str(model_counts[aid]["instances"]),data);bpy.context.collection.objects.link(o)
    o.location=xyz(u,v,z);o.scale=(width,width,width);o.rotation_euler[2]=angle;model_counts[aid]["instances"]+=1
    if footprint:placements.append((u,v,footprint))
    return o
# Explicitly composed rock shelves, not randomly stamped evenly-sized stones.
rock_layout=[(115,224,2.65,.22),(153,175,3.0,1.5),(205,215,2.25,2.3),(432,133,3.4,.2),(482,124,3.6,1.6),(530,151,2.5,2.7),(586,138,2.8,.9),(1110,162,3.4,1.1),(1175,178,3.1,.3),(1248,198,2.8,2.4),(1368,230,3.2,2.2),(1424,306,3.1,.4),(1360,875,2.7,.7),(1430,914,3.1,2.3),(94,902,2.2,.4),
(228,343,.95,1.4),(268,415,1.25,.4),(336,495,.85,1.2),(276,552,1.0,2.2),(367,637,1.1,.3),(253,741,1.05,2.3),(208,815,1.3,.6),(297,913,1.1,1.4)]
for i,(u,v,s,a) in enumerate(rock_layout):
    instance("rock_moss_set_01",u,v,s,a,variant=i,footprint=s*12)
# Each clump has its own height hierarchy and spacing. Bamboo culms are authored
# as smooth tapered tubes; crown leaves use linked real shrub meshes, not triangles.
class Batch:
    def __init__(self,name):self.name=name;self.v=[];self.f=[];self.ids=[];self.smooth=[]
    def add(self,v,f,m,s=False):
        k=len(self.v);self.v.extend(tuple(x) for x in v);self.f.extend(tuple(k+i for i in q) for q in f);self.ids.extend([m]*len(f));self.smooth.extend([s]*len(f))
    def tube(self,pts,radii,m,n=10):
        pts=[Vector(x) for x in pts];v=[]
        for i,p in enumerate(pts):
            t=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
            a=t.cross(Vector((0,0,1)))
            if a.length<.001:a=t.cross(Vector((1,0,0)))
            a.normalize();b=t.cross(a).normalized()
            for j in range(n):v.append(p+radii[i]*(a*math.cos(math.tau*j/n)+b*math.sin(math.tau*j/n)))
        f=[tuple(reversed(range(n)))]
        for i in range(len(pts)-1):
            for j in range(n):f.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
        f.append(tuple(range((len(pts)-1)*n,len(pts)*n)));self.add(v,f,m,True)
    def box(self,c,size,m,angle=0):
        x,y,z=c;a,b,d=[q*.5 for q in size];cs,sn=math.cos(angle),math.sin(angle)
        v=[(x+cs*i-sn*j,y+sn*i+cs*j,z+k) for k in (-d,d) for i,j in [(-a,-b),(a,-b),(a,b),(-a,b)]]
        self.add(v,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],m)
    def finish(self,bevel=0):
        me=bpy.data.meshes.new(self.name);me.from_pydata(self.v,[],self.f);me.update();o=bpy.data.objects.new(self.name,me);bpy.context.collection.objects.link(o)
        names=list(dict.fromkeys(self.ids))
        for m in names:me.materials.append(M[m])
        for i,p in enumerate(me.polygons):p.material_index=names.index(self.ids[i]);p.use_smooth=self.smooth[i]
        if bevel:
            mod=o.modifiers.new("soft carved edges","BEVEL");mod.width=bevel;mod.segments=2;mod.limit_method="ANGLE";mod.angle_limit=.50
        return o
culms=Batch("R1 bamboo culms, joints and curved branches")
groves=[(105,170,4.6),(174,291,3.8),(380,178,4.3),(456,211,4.8),(537,241,3.7),(630,165,4.5),(1070,212,4.1),(1155,232,4.7),(1242,277,3.9),(1354,343,4.7),(1404,430,3.7),(87,833,4.4),(150,935,4.6),(440,951,3.8),(522,906,4.3),(1335,852,4.3),(1410,972,4.6)]
offsets=[(-.68,.05,.83),(.38,.48,1.0),(-.15,-.52,.92),(.72,-.28,.74),(-.36,.67,.77),(.14,.12,1.13),(-.88,-.45,.67)]
for gi,(u,v,h) in enumerate(groves):
    placements.append((u,v,34))
    o=xyz(u,v)
    for j,(dx,dy,hs) in enumerate(offsets):
        p=o+Vector((dx,dy,0));pu,pv=uv(p);p.z=float(sample(bed,pu,pv))-.03
        height=h*hs;lean=Vector((.22*math.sin(j+gi),.24*math.cos(2*j+gi),0))
        rr=.052+.014*(j%3);segments=10
        def pos(t):return p+lean*t*t+Vector((0,0,height*t))
        culms.tube([pos(k/segments) for k in range(segments+1)],[rr*(1-.44*k/segments) for k in range(segments+1)],"culm_green" if j%3 else "culm_gold",10)
        for k in range(1,segments):culms.tube([pos(k/segments-.008),pos(k/segments+.008)],[rr*(1-.44*k/segments)*1.18]*2,"culm_ring",10)
        for q in range(3):
            a=j*2.399+q*2.1+gi*.3;t=.55+q*.16;start=pos(t);L=.53+.18*((j+q)%3);end=start+Vector((L*math.cos(a),L*math.sin(a),.14))
            culms.tube([start,start.lerp(end,.6),end],[.014,.008,.004],"culm_ring",6)
            uu,vv=uv(end);leaf=instance("shrub_04",uu,vv,.95+.16*(q%2),a,end.z-.14,gi+j+q)
            leaf.scale.z*=.45
culms.finish()
# Dense low vegetation follows deliberate habitat zones and shore rhythm. The
# combat meadow remains open; no blanket uniform scatter.
plant_groups=[(120,360,1.2),(215,390,1),(392,244,1.3),(490,273,1.3),(574,271,1),(663,193,.9),(1110,300,1.2),(1217,326,1.1),(1357,405,1.3),(1415,518,1.0),(151,770,1.2),(105,875,1),(460,886,1.2),(530,850,1.1),(1362,813,1.2),(1415,900,1.2),
(246,323,.85),(283,462,.95),(280,539,.8),(359,690,.82),(238,785,.93),(288,861,.75),(391,617,.8),(823,454,.6),(944,412,.8),(1031,347,.85)]
for i,(u,v,s) in enumerate(plant_groups):
    for j,(dx,dy,a,k) in enumerate([(-14,-5,.4,.9),(6,6,2.2,1.2),(19,-9,4.1,.75),(-6,16,5.3,.64)]):
        name=("fern_02","weed_plant_02","shrub_02","fern_02")[j]
        instance(name,u+dx,v+dy,s*k,a,variant=i+j,footprint=8*s)
# Continuous curving stream with shallow stone bed and transparent water. The
# surface intersects the sloping bank rather than ending at a black vertical cut.
water=Batch("Jade creek water surface");wm=mat("jade creek",(.08,.30,.28),.22);n=wm.node_tree.nodes;l=wm.node_tree.links;b=n.get("Principled BSDF")
for socket in ("Transmission Weight","Transmission"):
    if socket in b.inputs:b.inputs[socket].default_value=.38;break
b.inputs["IOR"].default_value=1.333
noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=12;noise.inputs["Detail"].default_value=2
coord=n.new("ShaderNodeTexCoord");l.new(scale_vector(n,l,coord.outputs["Object"],(1.6,.52,1.0)),noise.inputs["Vector"])
bump=n.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.18;bump.inputs["Distance"].default_value=.035;l.new(noise.outputs["Fac"],bump.inputs["Height"]);l.new(bump.outputs["Normal"],b.inputs["Normal"])
for i,(p,q) in enumerate(zip(CREEK,CREEK[1:])):
    ax,ay,aw=p;bx,by,bw=q;N=max(5,round(math.hypot(bx-ax,by-ay)/5))
    for j in range(N):
        def wp(t,side):
            u=ax+(bx-ax)*t;v=ay+(by-ay)*t;w=aw+(bw-aw)*t
            return xyz(u+side*(w+16),v,.47)
        a=j/N;c=(j+1)/N
        water.add([wp(a,-1),wp(a,1),wp(c,1),wp(c,-1)],[(0,3,2,1)],"jade creek",True)
water.finish()
# Original signature architectural kit: stepped octagonal court, timber columns,
# ornamental double hip eaves, ridge crest, tile ends, lattice and bronze lanterns.
arch=Batch("PXT06 architectural stone and red lacquer timber");roof=Batch("PXT06 sculpted glazed roof");gold=Batch("PXT06 ornamental bronze")
o=xyz(850,410,.73)
def loc(p):return o+Vector(p)
def box(p,size,m,angle=0):arch.box(loc(p),size,m,angle)
def tube(p,r,m,n=10):arch.tube([loc(x) for x in p],r,m,n)
# More deliberate proportions and stepped stone edge; each slab is independent.
for j in range(3):
    box((0,0,.085+j*.15),(4.10-j*.25,3.25-j*.23,.17),"carved sandstone")
for x in range(7):
    for y in range(5):
        box(((x-3)*.49,(y-2)*.49,.482),(.48,.48,.115),"old stone steps")
for j in range(5):
    box((0,-1.51-j*.19,.40-j*.085),(2.3,.24,.13),"carved sandstone")
for x in (-1.48,1.48):
    for y in (-1.14,1.14):
        box((x,y,.55),(.46,.46,.21),"carved sandstone")
        tube([(x,y,.63),(x,y,2.77)],[.125,.114],"red lacquer wood",16)
        for z in (.72,2.37,2.62):
            gold.tube([loc((x,y,z-.035)),loc((x,y,z+.035))],[.145,.145],"antique gold",16)
        for z,L in [(2.47,.38),(2.58,.53),(2.69,.68),(2.80,.85)]:
            box((x,y,z),(L,.18,.13),"dark timber");box((x,y,z),(.18,L,.13),"red lacquer wood")
for y in (-1.14,1.14):
    box((0,y,2.63),(3.18,.21,.24),"red lacquer wood")
    box((0,y,2.84),(3.35,.24,.12),"dark timber")
    for x in (-1.05,-.52,0,.52,1.05):
        gold.box(loc((x,y,2.65)),(.23,.235,.095),"antique gold")
for x in (-1.48,1.48):
    box((x,0,2.68),(.21,2.48,.21),"red lacquer wood")
    for y in np.linspace(-1.03,1.03,11):box((x,float(y),1.04),(.08,.073,.74),"red lacquer wood")
    for z in (.66,1.40):box((x,0,z),(.13,2.28,.12),"dark timber")
# Intricate rear lattice creates a distinctive silhouette at 240%.
for x in np.linspace(-1.35,1.35,13):box((float(x),1.13,1.55),(.055,.10,1.57),"red lacquer wood")
for z in (.76,1.20,1.67,2.08,2.35):box((0,1.13,z),(2.78,.12,.075),"dark timber")
for x in (-1.14,-.57,0,.57,1.14):
    for a in (-math.pi/4,math.pi/4):gold.box(loc((x,1.19,1.66)),(.37,.045,.045),"antique gold",a)
# Four-sided, double curved eaves (hip roof rather than PXT05 barrel roof).
def panel_point(side,t,f,upper=False):
    ridge=3.78 if not upper else 4.45;E=2.25 if not upper else 1.14;D=1.85 if not upper else .88
    e=(.68 if not upper else .15)*(1-f)+E*f;d=(.42 if not upper else .11)*(1-f)+D*f
    a=2*t-1;z=ridge-(1.12 if not upper else .62)*f+.17*f**5+.22*(abs(a)**5)*f**3
    if side==0:return loc((a*e,d,z))
    if side==1:return loc((-a*e,-d,z))
    if side==2:return loc((e,-a*d,z))
    return loc((-e,a*d,z))
box((0,0,3.84),(1.40,.88,.25),"dark timber")
box((0,0,4.01),(1.19,.77,.19),"red lacquer wood")
box((0,0,4.44),(.32,.26,.09),"jade glaze dark")
for upper in (False,True):
    for side in range(4):
        seam=[panel_point(side,0,k/16,upper)+Vector((0,0,.052)) for k in range(17)]
        roof.tube(seam,[.070 if not upper else .044]*17,"jade glaze dark",10)
        count=26 if not upper else 14
        for j in range(count):
            t=j/count;t2=(j+1)/count
            for k in range(9):
                f=k/9;f2=(k+1)/9
                roof.add([panel_point(side,t,f,upper),panel_point(side,t2,f,upper),panel_point(side,t2,f2,upper),panel_point(side,t,f2,upper)],[(0,1,2,3)],"jade glaze light" if (j+2*k)%7==0 else "jade glaze",True)
            roof.tube([panel_point(side,t,k/12,upper)+Vector((0,0,.034)) for k in range(13)],[.036 if not upper else .029]*13,"jade glaze dark" if j%4 else "jade glaze light",8)
        rim=[panel_point(side,j/30,1,upper)+Vector((0,0,.05)) for j in range(31)]
        roof.tube(rim,[.075 if not upper else .052]*31,"jade glaze dark",10)
        gold.tube([p+Vector((0,0,.043)) for p in rim],[.018]*31,"antique gold",7)
for z,rr in [(4.52,.19),(4.70,.13),(4.82,.055)]:
    gold.tube([loc((0,0,z-.09)),loc((0,0,z+.09))],[rr,rr*.60],"antique gold",12)
for x in (-1.04,1.04):
    for y in (-1.14,1.14):
        gold.tube([loc((x,y,2.66)),loc((x,y,2.34))],[.012,.012],"antique gold",6)
        tube([(x,y,2.33),(x,y,2.25),(x,y,2.04),(x,y,1.98)],[.075,.15,.15,.065],"paper lantern",12)
        for z in (2.32,2.00):gold.tube([loc((x,y,z-.024)),loc((x,y,z+.024))],[.09,.09],"antique gold",10)
placements.append((850,410,78))
# Stone approach and an arched bridge set into broad creek embankments.
o=xyz(320,604,.70);angle=math.pi/4
def bp(x,y,z):
    c,s=math.cos(angle),math.sin(angle);return o+Vector((x*c-y*s,x*s+y*c,z))
def arc(x):return .18+.68*(1-(x/2.52)**2)
for j in range(32):
    x=-2.48+j*4.96/31
    arch.box(bp(x,0,arc(x)),(.169,1.52,.145),"bridge timber",angle)
for y in (-.80,.80):
    for x in np.linspace(-2.43,2.43,10):
        x=float(x);arch.tube([bp(x,y,arc(x)),bp(x,y,arc(x)+.71)],[.066,.056],"red lacquer wood",10);gold.box(bp(x,y,arc(x)+.74),(.18,.18,.09),"antique gold",angle)
    for z in (.22,.63):
        arch.tube([bp(float(x),y,arc(float(x))+z) for x in np.linspace(-2.50,2.50,32)],[.061]*32,"dark timber",10)
for x in (-2.50,2.50):arch.box(bp(x,0,-.04),(.62,1.84,.30),"carved sandstone",angle)
# Small scenic lantern clusters are placed at purposeful entrance points.
for u,v in [(790,454),(906,455),(381,638),(263,571),(1040,342)]:
    o=xyz(u,v);box((0,0,.08),(.40,.40,.16),"carved sandstone");box((0,0,.35),(.18,.18,.43),"carved sandstone");box((0,0,.63),(.34,.34,.13),"carved sandstone");box((0,0,.76),(.22,.22,.14),"paper lantern");box((0,0,.90),(.43,.43,.13),"carved sandstone")
arch.finish(.021);roof.finish();gold.finish(.009)
# Directed warm key / cool woodland fill. Preserve exact 25:13 projection.
s=bpy.context.scene;s.render.engine="CYCLES";s.cycles.device="CPU";s.cycles.samples=24;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.055;s.cycles.use_denoising=True;s.cycles.max_bounces=5
s.render.threads_mode="FIXED";s.render.threads=4;s.render.resolution_x=W*3;s.render.resolution_y=H*3;s.render.resolution_percentage=100;s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB";s.render.film_transparent=False
s.view_settings.view_transform="Standard";s.view_settings.exposure=.13
s.world=bpy.data.worlds.new("cool jade mountain sky");s.world.use_nodes=True;bg=s.world.node_tree.nodes["Background"];bg.inputs["Color"].default_value=(.72,.85,1,1);bg.inputs["Strength"].default_value=.62
sun=bpy.data.lights.new("warm late morning","SUN");sun.energy=2.45;sun.angle=math.radians(8);sun.color=(1,.91,.76)
lamp=bpy.data.objects.new("warm late morning",sun);s.collection.objects.link(lamp);lamp.rotation_euler=(-Vector((-.52,-.48,.70))).to_track_quat("-Z","Y").to_euler()
el=math.asin(26/50);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
camdata=bpy.data.cameras.new("25:13 ortho");camdata.type="ORTHO";camdata.ortho_scale=W*2/(50*math.sqrt(2));camdata.clip_end=300
cam=bpy.data.objects.new("25:13 ortho",camdata);s.collection.objects.link(cam);cam.location=60*direction;cam.rotation_euler=(-direction).to_track_quat("-Z","Y").to_euler();s.camera=cam;bpy.context.view_layer.update()
def screen(p):
    q=world_to_camera_view(s,cam,Vector(p));return q.x*W,(1-q.y)*H
p=screen((0,0,0));assert abs(p[0]-W/2)<.015 and abs(p[1]-H/2)<.015
assert abs(screen((1,0,0))[0]-p[0]-25)<.015 and abs(screen((1,0,0))[1]-p[1]-13)<.015
a,b=np.meshgrid(np.arange(4,W,8),np.arange(4,H,8));rd,rw=field(a,b,CREEK);occ=rd<rw+8
for u,v,r in placements:occ|=((a-u)/r)**2+((b-v)/(r*.66))**2<1
proxy=float((~occ).mean());assert proxy>=.70,proxy
assert all(m["instances"]>0 for m in model_counts.values())
# Pack source textures into editable Blender scene; preserve provenance separately.
bpy.ops.file.pack_all()
s.render.filepath=str(out/"terrain.png");bpy.ops.wm.save_as_mainfile(filepath=str(out/"terrain.blend"));bpy.ops.render.render(write_still=True)
receipt=dict(art_only=True,physical_activation=False,legacy_prop_sprites=0,revision=REV,source_provider=prov["provider"],model_library=model_counts,material_source_count=sum(a["kind"]=="material" for a in prov["assets"].values()),open_ground_footprint_proxy=proxy,mesh_objects=sum(o.type=="MESH" for o in s.objects),terrain_sha256=sha(out/"terrain.png"),blend_sha256=sha(out/"terrain.blend"),approval="PENDING_VISUAL_R1")
(out/"scene_receipt.json").write_text(json.dumps(receipt,indent=2));print("PXT06_SCENE",json.dumps(receipt),flush=True)
