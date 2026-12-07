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
import time
from collections import defaultdict
from pathlib import Path

SOURCE = "5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
GEOMETRY = "d7537a8bdaed3b70d4d98f2a6af068dc78e7c5c60e8be03e5847f4067dc2d14a"
COMPLETE = "84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
SLOTS = "7ddc71a3f8c847c3933e08efdf0972452f9edb61b34fa9aeafa1101c790de8aa"
ROUTES = "56a18ea6d0106b0eb6078bac6d7e6c82a4956e47e3db0a7ead95266af695c062"
SAVE = "fa7c84a3b98217ae968ccbdc9163ee2542c85f69958c9294bd76cc2edf713ef2"
WORKER_SOURCE = "08b959060ffe48d1436ac01fbdea9378cd0ce25a78ed4e111556ebb569a5d4f4"
PREVIOUS_RECEIPT = "253fb2cb87507416cd6771d74117debe61c5ae44a7c01685a9d32cade563c0cd"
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
    # Required physical seam: annex ramp meets the existing south-cross road.
    # Start inside the immutable heightfield by more than the .22 body radius.
    south=next(r for r in geo["roads"] if r["id"]=="south_cross")["rect"]
    seam=float(geo["context_bounds"][0])
    y=float(south[1])+float(south[3])*.5
    result.append({"id":"annex:south_cross","kind":"annex","path":[[seam+.30,y],[float(south[0])+.5,y]]})
    return result

def prior_records(path,rows):
    assert sha(path)==PREVIOUS_RECEIPT
    r=load(path)
    assert r["complete"] and r["completed_records"]==r["expected_records"]==57
    assert r["source_blend_sha256"]==SOURCE and r["complete_manifest_sha256"]==COMPLETE and r["route_input_sha256"]==ROUTES
    assert (r["step"],r["radius"],r["body_height"],r["max_step"],r["max_spread"])==(STEP,RADIUS,HEIGHT,MAX_STEP,MAX_SPREAD)
    prior={v["id"]:v for v in r["records"]}
    assert len(prior)==57 and sum(v["status"]=="EVALUATED_SAMPLED_CLEAR" for v in prior.values())==37
    for row in rows:
        if row["kind"]=="annex":
            continue
        old=prior[row["id"]]
        assert math.dist(old["path_xy"][0],row["path"][0])<1e-5
        assert math.dist(old["path_xy"][-1],row["path"][-1])<1e-5
    return prior

class EvaluatedRayIndex:
    """Cache actual evaluated triangle BVHs and instance transforms.

    CI287 used Scene.ray_cast for every foot/body probe and timed out.
    The index changes only acceleration, not geometry, radii or thresholds.
    All visible evaluated mesh instances are included, including collection
    scenery. A parity check against Scene.ray_cast guards the replacement.
    """
    CELL = 4.0
    EPS = 0.00002

    def __init__(self, dg):
        from mathutils import Vector
        from mathutils.bvhtree import BVHTree
        self.Vector = Vector
        self.rows = []
        self.bins = defaultdict(list)
        cache = {}
        faces = 0
        started = time.monotonic()
        for inst in dg.object_instances:
            ob = inst.object
            if not inst.show_self or ob.type not in {"MESH","CURVE","SURFACE","FONT","META"}:
                continue
            matrix = inst.matrix_world.copy()
            # The depsgraph iterator is transient. Never retain an iterator
            # item or an evaluated mesh after a temporary to_mesh_clear().
            key = ("mesh",ob.data.as_pointer()) if ob.type=="MESH" else ("converted",ob.as_pointer())
            if key not in cache:
                temporary = ob.type!="MESH"
                mesh = ob.to_mesh() if temporary else ob.data
                try:
                    if mesh is None or not mesh.polygons:
                        cache[key] = None
                    else:
                        mesh.calc_loop_triangles()
                        verts = [v.co.copy() for v in mesh.vertices]
                        triangles = [tuple(t.vertices) for t in mesh.loop_triangles]
                        if not triangles:
                            cache[key] = None
                        else:
                            lo = tuple(min(v[k] for v in verts) for k in range(3))
                            hi = tuple(max(v[k] for v in verts) for k in range(3))
                            tree = BVHTree.FromPolygons(verts,triangles,all_triangles=True,epsilon=0.0)
                            cache[key] = (tree,lo,hi,len(triangles))
                finally:
                    if temporary:
                        ob.to_mesh_clear()
            entry = cache[key]
            if entry is None:
                continue
            tree,lo,hi,count = entry
            corners = [matrix @ Vector((x,y,z)) for x in (lo[0],hi[0])
                       for y in (lo[1],hi[1]) for z in (lo[2],hi[2])]
            lower = tuple(min(v[k] for v in corners)-self.EPS for k in range(3))
            upper = tuple(max(v[k] for v in corners)+self.EPS for k in range(3))
            # A degenerate transform is not silently ignored.
            inv = matrix.inverted()
            normal_matrix = inv.to_3x3().transposed()
            name = ob.original.name
            index = len(self.rows)
            self.rows.append((name,tree,inv,normal_matrix,lower,upper))
            faces += count
            for ix in range(math.floor(lower[0]/self.CELL),math.floor(upper[0]/self.CELL)+1):
                for iy in range(math.floor(lower[1]/self.CELL),math.floor(upper[1]/self.CELL)+1):
                    self.bins[(ix,iy)].append(index)
        assert self.rows, "no evaluated geometry"
        for ids in self.bins.values():
            ids.sort(key=lambda i:self.rows[i][5][2],reverse=True)
        self.stats = {"instances":len(self.rows),"unique_meshes":sum(x is not None for x in cache.values()),
                      "instance_triangles":faces,"bins":len(self.bins),
                      "build_seconds":round(time.monotonic()-started,3)}
        print("IMPERIAL_EVALUATED_BVH_READY",json.dumps(self.stats,separators=(",",":")),flush=True)

    @staticmethod
    def _intersects(origin,direction,lo,hi,distance):
        near,far = 0.,distance
        for k in range(3):
            d = direction[k]
            if abs(d)<1e-12:
                if origin[k]<lo[k] or origin[k]>hi[k]:
                    return False
            else:
                a,b = (lo[k]-origin[k])/d,(hi[k]-origin[k])/d
                if a>b:
                    a,b=b,a
                near,far=max(near,a),min(far,b)
                if near>far:
                    return False
        return True

    def cast(self,origin,direction,distance):
        end = origin+direction*distance
        xs = range(math.floor((min(origin.x,end.x)-self.EPS)/self.CELL),
                   math.floor((max(origin.x,end.x)+self.EPS)/self.CELL)+1)
        ys = range(math.floor((min(origin.y,end.y)-self.EPS)/self.CELL),
                   math.floor((max(origin.y,end.y)+self.EPS)/self.CELL)+1)
        if len(xs)==1 and len(ys)==1:
            ids = self.bins.get((xs.start,ys.start),())
        else:
            ids = set()
            for ix in xs:
                for iy in ys:
                    ids.update(self.bins.get((ix,iy),()))
        best = distance
        result = None
        ambiguous = False
        o,d=tuple(origin),tuple(direction)
        for i in ids:
            name,tree,inv,normal_matrix,lo,hi=self.rows[i]
            if not self._intersects(o,d,lo,hi,best+self.EPS):
                continue
            local_dir=inv.to_3x3() @ direction
            scale=local_dir.length
            assert scale>0 and math.isfinite(scale),name
            pos,norm,_,local_distance=tree.ray_cast(inv @ origin,local_dir/scale,(best+self.EPS)*scale)
            if pos is None:
                continue
            actual=float(local_distance)/scale
            if actual>distance+self.EPS or actual>best+self.EPS:
                continue
            nz=float((normal_matrix @ norm).normalized().z)
            hit=(actual,float(origin.z+direction.z*actual),nz,name)
            if result is None or actual<best-self.EPS:
                best,result,ambiguous=actual,hit,False
            elif surface_class(name,nz)!=surface_class(result[3],result[2]):
                # Preserve Blender's choice where coplanar surfaces of
                # different walkability compete. Rare tie-only slow path.
                ambiguous=True
        return result,ambiguous

def surface_class(name,nz):
    if name in WATER:
        return "water"
    return "support" if (name in INLAYS or name.startswith(SUPPORT)) and nz>=.80 else "solid"

def evaluate(rows,prior):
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
    index=EvaluatedRayIndex(dg)
    def reference(origin,direction,distance):
        hit,pos,norm,_,ob,_=scene.ray_cast(dg,origin,direction,distance=distance)
        return (float((pos-origin).length),float(pos.z),float(norm.z),ob.name if ob else "") if hit else None
    def indexed(origin,direction,distance):
        hit,tie=index.cast(origin,direction,distance)
        return reference(origin,direction,distance) if tie else hit
    # A handful of the actual source endpoints guard parity with the old
    # engine. No fixture, changed body thresholds or additional QA suite.
    probes=[]
    roles=set()
    for row in rows:
        role=row.get("role","")
        if row["kind"]!="connector" or role in roles:
            continue
        roles.add(role)
        for xy in (row["path"][0],row["path"][-1]):
            probes.append((Vector((xy[0],-xy[1],45.)),down,55.))
        x,y=row["path"][0]
        probes.append((Vector((x,-y,row["root_z"]+.35)),Vector((1,0,0)),RADIUS))
    for origin,direction,distance in probes:
        old=reference(origin,direction,distance)
        new=indexed(origin,direction,distance)
        assert (old is None)==(new is None),("evaluated BVH hit parity",tuple(origin),old,new)
        if old is not None:
            assert abs(old[0]-new[0])<.002 and surface_class(old[3],old[2])==surface_class(new[3],new[2]),("evaluated BVH surface parity",tuple(origin),old,new)
    print("IMPERIAL_EVALUATED_BVH_PARITY_PASS",len(probes),flush=True)
    def ray(x,y,z,direction,distance):
        hit=indexed(Vector((x,-y,z)),direction,distance)
        return hit[1:] if hit else None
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
        # Exact collision probes remain unchanged. CI289 held several
        # isolated floor/step points despite a free original endpoint.
        # Try small lateral bypasses before a finer multi-entry local A*.
        dx,dy=b[0]-a[0],b[1]-a[1]
        length=math.hypot(dx,dy)
        if length>1e-7:
            for width in (.25,-.25,.5,-.5,.75,-.75,1.,-1.,1.5,-1.5,2.,-2.):
                off=(-dy*width/length,dx*width/length)
                patch=[a,(a[0]+off[0],a[1]+off[1]),(b[0]+off[0],b[1]+off[1]),b]
                if not scan(patch)[2]:
                    return patch
        step=.25
        lo=[min(v[k] for v in [a,b]+bad_points)-2.5 for k in range(2)]
        hi=[max(v[k] for v in [a,b]+bad_points)+2.5 for k in range(2)]
        if max(hi[k]-lo[k] for k in range(2))>20:
            return None
        origin=tuple(math.floor(v/step)*step for v in lo)
        def grid(k):
            return rounded(origin[0]+k[0]*step,origin[1]+k[1]*step)
        def key(v):
            return tuple(round((v[k]-origin[k])/step) for k in range(2))
        def neighbors(v):
            base=key(v)
            candidates=[(base[0]+i,base[1]+j) for i in range(-2,3) for j in range(-2,3)]
            return sorted((k for k in candidates if all(lo[t]<=grid(k)[t]<=hi[t] for t in range(2))),key=lambda k:math.dist(grid(k),v))
        starts=[k for k in neighbors(a) if edge(a,grid(k))]
        goals={k for k in neighbors(b) if edge(grid(k),b)}
        if not starts or not goals:
            return None
        q=[];dist={};parents={};visited=set()
        for k in starts:
            dist[k]=math.dist(a,grid(k));parents[k]=None
            heapq.heappush(q,(dist[k]+math.dist(grid(k),b),dist[k],k))
        while q and len(visited)<2400:
            _,cost,k=heapq.heappop(q)
            if k in visited:continue
            visited.add(k)
            if k in goals:
                seq=[k]
                while parents[seq[-1]] is not None:seq.append(parents[seq[-1]])
                patch=[a]+[grid(v) for v in reversed(seq)]+[b]
                if not scan(patch)[2]:return patch
            for dx,dy in ((1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)):
                n=(k[0]+dx,k[1]+dy);v=grid(n)
                if n in visited or not all(lo[j]<=v[j]<=hi[j] for j in range(2)):continue
                nc=cost+math.dist(grid(k),v)
                if nc>=dist.get(n,math.inf) or not edge(grid(k),v):continue
                dist[n]=nc;parents[n]=k
                heapq.heappush(q,(nc+math.dist(v,b),nc,n))
        return None
    for row in rows:
        old=prior.get(row["id"])
        if old is not None and old["status"]=="EVALUATED_SAMPLED_CLEAR":
            print("IMPERIAL_ROUTE_REUSE_CI289",row["id"],flush=True)
            yield old
            continue
        # Reuse the last partially repaired geometry for HOLD only.
        path=old["path_xy"] if old is not None else row["path"]
        xy,values,holds,samples=scan(path,row.get("root_z"))
        initial=list(holds)
        repaired=False
        if holds:
            # Separate proven local blocks. CI287's first-to-last interval
            # could span several distant failures and exceed the 12-unit
            # repair box even though each local obstruction was small.
            clusters=[]
            for h in holds:
                if not clusters or h["i"]-clusters[-1][-1]["i"]>8:
                    clusters.append([h])
                else:
                    clusters[-1].append(h)
            blocked={h["i"] for h in holds}
            candidate=list(xy)
            for cluster in reversed(clusters):
                if cluster[0]["i"]==0 or cluster[-1]["i"]==len(xy)-1:
                    continue
                l=max(0,cluster[0]["i"]-4);r=min(len(xy)-1,cluster[-1]["i"]+4)
                if l in blocked or r in blocked or values[l][0] is None or values[r][0] is None:
                    continue
                patch=detour(xy[l],xy[r],[h["xy"] for h in cluster])
                if patch is not None:
                    candidate=candidate[:l]+patch+candidate[r+1:]
            if candidate!=xy:
                _,_,after,new_samples=scan(candidate,row.get("root_z"))
                if len(after)<len(holds):
                    path=candidate;holds=after;samples=new_samples;repaired=True
        assert math.dist(path[0],row["path"][0]) < 1e-5 and math.dist(path[-1],row["path"][-1]) < 1e-5
        result={k:v for k,v in row.items() if k!="path"}
        result.update({"status":"EVALUATED_SAMPLED_CLEAR" if not holds else "HOLD",
                       "repaired":repaired,"initial_hold_count":len(initial),
                       "initial_hold_examples":initial[:12],"holds":holds,
                       "path_xy":path,"samples_xyz":samples})
        result["ray_engine"]="evaluated_instance_bvh_v1"
        print("IMPERIAL_EVALUATED_ROUTE",row["id"],result["status"],len(samples),
              "initial_holds",len(initial),"repaired",repaired,flush=True)
        yield result
    assert sha(source)==SOURCE

def main():
    argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    ap=argparse.ArgumentParser()
    for name in ("base","complete","routes","out"):
        ap.add_argument("--"+name,type=Path,required=True)
    ap.add_argument("--inputs-only",action="store_true")
    ap.add_argument("--previous",type=Path,required=True)
    a=ap.parse_args(argv)
    rows=inputs(a.base,a.complete,a.routes)
    prior=prior_records(a.previous,rows)
    print("IMPERIAL_ROUTE_INPUT_PASS",len(rows),"39 connector + 2 haul + 16 approach + annex seam; reuse 37 exact CI289 clear",flush=True)
    if a.inputs_only:return
    started=time.monotonic()
    records=[]
    receipt={"schema":"tmb.imperial.evaluated_routes.v1","verdict":"INCOMPLETE",
        "complete":False,"expected_records":len(rows),"ray_engine":"evaluated_instance_bvh_v1",
        "prior_receipt_sha256":PREVIOUS_RECEIPT,"reused_clear_records":37,
        "source_blend_sha256":SOURCE,"complete_manifest_sha256":COMPLETE,
        "route_input_sha256":ROUTES,"step":STEP,"radius":RADIUS,"body_height":HEIGHT,
        "max_step":MAX_STEP,"max_spread":MAX_SPREAD,"records":records,
        "held_slots":[{"role":"forestry","slot":2,"reason":"not in prior candidate set"}],
        "limits":"Evaluated mesh sampled support/body rays. Not continuous collision sweep, full camera LOS, canonical placement, Godot movement, or runtime activation.",
        "activation":"HOLD_CANONICAL_SPATIAL_BINDING"}
    a.out.parent.mkdir(parents=True,exist_ok=True)
    def checkpoint():
        receipt["completed_records"]=len(records)
        receipt["elapsed_seconds"]=round(time.monotonic()-started,3)
        tmp=a.out.with_suffix(".json.tmp")
        tmp.write_text(json.dumps(receipt,ensure_ascii=False,separators=(",",":")))
        tmp.replace(a.out)
    checkpoint()
    for record in evaluate(rows,prior):
        records.append(record)
        checkpoint()
    assert len(records)==len(rows) and len({r["id"] for r in records})==len(rows)
    verdict="EVALUATED_SAMPLED_CLEAR" if all(r["status"]=="EVALUATED_SAMPLED_CLEAR" for r in records) else "HOLD"
    receipt["complete"]=True
    receipt["verdict"]=verdict
    checkpoint()
    print("IMPERIAL_EVALUATED_ROUTE_RESULT",verdict,
          sum(r["status"]=="EVALUATED_SAMPLED_CLEAR" for r in records),"/",len(records),
          "seconds",receipt["elapsed_seconds"],flush=True)
    # Preserve precise held evidence without pretending this is a native
    # release gate. The existing V4 regression may still run; native is HOLD.
if __name__=="__main__":
    main()
