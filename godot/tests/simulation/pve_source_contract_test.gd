extends SceneTree

# Read-only source QA; no New Game, Save, actors, skill or economy changes.
# Reconstruct actual ordinary spawn and reward previews, never grant loot.
var checks := 0

func _init() -> void:
    call_deferred("_run")

func _check(value: bool, detail: String) -> bool:
    checks += 1
    if value:
        return true
    push_error("PVE_SOURCE_CONTRACT_FAIL "+detail)
    quit(1)
    return false

func _run() -> void:
    var registry := ResourceRegistry.new()
    var regions: Array = HuntingMapV2.REGION_CONTENT.keys()
    regions.append_array(HuntingMapV2.R24_REGIONS.keys())
    if not _check(regions.size() == 32 and not bool(HuntingMapV2.overview("qa_unknown").get("ok",false)),"map count or invalid route"):
        return
    var finite_rows := 0
    var empty_regions: Array[String] = []
    var mismatch_regions: Array[String] = []
    var unique_materials: Dictionary = {}
    var tested_regions := 0
    var tested_levels := 0
    for raw_region in regions:
        var region := str(raw_region)
        var overview := HuntingMapV2.overview(region)
        if not _check(bool(overview.get("ok",false)) and str(overview.get("region_id","")) == region and overview["levels"].size() == 5,region+" overview"):
            return
        var finite := HuntingMapV2.R24_REGIONS.has(region)
        var expected_drop_ids: Dictionary = {}
        if finite:
            var authority: Dictionary = HuntingMapV2.R24_REGIONS[region]
            if not _check(overview["material_drops"] == authority["drops"] and overview["normal_species"].size() == authority["normal"].size() and overview["normal_resources"].is_empty() and str(overview["settlement_mode"]) == "finite_win",region+" truthful ordinary loot"):
                return
            if overview["material_drops"].is_empty():
                empty_regions.append(region)
                if not _check(str(overview["material_source_status"]) == "NO_AUTHORED_ROWS",region+" empty drop disclosure"):
                    return
            if not overview["source_realm_mismatch_species"].is_empty():
                mismatch_regions.append(region)
            for drop in overview["material_drops"]:
                var item := str(drop["id"])
                var source_found := false
                for source in HuntingMapV2.ordinary_material_sources(item):
                    if str(source.get("region_id","")) == region and str(source.get("species_id","")) == str(drop["species"]) and str(source.get("mode","")) == "finite_win" and is_equal_approx(float(source["chance"]),float(drop["chance"])) and int(source["qty"]) == int(drop["qty"]):
                        source_found = true
                if not _check(source_found and registry.has(StringName(item)) and authority["normal"].has(str(drop["species"])),region+" source index "+item):
                    return
                expected_drop_ids[item] = true
                unique_materials[item] = true
                finite_rows += 1
        for level in range(1,6):
            var level_row: Dictionary = overview["levels"][level-1]
            var encounter := "qa-source-%s-%d" % [region,level]
            var a := HuntingMapV2.spawn(region,level,encounter,817,false)
            var b := HuntingMapV2.spawn(region,level,encounter,817,false)
            if not _check(bool(a.get("ok",false)) and a == b and a["monsters"].size() == int(level_row["monster_count"]),region+" deterministic roster L"+str(level)):
                return
            var loot := HuntingMapV2.preview_reward(a)
            if not _check(loot == HuntingMapV2.preview_reward(b),region+" deterministic reward L"+str(level)):
                return
            for item in loot:
                if not _check(registry.has(StringName(str(item))) and int(loot[item]) > 0 and (not finite or expected_drop_ids.has(str(item))),region+" unexpected reward "+str(item)):
                    return
            if finite:
                for actor in a["monsters"]:
                    var species_id := str(actor["species_id"])
                    var stats: Dictionary = level_row["normal_stats"].get(species_id,{})
                    if not _check(not stats.is_empty() and str(actor["tier"]) == "normal" and is_equal_approx(float(actor["hp"]),float(stats["max_hp"])) and is_equal_approx(float(actor["stats"]["attack"]),float(stats["attack"])) and is_equal_approx(float(actor["stats"]["defense"]),float(stats["defense"])),region+" exact source stats "+species_id):
                        return
            tested_levels += 1
        tested_regions += 1
    # Pin known gaps instead of silently converting provisional catalogue rows.
    if not _check(empty_regions == ["hunt_r02"] and mismatch_regions == ["hunt_r30"] and finite_rows == 56 and unique_materials.size() == 54,"known gap/source count changed; review explicit authority"):
        return
    var hp0_count := 0
    for species in PvePerKillRewardV1.DROP_TABLES:
        for drop in PvePerKillRewardV1.DROP_TABLES[species]:
            var found := false
            for source in HuntingMapV2.ordinary_material_sources(str(drop["id"])):
                if str(source.get("mode","")) == "HP0" and str(source.get("species_id","")) == str(species) and is_equal_approx(float(source["chance"]),float(drop["chance"])) and int(source["qty"]) == int(drop["amount"]):
                    found = true
            if not _check(found and registry.has(StringName(str(drop["id"]))),"P0 HP0 source index "+str(species)):
                return
            hp0_count += 1
    if not _check(hp0_count == 6 and HuntingMapV2.ordinary_material_sources("qa_unknown").is_empty(),"HP0 source count or unknown ID"):
        return
    # Every ordinary gear slot must have an actual canonical R24 pool.
    var gear_data: Dictionary = R24EarnedGear.catalogue().get("gear",{})
    var pool_count := 0
    for realm in range(1,31):
        for slot in EquipmentSystem.R24_SLOTS:
            var pool := R24EarnedGear._loot_pool(realm,str(slot),false)
            if not _check(not pool.is_empty(),"missing gear pool "+str(realm)+"/"+str(slot)):
                return
            for template_id in pool:
                var definition: Dictionary = gear_data.get(template_id,{})
                if not _check(not definition.is_empty() and int(definition["realm"]) == realm and str(definition["slot"]) == str(slot),"wrong gear source "+str(template_id)):
                    return
            pool_count += 1
    if not _check(gear_data.size() == 510 and pool_count == 300,"R24 ordinary pool count"):
        return
    # Same initial/whole-wave seed results, independent per-slot lives after
    # staggered respawn; pure fixture, never a second player Save.
    var session := HuntingPveRunV2.new()
    for camp in [0,9,19]:
        for seed in [817,1024,20261207,31337]:
            var population := PveMultiCampPopulationV1.new_registry(10)
            population["p0_distributed_world"] = true
            var initial := session._build_camp_monsters("qa-life",seed,population,camp,10)
            var legacy: Dictionary = population.duplicate(true)
            legacy["p0_distributed_world"] = false
            var old_initial := session._build_camp_monsters("qa-life",seed,legacy,camp,10)
            if not _check(initial.size() == 10 and initial == old_initial,"generation one must preserve exact historical roster"):
                return
            var first_id := PveMultiCampPopulationV1.slot_id(camp,0)
            var other_id := PveMultiCampPopulationV1.slot_id(camp,4)
            var dead := PveMultiCampPopulationV1.record_hp0(population,first_id,1,"qa-kill",true,1.0,30.0)
            var blocked := PveMultiCampPopulationV1.advance_respawns(population,31.0)
            if not _check(bool(dead.get("ok",false)) and int(blocked.get("respawned",-1)) == 0,"unpaid life must not respawn"):
                return
            var ack := PveMultiCampPopulationV1.acknowledge_paid_receipt(population,first_id,"qa-kill")
            var respawn := PveMultiCampPopulationV1.advance_respawns(population,31.0)
            if not _check(bool(ack.get("ok",false)) and int(respawn.get("respawned",-1)) == 1 and int(population["slots"][first_id]["generation"]) == 2 and int(population["slots"][other_id]["generation"]) == 1,"one paid life must advance only its generation"):
                return
            var next := session._build_camp_monsters("qa-life",seed,population,camp,10)
            if not _check(next.size() == 10 and str(next[0]["id"]).ends_with("/g2"),"new life identity"):
                return
            for ordinal in range(1,10):
                if not _check(next[ordinal] == initial[ordinal],"unrelated slot rerolled by first respawn"):
                    return
            # Advance a different slot; the first slot's second life stays fixed.
            population["slots"][other_id]["generation"] = 2
            var mixed := session._build_camp_monsters("qa-life",seed,population,camp,10)
            for ordinal in range(10):
                if ordinal != 4 and not _check(mixed[ordinal] == next[ordinal],"unrelated slot rerolled by another respawn"):
                    return
            # A uniform generation uses the same historical RNG sequence.
            for ordinal in range(10):
                var slot_id := PveMultiCampPopulationV1.slot_id(camp,ordinal)
                population["slots"][slot_id]["generation"] = 2
                legacy["slots"][slot_id]["generation"] = 2
            if not _check(session._build_camp_monsters("qa-life",seed,population,camp,10) == session._build_camp_monsters("qa-life",seed,legacy,camp,10),"equal generation historical roster changed"):
                return
    print("PVE_SOURCE_CONTRACT_PASS "+JSON.stringify({"checks":checks,"maps":tested_regions,"difficulty_routes":tested_levels,"finite_material_rows":finite_rows,"finite_material_ids":unique_materials.size(),"hp0_rows":hp0_count,"gear_pools":pool_count,"gear_templates":gear_data.size(),"known_empty_regions":empty_regions,"known_realm_mismatch_regions":mismatch_regions,"save_used":false,"reward_granted":false}))
    quit(0)
