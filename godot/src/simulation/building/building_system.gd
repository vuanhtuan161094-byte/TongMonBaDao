class_name BuildingSystem
extends RefCounted

const TYPE_MAIN_HALL := &"main_hall"
const TYPE_RESIDENCE := &"residence"
const TYPE_MINE := &"mine"
const TYPE_LINH_FOREST := &"linh_forest"
const TYPE_ALCHEMY_HALL := &"alchemy_hall"
const TYPE_R24_FORGE := &"r24_forge"
const TYPE_SPIRIT_FIELD := &"spirit_field"
const TYPE_GUIDANCE_PLATFORM := &"dan_tien_dai"
const TYPE_BODY_TRAINING := &"ren_than_duong"

const PROF_MINING := &"mining"
const PROF_FORESTRY := &"forestry"
const PROF_ALCHEMY := &"alchemy"
const PROF_HERBALISM := &"herbalism"

const STATUS_ACTIVE := &"active"
const STATUS_UPGRADING := &"upgrading"
# DD-09: House construction is an actual persisted lifecycle, distinct from
# upgrades; houses are not rentable until construction is completed.
const STATUS_CONSTRUCTING := &"constructing"
const VALID_STATUSES := [STATUS_ACTIVE, STATUS_UPGRADING, STATUS_CONSTRUCTING]

const MILESTONE_LEVELS := [10, 20, 30, 50, 75, 100]

# Named resources remain explicit. P3.7B uses WarehouseSystem as the sole
# stackable-resource authority; legacy buckets are fallback-only for old direct states.
const MATERIAL_WOOD := "linh_moc"
const MATERIAL_ORE := "thanh_thiet"
# Only mineral resources already registered in ResourceRegistry are selectable.
# Existing saves remain Thanh Thiết by default. Huyền Thiết unlocks at Mine Lv10.
const MINE_ORE_OPTIONS := {
    "thanh_thiet": {"required_level": 1, "batch_percent": 100},
    "ore_r01_c2": {"required_level": 1, "batch_percent": 100},
    "huyen_thiet": {"required_level": 10, "batch_percent": 50},
    "ore_r02_c2": {"required_level": 10, "batch_percent": 50},
    "than_mach_tinh": {"required_level": 70, "batch_percent": 100}
}

# R23 deep-vein contract: single physical primary Mine, two units per job.
const R24_DEEP_ORE := &"than_mach_tinh"
const R24_DEEP_CAPACITY := 16
const R24_DEEP_BATCH := 2
const R24_DEEP_REGROW_TICKS := 16
# D16 R24 source rows: actual finite ordinary nodes, scoped to each paid
# worksite. Seconds are rounded only for the existing minute scheduler.
const R8_FINITE_SOURCES := {
    "linh_moc":{"capacity":24,"batch":2,"regrow":2,"interval":8,"seconds":4},
    "thanh_thiet":{"capacity":24,"batch":2,"regrow":2,"interval":8,"seconds":8},
    "huyen_thiet":{"capacity":12,"batch":1,"regrow":1,"interval":8,"seconds":8}
}
# Existing real forestry timer/carry-cycle output is controlled per BUILDING,
# not a new production authority. Legacy Forest defaults to Linh Moc.
const FOREST_MATERIAL_OPTIONS := {
    "linh_moc":{"required_level":1,"batch_percent":100},
    "forest_r01_wood2":{"required_level":1,"batch_percent":100},
    "forest_r02_wood":{"required_level":10,"batch_percent":100},
    "forest_r02_wood2":{"required_level":10,"batch_percent":100}
}

# SX-V55 opt-in replaces only NEW authentic Economy-A timer/plot envelopes.
# Historic PR #8 five owner-approved plans; one existing BuildingSystem authority.
# Existing carry cycles, timed jobs, planted plots and previously purchased
# resources retain their frozen quantities and finish ticks across cold Save.
const SX_V55_BULK_POLICY := "sx_v55_bulk_production"
const SX_V55_COMMON_SCALE := 1000
const SX_V55_COMMON_IDS := ["linh_moc","thanh_thiet","thanh_linh_thao"]
const SX_V55_BULK_PLANS := {
    "thanh_thiet":{"producer":"mine","cycle_ticks":60,"yield":10000,"plan_id":"mine_thanh_thiet_t1"},
    "linh_moc":{"producer":"linh_forest","cycle_ticks":60,"yield":8000,"plan_id":"forest_linh_moc_t1"},
    "linh_coc":{"producer":"spirit_field","cycle_ticks":60,"yield":2500,"plan_id":"field_linh_coc_t1"},
    "thanh_linh_thao":{"producer":"spirit_field","cycle_ticks":90,"yield":2000,"plan_id":"field_thanh_linh_thao_t1"},
    "tu_van_thao":{"producer":"spirit_field","cycle_ticks":180,"yield":1000,"plan_id":"field_tu_van_thao_t1"}
}

func sx_v55_bulk_enabled(state: SimulationState) -> bool:
    return state != null and state.sect.economy_a_enabled and state.sect.p3_7_resources_enabled \
        and bool(state.sect.economy_a_policy.get(SX_V55_BULK_POLICY,false))

# One opt-in per EXISTING save, not a second scheduler or producer. It neither
# debits nor grants anything. The 30-realm LT2/W2/T2 policy remains disabled.
func sx_v55_enable_bulk(state: SimulationState) -> Dictionary:
    if state == null or not state.p3_7_buildings_enabled or not state.sect.economy_a_enabled \
        or not state.sect.p3_7_resources_enabled:
        return {"ok":false,"reason":"canonical_economy_required"}
    if sx_v55_bulk_enabled(state):
        return {"ok":true,"already_enabled":true}
    var registry := ResourceRegistry.new()
    for resource_id in SX_V55_BULK_PLANS.keys():
        if not registry.has(StringName(resource_id)):
            return {"ok":false,"reason":"missing_real_resource","id":resource_id}
        var plan: Dictionary = SX_V55_BULK_PLANS[resource_id]
        var producer := StringName(plan.get("producer",""))
        if producer == TYPE_SPIRIT_FIELD:
            if not crop_registry.has(StringName(resource_id)):
                return {"ok":false,"reason":"missing_real_crop","id":resource_id}
        elif producer == TYPE_MINE and not MINE_ORE_OPTIONS.has(resource_id):
            return {"ok":false,"reason":"missing_mine_source","id":resource_id}
        elif producer == TYPE_LINH_FOREST and not FOREST_MATERIAL_OPTIONS.has(resource_id):
            return {"ok":false,"reason":"missing_forest_source","id":resource_id}
        if primary_building(state,producer) == null:
            return {"ok":false,"reason":"missing_real_worksite","id":resource_id}
    var next_policy := state.sect.economy_a_policy.duplicate(true)
    next_policy[SX_V55_BULK_POLICY] = true
    state.sect.economy_a_policy = next_policy
    state.sect.economy_a_event_count += 1
    return {"ok":true,"enabled":true,"existing_jobs_unchanged":true}

# Selection and ownership are governed by existing Mine/Forest/Field rules.
# Nonbasic r1/r2 sources keep their old per-ID yield until independently
# approved; no r3+ generic mapping, generated resource or fake source is added.
func sx_v55_plan(state: SimulationState, producer: BuildingState, item_id: StringName) -> Dictionary:
    if not sx_v55_bulk_enabled(state) or producer == null:
        return {}
    var plan: Dictionary = SX_V55_BULK_PLANS.get(str(item_id),{})
    if plan.is_empty() or StringName(plan.get("producer","")) != producer.building_type:
        return {}
    if producer.building_type == TYPE_SPIRIT_FIELD:
        if not crop_registry.eligible_crop_ids(producer.level).has(item_id):
            return {}
    elif producer.building_type == TYPE_MINE:
        if mine_selected_ore(producer) != item_id:
            return {}
    elif producer.building_type == TYPE_LINH_FOREST:
        if forest_selected_material(producer) != item_id:
            return {}
    return plan

# Bulk mode changes the *cost of NEW orders only*. Already-started Alchemy
# and other jobs keep their frozen input receipt; rare/catalyst/heart unchanged.
func sx_v55_common_requirements(state: SimulationState, original: Dictionary) -> Dictionary:
    var result := original.duplicate(true)
    if not sx_v55_bulk_enabled(state):
        return result
    for raw_id in result.keys():
        if str(raw_id) in SX_V55_COMMON_IDS:
            result[raw_id] = maxi(int(result[raw_id]),0) * SX_V55_COMMON_SCALE
    return result

# V5.5-D tab 04_NangCap342: the approved monetary DENOMINATION is ×1,000
# (Hall Lv1→2 = 580,000, Field = 21,000, Mine/Forest = 24,000).
# Apply only to NEW explicitly QA-gated r1/r2 upgrade requests. Never
# migrate/charge an in-flight legacy upgrade or change Warehouse material IDs.
func sx_v55_upgrade_cost(state: SimulationState, building: BuildingState) -> Dictionary:
    var cost := sx_v55_common_requirements(state,upgrade_cost(building))
    if not cost.is_empty() and EconomySystem.new().sx_v55_r12_enabled(state):
        var base_stones := maxi(0,int(cost.get("spirit_stones",0)))
        if base_stones > int(EconomySystem.V2_MAX_STONES/SX_V55_COMMON_SCALE):
            return {}
        cost["spirit_stones"] = base_stones*SX_V55_COMMON_SCALE
    return cost

# Stock policy follows only real scaled consumers, not the size of the
# producer batch. Linh Cốc and Tử Vân Thảo use their original unscaled
# sinks/recipes; multiplying their stock goals would perpetually overplant.
func sx_v55_crop_stock_target(state: SimulationState, crop_id: StringName) -> int:
    var target := crop_registry.stock_target(crop_id)
    if sx_v55_bulk_enabled(state) and crop_id == SpiritCropRegistry.CROP_THANH_LINH_THAO:
        target *= SX_V55_COMMON_SCALE
    return target

const MATERIAL_TAM_MACH_BAN := "tam_mach_ban"
const MATERIAL_HERB := "thanh_linh_thao"
const MATERIAL_LINH_TUYEN_HEART := "linh_tuyen_chi_tam"
const MATERIAL_LINH_TUYEN_FRAGMENT := "linh_tuyen_chi_tam_manh"
const LINH_TUYEN_FRAGMENT_PER_HEART := 100
const LINH_TUYEN_FRAGMENT_BASE_CHANCE := 0.05

# Legacy A2 phase names remain only for old-save migration.
const SPIRIT_PHASE_GROWING := &"growing"
const SPIRIT_PHASE_HARVEST_READY := &"harvest_ready"

const FIELD_POLICY_AUTO_DEMAND := &"auto_demand"
const FIELD_POLICY_PRIORITY := &"priority"
const FIELD_POLICY_FIXED := &"fixed"
const VALID_FIELD_POLICIES := [FIELD_POLICY_AUTO_DEMAND, FIELD_POLICY_PRIORITY, FIELD_POLICY_FIXED]

const PLOT_EMPTY := &"empty"
const PLOT_GROWING := &"growing"

# Milestone specialty components. Spirit Field reuses one clear component
# across all major thresholds, with quantity increasing by milestone level.
const MILESTONE_COMPONENTS := {
    "mine": {
        # A real repeatable component source is now available at the NPC market.
        # Keep the original one-board cost at Lv10; higher gates use one board
        # provisionally, not nonexistent resources or automatic free unlocks.
        10: MATERIAL_TAM_MACH_BAN,
        20: MATERIAL_TAM_MACH_BAN,
        30: MATERIAL_TAM_MACH_BAN,
        50: MATERIAL_TAM_MACH_BAN,
        75: MATERIAL_TAM_MACH_BAN,
        100: MATERIAL_TAM_MACH_BAN
    },
    "spirit_field": {
        10: MATERIAL_LINH_TUYEN_HEART,
        20: MATERIAL_LINH_TUYEN_HEART,
        30: MATERIAL_LINH_TUYEN_HEART,
        50: MATERIAL_LINH_TUYEN_HEART,
        75: MATERIAL_LINH_TUYEN_HEART,
        100: MATERIAL_LINH_TUYEN_HEART
    }
}

const DEFINITIONS := {
    "r24_forge": {"name":"Luyện Khí Điện","max_level":100,"worker_group_id":"forge_hall",
        "base_worker_slots":2,"worker_slot_every":10,"upgrade_enabled":false,
        "requires_milestone_component":false,"base_wood_cost":8,"base_ore_cost":10,"base_stone_cost":30},
    "main_hall": {
        "name": "Tông Môn Đại Điện",
        "max_level": 100,
        "worker_group_id": "",
        "base_worker_slots": 0,
        "worker_slot_every": 0,
        # DD-01 early implementation prices are provisional; never imply approved long-term balance.
        "base_wood_cost": 25,
        "base_ore_cost": 20,
        "base_stone_cost": 500,
        "base_upgrade_work": 8.0,
        "upgrade_work_per_level": 2.0,
        "upgrade_enabled": true,
        "requires_milestone_component": false
    },
    "residence": {
        "name": "Đệ Tử Xá", "max_level": 100,
        "worker_group_id": "", "base_worker_slots": 0,
        "worker_slot_every": 0,
        "base_wood_cost": 35, "base_ore_cost": 25,
        "base_stone_cost": 500, "base_upgrade_work": 8.0,
        "upgrade_work_per_level": 2.0, "upgrade_enabled": true,
        "requires_milestone_component": false
    },
    "mine": {
        "name": "Mỏ Linh Khoáng",
        "max_level": 100,
        "worker_group_id": "mining_crew",
        "profession_id": "mining",
        "job_model": "carry_cycle",
        "resource_id": MATERIAL_ORE,
        "cycle_phases": ["travel_out", "mining", "haul_back"],
        "cycle_work_phase": "mining",
        "base_worker_slots": 2,
        "worker_slot_every": 5,
        "base_wood_cost": 4,
        "base_ore_cost": 6,
        "base_stone_cost": 20,
        "base_upgrade_work": 8.0,
        "upgrade_work_per_level": 2.0,
        "work_distance": 8.0,
        "haul_distance": 6.0,
        "base_work_duration": 4.0,
        "base_batch_units": 2
    },
    "linh_forest": {
        "name": "Linh Lâm",
        "max_level": 100,
        "worker_group_id": "forestry_crew",
        "profession_id": "forestry",
        "job_model": "carry_cycle",
        "resource_id": MATERIAL_WOOD,
        "cycle_phases": ["travel_out", "harvesting", "haul_back"],
        "cycle_work_phase": "harvesting",
        "base_worker_slots": 2,
        "worker_slot_every": 5,
        "work_distance": 8.0,
        "haul_distance": 6.0,
        "base_work_duration": 4.0,
        "base_batch_units": 2,
        # Bounded provisional economy: reuse the existing Mine upgrade cost
        # curve until Linh Lâm-specific balancing is approved. These costs are
        # actually consumed by start_upgrade; never display a free/fake button.
        "base_wood_cost": 4,
        "base_ore_cost": 6,
        "base_stone_cost": 20,
        "base_upgrade_work": 8.0,
        "upgrade_work_per_level": 2.0,
        "upgrade_enabled": true,
        "requires_milestone_component": false
    },
    "alchemy_hall": {
        "name": "Luyện Đan Điện",
        "max_level": 100,
        "worker_group_id": "alchemy_crew",
        "profession_id": "alchemy",
        "job_model": "timed_recipe",
        "base_worker_slots": 2,
        "worker_slot_every": 10,
        # SX-02: a real advancement path is required for product quality;
        # costs are provisional, common-material-only until milestone content is authored.
        "base_wood_cost": 6,
        "base_ore_cost": 4,
        "base_stone_cost": 12,
        "base_upgrade_work": 8.0,
        "upgrade_work_per_level": 2.0,
        "upgrade_enabled": true,
        "requires_milestone_component": false
    },
    "spirit_field": {
        "name": "Linh Điền",
        "max_level": 100,
        "worker_group_id": "herbalism_crew",
        "profession_id": "herbalism",
        "job_model": "plot_timer",
        "base_worker_slots": 4,
        "worker_slot_every": 5,
        "base_wood_cost": 6,
        "base_ore_cost": 3,
        "base_stone_cost": 18,
        "base_upgrade_work": 8.0,
        "upgrade_work_per_level": 2.0,
        "work_distance": 7.0,
        "haul_distance": 5.0,
        "base_tend_duration": 3.0,
        "base_harvest_duration": 3.0,
        "base_growth_duration": 12.0,
        "base_batch_units": 3,
        "resource_id": MATERIAL_HERB
    },
    "ren_than_duong": {
        "name": "Rèn Thân Đường",
        "max_level": 100,
        "worker_group_id": "body_training_crew",
        "base_worker_slots": 2,
        "worker_slot_every": 0,
        "requires_milestone_component": false
    },
    "dan_tien_dai": {
        "name": "Dẫn Tiên Đài",
        "max_level": 100,
        "worker_group_id": "",
        "base_worker_slots": 0,
        "worker_slot_every": 0,
        "base_wood_cost": 5,
        "base_ore_cost": 4,
        "base_stone_cost": 24,
        "base_upgrade_work": 8.0,
        "upgrade_work_per_level": 2.0,
        "requires_milestone_component": false
    }
}

var equipment := EquipmentSystem.new()
var warehouse := WarehouseSystem.new()
var crop_registry := SpiritCropRegistry.new()
var alchemy_registry := AlchemyRecipeRegistry.new()
var profession_modifiers := ProfessionModifierSystem.new()

# V5.7 P0: derived-only worksite index for large rosters. Never persisted.
# Rebuild on the simulation minute / authoritative workforce or building revision.
# Small rosters retain the original scan for exact fixture compatibility.
const WORKSITE_INDEX_MIN_ROSTER := 96
var _worksite_index_state_id: int = -1
var _worksite_index_tick: int = -1
var _worksite_index_workforce_revision: int = -1
var _worksite_index_building_revision: int = -1
var _worksite_index_disciple_count: int = -1
var _worksite_index_building_count: int = -1
var _worksite_index: Dictionary = {}



func initialize(state: SimulationState) -> void:
    if not state.sect.workforce_enabled:
        return
    state.p3_7_buildings_enabled = true

    if not state.sect.work_groups.has("herbalism_crew"):
        state.sect.work_groups["herbalism_crew"] = {
            "name": "Đội Linh Thực",
            "priorities": {"herbalism": 3}
        }
        state.sect.workforce_event_count += 1

    if not state.sect.work_groups.has("forestry_crew"):
        state.sect.work_groups["forestry_crew"] = {
            "name": "Đội Lâm Nghiệp",
            "priorities": {"forestry": 3}
        }
        state.sect.workforce_event_count += 1

    if not state.sect.work_groups.has("alchemy_crew"):
        state.sect.work_groups["alchemy_crew"] = {
            "name": "Đội Luyện Đan",
            "priorities": {"alchemy": 3}
        }
        state.sect.workforce_event_count += 1

    if primary_building(state, TYPE_MINE) == null:
        var mine := create_building(TYPE_MINE, 1)
        state.buildings[str(mine.id)] = mine
        state.building_event_count += 1

    if primary_building(state, TYPE_LINH_FOREST) == null:
        var forest := create_building(TYPE_LINH_FOREST, 1)
        state.buildings[str(forest.id)] = forest
        state.building_event_count += 1

    if primary_building(state, TYPE_ALCHEMY_HALL) == null:
        var alchemy_hall := create_building(TYPE_ALCHEMY_HALL, 1)
        alchemy_hall.production_state = _default_alchemy_state()
        state.buildings[str(alchemy_hall.id)] = alchemy_hall
        state.building_event_count += 1

    if primary_building(state, TYPE_SPIRIT_FIELD) == null:
        var field := create_building(TYPE_SPIRIT_FIELD, 1)
        state.buildings[str(field.id)] = field
        state.building_event_count += 1

    if primary_building(state, TYPE_GUIDANCE_PLATFORM) == null:
        var guidance := create_building(TYPE_GUIDANCE_PLATFORM, 1)
        guidance.production_state = {
            "main_guide_id": "",
            "assistant_guide_ids": [],
            "snapshot_day_index": -1,
            "snapshot_main_charisma": 0.0,
            "enhanced_heaven_count": 0,
            "daily_arrival_target": 0,
            "daily_arrivals_generated": 0
        }
        state.buildings[str(guidance.id)] = guidance
        state.building_event_count += 1

    for field in _buildings_of_type(state, TYPE_SPIRIT_FIELD):
        _ensure_spirit_field_state(state, field)
    for hall in _buildings_of_type(state, TYPE_ALCHEMY_HALL):
        _ensure_alchemy_state(hall)

# Add the selected V2 training facility only in the V2 live runtime, not in
# older P3.7 factories/test fixtures. Repeat-safe on old loaded live saves.
func ensure_body_training_facility(state: SimulationState) -> BuildingState:
    if not state.p3_7_buildings_enabled:
        return null
    # A previously saved building must survive a workforce-disabled
    # compatibility state without creating any new resources or assignments.
    var facility := primary_building(state, TYPE_BODY_TRAINING)
    if facility != null:
        return facility
    if not state.sect.workforce_enabled:
        return null
    if not state.sect.work_groups.has("body_training_crew"):
        state.sect.work_groups["body_training_crew"] = {
            "name": "Đội Rèn Thân",
            "priorities": {}
        }
        state.sect.workforce_event_count += 1
    facility = create_building(TYPE_BODY_TRAINING, 1)
    state.buildings[str(facility.id)] = facility
    state.building_event_count += 1
    return facility

# DD-01 live-runtime only. Never create a second Hall from a UI map token.
func ensure_main_hall(state: SimulationState) -> BuildingState:
    if state == null or not state.p3_7_buildings_enabled:
        return null
    var existing := primary_building(state, TYPE_MAIN_HALL)
    if existing != null:
        return existing
    var hall := create_building(TYPE_MAIN_HALL, 1)
    if hall == null or state.buildings.has(str(hall.id)):
        return null
    state.buildings[str(hall.id)] = hall
    state.building_event_count += 1
    return hall

# V5.7: Real paid producer annexes. Request IDs and debits are persisted on
# each authoritative BuildingState; retry never creates a duplicate site.
const PAID_PRODUCER_TYPES := [
    TYPE_MINE, TYPE_LINH_FOREST, TYPE_ALCHEMY_HALL, TYPE_SPIRIT_FIELD
]
const MAX_PRODUCER_INSTANCES := 48

func production_annex_cost(building_type: StringName, ordinal: int) -> Dictionary:
    if not PAID_PRODUCER_TYPES.has(building_type) or ordinal < 2 or ordinal > MAX_PRODUCER_INSTANCES:
        return {}
    var def: Dictionary = DEFINITIONS.get(str(building_type),{})
    if def.is_empty():
        return {}
    var factor := 1.0+0.25*float(ordinal-2)
    return {
        MATERIAL_WOOD: maxi(1,ceili(float(def.get("base_wood_cost",1))*factor)),
        MATERIAL_ORE: maxi(1,ceili(float(def.get("base_ore_cost",1))*factor)),
        "spirit_stones":maxi(1,ceili(float(def.get("base_stone_cost",1))*factor))
    }

func preview_production_annex(state: SimulationState, building_type: StringName) -> Dictionary:
    if state == null or not state.p3_7_buildings_enabled or not state.sect.p3_7_resources_enabled             or not state.sect.economy_a_enabled:
        return {"ok":false,"reason":"production_annex_requires_economy"}
    if not PAID_PRODUCER_TYPES.has(building_type):
        return {"ok":false,"reason":"invalid_producer_type"}
    var hall := SectHallSystemV1.hall(state)
    if hall == null:
        return {"ok":false,"reason":"main_hall_missing"}
    var highest := 0
    for site in _buildings_of_type(state,building_type):
        highest = maxi(highest,site.instance_index)
    var ordinal := highest+1
    var maximum := mini(MAX_PRODUCER_INSTANCES,maxi(2,1+int(hall.level/2)))
    if ordinal > maximum:
        return {"ok":false,"reason":"producer_hall_level_cap","maximum":maximum}
    var id := "%s_%03d" % [str(building_type),ordinal]
    if state.buildings.has(id):
        return {"ok":false,"reason":"producer_id_conflict"}
    var cost := production_annex_cost(building_type,ordinal)
    var materials := cost.duplicate(true)
    materials.erase("spirit_stones")
    if not warehouse.can_consume_requirements(state,materials):
        return {"ok":false,"reason":"producer_materials_missing","cost":cost}
    var economy := EconomySystem.new()
    if economy.r24_available_cash(state) < int(cost.get("spirit_stones",0)):
        return {"ok":false,"reason":"producer_stones_missing","cost":cost}
    if not economy.r11_can_invest(state,int(cost.get("spirit_stones",0))):
        return {"ok":false,"reason":"discretionary_capital_limit","cost":cost,"budget":economy.r11_capital_budget(state)}
    return {"ok":true,"building_type":str(building_type),"ordinal":ordinal,"cost":cost}

func build_paid_production_annex(state: SimulationState, building_type: StringName,
        request_id: String) -> Dictionary:
    if state == null or request_id.is_empty() or request_id.length() > 128:
        return {"ok":false,"reason":"invalid_producer_request"}
    for raw in state.buildings.values():
        if not (raw is BuildingState):
            continue
        var site: BuildingState = raw
        if str(site.production_state.get("v57_build_request_id","")) != request_id:
            continue
        if site.building_type != building_type:
            return {"ok":false,"reason":"producer_request_conflict"}
        return {"ok":true,"already_settled":true,"building_id":str(site.id),
            "cost":site.production_state.get("v57_paid_cost",{}).duplicate(true)}
    var preview := preview_production_annex(state,building_type)
    if not bool(preview.get("ok",false)):
        return preview
    var cost: Dictionary = preview["cost"]
    var materials := cost.duplicate(true)
    materials.erase("spirit_stones")
    var built := create_building(building_type,int(preview["ordinal"]))
    if built == null or state.buildings.has(str(built.id)):
        return {"ok":false,"reason":"producer_id_conflict"}
    var price := int(cost["spirit_stones"])
    if not EconomySystem.new().r11_can_invest(state,price) or not warehouse.consume_requirements(state,materials):
        return {"ok":false,"reason":"producer_payment_failed"}
    state.sect.spirit_stones -= price
    if building_type == TYPE_ALCHEMY_HALL:
        built.production_state = _default_alchemy_state()
    elif building_type == TYPE_SPIRIT_FIELD:
        _ensure_spirit_field_state(state,built)
    built.production_state["v57_build_request_id"] = request_id
    built.production_state["v57_paid_cost"] = cost.duplicate(true)
    state.buildings[str(built.id)] = built
    state.building_event_count += 1
    EconomySystem.new().record_capital_payment(state,"annex:"+str(built.id),str(built.id),"production_annex",cost)
    return {"ok":true,"already_settled":false,"building_id":str(built.id),
        "ordinal":int(preview["ordinal"]),"cost":cost.duplicate(true)}

func create_building(building_type: StringName, instance_index: int = 1) -> BuildingState:
    var definition: Dictionary = DEFINITIONS.get(str(building_type), {})
    if definition.is_empty():
        return null
    var id := "%s_%03d" % [str(building_type), maxi(instance_index, 1)]
    return BuildingState.new({
        "id": id,
        "building_type": str(building_type),
        "name": str(definition.get("name", building_type)),
        "instance_index": maxi(instance_index, 1),
        "level": 1,
        "max_level": int(definition.get("max_level", 100)),
        "status": str(STATUS_ACTIVE),
        "worker_group_id": str(definition.get("worker_group_id", ""))
    })

func primary_building(state: SimulationState, building_type: StringName) -> BuildingState:
    var ids: Array = state.buildings.keys()
    ids.sort()
    for raw_id in ids:
        var building = state.buildings[raw_id]
        if building is BuildingState and building.building_type == building_type:
            return building
    return null

func mine_selected_ore(mine: BuildingState) -> StringName:
    if mine == null or mine.building_type != TYPE_MINE:
        return StringName(MATERIAL_ORE)
    var requested := str(mine.production_state.get("selected_ore_id", MATERIAL_ORE))
    if not MINE_ORE_OPTIONS.has(requested):
        return StringName(MATERIAL_ORE)
    var option: Dictionary = MINE_ORE_OPTIONS[requested]
    if mine.level < int(option.get("required_level", 1)):
        return StringName(MATERIAL_ORE)
    return StringName(requested)

func mine_ore_batch_units(mine: BuildingState, ore_id: StringName) -> int:
    if ore_id == R24_DEEP_ORE:
        return R24_DEEP_BATCH
    var normal := _resource_job_batch_units(mine)
    if mine == null or mine.building_type != TYPE_MINE:
        return normal
    var option: Dictionary = MINE_ORE_OPTIONS.get(str(ore_id), {})
    if option.is_empty():
        return normal
    return maxi(1, int(floor(float(normal) * float(option.get("batch_percent", 100)) / 100.0)))

func select_mine_ore(state: SimulationState, mine_id: StringName, ore_id: StringName) -> Dictionary:
    if state == null or not state.buildings.has(str(mine_id)):
        return {"ok": false, "reason": "mine_missing"}
    var mine: BuildingState = state.buildings[str(mine_id)]
    if mine.building_type != TYPE_MINE:
        return {"ok": false, "reason": "wrong_building_type"}
    var choice: Dictionary = MINE_ORE_OPTIONS.get(str(ore_id), {})
    if choice.is_empty() or not ResourceRegistry.DEFINITIONS.has(str(ore_id)):
        return {"ok": false, "reason": "ore_not_supported"}
    if mine.level < int(choice.get("required_level", 1)):
        return {"ok": false, "reason": "mine_level_required", "required_level": int(choice.get("required_level", 1))}
    if ore_id == R24_DEEP_ORE and not _r24_deep_mine_enabled(state,mine):
        return {"ok":false,"reason":"deep_vein_requires_funded_primary_mine"}
    if mine_selected_ore(mine) == ore_id:
        return {"ok": true, "changed": false}
    var data := mine.production_state.duplicate(true)
    data["selected_ore_id"] = str(ore_id)
    mine.production_state = data
    state.building_event_count += 1
    # Existing timed jobs and in-flight carry cycles keep their original ore.
    return {"ok": true, "changed": true}

# Read-only preview; the persisted balance changes only upon admission/cancel.
func _r24_deep_mine_enabled(state: SimulationState, mine: BuildingState) -> bool:
    return mine != null and mine == primary_building(state,TYPE_MINE) \
        and mine.level >= 70 and EconomySystem.new().r24_funded_jobs_enabled(state) \
        and state.sect.p3_7_resources_enabled and not sx_v55_bulk_enabled(state)

func r24_deep_node_snapshot(mine: BuildingState, tick: int) -> Dictionary:
    var raw: Dictionary = mine.production_state.get("r24_deep_node",{})
    if raw.is_empty():
        return {"stock":R24_DEEP_CAPACITY,"last_regrow_tick":tick}
    var last := clampi(int(raw.get("last_regrow_tick",tick)),0,tick)
    var stock := clampi(int(raw.get("stock",0)),0,R24_DEEP_CAPACITY)
    var intervals := int((tick-last)/R24_DEEP_REGROW_TICKS)
    return {"stock":mini(R24_DEEP_CAPACITY,stock+intervals*R24_DEEP_BATCH),
        "last_regrow_tick":last+intervals*R24_DEEP_REGROW_TICKS}

# Pure snapshot; changing selector, worker or saving cannot refill a node.
# Initial stock is natural worksite capacity, not granted Warehouse items.
# Economy V3 uses the same worksite/worker/receipt authority. Old nodes and
# pending jobs are not reset. A new V3 node record is the exact-unit version
# of the existing r8_source_nodes entry, not another stock source.
const V3_DATA_SCRIPT := "res://src/simulation/economy/economy_v3_r1_r3.gd"

func _v3_active(state: SimulationState) -> bool:
    return state != null and state.sect.economy_a_enabled and state.sect.p3_7_resources_enabled \
        and bool(state.sect.economy_a_policy.get("economy_v3_r1_r3",false)) \
        and bool(state.sect.economy_a_policy.get("r24_funded_jobs",false)) and not sx_v55_bulk_enabled(state)

func _v3_material(state: SimulationState, id: StringName) -> Dictionary:
    if not _v3_active(state):
        return {}
    var adapter = load(V3_DATA_SCRIPT)
    return adapter.material_plan(id) if adapter != null else {}

func _v3_extraction_node(site: BuildingState, resource: String, tick: int) -> Dictionary:
    var adapter = load(V3_DATA_SCRIPT)
    if adapter == null:
        return {}
    var material: Dictionary = adapter.material_plan(StringName(resource))
    if material.is_empty() or (str(material.get("family","")) == "wood" and site.building_type != TYPE_LINH_FOREST) or (str(material.get("family","")) == "ore" and site.building_type != TYPE_MINE):
        return {}
    return adapter.extraction_snapshot(site,material,tick,R8_FINITE_SOURCES.get(resource,{}))

func _v3_node_converted(site: BuildingState, resource: String) -> bool:
    return int(site.production_state.get("r8_source_nodes",{}).get(resource,{}).get("schema",0)) == 3

func _v3_producer_ready(state: SimulationState, site: BuildingState, actor: DiscipleState, profession: StringName, plan: Dictionary) -> bool:
    if plan.is_empty() or actor == null or site == null or site.status != STATUS_ACTIVE or actor.hp <= 0.0 or actor.injury_level != 0 or not EconomySystem.new().live_labor_enabled(state,actor):
        return false
    if site.level < int(plan.get("facility_level",1)) or int(actor.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(plan.get("prep_realm",1)) or WorkforceSystem.new().profession_level_for_state(state,actor,profession) < int(plan.get("profession_min",0)):
        return false
    return true

func _v3_extraction_ready(state: SimulationState, site: BuildingState, actor: DiscipleState, profession: StringName, plan: Dictionary) -> bool:
    if not _v3_producer_ready(state,site,actor,profession,plan):
        return false
    var resource := str(plan["id"])
    # A pre-V3 reservation must finish or cancel before the same node is
    # converted, so no old cancellation can overwrite its new stock.
    for pending in resource_timer_jobs(site):
        if str(pending.get("resource_id","")) == resource and not pending.has("v3_output_units"):
            return false
    var node := _v3_extraction_node(site,resource,state.tick)
    return not node.is_empty() and int(node.get("stock_v3",0)) >= int(plan["units"])

func r8_source_node_snapshot(site: BuildingState, resource_id: String, tick: int) -> Dictionary:
    if site != null and _v3_node_converted(site,resource_id):
        return _v3_extraction_node(site,resource_id,tick)
    if site == null or not R8_FINITE_SOURCES.has(resource_id):
        return {}
    if (resource_id == "linh_moc" and site.building_type != TYPE_LINH_FOREST) or (resource_id != "linh_moc" and site.building_type != TYPE_MINE):
        return {}
    var spec: Dictionary = R8_FINITE_SOURCES[resource_id]
    var nodes: Dictionary = site.production_state.get("r8_source_nodes",{})
    var raw: Dictionary = nodes.get(resource_id,{})
    var capacity := int(spec["capacity"])
    if raw.is_empty():
        return {"stock":capacity,"last_regrow_tick":tick}
    var stock := clampi(int(raw.get("stock",0)),0,capacity)
    var last := clampi(int(raw.get("last_regrow_tick",tick)),0,tick)
    var intervals := int((tick-last)/int(spec["interval"]))
    return {"stock":mini(capacity,stock+intervals*int(spec["regrow"])),
        "last_regrow_tick":last+intervals*int(spec["interval"])}

func _r8_store_node(data: Dictionary, resource: String, node: Dictionary) -> void:
    var nodes: Dictionary = data.get("r8_source_nodes",{}).duplicate(true)
    nodes[resource] = node.duplicate(true)
    data["r8_source_nodes"] = nodes

func _r8_ordinary_finite(state: SimulationState, worker: DiscipleState, resource: String) -> bool:
    return R8_FINITE_SOURCES.has(resource) and EconomySystem.new().r24_funded_jobs_enabled(state) and not sx_v55_bulk_enabled(state) and DiscipleRealmProgressV2.owns_v2_progression(worker)

# SX-07B: worksite-level output selection; already running timers/carry-cycles
# keep their saved resource_id and output_quantity regardless of changes.
func forest_selected_material(forest: BuildingState) -> StringName:
    if forest == null or forest.building_type != TYPE_LINH_FOREST:
        return StringName(MATERIAL_WOOD)
    var choice := str(forest.production_state.get("selected_forest_material_id",MATERIAL_WOOD))
    var option: Dictionary = FOREST_MATERIAL_OPTIONS.get(choice,{})
    if option.is_empty() or forest.level < int(option.get("required_level",1)):
        return StringName(MATERIAL_WOOD)
    return StringName(choice)

func forest_material_batch_units(forest: BuildingState, resource_id: StringName) -> int:
    var original := _resource_job_batch_units(forest)
    var option: Dictionary = FOREST_MATERIAL_OPTIONS.get(str(resource_id),{})
    if option.is_empty():
        return original
    return maxi(1,int(floor(float(original)*float(option.get("batch_percent",100))/100.0)))

func select_forest_material(state: SimulationState, forest_id: StringName, item_id: StringName) -> Dictionary:
    if state == null or not state.buildings.has(str(forest_id)):
        return {"ok":false,"reason":"forest_missing"}
    var forest: BuildingState = state.buildings[str(forest_id)]
    if forest.building_type != TYPE_LINH_FOREST:
        return {"ok":false,"reason":"wrong_building_type"}
    var choice: Dictionary = FOREST_MATERIAL_OPTIONS.get(str(item_id),{})
    if choice.is_empty() or not ResourceRegistry.DEFINITIONS.has(str(item_id)):
        return {"ok":false,"reason":"forest_resource_not_supported"}
    if forest.level < int(choice.get("required_level",1)):
        return {"ok":false,"reason":"forest_level_required",
            "required_level":int(choice.get("required_level",1))}
    if forest_selected_material(forest) == item_id:
        return {"ok":true,"changed":false}
    var data := forest.production_state.duplicate(true)
    data["selected_forest_material_id"] = str(item_id)
    forest.production_state = data
    state.building_event_count += 1
    return {"ok":true,"changed":true}

func worker_slots(building: BuildingState) -> int:
    var definition := definition_for(building)
    if definition.is_empty():
        return 0
    var base_slots := maxi(int(definition.get("base_worker_slots", 0)), 0)
    var every := maxi(int(definition.get("worker_slot_every", 0)), 0)
    if every <= 0:
        return base_slots
    return base_slots + int(floor(float(building.level) / float(every)))

func spirit_plot_slots(building: BuildingState) -> int:
    if building == null or building.building_type != TYPE_SPIRIT_FIELD:
        return 0
    # V3 fixes physical land at eight plots per commissioned field. Keep
    # any already-earned larger legacy footprint; never shrink a saved field.
    if building.production_state.has("v3_plot_capacity"):
        return maxi(8,int(building.production_state["v3_plot_capacity"]))
    return 4 + int(floor(float(building.level) / 5.0))

func guidance_elder_slots(building: BuildingState) -> int:
    if building == null or building.building_type != TYPE_GUIDANCE_PLATFORM:
        return 0
    return guidance_elder_slots_for_level(building.level)

func guidance_elder_slots_for_level(level: int) -> int:
    return clampi(1 + int(floor(float(maxi(level, 1)) / 20.0)), 1, 6)

func guidance_base_daily_arrivals(building: BuildingState) -> int:
    if building == null or building.building_type != TYPE_GUIDANCE_PLATFORM:
        return 0
    return guidance_base_daily_arrivals_for_level(building.level)

func guidance_base_daily_arrivals_for_level(level: int) -> int:
    # Dẫn Tiên should visibly scale with infrastructure without gating Mị Lực.
    # Current balance: 5/day at Lv1, +3 every 10 levels, 35/day at Lv100.
    return 5 + 3 * int(floor(float(maxi(level, 1)) / 10.0))

func spirit_field_speed_factor(field: BuildingState) -> float:
    return 1.0 + 0.005 * float(maxi(field.level - 1, 0))

func spirit_field_cycle_time_factor(field: BuildingState) -> float:
    var factor := 1.0
    if field.level >= 10:
        factor *= 0.90
    if field.level >= 75:
        factor *= 0.85
    return factor

func spirit_field_yield_factor(field: BuildingState) -> float:
    var factor := 1.0 + 0.005 * float(maxi(field.level - 1, 0))
    if field.level >= 20:
        factor *= 1.10
    if field.level >= 75:
        factor *= 1.10
    if field.level >= 100:
        factor *= 1.20
    return factor

func spirit_field_xp_factor(field: BuildingState) -> float:
    var factor := 1.0
    if field.level >= 30:
        factor *= 1.10
    if field.level >= 100:
        factor *= 1.20
    return factor

func assigned_worker_ids(state: SimulationState, building: BuildingState) -> Array[StringName]:
    var result: Array[StringName] = []
    if state == null or building == null or building.worker_group_id == &"":
        return result
    if state.disciples.size() >= WORKSITE_INDEX_MIN_ROSTER and state.buildings.get(str(building.id)) == building:
        _refresh_worksite_index(state)
        for worker_id in _worksite_index.get(str(building.id), []):
            result.append(StringName(worker_id))
        return result
    # Preserve original semantics for old/small saves and detached QA buildings.
    var primary := primary_building(state, building.building_type)
    var ids: Array = state.disciples.keys()
    ids.sort()
    for raw_id in ids:
        var disciple: DiscipleState = state.disciples[raw_id]
        if disciple.work_group_id != building.worker_group_id:
            continue
        if disciple.worksite_building_id == building.id:
            result.append(disciple.id)
        elif disciple.worksite_building_id == &"" and primary != null and primary.id == building.id:
            result.append(disciple.id)
    return result

# A single sorted roster traversal replaces a repeated full-roster scan for
# every worksite query. Exact assignment order remains ID-ascending, so the
# first worker_slot_count disciples retain their historical job slots.
func _refresh_worksite_index(state: SimulationState) -> void:
    var instance_id := state.get_instance_id()
    if (
        _worksite_index_state_id == instance_id
        and _worksite_index_tick == state.tick
        and _worksite_index_workforce_revision == state.sect.workforce_event_count
        and _worksite_index_building_revision == state.building_event_count
        and _worksite_index_disciple_count == state.disciples.size()
        and _worksite_index_building_count == state.buildings.size()
    ):
        return
    var by_building: Dictionary = {}
    var primary_by_type: Dictionary = {}
    var fallback_by_group: Dictionary = {}
    var building_ids: Array = state.buildings.keys()
    building_ids.sort()
    for raw_id in building_ids:
        var site = state.buildings[raw_id]
        if not (site is BuildingState):
            continue
        var key := str(site.id)
        by_building[key] = []
        var kind := str(site.building_type)
        if not primary_by_type.has(kind):
            primary_by_type[kind] = key
            var group := str(site.worker_group_id)
            if not group.is_empty():
                if not fallback_by_group.has(group):
                    fallback_by_group[group] = []
                fallback_by_group[group].append(key)
    var disciple_ids: Array = state.disciples.keys()
    disciple_ids.sort()
    for raw_id in disciple_ids:
        var disciple: DiscipleState = state.disciples[raw_id]
        if disciple.work_group_id == &"":
            continue
        var worksite := str(disciple.worksite_building_id)
        if not worksite.is_empty():
            if by_building.has(worksite):
                var assigned_site = state.buildings.get(worksite)
                if assigned_site is BuildingState and assigned_site.worker_group_id == disciple.work_group_id:
                    by_building[worksite].append(disciple.id)
            continue
        for primary_id in fallback_by_group.get(str(disciple.work_group_id), []):
            by_building[str(primary_id)].append(disciple.id)
    _worksite_index = by_building
    _worksite_index_state_id = instance_id
    _worksite_index_tick = state.tick
    _worksite_index_workforce_revision = state.sect.workforce_event_count
    _worksite_index_building_revision = state.building_event_count
    _worksite_index_disciple_count = state.disciples.size()
    _worksite_index_building_count = state.buildings.size()

func active_worker_ids(state: SimulationState, building: BuildingState) -> Array[StringName]:
    var assigned := assigned_worker_ids(state, building)
    var slots := worker_slots(building)
    if assigned.size() <= slots:
        return assigned
    var result: Array[StringName] = []
    for index in range(slots):
        result.append(assigned[index])
    return result

func can_disciple_work(state: SimulationState, building: BuildingState, disciple: DiscipleState) -> bool:
    if disciple != null and (not disciple.active_pve_encounter_id.is_empty() or disciple.active_job_id != &"" or not disciple.v63_study_job.is_empty() or R24EarnedGear.worker_busy(state,disciple.id)):
        return false
    if not state.p3_7_buildings_enabled or building == null:
        return false
    if disciple.region_id != &"sect":
        return false
    return active_worker_ids(state, building).has(disciple.id)

func building_for_profession(state: SimulationState, profession_id: StringName, disciple: DiscipleState = null) -> BuildingState:
    var building_type := building_type_for_profession(profession_id)
    if building_type == &"":
        return null
    return _building_for_disciple(state, building_type, disciple)

func building_type_for_profession(profession_id: StringName) -> StringName:
    var types: Array = DEFINITIONS.keys()
    types.sort()
    for raw_type in types:
        var definition: Dictionary = DEFINITIONS[raw_type]
        if StringName(definition.get("profession_id", "")) == profession_id:
            return StringName(raw_type)
    return &""

func worker_group_for_profession(profession_id: StringName) -> StringName:
    var building_type := building_type_for_profession(profession_id)
    if building_type == &"":
        return &""
    var definition: Dictionary = DEFINITIONS.get(str(building_type), {})
    return StringName(definition.get("worker_group_id", ""))

func is_building_profession(profession_id: StringName) -> bool:
    return building_type_for_profession(profession_id) != &""

func work_available(state: SimulationState, profession_id: StringName, disciple: DiscipleState = null) -> bool:
    if R24EarnedGear.enabled(state) and profession_id == WorkforceSystem.PROF_FORGING:
        if disciple != null:
            return not R24EarnedGear.auto_forge_candidate(state,disciple).is_empty()
        var forge := primary_building(state,TYPE_R24_FORGE)
        if forge == null:
            return false
        for worker_id in active_worker_ids(state,forge):
            if not R24EarnedGear.auto_forge_candidate(state,state.disciples.get(worker_id)).is_empty():
                return true
        return false
    match profession_id:
        PROF_MINING, PROF_FORESTRY:
            var producer := building_for_profession(state, profession_id, disciple)
            if producer == null:
                return false
            if disciple == null:
                return true
            if not can_disciple_work(state,producer,disciple) or disciple_has_active_timed_recipe(state,disciple.id):
                return false
            var resource := mine_selected_ore(producer) if producer.building_type == TYPE_MINE else forest_selected_material(producer)
            var v3_plan := _v3_material(state,resource)
            if not v3_plan.is_empty():
                return _v3_extraction_ready(state,producer,disciple,profession_id,v3_plan)
            if _v3_node_converted(producer,str(resource)):
                return false
            if _r8_ordinary_finite(state,disciple,str(resource)):
                var spec: Dictionary = R8_FINITE_SOURCES[str(resource)]
                if int(r8_source_node_snapshot(producer,str(resource),state.tick).get("stock",0)) < int(spec["batch"]):
                    return false
            if resource == R24_DEEP_ORE and (not _r24_deep_mine_enabled(state,producer) or int(r24_deep_node_snapshot(producer,state.tick)["stock"]) < R24_DEEP_BATCH):
                return false
            var economy := EconomySystem.new()
            var wage := economy.r24_quote_cents(state,disciple,profession_id,str(resource))
            if economy.r24_production_quote_required(state,disciple) and (wage < 0 or producer.status != STATUS_ACTIVE or disciple.hp <= 0.0 or disciple.injury_level != 0):
                return false
            if wage >= 0 and economy.live_labor_enabled(state,disciple):
                wage = 0
            return economy.r24_can_admit(state,wage)
        PROF_ALCHEMY:
            if disciple == null:
                for hall in _buildings_of_type(state, TYPE_ALCHEMY_HALL):
                    if _alchemy_has_startable_worker(state, hall):
                        return true
                return false
            return bool(alchemy_can_start(state, disciple).get("ok", false))
        PROF_HERBALISM:
            if disciple != null:
                var field := _building_for_disciple(state, TYPE_SPIRIT_FIELD, disciple)
                return field != null and can_disciple_work(state, field, disciple) and not disciple_has_active_spirit_plot(state, disciple.id, field) and _field_has_startable_plot(state, field, disciple)
            for field in _buildings_of_type(state, TYPE_SPIRIT_FIELD):
                if _field_has_startable_plot(state, field):
                    return true
            return false
        _:
            return true

func disciple_has_active_spirit_plot(state: SimulationState, disciple_id: StringName, field: BuildingState = null) -> bool:
    var fields: Array = []
    if field != null:
        fields = [field]
    elif state.disciples.has(disciple_id):
        var disciple: DiscipleState = state.disciples[disciple_id]
        var field_group := StringName(DEFINITIONS.get(str(TYPE_SPIRIT_FIELD),{}).get("worker_group_id",""))
        if disciple.worksite_building_id != &"":
            var assigned = state.buildings.get(str(disciple.worksite_building_id))
            if assigned is BuildingState:
                if assigned.building_type == TYPE_SPIRIT_FIELD:
                    fields = [assigned]
                elif disciple.work_group_id != field_group:
                    # An explicit worksite in another profession cannot own a
                    # live Spirit Field plot. Avoid rescanning unrelated fields
                    # for every evaluating disciple in a large roster.
                    return false
                else:
                    # Keep the defensive legacy scan for inconsistent group /
                    # worksite pairs instead of hiding a persisted reservation.
                    fields = _buildings_of_type(state,TYPE_SPIRIT_FIELD)
            else:
                fields = _buildings_of_type(state,TYPE_SPIRIT_FIELD)
        elif disciple.work_group_id == field_group and field_group != &"":
            # Empty worksite IDs are assigned only to the primary building by
            # assigned_worker_ids(); inspect that authority directly.
            var primary := primary_building(state,TYPE_SPIRIT_FIELD)
            if primary != null:
                fields = [primary]
        elif disciple.work_group_id != &"":
            return false
        else:
            # Legacy/unassigned states may retain a plot without an explicit
            # crew assignment, so preserve the full lookup for those records.
            fields = _buildings_of_type(state,TYPE_SPIRIT_FIELD)
    else:
        fields = _buildings_of_type(state,TYPE_SPIRIT_FIELD)
    for current_field in fields:
        if current_field == null:
            continue
        var data := _ensure_spirit_field_state(state, current_field)
        for raw_plot in data.get("plots", []):
            if raw_plot is Dictionary and StringName(raw_plot.get("status", "")) == PLOT_GROWING and str(raw_plot.get("assigned_worker_id", "")) == str(disciple_id):
                return true
    return false

func set_spirit_field_policy(state: SimulationState, field_id: StringName, mode: StringName, fixed_crop_id: StringName = &"", priority_weights: Dictionary = {}) -> bool:
    if not state.buildings.has(str(field_id)):
        return false
    var field: BuildingState = state.buildings[str(field_id)]
    if field.building_type != TYPE_SPIRIT_FIELD or not VALID_FIELD_POLICIES.has(mode):
        return false
    if mode != FIELD_POLICY_AUTO_DEMAND and field.level < 10:
        return false
    if mode == FIELD_POLICY_FIXED:
        if not crop_registry.eligible_crop_ids(field.level).has(fixed_crop_id):
            return false
    var data := _ensure_spirit_field_state(state, field)
    var normalized_weights: Dictionary = {}
    if mode == FIELD_POLICY_PRIORITY:
        var keys: Array = priority_weights.keys()
        keys.sort()
        for raw_id in keys:
            var crop_id := StringName(raw_id)
            var weight := maxi(int(priority_weights[raw_id]), 0)
            if weight > 0 and crop_registry.eligible_crop_ids(field.level).has(crop_id):
                normalized_weights[str(crop_id)] = weight
        if normalized_weights.is_empty():
            return false
    data["policy_mode"] = str(mode)
    data["fixed_crop_id"] = str(fixed_crop_id) if mode == FIELD_POLICY_FIXED else ""
    data["priority_weights"] = normalized_weights
    field.production_state = data
    state.building_event_count += 1
    return true

# Player-authored per-plot preference. A growing plot cannot be changed.
# A blank preference delegates to the existing field-wide crop policy.
func set_spirit_plot_crop(state: SimulationState, field_id: StringName, plot_id: StringName, crop_id: StringName) -> Dictionary:
    if state == null or not state.buildings.has(str(field_id)):
        return {"ok":false,"reason":"field_missing"}
    var field: BuildingState = state.buildings[str(field_id)]
    if field.building_type != TYPE_SPIRIT_FIELD:
        return {"ok":false,"reason":"wrong_building"}
    if crop_id != &"" and not crop_registry.eligible_crop_ids(field.level).has(crop_id):
        return {"ok":false,"reason":"crop_locked_or_unknown"}
    var data := _ensure_spirit_field_state(state,field)
    var plot_found := false
    for raw_plot in data.get("plots",[]):
        if raw_plot is Dictionary and str(raw_plot.get("plot_id","")) == str(plot_id):
            if StringName(raw_plot.get("status","")) != PLOT_EMPTY:
                return {"ok":false,"reason":"plot_already_growing"}
            plot_found = true
            break
    if not plot_found:
        return {"ok":false,"reason":"plot_missing"}
    var preferences: Dictionary = data.get("plot_crop_preferences",{}).duplicate(true)
    if crop_id == &"":
        preferences.erase(str(plot_id))
    else:
        preferences[str(plot_id)] = str(crop_id)
    data["plot_crop_preferences"] = preferences
    field.production_state = data
    state.building_event_count += 1
    return {"ok":true,"plot_id":str(plot_id),"crop_id":str(crop_id)}

func cancel_spirit_plot(state: SimulationState, field_id: StringName, plot_id: StringName) -> bool:
    if not state.buildings.has(str(field_id)):
        return false
    var field: BuildingState = state.buildings[str(field_id)]
    if field.building_type != TYPE_SPIRIT_FIELD:
        return false
    var data := _ensure_spirit_field_state(state, field)
    var plots: Array = data.get("plots", [])
    for index in range(plots.size()):
        if str(plots[index].get("plot_id", "")) != str(plot_id):
            continue
        if StringName(plots[index].get("status", "")) != PLOT_GROWING:
            return false
        var plot: Dictionary = plots[index]
        var phase := str(plot.get("r9_phase",""))
        var id := str(plot.get("economy_a_wage_job_id",""))
        if not phase.is_empty():
            # Completed work cannot be cancelled to refund or duplicate input.
            if id.is_empty() or state.sect.economy_a_receipts.has("wage:"+id):
                return false
            var crop := StringName(plot.get("crop_id",""))
            if phase == "harvest":
                # Release the worker; keep the mature crop and its unpaid
                # frozen wage for the next qualified worker.
                plot["r9_phase"] = "ready"
                plot["assigned_worker_id"] = ""
                plots[index] = plot
                data["plots"] = plots
                field.production_state = data
                state.building_event_count += 1
                return true
            if phase in ["grow","ready"]:
                # Do not destroy accepted investment through a worker-cancel
                # command while there is no active worker to cancel.
                return false
            if phase == "propagate":
                if not crop_registry.has(crop) or not warehouse.add(state,crop_registry.output_resource_id(crop),1):
                    return false
            elif phase == "plant" and (bool(plot.get("r11_reused_seed",false)) or int(plot.get("v3_seed_reserved",0)) == 1):
                # V3 packets are conserved even when first purchased as part
                # of the sowing/care fee. The already-paid fee is not refunded.
                if _r9_seed_count(data,str(crop)) >= WarehouseSystem.MAX_SAFE_STACK:
                    return false
                if int(plot.get("v3_seed_reserved",0)) == 1:
                    var seed_receipt: Dictionary = state.sect.economy_a_receipts.get(str(plot.get("v3_seed_receipt","")),{})
                    if str(seed_receipt.get("kind","")) != "field_seed" or str(seed_receipt.get("crop_id","")) != str(crop) or int(seed_receipt.get("seed_packets_reserved",0)) != 1:
                        return false
                _r9_seed_change(data,str(crop),1)
            elif phase != "plant":
                # Paid infrastructure projects are non-refundable after
                # admission, and cannot be canceled by crop-worker controls.
                return false
            if phase == "plant" and plot.has("v3_environment"):
                var source := v3_field_qi(state)
                var env: Dictionary = plot["v3_environment"]
                if not source.is_empty():
                    source["stored"] = mini(int(source["capacity"]),int(source["stored"])+int(env.get("qi",0)))
                    _v3_write_field_qi(state,source)
            state.sect.economy_a_receipts["cancel:"+id] = {"kind":"field_cancelled","job_id":id,"site_id":str(field.id),"crop_id":str(crop),"phase":phase,"tick":state.tick}
            if phase == "plant" and int(plot.get("v3_seed_reserved",0)) == 1:
                state.sect.economy_a_receipts["cancel:"+id]["seed_packets_returned"] = 1
            state.sect.economy_a_event_count += 1
        plots[index] = _empty_plot(str(plot_id))
        data["plots"] = plots
        field.production_state = data
        state.building_event_count += 1
        return true
    return false

func upgrade_cost(building: BuildingState) -> Dictionary:
    if building == null or building.level >= building.max_level:
        return {}
    var definition := definition_for(building)
    var level := float(building.level)
    var factor := 1.0 + 0.15 * level + 0.01 * level * level
    var target_level := building.level + 1
    var milestone_mult := 2.0 if MILESTONE_LEVELS.has(target_level) else 1.0
    var cost := {
        MATERIAL_WOOD: maxi(1, int(ceil(float(definition.get("base_wood_cost", 1)) * factor * milestone_mult))),
        MATERIAL_ORE: maxi(1, int(ceil(float(definition.get("base_ore_cost", 1)) * factor * milestone_mult))),
        "spirit_stones": maxi(1, int(ceil(float(definition.get("base_stone_cost", 1)) * factor * milestone_mult)))
    }
    if MILESTONE_LEVELS.has(target_level):
        var component := _milestone_component(building.building_type, target_level)
        if component != "":
            cost[component] = _milestone_component_quantity(building.building_type, target_level)
    return cost

func upgrade_required_work(building: BuildingState) -> float:
    var definition := definition_for(building)
    var target_level := building.level + 1
    var work := float(definition.get("base_upgrade_work", 8.0)) + float(definition.get("upgrade_work_per_level", 2.0)) * float(target_level)
    if MILESTONE_LEVELS.has(target_level):
        work *= 1.75
    return maxf(work, 1.0)

func can_start_upgrade(state: SimulationState, building_id: StringName) -> Dictionary:
    if not state.p3_7_buildings_enabled or not state.buildings.has(str(building_id)):
        return {"ok": false, "reason": "missing_building"}
    var building: BuildingState = state.buildings[str(building_id)]
    if building.is_upgrading():
        return {"ok": false, "reason": "already_upgrading"}
    if building.status != STATUS_ACTIVE:
        return {"ok": false, "reason": "building_not_active"}
    if building.level >= building.max_level:
        return {"ok": false, "reason": "max_level"}

    # Do not manufacture upgrade economics for facilities whose coefficients
    # and milestone content are not yet authored.
    if not bool(definition_for(building).get("upgrade_enabled", true)):
        return {"ok": false, "reason": "upgrade_content_pending"}
    if building.building_type == TYPE_BODY_TRAINING:
        return {"ok": false, "reason": "body_training_upgrade_content_pending"}
    if SectHallSystemV1.installed(state) and building.building_type != TYPE_MAIN_HALL:
        var governing_hall := SectHallSystemV1.hall(state)
        if governing_hall == null:
            return {"ok": false, "reason": "governing_hall_missing"}
        var max_authorized := mini(100, maxi(10, governing_hall.level * 2 + 8))
        if building.level + 1 > max_authorized:
            return {"ok": false, "reason": "main_hall_level_gate", "maximum": max_authorized}
    var target_level := building.level + 1
    # No authoritative Đại Điện/Tông Môn progression gate exists for Dẫn Tiên
    # above Lv20. Keep the explicitly tested Lv20 threshold reachable, then
    # fail closed without inventing a sect-rank formula or charging a guessed cost.
    if building.building_type == TYPE_GUIDANCE_PLATFORM and target_level > 20:
        return {"ok": false, "reason": "guidance_sect_gate_pending", "target_level": target_level}
    var requires_milestone_component := bool(definition_for(building).get("requires_milestone_component", true))
    if MILESTONE_LEVELS.has(target_level) and requires_milestone_component and _milestone_component(building.building_type, target_level) == "":
        return {"ok": false, "reason": "milestone_component_not_defined", "target_level": target_level}

    var cost := sx_v55_upgrade_cost(state,building)
    # No price envelope is NOT a free upgrade. Also fail closed if the
    # QA-denominated amount cannot fit the canonical Stone limit.
    if cost.is_empty():
        return {"ok":false,"reason":"upgrade_cost_unavailable"}
    var material_ids: Array = cost.keys()
    material_ids.erase("spirit_stones")
    material_ids.sort()
    for material_id in material_ids:
        var need := int(cost.get(material_id, 0))
        var have := _resource_available(state, StringName(material_id))
        if have < need:
            return {"ok": false, "reason": "missing_material", "material_id": str(material_id), "need": need, "have": have}
    var stone_need := int(cost.get("spirit_stones", 0))
    var economy := EconomySystem.new()
    var cash_available := economy.r24_available_cash(state)
    if cash_available < stone_need:
        return {"ok": false, "reason": "missing_spirit_stones", "need": stone_need, "have": cash_available}
    if economy.r11_is_optional_capital_type(building.building_type) and not economy.r11_can_invest(state,stone_need):
        return {"ok":false,"reason":"discretionary_capital_limit","need":stone_need,"budget":economy.r11_capital_budget(state)}
    return {"ok": true, "cost": cost}

func start_upgrade(state: SimulationState, building_id: StringName, request_id: String = "") -> Dictionary:
    # DD-08: Hall/Residence require an explicit stable request ID; ordinary
    # older P3.7 buildings retain the original no-ID API unchanged.
    # Replay after completion is idempotent, not a second paid next-level action.
    var stored_building = state.buildings.get(str(building_id)) if state != null else null
    var governed: bool = SectHallSystemV1.installed(state) and stored_building is BuildingState \
        and stored_building.building_type in [TYPE_MAIN_HALL, TYPE_RESIDENCE]
    if governed:
        if request_id.is_empty():
            return {"ok": false, "reason": "upgrade_request_id_required"}
        if request_id.length() > 120:
            return {"ok": false, "reason": "upgrade_request_id_too_long"}
        var previous = state.sect.hall_governance.get("upgrade_receipts", {})
        if not (previous is Dictionary):
            return {"ok": false, "reason": "malformed_upgrade_receipts"}
        if previous.has(request_id):
            var prior = previous[request_id]
            if not (prior is Dictionary) or str(prior.get("building_id", "")) != str(building_id):
                return {"ok": false, "reason": "conflicting_upgrade_request"}
            return {"ok": true, "already_settled": true,
                "building_id": str(building_id),
                "target_level": int(prior.get("target_level", 0)),
                "receipt": prior.duplicate(true)}
    var check := can_start_upgrade(state, building_id)
    if not bool(check.get("ok", false)):
        return check
    var building: BuildingState = state.buildings[str(building_id)]
    var cost: Dictionary = check.get("cost", {})
    var material_requirements := cost.duplicate(true)
    material_requirements.erase("spirit_stones")
    if not _consume_resources(state, material_requirements):
        return {"ok": false, "reason": "materials_changed"}
    state.sect.spirit_stones -= int(cost.get("spirit_stones", 0))

    building.status = STATUS_UPGRADING
    building.upgrade_target_level = building.level + 1
    building.upgrade_started_tick = state.tick
    building.upgrade_required_work = upgrade_required_work(building)
    building.upgrade_progress = 0.0
    state.building_event_count += 1
    EconomySystem.new().record_capital_payment(state,"upgrade:%s:%d:%d"%[str(building.id),building.upgrade_target_level,state.tick],str(building.id),"building_upgrade",cost)
    if governed:
        var receipts: Dictionary = state.sect.hall_governance.get("upgrade_receipts", {}).duplicate(true)
        receipts[request_id] = {
            "building_id": str(building.id),
            "target_level": building.upgrade_target_level,
            "started_tick": state.tick,
            "cost": cost.duplicate(true)
        }
        state.sect.hall_governance["upgrade_receipts"] = receipts
    return {
        "ok": true,
        "building_id": str(building.id),
        "target_level": building.upgrade_target_level,
        "required_work": building.upgrade_required_work,
        "cost": cost.duplicate(true)
    }

func process_tick(state: SimulationState) -> void:
    if not state.p3_7_buildings_enabled:
        return
    # ECO-01 uses the existing Hall BuildingState and scheduler clock. Run
    # only once per authoritative simulation tick, including offline replay.
    if state.sect.economy_a_enabled:
        Eco01OriginVein.new().process_tick(state)
    # Also return outstanding cargo if the economy is disabled while in flight.
    EconomySystem.new().process_funded_dispatch(state)
    var economy := EconomySystem.new()
    economy.process_regional_expedition(state)
    if state.tick % 30 == 0 and SectHallSystemV1.installed(state) and SX01PillPolicy.active(state):
        economy.install_r12_live_consumers(state)
        _r12_supply_selected_alchemy(state,economy)
    if state.tick % 30 == 0 and economy.r12_live_consumers_enabled(state) and not sx_v55_bulk_enabled(state):
        WorkforceSystem.new().auto_fill_production_worksite(state)
        economy.auto_capital_recovery(state)
        # Legacy automation retains its previous cadence.
        if not economy.live_business_enabled(state):
            economy.auto_surplus_dispatch(state)
        if state.tick % 120 == 0:
            auto_reinvest_production(state,economy)
        R24EarnedGear.auto_talisman_order(state)
        R24EarnedGear.auto_artifact_order(state)
        R24EarnedGear.auto_life_formation_order(state)
        if state.tick % 120 == 0:
            R24EarnedGear.auto_personal_enhancement(state)
    # The same existing sale/dispatch transactions, not additional income
    # or new jobs: review a real surplus every ten minutes.
    if state.tick % 10 == 0 and economy.r12_live_consumers_enabled(state) and economy.live_business_enabled(state) and not sx_v55_bulk_enabled(state):
        economy.auto_personal_trade(state)
        economy.auto_surplus_dispatch(state)
    if state.tick % 30 == 0 and economy.r12_live_consumers_enabled(state) and not sx_v55_bulk_enabled(state):
        V63LearningSystem.new().auto_study(state,V63FeatureGates.persisted_preview_overrides(state))
    var ids: Array = state.buildings.keys()
    ids.sort()
    for raw_id in ids:
        var building = state.buildings[raw_id]
        if not (building is BuildingState):
            continue
        if building.building_type == TYPE_R24_FORGE:
            R24EarnedGear.process_site(state,building)
            if state.tick % 30 == 0 and economy.r12_live_consumers_enabled(state) and not sx_v55_bulk_enabled(state):
                R24EarnedGear.auto_recover_paused_order(state,building)
        if building.status == STATUS_CONSTRUCTING and building.building_type == TYPE_RESIDENCE:
            SectResidenceSystemV1.complete_due_construction(state, building)
        if building.is_upgrading():
            building.upgrade_progress += 1.0
            if building.upgrade_progress + 0.000001 >= building.upgrade_required_work:
                _complete_upgrade(state, building)
        if building.building_type == TYPE_SPIRIT_FIELD:
            _process_spirit_field_plots(state, building)
        elif building.building_type == TYPE_ALCHEMY_HALL:
            _process_alchemy_jobs(state, building)
        if state.sect.economy_a_enabled and (building.building_type == TYPE_MINE or building.building_type == TYPE_LINH_FOREST):
            _process_resource_timers(state,building)

# Source worksite levels come from actual authored ingredient routes, not
# an assumed relationship between cultivation realm and building level.
static func reinvest_source_levels(requirements: Dictionary) -> Dictionary:
    var targets: Dictionary = {}
    var crops := SpiritCropRegistry.new()
    for crop_id in crops.all_crop_ids():
        var output := str(crops.output_resource_id(crop_id))
        if int(requirements.get(output,0)) > 0:
            var level := int(crops.definition(crop_id).get("required_field_level",1))
            targets[str(TYPE_SPIRIT_FIELD)] = maxi(int(targets.get(str(TYPE_SPIRIT_FIELD),0)),level)
    for resource in requirements:
        if int(requirements[resource]) <= 0:
            continue
        if MINE_ORE_OPTIONS.has(str(resource)):
            var level := int(MINE_ORE_OPTIONS[str(resource)]["required_level"])
            targets[str(TYPE_MINE)] = maxi(int(targets.get(str(TYPE_MINE),0)),level)
        if FOREST_MATERIAL_OPTIONS.has(str(resource)):
            var level := int(FOREST_MATERIAL_OPTIONS[str(resource)]["required_level"])
            targets[str(TYPE_LINH_FOREST)] = maxi(int(targets.get(str(TYPE_LINH_FOREST),0)),level)
    return targets

# Workshop demand is the existing real customer/worker/BOM plan, not a
# new reserve or hypothetical high-realm demand. Locked stock is excluded.
func workshop_source_shortfalls(state: SimulationState, inputs: Dictionary) -> Dictionary:
    var missing: Dictionary = {}
    for raw in inputs:
        var resource := StringName(str(raw))
        if bool(warehouse.rule(state,resource).get("locked",false)):
            continue
        var short := maxi(0,int(inputs[raw])-warehouse.available_quantity(state,resource))
        if short > 0:
            missing[str(resource)] = short
    return missing

# Levels follow the authored slot interval. Do not buy extra slots when
# an existing one is empty, no extra worker wants this profession, or
# the finite node cannot supply another batch. Pure planning predicate.
static func workshop_capacity_target(level: int, slots: int, occupied: int, slot_every: int, has_spare_worker: bool, source_ready: bool) -> int:
    if level <= 0 or slots <= 0 or occupied < slots or slot_every <= 0 or not has_spare_worker or not source_ready:
        return level
    return (int(level/slot_every)+1)*slot_every

func workshop_source_plan(state: SimulationState, inputs: Dictionary) -> Dictionary:
    var missing := workshop_source_shortfalls(state,inputs)
    var targets := reinvest_source_levels(missing)
    var evidence: Dictionary = {}
    var economy := EconomySystem.new()
    var workforce := WorkforceSystem.new()
    var organization := OrganizationSystem.new()
    for type in [TYPE_MINE,TYPE_LINH_FOREST]:
        var site := primary_building(state,type)
        if site == null or site.status != STATUS_ACTIVE:
            continue
        var resource := str(mine_selected_ore(site) if type == TYPE_MINE else forest_selected_material(site))
        var short := int(missing.get(resource,0))
        if short <= 0:
            continue
        var profession := StringName(definition_for(site).get("profession_id",""))
        var slots := worker_slots(site)
        var assigned := assigned_worker_ids(state,site)
        var spare := false
        # Explicitly opted-in, unassigned production workers are the only
        # evidence for an extra slot. No removal from a hunter/training role.
        if assigned.size() >= slots:
            for value in state.disciples.values():
                var worker: DiscipleState = value
                if worker.work_group_id == &"" and worker.worksite_building_id == &"" and int(worker.work_preferences.get(str(profession),0)) > 0 and organization.combat_role_for_disciple(state,worker.id) == &"" and worker.direct_command.is_empty() and DiscipleTrainingPolicyV2.current_policy(worker) == DiscipleTrainingPolicyV2.POLICY_BALANCED and economy.live_labor_enabled(state,worker) and R24EarnedGear.worker_available_for_mentoring(state,worker):
                    spare = true
                    break
        var node := r8_source_node_snapshot(site,resource,state.tick)
        var source_ready := not node.is_empty() and int(node.get("stock",0)) >= int(R8_FINITE_SOURCES.get(resource,{}).get("batch",1))
        var capacity_level := workshop_capacity_target(site.level,slots,assigned.size(),int(definition_for(site).get("worker_slot_every",0)),spare,source_ready)
        if capacity_level > site.level:
            targets[str(type)] = maxi(int(targets.get(str(type),0)),mini(site.max_level,capacity_level))
        evidence[str(type)] = {"resource":resource,"shortfall":short,"site_level":site.level,"assigned":assigned.size(),"slots":slots,"source_stock":int(node.get("stock",0)),"has_opted_in_spare":spare,"target_level":maxi(site.level,int(targets.get(str(type),0)))}
    return {"missing":missing,"targets":targets,"sources":evidence}

# Only improve an existing productive site for a real unlocked realm need.
# Use canonical upgrade quote/commit, not a new construction or budget system.
# Hold enough materials for ongoing early-game production and preserve the
# Hall's explicit progression gates. Never interrupt an admitted job.
func auto_reinvest_production(state: SimulationState, economy: EconomySystem) -> Dictionary:
    if not economy.live_business_enabled(state) or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION:
        return {"ok":false,"reason":"reinvest_policy"}
    var highest := 1
    for actor in state.disciples.values():
        if actor != null and actor.hp > 0.0 and DiscipleRealmProgressV2.progression_ready(actor):
            highest = maxi(highest,int(actor.v2_realm_progress.get("cultivation",{}).get("realm",1)))
    var hall := primary_building(state,TYPE_ALCHEMY_HALL)
    var deficit := 0
    var demand: Dictionary = {}
    if hall != null and SX01PillPolicy.active(state):
        demand = SX01PillPolicy.stock_plan(state,hall)
        deficit = int(demand.get("deficit_tqd",0))+int(demand.get("deficit_hxd",0))
    var targets: Dictionary = {}
    if hall != null and deficit > 0 and bool(state.sect.sx01_pill_policy.get("auto_production",false)):
        var recipe := MedicineCatalogueV2.recipe_id(MedicineCatalogueV2.FAMILY_TUVI,highest)
        targets[str(TYPE_ALCHEMY_HALL)] = alchemy_registry.required_hall_level(recipe)
    # Capacity growth for common source production follows actual resident
    # realm, not a projected 30-realm kit or imaginary income.
    if highest >= 2:
        for type in [TYPE_SPIRIT_FIELD,TYPE_MINE,TYPE_LINH_FOREST]:
            targets[str(type)] = mini(46,highest*2)
    var warehouse := WarehouseSystem.new()
    var workshop_inputs: Dictionary = R24EarnedGear.priority_talisman_supply_plan(state).get("inputs",{})
    var workshop_targets: Dictionary = workshop_source_plan(state,workshop_inputs).get("targets",{})
    for type in workshop_targets:
        targets[type] = maxi(int(targets.get(type,0)),int(workshop_targets[type]))
    if hall != null and deficit > 0 and bool(state.sect.sx01_pill_policy.get("auto_production",false)) and str(state.sect.sx01_pill_policy.get("recipe_mode","")) == "demand":
        var deficits: Dictionary = demand.get("realm_deficits",{})
        if deficits.is_empty():
            deficits[highest] = {"heal":int(demand.get("deficit_hxd",0)),"tuvi":int(demand.get("deficit_tqd",0))}
        var missing: Dictionary = {}
        for raw_realm in deficits:
            var row: Dictionary = deficits[raw_realm]
            for family in [MedicineCatalogueV2.FAMILY_HEAL,MedicineCatalogueV2.FAMILY_TUVI]:
                if int(row.get(family,0)) <= 0:
                    continue
                var recipe := MedicineCatalogueV2.recipe_id(family,int(raw_realm))
                if not alchemy_registry.has(recipe):
                    continue
                targets[str(TYPE_ALCHEMY_HALL)] = maxi(int(targets.get(str(TYPE_ALCHEMY_HALL),0)),alchemy_registry.required_hall_level(recipe))
                var inputs := alchemy_registry.inputs(recipe)
                if int(raw_realm) >= 3:
                    var quality := clampi(int(hall.production_state.get("v57_selected_quality",0)),1,4)
                    var plan := MedicineCatalogueV2.r24_plan(recipe,quality)
                    if not plan.is_empty():
                        inputs = plan.get("inputs",{}).duplicate(true)
                for resource in inputs:
                    if bool(warehouse.rule(state,StringName(resource)).get("locked",false)):
                        continue
                    var short := maxi(0,int(inputs[resource])-warehouse.available_quantity(state,StringName(resource)))
                    if short > 0:
                        missing[str(resource)] = maxi(int(missing.get(str(resource),0)),short)
        var source_targets := reinvest_source_levels(missing)
        for type in source_targets:
            targets[type] = maxi(int(targets.get(type,0)),int(source_targets[type]))
    for type in [TYPE_ALCHEMY_HALL,TYPE_SPIRIT_FIELD,TYPE_MINE,TYPE_LINH_FOREST]:
        var site := primary_building(state,type)
        if site == null or site.status != STATUS_ACTIVE or site.level >= int(targets.get(str(type),0)) or assigned_worker_ids(state,site).is_empty():
            continue
        if not site.production_state.get("jobs",[]).is_empty() or not site.production_state.get("economy_a_jobs",[]).is_empty():
            continue
        var busy := false
        for id in assigned_worker_ids(state,site):
            var worker: DiscipleState = state.disciples.get(id)
            if worker != null and (not worker.work_cycle_state.is_empty() or not active_resource_timer_for_worker(state,id).is_empty() or disciple_has_active_timed_recipe(state,id) or disciple_has_active_spirit_plot(state,id)):
                busy = true
                break
        if busy:
            continue
        var quote := can_start_upgrade(state,site.id)
        if not bool(quote.get("ok",false)):
            continue
        var cost: Dictionary = quote["cost"]
        if int(cost.get("spirit_stones",0)) > int(economy.r24_available_cash(state)/4):
            continue
        # Keep the opening 40-unit reserve and the pending workshop BOM
        # for unrelated projects. A genuinely demanded source investment
        # can consume its own upgrade BOM but never bypass that reserve.
        var source_investment := site.level < int(workshop_targets.get(str(type),0))
        var ore_floor := 40 if source_investment else maxi(40,int(workshop_inputs.get("thanh_thiet",0)))
        var wood_floor := 40 if source_investment else maxi(40,int(workshop_inputs.get("linh_moc",0)))
        if warehouse.available_quantity(state,&"thanh_thiet") < int(cost.get("thanh_thiet",0))+ore_floor or warehouse.available_quantity(state,&"linh_moc") < int(cost.get("linh_moc",0))+wood_floor:
            continue
        return start_upgrade(state,site.id)
    return {"ok":false,"reason":"reinvest_no_funded_demand"}

# The fixed selection or existing funded demand planner requests only a
# genuinely missing authored ingredient. Qualified downstream alchemy and
# the unchanged R10 region, pair and wage gates authorize the source work.
func _r12_supply_selected_alchemy(state: SimulationState, economy: EconomySystem) -> void:
    if not economy.r12_live_consumers_enabled(state) or sx_v55_bulk_enabled(state) or not state.sect.workforce_enabled or not bool(state.sect.sx01_pill_policy.get("auto_production",false)) or str(state.sect.sx01_pill_policy.get("recipe_mode","")) not in ["fixed","demand"]:
        return
    var demand := str(state.sect.sx01_pill_policy.get("recipe_mode","")) == "demand"
    if not economy.r10_active_expedition(state).is_empty():
        return
    var workforce := WorkforceSystem.new()
    var ids: Array = state.disciples.keys()
    ids.sort()
    for hall in _buildings_of_type(state,TYPE_ALCHEMY_HALL):
        if hall.status != STATUS_ACTIVE or not bool(hall.production_state.get("recipe_enabled",true)):
            continue
        var recipe := StringName(hall.production_state.get("recipe_id",""))
        var parsed := MedicineCatalogueV2.parse_recipe(recipe)
        if not demand and (int(parsed.get("realm",0)) < 18 or hall.level < alchemy_registry.required_hall_level(recipe)):
            continue
        var plan: Dictionary = {}
        var downstream_wage := -1
        var downstream_id: StringName = &""
        for worker_id in active_worker_ids(state,hall):
            var alchemist: DiscipleState = state.disciples.get(worker_id)
            if alchemist == null or not DiscipleRealmProgressV2.progression_ready(alchemist) or not can_disciple_work(state,hall,alchemist) or disciple_has_active_timed_recipe(state,alchemist.id) or not R24EarnedGear.worker_available_for_mentoring(state,alchemist) or workforce.command_kind(alchemist) != &"" or workforce.effective_priority(state,alchemist,PROF_ALCHEMY) <= 0:
                continue
            var level := workforce.profession_level_for_state(state,alchemist,PROF_ALCHEMY)
            var selected_recipe := recipe
            var candidate: Dictionary = {}
            if demand:
                candidate = SX01PillPolicy.funded_demand_plan(state,hall,alchemist,false)
                selected_recipe = StringName(candidate.get("recipe_id",""))
                if int(MedicineCatalogueV2.parse_recipe(selected_recipe).get("realm",0)) < 18:
                    continue
            else:
                if level < alchemy_registry.required_profession_level(recipe):
                    continue
                candidate = _v57_alchemy_plan(state,hall,recipe,level)
            if bool(candidate.get("ok",false)):
                var quality := int(MedicineCatalogueV2.parse_item(StringName(candidate.get("output_resource_id",""))).get("quality",0))
                var wage := economy.r24_quote_cents(state,alchemist,PROF_ALCHEMY,str(selected_recipe),quality)
                if wage >= 0 and economy.live_labor_enabled(state,alchemist):
                    wage = 0
                if quality <= 0 or wage < 0 or not economy.r24_can_admit(state,wage):
                    continue
                plan = candidate
                downstream_wage = wage
                downstream_id = alchemist.id
                break
        if plan.is_empty() or downstream_wage < 0:
            continue
        var requirements: Dictionary = plan["requirements"]
        if not bool(MedicineResourceSourceV1.routes_for_requirements(requirements).get("ok",false)):
            continue
        for region in EconomySystem.R10_SOURCES:
            var spec: Dictionary = EconomySystem.R10_SOURCES[region]
            var resource := StringName(spec["resource"])
            if bool(warehouse.rule(state,resource).get("locked",false)) or int(requirements.get(str(resource),0)) <= warehouse.available_quantity(state,resource) or not economy.r10_verified_region(state,region):
                continue
            # Select the best qualified funded pair; keep the downstream
            # alchemist free and never commandeer a disabled profession.
            var gatherers: Array = []
            var haulers: Array = []
            var organization := OrganizationSystem.new()
            for raw_id in ids:
                var actor: DiscipleState = state.disciples[raw_id]
                if actor.id == downstream_id or not economy._r10_worker_ready(state,actor,int(spec["realm"])) or workforce.command_kind(actor) != &"":
                    continue
                var logistics := organization.combat_role_for_disciple(state,actor.id) == OrganizationSystem.ROLE_LOGISTICS
                var profession := WorkforceSystem.PROF_LOGISTICS if logistics else PROF_MINING
                if workforce.effective_priority(state,actor,profession) <= 0:
                    continue
                var wage := economy.r24_service_wage_cents(state,actor,profession,6000) if logistics else economy.r24_quote_cents(state,actor,profession,str(resource))
                if wage < 0:
                    continue
                if economy.live_labor_enabled(state,actor):
                    wage = 0
                var entry := {"id":actor.id,"level":workforce.profession_level_for_state(state,actor,profession),"wage":wage}
                if logistics:
                    haulers.append(entry)
                else:
                    gatherers.append(entry)
            var order_by_level := func(a: Dictionary,b: Dictionary) -> bool:
                return str(a["id"]) < str(b["id"]) if int(a["level"]) == int(b["level"]) else int(a["level"]) > int(b["level"])
            gatherers.sort_custom(order_by_level)
            haulers.sort_custom(order_by_level)
            var available := economy.r24_available_cash(state)
            var downstream_cost := int((downstream_wage+99)/100)
            for gather in gatherers:
                for haul in haulers:
                    if int((int(gather["wage"])+99)/100)+int((int(haul["wage"])+99)/100)+downstream_cost > available:
                        continue
                    var result := economy.start_regional_expedition(state,region,StringName(gather["id"]),StringName(haul["id"]),"auto:%s:%d"%[region,state.tick],downstream_wage)
                    if bool(result.get("ok",false)):
                        return

func _default_alchemy_state() -> Dictionary:
    return {"recipe_enabled": true, "recipe_id": str(AlchemyRecipeRegistry.RECIPE_HOI_XUAN_DAN), "job_sequence": 0, "jobs": []}

func _ensure_alchemy_state(hall: BuildingState) -> Dictionary:
    if hall == null or hall.building_type != TYPE_ALCHEMY_HALL:
        return {}
    var raw := hall.production_state
    var data: Dictionary = raw.duplicate(true) if raw is Dictionary else {}
    data["recipe_enabled"] = bool(data.get("recipe_enabled", true))
    var recipe_id := StringName(data.get("recipe_id", str(AlchemyRecipeRegistry.RECIPE_HOI_XUAN_DAN)))
    if not alchemy_registry.has(recipe_id):
        recipe_id = AlchemyRecipeRegistry.RECIPE_HOI_XUAN_DAN
    data["recipe_id"] = str(recipe_id)
    data["job_sequence"] = maxi(int(data.get("job_sequence", 0)), 0)
    var jobs: Array = []
    var seen_workers: Dictionary = {}
    var raw_jobs = data.get("jobs", [])
    if raw_jobs is Array:
        for raw_job in raw_jobs:
            if not (raw_job is Dictionary):
                continue
            var worker_id := str(raw_job.get("worker_id", ""))
            var job_id := str(raw_job.get("job_id", ""))
            var current_recipe := StringName(raw_job.get("recipe_id", ""))
            if worker_id == "" or job_id == "" or seen_workers.has(worker_id) or not alchemy_registry.has(current_recipe):
                continue
            var started_tick := int(raw_job.get("started_tick", 0))
            var finish_tick := int(raw_job.get("finish_tick", started_tick + 1))
            if finish_tick <= started_tick:
                continue
            var inputs_raw = raw_job.get("inputs", {})
            var inputs: Dictionary = inputs_raw.duplicate(true) if inputs_raw is Dictionary else {}
            jobs.append({
                "job_id": job_id,
                "recipe_id": str(current_recipe),
                "worker_id": worker_id,
                "started_tick": started_tick,
                "finish_tick": finish_tick,
                "inputs": inputs,
                "output_resource_id": str(raw_job.get("output_resource_id", alchemy_registry.output_resource_id(current_recipe))),
                "output_quantity": maxi(int(raw_job.get("output_quantity", alchemy_registry.output_quantity(current_recipe))), 1),
                "profession_xp_gain": maxf(float(raw_job.get("profession_xp_gain", 0.0)), 0.0),
                "economy_a_wage_eligible": bool(raw_job.get("economy_a_wage_eligible", false)),
                "r24_wage_cents": int(raw_job.get("r24_wage_cents",-1)),
                "labor_contract":raw_job.get("labor_contract",{}).duplicate(true),
                "quality_roll":raw_job.get("quality_roll",{}).duplicate(true),
                "mentor_id": str(raw_job.get("mentor_id","")),
                "r24_mentor_wage_cents": int(raw_job.get("r24_mentor_wage_cents",-1))
            })
            if raw_job.has("inputs_v3"):
                jobs.back()["inputs_v3"] = raw_job.get("inputs_v3",{}).duplicate(true)
                jobs.back()["unit_schema"] = int(raw_job.get("unit_schema",0))
                if raw_job.has("v3_base_herbs"):
                    jobs.back()["v3_base_herbs"] = raw_job["v3_base_herbs"].duplicate(true)
                if raw_job.has("v3_special_ingredient"):
                    jobs.back()["v3_special_ingredient"] = str(raw_job["v3_special_ingredient"])
            seen_workers[worker_id] = true
    data["jobs"] = jobs
    hall.production_state = data
    return data

func alchemy_jobs(state: SimulationState, hall: BuildingState = null) -> Array:
    var target := hall if hall != null else primary_building(state, TYPE_ALCHEMY_HALL)
    if target == null:
        return []
    return Array(_ensure_alchemy_state(target).get("jobs", [])).duplicate(true)

# V5.7 P0: a read-only snapshot of in-flight job ownership. Rebuild after
# any authoritative building mutation, on a new minute, or on a new state.
# The cache is NOT serialized and never settles resources or wages.
var _timed_job_cache_state_id: int = -1
var _timed_job_cache_tick: int = -1
var _timed_job_cache_building_revision: int = -1
var _timed_job_cache_building_count: int = -1
var _timed_alchemy_by_worker: Dictionary = {}
var _timed_resource_by_worker: Dictionary = {}

func _refresh_timed_job_index(state: SimulationState) -> void:
    if (
        _timed_job_cache_state_id == state.get_instance_id()
        and _timed_job_cache_tick == state.tick
        and _timed_job_cache_building_revision == state.building_event_count
        and _timed_job_cache_building_count == state.buildings.size()
    ):
        return
    var alchemy: Dictionary = {}
    var resource: Dictionary = {}
    # Keep historical building iteration order when resolving malformed
    # duplicate job owners; do not change source transaction semantics.
    for raw_site in state.buildings.values():
        if not (raw_site is BuildingState):
            continue
        var site: BuildingState = raw_site
        if site.building_type == TYPE_ALCHEMY_HALL:
            for raw_job in alchemy_jobs(state, site):
                if not (raw_job is Dictionary):
                    continue
                var key := str(raw_job.get("worker_id", ""))
                if not key.is_empty() and not alchemy.has(key):
                    alchemy[key] = raw_job.duplicate(true)
        elif state.sect.economy_a_enabled and site.building_type in [TYPE_MINE, TYPE_LINH_FOREST]:
            for raw_job in resource_timer_jobs(site):
                if not (raw_job is Dictionary):
                    continue
                var key := str(raw_job.get("worker_id", ""))
                if not key.is_empty() and not resource.has(key):
                    resource[key] = raw_job.duplicate(true)
    _timed_alchemy_by_worker = alchemy
    _timed_resource_by_worker = resource
    _timed_job_cache_state_id = state.get_instance_id()
    _timed_job_cache_tick = state.tick
    _timed_job_cache_building_revision = state.building_event_count
    _timed_job_cache_building_count = state.buildings.size()

func active_alchemy_job_for_worker(state: SimulationState, disciple_id: StringName) -> Dictionary:
    if state.disciples.size() >= WORKSITE_INDEX_MIN_ROSTER:
        _refresh_timed_job_index(state)
        return _timed_alchemy_by_worker.get(str(disciple_id), {}).duplicate(true)
    for hall in _buildings_of_type(state, TYPE_ALCHEMY_HALL):
        for raw_job in alchemy_jobs(state, hall):
            if raw_job is Dictionary and str(raw_job.get("worker_id", "")) == str(disciple_id):
                return (raw_job as Dictionary).duplicate(true)
    return {}

func disciple_has_active_timed_recipe(state: SimulationState, disciple_id: StringName) -> bool:
    return not active_alchemy_job_for_worker(state, disciple_id).is_empty() or not active_resource_timer_for_worker(state, disciple_id).is_empty() or R24EarnedGear.worker_busy(state,disciple_id)

# Selection affects future jobs only; running jobs retain their frozen recipe.
func set_alchemy_recipe(state: SimulationState, hall_id: StringName, recipe_id: StringName) -> bool:
    if not state.buildings.has(str(hall_id)) or not alchemy_registry.has(recipe_id): return false
    var hall: BuildingState = state.buildings[str(hall_id)]
    if hall.building_type != TYPE_ALCHEMY_HALL: return false
    var data := _ensure_alchemy_state(hall)
    data["recipe_id"] = str(recipe_id)
    hall.production_state = data
    # Explicit recipe selection (including existing B3 craft command) is fixed.
    # The new demand planner never overrides a user's selected recipe.
    if SX01PillPolicy.active(state):
        SX01PillPolicy.configure(state, "recipe_mode", "fixed")
    state.building_event_count += 1
    return true

func set_alchemy_recipe_enabled(state: SimulationState, hall_id: StringName, enabled: bool) -> bool:
    if not state.buildings.has(str(hall_id)):
        return false
    var hall: BuildingState = state.buildings[str(hall_id)]
    if hall.building_type != TYPE_ALCHEMY_HALL:
        return false
    var data := _ensure_alchemy_state(hall)
    data["recipe_enabled"] = enabled
    hall.production_state = data
    state.building_event_count += 1
    return true

# V5.7 explicit quality mode is opt-in per real Alchemy Hall. Zero keeps
# old save behavior; grades 1..4 craft 36+ profession bonus in 3 base minutes.
# Rare catalysts are actual Warehouse IDs with earned/paid source routes.
const V57_QUALITY_HALL_LEVEL := [1,5,10,20]
const V57_QUALITY_PROF_LEVEL := [0,2,5,10]
const V57_QUALITY_CATALYSTS := {
    1:{},
    2:{"tu_van_thao":1},
    3:{"huyen_thiet":1,"linh_tuy":1},
    # Never consume Linh Tuyen Heart fragments meant for Field milestones.
    4:{"tu_van_thao":2,"huyen_thiet":2,"tinh_lang_bi":1}
}

func set_alchemy_quality(state: SimulationState, hall_id: StringName, quality: int) -> Dictionary:
    if state == null or quality < 0 or quality > 4 or not state.buildings.has(str(hall_id)):
        return {"ok":false,"reason":"invalid_quality_selection"}
    var hall: BuildingState = state.buildings[str(hall_id)]
    if hall.building_type != TYPE_ALCHEMY_HALL:
        return {"ok":false,"reason":"wrong_building_type"}
    var data := _ensure_alchemy_state(hall)
    var recipe := StringName(data.get("recipe_id",""))
    if quality > 0 and MedicineCatalogueV2.parse_recipe(recipe).is_empty():
        return {"ok":false,"reason":"quality_requires_graded_recipe"}
    var required_quality_level := int(V57_QUALITY_HALL_LEVEL[maxi(0,quality-1)])
    if _v3_active(state) and quality in [1,2,3,4]:
        var adapter = load(V3_DATA_SCRIPT)
        var v3: Dictionary = adapter.recipe_plan(recipe,quality) if adapter != null else {}
        if not v3.is_empty():
            required_quality_level = maxi(alchemy_registry.required_hall_level(recipe),int(v3["facility_level"]))
    if quality > 0 and hall.level < required_quality_level:
        return {"ok":false,"reason":"quality_requires_hall_upgrade"}
    data["v57_selected_quality"] = quality
    hall.production_state = data
    if SX01PillPolicy.active(state):
        SX01PillPolicy.configure(state,"recipe_mode","fixed")
    state.building_event_count += 1
    return {"ok":true,"selected_quality":quality}

# Frozen schema 1 keeps the old paid minimum; new schema 2 treats the paid
# catalyst grade as a target with variance. Existing catalogue and paid
# ingredient/admission gates remain, as does the existing promotion ceiling.
static func alchemy_quality_mix(seed: int, job_id: String, quantity: int,
        minimum: int, maximum: int, factor: float, variable_grade: bool = false) -> Array:
    if quantity <= 0 or quantity > 1000000 or minimum < 1 or maximum > 4 or maximum < minimum or not is_finite(factor) or factor < 0.75 or factor > 2.5:
        return []
    var counts: Array = [0,0,0,0]
    var rng := RandomNumberGenerator.new()
    rng.seed = (str(seed)+":"+job_id+":alchemy").sha256_text().substr(0,8).hex_to_int()
    for i in range(quantity):
        var roll := rng.randf()
        # New paid catalyst grade is an investment target, not a guaranteed
        # output floor. Older frozen jobs still use the original distribution.
        var downgrade := 0.20/factor if variable_grade and minimum > 1 else 0.0
        var grade := minimum
        if roll < downgrade:
            grade = minimum-1
        else:
            roll = (roll-downgrade)/(1.0-downgrade)
            var promotion := 3 if roll < 0.001*factor*factor else (2 if roll < 0.03*factor else (1 if roll < 0.20*factor else 0))
            grade = mini(maximum,minimum+promotion)
        counts[grade-1] = int(counts[grade-1])+1
    return counts

# Actual new admissions use exact V3 input units. Whole-lot cover is
# retained solely for the existing source-demand UI and old read models.
func alchemy_plan_has_inputs(state: SimulationState, plan: Dictionary) -> bool:
    if int(plan.get("unit_schema",0)) == 3:
        return warehouse.can_consume_v3_requirements(state,plan.get("requirements_v3",{}))
    return warehouse.can_consume_requirements(state,plan.get("requirements",{}))

func set_v3_special_alchemy(state: SimulationState, hall_id: StringName, ingredient: StringName) -> bool:
    var hall: BuildingState = state.buildings.get(str(hall_id))
    if not _v3_active(state) or hall == null or hall.building_type != TYPE_ALCHEMY_HALL or (ingredient != &"" and not ResourceRegistry.V3_SPECIAL_HERBS.has(str(ingredient))):
        return false
    hall.production_state["v3_special_ingredient"] = str(ingredient)
    state.building_event_count += 1
    return true

func set_v3_herb_grade_policy(state: SimulationState, hall_id: StringName, enabled: bool) -> bool:
    var hall: BuildingState = state.buildings.get(str(hall_id))
    if not _v3_active(state) or hall == null or hall.building_type != TYPE_ALCHEMY_HALL:
        return false
    hall.production_state["v3_use_graded_herbs"] = enabled
    state.building_event_count += 1
    return true

func v3_alchemy_requirements(state: SimulationState, hall: BuildingState) -> Dictionary:
    if hall == null or not _v3_active(state) or not bool(hall.production_state.get("recipe_enabled",true)):
        return {}
    var adapter = load(V3_DATA_SCRIPT)
    var recipe := StringName(hall.production_state.get("recipe_id",""))
    var grade := maxi(1,int(hall.production_state.get("v57_selected_quality",0)))
    var row: Dictionary = adapter.recipe_plan(recipe,grade) if adapter != null else {}
    if row.is_empty() or hall.level < maxi(alchemy_registry.required_hall_level(recipe),int(row["facility_level"])):
        return {}
    var alt: Dictionary = adapter.special_medicine_row(row,StringName(hall.production_state.get("v3_special_ingredient","")))
    if not alt.is_empty():
        row = alt
    var allocated: Dictionary = adapter.graded_medicine_plan(state,row,bool(hall.production_state.get("v3_use_graded_herbs",false)))
    return allocated.get("inputs_v3",{}) if not allocated.is_empty() else adapter.merged_medicine_bom(row)

func _v3_alchemy_plan(state: SimulationState, hall: BuildingState, recipe_id: StringName, profession_level: int, quality: int) -> Dictionary:
    if not _v3_active(state) or quality not in [1,2,3,4]:
        return {}
    var adapter = load(V3_DATA_SCRIPT)
    var row: Dictionary = adapter.recipe_plan(recipe_id,quality) if adapter != null else {}
    if row.is_empty():
        return {}
    # Existing source/gate authority remains stricter where applicable.
    if hall.level < maxi(alchemy_registry.required_hall_level(recipe_id),int(row["facility_level"])) or profession_level < maxi(alchemy_registry.required_profession_level(recipe_id),int(row["profession_min"])):
        return {"ok":false,"reason":"v3_alchemy_level_required"}
    var alt: Dictionary = adapter.special_medicine_row(row,StringName(hall.production_state.get("v3_special_ingredient","")))
    if not alt.is_empty():
        row = alt
    var exact: Dictionary = adapter.merged_medicine_bom(row)
    var cover: Dictionary = adapter.whole_lot_cover(exact)
    if cover.is_empty():
        return {"ok":false,"reason":"v3_recipe_source_unmapped"}
    var output := MedicineCatalogueV2.item_id(str(row["family"]),int(row["realm"]),quality)
    if output == &"":
        return {"ok":false,"reason":"v3_recipe_output_missing"}
    var graded: Dictionary = adapter.graded_medicine_plan(state,row,bool(hall.production_state.get("v3_use_graded_herbs",false)))
    if graded.is_empty() or adapter.grade_profile(row,graded["inputs_v3"],graded["base_herbs"]).is_empty():
        return {"ok":false,"reason":"v3_graded_allocation_invalid"}
    return {"ok":true,"unit_schema":3,"requirements":cover,"requirements_v3":graded["inputs_v3"],
        "v3_base_herbs":graded["base_herbs"],"v3_special_ingredient":str(row.get("special_ingredient","")),
        "output_resource_id":str(output),"output_quantity":int(row["output"]),
        "cycle_ticks":int(row["cycle_minutes"]),"selected_quality":quality,
        "standard_work":int(row["standard_work"]),"prep_realm":int(row["prep_realm"]),
        "reference_batch_cost_CT":float(row["reference_batch_cost_CT"])}

func _v57_alchemy_plan(state: SimulationState, hall: BuildingState,
        recipe_id: StringName, profession_level: int) -> Dictionary:
    var requirements := alchemy_registry.inputs(recipe_id)
    var requested := int(hall.production_state.get("v57_selected_quality",0))
    var high_recipe := MedicineCatalogueV2.parse_recipe(recipe_id)
    var v3_plan := _v3_alchemy_plan(state,hall,recipe_id,profession_level,maxi(1,requested))
    if not v3_plan.is_empty():
        return v3_plan
    # Only unconverted recipe realms use the legacy compatibility path.
    # Demand mode uses the existing authored standard Q1 batch, not the
    # legacy single-pill pilot. Fixed/manual and in-flight jobs untouched.
    if requested == 0 and not high_recipe.is_empty() and EconomySystem.new().live_business_enabled(state) and str(state.sect.sx01_pill_policy.get("recipe_mode","")) == "demand":
        requested = 1
    if int(high_recipe.get("realm",0)) >= 3:
        # No legacy two-LT salary or SX bulk multiplier for these new plans.
        if not EconomySystem.new().r24_funded_jobs_enabled(state) or sx_v55_bulk_enabled(state):
            return {"ok":false,"reason":"r24_requires_funded_normal_production"}
        var quality := maxi(1,requested)
        if quality > 4 or hall.level < int(V57_QUALITY_HALL_LEVEL[quality-1]) or profession_level < int(V57_QUALITY_PROF_LEVEL[quality-1]):
            return {"ok":false,"reason":"quality_not_unlocked"}
        var high := MedicineCatalogueV2.r24_plan(recipe_id,quality)
        if high.is_empty():
            return {"ok":false,"reason":"r24_missing_grade_bom"}
        return {"ok":true,"requirements":high["inputs"],"output_resource_id":str(
            MedicineCatalogueV2.item_id(str(high_recipe["family"]),int(high_recipe["realm"]),quality)),
            "output_quantity":int(high["output_quantity"]),"cycle_ticks":int(high["cycle_ticks"]),"selected_quality":quality}
    if requested == 0:
        var output := alchemy_registry.output_resource_id(recipe_id)
        var parsed_legacy_mode := MedicineCatalogueV2.parse_recipe(recipe_id)
        if not parsed_legacy_mode.is_empty():
            # New jobs must explicitly pay catalysts for Q2-Q4, never receive
            # automatically promoted high-grade outputs from a Q1 ingredient BOM.
            output = MedicineCatalogueV2.item_id(
                str(parsed_legacy_mode["family"]),int(parsed_legacy_mode["realm"]),1)
        return {"ok":true,"requirements":sx_v55_common_requirements(state,requirements),
            "output_quantity":alchemy_registry.output_quantity(recipe_id),
            "cycle_ticks":alchemy_registry.base_cycle_ticks(recipe_id),
            "output_resource_id":str(output)}
    var parsed := MedicineCatalogueV2.parse_recipe(recipe_id)
    if parsed.is_empty() or requested < 1 or requested > 4:
        return {"ok":false,"reason":"invalid_quality_recipe"}
    if hall.level < int(V57_QUALITY_HALL_LEVEL[requested-1])             or profession_level < int(V57_QUALITY_PROF_LEVEL[requested-1]):
        return {"ok":false,"reason":"quality_not_unlocked"}
    # V5.6-G grade-mode BOM: 36 output pills consume earned mineral/wood
    # as well as herbs, unlike the historical one-pill recipe.
    if str(parsed["family"]) == MedicineCatalogueV2.FAMILY_HEAL:
        requirements["linh_moc"] = int(requirements.get("linh_moc",0))+1
    elif str(parsed["family"]) == MedicineCatalogueV2.FAMILY_TUVI:
        requirements["thanh_thiet"] = int(requirements.get("thanh_thiet",0))+2
        requirements["linh_moc"] = int(requirements.get("linh_moc",0))+1
    for raw_id in V57_QUALITY_CATALYSTS[requested].keys():
        requirements[raw_id] = int(requirements.get(raw_id,0)) + int(V57_QUALITY_CATALYSTS[requested][raw_id])
    var result_id := MedicineCatalogueV2.item_id(str(parsed["family"]),int(parsed["realm"]),requested)
    if result_id == &"":
        return {"ok":false,"reason":"quality_output_missing"}
    return {
        "ok":true,"requirements":sx_v55_common_requirements(state,requirements),
        "output_resource_id":str(result_id),
        "output_quantity":(6 if str(parsed["family"]) == MedicineCatalogueV2.FAMILY_BREAK else 36) + (
            int(profession_level/20) if str(parsed["family"]) == MedicineCatalogueV2.FAMILY_BREAK
            else 3*int(profession_level/10)
        ),
        "cycle_ticks":3,
        "selected_quality":requested
    }

# SX-07 cost estimate for QA/UI, not a second price authority. Uses
# ResourceRegistry resale reference values and the current actual wage policy.
# Field planting, opportunity costs, tax and NPC buy premium are EXCLUDED.
# Never use it to credit money or to authorize a recipe.
func alchemy_batch_cost_reference(state: SimulationState, hall_id: StringName,
        recipe_id: StringName, profession_level: int) -> Dictionary:
    if state == null or not state.buildings.has(str(hall_id)):
        return {"ok":false,"reason":"unknown_hall"}
    var hall: BuildingState = state.buildings[str(hall_id)]
    if hall.building_type != TYPE_ALCHEMY_HALL or not alchemy_registry.has(recipe_id):
        return {"ok":false,"reason":"unavailable_recipe"}
    var plan := _v57_alchemy_plan(state,hall,recipe_id,profession_level)
    if not bool(plan.get("ok",false)):
        return plan
    var proof := MedicineResourceSourceV1.routes_for_requirements(plan.get("requirements",{}))
    if not bool(proof.get("ok",false)):
        return {"ok":false,"reason":"unverified_source",
            "ingredient_id":str(proof.get("ingredient_id",""))}
    if int(plan.get("unit_schema",0)) == 3:
        var batch_cost := float(plan["reference_batch_cost_CT"])
        var labor_cost := int(plan["standard_work"])
        return {"ok":true,"pricing_status":"V3_REFERENCE_ONLY","missing_reference_prices":[],
            "materials_reference_lt":maxf(0.0,batch_cost-labor_cost),"wage_policy_lt":0,
            "funded_wage_reference_cents":0,"labor_reference_lt":labor_cost,"total_reference_lt":batch_cost,
            "output_quantity":int(plan["output_quantity"]),"per_pill_reference_lt":batch_cost/float(plan["output_quantity"]),
            "cycle_ticks":int(plan["cycle_ticks"]),"source_provenance":proof,"excludes":["actual_market_price","quality_premium"],
            "requirements_v3":plan["requirements_v3"],"unit_schema":3}
    var resources := ResourceRegistry.new()
    var material_value := 0
    var unpriced: Array[String] = []
    var r24_references: Dictionary = {"thanh_linh_thao":6,"linh_coc":4,"tu_van_thao":8,"huyet_linh_sam":23,"kim_cot_thao":56,"tien_tuy_lien":273,"linh_moc":2,"huyen_thiet":10,"than_mach_tinh":1388,"bat_hoai_tuy_dich":711,"hon_don_tuy_hoa":4236,"tmb.monster.material.r03.essence":52,"tmb.monster.material.r03.bone":18,"tmb.monster.material.r04.essence":65,"tmb.monster.material.r04.bone":22,"tmb.monster.material.r05.essence":82,"tmb.monster.material.r05.bone":28,"tmb.monster.material.r06.essence":102,"tmb.monster.material.r06.bone":34,"tmb.monster.material.r07.essence":50,"tmb.monster.material.r07.bone":17,"tmb.monster.material.r08.essence":159,"tmb.monster.material.r08.bone":53,"tmb.monster.material.r09.essence":199,"tmb.monster.material.r09.bone":67,"tmb.monster.material.r10.essence":248,"tmb.monster.material.r10.bone":83,"linh_thu_cot_ngoc":252,"tmb.monster.material.r11.bone":84,"tmb.monster.material.r12.essence":387,"tmb.monster.material.r12.bone":129,"tmb.monster.material.r13.essence":393,"tmb.monster.material.r13.bone":131,"tmb.monster.material.r14.essence":492,"tmb.monster.material.r14.bone":164,"tmb.monster.material.r15.essence":298,"tmb.monster.material.r15.bone":100,"tmb.monster.material.r16.essence":768,"tmb.monster.material.r16.bone":256,"tmb.monster.material.r17.essence":960,"tmb.monster.material.r17.bone":320,"dai_la_kim_cot":1200,"tmb.monster.material.r18.bone":400,"tmb.monster.material.r19.essence":1499,"tmb.monster.material.r19.bone":500,"tmb.monster.material.r20.essence":1874,"tmb.monster.material.r20.bone":625,"tmb.monster.material.r21.essence":1249,"than_thu_cot":1249,"tmb.monster.material.r22.essence":2928,"tmb.monster.material.r22.bone":976,"tmb.monster.material.r23.essence":3660,"tmb.monster.material.r23.bone":1220,"tmb.monster.material.r24.essence":4574,"tmb.monster.material.r24.bone":1525,"tmb.monster.material.r25.essence":5718,"tmb.monster.material.r25.bone":1906,"tmb.monster.material.r26.essence":3466,"tmb.monster.material.r26.bone":1156,"tmb.monster.material.r27.essence":8934,"tmb.monster.material.r27.bone":2978,"tmb.monster.material.r28.essence":11167,"tmb.monster.material.r28.bone":3723,"tmb.monster.material.r29.essence":13959,"tmb.monster.material.r29.bone":4653,"tinh_lang_bi":10,"linh_tuy":14,"huyet_thu_tinh_huyet":84,"tien_thu_chan_cot":497,"bat_diet_than_cot":5776,"an_nhan_gioi":9000,"an_tien_gioi":380000,"an_than_gioi":9500000,"thanh_thiet":8,"yeu_dan":18}
    for id in plan["requirements"].keys():
        var amount := int(plan["requirements"][id])
        var reference := int(resources.definition(StringName(id)).get("market_value",0))
        if reference <= 0:
            reference = int(r24_references.get(str(id),0))
        if amount <= 0:
            return {"ok":false,"reason":"invalid_bom_quantity"}
        if reference <= 0:
            unpriced.append(str(id))
        else:
            material_value += amount*reference
    var wage := maxi(int(state.sect.economy_a_policy.get("wage_per_batch",2)),0) \
        if state.sect.economy_a_enabled else 0
    var quality := int(MedicineCatalogueV2.parse_item(StringName(plan.get("output_resource_id",""))).get("quality",0))
    var funded_wage := EconomySystem.new().r24_recipe_wage_reference_cents(state,str(recipe_id),quality,profession_level) if quality > 0 else -1
    var labor_reference := float(funded_wage)/100.0 if funded_wage >= 0 else float(wage)
    var quantity := int(plan.get("output_quantity",0))
    if quantity <= 0:
        return {"ok":false,"reason":"invalid_output_quantity"}
    return {"ok":unpriced.is_empty(),"pricing_status":"REFERENCE_ONLY" if unpriced.is_empty() else "MISSING_REFERENCE_PRICES",
        "missing_reference_prices":unpriced,
        "materials_reference_lt":material_value,"wage_policy_lt":wage,
        "funded_wage_reference_cents":funded_wage,"labor_reference_lt":labor_reference,
        "total_reference_lt":material_value+labor_reference,
        "output_quantity":quantity,"per_pill_reference_lt":float(material_value+labor_reference)/float(quantity),
        "cycle_ticks":int(plan.get("cycle_ticks",0)),
        "source_provenance":proof,
        "excludes":["crop_planting_stones","opportunity_cost","tax","npc_buy_premium"]}

func alchemy_can_start(state: SimulationState, disciple: DiscipleState) -> Dictionary:
    if disciple == null or disciple.region_id != &"sect":
        return {"ok": false, "reason": "invalid_worker"}
    var hall := _building_for_disciple(state, TYPE_ALCHEMY_HALL, disciple)
    if hall == null or not can_disciple_work(state, hall, disciple):
        return {"ok": false, "reason": "no_active_alchemy_slot"}
    var data := _ensure_alchemy_state(hall)
    if not bool(data.get("recipe_enabled", true)):
        return {"ok": false, "reason": "recipe_policy_disabled"}
    if disciple_has_active_timed_recipe(state, disciple.id):
        return {"ok": false, "reason": "worker_busy_alchemy"}
    var recipe_id := SX01PillPolicy.planned_recipe(state,hall,disciple) if SX01PillPolicy.active(state) else StringName(data.get("recipe_id", str(AlchemyRecipeRegistry.RECIPE_HOI_XUAN_DAN)))
    if recipe_id == &"":
        return {"ok": false, "reason": "sx01_target_or_ingredients_unavailable"}
    if hall.level < alchemy_registry.required_hall_level(recipe_id):
        return {"ok": false, "reason": "alchemy_hall_level_too_low"}
    # The availability read-model and the actual work transaction must enforce
    # the SAME profession gate. Otherwise tier-2 recipes appear actionable for
    # an untrained worker, only to be rejected after the player presses WORK.
    var profession_level := WorkforceSystem.new().profession_level_for_state(state, disciple, PROF_ALCHEMY)
    if profession_level < alchemy_registry.required_profession_level(recipe_id):
        return {"ok": false, "reason": "profession_level_too_low"}
    var plan := _v57_alchemy_plan(state,hall,recipe_id,profession_level)
    if not bool(plan.get("ok",false)):
        return plan
    var requirements: Dictionary = plan["requirements"]
    # Source gate for new batches: even a QA-injected Warehouse stack cannot
    # authorize a recipe with an orphan, unproven ingredient. Old pending
    # jobs settle from their original frozen transaction, unchanged.
    if not MedicineCatalogueV2.parse_recipe(recipe_id).is_empty():
        var proof := MedicineResourceSourceV1.routes_for_requirements(requirements)
        if not bool(proof.get("ok",false)):
            return {"ok":false,"reason":"recipe_source_unavailable",
                "ingredient_id":str(proof.get("ingredient_id",""))}
    if not alchemy_plan_has_inputs(state,plan):
        return {"ok": false, "reason": "insufficient_or_reserved_inputs"}
    if int(plan.get("unit_schema",0)) == 3 and int(disciple.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(plan.get("prep_realm",1)):
        return {"ok":false,"reason":"v3_alchemy_preparation_realm"}
    var output_id := StringName(plan.get("output_resource_id",""))
    var quality := int(MedicineCatalogueV2.parse_item(output_id).get("quality",0))
    var wage_cents := -1
    var economy := EconomySystem.new()
    if quality > 0 and DiscipleRealmProgressV2.owns_v2_progression(disciple):
        wage_cents = economy.r24_quote_cents(state,disciple,PROF_ALCHEMY,str(recipe_id),quality)
    if economy.r24_production_quote_required(state,disciple):
        if wage_cents < 0:
            return {"ok":false,"reason":"r24_production_quote_unavailable"}
        if hall.status != STATUS_ACTIVE or disciple.hp <= 0.0 or disciple.injury_level != 0:
            return {"ok":false,"reason":"paid_producer_unavailable"}
    if int(MedicineCatalogueV2.parse_recipe(recipe_id).get("realm",0)) >= 3 and wage_cents < 0:
        return {"ok":false,"reason":"r24_requires_eligible_paid_alchemist"}
    var v3_exact := int(plan.get("unit_schema",0)) == 3
    var standard_work := int(plan["standard_work"]) if v3_exact else int(plan.get("cycle_ticks",alchemy_registry.base_cycle_ticks(recipe_id)))*60
    var labor := economy.labor_snapshot(state,disciple,PROF_ALCHEMY,
        standard_work,true,0 if v3_exact else wage_cents) if wage_cents >= 0 else {}
    if v3_exact and labor.is_empty():
        return {"ok":false,"reason":"v3_alchemy_paid_worker_required"}
    if not labor.is_empty():
        wage_cents = 0
    if not economy.r24_can_admit(state,wage_cents):
        return {"ok":false,"reason":"insufficient_funded_wage"}
    return {"ok": true, "hall_id": str(hall.id), "recipe_id": str(recipe_id),
        "requirements": requirements,"plan":plan,"r24_wage_cents":wage_cents,"labor_contract":labor}

func perform_alchemy_step(state: SimulationState, disciple: DiscipleState, profession_level: int, work_speed: float, profession_xp_gain: float, mentor_id: StringName = &"") -> Dictionary:
    var check := alchemy_can_start(state, disciple)
    if not bool(check.get("ok", false)):
        return {"ok": false, "completed": false, "reason": str(check.get("reason", "cannot_start"))}
    var hall: BuildingState = state.buildings[str(check.get("hall_id", ""))]
    var data := _ensure_alchemy_state(hall)
    var recipe_id := StringName(check.get("recipe_id", ""))
    if profession_level < alchemy_registry.required_profession_level(recipe_id):
        return {"ok": false, "completed": false, "reason": "profession_level_too_low"}
    var mentor: DiscipleState = null
    var mentor_wage := -1
    if mentor_id != &"":
        var learner_wage := int(check.get("r24_wage_cents",-1))
        var economy := EconomySystem.new()
        var workforce := WorkforceSystem.new()
        mentor = state.disciples.get(mentor_id)
        if mentor_id == disciple.id or learner_wage < 0 or not R24EarnedGear.worker_available_for_mentoring(state,mentor) or not active_worker_ids(state,hall).has(mentor_id) or not R24EarnedGear.worker_available_for_mentoring(state,disciple):
            return {"ok":false,"completed":false,"reason":"alchemy_mentor_pair_unavailable"}
        var mentor_level := workforce.profession_level_for_state(state,mentor,PROF_ALCHEMY)
        var learner_level := workforce.profession_level_for_state(state,disciple,PROF_ALCHEMY)
        if mentor_level <= learner_level or mentor_level < alchemy_registry.required_profession_level(recipe_id) or R24EarnedGear.occupied_job_slots(data.get("jobs",[]))+2 > worker_slots(hall):
            return {"ok":false,"completed":false,"reason":"alchemy_mentor_expertise_or_capacity"}
        var quality := int(MedicineCatalogueV2.parse_item(StringName(check.get("plan",{}).get("output_resource_id",""))).get("quality",0))
        mentor_wage = economy.r24_quote_cents(state,mentor,PROF_ALCHEMY,str(recipe_id),quality)
        if mentor_wage < 0 or economy.r24_available_cash(state) < ceili(float(learner_wage)/100.0)+ceili(float(mentor_wage)/100.0):
            return {"ok":false,"completed":false,"reason":"alchemy_mentor_unfunded"}
    var requirements: Dictionary = check.get("requirements", {}).duplicate(true)
    var exact_plan: Dictionary = check.get("plan",{})
    var v3_exact := int(exact_plan.get("unit_schema",0)) == 3
    if v3_exact and mentor_id != &"":
        return {"ok":false,"completed":false,"reason":"v3_alchemy_mentor_contract_pending"}
    var consumed := warehouse.consume_v3_requirements(state,exact_plan.get("requirements_v3",{})) if v3_exact else warehouse.consume_requirements(state,requirements)
    if not consumed:
        return {"ok": false, "completed": false, "reason": "input_commit_failed"}
    # Only the newly committed job uses this choice; older snapshots keep their
    # recipe_id/output and cannot change when the next target changes.
    if str(data.get("recipe_id", "")) != str(recipe_id):
        data["recipe_id"] = str(recipe_id)
    var sequence := int(data.get("job_sequence", 0)) + 1
    var alchemy_factor := 1.0 - SectHallSystemV1.role_effect(state, SectHallSystemV1.OFFICE_ALCHEMIST)
    var plan: Dictionary = check.get("plan",{})
    var paid_wage := int(check.get("r24_wage_cents",-1))
    var gear_speed := R24EarnedGear.paid_profession_factor(state,disciple,"alchemy","profession_work_speed",paid_wage)
    var gear_xp := R24EarnedGear.paid_profession_factor(state,disciple,"alchemy","profession_xp",paid_wage)
    var duration := maxi(1,int(ceil(float(plan.get("cycle_ticks",alchemy_registry.base_cycle_ticks(recipe_id))) * alchemy_factor / maxf(work_speed*gear_speed,0.25))))
    if v3_exact:
        duration = maxi(1,ceili(float(plan["cycle_ticks"])/clampf(work_speed*gear_speed,0.25,2.1)))
    var labor: Dictionary = check.get("labor_contract",{}).duplicate(true)
    # Preserve the authored productive cycle, not rounded occupancy.
    var xp_snapshot := maxf(profession_xp_gain,0.0)*gear_xp
    if paid_wage >= 0:
        # Same authored base cycle, before speed and tick rounding.
        var standard_seconds := float(plan["standard_work"]) if v3_exact else float(plan.get("cycle_ticks",alchemy_registry.base_cycle_ticks(recipe_id)))*60.0
        xp_snapshot *= WorkforceSystem.r24_workload_base_xp(standard_seconds)/WorkforceSystem.BASE_WORK_XP
    var output_id := StringName(plan.get("output_resource_id",""))
    if output_id == &"":
        output_id = alchemy_registry.output_resource_id(recipe_id)
    var job := {
        "job_id": "%s_job_%06d" % [str(hall.id), sequence],
        "recipe_id": str(recipe_id),
        "worker_id": str(disciple.id),
        "started_tick": state.tick,
        "finish_tick": state.tick + duration,
        "inputs": requirements.duplicate(true),
        "output_resource_id": str(output_id),
        "output_quantity": int(plan.get("output_quantity",alchemy_registry.output_quantity(recipe_id))),
        "profession_xp_gain": xp_snapshot,
        "economy_a_wage_eligible": state.sect.economy_a_enabled and DiscipleRealmProgressV2.owns_v2_progression(disciple),
        "r24_wage_cents": int(check.get("r24_wage_cents",-1)),
        "labor_contract":labor,
        "mentor_id":str(mentor_id),
        "r24_mentor_wage_cents":mentor_wage
    }
    if v3_exact:
        job["inputs"] = {}
        job["inputs_v3"] = plan["requirements_v3"].duplicate(true)
        job["v3_base_herbs"] = plan["v3_base_herbs"].duplicate(true)
        job["v3_special_ingredient"] = str(plan.get("v3_special_ingredient",""))
        job["unit_schema"] = 3
    if not labor.is_empty():
        var parsed := MedicineCatalogueV2.parse_item(output_id)
        if not parsed.is_empty():
            var minimum := int(parsed["quality"])
            var unlocked := minimum
            for grade in range(minimum+1,5):
                if hall.level >= int(V57_QUALITY_HALL_LEVEL[grade-1]) and profession_level >= int(V57_QUALITY_PROF_LEVEL[grade-1]):
                    unlocked = grade
            var ceiling := mini(4,unlocked+1)
            for grade in range(minimum+1,ceiling+1):
                var candidate := MedicineCatalogueV2.item_id(str(parsed["family"]),int(parsed["realm"]),grade)
                if candidate == &"" or not bool(MedicineCatalogueV2.definition(candidate).get("craftable",false)):
                    ceiling = grade-1
                    break
            job["quality_roll"] = {"schema":4 if v3_exact else 2,"minimum":minimum,"maximum":minimum if v3_exact else ceiling,
                "factor":profession_modifiers.production_quality_factor(state,disciple,PROF_ALCHEMY,profession_level,hall.level)}
    var jobs: Array = data.get("jobs", [])
    jobs.append(job)
    data["jobs"] = jobs
    data["job_sequence"] = sequence
    hall.production_state = data
    if mentor != null:
        mentor.current_action = &"HOLD"
    state.building_event_count += 1
    return {"ok": true, "completed": false, "started": true, "job": job.duplicate(true), "building_id": str(hall.id), "finish_tick": int(job["finish_tick"])}

func _alchemy_has_startable_worker(state: SimulationState, hall: BuildingState) -> bool:
    for worker_id in active_worker_ids(state, hall):
        if state.disciples.has(worker_id) and bool(alchemy_can_start(state, state.disciples[worker_id]).get("ok", false)):
            return true
    return false

func _process_alchemy_jobs(state: SimulationState, hall: BuildingState) -> void:
    var data := _ensure_alchemy_state(hall)
    var jobs: Array = data.get("jobs", [])
    if jobs.is_empty():
        return
    var remaining: Array = []
    var changed := false
    for raw_job in jobs:
        var job: Dictionary = raw_job
        var paid_job_id := str(job.get("job_id",""))
        if not paid_job_id.is_empty() and state.sect.economy_a_receipts.has("wage:"+paid_job_id):
            # Terminal receipt wins even if the old worker is now absent.
            changed = true
            continue
        var worker_id := StringName(job.get("worker_id",""))
        var worker: DiscipleState = state.disciples.get(worker_id)
        if int(job.get("r24_wage_cents",-1)) >= 0 and (worker == null or worker.hp <= 0.0 or worker.injury_level != 0 or worker.region_id != &"sect" or not worker.active_pve_encounter_id.is_empty()):
            job["finish_tick"] = int(job["finish_tick"])+1
            remaining.append(job)
            changed = true
            continue
        if not paid_job_id.is_empty() and state.sect.economy_a_receipts.has("wage:"+paid_job_id+":mentor"):
            # A lone mentor payment is not proof that output was delivered.
            remaining.append(job)
            continue
        var mentor_id := StringName(job.get("mentor_id",""))
        var mentor: DiscipleState = state.disciples.get(mentor_id) if mentor_id != &"" else null
        if mentor_id != &"" and (mentor == null or mentor.hp <= 0.0 or mentor.injury_level != 0 or mentor.region_id != &"sect" or not mentor.active_pve_encounter_id.is_empty()):
            job["finish_tick"] = int(job["finish_tick"])+1
            remaining.append(job)
            changed = true
            continue
        if state.tick < int(job.get("finish_tick", state.tick + 1)):
            remaining.append(job)
            continue
        var output_id := StringName(job.get("output_resource_id", ""))
        var output_quantity := maxi(int(job.get("output_quantity", 0)), 0)
        var labor: Dictionary = job.get("labor_contract",{})
        var quality := clampi(int(MedicineCatalogueV2.parse_item(output_id).get("quality",1)),1,4)
        var outputs: Dictionary = {str(output_id):output_quantity}
        var profile: Dictionary = job.get("quality_roll",{})
        if not profile.is_empty():
            var parsed := MedicineCatalogueV2.parse_item(output_id)
            var minimum := int(profile.get("minimum",0))
            var maximum := int(profile.get("maximum",0))
            if parsed.is_empty() or minimum != quality or labor.is_empty():
                remaining.append(job)
                continue
            var quality_schema := int(profile.get("schema",1))
            if quality_schema not in [1,2,3,4]:
                remaining.append(job)
                continue
            var mix: Array = []
            if quality_schema in [3,4]:
                var adapter = load(V3_DATA_SCRIPT)
                var authored: Dictionary = adapter.recipe_plan(StringName(job["recipe_id"]),minimum) if adapter != null else {}
                if int(job.get("unit_schema",0)) != 3 or authored.is_empty() or minimum != maximum or output_quantity != int(authored["output"]) or int(labor.get("seconds",0)) != int(authored["standard_work"]):
                    remaining.append(job)
                    continue
                if quality_schema == 3:
                    if not R24EarnedGear.persisted_values_match(job.get("inputs_v3",{}),adapter.merged_medicine_bom(authored)):
                        remaining.append(job)
                        continue
                    mix = adapter.medicine_mix(state.seed,paid_job_id,output_quantity,minimum,float(profile.get("factor",0.0)))
                else:
                    if not str(job.get("v3_special_ingredient","")).is_empty():
                        authored = adapter.special_medicine_row(authored,StringName(job["v3_special_ingredient"]))
                    var graded_profile: Dictionary = adapter.grade_profile(authored,job.get("inputs_v3",{}),job.get("v3_base_herbs",{}))
                    mix = adapter.graded_medicine_mix(state.seed,paid_job_id,output_quantity,minimum,float(profile.get("factor",0.0)),graded_profile)
            else:
                mix = alchemy_quality_mix(state.seed,paid_job_id,output_quantity,minimum,maximum,float(profile.get("factor",0.0)),quality_schema == 2)
            if mix.is_empty():
                remaining.append(job)
                continue
            outputs = {}
            quality = 0
            for index in range(4):
                if int(mix[index]) <= 0:
                    continue
                var graded_id := MedicineCatalogueV2.item_id(str(parsed["family"]),int(parsed["realm"]),index+1)
                outputs[str(graded_id)] = int(mix[index])
                quality = index+1
            labor = labor.duplicate(true)
            labor["quality_mix"] = mix
        if not bool(EconomySystem.new().labor_delivery_preview(state,worker,paid_job_id,labor,quality).get("ok",false)):
            remaining.append(job)
            continue
        if output_id == &"" or output_quantity <= 0 or not _deposit_resources(state,hall,outputs):
            remaining.append(job)
            continue
        if worker != null:
            var xp_gain := maxf(float(job.get("profession_xp_gain", 0.0)), 0.0)
            if xp_gain > 0.0:
                if bool(job.get("economy_a_wage_eligible",false)) and int(job.get("r24_wage_cents",-1)) >= 0:
                    xp_gain = R24EarnedGear.life_profession_xp(state,worker,"alchemy",xp_gain,int(job.get("started_tick",-1)),{},str(hall.id))
                worker.profession_xp[str(PROF_ALCHEMY)] = float(worker.profession_xp.get(str(PROF_ALCHEMY), 0.0)) + xp_gain
            worker.metrics["work_completions"] = int(worker.metrics.get("work_completions", 0)) + 1
            worker.metrics["alchemy_completions"] = int(worker.metrics.get("alchemy_completions", 0)) + 1
            state.sect.workforce_event_count += 1
            if state.sect.economy_a_enabled and bool(job.get("economy_a_wage_eligible", false)):
                var delivery := {"profession":"alchemy","site_id":str(hall.id),"outputs":outputs,"inputs":job.get("inputs",{}),
                    "elapsed_ticks":maxi(0,state.tick-int(job.get("started_tick",state.tick)))}
                if int(job.get("unit_schema",0)) == 3:
                    delivery["inputs_v3"] = job.get("inputs_v3",{}).duplicate(true)
                    delivery["unit_schema"] = 3
                    if job.has("v3_base_herbs"):
                        delivery["base_herbs_v3"] = job["v3_base_herbs"].duplicate(true)
                    if not str(job.get("v3_special_ingredient","")).is_empty():
                        delivery["special_ingredient"] = str(job["v3_special_ingredient"])
                EconomySystem.new().settle_production_income(state,worker,str(job.get("job_id","")),int(job.get("r24_wage_cents",-1)),delivery,labor,quality)
        if mentor != null and int(job.get("r24_mentor_wage_cents",-1)) >= 0:
            EconomySystem.new().settle_work_wage(state,mentor,str(job["job_id"])+":mentor",int(job["r24_mentor_wage_cents"]))
            var transmissions: Dictionary = data.get("mentor_transmissions",{})
            transmissions[str(job["job_id"])] = {"mentor_id":str(mentor_id),"learner_id":str(worker_id),"recipe_id":str(job["recipe_id"]),"tick":state.tick}
            data["mentor_transmissions"] = transmissions
            mentor.current_action = &"EVALUATE"
        changed = true
    if changed:
        data["jobs"] = remaining
        hall.production_state = data
        state.building_event_count += 1

# Explicit player action; all production still uses its canonical admission
# and outcome, not a new teaching EXP or resource generator.
func start_mentored_production(state: SimulationState, site_id: StringName, learner_id: StringName, mentor_id: StringName) -> Dictionary:
    var site: BuildingState = state.buildings.get(str(site_id))
    var learner: DiscipleState = state.disciples.get(learner_id)
    if site == null or learner == null or mentor_id == &"" or learner_id == mentor_id or not R24EarnedGear.worker_available_for_mentoring(state,learner):
        return {"ok":false,"reason":"mentor_pair_unavailable"}
    var profession := StringName(definition_for(site).get("profession_id",""))
    if profession not in [PROF_MINING,PROF_FORESTRY,PROF_HERBALISM,PROF_ALCHEMY] or building_for_profession(state,profession,learner) != site or site.status != STATUS_ACTIVE:
        return {"ok":false,"reason":"mentor_worksite_mismatch"}
    var workforce := WorkforceSystem.new()
    var level := workforce.profession_level_for_state(state,learner,profession)
    var speed := profession_modifiers.total_work_speed_factor(state,learner,level)
    var xp := workforce.expected_profession_xp_gain(state,learner,profession)
    match profession:
        PROF_MINING, PROF_FORESTRY: return _start_resource_timer(state,site,learner,speed,profession,xp,mentor_id)
        PROF_HERBALISM: return perform_spirit_field_step(state,learner,speed,profession_modifiers.total_profession_xp_factor(state,learner,profession),mentor_id)
        PROF_ALCHEMY: return perform_alchemy_step(state,learner,level,speed,xp,mentor_id)
    return {"ok":false,"reason":"mentor_profession_unavailable"}

func perform_mining_step(state: SimulationState, disciple: DiscipleState, work_speed: float, profession_xp_gain: float = 0.0) -> Dictionary:
    return perform_resource_job_step(state, disciple, work_speed, PROF_MINING, profession_xp_gain)

func perform_forestry_step(state: SimulationState, disciple: DiscipleState, work_speed: float, profession_xp_gain: float = 0.0) -> Dictionary:
    return perform_resource_job_step(state, disciple, work_speed, PROF_FORESTRY, profession_xp_gain)

# Generic carry-cycle producer used by Mine and Linh Lâm. Spirit Field remains
# plot/timer authority and intentionally does not use this envelope.
func perform_resource_job_step(state: SimulationState, disciple: DiscipleState, work_speed: float, profession_id: StringName, profession_xp_gain: float = 0.0) -> Dictionary:
    var producer := building_for_profession(state, profession_id, disciple)
    if producer == null or not can_disciple_work(state, producer, disciple):
        var slot_reason := "no_active_building_slot"
        if profession_id == PROF_MINING:
            slot_reason = "no_active_mine_slot"
        elif profession_id == PROF_FORESTRY:
            slot_reason = "no_active_linh_forest_slot"
        return {"ok": false, "completed": false, "reason": slot_reason}

    # Old TRAVEL/EXTRACT/HAUL cycles drain to canonical Warehouse without
    # resetting carried_units. Only *new* V2 jobs use the opt-in timer.
    if state.sect.economy_a_enabled and DiscipleRealmProgressV2.owns_v2_progression(disciple) and disciple.work_cycle_state.is_empty():
        return _start_resource_timer(state,producer,disciple,work_speed,profession_id,profession_xp_gain)
    if producer.building_type == TYPE_MINE and mine_selected_ore(producer) == R24_DEEP_ORE and disciple.work_cycle_state.is_empty():
        return {"ok":false,"completed":false,"reason":"deep_vein_requires_funded_v2_timer"}
    var definition := definition_for(producer)
    if str(definition.get("job_model", "")) != "carry_cycle":
        return {"ok": false, "completed": false, "reason": "unsupported_job_model"}

    var phases = definition.get("cycle_phases", [])
    if not (phases is Array) or phases.size() < 3:
        return {"ok": false, "completed": false, "reason": "invalid_job_definition"}
    var start_phase := StringName(phases[0])
    var work_phase := StringName(definition.get("cycle_work_phase", ""))
    var resource_id := mine_selected_ore(producer) if producer.building_type == TYPE_MINE else forest_selected_material(producer)
    if work_phase == &"" or resource_id == &"":
        return {"ok": false, "completed": false, "reason": "invalid_job_definition"}

    var cycle := disciple.work_cycle_state.duplicate(true)
    var cycle_profession := StringName(cycle.get("profession_id", cycle.get("profession", "")))
    if cycle_profession != profession_id or str(cycle.get("building_id", "")) != str(producer.id):
        cycle = {
            "profession": str(profession_id),
            "profession_id": str(profession_id),
            "building_id": str(producer.id),
            "resource_id": str(resource_id),
            "phase": str(start_phase),
            "progress": 0.0,
            "carried_units": 0
        }
    else:
        # Preserve the ore being carried when the next-cycle selection changes.
        # A legacy cycle without resource_id still defaults to canonical ore.
        resource_id = StringName(cycle.get("resource_id", str(resource_id)))
        cycle["profession"] = str(profession_id)
        cycle["profession_id"] = str(profession_id)
        cycle["resource_id"] = str(resource_id)

    var phase := StringName(cycle.get("phase", str(start_phase)))
    var progress := maxf(float(cycle.get("progress", 0.0)), 0.0)
    var result := {
        "ok": true,
        "completed": false,
        "phase": str(phase),
        "profession_id": str(profession_id),
        "building_id": str(producer.id),
        "resource_id": str(resource_id),
        "stamina_cost": 1.0
    }

    if phase == &"travel_out":
        progress += _movement_speed(state, disciple)
        if progress + 0.000001 >= float(definition.get("work_distance", 8.0)):
            phase = work_phase
            progress = 0.0
    elif phase == work_phase:
        progress += maxf(work_speed, 0.25)
        result["stamina_cost"] = 3.0
        if progress + 0.000001 >= _resource_job_duration(producer):
            phase = &"haul_back"
            progress = 0.0
            cycle["carried_units"] = mine_ore_batch_units(producer, resource_id) if producer.building_type == TYPE_MINE else forest_material_batch_units(producer,resource_id)
    elif phase == &"haul_back":
        progress += _movement_speed(state, disciple) * _haul_speed_multiplier(disciple)
        if progress + 0.000001 >= float(definition.get("haul_distance", 6.0)):
            var produced := maxi(int(cycle.get("carried_units", 0)), 1)
            _deposit_resource(state, producer, str(resource_id), produced)
            phase = &"complete"
            progress = 0.0
            cycle["carried_units"] = 0
            result["completed"] = true
            result["produced"] = produced
            result["deposited_to"] = "sect_main_warehouse"
    else:
        phase = start_phase
        progress = 0.0
        cycle["carried_units"] = 0

    result["next_phase"] = str(phase)
    result["progress"] = progress
    if bool(result.get("completed", false)):
        disciple.work_cycle_state.clear()
    else:
        cycle["phase"] = str(phase)
        cycle["progress"] = progress
        disciple.work_cycle_state = cycle
    return result

# R9 prospective per-field mode, stored in the canonical production state.
const R9_GROWTH_TICKS := {"thanh_linh_thao":10,"linh_coc":8,"tu_van_thao":22,"huyet_linh_sam":36,"kim_cot_thao":48,"tien_tuy_lien":60}
const R9_ACTIVE_SECONDS := {"thanh_linh_thao":12,"linh_coc":12,"tu_van_thao":14,"huyet_linh_sam":24,"kim_cot_thao":30,"tien_tuy_lien":72}

func set_r9_field_lifecycle(state: SimulationState, field_id: StringName, enabled: bool) -> bool:
    var field: BuildingState = state.buildings.get(str(field_id))
    if field == null or field.building_type != TYPE_SPIRIT_FIELD or not EconomySystem.new().r24_funded_jobs_enabled(state) or sx_v55_bulk_enabled(state):
        return false
    var data := _ensure_spirit_field_state(state,field)
    data["r9_lifecycle"] = enabled
    field.production_state = data
    state.building_event_count += 1
    return true

func _r9_field_enabled(state: SimulationState, data: Dictionary, worker: DiscipleState) -> bool:
    var economy := EconomySystem.new()
    return economy.r12_field_default(state,data) and worker != null and DiscipleRealmProgressV2.owns_v2_progression(worker) and economy.r24_funded_jobs_enabled(state) and not sx_v55_bulk_enabled(state)

func _r9_seed_count(data: Dictionary, crop_id: String) -> int:
    return maxi(0,int(data.get("r9_seeds",{}).get(crop_id,0)))

func _r9_seed_change(data: Dictionary, crop_id: String, delta: int) -> void:
    var seeds: Dictionary = data.get("r9_seeds",{}).duplicate(true)
    seeds[crop_id] = clampi(_r9_seed_count(data,crop_id)+delta,0,WarehouseSystem.MAX_SAFE_STACK)
    data["r9_seeds"] = seeds

func _r9_ready_plot(data: Dictionary) -> int:
    var plots: Array = data.get("plots",[])
    for i in range(plots.size()):
        if str(plots[i].get("r9_phase","")) == "ready":
            return i
    return -1

func _r9_worker_ready(state: SimulationState, field: BuildingState, worker: DiscipleState) -> bool:
    return worker != null and can_disciple_work(state,field,worker) and DiscipleRealmProgressV2.owns_v2_progression(worker) and worker.hp > 0.0 and worker.injury_level == 0 and worker.work_cycle_state.is_empty() and active_resource_timer_for_worker(state,worker.id).is_empty() and not disciple_has_active_timed_recipe(state,worker.id) and not disciple_has_active_spirit_plot(state,worker.id) and not DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,worker) and not PveInjuryTreatmentV1.treatment_in_progress(state,worker)

func _r9_start_harvest(state: SimulationState, field: BuildingState, data: Dictionary, index: int, worker: DiscipleState, learning_factor: float) -> Dictionary:
    if not _r9_worker_ready(state,field,worker):
        return {"ok":false,"reason":"harvest_worker_unavailable"}
    var plots: Array = data["plots"]
    var plot: Dictionary = plots[index].duplicate(true)
    plot["r9_phase"] = "harvest"
    plot["assigned_worker_id"] = str(worker.id)
    plot["finish_tick"] = state.tick+1
    var active_seconds := float(plot.get("v3_harvest_seconds",float(R9_ACTIVE_SECONDS.get(str(plot["crop_id"]),12))*0.5))
    if bool(plot.get("earned_labor_crop",false)):
        # A previously admitted phased plot survives a later policy switch.
        plot["labor_contract"] = {"version":2,"worker_id":str(worker.id),"profession":"herbalism",
            "seconds":maxi(1,int(active_seconds)),"tax_pct":clampi(int(state.sect.economy_a_policy.get("labor_tax_pct",EconomySystem.LABOR_TAX_PCT)),0,100),"premium":true,
            "worker_realm":clampi(int(worker.v2_realm_progress.get("cultivation",{}).get("realm",1)),1,30)}
    plot["profession_xp_gain"] = WorkforceSystem.r24_workload_base_xp(active_seconds)*maxf(0.0,learning_factor)*spirit_field_xp_factor(field)*R24EarnedGear.paid_profession_factor(state,worker,"herbalism","profession_xp",int(plot["r24_wage_cents"]))
    plots[index] = plot
    data["plots"] = plots
    field.production_state = data
    state.building_event_count += 1
    return {"ok":true,"started":true,"completed":false,"work_kind":"r9_harvest","plot_id":str(plot["plot_id"]),"finish_tick":state.tick+1}

# One real crop becomes one seed after two ticks of paid nursery work.
# No independent Warehouse ID or free seed migration.
func start_r9_seed_propagation(state: SimulationState, field_id: StringName, worker_id: StringName, crop_id: StringName) -> Dictionary:
    var field: BuildingState = state.buildings.get(str(field_id))
    var worker: DiscipleState = state.disciples.get(worker_id)
    if field == null or field.building_type != TYPE_SPIRIT_FIELD or not crop_registry.eligible_crop_ids(field.level).has(crop_id):
        return {"ok":false,"reason":"nursery_or_crop_unavailable"}
    var data := _ensure_spirit_field_state(state,field)
    if not _r9_field_enabled(state,data,worker) or not _r9_worker_ready(state,field,worker):
        return {"ok":false,"reason":"nursery_worker_unavailable"}
    var plots: Array = data["plots"]
    var index := _first_empty_plot_index(plots)
    var economy := EconomySystem.new()
    var v3_plan := _v3_material(state,crop_id)
    if not v3_plan.is_empty() and not _v3_producer_ready(state,field,worker,PROF_HERBALISM,v3_plan):
        return {"ok":false,"reason":"v3_nursery_worker_gate"}
    var nursery_seconds := 60 if not v3_plan.is_empty() else 120
    var nursery_minutes := 6.0 if not v3_plan.is_empty() else 2.0
    var wage := economy.r24_service_wage_cents(state,worker,PROF_HERBALISM,crop_registry.cost(crop_id)*100)
    var labor := economy.labor_snapshot(state,worker,PROF_HERBALISM,nursery_seconds) if wage >= 0 else {}
    if not v3_plan.is_empty() and labor.is_empty():
        return {"ok":false,"reason":"v3_nursery_labor_unavailable"}
    if not labor.is_empty():
        wage = 0
    if index < 0 or wage < 0 or not economy.r24_can_admit(state,wage) or _r9_seed_count(data,str(crop_id)) >= WarehouseSystem.MAX_SAFE_STACK:
        return {"ok":false,"reason":"nursery_unfunded_or_full"}
    var sequence := int(data.get("plant_sequence",0))+1
    var id := "%s_plot_%06d" % [str(field.id),sequence]
    if state.sect.economy_a_receipts.has("wage:"+id) or not warehouse.consume(state,crop_registry.output_resource_id(crop_id),1):
        return {"ok":false,"reason":"nursery_input_unavailable"}
    var workforce := WorkforceSystem.new()
    var xp := workforce.expected_profession_xp_gain(state,worker,PROF_HERBALISM,WorkforceSystem.r24_workload_base_xp(float(nursery_seconds)))*R24EarnedGear.paid_profession_factor(state,worker,"herbalism","profession_xp",wage)
    var duration := maxi(1,ceili(nursery_minutes/R24EarnedGear.paid_profession_factor(state,worker,"herbalism","profession_work_speed",wage)))
    if not v3_plan.is_empty():
        var adapter = load(V3_DATA_SCRIPT)
        if adapter != null:
            duration = adapter.field_duration(int(nursery_minutes),nursery_seconds,workforce.profession_level_for_state(state,worker,PROF_HERBALISM),worker.v3_herbalism_tool)
    plots[index] = {"plot_id":str(plots[index]["plot_id"]),"crop_id":str(crop_id),"status":str(PLOT_GROWING),
        "started_tick":state.tick,"finish_tick":state.tick+duration,"assigned_worker_id":str(worker.id),"paid_spirit_stones":0,
        "routine_yield":1,"rare_factor":1.0,"economy_a_wage_job_id":id,"r24_wage_cents":wage,"r9_phase":"propagate","profession_xp_gain":xp,
        "labor_contract":labor}
    if not v3_plan.is_empty():
        plots[index]["v3_nursery_schema"] = 3
    data["plots"] = plots
    data["plant_sequence"] = sequence
    field.production_state = data
    state.building_event_count += 1
    return {"ok":true,"started":true,"job_id":id,"finish_tick":state.tick+duration}

# V3 regional intake is anchored to the actual primary Field and stored on
# the existing Main Hall. All Field instances share this source.
func v3_field_qi(state: SimulationState) -> Dictionary:
    if not _v3_active(state):
        return {}
    var adapter = load(V3_DATA_SCRIPT)
    return adapter.field_qi_snapshot(state,primary_building(state,TYPE_MAIN_HALL),primary_building(state,TYPE_SPIRIT_FIELD)) if adapter != null else {}

func _v3_write_field_qi(state: SimulationState, source: Dictionary) -> void:
    var hall := primary_building(state,TYPE_MAIN_HALL)
    var intake := primary_building(state,TYPE_SPIRIT_FIELD)
    if not hall.production_state.has("v3_field_qi_source"):
        state.sect.economy_a_receipts["v3-qi:intake:"+str(intake.id)] = {"kind":"v3_field_intake","site_id":str(intake.id),"hall_id":str(hall.id),"flow":8000,"tick":state.tick}
        state.sect.economy_a_event_count += 1
    hall.production_state["v3_field_qi_source"] = source.duplicate(true)
    state.building_event_count += 1

func set_v3_field_technique(state: SimulationState, field_id: StringName, plot_id: StringName, technique: String) -> bool:
    var field: BuildingState = state.buildings.get(str(field_id))
    var adapter = load(V3_DATA_SCRIPT)
    if not _v3_active(state) or field == null or field.building_type != TYPE_SPIRIT_FIELD or adapter == null or not adapter.FIELD_TECHNIQUES.has(technique):
        return false
    var data := _ensure_spirit_field_state(state,field)
    var found := false
    for plot in data["plots"]:
        if str(plot["plot_id"]) == str(plot_id):
            found = true
            break
    if not found:
        return false
    var entries: Dictionary = data.get("v3_plot_environment",{}).duplicate(true)
    var row: Dictionary = entries.get(str(plot_id),{}).duplicate(true)
    row["technique"] = technique
    entries[str(plot_id)] = row
    data["v3_plot_environment"] = entries
    field.production_state = data
    state.building_event_count += 1
    return true

# Soil and intake branch jobs occupy the existing plot and assigned worker.
# Paid work is settled only on completion in _process_spirit_field_plots.
func start_v3_field_project(state: SimulationState, field_id: StringName, plot_id: StringName, worker_id: StringName, crop_id: StringName, element: String, branch: bool = false) -> Dictionary:
    var field: BuildingState = state.buildings.get(str(field_id))
    var worker: DiscipleState = state.disciples.get(worker_id)
    var adapter = load(V3_DATA_SCRIPT)
    if not _v3_active(state) or adapter == null or field == null or field.building_type != TYPE_SPIRIT_FIELD or not _r9_worker_ready(state,field,worker) or not EconomySystem.new().live_labor_enabled(state,worker):
        return {"ok":false,"reason":"field_project_worker_unavailable"}
    var data := _ensure_spirit_field_state(state,field)
    var plots: Array = data["plots"]
    var index := -1
    for i in range(plots.size()):
        if str(plots[i]["plot_id"]) == str(plot_id) and str(plots[i]["status"]) == str(PLOT_EMPTY):
            index = i
            break
    if index < 0:
        return {"ok":false,"reason":"field_project_requires_empty_plot"}
    var current: Dictionary = data.get("v3_plot_environment",{}).get(str(plot_id),{})
    var reattune := not branch and int(current.get("soil",0)) > 0 and str(current.get("element","")) != element
    var target := int(current.get("soil",0))+(0 if reattune else 1)
    var source := v3_field_qi(state)
    if branch:
        if field != primary_building(state,TYPE_SPIRIT_FIELD) or source.is_empty():
            return {"ok":false,"reason":"field_branch_requires_actual_intake"}
        for plot in plots:
            if str(plot.get("r9_phase","")) == "v3_project" and bool(plot.get("v3_project",{}).get("branch",false)):
                return {"ok":false,"reason":"field_branch_already_reserved"}
        target = int(source["branches"])+1
    var plan: Dictionary = adapter.field_branch_plan(target) if branch else adapter.field_soil_plan(crop_id,target,element,reattune)
    var hall := primary_building(state,TYPE_MAIN_HALL)
    var level := WorkforceSystem.new().profession_level_for_state(state,worker,PROF_HERBALISM)
    if plan.is_empty() or field.level < int(plan["facility"]) or (branch and (hall == null or hall.level < int(plan["facility"]))) or level < int(plan["profession"]) or int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(plan["prep"]):
        return {"ok":false,"reason":"field_project_gate","plan":plan}
    if not branch and not crop_registry.eligible_crop_ids(field.level).has(crop_id):
        return {"ok":false,"reason":"field_project_crop_source_gate"}
    var economy := EconomySystem.new()
    var labor := economy.labor_snapshot(state,worker,PROF_HERBALISM,int(plan["work"]))
    var sequence := int(data.get("plant_sequence",0))+1
    var id := "%s_plot_%06d"%[str(field.id),sequence]
    var receipt_id := "v3-field-project:"+id
    if labor.is_empty() or not economy.r24_can_admit(state,0,int(plan["cost"])) or state.sect.economy_a_receipts.has(receipt_id) or state.sect.economy_a_receipts.has("wage:"+id):
        return {"ok":false,"reason":"field_project_cash_or_labor"}
    if not warehouse.consume_v3_requirements(state,plan["inputs_v3"]):
        return {"ok":false,"reason":"field_project_missing_inputs","plan":plan}
    state.sect.spirit_stones -= int(plan["cost"])
    var snapshot := {"branch":branch,"reattune":reattune,"target":target,"element":element,"crop":str(crop_id),"inputs_v3":plan["inputs_v3"],"cost":int(plan["cost"]),"work":int(plan["work"]),"minutes":int(plan["minutes"]),"receipt_id":receipt_id}
    state.sect.economy_a_receipts[receipt_id] = {"kind":"v3_field_project_admitted","site_id":str(field.id),"plot_id":str(plot_id),"job_id":id,"plan":snapshot.duplicate(true),"tick":state.tick}
    state.sect.economy_a_event_count += 1
    var duration: int = adapter.field_duration(int(plan["minutes"]),int(plan["work"]),level,worker.v3_herbalism_tool)
    plots[index] = {"plot_id":str(plot_id),"crop_id":str(crop_id) if not branch else "thanh_linh_thao","status":str(PLOT_GROWING),"started_tick":state.tick,"finish_tick":state.tick+duration,"assigned_worker_id":str(worker_id),"paid_spirit_stones":int(plan["cost"]),"routine_yield":1,"r24_wage_cents":0,"economy_a_wage_job_id":id,"r9_phase":"v3_project","labor_contract":labor,"v3_project":snapshot}
    data["plots"] = plots
    data["plant_sequence"] = sequence
    field.production_state = data
    state.building_event_count += 1
    return {"ok":true,"job_id":id,"finish_tick":state.tick+duration,"plan":plan}

func _v3_complete_field_project(state: SimulationState, field: BuildingState, data: Dictionary, plot: Dictionary, worker: DiscipleState) -> bool:
    var adapter = load(V3_DATA_SCRIPT)
    if adapter == null:
        return false
    var snapshot: Dictionary = plot.get("v3_project",{})
    var branch := bool(snapshot.get("branch",false))
    var target := int(snapshot.get("target",0))
    var plan: Dictionary = adapter.field_branch_plan(target) if branch else adapter.field_soil_plan(StringName(snapshot.get("crop","")),target,str(snapshot.get("element","")),bool(snapshot.get("reattune",false)))
    var id := str(plot.get("economy_a_wage_job_id",""))
    var receipt: Dictionary = state.sect.economy_a_receipts.get(str(snapshot.get("receipt_id","")),{})
    if plan.is_empty() or str(receipt.get("job_id","")) != id or str(receipt.get("site_id","")) != str(field.id) or str(receipt.get("plot_id","")) != str(plot["plot_id"]) or not R24EarnedGear.persisted_values_match(receipt.get("plan",{}),snapshot) or not R24EarnedGear.persisted_values_match(snapshot.get("inputs_v3",{}),plan["inputs_v3"]) or int(snapshot.get("cost",-1)) != int(plan["cost"]) or int(plot.get("labor_contract",{}).get("seconds",0)) != int(plan["work"]):
        return false
    if state.sect.economy_a_receipts.has("wage:"+id):
        return true
    var entries: Dictionary = data.get("v3_plot_environment",{}).duplicate(true)
    var row: Dictionary = entries.get(str(plot["plot_id"]),{}).duplicate(true)
    var source := v3_field_qi(state) if branch else {}
    if branch:
        if source.is_empty() or field != primary_building(state,TYPE_SPIRIT_FIELD) or int(source["branches"])+1 != target:
            return false
    elif bool(snapshot.get("reattune",false)):
        if int(row.get("soil",0)) != target or str(row.get("element","")) == str(snapshot["element"]):
            return false
    elif int(row.get("soil",0))+1 != target:
        return false
    var economy := EconomySystem.new()
    if not bool(economy.labor_delivery_preview(state,worker,id,plot["labor_contract"],1).get("ok",false)):
        return false
    var delivery := {"profession":"herbalism","site_id":str(field.id),"inputs_v3":plan["inputs_v3"],"unit_schema":3,"project":"qi_branch" if branch else ("soil_reattune" if bool(snapshot.get("reattune",false)) else "soil"),"target":target,"cost_lt":int(plan["cost"]),"elapsed_ticks":state.tick-int(plot["started_tick"])}
    if not bool(economy.settle_production_income(state,worker,id,0,delivery,plot["labor_contract"]).get("ok",false)):
        return false
    if branch:
        source["branches"] = target
        source["flow"] = 8000+4000*target
        source["capacity"] = int(source["flow"])*4
        # Expansion increases actual capacity, not immediately stored Qi.
        _v3_write_field_qi(state,source)
    else:
        row["soil"] = target
        row["element"] = str(snapshot["element"])
        entries[str(plot["plot_id"])] = row
        data["v3_plot_environment"] = entries
    var xp := WorkforceSystem.new().expected_profession_xp_gain(state,worker,PROF_HERBALISM,WorkforceSystem.r24_workload_base_xp(float(plan["work"])))
    worker.profession_xp["herbalism"] = float(worker.profession_xp.get("herbalism",0.0))+R24EarnedGear.life_profession_xp(state,worker,"herbalism",xp,int(plot["started_tick"]),{},str(field.id))
    state.sect.workforce_event_count += 1
    return true

func set_v3_seed_reserve(state: SimulationState, field_id: StringName, crop: StringName, reserve: int) -> bool:
    var field: BuildingState = state.buildings.get(str(field_id))
    if not _v3_active(state) or field == null or field.building_type != TYPE_SPIRIT_FIELD or not crop_registry.has(crop) or reserve < 0 or reserve > WarehouseSystem.MAX_SAFE_STACK:
        return false
    var data := _ensure_spirit_field_state(state,field)
    var reserves: Dictionary = data.get("v3_seed_reserves",{}).duplicate(true)
    reserves[str(crop)] = reserve
    data["v3_seed_reserves"] = reserves
    field.production_state = data
    state.building_event_count += 1
    return true

func transfer_v3_field_seed(state: SimulationState, origin: StringName, destination: StringName, crop: StringName, count: int, request_id: String) -> Dictionary:
    var from_field: BuildingState = state.buildings.get(str(origin))
    var to_field: BuildingState = state.buildings.get(str(destination))
    if not _v3_active(state) or origin == destination or from_field == null or to_field == null or from_field.building_type != TYPE_SPIRIT_FIELD or to_field.building_type != TYPE_SPIRIT_FIELD or not crop_registry.has(crop) or count <= 0 or request_id.is_empty():
        return {"ok":false,"reason":"seed_transfer_invalid"}
    var id := "v3-seed-transfer:"+request_id
    if state.sect.economy_a_receipts.has(id):
        var prior: Dictionary = state.sect.economy_a_receipts[id]
        return {"ok":str(prior.get("origin","")) == str(origin) and str(prior.get("destination","")) == str(destination) and str(prior.get("crop","")) == str(crop) and int(prior.get("count",0)) == count,"already_settled":true}
    var a := _ensure_spirit_field_state(state,from_field)
    var b := _ensure_spirit_field_state(state,to_field)
    var reserve := maxi(0,int(a.get("v3_seed_reserves",{}).get(str(crop),0)))
    if _r9_seed_count(a,str(crop))-reserve < count or count > WarehouseSystem.MAX_SAFE_STACK-_r9_seed_count(b,str(crop)):
        return {"ok":false,"reason":"seed_transfer_stock_or_reserve"}
    _r9_seed_change(a,str(crop),-count)
    _r9_seed_change(b,str(crop),count)
    from_field.production_state = a
    to_field.production_state = b
    state.sect.economy_a_receipts[id] = {"kind":"v3_seed_transfer","origin":str(origin),"destination":str(destination),"crop":str(crop),"count":count,"tick":state.tick}
    state.sect.economy_a_event_count += 1
    state.building_event_count += 1
    return {"ok":true}

# Noncombat tool is transferred, not cloned. The old tool returns to the
# same Warehouse; equipment changes never modify combat slots.
func equip_v3_field_tool(state: SimulationState, worker_id: StringName, grade: int) -> Dictionary:
    var worker: DiscipleState = state.disciples.get(worker_id)
    if not _v3_active(state) or worker == null or worker.hp <= 0.0 or grade < 0 or grade > 3 or disciple_has_active_spirit_plot(state,worker_id):
        return {"ok":false,"reason":"field_tool_worker_or_grade"}
    var old := worker.v3_herbalism_tool
    if old == grade:
        return {"ok":true,"unchanged":true}
    if old < 0 or old > 3:
        return {"ok":false,"reason":"field_tool_invalid_old"}
    var incoming := StringName("tool:herbalism:r%d"%grade)
    var outgoing := StringName("tool:herbalism:r%d"%old)
    if grade > 0 and not warehouse.can_consume_v3_requirements(state,{str(incoming):1}):
        return {"ok":false,"reason":"field_tool_not_owned"}
    if old > 0 and not bool(warehouse._v3_changes(state,{str(outgoing):1},false).get("ok",false)):
        return {"ok":false,"reason":"field_tool_return_capacity"}
    if grade > 0 and not warehouse.consume_v3_requirements(state,{str(incoming):1}):
        return {"ok":false,"reason":"field_tool_commit_failed"}
    if old > 0:
        warehouse.add_v3_requirements(state,{str(outgoing):1})
    worker.v3_herbalism_tool = grade
    state.sect.workforce_event_count += 1
    return {"ok":true,"grade":grade}

func _v3_special_ready(state: SimulationState, field: BuildingState, worker: DiscipleState, plan: Dictionary) -> bool:
    if plan.is_empty() or not _r9_worker_ready(state,field,worker) or not EconomySystem.new().live_labor_enabled(state,worker):
        return false
    return field.level >= int(plan["facility"]) and WorkforceSystem.new().profession_level_for_state(state,worker,PROF_HERBALISM) >= int(plan["profession"]) and int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0)) >= int(plan["prep"])

# Each passive segment is charged from the existing shared intake before
# its growth starts. A 120-minute crop cannot draw 180 Qi from a 32 Qi buffer.
func _v3_special_segment(state: SimulationState, plan: Dictionary, remaining: int) -> Dictionary:
    var source := v3_field_qi(state)
    var minutes := mini(4,remaining)
    var required := ceili(float(minutes)*(1.0+0.25*float(int(plan["realm"])-1)))*1000
    if minutes <= 0 or source.is_empty() or int(source["stored"]) < required:
        return {}
    source["stored"] = int(source["stored"])-required
    return {"source":source,"minutes":minutes,"qi":required,"remaining":remaining-minutes}

func _v3_special_work_plan(plan: Dictionary, action: String) -> Dictionary:
    match action:
        "survey":
            if str(plan["type"]) != "perennial":
                return {}
            return {"inputs_v3":{str(plan["base"]):100},"cost":int(plan["care"]),"work":int(plan["plant_work"]),"minutes":ceili(float(plan["plant_work"])/10.0)}
        "nursery":
            return {"inputs_v3":{str(plan["id"]):100},"cost":0,"work":60,"minutes":6}
        "plant":
            return {"inputs_v3":{},"cost":int(plan["care"]),"work":int(plan["plant_work"]),"minutes":maxi(1,ceili(float(plan["plant_work"])/60.0))}
        "harvest":
            return {"inputs_v3":{},"cost":int(plan["harvest_cost"]),"work":int(plan["harvest_work"]),"minutes":maxi(1,ceili(float(plan["harvest_work"])/60.0))}
        "rejuvenate":
            if str(plan["type"]) != "perennial" or int(plan["cap"]) <= 1:
                return {}
            return {"inputs_v3":{str(plan["id"]):100},"cost":int(plan["care"]),"work":int(plan.get("rejuvenate_work",60)),"minutes":int(plan.get("rejuvenate_minutes",6))}
    return {}

func start_v3_special_field_action(state: SimulationState, field_id: StringName, plot_id: StringName, worker_id: StringName, species: StringName, action: String) -> Dictionary:
    var field: BuildingState = state.buildings.get(str(field_id))
    var worker: DiscipleState = state.disciples.get(worker_id)
    var adapter = load(V3_DATA_SCRIPT)
    if not _v3_active(state) or adapter == null or field == null or field.building_type != TYPE_SPIRIT_FIELD:
        return {"ok":false,"reason":"special_field_unavailable"}
    var plan: Dictionary = adapter.special_field_plan(species)
    var data := _ensure_spirit_field_state(state,field)
    var plots: Array = data["plots"]
    var index := -1
    for i in range(plots.size()):
        if str(plots[i]["plot_id"]) == str(plot_id):
            index = i
            break
    if index < 0 or plan.is_empty():
        return {"ok":false,"reason":"special_plot_or_species_missing"}
    var old: Dictionary = plots[index]
    var phase := str(old.get("r9_phase",""))
    if action == "clear":
        if phase != "v3_special_spent" or str(old.get("crop_id","")) != str(species):
            return {"ok":false,"reason":"special_clear_requires_spent"}
        plots[index] = _empty_plot(str(plot_id))
        data["plots"] = plots
        field.production_state = data
        state.building_event_count += 1
        return {"ok":true}
    if not _v3_special_ready(state,field,worker,plan):
        return {"ok":false,"reason":"special_crop_gate_or_worker","plan":plan}
    if action in ["survey","nursery","plant"]:
        if str(old["status"]) != str(PLOT_EMPTY):
            return {"ok":false,"reason":"special_empty_plot_required"}
    elif action == "harvest":
        if phase != "v3_special_ready" or str(old.get("crop_id","")) != str(species):
            return {"ok":false,"reason":"special_not_mature"}
    elif action == "rejuvenate":
        if phase != "v3_special_spent" or str(old.get("crop_id","")) != str(species):
            return {"ok":false,"reason":"special_not_spent"}
    else:
        return {"ok":false,"reason":"special_unknown_action"}
    var work := _v3_special_work_plan(plan,action)
    if work.is_empty():
        return {"ok":false,"reason":"special_action_not_available"}
    var survey_key := "v3-special-survey:"+str(species)
    if action == "survey" and state.sect.economy_a_receipts.has(survey_key):
        return {"ok":false,"reason":"special_first_survey_already_paid"}
    var reserve := maxi(0,int(data.get("v3_seed_reserves",{}).get(str(species),0)))
    if action == "plant" and _r9_seed_count(data,str(species)) <= reserve:
        return {"ok":false,"reason":"special_real_seed_required"}
    if action in ["survey","nursery"] and _r9_seed_count(data,str(species)) >= WarehouseSystem.MAX_SAFE_STACK:
        return {"ok":false,"reason":"special_seed_stock_full"}
    var segment := _v3_special_segment(state,plan,int(plan["maturity"])) if action in ["plant","rejuvenate"] else {}
    if action in ["plant","rejuvenate"] and segment.is_empty():
        return {"ok":false,"reason":"special_qi_unavailable"}
    var economy := EconomySystem.new()
    var labor := economy.labor_snapshot(state,worker,PROF_HERBALISM,int(work["work"]))
    var sequence := int(data.get("plant_sequence",0))+1
    var id := "%s_plot_%06d"%[str(field.id),sequence]
    var receipt_id := "v3-special:"+id
    if labor.is_empty() or not economy.r24_can_admit(state,0,int(work["cost"])) or state.sect.economy_a_receipts.has(receipt_id) or state.sect.economy_a_receipts.has("wage:"+id):
        return {"ok":false,"reason":"special_cash_labor_or_replay"}
    var exact: Dictionary = work["inputs_v3"]
    if not exact.is_empty() and not warehouse.consume_v3_requirements(state,exact):
        return {"ok":false,"reason":"special_missing_real_inputs","requirements_v3":exact}
    state.sect.spirit_stones -= int(work["cost"])
    if action == "plant":
        _r9_seed_change(data,str(species),-1)
    if not segment.is_empty():
        _v3_write_field_qi(state,segment["source"])
    var profession := WorkforceSystem.new().profession_level_for_state(state,worker,PROF_HERBALISM)
    var soil: Dictionary = data.get("v3_plot_environment",{}).get(str(plot_id),{})
    var soil_grade := clampi(int(soil.get("soil",0)),0,3)
    var soil_match := crop_registry.affinity_elements(StringName(plan["base"])).has(str(soil.get("element","")))
    var score: float = adapter.crop_score(profession,field.level,float([0.0,0.35,0.7,1.0][soil_grade]) if soil_match else 0.0,float([0.0,0.35,0.7,1.0][clampi(worker.v3_herbalism_tool,0,3)]),0.0)
    var snapshot := {"action":action,"species":str(species),"plan_version":int(plan["plan_version"]),"inputs_v3":exact.duplicate(true),"cost":int(work["cost"]),"work":int(work["work"]),"count":int(old.get("v3_special",{}).get("count",0)) if action == "harvest" else 0,"grade_score":score,"receipt_id":receipt_id,"first_segment":int(segment.get("minutes",0)),"remaining":int(segment.get("remaining",0)),"qi":int(segment.get("qi",0))}
    state.sect.economy_a_receipts[receipt_id] = {"kind":"v3_special_admitted","site_id":str(field.id),"plot_id":str(plot_id),"job_id":id,"snapshot":snapshot.duplicate(true),"tick":state.tick}
    if action == "survey":
        state.sect.economy_a_receipts[survey_key] = {"kind":"v3_special_survey","species":str(species),"job_id":id,"site_id":str(field.id),"tick":state.tick}
    state.sect.economy_a_event_count += 1
    var duration: int = adapter.field_duration(int(work["minutes"]),int(work["work"]),profession,worker.v3_herbalism_tool)
    plots[index] = {"plot_id":str(plot_id),"crop_id":str(species),"status":str(PLOT_GROWING),"r9_phase":"v3_special_work","assigned_worker_id":str(worker_id),"started_tick":state.tick,"finish_tick":state.tick+duration,"paid_spirit_stones":int(work["cost"]),"routine_yield":1,"r24_wage_cents":0,"economy_a_wage_job_id":id,"labor_contract":labor,"v3_special":snapshot}
    data["plots"] = plots
    data["plant_sequence"] = sequence
    field.production_state = data
    state.building_event_count += 1
    return {"ok":true,"job_id":id,"finish_tick":state.tick+duration,"action":action}

# Return a transition, not a second scheduler. The caller owns the canonical
# plot array. Every paid action uses the existing labor receipt and Warehouse.
func _v3_process_special_plot(state: SimulationState, field: BuildingState, data: Dictionary, plot: Dictionary) -> Dictionary:
    var adapter = load(V3_DATA_SCRIPT)
    var species := StringName(plot.get("crop_id",""))
    var phase := str(plot.get("r9_phase",""))
    var snapshot: Dictionary = plot.get("v3_special",{})
    # Passive maturity/interval/cap remain identical in v1 and v2.
    var plan: Dictionary = adapter.special_field_plan(species,int(snapshot.get("plan_version",1))) if adapter != null else {}
    if plan.is_empty():
        return {}
    if phase == "v3_special_grow":
        var remaining := int(snapshot.get("remaining",-1))
        if remaining < 0:
            return {}
        if remaining == 0:
            plot["r9_phase"] = "v3_special_ready"
            return {"plot":plot}
        var segment := _v3_special_segment(state,plan,remaining)
        if segment.is_empty():
            return {}
        _v3_write_field_qi(state,segment["source"])
        snapshot["remaining"] = int(segment["remaining"])
        plot["v3_special"] = snapshot
        plot["finish_tick"] = state.tick+int(segment["minutes"])
        return {"plot":plot}
    if phase != "v3_special_work":
        return {}
    var worker: DiscipleState = state.disciples.get(StringName(plot.get("assigned_worker_id","")))
    if worker == null or worker.hp <= 0.0 or worker.injury_level != 0 or worker.region_id != &"sect" or not worker.active_pve_encounter_id.is_empty():
        return {}
    var action := str(snapshot.get("action",""))
    var work := _v3_special_work_plan(plan,action)
    var id := str(plot.get("economy_a_wage_job_id",""))
    var receipt: Dictionary = state.sect.economy_a_receipts.get(str(snapshot.get("receipt_id","")),{})
    var labor: Dictionary = plot.get("labor_contract",{})
    if work.is_empty() or str(receipt.get("job_id","")) != id or str(receipt.get("site_id","")) != str(field.id) or str(receipt.get("plot_id","")) != str(plot["plot_id"]) or not R24EarnedGear.persisted_values_match(receipt.get("snapshot",{}),snapshot) or not R24EarnedGear.persisted_values_match(snapshot.get("inputs_v3",{}),work["inputs_v3"]) or int(snapshot.get("cost",-1)) != int(work["cost"]) or int(labor.get("seconds",0)) != int(work["work"]):
        return {}
    var economy := EconomySystem.new()
    if state.sect.economy_a_receipts.has("wage:"+id):
        # The state transitions and receipts are saved atomically. Refuse an
        # inconsistent replay rather than granting another seed or product.
        return {}
    var outputs: Dictionary = {}
    var returns_seed := action == "harvest" and int(plan["cap"]) == 1
    if action in ["survey","nursery"] or returns_seed:
        if _r9_seed_count(data,str(species)) >= WarehouseSystem.MAX_SAFE_STACK:
            return {}
    if action == "harvest":
        if int(snapshot.get("count",-1)) < 0 or int(snapshot["count"]) >= int(plan["cap"]):
            return {}
        if str(plan["type"]) == "mutation":
            outputs = {str(species):int(plan["yield"])}
        else:
            @warning_ignore("integer_division")
            var lots: int = int(plan["yield"])/100
            outputs = adapter.crop_grade_outputs(state.seed,id,species,lots,float(snapshot.get("grade_score",-1.0)))
        if outputs.is_empty() or not bool(warehouse._v3_changes(state,outputs,false).get("ok",false)):
            return {}
    if not bool(economy.labor_delivery_preview(state,worker,id,labor,1).get("ok",false)):
        return {}
    if not outputs.is_empty() and not warehouse.add_v3_requirements(state,outputs):
        return {}
    var delivery := {"profession":"herbalism","site_id":str(field.id),"special_crop":str(species),"action":action,"plan_version":int(plan["plan_version"]),"inputs_v3":work["inputs_v3"],"outputs_v3":outputs,"cost_lt":int(work["cost"]),"unit_schema":3,"elapsed_ticks":state.tick-int(plot["started_tick"])}
    if action in ["survey","nursery"] or returns_seed:
        delivery["seed_packets_returned" if returns_seed else "seed_packets_created"] = 1
    if not bool(economy.settle_production_income(state,worker,id,0,delivery,labor).get("ok",false)):
        return {}
    var xp := WorkforceSystem.new().expected_profession_xp_gain(state,worker,PROF_HERBALISM,WorkforceSystem.r24_workload_base_xp(float(work["work"])))
    worker.profession_xp["herbalism"] = float(worker.profession_xp.get("herbalism",0.0))+R24EarnedGear.life_profession_xp(state,worker,"herbalism",xp,int(plot["started_tick"]),{},str(field.id))
    state.sect.workforce_event_count += 1
    if not outputs.is_empty():
        field.metrics["production_batches"] = int(field.metrics.get("production_batches",0))+1
        field.metrics["v3_units_produced"] = int(field.metrics.get("v3_units_produced",0))+int(plan["yield"])
    if action in ["survey","nursery"] or returns_seed:
        _r9_seed_change(data,str(species),1)
        return {"plot":_empty_plot(str(plot["plot_id"]))}
    plot["assigned_worker_id"] = ""
    plot.erase("labor_contract")
    plot["economy_a_wage_job_id"] = ""
    if action in ["plant","rejuvenate"]:
        plot["r9_phase"] = "v3_special_grow"
        plot["finish_tick"] = state.tick+int(snapshot["first_segment"])
        plot["v3_special"] = {"count":0,"remaining":int(snapshot["remaining"])}
    elif action == "harvest":
        var count := int(snapshot["count"])+1
        plot["r9_phase"] = "v3_special_spent" if count >= int(plan["cap"]) else "v3_special_grow"
        plot["finish_tick"] = state.tick
        plot["v3_special"] = {"count":count,"remaining":0 if count >= int(plan["cap"]) else int(plan["interval"])}
    return {"plot":plot}

func _v3_mutation_admission(state: SimulationState, field: BuildingState, actor: DiscipleState, crop: StringName, environment: Dictionary) -> bool:
    var adapter = load(V3_DATA_SCRIPT)
    if adapter == null:
        return false
    var species: StringName = adapter.mutation_for_base(crop)
    var plan: Dictionary = adapter.special_field_plan(species)
    var research := str(environment.get("technique","")) == "di_bien"
    if not _v3_special_ready(state,field,actor,plan):
        return not research
    if research:
        for other in _buildings_of_type(state,TYPE_SPIRIT_FIELD):
            for plot in other.production_state.get("plots",[]):
                var env: Dictionary = plot.get("v3_environment",{})
                if str(env.get("mutation","")) == str(species) and bool(env.get("research",false)):
                    return false
    var p := float(clampi(WorkforceSystem.new().profession_level_for_state(state,actor,PROF_HERBALISM),0,100))/100.0
    environment["mutation"] = str(species)
    environment["research"] = research
    environment["mutation_chance"] = 0.002+0.008*p if research else 0.0005+0.0015*p
    return true

# Compute from actual committed grade lots. Only one existing 100-unit lot
# becomes a named sample. Research progress is updated only after delivery.
func _v3_mutation_preview(state: SimulationState, plot: Dictionary, outputs: Dictionary) -> Dictionary:
    var env: Dictionary = plot.get("v3_environment",{})
    var species := str(env.get("mutation",""))
    if species.is_empty() or ResourceRegistry.v3_special_base(StringName(species)) != StringName(plot.get("crop_id","")) or str(ResourceRegistry.V3_SPECIAL_HERBS.get(species,{}).get("type","")) != "mutation":
        return {}
    var hall := primary_building(state,TYPE_MAIN_HALL)
    if hall == null:
        return {}
    var prior: Dictionary = hall.production_state.get("v3_mutation_progress",{}).get(species,{})
    var research := bool(env.get("research",false))
    var count := mini(30,int(prior.get("cycles",0))+(1 if research else 0))
    var found := bool(prior.get("found",false))
    var roll := _stable_plot_roll(state.seed,"mutation:"+species,str(plot.get("economy_a_wage_job_id","")),int(plot["started_tick"]))
    var sample := roll < clampf(float(env.get("mutation_chance",0.0)),0.0,0.01 if research else 0.002) or (research and count >= 30 and not found)
    if sample:
        var base := StringName(plot["crop_id"])
        var converted := false
        for grade in range(1,5):
            var key := str(ResourceRegistry.v3_crop_grade_id(base,grade))
            if int(outputs.get(key,0)) < 100:
                continue
            outputs[key] = int(outputs[key])-100
            if int(outputs[key]) == 0:
                outputs.erase(key)
            outputs[species] = 100
            converted = true
            break
        sample = converted
    return {"species":species,"cycles":count,"found":found or sample,"sample":sample,"research":research}

func _v3_commit_mutation(state: SimulationState, result: Dictionary) -> void:
    if result.is_empty():
        return
    var hall := primary_building(state,TYPE_MAIN_HALL)
    var progress: Dictionary = hall.production_state.get("v3_mutation_progress",{}).duplicate(true)
    progress[str(result["species"])] = {"cycles":int(result["cycles"]),"found":bool(result["found"])}
    hall.production_state["v3_mutation_progress"] = progress
    state.building_event_count += 1

func perform_spirit_field_step(state: SimulationState, disciple: DiscipleState, work_speed: float, learning_factor: float = 1.0, mentor_id: StringName = &"") -> Dictionary:
    var field := _building_for_disciple(state, TYPE_SPIRIT_FIELD, disciple)
    if field == null or not can_disciple_work(state, field, disciple):
        return {"ok": false, "completed": false, "reason": "no_active_spirit_field_slot"}
    if disciple_has_active_spirit_plot(state, disciple.id, field):
        return {"ok": false, "completed": false, "reason": "worker_already_has_plot"}

    var data := _ensure_spirit_field_state(state, field)
    var plots: Array = data.get("plots", [])
    var ready_index := _r9_ready_plot(data)
    if ready_index >= 0 and DiscipleRealmProgressV2.owns_v2_progression(disciple) and state.sect.economy_a_enabled:
        # A requested teaching contract must not silently become an ordinary
        # harvest. Harvest mentorship has no separate authored quote yet.
        if mentor_id != &"":
            return {"ok":false,"reason":"field_harvest_mentor_quote_required"}
        return _r9_start_harvest(state,field,data,ready_index,disciple,learning_factor)
    # Special mature crops also harvest through this same worker loop.
    if _v3_active(state) and mentor_id == &"":
        for special_plot in plots:
            if str(special_plot.get("r9_phase","")) != "v3_special_ready":
                continue
            var picked := start_v3_special_field_action(state,field.id,StringName(special_plot["plot_id"]),disciple.id,StringName(special_plot["crop_id"]),"harvest")
            if bool(picked.get("ok",false)):
                picked["started"] = true
                picked["work_kind"] = "v3_special_harvest"
                picked["plot_id"] = str(special_plot["plot_id"])
                return picked
    var planned := _first_startable_spirit_plot(state,field,data,disciple)
    if planned.is_empty():
        return {"ok": false, "completed": false, "reason": "no_affordable_or_needed_crop"}
    var plot_index := int(planned.get("index",-1))
    var crop_id := StringName(planned.get("crop_id",""))
    if SpiritCropRegistry.R24_ADVANCED_CROPS.has(str(crop_id)) and (not EconomySystem.new().r24_funded_jobs_enabled(state) or sx_v55_bulk_enabled(state) or not DiscipleRealmProgressV2.owns_v2_progression(disciple)):
        return {"ok":false,"completed":false,"reason":"r24_advanced_crop_requires_funded_normal_worker"}

    # ECO-03: use the exact authored crop cost. A failed preflight cannot
    # debit cash, reserve a plot or leave an orphan seed receipt.
    var v3_crop := _v3_material(state,crop_id)
    if not v3_crop.is_empty() and (not _v3_producer_ready(state,field,disciple,PROF_HERBALISM,v3_crop) or mentor_id != &""):
        return {"ok":false,"reason":"v3_crop_worker_gate_or_mentor"}
    var environment: Dictionary = {}
    var qi_source: Dictionary = {}
    if not v3_crop.is_empty():
        var adapter = load(V3_DATA_SCRIPT)
        if adapter == null:
            return {"ok":false,"reason":"v3_environment_source_missing"}
        var p := WorkforceSystem.new().profession_level_for_state(state,disciple,PROF_HERBALISM)
        environment = adapter.field_cycle_environment(field,v3_crop,crop_id,str(plots[plot_index]["plot_id"]),p,disciple.v3_herbalism_tool)
        qi_source = v3_field_qi(state)
        if environment.is_empty() or qi_source.is_empty() or int(qi_source["stored"]) < int(environment["qi"]):
            return {"ok":false,"reason":"v3_regional_qi_unavailable"}
        if not _v3_mutation_admission(state,field,disciple,crop_id,environment):
            return {"ok":false,"reason":"v3_mutation_research_gate_or_reserved"}
    var phased := _r9_field_enabled(state,data,disciple) or not v3_crop.is_empty()
    if phased and not _r9_worker_ready(state,field,disciple):
        return {"ok":false,"reason":"plant_worker_unavailable"}
    var seed_reserve := maxi(0,int(data.get("v3_seed_reserves",{}).get(str(crop_id),0))) if not v3_crop.is_empty() else 0
    var reuse_seed := phased and _r9_seed_count(data,str(crop_id)) > seed_reserve
    # V3 first paid admission includes one purchased packet in the authored
    # seed/care charge. A reused packet is debited from the existing field
    # seed stock. Neither path grants a free packet on Save/load.
    var seed_preflight := {"ok":true,"cost":0} if reuse_seed else EconomySystem.new().field_seed_preflight_v1(state,crop_id)
    if not v3_crop.is_empty():
        # A returned seed is reused, but actual seed/care expense is charged
        # once per newly admitted V3 cycle. No seed is granted on load.
        var care_cost := int(environment["care"])
        seed_preflight = {"ok":EconomySystem.new().r24_available_cash(state) >= care_cost,
            "cost":care_cost,"reason":"insufficient_v3_crop_care_cash"}
    if not bool(seed_preflight.get("ok",false)):
        return {"ok":false,"completed":false,
            "reason":str(seed_preflight.get("reason","invalid_field_seed"))}
    var plant_cost := int(seed_preflight.get("cost",0))
    var plant_sequence := int(data.get("plant_sequence",0))+1
    var seed_receipt_id := "field-seed:%s:%d" % [str(field.id),plant_sequence]
    if state.sect.economy_a_enabled and state.sect.economy_a_receipts.has(seed_receipt_id):
        return {"ok":false,"completed":false,"reason":"duplicate_field_seed_sequence"}
    var bulk_crop_plan := sx_v55_plan(state,field,crop_id)
    var economy := EconomySystem.new()
    var wage_cents := -1
    if DiscipleRealmProgressV2.owns_v2_progression(disciple):
        wage_cents = economy.r24_quote_cents(state,disciple,PROF_HERBALISM,str(crop_registry.output_resource_id(crop_id)))
    var planting_seconds := maxi(1,int(float(v3_crop.get("standard_work",R9_ACTIVE_SECONDS.get(str(crop_id),12)))*0.5))
    var labor := economy.labor_snapshot(state,disciple,PROF_HERBALISM,planting_seconds) if phased and wage_cents >= 0 else {}
    if not v3_crop.is_empty() and labor.is_empty():
        return {"ok":false,"reason":"v3_crop_labor_unavailable"}
    if not labor.is_empty():
        wage_cents = 0
    if not economy.r24_can_admit(state,wage_cents,plant_cost) \
            or economy.r24_available_cash(state) < plant_cost:
        return {"ok":false,"completed":false,"reason":"insufficient_funded_wage_or_seed"}

    var mentor_wage := -1
    if mentor_id != &"":
        if not bulk_crop_plan.is_empty():
            return {"ok":false,"reason":"field_mentor_bulk_unavailable"}
        mentor_wage = R24EarnedGear.production_mentor_quote(state,field,disciple,mentor_id,PROF_HERBALISM,str(crop_registry.output_resource_id(crop_id)),wage_cents,plant_cost)
        if mentor_wage < 0:
            return {"ok":false,"reason":"field_mentor_unavailable_or_unfunded"}
    if not environment.is_empty():
        qi_source["stored"] = int(qi_source["stored"])-int(environment["qi"])
        _v3_write_field_qi(state,qi_source)
    state.sect.spirit_stones -= plant_cost
    if reuse_seed:
        _r9_seed_change(data,str(crop_id),-1)
    var affinity := _crop_affinity_factor(disciple, crop_id)
    var gear_speed := R24EarnedGear.paid_profession_factor(state,disciple,"herbalism","profession_work_speed",wage_cents)
    var gear_xp := R24EarnedGear.paid_profession_factor(state,disciple,"herbalism","profession_xp",wage_cents)
    var total_speed := maxf(work_speed*gear_speed, 0.25) * spirit_field_speed_factor(field) * affinity
    var base_crop_cycle := int(bulk_crop_plan.get("cycle_ticks",crop_registry.base_cycle_ticks(crop_id)))
    var base_crop_yield := int(bulk_crop_plan.get("yield",crop_registry.base_yield(crop_id)))
    var duration := maxi(1, int(ceil(float(base_crop_cycle) * spirit_field_cycle_time_factor(field) / total_speed)))
    var routine_yield := maxi(1, int(round(float(base_crop_yield) * spirit_field_yield_factor(field))))
    if not v3_crop.is_empty():
        var v3_adapter = load(V3_DATA_SCRIPT)
        var yield_roll := _stable_plot_roll(state.seed,str(field.id),"v3-lots:"+str(crop_id),plant_sequence)
        routine_yield = v3_adapter.crop_lots(v3_crop,field.level,yield_roll,float(environment["yield_factor"]))
    var base_crop_xp := crop_registry.base_work_xp(crop_id)
    if not bulk_crop_plan.is_empty():
        # 49 EXP/active hour baseline; one XP receipt after real harvest.
        base_crop_xp = 49.0 * float(base_crop_cycle) / 60.0
    var rare_factor := profession_modifiers.rare_event_factor(state, disciple)
    if wage_cents >= 0 and R24EarnedGear.enabled(state) and state.sect.equipment_enabled:
        rare_factor *= R24EarnedGear.harvest_rare_factor(R24EarnedGear.equipped_context_effects(state,disciple))
    if not labor.is_empty():
        var herbalism_level := WorkforceSystem.new().profession_level_for_state(state,disciple,PROF_HERBALISM)
        rare_factor *= 1.0+0.002*float(mini(100,herbalism_level))
    var plot_id := str(plots[plot_index].get("plot_id", "plot_%03d" % [plot_index + 1]))

    plots[plot_index] = {
        "plot_id": plot_id,
        "crop_id": str(crop_id),
        "status": str(PLOT_GROWING),
        "started_tick": state.tick,
        "finish_tick": state.tick + duration,
        "assigned_worker_id": str(disciple.id),
        "paid_spirit_stones": plant_cost,
        "routine_yield": routine_yield,
        "r24_wage_cents": wage_cents,
        "production_plan_id": str(bulk_crop_plan.get("plan_id","")),
        "rare_factor": rare_factor,
        "economy_a_wage_job_id": "%s_plot_%06d" % [str(field.id), plant_sequence] if state.sect.economy_a_enabled and DiscipleRealmProgressV2.owns_v2_progression(disciple) else "",
        # New plots lock exact EXP at sowing, but credit it only after real
        # output reaches Warehouse. Legacy in-flight plots lack this key and
        # have already credited EXP at sowing; do not reward them twice.
        "profession_xp_gain": base_crop_xp * maxf(learning_factor,0.0) * spirit_field_xp_factor(field)*gear_xp
    }
    if phased:
        var staged: Dictionary = plots[plot_index]
        var standard_seconds := float(v3_crop.get("standard_work",R9_ACTIVE_SECONDS[str(crop_id)]))
        staged["r9_phase"] = "plant"
        staged["earned_labor_crop"] = not labor.is_empty()
        staged["labor_contract"] = labor
        staged["r11_reused_seed"] = reuse_seed
        staged["r9_growth_ticks"] = int(R9_GROWTH_TICKS[str(crop_id)])
        if not v3_crop.is_empty():
            # Preserve the current real minute scheduler (one tick sowing
            # and one harvesting); the remaining nominal cycle is growth.
            # Biological growth alone receives the facility modifier.
            staged["r9_growth_ticks"] = int(environment["growth_ticks"])
            staged["v3_environment"] = environment.duplicate(true)
            staged["v3_field_schema"] = 3
            staged["v3_seed_reserved"] = 1
            staged["v3_seed_origin"] = "reused" if reuse_seed else "paid_with_care"
            staged["v3_seed_receipt"] = seed_receipt_id
            staged["v3_harvest_seconds"] = maxi(1,int(standard_seconds)-planting_seconds)
            staged["v3_profession_level"] = clampi(WorkforceSystem.new().profession_level_for_state(state,disciple,PROF_HERBALISM),0,100)
            staged["v3_grade_schema"] = 1
            staged["v3_grade_score"] = float(environment["grade_score"])
            staged["production_plan_id"] = "v3:"+str(crop_id)
        staged["r9_plant_wage"] = int(wage_cents/2)
        staged["r9_plant_xp"] = WorkforceSystem.r24_workload_base_xp(float(planting_seconds))*maxf(0.0,learning_factor)*spirit_field_xp_factor(field)*gear_xp
        staged["finish_tick"] = state.tick+1
        plots[plot_index] = staged
        duration = 1
    if not bulk_crop_plan.is_empty():
        var cash_snapshot := EconomySystem.new().sx_v55_r12_work_snapshot(
            state,disciple,field.building_type,str(bulk_crop_plan.get("plan_id","")),duration)
        if not cash_snapshot.is_empty():
            var frozen_plot: Dictionary = plots[plot_index]
            frozen_plot["sx_v55_r12_work"] = cash_snapshot
            plots[plot_index] = frozen_plot
    data["plots"] = plots
    data["plant_sequence"] = plant_sequence
    field.production_state = data
    state.building_event_count += 1
    if state.sect.economy_a_enabled:
        # The plot's paid_spirit_stones is temporary while growing. Keep
        # permanent, exactly-once seed cost evidence after actual harvest.
        # Never backfill this into old/in-flight saves or charge twice.
        state.sect.economy_a_receipts[seed_receipt_id] = {
            "kind":"field_seed","site_id":str(field.id),
            "plot_id":plot_id,"crop_id":str(crop_id),
            "worker_id":str(disciple.id),"cost":plant_cost,
            "wage_due_estimate":ceili(float(wage_cents)/100.0) if wage_cents >= 0 else int(seed_preflight.get("wage_due_estimate",0)),
            "day":int(state.tick/EconomySystem.V2_DAY_TICKS),"tick":state.tick
        }
        if not v3_crop.is_empty():
            state.sect.economy_a_receipts[seed_receipt_id]["unit_schema"] = 3
            state.sect.economy_a_receipts[seed_receipt_id]["seed_packets_reserved"] = 1
            state.sect.economy_a_receipts[seed_receipt_id]["seed_origin"] = "reused" if reuse_seed else "paid_with_care"
            state.sect.economy_a_receipts[seed_receipt_id]["environment"] = environment.duplicate(true)
            state.sect.economy_a_receipts[seed_receipt_id]["qi_intake_id"] = str(qi_source["site_id"])
        state.sect.economy_a_event_count += 1
    # A real accepted sowing action is the teaching event. Do not keep the
    # mentor occupied or pay extra wages during passive crop growth.
    if mentor_id != &"":
        var mentor: DiscipleState = state.disciples[mentor_id]
        mentor.metrics["r24_mentor_active_until"] = state.tick+1
        mentor.current_action = &"HOLD"
        economy.settle_work_wage(state,mentor,seed_receipt_id+":mentor",mentor_wage)
        state.sect.economy_a_receipts["mentor:"+seed_receipt_id] = {"kind":"mentor_transmission","mentor_id":str(mentor_id),"learner_id":str(disciple.id),"profession":"herbalism","crop_id":str(crop_id),"tick":state.tick}

    return {
        "ok": true,
        "started": true,
        "completed": false,
        "work_kind": "start_crop",
        "building_id": str(field.id),
        "plot_id": plot_id,
        "crop_id": str(crop_id),
        "finish_tick": state.tick + duration,
        "paid_spirit_stones": plant_cost,
        "base_work_xp": base_crop_xp,
        "field_xp_factor": spirit_field_xp_factor(field),
        "xp_gain_pending": float(plots[plot_index].get("profession_xp_gain",0.0)),
        "stamina_cost": 0.0
    }

# ECONOMY-A duration/quantity pilot; real authority = saved building jobs +
# the existing SimulationScheduler.process_tick. Animations never settle goods.
func resource_timer_jobs(building: BuildingState) -> Array:
    if building == null:
        return []
    var value = building.production_state.get("economy_a_jobs",[])
    return value.duplicate(true) if value is Array else []

func active_resource_timer_for_worker(state: SimulationState, disciple_id: StringName) -> Dictionary:
    if not state.sect.economy_a_enabled:
        return {}
    if state.disciples.size() >= WORKSITE_INDEX_MIN_ROSTER:
        _refresh_timed_job_index(state)
        return _timed_resource_by_worker.get(str(disciple_id), {}).duplicate(true)
    for raw_building in state.buildings.values():
        if not (raw_building is BuildingState):
            continue
        var building: BuildingState = raw_building
        if building.building_type != TYPE_MINE and building.building_type != TYPE_LINH_FOREST:
            continue
        for raw_job in resource_timer_jobs(building):
            if raw_job is Dictionary and str(raw_job.get("worker_id","")) == str(disciple_id):
                return (raw_job as Dictionary).duplicate(true)
    return {}

func _start_resource_timer(state: SimulationState, producer: BuildingState, actor: DiscipleState, speed: float, profession_id: StringName, xp_gain: float, mentor_id: StringName = &"") -> Dictionary:
    if not state.sect.p3_7_resources_enabled or not can_disciple_work(state,producer,actor):
        return {"ok":false,"reason":"missing_canonical_job_slot"}
    if disciple_has_active_timed_recipe(state,actor.id) or disciple_has_active_spirit_plot(state,actor.id) or not active_resource_timer_for_worker(state,actor.id).is_empty() or actor.work_group_id == &"body_training_crew":
        return {"ok":false,"reason":"another_active_job"}
    if actor.region_id != &"sect" or not actor.active_pve_encounter_id.is_empty():
        return {"ok":false,"reason":"worker_not_available"}
    var definition := definition_for(producer)
    if StringName(definition.get("profession_id","")) != profession_id:
        return {"ok":false,"reason":"wrong_job_profession"}
    var policy := state.sect.economy_a_policy
    var base_duration := clampi(int(policy.get("resource_duration_ticks",10)),1,1440)
    var selected_resource := mine_selected_ore(producer) if producer.building_type == TYPE_MINE else forest_selected_material(producer)
    var v3_plan := _v3_material(state,selected_resource)
    var v3_node: Dictionary = {}
    if not v3_plan.is_empty():
        if not _v3_extraction_ready(state,producer,actor,profession_id,v3_plan):
            return {"ok":false,"reason":"v3_source_stock_gate_or_legacy_job"}
        v3_node = _v3_extraction_node(producer,str(selected_resource),state.tick)
        base_duration = int(v3_plan["cycle_minutes"])
    elif _v3_node_converted(producer,str(selected_resource)):
        return {"ok":false,"reason":"v3_source_requires_live_paid_production"}
    var deep := selected_resource == R24_DEEP_ORE
    if deep and (not _r24_deep_mine_enabled(state,producer) or not DiscipleRealmProgressV2.owns_v2_progression(actor)):
        return {"ok":false,"reason":"deep_vein_requires_funded_v2_timer"}
    var node: Dictionary = {}
    if deep:
        node = r24_deep_node_snapshot(producer,state.tick)
        if int(node["stock"]) < R24_DEEP_BATCH:
            return {"ok":false,"reason":"deep_vein_depleted"}
        # R23 active extraction: 120 seconds. Existing timer is one minute/tick.
        base_duration = 2
    var finite := v3_plan.is_empty() and _r8_ordinary_finite(state,actor,str(selected_resource))
    var finite_spec: Dictionary = R8_FINITE_SOURCES.get(str(selected_resource),{}) if finite else {}
    var finite_node: Dictionary = r8_source_node_snapshot(producer,str(selected_resource),state.tick) if finite else {}
    if finite and int(finite_node.get("stock",0)) < int(finite_spec["batch"]):
        return {"ok":false,"reason":"source_node_depleted"}
    var bulk_plan := sx_v55_plan(state,producer,selected_resource)
    if not bulk_plan.is_empty():
        base_duration = int(bulk_plan.get("cycle_ticks",base_duration))
    var steward_factor := 1.0 - SectHallSystemV1.role_effect(state, SectHallSystemV1.OFFICE_STEWARD)
    # Apply the same level-dependent extraction speed in both old carry-cycle
    # and new V2 timer jobs. Pin the resulting duration at job creation so
    # upgrades never retroactively shorten an already paid/started timer.
    var raw_work_duration := maxf(float(definition.get("base_work_duration", 4.0)), 0.1)
    var building_time_factor := _resource_job_duration(producer) / raw_work_duration
    var economy := EconomySystem.new()
    var wage_cents := 0 if not v3_plan.is_empty() else economy.r24_quote_cents(state,actor,profession_id,str(selected_resource))
    if economy.r24_production_quote_required(state,actor):
        if wage_cents < 0:
            return {"ok":false,"reason":"r24_production_quote_unavailable"}
        if producer.status != STATUS_ACTIVE or actor.hp <= 0.0 or actor.injury_level != 0:
            return {"ok":false,"reason":"paid_producer_unavailable"}
    # Use the same authored seconds as the existing XP workload. A finite
    # source's occupation/wait is not another productive second.
    var active_seconds := int(v3_plan["standard_work"]) if not v3_plan.is_empty() else (int(finite_spec["seconds"]) if finite else base_duration*60)
    var labor := economy.labor_snapshot(state,actor,profession_id,active_seconds) if wage_cents >= 0 and bulk_plan.is_empty() else {}
    if not labor.is_empty():
        wage_cents = 0
    if not v3_plan.is_empty() and labor.is_empty():
        return {"ok":false,"reason":"v3_source_labor_unavailable"}
    if (deep and wage_cents < 0) or not economy.r24_can_admit(state,wage_cents):
        return {"ok":false,"reason":"insufficient_funded_wage"}
    var mentor_wage := -1
    if mentor_id != &"":
        if not v3_plan.is_empty() or not bulk_plan.is_empty() or R24EarnedGear.occupied_job_slots(resource_timer_jobs(producer))+2 > worker_slots(producer):
            return {"ok":false,"reason":"resource_mentor_capacity_or_bulk"}
        mentor_wage = R24EarnedGear.production_mentor_quote(state,producer,actor,mentor_id,profession_id,str(selected_resource),wage_cents)
        if mentor_wage < 0:
            return {"ok":false,"reason":"resource_mentor_unavailable_or_unfunded"}
    var gear_speed := R24EarnedGear.paid_profession_factor(state,actor,str(profession_id),"profession_work_speed",wage_cents,deep)
    var gear_xp := R24EarnedGear.paid_profession_factor(state,actor,str(profession_id),"profession_xp",wage_cents)
    var duration := maxi(1,int(ceil(float(base_duration) * building_time_factor * steward_factor / maxf(speed*gear_speed,0.25))))
    if not v3_plan.is_empty():
        # V3 facility level raises node capacity/recovery, not a second
        # extraction speed multiplier. Work/gear speed applied once.
        duration = maxi(1,ceili(float(base_duration)/clampf(speed*gear_speed,0.25,2.1)))
    # The frozen standard active seconds exclude scheduler rounding and pauses.
    var output_units := mine_ore_batch_units(producer,selected_resource) if producer.building_type == TYPE_MINE else forest_material_batch_units(producer,selected_resource)
    if not v3_plan.is_empty():
        # Whole-lot projection for old presentation only. Exact output is
        # frozen separately and settled to the same Warehouse.
        output_units = floori(float(v3_plan["units"])/100.0)
    if finite:
        # Fixed physical batch; facility and profession improve service time,
        # not resource creation above the node's actual available stock.
        output_units = int(finite_spec["batch"])
    if not bulk_plan.is_empty():
        # Same normal +0.5% per facility level; old jobs retain their snapshots.
        output_units = maxi(1,int(round(float(bulk_plan.get("yield",0)) * (
            1.0 + 0.005 * float(maxi(producer.level-1,0))))))
    var xp_snapshot := maxf(xp_gain,0.0)*gear_xp
    if not bulk_plan.is_empty():
        # V5.5-D early-phase target ~49 profession EXP/active hour at Lv1.
        xp_snapshot *= 4.9
    elif wage_cents >= 0:
        var standard_seconds := float(active_seconds)
        xp_snapshot *= WorkforceSystem.r24_workload_base_xp(standard_seconds)/WorkforceSystem.BASE_WORK_XP
    var data := producer.production_state.duplicate(true)
    if not v3_plan.is_empty():
        v3_node["stock_v3"] = int(v3_node["stock_v3"])-int(v3_plan["units"])
        v3_node["stock"] = floori(float(v3_node["stock_v3"])/100.0)
        _r8_store_node(data,str(selected_resource),v3_node)
    if finite:
        finite_node["stock"] = int(finite_node["stock"])-output_units
        _r8_store_node(data,str(selected_resource),finite_node)
    if deep:
        node["stock"] = int(node["stock"])-R24_DEEP_BATCH
        data["r24_deep_node"] = node
    var jobs := resource_timer_jobs(producer)
    var sequence := maxi(int(data.get("economy_a_sequence",0)),0)+1
    var job := {
        "job_id":"%s:v1:%d" % [str(producer.id),sequence],
        "worker_id":str(actor.id),"profession_id":str(profession_id),
        "resource_id":str(selected_resource),
        "output_quantity":output_units,
        "r24_wage_cents":wage_cents,
        "production_plan_id":str(bulk_plan.get("plan_id","")),
        "labor_contract":labor,
        "mentor_id":str(mentor_id),"r24_mentor_wage_cents":mentor_wage,
        "profession_xp_gain":xp_snapshot,
        "started_tick":state.tick,"finish_tick":state.tick+duration
    }
    if not v3_plan.is_empty():
        job["v3_output_units"] = int(v3_plan["units"])
        job["v3_node_reserved"] = int(v3_plan["units"])
        job["production_plan_id"] = "v3:"+str(selected_resource)
    if finite:
        job["r8_node_reserved"] = output_units
    if not bulk_plan.is_empty():
        var cash_snapshot := EconomySystem.new().sx_v55_r12_work_snapshot(
            state,actor,producer.building_type,str(bulk_plan.get("plan_id","")),duration)
        if not cash_snapshot.is_empty():
            job["sx_v55_r12_work"] = cash_snapshot
    jobs.append(job)
    data["economy_a_sequence"] = sequence
    data["economy_a_jobs"] = jobs
    producer.production_state = data
    if mentor_id != &"":
        state.disciples[mentor_id].current_action = &"HOLD"
        actor.current_action = &"HOLD"
    state.building_event_count += 1
    return {"ok":true,"started":true,"completed":false,"job_id":str(job["job_id"]),"finish_tick":int(job["finish_tick"]),"phase":"timed","profession_id":str(profession_id),"building_id":str(producer.id),"stamina_cost":0.0}

func cancel_resource_timer(state: SimulationState, disciple_id: StringName) -> bool:
    if not state.sect.economy_a_enabled:
        return false
    for raw_building in state.buildings.values():
        if not (raw_building is BuildingState):
            continue
        var building: BuildingState = raw_building
        if building.building_type != TYPE_MINE and building.building_type != TYPE_LINH_FOREST:
            continue
        var jobs := resource_timer_jobs(building)
        for index in range(jobs.size()):
            if jobs[index] is Dictionary and str(jobs[index].get("worker_id","")) == str(disciple_id):
                var cancelled: Dictionary = jobs[index]
                var mentor_id := StringName(cancelled.get("mentor_id",""))
                if mentor_id != &"" and state.disciples.has(mentor_id):
                    state.disciples[mentor_id].current_action = &"EVALUATE"
                jobs.remove_at(index)
                var data := building.production_state.duplicate(true)
                if StringName(cancelled.get("resource_id","")) == R24_DEEP_ORE and data.has("r24_deep_node"):
                    var node := r24_deep_node_snapshot(building,state.tick)
                    node["stock"] = mini(R24_DEEP_CAPACITY,int(node["stock"])+R24_DEEP_BATCH)
                    data["r24_deep_node"] = node
                var resource := str(cancelled.get("resource_id",""))
                var v3_reserved := int(cancelled.get("v3_node_reserved",0))
                if v3_reserved > 0 and not state.sect.economy_a_receipts.has("wage:"+str(cancelled.get("job_id",""))):
                    var exact_node := _v3_extraction_node(building,resource,state.tick)
                    if exact_node.is_empty() or not _v3_node_converted(building,resource):
                        return false
                    exact_node["stock_v3"] = mini(int(exact_node["capacity_v3"]),int(exact_node["stock_v3"])+mini(v3_reserved,int(exact_node["batch_v3"])))
                    exact_node["stock"] = floori(float(exact_node["stock_v3"])/100.0)
                    _r8_store_node(data,resource,exact_node)
                var reserved := int(cancelled.get("r8_node_reserved",0))
                if reserved > 0 and R8_FINITE_SOURCES.has(resource) and not state.sect.economy_a_receipts.has("wage:"+str(cancelled.get("job_id",""))):
                    var spec: Dictionary = R8_FINITE_SOURCES[resource]
                    var ordinary := r8_source_node_snapshot(building,resource,state.tick)
                    if not ordinary.is_empty():
                        ordinary["stock"] = mini(int(spec["capacity"]),int(ordinary["stock"])+mini(reserved,int(spec["batch"])))
                        _r8_store_node(data,resource,ordinary)
                data["economy_a_jobs"] = jobs
                building.production_state = data
                state.building_event_count += 1
                return true
    return false

func _process_resource_timers(state: SimulationState, building: BuildingState) -> void:
    var jobs := resource_timer_jobs(building)
    if jobs.is_empty():
        return
    var remaining: Array = []
    var changed := false
    for raw_job in jobs:
        if not (raw_job is Dictionary):
            remaining.append(raw_job)
            continue
        var job: Dictionary = raw_job
        var job_id := str(job.get("job_id",""))
        if not job_id.is_empty() and state.sect.economy_a_receipts.has("wage:"+job_id):
            changed = true
            continue
        if not job_id.is_empty() and state.sect.economy_a_receipts.has("wage:"+job_id+":mentor"):
            remaining.append(job)
            continue
        var worker_id := StringName(job.get("worker_id",""))
        if not state.disciples.has(worker_id):
            remaining.append(job)
            continue
        var worker: DiscipleState = state.disciples[worker_id]
        var mentor_id := StringName(job.get("mentor_id",""))
        var mentor: DiscipleState = state.disciples.get(mentor_id) if mentor_id != &"" else null
        if mentor_id != &"" and (mentor == null or mentor.hp <= 0.0 or mentor.injury_level != 0 or mentor.region_id != &"sect" or not mentor.active_pve_encounter_id.is_empty() or worker.hp <= 0.0 or worker.injury_level != 0):
            job["finish_tick"] = int(job["finish_tick"])+1
            remaining.append(job)
            changed = true
            continue
        if (job.has("r8_node_reserved") or int(job.get("r24_wage_cents",-1)) >= 0) and (worker.hp <= 0.0 or worker.injury_level != 0 or worker.region_id != &"sect" or not worker.active_pve_encounter_id.is_empty()):
            job["finish_tick"] = int(job["finish_tick"])+1
            remaining.append(job)
            changed = true
            continue
        if worker.active_pve_encounter_id != "":
            remaining.append(job)
            continue
        if state.tick < int(job.get("finish_tick",state.tick+1)):
            if StringName(job.get("profession_id","")) == PROF_MINING:
                _award_timed_mining_body_minute(state,worker,building)
            remaining.append(job)
            continue
        var resource_id := StringName(job.get("resource_id",""))
        var units := int(job.get("output_quantity",0))
        if resource_id == R24_DEEP_ORE and (building.building_type != TYPE_MINE \
                or building.level < 70 or not building.production_state.has("r24_deep_node") \
                or units != R24_DEEP_BATCH or int(job.get("r24_wage_cents",-1)) < 0):
            remaining.append(job)
            continue
        if job.has("r8_node_reserved"):
            var spec: Dictionary = R8_FINITE_SOURCES.get(str(resource_id),{})
            var nodes: Dictionary = building.production_state.get("r8_source_nodes",{})
            if spec.is_empty() or not nodes.has(str(resource_id)) or units != int(spec["batch"]) or int(job["r8_node_reserved"]) != units or int(job.get("r24_wage_cents",-1)) < 0:
                remaining.append(job)
                continue
        var cash_snapshot: Dictionary = job.get("sx_v55_r12_work",{})
        if not cash_snapshot.is_empty():
            # A coherent forged amount/time must not bypass the real producer.
            var authentic_plan: Dictionary = SX_V55_BULK_PLANS.get(str(resource_id),{})
            if authentic_plan.is_empty() \
                    or str(authentic_plan.get("plan_id","")) != str(job.get("production_plan_id","")) \
                    or str(authentic_plan.get("producer","")) != str(building.building_type) \
                    or int(cash_snapshot.get("minutes",-1)) != int(job.get("finish_tick",0))-int(job.get("started_tick",0)) \
                    or str(cash_snapshot.get("plan_id","")) != str(job.get("production_plan_id","")) \
                    or str(cash_snapshot.get("site","")) != str(building.building_type) \
                    or not bool(EconomySystem.new().sx_v55_r12_can_settle(state,worker,job_id,cash_snapshot).get("ok",false)):
                remaining.append(job)
                continue
        var labor: Dictionary = job.get("labor_contract",{})
        if not bool(EconomySystem.new().labor_delivery_preview(state,worker,job_id,labor).get("ok",false)):
            remaining.append(job)
            continue
        var exact_outputs: Dictionary = {}
        if job.has("v3_output_units"):
            var adapter = load(V3_DATA_SCRIPT)
            var authored: Dictionary = adapter.material_plan(resource_id) if adapter != null else {}
            var exact := int(job.get("v3_output_units",0))
            if authored.is_empty() or exact <= 0 or exact != int(authored.get("units",0)) or exact != int(job.get("v3_node_reserved",0)) or str(job.get("production_plan_id","")) != "v3:"+str(resource_id) or not _v3_node_converted(building,str(resource_id)) or int(labor.get("seconds",0)) != int(authored.get("standard_work",-1)):
                remaining.append(job)
                continue
            exact_outputs[str(resource_id)] = exact
        var deposited := false
        if not job_id.is_empty() and units > 0:
            deposited = warehouse.add_v3_requirements(state,exact_outputs) if not exact_outputs.is_empty() else warehouse.add(state,resource_id,units)
        if not deposited:
            remaining.append(job)
            continue
        if not exact_outputs.is_empty():
            building.metrics["v3_units_produced"] = int(building.metrics.get("v3_units_produced",0))+int(job["v3_output_units"])
        building.metrics["production_batches"] = int(building.metrics.get("production_batches",0))+1
        building.metrics["units_produced"] = int(building.metrics.get("units_produced",0))+units
        var profession := str(job.get("profession_id",""))
        var completed_xp := maxf(float(job.get("profession_xp_gain",0.0)),0.0)
        if cash_snapshot.is_empty() and int(job.get("r24_wage_cents",-1)) >= 0:
            completed_xp = R24EarnedGear.life_profession_xp(state,worker,profession,completed_xp,int(job.get("started_tick",-1)),{},str(building.id))
        worker.profession_xp[profession] = float(worker.profession_xp.get(profession,0.0))+completed_xp
        worker.metrics["work_completions"] = int(worker.metrics.get("work_completions",0))+1
        worker.metrics["%s_completions" % profession] = int(worker.metrics.get("%s_completions" % profession,0))+1
        state.sect.workforce_event_count += 1
        if cash_snapshot.is_empty():
            var delivery := {"profession":profession,"site_id":str(building.id),"outputs":{str(resource_id):units},
                "elapsed_ticks":maxi(0,state.tick-int(job.get("started_tick",state.tick)))}
            if not exact_outputs.is_empty():
                delivery["outputs_v3"] = exact_outputs
                delivery["unit_schema"] = 3
            EconomySystem.new().settle_production_income(state,worker,job_id,int(job.get("r24_wage_cents",-1)),delivery,labor)
            if mentor != null and int(job.get("r24_mentor_wage_cents",-1)) >= 0:
                EconomySystem.new().settle_work_wage(state,mentor,job_id+":mentor",int(job["r24_mentor_wage_cents"]))
                state.sect.economy_a_receipts["mentor:"+job_id] = {"kind":"mentor_transmission","mentor_id":str(mentor_id),"learner_id":str(worker_id),"profession":profession,"resource_id":str(resource_id),"tick":state.tick}
                mentor.current_action = &"EVALUATE"
        else:
            EconomySystem.new().sx_v55_r12_settle(state,worker,job_id,cash_snapshot)
        changed = true
    if changed:
        var data := building.production_state.duplicate(true)
        data["economy_a_jobs"] = remaining
        building.production_state = data
        state.building_event_count += 1

func _award_timed_mining_body_minute(state: SimulationState, worker: DiscipleState, mine: BuildingState) -> void:
    if not state.sect.v2_training_enabled or not DiscipleRealmProgressV2.owns_v2_progression(worker):
        return
    var body_rule = state.sect.v2_training_rules.get("body",null)
    if not (body_rule is Dictionary):
        return
    DiscipleBodyXpSourceV2.commit_minute(state,worker,{
        "source_id":"p3_7_mine_active_extraction:%s" % str(mine.id),
        "source_kind":DiscipleBodyXpSourceV2.SOURCE_PRODUCTION,
        "base_body_xp_per_minute":DiscipleProgressionBalanceV2.BODY_PRODUCTION_REFERENCE_PER_MINUTE,
        "floor_costs":body_rule.get("floor_costs",{}),
        "modifiers":[],"active_work_verified":true
    },"dv2:mine:active:%s:%d" % [str(worker.id),state.tick])

func cancel_work_cycle(state: SimulationState, disciple: DiscipleState, settle_carried: bool = true) -> int:
    if disciple.work_cycle_state.is_empty():
        return 0
    var cycle := disciple.work_cycle_state
    var profession := StringName(cycle.get("profession_id", cycle.get("profession", "")))
    var deposited := 0
    if settle_carried:
        var carried := maxi(int(cycle.get("carried_units", 0)), 0)
        var building_id := StringName(cycle.get("building_id", ""))
        var producer = state.buildings.get(str(building_id))
        if carried > 0 and producer is BuildingState:
            var definition := definition_for(producer)
            var expected_profession := StringName(definition.get("profession_id", ""))
            var resource_id := StringName(cycle.get("resource_id", definition.get("resource_id", "")))
            if (
                str(definition.get("job_model", "")) == "carry_cycle"
                and profession == expected_profession
                and resource_id != &""
            ):
                _deposit_resource(state, producer, str(resource_id), carried)
                deposited = carried
    disciple.work_cycle_state.clear()
    return deposited

func clear_work_cycle(disciple: DiscipleState, profession_id: StringName = &"") -> void:
    if profession_id == &"" or StringName(disciple.work_cycle_state.get("profession", "")) == profession_id:
        disciple.work_cycle_state.clear()

func definition_for(building: BuildingState) -> Dictionary:
    if building == null:
        return {}
    return DEFINITIONS.get(str(building.building_type), {})

func validate_invariants(state: SimulationState) -> Array[String]:
    var errors: Array[String] = []
    if not state.p3_7_buildings_enabled:
        if not state.buildings.is_empty() or state.building_event_count != 0:
            errors.append("P3.7 building data exists while the authority is disabled.")
        return errors
    if not state.sect.workforce_enabled:
        errors.append("P3.7 buildings require workforce authority.")
    if state.building_event_count < 0:
        errors.append("Building event count is negative.")

    var ids: Array = state.buildings.keys()
    ids.sort()
    for raw_id in ids:
        var building = state.buildings[raw_id]
        if not (building is BuildingState):
            errors.append("Building %s has invalid state type." % str(raw_id))
            continue
        if str(building.id) != str(raw_id):
            errors.append("Building key/id mismatch for %s." % str(raw_id))
        if definition_for(building).is_empty():
            errors.append("Building %s has unknown type %s." % [building.id, building.building_type])
        if building.level < 1 or building.level > building.max_level:
            errors.append("Building %s has invalid level." % building.id)
        if not VALID_STATUSES.has(building.status):
            errors.append("Building %s has invalid status." % building.id)
        if building.status == STATUS_CONSTRUCTING and building.building_type not in [TYPE_RESIDENCE,TYPE_R24_FORGE]:
            errors.append("Building %s has unsupported construction status." % building.id)
        if building.is_upgrading():
            if building.upgrade_target_level != building.level + 1:
                errors.append("Building %s has invalid upgrade target." % building.id)
            if building.upgrade_required_work <= 0.0 or building.upgrade_progress < 0.0:
                errors.append("Building %s has invalid upgrade progress." % building.id)
        elif building.upgrade_target_level != 0 or building.upgrade_required_work > 0.0 or building.upgrade_progress > 0.0:
            errors.append("Building %s has stale upgrade state." % building.id)
        for milestone in building.unlocked_milestones:
            if not MILESTONE_LEVELS.has(milestone) or milestone > building.level:
                errors.append("Building %s has invalid milestone %d." % [building.id, milestone])

        if state.sect.economy_a_enabled and (building.building_type == TYPE_MINE or building.building_type == TYPE_LINH_FOREST):
            var resource_ids: Dictionary = {}
            var resource_workers: Dictionary = {}
            for raw_timer in resource_timer_jobs(building):
                if not (raw_timer is Dictionary):
                    errors.append("Economy-A invalid resource timer.")
                    continue
                var timer: Dictionary = raw_timer
                var timer_id := str(timer.get("job_id",""))
                var timer_worker := str(timer.get("worker_id",""))
                if timer_id.is_empty() or resource_ids.has(timer_id) or timer_worker.is_empty() or resource_workers.has(timer_worker) or not state.disciples.has(StringName(timer_worker)):
                    errors.append("Economy-A invalid/duplicate resource timer owner.")
                resource_ids[timer_id] = true
                resource_workers[timer_worker] = true
                if int(timer.get("finish_tick",0)) <= int(timer.get("started_tick",-1)):
                    errors.append("Economy-A invalid resource timer deadline.")
                var earned_id := str(timer.get("resource_id",""))
                var valid_earned_id := MINE_ORE_OPTIONS.has(earned_id) \
                    if building.building_type == TYPE_MINE else FOREST_MATERIAL_OPTIONS.has(earned_id)
                var output_option: Dictionary = MINE_ORE_OPTIONS.get(earned_id,{}) \
                    if building.building_type == TYPE_MINE else FOREST_MATERIAL_OPTIONS.get(earned_id,{})
                if not valid_earned_id or not ResourceRegistry.DEFINITIONS.has(earned_id) \
                        or int(timer.get("output_quantity",0)) <= 0 \
                        or building.level < int(output_option.get("required_level",1)):
                    errors.append("Economy-A invalid frozen resource output identity/quantity.")
        if building.building_type == TYPE_ALCHEMY_HALL:
            var alchemy_data := _ensure_alchemy_state(building)
            var seen_job_ids: Dictionary = {}
            var seen_workers: Dictionary = {}
            for raw_job in alchemy_data.get("jobs", []):
                if not (raw_job is Dictionary):
                    errors.append("Alchemy Hall %s contains invalid job data." % building.id)
                    continue
                var job_id := str(raw_job.get("job_id", ""))
                var worker_id := str(raw_job.get("worker_id", ""))
                if job_id == "" or seen_job_ids.has(job_id):
                    errors.append("Alchemy Hall %s has invalid/duplicate job id." % building.id)
                seen_job_ids[job_id] = true
                if worker_id == "" or seen_workers.has(worker_id) or not state.disciples.has(StringName(worker_id)):
                    errors.append("Alchemy Hall %s has invalid/duplicate worker reservation." % building.id)
                seen_workers[worker_id] = true
                if int(raw_job.get("finish_tick", 0)) <= int(raw_job.get("started_tick", -1)):
                    errors.append("Alchemy Hall %s has invalid job timer." % building.id)

        if building.building_type == TYPE_SPIRIT_FIELD:
            var data = building.production_state
            if not (data is Dictionary) or not data.has("plots"):
                errors.append("Spirit Field %s has no canonical plot state." % building.id)
            else:
                var policy := StringName(data.get("policy_mode", ""))
                if not VALID_FIELD_POLICIES.has(policy):
                    errors.append("Spirit Field %s has invalid crop policy." % building.id)
                var plots = data.get("plots", [])
                if not (plots is Array) or plots.size() != spirit_plot_slots(building):
                    errors.append("Spirit Field %s has invalid plot count." % building.id)
                else:
                    var seen_plot_ids: Dictionary = {}
                    for raw_plot in plots:
                        if not (raw_plot is Dictionary):
                            errors.append("Spirit Field %s contains invalid plot data." % building.id)
                            continue
                        var plot_id := str(raw_plot.get("plot_id", ""))
                        var plot_status := StringName(raw_plot.get("status", ""))
                        if plot_id == "" or seen_plot_ids.has(plot_id):
                            errors.append("Spirit Field %s has invalid/duplicate plot id." % building.id)
                        seen_plot_ids[plot_id] = true
                        if plot_status != PLOT_EMPTY and plot_status != PLOT_GROWING:
                            errors.append("Spirit Field %s plot %s has invalid status." % [building.id, plot_id])
                        if plot_status == PLOT_GROWING:
                            var crop_id := StringName(raw_plot.get("crop_id", ""))
                            if not crop_registry.has(crop_id):
                                errors.append("Spirit Field %s plot %s has unknown crop." % [building.id, plot_id])
                            if int(raw_plot.get("finish_tick", 0)) <= int(raw_plot.get("started_tick", -1)):
                                errors.append("Spirit Field %s plot %s has invalid timer." % [building.id, plot_id])
                            if int(raw_plot.get("paid_spirit_stones", -1)) < 0:
                                errors.append("Spirit Field %s plot %s has invalid paid cost." % [building.id, plot_id])

    for disciple_value in state.disciples.values():
        var disciple: DiscipleState = disciple_value
        if disciple.work_cycle_state.is_empty():
            continue
        var profession := StringName(disciple.work_cycle_state.get("profession_id", disciple.work_cycle_state.get("profession", "")))
        var building_id := str(disciple.work_cycle_state.get("building_id", ""))
        var phase := StringName(disciple.work_cycle_state.get("phase", ""))
        if not state.buildings.has(building_id):
            errors.append("%s references missing work-cycle building." % disciple.display_name)
        else:
            var cycle_building = state.buildings[building_id]
            if cycle_building is BuildingState:
                var cycle_definition := definition_for(cycle_building)
                var expected_profession := StringName(cycle_definition.get("profession_id", ""))
                var job_model := str(cycle_definition.get("job_model", ""))
                if job_model == "carry_cycle":
                    if profession != expected_profession:
                        errors.append("%s work-cycle profession/building mismatch." % disciple.display_name)
                    var valid_phases = cycle_definition.get("cycle_phases", [])
                    if not (valid_phases is Array) or not valid_phases.has(str(phase)):
                        errors.append("%s has invalid resource-job phase." % disciple.display_name)
                    var expected_resource := StringName(cycle_definition.get("resource_id", ""))
                    var cycle_resource := StringName(disciple.work_cycle_state.get("resource_id", str(expected_resource)))
                    # A committed Mine/Forest carry cycle keeps the resource
                    # frozen when worksite selection changes. Never treat a
                    # selection change as an opportunity to swap carried loot.
                    var valid_resource := cycle_resource == expected_resource
                    if cycle_building.building_type == TYPE_MINE:
                        valid_resource = MINE_ORE_OPTIONS.has(str(cycle_resource)) \
                            and ResourceRegistry.DEFINITIONS.has(str(cycle_resource)) \
                            and cycle_building.level >= int(MINE_ORE_OPTIONS.get(
                                str(cycle_resource),{}).get("required_level",1))
                    elif cycle_building.building_type == TYPE_LINH_FOREST:
                        valid_resource = FOREST_MATERIAL_OPTIONS.has(str(cycle_resource)) \
                            and ResourceRegistry.DEFINITIONS.has(str(cycle_resource)) \
                            and cycle_building.level >= int(FOREST_MATERIAL_OPTIONS.get(
                                str(cycle_resource),{}).get("required_level",1))
                    if expected_resource == &"" or not valid_resource:
                        errors.append("%s has invalid resource-job output identity." % disciple.display_name)
                elif profession == PROF_HERBALISM:
                    # Legacy pre-plot Field cycle compatibility only.
                    if not [&"travel_out", &"tending", &"harvesting", &"haul_back"].has(phase):
                        errors.append("%s has invalid herbalism work-cycle phase." % disciple.display_name)
                else:
                    errors.append("%s has unsupported P3.7 work-cycle profession." % disciple.display_name)
        if float(disciple.work_cycle_state.get("progress", 0.0)) < 0.0 or int(disciple.work_cycle_state.get("carried_units", 0)) < 0:
            errors.append("%s has invalid work-cycle progress." % disciple.display_name)
    return errors

func _complete_upgrade(state: SimulationState, building: BuildingState) -> void:
    building.level = clampi(building.upgrade_target_level, 1, building.max_level)
    if MILESTONE_LEVELS.has(building.level) and not building.unlocked_milestones.has(building.level):
        building.unlocked_milestones.append(building.level)
        building.unlocked_milestones.sort()
    building.status = STATUS_ACTIVE
    building.upgrade_target_level = 0
    building.upgrade_started_tick = -1
    building.upgrade_required_work = 0.0
    building.upgrade_progress = 0.0
    building.metrics["upgrade_completions"] = int(building.metrics.get("upgrade_completions", 0)) + 1
    state.building_event_count += 1
    if SectHallSystemV1.installed(state) and building.building_type in [TYPE_MAIN_HALL, TYPE_RESIDENCE]:
        SectResidenceSystemV1.refresh_capacity(state)

func _process_spirit_field_plots(state: SimulationState, field: BuildingState) -> void:
    var data := _ensure_spirit_field_state(state, field)
    var plots: Array = data.get("plots", [])
    var changed := false
    for index in range(plots.size()):
        var plot: Dictionary = plots[index]
        if StringName(plot.get("status", "")) != PLOT_GROWING:
            continue
        if state.tick < int(plot.get("finish_tick", state.tick + 1)):
            continue
        var phase := str(plot.get("r9_phase",""))
        if phase.begins_with("v3_special_"):
            var transition := _v3_process_special_plot(state,field,data,plot)
            if not transition.is_empty():
                plots[index] = transition["plot"]
                changed = true
            continue
        if not phase.is_empty():
            if not state.sect.economy_a_enabled:
                continue
            if phase == "grow":
                plot["r9_phase"] = "ready"
                plots[index] = plot
                changed = true
                continue
            if phase == "ready":
                continue
            var worker: DiscipleState = state.disciples.get(StringName(plot.get("assigned_worker_id","")))
            if worker == null or worker.hp <= 0.0 or worker.injury_level != 0 or worker.region_id != &"sect" or not worker.active_pve_encounter_id.is_empty():
                continue
            var id := str(plot.get("economy_a_wage_job_id",""))
            var crop := str(plot["crop_id"])
            var economy := EconomySystem.new()
            if phase == "v3_project":
                if not _v3_complete_field_project(state,field,data,plot,worker):
                    continue
                # A paid project must reach the shared terminal release (CI368).
            elif phase == "plant":
                if int(plot.get("v3_seed_reserved",0)) == 1:
                    var seed_receipt: Dictionary = state.sect.economy_a_receipts.get(str(plot.get("v3_seed_receipt","")),{})
                    if str(seed_receipt.get("kind","")) != "field_seed" or str(seed_receipt.get("crop_id","")) != crop or int(seed_receipt.get("seed_packets_reserved",0)) != 1:
                        continue
                var wage := int(plot["r9_plant_wage"])
                var receipt := economy.settle_production_income(state,worker,id,wage,{"profession":"herbalism","site_id":str(field.id),"elapsed_ticks":1},plot.get("labor_contract",{}))
                if not bool(receipt.get("ok",false)):
                    continue
                if not bool(receipt.get("already_settled",false)):
                    var plant_xp := R24EarnedGear.life_profession_xp(state,worker,"herbalism",float(plot["r9_plant_xp"]),int(plot.get("started_tick",-1)),{},str(field.id))
                    worker.profession_xp["herbalism"] = float(worker.profession_xp.get("herbalism",0.0))+plant_xp
                    state.sect.workforce_event_count += 1
                plot["r24_wage_cents"] = int(plot["r24_wage_cents"])-wage
                plot["economy_a_wage_job_id"] = id+":harvest"
                plot.erase("labor_contract")
                plot["assigned_worker_id"] = ""
                plot["r9_phase"] = "grow"
                plot["finish_tick"] = state.tick+int(plot["r9_growth_ticks"])
                plots[index] = plot
                changed = true
                # Publish reduced wage reservation before settling other plots.
                data["plots"] = plots
                field.production_state = data
                continue
            elif phase == "propagate":
                if _r9_seed_count(data,crop) >= WarehouseSystem.MAX_SAFE_STACK:
                    continue
                var outputs := {}
                outputs["seed:"+crop] = 1
                var delivery := {"profession":"herbalism","site_id":str(field.id),"inputs":{str(crop_registry.output_resource_id(StringName(crop))):1},"outputs":outputs,"elapsed_ticks":int(plot["finish_tick"])-int(plot["started_tick"])}
                if int(plot.get("v3_nursery_schema",0)) == 3:
                    delivery["inputs_v3"] = {str(crop_registry.output_resource_id(StringName(crop))):100}
                    delivery["unit_schema"] = 3
                    delivery["seed_packets_created"] = 1
                var receipt := economy.settle_production_income(state,worker,id,int(plot["r24_wage_cents"]),delivery,plot.get("labor_contract",{}))
                if not bool(receipt.get("ok",false)):
                    continue
                if not bool(receipt.get("already_settled",false)):
                    _r9_seed_change(data,crop,1)
                    var workforce := WorkforceSystem.new()
                    var xp := float(plot["profession_xp_gain"]) if plot.has("profession_xp_gain") else workforce.expected_profession_xp_gain(state,worker,PROF_HERBALISM,WorkforceSystem.r24_workload_base_xp(120.0))
                    xp = R24EarnedGear.life_profession_xp(state,worker,"herbalism",xp,int(plot.get("started_tick",-1)),{},str(field.id))
                    worker.profession_xp["herbalism"] = float(worker.profession_xp.get("herbalism",0.0))+xp
                    state.sect.workforce_event_count += 1
            elif phase == "harvest":
                if _r9_seed_count(data,crop) >= WarehouseSystem.MAX_SAFE_STACK:
                    continue
                var replay := state.sect.economy_a_receipts.has("wage:"+id)
                if not _resolve_spirit_plot(state,field,plot):
                    continue
                if not replay:
                    _r9_seed_change(data,crop,1)
            else:
                continue
        elif not _resolve_spirit_plot(state, field, plot):
            continue
        plots[index] = _empty_plot(str(plot.get("plot_id", "plot_%03d" % [index + 1])))
        changed = true
    if changed:
        data["plots"] = plots
        field.production_state = data
        state.building_event_count += 1

func lucky_harvest_multiplier(rare_factor: float, roll: float) -> int:
    var factor := maxf(rare_factor, 0.0)
    var value := clampf(roll, 0.0, 0.999999999)
    var p4 := 0.002 * factor
    var p3 := 0.008 * factor
    var p2 := 0.030 * factor
    if value < p4:
        return 4
    if value < p4 + p3:
        return 3
    if value < p4 + p3 + p2:
        return 2
    return 1

func spirit_field_plots(state: SimulationState, field: BuildingState) -> Array:
    if field == null or field.building_type != TYPE_SPIRIT_FIELD:
        return []
    return Array(_ensure_spirit_field_state(state, field).get("plots", [])).duplicate(true)

func _resolve_spirit_plot(state: SimulationState, field: BuildingState, plot: Dictionary) -> bool:
    var crop_id := StringName(plot.get("crop_id", ""))
    if not crop_registry.has(crop_id):
        return false
    var roll := _stable_plot_roll(state.seed, str(field.id), str(plot.get("plot_id", "")), int(plot.get("started_tick", 0)))
    var lucky := lucky_harvest_multiplier(float(plot.get("rare_factor", 1.0)), roll)
    if int(plot.get("v3_field_schema",0)) == 3:
        var v3_adapter = load(V3_DATA_SCRIPT)
        if v3_adapter == null:
            return false
        lucky = v3_adapter.crop_bounty(int(plot.get("v3_profession_level",0)),roll)
    var quantity := maxi(int(plot.get("routine_yield", crop_registry.base_yield(crop_id))), 1) * lucky
    var cash_snapshot: Dictionary = plot.get("sx_v55_r12_work",{})
    var wage_job_id := str(plot.get("economy_a_wage_job_id", ""))
    var worker_id := StringName(plot.get("assigned_worker_id", ""))
    if not wage_job_id.is_empty() and state.sect.economy_a_receipts.has("wage:"+wage_job_id):
        return true
    if not cash_snapshot.is_empty():
        var authentic_plan: Dictionary = SX_V55_BULK_PLANS.get(str(crop_id),{})
        if authentic_plan.is_empty() \
                or str(authentic_plan.get("plan_id","")) != str(plot.get("production_plan_id","")) \
                or str(authentic_plan.get("producer","")) != str(field.building_type) \
                or int(cash_snapshot.get("minutes",-1)) != int(plot.get("finish_tick",0))-int(plot.get("started_tick",0)) \
                or str(cash_snapshot.get("plan_id","")) != str(plot.get("production_plan_id","")) \
                or str(cash_snapshot.get("site","")) != str(field.building_type) \
                or not state.disciples.has(worker_id) \
                or not bool(EconomySystem.new().sx_v55_r12_can_settle(
                    state,state.disciples[worker_id],wage_job_id,cash_snapshot).get("ok",false)):
            return false
    var labor: Dictionary = plot.get("labor_contract",{})
    var income_worker: DiscipleState = state.disciples.get(worker_id)
    if not bool(EconomySystem.new().labor_delivery_preview(state,income_worker,wage_job_id,labor,lucky).get("ok",false)):
        return false
    var graded_outputs: Dictionary = {}
    var mutation_result: Dictionary = {}
    if int(plot.get("v3_grade_schema",0)) == 1:
        var adapter = load(V3_DATA_SCRIPT)
        if adapter == null:
            return false
        graded_outputs = adapter.crop_grade_outputs(state.seed,wage_job_id,crop_id,quantity,float(plot.get("v3_grade_score",-1.0)))
        if graded_outputs.is_empty():
            return false
        mutation_result = _v3_mutation_preview(state,plot,graded_outputs)
        if not warehouse.add_v3_requirements(state,graded_outputs):
            return false
        field.metrics["production_batches"] = int(field.metrics.get("production_batches",0))+1
        field.metrics["units_produced"] = int(field.metrics.get("units_produced",0))+quantity
        field.metrics["v3_units_produced"] = int(field.metrics.get("v3_units_produced",0))+quantity*100
        state.building_event_count += 1
        SectHallSystemV1.record_prestige(state,1)
        SectHallSystemV1.record_office_event(state,SectHallSystemV1.OFFICE_STEWARD,true)
    elif not _deposit_resource(state, field, str(crop_registry.output_resource_id(crop_id)), quantity):
        return false
    # New engine versions settle actual profession EXP at harvest once.
    # Old in-flight plots have no profession_xp_gain and were already paid on
    # planting in the pre-migration model; skip without guessing historical XP.
    var completed_worker := StringName(plot.get("assigned_worker_id",""))
    if plot.has("profession_xp_gain") and state.disciples.has(completed_worker):
        var harvested_worker: DiscipleState = state.disciples[completed_worker]
        var xp_gain := maxf(float(plot.get("profession_xp_gain",0.0)),0.0)
        if cash_snapshot.is_empty() and int(plot.get("r24_wage_cents",-1)) >= 0 and not wage_job_id.is_empty():
            xp_gain = R24EarnedGear.life_profession_xp(state,harvested_worker,"herbalism",xp_gain,int(plot.get("started_tick",-1)),{},str(field.id))
        harvested_worker.profession_xp[str(PROF_HERBALISM)] = float(harvested_worker.profession_xp.get(str(PROF_HERBALISM),0.0)) + xp_gain
        harvested_worker.metrics["work_completions"] = int(harvested_worker.metrics.get("work_completions",0))+1
        harvested_worker.metrics["herbalism_completions"] = int(harvested_worker.metrics.get("herbalism_completions",0))+1
        state.sect.workforce_event_count += 1
    if state.sect.economy_a_enabled and wage_job_id != "" and state.disciples.has(worker_id):
        if cash_snapshot.is_empty():
            var delivery := {"profession":"herbalism","site_id":str(field.id),"outputs":{str(crop_registry.output_resource_id(crop_id)):quantity},
                "seed_lt":int(plot.get("paid_spirit_stones",0)),"elapsed_ticks":maxi(0,state.tick-int(plot.get("started_tick",state.tick)))}
            if int(plot.get("v3_field_schema",0)) == 3:
                delivery["outputs_v3"] = {str(crop_registry.output_resource_id(crop_id)):quantity*100} if graded_outputs.is_empty() else graded_outputs
                if not graded_outputs.is_empty():
                    delivery["outputs"] = {}
                    delivery["grade_schema"] = 1
                    delivery["grade_score"] = float(plot["v3_grade_score"])
                if plot.has("v3_environment"):
                    delivery["environment"] = plot["v3_environment"].duplicate(true)
                if not mutation_result.is_empty():
                    delivery["mutation"] = mutation_result.duplicate(true)
                delivery["unit_schema"] = 3
                if int(plot.get("v3_seed_reserved",0)) == 1:
                    delivery["seed_packets_returned"] = 1
                    delivery["seed_receipt"] = str(plot.get("v3_seed_receipt",""))
            var paid := EconomySystem.new().settle_production_income(state,state.disciples[worker_id],wage_job_id,int(plot.get("r24_wage_cents",-1)),delivery,labor,lucky)
            if bool(paid.get("ok",false)) and not bool(paid.get("already_settled",false)):
                _v3_commit_mutation(state,mutation_result)
        else:
            EconomySystem.new().sx_v55_r12_settle(
                state,state.disciples[worker_id],wage_job_id,cash_snapshot)

    var fragment_roll := _stable_plot_roll(state.seed, "%s|linh_tuyen_fragment" % str(field.id), str(plot.get("plot_id", "")), int(plot.get("started_tick", 0)))
    if linh_tuyen_fragment_drop(float(plot.get("rare_factor", 1.0)), fragment_roll) > 0:
        _add_linh_tuyen_fragment(state)
        convert_linh_tuyen_fragments(state)
    return true

func linh_tuyen_fragment_drop(rare_factor: float, roll: float) -> int:
    var chance := clampf(LINH_TUYEN_FRAGMENT_BASE_CHANCE * maxf(rare_factor, 0.0), 0.0, 1.0)
    return 1 if clampf(roll, 0.0, 0.999999999) < chance else 0

func convert_linh_tuyen_fragments(state: SimulationState) -> int:
    if not state.sect.p3_7_resources_enabled:
        return 0
    var fragment_count := warehouse.quantity(state, StringName(MATERIAL_LINH_TUYEN_FRAGMENT))
    var hearts := int(floor(float(fragment_count) / float(LINH_TUYEN_FRAGMENT_PER_HEART)))
    if hearts <= 0:
        return 0
    if not warehouse.consume(state, StringName(MATERIAL_LINH_TUYEN_FRAGMENT), hearts * LINH_TUYEN_FRAGMENT_PER_HEART, true):
        return 0
    if not warehouse.add(state, StringName(MATERIAL_LINH_TUYEN_HEART), hearts):
        warehouse.add(state, StringName(MATERIAL_LINH_TUYEN_FRAGMENT), hearts * LINH_TUYEN_FRAGMENT_PER_HEART)
        return 0
    return hearts

func _add_linh_tuyen_fragment(state: SimulationState) -> void:
    if state.sect.p3_7_resources_enabled:
        warehouse.add(state, StringName(MATERIAL_LINH_TUYEN_FRAGMENT), 1)
    else:
        state.sect.forge_materials[MATERIAL_LINH_TUYEN_FRAGMENT] = int(state.sect.forge_materials.get(MATERIAL_LINH_TUYEN_FRAGMENT, 0)) + 1

func _ensure_spirit_field_state(state: SimulationState, field: BuildingState) -> Dictionary:
    if field == null or field.building_type != TYPE_SPIRIT_FIELD:
        return {}
    var desired_slots := spirit_plot_slots(field)
    var current = field.production_state
    if current is Dictionary and current.has("plots"):
        var data: Dictionary = current.duplicate(true)
        if _v3_active(state):
            # Lazy compatible admission of the V3 footprint. Existing jobs,
            # preferences and earned plots are never truncated by migration.
            var previous: Array = data.get("plots",[])
            desired_slots = maxi(8,maxi(previous.size(),int(data.get("v3_plot_capacity",0))))
            data["v3_plot_capacity"] = desired_slots
        if not VALID_FIELD_POLICIES.has(StringName(data.get("policy_mode", ""))):
            data["policy_mode"] = str(FIELD_POLICY_AUTO_DEMAND)
        data["fixed_crop_id"] = str(data.get("fixed_crop_id", ""))
        var weights = data.get("priority_weights", {})
        data["priority_weights"] = weights.duplicate(true) if weights is Dictionary else {}
        data["plant_sequence"] = maxi(int(data.get("plant_sequence", 0)), 0)
        var plots: Array = []
        var raw_plots = data.get("plots", [])
        if raw_plots is Array:
            for index in range(raw_plots.size()):
                plots.append(_normalize_plot(raw_plots[index], index))
        while plots.size() < desired_slots:
            plots.append(_empty_plot("plot_%03d" % [plots.size() + 1]))
        if plots.size() > desired_slots:
            plots.resize(desired_slots)
        data["plots"] = plots
        field.production_state = data
        return data

    var legacy: Dictionary = current.duplicate(true) if current is Dictionary else {}
    var migrated := {
        "policy_mode": str(FIELD_POLICY_AUTO_DEMAND),
        "fixed_crop_id": "",
        "priority_weights": {},
        "plot_crop_preferences": {},
        "plant_sequence": 0,
        "plots": []
    }
    if _v3_active(state):
        desired_slots = maxi(8,desired_slots)
        migrated["v3_plot_capacity"] = desired_slots
    var plots: Array = []
    for index in range(desired_slots):
        plots.append(_empty_plot("plot_%03d" % [index + 1]))
    var legacy_phase := StringName(legacy.get("phase", ""))
    if legacy_phase == SPIRIT_PHASE_GROWING or legacy_phase == SPIRIT_PHASE_HARVEST_READY:
        var crop_id := StringName(legacy.get("resource_id", str(SpiritCropRegistry.CROP_THANH_LINH_THAO)))
        if not crop_registry.has(crop_id):
            crop_id = SpiritCropRegistry.CROP_THANH_LINH_THAO
        var progress := maxf(float(legacy.get("growth_progress", 0.0)), 0.0)
        var required := maxf(float(legacy.get("growth_required", crop_registry.base_cycle_ticks(crop_id))), 1.0)
        var remaining := 1 if legacy_phase == SPIRIT_PHASE_HARVEST_READY else maxi(1, int(ceil(required - progress)))
        plots[0] = {
            "plot_id": "plot_001",
            "crop_id": str(crop_id),
            "status": str(PLOT_GROWING),
            "started_tick": state.tick - int(floor(progress)),
            "finish_tick": state.tick + remaining,
            "assigned_worker_id": str(legacy.get("planted_by", "")),
            "paid_spirit_stones": 0,
            "routine_yield": crop_registry.base_yield(crop_id),
            "rare_factor": 1.0
        }
    migrated["plots"] = plots
    field.production_state = migrated
    state.building_event_count += 1
    return migrated

func _normalize_plot(value: Variant, index: int) -> Dictionary:
    if not (value is Dictionary):
        return _empty_plot("plot_%03d" % [index + 1])
    var plot_id := str(value.get("plot_id", "plot_%03d" % [index + 1]))
    var status := StringName(value.get("status", "empty"))
    if status != PLOT_GROWING:
        return _empty_plot(plot_id)
    var crop_id := StringName(value.get("crop_id", ""))
    if not crop_registry.has(crop_id):
        return _empty_plot(plot_id)
    var normalized := {
        "plot_id": plot_id,
        "crop_id": str(crop_id),
        "status": str(PLOT_GROWING),
        "started_tick": int(value.get("started_tick", 0)),
        "finish_tick": int(value.get("finish_tick", 1)),
        "assigned_worker_id": str(value.get("assigned_worker_id", "")),
        "paid_spirit_stones": maxi(int(value.get("paid_spirit_stones", 0)), 0),
        "routine_yield": maxi(int(value.get("routine_yield", crop_registry.base_yield(crop_id))), 1),
        "production_plan_id": str(value.get("production_plan_id","")),
        "rare_factor": maxf(float(value.get("rare_factor", 1.0)), 0.0),
        "economy_a_wage_job_id": str(value.get("economy_a_wage_job_id", "")),
        "r24_wage_cents": int(value.get("r24_wage_cents",-1))
    }
    if value.has("profession_xp_gain"):
        normalized["profession_xp_gain"] = maxf(float(value.get("profession_xp_gain",0.0)),0.0)
    if str(value.get("r9_phase","")) in ["plant","grow","ready","harvest","propagate","v3_project","v3_special_work","v3_special_grow","v3_special_ready","v3_special_spent"]:
        for key in ["r9_phase","r9_growth_ticks","r9_plant_wage","r9_plant_xp","r11_reused_seed","v3_field_schema","v3_harvest_seconds","v3_profession_level","v3_seed_reserved","v3_seed_origin","v3_seed_receipt","v3_nursery_schema","v3_grade_schema","v3_grade_score","v3_environment","v3_project","v3_special"]:
            if value.has(key):
                normalized[key] = value[key]
    if bool(value.get("earned_labor_crop",false)):
        normalized["earned_labor_crop"] = true
    if value.get("labor_contract",{}) is Dictionary and not value.get("labor_contract",{}).is_empty():
        normalized["labor_contract"] = value["labor_contract"].duplicate(true)
    # Keep new, explicitly gated economic snapshots immutable during plot
    # normalization; old crops without this key retain their old wages/EXP.
    if value.get("sx_v55_r12_work",{}) is Dictionary \
            and not (value.get("sx_v55_r12_work",{}) as Dictionary).is_empty():
        normalized["sx_v55_r12_work"] = value["sx_v55_r12_work"].duplicate(true)
    return normalized

func _empty_plot(plot_id: String) -> Dictionary:
    return {
        "plot_id": plot_id,
        "crop_id": "",
        "status": str(PLOT_EMPTY),
        "started_tick": -1,
        "finish_tick": -1,
        "assigned_worker_id": "",
        "paid_spirit_stones": 0,
        "routine_yield": 0,
        "rare_factor": 1.0
    }

func _first_empty_plot_index(plots: Array) -> int:
    for index in range(plots.size()):
        if plots[index] is Dictionary and StringName(plots[index].get("status", "")) == PLOT_EMPTY:
            return index
    return -1

func _field_has_startable_plot(state: SimulationState, field: BuildingState, worker: DiscipleState = null) -> bool:
    var data := _ensure_spirit_field_state(state, field)
    if _r9_ready_plot(data) >= 0 and state.sect.economy_a_enabled and (worker == null or DiscipleRealmProgressV2.owns_v2_progression(worker)):
        return true
    if _v3_active(state):
        var adapter = load(V3_DATA_SCRIPT)
        if adapter != null:
            for plot in data.get("plots",[]):
                if str(plot.get("r9_phase","")) == "v3_special_ready":
                    var plan: Dictionary = adapter.special_field_plan(StringName(plot["crop_id"]))
                    if not plan.is_empty() and (worker == null or _v3_special_ready(state,field,worker,plan)) and EconomySystem.new().r24_available_cash(state) >= int(plan["harvest_cost"]):
                        return true
    return not _first_startable_spirit_plot(state,field,data,worker).is_empty()

func _first_startable_spirit_plot(state: SimulationState,field: BuildingState,data: Dictionary,worker: DiscipleState = null) -> Dictionary:
    var plots: Array = data.get("plots",[])
    for index in range(plots.size()):
        var plot = plots[index]
        if not (plot is Dictionary) or StringName(plot.get("status","")) != PLOT_EMPTY:
            continue
        var crop_id := _select_crop(state,field,data,str(plot.get("plot_id","")),worker)
        if crop_id != &"":
            return {"index":index,"crop_id":str(crop_id)}
    return {}

func _select_crop(state: SimulationState, field: BuildingState, data: Dictionary, plot_id: String = "", worker: DiscipleState = null) -> StringName:
    var eligible: Array[StringName] = []
    var economy := EconomySystem.new()
    var available_cash := economy.r24_available_cash(state)
    for crop_id in crop_registry.eligible_crop_ids(field.level):
        if SpiritCropRegistry.R24_ADVANCED_CROPS.has(str(crop_id)) and (not economy.r24_funded_jobs_enabled(state) or sx_v55_bulk_enabled(state) or (worker != null and not DiscipleRealmProgressV2.owns_v2_progression(worker))):
            continue
        var wage_cents := -1
        if worker != null and DiscipleRealmProgressV2.owns_v2_progression(worker):
            wage_cents = economy.r24_quote_cents(state,worker,PROF_HERBALISM,str(crop_registry.output_resource_id(crop_id)))
        var seed_cost := 0 if _r9_field_enabled(state,data,worker) and _r9_seed_count(data,str(crop_id)) > 0 else crop_registry.cost(crop_id)
        var v3_plan := _v3_material(state,crop_id)
        if not v3_plan.is_empty():
            if worker != null and not _v3_producer_ready(state,field,worker,PROF_HERBALISM,v3_plan):
                continue
            var adapter = load(V3_DATA_SCRIPT)
            var source := v3_field_qi(state)
            var prof := WorkforceSystem.new().profession_level_for_state(state,worker,PROF_HERBALISM) if worker != null else 0
            var env: Dictionary = adapter.field_cycle_environment(field,v3_plan,crop_id,plot_id,prof,worker.v3_herbalism_tool if worker != null else 0) if adapter != null else {}
            if source.is_empty() or env.is_empty() or int(source["stored"]) < int(env["qi"]):
                continue
            if worker != null and not _v3_mutation_admission(state,field,worker,crop_id,env):
                continue
            seed_cost = int(env["care"])
        if wage_cents >= 0 and (_r9_field_enabled(state,data,worker) or not v3_plan.is_empty()) and economy.live_labor_enabled(state,worker):
            wage_cents = 0
        var committed_cost := seed_cost+int((maxi(0,wage_cents)+99)/100)
        if available_cash >= committed_cost:
            eligible.append(crop_id)
    if eligible.is_empty():
        return &""

    # A tile's explicit crop wins over the general field policy. Insufficient
    # Stones leaves that particular tile idle instead of planting something else.
    var preferences: Dictionary = data.get("plot_crop_preferences",{})
    var chosen := StringName(preferences.get(plot_id,""))
    if chosen != &"":
        return chosen if eligible.has(chosen) else &""

    var mode := StringName(data.get("policy_mode", str(FIELD_POLICY_AUTO_DEMAND)))
    if mode == FIELD_POLICY_FIXED:
        var fixed_id := StringName(data.get("fixed_crop_id", ""))
        return fixed_id if eligible.has(fixed_id) else &""

    if mode == FIELD_POLICY_PRIORITY:
        var weights = data.get("priority_weights", {})
        if weights is Dictionary:
            var total := 0
            var weighted_ids: Array[StringName] = []
            for crop_id in eligible:
                var weight := maxi(int(weights.get(str(crop_id), 0)), 0)
                if weight > 0:
                    total += weight
                    weighted_ids.append(crop_id)
            if total > 0:
                weighted_ids.sort_custom(func(a: StringName, b: StringName) -> bool: return str(a) < str(b))
                var cursor := int(data.get("plant_sequence", 0)) % total
                var running := 0
                for crop_id in weighted_ids:
                    running += maxi(int(weights.get(str(crop_id), 0)), 0)
                    if cursor < running:
                        return crop_id

    # A player's fixed graded recipe needs real ingredients, not the stock
    # targets of the two legacy pills. AUTO_DEMAND may plant a missing crop
    # only after the actual alchemy hall unlock; FIXED and PRIORITY above
    # retain their complete precedence. No resource is granted here.
    if mode == FIELD_POLICY_AUTO_DEMAND and state.sect.p3_7_resources_enabled:
        var legacy_demand := SX01PillPolicy.active(state) \
            and bool(state.sect.sx01_pill_policy.get("auto_production", false)) \
            and str(state.sect.sx01_pill_policy.get("recipe_mode", "fixed")) == "demand"
        if not legacy_demand:
            var graded_hall := primary_building(state, TYPE_ALCHEMY_HALL)
            if graded_hall != null:
                var graded_recipe := StringName(graded_hall.production_state.get("recipe_id", ""))
                var graded_rule := MedicineCatalogueV2.recipe_definition(graded_recipe)
                if not graded_rule.is_empty() and graded_hall.level >= int(graded_rule.get("required_hall_level", 1)):
                    var exact := v3_alchemy_requirements(state,graded_hall)
                    var needed_crop := _select_missing_graded_recipe_crop(state,eligible,graded_recipe,exact,not exact.is_empty())
                    if needed_crop != &"":
                        return needed_crop

    # SX-01 only owns the existing AUTO_DEMAND route. Never override a
    # player's FIXED or PRIORITY field strategy, or mint crop outputs.
    if mode == FIELD_POLICY_AUTO_DEMAND and SX01PillPolicy.active(state) \
        and bool(state.sect.sx01_pill_policy.get("auto_production", false)) \
        and str(state.sect.sx01_pill_policy.get("recipe_mode", "fixed")) == "demand":
        var hall := primary_building(state, TYPE_ALCHEMY_HALL)
        if SX01PillPolicy.funded_demand_active(state):
            var funded := SX01PillPolicy.funded_demand_plan(state,hall,null,false)
            if funded.is_empty():
                return &""
            var exact := int(funded.get("unit_schema",0)) == 3
            return _select_missing_graded_recipe_crop(state,eligible,StringName(funded["recipe_id"]),funded.get("requirements_v3",{}) if exact else funded.get("requirements",{}),exact)
        var pill_plan := SX01PillPolicy.stock_plan(state, hall)
        var herb_needed := (int(pill_plan["deficit_hxd"]) * 3 + int(pill_plan["deficit_tqd"]) * 2) * (
            SX_V55_COMMON_SCALE if sx_v55_bulk_enabled(state) else 1)
        var grain_needed := int(pill_plan["deficit_tqd"])
        # Already-paid Alchemy jobs consumed their inputs at start, so we only
        # reserve future demand. Growing plots are pending, not stock.
        for existing_field in _buildings_of_type(state, TYPE_SPIRIT_FIELD):
            for raw_plot in spirit_field_plots(state, existing_field):
                if not (raw_plot is Dictionary) or str(raw_plot.get("status", "")) != str(PLOT_GROWING) or str(raw_plot.get("r9_phase","")) == "v3_project":
                    continue
                if str(raw_plot.get("crop_id", "")) == "thanh_linh_thao":
                    herb_needed -= int(raw_plot.get("routine_yield", 0))
                elif str(raw_plot.get("crop_id", "")) == "linh_coc":
                    grain_needed -= int(raw_plot.get("routine_yield", 0))
        herb_needed = maxi(0, herb_needed - warehouse.available_quantity(state, &"thanh_linh_thao"))
        grain_needed = maxi(0, grain_needed - warehouse.available_quantity(state, &"linh_coc"))
        var can_herb := eligible.has(&"thanh_linh_thao") and herb_needed > 0
        var can_grain := eligible.has(&"linh_coc") and grain_needed > 0
        if can_herb and can_grain:
            return &"thanh_linh_thao" if float(herb_needed) / 3.0 >= float(grain_needed) / 5.0 else &"linh_coc"
        if can_herb:
            return &"thanh_linh_thao"
        if can_grain:
            return &"linh_coc"
        return &""

    # AUTO_DEMAND must stop at the real stock target. Previously it
    # unconditionally chose a crop and drained Stones forever after storage
    # was full. Include growing output to avoid overplanting four parallel plots.
    var best := &""
    var best_score := 0.0
    for crop_id in eligible:
        var target := float(sx_v55_crop_stock_target(state,crop_id))
        var quantity := float(warehouse.quantity(state, crop_registry.output_resource_id(crop_id))) if state.sect.p3_7_resources_enabled else 0.0
        for field_item in _buildings_of_type(state,TYPE_SPIRIT_FIELD):
            for pending in _ensure_spirit_field_state(state,field_item).get("plots",[]):
                if pending is Dictionary and str(pending.get("status","")) == str(PLOT_GROWING) and str(pending.get("crop_id","")) == str(crop_id) and str(pending.get("r9_phase","")) not in ["propagate","v3_project"]:
                    quantity += float(pending.get("routine_yield",0))
        var score := (target - quantity) / maxf(target, 1.0)
        if score > best_score or (is_equal_approx(score,best_score) and best != &"" and str(crop_id) < str(best)):
            best_score = score
            best = crop_id
    return best

# Read-only planning from the actual chosen recipe, on-hand Warehouse
# stock and already-growing plots. Deficit/yield normalizes unlike crops;
# stable ID tie-break preserves deterministic Save/Reload behavior.
func _select_missing_graded_recipe_crop(state: SimulationState,
        eligible: Array[StringName], recipe_id: StringName, actual_requirements: Dictionary = {}, exact_v3: bool = false) -> StringName:
    var requirements := actual_requirements.duplicate(true) if not actual_requirements.is_empty() else sx_v55_common_requirements(state,AlchemyRecipeRegistry.new().inputs(recipe_id))
    var hall := primary_building(state,TYPE_ALCHEMY_HALL)
    if actual_requirements.is_empty() and hall != null and int(MedicineCatalogueV2.parse_recipe(recipe_id).get("realm",0)) >= 3:
        var quality := maxi(1,int(hall.production_state.get("v57_selected_quality",0)))
        var plan := MedicineCatalogueV2.r24_plan(recipe_id,quality)
        if not plan.is_empty():
            requirements = plan["inputs"]
    if requirements.is_empty():
        return &""
    var growing: Dictionary = {}
    for existing_field in _buildings_of_type(state, TYPE_SPIRIT_FIELD):
        for raw_plot in spirit_field_plots(state, existing_field):
            if not (raw_plot is Dictionary) or str(raw_plot.get("status", "")) != str(PLOT_GROWING) or str(raw_plot.get("r9_phase","")) == "v3_project":
                continue
            if str(raw_plot.get("r9_phase","")) == "propagate":
                continue
            var planted_id := StringName(raw_plot.get("crop_id", ""))
            if not crop_registry.has(planted_id):
                continue
            var output_id := str(crop_registry.output_resource_id(planted_id))
            var pending_lots := maxi(int(raw_plot.get("routine_yield",0)),0)
            if int(raw_plot.get("v3_grade_schema",0)) == 1:
                pending_lots = floori(float(pending_lots)*(0.8-0.42*float(raw_plot.get("v3_grade_score",0.0))))
            growing[output_id] = int(growing.get(output_id,0))+pending_lots*(100 if exact_v3 else 1)
    var selected: StringName = &""
    var best_deficit_per_yield := 0.0
    for crop_id in eligible:
        var resource_id := crop_registry.output_resource_id(crop_id)
        var needed := int(requirements.get(str(resource_id), 0))
        if needed <= 0:
            continue
        if bool(warehouse.rule(state,resource_id).get("locked",false)):
            continue
        var have := warehouse.v3_available_quantity(state,resource_id) if exact_v3 else warehouse.available_quantity(state,resource_id)
        var outstanding := maxi(0, needed - have - int(growing.get(str(resource_id), 0)))
        if outstanding <= 0:
            continue
        var authored := _v3_material(state,crop_id)
        var expected := int(authored.get("units",0)) if exact_v3 else crop_registry.base_yield(crop_id)
        var score := float(outstanding)/float(maxi(expected,1))
        if selected == &"" or score > best_deficit_per_yield or (is_equal_approx(score, best_deficit_per_yield) and str(crop_id) < str(selected)):
            selected = crop_id
            best_deficit_per_yield = score
    return selected

func _crop_affinity_factor(disciple: DiscipleState, crop_id: StringName) -> float:
    var affinity := crop_registry.affinity_elements(crop_id)
    if affinity.is_empty():
        return 1.0
    for raw_element in disciple.spiritual_root_elements:
        if affinity.has(str(raw_element)):
            return 1.05
    return 1.0

func _stable_plot_roll(seed_value: int, building_id: String, plot_id: String, started_tick: int) -> float:
    var text := "%d|%s|%s|%d" % [seed_value, building_id, plot_id, started_tick]
    var value := 17
    for index in range(text.length()):
        value = int((value * 131 + text.unicode_at(index)) % 2147483629)
    return float(value % 1000000) / 1000000.0

func _buildings_of_type(state: SimulationState, building_type: StringName) -> Array[BuildingState]:
    var result: Array[BuildingState] = []
    var ids: Array = state.buildings.keys()
    ids.sort()
    for raw_id in ids:
        var building = state.buildings[raw_id]
        if building is BuildingState and building.building_type == building_type:
            result.append(building)
    return result

func _building_for_disciple(state: SimulationState, building_type: StringName, disciple: DiscipleState) -> BuildingState:
    if disciple != null and disciple.worksite_building_id != &"":
        var assigned = state.buildings.get(str(disciple.worksite_building_id))
        if assigned is BuildingState and assigned.building_type == building_type:
            return assigned
        return null
    return primary_building(state, building_type)

func _deposit_resource(state: SimulationState, building: BuildingState, resource_id: String, quantity: int) -> bool:
    return _deposit_resources(state,building,{resource_id:quantity})

# Preflight all distinct stacks before committing any output. A mixed
# batch counts as one production event and never pays for partial delivery.
func _deposit_resources(state: SimulationState, building: BuildingState, outputs: Dictionary) -> bool:
    if outputs.is_empty():
        return false
    var total := 0
    for resource_id in outputs:
        var quantity := int(outputs[resource_id])
        if quantity <= 0:
            return false
        if state.sect.p3_7_resources_enabled and (not warehouse.registry.has(StringName(resource_id)) or quantity > WarehouseSystem.MAX_SAFE_STACK-warehouse.quantity(state,StringName(resource_id))):
            return false
        total += quantity
    for resource_id in outputs:
        var quantity := int(outputs[resource_id])
        if state.sect.p3_7_resources_enabled:
            if not warehouse.add(state,StringName(resource_id),quantity):
                push_error("BuildingSystem: preflighted output rejected")
                return false
        else:
            state.sect.forge_materials[resource_id] = int(state.sect.forge_materials.get(resource_id,0))+quantity
    building.metrics["production_batches"] = int(building.metrics.get("production_batches", 0)) + 1
    building.metrics["units_produced"] = int(building.metrics.get("units_produced", 0)) + total
    state.building_event_count += 1
    SectHallSystemV1.record_prestige(state, 1)
    if building.building_type == TYPE_ALCHEMY_HALL:
        SectHallSystemV1.record_office_event(state, SectHallSystemV1.OFFICE_ALCHEMIST, true)
    elif building.building_type in [TYPE_MINE, TYPE_LINH_FOREST, TYPE_SPIRIT_FIELD]:
        SectHallSystemV1.record_office_event(state, SectHallSystemV1.OFFICE_STEWARD, true)
    return true

func _resource_available(state: SimulationState, resource_id: StringName) -> int:
    if state.sect.p3_7_resources_enabled:
        return warehouse.available_quantity(state, resource_id)
    return maxi(int(state.sect.forge_materials.get(str(resource_id), 0)), 0)

func _consume_resources(state: SimulationState, requirements: Dictionary) -> bool:
    if state.sect.p3_7_resources_enabled:
        return warehouse.consume_requirements(state, requirements)
    var ids: Array = requirements.keys()
    ids.sort()
    for raw_id in ids:
        if int(state.sect.forge_materials.get(str(raw_id), 0)) < int(requirements[raw_id]):
            return false
    for raw_id in ids:
        var key := str(raw_id)
        var next := int(state.sect.forge_materials.get(key, 0)) - int(requirements[raw_id])
        if next <= 0:
            state.sect.forge_materials.erase(key)
        else:
            state.sect.forge_materials[key] = next
    return true

func _movement_speed(state: SimulationState, disciple: DiscipleState) -> float:
    # World/work movement is a canonical physical speed. Combat path style
    # controls positioning tactics, not how fast a disciple walks to a job.
    var movement_profile := {"move_speed": 2.7}
    movement_profile = equipment.apply_style_modifiers(state, disciple, movement_profile)
    return maxf(float(movement_profile.get("move_speed", 2.7)), 0.5)

func _haul_speed_multiplier(_disciple: DiscipleState) -> float:
    return 1.0

func _resource_job_duration(building: BuildingState) -> float:
    var base := float(definition_for(building).get("base_work_duration", 4.0))
    var facility_multiplier := maxf(0.50, 1.0 - float(maxi(building.level - 1, 0)) * 0.005)
    return maxf(base * facility_multiplier, 1.0)

func _resource_job_batch_units(building: BuildingState) -> int:
    var base := maxi(int(definition_for(building).get("base_batch_units", 2)), 1)
    return base + int(floor(float(building.level) / 10.0))

## Read-only canonical production preview for presentation. Simulation and UI
## share the same batch/duration rules; this does not reserve or grant stock.
func resource_job_work_duration(building: BuildingState) -> float:
    return _resource_job_duration(building)

func resource_job_batch_units(building: BuildingState) -> int:
    return _resource_job_batch_units(building)

# Keep old helper names for regression/debug compatibility.
func _mining_duration(mine: BuildingState) -> float:
    return _resource_job_duration(mine)

func _mining_batch_units(mine: BuildingState) -> int:
    return _resource_job_batch_units(mine)

func _milestone_component(building_type: StringName, target_level: int) -> String:
    var table = MILESTONE_COMPONENTS.get(str(building_type), {})
    if not (table is Dictionary):
        return ""
    return str(table.get(target_level, ""))

func _milestone_component_quantity(building_type: StringName, target_level: int) -> int:
    if building_type == TYPE_SPIRIT_FIELD and MILESTONE_LEVELS.has(target_level):
        return maxi(int(ceil(float(target_level) / 10.0)), 1)
    return 1
