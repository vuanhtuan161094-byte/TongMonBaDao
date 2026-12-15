"""PXT03 original classic-world scenery author. Editable Blender geometry, baked art only.
Uses the existing UWL original geometry functions. Never imports their command-line execution.
"""
import ast, hashlib, math, random
from pathlib import Path
import bpy
import numpy as np
from mathutils import Vector, Matrix
from pve_premium_terrain import sample, path_field, DESIGNS, SCENIC, BROOK, FALL, X0,Y0,STEP,NX,NY,W,H,K

TAU=math.tau
HERE=Path(__file__).resolve().parent

def load_helpers(realm):
    f=HERE/"factory.py";t=ast.parse(f.read_text())
    nodes=[n for n in t.body if isinstance(n,(ast.Import,ast.ImportFrom,ast.FunctionDef)) or isinstance(n,ast.Assign) and all(isinstance(x,ast.Name) and x.id in {"PPU","EL","M"} for x in n.targets)]
    g={"__name__":"pxt_factory"}
    exec(compile(ast.Module(body=nodes,type_ignores=[]),str(f),"exec"),g)
    u=HERE/"universal_world_render.py";t=ast.parse(u.read_text())
    nodes=[n for n in t.body if isinstance(n,(ast.FunctionDef,ast.ClassDef))]
    p=dict(g);p.update(g=g,realm=realm,TAU=TAU,sin=math.sin,cos=math.cos,random=random,pi=math.pi)
    exec(compile(ast.Module(body=nodes,type_ignores=[]),str(u),"exec"),p)
    p["palette"]()
    return g,p

def decorate(rec,data,pigment):
    r=int(rec["map_id"][-2:]);rng=random.Random(99500+r)
    bed=data["bed"];top=data["top"];g,p=load_helpers(r)
    M=p["M"];mat=p["mat"];mesh=p["mesh"];rod=p["rod"];cube=p["cube"];slab=p["slab"];Batch=p["Batch"]
    base_names={o.name for o in bpy.context.scene.objects}
    receipts=[]
    def uv(x,y):return (W/2+25*(x+y),H/2+13*(x-y))
    def xyz(u,v,z=None):
        return Vector(((u-W/2)/50+(v-H/2)/26,(u-W/2)/50-(v-H/2)/26,float(sample(bed,u,v)) if z is None else z))
    def ground(x,y):
        u,v=uv(x,y);return float(sample(bed,u,v))
    def place(label,u,v,fn,scale=1.0,yaw=0,z=None):
        before=set(bpy.data.objects.keys())
        fn()
        bpy.context.view_layer.update()
        objects=[o for o in bpy.context.scene.objects if o.name not in before and o.type=="MESH"]
        assert objects,label
        pos=xyz(u,v,z);matrix=Matrix.Translation(pos)@Matrix.Rotation(yaw,4,"Z")@Matrix.Scale(scale,4)
        for o in objects:o.matrix_world=matrix@o.matrix_world
        receipts.append(dict(id=label,ground_uv=[round(u,2),round(v,2)],z=round(pos.z,4),objects=len(objects),art_only=True))
        return objects
    def safe(u,v,distance=35):
        if not(20<u<W-20 and 30<v<H+70):return False
        d=DESIGNS[r];pd,_=path_field(np.array(u),np.array(v),d["path"])
        if pd<distance:return False
        bd,_=path_field(np.array(u),np.array(v),d["branch"])
        if bd<distance*.65:return False
        for cx,cy,rx,ry,_ in (d["clear"],d["extra"]):
            if ((u-cx)/(rx+25))**2+((v-cy)/(ry+20))**2<1.0:return False
        if any(math.hypot(u-a,v-b)<radius*.77 for _,a,b,radius in SCENIC[r]):return False
        if r==3 and (sample(bed,u,v)<.52 or path_field(np.array(u),np.array(v),FALL)[0]<22):return False
        if r==1 and path_field(np.array(u),np.array(v),BROOK)[0]<20:return False
        return True

    # Original split rock material. Voronoi fissures and asymmetric mineral veins
    # live on solid meshes, not a repeated screen-space stripe texture.
    stone=[((.060,.079,.051),(.17,.205,.145),(.34,.35,.25)),((.048,.067,.077),(.18,.215,.223),(.37,.38,.34)),((.025,.059,.054),(.12,.18,.154),(.26,.32,.25))][r-1]
    p["ramp_material"]("pxt_fracture",stone,3.2,(1.3,1.3,2.6),.89,.24,True)
    m=M["pxt_fracture"];n=m.node_tree.nodes;l=m.node_tree.links;bs=n.get("Principled BSDF")
    source=bs.inputs["Base Color"].links[0].from_socket
    coord=n.new("ShaderNodeTexCoord");mul=n.new("ShaderNodeVectorMath");mul.operation="MULTIPLY";mul.inputs[1].default_value=(1.5,1.5,.65)
    l.new(coord.outputs["Object"],mul.inputs[0])
    vor=n.new("ShaderNodeTexVoronoi");vor.feature="DISTANCE_TO_EDGE";vor.inputs["Scale"].default_value=4.5;l.new(mul.outputs[0],vor.inputs["Vector"])
    ramp=n.new("ShaderNodeValToRGB");ramp.color_ramp.elements[0].position=.012;ramp.color_ramp.elements[0].color=(.24,.30,.25,1)
    ramp.color_ramp.elements[1].position=.11;ramp.color_ramp.elements[1].color=(1,1,1,1);l.new(vor.outputs["Distance"],ramp.inputs["Fac"])
    mix=n.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";mix.inputs[0].default_value=.46;l.new(source,mix.inputs[1]);l.new(ramp.outputs["Color"],mix.inputs[2]);l.new(mix.outputs[0],bs.inputs["Base Color"])
    mat("pxt_shadow_crack",tuple(x*.64 for x in stone[0]),.94)
    mat("pxt_sun_grass",(.21,.32,.055),.85,0,.25)
    mat("pxt_dark_grass",(.05,.14,.035),.90,0,.22)
    mat("pxt_bloom",(.77,.73,.47),.77,0,.12)
    mat("pxt_violet",(.36,.23,.49),.74,0,.13)
    mat("pxt_banner",(.35,.045,.022),.88,0,.18)
    mat("pxt_flower_dark",(.53,.13,.20),.80,0,.12)
    mat("pxt_flower_light",(.85,.43,.48),.76,0,.13)
    mat("pxt_lotus_light",(.91,.68,.68),.74,0,.09)
    # Static scenery only at the outer border; no embedded rock masses on
    # sloping playfields. The independent UWL rocks and trees provide depth.
    rock=Batch();groundcover=Batch();candidates=[]
    anchors={1:[(165,235),(1345,240),(1370,885)],
             2:[(145,225),(535,140),(1350,245),(1410,820)],
             3:[(140,200),(1380,220),(1420,900)]}[r]
    for cx,cy in anchors:
        accepted=0
        for _ in range(90):
            if accepted>= (8 if r==2 else 4):break
            u=cx+rng.uniform(-92,92);v=cy+rng.uniform(-62,62)
            if not safe(u,v,DESIGNS[r]["width"]*.96):continue
            if any(math.hypot(u-a,v-b)<36 for a,b in candidates):continue
            candidates.append((u,v));accepted+=1
    for j,(u,v) in enumerate(candidates):
        pos=xyz(u,v);nring=10;r0=rng.uniform(.42,1.1)*(1.22 if r==2 else 1)
        e=rng.uniform(.52,.91);h=rng.uniform(.48,1.45)*(1.28 if r==2 else 1)
        angle=rng.uniform(0,TAU);base_z=pos.z-.13
        # Embed the foot into relief; alternate ribs make cliffs visibly split and weathered.
        ring=[rng.uniform(.79,1.23) for _ in range(nring)];verts=[]
        for k,f in enumerate((0,.12,.34,.44,.66,.80,1.0)):
            taper=(.96,1.04,.92,.84,.78,.59,.30)[k]
            for i in range(nring):
                a=angle+i*TAU/nring+.032*k;rad=r0*taper*ring[i]*rng.uniform(.91,1.09)
                verts.append((pos.x+rad*math.cos(a)+.15*f,pos.y+rad*e*math.sin(a),base_z+h*f+rng.uniform(-.045,.045)*h))
        rock.append(verts,[(k*nring+i,k*nring+(i+1)%nring,(k+1)*nring+(i+1)%nring,(k+1)*nring+i) for k in range(6) for i in range(nring)]+[tuple(reversed(range(nring))),tuple(range(6*nring,7*nring))],"pxt_fracture")
        # Sparse small foliage follows the same true rock foot, never a rectangular patch.
        for k in range(12):
            a=rng.uniform(0,TAU);q=r0*rng.uniform(.78,1.24);x=pos.x+q*math.cos(a);y=pos.y+q*e*math.sin(a);z=ground(x,y)+.022
            l0=rng.uniform(.12,.32);t=rng.uniform(0,TAU)
            groundcover.blade((x,y,z),(l0*math.cos(t),l0*math.sin(t),l0*.60),.026,"pxt_sun_grass" if k%3 else "pxt_dark_grass")
    rock.finish("PXT classic peripheral stone clusters",False)
    receipts.append(dict(id="peripheral_stone_clusters",count=len(candidates),art_only=True))

    # Dense low foliage is baked with its real shadows and reserved outside the open fields.
    tufts=0;flowers=0
    for i in range(14000):
        u=rng.uniform(10,W-10);v=rng.uniform(15,H+50)
        if not safe(u,v,DESIGNS[r]["width"]*.53):continue
        pd,_=path_field(np.array(u),np.array(v),DESIGNS[r]["path"])
        if pd>190 and rng.random()<.44:continue
        pos=xyz(u,v);z=pos.z
        if abs(float(sample(bed,u+9,v)-sample(bed,u-9,v)))>.34:continue
        if r==3 and z<.56:continue
        for j in range(rng.randint(4,8)):
            a=rng.uniform(0,TAU);q=rng.uniform(.075,.20);l0=rng.uniform(.13,.29)
            x=pos.x+q*math.cos(a);y=pos.y+q*math.sin(a)
            groundcover.blade((x,y,ground(x,y)+.012),(l0*.65*math.cos(a),l0*.65*math.sin(a),l0),rng.uniform(.015,.034),"pxt_sun_grass" if j%3 else "pxt_dark_grass",.025)
        tufts+=1
        if i%11==0 and pd<165:
            a=rng.uniform(0,TAU);x=pos.x+.11*math.cos(a);y=pos.y+.11*math.sin(a);z=ground(x,y)
            groundcover.tube([(x,y,z),(x,y,z+.17)],[.011,.006],"pxt_dark_grass",5)
            for j in range(5):
                a1=j*TAU/5
                groundcover.blade((x,y,z+.17),(.075*math.cos(a1),.075*math.sin(a1),.035),.031,"pxt_bloom" if r!=2 else "pxt_violet")
            flowers+=1
        # Larger broadleaf clusters, fern rosettes, small wildflowers and
        # reed-edge clumps bring variation at the sides of the fighting field.
        if i%7==0:
            base=xyz(u,v);radius=rng.uniform(.16,.34)
            for k in range(7):
                a=k*TAU/7+rng.uniform(-.18,.18);length=rng.uniform(.17,.34)*(1.22 if r==3 else 1)
                off=Vector((radius*.23*math.cos(a),radius*.23*math.sin(a),0))
                start=base+off
                groundcover.blade((start.x,start.y,ground(start.x,start.y)+.022),
                    (length*math.cos(a),length*math.sin(a),length*.45),
                    length*.21,"leaf2" if k%3 else "leaf3",length*.11)
            if i%21==0:
                for k in range(5):
                    a=k*TAU/5
                    groundcover.blade((base.x,base.y,base.z+.14),(.075*math.cos(a),.075*math.sin(a),.035),.035,
                        "pxt_bloom" if r==1 else ("pxt_violet" if r==2 else "pxt_flower_light"))
        if tufts>=1550:break
    groundcover.finish("PXT terrain anchored grass ferns and flowering groundcover")
    receipts.append(dict(id="groundcover_ecology",tufts=tufts,flowers=flowers,art_only=True))

    def shrine():
        # Open-sided original bamboo sanctuary, grey stone foundation and curved tiled roof.
        slab("old shrine foundation",(0,0,-.14),2.15,1.75,.31,rng,"stonework")
        slab("worn threshold",(0,-1.0,-.07),1.18,.38,.17,rng,"stonework")
        for x in (-.78,.78):
            for y in (-.56,.56):
                rod((x,y,.17),(x,y,2.02),.085,"bark",n=10)
                slab("column stone foot",(x,y,.10),.27,.27,.18,rng,"stonework")
        for y in (-.56,.56):
            cube("old timber header",(0,y,1.96),(1.76,.16,.17),"timber",.02)
            for x in (-.78,.78):
                cube("old carved timber bracket",(x,y,1.79),(.30,.23,.14),"wood_light",.025)
                cube("bracket cross bearer",(x,y,1.88),(.39,.17,.11),"wood",.018)
        for side in (-1,1):
            for j in range(5):
                slab("weathered separate shrine paving",(side*.79,-.66+j*.33,.018),.37,.31,.08,rng,"stonework")
        g["roof"](2.6,1.95,2.05,.54,corner=.17)
        for x in (-.55,.55):g["lantern"](x,-.61,1.71)
        p["monument"](0,.24,.91,rng)
    def gate():
        slab("low gate foundation",(0,0,-.06),3.7,2.44,.20,rng)
        for j in range(2):
            slab("low wide threshold",(0,-1.23-j*.29,.06-j*.06),2.55+j*.10,.34,.11,rng)
        p["monument"](-1.18,.1,2.48,rng);p["monument"](1.18,.1,1.95,rng,True)
        slab("fallen carved crossbeam",(.28,.65,.28),2.9,.48,.37,rng,"stonework",.34)
        # Frayed red silk fixed to the ruins: static scenic geometry only.
        for x,z in [(-1.18,2.73),(1.18,2.14)]:
            v=[];f=[]
            for j in range(14):
                t=j/13
                for side in (-1,1):v.append((x+t*1.20,.08+math.sin(t*7)*.15+side*.12*(1-.35*t),z-.43*t+.09*math.sin(t*8)+side*.025))
                if j:f.append((2*j-2,2*j-1,2*j+1,2*j))
            mesh("weathered silk pennant",v,f,"pxt_banner",True)
        for j in range(10):
            a=rng.uniform(0,TAU);q=rng.uniform(1.15,1.72)
            slab("scattered carved masonry",(q*math.cos(a),q*math.sin(a),.025),rng.uniform(.17,.48),rng.uniform(.14,.30),.14,rng,"slate",a)
    def blossom_tree():
        trunk=Batch();petals=Batch();needles=Batch()
        h=2.66;pts=[Vector((0,0,-.09)),Vector((.23,-.10,.78)),Vector((-.12,.05,1.52)),Vector((.25,.15,2.16))]
        trunk.tube(pts,[.18,.135,.083,.032],"bark",12)
        for j in range(12):
            a=j*2.399;L=rng.uniform(.50,1.25);z=rng.uniform(1.23,2.06)
            start=Vector((.10*math.cos(j),.06,z-.33));mid=start+Vector((L*.48*math.cos(a),L*.48*math.sin(a),.29));tip=start+Vector((L*math.cos(a),L*math.sin(a),rng.uniform(.43,.81)))
            trunk.tube([start,mid,tip],[.041,.023,.008],"bark",8)
            for k in range(6):
                c=mid.lerp(tip,rng.uniform(.1,1.0))+Vector((rng.uniform(-.14,.14),rng.uniform(-.14,.14),rng.uniform(-.11,.14)))
                for j2 in range(7):
                    th=j2*2.399;q=rng.uniform(.055,.12);p0=c+Vector((q*math.cos(th),q*math.sin(th),rng.uniform(-.055,.07)))
                    for t in range(5):
                        a2=t*TAU/5+th
                        petals.blade(p0,(.081*math.cos(a2),.081*math.sin(a2),.038),.036,"pxt_flower_light" if (j2+t)%3 else "pxt_flower_dark")
                needles.blade(c,(.16*math.cos(a),.16*math.sin(a),.04),.046,"leaf2")
        trunk.finish("flowering old plum trunk");petals.finish("individual five-petal blossom clusters");needles.finish("new plum leaves")
    def moon_gate():
        # A proper carved stone ring, low ruined side balustrades, not a floating arch sprite.
        slab("moon gate broad foundation",(0,0,-.15),3.12,1.94,.30,rng)
        # Complete load-bearing stone ring on the existing foundation.
        # No unsupported voussoirs: both sides reach the base.
        for i in range(28):
            a=i*TAU/28+.010;b=(i+1)*TAU/28-.010
            g["stone_arch_segment"](a,b,1.12,1.38,1.40,.23,"stonework" if i%3 else "slate")
        for j in range(3):slab("wet shrine approach step",(0,-.93-j*.28,.075-j*.065),1.82+j*.10,.32,.13,rng)
        for x in (-1.45,1.45):
            p["monument"](x,.04,.55,rng,True)
            slab("low old side wall",(x*1.16,.12,.04),.65,.34,.44,rng)
        for x in (-.96,.96):
            slab("stone lantern base",(x,-.75,.10),.38,.38,.18,rng)
            g["lantern"](x,-.75,.62)
    def stone_lantern():
        slab("stone lantern foot",(0,0,0),.46,.46,.10,rng)
        slab("stone lantern stem",(0,0,.10),.22,.22,.47,rng,"stonework")
        slab("stone lantern body",(0,0,.57),.40,.40,.28,rng,"stonework")
        for x,y in [(-.201,0),(.201,0),(0,-.201),(0,.201)]:
            cube("dark lamp opening",(x,y,.70),(.022,.13,.13) if x else (.13,.022,.13),"crevice",.002)
        slab("stone lantern cap",(0,0,.85),.60,.60,.12,rng,"slate")
        g["sphere"]("rounded stone finial",(0,0,1.01),.075,"stonework")
    def forest_understory():
        # Not a new obstruction: low diverse plant cluster and moss-coated stones.
        b=Batch()
        for j in range(13):
            a=j*2.399;d=rng.uniform(.08,.49)
            x=d*math.cos(a);y=d*math.sin(a)
            for k in range(6):
                ang=k*TAU/6+a;length=rng.uniform(.17,.41)
                b.blade((x,y,.02),(length*math.cos(ang),length*math.sin(ang),length*.56),length*.18,
                    "leaf"+str(1+(j+k)%3),length*.09)
        b.finish("original broadleaf understory")
        p["fern"](.30,.23,.32,rng,7)
        p["fern"](-.28,-.19,.29,rng,6)
    # Add a few small, asymmetrical lush transition clumps to sides only.
    for i,(u,v) in enumerate({1:[(465,405),(985,290),(1160,820),(530,860),(1370,560)],
                              2:[(335,400),(490,335),(1170,790),(780,860),(1270,530)],
                              3:[(635,390),(700,330),(202,720),(1060,420),(1245,820)]}[r]):
        if safe(u,v,40):place("PXT04_understory_"+str(i),u,v,forest_understory,1.22,rng.uniform(-.3,.3))
    # Characteristic side landmarks leave central training surfaces unobstructed.
    if r==1:
        place("R01_bamboo_sanctuary",850,410,shrine,1.14,.13)
        place("R01_covered_brook_bridge",345,595,lambda:g["build_world"]("rain_bridge"),.60,math.pi/4,z=.64)
        place("R01_plum_boulder_shrine",1155,350,lambda:(p["monument"](0,0,1.35,rng),blossom_tree()),1.02,.20)
        for i,(u,v) in enumerate([(786,430),(914,430),(480,520)]):
            place("R01_stone_lantern_"+str(i),u,v,stone_lantern,.73,.15)
    elif r==2:
        place("R02_celestial_ruin_gate",1010,390,gate,1.10,.05)
        place("R02_cloudwatch_pagoda",1180,230,lambda:g["build_world"]("cloudwatch_pagoda"),.66,.09)
        place("R02_old_sword_court",420,305,lambda:g["build_world"]("sword_trial_court"),.81,.08)
        for i,(u,v) in enumerate([(555,438),(955,425),(535,700),(990,680)]):
            place("R02_stone_lantern_"+str(i),u,v,stone_lantern,.87,.12)
    else:
        place("R03_waterside_moon_gate",850,405,moon_gate,1.13,.10)
        place("R03_blossoming_islet",485,330,blossom_tree,1.06,.23,z=float(sample(top,485,330)))
        place("R03_bank_shrine",245,535,shrine,.78,-.15)
        for i,(u,v) in enumerate([(777,430),(928,439),(306,515)]):
            place("R03_stone_lantern_"+str(i),u,v,stone_lantern,.73,.10)
    # Water is actual connected mesh with shallow/deep pigment and subtle highlights.
    def water_material(name,flow=False):
        m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;l=m.node_tree.links;n.clear()
        tex=n.new("ShaderNodeTexImage");tex.image=pigment
        diff=n.new("ShaderNodeBsdfDiffuse");diff.inputs["Roughness"].default_value=.5
        emit=n.new("ShaderNodeEmission");emit.inputs["Strength"].default_value=.70
        l.new(tex.outputs["Color"],diff.inputs["Color"]);l.new(tex.outputs["Color"],emit.inputs["Color"])
        mix=n.new("ShaderNodeMixShader");mix.inputs[0].default_value=.30;l.new(diff.outputs[0],mix.inputs[1]);l.new(emit.outputs[0],mix.inputs[2])
        gloss=n.new("ShaderNodeBsdfGlossy");gloss.inputs["Color"].default_value=(.23,.39,.37,1);gloss.inputs["Roughness"].default_value=.30
        coord=n.new("ShaderNodeTexCoord");mul=n.new("ShaderNodeVectorMath");mul.operation="MULTIPLY";mul.inputs[1].default_value=(1.8,4.5,.40 if flow else 2.5);l.new(coord.outputs["Object"],mul.inputs[0])
        noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=7.5;noise.inputs["Detail"].default_value=3;l.new(mul.outputs[0],noise.inputs["Vector"])
        b=n.new("ShaderNodeBump");b.inputs["Strength"].default_value=.19;b.inputs["Distance"].default_value=.027;l.new(noise.outputs["Fac"],b.inputs["Height"]);l.new(b.outputs["Normal"],gloss.inputs["Normal"])
        final=n.new("ShaderNodeMixShader");final.inputs[0].default_value=.15;l.new(mix.outputs[0],final.inputs[1]);l.new(gloss.outputs[0],final.inputs[2])
        out=n.new("ShaderNodeOutputMaterial");l.new(final.outputs[0],out.inputs["Surface"])
        return m
    def water_mesh(name,verts,faces,uvs,material):
        me=bpy.data.meshes.new(name);me.from_pydata(verts,[],faces);me.update();ob=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(ob);me.materials.append(material)
        lay=me.uv_layers.new(name="water bed depth pigment")
        for loop in me.loops:lay.data[loop.index].uv=uvs[loop.vertex_index]
        for f in me.polygons:f.use_smooth=True
        return ob
    def texuv(u,v):return ((u-X0)/((NX-1)*STEP),1-(v-Y0)/((NY-1)*STEP))
    def ribbon(label,points,width):
        vs=[];uvs=[];faces=[]
        for k in range(len(points)-1):
            a,b=points[k],points[k+1];dx,dy=b[0]-a[0],b[1]-a[1];dist=math.hypot(dx,dy)
            for j in range(13 if k==len(points)-2 else 12):
                t=j/12;u=a[0]+dx*t;v=a[1]+dy*t;w=width*(.85+.15*math.sin(k*1.7+t*2.3))
                for i in range(9):
                    side=(i/8*2-1)*w;uu=u-dy/dist*side;vv=v+dx/dist*side
                    vs.append(tuple(xyz(uu,vv,max(float(sample(bed,uu,vv)),.45 if r==3 else -1)+.025)))
                    uvs.append(texuv(uu,vv))
        for j in range(len(vs)//9-1):
            for i in range(8):
                a=j*9+i;faces.append((a,a+9,a+10,a+1))
        water_mesh(label,vs,faces,uvs,water_material(label,True))
        receipts.append(dict(id=label,vertices=len(vs),art_only=True))
    if r==1:
        # Water is the original authored relief pigment; avoid the hard-edged
        # raised ribbon seen in native PXT03. Preserve bridge and original bank.
        receipts.append(dict(id="R01 shallow woodland brook",representation="terrain_baked_pigment",art_only=True))
    if r==3:
        # Upward single water plane intersects the real basin: no artificial white outline.
        z=.451;coords=[(X0,Y0),(X0+(NX-1)*STEP,Y0),(X0+(NX-1)*STEP,Y0+(NY-1)*STEP),(X0,Y0+(NY-1)*STEP)]
        water_mesh("R03 continuous jade basin water",[tuple(xyz(u,v,z)) for u,v in coords],[(0,3,2,1)],[texuv(u,v) for u,v in coords],water_material("R03 shallow depth jade water"))
        # Feeder is already carved and shaded in the terrain material. Removing
        # its separate sheet eliminates the hard strip at the pond inlet.
        receipts.append(dict(id="R03 short shallow feeder creek",representation="terrain_baked_pigment",art_only=True))
        # Lotus geometry, leaf veins and clustered flowers float on the actual lake surface.
        leaves=Batch();blooms=Batch();count=0
        for cx,cy in [(275,275),(350,394),(535,260),(611,315),(445,240)]:
            for j in range(38):
                u=cx+rng.uniform(-50,50);v=cy+rng.uniform(-35,35)
                if float(sample(bed,u,v))>.40:continue
                pos=xyz(u,v,.472);radius=rng.uniform(.10,.22);a=rng.uniform(0,TAU)
                vv=[tuple(pos)]+[tuple(pos+Vector((radius*math.cos(a+k*TAU/22),radius*math.sin(a+k*TAU/22),.012+.007*math.sin(k)))) for k in range(1,21)]
                leaves.append(vv,[(0,k,k+1) for k in range(1,len(vv)-1)],"leaf2" if j%3 else "leaf1");count+=1
                if j%5==0:
                    center=pos+Vector((0,0,.12))
                    for k in range(11):
                        th=k*TAU/11;l0=.09 if k%2 else .135
                        blooms.blade(center,(l0*math.cos(th),l0*math.sin(th),.055),.045,"pxt_lotus_light" if k%2 else "pxt_flower_light")
        leaves.finish("R03 actual lotus leaves");blooms.finish("R03 actual lotus flowers")
        receipts.append(dict(id="R03_lotus_colonies",leaves=count,art_only=True))
        # Foam near the plunge, sparse broken surface rings and white water crests.
        foam=Batch();pos=xyz(FALL[-1][0],FALL[-1][1],.482)
        for j in range(45):
            a=rng.uniform(0,TAU);rad=rng.uniform(.05,.42);p0=pos+Vector((rad*math.cos(a),rad*math.sin(a),rng.uniform(0,.01)))
            l0=rng.uniform(.035,.14);foam.blade(p0,(l0*math.cos(a),l0*math.sin(a),.006),.026,"foam")
        foam.finish("R03 broken plunge foam",False)

    objects=[o for o in bpy.context.scene.objects if o.type=="MESH" and o.name not in base_names]
    # Final material pass on every newly authored object, including factory
    # landmarks whose local palette calls produce separate material instances.
    # Original sculpted forms and source assets are not overwritten.
    seen=set()
    for ob in objects:
        for m in ob.data.materials:
            if m is None or m.name in seen or not m.use_nodes:continue
            seen.add(m.name);n=m.node_tree.nodes;l=m.node_tree.links;bs=n.get("Principled BSDF")
            if bs is None:continue
            key=m.name.split(".")[0]
            if key not in ("tile","rib","ridge","stone","ivory","wood","wood_light","bronze","jade","stonework","timber","slate"):continue
            bs.inputs["Roughness"].default_value=.76 if key in ("tile","rib","ridge","stone","ivory","stonework","slate") else .66
            bs.inputs["Metallic"].default_value=.13 if key in ("jade","bronze") else .015
            if bs.inputs.get("Specular IOR Level"):bs.inputs["Specular IOR Level"].default_value=.23
            coord=n.new("ShaderNodeTexCoord");tex=n.new("ShaderNodeTexNoise")
            tex.inputs["Scale"].default_value=27 if key in ("tile","rib","ridge") else 19
            tex.inputs["Detail"].default_value=4;tex.inputs["Roughness"].default_value=.72
            l.new(coord.outputs["Object"],tex.inputs["Vector"])
            bump=n.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.19;bump.inputs["Distance"].default_value=.034
            l.new(tex.outputs["Fac"],bump.inputs["Height"])
            old=bs.inputs["Normal"]
            if old.is_linked:l.new(old.links[0].from_socket,bump.inputs["Normal"])
            l.new(bump.outputs["Normal"],old)
            # Weathering is actual material, not overlaid screen tint.
            ramp=n.new("ShaderNodeValToRGB")
            ramp.color_ramp.elements[0].color=(.64,.67,.65,1);ramp.color_ramp.elements[1].color=(1.16,1.12,1.06,1)
            l.new(tex.outputs["Fac"],ramp.inputs["Fac"])
            mix=n.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";mix.inputs[0].default_value=.50
            color=bs.inputs["Base Color"]
            if color.is_linked:l.new(color.links[0].from_socket,mix.inputs[1])
            else:mix.inputs[1].default_value=color.default_value
            l.new(ramp.outputs["Color"],mix.inputs[2]);l.new(mix.outputs[0],color)
    receipts.append(dict(id="weathered_landmark_materials",materials=len(seen),art_only=True))
    # Retain the original source's robust evaluated-mesh sanitation, including
    # roof bevels and all authored foliage. No new runtime mesh consumer.
    g["sanitize_render_geometry"](objects)
    return dict(realm=r,art_revision="PXT04_ENVIRONMENT_ART_REFOUNDATION",physical_activation=False,
                mesh_objects=len(objects),vertices=sum(len(o.data.vertices) for o in objects),
                faces=sum(len(o.data.polygons) for o in objects),features=receipts)
