extends Panel
class_name SectSchoolSkillsScreenV1
## Player-facing entry point for 12 schools / 36 authored branches.
## Assignment is a deliberate first-time choice after recruitment; combat
## learning/equipping remains bound to existing live V63 release gates.
signal close_requested()
signal branch_requested(disciple_id: StringName,branch_id: String)
signal skill_action_requested(disciple_id: StringName,skill_id: String,action: String)

var _state: SimulationState
var _disciple_id: StringName
var _school := "sword"
var _feedback := ""
var _skill_page := "basic"
var _skill_tier := "human"
var _preview_branch := ""
var _v63_defs_cache: Dictionary = {}
const SCHOOL_SEALS := preload("res://assets/p3/school_ui/school_seals_v1.svg")
const FG_RASTER = preload("res://src/presentation/uiux/imperial_ui02_skin.gd")
const JADE := Color(0.032,0.143,0.146)
const GOLD := Color(0.94,0.76,0.43)
const IVORY := Color(0.96,0.94,0.85)
const SOFT := Color(0.75,0.83,0.75)
const DISABLED_JADE := Color(0.105,0.22,0.215)
const DISABLED_INK := Color(0.84,0.91,0.84)

func attach(state: SimulationState,disciple_id: StringName) -> void:
    _state = state
    _disciple_id = disciple_id
    var d: DiscipleState = state.disciples.get(disciple_id)
    if d != null:
        var school := SectASCharCandidateBridgeV1.school_for_disciple(d)
        if not school.is_empty():
            _school = school

func _ready() -> void:
    add_theme_stylebox_override("panel",_style(Color(0.025,0.110,0.117),GOLD))
    refresh()

func _style(bg: Color,edge: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = edge
    s.set_border_width_all(1)
    s.set_corner_radius_all(7)
    s.content_margin_left = 8
    s.content_margin_right = 8
    return s

func _label(host: Control,t: String,pos: Vector2,dims: Vector2,font: int,color: Color = IVORY) -> Label:
    var l := Label.new()
    l.text = t
    l.position = pos
    l.size = dims
    l.add_theme_font_size_override("font_size",font)
    l.add_theme_color_override("font_color",color)
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    host.add_child(l)
    return l

func _button(host: Control,t: String,pos: Vector2,dims: Vector2,selected: bool = false) -> Button:
    var b := Button.new()
    b.text = t
    b.position = pos
    b.size = dims
    b.clip_text = true
    b.tooltip_text = t
    b.add_theme_font_size_override("font_size",14)
    b.add_theme_color_override("font_color",Color(0.045,0.12,0.12) if selected else IVORY)
    b.add_theme_stylebox_override("normal",_style(GOLD if selected else JADE,
        Color(0.99,0.90,0.64) if selected else Color(0.34,0.54,0.50)))
    b.add_theme_stylebox_override("hover",_style(Color(0.13,0.30,0.28),GOLD))
    host.add_child(b)
    return b

func _fg07_tab_icon(button: Button,key: String) -> void:
    var icon: Texture2D = FG_RASTER.texture(key)
    if icon == null:
        return
    button.icon = icon
    button.expand_icon = true
    button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
    button.add_theme_constant_override("icon_max_width",22)
    button.add_theme_constant_override("h_separation",6)

func _style_action_button(button: Button) -> void:
    button.add_theme_font_size_override("font_size",13)
    button.add_theme_color_override("font_color",Color(0.045,0.12,0.12))
    button.add_theme_color_override("font_hover_color",IVORY)
    button.add_theme_color_override("font_pressed_color",Color(0.045,0.12,0.12))
    button.add_theme_color_override("font_disabled_color",DISABLED_INK)
    button.add_theme_stylebox_override("normal",_style(GOLD,Color(0.99,0.90,0.64)))
    button.add_theme_stylebox_override("hover",_style(Color(0.13,0.30,0.28),GOLD))
    button.add_theme_stylebox_override("pressed",_style(Color(0.76,0.61,0.31),GOLD))
    button.add_theme_stylebox_override("disabled",_style(DISABLED_JADE,Color(0.42,0.64,0.57)))

func show_feedback(message: String) -> void:
    _feedback = message

func _choose_school(school: String) -> void:
    _school = school
    _preview_branch = ""
    refresh()

func _choose_skill_page(page: String) -> void:
    _skill_page = page
    refresh()

func _choose_preview_branch(branch: String) -> void:
    _preview_branch = branch
    _skill_page = "v63"
    refresh()

func _choose_tier(tier: String) -> void:
    _skill_tier = tier
    _skill_page = "v63"
    refresh()

func _ask_branch(branch: String) -> void:
    branch_requested.emit(_disciple_id,branch)

func _ask_skill(skill: String,action: String) -> void:
    skill_action_requested.emit(_disciple_id,skill,action)

func refresh() -> void:
    if not is_inside_tree() or _state == null or not _state.disciples.has(_disciple_id):
        return
    for child in get_children():
        remove_child(child)
        child.queue_free()
    var d: DiscipleState = _state.disciples[_disciple_id]
    var assigned := str(d.v63_combat_branch_id)
    var selected_school := SectASCharCandidateBridgeV1.school_for_branch(assigned)
    _label(self,"MÔN PHÁI · KỸ NĂNG",Vector2(24,12),Vector2(520,36),24,GOLD)
    _label(self,d.display_name+"   ·   "+("Chưa bái môn" if assigned.is_empty() else "Đã bái môn"),
        Vector2(25,48),Vector2(590,25),15,SOFT)
    var close := _button(self,"ĐÓNG",Vector2(1063,14),Vector2(99,41))
    close.pressed.connect(func(): close_requested.emit())
    var left := Panel.new()
    left.position = Vector2(20,81)
    left.size = Vector2(314,432)
    left.add_theme_stylebox_override("panel",_style(JADE,Color(0.37,0.63,0.60)))
    add_child(left)
    _label(left,"12 MÔN PHÁI",Vector2(14,13),Vector2(287,25),16,GOLD)
    var sex := str(DiscipleActorVisualCatalog.visual_sex_for_disciple(d))
    var portrait := TextureRect.new()
    portrait.name = "SchoolCandidatePortrait"
    portrait.position = Vector2(42,39)
    portrait.size = Vector2(230,184)
    portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
    portrait.texture = SectASCharCandidateBridgeV1.preview_texture(_school,sex)
    left.add_child(portrait)
    var school_caption := _label(left,str(SectASCharCandidateBridgeV1.SCHOOL_NAMES.get(_school,"")),Vector2(10,220),Vector2(294,25),15,GOLD)
    school_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    school_caption.tooltip_text = "Ngoại hình môn phái đang xem"
    var selector := GridContainer.new()
    selector.name = "SchoolSelectorGrid"
    selector.columns = 3
    selector.position = Vector2(10,251)
    selector.size = Vector2(294,169)
    selector.add_theme_constant_override("h_separation",5)
    selector.add_theme_constant_override("v_separation",5)
    left.add_child(selector)
    for school in SectASCharCandidateBridgeV1.SCHOOL_IDS:
        var b := Button.new()
        b.name = "SchoolChoice_"+school
        b.text = SectASCharCandidateBridgeV1.SCHOOL_NAMES[school]
        b.custom_minimum_size = Vector2(94,38)
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.clip_text = true
        b.add_theme_font_size_override("font_size",12)
        b.add_theme_color_override("font_color",Color(0.045,0.12,0.12) if school == _school else IVORY)
        b.add_theme_stylebox_override("normal",_style(GOLD if school == _school else Color(0.06,0.20,0.19),GOLD if school == _school else Color(0.34,0.54,0.50)))
        b.add_theme_stylebox_override("hover",_style(Color(0.13,0.30,0.28),GOLD))
        b.icon = _school_seal(school)
        b.add_theme_constant_override("icon_max_width",24)
        b.expand_icon = true
        b.tooltip_text = str(SectASCharCandidateBridgeV1.SCHOOL_NAMES[school])+" · "+("Đã bái môn" if school == selected_school else "Xem môn phái")
        b.pressed.connect(Callable(self,"_choose_school").bind(school))
        selector.add_child(b)
    var mid := Panel.new()
    mid.name = "SchoolBranchPanel"
    mid.position = Vector2(346,81)
    mid.size = Vector2(212,432)
    mid.add_theme_stylebox_override("panel",_style(JADE,Color(0.37,0.63,0.60)))
    add_child(mid)
    _label(mid,"3 NHÁNH",Vector2(14,13),Vector2(184,26),17,GOLD)
    _label(mid,"Chọn để xem chiêu thức",Vector2(14,44),Vector2(184,33),12,SOFT)
    var branches := SectASCharCandidateBridgeV1.branches_for(_school)
    var current_preview := _selected_preview_branch(branches)
    if _school == selected_school and _preview_branch.is_empty():
        current_preview = assigned
    _preview_branch = current_preview
    for i in range(mini(3,branches.size())):
        var branch: Dictionary = branches[i]
        var is_current := str(branch["id"]) == current_preview
        var b := _button(mid,str(branch["name"]),Vector2(12,85+i*65),
            Vector2(188,54),is_current)
        b.name = "SchoolBranch_"+str(branch["id"])
        _fg07_tab_icon(b,"resources/manual")
        b.tooltip_text = "Xem kỹ năng của nhánh "+str(branch.get("name","đang chọn"))+"."
        b.disabled = false
        b.pressed.connect(Callable(self,"_choose_preview_branch").bind(str(branch["id"])))
    var confirm := _button(mid,"BÁI MÔN" if assigned.is_empty() else "ĐÃ BÁI MÔN",
        Vector2(12,301),Vector2(188,44),true)
    confirm.name = "SchoolConfirmBranch"
    _fg07_tab_icon(confirm,"resources/disciple_token")
    confirm.disabled = not assigned.is_empty() or current_preview.is_empty() \
        or not _can_change_loadout(d)
    confirm.pressed.connect(Callable(self,"_ask_branch").bind(current_preview))
    var branch_hint := "Đã bái môn.\nNhánh khác chỉ để tra cứu."
    if assigned.is_empty():
        branch_hint = "Chọn nhánh một lần.\nKỹ năng nâng cao cần bí kíp."
        if _school not in ["bow","fist","poison"]:
            branch_hint = "Chọn nhánh một lần.\nNhân giai học theo tầng Tu Vi."
    var branch_hint_label := _label(mid,branch_hint,
        Vector2(14,355),Vector2(184,65),11,SOFT)
    branch_hint_label.name = "SchoolBranchHint"
    var right := Panel.new()
    right.position = Vector2(570,81)
    right.size = Vector2(592,432)
    right.add_theme_stylebox_override("panel",_style(JADE,Color(0.37,0.63,0.60)))
    add_child(right)
    _label(right,"KỸ NĂNG · "+str(SectASCharCandidateBridgeV1.SCHOOL_NAMES.get(_school,"")),Vector2(15,12),Vector2(560,30),18,GOLD)
    var v63_live := V63HumanSkillCombatSystem.is_enabled(_state,V63FeatureGates.persisted_preview_overrides(_state))
    var skill_subtitle := "Kỹ năng nâng cao đang khóa · tra cứu trước khi mở"
    if _skill_page == "method":
        skill_subtitle = "Công pháp · nguồn học, chi phí và thành thạo"
    elif _skill_page == "basic":
        skill_subtitle = "Chiêu đã học tự lựa thời điểm thi triển; từng chiêu ghi rõ trạng thái săn thường."
    elif v63_live:
        skill_subtitle = "Học và trang bị theo quyền V6.3"
    _label(right,skill_subtitle,
        Vector2(15,43),Vector2(560,27),12,SOFT)
    var basic_tab := _button(right,"CHIÊU CƠ BẢN",Vector2(12,77),
        Vector2(184,38),_skill_page == "basic")
    _fg07_tab_icon(basic_tab,"resources/body_orb")
    basic_tab.tooltip_text = "Kỹ năng P2 · trạng thái săn thường"
    basic_tab.name = "SchoolBasicSkillTab"
    basic_tab.pressed.connect(Callable(self,"_choose_skill_page").bind("basic"))
    var advanced_tab := _button(right,"CHIÊU MÔN PHÁI",Vector2(204,77),
        Vector2(184,38),_skill_page == "v63")
    _fg07_tab_icon(advanced_tab,"resources/sword")
    advanced_tab.name = "SchoolV63SkillTab"
    advanced_tab.pressed.connect(Callable(self,"_choose_skill_page").bind("v63"))
    var method_tab := _button(right,"CÔNG PHÁP",Vector2(396,77),Vector2(184,38),_skill_page == "method")
    _fg07_tab_icon(method_tab,"resources/manual")
    method_tab.name = "SchoolTechniqueTab"
    method_tab.pressed.connect(Callable(self,"_choose_skill_page").bind("method"))
    if _skill_page == "v63":
        for i in range(3):
            var tiers := ["human","immortal","divine"]
            var tier_names := ["NHÂN","TIÊN","THẦN"]
            var tier_button := _button(right,tier_names[i],Vector2(12+i*192,121),
                Vector2(184,33),_skill_tier == tiers[i])
            tier_button.name = "SchoolTier_"+tiers[i]
            tier_button.pressed.connect(Callable(self,"_choose_tier").bind(tiers[i]))
    var scroll := ScrollContainer.new()
    scroll.name = "SchoolSkillScroll"
    scroll.position = Vector2(12,162 if _skill_page == "v63" else 121)
    scroll.size = Vector2(568,254 if _skill_page == "v63" else 295)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    scroll.follow_focus = true
    scroll.clip_contents = true
    right.add_child(scroll)
    var stack := VBoxContainer.new()
    stack.name = "SchoolSkillList"
    stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    stack.add_theme_constant_override("separation",5)
    scroll.add_child(stack)
    var displayed := 0
    if _skill_page == "method":
        displayed = _append_techniques(stack,d)
    elif _skill_page == "basic":
        # Actual nine P2.5 combat skills; teach through the existing backend,
        # whose stage/feature gates and combat loadout already drive real PvE.
        var basic_ids: Array = CombatSkillSystem.SKILLS.keys()
        basic_ids.sort()
        var pve_ids: Array[String] = []
        var deferred_ids: Array[String] = []
        for raw_id in basic_ids:
            var id := str(raw_id)
            if CombatSkillSystem.is_skill_supported_in_pve(StringName(id)):
                pve_ids.append(id)
            else:
                deferred_ids.append(id)
        displayed += _append_basic_skill_group(stack,d,pve_ids,
            "DÙNG TRONG SĂN THƯỜNG · %d" % pve_ids.size(),true)
        displayed += _append_basic_skill_group(stack,d,deferred_ids,
            "CHƯA DÙNG TRONG SĂN THƯỜNG · %d" % deferred_ids.size(),false)
    else:
        if _v63_defs_cache.is_empty():
            _v63_defs_cache = V63HumanSkillCombatSystem.skill_definitions()
        var defs := _v63_defs_cache
        var ids: Array[String] = []
        for raw_id in defs.keys():
            var info: Dictionary = defs[raw_id]
            if str(info.get("school","")) != _school:
                continue
            if str(info.get("tier",info.get("generation",""))) != _skill_tier:
                continue
            var branch := str(info.get("branch",""))
            if not branch.is_empty() and branch != current_preview:
                continue
            ids.append(str(raw_id))
        ids.sort()
        for id in ids:
            var definition: Dictionary = defs[id]
            var row := HBoxContainer.new()
            row.add_theme_constant_override("separation",5)
            stack.add_child(row)
            row.add_child(_fg_skill_glyph(str(definition.get("school","")),str(definition.get("name",id))))
            var text := Label.new()
            text.custom_minimum_size = Vector2(150,64)
            text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            var lineage := str(definition.get("lineage",""))
            var lineage_label := " · Nhánh "+lineage.to_upper() if lineage in ["a","b"] else ""
            text.text = str(definition.get("name",id))+lineage_label+"\n"+_slot_label(str(definition.get("slot","")))
            text.text += " · Hồi chiêu "+_format_ui_number(float(definition.get("cooldown",0)))+" giây"
            text.text += " · Tầm "+_format_ui_number(float(definition.get("range",0)))
            text.text += "\n"+_effect_summary(definition)
            text.add_theme_font_size_override("font_size",13)
            text.add_theme_color_override("font_color",IVORY)
            text.tooltip_text = text.text
            row.add_child(text)
            var known := d.v63_learned_skill_nodes.has(id)
            var equipped := d.v63_equipped_skill_ids.has(id)
            var action := Button.new()
            action.name = "SchoolSkillAction_"+str(displayed)
            action.custom_minimum_size = Vector2(118,42)
            action.text = "ĐÃ TRANG BỊ" if equipped else ("TRANG BỊ" if known else "HỌC")
            var own_branch := _school == selected_school and (str(definition.get("branch","")).is_empty() or str(definition.get("branch","")) == assigned)
            var reason := ""
            if not own_branch or assigned.is_empty():
                reason = "Chỉ học kỹ năng thuộc môn phái và nhánh đã chọn."
                action.text = "CHỈ XEM"
            elif equipped:
                reason = "Đã trang bị."
            elif not _can_change_loadout(d):
                reason = "Đệ tử phải khỏe mạnh và ở tông môn."
                action.text = "ĐANG BẬN"
            elif not v63_live:
                reason = "Bật Truyền thừa trong Lộ trình tông chủ."
                action.text = "CHƯA MỞ"
            elif V63HumanSkillCombatSystem.is_sect_training_skill(definition):
                var offer := V63HumanSkillCombatSystem.sect_training_offer(_state,d,definition,V63FeatureGates.persisted_preview_overrides(_state))
                if not bool(offer.get("ok",false)):
                    reason = "Bật Truyền thừa và đạt tầng Tu Vi yêu cầu."
                    if str(offer.get("reason","")) == "sect_training_floor_required":
                        reason = "Cần tầng Tu Vi %d · hiện %d." % [int(offer.get("required_floor",0)),int(offer.get("current_floor",0))]
                        action.text = "TẦNG %d" % int(offer.get("required_floor",0))
                    elif str(offer.get("reason","")) == "sect_training_predecessor_required":
                        var parent := V63HumanSkillCombatSystem.skill_definition(str(offer.get("parent_skill_id","")))
                        reason = "Cần học chiêu tiền thân: "+str(parent.get("name",offer.get("parent_skill_id","")))
                        action.text = "TIỀN THÂN"
                    else:
                        action.text = "CHƯA MỞ"
                elif not known and V63LearningSystem.uses_r24_skill_study(_state,id):
                    var study := V63LearningSystem.new().can_start_study(_state,d,StringName(id),V63FeatureGates.persisted_preview_overrides(_state))
                    if not bool(study.get("ok",false)):
                        reason = str(study.get("reason","r24_skill_study_required"))
                        action.text = "CHƯA ĐỦ"
                    else:
                        action.text = "HỌC %d nhịp"%int(study["definition"]["study_ticks"])
            elif not bool(definition.get("archivable",false)):
                reason = "Cần nguồn học cấp cao được duyệt."
                action.text = "CHƯA MỞ"
            elif not known and not V63SectArchiveSystem.transmission_available_for_disciple(_state,d.id,str(definition.get("source_codex_id","")),V63FeatureGates.persisted_preview_overrides(_state)):
                reason = "Cần bí kíp đã lưu tại Tàng Kinh Các và đủ quyền truyền thừa."
                action.text = "THIẾU BÍ KÍP"
            action.disabled = not reason.is_empty()
            action.tooltip_text = ("Trang bị "+str(definition.get("name",id))+"." if known else "Học "+str(definition.get("name",id))+".") if reason.is_empty() else reason
            _style_action_button(action)
            action.pressed.connect(Callable(self,"_ask_skill").bind(id,
                "equip" if known else "learn"))
            row.add_child(action)
            if not known and reason.is_empty() and V63FormationSkillCombatSystem.is_formation_skill(id):
                var mentor_id := V63LearningSystem.formation_mentor_for(_state,d,id)
                if mentor_id != &"":
                    var guided := Button.new()
                    guided.text = "TRUYỀN DẠY"
                    guided.tooltip_text = "Sư phụ: "+str(_state.disciples[mentor_id].display_name)+" · chia phí học hiện hữu, không bỏ điều kiện lĩnh ngộ."
                    _style_action_button(guided)
                    guided.pressed.connect(Callable(self,"_ask_skill").bind(id,"formation_mentor"))
                    row.add_child(guided)
            displayed += 1
    if displayed == 0:
        var empty := Label.new()
        empty.text = "Danh mục không có kỹ năng cho lựa chọn môn phái, nhánh và bậc đang xem."
        empty.add_theme_color_override("font_color",SOFT)
        stack.add_child(empty)
    _label(self,_feedback,Vector2(25,516),Vector2(1110,29),13,GOLD)

func _can_change_loadout(d: DiscipleState) -> bool:
    return _loadout_blocker(d).is_empty()

func _loadout_blocker(d: DiscipleState) -> String:
    if d.region_id != &"sect":
        return "Đệ tử phải ở tông môn."
    if not d.active_pve_encounter_id.is_empty():
        return "Không thể đổi kỹ năng khi đệ tử đang giao tranh."
    if d.injury_level != 0:
        return "Đệ tử đang bị thương."
    if d.hp <= 0.0:
        return "Đệ tử đang bất tỉnh."
    return ""

# Generic role glyphs from the existing item atlas, not invented skill art.
func _fg_skill_glyph(path_name: String,detail: String) -> TextureRect:
    var key := "resources/manual"
    match path_name:
        "sword": key = "resources/sword"
        "body","fist": key = "resources/body_orb"
        "spell": key = "resources/blue_orb"
    var icon := TextureRect.new()
    icon.texture = FG_RASTER.texture(key)
    icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    icon.custom_minimum_size = Vector2(40,40)
    icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    icon.mouse_filter = Control.MOUSE_FILTER_PASS
    icon.tooltip_text = detail
    return icon

func _append_basic_skill_group(stack: VBoxContainer,d: DiscipleState,ids: Array[String],heading: String,pve_supported: bool) -> int:
    if ids.is_empty():
        return 0
    var title := Label.new()
    title.name = "SchoolBasicGroupInHunt" if pve_supported else "SchoolBasicGroupPending"
    title.text = heading
    title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    title.custom_minimum_size.y = 22
    title.add_theme_font_size_override("font_size",12)
    title.add_theme_color_override("font_color",GOLD if pve_supported else Color(0.91,0.72,0.48))
    stack.add_child(title)
    for id in ids:
        var definition: Dictionary = CombatSkillSystem.SKILLS.get(id,{})
        if definition.is_empty():
            continue
        var card := PanelContainer.new()
        card.name = "BasicSkillRow_"+id
        card.custom_minimum_size.y = 76
        var surface := StyleBoxFlat.new()
        surface.bg_color = Color(0.055,0.205,0.194) if pve_supported else Color(0.12,0.19,0.175)
        surface.border_color = Color(0.31,0.53,0.48) if pve_supported else Color(0.53,0.43,0.30)
        surface.set_border_width_all(1)
        surface.set_corner_radius_all(7)
        surface.content_margin_left = 5
        surface.content_margin_right = 5
        surface.content_margin_top = 3
        surface.content_margin_bottom = 3
        card.add_theme_stylebox_override("panel",surface)
        stack.add_child(card)
        var row := HBoxContainer.new()
        row.add_theme_constant_override("separation",5)
        card.add_child(row)
        var path_names := {"sword":"Kiếm","body":"Thể","spell":"Pháp"}
        var element_names := {"metal":"Kim","wood":"Mộc","water":"Thủy","fire":"Hỏa","earth":"Thổ"}
        var status := "Săn thường: Tự thi triển" if pve_supported else "Săn thường: Chưa hỗ trợ"
        row.add_child(_fg_skill_glyph(str(definition.get("path","")),str(path_names.get(str(definition.get("path","")),"Chiêu thức"))))
        var text := Label.new()
        text.custom_minimum_size = Vector2(250,66)
        text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        text.text = str(definition.get("name",id))+"\n"
        text.text += "%s · %s · %s\n" % [
            str(path_names.get(str(definition.get("path","")),"Chiêu thức")),
            str(element_names.get(str(definition.get("element","")),"Linh lực")),status]
        text.text += "Phạm vi "+_format_ui_number(float(definition.get("range",0)))
        text.text += " · Hồi chiêu "+_format_ui_number(float(definition.get("cooldown",0)))+" giây\n"
        text.text += _effect_summary(definition)
        text.add_theme_font_size_override("font_size",13)
        text.add_theme_color_override("font_color",IVORY)
        text.tooltip_text = text.text
        row.add_child(text)
        var known := bool(d.learned_combat_skills.get(id,false))
        var loadout_blocker := _loadout_blocker(d)
        var can_learn := CombatSkillSystem.new().can_learn_skill(_state,d,StringName(id)) and loadout_blocker.is_empty()
        var learn_blocker := ""
        if not known and not can_learn:
            if not loadout_blocker.is_empty():
                learn_blocker = loadout_blocker
            elif not _state.sect.combat_skills_enabled:
                learn_blocker = "Kỹ năng P2 đang khóa; chưa thể học chiêu này."
            else:
                learn_blocker = "Cần bậc tu luyện %d; hiện tại bậc %d." % [
                    int(definition.get("min_stage",0)),d.cultivation_stage_index]
        var action := Button.new()
        action.name = "BasicSkillLearn_"+id
        action.custom_minimum_size = Vector2(112,44)
        action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        action.clip_text = true
        action.text = "ĐÃ HỌC" if known else ("HỌC" if can_learn else "CHƯA ĐỦ")
        action.disabled = known or not can_learn
        _style_action_button(action)
        if known:
            action.tooltip_text = "Đã học · tự thi triển khi đủ điều kiện giao tranh." if pve_supported else "Đã học · chiêu này chưa dùng trong săn thường."
        elif can_learn:
            action.tooltip_text = "Học · tự thi triển khi đủ điều kiện giao tranh." if pve_supported else "Học được, nhưng chiêu này chưa dùng trong săn thường."
        else:
            action.tooltip_text = learn_blocker
        action.pressed.connect(Callable(self,"_ask_skill").bind(id,"learn_basic"))
        row.add_child(action)
    return ids.size()

func _append_techniques(stack: VBoxContainer,d: DiscipleState) -> int:
    var intro := Label.new()
    intro.text = "Cống hiến %d · Linh thạch cá nhân %d" % [d.contribution_points,d.spirit_stones]
    intro.add_theme_color_override("font_color",GOLD)
    stack.add_child(intro)
    var ready := _can_change_loadout(d)
    var count := 0
    if DiscipleRealmProgressV2.owns_v2_progression(d):
        var learner := V63LearningSystem.new()
        var live := V63LearningSystem.is_enabled(_state,V63FeatureGates.persisted_preview_overrides(_state))
        if not live:
            var locked := Label.new()
            locked.text = "Công pháp V6.3 đang khóa phát hành. Chỉ tra cứu; không trừ tài nguyên."
            locked.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            locked.custom_minimum_size.x = 445
            stack.add_child(locked)
        if not d.v63_study_job.is_empty():
            var job: Dictionary = d.v63_study_job
            var job_technique := V63LearningSystem.definition(StringName(job.get("technique_id","")))
            var job_name := str(job_technique.get("name","Công Pháp đang nghiên cứu"))
            var row := _method_row(stack,"ĐANG HỌC · "+job_name+"\n%d/%d nhịp" % [int(job.get("progress_ticks",0)),int(job.get("duration_ticks",0))])
            var cancel_reason := "Hủy công việc học đang chạy." if live and ready else (
                _loadout_blocker(d) if not ready else "Công Pháp V6.3 đang khóa phát hành.")
            _method_action(row,"HỦY HỌC",str(job.get("job_id","")),"cancel_method",live and ready,cancel_reason)
        var methods: Array = V63LearningSystem.techniques()
        if EconomySystem.new().r24_funded_jobs_enabled(_state):
            for extension in V63LearningSystem.r24_definitions().values():
                if str(extension.get("school","")) == _school and str(extension.get("generation","")) == _skill_tier:
                    methods.append(extension)
        for definition in methods:
            var id := str(definition.get("id",""))
            var cost: Dictionary = definition.get("cost",{})
            var known := d.known_techniques.has(id)
            var check := learner.can_start_study(_state,d,StringName(id),V63FeatureGates.persisted_preview_overrides(_state))
            var equipped := str(d.active_technique_main) == id
            var detail := str(definition.get("name",id))+"\n"+("%d cống hiến · %d linh thạch · %d nhịp" % [int(cost.get("contribution",0)),int(cost.get("spirit_stones",0)),int(definition.get("study_ticks",0))])
            var row := _method_row(stack,detail)
            var button := _method_action(row,"ĐANG DÙNG" if equipped else ("CHÍNH TU" if known else "HỌC"),id,"equip_method" if known else "study_method",ready and live and not equipped and (known or bool(check.get("ok",false))))
            if equipped:
                button.tooltip_text = "Đã trang bị vào ô Chính Tu."
            elif not ready:
                button.tooltip_text = _loadout_blocker(d)
            elif known:
                button.tooltip_text = "Trang bị vào ô Chính Tu."
            else:
                button.tooltip_text = _v63_study_blocker(str(check.get("reason","")))
            count += 1
        return count
    var system := TechniqueSystem.new()
    var ids: Array = TechniqueSystem.TECHNIQUES.keys()
    ids.sort()
    for raw in ids:
        var id := str(raw)
        var key := StringName(id)
        var known := d.learned_techniques.has(id)
        var archived := system.is_archived(_state,key)
        var detail := system.technique_name(key)
        var action := "learn_legacy_method"
        var caption := "HỌC"
        var preview := system.learning_preview(_state,d,key)
        var enabled := ready and bool(preview.get("ok",false))
        var disabled_reason := ""
        if known:
            var mastery: Dictionary = d.learned_techniques[id]
            var level := int(mastery.get("level",1))
            var xp := float(mastery.get("xp",0.0))
            var need := system.mastery_required(level)
            detail += "\nLv%d · %.0f/%.0f EXP" % [level,xp,need]
            if d.active_technique_id != key:
                action = "equip_legacy_method"
                caption = "CHÍNH TU"
                enabled = ready and _state.sect.techniques_enabled
                if not ready:
                    disabled_reason = _loadout_blocker(d)
                elif not _state.sect.techniques_enabled:
                    disabled_reason = "Tính năng Công Pháp đang khóa."
            else:
                action = "upgrade_legacy_method"
                caption = "NÂNG CẤP" if need > 0.0 else "TỐI ĐA"
                enabled = ready and _state.sect.techniques_enabled and need > 0.0 and xp+0.000001 >= need
                var shortages: Array[String] = []
                var costs := system.upgrade_material_cost(key,level)
                for resource in costs:
                    var stock := WarehouseSystem.new().available_quantity(_state,StringName(resource)) if _state.sect.p3_7_resources_enabled else int(_state.sect.technique_materials.get(resource,0))
                    enabled = enabled and stock >= int(costs[resource])
                    detail += " · %s %d/%d" % [ResourceRegistry.new().display_name(StringName(resource)),stock,int(costs[resource])]
                    if stock < int(costs[resource]):
                        shortages.append("%s %d/%d" % [ResourceRegistry.new().display_name(StringName(resource)),stock,int(costs[resource])])
                if not ready:
                    disabled_reason = _loadout_blocker(d)
                elif not _state.sect.techniques_enabled:
                    disabled_reason = "Tính năng Công Pháp đang khóa."
                elif need <= 0.0:
                    disabled_reason = "Công Pháp đã đạt cấp tối đa."
                elif xp+0.000001 < need:
                    disabled_reason = "Cần %.0f EXP tinh thông; hiện có %.0f." % [need,xp]
                elif not shortages.is_empty():
                    disabled_reason = "Thiếu nguyên liệu: "+", ".join(shortages)+"."
        else:
            var definition := system.definition(key)
            detail += "\n%d cống hiến · %d linh thạch" % [int(definition.get("learn_contribution",0)),int(definition.get("learn_stones",0))]
            if not _state.sect.techniques_enabled:
                caption = "ĐANG KHÓA"
                enabled = false
                disabled_reason = "Tính năng Công Pháp đang khóa."
            elif not archived:
                caption = "CHƯA CÓ SÁCH"
                enabled = false
                disabled_reason = "Cần lưu Bí Kíp vào Tàng Kinh Các trước."
            elif not ready:
                enabled = false
                disabled_reason = _loadout_blocker(d)
            else:
                enabled = bool(preview.get("ok",false))
                disabled_reason = _legacy_technique_blocker(str(preview.get("reason","")))
        _method_action(_method_row(stack,detail),caption,id,action,enabled,disabled_reason)
        count += 1
    return count

func _method_row(stack: VBoxContainer,detail: String) -> HBoxContainer:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",5)
    stack.add_child(row)
    var label := Label.new()
    label.custom_minimum_size = Vector2(180,48)
    label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.tooltip_text = detail
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.text = detail
    label.add_theme_font_size_override("font_size",13)
    row.add_child(label)
    return row

func _method_action(row: HBoxContainer,caption: String,id: String,action: String,enabled: bool,disabled_reason: String = "") -> Button:
    var button := Button.new()
    button.name = "MethodAction_"+action+"_"+id.sha256_text().substr(0,12)
    button.custom_minimum_size = Vector2(118,42)
    button.text = caption
    button.disabled = not enabled
    if not disabled_reason.is_empty():
        button.tooltip_text = disabled_reason
    elif enabled:
        button.tooltip_text = "Thực hiện thao tác Công Pháp hiện có."
    else:
        button.tooltip_text = "Chưa đủ điều kiện hiện tại."
    _style_action_button(button)
    button.pressed.connect(Callable(self,"_ask_skill").bind(id,action))
    row.add_child(button)
    return button

func _legacy_technique_blocker(reason: String) -> String:
    match reason:
        "ready": return "Sẵn sàng học Công Pháp."
        "not_archived": return "Cần lưu Bí Kíp vào Tàng Kinh Các trước."
        "already_learned": return "Đệ tử đã học Công Pháp này."
        "technique_slots_full": return "Đệ tử đã đủ 3 Công Pháp."
        "not_enough_contribution": return "Chưa đủ điểm cống hiến cá nhân."
        "not_enough_personal_spirit_stones": return "Chưa đủ linh thạch cá nhân."
        "unknown_disciple": return "Không tìm thấy hồ sơ đệ tử."
        _: return "Chưa đủ điều kiện học Công Pháp hiện tại."

func _v63_study_blocker(reason: String) -> String:
    if reason.begins_with("r24_distinct_"):
        var practice_counts := reason.get_slice(":",1).split("/")
        if practice_counts.size() == 2 and practice_counts[0].is_valid_int() and practice_counts[1].is_valid_int():
            return "Cần %s lượt luyện tập hợp lệ; hiện %s." % [practice_counts[1],practice_counts[0]]
        return "Cần thêm lượt luyện tập hợp lệ trước khi học."
    if reason.begins_with("technique_prerequisite_missing:"):
        return "Cần học Công Pháp tiền thân trước."
    match reason:
        "technique_learning_disabled": return "Học Công Pháp V6.3 đang khóa."
        "divine_skill_combat_disabled": return "Kỹ năng Thần giai đang khóa."
        "sect_training_opt_in_required": return "Truyền thừa trong Lộ trình Tông Chủ đang tắt."
        "sect_training_floor_required": return "Chưa đạt tầng Tu Vi yêu cầu cho chiêu này."
        "sect_training_predecessor_required": return "Cần học chiêu tiền thân trước."
        "skill_belongs_to_other_branch": return "Kỹ năng không thuộc nhánh đã chọn."
        "disciple_not_available": return "Đệ tử phải khỏe mạnh và ở Tông Môn."
        "r24_rare_study_disabled": return "Nghiên cứu kỹ năng hiếm đang khóa."
        "unknown_disciple": return "Không tìm thấy hồ sơ đệ tử."
        "unknown_v63_technique": return "Công Pháp không có trong danh mục hiện hành."
        "r24_skill_study_disabled": return "Nghiên cứu kỹ năng có phí chưa được bật."
        "already_known": return "Đệ tử đã biết kỹ năng này."
        "another_active_job": return "Đệ tử đang có công việc khác."
        "required_manual_not_archived": return "Cần lưu Bí Kíp yêu cầu tại Tàng Kinh Các."
        "disciple_not_at_sect": return "Đệ tử phải ở Tông Môn và không giao tranh."
        "disciple_not_eligible_by_life_state": return "Đệ tử phải khỏe mạnh."
        "disciple_has_conflicting_action": return "Đệ tử đang bận một hành động khác."
        "disciple_has_reserved_occupation": return "Đệ tử đang giữ chỗ ở một công việc khác."
        "insufficient_contribution": return "Chưa đủ điểm cống hiến."
        "insufficient_personal_spirit_stones": return "Chưa đủ linh thạch cá nhân."
        "r24_earned_learning_opt_in_required": return "Lộ trình học có phí V6.3 chưa được bật."
        "r24_technique_school_or_branch_required": return "Cần chọn đúng môn phái và nhánh."
        "r24_technique_realm_required", "r24_skill_realm_required": return "Chưa đạt cảnh giới yêu cầu."
        "r24_source_skill_not_learned", "r24_skill_source_not_learned": return "Cần học kỹ năng nguồn trước."
        "r24_main_mastery_3_required", "r24_skill_main_mastery_3_required": return "Cần Công Pháp Chính Tu đạt tinh thông bậc 3."
        "r24_predecessor_mastery_3_required": return "Cần nâng Công Pháp tiền thân lên tinh thông bậc 3."
        "r24_skill_predecessor_required": return "Cần học kỹ năng tiền thân trước."
        "r24_skill_predecessor_mastery_required": return "Cần tăng tinh thông kỹ năng tiền thân."
        "r24_skill_study_required": return "Kỹ năng này cần học theo lộ trình có phí hiện hành."
        "divine_realm_gate_required": return "Chưa đạt cảnh giới Thần giai yêu cầu."
        "divine_compatible_main_mastery_3_required": return "Cần Công Pháp Chính Tu cùng môn phái đạt tinh thông bậc 3."
        "divine_immortal_main_required": return "Cần trang bị Công Pháp Chính Tu Tiên giai."
        "divine_immortal_ultimate_2_required": return "Cần Tuyệt Kỹ Tiên giai đạt cấp 2."
        "immortal_realm_profile_required": return "Hồ sơ tu luyện V2 chưa sẵn sàng."
        "immortal_realm_or_body_11_required": return "Cần cảnh giới Tu Vi hoặc Luyện Thể bậc 11."
        "immortal_compatible_main_technique_required": return "Cần Công Pháp Chính Tu cùng môn phái."
        "immortal_main_technique_mastery_stage_3_required": return "Cần Chính Tu cùng môn phái đạt tinh thông bậc 3."
        "human_branch_active_level_7_required": return "Cần kỹ năng Chủ Động Nhân giai đạt cấp 7."
        "human_branch_ultimate_level_4_required": return "Cần Tuyệt Kỹ Nhân giai đạt cấp 4."
        _: return "Chưa đủ điều kiện theo lộ trình học hiện tại."

func _school_seal(school: String) -> Texture2D:
    var index := SectASCharCandidateBridgeV1.SCHOOL_IDS.find(school)
    if index < 0:
        return null
    var icon := AtlasTexture.new()
    icon.atlas = SCHOOL_SEALS
    icon.region = Rect2((index % 4)*64,floori(float(index)/4.0)*64,64,64)
    return icon

func _effect_summary(definition: Dictionary) -> String:
    var effect := str(definition.get("effect",""))
    var names := {
        "damage":"Gây sát thương","burn":"Thiêu đốt","weaken":"Làm suy yếu",
        "fire_combo":"Liên kích hỏa","dash":"Lướt nhanh","poison":"Gây độc",
        "guard":"Hộ thể","heal":"Hồi phục","cleanse":"Thanh tẩy",
        "mobility":"Thân pháp","mark":"Đánh dấu","consume_poison":"Kích độc",
        "slow":"Làm chậm","formation_zone":"Trận địa","summon":"Triệu hồi",
        "passive":"Nội công","innate":"Thiên phú"
    }
    var summary := str(names.get(effect,effect))
    if effect == "damage":
        summary += " "+_format_ui_number(float(definition.get("damage_ratio",0)))+"×"
        summary += " · "+str(definition.get("target_limit",1))+" mục tiêu"
    elif float(definition.get("duration",0)) > 0:
        summary += " · "+_format_ui_number(float(definition.get("duration",0)))+" giây"
    return summary

func _slot_label(slot: String) -> String:
    var names := {
        "basic":"Chiêu cơ bản","active":"Chiêu chủ động","ultimate":"Tuyệt kỹ",
        "mobility":"Thân pháp","passive":"Nội công","innate":"Thiên phú"
    }
    return str(names.get(slot,"Kỹ năng"))

func _format_ui_number(value: float) -> String:
    var formatted := str(snappedf(value,0.1))
    if formatted.ends_with(".0"):
        formatted = formatted.trim_suffix(".0")
    return formatted.replace(".",",")

func _selected_preview_branch(branches: Array[Dictionary]) -> String:
    if branches.is_empty():
        return ""
    for branch in branches:
        if str(branch.get("id","")) == _preview_branch:
            return _preview_branch
    return str(branches[0]["id"])
