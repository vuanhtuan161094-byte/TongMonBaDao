extends Control
## Original, layered botanical plot illustration in the real facility.
## UI-only: uses actual admitted phase and worker, no clock or Save writes.
const ROOT := "res://art/uiux/field_living_v1/"
const BED = preload("res://art/uiux/field_living_v1/soil_bed.svg")
const WORKER = preload("res://src/presentation/p3/at13_worker_visual.gd")
const V3_DATA = preload("res://src/simulation/economy/economy_v3_r1_r3.gd")
static var textures: Dictionary = {}
var crop_texture: Texture2D
var stage := "empty"
var crop_id := ""
var fraction := 0.0
var soil := 0
var worker := false
var work_phase := ""
var elapsed := 0.0
var redraw_elapsed := 0.0
var animation_frame := 0

static func growth_fraction(plot: Dictionary,tick: int) -> float:
    if str(plot.get("status","")) != "growing":
        return 0.0
    var phase := str(plot.get("r9_phase",""))
    if phase in ["ready","harvest","v3_special_ready","v3_special_spent"]:
        return 1.0
    if phase in ["plant","propagate","v3_project"]:
        return 0.0
    var special: Dictionary = plot.get("v3_special",{})
    if phase == "v3_special_work":
        return 1.0 if str(special.get("action","")) == "harvest" else 0.0
    var until := maxi(0,int(plot.get("finish_tick",tick))-tick)
    if phase == "v3_special_grow":
        var plan := V3_DATA.special_field_plan(StringName(plot.get("crop_id","")),int(special.get("plan_version",1)))
        var duration := int(plan.get("interval",1)) if int(special.get("count",0)) > 0 else int(plan.get("maturity",1))
        return clampf(1.0-float(until+maxi(0,int(special.get("remaining",0))))/float(maxi(1,duration)),0.0,1.0)
    if phase == "grow":
        return clampf(1.0-float(until)/float(maxi(1,int(plot.get("r9_growth_ticks",1)))),0.0,1.0)
    return clampf(float(tick-int(plot.get("started_tick",tick)))/float(maxi(1,int(plot.get("finish_tick",tick))-int(plot.get("started_tick",tick)))),0.0,1.0)

func bind_plot(state: SimulationState,site: BuildingState,plot: Dictionary) -> void:
    crop_id = str(plot.get("crop_id",""))
    soil = int(site.production_state.get("v3_plot_environment",{}).get(str(plot.get("plot_id","")),{}).get("soil",0))
    fraction = growth_fraction(plot,state.tick)
    var phase := str(plot.get("r9_phase",""))
    work_phase = phase
    var occupied := str(plot.get("status","")) == "growing"
    stage = "empty"
    if occupied:
        if phase == "v3_project":
            stage = "soil"
        elif phase == "propagate":
            stage = "nursery"
        elif phase == "v3_special_spent":
            stage = "spent"
        elif phase == "v3_special_work":
            var action := str(plot.get("v3_special",{}).get("action",""))
            stage = str({"survey":"soil","nursery":"nursery","plant":"seed","harvest":"mature","rejuvenate":"sprout"}.get(action,"soil"))
            work_phase = action
        elif phase == "plant":
            stage = "seed"
        elif phase in ["ready","harvest","v3_special_ready"]:
            stage = "mature"
        else:
            stage = "sprout" if fraction < 0.34 else ("leaf" if fraction < 0.80 else "mature")
    var actor: DiscipleState = state.disciples.get(StringName(plot.get("assigned_worker_id","")))
    var id := str(plot.get("economy_a_wage_job_id",""))
    worker = occupied and actor != null and actor.hp > 0.0 and actor.injury_level == 0 and actor.region_id == &"sect" and actor.active_pve_encounter_id.is_empty() and phase in ["plant","harvest","propagate","v3_project","v3_special_work"] and state.tick < int(plot.get("finish_tick",-1)) and not state.sect.economy_a_receipts.has("wage:"+id)
    crop_texture = null
    if not crop_id.is_empty():
        var path := ROOT+crop_id+".svg"
        if not textures.has(path):
            textures[path] = load(path) if ResourceLoader.exists(path) else null
        crop_texture = textures[path] as Texture2D
    set_process(worker or stage in ["sprout","leaf","mature"])
    queue_redraw()

func evidence() -> Dictionary:
    return {"crop":crop_id,"stage":stage,"fraction":fraction,"soil":soil,"worker":worker,"phase":work_phase}

func _process(delta: float) -> void:
    if not is_visible_in_tree():
        return
    elapsed += delta
    redraw_elapsed += delta
    if redraw_elapsed >= 0.125:
        redraw_elapsed = fmod(redraw_elapsed,0.125)
        animation_frame = int(floor(elapsed/0.14))%8
        queue_redraw()

func _draw() -> void:
    var s := minf(size.x/160.0,size.y/68.0)
    if s <= 0.0:
        return
    var origin := Vector2((size.x-160.0*s)*0.5,(size.y-68.0*s)*0.5)
    var bed := Rect2(origin+Vector2(0,5)*s,Vector2(160,60)*s)
    var tint := Color.WHITE.lerp(Color("c8e2a7"),float(clampi(soil,0,3))*0.09)
    draw_texture_rect(BED,bed,false,tint)
    if crop_texture != null and stage in ["seed","nursery","sprout","leaf","mature","spent"]:
        var plant_size := float({"seed":12,"nursery":18,"sprout":27,"leaf":38,"mature":51,"spent":18}[stage])
        var tree := crop_id in ["thanh_linh_qua","tu_van_linh_diep","huyen_can"]
        if tree and stage == "mature":
            plant_size = 60.0
        var anchors: Array[Vector2] = [Vector2(53,36),Vector2(88,39),Vector2(118,44),Vector2(33,46),Vector2(70,51),Vector2(99,55)]
        if tree:
            anchors = [Vector2(58,43),Vector2(96,51)]
        for index in range(anchors.size()):
            var bend := sin(elapsed*1.8+float(index)*0.9)*0.8 if stage in ["sprout","leaf","mature"] else 0.0
            var extent := Vector2.ONE*plant_size*(0.88+0.05*float(index%3))
            var base := anchors[index]+Vector2(bend,0)
            var rect := Rect2(origin+(base-Vector2(extent.x*0.5,extent.y*0.88))*s,extent*s)
            var color := Color("b4a07d") if stage == "spent" else Color.WHITE
            draw_texture_rect(crop_texture,rect,false,color)
    if worker:
        var tex := WORKER.texture_for("03_linh_thuc","work")
        if tex != null:
            var source := Rect2(Vector2(animation_frame%4,int(animation_frame/4.0))*256,Vector2(256,256))
            var dest := Rect2(origin+Vector2(103,2)*s,Vector2(53,53)*s)
            draw_texture_rect_region(tex,dest,source)
