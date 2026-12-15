extends Control
## PA01 selected-mine room illustration, read-only; no additional actors,
## scheduler, job, resource, animation authority or Save state.
const SOURCE_PATH := "res://art/uiux/premium_art_v2/PA01_mine.webp"
const SKIN = preload("res://src/presentation/uiux/imperial_ui02_skin.gd")
const JOB_BINDING = preload("res://src/presentation/p3/at13_job_binding.gd")
const WORKER_ART = preload("res://src/presentation/p3/at13_worker_visual.gd")
const QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
const ITEM_ART = preload("res://src/presentation/uiux/sect_item_visual_v1.gd")
const FLOOR_POINTS := [Vector2(0.23,0.81),Vector2(0.37,0.76),Vector2(0.53,0.90),Vector2(0.68,0.79),Vector2(0.83,0.87)]
const SPRITE_CELL := 256.0
const MOTION := preload("res://src/presentation/uiux/mining_work_motion.gd")
const MINE_CONTACT = preload("res://src/presentation/uiux/mining_contact_art.gd")
static var _card_theme: Theme
static var _room_texture: Texture2D
# CI450's exact registered high-density R6.1 interior, not a new room layout.
const CI450_ROOT := "res://art/map01/imperial_native/mining_r61/"
const CI450_DETAIL := CI450_ROOT+"mine_R6_1_OPEN_detail_240.png"
const CI450_MANIFEST := "27fce9af0b7e7b19d377bdc6185902097ca27a02c979aff0b9d1da04ddcca469"
const CI450_RECEIPT := "9c1b0442390018e98e7f9addd4493d119e3b1191601d1613b3427c5b6e01e16f"
const CI450_DETAIL_SHA := "4da8e5783336e90cf62b4ffe7c4db6b2baccf67fddc36d694af39d92600241ad"
const DETAIL_NATIVE_ORIGIN := Vector2(445.14485677083337,3018.912353515625)
const DETAIL_REGION := Rect2(100,329,1890,1400)
static var _physical_detail: Texture2D
var physical_room:=false
var physical_bindings: Dictionary={}
var _work_texture: Texture2D
var _active_ids: Array[String] = []
var _active_rows: Dictionary={}
var _frames: Dictionary={}
var page:=0
var focus_id: String=""
var room_zoom:=1.0
var detailed:=false
var _caption: Label
var _caption_band: ColorRect
var _elapsed := 0.0
var _frame := 0
var _site_key := ""

static func room_texture() -> Texture2D:
    # Missing untransferred binary is not a fake interior or parse failure.
    if _room_texture == null and ResourceLoader.exists(SOURCE_PATH,"Texture2D"):
        _room_texture = load(SOURCE_PATH) as Texture2D
    return _room_texture

static func theme_for_cards() -> Theme:
    if _card_theme == null:
        _card_theme = Theme.new()
        _card_theme.set_type_variation(&"PremiumMineCard",&"PanelContainer")
        var fill := StyleBoxFlat.new()
        fill.bg_color = Color("fff6df")
        fill.border_color = Color("b89154")
        fill.set_border_width_all(1)
        fill.set_corner_radius_all(9)
        fill.shadow_color = Color(0.04,0.12,0.09,0.16)
        fill.shadow_size = 2
        fill.shadow_offset = Vector2(0,1)
        fill.content_margin_left = 8.0
        fill.content_margin_right = 8.0
        fill.content_margin_top = 5.0
        fill.content_margin_bottom = 5.0
        _card_theme.set_stylebox(&"panel",&"PremiumMineCard",fill)
    return _card_theme

static func apply_card(card: PanelContainer) -> void:
    card.theme = theme_for_cards()
    card.theme_type_variation = &"PremiumMineCard"
    card.add_theme_stylebox_override(&"panel",_card_theme.get_stylebox(&"panel",&"PremiumMineCard"))
    card.set_meta("ui03_owned_card",true)

static func item_slot(id: StringName, extent: int) -> Control:
    # Original approved square-slot and exact ITEM_ART resolver; numbers live
    # beside the slot, never painted into it. No new item or grade mapping.
    var slot := Control.new()
    slot.custom_minimum_size = Vector2(extent,extent)
    slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var frame := TextureRect.new()
    frame.texture = SKIN.texture("ui/square_slot")
    frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
    slot.add_child(frame)
    frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var icon := ITEM_ART.icon(id,maxi(12,extent-12))
    slot.add_child(icon)
    icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    icon.offset_left = 6
    icon.offset_top = 6
    icon.offset_right = -6
    icon.offset_bottom = -6
    return slot

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    clip_contents = true
    _caption_band = ColorRect.new()
    _caption_band.name = "FG05CaptionBand"
    _caption_band.color = Color("102b29")
    _caption_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_caption_band)
    _caption = Label.new()
    _caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    _caption.clip_text = true
    _caption.add_theme_color_override(&"font_color",Color("f1deb0"))
    _caption.add_theme_font_size_override(&"font_size",13)
    add_child(_caption)
    resized.connect(_layout_caption)
    visibility_changed.connect(_sync_processing)
    _layout_caption()
    set_process(false)

func _layout_caption() -> void:
    if _caption == null:
        return
    var area := _room_rect()
    var band_top: float = maxf(area.end.y,size.y-26.0)
    _caption_band.position = Vector2(0,band_top)
    _caption_band.size = Vector2(size.x,maxf(0.0,size.y-band_top))
    _caption.position = Vector2(4,band_top)
    _caption.size = Vector2(maxf(0.0,size.x-8),maxf(0.0,size.y-band_top))
    queue_redraw()

func _room_rect() -> Rect2:
    var width := maxf(0.0,minf(size.x,(size.y-28.0)*16.0/9.0))
    return Rect2(Vector2((size.x-width)*0.5,0),Vector2(width,width*9.0/16.0))

func sync_jobs(state: SimulationState, site: BuildingState) -> void:
    var key := str(site.id) if site != null else ""
    if key != _site_key:
        _elapsed = 0.0
        _frame = 0
        _site_key = key
    _active_ids.clear()
    _active_rows.clear()
    if state != null and site != null and site.building_type == BuildingSystem.TYPE_MINE and site.status == BuildingSystem.STATUS_ACTIVE:
        for raw in BuildingSystem.new().resource_timer_jobs(site):
            if raw is Dictionary and JOB_BINDING.live_job(state,site,raw):
                var id := str(raw.get("worker_id",""))
                if not _active_ids.has(id):
                    _active_ids.append(id)
                    var worker: DiscipleState=state.disciples.get(StringName(id))
                    _active_rows[id]={"worker_id":id,"name":worker.display_name if worker!=null else id,"job_id":str(raw.get("job_id","")),"resource_id":str(raw.get("resource_id","")),"amount":MOTION.amount_text(raw),"remaining":maxi(0,int(raw.get("finish_tick",state.tick))-state.tick),"progress":clampf(float(state.tick-int(raw.get("started_tick",state.tick)))/float(maxi(1,int(raw.get("finish_tick",state.tick))-int(raw.get("started_tick",state.tick)))),0.0,1.0)}
    _active_ids.sort()
    page=clampi(page,0,maxi(0,ceili(float(_active_ids.size())/float(FLOOR_POINTS.size()))-1))
    if focus_id not in _active_ids:
        focus_id=""
        room_zoom=1.0
    _work_texture = WORKER_ART.texture_for("01_khai_khoang","work") if not _active_ids.is_empty() else null
    if _work_texture != null and (_work_texture.get_width() < 1024 or _work_texture.get_height() < 512):
        _work_texture = null
    var shown := mini(FLOOR_POINTS.size(),_active_ids.size()) if _work_texture != null else 0
    if _caption != null:
        _caption.text = "%d mẻ thật · %d vị trí hiển thị" % [_active_ids.size(),shown] if shown > 0 else ("%d mẻ đang chạy · chưa có sprite" % _active_ids.size() if not _active_ids.is_empty() else "Chưa có mẻ khai thác đang chạy")
    _sync_processing()
    queue_redraw()

func bind_physical(site: BuildingState,bindings: Dictionary) -> void:
    physical_room=false
    physical_bindings.clear()
    if site!=null and site.building_type==BuildingSystem.TYPE_MINE and site.instance_index==1:
        if _physical_detail==null and FileAccess.file_exists(CI450_ROOT+"manifest.json") and FileAccess.file_exists(CI450_ROOT+"routes.json") and ResourceLoader.exists(CI450_DETAIL,"Texture2D"):
            if FileAccess.get_sha256(CI450_ROOT+"manifest.json")==CI450_MANIFEST and FileAccess.get_sha256(CI450_ROOT+"routes.json")==CI450_RECEIPT:
                if not FileAccess.file_exists(CI450_DETAIL) or FileAccess.get_sha256(CI450_DETAIL)==CI450_DETAIL_SHA:
                    var tex:=load(CI450_DETAIL) as Texture2D
                    if tex!=null and tex.get_size()==Vector2(2048,2048):
                        _physical_detail=tex
        physical_room=_physical_detail!=null
        if physical_room:
            for id in _active_ids:
                var binding: Dictionary=bindings.get(id,{})
                _active_rows[id]["hauling"]=bool(binding.get("mine_paid_haul",false)) and str(binding.get("job_id",""))==str(_active_rows[id]["job_id"])
                if bool(binding.get("mining_r61",false)) and str(binding.get("building_id",""))==_site_key and str(binding.get("job_id",""))==str(_active_rows[id]["job_id"]) and str(binding.get("ore_appearance",""))==str(_active_rows[id]["resource_id"]):
                    physical_bindings[id]=binding
            if _caption!=null:
                _caption.text="%d mẻ thật · %d vị trí khớp quặng"%[_active_ids.size(),physical_bindings.size()]
    queue_redraw()

func _physical_view(area: Rect2) -> Rect2:
    var factor:=minf(area.size.x/DETAIL_REGION.size.x,area.size.y/DETAIL_REGION.size.y)
    var extent:=DETAIL_REGION.size*factor
    return Rect2(area.get_center()-extent*0.5,extent)

func _physical_foot(id: String,area: Rect2) -> Vector2:
    var view:=_physical_view(area)
    var world: Vector2=physical_bindings[id]["world"]
    return view.position+((world-DETAIL_NATIVE_ORIGIN)*2.4-DETAIL_REGION.position)*(view.size.x/DETAIL_REGION.size.x)

func _sync_processing() -> void:
    set_process(is_visible_in_tree() and _work_texture != null and not _active_ids.is_empty())

func visible_ids() -> Array[String]:
    var result: Array[String]=[]
    var start:=page*FLOOR_POINTS.size()
    for i in range(start,mini(start+FLOOR_POINTS.size(),_active_ids.size())):
        result.append(_active_ids[i])
    return result

func select_view(index: int,selected: String,zoom_value: float) -> void:
    page=clampi(index,0,maxi(0,ceili(float(_active_ids.size())/float(FLOOR_POINTS.size()))-1))
    focus_id=selected if selected in visible_ids() and (not physical_room or physical_bindings.has(selected)) else ""
    room_zoom=clampf(zoom_value,1.0,2.4) if not focus_id.is_empty() else 1.0
    queue_redraw()

func evidence() -> Dictionary:
    return {"site_id":_site_key,"active_ids":_active_ids.duplicate(),"visible_ids":visible_ids(),"rows":_active_rows.duplicate(true),"frames":_frames.duplicate(),"zoom":room_zoom,"focus_id":focus_id,"page":page,"art_source":CI450_DETAIL if physical_room else SOURCE_PATH,"scope":"CI450 registered primary mine interior" if physical_room else "PA01 selected-site illustration; not physical MAP01 geometry","physical_room":physical_room,"physical_bound_ids":physical_bindings.keys()}

func _process(_delta: float) -> void:
    var next: Dictionary={}
    var now:=Time.get_ticks_msec()
    for id in visible_ids():
        if physical_room and not physical_bindings.has(id):
            continue
        next[id]=MOTION.frame_for_job(str(_active_rows[id]["job_id"]),now)
    _frame=int(next.get(_active_ids[0],0)) if not _active_ids.is_empty() else 0
    if next!=_frames:
        _frames=next
        queue_redraw()

func _draw() -> void:
    var art:=_physical_detail if physical_room else room_texture()
    var area:=_room_rect()
    if art==null or area.size.x<4.0:
        return
    var ids:=visible_ids()
    var focused:=ids.find(focus_id)
    if physical_room and not physical_bindings.has(focus_id):
        focused=-1
    var zoom_value:=room_zoom if focused>=0 else 1.0
    # Crop around the chosen real job's illustrative floor position. The
    # containing Control clips the zoom; no additional world or fake route.
    var focus:=area.get_center()
    if focused>=0:
        focus=(_physical_foot(focus_id,area) if physical_room else area.position+Vector2(FLOOR_POINTS[focused])*area.size)-Vector2(0,area.size.x*0.075)
    var shift:=area.get_center()-focus*zoom_value if zoom_value>1.0 else Vector2.ZERO
    draw_set_transform(shift,0.0,Vector2.ONE*zoom_value)
    if physical_room:
        draw_texture_rect_region(art,_physical_view(area),DETAIL_REGION)
    else:
        draw_texture_rect(art,area,false)
    if _work_texture!=null:
        for i in range(ids.size()):
            var id:=ids[i]
            if physical_room and not physical_bindings.has(id):
                continue
            var normalized_foot: Vector2=FLOOR_POINTS[i]
            var foot: Vector2=_physical_foot(id,area) if physical_room else area.position+normalized_foot*area.size
            var extent:=64.0*2.4*_physical_view(area).size.x/DETAIL_REGION.size.x if physical_room else area.size.x*0.125
            var current:=int(_frames.get(id,MOTION.frame_for_job(str(_active_rows[id]["job_id"]),Time.get_ticks_msec())))
            var pivot:=MOTION.PIVOT*(extent/MOTION.CELL)
            draw_set_transform(shift,0.0,Vector2.ONE*zoom_value)
            if physical_room and str(physical_bindings[id].get("facing",""))=="left":
                draw_set_transform(shift+Vector2(2.0*foot.x*zoom_value,0),0.0,Vector2(-zoom_value,zoom_value))
            var physical_draw:=false
            var work_art: Texture2D=_work_texture
            if physical_room:
                if physical_bindings[id].has("contact_world"):
                    var separated:=MINE_CONTACT.body_texture(_work_texture)
                    if separated!=null:
                        work_art=separated
                        physical_draw=true
                if not physical_draw:
                    work_art=MOTION.ore_work_texture(_work_texture,str(_active_rows[id]["resource_id"]))
            draw_texture_rect_region(work_art,Rect2(foot-pivot,Vector2.ONE*extent),MOTION.source_rect(current))
            draw_set_transform(shift,0.0,Vector2.ONE*zoom_value)
            if physical_draw:
                var delta:=Vector2(physical_bindings[id]["contact_world"])-Vector2(physical_bindings[id]["world"])
                var contact:=foot+delta*(extent/64.0)
                MINE_CONTACT.draw_tool(self,_work_texture,current,foot,extent,contact,str(physical_bindings[id]["facing"])=="left",str(_active_rows[id]["resource_id"]))
            if detailed:
                var font:=get_theme_default_font()
                var name:=str(_active_rows[id]["name"])
                var text_width:=minf(160.0,font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+12.0)
                var tag:=Rect2(foot+Vector2(-text_width*0.5,3),Vector2(text_width,19))
                draw_rect(tag,Color("102523e8"))
                draw_rect(tag,Color("c7ab6c"),false,0.7)
                draw_string(font,tag.position+Vector2(6,13),name,HORIZONTAL_ALIGNMENT_LEFT,text_width-12.0,12,Color("f2e8d0"))
    draw_set_transform(Vector2.ZERO)
    if physical_room:
        # Control clips its entire size, including the reserved caption
        # strip. Mask only the area outside the actual camera viewport.
        var panel_fill:=Color("0c2827")
        if area.position.x>0.0:
            draw_rect(Rect2(Vector2.ZERO,Vector2(area.position.x,size.y)),panel_fill)
        if area.end.x<size.x:
            draw_rect(Rect2(Vector2(area.end.x,0),Vector2(size.x-area.end.x,size.y)),panel_fill)
        if area.end.y<size.y:
            draw_rect(Rect2(Vector2(0,area.end.y),Vector2(size.x,size.y-area.end.y)),panel_fill)
    draw_rect(area,Color("c5a261"),false,1.0)
