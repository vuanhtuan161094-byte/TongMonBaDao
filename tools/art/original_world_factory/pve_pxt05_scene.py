"""PXT05: editable original R1 environment. All props are new solid art geometry.
No legacy atlases, no gameplay objects, no AI imagery.
"""
import sys,json,math,random,hashlib
from pathlib import Path
import bpy,numpy as np
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
sys.path.insert(0,str(Path(__file__).resolve().parent))
from pve_pxt05_author import W,H,X0,Y0,STEP,NX,NY,K,D,BROOK,SCENIC,creek,sample,path_field,sha
from pve_pxt05_surface import finish_materials, finish_water
out=Path(sys.argv[sys.argv.index("--")+1]).resolve()
rec=json.loads((out/"source.json").read_text())
assert not rec["physical_activation"] and rec["pigment_sha256"]==sha(out/"pigment.png") and rec["relief_sha256"]==sha(out/"relief.npz")
bed=np.load(out/"relief.npz")["bed"]
bpy.ops.wm.read_factory_settings(use_empty=True)
rng=random.Random(51401);T=math.tau
def xyz(u,v,z=None):
    return Vector(((u-W/2)/50+(v-H/2)/26,(u-W/2)/50-(v-H/2)/26,float(sample(bed,u,v)) if z is None else z))
def uv(p):return W/2+25*(p.x+p.y),H/2+13*(p.x-p.y)
def ground(x,y):
    u,v=uv(Vector((x,y,0)));return float(sample(bed,u,v))
M={}
def mat(name,c,rough=.78,metal=0):
    m=bpy.data.materials.new(name);m.diffuse_color=(*c,1);m.use_nodes=True
    n=m.node_tree.nodes.get("Principled BSDF");n.inputs["Base Color"].default_value=(*c,1);n.inputs["Roughness"].default_value=rough;n.inputs["Metallic"].default_value=metal;M[name]=m;return m
palette={
"stone_dark":(.13,.19,.16),"stone_mid":(.28,.35,.29),"stone_light":(.43,.47,.37),"moss":(.17,.30,.085),
"jade_dark":(.035,.16,.14),"jade":(.055,.29,.235),"jade_light":(.10,.40,.31),"gold":(.63,.36,.09),
"wood_dark":(.14,.057,.028),"wood":(.35,.115,.055),"wood_light":(.48,.20,.075),"plaster":(.67,.57,.38),
"bamboo_dark":(.10,.22,.065),"bamboo":(.22,.40,.105),"bamboo_gold":(.48,.47,.14),
"leaf_deep":(.055,.19,.085),"leaf_mid":(.12,.36,.105),"leaf_lit":(.30,.48,.12),"leaf_gold":(.52,.52,.13),
"fern":(.16,.34,.09),"grass":(.29,.43,.12),"flower":(.89,.70,.36),"petal":(.65,.22,.30),"petal_light":(.92,.49,.46),
"lantern":(.93,.37,.07),"water_deep":(.025,.21,.23),"water_mid":(.055,.34,.32),"water_shallow":(.16,.43,.32),"foam":(.50,.77,.62)}
for n,c in palette.items():mat(n,c,.28 if n.startswith("water") else .70,.08 if n=="gold" else 0)
finish_materials(M,palette)
# Each batch is one mesh with intentional per-face palette, not thousands of duplicated objects.
class Batch:
    def __init__(self,name):self.name=name;self.v=[];self.f=[];self.ids=[];self.s=[]
    def add(self,v,f,m,s=False):
        k=len(self.v);self.v.extend([tuple(x) for x in v]);self.f.extend([tuple(k+i for i in q) for q in f]);self.ids.extend([m]*len(f));self.s.extend([s]*len(f))
    def tube(self,pts,radii,m,n=7):
        pts=[Vector(p) for p in pts];v=[]
        for i,p in enumerate(pts):
            t=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
            a=t.cross(Vector((0,0,1)))
            if a.length<.01:a=t.cross(Vector((1,0,0)))
            a.normalize();b=t.cross(a).normalized()
            for j in range(n):v.append(p+radii[i]*(a*math.cos(T*j/n)+b*math.sin(T*j/n)))
        f=[tuple(reversed(range(n)))]
        for i in range(len(pts)-1):
            for j in range(n):f.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
        f.append(tuple(range((len(pts)-1)*n,len(pts)*n)));self.add(v,f,m,True)
    def leaf(self,start,tip,width,m):
        a,b=Vector(start),Vector(tip);t=b-a
        side=t.cross(Vector((0,0,1)))
        if side.length<.001:side=Vector((1,0,0))
        side.normalize();mid=a+t*.44;ridge=mid+Vector((0,0,width*.20))
        self.add([a,mid+side*width,ridge,mid-side*width,b],[(0,1,2),(0,2,3),(1,4,2),(2,4,3)],m)
    def box(self,c,size,m,angle=0):
        x,y,z=c;a,b,d=[q*.5 for q in size];cs,sn=math.cos(angle),math.sin(angle)
        v=[(x+cs*i-sn*j,y+sn*i+cs*j,z+k) for k in (-d,d) for i,j in [(-a,-b),(a,-b),(a,b),(-a,b)]]
        self.add(v,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],m)
    def finish(self):
        if not self.f:return None
        me=bpy.data.meshes.new(self.name);me.from_pydata(self.v,[],self.f);me.update()
        obj=bpy.data.objects.new(self.name,me);bpy.context.collection.objects.link(obj)
        names=list(dict.fromkeys(self.ids))
        for m in names:me.materials.append(M[m])
        index={m:i for i,m in enumerate(names)}
        for i,p in enumerate(me.polygons):p.material_index=index[self.ids[i]];p.use_smooth=self.s[i]
        return obj
# New terrain mesh and original UV pigment.
verts=[xyz(X0+i*STEP,Y0+j*STEP,float(bed[j,i])) for j in range(NY) for i in range(NX)]
faces=[]
for j in range(NY-1):
    for i in range(NX-1):
        a=j*NX+i;b=a+1;c=a+NX;d=c+1;faces.extend([(a,c,b),(b,c,d)])
me=bpy.data.meshes.new("R1 new sculpted ground");me.from_pydata(verts,[],faces);me.update()
obj=bpy.data.objects.new("EA01 EA02 new field",me);bpy.context.collection.objects.link(obj)
assert all(p.normal.z>0 for p in me.polygons)
uvs=me.uv_layers.new()
for loop in me.loops:
    j,i=divmod(loop.vertex_index,NX);uvs.data[loop.index].uv=(i/(NX-1),1-j/(NY-1))
for p in me.polygons:p.use_smooth=True
m=mat("ground_pigment",(.3,.4,.2),.93);me.materials.append(m);n=m.node_tree.nodes;l=m.node_tree.links;bs=n.get("Principled BSDF")
tex=n.new("ShaderNodeTexImage");tex.image=bpy.data.images.load(str(out/"pigment.png"));tex.image.pack();l.new(tex.outputs["Color"],bs.inputs["Base Color"])
noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=11;noise.inputs["Detail"].default_value=3
coord=n.new("ShaderNodeTexCoord");l.new(coord.outputs["Object"],noise.inputs["Vector"])
bump=n.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.22;bump.inputs["Distance"].default_value=.045;l.new(noise.outputs["Fac"],bump.inputs["Height"]);l.new(bump.outputs["Normal"],bs.inputs["Normal"])
# Continuous creek mesh, visibly different depth bands, irregular banks and small highlights.
water=Batch("EA04 stream surface and shoals");ripples=Batch("EA04 flowing water highlights")
for i in range(len(BROOK)-1):
    ax,ay,_=BROOK[i];bx,by,_=BROOK[i+1];N=max(2,round(math.hypot(bx-ax,by-ay)/8))
    def wpoint(t,k):
        v=ay+(by-ay)*t;u=ax+(bx-ax)*t;return xyz(u+k*(float(creek(v))+24),v,.555)
    ks=[-1,-.78,-.56,-.32,0,.32,.56,.78,1]
    for j in range(N):
        for k in range(len(ks)-1):
            p=[wpoint(j/N,ks[k]),wpoint(j/N,ks[k+1]),wpoint((j+1)/N,ks[k+1]),wpoint((j+1)/N,ks[k])]
            water.add(p,[(0,3,2,1)],"water_mid",True)
        if rng.random()<.46:
            t=(j+.5)/N;k=rng.uniform(-.40,.20);span=rng.uniform(.10,.27)
            pts=[]
            for h0 in range(6):
                q=h0/5;pt=wpoint(min(1,t+.017*math.sin(q*math.pi)),k+span*q)
                pt.z+=.003;pts.append(pt)
            ripples.tube(pts,[.006,.013,.015,.014,.009,.004],"foam",5)
stream=water.finish();ripples.finish()
# Interpolate depth across adjacent water faces instead of visible hard color bands.
river=mat("river_continuous_depth",(.055,.34,.32),.27)
stream.data.materials.clear();stream.data.materials.append(river)
for poly in stream.data.polygons:poly.material_index=0
attr=stream.data.color_attributes.new(name="RiverDepth",type="FLOAT_COLOR",domain="POINT")
for i,vertex in enumerate(stream.data.vertices):
    u,v=uv(vertex.co)
    rd=float(path_field(np.array(u),np.array(v),BROOK)[0])
    t=min(1,max(0,(rd/float(creek(v))-.15)/.85))
    t=t*t*(3-2*t)
    deep=palette["water_deep"];shallow=palette["water_shallow"]
    attr.data[i].color=tuple(a*(1-t)+b*t for a,b in zip(deep,shallow))+(1,)
nodes=river.node_tree.nodes;links=river.node_tree.links
vc=nodes.new("ShaderNodeVertexColor");vc.layer_name="RiverDepth"
bs=nodes.get("Principled BSDF");links.new(vc.outputs["Color"],bs.inputs["Base Color"])
waternoise=nodes.new("ShaderNodeTexNoise");waternoise.inputs["Scale"].default_value=24;waternoise.inputs["Detail"].default_value=2
wbump=nodes.new("ShaderNodeBump");wbump.inputs["Strength"].default_value=.13;wbump.inputs["Distance"].default_value=.018
links.new(waternoise.outputs["Fac"],wbump.inputs["Height"]);links.new(wbump.outputs["Normal"],bs.inputs["Normal"])
finish_water(river,vc,wbump)
# Ecology follows the original path and open field reserves, not a regular grid.
def safe(u,v,margin=0):
    if not (40<u<W-40 and 60<v<H+45):return False
    pd,_=path_field(np.array(u),np.array(v),D["path"]);bd,_=path_field(np.array(u),np.array(v),D["branch"]);rd,_=path_field(np.array(u),np.array(v),BROOK)
    if pd<52+margin or bd<29+margin or rd<max(30,33+margin):return False
    for cx,cy,rx,ry,_ in (D["clear"],D["extra"]):
        if ((u-cx)/(rx+margin))**2+((v-cy)/(ry+margin))**2<1:return False
    return not any(math.hypot(u-a,v-b)<rad*.70+margin for _,a,b,rad in SCENIC[1])
trunks=Batch("EA03 bamboo segmented culms and woody branches");leaves=Batch("EA03 individually shaped bamboo foliage");rocks=Batch("EA02 weathered striated rock formations");floor=Batch("EA03 woodland undergrowth");petals=Batch("EA03 blossom accent canopy")
occupied=[];counts=dict(bamboo_clumps=0,bamboo_culms=0,rock_formations=0,fern_clumps=0,flower_clumps=0,blossom_trees=0,architecture=0)
def claim(u,v,rad):
    if not safe(u,v,rad*.4) or any(math.hypot(u-a,(v-b)*1.35)<rad+r for a,b,r in occupied):return False
    occupied.append((u,v,rad));return True
def bamboo(u,v,scale):
    p=xyz(u,v)
    for j in range(rng.randint(7,13)):
        a=j*2.399;rad=math.sqrt(rng.random())*.68*scale
        b=p+Vector((rad*math.cos(a),rad*math.sin(a),0));b.z=ground(b.x,b.y)-.035
        h=rng.uniform(2.6,5.6)*scale;lean=Vector((rng.uniform(-.65,.65),rng.uniform(-.65,.65),0))*scale
        r=rng.uniform(.038,.071)*scale;n=rng.randint(7,10)
        stem="bamboo_gold" if j%4==0 else ("bamboo_dark" if j%3==0 else "bamboo")
        def pt(t):return b+lean*t*t+Vector((0,0,h*t))
        for k in range(n):
            t0=k/n;t1=(k+1)/n;rr=r*(1-.45*t0)
            trunks.tube([pt(t0),pt(t1)],[rr,rr*.94],stem,7)
            trunks.tube([pt(t1-.014),pt(t1)],[rr*1.19,rr*1.14],"bamboo_gold" if j%4==0 else "bamboo_dark",7)
        for k in range(7):
            a0=a+k*2.399+rng.uniform(-.45,.45);t=rng.uniform(.54,.98);start=pt(t);L=rng.uniform(.55,1.18)*scale
            mid=start+Vector((L*.42*math.cos(a0),L*.42*math.sin(a0),.18*scale))
            tip=start+Vector((L*math.cos(a0),L*math.sin(a0),rng.uniform(.06,.29)*scale))
            trunks.tube([start,mid,tip],[r*.34,r*.20,.006],stem,5)
            for l0 in range(10):
                a1=a0+(-1 if l0%2 else 1)*rng.uniform(.35,1.3)
                base=mid.lerp(tip,l0/10)
                length=rng.uniform(.20,.43)*scale
                end=base+Vector((length*math.cos(a1),length*math.sin(a1),rng.uniform(-.14,.16)*scale))
                leaves.leaf(base,end,length*.17,("leaf_deep","leaf_mid","leaf_mid","leaf_lit","leaf_mid","leaf_gold")[(j+k+l0)%6])
        counts["bamboo_culms"]+=1
    counts["bamboo_clumps"]+=1
def rock(u,v,s):
    # Connected weathered strata with a rounded silhouette. One material per
    # whole stone; mineral/moss color comes from its world-space shader.
    p=xyz(u,v);a0=rng.random()*T
    for j in range(rng.randint(2,4)):
        a=a0+j*2.399;q=rng.uniform(.08,.65)*s;b=p+Vector((q*math.cos(a),q*math.sin(a),0));b.z=ground(b.x,b.y)-.10
        rad=rng.uniform(.46,1.10)*s;h=rng.uniform(.38,1.32)*s;n=20;vtx=[]
        phase=rng.uniform(0,T);phase2=rng.uniform(0,T)
        rings=(0,.07,.19,.31,.44,.56,.68,.78,.87,.94,.985)
        taper=(.69,.91,1.02,1.01,.93,.89,.78,.70,.56,.39,.17)
        for k,t in enumerate(rings):
            for i in range(n):
                th=a+i*T/n
                profile=1+.12*math.sin(th*3+phase)+.07*math.cos(th*5+phase2)+.035*math.sin(th*8+k*.76)
                rr=rad*taper[k]*profile
                layer=.055*math.sin(th*2+phase+t*2.3)+.021*math.sin(th*7+phase2)
                vtx.append(b+Vector((rr*math.cos(th)+.12*t,rr*.74*math.sin(th)-.09*t,h*(t+layer))))
        vtx.append(b+Vector((.12,-.09,h)))
        f=[tuple(reversed(range(n)))]
        f += [(k*n+i,k*n+(i+1)%n,(k+1)*n+(i+1)%n,(k+1)*n+i) for k in range(len(rings)-1) for i in range(n)]
        cap=len(vtx)-1;base=(len(rings)-1)*n
        f += [(base+i,base+(i+1)%n,cap) for i in range(n)]
        rocks.add(vtx,f,"stone_mid" if j%3 else "stone_dark",True)
    counts["rock_formations"]+=1
for cx,cy,rx,ry,n,_ in D["clusters"]:
    got=0
    for i in range(n*55):
        if got>=n:break
        a=rng.random()*T;rr=math.sqrt(rng.random());u=cx+rx*rr*math.cos(a);v=cy+ry*rr*math.sin(a)
        s=rng.uniform(.69,1.16)
        if not claim(u,v,17*s):continue
        if got%4==1:rock(u,v,s)
        else:bamboo(u,v,s)
        got+=1
# Shore rocks are positioned at the actual wet-bank edge, not in the open route.
for u0,v0,_ in BROOK[1:-1]:
    for side in (-1,1):
        v=v0+rng.uniform(-17,17);u=u0+side*(float(creek(v))+15)
        pd,_=path_field(np.array(u),np.array(v),D["path"])
        if not (35<u<W-35 and 70<v<H-40) or pd<75:continue
        if rng.random()<.70:
            rock(u,v,rng.uniform(.24,.46));occupied.append((u,v,8))
# Low living edges, broad fronds and flower colonies; leave center readable for combat.
for i in range(8500):
    u=rng.uniform(25,W-25);v=rng.uniform(35,H+20)
    if not safe(u,v,-17):continue
    pd,_=path_field(np.array(u),np.array(v),D["path"])
    if pd>145 and rng.random()<.65:continue
    patch=.5+.5*math.sin(u*.047+math.sin(v*.031)*2)*math.cos(v*.039+math.sin(u*.019))
    if rng.random()>.33+.67*patch:continue
    p=xyz(u,v);s=rng.uniform(.55,1.3)
    if i%7==0:
        for j in range(6):
            a=j*T/6+rng.uniform(-.3,.3);L=rng.uniform(.25,.51)*s;tip=p+Vector((L*math.cos(a),L*math.sin(a),L*.55))
            floor.leaf(p,tip,L*.075,"fern")
            for k in range(1,6):
                q=p.lerp(tip,k/7)
                for side in (-1,1):
                    b=a+side*.9;ll=L*.27*(1-k/8);floor.leaf(q,q+Vector((ll*math.cos(b),ll*math.sin(b),.035)),ll*.24,"leaf_lit" if k%2 else "leaf_mid")
        counts["fern_clumps"]+=1
    else:
        for j in range(5):
            a=rng.random()*T;L=rng.uniform(.10,.30)*s
            floor.leaf(p,p+Vector((L*.6*math.cos(a),L*.6*math.sin(a),L)),L*.12,"grass" if j%2 else "leaf_mid")
    if i%13==0:
        q=p+Vector((.02,.02,.24*s));floor.tube([p,q],[.009,.005],"bamboo_dark",5)
        for j in range(5):
            a=j*T/5;floor.leaf(q,q+Vector((.067*s*math.cos(a),.067*s*math.sin(a),.016)),.028*s,"flower")
        counts["flower_clumps"]+=1
# One distinct flowering tree at shrine edge with a branching silhouette.
p=xyz(1148,355);h=3.7
trunks.tube([p,p+Vector((.24,-.16,1.2)),p+Vector((-.14,.16,2.3)),p+Vector((.24,.05,h))],[.22,.16,.095,.035],"wood_dark",11)
for j in range(15):
    a=j*2.399;L=rng.uniform(.75,1.65);start=p+Vector((.06,0,rng.uniform(1.7,2.95)))
    end=start+Vector((L*math.cos(a),L*math.sin(a),rng.uniform(.38,.92)));mid=start.lerp(end,.52)+Vector((0,0,.10))
    trunks.tube([start,mid,end],[.055,.029,.007],"wood",7)
    for k in range(18):
        q=mid.lerp(end,rng.random())+Vector((rng.uniform(-.27,.27),rng.uniform(-.27,.27),rng.uniform(-.16,.16)))
        for t in range(5):
            b=t*T/5;petals.leaf(q,q+Vector((.088*math.cos(b),.088*math.sin(b),.035)),.042,"petal_light" if k%3 else "petal")
counts["blossom_trees"]=1
for batch in (trunks,leaves,rocks,floor,petals):batch.finish()
# EA05 new pavilion: separate stone courses, red timber, dougong, curved glazed roof
# and hand-built lattice/rail ornaments. The bridge is an arched timber crossing.
arch=Batch("EA05 sanctuary timber stone and lattice");roof=Batch("EA05 curved overlapping glazed tiles")
def local(origin,p,angle=0):
    x,y,z=p;c,s=math.cos(angle),math.sin(angle);return origin+Vector((c*x-s*y,s*x+c*y,z))
def box(o,p,size,m,a=0):arch.box(local(o,p,a),size,m,a)
def tube(o,pts,r,m,a=0,n=8):arch.tube([local(o,p,a) for p in pts],r,m,n)
o=xyz(850,410)
# Each stone tier is separate, with slightly inset courses, real joints and
# a continuous flight of stairs. No coincident side faces.
for j in range(3):
    w=3.6-j*.24;d=2.9-j*.19;z=.045+j*.15
    box(o,(0,0,z),(w,d,.146),"stone_mid" if j%2 else "stone_light")
    for side in (-1,1):
        for k in range(7):
            x=-w/2+(k+.5)*w/7
            box(o,(x,side*(d/2+.007),z),(w/7-.025,.055,.108),"stone_mid")
for j in range(4):
    # width and bottom level vary to avoid overlapping coplanar side faces
    z=.31-j*.070
    box(o,(0,-1.52-j*.245,z),(2.10+j*.045,.241,.15),"stone_light")
    for x in (-1.0,1.0):
        box(o,(x,-1.52-j*.245,z+.048),(.10,.234,.052),"stone_mid")
for ix in range(7):
    for iy in range(5):
        box(o,(-1.42+(ix+.5)*2.84/7,-1.03+(iy+.5)*2.06/5,.431),(2.84/7-.022,2.06/5-.021,.035),"stone_mid" if (ix+iy)%5==0 else "stone_light")
for x in (-1.28,1.28):
    for y in (-.96,.96):
        box(o,(x,y,.47),(.38,.38,.18),"stone_light")
        tube(o,[(x,y,.53),(x,y,2.65)],[.105,.095],"wood",n=12)
        for z in (.63,2.31,2.51):box(o,(x,y,z),(.24,.24,.085),"gold")
        for z,l0 in [(2.40,.38),(2.52,.54),(2.64,.68)]:
            box(o,(x,y,z),(l0,.16,.115),"wood_light");box(o,(x,y,z),(.16,l0,.115),"wood")
for y in (-.96,.96):
    box(o,(0,y,2.43),(2.79,.18,.20),"wood_dark")
    box(o,(0,y,2.58),(2.86,.20,.10),"wood_light")
for x in (-1.28,1.28):box(o,(x,0,2.53),(.18,2.20,.19),"wood_dark")
for y in (.95,):
    for x in np.linspace(-1.15,1.15,13):box(o,(float(x),y,1.27),(.053,.075,1.27),"wood_light")
    for z in (.69,1.26,1.91):box(o,(0,y,z),(2.55,.10,.075),"wood_dark")
for x in (-1.28,1.28):
    for y in np.linspace(-.84,.84,8):box(o,(x,float(y),.96),(.075,.068,.64),"wood")
    for z in (.65,1.28):box(o,(x,0,z),(.10,1.90,.10),"wood_light")
# Barrel-shaped double roof panels with upturned eaves; individual ridges provide
# real tile silhouettes and highlight rather than a flat single-color roof.
def roof_point(x,t,side):
    yy=side*1.55*t;zz=3.52-.90*t+.22*t**5+.31*(abs(x)/2.04)**5*t**3
    return local(o,(x,yy,zz))
for side in (-1,1):
    for j in range(34):
        x=-2.04+j*4.08/34;xx=x+4.08/34
        for k in range(10):
            a=k/10;b=(k+1)/10
            roof.add([roof_point(x,a,side),roof_point(xx,a,side),roof_point(xx,b,side),roof_point(x,b,side)],[(0,1,2,3)],"jade" if (j+k)%5 else "jade_light",True)
        roof.tube([roof_point(x,k/10,side)+Vector((0,0,.032)) for k in range(11)],[.033]*11,"jade_light" if j%4==0 else "jade_dark",6)
    roof.tube([roof_point(-2.04+j*4.08/24,1,side) for j in range(25)],[.08]*25,"jade_dark",8)
roof.tube([local(o,(-2.12+j*4.24/22,0,3.60+.18*(abs(-2.12+j*4.24/22)/2.12)**4)) for j in range(23)],[.09]*23,"jade_light",10)
for x in (-1.02,1.02):
    tube(o,[(x,-1.05,2.55),(x,-1.05,2.22)],[.012,.012],"gold",5)
    tube(o,[(x,-1.05,2.20),(x,-1.05,2.12),(x,-1.05,1.94),(x,-1.05,1.87)],[.07,.14,.14,.055],"lantern",10)
    tube(o,[(x,-1.05,1.87),(x,-1.05,1.77)],[.012,.006],"gold",5)
counts["architecture"]+=1
# bridge local x runs across the creek. Footings outside bank and curved rail top.
o=xyz(344,595,.65);angle=math.pi/4
def bz(x):return .12+.44*(1-(x/2.0)**2)
for j in range(28):
    x=-1.95+j*3.90/27
    box(o,(x,0,bz(x)),(.155,1.14,.11),"wood_light" if j%3 else "wood",angle)
for y in (-.63,.63):
    for x in np.linspace(-1.9,1.9,8):
        x=float(x);tube(o,[(x,y,bz(x)),(x,y,bz(x)+.59)],[.055,.05],"wood_dark",angle,8)
        box(o,(x,y,bz(x)+.60),(.16,.16,.09),"gold",angle)
    for z in (.20,.55):
        tube(o,[(float(x),y,bz(float(x))+z) for x in np.linspace(-1.96,1.96,23)],[.046]*23,"wood",angle,8)
for x in (-1.93,1.93):box(o,(x,0,-.02),(.44,1.40,.24),"stone_mid",angle)
counts["architecture"]+=1
# Stone lanterns and an original low shrine marker; no copied props.
for u,v in [(785,430),(916,434),(1115,377),(400,620)]:
    o=xyz(u,v);box(o,(0,0,.08),(.35,.35,.16),"stone_dark");box(o,(0,0,.34),(.17,.17,.43),"stone_mid")
    box(o,(0,0,.61),(.28,.28,.12),"stone_light");box(o,(0,0,.73),(.18,.18,.15),"lantern")
    box(o,(0,0,.87),(.36,.36,.12),"stone_dark")
architecture=arch.finish();roof.finish()
bevel=architecture.modifiers.new("Weathered carved timber and masonry edges","BEVEL");bevel.width=.018;bevel.segments=2;bevel.limit_method="ANGLE";bevel.angle_limit=.6
# EA06 lighting: directional warm light and cool fill, clean antialiased bake.
s=bpy.context.scene;s.render.engine="CYCLES";s.cycles.device="CPU";s.cycles.samples=32;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.055;s.cycles.max_bounces=4;s.cycles.use_denoising=True
s.render.threads_mode="FIXED";s.render.threads=2;s.render.resolution_x=W*3;s.render.resolution_y=H*3;s.render.resolution_percentage=100
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB";s.render.film_transparent=False;s.view_settings.view_transform="Standard";s.view_settings.exposure=.05
s.world=bpy.data.worlds.new("Cool clear woodland sky");s.world.use_nodes=True;s.world.node_tree.nodes["Background"].inputs["Color"].default_value=(.71,.84,1,1);s.world.node_tree.nodes["Background"].inputs["Strength"].default_value=.55
sun=bpy.data.lights.new("Warm morning sun","SUN");sun.energy=1.90;sun.angle=math.radians(10);sun.color=(1,.94,.83)
lamp=bpy.data.objects.new("Warm morning sun",sun);s.collection.objects.link(lamp);lamp.rotation_euler=(-Vector((-.64,-.34,.69))).to_track_quat("-Z","Y").to_euler()
el=math.asin(26/50);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
camdata=bpy.data.cameras.new("Original 25:13 camera");camdata.type="ORTHO";camdata.ortho_scale=W*2/(50*math.sqrt(2));camdata.clip_end=300
cam=bpy.data.objects.new("Original 25:13 camera",camdata);s.collection.objects.link(cam);cam.location=60*direction;cam.rotation_euler=(-direction).to_track_quat("-Z","Y").to_euler();s.camera=cam;bpy.context.view_layer.update()
def screen(p):
    q=world_to_camera_view(s,cam,Vector(p));return q.x*W,(1-q.y)*H
c=screen((0,0,0));assert abs(c[0]-W/2)<.015 and abs(c[1]-H/2)<.015
assert abs(screen((1,0,0))[0]-c[0]-25)<.015 and abs(screen((1,0,0))[1]-c[1]-13)<.015
a,b=np.meshgrid(np.arange(4,W,8),np.arange(4,H,8));rd,_=path_field(a,b,BROOK);occ=rd<creek(b)+5
for u,v,r in occupied:occ|=((a-u)/(r*1.35))**2+((b-v)/(r*.72))**2<1
for _,u,v,r in SCENIC[1]:occ|=((a-u)/(r*.75))**2+((b-v)/(r*.55))**2<1
proxy=float((~occ).mean());assert proxy>=.70 and counts["bamboo_clumps"]>=12 and counts["rock_formations"]>=5
s.render.filepath=str(out/"terrain.png");bpy.ops.wm.save_as_mainfile(filepath=str(out/"terrain.blend"));bpy.ops.render.render(write_still=True)
receipt=dict(art_iteration="PXT05_R2_BLOCKER_REPAIR",art_only=True,physical_activation=False,legacy_prop_sprites=0,counts=counts,open_ground_footprint_proxy=proxy,
    mesh_objects=sum(o.type=="MESH" for o in s.objects),faces=sum(len(o.data.polygons) for o in s.objects if o.type=="MESH"),
    terrain_sha256=sha(out/"terrain.png"),blend_sha256=sha(out/"terrain.blend"),approval="PENDING_VISUAL_R1")
(out/"scene_receipt.json").write_text(json.dumps(receipt,indent=2))
print("PXT05_R1_NEW_ART",json.dumps(receipt),flush=True)
