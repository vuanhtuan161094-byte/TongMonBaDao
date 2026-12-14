extends RefCounted
## LK09/LK10: optional exact source sidecar. Source validation is fail-closed.
## Only presentation coordinates, no new jobs, capacity, clocks or transactions.
const SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
const COMPLETE="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
const ROUTES="5b0d357d80937c183cd11e14a57d6c8784f6f15d5d689c274843f40052bccec1"
var active: bool=false
var premium_art: bool=false
var roof_open: bool=false
var stations: Dictionary={}
var assigned: Dictionary={}
var assigned_jobs: Dictionary={}
var paths: Dictionary={}
var art: Dictionary={}
var receipt_sha: String=""

func reset() -> void:
    active=false
    premium_art=false
    roof_open=false
    stations.clear()
    assigned.clear()
    assigned_jobs.clear()
    paths.clear()
    art.clear()
    receipt_sha=""

func _json(path: String) -> Dictionary:
    var f: FileAccess=FileAccess.open(path,FileAccess.READ)
    if f==null:
        return {}
    var value: Variant=JSON.parse_string(f.get_as_text())
    return value if value is Dictionary else {}

func _point(xyz: Array,space) -> Vector2:
    if xyz.size()!=3 or xyz[2]==null:
        return Vector2.INF
    return space.project_native(Vector2(float(xyz[0]),float(xyz[1])),float(xyz[2]))

func load_pack(root: String,space) -> bool:
    reset()
    var manifest_path: String=root.path_join("manifest.json")
    var pin: Dictionary=_json(root.path_join("pin.json"))
    var digest: String=str(pin.get("receipt_sha256",""))
    if pin.get("schema")!="tmb.forge.physical.b2.pin.v1" or digest.length()!=64 or not FileAccess.file_exists(manifest_path) or FileAccess.get_sha256(manifest_path)!=digest:
        return false
    var m: Dictionary=_json(manifest_path)
    if m.get("schema")!="tmb.forge.physical.b2" or m.get("source_sha256")!=SOURCE or m.get("complete_manifest_sha256")!=COMPLETE or m.get("ci291_routes_sha256")!=ROUTES or m.get("geometry_gate")!="PASS_SOURCE_SAMPLED_CLEAR" or not bool(m.get("complete",false)) or not bool(m.get("capacity_unchanged",false)) or not bool(m.get("source_unchanged",false)):
        return false
    if int(m.get("clear_stations",0))!=5 or int(m.get("clear_routes",0))!=15:
        return false
    var new_art: Dictionary={}
    for k: String in ["open","detail"]:
        var row: Dictionary=m.get("layers",{}).get(k,{})
        var name: String=str(row.get("file",""))
        var rect: Array=row.get("native_rect",[])
        var size: Array=row.get("size",[])
        if name!="forge_"+k+".png" or rect.size()!=4 or size.size()!=2:
            return false
        var path: String=root.path_join(name)
        if not ResourceLoader.exists(path,"Texture2D"):
            return false
        if FileAccess.file_exists(path) and FileAccess.get_sha256(path)!=str(row.get("sha256","")):
            return false
        var texture: Texture2D=load(path) as Texture2D
        if texture==null or texture.get_size()!=Vector2(float(size[0]),float(size[1])):
            return false
        var native_rect:=Rect2(float(rect[0]),float(rect[1]),float(rect[2]),float(rect[3]))
        if not native_rect.position.is_finite() or not native_rect.size.is_finite() or native_rect.size.x<=0 or native_rect.size.y<=0:
            return false
        new_art[k]={"path":path,"rect":native_rect}
    var premium: bool=str(m.get("premium_art",{}).get("revision","")) in ["FA01-08-R1","FA01-08-R2"]
    var new_stations: Dictionary={}
    for raw: Dictionary in m.get("stations",[]):
        var id: String=str(raw.get("id",""))
        var xyz: Array=raw.get("xyz",[])
        var point: Vector2=_point(xyz,space)
        if id not in ["F01","F02","F03","F04","F05"] or new_stations.has(id) or not point.is_finite() or raw.get("status")!="SOURCE_CLEAR" or not bool(raw.get("camera_clear",false)) or not bool(raw.get("foot_body_clear",false)):
            return false
        new_stations[id]={"world":point,"xyz":xyz,"activity":raw.get("activity",[])}
        if premium:
            var contact: Vector2=_point(raw.get("contact_xyz",[]),space)
            if not contact.is_finite() or point.distance_to(contact)<1.0 or point.distance_to(contact)>100.0:
                return false
            new_stations[id]["contact_world"]=contact
    if new_stations.size()!=5:
        return false
    var entry: Vector2=_point(m.get("entry_xyz",[]),space)
    if not entry.is_finite():
        return false
    var new_paths: Dictionary={}
    var records: Array=Array(m.get("entry_routes",[]))+Array(m.get("pair_routes",[]))
    for raw: Dictionary in records:
        var id: String=str(raw.get("id",""))
        var ends: PackedStringArray=id.split(":")
        if ends.size()!=2 or new_paths.has(id) or raw.get("status")!="SOURCE_SAMPLED_CLEAR" or not raw.get("holds",[]).is_empty() or not new_stations.has(ends[1]) or (ends[0]!="entry" and not new_stations.has(ends[0])):
            return false
        var points:=PackedVector2Array()
        for xyz: Array in raw.get("samples_xyz",[]):
            var p: Vector2=_point(xyz,space)
            if not p.is_finite():
                return false
            if points.is_empty() or points[-1].distance_to(p)>.0001:
                points.append(p)
        var start: Vector2=entry if ends[0]=="entry" else Vector2(new_stations[ends[0]]["world"])
        var finish: Vector2=new_stations[ends[1]]["world"]
        if points.size()<2 or points[0].distance_to(start)>1.5 or points[-1].distance_to(finish)>1.5:
            return false
        new_paths[id]={"path":points,"from":ends[0],"to":ends[1]}
    if new_paths.size()!=15:
        return false
    for id: String in new_stations:
        if not new_paths.has("entry:"+id):
            return false
        for other: String in new_stations:
            if id<other and not new_paths.has(id+":"+other):
                return false
    for id: String in new_paths:
        space._cache_native_motion_route("forge_b2:"+id,new_paths[id]["path"])
    stations=new_stations
    paths=new_paths
    art=new_art
    receipt_sha=digest
    active=true
    premium_art=premium
    print("MAP01 FORGE B2 SOURCE ACTIVE 5 stations 15 sampled routes; candidate native acceptance required")
    return true

func layer(base: Dictionary,high: bool=false) -> Dictionary:
    if not active or not roof_open:
        return base
    var row: Dictionary=base.duplicate()
    row.merge(art["detail" if high else "open"],true)
    row.erase("draw_rect")
    row.erase("draw_region")
    return row

func room_art() -> Dictionary:
    return art.get("detail",{}).duplicate() if active else {}

# Stable allocation, independent of actual job capacity. Unmatched work
# retains its existing exterior source slot; never invent a physical station.
func bind(state: SimulationState,jobs: Dictionary,targets: Dictionary,holds: Dictionary) -> void:
    if not active:
        return
    var previous: Dictionary=assigned.duplicate()
    var previous_jobs: Dictionary=assigned_jobs.duplicate()
    assigned.clear()
    assigned_jobs.clear()
    var used: Dictionary={}
    var ids: Array=jobs.keys()
    ids.sort()
    var eligible: Array[String]=[]
    for key in ids:
        var row: Dictionary=jobs[key]
        var site: BuildingState=state.buildings.get(StringName(row.get("building_id",""))) as BuildingState
        if not bool(row.get("forge_live_job",false)) or row.get("mode")!="work" or site==null or site.building_type!=BuildingSystem.TYPE_R24_FORGE or site.instance_index!=1:
            continue
        var id: String=str(key)
        eligible.append(id)
        var prior: String=str(previous.get(id,""))
        var profile: String=str(row.get("forge_activity",""))
        # Preserve a station only for the SAME admitted job. A new tool or
        # enhancement must be evaluated against its own preferred station.
        if str(previous_jobs.get(id,""))==str(row.get("job_id","")) and stations.has(prior) and not used.has(prior) and profile in stations[prior]["activity"]:
            assigned[id]=prior
            used[prior]=true
    var station_ids: Array=stations.keys()
    station_ids.sort()
    for key: String in eligible:
        var job: Dictionary=jobs[key]
        var profile: String=str(job.get("forge_activity",""))
        if not assigned.has(key):
            # Prefer the anvil for craft and the finishing bench for enhance.
            var order: Array=["F03","F02","F05"] if profile=="enhance" else station_ids
            if str(job.get("forge_order_kind",""))=="v3_field_tool":
                order=["F05","F02","F03"]
            for id in order:
                if not used.has(id) and profile in stations[id]["activity"]:
                    assigned[key]=id
                    used[id]=true
                    break
        if not assigned.has(key):
            continue
        assigned_jobs[key]=str(job["job_id"])
        var station: String=str(assigned[key])
        var s: Dictionary=stations[station]
        var xyz: Array=s["xyz"]
        targets[key]={"disciple_id":key,"job_id":str(job["job_id"]),"building_id":str(job["building_id"]),"profession":"forging","mode":"work","source_slot":station_ids.find(station),"xy":Vector2(float(xyz[0]),float(xyz[1])),"height":float(xyz[2]),"world":s["world"],"binding":"SOURCE_SLOT_CANDIDATE","forge_b2":true,"station":station,"activity":profile}
        if premium_art and s.has("contact_world"):
            targets[key]["forge_contact_world"]=s["contact_world"]
        holds.erase(key)

func motion_to(from_point: Vector2,station: String,space) -> Dictionary:
    if not active or not stations.has(station) or from_point.distance_to(Vector2(stations[station]["world"]))<=1.0:
        return {}
    var best: float=INF
    var result: Dictionary={}
    for id: String in paths:
        var rec: Dictionary=paths[id]
        if rec["from"]!=station and rec["to"]!=station:
            continue
        var route_id: String="forge_b2:"+id
        var route: Dictionary=space.native_motion_routes.get(route_id,{})
        if route.is_empty():
            continue
        var path: PackedVector2Array=route["path"]
        var lengths: PackedFloat64Array=route["distances"]
        var near: float=INF
        var distance: float=0.0
        for i in range(path.size()-1):
            var a: Vector2=path[i]
            var v: Vector2=path[i+1]-a
            var f: float=clampf((from_point-a).dot(v)/maxf(v.length_squared(),.000001),0.,1.)
            var gap: float=from_point.distance_squared_to(a+v*f)
            if gap<near:
                near=gap
                distance=lerpf(lengths[i],lengths[i+1],f)
        if near>4.0:
            continue
        var fraction: float=1.0 if rec["to"]==station else 0.0
        var travel: float=absf(float(route["length"])*fraction-distance)
        if travel<best:
            best=travel
            result=space.native_motion_at_fraction(route_id,fraction)
            result["phase"]="forge_station"
    return result
