extends Control
# Read-only compendium; canonical archive state remains authoritative.
var game_state: SimulationState
var data: Dictionary
var choices: Array[OptionButton] = []
var detail: RichTextLabel

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    data = V63SkillPresentationCatalogV1.skill_lore_catalog()
    var bg := ColorRect.new()
    bg.color = Color("101b19")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for side in ["left","right","top","bottom"]:
        margin.add_theme_constant_override("margin_"+side,20)
    add_child(margin)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation",12)
    margin.add_child(column)
    var top := HBoxContainer.new()
    column.add_child(top)
    var title := Label.new()
    title.text = "THẦN THÔNG CHÍ  ·  TÀNG KINH CÁC"
    title.add_theme_font_size_override("font_size",24)
    title.add_theme_color_override("font_color",Color("ebd59c"))
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    top.add_child(title)
    var close := Button.new()
    close.text = "Quay lại"
    close.custom_minimum_size = Vector2(120,42)
    close.pressed.connect(queue_free)
    top.add_child(close)
    var filters := HBoxContainer.new()
    filters.add_theme_constant_override("separation",8)
    column.add_child(filters)
    for level in range(4):
        var choice := OptionButton.new()
        choice.name = ["LoreSchool","LoreBranch","LoreFamily","LoreNode"][level]
        choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        choice.fit_to_longest_item = false
        choice.custom_minimum_size = Vector2(150,44)
        choice.item_selected.connect(_selection.bind(level))
        filters.add_child(choice)
        choices.append(choice)
    detail = RichTextLabel.new()
    detail.name = "LoreDetail"
    detail.add_theme_font_size_override("normal_font_size",18)
    detail.add_theme_color_override("default_color",Color("e5e5d7"))
    detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
    detail.selection_enabled = true
    column.add_child(detail)
    if data.is_empty():
        detail.text = "Chưa tải được Thần Thông Chí."
        return
    var schools: Dictionary = data.get("schools",{})
    for key in schools:
        _add(0,str(schools[key].get("name",key)),str(key))
    if choices[0].item_count > 0:
        choices[0].select(0)
        _selection(0,0)

func _add(level: int, label: String, key: String) -> void:
    var choice := choices[level]
    choice.add_item(label)
    choice.set_item_metadata(choice.item_count-1,key)

func _key(level: int) -> String:
    var choice := choices[level]
    return str(choice.get_item_metadata(choice.selected)) if choice.selected >= 0 else ""

func _selection(_index: int, level: int) -> void:
    if level == 0:
        choices[1].clear()
        _add(1,"Nhập môn","shared")
        var branches: Dictionary = data.get("branches",{})
        for key in branches:
            if str(branches[key].get("school","")) == _key(0):
                _add(1,str(branches[key].get("name","")),str(key).get_slice("/",1))
        choices[1].select(0)
    if level <= 1:
        choices[2].clear()
        var families: Dictionary = data.get("families",{})
        for key in families:
            var f: Dictionary = families[key]
            if str(f.get("school","")) == _key(0) and str(f.get("branch","")) == _key(1):
                _add(2,str(f.get("name","")),str(key))
        if choices[2].item_count > 0:
            choices[2].select(0)
    if level <= 2:
        choices[3].clear()
        var nodes: Dictionary = data.get("nodes",{})
        for key in nodes:
            var n: Dictionary = nodes[key]
            if str(n.get("family","")) == _key(2):
                var suffix := " · Bí truyền" if bool(n.get("rare",false)) else ""
                _add(3,str(n.get("tier_vi",""))+" · "+str(n.get("name",""))+suffix,str(key))
        if choices[3].item_count > 0:
            choices[3].select(0)
    _refresh_detail()

func _refresh_detail() -> void:
    var lore := V63SkillPresentationCatalogV1.skill_lore_for(_key(3))
    if lore.is_empty():
        detail.text = "Chọn thần thông để tra cứu."
        return
    var n: Dictionary = lore["node"]
    var f: Dictionary = lore["family"]
    var s: Dictionary = lore["school"]
    var b: Dictionary = lore["branch"]
    var event: Dictionary = lore["event"]
    var codex := str(n.get("source_codex_id",""))
    var source := "Chưa xác định bí kíp nguồn."
    if not codex.is_empty():
        source = "Bí kíp đã lưu Tàng Kinh Các." if game_state != null and bool(game_state.sect.v63_archived_codices.get(codex,false)) else "Có bí kíp nguồn, chưa lưu Tàng Kinh Các."
    var parent: Dictionary = data.get("nodes",{}).get(str(n.get("parent","")),{})
    var definition := V63HumanSkillCombatSystem.skill_definition(_key(3))
    var mechanics := V63SkillPresentationCatalogV1.build_mechanics_tooltip(definition)
    var numbers := str(mechanics.get("text","")) if bool(mechanics.get("ok",false)) else "Thông số xem trong hồ sơ chiến đấu."
    var lines: Array[String] = [
        str(n.get("name",""))+"  |  "+str(n.get("tier_vi",""))+"  |  "+str(b.get("name",s.get("name",""))),
        "",
        "TÍCH GỐC  ·  "+str(f.get("founder",""))+"  /  "+str(f.get("site","")),
        str(f.get("origin_vi","")),
        "Khẩu quyết: "+str(f.get("verse_vi","")),
        "",
        "TRUYỀN THỪA  ·  "+str(n.get("route","")),
        str(n.get("evolution_vi","")),
        "Tiền thân: "+str(parent.get("name","Bản thức nhập môn")),
        "",
        "CÔNG DỤNG",
        str(n.get("description_vi","")),
        numbers,
        "",
        "LỊCH SỬ  ·  "+str(event.get("name","")),
        str(event.get("story","")),
        str(s.get("history","")),
        str(b.get("history","")),
        "",
        "NGUỒN BÍ KÍP  ·  "+source,
        "Tra cứu không mở khóa kỹ năng. Chỉ số thi triển thực tế còn phụ thuộc nhịp PvE và trang bị."
    ]
    detail.text = "\n".join(lines)
