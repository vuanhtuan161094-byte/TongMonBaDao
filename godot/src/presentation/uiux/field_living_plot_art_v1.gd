extends Control
## Original, layered botanical plot illustration in the real facility.
## UI-only: uses actual admitted phase and worker, no clock or Save writes.
const ROOT := "res://art/uiux/field_living_v1/"
const PAINT := preload("res://src/presentation/uiux/field_v9_painterly.gd")
const BED = preload("res://art/uiux/field_living_v1/soil_bed.svg")
const WORKER = preload("res://src/presentation/p3/at13_worker_visual.gd")
const AT13_BINDING = preload("res://src/presentation/p3/at13_job_binding.gd")
const FIELD_MOTION = preload("res://src/presentation/uiux/field_work_motion.gd")
const V3_DATA = preload("res://src/simulation/economy/economy_v3_r1_r3.gd")
static var textures: Dictionary = {}
var crop_texture: Texture2D
var stage := "empty"
var crop_id := ""
var fraction := 0.0
var soil := 0
var worker := false
var work_phase := ""
var work_profile := ""
var work_job_id := ""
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

# Display the actual paid operation clock separately from botanical maturity.
# A planting seed stays a seed even as the work bar advances.
static func progress_fraction(plot: Dictionary,tick: int) -> float:
    if str(plot.get("status",""))!="growing":
        return 0.0
    var phase:=str(plot.get("r9_phase",""))
    if phase=="v3_special_spent":
        return 0.0
    if phase in ["plant","harvest","propagate","v3_project","v3_special_work"]:
        var start:=int(plot.get("started_tick",tick))
        var finish:=int(plot.get("finish_tick",tick))
        return clampf(float(tick-start)/float(maxi(1,finish-start)),0.0,1.0)
    return growth_fraction(plot,tick)

func bind_plot(state: SimulationState,site: BuildingState,plot: Dictionary) -> void:
    crop_id = str(plot.get("crop_id",""))
    soil = int(site.production_state.get("v3_plot_environment",{}).get(str(plot.get("plot_id","")),{}).get("soil",0))
    fraction = growth_fraction(plot,state.tick)
    var phase := str(plot.get("r9_phase",""))
    work_phase = phase
    var occupied := str(plot.get("status","")) == "growing"
    stage=PAINT.stage_for(plot,fraction)
    if phase=="v3_special_work":
        work_phase=str(plot.get("v3_special",{}).get("action",""))
    var actor: DiscipleState = state.disciples.get(StringName(plot.get("assigned_worker_id","")))
    var id := str(plot.get("economy_a_wage_job_id",""))
    worker = occupied and AT13_BINDING.ready_worker(actor) and not id.is_empty() and phase in ["plant","harvest","propagate","v3_project","v3_special_work"] and state.tick >= int(plot.get("started_tick",state.tick+1)) and state.tick < int(plot.get("finish_tick",-1)) and not state.sect.economy_a_receipts.has("wage:"+id)
    var next_profile:=FIELD_MOTION.profile(plot) if worker else ""
    var next_job_id:=id if worker else ""
    if next_job_id!=work_job_id or next_profile!=work_profile:
        elapsed=0.0
        animation_frame=0
    work_job_id=next_job_id
    work_profile=next_profile
    crop_texture=PAINT.stage_texture(crop_id,stage)
    set_process(worker or stage in ["sprout","leaf","mature"])
    queue_redraw()

func evidence() -> Dictionary:
    return {"crop":crop_id,"stage":stage,"fraction":fraction,"soil":soil,"worker":worker,"phase":work_phase,"art_source":PAINT.source_label(crop_id),"stage_source":PAINT.stage_source(crop_id,stage),"work_profile":work_profile,"work_job_id":work_job_id,"work_frame":animation_frame,"v9_bed":PAINT.bed()!=null}

func _process(delta: float) -> void:
    if not is_visible_in_tree():
        return
    elapsed += delta
    redraw_elapsed += delta
    var next_frame:=FIELD_MOTION.frame_at(work_profile,elapsed*1000.0) if not work_profile.is_empty() else int(floor(elapsed/0.14))%8
    var work_changed:=worker and next_frame!=animation_frame
    animation_frame=next_frame
    var plant_changed:=stage in ["sprout","leaf","mature"] and redraw_elapsed>=0.125
    if plant_changed:
        redraw_elapsed=fmod(redraw_elapsed,0.125)
    if work_changed or plant_changed:
        queue_redraw()

func _draw() -> void:
    var s := minf(size.x/160.0,size.y/68.0)
    if s <= 0.0:
        return
    var origin := Vector2((size.x-160.0*s)*0.5,(size.y-68.0*s)*0.5)
    var soil_art:=PAINT.bed()
    var tint := Color.WHITE.lerp(Color("c8e2a7"),float(clampi(soil,0,3))*0.09)
    # Exact V9 bed cut-out: aspect-preserving, with room for plants above it.
    var bed:=Rect2(origin+Vector2(32,10)*s,Vector2(96,60)*s)
    if soil_art!=null:
        var width:=60.0*float(soil_art.get_width())/maxf(1.0,float(soil_art.get_height()))
        bed=Rect2(origin+Vector2((160.0-width)*0.5,8)*s,Vector2(width,60)*s)
        draw_texture_rect(soil_art,bed,false,tint)
    else:
        bed=Rect2(origin+Vector2(0,5)*s,Vector2(160,60)*s)
        draw_texture_rect(BED,bed,false,tint)
    if crop_texture!=null and PAINT.plant_stage(stage):
        var grid:=PAINT.arrangement(crop_id,stage)
        var plant_width:=PAINT.map_width(crop_id,stage)*0.44*s
        # Use the same species/stage as MAP01, with a small projected grid
        # over the actual soil diamond rather than inventing another bed.
        var rows: Array[Dictionary]=[]
        for a in range(grid.x):
            for b in range(grid.y):
                var fx:=float(a)/float(maxi(1,grid.x-1))-0.5 if grid.x>1 else 0.0
                var fy:=float(b)/float(maxi(1,grid.y-1))-0.5 if grid.y>1 else 0.0
                var base:=bed.position+bed.size*Vector2(0.5+(fx-fy)*0.39,0.55+(fx+fy)*0.34)
                var bend:=sin(elapsed*1.8+float(a*3+b))*0.7*s if stage in ["sprout","leaf","mature"] else 0.0
                base.x+=bend
                rows.append({"base":base,"rect":PAINT.plant_rect(crop_texture,base,plant_width*(0.9+0.06*float((a+b)%3)))})
        rows.sort_custom(func(a: Dictionary,b: Dictionary)->bool:return (a["base"] as Vector2).y<(b["base"] as Vector2).y)
        for row in rows:
            draw_texture_rect(crop_texture,row["rect"],false,PAINT.tint(stage))
    if worker:
        var tex := WORKER.texture_for("03_linh_thuc","work")
        if tex != null:
            var source := Rect2(Vector2(animation_frame%4,int(animation_frame/4.0))*256,Vector2(256,256))
            var dest := Rect2(origin+Vector2(103,2)*s,Vector2(53,53)*s)
            draw_texture_rect_region(tex,dest,source)
            if not work_profile.is_empty():
                var props:=FIELD_MOTION.props_texture()
                if props!=null:
                    draw_texture_rect_region(props,Rect2(origin+Vector2(128,33)*s,Vector2(24,24)*s),FIELD_MOTION.source_rect(work_profile,animation_frame))
