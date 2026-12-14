extends Control
## Original, layered botanical plot illustration in the real facility.
## UI-only: uses actual admitted phase and worker, no clock or Save writes.
const ROOT := "res://art/uiux/field_living_v1/"
const PAINT := preload("res://src/presentation/uiux/field_v9_painterly.gd")
const BED = preload("res://art/uiux/field_living_v1/soil_bed.svg")
const WORKER = preload("res://src/presentation/p3/at13_worker_visual.gd")
const AT13_BINDING = preload("res://src/presentation/p3/at13_job_binding.gd")
const FIELD_MOTION = preload("res://src/presentation/uiux/field_work_motion.gd")
const PRODUCTION_FX = preload("res://src/presentation/uiux/production_raster_fx.gd")
const V3_DATA = preload("res://src/simulation/economy/economy_v3_r1_r3.gd")
static var textures: Dictionary = {}
var crop_texture: Texture2D
var crop_bounds := Rect2()
static var crop_bounds_cache: Dictionary={}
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
    crop_bounds=_texture_bounds(crop_texture)
    if not work_profile.is_empty():
        animation_frame=FIELD_MOTION.frame_for_job(work_profile,work_job_id,Time.get_ticks_msec())
    set_process(worker or stage in ["sprout","leaf","mature","regrow"])
    queue_redraw()

# Read the alpha bounds once per imported texture. Thumbnails are enlarged
# representative botanical illustrations, not a second count of live crops.
static func _texture_bounds(tex: Texture2D) -> Rect2:
    if tex==null:
        return Rect2()
    # LD06 atlas regions are already tight and preserve their ground margin.
    if tex is AtlasTexture:
        return Rect2(Vector2.ZERO,tex.get_size())
    var id:=tex.get_instance_id()
    if not crop_bounds_cache.has(id):
        var bounds:=Rect2(Vector2.ZERO,tex.get_size())
        var image:=tex.get_image()
        if image!=null and not image.is_empty():
            if not image.is_compressed() or image.decompress()==OK:
                var used:=image.get_used_rect()
                if used.size.x>0 and used.size.y>0:
                    bounds=Rect2(used)
        crop_bounds_cache[id]=bounds
    return crop_bounds_cache[id]

func evidence() -> Dictionary:
    return {"crop":crop_id,"stage":stage,"fraction":fraction,"soil":soil,"worker":worker,"phase":work_phase,"art_source":PAINT.source_label(crop_id),"stage_source":PAINT.stage_source(crop_id,stage),"work_profile":work_profile,"work_job_id":work_job_id,"work_frame":animation_frame,"body_source":FIELD_MOTION.body_source(work_profile) if worker else "","v9_bed":PAINT.bed()!=null}

func _process(delta: float) -> void:
    if not is_visible_in_tree():
        return
    elapsed += delta
    redraw_elapsed += delta
    var next_frame:=FIELD_MOTION.frame_for_job(work_profile,work_job_id,Time.get_ticks_msec()) if not work_profile.is_empty() else int(floor(elapsed/0.14))%8
    var work_changed:=worker and next_frame!=animation_frame
    animation_frame=next_frame
    var plant_changed:=stage in ["sprout","leaf","mature","regrow"] and redraw_elapsed>=0.125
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
    # Show the real V9 bed and a few enlarged representatives of the
    # actual stage, rather than dozens of unreadable miniature plants.
    # The authoritative plot density on MAP01 is not changed.
    var center_x:=66.0 if worker else 80.0
    var bed:=Rect2(origin+Vector2(center_x-48,22)*s,Vector2(96,45)*s)
    if soil_art!=null:
        var width:=45.0*float(soil_art.get_width())/maxf(1.0,float(soil_art.get_height()))
        bed=Rect2(origin+Vector2(center_x-width*0.5,22)*s,Vector2(width,45)*s)
        draw_texture_rect(soil_art,bed,false,tint)
    else:
        bed=Rect2(origin+Vector2(center_x-62,20)*s,Vector2(124,47)*s)
        draw_texture_rect(BED,bed,false,tint)
    if crop_texture!=null and PAINT.plant_stage(stage) and crop_bounds.size.x>0.0 and crop_bounds.size.y>0.0:
        var single:=stage=="nursery" or (PAINT.is_tree(crop_id) and stage in ["leaf","mature","regrow","spent"])
        # Typed arrays cannot receive the untyped array produced by a ternary.
        var offsets: Array[Vector2]=[]
        if single:
            offsets.append(Vector2.ZERO)
        else:
            offsets.append(Vector2(-17,-2))
            offsets.append(Vector2(17,-2))
            offsets.append(Vector2(0,7))
        var width:=float({"seed":20,"nursery":42,"sprout":29,"leaf":38,"mature":43,"regrow":43,"spent":43}.get(stage,29))
        if single and PAINT.is_tree(crop_id):
            width=58.0
        for i in range(offsets.size()):
            var offset: Vector2=offsets[i]
            var extent:=Vector2(width,width*crop_bounds.size.y/crop_bounds.size.x)
            if extent.y>48.0:
                extent*=48.0/extent.y
            var base:=origin+Vector2(center_x+offset.x,51.0+offset.y)*s
            if stage in ["sprout","leaf","mature","regrow"]:
                base.x+=sin(elapsed*1.8+float(i)*1.3)*0.45*s
            var dest:=Rect2(base-Vector2(extent.x*0.5,extent.y*0.94)*s,extent*s)
            draw_texture_rect_region(crop_texture,dest,crop_bounds,PAINT.tint(stage))
    if worker:
        var candidate:=FIELD_MOTION.body_candidate_texture(work_profile)
        var tex:=candidate if candidate!=null else WORKER.texture_for("03_linh_thuc","work")
        if tex != null:
            var source:=FIELD_MOTION.body_rect(work_profile,animation_frame) if candidate!=null else Rect2(Vector2(animation_frame%4,int(animation_frame/4.0))*256,Vector2(256,256))
            var dest := Rect2(origin+Vector2(86 if candidate!=null else 103,2)*s,Vector2(53,53)*s)
            if candidate!=null:
                # Crop is on the left in this real card; same candidate
                # faces the bed in the miniature as in the native world.
                draw_set_transform(Vector2(2.0*dest.get_center().x,0),0.0,Vector2(-1,1))
                draw_texture_rect_region(tex,dest,source)
                draw_set_transform(Vector2.ZERO)
            else:
                draw_texture_rect_region(tex,dest,source)
            if not work_profile.is_empty() and candidate==null:
                var props:=FIELD_MOTION.props_texture()
                if props!=null:
                    draw_texture_rect_region(props,Rect2(origin+Vector2(128,33)*s,Vector2(24,24)*s),FIELD_MOTION.source_rect(work_profile,animation_frame))
            if not work_job_id.is_empty() and not work_profile.is_empty():
                var worker_foot: Vector2=dest.position+dest.size*Vector2(0.5,236.0/256.0)
                PRODUCTION_FX.field(self,worker_foot,work_profile,animation_frame,candidate!=null,candidate!=null,dest.size.x/64.0)
