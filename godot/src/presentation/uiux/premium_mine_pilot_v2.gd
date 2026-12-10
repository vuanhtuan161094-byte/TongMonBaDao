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
const WORK_MS := 140.0 # same existing AT13 mining work atlas
static var _card_theme: Theme
static var _room_texture: Texture2D
var _work_texture: Texture2D
var _active_ids: Array[String] = []
var _caption: Label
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
        fill.bg_color = Color("f6ebd2")
        fill.border_color = Color("a78b52")
        fill.set_border_width_all(1)
        fill.set_corner_radius_all(7)
        fill.shadow_color = Color(0.04,0.12,0.09,0.16)
        fill.shadow_size = 2
        fill.shadow_offset = Vector2(0,1)
        fill.content_margin_left = 6.0
        fill.content_margin_right = 6.0
        fill.content_margin_top = 3.0
        fill.content_margin_bottom = 3.0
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
    _caption.position = Vector2(2,area.end.y+4)
    _caption.size = Vector2(maxf(0.0,size.x-4),maxf(24.0,size.y-area.end.y-6))
    queue_redraw()

func _room_rect() -> Rect2:
    var width := maxf(0.0,minf(size.x,(size.y-35.0)*16.0/9.0))
    return Rect2(Vector2((size.x-width)*0.5,0),Vector2(width,width*9.0/16.0))

func sync_jobs(state: SimulationState, site: BuildingState) -> void:
    var key := str(site.id) if site != null else ""
    if key != _site_key:
        _elapsed = 0.0
        _frame = 0
        _site_key = key
    _active_ids.clear()
    if state != null and site != null and site.building_type == BuildingSystem.TYPE_MINE and site.status == BuildingSystem.STATUS_ACTIVE:
        for raw in BuildingSystem.new().resource_timer_jobs(site):
            if raw is Dictionary and JOB_BINDING.live_job(state,site,raw):
                var id := str(raw.get("worker_id",""))
                if not _active_ids.has(id):
                    _active_ids.append(id)
    _active_ids.sort()
    _work_texture = WORKER_ART.texture_for("01_khai_khoang","work") if not _active_ids.is_empty() else null
    if _work_texture != null and (_work_texture.get_width() < 1024 or _work_texture.get_height() < 512):
        _work_texture = null
    var shown := mini(FLOOR_POINTS.size(),_active_ids.size()) if _work_texture != null else 0
    if _caption != null:
        _caption.text = "%d mẻ đang chạy · minh họa %d vị trí" % [_active_ids.size(),shown] if shown > 0 else ("%d mẻ đang chạy · chưa có sprite" % _active_ids.size() if not _active_ids.is_empty() else "Chưa có mẻ khai thác đang chạy")
    _sync_processing()
    queue_redraw()

func _sync_processing() -> void:
    set_process(is_visible_in_tree() and _work_texture != null and not _active_ids.is_empty())

func _process(delta: float) -> void:
    if not QUALITY.effects_enabled or QUALITY.reduced_motion:
        if _frame != 0:
            _frame = 0
            queue_redraw()
        return
    _elapsed = fmod(_elapsed+delta*1000.0,WORK_MS*8.0)
    var next := int(floor(_elapsed/WORK_MS)) % 8
    if next != _frame:
        _frame = next
        queue_redraw()

func _draw() -> void:
    var art := room_texture()
    var area := _room_rect()
    if art == null or area.size.x < 4.0:
        return
    draw_texture_rect(art,area,false)
    draw_rect(area,Color("c5a261"),false,1.0)
    if _work_texture == null:
        return
    # Render only actual admitted, unblocked jobs; illustrative worksite
    # positions and profession sprite, not identity-specific physical NPCs.
    # All other worker IDs, portraits and jobs remain in the real list.
    for i in range(mini(FLOOR_POINTS.size(),_active_ids.size())):
        var normalized_foot: Vector2 = FLOOR_POINTS[i]
        var foot: Vector2 = area.position+normalized_foot*area.size
        var extent := area.size.x*0.125
        var current := (_frame+i*2)%8 if QUALITY.effects_enabled and not QUALITY.reduced_motion else 0
        var src := Rect2(Vector2(current%4,int(current/4))*SPRITE_CELL,Vector2.ONE*SPRITE_CELL)
        var pivot := Vector2(128.0,236.0)*(extent/SPRITE_CELL)
        draw_texture_rect_region(_work_texture,Rect2(foot-pivot,Vector2.ONE*extent),src)
