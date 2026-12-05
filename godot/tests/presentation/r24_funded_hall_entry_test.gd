extends SceneTree

# Actual One Game scene -> B1 Hall button -> existing owner command -> Save.
# Isolated new player save; no fixture currency, workers or learned progress.
const SAVE_PATH := "user://qa_r24_funded_hall_entry.json"
var ui: Control

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    _remove_save()
    ProjectSettings.set_setting("runtime/live_save_path",SAVE_PATH)
    var scene := load("res://scenes/p3/p3_2_landscape_sect.tscn") as PackedScene
    if scene == null:
        await _fail("One Game scene unavailable")
        return
    ui = scene.instantiate() as Control
    root.add_child(ui)
    await process_frame
    if not await _wait_for_save():
        await _fail("New Game save barrier failed")
        return
    var state := ui.get("state") as SimulationState
    if state == null or not state.sect.economy_a_enabled or EconomySystem.new().r24_funded_jobs_enabled(state):
        await _fail("New Game must retain its existing opt-in policy")
        return
    ui.call("_open_dai_dien_screen_v1")
    await process_frame
    var adapter := ui.find_child("TriFacilityB1LiveAdapterV1",true,false) as Control
    if adapter == null:
        await _fail("Current Hall adapter missing")
        return
    var view := adapter.get("_active_view") as Control
    view.call("set_tab_index",5)
    await process_frame
    var activate := _funded_button(adapter)
    if activate == null or activate.disabled or not activate.is_visible_in_tree():
        await _fail("Current visible Hall has no enabled paid-production control")
        return
    var treasury := state.sect.spirit_stones
    var stock := state.sect.warehouse_resources.duplicate(true)
    activate.pressed.emit()
    if not EconomySystem.new().r24_funded_jobs_enabled(state) or state.sect.spirit_stones != treasury or state.sect.warehouse_resources != stock:
        await _fail("Activation must issue the canonical policy command without grants or debits")
        return
    if not await _wait_for_save():
        await _fail("Activation was not durably saved")
        return
    await process_frame
    var economy := EconomySystem.new()
    var field := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    if not economy.r12_live_consumers_enabled(state) or str(economy.r11_capital_budget(state).get("mode","")) != "balanced" or field == null or not economy.r12_field_default(state,field.production_state):
        await _fail("Existing capital and staged-field consumers were not installed")
        return
    var restored := SaveService.new().load_from_path(SAVE_PATH)
    if restored == null or not economy.r24_funded_jobs_enabled(restored) or not economy.r12_live_consumers_enabled(restored):
        await _fail("Paid policy and consumers did not survive SaveService reload")
        return
    activate = _funded_button(adapter)
    if activate == null or not activate.disabled or not activate.text.contains("ĐÃ BẬT"):
        await _fail("Hall did not refresh its actual enabled status")
        return
    var events := state.sect.economy_a_event_count
    adapter.call("_hall_action","funded_enable","")
    if not economy.r24_funded_jobs_enabled(state) or state.sect.economy_a_event_count != events:
        await _fail("Repeated or stale activation must not turn paid work off")
        return
    adapter.call("_hall_action","bulk","")
    if BuildingSystem.new().sx_v55_bulk_enabled(state) or state.sect.economy_a_event_count != events:
        await _fail("A stale legacy bulk action must not disable the paid consumers")
        return
    var policy_model: Dictionary = adapter.call("_hall_extra_model")
    var bulk_disabled := false
    for action in policy_model.get("policy_actions",[]):
        if str(action.get("action","")) == "bulk":
            bulk_disabled = bool(action.get("disabled",false))
    if not bulk_disabled:
        await _fail("Hall must show the authored incompatibility of bulk and paid production")
        return
    await _close_ui()
    ui = scene.instantiate() as Control
    root.add_child(ui)
    await process_frame
    if not await _wait_for_save():
        await _fail("Reopened One Game save barrier failed")
        return
    state = ui.get("state") as SimulationState
    if state == null or not economy.r24_funded_jobs_enabled(state):
        await _fail("Reopened actual game lost the paid-production policy")
        return
    ui.call("_open_dai_dien_screen_v1")
    await process_frame
    adapter = ui.find_child("TriFacilityB1LiveAdapterV1",true,false) as Control
    activate = _funded_button(adapter)
    if activate == null or not activate.disabled:
        await _fail("Reopened Hall offers duplicate activation")
        return
    print("R24 FUNDED HALL ENTRY PASS: NEW GAME, VISIBLE B1 ACTION, CANONICAL CONSUMERS, SAVE, REOPEN, IDEMPOTENT ACTIVATION")
    await _close_ui()
    _remove_save()
    ProjectSettings.set_setting("runtime/live_save_path",LiveGameRuntimeV2.DEFAULT_SAVE_PATH)
    quit(0)

func _funded_button(node: Node) -> Button:
    if node == null:
        return null
    if node is Button and (node.text == "BẬT SẢN XUẤT TRẢ CÔNG" or node.text.begins_with("Sản xuất trả công:")):
        return node as Button
    for child in node.get_children():
        var found := _funded_button(child)
        if found != null:
            return found
    return null

func _wait_for_save() -> bool:
    var started := Time.get_ticks_msec()
    while ui != null and bool(ui.get("runtime_poll_pending")):
        if Time.get_ticks_msec()-started > 15000:
            return false
        await process_frame
    if ui == null:
        return false
    var live := ui.get("runtime_session") as LiveGameRuntimeV2
    if live == null or live.owner == null:
        return false
    if live.owner.saves.has_async_save_pending():
        var result: Dictionary = await live.wait_for_pending_save(self)
        if not bool(result.get("ok",false)):
            return false
    return not live.owner.saves.has_async_save_pending()

func _close_ui() -> void:
    if is_instance_valid(ui):
        await _wait_for_save()
        root.remove_child(ui)
        ui.queue_free()
        ui = null
        await process_frame
        await process_frame

func _remove_save() -> void:
    for suffix in ["", ".bak", ".tmp"]:
        if FileAccess.file_exists(SAVE_PATH+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH+suffix))

func _fail(message: String) -> void:
    push_error("R24 FUNDED HALL ENTRY: "+message)
    await _close_ui()
    _remove_save()
    ProjectSettings.set_setting("runtime/live_save_path",LiveGameRuntimeV2.DEFAULT_SAVE_PATH)
    quit(1)
