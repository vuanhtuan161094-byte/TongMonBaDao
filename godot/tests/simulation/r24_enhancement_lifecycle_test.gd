extends SceneTree

const SOURCE := "design.gear.r01.weapon"
const DEST := "design.gear.r02.weapon"

func _init() -> void:
    call_deferred("_run")

func _check(ok: bool, detail: String) -> bool:
    if not ok:
        push_error("R24 ENHANCEMENT LIFECYCLE: "+detail)
        quit(1)
    return ok

# Isolated QA fixtures only: no player resource grant or bypass.
func _item(id: String, template_id: String, grade: int, level: int) -> Dictionary:
    var row := R24EarnedGear.definition(template_id)
    return {"id":id,"recipe_id":template_id,"name":row["name"],"slot":row["slot"],
        "quality":R24EarnedGear.quality_key(grade,true),"path":"","element":"","stats":R24EarnedGear.flat_stats(row,grade,level,true),
        "price":int(row["value"]),"location":"storage","owner_id":"","r24_earned":true,
        "r24_quality_schema":2,"r24_grade":grade,"r24_enhancement":level,"r24_craft_job":"qa-fixture:"+id,"weapon_family":row["weapon_family"],
        "r24_affixes":[]}

func _finish(state: SimulationState, site: BuildingState, order: Dictionary) -> void:
    state.tick = int(order["finish_tick"])
    R24EarnedGear.process_site(state,site)

func _run() -> void:
    var state := P37Factory.create_state(3034124)
    var eco := EconomySystem.new()
    var buildings := BuildingSystem.new()
    var warehouse := WarehouseSystem.new()
    state.sect.equipment_enabled = true
    if not _check(bool(eco.enable_v1(state).get("ok",false)) and bool(eco.configure_v1(state,"r24_funded_jobs",true).get("ok",false)) and R24EarnedGear.enabled(state),"funded forge not enabled"): return
    state.sect.disciple_v2_birth_enabled = true
    state.sect.v2_training_enabled = true
    state.sect.v2_training_rules = DiscipleTrainingContentV2.canonical_rules()
    state.sect.disciple_capacity = state.disciples.size()+1
    var candidate := DiscipleGeneratorOpenPoints.new().generate_candidate(state,DiscipleGeneratorV2.SOURCE_ORDINARY,303811)
    if not _check(candidate != null and not candidate.v2_birth_profile.is_empty(),"candidate unavailable"): return
    state.recruitment_candidates[candidate.id] = candidate
    if not _check(bool(RecruitmentSystem.new().accept_candidate(state,candidate.id).get("ok",false)),"candidate admission"): return
    var worker: DiscipleState = state.disciples[candidate.id]
    var worker_id := worker.id
    var site := buildings.create_building(BuildingSystem.TYPE_R24_FORGE)
    site.level = maxi(1,int(R24EarnedGear.definition(SOURCE)["level"]))
    site.production_state = {"jobs":[],"blueprints":{},"learned":{},"sequence":0}
    state.buildings[str(site.id)] = site
    # Fixture starts with exactly one assigned forge worker; don't bypass
    # production slot availability or the canonical worker eligibility guard.
    for other in state.disciples.values():
        if other.id != worker_id and other.work_group_id == &"forge_hall":
            other.work_group_id = &""
            other.worksite_building_id = &""
    worker.work_group_id = site.worker_group_id
    worker.worksite_building_id = site.id
    state.sect.workforce_event_count += 1
    state.building_event_count += 1
    if not _check(site == buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE) and site.status == BuildingSystem.STATUS_ACTIVE and buildings.active_worker_ids(state,site).has(worker_id) and R24EarnedGear._available(state,worker),"forge fixture eligibility: "+str({"site":str(site.id),"status":str(site.status),"group":str(worker.work_group_id),"active":buildings.active_worker_ids(state,site),"id":str(worker_id),"ready":DiscipleRealmProgressV2.progression_ready(worker),"hp":worker.hp,"injury":worker.injury_level,"region":str(worker.region_id),"active_job":str(worker.active_job_id),"study":worker.v63_study_job,"work_cycle":worker.work_cycle_state,"busy":R24EarnedGear.worker_busy(state,worker_id),"timed":buildings.disciple_has_active_timed_recipe(state,worker_id),"plot":buildings.disciple_has_active_spirit_plot(state,worker_id),"body":DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,worker)})): return
    state.sect.spirit_stones = 10000
    if not _check(warehouse.add(state,&"thanh_thiet",100) and warehouse.add(state,&"linh_moc",100),"fixture warehouse setup"): return
    var crystal := &"r24.enhance.crystal.1"
    var ward := &"r24.enhance.ward.1"
    var before_crystals := warehouse.quantity(state,crystal)
    var before_cash := state.sect.spirit_stones
    var prod := R24EarnedGear.start_order(state,worker_id,SOURCE,"enhance_crystal")
    if not _check(bool(prod.get("ok",false)) and warehouse.quantity(state,crystal) == before_crystals and state.sect.spirit_stones < before_cash,"timed crystal admission: "+str(prod)): return
    var replay_job: Dictionary = site.production_state["jobs"][0].duplicate(true)
    _finish(state,site,prod)
    if not _check(warehouse.quantity(state,crystal) == before_crystals+4 and site.production_state["jobs"].is_empty(),"crystal production output"): return
    site.production_state["jobs"] = [replay_job]
    if not _check(not R24EarnedGear.validate_transaction_state(state).is_empty(),"settled job rejected at save boundary"): return
    var replay_xp := WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_FORGING)
    var replay_cash := state.sect.spirit_stones
    R24EarnedGear.process_site(state,site)
    if not _check(warehouse.quantity(state,crystal) == before_crystals+4 and site.production_state["jobs"].is_empty() and state.sect.spirit_stones == replay_cash and WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_FORGING) == replay_xp,"duplicate crystal output, XP and wage"): return
    var cancelled_order := R24EarnedGear.start_order(state,worker_id,SOURCE,"enhance_crystal")
    if not _check(bool(cancelled_order.get("ok",false)),"cancel fixture admission"): return
    var cancelled_job: Dictionary = site.production_state["jobs"][0].duplicate(true)
    var cancel_quote := R24EarnedGear.cancel_order_quote(state,str(cancelled_order["job_id"]))
    if not _check(bool(cancel_quote.get("ok",false)) and not bool(R24EarnedGear.cancel_order(state,str(cancelled_order["job_id"]),{}).get("ok",false)),"cancel confirmation"): return
    if not _check(bool(R24EarnedGear.cancel_order(state,str(cancelled_order["job_id"]),cancel_quote).get("ok",false)) and site.production_state["jobs"].is_empty() and not R24EarnedGear.worker_busy(state,worker_id),"cancel releases reservation"): return
    site.production_state["jobs"] = [cancelled_job]
    R24EarnedGear.process_site(state,site)
    if not _check(site.production_state["jobs"].is_empty() and warehouse.quantity(state,crystal) == before_crystals+4,"cancelled job replay rejected"): return
    var elapsed_order := R24EarnedGear.start_order(state,worker_id,SOURCE,"enhance_crystal")
    if not _check(bool(elapsed_order.get("ok",false)),"elapsed cancel admission"): return
    state.tick += 1
    R24EarnedGear.process_site(state,site)
    var elapsed_quote := R24EarnedGear.cancel_order_quote(state,str(elapsed_order["job_id"]))
    if not _check(bool(elapsed_quote.get("ok",false)) and int(elapsed_quote.get("wage_due_cents",0)) > 0 and elapsed_quote.get("items",{}).is_empty(),"elapsed cancel wage and sunk inputs"): return
    if not _check(bool(R24EarnedGear.cancel_order(state,str(elapsed_order["job_id"]),elapsed_quote).get("ok",false)) and state.sect.economy_a_receipts.has("wage:"+str(elapsed_order["job_id"])) and warehouse.quantity(state,crystal) == before_crystals+4,"elapsed cancellation canonical settlement"): return
    var before_ward := warehouse.quantity(state,ward)
    var ward_order := R24EarnedGear.start_order(state,worker_id,SOURCE,"enhance_ward")
    if not _check(bool(ward_order.get("ok",false)) and warehouse.quantity(state,crystal) == before_crystals+1,"paid ward admission: "+str(ward_order)): return
    _finish(state,site,ward_order)
    if not _check(warehouse.quantity(state,ward) == before_ward+1,"ward production output"): return
    state.sect.equipment_items["qa-a"] = _item("qa-a",SOURCE,1,0)
    state.sect.equipment_items["qa-b"] = _item("qa-b",DEST,6,0)
    var attempt := R24EarnedGear.start_order(state,worker_id,SOURCE,"enhance","qa-a")
    if not _check(bool(attempt.get("ok",false)) and warehouse.quantity(state,crystal) == before_crystals and R24EarnedGear.item_reserved(state,"qa-a"),"paid attempt admission: "+str(attempt)): return
    var site_id := str(site.id)
    # Actual SaveService preserves float64; raw JSON.stringify(state) does
    # not exercise the production codec or its transaction validation.
    var save_path := "user://qa_r24_pending_paid_transaction.json"
    var saves := SaveService.new()
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(save_path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+suffix))
    if not _check(saves.save_to_path(state,save_path) == OK,"save pending paid order"): return
    var loaded := saves.load_from_path(save_path)
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(save_path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+suffix))
    if not _check(loaded != null,"load pending paid order with transaction validation"): return
    state = loaded
    site = state.buildings[site_id]
    worker = state.disciples[worker_id]
    if not _check(R24EarnedGear.validate_transaction_state(state).is_empty(),"pending order transaction validation"): return
    var saved_job: Dictionary = site.production_state["jobs"][0]
    var frozen_item: Dictionary = saved_job["item_snapshots"]["qa-a"]
    if not _check(R24EarnedGear.persisted_values_match(state.sect.equipment_items["qa-a"],frozen_item),"pending snapshot values preserved"): return
    var changed_item := frozen_item.duplicate(true)
    changed_item["price"] = int(changed_item["price"])+1
    if not _check(not R24EarnedGear.persisted_values_match(changed_item,frozen_item),"snapshot rejects changed integer value"): return
    _finish(state,site,attempt)
    var item: Dictionary = state.sect.equipment_items["qa-a"]
    if not _check(int(item["r24_enhancement"]) == 1 and int(R24EarnedGear.enhancement_progress(item)["xp"]) == 100 and R24EarnedGear.valid_item(item),"pending paid attempt reload and settlement: "+str({"jobs":site.production_state.get("jobs",[]),"level":item.get("r24_enhancement"),"progress":R24EarnedGear.enhancement_progress(item),"valid":R24EarnedGear.valid_item(item)})): return
    if not _check(not R24EarnedGear.verified_service_credit(state,item).is_empty(),"settled service credit authority"): return
    var forged_credit := item.duplicate(true)
    forged_credit["r24_service_credit"]["fee_lt"] = int(forged_credit["r24_service_credit"]["fee_lt"])+1
    if not _check(R24EarnedGear.verified_service_credit(state,forged_credit).is_empty(),"unverified service credit cannot waive alignment"): return
    var original_item := item.duplicate(true)
    state.sect.equipment_items["qa-a"] = forged_credit
    if not _check(R24EarnedGear.validate_transaction_state(state) == "invalid_r24_service_receipt:qa-a","forged credit rejected at Save boundary"): return
    state.sect.equipment_items["qa-a"] = original_item
    var empty_credit := original_item.duplicate(true)
    empty_credit["r24_service_credit"] = {}
    empty_credit["r24_service_receipt"] = "missing-receipt"
    if not _check(not R24EarnedGear.service_receipt_matches(state,empty_credit),"empty credit is not proof of a receipt"): return
    var missing_special := {"kind":"artifact_refine","item_id":"missing","template_id":"missing","special_item_snapshot":{}}
    if not _check(not R24EarnedGear._special_snapshot_matches(site.production_state,missing_special),"missing special item cannot settle"): return
    var fake_handoff := {"job_id":"qa-handoff","worker_id":str(worker_id),"handoff_count":1,"handoffs":[]}
    if not _check(not R24EarnedGear._valid_handoff_history(state,fake_handoff),"handoff count mismatch rejected"): return
    var settled_attempt_id := str(attempt["job_id"])
    if not _check(site.production_state.get("settled_jobs",{}).has(settled_attempt_id) and state.sect.economy_a_receipts.has("wage:"+settled_attempt_id),"paid attempt terminal and wage receipts"): return
    var paid_cash := state.sect.spirit_stones
    var paid_worker_cash := worker.spirit_stones
    var paid_xp := WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_FORGING)
    site.production_state["jobs"] = [saved_job.duplicate(true)]
    R24EarnedGear.process_site(state,site)
    if not _check(int(R24EarnedGear.enhancement_progress(state.sect.equipment_items["qa-a"])["xp"]) == 100 and site.production_state["jobs"].is_empty() and state.sect.spirit_stones == paid_cash and worker.spirit_stones == paid_worker_cash and WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_FORGING) == paid_xp,"duplicate enhancement settlement, wage and XP"): return
    # Preserve actual destination unlock: low-level forge must reject without
    # spending money or reserving the source/destination. Then use a qualified
    # isolated fixture to exercise the paid transfer lifecycle.
    var dest_level := int(R24EarnedGear.definition(DEST)["level"])
    var low_cash := state.sect.spirit_stones
    var low_stock := state.sect.warehouse_resources.duplicate(true)
    var denied_transfer := R24EarnedGear.start_order(state,worker_id,SOURCE,"transfer","qa-a","qa-b")
    if not _check(not bool(denied_transfer.get("ok",false)) and str(denied_transfer.get("reason","")) == "target_forge_level_required" and int(denied_transfer.get("required_level",0)) == dest_level and state.sect.spirit_stones == low_cash and state.sect.warehouse_resources == low_stock and not R24EarnedGear.item_reserved(state,"qa-a") and not R24EarnedGear.item_reserved(state,"qa-b"),"destination forge unlock and no debit: "+str(denied_transfer)): return
    site.level = dest_level
    var transfer_order := R24EarnedGear.start_order(state,worker_id,SOURCE,"transfer","qa-a","qa-b")
    if not _check(bool(transfer_order.get("ok",false)),"paid transfer admission: "+str(transfer_order)): return
    _finish(state,site,transfer_order)
    var transfer: Dictionary = transfer_order["growth_plan"]
    if not _check(bool(transfer.get("ok",false)) and int(transfer["target_level"]) == 0 and int(R24EarnedGear.enhancement_progress(state.sect.equipment_items["qa-b"])["xp"]) == 100 and int(R24EarnedGear.enhancement_progress(state.sect.equipment_items["qa-a"])["xp"]) == 0,"partial XP transfer: "+str(transfer)): return
    if not _check(not bool(R24EarnedGear.transfer_enhancement(state,"qa-a","qa-b").get("ok",false)),"duplicate transfer rejected"): return
    var cap_item := _item("qa-cap",SOURCE,1,25)
    R24EarnedGear.EnhancementV2.write_progress(cap_item,7500,7500,{"r24.enhance.crystal.1":75})
    state.sect.equipment_items["qa-cap"] = cap_item
    state.sect.equipment_items["qa-next"] = _item("qa-next",DEST,6,0)
    site.level = 100
    state.sect.spirit_stones = 1000000
    warehouse.add(state,&"huyen_thiet",1000)
    warehouse.add(state,&"linh_moc",1000)
    var converted_order := R24EarnedGear.start_order(state,worker_id,SOURCE,"transfer","qa-cap","qa-next")
    if not _check(bool(converted_order.get("ok",false)),"high-grade paid transfer admission: "+str(converted_order)): return
    var converted: Dictionary = converted_order["growth_plan"]
    if not _check(int(converted["target_level"]) == 18 and int(converted["xp"]) == 7500 and int(converted["alignment"]["fee_lt"]) > 0,"high-grade transfer alignment: "+str(converted)): return
    _finish(state,site,converted_order)
    if not _check(int(state.sect.equipment_items["qa-next"]["r24_enhancement"]) == 18,"high-grade paid transfer settlement"): return
    var stock_before := warehouse.quantity(state,crystal)
    var recovered := R24EarnedGear.recover_enhancement(state,"qa-next")
    if not _check(bool(recovered.get("ok",false)) and warehouse.quantity(state,crystal) == stock_before+22 and int(R24EarnedGear.enhancement_progress(state.sect.equipment_items["qa-next"])["xp"]) == 0 and not bool(R24EarnedGear.recover_enhancement(state,"qa-next").get("ok",false)),"one-time physical recovery: "+str(recovered)): return
    # Real paid Q1 -> Q2, identity and fodder consumption.
    site.production_state["blueprints"][SOURCE] = "qa-researched"
    site.production_state["learned"][str(worker_id)] = {SOURCE:"qa-learned"}
    state.sect.equipment_items["qa-promote"] = _item("qa-promote",SOURCE,1,0)
    state.sect.equipment_items["qa-fodder"] = _item("qa-fodder",SOURCE,1,0)
    var promotion := R24EarnedGear.start_order(state,worker_id,SOURCE,"promote","qa-promote")
    if not _check(bool(promotion.get("ok",false)),"paid promotion admission: "+str(promotion)): return
    var fodder_id := str(promotion["growth_plan"]["fodder"][0])
    if not _check(R24EarnedGear.item_reserved(state,fodder_id),"promotion fodder reservation"): return
    _finish(state,site,promotion)
    if not _check(int(state.sect.equipment_items["qa-promote"]["r24_grade"]) == 2 and not state.sect.equipment_items.has(fodder_id) and R24EarnedGear.valid_item(state.sect.equipment_items["qa-promote"]),"paid promotion settlement"): return
    var promoted: Dictionary = state.sect.equipment_items["qa-promote"]
    var lines: Array = promoted["r24_affixes"]
    if not _check(not lines.is_empty(),"promotion opened legal affix capacity"): return
    var chosen := str(lines[0]["id"])
    var prior_u := float(lines[0]["percentile"])
    var def: Dictionary = R24EarnedGear.affix_catalogue()["lines"][chosen]
    if prior_u < 1.0-0.000001 and not is_equal_approx(float(def["min_magnitude"]),float(def["max_magnitude"])):
        var refinement := R24EarnedGear.start_order(state,worker_id,SOURCE,"refine","qa-promote",chosen)
        if not _check(bool(refinement.get("ok",false)),"paid refinement admission: "+str(refinement)): return
        if not _check(not R24EarnedGear.set_affix_lock(state,"qa-promote",chosen,true),"reserved affix lock rejected"): return
        _finish(state,site,refinement)
        var updated: Dictionary = state.sect.equipment_items["qa-promote"]
        if not _check(str(updated["r24_affixes"][0]["id"]) == chosen and is_equal_approx(float(updated["r24_affixes"][0]["percentile"]),minf(1.0,prior_u+0.05)) and R24EarnedGear.valid_item(updated),"paid refinement preserves identity and range"): return
    # Actual paid craft retains only the admitted base BOM. Dismantle preview
    # has no effect, stale/unconfirmed requests cannot mutate the inventory.
    var craft := R24EarnedGear.start_order(state,worker_id,SOURCE,"craft")
    if not _check(bool(craft.get("ok",false)),"recycle paid craft admission: "+str(craft)): return
    var craft_id := "r24_item:"+str(craft["job_id"])
    var paid_bom: Dictionary = site.production_state["jobs"].back()["paid_base_bom"].duplicate(true)
    _finish(state,site,craft)
    if not _check(state.sect.equipment_items.has(craft_id),"paid craft output missing: "+str(site.production_state.get("jobs",[]))): return
    var delivered_bom: Dictionary = state.sect.equipment_items[craft_id].get("r24_paid_base_bom",{})
    var craft_receipt: Dictionary = site.production_state.get("settled_jobs",{}).get(str(craft["job_id"]),{})
    if not _check(not paid_bom.is_empty() and R24EarnedGear.persisted_values_match(paid_bom,delivered_bom) and R24EarnedGear.persisted_values_match(craft_receipt.get("salvage_bom",{}),paid_bom),"frozen paid base BOM: "+str({"admitted":paid_bom,"delivered":delivered_bom,"receipt":craft_receipt})): return
    for material in paid_bom:
        if not _check(paid_bom[material] is int and delivered_bom[material] is int,"canonical integer paid BOM"): return
    var recycle := R24EarnedGear.dismantle_quote(state,craft_id)
    if not _check(bool(recycle.get("ok",false)) and not bool(R24EarnedGear.dismantle_equipment(state,craft_id,{}).get("ok",false)) and state.sect.equipment_items.has(craft_id),"non-mutating preview and explicit confirmation"): return
    for resource in paid_bom:
        if not _check(int(recycle["items"].get(resource,0)) == floori(float(paid_bom[resource])*0.30),"paid base refund fraction"): return
    var quantities := state.sect.warehouse_resources.duplicate(true)
    if not _check(bool(R24EarnedGear.dismantle_equipment(state,craft_id,recycle).get("ok",false)) and not state.sect.equipment_items.has(craft_id),"dismantle consumes instance"): return
    for resource in recycle["items"]:
        if not _check(warehouse.quantity(state,StringName(resource)) == int(quantities.get(resource,0))+int(recycle["items"][resource]),"dismantle output exact"): return
    if not _check(saves.save_to_path(state,save_path) == OK,"save final paid lifecycle"): return
    state = saves.load_from_path(save_path)
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(save_path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+suffix))
    if not _check(state != null,"reload final paid lifecycle"): return
    if not _check(not bool(R24EarnedGear.dismantle_equipment(state,craft_id,recycle).get("ok",false)) and not state.sect.equipment_items.has(craft_id),"dismantle replay after reload"): return
    # Explicit policy and actual owned-slot issue, with no shop purchase.
    worker = state.disciples[worker_id]
    worker.current_action = &"EVALUATE"
    var equip := EquipmentSystem.new()
    var head_id := "qa-auto-head"
    state.sect.equipment_items[head_id] = R24EarnedGear.make_earned_item("design.gear.r01.head",1,head_id,"loot","qa-auto-fixture","qa-auto-fixture")
    if not _check(not state.sect.equipment_items[head_id].is_empty(),"auto issue fixture"): return
    var auto_cash := state.sect.spirit_stones
    var auto_wallet := worker.spirit_stones
    if not _check(equip.set_policy(state,EquipmentSystem.POLICY_BALANCED) and not equip.try_auto_upgrade(state,worker),"balanced R24 manual allocation"): return
    if not _check(equip.set_policy(state,EquipmentSystem.POLICY_COMBAT),"combat allocation policy"): return
    worker.locked_equipment_slots["head"] = true
    if not _check(not equip.try_auto_upgrade(state,worker),"auto issue respects lock"): return
    worker.locked_equipment_slots.erase("head")
    if not _check(equip.try_auto_upgrade(state,worker) and str(worker.equipped_items.get("head","")) == head_id and str(state.sect.equipment_items[head_id]["owner_id"]) == str(worker_id) and state.sect.spirit_stones == auto_cash and worker.spirit_stones == auto_wallet,"auto issue real Sect item without purchase"): return
    if not _check(not equip.try_auto_upgrade(state,worker),"auto issue does not replace without improvement"): return
    # Use actual canonical same-template grade 2 output; the grade 1 fixture
    # has no selected affixes or investments. Old instance stays in storage.
    var upgrade_id := "qa-auto-head-upgrade"
    state.sect.equipment_items[upgrade_id] = R24EarnedGear.make_earned_item("design.gear.r01.head",2,upgrade_id,"loot","qa-auto-upgrade","qa-auto-upgrade")
    if not _check(not state.sect.equipment_items[upgrade_id].is_empty(),"auto upgrade fixture"): return
    worker.locked_equipment_slots["head"] = true
    if not _check(not equip.try_auto_upgrade(state,worker),"auto replacement respects lock"): return
    worker.locked_equipment_slots.erase("head")
    if not _check(equip.try_auto_upgrade(state,worker) and str(worker.equipped_items.get("head","")) == upgrade_id and str(state.sect.equipment_items[head_id]["location"]) == "storage" and str(state.sect.equipment_items[head_id]["owner_id"]).is_empty() and state.sect.spirit_stones == auto_cash and worker.spirit_stones == auto_wallet,"strictly stronger auto replacement preserves investment"): return
    if not _check(not equip.try_auto_upgrade(state,worker),"auto replacement does not cycle"): return
    # Auto work must route through a real funded craft, never legacy points.
    site = buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var cloak := "design.gear.r01.cloak"
    site.production_state["blueprints"][cloak] = "qa-researched"
    site.production_state["learned"][str(worker_id)][cloak] = "qa-learned"
    state.sect.work_policy = WorkforceSystem.POLICY_PRODUCTION
    worker.current_action = &"EVALUATE"
    state.sect.spirit_stones = 10000
    if not _check(warehouse.add(state,&"linh_moc",5) and warehouse.add(state,&"tinh_lang_bi",5),"auto forge fixture BOM"): return
    var support_before := state.sect.forge_support_points
    var forge_xp_before := WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_FORGING)
    var materials_before := warehouse.quantity(state,&"linh_moc")
    if not _check(buildings.work_available(state,WorkforceSystem.PROF_FORGING,worker),"auto forge demand eligible"): return
    var automatic := WorkforceSystem.new().perform_work(state,worker,WorkforceSystem.PROF_FORGING)
    if not _check(bool(automatic.get("ok",false)) and bool(automatic.get("started",false)) and warehouse.quantity(state,&"linh_moc") == materials_before-1 and state.sect.forge_support_points == support_before,"auto forge real paid admission: "+str(automatic)): return
    if not _check(not bool(WorkforceSystem.new().perform_work(state,worker,WorkforceSystem.PROF_FORGING).get("ok",false)),"auto forge reservation prevents duplicate"): return
    _finish(state,site,automatic)
    var auto_craft_id := "r24_item:"+str(automatic["job_id"])
    if not _check(state.sect.equipment_items.has(auto_craft_id) and str(state.sect.equipment_items[auto_craft_id]["recipe_id"]) == cloak and state.sect.economy_a_receipts.has("wage:"+str(automatic["job_id"])) and WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_FORGING) > forge_xp_before and state.sect.forge_support_points == support_before,"auto forge output wage and profession XP"): return
    if not _check(not buildings.work_available(state,WorkforceSystem.PROF_FORGING,worker),"auto forge stock satisfies demand"): return
    var phu := "design.phu.01.r01"
    site.level = maxi(site.level,int(R24EarnedGear.talisman_catalogue()[phu]["facility"]))
    site.production_state["talisman_blueprints"] = {phu:"qa-researched"}
    state.sect.workforce_enabled = true
    worker.current_action = &"EVALUATE"
    worker.work_preferences["talisman"] = 0
    if not _check(not bool(R24EarnedGear.auto_talisman_order(state).get("ok",false)),"auto talisman requires opt-in"): return
    worker.work_preferences["talisman"] = 4
    if not _check(warehouse.add(state,&"yeu_dan",6) and warehouse.add(state,&"linh_moc",4),"auto talisman fixture BOM"): return
    var phu_xp := WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_TALISMAN)
    var learn_phu := R24EarnedGear.auto_talisman_order(state)
    if not _check(bool(learn_phu.get("ok",false)) and str(site.production_state["jobs"][0]["kind"]) == "talisman_learn","auto talisman real study: "+str(learn_phu)): return
    if not _check(not bool(R24EarnedGear.auto_talisman_order(state).get("ok",false)),"auto talisman worker reserved"): return
    _finish(state,site,learn_phu)
    if not _check(site.production_state["talisman_learned"][str(worker_id)].has(phu) and is_equal_approx(WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_TALISMAN),phu_xp),"study grants recipe not production XP"): return
    worker.current_action = &"EVALUATE"
    var craft_phu := R24EarnedGear.auto_talisman_order(state)
    if not _check(bool(craft_phu.get("ok",false)) and str(site.production_state["jobs"][0]["kind"]) == "talisman_craft","auto talisman real craft: "+str(craft_phu)): return
    _finish(state,site,craft_phu)
    var phu_id := "r24_talisman:"+str(craft_phu["job_id"])
    if not _check(site.production_state["talismans"].has(phu_id) and state.sect.economy_a_receipts.has("wage:"+str(craft_phu["job_id"])) and WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_TALISMAN) > phu_xp,"auto talisman paid output"): return
    worker.current_action = &"EVALUATE"
    var attune_phu := R24EarnedGear.auto_talisman_order(state)
    if not _check(bool(attune_phu.get("ok",false)) and str(site.production_state["jobs"][0]["item_id"]) == phu_id,"auto talisman stock before craft: "+str(attune_phu)): return
    _finish(state,site,attune_phu)
    worker.current_action = &"EVALUATE"
    if not _check(str(site.production_state["talismans"][phu_id]["owner_id"]) == str(worker_id) and not bool(R24EarnedGear.auto_talisman_order(state).get("ok",false)),"auto talisman owned group stops repeat"): return
    # Isolated fixture for existing paid study, no runtime grants.
    var learning := V63LearningSystem.new()
    var study_preview := {"sect_codex":true,"technique_learning":true,"human_skill_combat":true,"sect_school_training":true,"formation_skill_combat":true}
    state.sect.v63_archive_opt_in = true
    state.sect.v63_learning_opt_in = true
    state.sect.v63_skill_combat_opt_in = true
    for other in state.disciples.values():
        if other.id != worker_id:
            other.v63_combat_branch_id = &""
    worker.v63_combat_branch_id = &"tu_linh_tran"
    worker.v63_learned_skill_nodes["tmb.skill.formation.basic.human"] = {"mastery_xp":0.0,"level":1}
    worker.spirit_stones = 500
    worker.contribution_points = 500
    worker.current_action = &"EVALUATE"
    if not _check(not bool(learning.auto_study(state,study_preview).get("ok",false)),"auto study requires cultivation policy"): return
    state.sect.work_policy = WorkforceSystem.POLICY_CULTIVATION
    var study_cash := worker.spirit_stones
    var study_contribution := worker.contribution_points
    var study := learning.auto_study(state,study_preview)
    if not _check(bool(study.get("ok",false)) and str(worker.v63_study_job.get("technique_id","")) == "tmb.technique.formation.common.human.base.0" and worker.spirit_stones < study_cash and worker.contribution_points < study_contribution,"auto study reserves real personal costs: "+str(study)): return
    if not _check(not bool(learning.auto_study(state,study_preview).get("ok",false)),"auto study respects one active job"): return
    state.tick = int(worker.v63_study_job["finish_tick"])
    if not _check(learning.process_tick(state,study_preview) == 1 and worker.known_techniques.has("tmb.technique.formation.common.human.base.0") and worker.v63_study_job.is_empty(),"auto study actual completion"): return
    # Isolated paid mentor fixture, not a production grant.
    var formation_node := "tmb.skill.formation.tu_linh_tran.active_01.human"
    var practice: Dictionary = {}
    for i in range(10):
        practice["qa-formation-%d"%i] = true
    worker.v63_learned_skill_nodes["tmb.skill.formation.basic.human"]["r24_damage_practice"] = {"hunt_r01":practice}
    state.sect.disciple_capacity = state.disciples.size()+1
    var teacher_candidate := DiscipleGeneratorOpenPoints.new().generate_candidate(state,DiscipleGeneratorV2.SOURCE_ORDINARY,303812)
    if not _check(teacher_candidate != null,"formation mentor fixture"): return
    state.recruitment_candidates[teacher_candidate.id] = teacher_candidate
    if not _check(bool(RecruitmentSystem.new().accept_candidate(state,teacher_candidate.id).get("ok",false)),"formation mentor admission"): return
    var teacher: DiscipleState = state.disciples[teacher_candidate.id]
    teacher.current_action = &"EVALUATE"
    teacher.v63_combat_branch_id = &""
    teacher.v63_learned_skill_nodes[formation_node] = {"mastery_xp":100.0,"level":1}
    teacher.work_preferences["formation"] = 0
    worker.current_action = &"EVALUATE"
    if not _check(V63LearningSystem.formation_mentor_for(state,worker,formation_node,true) == &"","automatic mentor must opt in"): return
    teacher.work_preferences["formation"] = 4
    var teacher_cash := teacher.spirit_stones
    var teacher_xp := WorkforceSystem.new().profession_xp(teacher,WorkforceSystem.PROF_FORMATION)
    var personal_cash := worker.spirit_stones
    var taught := learning.auto_study(state,study_preview)
    if not _check(bool(taught.get("ok",false)) and str(worker.v63_study_job.get("technique_id","")) == formation_node and str(worker.v63_study_job.get("formation_mentor_id","")) == str(teacher.id) and R24EarnedGear.worker_busy(state,teacher.id) and worker.spirit_stones == personal_cash-16,"auto formation teaching admission: "+str(taught)): return
    state.tick = int(worker.v63_study_job["finish_tick"])
    if not _check(learning.process_tick(state,study_preview) == 1 and worker.v63_learned_skill_nodes.has(formation_node) and teacher.spirit_stones == teacher_cash+8 and WorkforceSystem.new().profession_xp(teacher,WorkforceSystem.PROF_FORMATION) > teacher_xp and not R24EarnedGear.worker_busy(state,teacher.id),"formation teaching real settlement"): return
    if not _check(learning.process_tick(state,study_preview) == 0 and teacher.spirit_stones == teacher_cash+8,"formation mentor wage replay"): return
    var lineage_a := "tmb.skill.formation.tu_linh_tran.active_01.immortal.a"
    var lineage_b := "tmb.skill.formation.tu_linh_tran.active_01.immortal.b"
    if not _check(V63LearningSystem.auto_study_lineage(worker).is_empty(),"no automatic lineage choice"): return
    worker.v63_learned_skill_nodes[lineage_a] = {"mastery_xp":0.0,"level":1}
    if not _check(V63LearningSystem.auto_study_lineage(worker) == "a","personally learned unique lineage before equip"): return
    worker.v63_equipped_skill_ids.append(formation_node)
    if not _check(V63LearningSystem.auto_skill_successor(worker,lineage_a,"a") and not V63LearningSystem.auto_skill_successor(worker,lineage_a,"b"),"strict direct parent upgrade"): return
    worker.v63_equipped_skill_ids.append(formation_node)
    if not _check(not V63LearningSystem.auto_skill_successor(worker,lineage_a,"a"),"ambiguous multiple parent replacement rejected"): return
    worker.v63_equipped_skill_ids.erase(formation_node)
    worker.v63_equipped_skill_ids.erase(formation_node)
    worker.v63_equipped_skill_ids.append(lineage_a)
    if not _check(V63LearningSystem.auto_study_lineage(worker) == "a","chosen lineage A"): return
    worker.v63_learned_skill_nodes[lineage_b] = {"mastery_xp":0.0,"level":1}
    worker.v63_equipped_skill_ids.append(lineage_b)
    if not _check(V63LearningSystem.auto_study_lineage(worker).is_empty(),"conflicting lineage fails closed"): return
    if not _check(not V63LearningSystem.auto_skill_successor(worker,lineage_a,"a"),"already equipped is not a new action"): return
    if not _check(not bool(R24EarnedGear.auto_recover_paused_order(state,site).get("ok",false)),"auto handoff requires production policy"): return
    # Paused time must not produce material or count as completed work.
    # Use a real funded order, then exercise canonical handoff/settlement.
    state.sect.work_policy = WorkforceSystem.POLICY_PRODUCTION
    worker.current_action = &"EVALUATE"
    worker.work_group_id = site.worker_group_id
    worker.worksite_building_id = site.id
    state.sect.workforce_event_count += 1
    var handoff_stock := warehouse.quantity(state,crystal)
    var interrupted := R24EarnedGear.start_order(state,worker_id,SOURCE,"enhance_crystal")
    if not _check(bool(interrupted.get("ok",false)),"auto handoff actual order: "+str(interrupted)): return
    var handoff_job_id := str(interrupted["job_id"])
    state.tick += 1
    R24EarnedGear.process_site(state,site)
    var live_job: Dictionary = site.production_state["jobs"][0]
    var work_done := int(live_job["work_done_ticks"])
    var finish_before := int(live_job["finish_tick"])
    var full_wage := int(live_job["r24_wage_cents"])
    worker.injury_level = 1
    state.tick += 3
    R24EarnedGear.process_site(state,site)
    var paused: Dictionary = site.production_state["jobs"][0]
    if not _check(int(paused["finish_tick"]) == finish_before+3 and int(paused["work_done_ticks"]) == work_done and warehouse.quantity(state,crystal) == handoff_stock,"multi-tick pause preserves remaining work"): return
    # Reassign the existing slot in this isolated QA fixture.
    worker.work_group_id = &""
    worker.worksite_building_id = &""
    teacher.work_group_id = site.worker_group_id
    teacher.worksite_building_id = site.id
    teacher.current_action = &"EVALUATE"
    teacher.work_preferences["forging"] = 4
    state.sect.workforce_event_count += 1
    var handoff_quote := R24EarnedGear.paid_reassignment_quote(state,handoff_job_id,teacher.id)
    if not _check(bool(handoff_quote.get("ok",false)),"same-band handoff quote: "+str(handoff_quote)): return
    var recovery := R24EarnedGear.auto_recover_paused_order(state,site)
    if not _check(bool(recovery.get("ok",false)) and str(site.production_state["jobs"][0]["worker_id"]) == str(teacher.id) and int(recovery["earned_cents"])+int(recovery["remaining_cents"]) == full_wage,"actual automatic paid handoff: "+str(recovery)): return
    if not _check(not bool(R24EarnedGear.auto_recover_paused_order(state,site).get("ok",false)),"auto handoff cannot repeat"): return
    state.tick = int(site.production_state["jobs"][0]["finish_tick"])
    R24EarnedGear.process_site(state,site)
    if not _check(site.production_state["jobs"].is_empty() and warehouse.quantity(state,crystal) == handoff_stock+4 and state.sect.economy_a_receipts.has("wage:"+handoff_job_id),"handoff produces once with canonical wage"): return
    R24EarnedGear.process_site(state,site)
    if not _check(warehouse.quantity(state,crystal) == handoff_stock+4,"handoff output cannot replay"): return
    # Existing crafted stock is offered to an eligible non-forge disciple.
    # Clearing ownership here is only an isolated QA inventory fixture.
    var stored_phu: Dictionary = site.production_state["talismans"][phu_id]
    stored_phu["owner_id"] = ""
    stored_phu["slot"] = -1
    for other in state.disciples.values():
        other.work_preferences["talisman"] = 0
    teacher.work_group_id = &""
    teacher.worksite_building_id = &""
    teacher.current_action = &"EVALUATE"
    state.sect.workforce_event_count += 1
    if not _check(not bool(R24EarnedGear.auto_special_stock_attune(state,false).get("ok",false)),"stock allocation requires personal talisman opt-in"): return
    teacher.work_preferences["talisman"] = 4
    var special_cash := state.sect.spirit_stones
    var stock_issue := R24EarnedGear.auto_special_stock_attune(state,false)
    if not _check(bool(stock_issue.get("ok",false)) and str(site.production_state["jobs"][0]["worker_id"]) == str(teacher.id) and str(site.production_state["jobs"][0]["item_id"]) == phu_id,"non-forge stock attunement: "+str(stock_issue)): return
    if not _check(not bool(R24EarnedGear.auto_special_stock_attune(state,false).get("ok",false)),"stock attunement reservation prevents duplicate"): return
    _finish(state,site,stock_issue)
    if not _check(str(site.production_state["talismans"][phu_id]["owner_id"]) == str(teacher.id) and state.sect.spirit_stones == special_cash and not bool(R24EarnedGear.auto_special_stock_attune(state,false).get("ok",false)),"stock attunement settles once without purchase or seizure"): return
    # Empty artifact stock cannot generate a phantom item or a new fee.
    if not _check(not bool(R24EarnedGear.auto_special_stock_attune(state,true).get("ok",false)) and state.sect.spirit_stones == special_cash,"artifact autonomy requires real available stock"): return
    print("R24 ENHANCEMENT PAID LIFECYCLE PASS")
    quit(0)
