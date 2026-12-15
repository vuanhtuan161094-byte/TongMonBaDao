class_name V63CombatHudV1
extends PanelContainer

signal archive_requested
signal preview_gate_toggled(enabled: bool)
signal actor_selection_requested(actor_id: String)

const VFX_SCRIPT = preload("res://src/presentation/p3/v63_original_combat_vfx_v1.gd")
const UI = preload("res://src/presentation/uiux/sect_ui_theme_v1.gd")
const VIS_QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")

var state: SimulationState
var battle: MapBattleV2
var gate_enabled := false
var selected_actor_id := ""
var _rows: VBoxContainer
var _party_rows: Array[Button] = []
var _party_row_actor_ids: Array[String] = []
var _party_caption: Label
var _event_urgent := false
var _boss_name: Label
var _boss_hp: ProgressBar
var _boss_state: Label
var _skills: Label
var _skill_strip: GridContainer
var _skill_slots: Array[Label] = []
var _event: Label
var _gate_button: Button
var _vfx: Control
var _authority_encounter_id := ""
var _compact_live := false
var _details_open := false
var _detail_button: Button
var _archive_button: Button
var _skill_caption: Label
var _warning_style: StyleBoxFlat
var _event_style: StyleBoxFlat

func _ready() -> void:
    add_theme_stylebox_override("panel", _panel_style(Color(0.055,0.075,0.065,0.86), Color("867b59")))
    var column := VBoxContainer.new()
    column.name = "CombatHudColumn"
    column.add_theme_constant_override("separation", 4)
    add_child(column)
    var head := HBoxContainer.new()
    column.add_child(head)
    var title := Label.new()
    title.text = "ĐỘI SĂN"
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title.add_theme_color_override("font_color", Color("e6ce94"))
    title.add_theme_font_size_override("font_size", 19)
    title.add_theme_font_override("font",UI.font_face("title"))
    head.add_child(title)
    _gate_button = Button.new()
    _gate_button.custom_minimum_size = Vector2(104, 30)
    _gate_button.tooltip_text = "Bật hoặc tắt thử nghiệm kỹ năng chiến đấu V6.3. Kỹ năng P2 đã học vẫn tự thi triển; nút này không học kỹ năng hay tự mở khóa phát hành."
    _skin_combat_action(_gate_button,false)
    _gate_button.pressed.connect(_toggle_gate)
    head.add_child(_gate_button)
    _detail_button = Button.new()
    _detail_button.text = "Chi tiết"
    _detail_button.tooltip_text = "Mở thông tin kỹ năng và trạng thái chi tiết."
    _detail_button.custom_minimum_size = Vector2(80,30)
    _skin_combat_action(_detail_button,false)
    _detail_button.pressed.connect(_toggle_details)
    _detail_button.hide()
    head.add_child(_detail_button)
    _boss_name = Label.new()
    _boss_name.add_theme_font_size_override("font_size", 15)
    _boss_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    _boss_name.add_theme_color_override("font_color", Color("f1ad85"))
    column.add_child(_boss_name)
    _boss_hp = ProgressBar.new()
    _boss_hp.custom_minimum_size = Vector2(0, 14)
    _boss_hp.show_percentage = false
    _boss_hp.add_theme_stylebox_override("background",_health_style(Color("4b453d")))
    _boss_hp.add_theme_stylebox_override("fill",_health_style(Color("bb5349")))
    column.add_child(_boss_hp)
    _boss_state = Label.new()
    _boss_state.custom_minimum_size = Vector2(0, 24)
    _boss_state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _boss_state.add_theme_font_size_override("font_size", 12)
    _boss_state.add_theme_color_override("font_color", Color("c7d6cd"))
    column.add_child(_boss_state)
    _party_caption = Label.new()
    _party_caption.text = "ĐỆ TỬ · Chạm để chọn"
    _party_caption.tooltip_text = "Chọn đệ tử trên bản đồ hoặc trong danh sách để xem trạng thái thật."
    _party_caption.add_theme_font_size_override("font_size", 12)
    _party_caption.add_theme_color_override("font_color", Color("e6ce94"))
    column.add_child(_party_caption)
    _rows = VBoxContainer.new()
    _rows.add_theme_constant_override("separation", 1)
    column.add_child(_rows)
    _skills = Label.new()
    _skills.custom_minimum_size = Vector2(0, 48)
    _skills.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _skills.add_theme_font_size_override("font_size", 11)
    _skills.add_theme_color_override("font_color", Color("f0ead7"))
    column.add_child(_skills)
    # Status display only: the combat engine still owns all casts.
    _skill_caption = Label.new()
    _skill_caption.name = "FG07SkillCaption"
    _skill_caption.add_theme_font_size_override("font_size",12)
    _skill_caption.add_theme_color_override("font_color",Color("e6ce94"))
    _skill_caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    column.add_child(_skill_caption)
    _skill_caption.hide()
    _skill_strip = GridContainer.new()
    _skill_strip.columns = 1
    _skill_strip.name = "LiveSkillCooldowns"
    _skill_strip.add_theme_constant_override("h_separation",4)
    _skill_strip.add_theme_constant_override("v_separation",4)
    column.add_child(_skill_strip)
    for i in range(5):
        var slot := PanelContainer.new()
        slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        slot.custom_minimum_size = Vector2(140,30)
        var skin := _panel_style(Color("253a2c"),Color("7e8c68"))
        skin.set_content_margin(SIDE_LEFT,6)
        skin.set_content_margin(SIDE_RIGHT,6)
        skin.set_content_margin(SIDE_TOP,3)
        skin.set_content_margin(SIDE_BOTTOM,3)
        slot.add_theme_stylebox_override("panel",skin)
        var info := Label.new()
        info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        info.clip_text = true
        info.add_theme_font_size_override("font_size",12)
        info.add_theme_color_override("font_color",Color("f2eacb"))
        info.add_theme_font_override("font",UI.font_face("strong"))
        slot.add_child(info)
        _skill_strip.add_child(slot)
        _skill_slots.append(info)
    _skill_strip.hide()
    _event = Label.new()
    _event.custom_minimum_size = Vector2(0, 46)
    _event.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _event.add_theme_font_size_override("font_size", 12)
    _event.add_theme_color_override("font_color", Color("f1ad85"))
    _warning_style = _panel_style(Color("522d23"),Color("e4a36a"))
    _warning_style.content_margin_top = 4
    _warning_style.content_margin_bottom = 4
    _event_style = _panel_style(Color("1d342b"),Color("526e60"))
    _event_style.content_margin_top = 3
    _event_style.content_margin_bottom = 3
    _event.add_theme_stylebox_override("normal",_event_style)
    column.add_child(_event)
    var archive := Button.new()
    archive.text = "Tàng Kinh Các · Kỹ năng"
    _skin_combat_action(archive,true)
    archive.tooltip_text = "Mở Tàng Kinh Các và kỹ năng của đệ tử."
    archive.custom_minimum_size = Vector2(0, 34)
    archive.pressed.connect(func() -> void: archive_requested.emit())
    column.add_child(archive)
    _archive_button = archive
    _vfx = VFX_SCRIPT.new()
    _vfx.name = "OriginalCombatVFX"
    _vfx.custom_minimum_size = Vector2(52, 52)
    _vfx.mouse_filter = Control.MOUSE_FILTER_IGNORE
    column.add_child(_vfx)
    _render()

# FG08: keep utility controls consistent with the compact roster. No
# change to preview gate, archive commands, cooldowns or combat authority.
func _skin_combat_action(button: Button,primary: bool) -> void:
    var normal := _panel_style(Color("c9a763") if primary else Color("214039"),Color("a38b58") if primary else Color("58796e"))
    var hover := _panel_style(Color("e1c58f") if primary else Color("315e51"),Color("e1c58f"))
    var pressed := _panel_style(Color("b18d4b") if primary else Color("172d28"),Color("e1c58f"))
    for skin in [normal,hover,pressed]:
        skin.set_corner_radius_all(5)
        skin.content_margin_left = 7
        skin.content_margin_right = 7
        skin.content_margin_top = 3
        skin.content_margin_bottom = 3
    button.add_theme_stylebox_override("normal",normal)
    button.add_theme_stylebox_override("hover",hover)
    button.add_theme_stylebox_override("pressed",pressed)
    button.add_theme_font_override("font",UI.font_face("strong"))
    button.add_theme_font_size_override("font_size",13)
    var ink := Color("182b25") if primary else Color("f0ead7")
    button.add_theme_color_override("font_color",ink)
    button.add_theme_color_override("font_hover_color",ink)
    button.add_theme_color_override("font_pressed_color",ink)
    button.clip_text = true

func set_compact_live(enabled: bool) -> void:
    _compact_live = enabled
    _details_open = false
    _render()

func _toggle_details() -> void:
    _details_open = not _details_open
    _render()

func _apply_compact_visibility() -> void:
    if _detail_button == null:
        return
    var expanded := not _compact_live or _details_open
    _detail_button.visible = _compact_live
    _detail_button.text = "Thu gọn" if _details_open else "Chi tiết"
    _gate_button.visible = expanded
    _archive_button.visible = expanded
    _vfx.visible = expanded
    if not expanded:
        _skills.hide()
    if _compact_live:
        # Reset only height after container visibility changes; keep readable width.
        # Actual phase, HP and imminent warning remain visible in compact HUD.
        _boss_state.visible = expanded or (battle != null and _boss_hp.visible)
        _event.visible = expanded or _event_urgent
        _event.custom_minimum_size.y = 44.0 if _event_urgent else (34.0 if not expanded else 46.0)
        size = Vector2(224,1)
    else:
        _boss_state.show()
        _event.show()
        _event.custom_minimum_size.y = 46.0

func set_authority(authoritative_state: SimulationState, snapshot: MapBattleV2,
        preview_enabled: bool, preferred_actor_id: String = "") -> void:
    var next_encounter_id := snapshot.encounter_id if snapshot != null else ""
    if next_encounter_id != _authority_encounter_id:
        _authority_encounter_id = next_encounter_id
        selected_actor_id = ""
    state = authoritative_state
    battle = snapshot
    if battle != null and (selected_actor_id.is_empty() or not battle.actors.has(selected_actor_id)):
        var preferred_actor: Dictionary = battle.actors.get(preferred_actor_id,{})
        if str(preferred_actor.get("side","")) == "disciple":
            selected_actor_id = preferred_actor_id
    gate_enabled = preview_enabled
    _gate_button.text = "V6.3: Bật" if gate_enabled else "V6.3: Tắt"
    _render()
    if _vfx != null:
        _vfx.call("consume_battle_events", snapshot)

func _toggle_gate() -> void:
    gate_enabled = not gate_enabled
    _gate_button.text = "V6.3: Bật" if gate_enabled else "V6.3: Tắt"
    preview_gate_toggled.emit(gate_enabled)

func _select_actor(actor_id: String) -> void:
    selected_actor_id = actor_id
    _render()
    actor_selection_requested.emit(actor_id)

func inspect_actor(actor_id: String) -> bool:
    if battle == null:
        return false
    var actor: Dictionary = battle.actors.get(actor_id,{})
    if str(actor.get("side","")) != "disciple":
        return false
    selected_actor_id = actor_id
    _render()
    return true

func _render() -> void:
    if _rows == null:
        return
    _ensure_party_rows()
    if battle == null:
        _hide_party_rows()
        _boss_name.text = "Chờ trận Combat V2"
        _boss_hp.value = 0
        _boss_hp.hide()
        _event_urgent = false
        _party_caption.text = "ĐỆ TỬ · 0"
        _boss_state.text = "Boss, phase và telegraph sẽ đọc từ trận đã lưu."
        _skills.text = "Chưa có snapshot chiến đấu."
        _skills.show()
        _skill_strip.hide()
        _skill_caption.hide()
        _event.text = ""
        _apply_compact_visibility()
        return
    var boss_actor: Dictionary = {}
    var leader_actor: Dictionary = {}
    var ranked = preload("res://src/simulation/combat/pve_ranked_actions_v1.gd")
    var party_ids: Array[String] = []
    for raw_id in battle.actors.keys():
        var actor: Dictionary = battle.actors[raw_id]
        if str(actor.get("side", "")) == "monster" and not str(actor.get("v63_boss_id", "")).is_empty():
            boss_actor = actor
        elif ranked.enabled(actor) and float(actor.get("hp",0.0))>0.0:
            leader_actor = actor
        elif str(actor.get("side", "")) == "disciple":
            party_ids.append(str(raw_id))
    party_ids.sort()
    if boss_actor.is_empty():
        boss_actor = leader_actor
    if boss_actor.is_empty():
        _boss_name.text = "Đối thủ · %d còn sống" % battle._count_alive("monster")
        _boss_hp.hide()
        _boss_state.text = "Thời gian săn: %.1f giây · %s" % [battle.now,"Đang giao chiến" if battle.active else "Đã kết thúc"]
    else:
        var boss_id := str(boss_actor.get("v63_boss_id", ""))
        var definition := V63HumanSkillCombatSystem.boss_definition(boss_id)
        var boss_display_name := str(definition.get("name_vi","")).strip_edges()
        if boss_display_name.is_empty():
            boss_display_name = str(definition.get("name",definition.get("display_name",boss_id))).strip_edges()
        if boss_id.is_empty() and ranked.enabled(boss_actor):
            var profile: Dictionary = ranked.definition(boss_actor)
            boss_display_name = str(profile.get("name",_combat_event_actor_name(str(boss_actor["id"]))))
        _boss_name.text = ("Thủ lĩnh · " if boss_id.is_empty() else "Boss · ")+boss_display_name
        _boss_hp.show()
        _boss_hp.max_value = maxf(1.0, float(boss_actor.get("max_hp", 1.0)))
        _boss_hp.value = maxf(0.0, float(boss_actor.get("hp", 0.0)))
        var phase := int(boss_actor.get("v63_boss_phase", 1))
        var counter := ""
        var window: Dictionary = boss_actor.get("v63_boss_counter_window", {})
        if not window.is_empty():
            counter = " · phản kích mở"
        _boss_state.text = "HP %.0f / %.0f · Phase %d%s · %.1fs" % [
            _boss_hp.value, _boss_hp.max_value, phase, counter, battle.now]
        if ranked.enabled(boss_actor):
            var remaining := float(boss_actor.get("pvf04_stagger_until",-1.0))-battle.now
            if boss_id.is_empty():
                var empowered: bool = bool(boss_actor.get("pvf04_phase_pending",false)) or not bool(boss_actor.get("pvf04_once",{}).is_empty())
                _boss_state.text = "HP %.0f / %.0f · %s" % [_boss_hp.value,_boss_hp.max_value,"Cường hóa" if empowered else "Thường"]
            if remaining>0.0:
                _boss_state.text += " · Phá thế %.1fs"%remaining
    _boss_name.tooltip_text = _boss_name.text
    _boss_state.tooltip_text = _boss_state.text
    if not party_ids.has(selected_actor_id):
        selected_actor_id = party_ids[0] if not party_ids.is_empty() else ""
    # Reuse the six rows; show the page containing the inspected actor.
    var page_start := maxi(0,floori(float(party_ids.find(selected_actor_id))/6.0)*6)
    var visible_row_count := mini(6,party_ids.size()-page_start)
    _party_caption.text = "ĐỆ TỬ %d–%d / %d" % [page_start+1,page_start+visible_row_count,party_ids.size()] if party_ids.size()>6 else "ĐỆ TỬ · %d" % party_ids.size()
    for row_index in range(_party_rows.size()):
        var row := _party_rows[row_index]
        if row_index >= visible_row_count:
            _party_row_actor_ids[row_index] = ""
            row.hide()
            continue
        var actor_id := party_ids[page_start+row_index]
        var actor: Dictionary = battle.actors[actor_id]
        var actor_state: DiscipleState = null
        if state != null and state.disciples.has(StringName(actor_id)):
            actor_state = state.disciples[StringName(actor_id)]
        var display_name: String = actor_id
        if actor_state != null:
            display_name = actor_state.display_name
        var hp := float(actor.get("hp", 0.0))
        var max_hp := maxf(1.0, float(actor.get("max_hp", 1.0)))
        var injury_text := " · Thương %d" % actor_state.injury_level if actor_state != null and actor_state.injury_level > 0 else ""
        var ratio := clampf(hp/max_hp,0.0,1.0)
        var condition := " · Gục" if hp <= 0.0 else injury_text
        row.tooltip_text = "%s · HP %.0f/%.0f%s" % [display_name,hp,max_hp,condition]
        row.text = "%s · %.0f%%%s" % [display_name,ratio*100.0,condition] if _compact_live else "%s  %.0f/%.0f%s" % [display_name,hp,max_hp,condition]
        row.icon = SectASCharCandidateBridgeV1.preview_texture_for_disciple(actor_state) if actor_state != null else null
        var health := row.get_node_or_null("LiveHP") as ProgressBar
        if health != null:
            health.max_value = max_hp
            health.value = clampf(hp,0.0,max_hp)
            var fill := health.get_theme_stylebox("fill") as StyleBoxFlat
            if fill != null:
                fill.bg_color = Color("c45c4c") if ratio < 0.30 else (Color("d6ad65") if ratio < 0.72 else Color("70bd7d"))
        # VIS-03: canonical source-only quality in the existing combat HUD.
        if actor_state != null:
            VIS_QUALITY.apply_button(row, str(actor_state.disciple_quality))
        else:
            row.remove_theme_color_override("font_color")
            row.remove_theme_color_override("font_hover_color")
        _party_row_actor_ids[row_index] = actor_id
        row.button_pressed = actor_id == selected_actor_id
        row.show()
    _render_skills()
    _event.text = _latest_event_text()
    _event.tooltip_text = _event.text
    _event.add_theme_color_override("font_color",Color("ffd4aa") if _event_urgent else Color("e6d5ad"))
    _event.add_theme_stylebox_override("normal",_warning_style if _event_urgent else _event_style)
    _apply_compact_visibility()

func _ensure_party_rows() -> void:
    while _party_rows.size() < 6:
        var row_index := _party_rows.size()
        var row := Button.new()
        row.custom_minimum_size = Vector2(0, 34)
        row.toggle_mode = true
        row.clip_text = true
        row.clip_contents = true
        row.expand_icon = true
        row.add_theme_constant_override("icon_max_width",29)
        row.add_theme_font_override("font",UI.font_face("body"))
        var health := ProgressBar.new()
        health.name = "LiveHP"
        health.mouse_filter = Control.MOUSE_FILTER_IGNORE
        health.show_percentage = false
        row.add_child(health)
        health.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
        health.offset_left = 34
        health.offset_right = -5
        health.offset_top = -8
        health.offset_bottom = -3
        health.add_theme_stylebox_override("background",_health_style(Color("4b453d")))
        health.add_theme_stylebox_override("fill",_health_style(Color("5eab61")))
        row.alignment = HORIZONTAL_ALIGNMENT_LEFT
        row.add_theme_font_size_override("font_size", 12)
        for style_name in ["normal","hover","pressed"]:
            var selected: bool = str(style_name) != "normal"
            var row_style := _panel_style(Color("374a32") if selected else Color("172820"),Color("c6a873") if selected else Color("43564a"))
            row_style.content_margin_left = 5
            row_style.content_margin_right = 5
            row_style.content_margin_top = 1
            row_style.content_margin_bottom = 7
            row.add_theme_stylebox_override(style_name,row_style)
        row.pressed.connect(_select_party_row.bind(row_index))
        _rows.add_child(row)
        _party_rows.append(row)
        _party_row_actor_ids.append("")

func _hide_party_rows() -> void:
    for row_index in range(_party_rows.size()):
        _party_row_actor_ids[row_index] = ""
        _party_rows[row_index].hide()

func _select_party_row(row_index: int) -> void:
    if row_index < 0 or row_index >= _party_row_actor_ids.size():
        return
    var actor_id := _party_row_actor_ids[row_index]
    if not actor_id.is_empty():
        _select_actor(actor_id)

func _render_skills() -> void:
    _skills.show()
    _skill_caption.hide()
    _skill_strip.hide()
    for info in _skill_slots:
        info.get_parent().hide()
    if battle == null or not battle.actors.has(selected_actor_id):
        _skills.text = "Chọn thành viên để xem kỹ năng / mastery."
        return
    var actor: Dictionary = battle.actors[selected_actor_id]
    var p2_loadout: Array = actor.get("skill_loadout", [])
    var loadout: Array = actor.get("v63_skill_loadout", [])
    var display_name := selected_actor_id
    if state != null and state.disciples.has(StringName(selected_actor_id)):
        display_name = state.disciples[StringName(selected_actor_id)].display_name
    var lines: Array[String] = ["Kỹ năng · %s" % display_name]
    var slot_index := 0
    for raw_id in p2_loadout.slice(0, 5):
        var p2_id := str(raw_id)
        var p2_definition: Dictionary = CombatSkillSystem.SKILLS.get(p2_id,{})
        if p2_definition.is_empty():
            continue
        var p2_ready := float(actor.get("skill_ready",{}).get(p2_id,0.0))
        var p2_status := "hồi %.1fs" % maxf(0.0,p2_ready-battle.now) if p2_ready > battle.now else "sẵn sàng"
        var p2_name := str(p2_definition.get("name",p2_id))
        lines.append("Tự thi triển · %s · %s" % [p2_name,p2_status])
        var info := _skill_slots[slot_index]
        info.text = p2_name+" · "+p2_status
        info.add_theme_color_override("font_color",Color("b7d6a0") if p2_ready <= battle.now else Color("e5d1a5"))
        info.tooltip_text = "Tự thi triển · "+p2_name+" · "+p2_status
        info.get_parent().show()
        slot_index += 1
    for raw_id in loadout.slice(0, maxi(0,5-slot_index)):
        var skill_id := str(raw_id)
        var definition := V63HumanSkillCombatSystem.skill_definition(skill_id)
        var name := str(definition.get("name_vi", definition.get("display_name", skill_id)))
        var ready := float(actor.get("v63_skill_ready", {}).get(skill_id, 0.0))
        lines.append("• %s%s" % [name, " · hồi %.1fs" % maxf(0.0, ready - battle.now) if ready > battle.now else " · sẵn sàng"])
        var info := _skill_slots[slot_index]
        var cooldown := maxf(0.0,ready-battle.now)
        info.text = name+" · "+("%.1fs" % cooldown if cooldown > 0.0 else "Sẵn sàng")
        info.add_theme_color_override("font_color",Color("b7d6a0") if cooldown <= 0.0 else Color("e5d1a5"))
        info.tooltip_text = name+" · "+("Hồi %.1fs" % cooldown if cooldown > 0.0 else "Sẵn sàng")
        info.get_parent().show()
        slot_index += 1
    if slot_index == 0 and p2_loadout.is_empty():
        lines.append("Chưa học kỹ năng P2; đệ tử vẫn đánh thường.")
    if slot_index == 0 or not p2_loadout.is_empty():
        lines.append("V6.3 thử nghiệm: "+("bật" if gate_enabled else "tắt"))
    if slot_index > 0 and not p2_loadout.is_empty():
        lines.append("Đã trang bị %d kỹ năng nâng cao." % slot_index)
    _skills.text = "\n".join(lines)
    _skills.tooltip_text = _skills.text
    if slot_index > 0:
        _skills.hide()
        _skill_caption.text = "Chiêu thức · "+display_name
        _skill_caption.tooltip_text = _skills.text
        _skill_caption.show()
        _skill_strip.show()

func _latest_event_text() -> String:
    _event_urgent = false
    if battle == null:
        return ""
    var tactical = preload("res://src/simulation/combat/pve_tactical_v1.gd")
    for row in tactical.packets(battle):
        if not bool(row["primary"]):
            continue
        _event_urgent = true
        var shape := str(row["shape"])
        var mode := "Né vùng đỏ" if shape in tactical.AREA_SHAPES else ("Đạn đang bay" if shape=="flight" else ("Khóa mục tiêu" if shape in ["single","dash_single","projectile"] else "Chiêu hỗ trợ"))
        var remain := maxf(0.0,float(row["release_at"])-battle.now)
        var detail := "%s · %.1fs"%[mode,remain]
        if int(row["total"])>1:
            detail += " · Nhịp %d/%d"%[int(row["packet"]),int(row["total"])]
        if int(row["break_required"])>0:
            detail += " · Phá thế %d/%d"%[int(row["break_score"]),int(row["break_required"])]
        return str(row["name"])+"\n"+detail
    for cast_value in battle.pending_casts:
        if not (cast_value is Dictionary):
            continue
        var cast: Dictionary = cast_value
        var caster: Dictionary = battle.actors.get(str(cast.get("caster","")),{})
        if str(caster.get("side","")) == "monster" and cast.has("center") and cast.has("radius") and float(cast.get("ready",0.0)) > battle.now:
            _event_urgent = true
            return "%s · Báo chiêu diện rộng\nCòn %.1fs · tránh vùng đỏ" % [
                _combat_event_actor_name(str(cast.get("caster",""))),float(cast["ready"])-battle.now]
    var last_hit: Dictionary = {}
    var incoming_hit: Dictionary = {}
    for index in range(battle.events.size()-1,maxi(-1,battle.events.size()-100),-1):
        var event: Dictionary = battle.events[index]
        if battle.now-float(event.get("time",battle.now)) > 3.0:
            break
        if str(event.get("type","")) != "hit" or float(event.get("damage",0.0)) <= 0.0:
            continue
        if last_hit.is_empty():
            last_hit = event
        var victim: Dictionary = battle.actors.get(str(event.get("target","")),{})
        if str(victim.get("side","")) == "disciple" and incoming_hit.is_empty():
            incoming_hit = event
    var hit: Dictionary = incoming_hit if not incoming_hit.is_empty() else last_hit
    if not hit.is_empty():
        var action := str(hit.get("kind","basic"))
        var skill_id := str(hit.get("skill_id",""))
        var action_name := "Đánh thường" if action in ["basic","basic_followup"] else ("Độc / thiêu đốt" if action in ["dot","v63_poison"] else ("Chiêu diện rộng" if action in ["area_slam","area_burst"] else "Kỹ năng"))
        if not skill_id.is_empty():
            var definition: Dictionary = CombatSkillSystem.SKILLS.get(skill_id,{})
            if definition.is_empty():
                definition = V63HumanSkillCombatSystem.skill_definition(skill_id)
            action_name = str(definition.get("name_vi",definition.get("name",definition.get("display_name",action_name))))
        return "%s → %s\n%s · −%.1f HP%s" % [_combat_event_actor_name(str(hit.get("attacker",""))),
            _combat_event_actor_name(str(hit.get("target",""))),action_name,float(hit.get("damage",0.0)),
            " · Bạo kích" if bool(hit.get("critical",false)) else ""]
    for index in range(battle.events.size() - 1, maxi(-1, battle.events.size() - 60), -1):
        var event: Dictionary = battle.events[index]
        var kind := str(event.get("type", ""))
        if kind == "telegraph":
            continue
        if kind == "v63_boss_phase":
            return "BOSS ĐỔI PHASE · phase %d · HP %.0f%%" % [int(event.get("phase", 1)), float(event.get("hp_ratio", 0.0)) * 100.0]
        if kind == "boss_counter_hit":
            return "PHẢN KÍCH TRÚNG · %s" % str(event.get("skill_id", "Combat V2"))
        if kind in ["v63_skill_hit", "skill_cast"]:
            return "KỸ NĂNG THẬT · %s" % str(event.get("skill_id", "Combat V2"))
        if kind == "status_applied":
            var status_id := str(event.get("status",""))
            var status_names := {
                "burn":"Thiêu đốt","weaken":"Suy yếu","guard":"Hộ thể",
                "capacity_shield":"Lá chắn"
            }
            return "HIỆU ỨNG · %s → %s" % [
                str(status_names.get(status_id,"Trạng thái")),
                _combat_event_actor_name(str(event.get("target","")))
            ]
    return "Đang săn quái · %d đòn đã thực hiện" % battle.actions if battle.active else "Phiên săn đã kết thúc"

func _combat_event_actor_name(actor_id: String) -> String:
    if battle == null or actor_id.is_empty() or not battle.actors.has(actor_id):
        return "mục tiêu"
    if state != null and state.disciples.has(StringName(actor_id)):
        var disciple: DiscipleState = state.disciples[StringName(actor_id)]
        if not disciple.display_name.strip_edges().is_empty():
            return disciple.display_name
    var actor: Dictionary = battle.actors[actor_id]
    var authored_name := str(actor.get("display_name",actor.get("name",""))).strip_edges()
    if not authored_name.is_empty():
        return authored_name
    var boss_id := str(actor.get("v63_boss_id",""))
    if not boss_id.is_empty():
        var boss := V63HumanSkillCombatSystem.boss_definition(boss_id)
        var boss_name := str(boss.get("name_vi",boss.get("name",boss.get("display_name","")))).strip_edges()
        if not boss_name.is_empty():
            return boss_name
    var species_id := str(actor.get("species_id",""))
    if not species_id.is_empty() and MonsterCatalogueV2.SPECIES.has(species_id):
        return str(MonsterCatalogueV2.SPECIES[species_id].get("name","Quái"))
    return "đối thủ" if str(actor.get("side","")) == "monster" else "đệ tử"

func _health_style(fill: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.set_corner_radius_all(2)
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
        style.set_content_margin(side,0)
    return style

func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = border
    style.set_border_width_all(1)
    style.set_corner_radius_all(6)
    style.content_margin_left = 9
    style.content_margin_right = 9
    style.content_margin_top = 7
    style.content_margin_bottom = 7
    return style
