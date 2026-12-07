#!/usr/bin/env python3
"""Complete the existing CI282 native source pack from exact CI272 R1.
No new master scene, geometry, gameplay, Save, or review/demo images.
Retain existing feature sprites and layers byte-for-byte. Export ONLY missing
source objects; the resulting packet is still subject to canonical binding.
"""
import argparse,ast,hashlib,json,math,sys
from collections import Counter,defaultdict
from pathlib import Path

SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
BASE="c9f529f7c098330e525315cf4934fb7e1287236445b81716e6f5fdb11fac9552"
GEOMETRY="d7537a8bdaed3b70d4d98f2a6af068dc78e7c5c60e8be03e5847f4067dc2d14a"
WORKERS="08b959060ffe48d1436ac01fbdea9378cd0ce25a78ed4e111556ebb569a5d4f4"
ROLES=("mining","forestry","herbalism","forging","alchemy","talisman","formation","logistics")
ROOT=Path(__file__).resolve().parent
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def load(p):return json.loads(Path(p).read_text())
def dump(p,v):Path(p).write_text(json.dumps(v,ensure_ascii=False,separators=(",",":")))
def bounds(points):
    return [[min(v[i] for v in points) for i in range(3)],[max(v[i] for v in points) for i in range(3)]]
def source_inputs(base,workers):
    assert sha(base/"manifest.json")==BASE and sha(base/"world_geometry.json")==GEOMETRY
    m=load(base/"manifest.json");g=load(base/"world_geometry.json")
    assert m["source_blend_sha256"]==g["source_blend_sha256"]==SOURCE
    assert sha(workers)==WORKERS
    w=load(workers)
    assert w["base_blend_sha256"]==SOURCE and w["original_scene_meshes_unchanged"] and w["rendered"]
    assert w["counts"]==dict.fromkeys(ROLES,5)
    assert w["walk_route_counts"]=={"mining":5,"forestry":3,"logistics":5}
    slots={k:[] for k in ROLES}
    def xyz(v):
        assert len(v)==3 and all(math.isfinite(x) for x in v)
        return [v[0],-v[1],v[2]]
    for r in w["workers"]:
        assert r["foot_support_checked"] and r["camera_clearance_checked"]
        slot={"xyz":xyz(r["position"]),"plot":r["plot"],"representative_only":r["representative_only"],
              "foot_support_checked":True,"camera_clearance_checked":True}
        if r.get("route"):
            route=r["route"];slot["local_route"]=[xyz(v) for v in route["points"]]
            slot["local_route_length"]=route["length"]
        slots[r["profession"]].append(slot)
    assert sum(map(len,slots.values()))==40
    return m,g,slots

# Same source windows as CI282, validated against the actual manifest counts.
def partition(m,g):
    node=next(n for n in ast.parse((ROOT/"bake_imperial_runtime.py").read_text()).body
              if isinstance(n,ast.Assign) and any(isinstance(t,ast.Name) and t.id=="spec" for t in n.targets))
    spec=ast.literal_eval(node.value)
    claimed=set();reuse={};groups={}
    def select(zone,window,zmin):
        ox,oy,oz=g["plots"][zone]["placement"]["origin"];rows=[]
        for row in g["architecture"][zone]:
            if window is None:rows.append(row);continue
            if row["name"].startswith(("local review foundation","landscaped court","Imperial stone paving union")):continue
            lo,hi=bounds(row["bounds_world"]);a,b,c,d=window
            if lo[0]>=ox+a-.025 and hi[0]<=ox+b+.025 and lo[1]>=oy+c-.025 and hi[1]<=oy+d+.025 and lo[2]>=oz+zmin-.025:
                rows.append(row)
        return rows
    def claim(rows,zone):
        names=[r["name"] for r in rows]
        assert len(names)==len(set(names)) and not set(names)&claimed
        claimed.update(names)
        return {"zone":zone,"kind":"architecture","members":names,
                "bounds_world":bounds([v for r in rows for v in r["bounds_world"]])}
    for key,(zone,win,zmin,rot,label) in spec.items():
        rows=select(zone,win,zmin)
        assert len(rows)==m["sites"][key]["A"]["source_meshes"]
        reuse[key]=claim(rows,zone)
        reuse[key]["file"]=m["sites"][key]["A"]["file"]
        reuse[key]["sha256"]=m["sites"][key]["A"]["sha256"]
        reuse[key]["source_origin_xyz"]=m["sites"][key]["A"]["source_origin_xyz"]
    assert len(claimed)==3698
    for key,zone,window,expected in [
        ("residence_east","residence",(6.2,17.75,-11,.15),217),
        ("residence_north_west","residence",(-17.7,-6.3,1,13),215),
        ("residence_north_east","residence",(6.3,17.7,1,13),215),
        ("medicine","logistics",(6.6,19.7,-3.9,6.9),217),
        ("talisman","manufacturing",(-19,-3.2,5.5,20.2),394),
        ("formation","manufacturing",(3.2,19.5,5.5,20.2),394)]:
        rows=[r for r in select(zone,window,-.01) if r["name"] not in claimed]
        assert len(rows)==expected,(key,len(rows))
        groups[key]=claim(rows,zone)
        groups[key]["feature"]=True
    assert len(claimed)==5350
    # The rest of each compound is common source infrastructure/scenery.
    # It is NOT a grant of unbuilt facilities or a legal occupancy mask.
    for zone,rows in g["architecture"].items():
        rows=[r for r in rows if r["name"] not in claimed]
        if rows:groups["common_"+zone]=claim(rows,zone)
    assert len(claimed)==11956
    chunks=defaultdict(list)
    for r in g["scenery_placements"]:
        x,y=r["source"]["xy"];chunks[(math.floor((x+12)/48),math.floor((y+14)/48))].append(r)
    assert len(chunks)==20 and sum(map(len,chunks.values()))==825
    for (x,y),rows in sorted(chunks.items()):
        groups[f"scenery_{x}_{y}"]={"kind":"scenery","members":[r["id"] for r in rows],
                                 "chunk":[x,y],"source_cell_size":48}
    return reuse,groups

def verify(base,workers,out):
    from PIL import Image
    m,g,slots=source_inputs(base,workers);reuse,groups=partition(m,g)
    result=load(out/"complete_manifest.json")
    assert result["schema"]=="tmb.imperial.living_source.v1" and result["source_blend_sha256"]==SOURCE
    assert result["base_manifest_sha256"]==BASE and result["source_unchanged"]
    assert result["activation"]=="HOLD_CANONICAL_SPATIAL_BINDING"
    assert result["reused_features"]==reuse and set(result["groups"])==set(groups)
    assert result["worker_slots"]["sha256"]==sha(out/"worker_slots.json")
    packet=load(out/"worker_slots.json")
    assert packet["source_receipt_sha256"]==WORKERS and packet["roles"]==slots
    for key,expected in groups.items():
        row=result["groups"][key]
        assert all(row.get(k)==v for k,v in expected.items()),key
        assert row["file"]==key+".png" and sha(out/row["file"])==row["sha256"]
        assert row["pixel_scale"]==1 and row["projection"]==[25,13]
        with Image.open(out/row["file"]) as im:
            assert im.mode=="RGBA" and list(im.size)==row["size"] and im.getbbox()
            assert max(im.size)<=4096
    assert len(result["approaches"])==16
    print("IMPERIAL_LIVING_SOURCE_COMPLETE",len(reuse),"reused features",len(groups),"missing-source groups; 11956 architecture meshes, 825 scenery, 40 source anchors; NOT runtime activation",flush=True)

def render(base,workers,out):
    import bpy
    from mathutils import Vector,Matrix
    from bpy_extras.object_utils import world_to_camera_view
    m,g,slots=source_inputs(base,workers);reuse,groups=partition(m,g)
    source=Path(bpy.data.filepath);assert sha(source)==SOURCE
    receipt=load(source.with_name("art_receipt.json"))
    assert receipt["rendered"] and receipt["architecture_unchanged"] and receipt["blend_sha256"]==SOURCE
    scene=bpy.context.scene;oldcam=scene.camera
    bpy.context.view_layer.update()
    arch={k:[o for o in bpy.data.collections["CI265_guidance" if k=="guidance" else "CI261_"+k].objects if o.type=="MESH"] for k in g["architecture"]}
    assert sum(map(len,arch.values()))==11956
    actual={o.name:o for rows in arch.values() for o in rows}
    assert set(actual)=={r["name"] for rows in g["architecture"].values() for r in rows}
    # Recreate CI282's original ordered selection digest. Sorting in geometry
    # inventory is not equivalent to collection iteration order.
    for key,row in reuse.items():
        names=set(row["members"])
        ordered=[o.name for o in arch[row["zone"]] if o.name in names]
        assert hashlib.sha256(json.dumps(ordered,ensure_ascii=False).encode()).hexdigest()==m["sites"][key]["A"]["source_mesh_names_sha256"]
    scenic=bpy.data.collections["IMPERIAL_NATIVE_SCENERY"].objects
    assert len(scenic)==825
    scenery={"_".join(o.name.split("_",2)[:2]):o for o in scenic}
    assert set(scenery)=={r["id"] for r in g["scenery_placements"]}
    scenery_rows={r["id"]:r for r in g["scenery_placements"]}
    for sid,o in scenery.items():
        assert o.instance_type=="COLLECTION" and o.instance_collection.name==scenery_rows[sid]["template"]
        assert max(abs(o.matrix_world[i][j]-scenery_rows[sid]["matrix_world"][i][j]) for i in range(4) for j in range(4))<1e-5
    # Retain CI278's measured exterior roots; only check the additional
    # planned source approaches. This is not a gameplay navigation graph.
    dg=bpy.context.evaluated_depsgraph_get()
    prefixes=("Imperial stone paving union","landscaped court","local review foundation",
              "Approved 0.5-cell terrain","PLAN_main","PLAN_service","PLAN_external_entries",
              "PLAN_B01","PLAN_B02","PLAN_B03","PLAN_B04","Dressed stone entrance stair")
    def support(x,y):
        hit,loc,normal,_,ob,_=scene.ray_cast(dg,Vector((x,-y,45)),Vector((0,0,-1)),distance=60)
        if not hit or ob is None or not ob.name.startswith(prefixes) or normal.z<.80:return None
        return float(loc.z)
    approaches=[]
    for row in g["approaches"]:
        pts=[];blocked=[]
        for a,b in zip(row["path"],row["path"][1:]):
            count=max(1,math.ceil(math.dist(a,b)/.5))
            for i in range(count+1):
                x=a[0]+(b[0]-a[0])*i/count;y=a[1]+(b[1]-a[1])*i/count
                z=support(x,y)
                probes=[support(x+dx,y+dy) for dx,dy in ((.22,0),(-.22,0),(0,.22),(0,-.22))]
                if z is None or any(v is None or abs(v-z)>.28 for v in probes):
                    blocked.append([x,y]);continue
                if pts and math.dist(pts[-1][:2],[x,y])<=.6 and abs(pts[-1][2]-z)>.30:
                    blocked.append([x,y]);continue
                pts.append([x,y,z])
        approaches.append({"id":row["id"],"status":"SOURCE_CLEAR" if not blocked else "SOURCE_BLOCKED",
                           "samples":pts,"blocked":blocked})
    dump(out/"worker_slots.json",{"schema":"tmb.imperial.work_slots.v1","source_blend_sha256":SOURCE,
                                 "source_receipt_sha256":WORKERS,"roles":slots,
                                 "limits":["CI278 exterior sample positions; not actual actors or jobs",
                                           "Local routes are not global door/warehouse navigation"]})
    rotation=oldcam.rotation_euler.copy();R=rotation.to_matrix()
    right=R@Vector((1,0,0));up=R@Vector((0,1,0));toward=R@Vector((0,0,1))
    cam=bpy.data.objects.new("IMPERIAL_NATIVE_TRANSFER_CAMERA",bpy.data.cameras.new("IMPERIAL_NATIVE_TRANSFER_CAMERA"))
    scene.collection.objects.link(cam);cam.rotation_euler=rotation;cam.data.type="ORTHO";cam.data.clip_end=1000;scene.camera=cam
    # Same original source camera orientation and scene lights/materials.
    # Only isolate original members for each separately addressable sprite.
    saved_visibility={o.name:o.hide_render for o in scene.objects}
    scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.samples=16
    scene.cycles.use_denoising=True;scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.1
    scene.cycles.max_bounces=4;scene.render.threads_mode="FIXED";scene.render.threads=4
    scene.render.film_transparent=True;scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA"
    scene.render.resolution_percentage=100
    result={"schema":"tmb.imperial.living_source.v1","source_blend_sha256":SOURCE,
            "base_manifest_sha256":BASE,"source_unchanged":False,"activation":"HOLD_CANONICAL_SPATIAL_BINDING",
            "reused_features":reuse,"groups":{},"worker_slots":{"file":"worker_slots.json","sha256":sha(out/"worker_slots.json")},
            "approaches":approaches,"limits":["Native-scale source groups, not fixed functional districts",
              "Common groups and scenery chunks still need actual occlusion and placement reconciliation",
              "No new source geometry, no Save or gameplay binding authority"]}
    for key,row in groups.items():
        if row["kind"]=="architecture":
            objects=[actual[n] for n in row["members"]]
            points=[o.matrix_world@Vector(v) for o in objects for v in o.bound_box]
        else:
            objects=[scenery[n] for n in row["members"]];points=[]
            for sid in row["members"]:
                rec=scenery_rows[sid];matrix=Matrix(rec["matrix_world"])
                for template in g["scenery_templates"][rec["template"]]:
                    points.extend(matrix@Vector(v) for v in template["bounds_world"])
        assert objects and points
        names={o.name for o in objects}
        for o in scene.objects:
            if o.type not in {"LIGHT","CAMERA"}:o.hide_render=saved_visibility[o.name] or o.name not in names
        bpy.context.view_layer.update()
        xx=[v.dot(right) for v in points];yy=[v.dot(up) for v in points]
        ppu=25*math.sqrt(2)
        n=max(128,math.ceil((max(max(xx)-min(xx),max(yy)-min(yy))*ppu+80)/64)*64)
        assert n<=4096,(key,n)
        scene.render.resolution_x=n;scene.render.resolution_y=n;cam.data.ortho_scale=n/ppu
        cam.location=right*((min(xx)+max(xx))/2)+up*((min(yy)+max(yy))/2)+toward*200
        bpy.context.view_layer.update()
        def px(v):
            q=world_to_camera_view(scene,cam,Vector(v));return [q.x*n,(1-q.y)*n]
        assert all(2<=p[0]<=n-2 and 2<=p[1]<=n-2 for p in map(px,points)),key
        zero=px((0,0,0));ax=px((1,0,0));ay=px((0,-1,0))
        assert abs(ax[0]-zero[0]-25)<.035 and abs(ax[1]-zero[1]-13)<.035
        assert abs(ay[0]-zero[0]+25)<.035 and abs(ay[1]-zero[1]-13)<.035
        file=out/(key+".png");scene.render.filepath=str(file);bpy.ops.render.render(write_still=True)
        result["groups"][key]={**row,"file":file.name,"sha256":sha(file),"size":[n,n],
                               "pixel_scale":1,"projection":[25,13],"world_zero_px":zero,
                               "depth_range":[min(v.x-v.y for v in points),max(v.x-v.y for v in points)]}
        print("IMPERIAL_LIVING_MISSING_SOURCE",key,len(objects),n,flush=True)
        dump(out/"complete_manifest.json",result)
    assert sha(source)==SOURCE
    result["source_unchanged"]=True;dump(out/"complete_manifest.json",result)
    print("IMPERIAL_LIVING_SOURCE_BAKE_COMPLETE",len(groups),flush=True)

if __name__=="__main__":
    args=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    ap=argparse.ArgumentParser();ap.add_argument("--base",type=Path,required=True);ap.add_argument("--workers",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);ap.add_argument("--verify",action="store_true")
    # CI284: parse only the script arguments, not Blender host flags.
    a=ap.parse_args(args);a.out.mkdir(parents=True,exist_ok=True)
    if a.verify:verify(a.base,a.workers,a.out)
    else:render(a.base,a.workers,a.out)
