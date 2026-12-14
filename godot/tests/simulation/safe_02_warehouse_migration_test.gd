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
    if not _check(not wh.consume_v3_requirements(precise,{"linh_moc":1.5}) and not wh.add_v3_requirements(precise,{"refined:thanh_linh_thao":100}),"V3 invalid/uncommissioned refined ID not admitted"):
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

    if not _v3_actual_transaction_fixture():
        return

    _cleanup()
    print("SAFE-02 WAREHOUSE MIGRATION PASS")
    quit(0)


# Real live bootstrap, existing worksite/job admission and completion owners.
# Isolated fixture of actual engine transactions (not a longitudinal playtest).
# No grant of materials, money, realms, skills or rare items.
func _v3_actual_transaction_fixture() -> bool:
    _cleanup()
    var runtime := LiveGameRuntimeV2.new()
    const NOW := 1814000000
    var opened := runtime.start(SAVE_PATH,NOW,20261211)
    if not _check(bool(opened.get("ok",false)) and bool(opened.get("created",false)),"V3 real New Game bootstrap: "+str(opened.get("reason",""))):
        return false
    var state := runtime.state()
    var wh := WarehouseSystem.new()
    var buildings := BuildingSystem.new()
    var workforce := WorkforceSystem.new()
    var economy := EconomySystem.new()
    if not _check(bool(state.sect.economy_a_policy.get("economy_v3_r1_r3",false)),"V3 live policy not active"):
        return false
    var mine := buildings.primary_building(state,BuildingSystem.TYPE_MINE)
    if not _check(mine != null and not buildings.active_worker_ids(state,mine).is_empty(),"V3 actual Mine worker"):
        return false
    var worker: DiscipleState = state.disciples[buildings.active_worker_ids(state,mine)[0]]
    var ore_before := wh.v3_quantity(state,&"thanh_thiet")
    var mined := workforce.perform_work(state,worker,WorkforceSystem.PROF_MINING)
    var job := buildings.active_resource_timer_for_worker(state,worker.id)
    if not _check(bool(mined.get("ok",false)) and int(job.get("v3_output_units",0)) == 300 and int(job.get("labor_contract",{}).get("seconds",0)) == 25,"V3 Mine admission exact source: "+str(mined)):
        return false
    var mine_id := str(job["job_id"])
    var mine_visual_dir:=OS.get_environment("TMB_MINING_VISUAL_DIR")
    if not mine_visual_dir.is_empty():
        if not _check(DirAccess.make_dir_recursive_absolute(mine_visual_dir)==OK and SaveService.new().save_to_path(state,mine_visual_dir.path_join("mine.json"))==OK,"KK actual admitted Mine visual snapshot"):
            return false
    state.tick = int(job["finish_tick"])
    buildings._process_resource_timers(state,mine)
    var mine_receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+mine_id,{})
    if not _check(wh.v3_quantity(state,&"thanh_thiet") == ore_before+300 and int(mine_receipt.get("labor_gross",0)) == 25 and int(mine_receipt.get("delivery",{}).get("outputs_v3",{}).get("thanh_thiet",0)) == 300,"V3 actual Mine delivery/one wage"):
        return false
    var total_before := state.sect.spirit_stones
    for actor in state.disciples.values():
        total_before += actor.spirit_stones
    var sale := economy.sell_to_npc_v1(state,&"thanh_thiet",3,"qa_v3_earned_mine_sale")
    var trade_receipt: Dictionary = sale.get("receipt",{})
    var total_after := state.sect.spirit_stones
    for actor in state.disciples.values():
        total_after += actor.spirit_stones
    if not _check(bool(sale.get("ok",false)) and int(trade_receipt.get("quantity_v3",0)) == 300 and wh.v3_quantity(state,&"thanh_thiet") == ore_before and total_after-total_before == int(trade_receipt.get("earned",0)) and int(trade_receipt.get("earned",0)) > 0,"V3 earned external sale: "+str(sale)):
        return false
    var repeat := economy.sell_to_npc_v1(state,&"thanh_thiet",3,"qa_v3_earned_mine_sale")
    if not _check(bool(repeat.get("already_settled",false)) and wh.v3_quantity(state,&"thanh_thiet") == ore_before,"V3 sale replay"):
        return false
    # Real crop selection at an existing plot, using the existing seed
    # purchase/reuse, phased growth, harvest and payroll transactions.
    var field := buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    var hall := buildings.primary_building(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    if not _check(field != null and hall != null,"V3 actual Field/Alchemy facilities"):
        return false
    var field_workers := buildings.active_worker_ids(state,field)
    if not field_workers.is_empty():
        worker = state.disciples[field_workers[0]]
    elif not _check(workforce.assign_group(state,worker.id,field.worker_group_id) and workforce.assign_worksite(state,worker.id,field.id),"V3 assign actual Field worker"):
        return false
    var plots := buildings.spirit_field_plots(state,field)
    if not _check(plots.size() == 8 and int(field.production_state.get("v3_plot_capacity",0)) == 8,"V3 exact eight-plot field"):
        return false
    var seed_before := int(field.production_state.get("r9_seeds",{}).get("thanh_linh_thao",0))
    if not _check(not plots.is_empty() and bool(buildings.set_spirit_plot_crop(state,field.id,StringName(plots[0]["plot_id"]),&"thanh_linh_thao").get("ok",false)),"V3 select real plot"):
        return false
    var adapter = load("res://src/simulation/economy/economy_v3_r1_r3.gd")
    if not _check(adapter != null,"V3 graded crop adapter"):
        return false
    var herbs_before := 0
    for grade in range(1,5):
        herbs_before += wh.v3_quantity(state,ResourceRegistry.v3_crop_grade_id(&"thanh_linh_thao",grade))
    var source_before := buildings.v3_field_qi(state)
    var planted := buildings.perform_spirit_field_step(state,worker,1.0)
    if not _check(bool(planted.get("ok",false)) and int(planted.get("paid_spirit_stones",0)) == 10,"V3 sow/care transaction: "+str(planted)):
        return false
    var source_after := buildings.v3_field_qi(state)
    if not _check(int(source_before.get("stored",0)) == 32000 and int(source_after.get("stored",0)) == 29000 and str(source_after.get("site_id","")) == str(field.id),"V3 actual crop reserves shared founding Qi"):
        return false
    state.tick = int(planted["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    plots = buildings.spirit_field_plots(state,field)
    var plant: Dictionary = {}
    for p in plots:
        if str(p["plot_id"]) == str(planted["plot_id"]):
            plant = p
            break
    if not _check(str(plant.get("r9_phase","")) == "grow" and int(plant.get("v3_field_schema",0)) == 3,"V3 plant/grow snapshot"):
        return false
    state.tick = int(plant["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var harvested := buildings.perform_spirit_field_step(state,worker,1.0)
    if not _check(bool(harvested.get("ok",false)) and str(harvested.get("work_kind","")) == "r9_harvest","V3 harvest admission: "+str(harvested)):
        return false
    state.tick = int(harvested["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var herbs_after := 0
    for grade in range(1,5):
        herbs_after += wh.v3_quantity(state,ResourceRegistry.v3_crop_grade_id(&"thanh_linh_thao",grade))
    if not _check(herbs_after >= herbs_before+600,"V3 actual harvest partitions the same physical output"):
        return false
    var crop_receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(plant["economy_a_wage_job_id"]),{})
    var crop_delivery: Dictionary = crop_receipt.get("delivery",{})
    var received := 0
    for id in crop_delivery.get("outputs_v3",{}):
        if not _check(ResourceRegistry.v3_crop_base(StringName(id)) == &"thanh_linh_thao","V3 harvested grade source"):
            return false
        received += int(crop_delivery["outputs_v3"][id])
    if not _check(int(crop_delivery.get("grade_schema",0)) == 1 and received == herbs_after-herbs_before and crop_delivery.get("outputs",{}).is_empty(),"V3 no double counting graded receipt"):
        return false
    print("V3 ACTUAL GRADED CROP PASS "+JSON.stringify(crop_delivery))
    var mature_seeds := int(field.production_state.get("r9_seeds",{}).get("thanh_linh_thao",0))
    if not _check(mature_seeds == maxi(1,seed_before),"V3 one seed conserved by mature harvest"):
        return false
    var nursery_stock := wh.v3_quantity(state,&"thanh_linh_thao")
    var nursery := buildings.start_r9_seed_propagation(state,field.id,worker.id,&"thanh_linh_thao")
    if not _check(bool(nursery.get("ok",false)) and wh.v3_quantity(state,&"thanh_linh_thao") == nursery_stock-100,"V3 paid nursery: "+str(nursery)):
        return false
    state.tick = int(nursery["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var nursery_receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(nursery["job_id"]),{})
    if not _check(int(field.production_state.get("r9_seeds",{}).get("thanh_linh_thao",0)) == mature_seeds+1 and int(nursery_receipt.get("labor_base",0)) == 60 and int(nursery_receipt.get("delivery",{}).get("inputs_v3",{}).get("thanh_linh_thao",0)) == 100,"V3 real nursery output and wage"):
        return false
    var cancelled := buildings.perform_spirit_field_step(state,worker,1.0)
    if not _check(bool(cancelled.get("ok",false)) and int(field.production_state.get("r9_seeds",{}).get("thanh_linh_thao",0)) == mature_seeds,"V3 reused packet reserved"):
        return false
    if not _check(buildings.cancel_spirit_plot(state,field.id,StringName(cancelled["plot_id"])) and int(field.production_state.get("r9_seeds",{}).get("thanh_linh_thao",0)) == mature_seeds+1 and not buildings.cancel_spirit_plot(state,field.id,StringName(cancelled["plot_id"])),"V3 cancel conserves one packet without replay"):
        return false
    print("V3 FIELD SEED NURSERY PASS "+JSON.stringify({"plots":8,"harvest_seeds":mature_seeds,"nursery":nursery_receipt,"seed_cancel_replay":true}))
    # A second real crop, if needed, supplies ordinary Q1; no test grant.
    for attempt in range(4):
        if wh.v3_available_quantity(state,&"thanh_linh_thao") >= 300:
            break
        var next_crop := buildings.perform_spirit_field_step(state,worker,1.0)
        if not _check(bool(next_crop.get("ok",false)),"V3 ordinary crop supply"):
            return false
        state.tick = int(next_crop["finish_tick"])
        buildings._process_spirit_field_plots(state,field)
        var next_plot: Dictionary = {}
        for p in buildings.spirit_field_plots(state,field):
            if str(p["plot_id"]) == str(next_crop["plot_id"]):
                next_plot = p
                break
        state.tick = int(next_plot["finish_tick"])
        buildings._process_spirit_field_plots(state,field)
        var next_harvest := buildings.perform_spirit_field_step(state,worker,1.0)
        if not _check(bool(next_harvest.get("ok",false)),"V3 second actual harvest"):
            return false
        state.tick = int(next_harvest["finish_tick"])
        buildings._process_spirit_field_plots(state,field)
    var alchemists := buildings.active_worker_ids(state,hall)
    if not alchemists.is_empty():
        worker = state.disciples[alchemists[0]]
    elif not _check(workforce.assign_group(state,worker.id,hall.worker_group_id) and workforce.assign_worksite(state,worker.id,hall.id),"V3 assign actual alchemy worker"):
        return false
    var recipe := &"sx02_recipe_heal_r01"
    if not _check(buildings.set_alchemy_recipe(state,hall.id,recipe) and bool(buildings.set_alchemy_quality(state,hall.id,1).get("ok",false)),"V3 select existing recipe"):
        return false
    var herb_stock := wh.v3_quantity(state,&"thanh_linh_thao")
    var wood_stock := wh.v3_quantity(state,&"linh_moc")
    var pill := MedicineCatalogueV2.item_id(MedicineCatalogueV2.FAMILY_HEAL,1,1)
    var pill_stock := wh.quantity(state,pill)
    var alchemy_level := workforce.profession_level_for_state(state,worker,WorkforceSystem.PROF_ALCHEMY)
    var order := buildings.perform_alchemy_step(state,worker,alchemy_level,1.0,1.0)
    var alchemy_job: Dictionary = order.get("job",{})
    if not _check(bool(order.get("ok",false)) and int(alchemy_job.get("unit_schema",0)) == 3 and wh.v3_quantity(state,&"thanh_linh_thao") == herb_stock-300 and wh.v3_quantity(state,&"linh_moc") == wood_stock-50,"V3 exact fractional alchemy admission: "+str(order.get("reason",""))):
        return false
    # Cold-load the real in-flight job before completion.
    var service := SaveService.new()
    if not _check(service.save_to_path(state,SAVE_PATH) == OK,"V3 save in-flight alchemy"):
        return false
    state = service.load_from_path(SAVE_PATH)
    if not _check(state != null,"V3 reload in-flight alchemy"):
        return false
    hall = buildings.primary_building(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    state.tick = int(alchemy_job["finish_tick"])
    buildings._process_alchemy_jobs(state,hall)
    var brew: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(alchemy_job["job_id"]),{})
    if not _check(wh.quantity(state,pill) == pill_stock+30 and int(brew.get("labor_gross",0)) == 60 and int(brew.get("delivery",{}).get("inputs_v3",{}).get("linh_moc",0)) == 50,"V3 exact brew delivery after cold reload"):
        return false
    buildings._process_alchemy_jobs(state,hall)
    if not _check(wh.quantity(state,pill) == pill_stock+30,"V3 no duplicate brew after reload"):
        return false
    print("V3 LIVE TRANSACTION FIXTURE PASS "+JSON.stringify({"mine":mine_receipt,"trade":trade_receipt,"alchemy":brew,"herbs_earned":true,"cold_load":true,"tick":state.tick}))
    if not _v3_graded_medicine_contract_fixture(state):
        return false
    return _v3_forge_transaction_fixture(state,StringName(alchemy_job["worker_id"]))


# Continue the actual New Game fixture with the existing founding resources
# and earned work. No injection of refined stock, blueprints, cash or levels.
func _v3_forge_transaction_fixture(state: SimulationState, worker_id: StringName) -> bool:
    var buildings := BuildingSystem.new()
    var wh := WarehouseSystem.new()
    var workforce := WorkforceSystem.new()
    var adapter = load("res://src/simulation/economy/economy_v3_r1_r3.gd")
    if not _check(adapter != null,"V3 source data"):
        return false
    # Catalogue verification is NOT earned equipment or a high-realm playtest.
    var variants := 0
    for row in adapter.table("gear"):
        for grade in range(1,5):
            var plan: Dictionary = adapter.gear_admission(state,str(row["id"]),grade)
            if not _check(not plan.is_empty(),"V3 source gear variant "+str(row["id"])+":"+str(grade)):
                return false
            variants += 1
    if not _check(variants == 1308 and adapter.gear_admission(state,"design.gear.r01.weapon",5).is_empty(),"V3 1308 plans / Q5 HOLD"):
        return false
    for row in adapter.table("medicine"):
        var requirements: Dictionary = adapter.merged_medicine_bom(row)
        if not _check(not adapter.whole_lot_cover(requirements).is_empty() and bool(MedicineResourceSourceV1.routes_for_requirements(requirements).get("ok",false)),"V3 medicine source "+str(row["id"])):
            return false
    print("V3 ALL 48 MEDICINE / 1308 GEAR PLANS SOURCE CONTRACT PASS")
    var started := R24EarnedGear.start_build(state,worker_id)
    if not _check(bool(started.get("ok",false)),"V3 paid forge construction: "+str(started)):
        return false
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    state.tick = int(started["finish_tick"])
    R24EarnedGear.process_site(state,site)
    if not _check(site.status == BuildingSystem.STATUS_ACTIVE and workforce.assign_group(state,worker_id,site.worker_group_id) and workforce.assign_worksite(state,worker_id,site.id),"V3 actual assigned forge"):
        return false
    var raw_before := wh.v3_quantity(state,&"thanh_thiet")
    var refined_before := wh.v3_quantity(state,&"refined:thanh_thiet")
    var order := R24EarnedGear.start_order(state,worker_id,"refined:thanh_thiet","v3_refine_material")
    if not _check(bool(order.get("ok",false)) and wh.v3_quantity(state,&"thanh_thiet") == raw_before-200 and wh.v3_quantity(state,&"refined:thanh_thiet") == refined_before,"V3 actual refinement admission: "+str(order)):
        return false
    var quote := R24EarnedGear.cancel_order_quote(state,str(order["job_id"]))
    if not _check(bool(quote.get("ok",false)) and bool(R24EarnedGear.cancel_order(state,str(order["job_id"]),quote).get("ok",false)) and wh.v3_quantity(state,&"thanh_thiet") == raw_before and wh.v3_quantity(state,&"refined:thanh_thiet") == refined_before,"V3 unstarted cancellation exact return"):
        return false
    order = R24EarnedGear.start_order(state,worker_id,"refined:thanh_thiet","v3_refine_material")
    if not _check(bool(order.get("ok",false)),"V3 restart refinement"):
        return false
    if not _v3_forge_visual_snapshot(state,"material"):
        return false
    var service := SaveService.new()
    if not _check(service.save_to_path(state,SAVE_PATH) == OK,"V3 refine in-flight save"):
        return false
    state = service.load_from_path(SAVE_PATH)
    if not _check(state != null,"V3 refine cold load"):
        return false
    site = buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    state.tick = int(order["finish_tick"])
    R24EarnedGear.process_site(state,site)
    var refinement: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(order["job_id"]),{})
    if not _check(wh.v3_quantity(state,&"thanh_thiet") == raw_before-200 and wh.v3_quantity(state,&"refined:thanh_thiet") == refined_before+100 and int(refinement.get("labor_base",0)) == 30,"V3 exact refinement delivery: "+str(refinement)):
        return false
    R24EarnedGear.process_site(state,site)
    if not _check(wh.v3_quantity(state,&"refined:thanh_thiet") == refined_before+100,"V3 refinement replay"):
        return false
    var template := "design.gear.r01.weapon"
    var research := R24EarnedGear.start_order(state,worker_id,template,"research")
    if not _check(bool(research.get("ok",false)),"V3 real paid research: "+str(research)):
        return false
    if not _v3_forge_visual_snapshot(state,"research"):
        return false
    state.tick = int(research["finish_tick"])
    R24EarnedGear.process_site(state,site)
    var learn := R24EarnedGear.start_order(state,worker_id,template,"learn")
    if not _check(bool(learn.get("ok",false)),"V3 real blueprint learning: "+str(learn)):
        return false
    if not _v3_forge_visual_snapshot(state,"learn"):
        return false
    state.tick = int(learn["finish_tick"])
    R24EarnedGear.process_site(state,site)
    var ore := wh.v3_quantity(state,&"thanh_thiet")
    var wood := wh.v3_quantity(state,&"linh_moc")
    var craft := R24EarnedGear.start_order(state,worker_id,template,"craft")
    if not _check(bool(craft.get("ok",false)) and wh.v3_quantity(state,&"thanh_thiet") == ore-300 and wh.v3_quantity(state,&"linh_moc") == wood-100,"V3 actual Q1 sword input: "+str(craft)):
        return false
    if not _v3_forge_visual_snapshot(state,"craft"):
        return false
    state.tick = int(craft["finish_tick"])
    R24EarnedGear.process_site(state,site)
    var item_id := "r24_item:"+str(craft["job_id"])
    var item: Dictionary = state.sect.equipment_items.get(item_id,{})
    var crafted: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(craft["job_id"]),{})
    if not _check(not item.is_empty() and int(item.get("r24_grade",0)) == 1 and R24EarnedGear.valid_item(item) and int(crafted.get("labor_base",0)) == 180,"V3 earned Q1 sword/standard work: "+str(crafted)):
        return false
    if not _check(service.save_to_path(state,SAVE_PATH) == OK,"V3 crafted item save"):
        return false
    var loaded := service.load_from_path(SAVE_PATH)
    if not _check(loaded != null and loaded.sect.equipment_items.has(item_id) and wh.v3_quantity(loaded,&"refined:thanh_thiet") == refined_before+100,"V3 earned gear cold reload"):
        return false
    print("V3 LIVE FORGE FIXTURE PASS "+JSON.stringify({"refinement":refinement,"craft":crafted,"item_id":item_id,"grade":int(item["r24_grade"]),"tick":state.tick,"actual_research_learn":true,"cold_reload":true}))
    if not _v3_forge_visual_snapshot(loaded,"completed"):
        return false
    return _v3_environment_fixture(loaded,worker_id)

func _v3_forge_visual_snapshot(state: SimulationState,tag: String) -> bool:
    var directory: String=OS.get_environment("TMB_FORGE_VISUAL_DIR")
    if directory.is_empty():
        return true
    if not _check(DirAccess.make_dir_recursive_absolute(directory)==OK,"V3 forge visual snapshot directory"):
        return false
    return _check(SaveService.new().save_to_path(state,directory.path_join(tag+".json"))==OK,"V3 real forge visual snapshot "+tag)


# Exact formula/stock contract check on an isolated state snapshot. These
# fixtures do not grant a player high-grade stock or claim earned Q4 gameplay.
func _v3_graded_medicine_contract_fixture(earned_state: SimulationState) -> bool:
    var adapter = load("res://src/simulation/economy/economy_v3_r1_r3.gd")
    var row: Dictionary = adapter.recipe_plan(&"sx02_recipe_heal_r01",3)
    var q4 := str(ResourceRegistry.v3_crop_grade_id(&"thanh_linh_thao",4))
    var exact := {q4:300,"thanh_linh_thao":100,"linh_moc":50,"refined:thanh_thiet":50}
    var base := {q4:300}
    var profile: Dictionary = adapter.grade_profile(row,exact,base)
    if not _check(not profile.is_empty() and is_equal_approx(float(profile["purity"]),1.0) and is_equal_approx(float(profile["bonus"]),0.5),"V3 Q4 purity and yield bonus"):
        return false
    var mix: Array = adapter.graded_medicine_mix(123,"formula-contract",30,3,1.0,profile)
    if not _check(mix.size() == 4 and int(mix[0]) == 0 and int(mix[3]) == 0 and int(mix[1])+int(mix[2]) == 45,"V3 graded output no unpaid promotion"):
        return false
    var invalid := exact.duplicate(true)
    invalid[q4] = 400
    invalid.erase("thanh_linh_thao")
    if not _check(adapter.grade_profile(row,invalid,base).is_empty(),"V3 high grade cannot silently satisfy catalyst"):
        return false
    var wh := WarehouseSystem.new()
    var test_state := P37Factory.create_state(287)
    if not _check(wh.add_v3_requirements(test_state,{q4:300}) and wh.v3_quantity(test_state,StringName(q4)) == 300,"V3 graded stock contract setup"):
        return false
    var raw_before := wh.v3_quantity(test_state,&"thanh_linh_thao")
    var grade_before := wh.v3_quantity(test_state,StringName(q4))
    if not _check(wh.consume_v3_requirements(test_state,{q4:50}) and wh.v3_quantity(test_state,StringName(q4)) == grade_before-50 and wh.v3_quantity(test_state,&"thanh_linh_thao") == raw_before,"V3 exact grade debit does not debit or duplicate base stock"):
        return false
    var economy := EconomySystem.new()
    var harvested_high := &""
    for grade in range(2,5):
        var id := ResourceRegistry.v3_crop_grade_id(&"thanh_linh_thao",grade)
        if wh.available_quantity(earned_state,id) > 0:
            harvested_high = id
            break
    # Only sell actual earned grade stock, if that deterministic harvest
    # delivered one; zero high-grade drops is a valid gameplay result.
    if harvested_high != &"":
        var before := wh.v3_quantity(earned_state,harvested_high)
        var sale := economy.sell_to_npc_v1(earned_state,harvested_high,1,"qa_v3_harvested_grade_sale")
        if not _check(bool(sale.get("ok",false)) and wh.v3_quantity(earned_state,harvested_high) == before-100 and int(sale.get("receipt",{}).get("crop_grade",0)) == ResourceRegistry.v3_crop_grade(harvested_high),"V3 exact harvested grade trade"):
            return false
        print("V3 ACTUAL GRADED SALE "+JSON.stringify(sale["receipt"]))
    print("V3 GRADED HERB FORMULA AND STOCK CONTRACT PASS "+JSON.stringify({"purity":profile["purity"],"output_bonus":profile["bonus"],"count":45}))
    return true


# Continue the earned fixture: collect the actual material if required.
# No stock, cash, level, skill or special seed is injected into this state.
func _v3_environment_fixture(state: SimulationState, worker_id: StringName) -> bool:
    var buildings := BuildingSystem.new()
    var workforce := WorkforceSystem.new()
    var wh := WarehouseSystem.new()
    var adapter = load("res://src/simulation/economy/economy_v3_r1_r3.gd")
    if not _check(adapter != null,"V3 environment adapter"):
        return false
    for pair in [[BuildingSystem.TYPE_MINE,WorkforceSystem.PROF_MINING,"thanh_thiet",300],[BuildingSystem.TYPE_LINH_FOREST,WorkforceSystem.PROF_FORESTRY,"linh_moc",200]]:
        if wh.v3_available_quantity(state,StringName(pair[2])) >= int(pair[3]):
            continue
        var source := buildings.primary_building(state,StringName(pair[0]))
        if not _check(source != null and workforce.assign_group(state,worker_id,source.worker_group_id) and workforce.assign_worksite(state,worker_id,source.id),"V3 assign actual environment source"):
            return false
        var actor: DiscipleState = state.disciples[worker_id]
        var order := workforce.perform_work(state,actor,StringName(pair[1]))
        var job := buildings.active_resource_timer_for_worker(state,worker_id)
        if not _check(bool(order.get("ok",false)) and not job.is_empty(),"V3 paid source work for environment"):
            return false
        state.tick = int(job["finish_tick"])
        buildings._process_resource_timers(state,source)
    var forge := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if not _check(workforce.assign_group(state,worker_id,forge.worker_group_id) and workforce.assign_worksite(state,worker_id,forge.id),"V3 assign tool crafter"):
        return false
    var tool_id := &"tool:herbalism:r1"
    var ore := wh.v3_quantity(state,&"thanh_thiet")
    var wood := wh.v3_quantity(state,&"linh_moc")
    var order := R24EarnedGear.start_order(state,worker_id,str(tool_id),"v3_field_tool")
    if not _check(bool(order.get("ok",false)) and wh.v3_quantity(state,&"thanh_thiet") == ore-200 and wh.v3_quantity(state,&"linh_moc") == wood-100,"V3 actual paid field tool: "+str(order)):
        return false
    var service := SaveService.new()
    if not _check(service.save_to_path(state,SAVE_PATH) == OK,"V3 in-flight tool Save"):
        return false
    state = service.load_from_path(SAVE_PATH)
    if not _check(state != null,"V3 tool cold reload"):
        return false
    forge = buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    state.tick = int(order["finish_tick"])
    R24EarnedGear.process_site(state,forge)
    var tool_receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(order["job_id"]),{})
    if not _check(wh.quantity(state,tool_id) == 1 and int(tool_receipt.get("labor_base",0)) == 120,"V3 actual role tool output"):
        return false
    var field := buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    if not _check(workforce.assign_group(state,worker_id,field.worker_group_id) and workforce.assign_worksite(state,worker_id,field.id),"V3 assign actual field project worker"):
        return false
    var worker: DiscipleState = state.disciples[worker_id]
    if not _check(bool(buildings.equip_v3_field_tool(state,worker_id,1).get("ok",false)) and worker.v3_herbalism_tool == 1 and wh.quantity(state,tool_id) == 0,"V3 owned tool transfer"):
        return false
    if not _check(not bool(buildings.start_v3_special_field_action(state,field.id,&"plot_001",worker_id,&"ngoc_linh_thao","plant").get("ok",false)),"V3 no free special seed"):
        return false
    if wh.v3_available_quantity(state,&"thanh_linh_thao") < 100:
        var planted := buildings.perform_spirit_field_step(state,worker,1.0)
        if not _check(bool(planted.get("ok",false)),"V3 earn soil herb"):
            return false
        state.tick = int(planted["finish_tick"])
        buildings._process_spirit_field_plots(state,field)
        var crop: Dictionary = {}
        for row in buildings.spirit_field_plots(state,field):
            if str(row["plot_id"]) == str(planted["plot_id"]):
                crop = row
                break
        state.tick = int(crop["finish_tick"])
        buildings._process_spirit_field_plots(state,field)
        var harvest := buildings.perform_spirit_field_step(state,worker,1.0)
        if not _check(bool(harvest.get("ok",false)),"V3 earn soil herb harvest"):
            return false
        state.tick = int(harvest["finish_tick"])
        buildings._process_spirit_field_plots(state,field)
    var before := wh.v3_quantity(state,&"thanh_linh_thao")
    var project := buildings.start_v3_field_project(state,field.id,&"plot_001",worker_id,&"thanh_linh_thao","wood")
    if not _check(bool(project.get("ok",false)) and wh.v3_quantity(state,&"thanh_linh_thao") == before-100,"V3 real soil paid admission: "+str(project)):
        return false
    if not _v3_field_visual_snapshot(state,"soil"):
        return false
    if not _check(service.save_to_path(state,SAVE_PATH) == OK,"V3 soil job save"):
        return false
    state = service.load_from_path(SAVE_PATH)
    if not _check(state != null,"V3 soil cold reload"):
        return false
    field = buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    worker = state.disciples[worker_id]
    state.tick = int(project["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var env: Dictionary = field.production_state.get("v3_plot_environment",{}).get("plot_001",{})
    var soil_receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(project["job_id"]),{})
    if not _check(int(env.get("soil",0)) == 1 and worker.v3_herbalism_tool == 1 and int(soil_receipt.get("labor_base",0)) == 60,"V3 soil and tool persisted actual delivery"):
        return false
    if not _check(str(buildings.spirit_field_plots(state,field)[0].get("status","")) == "empty" and not buildings.disciple_has_active_spirit_plot(state,worker.id,field),"V3 paid soil releases plot and worker"):
        return false
    var after_project := JSON.stringify(state.to_dict())
    buildings._process_spirit_field_plots(state,field)
    if not _check(JSON.stringify(state.to_dict()) == after_project,"V3 soil terminal replay no duplicate wages, XP or material"):
        return false
    if not _check(buildings.set_v3_field_technique(state,field.id,&"plot_001","duong_linh"),"V3 choose real technique"):
        return false
    var seeded := buildings.perform_spirit_field_step(state,worker,1.0)
    if not bool(seeded.get("ok",false)):
        # Only on a failed admission: expose actual gate and conserved state.
        # Do not grant cash, force a crop, refill Qi or relax a worker gate.
        var main_hall := buildings.primary_building(state,BuildingSystem.TYPE_MAIN_HALL)
        print("V3 FIELD IMPROVED SOW BLOCKER "+JSON.stringify({"result":seeded,"tick":state.tick,"field_id":str(field.id),"field_status":str(field.status),"field_level":field.level,"worker_id":str(worker.id),"worksite":str(worker.worksite_building_id),"group":str(worker.work_group_id),"active_workers":buildings.active_worker_ids(state,field),"worker_hp":worker.hp,"worker_injury":worker.injury_level,"worker_region":str(worker.region_id),"worker_busy":R24EarnedGear.worker_busy(state,worker.id),"worker_cycle":worker.work_cycle_state,"available_cash":EconomySystem.new().r24_available_cash(state),"sect_cash":state.sect.spirit_stones,"qi":buildings.v3_field_qi(state),"raw_qi":main_hall.production_state.get("v3_field_qi_source",{}) if main_hall != null else {},"environment":field.production_state.get("v3_plot_environment",{}),"preferences":field.production_state.get("plot_crop_preferences",{}),"seed_stock":field.production_state.get("r9_seeds",{}),"plant_sequence":field.production_state.get("plant_sequence",0),"plots":field.production_state.get("plots",[])}))
        return _check(false,"V3 improved plot sow: "+str(seeded))
    var frozen: Dictionary = buildings.spirit_field_plots(state,field)[0].get("v3_environment",{})
    if not _check(int(frozen.get("soil",0)) == 1 and int(frozen.get("tool_grade",0)) == 1 and str(frozen.get("technique","")) == "duong_linh" and float(frozen.get("grade_score",0.0)) >= 0.12-0.000001,"V3 real soil/tool/tech quality snapshot"):
        return false
    if not _check(buildings.cancel_spirit_plot(state,field.id,&"plot_001") and not buildings.cancel_spirit_plot(state,field.id,&"plot_001"),"V3 soil crop cancellation no replay"):
        return false
    # Prove actual delivery after the paid improvement, not just admission.
    # The existing cancelled packet and paid care remain authoritative.
    var graded_before := 0
    for grade in range(1,5):
        graded_before += wh.v3_quantity(state,ResourceRegistry.v3_crop_grade_id(&"thanh_linh_thao",grade))
    var improved := buildings.perform_spirit_field_step(state,worker,1.0)
    if not _check(bool(improved.get("ok",false)) and str(improved.get("plot_id","")) == "plot_001","V3 improved resow after lawful cancel: "+str(improved)):
        return false
    state.tick = int(improved["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var growing: Dictionary = buildings.spirit_field_plots(state,field)[0]
    if not _check(str(growing.get("r9_phase","")) == "grow" and str(growing.get("assigned_worker_id","")).is_empty(),"V3 improved crop releases worker during passive growth"):
        return false
    state.tick = int(growing["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var picked := buildings.perform_spirit_field_step(state,worker,1.0)
    if not _check(bool(picked.get("ok",false)) and str(picked.get("work_kind","")) == "r9_harvest","V3 improved real harvest: "+str(picked)):
        return false
    if not _v3_field_visual_snapshot(state,"harvest_leaf"):
        return false
    state.tick = int(picked["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var harvested: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(growing["economy_a_wage_job_id"]),{}).get("delivery",{})
    var actual_units := 0
    for id in harvested.get("outputs_v3",{}):
        if not _check(ResourceRegistry.v3_crop_base(StringName(id)) == &"thanh_linh_thao","V3 improved crop output identity"):
            return false
        actual_units += int(harvested["outputs_v3"][id])
    var graded_after := 0
    for grade in range(1,5):
        graded_after += wh.v3_quantity(state,ResourceRegistry.v3_crop_grade_id(&"thanh_linh_thao",grade))
    if not _check(actual_units > 0 and graded_after-graded_before == actual_units and float(harvested.get("grade_score",0.0)) >= 0.12-0.000001,"V3 improved earned delivery: "+str(harvested)):
        return false
    if not _check(service.save_to_path(state,SAVE_PATH) == OK,"V3 improved crop delivery save"):
        return false
    state = service.load_from_path(SAVE_PATH)
    if not _check(state != null,"V3 improved crop delivery cold reload"):
        return false
    field = buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    buildings._process_spirit_field_plots(state,field)
    var replay_total := 0
    for grade in range(1,5):
        replay_total += wh.v3_quantity(state,ResourceRegistry.v3_crop_grade_id(&"thanh_linh_thao",grade))
    if not _check(replay_total == graded_after,"V3 improved harvest cold replay no duplicate"):
        return false
    if not _v3_field_visual_r1(state,worker_id) or not _v3_field_visual_extras(state,worker_id):
        return false
    print("V3 IMPROVED FIELD ACTUAL HARVEST PASS "+JSON.stringify(harvested))
    # Source-contract checks for all special species, not earned high-level
    # crop acceptance. No grant of rare samples or progressed worker levels.
    var count := 0
    for id in ResourceRegistry.V3_SPECIAL_HERBS:
        var plan: Dictionary = adapter.special_field_plan(StringName(id))
        if not _check(not plan.is_empty() and WarehouseSystem.v3_unit_scale(StringName(id)) == 100,"V3 special plan "+str(id)):
            return false
        var usable := 0
        for row in adapter.table("medicine"):
            var alt: Dictionary = adapter.special_medicine_row(row,StringName(id))
            if alt.is_empty():
                continue
            usable += 1
            if not _check(int(alt["base_bom"].get(id,0)) == 100 and bool(MedicineResourceSourceV1.routes_for_requirements(adapter.merged_medicine_bom(alt)).get("ok",false)),"V3 special exact consumer "+str(id)):
                return false
        if not _check(usable > 0,"V3 special source without consumer "+str(id)):
            return false
        count += 1
    var economics: Dictionary = {}
    for row in [["thanh_linh_qua",160,80,100,50,70,45],["tu_van_linh_diep",215,125,200,100,125,75],["huyen_can",180,90,150,75,100,55]]:
        var id := StringName(row[0])
        var legacy_plan: Dictionary = adapter.special_field_plan(id,1)
        var current: Dictionary = adapter.special_field_plan(id)
        var old_work := int(legacy_plan["plant_work"])+int(legacy_plan["cap"])*int(legacy_plan["harvest_work"])
        var old_care := int(legacy_plan["care"])+int(legacy_plan["cap"])*int(legacy_plan["harvest_cost"])
        var new_work := int(current["plant_work"])+int(current["cap"])*int(current["harvest_work"])
        var new_care := int(current["care"])+int(current["cap"])*int(current["harvest_cost"])
        if not _check(old_work == int(row[1]) and old_care == int(row[2]) and new_work == int(row[5]) and new_care == int(row[6]) and new_work < int(row[3]) and new_care < int(row[4]),"V3 perennial lower-work/care "+str(id)):
            return false
        for key in ["yield","maturity","interval","cap","facility","profession","prep"]:
            if not _check(legacy_plan[key] == current[key],"V3 perennial preserved biological/source gate "+str(id)+":"+key):
                return false
        if int(current["cap"]) > 1:
            if not _check(int(buildings._v3_special_work_plan(legacy_plan,"rejuvenate")["work"]) == 60 and int(buildings._v3_special_work_plan(current,"rejuvenate")["work"]) < 60,"V3 old/new rejuvenation contracts "+str(id)):
                return false
        economics[str(id)] = {"old_work":old_work,"new_work":new_work,"old_care":old_care,"new_care":new_care}
    print("V3 PERENNIAL ECONOMIC CONTRACT PASS "+JSON.stringify(economics))
    print("V3 LIVE FIELD ENVIRONMENT PASS "+JSON.stringify({"tool":tool_receipt,"soil":soil_receipt,"environment":frozen,"special_source_contracts":count,"earned_special_harvest":false}))
    return _v3_perennial_gated_transaction_fixture(state,worker_id)


# Isolated clone of earned R1 transaction state; Lv4/P5 are controlled fixture
# preconditions only. All subsequent seed/material/cash/Qi/harvests are real.
func _v3_perennial_gated_transaction_fixture(earned: SimulationState, worker_id: StringName) -> bool:
    var state := SimulationState.from_dict(earned.to_dict().duplicate(true))
    var buildings := BuildingSystem.new()
    var wh := WarehouseSystem.new()
    var field := buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    var worker: DiscipleState = state.disciples[worker_id]
    field.level = 4
    worker.profession_xp["herbalism"] = maxf(float(worker.profession_xp.get("herbalism",0.0)),600.0)
    var species := &"thanh_linh_qua"
    var service := SaveService.new()
    var base_before := wh.v3_quantity(state,&"thanh_linh_thao")
    var survey := buildings.start_v3_special_field_action(state,field.id,&"plot_001",worker_id,species,"survey")
    if not _check(bool(survey.get("ok",false)) and wh.v3_quantity(state,&"thanh_linh_thao") == base_before-100,"V3 perennial paid survey fixture: "+str(survey)):
        return false
    if not _v3_field_visual_snapshot(state,"survey"):
        return false
    state.tick = int(survey["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    if not _check(int(field.production_state.get("r9_seeds",{}).get(str(species),0)) == 1 and int(state.sect.economy_a_receipts.get("wage:"+str(survey["job_id"]),{}).get("labor_base",0)) == 30,"V3 perennial seed from paid survey"):
        return false
    var plant := buildings.start_v3_special_field_action(state,field.id,&"plot_001",worker_id,species,"plant")
    if not _check(bool(plant.get("ok",false)) and int(field.production_state.get("r9_seeds",{}).get(str(species),0)) == 0,"V3 perennial real seed debit: "+str(plant)):
        return false
    if not _check(service.save_to_path(state,SAVE_PATH) == OK,"V3 perennial v2 in-flight save"):
        return false
    state = service.load_from_path(SAVE_PATH)
    if not _check(state != null,"V3 perennial v2 cold reload"):
        return false
    field = buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    state.tick = int(plant["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    if not _check(int(state.sect.economy_a_receipts.get("wage:"+str(plant["job_id"]),{}).get("labor_base",0)) == 30 and not buildings.disciple_has_active_spirit_plot(state,worker_id,field),"V3 perennial planting releases worker"):
        return false
    var harvested_total := 0
    for cycle in range(5):
        for segment in range(10):
            var plot: Dictionary = buildings.spirit_field_plots(state,field)[0]
            if str(plot.get("r9_phase","")) == "v3_special_ready":
                break
            state.tick = maxi(state.tick,int(plot["finish_tick"]))
            buildings._process_spirit_field_plots(state,field)
        var pick := buildings.start_v3_special_field_action(state,field.id,&"plot_001",worker_id,species,"harvest")
        if not _check(bool(pick.get("ok",false)),"V3 perennial harvest "+str(cycle)+": "+str(pick)):
            return false
        if cycle == 4 and not _v3_field_visual_snapshot(state,"perennial"):
            return false
        state.tick = int(pick["finish_tick"])
        buildings._process_spirit_field_plots(state,field)
        var receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(pick["job_id"]),{})
        var units := 0
        for id in receipt.get("delivery",{}).get("outputs_v3",{}):
            if not _check(ResourceRegistry.v3_crop_base(StringName(id)) == species,"V3 perennial grade identity"):
                return false
            units += int(receipt["delivery"]["outputs_v3"][id])
        if not _check(units == 600 and int(receipt.get("labor_base",0)) == 8 and int(receipt.get("delivery",{}).get("plan_version",0)) == 2,"V3 perennial revised harvest "+str(cycle)):
            return false
        harvested_total += units
    var spent: Dictionary = buildings.spirit_field_plots(state,field)[0]
    if not _check(str(spent.get("r9_phase","")) == "v3_special_spent" and harvested_total == 3000 and not buildings.disciple_has_active_spirit_plot(state,worker_id,field),"V3 perennial five-harvest cap"):
        return false
    var before := wh.v3_quantity(state,species)
    var renew := buildings.start_v3_special_field_action(state,field.id,&"plot_001",worker_id,species,"rejuvenate")
    if not _check(bool(renew.get("ok",false)) and wh.v3_quantity(state,species) == before-100,"V3 perennial paid rejuvenation: "+str(renew)):
        return false
    if not _v3_field_visual_snapshot(state,"rejuvenate"):
        return false
    state.tick = int(renew["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var regrown: Dictionary = buildings.spirit_field_plots(state,field)[0]
    if not _check(str(regrown.get("r9_phase","")) == "v3_special_grow" and int(regrown.get("v3_special",{}).get("count",-1)) == 0 and int(state.sect.economy_a_receipts.get("wage:"+str(renew["job_id"]),{}).get("labor_base",0)) == 25,"V3 perennial rejuvenation restarts maturity"):
        return false
    print("V3 PERENNIAL GATED TRANSACTION PASS "+JSON.stringify({"species":str(species),"harvested":harvested_total,"harvests":5,"work":70,"care":45,"rejuvenation_work":25,"rejuvenation_input":100,"gate_fixture":true,"earned_level":false}))
    return _v3_special_consumer_fixture(state,worker_id) and _v3_mutation_and_late_field_fixture(earned,worker_id)


# Actual crop -> existing alchemy consumer, with exact debit, frozen job,
# cold load and receipt replay. The source tree was earned by paid work
# in the controlled gate scenario above, not granted into Warehouse.
func _v3_special_consumer_fixture(state: SimulationState, worker_id: StringName) -> bool:
    var buildings := BuildingSystem.new()
    var workforce := WorkforceSystem.new()
    var wh := WarehouseSystem.new()
    var field := buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    var actor: DiscipleState = state.disciples[worker_id]
    var hall := buildings.primary_building(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    # Earn any remaining normal Q1 from the actual field; plot 1 is now
    # growing passively and the worker can tend a different ordinary plot.
    for attempt in range(5):
        if wh.v3_available_quantity(state,&"thanh_linh_thao") >= 200:
            break
        if not _check(not _v3_paid_crop(state,field,actor,&"plot_002",&"thanh_linh_thao").is_empty(),"V3 ordinary supply for alternate brew"):
            return false
    if wh.v3_available_quantity(state,&"linh_moc") < 50:
        var forest := buildings.primary_building(state,BuildingSystem.TYPE_LINH_FOREST)
        if not _check(forest != null and workforce.assign_group(state,worker_id,forest.worker_group_id) and workforce.assign_worksite(state,worker_id,forest.id),"V3 assign real wood source for alternate brew"):
            return false
        var gathered := workforce.perform_work(state,actor,WorkforceSystem.PROF_FORESTRY)
        var job := buildings.active_resource_timer_for_worker(state,worker_id)
        if not _check(bool(gathered.get("ok",false)) and not job.is_empty(),"V3 actual alternate brew wood"):
            return false
        state.tick = int(job["finish_tick"])
        buildings._process_resource_timers(state,forest)
    if not _check(hall != null and workforce.assign_group(state,worker_id,hall.worker_group_id) and workforce.assign_worksite(state,worker_id,hall.id),"V3 assign alternate alchemist"):
        return false
    if not _check(buildings.set_alchemy_recipe(state,hall.id,&"sx02_recipe_heal_r01") and bool(buildings.set_alchemy_quality(state,hall.id,1).get("ok",false)) and buildings.set_v3_herb_grade_policy(state,hall.id,false) and buildings.set_v3_special_alchemy(state,hall.id,&"thanh_linh_qua"),"V3 choose real alternate BOM"):
        return false
    var requirements := buildings.v3_alchemy_requirements(state,hall)
    if not _check(int(requirements.get("thanh_linh_qua",0)) == 100 and int(requirements.get("thanh_linh_thao",0)) == 200 and int(requirements.get("linh_moc",0)) == 50,"V3 exact alternate quote: "+str(requirements)):
        return false
    var prior: Dictionary = {}
    for id in requirements:
        prior[id] = wh.v3_quantity(state,StringName(id))
    var pill := MedicineCatalogueV2.item_id(MedicineCatalogueV2.FAMILY_HEAL,1,1)
    var pills_before := wh.quantity(state,pill)
    var level := workforce.profession_level_for_state(state,actor,WorkforceSystem.PROF_ALCHEMY)
    var result := buildings.perform_alchemy_step(state,actor,level,1.0,1.0)
    var job: Dictionary = result.get("job",{})
    if not _check(bool(result.get("ok",false)) and str(job.get("v3_special_ingredient","")) == "thanh_linh_qua","V3 real alternate brew admission: "+str(result)):
        return false
    for id in requirements:
        if not _check(wh.v3_quantity(state,StringName(id)) == int(prior[id])-int(requirements[id]),"V3 exact alternate debit "+str(id)):
            return false
    var service := SaveService.new()
    if not _check(service.save_to_path(state,SAVE_PATH) == OK,"V3 alternate brew cold-save"):
        return false
    state = service.load_from_path(SAVE_PATH)
    if not _check(state != null,"V3 alternate brew cold-load"):
        return false
    hall = buildings.primary_building(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    state.tick = int(job["finish_tick"])
    buildings._process_alchemy_jobs(state,hall)
    var receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(job["job_id"]),{})
    var delivery: Dictionary = receipt.get("delivery",{})
    if not _check(str(delivery.get("special_ingredient","")) == "thanh_linh_qua" and int(delivery.get("inputs_v3",{}).get("thanh_linh_qua",0)) == 100 and wh.quantity(state,pill) == pills_before+30,"V3 actual alternate brew delivery: "+str(receipt)):
        return false
    buildings._process_alchemy_jobs(state,hall)
    if not _check(wh.quantity(state,pill) == pills_before+30,"V3 alternate brew no double delivery"):
        return false
    print("V3 EARNED SPECIAL BOM CONSUMPTION PASS "+JSON.stringify(delivery))
    return true

# Existing paid ordinary plant/grow/harvest transaction; no forced stock,
# output, mutations, seeds, worker experience or receipt manipulation.
func _v3_paid_crop(state: SimulationState, field: BuildingState, actor: DiscipleState, plot_id: StringName, crop: StringName, visual_tag: String="") -> Dictionary:
    var buildings := BuildingSystem.new()
    if not bool(buildings.set_spirit_plot_crop(state,field.id,plot_id,crop).get("ok",false)):
        return {}
    var sow := buildings.perform_spirit_field_step(state,actor,1.0)
    if not bool(sow.get("ok",false)) or str(sow.get("plot_id","")) != str(plot_id):
        print("V3 paid crop admission ",JSON.stringify(sow))
        return {}
    state.tick = int(sow["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var growing: Dictionary = {}
    for plot in buildings.spirit_field_plots(state,field):
        if str(plot["plot_id"]) == str(plot_id):
            growing = plot
            break
    if str(growing.get("r9_phase","")) != "grow":
        return {}
    state.tick = int(growing["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var pick := buildings.perform_spirit_field_step(state,actor,1.0)
    if not bool(pick.get("ok",false)) or str(pick.get("work_kind","")) != "r9_harvest" or str(pick.get("plot_id","")) != str(plot_id):
        return {}
    if not visual_tag.is_empty() and not _v3_field_visual_snapshot(state,visual_tag):
        return {}
    state.tick = int(pick["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    return state.sect.economy_a_receipts.get("wage:"+str(growing["economy_a_wage_job_id"]),{}).get("delivery",{})

# One bounded controlled-gate scenario: 30 maximum genuine research cycles,
# actual seed propagation and R2/R3 sources. The prerequisites are fixture
# gates only; this does not prove natural R1->R3 leveling or market ROI.
func _v3_mutation_and_late_field_fixture(earned: SimulationState, worker_id: StringName) -> bool:
    var state := SimulationState.from_dict(earned.to_dict().duplicate(true))
    var buildings := BuildingSystem.new()
    var wh := WarehouseSystem.new()
    var field := buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    var actor: DiscipleState = state.disciples[worker_id]
    var hall := buildings.primary_building(state,BuildingSystem.TYPE_MAIN_HALL)
    field.level = 5
    actor.profession_xp["herbalism"] = maxf(float(actor.profession_xp.get("herbalism",0.0)),2400.0)
    var species := &"ngoc_linh_thao"
    var start_stock := wh.v3_quantity(state,species)
    if not _check(buildings.set_v3_field_technique(state,field.id,&"plot_001","di_bien"),"V3 research technique"):
        return false
    var research_cycles := 0
    for cycle in range(30):
        var receipt := _v3_paid_crop(state,field,actor,&"plot_001",&"thanh_linh_thao")
        if not _check(not receipt.is_empty(),"V3 paid mutation cycle "+str(cycle)):
            return false
        research_cycles += 1
        var mutation: Dictionary = receipt.get("mutation",{})
        if not _check(bool(mutation.get("research",false)) and int(mutation.get("cycles",0)) == research_cycles,"V3 research progresses on paid delivery"):
            return false
        if bool(mutation.get("sample",false)):
            if not _check(int(receipt.get("outputs_v3",{}).get(str(species),0)) == 100 and wh.v3_quantity(state,species) == start_stock+100,"V3 real converted mutation lot"):
                return false
            break
    var progress: Dictionary = hall.production_state.get("v3_mutation_progress",{}).get(str(species),{})
    if not _check(bool(progress.get("found",false)) and research_cycles <= 30 and wh.v3_quantity(state,species) == start_stock+100,"V3 research guarantee within 30 paid cycles"):
        return false
    var nursery := buildings.start_v3_special_field_action(state,field.id,&"plot_001",worker_id,species,"nursery")
    if not _check(bool(nursery.get("ok",false)) and wh.v3_quantity(state,species) == start_stock,"V3 mutation paid propagation: "+str(nursery)):
        return false
    if not _v3_field_visual_snapshot(state,"nursery"):
        return false
    state.tick = int(nursery["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var plant := buildings.start_v3_special_field_action(state,field.id,&"plot_001",worker_id,species,"plant")
    if not _check(bool(plant.get("ok",false)),"V3 mutation real seed planting: "+str(plant)):
        return false
    state.tick = int(plant["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var picked := _v3_finish_special_growth(state,field,worker_id,species)
    if not _check(int(picked.get("outputs_v3",{}).get(str(species),0)) == 300 and wh.v3_quantity(state,species) == start_stock+300 and int(field.production_state.get("r9_seeds",{}).get(str(species),0)) == 1,"V3 actual mutant harvest and returned seed: "+str(picked)):
        return false
    var released: Dictionary = buildings.spirit_field_plots(state,field)[0]
    if not _check(str(released.get("status","")) == "empty" and not buildings.disciple_has_active_spirit_plot(state,worker_id,field),"V3 one-harvest mutation returns seed and automatically clears plot"):
        return false
    if not _check(not bool(buildings.start_v3_special_field_action(state,field.id,&"plot_001",worker_id,species,"clear").get("ok",false)),"V3 reject redundant clear on already empty plot"):
        return false
    print("V3 ACTUAL MUTATION LIFECYCLE PASS "+JSON.stringify({"species":str(species),"paid_research_cycles":research_cycles,"output":picked,"gate_fixture":true}))
    # R2 ordinary crop and R3 perennial actual transactions with controlled
    # field/profession/realm gates. Do not grant any source materials.
    field.level = 10
    actor.profession_xp["herbalism"] = maxf(float(actor.profession_xp.get("herbalism",0.0)),5400.0)
    actor.v2_realm_progress["cultivation"]["realm"] = 2
    if not _check(bool(DiscipleRealmProgressV2.sync_live_hp(actor).get("ok",false)) and buildings.set_v3_field_technique(state,field.id,&"plot_001","normal"),"V3 controlled late Field prerequisites"):
        return false
    var r2 := _v3_paid_crop(state,field,actor,&"plot_001",&"tu_van_thao")
    var r2_units := 0
    for id in r2.get("outputs_v3",{}):
        if ResourceRegistry.v3_crop_base(StringName(id)) == &"tu_van_thao":
            r2_units += int(r2["outputs_v3"][id])
    if not _check(r2_units > 0,"V3 actual R2 crop delivery: "+str(r2)):
        return false
    for attempt in range(4):
        if wh.v3_available_quantity(state,&"tu_van_thao") >= 100:
            break
        if not _check(not _v3_paid_crop(state,field,actor,&"plot_001",&"tu_van_thao").is_empty(),"V3 R3 actual Q1 supply"):
            return false
    var root_crop := &"huyen_can"
    var survey := buildings.start_v3_special_field_action(state,field.id,&"plot_001",worker_id,root_crop,"survey")
    if not _check(bool(survey.get("ok",false)),"V3 R3 paid survey: "+str(survey)):
        return false
    state.tick = int(survey["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    plant = buildings.start_v3_special_field_action(state,field.id,&"plot_001",worker_id,root_crop,"plant")
    if not _check(bool(plant.get("ok",false)),"V3 R3 paid planting: "+str(plant)):
        return false
    state.tick = int(plant["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var root_delivery := _v3_finish_special_growth(state,field,worker_id,root_crop)
    var root_units := 0
    for id in root_delivery.get("outputs_v3",{}):
        if ResourceRegistry.v3_crop_base(StringName(id)) == root_crop:
            root_units += int(root_delivery["outputs_v3"][id])
    if not _check(root_units == 3000 and int(field.production_state.get("r9_seeds",{}).get(str(root_crop),0)) == 1,"V3 R3 actual root harvest and seed: "+str(root_delivery)):
        return false
    print("V3 R2 R3 GATED FIELD TRANSACTIONS PASS "+JSON.stringify({"r2_units":r2_units,"r3_units":root_units,"gate_fixture":true,"earned_level":false}))
    return true

func _v3_finish_special_growth(state: SimulationState, field: BuildingState, worker_id: StringName, species: StringName) -> Dictionary:
    var buildings := BuildingSystem.new()
    for segment in range(40):
        var plot: Dictionary = buildings.spirit_field_plots(state,field)[0]
        if str(plot.get("r9_phase","")) == "v3_special_ready":
            break
        if str(plot.get("r9_phase","")) != "v3_special_grow":
            return {}
        state.tick = maxi(state.tick+1,int(plot["finish_tick"]))
        buildings._process_spirit_field_plots(state,field)
    var harvest := buildings.start_v3_special_field_action(state,field.id,&"plot_001",worker_id,species,"harvest")
    if not bool(harvest.get("ok",false)):
        print("V3 special harvest admission ",JSON.stringify(harvest))
        return {}
    if species==&"huyen_can" and not _v3_field_visual_snapshot(state,"harvest_root"):
        return {}
    state.tick = int(harvest["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    return state.sect.economy_a_receipts.get("wage:"+str(harvest["job_id"]),{}).get("delivery",{})

# Explicit GUI evidence from canonical transactions on a disposable clone.
# No new assets/stock/experience injected: a growing herb and an admitted
# grain planting, with the actual earned inventory and restored soil.
func _v3_field_visual_r1(earned: SimulationState, worker_id: StringName) -> bool:
    if OS.get_environment("TMB_FIELD_VISUAL_DIR").is_empty():
        return true
    var state := SimulationState.from_dict(earned.to_dict().duplicate(true))
    var buildings := BuildingSystem.new()
    var field := buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    var actor: DiscipleState = state.disciples[worker_id]
    if not _check(bool(buildings.set_spirit_plot_crop(state,field.id,&"plot_001",&"thanh_linh_thao").get("ok",false)),"Field art choose first real crop"):
        return false
    var first := buildings.perform_spirit_field_step(state,actor,1.0)
    if not _check(bool(first.get("ok",false)) and str(first.get("plot_id","")) == "plot_001","Field art actual first planting "+str(first)):
        return false
    state.tick = int(first["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    if not _check(str(buildings.spirit_field_plots(state,field)[0].get("r9_phase","")) == "grow","Field art actual growing phase"):
        return false
    if not _check(bool(buildings.set_spirit_plot_crop(state,field.id,&"plot_002",&"linh_coc").get("ok",false)),"Field art choose real second crop"):
        return false
    var second := buildings.perform_spirit_field_step(state,actor,1.0)
    if not _check(bool(second.get("ok",false)) and str(second.get("plot_id","")) == "plot_002","Field art actual second planting "+str(second)):
        return false
    var ids:=state.disciples.keys()
    ids.sort()
    var indoor:=0
    var workforce:=WorkforceSystem.new()
    var jobs:=preload("res://src/presentation/p3/at13_job_binding.gd").build_index(state)
    for id in ids:
        if StringName(id)==worker_id or jobs.has(str(id)):
            continue
        var member: DiscipleState=state.disciples[id]
        if not preload("res://src/presentation/p3/at13_job_binding.gd").ready_worker(member) or member.active_job_id!=&"" or member.worksite_building_id!=&"" or not member.work_cycle_state.is_empty() or not member.work_progress.is_empty() or member.current_action not in [&"IDLE",&"EVALUATE",&"HOLD"]:
            continue
        if not workforce.assign_group(state,member.id,field.worker_group_id):
            continue
        indoor+=1
        if indoor>=2:
            break
    if not _check(indoor>0,"V9 isolated visual fixture requires an existing idle herbalist (no manufactured actor)"):
        return false
    print("V9 INDOOR VISUAL FIXTURE actual admitted idle members=",indoor)
    return _v3_field_visual_snapshot(state,"r1")

# Extra occupations use separate disposable clones and the actual paid
# APIs. Controlled Hall/Field gates are not an earned progression claim.
func _v3_field_visual_extras(earned: SimulationState, worker_id: StringName) -> bool:
    if OS.get_environment("TMB_FIELD_FULL_OCCUPATION")!="1" or OS.get_environment("TMB_FIELD_VISUAL_DIR").is_empty():
        return true
    var buildings:=BuildingSystem.new()
    var grain:=SimulationState.from_dict(earned.to_dict().duplicate(true))
    var field:=buildings.primary_building(grain,BuildingSystem.TYPE_SPIRIT_FIELD)
    var actor: DiscipleState=grain.disciples[worker_id]
    if not _check(not _v3_paid_crop(grain,field,actor,&"plot_001",&"linh_coc","harvest_grain").is_empty(),"LD05 actual paid grain harvest fixture"):
        return false
    var state:=SimulationState.from_dict(earned.to_dict().duplicate(true))
    field=buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    var hall:=buildings.primary_building(state,BuildingSystem.TYPE_MAIN_HALL)
    if not _check(field!=null and hall!=null,"LD05 actual branch intake buildings"):
        return false
    field.level=maxi(field.level,4)
    hall.level=maxi(hall.level,4)
    var workforce:=WorkforceSystem.new()
    var wh:=WarehouseSystem.new()
    for pair in [[BuildingSystem.TYPE_MINE,WorkforceSystem.PROF_MINING,"thanh_thiet"],[BuildingSystem.TYPE_LINH_FOREST,WorkforceSystem.PROF_FORESTRY,"linh_moc"]]:
        var material:=StringName(pair[2])
        if wh.v3_available_quantity(state,material)>=500:
            continue
        var site:=buildings.primary_building(state,StringName(pair[0]))
        if not _check(site!=null and workforce.assign_group(state,worker_id,site.worker_group_id) and workforce.assign_worksite(state,worker_id,site.id),"LD05 assign real branch material source"):
            return false
        actor=state.disciples[worker_id]
        for attempt in range(8):
            if wh.v3_available_quantity(state,material)>=500:
                break
            var order:=workforce.perform_work(state,actor,StringName(pair[1]))
            var job:=buildings.active_resource_timer_for_worker(state,worker_id)
            if not _check(bool(order.get("ok",false)) and not job.is_empty(),"LD05 paid branch material admission "+str(order)):
                return false
            state.tick=int(job["finish_tick"])
            buildings._process_resource_timers(state,site)
        if not _check(wh.v3_available_quantity(state,material)>=500,"LD05 paid branch material insufficient "+str(material)):
            return false
    if not _check(workforce.assign_group(state,worker_id,field.worker_group_id) and workforce.assign_worksite(state,worker_id,field.id),"LD05 assign actual branch worker"):
        return false
    var before_qi:=buildings.v3_field_qi(state)
    var before_wood:=wh.v3_quantity(state,&"linh_moc")
    var before_ore:=wh.v3_quantity(state,&"thanh_thiet")
    var branch:=buildings.start_v3_field_project(state,field.id,&"plot_001",worker_id,&"thanh_linh_thao","wood",true)
    if not _check(bool(branch.get("ok",false)) and wh.v3_quantity(state,&"linh_moc")==before_wood-500 and wh.v3_quantity(state,&"thanh_thiet")==before_ore-500,"LD05 real paid Qi branch admission "+str(branch)):
        return false
    if not _v3_field_visual_snapshot(state,"qi_branch"):
        return false
    state.tick=int(branch["finish_tick"])
    buildings._process_spirit_field_plots(state,field)
    var after_qi:=buildings.v3_field_qi(state)
    return _check(int(after_qi.get("branches",0))==int(before_qi.get("branches",0))+1 and state.sect.economy_a_receipts.has("wage:"+str(branch["job_id"])),"LD05 actual branch completion and receipt")


# Explicit visual evidence only. These are disposable fixture Saves.
func _v3_field_visual_snapshot(state: SimulationState, tag: String) -> bool:
    if tag not in ["r1","perennial"] and OS.get_environment("TMB_FIELD_FULL_OCCUPATION")!="1":
        return true
    var directory := OS.get_environment("TMB_FIELD_VISUAL_DIR")
    if directory.is_empty():
        return true
    if not _check(DirAccess.make_dir_recursive_absolute(directory) == OK,"V3 field visual snapshot directory"):
        return false
    return _check(SaveService.new().save_to_path(state,directory.path_join(tag+".json")) == OK,"V3 field visual snapshot "+tag)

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
