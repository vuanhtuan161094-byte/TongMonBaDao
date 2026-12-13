extends RefCounted
## Exact CI377 V9 native presentation sidecar. No new BuildingState, Save,
## production, jobs, route authority, simulation time or animation.
const ROOT := "res://art/map01/imperial_native/field_v9/"
const ART := preload("res://src/presentation/uiux/field_living_plot_art_v1.gd")
const PAINT := preload("res://src/presentation/uiux/field_v9_painterly.gd")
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
var idle_walks: Dictionary={}
const IDLE_ROUTE_SOURCE := "res://data/presentation/field_v9_idle_routes.json"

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
    # In an exported PCK the original PNG bytes can be replaced by imported
    # Texture2D resources. Confirm the actual resource paths in the running
    # Web game, not just the staging directory on the runner. No extra asset
    # preload, fixture or mutation of plot/worker/Save state.
    if OS.has_feature("web"):
        var required: Dictionary={}
        for raw_asset in PAINT.SOURCES.values():
            var asset:=str(raw_asset)
            required[PAINT.ROOT+asset+".png"]=true
            required[PAINT.ROOT+"icons/"+asset+".png"]=true
        required[PAINT.ROOT+"bed.png"]=true
        required[PAINT.ROOT+"architecture.png"]=true
        for grain in PAINT.GRAINS:
            required[PAINT.OLD+str(grain)+".svg"]=true
        if pack.get("painterly",{}).is_empty() or required.size()!=22:
            push_warning("MAP01 FIELD V9 WEB PACK HOLD: incomplete painterly contract")
            return false
        for path in required:
            if not ResourceLoader.exists(str(path),"Texture2D"):
                push_warning("MAP01 FIELD V9 WEB PACK HOLD: missing "+str(path))
                return false
        print("MAP01 FIELD V9 WEB PACK READY manifest="+FileAccess.get_sha256(ROOT+"manifest.json")+" textures="+str(required.size()+3))
    _load_idle_walks()
    loaded=true
    return true

# Exact source-bound local idle routes only. Missing/old proof fails closed
# to the previously accepted stationary anchors; paid jobs are unchanged.
func _load_idle_walks() -> void:
    idle_walks.clear()
    if not FileAccess.file_exists(IDLE_ROUTE_SOURCE):
        return
    var proof: Variant=JSON.parse_string(FileAccess.get_file_as_string(IDLE_ROUTE_SOURCE))
    if not proof is Dictionary or str(proof.get("schema",""))!="tmb.field_v9.idle_routes.v1":
        return
    if str(proof.get("model_sha256",""))!=str(pack.get("source_model_sha256","")) or str(proof.get("layout_sha256",""))!=str(pack.get("layout_sha256","")):
        return
    if str(proof.get("model_sha256",""))!="a53828f6fc805d843de216502fb2e50dbcc3e0b4920f62b5bc9f9a0c549433bc" or str(proof.get("layout_sha256",""))!="1e580868f3d07257f782a990938fbba6589d224e12e30df82e809af1ca9f8c01":
        return
    if not is_equal_approx(float(proof.get("radius",0)),0.22) or not is_equal_approx(float(proof.get("body_height",0)),1.6) or not is_equal_approx(float(proof.get("sample_step",0)),0.1):
        return
    var anchors: Dictionary=layout.get("interior",{}).get("anchors",{})
    var rows: Dictionary=proof.get("records",{})
    for key in rows:
        var row: Dictionary=rows[key]
        var station: Dictionary=anchors.get(key,{})
        if str(station.get("type",""))!="idle_visual" or str(row.get("status",""))!="GLB_STATIC_CLEAR" or not row.get("reasons",[]).is_empty():
            continue
        if float(row.get("min_station_separation",0))<0.58 or float(row.get("max_support_step",1))>0.30 or float(row.get("max_support_spread",1))>0.28 or float(row.get("max_anchor_z_offset",1))>0.10:
            continue
        var points: Array=row.get("points",[])
        var pos: Array=station.get("position",[])
        if points.size()!=2 or pos.size()!=3 or points[0].size()!=3 or points[1].size()!=3:
            continue
        var a:=Vector3(float(points[0][0]),float(points[0][1]),float(points[0][2]))
        var b:=Vector3(float(points[1][0]),float(points[1][1]),float(points[1][2]))
        var original:=Vector3(float(pos[0]),float(pos[1]),float(pos[2]))
        if not a.is_equal_approx(original) or not a.is_finite() or not b.is_finite() or a.distance_to(b)<0.70 or a.distance_to(b)>1.51:
            continue
        idle_walks[str(key)]=points

func idle_motion(station: String,space: RefCounted,fraction: float) -> Dictionary:
    if not active or not roof_open or not idle_walks.has(station):
        return {}
    var points: Array=idle_walks[station]
    var a:=point(space,points[0])
    var b:=point(space,points[1])
    var length:=a.distance_to(b)
    if length<1.0:
        return {}
    var t:=clampf(fraction,0.0,1.0)
    return {"route_id":"field_v9_idle:"+station,"phase":"field_v9_idle","path":PackedVector2Array([a,b]),"distances":PackedFloat64Array([0.0,length]),"length":length,"point":a.lerp(b,t),"distance":length*t}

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
    return PAINT.stage_for(plot,ART.growth_fraction(plot,tick))

func botanical(crop: String) -> Texture2D:
    return PAINT.texture_for(crop)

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
        # Nursery/survey activity belongs to the existing indoor stations;
        # do not show a mature plant outdoors while seed work occurs inside.
        var tex:=PAINT.stage_texture(crop,visual) if PAINT.plant_stage(visual) and visual!="nursery" else null
        if tex!=null:
            var bed: Array=slot["bed_bounds"]
            var center: Array=slot["center"]
            var grid:=PAINT.arrangement(crop,visual)
            var width:=PAINT.map_width(crop,visual)
            for x_index in range(grid.x):
                for y_index in range(grid.y):
                    var x:=lerpf(float(bed[0])+0.65,float(bed[2])-0.65,float(x_index)/float(maxi(1,grid.x-1))) if grid.x>1 else float(center[0])
                    var y:=lerpf(float(bed[1])+0.70,float(bed[3])-0.70,float(y_index)/float(maxi(1,grid.y-1))) if grid.y>1 else float(center[1])
                    var at:=point(space,[x,y,float(center[2])])
                    var variation:=0.92+0.04*float((x_index+y_index*3+i)%5)
                    var rect:=PAINT.plant_rect(tex,at,width*variation)
                    plants.append({"texture":tex,"rect":rect,"depth":at.y,"tint":PAINT.tint(visual),"plot_id":id,"crop":crop,"stage":visual,"art_source":PAINT.source_label(crop),"stage_source":PAINT.stage_source(crop,visual)})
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
        # Keep the exact source-certified access foot. Orient the single
        # authored facing toward the real bed instead of moving through a rail.
        var foot_world:=point(space,pos)
        var center_world:=point(space,slot["center"])
        var face_left:=station.is_empty() and center_world.x<foot_world.x
        actors[worker_id]={"disciple_id":worker_id,"job_id":wage,"building_id":field_id,"profession":"herbalism","mode":"work","source_slot":i,"world":foot_world,"plot_id":id,"station":station,"inside":not station.is_empty(),"visual_only":false,"binding":"FIELD_V9_ACTUAL_JOB","work_profile":str(job.get("field_work_profile","")),"field_face_left":face_left,"bed_center_world":center_world,"activity":action if not action.is_empty() else ("qi_branch" if phase=="v3_project" and bool(plot.get("v3_project",{}).get("branch",false)) else phase)}
    # Only genuine healthy, local, unassigned idle members of the herbalism
    # crew. Stable allocation, no fabricated job/worker or walking route.
    var idle_slots: Array=[]
    for key in anchors:
        if str(anchors[key].get("type",""))=="idle_visual":
            idle_slots.append(str(key))
    idle_slots.sort()
    # Prefer long, separated source-clear stations. Remaining existing
    # anchors retain stationary staging, not an unverified walking route.
    var preferred: Array=["rest_east_1","sorting_west_2","rest_east_2","sorting_west_1","sorting_east_1","rest_west_1","rest_west_2","reading_east_1","reading_west_2","reading_west_1"]
    for i in range(preferred.size()-1,-1,-1):
        var station: String=preferred[i]
        if idle_walks.has(station) and idle_slots.has(station):
            idle_slots.erase(station)
            idle_slots.push_front(station)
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
    return str({"propagate":"Nhân giống","nursery":"Nhân giống","survey":"Khảo giống","plant":"Gieo trồng","harvest":"Thu hoạch","rejuvenate":"Tái sinh","v3_project":"Cải tạo đất","qi_branch":"Mở linh khí"}.get(activity,"Linh Điền"))
