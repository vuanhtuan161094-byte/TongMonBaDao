extends Control

signal close_requested

const TEST_SEED := 1323232

var state: SimulationState
var scheduler: SimulationScheduler
var initial_state_override: SimulationState
var archive_preview_overrides: Dictionary = {}
var techniques := TechniqueSystem.new()
var roots := SpiritualRootSystem.new()
var archive_warehouse := WarehouseSystem.new()
var archive_codices: Array[Dictionary] = []
var codex_display_names: Dictionary = {}
var archive_drop_profiles_available := false
var learning_techniques: Array[Dictionary] = []
var technique_display_names: Dictionary = {}
var disciple_ids: Array[StringName] = []
var disciple_index := 0
var archive_codex_index := 0
var learning_technique_index := 0
var tick_accumulator := 0.0
var selected_technique_id: StringName = &"duong_khi_quyet"
var learning_preview_overrides: Dictionary = {}
var external_scheduler_mode := false
var _external_refresh_accumulator := 0.0
var status_text := ""

var technique_gacha_button: Button
var technique_next_button: Button
var technique_archive_button: Button
var technique_sell_button: Button
var technique_craft_button: Button
var technique_learn_button: Button
var technique_activate_button: Button
var technique_upgrade_button: Button
var summary_label: Label
var disciple_label: Label
var technique_label: Label
var warehouse_label: Label
var status_label: Label
var archive_label: Label
var archive_manual_button: Button
var archive_restore_button: Button
var archive_research_button: Button
var archive_codex_button: Button
var learning_label: Label
var learning_next_button: Button
var learning_start_button: Button
var learning_cancel_button: Button
var learning_main_button: Button
var learning_aux_1_button: Button
var learning_aux_2_button: Button
var learning_system := V63LearningSystem.new()
var content_scroll: ScrollContainer
var sections_grid: GridContainer
var lore_overlay: Control

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    state = initial_state_override if initial_state_override != null else P23Factory.create_state(TEST_SEED)
    scheduler = null if external_scheduler_mode else SimulationScheduler.new(state)
    if scheduler != null:
        scheduler.v63_preview_overrides = learning_preview_overrides.duplicate(true)
    archive_codices = V63SectArchiveSystem.codices()
    for codex in archive_codices:
        codex_display_names[str(codex.get("id", ""))] = str(codex.get("name", "Bí Kíp"))
    var archive_catalogue := V63SectArchiveSystem.load_catalogue()
    archive_drop_profiles_available = bool(archive_catalogue.get("ok",false)) \
        and not archive_catalogue.get("data",{}).get("drop_profiles",[]).is_empty()
    learning_techniques = V63LearningSystem.techniques()
    for info in learning_techniques:
        technique_display_names[str(info.get("id", ""))] = str(info.get("name", "Công Pháp"))
    for technique_id in TechniqueSystem.TECHNIQUES.keys():
        technique_display_names[str(technique_id)] = str(TechniqueSystem.TECHNIQUES[technique_id].get("name", "Công Pháp"))
    for index in range(archive_codices.size()):
        if bool(archive_codices[index].get("archivable",false)):
            archive_codex_index = index
            break
    _refresh_disciple_ids()
    _build_ui()
    _refresh_ui()

func _process(delta: float) -> void:
    if external_scheduler_mode:
        _external_refresh_accumulator += delta
        if _external_refresh_accumulator >= 0.18:
            _external_refresh_accumulator = 0.0
            _refresh_ui()
        return
    tick_accumulator += delta
    if tick_accumulator >= 0.18:
        tick_accumulator = 0.0
        scheduler.step()
        _refresh_ui()

func _build_ui() -> void:
    theme = _build_screen_theme()
    var background := ColorRect.new()
    background.color = Color("08110d")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 14)
    margin.add_theme_constant_override("margin_right", 14)
    margin.add_theme_constant_override("margin_top", 18)
    margin.add_theme_constant_override("margin_bottom", 18)
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(margin)

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 10)
    margin.add_child(column)

    var header := HBoxContainer.new()
    header.add_theme_constant_override("separation", 12)
    column.add_child(header)
    var title := Label.new()
    title.text = "TÔNG MÔN BÁ ĐẠO  ·  CÔNG PHÁP"
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title.add_theme_color_override("font_color", Color("f1d58a"))
    title.add_theme_font_size_override("font_size", 23)
    header.add_child(title)
    if external_scheduler_mode:
        var close := Button.new()
        close.text = "Trở lại trận"
        close.custom_minimum_size = Vector2(150, 44)
        close.pressed.connect(func() -> void: close_requested.emit())
        header.add_child(close)

    var summary_box := _make_panel_box(column)
    summary_label = Label.new()
    summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    summary_label.add_theme_color_override("font_color", Color("e4eadf"))
    summary_box.add_child(summary_label)

    content_scroll = ScrollContainer.new()
    content_scroll.name = "P23ContentScroll"
    content_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    content_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    column.add_child(content_scroll)

    sections_grid = GridContainer.new()
    sections_grid.name = "P23SectionsGrid"
    _update_sections_grid_columns()
    sections_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sections_grid.add_theme_constant_override("h_separation", 12)
    sections_grid.add_theme_constant_override("v_separation", 10)
    content_scroll.add_child(sections_grid)
    get_viewport().size_changed.connect(_update_sections_grid_columns)

    var technique_section := _make_section(sections_grid, "CÔNG PHÁP & KHO")
    var action_row := _make_action_flow(technique_section)
    for data in [
        ["Gacha 100 linh thạch", "gacha"],
        ["Chọn CP kế", "next_technique"],
        ["Lưu Tàng Kinh Các", "archive"],
        ["Bán quyển", "sell"],
        ["Ghép mảnh", "craft"]
    ]:
        var button := Button.new()
        button.text = str(data[0])
        button.pressed.connect(_action.bind(str(data[1])))
        _prepare_action_button(button)
        action_row.add_child(button)
        match str(data[1]):
            "gacha": technique_gacha_button = button
            "next_technique": technique_next_button = button
            "archive": technique_archive_button = button
            "sell": technique_sell_button = button
            "craft": technique_craft_button = button

    warehouse_label = Label.new()
    warehouse_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    technique_section.add_child(warehouse_label)

    var archive_section := _make_section(sections_grid, "TÀNG KINH CÁC")
    archive_label = Label.new()
    archive_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    archive_section.add_child(archive_label)
    var archive_actions := _make_action_flow(archive_section)
    var lore_button := Button.new()
    lore_button.name = "SkillLoreOpen"
    lore_button.text = "Thần Thông Chí"
    lore_button.pressed.connect(_open_skill_lore)
    _prepare_action_button(lore_button)
    archive_actions.add_child(lore_button)
    archive_codex_button = Button.new()
    archive_codex_button.text = "Chọn Bí Kíp kế"
    archive_codex_button.pressed.connect(_next_archive_codex)
    _prepare_action_button(archive_codex_button)
    archive_actions.add_child(archive_codex_button)
    archive_manual_button = Button.new()
    archive_manual_button.text = "Lưu bản hoàn chỉnh"
    archive_manual_button.pressed.connect(_archive_action.bind("archive"))
    _prepare_action_button(archive_manual_button)
    archive_actions.add_child(archive_manual_button)
    archive_restore_button = Button.new()
    archive_restore_button.text = "Chỉnh lý từ tàn quyển"
    archive_restore_button.pressed.connect(_archive_action.bind("restore"))
    _prepare_action_button(archive_restore_button)
    archive_actions.add_child(archive_restore_button)
    archive_research_button = Button.new()
    archive_research_button.text = "Hiến bản trùng nghiên cứu"
    archive_research_button.pressed.connect(_archive_action.bind("research"))
    _prepare_action_button(archive_research_button)
    archive_actions.add_child(archive_research_button)

    var learning_section := _make_section(sections_grid, "NGHIÊN TU CÔNG PHÁP")
    learning_label = Label.new()
    learning_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    learning_section.add_child(learning_label)
    var learning_actions := _make_action_flow(learning_section)
    learning_next_button = Button.new()
    learning_next_button.text = "Chọn Công Pháp kế"
    learning_next_button.pressed.connect(_next_learning_technique)
    _prepare_action_button(learning_next_button)
    learning_actions.add_child(learning_next_button)
    learning_start_button = Button.new()
    learning_start_button.text = "Bắt đầu nghiên tu"
    learning_start_button.pressed.connect(_start_learning)
    _prepare_action_button(learning_start_button)
    learning_actions.add_child(learning_start_button)
    learning_cancel_button = Button.new()
    learning_cancel_button.text = "Hủy nghiên tu"
    learning_cancel_button.pressed.connect(_cancel_learning)
    _prepare_action_button(learning_cancel_button)
    learning_actions.add_child(learning_cancel_button)
    var loadout_actions := _make_action_flow(learning_section)
    learning_main_button = Button.new()
    learning_main_button.text = "Đặt Chủ Tu"
    learning_main_button.pressed.connect(_equip_learning.bind("main"))
    _prepare_action_button(learning_main_button)
    loadout_actions.add_child(learning_main_button)
    learning_aux_1_button = Button.new()
    learning_aux_1_button.text = "Đặt Phụ Tu 1"
    learning_aux_1_button.pressed.connect(_equip_learning.bind("aux_1"))
    _prepare_action_button(learning_aux_1_button)
    loadout_actions.add_child(learning_aux_1_button)
    learning_aux_2_button = Button.new()
    learning_aux_2_button.text = "Đặt Phụ Tu 2"
    learning_aux_2_button.pressed.connect(_equip_learning.bind("aux_2"))
    _prepare_action_button(learning_aux_2_button)
    loadout_actions.add_child(learning_aux_2_button)

    var disciple_section := _make_section(sections_grid, "ĐỆ TỬ & CÔNG PHÁP ĐÃ HỌC")
    var disciple_row := _make_action_flow(disciple_section)
    disciple_label = Label.new()
    disciple_label.custom_minimum_size.x = 130
    disciple_row.add_child(disciple_label)
    var next_disciple := Button.new()
    next_disciple.text = "Đổi đệ tử"
    next_disciple.pressed.connect(_next_disciple)
    _prepare_action_button(next_disciple)
    disciple_row.add_child(next_disciple)
    technique_learn_button = Button.new()
    technique_learn_button.text = "Học CP đang chọn"
    technique_learn_button.pressed.connect(_action.bind("learn"))
    _prepare_action_button(technique_learn_button)
    disciple_row.add_child(technique_learn_button)
    technique_activate_button = Button.new()
    technique_activate_button.text = "Dùng CP đang chọn"
    technique_activate_button.pressed.connect(_action.bind("activate"))
    _prepare_action_button(technique_activate_button)
    disciple_row.add_child(technique_activate_button)
    technique_upgrade_button = Button.new()
    technique_upgrade_button.text = "Nâng cấp CP"
    technique_upgrade_button.pressed.connect(_action.bind("upgrade"))
    _prepare_action_button(technique_upgrade_button)
    disciple_row.add_child(technique_upgrade_button)

    technique_label = Label.new()
    technique_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    technique_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
    disciple_section.add_child(technique_label)

    status_label = Label.new()
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_label.custom_minimum_size.y = 30
    status_label.add_theme_color_override("font_color", Color("e8c979"))
    column.add_child(status_label)

func _build_screen_theme() -> Theme:
    var screen_theme := Theme.new()
    screen_theme.set_color("font_color", "Label", Color("dce6dc"))
    screen_theme.set_color("font_color", "Button", Color("edf3e8"))
    screen_theme.set_color("font_hover_color", "Button", Color("fff2c2"))
    screen_theme.set_color("font_pressed_color", "Button", Color("fff7df"))
    screen_theme.set_color("font_disabled_color", "Button", Color("9eafa0"))
    screen_theme.set_font_size("font_size", "Label", 15)
    screen_theme.set_font_size("font_size", "Button", 15)
    screen_theme.set_stylebox("normal", "Button", _button_style(Color("20372a"), Color("58714f")))
    screen_theme.set_stylebox("hover", "Button", _button_style(Color("2a4935"), Color("88a16c")))
    screen_theme.set_stylebox("pressed", "Button", _button_style(Color("17291f"), Color("c0a65f")))
    screen_theme.set_stylebox("disabled", "Button", _button_style(Color("19241d"), Color("394b3d")))
    return screen_theme

func _button_style(fill: Color, edge: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = edge
    style.set_border_width_all(1)
    style.set_corner_radius_all(6)
    style.content_margin_left = 11.0
    style.content_margin_right = 11.0
    style.content_margin_top = 8.0
    style.content_margin_bottom = 8.0
    return style

func _panel_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color("111f17")
    style.border_color = Color("374f3a")
    style.set_border_width_all(1)
    style.set_corner_radius_all(8)
    return style

func _make_panel_box(parent: Control) -> VBoxContainer:
    var panel := PanelContainer.new()
    panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    panel.add_theme_stylebox_override("panel", _panel_style())
    parent.add_child(panel)
    var inset := MarginContainer.new()
    inset.add_theme_constant_override("margin_left", 12)
    inset.add_theme_constant_override("margin_right", 12)
    inset.add_theme_constant_override("margin_top", 10)
    inset.add_theme_constant_override("margin_bottom", 10)
    inset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    panel.add_child(inset)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 8)
    content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    inset.add_child(content)
    return content

func _make_section(parent: Control, heading_text: String) -> VBoxContainer:
    var content := _make_panel_box(parent)
    var heading := Label.new()
    heading.text = heading_text
    heading.add_theme_color_override("font_color", Color("e8c979"))
    heading.add_theme_font_size_override("font_size", 17)
    content.add_child(heading)
    return content

func _make_action_flow(parent: Control) -> HFlowContainer:
    var flow := HFlowContainer.new()
    flow.add_theme_constant_override("h_separation", 7)
    flow.add_theme_constant_override("v_separation", 6)
    flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    parent.add_child(flow)
    return flow

func _prepare_action_button(button: Button) -> void:
    button.custom_minimum_size.y = 44

func _update_sections_grid_columns() -> void:
    if sections_grid == null:
        return
    var window_width := DisplayServer.window_get_size().x
    if window_width <= 0:
        window_width = int(get_viewport_rect().size.x)
    sections_grid.columns = 2 if window_width >= 1000 else 1

func _refresh_disciple_ids() -> void:
    disciple_ids.clear()
    var ids: Array = state.disciples.keys()
    ids.sort()
    for raw_id in ids:
        disciple_ids.append(StringName(raw_id))
    if not disciple_ids.is_empty():
        disciple_index = mini(disciple_index, disciple_ids.size() - 1)

func _next_disciple() -> void:
    if disciple_ids.is_empty():
        return
    disciple_index = (disciple_index + 1) % disciple_ids.size()
    _refresh_ui()

func _action(action: String) -> void:
    if disciple_ids.is_empty():
        return
    var disciple: DiscipleState = state.disciples[disciple_ids[disciple_index]]
    var result: Dictionary = {}
    match action:
        "gacha":
            result = techniques.gacha(state)
            if bool(result.get("ok", false)):
                selected_technique_id = StringName(result.get("technique_id", ""))
        "next_technique":
            var ids: Array = TechniqueSystem.TECHNIQUES.keys()
            ids.sort()
            var index := ids.find(str(selected_technique_id))
            selected_technique_id = StringName(ids[(index + 1) % ids.size()])
            status_text = "Đã chọn %s" % techniques.technique_name(selected_technique_id)
        "archive":
            result = techniques.archive_manual(state, selected_technique_id)
        "sell":
            result = techniques.sell_manual(state, selected_technique_id)
        "craft":
            result = techniques.craft_manual(state, selected_technique_id)
        "learn":
            result = techniques.learn_technique(state, disciple, selected_technique_id)
        "activate":
            status_text = "Đệ tử đã đổi Công Pháp đang dùng." if techniques.set_active_technique(state, disciple, selected_technique_id) else "Chưa thể đổi Công Pháp đang dùng."
        "upgrade":
            result = techniques.upgrade_technique(state, disciple, selected_technique_id)
    if not result.is_empty():
        status_text = _legacy_result_message(result, action, selected_technique_id)
    _refresh_ui()

func _next_archive_codex() -> void:
    if archive_codices.is_empty():
        return
    archive_codex_index = (archive_codex_index+1)%archive_codices.size()
    _refresh_ui()

func _archive_action(action: String) -> void:
    if archive_codices.is_empty():
        status_text = "Tàng Kinh Các: không tải được danh mục."
        _refresh_ui()
        return
    var codex: Dictionary = archive_codices[archive_codex_index]
    var codex_id := str(codex.get("id",""))
    var request_id := "p2_3:%s:%d" % [action,state.sect.v63_archive_operation_index+1]
    var result: Dictionary = {}
    match action:
        "archive":
            result = V63SectArchiveSystem.archive_manual(state,codex_id,archive_preview_overrides)
        "restore":
            result = V63SectArchiveSystem.restore_manual_from_fragments(state,codex_id,request_id,archive_preview_overrides)
        "research":
            result = V63SectArchiveSystem.donate_duplicate_manual(state,codex_id,request_id,archive_preview_overrides)
    status_text = _archive_result_message(result, action, codex_id)
    _refresh_ui()

func _next_learning_technique() -> void:
    if learning_techniques.is_empty():
        return
    learning_technique_index = (learning_technique_index + 1) % learning_techniques.size()
    _refresh_ui()

func _start_learning() -> void:
    if disciple_ids.is_empty() or learning_techniques.is_empty():
        return
    var disciple: DiscipleState = state.disciples[disciple_ids[disciple_index]]
    var info: Dictionary = learning_techniques[learning_technique_index]
    var request_id := "p23_d3:start:%s:%d" % [str(disciple.id), state.sect.v63_learning_job_index + 1]
    var result := learning_system.start_study(
        state, disciple, StringName(info.get("id", "")), request_id, learning_preview_overrides
    )
    status_text = _learning_result_message(result, StringName(info.get("id", "")))
    _refresh_ui()

func _cancel_learning() -> void:
    if disciple_ids.is_empty():
        return
    var disciple: DiscipleState = state.disciples[disciple_ids[disciple_index]]
    var job_id := str(disciple.v63_study_job.get("job_id", ""))
    if job_id.is_empty():
        return
    var technique_id := StringName(disciple.v63_study_job.get("technique_id", ""))
    var result := learning_system.cancel_study(
        state, disciple, "p23_d3:cancel:" + job_id, job_id, learning_preview_overrides
    )
    status_text = _learning_result_message(result, technique_id)
    _refresh_ui()

func _equip_learning(slot: String) -> void:
    if disciple_ids.is_empty() or learning_techniques.is_empty():
        return
    var disciple: DiscipleState = state.disciples[disciple_ids[disciple_index]]
    var info: Dictionary = learning_techniques[learning_technique_index]
    var result := learning_system.equip_slot(
        state, disciple, slot, StringName(info.get("id", "")), learning_preview_overrides
    )
    status_text = _learning_result_message(result, StringName(info.get("id", "")))
    _refresh_ui()

func _refresh_archive_ui() -> void:
    if archive_codices.is_empty():
        archive_label.text = "Tàng Kinh Các: danh mục chưa hợp lệ."
        archive_manual_button.disabled = true
        archive_restore_button.disabled = true
        archive_research_button.disabled = true
        return
    var codex: Dictionary = archive_codices[archive_codex_index]
    var codex_id := str(codex.get("id",""))
    var enabled := V63SectArchiveSystem.is_enabled(state,archive_preview_overrides)
    var archived := bool(state.sect.v63_archived_codices.get(codex_id,false))
    var manual_id := StringName(codex.get("manual_item_id",""))
    var manual_count := archive_warehouse.quantity(state,manual_id) if not manual_id.is_empty() else 0
    var fragment_id := StringName(codex.get("fragment_resource_id",""))
    var fragment_count := archive_warehouse.quantity(state,fragment_id) if not fragment_id.is_empty() else 0
    var restore_candidate := int(codex.get("restore_fragments_candidate",0))
    var available := V63SectArchiveSystem.available_disciple_count(state,codex_id,archive_preview_overrides)
    var source_hint := ""
    if enabled and bool(codex.get("archivable",false)) and not archive_drop_profiles_available \
            and manual_count <= 0 and fragment_count < restore_candidate:
        source_hint = "\nChưa cấu hình bảng rơi Bí Kíp; chỉ dùng được quyển hoặc mảnh đã có trong Kho."
    archive_label.text = "%s\nTàng Kinh Các: %s | Trong Kho: %d quyển | Tàn quyển: %d/%d | Cân bằng: %s | %d đệ tử có thể lĩnh ngộ%s" % [
        _codex_display_name(codex_id), "Đang mở thử nghiệm" if enabled else "Đang khóa",
        manual_count, fragment_count, restore_candidate,
        _balance_status_text(str(codex.get("balance_status", "candidate"))), available, source_hint]
    archive_manual_button.disabled = not enabled or not bool(codex.get("archivable",false)) or archived or manual_count <= 0
    archive_restore_button.disabled = not enabled or not bool(codex.get("archivable",false)) or fragment_count < restore_candidate or restore_candidate <= 0
    archive_research_button.disabled = not enabled or not archived or manual_count <= 0

func _refresh_ui() -> void:
    if disciple_ids.is_empty():
        return
    var disciple: DiscipleState = state.disciples[disciple_ids[disciple_index]]
    var info := techniques.definition(selected_technique_id)
    var fragments := int(state.sect.technique_fragments.get(str(selected_technique_id), 0))
    var required := techniques.fragment_required(selected_technique_id)
    var manual_count := techniques.manual_count(state, selected_technique_id)
    var archived := techniques.is_archived(state, selected_technique_id)
    var learning_preview := techniques.learning_preview(state, disciple, selected_technique_id)
    technique_gacha_button.disabled = not state.sect.techniques_enabled or state.sect.spirit_stones < TechniqueSystem.GACHA_COST
    technique_gacha_button.tooltip_text = "Cần %d linh thạch tông môn." % TechniqueSystem.GACHA_COST if technique_gacha_button.disabled else "Chi %d linh thạch tông môn để nhận một Bí Kíp." % TechniqueSystem.GACHA_COST
    technique_archive_button.disabled = not state.sect.techniques_enabled or manual_count <= 0 or archived
    technique_archive_button.tooltip_text = "Cần một quyển chưa lưu trong Kho Công Pháp." if technique_archive_button.disabled else "Lưu một quyển vào thư viện Công Pháp."
    technique_sell_button.disabled = not state.sect.techniques_enabled or manual_count <= 0
    technique_sell_button.tooltip_text = "Chưa có quyển hoàn chỉnh để bán." if technique_sell_button.disabled else "Bán một quyển hoàn chỉnh đang có."
    technique_craft_button.disabled = not state.sect.techniques_enabled or fragments < required
    technique_craft_button.tooltip_text = "Cần thêm %d mảnh để ghép." % maxi(required - fragments, 0) if technique_craft_button.disabled else "Dùng đủ mảnh trong Kho để ghép một quyển."
    technique_learn_button.disabled = not bool(learning_preview.get("ok", false))
    technique_learn_button.tooltip_text = _technique_learning_blocker(str(learning_preview.get("reason", "unknown")))
    technique_activate_button.disabled = not state.sect.techniques_enabled or not disciple.learned_techniques.has(str(selected_technique_id)) or str(disciple.active_technique_id) == str(selected_technique_id)
    var mastery_for_upgrade: Dictionary = disciple.learned_techniques.get(str(selected_technique_id), {})
    var upgrade_level := int(mastery_for_upgrade.get("level", 0))
    var upgrade_required := techniques.mastery_required(upgrade_level)
    var upgrade_xp := float(mastery_for_upgrade.get("xp", 0.0))
    var upgrade_mastery_ready := not mastery_for_upgrade.is_empty() and upgrade_level < TechniqueSystem.MAX_TECHNIQUE_LEVEL \
            and upgrade_xp + 0.000001 >= upgrade_required
    var upgrade_costs := techniques.upgrade_material_cost(selected_technique_id, upgrade_level)
    var upgrade_materials_ready := false
    if not mastery_for_upgrade.is_empty() and upgrade_level < TechniqueSystem.MAX_TECHNIQUE_LEVEL:
        if state.sect.p3_7_resources_enabled:
            upgrade_materials_ready = archive_warehouse.can_consume_requirements(state, upgrade_costs)
        else:
            upgrade_materials_ready = true
            for material_id in upgrade_costs.keys():
                if int(state.sect.technique_materials.get(str(material_id), 0)) < int(upgrade_costs[material_id]):
                    upgrade_materials_ready = false
                    break
    technique_upgrade_button.disabled = not state.sect.techniques_enabled or not upgrade_mastery_ready or not upgrade_materials_ready
    if mastery_for_upgrade.is_empty():
        technique_upgrade_button.tooltip_text = "Học Công Pháp trước."
    elif upgrade_level >= TechniqueSystem.MAX_TECHNIQUE_LEVEL:
        technique_upgrade_button.tooltip_text = "Công Pháp đã đạt cấp tối đa."
    elif not upgrade_mastery_ready:
        technique_upgrade_button.tooltip_text = "Cần thêm %.0f Mastery XP để nâng cấp." % maxf(upgrade_required - upgrade_xp, 0.0)
    elif not upgrade_materials_ready:
        technique_upgrade_button.tooltip_text = "Thiếu vật tư khả dụng để nâng cấp Công Pháp này."
    else:
        technique_upgrade_button.tooltip_text = "Đủ Mastery và vật tư khả dụng trong Kho."
    var elements: Array[String] = []
    for raw in disciple.spiritual_root_elements:
        elements.append(roots.element_name(StringName(raw)))

    summary_label.text = "Tick %d | Linh thạch tông môn: %d | Lần gacha: %d | Sự kiện CP: %d" % [state.tick, state.sect.spirit_stones, state.sect.technique_gacha_index, state.sect.technique_event_count]
    var essence_stock := archive_warehouse.available_quantity(state, TechniqueSystem.MATERIAL_ESSENCE) if state.sect.p3_7_resources_enabled else int(state.sect.technique_materials.get("linh_tuy", 0))
    var iron_stock := archive_warehouse.available_quantity(state, TechniqueSystem.MATERIAL_IRON) if state.sect.p3_7_resources_enabled else int(state.sect.technique_materials.get("huyen_thiet", 0))
    var core_stock := archive_warehouse.available_quantity(state, TechniqueSystem.MATERIAL_CORE) if state.sect.p3_7_resources_enabled else int(state.sect.technique_materials.get("yeu_dan", 0))
    warehouse_label.text = (
        "Đang chọn: %s — %s | Hệ %s | %s | Vai trò %s\n"
        + "Quyển hoàn chỉnh: %d | Mảnh: %d/%d | Đã lưu Tàng Kinh Các: %s\n"
        + "Nguyên liệu khả dụng: Linh Tủy %d | Huyền Thiết %d | Yêu Đan %d"
    ) % [
        techniques.technique_name(selected_technique_id), techniques.rarity_name(selected_technique_id),
        techniques.path_name(selected_technique_id), techniques.element_name(selected_technique_id), techniques.role_name(selected_technique_id),
        techniques.manual_count(state, selected_technique_id), fragments, required,
        "Có" if techniques.is_archived(state, selected_technique_id) else "Chưa",
        essence_stock, iron_stock, core_stock
    ]

    disciple_label.text = "Đệ tử: %s" % disciple.display_name
    var learned_lines: Array[String] = []
    var learned_ids: Array = disciple.learned_techniques.keys()
    learned_ids.sort()
    for technique_id in learned_ids:
        var mastery: Dictionary = disciple.learned_techniques[technique_id]
        learned_lines.append("• %s Lv%d | %.1f/%.1f%s" % [
            techniques.technique_name(StringName(technique_id)), int(mastery.get("level", 1)), float(mastery.get("xp", 0.0)),
            techniques.mastery_required(int(mastery.get("level", 1))), " [ĐANG DÙNG]" if str(disciple.active_technique_id) == str(technique_id) else ""
        ])
    if learned_lines.is_empty():
        learned_lines.append("• Chưa học công pháp")

    technique_label.text = (
        "Linh căn: %s — %s\nCống hiến: %d | Linh thạch cá nhân: %d\n"
        + "Chi phí học CP đang chọn: %d cống hiến + %d linh thạch\n"
        + "Trạng thái học: %s\n"
        + "Đã học (%d/%d):\n%s\n\n"
        + "Farm: thắng trận có thể mang về linh thạch cá nhân, mảnh và nguyên liệu; khi về tông môn chúng tự nhập đúng kho."
    ) % [
        roots.quality_name(disciple.spiritual_root_quality), "/".join(elements), disciple.contribution_points, disciple.spirit_stones,
        int(info.get("learn_contribution", 0)), int(info.get("learn_stones", 0)),
        _technique_learning_blocker(str(learning_preview.get("reason", "unknown"))),
        disciple.learned_techniques.size(), TechniqueSystem.MAX_LEARNED_TECHNIQUES, "\n".join(learned_lines)
    ]
    status_label.text = status_text
    _refresh_archive_ui()
    _refresh_learning_ui()

func _technique_learning_blocker(reason: String) -> String:
    match reason:
        "ready": return "Sẵn sàng học"
        "not_archived": return "Cần lưu Bí Kíp này vào Tàng Kinh Các trước"
        "already_learned": return "Đệ tử đã học Công Pháp này"
        "technique_slots_full": return "Đệ tử đã đủ 3 Công Pháp"
        "not_enough_contribution": return "Chưa đủ điểm cống hiến"
        "not_enough_personal_spirit_stones": return "Chưa đủ linh thạch cá nhân"
        "unknown_disciple": return "Không tìm thấy đệ tử"
        _: return "Chưa thể học Công Pháp này"

func _refresh_learning_ui() -> void:
    if learning_label == null or disciple_ids.is_empty() or learning_techniques.is_empty():
        if learning_start_button != null:
            learning_start_button.disabled = true
        return
    var disciple: DiscipleState = state.disciples[disciple_ids[disciple_index]]
    var info: Dictionary = learning_techniques[learning_technique_index]
    var technique_id := str(info.get("id", ""))
    var source_codex_id := str(info.get("source_codex_id", ""))
    var source_archived := bool(state.sect.v63_archived_codices.get(source_codex_id, false))
    var enabled := V63LearningSystem.is_enabled(state, learning_preview_overrides)
    var start_check := learning_system.can_start_study(
        state, disciple, StringName(technique_id), learning_preview_overrides
    )
    var progress := V63LearningSystem.study_progress(state, disciple)
    var mastery: Dictionary = disciple.known_techniques.get(technique_id, {})
    var job_text := "Không có nghiên tu đang chạy."
    if bool(progress.get("active", false)):
        job_text = "Đang nghiên tu: %.0f%% | còn %d nhịp" % [
            float(progress.progress) * 100.0, int(progress.remaining_ticks)
        ]
    var aux_1 := str(disciple.active_technique_aux[0]) if disciple.active_technique_aux.size() > 0 else ""
    var aux_2 := str(disciple.active_technique_aux[1]) if disciple.active_technique_aux.size() > 1 else ""
    var prerequisites: Array[String] = []
    for prerequisite in info.get("prerequisite_technique_ids", []):
        prerequisites.append(_technique_display_name(StringName(prerequisite)))
    var cost: Dictionary = info.get("cost", {})
    learning_label.text = "%s\nNguồn Bí Kíp: %s | %s | Nghiên tu: %s | Cân bằng: %s\n" % [
        str(info.get("name", "Công Pháp")), _codex_display_name(source_codex_id),
        "Đã truyền thừa" if source_archived else "Chưa lưu Tàng Kinh Các",
        "Đang mở thử nghiệm" if enabled else "Đang khóa",
        _balance_status_text(str(info.get("balance_status", "candidate")))
    ] + "Điều kiện: %s | Chi phí %d cống hiến + %d linh thạch | Thời gian %d nhịp\n" % [
        ", ".join(prerequisites) if not prerequisites.is_empty() else "không cần học Công Pháp trước",
        int(cost.get("contribution", 0)), int(cost.get("spirit_stones", 0)), int(info.get("study_ticks", 0))
    ] + "Chủ Tu: %s | Phụ Tu: %s / %s | Tâm đắc: %d XP / bậc %d\n%s\n" % [
        _technique_display_name(disciple.active_technique_main) if disciple.active_technique_main != &"" else "trống",
        _technique_display_name(StringName(aux_1)) if not aux_1.is_empty() else "trống",
        _technique_display_name(StringName(aux_2)) if not aux_2.is_empty() else "trống",
        int(float(mastery.get("mastery_xp", 0.0))), int(mastery.get("mastery_stage", 0)), job_text
    ] + "Bí Kíp chỉ mở truyền thừa; Công Pháp lưu ở sổ cá nhân riêng, không tự mở kỹ năng chiến đấu."
    learning_start_button.disabled = not bool(start_check.get("ok", false))
    learning_cancel_button.disabled = not bool(progress.get("active", false)) or not enabled
    var known := disciple.known_techniques.has(technique_id)
    var out_of_combat := disciple.active_pve_encounter_id.is_empty()
    learning_main_button.disabled = not enabled or not known or not out_of_combat
    learning_aux_1_button.disabled = not enabled or not known or not out_of_combat
    learning_aux_2_button.disabled = not enabled or not known or not out_of_combat

func _technique_display_name(technique_id: StringName) -> String:
    if technique_id == &"":
        return "Công Pháp chưa xác định"
    return str(technique_display_names.get(str(technique_id), "Công Pháp chưa xác định"))

func _codex_display_name(codex_id: String) -> String:
    return str(codex_display_names.get(codex_id, "Bí Kíp chưa xác định"))

func _balance_status_text(balance_status: String) -> String:
    match balance_status:
        "candidate": return "Ứng viên, chưa duyệt"
        "approved": return "Đã duyệt"
        "provisional": return "Duyệt tạm"
        _: return "Chưa xác định"

func _legacy_result_message(result: Dictionary, action: String, technique_id: StringName) -> String:
    var reason := str(result.get("reason", ""))
    var name := _technique_display_name(technique_id)
    if not bool(result.get("ok", false)):
        match reason:
            "techniques_disabled": return "Tính năng Công Pháp đang khóa."
            "not_enough_sect_spirit_stones": return "Tông môn chưa đủ linh thạch để rút Bí Kíp."
            "already_archived": return "Bí Kíp này đã được lưu trong Tàng Kinh Các."
            "manual_missing": return "Trong Kho không có quyển Công Pháp này."
            "not_enough_fragments": return "Chưa đủ tàn quyển để ghép Bí Kíp."
            "not_archived": return "Hãy lưu Bí Kíp vào Tàng Kinh Các trước."
            "already_learned": return "Đệ tử đã học Công Pháp này."
            "technique_slots_full": return "Đệ tử đã học đủ số Công Pháp cho phép."
            "not_enough_contribution": return "Đệ tử chưa đủ điểm cống hiến."
            "not_enough_personal_spirit_stones": return "Đệ tử chưa đủ linh thạch cá nhân."
            "not_learned": return "Đệ tử chưa học Công Pháp này."
            "max_level": return "Công Pháp đã đạt cấp tối đa."
            "mastery_not_ready": return "Tâm đắc chưa đạt mốc nâng cấp."
            "materials_missing": return "Kho chưa đủ vật tư khả dụng để nâng cấp."
            _: return "Chưa thể thực hiện thao tác Công Pháp này."
    match reason:
        "gacha": return "Nhận được %s (%s)." % [name, techniques.rarity_name(technique_id)]
        "archived": return "Đã lưu %s vào Tàng Kinh Các." % name
        "sold": return "Đã bán %s, nhận %d linh thạch tông môn." % [name, int(result.get("spirit_stones", 0))]
        "crafted": return "Đã ghép thành %s." % name
        "learned": return "Đệ tử đã lĩnh hội %s." % name
        "upgraded": return "Đã nâng %s lên cấp %d." % [name, int(result.get("level", 1))]
        _: return "Đã hoàn tất thao tác Công Pháp." if action != "" else "Đã hoàn tất."

func _archive_result_message(result: Dictionary, action: String, codex_id: String) -> String:
    var reason := str(result.get("reason", ""))
    var name := _codex_display_name(codex_id)
    if not bool(result.get("ok", false)):
        match reason:
            "sect_codex_disabled": return "Tàng Kinh Các đang khóa."
            "codex_unlocked_by_branch_awakening": return "Bí Kíp này chỉ mở khi đánh thức nhánh tương ứng."
            "already_archived": return "%s đã được truyền thừa cho tông môn." % name
            "complete_manual_missing_from_sect_warehouse", "duplicate_manual_missing_from_sect_warehouse": return "Không tìm thấy quyển Bí Kíp trong Kho tông môn."
            "archive_first_complete_copy": return "Hãy lưu một quyển hoàn chỉnh trước khi hiến bản trùng."
            "insufficient_codex_fragments": return "Kho chưa đủ tàn quyển để khôi phục Bí Kíp."
            "canonical_warehouse_disabled": return "Kho tông môn hiện không khả dụng."
            _: return "Chưa thể hoàn tất thao tác Tàng Kinh Các."
    match reason:
        "transmission_archived": return "Đã truyền thừa %s cho toàn tông." % name
        "manual_restored": return "Đã dùng tàn quyển khôi phục %s." % name
        "duplicate_donated_to_research":
            var receipt: Dictionary = result.get("receipt", {})
            return "Đã hiến bản trùng %s; tiến độ nghiên cứu: %d." % [name, int(receipt.get("total_research", 0))]
        _: return "Đã hoàn tất thao tác Tàng Kinh Các (%s)." % name if action != "" else "Đã hoàn tất."

func _learning_result_message(result: Dictionary, technique_id: StringName) -> String:
    var reason := str(result.get("reason", ""))
    var name := _technique_display_name(technique_id)
    if not bool(result.get("ok", false)):
        if reason.begins_with("technique_prerequisite_missing:"):
            var missing_id := StringName(reason.trim_prefix("technique_prerequisite_missing:"))
            return "Cần lĩnh hội %s trước." % _technique_display_name(missing_id)
        match reason:
            "technique_learning_disabled": return "Nghiên tu Công Pháp đang khóa."
            "unknown_disciple": return "Không tìm thấy đệ tử."
            "unknown_v63_technique": return "Không tìm thấy Công Pháp này."
            "already_known": return "Đệ tử đã lĩnh hội Công Pháp này."
            "another_active_job": return "Đệ tử đang bận một công việc khác."
            "required_manual_not_archived": return "Hãy lưu Bí Kíp nguồn vào Tàng Kinh Các trước."
            "disciple_not_at_sect": return "Đệ tử cần có mặt tại tông môn để nghiên tu."
            "disciple_not_eligible_by_life_state": return "Đệ tử cần hồi phục trước khi nghiên tu."
            "disciple_has_conflicting_action", "disciple_has_reserved_occupation": return "Đệ tử đang đảm nhiệm công việc khác."
            "insufficient_contribution": return "Đệ tử chưa đủ điểm cống hiến."
            "insufficient_personal_spirit_stones": return "Đệ tử chưa đủ linh thạch cá nhân."
            "disciple_unavailable": return "Đệ tử đang giao chiến hoặc chưa thể đổi vị trí Công Pháp."
            "invalid_technique_slot", "technique_not_allowed_in_slot": return "Công Pháp không phù hợp với vị trí này."
            "technique_not_known": return "Đệ tử chưa lĩnh hội Công Pháp này."
            "technique_already_equipped": return "Công Pháp này đã được đặt ở vị trí khác."
            "no_matching_active_study_job": return "Không còn lượt nghiên tu này để hủy."
            _: return "Chưa thể thực hiện thao tác nghiên tu này."
    match reason:
        "study_started": return "Đệ tử bắt đầu nghiên tu %s." % name
        "study_cancelled": return "Đã hủy nghiên tu %s và hoàn trả chi phí đang giữ." % name
        "study_completed": return "Đệ tử đã hoàn tất lĩnh hội %s." % name
        "loadout_updated": return "Đã cập nhật vị trí Công Pháp: %s." % name
        _: return "Đã hoàn tất thao tác nghiên tu %s." % name



func _open_skill_lore() -> void:
    if is_instance_valid(lore_overlay):
        return
    var script := load("res://src/presentation/p2_skill_lore_view.gd") as Script
    if script == null:
        return
    lore_overlay = Control.new()
    lore_overlay.set_script(script)
    lore_overlay.set("game_state", state)
    lore_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    lore_overlay.z_index = 20
    add_child(lore_overlay)
