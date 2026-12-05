extends SceneTree

const SAVE_PATH := "user://qa_r25_earned_labor_income.json"
const NOW := 1814000000
const SEED := 20261205

func _init() -> void:
    call_deferred("_run")

func _fail(reason: String, evidence: Variant = {}) -> void:
    printerr("EARNED_LABOR_FAIL "+reason+" "+str(evidence))
    quit(1)

func _run() -> void:
    for suffix in ["",".bak",".tmp"]:
        var path: String = SAVE_PATH+str(suffix)
        if FileAccess.file_exists(path):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    var runtime := LiveGameRuntimeV2.new()
    var opened := runtime.start(SAVE_PATH,NOW,SEED)
    if not bool(opened.get("ok",false)) or not bool(opened.get("created",false)):
        _fail("new_game",opened)
        return
    var state := runtime.state()
    var economy := EconomySystem.new()
    var buildings := BuildingSystem.new()
    # Spend actual starter capital using the player-facing residence purchase.
    # No direct treasury assignment or free resource grants. Balanced policy
    # prevents the optional automated ECO01 recovery from masking this test.
    if not WorkforceSystem.new().set_work_policy(state,WorkforceSystem.POLICY_BALANCED):
        _fail("balanced_policy")
        return
    var plots := SectResidenceSiteV1.available_plots(state)
    if plots.is_empty():
        _fail("residence_plot")
        return
    var house := SectResidenceSystemV1.construct(state,"r25_paid_house",plots[0])
    if not bool(house.get("ok",false)) or state.sect.spirit_stones != 0:
        _fail("real_zero_capital_after_construction",house)
        return
    var mine := buildings.primary_building(state,BuildingSystem.TYPE_MINE)
    if mine == null:
        _fail("mine_missing")
        return
    var ids := buildings.active_worker_ids(state,mine)
    if ids.is_empty():
        _fail("miner_missing")
        return
    var worker: DiscipleState = state.disciples[ids[0]]
    var worker_id := worker.id
    if not economy.live_labor_enabled(state,worker):
        _fail("live_labor_not_enabled")
        return
    # Pure quote validation of the authored catalogue, not high-tier gameplay.
    var audited_realms: Dictionary = {}
    for key in EconomySystem.R24_RECIPE_WAGE_CENTS:
        var parts := str(key).split(":")
        var parsed := MedicineCatalogueV2.parse_recipe(StringName(parts[0]))
        var realm := int(parsed.get("realm",0))
        var quality := int(parts[1].trim_prefix("q"))
        if realm < 1 or realm > 30 or quality < 1 or quality > 4:
            _fail("authored_recipe_quote_invalid",key)
            return
        var value_quote := int(EconomySystem.R24_RECIPE_WAGE_CENTS[key])
        var preview_contract := economy.labor_snapshot(state,worker,WorkforceSystem.PROF_ALCHEMY,180,true,value_quote)
        var preview := economy.labor_delivery_preview(state,worker,"qa_30_realm_quote",preview_contract,quality)
        if not bool(preview.get("ok",false)) or int(preview.get("base",0)) != 180 or int(preview["gross"]) != int(preview["net"])+int(preview["tax"]):
            _fail("authored_quote_arithmetic",{"key":key,"preview":preview})
            return
        audited_realms[realm] = int(audited_realms.get(realm,0))+1
    if audited_realms.size() != 30:
        _fail("missing_quote_tier",audited_realms)
        return
    for profession in WorkforceSystem.VALID_PROFESSIONS:
        var lane := economy.labor_snapshot(state,worker,profession,120)
        var quote := economy.labor_delivery_preview(state,worker,"qa_profession_quote",lane)
        if int(quote.get("base",0)) != 120 or int(quote.get("gross",0)) != 120 or int(quote.get("tax",0)) != 36:
            _fail("profession_base_quote",{"profession":profession,"quote":quote})
            return
    print("R25_ALL_30_RECIPE_QUOTE_TIERS_AND_EIGHT_LANES_ARITHMETIC_PASS "+JSON.stringify(audited_realms))
    # Isolated deterministic arithmetic only, not a claim of earned
    # high-tier items. No fixture state enters the continuation Save.
    var mix := BuildingSystem.alchemy_quality_mix(SEED,"qa-quality-mix",10000,1,4,1.0)
    var better := BuildingSystem.alchemy_quality_mix(SEED,"qa-quality-mix",10000,1,4,2.5)
    if mix.size() != 4 or better.size() != 4 or mix != BuildingSystem.alchemy_quality_mix(SEED,"qa-quality-mix",10000,1,4,1.0) or int(mix[0])+int(mix[1])+int(mix[2])+int(mix[3]) != 10000 or int(better[0]) >= int(mix[0]):
        _fail("mixed_quality_rng",{"normal":mix,"better":better})
        return
    var capped := BuildingSystem.alchemy_quality_mix(SEED,"qa-quality-mix",10000,1,2,2.5)
    if int(capped[2])+int(capped[3]) != 0:
        _fail("mixed_quality_gate",capped)
        return
    var quality_contract := economy.labor_snapshot(state,worker,WorkforceSystem.PROF_ALCHEMY,180,true)
    quality_contract["quality_mix"] = [30,4,1,1]
    var quality_pay := economy.labor_delivery_preview(state,worker,"qa-quality-pay",quality_contract,4)
    if not bool(quality_pay.get("ok",false)) or int(quality_pay.get("bonus",-1)) != 5:
        _fail("weighted_pill_grade_pay",quality_pay)
        return
    var ordinary_roll := R24EarnedGear.craft_quality_roll(SEED,"qa-quality-forge",1.0)
    var expert_roll := R24EarnedGear.craft_quality_roll(SEED,"qa-quality-forge",2.5)
    if expert_roll < ordinary_roll or expert_roll != R24EarnedGear.craft_quality_roll(SEED,"qa-quality-forge",2.5):
        _fail("frozen_forge_quality",{"ordinary":ordinary_roll,"expert":expert_roll})
        return
    print("R25_PROFESSION_QUALITY_ARITHMETIC_PASS "+JSON.stringify({"normal":mix,"better":better,"weighted_pay":quality_pay}))
    var modifiers := ProfessionModifierSystem.new()
    var original_traits := worker.profession_traits.duplicate()
    var original_grades := worker.profession_trait_grades.duplicate(true)
    var known_ids: Dictionary = {}
    for profession in WorkforceSystem.VALID_PROFESSIONS:
        var trait_id := str(modifiers.profession_talent_id(profession))
        if trait_id.is_empty() or known_ids.has(trait_id) or not DiscipleBirthRollV2.TALENTS.has(trait_id) or not WorkforceSystem.PROFESSION_TRAITS.has(trait_id):
            _fail("unified_profession_identity",profession)
            return
        known_ids[trait_id] = true
        worker.profession_traits = []
        worker.profession_trait_grades = {}
        var plain := modifiers.production_quality_factor(state,worker,profession,50,20)
        worker.profession_traits = [trait_id]
        worker.profession_trait_grades = {trait_id:5}
        var talented := modifiers.production_quality_factor(state,worker,profession,50,20,3.0)
        if not is_equal_approx(plain,talented) or not is_equal_approx(modifiers.profession_talent_xp_factor(worker,profession),1.25) or modifiers.production_quality_factor(state,worker,profession,100,20) <= plain:
            _fail("profession_quality_separation",profession)
            return
    worker.profession_traits = original_traits
    worker.profession_trait_grades = original_grades
    var targeted := BuildingSystem.alchemy_quality_mix(SEED,"qa-q4-target",10000,4,4,1.0,true)
    var legacy_target := BuildingSystem.alchemy_quality_mix(SEED,"qa-q4-target",10000,4,4,1.0)
    if targeted.size() != 4 or int(targeted[2]) <= 0 or int(targeted[3]) <= 0 or int(targeted[2])+int(targeted[3]) != 10000 or legacy_target != [0,0,0,10000] or targeted != BuildingSystem.alchemy_quality_mix(SEED,"qa-q4-target",10000,4,4,1.0,true):
        _fail("target_grade_variance",{"target":targeted,"legacy":legacy_target})
        return
    print("R25_UNIFIED_TALENT_GRADE_PASS "+JSON.stringify({"talents":known_ids,"targeted":targeted,"old_contract":legacy_target}))
    var probe := economy.labor_snapshot(state,worker,WorkforceSystem.PROF_FORGING,120,true)
    var grade6 := economy.labor_delivery_preview(state,worker,"qa_arithmetic_only",probe,6)
    if int(grade6.get("gross",0)) != 180 or int(grade6.get("tax",-1)) != 54:
        _fail("six_grade_quote",grade6)
        return
    var valuable := economy.labor_snapshot(state,worker,WorkforceSystem.PROF_ALCHEMY,180,true,200000)
    var valuable_q4 := economy.labor_delivery_preview(state,worker,"qa_value_math_only",valuable,4)
    if int(valuable_q4.get("base",-1)) != 180 or int(valuable_q4.get("bonus",-1)) != 1000 or int(valuable_q4.get("gross",-1)) != 1180:
        _fail("bounded_product_premium",valuable_q4)
        return
    if bool(economy.configure_v1(state,"labor_tax_pct",101).get("ok",false)) or not bool(economy.configure_v1(state,"labor_tax_pct",40).get("ok",false)):
        _fail("tax_policy_range")
        return
    var future := economy.labor_snapshot(state,worker,WorkforceSystem.PROF_FORMATION,120)
    if int(future.get("tax_pct",-1)) != 40 or int(probe.get("tax_pct",-1)) != 30:
        _fail("tax_not_frozen")
        return
    if not bool(economy.configure_v1(state,"labor_tax_pct",30).get("ok",false)):
        _fail("restore_test_tax")
        return
    var warehouse := WarehouseSystem.new()
    var ore := warehouse.quantity(state,&"thanh_thiet")
    var cash_before := state.sect.spirit_stones
    var wallet_before := worker.spirit_stones
    var ordered := WorkforceSystem.new().perform_work(state,worker,WorkforceSystem.PROF_MINING)
    var job := buildings.active_resource_timer_for_worker(state,worker.id)
    var contract: Dictionary = job.get("labor_contract",{})
    if not bool(ordered.get("ok",false)) or contract.is_empty() or int(job.get("r24_wage_cents",-1)) != 0:
        _fail("mine_order",{"order":ordered,"job":job})
        return
    var id := str(job.get("job_id",""))
    if state.sect.spirit_stones != cash_before or worker.spirit_stones != wallet_before or warehouse.quantity(state,&"thanh_thiet") != ore or state.sect.economy_a_receipts.has("wage:"+id):
        _fail("paid_before_delivery")
        return
    var duplicate := WorkforceSystem.new().perform_work(state,worker,WorkforceSystem.PROF_MINING)
    if bool(duplicate.get("ok",false)):
        _fail("duplicate_job_accepted")
        return
    var ticks := int(job["finish_tick"])-state.tick
    var authored_seconds := int(BuildingSystem.R8_FINITE_SOURCES["thanh_thiet"]["seconds"])
    if int(contract.get("seconds",0)) != authored_seconds or authored_seconds != 8:
        _fail("scheduler_wait_must_not_be_paid",{"contract":contract,"occupation_ticks":ticks})
        return
    var advanced := runtime.poll(NOW+ticks*60,ticks)
    var receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+id,{})
    if not bool(advanced.get("ok",false)) or int(receipt.get("labor_gross",0)) != authored_seconds \
            or int(receipt.get("labor_tax",0))+int(receipt.get("labor_worker_net",0)) != int(receipt.get("labor_gross",0)) \
            or int(receipt.get("paid",-1)) != 0 or warehouse.quantity(state,&"thanh_thiet") < ore+int(job["output_quantity"]):
        _fail("earned_mine_delivery",{"advanced":advanced,"receipt":receipt,"job":job})
        return
    if int(receipt.get("output_npc_sell_quote_lt",-1)) != int(job["output_quantity"])*economy.market_sell_price(&"thanh_thiet"):
        _fail("actual_output_value_quote",receipt)
        return
    var wallet := worker.spirit_stones
    var cash := state.sect.spirit_stones
    var repeat := economy.settle_production_income(state,worker,id,0,receipt.get("delivery",{}),contract)
    if not bool(repeat.get("already_settled",false)) or worker.spirit_stones != wallet or state.sect.spirit_stones != cash:
        _fail("replay_paid_again",repeat)
        return
    var saved := runtime.save(NOW+ticks*60)
    var reopened := LiveGameRuntimeV2.new()
    var loaded := reopened.start(SAVE_PATH,NOW+ticks*60,SEED)
    if not bool(saved.get("ok",false)) or not bool(loaded.get("ok",false)) or not bool(loaded.get("loaded",false)):
        _fail("cold_load",loaded)
        return
    state = reopened.state()
    var durable_receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+id,{})
    # JSON integer/float representation is not a different saved entitlement.
    # Exact numeric values, nested fields, types of nonnumbers and balances
    # must still agree; report evidence instead of silently tolerating drift.
    if not R24EarnedGear.persisted_values_match(durable_receipt,receipt) or state.sect.spirit_stones != cash or state.disciples[worker_id].spirit_stones != wallet or int(loaded.get("catch_up_steps",-1)) != 0:
        _fail("cold_receipt_or_balance_changed",{"expected_receipt":receipt,"actual_receipt":durable_receipt,"expected_cash":cash,"actual_cash":state.sect.spirit_stones,"expected_wallet":wallet,"actual_wallet":state.disciples[worker_id].spirit_stones,"catch_up_steps":loaded.get("catch_up_steps",-1)})
        return
    var report := economy.daily_market_cashflow(state)
    if int(report.get("labor_gross",0)) < int(receipt["labor_gross"]) or int(report.get("origin_income",-1)) != 0 or not state.validate_invariants().is_empty():
        _fail("accounting_or_save_invariant",report)
        return
    print("REAL_MINE_EARNED_LABOR_PASS "+JSON.stringify({"job":id,"receipt":receipt,"cashflow":report,"cold_save":true,"started_at_zero_capital":true,"eco01_not_used":true}))
    # Real live New Game, before sale: growth from the first roster, no
    # accidental reopening of an explicitly closed market. Buyer mode probes
    # are arithmetic/authorization checks, not invented monster loot sales.
    var baseline_quota := int(state.sect.economy_a_policy["market_daily_units"])
    var expected_quota := maxi(maxi(baseline_quota,1),mini(4000,state.disciples.size()*48))
    if economy.effective_market_daily_units(state) < expected_quota:
        _fail("game_first_small_roster_market",economy.effective_market_daily_units(state))
        return
    if not bool(economy.configure_v1(state,"market_daily_units",0).get("ok",false)) or economy.market_remaining(state) != 0 or economy.market_buy_remaining(state) != 0:
        _fail("game_first_explicit_closed_market")
        return
    if not bool(economy.configure_v1(state,"market_daily_units",baseline_quota).get("ok",false)):
        _fail("game_first_restore_market")
        return
    for resource_id in EconomySystem.R24_SALE_PRICES:
        if economy.market_sell_price(StringName(resource_id)) <= 0 or economy.market_requires_funded_buyer(state,StringName(resource_id)):
            _fail("game_first_authored_ordinary_loot_buyer",resource_id)
            return
    if SX01PillPolicy.realm_demand_target(120,1,30) != 4 or SX01PillPolicy.realm_demand_target(24,1,30) != 1 or SX01PillPolicy.realm_demand_target(24,0,30) != 0 or SX01PillPolicy.realm_demand_target(0,1,30) != 0:
        _fail("game_first_30_realm_medicine_target_math")
        return
    print("R25_GAME_FIRST_MARKET_AND_30_REALM_DEMAND_ARITHMETIC_PASS")
    var ore_before_sale := warehouse.quantity(state,&"thanh_thiet")
    var sect_before_sale := state.sect.spirit_stones
    var wallets_before: Dictionary = {}
    for member in state.disciples.values():
        wallets_before[str(member.id)] = member.spirit_stones
    var sale := economy.sell_to_npc_v1(state,&"thanh_thiet",int(job["output_quantity"]),"qa_real_earned_ore_sale")
    var sold: Dictionary = sale.get("receipt",{})
    var gross := int(sold.get("earned",0))
    var distributed := int(sold.get("business_distributed",-1))
    var wallets_after: Dictionary = {}
    var sum_share := 0
    for member in state.disciples.values():
        var member_id := str(member.id)
        wallets_after[member_id] = member.spirit_stones
        sum_share += member.spirit_stones-int(wallets_before[member_id])
    var sect_after_sale := state.sect.spirit_stones
    if not bool(sale.get("ok",false)) or gross <= 0 or distributed != int(gross/4) or sum_share != distributed or sect_after_sale-sect_before_sale != gross-distributed or warehouse.quantity(state,&"thanh_thiet") != ore_before_sale-int(job["output_quantity"]):
        _fail("real_business_split",{"sale":sale,"sum_share":sum_share,"sect_delta":sect_after_sale-sect_before_sale})
        return
    var resold := economy.sell_to_npc_v1(state,&"thanh_thiet",int(job["output_quantity"]),"qa_real_earned_ore_sale")
    if not bool(resold.get("already_settled",false)) or state.sect.spirit_stones != sect_after_sale:
        _fail("business_replay",resold)
        return
    for member in state.disciples.values():
        if member.spirit_stones != int(wallets_after[str(member.id)]):
            _fail("business_replay_wallet",str(member.id))
            return
    var sale_save := reopened.save(NOW+ticks*60)
    var third := LiveGameRuntimeV2.new()
    var sale_load := third.start(SAVE_PATH,NOW+ticks*60,SEED)
    if not bool(sale_save.get("ok",false)) or not bool(sale_load.get("loaded",false)):
        _fail("business_cold_load",sale_load)
        return
    state = third.state()
    if state.sect.spirit_stones != sect_after_sale or not R24EarnedGear.persisted_values_match(state.sect.economy_a_receipts.get("market:qa_real_earned_ore_sale",{}),sold):
        _fail("business_cold_receipt")
        return
    for member in state.disciples.values():
        if member.spirit_stones != int(wallets_after[str(member.id)]):
            _fail("business_cold_wallet",str(member.id))
            return
    var business_report := economy.daily_market_cashflow(state)
    if int(business_report.get("business_distributed",-1)) != distributed or int(business_report.get("business_sect_net",-1)) != gross-distributed or not state.validate_invariants().is_empty():
        _fail("business_cashflow",business_report)
        return
    print("R25_REAL_BUSINESS_SPLIT_PASS "+JSON.stringify({"sale":sold,"wallet_delta_sum":sum_share,"cold_save":true,"cashflow":business_report}))
    var merchant_realms: Dictionary = {}
    var medicine_count := 0
    for resource_id in MedicineCatalogueV2.all_item_ids():
        if not bool(MedicineCatalogueV2.definition(resource_id).get("craftable",false)):
            continue
        var prices := economy.merchant_medicine_prices(resource_id)
        var internal_price := int(prices.get("internal",0))
        var exported := int(prices.get("export",0))
        if internal_price <= 0 or exported <= internal_price or int(prices.get("buyback",0)) >= internal_price or economy.market_sell_price(resource_id,state) != exported:
            _fail("merchant_authored_medicine_quote",{"resource":str(resource_id),"prices":prices})
            return
        var parsed_item := MedicineCatalogueV2.parse_item(resource_id)
        merchant_realms[int(parsed_item["realm"])] = true
        medicine_count += 1
    if merchant_realms.size() != 30:
        _fail("merchant_missing_realms",merchant_realms)
        return
    print("R25_MERCHANT_30_REALM_PRICE_ARITHMETIC_PASS "+str(medicine_count))
    # Independent transaction fixture AFTER the earned-only checks.
    # Do not save this modified fixture or use it as a journey source.
    var buyer: DiscipleState = null
    for member in state.disciples.values():
        if not B3MedicalAutoplayV1.busy(state,member) and DiscipleRealmProgressV2.progression_ready(member):
            buyer = member
            break
    if buyer == null:
        _fail("merchant_fixture_no_idle_buyer")
        return
    var medicine_id := MedicineCatalogueV2.item_id(MedicineCatalogueV2.FAMILY_HEAL,int(buyer.v2_realm_progress.get("cultivation",{}).get("realm",1)),1)
    var fee := int(economy.merchant_medicine_prices(medicine_id)["internal"])
    buyer.hp = buyer.max_hp*0.5
    buyer.spirit_stones = fee+50
    if not warehouse.add(state,medicine_id,1) or not bool(B3PillSatietyV1.enable(state,buyer).get("ok",false)):
        _fail("merchant_fixture_setup")
        return
    var higher_medicine := MedicineCatalogueV2.item_id(MedicineCatalogueV2.FAMILY_HEAL,int(buyer.v2_realm_progress.get("cultivation",{}).get("realm",1)),4)
    buyer.spirit_stones = fee
    if not warehouse.add(state,higher_medicine,1) or bool(economy.merchant_pill_charge_quote(state,buyer,higher_medicine).get("ok",false)) or MedicineAllocationV2.best_available(state,buyer,MedicineCatalogueV2.FAMILY_HEAL,true) != medicine_id:
        _fail("affordable_pill_selection")
        return
    buyer.spirit_stones = fee+50
    print("R25_AFFORDABLE_PILL_SELECTION_PASS")
    var merchant_before := state.sect.spirit_stones
    var medicine_stock := warehouse.quantity(state,medicine_id)
    var seq := B3PillSatietyV1.next_sequence(buyer)
    var bought := economy.merchant_consume_pill(state,buyer,medicine_id,seq)
    if not bool(bought.get("ok",false)) or buyer.spirit_stones != 50 or state.sect.spirit_stones != merchant_before+fee or warehouse.quantity(state,medicine_id) != medicine_stock-1:
        _fail("merchant_consumer_transaction",bought)
        return
    var merchant_replay := economy.merchant_consume_pill(state,buyer,medicine_id,seq)
    if not bool(merchant_replay.get("replay",false)) or buyer.spirit_stones != 50 or state.sect.spirit_stones != merchant_before+fee or warehouse.quantity(state,medicine_id) != medicine_stock-1:
        _fail("merchant_consumer_replay",merchant_replay)
        return
    print("R25_MERCHANT_PAID_PILL_FIXTURE_PASS "+JSON.stringify(bought))
    # Isolated fixture, not part of the earned journey.
    buyer.merchant_goods["thanh_thiet"] = 3
    var personal_stock := warehouse.quantity(state,&"thanh_thiet")
    var wallet_before_buyback := buyer.spirit_stones
    var cash_before_buyback := state.sect.spirit_stones
    var price := maxi(1,int(economy.market_sell_price(&"thanh_thiet",state)*70/100))
    var trade := economy.merchant_buy_personal_goods(state,buyer,&"thanh_thiet",2,"qa_personal_ore")
    if not bool(trade.get("ok",false)) or int(buyer.merchant_goods.get("thanh_thiet",0)) != 1 or buyer.spirit_stones != wallet_before_buyback+2*price or state.sect.spirit_stones != cash_before_buyback-2*price or warehouse.quantity(state,&"thanh_thiet") != personal_stock+2:
        _fail("merchant_personal_buyback",trade)
        return
    var repeated_trade := economy.merchant_buy_personal_goods(state,buyer,&"thanh_thiet",2,"qa_personal_ore")
    var copied := DiscipleState.from_dict(buyer.to_dict())
    if not bool(repeated_trade.get("replay",false)) or int(copied.merchant_goods.get("thanh_thiet",0)) != 1 or buyer.spirit_stones != wallet_before_buyback+2*price or warehouse.quantity(state,&"thanh_thiet") != personal_stock+2:
        _fail("merchant_personal_replay_or_roundtrip",repeated_trade)
        return
    print("R25_MERCHANT_PERSONAL_BUYBACK_FIXTURE_PASS "+JSON.stringify(trade))
    # External fallback uses existing market quota and one actual item.
    var export_before := buyer.spirit_stones
    var export_cash := state.sect.spirit_stones
    var quota_before := economy.market_remaining(state)
    var sold_personal := economy.merchant_export_personal_goods(state,buyer,&"thanh_thiet",1,"qa_personal_external")
    var sale_receipt: Dictionary = sold_personal.get("receipt",{})
    var export_gross := int(sale_receipt.get("gross",0))
    var export_tax := int(sale_receipt.get("tax",0))
    if not bool(sold_personal.get("ok",false)) or export_gross <= 0 or buyer.merchant_goods.has("thanh_thiet") or buyer.spirit_stones != export_before+export_gross-export_tax or state.sect.spirit_stones != export_cash+export_tax or economy.market_remaining(state) != quota_before-1:
        _fail("merchant_personal_export",sold_personal)
        return
    var export_replay := economy.merchant_export_personal_goods(state,buyer,&"thanh_thiet",1,"qa_personal_external")
    if not bool(export_replay.get("replay",false)) or buyer.spirit_stones != export_before+export_gross-export_tax or economy.market_remaining(state) != quota_before-1 or not state.validate_invariants().is_empty():
        _fail("merchant_personal_export_replay",export_replay)
        return
    print("R25_MERCHANT_PERSONAL_EXPORT_FIXTURE_PASS "+JSON.stringify(sold_personal))
    # Pure allocation test: one real authored tradeable high-realm item,
    # one protected material. No mutation of journey state.
    var regional_members: Array[String] = [str(buyer.id)]
    var regional_items := {"tmb.monster.material.r03.essence":3,"linh_thu_cot_ngoc":1}
    var allocation := HuntingMapV2.merchant_regional_goods_plan(state,regional_members,regional_items)
    if int(allocation.get("personal",{}).get(str(buyer.id),{}).get("tmb.monster.material.r03.essence",0)) != 3 or allocation.get("warehouse",{}) != {"linh_thu_cot_ngoc":1} or buyer.merchant_goods.has("tmb.monster.material.r03.essence"):
        _fail("merchant_regional_allocation",allocation)
        return
    # Catalogue-level price coverage, distinct from measured affordability.
    var gear_realms: Dictionary = {}
    var gear_count := 0
    for template in R24EarnedGear.catalogue().get("gear",{}):
        var row: Dictionary = R24EarnedGear.catalogue()["gear"][template]
        if int(row.get("value",0)) <= 0:
            _fail("merchant_gear_catalogue_price",template)
            return
        gear_realms[int(row["realm"])] = true
        gear_count += 1
    if gear_realms.size() != 30:
        _fail("merchant_gear_realms",gear_realms)
        return
    var special_count := 0
    for row in R24EarnedGear.artifact_catalogue().values():
        var base := economy.merchant_special_price(row,{"level":0},true)
        var artifact := {"id":"qa-artifact-grade","variant":str(row["id"]),"craft_job":"qa-grade-only","level":0,"owner_id":"","slot":-1}
        if base <= 0 or not R24EarnedGear.artifact_valid(artifact) or not is_equal_approx(R24EarnedGear.artifact_magnitude(artifact),1.0):
            _fail("merchant_artifact_quote",row.get("id",""))
            return
        artifact["craft_grade"] = 3
        if not R24EarnedGear.artifact_valid(artifact) or not is_equal_approx(R24EarnedGear.artifact_magnitude(artifact),1.08) or economy.merchant_special_price(row,artifact,true) != EconomySystem.merchant_gear_grade_quote(base,3):
            _fail("artifact_craft_grade_value",row.get("id",""))
            return
        artifact["level"] = 5
        if not is_equal_approx(R24EarnedGear.artifact_magnitude(artifact),1.24):
            _fail("artifact_grade_refinement_independence",row.get("id",""))
            return
        artifact["craft_grade"] = 4
        if R24EarnedGear.artifact_valid(artifact):
            _fail("artifact_invalid_grade",row.get("id",""))
            return
        special_count += 1
    print("R25_ARTIFACT_GRADE_QUOTE_AND_MAGNITUDE_PASS")
    for row in R24EarnedGear.talisman_catalogue().values():
        if economy.merchant_special_price(row,{"charges":int(row["charges"]),"admitted_charges":int(row["charges"])},false) <= 0:
            _fail("merchant_talisman_quote",row.get("id",""))
            return
        special_count += 1
    for common_id in EconomySystem.BUSINESS_COMMON_GOODS:
        if economy.market_sell_price(StringName(common_id),state) <= 0:
            _fail("merchant_unpriced_common_output",common_id)
            return
    print("R25_MERCHANT_REGIONAL_ALLOCATION_AND_CATALOGUE_PASS "+JSON.stringify({"gear":gear_count,"special":special_count,"realms":gear_realms.size(),"live_market_quota":economy.effective_market_daily_units(state)}))
    # Source-based reserve regression: one real artifact research recipe
    # already requires 48 bone units, greater than an eight-member 16 cap.
    var bone_floor := EconomySystem.merchant_material_bom_floor(&"tmb.monster.material.r22.bone")
    if bone_floor < 48 or EconomySystem.merchant_material_bom_floor(&"linh_thu_cot_ngoc") != 0:
        _fail("merchant_bom_reserve_floor",bone_floor)
        return
    print("R25_MERCHANT_BOM_RESERVE_FLOOR_PASS "+JSON.stringify({"r22_bone":bone_floor,"protected":0}))
    var source_levels := BuildingSystem.reinvest_source_levels({"tien_tuy_lien":1,"than_mach_tinh":1,"forest_r02_wood":1})
    if int(source_levels.get(str(BuildingSystem.TYPE_SPIRIT_FIELD),0)) != 51 or int(source_levels.get(str(BuildingSystem.TYPE_MINE),0)) != 70 or int(source_levels.get(str(BuildingSystem.TYPE_LINH_FOREST),0)) != 10 or not BuildingSystem.reinvest_source_levels({"tien_tuy_lien":0}).is_empty():
        _fail("reinvest_authored_source_gate",source_levels)
        return
    print("R25_REINVEST_AUTHORED_SOURCE_GATES_PASS "+JSON.stringify(source_levels))
    # Static authored source-route diagnostics, not earned reachability.
    # Cache unique ingredients rather than run a resolver for every grade.
    var source_inputs: Dictionary = {}
    for recipe in MedicineCatalogueV2.authored_recipes():
        for resource in MedicineCatalogueV2.recipe_definition(recipe).get("inputs",{}):
            source_inputs[str(resource)] = true
        for quality in range(1,5):
            for resource in MedicineCatalogueV2.r24_plan(recipe,quality).get("inputs",{}):
                source_inputs[str(resource)] = true
    for template in R24EarnedGear.catalogue().get("gear",{}).values():
        for resource in template.get("bom",{}):
            source_inputs[str(resource)] = true
    for catalog in [R24EarnedGear.artifact_catalogue(),R24EarnedGear.talisman_catalogue()]:
        for row in catalog.values():
            for field in ["inputs","research_inputs"]:
                for resource in row.get(field,{}):
                    source_inputs[str(resource)] = true
            for stage in row.get("refinement_levels",[]):
                for resource in stage.get("inputs",{}):
                    source_inputs[str(resource)] = true
    var unrouted: Array = []
    var source_ids: Array = source_inputs.keys()
    source_ids.sort()
    for resource in source_ids:
        var route := MedicineResourceSourceV1.routes_for_requirements({str(resource):1})
        if not bool(route.get("ok",false)):
            unrouted.append({"id":str(resource),"reason":str(route.get("reason","unknown"))})
    print("R25_AUTHORED_SOURCE_GRAPH_DIAGNOSTIC "+JSON.stringify({"unique_ingredients":source_ids.size(),"unresolved_by_existing_resolver":unrouted}))
    if not _audit_enhancement_quotes(state,economy):
        return
    # Separate funded service fixture after all earned-only assertions.
    # No material/cash from this fixture is written to the journey Save.
    state.sect.equipment_enabled = true
    state.sect.spirit_stones = 10000
    buyer.spirit_stones = 10000
    var service_worker: DiscipleState = buyer
    if not R24EarnedGear._available(state,service_worker):
        _fail("merchant_service_fixture_worker_busy")
        return
    var service_site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if service_site == null:
        service_site = buildings.create_building(BuildingSystem.TYPE_R24_FORGE)
        service_site.production_state = {"jobs":[],"blueprints":{},"learned":{},"sequence":0}
        state.buildings[str(service_site.id)] = service_site
    for other in state.disciples.values():
        if other.id != service_worker.id and other.work_group_id == service_site.worker_group_id:
            other.work_group_id = &""
            other.worksite_building_id = &""
    service_worker.work_group_id = service_site.worker_group_id
    service_worker.worksite_building_id = service_site.id
    service_worker.current_action = &"EVALUATE"
    state.sect.workforce_event_count += 1
    state.building_event_count += 1
    var service_template := "design.gear.r01.weapon"
    var service_item_id := "qa-personal-enhancement"
    var service_item := R24EarnedGear.make_earned_item(service_template,1,service_item_id,"craft","qa-service-item","qa-service",true)
    state.sect.equipment_items[service_item_id] = service_item
    if not EquipmentSystem.new().manual_equip(state,buyer.id,StringName(service_item_id),false):
        _fail("merchant_service_fixture_equip")
        return
    var service_plan := R24EarnedGear.enhancement_quote(service_template,1,0,1,false,0,true)
    for ingredient in service_plan["bom"]:
        if not warehouse.add(state,StringName(ingredient),int(service_plan["bom"][ingredient])*2):
            _fail("merchant_service_fixture_stock",ingredient)
            return
    var service_wallet := buyer.spirit_stones
    var service_cash := state.sect.spirit_stones
    var service_stock := state.sect.warehouse_resources.duplicate(true)
    buyer.spirit_stones = 0
    var denied_service := R24EarnedGear.start_order(state,service_worker.id,service_template,"enhance",service_item_id)
    if bool(denied_service.get("ok",false)) or state.sect.spirit_stones != service_cash or not R24EarnedGear.persisted_values_match(state.sect.warehouse_resources,service_stock) or R24EarnedGear.item_reserved(state,service_item_id):
        _fail("merchant_service_unaffordable_mutation",denied_service)
        return
    buyer.spirit_stones = service_wallet
    var service_order := R24EarnedGear.start_order(state,service_worker.id,service_template,"enhance",service_item_id)
    var service_cost := int(service_order.get("personal_enhancement_cost",0))
    var service_fee := int(service_plan["fee_lt"])
    if not bool(service_order.get("ok",false)) or service_cost <= 0 or buyer.spirit_stones != service_wallet-service_cost or state.sect.spirit_stones != service_cash+service_cost-service_fee or not R24EarnedGear.item_reserved(state,service_item_id) or not R24EarnedGear.validate_transaction_state(state).is_empty():
        _fail("merchant_service_admission",{"order":service_order,"invariant":R24EarnedGear.validate_transaction_state(state)})
        return
    if EquipmentSystem.new().unequip_to_storage(state,buyer.id,EquipmentSystem.SLOT_WEAPON):
        _fail("merchant_service_owner_reservation")
        return
    var service_job_id := str(service_order["job_id"])
    var cancel_quote := R24EarnedGear.cancel_order_quote(state,service_job_id)
    if not bool(R24EarnedGear.cancel_order(state,service_job_id,cancel_quote).get("ok",false)) or buyer.spirit_stones != service_wallet-service_fee or state.sect.spirit_stones != service_cash or R24EarnedGear.item_reserved(state,service_item_id):
        _fail("merchant_service_refund",cancel_quote)
        return
    service_wallet = buyer.spirit_stones
    var completed_order := R24EarnedGear.start_order(state,service_worker.id,service_template,"enhance",service_item_id)
    if not bool(completed_order.get("ok",false)):
        _fail("merchant_service_second_order",completed_order)
        return
    var pending_job: Dictionary = service_site.production_state["jobs"][0].duplicate(true)
    var actual_cost := int(completed_order["personal_enhancement_cost"])
    var pending_receipt: Dictionary = state.sect.economy_a_receipts["merchant-enhance:"+str(completed_order["job_id"])]
    var service_copy := SimulationState.from_dict(state.to_dict())
    if service_copy == null or not R24EarnedGear.validate_transaction_state(service_copy).is_empty() or not R24EarnedGear.persisted_values_match(service_copy.sect.economy_a_receipts.get("merchant-enhance:"+str(completed_order["job_id"]),{}),pending_receipt) or int(service_copy.disciples[buyer.id].spirit_stones) != buyer.spirit_stones or not R24EarnedGear.item_reserved(service_copy,service_item_id):
        _fail("merchant_service_pending_roundtrip")
        return
    state.tick = int(completed_order["finish_tick"])
    R24EarnedGear.process_site(state,service_site)
    var improved: Dictionary = state.sect.equipment_items[service_item_id]
    if int(improved.get("r24_enhancement",0)) != 1 or str(improved.get("owner_id","")) != str(buyer.id) or not service_site.production_state["jobs"].is_empty() or not R24EarnedGear.validate_transaction_state(state).is_empty():
        _fail("merchant_service_completed",{"item":improved,"invariant":R24EarnedGear.validate_transaction_state(state)})
        return
    # Worker may also be the customer; canonical wage credit is distinct
    # from the one paid service receipt. Verify no replay of either.
    var after_service_wallet := buyer.spirit_stones
    var after_service_cash := state.sect.spirit_stones
    service_site.production_state["jobs"] = [pending_job]
    R24EarnedGear.process_site(state,service_site)
    if buyer.spirit_stones != after_service_wallet or state.sect.spirit_stones != after_service_cash or not service_site.production_state["jobs"].is_empty() or int(pending_receipt["cost"]) != actual_cost:
        _fail("merchant_service_replay")
        return
    print("R25_MERCHANT_PERSONAL_ENHANCEMENT_FIXTURE_PASS "+JSON.stringify({"cost":actual_cost,"owner":str(buyer.id),"level":1,"same_tick_refund":int(cancel_quote["personal_refund"]),"quote_realms":30}))
    quit(0)

func _audit_enhancement_quotes(state: SimulationState, economy: EconomySystem) -> bool:
    # Quote-only coverage of the existing 30 realm enhancement curve, +1
    # and +25 protected. This is not an earned high-realm runtime result.
    var late_quotes: Dictionary = {}
    for rank in range(1,31):
        var template := "design.gear.r%02d.weapon"%rank
        for current in [0,24]:
            var plan := R24EarnedGear.enhancement_quote(template,1,int(current),1,int(current)==24,-1,true)
            if not bool(plan.get("ok",false)):
                _fail("merchant_enhancement_quote",{"realm":rank,"current":current,"plan":plan})
                return false
            var fee := int(plan["fee_lt"])
            var wage := int(plan["wage_cents"][0])
            var material_charge := economy.merchant_enhancement_price(template,plan["bom"],0,0,state)
            var price := economy.merchant_enhancement_price(template,plan["bom"],fee,wage,state)
            var reference_price := economy.merchant_enhancement_price(template,plan["bom"],fee,wage)
            if material_charge <= 0 or price != material_charge+fee+ceili(float(wage)/100.0):
                _fail("merchant_enhancement_service_markup",{"realm":rank,"current":current,"price":price})
                return false
            if rank < 25 and price != reference_price:
                _fail("merchant_enhancement_early_realm_price_changed",{"realm":rank,"price":price,"reference":reference_price})
                return false
            if rank >= 25:
                if price <= 0 or price >= reference_price:
                    _fail("merchant_late_enhancement_sale_basis",{"realm":rank,"current":current,"price":price,"reference":reference_price})
                    return false
                late_quotes["%d:+%d"%[rank,int(current)+1]] = {"price_lt":price,"reference_price_lt":reference_price,"minimum_auto_wallet_lt":price*4,"probability":plan["probability"],"materials_charge_lt":material_charge,"fee_lt":fee,"wage_lt":ceili(float(wage)/100.0)}
    print("R25_LATE_GAME_COST_QUOTES_ONLY "+JSON.stringify(late_quotes))
    # These are sale-equivalent costs, not actual loot rates or granted items.
    var income_basis: Dictionary = {}
    for rank in range(25,31):
        var essence_id := StringName("tmb.monster.material.r%02d.essence"%rank)
        var unit := economy.market_sell_price(essence_id,state)
        var net := unit-int(unit*clampi(int(state.sect.economy_a_policy.get("labor_tax_pct",30)),0,100)/100)
        var cost := int(late_quotes["%d:+25"%rank]["price_lt"])
        income_basis[str(rank)] = {"ordinary_essence_sale_lt":unit,"personal_net_lt":net,"equivalent_essence_for_one_protected_attempt":ceili(float(cost)/net) if net > 0 else -1,"raw_than_mach_tinh_sale_lt":economy.market_sell_price(&"than_mach_tinh",state)}
    print("R25_LATE_GAME_INCOME_QUOTE_ONLY "+JSON.stringify(income_basis))
    return true
