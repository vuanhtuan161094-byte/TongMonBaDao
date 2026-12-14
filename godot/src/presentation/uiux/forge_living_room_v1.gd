extends Panel
## Living Forge B1: read-only job inspector in the existing OneGame facility.
## The source workshop artwork is a labeled illustration. Job cards show
## actual actors/transactions; they are NOT new floor sockets or routes.
signal back_requested
signal map_requested(worker_id: String)

const BIND=preload("res://src/presentation/p3/at13_job_binding.gd")
const WORKER=preload("res://src/presentation/p3/at13_worker_visual.gd")
const ITEM=preload("res://src/presentation/uiux/sect_item_visual_v1.gd")
const SKIN=preload("res://src/presentation/uiux/imperial_ui02_skin.gd")
const ART_PATH="res://art/uiux/premium/forge_scene.webp"
const PHYSICAL_CANVAS=preload("res://src/presentation/uiux/forge_physical_canvas_b2.gd")
var physical_canvas: Control
var art_caption: Label
const KIND_NAMES={"research":"Nghiên cứu bản vẽ","learn":"Học bản vẽ","rare_learn":"Học bản vẽ hiếm","v3_refine_material":"Tinh luyện vật liệu","v3_field_tool":"Chế công cụ","craft":"Rèn trang bị","enhance":"Cường hóa","enhance_crystal":"Luyện Huyền Tinh","enhance_ward":"Chế Hộ Luyện Phù","promote":"Tấn phẩm","ascend":"Thăng cấp","transfer":"Chuyển cường hóa","reroll":"Tẩy luyện","refine":"Tinh chỉnh","inscribe":"Khắc phù"}

var header: Label
var cards: VBoxContainer
var visible_rows: Array[Dictionary]=[]
var animated: Array[Dictionary]=[]
var signature: String=""
var row_controls: Dictionary={}
var preview_frame: int=0
var elapsed: float=0.0

static func input_text(job: Dictionary) -> String:
    var exact: Dictionary=job.get("inputs_v3",{})
    var source: Dictionary=exact if not exact.is_empty() else job.get("inputs",{})
    var keys: Array=source.keys()
    keys.sort()
    var parts: PackedStringArray=[]
    for key in keys:
        parts.append(ResourceRegistry.new().display_name(StringName(key))+" ×"+str(source[key]))
    return "Vật tư đã giữ"+(" (V3)" if not exact.is_empty() else "")+": "+(", ".join(parts) if not parts.is_empty() else "—")

static func rows_for(state: SimulationState,site: BuildingState) -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    if state==null or site==null or site.building_type!=BuildingSystem.TYPE_R24_FORGE or site.status!=BuildingSystem.STATUS_ACTIVE:
        return result
    for raw in site.production_state.get("jobs",[]):
        if not raw is Dictionary:
            continue
        var job: Dictionary=raw
        var kind: String=str(job.get("kind",""))
        var activity: String=BIND.forge_activity(kind)
        var id: String=str(job.get("job_id",""))
        if activity.is_empty() or id.is_empty() or site.production_state.get("settled_jobs",{}).has(id) or state.sect.economy_a_receipts.has("wage:"+id):
            continue
        var worker_id: String=str(job.get("worker_id",""))
        var worker: DiscipleState=state.disciples.get(StringName(worker_id))
        var active: bool=BIND.live_job(state,site,job)
        var template_id: String=str(job.get("template_id",""))
        var template: Dictionary=R24EarnedGear.definition(template_id)
        var material: bool=kind in ["v3_refine_material","v3_field_tool"]
        var product: String=ResourceRegistry.new().display_name(StringName(template_id)) if material else str(template.get("name",template_id))
        if int(job.get("v3_grade",0))>0:
            product+=" · Q%d"%int(job["v3_grade"])
        if material and int(job.get("v3_output_units",0))>0:
            product+=" · ×%d"%int(job["v3_output_units"])
        var status: String="Còn %d phút"%maxi(0,int(job.get("finish_tick",state.tick))-state.tick)
        if not str(job.get("blocked_reason","")).is_empty():
            status="Tạm dừng"
        elif not active:
            status="Chờ quyết toán" if int(job.get("finish_tick",state.tick))<=state.tick else "Chờ thợ"
        var total: int=int(job.get("work_total_ticks",0))
        var done: int=int(job.get("work_done_ticks",0))
        var progress: float=clampf(float(done)/float(total),0.0,1.0) if total>0 else clampf(float(state.tick-int(job.get("started_tick",state.tick)))/float(maxi(1,int(job.get("finish_tick",state.tick))-int(job.get("started_tick",state.tick)))),0.0,1.0)
        result.append({"job_id":id,"building_id":str(site.id),"worker_id":worker_id,"worker_name":worker.display_name if worker!=null else worker_id,"kind":kind,"activity":activity,"operation":str(KIND_NAMES.get(kind,kind)),"template_id":template_id,"product":product,"material":material,"inputs":input_text(job),"status":status,"blocked_reason":str(job.get("blocked_reason","")),"active":active,"progress":progress,"labor_seconds":int(job.get("labor_contract",{}).get("seconds",0))})
    return result

func _style(fill: Color,border: Color) -> StyleBoxFlat:
    var s:=StyleBoxFlat.new()
    s.bg_color=fill
    s.border_color=border
    s.set_border_width_all(1)
    s.set_corner_radius_all(8)
    s.content_margin_left=8
    s.content_margin_right=8
    s.content_margin_top=6
    s.content_margin_bottom=6
    return s

func _label(parent: Node,value: String,font_size: int,color: Color) -> Label:
    var node:=Label.new()
    node.text=value
    node.add_theme_font_size_override("font_size",font_size)
    node.add_theme_color_override("font_color",color)
    node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    parent.add_child(node)
    return node

func _at(node: Control,pos: Vector2,extent: Vector2) -> void:
    node.position=pos
    node.size=extent

func _ready() -> void:
    name="ForgeLivingRoom"
    clip_contents=true
    z_index=120
    mouse_filter=Control.MOUSE_FILTER_STOP
    add_theme_stylebox_override("panel",_style(Color("0c2827"),Color("c49e58")))
    header=_label(self,"LUYỆN KHÍ ĐIỆN",28,Color("f5e8c6"))
    _at(header,Vector2(28,14),Vector2(950,48))
    var back:=Button.new()
    back.name="ForgeRoomBack"
    back.text="Về quản lý"
    add_child(back)
    _at(back,Vector2(1054,18),Vector2(198,42))
    SKIN.skin_navigation(back,true)
    back.pressed.connect(func()->void:back_requested.emit())
    var artwork:=TextureRect.new()
    artwork.name="ForgeRoomIllustration"
    artwork.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    artwork.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    artwork.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if ResourceLoader.exists(ART_PATH,"Texture2D"):
        artwork.texture=load(ART_PATH) as Texture2D
    add_child(artwork)
    _at(artwork,Vector2(24,84),Vector2(834,532))
    physical_canvas=PHYSICAL_CANVAS.new()
    physical_canvas.name="ForgePhysicalCanvas"
    physical_canvas.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(physical_canvas)
    _at(physical_canvas,Vector2(24,84),Vector2(834,532))
    physical_canvas.hide()
    art_caption=_label(self,"Không gian xưởng minh họa · vị trí vật lý đang kiểm chứng",14,Color("d7c5a0"))
    _at(art_caption,Vector2(28,626),Vector2(824,44))
    var title: Label=_label(self,"ĐỆ TỬ & ĐƠN",18,Color("f5e8c6"))
    _at(title,Vector2(882,76),Vector2(370,32))
    var scroll:=ScrollContainer.new()
    scroll.name="ForgeOrdersScroll"
    scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
    add_child(scroll)
    _at(scroll,Vector2(878,114),Vector2(376,552))
    cards=VBoxContainer.new()
    cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    cards.add_theme_constant_override("separation",8)
    scroll.add_child(cards)
    set_process(false)

func _request_map(id: String) -> void:
    map_requested.emit(id)

func sync_site(state: SimulationState,site: BuildingState,bindings: Dictionary,physical: Dictionary={}) -> void:
    if cards==null:
        return
    var rows: Array[Dictionary]=rows_for(state,site)
    var active_count: int=0
    for row in rows:
        if bool(row["active"]):
            active_count+=1
        var binding: Dictionary=bindings.get(str(row["worker_id"]),{})
        row["map_available"]=bool(row["active"]) and str(binding.get("job_id",""))==str(row["job_id"]) and str(binding.get("building_id",""))==str(row["building_id"]) and binding.has("world")
    physical_canvas.call("configure",physical,bindings,rows)
    var image: TextureRect=get_node("ForgeRoomIllustration") as TextureRect
    image.visible=not physical_canvas.visible
    art_caption.text="Trạm làm việc · chọn đệ tử để theo dõi trên bản đồ" if physical_canvas.visible else "Minh họa xưởng · chưa có nội thất vật lý"
    header.text="LUYỆN KHÍ ĐIỆN  ·  Lv%d  ·  %d đang làm / %d đơn"%[site.level if site!=null else 0,active_count,rows.size()]
    var shape: Array=[]
    for row in rows:
        shape.append([row["job_id"],row["worker_id"],row["activity"],row["active"],row["product"],row["operation"]])
    var next_signature: String=JSON.stringify(shape)
    visible_rows=rows
    if next_signature==signature:
        for row in rows:
            _refresh_card(row)
        set_process(not animated.is_empty() or (physical_canvas.visible and active_count>0))
        return
    signature=next_signature
    row_controls.clear()
    animated.clear()
    for child in cards.get_children():
        cards.remove_child(child)
        child.queue_free()
    if rows.is_empty():
        _label(cards,"Chưa có đơn hàng đang thực hiện. Chọn nghiệp vụ trong quản lý.",17,Color("f5e8c6"))
    for row in rows:
        var panel:=PanelContainer.new()
        panel.name="ForgeOrder_"+str(row["job_id"]).replace(":","_")
        panel.add_theme_stylebox_override("panel",_style(Color("f2e5c7"),Color("ac8b51")))
        panel.tooltip_text=str(row["inputs"])+"\n"+str(row["blocked_reason"])+"\n"+str(row["job_id"])
        cards.add_child(panel)
        var line:=HBoxContainer.new()
        line.add_theme_constant_override("separation",8)
        panel.add_child(line)
        var preview:=TextureRect.new()
        preview.name="ForgeWorkerPreview"
        preview.custom_minimum_size=Vector2(64,64)
        preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
        preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
        var working: bool=bool(row["active"]) and str(row["activity"])!="study"
        # Cards retain the original portrait preview and actual product details;
        # the physical room/map are the only station-specific motion surfaces.
        var atlas:=AtlasTexture.new()
        atlas.atlas=WORKER.texture_for("05_luyen_khi","work" if working else "idle")
        atlas.region=Rect2(Vector2.ZERO,Vector2(256,256))
        if atlas.atlas!=null:
            preview.texture=atlas
            if working:
                animated.append({"atlas":atlas,"offset":posmod(hash(str(row["job_id"])),8)})
        line.add_child(preview)
        var content:=VBoxContainer.new()
        content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        line.add_child(content)
        var operation:=HBoxContainer.new()
        content.add_child(operation)
        var item_icon := TextureRect.new()
        var painted: Texture2D = SKIN.item(StringName(row["template_id"]))
        var fallback: String="resources/cargo" if bool(row["material"]) else ("resources/manual" if str(row["activity"])=="study" else "resources/sword")
        item_icon.texture = painted if painted!=null else SKIN.texture(fallback)
        item_icon.custom_minimum_size = Vector2(30,30)
        item_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        item_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        item_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
        operation.add_child(item_icon)
        var operation_text: Label=_label(operation,str(row["operation"]),16,Color("23443a"))
        operation_text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        var product: Label=_label(content,str(row["product"]),14,Color("795722"))
        product.tooltip_text=product.text
        var status_label: Label=_label(content,str(row["worker_name"])+" · "+str(row["status"]),13,Color("23443a"))
        var progress:=ProgressBar.new()
        progress.max_value=100
        progress.value=float(row["progress"])*100.0
        progress.show_percentage=false
        progress.custom_minimum_size.y=8
        SKIN.skin_progress(progress)
        content.add_child(progress)
        var details: Label=_label(content,"Vật tư ⓘ",12,Color("645638"))
        details.tooltip_text=str(row["inputs"])
        details.mouse_filter=Control.MOUSE_FILTER_PASS
        var map_button:=Button.new()
        map_button.name="ForgeMap_"+str(row["worker_id"])
        map_button.text="Theo dõi ›"
        map_button.icon=SKIN.glyph("map")
        map_button.expand_icon=true
        map_button.add_theme_constant_override("icon_max_width",24)
        map_button.tooltip_text="Theo dõi đúng đệ tử đang làm đơn "+str(row["job_id"])
        map_button.disabled=not bool(row["map_available"])
        map_button.pressed.connect(_request_map.bind(str(row["worker_id"])))
        SKIN.skin_navigation(map_button,false)
        content.add_child(map_button)
        row_controls[str(row["job_id"])]={"panel":panel,"status":status_label,"progress":progress,"details":details,"map":map_button}
        _refresh_card(row)
    # Study also animates in the physical room, without using a smithing atlas.
    set_process(not animated.is_empty() or (physical_canvas.visible and active_count>0))

func _refresh_card(row: Dictionary) -> void:
    var refs: Dictionary=row_controls.get(str(row["job_id"]),{})
    if refs.is_empty():
        return
    var panel: PanelContainer=refs["panel"]
    var status_label: Label=refs["status"]
    var progress: ProgressBar=refs["progress"]
    var details: Label=refs["details"]
    var map_button: Button=refs["map"]
    status_label.text=str(row["worker_name"])+" · "+str(row["status"])
    status_label.add_theme_color_override("font_color",Color("a33d32") if not str(row["blocked_reason"]).is_empty() else Color("23443a"))
    progress.value=float(row["progress"])*100.0
    progress.tooltip_text="%d%% · %s"%[roundi(progress.value),str(row["status"])]
    panel.tooltip_text=str(row["inputs"])+"\n"+str(row["blocked_reason"])+"\n"+str(row["job_id"])
    details.tooltip_text=str(row["inputs"])
    map_button.disabled=not bool(row["map_available"])

func _process(delta: float) -> void:
    if not is_visible_in_tree() or (animated.is_empty() and (physical_canvas==null or not physical_canvas.visible)):
        return
    elapsed+=delta
    if elapsed<0.14:
        return
    elapsed=fmod(elapsed,0.14)
    preview_frame=(preview_frame+1)%8
    if physical_canvas!=null:
        physical_canvas.call("set_frame",preview_frame)
    for row in animated:
        var atlas: AtlasTexture=row["atlas"]
        var frame: int=(preview_frame+int(row["offset"]))%8
        atlas.region=Rect2(Vector2(float(frame%4)*256.0,float(floori(float(frame)/4.0))*256.0),Vector2(256,256))

func evidence() -> Dictionary:
    return {"rows":visible_rows.duplicate(true),"animated_count":animated.size(),"preview_frame":preview_frame,"physical_interior":physical_canvas!=null and physical_canvas.visible,"physical_actor_count":physical_canvas.get("people").size() if physical_canvas!=null and physical_canvas.visible else 0,"art":"exact B2 source" if physical_canvas!=null and physical_canvas.visible else "existing illustrative forge_scene"}
