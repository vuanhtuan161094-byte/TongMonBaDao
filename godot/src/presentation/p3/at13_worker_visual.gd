extends Node2D
## Presentation-only candidate. No state writes, no new actors, no rig.
const ROOT := "res://art/map01/at13/"
const DIRECTIONS := {"down":0,"front":0,"right":1,"up":2,"back":2,"left":3}
const SIZE := 64.0
const CELL := 256
const PIVOT := Vector2(128,236)
const NODE_NAME := "AT13WorkerVisual"
const FIELD_MOTION := preload("res://src/presentation/uiux/field_work_motion.gd")
const MINE_MOTION := preload("res://src/presentation/uiux/mining_work_motion.gd")
const MINE_CONTACT = preload("res://src/presentation/uiux/mining_contact_art.gd")
const FORGE_MOTION = preload("res://src/presentation/uiux/forge_work_motion.gd")
const PRODUCTION_FX = preload("res://src/presentation/uiux/production_raster_fx.gd")
static var cache: Dictionary = {}
var job := ""
var mode := ""
var dir := 0
var has_walk := false
var show_badge := false
var show_cargo := false
var cargo_only := false
var moving := false
var t_ms := 0.0
var frame := 0
var field_profile := ""
var field_job_id := ""
var mine_job_id := ""
var field_face_left := false
var mine_face_left := false
var mine_r61_ore := ""
var mine_contact_delta := Vector2.ZERO
var mine_physical_active := false
var forge_profile: String=""
var forge_station: String=""
var forge_contact_delta: Vector2=Vector2.ZERO
var hidden_body_items: Array[CanvasItem] = []
var old_visibility: Array[bool] = []

static func enabled() -> bool:
    return true

static func texture_for(folder: String, key: String) -> Texture2D:
    var path := ROOT + folder + "/" + key + ".png"
    if not cache.has(path):
        cache[path] = load(path) if ResourceLoader.exists(path) else null
    return cache[path] as Texture2D

# Select the occupational body only when its authored clip really matches
# the current motion. Otherwise restore the existing AS-CHAR body; keep
# only an exact supported cargo prop if the real row owns that cargo.
static func locomotion_row(binding: Dictionary) -> Dictionary:
    if binding.is_empty():
        return {}
    var row:=binding.duplicate()
    var folder:=str(row.get("job",""))
    var mode:=str(row.get("mode",""))
    var moving_now:=bool(row.get("moving",mode in ["move","carry"]))
    if not bool(row.get("cargo_only",false)) and (mode=="idle" or (mode in ["move","carry"] and (not moving_now or texture_for(folder,"walk")==null))):
        if mode=="carry" and bool(row.get("cargo",false)) and texture_for(folder,"cargo")!=null:
            row["cargo_only"]=true
        else:
            return {}
    return row

static func sync_actor(actor: ModularDiscipleActor, binding: Dictionary, badges: bool) -> void:
    var node = actor.get_node_or_null(NODE_NAME)
    var row := locomotion_row(binding) if enabled() else {}
    var mode:=str(binding.get("mode",""))
    if mode in ["idle","move","carry"] and (row.is_empty() or bool(row.get("cargo_only",false))):
        if mode in ["move","carry"] and bool(binding.get("moving",mode in ["move","carry"])):
            actor.play_map_walk()
        else:
            actor.play_map_idle()
    if not row.is_empty():
        var folder := str(row["job"])
        if folder.is_empty():
            row = {}
        else:
            var required: Array = ["cargo"] if bool(row.get("cargo_only",false)) else ["idle","work","cargo","job_icon"]
            for key in required:
                if texture_for(folder,str(key)) == null:
                    row = {}
                    break
    if row.is_empty():
        if node != null:
            node.restore_body()
            actor.remove_child(node)
            node.queue_free()
        return
    if node == null:
        node = load("res://src/presentation/p3/at13_worker_visual.gd").new()
        node.name = NODE_NAME
        actor.add_child(node)
        node.position = DiscipleActorVisualCatalog.ACTOR_FOOT_POINT
        node.z_index = 2
        node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
    node.apply_row(actor,row,badges)

func apply_row(actor: ModularDiscipleActor, row: Dictionary, badges: bool) -> void:
    var next_job := str(row["job"])
    var next_mode := str(row["mode"])
    var next_forge: String=str(row.get("forge_activity","")) if next_job=="05_luyen_khi" and next_mode=="work" else ""
    var next_station: String=str(row.get("forge_station",""))
    var next_contact: Vector2=Vector2(row.get("forge_contact_delta",Vector2.ZERO))
    if not FORGE_MOTION.valid(next_forge,next_station,next_contact):
        next_forge=""
    # Existing non-physical fallback retains its original atlas behavior.
    if next_job=="05_luyen_khi" and next_mode=="work" and str(row.get("forge_activity",""))=="study" and next_forge.is_empty():
        next_mode="idle"
    var next_profile:=str(row.get("field_work_profile","")) if next_job=="03_linh_thuc" and next_mode=="work" else ""
    if next_profile not in FIELD_MOTION.ROWS:
        next_profile=""
    var next_field_job:=str(row.get("job_id","")) if not next_profile.is_empty() else ""
    var next_mine_job:=str(row.get("job_id","")) if next_job=="01_khai_khoang" and next_mode=="work" and bool(row.get("mine_paid_job",false)) else ""
    if job != next_job or mode != next_mode or field_profile!=next_profile or field_job_id!=next_field_job or mine_job_id!=next_mine_job or forge_profile!=next_forge or forge_station!=next_station:
        t_ms = 0.0
        frame = 0
    forge_profile=next_forge
    forge_station=next_station
    forge_contact_delta=next_contact
    field_profile=next_profile
    field_job_id=next_field_job
    mine_job_id=next_mine_job
    if not mine_job_id.is_empty():
        frame=MINE_MOTION.frame_for_job(mine_job_id,Time.get_ticks_msec())
    field_face_left=bool(row.get("field_face_left",false))
    mine_face_left=bool(row.get("mine_face_left",false))
    mine_r61_ore=str(row.get("mine_r61_ore",""))
    mine_contact_delta=Vector2(row.get("mine_contact_delta",Vector2.ZERO))
    mine_physical_active=next_job=="01_khai_khoang" and next_mode=="work" and not mine_r61_ore.is_empty() and mine_contact_delta.is_finite() and mine_contact_delta.length()>=15.0 and mine_contact_delta.length()<=80.0
    if not field_profile.is_empty():
        frame=FIELD_MOTION.frame_for_job(field_profile,field_job_id,Time.get_ticks_msec())
    job = next_job
    mode = next_mode
    dir = int(DIRECTIONS.get(str(actor.facing),0))
    cargo_only = bool(row.get("cargo_only",false))
    moving = bool(row.get("moving",mode in ["move","carry"]))
    has_walk = not cargo_only and texture_for(job,"walk") != null
    show_badge = badges and not cargo_only
    show_cargo = bool(row.get("cargo",false)) and mode == "carry"
    if cargo_only:
        restore_body()
        z_index = 2 if dir == 2 else 0
        frame = 0
        queue_redraw()
        return
    z_index = 2
    for item in [actor.visual_root,actor.baked_sprite,actor.fallback_visual]:
        if is_instance_valid(item) and not hidden_body_items.has(item):
            hidden_body_items.append(item)
            old_visibility.append(item.visible)
        if is_instance_valid(item):
            item.hide()
    queue_redraw()

func restore_body() -> void:
    for i in range(hidden_body_items.size()):
        if is_instance_valid(hidden_body_items[i]):
            hidden_body_items[i].visible = old_visibility[i]
    hidden_body_items.clear()
    old_visibility.clear()

func _exit_tree() -> void:
    restore_body()

func _process(delta: float) -> void:
    if not is_visible_in_tree():
        return
    var work_ms := 160.0 if job == "08_tran_phap" else (150.0 if job == "07_luyen_phap_bao" else 140.0)
    var cycle_ms := work_ms*8.0 if mode == "work" else 720.0
    if not field_profile.is_empty():
        cycle_ms=FIELD_MOTION.duration_ms(field_profile)
    t_ms = fmod(t_ms + delta*1000.0, cycle_ms)
    var next := 0
    if mode == "work":
        if not mine_job_id.is_empty():
            next=MINE_MOTION.frame_for_job(mine_job_id,Time.get_ticks_msec())
        else:
            next = FIELD_MOTION.frame_for_job(field_profile,field_job_id,Time.get_ticks_msec()) if not field_profile.is_empty() else int(floor(t_ms / work_ms)) % 8
    elif has_walk and moving and mode in ["move","carry"]:
        var u := fmod(t_ms,720.0)
        if job == "01_khai_khoang":
            next = 0 if u < 120 else (1 if u < 360 else (2 if u < 480 else 3))
        else:
            next = int(floor(u/180.0))
    if next != frame:
        frame = next
        queue_redraw()

func _draw() -> void:
    if job.is_empty():
        return
    var rect := Rect2(-PIVOT*(SIZE/float(CELL)),Vector2.ONE*SIZE)
    if cargo_only:
        var goods := texture_for(job,"cargo")
        if show_cargo and goods != null:
            draw_texture_rect_region(goods,rect,Rect2(Vector2(0,dir)*CELL,Vector2.ONE*CELL))
        return
    var key := "work" if mode == "work" else ("walk" if has_walk and moving and mode in ["move","carry"] else "idle")
    var source := Rect2(Vector2(frame%4,dir)*CELL,Vector2.ONE*CELL)
    if key == "work":
        source.position.y = floor(float(frame)/4.0)*CELL
    elif key == "idle":
        source.position = Vector2(dir*CELL,0)
    var body := texture_for(job,key)
    if not forge_profile.is_empty():
        # The old work sheet contains a second anvil. Reuse the character's
        # idle sheet, with a shared lean and actual station-contact tool FX.
        body=texture_for(job,"idle")
        source=Rect2(Vector2(dir*CELL,0),Vector2.ONE*CELL)
        rect=FORGE_MOTION.body_rect(rect,forge_profile,frame,1.0)
    var original_mine_atlas: Texture2D=null
    var physical_draw:=false
    if job=="01_khai_khoang" and key=="work" and not mine_r61_ore.is_empty():
        if mine_physical_active:
            original_mine_atlas=body
            var separated:=MINE_CONTACT.body_texture(body)
            if separated!=null:
                body=separated
                physical_draw=true
        if not physical_draw:
            body=MINE_MOTION.ore_work_texture(body,mine_r61_ore)
    var candidate: Texture2D=null
    if mode=="work" and not field_profile.is_empty():
        candidate=FIELD_MOTION.body_candidate_texture(field_profile)
        if candidate!=null:
            body=candidate
            source=FIELD_MOTION.body_rect(field_profile,frame)
    var cargo := texture_for(job,"cargo")
    var cargo_source := Rect2(Vector2(frame if has_walk and moving else 0,dir)*CELL,Vector2.ONE*CELL)
    if show_cargo and cargo != null and dir != 2:
        draw_texture_rect_region(cargo,rect,cargo_source)
    if body != null:
        # Reflect the single-facing occupational candidate around its fixed
        # foot pivot; this is not a new authored direction or a route.
        if (candidate!=null and field_face_left) or (job=="01_khai_khoang" and key=="work" and mine_face_left):
            draw_set_transform(Vector2.ZERO,0.0,Vector2(-1,1))
            draw_texture_rect_region(body,rect,source)
            draw_set_transform(Vector2.ZERO)
        else:
            draw_texture_rect_region(body,rect,source)
    if physical_draw:
        MINE_CONTACT.draw_tool(self,original_mine_atlas,frame,Vector2.ZERO,SIZE,mine_contact_delta,mine_face_left,mine_r61_ore)
    if show_cargo and cargo != null and dir == 2:
        draw_texture_rect_region(cargo,rect,cargo_source)
    # Ground props only; not a new body, hand socket, or production event.
    if mode=="work" and not field_profile.is_empty() and candidate==null:
        var props:=FIELD_MOTION.props_texture()
        if props!=null:
            draw_texture_rect_region(props,Rect2(-9,-22,28,28),FIELD_MOTION.source_rect(field_profile,frame))
    if mode=="work" and not field_profile.is_empty() and not field_job_id.is_empty() and body!=null:
        PRODUCTION_FX.field(self,Vector2.ZERO,field_profile,frame,field_face_left,candidate!=null,1.0)
    if not forge_profile.is_empty():
        FORGE_MOTION.draw_activity(self,Vector2.ZERO,forge_contact_delta,forge_station,forge_profile,frame)
    if show_badge and get_global_transform().x.length()*SIZE >= 36.0:
        if not forge_profile.is_empty():
            FORGE_MOTION.draw_badge(self,Vector2(0,-57),forge_profile,.68)
        else:
            var icon := texture_for(job,"job_icon")
            if icon != null:
                draw_texture_rect(icon,Rect2(-12,-SIZE-24,24,24),false)
