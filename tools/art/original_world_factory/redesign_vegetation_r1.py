#!/usr/bin/env python3
"""VEG-R1: editable vegetation derivative of the exact CI272 R1 source.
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
def parts(mesh):
    parent=list(range(len(mesh.vertices)))
    def root(i):
        while parent[i]!=i:
            parent[i]=parent[parent[i]];i=parent[i]
        return i
    for e in mesh.edges:
        a,b=e.vertices;parent[root(a)]=root(b)
    groups={}
    for i in range(len(parent)):groups.setdefault(root(i),[[],[]])[0].append(i)
    for f in mesh.polygons:groups[root(f.vertices[0])][1].append(f)
    return [v for v in groups.values() if v[1]]
def limits(coords):
    return ([min(v[j] for v in coords) for j in range(3)],
            [max(v[j] for v in coords) for j in range(3)],
            max(math.hypot(v[0],v[1]) for v in coords))
def constrain(v,lo,hi,rad):
    # Box/radius are both convex. Contract toward the nearest point in
    # the box if the point is outside the approved horizontal footprint.
    q=[min(hi[j],max(lo[j],v[j])) for j in range(3)]
    r=math.hypot(q[0],q[1])
    if r>rad:
        anchor=[min(hi[j],max(lo[j],0)) for j in range(2)]
        assert math.hypot(*anchor)<=rad+1e-7
        low,high=0.,1.
        for _ in range(32):
            mid=(low+high)*.5
            trial=[anchor[j]+(q[j]-anchor[j])*mid for j in range(2)]
            if math.hypot(*trial)<=rad:low=mid
            else:high=mid
        q[:2]=[anchor[j]+(q[j]-anchor[j])*low for j in range(2)]
    return q
def classify(kind,name):
    name=name.lower()
    if kind in {"pine","gold","blossom","white","willow"}:
        if "canopy volumes" in name:return "canopy"
        if "canopy highlights" in name:return "crown"
        if "trailing foliage" in name:return "trailing"
    if kind=="bamboo" and "leaf clusters" in name:return "bamboo"
    if kind=="shrub" and "understory" in name:return "shrub"
    if kind=="reed" and "riverbank reeds" in name:return "reed"
    if kind=="lotus" and "lotus petals" in name:return "petal"
    if kind=="lotus" and "floating leaf" in name:return "lotus_leaf"
    if kind=="rock" and "scholar stone" in name:return "stone"
    if kind=="rock" and "moss pockets" in name:return "moss"
    return ""
def palette(bpy,old,role,cache):
    key=(old.name,role)
    if key in cache:return cache[key]
    node=next((n for n in old.node_tree.nodes if n.type=="BSDF_PRINCIPLED"),None) if old.use_nodes else None
    color=tuple(node.inputs["Base Color"].default_value if node else old.diffuse_color)
    mats=[]
    for idx,mul in enumerate((.79,.98,1.13)):
        m=bpy.data.materials.new("VEG_R1_"+role+"_"+old.name+"_"+str(idx));m.use_nodes=True
        p=m.node_tree.nodes.get("Principled BSDF")
        c=tuple(min(1,max(.002,x*mul)) for x in color[:3])+(1,)
        m.diffuse_color=c;p.inputs["Base Color"].default_value=c;p.inputs["Roughness"].default_value=.83
        if role in {"bark","stone","lotus_leaf"}:
            n,l=m.node_tree.nodes,m.node_tree.links
            tc=n.new("ShaderNodeTexCoord");stretch=n.new("ShaderNodeVectorMath");stretch.operation="MULTIPLY"
            stretch.inputs[1].default_value=(6,6,.32) if role=="bark" else (2.2,2.2,3.8) if role=="stone" else (3,3,.2)
            l.new(tc.outputs["Object"],stretch.inputs[0])
            noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=5.5;noise.inputs["Detail"].default_value=3;l.new(stretch.outputs["Vector"],noise.inputs["Vector"])
            bump=n.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.24;bump.inputs["Distance"].default_value=.024;l.new(noise.outputs["Fac"],bump.inputs["Height"]);l.new(bump.outputs["Normal"],p.inputs["Normal"])
            ramp=n.new("ShaderNodeValToRGB");ramp.color_ramp.elements[0].position=.15;ramp.color_ramp.elements[0].color=tuple(x*.73 for x in c[:3])+(1,);ramp.color_ramp.elements[1].position=.85;ramp.color_ramp.elements[1].color=c;l.new(noise.outputs["Fac"],ramp.inputs[0]);l.new(ramp.outputs["Color"],p.inputs["Base Color"])
        mats.append(m)
    cache[key]=mats;return mats
def rebuild(bpy,ob,kind,role,rng,cache):
    """Replace smooth ellipsoid masses with angular cores and folded leaf
    meshes, constrained to each original connected component envelope."""
    old=ob.data;coords=[tuple(v.co) for v in old.vertices]
    # All geometry targets are authored in template coordinates.
    assert max(abs(ob.matrix_world[i][j]-(1 if i==j else 0)) for i in range(4) for j in range(4))<1e-5,ob.name
    verts=[];faces=[];indices=[]
    mats=palette(bpy,old.materials[0],role,cache)
    def face(ids,shade):
        if len(set(ids))<3:return
        # Bound projection may collapse a blade tip. Reject zero-area
        # triangles explicitly before handing topology to Blender.
        origin=verts[ids[0]]
        area=0.
        for j in range(1,len(ids)-1):
            u=[verts[ids[j]][i]-origin[i] for i in range(3)]
            v=[verts[ids[j+1]][i]-origin[i] for i in range(3)]
            c=(u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0])
            area+=math.sqrt(sum(x*x for x in c))*.5
        if area>1e-10:faces.append(tuple(ids));indices.append(shade)
    def add(v):verts.append(tuple(v));return len(verts)-1
    for ids,polys in parts(old):
        points=[coords[i] for i in ids];lo,hi,rad=limits(points)
        center=[(x+y)/2 for x,y in zip(lo,hi)]
        rr=[max(1e-6,(y-x)/2) for x,y in zip(lo,hi)]
        # Stone: retain original boundary vertices, carve inward face relief.
        if role=="stone":
            remap={i:add(coords[i]) for i in ids}
            for f in polys:
                pp=[coords[i] for i in f.vertices]
                c=[sum(v[j] for v in pp)/len(pp) for j in range(3)]
                mid=add(constrain([c[j]+(center[j]-c[j])*.10 for j in range(3)],lo,hi,rad))
                shade=2 if f.normal.z>.58 else 1 if f.normal.z>-.20 else 0
                ix=[remap[i] for i in f.vertices]
                for j in range(len(ix)):face([ix[j],ix[(j+1)%len(ix)],mid],shade)
            continue
        # Floating leaf: real notch and scalloped disk; retain water height.
        if role=="lotus_leaf":
            remap={}
            for i in ids:
                x,y,z=coords[i];ang=math.atan2(y-center[1],x-center[0]);d=math.hypot(x-center[0],y-center[1])
                factor=(.43 if abs(ang)<.19 and d>rr[0]*.6 else 1-.045*(1+math.cos(7*ang)))
                remap[i]=add(constrain([center[0]+(x-center[0])*factor,center[1]+(y-center[1])*factor,z],lo,hi,rad))
            for f in polys:face([remap[i] for i in f.vertices],1 if f.normal.z<.7 else 2)
            continue
        # Keep a smaller connected under-mass for a coherent silhouette.
        # Reed and willow stem paths are retained; leaf blades grow from them.
        long=role in {"reed","trailing"}
        core=.74 if role=="canopy" else .60 if role=="crown" else .64 if role in {"shrub","moss"} else .47
        if long:core=.94
        remap={}
        for i in ids:
            p=coords[i]
            f=core*(.92+.13*rng.random())
            q=[center[j]+(p[j]-center[j])*f for j in range(3)]
            if long:q[2]=p[2]
            remap[i]=add(constrain(q,lo,hi,rad))
        for f in polys:face([remap[i] for i in f.vertices],0 if role in {"canopy","reed","trailing","moss"} else 1)
        count=10 if role=="canopy" else 7 if role=="crown" else 6 if role=="shrub" else 5 if role=="moss" else 6 if role in {"reed","trailing"} else 4
        for k in range(count):
            ang=k*2.3999632297+rng.uniform(-.23,.23)
            dx,dy=math.cos(ang),math.sin(ang)
            base=[center[0]+rr[0]*.17*dx,center[1]+rr[1]*.17*dy,center[2]+rr[2]*rng.uniform(-.25,.25)]
            tip=[center[0]+rr[0]*dx*rng.uniform(.78,1),center[1]+rr[1]*dy*rng.uniform(.78,1),center[2]+rr[2]*rng.uniform(.05,.95)]
            if long:
                # Use real source path vertices as blade roots, not a new
                # plant placement. Willow hangs; reeds flare toward the tip.
                q=points[(k*len(points)//count)%len(points)]
                base=list(q)
                tip=[q[0]+rr[0]*dx*.65,q[1]+rr[1]*dy*.65,q[2]+rr[2]*(.65 if role=="reed" else -.65)]
            elif role=="petal":
                # Radially cupped petal with a pronounced tapered tip.
                a=math.atan2(center[1],center[0])+rng.uniform(-.34,.34);dx,dy=math.cos(a),math.sin(a)
                base=[center[0]-rr[0]*dx*.67,center[1]-rr[1]*dy*.67,center[2]-rr[2]*.30]
                tip=[center[0]+rr[0]*dx*.86,center[1]+rr[1]*dy*.86,center[2]+rr[2]*.86]
            if kind=="pine":width=.13
            elif kind in {"bamboo","willow","reed"}:width=.15
            elif kind=="gold":width=.42
            elif role=="petal":width=.50
            else:width=.34
            mid=[(base[j]+tip[j])*.5 for j in range(3)]
            left=[mid[0]-dy*rr[0]*width,mid[1]+dx*rr[1]*width,mid[2]-rr[2]*.12]
            right=[mid[0]+dy*rr[0]*width,mid[1]-dx*rr[1]*width,mid[2]-rr[2]*.12]
            ridge=[mid[0],mid[1],mid[2]+rr[2]*.27]
            ix=[add(constrain(v,lo,hi,rad)) for v in (base,left,tip,right,ridge)]
            # Folded four-triangle blade. Gold fans get broad shoulders;
            # other species retain lanceolate or petal silhouettes.
            shade=1 if k%3 else 2
            for j in range(4):face([ix[j],ix[(j+1)%4],ix[4]],shade if j<2 else max(0,shade-1))
    me=bpy.data.meshes.new("VEG_R1_"+ob.name)
    me.from_pydata(verts,[],faces);me.validate(verbose=False);me.update()
    for m in mats:me.materials.append(m)
    assert len(me.polygons)==len(indices) and len(me.vertices)>0,ob.name
    for f,i in zip(me.polygons,indices):f.material_index=i;f.use_smooth=False
    ob.data=me
    # Geometry must stay within original object box and radius.
    lo,hi,rad=limits(coords);a,b,r=limits([tuple(v.co) for v in me.vertices])
    assert all(a[j]>=lo[j]-2e-5 and b[j]<=hi[j]+2e-5 for j in range(3)) and r<=rad+2e-5,ob.name
    return {"role":role,"vertices_before":len(coords),"vertices_after":len(me.vertices),"faces_after":len(me.polygons)}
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
         "templates":{},"renders":{},"source_unchanged":False,"runtime_activated":False}
    cache={};total=0
    for name,rows in sorted(g["scenery_templates"].items()):
        kind=name.removeprefix("IMPERIAL_TEMPLATE_").rsplit("_",1)[0]
        col=bpy.data.collections[name];obs=[o for o in col.objects if o.type=="MESH"]
        assert {o.name for o in obs}=={r["name"] for r in rows},name
        old_points=[tuple(o.matrix_world@v.co) for o in obs for v in o.data.vertices]
        lo,hi,rad=limits(old_points);changes={};stems=[]
        for ob in obs:
            role=classify(kind,ob.name)
            if role:
                changes[ob.name]=rebuild(bpy,ob,kind,role,random.Random(seed(name+ob.name)),cache)
            elif kind!="lantern" and any(m and m.name.split(".")[0]=="bark" for m in ob.data.materials):
                stems.append(ob)
        stem_before=geometry_digest(stems,False)
        for ob in stems:
            # Same root/trunk/branch mesh; unique offline bark material.
            ob.data=ob.data.copy()
            for i,m in enumerate(list(ob.data.materials)):
                if m and m.name.split(".")[0]=="bark":ob.data.materials[i]=palette(bpy,m,"bark",cache)[1]
        assert geometry_digest(stems,False)==stem_before
        new_points=[tuple(o.matrix_world@v.co) for o in obs for v in o.data.vertices]
        a0,b0,r0=limits(new_points)
        assert all(a0[j]>=lo[j]-3e-5 and b0[j]<=hi[j]+3e-5 for j in range(3)) and r0<=rad+3e-5,name
        # No lifted water roots. The original floating leaf base is retained.
        if kind=="lotus":assert abs(a0[2]-lo[2])<3e-5,name
        if kind=="lantern":assert not changes and not stems
        else:assert changes,name;total+=1
        out["templates"][name]={"kind":kind,"old_bounds":[lo,hi],"new_bounds":[a0,b0],"old_radius":rad,"new_radius":r0,"geometry_changes":changes,"bark_objects":len(stems)}
        print("VEG_R1_TEMPLATE",name,len(changes),len(stems),flush=True)
    assert total==30 and geometry_digest(protected)==protected_digest and validate_instances()==instance_digest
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
        d=ImageDraw.Draw(sheet);d.text((12,10),"CI285 original source - "+k,fill="white");d.text((684,10),"VEG-R1 new source - "+row["focus_id"],fill="white")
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
