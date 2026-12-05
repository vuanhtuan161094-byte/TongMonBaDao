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
    var advanced := runtime.poll(NOW+ticks*60,ticks)
    var receipt: Dictionary = state.sect.economy_a_receipts.get("wage:"+id,{})
    if not bool(advanced.get("ok",false)) or int(receipt.get("labor_gross",0)) != ticks*60 \
            or int(receipt.get("labor_tax",0))+int(receipt.get("labor_worker_net",0)) != int(receipt.get("labor_gross",0)) \
            or int(receipt.get("paid",-1)) != 0 or warehouse.quantity(state,&"thanh_thiet") < ore+int(job["output_quantity"]):
        _fail("earned_mine_delivery",{"advanced":advanced,"receipt":receipt,"job":job})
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
    quit(0)
