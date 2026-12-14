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
    print("PVF02 prepared ",runtime_count," source-admitted fresh actor rows")
    print("PVF01 PASS: ",n," source actor previews; no gameplay activation")
    quit(0)

func _fail(reason: String) -> void:
    push_error("PVF01 "+reason)
    quit(1)
