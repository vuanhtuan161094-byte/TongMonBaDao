class_name SX01PillPolicy
extends RefCounted

# SX-01 is a policy over the EXISTING Warehouse, Alchemy and B3 consumers.
# It never grants items, HP or Tu Vi; legacy saves without this policy stay off.
const VERSION := 1
const HXD := &"hoi_xuan_dan"
const TQD := &"tu_khi_dan"
const DEFAULTS := {
    "version": VERSION,
    "enabled": true,
    "auto_production": true,
    # Conservative default keeps previous O8/legacy recipe behavior until
    # Tông Chủ explicitly selects demand mode in the Alchemy UI.
    "recipe_mode": "fixed",
    "target_hoi_xuan_dan": 6,
    "target_tu_khi_dan": 12,
    "auto_use_hoi_xuan_dan": true,
    "auto_use_tu_khi_dan": true,
    "heal_hp_percent": 60,
    "auto_tu_khi_per_day": 2,
    "medical_soft_reserve": 2,
    "auto_day": -1,
    "auto_tu_khi_used": {},
    "priority_tuvi_ids": {}
}

static func install_new_game(state: SimulationState) -> void:
    if state == null or not state.sect.p3_7_resources_enabled or not state.sect.v2_training_enabled:
        return
    if state.sect.sx01_pill_policy.is_empty():
        state.sect.sx01_pill_policy = DEFAULTS.duplicate(true)

static func active(state: SimulationState) -> bool:
    return state != null and state.sect != null and state.sect.p3_7_resources_enabled \
        and int(state.sect.sx01_pill_policy.get("version", 0)) == VERSION \
        and bool(state.sect.sx01_pill_policy.get("enabled", false))

static func configure(state: SimulationState, key: String, value: Variant) -> Dictionary:
    if not active(state):
        return {"ok": false, "reason": "sx01_not_enabled"}
    var config := state.sect.sx01_pill_policy
    if not DEFAULTS.has(key) or key in ["version", "auto_day", "auto_tu_khi_used"]:
        return {"ok": false, "reason": "sx01_invalid_key"}
    var old = DEFAULTS[key]
    if old is bool:
        if not (value is bool):
            return {"ok": false, "reason": "sx01_wrong_type"}
    elif old is int:
        if not (value is int):
            return {"ok": false, "reason": "sx01_wrong_type"}
        var maximum := 1000 if key.begins_with("target_") else 100
        if key == "auto_tu_khi_per_day":
            maximum = 20
        if key == "medical_soft_reserve":
            maximum = 100
        if int(value) < 0 or int(value) > maximum or (key == "heal_hp_percent" and (int(value) < 40 or int(value) > 80)):
            return {"ok": false, "reason": "sx01_out_of_range"}
    elif key == "recipe_mode":
        if not (value is String) or not ["demand", "fixed"].has(value):
            return {"ok": false, "reason": "sx01_invalid_mode"}
    else:
        return {"ok": false, "reason": "sx01_wrong_type"}
    config[key] = value
    return {"ok": true, "key": key, "value": value}

# Tu Vi priority may be granted to a resting / HOLD disciple; cultivation
# actively running stays blocked by the original B3 busy gate.
static func set_tuvi_priority(state: SimulationState, disciple_id: StringName, enabled: bool) -> Dictionary:
    if not active(state) or not state.disciples.has(disciple_id):
        return {"ok": false, "reason": "sx01_invalid_priority_target"}
    var flags: Dictionary = state.sect.sx01_pill_policy.get("priority_tuvi_ids", {})
    if enabled:
        flags[str(disciple_id)] = true
    else:
        flags.erase(str(disciple_id))
    state.sect.sx01_pill_policy["priority_tuvi_ids"] = flags
    return {"ok": true, "disciple_id": str(disciple_id), "enabled": enabled}

static func funded_demand_active(state: SimulationState) -> bool:
    return active(state) and EconomySystem.new().r24_funded_jobs_enabled(state) \
        and not BuildingSystem.new().sx_v55_bulk_enabled(state)

static func _owned_cultivation_realms(state: SimulationState) -> Array[int]:
    var result: Array[int] = []
    for actor in state.disciples.values():
        if not DiscipleRealmProgressV2.progression_ready(actor):
            continue
        var realm := int((actor as DiscipleState).v2_realm_progress.get("cultivation",{}).get("realm",0))
        if realm >= 1 and realm <= MedicineCatalogueV2.MAX_REALM and not result.has(realm):
            result.append(realm)
    result.sort()
    return result

# Existing sect-wide targets are distributed by occupied realm population.
# Rounding up gives every occupied tier one useful pill when target > 0;
# excess from rounding is bounded by the number of occupied tiers minus one.
static func realm_demand_target(target: int, members: int, population: int) -> int:
    if target <= 0 or members <= 0 or population <= 0:
        return 0
    return ceili(float(target)*float(members)/float(population))

static func stock_plan(state: SimulationState, hall: BuildingState, graded: bool = true) -> Dictionary:
    var warehouse := WarehouseSystem.new()
    var held_hxd := warehouse.quantity(state, HXD)
    var held_tqd := warehouse.quantity(state, TQD)
    var pending_hxd := 0
    var pending_tqd := 0
    var realms: Array[int] = []
    if graded and funded_demand_active(state):
        realms = _owned_cultivation_realms(state)
    var legacy_heal_counts := true
    if not realms.is_empty():
        # A healthy patient can still need a legacy pill later, so use its
        # maximum possible effect against the existing auto-use threshold.
        legacy_heal_counts = false
        for actor in state.disciples.values():
            if DiscipleRealmProgressV2.progression_ready(actor) and is_finite(actor.max_hp) and actor.max_hp > 0.0 and float(NeedsSystem.HEALING_PILL_HP)/actor.max_hp >= MedicineAllocationV2.MIN_LEGACY_AUTO_HEAL_RATIO:
                legacy_heal_counts = true
                break
        if not legacy_heal_counts:
            held_hxd = 0
    var by_realm: Dictionary = {}
    for realm in realms:
        var row := {"heal":0,"tuvi":0}
        for family in [MedicineCatalogueV2.FAMILY_HEAL,MedicineCatalogueV2.FAMILY_TUVI]:
            for quality in range(1,MedicineCatalogueV2.MAX_QUALITY+1):
                row[family] = int(row[family])+warehouse.quantity(state,MedicineCatalogueV2.item_id(family,realm,quality))
        held_hxd += int(row["heal"])
        held_tqd += int(row["tuvi"])
        by_realm[realm] = row
    var sites: Array = [hall] if hall != null else []
    if not realms.is_empty():
        # Targets are sect-wide, never multiplied by realm or number of halls.
        sites = BuildingSystem.new()._buildings_of_type(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    for site in sites:
        for raw_job in BuildingSystem.new().alchemy_jobs(state,site):
            if not raw_job is Dictionary:
                continue
            var resource_id := StringName(raw_job.get("output_resource_id",""))
            var quantity := maxi(int(raw_job.get("output_quantity",0)),0)
            var parsed := MedicineCatalogueV2.parse_item(resource_id)
            var family := str(parsed.get("family",""))
            var realm := int(parsed.get("realm",0))
            if resource_id == HXD:
                if legacy_heal_counts:
                    pending_hxd += quantity
            elif resource_id == TQD:
                pending_tqd += quantity
            elif by_realm.has(realm) and family in [MedicineCatalogueV2.FAMILY_HEAL,MedicineCatalogueV2.FAMILY_TUVI]:
                by_realm[realm][family] = int(by_realm[realm][family])+quantity
                if family == MedicineCatalogueV2.FAMILY_HEAL:
                    pending_hxd += quantity
                else:
                    pending_tqd += quantity
    var policy := state.sect.sx01_pill_policy
    var target_heal := int(policy.get("target_hoi_xuan_dan",0))
    var target_tuvi := int(policy.get("target_tu_khi_dan",0))
    var deficit_heal := maxi(0,target_heal-held_hxd-pending_hxd)
    var deficit_tuvi := maxi(0,target_tuvi-held_tqd-pending_tqd)
    var realm_deficits: Dictionary = {}
    # Graded medicine is consumable only at the matching realm. A surplus
    # at realm 1 must not satisfy a shortage at realm 30. Keep single-realm
    # and legacy behavior; multi-realm targets use actual member counts.
    if realms.size() > 1 and EconomySystem.new().live_business_enabled(state):
        var members: Dictionary = {}
        var population := 0
        for actor in state.disciples.values():
            if not DiscipleRealmProgressV2.progression_ready(actor) or (actor as DiscipleState).hp <= 0.0:
                continue
            var realm := int((actor as DiscipleState).v2_realm_progress.get("cultivation",{}).get("realm",0))
            if not by_realm.has(realm):
                continue
            members[realm] = int(members.get(realm,0))+1
            population += 1
        deficit_heal = 0
        deficit_tuvi = 0
        for realm in realms:
            var count := int(members.get(realm,0))
            var row: Dictionary = by_realm[realm]
            var missing_heal := maxi(0,realm_demand_target(target_heal,count,population)-int(row["heal"]))
            var missing_tuvi := maxi(0,realm_demand_target(target_tuvi,count,population)-int(row["tuvi"]))
            realm_deficits[realm] = {"heal":missing_heal,"tuvi":missing_tuvi}
            deficit_heal += missing_heal
            deficit_tuvi += missing_tuvi
    return {"held_hxd":held_hxd,"held_tqd":held_tqd,
        "pending_hxd":pending_hxd,"pending_tqd":pending_tqd,
        "deficit_hxd":deficit_heal,"deficit_tqd":deficit_tuvi,
        "graded_by_realm":by_realm,"realm_deficits":realm_deficits}

# The existing auto-use owner already prefers these exact HEAL/TUVI families.
# Demand chooses their authored recipes for actually owned realms; it never
# converts a legacy pill, changes a potency/BOM or invents per-realm quotas.
static func funded_demand_plan(state: SimulationState, hall: BuildingState,
        worker: DiscipleState = null, require_inputs: bool = true) -> Dictionary:
    if not funded_demand_active(state) or hall == null or hall.status != BuildingSystem.STATUS_ACTIVE or not bool(hall.production_state.get("recipe_enabled",true)) or not bool(state.sect.sx01_pill_policy.get("auto_production",false)) or str(state.sect.sx01_pill_policy.get("recipe_mode","")) != "demand":
        return {}
    var stock := stock_plan(state,hall)
    var families: Array[String] = []
    var reserve := maxi(int(state.sect.sx01_pill_policy.get("medical_soft_reserve",0)),0)
    if int(stock["deficit_hxd"]) > 0 and int(stock["held_hxd"]) < reserve:
        families.append(MedicineCatalogueV2.FAMILY_HEAL)
    if int(stock["deficit_tqd"]) > 0:
        families.append(MedicineCatalogueV2.FAMILY_TUVI)
    if int(stock["deficit_hxd"]) > 0 and not families.has(MedicineCatalogueV2.FAMILY_HEAL):
        families.append(MedicineCatalogueV2.FAMILY_HEAL)
    var buildings := BuildingSystem.new()
    var workforce := WorkforceSystem.new()
    var economy := EconomySystem.new()
    var warehouse := WarehouseSystem.new()
    var workers: Array = [worker] if worker != null else []
    if worker == null:
        for id in buildings.active_worker_ids(state,hall):
            var alchemist: DiscipleState = state.disciples.get(id)
            if alchemist == null or alchemist.hp <= 0.0 or alchemist.region_id != &"sect" or workforce.command_kind(alchemist) != &"" or workforce.effective_priority(state,alchemist,WorkforceSystem.PROF_ALCHEMY) <= 0:
                continue
            # Material planning grants no work. A temporarily busy assigned
            # alchemist still owns future ingredient demand.
            if require_inputs and (not buildings.can_disciple_work(state,hall,alchemist) or buildings.disciple_has_active_timed_recipe(state,alchemist.id) or not R24EarnedGear.worker_available_for_mentoring(state,alchemist)):
                continue
            workers.append(alchemist)
    for family in families:
        var realms := _owned_cultivation_realms(state)
        realms.sort_custom(func(a,b):
            var held_a := int(stock.get("graded_by_realm",{}).get(a,{}).get(family,0))
            var held_b := int(stock.get("graded_by_realm",{}).get(b,{}).get(family,0))
            return a < b if held_a == held_b else held_a < held_b
        )
        var realm_deficits: Dictionary = stock.get("realm_deficits",{})
        for realm in realms:
            if not realm_deficits.is_empty() and int(realm_deficits.get(realm,{}).get(family,0)) <= 0:
                continue
            var recipe := MedicineCatalogueV2.recipe_id(family,realm)
            if not buildings.alchemy_registry.has(recipe) or hall.level < buildings.alchemy_registry.required_hall_level(recipe):
                continue
            for actor in workers:
                if not DiscipleRealmProgressV2.progression_ready(actor):
                    continue
                var level := workforce.profession_level_for_state(state,actor,WorkforceSystem.PROF_ALCHEMY)
                if level < buildings.alchemy_registry.required_profession_level(recipe):
                    continue
                var plan := buildings._v57_alchemy_plan(state,hall,recipe,level)
                if not bool(plan.get("ok",false)):
                    continue
                var output := StringName(plan.get("output_resource_id",""))
                var quality := int(MedicineCatalogueV2.parse_item(output).get("quality",0))
                var wage := economy.r24_quote_cents(state,actor,WorkforceSystem.PROF_ALCHEMY,str(recipe),quality)
                if wage >= 0 and economy.live_labor_enabled(state,actor):
                    wage = 0
                if wage < 0 or not economy.r24_can_admit(state,wage) or bool(warehouse.rule(state,output).get("locked",false)):
                    continue
                if int(plan.get("unit_schema",0)) == 3 and (int(actor.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(plan.get("prep_realm",1)) or not economy.live_labor_enabled(state,actor)):
                    continue
                if require_inputs and not buildings.alchemy_plan_has_inputs(state,plan):
                    continue
                plan["recipe_id"] = str(recipe)
                return plan
    return {}

# Pure read-only planner. This is called in work_available too, where no
# recipe selection or other persistent state may be mutated.
static func planned_recipe(state: SimulationState, hall: BuildingState, worker: DiscipleState = null) -> StringName:
    if not active(state) or not bool(state.sect.sx01_pill_policy.get("auto_production", false)) \
        or str(state.sect.sx01_pill_policy.get("recipe_mode", "fixed")) != "demand":
        return StringName(hall.production_state.get("recipe_id", "hoi_xuan_dan"))
    if funded_demand_active(state) and (worker == null or DiscipleRealmProgressV2.owns_v2_progression(worker)):
        return StringName(funded_demand_plan(state,hall,worker).get("recipe_id",""))
    var plan := stock_plan(state,hall,false)
    var warehouse := WarehouseSystem.new()
    var registry := AlchemyRecipeRegistry.new()
    var reserve := maxi(int(state.sect.sx01_pill_policy.get("medical_soft_reserve", 0)), 0)
    var priorities: Array[StringName] = []
    if int(plan["deficit_hxd"]) > 0 and int(plan["held_hxd"]) < reserve:
        priorities.append(HXD)
    if int(plan["deficit_tqd"]) > 0:
        priorities.append(TQD)
    if int(plan["deficit_hxd"]) > 0 and not priorities.has(HXD):
        priorities.append(HXD)
    for recipe_id in priorities:
        if warehouse.can_consume_requirements(state, registry.inputs(recipe_id)):
            return recipe_id
    return &""

static func _care_owns(state: SimulationState, disciple_id: StringName) -> bool:
    var care = state.sect.b3_hunt.get("care", {})
    return care is Dictionary and str(care.get("disciple_id", "")) == str(disciple_id) \
        and (bool(care.get("auto_heal", false)) or bool(care.get("auto_hunt", false)))

static func review(state: SimulationState) -> void:
    if not active(state) or state.tick <= 0 or state.tick % 5 != 0:
        return
    var policy := state.sect.sx01_pill_policy
    if not bool(policy.get("auto_use_hoi_xuan_dan", false)) and not bool(policy.get("auto_use_tu_khi_dan", false)):
        return
    var day := int(state.tick / B3PillSatietyV1.DAY_TICKS)
    if int(policy.get("auto_day", -1)) != day:
        policy["auto_day"] = day
        policy["auto_tu_khi_used"] = {}
    var used_today: Dictionary = policy.get("auto_tu_khi_used", {})
    var warehouse := WarehouseSystem.new()
    var ids: Array = state.disciples.keys()
    # Stable ordering across Save/Reload; prioritize the most injured first.
    ids.sort_custom(func(a, b):
        var da: DiscipleState = state.disciples[a]
        var db: DiscipleState = state.disciples[b]
        var ra := da.hp / maxf(da.max_hp, 1.0)
        var rb := db.hp / maxf(db.max_hp, 1.0)
        return str(a) < str(b) if is_equal_approx(ra, rb) else ra < rb
    )
    for id in ids:
        var disciple: DiscipleState = state.disciples[id]
        if not DiscipleRealmProgressV2.progression_ready(disciple) or _care_owns(state, disciple.id):
            continue
        var original_busy := B3MedicalAutoplayV1.busy(state, disciple)
        if original_busy and not B3PillSatietyV1.safe_cultivation_pill_window(state, disciple):
            continue
        var hp_ratio := disciple.hp / maxf(disciple.max_hp, 1.0)
        if not original_busy and bool(policy.get("auto_use_hoi_xuan_dan", false)) and state.sect.needs_enabled \
            and hp_ratio <= float(policy.get("heal_hp_percent", 60)) / 100.0 \
            and disciple.hp < disciple.max_hp:
            if bool(B3PillSatietyV1.enable(state, disciple).get("ok", false)):
                var medicine_id := MedicineAllocationV2.best_available(state, disciple, MedicineCatalogueV2.FAMILY_HEAL, true)
                # The legacy +55 HP pill must not be wasted on huge late
                # health pools. Do not change manual use or graded heals.
                if medicine_id == &"" and warehouse.available_quantity(state, HXD) > 0 \
                    and MedicineAllocationV2.legacy_heal_useful_for_auto(disciple):
                    medicine_id = HXD
                if medicine_id != &"":
                    var healed := EconomySystem.new().merchant_consume_pill(state, disciple, medicine_id, B3PillSatietyV1.next_sequence(disciple))
                    if bool(healed.get("ok", false)) and not bool(healed.get("replay", false)):
                        continue
        # Only explicitly Chuyên Tu disciples auto-consume Tụ Khí Đan;
        # everyone else still earns passive Tu Vi and can receive manual pills.
        var selected: Dictionary = policy.get("priority_tuvi_ids", {})
        if not bool(policy.get("auto_use_tu_khi_dan", false)) or (
            disciple.current_action != &"CULTIVATE" and not bool(selected.get(str(disciple.id), false))
        ):
            continue
        var count := int(used_today.get(str(disciple.id), 0))
        if count >= int(policy.get("auto_tu_khi_per_day", 2)):
            continue
        if not bool(B3PillSatietyV1.enable(state, disciple).get("ok", false)):
            continue
        var tuvi_pill := MedicineAllocationV2.best_available(state, disciple, MedicineCatalogueV2.FAMILY_TUVI, true)
        if tuvi_pill == &"" and warehouse.available_quantity(state, TQD) > 0:
            tuvi_pill = TQD
        if tuvi_pill == &"":
            continue
        var consumed := EconomySystem.new().merchant_consume_pill(state, disciple, tuvi_pill, B3PillSatietyV1.next_sequence(disciple))
        if bool(consumed.get("ok", false)) and not bool(consumed.get("replay", false)):
            used_today[str(disciple.id)] = count + 1
    policy["auto_tu_khi_used"] = used_today
