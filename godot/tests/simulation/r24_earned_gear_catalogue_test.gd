extends SceneTree

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    var data := R24EarnedGear.catalogue()
    if Dictionary(data.get("gear",{})).size() != 510 or Array(data.get("grades",[])).size() != 12 \
            or Dictionary(data.get("enhancements",{})).size() != 7500 or Dictionary(data.get("forge_upgrades",{})).size() != 99:
        push_error("R24 catalogue coverage mismatch")
        quit(1)
        return
    var enhancement_bases: Dictionary = {}
    for gear_row in data["gear"].values():
        enhancement_bases[str(gear_row["base_template"])] = true
    if enhancement_bases.size() != 300 or R24EarnedGear.MAX_ENHANCEMENT != 25:
        push_error("R24 enhancement base or cap mismatch")
        quit(1)
        return
    for base_id in enhancement_bases:
        for enhancement_level in range(1,R24EarnedGear.MAX_ENHANCEMENT+1):
            var plan: Dictionary = data["enhancements"].get(str(base_id)+":"+str(enhancement_level),{})
            if plan.is_empty() or float(plan.get("probability",0.0)) <= 0.0 or float(plan.get("probability",0.0)) > 1.0 or int(plan.get("seconds",0)) <= 0 or Array(plan.get("wage_cents",[])).size() != 5:
                push_error("R24 enhancement quote missing/invalid: %s +%d"%[base_id,enhancement_level])
                quit(1)
                return
        if data["enhancements"].has(str(base_id)+":26"):
            push_error("R24 enhancement exceeds cap")
            quit(1)
            return
    if R24EarnedGear.set_templates().size() != 2800 or Dictionary(R24EarnedGear.set_catalogue().get("sets",{})).size() != 24:
        push_error("R24 set catalogue coverage mismatch")
        quit(1)
        return
    var corrected := R24EarnedGear.definition("design.set.08.r01.head")
    if int(corrected.get("seconds",0)) != 849 or int(corrected.get("bom",{}).get("thanh_thiet",0)) != 1 or int(corrected.get("wage_cents",[])[0]) != 16980:
        push_error("R23 corrected set contract mismatch")
        quit(1)
        return
    if Dictionary(R24EarnedGear.affix_catalogue().get("lines",{})).size() != 123:
        push_error("R24 affix catalogue coverage mismatch")
        quit(1)
        return
    var affix_roll := R24EarnedGear.roll_global_affixes("weapon",3,"test:order")
    if affix_roll.size() != 2 or affix_roll != R24EarnedGear.roll_global_affixes("weapon",3,"test:order") or not R24EarnedGear.roll_global_affixes("weapon",1,"test:order").is_empty():
        push_error("R24 deterministic general affix grade capacity mismatch")
        quit(1)
        return
    var source := [{"channel":"direct_damage","condition":"eligible direct skill critical hit","value":0.12},{"channel":"damage_reduction","condition":"direct hit","value":0.1}]
    var actor := {"hp":100.0,"max_hp":100.0}
    var normal := R24EarnedGear.direct_modifiers(source,actor,actor,"basic","",false,true,0.0)
    var critical := R24EarnedGear.direct_modifiers(source,actor,actor,"v63_skill","fire",false,true,0.0)
    var incoming := R24EarnedGear.direct_modifiers(source,actor,actor,"v63_skill","fire",true,true,0.0)
    if not is_zero_approx(float(normal["ratio_bonus"])) or not is_equal_approx(float(critical["ratio_bonus"]),0.12) or not is_equal_approx(float(incoming["remaining"]),0.9):
        push_error("R24 direct context predicate mismatch")
        quit(1)
        return
    var healer := {"id":"healer","hp":100.0,"max_hp":100.0,"r24_context_effects":[{"channel":"healing_done","condition":"owned healing","value":0.1}]}
    var patient := {"id":"patient","hp":25.0,"max_hp":100.0,"r24_context_effects":[{"channel":"healing_received","condition":"self HP<=35%","value":0.1}]}
    if not is_equal_approx(R24EarnedGear.support_factor(healer,patient,"healing_done",true),1.1) or not is_equal_approx(R24EarnedGear.support_factor(healer,patient,"healing_done",false),1.0) or not is_equal_approx(R24EarnedGear.support_factor(patient,healer,"healing_received",true),1.1):
        push_error("R24 support predicate mismatch")
        quit(1)
        return
    if V63LearningSystem.r24_definitions().size() != 252:
        push_error("R24 technique extension coverage mismatch")
        quit(1)
        return
    var extension := V63LearningSystem.definition(&"tmb.technique.sword.ngu_kiem.human.base.0")
    if str(extension.get("source_skill_id","")) != "tmb.skill.sword.ngu_kiem.active_01.human" or int(extension.get("cost",{}).get("spirit_stones",0)) != 15:
        push_error("R24 technique source or cost mismatch")
        quit(1)
        return
    var practice := {"mastery_cast_receipts":{"run-a/d/1":true,"run-a/d/2":true,"run-b/d/1":true,"invalid":true}}
    if V63LearningSystem.distinct_practice_count(practice,"d") != 2:
        push_error("R24 practice distinct encounter mismatch")
        quit(1)
        return
    if R24EarnedGear.rare_routes().size() != 30 or R24EarnedGear.chase_grade(0.0) != 8 or R24EarnedGear.chase_grade(60.0) != 9 or R24EarnedGear.chase_grade(88.0) != 10 or R24EarnedGear.chase_grade(98.0) != 11 or R24EarnedGear.chase_grade(99.8) != 12:
        push_error("R24 chase grade or route mismatch")
        quit(1)
        return
    var local_count := 0
    for tier in R24EarnedGear.rare_routes():
        var route: Dictionary = R24EarnedGear.rare_routes()[tier]
        if not route.has("local_leader"):
            continue
        var region := "hunt_r%02d" % int(tier)
        var leader := HuntingMapV2.local_leader(region)
        var old := HuntingMapV2.spawn(region,5,"r24-legacy",817)
        var spawned := HuntingMapV2.spawn(region,5,"r24-leader",817,true)
        var replay := HuntingMapV2.spawn(region,5,"r24-leader",817,true)
        if not bool(old.get("ok",false)) or bool(old.get("has_boss",false)) or not bool(spawned.get("ok",false)) or spawned != replay:
            push_error("R24 local leader spawn or replay mismatch")
            quit(1)
            return
        var boss: Dictionary = spawned["monsters"][0]
        if str(spawned.get("r24_local_leader_id","")) != str(route["local_leader"]) or str(boss["tier"]) != "boss" or str(boss["species_id"]) != str(leader["species_id"]) or not is_equal_approx(float(boss["hp"]),float(leader["difficulties"][4]["max_hp"])) or spawned["monsters"].size() != old["monsters"].size() or not is_equal_approx(float(leader["blueprint_probability"]),0.06):
            push_error("R24 authored leader identity, stats or pool mismatch")
            quit(1)
            return
        if leader.get("control_signature",leader.get("signature",{})).is_empty() or str(leader.get("phase_modifier",{}).get("channel","")).is_empty():
            push_error("R24 local leader signature coverage mismatch")
            quit(1)
            return
        local_count += 1
    if local_count != 25:
        push_error("R24 local leader route coverage mismatch")
        quit(1)
        return
    if V63LearningSystem.r24_legacy_effects().size() != 84:
        push_error("R24 legacy technique effect coverage mismatch")
        quit(1)
        return
    var guarded_actor := {"r24_technique_effects":[{"channel":"damage_reduction","condition":"active guard, only valid incoming damage","value":0.035}]}
    if not is_equal_approx(V63LearningSystem.combat_bonus(guarded_actor,"damage_reduction","","",true),0.035) or not is_zero_approx(V63LearningSystem.combat_bonus(guarded_actor,"damage_reduction")):
        push_error("R24 technique guard predicate mismatch")
        quit(1)
        return
    var rare := R24EarnedGear.roll_global_affixes("belt",12,"test:rare")
    var rare_count := 0
    var affix_defs: Dictionary = R24EarnedGear.affix_catalogue().get("lines",{})
    for entry in rare:
        if str(affix_defs[entry["id"]].get("pool","")) == "rare":
            rare_count += 1
    if rare_count != 2 or not R24EarnedGear.valid_affixes({"r24_affixes":rare},{"slot":"belt"},12) or R24EarnedGear.valid_affixes({"r24_affixes":rare},{"slot":"belt"},6):
        push_error("R24 rare affix capacity or grade validation mismatch")
        quit(1)
        return
    var owner := {"id":"a"}
    var victim := {"status_effects":{"v63_poison":[{"owner_id":"a","expires_at":3.0}]}}
    if not R24EarnedGear.has_owned_status(owner,victim,2.0,true) or R24EarnedGear.has_owned_status(owner,victim,3.0,true) or R24EarnedGear.has_owned_status({"id":"b"},victim,2.0):
        push_error("R24 owned debuff expiry/owner mismatch")
        quit(1)
        return
    if R24EarnedGear.chanvan_catalogue().size() != 303:
        push_error("R24 supported Chan Van variant coverage mismatch")
        quit(1)
        return
    var bearer := {"r24_context_effects":[{"source_id":"test","channel":"chanvan","group":"design.chanvan.02","icd":18.0}]}
    var imprint := R24EarnedGear.ready_chanvan(bearer,"design.chanvan.02",0.0)
    R24EarnedGear.commit_chanvan(bearer,imprint,0.0)
    if imprint.is_empty() or not R24EarnedGear.ready_chanvan(bearer,"design.chanvan.02",17.0).is_empty() or R24EarnedGear.ready_chanvan(bearer,"design.chanvan.02",18.0).is_empty():
        push_error("R24 Chan Van cooldown mismatch")
        quit(1)
        return
    var audited_skill_routes: Dictionary = V63LearningSystem.r24_skill_routes()
    if audited_skill_routes.size() != 1408:
        push_error("R24 direct skill study route count mismatch")
        quit(1)
        return
    var audited_effect_count := 0
    for audited_route_id in audited_skill_routes:
        var audited_route: Dictionary = audited_skill_routes[audited_route_id]
        var audited_source_id := str(audited_route.get("source_skill_id",""))
        var audited_source_def := V63HumanSkillCombatSystem.skill_definition(audited_source_id)
        var audited_kind := str(audited_route.get("practice_kind","damage"))
        var audited_source_effect := str(audited_source_def.get("effect",""))
        if str(audited_route.get("id","")) != str(audited_route_id) or V63HumanSkillCombatSystem.skill_definition(str(audited_route_id)).is_empty() or audited_source_def.is_empty() or audited_source_id == str(audited_route_id):
            push_error("R24 study route source identity mismatch: "+str(audited_route_id))
            quit(1)
            return
        if audited_kind == "effect":
            audited_effect_count += 1
            if not audited_source_effect in ["guard","heal","cleanse","mark","slow","mobility","summon","formation_zone"]:
                push_error("R24 unsupported effect practice source: "+str(audited_route_id))
                quit(1)
                return
        elif audited_kind != "damage" or audited_source_effect in ["guard","heal","cleanse","mobility","formation_zone","summon"]:
            push_error("R24 impossible damage practice source: "+str(audited_route_id))
            quit(1)
            return
    if audited_effect_count != 615:
        push_error("R24 effect practice route count mismatch")
        quit(1)
        return
    var direct_route := V63LearningSystem.study_definition(&"tmb.skill.sword.ngu_kiem.active_01.human")
    if str(direct_route.get("source_skill_id","")) != "tmb.skill.sword.basic.human" or int(direct_route.get("study_ticks",0)) != 24 or int(direct_route.get("practice_receipts",0)) != 10:
        push_error("R24 direct skill study source mismatch")
        quit(1)
        return
    var summon_route := V63LearningSystem.study_definition(&"tmb.skill.summon.kiem_linh.active_01.immortal.a")
    var zone_route := V63LearningSystem.study_definition(&"tmb.skill.formation.sat_phat_tran.active_01.immortal.a")
    if str(summon_route.get("practice_kind","")) != "effect" or str(zone_route.get("practice_kind","")) != "effect":
        push_error("R24 summon/formation effect-practice route mismatch")
        quit(1)
        return
    var support_route := V63LearningSystem.study_definition(&"tmb.skill.sword.ho_kiem.active_01.immortal.a")
    if str(support_route.get("practice_kind","")) != "effect" or str(support_route.get("source_skill_id","")) != "tmb.skill.sword.ho_kiem.active_01.human":
        push_error("R24 support source practice contract mismatch")
        quit(1)
        return
    var profession_effects := [{"channel":"profession_work_speed","condition":"alchemy","value":0.08},{"channel":"profession_work_speed","condition":"one eligible alchemy job","value":0.05},{"channel":"profession_xp","condition":"alchemy","value":0.1}]
    if not is_equal_approx(R24EarnedGear.profession_effect_factor(profession_effects,"alchemy","profession_work_speed"),1.13) or not is_equal_approx(R24EarnedGear.profession_effect_factor(profession_effects,"alchemy","profession_xp"),1.1) or not is_equal_approx(R24EarnedGear.profession_effect_factor(profession_effects,"mining","profession_work_speed"),1.0):
        push_error("R24 paid profession effect scope mismatch")
        quit(1)
        return
    if R24EarnedGear.artifact_catalogue().size() != 275:
        push_error("R24 artifact catalogue count mismatch")
        quit(1)
        return
    var artifact_item := {"id":"qa-artifact","variant":"design.phapbao.02.r02","craft_job":"test-only","level":5,"owner_id":"qa-owner","slot":0}
    if not is_equal_approx(R24EarnedGear.artifact_magnitude(artifact_item),1.16):
        push_error("R24 artifact refinement magnitude mismatch")
        quit(1)
        return

    var invalid_artifact := artifact_item.duplicate(true)
    invalid_artifact["owner_id"] = ""
    if R24EarnedGear.artifact_valid(invalid_artifact) or not is_zero_approx(R24EarnedGear.artifact_magnitude(invalid_artifact)):
        push_error("R24 artifact ownership/slot mismatch")
        quit(1)
        return
    if R24EarnedGear.talisman_catalogue().size() != 314:
        push_error("R24 live talisman catalogue must contain only implemented families")
        quit(1)
        return
    # One live cultivation Phu scope per realm; never stack or increase +5%.
    for realm in range(1,31):
        var eligible := 0
        for key in ["design.phu.07.r01","design.phu.07.r02","design.phu.07.r11","design.phu.07.r21"]:
            var life_scope_row: Dictionary = R24EarnedGear.talisman_catalogue().get(key,{})
            if R24EarnedGear.life_talisman_realm_matches(life_scope_row,realm) and is_equal_approx(float(life_scope_row.get("life_bonus",0.0)),0.05):
                eligible += 1
        if eligible != 1:
            push_error("R24 cultivation talisman realm coverage: "+str(realm))
            quit(1)
            return
    # Actual swap contract in an isolated fixture, never an earned grant.
    var exchange_state := SimulationState.new()
    var exchange_actor := DiscipleState.new()
    exchange_actor.id = &"qa-phu-owner"
    exchange_actor.v2_realm_progress = {"cultivation":{"realm":2}}
    var exchange_receipt := "merchant-special:qa-old"
    var exchange_old := {"id":"qa-old","variant":"design.phu.07.r01","craft_job":"qa-craft-old","charges":0,"owner_id":"qa-phu-owner","slot":1,"life_attuned_tick":10}
    var exchange_new := {"id":"qa-new","variant":"design.phu.07.r02","craft_job":"qa-craft-new","charges":0,"owner_id":"","slot":-1}
    exchange_state.sect.economy_a_receipts[exchange_receipt] = {"kind":"merchant_equipment","product_kind":"talisman_attune","disciple_id":"qa-phu-owner","item_id":"qa-old","variant":"design.phu.07.r01","tick":10,"cost":100}
    var exchange_economy := EconomySystem.new()
    var exchange_row: Dictionary = R24EarnedGear.talisman_catalogue()["design.phu.07.r02"]
    var exchange_listed := exchange_economy.merchant_special_price(exchange_row,exchange_new,false)
    var exchange_credit := exchange_economy.merchant_talisman_trade_in_credit(exchange_state,exchange_actor,exchange_old,exchange_receipt,exchange_listed)
    if exchange_credit != 50 or exchange_economy.merchant_talisman_trade_in_credit(exchange_state,exchange_actor,exchange_old,"",exchange_listed) != 0:
        push_error("R24 expired paid Phu trade-in provenance")
        quit(1)
        return
    var exchange_data := {"talismans":{"qa-old":exchange_old.duplicate(true),"qa-new":exchange_new.duplicate(true)}}
    var exchange_job := {"kind":"talisman_attune","job_id":"qa-exchange","template_id":"design.phu.07.r02","item_id":"qa-new","target":1,"merchant_price":exchange_listed-exchange_credit,"merchant_buyer":"qa-phu-owner","special_item_snapshot":exchange_new.duplicate(true),"talisman_trade_in":{"item_id":"qa-old","receipt":exchange_receipt,"credit":exchange_credit,"listed_price":exchange_listed,"snapshot":exchange_old.duplicate(true)}}
    if not R24EarnedGear.complete_talisman_order(exchange_state,exchange_data,exchange_job,exchange_actor) or str(exchange_data["talismans"]["qa-old"]["owner_id"]) != "" or int(exchange_data["talismans"]["qa-old"]["slot"]) != -1 or str(exchange_data["talismans"]["qa-new"]["owner_id"]) != "qa-phu-owner" or int(exchange_data["talismans"]["qa-new"]["slot"]) != 1:
        push_error("R24 expired paid Phu atomic exchange")
        quit(1)
        return
    var ward_row: Dictionary = R24EarnedGear.talisman_catalogue().get("design.phu.02.r01",{})
    if int(ward_row.get("charges",0)) != 1 or int(ward_row.get("fee_lt",0)) != 3:
        push_error("R24 ward authored charge or cost mismatch")
        quit(1)
        return
    var ward_source := {"channel":"talisman","group":"design.phu.02","item_id":"test-ward","variant":"design.phu.02.r01"}
    var ward_owner := {"side":"disciple","hp":41.0,"max_hp":100.0,"r24_context_effects":[ward_source]}
    if not R24EarnedGear.ready_talisman_ward(ward_owner,10.0).is_empty():
        push_error("R24 ward triggered above HP gate")
        quit(1)
        return
    ward_owner["hp"] = 40.0
    if not R24EarnedGear.ready_talisman_ward(ward_owner,0.0).is_empty() or R24EarnedGear.ready_talisman_ward(ward_owner,10.0).is_empty():
        push_error("R24 ward trigger boundary or zero damage mismatch")
        quit(1)
        return
    R24EarnedGear.commit_talisman_ward(ward_owner,ward_source)
    if not R24EarnedGear.ready_talisman_ward(ward_owner,10.0).is_empty():
        push_error("R24 ward repeated after one-use consumption")
        quit(1)
        return

    var move_source := {"channel":"talisman","group":"design.phu.04","item_id":"test-move","variant":"design.phu.04.r02","charges":2}
    var move_owner := {"side":"disciple","hp":100.0,"max_hp":100.0,"r24_context_effects":[move_source]}
    if R24EarnedGear.ready_talisman(move_owner,"design.phu.04",0.0).is_empty() or not R24EarnedGear.commit_talisman(move_owner,move_source,0.0):
        push_error("R24 charged talisman admission")
        quit(1)
        return
    if not R24EarnedGear.ready_talisman(move_owner,"design.phu.04",17.99).is_empty() or R24EarnedGear.commit_talisman(move_owner,move_source,17.99) or not R24EarnedGear.commit_talisman(move_owner,move_source,18.0) or not R24EarnedGear.ready_talisman(move_owner,"design.phu.04",36.0).is_empty():
        push_error("R24 charged talisman ICD or depletion mismatch")
        quit(1)
        return
    if int(move_owner["r24_talisman_usage"]["test-move"]["count"]) != 2:
        push_error("R24 charged receipt count mismatch")
        quit(1)
        return
    if not is_equal_approx(R24EarnedGear.talisman_recovery_amount({"hp":35.0,"max_hp":100.0}),8.0) or not is_zero_approx(R24EarnedGear.talisman_recovery_amount({"hp":36.0,"max_hp":100.0})) or not is_zero_approx(R24EarnedGear.talisman_recovery_amount({"hp":0.0,"max_hp":100.0})):
        push_error("R24 recovery threshold or dead gate mismatch")
        quit(1)
        return

    var sustained_item := {"id":"test-sustained","variant":"design.phu.06.r03","craft_job":"test-only","charges":0,"owner_id":"test","slot":0}
    if not R24EarnedGear.talisman_valid(sustained_item) or not R24EarnedGear.talisman_occupies_slot(sustained_item):
        push_error("R24 sustained zero-charge slot contract")
        quit(1)
        return
    # Regress the actual completion gate (zero is valid only for sustained).
    # Isolated transaction fixture, never an earned-game inventory grant.
    var life_worker := DiscipleState.new()
    life_worker.id = &"qa-life-worker"
    var life_state := SimulationState.new()
    var life_variant := "design.phu.07.r02"
    var life_data := {"talisman_blueprints":{life_variant:"research"},"talisman_learned":{str(life_worker.id):{life_variant:"learn"}}}
    var life_job := {"kind":"talisman_craft","template_id":life_variant,"job_id":"qa-life-craft","talisman_charges":0,"r24_wage_cents":-1}
    if not R24EarnedGear.complete_talisman_order(life_state,life_data,life_job,life_worker) or not R24EarnedGear.talisman_occupies_slot(life_data.get("talismans",{}).get("r24_talisman:qa-life-craft",{})):
        push_error("R24 sustained talisman cannot complete zero-charge craft")
        quit(1)
        return
    for profession in WorkforceSystem.VALID_PROFESSIONS:
        var life_row: Dictionary = R24EarnedGear.talisman_catalogue().get("design.phu.life."+str(profession)+".r01",{})
        if str(life_row.get("life_profession","")) != str(profession) or int(life_row.get("charges",0)) != 8 or not is_equal_approx(float(life_row.get("life_bonus",0.0)),0.05):
            push_error("R24 life profession scope mismatch: "+str(profession))
            quit(1)
            return
    var sustained_actor := {"side":"disciple","r24_sustained_groups":["design.phu.06","design.phu.12"]}
    if not is_equal_approx(R24EarnedGear.sustained_talisman_factor(sustained_actor,"design.phu.06"),1.06) or not is_equal_approx(R24EarnedGear.sustained_talisman_factor(sustained_actor,"design.phu.12",{"side":"monster","tier":"elite"}),1.06) or not is_equal_approx(R24EarnedGear.sustained_talisman_factor(sustained_actor,"design.phu.12",{"side":"monster","tier":"normal"}),1.0):
        push_error("R24 sustained effect scope")
        quit(1)
        return
    var sword_id := "tmb.skill.sword.ngu_kiem.active_01.human"
    var sword_actor := {"side":"disciple","v63_skill_loadout":[sword_id],"r24_context_effects":[{"channel":"chanvan","source_id":"cv-test","group":"design.chanvan.01","icd":15.0}]}
    var packet := R24EarnedGear.ready_special_packet(sword_actor,sword_id,"metal",false,0.0,"root-a")
    if packet.is_empty() or not is_equal_approx(float(packet["ratio"]),0.12):
        push_error("R24 sword packet eligibility")
        quit(1)
        return
    R24EarnedGear.commit_special_packet(sword_actor,packet,0.0,"root-a")
    if not R24EarnedGear.ready_special_packet(sword_actor,sword_id,"metal",false,15.0,"root-a").is_empty() or not R24EarnedGear.ready_special_packet(sword_actor,sword_id,"metal",false,14.99,"root-b").is_empty() or R24EarnedGear.ready_special_packet(sword_actor,sword_id,"metal",false,15.0,"root-b").is_empty():
        push_error("R24 special packet root/ICD mismatch")
        quit(1)
        return
    var dot_actor := {"r24_dot_artifact":{"target":"enemy","until":5.0,"bonus":0.10,"root":""}}
    if not is_equal_approx(R24EarnedGear.dot_artifact_bonus(dot_actor,{"id":"enemy"},4.99,"root-x"),0.1) or not is_zero_approx(R24EarnedGear.dot_artifact_bonus(dot_actor,{"id":"other"},1.0,"root-x")):
        push_error("R24 DoT target scope")
        quit(1)
        return
    R24EarnedGear.commit_dot_artifact(dot_actor,"root-x")
    if not is_zero_approx(R24EarnedGear.dot_artifact_bonus(dot_actor,{"id":"enemy"},2.0,"root-y")):
        push_error("R24 DoT bonus reused on another root")
        quit(1)
        return

    var context_status_owner := {"side":"disciple","r24_context_effects":[
        {"channel":"effect_resistance","condition":"incoming boss debuff","value":0.04},
        {"channel":"effect_resistance","condition":"incoming slow","value":0.03},
        {"channel":"effect_resistance","condition":"elite or boss encounter","value":0.06},
        {"channel":"effect_hit","condition":"owned debuff vs elite","value":0.04},
        {"channel":"effect_hit","condition":"water/ice","value":0.04},
        {"channel":"control_duration","condition":"incoming control reduction","value":-0.03},
        {"channel":"control_duration","condition":"incoming slow reduction","value":-0.02},
        {"channel":"control_duration","condition":"incoming resistible control","value":-0.10}]}
    var context_status_boss := {"side":"monster","tier":"boss"}
    var status_normal := {"side":"monster","tier":"normal"}
    if not is_equal_approx(R24EarnedGear.status_context_bonus(context_status_owner,context_status_boss,"effect_resistance","slow","",true),0.13) or not is_equal_approx(R24EarnedGear.status_context_bonus(context_status_owner,status_normal,"effect_resistance","slow","",true),0.03):
        push_error("R24 contextual resistance boss and normal isolation")
        quit(1)
        return
    if not is_equal_approx(R24EarnedGear.status_context_bonus(context_status_owner,context_status_boss,"effect_hit","slow","ice",false),0.08) or not is_zero_approx(R24EarnedGear.status_context_bonus(context_status_owner,status_normal,"effect_hit","mark","fire",false)) or not is_zero_approx(R24EarnedGear.status_context_bonus(context_status_owner,context_status_boss,"effect_hit","slow","ice",true)):
        push_error("R24 conditional outgoing status source isolation")
        quit(1)
        return
    if not is_equal_approx(R24EarnedGear.status_context_bonus(context_status_owner,context_status_boss,"control_duration","slow","",true),-0.15) or not is_equal_approx(R24EarnedGear.status_context_bonus(context_status_owner,context_status_boss,"control_duration","stun","",true),-0.13) or not is_zero_approx(R24EarnedGear.status_context_bonus(context_status_owner,context_status_boss,"control_duration","poison","",true)):
        push_error("R24 incoming control duration scope")
        quit(1)
        return
    var talisman_work := [{"channel":"profession_work_speed","condition":"one eligible talisman job","value":0.15},{"channel":"profession_xp","condition":"talisman","value":0.10}]
    if not is_equal_approx(R24EarnedGear.profession_effect_factor(talisman_work,"talisman","profession_work_speed"),1.15) or not is_equal_approx(R24EarnedGear.profession_effect_factor(talisman_work,"talisman","profession_xp"),1.10) or not is_equal_approx(R24EarnedGear.profession_effect_factor(talisman_work,"alchemy","profession_work_speed"),1.0):
        push_error("R24 talisman profession source isolation")
        quit(1)
        return
    var guarded_context_actor := {"side":"disciple","hp":80.0,"max_hp":100.0,"learned_guard_factor":0.8,"learned_guard_until":3.0}
    var guarded_effect := [{"channel":"damage_reduction","condition":"direct hit while guarding","value":0.1}]
    if not is_equal_approx(float(R24EarnedGear.direct_modifiers(guarded_effect,guarded_context_actor,{"side":"monster"},"basic","metal",true,false,1.0)["remaining"]),0.9) or not is_equal_approx(float(R24EarnedGear.direct_modifiers(guarded_effect,guarded_context_actor,{"side":"monster"},"basic","metal",true,false,3.0)["remaining"]),1.0):
        push_error("R24 guarded affix expiry")
        quit(1)
        return
    var passive_route := V63LearningSystem.study_definition(&"tmb.skill.sword.ngu_kiem.passive_01.human")
    var rare_route := V63LearningSystem.study_definition(&"tmb.skill.sword.ngu_kiem.ultimate.rare.a")
    if not bool(passive_route.get("r24_static_study",false)) or str(passive_route.get("source_skill_id","")).is_empty() or int(passive_route.get("practice_receipts",0)) != 8 or not bool(rare_route.get("r24_rare_study",false)) or str(rare_route.get("required_parent_node","")) != "tmb.skill.sword.ngu_kiem.ultimate.divine.a":
        push_error("R24 earned passive/rare study sources")
        quit(1)
        return
    var armor_id := "tmb.skill.spear.pha_tran_thuong.active_02.human"
    var armor_phu := {"channel":"talisman","group":"design.phu.10","item_id":"test-armor","variant":"design.phu.10.r04","effect_tier":"human","charges":6}
    var armor_actor := {"side":"disciple","hp":100.0,"r24_earned_practice":true,"v63_skill_loadout":[armor_id],"r24_context_effects":[armor_phu]}
    var armor_target := {"side":"monster","hp":100.0,"r24_player_defense_down":{"caster":"test-spear","skill_id":armor_id,"until":3.0}}
    var armor_skill := V63HumanSkillCombatSystem.skill_definition(armor_id)
    if not is_equal_approx(R24EarnedGear.armor_down_value(armor_target,2.99),0.16) or not is_zero_approx(R24EarnedGear.armor_down_value(armor_target,3.0)) or R24EarnedGear.ready_armor_talisman(armor_actor,armor_target,armor_skill,0.0).is_empty() or not R24EarnedGear.ready_armor_talisman(armor_actor,armor_target,armor_skill,3.0).is_empty():
        push_error("R24 armor down provenance, expiry or talisman gate")
        quit(1)
        return
    var armor_mods := R24EarnedGear.direct_modifiers([{"channel":"direct_damage","condition":"target defense-down","value":0.05},{"channel":"all_damage","condition":"target defense-down","value":0.08}],armor_actor,armor_target,"v63_skill","metal",false,false,0.0)
    if not is_equal_approx(float(armor_mods["ratio_bonus"]),0.13):
        push_error("R24 armor-down affix and set consumer")
        quit(1)
        return
    var calm_phu := {"channel":"talisman","group":"design.phu.05","item_id":"test-calm","variant":"design.phu.05.r03","effect_tier":"human","charges":5}
    var calm_target := {"side":"disciple","hp":100.0,"r24_earned_practice":true,"stats":{"effect_resistance":0.2},"r24_context_effects":[calm_phu]}
    var calm_caster := {"side":"monster","stats":{"effect_hit":0.0}}
    var calm_plan := R24EarnedGear.leader_control_chance(calm_caster,calm_target,"human",0.0)
    if not is_equal_approx(float(calm_plan["chance"]),0.7) or not R24EarnedGear.commit_talisman(calm_target,calm_plan["phu"],0.0) or not is_equal_approx(float(R24EarnedGear.leader_control_chance(calm_caster,calm_target,"human",1.0)["chance"]),0.8) or not is_equal_approx(float(R24EarnedGear.leader_control_chance(calm_caster,calm_target,"immortal",25.0)["chance"]),0.8):
        push_error("R24 calm resistance, charge, cooldown or tier mismatch")
        quit(1)
        return
    var status_phu := {"channel":"talisman","group":"design.phu.11","item_id":"status-phu","variant":"design.phu.11.r07","effect_tier":"human","charges":5}
    var status_owner := {"side":"disciple","hp":100.0,"r24_earned_practice":true,"v63_skill_loadout":["test-status"],"stats":{"effect_hit":0.0},"r24_context_effects":[status_phu]}
    var status_enemy := {"side":"monster","hp":100.0,"stats":{"effect_resistance":0.25}}
    var status_plan := R24EarnedGear.status_check_plan(status_owner,status_enemy,"slow","human","water","test-status","status-root",0.0)
    if not bool(status_plan.get("check",false)) or not is_equal_approx(float(status_plan["chance"]),0.83):
        push_error("R24 status hit calculation")
        quit(1)
        return
    R24EarnedGear.commit_status_check(status_owner,status_enemy,status_plan,0.0,"status-root")
    var later := R24EarnedGear.status_check_plan(status_owner,status_enemy,"slow","human","water","test-status","next-root",1.0)
    if not is_equal_approx(float(later["chance"]),0.75) or not is_equal_approx(float(R24EarnedGear.status_check_plan(status_owner,status_enemy,"slow","immortal","water","test-status","other-root",25.0)["chance"]),0.75):
        push_error("R24 status ICD and matching tier")
        quit(1)
        return
    var status_boss := {"side":"monster","v63_boss_id":"test-boss","stats":{"effect_hit":0.0}}
    var status_defender := {"side":"disciple","hp":100.0,"r24_earned_practice":true,"stats":{"effect_resistance":0.10},"r24_context_effects":[{"channel":"chanvan","group":"design.chanvan.05","source_id":"test-cv","effect_tier":"human","icd":20.0}]}
    var resist_plan := R24EarnedGear.status_check_plan(status_boss,status_defender,"mark","human","fire","test-mark","",0.0)
    if not bool(resist_plan.get("check",false)) or not is_equal_approx(float(resist_plan["chance"]),0.78):
        push_error("R24 incoming mark resistance calculation")
        quit(1)
        return
    if R24EarnedGear.mentor_quote_cents(100,60,30) != 50 or R24EarnedGear.mentor_quote_cents(100,60,120) != 200 or R24EarnedGear.mentor_quote_cents(100,0,30) != -1:
        push_error("R24 mentor service quote must use canonical work rate")
        quit(1)
        return
    var move_affixes := [{"channel":"move_speed","condition":"after actual displacement 3s","value":0.1},{"channel":"damage_reduction","condition":"direct hit after actual mobility skill 3s","value":0.08}]
    var mobile_actor := {"side":"disciple","hp":100.0,"max_hp":100.0,"r24_last_mobility_at":5.0,"r24_context_effects":move_affixes}
    if not is_equal_approx(R24EarnedGear.mobility_move_factor(mobile_actor,7.99),1.1) or not is_equal_approx(R24EarnedGear.mobility_move_factor(mobile_actor,8.0),1.0) or not is_equal_approx(R24EarnedGear.mobility_move_factor(mobile_actor,4.99),1.0):
        push_error("R24 actual displacement expiry")
        quit(1)
        return
    if not is_equal_approx(float(R24EarnedGear.direct_modifiers(move_affixes,mobile_actor,{"side":"monster"},"basic","metal",true,false,6.0)["remaining"]),0.92):
        push_error("R24 mobility mitigation consumer")
        quit(1)
        return
    var poison_special := {"r24_context_effects":[{"channel":"dot_potency","condition":"owned DoT vs elite","value":0.1}]}
    if not is_equal_approx(R24EarnedGear.owned_poison_factor(poison_special,"dot_potency",{"side":"monster","tier":"boss"}),1.1) or not is_equal_approx(R24EarnedGear.owned_poison_factor(poison_special,"dot_potency",{"side":"monster","tier":"normal"}),1.0):
        push_error("R24 elite DoT scope")
        quit(1)
        return
    var complex_work := [{"channel":"profession_work_speed","condition":"forging eligible complex active stage","value":0.2}]
    if not is_equal_approx(R24EarnedGear.profession_effect_factor(complex_work,"forging","profession_work_speed",true),1.2) or not is_equal_approx(R24EarnedGear.profession_effect_factor(complex_work,"forging","profession_work_speed"),1.0):
        push_error("R24 complex stage specialization scope")
        quit(1)
        return
    if R24EarnedGear.occupied_job_slots([{"worker_id":"a","mentor_id":"b"},{"worker_id":"c"}]) != 3:
        push_error("R24 mentor station capacity")
        quit(1)
        return
    var mentor_state := P37Factory.create_state(3031193)
    var mentor_buildings := BuildingSystem.new()
    if bool(mentor_buildings.start_mentored_production(mentor_state,&"missing_site",&"no_learner",&"no_mentor").get("ok",false)) or R24EarnedGear.production_mentor_quote(mentor_state,null,null,&"none",WorkforceSystem.PROF_MINING,"thanh_thiet",0) != -1:
        push_error("R24 mentored production invalid admission")
        quit(1)
        return
    var scoped_id := "tmb.skill.sword.ngu_kiem.active_01.human"
    var scoped_actor := {"side":"disciple","hp":100.0,"max_hp":100.0,"v63_skill_loadout":[scoped_id]}
    var scoped_target := {"side":"monster","tier":"boss","hp":30.0,"max_hp":100.0}
    var scoped_sources := [{"channel":"skill_effect","condition":"matching owned weapon skill","weapon_family":"sword","value":0.04},{"channel":"skill_effect","condition":"owned weapon skill vs elite/boss","weapon_family":"sword","value":0.05},{"channel":"crit_damage","condition":"direct owned weapon skill vs target HP<=35%","weapon_family":"sword","value":0.06},{"channel":"skill_effect","condition":"matching owned weapon skill","weapon_family":"bow","value":0.2}]
    var scoped_hit := R24EarnedGear.direct_modifiers(scoped_sources,scoped_actor,scoped_target,"v63_skill","metal",false,true,1.0,0.0,1.0,scoped_id)
    if not is_equal_approx(float(scoped_hit["ratio_bonus"]),0.09) or not is_equal_approx(float(scoped_hit["crit_damage"]),0.06) or not is_zero_approx(float(R24EarnedGear.direct_modifiers(scoped_sources,scoped_actor,scoped_target,"v63_skill","metal",false,true,1.0)["ratio_bonus"])):
        push_error("R24 owned weapon skill context")
        quit(1)
        return
    var counter_sources := [{"channel":"skill_effect","condition":"owned skill actual counter matchup","value":0.12},{"channel":"skill_effect","condition":"owned real counter matchup","value":0.05}]
    var counter_hit := R24EarnedGear.direct_modifiers(counter_sources,scoped_actor,scoped_target,"v63_skill","metal",false,false,1.0,0.0,1.2,scoped_id)
    var counter_unowned := R24EarnedGear.direct_modifiers(counter_sources,scoped_actor,scoped_target,"v63_skill","metal",false,false,1.0,0.0,1.2)
    var counter_neutral := R24EarnedGear.direct_modifiers(counter_sources,scoped_actor,scoped_target,"v63_skill","metal",false,false,1.0,0.0,1.0,scoped_id)
    if not is_equal_approx(float(counter_hit["ratio_bonus"]),0.17) or not is_zero_approx(float(counter_unowned["ratio_bonus"])) or not is_zero_approx(float(counter_neutral["ratio_bonus"])):
        push_error("R24 owned counter matchup set and affix")
        quit(1)
        return
    if not is_equal_approx(R24EarnedGear.harvest_rare_factor([{"channel":"lucky_harvest_chance","condition":"one actual crop-cycle check","value":0.1}]),1.1):
        push_error("R24 harvest existing roll modifier")
        quit(1)
        return
    var policy_battle := MapBattleV2.new(17)
    var policy_boss := {"id":"boss","position":Vector2(5,5)}
    policy_battle.actors["a"] = {"id":"a","side":"disciple","hp":20.0,"position":Vector2(6,5),"stats":{"defense":5.0}}
    policy_battle.actors["b"] = {"id":"b","side":"disciple","hp":80.0,"position":Vector2(7,5),"stats":{"defense":25.0}}
    policy_battle.actors["outside"] = {"id":"outside","side":"disciple","hp":1.0,"position":Vector2(30,5),"stats":{"defense":100.0}}
    var policy_low := R24EarnedGear.leader_select_target(policy_battle,policy_boss,{"target_policy":"lowest_hp","range":6.0},{})
    var policy_def := R24EarnedGear.leader_select_target(policy_battle,policy_boss,{"target_policy":"highest_defense","range":6.0},{})
    if str(policy_low.get("id","")) != "a" or str(policy_def.get("id","")) != "b":
        push_error("R24 local leader authored target policy")
        quit(1)
        return
    var summon_battle := MapBattleV2.new(17)
    summon_battle.actors["boss"] = {"id":"boss","v63_boss_id":"example","v63_custom_boss_ai":true,"v63_summon_ordinal":1,"species_id":"species","race_id":"race","max_hp":1000.0,"stats":{"attack":100.0,"defense":50.0}}
    var summon_row := {"id":"boss/summon/1","side":"monster","tier":"normal","v63_summon_parent":"boss","v63_summon_no_reward":true,"species_id":"species","race_id":"race","max_hp":30.0,"stats":{"attack":30.0,"defense":10.0},"spawn_slot_id":"boss/summon/1","slot_generation":1}
    if not HuntingPveRunV2.valid_saved_boss_summon(summon_battle,summon_row,{"boss":{}},"example"):
        push_error("R24 saved boss summon provenance")
        quit(1)
        return
    summon_row["v63_summon_no_reward"] = false
    if HuntingPveRunV2.valid_saved_boss_summon(summon_battle,summon_row,{"boss":{}},"example"):
        push_error("R24 reject loot bearing summon")
        quit(1)
        return
    var tinh_than := {"side":"disciple","r24_context_effects":[{"channel":"control_duration","condition":"incoming control or seal, only matching allowed tier","effect_tier":"human","value":-0.15}]}
    var control_enemy := {"side":"monster","tier":"boss"}
    if not is_equal_approx(R24EarnedGear.status_context_bonus(tinh_than,control_enemy,"control_duration","slow","water",true,"human"),-0.15) or not is_zero_approx(R24EarnedGear.status_context_bonus(tinh_than,control_enemy,"control_duration","slow","water",true,"immortal")) or not is_zero_approx(R24EarnedGear.status_context_bonus(tinh_than,control_enemy,"control_duration","mark","water",true,"human")):
        push_error("R24 Tinh Than same-tier real control scope")
        quit(1)
        return
    var recovery_scope := {"r24_context_effects":[{"channel":"healing_received","condition":"owned eligible recovery except lifesteal","value":0.12}]}
    if not is_equal_approx(R24EarnedGear.support_factor(recovery_scope,{},"healing_received",true),1.12) or not is_equal_approx(R24EarnedGear.support_factor(recovery_scope,{},"healing_received",false),1.0) or not R24EarnedGear.skill_condition_matches("owned wind or mobility skill",{},{"effect":"mobility"}) or R24EarnedGear.skill_condition_matches("owned wind or mobility skill",{},{"effect":"guard","element":"earth"}):
        push_error("R24 recovery and mobility set event scope")
        quit(1)
        return
    var special_lines: Dictionary = R24EarnedGear.affix_catalogue()["lines"]
    var bound_element := R24EarnedGear.special_affix_binding("qa-item",special_lines["design.affix.weapon.B.5"])
    var bound_tag := R24EarnedGear.special_affix_binding("qa-ring",special_lines["design.affix.ring.B.5"])
    if not CombatStatsV2.ELEMENTS.has(bound_element) or not bound_tag in ["active","ultimate"] or not R24EarnedGear.skill_condition_matches("matching authored element",{"binding":bound_element},{"element":bound_element}) or R24EarnedGear.skill_condition_matches("matching authored element",{"binding":bound_element},{"element":"neutral"}) or not R24EarnedGear.skill_condition_matches("owned tagged skill",{"binding":bound_tag},{"slot":bound_tag}) or R24EarnedGear.skill_condition_matches("owned tagged skill",{"binding":bound_tag},{"slot":"passive"}):
        push_error("R24 special binding scope")
        quit(1)
        return
    var seal_actor := {"side":"disciple","r24_context_effects":[{"channel":"control_duration","condition":"incoming seal of eligible tier reduction","effect_tier":"immortal","value":-0.05}]}
    if not is_equal_approx(R24EarnedGear.status_context_bonus(seal_actor,{"side":"monster"},"control_duration","seal","lightning",true,"immortal"),-0.05) or not is_zero_approx(R24EarnedGear.status_context_bonus(seal_actor,{"side":"monster"},"control_duration","seal","lightning",true,"divine")) or not is_zero_approx(R24EarnedGear.status_context_bonus(seal_actor,{"side":"monster"},"control_duration","slow","lightning",true,"immortal")):
        push_error("R24 exact seal tier and effect scope")
        quit(1)
        return
    var mark_id := "tmb.skill.talisman.phong_an_phu.active_01.human"
    var strike_id := "tmb.skill.talisman.phong_an_phu.active_02.human"
    var combo_actor := {"id":"qa-caster","side":"disciple","v63_skill_loadout":[mark_id,strike_id]}
    var marked_target := {"v63_marks":{"qa-caster":{"owner_id":"qa-caster","skill_id":mark_id,"until":5.0}}}
    if not R24EarnedGear.owned_mark_synergy(combo_actor,marked_target,strike_id,4.0) or R24EarnedGear.owned_mark_synergy(combo_actor,marked_target,mark_id,4.0) or R24EarnedGear.owned_mark_synergy(combo_actor,marked_target,strike_id,5.0):
        push_error("R24 owned distinct skill synergy scope")
        quit(1)
        return
    if not R24EarnedGear.skill_condition_matches("owned cleanse magnitude not tier",{},{"effect":"cleanse"}) or R24EarnedGear.skill_condition_matches("owned cleanse magnitude not tier",{},{"effect":"heal"}):
        push_error("R24 cleanse scope")
        quit(1)
        return
    var formation_effects := [{"channel":"profession_work_speed","condition":"formation eligible complex active stage","value":0.15},{"channel":"profession_xp","condition":"one eligible formation job","value":0.1}]
    if not WorkforceSystem.VALID_PROFESSIONS.has(WorkforceSystem.PROF_FORMATION) or not is_equal_approx(R24EarnedGear.profession_effect_factor(formation_effects,"formation","profession_work_speed",true),1.15) or not is_equal_approx(R24EarnedGear.profession_effect_factor(formation_effects,"formation","profession_xp"),1.1) or not is_equal_approx(R24EarnedGear.profession_effect_factor(formation_effects,"mining","profession_xp"),1.0):
        push_error("R24 formation paid profession scope")
        quit(1)
        return
    var row := R24EarnedGear.definition("design.gear.r01.weapon")
    var base := R24EarnedGear.flat_stats(row,1)
    var maximum := R24EarnedGear.flat_stats(row,12,25)
    if not is_equal_approx(float(maximum["attack"]),4.6*1.495*2.75) or not R24EarnedGear.flat_stats(row,12,26).is_empty() or not R24EarnedGear.flat_stats(row,12,-1).is_empty():
        push_error("R24 +25 stat/cap contract mismatch")
        quit(1)
        return
    var improved := R24EarnedGear.flat_stats(row,12,10)
    if not is_equal_approx(float(base["attack"]),4.6) or not is_equal_approx(float(improved["attack"]),4.6*1.495*1.55):
        push_error("R24 grade/enhancement stats mismatch")
        quit(1)
        return
    # 300 bases x 12 grades x 25 target levels. Costs and stats must be
    # monotone within each item's level progression.
    for base_id in enhancement_bases:
        var basis := R24EarnedGear.definition(str(base_id))
        var tier := R24EarnedGear.EnhancementV2.material_tier(int(basis["realm"]))
        for grade in range(1,13):
            var previous_fee := 0
            var previous_stats := R24EarnedGear.flat_stats(basis,grade,0)
            for target in range(1,26):
                var quote := R24EarnedGear.enhancement_quote(str(base_id),grade,target-1)
                var current_stats := R24EarnedGear.flat_stats(basis,grade,target)
                if not bool(quote.get("ok",false)) or int(quote.get("fee_lt",0)) <= 0 or int(quote["fee_lt"]) < previous_fee or str(quote.get("crystal_id","")) != R24EarnedGear.EnhancementV2.crystal_id(tier):
                    push_error("R24 enhancement V4 earned quote: %s Q%d +%d"%[base_id,grade,target])
                    quit(1)
                    return
                for channel in previous_stats:
                    if float(current_stats.get(channel,0.0)) <= float(previous_stats[channel]):
                        push_error("R24 enhancement V4 stat progression")
                        quit(1)
                        return
                previous_stats = current_stats
                previous_fee = int(quote["fee_lt"])
    for realm in range(1,31):
        var key := "design.gear.r%02d.weapon"%realm
        var plan := R24EarnedGear.enhancement_material_quote(key,"enhance_crystal")
        var start := R24EarnedGear.EnhancementV2.tier_start(realm)
        var canonical := R24EarnedGear.enhancement_material_quote("design.gear.r%02d.weapon"%start,"enhance_crystal")
        var other := R24EarnedGear.enhancement_material_quote("design.gear.r%02d.ring"%realm,"enhance_crystal")
        if plan != canonical or other != canonical or int(plan.get("output_count",0)) != 3+R24EarnedGear.EnhancementV2.material_tier(realm):
            push_error("R24 enhancement V4 same-tier production")
            quit(1)
            return
        for difficulty in range(1,6):
            var supply := R24EarnedGear.EnhancementV2.boss_supply(realm,difficulty)
            var crystal := R24EarnedGear.EnhancementV2.crystal_id(R24EarnedGear.EnhancementV2.material_tier(realm))
            if int(supply.get(crystal,0)) <= 0 or (difficulty > 1 and int(supply[crystal]) <= int(R24EarnedGear.EnhancementV2.boss_supply(realm,difficulty-1)[crystal])):
                push_error("R24 enhancement V4 boss source progression")
                quit(1)
                return
        if realm < 30:
            for level in range(1,26):
                var terms := R24EarnedGear.EnhancementV2.transfer_terms(realm,realm+1,1,12,level,1000)
                var xp := R24EarnedGear.EnhancementV2.xp_threshold(realm,1,level)
                var expected := R24EarnedGear.EnhancementV2.level_for_xp(realm+1,12,xp)
                if not bool(terms.get("ok",false)) or int(terms["target"]) != expected or int(terms["xp"]) != xp or int(terms["target"]) > level or not Dictionary(terms["bom"]).is_empty():
                    push_error("R24 enhancement V4 realm transfer")
                    quit(1)
                    return
    if bool(R24EarnedGear.EnhancementV2.transfer_terms(1,3,1,1,25,1000).get("ok",false)) or bool(R24EarnedGear.EnhancementV2.transfer_terms(1,2,12,1,25,1000).get("ok",false)):
        push_error("R24 enhancement V4 invalid transfer")
        quit(1)
        return
    var plain := R24EarnedGear.enhancement_quote("design.gear.r01.weapon",1,14)
    var protected_plan := R24EarnedGear.enhancement_quote("design.gear.r01.weapon",1,14,1,true)
    var boosted := R24EarnedGear.enhancement_quote("design.gear.r01.weapon",1,14,2,false)
    if not bool(protected_plan.get("ok",false)) or int(protected_plan["fee_lt"]) <= int(plain["fee_lt"]) or Dictionary(protected_plan["protection_bom"]).is_empty() or not is_equal_approx(float(boosted["probability"]),0.80):
        push_error("R24 enhancement protection/boost cost")
        quit(1)
        return
    if int(R24EarnedGear.EnhancementV2.settle_level(14,plain,0.0)["level"]) != 15 or int(R24EarnedGear.EnhancementV2.settle_level(14,plain,0.45)["level"]) != 13 or int(R24EarnedGear.EnhancementV2.settle_level(14,plain,0.9)["level"]) != 14 or int(R24EarnedGear.EnhancementV2.settle_level(14,protected_plan,0.45)["level"]) != 14:
        push_error("R24 enhancement success/downgrade/hold")
        quit(1)
        return
    var max_plan := R24EarnedGear.enhancement_quote("design.gear.r01.weapon",1,24)
    if int(R24EarnedGear.EnhancementV2.settle_level(24,max_plan,0.2)["level"]) != 22 or bool(R24EarnedGear.enhancement_quote("design.gear.r01.weapon",1,25).get("ok",false)):
        push_error("R24 enhancement +25 downgrade/cap")
        quit(1)
        return
    var levels: Dictionary = {}
    for slot in R24EarnedGear.EnhancementV2.SLOTS:
        levels[slot] = 25
        var lines := R24EarnedGear.EnhancementV2.item_sources("test-"+str(slot),str(slot),25)
        if lines.size() != 5 or R24EarnedGear.EnhancementV2.item_sources("test",str(slot),4).size() != 0:
            push_error("R24 enhancement item milestones")
            quit(1)
            return
        for item_source in lines:
            if not CombatStatsV2.valid_source(item_source):
                push_error("R24 enhancement invalid combat source")
                quit(1)
                return
    if R24EarnedGear.EnhancementV2.whole_set_sources(levels).size() != 5:
        push_error("R24 enhancement full set milestones")
        quit(1)
        return
    for set_source in R24EarnedGear.EnhancementV2.whole_set_sources(levels):
        if not CombatStatsV2.valid_source(set_source):
            push_error("R24 enhancement invalid full set source")
            quit(1)
            return
    levels.erase("ring")
    if not R24EarnedGear.EnhancementV2.whole_set_sources(levels).is_empty():
        push_error("R24 enhancement incomplete set bonus")
        quit(1)
        return
    for tier in range(1,6):
        if not ResourceRegistry.new().has(StringName(R24EarnedGear.EnhancementV2.crystal_id(tier))) or not ResourceRegistry.new().has(StringName(R24EarnedGear.EnhancementV2.ward_id(tier))):
            push_error("R24 enhancement unregistered material")
            quit(1)
            return
    var crystal_plan := R24EarnedGear.EnhancementV2.material_order(row,"enhance_crystal")
    var ward_plan := R24EarnedGear.EnhancementV2.material_order(row,"enhance_ward")
    if int(crystal_plan.get("output_count",0)) != 4 or int(ward_plan.get("bom",{}).get("r24.enhance.crystal.1",0)) != 3 or int(protected_plan["bom"].get("r24.enhance.ward.1",0)) != 1:
        push_error("R24 enhancement physical source and protection consumption")
        quit(1)
        return
    var proc := R24EarnedGear.EnhancementV2.proc_source("test","weapon",20)
    var enhancement_actor := {"side":"disciple","r24_context_effects":[proc]}
    if R24EarnedGear.EnhancementV2.ready_proc(enhancement_actor,"keen",0.0).is_empty() or not R24EarnedGear.EnhancementV2.proc_source("test","weapon",19).is_empty():
        push_error("R24 enhancement proc activation")
        quit(1)
        return
    R24EarnedGear.EnhancementV2.commit_proc(enhancement_actor,proc,0.0)
    if not R24EarnedGear.EnhancementV2.ready_proc(enhancement_actor,"keen",11.99).is_empty() or R24EarnedGear.EnhancementV2.ready_proc(enhancement_actor,"keen",12.0).is_empty():
        push_error("R24 enhancement proc cooldown")
        quit(1)
        return
    var invested := {"r24_enhancement":2,"r24_enhancement_investment":{"1":{"id":"r24.enhance.crystal.1","count":4},"2":{"id":"r24.enhance.crystal.1","count":4},"3":{"id":"r24.enhance.crystal.1","count":4}}}
    if int(R24EarnedGear.EnhancementV2.recovered_materials(invested).get("r24.enhance.crystal.1",0)) != 2 or R24EarnedGear.EnhancementV2.retained_investment(invested,1).size() != 1:
        push_error("R24 enhancement recoverable investment")
        quit(1)
        return
    # Actual progress conservation including partial destination level,
    # booster cost, downgrade, and serialized stock (no player grants).
    var p := {"r24_grade":1,"r24_enhancement":0}
    var paid := R24EarnedGear.enhancement_quote("design.gear.r01.weapon",1,0,1)
    var success := R24EarnedGear.EnhancementV2.settle_progress(p,row,paid,{"level":1})
    if int(success.get("xp",0)) != 100 or int(success.get("portable",0)) != 100:
        push_error("R24 V4.1 genuine crystal XP")
        quit(1)
        return
    R24EarnedGear.EnhancementV2.write_progress(p,int(success["xp"]),int(success["portable"]),success["stock"])
    p["r24_enhancement"] = 1
    var serialized = JSON.parse_string(JSON.stringify(p))
    if not serialized is Dictionary or not R24EarnedGear.EnhancementV2.valid_progress(serialized,row) or int(R24EarnedGear.EnhancementV2.progress(serialized,row)["portable"]) != 100:
        push_error("R24 V4.1 XP JSON roundtrip")
        quit(1)
        return
    var lower_xp := R24EarnedGear.EnhancementV2.xp_threshold(1,1,25)
    var upgraded := R24EarnedGear.EnhancementV2.transfer_terms(1,2,1,12,25,1000,lower_xp)
    if int(upgraded.get("target",25)) >= 25 or int(upgraded.get("xp",0)) != lower_xp:
        push_error("R24 V4.1 cheap-item level exploit")
        quit(1)
        return
    var legacy := {"r24_grade":12,"r24_enhancement":25}
    var legacy_progress := R24EarnedGear.EnhancementV2.progress(legacy,row)
    if int(legacy_progress["xp"]) <= 0 or int(legacy_progress["portable"]) != 0:
        push_error("R24 V4.1 legacy level cannot mint portable XP")
        quit(1)
        return
    var high := {"r24_grade":1,"r24_enhancement":14}
    var high_xp := R24EarnedGear.EnhancementV2.xp_threshold(1,1,14)
    R24EarnedGear.EnhancementV2.write_progress(high,high_xp,high_xp,{"r24.enhance.crystal.1":int(high_xp/100)})
    var attempt := R24EarnedGear.enhancement_quote("design.gear.r01.weapon",1,14,2,false,high_xp)
    var down := R24EarnedGear.EnhancementV2.settle_progress(high,row,attempt,{"level":13})
    var keep := R24EarnedGear.EnhancementV2.settle_progress(high,row,attempt,{"level":14})
    var win := R24EarnedGear.EnhancementV2.settle_progress(high,row,attempt,{"level":15})
    if int(down.get("xp",0)) != R24EarnedGear.EnhancementV2.xp_threshold(1,1,13) or int(keep.get("xp",0)) != high_xp or int(win.get("xp",0)) != high_xp+100*int(attempt["base_crystal_count"]):
        push_error("R24 V4.1 failure/protection/boosted success XP")
        quit(1)
        return
    var state := P37Factory.create_state(3031101)
    var before := state.sect.spirit_stones
    if bool(R24EarnedGear.start_build(state,&"no_worker").get("ok",false)) or state.sect.spirit_stones != before:
        push_error("R24 unapproved station creation")
        quit(1)
        return
    for q in range(1,7):
        var created := R24EarnedGear.make_earned_item("design.gear.r01.weapon",q,"qa-quality-%d"%q,"craft","qa-receipt-%d"%q,"qa-roll-%d"%q)
        if created.is_empty() or not R24EarnedGear.valid_item(created) or not R24EarnedGear.current_quality(created):
            push_error("R24 six-grade constructor")
            quit(1)
            return
    for old_q in range(1,13):
        var migrated := R24EarnedGear.make_earned_item("design.gear.r01.weapon",old_q,"qa-old-%d"%old_q,"craft","qa-old-receipt-%d"%old_q,"qa-old-roll-%d"%old_q,false)
        if migrated.is_empty() or not R24EarnedGear.migrate_quality(migrated) or not R24EarnedGear.valid_item(migrated) or int(migrated["r24_grade"]) != R24EarnedGear.six_grade(old_q):
            push_error("R24 six-grade migration "+str(old_q))
            quit(1)
            return
        var snapshot := migrated.duplicate(true)
        if not R24EarnedGear.migrate_quality(migrated) or snapshot != migrated:
            push_error("R24 six-grade migration replay")
            quit(1)
            return
    var cooldown_state := P37Factory.create_state(2048)
    for boss_id in V63HumanSkillCombatSystem.R24_NAMED_BOSS_ROUTES:
        var route: Dictionary = V63HumanSkillCombatSystem.R24_NAMED_BOSS_ROUTES[boss_id]
        var cooldown := V63HumanSkillCombatSystem.ranked_boss_cooldown_ticks(boss_id)
        if cooldown*4 != int(route["cooldown"]):
            push_error("R24 named boss fourfold cooldown "+boss_id)
            quit(1)
            return
        cooldown_state.sect.v2_pve_settlement_receipts = {"qa-terminal":{"v63_boss_id":boss_id,"settled_tick":100}}
        cooldown_state.tick = 100+cooldown-1
        var blocked := V63HumanSkillCombatSystem.ranked_boss_admission(cooldown_state,boss_id,str(route["region"]))
        var marker := V63HumanSkillCombatSystem.ranked_boss_world_status(cooldown_state,boss_id)
        if str(marker.get("phase","")) != "warning" or bool(marker.get("can_challenge",true)) or str(marker.get("region","")) != str(route["region"]):
            push_error("R24 boss territory warning "+boss_id)
            quit(1)
            return
        cooldown_state.tick += 1
        var ready := V63HumanSkillCombatSystem.ranked_boss_admission(cooldown_state,boss_id,str(route["region"]))
        if bool(blocked.get("ok",false)) or int(blocked.get("available_tick",0)) != 100+cooldown or not bool(ready.get("ok",false)):
            push_error("R24 named boss cooldown exact boundary "+boss_id)
            quit(1)
            return
        cooldown_state.sect.v2_pve_settlement_receipts = {"qa-living":{"v63_boss_id":boss_id,"settled_tick":200,"outcome":"defeat","r24_boss_recovery":{"life_id":"qa-life","seed":219,"difficulty":3,"hp_ratio":0.25,"phase":3,"summoned_phase":1}}}
        cooldown_state.tick = 200
        var recovering := V63HumanSkillCombatSystem.ranked_boss_admission(cooldown_state,boss_id,str(route["region"]))
        cooldown_state.tick = 201
        var retry := V63HumanSkillCombatSystem.ranked_boss_admission(cooldown_state,boss_id,str(route["region"]))
        var life: Dictionary = retry.get("recovery",{})
        if bool(recovering.get("ok",false)) or not bool(retry.get("ok",false)) or str(life.get("life_id","")) != "qa-life" or int(life.get("difficulty",0)) != 3 or int(life.get("seed",0)) != 219 or int(life.get("phase",0)) != 3 or not is_equal_approx(float(life.get("hp_ratio",0.0)),0.25+40.0*V63HumanSkillCombatSystem.ranked_boss_recovery_rate(boss_id)):
            push_error("R24 named boss living recovery "+boss_id)
            quit(1)
            return
        cooldown_state.sect.v2_pve_settlement_receipts["qa-living"]["r24_boss_recovery"]["retreated"] = true
        var retreat := V63HumanSkillCombatSystem.ranked_boss_world_status(cooldown_state,boss_id)
        if str(retreat.get("phase","")) != "retreated" or bool(retreat.get("can_challenge",true)) or int(retreat.get("available_tick",0)) != 208:
            push_error("R24 boss retreat schedule "+boss_id)
            quit(1)
            return
        cooldown_state.tick = 208
        if not bool(V63HumanSkillCombatSystem.ranked_boss_world_status(cooldown_state,boss_id).get("can_challenge",false)):
            push_error("R24 boss return same life "+boss_id)
            quit(1)
            return
        var base_spawn := HuntingMapV2.spawn(str(route["region"]),5,"qa-ranked:"+boss_id,219)
        var ranked_spawn := V63HumanSkillCombatSystem.install_boss_spawn(base_spawn,boss_id,true,true)
        if not bool(ranked_spawn.get("ok",false)) or str(ranked_spawn["boss_actor"].get("r24_boss_rank","")) != str(route["rank"]) or int(ranked_spawn["boss_actor"]["realm_index"]) != int(route["realm"]):
            push_error("R24 ranked named boss route "+boss_id+": "+str(ranked_spawn.get("reason","")))
            quit(1)
            return
        if R24EarnedGear.loot_tier(ranked_spawn["boss_actor"]) != ["thu_linh","dai_yeu","yeu_vuong"].find(str(route["rank"]))+2:
            push_error("R24 ranked boss loot tier "+boss_id)
            quit(1)
            return
        if not R24EarnedGear.persisted_values_match(base_spawn["monsters"][1],ranked_spawn["spawn_data"]["monsters"][1]):
            push_error("R24 ranked named boss escort identity "+boss_id)
            quit(1)
            return
    for realm in range(2,30):
        var region := "hunt_r%02d"%realm
        var leader := HuntingMapV2.local_leader(region)
        if leader.is_empty():
            continue
        var cooldown := HuntingMapV2.local_leader_cooldown_ticks(region)
        if cooldown != (30 if realm <= 10 else (45 if realm <= 20 else 60)):
            push_error("R24 local leader cooldown "+region)
            quit(1)
            return
        cooldown_state.sect.v2_pve_settlement_receipts = {"qa-local-terminal":{"r24_local_leader_id":str(leader["id"]),"settled_tick":100}}
        cooldown_state.tick = 100+cooldown-1
        if HuntingMapV2.local_leader_available(cooldown_state,region):
            push_error("R24 local leader prematurely available "+region)
            quit(1)
            return
        cooldown_state.tick += 1
        if not HuntingMapV2.local_leader_available(cooldown_state,region):
            push_error("R24 local leader exact ready tick "+region)
            quit(1)
            return
        cooldown_state.sect.v2_pve_active_runs = {"qa-active":{"region_id":region,"r24_local_leader_id":str(leader["id"])}}
        if HuntingMapV2.local_leader_available(cooldown_state,region):
            push_error("R24 local leader duplicate life "+region)
            quit(1)
            return
        cooldown_state.sect.v2_pve_active_runs.clear()
    var loot_state := P37Factory.create_state(2034)
    loot_state.sect.equipment_enabled = true
    var initial_items := loot_state.sect.equipment_items.duplicate(true)
    var delivered_ids: Array = []
    var loot_economy := EconomySystem.new()
    loot_economy.enable_v1(loot_state)
    loot_economy.configure_v1(loot_state,"r24_funded_jobs",true)
    for r in range(1,31):
        var mob := {"id":"qa-boss-%d"%r,"realm_index":r,"tier":"boss","r24_boss_rank":"yeu_vuong"}
        var planned := R24EarnedGear.plan_equipment_loot(loot_state,"qa-region-%d"%r,[mob],"qa-verified-%d"%r)
        var replay := R24EarnedGear.plan_equipment_loot(loot_state,"qa-region-%d"%r,[mob],"qa-verified-%d"%r)
        if not bool(planned.get("ok",false)) or planned != replay or Dictionary(planned.get("gear",{})).size() != 1:
            push_error("R24 deterministic loot pool realm "+str(r))
            quit(1)
            return
        var acquired := R24EarnedGear.deliver_equipment_loot(loot_state,planned)
        if acquired.size() != 1 or delivered_ids.has(acquired[0]) or initial_items.has(acquired[0]):
            push_error("R24 distinct loot delivery realm "+str(r))
            quit(1)
            return
        delivered_ids.append(acquired[0])
        var gear_item: Dictionary = loot_state.sect.equipment_items.get(acquired[0],{})
        if not R24EarnedGear.valid_item(gear_item) or int(R24EarnedGear.definition(str(gear_item["recipe_id"]))["realm"]) != r or int(gear_item["r24_grade"]) < 4 or str(gear_item["r24_source_kind"]) != "loot" or gear_item.has("r24_paid_base_bom"):
            push_error("R24 loot instance ownership/provenance")
            quit(1)
            return
        if not R24EarnedGear.deliver_equipment_loot(loot_state,planned).is_empty():
            push_error("R24 duplicate loot delivery")
            quit(1)
            return
    var capped := loot_state.sect.r24_equipment_loot_budget
    capped["hour"] = floori(float(loot_state.tick)/60.0)
    capped["total"] = 24
    capped["regions"] = {"qa-region":6}
    var normal_plan := R24EarnedGear.plan_equipment_loot(loot_state,"qa-region",[{"id":"qa-normal","realm_index":1,"tier":"normal"}],"qa-capped")
    if not Dictionary(normal_plan.get("gear",{})).is_empty():
        push_error("R24 shared ordinary loot cap")
        quit(1)
        return
    # Test the production Save/Load codec, not lossy plain JSON floats.
    var save_path := "user://qa_r24_loot_roundtrip.json"
    var saves := SaveService.new()
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(save_path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+suffix))
    if saves.save_to_path(loot_state,save_path) != OK:
        push_error("R24 loot save roundtrip: save failed")
        quit(1)
        return
    var loot_loaded := saves.load_from_path(save_path)
    for suffix in ["",".bak",".tmp"]:
        if FileAccess.file_exists(save_path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+suffix))
    if loot_loaded == null:
        push_error("R24 loot save roundtrip: decode rejected")
        quit(1)
        return
    if delivered_ids.size() != 30 or loot_loaded.sect.equipment_items.size() != initial_items.size()+30 or loot_loaded.sect.equipment_items.size() != loot_state.sect.equipment_items.size():
        push_error("R24 loot save roundtrip: item count initial=%d before=%d after=%d"%[initial_items.size(),loot_state.sect.equipment_items.size(),loot_loaded.sect.equipment_items.size()])
        quit(1)
        return
    for id in loot_state.sect.equipment_items:
        if not loot_loaded.sect.equipment_items.has(id):
            push_error("R24 loot save roundtrip: missing "+str(id))
            quit(1)
            return
    for id in delivered_ids:
        var loaded_item: Dictionary = loot_loaded.sect.equipment_items[id]
        if not R24EarnedGear.valid_item(loaded_item) or not R24EarnedGear.persisted_values_match(loaded_item,loot_state.sect.equipment_items[id]):
            push_error("R24 loot save roundtrip: changed earned item "+str(id))
            quit(1)
            return
    if not R24EarnedGear.persisted_values_match(loot_loaded.sect.r24_equipment_loot_budget,loot_state.sect.r24_equipment_loot_budget):
        push_error("R24 loot save roundtrip: budget mismatch")
        quit(1)
        return
    if not R24EarnedGear.persisted_values_match({"a":[1,0.12345678901234567]},{"a":[1.0,0.12345678901234567]}) or R24EarnedGear.persisted_values_match({"a":[1,0.12345678901234567]},{"a":[1.0,0.12345678901234667]}) or R24EarnedGear.persisted_values_match({"a":1},{"a":"1"}) or R24EarnedGear.persisted_values_match({"a":1},{"a":1,"b":0}):
        push_error("R24 exact persisted value comparison regression")
        quit(1)
        return
    print("R24 six-grade construction, migration and loot plan PASS")
    print("R24 catalogue, flat scaling, closed admission PASS")
    quit(0)
