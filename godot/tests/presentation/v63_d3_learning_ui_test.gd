extends SceneTree

const TEST_SEED := 1323232
const PREVIEW := {"sect_codex":true,"technique_learning":true}

func _init() -> void:
    call_deferred("_run")

func _fail(detail: String) -> void:
    push_error("V63_D3_UI_FAIL: " + detail)
    quit(1)

func _run() -> void:
    var state := P23Factory.create_state(TEST_SEED)
    state.p3_7_buildings_enabled = true
    if not WarehouseSystem.new().initialize(state):
        _fail("could not initialize the canonical Sect Warehouse")
        return
    state.sect.v63_archive_opt_in = true
    state.sect.v63_learning_opt_in = true
    var disciple_ids: Array = state.disciples.keys()
    disciple_ids.sort()
    if disciple_ids.is_empty():
        _fail("P2.3 test fixture has no disciples")
        return
    for raw_id in disciple_ids:
        var disciple: DiscipleState = state.disciples[raw_id]
        disciple.contribution_points = 500
        disciple.spirit_stones = 500
        disciple.current_action = &"HOLD"

    var techniques := V63LearningSystem.techniques()
    if techniques.size() != 12:
        _fail("D3 picker must expose only 12 Human foundation candidates, got %d" % techniques.size())
        return
    var first: Dictionary = techniques[0]
    var packed: PackedScene = load("res://scenes/p2/p2_3_techniques.tscn")
    if packed == null:
        _fail("could not load existing P2.3 techniques screen")
        return
    var ui = packed.instantiate()
    ui.initial_state_override = state
    ui.archive_preview_overrides = PREVIEW
    ui.learning_preview_overrides = PREVIEW
    ui.external_scheduler_mode = true
    root.add_child(ui)
    await process_frame
    ui.scheduler = SimulationScheduler.new(state)
    ui.scheduler.v63_preview_overrides = PREVIEW.duplicate(true)
    if ui.content_scroll == null or ui.sections_grid == null:
        _fail("P2.3 content is not hosted in the responsive section layout")
        return
    if ui.sections_grid.get_child_count() != 4 or ui.content_scroll.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
        _fail("P2.3 must expose four grouped cards on a vertical-only scroll surface")
        return
    for raw_button in ui.find_children("*", "Button", true, false):
        var action_button := raw_button as Button
        if action_button.custom_minimum_size.y < 44.0:
            _fail("P2.3 action button is below the 44px touch target: " + action_button.name)
            return
    var selected_codex: Dictionary = ui.archive_codices[ui.archive_codex_index]
    if ui.archive_label.text.contains(str(selected_codex.get("id", ""))) \
            or not ui.archive_label.text.contains(str(selected_codex.get("name", ""))):
        _fail("Tàng Kinh Các showed an internal ID or omitted the catalog name: " + ui.archive_label.text)
        return
    if ui.learning_label.text.contains("tmb.") or ui.learning_label.text.contains("candidate"):
        _fail("D3 learning card exposed internal identifiers or untranslated balance status: " + ui.learning_label.text)
        return
    for raw_label in ui.find_children("*", "Label", true, false):
        var screen_label := raw_label as Label
        if screen_label.text.contains("V6.3") or screen_label.text.contains(" / D2") or screen_label.text.contains(" / D3"):
            _fail("player-facing technique screen exposed an internal feature or milestone label: " + screen_label.text)
            return
    if not WarehouseSystem.new().add(state, TechniqueSystem.MATERIAL_ESSENCE, 2):
        _fail("Could not seed the canonical Warehouse material for the P2.3 display check")
        return
    ui._refresh_ui()
    if not ui.warehouse_label.text.contains("Nguyên liệu khả dụng: Linh Tủy 2"):
        _fail("P2.3 did not project upgrade materials from the canonical Warehouse")
        return
    if ui.technique_gacha_button.disabled:
        _fail("P2.3 hid the affordable real Gacha action")
        return
    for unavailable_button in [ui.technique_archive_button, ui.technique_sell_button, ui.technique_craft_button, ui.technique_learn_button, ui.technique_activate_button, ui.technique_upgrade_button]:
        if not unavailable_button.disabled:
            _fail("P2.3 enabled an action without its real book, fragments, or learned technique")
            return
    var sect_stones_before := state.sect.spirit_stones
    ui.technique_gacha_button.pressed.emit()
    await process_frame
    if state.sect.spirit_stones != sect_stones_before - TechniqueSystem.GACHA_COST:
        _fail("P2.3 Gacha control did not debit the canonical Sect stone balance")
        return
    var generated_manual_ids: Array = state.sect.technique_manuals.keys()
    generated_manual_ids.sort()
    if generated_manual_ids.is_empty():
        _fail("P2.3 Gacha control did not grant its real manual")
        return
    var received_technique_id := StringName(ui.selected_technique_id)
    if ui.techniques.manual_count(state, received_technique_id) <= 0:
        _fail("P2.3 Gacha did not select the real manual it just granted")
        return
    if not ui.status_label.text.contains(ui.techniques.technique_name(received_technique_id)) \
            or ui.status_label.text.contains("tmb.") or ui.status_label.text.contains("technique_id"):
        _fail("P2.3 Gacha showed a raw result instead of a localized reward: " + ui.status_label.text)
        return
    if ui.technique_archive_button.disabled or ui.technique_sell_button.disabled:
        _fail("P2.3 did not enable archive/sale for the owned manual")
        return
    ui.technique_archive_button.pressed.emit()
    await process_frame
    if not TechniqueSystem.new().is_archived(state, ui.selected_technique_id) or ui.technique_learn_button.disabled:
        _fail("P2.3 did not unlock learning after archiving the real manual")
        return
    if ui.status_label.text.contains("tmb.") or not ui.status_label.text.contains("Tàng Kinh Các"):
        _fail("P2.3 archive action did not show a localized result: " + ui.status_label.text)
        return
    ui.technique_learn_button.pressed.emit()
    await process_frame
    var legacy_disciple: DiscipleState = state.disciples[disciple_ids[0]]
    if not legacy_disciple.learned_techniques.has(str(ui.selected_technique_id)) or not ui.technique_activate_button.disabled or not ui.technique_upgrade_button.disabled:
        _fail("P2.3 did not refresh legacy learn/activate/upgrade actions from actual disciple state")
        return
    for _tick in range(20):
        if ui.techniques.train_active_technique(state, legacy_disciple) <= 0.0:
            break
    ui._refresh_ui()
    var upgrade_costs: Dictionary = ui.techniques.upgrade_material_cost(ui.selected_technique_id, 1)
    var upgrade_stock_before: Dictionary = {}
    var warehouse_for_upgrade := WarehouseSystem.new()
    var materials_ready_before := warehouse_for_upgrade.can_consume_requirements(state, upgrade_costs)
    if ui.technique_upgrade_button.disabled == materials_ready_before:
        _fail("P2.3 upgrade availability did not match the real mastery and Warehouse gates")
        return
    for raw_material_id in upgrade_costs.keys():
        var material_id := StringName(raw_material_id)
        var required_stock := int(upgrade_costs[raw_material_id])
        var available_stock := warehouse_for_upgrade.available_quantity(state, material_id)
        if available_stock < required_stock and not warehouse_for_upgrade.add(state, material_id, required_stock - available_stock):
            _fail("Could not seed canonical upgrade material for the P2.3 UI action")
            return
        upgrade_stock_before[material_id] = warehouse_for_upgrade.available_quantity(state, material_id)
    ui._refresh_ui()
    if ui.technique_upgrade_button.disabled:
        _fail("P2.3 did not enable upgrade with sufficient mastery and canonical Warehouse stock")
        return
    ui.technique_upgrade_button.pressed.emit()
    await process_frame
    var upgraded_mastery: Dictionary = legacy_disciple.learned_techniques[str(ui.selected_technique_id)]
    if int(upgraded_mastery.get("level", 0)) != 2 or not ui.technique_upgrade_button.disabled:
        _fail("P2.3 upgrade action did not consume mastery and refresh its availability")
        return
    for raw_material_id in upgrade_costs.keys():
        var material_id := StringName(raw_material_id)
        var expected_stock := int(upgrade_stock_before[material_id]) - int(upgrade_costs[raw_material_id])
        if warehouse_for_upgrade.available_quantity(state, material_id) != expected_stock:
            _fail("P2.3 upgrade action did not debit canonical Warehouse stock exactly")
            return
    if not ui.archive_manual_button.disabled or not ui.archive_label.text.contains("Chưa cấu hình bảng rơi Bí Kíp"):
        _fail("missing approved drop profiles were not explained as an acquisition blocker")
        return
    var codex := V63SectArchiveSystem.codex_definition(str(first.get("source_codex_id", "")))
    if codex.is_empty() or not WarehouseSystem.new().add(state, StringName(codex.manual_item_id), 1):
        _fail("could not seed the test manual in the canonical Warehouse")
        return
    ui._refresh_archive_ui()
    if ui.archive_manual_button.disabled:
        _fail("D2 archive controls did not use the real Warehouse manual")
        return
    if ui.archive_label.text.contains("Chưa cấu hình bảng rơi Bí Kíp"):
        _fail("source warning remained after a manual was present in the Warehouse")
        return
    ui.archive_manual_button.pressed.emit()
    await process_frame
    var disciple: DiscipleState = state.disciples[disciple_ids[0]]
    if not bool(state.sect.v63_archived_codices.get(str(first.source_codex_id), false)):
        _fail("screen did not archive the selected source manual through D2 authority")
        return
    if ui.status_label.text.contains("tmb.") or not ui.status_label.text.contains("toàn tông"):
        _fail("D2 archive result leaked an identifier or omitted its localized outcome: " + ui.status_label.text)
        return
    if ui.learning_start_button.disabled:
        var start_check: Dictionary = ui.learning_system.can_start_study(state, disciple, StringName(first.id), PREVIEW)
        _fail("D3 study button did not become available after manual transmission was archived; check=%s source=%s archived=%s action=%s region=%s" % [
            str(start_check), str(first.source_codex_id), str(state.sect.v63_archived_codices.get(str(first.source_codex_id), false)),
            str(disciple.current_action), str(disciple.region_id)
        ])
        return
    ui.learning_start_button.pressed.emit()
    await process_frame
    if disciple.v63_study_job.is_empty() or ui.learning_cancel_button.disabled or not ui.learning_label.text.contains("Đang nghiên tu"):
        _fail("screen did not start and display the real timed study job")
        return
    ui.scheduler.run_ticks(5)
    ui._refresh_ui()
    if not ui.learning_label.text.contains("% | còn ") or not ui.learning_label.text.contains(" nhịp") \
            or ui.learning_label.text.contains("tmb."):
        _fail("study progress and ETA were not visible in the existing techniques screen: " + ui.learning_label.text)
        return
    ui.learning_cancel_button.pressed.emit()
    await process_frame
    if not disciple.v63_study_job.is_empty() or disciple.known_techniques.has(str(first.id)):
        _fail("screen cancellation did not release unfinished study without granting knowledge")
        return
    ui.learning_start_button.pressed.emit()
    await process_frame
    ui.scheduler.run_ticks(int(first.study_ticks))
    ui._refresh_ui()
    if not disciple.known_techniques.has(str(first.id)) or ui.learning_main_button.disabled:
        _fail("screen did not surface completed personal knowledge for loadout selection")
        return
    ui.learning_main_button.pressed.emit()
    await process_frame
    if str(disciple.active_technique_main) != str(first.id):
        _fail("screen loadout action did not update the normalized main technique slot")
        return
    if not ui.learning_label.text.contains("Nguồn Bí Kíp") or not ui.learning_label.text.contains("Phụ Tu"):
        _fail("screen omitted source transmission or the 1+2 technique slots")
        return
    if ui.learning_label.text.contains("tmb.") or ui.learning_label.text.contains("candidate"):
        _fail("D3 final loadout card still exposed internal status or identifiers: " + ui.learning_label.text)
        return
    ui.queue_free()
    await process_frame
    print("V63_D3_UI_PASS: existing techniques screen archives a real book, starts/cancels/completes study, displays ETA and equips the main slot")
    quit(0)

