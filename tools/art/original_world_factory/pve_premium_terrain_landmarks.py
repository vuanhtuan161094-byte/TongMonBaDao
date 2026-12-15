"""PXT02 original scenery author. Editable Blender geometry, baked art only.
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
        cx,cy,rx,ry,_=d["clear"]
        if pd<distance or ((u-cx)/rx)**2+((v-cy)/ry)**2<1.05:return False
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
    # One batched set of embedded rock masses per realm. All vertices in terrain coordinates.
    rock=Batch();groundcover=Batch();candidates=[]
    for _ in range(3600):
        u=rng.uniform(30,W-30);v=rng.uniform(50,H+35)
        if not safe(u,v,DESIGNS[r]["width"]*.80):continue
        z=float(sample(bed,u,v))
        # Camera-facing escarpments and their foot; actual local relief controls height.
        h0=float(sample(bed,u,v-28));h1=float(sample(bed,u,v+28))
        du=float(sample(bed,u+22,v)-sample(bed,u-22,v))
        delta=max(abs(h0-h1),abs(du))
        if delta<(.49 if r==2 else .34):continue
        if any(math.hypot(u-a,v-b)<45 for a,b in candidates):continue
        candidates.append((u,v))
        if len(candidates)>= (68 if r==2 else 48):break
    for j,(u,v) in enumerate(candidates):
        pos=xyz(u,v);nring=10;r0=rng.uniform(.42,1.1)*(1.22 if r==2 else 1)
        e=rng.uniform(.52,.91);h=rng.uniform(.72,2.25)*(1.22 if r==2 else 1)
        angle=rng.uniform(0,TAU);base_z=pos.z-.38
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
    rock.finish("PXT embedded sculpted cliff buttresses",False)
    receipts.append(dict(id="embedded_cliff_buttresses",count=len(candidates),art_only=True))

    # Ground ecology follows slope and route edge; batched meshes do not enlarge the runtime atlas.
    tufts=0;flowers=0
    for i in range(9500):
        u=rng.uniform(10,W-10);v=rng.uniform(15,H+50)
        if not safe(u,v,DESIGNS[r]["width"]*.53):continue
        pd,_=path_field(np.array(u),np.array(v),DESIGNS[r]["path"])
        if pd>180 and rng.random()<.68:continue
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
        if tufts>=1350:break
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
        g["roof"](2.6,1.95,2.05,.54,corner=.17)
        for x in (-.55,.55):g["lantern"](x,-.61,1.71)
        p["monument"](0,.24,.91,rng)
    def gate():
        slab("buried gate foundation",(0,0,-.24),3.7,2.44,.44,rng)
        for j in range(4):
            slab("wide ruined gate stair",(0,-1.36-j*.30,.12-j*.105),2.55+j*.13,.35,.16,rng)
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
        for i in range(26):
            a=i*TAU/28+.014;b=(i+1)*TAU/28-.014
            if i in (18,19):continue
            g["stone_arch_segment"](a,b,1.12,1.38,1.40,.23,"stonework" if i%3 else "slate")
        for j in range(3):slab("wet shrine approach step",(0,-.93-j*.28,.075-j*.065),1.82+j*.10,.32,.13,rng)
        for x in (-1.45,1.45):
            p["monument"](x,.04,.55,rng,True)
            slab("low old side wall",(x*1.16,.12,.04),.65,.34,.44,rng)
        for x in (-.96,.96):
            slab("stone lantern base",(x,-.75,.10),.38,.38,.18,rng)
            g["lantern"](x,-.75,.62)
    # Region-specific anchors: all use editable original source; static placement only.
    if r==1:
        place("R01_bamboo_sanctuary",797,534,shrine,1.25,.13)
        place("R01_covered_brook_bridge",320,485,lambda:g["build_world"]("rain_bridge"),.57,math.pi/4,z=float(sample(bed,320,485))+.28)
        place("R01_plum_boulder_shrine",1130,445,lambda:(p["monument"](0,0,1.55,rng),blossom_tree()),1.05,.20)
        # Few tall bamboo landmarks with real cast shadows; the remaining groves retain atlas depth.
        for i,(u,v,s) in enumerate([(185,295,1.10),(537,328,1.12),(1255,282,1.20),(1160,888,1.02),(370,930,.98)]):
            if safe(u,v):place("R01_bamboo_canopy_"+str(i),u,v,lambda:p["bamboo"](0,0,15,3.95,rng),s,rng.uniform(-.5,.5))
    elif r==2:
        place("R02_celestial_ruin_gate",930,525,gate,1.27,.05)
        place("R02_cloudwatch_pagoda",1070,253,lambda:g["build_world"]("cloudwatch_pagoda"),.72,.09)
        # Actual stairs follow the relief's path grade, not a flat repeated stair sticker.
        for i in range(12):
            u=505+i*12;v=753-i*5
            pos=xyz(u,v);o=slab("R02 embedded stair tread",(pos.x,pos.y,pos.z-.035),1.50,.55,.13,rng,"stonework",-.12)
        for i,(u,v,s) in enumerate([(192,329,1.18),(624,290,1.18),(1240,327,1.29),(1350,800,1.17),(446,946,1.14)]):
            if safe(u,v):place("R02_gnarled_pine_"+str(i),u,v,lambda:p["pine"](0,0,3.95,rng),s,rng.uniform(-.6,.6))
    else:
        place("R03_waterside_moon_gate",1105,680,moon_gate,1.20,.10)
        place("R03_blossoming_islet",745,548,blossom_tree,1.13,.23,z=float(sample(top,745,548)))
        for i,(u,v) in enumerate([(320,335),(1160,345),(1210,550)]):
            if safe(u,v):place("R03_wetland_blossom_"+str(i),u,v,blossom_tree,.82,rng.uniform(-.6,.6))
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
    if r==1:ribbon("R01 connected spring brook",BROOK,13)
    if r==3:
        # Upward single water plane intersects the real basin: no artificial white outline.
        z=.451;coords=[(X0,Y0),(X0+(NX-1)*STEP,Y0),(X0+(NX-1)*STEP,Y0+(NY-1)*STEP),(X0,Y0+(NY-1)*STEP)]
        water_mesh("R03 continuous jade basin water",[tuple(xyz(u,v,z)) for u,v in coords],[(0,3,2,1)],[texuv(u,v) for u,v in coords],water_material("R03 shallow depth jade water"))
        ribbon("R03 connected descending cascade",FALL,19)
        # Lotus geometry, leaf veins and clustered flowers float on the actual lake surface.
        leaves=Batch();blooms=Batch();count=0
        for cx,cy in [(352,455),(570,600),(900,445),(1160,560),(735,610)]:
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
        for j in range(180):
            a=rng.uniform(0,TAU);rad=rng.uniform(.05,.95);p0=pos+Vector((rad*math.cos(a),rad*math.sin(a),rng.uniform(0,.01)))
            l0=rng.uniform(.035,.14);foam.blade(p0,(l0*math.cos(a),l0*math.sin(a),.006),.026,"foam")
        foam.finish("R03 broken plunge foam",False)

    objects=[o for o in bpy.context.scene.objects if o.type=="MESH" and o.name not in base_names]
    # Retain the original source's robust evaluated-mesh sanitation, including
    # roof bevels and all authored foliage. No new runtime mesh consumer.
    g["sanitize_render_geometry"](objects)
    return dict(realm=r,art_revision="PXT02_TOTAL_PREMIUM_LANDSCAPE",physical_activation=False,
                mesh_objects=len(objects),vertices=sum(len(o.data.vertices) for o in objects),
                faces=sum(len(o.data.polygons) for o in objects),features=receipts)
