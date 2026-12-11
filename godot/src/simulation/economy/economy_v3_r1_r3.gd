extends RefCounted
## V3 R1-R3 source-backed admission adapter. Never activates a recipe or mutates
## Warehouse, jobs, money, XP, protected gates, prices or Save. All normal live
## callers keep the current catalogue until the complete unit migration is proven.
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
