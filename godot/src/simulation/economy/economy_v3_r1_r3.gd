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

static func crop_lots(material: Dictionary, field_level: int, roll: float, yield_factor: float = 1.0) -> int:
    var f := float(clampi(field_level,1,100)-1)/99.0
    var exact := float(material.get("units",0))/100.0*(1.0+f)*yield_factor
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


# Exactly one quality draw per harvested 100-unit lot, after bounty.
# The frozen score is normalized to 0..1; soil/tool/tech have no hidden default.
static func crop_score(profession: int, level: int, soil: float = 0.0, tool: float = 0.0, tech: float = 0.0) -> float:
    return 0.60*float(clampi(profession,0,100))/100.0+0.15*float(clampi(level,1,100)-1)/99.0+0.10*clampf(soil,0.0,1.0)+0.10*clampf(tool,0.0,1.0)+0.05*clampf(tech,0.0,1.0)

static func crop_grade_outputs(seed: int, job_id: String, crop_id: StringName, lots: int, score: float) -> Dictionary:
    if lots <= 0 or lots > 100000 or not is_finite(score) or score < 0.0 or score > 1.0 or ResourceRegistry.v3_crop_grade(crop_id) != 1 or job_id.is_empty():
        return {}
    var rng := RandomNumberGenerator.new()
    rng.seed = (str(seed)+":"+job_id+":v3-crop-grade").sha256_text().substr(0,8).hex_to_int()
    var a := 0.8-0.42*score
    var b := a+0.17+0.23*score
    var c := b+0.027+0.173*score
    var output: Dictionary = {}
    for i in range(lots):
        var draw := rng.randf()
        var grade := 1 if draw < a else (2 if draw < b else (3 if draw < c else 4))
        var key := str(ResourceRegistry.v3_crop_grade_id(crop_id,grade))
        output[key] = int(output.get(key,0))+100
    return output

static func crop_stock(state: SimulationState, crop_id: StringName, ignore_rules: bool = false) -> Dictionary:
    var wh := WarehouseSystem.new()
    var result: Dictionary = {}
    for grade in range(1,5):
        var id := ResourceRegistry.v3_crop_grade_id(crop_id,grade)
        if id != &"":
            result[str(id)] = wh.v3_available_quantity(state,id,ignore_rules)
    return result

# The optional premium mode is an explicit user choice, not an automatic
# profitability claim. Normal mode uses Q1 and preserves every high grade.
# Catalysts are allocated first at Q1; the base-herb allocation alone
# contributes to U and bonus B. Never satisfy a catalyst with a duplicate lot.
static func graded_medicine_plan(state: SimulationState, row: Dictionary, premium: bool) -> Dictionary:
    if row.is_empty():
        return {}
    var wh := WarehouseSystem.new()
    var full: Dictionary = merged_medicine_bom(row)
    var base_herbs: Dictionary = {}
    if not premium:
        for herb in row.get("primary_herbs",[])+row.get("aux_herbs",[]):
            base_herbs[str(herb)] = int(row["base_bom"].get(herb,0))
        return {"inputs_v3":full,"base_herbs":base_herbs}
    for herb in row.get("primary_herbs",[])+row.get("aux_herbs",[]):
        var key := str(herb)
        var remaining := int(row["base_bom"].get(key,0))
        if remaining <= 0:
            return {}
        full[key] = int(full[key])-remaining
        if full[key] == 0:
            full.erase(key)
        if ResourceRegistry.v3_crop_grade(StringName(key)) != 1:
            base_herbs[key] = remaining
            full[key] = int(full.get(key,0))+remaining
            continue
        for grade in [4,3,2,1]:
            var id := ResourceRegistry.v3_crop_grade_id(StringName(key),grade)
            var available := maxi(0,wh.v3_available_quantity(state,id)-int(full.get(str(id),0)))
            var taken := mini(remaining,available)
            if taken > 0:
                full[str(id)] = int(full.get(str(id),0))+taken
                base_herbs[str(id)] = taken
                remaining -= taken
            if remaining == 0:
                break
        # A read plan may report missing Q1, but cannot admit it.
        if remaining > 0:
            full[key] = int(full.get(key,0))+remaining
            base_herbs[key] = int(base_herbs.get(key,0))+remaining
    return {"inputs_v3":full,"base_herbs":base_herbs}

# Validate frozen allocations against exactly the source-authored BOM. This
# also protects old and new jobs across reload and rejects fabricated purity.
static func grade_profile(row: Dictionary, inputs: Dictionary, base_herbs: Dictionary) -> Dictionary:
    if row.is_empty() or inputs.is_empty() or base_herbs.is_empty():
        return {}
    var normalized: Dictionary = {}
    var base_normalized: Dictionary = {}
    var sums: Array = [[0.0,0.0,0],[0.0,0.0,0]]
    var primary: Array = row.get("primary_herbs",[])
    var aux: Array = row.get("aux_herbs",[])
    var bonuses := [0.0,0.05,0.10,0.20] if str(row["family"]) == "break" else [0.0,0.10,0.25,0.50]
    for id in inputs:
        if not WarehouseSystem.v3_integer(inputs[id],1,MAX_SAFE_STACK):
            return {}
        var grade := ResourceRegistry.v3_crop_grade(StringName(id))
        var base := str(ResourceRegistry.v3_crop_base(StringName(id))) if grade > 0 else str(id)
        normalized[base] = int(normalized.get(base,0))+int(inputs[id])
        # Any graded units must be assigned to base herbs, not catalysts.
        if grade > 1 and int(base_herbs.get(id,0)) != int(inputs[id]):
            return {}
    if not R24EarnedGear.persisted_values_match(normalized,merged_medicine_bom(row)):
        return {}
    for id in base_herbs:
        var n: Variant = base_herbs[id]
        if not WarehouseSystem.v3_integer(n,1,MAX_SAFE_STACK) or int(n) > int(inputs.get(id,0)):
            return {}
        var grade := maxi(1,ResourceRegistry.v3_crop_grade(StringName(id)))
        var base := str(ResourceRegistry.v3_crop_base(StringName(id))) if ResourceRegistry.v3_crop_grade(StringName(id)) > 0 else str(id)
        var group := 0 if primary.has(base) else (1 if aux.has(base) else -1)
        if group < 0:
            return {}
        base_normalized[base] = int(base_normalized.get(base,0))+int(n)
        sums[group][0] += float(n)*float(grade-1)/3.0
        sums[group][1] += float(n)*float(bonuses[grade-1])
        sums[group][2] += int(n)
    for herb in primary+aux:
        if int(base_normalized.get(str(herb),0)) != int(row["base_bom"].get(herb,0)):
            return {}
    var purity := 0.0
    var bonus := 0.0
    for group in range(2):
        var n := int(sums[group][2])
        if n <= 0:
            continue
        var weight := 1.0 if int(sums[1-group][2]) == 0 else (0.7 if group == 0 else 0.3)
        purity += weight*float(sums[group][0])/float(n)
        bonus += weight*float(sums[group][1])/float(n)
    return {"purity":clampf(purity,0.0,1.0),"bonus":clampf(bonus,0.0,0.5)}

static func graded_medicine_mix(seed: int, job_id: String, count: int, target: int, factor: float, profile: Dictionary) -> Array:
    if profile.is_empty() or count <= 0 or count > 1000000 or target < 1 or target > 4 or not is_finite(factor) or factor < 0.75 or factor > 2.5:
        return []
    var rng := RandomNumberGenerator.new()
    rng.seed = (str(seed)+":"+job_id+":v3-graded-medicine").sha256_text().substr(0,8).hex_to_int()
    var expected := float(count)*(1.0+float(profile["bonus"]))
    var n := floori(expected)
    if rng.randf() < expected-float(n):
        n += 1
    var chance := 1.0-(0.2/factor)*(1.0-0.85*float(profile["purity"])) if target > 1 else 1.0
    var mix: Array = [0,0,0,0]
    for i in range(n):
        var grade := target if target == 1 or rng.randf() < chance else target-1
        mix[grade-1] = int(mix[grade-1])+1
    return mix


# Batch07: source and environment contracts. The single intake is attached
# to the existing primary Field, recorded in the existing Main Hall state.
# This is a simulation infrastructure intake, not a new mapped leyline POI.
const FIELD_TECHNIQUES := ["normal","thuc_sinh","duong_linh","phong_thu","di_bien"]
const FIELD_SOURCE_KEY := "v3_field_qi_source"
const FIELD_ENV_KEY := "v3_plot_environment"

static func field_qi_snapshot(state: SimulationState, hall: BuildingState, intake: BuildingState) -> Dictionary:
    if state == null or hall == null or intake == null or hall.building_type != BuildingSystem.TYPE_MAIN_HALL or intake.building_type != BuildingSystem.TYPE_SPIRIT_FIELD:
        return {}
    if hall.status != BuildingSystem.STATUS_ACTIVE or intake.status != BuildingSystem.STATUS_ACTIVE:
        return {}
    var raw: Variant = hall.production_state.get(FIELD_SOURCE_KEY,{})
    if not raw is Dictionary:
        return {}
    if raw.is_empty():
        if state.sect.economy_a_receipts.has("v3-qi:intake:"+str(intake.id)):
            return {} # Never reset a previously commissioned source.
        # Initial source is part of an existing commissioned founding Field.
        # No second source for an annex and no item/currency grant.
        return {"schema":1,"site_id":str(intake.id),"branches":0,"flow":8000,"capacity":32000,"stored":32000,"tick":state.tick}
    if int(raw.get("schema",0)) != 1 or str(raw.get("site_id","")) != str(intake.id):
        return {}
    var branches := int(raw.get("branches",-1))
    var flow := 8000+4000*branches
    var capacity := 4*flow
    if branches < 0 or branches > 2 or int(raw.get("flow",0)) != flow or int(raw.get("capacity",0)) != capacity or not WarehouseSystem.v3_integer(raw.get("stored",-1),0,capacity) or not WarehouseSystem.v3_integer(raw.get("tick",-1),0,state.tick):
        return {}
    var result: Dictionary = raw.duplicate(true)
    # Bound elapsed before multiplication: at most four minutes to refill.
    result["stored"] = mini(capacity,int(raw["stored"])+mini(4,state.tick-int(raw["tick"]))*flow)
    result["tick"] = state.tick
    return result

static func field_soil_plan(crop: StringName, target: int, element: String, reattune: bool = false) -> Dictionary:
    if ResourceRegistry.v3_crop_grade(crop) != 1 or target < 1 or target > 3 or not SpiritCropRegistry.new().affinity_elements(crop).has(element):
        return {}
    var late := target == 3
    var wood := "forest_r02_wood" if late else "linh_moc"
    var ore := "huyen_thiet" if late else "thanh_thiet"
    var exact := {wood:100*target,ore:100*target,str(crop):100*target}
    if late:
        exact["refined:"+ore] = 100
    if reattune:
        for id in exact:
            exact[id] = ceili(float(exact[id])*0.5)
    return {"target":target,"element":element,"crop":str(crop),"inputs_v3":exact,"cost":5*target if reattune else 10*target,"work":30*target if reattune else 60*target,"minutes":ceili(1.5*target) if reattune else 3*target,"facility":int([1,4,7][target-1]),"profession":int([0,5,10][target-1]),"prep":2 if late else 1}

static func field_branch_plan(target: int) -> Dictionary:
    if target == 1:
        return {"target":1,"inputs_v3":{"linh_moc":500,"thanh_thiet":500},"cost":100,"work":240,"minutes":8,"facility":4,"profession":0,"prep":1}
    if target == 2:
        return {"target":2,"inputs_v3":{"forest_r02_wood":700,"huyen_thiet":700},"cost":150,"work":360,"minutes":12,"facility":7,"profession":0,"prep":2}
    return {}

static func field_cycle_environment(field: BuildingState, crop: Dictionary, crop_id: StringName, plot_id: String, profession: int, tool_grade: int = 0) -> Dictionary:
    var raw: Dictionary = field.production_state.get(FIELD_ENV_KEY,{}).get(plot_id,{})
    var soil := clampi(int(raw.get("soil",0)),0,3)
    var compatible := SpiritCropRegistry.new().affinity_elements(crop_id).has(str(raw.get("element","")))
    var soil_factor := float([0.0,0.35,0.7,1.0][soil]) if compatible else 0.0
    var technique := str(raw.get("technique","normal"))
    if not FIELD_TECHNIQUES.has(technique):
        return {}
    var growth_factor := 0.9 if technique == "thuc_sinh" else (1.1 if technique == "duong_linh" else (1.25 if technique == "di_bien" else 1.0))
    var yield_factor := 1.1 if technique == "phong_thu" else (0.8 if technique == "di_bien" else 1.0)
    var qi_factor := 1.25 if technique in ["thuc_sinh","phong_thu"] else 1.0
    var care_factor := 1.25 if technique == "phong_thu" else 1.0
    var f := float(clampi(field.level,1,100)-1)/99.0
    var tool := float([0.0,0.35,0.7,1.0][clampi(tool_grade,0,3)])
    var growth := maxi(1,ceili((float(crop["cycle_minutes"])-2.0)*growth_factor/(1.0+0.5*f)))
    # Current minute scheduler has one tick for sowing and one for harvest.
    # Reserve the actual admitted cycle, not a hypothetical faster cycle.
    var cycle := growth+2
    var tier := maxi(1,int(crop.get("first_realm",1)))
    var qi := ceili(float(cycle)*(1.0+0.25*float(tier-1))*qi_factor)*1000
    return {"schema":1,"soil":soil,"element":str(raw.get("element","")),"technique":technique,"tool_grade":tool_grade,
        "growth_ticks":growth,"yield_factor":yield_factor,"care":ceili(float(crop["external_seed_or_care_cost_CT"])*care_factor),
        "qi":qi,"grade_score":crop_score(profession,field.level,soil_factor,tool,1.0 if technique == "duong_linh" else 0.0)}


static func field_tool_plan(id: StringName) -> Dictionary:
    var grade := ResourceRegistry.v3_field_tool_grade(id)
    if grade < 1 or grade > 3:
        return {}
    var exact: Dictionary = [{"linh_moc":100,"thanh_thiet":200},{"forest_r02_wood":100,"huyen_thiet":200},{"forest_r02_wood":200,"huyen_thiet":300,"refined:huyen_thiet":100}][grade-1]
    return {"output_id":str(id),"inputs_v3":exact,"output_v3":1,"standard_work":int([120,150,180][grade-1]),"cycle_minutes":int([4,5,6][grade-1]),"facility_level":int([1,4,7][grade-1]),"profession_min":int([0,2,5][grade-1]),"prep_realm":2 if grade == 3 else 1}

static func field_active_speed(profession: int, tool: int) -> float:
    return minf(2.1,(1.0+0.8*float(clampi(profession,0,100))/100.0)*(1.0+float([0.0,0.10,0.18,0.25][clampi(tool,0,3)])))

# Active seconds are frozen standard work for pay. Only occupancy changes.
# A short operation still occupies at least one tick of the current scheduler.
static func field_duration(base_minutes: int, standard_seconds: int, profession: int, tool: int) -> int:
    var active := mini(base_minutes*60,standard_seconds)
    var passive := maxi(0,base_minutes*60-active)
    return maxi(1,ceili((float(passive)+float(active)/field_active_speed(profession,tool))/60.0))


const SPECIAL_FIELD_PLAN_VERSION := 2

# Unversioned admitted work keeps v1; new work uses v2.
static func special_field_plan(id: StringName, version: int = SPECIAL_FIELD_PLAN_VERSION) -> Dictionary:
    if version not in [1,2]:
        return {}
    var spec: Dictionary = ResourceRegistry.V3_SPECIAL_HERBS.get(str(id),{})
    if spec.is_empty():
        return {}
    var base := StringName(spec["base"])
    var ordinary := material_plan(base)
    if ordinary.is_empty():
        return {}
    var realm_rank := int(spec["realm"])
    var gate := maxi(int(ordinary["facility_level"]),int(SpiritCropRegistry.new().definition(base)["required_field_level"]))
    if str(spec["type"]) == "mutation":
        return {"id":str(id),"base":str(base),"type":"mutation","plan_version":version,"realm":realm_rank,"facility":gate+4,"profession":int(ordinary["profession_min"])+10,"prep":int(ordinary["prep_realm"]),
            "maturity":maxi(1,ceili(float(ordinary["cycle_minutes"])*1.5)-2),"interval":0,"cap":1,"yield":int(ordinary["units"])/2,"plant_work":int(ordinary["standard_work"])/2,"harvest_work":int(ordinary["standard_work"])-int(ordinary["standard_work"])/2,"care":int(ordinary["external_seed_or_care_cost_CT"]),"harvest_cost":0}
    var values: Dictionary = {
        "thanh_linh_qua":{"facility":4,"profession":5,"prep":1,"maturity":30,"interval":10,"cap":5,"yield":600,"plant_work":60,"harvest_work":20,"care":30,"harvest_cost":10},
        "tu_van_linh_diep":{"facility":10,"profession":10,"prep":1,"maturity":60,"interval":20,"cap":5,"yield":800,"plant_work":90,"harvest_work":25,"care":50,"harvest_cost":15},
        "huyen_can":{"facility":10,"profession":15,"prep":2,"maturity":120,"interval":0,"cap":1,"yield":3000,"plant_work":120,"harvest_work":60,"care":90,"harvest_cost":0}
    }.get(str(id),{})
    if values.is_empty():
        return {}
    var result := values.duplicate(true)
    if version == 2:
        # Lower work/care in exchange for long plot occupancy, no extra output.
        var revised: Dictionary = {
            "thanh_linh_qua":{"plant_work":30,"harvest_work":8,"care":20,"harvest_cost":5,"rejuvenate_work":25,"rejuvenate_minutes":1},
            "tu_van_linh_diep":{"plant_work":45,"harvest_work":16,"care":35,"harvest_cost":8,"rejuvenate_work":35,"rejuvenate_minutes":1},
            "huyen_can":{"plant_work":60,"harvest_work":40,"care":55,"harvest_cost":0}
        }.get(str(id),{})
        result.merge(revised,true)
    result["plan_version"] = version
    result["id"] = str(id)
    result["base"] = str(base)
    result["type"] = "perennial"
    result["realm"] = realm_rank
    result["facility"] = maxi(gate,int(values["facility"]))
    return result

static func mutation_for_base(base: StringName) -> StringName:
    for id in ResourceRegistry.V3_SPECIAL_HERBS:
        var spec: Dictionary = ResourceRegistry.V3_SPECIAL_HERBS[id]
        if str(spec["type"]) == "mutation" and str(spec["base"]) == str(base):
            return StringName(id)
    return &""

# Transform only the exact authorized alternate BOM. No other row, catalyst,
# protected gate or potency changes. Base herb groups retain the same weight.
static func special_medicine_row(row: Dictionary, special: StringName) -> Dictionary:
    if row.is_empty() or special == &"":
        return {}
    var id := str(special)
    var plan := special_field_plan(special)
    if plan.is_empty():
        return {}
    var family := str(row.get("family",""))
    var realm_rank := int(row.get("realm",0))
    var quality := int(row.get("quality",0))
    var base := str(plan["base"])
    var catalyst := ""
    var reduction := 0
    if id == "ngoc_linh_thao" and family == "heal" and realm_rank in [1,2,3] and quality in [3,4]:
        catalyst = "refined:thanh_thiet" if realm_rank == 1 else "refined:huyen_thiet"
        reduction = 50
    elif id == "ngoc_tuy_linh_coc" and family == "tuvi" and realm_rank in [1,2,3] and quality in [3,4]:
        catalyst = "refined:thanh_thiet" if realm_rank == 1 else "refined:huyen_thiet"
        reduction = 50
    elif id == "tu_kim_linh_thao" and family == "tuvi" and realm_rank in [2,3] and quality in [2,3,4]:
        catalyst = "tu_van_thao"
        reduction = 100
    elif id == "thanh_linh_qua" and family == "heal" and realm_rank == 1:
        pass
    elif id == "tu_van_linh_diep" and family in ["heal","tuvi"] and realm_rank in [2,3]:
        pass
    elif id == "huyen_can" and family == "body" and realm_rank == 3:
        pass
    else:
        return {}
    var result := row.duplicate(true)
    var bom: Dictionary = result["base_bom"]
    var catalysts: Dictionary = result["catalysts"]
    if int(bom.get(base,0)) < 100 or (reduction > 0 and int(catalysts.get(catalyst,0)) < reduction):
        return {}
    bom[base] = int(bom[base])-100
    bom[id] = 100
    var group := "primary_herbs" if result["primary_herbs"].has(base) else "aux_herbs"
    if not result[group].has(base):
        return {}
    if int(bom[base]) == 0:
        bom.erase(base)
        result[group].erase(base)
    result[group].append(id)
    if reduction > 0:
        catalysts[catalyst] = int(catalysts[catalyst])-reduction
        if int(catalysts[catalyst]) == 0:
            catalysts.erase(catalyst)
    result["special_ingredient"] = id
    return result
