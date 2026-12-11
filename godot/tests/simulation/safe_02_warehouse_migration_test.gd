extends SceneTree

const SAVE_PATH := "user://safe_02_migration_invalid_test.json"

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    _cleanup()
    var warehouse := WarehouseSystem.new()
    var valid := _legacy_state()
    valid.sect.warehouse_resources = {"thanh_thiet":4}
    valid.sect.forge_materials = {"thanh_thiet":5, "linh_moc":7}
    valid.sect.technique_materials = {"thanh_thiet":3}
    var events := valid.sect.warehouse_event_count
    if not _check(warehouse.ensure_migrated(valid), "valid migration failed"):
        return
    if not _check(valid.sect.p3_7_resources_enabled and
            warehouse.quantity(valid, &"thanh_thiet") == 12 and
            warehouse.quantity(valid, &"linh_moc") == 7 and
            valid.sect.forge_materials.is_empty() and
            valid.sect.technique_materials.is_empty() and
            valid.sect.warehouse_event_count == events + 1,
            "valid migration lost materials or duplicated events"):
        return
    if not _check(warehouse.ensure_migrated(valid) and
            warehouse.quantity(valid, &"thanh_thiet") == 12 and
            valid.sect.warehouse_event_count == events + 1,
            "second migration duplicated resources"):
        return

    var unknown := _legacy_state()
    unknown.sect.forge_materials = {"unknown_legacy_safe02":3}
    unknown.sect.technique_materials = {"thanh_thiet":2}
    if not _check(_reject_without_mutation(warehouse, unknown),
            "unknown item was silently dropped"):
        return

    var overflow := _legacy_state()
    overflow.sect.warehouse_resources = {"thanh_thiet":WarehouseSystem.MAX_SAFE_STACK - 1}
    overflow.sect.forge_materials = {"thanh_thiet":2}
    if not _check(_reject_without_mutation(warehouse, overflow),
            "stack overflow was silently dropped"):
        return

    var negative := _legacy_state()
    negative.sect.forge_materials = {"linh_moc":-1}
    if not _check(_reject_without_mutation(warehouse, negative),
            "negative legacy stack was silently discarded"):
        return

    # Loading a malformed legacy save must not treat it as a fresh valid state.
    var bad := _legacy_state()
    bad.sect.forge_materials = {"unknown_legacy_safe02":9}
    var wire := bad.to_dict()
    wire["save_version"] = 1
    var text_data := JSON.stringify(wire)
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if not _check(f != null, "cannot create legacy fixture"):
        return
    f.store_string(text_data)
    f.close()
    var service := SaveService.new()
    if not _check(service.load_from_path(SAVE_PATH) == null and
            FileAccess.get_file_as_string(SAVE_PATH) == text_data,
            "invalid legacy disk save migrated or got overwritten"):
        return

    var boundary := _legacy_state()
    boundary.sect.warehouse_resources = {"thanh_thiet":WarehouseSystem.MAX_SAFE_STACK - 1}
    boundary.sect.forge_materials = {"thanh_thiet":1}
    if not _check(warehouse.ensure_migrated(boundary) and
            warehouse.quantity(boundary, &"thanh_thiet") == WarehouseSystem.MAX_SAFE_STACK,
            "exact capacity boundary failed"):
        return


    # V3: exact same stock, old callers retain whole-lot semantics.
    var precise := P37Factory.create_state(284)
    var wh := WarehouseSystem.new()
    precise.sect.warehouse_resources = {"linh_moc":7,"thanh_linh_thao":8,"yeu_dan":2}
    if not _check(wh.v3_quantity(precise,&"linh_moc") == 700 and wh.v3_quantity(precise,&"yeu_dan") == 2 and not precise.sect.to_dict().has("warehouse_bulk_remainders"),"V3 legacy interpretation or discrete identity"):
        return
    if not _check(wh.consume_v3_requirements(precise,{"linh_moc":50,"thanh_linh_thao":300}) and wh.v3_quantity(precise,&"linh_moc") == 650 and wh.quantity(precise,&"linh_moc") == 6 and wh.quantity(precise,&"thanh_linh_thao") == 5,"V3 exact fractional debit"):
        return
    if not _check(wh.set_rule(precise,&"linh_moc",6,false) and wh.v3_available_quantity(precise,&"linh_moc") == 50 and wh.available_quantity(precise,&"linh_moc") == 0,"V3 protected reserve"):
        return
    var snapshot := JSON.stringify(precise.sect.to_dict())
    if not _check(not wh.consume_v3_requirements(precise,{"thanh_linh_thao":100,"linh_moc":51}) and JSON.stringify(precise.sect.to_dict()) == snapshot,"V3 rejected batch mutated stock"):
        return
    if not _check(wh.set_rule(precise,&"linh_moc",0,true) and not wh.consume_v3_requirements(precise,{"linh_moc":1}),"V3 lock"):
        return
    if not _check(wh.set_rule(precise,&"linh_moc",0,false) and wh.consume(precise,&"linh_moc",1) and wh.v3_quantity(precise,&"linh_moc") == 550 and wh.add_v3_requirements(precise,{"linh_moc":250}) and wh.quantity(precise,&"linh_moc") == 8 and not precise.sect.warehouse_bulk_remainders.has("linh_moc"),"V3 old/new transaction interoperability"):
        return
    if not _check(wh.consume_v3_requirements(precise,{"linh_moc":75,"yeu_dan":1}) and wh.v3_quantity(precise,&"linh_moc") == 725 and wh.quantity(precise,&"yeu_dan") == 1,"V3 bulk/discrete atomic consumption"):
        return
    if not _check(wh.add_v3_requirements(precise,{"linh_moc":10}) and wh.v3_quantity(precise,&"linh_moc") == 735,"V3 fraction-only deposit"):
        return
    var v3_adapter = load("res://src/simulation/economy/economy_v3_r1_r3.gd")
    if not _check(v3_adapter != null and v3_adapter.table("medicine").size() == 48 and v3_adapter.preflight_v3_warehouse(precise,{"linh_moc":50,"thanh_linh_thao":300}).get("ok",false),"V3 exact source-backed admission read"):
        return
    if not _check(not wh.consume_v3_requirements(precise,{"linh_moc":1.5}) and not wh.add_v3_requirements(precise,{"refined:linh_moc":100}),"V3 invalid/refined not admitted"):
        return
    var precise_wire := precise.sect.to_dict()
    var corrupt := precise_wire.duplicate(true)
    corrupt["warehouse_bulk_remainders"]["linh_moc"] = 100
    if not _check(WarehouseSystem.v3_wire_valid(precise_wire) and not WarehouseSystem.v3_wire_valid(corrupt),"V3 reject corrupt remainder"):
        return
    var decoded := SectState.from_dict(precise_wire)
    if not _check(decoded.warehouse_bulk_remainders.get("linh_moc",0) == 35 and decoded.warehouse_resources.get("linh_moc",0) == 7,"V3 state encode/decode"):
        return
    _cleanup()
    if not _check(service.save_to_path(precise,SAVE_PATH) == OK,"V3 precise save write"):
        return
    var restored := service.load_from_path(SAVE_PATH)
    if not _check(restored != null and wh.v3_quantity(restored,&"linh_moc") == 735 and wh.v3_quantity(restored,&"yeu_dan") == 1,"V3 cold reload exact stock"):
        return
    var max_stock := P37Factory.create_state(285)
    max_stock.sect.warehouse_resources["linh_moc"] = WarehouseSystem.MAX_SAFE_STACK-1
    if not _check(wh.add_v3_requirements(max_stock,{"linh_moc":99}) and not wh.add(max_stock,&"linh_moc",1) and wh.add_v3_requirements(max_stock,{"linh_moc":1}) and not wh.add_v3_requirements(max_stock,{"linh_moc":1}),"V3 overflow boundary"):
        return
    print("V3 EXACT WAREHOUSE AND SAVE BRIDGE PASS")

    _cleanup()
    print("SAFE-02 WAREHOUSE MIGRATION PASS")
    quit(0)

func _legacy_state() -> SimulationState:
    var state := P37Factory.create_state(283)
    state.sect.p3_7_resources_enabled = false
    state.sect.forge_materials.clear()
    state.sect.technique_materials.clear()
    state.sect.warehouse_resources.clear()
    return state

func _reject_without_mutation(warehouse: WarehouseSystem, state: SimulationState) -> bool:
    var before := JSON.stringify(state.sect.to_dict())
    var event_count := state.sect.warehouse_event_count
    var ok := warehouse.ensure_migrated(state)
    return (
        not ok and not state.sect.p3_7_resources_enabled and
        state.sect.warehouse_event_count == event_count and
        JSON.stringify(state.sect.to_dict()) == before
    )

func _check(ok: bool, reason: String) -> bool:
    if ok:
        return true
    push_error("SAFE-02: " + reason)
    _cleanup()
    quit(1)
    return false

func _cleanup() -> void:
    for suffix in ["", ".bak", ".tmp"]:
        var path: String = SAVE_PATH + str(suffix)
        if FileAccess.file_exists(path):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
