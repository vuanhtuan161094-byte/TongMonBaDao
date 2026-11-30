extends SceneTree

# ECO-07 virtual DISPLAY capture: genuine Linux Godot GL renderer under Xvfb.
# NOT a Windows-owner/Android hardware acceptance or touch-input QA.
# Render the actual canonical OneGame scene 1280x720; export audit PNGs.
const SAVE_PATH := "user://eco07_virtual_gui_isolated_playtest.json"
var screen: Control

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    if DisplayServer.get_name() == "headless":
        _fail("Xvfb display absent: headless is NOT valid rasterized GUI evidence.")
        return
    var args := OS.get_cmdline_user_args()
    if args.is_empty():
        _fail("Pass an absolute evidence directory after --.")
        return
    var out := args[0]
    if DirAccess.make_dir_recursive_absolute(out) != OK:
        _fail("Cannot create QA output directory: " + out)
        return
    _cleanup()
    ProjectSettings.set_setting("runtime/live_save_path",SAVE_PATH)
    DisplayServer.window_set_size(Vector2i(1280,720))
    var scene := load("res://scenes/p3/p3_2_landscape_sect.tscn") as PackedScene
    if scene == null:
        _fail("Canonical gameplay scene is missing.")
        return
    screen = scene.instantiate() as Control
    root.add_child(screen)
    for _i in range(8):
        await process_frame
    var state: SimulationState = screen.get("state")
    if state == null or not bool(screen.get("runtime_ready")):
        _fail("Live gameplay runtime did not initialize in GUI.")
        return
    var cap := await _capture(out.path_join("00_map_1280x720.png"))
    if not cap:
        return
    if OS.get_environment("TMB_FACILITIES_ONLY") == "1":
        if not await _capture_all_facilities(out):
            return
        screen.set("runtime_ready",false)
        screen.queue_free()
        await process_frame
        _cleanup()
        print("FACILITY FULLSCREEN STANDARD_CAPTURE PASS")
        quit(0)
        return
    if OS.get_environment("TMB_HALL_ONLY") == "1":
        if not await _capture_full_hall(out):
            return
        screen.set("runtime_ready",false)
        screen.queue_free()
        await process_frame
        _cleanup()
        print("HALL FULLSCREEN SIX_TABS_CAPTURE PASS")
        quit(0)
        return
    if OS.get_environment("TMB_MAP01_ONLY") == "1":
        # Two real views of the same screen; no fake resources or UI mockup.
        screen.call("_art05_focus_masterplan_district","forge",true)
        for _frame in range(24):
            await process_frame
        if not await _capture(out.path_join("01_map_production_focus_1280x720.png")):
            return
        screen.call("_art05_collapse_dock")
        await process_frame
        if not await _capture(out.path_join("02_map_clear_view_1280x720.png")):
            return
        # Additional actual camera states, still the same map screen.
        for district in ["cultivation","residence","gate"]:
            screen.call("_art05_focus_masterplan_district",district,true)
            for _frame in range(24):
                await process_frame
            if not await _capture(out.path_join("03_map_"+district+"_1280x720.png")):
                return
        screen.set("runtime_ready",false)
        screen.queue_free()
        await process_frame
        _cleanup()
        print("MAP01 REAL_GODOT_CAPTURE PASS")
        quit(0)
        return
    var extended := OS.get_environment("TMB_PLAYBOOK_CAPTURE") == "1"
    if extended and not await _capture_playbook(out):
        return
    var paths := [
        [SectMapPresentation.DEST_MAIN_HALL,"01_hall_1280x720.png"],
        [SectMapPresentation.DEST_MINE,"02_mine_1280x720.png"],
        [SectMapPresentation.DEST_LINH_FOREST,"03_forest_1280x720.png"],
        [SectMapPresentation.DEST_SPIRIT_FIELD,"04_field_1280x720.png"],
        [SectMapPresentation.DEST_WAREHOUSE,"05_warehouse_1280x720.png"],
        [SectMapPresentation.DEST_ALCHEMY_HALL,"06_alchemy_1280x720.png"]
    ]
    for pair in paths:
        screen.call("_open_player_building",StringName(pair[0]))
        for _i in range(3):
            await process_frame
        if StringName(screen.get("selected_building")) != StringName(pair[0]):
            _fail("Real GUI did not select requested panel: " + str(pair[0]))
            return
        if StringName(pair[0]) == SectMapPresentation.DEST_MAIN_HALL:
            if not _verify_full_hall():
                return
        if StringName(pair[0]) in [
                SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST,
                SectMapPresentation.DEST_SPIRIT_FIELD]:
            var display := screen.find_child("ECO06WorksiteSummary",true,false) as Label
            if display == null or not display.text.contains("NHÂN CÔNG"):
                _fail("Rendered production panel lacks ECO06 authoritative worker status.")
                return
        if StringName(pair[0]) == SectMapPresentation.DEST_WAREHOUSE:
            var market := screen.find_child("ECO06MarketSummary",true,false) as Label
            if market == null or not market.text.contains("Bán đã thu"):
                _fail("Rendered Warehouse lacks ECO06 real market receipts.")
                return
        if not await _capture(out.path_join(str(pair[1]))):
            return
    # Real visible workforce widgets must be present on the selected Field.
    screen.call("_open_building",SectMapPresentation.DEST_SPIRIT_FIELD)
    await process_frame
    var found := 0
    for raw_id in state.disciples.keys():
        var row := screen.find_child("FieldGroup_%s" % str(raw_id),true,false) as Button
        if row != null:
            found += 1
    if found < 1 or screen.find_child("FieldProfessionXpGuide",true,false) == null:
        _fail("Production GUI lacks live worker rows or profession XP guide.")
        return
    var started := Time.get_ticks_msec()
    var fps_sum := 0.0
    var fps_samples := 0
    for _i in range(120):
        await process_frame
        var rate := float(Engine.get_frames_per_second())
        if rate > 0.0:
            fps_sum += rate
            fps_samples += 1
    var elapsed := Time.get_ticks_msec()-started
    var metrics := {
        "evidence_kind": "linux_xvfb_virtual_render_not_physical_windows_or_android_playtest",
        "display_server": DisplayServer.get_name(),
        "window_pixels": [root.size.x,root.size.y],
        "engine_version": Engine.get_version_info().get("string",""),
        "frames_observed": 120,
        "elapsed_ms": elapsed,
        "mean_engine_fps_observed": fps_sum/float(maxi(fps_samples,1)),
        "static_memory_bytes": OS.get_static_memory_usage(),
        "workforce_rows": found,
        "screenshots": 12 if extended else 7,
        "physical_windows_owner_acceptance": false,
        "linux_virtual_display_only": true,
        "android_device_tested": false
    }
    var file := FileAccess.open(out.path_join("eco07_virtual_gui_metrics.json"),FileAccess.WRITE)
    if file == null:
        _fail("Cannot persist Windows GUI evidence metrics.")
        return
    file.store_string(JSON.stringify(metrics,"  "))
    file.close()
    screen.set("runtime_ready",false)
    screen.queue_free()
    await process_frame
    _cleanup()
    print("ECO07 VIRTUAL_GODOT_GUI_CAPTURE PASS ",JSON.stringify(metrics))
    quit(0)

func _capture_all_facilities(out: String) -> bool:
    var destinations := [
        [SectMapPresentation.DEST_MINE,"mine"],
        [SectMapPresentation.DEST_LINH_FOREST,"forest"],
        [SectMapPresentation.DEST_SPIRIT_FIELD,"field"],
        [SectMapPresentation.DEST_WAREHOUSE,"warehouse"],
        [SectMapPresentation.DEST_ALCHEMY_HALL,"alchemy"],
        [SectMapPresentation.DEST_FORGE,"forge"],
        [SectMapPresentation.DEST_CULTIVATION,"cultivation"],
        [SectMapPresentation.DEST_BODY_TRAINING,"training"],
        [SectMapPresentation.DEST_MEDICINE,"medicine"],
        [SectMapPresentation.DEST_GATE,"gate"]
    ]
    for item in destinations:
        screen.call("_open_player_building",StringName(item[0]))
        for _i in range(3):
            await process_frame
        var panel := screen.find_child("BuildingOperationPanel",true,false) as Control
        if panel == null or not panel.is_visible_in_tree() or panel.size.distance_to(Vector2(1280,720)) > 2.0:
            return _fail("Facility is not full-screen: "+str(item[1]))
        for tab_index in range(3):
            var button := panel.find_child("FacilityTab_%d" % tab_index,true,false) as Button
            if button == null:
                return _fail("Missing common facility tab: "+str(item[1]))
            button.pressed.emit()
            await process_frame
            if StringName(item[0]) in [SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_SPIRIT_FIELD] and tab_index == 1:
                var status_name := "MineUpgradeStatus" if StringName(item[0]) == SectMapPresentation.DEST_MINE else "UpgradeStatus_spirit_field_001"
                var upgrade_status := screen.find_child(status_name,true,false) as Label
                if upgrade_status == null or not upgrade_status.text.contains("có") or not upgrade_status.text.contains("cần"):
                    return _fail("Upgrade cost must label available stock and required amount in %s." % str(item[1]))
            if not await _capture(out.path_join("facility_%s_%d.png" % [str(item[1]),tab_index])):
                return false
    for special in [[SectMapPresentation.DEST_RESIDENCE,"residence","DaiDienScreenV1"],
            [SectMapPresentation.DEST_GUIDANCE,"guidance","DanTienScreenV2"]]:
        screen.call("_open_player_building",StringName(special[0]))
        for _i in range(3):
            await process_frame
        var full_screen := screen.get_node_or_null(str(special[2])) as Control
        if full_screen == null or not full_screen.is_visible_in_tree() or full_screen.size.distance_to(Vector2(1280,720)) > 2.0:
            return _fail("Specialized facility did not replace floating panel: "+str(special[1]))
        if not await _capture(out.path_join("facility_%s_0.png" % str(special[1]))):
            return false
        if str(special[1]) == "residence":
            var building_tab := full_screen.find_child("ResidenceTab_1",true,false) as Button
            if building_tab == null:
                return _fail("Residence has no separated build/assignment tab.")
            building_tab.pressed.emit()
            await process_frame
            if not await _capture(out.path_join("facility_residence_1.png")):
                return false
    return true

func _verify_full_hall() -> bool:
    var hall := screen.get_node_or_null("DaiDienScreenV1") as Control
    if hall == null or not hall.is_visible_in_tree() or hall.size.distance_to(Vector2(1280,720)) > 2.0:
        return _fail("The actual player Hall route did not open a full-screen 1280x720 Hall.")
    var old_panel := screen.find_child("BuildingOperationPanel",true,false) as Control
    if old_panel != null and old_panel.is_visible_in_tree():
        return _fail("Old floating Hall panel is still visible.")
    for index in range(6):
        var tab := hall.find_child("HallTab_%d" % index,true,false) as Button
        if tab == null or not tab.is_visible_in_tree():
            return _fail("Hall navigation missing tab %d." % index)
    var ledger := hall.find_child("HallReceiptLedger",true,false) as Label
    if ledger == null:
        return _fail("Receipt ledger is missing from the new Economy tab.")
    return true

func _capture_full_hall(out: String) -> bool:
    screen.call("_open_player_building",SectMapPresentation.DEST_MAIN_HALL)
    for _i in range(4):
        await process_frame
    if not _verify_full_hall():
        return false
    var hall := screen.get_node_or_null("DaiDienScreenV1") as Control
    var names := ["overview","offices","upgrade","rank","economy","policies"]
    for index in range(names.size()):
        var button := hall.find_child("HallTab_%d" % index,true,false) as Button
        button.pressed.emit()
        await process_frame
        if not await _capture(out.path_join("hall_%02d_%s.png" % [index,names[index]])):
            return false
    var back := hall.find_child("HallBackToMap",true,false) as Button
    if back == null:
        return _fail("Hall return button absent.")
    back.pressed.emit()
    await process_frame
    if screen.get_node_or_null("DaiDienScreenV1") != null:
        return _fail("Hall return failed to restore the map.")
    return true

func _capture_playbook(out: String) -> bool:
    var entry := screen.find_child("OneGamePlaybookButton",true,false) as Button
    if entry == null or not entry.is_visible_in_tree():
        return _fail("OneGame help entry is absent from the real HUD.")
    entry.pressed.emit()
    await process_frame
    var panel := screen.find_child("OneGamePlaybook",true,false) as Panel
    if panel == null or not panel.is_visible_in_tree():
        return _fail("Help button did not open the real playbook.")
    for action in ["recruit","school","production","cultivation","hunt","craft"]:
        var item := panel.find_child("OneGamePlaybook_"+action,true,false) as Button
        if item == null or item.disabled or not item.is_visible_in_tree():
            return _fail("Playbook navigation is unavailable: "+action)
    if not await _capture(out.path_join("07_playbook_1280x720.png")):
        return false
    var production := panel.find_child("OneGamePlaybook_production",true,false) as Button
    production.pressed.emit()
    await process_frame
    if StringName(screen.get("selected_building")) != SectMapPresentation.DEST_MINE:
        return _fail("Playbook production action did not select the actual Mine.")
    screen.call("_bottom_action","home")
    screen.call("_art05_focus_masterplan_district","forge",true)
    for _i in range(30):
        await process_frame
    if not await _capture(out.path_join("09_production_district_1280x720.png")):
        return false
    screen.call("_bottom_action","home")
    entry.pressed.emit()
    await process_frame
    panel = screen.find_child("OneGamePlaybook",true,false) as Panel
    if panel == null:
        return _fail("Playbook could not be reopened.")
    var cultivate := panel.find_child("OneGamePlaybook_cultivation",true,false) as Button
    if cultivate == null:
        return _fail("Cultivation navigation unavailable.")
    cultivate.pressed.emit()
    await process_frame
    if screen.find_child("DiscipleDeepScreen",true,false) == null:
        return _fail("Playbook cultivation action did not open the real disciple profile.")
    var technique := screen.find_child("DiscipleTabContentText",true,false) as Label
    if str(screen.get("disciple_profile_active_tab_name")) != "Công pháp" or technique == null or technique.text == "Chưa có dữ liệu.":
        return _fail("Playbook cultivation link must show the actual canonical technique tab.")
    if not await _capture(out.path_join("10_disciple_cultivation_1280x720.png")):
        return false
    if not await _capture_equipment_preview(out):
        return false
    if not await _capture_tuvi_breakthrough_choices(out):
        return false
    screen.call("_bottom_action","home")
    await process_frame
    print("ONEGAME_PLAYBOOK_REAL_NAV_PASS")
    return true

func _capture_equipment_preview(out: String) -> bool:
    var state: SimulationState = screen.get("state")
    var disciple_id := StringName(screen.get("selected_id"))
    if state == null or disciple_id == &"" or not state.disciples.has(disciple_id):
        return _fail("Equipment preview capture requires the real selected disciple.")
    if not state.sect.equipment_enabled:
        return _fail("Equipment preview capture requires the existing equipment authority.")

    # Isolated GUI fixture: craft through the canonical EquipmentSystem, then
    # discard this unsaved capture state. This proves the player comparison
    # renders a genuine item without granting anything to a game save.
    var gear := EquipmentSystem.new()
    var requirements := gear.crafting_requirements(state,&"thanh_thiet_kiem")
    if state.sect.p3_7_resources_enabled:
        var warehouse := WarehouseSystem.new()
        for raw_id in requirements.keys():
            if not warehouse.add(state,StringName(raw_id),int(requirements[raw_id])):
                return _fail("Could not provision the isolated equipment comparison fixture.")
    else:
        for raw_id in requirements.keys():
            state.sect.forge_materials[str(raw_id)] = int(
                state.sect.forge_materials.get(str(raw_id),0)
            )+int(requirements[raw_id])
    var crafted := gear.craft(state,&"thanh_thiet_kiem",false)
    if crafted.is_empty():
        return _fail("Canonical EquipmentSystem could not create the isolated comparison fixture.")

    screen.call("_open_disciple_deep_screen",disciple_id,"Trang bị")
    for _frame in range(3):
        await process_frame
    var picker := screen.find_child("EquipmentPicker_weapon",true,false) as OptionButton
    var preview := screen.find_child("EquipmentPreview_weapon",true,false) as Label
    if picker == null or preview == null:
        return _fail("Real disciple equipment controls are absent from the OneGame profile.")
    var selected_index := -1
    for index in range(picker.item_count):
        if str(picker.get_item_metadata(index)) == str(crafted.get("id","")):
            selected_index = index
            break
    if selected_index < 0:
        return _fail("Crafted Warehouse item was not selectable in the real disciple profile.")
    picker.select(selected_index)
    picker.item_selected.emit(selected_index)
    for _frame in range(2):
        await process_frame
    if not preview.text.contains("Chiến lực từ món này:"):
        return _fail("Real equipment comparison omitted the compatible Combat V2 contribution.")
    return await _capture(out.path_join("11_disciple_equipment_preview_fixture_1280x720.png"))

func _capture_tuvi_breakthrough_choices(out: String) -> bool:
    var state: SimulationState = screen.get("state")
    var disciple_id := StringName(screen.get("selected_id"))
    if state == null or disciple_id == &"" or not state.disciples.has(disciple_id):
        return _fail("Breakthrough capture requires a real selected disciple.")
    var disciple: DiscipleState = state.disciples[disciple_id]
    if not DiscipleRealmProgressV2.progression_ready(disciple) or not state.sect.v2_training_enabled:
        return _fail("Breakthrough capture requires the real V2 progression authority.")

    # Unsaved isolated presentation fixture: configure an eligible real gate,
    # then provision one test-only Q4 pill via the canonical Warehouse.
    # The capture state is discarded when this virtual-GUI process exits.
    var cultivation: Dictionary = disciple.v2_realm_progress["cultivation"]
    cultivation["realm"] = 1
    cultivation["floor"] = 10
    cultivation["xp"] = float(DiscipleProgressionBalanceV2.floor_cost(1,10))
    cultivation["gate_failures"] = 1
    cultivation["lifetime_failures"] = maxi(1,int(cultivation.get("lifetime_failures",0)))
    disciple.current_action = &"HOLD"
    disciple.region_id = &"sect"
    disciple.active_pve_encounter_id = &""
    var pill := MedicineCatalogueV2.item_id(MedicineCatalogueV2.FAMILY_BREAK,1,4)
    if pill == &"" or not WarehouseSystem.new().add(state,pill,1):
        return _fail("Could not provision the isolated breakthrough choice fixture.")
    var eligible := CultivationGateV57.preview(state,disciple_id)
    var with_pill := CultivationGateV57.preview(state,disciple_id,pill)
    if not bool(eligible.get("ok",false)) or not bool(with_pill.get("ok",false)):
        return _fail("Canonical breakthrough preview rejected its eligible unsaved fixture.")
    if not is_equal_approx(float(eligible.get("chance_without_pill",0.0)),0.30) \
            or not is_equal_approx(float(with_pill.get("chance",0.0)),0.38):
        return _fail("Breakthrough UI fixture differs from canonical 30% / Q4 38% preview.")

    screen.call("_open_disciple_deep_screen",disciple_id,"Tổng Quan")
    for _frame in range(3):
        await process_frame
    var button := screen.find_child("V57TuViGateAction",true,false) as Button
    if button == null or button.disabled:
        return _fail("Eligible real V2 disciple did not expose the breakthrough action.")
    button.pressed.emit()
    await process_frame
    var popup := screen.find_child("V57TuViPillChoice",true,false) as PopupMenu
    if popup == null or not popup.visible or popup.item_count != 2:
        return _fail("Breakthrough menu must show no-pill and one stocked Q4 option.")
    var no_pill := popup.get_item_text(0)
    var q4_index := -1
    for index in range(popup.item_count):
        if popup.get_item_id(index) == 4:
            q4_index = index
    if no_pill != "Không dùng đan · 30%" or q4_index < 0 \
            or popup.get_item_text(q4_index) != "Dùng Q4 · 38% (+8 điểm %; Kho: 1)":
        return _fail("Breakthrough menu does not show canonical final chances and stock: "+no_pill)
    return await _capture(out.path_join("12_disciple_breakthrough_choices_fixture_1280x720.png"))

func _capture(path: String) -> bool:
    for _i in range(3):
        await process_frame
    await RenderingServer.frame_post_draw
    var image := root.get_texture().get_image()
    if image == null or image.is_empty() or image.get_size() != Vector2i(1280,720):
        return _fail("Virtual GL viewport missing/incorrect 1280x720 pixels: " + path)
    # Save the original raster first even if the visual gate fails. Sample
    # densely so a quiet, mostly flat UI with real text is not rejected
    # merely because the old 100px lattice missed all glyphs.
    var error := image.save_png(path)
    if error != OK:
        return _fail("Could not save Virtual GL rendered PNG: "+path+" "+str(error))
    var colors := {}
    var contrast_samples := 0
    var baseline := image.get_pixel(0,0)
    for yy in range(0,720,5):
        for xx in range(0,1280,5):
            var pixel := image.get_pixel(xx,yy)
            colors[pixel.to_html()] = true
            if absf(pixel.r-baseline.r)+absf(pixel.g-baseline.g)+absf(pixel.b-baseline.b) > 0.18:
                contrast_samples += 1
    if colors.size() < 7 or contrast_samples < 100:
        return _fail("Screenshot is suspiciously blank: "+path+" colors="+str(colors.size())+" contrast="+str(contrast_samples))
    print("ECO07 VIRTUAL_GODOT_SCREENSHOT_OK ",path," distinct_samples=",colors.size())
    if OS.get_environment("TMB_PLAYBOOK_CAPTURE") == "1":
        for _i in range(24):
            await process_frame
    return true

func _cleanup() -> void:
    for suffix in ["",".tmp",".bak"]:
        var path: String = SAVE_PATH+str(suffix)
        if FileAccess.file_exists(path):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    ProjectSettings.set_setting("runtime/live_save_path",LiveGameRuntimeV2.DEFAULT_SAVE_PATH)

func _fail(message: String) -> bool:
    push_error("ECO07 VIRTUAL-GUI: "+message)
    if screen != null and is_instance_valid(screen):
        screen.set("runtime_ready",false)
        screen.queue_free()
    _cleanup()
    quit(1)
    return false
