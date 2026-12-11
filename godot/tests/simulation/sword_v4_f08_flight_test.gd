extends SceneTree
# Real MapBattleV2.setup/step and Core damage. Controlled arena fixture only.
# No fake learned/equipped ID, real Save, or VFX claim.
var checks := 0
var failures := 0

func _initialize() -> void:
    call_deferred("_run")

func _expect(ok: bool, why: String) -> void:
    checks += 1
    if not ok:
        failures += 1
        push_error("SWORD_V4_F08_FAIL "+why)

func _stats() -> Dictionary:
    return {"attack":100.0,"defense":0.0,"max_hp":10000.0,"damage_reduction":0.0,
        "crit_chance":0.0,"crit_damage":1.5,"crit_resistance":0.0,"defense_penetration":0.0,
        "lifesteal":0.0,"lifesteal_reduction":0.0,"attack_speed":0.0}

func _resists() -> Dictionary:
    var result: Dictionary = {}
    for element in CombatStatsV2.ELEMENTS:
        result[element] = 0.0
    return result

func _battle(id: String) -> MapBattleV2:
    var battle := MapBattleV2.new(8408)
    var party := [{"id":"caster","role":"ranged","position":Vector2(5,5),"stats":_stats(),"resistances":_resists()}]
    var monsters: Array = []
    for i in range(4):
        monsters.append({"id":"m%d"%i,"tier":"normal","position":Vector2(7.0+0.8*i,5.0),"stats":_stats(),"resistances":_resists()})
    var setup := battle.setup(id,party,monsters)
    _expect(bool(setup.get("ok",false)),"real native arena setup")
    for actor in battle.actors.values():
        actor["next_basic"] = 10000.0
        actor["next_skill"] = 10000.0
        actor["move_speed"] = 0.0
    return battle

func _events(battle: MapBattleV2, kind: String) -> Array:
    return battle.events.filter(func(row): return str(row.get("type","")) == kind)

func _run() -> void:
    var battle := _battle("csd04_f08")
    var started := battle._begin_sword_v4_f08_candidate("caster","m0")
    _expect(bool(started.get("ok",false)),"candidate enters native scheduler")
    _expect(battle.pending_casts.size()==1 and battle._actor_casting("caster"),"one root occupies windup")
    _expect(not bool(battle._begin_sword_v4_f08_candidate("caster","m0").get("ok",false)),"duplicate root denied")
    for i in range(3):
        battle.step()
    _expect(_events(battle,"sword_v4_f08_release").size()==1,"one release after actual windup")
    _expect(float(battle.actors["m0"]["hp"])==10000.0,"release is not instant damage")
    for i in range(12):
        if not _events(battle,"sword_v4_f08_hover").is_empty():
            break
        battle.step()
    _expect(_events(battle,"sword_v4_f08_hover").size()==1,"outbound arrives at hover")
    _expect(_events(battle,"sword_v4_f08_contact").size()==3,"outbound cap3 on actual positions")
    var before_hover: Dictionary = {}
    for id in ["m0","m1","m2","m3"]:
        before_hover[id] = float(battle.actors[id]["hp"])
    _expect(before_hover["m0"]<10000.0 and before_hover["m1"]<10000.0 and before_hover["m2"]<10000.0 and before_hover["m3"]==10000.0,"actual Core HP on three generations only")
    battle.actors["m1"]["position"] = Vector2(7.8,7.0)
    for i in range(3):
        battle.step()
    for id in before_hover:
        _expect(float(battle.actors[id]["hp"])==float(before_hover[id]),"hover does no damage")
    _expect(not battle._actor_casting("caster"),"owner free after recovery while sword airborne")
    for i in range(20):
        if battle.pending_casts.is_empty():
            break
        battle.step()
    _expect(battle.pending_casts.is_empty(),"flight retires from original scheduler")
    _expect(_events(battle,"sword_v4_f08_return_launch").size()==1 and _events(battle,"sword_v4_f08_complete").size()==1,"return launch and terminal receipt exactly once")
    _expect(float(battle.actors["m0"]["hp"])<float(before_hover["m0"]) and float(battle.actors["m2"]["hp"])<float(before_hover["m2"]),"real return HP settlement")
    _expect(float(battle.actors["m1"]["hp"])==float(before_hover["m1"]),"enemy sidesteps return")
    _expect(float(battle.actors["m3"]["hp"])==10000.0,"union cap3 remains through both passes")
    var contacts := _events(battle,"sword_v4_f08_contact")
    _expect(contacts.size()==5,"three outbound plus two return contacts")
    var seen: Dictionary = {}
    for contact in contacts:
        var key := str(contact.get("event_id",""))
        _expect(not key.is_empty() and not seen.has(key) and str(contact.get("cast_id",""))==str(started.get("cast_id","")),"unique contact in one root")
        seen[key] = true
    _expect(not bool(battle._begin_sword_v4_f08_candidate("caster","m0").get("ok",false)),"cooldown remains after flight")
    _expect(not battle.actors["caster"].has("v63_learned_skill_nodes"),"no fake entitlement")
    var invalid := _battle("csd04_f08_cancel")
    _expect(bool(invalid._begin_sword_v4_f08_candidate("caster","m0").get("ok",false)),"second controlled root")
    invalid.actors["caster"]["hp"] = 0.0
    invalid.step()
    _expect(invalid.pending_casts.is_empty() and _events(invalid,"sword_v4_f08_cancel").size()==1 and _events(invalid,"sword_v4_f08_contact").is_empty(),"owner death cancels with no contact")
    var persistent := _battle("csd04_f08_admission")
    persistent.continuous_mode = true
    _expect(not bool(persistent._begin_sword_v4_f08_candidate("caster","m0").get("ok",false)) and persistent.pending_casts.is_empty(),"persistent world stays denied until canonical source/save contract")
    print("SWORD_V4_F08_FLIGHT_RESULT ","PASS" if failures==0 else "FAIL"," checks=",checks," failures=",failures," production_admission=HOLD")
    quit(0 if failures==0 else 1)
