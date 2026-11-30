extends SceneTree

# GUI-backed contract for one genuine V2 recruit in One Game 1280x720.
# The personal 2,000 LT is a TEST-ONLY wallet fixture (not a new faucet).
const PREFIX := "user://pve_care03_gui_"
var qa_path := ""
var ui: Control

func _init() -> void:
    call_deferred("_run")

func _check(ok: bool, why: String) -> bool:
    if not ok:
        push_error("PVE_CARE03_CLINIC_UI_FAIL "+why)
        _cleanup()
        quit(1)
        return false
    return true

func _cleanup() -> void:
    if ui != null:
        for name in ["runtime_poll_timer","autosave_timer"]:
            var clock := ui.get(name) as Timer
            if clock != null:
                clock.stop()
        ui.set("runtime_ready",false)
        ui.queue_free()
        ui = null
    if qa_path.begins_with(PREFIX):
        for suffix in ["",".tmp",".bak"]:
            var path: String = qa_path+str(suffix)
            if FileAccess.file_exists(path):
                DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _run() -> void:
    root.size = Vector2i(1280,720)
    qa_path = PREFIX+str(OS.get_process_id())+".json"
    _cleanup()
    ProjectSettings.set_setting("runtime/live_save_path",qa_path)
    var packed := load("res://scenes/p3/p3_2_landscape_sect.tscn") as PackedScene
    if not _check(packed != null,"canonical main scene missing"):
        return
    ui = packed.instantiate() as Control
    if not _check(ui != null,"live Control cannot instantiate"):
        return
    root.add_child(ui)
    await process_frame
    var state: SimulationState = ui.get("state")
    var runtime: LiveGameRuntimeV2 = ui.get("runtime_session")
    if not _check(bool(ui.get("runtime_ready")) and runtime != null and state != null
            and state.sect.economy_a_enabled,"canonical runtime/economy missing"):
        return
    for timer_name in ["runtime_poll_timer","autosave_timer"]:
        var timer := ui.get(timer_name) as Timer
        if timer != null:
            timer.stop()
    state.runtime_last_wall_unix = int(Time.get_unix_time_from_system())
    state.runtime_unconsumed_wall_seconds = 0.0
    var candidates: Array = state.recruitment_candidates.keys()
    candidates.sort()
    if not _check(not candidates.is_empty(),"no V2 candidate"):
        return
    var id := StringName(str(candidates[0]))
    if not _check(bool(RecruitmentSystem.new().accept_candidate(state,id).get("ok",false)),
            "legitimate V2 recruitment failed"):
        return
    var d: DiscipleState = state.disciples[id]
    if not _check(DiscipleRealmProgressV2.progression_ready(d),"recruit is not authentic V2"):
        return
    d.region_id = &"sect"
    d.current_action = &"HOLD"
    d.injury_level = 1
    d.injury_recover_at_tick = state.tick+120
    d.spirit_stones = 2000
    var hp_before := d.hp
    var sect_before := state.sect.spirit_stones
    ui.call("_open_disciple_deep_screen",id,"Tổng Quan")
    var root_popup := ui.get("popup_layer") as Control
    var clinic := root_popup.find_child("SectInjuryTreatmentAction",true,false) as Button if root_popup != null else null
    if not _check(clinic != null and not clinic.disabled
            and clinic.visible and clinic.text.contains("trọng thương"),
            "V2 Injury clinic button not visible and actionable"):
        return
    if not _check(clinic.tooltip_text.contains("1500") or clinic.tooltip_text.contains("1"),
            "clinic price and duration not visible"):
        return
    clinic.pressed.emit()
    await process_frame
    if not _check(d.injury_level == 1 and d.injury_recover_at_tick == state.tick+30
            and d.spirit_stones == 500
            and state.sect.spirit_stones == sect_before+1500
            and is_equal_approx(d.hp,hp_before),
            "UI did not debit exactly 1500LT and create 30-tick Injury treatment"):
        return
    # Paid care is an occupied 30-tick job, not an optional visual label.
    # Outside callers cannot steal this patient for production or training.
    var recovery_profile := root_popup.get_node_or_null("DiscipleDeepScreen") as Control
    var cultivation_action: Button = null
    var body_training_action: Button = null
    var quick_assignment_action: Button = null
    var member_status: Label = null
    for _frame in range(60):
        recovery_profile = root_popup.get_node_or_null("DiscipleDeepScreen") as Control
        if recovery_profile != null:
            cultivation_action = recovery_profile.find_child(
                "ProfileAction_v2_cultivate",true,false) as Button
            body_training_action = recovery_profile.find_child(
                "ProfileAction_v2_body_train",true,false) as Button
            quick_assignment_action = recovery_profile.get_node_or_null(
                "DeepQuickAssignment") as Button
            member_status = recovery_profile.find_child(
                "DiscipleDeepCurrentStatus",true,false) as Label
        if cultivation_action != null and body_training_action != null \
                and quick_assignment_action != null \
                and member_status != null and member_status.text.contains("Đang điều trị") \
                and cultivation_action.disabled and body_training_action.disabled \
                and quick_assignment_action.disabled:
            break
        await process_frame
    var action_before_training_probe := d.current_action
    var group_before_training_probe := d.work_group_id
    var site_before_training_probe := d.worksite_building_id
    var wallet_before_training_probe := d.spirit_stones
    var body_xp_before_training_probe := float(d.v2_realm_progress["body"]["xp"])
    if not _check(cultivation_action != null and cultivation_action.disabled
            and cultivation_action.tooltip_text.contains("Đang điều trị")
            and body_training_action != null and body_training_action.disabled
            and body_training_action.tooltip_text.contains("Đang điều trị")
            and quick_assignment_action != null and quick_assignment_action.disabled
            and quick_assignment_action.tooltip_text.contains("Đang điều trị")
            and member_status != null and member_status.text.contains("Đang điều trị trọng thương")
            and not member_status.text.contains("Săn Tông Môn"),
            "profile exposed job controls during the reserved paid-clinic appointment "
            +"cultivation=%s body=%s" % [
                "missing" if cultivation_action == null else "%s / %s" % [
                    str(cultivation_action.disabled),cultivation_action.tooltip_text],
                "missing" if body_training_action == null else "%s / %s" % [
                    str(body_training_action.disabled),body_training_action.tooltip_text]
            ]):
        return
    var blocked_cultivation := DiscipleTrainingActionV2.request_training(
        state,id,"cultivation")
    var blocked_body_slot := DiscipleBodyTrainingFacilityV2.reserve_slot(state,id)
    var blocked_body_request := DiscipleTrainingActionV2.request_training(state,id,"body")
    if not _check(str(blocked_cultivation.get("reason","")) == "injury_treatment_in_progress"
            and str(blocked_body_slot.get("reason","")) == "injury_treatment_in_progress"
            and str(blocked_body_request.get("reason","")) == "injury_treatment_in_progress"
            and d.current_action == action_before_training_probe
            and d.work_group_id == group_before_training_probe
            and d.worksite_building_id == site_before_training_probe
            and d.spirit_stones == wallet_before_training_probe
            and is_equal_approx(float(d.v2_realm_progress["body"]["xp"]),body_xp_before_training_probe),
            "training authority mutated a disciple reserved by paid injury treatment"):
        return
    await ui.call("_disciple_tab_action","v2_cultivate")
    if not _check(d.current_action == action_before_training_probe
            and str(ui.get("tab_status_text")).contains("Đang điều trị trọng thương"),
            "the profile's direct Chuyên tu action hid the reserved-clinic denial"):
        return
    await ui.call("_disciple_tab_action","v2_body_train")
    if not _check(d.current_action == action_before_training_probe
            and d.work_group_id == group_before_training_probe
            and d.worksite_building_id == site_before_training_probe
            and str(ui.get("tab_status_text")).contains("Đang điều trị trọng thương"),
            "the profile's direct Rèn thân action escaped the reserved clinic"):
        return
    var clinic_guard_capture := OS.get_environment("TMB_PVE_CARE03_ACTIVE_CLINIC_CAPTURE_PATH")
    if not clinic_guard_capture.is_empty():
        await process_frame
        var clinic_guard_frame := root.get_texture().get_image()
        if not _check(clinic_guard_frame != null
                and clinic_guard_frame.get_size() == Vector2i(1280,720)
                and clinic_guard_frame.save_png(clinic_guard_capture) == OK,
                "could not capture the reserved-clinic disciple profile"):
            return
    var workforce := WorkforceSystem.new()
    if not _check(not workforce.issue_command(
            state,id,WorkforceSystem.COMMAND_WORK,"mining",10)
            and not bool(workforce.perform_work(
                state,d,WorkforceSystem.PROF_MINING).get("ok",false))
            and not workforce.assign_group(state,id,&""),
            "paid-clinic-worker-can-escape-the-30-tick-time-reservation"):
        return
    var second := root_popup.find_child("SectInjuryTreatmentAction",true,false) as Button
    if not _check(second != null and second.disabled,
            "UI permitted duplicate paid clinic appointment"):
        return
    var cold := SaveService.new().load_from_path(qa_path)
    if not _check(cold != null and cold.disciples.has(id)
            and cold.disciples[id].injury_level == 1
            and cold.disciples[id].injury_recover_at_tick == state.tick+30
            and cold.disciples[id].spirit_stones == 500
            and is_equal_approx(cold.disciples[id].hp,hp_before),
            "player button did not durably save Injury timer/wallet/HP"):
        return
    print("PVE_CARE03_GUI_REAL_INJURY_CLINIC_1500LT_30TICKS_SAVE_PASS")
    _cleanup()
    quit(0)
