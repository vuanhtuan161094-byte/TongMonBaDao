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
    # PVF01 lean checks in the existing source gate, not a second CI pipeline.
    var frame := HuntingMapV2.preview_foundation("hunt_r02",5,"pvf01_smoke",42,true)
    if not _check(bool(frame.get("ok",false)) and bool(frame.get("preview_only",false)) and frame.get("individuals",[]).size() == 7,"PVF01 source roster"):
        return
    if not _check(frame == HuntingMapV2.preview_foundation("hunt_r02",5,"pvf01_smoke",42,true),"PVF01 deterministic preview"):
        return
    var frame_leader: Dictionary = frame["individuals"][0]
    if not _check(bool(frame_leader.get("fixed_rank",false)) and frame_leader.get("profile_id","") == "hunt_r02/c10/leader/thiet_boi_hung","PVF01 fixed leader identity"):
        return
    var fallback := HuntingMapV2.preview_foundation("hunt_r30",5,"pvf01_fallback",42)
    if not _check(bool(fallback.get("ok",false)) and fallback.get("individuals",[]).size() == 7 and fallback["individuals"][0]["source_realm"] == 29,"PVF01 R30 fallback"):
        return
    # PVF02 checks real source actors, isolated battle and same-life snapshot.
    var pvf = preload("res://src/simulation/combat/pve_foundation_v1.gd")
    var generated := HuntingMapV2.spawn("thanh_truc_lam",1,"pvf02_smoke",42)
    if not _check(bool(generated.get("ok",false)),"PVF02 source"):
        return
    var original: Dictionary = MonsterCatalogueV2.create_actor("hac_lang",1,1,"pvf02_smoke/mob_00")
    original["id"] = "mob_00"
    original["position"] = Vector2(9.5,9.0)
    var first: Dictionary = original.duplicate(true)
    if not _check(pvf.prepare_new_life(first,42,0),"PVF02 new life"):
        return
    var second: Dictionary = original.duplicate(true)
    if not _check(pvf.prepare_new_life(second,42,0) and first == second,"PVF02 deterministic life"):
        return
    var r24 := HuntingMapV2.spawn("hunt_r02",5,"pvf02_leader",42,true)
    var leader: Dictionary = r24["monsters"][0].duplicate(true)
    var fixed: Dictionary = leader.duplicate(true)
    if not _check(pvf.prepare_new_life(fixed,42,0) and fixed == leader,"PVF02 leader unchanged"):
        return
    if not _check(_pvf02_runtime_signature_test(),"PVF02 real four-target signature and mid-cast Save"):
        return
    if not _check(_pvf03_floor_test(),"PVF03 source floor proof, immutable V1 and new-life level diversity"):
        return
    if not _check(_pvf03_projectile_test("bich_thuy_xa",2,false),"PVF03 actual Thuy Tien flight, impact and mid-flight restore"):
        return
    if not _check(_pvf03_projectile_test("quy_hoa_phap_su",15,true),"PVF03 actual Quy Hoa flight and loss-based heal"):
        return
    if not _check(_pvf03_miss_test(),"PVF03 fixed aim target moved out; no damage"):
        return
    if not _check(_pvf03_terrain_test(),"PVF03 actual terrain blocks projectile before impact"):
        return
    if not _check(_pvf03_lateral_test(),"PVF03 U Mieu sidestep, single contact and root refusal"):
        return
    print("PVF03_MONSTER_COMBAT_PASS "+JSON.stringify({"source_admitted_signatures":37,"projectile_hit_replay":2,"projectile_miss":true,"terrain":true,"lateral":true,"source_floor_proof":true,"v1_snapshot_compatibility":true}))
    if not _check(_pvf04_ranked_test(),"PVF04 all actual leader/Boss source profiles, action schedules and snapshot replay"):
        return
    if not _check(preload("res://tests/simulation/pvf05_tactical_fixture.gd").run(),"PVF05 finite tactical dodge, HOLD, packet geometry and snapshot replay"):
        return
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
    if not _ordinary_runtime_acceptance():
        return
    quit(0)

# Isolated fixture only: over-level real V2 recruits exercise actual finite
# encounter admission, combat, loot and SaveService. This is NOT an earned
# progression, difficulty-balance or drop-rate measurement.
func _finite_loot_totals(state: SimulationState) -> Dictionary:
    var totals: Dictionary = state.sect.warehouse_resources.duplicate(true)
    for actor in state.disciples.values():
        for item in actor.merchant_goods:
            totals[str(item)] = int(totals.get(str(item),0))+int(actor.merchant_goods[item])
    return totals

func _finite_loot_delta(before: Dictionary,after: Dictionary) -> Dictionary:
    var result: Dictionary = {}
    var keys: Dictionary = before.duplicate()
    keys.merge(after,true)
    for item in keys:
        var amount := int(after.get(item,0))-int(before.get(item,0))
        if amount != 0:
            result[str(item)] = amount
    return result

func _ordinary_runtime_acceptance() -> bool:
    var state := P37Factory.create_state(3031251)
    var economy := EconomySystem.new()
    economy.enable_v1(state)
    economy.configure_v1(state,"r24_funded_jobs",true)
    state.sect.equipment_enabled = true
    state.sect.v2_pve_enabled = true
    state.sect.disciple_v2_birth_enabled = true
    state.sect.v2_training_enabled = true
    state.sect.v2_training_rules = DiscipleTrainingContentV2.canonical_rules()
    state.sect.disciple_capacity = state.disciples.size()+2
    if not _check(R24EarnedGear.enabled(state),"ordinary earned equipment gate"):
        return false
    var party: Array = []
    for seed in [303811,303812]:
        var candidate := DiscipleGeneratorOpenPoints.new().generate_candidate(state,DiscipleGeneratorV2.SOURCE_ORDINARY,seed)
        state.recruitment_candidates[candidate.id] = candidate
        var accepted := RecruitmentSystem.new().accept_candidate(state,candidate.id)
        if not _check(bool(accepted.get("ok",false)),"ordinary fixture real recruit"):
            return false
        var actor: DiscipleState = state.disciples[candidate.id]
        # Same isolated realm-fixture pattern as r24_economy_closure_test.
        actor.v2_realm_progress["cultivation"]["realm"] = 15
        actor.v2_realm_progress["body"]["realm"] = 15
        DiscipleRealmProgressV2.sync_live_hp(actor)
        actor.hp = actor.max_hp
        actor.work_group_id = &""
        actor.worksite_building_id = &""
        actor.current_action = &"EVALUATE"
        party.append({"disciple_id":str(actor.id),"party_id":"qa-ordinary","role":"frontline",
            "position":Vector2(8.0+0.3*party.size(),9.0)})
    state.sect.workforce_event_count += 1
    var routes: Array[String] = ["thanh_truc_lam","bach_thach_khe","hac_phong_coc"]
    for realm in range(2,11):
        routes.append("hunt_r%02d"%realm)
    var receipts: Array = []
    var all_species: Dictionary = {}
    var total_gear := 0
    var r2_gear := 0
    var material_routes := 0
    var starting_items := _finite_loot_totals(state)
    for region in routes:
        if not _check(bool(HuntingMapV2.choose_level(state,region,1).get("ok",false)),region+" choose real route"):
            return false
        # Seed selection is solely a deterministic QA coverage fixture. Select
        # one ordinary roster before admission; no production RNG retry.
        var selected: Dictionary = {}
        var battle_seed := 0
        for seed in range(817,1817):
            var probe := HuntingMapV2.spawn(region,1,"qa-preview",seed,true)
            if not bool(probe.get("ok",false)) or bool(probe.get("has_boss",false)) or int(probe.get("elite_count",0)) != 0:
                continue
            if region.begins_with("hunt_r") and region != "hunt_r02" and HuntingMapV2.preview_reward(probe).is_empty():
                continue
            selected = probe
            battle_seed = seed
            break
        if not _check(not selected.is_empty(),region+" ordinary coverage seed"):
            return false
        var encounter := "qa-ordinary-"+region
        if region == "hunt_r02":
            # Cover the existing 0.5% normal equipment branch without
            # changing odds, granting an item, or rerolling a played fight.
            var found := false
            for attempt in range(4096):
                var identity := "qa-ordinary-r02-%d"%attempt
                var plan := R24EarnedGear.plan_equipment_loot(state,region,selected["monsters"],"finite:"+identity)
                if bool(plan.get("ok",false)) and not plan.get("gear",{}).is_empty():
                    encounter = identity
                    found = true
                    break
            if not _check(found,"R02 existing ordinary gear coverage identity"):
                return false
        var session := HuntingPveRunV2.new()
        var begun := session.begin(state,region,encounter,battle_seed,party)
        if not _check(bool(begun.get("ok",false)),region+" actual begin "+str(begun)):
            return false
        var frame_source := HuntingMapV2.spawn(region,int(session.spawn_data["level"]),encounter,battle_seed,false)
        var frame_adapter = preload("res://src/simulation/combat/pve_foundation_v1.gd")
        if not _check(bool(frame_source.get("ok",false)) and frame_source["monsters"].size() == session.spawn_data["monsters"].size(),region+" PVF02 native roster retained"):
            return false
        for raw_mob in frame_source["monsters"]:
            var actual: Dictionary = session.battle.actors.get(str(raw_mob["id"]),{})
            if not _check(actual.has("pvf01_life") and frame_adapter.matches_source(actual,raw_mob,battle_seed),region+" PVF02 actual admitted actor source proof"):
                return false
        # One isolated in-progress session restore exercises the real finite
        # admission/identity validator before any rewards are claimed.
        if region == "hunt_r02":
            var restored := HuntingPveRunV2.restore_state(state,session.save_state())
            if not _check(bool(restored.get("ok",false)),region+" PVF02 finite restore "+str(restored.get("reason",""))):
                return false
            var restored_session: HuntingPveRunV2 = restored["session"]
            for raw_mob in frame_source["monsters"]:
                var actual_id := str(raw_mob["id"])
                var before_life: Dictionary = session.battle.actors[actual_id]["pvf01_life"]
                if not _check(restored_session.battle.actors[actual_id].get("pvf01_life",{}) == before_life,region+" PVF02 no reroll on restore"):
                    return false
        for mob in session.spawn_data["monsters"]:
            if not _check(str(mob["tier"]) == "normal",region+" no Boss/Elite fixture"):
                return false
            all_species[str(mob["species_id"])] = true
        var before := _finite_loot_totals(state)
        var before_gear := state.sect.equipment_items.duplicate(true)
        var before_cash := state.sect.spirit_stones
        var unfinished := session.claim()
        if not _check(not bool(unfinished.get("ok",false)) and before == _finite_loot_totals(state),region+" reject unfinished"):
            return false
        # Negative-only fixture: a fake terminal flag is not proof of HP0.
        var old_outcome := session.battle.outcome
        session.battle.active = false
        session.battle.outcome = "win"
        var forged := HuntingMapV2.claim_reward(state,session.spawn_data,session.battle)
        session.battle.active = true
        session.battle.outcome = old_outcome
        if not _check(not bool(forged.get("ok",false)) and before == _finite_loot_totals(state) and before_gear == state.sect.equipment_items and before_cash == state.sect.spirit_stones and not state.sect.v2_pve_reward_claims.has(encounter),region+" reject forged win "+str(forged)):
            return false
        var finished := session.finish(1200)
        if not _check(bool(finished.get("ok",false)) and session.battle.outcome == "win",region+" actual combat not won "+str(finished)):
            return false
        var expected := HuntingMapV2.preview_reward(session.spawn_data)
        var guaranteed := HuntingMapV2.preview_body_guarantee(state,session.spawn_data)
        for item in guaranteed:
            expected[item] = int(expected.get(item,0))+int(guaranteed[item])
        var expected_gear := R24EarnedGear.plan_equipment_loot(state,region,session.spawn_data["monsters"],"finite:"+encounter)
        if not _check(bool(expected_gear.get("ok",false)),region+" gear plan"):
            return false
        before = _finite_loot_totals(state)
        before_gear = state.sect.equipment_items.duplicate(true)
        var claimed := session.claim()
        if not _check(bool(claimed.get("ok",false)) and claimed["items"] == expected and _finite_loot_delta(before,_finite_loot_totals(state)) == expected,region+" real material delivery "+str(claimed)):
            return false
        var gear_ids: Array = claimed.get("equipment_ids",[]).duplicate()
        gear_ids.sort()
        var expected_ids: Array = expected_gear.get("gear",{}).keys()
        expected_ids.sort()
        if not _check(gear_ids == expected_ids and state.sect.equipment_items.size() == before_gear.size()+gear_ids.size(),region+" real equipment delivery"):
            return false
        var source_realm := int(session.spawn_data["monsters"][0]["realm_index"])
        for id in gear_ids:
            var item: Dictionary = state.sect.equipment_items[id]
            if not _check(R24EarnedGear.valid_item(item) and int(R24EarnedGear.definition(str(item["recipe_id"]))["realm"]) == source_realm and str(item.get("r24_source_kind","")) == "loot",region+" exact gear provenance"):
                return false
        if region == "hunt_r02":
            r2_gear = gear_ids.size()
            if not _check(r2_gear > 0 and expected.is_empty(),"R02 actual gear without invented materials"):
                return false
        if not expected.is_empty():
            material_routes += 1
        total_gear += gear_ids.size()
        var after := _finite_loot_totals(state)
        var gear_after := state.sect.equipment_items.duplicate(true)
        var cash_after := state.sect.spirit_stones
        var replay := session.claim()
        if not _check(not bool(replay.get("ok",false)) and after == _finite_loot_totals(state) and gear_after == state.sect.equipment_items and cash_after == state.sect.spirit_stones and bool(state.sect.v2_pve_reward_claims.get(encounter,false)),region+" replay invariant"):
            return false
        var receipt: Dictionary = state.sect.v2_pve_settlement_receipts.get(encounter,{})
        if not _check(bool(receipt.get("reward_claimed",false)) and receipt.get("items",{}) == expected,region+" terminal claim receipt"):
            return false
        receipts.append({"region":region,"encounter":encounter,"seed":battle_seed,"species":session.spawn_data["monsters"].map(func(m):return str(m["species_id"])),"items":expected,"equipment_ids":gear_ids})
    var save_path := "user://qa_pve_ordinary_contract_%d.json"%OS.get_process_id()
    var saves := SaveService.new()
    var error := saves.save_to_path(state,save_path)
    var loaded: SimulationState = saves.load_from_path(save_path) if error == OK else null
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(save_path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+suffix))
    if not _check(loaded != null and R24EarnedGear.persisted_values_match(_finite_loot_totals(state),_finite_loot_totals(loaded)) and R24EarnedGear.persisted_values_match(state.sect.equipment_items,loaded.sect.equipment_items) and R24EarnedGear.persisted_values_match(state.sect.v2_pve_reward_claims,loaded.sect.v2_pve_reward_claims),"ordinary finite isolated Save roundtrip"):
        return false
    var body_gate_realms: Array = []
    for realm in range(1,30):
        var recipe := DiscipleBodyGateContentV2.recipe(realm)
        if str(recipe.get("main_id","")) == "linh_tuy" or str(recipe.get("aux_id","")) == "linh_tuy" or str(recipe.get("seal_id","")) == "linh_tuy":
            body_gate_realms.append(realm)
    if not _check(not body_gate_realms.is_empty(),"Linh Tuy actual body gate consumer"):
        return false
    print("PVE_ORDINARY_RUNTIME_FIXTURE_PASS "+JSON.stringify({"checks":checks,"regions":receipts.size(),"actual_wins":receipts.size(),"material_routes":material_routes,"distinct_species":all_species.keys(),"r2_equipment":r2_gear,"equipment_count":total_gear,"material_delta":_finite_loot_delta(starting_items,_finite_loot_totals(loaded)),"linh_tuy_body_gate_realms":body_gate_realms,"isolated_save_reload":true,"earned_progression":false,"receipts":receipts}))
    return true

# Actual battle fixture: four legal targets inside Hac Lang's authored line.
# Timers only isolate the action; no fabricated production HP/loot.
func _pvf02_runtime_signature_test() -> bool:
    var pvf = preload("res://src/simulation/combat/pve_foundation_v1.gd")
    var source := MonsterCatalogueV2.create_actor("hac_lang",1,1,"pvf02_line/mob_00")
    source["id"] = "mob_00"
    source["position"] = Vector2(9.5,9.0)
    var raw := source.duplicate(true)
    if not pvf.prepare_new_life(source,42,0):
        return false
    var party: Array = []
    for i in range(4):
        var stats: Dictionary = CombatStatsV2.derive(2,1,2,1,0.0)["stats"]
        party.append({"id":"hunter_%d"%i,"party_id":"fixture","role":"ranged","position":Vector2(10.5+i,9.0),"basic_range":6.0,"stats":stats,"hp":stats["max_hp"]})
    var battle := MapBattleV2.new(42)
    if not bool(battle.setup("pvf02_line",party,[source]).get("ok",false)):
        return false
    var actor: Dictionary = battle.actors["mob_00"]
    if not pvf.matches_source(actor,raw,42):
        return false
    var corrupted: Dictionary = actor.duplicate(true)
    corrupted["stats"]["attack"] = float(corrupted["stats"]["attack"])*2.0
    if pvf.matches_source(corrupted,raw,42):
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


# PVF03 scoped fixtures use the actual native actors, scheduler and HP
# settlement. Delayed player actions isolate the monster signature; target
# relocation is a negative-only contact stimulus, never a player Save grant.
func _pvf03_floor_test() -> bool:
    var pvf = preload("res://src/simulation/combat/pve_foundation_v1.gd")
    var actions: Dictionary = pvf.load_actions()
    if actions.size() != 37:
        return false
    for spec in actions.values():
        if not bool(spec.get("enabled",false)):
            return false
    for anchor in [1,5,10]:
        var seen := {}
        for seed in range(256):
            var chosen: int = pvf.floor_for(seed,"floor_fixture",0,"truc_thu",anchor,"thanh_truc_lam")
            if chosen < clampi(anchor-1,1,8) or chosen > clampi(anchor+1,3,10):
                return false
            seen[chosen] = true
            if pvf.floor_for(seed,"fallback",0,"vo_tuong_yeu_long",4,"hunt_r30") != 4:
                return false
        if seen.size() != 3:
            return false
    var source := MonsterCatalogueV2.create_actor("truc_thu",1,1,"pvf03_floor/mob_00")
    source["id"] = "mob_00"
    source["region_id"] = "thanh_truc_lam"
    source["position"] = Vector2(8.5,8.5)
    var life_floors := {}
    for seed in range(32):
        var raw: Dictionary = source.duplicate(true)
        if not pvf.prepare_new_life(raw,seed,0):
            return false
        var life: Dictionary = raw["pvf01_life"]
        var actor := {"id":raw["id"],"side":"monster","species_id":raw["species_id"],"tier":raw["tier"],
            "stats":raw["stats"].duplicate(true),"max_hp":float(raw["stats"]["max_hp"]),"primary_element":raw["primary_element"],"move_speed":2.2}
        pvf.bind_actor(actor,raw)
        if not pvf.matches_source(actor,source,seed) or int(raw["floor_index"]) != 1 or int(actor["combat_level"]) != int(life["floor"]):
            return false
        life_floors[life["floor"]] = true
        var tampered: Dictionary = actor.duplicate(true)
        tampered["pvf01_life"]["floor"] = 10
        if pvf.matches_source(tampered,source,seed):
            return false
    if life_floors.size() < 2:
        return false
    # Reconstruct the exact prior V1 metadata and raw-round rule, then
    # execute actual SnapshotV2 save/load without retroactive level roll.
    var prior: Dictionary = source.duplicate(true)
    if not pvf.prepare_new_life(prior,42,0):
        return false
    var old: Dictionary = prior["pvf01_life"]
    var preview: Dictionary = pvf.preview_individual(pvf.load_registry(),source,42,0)
    old["version"] = 1
    old["floor"] = 1
    for field in ["source_floor","source_region","level"]:
        old.erase(field)
    prior["stats"] = preview["candidate_stats"].duplicate(true)
    prior["hp"] = float(prior["stats"]["max_hp"])
    for channel in pvf.CORE:
        old["core_factors"][channel] = float(prior["stats"][channel])/float(source["stats"][channel])
    var stats: Dictionary = CombatStatsV2.derive(2,1,2,1,0.0)["stats"]
    var party := [{"id":"hunter","party_id":"fixture","role":"ranged","position":Vector2(12.5,8.5),
        "basic_range":9.0,"stats":stats,"hp":stats["max_hp"]}]
    var battle := MapBattleV2.new(42)
    if not bool(battle.setup("pvf03_floor",party,[prior]).get("ok",false)):
        return false
    var loaded := MapBattleSnapshotV2.load(MapBattleSnapshotV2.save(battle))
    if not bool(loaded.get("ok",false)):
        return false
    var replay: MapBattleV2 = loaded["battle"]
    return replay.actors["mob_00"]["pvf01_life"] == old and pvf.matches_source(replay.actors["mob_00"],source,42)

func _pvf03_fixture(species: String, realm: int, target_at: Vector2 = Vector2(13.0,9.0), world: bool = false) -> Dictionary:
    var pvf = preload("res://src/simulation/combat/pve_foundation_v1.gd")
    var encounter := "pvf03_"+species
    var source := MonsterCatalogueV2.create_r24_actor(species,1,encounter+"/mob_00")
    if not bool(source.get("ok",false)):
        return {}
    source["id"] = encounter+"/mob_00" if world else "mob_00"
    source["position"] = Vector2(8.5,9.0) if not world else Vector2(4.5,5.5)
    var actor_id := str(source["id"])
    if world:
        source["spawn_slot_id"] = "C01:S01"
        source["slot_generation"] = 1
    if not pvf.prepare_new_life(source,42,1 if world else 0):
        return {}
    var stats: Dictionary = CombatStatsV2.derive(realm+1,1,realm+1,1,0.0)["stats"]
    var party := [{"id":"hunter","party_id":"fixture","role":"ranged","position":target_at,
        "basic_range":9.0,"stats":stats,"hp":stats["max_hp"]}]
    var battle := MapBattleV2.new(42)
    var ready := {}
    if world:
        var blocked := PackedByteArray()
        blocked.resize(12*12)
        blocked[5*12+6] = 1
        ready = battle.setup_open_world(encounter,party,[source],{"bounds":Rect2(Vector2.ZERO,Vector2(12,12)),
            "navigation":{"width":12,"height":12,"blocked":blocked,
            "source_blob_sha":"0123456789abcdef0123456789abcdef01234567","source_map":"synthetic_pvf03_terrain"},"auto_hunt":true})
    else:
        ready = battle.setup(encounter,party,[source])
    if not bool(ready.get("ok",false)):
        push_error("PVF03 fixture setup "+str(ready))
        return {}
    var caster: Dictionary = battle.actors[actor_id]
    caster["next_basic"] = 20.0
    caster["next_skill"] = 0.0
    battle.actors["hunter"]["next_basic"] = 20.0
    battle.actors["hunter"]["next_skill"] = 20.0
    return {"battle":battle,"caster_id":actor_id}

func _pvf03_wait_launch(battle: MapBattleV2) -> bool:
    for i in range(16):
        if not bool(battle.step().get("ok",false)):
            return false
        if battle.pending_casts.size() == 1 and bool(battle.pending_casts[0].get("pvf03_flight",false)):
            return true
    return false

func _pvf03_event_count(battle: MapBattleV2, kind: String, skill_id: String) -> int:
    var total := 0
    for event in battle.events:
        if str(event.get("type","")) == kind and str(event.get("skill_id","")) == skill_id:
            total += 1
    return total

func _pvf03_projectile_test(species: String, realm: int, heal: bool) -> bool:
    var fixture := _pvf03_fixture(species,realm)
    if fixture.is_empty():
        return false
    var battle: MapBattleV2 = fixture["battle"]
    var id := str(fixture["caster_id"])
    var caster: Dictionary = battle.actors[id]
    var skill_id := "tmb.monster.skill."+species+".signature"
    if heal:
        caster["hp"] = float(caster["max_hp"])*0.5
    var before := float(battle.actors["hunter"]["hp"])
    var before_caster := float(caster["hp"])
    if not _pvf03_wait_launch(battle) or float(battle.actors["hunter"]["hp"]) != before or _pvf03_event_count(battle,"skill_hit",skill_id) != 0:
        return false
    var launch_at := battle.now
    var flight: Dictionary = battle.pending_casts[0]
    var distance := float(flight["flight_distance"])
    var speed: float = float(caster["pvf01_life"]["signature"]["projectile_speed"])
    if distance <= 4.0 or not is_equal_approx(speed,8.5 if heal else 8.0):
        return false
    # One real elapsed step, still in flight; no hit before arrival.
    if not bool(battle.step().get("ok",false)) or battle.pending_casts.size() != 1 or float(battle.actors["hunter"]["hp"]) != before:
        return false
    var moved: Dictionary = battle.pending_casts[0]
    if not is_equal_approx(float(moved["flight_traveled"]),speed*MapBattleV2.STEP_SECONDS):
        return false
    var loaded := MapBattleSnapshotV2.load(MapBattleSnapshotV2.save(battle))
    if not bool(loaded.get("ok",false)):
        push_error("PVF03 flight Save "+str(loaded))
        return false
    var replay: MapBattleV2 = loaded["battle"]
    if replay.pending_casts != battle.pending_casts:
        return false
    for i in range(12):
        if battle.pending_casts.is_empty():
            break
        battle.step()
        replay.step()
    var after := float(battle.actors["hunter"]["hp"])
    var loss := before-after
    if not battle.pending_casts.is_empty() or not replay.pending_casts.is_empty() or loss <= 0.0 or battle.now <= launch_at or _pvf03_event_count(battle,"projectile_impact",skill_id) != 1 or _pvf03_event_count(battle,"skill_hit",skill_id) != 1:
        return false
    if not is_equal_approx(after,float(replay.actors["hunter"]["hp"])) or not is_equal_approx(float(caster["hp"]),float(replay.actors[id]["hp"])):
        return false
    if heal and not is_equal_approx(float(caster["hp"])-before_caster,minf(loss*0.25,float(caster["max_hp"])-before_caster)):
        return false
    print("PVF03_PROJECTILE_PASS "+JSON.stringify({"species":species,"speed":speed,"elapsed":battle.now-launch_at,"actual_hp_loss":loss,"mid_flight_replay":true,"heal":float(caster["hp"])-before_caster}))
    return true

func _pvf03_miss_test() -> bool:
    var fixture := _pvf03_fixture("bich_thuy_xa",2)
    if fixture.is_empty():
        return false
    var battle: MapBattleV2 = fixture["battle"]
    var before := float(battle.actors["hunter"]["hp"])
    if not _pvf03_wait_launch(battle):
        return false
    battle.actors["hunter"]["position"] = Vector2(13.0,13.0)
    for i in range(12):
        if battle.pending_casts.is_empty():
            break
        battle.step()
    var skill_id := "tmb.monster.skill.bich_thuy_xa.signature"
    return battle.pending_casts.is_empty() and float(battle.actors["hunter"]["hp"]) == before and _pvf03_event_count(battle,"projectile_miss",skill_id) == 1 and _pvf03_event_count(battle,"skill_hit",skill_id) == 0

func _pvf03_terrain_test() -> bool:
    var fixture := _pvf03_fixture("bich_thuy_xa",2,Vector2(4.5,3.5),true)
    if fixture.is_empty():
        return false
    var battle: MapBattleV2 = fixture["battle"]
    var before := float(battle.actors["hunter"]["hp"])
    if not bool(battle.step().get("ok",false)) or battle.pending_casts.size() != 1:
        return false
    # Move the same intended target behind a real blocked navigation cell
    # during windup; the launched straight flight must hit terrain.
    battle.actors["hunter"]["position"] = Vector2(7.5,5.5)
    if not _pvf03_wait_launch(battle):
        return false
    for i in range(12):
        if battle.pending_casts.is_empty():
            break
        battle.step()
    var wall_miss := false
    for event in battle.events:
        if str(event.get("type","")) == "projectile_miss" and str(event.get("reason","")) == "terrain":
            wall_miss = true
    return wall_miss and battle.pending_casts.is_empty() and float(battle.actors["hunter"]["hp"]) == before

func _pvf03_lateral_test() -> bool:
    var fixture := _pvf03_fixture("u_minh_mieu",11,Vector2(11.0,9.0))
    if fixture.is_empty():
        return false
    var battle: MapBattleV2 = fixture["battle"]
    var id := str(fixture["caster_id"])
    var before: Vector2 = battle.actors[id]["position"]
    var target_hp := float(battle.actors["hunter"]["hp"])
    if not bool(battle.step().get("ok",false)) or battle.pending_casts.size() != 1:
        return false
    for i in range(12):
        if battle.pending_casts.is_empty():
            break
        battle.step()
    var after: Vector2 = battle.actors[id]["position"]
    var skill_id := "tmb.monster.skill.u_minh_mieu.signature"
    if not is_equal_approx(after.x,before.x) or not is_equal_approx(absf(after.y-before.y),2.0) or float(battle.actors["hunter"]["hp"]) >= target_hp or _pvf03_event_count(battle,"skill_hit",skill_id) != 1:
        return false
    var rooted_fixture := _pvf03_fixture("u_minh_mieu",11,Vector2(11.0,9.0))
    if rooted_fixture.is_empty():
        return false
    var rooted: MapBattleV2 = rooted_fixture["battle"]
    var rooted_actor: Dictionary = rooted.actors[str(rooted_fixture["caster_id"])]
    rooted_actor["pvf01_effects"] = {"root":{"amount":0.0,"until":10.0,"caster":"hunter"}}
    var rooted_hp := float(rooted.actors["hunter"]["hp"])
    if not bool(rooted.step().get("ok",false)) or rooted.pending_casts.size() != 1:
        return false
    for i in range(12):
        if rooted.pending_casts.is_empty():
            break
        rooted.step()
    return rooted_actor["position"] == before and float(rooted.actors["hunter"]["hp"]) == rooted_hp and _pvf03_event_count(rooted,"skill_hit",skill_id) == 0


# PVF04: actual source constructors + native MapBattleV2 scheduler. Timers
# and high target HP isolate each action; no earned progression/reward claim.
func _pvf04_fixture(profile: Dictionary, skill: Dictionary) -> Dictionary:
    var ranked = preload("res://src/simulation/combat/pve_ranked_actions_v1.gd")
    var id := str(profile["id"])
    var region := id.split("/")[0] if str(profile["kind"]) == "local_leader" else str(V63HumanSkillCombatSystem.R24_NAMED_BOSS_ROUTES[id]["region"])
    var encounter := "pvf04_"+str(profile["species"])
    var source := HuntingMapV2.spawn(region,5,encounter,42,str(profile["kind"]) == "local_leader")
    if not bool(source.get("ok",false)):
        return {}
    if str(profile["kind"]) == "named_boss":
        var installed := V63HumanSkillCombatSystem.install_boss_spawn(source,id,true,true)
        if not bool(installed.get("ok",false)):
            push_error("PVF04 source "+id+" "+str(installed))
            return {}
        source = installed["spawn_data"]
    var leader: Dictionary = source["monsters"][0].duplicate(true)
    if ranked.identity(leader) != id:
        return {}
    leader["position"] = Vector2(10.0,9.0)
    var ally: Dictionary = source["monsters"][1].duplicate(true)
    if bool(skill.get("same_species",false)):
        ally = MonsterCatalogueV2.create_actor("hac_lang",1,1,encounter+"/mob_01")
        ally["id"] = "mob_01"
    ally["position"] = Vector2(9.0,9.0)
    # Fixture-only injury: legal living ally, never a spawned HP0 actor.
    ally["hp"] = float(ally["stats"]["max_hp"])*0.4
    var realm := mini(30,int(profile["realm"])+2)
    var stats: Dictionary = CombatStatsV2.derive(realm,1,realm,1,0.0)["stats"]
    # This is deliberately not an earned power/balance test. Only the
    # intended fixture defenders' HP changes; exact boss core stays native.
    stats["max_hp"] = float(stats["max_hp"])*100.0
    var party: Array = []
    for i in range(4):
        var at := Vector2(11.4+float(i)*0.4,9.0)
        party.append({"id":"hunter_%d"%i,"party_id":"fixture","role":"ranged","position":at,"basic_range":9.0,"stats":stats.duplicate(true),"hp":stats["max_hp"],"hunt_policy":"hold"})
    var battle := MapBattleV2.new(42)
    if not bool(battle.setup(encounter,party,[leader,ally]).get("ok",false)):
        return {}
    var caster: Dictionary = battle.actors[str(leader["id"])]
    if not ranked.bind(caster):
        return {}
    if caster["stats"] != leader["stats"]:
        return {}
    caster["hp"] = float(caster["max_hp"])*0.3
    # Fixture starts below the candidate threshold; only a real positive
    # native damage packet may latch the phase. No direct observe call.
    var loss: float = battle._deal_direct(battle.actors["hunter_0"],caster,0.001,"basic",false,"",false)
    if loss <= 0.0 or float(caster["hp"]) <= 0.0:
        push_error("PVF04 actual phase damage "+id)
        return {}
    if str(profile["kind"]) == "named_boss":
        if int(caster["v63_boss_phase"]) != 3:
            return {}
    elif not bool(caster["pvf04_phase_pending"]):
        return {}
    for actor in battle.actors.values():
        actor["next_basic"] = 90.0
        actor["next_skill"] = 90.0
    caster["next_skill"] = 0.0
    # Actual ready/legal target including the fixture's self, injured ally,
    # and explicit cleanse test stimulus. This is not a manufactured skill.
    if str(skill["effect"]) == "cleanse":
        caster["pvf01_effects"] = {"slow":{"amount":0.2,"until":12.0,"caster":"hunter_0"},"mark":{"amount":0.1,"until":12.0,"caster":"hunter_0"}}
    var selected: Dictionary = ranked.legal_target(battle,caster,skill)
    if selected.is_empty():
        push_error("PVF04 no legal fixture target "+id+" "+str(skill["id"]))
        return {}
    return {"battle":battle,"caster_id":str(leader["id"]),"target_id":str(selected["id"]),"ally_id":str(ally["id"])}

func _pvf04_ranked_test() -> bool:
    var ranked = preload("res://src/simulation/combat/pve_ranked_actions_v1.gd")
    var db: Dictionary = ranked.registry()
    if db.size() != 34:
        return false
    var profiles := 0
    var leader_count := 0
    var boss_count := 0
    var actions := 0
    var scheduled_packets := 0
    var replays := 0
    var protected_actions := 0
    var utility_actions := 0
    for profile in db.values():
        profiles += 1
        var local := str(profile["kind"]) == "local_leader"
        if local:
            leader_count += 1
        else:
            boss_count += 1
            var exact := V63HumanSkillCombatSystem.boss_skill_definitions(str(profile["id"]))
            if exact.size() != profile["actions"].size():
                return false
            for key in profile["actions"]:
                if not exact.has(key):
                    return false
        for spec in profile["actions"].values():
            var fixture := _pvf04_fixture(profile,spec)
            if fixture.is_empty():
                push_error("PVF04 source fixture "+str(spec["id"]))
                return false
            var battle: MapBattleV2 = fixture["battle"]
            var id := str(fixture["caster_id"])
            var caster: Dictionary = battle.actors[id]
            var ally: Dictionary = battle.actors[str(fixture["ally_id"])]
            var hp_before := float(caster["hp"])
            var ally_before := float(ally["hp"])
            var defender_hp := float(battle.actors["hunter_0"]["hp"])
            var skill_id := str(spec["id"])
            # All other authored skills temporarily on cooldown; the
            # selected skill must be committed by the actual AI step.
            for action_id in profile["actions"]:
                if str(action_id) != skill_id:
                    caster["pvf04_ready"][action_id] = 90.0
            if not bool(battle.step().get("ok",false)) or battle.pending_casts.size() != 1 or str(battle.pending_casts[0].get("skill_id","")) != skill_id:
                push_error("PVF04 AI admission "+skill_id)
                return false
            var saved := MapBattleSnapshotV2.save(battle)
            var restored := MapBattleSnapshotV2.load(saved)
            if not bool(restored.get("ok",false)):
                push_error("PVF04 snapshot "+skill_id+" "+str(restored.get("reason","")))
                return false
            var replay: MapBattleV2 = restored["battle"]
            # The saved timers and chosen pending action must replay.
            for i in range(40):
                if battle.pending_casts.is_empty():
                    break
                if not bool(battle.step().get("ok",false)) or not bool(replay.step().get("ok",false)):
                    push_error("PVF04 battle step "+skill_id)
                    return false
            if not battle.pending_casts.is_empty() or not replay.pending_casts.is_empty():
                push_error("PVF04 schedule did not end "+skill_id)
                return false
            var releases := _pvf03_event_count(battle,"skill_release",skill_id)
            if releases != spec["offsets"].size():
                push_error("PVF04 release count "+skill_id+" "+str(releases))
                return false
            if float(spec["ratio"]) > 0.0 and _pvf03_event_count(battle,"skill_hit",skill_id) <= 0:
                push_error("PVF04 expected actual HP loss "+skill_id+" "+str(defender_hp))
                return false
            for actor_id in battle.actors:
                if not is_equal_approx(float(battle.actors[actor_id]["hp"]),float(replay.actors[actor_id]["hp"])):
                    push_error("PVF04 HP replay "+skill_id)
                    return false
            if bool(spec.get("once",false)) and not caster["pvf04_once"].has(skill_id):
                return false
            if float(spec["ratio"]) == 0.0:
                utility_actions += 1
                match str(spec["effect"]):
                    "shield":
                        if float(caster.get("v63_capacity_shield_remaining",0.0)) <= 0.0:
                            return false
                    "heal_self","heal_slow":
                        if float(caster["hp"]) <= hp_before:
                            return false
                    "heal_allies":
                        if float(ally["hp"]) <= ally_before:
                            return false
                    "cleanse":
                        if not caster.get("pvf01_effects",{}).is_empty():
                            return false
                    "attack_buff":
                        if float(ally.get("pvf01_effects",{}).get("attack_buff",{}).get("amount",0.0)) <= 0.0:
                            return false
            if int(spec.get("break_points",0)) > 0:
                if not _pvf04_break_test(profile,spec):
                    push_error("PVF04 break pressure "+skill_id)
                    return false
                protected_actions += 1
            actions += 1
            scheduled_packets += releases
            replays += 1
    if profiles != 34 or leader_count != 25 or boss_count != 9 or actions != 88:
        return false
    print("PVF04_RANKED_ACTIONS_PASS "+JSON.stringify({"profiles":profiles,"leaders":leader_count,"named_bosses":boss_count,"actions":actions,"scheduled_packets":scheduled_packets,"snapshot_replays":replays,"protected_windups":protected_actions,"break_cancel_replays":protected_actions,"native_ai_commits":actions,"native_damage_phase_latches":actions,"utility_actions":utility_actions,"earned_progression":false,"fixture_only":true}))
    return true


# Actual normalized status producer -> _event -> ranked pending cast. This
# isolates the protected-window contract, NOT a full earned-school build.
func _pvf04_break_test(profile: Dictionary, skill: Dictionary) -> bool:
    var pvf = preload("res://src/simulation/combat/pve_foundation_v1.gd")
    var fixture := _pvf04_fixture(profile,skill)
    if fixture.is_empty():
        return false
    var battle: MapBattleV2 = fixture["battle"]
    var id := str(fixture["caster_id"])
    var skill_id := str(skill["id"])
    var boss: Dictionary = battle.actors[id]
    for action_id in profile["actions"]:
        if str(action_id) != skill_id:
            boss["pvf04_ready"][action_id] = 90.0
    if not bool(battle.step().get("ok",false)) or battle.pending_casts.size() != 1 or str(battle.pending_casts[0].get("skill_id","")) != skill_id:
        return false
    var cast: Dictionary = battle.pending_casts[0]
    var hunter: Dictionary = battle.actors["hunter_0"]
    hunter["stats"]["effect_hit"] = 2.0
    var pulse := {"id":"fixture.control","amount":0.2,"duration":2.0,"chance":1.0,"element":"water","pvf04_root":"fixture/root0"}
    pvf.apply_effect(battle,hunter,boss,pulse,"slow")
    pvf.apply_effect(battle,hunter,boss,pulse,"slow")
    if int(cast["break_score"]) != 10:
        return false
    pulse["amount"] = 0.0
    pvf.apply_effect(battle,hunter,boss,pulse,"root")
    if int(cast["break_score"]) != 25:
        return false
    # Unproven and non-control roots must not accrue pressure.
    battle._event("hit",{"caster":"hunter_0","target":id,"cast_id":"fixture/no_control","damage":1.0})
    battle._event("status_applied",{"caster":"hunter_0","target":id,"status":"stun"})
    if int(cast["break_score"]) != 25:
        return false
    var required := int(skill["break_points"])
    for i in range(1,ceili(float(required)/25.0)):
        pulse["pvf04_root"] = "fixture/root%d"%i
        pvf.apply_effect(battle,hunter,boss,pulse,"root")
    if not bool(cast["cancelled"]) or int(cast["break_score"]) != required or int(cast["break_roots"].size()) != ceili(float(required)/25.0):
        return false
    var restored := MapBattleSnapshotV2.load(MapBattleSnapshotV2.save(battle))
    if not bool(restored.get("ok",false)):
        push_error("PVF04 break snapshot "+skill_id+" "+str(restored.get("reason","")))
        return false
    var replay: MapBattleV2 = restored["battle"]
    if not bool(battle.step().get("ok",false)) or not bool(replay.step().get("ok",false)):
        return false
    if not battle.pending_casts.is_empty() or not replay.pending_casts.is_empty():
        return false
    if _pvf03_event_count(battle,"skill_release",skill_id) != 0 or _pvf03_event_count(replay,"skill_release",skill_id) != 0 or _pvf03_event_count(battle,"skill_cancel",skill_id) != 1 or _pvf03_event_count(replay,"skill_cancel",skill_id) != 1:
        return false
    return float(boss["pvf04_stagger_until"]) > battle.now and is_equal_approx(float(boss["pvf04_stagger_until"]),float(replay.actors[id]["pvf04_stagger_until"]))
