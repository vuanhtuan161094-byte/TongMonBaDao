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
