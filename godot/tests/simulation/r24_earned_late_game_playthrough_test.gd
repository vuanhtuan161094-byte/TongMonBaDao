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
        var path := SAVE_PATH + suffix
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

    var baseline := _snapshot()
    samples.append(baseline)
    print("R24_EARNED_START "+JSON.stringify(baseline))
    var wall_start := Time.get_ticks_msec()
    var sim_wall := START_WALL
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
        "no_exp_grant":true,
        "no_resource_or_stone_grant":true,
        "no_stat_spoofing":true
    }))
    # Retain the genuine QA Save for GitHub artifact inspection / continuation.
    quit(0)
