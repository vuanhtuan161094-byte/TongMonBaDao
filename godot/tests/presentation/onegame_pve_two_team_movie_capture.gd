extends SceneTree
# Isolated native review: two genuine six-member parties, five actual camps.
# Historical 130-disciple QA seed ONLY; never read the canonical earned Save.
# No actor/stat/damage/loot injection, no teleport, no production feature activation.
const SEED_SAVE := "res://outputs/endgame_qa_20261026/gameplay/roster_130/endgame_capture_save_1792953798.json"
const PREFIX := "user://qa_pve_two_team_movie_"
const CAPTURE_FPS := 60
const FRAMES_PER_STEP := 15 # 0.25 seconds at 60 FPS
const PERF_PROBE := preload("res://tools/qa/pve_playable_perf_probe.gd")
var profile_count := 0
var captured_combat_steps := 0
var ui: Control
var runtime: LiveGameRuntimeV2
var state: SimulationState
var view: PveSectWorldViewV1
var encounter := ""
var path := ""
var out := ""
var ids: Array[String] = []
var team_a: Array[String] = []
var team_b: Array[String] = []
var seen_kills: Dictionary = {}
var route_rows: Array[Dictionary] = []
var roster: Array[Dictionary] = []
var simulated_seconds := 0
var error_reason := ""

func _init() -> void:
    call_deferred("_run")

func _write_report(status: String) -> void:
    if out.is_empty():
        return
    var f := FileAccess.open(out.path_join("two_team_route_receipt.json"),FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify({
            "status":status,"reason":error_reason,"seed_save":SEED_SAVE,
            "isolated_qa":true,"team_a":team_a,"team_b":team_b,
            "roster":roster,"requested_camps":5,"routes":route_rows,
            "simulated_seconds":simulated_seconds,"video_speed":1,"capture_fps":CAPTURE_FPS,
            "combat_steps":captured_combat_steps,"frames_per_combat_step":FRAMES_PER_STEP,"profile_count":profile_count,
            "unique_observed_kills":seen_kills.size(),"kill_receipts":seen_kills,
            "no_stat_spoofing":true,"no_teleport":true,"no_damage_injection":true,
            "production_save_untouched":true
        },"  "))
        f.close()

func _finish(status: String, code: int, reason: String = "") -> void:
    error_reason = reason
    _write_report(status)
    print("TWO_TEAM_PVE_REVIEW ",status," reason=",reason," camps=",route_rows.size()," kills=",seen_kills.size())
    if ui != null:
        for key in ["runtime_poll_timer","autosave_timer"]:
            var timer := ui.get(key) as Timer
            if timer != null:
                timer.stop()
        ui.set("runtime_ready",false)
        ui.queue_free()
    if path.begins_with(PREFIX):
        for suffix in ["",".tmp",".bak"]:
            if FileAccess.file_exists(path+suffix):
                DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
    quit(code)

func _session() -> HuntingPveRunV2:
    var restored: Dictionary = ui.call("_active_multicamp_session",encounter)
    if not bool(restored.get("ok",false)):
        return null
    return restored.get("session") as HuntingPveRunV2

func _living(session: HuntingPveRunV2, party: Array[String]) -> Array[String]:
    var result: Array[String] = []
    for id in party:
        var actor: Dictionary = session.battle.actors.get(id,{})
        if float(actor.get("hp",0.0)) > 0.0:
            result.append(id)
    return result

func _observe(session: HuntingPveRunV2) -> void:
    var ledger: Dictionary = session.camp_population.get("p0_kill_rewards",{})
    for value in ledger.values():
        var row: Dictionary = value
        var kill_id := str(row.get("kill_id",""))
        if not kill_id.is_empty() and not seen_kills.has(kill_id):
            seen_kills[kill_id] = {
                "slot":str(row.get("slot_id","")),"killer":str(row.get("killer_actor_id","")),
                "generation":int(row.get("generation",0)),"time":session.battle.now
            }

func _camp_count(session: HuntingPveRunV2, camp: int, team: Array[String]) -> int:
    var count := 0
    var centers: Array = session.camp_population.get("world_camp_positions",[])
    for id in _living(session,team):
        var actor: Dictionary = session.battle.actors[id]
        var pos: Vector2 = actor["position"]
        if PveDistributedWorldV1.zone_for_point(centers,pos) == camp:
            count += 1
    return count

func _camp_kills(camp: int) -> int:
    var prefix := PveMultiCampPopulationV1.camp_id(camp)+":"
    var count := 0
    for row in seen_kills.values():
        if str(row.get("slot","")).begins_with(prefix):
            count += 1
    return count

func _pending_moves(session: HuntingPveRunV2) -> int:
    var count := 0
    for id in _living(session,ids):
        if bool(session.battle.actors[id].get("move_order_active",false)):
            count += 1
    return count

func _camera(session: HuntingPveRunV2) -> void:
    var living := _living(session,ids)
    if living.is_empty():
        return
    var first: Vector2 = view.world.pve_render_positions.get(living[0],session.battle.actors[living[0]]["position"])
    var lo := SectIsometricWorldV1.project(first)
    var hi := lo
    for id in living:
        var at: Vector2 = view.world.pve_render_positions.get(id,session.battle.actors[id]["position"])
        var projected := SectIsometricWorldV1.project(at)
        lo = lo.min(projected)
        hi = hi.max(projected)
    var extent := hi-lo+Vector2(180.0,180.0)
    var zoom := clampf(minf(view.size.x/maxf(1.0,extent.x),view.size.y/maxf(1.0,extent.y)),PveSectWorldViewV1.MIN_ZOOM,1.25)
    var next_zoom := lerpf(view.camera_zoom,zoom,0.055)
    if absf(view.camera_zoom-next_zoom) > 0.001:
        view.camera_zoom = next_zoom
    var goal := SectIsometricWorldV1.inverse((lo+hi)*0.5)
    if view.camera_center.distance_to(goal) > 0.015:
        view.camera_center = view.camera_center.lerp(goal,0.08)

func _step_second() -> bool:
    var target := int(state.runtime_last_wall_unix)+1
    # Four existing authority steps, each displayed at the real cadence.
    for quarter in range(4):
        var before := _session()
        if before == null:
            error_reason = "hunt_ended_before_route_complete"
            return false
        var previous_time := before.battle.now
        var step := runtime.poll(target,-1,1)
        if not bool(step.get("ok",false)):
            error_reason = "runtime_poll_failed "+str(step)
            return false
        if bool(step.get("runtime_save_pending",false)):
            var saved: Dictionary = await runtime.wait_for_pending_save(self)
            if not bool(saved.get("ok",false)) or bool(saved.get("pending",false)):
                error_reason = "save_barrier_failed "+str(saved)
                return false
        var session := _session()
        if session == null:
            ui.call("_refresh_multicamp_hunt_panel")
            error_reason = "hunt_ended_before_route_complete"
            for frame in range(120):
                await process_frame
            return false
        if int(step.get("frames_run",0)) != 1 or not is_equal_approx(session.battle.now-previous_time,MapBattleV2.STEP_SECONDS):
            error_reason = "unexpected_authority_step "+str(step)
            return false
        captured_combat_steps += 1
        _observe(session)
        if quarter == 3:
            ui.call("_refresh_multicamp_hunt_panel")
        else:
            view.refresh_live_motion(session.battle,session.camp_population,ui.call("_b3_hunt_visual_rows",session.battle))
        for frame in range(FRAMES_PER_STEP):
            _camera(session)
            await process_frame
    simulated_seconds += 1
    return true

func _profile_live(options: Dictionary) -> void:
    # Real wall-clock GUI, with production timers; no MovieWriter.
    Engine.max_fps = CAPTURE_FPS
    var centers: Array = options["camp_positions"]
    var destination: Vector2 = centers[1]
    var started := Time.get_ticks_usec()
    var moved := PveP0CommandsV1.move(runtime.owner,ids,destination,"auto")
    var move_ms := float(Time.get_ticks_usec()-started)/1000.0
    started = Time.get_ticks_usec()
    var saved := HuntingPveRunV2.commit_owner(runtime.owner)
    var save_ms := float(Time.get_ticks_usec()-started)/1000.0
    print("TWO_TEAM_PROFILE_COMMAND ",JSON.stringify({"hunters":profile_count,"move_ms":move_ms,"save_ms":save_ms,"move_ok":bool(moved.get("ok",false)),"save_ok":bool(saved.get("ok",false))}))
    if not bool(moved.get("ok",false)) or not bool(saved.get("ok",false)):
        _finish("PROFILE_FAIL",1,"profile_command_or_save_failed")
        return
    state.runtime_last_wall_unix = int(Time.get_unix_time_from_system())
    state.runtime_unconsumed_wall_seconds = 0.0
    var probe: Node = PERF_PROBE.new()
    probe.call("configure",ui,out.path_join("runtime_frame_gaps.jsonl"),"hunters_%d"%profile_count,true)
    ui.add_child(probe)
    ui.set_process(true)
    view.follow_squad = true
    for key in ["runtime_poll_timer","autosave_timer"]:
        var timer := ui.get(key) as Timer
        if timer != null:
            timer.start()
    # Raster evidence outside the measured interval.
    await process_frame
    await RenderingServer.frame_post_draw
    if root.get_texture().get_image().save_png(out.path_join("fg03_profile_start.png")) != OK:
        _finish("PROFILE_FAIL",1,"start_screenshot_failed")
        return
    var profile_start := Time.get_ticks_usec()
    while Time.get_ticks_usec()-profile_start < 30000000:
        await process_frame
        var session := _session()
        if session == null:
            break
        _observe(session)
    for key in ["runtime_poll_timer","autosave_timer"]:
        var timer := ui.get(key) as Timer
        if timer != null:
            timer.stop()
    var deadline := Time.get_ticks_usec()+15000000
    while bool(ui.get("runtime_poll_pending")) and Time.get_ticks_usec() < deadline:
        await process_frame
    var completed := not bool(ui.get("runtime_poll_pending")) and not runtime.owner.runtime_write_blocked
    var live_seconds := float(Time.get_ticks_usec()-profile_start)/1000000.0
    var session := _session()
    await RenderingServer.frame_post_draw
    if root.get_texture().get_image().save_png(out.path_join("fg03_profile_end.png")) != OK:
        _finish("PROFILE_FAIL",1,"end_screenshot_failed")
        return
    var report := {"hunters":profile_count,"live_seconds":live_seconds,"command_move_ms":move_ms,"command_save_ms":save_ms,"renderer":RenderingServer.get_video_adapter_name(),"save_clear":completed,"battle_seconds":session.battle.now if session != null else -1.0}
    var f := FileAccess.open(out.path_join("profile_summary.json"),FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify(report,"  "))
        f.close()
    print("TWO_TEAM_PROFILE_SUMMARY ",JSON.stringify(report))
    probe.queue_free()
    await process_frame
    _finish("PROFILE_COMPLETE" if completed else "PROFILE_FAIL",0 if completed else 1,"" if completed else "runtime_save_still_pending")

func _run() -> void:
    if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().is_empty():
        _finish("FAIL",1,"real_display_and_evidence_directory_required")
        return
    profile_count = OS.get_environment("TMB_PVE_PROFILE_HUNTERS").to_int()
    if not [0,12,30].has(profile_count):
        _finish("FAIL",1,"invalid_profile_count")
        return
    out = str(OS.get_cmdline_user_args()[0])
    DirAccess.make_dir_recursive_absolute(out)
    root.size = Vector2i(1280,720)
    DisplayServer.window_set_size(Vector2i(1280,720))
    path = PREFIX+str(OS.get_process_id())+".json"
    var seed_state := SaveService.new().load_from_path(SEED_SAVE)
    if seed_state == null or seed_state.disciples.size() != 130:
        _finish("FAIL",1,"historical_QA_seed_did_not_validate")
        return
    seed_state.runtime_last_wall_unix = int(Time.get_unix_time_from_system())
    seed_state.runtime_unconsumed_wall_seconds = 0.0
    if SaveService.new().save_to_path(seed_state,path) != OK:
        _finish("FAIL",1,"cannot_stage_isolated_seed")
        return
    ProjectSettings.set_setting("runtime/live_save_path",path)
    var packed := load("res://scenes/p3/p3_2_landscape_sect.tscn") as PackedScene
    if packed == null:
        _finish("FAIL",1,"missing_canonical_main_scene")
        return
    ui = packed.instantiate() as Control
    paused = true
    root.add_child(ui)
    for key in ["runtime_poll_timer","autosave_timer"]:
        var timer := ui.get(key) as Timer
        if timer != null:
            timer.stop()
    paused = false
    await process_frame
    state = ui.get("state") as SimulationState
    runtime = ui.get("runtime_session") as LiveGameRuntimeV2
    if state == null or runtime == null or not bool(ui.get("runtime_ready")):
        _finish("FAIL",1,"canonical_runtime_not_ready")
        return
    var ranked: Array[Dictionary] = []
    for raw_id in state.disciples.keys():
        var id := str(raw_id)
        var member: DiscipleState = state.disciples[raw_id]
        if not DiscipleRealmProgressV2.progression_ready(member):
            continue
        if maxi(int(member.v2_realm_progress.get("cultivation",{}).get("realm",0)),int(member.v2_realm_progress.get("body",{}).get("realm",0))) != 1:
            continue
        if not bool(PveP0CommandsV1.build_members(state,[id]).get("ok",false)):
            continue
        var rating := float(ui.call("_multicamp_combat_rating",member))
        if is_finite(rating):
            ranked.append({"id":id,"rating":rating})
    ranked.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
        return str(a["id"]) < str(b["id"]) if is_equal_approx(float(a["rating"]),float(b["rating"])) else float(a["rating"]) > float(b["rating"]))
    var hunter_count := profile_count if profile_count > 0 else 12
    if ranked.size() < hunter_count:
        _finish("FAIL",1,"insufficient_eligible_R1_QA_disciples: "+str(ranked.size()))
        return
    var parties: Dictionary = {}
    var roles: Dictionary = {}
    var role_order := ["frontline","frontline","mage","healer","ranged","ranged"]
    for i in range(hunter_count):
        var id := str(ranked[i]["id"])
        var team := ("team_a" if i%2 == 0 else "team_b") if i < 12 else "team_%d"%int(i/6)
        ids.append(id)
        if team == "team_a":
            team_a.append(id)
        elif team == "team_b":
            team_b.append(id)
        parties[id] = team
        roles[id] = role_order[int(i/2) if i < 12 else i%6]
        var member: DiscipleState = state.disciples[StringName(id)]
        roster.append({"id":id,"name":member.display_name,"team":team,"role":roles[id],"rating":ranked[i]["rating"]})
    view = ui.get("b3_pve_world_view") as PveSectWorldViewV1
    if view == null:
        _finish("FAIL",1,"missing_real_PVE_view")
        return
    var options := view.get_open_world_options()
    if not bool(options.get("ok",false)):
        _finish("FAIL",1,"PVE_topology_unavailable "+str(options))
        return
    state.runtime_last_wall_unix = int(Time.get_unix_time_from_system())
    state.runtime_unconsumed_wall_seconds = 0.0
    encounter = "pve:qa_two_team_five_camp:%d:%d" % [state.seed,state.tick]
    var launched := PveP0CommandsV1.deploy(runtime.owner,encounter,20261207,ids,options,roles,parties)
    if not bool(launched.get("ok",false)):
        _finish("FAIL",1,"two_team_deploy_rejected "+str(launched))
        return
    if not bool(HuntingPveRunV2.commit_owner(runtime.owner).get("ok",false)):
        _finish("FAIL",1,"deployment_save_failed")
        return
    ui.call("_open_multicamp_panel",StringName(ids[0]),encounter)
    ui.set_process(false)
    for i in range(4):
        await process_frame
    var session := _session()
    if session == null or not view.is_visible_in_tree():
        _finish("FAIL",1,"live_hunt_panel_unavailable")
        return
    for id in ids:
        if str(session.battle.actors.get(id,{}).get("party_id","")) != str(parties[id]):
            _finish("FAIL",1,"party_identity_mismatch "+id)
            return
    if profile_count > 0:
        await _profile_live(options)
        return
    # Exactly one camera owner in review; keep the normal follow mode in game.
    view.follow_squad = false
    var centers: Array = options["camp_positions"]
    view.camera_center = centers[0]
    view.camera_zoom = 1.0
    ui.call("_refresh_multicamp_hunt_panel")
    for i in range(90):
        await process_frame
    var all_ok := true
    for camp in range(5):
        session = _session()
        if session == null:
            _finish("PARTIAL",1,"hunt_ended_before_camp_"+str(camp+1))
            return
        var living := _living(session,ids)
        if _living(session,team_a).is_empty() or _living(session,team_b).is_empty():
            _finish("PARTIAL",1,"one_team_no_longer_has_living_members")
            return
        var destination: Vector2 = centers[camp]
        var prior_kills := _camp_kills(camp)
        var row := {"camp":PveMultiCampPopulationV1.camp_id(camp),"start_second":simulated_seconds,
            "destination":[destination.x,destination.y],"ordered":living.duplicate(),"arrival_a":0,"arrival_b":0,
            "kills":0,"complete":false}
        route_rows.append(row)
        # A single command for the 12 selected actors reserves unique movement
        # slots across both independent party IDs, rather than overlapping two
        # separately allocated formations. All paths/attacks are engine-owned.
        var moved := PveP0CommandsV1.move(runtime.owner,living,destination,"auto")
        if not bool(moved.get("ok",false)) or not bool(HuntingPveRunV2.commit_owner(runtime.owner).get("ok",false)):
            _finish("PARTIAL",1,"real_move_or_save_failed "+str(moved))
            return
        var arrive_at := -1
        var combat_dwell := 0
        for second in range(105):
            if not await _step_second():
                _finish("PARTIAL",1,error_reason)
                return
            session = _session()
            var a := _camp_count(session,camp,team_a)
            var b := _camp_count(session,camp,team_b)
            row["arrival_a"] = maxi(int(row["arrival_a"]),a)
            row["arrival_b"] = maxi(int(row["arrival_b"]),b)
            row["kills"] = _camp_kills(camp)-prior_kills
            if a > 0 and b > 0 and _pending_moves(session) == 0:
                if arrive_at < 0:
                    arrive_at = simulated_seconds
                combat_dwell += 1
            if arrive_at >= 0 and combat_dwell >= 12 and int(row["kills"]) > 0:
                break
            if arrive_at >= 0 and combat_dwell >= 30:
                break
        row["end_second"] = simulated_seconds
        row["arrival_second"] = arrive_at
        row["living_a"] = _living(session,team_a).size()
        row["living_b"] = _living(session,team_b).size()
        row["complete"] = arrive_at >= 0 and int(row["kills"]) > 0
        all_ok = all_ok and bool(row["complete"])
        print("TWO_TEAM_CAMP ",JSON.stringify(row))
        _write_report("IN_PROGRESS")
        await RenderingServer.frame_post_draw
        var shot := root.get_texture().get_image()
        if shot != null:
            shot.save_png(out.path_join("camp_%02d.png" % (camp+1)))
    for i in range(120):
        await process_frame
    _finish("PASS" if all_ok else "PARTIAL",0 if all_ok else 1,"" if all_ok else "one_or_more_camps_lacked_confirmed_arrival_or_kill")
