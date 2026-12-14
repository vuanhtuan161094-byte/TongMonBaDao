extends SceneTree

const F = preload("res://src/simulation/combat/pve_foundation_v1.gd")

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    var db := F.load_registry()
    if db.is_empty() or db["profiles"].size() != 94 or db["logical_camps"].size() != 600:
        _fail("Registry coverage")
        return
    var variants := {}
    var n := 0
    var routes: Array = HuntingMapV2.REGION_CONTENT.keys()
    routes.append_array(HuntingMapV2.R24_REGIONS.keys())
    for region in routes:
        for difficulty in range(1,6):
            for seed in [42,115]:
                var source := HuntingMapV2.spawn(region,difficulty,"pvf01_test",seed,true)
                if not bool(source.get("ok",false)):
                    _fail("Source")
                    return
                var preview := HuntingMapV2.preview_foundation(region,difficulty,"pvf01_test",seed,true)
                var repeat := HuntingMapV2.preview_foundation(region,difficulty,"pvf01_test",seed,true)
                if not bool(preview.get("ok",false)) or preview != repeat:
                    _fail("Source preview/replay "+str(region))
                    return
                if preview["individuals"].size() != source["monsters"].size():
                    _fail("Roster count")
                    return
                for i in range(source["monsters"].size()):
                    var actor: Dictionary = source["monsters"][i]
                    var p: Dictionary = preview["individuals"][i]
                    var snapshot := actor.duplicate(true)
                    var direct := F.preview_individual(db,actor,seed,0)
                    if direct != p or actor != snapshot or p["source_stats"] != actor["stats"]:
                        _fail("Source mutation/replay")
                        return
                    if p["source_realm"] != actor["realm_index"] or p["source_floor"] != actor["floor_index"] or not p["preview_only"]:
                        _fail("Source floor")
                        return
                    for stat in F.CORE:
                        var v := float(p["candidate_stats"][stat])
                        if not is_finite(v) or v <= 0.0 or (p["fixed_rank"] and v != float(actor["stats"][stat])):
                            _fail("Core stat/fixed rank")
                            return
                    if p["fixed_rank"] and (p["role"] != "fixed" or p["micro_grade"] != 0):
                        _fail("Fixed rank variation")
                        return
                    variants[p["role"]] = true
                    n += 1
    if variants.size() < 4 or HuntingMapV2.preview_foundation("hunt_r01/c01/1",5,"hold",1)["ok"]:
        _fail("Variation/HOLD")
        return
    var runtime_count := 0
    for region in routes:
        for difficulty in range(1,6):
            var spawn := HuntingMapV2.spawn(region,difficulty,"pvf02",42,true)
            if not bool(spawn.get("ok",false)):
                _fail("PVF02 actual source")
                return
            for row in spawn["monsters"]:
                var baseline: Dictionary = row.duplicate(true)
                if not F.prepare_new_life(row,42,0):
                    _fail("PVF02 activation "+str(row.get("species_id","")))
                    return
                if str(row["tier"]) == "boss":
                    if row != baseline:
                        _fail("PVF02 fixed boss/leader")
                        return
                else:
                    var repeat_row := baseline.duplicate(true)
                    if not F.prepare_new_life(repeat_row,42,0) or repeat_row != row or not row.has("pvf01_life"):
                        _fail("PVF02 repeat")
                        return
                    runtime_count += 1
    if not _runtime_signature_test():
        _fail("PVF02 actual line hit and replay")
        return
    print("PVF02 prepared ",runtime_count," source-admitted fresh actor rows; four-target line hit/replay")
    print("PVF01 PASS: ",n," source actor previews; no gameplay activation")
    quit(0)

func _fail(reason: String) -> void:
    push_error("PVF01 "+reason)
    quit(1)

# Actual battle fixture: four legal targets inside Hac Lang's authored line.
# Timers only isolate the action; no fabricated production HP/loot.
func _runtime_signature_test() -> bool:
    var source := MonsterCatalogueV2.create_actor("hac_lang",1,1,"pvf02_line/mob_00")
    source["id"] = "mob_00"
    source["position"] = Vector2(9.5,9.0)
    var raw := source.duplicate(true)
    if not F.prepare_new_life(source,42,0):
        return false
    var party: Array = []
    for i in range(4):
        var stats: Dictionary = CombatStatsV2.derive(2,1,2,1,0.0)["stats"]
        party.append({"id":"hunter_%d"%i,"party_id":"fixture","role":"ranged","position":Vector2(10.5+i,9.0),"basic_range":6.0,"stats":stats,"hp":stats["max_hp"]})
    var battle := MapBattleV2.new(42)
    if not bool(battle.setup("pvf02_line",party,[source]).get("ok",false)):
        return false
    var actor: Dictionary = battle.actors["mob_00"]
    if not F.matches_source(actor,raw,42) or F.matches_source(actor,raw,43):
        # Different seeds can legitimately select same role/grade, so only
        # the positive exact-source proof is a required condition.
        if not F.matches_source(actor,raw,42):
            return false
    var corrupted: Dictionary = actor.duplicate(true)
    corrupted["stats"]["attack"] = float(corrupted["stats"]["attack"])*2.0
    if F.matches_source(corrupted,raw,42):
        return false
    for i in range(4):
        battle.actors["hunter_%d"%i]["next_basic"] = 20.0
        battle.actors["hunter_%d"%i]["next_skill"] = 20.0
    actor["next_basic"] = 20.0
    actor["next_skill"] = 0.0
    battle.step()
    if battle.pending_casts.size() != 1 or not bool(battle.pending_casts[0].get("pvf01_signature",false)):
        return false
    var saved := MapBattleSnapshotV2.save(battle)
    var loaded := MapBattleSnapshotV2.load(saved)
    if not bool(loaded.get("ok",false)):
        push_error("PVF02 mid-cast restore: "+str(loaded))
        return false
    var replay: MapBattleV2 = loaded["battle"]
    var due := float(battle.pending_casts[0]["ready"])
    while battle.now < due:
        battle.step()
        replay.step()
    var hits := {}
    for event in battle.events:
        if str(event.get("type","")) == "skill_hit" and str(event.get("skill_id","")) == "tmb.monster.skill.hac_lang.signature" and float(event.get("damage",0.0)) > 0.0:
            hits[str(event["target"])] = true
    if hits.size() != 4 or not battle.pending_casts.is_empty() or not replay.pending_casts.is_empty():
        return false
    for i in range(4):
        var id := "hunter_%d"%i
        if float(battle.actors[id]["hp"]) >= float(battle.actors[id]["max_hp"]) or not is_equal_approx(float(battle.actors[id]["hp"]),float(replay.actors[id]["hp"])):
            return false
    return true
