#!/usr/bin/env python3
"""LMI01/02: exact CI447 source layers and combined R1/R6.1 physical route gate.
No live-map replacement, new capacity, Save writes or Godot movement claims.
"""
import argparse,functools,hashlib,json,math,shutil,struct,sys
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
    return r,haul["samples_xyz"][joins[0]:],joins[0]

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

def verify(render,r,tail,join_index,out):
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
    assert any(o.name==floor_name for o in meshes)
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
    candidates=[("center",[ENTRY,JOIN])]
    for off in (-1.,1.,-1.5,1.5):
        candidates.append(("access_offset_"+str(off),[ENTRY,(154.+off,128.),(154.+off,146.),JOIN]))
    tries=[];chosen=None;connector=None
    for label,path in candidates:
        result=scan(path,.74,float(tail[0][2]))
        tries.append({"id":label,"waypoints_xy":path,"sample_count":result["sample_count"],"holds":result["holds"]})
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
    result={"schema":"tmb.mining.r61.connection_evidence.v1","source_ci":447,"source_receipt_sha256":RECEIPT,
        "source_blend_sha256":SOURCE,"original_complete_manifest_sha256":COMPLETE,"prior_route_ci":291,"prior_route_sha256":ROUTES,
        "removed_only_in_memory":sorted(replaced),"source_unchanged":sha(source)==SOURCE,
        "entry_xy":ENTRY,"existing_haul_join_xy":JOIN,"existing_haul_join_index":join_index,
        "probe_radius":RADIUS,"body_height":HEIGHT,"spacing_max":STEP,"max_step":MAX_STEP,"max_spread":MAX_SPREAD,
        "index":index.stats,"connector_attempts":tries,"chosen_connector":chosen,
        "warehouse_tail_probe_count":tail_check["sample_count"],"warehouse_tail_holds":tail_check["holds"],
        "station_routes":rows,"clear_station_routes":sum(v["status"]=="SOURCE_SAMPLED_CLEAR" for v in rows),
        "geometry_gate":"PASS_SOURCE_SAMPLED_CONNECTION" if passed else "HOLD_PHYSICAL_CONNECTION",
        "activation":"HOLD_NATIVE_RUNTIME_AND_OWNER_ACCEPTANCE",
        "limits":"Sampled foot/body/camera rays only; not continuous collision sweep, multi-actor avoidance, native interpolation, sprite contact or gameplay proof. No new resource/capacity/Save."}
    assert result["source_unchanged"];write(out/"mining_physical_route_receipt.json",result)
    print("LMI02",result["geometry_gate"],result["clear_station_routes"],"/10",flush=True)
    assert passed,"Physical connection HOLD; exact receipt exported; no runtime activation"

def main():
    argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    p=argparse.ArgumentParser()
    for k in ("render","living","routes","out"):p.add_argument("--"+k,type=Path,required=True)
    p.add_argument("--stage-only",action="store_true")
    a=p.parse_args(argv);a.out.mkdir(parents=True,exist_ok=True)
    r,tail,join=inputs(a.render,a.living,a.routes);stage(a.render,r,a.out)
    if not a.stage_only:verify(a.render,r,tail,join,a.out)

if __name__=="__main__":main()
