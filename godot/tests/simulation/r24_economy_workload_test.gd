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
    print("R24 ECONOMY WORKLOAD QUOTE PASS")
    quit(0)
