extends SceneTree

# P0 live P3.2 UI integration: real New Game, two authentic recruited V2
# disciples, selectable free-hunt admission, late join/withdraw, AUTO/HOLD,
# hide/reopen world and SaveService. Never accesses the player's live save.
const QA_PREFIX := "user://qa_pve_p0_live_ui_"
const BOSS_ID := "tmb.boss.thiet_giap_son_vien"
const PREVIEW := {"sect_codex":true,"human_skill_combat":true,"boss_encounters":true}
var qa_path := ""
var ui: Control
var checks := 0

func _init() -> void:
    call_deferred("_run")

func _check(ok: bool,reason: String) -> bool:
    checks += 1
    if ok:
        return true
    push_error("PVE_P0_UI_PLAYER_ENTRY_FAIL "+reason)
    _cleanup()
    quit(1)
    return false

func _relative_luminance(color: Color) -> float:
    var channels: Array[float] = []
    for channel in [color.r,color.g,color.b]:
        channels.append(channel/12.92 if channel <= 0.04045 else pow((channel+0.055)/1.055,2.4))
    return 0.2126*channels[0]+0.7152*channels[1]+0.0722*channels[2]

func _contrast_ratio(foreground: Color,background: Color) -> float:
    var blended := Color(
        foreground.r*foreground.a+background.r*(1.0-foreground.a),
        foreground.g*foreground.a+background.g*(1.0-foreground.a),
        foreground.b*foreground.a+background.b*(1.0-foreground.a)
    )
    var first := _relative_luminance(blended)
    var second := _relative_luminance(background)
    return (maxf(first,second)+0.05)/(minf(first,second)+0.05)

func _pve_camera_viewport_inside_ground(view: PveSectWorldViewV1) -> bool:
    if view == null or view.world == null or view.size.x <= 0.0 or view.size.y <= 0.0:
        return false
    var last_ground_cell := Vector2(SectIsometricWorldV1.GRID)-Vector2(0.5,0.5)
    for screen_corner in [Vector2.ZERO,Vector2(view.size.x,0.0),view.size,
            Vector2(0.0,view.size.y)]:
        var cell := view._screen_to_cell(screen_corner)
        if cell.x < -0.51 or cell.y < -0.51 \
                or cell.x > last_ground_cell.x+0.01 or cell.y > last_ground_cell.y+0.01:
            return false
    return true

func _freeze_test_clock(state: SimulationState) -> void:
    # This UI contract pauses its timers; advance the canonical wall baseline
    # to now before each SaveService barrier to avoid artificial offline catch-up.
    state.runtime_last_wall_unix = int(Time.get_unix_time_from_system())
    state.runtime_unconsumed_wall_seconds = 0.0

func _cleanup() -> void:
    if ui != null:
        for key in ["runtime_poll_timer","autosave_timer"]:
            var clock := ui.get(key) as Timer
            if clock != null:
                clock.stop()
        ui.set("runtime_ready",false)
        ui.queue_free()
        ui = null
    if qa_path.begins_with(QA_PREFIX):
        for suffix in ["",".tmp",".bak"]:
            var f: String = qa_path+str(suffix)
            if FileAccess.file_exists(f):
                DirAccess.remove_absolute(ProjectSettings.globalize_path(f))

func _run() -> void:
    root.size = Vector2i(1280,720)
    qa_path = QA_PREFIX+str(OS.get_process_id())+".json"
    _cleanup()
    ProjectSettings.set_setting("runtime/live_save_path",qa_path)
    var packed := load("res://scenes/p3/p3_2_landscape_sect.tscn") as PackedScene
    if not _check(packed != null,"main live scene missing"):
        return
    ui = packed.instantiate() as Control
    if not _check(ui != null,"main live scene failed to instantiate"):
        return
    root.add_child(ui)
    await process_frame
    var state: SimulationState = ui.get("state")
    var runtime: LiveGameRuntimeV2 = ui.get("runtime_session")
    if not _check(bool(ui.get("runtime_ready")) and state != null
            and runtime != null and runtime.owner.state == state,
            "P3.2 UI not bound to canonical New Game runtime"):
        return

    # Freeze wall-clock advancement during this command/save UI contract test.
    # Combat cadence and offline progression are covered by simulation tests.
    var poll_timer := ui.get("runtime_poll_timer") as Timer
    if poll_timer != null:
        poll_timer.stop()
    var autosave_timer := ui.get("autosave_timer") as Timer
    if autosave_timer != null:
        autosave_timer.stop()
    _freeze_test_clock(state)
    if not _check(state.disciples.size() == 6,
            "New Game baseline is not 6 authentic founder disciples"):
        return
    var candidates: Array = state.recruitment_candidates.keys()
    candidates.sort()
    if not _check(candidates.size() >= 2,"two genuine V2 recruitment candidates unavailable"):
        return
    var first_id := StringName(str(candidates[0]))
    var recruited := RecruitmentSystem.new().accept_candidate(state,first_id)
    if not _check(bool(recruited.get("ok",false))
            and DiscipleRealmProgressV2.progression_ready(state.disciples[first_id]),
            "first canonical V2 recruitment failed"):
        return
    ui.call("_open_pve_party_picker")
    var shade := ui.get_node_or_null("PvePartyPickerShade") as Control
    var start := ui.get_node_or_null(
        "PvePartyPickerShade/PvePartyPicker/PvePartyPickerStart") as Button
    var boss := ui.get_node_or_null(
        "PvePartyPickerShade/PvePartyPicker/PvePartyPickerBossStart") as Button
    var boss_claim := ui.get("b3_boss_claim_button") as Button
    var pve_history := ui.get("pve_party_picker_result_button") as Button
    if not _check(shade != null and shade.visible and start != null
            and boss != null and boss_claim != null and not boss_claim.visible
            and pve_history != null and not pve_history.visible
            and ui.get("pve_party_selected_ids").is_empty(),
            "P0 picker must not force six players or auto-select all hunters"):
        return
    var picker_panel := ui.get_node_or_null("PvePartyPickerShade/PvePartyPicker") as Panel
    if not _check(picker_panel != null,"party picker surface missing"):
        return
    var picker_surface := picker_panel.get_theme_stylebox("panel") as StyleBoxFlat
    if not _check(picker_surface != null,"party picker surface has no inspectable style"):
        return
    var boss_disabled_style := boss.get_theme_stylebox("disabled") as StyleBoxFlat
    if not _check(boss_disabled_style != null,"disabled Boss action has no inspectable style"):
        return
    var boss_disabled_contrast := _contrast_ratio(
        boss.get_theme_color("font_disabled_color"),boss_disabled_style.bg_color)
    if not _check(boss_disabled_contrast >= 4.5,
            "disabled Boss action contrast %.2f:1 is below 4.5:1" % boss_disabled_contrast):
        return
    var picker_list := ui.get("pve_party_picker_list") as GridContainer
    if not _check(picker_list != null,"party picker eligible list missing"):
        return
    var readable_rows := 0
    for child in picker_list.get_children():
        if not (child is CheckBox):
            continue
        readable_rows += 1
        var check := child as CheckBox
        if not _check(check.custom_minimum_size.y >= 44.0,
                "party member %s touch target is shorter than 44px" % check.name):
            return
        for state_name in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color"]:
            var contrast := _contrast_ratio(check.get_theme_color(state_name),picker_surface.bg_color)
            if not _check(contrast >= 4.5,
                    "party member %s %s contrast %.2f:1 is below 4.5:1" % [
                        check.name,state_name,contrast]):
                return
    if not _check(readable_rows > 0,"party picker has no eligible rows to review"):
        return
    var eligible_checks: Dictionary = ui.get("pve_party_picker_checks")
    var eligible_ids: Array = eligible_checks.keys()
    eligible_ids.sort()
    if not _check(eligible_ids.size() >= 6,
            "fresh playable roster should provide six actual Boss-candidate members"):
        return
    if not _check(V63FeatureGates.persisted_preview_overrides(state).is_empty()
            and not V63FeatureGates.is_enabled("boss_encounters"),
            "new Save unexpectedly enabled the V6.3 Boss preview gate"):
        return
    var six: Array[StringName] = []
    for raw_id in eligible_ids.slice(0,6):
        six.append(StringName(str(raw_id)))
    ui.set("pve_party_selected_ids",six)
    ui.call("_update_pve_party_picker_controls",eligible_ids.size())
    var boss_selector := ui.get("pve_party_picker_boss_selector") as OptionButton
    if not _check(boss.disabled and boss_selector != null and boss_selector.disabled
            and boss.text == "Boss chưa mở",
            "six real eligible members must not expose a Boss behind the default OFF gate"):
        return
    await ui.call("_start_v63_boss_for_picked_party")
    if not _check(not state.sect.v63_archive_opt_in
            and not state.sect.v63_skill_combat_opt_in
            and HuntingPveRunV2.active_single_encounter_id(state).is_empty()
            and (ui.get("pve_party_picker_feedback") as Label).text.contains("Săn thường vẫn mở"),
            "a programmatic Boss attempt turned on preview flags or started a battle"):
        return
    var one: Array[StringName] = [first_id]
    ui.set("pve_party_selected_ids",one)
    ui.call("_populate_pve_party_picker")
    if not _check(not start.disabled and boss.disabled
            and ui.get("pve_party_selected_ids").size() == 1,
            "one authentic V2 disciple cannot start solo while Boss stays six-only"):
        return
    _freeze_test_clock(state)
    await ui.call("_start_multicamp_hunt_for_picked_party")
    var encounter := HuntingPveRunV2.active_multicamp_id(state)
    var session := runtime.owner.get_active_multicamp_session(encounter)
    var feedback_label := ui.get("pve_party_picker_feedback") as Label
    var diagnostic := {
        "encounter":encounter,"session_exists":session != null,
        "feedback":feedback_label.text if feedback_label != null else "missing",
        "active_run_ids":state.sect.v2_pve_active_runs.keys(),
        "settlement_receipt_ids":state.sect.v2_pve_settlement_receipts.keys(),
        "state_same_owner":state == runtime.owner.state,
        "runtime_write_blocked":runtime.owner.runtime_write_blocked,
        "active_hunt_mode":str(ui.get("active_hunt_mode"))
    }
    if not _check(not encounter.is_empty() and session != null
            and PveDistributedWorldV1.enabled(session.camp_population)
            and session.battle._count_alive("disciple") == 1
            and session.battle.active,
            "player-facing P0 button failed to deploy one real recruit: "+JSON.stringify(diagnostic)):
        return
    var view := ui.get("b3_pve_world_view") as PveSectWorldViewV1
    var combat_hud := ui.get("v63_combat_hud") as V63CombatHudV1
    if not _check(view != null and combat_hud != null
            and str(combat_hud.get("selected_actor_id")) == str(first_id)
            and view.hunt_policy_ordered.has_connections()
            and view.move_ordered.has_connections(),
            "P3.2 entry must inspect the deployed member and retain P0 AUTO/HOLD/movement callbacks"):
        return
    if not _check(_pve_camera_viewport_inside_ground(view),
            "P3.2 camera shows the SubViewport clear area outside the playable ground"):
        return
    if not _check(view.select_actor_for_orders(str(first_id))
            and str(combat_hud.get("selected_actor_id")) == str(first_id),
            "map selection did not sync the combat HUD inspection to that disciple"):
        return
    var hunt_feedback := ui.get("b3_hunt_feedback") as Label
    var error_feedback_color := hunt_feedback.get_theme_color("font_color") if hunt_feedback != null else Color.TRANSPARENT
    var row_ids: Array = combat_hud.get("_party_row_actor_ids")
    var rows: Array = combat_hud.get("_party_rows")
    var first_row_index := row_ids.find(str(first_id))
    var auto_button := view.get("_hunt_auto_button") as Button
    var hold_button := view.get("_hunt_hold_button") as Button
    if not _check(first_row_index >= 0 and first_row_index < rows.size()
            and auto_button != null and hold_button != null,
            "combat HUD did not expose the real deployed disciple row or hunt commands"):
        return
    view.selected_actor_ids.clear()
    view.world.pve_selected_actor_ids.clear()
    view.refresh_hunt_controls()
    (rows[first_row_index] as Button).pressed.emit()
    if not _check(view.selected_actor_ids.size() == 1
            and str(view.selected_actor_ids[0]) == str(first_id)
            and view.world.pve_selected_actor_ids.has(str(first_id))
            and not auto_button.disabled and not hold_button.disabled,
            "HUD row selection did not select the live world actor and enable its real hunt commands"):
        return
    var move_order_events: Array = []
    var move_order_observer := func(actor_ids: Array,destination: Vector2) -> void:
        move_order_events.append({"actors":actor_ids,"destination":destination})
    view.move_ordered.connect(move_order_observer)
    view.camera_center = Vector2(80.0,80.0)
    var camera_before_touch_drag := view.world.camera.position
    var touch_start := InputEventScreenTouch.new()
    touch_start.index = 0
    touch_start.position = Vector2(500,500)
    touch_start.pressed = true
    view._handle_pointer_event(touch_start)
    var touch_drag := InputEventScreenDrag.new()
    touch_drag.index = 0
    touch_drag.position = Vector2(532,500)
    touch_drag.relative = Vector2(32,0)
    view._handle_pointer_event(touch_drag)
    var touch_end := InputEventScreenTouch.new()
    touch_end.index = 0
    touch_end.position = Vector2(532,500)
    touch_end.pressed = false
    view._handle_pointer_event(touch_end)
    view.move_ordered.disconnect(move_order_observer)
    var touch_drag_panned := view.world.camera.position.distance_to(camera_before_touch_drag) > 0.1
    view.camera_center = Vector2(16.0,16.0)
    if not _check(move_order_events.is_empty() and touch_drag_panned
            and _pve_camera_viewport_inside_ground(view),
            "touch swipe must pan inside the authored ground without issuing a move order or exposing the SubViewport clear area"):
        return
    view.move_ordered.connect(move_order_observer)
    view.camera_zoom = 0.8
    view.camera_center = Vector2(16.0,16.0)
    var zoom_before_pinch := view.camera_zoom
    var pinch_first := InputEventScreenTouch.new()
    pinch_first.index = 0
    pinch_first.position = Vector2(420,340)
    pinch_first.pressed = true
    view._handle_pointer_event(pinch_first)
    var pinch_second := InputEventScreenTouch.new()
    pinch_second.index = 1
    pinch_second.position = Vector2(620,340)
    pinch_second.pressed = true
    view._handle_pointer_event(pinch_second)
    var pinch_drag := InputEventScreenDrag.new()
    pinch_drag.index = 1
    pinch_drag.position = Vector2(680,340)
    pinch_drag.relative = Vector2(60,0)
    view._handle_pointer_event(pinch_drag)
    var pinch_release_first := InputEventScreenTouch.new()
    pinch_release_first.index = 0
    pinch_release_first.position = Vector2(420,340)
    pinch_release_first.pressed = false
    view._handle_pointer_event(pinch_release_first)
    var pinch_release_second := InputEventScreenTouch.new()
    pinch_release_second.index = 1
    pinch_release_second.position = Vector2(680,340)
    pinch_release_second.pressed = false
    view._handle_pointer_event(pinch_release_second)
    view.move_ordered.disconnect(move_order_observer)
    if not _check(view.camera_zoom > zoom_before_pinch and move_order_events.is_empty(),
            "two-finger pinch must zoom without emitting a disciple move order"):
        return
    var move_actor_before: Dictionary = session.battle.actors[str(first_id)]
    var move_start: Vector2 = move_actor_before.get("position",Vector2.ZERO)
    var move_target_cell := PveOpenWorldTopologyV1._nearest_walkable(
        session.battle.world_navigation,
        Vector2i(floori(move_start.x)+5,floori(move_start.y)+2))
    if not _check(move_target_cell.x >= 0,
            "could not find a real reachable Source A cell for the movement-feedback journey"):
        return
    _freeze_test_clock(state)
    await ui.call("_on_open_world_move_ordered",[str(first_id)],
        Vector2(move_target_cell)+Vector2(0.5,0.5))
    var moved_actor: Dictionary = session.battle.actors[str(first_id)]
    var moved_goal: Dictionary = view._selected_move_goal_feedback()
    var actual_move_goal: Vector2 = moved_actor.get("move_order_position",Vector2.ZERO)
    var feedback_destination: Vector2 = moved_goal.get("destination",Vector2.INF)
    if not _check(bool(moved_actor.get("move_order_active",false))
            and int(moved_goal.get("count",0)) == 1
            and feedback_destination.distance_to(actual_move_goal) < 0.01,
            "live movement feedback did not use the durable actor destination"):
        return
    var move_order_capture := OS.get_environment("TMB_PVE_MOVE_ORDER_CAPTURE_PATH")
    if not move_order_capture.is_empty():
        view.camera_zoom = 0.72
        view.camera_center = (move_start+actual_move_goal)*0.5
        await process_frame
        var move_order_frame := root.get_texture().get_image()
        if not _check(move_order_frame != null
                and move_order_frame.get_size() == Vector2i(1280,720)
                and move_order_frame.save_png(move_order_capture) == OK,
                "could not capture the live movement goal on the real PvE map"):
            return
    var movement_minimap_capture := OS.get_environment("TMB_PVE_MOVE_ORDER_MINIMAP_CAPTURE_PATH")
    if not movement_minimap_capture.is_empty():
        view.camera_center = Vector2(150.0,150.0)
        await process_frame
        var offscreen_goal := view._world_to_screen(actual_move_goal)
        var minimap_goal := view._minimap_point(actual_move_goal,view.minimap_inner_rect())
        if not _check(not view.map_rect().has_point(offscreen_goal)
                and view.minimap_inner_rect().has_point(minimap_goal),
                "movement goal probe did not place the saved target offscreen and on the minimap"):
            return
        var movement_minimap_frame := root.get_texture().get_image()
        if not _check(movement_minimap_frame != null
                and movement_minimap_frame.get_size() == Vector2i(1280,720)
                and movement_minimap_frame.save_png(movement_minimap_capture) == OK,
                "could not capture the offscreen movement goal on the minimap"):
            return
    var selected: Array[String] = view.selected_actor_ids.duplicate()
    _freeze_test_clock(state)
    await ui.call("_on_p0_hunt_policy_ordered",selected,"hold")
    if not _check(str(session.battle.actors[str(first_id)].get("hunt_policy","")) == "hold",
            "selected human HOLD command did not reach Combat V2 authority"):
        return
    if not _check(hunt_feedback != null and hunt_feedback.get_theme_color("font_color") != error_feedback_color,
            "successful hunting command is still styled with the error color"):
        return
    await ui.call("_on_p0_hunt_policy_ordered",selected,"invalid")
    if not _check(hunt_feedback != null
            and hunt_feedback.text.contains("Lệnh săn không hợp lệ")
            and hunt_feedback.get_theme_color("font_color") == error_feedback_color,
            "rejected hunting command did not retain the error styling"):
        return
    _freeze_test_clock(state)
    await ui.call("_close_p0_hunt_map")
    var close_diag := {
        "panel_parent_visible":ui.get("b3_hunt_panel").get_parent().visible,
        "battle_active":session.battle.active,
        "actor_present":session.battle.actors.has(str(first_id)),
        "encounter_after":HuntingPveRunV2.active_multicamp_id(state),
        "owner_encounter_after":HuntingPveRunV2.active_multicamp_id(runtime.owner.state),
        "state_same_owner":state == runtime.owner.state,
        "active_hunt_mode":str(ui.get("active_hunt_mode")),
        "feedback":(ui.get("pve_party_picker_feedback") as Label).text
    }
    if not _check(not ui.get("b3_hunt_panel").get_parent().visible
            and session.battle.active
            and session.battle.actors.has(str(first_id))
            and HuntingPveRunV2.active_multicamp_id(state) == encounter,
            "closing the map must not withdraw or end the hunt: "+JSON.stringify(close_diag)):
        return
    ui.call("_open_pve_party_picker")
    if not _check(ui.get("b3_hunt_panel").get_parent().visible,
            "player quick-entry did not reopen the saved active world"):
        return
    var candidates_again: Array = state.recruitment_candidates.keys()
    candidates_again.sort()
    if not _check(not candidates_again.is_empty(),
            "second authentic V2 candidate is missing"):
        return
    var second_id := StringName(str(candidates_again[0]))
    var recruited_second := RecruitmentSystem.new().accept_candidate(state,second_id)
    if not _check(bool(recruited_second.get("ok",false))
            and DiscipleRealmProgressV2.progression_ready(state.disciples[second_id]),
            "second authentic recruit failed at legitimate Residence capacity"):
        return
    ui.call("_open_p0_join_picker")
    var next: Array[StringName] = [second_id]
    ui.set("pve_party_selected_ids",next)
    ui.call("_populate_pve_party_picker")
    if not _check(bool(ui.get("pve_party_picker_join_mode"))
            and not start.disabled and boss.disabled,
            "live-world add-one picker blocked or Boss incorrectly enabled"):
        return
    _freeze_test_clock(state)
    await ui.call("_start_multicamp_hunt_for_picked_party")
    if not _check(session.battle._count_alive("disciple") == 2
            and session.battle.actors.has(str(second_id))
            and state.disciples[second_id].active_pve_encounter_id == encounter,
            "second recruit did not join active P0 world"):
        return
    if not _check(StringName(str(ui.get("b3_hunt_disciple_id"))) == second_id,
            "opening the joined disciple's view was overwritten by another party member"):
        return
    ui.call("_refresh_multicamp_hunt_panel")
    if not _check(str(combat_hud.get("selected_actor_id")) == str(second_id),
            "authority refresh stopped inspecting the joined disciple selected by the player"):
        return
    if not _check(view.select_actor_for_orders(str(second_id))
            and str(combat_hud.get("selected_actor_id")) == str(second_id),
            "joined disciple map selection did not update inspected skills in the combat HUD"):
        return
    var first_injury_before: int = state.disciples[first_id].injury_level
    var second_injury_before: int = state.disciples[second_id].injury_level
    state.disciples[first_id].injury_level = 1
    state.disciples[second_id].injury_level = 2
    var defeat_return_action: Dictionary = ui.call(
        "_p0_result_return_action","defeat",session.battle)
    var retreat_return_action: Dictionary = ui.call(
        "_p0_result_return_action","timeout_retreat",session.battle)
    var recovery_member: DiscipleState = state.disciples[second_id]
    var recovery_navigation_ok := str(defeat_return_action.get("text","")) == "Kiểm tra thương thế" \
        and str(defeat_return_action.get("actor_id","")) == str(second_id) \
        and str(defeat_return_action.get("tooltip","" )).contains(recovery_member.display_name) \
        and str(defeat_return_action.get("tooltip","" )).contains("không tự thay đổi") \
        and str(retreat_return_action.get("text","")) == "Đóng kết quả"
    state.disciples[first_id].injury_level = first_injury_before
    state.disciples[second_id].injury_level = second_injury_before
    if not _check(recovery_navigation_ok,
            "defeat result must route to the most injured member without auto-healing"):
        return
    _freeze_test_clock(state)
    await ui.call("_withdraw_selected_p0_hunter")
    var single_return := ui.get("p0_single_hunter_return_confirmation") as ConfirmationDialog
    if not _check(single_return != null and single_return.visible
            and StringName(str(ui.get("p0_pending_withdraw_actor_id"))) == second_id
            and session.battle.active and session.battle._count_alive("disciple") == 2,
            "single-member withdrawal must ask before changing the active party"):
        return
    var single_return_capture := OS.get_environment("TMB_PVE_SINGLE_RETURN_CONFIRM_CAPTURE_PATH")
    if not single_return_capture.is_empty():
        await process_frame
        var single_return_frame := root.get_texture().get_image()
        if not _check(single_return_frame != null
                and single_return_frame.get_size() == Vector2i(1280,720)
                and single_return_frame.save_png(single_return_capture) == OK,
                "could not capture the real single-member return confirmation"):
            return
    single_return.get_cancel_button().pressed.emit()
    if not _check(not single_return.visible
            and str(ui.get("p0_pending_withdraw_actor_id")).is_empty()
            and session.battle.active and session.battle._count_alive("disciple") == 2,
            "canceling single-member return changed the active PvE party"):
        return
    await ui.call("_withdraw_selected_p0_hunter")
    var returning_disciple: DiscipleState = state.disciples[second_id]
    var confirm_single_return := single_return.get_ok_button()
    if not _check(single_return.visible
            and single_return.dialog_text.contains(returning_disciple.display_name)
            and single_return.dialog_text.contains("HP")
            and confirm_single_return.text == "Rút người này",
            "single-member confirmation does not identify the selected disciple and action"):
        return
    confirm_single_return.pressed.emit()
    for _frame in range(120):
        await process_frame
        if not session.battle.actors.has(str(second_id)):
            break
    if not _check(session.battle.active
            and session.battle._count_alive("disciple") == 1
            and session.battle.actors.has(str(first_id))
            and not session.battle.actors.has(str(second_id))
            and state.disciples[second_id].active_pve_encounter_id.is_empty(),
            "return-one button ended the world or left a ghost participant"):
        return
    if not _check(FileAccess.file_exists(qa_path),
            "SaveService did not produce isolated persisted New Game"):
        return

    # Exercise the actual Boss reward button from a durable terminal snapshot.
    # The test fixture supplies a resolved win; combat outcome remains covered
    # by the simulation Boss regression tests above.
    _freeze_test_clock(state)
    var whole_team_return := ui.get("p0_whole_team_return_confirmation") as ConfirmationDialog
    var return_button := ui.get("b3_hunt_return_button") as Button
    if not _check(whole_team_return != null and return_button != null
            and return_button.text == "Rút tổ đội",
            "active multicamp return must be labelled and protected as a whole-team action"):
        return
    return_button.pressed.emit()
    if not _check(whole_team_return.visible
            and HuntingPveRunV2.active_multicamp_id(state) == encounter,
            "opening whole-team confirmation ended the saved hunt before a choice"):
        return
    var whole_team_return_capture := OS.get_environment("TMB_PVE_TEAM_RETURN_CONFIRM_CAPTURE_PATH")
    if not whole_team_return_capture.is_empty():
        await process_frame
        var whole_team_return_frame := root.get_texture().get_image()
        if not _check(whole_team_return_frame != null
                and whole_team_return_frame.get_size() == Vector2i(1280,720)
                and whole_team_return_frame.save_png(whole_team_return_capture) == OK,
                "could not capture the real whole-team return confirmation"):
            return
    whole_team_return.get_cancel_button().pressed.emit()
    if not _check(not whole_team_return.visible
            and HuntingPveRunV2.active_multicamp_id(state) == encounter,
            "choosing continue did not leave the hunt active visible=%s active=%s" % [
                str(whole_team_return.visible),HuntingPveRunV2.active_multicamp_id(state)]):
        return
    return_button.pressed.emit()
    whole_team_return.get_ok_button().pressed.emit()
    for _frame in range(120):
        await process_frame
        if HuntingPveRunV2.active_multicamp_id(state).is_empty():
            break
    var return_save: Dictionary = await ui.call("_save_runtime_async_barrier")
    if not _check(HuntingPveRunV2.active_multicamp_id(state).is_empty(),
            "confirming whole-team return did not close the isolated P0 world"):
        return
    if not _check(bool(return_save.get("ok",false)),
            "whole-team confirmation did not finish a canonical SaveService barrier: "+str(return_save)):
        return
    var hunt_panel := ui.get("b3_hunt_panel") as Control
    if not _check(hunt_panel != null and hunt_panel.get_parent().visible
            and (ui.get("b3_hunt_title") as Label).text.contains("KẾT QUẢ SĂN")
            and (ui.get("b3_hunt_title") as Label).text.contains("RÚT VỀ TÔNG MÔN")
            and return_button.text == "Đóng kết quả",
            "whole-team retreat did not leave its saved result open for player review"):
        return
    var terminal_world_status := ui.get("b3_hunt_world_status") as Label
    if not _check(terminal_world_status != null
            and terminal_world_status.text.contains("Chưa hạ gục · chưa có thưởng")
            and not terminal_world_status.text.contains("Thưởng: Tu Vi"),
            "zero-kill retreat result still advertises rewards that were not earned"):
        return
    var result_actions_hidden := true
    var visible_result_actions: Array[String] = []
    for raw_control in [ui.get("b3_hunt_auto_button"),ui.get("p0_add_hunter_button"),
            ui.get("p0_withdraw_hunter_button"),ui.get("p0_close_map_button"),
            view.get("_hunt_auto_button"),view.get("_hunt_hold_button"),
            view.get("_hunt_group_select_button")]:
        var result_action := raw_control as Button
        if result_action == null or result_action.visible:
            result_actions_hidden = false
            visible_result_actions.append("missing" if result_action == null else result_action.name)
    if not _check(result_actions_hidden,
            "saved result still exposes live hunt commands or group selection: "
            +str(visible_result_actions)):
        return
    var whole_team_result_capture := OS.get_environment("TMB_PVE_TEAM_RETURN_RESULT_CAPTURE_PATH")
    if not whole_team_result_capture.is_empty():
        await process_frame
        var whole_team_result_frame := root.get_texture().get_image()
        if not _check(whole_team_result_frame != null
                and whole_team_result_frame.get_size() == Vector2i(1280,720)
                and whole_team_result_frame.save_png(whole_team_result_capture) == OK,
                "could not capture the saved whole-team retreat result"):
            return
    var result_selection: Array[String] = view.selected_actor_ids.duplicate()
    view.selected_actor_ids = [str(first_id)]
    view._publish_selection()
    move_order_events.clear()
    view.move_ordered.connect(move_order_observer)
    view._focus_minimap(view.minimap_inner_rect().get_center())
    view.move_ordered.disconnect(move_order_observer)
    var terminal_policy_events: Array = []
    var terminal_policy_observer := func(actor_ids: Array,policy: String) -> void:
        terminal_policy_events.append({"actors":actor_ids,"policy":policy})
    view.hunt_policy_ordered.connect(terminal_policy_observer)
    view._emit_hunt_policy("auto")
    view.hunt_policy_ordered.disconnect(terminal_policy_observer)
    view.selected_actor_ids = result_selection
    view._publish_selection()
    if not _check(move_order_events.is_empty() and terminal_policy_events.is_empty(),
            "terminal map accepted a movement or hunting-policy command"):
        return
    var hunt_result_id := str(ui.call("_latest_multicamp_result_id"))
    var hunt_result: Dictionary = state.sect.v2_pve_settlement_receipts.get(hunt_result_id,{})
    if not _check(not hunt_result_id.is_empty()
            and str(hunt_result.get("mode","")) == "multicamp"
            and str(hunt_result.get("outcome","")) == "timeout_retreat"
            and hunt_result.get("battle",{}) is Dictionary,
            "returning from the real P0 world did not preserve its terminal receipt for history"):
        return
    var runtime_state_before_hunt_reload := state
    var loaded_hunt_state: SimulationState = SaveService.new().load_from_path(qa_path)
    if not _check(loaded_hunt_state != null
            and loaded_hunt_state.sect.v2_pve_settlement_receipts.has(hunt_result_id),
            "ordinary-hunt terminal receipt did not survive SaveService cold reload"):
        return
    # Project a defeat-only receipt over this saved battle snapshot to exercise
    # the recovery navigation in the real UI. This test fixture is in-memory;
    # combat outcome and settlement authority remain covered by simulation tests.
    var original_hunt_outcome := str(hunt_result.get("outcome",""))
    var first_injury_before_recovery: int = state.disciples[first_id].injury_level
    var first_recovery_tick_before: int = state.disciples[first_id].injury_recover_at_tick
    var first_hp_before_recovery: float = state.disciples[first_id].hp
    var first_wallet_before_recovery: int = state.disciples[first_id].spirit_stones
    state.disciples[first_id].injury_level = 1
    state.disciples[first_id].injury_recover_at_tick = state.tick+120
    state.disciples[first_id].spirit_stones = 500
    hunt_result["outcome"] = "defeat"
    state.sect.v2_pve_settlement_receipts[hunt_result_id] = hunt_result
    ui.call("_refresh_multicamp_hunt_panel")
    var injury_disciple: DiscipleState = state.disciples[first_id]
    if not _check(return_button.text == "Kiểm tra thương thế"
            and return_button.tooltip_text.contains(injury_disciple.display_name)
            and return_button.tooltip_text.contains("HP và Injury không tự thay đổi"),
            "defeat receipt did not surface the recovery-profile action for its injured party"):
        return
    return_button.pressed.emit()
    for _frame in range(4):
        await process_frame
    var recovery_profile := ui.find_child("DiscipleDeepScreen",true,false) as Control
    var recovery_profile_text := recovery_profile.find_child(
        "DiscipleTabContentText",true,false) as Label if recovery_profile != null else null
    var clinic_action := recovery_profile.find_child(
        "SectInjuryTreatmentAction",true,false) as Button if recovery_profile != null else null
    var treatment_quote := PveInjuryTreatmentV1.quote(state,state.disciples[first_id])
    var treatment_cost := int(treatment_quote.get("cost",0))
    var profile_route_ok: bool = not hunt_panel.get_parent().visible \
        and bool(ui.get("opened_disciple_profile")) \
        and StringName(str(ui.get("selected_id"))) == first_id \
        and recovery_profile != null and recovery_profile.visible \
        and recovery_profile_text != null and recovery_profile_text.text.contains("Trọng thương") \
        and recovery_profile_text.text.contains("cần %d LT cá nhân" % treatment_cost) \
        and recovery_profile_text.text.contains("hiện có 500") \
        and recovery_profile_text.text.contains("thiếu %d" % maxi(0,treatment_cost-500)) \
        and clinic_action != null and clinic_action.disabled \
        and clinic_action.tooltip_text.contains("còn thiếu") \
        and state.disciples[first_id].injury_level == 1 \
        and state.disciples[first_id].injury_recover_at_tick == state.tick+120 \
        and is_equal_approx(state.disciples[first_id].hp,first_hp_before_recovery)
    if not _check(profile_route_ok,
            "defeat result did not open the injured disciple's full profile without auto-treatment"):
        return
    var recovery_profile_capture := OS.get_environment("TMB_PVE_DEFEAT_RECOVERY_PROFILE_CAPTURE_PATH")
    if not recovery_profile_capture.is_empty():
        await process_frame
        var recovery_profile_frame := root.get_texture().get_image()
        if not _check(recovery_profile_frame != null
                and recovery_profile_frame.get_size() == Vector2i(1280,720)
                and recovery_profile_frame.save_png(recovery_profile_capture) == OK,
                "could not capture the live injury-recovery disciple profile"):
            return
    hunt_result["outcome"] = original_hunt_outcome
    state.disciples[first_id].injury_level = first_injury_before_recovery
    state.disciples[first_id].injury_recover_at_tick = first_recovery_tick_before
    state.disciples[first_id].spirit_stones = first_wallet_before_recovery
    if not _check(not hunt_panel.get_parent().visible
            and state.sect.v2_pve_settlement_receipts.has(hunt_result_id),
            "opening recovery hid the result or removed its durable receipt"):
        return
    state = loaded_hunt_state
    ui.set("state",state)
    ui.call("_open_pve_party_picker")
    pve_history = ui.get("pve_party_picker_result_button") as Button
    if not _check(pve_history != null and pve_history.visible
            and pve_history.text.contains("Săn gần nhất")
            and pve_history.text.contains("Săn tự do"),
            "PvE entry does not expose the latest saved ordinary-hunt result"):
        return
    var history_button := ui.get("pve_party_picker_history_button") as Button
    if not _check(history_button != null and history_button.visible
            and history_button.text == "Nhật ký PvE",
            "PvE entry does not expose the saved hunt-history browser"):
        return
    var history_entry_capture := OS.get_environment("TMB_PVE_HISTORY_ENTRY_CAPTURE_PATH")
    if not history_entry_capture.is_empty():
        await process_frame
        var history_entry_frame := root.get_texture().get_image()
        if not _check(history_entry_frame != null
                and history_entry_frame.get_size() == Vector2i(1280,720)
                and history_entry_frame.save_png(history_entry_capture) == OK,
                "could not capture the real PvE entry with the saved-result button"):
            return
    history_button.pressed.emit()
    await process_frame
    var history_panel := ui.get("pve_party_picker_history_panel") as Control
    var history_list := ui.get("pve_party_picker_history_list") as VBoxContainer
    var saved_history_row := history_list.get_node_or_null("PveHistoryRow_0") as Button \
        if history_list != null else null
    if not _check(history_panel != null and history_panel.visible
            and saved_history_row != null
            and saved_history_row.text.contains("Săn tự do")
            and saved_history_row.text.contains("hạ 0"),
            "saved PvE history does not show the actual persisted hunt receipt"):
        return
    var history_close := history_panel.get_node_or_null("PvePartyPickerHistoryClose") as Button
    if not _check(history_close != null,"PvE history browser is missing its return control"):
        return
    history_close.pressed.emit()
    await process_frame
    if not _check(not history_panel.visible
            and (ui.get("pve_party_picker_shade") as Control).visible,
            "history return control should return to the party picker"):
        return
    history_button.pressed.emit()
    await process_frame
    saved_history_row = history_list.get_node_or_null("PveHistoryRow_0") as Button
    if not _check(history_panel.visible and saved_history_row != null,
            "PvE history browser failed to reopen after returning to the picker"):
        return
    # Exercise pagination with temporary in-memory copies of this authentic
    # terminal receipt. These copies are never saved or opened as combat; the
    # original Save receipt is restored before the view-only result check.
    var receipts_before_page_fixture := state.sect.v2_pve_settlement_receipts.duplicate(true)
    var terminal_receipt_for_page: Dictionary = receipts_before_page_fixture.get(hunt_result_id,{})
    for fixture_index in range(8):
        var fixture_receipt := terminal_receipt_for_page.duplicate(true)
        fixture_receipt["settled_tick"] = int(terminal_receipt_for_page.get("settled_tick",0))+fixture_index+1
        state.sect.v2_pve_settlement_receipts["pve:history_fixture:%02d" % fixture_index] = fixture_receipt
    ui.call("_refresh_pve_result_history")
    var history_next_page := history_panel.get_node_or_null("PveHistoryNextPage") as Button
    var history_page_label := history_panel.get_node_or_null("PveHistoryPageLabel") as Label
    if not _check(history_next_page != null and not history_next_page.disabled
            and history_page_label != null and history_page_label.text == "TRANG 1 / 2",
            "PvE history did not expose a second page when more than eight saved receipts exist"):
        return
    history_next_page.pressed.emit()
    await process_frame
    var paged_actual_row := history_list.get_node_or_null("PveHistoryRow_8") as Button
    if not _check(history_page_label.text == "TRANG 2 / 2"
            and paged_actual_row != null
            and paged_actual_row.text.contains("Săn tự do")
            and paged_actual_row.text.contains("hạ 0"),
            "older authentic hunt receipt was inaccessible after the first eight rows"):
        return
    state.sect.v2_pve_settlement_receipts = receipts_before_page_fixture
    ui.call("_open_pve_result_history")
    await process_frame
    saved_history_row = history_list.get_node_or_null("PveHistoryRow_0") as Button
    if not _check(history_page_label.text == "TRANG 1 / 1" and saved_history_row != null,
            "history fixture did not restore the original single saved receipt"):
        return
    var history_list_capture := OS.get_environment("TMB_PVE_HISTORY_LIST_CAPTURE_PATH")
    if not history_list_capture.is_empty():
        await process_frame
        var history_list_frame := root.get_texture().get_image()
        if not _check(history_list_frame != null
                and history_list_frame.get_size() == Vector2i(1280,720)
                and history_list_frame.save_png(history_list_capture) == OK,
                "could not capture the real saved PvE history screen"):
            return
    var receipts_before_history_review := state.sect.v2_pve_settlement_receipts.duplicate(true)
    saved_history_row.pressed.emit()
    await process_frame
    if not _check(not (ui.get("pve_party_picker_shade") as Control).visible
            and str(ui.get("active_hunt_mode")) == "multicamp"
            and str(ui.get("multicamp_encounter_id")) == hunt_result_id
            and (ui.get("b3_hunt_title") as Label).text.contains("KẾT QUẢ SĂN")
            and (ui.get("b3_hunt_title") as Label).text.contains("RÚT VỀ TÔNG MÔN")
            and (ui.get("b3_hunt_world_status") as Label).text.contains("đã hạ")
            and state.sect.v2_pve_settlement_receipts == receipts_before_history_review,
            "saved hunt-history row did not reopen the exact receipt as a view-only terminal result"):
        return
    var hunt_capture := OS.get_environment("TMB_PVE_RESULT_CAPTURE_PATH")
    if not hunt_capture.is_empty():
        await process_frame
        var hunt_frame := root.get_texture().get_image()
        if not _check(hunt_frame != null and hunt_frame.get_size() == Vector2i(1280,720)
                and hunt_frame.save_png(hunt_capture) == OK,
                "could not capture the actual saved ordinary-hunt result screen"):
            return
    pve_history.pressed.emit()
    await process_frame
    if not _check(str(ui.get("multicamp_encounter_id")) == hunt_result_id
            and (ui.get("b3_hunt_title") as Label).text.contains("KẾT QUẢ SĂN")
            and state.sect.v2_pve_settlement_receipts == receipts_before_history_review,
            "direct latest-result action changed the saved hunt while reopening its view"):
        return
    state = runtime_state_before_hunt_reload
    ui.set("state",state)
    state.sect.p3_7_resources_enabled = true
    state.sect.v63_archive_opt_in = true
    state.sect.v63_skill_combat_opt_in = true
    state.sect.v2_pve_selected_levels["thanh_truc_lam"] = 1
    var boss_result_id := "pve:v63_boss:ui_claim:%d:%d" % [state.seed,state.sect.v2_pve_settlement_receipts.size()]
    var boss_party := [{"disciple_id":str(first_id),"party_id":"p0_ui_boss_claim",
        "role":"frontline","position":Vector2(8.0,8.0),"realm":1,"floor":1,
        "body_realm":1,"body_floor":1}]
    var boss_session := HuntingPveRunV2.new()
    var boss_started := boss_session.begin(state,"thanh_truc_lam",boss_result_id,
        902106,boss_party,BOSS_ID,PREVIEW)
    if not _check(not boss_started.get("ok",false)
            and boss_started.get("reason","")=="boss_party_realm_required"
            and boss_started.get("required_floor",0)==5,
            "R24 must reject the underleveled team before the terminal UI fixture"):
        return
    # Controlled terminal UI fixture only. No earned Boss progression is asserted.
    state.disciples[first_id].v2_realm_progress["cultivation"]["floor"] = 5
    boss_party[0]["floor"] = 5
    boss_session = HuntingPveRunV2.new()
    boss_started = boss_session.begin(state,"thanh_truc_lam",boss_result_id,
        902106,boss_party,BOSS_ID,PREVIEW)
    if not _check(bool(boss_started.get("ok",false)),
            "could not create isolated terminal Boss UI fixture: " + str(boss_started)):
        return
    var fixture_boss_found := false
    for raw_actor_id in boss_session.battle.actors.keys():
        var actor: Dictionary = boss_session.battle.actors[raw_actor_id]
        if str(actor.get("side","")) == "monster":
            actor["hp"] = 0.0
            fixture_boss_found = fixture_boss_found or str(actor.get("v63_boss_id","")) == BOSS_ID
    boss_session.battle.active = false
    boss_session.battle.outcome = "win"
    if not _check(fixture_boss_found,"isolated Boss fixture is missing the authored encounter actor"):
        return
    var terminal_checkpoint := boss_session._persist_live_state()
    if not _check(bool(terminal_checkpoint.get("ok",false)),
            "terminal Boss snapshot did not persist: " + str(terminal_checkpoint)):
        return
    var terminal_settlement := boss_session._settle_terminal()
    if not _check(bool(terminal_settlement.get("ok",false)),
            "canonical Boss terminal settlement failed: " + str(terminal_settlement)):
        return
    _freeze_test_clock(state)
    var terminal_save: Dictionary = await ui.call("_save_runtime_async_barrier")
    if not _check(bool(terminal_save.get("ok",false)),
            "canonical Boss terminal receipt did not reach SaveService: " + str(terminal_save)):
        return
    ui.call("_open_v63_boss_panel",first_id,boss_result_id)
    var boss_save_button := ui.get("b3_hunt_save_button") as Button
    if not _check(boss_claim.visible and not boss_claim.disabled
            and boss_save_button != null and not boss_save_button.disabled
            and (ui.get("b3_hunt_feedback") as Label).text.is_empty(),
            "saved Boss win did not expose the enabled real claim control; receipt="
            + JSON.stringify(state.sect.v2_pve_settlement_receipts.get(boss_result_id,{}))
            + " active=" + HuntingPveRunV2.active_single_encounter_id(state)
            + " write_ready=" + str(ui.call("_runtime_ui_write_ready"))
            + " save_disabled=" + str(boss_save_button.disabled if boss_save_button != null else "missing")):
        return
    var boss_save_surface := boss_save_button.get_theme_stylebox("normal") as StyleBoxFlat
    if not _check(boss_save_surface != null
            and _contrast_ratio(boss_save_button.get_theme_color("font_color"),boss_save_surface.bg_color) >= 4.5,
            "Boss result Save button text does not meet readable contrast"):
        return
    var capture_path := OS.get_environment("TMB_BOSS_CLAIM_CAPTURE_PATH")
    if not capture_path.is_empty():
        await process_frame
        var claim_frame := root.get_texture().get_image()
        if not _check(claim_frame != null and claim_frame.get_size() == Vector2i(1280,720)
                and claim_frame.save_png(capture_path) == OK,
                "could not save the actual terminal Boss claim screen"):
            return
    _freeze_test_clock(state)
    await ui.call("_claim_v63_boss_rewards")
    var claimed_boss_receipt: Dictionary = state.sect.v2_pve_settlement_receipts.get(boss_result_id,{})
    var claimed_boss_items: Dictionary = claimed_boss_receipt.get("items",{})
    if not _check(state.sect.v2_pve_reward_claims.has(boss_result_id)
            and bool(claimed_boss_receipt.get("reward_claimed",false))
            and str(claimed_boss_receipt.get("v63_boss_id","")) == BOSS_ID
            and not claimed_boss_items.is_empty()
            and not state.sect.v2_pve_active_runs.has(boss_result_id)
            and not boss_claim.visible,
            "real UI Boss claim did not settle items, receipt, active snapshot and button together"):
        return
    var loaded_boss_state: SimulationState = SaveService.new().load_from_path(qa_path)
    if not _check(loaded_boss_state != null
            and loaded_boss_state.sect.v2_pve_reward_claims.has(boss_result_id),
            "real UI Boss claim did not survive SaveService cold reload"):
        return
    state = loaded_boss_state
    ui.set("state",state)
    ui.set("active_hunt_mode","v63_boss")
    ui.set("multicamp_encounter_id","")
    ui.call("_refresh_v63_boss_panel")
    var result_facts := ui.get("b3_hunt_facts") as Label
    var result_panel := ui.get("b3_hunt_facts_panel") as Control
    var result_arena := ui.get("b3_hunt_arena") as Control
    if not _check(result_facts != null and result_facts.text.contains("Thiết Giáp Sơn Viên")
            and result_facts.text.contains("Chiến lợi phẩm đã vào Kho")
            and (ui.get("b3_hunt_title") as Label).text.contains("THIẾT GIÁP SƠN VIÊN")
            and not boss_claim.visible and result_panel != null and result_panel.size.x >= 800.0
            and result_arena != null and not result_arena.visible,
            "latest saved Boss settlement/result is not visible after cold reload: "
            + (result_facts.text if result_facts != null else "missing facts panel")):
        return
    state.sect.v63_archive_opt_in = false
    state.sect.v63_skill_combat_opt_in = false
    ui.set("state",state)
    ui.call("_open_pve_party_picker")
    pve_history = ui.get("pve_party_picker_result_button") as Button
    if not _check(pve_history != null and pve_history.visible
            and pve_history.text.contains("Boss gần nhất")
            and pve_history.text.contains("Thiết Giáp Sơn Viên")
            and boss.disabled and boss.text == "Boss chưa mở",
            "saved Boss result should remain viewable from PvE entry while the Boss start gate stays OFF"):
        return
    var boss_brief_title := ui.get("pve_party_picker_boss_title") as Label
    var boss_brief_details := ui.get("pve_party_picker_boss_details") as Label
    var boss_brief_gate := ui.get("pve_party_picker_boss_gate") as Label
    var boss_art_frame := ui.get("pve_party_picker_boss_art_frame") as Panel
    var boss_art := ui.get("pve_party_picker_boss_art") as TextureRect
    if not _check(boss_brief_title != null and boss_brief_title.text.contains("Thiết Giáp Sơn Viên")
            and boss_brief_details != null and boss_brief_details.text.contains("Cảnh 1, tầng 5")
            and boss_brief_details.text.contains("Đội:")
            and boss_brief_details.text.contains("Đạt mốc:")
            and boss_brief_gate != null and boss_brief_gate.text.contains("Boss đang khóa")
            and boss_art_frame != null and boss_art_frame.visible
            and boss_art != null and boss_art.texture.resource_path.ends_with("thiet_giap_son_vien_ui_candidate.png"),
            "Boss briefing must show its mapped portrait, catalogue floor and unchanged OFF gate"):
        return
    var initial_boss_index := boss_selector.selected
    var alternate_boss_index := -1
    for index in range(boss_selector.item_count):
        if str(boss_selector.get_item_metadata(index)) != BOSS_ID:
            alternate_boss_index = index
            break
    if not _check(alternate_boss_index >= 0,"Boss selector needs an alternate catalogue entry for portrait mapping QA"):
        return
    boss_selector.select(alternate_boss_index)
    ui.call("_refresh_v63_boss_selection_details",alternate_boss_index)
    if not _check(not boss_art_frame.visible,"Thiết Giáp Sơn Viên portrait leaked onto another Boss identity"):
        return
    boss_selector.select(initial_boss_index)
    ui.call("_refresh_v63_boss_selection_details",initial_boss_index)
    if not _check(boss_art_frame.visible,"Thiết Giáp Sơn Viên portrait did not return with its catalogue identity"):
        return
    var picker_member_ids: Array = (ui.get("pve_party_picker_checks") as Dictionary).keys()
    if not _check(not picker_member_ids.is_empty(),"Boss picker test needs a real eligible roster row"):
        return
    var picker_member_id := first_id
    var readiness_row := (ui.get("pve_party_picker_checks") as Dictionary).get(picker_member_id) as CheckBox
    if not _check(readiness_row != null
            and readiness_row.text.contains("Boss: Đạt")
            and readiness_row.tooltip_text.contains("Boss C1 tầng 5: Đạt")
            and readiness_row.tooltip_text.contains("Tu Vi")
            and readiness_row.tooltip_text.contains("Luyện Thể"),
            "eligible roster row must show its canonical progression against the Boss floor"):
        return
    ui.call("_on_pve_party_member_toggled",true,picker_member_id)
    if not _check(boss_brief_details.text.contains("Đội: 1 / 30")
            and boss_brief_details.text.contains("Đạt mốc: 1"),
            "Boss briefing did not follow actual party selection and canonical Tu Vi/Luyện Thể readiness"):
        return
    ui.call("_on_pve_party_member_toggled",false,picker_member_id)
    pve_history.pressed.emit()
    await process_frame
    if not _check(not (ui.get("pve_party_picker_shade") as Control).visible
            and ui.get("multicamp_encounter_id") == boss_result_id
            and (ui.get("b3_hunt_title") as Label).text.contains("THIẾT GIÁP SƠN VIÊN"),
            "Boss history button did not reopen the saved result panel"):
        return
    # Older receipts may not have the additive boss ID field. Their validated
    # encounter key still resolves through the authored Boss catalogues.
    var legacy_defeat_id := "pve:v63_boss:%s:%d:999" % [BOSS_ID.validate_node_name(),state.seed]
    state.sect.v2_pve_settlement_receipts[legacy_defeat_id] = {
        "outcome":"defeat","settled_tick":state.tick+1,"members":{}
    }
    if not _check(str(ui.call("_v63_boss_display_name","",legacy_defeat_id)) == "Thiết Giáp Sơn Viên",
            "legacy encounter key did not resolve its Boss through the authored catalogue"):
        return
    ui.set("multicamp_encounter_id","")
    ui.call("_refresh_v63_boss_panel")
    result_facts = ui.get("b3_hunt_facts") as Label
    if not _check(result_facts != null and result_facts.text.contains("Thiết Giáp Sơn Viên")
            and result_facts.text.contains("Kết quả: Thất bại.")
            and not result_facts.text.contains("defeat") and not boss_claim.visible,
            "legacy Boss defeat receipt did not render with a player-facing result"):
        return
    print("PVE_P0_UI_PLAYER_ENTRY_PASS checks=%d" % checks)
    _cleanup()
    quit(0)
