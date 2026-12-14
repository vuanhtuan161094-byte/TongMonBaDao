#!/usr/bin/env python3
"""LMI01/02: exact CI447 source layers and combined R1/R6.1 physical route gate.
No live-map replacement, new capacity, Save writes or Godot movement claims.
"""
import argparse,functools,hashlib,heapq,json,math,shutil,struct,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import verify_imperial_living_routes as eng

SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
COMPLETE="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
RECEIPT="57ee41716e8e6dea29f49de6202a526c7d5c76fa6c847266a9bb4bda5a34c838"
ROUTES="5b0d357d80937c183cd11e14a57d6c8784f6f15d5d689c274843f40052bccec1"
MODEL="3765f00ac79fff6ff27a26ff7465755f3bbd606f34d35b769910a6850bb1005a"
BLEND="365f17857b1f09aafec0ac820bbefe05feacb9a82d5871b5588013dd4e6cba95"
RADIUS,HEIGHT,STEP,MAX_STEP,MAX_SPREAD=.24,1.6,.10,.30,.28
ENTRY,JOIN=(154.,126.55),(154.,152.)
APPROACH_ENTRY=(154.,127.8)
RAMP_NAME="KK_lmi_entrance_stone_ramp"

def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def read(p):return json.loads(Path(p).read_text(encoding="utf-8"))
def write(p,v):Path(p).write_text(json.dumps(v,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")

def inputs(render,living,routes):
    rp=render/"mining_architecture_receipt.json"
    assert sha(rp)==RECEIPT
    r=read(rp)
    assert r["schema"]=="tmb.mining.architecture.r6.1" and r["complete"] and r["source_unchanged"]
    assert r["geometry_gate"]=="PASS_SOURCE_PROBES" and r["new_meshes"]==383
    assert r["source_sha256"]==SOURCE and r["complete_manifest_sha256"]==COMPLETE
    assert r["clear_anchors"]==r["clear_routes"]==10
    assert len(r["candidate_anchors"])==len(r["candidate_routes"])==10
    assert r["native_projection"]==[25,13] and r["local_origin_blender"]==[154.,-130.,.32]
    assert (r["probe_radius"],r["body_height"],r["route_spacing_max"])==(RADIUS,HEIGHT,STEP)
    assert r["model"]["sha256"]==MODEL and r["editable_source"]["sha256"]==BLEND
    assert len(r["renders"])==11
    for row in [*r["renders"].values(),r["model"],r["editable_source"]]:
        assert Path(row["file"]).name==row["file"] and sha(render/row["file"])==row["sha256"],row["file"]
    for row in r["renders"].values():
        with (render/row["file"]).open("rb") as f:h=f.read(33)
        assert h[:8]==b"\x89PNG\r\n\x1a\n" and h[12:16]==b"IHDR"
        assert list(struct.unpack(">II",h[16:24]))==row["size"] and h[25]==6
    mp=living/"complete_manifest.json"
    assert sha(mp)==COMPLETE
    m=read(mp)
    assert sha(living/"worker_slots.json")==m["worker_slots"]["sha256"]
    assert read(living/"worker_slots.json")["roles"]["mining"]==r["existing_exterior_slots"]
    feature=set(m["reused_features"]["mine"]["members"]);common=set(m["groups"]["common_mining"]["members"])
    replaced=set(r["open_replacement_members"]);retained=set(r["open_retained_feature_members"])
    assert not replaced&retained and replaced|retained==feature and len(replaced)==48 and len(retained)==24
    assert common==set(r["preserved_common_members"]) and not common&feature
    assert sha(routes)==ROUTES
    q=read(routes)
    assert q["complete"] and q["source_blend_sha256"]==SOURCE and q["complete_manifest_sha256"]==COMPLETE
    assert q["expected_records"]==q["completed_records"]==58
    assert (q["step"],q["body_height"],q["max_step"],q["max_spread"])==(STEP,HEIGHT,MAX_STEP,MAX_SPREAD)
    haul=next(v for v in q["records"] if v["id"]=="lam_thanh_vu")
    assert haul["status"]=="EVALUATED_SAMPLED_CLEAR" and not haul["holds"]
    joins=[i for i,v in enumerate(haul["samples_xyz"]) if tuple(v[:2])==JOIN]
    assert len(joins)==1 and joins[0]<len(haul["samples_xyz"])-1
    assert all(v["status"]=="SOURCE_CLEAR" for v in r["candidate_anchors"])
    assert all(v["status"]=="SOURCE_CLEAR" and not v["blocked"] for v in r["candidate_routes"])
    approach=next(v for v in q["records"] if v["id"]=="approach:mine")
    assert approach["status"]=="EVALUATED_SAMPLED_CLEAR" and not approach["holds"]
    assert q["radius"]==.22 and tuple(approach["path_xy"][0])==JOIN and tuple(approach["path_xy"][-1])==APPROACH_ENTRY
    assert tuple(approach["samples_xyz"][-1][:2])==APPROACH_ENTRY
    return r,haul["samples_xyz"][joins[0]:],joins[0],approach

def stage(render,r,out):
    pack=out/"candidate_layers";pack.mkdir(parents=True,exist_ok=True)
    m={"schema":"tmb.mining.r61.layer_candidate.v1","source_ci":447,"source_receipt_sha256":RECEIPT,
       "original_complete_manifest_sha256":COMPLETE,"source_model_sha256":MODEL,"projection":r["native_projection"],
       "activation":"HOLD_NOT_RUNTIME","capacity_unchanged":True,
       "closed_policy":"retain actual original R1 feature and common_mining; review image is not runtime",
       "open_policy":"registered native context composite contains common_mining, retained feature and new cutaway; never overlay original duplicates; depth/actor occlusion consumer not yet accepted",
       "replaced_feature_members":r["open_replacement_members"],"retained_feature_members":r["open_retained_feature_members"],
       "common_members":r["preserved_common_members"],"layers":{}}
    for key,name in [("open_context","mine_R6_1_OPEN_context"),("open_geometry","mine_R6_1_OPEN_geometry"),
                     ("detail_review","mine_R6_1_OPEN_detail_240"),("closed_review","mine_R6_1_CLOSED_original")]:
        row=dict(r["renders"][name]);shutil.copyfile(render/row["file"],pack/row["file"])
        assert sha(pack/row["file"])==row["sha256"]
        scale=row["pixels_per_source_unit"]/(25*math.sqrt(2))
        assert abs(scale-(2.4 if key=="detail_review" else 1.0))<.0001
        row["native_rect"]=[-row["world_zero_px"][0]/scale,-row["world_zero_px"][1]/scale,row["size"][0]/scale,row["size"][1]/scale]
        m["layers"][key]=row
    write(pack/"manifest.json",m)
    print("LMI01 EXACT CI447 SOURCE LAYERS STAGED; NOT RUNTIME",flush=True)

def build_entrance_ramp(collection,floor_obj,approach_z):
    """Real closed stone ramp, with the original source kept immutable."""
    import bpy,bmesh
    # CI448: the .74 floor ends at y126.8; CI291 approach starts at y127.8.
    # Overlap the original landing by .42 with no coplanar top faces.
    half=1.30
    top=[(126.38,.748),(126.82,.748),(127.80,approach_z+.014)]
    bottom=min(approach_z,.74)-.18
    assert all(abs(b[1]-a[1])/(b[0]-a[0])<.75 for a,b in zip(top,top[1:]))
    verts=[(154.+dx,-y,z) for y,z in top for dx in (-half,half)]
    verts.extend((154.+dx,-y,bottom) for y,_ in top for dx in (-half,half))
    n=len(top)*2;faces=[]
    for i in range(len(top)-1):
        a=2*i;b=a+2
        faces.extend([(a,b,b+1,a+1),(a+n,a+n+1,b+n+1,b+n)])
    boundary=[0,2,4,5,3,1]
    for a,b in zip(boundary,boundary[1:]+boundary[:1]):
        faces.append((a,a+n,b+n,b))
    mesh=bpy.data.meshes.new(RAMP_NAME);mesh.from_pydata(verts,[],faces);mesh.update()
    mesh.materials.append(floor_obj.data.materials[0])
    bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    assert all(e.is_manifold for e in bm.edges) and len(bm.faces)==10
    bm.to_mesh(mesh);bm.free();mesh.update()
    ob=bpy.data.objects.new(RAMP_NAME,mesh);collection.objects.link(ob)
    return ob,{"object":ob.name,"profile_source_xy_z":[[154.,y,z] for y,z in top],
               "width":2*half,"base_z":bottom,"approach_measured_z":approach_z,
               "material":floor_obj.data.materials[0].name,"closed_manifold":True}

def render_connection_layers(scene,collection,r,out,result):
    """Actual Blender evidence of the appended ramp, registered to R1."""
    import bpy
    from mathutils import Vector
    from bpy_extras.object_utils import world_to_camera_view
    pack=out/"candidate_layers";manifest=read(pack/"manifest.json")
    model=pack/"Imperial_Mine_R61_connected_candidate.blend"
    # CI449 completed all geometry probes, then failed when iterating
    # collection.all_objects after libraries.write: a null RNA object was
    # exposed by Blender's library serialization. Snapshot valid linked IDs
    # before rendering, prove exact mesh/light membership, and save last.
    collection_name=collection.name
    linked=[o for o in collection.all_objects if o is not None]
    mesh_names={o.name for o in linked if o.type=="MESH"}
    light_names={o.name for o in linked if o.type=="LIGHT"}
    assert len(mesh_names)==r["new_meshes"]+1 and RAMP_NAME in mesh_names
    assert len(light_names)==r["local_light_count"]
    scene_objects={o.name:o for o in scene.objects if o is not None}
    retained=set(r["preserved_common_members"])|set(r["open_retained_feature_members"])
    assert (retained|mesh_names|light_names)<=set(scene_objects)
    assert not set(r["open_replacement_members"])&set(scene_objects)
    rot=scene.camera.rotation_euler.to_matrix()
    right,up,toward=(rot@Vector(v) for v in ((1,0,0),(0,1,0),(0,0,1)))
    allowed=retained|mesh_names
    for name,o in scene_objects.items():
        if o.type not in {"LIGHT","CAMERA"}:
            o.hide_render=o.hide_render or name not in allowed
    for name in mesh_names|light_names:scene_objects[name].hide_render=False
    assert all(not scene_objects[name].hide_render for name in mesh_names|light_names)
    bpy.context.view_layer.update()
    print("LMI_CONNECTED_RENDER_MEMBERS",len(mesh_names),len(light_names),len(retained),flush=True)
    cam=bpy.data.objects.new("KK_LMI_CONNECTION_CAMERA",bpy.data.cameras.new("KK_LMI_CONNECTION_CAMERA"))
    scene.collection.objects.link(cam);cam.rotation_euler=rot.to_euler();cam.data.type="ORTHO";cam.data.clip_end=1000
    scene.camera=cam;scene.render.engine="CYCLES";scene.cycles.device="CPU"
    scene.cycles.use_denoising=True;scene.cycles.use_adaptive_sampling=True;scene.cycles.max_bounces=4
    scene.render.threads_mode="FIXED";scene.render.threads=4;scene.render.film_transparent=True
    scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA";scene.render.resolution_percentage=100
    native=25*math.sqrt(2)
    def capture(key,name,n,ppu,cx,cy,samples,expected_zero=None):
        scene.render.resolution_x=n;scene.render.resolution_y=n;cam.data.ortho_scale=n/ppu
        cam.location=right*cx+up*cy+toward*200
        scene.cycles.samples=samples;scene.cycles.adaptive_threshold=.028 if samples==80 else .055
        bpy.context.view_layer.update()
        def px(v):
            q=world_to_camera_view(scene,cam,Vector(v))
            return [q.x*n,(1-q.y)*n]
        zero=px((0,0,0));ax=px((1,0,0));ay=px((0,-1,0));factor=ppu/native
        assert abs(ax[0]-zero[0]-25*factor)<.07 and abs(ax[1]-zero[1]-13*factor)<.07
        assert abs(ay[0]-zero[0]+25*factor)<.07 and abs(ay[1]-zero[1]-13*factor)<.07
        if expected_zero is not None:assert max(abs(a-b) for a,b in zip(zero,expected_zero))<.08
        path=pack/(name+".png");scene.render.filepath=str(path);bpy.ops.render.render(write_still=True)
        assert path.stat().st_size>1000
        manifest["layers"][key]={"file":path.name,"sha256":sha(path),"size":[n,n],"world_zero_px":zero,
            "pixels_per_source_unit":ppu,"native_rect":[-zero[0]/factor,-zero[1]/factor,n/factor,n/factor],
            "source_context":True,"actual_ramp_geometry":True,"cycles_samples":samples}
    old=manifest["layers"]["open_context"];n=old["size"][0];assert old["size"]==[n,n]
    zero=old["world_zero_px"]
    capture("open_context_connected","mine_R61_connected_context",n,native,(n/2-zero[0])/native,(zero[1]-n/2)/native,40,zero)
    focus=Vector((154.,-127.1,.55))
    capture("ramp_detail_240","mine_R61_entrance_ramp_240",640,native*2.4,focus.dot(right),focus.dot(up),80)
    # Both real images and their registration have passed before serialization.
    # Do not iterate transient Blender RNA collection entries after writing.
    bpy.data.libraries.write(str(model),{collection},fake_user=True,compress=True)
    assert model.stat().st_size>10000
    manifest["connected_source"]={"file":model.name,"sha256":sha(model),"collection":collection_name}
    manifest["render_membership"]={"candidate_meshes":len(mesh_names),"candidate_lights":len(light_names),"retained_members":len(retained)}
    manifest["schema"]="tmb.mining.r61.layer_candidate.v2"
    manifest["connection_geometry_gate"]=result["geometry_gate"]
    manifest["activation"]="HOLD_NOT_RUNTIME"
    manifest["open_policy"]="Use connected context instead of original duplicate layers. Depth/actor consumer still HOLD."
    write(pack/"manifest.json",manifest)
    return {"model":manifest["connected_source"],"context":manifest["layers"]["open_context_connected"],
            "detail":manifest["layers"]["ramp_detail_240"]}

def verify(render,r,tail,join_index,approach,out):
    import bpy
    from mathutils import Vector
    source=Path(bpy.data.filepath);assert sha(source)==SOURCE
    scene=bpy.context.scene;original=set(bpy.data.objects.keys())
    replaced=set(r["open_replacement_members"])
    assert replaced<=original and set(r["open_retained_feature_members"])<=original
    assert set(r["preserved_common_members"])<=original
    # Replace only in disposable evaluated memory; never save the original.
    for n in sorted(replaced):bpy.data.objects.remove(bpy.data.objects[n],do_unlink=True)
    name=r["editable_source"]["collection"]
    with bpy.data.libraries.load(str(render/r["editable_source"]["file"]),link=False) as (src,dst):
        assert name in src.collections
        dst.collections=[name]
    collection=dst.collections[0];assert collection is not None and collection.name==name
    scene.collection.children.link(collection)
    meshes=[o for o in collection.all_objects if o.type=="MESH"]
    assert len(meshes)==383 and not {o.name for o in meshes}&original
    floor_name="KK_continuous_floor_and_landing"
    floor_obj=next(o for o in meshes if o.name==floor_name)
    assert len(floor_obj.data.materials)>0
    # Reuse CI291 actual evaluated triangle index; only the exact new floor
    # joins its support whitelist, never decorative stone or water.
    eng.SUPPORT=(*eng.SUPPORT,floor_name)
    bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get()
    index=eng.EvaluatedRayIndex(dg)
    down,up=Vector((0,0,-1)),Vector((0,0,1))
    ring=[(0.,0.)]+[(RADIUS*math.cos(i*math.pi/4),RADIUS*math.sin(i*math.pi/4)) for i in range(8)]
    def cast(origin,direction,distance):
        hit,tie=index.cast(origin,direction,distance)
        if tie:
            ok,p,n,_,ob,_=scene.ray_cast(dg,origin,direction,distance=distance)
            return (float((p-origin).length),float(p.z),float(n.z),ob.name if ob else "") if ok else None
        return hit
    def ray(x,y,z,direction,distance):return cast(Vector((x,-y,z)),direction,distance)
    for x,y in [ENTRY,JOIN,tuple(tail[-1][:2]),*(tuple(a["xyz"][:2]) for a in r["candidate_anchors"])]:
        o=Vector((x,-y,45.));hit=cast(o,down,55.)
        ok,p,n,_,ob,_=scene.ray_cast(dg,o,down,distance=55.)
        assert (hit is not None)==ok,("ray parity",x,y)
        if ok:assert abs(hit[0]-(p-o).length)<.002 and eng.surface_class(hit[3],hit[2])==eng.surface_class(ob.name,n.z),("ray parity",x,y)
    def key(x,y):return round(x,7),round(y,7)
    @functools.lru_cache(maxsize=160000)
    def floor(x,y):
        top=45.
        for _ in range(32):
            hit=ray(x,y,top,down,max(.001,top+10))
            if hit is None:return None,"no_support",""
            _,z,n,obj=hit;cls=eng.surface_class(obj,n)
            if cls=="water":return None,"water",obj
            if cls=="support":return z,"",obj
            if z>=top-1e-5:return None,"no_ray_progress",obj
            top=z-.001
            if top< -10:break
        return None,"no_approved_floor",""
    approach_z,why,obj=floor(*key(*APPROACH_ENTRY))
    assert not why and approach_z is not None and abs(approach_z-float(approach["samples_xyz"][-1][2]))<.025,(approach_z,why,obj)
    ramp,ramp_info=build_entrance_ramp(collection,floor_obj,approach_z)
    eng.SUPPORT=(*eng.SUPPORT,RAMP_NAME)
    bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get()
    index=eng.EvaluatedRayIndex(dg);floor.cache_clear()
    origin=Vector((ENTRY[0],-ENTRY[1],45.));hit=cast(origin,down,55.)
    ok,p,n,_,ob,_=scene.ray_cast(dg,origin,down,distance=55.)
    assert ok and hit is not None and abs(hit[0]-(p-origin).length)<.002 and eng.surface_class(hit[3],hit[2])==eng.surface_class(ob.name,n.z)
    assert floor(*key(*ENTRY))[2]==RAMP_NAME
    @functools.lru_cache(maxsize=100000)
    def point(x,y):
        vals=[floor(*key(x+dx,y+dy)) for dx,dy in ring]
        bad=next((v for v in vals if v[0] is None),None)
        if bad:return bad
        z=vals[0][0];obj=vals[0][2]
        if max(abs(v[0]-z) for v in vals)>MAX_SPREAD:return None,"foot_spread",obj
        for (dx,dy),v in zip(ring,vals):
            bottom=max(z,v[0])+.055
            if bottom<z+HEIGHT:
                hit=ray(x+dx,y+dy,bottom,up,z+HEIGHT-bottom)
                if hit:return None,"body_vertical_hit",hit[3]
        for h in (.24,.60,1.10,1.50):
            for dx,dy in ring[1:]:
                hit=ray(x,y,z+h,Vector((dx,-dy,0)).normalized(),RADIUS)
                if hit:return None,"body_side_hit",hit[3]
        return z,"",obj
    def scan(path,start_z=None,end_z=None):
        xy=eng.dense(path);samples=[];holds=[];prev=None
        for i,(x,y) in enumerate(xy):
            z,why,obj=point(*key(x,y))
            if z is not None:
                if i==0 and start_z is not None and abs(z-start_z)>.025:why="start_height_mismatch"
                if i==len(xy)-1 and end_z is not None and abs(z-end_z)>.025:why="end_height_mismatch"
                if prev is not None and abs(z-prev)>MAX_STEP:why="step_height"
            if why:holds.append({"i":i,"xy":[x,y],"z":z,"reason":why,"object":obj})
            samples.append([x,y,z]);prev=z
        return {"samples_xyz":samples,"sample_count":len(samples),"holds":holds}
    # Reverse the exact CI291 approach, but recheck with the .24-radius
    # body and unchanged height, spacing, step and spread limits.
    def corridor(v):return 151.<=v[0]<=157. and ENTRY[1]<=v[1]<=JOIN[1]
    def edge(a,b):return corridor(a) and corridor(b) and not scan([a,b])["holds"]
    def detour(a,b,bad):
        if edge(a,b):return [a,b]
        dx,dy=b[0]-a[0],b[1]-a[1];length=math.hypot(dx,dy)
        if length<1e-7:return None
        for w in (.25,-.25,.5,-.5,.75,-.75,1.,-1.,1.5,-1.5):
            ox,oy=-dy*w/length,dx*w/length
            patch=[a,(a[0]+ox,a[1]+oy),(b[0]+ox,b[1]+oy),b]
            if all(corridor(v) for v in patch) and not scan(patch)["holds"]:return patch
        lo=(max(151.,min(v[0] for v in [a,b]+bad)-1.5),max(ENTRY[1],min(v[1] for v in [a,b]+bad)-1.5))
        hi=(min(157.,max(v[0] for v in [a,b]+bad)+1.5),min(JOIN[1],max(v[1] for v in [a,b]+bad)+1.5))
        if max(hi[j]-lo[j] for j in (0,1))>9:return None
        spacing=.25;origin=tuple(math.floor(v/spacing)*spacing for v in lo)
        def grid(k):return key(origin[0]+k[0]*spacing,origin[1]+k[1]*spacing)
        def inside(k):
            v=grid(k);return corridor(v) and all(lo[j]<=v[j]<=hi[j] for j in (0,1))
        def near(v):
            k=tuple(round((v[j]-origin[j])/spacing) for j in (0,1))
            return sorted(((k[0]+i,k[1]+j) for i in range(-2,3) for j in range(-2,3) if inside((k[0]+i,k[1]+j))),key=lambda u:math.dist(grid(u),v))
        starts=[k for k in near(a) if edge(a,grid(k))]
        goals={k for k in near(b) if edge(grid(k),b)}
        if not starts or not goals:return None
        queue=[];costs={};parents={};visited=set()
        for k in starts:
            costs[k]=math.dist(a,grid(k));parents[k]=None
            heapq.heappush(queue,(costs[k]+math.dist(grid(k),b),costs[k],k))
        while queue and len(visited)<1800:
            _,cost,k=heapq.heappop(queue)
            if k in visited:continue
            visited.add(k)
            if k in goals:
                seq=[k]
                while parents[seq[-1]] is not None:seq.append(parents[seq[-1]])
                patch=[a]+[grid(v) for v in reversed(seq)]+[b]
                if not scan(patch)["holds"]:return patch
            for i,j in ((1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)):
                nxt=(k[0]+i,k[1]+j)
                if not inside(nxt) or nxt in visited:continue
                v=grid(nxt);nc=cost+math.dist(grid(k),v)
                if nc>=costs.get(nxt,math.inf) or not edge(grid(k),v):continue
                costs[nxt]=nc;parents[nxt]=k
                heapq.heappush(queue,(nc+math.dist(v,b),nc,nxt))
        return None
    def repair(path,initial):
        result=initial
        for _ in range(2):
            if not result["holds"]:break
            xy=[tuple(v[:2]) for v in result["samples_xyz"]]
            blocked={h["i"] for h in result["holds"]};clusters=[]
            for h in result["holds"]:
                if not clusters or h["i"]-clusters[-1][-1]["i"]>8:clusters.append([h])
                else:clusters[-1].append(h)
            candidate=list(xy)
            for cluster in reversed(clusters):
                l=max(0,cluster[0]["i"]-5);rr=min(len(xy)-1,cluster[-1]["i"]+5)
                if l in blocked or rr in blocked:continue
                patch=detour(xy[l],xy[rr],[tuple(h["xy"]) for h in cluster])
                if patch is not None:candidate=candidate[:l]+patch+candidate[rr+1:]
            after=scan(candidate,.74,float(tail[0][2]))
            if len(after["holds"])>=len(result["holds"]):break
            path,result=candidate,after
        return path,result
    candidates=[("ci291_approach_rechecked",[ENTRY]+[tuple(v) for v in reversed(approach["path_xy"])]),("center",[ENTRY,JOIN])]
    for off in (-1.,1.,-1.5,1.5):
        candidates.append(("access_offset_"+str(off),[ENTRY,(154.+off,128.),(154.+off,146.),JOIN]))
    tries=[];chosen=None;connector=None
    for label,path in candidates:
        initial=scan(path,.74,float(tail[0][2]))
        path,result=repair(path,initial)
        tries.append({"id":label,"waypoints_xy":path,"sample_count":result["sample_count"],"initial_holds":initial["holds"],"holds":result["holds"]})
        if not result["holds"]:chosen=label;connector=result;break
    tail_check=scan([v[:2] for v in tail],float(tail[0][2]),float(tail[-1][2]))
    direction=scene.camera.rotation_euler.to_matrix()@Vector((0,0,1))
    rows=[];anchors={a["id"]:a for a in r["candidate_anchors"]}
    for rec in r["candidate_routes"]:
        a=anchors[rec["id"].removeprefix("aisle_to_")]
        path=[[154.+v[0],130.-v[1]] for v in reversed(rec["waypoints_local"])]
        assert math.dist(path[-1],ENTRY)<1e-6 and math.dist(path[0],a["xyz"][:2])<1e-4
        local=scan(path,float(a["xyz"][2]),.74)
        los=[]
        for h in (.5,1.15):
            o=Vector((a["xyz"][0],-a["xyz"][1],a["xyz"][2]+h))+direction*.025
            hit=cast(o,direction,50.)
            if hit:los.append(hit[3])
        eligible=not local["holds"] and not los and connector is not None and not tail_check["holds"]
        row={"station":a["id"],"ore_appearance":a["ore_appearance"],"facing":a["facing"],"local_probe_count":local["sample_count"],
             "local_holds":local["holds"],"camera_occluders":los,"status":"SOURCE_SAMPLED_CLEAR" if eligible else "HOLD"}
        if eligible:
            assert math.dist(local["samples_xyz"][-1],connector["samples_xyz"][0])<.025
            assert math.dist(connector["samples_xyz"][-1],tail_check["samples_xyz"][0])<.025
            row["samples_xyz"]=local["samples_xyz"]+connector["samples_xyz"][1:]+tail_check["samples_xyz"][1:]
        rows.append(row)
    passed=all(v["status"]=="SOURCE_SAMPLED_CLEAR" for v in rows)
    result={"schema":"tmb.mining.r61.connection_evidence.v2","source_ci":447,"source_receipt_sha256":RECEIPT,
        "source_blend_sha256":SOURCE,"original_complete_manifest_sha256":COMPLETE,"prior_route_ci":291,"prior_route_sha256":ROUTES,
        "removed_only_in_memory":sorted(replaced),"source_unchanged":sha(source)==SOURCE,
        "entry_xy":ENTRY,"existing_haul_join_xy":JOIN,"existing_haul_join_index":join_index,
        "probe_radius":RADIUS,"body_height":HEIGHT,"spacing_max":STEP,"max_step":MAX_STEP,"max_spread":MAX_SPREAD,
        "index":index.stats,"entrance_ramp":ramp_info,"prior_approach_id":approach["id"],"prior_approach_radius":.22,
        "connector_attempts":tries,"chosen_connector":chosen,
        "warehouse_tail_probe_count":tail_check["sample_count"],"warehouse_tail_holds":tail_check["holds"],
        "station_routes":rows,"clear_station_routes":sum(v["status"]=="SOURCE_SAMPLED_CLEAR" for v in rows),
        "geometry_gate":"PASS_SOURCE_SAMPLED_CONNECTION" if passed else "HOLD_PHYSICAL_CONNECTION",
        "activation":"HOLD_NATIVE_RUNTIME_AND_OWNER_ACCEPTANCE",
        "limits":"Sampled foot/body/camera rays only; not continuous collision sweep, multi-actor avoidance, native interpolation, sprite contact or gameplay proof. No new resource/capacity/Save."}
    assert result["source_unchanged"];write(out/"mining_physical_route_receipt.json",result)
    print("LMI02",result["geometry_gate"],result["clear_station_routes"],"/10",flush=True)
    result["connected_candidate_art"]=render_connection_layers(scene,collection,r,out,result)
    assert sha(source)==SOURCE
    write(out/"mining_physical_route_receipt.json",result)
    assert passed,"Physical connection HOLD; exact receipt exported; no runtime activation"

def main():
    argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    p=argparse.ArgumentParser()
    for k in ("render","living","routes","out"):p.add_argument("--"+k,type=Path,required=True)
    p.add_argument("--stage-only",action="store_true")
    a=p.parse_args(argv);a.out.mkdir(parents=True,exist_ok=True)
    r,tail,join,approach=inputs(a.render,a.living,a.routes);stage(a.render,r,a.out)
    if not a.stage_only:verify(a.render,r,tail,join,approach,a.out)

if __name__=="__main__":main()
