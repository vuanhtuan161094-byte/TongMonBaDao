extends SceneTree
const Progression = preload("res://src/simulation/combat/sword_v4_g1_progression.gd")
const F08 = preload("res://src/simulation/combat/sword_v4_f08_contact_kernel.gd")
const BASIC := "tmb.skill.sword.basic.human"
var checks := 0
var failures := 0
func _initialize() -> void:
    call_deferred("_run")
func _expect(ok: bool, why: String) -> void:
    checks += 1
    if not ok:
        failures += 1
        push_error("SWORD_V4_G1_FAIL "+why)

func _actor(id: String, side: String, position: Vector2) -> Dictionary:
    var resistances: Dictionary = {}
    for element in CombatStatsV2.ELEMENTS:
        resistances[element] = 0.0
    return {"id":id,"side":side,"role":"melee","position":position,
        "hp":2000.0,"max_hp":2000.0,"range":1.8,"move_speed":2.0,
        "stats":{"attack":40.0,"defense":0.0,"damage_reduction":0.0,"crit_chance":0.0,"crit_damage":1.5,"crit_resistance":0.0,"defense_penetration":0.0,"lifesteal":0.0,"lifesteal_reduction":0.0},
        "resistances":resistances,"status_effects":{},"context_sources":[],
        "v63_combat_enabled":true,"v63_skill_ready":{},"v63_skill_loadout":[],"v63_passive_ids":[],"v63_combat_clock":-1.0,"next_skill":0.0,
        "generation_key":id+"/1"}

func _run() -> void:
    for index in range(100):
        var threshold := int(Progression.LEVEL_THRESHOLDS[index])
        _expect(Progression.level_for_xp(threshold)==index+1,"exact threshold")
        if index > 0:
            _expect(Progression.level_for_xp(threshold-1)==index,"threshold minus one")
    _expect(Progression.xp_view(0)==0 and Progression.xp_view(216000000)==100000,"XP endpoints")
    _expect(Progression.first_learn_realm("F08")==8 and Progression.practice_map("F08")=="hunt_r08","F08 V4 gate")
    _expect(HuntingMapV2.R24_REGIONS.has("hunt_r08"),"actual R8 map")

    # Controlled native fixture: real recruitment identity + explicit rank8
    # test coordinate, existing owned common basic, actual HP hit and R24
    # settlement. Not an earned production Save, no new skill granted.
    var state := P37Factory.create_state(81203)
    state.sect.disciple_v2_birth_enabled = true
    var candidate := DiscipleGeneratorOpenPoints.new().generate_candidate(state,DiscipleGeneratorV2.SOURCE_ORDINARY,205)
    if candidate == null:
        _expect(false,"fixture candidate")
        quit(1)
        return
    state.sect.disciple_capacity = maxi(state.sect.disciple_capacity,state.disciples.size()+1)
    state.recruitment_candidates[candidate.id] = candidate
    var recruited := RecruitmentSystem.new().accept_candidate(state,candidate.id)
    if not bool(recruited.get("ok",false)):
        _expect(false,"fixture recruit")
        quit(1)
        return
    var disciple: DiscipleState = state.disciples[candidate.id]
    var owner := str(disciple.id)
    var before := V63LearningSystem.sword_v4_g1_source_preflight(disciple,"F08",1)
    _expect(str(before.get("practice_reason",""))=="r24_skill_realm_required" and not bool(before.get("can_learn",true)),"realm denied")
    disciple.v2_realm_progress["cultivation"]["realm"] = 8
    disciple.v2_realm_progress["cultivation"]["floor"] = 1
    disciple.v2_realm_progress["cultivation"]["xp"] = 0.0
    disciple.v63_learned_skill_nodes[BASIC] = {"mastery_xp":0.0,"level":1,"learned_tick":0}
    state.sect.economy_a_enabled = true
    state.sect.economy_a_policy["r24_funded_jobs"] = true
    state.sect.v63_learning_opt_in = true
    var battle := MapBattleV2.new(81204)
    battle.encounter_id = "csd03_source_fixture"
    disciple.active_pve_encounter_id = battle.encounter_id
    var actor := _actor(owner,"disciple",Vector2(2,2))
    var target := _actor("r08_fixture","monster",Vector2(3,2))
    actor["v63_skill_loadout"] = [BASIC]
    actor["v63_basic_skill_id"] = BASIC
    actor["r24_earned_practice"] = true
    battle.actors[owner] = actor
    battle.actors[target["id"]] = target
    var no_practice := V63LearningSystem.sword_v4_g1_source_preflight(disciple,"F08",1)
    _expect(str(no_practice.get("practice_reason","")).begins_with("r24_skill_distinct_damage_practice_required"),"real source requires practice")
    var dealt := battle._deal_direct(actor,target,1.0,"basic",false,"metal",false,BASIC)
    _expect(dealt>0.0 and float(target["hp"])<2000.0,"real native HP hit")
    var settled := V63PveMasteryReceipts.settle(state,battle,"hunt_r08")
    _expect(bool(settled.get("ok",false)) and int(settled.get("awarded",0))==1,"existing canonical owner settles actual basic receipt")
    var source := V63LearningSystem.sword_v4_g1_source_preflight(disciple,"F08",1)
    _expect(bool(source.get("practice_ready",false)) and not bool(source.get("can_learn",true)),"actual receipt satisfies candidate preflight but no grant")
    _expect(disciple.v63_learned_skill_nodes.size()==1,"no V4 entitlement invented")

    # Native F08 contact fixture through the EXISTING damage pipeline.
    # Fixture-only packets (not learned/equipped V4 or actual scheduler).
    var flight := MapBattleV2.new(81205)
    flight.encounter_id = "csd03_f08_fixture"
    var caster := _actor("fixture_owner","disciple",Vector2.ZERO)
    var enemy := _actor("fixture_enemy","enemy",Vector2(2,0))
    flight.actors[caster["id"]] = caster
    flight.actors[enemy["id"]] = enemy
    var cast_targets: Dictionary = {}
    var outbound := F08.select_segment_contacts(Vector2.ZERO,Vector2(5,0),"disciple",str(enemy["generation_key"]),[enemy],cast_targets,{},false)
    _expect(outbound.size()==1,"actual outbound contact")
    var meaningful := false
    if not outbound.is_empty():
        cast_targets[outbound[0]["generation_key"]] = true
        meaningful = flight._deal_direct(caster,enemy,float(outbound[0]["raw_ratio"]),"v63_skill",false,"metal",false)>0.0
    _expect(meaningful,"outbound actual core damage")
    enemy["position"] = Vector2(2,2)
    var returning := F08.select_segment_contacts(Vector2(5,0),Vector2.ZERO,"disciple",str(enemy["generation_key"]),[enemy],cast_targets,{},true)
    _expect(returning.is_empty(),"movement evades return")
    var record := {"owner_id":"fixture_owner","family_id":"F08","credit_ms":0,"last_practice_ms":-1}
    var event_id := "csd03_f08_fixture/fixture_owner/1"
    var projected := V63LearningSystem.stage_sword_v4_g1_practice(record,"F08","fixture_owner","csd03_f08_fixture",event_id,0,meaningful)
    _expect(bool(projected.get("ok",false)) and int(projected.get("xp",-1))==9,"one meaningful root projects candidate credit")
    _expect(int(record["credit_ms"])==0,"detached preview does not mutate owner")
    if bool(projected.get("ok",false)):
        var advanced: Dictionary = projected["record"]
        _expect(str(V63LearningSystem.stage_sword_v4_g1_practice(advanced,"F08","fixture_owner","csd03_f08_fixture",event_id,21000,true).get("reason",""))=="duplicate_receipt","replay rejected after cooldown")
        _expect(str(V63LearningSystem.stage_sword_v4_g1_practice(advanced,"F08","fixture_owner","csd03_f08_fixture","csd03_f08_fixture/fixture_owner/2",20999,true).get("reason",""))=="practice_window","early root rejected")
        _expect(str(V63LearningSystem.stage_sword_v4_g1_practice(advanced,"F08","fixture_owner","csd03_f08_fixture","csd03_f08_fixture/fixture_owner/3",21000,false).get("reason",""))=="not_meaningful","empty cast no mastery")
    _expect(not bool(Progression.practice_candidate("F08",21000,21000,20999,true).get("ok",false)),"regressed clock")
    _expect(int(Progression.practice_candidate("F08",215999000,0,21000,true).get("level",0))==100,"saturation")
    print("SWORD_V4_G1_PROGRESSION_RESULT ","PASS" if failures==0 else "FAIL"," checks=",checks," failures=",failures," live_v4=HOLD")
    quit(0 if failures==0 else 1)
