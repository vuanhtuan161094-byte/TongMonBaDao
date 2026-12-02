extends SceneTree

# Focused R5 contract, not a balance or visual acceptance test.
var checks := 0
func _init() -> void:
    call_deferred("_run")

func _check(valid: bool, detail: String) -> bool:
    checks += 1
    if not valid:
        push_error("PVE R5 TIMING FAIL: "+detail)
        quit(1)
        return false
    return true

func _run() -> void:
    var expected := {"sword":1.8,"blade":1.8,"spear":1.9,"dual_blade":1.65,
        "palm":1.7,"talisman":1.8,"curse":6.0,"formation":5.0,"summon":1.6,
        "bow":1.6,"fist":1.6,"poison":1.6}
    for school in expected:
        var actor := {"side":"disciple","role":"frontline","basic_interval":1.1,
            "v63_basic_skill_id":"tmb.skill.%s.basic.human" % school,"stats":{"attack_speed":0.0}}
        var timing := MapBattleV2.world_basic_timing(actor)
        if not _check(is_equal_approx(float(timing["base"]),float(expected[school])),
                "catalogue basic cadence: "+str(school)+": "+str(timing)):
            return
    var fast := MapBattleV2.world_basic_timing({"side":"disciple","basic_interval":1.1,"stats":{"attack_speed":2.0}})
    if not _check(float(fast["interval"]) >= MapBattleV2.WORLD_MIN_BASIC_INTERVAL,"basic cycle floor"):
        return
    var factor := MapBattleV2.WORLD_COMBAT_TIME_FACTOR
    for school in expected:
        var skill := {"school":school,"slot":"active","cast_time":0.4,"cooldown":6.0}
        var normal := MapBattleV2.world_skill_timing(skill,{})
        var haste := MapBattleV2.world_skill_timing(skill,{"cast_speed":0.5,"cooldown_recovery":0.5})
        if not _check(is_equal_approx(float(normal["windup"]),0.4*factor) and is_equal_approx(float(normal["cooldown"]),6.0*factor) and float(haste["windup"]) < float(normal["windup"]) and float(haste["cooldown"]) < float(normal["cooldown"]),"fixed pacing and haste: "+school):
            return
        var actor := {"side":"disciple","role":"frontline","basic_interval":1.1,
            "v63_basic_skill_id":"tmb.skill.%s.basic.human" % school,"stats":{"attack_speed":0.0}}
        var timing := MapBattleV2.world_basic_timing(actor)
        if not _check(is_equal_approx(float(timing["interval"]),float(expected[school])*factor),"fixed basic cycle: "+school):
            return
    var blocked := PackedByteArray()
    blocked.resize(12*12)
    var battle := MapBattleV2.new(20261201)
    var result := battle.setup_open_world("r5_timing_contract",
        [{"id":"hunter","party_id":"r5_party","role":"ranged","position":Vector2(4.5,4.5),
            "hp":100.0,"stats":{"max_hp":100.0,"attack":20.0},"basic_interval":1.6,"basic_range":2.0}],
        [{"id":"monster","species_id":"truc_thu","race_id":"yeu_thu","tier":"normal",
            "position":Vector2(5.5,4.5),"stats":{"max_hp":200.0,"attack":5.0},
            "spawn_slot_id":"r5_slot","slot_generation":1}],
        {"bounds":Rect2(Vector2.ZERO,Vector2(12,12)),"navigation":{"width":12,"height":12,
            "blocked":blocked,"source_blob_sha":"0123456789abcdef0123456789abcdef01234567",
            "source_map":"synthetic_r5_timing"},"auto_hunt":true})
    if not _check(bool(result.get("ok",false)),"world setup: "+str(result)):
        return
    battle.actors["monster"]["next_basic"] = 10.0
    var before := float(battle.actors["monster"]["hp"])
    battle.step()
    if not _check(str(battle.actors["hunter"].get("world_basic_target","")) == "monster" and
            is_equal_approx(float(battle.actors["monster"]["hp"]),before),"windup must precede HP change"):
        return
    var saved := MapBattleSnapshotV2.save(battle)
    var restored := MapBattleSnapshotV2.load(saved)
    if not _check(bool(restored.get("ok",false)),"pending basic save/restore: "+str(restored.get("reason",""))):
        return
    var replay: MapBattleV2 = restored["battle"]
    while battle.now+0.000001 < float(battle.actors["hunter"].get("world_basic_impact_at",battle.now)):
        battle.step()
        replay.step()
    var after := float(battle.actors["monster"]["hp"])
    if not _check(after < before and is_equal_approx(float(replay.actors["monster"]["hp"]),after),
            "impact should apply once at deadline, including after reload"):
        return
    var hit_count := 0
    for event in replay.events:
        if str(event.get("type","")) == "hit" and str(event.get("attacker","")) == "hunter":
            hit_count += 1
            if not _check(float(event.get("basic_impact_at",0.0)) > float(event.get("basic_windup_at",0.0)),
                    "impact receipt missing windup timestamp"):
                return
    if not _check(hit_count == 1,"exactly one committed hit"):
        return
    replay.step()
    if not _check(is_equal_approx(float(replay.actors["monster"]["hp"]),after),"recovery must not repeat hit"):
        return
    print("PVE R5 TIMING PASS checks=%d" % checks)
    quit(0)
