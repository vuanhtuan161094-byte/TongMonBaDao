extends SceneTree

# Isolated fixtures exercise the canonical consumers and SaveService. Initial
# funds, knowledge prerequisites and profession levels are not player grants.
const TALISMAN := "design.phu.01.r01"
const ARTIFACT := "design.phapbao.02.r02"
const CLOAK := "design.gear.r01.cloak"

func _init() -> void:
    call_deferred("_run")

func _check(ok: bool, detail: String) -> bool:
    if not ok:
        push_error("R24 PROFESSION CONSUMERS: "+detail)
    return ok

func _fixture() -> Dictionary:
    var state := P37Factory.create_state(3035125)
    var economy := EconomySystem.new()
    if not bool(economy.enable_v1(state).get("ok",false)) or not bool(economy.configure_v1(state,"r24_funded_jobs",true).get("ok",false)):
        return {}
    state.sect.equipment_enabled = true
    state.sect.workforce_enabled = true
    state.sect.work_policy = WorkforceSystem.POLICY_PRODUCTION
    state.sect.equipment_policy = EquipmentSystem.POLICY_COMBAT
    state.sect.economy_a_policy["sect_pay_reserve"] = 0
    state.sect.spirit_stones = 100000
    state.sect.disciple_v2_birth_enabled = true
    state.sect.v2_training_enabled = true
    state.sect.v2_training_rules = DiscipleTrainingContentV2.canonical_rules()
    state.sect.disciple_capacity = state.disciples.size()+2
    var ids: Array = []
    for seed_value in [303811,303812]:
        var candidate := DiscipleGeneratorOpenPoints.new().generate_candidate(state,DiscipleGeneratorV2.SOURCE_ORDINARY,seed_value)
        if candidate == null:
            return {}
        state.recruitment_candidates[candidate.id] = candidate
        if not bool(RecruitmentSystem.new().accept_candidate(state,candidate.id).get("ok",false)):
            return {}
        ids.append(candidate.id)
    ids.sort()
    var buildings := BuildingSystem.new()
    var site := buildings.create_building(BuildingSystem.TYPE_R24_FORGE)
    site.level = 30
    site.production_state = {"jobs":[],"blueprints":{},"learned":{},"sequence":0}
    state.buildings[str(site.id)] = site
    for worker in state.disciples.values():
        if worker.work_group_id == &"forge_hall":
            worker.work_group_id = &""
            worker.worksite_building_id = &""
        worker.work_preferences["talisman"] = 0
    for id in ids:
        var worker: DiscipleState = state.disciples[id]
        worker.work_group_id = site.worker_group_id
        worker.worksite_building_id = site.id
        worker.current_action = &"EVALUATE"
        worker.work_preferences["talisman"] = 4
    state.sect.workforce_event_count += 1
    state.building_event_count += 1
    return {"state":state,"site":site,"learner":state.disciples[ids[0]],"mentor":state.disciples[ids[1]]}

func _add_inputs(state: SimulationState, inputs: Dictionary) -> bool:
    var warehouse := WarehouseSystem.new()
    for material in inputs:
        if not warehouse.add(state,StringName(material),int(inputs[material])):
            return false
    return true

func _finish(state: SimulationState, site: BuildingState, order: Dictionary) -> bool:
    if not bool(order.get("ok",false)):
        return false
    state.tick = int(order["finish_tick"])
    R24EarnedGear.process_site(state,site)
    return site.production_state.get("settled_jobs",{}).has(str(order["job_id"]))

func _reload(state: SimulationState, name: String) -> SimulationState:
    var path := "user://qa_r24_profession_consumer_"+name+".json"
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
    var saves := SaveService.new()
    var result: SimulationState = null
    if saves.save_to_path(state,path) == OK:
        result = saves.load_from_path(path)
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
    return result

func _talisman_mentor() -> bool:
    var fixture := _fixture()
    if not _check(not fixture.is_empty(),"mentor fixture"): return false
    var state: SimulationState = fixture["state"]
    var site: BuildingState = fixture["site"]
    var learner: DiscipleState = fixture["learner"]
    var mentor: DiscipleState = fixture["mentor"]
    var learner_id := learner.id
    var mentor_id := mentor.id
    var site_id := str(site.id)
    var row: Dictionary = R24EarnedGear.talisman_catalogue()[TALISMAN]
    if not _check(_add_inputs(state,row["research_inputs"]) and _add_inputs(state,row["inputs"]),"talisman fixture inputs"): return false
    if not _check(_finish(state,site,R24EarnedGear.start_talisman_order(state,mentor_id,"talisman_research",TALISMAN)),"paid talisman research"): return false
    if not _check(_finish(state,site,R24EarnedGear.start_talisman_order(state,mentor_id,"talisman_learn",TALISMAN)),"mentor personal recipe learning"): return false
    mentor.profession_xp["talisman"] = 24.0
    var before_cash := state.sect.spirit_stones
    var before_wallet := mentor.spirit_stones
    var learner_wallet := learner.spirit_stones
    var before_carry := int(mentor.metrics.get("r24_wage_fraction_cents",0))
    var learner_xp := WorkforceSystem.new().profession_xp(learner,WorkforceSystem.PROF_TALISMAN)
    var mentor_xp := WorkforceSystem.new().profession_xp(mentor,WorkforceSystem.PROF_TALISMAN)
    var order := R24EarnedGear.auto_talisman_order(state)
    if not _check(bool(order.get("ok",false)),"automatic paid mentor admission: "+str(order)): return false
    var job: Dictionary = site.production_state["jobs"][0]
    var quote := int(job.get("r24_wage_cents",-1))
    if not _check(str(job["kind"]) == "talisman_learn" and str(job["worker_id"]) == str(learner_id) and str(job["mentor_id"]) == str(mentor_id) and quote > 0 and R24EarnedGear.occupied_job_slots(site.production_state["jobs"]) == 2 and EconomySystem.new().r24_reserved_wages(state) == ceili(float(quote)/100.0),"mentor roles, slot and wage reservation"): return false
    if not _check(R24EarnedGear.worker_busy(state,learner_id) and R24EarnedGear.worker_busy(state,mentor_id) and state.sect.spirit_stones == before_cash and not bool(R24EarnedGear.auto_talisman_order(state).get("ok",false)),"both workers reserved without admission payout"): return false
    var frozen_finish := int(job["finish_tick"])
    mentor.injury_level = 1
    state.tick += 3
    R24EarnedGear.process_site(state,site)
    job = site.production_state["jobs"][0]
    if not _check(int(job["finish_tick"]) == frozen_finish+3 and int(job["work_done_ticks"]) == 0 and not site.production_state.get("talisman_learned",{}).get(str(learner_id),{}).has(TALISMAN) and state.sect.spirit_stones == before_cash,"unavailable mentor pauses actual work and payment"): return false
    mentor.injury_level = 0
    var loaded := _reload(state,"mentor")
    if not _check(loaded != null,"pending mentor SaveService round trip"): return false
    state = loaded
    site = state.buildings[site_id]
    learner = state.disciples[learner_id]
    mentor = state.disciples[mentor_id]
    job = site.production_state["jobs"][0].duplicate(true)
    if not _check(int(job["r24_wage_cents"]) == quote and R24EarnedGear.worker_busy(state,mentor_id),"loaded frozen quote and occupation"): return false
    state.tick = int(job["finish_tick"])
    R24EarnedGear.process_site(state,site)
    var paid := mentor.spirit_stones-before_wallet
    var entitlement := 100*paid+int(mentor.metrics.get("r24_wage_fraction_cents",0))-before_carry
    var job_id := str(job["job_id"])
    var wage: Dictionary = state.sect.economy_a_receipts.get("wage:"+job_id,{})
    if not _check(entitlement == quote and state.sect.spirit_stones == before_cash-paid and learner.spirit_stones == learner_wallet and str(wage.get("worker_id","")) == str(mentor_id),"one frozen wage to mentor, internal cash conserved"): return false
    if not _check(site.production_state.get("talisman_learned",{}).get(str(learner_id),{}).has(TALISMAN) and site.production_state.get("mentor_transmissions",{}).has(job_id) and site.production_state["jobs"].is_empty() and not R24EarnedGear.worker_busy(state,mentor_id) and not R24EarnedGear.worker_busy(state,learner_id),"learning, transmission and both reservations settle"): return false
    if not _check(WorkforceSystem.new().profession_xp(learner,WorkforceSystem.PROF_TALISMAN) == learner_xp and WorkforceSystem.new().profession_xp(mentor,WorkforceSystem.PROF_TALISMAN) == mentor_xp,"study does not invent productive XP"): return false
    var settled_cash := state.sect.spirit_stones
    var settled_wallet := mentor.spirit_stones
    site.production_state["jobs"] = [job]
    R24EarnedGear.process_site(state,site)
    if not _check(site.production_state["jobs"].is_empty() and state.sect.spirit_stones == settled_cash and mentor.spirit_stones == settled_wallet and int(mentor.metrics.get("r24_wage_fraction_cents",0)) == (before_carry+quote)%100,"terminal mentor job cannot replay money or carry"): return false
    mentor.work_preferences["talisman"] = 0
    var craft := R24EarnedGear.auto_talisman_order(state)
    if not _check(bool(craft.get("ok",false)) and str(site.production_state["jobs"][0]["kind"]) == "talisman_craft", "learned recipe reaches paid production"): return false
    var craft_xp := float(site.production_state["jobs"][0]["profession_xp_gain"])
    if not _check(_finish(state,site,craft) and site.production_state.get("talismans",{}).has("r24_talisman:"+str(craft["job_id"])) and is_equal_approx(WorkforceSystem.new().profession_xp(learner,WorkforceSystem.PROF_TALISMAN),learner_xp+craft_xp),"paid craft delivers actual talisman and frozen productive XP"): return false
    # Isolated fixture: actual paid attune settlement, not a grant in the
    # longitudinal player Save.
    var item_id := "r24_talisman:"+str(craft["job_id"])
    var blocked := R24EarnedGear.hunt_talisman_status(state,mentor)
    if not _check(bool(blocked.get("required",false)) and not bool(blocked.get("ready",false)),"first actual craft opens paid preparation gate"): return false
    var item: Dictionary = site.production_state["talismans"][item_id]
    var economy := EconomySystem.new()
    var price := economy.merchant_special_price(row,item,false)
    if not _check(price > 0,"canonical talisman purchase quote"): return false
    mentor.spirit_stones = price+economy.merchant_recovery_reserve(mentor)
    var paid_attune := R24EarnedGear.start_talisman_order(state,mentor_id,"talisman_attune",TALISMAN,item_id)
    if not _check(bool(paid_attune.get("ok",false)),"paid preparation attune admitted"): return false
    var pending: Dictionary = site.production_state["jobs"][0]
    pending["merchant_price"] = price
    pending["merchant_buyer"] = str(mentor_id)
    var before_purchase := mentor.spirit_stones
    if not _check(not bool(R24EarnedGear.hunt_talisman_status(state,mentor).get("ready",false)),"pending order is not a paid usable item"): return false
    if not _check(_finish(state,site,paid_attune) and mentor.spirit_stones == before_purchase-price,"actual merchant debit and attune completed"): return false
    if not _check(bool(R24EarnedGear.hunt_talisman_status(state,mentor).get("ready",false)) and not bool(R24EarnedGear.hunt_talisman_status(state,learner).get("ready",false)),"only actual paid owner is admitted"): return false
    var paid_reload := _reload(state,"paid_preparation")
    if not _check(paid_reload != null and bool(R24EarnedGear.hunt_talisman_status(paid_reload,paid_reload.disciples[mentor_id]).get("ready",false)),"paid readiness survives canonical SaveService"): return false
    return true

func _artifact_stock() -> bool:
    var fixture := _fixture()
    if not _check(not fixture.is_empty(),"artifact fixture"): return false
    var state: SimulationState = fixture["state"]
    var site: BuildingState = fixture["site"]
    var crafter: DiscipleState = fixture["mentor"]
    var recipient: DiscipleState = fixture["learner"]
    var recipient_id := recipient.id
    var site_id := str(site.id)
    crafter.v2_realm_progress["cultivation"]["realm"] = 2
    recipient.v2_realm_progress["cultivation"]["realm"] = 2
    recipient.work_group_id = &""
    recipient.worksite_building_id = &""
    state.sect.workforce_event_count += 1
    var row: Dictionary = R24EarnedGear.artifact_catalogue()[ARTIFACT]
    if not _check(_add_inputs(state,row["research_inputs"]) and _add_inputs(state,row["inputs"]),"artifact fixture inputs"): return false
    if not _check(_finish(state,site,R24EarnedGear.start_artifact_order(state,crafter.id,"artifact_research",ARTIFACT)) and _finish(state,site,R24EarnedGear.start_artifact_order(state,crafter.id,"artifact_learn",ARTIFACT)),"artifact actual research and learning"): return false
    var production := R24EarnedGear.start_artifact_order(state,crafter.id,"artifact_craft",ARTIFACT)
    if not _check(_finish(state,site,production),"artifact paid material production"): return false
    var item_id := "r24_artifact:"+str(production["job_id"])
    if not _check(site.production_state.get("artifacts",{}).has(item_id),"artifact production identity"): return false
    # All other actors are explicitly held; the sole eligible recipient is
    # outside the forge workforce, as permitted by the existing stock policy.
    for other in state.disciples.values():
        if other.id != recipient_id:
            WorkforceSystem.new().issue_command(state,other.id,WorkforceSystem.COMMAND_HOLD)
    var before_cash := state.sect.spirit_stones
    var before_wallet := recipient.spirit_stones
    var order := R24EarnedGear.auto_special_stock_attune(state,true)
    if not _check(bool(order.get("ok",false)) and str(site.production_state["jobs"][0]["worker_id"]) == str(recipient_id) and R24EarnedGear.item_reserved(state,item_id),"automatic artifact stock attunement: "+str(order)): return false
    if not _check(not bool(R24EarnedGear.auto_special_stock_attune(state,true).get("ok",false)),"reserved artifact not assigned twice"): return false
    var loaded := _reload(state,"artifact")
    if not _check(loaded != null,"pending artifact SaveService round trip"): return false
    state = loaded
    site = state.buildings[site_id]
    recipient = state.disciples[recipient_id]
    var replay_job: Dictionary = site.production_state["jobs"][0].duplicate(true)
    if not _check(_finish(state,site,order),"loaded artifact completes"): return false
    var item: Dictionary = site.production_state["artifacts"][item_id]
    if not _check(str(item["owner_id"]) == str(recipient_id) and int(item["slot"]) == 0 and R24EarnedGear.equipped_artifacts(state,recipient).size() == 1 and not R24EarnedGear.item_reserved(state,item_id) and state.sect.spirit_stones == before_cash and recipient.spirit_stones == before_wallet,"actual artifact ownership and combat consumer without new fee"): return false
    site.production_state["jobs"] = [replay_job]
    R24EarnedGear.process_site(state,site)
    return _check(site.production_state["jobs"].is_empty() and site.production_state["artifacts"].size() == 1 and state.sect.spirit_stones == before_cash and not bool(R24EarnedGear.auto_special_stock_attune(state,true).get("ok",false)),"artifact terminal replay and owner retention")

func _forge_stock_identity() -> bool:
    var fixture := _fixture()
    if not _check(not fixture.is_empty(),"forge fixture"): return false
    var state: SimulationState = fixture["state"]
    var site: BuildingState = fixture["site"]
    var worker: DiscipleState = fixture["learner"]
    var other: DiscipleState = fixture["mentor"]
    site.production_state["blueprints"] = {CLOAK:"qa-blueprint"}
    site.production_state["learned"] = {str(worker.id):{CLOAK:"qa-personal"},str(other.id):{CLOAK:"qa-personal"}}
    var row := R24EarnedGear.definition(CLOAK)
    if not _check(_add_inputs(state,row["bom"]),"forge fixture inputs"): return false
    var item_id := "qa-consumer-stock"
    var item := R24EarnedGear.make_earned_item(CLOAK,1,item_id,"craft","qa-craft","qa-consumer-stock",true)
    state.sect.equipment_items[item_id] = item
    if not _check(R24EarnedGear.auto_forge_candidate(state,worker).is_empty(),"available earned stock satisfies self-supply"): return false
    state.sect.equipment_items.erase(item_id)
    state.sect.equipment_items["qa-wrong-key"] = item
    if not _check(R24EarnedGear.auto_forge_candidate(state,worker) == CLOAK,"wrong dictionary identity cannot satisfy usable stock"): return false
    state.sect.equipment_items.erase("qa-wrong-key")
    state.sect.equipment_items[item_id] = item.duplicate(true)
    state.sect.equipment_items[item_id].erase("r24_source_kind")
    state.sect.equipment_items[item_id].erase("r24_source_receipt")
    if not _check(R24EarnedGear.valid_item(state.sect.equipment_items[item_id]) and R24EarnedGear.auto_forge_candidate(state,worker) == CLOAK,"legacy stock not eligible for automatic issue cannot suppress work"): return false
    state.sect.equipment_items[item_id] = item
    if not _check(_add_inputs(state,row["bom"]) and WarehouseSystem.new().add(state,&"r24.enhance.crystal.1",2),"separate enhancement and craft inputs"): return false
    var reserved := R24EarnedGear.start_order(state,other.id,CLOAK,"enhance",item_id)
    if not _check(bool(reserved.get("ok",false)) and R24EarnedGear.item_reserved(state,item_id) and R24EarnedGear.auto_forge_candidate(state,worker) == CLOAK,"reserved stock unavailable to auto-issue does not suppress paid demand: "+str(reserved)): return false
    return true

func _trip_cost_allocation() -> bool:
    # Isolated arithmetic check: all six partial uses conserve purchase cents.
    var total := 0
    for remaining in range(6,0,-1):
        total += EconomySystem.pve_trip_talisman_cost_cents(101,6,remaining,1)
    return _check(total == 10100 and EconomySystem.pve_trip_talisman_cost_cents(101,6,3,0) == 0 and EconomySystem.pve_trip_talisman_cost_cents(101,6,3,4) == -1,"exact cost basis and invalid use rejection")

# Isolated bookkeeping fixture, never inserted into the earned journey.
# Verify an interrupted trip remains incomplete, conserves the paid basis
# and cannot be closed/charged twice. Actual earned proof is separate.
func _trip_interruption_accounting() -> bool:
    var fixture := _fixture()
    if not _check(not fixture.is_empty(),"trip accounting fixture"): return false
    var state: SimulationState = fixture["state"]
    var learner: DiscipleState = fixture["learner"]
    var id := str(learner.id)
    var encounter := "pve:auto_hunter:fixture"
    var key := "pve-trip:"+encounter
    var row := {"opening_goods":{"yeu_dan":2},"unsold":{"yeu_dan":3},"bounty":12,"sales":0,"formation_paid":24,"formation_received":0,"medicine_quote":0,"talisman_basis":{"paid-item":{"price":101,"acquired":6,"remaining":6}},"practice":false}
    state.sect.economy_a_receipts[key] = {"kind":"pve_autonomous_trip","status":"active","members":{id:row},"formation_gross":24,"formation_net":17,"formation_tax":7}
    var economy := EconomySystem.new()
    economy.record_pve_trip_sale(state,encounter,{"kind":"merchant_buyback","disciple_id":id,"resource_id":"yeu_dan","quantity":4,"cost":40})
    if not _check(int(row["sales"]) == 20 and int(row["unsold"]["yeu_dan"]) == 1,"FIFO excludes previous inventory and retains unsold loot"): return false
    economy.record_pve_trip_withdrawal(state,encounter,id,{"r24_talisman_usage":{"paid-item":{"count":2}}})
    var battle := MapBattleV2.new(1)
    battle.encounter_id = encounter
    battle.now = 60.0
    state.sect.v2_pve_settlement_receipts[encounter] = {"members":{}}
    var wallet := learner.spirit_stones
    economy.close_pve_trip(state,battle)
    var settled: Dictionary = state.sect.economy_a_receipts[key].duplicate(true)
    economy.close_pve_trip(state,battle)
    return _check(str(settled["status"]) == "completed" and bool(settled["interrupted"]) and not bool(row["complete"]) and int(row["talisman_cost_cents"]) == 3366 and learner.spirit_stones == wallet and settled == state.sect.economy_a_receipts[key],"interrupted trip cost and no duplicate settlement")

# Isolated transaction fixture only. Never write the longitudinal earned Save.
func _paid_material_contribution() -> bool:
    var path := "user://qa_r24_contribution_fixture.json"
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
    var runtime := LiveGameRuntimeV2.new()
    var started := runtime.start(path,1814000000,3035125)
    if not _check(bool(started.get("ok",false)) and bool(started.get("created",false)),"contribution fixture start"): return false
    var state := runtime.state()
    var economy := EconomySystem.new()
    var warehouse := WarehouseSystem.new()
    if not _check(economy.live_business_enabled(state) and state.sect.techniques_enabled,"live contribution fixture policy"): return false
    var actor: DiscipleState = null
    for value in state.disciples.values():
        if value.hp > 0.0 and value.region_id == &"sect" and value.active_pve_encounter_id.is_empty():
            actor = value
            break
    if not _check(actor != null,"contribution seller exists"): return false
    var id := actor.id
    # Fixture goods solely for exercising the real transfer, not earned proof.
    actor.merchant_goods["yeu_dan"] = 2
    actor.merchant_goods["linh_moc"] = 1
    var cp := actor.contribution_points
    var wallet := actor.spirit_stones
    var treasury := state.sect.spirit_stones
    var stock := warehouse.quantity(state,&"yeu_dan")
    var invalid := economy.merchant_buy_personal_goods(state,actor,&"yeu_dan",3,"qa-contribution-invalid")
    if not _check(not bool(invalid.get("ok",false)) and actor.contribution_points == cp and actor.spirit_stones == wallet and state.sect.spirit_stones == treasury and warehouse.quantity(state,&"yeu_dan") == stock,"rejected transfer grants nothing"): return false
    var trade := economy.merchant_buy_personal_goods(state,actor,&"yeu_dan",1,"qa-contribution-paid")
    var receipt: Dictionary = trade.get("receipt",{})
    var cost := int(receipt.get("cost",0))
    if not _check(bool(trade.get("ok",false)) and cost > 0 and int(receipt.get("contribution",0)) == 2 and actor.contribution_points == cp+2 and actor.spirit_stones == wallet+cost and state.sect.spirit_stones == treasury-cost and warehouse.quantity(state,&"yeu_dan") == stock+1 and int(actor.merchant_goods.get("yeu_dan",0)) == 1,"paid eligible delivery conserves cash stock and contribution"): return false
    var ordinary := economy.merchant_buy_personal_goods(state,actor,&"linh_moc",1,"qa-contribution-ordinary")
    if not _check(bool(ordinary.get("ok",false)) and not ordinary.get("receipt",{}).has("contribution") and actor.contribution_points == cp+2,"ordinary resource grants no contribution"): return false
    # A legacy matching receipt lacks the new field; replay must not backfill.
    state.sect.economy_a_receipts["merchant-buy:qa-contribution-legacy"] = {"kind":"merchant_buyback","disciple_id":str(id),"resource_id":"yeu_dan","quantity":1,"unit_price":cost,"cost":cost,"tick":state.tick,"day":0}
    var legacy := economy.merchant_buy_personal_goods(state,actor,&"yeu_dan",1,"qa-contribution-legacy")
    if not _check(bool(legacy.get("replay",false)) and actor.contribution_points == cp+2 and int(actor.merchant_goods.get("yeu_dan",0)) == 1,"no retroactive contribution"): return false
    var exported := economy.merchant_export_personal_goods(state,actor,&"yeu_dan",1,"qa-contribution-export")
    if not _check(bool(exported.get("ok",false)) and actor.contribution_points == cp+2 and not exported.get("receipt",{}).has("contribution"),"NPC export grants no contribution"): return false
    var wallet_after := actor.spirit_stones
    var cash_after := state.sect.spirit_stones
    var reloaded := _reload(state,"material_contribution")
    if not _check(reloaded != null,"material contribution canonical reload"): return false
    var restored: DiscipleState = reloaded.disciples[id]
    var replay := economy.merchant_buy_personal_goods(reloaded,restored,&"yeu_dan",1,"qa-contribution-paid")
    if not _check(bool(replay.get("replay",false)) and int(replay.get("receipt",{}).get("contribution",0)) == 2 and restored.contribution_points == cp+2 and restored.spirit_stones == wallet_after and reloaded.sect.spirit_stones == cash_after and warehouse.quantity(reloaded,&"yeu_dan") == stock+1,"cold replay conserves contribution money stock"): return false
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
    print("R24 PAID MATERIAL CONTRIBUTION PASS: ELIGIBLE DELIVERY, REJECTION, NONELIGIBLE, NPC EXPORT, LEGACY REPLAY, COLD REPLAY")
    return true

func _workshop_source_planner() -> bool:
    # Market/source mission must net pending output and respect explicit opt-outs.
    if not _check(WorkforceSystem.mission_remaining(52,8,0) == 44 and WorkforceSystem.mission_remaining(52,8,4) == 40 and WorkforceSystem.mission_remaining(52,52,4) == 0,"mission quantity nets stock and reserved deliveries"): return false
    if not _check(WorkforceSystem.mission_preferences_allow({"formation":3},&"forestry") and not WorkforceSystem.mission_preferences_allow({"forestry":0},&"forestry") and not WorkforceSystem.mission_preferences_allow({"alchemy":3},&"forestry"),"temporary source mission preserves explicit preferences"): return false
    # Pure decision checks using the canonical five-level source slot rule.
    if not _check(BuildingSystem.workshop_capacity_target(1,2,1,5,true,true) == 1,"use existing vacant source slot before upgrade"): return false
    if not _check(BuildingSystem.workshop_capacity_target(1,2,2,5,false,true) == 1,"no speculative source upgrade without opted-in worker"): return false
    if not _check(BuildingSystem.workshop_capacity_target(1,2,2,5,true,false) == 1,"no capacity investment for depleted finite source"): return false
    if not _check(BuildingSystem.workshop_capacity_target(1,2,2,5,true,true) == 5 and BuildingSystem.workshop_capacity_target(5,3,3,5,true,true) == 10,"capacity target follows authored slot interval"): return false
    var fixture := _fixture()
    if not _check(not fixture.is_empty(),"workshop source fixture"): return false
    var state: SimulationState = fixture["state"]
    var buildings := BuildingSystem.new()
    var warehouse := WarehouseSystem.new()
    var wood := warehouse.available_quantity(state,&"linh_moc")
    var missing := buildings.workshop_source_shortfalls(state,{"linh_moc":wood+4,"thanh_thiet":0})
    var plan := buildings.workshop_source_plan(state,{"linh_moc":wood+4,"thanh_thiet":0})
    if not _check(missing == {"linh_moc":4} and plan.get("missing",{}) == missing and warehouse.available_quantity(state,&"linh_moc") == wood,"actual shortage planner is read-only"): return false
    var higher := BuildingSystem.reinvest_source_levels({"forest_r02_wood":1,"huyen_thiet":1})
    return _check(int(higher.get("linh_forest",0)) == 10 and int(higher.get("mine",0)) == 10,"existing authored material gates")

func _sect_specialist_cash() -> bool:
    var fixture := _fixture()
    if not _check(not fixture.is_empty(),"specialist cash fixture"): return false
    var state: SimulationState = fixture["state"]
    var worker: DiscipleState = fixture["learner"]
    var economy := EconomySystem.new()
    for profession in ["talisman","formation"]:
        var contract := {"version":2,"worker_id":str(worker.id),"profession":profession,"seconds":120,"tax_pct":30,"premium":false,"worker_realm":1,"premium_reference_lt":0,"treasury_funded":true}
        var id: String = "qa-sect-specialist:"+str(profession)
        var cash := state.sect.spirit_stones
        var wallet := worker.spirit_stones
        var paid := economy.settle_production_income(state,worker,id,0,{"profession":profession},contract)
        if not _check(bool(paid.get("ok",false)) and state.sect.spirit_stones == cash-84 and worker.spirit_stones == wallet+84 and int(paid.get("receipt",{}).get("treasury_debit",0)) == 120,"specialist actual treasury transfer "+profession): return false
        var replay := economy.settle_production_income(state,worker,id,0,{"profession":profession},contract)
        if not _check(bool(replay.get("already_settled",false)) and state.sect.spirit_stones == cash-84 and worker.spirit_stones == wallet+84,"specialist replay cannot double pay"): return false
        var impossible: Dictionary = contract.duplicate(true)
        impossible["seconds"] = state.sect.spirit_stones+1
        if not _check(not bool(economy.labor_delivery_preview(state,worker,id+":unfunded",impossible).get("ok",false)),"specialist rejects unfunded work"): return false
    return true

# Isolated transaction fixture; not the longitudinal earned Save.
func _simple_talisman_cycle() -> bool:
    var path := "user://qa_simple_talisman_cycle.json"
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
    var runtime := LiveGameRuntimeV2.new()
    var opened := runtime.start(path,1814000000,3035125)
    if not _check(bool(opened.get("ok",false)) and bool(opened.get("created",false)),"simple cycle fixture start"): return false
    var state := runtime.state()
    var economy := EconomySystem.new()
    var buildings := BuildingSystem.new()
    var workforce := WorkforceSystem.new()
    state.sect.spirit_stones = 100000
    state.sect.economy_a_policy["labor_tax_pct"] = 30
    state.sect.economy_a_policy["pve_hunt_share"] = 0
    state.sect.work_policy = WorkforceSystem.POLICY_PRODUCTION
    state.sect.equipment_policy = EquipmentSystem.POLICY_COMBAT
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null:
        site = buildings.create_building(BuildingSystem.TYPE_R24_FORGE)
        state.buildings[str(site.id)] = site
    site.level = 1
    # A real assigned group member is not necessarily one of the active
    # worker slots. New Game already assigns two founders to the forge group.
    # Select a real eligible occupant of this station, not the arbitrary first
    # available actor in the roster. Never bypass production slot limits.
    var worker: DiscipleState = null
    for actor in state.disciples.values():
        actor.work_preferences["talisman"] = 0
    var active_ids: Array[StringName] = buildings.active_worker_ids(state,site)
    for id in active_ids:
        var candidate: DiscipleState = state.disciples.get(id)
        if R24EarnedGear.worker_available_for_mentoring(state,candidate) and workforce.command_kind(candidate) == &"":
            worker = candidate
            break
    if worker == null and buildings.assigned_worker_ids(state,site).size() < buildings.worker_slots(site):
        var roster: Array = state.disciples.keys()
        roster.sort()
        for id in roster:
            var candidate: DiscipleState = state.disciples[id]
            if R24EarnedGear.worker_available_for_mentoring(state,candidate) and workforce.command_kind(candidate) == &"":
                worker = candidate
                break
    if not _check(worker != null and economy.live_business_enabled(state),"simple cycle eligible live worker; active="+str(active_ids)): return false
    if not _check(workforce.assign_group(state,worker.id,site.worker_group_id) and workforce.assign_worksite(state,worker.id,site.id) and buildings.active_worker_ids(state,site).has(worker.id),"simple cycle real active forge assignment; worker="+str(worker.id)+" active="+str(buildings.active_worker_ids(state,site))): return false
    worker.current_action = &"EVALUATE"
    worker.work_preferences["talisman"] = 3
    var variant := EconomySystem.STARTER_TALISMAN_ID
    var row: Dictionary = R24EarnedGear.talisman_catalogue()[variant]
    if not _check(int(row["facility"]) == 1 and not row["inputs"].has("yeu_dan") and _add_inputs(state,row["research_inputs"]) and _add_inputs(state,row["inputs"]),"starter common-material recipe"): return false
    if not _check(economy.npc_starter_talisman_demand(state,row) and WorkforceSystem.pve_priority_share(state) == 0,"NPC demand without hunting"): return false
    var research_plan: Dictionary = R24EarnedGear.priority_talisman_supply_plan(state)
    if not _check(str(research_plan.get("kind","")) == "talisman_research" and str(research_plan.get("variant","")) == variant and str(research_plan.get("worker","")) == str(worker.id) and str(research_plan.get("buyer","")) == "npc","starter research actual plan="+str(research_plan)+" active="+str(buildings.active_worker_ids(state,site))+" realm="+str(worker.v2_realm_progress.get("cultivation",{}))+" priority="+str(workforce.effective_priority(state,worker,WorkforceSystem.PROF_TALISMAN))+" budget="+str(economy.r11_capital_budget(state))): return false
    for kind in ["talisman_research","talisman_learn","talisman_craft"]:
        var order := R24EarnedGear.auto_talisman_order(state)
        if not _check(bool(order.get("ok",false)) and not site.production_state.get("jobs",[]).is_empty() and str(site.production_state["jobs"][0]["kind"]) == kind and _finish(state,site,order),"independent "+str(kind)+": "+str(order)): return false
    var item_ids: Array = site.production_state.get("talismans",{}).keys()
    if not _check(item_ids.size() == 1 and not WorkforceSystem.pve_paid_preparation_blocked(state,worker),"stock delivered; solo not gated by purchase"): return false
    var item_id := str(item_ids[0])
    var before := state.sect.spirit_stones
    var quota := economy.market_remaining(state)
    var sold := economy.sell_talisman_to_npc(state,site,item_id)
    var receipt: Dictionary = sold.get("receipt",{})
    if not _check(bool(sold.get("ok",false)) and not site.production_state["talismans"].has(item_id) and economy.market_remaining(state) == quota-1 and state.sect.spirit_stones == before+int(receipt.get("business_sect_net",0)) and int(receipt.get("quote",{}).get("sect_margin_floor",0)) > 0,"actual profitable external sale"): return false
    var site_id := str(site.id)
    var saved := _reload(state,"simple_talisman_export")
    if not _check(saved != null,"simple export cold save"): return false
    state = saved
    site = state.buildings[site_id]
    var cash := state.sect.spirit_stones
    if not _check(bool(economy.sell_talisman_to_npc(state,site,item_id).get("already_settled",false)) and state.sect.spirit_stones == cash,"export exactly once after reload"): return false
    for resource in row["inputs"]:
        var purchase := economy.buy_from_npc_v1(state,StringName(str(resource)),int(row["inputs"][resource]),"qa-simple-reinvest:"+str(resource))
        if not _check(bool(purchase.get("ok",false)),"paid reinvestment "+str(resource)): return false
    var next := R24EarnedGear.auto_talisman_order(state)
    if not _check(bool(next.get("ok",false)) and not site.production_state.get("jobs",[]).is_empty() and str(site.production_state["jobs"][0]["kind"]) == "talisman_craft" and _finish(state,site,next),"second craft from real purchased materials"): return false
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
    print("R24 SIMPLE TALISMAN CYCLE PASS: R1, NO HUNTER, PAID CRAFT, EXTERNAL SALE, COLD REPLAY, REINVEST")
    return true

func _run() -> void:
    if not _simple_talisman_cycle() or not _sect_specialist_cash() or not _workshop_source_planner() or not _trip_cost_allocation() or not _trip_interruption_accounting() or not _talisman_mentor() or not _artifact_stock() or not _forge_stock_identity() or not _paid_material_contribution():
        quit(1)
        return
    print("R24 PROFESSION CONSUMER LIFECYCLE PASS: TALISMAN MENTOR, PAID OUTPUT, ARTIFACT STOCK, FORGE DEMAND, SAVE/REPLAY")
    quit(0)
