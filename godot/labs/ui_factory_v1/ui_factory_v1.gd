extends Control
## Native authoring view only. Uses the exact runtime component factory and MC01.
const CJ = preload("res://src/presentation/uiux/celestial_jade_living_v2.gd")
const FRAME = preload("res://scenes/uiux/r5_mc01_window_frame.tscn")
const FRAME_PROFILE = preload("res://src/presentation/uiux/profiles/r5_mc01_frame.tres")
const KINDS := ["frame","title","tabs","action","card","slot","progress"]
const NAMES := {"frame":"Khung R5","title":"Tiêu đề","tabs":"Tab điều hướng","action":"Nút hành động","card":"Thẻ thông tin","slot":"Ô vật phẩm","progress":"Tiến trình"}
var profile: Resource
var edited_frame: Resource
var body: Font
var strong: Font
var display_face: Font
var canvas: Control
var layers: Array = []
var selected := "frame"
var slices := [220,171,220,167]
var history: Array = []
var future: Array = []
var snapshot_a: Dictionary = {}
var snapshot_b: Dictionary = {}
var tab_selected := 0
var tree: Tree
var fields: Dictionary = {}
var status: Label
var title_edit: LineEdit
var visible_edit: CheckBox
var count_edit: SpinBox
var import_dialog: AcceptDialog
var paste: TextEdit
var sync := false
var bridge_callback: JavaScriptObject
var current_nodes: Dictionary = {}
var edit_ms := 0.0
var edit_count := 0
var frame_slice_key := ""

func _ready() -> void:
    profile = CJ.review_profile("celestial")
    edited_frame = FRAME_PROFILE.duplicate(true)
    var master: Dictionary = FRAME_PROFILE.get("modules")
    edited_frame.set("modules",master.duplicate(true))
    body = ResourceLoader.load(profile.call("font_path","body"),"Font") as Font
    strong = ResourceLoader.load(profile.call("font_path","strong"),"Font") as Font
    display_face = ResourceLoader.load(profile.call("font_path","display"),"Font") as Font
    if body == null or strong == null or display_face == null:
        push_error("UI_FACTORY approved font missing")
        return
    theme = Theme.new()
    theme.default_font = body
    theme.default_font_size = 14
    _chrome()
    layers = [_layer("frame"),_layer("title"),_layer("tabs"),_layer("action")]
    snapshot_a = _state()
    snapshot_b = _state()
    _draw_preview()
    _refresh()
    if OS.has_feature("web"):
        bridge_callback = JavaScriptBridge.create_callback(_bridge)
        var browser := JavaScriptBridge.get_interface("window")
        browser.TMBFactory = bridge_callback
        _publish()
    print("UI_FACTORY_V1_READY approved_fonts=true")

func _layer(kind: String) -> Dictionary:
    var r: Array = {"frame":[200,54,910,561],"title":[335,80,460,44],"tabs":[250,137,810,45],"action":[830,523,220,48],"card":[254,217,470,96],"slot":[760,219,88,88],"progress":[255,420,480,22]}[kind]
    return {"id":kind,"kind":kind,"x":r[0],"y":r[1],"w":r[2],"h":r[3],"alpha":1.0,"visible":true,"text":"Luyện Đan" if kind=="title" else ("Luyện đan" if kind=="action" else "Thông tin"),"count":3}

func _state() -> Dictionary:
    return {"schema":1,"layers":layers.duplicate(true),"slices":slices.duplicate(),"selected":selected,"tab_selected":tab_selected}

func _validate(raw: Variant) -> bool:
    if not raw is Dictionary or int(raw.get("schema",0))!=1 or not raw.get("layers") is Array or not raw.get("slices") is Array:
        return false
    if raw["layers"].size()>KINDS.size() or raw["slices"].size()!=4:
        return false
    var seen := {}
    for row in raw["layers"]:
        if not row is Dictionary or not KINDS.has(row.get("kind","")) or row.get("id")!=row.get("kind") or seen.has(row["id"]):
            return false
        seen[row["id"]]=true
        for key in ["x","y","w","h","alpha","count"]:
            if not row.get(key) is float and not row.get(key) is int:
                return false
            if not is_finite(float(row[key])):
                return false
        if float(row["x"])<0 or float(row["y"])<0 or float(row["x"])+float(row["w"])>1280 or float(row["y"])+float(row["h"])>720 or float(row["w"])<24 or float(row["h"])<20 or float(row["alpha"])<0 or float(row["alpha"])>1 or int(row["count"])<1 or int(row["count"])>7:
            return false
        if not row.get("text") is String or str(row["text"]).length()>80 or not row.get("visible") is bool:
            return false
        if row["kind"]=="frame" and (float(row["w"])<440 or float(row["h"])<338 or float(row["x"])<25 or float(row["x"])+float(row["w"])+28>1280 or float(row["y"])+float(row["h"])+6>720):
            return false
    for n in raw["slices"]:
        if (not n is float and not n is int) or float(n)<0 or float(n)>250:
            return false
    return float(raw["slices"][0])+float(raw["slices"][2])<=440 and float(raw["slices"][1])+float(raw["slices"][3])<=338

func _apply_state(raw: Dictionary) -> void:
    layers = raw["layers"].duplicate(true)
    slices = raw["slices"].duplicate()
    selected = str(raw.get("selected","frame"))
    tab_selected = int(raw.get("tab_selected",0))
    if _row().is_empty():
        selected = str(layers[0]["id"]) if not layers.is_empty() else ""
    _draw_preview()
    _refresh()

func _push() -> void:
    history.append(_state())
    if history.size()>60:
        history.pop_front()
    future.clear()

func _undo() -> void:
    if history.is_empty():
        return
    future.append(_state())
    _apply_state(history.pop_back())
    _message("Đã hoàn tác")

func _redo() -> void:
    if future.is_empty():
        return
    history.append(_state())
    _apply_state(future.pop_back())
    _message("Đã làm lại")

func _row() -> Dictionary:
    for row: Dictionary in layers:
        if row["id"]==selected:
            return row
    return {}

func _place(node: Control, parent: Node, rect: Rect2) -> void:
    parent.add_child(node)
    node.position=rect.position
    node.size=rect.size

func _label(parent: Node, value: String, rect: Rect2, px: int=14, color: Color=Color("cedbd4")) -> Label:
    var label := Label.new()
    label.text=value
    label.add_theme_font_size_override("font_size",px)
    label.add_theme_color_override("font_color",color)
    _place(label,parent,rect)
    return label

func _button(parent: Node, value: String, rect: Rect2, action: Callable) -> Button:
    var b := Button.new()
    b.text=value
    b.pressed.connect(action)
    _place(b,parent,rect)
    return b

func _surface(parent: Node, rect: Rect2, fill: Color, edge: Color) -> Panel:
    var p := Panel.new()
    p.add_theme_stylebox_override("panel",CJ.flat(fill,edge,6))
    p.mouse_filter=Control.MOUSE_FILTER_IGNORE
    _place(p,parent,rect)
    return p

func _chrome() -> void:
    _surface(self,Rect2(0,0,1280,720),Color("101c20"),Color("101c20"))
    _surface(self,Rect2(12,10,1256,48),Color("223437"),Color("58716d"))
    _label(self,"THIÊN CÔNG CÁC",Rect2(24,13,230,26),21,Color("e5d5a8"))
    _label(self,"TMB  /  UI FACTORY V1",Rect2(24,38,238,16),11)
    _button(self,"Hoàn tác",Rect2(274,19,80,30),_undo)
    _button(self,"Làm lại",Rect2(359,19,78,30),_redo)
    _button(self,"Lưu A",Rect2(448,19,64,30),_save_a)
    _button(self,"Xem A",Rect2(517,19,66,30),func():_recall(snapshot_a))
    _button(self,"Lưu B",Rect2(589,19,64,30),_save_b)
    _button(self,"Xem B",Rect2(658,19,66,30),func():_recall(snapshot_b))
    _button(self,"Lưu",Rect2(746,19,67,30),_save)
    _button(self,"Nạp",Rect2(818,19,67,30),_load_saved)
    _button(self,"Nhập JSON",Rect2(890,19,99,30),_open_import)
    _button(self,"Xuất JSON",Rect2(994,19,105,30),_export_json)
    _button(self,"Xuất native",Rect2(1104,19,151,30),_export_native)
    _surface(self,Rect2(12,70,202,606),Color("1d2b2e"),Color("405655"))
    _label(self,"THƯ VIỆN",Rect2(24,78,185,26),16,Color("e5d5a8"))
    for i in range(KINDS.size()):
        var kind: String=KINDS[i]
        _button(self,"+  "+str(NAMES[kind]),Rect2(24,113+i*34,177,30),_add.bind(kind))
    _label(self,"LAYER / THỨ TỰ",Rect2(24,367,182,24),15,Color("e5d5a8"))
    tree=Tree.new()
    tree.hide_root=true
    tree.columns=1
    tree.item_selected.connect(_select_tree)
    _place(tree,self,Rect2(24,399,177,190))
    _button(self,"Lên",Rect2(24,597,51,30),_move.bind(1))
    _button(self,"Xuống",Rect2(80,597,64,30),_move.bind(-1))
    _button(self,"Xóa",Rect2(149,597,52,30),_remove)
    _surface(self,Rect2(225,70,780,606),Color("18272a"),Color("405655"))
    _label(self,"NATIVE PREVIEW  /  1280 × 720",Rect2(241,83,750,27),15,Color("e5d5a8"))
    var holder := SubViewportContainer.new()
    holder.stretch=false
    _place(holder,self,Rect2(241,123,1280,720))
    holder.scale=Vector2(0.58,0.58)
    var viewport := SubViewport.new()
    viewport.size=Vector2i(1280,720)
    viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    holder.add_child(viewport)
    canvas=Control.new()
    viewport.add_child(canvas)
    canvas.size=Vector2(1280,720)
    _label(self,"Preview độc lập · Component thật · Không dữ liệu gameplay",Rect2(241,555,750,28),14)
    _label(self,"Chọn layer, chỉnh thuộc tính, lưu A/B hoặc xuất native",Rect2(241,586,750,28),14)
    _surface(self,Rect2(1016,70,252,606),Color("1d2b2e"),Color("405655"))
    _label(self,"THUỘC TÍNH",Rect2(1031,78,222,26),16,Color("e5d5a8"))
    visible_edit=CheckBox.new()
    visible_edit.text="Hiển thị layer"
    visible_edit.toggled.connect(func(v: bool):_edit("visible",v))
    _place(visible_edit,self,Rect2(1030,108,222,30))
    var keys := ["x","y","w","h","alpha","count"]
    var labels := ["X","Y","Rộng","Cao","Alpha %","Số tab"]
    for i in range(keys.size()):
        var key: String=keys[i]
        _label(self,labels[i],Rect2(1031,148+i*37,82,29))
        var spin := SpinBox.new()
        spin.min_value=0 if key!="count" else 1
        spin.max_value=100 if key=="alpha" else (7 if key=="count" else 1280)
        spin.step=1
        spin.value_changed.connect(_spin.bind(key))
        _place(spin,self,Rect2(1115,148+i*37,137,30))
        fields[key]=spin
    title_edit=LineEdit.new()
    title_edit.max_length=80
    title_edit.text_submitted.connect(func(v: String):_edit("text",v))
    _place(title_edit,self,Rect2(1031,376,221,32))
    _label(self,"9-SLICE  /  L T R B",Rect2(1031,425,221,23),14,Color("e5d5a8"))
    for i in range(4):
        var spin := SpinBox.new()
        spin.min_value=0
        spin.max_value=250
        spin.value_changed.connect(_slice.bind(i))
        _place(spin,self,Rect2(1031+(i%2)*112,455+floori(float(i)/2.0)*38,107,32))
        fields["s%d"%i]=spin
    _label(self,"Enter để lưu nội dung chữ",Rect2(1031,551,221,26),12)
    status=_label(self,"",Rect2(24,684,1232,28),14,Color("d9d2ab"))
    import_dialog=AcceptDialog.new()
    import_dialog.title="Nhập preset JSON"
    import_dialog.size=Vector2i(660,400)
    paste=TextEdit.new()
    paste.custom_minimum_size=Vector2(620,320)
    import_dialog.add_child(paste)
    import_dialog.confirmed.connect(_accept_import)
    add_child(import_dialog)

func _save_a() -> void:
    snapshot_a = _state()
    _message("Đã lưu A")

func _save_b() -> void:
    snapshot_b = _state()
    _message("Đã lưu B")

func _recall(raw: Dictionary) -> void:
    if _validate(raw):
        _push()
        _apply_state(raw)
        _message("Đã phục hồi mẫu")

func _add(kind: String) -> void:
    for row: Dictionary in layers:
        if row["id"]==kind:
            selected=kind
            _refresh()
            return
    _push()
    if kind=="frame":
        layers.push_front(_layer(kind))
    else:
        layers.append(_layer(kind))
    selected=kind
    _draw_preview()
    _refresh()

func _select_tree() -> void:
    if sync:
        return
    var item := tree.get_selected()
    if item!=null:
        selected=str(item.get_metadata(0))
        _refresh(false)

func _move(direction: int) -> void:
    for i in range(layers.size()):
        if layers[i]["id"]==selected:
            var target := clampi(i+direction,0,layers.size()-1)
            if target==i:
                return
            _push()
            var swap: Dictionary=layers[target]
            layers[target]=layers[i]
            layers[i]=swap
            _draw_preview()
            _refresh()
            return

func _remove() -> void:
    for i in range(layers.size()):
        if layers[i]["id"]==selected:
            _push()
            layers.remove_at(i)
            selected=str(layers[0]["id"]) if not layers.is_empty() else ""
            _draw_preview()
            _refresh()
            return

func _spin(value: float, key: String) -> void:
    _edit(key,value/100.0 if key=="alpha" else int(value))

func _edit(key: String, value: Variant) -> void:
    if sync:
        return
    var row := _row()
    if row.is_empty() or not row.has(key) or row[key]==value:
        return
    var next := _state()
    for item: Dictionary in next["layers"]:
        if item["id"]==selected:
            item[key]=value
    if not _validate(next):
        _refresh(false)
        _message("Giới hạn kích thước / vùng hiển thị")
        return
    _push()
    _apply_state(next)

func _slice(value: float, index: int) -> void:
    if sync or slices[index]==int(value):
        return
    var next := _state()
    next["slices"][index]=int(value)
    if not _validate(next):
        _refresh(false)
        return
    _push()
    _apply_state(next)

func _refresh(rebuild_tree: bool=true) -> void:
    sync=true
    if rebuild_tree:
        tree.clear()
        var root_item := tree.create_item()
        for i in range(layers.size()-1,-1,-1):
            var row: Dictionary=layers[i]
            var item := tree.create_item(root_item)
            item.set_text(0,("" if row["visible"] else "[Ẩn] ")+str(NAMES[row["kind"]]))
            item.set_metadata(0,row["id"])
            if row["id"]==selected:
                item.select(0)
    var r := _row()
    for key in ["x","y","w","h","alpha","count"]:
        var spin: SpinBox=fields[key]
        spin.editable=not r.is_empty() and (key!="count" or selected=="tabs")
        spin.set_value_no_signal(float(r.get(key,0))*(100.0 if key=="alpha" else 1.0))
    for i in range(4):
        var spin: SpinBox=fields["s%d"%i]
        spin.editable=selected=="frame"
        spin.set_value_no_signal(float(slices[i]))
    title_edit.editable=selected in ["title","action","card"]
    title_edit.text=str(r.get("text",""))
    visible_edit.set_pressed_no_signal(bool(r.get("visible",false)))
    visible_edit.disabled=r.is_empty()
    sync=false
    _publish()

func _own(node: Node, root_node: Node) -> void:
    for child in node.get_children():
        child.owner=root_node
        _own(child,root_node)

func _draw_preview() -> void:
    var t0 := Time.get_ticks_usec()
    for child in canvas.get_children():
        canvas.remove_child(child)
        child.queue_free()
    current_nodes.clear()
    var background := ColorRect.new()
    background.color=Color("283c3d")
    background.mouse_filter=Control.MOUSE_FILTER_IGNORE
    _place(background,canvas,Rect2(0,0,1280,720))
    var slice_key := JSON.stringify(slices)
    if frame_slice_key!=slice_key:
        var modules: Dictionary=edited_frame.get("modules")
        modules["frames"]["slices"]["panel_jade"]=slices.duplicate()
        edited_frame.set("modules",modules)
        edited_frame.emit_changed()
        CJ.invalidate_profile(edited_frame)
        frame_slice_key=slice_key
    for row: Dictionary in layers:
        var kind: String=row["kind"]
        var node: Control
        match kind:
            "frame":
                node=FRAME.instantiate() as Control
                node.get_node("PaintedFrame").set("frame_profile",edited_frame)
            "title":
                var label := Label.new()
                label.text=str(row["text"])
                CJ.native_title(label,display_face,32)
                label.add_theme_color_override("font_color",Color("eee4c6"))
                label.add_theme_color_override("font_outline_color",Color("183b3b"))
                label.add_theme_constant_override("outline_size",3)
                node=label
            "tabs":
                var scroll := ScrollContainer.new()
                scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
                scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
                var rail := HBoxContainer.new()
                rail.name = "TabRail"
                rail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
                rail.size_flags_vertical = Control.SIZE_EXPAND_FILL
                rail.add_theme_constant_override("separation",8)
                scroll.add_child(rail)
                var labels := ["Tổng quan","Điều hành","Tình trạng","Lịch sử","Thiết lập","Nghiên cứu","Thành tựu"]
                var group := ButtonGroup.new()
                tab_selected=clampi(tab_selected,0,int(row["count"])-1)
                for i in range(int(row["count"])):
                    var button := Button.new()
                    button.text=labels[i]
                    button.toggle_mode=true
                    button.button_group=group
                    button.button_pressed=i==tab_selected
                    button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
                    CJ.native_button(button,false,i==tab_selected,body,strong,profile)
                    button.pressed.connect(_tab_click.bind(i))
                    rail.add_child(button)
                node=scroll
            "action":
                var button := Button.new()
                button.text=str(row["text"])
                CJ.native_button(button,true,false,body,strong,profile)
                button.pressed.connect(func():_message("Preview: nút hành động (không gửi lệnh game)"))
                node=button
            "card":
                var panel := Panel.new()
                panel.add_theme_stylebox_override("panel",CJ.native_card_style(profile))
                var caption := _label(panel,str(row["text"]),Rect2(12,8,maxf(1.0,float(row["w"])-24.0),30),18,profile.call("tint","ink"))
                caption.clip_text = true
                caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
                node=panel
            "slot":
                node=CJ.native_item_slot(CJ.native_item(&"thanh_linh_thao",profile),profile)
            "progress":
                var bar := ProgressBar.new()
                bar.value=65
                CJ.native_progress(bar,body,profile)
                node=bar
        if node==null:
            continue
        node.name=kind
        _place(node,canvas,Rect2(float(row["x"]),float(row["y"]),float(row["w"]),float(row["h"])))
        node.modulate.a=float(row["alpha"])
        node.visible=bool(row["visible"])
        current_nodes[kind]=node
    edit_ms=float(Time.get_ticks_usec()-t0)/1000.0
    edit_count+=1

func _tab_click(index: int) -> void:
    tab_selected=index
    var tabs: Control = current_nodes.get("tabs") as Control
    var rail: HBoxContainer = tabs.get_node_or_null("TabRail") as HBoxContainer if tabs != null else null
    if rail!=null:
        for i in range(rail.get_child_count()):
            var b := rail.get_child(i) as Button
            CJ.native_button(b,false,i==index,body,strong,profile)
    _message("Đã chọn tab %d"%(index+1))

func _message(value: String) -> void:
    if status!=null:
        status.text=value
    _publish()

func _save() -> void:
    var file := FileAccess.open("user://ui_factory_v1.json",FileAccess.WRITE)
    if file==null:
        _message("Không lưu được preset")
        return
    var payload := JSON.stringify(_state())
    file.store_string(payload)
    file.close()
    if OS.has_feature("web"):
        JavaScriptBridge.eval("localStorage.setItem('TMB_UI_FACTORY_V1',"+JSON.stringify(payload)+")",true)
    _message("Đã lưu preset")

func _load_saved() -> void:
    var data := FileAccess.get_file_as_string("user://ui_factory_v1.json") if FileAccess.file_exists("user://ui_factory_v1.json") else ""
    if OS.has_feature("web"):
        var stored: Variant=JavaScriptBridge.eval("localStorage.getItem('TMB_UI_FACTORY_V1')",true)
        if stored is String and not str(stored).is_empty():
            data=str(stored)
    _import(data)

func _open_import() -> void:
    paste.text=""
    import_dialog.popup_centered()

func _accept_import() -> void:
    _import(paste.text)

func _import(data: String) -> void:
    var raw: Variant=JSON.parse_string(data)
    if not _validate(raw):
        _message("Preset không hợp lệ")
        return
    _push()
    _apply_state(raw)
    _message("Đã nạp preset")

func _export_json() -> void:
    var payload := JSON.stringify(_state(),"\t")
    if OS.has_feature("web"):
        JavaScriptBridge.download_buffer(payload.to_utf8_buffer(),"TMB_UI_preset.json","application/json")
    else:
        var file := FileAccess.open("user://TMB_UI_preset.json",FileAccess.WRITE)
        if file!=null:
            file.store_string(payload)
            file.close()
    _message("Đã xuất preset")

func _export_native() -> void:
    # PackedScene snapshot is visual. Authoring behavior is rehydrated from JSON.
    for node in canvas.get_children():
        node.owner=canvas
    _own(canvas,canvas)
    var packed := PackedScene.new()
    if packed.pack(canvas)!=OK or ResourceSaver.save(packed,"user://TMB_UI_scene.tscn")!=OK or ResourceSaver.save(edited_frame,"user://TMB_UI_profile.tres")!=OK:
        _message("Xuất native thất bại")
        return
    if OS.has_feature("web"):
        var zip := ZIPPacker.new()
        if zip.open("user://TMB_UI_native.zip")==OK:
            for name in ["TMB_UI_scene.tscn","TMB_UI_profile.tres"]:
                zip.start_file(name)
                zip.write_file(FileAccess.get_file_as_bytes("user://"+name))
                zip.close_file()
            zip.start_file("preset.json")
            zip.write_file(JSON.stringify(_state(),"\t").to_utf8_buffer())
            zip.close_file()
            zip.close()
            JavaScriptBridge.download_buffer(FileAccess.get_file_as_bytes("user://TMB_UI_native.zip"),"TMB_UI_native.zip","application/zip")
    _message("Đã xuất native scene + profile")

func _publish() -> void:
    if not OS.has_feature("web") or body==null:
        return
    var data := _state()
    data["font"]=body.resource_path
    data["display_font"]=display_face.resource_path
    data["edit_ms"]=edit_ms
    data["edits"]=edit_count
    data["undo"]=history.size()
    data["redo"]=future.size()
    data["status"]=status.text if status!=null else ""
    var tabs: Control = current_nodes.get("tabs") as Control
    var rail: HBoxContainer = tabs.get_node_or_null("TabRail") as HBoxContainer if tabs != null else null
    var tab_widths: Array[float] = []
    if rail != null:
        for child in rail.get_children():
            var b := child as Button
            tab_widths.append(b.size.x)
    data["tab_widths"]=tab_widths
    JavaScriptBridge.eval("window.TMBFactoryState="+JSON.stringify(data),true)

func _bridge(args: Array) -> void:
    if args.is_empty():
        return
    match str(args[0]):
        "state": _publish()
        "select":
            if args.size()==2 and KINDS.has(str(args[1])):
                selected=str(args[1])
                _refresh()
        "edit":
            if args.size()==3 and str(args[1]) in ["x","y","w","h","alpha","count","text","visible"]:
                _edit(str(args[1]),args[2])
        "save": _save()
        "load": _load_saved()
        "undo": _undo()
        "redo": _redo()
        "export": _export_native()
        "a": _recall(snapshot_a)
        "b": _recall(snapshot_b)
