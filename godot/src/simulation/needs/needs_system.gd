class_name NeedsSystem
extends RefCounted

const PRIORITY_BALANCED := &"balanced"
const PRIORITY_MEDICINE := &"medicine"
const PRIORITY_SUPPLIES := &"supplies"
const VALID_PRIORITIES := [PRIORITY_BALANCED, PRIORITY_MEDICINE, PRIORITY_SUPPLIES]

const MEDICINE_CAP := 60
const SUPPLY_CAP := 90
const HEALING_PILL_ID := &"hoi_xuan_dan"
const HEALING_PILL_HP := 55.0
const LOGISTICS_INTERVAL := 30
const LODGING_EXPANSION_COST_PER_SLOT := 8
const SUPPLIED_TRAVEL_STAMINA_COST := 7.0
const UNSUPPLIED_TRAVEL_STAMINA_COST := 13.0
const MIN_REST_MULTIPLIER := 0.45

var bloodline_system := BloodlineSystem.new()
var physique_system := PhysiqueSystem.new()
var warehouse := WarehouseSystem.new()

func initialize(state: SimulationState, medicine: int = 18, supplies: int = 24, lodging: int = 6) -> void:
    state.sect.needs_enabled = true
    state.sect.medicine_stock = clampi(medicine, 0, MEDICINE_CAP)
    state.sect.supply_stock = clampi(supplies, 0, SUPPLY_CAP)
    state.sect.lodging_capacity = maxi(lodging, 1)
    if not VALID_PRIORITIES.has(state.sect.needs_priority):
        state.sect.needs_priority = PRIORITY_BALANCED

func set_priority(state: SimulationState, priority: StringName) -> bool:
    if not state.sect.needs_enabled or not VALID_PRIORITIES.has(priority):
        return false
    if state.sect.needs_priority == priority:
        return true
    state.sect.needs_priority = priority
    state.sect.needs_event_count += 1
    return true

func apply_action_modifiers(state: SimulationState, disciple: DiscipleState, scores: Dictionary) -> void:
    if not state.sect.needs_enabled:
        return

    if state.sect.supply_stock <= 0:
        scores["HUNT"] = float(scores.get("HUNT", 0.0)) - 28.0
    elif state.sect.supply_stock < maxi(3, state.disciples.size()):
        scores["HUNT"] = float(scores.get("HUNT", 0.0)) - 10.0

    if state.sect.medicine_stock <= 0 and disciple.hp < disciple.max_hp * 0.90:
        scores["HEAL"] = float(scores.get("HEAL", 0.0)) - 40.0
        scores["REST"] = float(scores.get("REST", 0.0)) + 12.0

func region_need_modifier(state: SimulationState, region: RegionState) -> float:
    if not state.sect.needs_enabled:
        return 0.0
    if state.sect.supply_stock <= 0:
        return -float(region.danger) * 30.0
    if state.sect.supply_stock < maxi(3, state.disciples.size()):
        return -float(region.danger) * 9.0
    return 0.0

func can_heal(state: SimulationState) -> bool:
    return not state.sect.needs_enabled or state.sect.medicine_stock > 0

func use_healing_pill(state: SimulationState, disciple: DiscipleState, request_sequence: int = -1) -> bool:
    if disciple != null and DiscipleRealmProgressV2.progression_ready(disciple):
        if not B3PillSatietyV1.enable(state,disciple)["ok"]: return false
        var sequence := B3PillSatietyV1.next_sequence(disciple) if request_sequence < 0 else request_sequence
        return bool(B3PillSatietyV1.consume(state,disciple,HEALING_PILL_ID,sequence)["ok"])
    return _use_healing_pill_unmetered(state,disciple)

# Legacy effect, called only after CARE budget and ownership checks when opted in.
func _use_healing_pill_unmetered(state: SimulationState, disciple: DiscipleState) -> bool:
    if not state.sect.needs_enabled or not state.sect.p3_7_resources_enabled:
        return false
    if disciple == null or disciple.region_id != &"sect" or disciple.hp >= disciple.max_hp:
        return false
    if not warehouse.consume(state, HEALING_PILL_ID, 1):
        return false
    disciple.hp = minf(disciple.max_hp, disciple.hp + HEALING_PILL_HP)
    state.sect.needs_stats["healing_pills_used"] = int(state.sect.needs_stats.get("healing_pills_used", 0)) + 1
    state.sect.needs_event_count += 1
    return true

func heal_with_medicine(state: SimulationState, disciple: DiscipleState, economy: EconomySystem) -> bool:
    if not state.sect.needs_enabled:
        return economy.heal(state, disciple)
    if state.sect.medicine_stock <= 0:
        return false
    if not economy.heal(state, disciple):
        return false

    state.sect.medicine_stock -= 1
    state.sect.needs_stats["medicine_used"] = int(state.sect.needs_stats.get("medicine_used", 0)) + 1
    state.sect.needs_event_count += 1
    return true

func prepare_departure(state: SimulationState, disciple: DiscipleState) -> bool:
    if not state.sect.needs_enabled:
        disciple.metrics.erase("p1_6_departure_supplied")
        return true

    var supplied := state.sect.supply_stock > 0
    if supplied:
        state.sect.supply_stock -= 1
        state.sect.needs_stats["supplies_used"] = int(state.sect.needs_stats.get("supplies_used", 0)) + 1
        disciple.metrics["p1_6_departure_supplied"] = 1
        if state.sect.bloodlines_enabled:
            var extra_cost := bloodline_system.extra_departure_supply_cost(state, disciple)
            var extra_used := mini(extra_cost, state.sect.supply_stock)
            if extra_used > 0:
                state.sect.supply_stock -= extra_used
                state.sect.needs_stats["supplies_used"] = int(state.sect.needs_stats.get("supplies_used", 0)) + extra_used
                disciple.metrics["bloodline_extra_supplies"] = int(disciple.metrics.get("bloodline_extra_supplies", 0)) + extra_used
    else:
        disciple.metrics["p1_6_departure_supplied"] = 0
    state.sect.needs_event_count += 1
    return supplied

func consume_travel_stamina_cost(state: SimulationState, disciple: DiscipleState) -> float:
    if not state.sect.needs_enabled:
        return 8.0
    var supplied := int(disciple.metrics.get("p1_6_departure_supplied", 0)) == 1
    disciple.metrics.erase("p1_6_departure_supplied")
    return SUPPLIED_TRAVEL_STAMINA_COST if supplied else UNSUPPLIED_TRAVEL_STAMINA_COST

func rest_recovery_multiplier(state: SimulationState) -> float:
    if not state.sect.needs_enabled:
        return 1.0
    var population := maxi(state.disciples.size(), 1)
    var ratio := float(state.sect.lodging_capacity) / float(population)
    return clampf(ratio, MIN_REST_MULTIPLIER, 1.0)

func apply_rest(
    state: SimulationState, disciple: DiscipleState,
    recover_stamina: bool = true
) -> float:
    var lodging_multiplier := rest_recovery_multiplier(state)
    var multiplier := lodging_multiplier
    if SectHallSystemV1.installed(state) and disciple != null:
        multiplier *= SectResidenceSystemV1.comfort_factor(state, disciple.id)
        multiplier *= 1.0 + SectHallSystemV1.role_effect(state, SectHallSystemV1.OFFICE_DISCIPLINE)
    if state.sect.bloodlines_enabled:
        multiplier *= bloodline_system.rest_recovery_multiplier(state, disciple)
    if state.sect.physiques_enabled:
        multiplier *= physique_system.recovery_multiplier(state, disciple)
    # V2 expedition stamina is not an ordinary in-sect rest meter. Legacy
    # callers keep the historical behavior through the default true argument.
    if recover_stamina:
        disciple.stamina = minf(100.0, disciple.stamina + 48.0 * multiplier)
    disciple.hp = minf(disciple.max_hp, disciple.hp + 5.0 * multiplier)
    disciple.metrics["rests"] = int(disciple.metrics.get("rests", 0)) + 1
    SectHallSystemV1.record_office_event(state, SectHallSystemV1.OFFICE_DISCIPLINE, true)
    if state.sect.needs_enabled and lodging_multiplier < 0.999999:
        state.sect.needs_stats["overcrowded_rests"] = int(state.sect.needs_stats.get("overcrowded_rests", 0)) + 1
        state.sect.needs_event_count += 1
    return multiplier

func process_logistics_tick(state: SimulationState) -> void:
    if not state.sect.needs_enabled or state.tick <= 0 or state.tick % LOGISTICS_INTERVAL != 0:
        return

    # P1.6 legacy logistics production is keyed from the P1.5 combat/adventure
    # role. Use the semantic accessor instead of treating role storage as a
    # profession system; P2.7+ workforce logistics remains a separate concept.
    var organization := OrganizationSystem.new()
    var funded := EconomySystem.new().r24_funded_jobs_enabled(state)
    if funded and int(state.sect.needs_stats.get("r24_last_logistics_tick",0)) == state.tick:
        return
    var logistics_count := 0
    var available_workers: Array[DiscipleState] = []
    var disciple_ids: Array = state.disciples.keys()
    disciple_ids.sort()
    for raw_id in disciple_ids:
        if organization.combat_role_for_disciple(state, StringName(raw_id)) == OrganizationSystem.ROLE_LOGISTICS:
            var worker: DiscipleState = state.disciples[raw_id]
            if funded and (worker.region_id != &"sect" or worker.hp <= 0.0 or worker.injury_level != 0 or not worker.active_job_id.is_empty() or not worker.active_pve_encounter_id.is_empty() or not worker.work_cycle_state.is_empty() or not [&"EVALUATE",&"IDLE",&"REST"].has(worker.current_action)):
                continue
            if funded and (BuildingSystem.new().disciple_has_active_spirit_plot(state,worker.id) or BuildingSystem.new().disciple_has_active_timed_recipe(state,worker.id) or not BuildingSystem.new().active_resource_timer_for_worker(state,worker.id).is_empty()):
                continue
            if funded and (not worker.v63_study_job.is_empty() or R24EarnedGear.worker_busy(state,worker.id) or DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,worker) or PveInjuryTreatmentV1.treatment_in_progress(state,worker)):
                continue
            logistics_count += 1
            available_workers.append(worker)
    if logistics_count <= 0:
        return

    var medicine_per_worker := 1
    var supplies_per_worker := 2
    match state.sect.needs_priority:
        PRIORITY_MEDICINE:
            medicine_per_worker = 3
            supplies_per_worker = 1
        PRIORITY_SUPPLIES:
            medicine_per_worker = 1
            supplies_per_worker = 4
        _:
            medicine_per_worker = 1
            supplies_per_worker = 2

    var old_medicine := state.sect.medicine_stock
    var old_supplies := state.sect.supply_stock
    if funded:
        # Retain the existing local dispatch interval and physical inventory
        # conversion. Each worker earns only for a delivered, funded batch.
        # D16 ordinary local route: 12 standard seconds, 3 LT ceiling.
        # Partial deliveries prorate effort and pay; idle intervals earn zero.
        var economy := EconomySystem.new()
        var workforce := WorkforceSystem.new()
        var full_batch := medicine_per_worker+supplies_per_worker
        for worker in available_workers:
            var job_id := "r24-logistics:%d:%s"%[state.tick,str(worker.id)]
            if state.sect.economy_a_receipts.has("wage:"+job_id):
                continue
            var medicine_units := mini(MEDICINE_CAP-state.sect.medicine_stock,medicine_per_worker)
            medicine_units = mini(medicine_units,warehouse.available_quantity(state,HEALING_PILL_ID))
            var supply_units := mini(SUPPLY_CAP-state.sect.supply_stock,supplies_per_worker)
            supply_units = mini(supply_units,warehouse.available_quantity(state,&"linh_coc"))
            var delivered := medicine_units+supply_units
            if delivered <= 0:
                continue
            var cap_cents := int(300*delivered/full_batch)
            var wage := economy.r24_service_wage_cents(state,worker,WorkforceSystem.PROF_LOGISTICS,cap_cents)
            if wage < 0 or not economy.r24_can_admit(state,wage):
                continue
            var inputs: Dictionary = {}
            if medicine_units > 0:
                inputs[str(HEALING_PILL_ID)] = medicine_units
            if supply_units > 0:
                inputs["linh_coc"] = supply_units
            if not warehouse.consume_requirements(state,inputs):
                continue
            state.sect.medicine_stock += medicine_units
            state.sect.supply_stock += supply_units
            var standard_seconds := 12.0*float(delivered)/float(full_batch)
            var xp := workforce.expected_profession_xp_gain(state,worker,WorkforceSystem.PROF_LOGISTICS,WorkforceSystem.r24_workload_base_xp(standard_seconds))
            xp *= R24EarnedGear.paid_profession_factor(state,worker,"logistics","profession_xp",wage)
            worker.profession_xp["logistics"] = workforce.profession_xp(worker,WorkforceSystem.PROF_LOGISTICS)+xp
            worker.metrics["r24_logistics_busy_until"] = state.tick+1
            worker.metrics["logistics_completions"] = int(worker.metrics.get("logistics_completions",0))+1
            worker.current_action = &"EVALUATE"
            state.sect.workforce_event_count += 1
            economy.settle_work_wage(state,worker,job_id,wage,
                {"profession":"logistics","inputs":inputs,"outputs":{"needs_medicine":medicine_units,"needs_supply":supply_units},"elapsed_ticks":1})
        state.sect.needs_stats["r24_last_logistics_tick"] = state.tick
    else:
        state.sect.medicine_stock = mini(MEDICINE_CAP, old_medicine + medicine_per_worker * logistics_count)
        state.sect.supply_stock = mini(SUPPLY_CAP, old_supplies + supplies_per_worker * logistics_count)

    var medicine_gain := state.sect.medicine_stock - old_medicine
    var supplies_gain := state.sect.supply_stock - old_supplies
    state.sect.needs_stats["medicine_produced"] = int(state.sect.needs_stats.get("medicine_produced", 0)) + medicine_gain
    state.sect.needs_stats["supplies_produced"] = int(state.sect.needs_stats.get("supplies_produced", 0)) + supplies_gain
    if medicine_gain > 0 or supplies_gain > 0:
        state.sect.needs_event_count += 1

func expand_lodging(state: SimulationState, slots: int = 1) -> bool:
    # Preserve this legacy API only for old saves. In Hall V2, bedrooms are
    # permanently owned by real Residence BuildingState instances.
    if SectHallSystemV1.installed(state):
        return false
    if not state.sect.needs_enabled or slots <= 0:
        return false
    var cost := slots * LODGING_EXPANSION_COST_PER_SLOT
    if state.sect.supply_stock < cost:
        return false

    state.sect.supply_stock -= cost
    state.sect.needs_stats["supplies_used"] = int(state.sect.needs_stats.get("supplies_used", 0)) + cost
    state.sect.lodging_capacity += slots
    state.sect.needs_stats["lodging_expansions"] = int(state.sect.needs_stats.get("lodging_expansions", 0)) + slots
    state.sect.needs_event_count += 1
    return true

func validate_invariants(state: SimulationState) -> Array[String]:
    var errors: Array[String] = []
    if not state.sect.needs_enabled:
        return errors
    if state.sect.medicine_stock < 0 or state.sect.medicine_stock > MEDICINE_CAP:
        errors.append("Medicine stock is outside the configured bounds.")
    if state.sect.supply_stock < 0 or state.sect.supply_stock > SUPPLY_CAP:
        errors.append("Supply stock is outside the configured bounds.")
    if state.sect.lodging_capacity <= 0:
        errors.append("Lodging capacity must be positive.")
    if not VALID_PRIORITIES.has(state.sect.needs_priority):
        errors.append("Sect needs priority is invalid.")
    for value in state.sect.needs_stats.values():
        if int(value) < 0:
            errors.append("Sect needs statistics cannot be negative.")
            break
    return errors
