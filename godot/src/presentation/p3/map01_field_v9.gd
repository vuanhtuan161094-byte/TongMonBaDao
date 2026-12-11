extends RefCounted
## Exact CI377 V9 native presentation sidecar. No new BuildingState, Save,
## production, jobs, route authority, simulation time or animation.
const ROOT := "res://art/map01/imperial_native/field_v9/"
const ART := preload("res://src/presentation/uiux/field_living_plot_art_v1.gd")
const AT13 := preload("res://src/presentation/p3/at13_job_binding.gd")
const EXPECTED_SOURCE := "84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
const SHIFT := Vector3(16.5,124.0,0.395)
var loaded := false
var attempted := false
var active := false
var roof_open := false
var field_id := ""
var pack: Dictionary = {}
var layout: Dictionary = {}
var actors: Dictionary = {}
var plants: Array[Dictionary] = []
var texture_cache: Dictionary = {}
var signature := ""

func load_pack() -> bool:
    if attempted:
        return loaded
    attempted = true
    if not FileAccess.file_exists(ROOT+"manifest.json"):
        return false
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
    if not parsed is Dictionary:
        return false
    pack = parsed
    if str(pack.get("schema",""))!="tmb.field_v9.runtime_candidate.v1" or str(pack.get("original_complete_manifest_sha256",""))!=EXPECTED_SOURCE:
        return false
    layout=pack.get("layout",{})
    if layout.get("plots",[]).size()!=8 or layout.get("interior",{}).get("anchors",{}).size()!=20:
        return false
    for key in ["residual","closed","opened"]:
        var row: Dictionary=pack.get(key,{})
        var name:=str(row.get("file",""))
        if name.is_empty() or name!=name.get_file() or not ResourceLoader.exists(ROOT+name,"Texture2D"):
            return false
        var size: Array=row.get("size",[])
        var pivot: Array=row.get("world_zero_px",[])
        if size.size()!=2 or pivot.size()!=2:
            return false
        if FileAccess.file_exists(ROOT+name) and FileAccess.get_sha256(ROOT+name)!=str(row.get("sha256","")):
            return false
        var tex:=load(ROOT+name) as Texture2D
        if tex==null or tex.get_size()!=Vector2(float(size[0]),float(size[1])):
            return false
    loaded=true
    return true

# Never normalize or resize saved plots for presentation. Legacy/larger
# earned fields retain their previous renderer until they have matching art.
func exact_plots(field: BuildingState) -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    if field==null or field.building_type!=BuildingSystem.TYPE_SPIRIT_FIELD or field.instance_index!=1:
        return result
    var rows: Array=field.production_state.get("plots",[])
    if rows.size()!=8:
        return result
    var indexed: Dictionary={}
    for item in rows:
        if not item is Dictionary:
            return []
        var id:=str(item.get("plot_id",""))
        if id.is_empty() or indexed.has(id):
            return []
        indexed[id]=item
    for i in range(1,9):
        var id: String="plot_%03d"%i
        if not indexed.has(id):
            return []
        result.append(indexed[id])
    return result

func prepare(state: SimulationState, rows: Array[Dictionary]) -> bool:
    active=false
    field_id=""
    if state==null or not load_pack():
        return false
    for row in rows:
        if str(row.get("destination",""))!="spirit_field" or int(row.get("instance_index",1))!=1 or not bool(row.get("managed",false)):
            continue
        var id:=str(row.get("building_id",""))
        var field: BuildingState=state.buildings.get(StringName(id))
        if exact_plots(field).size()!=8:
            continue
        field_id=id
        active=true
        return true
    return false

func layer(key: String, original: Dictionary) -> Dictionary:
    var row: Dictionary=pack[key]
    var out:=original.duplicate()
    var size: Array=row["size"]
    var pivot: Array=row["world_zero_px"]
    out["path"]=ROOT+str(row["file"])
    out["rect"]=Rect2(-Vector2(float(pivot[0]),float(pivot[1])),Vector2(float(size[0]),float(size[1])))
    if key!="residual":
        out.erase("draw_rect")
        out.erase("draw_region")
        var alpha: Array=row["alpha_bounds"]
        out["world"]=out["rect"].position+Vector2((float(alpha[0])+float(alpha[2]))*0.5,(float(alpha[1])+float(alpha[3]))*0.5)
        out["field_v9"]=true
    return out

func field_path() -> String:
    return ROOT+str(pack["opened" if roof_open else "closed"]["file"])

func point(space: RefCounted, xyz: Array) -> Vector2:
    return space.project_native(Vector2(SHIFT.x+float(xyz[0]),SHIFT.y-float(xyz[1])),SHIFT.z+float(xyz[2]))

func stage(plot: Dictionary,tick: int) -> String:
    if str(plot.get("status",""))!="growing":
        return "empty"
    var phase:=str(plot.get("r9_phase",""))
    if phase in ["propagate","v3_project"]:
        return "empty"
    if phase=="v3_special_work":
        return str({"survey":"empty","nursery":"empty","plant":"seed","harvest":"mature","rejuvenate":"sprout"}.get(str(plot.get("v3_special",{}).get("action","")),"empty"))
    if phase=="plant":
        return "seed"
    if phase=="v3_special_spent":
        return "spent"
    if phase in ["ready","harvest","v3_special_ready"]:
        return "mature"
    if phase not in ["grow","v3_special_grow",""]:
        return "empty"
    var fraction:=ART.growth_fraction(plot,tick)
    return "sprout" if fraction<0.34 else ("leaf" if fraction<0.80 else "mature")

func botanical(crop: String) -> Texture2D:
    if crop.is_empty() or crop!=crop.get_file():
        return null
    if not texture_cache.has(crop):
        var path: String="res://art/uiux/field_living_v1/"+crop+".svg"
        texture_cache[crop]=load(path) if ResourceLoader.exists(path,"Texture2D") else null
    return texture_cache[crop] as Texture2D

func update(state: SimulationState,jobs: Dictionary,space: RefCounted) -> bool:
    actors.clear()
    plants.clear()
    if not active or state==null:
        var had:=not signature.is_empty()
        signature=""
        return had
    var field: BuildingState=state.buildings.get(StringName(field_id))
    var plots:=exact_plots(field)
    if plots.size()!=8:
        var had:=not signature.is_empty()
        signature=""
        return had
    var slots: Array=layout["plots"]
    var anchors: Dictionary=layout["interior"]["anchors"]
    var occupied: Dictionary={}
    var parts: PackedStringArray=[]
    for i in range(8):
        var plot: Dictionary=plots[i]
        var slot: Dictionary=slots[i]
        var phase:=str(plot.get("r9_phase",""))
        var action:=str(plot.get("v3_special",{}).get("action",""))
        var crop:=str(plot.get("crop_id",""))
        var visual:=stage(plot,state.tick)
        var id:=str(plot["plot_id"])
        parts.append(id+":"+crop+":"+visual)
        var tex:=botanical(crop) if visual!="empty" else null
        if tex!=null:
            var bed: Array=slot["bed_bounds"]
            var center: Array=slot["center"]
            var tree:=crop in ["thanh_linh_qua","tu_van_linh_diep","huyen_can"]
            var extent:=float({"seed":12,"sprout":24,"leaf":38,"mature":52,"spent":20}.get(visual,24))
            if tree and visual=="mature":
                extent=72.0
            var count:=2 if tree else 3
            for a in range(count):
                for b in range(1 if tree else 3):
                    var x:=lerpf(float(bed[0])+0.75,float(bed[2])-0.75,float(a)/float(count-1))
                    var y:=float(center[1]) if tree else lerpf(float(bed[1])+0.8,float(bed[3])-0.8,float(b)/2.0)
                    var at:=point(space,[x,y,float(center[2])])
                    var size:=Vector2.ONE*extent
                    plants.append({"texture":tex,"rect":Rect2(at-Vector2(size.x*0.5,size.y*0.88),size),"depth":at.y,"tint":Color("b4a07d") if visual=="spent" else Color.WHITE,"plot_id":id})
        var worker_id:=str(plot.get("assigned_worker_id",""))
        var wage:=str(plot.get("economy_a_wage_job_id",""))
        if worker_id.is_empty() or wage.is_empty() or actors.has(worker_id) or str(plot.get("status",""))!="growing":
            continue
        if phase not in ["plant","harvest","propagate","v3_project","v3_special_work"] or state.tick<int(plot.get("started_tick",state.tick+1)) or state.tick>=int(plot.get("finish_tick",-1)):
            continue
        var job: Dictionary=jobs.get(worker_id,{})
        if str(job.get("building_id",""))!=field_id or str(job.get("profession",""))!="herbalism" or str(job.get("mode",""))!="work" or str(job.get("job_id",""))!=wage:
            continue
        var prefix: String=""
        if phase=="propagate" or (phase=="v3_special_work" and action=="nursery"):
            prefix="nursery_"
        elif phase=="v3_special_work" and action=="survey":
            prefix="survey_"
        var station: String=""
        if not prefix.is_empty():
            for n in [1,2]:
                var key: String=prefix+str(n)
                if anchors.has(key) and not occupied.has(key):
                    station=key
                    break
            if station.is_empty():
                continue
            occupied[station]=true
        var pos: Array=slot["access"] if station.is_empty() else anchors[station]["position"]
        actors[worker_id]={"disciple_id":worker_id,"job_id":wage,"building_id":field_id,"profession":"herbalism","mode":"work","source_slot":i,"world":point(space,pos),"plot_id":id,"station":station,"inside":not station.is_empty(),"visual_only":false,"binding":"FIELD_V9_ACTUAL_JOB","activity":action if not action.is_empty() else phase}
    # Only genuine healthy, local, unassigned idle members of the herbalism
    # crew. Stable allocation, no fabricated job/worker or walking route.
    var idle_slots: Array=[]
    for key in anchors:
        if str(anchors[key].get("type",""))=="idle_visual":
            idle_slots.append(str(key))
    idle_slots.sort()
    var ids:=state.disciples.keys()
    ids.sort()
    for raw_id in ids:
        var key:=str(raw_id)
        if idle_slots.is_empty():
            break
        if actors.has(key) or jobs.has(key):
            continue
        var disciple: DiscipleState=state.disciples[raw_id]
        if not AT13.ready_worker(disciple) or disciple.work_group_id!=&"herbalism_crew" or disciple.active_job_id!=&"" or disciple.worksite_building_id!=&"" or not disciple.work_cycle_state.is_empty() or not disciple.work_progress.is_empty() or disciple.current_action not in [&"EVALUATE",&"IDLE",&"HOLD"]:
            continue
        var station: String=idle_slots.pop_front()
        actors[key]={"disciple_id":key,"building_id":field_id,"world":point(space,anchors[station]["position"]),"station":station,"inside":true,"visual_only":true,"binding":"FIELD_V9_IDLE_ONLY","activity":station}
    plants.sort_custom(func(a: Dictionary,b: Dictionary)->bool:return float(a["depth"])<float(b["depth"]))
    var next: String="|".join(parts)
    var redraw:=next!=signature
    signature=next
    return redraw

func actor_visible(key: String) -> bool:
    return not active or not bool(actors.get(key,{}).get("inside",false)) or roof_open

func activity_label(key: String) -> String:
    var row: Dictionary=actors.get(key,{})
    if row.is_empty():
        return ""
    var activity:=str(row.get("activity",""))
    if bool(row.get("visual_only",false)):
        if activity.begins_with("reading"):
            return "Đọc sách"
        if activity.begins_with("sorting"):
            return "Sắp xếp dụng cụ"
        if activity.begins_with("tea"):
            return "Thưởng trà"
        if activity.begins_with("rest"):
            return "Nghỉ ngơi"
        return "Sinh hoạt"
    return str({"propagate":"Nhân giống","nursery":"Nhân giống","survey":"Khảo giống","plant":"Gieo trồng","harvest":"Thu hoạch","rejuvenate":"Tái sinh","v3_project":"Cải tạo đất"}.get(activity,"Linh Điền"))
