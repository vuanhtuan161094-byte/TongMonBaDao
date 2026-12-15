"""PXT07 modular art studio. Independent editable assets, not a map or game scene.
Source meshes selected from the accepted-to-audit PXT06 blend; new coordinated
materials, bamboo forms, river ecology, ornaments and lighting authored here.
"""
import sys,json,math,hashlib,random
from pathlib import Path
import bpy
from mathutils import Vector,Matrix
from bpy_extras.object_utils import world_to_camera_view
args=sys.argv[sys.argv.index("--")+1:]
group,source,audit_dir,out=args[0],Path(args[1]).resolve(),Path(args[2]).resolve(),Path(args[3]).resolve()
assert group in ("AG01","AG02","AG03","AG04","AG05","AG06A","AG06B","AG06C")
out.mkdir(parents=True,exist_ok=True)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
audit=json.loads((audit_dir/"audit.json").read_text());prov=json.loads((audit_dir/"provenance.json").read_text())
assert sha(source)==audit["source_blend_sha256"] and sha(audit_dir/"provenance.json")==audit["source_manifest_sha256"]
bpy.ops.wm.read_factory_settings(use_empty=True)
W,H=1280,720
TAU=math.tau
M={};assets=[];counts={};active=None
def collection(name,kind,origin=(0,0,0)):
    global active
    c=bpy.data.collections.new(name);bpy.context.scene.collection.children.link(c);c["asset_id"]=name;c["kind"]=kind;c["art_only"]=True;c["physical_activation"]=False
    active=c;assets.append({"id":name,"kind":kind,"origin":list(origin),"collection":c.name});return c
def link(o):
    assert active is not None
    active.objects.link(o);return o
def srgb(c):
    return tuple((v/255/12.92 if v/255<=.04045 else ((v/255+.055)/1.055)**2.4) for v in c)
def mat(name,c,rough=.8,metal=0):
    m=bpy.data.materials.new(name);m.use_nodes=True;m.diffuse_color=(*srgb(c),1)
    bs=m.node_tree.nodes.get("Principled BSDF");bs.inputs["Base Color"].default_value=(*srgb(c),1);bs.inputs["Roughness"].default_value=rough;bs.inputs["Metallic"].default_value=metal;M[name]=m;return m
def nodes(m):return m.node_tree.nodes,m.node_tree.links,m.node_tree.nodes.get("Principled BSDF")
def mix(n,l,a,b,f,mode="MIX"):
    q=n.new("ShaderNodeMixRGB");q.blend_type=mode
    if isinstance(f,(float,int)):q.inputs[0].default_value=f
    else:l.new(f,q.inputs[0])
    for idx,v in ((1,a),(2,b)):
        if isinstance(v,(tuple,list)):q.inputs[idx].default_value=tuple(v)
        else:l.new(v,q.inputs[idx])
    return q.outputs[0]
def ramp(n,l,inp,stops):
    q=n.new("ShaderNodeValToRGB")
    cr=q.color_ramp;cr.interpolation="EASE"
    cr.elements[0].position=stops[0][0];cr.elements[0].color=(*srgb(stops[0][1]),1)
    cr.elements[1].position=stops[-1][0];cr.elements[1].color=(*srgb(stops[-1][1]),1)
    for pos,col in stops[1:-1]:cr.elements.new(pos).color=(*srgb(col),1)
    l.new(inp,q.inputs[0]);return q.outputs["Color"]
# Load exact packed source data, not old terrain or complete scene. No new
# network downloads. Each object is instantiated only within a studio collection.
need_models=("rock_moss_set_01","fern_02","shrub_02","weed_plant_02")
arch_names=("PXT06 architectural stone and red lacquer timber","PXT06 sculpted glazed roof","PXT06 ornamental bronze")
maps={}
for aid,x in prov["assets"].items():
    if x["kind"]=="material":
        maps[aid]={k:Path(v).name for k,v in x["maps"].items()}
with bpy.data.libraries.load(str(source),link=False) as (data_from,data_to):
    mesh_names=[m for m in data_from.meshes if any(m.startswith("PXT06_CC0_"+x+"_") for x in need_models) or m in arch_names]
    # Only the color maps actually used by the new stylized materials are required.
    expected={x["diff"] for x in maps.values()}
    image_names=[n for n in data_from.images if any(n==p or n.startswith(p+".") for p in expected)]
    data_to.meshes=mesh_names;data_to.images=image_names
libmeshes={m.name:m for m in data_to.meshes if m}
images={}
for im in bpy.data.images:
    names=(im.name,Path(im.filepath).name)
    for p in expected:
        if any(n==p or n.startswith(p+".") for n in names):images.setdefault(p,im)
for aid,x in maps.items():
    p=x["diff"]
    assert p in images,(aid,"diff",p,sorted(images))
    assert images[p].packed_file or len(images[p].packed_files)>0,("unpacked source",p)
lib={x:sorted([m for name,m in libmeshes.items() if name.startswith("PXT06_CC0_"+x+"_")],key=lambda m:m.name) for x in need_models}
assert all(lib.values()) and all(x in libmeshes for x in arch_names)
def source_tex(n,l,aid,key,scale=(.42,.42,.42),projection="BOX"):
    im=images[maps[aid][key]]
    co=n.new("ShaderNodeTexCoord");vec=n.new("ShaderNodeVectorMath");vec.operation="MULTIPLY";vec.inputs[1].default_value=scale;l.new(co.outputs["Object"],vec.inputs[0])
    t=n.new("ShaderNodeTexImage");t.image=im;t.projection=projection;t.projection_blend=.23;t.extension="REPEAT";l.new(vec.outputs[0],t.inputs["Vector"]);return t
def stylized_channel(n,l,aid,stops,scale=(.42,.42,.42)):
    tex=source_tex(n,l,aid,"diff",scale)
    bw=n.new("ShaderNodeRGBToBW");l.new(tex.outputs["Color"],bw.inputs["Color"])
    return ramp(n,l,bw.outputs[0],stops)
# Shared painterly palette: deep jade shadows, warm celadon sunlight,
# ochre soil, muted warm stone. Scans supply coherent surface detail but do
# not control the final hue or saturation.
PALETTES={
 "meadow":("leafy_grass",[(.03,(36,72,50)),(.24,(75,119,66)),(.48,(120,151,78)),(.80,(163,179,110))]),
 "forest":("forest_floor",[(.03,(34,55,37)),(.23,(64,92,48)),(.50,(105,124,68)),(.82,(150,155,90))]),
 "path":("grass_path_2",[(.02,(84,69,47)),(.25,(139,110,68)),(.55,(190,156,103)),(.90,(223,191,136))]),
 "bank":("mossy_rock",[(.02,(39,65,58)),(.25,(76,104,82)),(.55,(124,137,106)),(.85,(176,177,139))]),
 "stone":("grassy_cobblestone",[(.03,(40,58,58)),(.24,(79,103,98)),(.55,(136,152,138)),(.85,(190,193,170))]),
 "timber":("wood_planks",[(.02,(46,28,24)),(.24,(94,49,33)),(.55,(157,92,53)),(.85,(197,130,77))])
}
for key,(aid,stops) in PALETTES.items():
    m=mat(key,stops[1][1],.83);n,l,b=nodes(m);col=stylized_channel(n,l,aid,stops,(.40,.40,.40) if key!="timber" else (.45,.45,.30))
    l.new(col,b.inputs["Base Color"])
    bump=n.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.16;bump.inputs["Distance"].default_value=.024;l.new(col,bump.inputs["Height"]);l.new(bump.outputs["Normal"],b.inputs["Normal"])
# Low contrast coherent macro color, not noise grain. Material is reusable,
# masks live on mesh point attributes and blend actual source-derived colors.
m=mat("terrain_blend",(98,137,76),.88);n,l,b=nodes(m)
attr=n.new("ShaderNodeVertexColor");attr.layer_name="StudioSurface";sep=n.new("ShaderNodeSeparateColor");sep.mode="RGB";l.new(attr.outputs["Color"],sep.inputs[0])
cols={k:stylized_channel(n,l,*PALETTES[k],(.36,.36,.36)) for k in ("meadow","forest","path","bank","stone")}
col=mix(n,l,cols["meadow"],cols["forest"],sep.outputs[2]);col=mix(n,l,col,cols["path"],sep.outputs[0]);col=mix(n,l,col,cols["bank"],sep.outputs[1]);col=mix(n,l,col,cols["stone"],attr.outputs["Alpha"])
l.new(col,b.inputs["Base Color"])
bump=n.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.18;bump.inputs["Distance"].default_value=.027;l.new(col,bump.inputs["Height"]);l.new(bump.outputs["Normal"],b.inputs["Normal"])
for k,c,r,metal in [
 ("jade_dark",(25,74,71),.55,.04),("jade",(43,112,99),.42,.05),("jade_lit",(91,156,127),.43,.04),
 ("gold",(192,148,69),.42,.45),("gold_dark",(116,81,39),.55,.2),("red",(128,49,34),.58,0),
 ("bamboo_dark",(42,85,48),.66,0),("bamboo_mid",(83,132,57),.6,0),("bamboo_lit",(134,160,70),.56,0),
 ("node",(56,103,44),.7,0),("leaf_shadow",(32,86,56),.72,0),("leaf_mid",(64,133,70),.7,0),
 ("leaf_lit",(133,184,95),.68,0),("leaf_warm",(173,195,106),.7,0),("vein",(91,147,75),.68,0),
 ("bark",(73,49,35),.86,0),("bark_lit",(119,83,54),.83,0),("petal_dark",(166,68,89),.71,0),
 ("petal",(223,117,131),.68,0),("petal_lit",(248,174,162),.66,0),("paper",(242,178,80),.64,0),
 ("water_rim",(163,216,178),.5,0),("water_glint",(199,232,209),.45,0),("sand",(167,150,110),.86,0)]:
    mat(k,c,r,metal)
def point(u,v,z=0):
    return Vector((u/50+v/26,u/50-v/26,z))
def uv(p):return 25*(p.x+p.y),13*(p.x-p.y)
def clamp(x):return max(0,min(1,x))
def smooth(x):
    x=clamp(x);return x*x*(3-2*x)
class Batch:
    def __init__(self,name):self.name=name;self.v=[];self.f=[];self.ids=[];self.s=[]
    def add(self,v,f,m,sm=False):
        k=len(self.v);self.v.extend(tuple(p) for p in v);self.f.extend(tuple(k+i for i in f0) for f0 in f);self.ids.extend([m]*len(f));self.s.extend([sm]*len(f))
    def tube(self,pts,radii,m,n=10):
        pts=[Vector(p) for p in pts];assert len(pts)==len(radii) and len(pts)>=2
        v=[]
        for i,p in enumerate(pts):
            t=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
            a=t.cross(Vector((0,0,1)))
            if a.length<.001:a=t.cross(Vector((1,0,0)))
            a.normalize();b=t.cross(a).normalized()
            for j in range(n):v.append(p+radii[i]*(a*math.cos(TAU*j/n)+b*math.sin(TAU*j/n)))
        f=[tuple(reversed(range(n)))]
        for i in range(len(pts)-1):
            for j in range(n):f.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
        f.append(tuple(range((len(pts)-1)*n,len(pts)*n)));self.add(v,f,m,True)
    def box(self,c,size,m,a=0):
        x,y,z=c;rx,ry,rz=[v*.5 for v in size];cs,sn=math.cos(a),math.sin(a)
        v=[(x+cs*i-sn*j,y+sn*i+cs*j,z+k) for k in (-rz,rz) for i,j in [(-rx,-ry),(rx,-ry),(rx,ry),(-rx,ry)]]
        self.add(v,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],m)
    def leaf(self,a,b,width,colors,bow=.1):
        # Curved lanceolate blade: explicit outline stations, central fold,
        # taper and asymmetry. Not a triangle or billboard shrub canopy.
        a,b=Vector(a),Vector(b);d=b-a
        side=d.cross(Vector((0,0,1)))
        if side.length<.001:side=Vector((1,0,0))
        side.normalize();v=[]
        profile=[(.0,.015),(.14,.55),(.32,1),(.56,.82),(.78,.42),(1,.008)]
        for t,w in profile:
            mid=a+d*t+Vector((0,0,bow*math.sin(math.pi*t)))
            v.extend((mid-side*width*w+Vector((0,0,-width*w*.20)),mid+Vector((0,0,width*w*.23)),mid+side*width*w*.86+Vector((0,0,-width*w*.11))))
        for i in range(len(profile)-1):
            k=3*i
            self.add([v[k],v[k+3],v[k+4],v[k+1]],[(0,1,2,3)],colors[0],True)
            self.add([v[k+1],v[k+4],v[k+5],v[k+2]],[(0,1,2,3)],colors[1],True)
    def finish(self,bevel=0):
        assert self.f,self.name
        me=bpy.data.meshes.new(self.name);me.from_pydata(self.v,[],self.f);me.update()
        o=link(bpy.data.objects.new(self.name,me));names=list(dict.fromkeys(self.ids))
        for k in names:assert k in M,k;me.materials.append(M[k])
        index={k:i for i,k in enumerate(names)}
        for i,p in enumerate(me.polygons):p.material_index=index[self.ids[i]];p.use_smooth=self.s[i]
        if bevel:
            m=o.modifiers.new("soft crafted edge","BEVEL");m.width=bevel;m.segments=2;m.limit_method="ANGLE";m.angle_limit=.55
        return o
def patch(kind):
    collection("STUDIO_"+kind,"evaluation_surface")
    # Full viewport study surface, no inherited map/grid/placements.
    size=32;step=.5;N=int(size*2/step)+1;v=[];rgba=[];faces=[]
    for j in range(N):
        y=-size+j*step
        for i in range(N):
            x=-size+i*step
            route=abs(y-(.72*math.sin(x*.24)+.14*x))
            shore=abs(y-(.75*math.sin(x*.44)+.13*x))
            z=0;road=0;bank=0;court=0;forest=0
            if kind=="ground":
                road=smooth((2.35-route)/.80)
                forest=.72*math.exp(-((x+5)/5)**2-((y-4)/4)**2)
                court=smooth((2.7-math.hypot(x-5,y-3.2))/.55)
                z=.035*math.cos(x*.7)*math.sin(y*.6)
            elif kind=="water":
                wid=2.2+.35*math.sin(x*.43)
                cut=smooth((wid+.70-shore)/1.08)
                z=-.82*cut+.04*math.sin(y*.5)*math.cos(x*.5)
                bank=smooth((wid+1.15-shore)/1.65)
                forest=.35*smooth((4.5-shore)/2)
            elif kind=="rocks":
                z=.22*math.exp(-((x+3)/4)**2-((y-3)/4)**2)
                forest=.34*math.exp(-((x+3)/6)**2-((y-3)/5)**2)
            else:
                forest=.26*math.exp(-((x+3)/7)**2-((y-3)/5)**2)
            v.append((x,y,z));rgba.append((road,bank,forest,court))
    for j in range(N-1):
        for i in range(N-1):
            a=j*N+i;faces.extend([(a,a+1,a+N),(a+1,a+N+1,a+N)])
    me=bpy.data.meshes.new("Reusable "+kind+" surface");me.from_pydata(v,[],faces);me.update()
    o=link(bpy.data.objects.new(kind+" material transitions",me));me.materials.append(M["terrain_blend"])
    col=me.color_attributes.new(name="StudioSurface",type="FLOAT_COLOR",domain="POINT")
    for i,c in enumerate(rgba):col.data[i].color=c
    for p in me.polygons:p.use_smooth=True
    return o
def source_model(aid,i,p,width,angle=0,category="module"):
    me=lib[aid][i%len(lib[aid])]
    o=link(bpy.data.objects.new(aid+"_"+str(i),me));o.location=p;o.scale=(width,)*3;o.rotation_euler[2]=angle
    counts[aid]=counts.get(aid,0)+1;return o
# Source rock topology is retained, but raw brown photographic albedo is
# remapped to a deliberate moss/slate palette, with original texture variation.
for me in lib["rock_moss_set_01"]:
    for i,m0 in enumerate(list(me.materials)):
        if m0 is None:
            me.materials[i]=M["bank"]
            continue
        key="rock_retone_"+m0.name
        if key not in M:
            m=mat(key,(113,130,110),.82);n,l,b=nodes(m)
            color=stylized_channel(n,l,*PALETTES["bank"],(.6,.6,.6))
            # use original scanned mesh color where available, not procedural noise
            if m0.use_nodes:
                bs=m0.node_tree.nodes.get("Principled BSDF")
                # Preserve the source UV color image if present.
                tex=next((t for t in m0.node_tree.nodes if t.type=="TEX_IMAGE" and t.image and "diff" in t.image.name.lower()),None)
                if tex:
                    t=n.new("ShaderNodeTexImage");t.image=tex.image
                    bw=n.new("ShaderNodeRGBToBW");l.new(t.outputs["Color"],bw.inputs[0])
                    color=ramp(n,l,bw.outputs[0],PALETTES["bank"][1])
            l.new(color,b.inputs["Base Color"])
            bump=n.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.24;bump.inputs["Distance"].default_value=.035;l.new(color,bump.inputs["Height"]);l.new(bump.outputs["Normal"],b.inputs["Normal"])
        me.materials[i]=M[key]
def bamboo(name,p,scale,form=0):
    collection(name,"bamboo",p);rng=random.Random(7010+form)
    stem=Batch(name+"_culms");fol=Batch(name+"_curved_leaf_sprays")
    positions=[(-.64,-.27,.76),(.39,-.35,.92),(-.18,.46,1.02),(.65,.26,.69),(.04,-.03,1.16),(-.72,.41,.82),(.32,.72,.87),(.93,-.13,.58)]
    if form==1:positions=positions[:5]
    if form==2:positions=positions[:7]
    for j,(x,y,hs) in enumerate(positions):
        root=Vector(p)+Vector((x*scale,y*scale,-.025));h=(4.1+.2*(form%2))*hs*scale
        lean=Vector((.32*math.cos(j*2.4+form),.32*math.sin(j*2.4+form),0))*scale
        rr=(.046+.009*(j%3))*scale;N=9
        def pos(t):return root+lean*t*t+Vector((0,0,h*t))
        stem.tube([pos(k/N) for k in range(N+1)],[rr*(1-.46*k/N) for k in range(N+1)],"bamboo_mid" if j%3 else "bamboo_lit",12)
        for k in range(1,N):
            t=k/N;r=rr*(1-.46*t);stem.tube([pos(t-.006),pos(t+.006)],[r*1.17,r*1.12],"node",12)
        for q,t in enumerate((.47,.59,.71,.81,.91,.98)):
            a=j*2.399+q*2.31+form*.55;L=(.92+.31*math.sin(q*.65+j))*scale
            start=pos(t);direction=Vector((math.cos(a),math.sin(a),0))
            end=start+direction*L+Vector((0,0,.20*scale))
            mid=start+direction*L*.46+Vector((0,0,.15*scale))
            stem.tube([start,mid,end],[rr*.28,rr*.16,.005*scale],"bamboo_dark",7)
            for k in range(7):
                base=mid.lerp(end,k/7)
                for side in (-1,1):
                    aa=a+side*(.55+.48*(k%3));length=(.42+.13*math.sin(k*1.2+j))*scale*(1-.30*k/7)
                    tip=base+Vector((math.cos(aa)*length,math.sin(aa)*length,rng.uniform(-.15,.15)*scale))
                    cs=("leaf_shadow","leaf_mid") if (q+j+k)%4==0 else (("leaf_mid","leaf_lit") if (k+q)%5 else ("leaf_lit","leaf_warm"))
                    fol.leaf(base,tip,length*.135,cs,.06*scale)
    stem.finish();fol.finish();counts["bamboo_culms"]=counts.get("bamboo_culms",0)+len(positions)
def grass_tufts(name,orig,scale,seed,n=24):
    collection(name,"grass_patch",orig);rng=random.Random(seed);b=Batch(name+"_blades")
    for j in range(n):
        a=rng.random()*TAU;rad=math.sqrt(rng.random())*.66*scale;base=Vector(orig)+Vector((rad*math.cos(a),rad*math.sin(a),.006))
        for k in range(4):
            ang=a+k*2.39;L=rng.uniform(.16,.40)*scale
            tip=base+Vector((.55*L*math.cos(ang),.55*L*math.sin(ang),L))
            b.leaf(base,tip,.048*scale,("leaf_shadow","leaf_mid") if k%2 else ("leaf_mid","leaf_lit"),.04*scale)
    b.finish()
def blossom(p,scale=1):
    collection("AG03_PLUM","accent_tree",p);b=Batch("Plum old curved wood");f=Batch("Plum petals and new leaves")
    p=Vector(p);tr=[p,p+Vector((.22,-.18,.95))*scale,p+Vector((-.28,.11,1.95))*scale,p+Vector((.21,.22,3.1))*scale]
    b.tube(tr,[.23*scale,.16*scale,.095*scale,.025*scale],"bark",13)
    rng=random.Random(7703)
    for j in range(12):
        a=j*2.399;L=rng.uniform(.9,1.6)*scale;start=p+Vector((-.08,.12,1.65+.09*j))*scale
        end=start+Vector((L*math.cos(a),L*math.sin(a),rng.uniform(.3,.85)*scale));mid=start.lerp(end,.52)+Vector((0,0,.12*scale))
        b.tube([start,mid,end],[.056*scale,.029*scale,.006*scale],"bark_lit",8)
        for k in range(15):
            base=mid.lerp(end,rng.random())+Vector((rng.uniform(-.20,.20),rng.uniform(-.20,.20),rng.uniform(-.10,.13)))*scale
            for q in range(5):
                t=q*TAU/5+a;tip=base+Vector((.11*math.cos(t),.11*math.sin(t),.035))*scale
                f.leaf(base,tip,.062*scale,("petal_dark","petal" if k%3 else "petal_lit"),.025*scale)
            if k%3==0:f.leaf(base,base+Vector((.17*math.cos(a),.17*math.sin(a),.03))*scale,.044*scale,("leaf_mid","leaf_lit"),.03*scale)
    b.finish();f.finish()
def rock_set():
    collection("AG02_ROCK_VARIANTS","rock_library")
    for i,(u,v,s) in enumerate([(-290,-115,2.6),(-80,-65,3.2),(110,-115,2.5),(310,-70,2.3),(-220,140,2.15),(245,150,2.25)]):
        source_model("rock_moss_set_01",i,point(u,v),s,.7*i)
    collection("AG02_SHELF","cliff_assembly")
    for i,(x,y,z,s) in enumerate([(-1.1,.4,.12,3.2),(.3,-.1,.02,3.7),(1.2,.75,.14,2.7),(-.25,1.1,.62,2.1)]):
        source_model("rock_moss_set_01",i+2,(x,y,z),s,.55*i)
    for i,p in enumerate([(-1.2,1.2,.12),(.8,-.7,.01),(1.6,.65,.04)]):source_model("fern_02",i,p,.85+i*.11,.8*i)
def make_water():
    collection("AG04_JADE_BROOK","water_module")
    m=mat("brook_water",(57,137,128),.26);n,l,bs=nodes(m)
    bs.inputs["IOR"].default_value=1.333
    bs.inputs["Transmission Weight"].default_value=.18
    attr=n.new("ShaderNodeVertexColor");attr.layer_name="WaterDepth";l.new(attr.outputs["Color"],bs.inputs["Base Color"])
    # Fine surface shading only. Depth and shoreline are authored by geometry.
    co=n.new("ShaderNodeTexCoord");v=n.new("ShaderNodeVectorMath");v.operation="MULTIPLY";v.inputs[1].default_value=(.48,2.5,1);l.new(co.outputs["Object"],v.inputs[0])
    noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=3.2;noise.inputs["Detail"].default_value=2;l.new(v.outputs[0],noise.inputs["Vector"])
    bu=n.new("ShaderNodeBump");bu.inputs["Strength"].default_value=.16;bu.inputs["Distance"].default_value=.038;l.new(noise.outputs["Fac"],bu.inputs["Height"]);l.new(bu.outputs["Normal"],bs.inputs["Normal"])
    V=[];C=[];F=[];nseg=180;bands=12
    for i in range(nseg+1):
        x=-32+64*i/nseg;center=.75*math.sin(x*.44)+.13*x;w=2.2+.35*math.sin(x*.43)
        for j in range(bands+1):
            t=-1+2*j/bands;y=center+t*(w+.48);V.append((x,y,-.31))
            depth=smooth((1-abs(t))/.77);sh=srgb((119,186,147));de=srgb((27,105,111))
            C.append(tuple(a*(1-depth)+b*depth for a,b in zip(sh,de))+(1,))
    for i in range(nseg):
        for j in range(bands):
            a=i*(bands+1)+j;F.append((a,a+bands+1,a+bands+2,a+1))
    me=bpy.data.meshes.new("Continuous tapered creek");me.from_pydata(V,[],F);me.update();me.materials.append(m);o=link(bpy.data.objects.new("Shallow jade water",me))
    col=me.color_attributes.new(name="WaterDepth",type="FLOAT_COLOR",domain="POINT")
    for i,c in enumerate(C):col.data[i].color=c
    for p in me.polygons:p.use_smooth=True
    # Curved, discontinuous edge glints and subtle flow lines are distinct
    # geometry; no repeated white dot pattern.
    lines=Batch("Brook broken edge and flow ribbons");rng=random.Random(742)
    for j in range(54):
        x=rng.uniform(-15,15);side=1 if j%2 else -1;w=2.2+.35*math.sin(x*.43)
        f=side*(.75+.13*rng.random()) if j%3 else rng.uniform(-.48,.48)
        L=rng.uniform(.23,.75);pts=[]
        for k in range(9):
            xx=x+L*k/8;yy=.75*math.sin(xx*.44)+.13*xx+f*(2.2+.35*math.sin(xx*.43))+.028*math.sin(k*.45)
            pts.append((xx,yy,-.304))
        lines.tube(pts,[.006+.007*math.sin(math.pi*k/8) for k in range(9)],"water_rim" if j%4 else "water_glint",5)
    lines.finish()
    for i,x in enumerate((-9,-6.8,-4,-2.8,.6,2.9,5.8,8.4,10.5)):
        cy=.75*math.sin(x*.44)+.13*x;side=(-1 if i%2 else 1);w=2.2+.35*math.sin(x*.43)
        source_model("rock_moss_set_01",i,(x,cy+side*(w*.82),-.48),.72+.17*(i%3),i*.7)
        source_model("fern_02",i,(x+.38,cy+side*(w+.56),-.035),.66+.1*(i%3),i*1.3)
# Extract complete standalone assets from the known PXT06 batched geometry.
# Source face positions are world coordinates; transform each independent
# asset to its own origin; never append old scene/camera/game world.
def arch_asset(name,center,place,ru,rv,parts,scale=1):
    collection(name,"architecture",place)
    U,V,z=center;origin=Vector(((U-768)/50+(V-512)/26,(U-768)/50-(V-512)/26,z))
    convert={"carved sandstone":"bank","old stone steps":"stone","red lacquer wood":"red","dark timber":"timber","bridge timber":"timber","jade glaze":"jade","jade glaze light":"jade_lit","jade glaze dark":"jade_dark","antique gold":"gold","vermilion":"red","paper lantern":"paper"}
    total=0
    for key in parts:
        src=libmeshes[key];verts=[];faces=[];face_mats=[];sm=[];lookup={}
        for f in src.polygons:
            u=768+25*(f.center.x+f.center.y);v=512+13*(f.center.x-f.center.y)
            if abs(u-U)>ru or abs(v-V)>rv:continue
            inds=[]
            for i in f.vertices:
                if i not in lookup:lookup[i]=len(verts);verts.append(Vector(place)+(src.vertices[i].co-origin)*scale)
                inds.append(lookup[i])
            faces.append(tuple(inds));sm.append(f.use_smooth);old=src.materials[f.material_index].name
            face_mats.append(convert.get(old,convert.get(old.split(".")[0],"stone")))
        if not faces:continue
        me=bpy.data.meshes.new(name+"_"+key);me.from_pydata(verts,[],faces);me.update();o=link(bpy.data.objects.new(me.name,me));names=list(dict.fromkeys(face_mats))
        for n in names:me.materials.append(M[n])
        idx={n:i for i,n in enumerate(names)}
        for i,f in enumerate(me.polygons):f.material_index=idx[face_mats[i]];f.use_smooth=sm[i]
        if "timber" in key:
            mod=o.modifiers.new("crafted edges","BEVEL");mod.width=.018;mod.segments=2;mod.limit_method="ANGLE";mod.angle_limit=.6
        total+=len(faces)
    assert total>100,(name,total)
    counts[name]=total
def lantern(p,name="AG05_LANTERN"):
    collection(name,"lantern",p);b=Batch(name+"_stone_and_bronze");p=Vector(p)
    for z,size in [(0.08,(.52,.52,.16)),(.20,(.39,.39,.12)),(.48,(.20,.20,.46)),(.75,(.37,.37,.13))]:b.box(p+Vector((0,0,z)),size,"stone")
    b.box(p+Vector((0,0,.94)),(.29,.29,.28),"paper")
    for x in (-.17,.17):
        for y in (-.17,.17):b.box(p+Vector((x,y,.94)),(.055,.055,.34),"gold_dark")
    b.box(p+Vector((0,0,1.12)),(.48,.48,.10),"jade_dark")
    b.box(p+Vector((0,0,1.20)),(.34,.34,.09),"jade")
    b.tube([p+Vector((0,0,1.23)),p+Vector((0,0,1.36))],[.065,.025],"gold",10);b.finish(.015)
def stela(p):
    collection("AG05_STELA","stone_marker",p);b=Batch("Carved stela and gilt relief");p=Vector(p)
    b.box(p+Vector((0,0,.12)),(.95,.72,.24),"stone");b.box(p+Vector((0,0,.31)),(.72,.55,.16),"bank")
    b.box(p+Vector((0,0,.95)),(.52,.26,1.15),"stone");b.box(p+Vector((0,0,1.60)),(.65,.36,.13),"bank")
    for z in (.57,.92,1.27):
        for x in (-.14,.14):b.box(p+Vector((x,-.145,z)),(.08,.036,.15),"gold_dark",0)
        b.box(p+Vector((0,-.148,z)),(.28,.036,.06),"gold_dark")
    b.finish(.022)
def architecture():
    arch_asset("AG05_PAVILION",(850,410,.73),point(0,0),150,100,arch_names)
    arch_asset("AG05_BRIDGE",(320,604,.70),point(315,75),158,105,(arch_names[0],arch_names[2]),.92)
    lantern(point(-235,55));stela(point(-310,-85))
if group=="AG01":
    patch("ground")
    # Four named material modules and small real transition samples, not a map.
    for i,(name,u,v) in enumerate([("meadow",-330,-120),("forest",-110,-120),("path",110,-120),("stone",330,-120)]):
        collection("AG01_"+name.upper(),"material_sample");b=Batch(name+" swatch");p=point(u,v,.035);b.box(p,(2.9,2.5,.08),name);b.finish(.015)
    for i,(u,v) in enumerate([(-160,100),(-75,118),(80,92),(180,140)]):grass_tufts("AG01_EDGE_"+str(i),point(u,v),.9,710+i,14)
elif group=="AG02":
    patch("rocks");rock_set()
elif group=="AG03":
    patch("vegetation");bamboo("AG03_BAMBOO_FULL",point(0,0),1.05,0);bamboo("AG03_BAMBOO_YOUNG",point(-290,70),.70,1);bamboo("AG03_BAMBOO_LEAN",point(270,-45),.91,2)
    blossom(point(350,110),.87)
    collection("AG03_UNDERSTORY","fern_shrub_library")
    for i,(aid,u,v,s) in enumerate([("fern_02",-170,130,1.2),("shrub_02",-75,130,1.0),("weed_plant_02",90,135,1.05),("fern_02",180,120,1.1)]):source_model(aid,i,point(u,v),s,.8*i)
    for i,(u,v) in enumerate([(-220,110),(-110,115),(130,115),(220,110)]):grass_tufts("AG03_TUFT_"+str(i),point(u,v),1.0,730+i)
elif group=="AG04":
    patch("water");make_water()
elif group=="AG05":
    patch("architecture");architecture()
else:
    # Same compact asset display in A/B/C, not the R1 map.
    patch("lighting");arch_asset("AG06_PAVILION",(850,410,.73),point(0,0),150,100,arch_names,.88)
    bamboo("AG06_BAMBOO",point(-235,5),.80,0)
    collection("AG06_ROCK","rock_sample");source_model("rock_moss_set_01",1,point(235,55),2.6,.9)
    lantern(point(165,100),"AG06_LANTERN")
# Deliberate lighting variants, identical camera and geometry. 25:13 exact
# projection, enough real source resolution for 240% Godot texture view.
s=bpy.context.scene;s.render.engine="CYCLES";s.cycles.device="CPU";s.cycles.samples=24;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.05;s.cycles.use_denoising=True;s.cycles.max_bounces=5
s.render.threads_mode="FIXED";s.render.threads=4;s.render.resolution_x=W*3;s.render.resolution_y=H*3;s.render.resolution_percentage=100
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB";s.render.film_transparent=False
s.view_settings.view_transform="Standard";s.view_settings.exposure=.08
mood=group[-1] if group.startswith("AG06") else "A"
settings={"A":((.74,.87,1),.62,(1,.91,.76),2.35,8),"B":((.64,.88,.90),.84,(.96,1,.86),1.65,13),"C":((.73,.81,1),.80,(1,.79,.58),1.92,16)}
sky,strength,suncol,energy,angle=settings[mood]
s.world=bpy.data.worlds.new("Studio "+mood);s.world.use_nodes=True;bg=s.world.node_tree.nodes["Background"];bg.inputs["Color"].default_value=(*sky,1);bg.inputs["Strength"].default_value=strength
sun=bpy.data.lights.new("Directed key "+mood,"SUN");sun.color=suncol;sun.energy=energy;sun.angle=math.radians(angle)
lamp=bpy.data.objects.new(sun.name,sun);s.collection.objects.link(lamp);lamp.rotation_euler=(-Vector((-.55,-.39,.74))).to_track_quat("-Z","Y").to_euler()
el=math.asin(26/50);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
cd=bpy.data.cameras.new("PXT07 exact 25:13");cd.type="ORTHO";cd.ortho_scale=W*2/(50*math.sqrt(2));cd.clip_end=300
cam=bpy.data.objects.new(cd.name,cd);s.collection.objects.link(cam);cam.location=60*direction;cam.rotation_euler=(-direction).to_track_quat("-Z","Y").to_euler();s.camera=cam;bpy.context.view_layer.update()
def screen(p):
    q=world_to_camera_view(s,cam,Vector(p));return q.x*W,(1-q.y)*H
a=screen((0,0,0));b=screen((1,0,0));assert abs(a[0]-W/2)<.015 and abs(a[1]-H/2)<.015 and abs(b[0]-a[0]-25)<.015 and abs(b[1]-a[1]-13)<.015
assert len(assets)>=2 and all(o.type!="MESH" or len(o.data.polygons)>0 for o in s.objects)
bpy.ops.file.pack_all()
s.render.filepath=str(out/"studio.png");bpy.ops.wm.save_as_mainfile(filepath=str(out/"studio.blend"));bpy.ops.render.render(write_still=True)
receipt={"revision":"PXT07_TOTAL_ASSET_PRODUCTION","group":group,"art_only":True,"physical_activation":False,"map_composition":False,"approval":"PENDING_VISUAL","source_blend_sha256":sha(source),"audit_sha256":sha(audit_dir/"audit.json"),"assets":assets,"counts":counts,"mesh_objects":sum(o.type=="MESH" for o in s.objects),"studio_sha256":sha(out/"studio.png"),"blend_sha256":sha(out/"studio.blend"),"dimensions":[W,H],"bake_scale":3,"focus":[640,300] if group!="AG04" else [640,360],"mood":mood}
(out/"receipt.json").write_text(json.dumps(receipt,indent=2));print("PXT07_STUDIO",group,len(assets),receipt["mesh_objects"],flush=True)
