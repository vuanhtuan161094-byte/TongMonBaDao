extends Panel
## KK01/02/04/05/06: interactive, same-scene selected-mine PA01 view.
## Real paid rows, authored occupation sprites and exact item icons. Local
## room stations are illustrative; MAP01 requires its own certified binding.
signal back_requested
signal map_requested(worker_id: String)
const PILOT = preload("res://src/presentation/uiux/premium_mine_pilot_v2.gd")
const ITEM = preload("res://src/presentation/uiux/sect_item_visual_v1.gd")
var canvas: Control
var cards: VBoxContainer
var header: Label
var detail: Label
var pages: Label
var map_button: Button
var prev_button: Button
var next_button: Button
var zoom_button: Button
var picked: String=""
var page:=0
var zoom:=1.0
var signature: String=""
var map_ids: Dictionary={}
var site_id: String=""
var row_controls: Dictionary={}

func _style(fill: Color,border: Color,radius: int=8) -> StyleBoxFlat:
    var s:=StyleBoxFlat.new()
    s.bg_color=fill
    s.border_color=border
    s.set_border_width_all(1)
    s.set_corner_radius_all(radius)
    return s

func _label(text_value: String,at: Vector2,extent: Vector2,font_size: int=16) -> Label:
    var node:=Label.new()
    node.text=text_value
    node.position=at
    node.size=extent
    node.add_theme_font_size_override("font_size",font_size)
    node.add_theme_color_override("font_color",Color("f2e8d0"))
    node.clip_text=true
    node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(node)
    return node

func _button(node_name: String,text_value: String,at: Vector2,extent: Vector2,action: Callable) -> Button:
    var node:=Button.new()
    node.name=node_name
    node.text=text_value
    node.position=at
    node.size=extent
    node.add_theme_font_size_override("font_size",16)
    node.add_theme_color_override("font_color",Color("f2e8d0"))
    node.add_theme_stylebox_override("normal",_style(Color("24483e"),Color("b59a63")))
    node.add_theme_stylebox_override("hover",_style(Color("395f4b"),Color("e8c47b")))
    node.pressed.connect(action)
    add_child(node)
    return node

func _ready() -> void:
    name="MiningLivingRoom"
    mouse_filter=Control.MOUSE_FILTER_STOP
    clip_contents=true
    z_index=120
    add_theme_stylebox_override("panel",_style(Color("0c2827"),Color("bf9f60"),0))
    header=_label("KHAI KHOÁNG",Vector2(28,14),Vector2(940,44),30)
    _button("MiningRoomBack","Về quản lý",Vector2(1054,18),Vector2(198,42),func()->void: back_requested.emit())
    _label("HẦM MỎ  •  MẺ KHAI THÁC ĐANG HOẠT ĐỘNG",Vector2(30,72),Vector2(818,28),17)
    _label("ĐỆ TỬ & QUẶNG",Vector2(882,72),Vector2(370,28),18)
    var clip:=Control.new()
    clip.name="MiningRoomClip"
    clip.position=Vector2(28,108)
    clip.size=Vector2(834,510)
    clip.clip_contents=true
    clip.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(clip)
    canvas=PILOT.new()
    canvas.name="MiningRoomCanvas"
    canvas.set("detailed",true)
    clip.add_child(canvas)
    canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    cards=VBoxContainer.new()
    cards.position=Vector2(880,110)
    cards.size=Vector2(372,482)
    cards.add_theme_constant_override("separation",7)
    add_child(cards)
    prev_button=_button("MiningRoomPrevious","Trước",Vector2(880,602),Vector2(104,38),_change_page.bind(-1))
    next_button=_button("MiningRoomNext","Sau",Vector2(1148,602),Vector2(104,38),_change_page.bind(1))
    pages=_label("",Vector2(992,602),Vector2(148,38),15)
    pages.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    pages.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    zoom_button=_button("MiningRoomZoom","Cận 240%",Vector2(28,635),Vector2(158,44),_toggle_zoom)
    map_button=_button("MiningRoomMap","Tới thợ trên MAP01",Vector2(198,635),Vector2(224,44),_map)
    detail=_label("",Vector2(434,630),Vector2(426,64),15)
    detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func sync_site(state: SimulationState,site: BuildingState,bindings: Dictionary) -> void:
    if canvas==null:
        return
    var key:=str(site.id) if site!=null else ""
    if key!=site_id:
        site_id=key
        page=0
        picked=""
        zoom=1.0
    canvas.call("sync_jobs",state,site)
    canvas.call("bind_physical",site,bindings)
    var evidence: Dictionary=canvas.call("evidence")
    var rows: Dictionary=evidence["rows"]
    var ids: Array=evidence["active_ids"]
    map_ids.clear()
    for id in ids:
        var bound: Dictionary=bindings.get(str(id),{})
        if str(bound.get("building_id",""))==site_id and str(bound.get("job_id",""))==str(rows[id]["job_id"]) and str(bound.get("profession",""))=="mining":
            map_ids[str(id)]=true
    page=clampi(page,0,maxi(0,ceili(float(ids.size())/5.0)-1))
    if picked not in ids:
        picked=str(ids[page*5]) if not ids.is_empty() else ""
        zoom=1.0
    if not picked.is_empty():
        page=floori(float(ids.find(picked))/5.0)
    header.text="KHAI KHOÁNG  ·  Lv%d  ·  %d mẻ thật"%[site.level if site!=null else 0,ids.size()]
    var structure: Array=[]
    for id in ids:
        var row: Dictionary=rows[id]
        structure.append([id,row["job_id"],row["resource_id"],row["amount"]])
    var next_signature:=JSON.stringify([structure,map_ids,page,picked,zoom])
    if next_signature!=signature:
        signature=next_signature
        _rebuild()
    _refresh_rows(rows)

func _rebuild() -> void:
    var proof: Dictionary=canvas.call("evidence")
    var ids: Array=proof["active_ids"]
    var rows: Dictionary=proof["rows"]
    canvas.call("select_view",page,picked,zoom)
    row_controls.clear()
    for child in cards.get_children():
        cards.remove_child(child)
        child.queue_free()
    for i in range(page*5,mini(page*5+5,ids.size())):
        var id:=str(ids[i])
        var row: Dictionary=rows[id]
        var button:=Button.new()
        button.name="MiningRoomWorker_"+id
        button.custom_minimum_size=Vector2(0,86)
        button.alignment=HORIZONTAL_ALIGNMENT_LEFT
        button.text=""
        button.tooltip_text=str(row["job_id"])
        button.add_theme_stylebox_override("normal",_style(Color("385947") if id==picked else Color("173d37"),Color("e6c681") if id==picked else Color("816d48")))
        button.add_theme_stylebox_override("hover",_style(Color("395f4b"),Color("e6c681")))
        button.pressed.connect(_pick.bind(id))
        cards.add_child(button)
        var icon:=ITEM.icon(StringName(row["resource_id"]),44)
        icon.position=Vector2(12,20)
        icon.size=Vector2(44,44)
        icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
        button.add_child(icon)
        var label:=Label.new()
        label.position=Vector2(68,7)
        label.size=Vector2(290,48)
        label.clip_text=true
        label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
        label.mouse_filter=Control.MOUSE_FILTER_IGNORE
        label.add_theme_font_size_override("font_size",16)
        label.add_theme_color_override("font_color",Color("f2e8d0"))
        var activity: String="Đang về Kho" if bool(row.get("hauling",false)) else "còn %d phút"%int(row["remaining"])
        label.text="%s\n%s ×%s  ·  %s"%[str(row["name"]),ResourceRegistry.new().display_name(StringName(row["resource_id"])),str(row["amount"]),activity]
        button.add_child(label)
        var progress:=ProgressBar.new()
        progress.position=Vector2(68,55)
        progress.size=Vector2(288,12)
        progress.max_value=1.0
        progress.value=float(row["progress"])
        progress.show_percentage=false
        progress.mouse_filter=Control.MOUSE_FILTER_IGNORE
        progress.add_theme_stylebox_override("background",_style(Color("102927"),Color("52624b"),3))
        progress.add_theme_stylebox_override("fill",_style(Color("c6a463"),Color("c6a463"),3))
        button.add_child(progress)
        row_controls[id]={"button":button,"label":label,"progress":progress}
    _refresh_rows(rows)
    var page_count:=maxi(1,ceili(float(ids.size())/5.0))
    pages.text="%d / %d"%[page+1,page_count]
    prev_button.disabled=page==0
    next_button.disabled=page+1>=page_count
    zoom_button.disabled=picked.is_empty() or (bool(proof.get("physical_room",false)) and picked not in proof.get("physical_bound_ids",[]))
    zoom_button.text="Toàn cảnh" if zoom>1.0 else "Cận 240%"
    map_button.disabled=not map_ids.has(picked)
    map_button.tooltip_text="Vị trí nguồn MAP01 đã được xác minh." if not map_button.disabled else "Chưa có vị trí MAP01 được chứng nhận cho mẻ này."
    detail.text="Chọn thợ để xem cận. Mẻ chưa hoàn tất không nhập kho." if not picked.is_empty() else "Chưa có mẻ khai thác thật."

func _refresh_rows(rows: Dictionary) -> void:
    for id in row_controls:
        if not rows.has(id):
            continue
        var row: Dictionary=rows[id]
        var refs: Dictionary=row_controls[id]
        var button: Button=refs["button"]
        var label: Label=refs["label"]
        var progress: ProgressBar=refs["progress"]
        var activity: String="Đang về Kho" if bool(row.get("hauling",false)) else "còn %d phút"%int(row["remaining"])
        label.text="%s\n%s ×%s  ·  %s"%[str(row["name"]),ResourceRegistry.new().display_name(StringName(row["resource_id"])),str(row["amount"]),activity]
        button.tooltip_text=label.text+"\n"+str(row["job_id"])
        progress.value=float(row["progress"])

func _pick(id: String) -> void:
    picked=id
    _rebuild()

func _change_page(delta: int) -> void:
    var ids: Array=canvas.call("evidence")["active_ids"]
    page=clampi(page+delta,0,maxi(0,ceili(float(ids.size())/5.0)-1))
    picked=str(ids[page*5]) if not ids.is_empty() else ""
    zoom=1.0
    _rebuild()

func _toggle_zoom() -> void:
    if picked.is_empty():
        return
    zoom=1.0 if zoom>1.0 else 2.4
    _rebuild()

func _map() -> void:
    if map_ids.has(picked):
        map_requested.emit(picked)
