class_name WarehouseSystem
extends RefCounted

const MAX_SAFE_STACK := 9000000000000000

# V3 fixed-point view of the ONE Warehouse. Whole legacy lots stay in
# warehouse_resources; the 0..99 remainder is part of the same stock.
# Old transactions, gates, prices and settled receipts use whole lots.
const V3_BULK_SCALE := 100
const V3_BULK_IDS := [
    "thanh_linh_thao","linh_coc","tu_van_thao","linh_moc","forest_r01_wood2",
    "forest_r02_wood","forest_r02_wood2","thanh_thiet","ore_r01_c2","ore_r02_c2",
    "huyen_thiet","tinh_lang_bi","r02_hung_bi","r02_xa_lan","tmb.monster.material.r03.bone"
]
const V3_DISCRETE_IDS := ["yeu_dan","r02_tinh_hoa","tmb.monster.material.r03.essence"]

static func v3_unit_scale(resource_id: StringName) -> int:
    if V3_BULK_IDS.has(str(resource_id)) or ResourceRegistry.V3_SPECIAL_HERBS.has(str(resource_id)) or ResourceRegistry.v3_crop_grade(resource_id) > 1 or not ResourceRegistry.v3_refined_base(resource_id).is_empty():
        return V3_BULK_SCALE
    if V3_DISCRETE_IDS.has(str(resource_id)) or ResourceRegistry.v3_field_tool_grade(resource_id) > 0:
        return 1
    return 0

static func v3_integer(value: Variant, minimum: int, maximum: int) -> bool:
    if not (value is int or value is float):
        return false
    if value is float and not is_finite(value):
        return false
    return value >= minimum and value <= maximum and value == int(value)

# Old saves omit this optional field. Reject malformed remainders before
# decoding; never silently clamp or drop a fractional earned resource.
static func v3_wire_valid(sect: Dictionary) -> bool:
    if not sect.has("warehouse_bulk_remainders"):
        return true
    var remainder: Variant = sect["warehouse_bulk_remainders"]
    var stock: Variant = sect.get("warehouse_resources",{})
    if not remainder is Dictionary or not stock is Dictionary:
        return false
    if remainder.is_empty():
        return true
    if not bool(sect.get("p3_7_resources_enabled",false)):
        return false
    var resources := ResourceRegistry.new()
    for raw_id in remainder:
        var id := StringName(str(raw_id))
        if v3_unit_scale(id) != V3_BULK_SCALE or not resources.has(id):
            return false
        if not v3_integer(remainder[raw_id],1,V3_BULK_SCALE-1) or not v3_integer(stock.get(str(id),0),0,MAX_SAFE_STACK-1):
            return false
    return true

var registry := ResourceRegistry.new()

func initialize(state: SimulationState) -> bool:
    if not state.p3_7_buildings_enabled:
        return true
    return ensure_migrated(state)

func ensure_migrated(state: SimulationState) -> bool:
    if not state.p3_7_buildings_enabled or state.sect.p3_7_resources_enabled:
        return true

    if not state.sect.warehouse_bulk_remainders.is_empty():
        return false

    # Merge into a private snapshot first. A failed legacy import must never
    # clear either source bucket or partially update the canonical warehouse.
    var merged: Dictionary = state.sect.warehouse_resources.duplicate(true)
    for raw_id in merged.keys():
        var resource_id := StringName(raw_id)
        var amount := int(merged[raw_id])
        if not registry.has(resource_id) or amount < 0 or amount > MAX_SAFE_STACK:
            return false
    for bucket in [state.sect.forge_materials, state.sect.technique_materials]:
        var ids: Array = bucket.keys()
        ids.sort()
        for raw_id in ids:
            var resource_id := StringName(raw_id)
            var amount := int(bucket[raw_id])
            if amount < 0:
                return false
            if amount == 0:
                continue
            if not registry.has(resource_id):
                return false
            var current := int(merged.get(str(resource_id), 0))
            if amount > MAX_SAFE_STACK - current:
                return false
            merged[str(resource_id)] = current + amount

    state.sect.warehouse_resources = merged
    state.sect.forge_materials.clear()
    state.sect.technique_materials.clear()
    state.sect.p3_7_resources_enabled = true
    state.sect.warehouse_event_count += 1
    return true

func quantity(state: SimulationState, resource_id: StringName) -> int:
    if not state.sect.p3_7_resources_enabled:
        return 0
    return maxi(int(state.sect.warehouse_resources.get(str(resource_id), 0)), 0)

func rule(state: SimulationState, resource_id: StringName) -> Dictionary:
    var raw = state.sect.warehouse_rules.get(str(resource_id), {})
    if not (raw is Dictionary):
        return {"reserve_min": 0, "locked": false}
    return {
        "reserve_min": maxi(int(raw.get("reserve_min", 0)), 0),
        "locked": bool(raw.get("locked", false))
    }

func available_quantity(state: SimulationState, resource_id: StringName, ignore_rules: bool = false) -> int:
    var stored := quantity(state, resource_id)
    if ignore_rules:
        return stored
    var current_rule := rule(state, resource_id)
    if bool(current_rule.get("locked", false)):
        return 0
    return maxi(stored - int(current_rule.get("reserve_min", 0)), 0)

func set_rule(state: SimulationState, resource_id: StringName, reserve_min: int, locked: bool) -> bool:
    if not state.sect.p3_7_resources_enabled or not registry.has(resource_id):
        return false
    state.sect.warehouse_rules[str(resource_id)] = {
        "reserve_min": maxi(reserve_min, 0),
        "locked": locked
    }
    state.sect.warehouse_event_count += 1
    return true

func add(state: SimulationState, resource_id: StringName, amount: int) -> bool:
    if not state.sect.p3_7_resources_enabled or not registry.has(resource_id) or amount <= 0:
        return false
    var current := quantity(state, resource_id)
    if amount > MAX_SAFE_STACK - current:
        return false
    if current + amount == MAX_SAFE_STACK and state.sect.warehouse_bulk_remainders.has(str(resource_id)):
        return false
    state.sect.warehouse_resources[str(resource_id)] = current + amount
    state.sect.warehouse_event_count += 1
    return true

func can_consume(state: SimulationState, resource_id: StringName, amount: int, ignore_rules: bool = false) -> bool:
    if not state.sect.p3_7_resources_enabled or not registry.has(resource_id) or amount < 0:
        return false
    if amount == 0:
        return true
    return available_quantity(state, resource_id, ignore_rules) >= amount

func consume(state: SimulationState, resource_id: StringName, amount: int, ignore_rules: bool = false) -> bool:
    if amount == 0:
        return can_consume(state, resource_id, amount, ignore_rules)
    if not can_consume(state, resource_id, amount, ignore_rules):
        return false
    var next := quantity(state, resource_id) - amount
    if next <= 0:
        state.sect.warehouse_resources.erase(str(resource_id))
    else:
        state.sect.warehouse_resources[str(resource_id)] = next
    state.sect.warehouse_event_count += 1
    return true

func can_consume_requirements(state: SimulationState, requirements: Dictionary, ignore_rules: bool = false) -> bool:
    if not state.sect.p3_7_resources_enabled:
        return false
    var ids: Array = requirements.keys()
    ids.sort()
    for raw_id in ids:
        var resource_id := StringName(raw_id)
        var amount := int(requirements[raw_id])
        if amount < 0 or not can_consume(state, resource_id, amount, ignore_rules):
            return false
    return true

func consume_requirements(state: SimulationState, requirements: Dictionary, ignore_rules: bool = false) -> bool:
    if not can_consume_requirements(state, requirements, ignore_rules):
        return false
    var ids: Array = requirements.keys()
    ids.sort()
    for raw_id in ids:
        var resource_id := StringName(raw_id)
        var amount := int(requirements[raw_id])
        if amount <= 0:
            continue
        var next := quantity(state, resource_id) - amount
        if next <= 0:
            state.sect.warehouse_resources.erase(str(resource_id))
        else:
            state.sect.warehouse_resources[str(resource_id)] = next
    if not ids.is_empty():
        state.sect.warehouse_event_count += 1
    return true


# Exact V3 view. The largest old stack times 100 still fits signed int64.
# Serialize only whole lots and small remainders, not a huge scaled float.
func v3_quantity(state: SimulationState, resource_id: StringName) -> int:
    var scale := v3_unit_scale(resource_id)
    if state == null or not state.sect.p3_7_resources_enabled or scale == 0 or not registry.has(resource_id):
        return 0
    return quantity(state,resource_id)*scale+int(state.sect.warehouse_bulk_remainders.get(str(resource_id),0))

func v3_available_quantity(state: SimulationState, resource_id: StringName, ignore_rules: bool = false) -> int:
    if state == null:
        return 0
    var stored := v3_quantity(state,resource_id)
    if ignore_rules:
        return stored
    var policy := rule(state,resource_id)
    if bool(policy["locked"]):
        return 0
    var reserve := mini(int(policy["reserve_min"]),MAX_SAFE_STACK)
    return maxi(0,stored-reserve*v3_unit_scale(resource_id))

# Validate the entire operation before touching either component of stock.
func _v3_changes(state: SimulationState, requirements: Dictionary, consume_stock: bool, ignore_rules: bool = false) -> Dictionary:
    if state == null or not state.sect.p3_7_resources_enabled or requirements.is_empty():
        return {"ok":false,"reason":"v3_warehouse_unavailable_or_empty"}
    var next_values: Dictionary = {}
    for raw_id in requirements:
        var key := str(raw_id)
        var id := StringName(key)
        var scale := v3_unit_scale(id)
        var raw: Variant = requirements[raw_id]
        if next_values.has(key) or scale == 0 or not registry.has(id) or not v3_integer(raw,1,MAX_SAFE_STACK):
            return {"ok":false,"reason":"v3_invalid_quantity_or_resource","resource_id":key}
        var whole := quantity(state,id)
        var part: Variant = state.sect.warehouse_bulk_remainders.get(key,0)
        if whole > MAX_SAFE_STACK or not v3_integer(part,0,scale-1) or (whole == MAX_SAFE_STACK and int(part) != 0):
            return {"ok":false,"reason":"v3_invalid_existing_stock","resource_id":key}
        var stored := whole*scale+int(part)
        var amount := int(raw)
        if consume_stock and v3_available_quantity(state,id,ignore_rules) < amount:
            return {"ok":false,"reason":"v3_insufficient_or_reserved_inputs","resource_id":key}
        if not consume_stock and amount > MAX_SAFE_STACK*scale-stored:
            return {"ok":false,"reason":"v3_stack_overflow","resource_id":key}
        next_values[key] = stored-amount if consume_stock else stored+amount
    return {"ok":true,"next":next_values}

func can_consume_v3_requirements(state: SimulationState, requirements: Dictionary, ignore_rules: bool = false) -> bool:
    return bool(_v3_changes(state,requirements,true,ignore_rules).get("ok",false))

func _commit_v3_changes(state: SimulationState, check: Dictionary) -> bool:
    if not bool(check.get("ok",false)):
        return false
    var values: Dictionary = check["next"]
    for key in values:
        var scale := v3_unit_scale(StringName(key))
        var total := int(values[key])
        @warning_ignore("integer_division")
        var whole: int = total / scale
        var remainder := total % scale
        if whole == 0:
            state.sect.warehouse_resources.erase(key)
        else:
            state.sect.warehouse_resources[key] = whole
        if remainder == 0:
            state.sect.warehouse_bulk_remainders.erase(key)
        else:
            state.sect.warehouse_bulk_remainders[key] = remainder
    state.sect.warehouse_event_count += 1
    return true

func consume_v3_requirements(state: SimulationState, requirements: Dictionary, ignore_rules: bool = false) -> bool:
    return _commit_v3_changes(state,_v3_changes(state,requirements,true,ignore_rules))

func add_v3_requirements(state: SimulationState, outputs: Dictionary) -> bool:
    return _commit_v3_changes(state,_v3_changes(state,outputs,false))

func validate_invariants(state: SimulationState) -> Array[String]:
    var errors := registry.validate_definitions()
    if not v3_wire_valid({"p3_7_resources_enabled":state.sect.p3_7_resources_enabled,"warehouse_resources":state.sect.warehouse_resources,"warehouse_bulk_remainders":state.sect.warehouse_bulk_remainders}):
        errors.append("Warehouse contains invalid V3 fixed-point remainder.")
    if not state.sect.p3_7_resources_enabled:
        if not state.sect.warehouse_resources.is_empty() or not state.sect.warehouse_rules.is_empty() or state.sect.warehouse_event_count != 0:
            errors.append("P3.7 warehouse data exists while resource authority is disabled.")
        return errors

    if not state.p3_7_buildings_enabled:
        errors.append("P3.7 resource authority requires P3.7 building authority.")

    if not state.sect.forge_materials.is_empty():
        errors.append("Legacy forge_materials must be empty when canonical P3.7 warehouse is enabled.")
    if not state.sect.technique_materials.is_empty():
        errors.append("Legacy technique_materials must be empty when canonical P3.7 warehouse is enabled.")
    if state.sect.warehouse_event_count < 0:
        errors.append("Warehouse event count is negative.")

    var ids: Array = state.sect.warehouse_resources.keys()
    ids.sort()
    for raw_id in ids:
        var resource_id := StringName(raw_id)
        if not registry.has(resource_id):
            errors.append("Warehouse contains unknown resource %s." % resource_id)
            continue
        var amount := int(state.sect.warehouse_resources[raw_id])
        if amount < 0 or amount > MAX_SAFE_STACK:
            errors.append("Warehouse resource %s has invalid quantity." % resource_id)

    var rule_ids: Array = state.sect.warehouse_rules.keys()
    rule_ids.sort()
    for raw_id in rule_ids:
        var resource_id := StringName(raw_id)
        if not registry.has(resource_id):
            errors.append("Warehouse rule references unknown resource %s." % resource_id)
            continue
        var current_rule = state.sect.warehouse_rules[raw_id]
        if not (current_rule is Dictionary):
            errors.append("Warehouse rule %s has invalid storage." % resource_id)
            continue
        if int(current_rule.get("reserve_min", 0)) < 0:
            errors.append("Warehouse rule %s has negative reserve." % resource_id)
    return errors

