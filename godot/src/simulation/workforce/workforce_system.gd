class_name WorkforceSystem
extends RefCounted

var performance_logging_enabled := OS.get_environment("TMB_PVE_PERF_LOG") == "1"
var performance_stage_usec: Dictionary = {}

const PROF_FORGING := &"forging"
const PROF_ALCHEMY := &"alchemy"
const PROF_HERBALISM := &"herbalism"
const PROF_MINING := &"mining"
const PROF_FORESTRY := &"forestry"
const PROF_LOGISTICS := &"logistics"
const PROF_TALISMAN := &"talisman"
const PROF_FORMATION := &"formation"
const VALID_PROFESSIONS := [PROF_FORGING, PROF_ALCHEMY, PROF_HERBALISM, PROF_MINING, PROF_FORESTRY, PROF_LOGISTICS, PROF_TALISMAN, PROF_FORMATION]

const COMMAND_WORK := &"WORK_PROFESSION"
const COMMAND_CULTIVATE := &"CULTIVATE"
const COMMAND_HUNT_REGION := &"HUNT_REGION"
const COMMAND_RETURN_SECT := &"RETURN_SECT"
const COMMAND_REST := &"REST"
const COMMAND_HOLD := &"HOLD_AT_SECT"
const VALID_COMMANDS := [COMMAND_WORK, COMMAND_CULTIVATE, COMMAND_HUNT_REGION, COMMAND_RETURN_SECT, COMMAND_REST, COMMAND_HOLD]

const POLICY_BALANCED := &"balanced"
const POLICY_PRODUCTION := &"production_push"
const POLICY_CULTIVATION := &"cultivation_focus"
const VALID_POLICIES := [POLICY_BALANCED, POLICY_PRODUCTION, POLICY_CULTIVATION]

const SCHEDULE_CYCLE := 20
const BASE_WORK_XP := 10.0
# R2: retain the 10 XP / 10 standard-minute reference, not a global XP buff.
# Standard productive effort excludes passive enhancement delay and idle time.
const R24_STANDARD_WORK_SECONDS_PER_XP := 60.0
const MINING_DURATION := 4.0
const FORGING_DURATION := 5.0
const P3_7_XP_LEVEL_SCALE := 24.0
const ACTIVE_WORK_HOURS_PER_STEP := 1.0 / 60.0

const TRAIT_FORGE := "forge_talent"
const TRAIT_MINER := "miner_instinct"
const TRAIT_HERBALIST := "herbalist_affinity"
const TRAIT_DILIGENT := "diligent"
const TRAIT_LAZY := "lazy"
const PROFESSION_TRAITS := [TRAIT_FORGE, TRAIT_MINER, TRAIT_HERBALIST, TRAIT_DILIGENT, TRAIT_LAZY, "alchemy_talent", "logistics_talent", "forestry_talent", "talisman_talent", "formation_talent"]

var trait_system := TraitSystem.new()
var building_system := BuildingSystem.new()
var profession_modifiers := ProfessionModifierSystem.new()
var cultivation_system := CultivationSystem.new()

func initialize(state: SimulationState) -> void:
    if not state.sect.equipment_enabled:
        return
    state.sect.workforce_enabled = true
    if not VALID_POLICIES.has(state.sect.work_policy):
        state.sect.work_policy = POLICY_BALANCED
    if state.sect.work_groups.is_empty():
        state.sect.work_groups = {
            "mining_crew": {"name":"Đội Khai Khoáng", "priorities":{"mining":3}},
            "forge_hall": {"name":"Luyện Khí Đường", "priorities":{"forging":3}}
        }

    var ids: Array = state.disciples.keys()
    ids.sort()
    for index in range(ids.size()):
        var disciple: DiscipleState = state.disciples[ids[index]]
        ensure_disciple_profile(state, disciple)
        if disciple.work_group_id == &"":
            if index < 2:
                disciple.work_group_id = &"mining_crew"
            elif index < 4:
                disciple.work_group_id = &"forge_hall"

    var candidate_ids: Array = state.recruitment_candidates.keys()
    candidate_ids.sort()
    for candidate_id in candidate_ids:
        ensure_candidate_profile(state, state.recruitment_candidates[candidate_id])

func ensure_disciple_profile(state: SimulationState, disciple: DiscipleState) -> void:
    if disciple.foundation_model_version < FoundationSystem.MODEL_OPEN_POINTS and disciple.comprehension <= 0.0:
        var rng := GameRng.new(_profile_seed(state.seed, str(disciple.id), 1709))
        disciple.comprehension = rng.randf_range(0.35, 0.95)
    if disciple.sect_rank == &"":
        disciple.sect_rank = &"outer"
    if disciple.profession_traits.is_empty():
        disciple.profession_traits = _roll_traits(state.seed, str(disciple.id))

func ensure_candidate_profile(state: SimulationState, candidate: CandidateState) -> void:
    if candidate.foundation_model_version < FoundationSystem.MODEL_OPEN_POINTS and candidate.comprehension <= 0.0:
        var rng := GameRng.new(_profile_seed(state.seed, str(candidate.id), 2713))
        candidate.comprehension = rng.randf_range(0.35, 0.95)
    if candidate.profession_traits.is_empty():
        candidate.profession_traits = _roll_traits(state.seed, str(candidate.id))

func ensure_p3_7_disciple_profile(state: SimulationState, disciple: DiscipleState) -> void:
    ensure_disciple_profile(state, disciple)
    _ensure_profession_trait_grades(disciple.profession_traits, disciple.profession_trait_grades)
    _roll_p3_7_profession_talent_if_needed(state, disciple)

func ensure_p3_7_candidate_profile(state: SimulationState, candidate: CandidateState, prospective: bool = false) -> void:
    ensure_candidate_profile(state, candidate)
    _ensure_profession_trait_grades(candidate.profession_traits, candidate.profession_trait_grades)
    _roll_p3_7_candidate_talent_if_needed(state, candidate)
    if prospective and state.sect.disciple_v2_birth_enabled:
        _unify_new_candidate_talent(state,candidate)

# Only called during admission of a newly generated candidate, before its
# birth talent layer is finalized. Preserve the existing presence and grade
# rolls, including the independent personality/roots/foundation RNG streams.
# Old candidates, founders and recruited disciples are not re-rolled.
func _unify_new_candidate_talent(state: SimulationState, candidate: CandidateState) -> void:
    var pool: Array = DiscipleBirthProfileV2.PROFESSION_TALENT_IDS
    for previous in candidate.profession_traits.duplicate():
        var old_id := str(previous)
        if not pool.has(old_id):
            continue
        var rng := GameRng.new(_profile_seed(state.seed,str(candidate.id),19431))
        var new_id := str(pool[rng.randi_range(0,pool.size()-1)])
        if old_id == new_id or candidate.profession_traits.has(new_id):
            return
        var grade := int(candidate.profession_trait_grades.get(old_id,1))
        candidate.profession_traits.erase(old_id)
        candidate.profession_trait_grades.erase(old_id)
        candidate.profession_traits.append(new_id)
        candidate.profession_traits.sort()
        candidate.profession_trait_grades[new_id] = grade
        return

func set_work_policy(state: SimulationState, policy: StringName) -> bool:
    if not state.sect.workforce_enabled or not VALID_POLICIES.has(policy):
        return false
    state.sect.work_policy = policy
    state.sect.workforce_event_count += 1
    return true

func assign_group(state: SimulationState, disciple_id: StringName, group_id: StringName) -> bool:
    if R24EarnedGear.worker_busy(state,disciple_id):
        return false
    if not state.sect.workforce_enabled or not state.disciples.has(disciple_id):
        return false
    if group_id != &"" and not state.sect.work_groups.has(str(group_id)):
        return false
    var disciple: DiscipleState = state.disciples[disciple_id]
    if Eco01OriginVein.owns_worker(disciple):
        return false
    if PveInjuryTreatmentV1.treatment_in_progress(state,disciple):
        return false
    if not disciple.active_pve_encounter_id.is_empty():
        return false
    if state.sect.economy_a_enabled and not building_system.active_resource_timer_for_worker(state,disciple.id).is_empty() and group_id != disciple.work_group_id:
        return false
    # A growing plot owns its real worker until Warehouse harvest. Direct
    # workforce calls must enforce the same lock as Field/Quick Assignment UI.
    if state.p3_7_buildings_enabled and group_id != disciple.work_group_id and building_system.disciple_has_active_spirit_plot(state,disciple.id):
        return false
    # Explicitly assigning a different crew frees the real Body facility slot;
    # a returned position may be immediately reused by another disciple.
    if group_id != disciple.work_group_id and DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,disciple):
        var released := DiscipleBodyTrainingFacilityV2.release_slot(state,disciple_id)
        if not bool(released.get("ok",false)):
            return false
    if (
        state.p3_7_buildings_enabled
        and building_system.disciple_has_active_timed_recipe(state, disciple.id)
        and group_id != building_system.worker_group_for_profession(PROF_ALCHEMY)
    ):
        return false
    if state.p3_7_buildings_enabled and not disciple.work_cycle_state.is_empty():
        var cycle_profession := StringName(disciple.work_cycle_state.get("profession_id", disciple.work_cycle_state.get("profession", "")))
        var expected_group := building_system.worker_group_for_profession(cycle_profession)
        if expected_group != &"" and group_id != expected_group:
            building_system.cancel_work_cycle(state, disciple, true)

    # O3: leaving the crew that owns an explicit profession command must cancel
    # that command immediately. Otherwise the actor can loop WORK_* against a
    # missing building slot until TTL expires after the real work cycle is gone.
    if command_kind(disciple) == COMMAND_WORK:
        var commanded_profession := command_target(disciple)
        var commanded_group := building_system.worker_group_for_profession(commanded_profession)
        if commanded_group != &"" and group_id != commanded_group:
            clear_command(state, disciple)

    if group_id != disciple.work_group_id:
        disciple.metrics.erase("auto_supply_mission")
    disciple.work_group_id = group_id
    if disciple.worksite_building_id != &"":
        var assigned = state.buildings.get(str(disciple.worksite_building_id))
        if not (assigned is BuildingState) or assigned.worker_group_id != group_id:
            disciple.worksite_building_id = &""
    state.sect.workforce_event_count += 1
    return true

func assign_worksite(state: SimulationState, disciple_id: StringName, building_id: StringName) -> bool:
    if R24EarnedGear.worker_busy(state,disciple_id):
        return false
    if state.disciples.has(disciple_id) and not (state.disciples[disciple_id] as DiscipleState).active_pve_encounter_id.is_empty():
        return false
    if not state.sect.workforce_enabled or not state.disciples.has(disciple_id):
        return false
    var disciple: DiscipleState = state.disciples[disciple_id]
    if Eco01OriginVein.owns_worker(disciple):
        return false
    if PveInjuryTreatmentV1.treatment_in_progress(state,disciple):
        return false
    if state.sect.economy_a_enabled and not building_system.active_resource_timer_for_worker(state,disciple.id).is_empty() and building_id != disciple.worksite_building_id:
        return false
    if state.p3_7_buildings_enabled and building_id != disciple.worksite_building_id and building_system.disciple_has_active_spirit_plot(state,disciple.id):
        return false
    # The primary-building fallback counts group-only members as assigned.
    # Clearing only worksite would therefore leave a hidden Rèn Thân slot.
    # Use the canonical two-field release for an explicit vacancy request.
    if DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,disciple):
        if building_id == &"":
            return bool(DiscipleBodyTrainingFacilityV2.release_slot(state,disciple_id).get("ok",false))
        # A second same-group training building is not yet authored; reject
        # implicit overbook/transfer until the player releases this slot.
        if building_id != disciple.worksite_building_id:
            return false
    if building_id == &"":
        disciple.worksite_building_id = &""
        if not disciple.work_cycle_state.is_empty():
            building_system.cancel_work_cycle(state, disciple, true)
        state.sect.workforce_event_count += 1
        return true
    var building = state.buildings.get(str(building_id))
    if not (building is BuildingState) or building.worker_group_id == &"" or disciple.work_group_id != building.worker_group_id:
        return false
    if disciple.worksite_building_id != building_id and not disciple.work_cycle_state.is_empty():
        building_system.cancel_work_cycle(state, disciple, true)
    if disciple.worksite_building_id != building_id:
        disciple.metrics.erase("auto_supply_mission")
    disciple.worksite_building_id = building_id
    state.sect.workforce_event_count += 1
    return true

func set_work_preference(state: SimulationState, disciple_id: StringName, profession_id: StringName, priority: int) -> bool:
    if not state.sect.workforce_enabled or not state.disciples.has(disciple_id) or not VALID_PROFESSIONS.has(profession_id):
        return false
    var disciple: DiscipleState = state.disciples[disciple_id]
    disciple.work_preferences[str(profession_id)] = clampi(priority, 0, 4)
    state.sect.workforce_event_count += 1
    return true

func effective_priority(state: SimulationState, disciple: DiscipleState, profession_id: StringName) -> int:
    if disciple.work_preferences.has(str(profession_id)):
        return clampi(int(disciple.work_preferences[str(profession_id)]), 0, 4)
    if disciple.work_group_id != &"":
        var group: Dictionary = state.sect.work_groups.get(str(disciple.work_group_id), {})
        var priorities: Dictionary = group.get("priorities", {})
        if priorities.has(str(profession_id)):
            return clampi(int(priorities[str(profession_id)]), 0, 4)
    return 0

func profession_xp(disciple: DiscipleState, profession_id: StringName) -> float:
    return maxf(float(disciple.profession_xp.get(str(profession_id), 0.0)), 0.0)

func profession_level(disciple: DiscipleState, profession_id: StringName) -> int:
    # Locked P2 compatibility curve.
    var xp := profession_xp(disciple, profession_id)
    if xp >= 900.0:
        return 6
    if xp >= 600.0:
        return 5
    if xp >= 380.0:
        return 4
    if xp >= 220.0:
        return 3
    if xp >= 100.0:
        return 2
    if xp >= 35.0:
        return 1
    return 0

func p3_7_profession_level(disciple: DiscipleState, profession_id: StringName) -> int:
    var xp := profession_xp(disciple, profession_id)
    if xp <= 0.0:
        return 0
    return maxi(int(floor(sqrt(xp / P3_7_XP_LEVEL_SCALE))), 0)

func profession_level_for_state(state: SimulationState, disciple: DiscipleState, profession_id: StringName) -> int:
    return p3_7_profession_level(disciple, profession_id) if state.p3_7_buildings_enabled else profession_level(disciple, profession_id)

# Only callers with an authored, eligible production order may use this quote.
# Speed changes completion time, not the nominal effort of the delivered task.
# No credit occurs here; existing completion transactions own all XP awards.
static func r24_workload_base_xp(standard_seconds: float) -> float:
    if not is_finite(standard_seconds) or standard_seconds <= 0.0:
        return 0.0
    return standard_seconds/R24_STANDARD_WORK_SECONDS_PER_XP

# Economic mode cost: advanced craftsmanship increases labor effort, not
# the grade roll or the item identity. Material multipliers remain 1/2/4.
static func r24_craft_workload_quote(base_seconds: int, base_wage_cents: int, distribution: String) -> Dictionary:
    if base_seconds <= 0 or base_wage_cents < 0 or distribution not in ["basic","specialized","chase"]:
        return {}
    var factor := 2.0 if distribution == "chase" else (1.5 if distribution == "specialized" else 1.0)
    var seconds := ceili(float(base_seconds)*factor)
    return {"seconds":seconds,"wage_cents":ceili(float(base_wage_cents)*factor),"base_xp":r24_workload_base_xp(float(seconds))}

# Shared read-only profession-XP preview: the same coefficients as the
# production commit path. Not a reward transaction and never changes the save.
func expected_profession_xp_gain(state: SimulationState, disciple: DiscipleState, profession_id: StringName, base_xp: float = BASE_WORK_XP, facility_factor: float = 1.0) -> float:
    if state == null or disciple == null or not VALID_PROFESSIONS.has(profession_id):
        return 0.0
    return maxf(base_xp, 0.0) * _learning_multiplier(state, disciple, profession_id) * maxf(facility_factor, 0.0)

func profession_xp_progress(state: SimulationState, disciple: DiscipleState, profession_id: StringName) -> Dictionary:
    if state == null or disciple == null or not VALID_PROFESSIONS.has(profession_id):
        return {}
    var xp := profession_xp(disciple, profession_id)
    var level := profession_level_for_state(state, disciple, profession_id)
    var next_threshold := -1.0
    if state.p3_7_buildings_enabled:
        next_threshold = P3_7_XP_LEVEL_SCALE * pow(float(level + 1), 2.0)
    else:
        var thresholds := [35.0, 100.0, 220.0, 380.0, 600.0, 900.0]
        if level < thresholds.size():
            next_threshold = float(thresholds[level])
    return {
        "level": level,
        "xp": xp,
        "next_threshold": next_threshold,
        "remaining_xp": maxf(0.0, next_threshold - xp) if next_threshold >= 0.0 else 0.0
    }

func issue_command(state: SimulationState, disciple_id: StringName, kind: StringName, target: String = "", ttl: int = 40) -> bool:
    if not state.sect.workforce_enabled or not state.disciples.has(disciple_id) or not VALID_COMMANDS.has(kind):
        return false
    if kind == COMMAND_WORK and (StringName(target) in [PROF_TALISMAN,PROF_FORMATION] or not VALID_PROFESSIONS.has(StringName(target))):
        return false
    if kind == COMMAND_HUNT_REGION and not state.regions.has(StringName(target)):
        return false
    var disciple: DiscipleState = state.disciples[disciple_id]

    if R24EarnedGear.worker_busy(state,disciple_id):
        return false
    if Eco01OriginVein.owns_worker(disciple):
        return false
    if PveInjuryTreatmentV1.treatment_in_progress(state,disciple):
        return false
    if not disciple.active_pve_encounter_id.is_empty():
        return false
    if kind == COMMAND_HUNT_REGION and disciple.injury_level == 1 and DiscipleRealmProgressV2.owns_v2_progression(disciple):
        return false

    # GP-02B1: legacy-compatible direct CULTIVATE cannot sidestep the
    # authoritative V2 training occupation guard. Do not alter P2 command
    # cancellation/transfer semantics or explicit non-training commands.
    if kind == COMMAND_CULTIVATE and DiscipleRealmProgressV2.owns_v2_progression(disciple):
        if not disciple.work_cycle_state.is_empty():
            return false
        if state.p3_7_buildings_enabled and building_system.disciple_has_active_spirit_plot(state,disciple.id):
            return false
    if state.p3_7_buildings_enabled and building_system.disciple_has_active_timed_recipe(state, disciple.id):
        var resource_timer := building_system.active_resource_timer_for_worker(state,disciple.id)
        if resource_timer.is_empty() or not [COMMAND_HOLD,COMMAND_REST,COMMAND_RETURN_SECT].has(kind):
            return false
        # Explicit interruption abandons only unearned timer progress, never
        # already-carried legacy goods or an Alchemy input commitment.
        if not building_system.cancel_resource_timer(state,disciple.id):
            return false

    # O3/O4 fail-closed production command boundary: a direct Mine/Field
    # order is only real when the authoritative building can start work for
    # this disciple now. Waiting slots, occupied plots and unpaid crops are not
    # allowed to become fake direct commands.
    if (
        kind == COMMAND_WORK
        and state.p3_7_buildings_enabled
        and building_system.is_building_profession(StringName(target))
        and not building_system.work_available(state, StringName(target), disciple)
    ):
        return false

    # Any accepted explicit non-Body command transfers the player out of the
    # dedicated facility. Invalid commands above must NOT evict trainees.
    if DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,disciple):
        var released := DiscipleBodyTrainingFacilityV2.release_slot(state,disciple_id)
        if not bool(released.get("ok",false)):
            return false
    if state.p3_7_buildings_enabled and not disciple.work_cycle_state.is_empty():
        var cycle_profession := StringName(disciple.work_cycle_state.get("profession", ""))
        var keeps_current_work := kind == COMMAND_WORK and StringName(target) == cycle_profession
        if not keeps_current_work:
            building_system.cancel_work_cycle(state, disciple, true)
    disciple.direct_command = {
        "kind": str(kind),
        "target": target,
        "issued_tick": state.tick,
        "expires_tick": state.tick + maxi(ttl, 1)
    }
    state.sect.workforce_event_count += 1
    return true

func clear_command(state: SimulationState, disciple: DiscipleState) -> void:
    if not disciple.direct_command.is_empty():
        disciple.direct_command.clear()
        state.sect.workforce_event_count += 1

func command_kind(disciple: DiscipleState) -> StringName:
    return StringName(disciple.direct_command.get("kind", ""))

func command_target(disciple: DiscipleState) -> StringName:
    return StringName(disciple.direct_command.get("target", ""))

# PvE priority is an optional, persisted choice inside the existing funded
# Production policy. It is a target, not an order to interrupt specialists.
static func pve_priority_share(state: SimulationState) -> int:
    if state == null or not state.sect.workforce_enabled or not state.p1_organization_enabled or state.sect.work_policy != POLICY_PRODUCTION or not EconomySystem.new().live_business_enabled(state):
        return 0
    var share := int(state.sect.economy_a_policy.get("pve_hunt_share",0))
    return share if share in [25,50,75] else 0

static func pve_priority_unassigned(state: SimulationState, member: DiscipleState) -> bool:
    if pve_priority_share(state) <= 0 or member == null or not DiscipleRealmProgressV2.progression_ready(member) or member.hp <= 0.0:
        return false
    if member.work_group_id != &"" or member.worksite_building_id != &"" or OrganizationSystem.new().combat_role_for_disciple(state,member.id) != &"":
        return false
    # Formation practice and talisman demand can coexist with a free hunter.
    # Explicit material/craft/logistics preferences remain protected.
    for raw in member.work_preferences:
        if str(raw) not in ["formation","talisman"] and int(member.work_preferences[raw]) > 0:
            return false
    return member.direct_command.is_empty() and DiscipleTrainingPolicyV2.current_policy(member) == DiscipleTrainingPolicyV2.POLICY_BALANCED

static func pve_hunt_intent(state: SimulationState, member: DiscipleState) -> bool:
    if state == null or member == null or not state.p1_organization_enabled or state.sect.work_policy != POLICY_PRODUCTION or not EconomySystem.new().live_business_enabled(state) or not member.direct_command.is_empty() or DiscipleTrainingPolicyV2.current_policy(member) != DiscipleTrainingPolicyV2.POLICY_BALANCED:
        return false
    return OrganizationSystem.new().combat_role_for_disciple(state,member.id) == OrganizationSystem.ROLE_HUNTER or pve_priority_unassigned(state,member)

static func pve_priority_target(state: SimulationState) -> int:
    var share := pve_priority_share(state)
    if share <= 0:
        return 0
    var living := 0
    for member in state.disciples.values():
        if member != null and member.hp > 0.0 and DiscipleRealmProgressV2.progression_ready(member):
            living += 1
    return mini(MapBattleV2.MAX_DISCIPLES,ceili(float(living)*float(share)/100.0))

static func pve_priority_ready(member: DiscipleState) -> bool:
    return member != null and member.injury_level == 0 and member.max_hp > 0.0 and member.hp/member.max_hp >= 0.72 and member.stamina > 22.0

# The first real supply chain must exist before enforcing paid preparation.
# Blocked commercial hunters may use the existing productive schedule.
static func pve_paid_preparation_blocked(state: SimulationState, member: DiscipleState) -> bool:
    if member == null or not EconomySystem.new().live_business_enabled(state):
        return false
    # Paid preparation is optional for ordinary hunting. A missing
    # specialist or talisman no longer blocks the source of hunter income.
    # Keep loss discipline; a qualified specialist can still offer service.
    return EconomySystem.pve_trip_loss_blocked(state,member) and EconomySystem.pve_formation_escort_skill(state,member).is_empty()

static func pve_funding_work(state: SimulationState, member: DiscipleState) -> StringName:
    if member == null or member.work_group_id == &"" or not member.merchant_goods.is_empty():
        return &""
    if pve_paid_preparation_blocked(state,member):
        return WorkforceSystem.new().choose_work_profession(state,member)
    if pve_priority_share(state) <= 0:
        return &""
    var economy := EconomySystem.new()
    if maxi(0,member.spirit_stones-economy.merchant_reserved_personal_cash(state,member)) >= economy.merchant_recovery_reserve(member):
        return &""
    return WorkforceSystem.new().choose_work_profession(state,member)

func next_action(state: SimulationState, disciple: DiscipleState) -> StringName:
    if R24EarnedGear.worker_busy(state,disciple.id):
        return &"HOLD"
    # An ECO-01 Hall job reserves the canonical active_job_id across scheduler
    # ticks; the actor cannot run another work/cultivation cycle simultaneously.
    if Eco01OriginVein.owns_worker(disciple):
        return &"HOLD"
    if PveInjuryTreatmentV1.treatment_in_progress(state,disciple):
        return &"HOLD"
    if not disciple.active_pve_encounter_id.is_empty():
        return &"HOLD"
    if not state.sect.workforce_enabled:
        return &""

    _expire_command_if_needed(state, disciple)
    _release_supply_mission(state,disciple)
    if state.sect.economy_a_enabled:
        var timer_started_usec := Time.get_ticks_usec() if performance_logging_enabled else 0
        var has_resource_timer := not building_system.active_resource_timer_for_worker(state,disciple.id).is_empty()
        _record_performance_stage("workforce_resource_timer",timer_started_usec)
        if has_resource_timer:
            return &"HOLD"

    var hp_ratio := disciple.hp / maxf(disciple.max_hp, 1.0)
    var owns_v2 := DiscipleRealmProgressV2.owns_v2_progression(disciple)
    if hp_ratio < 0.72 or (not owns_v2 and disciple.stamina < 42.0):
        return &""

    if state.p3_7_buildings_enabled:
        var plot_started_usec := Time.get_ticks_usec() if performance_logging_enabled else 0
        var has_spirit_plot := building_system.disciple_has_active_spirit_plot(state,disciple.id)
        _record_performance_stage("workforce_spirit_plot",plot_started_usec)
        if has_spirit_plot:
            return &""
        var timed_recipe_started_usec := Time.get_ticks_usec() if performance_logging_enabled else 0
        var has_timed_recipe := building_system.disciple_has_active_timed_recipe(state,disciple.id)
        _record_performance_stage("workforce_timed_recipe",timed_recipe_started_usec)
        if has_timed_recipe:
            return &"HOLD"

    var direct_started_usec := Time.get_ticks_usec() if performance_logging_enabled else 0
    var direct := _direct_command_action(state, disciple)
    _record_performance_stage("workforce_direct_command",direct_started_usec)
    if direct != &"":
        return direct

    # A dedicated Rèn Thân assignment owns this actor's scheduled occupation.
    # General profession work preferences must never steal a paid training
    # minute. Injury/urgent healing and explicit player orders remain upstream.
    var training_slot_started_usec := Time.get_ticks_usec() if performance_logging_enabled else 0
    var has_training_slot := owns_v2 and DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,disciple)
    _record_performance_stage("workforce_training_slot",training_slot_started_usec)
    if has_training_slot:
        var training := DiscipleTrainingPolicyV2.choose_auto_action(state,disciple)
        if bool(training.get("ok",false)):
            disciple.last_decision["v2_auto_training"] = training.duplicate(true)
            return StringName(training["action"])
        return &"HOLD"

    if state.p3_7_buildings_enabled:
        var cycle_profession := StringName(disciple.work_cycle_state.get("profession_id", disciple.work_cycle_state.get("profession", "")))
        var cycle_action := _profession_action(cycle_profession)
        if cycle_action != &"":
            return cycle_action

    if disciple.region_id != &"sect":
        return &""

    # Explicit live Hunter role must leave a safe command window for the
    # canonical PvE consumer. Finish existing reservations and direct orders
    # above; never interrupt a work cycle, paid study, training slot or care.
    # Injured or tired hunters continue through the ordinary recovery path.
    if owns_v2 and pve_hunt_intent(state,disciple) and pve_priority_ready(disciple):
        var fallback := pve_funding_work(state,disciple)
        if fallback != &"":
            return _profession_action(fallback)
        # A free reserve member waiting for another party's native map
        # slot may continue normal training instead of idling the entire
        # roster. Dedicated Hunters keep their existing ready behavior.
        if not pve_paid_preparation_blocked(state,disciple) and (not pve_priority_unassigned(state,disciple) or state.sect.v2_pve_active_runs.is_empty()):
            return &"HOLD"

    # Personal recovery money is a real need, not a new salary or job.
    # Only balanced, assigned workers in the existing production policy may
    # prefer an available productive action. Never steal a reserved slot.
    if owns_v2 and state.sect.work_policy == POLICY_PRODUCTION and DiscipleTrainingPolicyV2.current_policy(disciple) == DiscipleTrainingPolicyV2.POLICY_BALANCED and disciple.work_group_id != &"":
        var economy := EconomySystem.new()
        if economy.live_labor_enabled(state,disciple) and disciple.spirit_stones-economy.merchant_reserved_personal_cash(state,disciple) < economy.merchant_recovery_reserve(disciple):
            var funding_work := choose_work_profession(state,disciple)
            if funding_work != &"":
                return _profession_action(funding_work)
    var schedule_started_usec := Time.get_ticks_usec() if performance_logging_enabled else 0
    var phase := schedule_phase(state, disciple)
    _record_performance_stage("workforce_schedule_phase",schedule_started_usec)
    match phase:
        &"work":
            var profession_started_usec := Time.get_ticks_usec() if performance_logging_enabled else 0
            var profession := choose_work_profession(state, disciple)
            _record_performance_stage("workforce_choose_profession",profession_started_usec)
            return _profession_action(profession)
        &"cultivate":
            if owns_v2:
                var auto_training := DiscipleTrainingPolicyV2.choose_auto_action(
                    state,disciple
                )
                if bool(auto_training.get("ok",false)):
                    disciple.last_decision["v2_auto_training"] = auto_training.duplicate(true)
                    return StringName(auto_training["action"])
                return &""
            if state.sect.cultivation_enabled and disciple.stamina >= 55.0:
                return &"CULTIVATE"
        &"recovery":
            if not owns_v2 and disciple.stamina < 88.0:
                return &"REST"
        _:
            pass
    return &""

func _record_performance_stage(stage: String,started_usec: int) -> void:
    if started_usec <= 0:
        return
    performance_stage_usec[stage] = int(performance_stage_usec.get(stage,0)) + (Time.get_ticks_usec()-started_usec)

func schedule_phase(state: SimulationState, disciple: DiscipleState) -> StringName:
    var slot := (state.tick + _stable_text_value(str(disciple.id))) % SCHEDULE_CYCLE
    match state.sect.work_policy:
        POLICY_PRODUCTION:
            if slot < 13:
                return &"work"
            if slot < 17:
                return &"cultivate"
            return &"recovery"
        POLICY_CULTIVATION:
            if slot < 6:
                return &"work"
            if slot < 16:
                return &"cultivate"
            return &"recovery"
        _:
            if slot < 10:
                return &"work"
            if slot < 16:
                return &"cultivate"
            return &"recovery"

# A supply mission is one canonical paid production batch, not a new
# currency, job queue or resource source. Pending output prevents duplicates.
static func mission_remaining(required: int, stock: int, pending: int) -> int:
    return maxi(0,required-maxi(0,stock)-maxi(0,pending))

# Free, healthy disciples may take a temporary source job even when their
# main interests are Talisman or Formation. Explicit refusals remain binding.
static func mission_preferences_allow(preferences: Dictionary, profession: StringName) -> bool:
    if preferences.has(str(profession)):
        return int(preferences[str(profession)]) > 0
    for key in preferences:
        if str(key) not in ["talisman","formation"] and int(preferences[key]) > 0:
            return false
    return true

# Only initially unassigned workers get this flag. Release after the real
# timer has settled (or been cancelled); do not touch a player's new order.
func _release_supply_mission(state: SimulationState, worker: DiscipleState) -> void:
    if int(worker.metrics.get("auto_supply_mission",0)) != 1:
        return
    if not building_system.active_resource_timer_for_worker(state,worker.id).is_empty():
        return
    worker.metrics.erase("auto_supply_mission")
    if command_kind(worker) != &"" or worker.work_group_id not in [building_system.worker_group_for_profession(PROF_MINING),building_system.worker_group_for_profession(PROF_FORESTRY)]:
        return
    assign_group(state,worker.id,&"")

# Market first, then repeat real source missions for the uncovered BOM.
# Existing resource timers own reservations, delivery, wage, XP and replay.
func _auto_workshop_supply_mission(state: SimulationState, economy: EconomySystem, plan: Dictionary) -> Dictionary:
    var inputs: Dictionary = plan.get("inputs",{})
    if inputs.is_empty() or not economy.r11_can_invest(state,int(plan.get("fee",0))):
        return {}
    var bought := economy.auto_buy_workshop_shortfall(state,inputs,int(plan.get("fee",0)),"mission")
    if bool(bought.get("ok",false)):
        return bought
    var warehouse := WarehouseSystem.new()
    var organization := OrganizationSystem.new()
    var ids: Array = state.disciples.keys()
    ids.sort()
    for type in [BuildingSystem.TYPE_LINH_FOREST,BuildingSystem.TYPE_MINE]:
        var site := building_system.primary_building(state,type)
        if site == null or site.status != BuildingSystem.STATUS_ACTIVE or site.worker_group_id == &"":
            continue
        var resource := building_system.forest_selected_material(site) if type == BuildingSystem.TYPE_LINH_FOREST else building_system.mine_selected_ore(site)
        if bool(warehouse.rule(state,resource).get("locked",false)):
            continue
        var pending := 0
        for job in building_system.resource_timer_jobs(site):
            if str(job.get("resource_id","")) == str(resource):
                pending += maxi(0,int(job.get("output_quantity",0)))
        if mission_remaining(int(inputs.get(str(resource),0)),warehouse.available_quantity(state,resource),pending) <= 0:
            continue
        var profession := PROF_FORESTRY if type == BuildingSystem.TYPE_LINH_FOREST else PROF_MINING
        # First dispatch a ready worker already assigned to the actual source.
        for worker_id in building_system.active_worker_ids(state,site):
            var worker: DiscipleState = state.disciples.get(worker_id)
            if not R24EarnedGear.worker_available_for_mentoring(state,worker) or not pve_priority_ready(worker) or command_kind(worker) != &"" or not economy.live_labor_enabled(state,worker) or effective_priority(state,worker,profession) <= 0:
                continue
            if not building_system.work_available(state,profession,worker):
                continue
            var result := perform_work(state,worker,profession)
            if bool(result.get("started",false)):
                return {"ok":true,"kind":"supply_mission","worker_id":str(worker.id),"job_id":str(result.get("job_id","")),"resource_id":str(resource)}
        if building_system.assigned_worker_ids(state,site).size() >= building_system.worker_slots(site):
            continue
        # A temporary extra batch uses a vacant slot, never a forced transfer
        # from another crew. Preserve at least one viable PvE participant.
        var free_hunters := 0
        for id in ids:
            var candidate: DiscipleState = state.disciples[id]
            if pve_hunt_intent(state,candidate) and pve_priority_ready(candidate) and R24EarnedGear._available(state,candidate) and not pve_paid_preparation_blocked(state,candidate):
                free_hunters += 1
        for id in ids:
            var worker: DiscipleState = state.disciples[id]
            if worker.work_group_id != &"" or worker.worksite_building_id != &"" or organization.combat_role_for_disciple(state,worker.id) != &"" or command_kind(worker) != &"":
                continue
            if not R24EarnedGear.worker_available_for_mentoring(state,worker) or not pve_priority_ready(worker) or not economy.live_labor_enabled(state,worker) or DiscipleTrainingPolicyV2.current_policy(worker) != DiscipleTrainingPolicyV2.POLICY_BALANCED or not mission_preferences_allow(worker.work_preferences,profession):
                continue
            if free_hunters <= 1 and pve_hunt_intent(state,worker) and not pve_paid_preparation_blocked(state,worker):
                continue
            if not assign_group(state,worker.id,site.worker_group_id):
                continue
            if assign_worksite(state,worker.id,site.id) and building_system.work_available(state,profession,worker):
                var result := perform_work(state,worker,profession)
                if bool(result.get("started",false)):
                    worker.metrics["auto_supply_mission"] = 1
                    return {"ok":true,"kind":"supply_mission","worker_id":str(worker.id),"job_id":str(result.get("job_id","")),"resource_id":str(resource)}
            assign_group(state,worker.id,&"")
    return {}

# Vacant-worksite planner for genuine live production. Existing priorities,
# eligibility and ownership stay authoritative; no forced jobs or new output.
# One reassignment per planning interval to avoid thrashing.
func auto_fill_production_worksite(state: SimulationState) -> Dictionary:
    var economy := EconomySystem.new()
    if not state.sect.workforce_enabled or state.sect.work_policy != POLICY_PRODUCTION or not economy.r12_live_consumers_enabled(state) or state.runtime_last_wall_unix <= 0:
        return {"ok":false,"reason":"auto_assignment_policy"}
    var warehouse := WarehouseSystem.new()
    var organization := OrganizationSystem.new()
    var sites: Array = []
    var medicine_hall := building_system.primary_building(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    var pill_stock := SX01PillPolicy.stock_plan(state,medicine_hall) if medicine_hall != null and SX01PillPolicy.active(state) else {}
    var pill_deficit := int(pill_stock.get("deficit_tqd",0))+int(pill_stock.get("deficit_hxd",0))
    var workshop_plan := R24EarnedGear.priority_talisman_supply_plan(state)
    var critical_care := int(pill_stock.get("deficit_hxd",0)) > 0 and int(pill_stock.get("held_hxd",0)) < maxi(0,int(state.sect.sx01_pill_policy.get("medical_soft_reserve",0)))
    if not critical_care:
        var mission := _auto_workshop_supply_mission(state,economy,workshop_plan)
        if bool(mission.get("ok",false)):
            return mission
    var workshop_inputs: Dictionary = workshop_plan.get("inputs",{})
    var workshop_missing := building_system.workshop_source_shortfalls(state,workshop_inputs)
    for type in [BuildingSystem.TYPE_LINH_FOREST,BuildingSystem.TYPE_SPIRIT_FIELD,BuildingSystem.TYPE_ALCHEMY_HALL,BuildingSystem.TYPE_MINE,BuildingSystem.TYPE_R24_FORGE]:
        var site := building_system.primary_building(state,type)
        if site == null or site.status != BuildingSystem.STATUS_ACTIVE or site.worker_group_id == &"" or not state.sect.work_groups.has(str(site.worker_group_id)):
            continue
        var occupied := building_system.assigned_worker_ids(state,site).size()
        if occupied >= building_system.worker_slots(site):
            continue
        var profession := PROF_FORGING if type == BuildingSystem.TYPE_R24_FORGE else StringName(building_system.definition_for(site).get("profession_id",""))
        var need := 0
        match profession:
            PROF_FORESTRY:
                need = 120 if warehouse.quantity(state,&"linh_moc") < 40 or warehouse.available_quantity(state,&"linh_moc") < int(workshop_inputs.get("linh_moc",0)) else 20
            PROF_MINING:
                need = 120 if warehouse.quantity(state,&"thanh_thiet") < 40 or warehouse.available_quantity(state,&"thanh_thiet") < int(workshop_inputs.get("thanh_thiet",0)) else 20
            PROF_HERBALISM:
                need = 160 if pill_deficit > 0 and warehouse.quantity(state,&"thanh_linh_thao") < 20 else 25
            PROF_ALCHEMY:
                if not bool(state.sect.sx01_pill_policy.get("auto_production",false)):
                    continue
                need = 170 if pill_deficit > 0 else 0
            PROF_FORGING:
                if not R24EarnedGear.enabled(state) or state.sect.equipment_policy != EquipmentSystem.POLICY_COMBAT:
                    continue
                # Existing paid workshop only. Medicine vacancies win;
                # never borrow an active production worker for the forge.
                need = 55
            _:
                continue
        if need <= 0:
            continue
        var source_id := ""
        if type == BuildingSystem.TYPE_LINH_FOREST:
            source_id = str(building_system.forest_selected_material(site))
        elif type == BuildingSystem.TYPE_MINE:
            source_id = str(building_system.mine_selected_ore(site))
        var workshop_critical := not source_id.is_empty() and int(workshop_missing.get(source_id,0)) > 0
        # A vacant slot producing the actual missing BOM is useful even
        # when another worker already occupies this same site.
        var priority := need if occupied == 0 or workshop_critical else int(need/4)
        sites.append({"site":site,"profession":profession,"need":priority,"empty":occupied == 0,"workshop_critical":workshop_critical})
    sites.sort_custom(func(a,b): return str(a["site"].id) < str(b["site"].id) if int(a["need"]) == int(b["need"]) else int(a["need"]) > int(b["need"]))
    var observed_rates: Dictionary = {}
    if not sites.is_empty():
        for raw in state.sect.economy_a_receipts.values():
            if not raw is Dictionary or str(raw.get("kind","")) != "wage" or int(raw.get("tick",-1)) < maxi(0,state.tick-7*EconomySystem.V2_DAY_TICKS) or int(raw.get("tick",-1)) > state.tick:
                continue
            var contract: Dictionary = raw.get("labor_contract",{})
            var seconds := int(contract.get("seconds",0))
            var net := int(raw.get("labor_worker_net",0))
            var role := str(contract.get("profession",""))
            var actor_id := str(raw.get("worker_id",""))
            if seconds <= 0 or net <= 0 or actor_id.is_empty() or role.is_empty() or str(raw.get("delivery",{}).get("kind","")) == "forge_cancelled":
                continue
            var key := actor_id+"|"+role
            var totals: Dictionary = observed_rates.get(key,{"net":0,"seconds":0})
            totals["net"] = int(totals["net"])+net
            totals["seconds"] = int(totals["seconds"])+seconds
            observed_rates[key] = totals
    var ids: Array = state.disciples.keys()
    ids.sort()
    var hunter_target := pve_priority_target(state)
    var hunter_reserve := 0
    if hunter_target > 0:
        for id in ids:
            var candidate: DiscipleState = state.disciples[id]
            if pve_hunt_intent(state,candidate) and pve_priority_ready(candidate) and not pve_paid_preparation_blocked(state,candidate):
                hunter_reserve += 1
    for entry in sites:
        var site: BuildingState = entry["site"]
        var profession: StringName = entry["profession"]
        var best: DiscipleState = null
        var best_score := -1
        var best_cash_need := false
        var best_rate := -1.0
        for raw_id in ids:
            var worker: DiscipleState = state.disciples[raw_id]
            if not economy.live_labor_enabled(state,worker) or not R24EarnedGear._available(state,worker) or command_kind(worker) != &"" or worker.work_group_id == site.worker_group_id or DiscipleTrainingPolicyV2.current_policy(worker) != DiscipleTrainingPolicyV2.POLICY_BALANCED:
                continue
            if organization.combat_role_for_disciple(state,worker.id) in [OrganizationSystem.ROLE_HUNTER,OrganizationSystem.ROLE_LOGISTICS]:
                continue
            if hunter_target > 0 and pve_priority_unassigned(state,worker) and pve_priority_ready(worker) and not pve_paid_preparation_blocked(state,worker):
                # A truly empty critical source may take a spare, but never
                # automatically consume the last viable hunter. Optional
                # workplaces cannot exhaust the chosen expedition reserve.
                var critical_vacancy := bool(entry["empty"]) and int(entry["need"]) >= 120
                if hunter_reserve <= 1 or (hunter_reserve <= hunter_target and not critical_vacancy):
                    continue
            if worker.work_preferences.has(str(profession)) and int(worker.work_preferences[str(profession)]) <= 0:
                continue
            # Explicit Production policy may borrow from a stocked donor
            # crew only for a vacant medicine site, never an explicit site.
            var donor: BuildingState = null
            for value in state.buildings.values():
                if value is BuildingState and value.worker_group_id == worker.work_group_id and building_system.assigned_worker_ids(state,value).has(worker.id):
                    donor = value
                    break
            if not worker.work_preferences.is_empty() and not worker.work_preferences.has(str(profession)):
                continue
            var transferred := false
            if donor != null and building_system.active_worker_ids(state,donor).has(worker.id):
                var medicine_critical := bool(entry["empty"]) and pill_deficit > 0 and profession in [PROF_HERBALISM,PROF_ALCHEMY]
                var workshop_critical := bool(entry.get("workshop_critical",false))
                var donor_resource := ""
                if donor.building_type == BuildingSystem.TYPE_MINE:
                    donor_resource = str(building_system.mine_selected_ore(donor))
                elif donor.building_type == BuildingSystem.TYPE_LINH_FOREST:
                    donor_resource = str(building_system.forest_selected_material(donor))
                var surplus := not donor_resource.is_empty() and warehouse.available_quantity(state,StringName(donor_resource)) >= maxi(40,int(workshop_inputs.get(donor_resource,0)))
                if not (medicine_critical or workshop_critical) or not surplus or not worker.work_preferences.is_empty() or worker.worksite_building_id != &"" or building_system.active_worker_ids(state,donor).size() < 2:
                    continue
                if workshop_critical:
                    # Retain a genuinely productive, healthy balanced donor;
                    # a nominal slot occupied by a cultivator is not supply.
                    var remaining_worker := false
                    var donor_profession := StringName(building_system.definition_for(donor).get("profession_id",""))
                    for other_id in building_system.active_worker_ids(state,donor):
                        if other_id == worker.id:
                            continue
                        var other: DiscipleState = state.disciples.get(other_id)
                        if other != null and pve_priority_ready(other) and DiscipleTrainingPolicyV2.current_policy(other) == DiscipleTrainingPolicyV2.POLICY_BALANCED and effective_priority(state,other,donor_profession) > 0 and other.direct_command.is_empty() and economy.live_labor_enabled(state,other):
                            remaining_worker = true
                            break
                    if not remaining_worker:
                        continue
                transferred = true
            var score := profession_level_for_state(state,worker,profession)*3 + int(worker.work_preferences.get(str(profession),1))*100
            if transferred:
                score -= 50
            if _has_profession_trait(worker,profession):
                score += 8
            var cash_need := worker.spirit_stones-economy.merchant_reserved_personal_cash(state,worker) < economy.merchant_recovery_reserve(worker)
            var observed: Dictionary = observed_rates.get(str(worker.id)+"|"+str(profession),{})
            var rate := float(observed.get("net",0))/float(maxi(1,int(observed.get("seconds",0)))) if not observed.is_empty() else -1.0
            var prefer_tie := score == best_score and ((cash_need and not best_cash_need) or (cash_need == best_cash_need and rate >= 0.0 and best_rate >= 0.0 and rate > best_rate))
            if score > best_score or prefer_tie:
                best = worker
                best_score = score
                best_cash_need = cash_need
                best_rate = rate
        if best != null:
            var former_group := best.work_group_id
            var former_site := best.worksite_building_id
            if assign_group(state,best.id,site.worker_group_id):
                if assign_worksite(state,best.id,site.id):
                    return {"ok":true,"worker_id":str(best.id),"profession":str(profession),"site_id":str(site.id)}
                assign_group(state,best.id,former_group)
                assign_worksite(state,best.id,former_site)
    return {"ok":false,"reason":"auto_assignment_no_eligible_vacancy"}

func choose_work_profession(state: SimulationState, disciple: DiscipleState) -> StringName:
    var candidates := [PROF_MINING, PROF_FORGING]
    if state.p3_7_buildings_enabled:
        candidates.append(PROF_HERBALISM)
        candidates.append(PROF_FORESTRY)
        candidates.append(PROF_ALCHEMY)
    var best := &""
    var best_score := -1.0e30
    var best_growth := -1.0
    var live_career := EconomySystem.new().live_labor_enabled(state,disciple) and DiscipleTrainingPolicyV2.current_policy(disciple) == DiscipleTrainingPolicyV2.POLICY_BALANCED
    for profession_id in candidates:
        if state.p3_7_buildings_enabled and not building_system.work_available(state, profession_id, disciple):
            continue
        var priority := effective_priority(state, disciple, profession_id)
        if priority <= 0:
            continue
        var score := float(priority) * 100.0 + float(profession_level_for_state(state, disciple, profession_id)) * 3.0
        if _has_profession_trait(disciple, profession_id):
            score += 8.0
        # Use the existing character/talent XP and work-speed modifiers,
        # not a second attribute table or invented wage rate.
        var growth := expected_profession_xp_gain(state,disciple,profession_id,1.0)*_work_speed(state,disciple,profession_id) if live_career else 0.0
        var tied := absf(score-best_score) <= 0.000001
        var prefer := growth > best_growth+0.000001 or (absf(growth-best_growth) <= 0.000001 and (best == &"" or str(profession_id) < str(best)))
        if score > best_score or (tied and prefer):
            best_score = score
            best_growth = growth
            best = profession_id
    return best

func perform_work(state: SimulationState, disciple: DiscipleState, profession_id: StringName) -> Dictionary:
    if profession_id in [PROF_TALISMAN,PROF_FORMATION]:
        return {"ok":false,"completed":false,"reason":"profession_requires_explicit_paid_order"}
    if R24EarnedGear.worker_busy(state,disciple.id):
        return {"ok":false,"reason":"r24_forge_worker_reserved"}
    if Eco01OriginVein.owns_worker(disciple):
        return {"ok":false,"reason":"eco01_origin_vein_worker_reserved"}
    if PveInjuryTreatmentV1.treatment_in_progress(state,disciple):
        return {"ok":false,"reason":"injury_treatment_time_reserved"}
    if not disciple.active_pve_encounter_id.is_empty():
        return {"ok":false,"reason":"disciple_in_v2_pve"}
    if not state.sect.workforce_enabled or disciple.region_id != &"sect" or not VALID_PROFESSIONS.has(profession_id):
        return {"ok":false, "completed":false}
    if state.p3_7_buildings_enabled and building_system.disciple_has_active_spirit_plot(state, disciple.id):
        return {"ok":false, "completed":false, "reason":"busy_spirit_plot"}
    if R24EarnedGear.enabled(state) and profession_id == PROF_FORGING:
        var template_id := R24EarnedGear.auto_forge_candidate(state,disciple)
        if template_id.is_empty():
            return {"ok":false,"completed":false,"reason":"no_funded_earned_forge_demand"}
        var order := R24EarnedGear.start_order(state,disciple.id,template_id,"craft")
        if bool(order.get("ok",false)):
            order["started"] = true
            order["completed"] = false
            if command_kind(disciple) == COMMAND_WORK and command_target(disciple) == PROF_FORGING:
                clear_command(state,disciple)
        return order
    if state.p3_7_buildings_enabled:
        if profession_id == PROF_MINING:
            return _perform_p3_7_mining(state, disciple)
        if profession_id == PROF_FORESTRY:
            return _perform_p3_7_forestry(state, disciple)
        if profession_id == PROF_ALCHEMY:
            return _perform_p3_7_alchemy(state, disciple)
        if profession_id == PROF_HERBALISM:
            return _perform_p3_7_herbalism(state, disciple)
    var duration := _work_duration(profession_id)
    if duration <= 0.0:
        return {"ok":false, "completed":false}

    var speed := _work_speed(state, disciple, profession_id)
    var key := str(profession_id)
    var progress := float(disciple.work_progress.get(key, 0.0)) + speed
    disciple.work_progress[key] = progress
    if not DiscipleRealmProgressV2.owns_v2_progression(disciple):
        disciple.stamina = maxf(0.0, disciple.stamina - 4.0)
    disciple.metrics["work_actions"] = int(disciple.metrics.get("work_actions", 0)) + 1

    var result := {"ok":true, "completed":false, "profession":key, "progress":progress}
    if progress + 0.000001 < duration:
        return result

    disciple.work_progress[key] = maxf(progress - duration, 0.0)
    var xp_gain := BASE_WORK_XP * _learning_multiplier(state, disciple, profession_id)
    disciple.profession_xp[key] = profession_xp(disciple, profession_id) + xp_gain
    disciple.metrics["work_completions"] = int(disciple.metrics.get("work_completions", 0)) + 1
    state.sect.workforce_event_count += 1
    result["completed"] = true
    result["xp_gain"] = xp_gain

    match profession_id:
        PROF_MINING:
            var produced := 1 + int(profession_level(disciple, profession_id) >= 3)
            state.sect.forge_materials["thanh_thiet"] = int(state.sect.forge_materials.get("thanh_thiet", 0)) + produced
            disciple.metrics["mining_completions"] = int(disciple.metrics.get("mining_completions", 0)) + 1
            result["produced"] = produced
        PROF_FORGING:
            var support := 1 + int(profession_level(disciple, profession_id) >= 4)
            state.sect.forge_support_points += support
            disciple.metrics["forging_completions"] = int(disciple.metrics.get("forging_completions", 0)) + 1
            result["support_points"] = support
        _:
            pass

    if command_kind(disciple) == COMMAND_WORK and command_target(disciple) == profession_id:
        clear_command(state, disciple)
    return result

func _perform_p3_7_mining(state: SimulationState, disciple: DiscipleState) -> Dictionary:
    var result := building_system.perform_mining_step(state, disciple, _work_speed(state, disciple, PROF_MINING), BASE_WORK_XP*_learning_multiplier(state,disciple,PROF_MINING))
    if bool(result.get("started",false)):
        if command_kind(disciple) == COMMAND_WORK and command_target(disciple) == PROF_MINING:
            clear_command(state,disciple)
        return result
    if not bool(result.get("ok", false)):
        return result

    var stamina_cost := maxf(float(result.get("stamina_cost", 1.0)), 0.0)
    if DiscipleRealmProgressV2.owns_v2_progression(disciple):
        # Expedition stamina cannot be spent by an in-sect mining shift.
        result["effective_stamina_cost"] = 0.0
    else:
        disciple.stamina = maxf(0.0, disciple.stamina - stamina_cost)
        result["effective_stamina_cost"] = stamina_cost
    result["work_cultivation_gain"] = _grant_p3_7_work_cultivation(state, disciple, PROF_MINING)
    # DV2-03: only an actual mining-phase minute has verified physical load.
    # Travel and haul are not active extraction. P3.7 mine ownership/slot
    # checks already succeeded inside perform_mining_step(). Legacy stays on
    # its own progression, with no V2 Body EXP bridge.
    if state.sect.v2_training_enabled and disciple.current_action == &"WORK_MINING" and DiscipleRealmProgressV2.owns_v2_progression(disciple) and str(result.get("phase", "")) == "mining":
        var body_rule = state.sect.v2_training_rules.get("body", null)
        if body_rule is Dictionary:
            var body_source := {
                "source_id": "p3_7_mine_active_extraction:%s" % str(result.get("building_id", "")),
                "source_kind": DiscipleBodyXpSourceV2.SOURCE_PRODUCTION,
                "base_body_xp_per_minute": DiscipleProgressionBalanceV2.BODY_PRODUCTION_REFERENCE_PER_MINUTE,
                "floor_costs": body_rule.get("floor_costs", {}),
                "modifiers": [],
                "active_work_verified": true
            }
            result["body_xp_result"] = DiscipleBodyXpSourceV2.commit_minute(
                state, disciple, body_source,
                "dv2:mine:active:%s:%d" % [str(disciple.id), state.tick]
            )
        else:
            result["body_xp_result"] = {"ok": false, "reason": "missing_authored_body_rule"}
    disciple.metrics["work_actions"] = int(disciple.metrics.get("work_actions", 0)) + 1
    if not bool(result.get("completed", false)):
        return result

    var key := str(PROF_MINING)
    var xp_gain := BASE_WORK_XP * _learning_multiplier(state, disciple, PROF_MINING)
    disciple.profession_xp[key] = profession_xp(disciple, PROF_MINING) + xp_gain
    disciple.metrics["work_completions"] = int(disciple.metrics.get("work_completions", 0)) + 1
    disciple.metrics["mining_completions"] = int(disciple.metrics.get("mining_completions", 0)) + 1
    state.sect.workforce_event_count += 1
    result["xp_gain"] = xp_gain

    if command_kind(disciple) == COMMAND_WORK and command_target(disciple) == PROF_MINING:
        clear_command(state, disciple)
    return result

func _perform_p3_7_forestry(state: SimulationState, disciple: DiscipleState) -> Dictionary:
    var result := building_system.perform_forestry_step(
        state, disciple, _work_speed(state, disciple, PROF_FORESTRY),
        BASE_WORK_XP*_learning_multiplier(state,disciple,PROF_FORESTRY)
    )
    if bool(result.get("started",false)):
        if command_kind(disciple) == COMMAND_WORK and command_target(disciple) == PROF_FORESTRY:
            clear_command(state,disciple)
        return result
    if not bool(result.get("ok", false)):
        return result

    var stamina_cost := maxf(float(result.get("stamina_cost", 1.0)), 0.0)
    if DiscipleRealmProgressV2.owns_v2_progression(disciple):
        result["effective_stamina_cost"] = 0.0
    else:
        disciple.stamina = maxf(0.0, disciple.stamina - stamina_cost)
        result["effective_stamina_cost"] = stamina_cost
    result["work_cultivation_gain"] = _grant_p3_7_work_cultivation(state, disciple, PROF_FORESTRY)
    disciple.metrics["work_actions"] = int(disciple.metrics.get("work_actions", 0)) + 1
    if not bool(result.get("completed", false)):
        return result

    var key := str(PROF_FORESTRY)
    var xp_gain := BASE_WORK_XP * _learning_multiplier(state, disciple, PROF_FORESTRY)
    disciple.profession_xp[key] = profession_xp(disciple, PROF_FORESTRY) + xp_gain
    disciple.metrics["work_completions"] = int(disciple.metrics.get("work_completions", 0)) + 1
    disciple.metrics["forestry_completions"] = int(disciple.metrics.get("forestry_completions", 0)) + 1
    state.sect.workforce_event_count += 1
    result["xp_gain"] = xp_gain

    if command_kind(disciple) == COMMAND_WORK and command_target(disciple) == PROF_FORESTRY:
        clear_command(state, disciple)
    return result

func _perform_p3_7_alchemy(state: SimulationState, disciple: DiscipleState) -> Dictionary:
    var xp_gain := BASE_WORK_XP * _learning_multiplier(state, disciple, PROF_ALCHEMY)
    var result := building_system.perform_alchemy_step(
        state,
        disciple,
        profession_level_for_state(state, disciple, PROF_ALCHEMY),
        _work_speed(state, disciple, PROF_ALCHEMY),
        xp_gain
    )
    if not bool(result.get("ok", false)):
        return result
    disciple.metrics["work_actions"] = int(disciple.metrics.get("work_actions", 0)) + 1
    result["work_cultivation_gain"] = _grant_p3_7_work_cultivation(state, disciple, PROF_ALCHEMY)
    if bool(result.get("started", false)) and command_kind(disciple) == COMMAND_WORK and command_target(disciple) == PROF_ALCHEMY:
        clear_command(state, disciple)
    return result

func _perform_p3_7_herbalism(state: SimulationState, disciple: DiscipleState) -> Dictionary:
    # Lock the worker's exact learning multiplier at sowing. The plot owner
    # settles this amount after a real Warehouse harvest; cancellation earns
    # nothing. Legacy plots without a stored amount are not paid twice.
    var learning := _learning_multiplier(state,disciple,PROF_HERBALISM)
    var result := building_system.perform_spirit_field_step(
        state, disciple, _work_speed(state, disciple, PROF_HERBALISM), learning
    )
    if not bool(result.get("ok", false)):
        return result
    # Harvest is part of the same crop, not a second cultivation grant.
    if str(result.get("work_kind","")) != "r9_harvest":
        result["work_cultivation_gain"] = _grant_p3_7_work_cultivation(state, disciple, PROF_HERBALISM)
    disciple.metrics["work_actions"] = int(disciple.metrics.get("work_actions", 0)) + 1
    if bool(result.get("started",false)) and command_kind(disciple) == COMMAND_WORK and command_target(disciple) == PROF_HERBALISM:
        clear_command(state, disciple)
    return result

func notify_action_completed(state: SimulationState, disciple: DiscipleState, action: StringName) -> void:
    var kind := command_kind(disciple)
    if kind == &"":
        return
    match kind:
        COMMAND_CULTIVATE:
            if action == &"CULTIVATE":
                clear_command(state, disciple)
        COMMAND_REST:
            if action == &"REST":
                clear_command(state, disciple)
        COMMAND_RETURN_SECT:
            if disciple.region_id == &"sect":
                clear_command(state, disciple)
        COMMAND_HUNT_REGION:
            if action == &"COMBAT":
                clear_command(state, disciple)
        _:
            pass

func validate_invariants(state: SimulationState) -> Array[String]:
    var errors: Array[String] = []
    if not state.sect.workforce_enabled:
        return errors
    if not VALID_POLICIES.has(state.sect.work_policy):
        errors.append("Workforce policy is invalid.")
    if state.sect.forge_support_points < 0:
        errors.append("Forge support points are negative.")
    for disciple_value in state.disciples.values():
        var disciple: DiscipleState = disciple_value
        if disciple.foundation_model_version >= FoundationSystem.MODEL_OPEN_POINTS:
            if disciple.comprehension < 0.0:
                errors.append("%s has invalid open-point comprehension." % disciple.display_name)
        elif disciple.comprehension <= 0.0 or disciple.comprehension > 1.0:
            errors.append("%s has invalid legacy comprehension." % disciple.display_name)
        if disciple.work_group_id != &"" and not state.sect.work_groups.has(str(disciple.work_group_id)):
            errors.append("%s references missing work group %s." % [disciple.display_name, disciple.work_group_id])
        for profession_id in disciple.profession_xp.keys():
            if not VALID_PROFESSIONS.has(StringName(profession_id)) or float(disciple.profession_xp[profession_id]) < 0.0:
                errors.append("%s has invalid profession XP." % disciple.display_name)
        for preference_id in disciple.work_preferences.keys():
            var preference := int(disciple.work_preferences[preference_id])
            if not VALID_PROFESSIONS.has(StringName(preference_id)) or preference < 0 or preference > 4:
                errors.append("%s has invalid work preference." % disciple.display_name)
        for progress_id in disciple.work_progress.keys():
            if not VALID_PROFESSIONS.has(StringName(progress_id)) or float(disciple.work_progress[progress_id]) < 0.0:
                errors.append("%s has invalid work progress." % disciple.display_name)
        for trait_id in disciple.profession_traits:
            if not PROFESSION_TRAITS.has(str(trait_id)):
                errors.append("%s has invalid profession trait %s." % [disciple.display_name, trait_id])
            var grade := int(disciple.profession_trait_grades.get(str(trait_id), 1))
            if grade < 1 or grade > 5:
                errors.append("%s has invalid profession trait grade for %s." % [disciple.display_name, trait_id])
        if disciple.worksite_building_id != &"":
            var assigned = state.buildings.get(str(disciple.worksite_building_id))
            if not (assigned is BuildingState):
                errors.append("%s references missing worksite %s." % [disciple.display_name, disciple.worksite_building_id])
            elif assigned.worker_group_id != disciple.work_group_id:
                errors.append("%s worksite/group assignment is inconsistent." % disciple.display_name)
        if not disciple.direct_command.is_empty():
            var kind := StringName(disciple.direct_command.get("kind", ""))
            if not VALID_COMMANDS.has(kind):
                errors.append("%s has invalid direct command." % disciple.display_name)
    return errors

func _direct_command_action(state: SimulationState, disciple: DiscipleState) -> StringName:
    var kind := command_kind(disciple)
    match kind:
        COMMAND_WORK:
            if disciple.region_id != &"sect":
                return &"RETURN_SECT"
            return _profession_action(command_target(disciple))
        COMMAND_CULTIVATE:
            if disciple.region_id != &"sect":
                return &"RETURN_SECT"
            if DiscipleRealmProgressV2.owns_v2_progression(disciple):
                # Old UI command is allowed to route to the V2 action owner,
                # but never to P2 if V2 content/profile is unavailable.
                if state.sect.v2_training_enabled and DiscipleRealmProgressV2.progression_ready(disciple):
                    return &"CULTIVATE"
                # Do not leave a rejected compatibility command stuck in an
                # endless HOLD -> EVALUATE -> HOLD loop.
                clear_command(state,disciple)
                disciple.last_decision["v2_training_result"] = {
                    "ok":false,"reason":"v2_training_not_ready"
                }
                return &""
            return &"CULTIVATE"
        COMMAND_HUNT_REGION:
            if disciple.injury_level == 1 and DiscipleRealmProgressV2.owns_v2_progression(disciple):
                return &"HOLD"
            if disciple.region_id == &"sect":
                disciple.target_region_id = command_target(disciple)
                return &"HUNT"
            if disciple.region_id == command_target(disciple):
                return &"COMBAT"
            return &"RETURN_SECT"
        COMMAND_RETURN_SECT:
            if disciple.region_id == &"sect":
                clear_command(state, disciple)
                return &""
            return &"RETURN_SECT"
        COMMAND_REST:
            if disciple.region_id != &"sect":
                return &"RETURN_SECT"
            return &"REST"
        COMMAND_HOLD:
            if disciple.region_id != &"sect":
                return &"RETURN_SECT"
            return &"HOLD"
        _:
            return &""

func _profession_action(profession_id: StringName) -> StringName:
    match profession_id:
        PROF_MINING:
            return &"WORK_MINING"
        PROF_FORGING:
            return &"WORK_FORGING"
        PROF_HERBALISM:
            return &"WORK_HERBALISM"
        PROF_FORESTRY:
            return &"WORK_FORESTRY"
        PROF_ALCHEMY:
            return &"WORK_ALCHEMY"
        _:
            return &""

func _work_duration(profession_id: StringName) -> float:
    match profession_id:
        PROF_MINING:
            return MINING_DURATION
        PROF_FORGING:
            return FORGING_DURATION
        _:
            return 0.0

func _work_speed(state: SimulationState, disciple: DiscipleState, profession_id: StringName) -> float:
    var level := profession_level_for_state(state, disciple, profession_id)
    if state.p3_7_buildings_enabled:
        return profession_modifiers.total_work_speed_factor(state, disciple, level)

    var speed := 1.0 + float(level) * 0.08
    speed *= lerpf(0.90, 1.18, clampf(disciple.comprehension, 0.0, 1.0))
    if _has_profession_trait(disciple, profession_id):
        speed *= 1.18
    if disciple.profession_traits.has(TRAIT_DILIGENT):
        speed *= 1.08
    if disciple.profession_traits.has(TRAIT_LAZY):
        speed *= 0.88
    if state.sect.disciple_traits_enabled:
        speed *= trait_system.work_speed_multiplier(state, disciple)
    return maxf(speed, 0.25)

func _learning_multiplier(state: SimulationState, disciple: DiscipleState, profession_id: StringName) -> float:
    if state.p3_7_buildings_enabled:
        return profession_modifiers.total_profession_xp_factor(state, disciple, profession_id)

    var multiplier := lerpf(0.75, 1.35, clampf(disciple.comprehension, 0.0, 1.0))
    if _has_profession_trait(disciple, profession_id):
        multiplier *= 1.25
    if state.sect.disciple_traits_enabled:
        multiplier *= trait_system.profession_learning_multiplier(state, disciple)
    return multiplier

func _grant_p3_7_work_cultivation(state: SimulationState, disciple: DiscipleState, profession_id: StringName) -> float:
    if DiscipleRealmProgressV2.owns_v2_progression(disciple):
        # USER LOCK 2026-10-09: ordinary work does NOT create a second Tu Vi
        # source. V2 passive natural Tu Vi is resolved once per simulation minute
        # by SimulationScheduler regardless of ordinary activity.
        return 0.0

    if not state.sect.cultivation_enabled:
        return 0.0
    var required := cultivation_system.required_progress(disciple)
    if required <= 0.0:
        return 0.0
    var level := p3_7_profession_level(disciple, profession_id)
    var raw_gain := required * profession_modifiers.raw_work_cultivation_ratio_per_hour(level) * ACTIVE_WORK_HOURS_PER_STEP
    return cultivation_system.add_progress(state, disciple, raw_gain)

func _has_profession_trait(disciple: DiscipleState, profession_id: StringName) -> bool:
    return profession_modifiers.profession_talent_grade(disciple,profession_id) > 0

func _ensure_profession_trait_grades(traits: Array, grades: Dictionary) -> void:
    for trait_id in traits:
        if not grades.has(str(trait_id)):
            grades[str(trait_id)] = 1

func _roll_p3_7_profession_talent_if_needed(state: SimulationState, disciple: DiscipleState) -> void:
    if _has_any_p3_7_profession_talent(disciple.profession_traits):
        return
    var source := disciple.recruitment_source
    var chance := _p3_7_talent_chance(source)
    var rng := GameRng.new(_profile_seed(state.seed, str(disciple.id), 9371))
    if rng.randf_range(0.0, 1.0) >= chance:
        return
    var pool := [TRAIT_FORGE, TRAIT_MINER, TRAIT_HERBALIST]
    var trait_id := str(pool[rng.randi_range(0, pool.size() - 1)])
    disciple.profession_traits.append(trait_id)
    disciple.profession_traits.sort()
    disciple.profession_trait_grades[trait_id] = profession_modifiers.roll_grade(rng)

func _roll_p3_7_candidate_talent_if_needed(state: SimulationState, candidate: CandidateState) -> void:
    if _has_any_p3_7_profession_talent(candidate.profession_traits):
        return
    var chance := _p3_7_talent_chance(candidate.recruitment_source)
    var rng := GameRng.new(_profile_seed(state.seed, str(candidate.id), 9371))
    if rng.randf_range(0.0, 1.0) >= chance:
        return
    var pool := [TRAIT_FORGE, TRAIT_MINER, TRAIT_HERBALIST]
    var trait_id := str(pool[rng.randi_range(0, pool.size() - 1)])
    candidate.profession_traits.append(trait_id)
    candidate.profession_traits.sort()
    candidate.profession_trait_grades[trait_id] = profession_modifiers.roll_grade(rng)

func _has_any_p3_7_profession_talent(traits: Array) -> bool:
    for id in DiscipleBirthProfileV2.PROFESSION_TALENT_IDS:
        if traits.has(id):
            return true
    return false

func _p3_7_talent_chance(source: StringName) -> float:
    if source == DiscipleGeneratorV2.SOURCE_GACHA:
        return 0.40
    if source == DiscipleGeneratorV2.SOURCE_FATE:
        return 0.50
    return 0.30

func _expire_command_if_needed(state: SimulationState, disciple: DiscipleState) -> void:
    if disciple.direct_command.is_empty():
        return
    if state.tick >= int(disciple.direct_command.get("expires_tick", state.tick + 1)):
        clear_command(state, disciple)

func _roll_traits(base_seed: int, identity: String) -> Array:
    var rng := GameRng.new(_profile_seed(base_seed, identity, 3571))
    var result: Array = []
    if rng.randf_range(0.0, 1.0) < 0.38:
        result.append(TRAIT_FORGE if rng.randi_range(0, 1) == 0 else TRAIT_MINER)
    if rng.randf_range(0.0, 1.0) < 0.24:
        var temperament := TRAIT_DILIGENT if rng.randi_range(0, 1) == 0 else TRAIT_LAZY
        if not result.has(temperament):
            result.append(temperament)
    result.sort()
    return result

func _profile_seed(base_seed: int, identity: String, offset: int) -> int:
    return base_seed + _stable_text_value(identity) * 104729 + offset

func _stable_text_value(text: String) -> int:
    var value := 0
    for index in range(text.length()):
        value = (value * 131 + text.unicode_at(index)) % 2147483629
    return value
