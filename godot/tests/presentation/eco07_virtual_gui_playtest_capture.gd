extends SceneTree

# ECO-07 virtual DISPLAY capture: genuine Linux Godot GL renderer under Xvfb.
# NOT a Windows-owner/Android hardware acceptance or touch-input QA.
# Render the actual canonical OneGame scene 1280x720; export audit PNGs.
const SAVE_PATH := "user://eco07_virtual_gui_isolated_playtest.json"
var screen: Control
var forge_disposal_pending: bool=false

func _init() -> void:
    call_deferred("_run")

# Registered 2.5D layer preview only: never initialize simulation, Save,
# or canonical map. Reuse this existing native capture runner.
# Actual canonical facility UI, reached through a G1 source alpha pick.
# The map remains a separate review layer; no spatial or capacity activation.
func _capture_g1_canonical_ui(out: String,state: SimulationState) -> void:
    screen.set("runtime_ready",false)
    screen.set_process_input(false)
    var host:=Control.new()
    host.size=Vector2(1280,720)
    host.clip_contents=true
    root.add_child(host)
    var layer: Node2D=load("res://src/presentation/p3/tsm05_native_source.gd").new()
    host.add_child(layer)
    if not bool(layer.call("configure",host,"res://art/map01/tsm05_native",true,true)):
        _fail("G1 UI probe source invalid.")
        return
    var identities: Dictionary=layer.call("canonical_feature_identity_candidates",state)
    if identities.get("mine",{}).get("building_ids",[])!=["mine_001"]:
        _fail("G1 mine identity not unique.")
        return
    if not bool(layer.call("focus_feature","mine",0.25)):
        _fail("G1 mine not visible.")
        return
    var at:=Vector2.ZERO
    var found:=false
    for y in range(60,660,12):
        for x in range(60,1220,12):
            var point:=Vector2(x,y)
            var hit: Dictionary=layer.call("source_feature_at_world",layer.to_local(point))
            if hit.get("key","")=="mine":
                at=point
                found=true
                break
        if found:
            break
    if not found:
        _fail("G1 mine alpha pick absent.")
        return
    var click:=InputEventMouseButton.new()
    click.button_index=MOUSE_BUTTON_LEFT
    click.position=at
    click.pressed=true
    Input.parse_input_event(click)
    await process_frame
    click=click.duplicate() as InputEventMouseButton
    click.pressed=false
    Input.parse_input_event(click)
    await process_frame
    var picked: Dictionary=layer.call("river_review_input_receipt")
    if picked.get("picked",{}).get("key","")!="mine":
        _fail("G1 source input did not pick mine.")
        return
    if not await _capture(out.path_join("G1_mine_source_pick.png")):
        return
    host.queue_free()
    await process_frame
    screen.set_process_input(true)
    # Existing live operation host, no new production or Save transaction.
    screen.call("_open_player_building",SectMapPresentation.DEST_MINE,StringName(identities["mine"]["building_ids"][0]))
    for _i in range(15):
        await process_frame
    var building: BuildingState=screen.call("_selected_operation_building")
    if building==null or str(building.id)!="mine_001" or not bool(screen.call("_building_operation_is_open")):
        _fail("G1 candidate did not reach canonical mine UI.")
        return
    if not await _capture(out.path_join("CI336_actual_mine_operation.png")):
        return
    var receipt:=FileAccess.open(out.path_join("g1_canonical_ui_receipt.json"),FileAccess.WRITE)
    receipt.store_string(JSON.stringify({"source_pick":"mine","actual_building_id":str(building.id),"actual_operation_panel":true,"canonical_gameplay_map":"imperial","g1_review_only":true,"spatial_binding_approved":false,"production_transaction":false,"tick":state.tick},"  "))
    receipt.close()
    print("G1_PICK_TO_CANONICAL_MINE_UI_PASS")
    call_deferred("_dispose_forge_capture",0)

# Actual earned timer on the canonical state, with source G1 query only.
# An earned receipt is not evidence of actor movement on the G1 review atlas.
func _capture_g1_spatial_work(out: String,state: SimulationState) -> void:
    screen.set("runtime_ready",false)
    screen.set_process_input(false)
    var host:=Control.new()
    host.size=Vector2(1280,720)
    host.clip_contents=true
    root.add_child(host)
    var layer: Node2D=load("res://src/presentation/p3/tsm05_native_source.gd").new()
    host.add_child(layer)
    if not bool(layer.call("configure",host,"res://art/map01/tsm05_native",true,true)):
        _fail("G1 contact probe source invalid.")
        return
    var counts: Dictionary={}
    for key: String in ["linh_forest","residence","mine","warehouse"]:
        var paths: Array=layer.call("g1_contact_path_candidates",key)
        counts[key]=paths.size()
        for rec: Dictionary in paths:
            if rec.get("canonical_approved",true) or rec["path"].size()<2:
                _fail("G1 contact candidate promoted or malformed.")
                return
    if counts!={"linh_forest":13,"residence":6,"mine":8,"warehouse":12}:
        _fail("G1 candidate counts mismatch.")
        return
    var actor: DiscipleState=state.disciples.get(&"tran_mac")
    var site: BuildingState=state.buildings.get(&"linh_forest_001")
    if actor==null or site==null or actor.current_action!=&"WORK_FORESTRY" or actor.worksite_building_id!=site.id:
        _fail("Exact CI336 forestry identity absent.")
        return
    if not (layer.call("g1_forestry_job_candidate",state,actor.id) as Dictionary).is_empty():
        _fail("G1 candidate returned a job before canonical admission.")
        return
    var before:=int(actor.metrics.get("forestry_completions",0))
    var before_units:=int(site.metrics.get("units_produced",0))
    var before_tick:=state.tick
    var scheduler:=SimulationScheduler.new(state)
    var bound: Dictionary={}
    var trace: Array[Dictionary]=[]
    for _i in range(40):
        scheduler.step()
        var match_job: Dictionary=layer.call("g1_forestry_job_candidate",state,actor.id)
        if not match_job.is_empty() and bound.is_empty():
            bound=match_job
        trace.append({"tick":state.tick,"action":str(actor.current_action),"job_id":str(match_job.get("job_id","")),"forestry_completions":int(actor.metrics.get("forestry_completions",0))})
        if not bound.is_empty() and int(actor.metrics.get("forestry_completions",0))>before:
            break
    if bound.is_empty() or int(actor.metrics.get("forestry_completions",0))!=before+1 or int(site.metrics.get("units_produced",0))<=before_units:
        _fail("Canonical forestry timer did not complete a single earned job.")
        return
    var job_id:=str(bound["job_id"])
    var wage: Dictionary=state.sect.economy_a_receipts.get("wage:"+job_id,{})
    if wage.is_empty() or not str(bound.get("selected_fixture","")).is_empty() or bound.get("canonical_approved",true):
        _fail("G1 job evidence missing wage or improperly activated geometry.")
        return
    var proof_file:=FileAccess.open(out.path_join("g1_spatial_work_receipt.json"),FileAccess.WRITE)
    proof_file.store_string(JSON.stringify({"tick_before":before_tick,"tick_after":state.tick,"actor_id":str(actor.id),"building_id":str(site.id),"job_id":job_id,"wage_receipt":wage,"forestry_completions_before":before,"forestry_completions_after":int(actor.metrics["forestry_completions"]),"units_before":before_units,"units_after":int(site.metrics["units_produced"]),"candidate_counts":counts,"trace":trace,"canonical_gameplay_map":"imperial","g1_actor_motion_approved":false,"g1_work_cycle_approved":false,"save_migration":false},"  "))
    proof_file.close()
    print("G1_CONTACT_QUERY_AND_REAL_FORESTRY_TRANSACTION_PASS ",job_id)
    host.queue_free()
    await process_frame
    screen.set_process_input(true)
    screen.call("_open_player_building",SectMapPresentation.DEST_LINH_FOREST,site.id)
    for _i in range(15):
        await process_frame
    if not bool(screen.call("_building_operation_is_open")):
        _fail("Canonical forestry UI did not open.")
        return
    if not await _capture(out.path_join("CI336_actual_forestry_operation.png")):
        return
    call_deferred("_dispose_forge_capture",0)

func _capture_jx3d_exact_beauty(out: String, source: String) -> void:
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(source.path_join("exact_manifest.json")))
    if not raw is Dictionary or raw.get("schema")!="tmb.jx3d.exact.beauty.v1" or raw.get("gameplay_active",true):
        _fail("JX3D exact beauty manifest invalid.")
        return
    for row: Dictionary in raw.get("files",[]):
        if FileAccess.get_sha256(source.path_join(str(row["file"])))!=str(row["sha256"]):
            _fail("JX3D exact beauty input digest mismatch.")
            return
    DisplayServer.window_set_size(Vector2i(1280,720))
    root.size=Vector2i(1280,720)
    var host:=Node2D.new()
    root.add_child(host)
    host.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    var base:=Sprite2D.new()
    base.centered=false
    base.texture=ImageTexture.create_from_image(Image.load_from_file(source.path_join("GOLDEN_EXACT_BEAUTY.png")))
    host.add_child(base)
    for _i in range(15):
        await process_frame
    if not await _capture(out.path_join("01_GODOT_EXACT_BEAUTY.png")):
        return
    var probe:=Sprite2D.new()
    probe.centered=false
    host.add_child(probe)
    for item: Dictionary in raw.get("probes",[]):
        for key: String in ["unclipped","clipped"]:
            probe.texture=ImageTexture.create_from_image(Image.load_from_file(source.path_join(str(item[key]))))
            if not await _capture(out.path_join("PROBE_"+str(item["name"])+"_"+key+".png")):
                return
    print("JX3D_EXACT_BEAUTY_NATIVE_PASS review only; diagnostic probe count=",raw.get("probes",[]).size())
    quit(0)

func _capture_g2_premium_layers(out: String, source: String) -> void:
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(source.path_join("layer_manifest.json")))
    if not raw is Dictionary or raw.get("schema")!="tmb.g2.premium.layers.v1" or raw.get("gameplay_active",true):
        _fail("G2 premium layer manifest invalid.")
        return
    var files: Array=raw.get("files",[])
    if files.size()!=4:
        _fail("G2 premium layer count invalid.")
        return
    DisplayServer.window_set_size(Vector2i(1280,720))
    root.size=Vector2i(1280,720)
    var host:=Node2D.new()
    root.add_child(host)
    for row: Dictionary in files:
        var path:=source.path_join(str(row["file"]))
        if FileAccess.get_sha256(path)!=str(row["sha256"]):
            _fail("G2 premium layer digest mismatch.")
            return
        var im:=Image.load_from_file(path)
        if im==null or im.get_size()!=Vector2i(1280,720):
            _fail("G2 premium layer size invalid.")
            return
        var sprite:=Sprite2D.new()
        sprite.texture=ImageTexture.create_from_image(im)
        sprite.centered=false
        host.add_child(sprite)
    for _i in range(15):
        await process_frame
    if not await _capture(out.path_join("05_GODOT_LAYER_COMPOSITE.png")):
        return
    print("G2_PREMIUM_LAYER_CAPTURE_PASS four actual textures; review only")
    quit(0)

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
    if OS.get_environment("TMB_MC01_FEASIBILITY") == "1":
        var probe: RefCounted = load("res://tests/presentation/eco07_mc01_component_probe.gd").new()
        await probe.call("run",self,out)
        return
    # TSM05 uses the existing native capture runner, not a new studio.
    # This source-only gate deliberately does not initialize old map gameplay.
    if OS.get_environment("TMB_TSM05_SOURCE_CAPTURE")=="1":
        await _capture_tsm05_source(out)
        return
    var exact_root := OS.get_environment("TMB_JX3D_EXACT_BEAUTY_ROOT")
    if not exact_root.is_empty():
        await _capture_jx3d_exact_beauty(out,exact_root)
        return
    var premium_root := OS.get_environment("TMB_G2_PREMIUM_LAYER_ROOT")
    if not premium_root.is_empty():
        await _capture_g2_premium_layers(out,premium_root)
        return
    _cleanup()
    var living_sect_source := OS.get_environment("TMB_LIVING_SECT_SAVE")
    var field_source := OS.get_environment("TMB_FIELD_VISUAL_SOURCE")
    var mine_source:=OS.get_environment("TMB_MINING_VISUAL_SOURCE")
    var forge_source: String=OS.get_environment("TMB_FORGE_VISUAL_SOURCE")
    if not mine_source.is_empty():
        field_source=mine_source
    if not forge_source.is_empty():
        field_source=forge_source
    if not living_sect_source.is_empty():
        if not FileAccess.file_exists(living_sect_source) or FileAccess.get_sha256(living_sect_source) != "7084602cf021b6b38ab14259bf10c07545844d7f7a03d89df8b406809d069e06":
            _fail("Living Sect: immutable CI336 earned source missing or checksum mismatch.")
            return
        field_source = living_sect_source
    if not field_source.is_empty():
        if not FileAccess.file_exists(field_source):
            _fail("Exact isolated field transaction source missing.")
            return
        # SAFE02 intentionally uses a fixed deterministic future wall clock.
        # Rebase only the disposable GUI copy, just before scene startup.
        # Never change the original transaction snapshot or production clock.
        var fixture := SaveService.new().load_from_path(field_source)
        if fixture == null:
            _fail("Field source failed canonical Save validation.")
            return
        var payload := fixture.to_dict().duplicate(true)
        var old_wall := fixture.runtime_last_wall_unix
        var old_remainder := fixture.runtime_unconsumed_wall_seconds
        if old_remainder != 0.0:
            _fail("Field fixture has unexpected offline backlog.")
            return
        fixture.runtime_last_wall_unix = int(Time.get_unix_time_from_system())
        var expected := payload.duplicate(true)
        expected["runtime_last_wall_unix"] = fixture.runtime_last_wall_unix
        if fixture.to_dict() != expected or SaveService.new().save_to_path(fixture,SAVE_PATH) != OK:
            _fail("Field fixture clock-only copy failed.")
            return
        print("V3 FIELD FIXTURE CLOCK HANDOFF ",JSON.stringify({"source_wall":old_wall,"gui_wall":fixture.runtime_last_wall_unix,"tick":fixture.tick,"only_wall_rebased":true,"original_sha256":FileAccess.get_sha256(field_source)}))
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
    if OS.get_environment("TMB_G1_SPATIAL_WORK_CAPTURE")=="1":
        if field_source.is_empty() or FileAccess.get_sha256(field_source)!="7084602cf021b6b38ab14259bf10c07545844d7f7a03d89df8b406809d069e06":
            _fail("G1 spatial work probe requires exact CI336.")
            return
        await _capture_g1_spatial_work(out,state)
        return
    if OS.get_environment("TMB_G1_CANONICAL_UI_CAPTURE")=="1":
        if field_source.is_empty() or FileAccess.get_sha256(field_source)!="7084602cf021b6b38ab14259bf10c07545844d7f7a03d89df8b406809d069e06":
            _fail("G1 UI probe requires exact CI336.")
            return
        await _capture_g1_canonical_ui(out,state)
        return
    if not living_sect_source.is_empty():
        if not await _capture_living_sect_p1a(out,state,living_sect_source):
            return
        screen.set("runtime_ready",false)
        call_deferred("_dispose_forge_capture",0)
        return
    if not field_source.is_empty():
        var tag:=field_source.get_file().get_basename()
        var extras:=["harvest_leaf","harvest_root","harvest_grain","nursery","survey","soil","qi_branch","rejuvenate"]
        if not forge_source.is_empty():
            if not await _capture_forge_living(out,state,tag):
                return
        elif not mine_source.is_empty():
            if not await _capture_mining_living(out,state,mine_source):
                return
        elif tag in extras:
            if not await _capture_field_occupation(out,state,tag):
                return
        elif not await _capture_field_v3(out,state):
            return
        if not forge_source.is_empty():
            print("FORGE NATIVE CAPTURE PASS")
            forge_disposal_pending=true
            call_deferred("_dispose_forge_capture",0)
            return
        screen.set("runtime_ready",false)
        screen.queue_free()
        await process_frame
        _cleanup()
        print("KK MINING NATIVE CAPTURE PASS" if not mine_source.is_empty() else "V3 FIELD NATIVE CAPTURE PASS")
        quit(0)
        return
    if OS.get_environment("TMB_LIVING_WORLD_CAPTURE")=="1":
        if not await _capture_living_weather(out):
            return
        screen.set("runtime_ready",false)
        call_deferred("_dispose_forge_capture",0)
        return
    if OS.get_environment("TMB_GOLDEN_SECT_CAPTURE")=="1":
        if not await _capture_golden_sect_art(out):
            return
        screen.set("runtime_ready",false)
        call_deferred("_dispose_forge_capture",0)
        return
    if OS.get_environment("TMB_UI_FOUNDATION") == "1":
        if not await _capture_ui_foundation(out):
            return
        screen.set("runtime_ready",false)
        call_deferred("_dispose_forge_capture",0)
        return
    if OS.get_environment("TMB_UI_AUDIT") == "1":
        if not await _capture_ui_audit(out,state):
            return
        screen.set("runtime_ready",false)
        screen.queue_free()
        await process_frame
        _cleanup()
        print("UX AUDIT ROUTE CAPTURE COMPLETE; combat and visual review remain separate")
        quit(0)
        return
    # Owner-approved full-data UI fixture: never exported or used as an
    # earned Save. The existing isolated user path is cleaned on every exit.
    if OS.get_environment("TMB_UI_FULL_DATA") == "1":
        if not await _capture_full_data(out,state):
            return
        screen.set("runtime_ready",false)
        screen.queue_free()
        await process_frame
        _cleanup()
        print("IMPERIAL_UI_FULL_DATA_CAPTURE PASS (synthetic fixture; visual only)")
        quit(0)
        return
    # Existing facility review, focused on alchemy only. This is not the
    # canonical Foundation/map acceptance mode above. No map evidence emitted.
    if OS.get_environment("TMB_FACILITIES_ONLY") == "1" and OS.get_environment("TMB_FACILITY_FOCUS") == "alchemy":
        if not await _capture_all_facilities(out,false):
            return
        screen.set("runtime_ready",false)
        screen.queue_free()
        await process_frame
        _cleanup()
        print("ALCHEMY_NATIVE_FACILITY_REVIEW_COMPLETE; canonical MAP01 and Web acceptance not tested")
        quit(0)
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

# QA only, excluded from release by export_presets.cfg tests/*.
# Do not seed receipts, job settlement counters, learned skills or player Saves.
# Open-point attributes have no authored ceiling; 9999 is a deliberate
# overflow/layout stress value, not a new gameplay maximum.
func _full_data_disciple(state: SimulationState) -> DiscipleState:
    var ids: Array = state.disciples.keys()
    ids.sort()
    for id in ids:
        var actor: DiscipleState = state.disciples[id]
        if DiscipleRealmProgressV2.progression_ready(actor) and actor.foundation_model_version == FoundationSystem.MODEL_D7:
            return actor
    var recruit := RecruitmentSystem.new()
    var candidate := recruit.generate_candidate(state,DiscipleGeneratorV2.SOURCE_ORDINARY)
    if candidate == null or not bool(recruit.accept_candidate(state,candidate.id).get("ok",false)):
        return null
    var actor: DiscipleState = state.disciples.get(candidate.id)
    if actor == null or actor.foundation_model_version != FoundationSystem.MODEL_D7 or not DiscipleRealmProgressV2.progression_ready(actor):
        return null
    return actor

func _seed_full_data_identity(actor: DiscipleState) -> bool:
    var foundation := FoundationSystem.new()
    for dim: StringName in FoundationSystem.DIMENSIONS:
        var amount: float = 9999.0-float(actor.get(str(dim)))
        if amount > 0.0 and not foundation.add_permanent_points(actor,dim,amount):
            return false
    var layers: Dictionary = actor.v2_birth_profile["layers"]
    var roots: Dictionary = layers["spiritual_root"]["current_values"]
    for root_id in DiscipleBirthProfileV2.BASE_ROOT_IDS:
        roots[str(root_id)] = 100
    var talents: Dictionary = layers["profession_talent"]["talents"]
    for talent_id in DiscipleBirthProfileV2.PROFESSION_TALENT_IDS:
        talents[str(talent_id)] = 5
    # Populate optional identity panels with valid catalogue IDs in this
    # synthetic fixture only. No fabricated activation/progression receipt.
    var bloodline: Dictionary = layers["bloodline"]
    if str(bloodline.get("bloodline_id","none")) == "none":
        bloodline["bloodline_id"] = str(DiscipleBirthCatalogueV2.BLOODLINES[0])
        bloodline["birth_purity"] = 100
        bloodline["awakened"] = false
        bloodline["active"] = false
    bloodline["current_purity"] = 100
    bloodline["revealed"] = true
    var physique: Dictionary = layers["physique"]
    if str(physique.get("physique_id","none")) == "none":
        physique["physique_id"] = str(DiscipleBirthCatalogueV2.PHYSIQUES[0][0])
        physique["active"] = false
    physique["revealed"] = true
    var destiny: Dictionary = layers["destiny"]
    if str(destiny.get("destiny_id","none")) == "none":
        destiny["destiny_id"] = str(DiscipleBirthCatalogueV2.FATES[0][0])
        destiny["origin"] = "birth"
        destiny["active"] = false
    destiny["revealed"] = true
    if not DiscipleBirthProfileV2.valid_complete_birth(actor.v2_birth_profile) or not foundation.validate_disciple(actor).is_empty():
        return false
    actor.v2_realm_progress = {}
    var initialized: Dictionary = DiscipleRealmProgressV2.initialize(actor,DiscipleRealmProgressV2.MAX_REALM,DiscipleRealmProgressV2.MAX_FLOOR,DiscipleRealmProgressV2.MAX_REALM,DiscipleRealmProgressV2.MAX_FLOOR)
    if not bool(initialized.get("ok",false)):
        return false
    actor.hp = actor.max_hp
    return true

func _full_data_gear_item(template_id: String, grade: int, item_id: String, maxed: bool) -> Dictionary:
    var item: Dictionary = R24EarnedGear.make_earned_item(template_id,grade,item_id,"loot","qa_only/"+item_id,"qa_only/"+item_id)
    if item.is_empty():
        return {}
    if maxed:
        var row: Dictionary = R24EarnedGear.definition(template_id)
        var level: int = R24EarnedGear.MAX_ENHANCEMENT
        item["r24_enhancement"] = level
        item["stats"] = R24EarnedGear.flat_stats(row,grade,level,true)
        var xp: int = R24EarnedGear.EnhancementV2.xp_threshold(int(row["realm"]),R24EarnedGear.EnhancementV2.xp_grade(item),level)
        R24EarnedGear.EnhancementV2.write_progress(item,xp,0,{})
    return item if R24EarnedGear.valid_item(item) else {}

# Geometry checks on actual native controls, not a separate mockup.
func _fg_profile_bounds(panel: Control) -> bool:
    var scroll := panel.find_child("DiscipleTabContentScroll",true,false) as ScrollContainer
    if scroll == null:
        return _fail("FG03 profile scroll missing")
    var details := scroll.get_parent() as Control
    if details == null:
        return _fail("FG03 profile content missing")
    var actions: Array[Button] = []
    for child in details.get_children():
        if child is Button and child.is_visible_in_tree() and child.position.y >= 340.0 and child.position.y < 390.0:
            actions.append(child as Button)
    var bounds := Rect2(Vector2.ZERO,details.size).grow(1.0)
    for i in range(actions.size()):
        if not bounds.encloses(actions[i].get_rect()):
            return _fail("FG03 action outside profile: "+str(actions[i].name))
        for j in range(i+1,actions.size()):
            if actions[i].get_rect().intersects(actions[j].get_rect()):
                return _fail("FG03 action overlap: %s / %s" % [actions[i].name,actions[j].name])
    # CI525 passed the old footer-only gate despite visible clipping.
    var status := panel.find_child("DiscipleDeepCurrentStatus",true,false) as Label
    if status == null:
        return _fail("FG04 identity status missing")
    var showcase := status.get_parent() as Control
    if showcase == null:
        return _fail("FG04 portrait parent missing")
    for raw in showcase.get_children():
        if raw is Label and raw.is_visible_in_tree():
            if not Rect2(Vector2.ZERO,showcase.size).grow(1.0).encloses(raw.get_rect()):
                return _fail("FG04 identity label outside portrait: "+str(raw.name))
    if scroll.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
        return _fail("FG04 horizontal profile scrolling is not disabled")
    var raster_tabs := 0
    for child in panel.get_children():
        if child is Button and str(child.name).begins_with("DeepDiscipleTab_"):
            if child.icon == null or child.tooltip_text.is_empty():
                return _fail("FG05 missing raster tab or tooltip: "+str(child.name))
            raster_tabs += 1
    if raster_tabs != 8:
        return _fail("FG05 actual profile must retain eight raster tabs")
    var manager := scroll.get_node_or_null("DiscipleEquipmentManager") as VBoxContainer
    if manager != null:
        var grid := manager.get_node_or_null("FG09EquipmentSlots") as GridContainer
        var slots: Array[String] = []
        for raw in manager.get_children():
            if str(raw.name).begins_with("EquipmentCurrent_"):
                slots.append(str(raw.name).trim_prefix("EquipmentCurrent_"))
        if not slots.is_empty():
            if grid == null or grid.columns != 6 or grid.get_child_count() != slots.size():
                return _fail("FG09 equipment slot grid does not represent every canonical slot")
            var used_regions: Array[Rect2] = []
            for key in slots:
                var card := grid.get_node_or_null("FG09GearSlot_"+key) as Button
                if card == null or card.icon == null or card.tooltip_text.is_empty():
                    return _fail("FG09 equipment slot icon/tooltip missing: "+key)
                var atlas := card.icon as AtlasTexture
                if atlas == null or used_regions.has(atlas.region):
                    return _fail("FG10 missing/distinct raster equipment glyph: "+key)
                used_regions.append(atlas.region)
                card.pressed.emit()
                var effect := manager.get_node_or_null("FG10GearStats_"+key) as Label
                var comparison := manager.get_node_or_null("EquipmentPreview_"+key) as Label
                if effect == null or not effect.is_visible_in_tree() or effect.tooltip_text.is_empty():
                    return _fail("FG10 selected equipment exact effects missing: "+key)
                if comparison == null or not comparison.is_visible_in_tree() or comparison.tooltip_text.is_empty():
                    return _fail("FG10 selected candidate exact comparison missing: "+key)
                var controls := manager.get_node_or_null("EquipmentControls_"+key) as Control
                if controls == null or not controls.is_visible_in_tree():
                    return _fail("FG09 slot does not expose existing equipment actions: "+key)
                for other_key in slots:
                    if other_key == key:
                        continue
                    var other := manager.get_node_or_null("EquipmentControls_"+other_key) as Control
                    if other != null and other.is_visible_in_tree():
                        return _fail("FG09 multiple slot action rows visible")
                    var other_effect := manager.get_node_or_null("FG10GearStats_"+other_key) as Control
                    if other_effect != null and other_effect.is_visible_in_tree():
                        return _fail("FG10 multiple slot effect rows visible")
            var first := grid.get_node_or_null("FG09GearSlot_weapon") as Button
            if first != null:
                first.pressed.emit()
        var right := scroll.get_global_rect().end.x+1.0
        if grid != null and grid.get_global_rect().end.x > right:
            return _fail("FG09 gear grid horizontal overflow")
        for row in manager.get_children():
            if row is HBoxContainer:
                for raw in row.get_children():
                    if raw is Control and raw.is_visible_in_tree() and raw.get_global_rect().end.x > right:
                        return _fail("FG04 equipment action horizontally clipped: "+str(raw.name))
    elif str(screen.get("disciple_profile_active_tab_name")) == "Bách Nghệ":
        # IR01 has a dedicated read-only structured view rather than FG09's
        # compact/exact text toggle. Retain all shared profile checks above
        # and leave the original eight-tab / equipment checks untouched.
        var profession := scroll.get_node_or_null("IR01ProfessionProfile") as Control
        if profession == null or not profession.is_visible_in_tree():
            return _fail("IR01 structured profession profile missing")
        var capability := profession.find_child("IR01CapabilityDetail",true,false) as Panel
        if capability == null or not capability.is_visible_in_tree():
            return _fail("IR01 capability detail missing")
        var rail := profession.get_node_or_null("IR01FixedRoleRail") as Control
        var techniques := profession.find_child("IR01FixedNodeRail",true,false) as Control
        var reading_scroll := profession.find_child("IR01DetailScroll",true,false) as ScrollContainer
        if rail == null or techniques == null or reading_scroll == null or scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
            return _fail("IR01 fixed rails or independent detail scroll missing")
        # Validate the settled viewport against the actual footer, not only
        # the potentially expanded scroll rect (CI50515579642 visual defect).
        var legend := details.get_node_or_null("IR01ReferenceLegend") as Control
        var locate := details.get_node_or_null("LocateDiscipleOnMap") as Control
        if legend == null or locate == null:
            return _fail("IR01 footer missing")
        var view_bounds := scroll.get_global_rect().grow(1.0)
        if view_bounds.end.y > minf(legend.get_global_rect().position.y,locate.get_global_rect().position.y):
            return _fail("IR01 viewport overlaps footer")
        for region in [rail,techniques,capability]:
            if not view_bounds.encloses(region.get_global_rect()):
                return _fail("IR01 fixed region clipped: "+str(region.name))
        if not capability.get_global_rect().grow(1.0).encloses(reading_scroll.get_global_rect()):
            return _fail("IR01 independent detail viewport outside card")
        for raw in techniques.find_children("IR01Node_*","Button",true,false):
            var choice := raw as Button
            var text_width := choice.get_theme_font("font").get_string_size(choice.text,HORIZONTAL_ALIGNMENT_LEFT,-1,choice.get_theme_font_size("font_size")).x
            var ink_width := choice.size.x-choice.get_theme_stylebox("normal").get_minimum_size().x
            if text_width > ink_width+0.5:
                return _fail("IR01 technique name clipped: "+choice.text)
        var role_ids: Array[String] = ["mining","forestry","herbalism","alchemy","forging","logistics","talisman","formation"]
        for role_id in role_ids:
            var selector := profession.find_child("IR01Role_"+role_id,true,false) as Button
            if selector == null or not selector.is_visible_in_tree() or selector.icon == null:
                return _fail("IR01 actual profession selector or raster icon missing: "+role_id)
    else:
        var reading := scroll.get_node_or_null("FG09ProfileReading") as VBoxContainer
        var summary := scroll.find_child("FG09ProfileSummary",true,false) as Control
        var original := scroll.find_child("DiscipleTabContentText",true,false) as Label
        var toggle := scroll.find_child("FG09ProfileDetailToggle",true,false) as Button
        if reading == null or summary == null or original == null or toggle == null or original.text.is_empty():
            return _fail("FG09 compact profile or exact report missing")
        if not summary.has_meta("fg10_tab") or summary.get_child_count() == 0:
            return _fail("FG10 semantic tab summary missing")
        var report_before := original.text
        toggle.set_pressed_no_signal(true)
        toggle.toggled.emit(true)
        if not original.is_visible_in_tree() or summary.is_visible_in_tree() or original.text != report_before:
            return _fail("FG09 full original profile unavailable or modified")
        toggle.set_pressed_no_signal(false)
        toggle.toggled.emit(false)
        if not summary.is_visible_in_tree() or original.is_visible_in_tree():
            return _fail("FG09 summary did not restore")
    return true

func _fg_warehouse_bounds(panel: Control) -> bool:
    var inventory := panel.find_child("SectWarehouseInventoryBrowser",true,false) as Control
    var scroll := screen.get("building_operation_live_scroll") as ScrollContainer
    var art := panel.find_child("BuildingOperationArtFrame",true,false) as Control
    if inventory == null or scroll == null or art == null or not inventory.is_visible_in_tree() or art.is_visible_in_tree():
        return _fail("FG03 full-width warehouse inventory route missing")
    if scroll.size.x < 1100.0:
        return _fail("FG03 warehouse inventory did not expand")
    for key in ["Art02WarehouseStockGallery","WarehouseEquipmentGrid"]:
        var grid := inventory.find_child(key,true,false) as GridContainer
        if grid == null or not grid.is_visible_in_tree():
            continue
        if grid.columns != (5 if key == "Art02WarehouseStockGallery" else 3):
            return _fail("FG03 warehouse column count wrong: "+key)
        if grid.get_global_rect().end.x > scroll.get_global_rect().end.x+1.0:
            return _fail("FG03 warehouse horizontal overflow: "+key)
    return true

func _capture_full_data(out: String,state: SimulationState) -> bool:
    if not state.sect.p3_7_resources_enabled or not state.sect.equipment_enabled:
        return _fail("QA FULL DATA requires canonical Warehouse and equipment.")
    var actor: DiscipleState = _full_data_disciple(state)
    if actor == null or not _seed_full_data_identity(actor):
        return _fail("QA FULL DATA could not initialize a valid high-end V2 identity.")
    var warehouse := WarehouseSystem.new()
    var resources: Array[StringName] = warehouse.registry.all_resource_ids()
    # Many full-width numeric stacks and one exact safe-stack boundary.
    # Avoid multiplying the entire catalogue by the integer ceiling.
    for index in range(resources.size()):
        var id: StringName = resources[index]
        var target: int = WarehouseSystem.MAX_SAFE_STACK if index == 0 else 999999999
        var missing: int = target-warehouse.quantity(state,id)
        if missing > 0 and not warehouse.add(state,id,missing):
            return _fail("QA FULL DATA resource rejected: "+str(id))
    var templates: Dictionary = R24EarnedGear.templates()
    var template_ids: Array = templates.keys()
    template_ids.sort()
    var best_slots: Dictionary = {}
    var first_slots: Dictionary = {}
    for index in range(template_ids.size()):
        var template_id: String = str(template_ids[index])
        var row: Dictionary = R24EarnedGear.definition(template_id)
        var slot: String = str(row.get("slot",""))
        var item_id: String = "qa_full_%05d" % index
        var item: Dictionary = _full_data_gear_item(template_id,6,item_id,true)
        if item.is_empty():
            return _fail("QA FULL DATA catalogue item rejected: "+template_id)
        state.sect.equipment_items[item_id] = item
        if not best_slots.has(slot) or int(row["realm"]) > int(best_slots[slot]["realm"]):
            best_slots[slot] = {"realm":int(row["realm"]),"item_id":item_id,"template":template_id}
        if not first_slots.has(slot) or int(row["realm"]) < int(first_slots[slot]["realm"]):
            first_slots[slot] = {"realm":int(row["realm"]),"template":template_id}
    var gear := EquipmentSystem.new()
    for slot: StringName in EquipmentSystem.R24_SLOTS:
        var key: String = str(slot)
        if not best_slots.has(key) or not first_slots.has(key):
            return _fail("QA FULL DATA slot absent: "+key)
        for grade in range(1,6):
            var variant_id: String = "qa_full_%s_q%d" % [key,grade]
            var variant: Dictionary = _full_data_gear_item(str(first_slots[key]["template"]),grade,variant_id,false)
            if variant.is_empty():
                return _fail("QA FULL DATA quality variant rejected: "+variant_id)
            state.sect.equipment_items[variant_id] = variant
        if not gear.manual_equip(state,actor.id,StringName(best_slots[key]["item_id"]),true):
            return _fail("QA FULL DATA canonical equip rejected: "+key)
    var errors: Array[String] = state.validate_invariants()
    errors.append_array(warehouse.validate_invariants(state))
    errors.append_array(gear.validate_invariants(state))
    if not errors.is_empty():
        return _fail("QA FULL DATA invariant rejection: "+JSON.stringify(errors))
    var proof := {"fixture_only":true,"earned_progression":false,"source_sha":OS.get_environment("GITHUB_SHA"),
        "resource_ids":resources.size(),"gear_templates":template_ids.size(),"gear_quality_variants":50,
        "equipment_records":state.sect.equipment_items.size(),"equipped_slots":actor.equipped_items.size(),
        "disciple_id":str(actor.id),"roster":state.disciples.size(),"foundation_target_points":9999,
        "cultivation_realm_floor":[30,10],"body_realm_floor":[30,10],"root_current_max":100,"talent_grade":5,
        "max_gear_grade":6,"max_enhancement":25,"save_exported":false,"invariants":"PASS",
        "limits":"Synthetic UI density and bounds only; no earned receipt, combat, maximum population, or physical hardware acceptance."}
    var proof_file := FileAccess.open(out.path_join("qa_full_data_manifest.json"),FileAccess.WRITE)
    if proof_file == null:
        return _fail("QA FULL DATA evidence write failed.")
    proof_file.store_string(JSON.stringify(proof,"  "))
    proof_file.close()
    screen.call("_refresh_all")
    for _frame in range(3):
        await process_frame
    if not await _capture(out.path_join("full_00_map.png")):
        return false
    screen.call("_open_player_building",SectMapPresentation.DEST_WAREHOUSE)
    await process_frame
    var warehouse_panel := screen.find_child("BuildingOperationPanel",true,false) as Control
    var inventory_tab := warehouse_panel.find_child("FacilityTab_2",true,false) as Button if warehouse_panel != null else null
    if inventory_tab == null:
        return _fail("FG03 full-data warehouse inventory tab missing")
    inventory_tab.pressed.emit()
    for _frame in range(3):
        await process_frame
    if not _fg_warehouse_bounds(warehouse_panel):
        return false
    proof["warehouse_inventory_bounds"] = "PASS"
    if not await _capture(out.path_join("full_01_warehouse.png")):
        return false
    var tabs: Array[String] = ["Tổng Quan","Thuộc tính","Công pháp","Trang bị","Hành Trang","Huyết Mạch","Thể Chất","Quan hệ"]
    for index in range(tabs.size()):
        screen.call("_open_disciple_deep_screen",actor.id,tabs[index])
        for _frame in range(2):
            await process_frame
        var panel: Control = screen.find_child("DiscipleDeepScreen",true,false) as Control
        if panel == null or not panel.is_visible_in_tree() or str(screen.get("disciple_profile_active_tab_name")) != tabs[index]:
            return _fail("QA FULL DATA real profile tab did not open: "+tabs[index])
        if not _fg_profile_bounds(panel):
            return false
        if not await _capture(out.path_join("full_profile_%02d.png" % index)):
            return false
    proof["eight_profile_command_bounds"] = "PASS"
    screen.call("_bottom_action","home")
    await process_frame
    var density: Dictionary = _seed_max_facility_density(state)
    proof["facility_max_density"] = density
    proof["roster"] = state.disciples.size()
    proof["limits"] = "Isolated synthetic MAX visual load only. Full staffing is distinct from physical work: 22 mine and 22 forest paid jobs across two real V3 sources each, 8 occupied plots for 24 assigned field workers, 12 alchemy and 12 forge jobs. No stock injection, artificial time advance for extraction, duration override, earned progression or hardware acceptance. One fully equipped profile, not 480."
    var density_file := FileAccess.open(out.path_join("qa_full_data_manifest.json"),FileAccess.WRITE)
    if density_file == null:
        return _fail("QA FULL DATA density evidence write failed.")
    density_file.store_string(JSON.stringify(proof,"  "))
    density_file.close()
    if not bool(density.get("ok",false)):
        return _fail("QA FULL DATA setup rejected: "+JSON.stringify(density))
    screen.call("_refresh_all")
    await process_frame
    var pa01_proof: Dictionary = {}
    for entry in [[SectMapPresentation.DEST_MINE,"mine"],[SectMapPresentation.DEST_LINH_FOREST,"forest"],[SectMapPresentation.DEST_SPIRIT_FIELD,"field"],[SectMapPresentation.DEST_ALCHEMY_HALL,"alchemy"],[SectMapPresentation.DEST_FORGE,"forge"]]:
        screen.call("_open_player_building",StringName(entry[0]))
        for _i in range(2):
            await process_frame
        if not await _capture(out.path_join("full_facility_"+str(entry[1])+".png")):
            return false
        if str(entry[1]) == "mine":
            pa01_proof = await _capture_pa01_live_motion(out,state)
        var panel := screen.find_child("BuildingOperationPanel",true,false) as Control
        if panel == null or not panel.is_visible_in_tree():
            return _fail("Max facility panel missing: "+str(entry[1]))
        var action_tab := panel.find_child("FacilityTab_1",true,false) as Button
        if action_tab == null:
            return _fail("Max facility actions missing: "+str(entry[1]))
        action_tab.pressed.emit()
        await process_frame
        for section in ["production","crew","upgrade","advanced"]:
            screen.call("_facility_actions_set",section)
            await process_frame
            if not await _capture(out.path_join("full_facility_%s_action_%s.png" % [str(entry[1]),section])):
                return false
        var status_tab := panel.find_child("FacilityTab_2",true,false) as Button
        if status_tab == null:
            return _fail("Max facility status missing: "+str(entry[1]))
        status_tab.pressed.emit()
        await process_frame
        if not await _capture(out.path_join("full_facility_%s_status.png" % str(entry[1]))):
            return false
    print("QA FULL DATA MANIFEST ",JSON.stringify(proof))
    print("QA PA01 MOTION MANIFEST ",JSON.stringify(pa01_proof))
    if not bool(pa01_proof.get("ok",false)):
        return _fail("PA01 actual native room/22-job/motion evidence incomplete: "+JSON.stringify(pa01_proof))
    if not bool(density.get("full_jobs",false)):
        return _fail("QA FULL DATA canonical active capacity/staffing incomplete: "+JSON.stringify(density))
    return true

# Selected mine-only visual evidence from the existing full MAX fixture.
# No new game, no artificial job admission, no forced animation frame/tick.
func _capture_pa01_live_motion(out: String,state: SimulationState) -> Dictionary:
    var proof: Dictionary = {
        "capture":"Godot actual viewport frames (isolated FULL MAX fixture)",
        "width":1280,"height":720,"expected_actual_jobs":22,
        "roster":state.disciples.size(),"tick":state.tick,
        "frames":[],"ok":false
    }
    var pilot := screen.find_child("PremiumMinePilot",true,false) as Control
    var site: BuildingState = screen.call("_facility_dashboard_site")
    proof["level"] = site.level if site != null else 0
    proof["assigned"] = BuildingSystem.new().assigned_worker_ids(state,site).size() if site != null else 0
    proof["actual_job_rows"] = BuildingSystem.new().resource_timer_jobs(site).size() if site != null else 0
    proof["room_visible"] = pilot != null and pilot.is_visible_in_tree()
    proof["imported_pa01"] = ResourceLoader.exists("res://art/uiux/premium_art_v2/PA01_mine.webp","Texture2D")
    var active_ids: Array = []
    if pilot != null:
        active_ids = Array(pilot.get("_active_ids")).duplicate()
    proof["live_worker_ids"] = active_ids
    proof["active_jobs"] = active_ids.size()
    proof["sprite_atlas_loaded"] = pilot != null and pilot.get("_work_texture") != null
    if bool(proof["room_visible"]) and bool(proof["imported_pa01"]):
        var start_ms := Time.get_ticks_msec()
        var seen_frames: Dictionary = {}
        for index in range(10):
            if index > 0:
                await create_timer(0.14).timeout
            await RenderingServer.frame_post_draw
            var raster := root.get_texture().get_image()
            var name := "pa01_live_%02d.png" % index
            if raster == null or raster.is_empty() or raster.get_size() != Vector2i(1280,720):
                proof["error"] = "missing actual framebuffer: "+name
                break
            var frame_ms := Time.get_ticks_msec()-start_ms
            var frame_index := int(pilot.get("_frame"))
            if raster.save_png(out.path_join(name)) != OK:
                proof["error"] = "PNG write failed: "+name
                break
            seen_frames[frame_index] = true
            proof["frames"].append({"file":name,"elapsed_ms":frame_ms,"atlas_frame":frame_index,"tick":state.tick})
        proof["distinct_atlas_frames"] = seen_frames.size()
        proof["ok"] = (
            int(proof["level"]) == 100 and int(proof["roster"]) == 480 and
            int(proof["assigned"]) == 22 and int(proof["actual_job_rows"]) == 22 and
            active_ids.size() == 22 and bool(proof["sprite_atlas_loaded"]) and
            proof["frames"].size() == 10 and seen_frames.size() >= 3 and
            int(proof["tick"]) == state.tick
        )
    var manifest := FileAccess.open(out.path_join("pa01_runtime_manifest.json"),FileAccess.WRITE)
    if manifest == null:
        proof["ok"] = false
        proof["error"] = "PA01 manifest write failed"
    else:
        manifest.store_string(JSON.stringify(proof,"  "))
        manifest.close()
    return proof

# Isolated density fixture. Synthetic level and roster values are never
# exported; real producer admission owns every job, debit and receipt.
func _seed_max_facility_density(state: SimulationState) -> Dictionary:
    var poll: Timer = screen.get("runtime_poll_timer") as Timer
    var autosave: Timer = screen.get("autosave_timer") as Timer
    if poll != null:
        poll.stop()
    if autosave != null:
        autosave.stop()
    var system := BuildingSystem.new()
    var workforce := WorkforceSystem.new()
    var recruitment := RecruitmentSystem.new()
    # CI524: the live starter scene can admit an extraction timer before this
    # isolated fixture stops polling. The later housing/forge construction
    # calendar staging leaves that old timer due but not processed; its worker
    # then correctly rejects a second job. Release only these pre-existing
    # extraction reservations through the real cancellation API, before any
    # synthetic time/level change. Never clear rows or fabricate stock/receipts.
    var startup_releases: Array[Dictionary] = []
    var startup_tick: int = state.tick
    var startup_receipt_count: int = state.sect.economy_a_receipts.size()
    for raw_site in state.buildings.values():
        if not raw_site is BuildingState:
            continue
        var startup_site: BuildingState = raw_site
        if startup_site.building_type not in [BuildingSystem.TYPE_MINE,BuildingSystem.TYPE_LINH_FOREST]:
            continue
        for startup_job in system.resource_timer_jobs(startup_site):
            if not startup_job is Dictionary:
                return {"ok":false,"reason":"invalid pre-existing extraction timer"}
            var startup_worker := StringName(startup_job.get("worker_id",""))
            var startup_job_id := str(startup_job.get("job_id",""))
            if startup_worker == &"" or startup_job_id.is_empty() or not state.disciples.has(startup_worker) or not system.cancel_resource_timer(state,startup_worker):
                return {"ok":false,"reason":"canonical startup extraction cancellation rejected","site":str(startup_site.id),"job":startup_job_id,"worker":str(startup_worker)}
            startup_releases.append({"site":str(startup_site.id),"worker":str(startup_worker),"job_id":startup_job_id,"resource":str(startup_job.get("resource_id","")),"finish_tick":int(startup_job.get("finish_tick",-1)),"released_at_tick":startup_tick})
        if not system.resource_timer_jobs(startup_site).is_empty():
            return {"ok":false,"reason":"pre-existing extraction timers not fully released","site":str(startup_site.id)}
    if state.tick != startup_tick or state.sect.economy_a_receipts.size() != startup_receipt_count:
        return {"ok":false,"reason":"startup release changed calendar or receipt count"}
    state.sect.economy_a_enabled = true
    state.sect.economy_a_policy["r24_funded_jobs"] = true
    state.sect.economy_a_policy["sx_v55_bulk_production"] = false
    state.sect.spirit_stones = 1000000000000
    state.sect.hall_governance["sect_rank_index"] = 27
    var hall: BuildingState = system.primary_building(state,BuildingSystem.TYPE_MAIN_HALL)
    if hall == null:
        return {"ok":false,"reason":"main hall absent"}
    hall.level = hall.max_level
    for _attempt in range(5):
        for house in SectResidenceSystemV1.all_houses(state):
            if house.status == BuildingSystem.STATUS_ACTIVE:
                house.level = house.max_level
        SectResidenceSystemV1.refresh_capacity(state)
        if SectResidenceSystemV1.current_limit(state) >= 480:
            break
        var house_result: Dictionary = SectResidenceSystemV1.construct(state,"qa_max_house_%d" % _attempt)
        if not bool(house_result.get("ok",false)):
            return {"ok":false,"reason":"house admission","result":house_result}
        var built_house: BuildingState = state.buildings.get(str(house_result["building_id"]))
        state.tick = maxi(state.tick,int(house_result["construction_finish_tick"]))
        if not SectResidenceSystemV1.complete_due_construction(state,built_house):
            return {"ok":false,"reason":"house completion","result":house_result}
    SectResidenceSystemV1.refresh_capacity(state)
    var cap: int = SectResidenceSystemV1.current_limit(state)
    if cap != 480:
        return {"ok":false,"reason":"canonical population capacity not 480","capacity":cap}
    # Canonical recruitment establishes all identity/relationship/bed state;
    # only this disposable fixture promotes recruits to the display boundary.
    while state.disciples.size() < cap:
        var candidate: CandidateState = recruitment.generate_candidate(state,DiscipleGeneratorV2.SOURCE_ORDINARY)
        if candidate == null:
            return {"ok":false,"reason":"candidate generation rejected","roster":state.disciples.size()}
        var accepted: Dictionary = recruitment.accept_candidate(state,candidate.id)
        if not bool(accepted.get("ok",false)):
            return {"ok":false,"reason":"candidate admission","result":accepted}
        var recruit: DiscipleState = state.disciples.get(candidate.id)
        recruit.v2_realm_progress = {}
        var initialized: Dictionary = DiscipleRealmProgressV2.initialize(recruit,30,10,30,10)
        if not bool(initialized.get("ok",false)):
            return {"ok":false,"reason":"fixture progression rejected","result":initialized}
    SectResidenceSystemV1.auto_assign_beds(state)
    var ids: Array = state.disciples.keys()
    ids.sort()
    var forge: BuildingState = system.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if forge == null:
        var build_result: Dictionary = R24EarnedGear.start_build(state,StringName(ids.back()))
        if not bool(build_result.get("ok",false)):
            return {"ok":false,"reason":"forge construction admission","result":build_result}
        forge = system.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
        if forge == null:
            return {"ok":false,"reason":"forge not created"}
        state.tick = maxi(state.tick,int(build_result["finish_tick"]))
        R24EarnedGear.process_site(state,forge)
        if forge.status != BuildingSystem.STATUS_ACTIVE:
            return {"ok":false,"reason":"forge construction did not complete"}
    var kinds: Array[StringName] = [BuildingSystem.TYPE_MINE,BuildingSystem.TYPE_LINH_FOREST,BuildingSystem.TYPE_SPIRIT_FIELD,BuildingSystem.TYPE_ALCHEMY_HALL,BuildingSystem.TYPE_R24_FORGE]
    var professions: Array[StringName] = [WorkforceSystem.PROF_MINING,WorkforceSystem.PROF_FORESTRY,WorkforceSystem.PROF_HERBALISM,WorkforceSystem.PROF_ALCHEMY,WorkforceSystem.PROF_FORGING]
    var targets: Array[int] = [22,22,24,12,12]
    var template_ids: Array = R24EarnedGear.templates().keys()
    template_ids.sort()
    var research_ids: Array[String] = []
    for raw in template_ids:
        var definition: Dictionary = R24EarnedGear.definition(str(raw))
        if int(definition.get("realm",0)) == 1:
            research_ids.append(str(raw))
    var used: Dictionary = {}
    var reports: Array[Dictionary] = []
    var actual_total := 0
    var assigned_total := 0
    var expected_total := 0
    var full := true
    # V3 node capacity is independent of workforce slots. Preserve the 22-job
    # mine motion gate and stress the forest just as heavily using two real
    # selectors. Do not inject stock, change resource duration or move time.
    if not bool(state.sect.economy_a_policy.get("economy_v3_r1_r3",false)):
        return {"ok":false,"reason":"canonical V3 density fixture required"}
    for i in [1,0,2,3,4]:
        var site: BuildingState = system.primary_building(state,kinds[i])
        if site == null:
            return {"ok":false,"reason":"site missing","kind":str(kinds[i])}
        site.level = site.max_level
        var slots: int = system.worker_slots(site)
        if slots != targets[i]:
            return {"ok":false,"reason":"unexpected canonical slot count","kind":str(kinds[i]),"slots":slots}
        var expected_active: int = slots
        var primary_source: StringName = &""
        var secondary_source: StringName = &""
        var initial_nodes: Dictionary = {}
        if i < 2:
            primary_source = &"thanh_thiet" if i == 0 else &"linh_moc"
            secondary_source = &"huyen_thiet" if i == 0 else &"forest_r01_wood2"
            var primary_selection: Dictionary = system.select_mine_ore(state,site.id,primary_source) if i == 0 else system.select_forest_material(state,site.id,primary_source)
            if not bool(primary_selection.get("ok",false)):
                return {"ok":false,"reason":"V3 primary selector rejected","result":primary_selection}
            for resource: StringName in [primary_source,secondary_source]:
                var node: Dictionary = system._v3_extraction_node(site,str(resource),state.tick)
                if int(node.get("batch_v3",0)) <= 0 or int(node.get("stock_v3",-1)) != int(node.get("capacity_v3",-2)) or int(node["capacity_v3"]) != 12*int(node["batch_v3"]):
                    return {"ok":false,"reason":"V3 full physical source capacity unexpected","resource":str(resource),"node":node}
                initial_nodes[str(resource)] = node
        if i == 2:
            var physical_plots: Array = system.spirit_field_plots(state,site)
            expected_active = system.spirit_plot_slots(site)
            if expected_active != 8 or physical_plots.size() != expected_active:
                return {"ok":false,"reason":"fresh V3 field physical plot contract unexpected","plots":physical_plots.size(),"capacity":expected_active}
            system.set_spirit_field_policy(state,site.id,BuildingSystem.FIELD_POLICY_FIXED,SpiritCropRegistry.CROP_THANH_LINH_THAO)
        elif i == 3:
            SX01PillPolicy.install_new_game(state)
            system.set_alchemy_recipe(state,site.id,MedicineCatalogueV2.recipe_id(MedicineCatalogueV2.FAMILY_TUVI,1))
            system.set_alchemy_recipe_enabled(state,site.id,true)
            system.set_alchemy_quality(state,site.id,4)
        var selected: Array[StringName] = []
        for id in system.assigned_worker_ids(state,site):
            if not used.has(id) and selected.size() < slots:
                selected.append(id)
                used[id] = true
        for raw in ids:
            if selected.size() >= slots:
                break
            var id := StringName(raw)
            if used.has(id):
                continue
            var actor: DiscipleState = state.disciples[id]
            if actor.worksite_building_id != &"":
                continue
            if not workforce.assign_group(state,id,site.worker_group_id):
                continue
            if not workforce.assign_worksite(state,id,site.id):
                continue
            selected.append(id)
            used[id] = true
        var rejections: Array[Dictionary] = []
        var source_retries: Array[Dictionary] = []
        var research_index := 0
        for id in selected:
            var actor: DiscipleState = state.disciples[id]
            actor.profession_xp[str(professions[i])] = WorkforceSystem.P3_7_XP_LEVEL_SCALE*500.0*500.0
            var result: Dictionary = {}
            if i < 2:
                result = system.perform_resource_job_step(state,actor,0.25,professions[i],1.0)
                # Retry only the exact canonical V3 rejection after proving the
                # current node cannot fund another batch. A generic rejection
                # for worker/legacy-job reasons is never treated as depletion.
                if not bool(result.get("ok",false)) and str(result.get("reason","")) == "v3_source_stock_gate_or_legacy_job":
                    var current: StringName = system.mine_selected_ore(site) if i == 0 else system.forest_selected_material(site)
                    var depleted: Dictionary = system._v3_extraction_node(site,str(current),state.tick)
                    if current == primary_source and int(depleted.get("batch_v3",0)) > 0 and int(depleted.get("stock_v3",-1)) == 0:
                        var selection: Dictionary = system.select_mine_ore(state,site.id,secondary_source) if i == 0 else system.select_forest_material(state,site.id,secondary_source)
                        var retry: Dictionary = {"id":str(id),"first_result":result,"exhausted_resource":str(current),"exhausted_node":depleted,"selected_resource":str(secondary_source),"selection":selection}
                        if bool(selection.get("ok",false)):
                            result = system.perform_resource_job_step(state,actor,0.25,professions[i],1.0)
                        retry["retry_result"] = result
                        source_retries.append(retry)
            elif i == 2:
                result = system.perform_spirit_field_step(state,actor,0.25)
            elif i == 3:
                result = system.perform_alchemy_step(state,actor,500,0.25,1.0)
            elif research_index < research_ids.size():
                result = R24EarnedGear.start_order(state,id,research_ids[research_index],"research")
                research_index += 1
            if not bool(result.get("ok",false)):
                rejections.append({"id":str(id),"result":result})
        var actual := 0
        var source_counts: Dictionary = {}
        var source_proof: Dictionary = {}
        var facility_ok := true
        if i < 2:
            for raw in system.resource_timer_jobs(site):
                if raw is Dictionary and int(raw.get("started_tick",state.tick)) <= state.tick and int(raw.get("finish_tick",0)) > state.tick and str(raw.get("blocked_reason","")).is_empty():
                    actual += 1
                    var resource: String = str(raw.get("resource_id",""))
                    source_counts[resource] = int(source_counts.get(resource,0))+1
                    var initial: Dictionary = initial_nodes.get(resource,{})
                    facility_ok = facility_ok and not initial.is_empty() and int(raw.get("v3_node_reserved",-1)) == int(initial.get("batch_v3",0))
            for resource: String in initial_nodes:
                var before: Dictionary = initial_nodes[resource]
                var after: Dictionary = system._v3_extraction_node(site,resource,state.tick)
                var admitted: int = int(source_counts.get(resource,0))
                facility_ok = facility_ok and int(after.get("stock_v3",-1)) == int(before["stock_v3"])-admitted*int(before["batch_v3"])
                source_proof[resource] = {"initial":before,"remaining":after,"admitted_jobs":admitted}
            facility_ok = facility_ok and source_counts.size() == 2 and int(source_counts.get(str(primary_source),0)) == 12 and int(source_counts.get(str(secondary_source),0)) == slots-12 and source_retries.size() == 1 and rejections.is_empty()
        elif i == 2:
            for plot in system.spirit_field_plots(state,site):
                if str(plot.get("status","")) == str(BuildingSystem.PLOT_GROWING):
                    actual += 1
            facility_ok = rejections.size() == slots-expected_active
            for denied: Dictionary in rejections:
                facility_ok = facility_ok and str(denied.get("result",{}).get("reason","")) == "no_affordable_or_needed_crop"
        elif i == 3:
            actual = system.alchemy_jobs(state,site).size()
            facility_ok = rejections.is_empty()
        else:
            actual = (site.production_state.get("jobs",[]) as Array).size()
            facility_ok = rejections.is_empty()
        var assigned: int = system.assigned_worker_ids(state,site).size()
        actual_total += actual
        assigned_total += assigned
        expected_total += expected_active
        full = full and facility_ok and actual == expected_active and assigned == slots
        reports.append({"kind":str(kinds[i]),"level":site.level,"max_level":site.max_level,"slots":slots,"assigned":assigned,"expected_active":expected_active,"actual_jobs_or_growing_plots":actual,"capacity_contract_ok":facility_ok,"rejections":rejections,"source_retries":source_retries,"source_stock_proof":source_proof})
    var errors: Array[String] = state.validate_invariants()
    errors.append_array(system.validate_invariants(state))
    errors.append_array(WarehouseSystem.new().validate_invariants(state))
    errors.append_array(EquipmentSystem.new().validate_invariants(state))
    var transaction_error: String = R24EarnedGear.validate_transaction_state(state)
    if not transaction_error.is_empty():
        errors.append(transaction_error)
    return {"ok":errors.is_empty(),"full_jobs":full and assigned_total == 92 and expected_total == 76 and actual_total == expected_total,"roster":state.disciples.size(),"population_capacity":cap,"startup_extraction_releases":startup_releases,"target_assigned":92,"actual_assigned":assigned_total,"target_jobs":expected_total,"actual_jobs_or_growing_plots":actual_total,"profession_stress_level":500,"facilities":reports,"invariant_errors":errors,"density_contract":"V3 two finite sources per extraction facility; 8 commissioned physical field plots, 24 assigned workers; no duration override or extraction calendar staging"}


# Exact native OneGame screen with actual SAFE02 crop/soil/perennial receipts.
func _v9_click_roof(roof: Button) -> void:
    var position:=roof.get_global_rect().get_center()
    var motion:=InputEventMouseMotion.new()
    motion.position=position
    motion.global_position=position
    root.push_input(motion,true)
    for down in [true,false]:
        var event:=InputEventMouseButton.new()
        event.button_index=MOUSE_BUTTON_LEFT
        event.position=position
        event.global_position=position
        event.pressed=down
        event.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
        root.push_input(event,true)
        await process_frame

# Require the drawn layer and actual viewport, not only the roof boolean.
# Never accept an indoor actor while the logical open roof is still pending.
func _v9_wait_roof_render(iso: SectIsometricWorldV1,opened: bool) -> bool:
    var expected: String="open" if opened else "closed"
    var deadline:=Time.get_ticks_msec()+5000
    while Time.get_ticks_msec()<deadline:
        await process_frame
        var pending:=bool(screen.get("field_v9_open_pending"))
        if not opened or pending:
            for key in iso.field_v9.actors:
                if bool(iso.field_v9.actors[key].get("inside",false)) and screen.get("actor_nodes").has(key):
                    return _fail("V9 indoor actor exposed before matching rendered roof: "+str(key))
        var camera_motion:=screen.get("camera_tween") as Tween
        if camera_motion!=null and camera_motion.is_running():
            continue
        if iso.field_v9.roof_open!=opened or pending or iso.field_v9_last_drawn_layer!=expected:
            continue
        await RenderingServer.frame_post_draw
        return true
    return _fail("V9 actual roof render missing: "+expected+" actual="+iso.field_v9_last_drawn_layer)

func _v9_clear_field_overlay(iso: Node) -> bool:
    var bounds: Rect2=screen.call("_field_v9_screen_bounds")
    if bounds.size==Vector2.ZERO:
        return false
    var cue:=screen.get("map_worksite_cues").get(iso.get("field_v9").field_id) as Control
    return cue==null or not cue.is_visible_in_tree() or not cue.get_global_rect().intersects(bounds)

# Follow one genuine idle disciple already proven on a CLEAR V9 path.
# Sample the live viewport, not source sheets; no forced actions or clocks.
func _living_npc_motion_evidence(out: String,state: SimulationState,id: String) -> bool:
    var before:=JSON.stringify(state.to_dict())
    var map:=screen.get("map_layer") as Control
    if map==null:
        return _fail("LIVING NPC map missing.")
    var old_zoom: float=map.scale.x
    var old_position: Vector2=map.position
    var center: Vector2=screen.call("_native_follow_center",id)
    if not center.is_finite():
        return _fail("LIVING NPC visible idle follow target missing.")
    screen.set("native_follow_id",id)
    screen.call("_apply_camera",2.4,SectMapCamera.VIEW_RECT.get_center()-center*2.4,false)
    var walk: Dictionary={}
    var idle: Dictionary={}
    var samples: Array[Dictionary]=[]
    var last_walk: Vector2=Vector2.INF
    var moving_samples:=0
    for sample in range(44):
        await create_timer(0.15).timeout
        var actor:=screen.get("actor_nodes").get(id) as ModularDiscipleActor
        if actor==null or not actor.is_visible_in_tree() or not actor.baked_visual_active() or not actor.baked_sprite.is_visible_in_tree() or absf(map.scale.x-2.4)>0.01:
            return _fail("LIVING NPC authored body/follow at 240% missing.")
        var clip:=str(actor.baked_sprite.animation)
        var frame: int=actor.baked_sprite.frame
        if clip.begins_with("walk_"):
            walk[frame]=true
            if last_walk.is_finite() and last_walk.distance_to(actor.position)>0.05:
                moving_samples+=1
            last_walk=actor.position
        elif clip.begins_with("idle_"):
            idle[frame]=true
        samples.append({"clip":clip,"frame":frame,"foot":actor.position+DiscipleActorVisualCatalog.ACTOR_FOOT_POINT})
        if not await _capture(out.path_join("npc_frame_%02d.png"%sample)):
            return false
    screen.call("_stop_native_follow")
    screen.call("_apply_camera",old_zoom,old_position,false)
    if walk.size()<2 or idle.size()<2 or moving_samples<1 or JSON.stringify(state.to_dict())!=before:
        return _fail("LIVING NPC idle/walk source frames or actual motion not proven; state must remain unchanged.")
    var receipt:=FileAccess.open(out.path_join("living_npc_motion_receipt.json"),FileAccess.WRITE)
    if receipt==null:
        return _fail("LIVING NPC receipt unavailable.")
    receipt.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"disciple":id,"zoom":2.4,"idle_frames":idle.keys(),"walk_frames":walk.keys(),"moving_samples":moving_samples,"samples":samples,"state_unchanged":true,"source_fixture":true,"scope":"actual sampled local idle route; not arbitrary unverified door route"}, "  "))
    receipt.close()
    print("LIVING NPC ACTUAL IDLE WALK 240 PASS ",id)
    return true

# Use the exact same visible controls and genuine runtime actor nodes.
# No screen magnification, synthesized body or modified Save fixture.
func _v9_closeup_evidence(iso: Node,out: String,state: SimulationState,indoor_ids: Array[String],field_jobs: Dictionary) -> bool:
    var close:=screen.find_child("NativeCloseupButton",true,false) as Button
    if close==null or not close.is_visible_in_tree() or not SectMapCamera.VIEW_RECT.encloses(close.get_global_rect()):
        return _fail("Native close-up control outside viewport.")
    var before:=JSON.stringify(state.to_dict())
    var rows: Array[Dictionary]=[]
    var expected: Array[String]=[]
    if not indoor_ids.is_empty():
        expected.append("field_interior")
    if not field_jobs.is_empty():
        expected.append("field_work")
    for kind in expected:
        await _v9_click_roof(close)
        for _frame in range(30):
            await process_frame
        if str(screen.get("native_close_kind"))!=kind:
            return _fail("Native close-up missed actual "+kind)
        var map:=screen.get("map_layer") as Control
        if map==null or absf(map.scale.x-1.20)>0.01:
            return _fail("Native close-up camera did not settle at 120%.")
        var ids: Array=screen.get("native_close_ids")
        if ids.is_empty():
            return _fail("Native close-up selected no actual actor.")
        var actors: Array[Dictionary]=[]
        for raw_id in ids:
            var id:=str(raw_id)
            var binding: Dictionary=iso.get("field_v9").actors.get(id,{})
            var actor:=screen.get("actor_nodes").get(id) as ModularDiscipleActor
            if binding.is_empty() or actor==null or not actor.is_visible_in_tree() or actor.native_far_lod:
                return _fail("Native close-up actor missing: "+id)
            var foot:=DiscipleActorVisualCatalog.ACTOR_FOOT_POINT
            var target_world:=Vector2(binding["world"])
            var cursor: Dictionary=screen.get("imperial_actor_cursor").get(id,{})
            if bool(binding.get("visual_only",false)) and str(cursor.get("route_id","")).begins_with("field_v9_idle:") and str(cursor.get("route_id",""))==str(binding.get("idle_route_id","")):
                target_world=Vector2(cursor["point"])
            var expected_foot: Vector2=map.get_global_transform()*target_world
            var actual_foot: Vector2=actor.get_global_transform()*foot
            var error:=actual_foot.distance_to(expected_foot)
            if error>0.20:
                return _fail("Native magnification displaced real actor foot: "+id+" "+str(error))
            var target_factor:=1.35 if bool(binding.get("inside",false)) else 1.65
            if absf(actor.native_display_scale-target_factor)>0.01:
                return _fail("Native close-up sprite scale mismatch: "+id)
            var hit:=actor.click_button.get_global_rect()
            if not SectMapCamera.VIEW_RECT.encloses(hit) or hit.size.y<90.0:
                return _fail("Native close-up hit area too small/offscreen: "+id)
            var hit_center: Vector2=actor.click_button.get_global_transform()*(actor.click_button.size*0.5)
            if not hit.grow(0.5).has_point(hit_center):
                return _fail("Native close-up hit transform disagrees: "+id)
            var visual:=actor.get_node_or_null("AT13WorkerVisual")
            var face_left:=bool(binding.get("field_face_left",false))
            if kind=="field_work" and not bool(binding.get("inside",false)):
                var center:=Vector2(binding["bed_center_world"])
                if visual==null or bool(visual.get("field_face_left"))!=face_left or face_left!=(center.x<target_world.x):
                    return _fail("Actual Field work body facing disagrees with source bed: "+id)
            actors.append({"id":id,"name":actor.display_name,"inside":binding["inside"],"visual_factor":actor.native_display_scale,"foot_error_px":error,"hit_height_px":hit.size.y,"baked":actor.baked_visual_active(),"at13":actor.has_node("AT13WorkerVisual"),"field_face_left":face_left})
        if not _v9_clear_field_overlay(iso):
            return _fail("Native close-up blocked by field progress overlay.")
        if not await _capture(out.path_join("00c_closeup_"+kind+".png")):
            return false
        rows.append({"kind":kind,"camera_zoom":map.scale.x,"actors":actors})
    if rows.is_empty() or JSON.stringify(state.to_dict())!=before:
        return _fail("Native close-up did not preserve canonical state.")
    var receipt:=FileAccess.open(out.path_join("field_v9_closeup_receipt.json"),FileAccess.WRITE)
    if receipt==null:
        return _fail("Close-up receipt unavailable.")
    receipt.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"source_fixture":true,"state_unchanged":true,"physical_click":true,"views":rows},"  "))
    receipt.close()
    return true

# Inspect the imported, real production renderer's selected source rectangles
# and actual frame clock for every authored clip. This is an asset/clock
# acceptance gate, not a claim that ten paid jobs are simultaneously live.
func _v9_ten_worker_body_atlases(out: String,motion_source: Script) -> bool:
    var groups: Dictionary={"v1":["sow","harvest_leaf","harvest_root","harvest_fruit"],"v2a":["harvest_grain","nursery","survey"],"v2b":["soil","qi_branch","rejuvenate"]}
    var seen: Dictionary={}
    var clips: Dictionary={}
    var clock_id:="ld05_source_clock_only"
    for raw_id in groups:
        var id:=str(raw_id)
        var keys: Array=groups[id]
        var path: String=motion_source.BODY_ROOT+str(motion_source.BODY_FILES[id])
        if FileAccess.get_sha256(path)!=str(motion_source.BODY_SHA256[id]):
            return _fail("LD05 authored atlas SHA mismatch: "+id)
        for row_index in range(keys.size()):
            var profile:=str(keys[row_index])
            var texture: Texture2D=motion_source.body_candidate_texture(profile)
            if texture==null or texture.get_size()!=Vector2(1024,256*keys.size()) or motion_source.body_source(profile)!="field_worker_candidate_"+id+":"+profile:
                return _fail("LD05 missing exact body source: "+profile)
            var image:=texture.get_image()
            if image==null or image.is_empty():
                return _fail("LD05 imported body pixels unavailable: "+profile)
            if image.is_compressed() and image.decompress()!=OK:
                return _fail("LD05 imported body pixels cannot decompress: "+profile)
            image.convert(Image.FORMAT_RGBA8)
            var durations: Array=motion_source.BODY_TIMINGS[profile]
            if durations.size()!=4:
                return _fail("LD05 body timing is not four authored cels: "+profile)
            var cycle:=0
            for value in durations:
                if int(value)<=0:
                    return _fail("LD05 nonpositive body frame duration: "+profile)
                cycle+=int(value)
            var elapsed:=0
            var hashes: Array[String]=[]
            for frame_index in range(4):
                var expected:=Rect2(Vector2(frame_index,row_index)*256.0,Vector2.ONE*256.0)
                var rect: Rect2=motion_source.body_rect(profile,frame_index)
                if rect!=expected:
                    return _fail("LD05 body source rectangle disagrees with authored atlas: "+profile)
                var cel:=image.get_region(Rect2i(rect))
                var bounds:=cel.get_used_rect()
                if bounds.size.x<=0 or bounds.size.y<=0 or bounds.position.x<=0 or bounds.position.y<=0 or bounds.end.x>=256 or bounds.end.y>=256:
                    return _fail("LD05 empty or clipped imported body cel: "+profile)
                var context:=HashingContext.new()
                if context.start(HashingContext.HASH_SHA256)!=OK or context.update(cel.get_data())!=OK:
                    return _fail("LD05 imported body hash unavailable: "+profile)
                var hash:=context.finish().hex_encode()
                if seen.has(hash):
                    return _fail("LD05 duplicated imported body cel: "+profile)
                seen[hash]=profile
                hashes.append(hash)
                var ms:=cycle+elapsed+int(float(durations[frame_index])*0.5)-posmod(clock_id.hash(),1000)
                if int(motion_source.frame_for_job(profile,clock_id,ms))!=frame_index:
                    return _fail("LD05 body clock does not visit authored frame: "+profile)
                elapsed+=int(durations[frame_index])
            clips[profile]={"atlas":id,"frames":hashes,"timings_ms":durations,"cycle_ms":cycle}
    if clips.size()!=10 or seen.size()!=40 or motion_source.BODY_ROWS.size()!=10:
        return _fail("LD05 ten-work authored frame coverage incomplete.")
    for profile in motion_source.ROWS:
        if not clips.has(str(profile)):
            return _fail("LD05 actual job profile has no authored clip: "+str(profile))
    # CI434 proved all ten actual paid profiles. Verify default and original
    # fallback using the real imported resolver, then restore review.
    var default_live: Array[String]=[]
    var rollback_live: Array[String]=[]
    OS.unset_environment("TMB_FIELD_WORKER_ART_CANDIDATE")
    for profile in motion_source.BODY_ROWS:
        if motion_source.body_candidate_texture(str(profile))!=null:
            default_live.append(str(profile))
    OS.set_environment("TMB_FIELD_WORKER_ART_CANDIDATE","0")
    for profile in motion_source.BODY_ROWS:
        if motion_source.body_candidate_texture(str(profile))!=null:
            rollback_live.append(str(profile))
    OS.set_environment("TMB_FIELD_WORKER_ART_CANDIDATE","1")
    if default_live.size()!=10 or not rollback_live.is_empty():
        return _fail("LD05 final activation or original fallback disagrees with CI434.")
    for profile in motion_source.ROWS:
        if not default_live.has(str(profile)):
            return _fail("LD05 missing default paid profile "+str(profile))
    var receipt:=FileAccess.open(out.path_join("field_ten_body_atlas_receipt.json"),FileAccess.WRITE)
    if receipt==null:
        return _fail("LD05 body atlas receipt unavailable.")
    receipt.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"clips":clips,"distinct_imported_cels":seen.size(),"default_live_profiles":default_live,"rollback_live_profiles":rollback_live,"scope":"imported source, exact frame clock and default resolver; paid runtime coverage separately reported"}, "  "))
    receipt.close()
    print("FIELD TEN BODY ATLAS CLOCK PASS profiles=",clips.size()," unique_cels=",seen.size())
    return true

# Observe every frame on the live renderer, not a manually driven atlas.
func _field_occupation_frames(out: String,node: Node,profile: String,job_id: String,is_map: bool) -> Array[int]:
    var seen: Array[int]=[]
    var deadline:=Time.get_ticks_msec()+8000
    while seen.size()<4 and Time.get_ticks_msec()<deadline:
        await process_frame
        await RenderingServer.frame_post_draw
        if not is_instance_valid(node):
            return []
        var frame_no: int=-1
        if is_map:
            if str(node.get("field_profile"))!=profile or str(node.get("field_job_id"))!=job_id:
                return []
            frame_no=int(node.get("frame"))
        else:
            var row: Dictionary=node.call("evidence")
            if not bool(row.get("worker",false)) or str(row.get("work_profile",""))!=profile or str(row.get("work_job_id",""))!=job_id or not str(row.get("body_source","")).begins_with("field_worker_candidate_"):
                return []
            frame_no=int(row.get("work_frame",-1))
        if frame_no<0 or frame_no>3:
            return []
        if frame_no in seen:
            continue
        var raster:=root.get_texture().get_image()
        if raster==null or raster.is_empty() or raster.get_size()!=Vector2i(1280,720):
            return []
        var prefix: String="map" if is_map else "overview"
        if raster.save_png(out.path_join(prefix+"_frame_%02d.png"%frame_no))!=OK:
            return []
        seen.append(frame_no)
    return seen

func _capture_field_occupation(out: String,state: SimulationState,profile: String) -> bool:
    var field:=BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    if field==null or not BuildingSystem.new()._v3_active(state):
        return _fail("Occupation fixture missing canonical field.")
    for timer_name in ["runtime_poll_timer","autosave_timer"]:
        var timer:=screen.get(timer_name) as Timer
        if timer!=null:
            timer.stop()
    var before:=JSON.stringify(state.to_dict())
    var jobs: Dictionary=preload("res://src/presentation/p3/at13_job_binding.gd").build_index(state)
    var matches: Dictionary={}
    for id in jobs:
        var job: Dictionary=jobs[id]
        if str(job.get("building_id",""))==str(field.id) and str(job.get("profession",""))=="herbalism" and str(job.get("field_work_profile",""))==profile:
            matches[str(id)]=job
    if matches.size()!=1:
        return _fail("LD05 expected exactly one real paid occupation "+profile+" got "+str(matches))
    var actor_id: String=str(matches.keys()[0])
    var job_id: String=str(matches[actor_id].get("job_id",""))
    if job_id.is_empty():
        return _fail("LD05 missing paid job identity "+profile)
    var iso=screen.get("iso_world")
    if iso==null or not bool(iso.imperial_native_active) or not iso.field_v9.active or iso.field_v9.field_id!=str(field.id) or iso.field_v9.exact_plots(field).size()!=8:
        return _fail("LD05 exact V9 native geometry absent.")
    var focus_ok:=false
    for entry in iso.imperial_native_rows:
        if str(entry.get("building_id",""))==str(field.id):
            screen.call("_focus_world_point",entry["world"],2.0)
            focus_ok=true
            break
    if not focus_ok:
        return _fail("LD05 exact field focus absent.")
    screen.call("_art05_collapse_dock")
    for i in range(24):
        await process_frame
    # CI433 blocker: nursery/survey are canonical indoor paid jobs.
    # Open the existing roof physically; never relabel or move a worker.
    var binding: Dictionary=iso.field_v9.actors.get(actor_id,{})
    var indoor:=bool(binding.get("inside",false))
    if indoor!=(profile in ["nursery","survey"]):
        return _fail("LD05 actual station type disagrees with occupation "+profile)
    var roof:=screen.find_child("FieldV9RoofToggle",true,false) as Button
    var indoor_ids: Array[String]=[]
    var outdoor_jobs: Dictionary=matches
    if indoor:
        if roof==null or not roof.is_visible_in_tree() or not SectMapCamera.VIEW_RECT.encloses(roof.get_global_rect()) or iso.field_v9.roof_open or screen.get("actor_nodes").has(actor_id):
            return _fail("LD05 indoor paid job must be occluded with the roof closed "+profile)
        await _v9_click_roof(roof)
        if not await _v9_wait_roof_render(iso,true):
            return false
        if not iso.field_v9.roof_open:
            return _fail("LD05 physical roof control did not reveal indoor occupation "+profile)
        indoor_ids.append(actor_id)
        outdoor_jobs={}
    if not await _v9_closeup_evidence(iso,out,state,indoor_ids,outdoor_jobs):
        return false
    if actor_id not in screen.get("native_close_ids"):
        return _fail("LD05 close-up missed the exact admitted worker "+profile)
    var actual: Dictionary=screen.get("at13_active_jobs")
    var positions: Dictionary=screen.get("imperial_actor_valid")
    if str(binding.get("job_id",""))!=job_id or str(binding.get("work_profile",""))!=profile or str(actual.get(actor_id,{}).get("job_id",""))!=job_id or not bool(positions.get(actor_id,false)):
        return _fail("LD05 paid native actor not bound "+profile)
    var actor:=screen.get("actor_nodes").get(actor_id) as ModularDiscipleActor
    if actor==null or not actor.is_visible_in_tree() or actor.native_far_lod:
        return _fail("LD05 close-up actor absent "+profile)
    var visual:=actor.get_node_or_null("AT13WorkerVisual") as Node2D
    var motion=preload("res://src/presentation/uiux/field_work_motion.gd")
    if visual==null or not visual.is_visible_in_tree() or str(visual.get("field_job_id"))!=job_id or not motion.body_source(profile).begins_with("field_worker_candidate_"):
        return _fail("LD05 actual renderer missing candidate "+profile)
    var map_frames: Array[int]=await _field_occupation_frames(out,visual,profile,job_id,true)
    if map_frames.size()!=4:
        return _fail("LD05 native map did not render all four frames "+profile+" "+str(map_frames))
    if indoor:
        await _v9_click_roof(roof)
        if not await _v9_wait_roof_render(iso,false):
            return false
        if iso.field_v9.roof_open or screen.get("actor_nodes").has(actor_id) or JSON.stringify(state.to_dict())!=before:
            return _fail("LD05 closing roof did not occlude paid indoor worker or changed state "+profile)
    screen.call("_open_player_building",SectMapPresentation.DEST_SPIRIT_FIELD)
    for i in range(3):
        await process_frame
    var panel:=screen.find_child("BuildingOperationPanel",true,false) as Control
    if panel==null or not panel.is_visible_in_tree():
        return _fail("LD05 real Field management missing "+profile)
    var dashboard:=panel.get_node_or_null("FacilityDashboard") as ScrollContainer
    if dashboard==null or not dashboard.is_visible_in_tree():
        return _fail("LD05 visible Field overview missing.")
    var grid:=dashboard.find_child("Facility04Plots",true,false) as GridContainer
    if grid==null or not grid.is_visible_in_tree() or grid.get_child_count()!=8:
        return _fail("LD05 actual eight-plot overview missing.")
    var living: Control=null
    var art_rows: Array=[]
    for tile in grid.get_children():
        var art:=tile.find_child("FieldLivingPlotArt",true,false) as Control
        if art==null or not art.is_visible_in_tree():
            return _fail("LD05 visible plot art absent.")
        var row: Dictionary=art.call("evidence")
        art_rows.append(row)
        if bool(row.get("worker",false)) and str(row.get("work_job_id",""))==job_id and str(row.get("work_profile",""))==profile:
            living=art
    if living==null:
        return _fail("LD05 real overview lost the paid job "+profile)
    if not await _capture(out.path_join("01_field_overview.png")):
        return false
    var overview_frames: Array[int]=await _field_occupation_frames(out,living,profile,job_id,false)
    if overview_frames.size()!=4 or JSON.stringify(state.to_dict())!=before:
        return _fail("LD05 overview did not visit all four frames or presentation changed state "+profile+" "+str(overview_frames))
    var receipt:=FileAccess.open(out.path_join("field_paid_occupation_receipt.json"),FileAccess.WRITE)
    if receipt==null:
        return _fail("LD05 occupation receipt unavailable.")
    receipt.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"snapshot_sha":FileAccess.get_sha256(OS.get_environment("TMB_FIELD_VISUAL_SOURCE")),"profile":profile,"actor_id":actor_id,"job_id":job_id,"body_source":motion.body_source(profile),"indoor_station":str(binding.get("station","")) if indoor else "","roof_occlusion_verified":indoor,"map_frames":map_frames,"overview_frames":overview_frames,"overview":art_rows,"map_plants":iso.field_v9.plants,"state_unchanged":true,"source_fixture":true,"earned_progression":false,"scope":"real paid admission in controlled fixture; not earned level journey"}, "  "))
    receipt.close()
    print("FIELD PAID OCCUPATION PASS ",profile," job=",job_id," map=",map_frames," overview=",overview_frames)
    return true

# KK07: one exact existing paid job, same Save and native MAP01/PA01.

# Exact admitted SAFE02 snapshots; no new economy path or seeded output.
func _capture_forge_living(out: String,state: SimulationState,tag: String) -> bool:
    const ROOM=preload("res://src/presentation/uiux/forge_living_room_v1.gd")
    const BIND=preload("res://src/presentation/p3/at13_job_binding.gd")
    for timer_name in ["runtime_poll_timer","autosave_timer"]:
        var timer: Timer=screen.get(timer_name) as Timer
        if timer!=null:
            timer.stop()
    var before: String=JSON.stringify(state.to_dict())
    var site: BuildingState=BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site==null or site.status!=BuildingSystem.STATUS_ACTIVE:
        return _fail("Forge actual active site missing.")
    var rows: Array[Dictionary]=ROOM.rows_for(state,site)
    var expected: String=str({"material":"v3_refine_material","research":"research","learn":"learn","craft":"craft"}.get(tag,""))
    var order: Dictionary={}
    var crafted_id: String=""
    if tag=="completed":
        if not rows.is_empty():
            return _fail("Forge completed fixture still has open orders.")
        for item_id in state.sect.equipment_items:
            var item: Dictionary=state.sect.equipment_items[item_id]
            if str(item.get("recipe_id",""))=="design.gear.r01.weapon" and int(item.get("r24_grade",0))==1 and R24EarnedGear.valid_item(item):
                var receipt_id: String=str(item_id).trim_prefix("r24_item:")
                if int(state.sect.economy_a_receipts.get("wage:"+receipt_id,{}).get("labor_base",0))==180:
                    crafted_id=str(item_id)
                    break
        if crafted_id.is_empty():
            return _fail("Forge actual earned Q1 sword and wage missing.")
    else:
        for row in rows:
            if str(row["kind"])==expected and bool(row["active"]):
                order=row
                break
        if order.is_empty():
            return _fail("Forge expected actual admitted order missing "+tag)
    screen.call("_open_player_building",SectMapPresentation.DEST_FORGE)
    for i in range(8):
        await process_frame
    var entry: Button=screen.find_child("ForgeRoomEntry",true,false) as Button
    if entry==null or not entry.is_visible_in_tree() or entry.disabled:
        return _fail("Forge actual player room entry missing.")
    if not await _capture(out.path_join("00_forge_management.png")):
        return false
    await _v9_click_roof(entry)
    for i in range(6):
        await process_frame
    var room: Control=screen.find_child("ForgeLivingRoom",true,false) as Control
    if room==null or not room.is_visible_in_tree():
        return _fail("Forge actual room not visible.")
    var evidence: Dictionary=room.call("evidence")
    if Array(evidence["rows"]).size()!=rows.size():
        return _fail("Forge rendered order count differs from canonical data.")
    var physical_required: bool=OS.get_environment("TMB_FORGE_PHYSICAL")=="1"
    if physical_required and not bool(evidence.get("physical_interior",false)):
        return _fail("Forge B2 real source room missing.")
    var map_proven: bool=false
    var start_frame: int=int(evidence["preview_frame"])
    if tag=="completed":
        if not await _capture(out.path_join("01_completed.png")):
            return false
    else:
        var worker_id: String=str(order["worker_id"])
        var job_id: String=str(order["job_id"])
        var rendered: Dictionary={}
        for row: Dictionary in evidence["rows"]:
            if str(row["job_id"])==job_id:
                rendered=row
                break
        var study: bool=str(order["activity"])=="study"
        if rendered.is_empty() or not bool(rendered.get("active",false)) or str(rendered.get("kind",""))!=expected or (study and int(evidence["animated_count"])!=0) or (not study and int(evidence["animated_count"])<=0):
            return _fail("Forge incorrect active order/preview motion.")
        for i in range(1,7):
            await create_timer(0.19).timeout
            if not await _capture(out.path_join("frame_%02d.png"%i)):
                return false
        var sampled: Dictionary=room.call("evidence")
        if not study and int(sampled["preview_frame"])==start_frame:
            await create_timer(0.17).timeout
            sampled=room.call("evidence")
            if int(sampled["preview_frame"])==start_frame:
                return _fail("Forge actual occupation preview did not advance.")
        var binding: Dictionary=BIND.build_index(state).get(worker_id,{})
        var world: SectIsometricWorldV1=screen.get("iso_world")
        var target: Dictionary=world.imperial_living_bindings.get(worker_id,{})
        if not bool(binding.get("forge_live_job",false)) or str(binding.get("job_id",""))!=job_id or str(target.get("job_id",""))!=job_id or str(target.get("building_id",""))!=str(site.id):
            return _fail("Forge actual native worker/source binding missing.")
        if physical_required and (not bool(target.get("forge_b2",false)) or int(evidence.get("physical_actor_count",0))<1):
            return _fail("Forge B2 actual physical station/room actor missing.")
        var map_button: Button=room.find_child("ForgeMap_"+worker_id,true,false) as Button
        if map_button==null or map_button.disabled:
            return _fail("Forge actual native map entry unavailable.")
        await _v9_click_roof(map_button)
        for i in range(18):
            await process_frame
        var actor: ModularDiscipleActor=screen.get("actor_nodes").get(worker_id) as ModularDiscipleActor
        var visual: Node=actor.get_node_or_null("AT13WorkerVisual") if actor!=null else null
        if actor==null or not actor.is_visible_in_tree() or visual==null or str(visual.get("mode"))!=("idle" if study else "work"):
            return _fail("Forge actual native occupation visual missing or wrong activity.")
        if not await _capture(out.path_join("07_native_worker_240.png")):
            return false
        map_proven=true
    if JSON.stringify(state.to_dict())!=before:
        return _fail("Forge read-only inspector mutated canonical state.")
    var proof: FileAccess=FileAccess.open(out.path_join("forge_living_receipt.json"),FileAccess.WRITE)
    if proof==null:
        return _fail("Forge receipt missing.")
    proof.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"tag":tag,"site":str(site.id),"order":order,"rendered_rows":evidence["rows"],"native_worker_proven":map_proven,"earned_q1_item":crafted_id,"read_only":true,"physical_interior":bool(evidence.get("physical_interior",false)),"limits":"exact isolated admitted transaction snapshot; physical source if staged"}, "  "))
    proof.close()
    print("FORGE B1 ACTUAL JOB VIEW PASS ",tag)
    if physical_required and tag=="material":
        return await _capture_forge_b2_cycle(out,state,site,order)
    return true


# Reuse the real admitted SAFE02 material order, then run the original
# process_site/start_order chain. Only the disposable clock is advanced.
# Movement must be actual existing Godot tween samples on the B2 pair routes.
func _forge_b2_job(site: BuildingState,id: String) -> Dictionary:
    for raw in site.production_state.get("jobs",[]):
        if raw is Dictionary and str(raw.get("job_id",""))==id:
            return raw
    return {}

func _forge_b2_walk(out: String,worker_id: String,expected_station: String,tag: String) -> Dictionary:
    var world: SectIsometricWorldV1=screen.get("iso_world")
    var target: Dictionary=world.imperial_living_bindings.get(worker_id,{})
    if str(target.get("station",""))!=expected_station:
        _fail("Forge B2 expected station "+expected_station)
        return {}
    var samples: Array=[]
    var started: int=Time.get_ticks_msec()
    var last_count: int=-1
    var frame: int=0
    while Time.get_ticks_msec()-started<9000:
        await process_frame
        var cursor: Dictionary=screen.get("imperial_actor_cursor").get(worker_id,{})
        var actor: ModularDiscipleActor=screen.get("actor_nodes").get(worker_id) as ModularDiscipleActor
        if actor==null or not actor.is_visible_in_tree():
            _fail("Forge B2 actual worker left visible route.")
            return {}
        if str(cursor.get("phase",""))=="forge_station" and str(cursor.get("route_id","")).begins_with("forge_b2:"):
            var count: int=int(cursor.get("samples",0))
            if count!=last_count:
                samples.append(Vector2(cursor["point"]))
                last_count=count
            var finished: bool=not screen.get("actor_position_tweens").has(actor.get_instance_id())
            if frame<4 and (frame==0 or count>=frame*8 or finished):
                frame+=1
                if not await _capture(out.path_join(tag+"_%02d.png"%frame)):
                    return {}
            if finished and samples.size()>=2 and absf(float(cursor["distance"])-float(cursor["target_distance"]))<=.05 and (actor.position+DiscipleActorVisualCatalog.ACTOR_FOOT_POINT).distance_to(Vector2(target["world"]))<.1:
                return {"route_id":cursor["route_id"],"samples":samples.size(),"tween_samples":count,"distance":absf(float(cursor["target_distance"])-float(cursor["from_distance"])),"station":expected_station}
    _fail("Forge B2 no actual verified station-transition arrival "+tag)
    return {}

# The admission API, not the visual station count, owns the paid slots.
# In the disposable fixture an in-flight worker can be the overflow member
# of an over-assigned crew after live startup. Release an idle slot only by
# the existing workforce API, never by increasing capacity or clearing a job.
func _forge_b2_admit_fixture_worker(state: SimulationState,site: BuildingState,worker_id: StringName) -> Dictionary:
    var buildings:=BuildingSystem.new()
    var assigned: Array[StringName]=buildings.assigned_worker_ids(state,site)
    var before: Array[StringName]=buildings.active_worker_ids(state,site)
    var released: Array[String]=[]
    if not assigned.has(worker_id):
        return {"ok":false,"reason":"worker_not_assigned","assigned":assigned,"active":before}
    if not before.has(worker_id):
        var workforce:=WorkforceSystem.new()
        for i in range(before.size()-1,-1,-1):
            var candidate_id: StringName=before[i]
            var candidate: DiscipleState=state.disciples.get(candidate_id)
            if candidate==null or not candidate.direct_command.is_empty() or not R24EarnedGear._available(state,candidate):
                continue
            if workforce.assign_group(state,candidate_id,&""):
                released.append(str(candidate_id))
            if buildings.active_worker_ids(state,site).has(worker_id):
                break
    var after: Array[StringName]=buildings.active_worker_ids(state,site)
    var worker: DiscipleState=state.disciples.get(worker_id)
    var result: Dictionary={"ok":after.has(worker_id) and R24EarnedGear._available(state,worker),"assigned_before":assigned,"active_before":before,"active_after":after,"released_idle":released,"slots":buildings.worker_slots(site),"available":R24EarnedGear._available(state,worker),"group":str(worker.work_group_id) if worker!=null else ""}
    print("FORGE B2 ACTUAL CREW ADMISSION ",JSON.stringify(result))
    return result

# Wait for the actual static map pass and the camera tween, not merely the
# logical roof flag. A stale closed-roof SubViewport is not visual acceptance.
func _forge_b2_roof_capture(out: String,world: SectIsometricWorldV1,opened: bool) -> bool:
    var expected: String="open" if opened else "closed"
    var deadline: int=Time.get_ticks_msec()+4000
    while Time.get_ticks_msec()<deadline:
        await process_frame
        var camera_motion: Tween=screen.get("camera_tween") as Tween
        if camera_motion!=null and camera_motion.is_running():
            continue
        if world.imperial_space.forge_b2.roof_open==opened and world.forge_b2_last_drawn_layer==expected:
            await RenderingServer.frame_post_draw
            return await _capture(out.path_join("roof_"+expected+".png"))
    return _fail("Forge B2 actual roof draw missing: "+expected+" actual="+world.forge_b2_last_drawn_layer)

# New art acceptance only: capture actual live profile at 240%, after arrival.
# No extra transaction, synthetic worker or repeat of the physical route gate.
func _forge_premium_capture(out: String,worker_id: String,station: String,profile: String,tag: String="") -> Dictionary:
    screen.call("_forge_focus_worker",worker_id)
    var deadline: int=Time.get_ticks_msec()+5000
    var visual: Node=null
    while Time.get_ticks_msec()<deadline:
        await process_frame
        var camera_motion: Tween=screen.get("camera_tween") as Tween
        var actor: ModularDiscipleActor=screen.get("actor_nodes").get(worker_id) as ModularDiscipleActor
        visual=actor.get_node_or_null("AT13WorkerVisual") if actor!=null else null
        if visual!=null and str(visual.get("forge_profile"))==profile and str(visual.get("forge_station"))==station and float(screen.get("map_zoom"))>=2.39 and (camera_motion==null or not camera_motion.is_running()):
            break
        visual=null
    if visual==null:
        _fail("Forge premium actual live 240% profile missing "+station)
        return {}
    var frames: Array[int]=[]
    var started: int=Time.get_ticks_msec()
    for i in range(1,7):
        await create_timer(.18).timeout
        var f: int=int(visual.get("frame"))
        if not frames.has(f):
            frames.append(f)
        if not await _capture(out.path_join("art_"+(profile if tag.is_empty() else tag)+"_%02d.png"%i)):
            return {}
    if frames.size()<2:
        _fail("Forge premium stationary animation did not advance "+station)
        return {}
    return {"profile":profile,"station":station,"zoom":float(screen.get("map_zoom")),"distinct_animation_frames":frames.size(),"capture_elapsed_ms":Time.get_ticks_msec()-started,"contact_delta":str(visual.get("forge_contact_delta")),"tag":profile if tag.is_empty() else tag}

func _capture_forge_b2_cycle(out: String,state: SimulationState,site: BuildingState,order: Dictionary) -> bool:
    var world: SectIsometricWorldV1=screen.get("iso_world")
    if not world.imperial_space.forge_b2.active:
        return _fail("Forge B2 source not active.")
    var worker_id: String=str(order["worker_id"])
    var worker_key: StringName=StringName(worker_id)
    var first_id: String=str(order["job_id"])
    var first: Dictionary=_forge_b2_job(site,first_id)
    var source_station: Dictionary=world.imperial_living_bindings.get(worker_id,{})
    if first.is_empty() or source_station.get("station")!="F01":
        return _fail("Forge B2 real material order not at hearth.")
    var roof: Button=screen.find_child("ForgeB2RoofToggle",true,false) as Button
    if roof==null or not roof.is_visible_in_tree():
        return _fail("Forge B2 roof control missing.")
    await _v9_click_roof(roof)
    if not await _forge_b2_roof_capture(out,world,false):
        return false
    await _v9_click_roof(roof)
    if not await _forge_b2_roof_capture(out,world,true):
        return false
    screen.call("_forge_focus_worker",worker_id)
    for i in range(8):
        await process_frame
    var premium_proof: Array[Dictionary]=[]
    if world.imperial_space.forge_b2.premium_art:
        var material_art: Dictionary=await _forge_premium_capture(out,worker_id,"F01","material")
        if material_art.is_empty():
            return false
        premium_proof.append(material_art)
    var wh:=WarehouseSystem.new()
    var material_before: int=wh.v3_quantity(state,&"refined:thanh_thiet")
    screen.call("_seed_map_worksite_receipts")
    state.tick=int(first["finish_tick"])
    R24EarnedGear.process_site(state,site)
    if wh.v3_quantity(state,&"refined:thanh_thiet")!=material_before+100 or not state.sect.economy_a_receipts.has("wage:"+first_id):
        return _fail("Forge B2 material receipt mismatch.")
    var pu_state_before: String=JSON.stringify(state.to_dict())
    var pu_events: Dictionary=screen.call("_map_worksite_deliveries")
    var pu_event: Dictionary=pu_events.get(str(site.id),{})
    if int(pu_event.get("amount",0))!=100 or str(pu_event.get("job_id",""))!=first_id or str(pu_event.get("resource_id",""))!="refined:thanh_thiet":
        return _fail("PU real forge receipt missing: "+JSON.stringify(pu_event))
    var pu_replay: Dictionary=screen.call("_map_worksite_deliveries")
    if not pu_replay.is_empty() or JSON.stringify(state.to_dict())!=pu_state_before:
        return _fail("PU receipt replay or presentation mutation.")
    # Management changes the camera selection and actor culling. Keep the
    # original contiguous station sequence; capture a real final receipt
    # after the route/occupation checks without weakening either gate.
    var crew_admission: Dictionary=_forge_b2_admit_fixture_worker(state,site,worker_key)
    if not bool(crew_admission.get("ok",false)):
        return _fail("Forge B2 canonical crew admission: "+JSON.stringify(crew_admission))
    var template: String="design.gear.r01.weapon"
    var research: Dictionary=R24EarnedGear.start_order(state,worker_key,template,"research")
    if not bool(research.get("ok",false)):
        return _fail("Forge B2 canonical research admission "+str(research))
    screen.call("_sync_actor_positions")
    var to_study: Dictionary=await _forge_b2_walk(out,worker_id,"F04","walk_study")
    if to_study.is_empty():
        return false
    if world.imperial_space.forge_b2.premium_art:
        var study_art: Dictionary=await _forge_premium_capture(out,worker_id,"F04","study")
        if study_art.is_empty():
            return false
        premium_proof.append(study_art)
    state.tick=int(research["finish_tick"])
    R24EarnedGear.process_site(state,site)
    var learn: Dictionary=R24EarnedGear.start_order(state,worker_key,template,"learn")
    if not bool(learn.get("ok",false)):
        return _fail("Forge B2 canonical learn admission "+str(learn))
    state.tick=int(learn["finish_tick"])
    R24EarnedGear.process_site(state,site)
    var ore: int=wh.v3_quantity(state,&"thanh_thiet")
    var wood: int=wh.v3_quantity(state,&"linh_moc")
    var craft: Dictionary=R24EarnedGear.start_order(state,worker_key,template,"craft")
    if not bool(craft.get("ok",false)) or wh.v3_quantity(state,&"thanh_thiet")!=ore-300 or wh.v3_quantity(state,&"linh_moc")!=wood-100:
        return _fail("Forge B2 canonical craft admission "+str(craft))
    screen.call("_sync_actor_positions")
    var to_anvil: Dictionary=await _forge_b2_walk(out,worker_id,"F02","walk_anvil")
    if to_anvil.is_empty():
        return false
    if world.imperial_space.forge_b2.premium_art:
        var craft_art: Dictionary=await _forge_premium_capture(out,worker_id,"F02","craft")
        if craft_art.is_empty():
            return false
        premium_proof.append(craft_art)
    screen.call("_seed_map_worksite_receipts")
    state.tick=int(craft["finish_tick"])
    R24EarnedGear.process_site(state,site)
    var job_id: String=str(craft["job_id"])
    var item_id: String="r24_item:"+job_id
    var item: Dictionary=state.sect.equipment_items.get(item_id,{})
    if item.is_empty() or not R24EarnedGear.valid_item(item) or int(item.get("r24_grade",0))!=1 or int(state.sect.economy_a_receipts.get("wage:"+job_id,{}).get("labor_base",0))!=180:
        return _fail("Forge B2 actual Q1 output and labor receipt missing.")
    var settled: String=JSON.stringify(state.to_dict())
    R24EarnedGear.process_site(state,site)
    if JSON.stringify(state.to_dict())!=settled:
        return _fail("Forge B2 duplicate settlement mutated state.")
    var final_state: String=JSON.stringify(state.to_dict())
    var craft_events: Dictionary=screen.call("_map_worksite_deliveries")
    var final_receipt: Dictionary=craft_events.get(str(site.id),{})
    var craft_replay: Dictionary=screen.call("_map_worksite_deliveries")
    if str(final_receipt.get("job_id",""))!=job_id or int(final_receipt.get("amount",0))!=1 or not craft_replay.is_empty() or JSON.stringify(state.to_dict())!=final_state:
        return _fail("PU actual craft receipt/replay mismatch.")
    # Original B2 earned chain is already verified above. The two remaining
    # station captures extend ONLY this disposable visual fixture. Any needed
    # material shortfall is explicitly recorded; not earned-progression proof.
    var extra_visual: Dictionary={}
    if world.imperial_space.forge_b2.premium_art and OS.get_environment("TMB_FORGE_PREMIUM_ALL")=="1":
        extra_visual=await _forge_premium_extra_stations(out,state,site,worker_id,template,item_id)
        if extra_visual.is_empty():
            return false
        premium_proof.append_array(extra_visual["motions"])
        final_receipt=extra_visual["pu_receipt"]
    screen.call("_sync_actor_positions")
    screen.call("_open_player_building",SectMapPresentation.DEST_FORGE)
    for i in range(4):
        await process_frame
    var pu_feedback: Control=screen.find_child("ProductionReceiptFeedback",true,false) as Control
    if pu_feedback==null or not pu_feedback.is_visible_in_tree():
        return _fail("PU actual management receipt missing after station cycle.")
    if not await _capture(out.path_join("pu_forge_receipt.png")):
        return false
    if not await _capture(out.path_join("completed_management.png")):
        return false
    var proof: FileAccess=FileAccess.open(out.path_join("forge_b2_cycle_receipt.json"),FileAccess.WRITE)
    if proof==null:
        return _fail("Forge B2 cycle receipt missing.")
    proof.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"source_receipt_sha":world.imperial_space.forge_b2.receipt_sha,"worker":worker_id,"material_job":first_id,"material_output_v3":100,"research_job":research["job_id"],"learn_job":learn["job_id"],"craft_job":job_id,"item_id":item_id,"quality":1,"labor_base":180,"station_walks":[to_study,to_anvil],"premium_art_motion":premium_proof,"extra_station_visual_fixture":extra_visual,"crew_admission":crew_admission,"pu_material_receipt":pu_event,"pu_final_receipt":final_receipt,"roof_closed_open":true,"exact_once":true,"clock":"isolated actual admitted orders, explicitly advanced to finish ticks; no continuous player-clock claim"},"  "))
    proof.close()
    print("FORGE B2 REAL STATION CYCLE PASS")
    return true

# Visual-only supplemental paid-order coverage; never touch a player's Save.
func _forge_premium_extra_stations(out: String,state: SimulationState,site: BuildingState,worker_id: String,template: String,item_id: String) -> Dictionary:
    var wh:=WarehouseSystem.new()
    var worker_key:=StringName(worker_id)
    var funding: Dictionary={}
    var motions: Array[Dictionary]=[]
    var v3_shortfall: Dictionary={}
    for raw_id in {"thanh_thiet":200,"linh_moc":100}:
        var required: int=200 if str(raw_id)=="thanh_thiet" else 100
        var missing: int=maxi(0,required-wh.v3_available_quantity(state,StringName(raw_id)))
        if missing>0:
            v3_shortfall[str(raw_id)]=missing
    if not v3_shortfall.is_empty() and not wh.add_v3_requirements(state,v3_shortfall):
        _fail("Forge F05 isolated visual fixture funding refused.")
        return {}
    funding["tool_v3_shortfall"]=v3_shortfall
    var tool_id: String="tool:herbalism:r1"
    var before_tool: int=wh.quantity(state,StringName(tool_id))
    var ore: int=wh.v3_quantity(state,&"thanh_thiet")
    var wood: int=wh.v3_quantity(state,&"linh_moc")
    var tool: Dictionary=R24EarnedGear.start_order(state,worker_key,tool_id,"v3_field_tool")
    if not bool(tool.get("ok",false)) or wh.v3_quantity(state,&"thanh_thiet")!=ore-200 or wh.v3_quantity(state,&"linh_moc")!=wood-100:
        _fail("Forge F05 actual tool admission "+JSON.stringify(tool))
        return {}
    screen.call("_sync_actor_positions")
    var tool_art: Dictionary=await _forge_premium_capture(out,worker_id,"F05","craft","tool")
    if tool_art.is_empty():
        return {}
    motions.append(tool_art)
    state.tick=int(tool["finish_tick"])
    R24EarnedGear.process_site(state,site)
    if wh.quantity(state,StringName(tool_id))!=before_tool+1 or not state.sect.economy_a_receipts.has("wage:"+str(tool["job_id"])):
        _fail("Forge F05 actual output receipt missing.")
        return {}
    # Enhancement is a real admitted order on the previously crafted Q1
    # sword. Seed only quote shortfalls in this disposable visual extension.
    var item: Dictionary=state.sect.equipment_items.get(item_id,{})
    var quote: Dictionary=R24EarnedGear.enhancement_quote(template,int(item.get("r24_grade",0)),int(item.get("r24_enhancement",0)),1,false,int(R24EarnedGear.enhancement_progress(item)["xp"]),R24EarnedGear.current_quality(item))
    if not bool(quote.get("ok",false)):
        _fail("Forge F03 enhancement quote missing.")
        return {}
    var enhance_shortfall: Dictionary={}
    var bom: Dictionary=quote["bom"]
    for raw_id in bom:
        var resource_id:=StringName(raw_id)
        var missing: int=maxi(0,int(bom[raw_id])-wh.available_quantity(state,resource_id))
        if missing>0:
            if not wh.add(state,resource_id,missing):
                _fail("Forge F03 isolated visual funding refused "+str(resource_id))
                return {}
            enhance_shortfall[str(raw_id)]=missing
    funding["enhancement_warehouse_shortfall"]=enhance_shortfall
    var enhancement: Dictionary=R24EarnedGear.start_order(state,worker_key,template,"enhance",item_id)
    if not bool(enhancement.get("ok",false)) or not R24EarnedGear.item_reserved(state,item_id):
        _fail("Forge F03 actual enhancement admission "+JSON.stringify(enhancement))
        return {}
    screen.call("_sync_actor_positions")
    var finish_art: Dictionary=await _forge_premium_capture(out,worker_id,"F03","enhance","enhance")
    if finish_art.is_empty():
        return {}
    motions.append(finish_art)
    screen.call("_seed_map_worksite_receipts")
    state.tick=int(enhancement["finish_tick"])
    R24EarnedGear.process_site(state,site)
    if not state.sect.economy_a_receipts.has("wage:"+str(enhancement["job_id"])) or R24EarnedGear.item_reserved(state,item_id):
        _fail("Forge F03 actual enhancement settlement missing.")
        return {}
    var before_feedback: String=JSON.stringify(state.to_dict())
    var events: Dictionary=screen.call("_map_worksite_deliveries")
    var pu_receipt: Dictionary=events.get(str(site.id),{})
    var receipt_replay: Dictionary=screen.call("_map_worksite_deliveries")
    if str(pu_receipt.get("job_id",""))!=str(enhancement["job_id"]) or int(pu_receipt.get("amount",-1))!=0 or not receipt_replay.is_empty() or JSON.stringify(state.to_dict())!=before_feedback:
        _fail("PU final enhancement service receipt/replay mismatch.")
        return {}
    return {"pu_receipt":pu_receipt,"motions":motions,"tool_job":tool["job_id"],"enhancement_job":enhancement["job_id"],"seeded_shortfall":funding,"scope":"isolated visual-only extension, real admission and settlement; not earned progression"}

func _capture_mining_living(out: String,state: SimulationState,source: String) -> bool:
    for timer_name in ["runtime_poll_timer","autosave_timer"]:
        var timer:=screen.get(timer_name) as Timer
        if timer!=null:
            timer.stop()
    var before:=JSON.stringify(state.to_dict())
    var mine:=BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_MINE)
    if mine==null:
        return _fail("KK actual primary mine missing.")
    var jobs: Dictionary=preload("res://src/presentation/p3/at13_job_binding.gd").build_index(state)
    var worker_id: String=""
    for id in jobs:
        if bool(jobs[id].get("mine_paid_job",false)) and str(jobs[id].get("building_id",""))==str(mine.id):
            worker_id=str(id)
            break
    if worker_id.is_empty():
        return _fail("KK paid mining job missing.")
    var job: Dictionary=jobs[worker_id]
    var job_id:=str(job["job_id"])
    screen.call("_open_player_building",SectMapPresentation.DEST_MINE)
    for i in range(8):
        await process_frame
    var entry:=screen.find_child("MiningRoomEntry",true,false) as Button
    if entry==null or not entry.is_visible_in_tree() or entry.disabled:
        return _fail("KK player entry missing.")
    if not await _capture(out.path_join("00_mine_overview.png")):
        return false
    await _v9_click_roof(entry)
    for i in range(6):
        await process_frame
    var room:=screen.find_child("MiningLivingRoom",true,false) as Control
    if room==null or not room.is_visible_in_tree():
        return _fail("KK room not visible after real input.")
    var canvas:=room.find_child("MiningRoomCanvas",true,false) as Control
    if canvas==null:
        return _fail("KK actual room canvas absent.")
    var evidence: Dictionary=canvas.call("evidence")
    if str(evidence.get("site_id",""))!=str(mine.id) or str(evidence.get("rows",{}).get(worker_id,{}).get("job_id",""))!=job_id or str(evidence.get("rows",{}).get(worker_id,{}).get("resource_id",""))!=str(job["resource_id"]):
        return _fail("KK room does not bind exact paid worker/ore.")
    var require_r61:=OS.get_environment("TMB_MINING_R61_RUNTIME")=="1"
    if require_r61 and (not bool(evidence.get("physical_room",false)) or worker_id not in evidence.get("physical_bound_ids",[])):
        return _fail("CI450 actual paid worker not bound to physical room.")
    if require_r61:
        var motion=preload("res://src/presentation/uiux/mining_work_motion.gd")
        var worker_art=preload("res://src/presentation/p3/at13_worker_visual.gd")
        var atlas: Texture2D=worker_art.texture_for("01_khai_khoang","work")
        if atlas==null:
            return _fail("KK original work atlas missing.")
        var original_bytes: PackedByteArray=atlas.get_image().get_data()
        for ore in motion.ORE_PALETTE:
            var variant: Texture2D=motion.ore_work_texture(atlas,ore)
            if variant==null or variant==atlas or variant.get_size()!=atlas.get_size() or motion.ore_work_texture(atlas,ore)!=variant:
                return _fail("KK ore-specific sprite cache invalid "+str(ore))
        if atlas.get_image().get_data()!=original_bytes or motion.ore_work_texture(atlas,"huyen_thiet")!=atlas:
            return _fail("KK original sprite atlas changed.")
        var contact_art=preload("res://src/presentation/uiux/mining_contact_art.gd")
        var physical_body: Texture2D=contact_art.body_texture(atlas)
        if physical_body==null or physical_body==atlas or physical_body.get_size()!=atlas.get_size() or atlas.get_image().get_data()!=original_bytes:
            return _fail("KK physical sprite separation changed original or failed.")
        var physical_proof: Dictionary=contact_art.evidence()
        if int(physical_proof.get("contact_count",0))!=10 or int(physical_proof.get("masked_pixels",0))<1000 or not bool(physical_proof.get("head_ready",false)):
            return _fail("KK physical contact source or tool art missing.")
        # The character's protected central/left region and foot pivot are
        # untouched. Masks only affect the explicitly separated prop area.
        var before_img:=atlas.get_image()
        var after_img:=physical_body.get_image()
        if before_img.is_compressed() and before_img.decompress()!=OK:
            return _fail("KK original atlas cannot be decoded.")
        before_img.convert(Image.FORMAT_RGBA8)
        after_img.convert(Image.FORMAT_RGBA8)
        for cel in range(8):
            var start:=Vector2i((cel%4)*256,floori(float(cel)/4.0)*256)
            if before_img.get_region(Rect2i(start,Vector2i(142,256))).get_data()!=after_img.get_region(Rect2i(start,Vector2i(142,256))).get_data():
                return _fail("KK protected character pixels changed.")
        var bindings: Dictionary=canvas.get("physical_bindings")
        var bound: Dictionary=bindings.get(worker_id,{})
        if not bound.has("contact_world") or not bound.has("contact_mesh") or not bound.has("contact_xyz"):
            return _fail("KK room lacks exact source contact.")
        var delta:=Vector2(bound["contact_world"])-Vector2(bound["world"])
        var pose: Dictionary=contact_art.tool_pose(5,Vector2.ZERO,64.0,delta,str(bound["facing"])=="left")
        if Vector2(pose.get("tip",Vector2.ZERO)).distance_to(delta)>0.01:
            return _fail("KK strike tip misses registered contact.")
        var blade_offset: Vector2=Vector2(contact_art.HEAD_TIP)-Vector2(contact_art.HEAD_SOCKET)
        var head_tip: Vector2=Vector2(pose["head_socket"])+blade_offset.rotated(float(pose["angle"]))*float(pose["head_scale"])
        if head_tip.distance_to(delta)>0.01:
            return _fail("KK assembled head tip misses contact.")
        var worker_card:=room.find_child("MiningRoomWorker_"+worker_id,true,false) as Button
        if worker_card==null:
            return _fail("KK worker card missing.")
        var bars:=worker_card.find_children("*","ProgressBar",true,false)
        if bars.size()!=1 or not worker_card.get_global_rect().encloses((bars[0] as ProgressBar).get_global_rect()):
            return _fail("KK progress bar exceeds worker card.")
    if not await _capture(out.path_join("01_mine_room.png")):
        return false
    var zoom:=room.find_child("MiningRoomZoom",true,false) as Button
    if zoom==null or zoom.disabled:
        return _fail("KK zoom control missing.")
    await _v9_click_roof(zoom)
    for i in range(4):
        await process_frame
    if not is_equal_approx(float(canvas.call("evidence")["zoom"]),2.4):
        return _fail("KK room zoom did not reach 240%.")
    var seen_room: Array[int]=[]
    var deadline:=Time.get_ticks_msec()+12000
    while seen_room.size()<8 and Time.get_ticks_msec()<deadline:
        await process_frame
        await RenderingServer.frame_post_draw
        var proof: Dictionary=canvas.call("evidence")
        var frame_no:=int(proof.get("frames",{}).get(worker_id,-1))
        if frame_no<0 or frame_no>7 or frame_no in seen_room:
            continue
        var room_image:=root.get_texture().get_image()
        if require_r61:
            var area: Rect2=canvas.call("_room_rect")
            var screen_pt:=Vector2i(canvas.get_global_transform_with_canvas()*Vector2(canvas.size.x-12.0,area.end.y+12.0))
            if not Rect2i(Vector2i.ZERO,room_image.get_size()).has_point(screen_pt):
                return _fail("KK room caption sample outside capture.")
            var sampled:=room_image.get_pixelv(screen_pt)
            var expected:=Color("0c2827")
            if absf(sampled.r-expected.r)>0.025 or absf(sampled.g-expected.g)>0.025 or absf(sampled.b-expected.b)>0.025:
                return _fail("KK zoom art leaks into caption band.")
        if room_image.save_png(out.path_join("room_frame_%02d.png"%frame_no))!=OK:
            return _fail("KK room frame save failed.")
        seen_room.append(frame_no)
    if seen_room.size()!=8:
        return _fail("KK all eight live room cels not observed "+str(seen_room))
    var map_button:=room.find_child("MiningRoomMap",true,false) as Button
    if map_button==null or map_button.disabled:
        return _fail("KK primary paid job has no certified map binding.")
    await _v9_click_roof(map_button)
    await create_timer(0.45).timeout
    for i in range(12):
        await process_frame
    var map_layer:=screen.get("map_layer") as Control
    var actor:=screen.get("actor_nodes").get(worker_id) as ModularDiscipleActor
    if map_layer==null or absf(map_layer.scale.x-2.4)>0.01 or actor==null or not actor.is_visible_in_tree() or not bool(screen.get("imperial_actor_valid").get(worker_id,false)):
        return _fail("KK actual MAP01 worker/240% unavailable.")
    var mine_binding: Dictionary={}
    if require_r61:
        var world=screen.get("iso_world")
        if world==null or not world.imperial_space.mining_r61_active or world.imperial_space.living_slots.get("mining",[]).size()!=10:
            return _fail("CI450 mine art/routes not active.")
        mine_binding=world.imperial_living_bindings.get(worker_id,{})
        if not bool(mine_binding.get("mining_r61",false)) or str(mine_binding.get("ore_appearance",""))!=str(job["resource_id"]) or str(mine_binding.get("job_id",""))!=job_id:
            return _fail("CI450 exact paid worker/ore station binding missing.")
        var station_route: Dictionary=world.imperial_space.native_motion_routes.get("mining:%d"%int(mine_binding.get("source_slot",-1)),{})
        if station_route.is_empty() or (station_route.get("path",PackedVector2Array()) as PackedVector2Array).size()<2000:
            return _fail("CI450 exact route not consumed by station.")
        if not await _capture(out.path_join("02_connected_mine_240.png")):
            return false
    var visual:=actor.get_node_or_null("AT13WorkerVisual")
    if visual==null or str(visual.get("mine_job_id"))!=job_id:
        return _fail("KK native actor lost exact paid animation identity.")
    if require_r61 and str(visual.get("mine_r61_ore"))!=str(job["resource_id"]):
        return _fail("KK MAP01 sprite ore mismatch.")
    if require_r61:
        var target:=Vector2(mine_binding.get("contact_world",Vector2.ZERO))-Vector2(mine_binding["world"])
        if not bool(visual.get("mine_physical_active")) or Vector2(visual.get("mine_contact_delta")).distance_to(target)>0.01:
            return _fail("KK MAP01 physical contact binding mismatch.")
    var seen_map: Array[int]=[]
    deadline=Time.get_ticks_msec()+12000
    while seen_map.size()<8 and Time.get_ticks_msec()<deadline:
        await process_frame
        await RenderingServer.frame_post_draw
        var frame_no:=int(visual.get("frame"))
        if frame_no<0 or frame_no>7 or frame_no in seen_map:
            continue
        if root.get_texture().get_image().save_png(out.path_join("map_frame_%02d.png"%frame_no))!=OK:
            return _fail("KK map frame save failed.")
        seen_map.append(frame_no)
    if seen_map.size()!=8 or JSON.stringify(state.to_dict())!=before:
        return _fail("KK all eight native cels or unchanged state failed.")
    var receipt:=FileAccess.open(out.path_join("mining_living_receipt.json"),FileAccess.WRITE)
    if receipt==null:
        return _fail("KK receipt missing.")
    receipt.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"source_save_sha":FileAccess.get_sha256(source),"site":str(mine.id),"worker":worker_id,"job_id":job_id,"ore":job["resource_id"],"room_frames":seen_room,"map_frames":seen_map,"room_zoom":2.4,"map_zoom":map_layer.scale.x,"state_unchanged":true,"room_source":"CI450 registered high-density interior" if require_r61 else "PA01 illustrative floor stations","physical_map":"CI450 primary mine exact sampled route" if require_r61 else "existing certified R1 source slot","mining_r61":require_r61,"station":mine_binding.get("station",""),"station_ore":mine_binding.get("ore_appearance",""),"paid_timer_delivery":"existing V3 exact-once warehouse settlement; certified paid-lot haul presentation separately tested","ore_palette_cache_checked":require_r61,"room_crop_checked":require_r61,"worker_progress_bounds_checked":require_r61,"physical_contact_bound":require_r61,"contact_xyz":mine_binding.get("contact_xyz",[]),"contact_mesh":mine_binding.get("contact_mesh",""),"contact_triangle":mine_binding.get("contact_triangle",-1),"strike_frame":5,"contact_scope":"projected source triangle; presentation only; visual hand/rock contact acceptance separate"}, "  "))
    receipt.close()
    print("KK LIVING MINING PAID MAP AND ROOM PASS ",worker_id," ",job_id)
    if require_r61:
        return await _capture_paid_mine_haul(out,state,mine,worker_id,job_id)
    return true

# Isolated Godot fixture: move the clock to the last 26 seconds of the
# already admitted real lot. No new source, worker, cargo or award is created.
func _capture_paid_mine_haul(out: String,state: SimulationState,mine: BuildingState,worker_id: String,job_id: String) -> bool:
    var buildings:=BuildingSystem.new()
    var warehouse:=WarehouseSystem.new()
    var job:=buildings.active_resource_timer_for_worker(state,StringName(worker_id))
    var ore:=StringName(job.get("resource_id",""))
    var reserved:=int(job.get("v3_node_reserved",0))
    if str(job.get("job_id",""))!=job_id or reserved<=0 or reserved!=int(job.get("v3_output_units",0)):
        return _fail("KK haul exact original reserved V3 lot missing.")
    var initial_stock:=warehouse.v3_quantity(state,ore)
    var finish:=int(job["finish_tick"])
    state.tick=finish-1
    state.runtime_unconsumed_wall_seconds=34.0
    var before_haul:=JSON.stringify(state.to_dict())
    screen.set("native_follow_id",worker_id)
    screen.call("_sync_actor_positions")
    var paid_row: Dictionary=screen.get("at13_active_jobs").get(worker_id,{})
    var motion: Dictionary=screen.get("imperial_actor_motion").get(worker_id,{})
    if str(paid_row.get("job_id",""))!=job_id or not bool(paid_row.get("cargo",false)) or str(paid_row.get("mode",""))!="carry" or str(motion.get("phase",""))!="haul_back" or not str(motion.get("route_id","")).begins_with("mining:"):
        return _fail("KK paid haul actual cargo/route binding missing.")
    var deadline:=Time.get_ticks_msec()+29000
    var samples: Array[float]=[]
    var target:=float(motion["distance"])
    while Time.get_ticks_msec()<deadline:
        await process_frame
        var cursor: Dictionary=screen.get("imperial_actor_cursor").get(worker_id,{})
        if str(cursor.get("route_id",""))!=str(motion["route_id"]) or cursor.get("phase","")!="haul_back":
            continue
        var distance:=float(cursor.get("distance",0.0))
        if samples.is_empty() or (samples.size()<5 and distance>samples.back()+target*0.18):
            var carrying_actor: ModularDiscipleActor=screen.get("actor_nodes").get(worker_id) as ModularDiscipleActor
            var carrying_visual: Node=carrying_actor.get_node_or_null("AT13WorkerVisual") if carrying_actor!=null else null
            if carrying_actor==null or not carrying_actor.is_visible_in_tree() or carrying_visual==null or not bool(carrying_visual.get("show_cargo")):
                return _fail("KK actual moving haul cargo visual missing.")
            samples.append(distance)
            if not await _capture(out.path_join("haul_%02d.png"%samples.size())):
                return false
        if absf(distance-target)<0.05:
            break
    var end_cursor: Dictionary=screen.get("imperial_actor_cursor").get(worker_id,{})
    if samples.size()<2 or absf(float(end_cursor.get("distance",-1.0))-target)>0.05 or JSON.stringify(state.to_dict())!=before_haul or warehouse.v3_quantity(state,ore)!=initial_stock or state.sect.economy_a_receipts.has("wage:"+job_id):
        return _fail("KK haul did not traverse route unchanged before settlement.")
    var arrived: ModularDiscipleActor=screen.get("actor_nodes").get(worker_id) as ModularDiscipleActor
    if arrived==null or not arrived.is_visible_in_tree() or (arrived.position+DiscipleActorVisualCatalog.ACTOR_FOOT_POINT).distance_to(Vector2(end_cursor["point"]))>0.1:
        return _fail("KK actual visible warehouse arrival missing.")
    var cargo_visual: Node=arrived.get_node_or_null("AT13WorkerVisual")
    if cargo_visual==null or not bool(cargo_visual.get("show_cargo")):
        return _fail("KK warehouse arrival cargo visual missing.")
    if not await _capture(out.path_join("haul_%02d.png"%(samples.size()+1))):
        return false
    state.tick=finish
    state.runtime_unconsumed_wall_seconds=0.0
    buildings._process_resource_timers(state,mine)
    var receipt: Dictionary=state.sect.economy_a_receipts.get("wage:"+job_id,{})
    if int(receipt.get("delivery",{}).get("outputs_v3",{}).get(str(ore),0))!=reserved or warehouse.v3_quantity(state,ore)!=initial_stock+reserved:
        return _fail("KK haul original exact warehouse delivery failed.")
    buildings._process_resource_timers(state,mine)
    if warehouse.v3_quantity(state,ore)!=initial_stock+reserved:
        return _fail("KK haul warehouse delivery duplicated.")
    # Admit the next lot through the real profession owner, not a visual job.
    var worker: DiscipleState=state.disciples.get(StringName(worker_id))
    if worker==null:
        return _fail("KK actual worker missing after warehouse delivery.")
    var admitted: Dictionary=WorkforceSystem.new().perform_work(state,worker,WorkforceSystem.PROF_MINING)
    var next_job: Dictionary=buildings.active_resource_timer_for_worker(state,worker.id)
    var next_id: String=str(next_job.get("job_id",""))
    if not bool(admitted.get("ok",false)) or not bool(admitted.get("started",false)) or next_id.is_empty() or next_id==job_id or str(next_job.get("resource_id",""))!=str(ore) or int(next_job.get("v3_node_reserved",0))<=0 or warehouse.v3_quantity(state,ore)!=initial_stock+reserved:
        return _fail("KK next real paid mining lot not admitted: "+str(admitted))
    var before_return: String=JSON.stringify(state.to_dict())
    screen.call("_sync_actor_positions")
    var returning: Dictionary=screen.get("imperial_actor_motion").get(worker_id,{})
    var returning_row: Dictionary=screen.get("at13_active_jobs").get(worker_id,{})
    if str(returning_row.get("job_id",""))!=next_id or str(returning.get("route_id",""))!=str(motion["route_id"]) or str(returning.get("phase",""))!="travel_out" or absf(float(returning.get("distance",-1.0)))>0.05 or bool(returning_row.get("cargo",false)):
        return _fail("KK next paid lot missing certified empty return route.")
    var return_samples: Array[float]=[]
    var return_deadline: int=Time.get_ticks_msec()+maxi(30000,ceili(target/125.0*1000.0)+5000)
    while Time.get_ticks_msec()<return_deadline:
        await process_frame
        var cursor: Dictionary=screen.get("imperial_actor_cursor").get(worker_id,{})
        if str(cursor.get("route_id",""))!=str(motion["route_id"]) or str(cursor.get("phase",""))!="travel_out":
            continue
        var distance: float=float(cursor.get("distance",-1.0))
        if distance<0.0:
            continue
        if return_samples.is_empty() or (return_samples.size()<5 and distance<return_samples.back()-target*0.18):
            var walking: ModularDiscipleActor=screen.get("actor_nodes").get(worker_id) as ModularDiscipleActor
            var walk_visual: Node=walking.get_node_or_null("AT13WorkerVisual") if walking!=null else null
            if walking==null or not walking.is_visible_in_tree() or walk_visual==null or bool(walk_visual.get("show_cargo")):
                return _fail("KK empty return actor/cargo state incorrect.")
            return_samples.append(distance)
            if not await _capture(out.path_join("return_%02d.png"%return_samples.size())):
                return false
        if absf(distance)<0.05:
            break
    await process_frame
    await process_frame
    var return_cursor: Dictionary=screen.get("imperial_actor_cursor").get(worker_id,{})
    var returned: ModularDiscipleActor=screen.get("actor_nodes").get(worker_id) as ModularDiscipleActor
    var work_visual: Node=returned.get_node_or_null("AT13WorkerVisual") if returned!=null else null
    if return_samples.size()<2 or str(return_cursor.get("phase",""))!="travel_out" or absf(float(return_cursor.get("distance",-1.0)))>0.05 or returned==null or not returned.is_visible_in_tree() or (returned.position+DiscipleActorVisualCatalog.ACTOR_FOOT_POINT).distance_to(Vector2(return_cursor["point"]))>0.1 or work_visual==null or str(work_visual.get("mode"))!="work" or bool(work_visual.get("show_cargo")) or JSON.stringify(state.to_dict())!=before_return or warehouse.v3_quantity(state,ore)!=initial_stock+reserved or state.sect.economy_a_receipts.has("wage:"+next_id):
        return _fail("KK actual empty return/resumed next lot not verified.")
    if not await _capture(out.path_join("return_%02d.png"%(return_samples.size()+1))):
        return false
    var proof:=FileAccess.open(out.path_join("mining_paid_haul_receipt.json"),FileAccess.WRITE)
    if proof==null:
        return _fail("KK haul receipt missing.")
    proof.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"job_id":job_id,"worker":worker_id,"ore":str(ore),"reserved_v3":reserved,"route_id":motion["route_id"],"samples":samples,"arrival_distance":target,"stock_before":initial_stock,"stock_after":initial_stock+reserved,"replay_unchanged":true,"next_job_id":next_id,"return_samples":return_samples,"return_arrival_distance":float(return_cursor["distance"]),"next_lot_resumed_work":true,"return_state_unchanged":true,"clock":"isolated fixture tick step; original timer owns settlement"}, "  "))
    proof.close()
    print("KK PAID HAUL ROUTE AND EXACT WAREHOUSE DELIVERY PASS ",job_id)
    return true

func _capture_field_v3(out: String,state: SimulationState) -> bool:
    var field := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    if field == null or not BuildingSystem.new()._v3_active(state):
        return _fail("V3 Field snapshot not active in native scene.")
    # CI372: BuildingState restores only its defined metrics, so the
    # transient v3_units_produced counter is not the persisted authority.
    # Require actual paid, same-site V3 output receipts after cold reload.
    var delivered_units:=0
    for raw in state.sect.economy_a_receipts.values():
        if not raw is Dictionary or str(raw.get("kind",""))!="wage":
            continue
        var delivery: Dictionary=raw.get("delivery",{})
        if str(delivery.get("profession",""))!="herbalism" or str(delivery.get("site_id",""))!=str(field.id) or int(delivery.get("unit_schema",0))!=3:
            continue
        for amount in delivery.get("outputs_v3",{}).values():
            delivered_units+=maxi(0,int(amount))
    if delivered_units<=0:
        return _fail("V3 native source has no persisted same-site harvest receipt.")
    # Production UI must display precisely the same persisted output after
    # the existing cold-load path; the check is against independent receipts.
    if int(screen.call("_field_v3_delivered_units",field))!=delivered_units:
        return _fail("V3 Field UI delivery counter differs from persisted receipts.")
    var worksite_view: Dictionary=screen.call("_map_worksite_snapshot",field)
    if int(worksite_view.get("received",-1))!=delivered_units:
        return _fail("V3 MAP01 worksite delivery counter differs from persisted receipts.")
    # Isolated phase-mapping cases only: no fabricated production or fixtures.
    var phase_art=preload("res://src/presentation/uiux/field_v9_painterly.gd")
    var phase_progress=preload("res://src/presentation/uiux/field_living_plot_art_v1.gd")
    var interval: Dictionary={"status":"growing","r9_phase":"v3_special_grow","crop_id":"thanh_linh_qua","v3_special":{"count":1,"remaining":8}}
    var repeat_stage: String="regrow" if phase_art.botanical_candidate_enabled() else "mature"
    if phase_art.stage_for(interval,0.0)!=repeat_stage:
        return _fail("V3 perennial lost its mature living silhouette during repeat interval.")
    if phase_art.botanical_candidate_enabled():
        var first: Dictionary=interval.duplicate(true)
        first["v3_special"]["count"]=0
        if phase_art.stage_for(first,0.95)!="leaf":
            return _fail("Immature fruit tree displayed ripe fruit before the ready phase.")
        first["r9_phase"]="v3_special_ready"
        if phase_art.stage_for(first,1.0)!="mature":
            return _fail("Ready fruit tree did not display ripe stage.")
        first["r9_phase"]="v3_special_spent"
        if phase_art.stage_for(first,1.0)!="spent":
            return _fail("Spent fruit tree did not display its spent stage.")
    interval["v3_special"]={"count":0,"remaining":8}
    if phase_art.stage_for(interval,0.0)!="sprout":
        return _fail("V3 first maturity must keep early growth stage.")
    interval["r9_phase"]="v3_special_work"
    interval["v3_special"]={"action":"rejuvenate"}
    interval["started_tick"]=10
    interval["finish_tick"]=14
    if phase_art.stage_for(interval,0.0)!="spent" or not is_equal_approx(phase_progress.progress_fraction(interval,12),0.5):
        return _fail("V3 paid rejuvenation must display spent plant and actual work progress.")
    interval["r9_phase"]="v3_special_spent"
    if phase_progress.progress_fraction(interval,14)!=0.0:
        return _fail("V3 spent plant must not show ongoing growth progress.")
    for timer_name in ["runtime_poll_timer","autosave_timer"]:
        var timer := screen.get(timer_name) as Timer
        if timer != null:
            timer.stop()
    # Framebuffer of the existing native MAP01, not a generated field mockup.
    var live_index := preload("res://src/presentation/p3/at13_job_binding.gd").build_index(state)
    var field_jobs: Dictionary = {}
    for id in live_index:
        var entry: Dictionary = live_index[id]
        if str(entry.get("building_id","")) == str(field.id) and str(entry.get("profession","")) == "herbalism":
            field_jobs[id] = entry
    var iso = screen.get("iso_world")
    if iso == null or not bool(iso.imperial_native_active):
        return _fail("Field visual evidence requires exact native R1; fallback forbidden.")
    var focused := false
    for entry in iso.imperial_native_rows:
        if str(entry.get("building_id","")) == str(field.id):
            screen.call("_focus_world_point",entry["world"],2.0)
            focused = true
            break
    if not focused:
        return _fail("Exact native Field instance was not found.")
    screen.call("_art05_collapse_dock")
    for _frame in range(24):
        await process_frame
    if not await _capture(out.path_join("00_field_native_map.png")):
        return false
    if OS.get_environment("TMB_FIELD_V9_RUNTIME")=="1":
        if not iso.field_v9.active or iso.field_v9.field_id!=str(field.id) or iso.field_v9.exact_plots(field).size()!=8:
            return _fail("V9 runtime did not activate the exact primary eight-plot Field.")
        var roof:=screen.find_child("FieldV9RoofToggle",true,false) as Button
        if roof==null or not roof.is_visible_in_tree() or not SectMapCamera.VIEW_RECT.encloses(roof.get_global_rect()):
            return _fail("V9 real roof control is outside the interactive viewport.")
        if not _v9_clear_field_overlay(iso):
            return _fail("V9 progress overlay covers the garden.")
        var before:=JSON.stringify(state.to_dict())
        var actor_ids: Array=iso.field_v9.actors.keys()
        for id in field_jobs:
            if not actor_ids.has(id) or str(iso.field_v9.actors[id].get("job_id",""))!=str(field_jobs[id]["job_id"]) or str(iso.field_v9.actors[id].get("work_profile",""))!=str(field_jobs[id].get("field_work_profile","")):
                return _fail("V9 lost actual primary work binding: "+str(id))
        for id in actor_ids:
            if bool(iso.field_v9.actors[id].get("inside",false)) and screen.get("actor_nodes").has(id):
                return _fail("V9 indoor actor visible through closed roof: "+str(id))
        await _v9_click_roof(roof)
        if not await _v9_wait_roof_render(iso,true):
            return false
        if not iso.field_v9.roof_open:
            return _fail("V9 roof button did not open.")
        if not _v9_clear_field_overlay(iso):
            return _fail("V9 progress overlay covers the open interior.")
        var indoor_ids: Array[String]=[]
        for raw_id in actor_ids:
            var id:=str(raw_id)
            var binding: Dictionary=iso.field_v9.actors[id]
            if not bool(binding.get("inside",false)):
                continue
            var actual:=screen.get("actor_nodes").get(id) as Control
            if actual==null or not actual.is_visible_in_tree() or not SectMapCamera.VIEW_RECT.intersects(actual.get_global_rect()):
                return _fail("V9 indoor bound disciple not visible after opening: "+id)
            indoor_ids.append(id)
        if OS.get_environment("TMB_FIELD_VISUAL_SOURCE").ends_with("r1.json") and indoor_ids.is_empty():
            return _fail("V9 idle interior fixture has no visible genuine disciple.")
        if not await _capture(out.path_join("00a_v9_open.png")):
            return false
        if OS.get_environment("TMB_FIELD_VISUAL_SOURCE").ends_with("r1.json"):
            if iso.field_v9.idle_walks.size()!=10:
                return _fail("Exact V9 static idle route proof absent.")
            # Observe an actual authored-body idle walk on the live map. No
            # fixture injection, artificial delta, forced job or Save write.
            var arrived: Dictionary={}
            for attempt in range(20):
                await create_timer(0.20).timeout
                for id in indoor_ids:
                    var cursor: Dictionary=screen.get("imperial_actor_cursor").get(id,{})
                    if str(cursor.get("phase",""))!="field_v9_idle" or int(cursor.get("samples",0))<2 or absf(float(cursor.get("distance",0))-float(cursor.get("target_distance",-1)))>0.05 or absf(float(cursor.get("from_distance",0))-float(cursor.get("target_distance",0)))<1.0:
                        continue
                    var actor:=screen.get("actor_nodes").get(id) as ModularDiscipleActor
                    if actor!=null and actor.baked_visual_active() and (actor.position+DiscipleActorVisualCatalog.ACTOR_FOOT_POINT).distance_to(Vector2(cursor["point"]))<0.1:
                        arrived[id]=cursor.duplicate()
                if not arrived.is_empty():
                    break
            if arrived.is_empty() or JSON.stringify(state.to_dict())!=before:
                return _fail("V9 source-clear idle walk did not arrive or changed state.")
            var walk_receipt:=FileAccess.open(out.path_join("field_v9_idle_walk_receipt.json"),FileAccess.WRITE)
            if walk_receipt==null:
                return _fail("V9 idle walk receipt unavailable.")
            walk_receipt.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"route_count":iso.field_v9.idle_walks.size(),"arrivals":arrived,"state_unchanged":true,"body":"existing authored AS-CHAR","scope":"local idle only"}, "  "))
            walk_receipt.close()
            print("FIELD V9 EXACT IDLE WALK ARRIVAL PASS ",JSON.stringify(arrived))
            if OS.get_environment("TMB_LIVING_NPC")=="1" and not await _living_npc_motion_evidence(out,state,str(arrived.keys()[0])):
                return false
        for sample in range(6):
            await create_timer(0.15).timeout
            if not await _capture(out.path_join("v9_open_frame_%02d.png"%sample)):
                return false
        if not await _v9_closeup_evidence(iso,out,state,indoor_ids,field_jobs):
            return false
        await _v9_click_roof(roof)
        if not await _v9_wait_roof_render(iso,false):
            return false
        for id in indoor_ids:
            if screen.get("actor_nodes").has(id):
                return _fail("V9 indoor actor was not hidden on closing: "+id)
        if iso.field_v9.roof_open or JSON.stringify(state.to_dict())!=before:
            return _fail("V9 roof toggle modified canonical state or failed to close.")
        if not await _capture(out.path_join("00b_v9_closed.png")):
            return false
        var evidence:=FileAccess.open(out.path_join("field_v9_runtime_receipt.json"),FileAccess.WRITE)
        if evidence==null:
            return _fail("V9 runtime receipt unavailable.")
        evidence.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"field":str(field.id),"plots":8,"anchor_count":iso.field_v9.layout["interior"]["anchors"].size(),"roof_toggle_save_unchanged":true,"actual_open_and_closed_draw_verified":true,"pending_open_actor_hidden":true,"physical_viewport_click":true,"indoor_visible_then_hidden":indoor_ids,"unobscured_field":true,"actors":iso.field_v9.actors,"source_fixture":true,"route_hold":"only exact GLB static-clear idle subset candidate; paid/other paths HOLD"},"  "))
        evidence.close()
    var actual_bindings: Dictionary = screen.get("at13_active_jobs")
    for id in field_jobs:
        if not actual_bindings.has(id) or str(actual_bindings[id].get("job_id","")) != str(field_jobs[id]["job_id"]):
            return _fail("Actual Field map did not retain admitted worker binding: "+str(id))
    if OS.get_environment("TMB_FIELD_VISUAL_SOURCE").ends_with("perennial.json") and field_jobs.is_empty():
        return _fail("Perennial active paid job did not bind a map worker.")
    # Report candidate vs genuinely positioned native workers separately.
    var physically_bound := 0
    var positions: Dictionary = screen.get("imperial_actor_valid")
    for id in field_jobs:
        if bool(positions.get(id,false)):
            physically_bound += 1
    print("V3 FIELD NATIVE WORK BINDINGS ",JSON.stringify({"jobs":field_jobs,"physically_bound":physically_bound,"holds":iso.imperial_space.living_holds}))
    screen.call("_open_player_building",SectMapPresentation.DEST_SPIRIT_FIELD)
    for _i in range(3):
        await process_frame
    var panel := screen.find_child("BuildingOperationPanel",true,false) as Control
    if panel == null or not panel.is_visible_in_tree() or panel.size.distance_to(Vector2(1280,720)) > 2.0:
        return _fail("Actual Field full-screen management missing.")
    # The panel also contains duplicate plot grids on the inactive status
    # and action tabs. Those nodes intentionally do not animate when hidden.
    # Inspect the actual visible Overview, never the first global name match.
    var dashboard:=panel.get_node_or_null("FacilityDashboard") as ScrollContainer
    if dashboard==null or not dashboard.is_visible_in_tree():
        return _fail("Actual Field Overview dashboard missing or hidden.")
    var qi := dashboard.find_child("V3FieldQiReadout",true,false) as Label
    var plots := dashboard.find_child("Facility04Plots",true,false) as GridContainer
    if qi == null or not qi.is_visible_in_tree() or plots == null or not plots.is_visible_in_tree() or plots.get_child_count() != BuildingSystem.new().spirit_field_plots(state,field).size():
        return _fail("Visible Field dashboard did not bind actual Qi and all plots.")
    var art_rows: Array = []
    for panel_row in plots.get_children():
        var art_node := panel_row.find_child("FieldLivingPlotArt",true,false) as Control
        if art_node == null or not art_node.is_visible_in_tree():
            return _fail("Missing visible living plot illustration.")
        art_rows.append(art_node.call("evidence"))
    var nonempty_art := 0
    var worker_art := 0
    for row in art_rows:
        if str(row.get("stage","")) != "empty":
            nonempty_art += 1
        if bool(row.get("worker",false)):
            worker_art += 1
    if nonempty_art == 0 or worker_art == 0:
        return _fail("Living plot art did not bind the actual active source state.")
    if OS.get_environment("TMB_FIELD_V9_RUNTIME")=="1":
        var motion_source=preload("res://src/presentation/uiux/field_work_motion.gd")
        var prop_atlas: Texture2D=motion_source.props_texture()
        if prop_atlas==null or prop_atlas.get_size()!=Vector2(512,640):
            return _fail("Field work-prop atlas missing or wrong imported size.")
        if motion_source.body_candidate_enabled():
            if not _v9_ten_worker_body_atlases(out,motion_source):
                return false
            var candidate_jobs:=0
            for row in art_rows:
                if bool(row.get("worker",false)):
                    var profile:=str(row.get("work_profile",""))
                    if profile not in motion_source.ROWS or str(row.get("body_source",""))!=motion_source.body_source(profile) or not str(row.get("body_source","")).begins_with("field_worker_candidate_"):
                        return _fail("LD05 candidate body not bound to actual worker.")
                    candidate_jobs+=1
            if candidate_jobs==0:
                return _fail("LD05 native review did not include an actual supported paid operation.")
        var paint=preload("res://src/presentation/uiux/field_v9_painterly.gd")
        var botanical_default: Array[String]=[]
        if paint.botanical_candidate_enabled():
            if FileAccess.get_sha256(paint.BOTANICAL_ATLAS)!=paint.BOTANICAL_SHA256:
                return _fail("LD06 review atlas does not match the authored source receipt.")
            for key in paint.BOTANICAL_REGIONS:
                var botanical: Texture2D=paint.botanical_texture(str(key))
                var dims: Array=paint.BOTANICAL_REGIONS[key]
                if not botanical is AtlasTexture or botanical.get_size()!=Vector2(float(dims[2]),float(dims[3])):
                    return _fail("LD06 atlas region absent: "+str(key))
            if paint.stage_source("thanh_linh_qua","regrow")!="growth_v3:tree_regrow":
                return _fail("Fruit interval must show the authored fruit-free tree.")
            OS.unset_environment("TMB_FIELD_BOTANICAL_ART_CANDIDATE")
            for key in paint.BOTANICAL_REGIONS:
                if paint.botanical_texture(str(key))!=null:
                    botanical_default.append(str(key))
            var default_ok: bool=botanical_default.size()==16 and paint.botanical_candidate_enabled() and paint.stage_source("linh_coc","seed")=="growth_v3:seed" and paint.stage_source("ngoc_linh_thao","nursery")=="growth_v3:nursery" and paint.stage_source("thanh_linh_thao","sprout")=="growth_v3:lily_sprout" and paint.stage_source("linh_coc","mature")=="growth_v3:grain_mature" and paint.stage_source("thanh_linh_qua","mature")=="growth_v3:tree_fruit" and paint.stage_source("thanh_linh_qua","regrow")=="growth_v3:tree_regrow" and paint.stage_source("thanh_linh_qua","spent")=="growth_v3:tree_spent"
            var default_interval: Dictionary={"status":"growing","r9_phase":"v3_special_grow","crop_id":"thanh_linh_qua","v3_special":{"count":1,"remaining":8}}
            default_ok=default_ok and paint.stage_for(default_interval,0.95)=="regrow"
            default_interval["v3_special"]["count"]=0
            default_ok=default_ok and paint.stage_for(default_interval,0.95)=="leaf"
            OS.set_environment("TMB_FIELD_BOTANICAL_ART_CANDIDATE","0")
            var rollback_ok: bool=not paint.botanical_candidate_enabled() and paint.stage_source("thanh_linh_qua","mature")=="v9:amber_tree"
            for key in paint.BOTANICAL_REGIONS:
                if paint.botanical_texture(str(key))!=null:
                    rollback_ok=false
            OS.set_environment("TMB_FIELD_BOTANICAL_ART_CANDIDATE","1")
            if not default_ok or not rollback_ok:
                return _fail("LD06 default botanical selection or original fallback disagrees with CI434 evidence.")
            print("FIELD BOTANICAL FINAL DEFAULT PASS ",botanical_default)
        var all_ids: Array=SpiritCropRegistry.new().all_crop_ids()
        all_ids.append_array(ResourceRegistry.V3_SPECIAL_HERBS.keys())
        var verified: Dictionary={}
        var growth_verified: Dictionary={}
        for raw_id in all_ids:
            var crop:=str(raw_id)
            var source: String=paint.source_label(crop)
            if paint.texture_for(crop)==null or paint.icon_for(crop)==null:
                return _fail("Painterly crop art absent: "+crop)
            if crop in paint.GRAINS:
                if not source.begins_with("grain_svg:"):
                    return _fail("Grain morphology replaced by wrong species: "+crop)
            elif not source.begins_with("v9:"):
                return _fail("V9 crop silently fell back: "+crop)
            verified[crop]=source
            var stages: Dictionary={}
            for stage_key in ["seed","nursery","sprout","leaf","mature","spent"]:
                var tex: Texture2D=paint.stage_texture(crop,stage_key)
                var provenance: String=paint.stage_source(crop,stage_key)
                var authored_key: String=paint.botanical_key(crop,stage_key)
                if not authored_key.is_empty():
                    if not tex is AtlasTexture or provenance!="growth_v3:"+authored_key or tex==paint.texture_for(crop):
                        return _fail("LD06 authored stage not used: "+crop+" "+stage_key)
                else:
                    if tex==null or (stage_key in ["seed","nursery","sprout","leaf"] and (not provenance.begins_with("growth_v2:") or tex==paint.texture_for(crop))):
                        return _fail("Missing distinct growth texture: "+crop+" "+stage_key)
                    if stage_key in ["mature","spent"] and (provenance!=source or tex!=paint.texture_for(crop)):
                        return _fail("Mature source replaced: "+crop+" "+stage_key)
                stages[stage_key]=provenance
            growth_verified[crop]=stages
        var actual_painterly:=0
        for row in art_rows:
            if not bool(row.get("v9_bed",false)):
                return _fail("V9 bed not used in Field overview.")
            if str(row.get("art_source","")).begins_with("v9:"):
                actual_painterly+=1
        if actual_painterly==0:
            return _fail("No actual V9 crop in Field overview.")
        var map_plots: Dictionary={}
        for plant in iso.field_v9.plants:
            var plot_id:=str(plant["plot_id"])
            map_plots[plot_id]={"crop":plant["crop"],"stage":plant["stage"],"art_source":plant["art_source"],"stage_source":plant["stage_source"]}
        var source_plots: Array=iso.field_v9.exact_plots(field)
        var visible_v9:=0
        for index in range(source_plots.size()):
            var plot: Dictionary=source_plots[index]
            var row: Dictionary=art_rows[index]
            var map_row: Dictionary=map_plots.get(str(plot["plot_id"]),{})
            if map_row.is_empty():
                continue
            if map_row["crop"]!=row["crop"] or map_row["stage"]!=row["stage"] or map_row["art_source"]!=row["art_source"] or map_row["stage_source"]!=row["stage_source"]:
                return _fail("MAP01 and management disagree on plot art: "+str(plot["plot_id"]))
            if str(map_row["art_source"]).begins_with("v9:"):
                visible_v9+=1
        if visible_v9==0:
            return _fail("No V9 crop identity actually bound on native map.")
        for row in art_rows:
            if bool(row.get("worker",false)):
                var matched:=false
                for job in field_jobs.values():
                    if str(job.get("job_id",""))==str(row.get("work_job_id","")) and str(job.get("field_work_profile",""))==str(row.get("work_profile","")) and not str(row.get("work_profile","")).is_empty():
                        matched=true
                if not matched:
                    return _fail("Field overview animation not bound to the exact live paid work profile.")
        var hero:=panel.find_child("V9ArchitectureCaption",true,false) as Label
        if hero==null or not hero.is_visible_in_tree():
            return _fail("V9 architecture hero not active.")
        var receipt:=FileAccess.open(out.path_join("field_v9_painterly_receipt.json"),FileAccess.WRITE)
        if receipt==null:
            return _fail("Painterly receipt unavailable.")
        receipt.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"registry_art":verified,"growth_art":growth_verified,"default_botanical_regions":botanical_default,"map_plots":map_plots,"overview":art_rows,"shared_actual_bindings":true,"native_architecture":true,"source_fixture":true},"  "))
        receipt.close()
        print("FIELD V9 PAINTERLY LIVE PASS ",JSON.stringify({"registry":verified,"map_plots":map_plots}))
    if not await _capture(out.path_join("01_field_overview.png")):
        return false
    # Observe frame changes in the live Control alongside actual captures.
    var motion_frames: Dictionary={}
    var motion_bodies: Dictionary={}
    for row in art_rows:
        if bool(row.get("worker",false)):
            var paid_id:=str(row.get("work_job_id",""))
            motion_frames[paid_id]=[]
            motion_bodies[paid_id]=str(row.get("body_source",""))
    for sample in range(6):
        await create_timer(0.20).timeout
        await process_frame
        # Refresh can rebuild this grid. Resolve the current visible nodes,
        # rather than retaining a stale/hidden Control from another tab.
        var visible_grid:=dashboard.find_child("Facility04Plots",true,false) as GridContainer
        if visible_grid==null or not visible_grid.is_visible_in_tree():
            return _fail("Visible Field Overview grid disappeared during animation.")
        for panel_row in visible_grid.get_children():
            var living:=panel_row.find_child("FieldLivingPlotArt",true,false) as Control
            if living==null or not living.is_visible_in_tree():
                continue
            var live: Dictionary=living.call("evidence")
            if bool(live.get("worker",false)):
                var job_id:=str(live.get("work_job_id",""))
                if not motion_frames.has(job_id):
                    return _fail("Unexpected paid Field job during frozen capture: "+job_id)
                var frames: Array=motion_frames[job_id]
                var frame_no:=int(live.get("work_frame",-1))
                var body_name:=str(live.get("body_source",""))
                if body_name!=str(motion_bodies.get(job_id,"")):
                    return _fail("Field body source changed during the same paid job.")
                var last_frame:=3 if body_name.begins_with("field_worker_candidate_") else 7
                if frame_no<0 or frame_no>last_frame:
                    return _fail("Invalid actual Field work frame: "+str(frame_no))
                if not frames.has(frame_no):
                    frames.append(frame_no)
        if not await _capture(out.path_join("01_field_motion_%02d.png"%sample)):
            return false
    if motion_frames.is_empty():
        return _fail("No actual Field animation frames observed.")
    for job_id in motion_frames:
        if motion_frames[job_id].size()<2:
            return _fail("Field work animation did not advance for "+str(job_id))
    var motion_receipt:=FileAccess.open(out.path_join("field_work_motion_receipt.json"),FileAccess.WRITE)
    if motion_receipt==null:
        return _fail("Field work motion receipt unavailable.")
    motion_receipt.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"frames":motion_frames,"source_fixture":true,"body_sources":motion_bodies,"props":"legacy phase props only; candidate holds own tool","route_hold":"paid/exterior and uncertified interior routes HOLD; existing idle subset only"},"  "))
    motion_receipt.close()
    # The compact V3 Overview must show all eight primary plot cards at
    # 1280x720 and every plot header must select the existing advanced
    # picker without issuing any simulation order.
    if plots.get_child_count()==8:
        dashboard.scroll_vertical=0
        await process_frame
        var viewport:=dashboard.get_global_rect()
        for card in plots.get_children():
            if not (card is Control) or not viewport.grow(1.0).encloses(card.get_global_rect()):
                return _fail("Primary Field plot card clipped in compact Overview.")
        var before_select:=JSON.stringify(state.to_dict())
        var open_plot:=dashboard.find_child("FieldPlotOpen_08",true,false) as Button
        if open_plot==null or not open_plot.is_visible_in_tree():
            return _fail("Field quick plot selector missing.")
        open_plot.pressed.emit()
        await process_frame
        var selected_plot:=panel.find_child("V3FieldPlot",true,false) as OptionButton
        if selected_plot==null or not selected_plot.is_visible_in_tree() or str(selected_plot.get_item_metadata(selected_plot.selected))!="plot_008" or JSON.stringify(state.to_dict())!=before_select:
            return _fail("Plot quick selection did not bind the existing advanced picker or changed state.")
        if not await _capture(out.path_join("01b_field_selected_plot.png")):
            return false
    var actions := panel.find_child("FacilityTab_1",true,false) as Button
    if actions == null:
        return _fail("Field management tab missing.")
    actions.pressed.emit()
    await process_frame
    for section in ["production","crew","advanced","upgrade"]:
        screen.call("_facility_actions_set",section)
        await process_frame
        if section == "advanced":
            var picker := panel.find_child("V3FieldSpecies",true,false) as OptionButton
            var quote := panel.find_child("V3FieldSpecialQuote",true,false) as Label
            var plot_picker := panel.find_child("V3FieldPlot",true,false) as OptionButton
            if picker == null or quote == null or plot_picker == null or not picker.is_visible_in_tree() or not plot_picker.is_visible_in_tree():
                return _fail("Field special and plot controls hidden in advanced tab.")
            if picker.item_count != 6 or plot_picker.item_count != BuildingSystem.new().spirit_field_plots(state,field).size():
                return _fail("Field controls lost actual species/plot bindings.")
            for index in range(picker.item_count):
                if str(picker.get_item_metadata(index)) == "thanh_linh_qua":
                    picker.select(index)
                    picker.item_selected.emit(index)
                    break
            if not quote.text.contains("20 LT / 30s") or not quote.text.contains("5 lượt"):
                return _fail("Perennial quote does not reflect v2 terms.")
            var scroll := panel.find_child("BuildingOperationScroll",true,false) as ScrollContainer
            if scroll != null:
                scroll.ensure_control_visible(quote)
            if not await _capture(out.path_join("03b_field_perennial_quote.png")):
                return false
            if scroll != null:
                scroll.scroll_vertical = 0
        if not await _capture(out.path_join("02_field_"+section+".png")):
            return false
    var status := panel.find_child("FacilityTab_2",true,false) as Button
    if status == null:
        return _fail("Field status tab missing.")
    status.pressed.emit()
    if not await _capture(out.path_join("04_field_status.png")):
        return false
    var receipt := FileAccess.open(out.path_join("field_visual_receipt.json"),FileAccess.WRITE)
    if receipt == null:
        return _fail("Field visual receipt unavailable.")
    receipt.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"source_sha256":FileAccess.get_sha256(OS.get_environment("TMB_FIELD_VISUAL_SOURCE")),"field_id":str(field.id),"level":field.level,"tick":state.tick,"plot_count":BuildingSystem.new().spirit_field_plots(state,field).size(),"v3_units_delivered":delivered_units,"source_fixture":true,"earned_progression":false,"clock_only_rebase":true,"field_worker_bindings":field_jobs,"native_physically_bound_workers":physically_bound,"living_plot_art":art_rows,"actual_runtime_scene":"res://scenes/p3/p3_2_landscape_sect.tscn","viewport":[1280,720]},"  "))
    receipt.close()
    return true

# Read-only player routes on the actual scene, isolated starter Save.
# Captures are evidence for review, not automatic aesthetic acceptance.
# LS-P1a only: isolated copy of the exact historical earned CI336 Save.
# No synthetic inventory, receipts, gear, money, branch, clock advance or
# actual earned-playthrough mutation. Stage availability by lawful existing
# free issue/return, and exercise the existing Trang Bi callback for final issue.
func _capture_living_sect_p1a(out: String,state: SimulationState,source: String) -> bool:
    const ITEM_ID := "r24_item:r24-forge:r24_forge_001:3"
    const ACTOR_ID := &"candidate_0016"
    const TARGET := "thanh_truc_lam"
    # Freeze presentation polling during this isolated inspection. Keep the
    # runtime writable for the actual equipment action and Save barrier.
    screen.set_process(false)
    for timer_name in ["runtime_poll_timer","autosave_timer"]:
        var timer: Timer = screen.get(timer_name) as Timer
        if timer != null:
            timer.stop()
    var deadline := Time.get_ticks_msec()+6000
    while bool(screen.get("runtime_poll_pending")) and Time.get_ticks_msec()<deadline:
        await process_frame
    if bool(screen.get("runtime_poll_pending")):
        return _fail("P1a existing runtime poll did not settle.")
    var actor: DiscipleState = state.disciples.get(ACTOR_ID)
    var gear := EquipmentSystem.new()
    var item: Dictionary = state.sect.equipment_items.get(ITEM_ID,{})
    if actor == null or item.is_empty() or str(item.get("recipe_id","")) != "design.gear.r01.weapon":
        return _fail("P1a exact earned actor/item unavailable after canonical load.")
    if SectASCharCandidateBridgeV1.school_for_disciple(actor) != "sword" or R24EarnedGear.realm(actor) != 1 or not R24EarnedGear.can_equip(actor,item):
        return _fail("P1a source is not an eligible R1 sword disciple/item.")
    if actor.region_id != &"sect" or not actor.active_pve_encounter_id.is_empty() or actor.injury_level != 0 or actor.hp <= 0.0 or str(actor.equipped_items.get("weapon","")) != ITEM_ID:
        return _fail("P1a exact earned actor no longer in expected safe equipped state.")
    if str(item.get("r24_source_kind","")) != "craft" or str(item.get("r24_source_receipt","")) != "r24-forge:r24_forge_001:3":
        return _fail("P1a exact earned craft receipt mismatch.")
    var wallet_before := actor.spirit_stones
    var treasury_before := state.sect.spirit_stones
    var gear_count := state.sect.equipment_items.size()
    var receipts_before := state.sect.economy_a_receipts.size()
    var source_tick := state.tick
    # The original snapshot has no direct target. Use the real existing
    # command to choose an actual saved region, not a fabricated goal field.
    if not WorkforceSystem.new().issue_command(state,actor.id,WorkforceSystem.COMMAND_HUNT_REGION,TARGET):
        return _fail("P1a lawful hunt objective could not be selected.")
    # Stage 'no stock' by returning the original sword and issuing it to
    # another eligible existing disciple. No item is created or deleted.
    var holder: DiscipleState = null
    for raw_id in state.disciples:
        var candidate: DiscipleState = state.disciples[raw_id]
        if candidate.id == actor.id or candidate.region_id != &"sect" or not candidate.active_pve_encounter_id.is_empty() or candidate.hp <= 0.0 or candidate.injury_level != 0 or not str(candidate.equipped_items.get("weapon","")).is_empty():
            continue
        if R24EarnedGear.can_equip(candidate,item):
            holder = candidate
            break
    if holder == null:
        return _fail("P1a no legal temporary holder in the existing roster.")
    var holder_wallet := holder.spirit_stones
    if not gear.unequip_to_storage(state,actor.id,&"weapon") or not gear.manual_equip(state,holder.id,StringName(ITEM_ID),true):
        return _fail("P1a existing return/issue could not stage missing stock.")
    var observations: Array = []
    if not await _living_sect_p1a_frame(out,actor,"01_missing_sword_1280x720.png","Kho chưa có kiếm khả dụng",observations):
        return false
    if not gear.unequip_to_storage(state,holder.id,&"weapon"):
        return _fail("P1a lawful return to Warehouse failed.")
    if not await _living_sect_p1a_frame(out,actor,"02_available_sword_1280x720.png","Kho có 1 kiếm khả dụng",observations):
        return false
    var picker := screen.find_child("EquipmentPicker_weapon",true,false) as OptionButton
    var equip := screen.find_child("EquipmentEquip_weapon",true,false) as Button
    if picker == null or equip == null or equip.disabled:
        return _fail("P1a existing gear picker/action unavailable.")
    var index := -1
    for i in range(picker.item_count):
        if str(picker.get_item_metadata(i)) == ITEM_ID:
            index = i
            break
    if index < 0:
        return _fail("P1a actual earned item not selectable in the existing picker.")
    picker.select(index)
    picker.item_selected.emit(index)
    # Await the actual production UI callback with its existing selected
    # picker and durable Save barrier. No test-only equip implementation.
    await screen.call("_equip_selected_disciple_item",actor.id,&"weapon",picker)
    if str(actor.equipped_items.get("weapon","")) != ITEM_ID or not bool(actor.locked_equipment_slots.get("weapon",false)):
        return _fail("P1a native Trang Bi callback failed to equip and lock the actual item.")
    if not await _living_sect_p1a_frame(out,actor,"03_equipped_sword_1280x720.png","Đang mặc",observations):
        return false
    if actor.spirit_stones != wallet_before or holder.spirit_stones != holder_wallet or state.sect.spirit_stones != treasury_before or state.sect.equipment_items.size() != gear_count or state.sect.economy_a_receipts.size() != receipts_before:
        return _fail("P1a free allocation changed LT, item count or economy receipt count.")
    if state.tick != source_tick or FileAccess.get_sha256(source) != "7084602cf021b6b38ab14259bf10c07545844d7f7a03d89df8b406809d069e06":
        return _fail("P1a isolated snapshot tick/source checksum changed.")
    var final_item: Dictionary = state.sect.equipment_items[ITEM_ID]
    if str(final_item.get("owner_id","")) != str(actor.id) or str(final_item.get("location","")) != "equipped":
        return _fail("P1a final owner/location inconsistent.")
    var proof := FileAccess.open(out.path_join("ux_audit_manifest.json"),FileAccess.WRITE)
    if proof == null:
        return _fail("P1a could not write evidence manifest.")
    proof.store_string(JSON.stringify({"scope":"P1a native UI capture only","source":"CI336 isolated earned Save copy","source_sha256":"7084602cf021b6b38ab14259bf10c07545844d7f7a03d89df8b406809d069e06","source_head":OS.get_environment("GITHUB_SHA"),"actor":str(actor.id),"temporary_holder":str(holder.id),"earned_item":ITEM_ID,"target":TARGET,"tick":source_tick,"viewport":[1280,720],"frames":observations,"free_issue_wallet_unchanged":true,"item_count_unchanged":true,"economy_receipt_count_unchanged":true,"native_ui_action":"_equip_selected_disciple_item","earned_journey_advanced":false,"original_save_unchanged":true,"visual_owner_acceptance":"pending"}, "\t"))
    proof.close()
    print("LIVING_SECT_P1A_EXACT_NATIVE_CAPTURE_PASS")
    return true


func _living_sect_p1a_frame(out: String,actor: DiscipleState,name: String,expected: String,observations: Array) -> bool:
    screen.call("_open_disciple_deep_screen",actor.id,"Trang bị")
    for _frame in range(3):
        await process_frame
    var advice := screen.find_child("LivingSectP1aAdvisory",true,false) as Label
    var scroll := screen.find_child("DiscipleTabContentScroll",true,false) as ScrollContainer
    if advice == null or scroll == null or not advice.is_visible_in_tree() or not advice.text.contains(expected) or not advice.text.contains("Thanh Trúc Lâm") or not advice.text.contains("Ví LT: %d" % actor.spirit_stones) or not advice.text.contains("Quỹ LT: %d" % (screen.get("state") as SimulationState).sect.spirit_stones):
        return _fail("P1a actual advisory text mismatch for "+name+": "+(advice.text if advice != null else "missing"))
    scroll.ensure_control_visible(advice)
    await process_frame
    if not await _capture(out.path_join(name)):
        return false
    observations.append({"file":name,"text":advice.text,"equipped":str(actor.equipped_items.get("weapon","")),"locked":bool(actor.locked_equipment_slots.get("weapon",false)),"sha256":FileAccess.get_sha256(out.path_join(name))})
    return true


# Scoped native review: existing actual buttons, physical mouse input, no
# production transaction or earned Save. Other ECO07 modes are unchanged.
# Same canonical game scene, same native camera and isolated Save as ECO07.
# No independent demo or rendered mockup. Eight presets via actual UI signal.
func _capture_tsm05_source(out: String) -> void:
    DisplayServer.window_set_size(Vector2i(1280,720))
    var host:=Control.new()
    host.name="TSM05NativeSourceReview"
    host.size=Vector2(1280,720)
    host.clip_contents=true
    root.add_child(host)
    var source_script := load("res://src/presentation/p3/tsm05_native_source.gd") as Script
    if source_script==null or not source_script.can_instantiate():
        _fail("TSM05 source consumer cannot instantiate; stop capture immediately.")
        return
    var layer: Node2D=source_script.new()
    host.add_child(layer)
    var jx2_root:=OS.get_environment("TMB_JX2_MAP_REVIEW_ROOT")
    if not jx2_root.is_empty():
        if not bool(layer.call("configure_jx2_review",host,jx2_root)):
            _fail("JX2 map102 exact private source unavailable.")
            return
        await _capture_jx2_map102_views(out,host,layer)
        return
    var river: bool=OS.get_environment("TMB_G1_RIVER_CAPTURE")=="1"
    var final_beauty: bool=OS.get_environment("TMB_G1_FINAL_NATIVE")=="1"
    if not bool(layer.call("configure",host,"res://art/map01/tsm05_native",river,final_beauty)):
        _fail("TSM05 source manifest or native assets missing; no old map fallback.")
        return
    var env: Node2D=layer.get("environment")
    if river:
        await _capture_g1_river_views(out,host,layer,env)
        return
    var premium: bool=OS.get_environment("TMB_TSM05_PREMIUM_ATMOSPHERE")=="1"
    var depth: bool=OS.get_environment("TMB_TSM06_DEPTH")=="1"
    if depth and (layer.call("visual_receipt") as Dictionary).get("natural_world_depth",{}).is_empty():
        _fail("TSM06: registered exterior source unavailable.")
        return
    if premium and (layer.call("visual_receipt") as Dictionary).get("premium_atmosphere",{}).is_empty():
        _fail("TSM05 premium optical fields missing; do not use legacy filter.")
        return
    var label:=Label.new()
    label.text="TSM06 · NATURAL WORLD DEPTH · GAMEPLAY HOLD" if depth else ("TSM05 · ATMOSPHERE V3 · GAMEPLAY HOLD" if premium else "TSM05 · NATIVE SOURCE · GAMEPLAY BINDING HOLD")
    label.position=Vector2(16,12)
    label.z_index=20
    label.add_theme_color_override("font_color",Color("fff2ca"))
    label.add_theme_color_override("font_shadow_color",Color.BLACK)
    label.add_theme_constant_override("shadow_offset_x",2)
    label.add_theme_constant_override("shadow_offset_y",2)
    host.add_child(label)
    var space=layer.get("space")
    layer.call("set_view",space.project_native(Vector2.ZERO,0.0),0.049 if depth else 0.065)
    env.call("set_living_weather_preset",2)
    for _i in range(45):
        await process_frame
    if not await _capture(out.path_join("00_TSM05_overview.png")):
        return
    layer.call("set_view",space.project_native(Vector2(0,30),0.8),0.23)
    env.call("show_weather_review",true)
    var selector:=host.find_child("LivingWeatherSelect",true,false) as OptionButton
    if selector==null or selector.item_count!=9:
        _fail("TSM05: existing weather control missing.")
        return
    if OS.get_environment("TMB_TSM06_WEATHER")=="1":
        # Targeted winter/storm production evidence, no replay of old states.
        env.call("_set_ambient_audio",true)
        selector.select(7)
        selector.item_selected.emit(7)
        for _i in range(35):
            await process_frame
        if not await _capture(out.path_join("14_TSM06_storm.png")):
            return
        var strike_seen := false
        for _i in range(180):
            await process_frame
            var state: Dictionary=env.call("living_world_receipt")
            if float(state.get("lightning",0.0))>0.40:
                strike_seen=true
                if not await _capture(out.path_join("15_TSM06_lightning.png")):
                    return
                break
        if not strike_seen:
            _fail("TSM06: no visible lightning event")
            return
        for _i in range(155):
            await process_frame
        var storm_proof: Dictionary=env.call("living_world_receipt")
        if int(storm_proof.get("thunder_count",0))<1:
            _fail("TSM06: no delayed thunder playback event")
            return
        selector.select(8)
        selector.item_selected.emit(8)
        for _i in range(165):
            await process_frame
        var winter_proof: Dictionary=env.call("living_world_receipt")
        if float(winter_proof.get("snow_cover",0.0))<0.72:
            _fail("TSM06: snow accumulation insufficient")
            return
        if not await _capture(out.path_join("16_TSM06_snow_core.png")):
            return
        layer.call("focus_feature","gate",0.30)
        for _i in range(30):
            await process_frame
        if not await _capture(out.path_join("17_TSM06_snow_roofs.png")):
            return
        layer.call("set_view",space.project_native(Vector2(-104,-192),3.0),0.13)
        for _i in range(45):
            await process_frame
        if not await _capture(out.path_join("18_TSM06_snow_groves.png")):
            return
        layer.call("set_view",space.project_native(Vector2.ZERO,0.0),0.049)
        for _i in range(30):
            await process_frame
        if not await _capture(out.path_join("19_TSM06_snow_overview.png")):
            return
        selector.select(2)
        selector.item_selected.emit(2)
        for _i in range(150):
            await process_frame
        var melt_proof: Dictionary=env.call("living_world_receipt")
        if float(melt_proof.get("snow_cover",1.0))>=float(winter_proof.get("snow_cover",0.0))-0.15:
            _fail("TSM06: snow did not melt after weather transition")
            return
        if not await _capture(out.path_join("20_TSM06_snow_melt.png")):
            return
        var file:=FileAccess.open(out.path_join("tsm05_source_runtime_receipt.json"),FileAccess.WRITE)
        if file==null:
            _fail("TSM06: weather receipt missing")
            return
        file.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"mode":"TSM06_TARGETED_WEATHER_REVIEW","gameplay_active":false,"save_migration":false,"storm":storm_proof,"winter":winter_proof,"melt":melt_proof,"native_final":layer.call("visual_receipt")},"  "))
        file.close()
        host.queue_free()
        for _i in range(5):
            await process_frame
        print("TSM06_WEATHER_REVIEW_COMPLETE")
        quit(0)
        return
    var names:=["dawn","noon","sunset","moon","mist","rain","storm","snow"]
    var receipts: Array[Dictionary]=[]
    for i in range(1,9):
        if depth and i not in [1,2,4,5,6]:
            continue
        selector.select(i)
        selector.item_selected.emit(i)
        for _j in range(105):
            await process_frame
        var proof: Dictionary=layer.call("visual_receipt")
        if int(proof.get("missing_visible",-1))!=0 or int(proof.get("compounds",0))!=13:
            _fail("TSM05 visual layers missing.")
            return
        receipts.append(proof)
        if not await _capture(out.path_join("%02d_TSM05_%s.png"%[i,names[i-1]])):
            return
    var wet_view:=false
    for row: Dictionary in space.water:
        var polygon: Array=row.get("polygon",[])
        var levels: Array=row.get("levels",[])
        if polygon.size()<3 or levels.is_empty():
            continue
        var center:=Vector2.ZERO
        for point: Array in polygon:
            center+=Vector2(float(point[0]),float(point[1]))
        center/=float(polygon.size())
        layer.call("set_view",space.project_native(center,float(levels[0][1])),0.36)
        selector.select(6)
        selector.item_selected.emit(6)
        for _i in range(105):
            await process_frame
        if not await _capture(out.path_join("09_TSM05_water_rain.png")):
            return
        if premium:
            # Existing F7 control and actual lake view; demonstrate retained
            # wetness and moon reflection as rain transitions into night.
            selector.select(4)
            selector.item_selected.emit(4)
            for _i in range(120):
                await process_frame
            if not await _capture(out.path_join("10_TSM05_water_moon.png")):
                return
            layer.call("focus_feature","gate",0.30)
            for _i in range(90):
                await process_frame
            if not await _capture(out.path_join("11_TSM05_gate_moon.png")):
                return
        wet_view=true
        break
    if depth:
        selector.select(2)
        selector.item_selected.emit(2)
        layer.call("set_view",space.project_native(Vector2(0,184),0.0),0.19)
        for _i in range(105):
            await process_frame
        if not await _capture(out.path_join("12_TSM06_south_approach.png")):
            return
        var start: Vector2=space.project_native(Vector2(0,184),0.0)
        var finish: Vector2=space.project_native(Vector2(-104,-192),3.0)
        for k in range(100):
            var t:=smoothstep(0.0,1.0,float(k)/99.0)
            layer.call("set_view",start.lerp(finish,t),lerpf(0.19,0.13,t))
            await process_frame
        selector.select(5)
        selector.item_selected.emit(5)
        for _i in range(105):
            await process_frame
        if not await _capture(out.path_join("13_TSM06_outer_groves.png")):
            return
    var file:=FileAccess.open(out.path_join("tsm05_source_runtime_receipt.json"),FileAccess.WRITE)
    if file==null:
        _fail("TSM05 source receipt missing.")
        return
    file.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"mode":"NATIVE_SOURCE_REVIEW_NOT_ONEGAME_ACTIVATION","weather_receipts":receipts,"source_water_view":wet_view,"gameplay_active":false,"save_migration":false,"native_final":layer.call("visual_receipt")},"  "))
    file.close()
    host.queue_free()
    for _i in range(5):
        await process_frame
    print("TSM05_NATIVE_SOURCE_REVIEW_COMPLETE")
    quit(0)

# Same native capture runner, bounded four views and actual InputEvents.
# No game scene initialized; no fake workers or Save state.
# Reuse the existing native fixture and movie maker; explicit private
# path only, no canonical world, actor or Save construction.
func _capture_jx2_map102_views(out: String, host: Control, layer: Node2D) -> void:
    for _i in range(30):
        await process_frame
    if not await _capture(out.path_join("01_JX2_MAP102_NATIVE.png")):
        return
    var before: Dictionary=layer.call("river_review_input_receipt")
    var wheel:=InputEventMouseButton.new()
    wheel.button_index=MOUSE_BUTTON_WHEEL_UP
    wheel.position=Vector2(640,360)
    wheel.pressed=true
    Input.parse_input_event(wheel)
    for _i in range(20):
        await process_frame
    var zoomed: Dictionary=layer.call("river_review_input_receipt")
    if float(zoomed["zoom"])<=float(before["zoom"]):
        _fail("JX2 review wheel zoom failed.")
        return
    var drag:=InputEventMouseButton.new()
    drag.button_index=MOUSE_BUTTON_MIDDLE
    drag.position=Vector2(640,360)
    drag.pressed=true
    Input.parse_input_event(drag)
    await process_frame
    for i in range(45):
        var motion:=InputEventMouseMotion.new()
        motion.position=Vector2(640+3*i,360+2*i)
        motion.relative=Vector2(3,2)
        motion.button_mask=MOUSE_BUTTON_MASK_MIDDLE
        Input.parse_input_event(motion)
        await process_frame
    drag=drag.duplicate() as InputEventMouseButton
    drag.pressed=false
    Input.parse_input_event(drag)
    for _i in range(25):
        await process_frame
    var moved: Dictionary=layer.call("river_review_input_receipt")
    var proof: Dictionary=layer.call("visual_receipt")
    if moved["center"]==zoomed["center"] or int(proof.get("missing_visible",-1))!=0:
        _fail("JX2 native pan or source frame failure.")
        return
    if not await _capture(out.path_join("02_JX2_MAP102_NATIVE_PAN_ZOOM.png")):
        return
    var receipt:=FileAccess.open(out.path_join("jx2_map102_runtime_receipt.json"),FileAccess.WRITE)
    if receipt==null:
        _fail("JX2 native receipt missing.")
        return
    receipt.store_string(JSON.stringify({"mode":"JX2_MAP102_PRIVATE_REVIEW","gameplay_active":false,
        "camera_before":before,"camera_zoomed":zoomed,"camera_moved":moved,"native":proof},"  "))
    receipt.close()
    host.queue_free()
    await process_frame
    quit(0)

func _capture_g1_river_views(out: String, host: Control, layer: Node2D, env: Node2D) -> void:
    var space=layer.get("space")
    env.call("set_living_weather_preset",2)
    var views: Array=[["01_G1_RIVER_NATIVE_overview",Vector2.ZERO,0.085],["02_G1_RIVER_NATIVE_axis",Vector2(0,20),0.18],["03_G1_RIVER_NATIVE_west",Vector2(-123,-20),0.20],["04_G1_RIVER_NATIVE_east",Vector2(123,-20),0.20]]
    var final_beauty: bool=OS.get_environment("TMB_G1_FINAL_NATIVE")=="1"
    for row: Array in views:
        if final_beauty and row[0]=="01_G1_RIVER_NATIVE_overview":
            var overview: Dictionary=layer.get("manifest").get("approved_camera_overview",{})
            var at: Array=overview["center_world"]
            layer.call("set_view",Vector2(float(at[0]),float(at[1])),float(overview["zoom"]))
        else:
            layer.call("set_view",space.project_native(row[1],0.0),row[2])
        for _i in range(35):
            await process_frame
        if not await _capture(out.path_join(str(row[0])+".png")):
            return
    if not bool(layer.call("focus_feature","main_hall",0.25)):
        _fail("G1 River hall source feature missing.")
        return
    for _i in range(20):
        await process_frame
    var picked_at:=Vector2.ZERO
    var found:=false
    for y in range(100,620,16):
        for x in range(100,1180,16):
            var at:=Vector2(x,y)
            var hit: Dictionary=layer.call("source_feature_at_world",layer.to_local(at))
            if hit.get("key","")=="main_hall":
                picked_at=at
                found=true
                break
        if found:
            break
    if not found:
        _fail("G1 River hall alpha pick absent.")
        return
    var click:=InputEventMouseButton.new()
    click.button_index=MOUSE_BUTTON_LEFT
    click.position=picked_at
    click.pressed=true
    Input.parse_input_event(click)
    await process_frame
    click=click.duplicate() as InputEventMouseButton
    click.pressed=false
    Input.parse_input_event(click)
    var before: Dictionary=layer.call("river_review_input_receipt")
    if before["picked"].get("key","")!="main_hall":
        _fail("G1 River physical input alpha pick failed.")
        return
    var wheel:=InputEventMouseButton.new()
    wheel.button_index=MOUSE_BUTTON_WHEEL_UP
    wheel.position=picked_at
    wheel.pressed=true
    Input.parse_input_event(wheel)
    await process_frame
    var zoomed: Dictionary=layer.call("river_review_input_receipt")
    if float(zoomed["zoom"])<=float(before["zoom"]):
        _fail("G1 River wheel zoom failed.")
        return
    var drag:=InputEventMouseButton.new()
    drag.button_index=MOUSE_BUTTON_MIDDLE
    drag.position=picked_at
    drag.pressed=true
    Input.parse_input_event(drag)
    await process_frame
    for _i in range(30):
        var motion:=InputEventMouseMotion.new()
        motion.position=picked_at+Vector2(4.0*float(_i),0)
        motion.relative=Vector2(4,0)
        motion.button_mask=MOUSE_BUTTON_MASK_MIDDLE
        Input.parse_input_event(motion)
        await process_frame
    drag=drag.duplicate() as InputEventMouseButton
    drag.pressed=false
    Input.parse_input_event(drag)
    await process_frame
    var moved: Dictionary=layer.call("river_review_input_receipt")
    if moved["center"]==zoomed["center"]:
        _fail("G1 River pan input failed.")
        return
    var identity_save := OS.get_environment("TMB_G1_CANONICAL_IDENTITY_SAVE")
    if final_beauty and not identity_save.is_empty():
        if FileAccess.get_sha256(identity_save)!="7084602cf021b6b38ab14259bf10c07545844d7f7a03d89df8b406809d069e06":
            _fail("G1 identity source digest mismatch.")
            return
        var canonical_state := SaveService.new().load_from_path(identity_save)
        if canonical_state==null:
            _fail("G1 identity source invalid.")
            return
        var identities: Dictionary=layer.call("canonical_feature_identity_candidates",canonical_state)
        var routes: Dictionary={}
        for key: String in identities:
            var points: PackedVector2Array=layer.call("exterior_approach_candidate",key)
            routes[key]=points.size()
            if points.size()<2 or bool(identities[key]["spatial_binding_approved"]):
                _fail("G1 candidate route or HOLD invalid: "+key)
                return
        if identities.size()!=13 or identities["residence"]["building_ids"].size()!=2 or identities["forge"]["building_ids"]!=["r24_forge_001"]:
            _fail("G1 canonical identity mismatch.")
            return
        var identity_file:=FileAccess.open(out.path_join("g1_canonical_identity_receipt.json"),FileAccess.WRITE)
        identity_file.store_string(JSON.stringify({"save_sha256":FileAccess.get_sha256(identity_save),"tick":canonical_state.tick,"building_count":canonical_state.buildings.size(),"identities":identities,"exterior_route_points":routes,"canonical_gameplay_active":false,"save_migration":false},"  "))
        identity_file.close()
        print("G1_CANONICAL_IDENTITY_CANDIDATE_PASS")
    var proof: Dictionary=layer.call("visual_receipt")
    if proof.get("missing_visible",-1)!=0 or proof.get("compounds",0)!=13 or proof.get("measured_fixture_count",0)!=231:
        _fail("G1 River source layers or measured fixtures incomplete.")
        return
    if not await _capture(out.path_join("05_G1_RIVER_NATIVE_input.png")):
        return
    var file:=FileAccess.open(out.path_join("tsm05_source_runtime_receipt.json"),FileAccess.WRITE)
    if file==null:
        _fail("G1 River receipt missing.")
        return
    file.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"mode":"G1_FINAL_BEAUTY_NATIVE_FIXTURE_ONLY" if final_beauty else "G1_RIVER_NATIVE_FIXTURE_ONLY","gameplay_active":false,"save_migration":false,"physical_input":{"pick":before,"zoom":zoomed,"pan":moved},"native_final":proof},"  "))
    file.close()
    host.queue_free()
    for _i in range(5):
        await process_frame
    print("G1_RIVER_NATIVE_FIXTURE_COMPLETE")
    quit(0)

func _capture_living_weather(out: String) -> bool:
    var world := screen.get("iso_world") as SectIsometricWorldV1
    if world==null or not world.imperial_native_active:
        return _fail("LIVING_WORLD: native MAP01 required, no fallback.")
    var deadline := Time.get_ticks_msec()+30000
    var env: Node2D
    while Time.get_ticks_msec()<deadline:
        env=screen.get("_imperial_ui02_env") as Node2D
        if world.imperial_native_draw_logged and is_instance_valid(env):
            break
        await process_frame
    if env==null or not world.imperial_native_draw_logged:
        return _fail("LIVING_WORLD: environment or real native draw unavailable.")
    screen.call("_art05_collapse_dock")
    var plaza := world.imperial_space.project_native(Vector2(106,39),1.535)
    screen.call("_apply_camera",0.78,SectMapCamera.VIEW_RECT.get_center()-plaza*0.78,false)
    env.call("show_weather_review",true)
    var selector := screen.find_child("LivingWeatherSelect",true,false) as OptionButton
    if selector==null or selector.item_count!=9:
        return _fail("LIVING_WORLD: actual preset control missing.")
    var receipts: Array[Dictionary]=[]
    var labels := ["dawn","noon","sunset","moon","mist","rain","storm","snow"]
    for i in range(1,9):
        selector.select(i)
        selector.item_selected.emit(i)
        # Three seconds of native playback at fixed 30fps, then real PNG.
        for _j in range(105):
            await process_frame
        var proof: Dictionary=env.call("living_world_receipt")
        if int(proof.get("preset",-1))!=i:
            return _fail("LIVING_WORLD: selected preset mismatch.")
        receipts.append(proof)
        if not await _capture(out.path_join("%02d_%s.png"%[i,labels[i-1]])):
            return false
    # Actual lake/river at the same camera projection and source anchor.
    var water_rows: Array=world.imperial_space.water
    var found := false
    for row: Dictionary in water_rows:
        var polygon: Array=row.get("polygon",[])
        var levels: Array=row.get("levels",[])
        if polygon.size()<3 or levels.is_empty():
            continue
        var at := Vector2.ZERO
        for raw: Array in polygon:
            at+=Vector2(float(raw[0]),float(raw[1]))
        at/=float(polygon.size())
        var center := world.imperial_space.project_native(at,float(levels[0][1]))
        screen.call("_apply_camera",0.88,SectMapCamera.VIEW_RECT.get_center()-center*0.88,false)
        selector.select(6)
        selector.item_selected.emit(6)
        for _j in range(120):
            await process_frame
        if not await _capture(out.path_join("09_water_rain.png")):
            return false
        found=true
        break
    if not found:
        return _fail("LIVING_WORLD: source lake unavailable.")
    var file := FileAccess.open(out.path_join("living_world_receipt.json"),FileAccess.WRITE)
    if file==null:
        return _fail("LIVING_WORLD: receipt unavailable.")
    file.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"native_map":true,"preset_receipts":receipts,"water_capture":found,"water_receipt":env.call("living_world_receipt"),"audio":"not evaluated in Dummy audio capture","art_status":"CANDIDATE_ONLY","resolution":[1280,720],"movie_fixed_fps":30},"  "))
    file.close()
    print("LIVING_WORLD_NATIVE_CAPTURE_COMPLETE")
    return true

func _capture_golden_sect_art(out: String) -> bool:
    var world := screen.get("iso_world") as SectIsometricWorldV1
    if world==null or not world.imperial_native_active or not world.imperial_space.living_source_ready:
        return _fail("GOLDEN_SECT: exact native/living source required; no fallback")
    var deadline := Time.get_ticks_msec()+30000
    while not world.imperial_native_draw_logged and Time.get_ticks_msec()<deadline:
        await process_frame
    if not world.imperial_native_draw_logged:
        return _fail("GOLDEN_SECT: real native draw not observed")
    if not await _capture(out.path_join("00_native_overview_before.png")):
        return false
    # Use native XYZ projection and actual camera, not retired grid anchors.
    screen.call("_art05_collapse_dock")
    var plaza := world.imperial_space.project_native(Vector2(106,39),1.535)
    screen.call("_apply_camera",0.88,SectMapCamera.VIEW_RECT.get_center()-plaza*0.88,false)
    for _i in range(8):
        await process_frame
    if not await _capture(out.path_join("01_native_hall_before.png")):
        return false
    if not world.enable_golden_sect_floor_candidate():
        return _fail("GOLDEN_SECT: exact FL02 overlay absent or source registration mismatch")
    for _i in range(8):
        await process_frame
    if not await _capture(out.path_join("02_native_hall_after.png")):
        return false
    if world.golden_sect_floor_draw_count<1:
        return _fail("GOLDEN_SECT: floor not visible; do not claim visual acceptance")
    for district: String in ["forge","cultivation","ren_than_duong","spirit_field","linh_forest","mine","alchemy_hall","warehouse","gate"]:
        var row: Dictionary=world.imperial_space.native_feature_rows.get(district,{})
        if row.is_empty():
            return _fail("GOLDEN_SECT: exact native district absent: "+district)
        var rect: Rect2=row["rect"]
        var z:=clampf(minf(960.0/maxf(rect.size.x,1.0),490.0/maxf(rect.size.y,1.0)),0.25,0.88)
        screen.call("_apply_camera",z,SectMapCamera.VIEW_RECT.get_center()-rect.get_center()*z,false)
        for _i in range(8):
            await process_frame
        if not await _capture(out.path_join("03_native_"+district+".png")):
            return false
    var proof := FileAccess.open(out.path_join("golden_sect_receipt.json"),FileAccess.WRITE)
    if proof==null:
        return _fail("GOLDEN_SECT: missing receipt")
    proof.store_string(JSON.stringify({"native_active":world.imperial_native_active,"floor_draws":world.golden_sect_floor_draw_count,"native_manifest":FileAccess.get_sha256("res://art/map01/imperial_native/manifest.json"),"living_manifest":FileAccess.get_sha256("res://art/map01/imperial_native/living/complete_manifest.json"),"floor":FileAccess.get_sha256(world.GOLDEN_SECT_FLOOR_PATH),"runtime_candidate_only":true}))
    proof.close()
    return true

# Optional extension of the existing real-scene native evidence route.
# Runs only after canonical MAP01 restore, never fabricates controls or state.
func _cj13_profile_roundtrip(out: String, panel: Control, recipe: Button) -> bool:
    var living = load("res://src/presentation/uiux/celestial_jade_living_v2.gd")
    var fonts = load("res://src/presentation/uiux/sect_ui_theme_v1.gd")
    var celestial = living.review_profile("celestial")
    var imperial = living.review_profile("imperial_profile")
    if celestial.style_id != "celestial_jade" or imperial.style_id != "imperial_reference" or celestial == imperial:
        return _fail("CJ13 missing independent style resources")
    var presets := {"XS":Vector2(260,180),"S":Vector2(420,300),"M":Vector2(640,460),"L":Vector2(900,590),"XL":Vector2(1280,720)}
    for profile in [celestial,imperial]:
        if profile.modules.size() != 12:
            return _fail("CJ13 incomplete style contract")
        for id in presets:
            if living.window_size(profile,id) != presets[id]:
                return _fail("CJ13 window preset mismatch: "+str(id))
        if living.window_size(profile,"assignment") != presets["M"]:
            return _fail("CJ13 assignment family mismatch")
    var cj_theme: Theme = living.native_component_theme(fonts.profile_font(celestial,"body"),fonts.profile_font(celestial,"strong"),celestial)
    var imp_theme: Theme = living.native_component_theme(fonts.profile_font(imperial,"body"),fonts.profile_font(imperial,"strong"),imperial)
    if cj_theme == imp_theme or recipe.theme != cj_theme:
        return _fail("CJ13 profile theme cache or native recipe binding mismatch")
    for theme in [cj_theme,imp_theme]:
        for role in ["CJNativePrimary","CJNativeTab","CJNativeTabSelected"]:
            for state_key in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
                if not theme.has_stylebox(state_key,role):
                    return _fail("CJ13 missing button visual state: "+role+"/"+state_key)
        for role in ["OptionButton","CheckButton","CheckBox"]:
            for state_key in ["normal","hover","pressed","disabled","focus"]:
                if not theme.has_stylebox(state_key,role):
                    return _fail("CJ13 missing native control style: "+role+"/"+state_key)
    var cj_shell: StyleBox = panel.get_theme_stylebox("panel")
    var old_audio: String = OS.get_environment("TMB_UI_AUDIO")
    OS.set_environment("TMB_UI_AUDIO","1")
    living.bind_native_audio(recipe,celestial)
    var count: int = recipe.pressed.get_connections().size()
    living.bind_native_audio(recipe,celestial)
    if not recipe.has_meta("cj12_audio_callback") or recipe.pressed.get_connections().size() != count:
        OS.set_environment("TMB_UI_AUDIO",old_audio)
        return _fail("CJ13 audio opt-in missing or duplicate callback")
    living.clear_native_audio(recipe)
    OS.set_environment("TMB_UI_AUDIO",old_audio)
    if recipe.has_meta("cj12_audio_callback"):
        return _fail("CJ13 audio binding not restored")
    # Switch via existing host route and native screen. Restore Celestial before
    # continuing the original recipe action and hunt capture.
    OS.set_environment("TMB_ALCHEMY_UI_DIRECTION","imperial_profile")
    screen.call("_close_top_management_screen")
    screen.call("_bottom_action","home")
    for i in range(5):
        await process_frame
    screen.call("_open_player_building",SectMapPresentation.DEST_ALCHEMY_HALL)
    for i in range(5):
        await process_frame
    var imp_recipe := screen.find_child("AlchemyPilotChooseRecipe",true,false) as Button
    var imp_panel := screen.find_child("BuildingOperationPanel",true,false) as Control
    if imp_recipe == null or imp_panel == null or imp_recipe.theme != imp_theme or imp_panel.get_theme_stylebox("panel") == cj_shell:
        OS.set_environment("TMB_ALCHEMY_UI_DIRECTION","celestial")
        return _fail("CJ13 Imperial native binding or frame isolation failed")
    if imp_recipe.has_meta("cj12_audio_callback"):
        OS.set_environment("TMB_ALCHEMY_UI_DIRECTION","celestial")
        return _fail("CJ13 Imperial must remain silent")
    var captured: bool = await _capture(out.path_join("04b_cj13_imperial.png"))
    OS.set_environment("TMB_ALCHEMY_UI_DIRECTION","celestial")
    if not captured:
        return false
    screen.call("_close_top_management_screen")
    screen.call("_bottom_action","home")
    for i in range(5):
        await process_frame
    screen.call("_open_player_building",SectMapPresentation.DEST_ALCHEMY_HALL)
    for i in range(5):
        await process_frame
    var returned := screen.find_child("AlchemyPilotChooseRecipe",true,false) as Button
    var returned_panel := screen.find_child("BuildingOperationPanel",true,false) as Control
    if returned == null or returned_panel == null or returned.theme != cj_theme or returned_panel.get_theme_stylebox("panel") != cj_shell:
        return _fail("CJ13 Celestial roundtrip cache/skin restore failed")
    if not await _capture(out.path_join("04c_cj13_celestial_return.png")):
        return false
    print("CJ13_PROFILE_ROUNDTRIP_PASS: native frame, cache, states, sizes, audio binding")
    return true

func _capture_ui_foundation(out: String) -> bool:
    # Real rendered native scene is mandatory, not merely imported artwork.
    var world := screen.get("iso_world") as SectIsometricWorldV1
    if world == null or not world.imperial_native_active:
        return _fail("Foundation canonical MAP01 native inactive; fallback forbidden")
    if not world.imperial_space.living_source_ready or not world.imperial_space.mining_r61_active:
        return _fail("Foundation canonical MAP01 living/mining source not active")
    var deadline := Time.get_ticks_msec()+30000
    while not world.imperial_native_draw_logged and Time.get_ticks_msec()<deadline:
        await process_frame
    if not world.imperial_native_active or not world.imperial_native_draw_logged:
        return _fail("Foundation canonical MAP01 native draw not observed")
    var proof := FileAccess.open(out.path_join("map-runtime-proof.json"),FileAccess.WRITE)
    if proof == null:
        return _fail("Foundation cannot record canonical map identity")
    proof.store_string(JSON.stringify({"imperial_native_active":world.imperial_native_active,"imperial_native_draw_logged":world.imperial_native_draw_logged,"living_source_ready":world.imperial_space.living_source_ready,"mining_r61_active":world.imperial_space.mining_r61_active,"native_manifest_sha256":FileAccess.get_sha256("res://art/map01/imperial_native/manifest.json"),"living_manifest_sha256":FileAccess.get_sha256("res://art/map01/imperial_native/living/complete_manifest.json")}))
    proof.close()
    print("FOUNDATION_CANONICAL_MAP_DRAWN")
    var bar := screen.get_node_or_null("PlayerBottomBar") as Control
    if bar == null:
        return _fail("Foundation navigation missing")
    var buttons: Array[Button] = []
    for child in bar.get_children():
        if child is Button:
            buttons.append(child as Button)
    if buttons.size() != 5:
        return _fail("Foundation requires five canonical routes")
    var previous_right := 0.0
    for button in buttons:
        var rect := button.get_global_rect()
        if rect.position.x < previous_right or rect.end.x > 1280.0 or rect.size.y < 44.0 or button.icon == null:
            return _fail("Foundation navigation bounds/icon: "+button.text)
        previous_right = rect.end.x
    var resource := screen.get("resource_label") as Label
    var time := screen.get("time_label") as Label
    if resource == null or time == null:
        return _fail("Foundation live HUD labels missing")
    var top := resource.get_parent() as Control
    if top == null or not top.get_global_rect().encloses(resource.get_global_rect()) or time.get_global_rect().intersects(resource.get_global_rect()):
        return _fail("Foundation live status outside HUD or overlaps clock: top=%s clock=%s status=%s" % [str(top.get_global_rect()) if top!=null else "missing",str(time.get_global_rect()),str(resource.get_global_rect())])
    if not await _capture(out.path_join("00_foundation_map.png")):
        return false
    if not world.imperial_native_active or not world.imperial_native_draw_logged:
        return _fail("Foundation canonical map lost during capture")
    await _v9_click_roof(buttons[1])
    for i in range(5):
        await process_frame
    var profile := screen.find_child("DiscipleDeepScreen",true,false) as Control
    if profile == null or not profile.is_visible_in_tree():
        return _fail("Foundation disciple click did not open real profile")
    if not await _capture(out.path_join("01_foundation_disciple.png")):
        return false
    screen.call("_close_top_management_screen")
    screen.call("_bottom_action","home")
    for i in range(5):
        await process_frame
    await _v9_click_roof(buttons[2])
    for i in range(5):
        await process_frame
    if StringName(screen.get("selected_building")) != SectMapPresentation.DEST_WAREHOUSE or not bool(screen.call("_building_operation_is_open")):
        return _fail("Foundation warehouse click did not open actual inventory")
    if not await _capture(out.path_join("02_foundation_warehouse.png")):
        return false
    screen.call("_close_top_management_screen")
    screen.call("_bottom_action","home")
    for i in range(5):
        await process_frame
    screen.call("_open_player_building",SectMapPresentation.DEST_ALCHEMY_HALL)
    for i in range(5):
        await process_frame
    var alchemy_panel := screen.find_child("BuildingOperationPanel",true,false) as Control
    var recipe_button := screen.find_child("AlchemyPilotChooseRecipe",true,false) as Button
    if alchemy_panel == null or not alchemy_panel.is_visible_in_tree() or recipe_button == null or not recipe_button.is_visible_in_tree():
        return _fail("Alchemy Golden Pilot: real built facility and recipe action required")
    if OS.get_environment("TMB_ALCHEMY_UI_DIRECTION") == "celestial":
        if not OS.is_debug_build() or recipe_button.theme_type_variation != &"CJNativePrimary":
            return _fail("CJ06 requested but native Celestial primary theme is not active")
        if not alchemy_panel.get_theme_stylebox("panel") is StyleBoxTexture:
            return _fail("CJ06 requested but native jade raster frame is not active")
        print("CJ06_CELESTIAL_NATIVE_ACTIVE shell=%s recipe=%s" % [str(alchemy_panel.size),str(recipe_button.size)])
    if not await _capture(out.path_join("04_foundation_alchemy_overview.png")):
        return false
    if OS.get_environment("TMB_CJ13_PROFILE_REVIEW") == "1":
        if not await _cj13_profile_roundtrip(out,alchemy_panel,recipe_button):
            return false
        recipe_button = screen.find_child("AlchemyPilotChooseRecipe",true,false) as Button
        if recipe_button == null or not recipe_button.is_visible_in_tree():
            return _fail("CJ13 Celestial recipe action missing after roundtrip")
    await _v9_click_roof(recipe_button)
    for i in range(5):
        await process_frame
    if int(screen.get("_facility_tab_index")) != 1 or str(screen.get("_facility_action_section")) != "production":
        return _fail("Alchemy Golden Pilot: recipe action did not open native production controls")
    if not await _capture(out.path_join("05_foundation_alchemy_recipe.png")):
        return false
    screen.call("_close_top_management_screen")
    screen.call("_bottom_action","home")
    for i in range(5):
        await process_frame
    await _v9_click_roof(buttons[4])
    for i in range(5):
        await process_frame
    var picker := screen.get("pve_party_picker_shade") as Control
    if picker == null or not picker.is_visible_in_tree():
        return _fail("Foundation hunt click did not open actual party picker")
    if not await _capture(out.path_join("03_foundation_hunt.png")):
        return false
    print("UI FOUNDATION native starter: map, disciple, warehouse, hunt routes PASS; world and Web not tested")
    return true

func _capture_ui_audit(out: String,state: SimulationState) -> bool:
    if not await _capture(out.path_join("ux01_map.png")):
        return false
    if not await _capture_all_facilities(out,false):
        return false
    screen.call("_close_top_management_screen")
    await process_frame
    screen.call("_bottom_action","home")
    await process_frame
    if not await _capture_full_hall(out):
        return false
    screen.call("_enter_build_mode")
    await process_frame
    var build: Control = screen.get("build_mode_panel") as Control
    if build == null or not build.is_visible_in_tree():
        return _fail("UX04 actual build mode is not visible")
    for key in ["BuildCatalogResidence","BuildModeOpenHall","ConfirmMapConstruction","CancelMapConstruction"]:
        var action := build.get_node_or_null(key) as Button
        if action == null or not action.get_theme_stylebox("normal") is StyleBoxFlat or not action.clip_text:
            return _fail("FG08 construction action still uses compressed decorative skin: "+key)
    if not await _capture(out.path_join("ux04_construction.png")):
        return false
    screen.call("_leave_build_mode",true)
    screen.call("_bottom_action","home")
    await process_frame
    var ids: Array = state.disciples.keys()
    ids.sort()
    if ids.is_empty():
        return _fail("UX audit requires a real starter disciple")
    var actor_id := StringName(ids[0])
    var tabs: Array[String] = ["Tổng Quan","Thuộc tính","Công pháp","Trang bị","Hành Trang","Huyết Mạch","Thể Chất","Quan hệ"]
    for index in range(tabs.size()):
        screen.call("_open_disciple_deep_screen",actor_id,tabs[index])
        await process_frame
        var panel := screen.find_child("DiscipleDeepScreen",true,false) as Control
        if panel == null or not panel.is_visible_in_tree() or str(screen.get("disciple_profile_active_tab_name")) != tabs[index]:
            return _fail("UX06-09 actual profile tab not visible: "+tabs[index])
        if not _fg_profile_bounds(panel):
            return false
        if not await _capture(out.path_join("ux06_09_profile_%02d.png" % index)):
            return false
    # IR01 visual evidence only: open the actual profile entry and use its
    # read-only selectors. The prior eight FG05 raster tabs remain unchanged.
    var profession_open := screen.find_child("IR01ProfessionOpen",true,false) as Button
    if profession_open == null or not profession_open.is_visible_in_tree():
        return _fail("IR01 profession profile entry unavailable")
    profession_open.pressed.emit()
    await process_frame
    await process_frame
    var ir01_panel := screen.find_child("DiscipleDeepScreen",true,false) as Control
    if ir01_panel == null or not _fg_profile_bounds(ir01_panel):
        return false
    var ir01_roles: Array[String] = ["mining","forestry","herbalism","alchemy","forging","logistics","talisman","formation"]
    for role_id in ir01_roles:
        var role_button := screen.find_child("IR01Role_"+role_id,true,false) as Button
        if role_button == null or not role_button.is_visible_in_tree():
            return _fail("IR01 missing actual role selector: "+role_id)
        role_button.pressed.emit()
        await process_frame
        var ir01_scroll := screen.find_child("DiscipleTabContentScroll",true,false) as ScrollContainer
        if ir01_scroll == null:
            return _fail("IR01 profile scroll missing")
        ir01_scroll.scroll_vertical = 0
        await process_frame
        if not _fg_profile_bounds(ir01_panel):
            return false
        if not await _capture(out.path_join("ir01_"+role_id+"_1280x720.png")):
            return false
    var merchant_role := screen.find_child("IR01Role_logistics",true,false) as Button
    if merchant_role == null:
        return _fail("IR01 merchant view unavailable")
    merchant_role.pressed.emit()
    await process_frame
    var held_node := screen.find_child("IR01Node_GT-02",true,false) as Button
    if held_node == null:
        return _fail("IR01 reference detail unavailable")
    held_node.pressed.emit()
    await process_frame
    var detail_scroll := screen.find_child("IR01DetailScroll",true,false) as ScrollContainer
    if detail_scroll == null:
        return _fail("IR01 independent detail scroll unavailable")
    # The selected title and status remain pinned while the explanation scrolls.
    var pinned_rail := ir01_panel.find_child("IR01FixedRoleRail",true,false) as Control
    var pinned_nodes := ir01_panel.find_child("IR01FixedNodeRail",true,false) as Control
    if pinned_rail == null or pinned_nodes == null:
        return _fail("IR01 pinned rails unavailable")
    var rail_before := pinned_rail.get_global_rect()
    var nodes_before := pinned_nodes.get_global_rect()
    detail_scroll.scroll_vertical = int(detail_scroll.get_v_scroll_bar().max_value)
    await process_frame
    if pinned_rail.get_global_rect() != rail_before or pinned_nodes.get_global_rect() != nodes_before:
        return _fail("IR01 detail scrolling moved fixed rails")
    detail_scroll.scroll_vertical = 0
    await process_frame
    if not _fg_profile_bounds(ir01_panel):
        return false
    if not await _capture(out.path_join("ir01_merchant_hold_detail_1280x720.png")):
        return false
    screen.call("_bottom_action","home")
    await process_frame
    screen.call("_aschar_open_school_skills",actor_id)
    await process_frame
    var school := screen.find_child("SectSchoolSkillsScreenV1",true,false) as Control
    if school == null or not school.is_visible_in_tree():
        return _fail("UX08 actual school skills screen not visible")
    var school_tabs: Array[String] = ["SchoolBasicSkillTab","SchoolV63SkillTab","SchoolTechniqueTab"]
    for key in school_tabs:
        var tab := school.find_child(key,true,false) as Button
        if tab == null or tab.icon == null or tab.tooltip_text.is_empty():
            return _fail("FG07 school raster tab missing: "+key)
    var skill_scroll := school.find_child("SchoolSkillScroll",true,false) as ScrollContainer
    if skill_scroll == null or skill_scroll.size.x < 560.0:
        return _fail("FG07 school skill reading width not expanded")
    if not await _capture(out.path_join("ux08_school.png")):
        return false
    var advanced := school.find_child("SchoolV63SkillTab",true,false) as Button
    advanced.pressed.emit()
    await process_frame
    if not await _capture(out.path_join("ux08_school_branch.png")):
        return false
    var method := school.find_child("SchoolTechniqueTab",true,false) as Button
    method.pressed.emit()
    await process_frame
    if not await _capture(out.path_join("ux08_school_method.png")):
        return false
    screen.call("_bottom_action","home")
    await process_frame
    screen.call("_open_pve_party_picker")
    await process_frame
    var picker := screen.get("pve_party_picker_shade") as Control
    if picker == null or not picker.is_visible_in_tree():
        return _fail("UX10 actual PvE party picker not visible")
    var party_grid := picker.find_child("PvePartyEligibleList",true,false) as GridContainer
    if party_grid == null or party_grid.columns != 3:
        return _fail("FG07 actual party roster must use three columns")
    for member in party_grid.get_children():
        if member is CheckBox:
            if member.find_child("FG07PartyHP",true,false) == null or member.tooltip_text.is_empty():
                return _fail("FG07 live member HP or tooltip missing: "+str(member.name))
    if not await _capture(out.path_join("ux10_pve_party.png")):
        return false
    screen.call("_open_pve_result_history")
    await process_frame
    var history := screen.get("pve_party_picker_history_panel") as Control
    if history == null or not history.is_visible_in_tree():
        return _fail("UX10 actual PvE result history not visible")
    if not await _capture(out.path_join("ux10_pve_history.png")):
        return false
    screen.call("_close_top_management_screen")
    screen.call("_close_pve_party_picker")
    screen.call("_bottom_action","home")
    await process_frame
    var help := screen.find_child("OneGamePlaybookButton",true,false) as Button
    if help == null or not help.is_visible_in_tree():
        return _fail("UX12 actual playbook entry not visible")
    help.pressed.emit()
    await process_frame
    var playbook := screen.find_child("OneGamePlaybook",true,false) as Control
    if playbook == null or not playbook.is_visible_in_tree():
        return _fail("UX12 actual playbook not visible")
    if not await _capture(out.path_join("ux12_playbook.png")):
        return false
    var manifest := FileAccess.open(out.path_join("ux_audit_manifest.json"),FileAccess.WRITE)
    if manifest == null:
        return _fail("Cannot write UX audit manifest")
    manifest.store_string(JSON.stringify({"fixture":"isolated starter Save","viewport":[1280,720],"captured_routes":["UX01 map","UX02 facilities","UX03 warehouse","UX04 construction","UX05 hall and recruitment","UX06 profile","IR01 eight profession views and merchant HOLD detail","UX07 cultivation","UX08 school","UX09 equipment and inventory","UX10 picker and history","UX12 playbook"],"not_exercised":["UX11 live combat","full-data density","device input"],"aesthetic_acceptance":"pending human review"}, "\t"))
    manifest.close()
    # The existing isolated audit runs the vertical slice once, last.
    # Actual commands and settlement owners only, no fake jobs or stock.
    return await _capture_new_profession_slice(out,state)

# This is a controlled isolated fixture, not earned play or a realtime
# player save. Only native owners may admit and settle work. Stop wall
# timers and advance to each admitted job's frozen finish tick once.
# IR03–IR05 only. Prior IR02 and basic refinement receipts remain historical
# evidence, not a requirement to re-run those jobs. Native admissions may
# refuse; record the actual reason. Only isolated test clock is advanced.
func _profession_capture_site(out: String, destination: StringName, site: BuildingState, name: String) -> bool:
    screen.call("_open_player_building",destination,site.id)
    screen.call("_facility_set_tab",0)
    await process_frame
    await process_frame
    return await _capture(out.path_join("profession_"+name+".png"))

func _profession_plot(system: BuildingSystem,state: SimulationState,site: BuildingState,id: String) -> Dictionary:
    for raw in system.spirit_field_plots(state,site):
        if raw is Dictionary and str(raw.get("plot_id",""))==id:
            return raw
    return {}

func _profession_receipt_delta(state: SimulationState,receipt: Dictionary,before: Dictionary) -> Dictionary:
    var wh := WarehouseSystem.new()
    var delivery: Dictionary = receipt.get("delivery",{})
    var outputs: Dictionary = delivery.get("outputs_v3",delivery.get("outputs",{}))
    var delta: Dictionary = {}
    for key in outputs:
        if not before.has(str(key)):
            delta[key] = {"delivered":int(outputs[key]),"delta":"not_snapshotted"}
            continue
        var actual := wh.v3_quantity(state,StringName(key))-int(before[key])
        delta[key] = {"delivered":int(outputs[key]),"delta":actual,"match":actual==int(outputs[key])}
    return delta

func _profession_deltas_match(delta: Dictionary) -> bool:
    if delta.is_empty():
        return false
    for raw in delta.values():
        if not bool(raw.get("match",false)):
            return false
    return true

func _profession_snapshot(state: SimulationState,ids: Array) -> Dictionary:
    var wh := WarehouseSystem.new()
    var values: Dictionary = {}
    for key in ids:
        values[str(key)] = wh.v3_quantity(state,StringName(key))
    return values

func _capture_new_profession_slice(out: String,state: SimulationState) -> bool:
    for timer_name in ["runtime_poll_timer","autosave_timer"]:
        var timer := screen.get(timer_name) as Timer
        if timer != null:
            timer.stop()
    screen.call("_close_top_management_screen")
    var system := BuildingSystem.new()
    var wf := WorkforceSystem.new()
    var wh := WarehouseSystem.new()
    var proof: Dictionary = {"fixture":"isolated starter, native commands, frozen finish ticks, no grants","earned_acceptance":false,"source_sha":OS.get_environment("GITHUB_SHA"),"IR02":"retained CI50647887413, not repeated"}
    var field := system.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    var field_result: Dictionary = {"status":"no_site"}
    proof["IR03"] = field_result
    var gardener: DiscipleState = null
    if field != null:
        gardener = _golden_slice_worker(state,field)
        field_result["status"] = "no_worker"
        if gardener != null:
            var sow := wf.perform_work(state,gardener,WorkforceSystem.PROF_HERBALISM)
            field_result["sow"] = sow
            field_result["status"] = "sowing_blocked"
            if bool(sow.get("ok",false)) and str(sow.get("work_kind",""))=="start_crop":
                var plot_id := str(sow.get("plot_id",""))
                var plot := _profession_plot(system,state,field,plot_id)
                if int(plot.get("v3_field_schema",0))==3:
                    if not await _profession_capture_site(out,SectMapPresentation.DEST_SPIRIT_FIELD,field,"field_sowing"):
                        return false
                    state.tick = maxi(state.tick,int(plot["finish_tick"]))
                    system._process_spirit_field_plots(state,field)
                    plot = _profession_plot(system,state,field,plot_id)
                    if str(plot.get("r9_phase",""))=="grow":
                        if not await _profession_capture_site(out,SectMapPresentation.DEST_SPIRIT_FIELD,field,"field_growing"):
                            return false
                        state.tick = maxi(state.tick,int(plot["finish_tick"]))
                        system._process_spirit_field_plots(state,field)
                        plot = _profession_plot(system,state,field,plot_id)
                    field_result["status"] = "harvest_not_ready"
                    if str(plot.get("r9_phase",""))=="ready":
                        var harvest := wf.perform_work(state,gardener,WorkforceSystem.PROF_HERBALISM)
                        field_result["harvest"] = harvest
                        field_result["status"] = "harvest_blocked"
                        if bool(harvest.get("ok",false)) and str(harvest.get("plot_id",""))==plot_id:
                            plot = _profession_plot(system,state,field,plot_id)
                            var receipt_id := "wage:"+str(plot.get("economy_a_wage_job_id",""))
                            var before: Dictionary = {}
                            # Snapshot warehouse quantities by known registry key;
                            # any newly created resource absent here starts at zero.
                            var crop := StringName(plot.get("crop_id",""))
                            var registry := SpiritCropRegistry.new()
                            var resource := registry.output_resource_id(crop)
                            var candidates: Array = [resource]
                            for key in ResourceRegistry.V3_SPECIAL_HERBS:
                                candidates.append(StringName(key))
                            # Snapshot every registered grade, before settlement.
                            for base in candidates.duplicate():
                                for grade in range(1,5):
                                    var graded := ResourceRegistry.v3_crop_grade_id(StringName(base),grade)
                                    if graded != &"" and not candidates.has(graded):
                                        candidates.append(graded)
                            before = _profession_snapshot(state,candidates)
                            if not await _profession_capture_site(out,SectMapPresentation.DEST_SPIRIT_FIELD,field,"field_harvest"):
                                return false
                            screen.call("_seed_map_worksite_receipts")
                            state.tick = maxi(state.tick,int(plot["finish_tick"]))
                            system._process_spirit_field_plots(state,field)
                            var receipt: Dictionary = state.sect.economy_a_receipts.get(receipt_id,{})
                            field_result["receipt"] = receipt
                            field_result["stock_delta"] = _profession_receipt_delta(state,receipt,before)
                            field_result["status"] = "settled" if _profession_deltas_match(field_result["stock_delta"]) else "settlement_not_proven"
                            screen.call("_refresh_map_worksite_cues")
                            screen.call("_refresh_building_operation_content")
                            if field_result["status"] == "settled":
                                field_result["frames"] = await _golden_slice_frames(out,"ir03_harvest",24)
                            if not await _capture(out.path_join("profession_field_after.png")):
                                return false
                else:
                    field_result["status"] = "not_exact_v3_plot"
    var hall := system.primary_building(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    var alchemy: Dictionary = {"status":"no_site"}
    proof["IR04"] = alchemy
    if hall==null:
        alchemy["construction"] = system.build_paid_production_annex(state,BuildingSystem.TYPE_ALCHEMY_HALL,"ir04-native-audit")
        hall = system.primary_building(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    if hall!=null:
        var worker := _golden_slice_worker(state,hall)
        if worker==null and gardener!=null and R24EarnedGear._available(state,gardener):
            if wf.assign_group(state,gardener.id,hall.worker_group_id) and wf.assign_worksite(state,gardener.id,hall.id) and system.active_worker_ids(state,hall).has(gardener.id):
                worker = gardener
        alchemy["status"] = "no_worker"
        if worker!=null:
            var order := wf.perform_work(state,worker,WorkforceSystem.PROF_ALCHEMY)
            alchemy["admission"] = order
            alchemy["status"] = "admission_blocked"
            var job: Dictionary = order.get("job",{})
            if bool(order.get("ok",false)) and int(job.get("unit_schema",0))==3:
                var product := StringName(job["output_resource_id"])
                var variants: Array = [product]
                var parsed := MedicineCatalogueV2.parse_item(product)
                if not parsed.is_empty():
                    for grade in range(1,5):
                        var variant := MedicineCatalogueV2.item_id(str(parsed["family"]),int(parsed["realm"]),grade)
                        if not variants.has(variant):
                            variants.append(variant)
                var before := _profession_snapshot(state,variants)
                if not await _profession_capture_site(out,SectMapPresentation.DEST_ALCHEMY_HALL,hall,"alchemy_active"):
                    return false
                screen.call("_seed_map_worksite_receipts")
                state.tick = maxi(state.tick,int(job["finish_tick"]))
                system._process_alchemy_jobs(state,hall)
                var receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(job["job_id"]),{})
                alchemy["receipt"] = receipt
                var delta := _profession_receipt_delta(state,receipt,before)
                var delivered := 0
                for row in delta.values():
                    delivered += int(row.get("delivered",0))
                alchemy["stock_delta"] = delta
                alchemy["delivered"] = delivered
                alchemy["status"] = "settled" if _profession_deltas_match(delta) and delivered==int(job["output_quantity"]) else "settlement_not_proven"
                screen.call("_refresh_map_worksite_cues")
                screen.call("_refresh_building_operation_content")
                if alchemy["status"] == "settled":
                    alchemy["frames"] = await _golden_slice_frames(out,"ir04_after",24)
                if not await _capture(out.path_join("profession_alchemy_after.png")):
                    return false
                # Real UI command on the isolated runtime owner; do not force
                # HP, EXP, satiety, or a gate to make a consumption succeed.
                alchemy["use_status"] = "not_proven"
                if alchemy["status"] == "settled":
                    for key in delta:
                        var pill := StringName(key)
                        var ids: Array = state.disciples.keys()
                        ids.sort()
                        for actor_id in ids:
                            var consumer: DiscipleState = state.disciples[actor_id]
                            if consumer.region_id != &"sect" or consumer.hp<=0.0 or not DiscipleRealmProgressV2.progression_ready(consumer) or B3PillSatietyV1.manual_use_is_activity_blocked(state,consumer,pill):
                                continue
                            var previous := wh.v3_quantity(state,pill)
                            if previous<=0:
                                continue
                            await screen.call("_sx01_use_pill_from_ui",consumer.id,pill)
                            alchemy["use_feedback"] = str(screen.get("building_management_feedback"))
                            if wh.v3_quantity(state,pill)==previous-1:
                                alchemy["use_status"] = "one_pill_consumed"
                                alchemy["consumer_id"] = str(consumer.id)
                                alchemy["consumed_id"] = str(pill)
                                break
                        if alchemy["use_status"] == "one_pill_consumed":
                            break
    var forge_result: Dictionary = {"status":"no_site"}
    proof["IR05"] = forge_result
    var forge := system.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if forge==null:
        for id in state.disciples:
            var builder: DiscipleState = state.disciples[id]
            if not R24EarnedGear._available(state,builder):
                continue
            var build := R24EarnedGear.start_build(state,builder.id)
            forge_result["construction"] = build
            if bool(build.get("ok",false)):
                forge = system.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
                if forge!=null:
                    state.tick = maxi(state.tick,int(build["finish_tick"]))
                    R24EarnedGear.process_site(state,forge)
                break
    if forge!=null and forge.status==BuildingSystem.STATUS_ACTIVE:
        var smith := _golden_slice_worker(state,forge)
        if smith==null:
            for id in state.disciples:
                var candidate: DiscipleState = state.disciples[id]
                if R24EarnedGear._available(state,candidate) and wf.assign_group(state,candidate.id,forge.worker_group_id) and wf.assign_worksite(state,candidate.id,forge.id) and system.active_worker_ids(state,forge).has(candidate.id):
                    smith = candidate
                    break
        forge_result["status"] = "no_worker"
        if smith!=null:
            var template := ""
            var catalog := R24EarnedGear.templates()
            var keys: Array = catalog.keys()
            keys.sort()
            var adapter = load(BuildingSystem.V3_DATA_SCRIPT)
            for key in keys:
                var row: Dictionary = catalog[key]
                if int(row.get("realm",0))==1 and str(row.get("slot",""))=="weapon" and adapter!=null and not adapter.gear_row(str(key)).is_empty():
                    template = str(key)
                    break
            forge_result["template_id"] = template
            var stages: Dictionary = {}
            forge_result["stages"] = stages
            for kind in ["research","learn","craft","v3_field_tool"]:
                var key := "tool:herbalism:r1" if kind=="v3_field_tool" else template
                if key.is_empty():
                    stages[kind] = {"status":"no_native_r1_weapon_template"}
                    continue
                var before_tool := wh.v3_quantity(state,&"tool:herbalism:r1")
                var order := R24EarnedGear.start_order(state,smith.id,key,kind)
                var stage: Dictionary = {"admission":order,"status":"blocked"}
                stages[kind] = stage
                if not bool(order.get("ok",false)):
                    continue
                if not await _profession_capture_site(out,SectMapPresentation.DEST_FORGE,forge,"forge_"+kind+"_active"):
                    return false
                screen.call("_seed_map_worksite_receipts")
                state.tick = maxi(state.tick,int(order["finish_tick"]))
                R24EarnedGear.process_site(state,forge)
                var id := str(order["job_id"])
                var terminal: Dictionary = forge.production_state.get("settled_jobs",{}).get(id,{})
                stage["terminal"] = terminal
                stage["receipt"] = state.sect.economy_a_receipts.get("wage:"+id,{})
                stage["status"] = "settled" if str(terminal.get("status",""))=="completed" else "not_proven"
                screen.call("_refresh_map_worksite_cues")
                screen.call("_refresh_building_operation_content")
                if not await _capture(out.path_join("profession_forge_"+kind+"_after.png")):
                    return false
                if kind=="craft" and stage["status"]=="settled":
                    var item_id := "r24_item:"+id
                    var item: Dictionary = state.sect.equipment_items.get(item_id,{})
                    stage["item_id"] = item_id
                    stage["item_valid"] = not item.is_empty() and R24EarnedGear.valid_item(item)
                    stage["frames"] = await _golden_slice_frames(out,"ir05_craft",24)
                    if bool(stage["item_valid"]):
                        stage["equipped"] = EquipmentSystem.new().manual_equip(state,smith.id,StringName(item_id),true)
                elif kind=="v3_field_tool" and stage["status"]=="settled":
                    stage["stock_delta"] = wh.v3_quantity(state,&"tool:herbalism:r1")-before_tool
                    stage["frames"] = await _golden_slice_frames(out,"ir05_tool",24)
                    if gardener!=null and R24EarnedGear._available(state,gardener):
                        stage["equip_tool"] = system.equip_v3_field_tool(state,gardener.id,1)
            forge_result["status"] = "stages_recorded"
    var file := FileAccess.open(out.path_join("profession_ir03_ir05.json"),FileAccess.WRITE)
    if file==null:
        return _fail("IR03–IR05 manifest unavailable")
    file.store_string(JSON.stringify(proof,"\t"))
    file.close()
    return true

func _golden_slice_worker(state: SimulationState, site: BuildingState) -> DiscipleState:
    var system := BuildingSystem.new()
    var workforce := WorkforceSystem.new()
    for id in system.active_worker_ids(state,site):
        var worker: DiscipleState = state.disciples.get(id)
        if worker != null and worker.hp > 0.0 and worker.injury_level == 0 and worker.region_id == &"sect" and worker.active_pve_encounter_id.is_empty() and not R24EarnedGear.worker_busy(state,worker.id) and system.active_resource_timer_for_worker(state,worker.id).is_empty():
            return worker
    # Use an unassigned founder only. Never tear a worker out of another
    # live job or change talent, level, cash, source, inventory or gate.
    for raw in state.disciples.values():
        var worker := raw as DiscipleState
        if worker == null or worker.work_group_id != &"" or worker.hp <= 0.0 or worker.injury_level != 0 or worker.region_id != &"sect" or not worker.active_pve_encounter_id.is_empty() or R24EarnedGear.worker_busy(state,worker.id) or not system.active_resource_timer_for_worker(state,worker.id).is_empty():
            continue
        if workforce.assign_group(state,worker.id,site.worker_group_id) and workforce.assign_worksite(state,worker.id,site.id) and system.active_worker_ids(state,site).has(worker.id):
            return worker
    return null

func _golden_slice_frames(out: String, key: String, count: int = 10) -> Array[Dictionary]:
    var frames: Array[Dictionary] = []
    var start := Time.get_ticks_msec()
    for index in range(count):
        if index > 0:
            await create_timer(0.065).timeout
        await RenderingServer.frame_post_draw
        var raster := root.get_texture().get_image()
        var filename := "golden_%s_%02d.png" % [key,index]
        if raster == null or raster.is_empty() or raster.get_size() != Vector2i(1280,720) or raster.save_png(out.path_join(filename)) != OK:
            break
        frames.append({"file":filename,"elapsed_msec":Time.get_ticks_msec()-start})
    return frames

func _capture_golden_production_slice(out: String,state: SimulationState) -> bool:
    for timer_name in ["runtime_poll_timer","autosave_timer"]:
        var timer := screen.get(timer_name) as Timer
        if timer != null:
            timer.stop()
    screen.call("_close_top_management_screen")
    screen.call("_bottom_action","home")
    await process_frame
    var system := BuildingSystem.new()
    var workforce := WorkforceSystem.new()
    var wh := WarehouseSystem.new()
    var proof: Dictionary = {"fixture":"isolated starter; controlled native settlement at frozen finish tick; no grant or unlock","viewport":[1280,720],"routes":{},"earned_acceptance":false}
    var last_delivered := &""
    for route in [[SectMapPresentation.DEST_MINE,BuildingSystem.TYPE_MINE,WorkforceSystem.PROF_MINING,"mine"],[SectMapPresentation.DEST_LINH_FOREST,BuildingSystem.TYPE_LINH_FOREST,WorkforceSystem.PROF_FORESTRY,"forest"]]:
        var key := str(route[3])
        var evidence: Dictionary = {"status":"not_admitted","frames":[]}
        proof["routes"][key] = evidence
        var site := system.primary_building(state,StringName(route[1]))
        if site == null:
            evidence["reason"] = "no_native_site"
            continue
        screen.call("_open_player_building",StringName(route[0]),site.id)
        screen.call("_facility_set_tab",0)
        await process_frame
        await process_frame
        var worker := _golden_slice_worker(state,site)
        if worker == null:
            evidence["reason"] = "no_eligible_unassigned_or_site_worker"
            continue
        evidence["worker_id"] = str(worker.id)
        var admitted := workforce.perform_work(state,worker,StringName(route[2]))
        evidence["admission"] = admitted
        var job := system.active_resource_timer_for_worker(state,worker.id)
        if not bool(admitted.get("ok",false)) or job.is_empty() or not job.has("v3_output_units"):
            evidence["reason"] = "native_admission_blocked_or_no_exact_v3_job"
            continue
        var job_id := str(job.get("job_id",""))
        var material := StringName(job.get("resource_id",""))
        var before := wh.v3_quantity(state,material)
        evidence["job_id"] = job_id
        evidence["material"] = str(material)
        evidence["warehouse_before"] = before
        evidence["expected_output_v3"] = int(job["v3_output_units"])
        screen.call("_refresh_building_operation_content")
        await process_frame
        if not await _capture(out.path_join("golden_"+key+"_active.png")):
            return false
        # Establish the actual pre-settlement presentation baseline once.
        screen.call("_refresh_map_worksite_cues")
        state.tick = maxi(state.tick,int(job["finish_tick"]))
        system._process_resource_timers(state,site)
        var receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+job_id,{})
        var delivered := int(receipt.get("delivery",{}).get("outputs_v3",{}).get(str(material),0))
        evidence["receipt"] = receipt
        evidence["warehouse_after"] = wh.v3_quantity(state,material)
        evidence["delivered_v3"] = delivered
        evidence["status"] = "settled" if delivered == int(job["v3_output_units"]) and int(evidence["warehouse_after"]) >= before+delivered else "settlement_not_proven"
        screen.call("_refresh_map_worksite_cues")
        screen.call("_refresh_building_operation_content")
        if evidence["status"] == "settled":
            last_delivered = material
            evidence["frames"] = await _golden_slice_frames(out,key+"_receipt")
            if evidence["frames"].size() != 10:
                return _fail("Golden slice actual receipt frame capture incomplete: "+key)
        if not await _capture(out.path_join("golden_"+key+"_after.png")):
            return false
    # Exercise the exact new navigation on the real controls. No fake
    # order, and no inferred success when the Forge has no eligible worker.
    if last_delivered != &"":
        var destination := SectMapPresentation.DEST_MINE if proof["routes"].get("mine",{}).get("material","") == str(last_delivered) else SectMapPresentation.DEST_LINH_FOREST
        screen.call("_open_player_building",destination)
        screen.call("_facility_set_tab",0)
        await process_frame
        await process_frame
        var stock := screen.find_child("IR02OpenWarehouse",true,false) as Button
        if stock != null and not stock.disabled:
            stock.pressed.emit()
            await process_frame
            await process_frame
            proof["warehouse_navigation"] = StringName(screen.get("selected_building")) == SectMapPresentation.DEST_WAREHOUSE
            if not await _capture(out.path_join("golden_warehouse.png")):
                return false
        screen.call("_open_player_building",destination)
        screen.call("_facility_set_tab",0)
        await process_frame
        await process_frame
        var forge_button := screen.find_child("IR02OpenForge",true,false) as Button
        if forge_button != null and not forge_button.disabled:
            forge_button.pressed.emit()
            await process_frame
            await process_frame
            proof["forge_navigation"] = StringName(screen.get("selected_building")) == SectMapPresentation.DEST_FORGE
            if not await _capture(out.path_join("golden_forge_entry.png")):
                return false
        if not await _golden_finish_forge(out,state,proof):
            return false
    var receipt_file := FileAccess.open(out.path_join("golden_production_slice.json"),FileAccess.WRITE)
    if receipt_file == null:
        return _fail("Golden slice manifest unavailable")
    receipt_file.store_string(JSON.stringify(proof,"\t"))
    receipt_file.close()
    return true

# Continue the same isolated fixture through paid native construction and
# both real R1 recipes. Never grant a site, profession XP, stock or flags.
# Retain actual blockers as blockers instead of asserting success.
func _golden_finish_forge(out: String,state: SimulationState,proof: Dictionary) -> bool:
    var system := BuildingSystem.new()
    var wh := WarehouseSystem.new()
    var workforce := WorkforceSystem.new()
    var construction: Dictionary = {"status":"not_admitted"}
    proof["construction"] = construction
    var results: Dictionary = {}
    proof["refinement_by_material"] = results
    var forge := system.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var builder: DiscipleState = null
    if forge == null:
        var ids: Array = state.disciples.keys()
        ids.sort()
        for id in ids:
            var candidate: DiscipleState = state.disciples[id]
            if R24EarnedGear._available(state,candidate):
                builder = candidate
                break
        if builder == null:
            construction["reason"] = "no_native_eligible_builder"
            return true
        construction["worker_id"] = str(builder.id)
        construction["before"] = {"linh_moc_v3":wh.v3_quantity(state,&"linh_moc"),"thanh_thiet_v3":wh.v3_quantity(state,&"thanh_thiet"),"spirit_stones":state.sect.spirit_stones}
        var admitted := R24EarnedGear.start_build(state,builder.id)
        construction["admission"] = admitted
        if not bool(admitted.get("ok",false)):
            construction["reason"] = str(admitted.get("reason","unknown"))
            return true
        forge = system.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
        if forge == null:
            return _fail("Golden forge native construction admission missing site")
        var job_id := "r24-forge-build:"+str(forge.id)
        construction["payment"] = state.sect.economy_a_receipts.get("capital:"+job_id,{})
        construction["after_payment"] = {"linh_moc_v3":wh.v3_quantity(state,&"linh_moc"),"thanh_thiet_v3":wh.v3_quantity(state,&"thanh_thiet"),"spirit_stones":state.sect.spirit_stones}
        screen.call("_open_player_building",SectMapPresentation.DEST_FORGE,forge.id)
        screen.call("_facility_set_tab",0)
        await process_frame
        await process_frame
        if not await _capture(out.path_join("golden_forge_construction.png")):
            return false
        state.tick = maxi(state.tick,int(admitted["finish_tick"]))
        R24EarnedGear.process_site(state,forge)
        var terminal: Dictionary = forge.production_state.get("settled_jobs",{}).get(job_id,{})
        construction["terminal"] = terminal
        var cost_before: Dictionary = construction["before"]
        var cost_after: Dictionary = construction["after_payment"]
        var cost_proven := int(cost_before["linh_moc_v3"])-int(cost_after["linh_moc_v3"]) == 800 and int(cost_before["thanh_thiet_v3"])-int(cost_after["thanh_thiet_v3"]) == 1000 and int(cost_before["spirit_stones"])-int(cost_after["spirit_stones"]) == 30 and int(construction["payment"].get("cost",-1)) == 30
        construction["status"] = "settled" if forge.status == BuildingSystem.STATUS_ACTIVE and str(terminal.get("status","")) == "completed" and cost_proven else "settlement_not_proven"
    else:
        construction["status"] = "existing_site" if forge.status == BuildingSystem.STATUS_ACTIVE else "existing_site_not_active"
    if forge.status != BuildingSystem.STATUS_ACTIVE or construction["status"] == "settlement_not_proven":
        return true
    screen.call("_open_player_building",SectMapPresentation.DEST_FORGE,forge.id)
    screen.call("_facility_set_tab",0)
    await process_frame
    await process_frame
    if not await _capture(out.path_join("golden_forge_built.png")):
        return false
    var smith: DiscipleState = null
    if builder != null and R24EarnedGear._available(state,builder):
        # Explicitly reassign an idle builder using the existing commands.
        # Native checks prevent moving workers with a live reserved job.
        if workforce.assign_group(state,builder.id,forge.worker_group_id) and workforce.assign_worksite(state,builder.id,forge.id) and system.active_worker_ids(state,forge).has(builder.id):
            smith = builder
    if smith == null:
        smith = _golden_slice_worker(state,forge)
    if smith == null or not R24EarnedGear._available(state,smith):
        proof["forge_worker_status"] = "no_native_eligible_worker"
        return true
    proof["forge_worker_status"] = "assigned"
    proof["forge_worker_id"] = str(smith.id)
    for base in [&"thanh_thiet",&"linh_moc"]:
        var key := str(base)
        var refined := StringName("refined:"+key)
        var evidence: Dictionary = {"status":"not_admitted","frames":[]}
        results[key] = evidence
        var before_raw := wh.v3_quantity(state,base)
        var before_product := wh.v3_quantity(state,refined)
        evidence["raw_before"] = before_raw
        evidence["product_before"] = before_product
        var order := R24EarnedGear.start_order(state,smith.id,str(refined),"v3_refine_material")
        evidence["admission"] = order
        if not bool(order.get("ok",false)):
            evidence["reason"] = str(order.get("reason","unknown"))
            continue
        var id := str(order.get("job_id",""))
        evidence["raw_after_admission"] = wh.v3_quantity(state,base)
        screen.call("_open_player_building",SectMapPresentation.DEST_FORGE,forge.id)
        screen.call("_facility_set_tab",0)
        await process_frame
        await process_frame
        if not await _capture(out.path_join("golden_refine_"+key+"_active.png")):
            return false
        screen.call("_refresh_map_worksite_cues")
        state.tick = maxi(state.tick,int(order["finish_tick"]))
        R24EarnedGear.process_site(state,forge)
        var terminal: Dictionary = forge.production_state.get("settled_jobs",{}).get(id,{})
        evidence["terminal"] = terminal
        evidence["wage_receipt"] = state.sect.economy_a_receipts.get("wage:"+id,{})
        evidence["product_after"] = wh.v3_quantity(state,refined)
        evidence["raw_after"] = wh.v3_quantity(state,base)
        var required := int(Dictionary(terminal.get("inputs_v3",{})).get(key,0))
        var delivered := int(Dictionary(terminal.get("outputs_v3",{})).get(str(refined),0))
        evidence["status"] = "settled" if str(terminal.get("status","")) == "completed" and required > 0 and delivered > 0 and before_raw-int(evidence["raw_after_admission"]) == required and int(evidence["raw_after"]) == int(evidence["raw_after_admission"]) and int(evidence["product_after"])-before_product == delivered else "settlement_not_proven"
        screen.call("_refresh_map_worksite_cues")
        screen.call("_refresh_building_operation_content")
        if evidence["status"] == "settled":
            evidence["frames"] = await _golden_slice_frames(out,"refine_"+key+"_receipt",24)
            if evidence["frames"].size() != 24:
                return _fail("Golden refinement actual receipt frames incomplete: "+key)
        if not await _capture(out.path_join("golden_refine_"+key+"_after.png")):
            return false
        if evidence["status"] == "settled":
            screen.call("_ir02_open_stock",refined)
            await process_frame
            await process_frame
            if not await _capture(out.path_join("golden_refine_"+key+"_warehouse.png")):
                return false
    proof["refinement"] = {"status":"settled_both" if results.get("thanh_thiet",{}).get("status","") == "settled" and results.get("linh_moc",{}).get("status","") == "settled" else "incomplete","materials":results.keys()}
    return true

# Actual native framebuffer sequence for the IR02 opening / source-card
# response. No fake production or manual receipt trigger. Existing audit only;
# measured frame times allow an honest offline movie of the actual motion.
func _ir02_capture_open_motion(out: String, route: String) -> bool:
    var frames: Array[Dictionary] = []
    var started := Time.get_ticks_msec()
    for index in range(12):
        if index > 0:
            await create_timer(0.055).timeout
        await RenderingServer.frame_post_draw
        var raster := root.get_texture().get_image()
        if raster == null or raster.is_empty() or raster.get_size() != Vector2i(1280,720):
            return _fail("IR02 native motion framebuffer missing: "+route)
        var filename := "ir02_%s_motion_%02d.png" % [route,index]
        var measured := Time.get_ticks_msec()-started
        if raster.save_png(out.path_join(filename)) != OK:
            return _fail("IR02 native motion frame save failed: "+filename)
        frames.append({"file":filename,"elapsed_msec":measured})
    var manifest := FileAccess.open(out.path_join("ir02_"+route+"_motion.json"),FileAccess.WRITE)
    if manifest == null:
        return _fail("IR02 native motion manifest unavailable: "+route)
    manifest.store_string(JSON.stringify({"route":route,"event":"actual facility open","viewport":[1280,720],"frames":frames,"settlement_tested":false,"fixture":"isolated native starter"}, "\t"))
    manifest.close()
    return true

func _capture_all_facilities(out: String, include_ir02_motion: bool = true) -> bool:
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
    var focus_alchemy: bool = OS.get_environment("TMB_FACILITIES_ONLY") == "1" and OS.get_environment("TMB_FACILITY_FOCUS") == "alchemy"
    if focus_alchemy:
        destinations = [[SectMapPresentation.DEST_ALCHEMY_HALL,"alchemy"]]
    for item in destinations:
        screen.call("_open_player_building",StringName(item[0]))
        if include_ir02_motion and str(item[1]) in ["mine","forest"] and OS.get_environment("TMB_UI_AUDIT") == "1":
            if not await _ir02_capture_open_motion(out,str(item[1])):
                return false
        for _i in range(3):
            await process_frame
        var panel := screen.find_child("BuildingOperationPanel",true,false) as Control
        if panel == null or not panel.is_visible_in_tree():
            return _fail("Facility is not visible: "+str(item[1]))
        if focus_alchemy:
            # The explicit Celestial composition intentionally has map margins.
            # Require its exact centered geometry; full-game routes below retain XL.
            if panel.size.distance_to(Vector2(1184,664)) > 2.0 or panel.position.distance_to(Vector2(48,28)) > 2.0 or not Rect2(Vector2.ZERO,Vector2(1280,720)).grow(1).encloses(panel.get_global_rect()):
                return _fail("Alchemy focused review wrong window rect: "+str(panel.get_global_rect()))
        elif panel.size.distance_to(Vector2(1280,720)) > 2.0:
            return _fail("Facility is not full-screen: "+str(item[1]))
        for tab_index in range(3):
            var button := panel.find_child("FacilityTab_%d" % tab_index,true,false) as Button
            if button == null:
                return _fail("Missing common facility tab: "+str(item[1]))
            if focus_alchemy and tab_index == 1:
                var recipe := screen.find_child("AlchemyPilotChooseRecipe",true,false) as Button
                if recipe == null or not recipe.is_visible_in_tree() or recipe.disabled:
                    return _fail("Alchemy focused review requires actual recipe button")
                await _v9_click_roof(recipe)
                for _frame in range(5):
                    await process_frame
                if int(screen.get("_facility_tab_index")) != 1 or str(screen.get("_facility_action_section")) != "production":
                    return _fail("Alchemy focused review recipe click did not open production")
            else:
                button.pressed.emit()
                await process_frame
            if focus_alchemy and tab_index == 0:
                var recipe := screen.find_child("AlchemyPilotChooseRecipe",true,false) as Button
                var title := screen.get("building_operation_title") as Label
                if recipe == null or not recipe.is_visible_in_tree() or recipe.theme_type_variation != &"CJNativePrimary" or not panel.get_theme_stylebox("panel") is StyleBoxTexture:
                    return _fail("Alchemy focused review: actual Celestial native theme missing")
                if title == null or title.get_theme_font("font").resource_path != "res://art/uiux/fonts/Charm-Bold.ttf":
                    return _fail("Alchemy focused review: approved Charm display font missing")
                for key in ["AlchemyMetricRail","AlchemyPilotWorkStatus","FacilityDashboardCrew","AlchemyPilotBatchStatus"]:
                    var component := panel.find_child(key,true,false) as Control
                    if component == null or not component.is_visible_in_tree() or not panel.get_global_rect().grow(1).encloses(component.get_global_rect()):
                        return _fail("Alchemy focused review missing or out-of-window component: "+key)
            if StringName(item[0]) in [SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_SPIRIT_FIELD] and tab_index == 1:
                var status_name := "MineUpgradeStatus" if StringName(item[0]) == SectMapPresentation.DEST_MINE else "UpgradeStatus_spirit_field_001"
                var upgrade_status := screen.find_child(status_name,true,false) as Label
                if upgrade_status == null or not upgrade_status.text.contains("có") or not upgrade_status.text.contains("cần"):
                    return _fail("Upgrade cost must label available stock and required amount in %s." % str(item[1]))
            if StringName(item[0]) == SectMapPresentation.DEST_WAREHOUSE and tab_index == 2 and OS.get_environment("TMB_UI_AUDIT") == "1":
                for _frame in range(2):
                    await process_frame
                if not _fg_warehouse_bounds(panel):
                    return false
            if tab_index == 0 and str(item[1]) in ["cultivation","training","medicine","gate"] and OS.get_environment("TMB_UI_AUDIT") == "1":
                var summary := panel.find_child("FG06UtilitySummary",true,false) as ScrollContainer
                if summary == null or not summary.is_visible_in_tree() or summary.get_child_count() != 1:
                    return _fail("FG06 actual utility overview missing: "+str(item[1]))
                if not Rect2(Vector2.ZERO,Vector2(1280,720)).grow(1).encloses(summary.get_global_rect()):
                    return _fail("FG06 utility summary outside viewport: "+str(item[1]))
            if not await _capture(out.path_join("facility_%s_%d.png" % [str(item[1]),tab_index])):
                return false
    if focus_alchemy:
        var world := screen.get("iso_world") as SectIsometricWorldV1
        var receipt := FileAccess.open(out.path_join("alchemy-review-scope.json"),FileAccess.WRITE)
        if receipt == null:
            return _fail("Alchemy focused review receipt unavailable")
        receipt.store_string(JSON.stringify({"scope":"native_facility_ui_review_only","canonical_map_acceptance":false,"web_acceptance":false,"save":"isolated starter fixture","map_native_active":world != null and world.imperial_native_active,"profile":"celestial","display_font":"Charm-Bold.ttf","viewport":[1280,720],"window_rect":[48,28,1184,664],"composition":"product-first","recipe_command":"production tab via actual pointer input","files":["facility_alchemy_0.png","facility_alchemy_1.png","facility_alchemy_2.png"]}))
        receipt.close()
        return true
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
            var bed_grid := full_screen.find_child("ResidenceBedSlots",true,false) as GridContainer
            if bed_grid == null or bed_grid.get_child_count() == 0:
                return _fail("FG06 actual residence bed grid missing")
            for bed in bed_grid.get_children():
                if bed is Control and (bed.tooltip_text.is_empty() or bed.find_child("CommercialRasterIcon",true,false) == null):
                    return _fail("FG06 residence bed lost exact state tooltip or raster: "+str(bed.name))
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
        if tab.icon == null or tab.tooltip_text.is_empty():
            return _fail("FG06 Hall raster navigation missing: %d" % index)
        if not Rect2(Vector2.ZERO,Vector2(1280,720)).grow(1).encloses(tab.get_global_rect()):
            return _fail("FG06 Hall navigation outside viewport: %d" % index)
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
    if back.size.x < 100.0 or not back.get_global_rect().has_point(Vector2(44,40)):
        return _fail("FG08 Hall return hitbox too narrow or moved outside physical browser target.")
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
    if not preview.tooltip_text.contains("Đang mặc:") or not preview.tooltip_text.contains("Sẽ mặc:"):
        return _fail("FG05 compact equipment comparison lost the exact full tooltip.")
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

# Run after the capture coroutine unwinds; free scene-owned viewports and
# drain rendered frames before quitting the strict GL process. Do not hide
# renderer errors or write back the disposable Save.
func _dispose_forge_capture(exit_code: int) -> void:
    if screen!=null and is_instance_valid(screen):
        for timer_name in ["runtime_poll_timer","autosave_timer"]:
            var timer: Timer=screen.get(timer_name) as Timer
            if timer!=null:
                timer.stop()
        var deadline: int=Time.get_ticks_msec()+6000
        while bool(screen.get("runtime_poll_pending")) and Time.get_ticks_msec()<deadline:
            await process_frame
        if bool(screen.get("runtime_poll_pending")):
            push_error("FORGE native teardown pending runtime save")
            exit_code=1
        screen.set("runtime_ready",false)
        if screen.has_method("_forge_close_room"):
            screen.call("_forge_close_room")
        screen.queue_free()
        screen=null
        for i in range(6):
            await process_frame
        await RenderingServer.frame_post_draw
        await process_frame
    _cleanup()
    print("FORGE NATIVE TEARDOWN DRAINED exit=",exit_code)
    quit(exit_code)

func _fail(message: String) -> bool:
    push_error("ECO07 VIRTUAL-GUI: "+message)
    if not OS.get_environment("TMB_FORGE_VISUAL_SOURCE").is_empty() and screen!=null and is_instance_valid(screen):
        if not forge_disposal_pending:
            forge_disposal_pending=true
            call_deferred("_dispose_forge_capture",1)
        return false
    if screen != null and is_instance_valid(screen):
        screen.set("runtime_ready",false)
        screen.queue_free()
    _cleanup()
    quit(1)
    return false
