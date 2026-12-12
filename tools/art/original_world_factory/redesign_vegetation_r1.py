#!/usr/bin/env python3
"""VEG-R3: new botanical topology, editable derivative of exact CI272 R1.
No changes to source file, placements, architecture, terrain, routes or runtime.
Actual mesh reconstruction, followed by native-camera scenery chunk renders."""
import argparse,array,hashlib,json,math,random,sys
from pathlib import Path
SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
GEOMETRY="d7537a8bdaed3b70d4d98f2a6af068dc78e7c5c60e8be03e5847f4067dc2d14a"
LIVING="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
SCHEMA="tmb.map01.vegetation_r1.candidate.v1"
KINDS={"pine","gold","blossom","white","willow","bamboo","shrub","reed","lotus","rock","lantern"}
CROPS={"scenery_1_0":"willow","scenery_2_1":"bamboo","scenery_1_2":"blossom"}
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def load(p):return json.loads(Path(p).read_text())
def dump(p,d):Path(p).write_text(json.dumps(d,indent=2,ensure_ascii=False))
def seed(s):return int(hashlib.sha256(s.encode()).hexdigest()[:16],16)
def inputs(a):
    assert sha(a.native/"world_geometry.json")==GEOMETRY
    assert sha(a.living/"complete_manifest.json")==LIVING
    g,c=load(a.native/"world_geometry.json"),load(a.living/"complete_manifest.json")
    assert g["source_blend_sha256"]==c["source_blend_sha256"]==SOURCE
    assert g["core_grid"]==[184,160] and len(g["scenery_templates"])==33
    ids={r["id"]:r for r in g["scenery_placements"]}
    assert len(ids)==825 and {r["source"]["kind"] for r in ids.values()}==KINDS
    assert sum(map(len,g["architecture"].values()))==11956
    groups={k:v for k,v in c["groups"].items() if v["kind"]=="scenery"}
    assert len(groups)==20 and sorted(i for r in groups.values() for i in r["members"])==sorted(ids)
    for k,kind in CROPS.items():
        r=groups[k]
        assert r["projection"]==[25,13] and r["pixel_scale"]==1 and r["size"][0]==r["size"][1]
        assert sha(a.living/r["file"])==r["sha256"]
        assert any(ids[i]["source"]["kind"]==kind for i in r["members"])
    return g,ids,groups
def geometry_digest(objects,include_materials=True):
    """Source-scale raw mesh topology, transforms and material assignments."""
    h=hashlib.sha256()
    for o in sorted(objects,key=lambda o:o.name):
        h.update(json.dumps([o.name,[list(row) for row in o.matrix_world],o.hide_render],separators=(",",":")).encode())
        if o.type!="MESH":continue
        me=o.data
        v=array.array("f",[0])*(len(me.vertices)*3);me.vertices.foreach_get("co",v)
        loops=array.array("i",[0])*len(me.loops);me.loops.foreach_get("vertex_index",loops)
        h.update(v.tobytes());h.update(loops.tobytes())
        h.update(str([(p.loop_start,p.loop_total) for p in me.polygons]).encode())
        if include_materials:
            h.update(str([m.name if m else None for m in me.materials]).encode())
            h.update(str([p.material_index for p in me.polygons]).encode())
    return h.hexdigest()
def limits(coords):
    return ([min(v[j] for v in coords) for j in range(3)],
            [max(v[j] for v in coords) for j in range(3)],
            max(math.hypot(v[0],v[1]) for v in coords))

# R3: entirely new indexed meshes, fitted only to old physical envelopes.
def add(a,b):return tuple(x+y for x,y in zip(a,b))
def sub(a,b):return tuple(x-y for x,y in zip(a,b))
def mul(v,s):return tuple(x*s for x in v)
def lerp(a,b,t):return add(a,mul(sub(b,a),t))
def cross(a,b):return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def length(v):return math.sqrt(sum(x*x for x in v))
def norm(v):
    q=length(v)
    return mul(v,1/q) if q>1e-10 else (0,0,1)
def radial(a,r,z):return (math.cos(a)*r,math.sin(a)*r,z)
def bezier(a,b,c,d,t):
    u=1-t
    return tuple(u*u*u*a[i]+3*u*u*t*b[i]+3*u*t*t*c[i]+t*t*t*d[i] for i in range(3))
def curve(a,b,c,d,n=7):return [bezier(a,b,c,d,i/(n-1)) for i in range(n)]

PALETTES={
    "pine":((.028,.105,.048),(.075,.195,.082),(.16,.32,.12)),
    "gold":((.35,.16,.025),(.58,.32,.045),(.78,.52,.10)),
    "blossom":((.29,.075,.115),(.55,.20,.29),(.83,.40,.49)),
    "white":((.38,.41,.30),(.73,.74,.58),(.91,.87,.72)),
    "willow":((.047,.16,.042),(.15,.32,.072),(.32,.49,.14)),
    "bamboo":((.036,.16,.055),(.10,.30,.10),(.26,.46,.15)),
    "shrub":((.024,.13,.063),(.07,.25,.095),(.18,.40,.16)),
    "reed":((.11,.23,.050),(.25,.39,.10),(.43,.56,.18)),
    "lotus":((.032,.20,.12),(.10,.36,.20),(.23,.49,.26)),
    "rock":((.15,.20,.175),(.26,.31,.255),(.39,.42,.35))}
WOOD=((.095,.047,.026),(.18,.094,.043),(.27,.15,.075))
MOSS=((.046,.13,.034),(.12,.23,.060),(.24,.35,.115))
PETAL=((.38,.08,.15),(.73,.25,.36),(.92,.57,.58))
BAMBOO=((.10,.22,.055),(.23,.38,.09),(.40,.54,.18))
GOLD=((.36,.16,.022),(.61,.34,.065),(.90,.60,.15))

class Botanical:
    def __init__(self,kind,variant):
        self.kind=kind;self.rng=random.Random(seed("botanical_r3_"+kind+"_"+str(variant)))
        self.verts=[];self.faces=[];self.shades=[]
        self.colors=tuple(PALETTES[kind])+WOOD+MOSS+PETAL+BAMBOO+GOLD
        self.stats={"stems":0,"branches":0,"leaves":0,"flowers":0,"rocks":0}
    def v(self,p):
        assert all(math.isfinite(x) for x in p)
        self.verts.append(tuple(p));return len(self.verts)-1
    def f(self,ids,shade):
        if len(set(ids))<3:return
        p=self.verts[ids[0]]
        area=sum(length(cross(sub(self.verts[ids[i]],p),sub(self.verts[ids[i+1]],p))) for i in range(1,len(ids)-1))
        if area>1e-10:self.faces.append(tuple(ids));self.shades.append(shade)
    def tube(self,points,r0,r1,base=3,sides=9):
        rows=[];prior=None
        for i,p in enumerate(points):
            t=i/(len(points)-1)
            tangent=norm(sub(points[min(i+1,len(points)-1)],points[max(i-1,0)]))
            u=norm(cross(tangent,(0,0,1))) if prior is None else norm(sub(prior,mul(tangent,sum(a*b for a,b in zip(prior,tangent)))))
            if abs(sum(a*b for a,b in zip(u,tangent)))>.99:u=norm(cross(tangent,(0,1,0)))
            v=norm(cross(tangent,u));prior=u
            radius=r0*(1-t)**1.15+r1*t
            rows.append([self.v(add(p,mul(add(mul(u,math.cos(j*2*math.pi/sides)),mul(v,math.sin(j*2*math.pi/sides))),radius*(1+.045*math.sin(j*2*math.pi/sides+i*.3))))) for j in range(sides)])
        self.f(list(reversed(rows[0])),base)
        for a,b in zip(rows,rows[1:]):
            for j in range(sides):
                shade=base+int(j in (1,2,3,4))+int(j in (2,3))
                self.f((a[j],a[(j+1)%sides],b[(j+1)%sides],b[j]),shade)
        self.f(rows[-1],base+1);self.stats["stems"]+=1
    def leaf(self,base,tip,width,camber,shade,rounded=False):
        d=norm(sub(tip,base));side=norm(cross(d,(0,0,1)))
        if abs(d[2])>.96:side=norm(cross(d,(0,1,0)))
        normal=norm(cross(side,d));normal=mul(normal,-1) if normal[2]<0 else normal
        start=self.v(base);rings=[]
        for t,w in ((.18,.52),(.40,.96),(.65,1 if rounded else .80),(.84,.72 if rounded else .43)):
            p=add(lerp(base,tip,t),mul(normal,camber*math.sin(math.pi*t)))
            rings.append([self.v(add(add(p,mul(side,s*width*w)),mul(normal,-abs(s)*camber*.33))) for s in (-1,0,1)])
        end=self.v(tip)
        self.f((start,rings[0][0],rings[0][1]),shade);self.f((start,rings[0][1],rings[0][2]),shade)
        for a,b in zip(rings,rings[1:]):
            for j in (0,1):self.f((a[j],b[j],b[j+1],a[j+1]),shade)
        self.f((rings[-1][0],end,rings[-1][1]),shade);self.f((rings[-1][1],end,rings[-1][2]),shade)
        self.stats["leaves"]+=1
    def flower(self,p,a,r):
        for j in range(5):
            t=a+j*2*math.pi/5
            self.leaf(p,add(p,radial(t,r,self.rng.uniform(.012,.026))),r*.48,r*.17,2 if j<3 else 1,True)
        self.stats["flowers"]+=1
    def spray(self,points,kind,scale=1):
        r=self.rng
        for i,p in enumerate(points[1:],1):
            t=i/(len(points)-1)
            for j in (-1,1):
                ahead=sub(points[min(i+1,len(points)-1)],points[i-1]);a=math.atan2(ahead[1],ahead[0])+j*r.uniform(.62,1.12)
                size=scale*(1.06-.43*t)*r.uniform(.78,1.22)
                if kind in ("blossom","white"):
                    self.flower(add(p,radial(a,.047*scale,.012)),a,.069*size)
                    if i%3==0:self.leaf(p,add(p,radial(a,.13*size,-.025)),.030*size,.012*size,7,True)
                elif kind=="pine":
                    for m in range(4):
                        b=a+(m-1.5)*.26
                        self.leaf(p,add(p,radial(b,.15*size,r.uniform(-.022,.026))),.015*size,.012*size,r.choices((0,1,2),(2,5,2))[0])
                else:
                    ln={"gold":.15,"willow":.15,"bamboo":.18,"shrub":.19}.get(kind,.17)*size
                    w={"gold":.065,"willow":.025,"bamboo":.032,"shrub":.055}.get(kind,.045)*size
                    dz=-.085*size if kind=="willow" else r.uniform(-.015,.045)*size
                    self.leaf(p,add(p,radial(a,ln,dz)),w,.023*size,r.choices((0,1,2),(2,5,2))[0],kind in ("gold","shrub"))
    def tree(self):
        r=self.rng;kind=self.kind;phase=r.uniform(0,2*math.pi);sign=-1 if r.random()<.5 else 1;tall=kind=="pine"
        a=(0,0,-.105);b=radial(phase,.13,.29);c=radial(phase+sign*1.1,.19,.65);d=radial(phase+sign*.9,.09,.96 if tall else .86)
        self.tube(curve(a,b,c,d,20),.085 if tall else .105,.014,3,12)
        for i in range(5):
            ang=phase+i*2*math.pi/5+r.uniform(-.20,.20)
            self.tube(curve((0,0,.15),radial(ang,.09,.07),radial(ang,.17,-.01),radial(ang,.24,-.08),6),.048,.009,3,8)
        count=12 if tall else 10
        for i in range(count):
            t=.38+.55*i/(count-1);root=bezier(a,b,c,d,t)
            angle=phase+i*2.399963+r.uniform(-.30,.30)
            span=((.95-.57*i/(count-1)) if tall else (.70+.16*math.sin(i*1.4))*(1-.27*i/(count-1)))*r.uniform(.86,1.13)
            b1=add(root,radial(angle,.20*span,.08 if i<4 else .035))
            c1=add(root,radial(angle,.68*span,.105 if kind=="willow" else .07))
            end=add(root,radial(angle,span,.13 if kind!="pine" else .052))
            self.tube(curve(root,b1,c1,end,10),.046*(1-.55*i/count),.006,3,9);self.stats["branches"]+=1
            for j in range(4):
                u=.32+.64*j/3;q=bezier(root,b1,c1,end,u)
                side=(-1 if j%2 else 1);ang=angle+side*r.uniform(.38,1.12)
                reach=r.uniform(.17,.31)*(1-.27*j/3)
                if kind=="willow":
                    fall=r.uniform(.30,.52)*(1-.32*i/count)
                    twig=curve(q,add(q,radial(ang,reach*.52,.035)),add(q,radial(ang,reach+.12,-fall*.44)),add(q,radial(ang,reach+.06,-fall)),13)
                    self.tube(twig,.009,.0018,0,6);self.spray(twig,kind,1.0)
                    for k in (4,8):
                        v=twig[k];aa=ang+side*.64;dd=r.uniform(.12,.20)
                        stem=curve(v,add(v,radial(aa,.035,-.035)),add(v,radial(aa,.075,-dd*.45)),add(v,radial(aa,.10,-dd)),6)
                        self.tube(stem,.0035,.001,0,5);self.spray(stem,kind,.70)
                else:
                    twig=curve(q,add(q,radial(ang,reach*.3,.025)),add(q,radial(ang,reach*.75,.05)),add(q,radial(ang,reach,r.uniform(.018,.075))),7)
                    self.tube(twig,.011,.0018,3,6);self.spray(twig,kind,1.14 if kind in ("gold","blossom","white") else 1)
                    for k in (3,5):
                        v=twig[k];aa=ang+(-1 if k==3 else 1)*.65
                        stem=curve(v,add(v,radial(aa,.04,.01)),add(v,radial(aa,.10,.032)),add(v,radial(aa,.16,.035)),5)
                        self.tube(stem,.004,.001,3,5);self.spray(stem,kind,.84)
    def bamboo(self):
        r=self.rng
        for i in range(7):
            ang=i*2.399963+r.uniform(-.25,.25);a=radial(ang,r.uniform(.12,.34),-.06)
            d=add(a,radial(ang,r.uniform(.10,.22),r.uniform(.76,1.0)));b=add(a,radial(ang,.05,.29));c=lerp(a,d,.68)
            self.tube(curve(a,b,c,d,18),.028,.012,12,9)
            for j in range(1,10):
                t=j/10;q=bezier(a,b,c,d,t);e=bezier(a,b,c,d,min(1,t+.009))
                self.tube([q,e],.030*(1-.30*t),.029*(1-.30*t),12,9)
                if j<4:continue
                ang2=ang+j*2.399963;span=r.uniform(.21,.39)*(1-.25*t)
                twig=curve(q,add(q,radial(ang2,.075,.027)),add(q,radial(ang2,span*.68,.095)),add(q,radial(ang2,span,.075)),8)
                self.tube(twig,.007,.001,0,6);self.spray(twig,"bamboo",1.12)
                for k in (3,6):
                    v=twig[k];aa=ang2+(-1 if k==3 else 1)*.72
                    stem=curve(v,add(v,radial(aa,.04,.015)),add(v,radial(aa,.10,.035)),add(v,radial(aa,.17,.05)),5)
                    self.tube(stem,.003,.001,0,5);self.spray(stem,"bamboo",.90)
    def shrub(self):
        r=self.rng
        for i in range(14):
            a=i*2.399963+r.uniform(-.22,.22)
            stem=curve((0,0,-.08),radial(a,.10,.25),radial(a,.35,.55),radial(a,r.uniform(.42,.80),r.uniform(.58,.97)),9)
            self.tube(stem,.018,.002,3,7);self.spray(stem,"shrub",1.2)
            for k in (4,7):
                q=stem[k];ang=a+(-1 if k==4 else 1)*.7
                self.spray(curve(q,add(q,radial(ang,.04,.03)),add(q,radial(ang,.10,.12)),add(q,radial(ang,.22,.15)),6),"shrub",1.0)
    def reed(self):
        r=self.rng
        for i in range(19):
            a=i*2.399963+r.uniform(-.14,.14);h=r.uniform(.58,1);root=radial(a,r.uniform(.01,.20),-.09)
            stem=curve(root,radial(a,.12,h*.42),radial(a,.31,h*.80),radial(a,r.uniform(.35,.80),h),12)
            rows=[]
            for j,p in enumerate(stem):
                t=j/(len(stem)-1);w=.052*(1-t)**.82+.001;side=radial(a+math.pi/2,w,0)
                rows.append([self.v(sub(p,side)),self.v(add(p,(0,0,.012*(1-t)))),self.v(add(p,side))])
            for u,v in zip(rows,rows[1:]):
                self.f((u[0],v[0],v[1],u[1]),i%3);self.f((u[1],v[1],v[2],u[2]),min(2,i%3+1))
            self.stats["leaves"]+=1
    def lotus(self):
        n=48;center=self.v((0,0,0));inner=[];outer=[]
        for i in range(n):
            a=2*math.pi*i/n;notch=1-.66*math.exp(-((min(a,2*math.pi-a))/.24)**2)
            rr=(.95+.025*math.cos(8*a))*notch
            inner.append(self.v(radial(a,rr*.48,.035+.012*math.sin(6*a))))
            outer.append(self.v(radial(a,rr,.020+.027*math.cos(6*a))))
        for i in range(n):
            j=(i+1)%n
            self.f((center,inner[i],inner[j]),1);self.f((inner[i],outer[i],outer[j],inner[j]),1 if i%5 else 2)
        for ring,count in enumerate((10,8,5)):
            for j in range(count):
                a=j*2*math.pi/count+ring*.28
                self.leaf((0,0,.20+.09*ring),radial(a,.68-.16*ring,.62+.16*ring),.23-.035*ring,.07,9+((j+ring)%3),True)
                self.stats["flowers"]+=1
        self.tube([(0,0,.22),(0,0,.68)],.12,.15,15,12)
    def rock(self):
        r=self.rng;phase=r.uniform(0,2*math.pi);n=22;rows=[]
        for j,(z,rr) in enumerate(((-.12,.53),(.03,.86),(.21,1.0),(.39,.82),(.59,.67),(.77,.48),(.96,.23))):
            row=[]
            for i in range(n):
                a=2*math.pi*i/n
                radius=rr*(1+.10*math.sin(3*a+phase)+.065*math.sin(5*a-phase+j*.3))
                row.append(self.v(add(radial(a,radius,z+.026*math.sin(3*a+j*.4)),(.15*z,-.11*z,0))))
            rows.append(row)
        self.f(tuple(reversed(rows[0])),0)
        for k,(u,v) in enumerate(zip(rows,rows[1:])):
            for j in range(n):self.f((u[j],u[(j+1)%n],v[(j+1)%n],v[j]),1 if k%3 else 0)
        self.f(rows[-1],2);self.stats["rocks"]+=1
        for i in range(22):
            a=phase+i*2.399963;root=radial(a,r.uniform(.61,.79),.035)
            self.leaf(root,add(root,radial(a+r.uniform(-.8,.8),r.uniform(.08,.17),.045)),.06,.014,6+i%3,True)
    def build(self):
        if self.kind in {"pine","gold","blossom","white","willow"}:self.tree()
        else:getattr(self,self.kind)()
        assert self.faces and len(self.faces)==len(self.shades)
        assert len(self.verts)<120000 and len(self.faces)<120000,(self.kind,len(self.verts),len(self.faces))
        return self

def material_set(bpy,kind,colors):
    mats=[]
    for i,col in enumerate(colors):
        m=bpy.data.materials.new("BOT_R3_"+kind+"_"+str(i));m.use_nodes=True
        bs=next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
        rgba=(*col,1);m.diffuse_color=rgba;bs.inputs["Base Color"].default_value=rgba;bs.inputs["Roughness"].default_value=.88
        n,l=m.node_tree.nodes,m.node_tree.links
        tc=n.new("ShaderNodeTexCoord");vec=n.new("ShaderNodeVectorMath");vec.operation="MULTIPLY"
        vec.inputs[1].default_value=(3.6,3.6,.48) if 3<=i<=5 else (1.1,1.1,2.4) if kind=="rock" and i<3 else (1,1,1.5)
        l.new(tc.outputs["Object"],vec.inputs[0])
        noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=7 if 3<=i<=5 else 4;noise.inputs["Detail"].default_value=2
        l.new(vec.outputs["Vector"],noise.inputs["Vector"])
        ramp=n.new("ShaderNodeValToRGB");ramp.color_ramp.elements[0].position=.20;ramp.color_ramp.elements[0].color=(*[x*.79 for x in col],1)
        ramp.color_ramp.elements[1].position=.83;ramp.color_ramp.elements[1].color=(*[min(1,x*1.08) for x in col],1)
        l.new(noise.outputs["Fac"],ramp.inputs[0]);l.new(ramp.outputs["Color"],bs.inputs["Base Color"])
        if 3<=i<=5 or kind=="rock" and i<3:
            bump=n.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.17;bump.inputs["Distance"].default_value=.018
            l.new(noise.outputs["Fac"],bump.inputs["Height"]);l.new(bump.outputs["Normal"],bs.inputs["Normal"])
        mats.append(m)
    return mats

def new_template(bpy,name,kind,variant,collection,original,lo,hi,rad,cache):
    b=Botanical(kind,variant).build()
    low,high,radius=limits(b.verts);scales=[rad/max(radius,1e-8)]
    for i in (0,1):
        if high[i]>0:scales.append(hi[i]/high[i])
        if low[i]<0:scales.append(lo[i]/low[i])
    s=min(scales)*.995
    assert s>0 and high[2]>low[2]
    def zfit(z):
        if lo[2]<=0<=hi[2] and low[2]<0<high[2]:
            return z*(hi[2]/high[2] if z>=0 else lo[2]/low[2])
        return lo[2]+(z-low[2])/(high[2]-low[2])*(hi[2]-lo[2])
    points=[(x*s,y*s,zfit(z)) for x,y,z in b.verts]
    a,c,rr=limits(points)
    assert rr<=rad+1e-6 and all(a[i]>=lo[i]-1e-6 and c[i]<=hi[i]+1e-6 for i in range(3))
    assert abs(a[2]-lo[2])<1e-6 and abs(c[2]-hi[2])<1e-6
    for ob in original:assert list(ob.users_collection)==[collection],(name,ob.name)
    me=bpy.data.meshes.new("BOT_R3_"+name);me.from_pydata(points,[],b.faces)
    me.validate(verbose=False);me.update()
    assert len(me.polygons)==len(b.shades) and len(me.vertices)==len(points)
    if kind not in cache:cache[kind]=material_set(bpy,kind,b.colors)
    for m in cache[kind]:me.materials.append(m)
    for poly,shade in zip(me.polygons,b.shades):poly.material_index=shade;poly.use_smooth=True
    ob=bpy.data.objects.new("BOT_R3_"+name,me);collection.objects.link(ob)
    for old in original:collection.objects.unlink(old)
    assert [q for q in collection.objects if q.type=="MESH"]==[ob]
    return [ob],{"new_mesh":ob.name,"replaced_objects":len(original),"vertices":len(points),"faces":len(me.polygons),"geometry_reused":False,"botanical":b.stats}

def render(a):
    import bpy
    from mathutils import Vector
    from bpy_extras.object_utils import world_to_camera_view
    g,ids,groups=inputs(a);src=Path(bpy.data.filepath);assert sha(src)==SOURCE
    old_receipt=load(src.with_name("art_receipt.json"))
    assert old_receipt["architecture_unchanged"] and old_receipt["placement_checks"]["placements"]==825
    scene=bpy.context.scene;bpy.context.view_layer.update()
    instances={"_".join(o.name.split("_",2)[:2]):o for o in bpy.data.collections["IMPERIAL_NATIVE_SCENERY"].objects}
    assert set(instances)==set(ids)
    def validate_instances():
        for k,o in instances.items():
            r=ids[k]
            assert o.instance_type=="COLLECTION" and o.instance_collection.name==r["template"]
            assert max(abs(o.matrix_world[i][j]-r["matrix_world"][i][j]) for i in range(4) for j in range(4))<1e-5,k
        return geometry_digest(instances.values())
    instance_digest=validate_instances()
    protected=[bpy.data.objects[r["name"]] for rows in [*g["architecture"].values(),*g["environment"].values()] for r in rows]
    protected.extend(bpy.data.objects[r["name"]] for k,rows in g["scenery_templates"].items() if "_lantern_" in k for r in rows)
    protected_digest=geometry_digest(protected)
    out={"schema":SCHEMA,"source_blend_sha256":SOURCE,"geometry_sha256":GEOMETRY,"living_manifest_sha256":LIVING,
         "core_grid":[184,160],"placement_digest":instance_digest,"placements":825,"protected_digest":protected_digest,
         "templates":{},"renders":{},"source_unchanged":False,"runtime_activated":False,
         "art_revision":"VEG_R3_TOTAL_BOTANICAL_REBUILD"}
    cache={};total=0
    for name,rows in sorted(g["scenery_templates"].items()):
        kind=name.removeprefix("IMPERIAL_TEMPLATE_").rsplit("_",1)[0]
        col=bpy.data.collections[name];obs=[o for o in col.objects if o.type=="MESH"]
        assert {o.name for o in obs}=={r["name"] for r in rows},name
        old_points=[tuple(o.matrix_world@v.co) for o in obs for v in o.data.vertices]
        lo,hi,rad=limits(old_points);changes={}
        if kind!="lantern":
            obs,changes=new_template(bpy,name,kind,int(name.rsplit("_",1)[1]),col,obs,lo,hi,rad,cache)
            total+=1
        new_points=[tuple(o.matrix_world@v.co) for o in obs for v in o.data.vertices]
        a0,b0,r0=limits(new_points)
        assert all(a0[j]>=lo[j]-3e-5 and b0[j]<=hi[j]+3e-5 for j in range(3)) and r0<=rad+3e-5,name
        if kind=="lotus":assert abs(a0[2]-lo[2])<3e-5,name
        out["templates"][name]={"kind":kind,"old_bounds":[lo,hi],"new_bounds":[a0,b0],"old_radius":rad,"new_radius":r0,"geometry_changes":changes}
        print("VEG_R3_TEMPLATE",name,changes,flush=True)
    bpy.context.view_layer.update()
    assert total==30 and geometry_digest(protected)==protected_digest and validate_instances()==instance_digest
    assert all(not t["geometry_changes"].get("geometry_reused",True) for t in out["templates"].values() if t["kind"]!="lantern")
    assert sum(1 for r in ids.values() if r["source"]["kind"]!="lantern")==807
    out["source_unchanged"]=sha(src)==SOURCE;assert out["source_unchanged"]
    # Save a new editable candidate, never overwrite or relabel the frozen R1.
    candidate=a.out/"TMB_IMPERIAL_VEGETATION_R1.blend"
    assert not candidate.exists()
    bpy.ops.wm.save_as_mainfile(filepath=str(candidate),compress=True)
    assert sha(src)==SOURCE
    out["candidate_blend_sha256"]=sha(candidate)
    dump(a.out/"vegetation_receipt.json",out)
    # Real source chunk camera: exact CI285 projection and world-zero anchor.
    # Not a mockup or a gameplay screenshot. All 825 source placements remain
    # in the saved derivative; only isolate the registered review chunks.
    oldcam=scene.camera;rotation=oldcam.rotation_euler.copy();R=rotation.to_matrix()
    right,up,toward=(R@Vector(v) for v in ((1,0,0),(0,1,0),(0,0,1)))
    cam=bpy.data.objects.new("VEG_R1_CAPTURE_CAMERA",bpy.data.cameras.new("VEG_R1_CAPTURE_CAMERA"));scene.collection.objects.link(cam);cam.rotation_euler=rotation;cam.data.type="ORTHO";cam.data.clip_end=1000;scene.camera=cam
    hidden={o.name:o.hide_render for o in scene.objects}
    scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.samples=12;scene.cycles.use_denoising=True;scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.10;scene.cycles.max_bounces=4
    scene.render.threads_mode="FIXED";scene.render.threads=4;scene.render.film_transparent=True;scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA";scene.render.resolution_percentage=100;scene.render.use_border=False
    for k,kind in CROPS.items():
        row=groups[k];allowed={instances[i].name for i in row["members"]}
        for ob in scene.objects:
            if ob.type not in {"CAMERA","LIGHT"}:ob.hide_render=hidden[ob.name] or ob.name not in allowed
        n=row["size"][0];N=round(n*1.5);assert N<=4096
        ppu=25*math.sqrt(2);ax,ay=row["world_zero_px"]
        cam.data.ortho_scale=n/ppu;cam.location=right*((n/2-ax)/ppu)+up*((ay-n/2)/ppu)+toward*200
        scene.render.resolution_x=N;scene.render.resolution_y=N;bpy.context.view_layer.update()
        def px(v):
            q=world_to_camera_view(scene,cam,Vector(v));return [q.x*n,(1-q.y)*n]
        zero=px((0,0,0));assert math.dist(zero,[ax,ay])<.04
        for d,e in [((1,0,0),(25,13)),((0,-1,0),(-25,13))]:
            q=px(d);assert math.dist([q[j]-zero[j] for j in range(2)],e)<.04
        target=sorted(i for i in row["members"] if ids[i]["source"]["kind"]==kind)[0]
        root=instances[target].matrix_world.translation.copy()
        root.z+=ids[target]["source"]["height"]*.60
        focus=px(root)
        path=a.out/(k+".png");scene.render.filepath=str(path)
        bpy.ops.render.render(write_still=True);assert path.is_file()
        out["renders"][k]={"file":path.name,"sha256":sha(path),"base_sha256":row["sha256"],"base_size":row["size"],"size":[N,N],"pixel_scale":1.5,"projection":[25,13],"world_zero_px":row["world_zero_px"],"members":row["members"],"focus_id":target,"focus_px":focus}
        dump(a.out/"vegetation_receipt.json",out);print("VEG_R1_CHUNK_BAKED",k,len(allowed),N,flush=True)
    assert sha(src)==SOURCE
    print("VEG_R1_RENDER_COMPLETE",total,len(out["renders"]),flush=True)
def verify(a):
    from PIL import Image,ImageDraw
    g,ids,groups=inputs(a);r=load(a.out/"vegetation_receipt.json")
    assert r["schema"]==SCHEMA and r["source_unchanged"] and not r["runtime_activated"]
    assert r["source_blend_sha256"]==SOURCE and r["geometry_sha256"]==GEOMETRY and r["living_manifest_sha256"]==LIVING
    assert r["placements"]==825 and r["core_grid"]==[184,160] and set(r["templates"])==set(g["scenery_templates"])
    assert sum(bool(t["geometry_changes"]) for t in r["templates"].values())==30
    assert r["art_revision"]=="VEG_R3_TOTAL_BOTANICAL_REBUILD"
    assert all(t["geometry_changes"]["geometry_reused"] is False and t["geometry_changes"]["faces"]>0 for t in r["templates"].values() if t["kind"]!="lantern")
    assert sha(a.out/"TMB_IMPERIAL_VEGETATION_R1.blend")==r["candidate_blend_sha256"]
    assert set(r["renders"])==set(CROPS)
    for k,row in r["renders"].items():
        base=groups[k];p=a.out/row["file"];assert sha(p)==row["sha256"] and row["base_sha256"]==base["sha256"]
        assert row["members"]==base["members"] and row["world_zero_px"]==base["world_zero_px"] and row["projection"]==[25,13]
        with Image.open(p) as im:assert im.mode=="RGBA" and list(im.size)==row["size"];new=im.copy()
        with Image.open(a.living/base["file"]) as im:old=im.convert("RGBA")
        assert old.getchannel("A").getbbox() and new.getchannel("A").getbbox()
        # Same original-world crop from before/after PNGs. Do not call it runtime.
        x,y=row["focus_px"];box=(round(x-140),round(y-140),round(x+140),round(y+140))
        panels=[]
        for im,scale in ((old,1),(new,1.5)):
            crop=im.crop(tuple(round(v*scale) for v in box)).resize((672,672),Image.Resampling.LANCZOS)
            bg=Image.new("RGBA",crop.size,(34,53,44,255));bg.alpha_composite(crop);panels.append(bg.convert("RGB"))
        sheet=Image.new("RGB",(1344,708),(28,41,36));sheet.paste(panels[0],(0,36));sheet.paste(panels[1],(672,36))
        d=ImageDraw.Draw(sheet);d.text((12,10),"CI285 original source - "+k,fill="white");d.text((684,10),"VEG-R3 new botanical topology - "+row["focus_id"],fill="white")
        sheet.save(a.out/("compare_"+k+".png"))
    print("VEG_R1_SOURCE_VERIFY_PASS 30 templates / 825 unchanged placements / 3 actual source chunks",flush=True)
if __name__=="__main__":
    argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    ap=argparse.ArgumentParser()
    for k in ("native","living","out"):ap.add_argument("--"+k,type=Path,required=True)
    ap.add_argument("--verify",action="store_true");ap.add_argument("--plan-only",action="store_true")
    a=ap.parse_args(argv);a.out.mkdir(parents=True,exist_ok=True)
    if a.plan_only:
        g,ids,groups=inputs(a);print("VEG_R1_PLAN_PASS",len(ids),len(g["scenery_templates"]),len(CROPS),flush=True)
    elif a.verify:verify(a)
    else:render(a)
