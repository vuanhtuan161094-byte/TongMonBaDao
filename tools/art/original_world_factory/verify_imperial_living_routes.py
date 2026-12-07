#!/usr/bin/env python3
"""Q04: read-only evaluated R1 route verification; reuse CI285, never render.

The packet contains sampled exterior route evidence, not collision-body or
runtime placement authority. Keep original endpoints and hold any unresolved
route. No scene changes, asset rebuild, gameplay or Save writes.
"""
import argparse
import functools
import hashlib
import heapq
import json
import math
import sys
from pathlib import Path

SOURCE = "5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
GEOMETRY = "d7537a8bdaed3b70d4d98f2a6af068dc78e7c5c60e8be03e5847f4067dc2d14a"
COMPLETE = "84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
SLOTS = "7ddc71a3f8c847c3933e08efdf0972452f9edb61b34fa9aeafa1101c790de8aa"
ROUTES = "56a18ea6d0106b0eb6078bac6d7e6c82a4956e47e3db0a7ead95266af695c062"
SAVE = "fa7c84a3b98217ae968ccbdc9163ee2542c85f69958c9294bd76cc2edf713ef2"
WORKER_SOURCE = "08b959060ffe48d1436ac01fbdea9378cd0ce25a78ed4e111556ebb569a5d4f4"
RADIUS, HEIGHT, STEP = .22, 1.6, .10
MAX_STEP, MAX_SPREAD = .30, .28
SUPPORT = ("Imperial stone paving union", "landscaped court",
           "local review foundation", "Dressed stone entrance stair",
           "Approved 0.5-cell terrain", "PLAN_main", "PLAN_service",
           "PLAN_external_entries", "PLAN_B01", "PLAN_B02", "PLAN_B03", "PLAN_B04")
INLAYS = {"INLAY_imperial_medallion", "INLAY_main_edge", "INLAY_service_edge"}
WATER = {"PLAN_east_connector", "PLAN_east_lake", "PLAN_lotus_lake",
         "PLAN_north_stream", "PLAN_south_lake", "PLAN_south_outlet", "PLAN_south_river"}
HELD_SLOT = ("forestry", 2)

def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()

def load(path):
    return json.loads(Path(path).read_text())

def join(*parts):
    result = []
    for part in parts:
        assert len(part) >= 2
        if result:
            assert math.dist(result[-1], part[0]) < 1e-5, ("discontinuous source route", result[-1], part[0])
            result.extend(part[1:])
        else:
            result.extend(part)
    return result

def dense(path):
    result = []
    for a, b in zip(path, path[1:]):
        n = max(1, math.ceil(math.dist(a, b)/STEP))
        result.extend((round(a[0]+(b[0]-a[0])*i/n, 7),
                       round(a[1]+(b[1]-a[1])*i/n, 7)) for i in range(n))
    return result + [tuple(path[-1])]

def inputs(base, complete, routes):
    assert sha(base/"world_geometry.json") == GEOMETRY
    assert sha(complete/"complete_manifest.json") == COMPLETE
    assert sha(complete/"worker_slots.json") == SLOTS
    assert sha(routes) == ROUTES
    geo, manifest, slots, data = (load(base/"world_geometry.json"),
        load(complete/"complete_manifest.json"),load(complete/"worker_slots.json"),load(routes))
    assert geo["source_blend_sha256"] == manifest["source_blend_sha256"] == data["source_blend_sha256"] == SOURCE
    assert manifest["source_unchanged"] and manifest["activation"] == "HOLD_CANONICAL_SPATIAL_BINDING"
    assert slots["source_receipt_sha256"] == data["source_worker_receipt_sha256"] == WORKER_SOURCE
    assert len(manifest["groups"]) == 35
    for rec in manifest["groups"].values():
        assert sha(complete/rec["file"]) == rec["sha256"]
    roles = slots["roles"]
    connectors = data["connectors_xy_by_role"]
    assert set(roles) == set(connectors) and len(roles) == 8
    result = []
    for role, paths in connectors.items():
        assert len(paths) == len(roles[role]) == 5
        for i, path in enumerate(paths):
            if path is None:
                assert (role,i) == HELD_SLOT
                continue
            root = roles[role][i]["xyz"]
            assert math.dist(root[:2],path[0]) < 1e-5
            result.append({"id":f"{role}:{i}","kind":"connector","role":role,
                           "slot":i,"root_z":root[2],"path":path})
    assert len(result) == 39
    for rec in data["earned_haul_evidence"]:
        assert rec["save_sha256"] == SAVE
        role, i = rec["source_role"],rec["source_slot_index"]
        result.append({"id":rec["disciple_id"],"kind":"haul","role":role,
            "slot":i,"root_z":roles[role][i]["xyz"][2],"job_id":rec["job_id"],
            "path":join(connectors[role][i],rec["road_path_xy"],rec["warehouse_approach_xy"])})
    assert len(result) == 41
    assert len(geo["approaches"]) == 16
    for rec in geo["approaches"]:
        result.append({"id":"approach:"+rec["id"],"kind":"approach","path":rec["path"]})
    for rec in result:
        assert len(rec["path"]) >= 2
        assert all(len(v)==2 and all(math.isfinite(t) for t in v) for v in rec["path"])
    assert len({r["id"] for r in result}) == 57
    return result

def evaluate(rows):
    import bpy
    from mathutils import Vector
    source = Path(bpy.data.filepath)
    assert tuple(bpy.app.version) == (5,0,1) and sha(source) == SOURCE
    scene = bpy.context.scene
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    # R1's native camera and actual evaluated dependency graph; no rendering.
    ring = [(0.,0.)]+[(RADIUS*math.cos(i*math.pi/4),RADIUS*math.sin(i*math.pi/4)) for i in range(8)]
    down, up = Vector((0,0,-1)),Vector((0,0,1))
    def walkable(name):
        return name in INLAYS or name.startswith(SUPPORT)
    def ray(x,y,z,direction,distance):
        hit,pos,norm,_,ob,_ = scene.ray_cast(dg,Vector((x,-y,z)),direction,distance=distance)
        return (float(pos.z),float(norm.z),ob.name if ob else "") if hit else None
    @functools.lru_cache(maxsize=180000)
    def floor(x,y):
        # Under an actual high roof, continue down to a recognized floor.
        # Water never qualifies. Body probes below check space beneath roofs.
        top = 45.
        for _ in range(32):
            hit = ray(x,y,top,down,max(.001,top+10))
            if not hit:
                return (None,"no_support","")
            z,n,name = hit
            if name in WATER:
                return (None,"water",name)
            if walkable(name) and n >= .80:
                return (z,"",name)
            if z >= top-1e-5:
                return (None,"ray_no_progress",name)
            top = z-.001
            if top < -10:
                break
        return (None,"no_approved_floor","")
    def rounded(x,y):
        return round(x,7),round(y,7)
    @functools.lru_cache(maxsize=120000)
    def point(x,y):
        values = [floor(*rounded(x+dx,y+dy)) for dx,dy in ring]
        if any(v[0] is None for v in values):
            v = next(v for v in values if v[0] is None)
            return (None,v[1],v[2],0.)
        z = values[0][0]
        spread = max(abs(v[0]-z) for v in values)
        if spread > MAX_SPREAD:
            return (None,"foot_spread",values[0][2],spread)
        # Sample the actual body column and radial side clearance, not raw
        # bound-box collisions. This is deliberately not a continuous
        # capsule sweep or Godot navigation acceptance.
        for (dx,dy),v in zip(ring,values):
            bottom = max(z,v[0])+.055
            if bottom < z+HEIGHT:
                hit = ray(x+dx,y+dy,bottom,up,z+HEIGHT-bottom)
                if hit:
                    return (None,"body_vertical_hit",hit[2],spread)
        for h in (.35,.80,1.25,1.55):
            for dx,dy in ring[1:]:
                direction = Vector((dx,-dy,0)).normalized()
                hit = ray(x,y,z+h,direction,RADIUS)
                if hit:
                    return (None,"body_side_hit",hit[2],spread)
        return (z,"",values[0][2],spread)
    def scan(path,root_z=None):
        xy = dense(path)
        values = [point(*rounded(*v)) for v in xy]
        holds, samples = [],[]
        prev = None
        for i,((x,y),(z,reason,obj,spread)) in enumerate(zip(xy,values)):
            if z is not None and i==0 and root_z is not None and abs(z-root_z) > .12:
                reason = "source_slot_height_mismatch"
            if z is not None and prev is not None and abs(z-prev) > MAX_STEP:
                reason = "step_height"
            if reason:
                holds.append({"i":i,"xy":[x,y],"reason":reason,"object":obj,"z":z})
            samples.append([x,y,z])
            prev = z
        return xy, values, holds, samples
    def edge(a,b):
        _,_,holds,_ = scan([a,b])
        return not holds
    def detour(a,b,bad_points):
        # Bounded local repair for proven interior blocks only. No endpoint
        # relocation and no large search around an entire source compound.
        step = .5
        lo = [min(v[k] for v in [a,b]+bad_points)-2 for k in range(2)]
        hi = [max(v[k] for v in [a,b]+bad_points)+2 for k in range(2)]
        if max(hi[k]-lo[k] for k in range(2)) > 12:
            return None
        origin = tuple(math.floor(v/step)*step for v in lo)
        def grid(k):
            return rounded(origin[0]+k[0]*step,origin[1]+k[1]*step)
        def key(v):
            return tuple(round((v[k]-origin[k])/step) for k in range(2))
        start, goal = key(a),key(b)
        if not edge(a,grid(start)) or not edge(grid(goal),b):
            return None
        q = [(math.dist(grid(start),b),0.,start)]
        dist = {start:0.}; parents = {}; visited = set()
        while q and len(visited) < 650:
            _,cost,k = heapq.heappop(q)
            if k in visited:continue
            visited.add(k)
            if k==goal:
                seq=[k]
                while seq[-1]!=start:seq.append(parents[seq[-1]])
                result=[a]+[grid(v) for v in reversed(seq)]+[b]
                return result if not scan(result)[2] else None
            for dx,dy in ((1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)):
                n=(k[0]+dx,k[1]+dy); v=grid(n)
                if n in visited or not all(lo[j]<=v[j]<=hi[j] for j in range(2)):continue
                nc=cost+math.dist(grid(k),v)
                if nc>=dist.get(n,math.inf) or not edge(grid(k),v):continue
                dist[n]=nc;parents[n]=k
                heapq.heappush(q,(nc+math.dist(v,b),nc,n))
        return None
    results=[]
    for row in rows:
        path=row["path"]
        xy,values,holds,samples=scan(path,row.get("root_z"))
        initial=list(holds)
        repaired=False
        if holds and holds[0]["i"]>0 and holds[-1]["i"]<len(xy)-1:
            # Repair only the measured blocked interval; do not change either
            # original end, including a real work anchor or door threshold.
            l=max(0,holds[0]["i"]-4);r=min(len(xy)-1,holds[-1]["i"]+4)
            if values[l][0] is not None and values[r][0] is not None:
                patch=detour(xy[l],xy[r],[h["xy"] for h in holds])
                if patch is not None:
                    candidate=list(xy[:l])+patch+list(xy[r+1:])
                    _,_,after,new_samples=scan(candidate,row.get("root_z"))
                    if not after:
                        path=candidate;holds=after;samples=new_samples;repaired=True
        assert math.dist(path[0],row["path"][0]) < 1e-5 and math.dist(path[-1],row["path"][-1]) < 1e-5
        result={k:v for k,v in row.items() if k!="path"}
        result.update({"status":"EVALUATED_SAMPLED_CLEAR" if not holds else "HOLD",
                       "repaired":repaired,"initial_hold_count":len(initial),
                       "initial_hold_examples":initial[:12],"holds":holds,
                       "path_xy":path,"samples_xyz":samples})
        results.append(result)
        print("IMPERIAL_EVALUATED_ROUTE",row["id"],result["status"],len(samples),
              "initial_holds",len(initial),"repaired",repaired,flush=True)
    assert sha(source)==SOURCE
    return results

def main():
    argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    ap=argparse.ArgumentParser()
    for name in ("base","complete","routes","out"):
        ap.add_argument("--"+name,type=Path,required=True)
    ap.add_argument("--inputs-only",action="store_true")
    a=ap.parse_args(argv)
    rows=inputs(a.base,a.complete,a.routes)
    print("IMPERIAL_ROUTE_INPUT_PASS",len(rows),"39 connector + 2 haul + 16 approach",flush=True)
    if a.inputs_only:return
    records=evaluate(rows)
    verdict="EVALUATED_SAMPLED_CLEAR" if all(r["status"]=="EVALUATED_SAMPLED_CLEAR" for r in records) else "HOLD"
    receipt={"schema":"tmb.imperial.evaluated_routes.v1","verdict":verdict,
        "source_blend_sha256":SOURCE,"complete_manifest_sha256":COMPLETE,
        "route_input_sha256":ROUTES,"step":STEP,"radius":RADIUS,"body_height":HEIGHT,
        "max_step":MAX_STEP,"max_spread":MAX_SPREAD,"records":records,
        "held_slots":[{"role":"forestry","slot":2,"reason":"not in prior candidate set"}],
        "limits":"Evaluated mesh sampled support/body rays. Not continuous collision sweep, full camera LOS, canonical placement, Godot movement, or runtime activation.",
        "activation":"HOLD_CANONICAL_SPATIAL_BINDING"}
    a.out.parent.mkdir(parents=True,exist_ok=True)
    a.out.write_text(json.dumps(receipt,ensure_ascii=False,separators=(",",":")))
    print("IMPERIAL_EVALUATED_ROUTE_RESULT",verdict,
          sum(r["status"]=="EVALUATED_SAMPLED_CLEAR" for r in records),"/",len(records),flush=True)
    # Preserve precise held evidence without pretending this is a native
    # release gate. The existing V4 regression may still run; native is HOLD.
if __name__=="__main__":
    main()
