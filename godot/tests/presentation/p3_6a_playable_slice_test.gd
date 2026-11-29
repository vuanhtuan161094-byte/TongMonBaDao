extends SceneTree

var ui: Control
var state: SimulationState

const TEST_SAVE_PATH := "user://p3_6a_playable_slice_test_live.json"
const BANNED_PLAYER_COPY := [
    "p3.",
    "p2.",
    "p1.",
    "command_",
    "needssystem",
    "workforcesystem",
    "authority",
    "baseline",
    "runtime",
    "simulation thật",
    "demo",
    "contract"
]

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    _cleanup_live_save()
    ProjectSettings.set_setting("runtime/live_save_path", TEST_SAVE_PATH)

    var packed_scene := load("res://scenes/p3/p3_2_landscape_sect.tscn") as PackedScene
    if packed_scene == null:
        _fail("P3.6A could not load the real main scene.")
        return

    ui = packed_scene.instantiate() as Control
    if ui == null:
        _fail("P3.6A could not instantiate the real main scene.")
        return

    root.add_child(ui)
    await process_frame

    state = ui.get("state") as SimulationState
    if state == null:
        _fail("P3.6A main scene does not expose SimulationState.")
        return

    _stop_all_timers(ui)

    if not _verify_demo_task_rail_removed():
        return
    if not _verify_gp1_read_only_guide():
        return
    if not _verify_bottom_bar_has_only_real_entries():
        return
    if not _verify_building_tokens_are_player_readable():
        return
    var actor_visual_ok: bool = await _verify_actor_tokens_are_player_readable()
    if not actor_visual_ok:
        return
    if not _verify_idle_player_copy_is_clean():
        return

    var building_copy_ok: bool = await _verify_building_panels_are_clean()
    if not building_copy_ok:
        return

    var disciple_copy_ok: bool = await _verify_disciple_surfaces_are_clean()
    if not disciple_copy_ok:
        return

    var consequence_ok: bool = await _verify_real_order_has_visible_map_consequence()
    if not consequence_ok:
        return

    print("P3.6A PLAYABLE SLICE TEST PASS")
    # This test advances synthetic wall time by +60s. The runtime has already
    # been asserted; suppress exit-save so queue_free() does not save backwards.
    ui.set("runtime_ready", false)
    ui.queue_free()
    await process_frame
    ui = null
    _cleanup_live_save()
    quit(0)

func _verify_demo_task_rail_removed() -> bool:
    if ui.get("task_label") != null:
        return _fail("Old P3.1 demo task rail is still active in normal play.")

    var leaked := _find_text_fragment(ui, "Chương 1")
    if leaked != "":
        return _fail("Demo chapter/checklist text is still visible: %s" % leaked)
    return true

func _verify_gp1_read_only_guide() -> bool:
    if not _verify_gp1_blocked_work_guidance():
        return false
    var guide := ui.find_child("Gp1StarterGuide",true,false) as Panel
    var first: Dictionary = ui.call("_gp1_first_minutes_model")
    if guide == null or not guide.visible or str(first.get("stage","")) != "hall":
        return _fail("GP1 real NewGame did not show contextual Hall guidance.")
    var stones_before := state.sect.spirit_stones
    var tokens_before := state.sect.disciple_recruitment_tokens
    var roster_before := state.disciples.size()
    var warehouse_before := WarehouseSystem.new().quantity(state,&"thanh_thiet")
    ui.call("_refresh_gp1_first_minutes_guide")
    if not guide.visible:
        return _fail("GP1 guide disappeared on read-only refresh.")
    var real_button := guide.get_node_or_null("Gp1GuideAction") as Button
    if real_button == null or real_button.disabled or real_button.pressed.get_connections().is_empty():
        return _fail("GP1 guidance must use a connected, actionable real map command.")
    real_button.pressed.emit()
    if ui.get("selected_building") != SectMapPresentation.DEST_MAIN_HALL:
        return _fail("GP1 Hall guidance did not open the actual Hall building.")
    ui.call("_close_building_operation_panel",true)
    var housing: Dictionary = ui.call("_gp1_first_minutes_model")
    if str(housing.get("stage","")) != "housing" or not str(housing.get("detail","")).contains("chưa cần xây thêm"):
        return _fail("GP1 incorrectly made the optional second Residence mandatory.")
    ui.call("_gp1_guide_action")
    if ui.get("selected_building") != SectMapPresentation.DEST_RESIDENCE:
        return _fail("GP1 housing guidance did not open canonical Residence.")
    ui.call("_close_building_operation_panel",true)
    var recruit: Dictionary = ui.call("_gp1_first_minutes_model")
    if str(recruit.get("stage","")) != "recruit":
        return _fail("GP1 house-to-recruit context is not derived from real capacity.")
    if state.sect.spirit_stones != stones_before or state.sect.disciple_recruitment_tokens != tokens_before \
            or state.disciples.size() != roster_before \
            or WarehouseSystem.new().quantity(state,&"thanh_thiet") != warehouse_before:
        return _fail("Read-only GP1 guide mutated money, Warehouse, tokens or roster.")
    return true

func _verify_gp1_blocked_work_guidance() -> bool:
    var phase_labels := {
        "travel_out":"Đang trên đường tới nơi làm việc",
        "mining":"Đang khai thác",
        "harvesting":"Đang thu hoạch",
        "haul_back":"Đang mang sản vật về Kho",
        "unknown_phase":"Đang xử lý lượt làm việc"
    }
    for phase in phase_labels:
        var actual := str(ui.call("_workforce_cycle_phase_label",str(phase)))
        if actual != str(phase_labels[phase]) or actual.contains("_"):
            return _fail("GP1 workforce guidance leaked an internal work phase: %s -> %s" % [str(phase),actual])
    var reasons: Array[String] = ["Đang khai thác","Đang ở ngoài tông môn / PvE"]
    var detail := str(ui.call("_gp1_blocked_assignment_detail",reasons,true))
    if not detail.contains("Đang khai thác") or not detail.contains("Đang ở ngoài tông môn / PvE") \
            or detail.contains("travel_out"):
        return _fail("GP1 blocked-work guidance did not name its real player-facing blockers: %s" % detail)
    var no_worksite := str(ui.call("_gp1_blocked_assignment_detail",[],false))
    if not no_worksite.contains("Mỏ") or not no_worksite.contains("Linh Điền"):
        return _fail("GP1 missing-worksite guidance did not identify a real next step: %s" % no_worksite)
    return true

func _verify_bottom_bar_has_only_real_entries() -> bool:
    var bottom := ui.find_child("PlayerBottomBar", true, false) as Panel
    if bottom == null:
        return _fail("Player bottom bar is missing.")

    var labels: Array[String] = []
    for child in bottom.get_children():
        if child is Button:
            labels.append((child as Button).text)

    # MAP01 uses the compact player-facing Săn Yêu label; its real action
    # must still be connected to the canonical PvE entry below.
    var expected: Array[String] = ["Tông Môn", "Đệ Tử", "Kho", "Thế Giới", "Săn Yêu"]
    if labels != expected:
        return _fail("Bottom bar differs from canonical live actions: %s" % str(labels))
    var hunt: Button = bottom.find_child("PveHuntQuickEntry", false, false) as Button
    if hunt == null or hunt.pressed.get_connections().is_empty():
        return _fail("Visible hunt entry is not connected to a real player command.")
    return true

func _verify_building_tokens_are_player_readable() -> bool:
    var map_layer := ui.get("map_layer") as Control
    if map_layer == null:
        return _fail("Map layer is missing.")

    var destinations: Array[StringName] = [
        SectMapPresentation.DEST_MAIN_HALL,
        SectMapPresentation.DEST_RESIDENCE,
        SectMapPresentation.DEST_CULTIVATION,
        SectMapPresentation.DEST_WAREHOUSE,
        SectMapPresentation.DEST_FORGE,
        SectMapPresentation.DEST_MEDICINE,
        SectMapPresentation.DEST_MINE,
        SectMapPresentation.DEST_GATE
    ]

    for destination in destinations:
        var token := map_layer.get_node_or_null("BuildingToken_%s" % str(destination)) as Control
        if token == null:
            return _fail("Missing player-readable building token: %s" % str(destination))
        if token.get_child_count() < 3:
            return _fail("Building token is still effectively a plain debug box: %s" % str(destination))
        var hit := token.get_node_or_null("BuildingHit_%s" % str(destination)) as Button
        if hit == null:
            return _fail("Building token lost its real map interaction: %s" % str(destination))
        if hit.tooltip_text.strip_edges().is_empty():
            return _fail("Building token is not named for the player: %s" % str(destination))
    return true

func _verify_actor_tokens_are_player_readable() -> bool:
    # P3.2 materializes nearby idle/transiting actors in a bounded viewport
    # pool. Do not require every canonical disciple to allocate a map Control.
    var disciple_ids: Array = state.disciples.keys()
    disciple_ids.sort()
    if disciple_ids.is_empty():
        return _fail("No real disciple exists for live map actor verification.")
    var focused_id := StringName(str(disciple_ids[0]))
    ui.call("_open_disciple",focused_id)
    for _frame in range(18):
        await process_frame
    var actors: Dictionary = ui.get("actor_nodes")
    if not actors.has(str(focused_id)):
        return _fail("Focused canonical disciple did not materialize a live map actor.")
    if actors.size() > state.disciples.size():
        return _fail("Map actor pool exceeds canonical disciple roster.")

    for raw_id in actors.keys():
        var key := str(raw_id)
        if not state.disciples.has(StringName(key)):
            return _fail("Map actor has no canonical disciple: %s" % key)
        var actor := actors[key] as Control
        if not (actor is ModularDiscipleActor):
            return _fail("Legacy letter-box actor placeholder remains: %s" % key)

        var modular := actor as ModularDiscipleActor
        if modular.click_button == null or modular.click_button.text.strip_edges() != "":
            return _fail("Letter-box actor placeholder text remains: %s" % key)
        if modular.status_label == null or modular.status_label.visible:
            return _fail("Always-on actor status text still clutters the main map: %s" % key)

        # A verified baked Source A actor is a visible body, not a placeholder.
        # Keep the fallback mandatory if neither actual body is active.
        if not modular.production_body_active() and not modular.baked_visual_active():
            var fallback := modular.get_node_or_null("FallbackVisual") as Control
            if fallback == null or not fallback.visible:
                return _fail("Unsupported rig has no neutral humanoid fallback: %s" % key)

    return true

func _verify_idle_player_copy_is_clean() -> bool:
    var leaked := _find_banned_player_copy(ui)
    if leaked != "":
        return _fail("Developer/debug copy leaked on the idle main map: %s" % leaked)
    return true

func _verify_building_panels_are_clean() -> bool:
    var destinations: Array[StringName] = [
        SectMapPresentation.DEST_MAIN_HALL,
        SectMapPresentation.DEST_RESIDENCE,
        SectMapPresentation.DEST_CULTIVATION,
        SectMapPresentation.DEST_WAREHOUSE,
        SectMapPresentation.DEST_FORGE,
        SectMapPresentation.DEST_MEDICINE,
        SectMapPresentation.DEST_MINE,
        SectMapPresentation.DEST_GATE
    ]

    for destination in destinations:
        ui.call("_open_building", destination)
        await process_frame
        var panel := ui.get("building_operation_panel") as Panel
        if panel == null or not panel.visible:
            return _fail("Building operation panel failed to open: %s" % str(destination))
        var leaked := _find_banned_player_copy(panel)
        if leaked != "":
            return _fail("Developer/debug copy leaked in building panel %s: %s" % [str(destination), leaked])

    ui.call("_close_building_operation_panel", true)
    await process_frame
    return true

func _verify_disciple_surfaces_are_clean() -> bool:
    var ids: Array = state.disciples.keys()
    ids.sort()
    if ids.is_empty():
        return _fail("No disciple exists for P3.6A player-surface check.")

    var disciple_id := StringName(ids[0])
    ui.call("_open_disciple", disciple_id)
    await process_frame

    var summary := ui.get("disciple_summary_panel") as Panel
    if summary == null or not summary.visible:
        return _fail("Disciple summary did not open.")
    var leaked := _find_banned_player_copy(summary)
    if leaked != "":
        return _fail("Developer/debug copy leaked in disciple summary: %s" % leaked)

    var tabs: Array[String] = ["Thuộc tính", "Công pháp", "Trang bị", "Huyết Mạch", "Thể Chất", "Quan hệ"]
    for tab_name in tabs:
        ui.call("_open_disciple_deep_screen", disciple_id, tab_name)
        await process_frame
        var popup_layer := ui.get("popup_layer") as Control
        var deep := popup_layer.get_node_or_null("DiscipleDeepScreen") as Panel
        if deep == null:
            return _fail("Deep disciple screen failed to open for %s." % tab_name)
        leaked = _find_banned_player_copy(deep)
        if leaked != "":
            return _fail("Developer/debug copy leaked in disciple tab %s: %s" % [tab_name, leaked])

    ui.call("_return_to_disciple_summary")
    await process_frame
    ui.call("_close_disciple_summary", true)
    await process_frame
    return true

func _verify_real_order_has_visible_map_consequence() -> bool:
    var ids: Array = state.disciples.keys()
    ids.sort()
    if ids.is_empty():
        return _fail("No disciple exists for consequence check.")

    var disciple_id := StringName(ids[0])
    var disciple: DiscipleState = state.disciples[disciple_id]
    disciple.region_id = &"sect"
    disciple.target_region_id = &""
    disciple.hp = disciple.max_hp
    disciple.stamina = 100.0
    disciple.current_action = &"EVALUATE"
    disciple.direct_command.clear()
    var is_v2 := DiscipleRealmProgressV2.owns_v2_progression(disciple)
    var tuvi_before := float(disciple.v2_realm_progress.get("cultivation",{}).get("xp",0.0))

    ui.call("_open_disciple", disciple_id)
    await process_frame

    ui.call("_issue_summary_order", WorkforceSystem.COMMAND_CULTIVATE, "", "Tu luyện")
    if is_v2:
        if disciple.current_action != &"CULTIVATE" or DiscipleTrainingPolicyV2.current_policy(disciple) != DiscipleTrainingPolicyV2.POLICY_CULTIVATION:
            return _fail("Player quick order no longer reaches the V2 training authority.")
    elif StringName(disciple.direct_command.get("kind", "")) != WorkforceSystem.COMMAND_CULTIVATE:
        return _fail("Player quick order no longer reaches the legacy command authority.")

    # A manual cultivate order is one simulation-minute action; after that
    # minute the scheduler may choose the disciple's next occupation. Verify
    # the map consequence while the action is queued, then inspect its durable
    # scheduler receipt rather than requiring CULTIVATE to remain set forever.
    ui.call("_refresh_all")
    await process_frame
    var queued_destinations: Dictionary = ui.get("actor_destinations")
    if StringName(queued_destinations.get(str(disciple_id),"")) != SectMapPresentation.DEST_CULTIVATION:
        return _fail("Player cultivate order did not visibly route the actor to the Cultivation Platform.")

    var runtime := ui.get("runtime_session") as LiveGameRuntimeV2
    if runtime == null:
        return _fail("Main scene has no live runtime session.")

    var before_tick := state.tick
    var next_wall := state.runtime_last_wall_unix + 60
    var advanced := runtime.poll(next_wall)
    if not bool(advanced.get("ok", false)) or int(advanced.get("steps_run", 0)) != 1:
        return _fail("Live runtime did not advance exactly one simulation minute.")
    ui.call("_refresh_all")
    await process_frame

    if state.tick != before_tick + 1:
        return _fail("Main scene did not reflect the advanced live simulation.")
    if is_v2:
        var training_result: Dictionary = disciple.last_decision.get("v2_training_result",{})
        var passive_result: Dictionary = disciple.last_decision.get("v2_passive_tuvi_result",{})
        var tuvi_after := float(disciple.v2_realm_progress.get("cultivation",{}).get("xp",tuvi_before))
        if not bool(training_result.get("ok",false)) or not bool(passive_result.get("ok",false)) \
                or not bool(passive_result.get("specialized",false)) \
                or float(passive_result.get("applied_xp",0.0)) <= 0.0 \
                or tuvi_after <= tuvi_before:
            return _fail("V2 cultivate order did not commit one specialized Tu Vi minute.")
    elif not disciple.last_decision.get("workforce_action","") == "CULTIVATE":
        return _fail("Legacy cultivate order did not reach the scheduler authority.")

    return true

func _find_banned_player_copy(node: Node) -> String:
    if node is Label:
        var text := (node as Label).text
        var bad := _banned_fragment(text)
        if bad != "":
            return "%s -> %s" % [bad, text]
    elif node is Button:
        var button := node as Button
        var bad := _banned_fragment(button.text)
        if bad != "":
            return "%s -> %s" % [bad, button.text]
        bad = _banned_fragment(button.tooltip_text)
        if bad != "":
            return "%s -> tooltip %s" % [bad, button.tooltip_text]

    for child in node.get_children():
        var nested := _find_banned_player_copy(child)
        if nested != "":
            return nested
    return ""

func _find_text_fragment(node: Node, fragment: String) -> String:
    if node is Label and (node as Label).text.contains(fragment):
        return (node as Label).text
    if node is Button and (node as Button).text.contains(fragment):
        return (node as Button).text
    for child in node.get_children():
        var found := _find_text_fragment(child, fragment)
        if found != "":
            return found
    return ""

func _banned_fragment(text: String) -> String:
    var normalized := text.to_lower()
    for token in BANNED_PLAYER_COPY:
        if normalized.contains(token):
            return token
    return ""

func _stop_all_timers(node: Node) -> void:
    if node is Timer:
        (node as Timer).stop()
    for child in node.get_children():
        _stop_all_timers(child)

func _cleanup_live_save() -> void:
    if FileAccess.file_exists(TEST_SAVE_PATH):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
    ProjectSettings.set_setting("runtime/live_save_path", LiveGameRuntimeV2.DEFAULT_SAVE_PATH)

func _fail(message: String) -> bool:
    push_error(message)
    if ui != null:
        ui.queue_free()
    _cleanup_live_save()
    quit(1)
    return false
