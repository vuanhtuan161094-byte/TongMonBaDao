extends RefCounted
## V3 R1-R3 data/plan helpers. Actual writes remain in the canonical building,
## Warehouse and economy systems. New jobs freeze their unit version; no
## reinterpretation of already admitted work or combat effects.
const ROOT := "res://data/economy/v3_r1_r3/"
const SCALE := WarehouseSystem.V3_BULK_SCALE
const MAX_SAFE_STACK := WarehouseSystem.MAX_SAFE_STACK
const BULK_IDS := WarehouseSystem.V3_BULK_IDS
const DISCRETE_IDS := WarehouseSystem.V3_DISCRETE_IDS
const TABLE_COUNTS := {
    "materials":11,"medicine":48,"gear":327,"loot":12,"body":3,
    "realms":3,"facilities":100,"professions":101
}
static var _tables: Dictionary = {}

static func table(name: String) -> Array:
    if not TABLE_COUNTS.has(name):
        return []
    if not _tables.has(name):
        var file := FileAccess.open(ROOT + name + ".json", FileAccess.READ)
        if file == null:
            return []
        var value: Variant = JSON.parse_string(file.get_as_text())
        if not value is Array or value.size() != int(TABLE_COUNTS[name]):
            return []
        _tables[name] = value
    var rows: Array = _tables[name]
    return rows.duplicate(true)

static func find_row(table_name: String, id: String) -> Dictionary:
    for row in table(table_name):
        if row is Dictionary and str(row.get("id","")) == id:
            return row
    return {}

static func medicine_plan(recipe_id: StringName, quality: int) -> Dictionary:
    if quality < 1 or quality > 4:
        return {}
    return find_row("medicine","%s:q%d" % [str(recipe_id),quality])

static func gear_plan(template_id: String, quality: int) -> Dictionary:
    if quality < 1 or quality > 6:
        return {}
    var template := find_row("gear",template_id)
    if template.is_empty():
        return {}
    var variants: Array = template.get("grade_variants",[])
    if variants.size() != 6:
        return {}
    return variants[quality-1].duplicate(true)

static func merged_medicine_bom(plan: Dictionary) -> Dictionary:
    if plan.is_empty():
        return {}
    var bom: Dictionary = plan.get("base_bom",{}).duplicate(true)
    var catalysts: Dictionary = plan.get("catalysts",{})
    for id in catalysts:
        bom[id] = int(bom.get(id,0)) + int(catalysts[id])
    return bom

# Translate only exactly representable quantities in the OLD Warehouse.
# A fractional legacy unit, unresolved selector or refined ID is never silently
# rounded, substituted, or treated as an ordinary material.
static func legacy_requirements(bom: Dictionary) -> Dictionary:
    if bom.is_empty():
        return {"ok":false,"reason":"empty_candidate_bom"}
    var legacy: Dictionary = {}
    var blocked: Dictionary = {}
    var ids: Array = bom.keys()
    ids.sort()
    for raw_id in ids:
        var id := str(raw_id)
        var amount: Variant = bom[raw_id]
        if not (amount is int or amount is float) or amount <= 0 or amount > MAX_SAFE_STACK or amount != int(amount):
            blocked[id] = "invalid_quantity"
            continue
        var n := int(amount)
        if BULK_IDS.has(id):
            if n % SCALE != 0:
                blocked[id] = "requires_exact_bulk_unit_migration"
            else:
                legacy[id] = int(n / SCALE)
        elif DISCRETE_IDS.has(id):
            legacy[id] = n
        elif id.begins_with("refined:"):
            blocked[id] = "refined_registry_and_processing_required"
        elif id.begins_with("choice:"):
            blocked[id] = "resolve_real_earned_alternative"
        elif id.begins_with("HOLD:"):
            blocked[id] = "approved_rare_source_required"
        else:
            blocked[id] = "unmapped_material"
    return {"ok":blocked.is_empty(),"legacy_requirements":legacy,
        "blocked":blocked,"reason":"" if blocked.is_empty() else "candidate_unit_or_source_blocked"}

# Current real Warehouse read, including reservations. Does not reserve, debit,
# grant or move inventory. A quote is not permission to activate V3.
static func preflight_legacy_warehouse(state: SimulationState, bom: Dictionary) -> Dictionary:
    var conversion := legacy_requirements(bom)
    if state == null or not state.sect.p3_7_resources_enabled:
        conversion["ok"] = false
        conversion["reason"] = "warehouse_authority_unavailable"
        conversion["activation_allowed"] = false
        return conversion
    var warehouse := WarehouseSystem.new()
    var registry := ResourceRegistry.new()
    var missing: Dictionary = {}
    var unavailable: Dictionary = {}
    var requirements: Dictionary = conversion.get("legacy_requirements",{})
    for raw_id in requirements:
        var id := StringName(str(raw_id))
        if not registry.has(id):
            unavailable[str(id)] = "unregistered_resource"
            continue
        var needed := int(requirements[raw_id])
        var available := warehouse.available_quantity(state,id)
        if available < needed:
            missing[str(id)] = needed - available
    conversion["missing_legacy"] = missing
    conversion["unregistered"] = unavailable
    conversion["ok"] = bool(conversion.get("ok",false)) and missing.is_empty() and unavailable.is_empty()
    conversion["activation_allowed"] = false
    if not bool(conversion["ok"]) and str(conversion.get("reason","")).is_empty():
        conversion["reason"] = "legacy_stock_or_source_missing"
    return conversion

# Pure migration calculation for a single registered bulk quantity. The caller
# must eventually coordinate ALL stock, reservations, old jobs, quote scales
# and receipts in one Save transaction; this method is not a migration itself.
static func rebase_bulk_quantity(id: String, old_quantity: int) -> Dictionary:
    if old_quantity < 0 or old_quantity > MAX_SAFE_STACK:
        return {"ok":false,"reason":"invalid_old_quantity"}
    if DISCRETE_IDS.has(id):
        return {"ok":true,"quantity":old_quantity,"scale":1}
    if not BULK_IDS.has(id):
        return {"ok":false,"reason":"unmapped_material"}
    if old_quantity > int(MAX_SAFE_STACK / SCALE):
        return {"ok":false,"reason":"bulk_stack_overflow"}
    return {"ok":true,"quantity":old_quantity*SCALE,"scale":SCALE}

# Exact canonical Warehouse view; stock presence is not a commissioned source.
static func preflight_v3_warehouse(state: SimulationState, bom: Dictionary) -> Dictionary:
    var result := {"ok":false,"activation_allowed":false,"requirements_v3":bom.duplicate(true),"missing_v3":{},"blocked":{}}
    if state == null or not state.sect.p3_7_resources_enabled or bom.is_empty():
        result["reason"] = "warehouse_authority_unavailable_or_empty"
        return result
    var warehouse := WarehouseSystem.new()
    var resources := ResourceRegistry.new()
    for raw_id in bom:
        var key := str(raw_id)
        var id := StringName(key)
        var raw: Variant = bom[raw_id]
        if not WarehouseSystem.v3_integer(raw,1,MAX_SAFE_STACK):
            result["blocked"][key] = "invalid_quantity"
        elif WarehouseSystem.v3_unit_scale(id) == 0:
            result["blocked"][key] = "unmapped_or_unresolved_material"
        elif not resources.has(id):
            result["blocked"][key] = "unregistered_resource"
        elif warehouse.v3_available_quantity(state,id) < int(raw):
            result["missing_v3"][key] = int(raw)-warehouse.v3_available_quantity(state,id)
    result["ok"] = result["blocked"].is_empty() and result["missing_v3"].is_empty() and warehouse.can_consume_v3_requirements(state,bom)
    result["reason"] = "" if bool(result["ok"]) else "v3_stock_or_source_blocked"
    return result

const POLICY_KEY := "economy_v3_r1_r3"
static var _material_index: Dictionary = {}
static var _medicine_index: Dictionary = {}

# No new economy, separate wallet or alternate scheduler. Only a real live
# state which already owns the normal funded-work contract can opt in.
static func enabled(state: SimulationState) -> bool:
    return state != null and state.sect.economy_a_enabled and state.sect.p3_7_resources_enabled \
        and bool(state.sect.economy_a_policy.get(POLICY_KEY,false)) \
        and bool(state.sect.economy_a_policy.get("r24_funded_jobs",false)) \
        and not bool(state.sect.economy_a_policy.get("sx_v55_bulk_production",false))

static func material_plan(id: StringName) -> Dictionary:
    if _material_index.is_empty():
        for row in table("materials"):
            _material_index[str(row["id"])] = row
    return Dictionary(_material_index.get(str(id),{})).duplicate(true)

static func recipe_plan(id: StringName, quality: int) -> Dictionary:
    if _medicine_index.is_empty():
        for row in table("medicine"):
            _medicine_index[str(row["id"])] = row
    return Dictionary(_medicine_index.get("%s:q%d" % [str(id),quality],{})).duplicate(true)

# Legacy read-model demand cover only, NOT a material debit or paid BOM.
# The exact versioned quantities stay in requirements_v3.
static func whole_lot_cover(bom: Dictionary) -> Dictionary:
    var cover: Dictionary = {}
    for key in bom:
        var scale := WarehouseSystem.v3_unit_scale(StringName(key))
        if scale <= 0 or not WarehouseSystem.v3_integer(bom[key],1,MAX_SAFE_STACK):
            return {}
        @warning_ignore("integer_division")
        cover[str(key)] = (int(bom[key])+scale-1)/scale
    return cover

static func extraction_snapshot(site: BuildingState, material: Dictionary, tick: int, old_spec: Dictionary) -> Dictionary:
    if site == null or material.is_empty() or not str(material.get("family","")) in ["wood","ore"]:
        return {}
    var key := str(material["id"])
    var level_factor := float(clampi(site.level,1,100)-1)/99.0
    var batch := int(material["units"])
    var capacity := batch*(6+floori(6.0*level_factor))
    var interval := maxi(1,ceili(float(material["regrow_minutes_per_batch"])/(1.0+0.5*level_factor)))
    var raw: Dictionary = site.production_state.get("r8_source_nodes",{}).get(key,{})
    var stock := capacity
    var last := tick
    if not raw.is_empty():
        var old_tick := int(raw.get("last_regrow_tick",tick))
        if old_tick < 0 or old_tick > tick:
            return {}
        if int(raw.get("schema",0)) == 3:
            if not WarehouseSystem.v3_integer(raw.get("stock_v3",-1),0,MAX_SAFE_STACK):
                return {}
            stock = mini(capacity,int(raw["stock_v3"]))
            last = old_tick
            @warning_ignore("integer_division")
            var steps: int = (tick-last)/interval
            stock = mini(capacity,stock+steps*batch)
            last += steps*interval
        elif int(raw.get("schema",0)) == 0 and not old_spec.is_empty():
            # Migrate the existing physical node, never reset a depleted one.
            if not WarehouseSystem.v3_integer(raw.get("stock",-1),0,int(old_spec["capacity"])):
                return {}
            @warning_ignore("integer_division")
            var old_steps: int = (tick-old_tick)/int(old_spec["interval"])
            var old_stock := mini(int(old_spec["capacity"]),int(raw["stock"])+old_steps*int(old_spec["regrow"]))
            stock = mini(capacity,old_stock*SCALE)
            last = tick
        else:
            return {}
    @warning_ignore("integer_division")
    var whole: int = stock/SCALE
    return {"schema":3,"stock_v3":stock,"stock":whole,"capacity_v3":capacity,
        "batch_v3":batch,"regrow_ticks":interval,"last_regrow_tick":last}

static func crop_lots(material: Dictionary, field_level: int, roll: float) -> int:
    var f := float(clampi(field_level,1,100)-1)/99.0
    var exact := float(material.get("units",0))/100.0*(1.0+f)
    var n := floori(exact)
    return maxi(1,n+(1 if roll < exact-float(n) else 0))

static func crop_bounty(profession_level: int, roll: float) -> int:
    var p := float(clampi(profession_level,0,100))/100.0
    var a := 0.942-0.05*p
    var b := a+0.048+0.04*p
    var c := b+0.008+0.01*p
    return 1 if roll < a else (2 if roll < b else (3 if roll < c else 4))

# No free promotion beyond the paid target. Source-grade purity is not yet
# present in the canonical stock; use the source design's all-Q1 case (U=0).
# The frozen schema distinguishes this from historical V5.7 promotion rolls.
static func medicine_mix(seed: int, job_id: String, count: int, target: int, factor: float) -> Array:
    if count <= 0 or count > 1000000 or target < 1 or target > 4 or not is_finite(factor) or factor < 0.75 or factor > 2.5:
        return []
    var mix: Array = [0,0,0,0]
    var rng := RandomNumberGenerator.new()
    rng.seed = (str(seed)+":"+job_id+":v3-medicine").sha256_text().substr(0,8).hex_to_int()
    for index in range(count):
        var grade := target
        if target > 1 and rng.randf() < 0.20/factor:
            grade -= 1
        mix[grade-1] = int(mix[grade-1])+1
    return mix

static var _gear_index: Dictionary = {}

static func refinement_plan(id: StringName) -> Dictionary:
    var base := ResourceRegistry.v3_refined_base(id)
    if base.is_empty():
        return {}
    var row := material_plan(StringName(base))
    if row.is_empty() or str(row["family"]) not in ["wood","ore"]:
        return {}
    return {"output_id":str(id),"inputs_v3":{base:200},"output_v3":100,
        "standard_work":30,"cycle_minutes":2,"facility_level":int(row["facility_level"]),
        "profession_min":int(row["profession_min"]),"prep_realm":int(row["prep_realm"])}

static func whole_lot_floor(bom: Dictionary) -> Dictionary:
    var result: Dictionary = {}
    for key in bom:
        var scale := WarehouseSystem.v3_unit_scale(StringName(key))
        if scale > 0:
            @warning_ignore("integer_division")
            var whole: int = int(bom[key])/scale
            if whole > 0:
                result[str(key)] = whole
    return result

static func gear_row(id: String) -> Dictionary:
    if _gear_index.is_empty():
        for row in table("gear"):
            _gear_index[str(row["id"])] = row
    return Dictionary(_gear_index.get(id,{})).duplicate(true)

# Resolve the documented R2 hide choice to ONE real material. Never treat
# a selector as inventory or combine protected reserve with available stock.
static func resolve_gear_bom(state: SimulationState, raw: Dictionary) -> Dictionary:
    var result := raw.duplicate(true)
    var wh := WarehouseSystem.new()
    for key in raw:
        var id := str(key)
        if id.begins_with("HOLD:"):
            return {}
        if id == "choice:r02_hung_bi|r02_xa_lan":
            var amount := int(raw[key])
            var a := wh.v3_available_quantity(state,&"r02_hung_bi")
            var b := wh.v3_available_quantity(state,&"r02_xa_lan")
            var chosen := "r02_hung_bi" if a >= b else "r02_xa_lan"
            result.erase(key)
            result[chosen] = int(result.get(chosen,0))+amount
        elif WarehouseSystem.v3_unit_scale(StringName(id)) == 0:
            return {}
    return result

# Explicit paid grade, existing template identity/effects retained. The
# source supplies grade BOMs, not a new forge probability table. Do not
# award a more expensive grade on a cheaper BOM. Q5/Q6 remain HOLD.
static func gear_admission(state: SimulationState, id: String, quality: int, alternative: bool = false) -> Dictionary:
    var row := gear_row(id)
    if row.is_empty() or quality < 1 or quality > 4:
        return {}
    var variant: Dictionary = row["grade_variants"][quality-1].duplicate(true)
    var raw: Dictionary = variant["bom"].duplicate(true)
    if alternative and quality == 1 and row.get("Q1_alternative_without_animal") is Dictionary:
        var alt: Dictionary = row["Q1_alternative_without_animal"]
        raw = alt["bom"].duplicate(true)
        variant["cycle_minutes"] = int(alt["cycle_minutes"])
        variant["standard_work"] = int(alt["standard_work"])
    elif quality == 4:
        # Use the authored deterministic refinement route for Q4. No
        # protected gate core/essence is spent on optional gear.
        var alt: Variant = variant.get("alternate_Q4_without_essence")
        if not alt is Dictionary or alt.is_empty():
            return {}
        raw = alt.duplicate(true)
    var exact := resolve_gear_bom(state,raw)
    if exact.is_empty() or whole_lot_cover(exact).is_empty():
        return {}
    variant["inputs_v3"] = exact
    variant["source_bom"] = raw
    variant["prep_realm"] = maxi(1,int(row["realm"])-1)
    variant["realm"] = int(row["realm"])
    variant["fiber_alternative"] = alternative
    return variant

# Validate a frozen exact craft against source BOMs, including a resolved
# R2 selector, without reselecting stock on completion/reload.
static func frozen_gear_matches(job: Dictionary) -> bool:
    var id := str(job.get("template_id",""))
    var row := gear_row(id)
    var q := int(job.get("v3_grade",0))
    if row.is_empty() or q < 1 or q > 4:
        return false
    var variant: Dictionary = row["grade_variants"][q-1]
    var expected: Dictionary = variant["bom"].duplicate(true)
    var work := int(variant["standard_work"])
    if q == 1 and bool(job.get("v3_fiber_alternative",false)):
        var alt: Variant = row.get("Q1_alternative_without_animal")
        if not alt is Dictionary:
            return false
        expected = alt["bom"].duplicate(true)
        work = int(alt["standard_work"])
    elif q == 4:
        expected = variant["alternate_Q4_without_essence"].duplicate(true)
    var actual: Dictionary = job.get("inputs_v3",{})
    const CHOICE := "choice:r02_hung_bi|r02_xa_lan"
    if expected.has(CHOICE):
        var amount := int(expected[CHOICE])
        expected.erase(CHOICE)
        var chosen := "r02_hung_bi" if actual.has("r02_hung_bi") else "r02_xa_lan"
        expected[chosen] = int(expected.get(chosen,0))+amount
    return int(job.get("unit_schema",0)) == 3 and R24EarnedGear.persisted_values_match(actual,expected) and int(job.get("labor_contract",{}).get("seconds",-1)) == work
