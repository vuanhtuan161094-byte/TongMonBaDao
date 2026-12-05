extends SceneTree

# Isolated admission/occupation fixtures plus a zero-capital earned cash loop.
# These exercise canonical transactions, not a full 30-realm player journey.
var checks := 0
var buildings := BuildingSystem.new()
var economy := EconomySystem.new()
var workforce := WorkforceSystem.new()
var warehouse := WarehouseSystem.new()

func _init() -> void:
    call_deferred("_run")

func _check(value: bool, label: String) -> bool:
    checks += 1
    if not value:
        push_error("R24 ECONOMY CLOSURE: "+label)
    return value

func _run() -> void:
    if not _source_matrix() or not _legacy_resource_reload() or not _paid_mining_completion() or not _alchemy_interruptions() or not _funded_medicine_demand() or not _funded_regional_demand() or not _commission_verified_tier() or not _earned_ordinary_market_loop():
        quit(1)
        return
    print("R24 ECONOMY CLOSURE PASS checks=%d"%checks)
    quit(0)

func _fixture(profession: StringName) -> Dictionary:
    var state := P37Factory.create_state(3031251)
    economy.enable_v1(state)
    state.sect.economy_a_policy["r24_funded_jobs"] = true
    state.sect.economy_a_policy["sect_pay_reserve"] = 0
    state.sect.spirit_stones = 1000000
    state.sect.disciple_v2_birth_enabled = true
    state.sect.v2_training_enabled = true
    state.sect.v2_training_rules = DiscipleTrainingContentV2.canonical_rules()
    state.sect.disciple_capacity = state.disciples.size()+2
    var actors: Array[DiscipleState] = []
    for seed in [303811,303812]:
        var candidate := DiscipleGeneratorOpenPoints.new().generate_candidate(state,DiscipleGeneratorV2.SOURCE_ORDINARY,seed)
        state.recruitment_candidates[candidate.id] = candidate
        if not bool(RecruitmentSystem.new().accept_candidate(state,candidate.id).get("ok",false)):
            return {}
        actors.append(state.disciples[candidate.id])
    var site := buildings.building_for_profession(state,profession)
    for other in state.disciples.values():
        if other.work_group_id == site.worker_group_id:
            other.work_group_id = &""
            other.worksite_building_id = &""
    for actor in actors:
        actor.work_group_id = site.worker_group_id
        actor.worksite_building_id = site.id
        actor.current_action = &"EVALUATE"
    # Expertise fixture only; no character cultivation/body EXP is changed.
    actors[1].profession_xp[str(profession)] = 100000.0
    state.sect.workforce_event_count += 1
    return {"state":state,"site":site,"worker":actors[0],"mentor":actors[1]}

func _source_matrix() -> bool:
    for profession in [WorkforceSystem.PROF_MINING,WorkforceSystem.PROF_FORESTRY]:
        var f := _fixture(profession)
        if not _check(not f.is_empty(),"real recruit source fixture"):
            return false
        var state: SimulationState = f["state"]
        var site: BuildingState = f["site"]
        var worker: DiscipleState = f["worker"]
        var mentor: DiscipleState = f["mentor"]
        site.level = 70 # Isolated facility-gate matrix, not earned progression.
        var options: Dictionary = BuildingSystem.MINE_ORE_OPTIONS if profession == WorkforceSystem.PROF_MINING else BuildingSystem.FOREST_MATERIAL_OPTIONS
        for raw_resource in options:
            var resource := StringName(raw_resource)
            var selected := buildings.select_mine_ore(state,site.id,resource) if profession == WorkforceSystem.PROF_MINING else buildings.select_forest_material(state,site.id,resource)
            if not _check(bool(selected.get("ok",false)),"select authored source "+str(resource)):
                return false
            for funded in [false,true]:
                state.sect.economy_a_policy["r24_funded_jobs"] = funded
                for cash in [0,1000000]:
                    state.sect.spirit_stones = cash
                    var quote := economy.r24_quote_cents(state,worker,profession,str(resource))
                    var expected: bool = (not funded and resource != BuildingSystem.R24_DEEP_ORE) or (funded and quote >= 0 and cash > 0)
                    var before_stock := warehouse.quantity(state,resource)
                    var before_xp := workforce.profession_xp(worker,profession)
                    var before_receipts := state.sect.economy_a_receipts.size()
                    var available := buildings.work_available(state,profession,worker)
                    var order := workforce.perform_work(state,worker,profession)
                    var label := "%s funded=%s cash=%d"%[str(resource),str(funded),cash]
                    if not _check(bool(order.get("ok",false)) == expected,label+" admission "+str(order)):
                        return false
                    if funded and not _check(available == expected,label+" availability agrees"):
                        return false
                    if not _check(warehouse.quantity(state,resource) == before_stock and workforce.profession_xp(worker,profession) == before_xp and state.sect.spirit_stones == cash and state.sect.economy_a_receipts.size() == before_receipts,label+" no premature delivery/payment"):
                        return false
                    if expected:
                        if not _check(buildings.cancel_resource_timer(state,worker.id),label+" release uncompleted job"):
                            return false
                    worker.current_action = &"EVALUATE"
                    mentor.current_action = &"EVALUATE"
                    if funded:
                        var taught := buildings.start_mentored_production(state,site.id,worker.id,mentor.id)
                        if not _check(bool(taught.get("ok",false)) == expected,label+" same mentor source/funding gate"):
                            return false
                        if expected and not _check(buildings.cancel_resource_timer(state,worker.id),label+" release mentor pair"):
                            return false
    return true

func _legacy_resource_reload() -> bool:
    var f := _fixture(WorkforceSystem.PROF_FORESTRY)
    var state: SimulationState = f["state"]
    var site: BuildingState = f["site"]
    var worker: DiscipleState = f["worker"]
    var worker_id := worker.id
    state.sect.economy_a_policy["r24_funded_jobs"] = false
    buildings.select_forest_material(state,site.id,&"forest_r01_wood2")
    var started := workforce.perform_work(state,worker,WorkforceSystem.PROF_FORESTRY)
    if not _check(bool(started.get("ok",false)),"legacy source may admit before funded switch"):
        return false
    var job: Dictionary = buildings.resource_timer_jobs(site)[0].duplicate(true)
    var old_stock := warehouse.quantity(state,&"forest_r01_wood2")
    var old_xp := workforce.profession_xp(worker,WorkforceSystem.PROF_FORESTRY)
    state.sect.economy_a_policy["r24_funded_jobs"] = true
    var save := SaveService.new()
    var path := "user://r24_economy_legacy_source.json"
    if not _check(save.save_to_path(state,path) == OK,"legacy pending source saved"):
        return false
    state = save.load_from_path(path)
    if not _check(state != null,"legacy pending source loaded"):
        return false
    site = buildings.primary_building(state,BuildingSystem.TYPE_LINH_FOREST)
    worker = state.disciples[worker_id]
    state.tick = int(job["finish_tick"])
    buildings._process_resource_timers(state,site)
    if not _check(warehouse.quantity(state,&"forest_r01_wood2") == old_stock+int(job["output_quantity"]) and is_equal_approx(workforce.profession_xp(worker,WorkforceSystem.PROF_FORESTRY),old_xp+float(job["profession_xp_gain"])) and state.sect.economy_a_receipts.has("wage:"+str(job["job_id"])),"legacy in-flight snapshot settles after new admission lock"):
        return false
    var after_cash := state.sect.spirit_stones
    var after_stock := warehouse.quantity(state,&"forest_r01_wood2")
    var data := site.production_state.duplicate(true)
    data["economy_a_jobs"] = [job]
    site.production_state = data
    state.disciples.erase(worker_id) # Terminal receipt must win before absent payee.
    buildings._process_resource_timers(state,site)
    state.disciples[worker_id] = worker
    return _check(buildings.resource_timer_jobs(site).is_empty() and warehouse.quantity(state,&"forest_r01_wood2") == after_stock and state.sect.spirit_stones == after_cash,"legacy terminal stale snapshot cannot replay or remain reserved")

func _paid_mining_completion() -> bool:
    var f := _fixture(WorkforceSystem.PROF_MINING)
    var state: SimulationState = f["state"]
    var site: BuildingState = f["site"]
    var worker: DiscipleState = f["worker"]
    var worker_id := worker.id
    site.level = 70 # Isolated authored source gates; no realm/EXP grant.
    var save := SaveService.new()
    for resource in [&"thanh_thiet",&"huyen_thiet",&"than_mach_tinh"]:
        buildings.select_mine_ore(state,site.id,resource)
        var stock := warehouse.quantity(state,resource)
        var xp := workforce.profession_xp(worker,WorkforceSystem.PROF_MINING)
        var cash := state.sect.spirit_stones
        var wallet := worker.spirit_stones
        var carry := int(worker.metrics.get("r24_wage_fraction_cents",0))
        var started := workforce.perform_work(state,worker,WorkforceSystem.PROF_MINING)
        if not _check(bool(started.get("ok",false)),"paid mining admission "+str(resource)):
            return false
        var job: Dictionary = buildings.resource_timer_jobs(site)[0].duplicate(true)
        if not _check(save.save_to_path(state,"user://r24_paid_mining.json") == OK,"paid mining pending save "+str(resource)):
            return false
        state = save.load_from_path("user://r24_paid_mining.json")
        if not _check(state != null,"paid mining pending reload "+str(resource)):
            return false
        site = buildings.primary_building(state,BuildingSystem.TYPE_MINE)
        worker = state.disciples[worker_id]
        state.tick = int(job["finish_tick"])
        buildings._process_resource_timers(state,site)
        var paid := worker.spirit_stones-wallet
        var entitlement := paid*100+int(worker.metrics.get("r24_wage_fraction_cents",0))-carry
        if not _check(warehouse.quantity(state,resource) == stock+int(job["output_quantity"]) and is_equal_approx(workforce.profession_xp(worker,WorkforceSystem.PROF_MINING),xp+float(job["profession_xp_gain"])) and entitlement == int(job["r24_wage_cents"]) and state.sect.spirit_stones == cash-paid and state.sect.economy_a_receipts.has("wage:"+str(job["job_id"])),"paid mining frozen output/XP/quote "+str(resource)):
            return false
        var data := site.production_state.duplicate(true)
        data["economy_a_jobs"] = [job]
        site.production_state = data
        buildings._process_resource_timers(state,site)
        if not _check(buildings.resource_timer_jobs(site).is_empty() and warehouse.quantity(state,resource) == stock+int(job["output_quantity"]) and state.sect.spirit_stones == cash-paid,"paid mining terminal replay "+str(resource)):
            return false
    return true

func _alchemy_interruptions() -> bool:
    var f := _fixture(WorkforceSystem.PROF_ALCHEMY)
    var state: SimulationState = f["state"]
    var site: BuildingState = f["site"]
    var worker: DiscipleState = f["worker"]
    var recipe := &"sx02_recipe_heal_r01"
    if not _check(buildings.set_alchemy_recipe(state,site.id,recipe),"select genuine paid alchemy recipe"):
        return false
    # Material fixture isolates occupation/settlement; the later market loop
    # produces its own stock and cash without replenishment.
    for resource in buildings.alchemy_registry.inputs(recipe):
        warehouse.add(state,StringName(resource),int(buildings.alchemy_registry.inputs(recipe)[resource]))
    var order := workforce.perform_work(state,worker,WorkforceSystem.PROF_ALCHEMY)
    if not _check(bool(order.get("ok",false)),"start funded alchemy "+str(order)):
        return false
    var job: Dictionary = buildings.alchemy_jobs(state,site)[0].duplicate(true)
    var output := StringName(job["output_resource_id"])
    var before_stock := warehouse.quantity(state,output)
    var before_cash := state.sect.spirit_stones
    var before_xp := workforce.profession_xp(worker,WorkforceSystem.PROF_ALCHEMY)
    var worker_id := worker.id
    for interruption in ["missing","hp","injury","region","pve"]:
        state.tick = int(buildings.alchemy_jobs(state,site)[0]["finish_tick"])
        match interruption:
            "missing": state.disciples.erase(worker_id)
            "hp": worker.hp = 0.0
            "injury": worker.injury_level = 1
            "region": worker.region_id = &"qing_zhu_lin"
            "pve": worker.active_pve_encounter_id = "qa-occupation"
        buildings._process_alchemy_jobs(state,site)
        state.disciples[worker_id] = worker
        worker.hp = worker.max_hp
        worker.injury_level = 0
        worker.region_id = &"sect"
        worker.active_pve_encounter_id = ""
        if not _check(buildings.alchemy_jobs(state,site).size() == 1 and warehouse.quantity(state,output) == before_stock and state.sect.spirit_stones == before_cash and workforce.profession_xp(worker,WorkforceSystem.PROF_ALCHEMY) == before_xp and not state.sect.economy_a_receipts.has("wage:"+str(job["job_id"])),"paid alchemy pauses "+interruption):
            return false
    var save := SaveService.new()
    if not _check(save.save_to_path(state,"user://r24_economy_alchemy_pause.json") == OK,"paused alchemy saves"):
        return false
    state = save.load_from_path("user://r24_economy_alchemy_pause.json")
    if not _check(state != null,"paused alchemy loads"):
        return false
    site = buildings.primary_building(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    worker = state.disciples[worker_id]
    state.tick = int(buildings.alchemy_jobs(state,site)[0]["finish_tick"])
    buildings._process_alchemy_jobs(state,site)
    if not _check(warehouse.quantity(state,output) == before_stock+int(job["output_quantity"]) and is_equal_approx(workforce.profession_xp(worker,WorkforceSystem.PROF_ALCHEMY),before_xp+float(job["profession_xp_gain"])) and state.sect.economy_a_receipts.has("wage:"+str(job["job_id"])),"paid alchemy resumes exactly once"):
        return false
    var cash_after := state.sect.spirit_stones
    var data := site.production_state.duplicate(true)
    data["jobs"] = [job]
    site.production_state = data
    state.disciples.erase(worker_id)
    buildings._process_alchemy_jobs(state,site)
    return _check(buildings.alchemy_jobs(state,site).is_empty() and state.sect.spirit_stones == cash_after and warehouse.quantity(state,output) == before_stock+int(job["output_quantity"]),"terminal alchemy precedes absent-payee replay")

func _funded_medicine_demand() -> bool:
    var f := _fixture(WorkforceSystem.PROF_ALCHEMY)
    var state: SimulationState = f["state"]
    var site: BuildingState = f["site"]
    var worker: DiscipleState = f["worker"]
    var patient: DiscipleState = f["mentor"]
    SX01PillPolicy.install_new_game(state)
    state.sect.warehouse_resources.clear()
    warehouse.add(state,&"thanh_linh_thao",6) # Controlled real-input fixture.
    buildings.set_alchemy_recipe(state,site.id,SX01PillPolicy.HXD)
    var fixed := buildings.alchemy_can_start(state,worker)
    if not _check(SX01PillPolicy.planned_recipe(state,site,worker) == SX01PillPolicy.HXD and not bool(fixed.get("ok",false)) and str(fixed.get("reason","")) == "r24_production_quote_unavailable","fixed legacy recipe preserved and missing paid quote rejected"):
        return false
    SX01PillPolicy.configure(state,"recipe_mode","demand")
    SX01PillPolicy.configure(state,"target_hoi_xuan_dan",2)
    SX01PillPolicy.configure(state,"target_tu_khi_dan",0)
    SX01PillPolicy.configure(state,"auto_use_tu_khi_dan",false)
    var recipe := MedicineCatalogueV2.recipe_id(MedicineCatalogueV2.FAMILY_HEAL,1)
    var output := MedicineCatalogueV2.item_id(MedicineCatalogueV2.FAMILY_HEAL,1,1)
    if not _check(SX01PillPolicy.planned_recipe(state,site,worker) == recipe,"funded demand chooses existing HEAL family for actual owned realm"):
        return false
    var cash := state.sect.spirit_stones
    var started := workforce.perform_work(state,worker,WorkforceSystem.PROF_ALCHEMY)
    if not _check(bool(started.get("ok",false)) and warehouse.quantity(state,&"thanh_linh_thao") == 3 and warehouse.quantity(state,output) == 0 and state.sect.spirit_stones == cash,"paid medicine consumes authored inputs before output/payroll"):
        return false
    var job: Dictionary = buildings.alchemy_jobs(state,site)[0].duplicate(true)
    var demand := SX01PillPolicy.stock_plan(state,site)
    if not _check(int(demand["pending_hxd"]) == int(job["output_quantity"]) and int(demand["deficit_hxd"]) == 2-int(job["output_quantity"]),"graded pending output satisfies existing global target"):
        return false
    state.tick = int(job["finish_tick"])
    buildings._process_alchemy_jobs(state,site)
    if not _check(warehouse.quantity(state,output) == int(job["output_quantity"]) and state.sect.economy_a_receipts.has("wage:"+str(job["job_id"])),"graded demand recipe delivers real paid medicine"):
        return false
    var before_hp := patient.max_hp*0.5
    patient.hp = before_hp
    patient.current_action = &"EVALUATE"
    patient.work_group_id = &""
    patient.worksite_building_id = &""
    state.sect.workforce_event_count += 1
    state.sect.needs_enabled = true
    var before_realm := patient.v2_realm_progress.duplicate(true)
    state.tick = ceili(float(state.tick)/5.0)*5
    SX01PillPolicy.review(state)
    var potency := int(MedicineCatalogueV2.definition(output)["potency"])
    if not _check(warehouse.quantity(state,output) == 0 and is_equal_approx(patient.hp,minf(patient.max_hp,before_hp+potency)) and str(patient.b3_pill_state.get("receipt",{}).get("pill","")) == str(output) and patient.v2_realm_progress == before_realm,"existing care consumer uses graded output without EXP/formula changes"):
        return false
    warehouse.add(state,SX01PillPolicy.HXD,2)
    if not _check(int(SX01PillPolicy.stock_plan(state,site)["deficit_hxd"]) == 0,"usable legacy medicine still counts for future healthy-patient demand"):
        return false
    var health_fixture: Dictionary = {}
    for actor in state.disciples.values():
        if DiscipleRealmProgressV2.progression_ready(actor):
            health_fixture[actor.id] = {"hp":actor.hp,"max_hp":actor.max_hp}
            actor.max_hp = 5000.0
            actor.hp = 2500.0
    if not _check(warehouse.quantity(state,SX01PillPolicy.HXD) == 2 and int(SX01PillPolicy.stock_plan(state,site)["deficit_hxd"]) == 2 and SX01PillPolicy.planned_recipe(state,site,worker) == recipe,"ineffective legacy heal stock does not suppress graded care; inventory preserved"):
        return false
    for id in health_fixture:
        state.disciples[id].hp = float(health_fixture[id]["hp"])
        state.disciples[id].max_hp = float(health_fixture[id]["max_hp"])
    warehouse.consume(state,SX01PillPolicy.HXD,2)
    state.sect.spirit_stones = 0
    if not _check(SX01PillPolicy.planned_recipe(state,site,worker) == &"" and not bool(buildings.alchemy_can_start(state,worker).get("ok",false)),"unfunded medicine demand cannot fall back to legacy wage"):
        return false
    state.sect.spirit_stones = cash
    warehouse.consume(state,&"thanh_linh_thao",3)
    var field := buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    var field_data := buildings._ensure_spirit_field_state(state,field)
    workforce.set_work_preference(state,worker.id,WorkforceSystem.PROF_ALCHEMY,4)
    var crop := buildings._select_crop(state,field,field_data,"",worker)
    if not _check(crop == &"thanh_linh_thao" and SX01PillPolicy.planned_recipe(state,site,worker) == &"" and str(SX01PillPolicy.funded_demand_plan(state,site,worker,false).get("recipe_id","")) == str(recipe),"field plans actual graded inputs; alchemy waits for real stock"):
        return false
    site.production_state["recipe_enabled"] = false
    if not _check(buildings._select_crop(state,field,field_data,"",worker) == &"","disabled alchemy cannot authorize automatic field demand"):
        return false
    site.production_state["recipe_enabled"] = true
    workforce.issue_command(state,worker.id,WorkforceSystem.COMMAND_HOLD)
    if not _check(buildings._select_crop(state,field,field_data,"",worker) == &"","commanded alchemist cannot authorize automatic field demand"):
        return false
    workforce.clear_command(state,worker)
    workforce.set_work_preference(state,worker.id,WorkforceSystem.PROF_ALCHEMY,0)
    if not _check(buildings._select_crop(state,field,field_data,"",worker) == &"","disabled alchemist profession cannot authorize automatic field demand"):
        return false
    workforce.set_work_preference(state,worker.id,WorkforceSystem.PROF_ALCHEMY,4)
    worker.hp = 0.0
    return _check(buildings._select_crop(state,field,field_data,"",worker) == &"","unavailable alchemist cannot authorize automatic field demand")

# Accounting fixture uses isolated r6 actor progress only to finish real
# ordinary map battles. No Boss, scripted HP0, earned-pacing or balance claim.
func _commission_verified_tier() -> bool:
    var f := _fixture(WorkforceSystem.PROF_MINING)
    var state: SimulationState = f["state"]
    state.sect.v2_pve_enabled = true
    state.sect.economy_a_policy["r24_funded_jobs"] = false # Ordinary maps; no local-leader activation.
    var members: Array[StringName] = [f["worker"].id,f["mentor"].id]
    for id in members:
        var actor: DiscipleState = state.disciples[id]
        actor.v2_realm_progress["cultivation"]["realm"] = 6
        actor.v2_realm_progress["body"]["realm"] = 6
        DiscipleRealmProgressV2.sync_live_hp(actor)
        actor.work_group_id = &""
        actor.worksite_building_id = &""
    state.sect.workforce_event_count += 1
    # Deliberately incomplete/defeated historical rows are negative fixtures.
    state.sect.v2_pve_settlement_receipts["qa-no-claim"] = {"region_id":"hunt_r26","outcome":"win","reward_claimed":true}
    state.sect.v2_pve_settlement_receipts["qa-unclaimed"] = {"region_id":"hunt_r25","outcome":"win","reward_claimed":false}
    state.sect.v2_pve_reward_claims["qa-unclaimed"] = true
    state.sect.v2_pve_settlement_receipts["qa-defeat"] = {"region_id":"hunt_r24","outcome":"defeat","reward_claimed":true}
    state.sect.v2_pve_reward_claims["qa-defeat"] = true
    state.sect.v2_pve_reward_claims["qa-flag-only"] = true
    if not _check(not economy.r10_verified_region(state,"hunt_r26") and not economy.r10_verified_region(state,"hunt_r25") and not economy.r10_verified_region(state,"hunt_r24"),"commission cannot qualify incomplete/unclaimed/defeated historical regions"):
        return false
    var cap3 := int(HuntingMapV2.R24_REGIONS["hunt_r03"]["commissionLT"])
    var cap4 := int(HuntingMapV2.R24_REGIONS["hunt_r04"]["commissionLT"])
    var cash := state.sect.spirit_stones
    var first := _ordinary_commission_claim(state,members,"hunt_r03","commission-first-r3",true)
    var day0 := "r24-region-day:0"
    if not _check(bool(first.get("ok",false)) and int(first.get("regional_commission_lt",-1)) == int(cap3/3) and state.sect.spirit_stones == cash+int(cap3/3) and int(state.sect.economy_a_receipts.get(day0,{}).get("realm",0)) == 3,"newly verified current claim qualifies despite terminal reward flag finalizing afterward: "+str(first.get("reason",""))):
        return false
    if not _check(economy.r10_verified_region(state,"hunt_r03"),"actual current claim creates historical verified authority"):
        return false
    for id in ["qa-no-claim","qa-unclaimed","qa-defeat","qa-flag-only"]:
        state.sect.v2_pve_settlement_receipts.erase(id)
        state.sect.v2_pve_reward_claims.erase(id)
    var pinned: Dictionary = state.sect.economy_a_receipts[day0].duplicate(true)
    var higher := _ordinary_commission_claim(state,members,"hunt_r04","commission-higher-r4")
    if not _check(bool(higher.get("ok",false)) and int(higher.get("regional_commission_lt",-1)) == 0 and state.sect.economy_a_receipts[day0] == pinned and economy.r10_verified_region(state,"hunt_r04"),"new higher same-day claim cannot replace or receive existing daily pin"):
        return false
    for tranche in range(2,5):
        var accepted := _ordinary_commission_claim(state,members,"hunt_r03","commission-r3-%d"%tranche)
        var expected := int(tranche*cap3/3)-int((tranche-1)*cap3/3) if tranche <= 3 else 0
        if not _check(bool(accepted.get("ok",false)) and int(accepted.get("regional_commission_lt",-1)) == expected,"pinned distinct claim preserves exact integer tranche/cap %d"%tranche):
            return false
    if not _check(state.sect.spirit_stones == cash+cap3 and int(state.sect.economy_a_receipts[day0]["wins"]) == 3 and int(state.sect.economy_a_receipts[day0]["gross"]) == cap3,"three distinct pinned wins exhaust one authored sect-wide cap"):
        return false
    var save := SaveService.new()
    if not _check(save.save_to_path(state,"user://r24_commission_pin.json") == OK,"actual commission pin and claims save"):
        return false
    state = save.load_from_path("user://r24_commission_pin.json")
    if not _check(state != null and int(state.sect.economy_a_receipts[day0]["gross"]) == cap3 and economy.r10_verified_region(state,"hunt_r04"),"cold reload preserves pin and higher verified region"):
        return false
    state.tick = EconomySystem.V2_DAY_TICKS
    var low := _ordinary_commission_claim(state,members,"hunt_r02","commission-next-day-low")
    var day1 := "r24-region-day:1"
    if not _check(bool(low.get("ok",false)) and int(low.get("regional_commission_lt",-1)) == 0 and not state.sect.economy_a_receipts.has(day1) and state.sect.spirit_stones == cash+cap3,"first low claim with higher verified region neither pays nor pins next day"):
        return false
    var next := _ordinary_commission_claim(state,members,"hunt_r04","commission-next-day-eligible")
    return _check(bool(next.get("ok",false)) and int(next.get("regional_commission_lt",-1)) == int(cap4/3) and int(state.sect.economy_a_receipts.get(day1,{}).get("realm",0)) == 4 and int(state.sect.economy_a_receipts[day1]["wins"]) == 1 and state.sect.spirit_stones == cash+cap3+int(cap4/3),"first actual eligible claim pins next day at highest verified tier")

func _ordinary_commission_claim(state: SimulationState, members: Array[StringName], region: String, encounter_id: String, check_unfinished: bool = false) -> Dictionary:
    var party: Array = []
    for id in members:
        party.append({"disciple_id":str(id),"party_id":"commission-qa","role":"frontline","position":Vector2(8.0+0.3*party.size(),9.0)})
    var session := HuntingPveRunV2.new()
    var begun := session.begin(state,region,encounter_id,918273,party)
    if not bool(begun.get("ok",false)):
        return begun
    if check_unfinished:
        var cash := state.sect.spirit_stones
        var unfinished := session.claim()
        if not _check(not bool(unfinished.get("ok",false)) and state.sect.spirit_stones == cash and not state.sect.v2_pve_reward_claims.has(encounter_id),"unfinished encounter cannot qualify or pay commission"):
            return {"ok":false,"reason":"unfinished_commission"}
        var old_outcome := session.battle.outcome
        session.battle.active = false
        session.battle.outcome = "win"
        var forged := HuntingMapV2.claim_reward(state,session.spawn_data,session.battle)
        session.battle.active = true
        session.battle.outcome = old_outcome
        if not _check(not bool(forged.get("ok",false)) and state.sect.spirit_stones == cash and not state.sect.v2_pve_reward_claims.has(encounter_id),"fake win without canonical roster HP0 cannot qualify commission"):
            return {"ok":false,"reason":"forged_commission"}
    var finished := session.finish(1200)
    if not bool(finished.get("ok",false)) or session.battle.outcome != "win":
        return {"ok":false,"reason":"ordinary_commission_battle_not_won","detail":finished}
    if check_unfinished and not _check(not bool(state.sect.v2_pve_settlement_receipts[encounter_id].get("reward_claimed",false)) and not economy.r10_verified_region(state,region),"current terminal win is not yet historical claimed qualification"):
        return {"ok":false,"reason":"premature_verified_region"}
    var result := session.claim()
    if not bool(result.get("ok",false)):
        return result
    var cash_after := state.sect.spirit_stones
    var day_key := "r24-region-day:%d"%int(state.tick/EconomySystem.V2_DAY_TICKS)
    var receipt: Dictionary = state.sect.economy_a_receipts.get(day_key,{}).duplicate(true)
    var replay := session.claim()
    if not _check(not bool(replay.get("ok",false)) and state.sect.spirit_stones == cash_after and state.sect.economy_a_receipts.get(day_key,{}) == receipt,"ordinary claim replay cannot advance commission "+encounter_id):
        return {"ok":false,"reason":"commission_replay_changed"}
    return result

func _funded_regional_demand() -> bool:
    var f := _fixture(WorkforceSystem.PROF_ALCHEMY)
    var state: SimulationState = f["state"]
    var site: BuildingState = f["site"]
    var alchemist: DiscipleState = f["worker"]
    var gatherer: DiscipleState = f["mentor"]
    state.sect.disciple_capacity += 1
    var candidate := DiscipleGeneratorOpenPoints.new().generate_candidate(state,DiscipleGeneratorV2.SOURCE_ORDINARY,303813)
    state.recruitment_candidates[candidate.id] = candidate
    if not _check(bool(RecruitmentSystem.new().accept_candidate(state,candidate.id).get("ok",false)),"regional fixture recruits actual third V2 actor"):
        return false
    var hauler: DiscipleState = state.disciples[candidate.id]
    if not _check(buildings.ensure_main_hall(state) != null and bool(SectHallSystemV1.ensure_live(state).get("ok",false)),"regional scheduler uses canonical Hall and installed governance"):
        return false
    economy.install_r12_live_consumers(state)
    SX01PillPolicy.install_new_game(state)
    SX01PillPolicy.configure(state,"recipe_mode","demand")
    SX01PillPolicy.configure(state,"target_hoi_xuan_dan",1)
    SX01PillPolicy.configure(state,"target_tu_khi_dan",0)
    state.sect.warehouse_resources.clear()
    var recipe := MedicineCatalogueV2.recipe_id(MedicineCatalogueV2.FAMILY_HEAL,18)
    var required_level := buildings.alchemy_registry.required_profession_level(recipe)
    var required_hall := buildings.alchemy_registry.required_hall_level(recipe)
    # Isolated late-realm/verified-region predicate fixture, NOT earned
    # progression or a Boss reward. Runtime claim/profession gates stay real.
    site.level = required_hall
    for actor in [alchemist,gatherer,hauler]:
        actor.v2_realm_progress["cultivation"]["realm"] = 18
        DiscipleRealmProgressV2.sync_live_hp(actor)
        actor.current_action = &"EVALUATE"
        workforce.set_work_preference(state,actor.id,WorkforceSystem.PROF_MINING,4)
    for actor in [gatherer,hauler]:
        actor.work_group_id = &""
        actor.worksite_building_id = &""
    alchemist.profession_xp["alchemy"] = float(required_level*required_level)*WorkforceSystem.P3_7_XP_LEVEL_SCALE
    gatherer.profession_xp["mining"] = 100000.0
    hauler.profession_xp["logistics"] = 100000.0
    workforce.set_work_preference(state,alchemist.id,WorkforceSystem.PROF_ALCHEMY,4)
    workforce.set_work_preference(state,hauler.id,WorkforceSystem.PROF_LOGISTICS,4)
    state.p1_organization_enabled = true
    var organization := OrganizationSystem.new()
    for id in state.disciples:
        organization.clear_combat_role(state,StringName(id))
    organization.assign_combat_role(state,hauler.id,OrganizationSystem.ROLE_LOGISTICS)
    state.sect.workforce_event_count += 1
    var plan := SX01PillPolicy.funded_demand_plan(state,site,alchemist,false)
    if not _check(str(plan.get("recipe_id","")) == str(recipe) and int(plan.get("requirements",{}).get("bat_hoai_tuy_dich",0)) > 0,"actual graded demand names authored regional input"):
        return false
    var selected_before := str(site.production_state.get("recipe_id",""))
    var cash := state.sect.spirit_stones
    state.tick = 30
    state.sect.work_policy = WorkforceSystem.POLICY_PRODUCTION
    state.sect.v2_pve_settlement_receipts["qa-regional-demand"] = {"region_id":"hunt_r18","outcome":"win","reward_claimed":true}
    buildings.process_tick(state)
    if not _check(economy.r10_active_expedition(state).is_empty() and state.sect.spirit_stones == cash,"missing actual reward claim blocks automatic regional supply"):
        return false
    state.sect.v2_pve_reward_claims["qa-regional-demand"] = true
    site.level = required_hall-1
    buildings._r12_supply_selected_alchemy(state,economy)
    if not _check(economy.r10_active_expedition(state).is_empty(),"locked downstream hall cannot authorize regional supply"):
        return false
    site.level = required_hall
    alchemist.profession_xp["alchemy"] = float((required_level-1)*(required_level-1))*WorkforceSystem.P3_7_XP_LEVEL_SCALE
    buildings._r12_supply_selected_alchemy(state,economy)
    if not _check(economy.r10_active_expedition(state).is_empty(),"locked downstream profession cannot authorize regional supply"):
        return false
    alchemist.profession_xp["alchemy"] = float(required_level*required_level)*WorkforceSystem.P3_7_XP_LEVEL_SCALE
    workforce.set_work_preference(state,gatherer.id,WorkforceSystem.PROF_MINING,0)
    buildings._r12_supply_selected_alchemy(state,economy)
    if not _check(economy.r10_active_expedition(state).is_empty(),"disabled gatherer cannot borrow the downstream alchemist"):
        return false
    workforce.set_work_preference(state,gatherer.id,WorkforceSystem.PROF_MINING,4)
    var quality := int(MedicineCatalogueV2.parse_item(StringName(plan["output_resource_id"]))["quality"])
    var downstream_wage := economy.r24_quote_cents(state,alchemist,WorkforceSystem.PROF_ALCHEMY,str(recipe),quality)
    var gather_wage := economy.r24_quote_cents(state,gatherer,WorkforceSystem.PROF_MINING,"bat_hoai_tuy_dich")
    var haul_wage := economy.r24_service_wage_cents(state,hauler,WorkforceSystem.PROF_LOGISTICS,6000)
    var reserved := int((downstream_wage+99)/100)+int((gather_wage+99)/100)+int((haul_wage+99)/100)
    state.sect.spirit_stones = reserved-1
    buildings._r12_supply_selected_alchemy(state,economy)
    if not _check(economy.r10_active_expedition(state).is_empty() and state.sect.spirit_stones == reserved-1,"all source and downstream wages must fit before request"):
        return false
    state.sect.spirit_stones = cash
    # Independent branch fixture: a player's fixed recipe still controls
    # supply even when the automatic medicine target has no deficit.
    var fixed_state := SimulationState.from_dict(state.to_dict().duplicate(true))
    buildings.set_alchemy_recipe(fixed_state,site.id,recipe)
    SX01PillPolicy.configure(fixed_state,"target_hoi_xuan_dan",0)
    buildings._r12_supply_selected_alchemy(fixed_state,economy)
    if not _check(not economy.r10_active_expedition(fixed_state).is_empty(),"explicit fixed regional recipe retains original supply behavior"):
        return false
    var before_reserve := economy.r24_reserved_wages(state)
    var before_available := economy.r24_available_cash(state)
    var source_before := int(economy.r10_source_snapshot(state,"hunt_r18")["stock"])
    buildings.process_tick(state)
    var job := economy.r10_active_expedition(state)
    if not _check(not job.is_empty() and str(job.get("region","")) == "hunt_r18" and str(job.get("resource","")) == "bat_hoai_tuy_dich" and int(job.get("downstream_wage_cents",-1)) == downstream_wage,"30-tick demand consumer starts canonical regional request with actual downstream quote"):
        return false
    if not _check(str(job.get("gather_id","")) == str(gatherer.id) and str(job.get("haul_id","")) == str(hauler.id) and gatherer.active_job_id == StringName(job["job_id"]) and hauler.active_job_id == StringName(job["job_id"]) and alchemist.active_job_id == &"" and buildings.alchemy_jobs(state,site).is_empty(),"only source pair occupied; downstream alchemist remains available"):
        return false
    if not _check(economy.r24_reserved_wages(state) == before_reserve+reserved and economy.r24_available_cash(state) == before_available-reserved and int(economy.r10_source_snapshot(state,"hunt_r18")["stock"]) == source_before-EconomySystem.R10_CARGO and warehouse.quantity(state,&"bat_hoai_tuy_dich") == 0 and state.sect.spirit_stones == cash and str(site.production_state.get("recipe_id","")) == selected_before,"request reserves source stock and all wages without payment/output/selection mutation"):
        return false
    buildings.process_tick(state)
    return _check(economy.r10_active_expedition(state) == job and economy.r24_reserved_wages(state) == before_reserve+reserved,"repeated scheduler review cannot duplicate regional request or reserve")

func _earned_ordinary_market_loop() -> bool:
    var f := _fixture(WorkforceSystem.PROF_FORESTRY)
    var state: SimulationState = f["state"]
    var site: BuildingState = f["site"]
    var worker: DiscipleState = f["worker"]
    var hauler: DiscipleState = f["mentor"]
    if not _check(buildings.ensure_main_hall(state) != null,"existing canonical Hall for source and dispatch"):
        return false
    # Zero-capital/empty-stock starting fixture. No further stock, cash or XP
    # injection: actual ECO01 -> forest production -> dispatch -> NPC receipt.
    state.sect.spirit_stones = 0
    state.sect.warehouse_resources.clear()
    state.sect.warehouse_rules.clear()
    var cash_open := _player_cash(state)
    var origin := Eco01OriginVein.new()
    economy.install_r12_live_consumers(state)
    for actor in state.disciples.values():
        workforce.set_work_preference(state,actor.id,WorkforceSystem.PROF_MINING,0)
    state.tick = 30
    state.sect.work_policy = WorkforceSystem.POLICY_PRODUCTION
    buildings.process_tick(state)
    if not _check(not bool(origin.snapshot(state).get("busy",false)),"zero-capital recovery requires personal mining opt-in"):
        return false
    workforce.set_work_preference(state,hauler.id,WorkforceSystem.PROF_MINING,4)
    state.sect.work_policy = WorkforceSystem.POLICY_BALANCED
    buildings.process_tick(state)
    if not _check(not bool(origin.snapshot(state).get("busy",false)),"balanced policy does not start recovery"):
        return false
    state.sect.work_policy = WorkforceSystem.POLICY_PRODUCTION
    workforce.issue_command(state,hauler.id,WorkforceSystem.COMMAND_HOLD)
    buildings.process_tick(state)
    if not _check(not bool(origin.snapshot(state).get("busy",false)),"explicit command prevents automatic recovery"):
        return false
    workforce.clear_command(state,hauler)
    buildings.process_tick(state)
    var recovery := origin.snapshot(state)
    if not _check(bool(recovery.get("busy",false)) and str(recovery.get("worker_id","")) == str(hauler.id) and _player_cash(state) == cash_open,"30-tick consumer starts genuine zero-capital work without grant"):
        return false
    state.tick = int(recovery["finish_tick"])
    buildings.process_tick(state)
    if not _check(_player_cash(state) == cash_open+Eco01OriginVein.GROSS_STONES,"origin is actual external cash; payroll is internal"):
        return false
    for batch in range(3):
        worker.current_action = &"EVALUATE"
        var order := workforce.perform_work(state,worker,WorkforceSystem.PROF_FORESTRY)
        if not _check(bool(order.get("ok",false)),"earned forestry admission %d"%batch):
            return false
        state.tick = int(order["finish_tick"])
        buildings._process_resource_timers(state,site)
    if not _check(warehouse.quantity(state,&"linh_moc") == 6 and _player_cash(state) == cash_open+1000,"real wood output and internal fractional wages"):
        return false
    state.p1_organization_enabled = true
    var organization := OrganizationSystem.new()
    for id in state.disciples:
        organization.clear_combat_role(state,StringName(id))
    organization.assign_combat_role(state,hauler.id,OrganizationSystem.ROLE_LOGISTICS)
    hauler.current_action = &"EVALUATE"
    hauler.work_preferences["logistics"] = 4
    hauler.work_group_id = &""
    hauler.worksite_building_id = &""
    state.sect.workforce_event_count += 1
    state.sect.work_policy = WorkforceSystem.POLICY_PRODUCTION
    economy.install_r12_live_consumers(state)
    if not _check(not bool(economy.auto_surplus_dispatch(state).get("ok",false)),"unconfigured ordinary stock protected"):
        return false
    warehouse.set_rule(state,&"linh_moc",1,true)
    if not _check(not bool(economy.auto_surplus_dispatch(state).get("ok",false)),"locked ordinary stock protected"):
        return false
    warehouse.set_rule(state,&"linh_moc",1,false)
    var escrow_before := economy.r24_market_escrow_remaining(state)
    var quota_before := economy.market_remaining(state)
    state.tick = ceili(float(state.tick)/30.0)*30
    buildings.process_tick(state)
    var job := economy.r7_active_dispatch(state)
    if not _check(not job.is_empty(),"30-tick consumer dispatches ordinary earned surplus"):
        return false
    var hauler_id := hauler.id
    if not _check(warehouse.quantity(state,&"linh_moc") == 1 and economy.r24_market_escrow_remaining(state) == escrow_before and economy.market_remaining(state) == quota_before-int(job["quantity"]) and not bool(economy.auto_surplus_dispatch(state).get("ok",false)),"ordinary cargo/quota reserved without consuming monster escrow"):
        return false
    var save := SaveService.new()
    if not _check(save.save_to_path(state,"user://r24_economy_earned_dispatch.json") == OK,"earned dispatch saved"):
        return false
    state = save.load_from_path("user://r24_economy_earned_dispatch.json")
    if not _check(state != null,"earned dispatch loaded"):
        return false
    hauler = state.disciples[hauler_id]
    var before_xp := workforce.profession_xp(hauler,WorkforceSystem.PROF_LOGISTICS)
    state.tick = int(job["finish_tick"])
    economy.process_funded_dispatch(state)
    var receipt: Dictionary = state.sect.economy_a_receipts.get("market:"+str(job["job_id"]),{})
    if not _check(not receipt.is_empty() and not bool(receipt.get("r24_funded_buyer",true)) and _player_cash(state) == cash_open+1000+int(job["earned"]) and warehouse.quantity(state,&"linh_moc") == 1 and economy.r24_market_escrow_remaining(state) == escrow_before and is_equal_approx(workforce.profession_xp(hauler,WorkforceSystem.PROF_LOGISTICS),before_xp+float(job["profession_xp_gain"])),"earned ordinary sale source/ownership/frozen XP conserved"):
        return false
    var total_cash := _player_cash(state)
    var sale_replay := economy.start_funded_dispatch(state,hauler.id,&"linh_moc",int(job["quantity"]),str(job["job_id"]).trim_prefix(EconomySystem.R7_DISPATCH_PREFIX))
    economy.process_funded_dispatch(state)
    var report := economy.daily_market_cashflow(state)
    return _check(bool(sale_replay.get("already_settled",false)) and _player_cash(state) == total_cash and warehouse.quantity(state,&"linh_moc") == 1 and economy.r7_active_dispatch(state).is_empty() and int(report.get("recorded_external_gross",0)) == 1000+int(job["earned"]) and economy.validate_v1(state).is_empty(),"exact-once sale and canonical cashflow ledger")

func _player_cash(state: SimulationState) -> int:
    var total := state.sect.spirit_stones
    for actor in state.disciples.values():
        total += (actor as DiscipleState).spirit_stones
    return total
