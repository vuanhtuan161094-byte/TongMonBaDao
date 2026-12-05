extends SceneTree

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    var basic := WorkforceSystem.r24_craft_workload_quote(960,19200,"basic")
    var specialized := WorkforceSystem.r24_craft_workload_quote(960,19200,"specialized")
    var chase := WorkforceSystem.r24_craft_workload_quote(960,19200,"chase")
    var bracers := WorkforceSystem.r24_craft_workload_quote(306,6120,"basic")
    if basic != {"seconds":960,"wage_cents":19200,"base_xp":16.0} or specialized != {"seconds":1440,"wage_cents":28800,"base_xp":24.0} or chase != {"seconds":1920,"wage_cents":38400,"base_xp":32.0}:
        push_error("R24 workload mode time/wage/XP mismatch")
        quit(1)
        return
    if not is_equal_approx(float(bracers["base_xp"]),5.1) or not is_equal_approx(float(bracers["base_xp"])/float(bracers["seconds"]),float(basic["base_xp"])/float(basic["seconds"])):
        push_error("R24 cheap recipe has a different nominal training rate")
        quit(1)
        return
    if not WorkforceSystem.r24_craft_workload_quote(960,19200,"unknown").is_empty() or not is_zero_approx(WorkforceSystem.r24_workload_base_xp(-1.0)) or not is_equal_approx(WorkforceSystem.r24_workload_base_xp(600.0),WorkforceSystem.BASE_WORK_XP):
        push_error("R24 invalid workload or baseline mismatch")
        quit(1)
        return
    # This is a quote test, no production state, free materials or XP grants.
    # Existing enhancement lifecycle tests exercise real paid job settlement.
    if not _cash_reserve_edges():
        push_error("R24 earned wage obligation / admission edge mismatch")
        quit(1)
        return
    if not _local_dispatch():
        push_error("R24 local logistics funded delivery/replay mismatch")
        quit(1)
        return
    if not _capital_and_market_edges():
        push_error("R5 capital payment / market rollover mismatch")
        quit(1)
        return
    if not _wage_bands():
        push_error("R5 prospective funded wage band mismatch")
        quit(1)
        return
    if not _delivery_accounting():
        push_error("R6 delivered output and fee accounting mismatch")
        quit(1)
        return
    if not _funded_dispatch():
        push_error("R7 funded dispatch escrow/cargo/replay mismatch")
        quit(1)
        return
    if not _finite_source_regrowth():
        push_error("R8 finite source capacity/regrowth mismatch")
        quit(1)
        return
    if not _forestry_mentor_lifecycle():
        push_error("R24 funded forestry mentor lifecycle mismatch")
        quit(1)
        return
    if not _r9_field_lifecycle():
        push_error("R9 phased field seed and harvest mismatch")
        quit(1)
        return
    if not _r10_regional_gate():
        push_error("R10 regional authority/node mismatch")
        quit(1)
        return
    if not _r11_capital_budget():
        push_error("R11 cumulative capital admission mismatch")
        quit(1)
        return
    if not _r12_consumer_activation():
        push_error("R12 live consumer and source route mismatch")
        quit(1)
        return
    print("R24 ECONOMY WORKLOAD QUOTE PASS")
    quit(0)

func _cash_reserve_edges() -> bool:
    # Isolated accounting fixture, never a player grant.
    var state := P37Factory.create_state(3031206)
    var economy := EconomySystem.new()
    if not bool(economy.enable_v1(state).get("ok",false)):
        return false
    state.sect.spirit_stones = 100
    state.sect.economy_a_policy["sect_pay_reserve"] = 10
    state.sect.economy_a_policy["r24_funded_jobs"] = false
    var worker: DiscipleState = state.disciples.values()[0]
    state.sect.economy_a_receipts["wage:qa-debt"] = {"kind":"wage","job_id":"qa-debt","worker_id":str(worker.id),"paid":0,"due":30,"tick":state.tick}
    if economy.r24_available_cash(state) != 60 or economy.r24_can_admit(state,-1,61) or not economy.r24_can_admit(state,-1,60) or economy.r24_can_admit(state,-2,0):
        return false
    var before_wallet := worker.spirit_stones
    var paid := economy.pay_work_wage_arrears(state,"qa-pay")
    if not bool(paid.get("ok",false)) or worker.spirit_stones != before_wallet+30 or state.sect.spirit_stones != 70 or int(economy.unpaid_work_wages(state)["total"]) != 0:
        return false
    var replay := economy.pay_work_wage_arrears(state,"qa-pay")
    return bool(replay.get("already_settled",false)) and state.sect.spirit_stones == 70 and worker.spirit_stones == before_wallet+30

func _local_dispatch() -> bool:
    # Isolated real Warehouse debit and personal-wallet transfer fixture.
    var state := P37Factory.create_state(3031216)
    var economy := EconomySystem.new()
    if not bool(economy.enable_v1(state).get("ok",false)) or not bool(economy.configure_v1(state,"r24_funded_jobs",true).get("ok",false)):
        return false
    state.p1_organization_enabled = true
    state.sect.needs_enabled = true
    state.sect.needs_priority = NeedsSystem.PRIORITY_BALANCED
    var org := OrganizationSystem.new()
    for id in state.disciples:
        org.clear_combat_role(state,StringName(id))
    var worker: DiscipleState = state.disciples.values()[0]
    worker.region_id = &"sect"
    worker.hp = worker.max_hp
    worker.injury_level = 0
    worker.current_action = &"EVALUATE"
    if not org.assign_combat_role(state,worker.id,OrganizationSystem.ROLE_LOGISTICS):
        return false
    state.sect.medicine_stock = NeedsSystem.MEDICINE_CAP
    state.sect.supply_stock = NeedsSystem.SUPPLY_CAP-2
    var warehouse := WarehouseSystem.new()
    if not warehouse.add(state,&"linh_coc",2):
        return false
    state.tick = 30
    state.sect.economy_a_policy["sect_pay_reserve"] = 0
    state.sect.spirit_stones = 100
    var before_stock := warehouse.quantity(state,&"linh_coc")
    var before_xp := WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_LOGISTICS)
    var before_wallet := worker.spirit_stones
    var needs := NeedsSystem.new()
    needs.process_logistics_tick(state)
    var id := "wage:r24-logistics:30:"+str(worker.id)
    if warehouse.quantity(state,&"linh_coc") != before_stock-2 or state.sect.supply_stock != NeedsSystem.SUPPLY_CAP or not state.sect.economy_a_receipts.has(id) or WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_LOGISTICS) <= before_xp or not R24EarnedGear.worker_busy(state,worker.id):
        return false
    var recorded: Dictionary = economy.daily_market_cashflow(state).get("recorded_deliveries",{}).get("logistics",{})
    if int(recorded.get("batches",0)) != 1 or int(recorded.get("inputs",{}).get("linh_coc",0)) != 2 or int(recorded.get("outputs",{}).get("needs_supply",0)) != 2:
        return false
    var cash := state.sect.spirit_stones
    var xp := WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_LOGISTICS)
    if cash+worker.spirit_stones != 100+before_wallet:
        return false
    needs.process_logistics_tick(state)
    if state.sect.spirit_stones != cash or WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_LOGISTICS) != xp or warehouse.quantity(state,&"linh_coc") != before_stock-2:
        return false
    state.tick = 60
    state.sect.supply_stock = NeedsSystem.SUPPLY_CAP-2
    state.sect.spirit_stones = 0
    needs.process_logistics_tick(state)
    return state.sect.supply_stock == NeedsSystem.SUPPLY_CAP-2 and warehouse.quantity(state,&"linh_coc") == before_stock-2 and WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_LOGISTICS) == xp

func _wage_bands() -> bool:
    # Check all authored recipe/source ceilings with no character EXP changes.
    var caps: Array = EconomySystem.R24_SOURCE_WAGE_CENTS.values()+EconomySystem.R24_RECIPE_WAGE_CENTS.values()
    for raw in caps:
        var cap := int(raw)
        var prior := -1
        for level in [0,25,100,250,500]:
            var wage := EconomySystem.r24_bounded_wage_cents(cap,int(level))
            if wage < prior or wage > cap:
                return false
            prior = wage
        if prior != cap:
            return false
    return EconomySystem.r24_bounded_wage_cents(100,0) == 80 and EconomySystem.r24_bounded_wage_cents(100,25) == 85 and EconomySystem.r24_bounded_wage_cents(100,100) == 90 and EconomySystem.r24_bounded_wage_cents(100,250) == 95 and EconomySystem.r24_bounded_wage_cents(-1,0) == -1

func _capital_and_market_edges() -> bool:
    var state := P37Factory.create_state(3031217)
    var economy := EconomySystem.new()
    if not bool(economy.enable_v1(state).get("ok",false)):
        return false
    state.sect.economy_a_policy["market_daily_units"] = 20
    state.sect.economy_a_market_day = 0
    state.sect.economy_a_market_stock_day = 0
    state.sect.economy_a_market_units_sold = 100
    state.sect.economy_a_market_units_bought = 100
    state.tick = EconomySystem.V2_DAY_TICKS
    var expected := maxi(20,mini(4000,state.disciples.size()*8)) if state.disciples.size() >= 30 else 20
    if economy.market_remaining(state) != expected or economy.market_buy_remaining(state) != expected:
        return false
    var buildings := BuildingSystem.new()
    var mine := buildings.primary_building(state,BuildingSystem.TYPE_MINE)
    if mine == null:
        return false
    var cost := buildings.sx_v55_upgrade_cost(state,mine)
    if cost.is_empty():
        return false
    var warehouse := WarehouseSystem.new()
    for raw_id in cost.keys():
        if str(raw_id) != "spirit_stones" and not warehouse.add(state,StringName(raw_id),int(cost[raw_id])):
            return false
    var price := int(cost["spirit_stones"])
    state.sect.economy_a_policy["r24_funded_jobs"] = true
    state.sect.economy_a_policy["sect_pay_reserve"] = 10
    state.sect.spirit_stones = price+9
    if bool(buildings.can_start_upgrade(state,mine.id).get("ok",false)):
        return false
    state.sect.spirit_stones = price+10
    var result := buildings.start_upgrade(state,mine.id)
    if not bool(result.get("ok",false)) or state.sect.spirit_stones != 10:
        return false
    var report := economy.daily_market_cashflow(state)
    if int(report.get("capital_costs",-1)) != price or int(report.get("recorded_external_outflow",-1)) != price or int(report.get("net_recorded",0)) != -price:
        return false
    var position := economy.r24_capital_position(state)
    if int(position.get("spendable_cash",-1)) != 0:
        return false
    if bool(buildings.start_upgrade(state,mine.id).get("ok",false)):
        return false
    return int(economy.daily_market_cashflow(state).get("capital_costs",-1)) == price

func _delivery_accounting() -> bool:
    var state := P37Factory.create_state(3031218)
    var economy := EconomySystem.new()
    if not bool(economy.enable_v1(state).get("ok",false)):
        return false
    state.sect.spirit_stones = 100
    state.sect.economy_a_policy["sect_pay_reserve"] = 0
    var worker: DiscipleState = state.disciples.values()[0]
    var before := worker.spirit_stones
    var first := economy.settle_work_wage(state,worker,"qa-delivery",250,{"profession":"mining","outputs":{"thanh_thiet":2},"elapsed_ticks":10})
    var replay := economy.settle_work_wage(state,worker,"qa-delivery",250,{"profession":"mining","outputs":{"thanh_thiet":99}})
    if not bool(first.get("ok",false)) or not bool(replay.get("already_settled",false)) or worker.spirit_stones != before+2 or state.sect.spirit_stones != 98:
        return false
    # This is an isolated accounting fixture representing an already paid fee;
    # actual Forge orders invoke the same recorder after the real debit.
    state.sect.spirit_stones -= 7
    economy.record_capital_payment(state,"qa-fee","qa-site","production_fee",{"spirit_stones":7,"linh_moc":1})
    economy.record_capital_payment(state,"qa-fee","qa-site","production_fee",{"spirit_stones":7})
    var report := economy.daily_market_cashflow(state)
    var mining: Dictionary = report.get("recorded_deliveries",{}).get("mining",{})
    return int(mining.get("batches",0)) == 1 and int(mining.get("outputs",{}).get("thanh_thiet",0)) == 2 and int(mining.get("due_wage_lt",0)) == 2 and int(report.get("production_fees",0)) == 7 and int(report.get("net_recorded",0)) == -9

func _funded_dispatch() -> bool:
    # Real NPC purchase funds buyer escrow; the only QA grant is starting
    # stock/cash. No reward from admission, cancellation or duplicate replay.
    var state := P37Factory.create_state(3031219)
    var economy := EconomySystem.new()
    var buildings := BuildingSystem.new()
    if not bool(economy.enable_v1(state).get("ok",false)) or buildings.ensure_main_hall(state) == null:
        return false
    state.sect.economy_a_policy["r24_funded_jobs"] = true
    state.sect.economy_a_policy["sect_pay_reserve"] = 0
    state.sect.economy_a_policy["market_daily_units"] = 20
    state.sect.spirit_stones = 1000
    state.p1_organization_enabled = true
    var worker: DiscipleState = state.disciples.values()[0]
    worker.current_action = &"EVALUATE"
    worker.region_id = &"sect"
    if not OrganizationSystem.new().assign_combat_role(state,worker.id,OrganizationSystem.ROLE_LOGISTICS):
        return false
    var resource := &"tmb.monster.material.r03.bone"
    var warehouse := WarehouseSystem.new()
    if not warehouse.add(state,resource,3):
        return false
    if bool(economy.start_funded_dispatch(state,worker.id,resource,1,"empty").get("ok",false)):
        return false
    if not bool(economy.buy_from_npc_v1(state,&"tam_mach_ban",1,"qa-fund").get("ok",false)):
        return false
    var before_cash := state.sect.spirit_stones
    var before_escrow := economy.r24_market_escrow_remaining(state)
    var before_quota := economy.market_remaining(state)
    var before_stock := warehouse.quantity(state,resource)
    var job := economy.start_funded_dispatch(state,worker.id,resource,1,"qa-cancel")
    if not bool(job.get("ok",false)) or state.sect.spirit_stones != before_cash or warehouse.quantity(state,resource) != before_stock-1 or economy.r24_market_escrow_remaining(state) != before_escrow-17 or economy.market_remaining(state) != before_quota-1:
        return false
    if not bool(economy.cancel_funded_dispatch(state,"r7-dispatch:qa-cancel").get("ok",false)) or warehouse.quantity(state,resource) != before_stock or economy.r24_market_escrow_remaining(state) != before_escrow:
        return false
    var start := economy.start_funded_dispatch(state,worker.id,resource,1,"qa-deliver")
    if not bool(start.get("ok",false)) or not R24EarnedGear.worker_busy(state,worker.id) or not start["job"].has("profession_xp_gain"):
        return false
    var xp_before := WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_LOGISTICS)
    var frozen_xp := float(start["job"]["profession_xp_gain"])
    if bool(economy.sell_to_npc_v1(state,resource,1,"r7-dispatch:qa-deliver").get("ok",false)):
        return false
    economy.process_funded_dispatch(state)
    if state.sect.spirit_stones != before_cash or warehouse.quantity(state,resource) != before_stock-1:
        return false
    state.tick += 1
    var wallet := worker.spirit_stones
    economy.process_funded_dispatch(state)
    var paid := worker.spirit_stones-wallet
    if not is_equal_approx(WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_LOGISTICS),xp_before+frozen_xp):
        return false
    if state.sect.spirit_stones != before_cash+17-paid or warehouse.quantity(state,resource) != before_stock-1 or not economy.r7_active_dispatch(state).is_empty() or economy.r24_market_escrow_remaining(state) != before_escrow-17:
        return false
    var after := state.sect.spirit_stones
    economy.process_funded_dispatch(state)
    var replay := economy.start_funded_dispatch(state,worker.id,resource,1,"qa-deliver")
    if not bool(replay.get("already_settled",false)) or state.sect.spirit_stones != after or warehouse.quantity(state,resource) != before_stock-1:
        return false
    # Restore a stale copy of an actually delivered order. Cancellation must
    # not return already sold stock; scheduler replay must not pay again.
    var hall := buildings.primary_building(state,BuildingSystem.TYPE_MAIN_HALL)
    economy._r7_write_dispatch(hall,start["job"])
    var rejected := economy.cancel_funded_dispatch(state,"r7-dispatch:qa-deliver")
    if bool(rejected.get("ok",false)) or str(rejected.get("reason","")) != "dispatch_already_delivered" or warehouse.quantity(state,resource) != before_stock-1:
        return false
    var sale_key := "market:r7-dispatch:qa-deliver"
    var saved_receipt: Dictionary = state.sect.economy_a_receipts[sale_key]
    # Deliberately inconsistent test state: real wage receipt, missing
    # terminal sale. Neither scheduler nor cancel may move stock/cash.
    state.sect.economy_a_receipts.erase(sale_key)
    economy.process_funded_dispatch(state)
    if economy.r7_active_dispatch(state).is_empty() or bool(economy.cancel_funded_dispatch(state,"r7-dispatch:qa-deliver").get("ok",false)) or warehouse.quantity(state,resource) != before_stock-1 or state.sect.spirit_stones != after:
        return false
    state.sect.economy_a_receipts[sale_key] = saved_receipt
    economy.process_funded_dispatch(state)
    if not economy.r7_active_dispatch(state).is_empty() or state.sect.spirit_stones != after or warehouse.quantity(state,resource) != before_stock-1 or not is_equal_approx(WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_LOGISTICS),xp_before+frozen_xp):
        return false
    if not economy.install_r12_live_consumers(state):
        return false
    state.sect.work_policy = WorkforceSystem.POLICY_PRODUCTION
    worker.work_preferences["logistics"] = 4
    worker.current_action = &"EVALUATE"
    if bool(economy.auto_surplus_dispatch(state).get("ok",false)):
        return false
    var reserve := warehouse.quantity(state,resource)-1
    if reserve <= 0 or not warehouse.set_rule(state,resource,reserve,true) or bool(economy.auto_surplus_dispatch(state).get("ok",false)):
        return false
    if not warehouse.set_rule(state,resource,reserve,false):
        return false
    # Retain actual buyer funding; no synthetic escrow.
    if economy.r24_market_escrow_remaining(state) < economy.market_sell_price(resource):
        return false
    var automatic := economy.auto_surplus_dispatch(state)
    if not bool(automatic.get("ok",false)) or warehouse.quantity(state,resource) != reserve or not is_equal_approx(WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_LOGISTICS),xp_before+frozen_xp):
        return false
    if bool(economy.auto_surplus_dispatch(state).get("ok",false)):
        return false
    state.tick = int(automatic["job"]["finish_tick"])
    economy.process_funded_dispatch(state)
    return economy.r7_active_dispatch(state).is_empty() and warehouse.quantity(state,resource) == reserve and state.sect.economy_a_receipts.has("market:"+str(automatic["job"]["job_id"])) and not bool(economy.auto_surplus_dispatch(state).get("ok",false))

func _finite_source_regrowth() -> bool:
    var state := P37Factory.create_state(3031220)
    var buildings := BuildingSystem.new()
    var mine := buildings.primary_building(state,BuildingSystem.TYPE_MINE)
    var forest := buildings.primary_building(state,BuildingSystem.TYPE_LINH_FOREST)
    if mine == null or forest == null:
        return false
    for resource in BuildingSystem.R8_FINITE_SOURCES:
        var site := forest if resource == "linh_moc" else mine
        var spec: Dictionary = BuildingSystem.R8_FINITE_SOURCES[resource]
        var initial := buildings.r8_source_node_snapshot(site,resource,100)
        if int(initial.get("stock",0)) != int(spec["capacity"]):
            return false
        var data := site.production_state.duplicate(true)
        var nodes: Dictionary = data.get("r8_source_nodes",{}).duplicate(true)
        nodes[resource] = {"stock":0,"last_regrow_tick":100}
        data["r8_source_nodes"] = nodes
        site.production_state = data
        var prior := site.production_state.duplicate(true)
        if int(buildings.r8_source_node_snapshot(site,resource,107)["stock"]) != 0 or int(buildings.r8_source_node_snapshot(site,resource,108)["stock"]) != int(spec["regrow"]):
            return false
        if int(buildings.r8_source_node_snapshot(site,resource,10000)["stock"]) != int(spec["capacity"]) or site.production_state != prior:
            return false
    return buildings.r8_source_node_snapshot(forest,"thanh_thiet",108).is_empty()

func _r9_field_lifecycle() -> bool:
    var state := P37Factory.create_state(3031221)
    var economy := EconomySystem.new()
    var buildings := BuildingSystem.new()
    var workforce := WorkforceSystem.new()
    if not bool(economy.enable_v1(state).get("ok",false)):
        return false
    state.sect.economy_a_policy["r24_funded_jobs"] = true
    state.sect.economy_a_policy["sect_pay_reserve"] = 0
    state.sect.spirit_stones = 1000
    state.sect.disciple_v2_birth_enabled = true
    state.sect.v2_training_enabled = true
    state.sect.v2_training_rules = DiscipleTrainingContentV2.canonical_rules()
    state.sect.disciple_capacity = state.disciples.size()+1
    var candidate := DiscipleGeneratorOpenPoints.new().generate_candidate(state,DiscipleGeneratorV2.SOURCE_ORDINARY,303812)
    if candidate == null:
        return false
    state.recruitment_candidates[candidate.id] = candidate
    if not bool(RecruitmentSystem.new().accept_candidate(state,candidate.id).get("ok",false)):
        return false
    var actor: DiscipleState = state.disciples[candidate.id]
    var field := buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    if field == null:
        push_error("R9 fixture: missing Field")
        return false
    # FIXED policy requires Lv10. Verify the real gate, then use a Lv10
    # isolated facility fixture instead of changing the gameplay unlock.
    if field.level < 10 and buildings.set_spirit_field_policy(state,field.id,BuildingSystem.FIELD_POLICY_FIXED,&"linh_coc"):
        push_error("R9 fixture: early fixed policy bypass")
        return false
    field.level = maxi(10,field.level)
    if not workforce.assign_group(state,actor.id,&"herbalism_crew") or not workforce.assign_worksite(state,actor.id,field.id) or not buildings.set_r9_field_lifecycle(state,field.id,true) or not buildings.set_spirit_field_policy(state,field.id,BuildingSystem.FIELD_POLICY_FIXED,&"linh_coc"):
        push_error("R9 fixture: qualified Field admission failed")
        return false
    var warehouse := WarehouseSystem.new()
    var before := warehouse.quantity(state,&"linh_coc")
    var planted := buildings.perform_spirit_field_step(state,actor,1.0)
    if not bool(planted.get("ok",false)) or not buildings.disciple_has_active_spirit_plot(state,actor.id):
        push_error("R9 plant admission: "+str(planted))
        return false
    state.tick += 1
    buildings._process_spirit_field_plots(state,field)
    if buildings.disciple_has_active_spirit_plot(state,actor.id) or warehouse.quantity(state,&"linh_coc") != before:
        return false
    state.tick += 8
    buildings._process_spirit_field_plots(state,field)
    if warehouse.quantity(state,&"linh_coc") != before:
        return false
    var harvest := buildings.perform_spirit_field_step(state,actor,1.0)
    if not bool(harvest.get("ok",false)) or str(harvest.get("work_kind","")) != "r9_harvest":
        push_error("R9 harvest admission: "+str(harvest))
        return false
    state.tick += 1
    buildings._process_spirit_field_plots(state,field)
    var after := warehouse.quantity(state,&"linh_coc")
    if after <= before or int(field.production_state.get("r9_seeds",{}).get("linh_coc",0)) != 1:
        return false
    var nursery := buildings.start_r9_seed_propagation(state,field.id,actor.id,&"linh_coc")
    if not bool(nursery.get("ok",false)) or warehouse.quantity(state,&"linh_coc") != after-1:
        return false
    state.tick += 2
    buildings._process_spirit_field_plots(state,field)
    if int(field.production_state.get("r9_seeds",{}).get("linh_coc",0)) != 2:
        return false
    var cash := state.sect.spirit_stones
    var second := buildings.perform_spirit_field_step(state,actor,1.0)
    return bool(second.get("ok",false)) and state.sect.spirit_stones == cash and int(field.production_state.get("r9_seeds",{}).get("linh_coc",0)) == 1

func _r10_regional_gate() -> bool:
    var state := P37Factory.create_state(3031222)
    var economy := EconomySystem.new()
    var hall := BuildingSystem.new().ensure_main_hall(state)
    if hall == null or not bool(economy.enable_v1(state).get("ok",false)):
        return false
    state.sect.economy_a_policy["r24_funded_jobs"] = true
    var ids: Array = state.disciples.keys()
    if economy.r10_verified_region(state,"hunt_r18") or bool(economy.start_regional_expedition(state,"hunt_r18",StringName(ids[0]),StringName(ids[1]),"closed").get("ok",false)):
        return false
    # Isolated predicate fixture, not a gameplay reward.
    state.sect.v2_pve_settlement_receipts["qa-win"] = {"region_id":"hunt_r18","outcome":"win","reward_claimed":true}
    if economy.r10_verified_region(state,"hunt_r18"):
        return false
    state.sect.v2_pve_reward_claims["qa-win"] = true
    if not economy.r10_verified_region(state,"hunt_r18") or economy.r10_verified_region(state,"hunt_r26"):
        return false
    var data := hall.production_state.duplicate(true)
    data["r10_source_nodes"] = {"hunt_r18":{"stock":0,"last_tick":0},"hunt_r26":{"stock":0,"last_tick":0}}
    hall.production_state = data
    state.tick = 24
    if int(economy.r10_source_snapshot(state,"hunt_r18")["stock"]) != 2 or int(economy.r10_source_snapshot(state,"hunt_r26")["stock"]) != 0:
        return false
    state.tick = 36
    if int(economy.r10_source_snapshot(state,"hunt_r26")["stock"]) != 2 or not economy.r10_source_snapshot(state,"hunt_r17").is_empty():
        return false
    # Isolated encumbrance fixture: both contracts reserve independently,
    # and excluding one payee never releases the other payee's wage.
    var baseline := economy.r24_reserved_wages(state)
    var expedition_id := EconomySystem.R10_PREFIX+"qa-reserve"
    data = hall.production_state.duplicate(true)
    data[EconomySystem.R10_KEY] = {"job_id":expedition_id,"gather_wage":101,"haul_wage":299}
    hall.production_state = data
    return economy.r24_reserved_wages(state) == baseline+5 and economy.r24_reserved_wages(state,expedition_id+":gather") == baseline+3 and economy.r24_reserved_wages(state,expedition_id+":haul") == baseline+2

func _r11_capital_budget() -> bool:
    var state := P37Factory.create_state(3031223)
    var economy := EconomySystem.new()
    var buildings := BuildingSystem.new()
    if not bool(economy.enable_v1(state).get("ok",false)) or buildings.ensure_main_hall(state) == null:
        return false
    state.sect.economy_a_policy["r24_funded_jobs"] = true
    state.sect.economy_a_policy["sect_pay_reserve"] = 100
    state.sect.spirit_stones = 1100
    if not bool(economy.set_r11_capital_mode(state,"balanced").get("ok",false)):
        return false
    if not economy.r11_can_invest(state,500) or economy.r11_can_invest(state,501):
        return false
    var mine := buildings.primary_building(state,BuildingSystem.TYPE_MINE)
    if mine == null:
        return false
    # Isolated capital receipt fixture: one actual cash debit. The
    # admission predicate must subtract today's paid cost, not refresh it.
    state.sect.spirit_stones -= 300
    economy.record_capital_payment(state,"qa-invest",str(mine.id),"building_upgrade",{"spirit_stones":300})
    var budget := economy.r11_capital_budget(state)
    if int(budget["remaining"]) != 200 or int(budget["spent_today"]) != 300 or economy.r11_can_invest(state,201):
        return false
    if not bool(economy.set_r11_capital_mode(state,"conserve").get("ok",false)) or economy.r11_can_invest(state,1):
        return false
    if not bool(economy.set_r11_capital_mode(state,"growth").get("ok",false)) or not economy.r11_can_invest(state,450) or economy.r11_can_invest(state,451):
        return false
    state.tick += EconomySystem.V2_DAY_TICKS
    return int(economy.r11_capital_budget(state)["remaining"]) == 525

func _r12_consumer_activation() -> bool:
    var state := P37Factory.create_state(3031224)
    var economy := EconomySystem.new()
    var buildings := BuildingSystem.new()
    if not bool(economy.enable_v1(state).get("ok",false)) or buildings.ensure_main_hall(state) == null:
        return false
    state.sect.economy_a_policy["r24_funded_jobs"] = true
    var field := buildings.primary_building(state,BuildingSystem.TYPE_SPIRIT_FIELD)
    if field == null or economy.r12_field_default(state,field.production_state):
        return false
    var cash := state.sect.spirit_stones
    var stock := state.sect.warehouse_resources.duplicate(true)
    if not economy.install_r12_live_consumers(state) or not economy.r12_field_default(state,field.production_state) or str(economy.r11_capital_budget(state)["mode"]) != "balanced":
        return false
    if not buildings.set_r9_field_lifecycle(state,field.id,false) or not economy.install_r12_live_consumers(state) or economy.r12_field_default(state,field.production_state):
        return false
    for region in EconomySystem.R10_SOURCES:
        var id := StringName(EconomySystem.R10_SOURCES[region]["resource"])
        var routes := MedicineResourceSourceV1.routes_for_ingredient(id)
        var regional: Array = routes.get("regional_expeditions",[])
        var requirements := {}
        requirements[str(id)] = 2
        if regional.size() != 1 or str(regional[0]["region_id"]) != region or not bool(MedicineResourceSourceV1.routes_for_requirements(requirements).get("ok",false)):
            return false
    return state.sect.spirit_stones == cash and state.sect.warehouse_resources == stock

# Genuine V2 recruits, canonical two-worker site, real resource output and
# frozen learner/mentor wages. Elevated teacher XP is isolated QA setup.
func _forestry_mentor_lifecycle() -> bool:
    var state := P37Factory.create_state(3031225)
    var buildings := BuildingSystem.new()
    var economy := EconomySystem.new()
    var workforce := WorkforceSystem.new()
    var warehouse := WarehouseSystem.new()
    if not bool(economy.enable_v1(state).get("ok",false)):
        return false
    state.sect.economy_a_policy["r24_funded_jobs"] = true
    state.sect.economy_a_policy["sect_pay_reserve"] = 0
    state.sect.spirit_stones = 1000
    state.sect.disciple_v2_birth_enabled = true
    state.sect.v2_training_enabled = true
    state.sect.v2_training_rules = DiscipleTrainingContentV2.canonical_rules()
    state.sect.disciple_capacity = state.disciples.size()+2
    var recruits: Array[DiscipleState] = []
    for seed in [303811,303812]:
        var candidate := DiscipleGeneratorOpenPoints.new().generate_candidate(state,DiscipleGeneratorV2.SOURCE_ORDINARY,seed)
        if candidate == null:
            return false
        state.recruitment_candidates[candidate.id] = candidate
        if not bool(RecruitmentSystem.new().accept_candidate(state,candidate.id).get("ok",false)):
            return false
        recruits.append(state.disciples[candidate.id])
    var forest := buildings.primary_building(state,BuildingSystem.TYPE_LINH_FOREST)
    if forest == null:
        return false
    for other in state.disciples.values():
        if other.work_group_id == forest.worker_group_id:
            other.work_group_id = &""
            other.worksite_building_id = &""
    for actor in recruits:
        actor.work_group_id = forest.worker_group_id
        actor.worksite_building_id = forest.id
        actor.current_action = &"EVALUATE"
    state.sect.workforce_event_count += 1
    var learner := recruits[0]
    var mentor := recruits[1]
    mentor.profession_xp["forestry"] = 100000.0
    var resource := buildings.forest_selected_material(forest)
    var learner_id := learner.id
    var mentor_id := mentor.id
    var forest_id := forest.id
    var initial_cash := state.sect.spirit_stones
    var initial_wallets := learner.spirit_stones+mentor.spirit_stones
    # The first sub-LT wages are carried, then the second batch pays whole LT.
    # Assert each worker's entitlement in cents, never require rounding upward.
    for batch in range(2):
        var before := warehouse.quantity(state,resource)
        var cash := state.sect.spirit_stones
        var learner_wallet := learner.spirit_stones
        var mentor_wallet := mentor.spirit_stones
        var learner_carry := int(learner.metrics.get("r24_wage_fraction_cents",0))
        var mentor_carry := int(mentor.metrics.get("r24_wage_fraction_cents",0))
        var xp := workforce.profession_xp(learner,WorkforceSystem.PROF_FORESTRY)
        var started := buildings.start_mentored_production(state,forest.id,learner.id,mentor.id)
        if not bool(started.get("ok",false)):
            push_error("Forestry mentor admission: "+str(started))
            return false
        var job: Dictionary = buildings.resource_timer_jobs(forest)[0].duplicate(true)
        var learner_quote := int(job.get("r24_wage_cents",-1))
        var mentor_quote := int(job.get("r24_mentor_wage_cents",-1))
        if learner_quote <= 0 or mentor_quote <= 0 or not R24EarnedGear.worker_busy(state,mentor.id) or bool(buildings.start_mentored_production(state,forest.id,learner.id,mentor.id).get("ok",false)) or warehouse.quantity(state,resource) != before or state.sect.spirit_stones != cash:
            return false
        var job_id := str(job["job_id"])
        if batch == 1:
            # Save with the first batch's carried cents and a real pending job.
            # Use the production codec, including float64 XP and frozen terms.
            var path := "user://qa_forestry_mentor_%d.json" % OS.get_process_id()
            var save := SaveService.new()
            var saved := save.save_to_path(state,path)
            var loaded: SimulationState = SaveService.new().load_from_path(path) if saved == OK else null
            for suffix in ["", ".tmp", ".bak"]:
                if FileAccess.file_exists(path+suffix):
                    DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
            if loaded == null:
                push_error("Forestry pending mentor save/reload failed")
                return false
            state = loaded
            learner = state.disciples.get(learner_id)
            mentor = state.disciples.get(mentor_id)
            forest = state.buildings.get(forest_id)
            if learner == null or mentor == null or forest == null or not R24EarnedGear.persisted_values_match(buildings.resource_timer_jobs(forest)[0],job) or int(learner.metrics.get("r24_wage_fraction_cents",0)) != learner_carry or int(mentor.metrics.get("r24_wage_fraction_cents",0)) != mentor_carry:
                return false
        state.tick = int(job["finish_tick"])
        buildings._process_resource_timers(state,forest)
        if warehouse.quantity(state,resource) != before+int(job["output_quantity"]) or not is_equal_approx(workforce.profession_xp(learner,WorkforceSystem.PROF_FORESTRY)-xp,float(job["profession_xp_gain"])) or not state.sect.economy_a_receipts.has("wage:"+job_id) or not state.sect.economy_a_receipts.has("wage:"+job_id+":mentor") or not state.sect.economy_a_receipts.has("mentor:"+job_id):
            return false
        var learner_paid := learner.spirit_stones-learner_wallet
        var mentor_paid := mentor.spirit_stones-mentor_wallet
        var next_learner_carry := int(learner.metrics.get("r24_wage_fraction_cents",0))
        var next_mentor_carry := int(mentor.metrics.get("r24_wage_fraction_cents",0))
        if 100*learner_paid+next_learner_carry-learner_carry != learner_quote or 100*mentor_paid+next_mentor_carry-mentor_carry != mentor_quote:
            return false
        if next_learner_carry < 0 or next_learner_carry >= 100 or next_mentor_carry < 0 or next_mentor_carry >= 100 or cash-state.sect.spirit_stones != learner_paid+mentor_paid or R24EarnedGear.worker_busy(state,mentor.id) or not buildings.resource_timer_jobs(forest).is_empty():
            return false
        if batch == 0 and (learner_paid != 0 or mentor_paid != 0):
            return false
        if batch == 1 and (learner_paid <= 0 or mentor_paid <= 0):
            return false
        var learner_receipt: Dictionary = state.sect.economy_a_receipts["wage:"+job_id]
        var mentor_receipt: Dictionary = state.sect.economy_a_receipts["wage:"+job_id+":mentor"]
        if str(learner_receipt["worker_id"]) != str(learner_id) or str(mentor_receipt["worker_id"]) != str(mentor_id) or int(learner_receipt["paid"]) != learner_paid or int(mentor_receipt["paid"]) != mentor_paid or int(learner_receipt["due"]) != learner_paid or int(mentor_receipt["due"]) != mentor_paid:
            return false
        var settled := _forestry_settlement_snapshot(state,forest,learner,mentor,resource)
        buildings._process_resource_timers(state,forest)
        if settled != _forestry_settlement_snapshot(state,forest,learner,mentor,resource):
            return false
        # A stale completed job must not pay either worker or deposit output twice.
        forest.production_state["economy_a_jobs"] = [job.duplicate(true)]
        buildings._process_resource_timers(state,forest)
        if settled != _forestry_settlement_snapshot(state,forest,learner,mentor,resource):
            return false
        state.tick += 1
    return state.sect.spirit_stones+learner.spirit_stones+mentor.spirit_stones == initial_cash+initial_wallets

func _forestry_settlement_snapshot(state: SimulationState, forest: BuildingState,
        learner: DiscipleState, mentor: DiscipleState, resource: StringName) -> Dictionary:
    return {"treasury":state.sect.spirit_stones,
        "wallets":[learner.spirit_stones,mentor.spirit_stones],
        "carry":[learner.metrics.get("r24_wage_fraction_cents",0),mentor.metrics.get("r24_wage_fraction_cents",0)],
        "xp":[WorkforceSystem.new().profession_xp(learner,WorkforceSystem.PROF_FORESTRY),WorkforceSystem.new().profession_xp(mentor,WorkforceSystem.PROF_FORESTRY)],
        "stock":WarehouseSystem.new().quantity(state,resource),
        "jobs":BuildingSystem.new().resource_timer_jobs(forest).duplicate(true),
        "mentor_busy":R24EarnedGear.worker_busy(state,mentor.id),
        "receipts":state.sect.economy_a_receipts.duplicate(true)}
