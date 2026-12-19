extends Control
## GS01 — presentation-only receipt observer. Never pays, claims, reserves or writes Save.
## Primary art: Imperial UI02 original raster material, item glyphs and gold wisp.
## Secondary foil: original independent editable SVG. No world pickup is invented.
const SKIN := preload("res://src/presentation/uiux/imperial_ui02_skin.gd")
const QUALITY := preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
const JADE := preload("res://art/uiux/imperial_ui02/ui/jade_panel.png")
const WISP := preload("res://art/uiux/imperial_ui02/vfx/gold_wisp.png")
const LOTUS := preload("res://art/uiux/imperial_ui02/ui/lotus_divider.png")
const SPARK := preload("res://art/uiux/imperial_ui02/layers/gold_spark.png")
const FOIL := preload("res://art/uiux/imperial_ui02/vfx/gs01_loot_foil.svg")
const MAX_ROWS := 3
const MAX_PENDING := 12
const ROW_HEIGHT := 54.0
const STAGGER := 0.12
const HOLD := 2.8
const GEAR_COLORS := [Color("c4cbb7"),Color("8bd1a6"),Color("91c7f2"),Color("c4a3f0"),Color("f1bb77"),Color("ffe5a5")]
var _encounter := ""
var _seen: Dictionary = {}
var _pending: Array[Dictionary] = []
var _rows: Array[Dictionary] = []
var _delay := 0.0
var _overflow := 0
var _material: AtlasTexture
var _skin_frame: AtlasTexture
var observed_receipts := 0
var revealed_rows := 0
var last_receipt := ""
var last_queued_receipts: Array[String] = []
var last_revealed_receipts: Array[String] = []
var queued_rows := 0

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    clip_contents = true
    z_index = 20
    _material = AtlasTexture.new()
    _material.atlas = JADE
    var extent := JADE.get_size()
    _material.region = Rect2(extent*Vector2(0.36,0.37),extent*Vector2(0.28,0.26))
    _material.filter_clip = true
    _skin_frame = AtlasTexture.new()
    _skin_frame.atlas = LOTUS
    var lotus_extent := LOTUS.get_size()
    # Crop the authored gold stem, not stretch the central lotus.
    _skin_frame.region = Rect2(lotus_extent*Vector2(0.04,0.42),lotus_extent*Vector2(0.29,0.18))
    _skin_frame.filter_clip = true
    visibility_changed.connect(_on_visibility)
    set_process(false)

func _on_visibility() -> void:
    if not is_visible_in_tree():
        reset_observation()

func reset_observation() -> void:
    _encounter = ""
    _seen.clear()
    _pending.clear()
    _rows.clear()
    _overflow = 0
    _delay = 0.0
    set_process(false)
    queue_redraw()

func observe(encounter: String, ledger: Dictionary, state: SimulationState) -> void:
    if not is_visible_in_tree() or encounter.is_empty() or state == null:
        reset_observation()
        return
    # Baseline existing receipts when opening/reloading/re-entering the map.
    # No replay of historical rewards, no new persistent state.
    if _encounter != encounter:
        reset_observation()
        _encounter = encounter
        for slot in ledger:
            var prior = ledger[slot]
            if prior is Dictionary:
                _seen[str(slot)] = int(prior.get("generation",-1))
        return
    var batch: Dictionary = {}
    for slot in ledger:
        var raw = ledger[slot]
        if not raw is Dictionary:
            continue
        var receipt: Dictionary = raw
        var generation := int(receipt.get("generation",-1))
        var key := str(slot)
        var kill_id := str(receipt.get("kill_id",""))
        if generation < 0 or kill_id.is_empty() or str(receipt.get("slot_id","")) != key:
            continue
        if generation <= int(_seen.get(key,-1)):
            continue
        _seen[key] = generation
        observed_receipts += 1
        last_receipt = kill_id
        var items: Dictionary = receipt.get("items",{})
        var personal: Dictionary = receipt.get("personal_items",{})
        for item in items:
            var count := maxi(0,int(items[item]))
            var personal_count := clampi(int(personal.get(str(item),0)),0,count)
            if count > personal_count:
                _aggregate(batch,str(item),count-personal_count,"Kho Tông Môn","",kill_id)
            if personal_count > 0:
                var actor_id := str(receipt.get("killer_actor_id",""))
                var actor: DiscipleState = state.disciples.get(StringName(actor_id))
                if actor != null:
                    _aggregate(batch,str(item),personal_count,actor.display_name,actor_id,kill_id)
                else:
                    _aggregate(batch,str(item),personal_count,"Tài sản cá nhân",actor_id,kill_id)
        # Earned gear ID is exact; do not use catalogue rows or generate item names.
        for item_id in receipt.get("equipment_ids",[]):
            var item: Dictionary = state.sect.equipment_items.get(str(item_id),{})
            if item.is_empty() or str(item.get("id","")) != str(item_id):
                continue
            var quality_id := str(item.get("quality",""))
            var rank := 0
            if quality_id.begins_with("r24_grade6_"):
                rank = clampi(quality_id.trim_prefix("r24_grade6_").to_int(),1,6)
            var name_text := str(item.get("name",""))
            if name_text.is_empty():
                continue
            var quality_name := EquipmentSystem.new().quality_name(StringName(quality_id))
            var entry := {"name":name_text,"qty":1,"destination":"Kho Tông Môn · "+quality_name,
                "rank":rank,"icon":SKIN.texture("resources/sword") if str(item.get("slot",""))=="weapon" else SKIN.texture("resources/cargo"),"receipts":[kill_id]}
            batch["gear:"+str(item_id)] = entry
    # Only observed rows in this refresh are merged by item AND actual owner.
    # Ledger is latest-per-slot, not chronological history: no fabricated order.
    for entry in batch.values():
        if _pending.size() >= MAX_PENDING:
            _overflow += 1
            continue
        _pending.append(entry)
        queued_rows += 1
        last_queued_receipts.assign(entry.get("receipts",[]))
    if not _pending.is_empty() or not _rows.is_empty():
        set_process(true)
        queue_redraw()

func _aggregate(batch: Dictionary, item: String, count: int, destination: String, owner: String, kill_id: String) -> void:
    if count <= 0:
        return
    var key := "material:"+item+":"+owner
    if batch.has(key):
        batch[key]["qty"] = int(batch[key]["qty"])+count
        if not batch[key]["receipts"].has(kill_id):
            batch[key]["receipts"].append(kill_id)
        return
    var icon: Texture2D = SKIN.item(StringName(item))
    if icon == null:
        # Honest generic category artwork, not a falsely mapped item portrait.
        icon = SKIN.texture("resources/cargo")
    batch[key] = {"name":ResourceRegistry.new().display_name(StringName(item)),
        "qty":count,"destination":destination,"rank":0,"icon":icon,"receipts":[kill_id]}

func _process(delta: float) -> void:
    if not is_visible_in_tree():
        reset_observation()
        return
    for row in _rows:
        row["age"] = float(row["age"])+delta
    for i in range(_rows.size()-1,-1,-1):
        if float(_rows[i]["age"]) >= HOLD:
            _rows.remove_at(i)
    _delay = maxf(0.0,_delay-delta)
    # During a burst preserve a readable minimum hold, then advance the
    # oldest visual row; never alter or discard the underlying reward receipt.
    if _delay <= 0.0 and not _pending.is_empty() and _rows.size() == MAX_ROWS:
        if float(_rows[0]["age"]) >= 1.20:
            _rows.pop_front()
    if _delay <= 0.0 and not _pending.is_empty() and _rows.size() < MAX_ROWS:
        var entry: Dictionary = _pending.pop_front()
        entry["age"] = 0.0
        entry["y"] = 24.0+float(_rows.size())*ROW_HEIGHT
        _rows.append(entry)
        revealed_rows += 1
        last_revealed_receipts.assign(entry.get("receipts",[]))
        _delay = STAGGER
    # Old rows settle vertically instead of jumping when a predecessor expires.
    var animate := QUALITY.effects_enabled and not QUALITY.reduced_motion
    for i in range(_rows.size()):
        var row: Dictionary = _rows[i]
        var target_y := 24.0+float(i)*ROW_HEIGHT
        row["y"] = lerpf(float(row.get("y",target_y)),target_y,1.0-exp(-delta*20.0)) if animate else target_y
    if _rows.is_empty() and _pending.is_empty():
        _overflow = 0
        set_process(false)
    queue_redraw()

func _paint(texture: Texture2D, rect: Rect2, alpha: float, tint: Color = Color.WHITE) -> void:
    if texture == null or alpha <= 0.0:
        return
    draw_texture_rect(texture,rect,false,Color(tint.r,tint.g,tint.b,clampf(alpha,0.0,1.0)))

func _draw() -> void:
    if _rows.is_empty() or _material == null:
        return
    var font := get_theme_default_font()
    var animated := QUALITY.effects_enabled and not QUALITY.reduced_motion
    var title := "CHIẾN LỢI PHẨM"
    if _overflow > 0:
        title += " · +%d mục khác" % _overflow
    draw_string(font,Vector2(6,16),title,HORIZONTAL_ALIGNMENT_LEFT,size.x-12.0,12,Color("e9cf9b"))
    for i in range(_rows.size()):
        var row: Dictionary = _rows[i]
        var age := float(row["age"])
        var rank := int(row["rank"])
        var rare := rank >= 3
        var color: Color = GEAR_COLORS[rank-1] if rank > 0 else Color("e9eddd")
        var enter := clampf(age/0.22,0.0,1.0)
        var fade := clampf((HOLD-age)/0.22,0.0,1.0)
        var opacity := minf(1.0,enter*3.0)*fade if animated else 1.0
        var x := 12.0*pow(1.0-enter,3.0) if animated else 0.0
        var y := float(row.get("y",24.0+float(i)*ROW_HEIGHT))
        var width := size.x-8.0
        var rect := Rect2(x,y,width,48)
        # Real painted material is the dominant plane; no dashboard card stack.
        _paint(_material,rect,opacity*0.97,Color(0.48,0.59,0.51))
        _paint(_skin_frame,Rect2(x+2,y+45,width-4,3),opacity*0.65)
        if rare:
            _paint(LOTUS,Rect2(x+width-42,y+1,39,13),opacity*0.92)
        var pulse := maxf(0.0,1.0-age/(0.65 if rare else 0.34)) if animated else 0.0
        _paint(WISP,Rect2(x-2,y-3,51,51),pulse*(0.62 if rare else 0.28))
        var scale := 1.0+(0.17 if rare else 0.10)*pulse
        var icon_size := 38.0*scale
        _paint(row["icon"] as Texture2D,Rect2(Vector2(x+24,y+24)-Vector2.ONE*icon_size/2.0,Vector2.ONE*icon_size),opacity)
        if animated and age > 0.06 and age < (0.60 if rare else 0.32):
            var t := clampf((age-0.06)/(0.54 if rare else 0.26),0.0,1.0)
            var sweep := sin(t*PI)
            _paint(FOIL,Rect2(x+14+t*(width-96),y+2,82,25),sweep*(0.77 if rare else 0.42))
            _paint(SPARK,Rect2(x+width-20,y+4,13,13),sweep*(0.92 if rare else 0.37))
        draw_string(font,Vector2(x+50,y+19),str(row["name"]),HORIZONTAL_ALIGNMENT_LEFT,width-99,14,Color(color.r,color.g,color.b,opacity))
        draw_string(font,Vector2(x+width-45,y+19),"×%d"%int(row["qty"]),HORIZONTAL_ALIGNMENT_RIGHT,40,13,Color(1,0.92,0.72,opacity))
        draw_string(font,Vector2(x+50,y+36),str(row["destination"]),HORIZONTAL_ALIGNMENT_LEFT,width-55,11,Color(0.77,0.83,0.77,opacity))
