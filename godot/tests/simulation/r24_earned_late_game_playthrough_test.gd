extends SceneTree

# Truthful earned-only ONE-SAVE longitudinal probe. Not a grant-based 30-realm
# fixture: every elapsed minute is consumed by the canonical LiveGameRuntime.
# Deliberately capped by wall-time and simulation-ticks; an unearned milestone
# MUST remain unaccepted, not be fabricated to make CI green.
const SAVE_PATH := "user://qa_r24_earned_late_game_one_save.json"
const START_WALL := 1814000000
const SEED := 20261205
const CHUNK_MINUTES := 60
const MAX_SIM_MINUTES := 28800
const WALL_BUDGET_MS := 150000
const GATE_RETRY_WINDOW_MINUTES := 720
const HUNT_SECONDS := 120
const HUNT_FRAME_SECONDS := 5

var runtime: LiveGameRuntimeV2
var state: SimulationState
var selected: StringName = &""
var gate_attempt := 0
var gates_passed := 0
var gates_failed := 0
var gate_block_reason := ""
var gate_block_started_tick := -1
var error_seen := false
var cold_reloads := 0
var milestones: Array = [1]
var samples: Array = []
var hunt_evidence: Dictionary = {}
var pill_policy_evidence: Dictionary = {}

func _init() -> void:
    call_deferred("_run")

func _abort(reason: String, detail: Variant = "") -> void:
    error_seen = true
    printerr("R24_EARNED_LATE_GAME_FAIL " + JSON.stringify({
        "reason":reason,"detail":str(detail),"tick":state.tick if state != null else -1
    }))
    quit(1)

func _clean() -> void:
    for suffix in ["",".bak",".tmp"]:
        var path: String = SAVE_PATH + str(suffix)
        if FileAccess.file_exists(path):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _cumulative_xp(actor: DiscipleState, track: String) -> float:
    var p: Dictionary = actor.v2_realm_progress[track]
    var realm := int(p["realm"])
    var floor_index := int(p["floor"])
    var result := float(p["xp"])
    for old_realm in range(1,realm):
        result += float(DiscipleProgressionBalanceV2.realm_total_xp(old_realm))
    for old_floor in range(1,floor_index):
        result += float(DiscipleProgressionBalanceV2.floor_cost(realm,old_floor))
    return result

func _snapshot() -> Dictionary:
    var actor: DiscipleState = state.disciples[selected]
    var p: Dictionary = actor.v2_realm_progress["cultivation"]
    var body: Dictionary = actor.v2_realm_progress["body"]
    var batches := 0
    for raw_building in state.buildings.values():
        if raw_building is BuildingState:
            batches += int(raw_building.metrics.get("production_batches",0))
    var warehouse := WarehouseSystem.new()
    return {
        "tick":state.tick,
        "actor":str(selected),
        "cultivation_realm":int(p["realm"]),
        "cultivation_floor":int(p["floor"]),
        "cultivation_xp":float(p["xp"]),
        "cultivation_cumulative_earned":_cumulative_xp(actor,"cultivation"),
        "body_realm":int(body["realm"]),
        "body_floor":int(body["floor"]),
        "body_cumulative_earned":_cumulative_xp(actor,"body"),
        "treasury":state.sect.spirit_stones,
        "actor_wallet":actor.spirit_stones,
        "ore":warehouse.quantity(state,&"thanh_thiet"),
        "wood":warehouse.quantity(state,&"linh_moc"),
        "herb":warehouse.quantity(state,&"thanh_linh_thao"),
        "legacy_tuvi_pills":warehouse.quantity(state,SX01PillPolicy.TQD),
        "daily_tuvi_pills_used":int(state.sect.sx01_pill_policy.get("auto_tu_khi_used",{}).get(str(selected),0)),
        "pve_receipts":state.sect.v2_pve_reward_claims.size(),
        "production_batches":batches,
        "roster":state.disciples.size(),
        "gate_attempts":gate_attempt,
        "gates_passed":gates_passed,
        "gates_failed":gates_failed
    }

func _probe_gate() -> bool:
    var actor: DiscipleState = state.disciples[selected]
    var p: Dictionary = actor.v2_realm_progress["cultivation"]
    if int(p["realm"]) >= 30 or int(p["floor"]) != 10:
        gate_block_reason = ""
        gate_block_started_tick = -1
        return true
    var required := float(DiscipleProgressionBalanceV2.floor_cost(int(p["realm"]),10))
    if float(p["xp"]) + 0.0000001 < required:
        gate_block_reason = ""
        gate_block_started_tick = -1
        return true
    var preview := CultivationGateV57.preview(state,selected)
    if not bool(preview.get("ok",false)):
        var reason := str(preview.get("reason","gate_preview_failed"))
        if reason != gate_block_reason:
            gate_block_reason = reason
            gate_block_started_tick = state.tick
        if state.tick-gate_block_started_tick >= GATE_RETRY_WINDOW_MINUTES:
            print("R24_EARNED_FIRST_BLOCKER " + JSON.stringify({
                "realm":int(p["realm"]),"reason":reason,
                "blocked_minutes":state.tick-gate_block_started_tick,
                "evidence":_snapshot()
            }))
            return false
        return true
    gate_block_reason = ""
    gate_block_started_tick = -1
    gate_attempt += 1
    var receipt_id := "qa_earned_gate_r%02d_a%03d" % [int(p["realm"]),gate_attempt]
    var result := CultivationGateV57.attempt(state,selected,receipt_id)
    if not bool(result.get("ok",false)):
        _abort("canonical_breakthrough_transaction_failed",result)
        return false
    if bool(result.get("success",false)):
        gates_passed += 1
        print("R24_EARNED_GATE_PASS "+JSON.stringify({
            "request":receipt_id,"realm":int(actor.v2_realm_progress["cultivation"]["realm"]),
            "tick":state.tick,"without_pill":true
        }))
    else:
        gates_failed += 1
        print("R24_EARNED_GATE_CHANCE_FAIL "+JSON.stringify({
            "request":receipt_id,"realm":int(p["realm"]),"tick":state.tick,
            "loss_is_canonical":true
        }))
    return true

func _cold_reopen(now_unix: int) -> bool:
    var before := _snapshot()
    var saved := runtime.save(now_unix)
    if not bool(saved.get("ok",false)):
        _abort("save_failed",saved)
        return false
    var reopened := LiveGameRuntimeV2.new()
    var loaded := reopened.start(SAVE_PATH,now_unix,SEED)
    if not bool(loaded.get("ok",false)) or not bool(loaded.get("loaded",false)):
        _abort("cold_reopen_failed",loaded)
        return false
    runtime = reopened
    state = runtime.state()
    var after := _snapshot()
    if before != after:
        _abort("cold_reload_changed_earned_state",{"before":before,"after":after})
        return false
    cold_reloads += 1
    return true


# Player-authored policy switches only. All warehouse medicine must first be
# manufactured with actual inputs, wages, time and site capacity.
func _enable_earned_farm_and_pills() -> bool:
    var economy := EconomySystem.new()
    var funded := economy.configure_v1(state,"r24_funded_jobs",true)
    if not bool(funded.get("ok",false)):
        _abort("player_funded_production_switch_failed",funded)
        return false
    if not WorkforceSystem.new().set_work_policy(state,WorkforceSystem.POLICY_PRODUCTION):
        _abort("production_policy_switch_failed")
        return false
    for key in ["recipe_mode","auto_tu_khi_per_day","target_tu_khi_dan",
            "target_hoi_xuan_dan","heal_hp_percent","auto_production",
            "auto_use_tu_khi_dan","auto_use_hoi_xuan_dan"]:
        var value: Variant
        match key:
            "recipe_mode": value = "demand"
            "auto_tu_khi_per_day": value = 20
            "target_tu_khi_dan": value = 120
            "target_hoi_xuan_dan": value = 24
            "heal_hp_percent": value = 75
            _: value = true
        var result := SX01PillPolicy.configure(state,key,value)
        if not bool(result.get("ok",false)):
            _abort("player_pill_policy_rejected",{"key":key,"reply":result})
            return false
    var prior := SX01PillPolicy.set_tuvi_priority(state,selected,true)
    if not bool(prior.get("ok",false)):
        _abort("player_tuvi_pill_priority_rejected",prior)
        return false
    pill_policy_evidence = {
        "target_tuvi_stock":120,"auto_tuvi_pills_per_day":20,
        "target_heal_stock":24,"heal_threshold_percent":75,
        "demand_recipe":true,"funded_jobs":true,
        "auto_production":true,"actual_use_requires_earned_stock":true
    }
    print("R24_EARNED_PILL_FARM_POLICY "+JSON.stringify(pill_policy_evidence))
    return true

# Player performs a paid residence build and recruits an actual candidate to
# make a distinct real hunter. Never create a combat actor from a QA fixture.
func _recruit_real_hunter() -> StringName:
    var sites := SectResidenceSiteV1.available_plots(state)
    if sites.is_empty():
        print("R24_EARNED_RECRUIT_BLOCKER "+JSON.stringify({
            "reason":"no_paid_residence_plot","tick":state.tick
        }))
        return &""
    var build := SectResidenceSystemV1.construct(
        state,"qa_paid_recruit_house",sites[0]
    )
    if not bool(build.get("ok",false)):
        print("R24_EARNED_RECRUIT_BLOCKER "+JSON.stringify(build))
        return &""
    var duration := SectResidenceSystemV1.construction_duration_ticks(2)
    var advanced := runtime.poll(START_WALL + duration*60,duration)
    if not bool(advanced.get("ok",false)) or int(advanced.get("steps_run",0)) != duration:
        _abort("paid_residence_clock_failed",advanced)
        return &""
    var candidates: Array = state.recruitment_candidates.keys()
    candidates.sort()
    if candidates.is_empty():
        print("R24_EARNED_RECRUIT_BLOCKER "+JSON.stringify({
            "reason":"no_authored_recruit_candidate","tick":state.tick
        }))
        return &""
    var id := StringName(str(candidates[0]))
    var recruited := RecruitmentSystem.new().accept_candidate(state,id)
    if not bool(recruited.get("ok",false)):
        print("R24_EARNED_RECRUIT_BLOCKER "+JSON.stringify(recruited))
        return &""
    print("R24_EARNED_REAL_RECRUIT "+JSON.stringify({
        "id":str(id),"paid_residence":str(build.get("building_id","")),
        "tick":state.tick,"real_v2":DiscipleRealmProgressV2.progression_ready(state.disciples[id])
    }))
    return id

# The real Combat V2 AI chooses movement and strikes. No direct HP0, synthetic
# loot, hand-injected damage, or artificial battle combat-stat overrides.
func _autonomous_hunt(hunter_id: StringName, start_wall: int) -> Dictionary:
    if hunter_id == &"":
        return {"ok":false,"reason":"no_earned_hunter","end_wall":start_wall}
    var navigation := SectIsometricWorldV1.pve_navigation_grid()
    var topology := PveOpenWorldTopologyV1.build(
        navigation,Vector2(SectIsometricWorldV1.PVE_SPAWN_CELL)+Vector2(0.5,0.5)
    )
    if not bool(topology.get("ok",false)):
        return {"ok":false,"reason":"source_a_topology_unavailable","end_wall":start_wall}
    var encounter := "qa_earned_natural_opening"
    var started := PveP0CommandsV1.deploy(
        runtime.owner,encounter,SEED,[str(hunter_id)],topology
    )
    if not bool(started.get("ok",false)):
        return {"ok":false,"reason":"pve_deploy_blocked","detail":started,"end_wall":start_wall}
    var wall := start_wall
    var started_kills := 0
    var last_kills := 0
    var frames := 0
    var stopped := "bounded_real_auto_combat"
    for index in range(int(HUNT_SECONDS/HUNT_FRAME_SECONDS)):
        wall += HUNT_FRAME_SECONDS
        var step := runtime.poll(wall)
        if not bool(step.get("ok",false)):
            return {"ok":false,"reason":"pve_runtime_poll_failed",
                "detail":step,"end_wall":wall}
        frames += int(step.get("frames_run",0))
        var active := HuntingPveRunV2.active_multicamp_id(state)
        if active.is_empty():
            stopped = "battle_terminal"
            break
        var current := HuntingPveRunV2.resume_active(state,active)
        if not bool(current.get("ok",false)):
            return {"ok":false,"reason":"pve_checkpoint_restore_failed",
                "detail":current,"end_wall":wall}
        var session: HuntingPveRunV2 = current["session"]
        last_kills = int(session.camp_population.get("world_total_kills",0))
        if int(session.battle._count_alive("disciple")) == 0:
            stopped = "all_hunters_downed"
            break
    if not HuntingPveRunV2.active_multicamp_id(state).is_empty():
        # This is the same explicit player "Return to sect" action.
        var ret := PveP0CommandsV1.return_one(runtime.owner,str(hunter_id))
        if not bool(ret.get("ok",false)):
            return {"ok":false,"reason":"manual_hunter_return_blocked",
                "detail":ret,"end_wall":wall}
        # A final legal combat frame settles the empty party / claim barrier.
        wall += HUNT_FRAME_SECONDS
        var last := runtime.poll(wall)
        if not bool(last.get("ok",false)):
            return {"ok":false,"reason":"pve_return_settlement_failed",
                "detail":last,"end_wall":wall}
        stopped = "explicit_player_retreat"
    var still_active := not HuntingPveRunV2.active_multicamp_id(state).is_empty()
    var saved := runtime.save(wall)
    return {
        "ok":bool(saved.get("ok",false)) and not still_active,
        "reason":"pve_world_still_active" if still_active else "completed",
        "end_wall":wall,"combat_frames":frames,
        "organic_kills":last_kills-started_kills,
        "outcome":stopped,
        "save_ok":bool(saved.get("ok",false)),
        "no_damage_injection":true
    }

func _run() -> void:
    if not SAVE_PATH.begins_with("user://qa_r24_earned_late_game_"):
        _abort("qa_namespace_invalid")
        return
    _clean()
    runtime = LiveGameRuntimeV2.new()
    var started := runtime.start(SAVE_PATH,START_WALL,SEED)
    if not bool(started.get("ok",false)) or not bool(started.get("created",false)):
        _abort("new_game_failed",started)
        return
    state = runtime.state()
    if state.disciples.size() != 6 or not state.sect.v2_training_enabled:
        _abort("authentic_new_game_contract_failed",{"roster":state.disciples.size()})
        return

    # Player-valid policy command; no direct XP, wallet, inventory or stats edits.
    var best_aptitude := -1.0
    for raw_id in state.disciples.keys():
        var actor: DiscipleState = state.disciples[raw_id]
        if DiscipleRealmProgressV2.progression_ready(actor) and actor.aptitude > best_aptitude:
            best_aptitude = actor.aptitude
            selected = actor.id
    if selected == &"":
        _abort("no_authentic_v2_founder")
        return
    var policy := DiscipleTrainingPolicyV2.set_policy(
        state,selected,DiscipleTrainingPolicyV2.POLICY_CULTIVATION
    )
    if not bool(policy.get("ok",false)):
        _abort("player_training_policy_rejected",policy)
        return

    if not _enable_earned_farm_and_pills():
        return
    var baseline := _snapshot()
    samples.append(baseline)
    print("R24_EARNED_START "+JSON.stringify(baseline))
    var wall_start := Time.get_ticks_msec()
    var hunter_id := _recruit_real_hunter()
    if error_seen:
        return
    var sim_wall := START_WALL + state.tick*60
    hunt_evidence = _autonomous_hunt(hunter_id,sim_wall)
    sim_wall = int(hunt_evidence.get("end_wall",sim_wall))
    print("R24_EARNED_NATURAL_HUNT "+JSON.stringify(hunt_evidence))
    if not bool(hunt_evidence.get("ok",false)):
        _abort("earned_hunt_blocker",hunt_evidence)
        return
    var simulated := 0
    var status := "TIMEBOX_NO_UNEARNED_REALM"
    var last_cold_tick := 0
    while simulated < MAX_SIM_MINUTES and Time.get_ticks_msec()-wall_start < WALL_BUDGET_MS:
        var minutes := mini(CHUNK_MINUTES,MAX_SIM_MINUTES-simulated)
        sim_wall += minutes * 60
        var advanced := runtime.poll(sim_wall,minutes)
        if not bool(advanced.get("ok",false)):
            _abort("canonical_runtime_poll_failed",advanced)
            return
        if int(advanced.get("steps_run",0)) != minutes:
            status = "CLOCK_BACKLOG_OR_BATTLE_BARRIER"
            print("R24_EARNED_CLOCK_BLOCK "+JSON.stringify(advanced))
            break
        simulated += minutes

        var p: Dictionary = state.disciples[selected].v2_realm_progress["cultivation"]
        for target in [11,21,30]:
            if int(p["realm"]) >= target and not milestones.has(target):
                milestones.append(target)
                print("R24_EARNED_MILESTONE "+JSON.stringify({
                    "target":target,"evidence":_snapshot(),"no_grant":true
                }))
        if int(p["realm"]) == 30:
            status = "REALM_30_CULTIVATION_REACHED"
            break
        if not _probe_gate():
            if error_seen:
                return
            status = "VERIFIED_GATE_BLOCKER"
            break

        if simulated % 1440 == 0:
            var snap := _snapshot()
            samples.append(snap)
            print("R24_EARNED_DAY "+JSON.stringify(snap))
        if simulated-last_cold_tick >= 720:
            if not _cold_reopen(sim_wall):
                return
            last_cold_tick = simulated

    if not _cold_reopen(sim_wall):
        return
    var final_state := _snapshot()
    var errors := state.validate_invariants()
    if not errors.is_empty():
        _abort("canonical_state_invariants_failed",errors)
        return
    if float(final_state["cultivation_cumulative_earned"]) <= 0.0:
        _abort("no_earned_cultivation_xp_from_real_clock",final_state)
        return
    if int(final_state["tick"]) <= int(baseline["tick"]):
        _abort("clock_never_advanced",final_state)
        return
    print("R24_EARNED_ONE_SAVE_PROBE_PASS "+JSON.stringify({
        "status":status,
        "source_authority": "checked_out_github_commit",
        "save_path":SAVE_PATH,
        "elapsed_wall_ms":Time.get_ticks_msec()-wall_start,
        "simulated_minutes":simulated,
        "cold_reloads":cold_reloads,
        "milestones":milestones,
        "gate_block_reason":gate_block_reason,
        "initial":baseline,
        "last":final_state,
        "samples":samples,
        "pill_farm_policy":pill_policy_evidence,
        "natural_hunt":hunt_evidence,
        "no_exp_grant":true,
        "no_resource_or_stone_grant":true,
        "no_stat_spoofing":true
    }))
    # Retain the genuine QA Save for GitHub artifact inspection / continuation.
    quit(0)
