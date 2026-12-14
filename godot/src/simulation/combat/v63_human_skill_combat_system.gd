class_name V63HumanSkillCombatSystem
extends RefCounted

const ContactGeometryV1 = preload("res://src/simulation/combat/combat_contact_geometry_v1.gd")

const CATALOGUE_PATH := "res://data/combat/v63_human_combat_catalog.json"
const MAX_SKILLS_PER_DISCIPLE := 12
const MAX_TARGETS := 3
const POISON_OWNER_CAP := 5
const POISON_BOSS_TARGET_CAP := 30
const POISON_TICK_INTERVAL_SECONDS := 1.0
const EFFECTS := ["damage","poison","guard","heal","cleanse","mark","consume_poison","mobility","slow","formation_zone","passive","innate"]
const BOW_LINE_RANGE_SKILL_IDS := [
    "tmb.skill.bow.liep_anh.ultimate.divine.b",
    "tmb.skill.bow.liep_anh.ultimate.rare.b"
]
static var _catalogue_cache: Dictionary = {}

static func load_catalogue(path: String = CATALOGUE_PATH) -> Dictionary:
    if path == CATALOGUE_PATH and not _catalogue_cache.is_empty():
        return {"ok":true,"errors":[],"data":_catalogue_cache.duplicate(true)}
    var file := FileAccess.open(path,FileAccess.READ)
    if file == null:
        return {"ok":false,"errors":["cannot_open_human_combat_catalogue"],"data":{}}
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if not (parsed is Dictionary):
        return {"ok":false,"errors":["human_combat_catalogue_not_object"],"data":{}}
    var errors := validate_catalogue(parsed)
    if errors.is_empty() and path == CATALOGUE_PATH:
        _catalogue_cache = parsed.duplicate(true)
    return {"ok":errors.is_empty(),"errors":errors,"data":parsed}

static func validate_catalogue(data: Dictionary) -> Array[String]:
    var errors: Array[String] = []
    if int(data.get("schema_version",-1)) != 2 or bool(data.get("enabled",true)):
        errors.append("bad_human_combat_schema_or_release_gate")
    var skills = data.get("skills",null)
    var bosses = data.get("bosses",null)
    var branches = data.get("branches",null)
    if not (skills is Array) or not (bosses is Array) or not (branches is Array):
        errors.append("missing_human_combat_arrays")
        return errors
    var branch_ids: Dictionary = {}
    for branch in branches:
        var branch_id := str(branch.get("id","")) if branch is Dictionary else ""
        if not _valid_slug(branch_id) or branch_ids.has(branch_id):
            errors.append("bad_or_duplicate_human_branch:"+branch_id)
        branch_ids[branch_id] = true
    if branch_ids.size() != 9:
        errors.append("human_branch_count_not_nine")
    var ids: Dictionary = {}
    for skill in skills:
        if not (skill is Dictionary):
            errors.append("human_skill_not_object")
            continue
        var id := str(skill.get("id",""))
        var slot := str(skill.get("slot",""))
        var effect := str(skill.get("effect",""))
        if not _valid_id(id) or ids.has(id):
            errors.append("bad_or_duplicate_human_skill:"+id)
        ids[id] = true
        if str(skill.get("tier","")) != "human" or not EFFECTS.has(effect):
            errors.append("unsupported_human_skill:"+id)
        if slot not in ["basic","active","ultimate","mobility","passive","innate"]:
            errors.append("bad_human_skill_slot:"+id)
        if not str(skill.get("branch","")).is_empty() and not branch_ids.has(str(skill.branch)):
            errors.append("unknown_human_skill_branch:"+id)
        if bool(skill.get("archivable",false)) != (slot != "innate") or (slot != "innate" and str(skill.get("source_codex_id","")).is_empty()):
            errors.append("human_skill_archive_mismatch:"+id)
        if float(skill.get("damage_ratio",0.0)) <= 0.0 or float(skill.get("range",0.0)) <= 0.0 or float(skill.get("cooldown",0.0)) <= 0.0 or float(skill.get("cast_time",-1.0)) < 0.0 or not CombatStatsV2.ELEMENTS.has(str(skill.get("element",""))):
            errors.append("human_skill_bad_action_values:"+id)
        if not ["single_target","circle","line"].has(str(skill.get("shape",""))) or float(skill.get("radius",0.0)) < 0.0 or int(skill.get("target_limit",0)) < 1 or int(skill.get("target_limit",0)) > MAX_TARGETS:
            errors.append("human_skill_bad_shape_or_bounds:"+id)
        if effect in ["passive","innate"] and not (skill.get("passive_modifiers",null) is Dictionary):
            errors.append("human_skill_missing_passive_data:"+id)
    if skills.size() != 105:
        errors.append("human_skill_coverage_not_105")
    var boss_ids: Dictionary = {}
    for boss in bosses:
        if not (boss is Dictionary):
            errors.append("human_boss_not_object")
            continue
        var boss_id := str(boss.get("id",""))
        if not _valid_id(boss_id) or boss_ids.has(boss_id) or str(boss.get("tier_band","")) != "human":
            errors.append("bad_or_duplicate_human_boss:"+boss_id)
        boss_ids[boss_id] = true
        if not MonsterCatalogueV2.SPECIES.has(str(boss.get("origin_species_id",""))):
            errors.append("human_boss_missing_source_species:"+boss_id)
        var thresholds = boss.get("phase_thresholds",[])
        if not (thresholds is Array) or thresholds.size() != 2 or float(thresholds[0]) >= 1.0 or float(thresholds[0]) <= float(thresholds[1]) or float(thresholds[1]) <= 0.0:
            errors.append("human_boss_bad_phases:"+boss_id)
        var observed: Array = []
        for action in boss.get("skills",[]):
            if not (action is Dictionary):
                errors.append("human_boss_action_not_object:"+boss_id)
                continue
            var action_id := str(action.get("id",""))
            if not action_id.begins_with("tmb.bossskill.") or observed.has(action_id) or not EFFECTS.has(str(action.get("effect",""))):
                errors.append("bad_human_boss_action:"+action_id)
            observed.append(action_id)
            if float(action.get("damage_ratio",0.0)) <= 0.0 or float(action.get("range",0.0)) <= 0.0 or float(action.get("cast_time",0.0)) <= 0.0 or float(action.get("cooldown",0.0)) <= 0.0:
                errors.append("bad_human_boss_action_values:"+action_id)
        if observed.size() < 3 or boss.get("skill_ids",[]) != observed:
            errors.append("human_boss_action_index_mismatch:"+boss_id)
    if bosses.size() != 3:
        errors.append("human_boss_coverage_not_three")
    return errors

static func is_enabled(state: SimulationState, preview_overrides: Dictionary = {}) -> bool:
    return state != null and state.sect.v63_skill_combat_opt_in and V63FeatureGates.is_enabled("human_skill_combat",preview_overrides)

static var _all_skill_definition_cache: Dictionary = {}

static func skill_definitions() -> Dictionary:
    if not _all_skill_definition_cache.is_empty():
        return _all_skill_definition_cache.duplicate(true)
    var result: Dictionary = {}
    var all_loaded := true
    var loaded := load_catalogue()
    if bool(loaded.get("ok",false)):
        for row in loaded.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    var immortal := V63ImmortalSkillCombatSystem.load_catalogue()
    if bool(immortal.get("ok",false)):
        for row in immortal.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    var divine := V63DivineSkillCombatSystem.load_catalogue()
    if bool(divine.get("ok", false)):
        for row in divine.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    var sword := V63SwordSkillCombatSystem.load_catalogue()
    if bool(sword.get("ok", false)):
        for row in sword.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    var blade := V63BladeSkillCombatSystem.load_catalogue()
    if bool(blade.get("ok", false)):
        for row in blade.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    var spear := V63SpearSkillCombatSystem.load_catalogue()
    if bool(spear.get("ok", false)):
        for row in spear.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    var dual_blade := V63DualBladeSkillCombatSystem.load_catalogue()
    if bool(dual_blade.get("ok", false)):
        for row in dual_blade.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    var palm := V63PalmSkillCombatSystem.load_catalogue()
    if bool(palm.get("ok", false)):
        for row in palm.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    var talisman := V63TalismanSkillCombatSystem.load_catalogue()
    if bool(talisman.get("ok",false)):
        for row in talisman.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    var curse := V63CurseSkillCombatSystem.load_catalogue()
    if bool(curse.get("ok",false)):
        for row in curse.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    var formation := V63FormationSkillCombatSystem.load_catalogue()
    if bool(formation.get("ok",false)):
        for row in formation.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    var summon := V63SummonSkillCombatSystem.load_catalogue()
    if bool(summon.get("ok",false)):
        for row in summon.data.skills:
            result[str(row.id)] = row.duplicate(true)
    else:
        all_loaded = false
    if all_loaded:
        _all_skill_definition_cache = result.duplicate(true)
    return result

static func skill_definition(skill_id: String) -> Dictionary:
    if _all_skill_definition_cache.is_empty():
        skill_definitions()
    var definition: Dictionary = _all_skill_definition_cache.get(skill_id,{})
    return definition.duplicate(true)

static func branch_definitions() -> Dictionary:
    var result: Dictionary = {}
    var loaded := load_catalogue()
    if bool(loaded.get("ok",false)):
        for row in loaded.data.branches:
            result[str(row.id)] = row.duplicate(true)
    var immortal := V63ImmortalSkillCombatSystem.branch_definitions()
    for branch_id in immortal.keys():
        var row: Dictionary = immortal[branch_id].duplicate(true)
        row["innate_node_id"] = str(result.get(branch_id, {}).get("innate_node_id", ""))
        result[str(branch_id)] = row
    var sword := V63SwordSkillCombatSystem.branch_definitions()
    for branch_id in sword.keys():
        result[str(branch_id)] = sword[branch_id].duplicate(true)
    var blade := V63BladeSkillCombatSystem.branch_definitions()
    for branch_id in blade.keys():
        result[str(branch_id)] = blade[branch_id].duplicate(true)
    var spear := V63SpearSkillCombatSystem.branch_definitions()
    for branch_id in spear.keys():
        result[str(branch_id)] = spear[branch_id].duplicate(true)
    var dual_blade := V63DualBladeSkillCombatSystem.branch_definitions()
    for branch_id in dual_blade.keys():
        result[str(branch_id)] = dual_blade[branch_id].duplicate(true)
    var palm := V63PalmSkillCombatSystem.branch_definitions()
    for branch_id in palm.keys():
        result[str(branch_id)] = palm[branch_id].duplicate(true)
    var talisman := V63TalismanSkillCombatSystem.branch_definitions()
    for branch_id in talisman.keys():
        result[str(branch_id)] = talisman[branch_id].duplicate(true)
    var curse := V63CurseSkillCombatSystem.branch_definitions()
    for branch_id in curse.keys():
        result[str(branch_id)] = curse[branch_id].duplicate(true)
    var formation := V63FormationSkillCombatSystem.branch_definitions()
    for branch_id in formation.keys():
        result[str(branch_id)] = formation[branch_id].duplicate(true)
    var summon := V63SummonSkillCombatSystem.branch_definitions()
    for branch_id in summon.keys():
        result[str(branch_id)] = summon[branch_id].duplicate(true)
    return result

static func boss_definition(boss_id: String) -> Dictionary:
    var loaded := load_catalogue()
    if not bool(loaded.get("ok",false)):
        return {}
    for row in loaded.data.bosses:
        if str(row.id) == boss_id:
            return row.duplicate(true)
    var immortal := V63ImmortalSkillCombatSystem.boss_definition(boss_id)
    return immortal if not immortal.is_empty() else V63DivineSkillCombatSystem.boss_definition(boss_id)

static func boss_skill_definitions(boss_id: String) -> Dictionary:
    var result: Dictionary = {}
    for row in boss_definition(boss_id).get("skills",[]):
        result[str(row.id)] = row.duplicate(true)
    return result

# E3: local sect instruction for the nine previously source-pending schools.
# This is an explicit original gameplay rule, not an archived external codex.
const SECT_TRAINING_SCHOOLS := ["sword","blade","spear","dual_blade","palm","talisman","curse","formation","summon"]

static func is_sect_training_skill(definition: Dictionary) -> bool:
    if str(definition.get("school","")) not in SECT_TRAINING_SCHOOLS or bool(definition.get("archivable",false)):
        return false
    var generation := str(definition.get("generation",""))
    var slot := str(definition.get("slot",""))
    if generation == "human":
        return slot in ["basic","mobility","active","ultimate","passive"]
    # E4 ordinary successors plus explicitly sourced R24 rare replacements.
    var variant := str(definition.get("variant_type",""))
    var rare := generation == "divine" and variant == "rare_replacement" and bool(V63LearningSystem.r24_skill_routes().get(str(definition.get("id","")),{}).get("r24_rare_study",false))
    return generation in ["immortal","divine"] and slot in ["active","ultimate","passive"] \
        and (variant == "successor" or rare) \
        and str(definition.get("lineage","")) in ["a","b"] \
        and not str(definition.get("parent_skill_id","")).is_empty()

static func sect_training_required_floor(definition: Dictionary) -> int:
    if not is_sect_training_skill(definition):
        return 0
    var slot := str(definition.get("slot",""))
    match str(definition.get("generation","")):
        "immortal": return 101
        "divine": return 201
    if slot == "basic":
        return 1
    if slot == "mobility":
        return 2
    if slot == "ultimate":
        return 10
    var parts := str(definition.get("id","")).split(".")
    for part in parts:
        if str(part).begins_with(slot+"_"):
            var ordinal := int(str(part).get_slice("_",1))
            return clampi(ordinal*2-1 if slot == "active" else ordinal*2,1,10)
    return 10

static func sect_training_offer(state: SimulationState, disciple: DiscipleState, definition: Dictionary, overrides: Dictionary = {}) -> Dictionary:
    if not is_sect_training_skill(definition):
        return _failure("not_sect_training_skill")
    if str(definition.get("variant_type","")) == "rare_replacement" and not V63LearningSystem.uses_r24_skill_study(state,str(definition.get("id",""))):
        return _failure("r24_rare_study_disabled")
    if not is_enabled(state,overrides) or not state.sect.v63_learning_opt_in or not V63FeatureGates.is_enabled("sect_school_training",overrides):
        return _failure("sect_training_opt_in_required")
    if disciple == null or not state.disciples.has(disciple.id):
        return _failure("unknown_disciple")
    var branch: Dictionary = branch_definitions().get(str(disciple.v63_combat_branch_id),{})
    var selected := str(disciple.v63_combat_branch_id)
    var owner_branch := str(definition.get("branch",""))
    if selected.is_empty() or str(branch.get("school","")) != str(definition.get("school","")) or (not owner_branch.is_empty() and owner_branch != selected):
        return _failure("skill_belongs_to_other_branch")
    if disciple.region_id != &"sect" or not disciple.active_pve_encounter_id.is_empty() or disciple.injury_level != 0 or disciple.hp <= 0.0:
        return _failure("disciple_not_available")
    var required := sect_training_required_floor(definition)
    var progress := DiscipleRealmProgressV2.current(disciple)
    var floor_index := 1
    if bool(progress.get("ok",false)):
        floor_index = int(progress.get("cultivation_global_floor",1))
    # Legacy founders may learn the initial moves; do not invent V2 progression.
    if floor_index < required and not disciple.v63_learned_skill_nodes.has(str(definition.get("id",""))):
        return {"ok":false,"reason":"sect_training_floor_required","required_floor":required,"current_floor":floor_index}
    var generation := str(definition.get("generation","human"))
    if generation != "human":
        var parent_id := str(definition.get("parent_skill_id",""))
        var parent := skill_definition(parent_id)
        if parent.is_empty() or str(parent.get("family_id","")) != str(definition.get("family_id","")) \
                or not disciple.v63_learned_skill_nodes.has(parent_id):
            return {"ok":false,"reason":"sect_training_predecessor_required","parent_skill_id":parent_id}
        if generation == "divine" and not V63FeatureGates.is_enabled("divine_skill_combat",overrides):
            return _failure("divine_skill_combat_disabled")
    return {"ok":true,"required_floor":required,"current_floor":floor_index}

static func learn_skill(state: SimulationState, disciple: DiscipleState, skill_id: String, preview_overrides: Dictionary = {}) -> Dictionary:
    if not is_enabled(state,preview_overrides):
        return _failure("human_skill_combat_disabled")
    if disciple == null or not state.disciples.has(disciple.id):
        return _failure("unknown_disciple")
    var definition := skill_definition(skill_id)
    if is_sect_training_skill(definition) and V63FeatureGates.is_enabled("sect_school_training",preview_overrides):
        var offer := sect_training_offer(state,disciple,definition,preview_overrides)
        if not bool(offer.get("ok",false)):
            return offer
        if disciple.v63_learned_skill_nodes.has(skill_id):
            return {"ok":true,"duplicate":true,"skill_id":skill_id}
        if V63LearningSystem.uses_r24_skill_study(state,skill_id):
            var request := "r24skill:%d:%s:%s"%[state.sect.v63_learning_event_count,str(disciple.id).sha256_text().substr(0,16),skill_id.sha256_text().substr(0,16)]
            return V63LearningSystem.new().start_study(state,disciple,StringName(skill_id),request,preview_overrides)
        var source_kind := "sect_training_e3" if str(definition.get("generation","")) == "human" else "sect_training_e4"
        disciple.v63_learned_skill_nodes[skill_id] = {"source_kind":source_kind,
            "source_codex_id":"","learned_tick":maxi(state.tick,0),"mastery_xp":0.0,"level":1,
            "branch_id":str(definition.get("branch",""))}
        return {"ok":true,"skill_id":skill_id,"source_kind":source_kind}
    if str(definition.get("school", "")) == "sword":
        return V63SwordSkillCombatSystem.can_learn(definition)
    if str(definition.get("school", "")) == "blade":
        return V63BladeSkillCombatSystem.can_learn(definition)
    if str(definition.get("school", "")) == "spear":
        return V63SpearSkillCombatSystem.can_learn(definition)
    if str(definition.get("school", "")) == "dual_blade":
        return V63DualBladeSkillCombatSystem.can_learn(definition)
    if str(definition.get("school", "")) == "palm":
        return V63PalmSkillCombatSystem.can_learn(definition)
    if str(definition.get("school", "")) == "talisman":
        return V63TalismanSkillCombatSystem.can_learn(definition)
    if str(definition.get("school", "")) == "curse":
        return V63CurseSkillCombatSystem.can_learn(definition)
    if str(definition.get("school", "")) == "formation":
        return V63FormationSkillCombatSystem.can_learn(definition)
    if str(definition.get("school", "")) == "summon":
        return V63SummonSkillCombatSystem.can_learn(definition)
    if definition.is_empty() or not bool(definition.get("archivable",false)):
        return _failure("unknown_or_derived_human_skill")
    var codex_id := str(definition.get("source_codex_id",""))
    if not V63SectArchiveSystem.transmission_available_for_disciple(state,disciple.id,codex_id,preview_overrides):
        return _failure("required_manual_not_archived")
    if str(definition.get("generation", "human")) == "immortal" \
        and not V63LearningSystem.lineage_study_complete(disciple, str(definition.get("branch", "")), str(definition.get("lineage", ""))):
        return _failure("immortal_lineage_study_incomplete")
    if str(definition.get("generation", "")) == "divine":
        if not V63FeatureGates.is_enabled("divine_skill_combat", preview_overrides):
            return _failure("divine_skill_combat_disabled")
        if V63LearningSystem.divine_lineage_stage(disciple, str(definition.branch), str(definition.lineage)) < int(definition.get("required_divine_stage", 1)):
            return _failure("divine_lineage_study_incomplete")
    # Existing saved high-tier skills are grandfathered by the duplicate path.
    # New study in opted-in V63 requires the exact predecessor of the family,
    # not an unrelated high-tier spell with a similar name.
    if disciple.v63_learned_skill_nodes.has(skill_id):
        return {"ok":true,"duplicate":true,"skill_id":skill_id}
    if V63FeatureGates.is_enabled("poison_evolution_strict", preview_overrides) \
            and not V63PoisonEvolutionV1.predecessor_ready(definition, disciple.v63_learned_skill_nodes):
        return _failure("poison_predecessor_not_learned")
    disciple.v63_learned_skill_nodes[skill_id] = {"source_codex_id":codex_id,"learned_tick":maxi(state.tick,0),"mastery_xp":0.0,"level":1,"branch_id":str(definition.get("branch",""))}
    return {"ok":true,"skill_id":skill_id,"codex_id":codex_id}

# Rare replacements require the learner's own completed, durable paid study.
static func rare_study_owned(state: SimulationState, disciple: DiscipleState, skill_id: String) -> bool:
    var route: Dictionary = V63LearningSystem.r24_skill_routes().get(skill_id,{})
    if not bool(route.get("r24_rare_study",false)):
        return false
    var record: Dictionary = disciple.v63_learned_skill_nodes.get(skill_id,{})
    var job_id := str(record.get("r24_study_job_id",""))
    if job_id.is_empty() or not disciple.v63_learned_skill_nodes.has(str(route.get("required_parent_node",""))):
        return false
    var receipt: Dictionary = state.sect.v63_learning_operation_receipts.get("study:complete:"+job_id,{})
    return str(receipt.get("operation","")) == "study_completed" and str(receipt.get("disciple_id","")) == str(disciple.id) and str(receipt.get("technique_id","")) == skill_id and str(receipt.get("job_id","")) == job_id

static func equip_skill(state: SimulationState, disciple: DiscipleState, skill_id: String, preview_overrides: Dictionary = {}) -> Dictionary:
    if not is_enabled(state,preview_overrides):
        return _failure("human_skill_combat_disabled")
    if disciple == null or not state.disciples.has(disciple.id):
        return _failure("unknown_disciple")
    var definition := skill_definition(skill_id)
    if definition.is_empty() or not disciple.v63_learned_skill_nodes.has(skill_id):
        return _failure("skill_not_personally_learned")
    if str(definition.get("variant_type","")) == "rare_replacement" and not rare_study_owned(state,disciple,skill_id):
        return _failure("rare_skill_completed_study_required")
    if is_sect_training_skill(definition):
        var offer := sect_training_offer(state,disciple,definition,preview_overrides)
        if not bool(offer.get("ok",false)):
            return offer
    elif not bool(definition.get("archivable",false)):
        return _failure("skill_not_personally_learned")
    if disciple.v63_equipped_skill_ids.has(skill_id):
        return {"ok":true,"duplicate":true,"skill_id":skill_id}
    var branch := str(definition.get("branch",""))
    var selected := str(disciple.v63_combat_branch_id)
    if not branch.is_empty() and not selected.is_empty() and branch != selected:
        return _failure("skill_belongs_to_other_branch")
    var slot := str(definition.get("slot",""))
    var limit := 4 if slot == "active" else (5 if slot == "passive" else 1)
    var replacement_ids: Array[String] = []
    var lineage := str(definition.get("lineage", "base"))
    for raw_old_id in disciple.v63_equipped_skill_ids:
        var old_id := str(raw_old_id)
        var old_definition := skill_definition(old_id)
        var same_family := str(old_definition.get("family_id", "")) == str(definition.get("family_id", ""))
        var switching_immortal_lineage := str(definition.get("generation", "")) in ["immortal", "divine"] \
            and str(old_definition.get("generation", "")) in ["immortal", "divine"] \
            and str(old_definition.get("branch", "")) == branch \
            and str(old_definition.get("lineage", "base")) != lineage
        if same_family or switching_immortal_lineage:
            replacement_ids.append(old_id)
    var count := 0
    for old_id in disciple.v63_equipped_skill_ids:
        if not replacement_ids.has(str(old_id)) and str(skill_definition(str(old_id)).get("slot","")) == slot:
            count += 1
    if count >= limit or disciple.v63_equipped_skill_ids.size() - replacement_ids.size() >= MAX_SKILLS_PER_DISCIPLE:
        return _failure("skill_slot_full")
    for old_id in replacement_ids:
        disciple.v63_equipped_skill_ids.erase(old_id)
    disciple.v63_equipped_skill_ids.append(skill_id)
    disciple.v63_equipped_skill_ids.sort()
    if not branch.is_empty() and selected.is_empty():
        disciple.v63_combat_branch_id = StringName(branch)
    return {"ok":true,"skill_id":skill_id,"slot":slot,"branch_id":str(disciple.v63_combat_branch_id),"replaced_skill_ids":replacement_ids}

static func attach_disciple_loadout(state: SimulationState, actor: Dictionary, preview_overrides: Dictionary = {}) -> Dictionary:
    if not is_enabled(state,preview_overrides):
        return {"ok":true,"attached":false}
    var id := StringName(str(actor.get("id","")))
    if not state.disciples.has(id):
        return _failure("unknown_disciple")
    var disciple: DiscipleState = state.disciples[id]
    actor["v63_sword_combat_enabled"] = V63FeatureGates.is_enabled("sword_skill_combat",preview_overrides)
    actor["v63_blade_combat_enabled"] = V63FeatureGates.is_enabled("blade_skill_combat",preview_overrides)
    actor["v63_spear_combat_enabled"] = V63FeatureGates.is_enabled("spear_skill_combat",preview_overrides)
    actor["v63_dual_blade_combat_enabled"] = V63FeatureGates.is_enabled("dual_blade_skill_combat",preview_overrides)
    actor["v63_palm_combat_enabled"] = V63FeatureGates.is_enabled("palm_skill_combat",preview_overrides)
    actor["v63_talisman_combat_enabled"] = V63FeatureGates.is_enabled("talisman_skill_combat",preview_overrides)
    actor["v63_curse_combat_enabled"] = V63FeatureGates.is_enabled("curse_skill_combat",preview_overrides)
    actor["v63_formation_combat_enabled"] = V63FeatureGates.is_enabled("formation_skill_combat",preview_overrides)
    actor["v63_summon_combat_enabled"] = V63FeatureGates.is_enabled("summon_skill_combat",preview_overrides)
    var definitions := skill_definitions()
    var skills: Array = []
    var passives: Array = []
    var immortal_lineage := ""
    var divine_lineage := ""
    for raw_id in disciple.v63_equipped_skill_ids:
        var skill_id := str(raw_id)
        if disciple.v63_learned_skill_nodes.has(skill_id) and definitions.has(skill_id):
            if str(definitions[skill_id].get("variant_type","")) == "rare_replacement" and not rare_study_owned(state,disciple,skill_id):
                continue
            if is_sect_training_skill(definitions[skill_id]) and not V63FeatureGates.is_enabled("sect_school_training",preview_overrides):
                continue
            if str(definitions[skill_id].get("generation", "")) == "divine":
                if not V63FeatureGates.is_enabled("divine_skill_combat", preview_overrides):
                    continue
                divine_lineage = str(definitions[skill_id].get("lineage", ""))
            skills.append(skill_id)
            if str(definitions[skill_id].get("slot","")) == "passive":
                passives.append(skill_id)
            if str(definitions[skill_id].get("generation", "")) == "immortal":
                immortal_lineage = str(definitions[skill_id].get("lineage", ""))
    var branch: Dictionary = branch_definitions().get(str(disciple.v63_combat_branch_id),{})
    if not branch.is_empty() and immortal_lineage in ["a", "b"]:
        var school := str(branch.get("school", ""))
        for index in range(skills.size() - 1, -1, -1):
            var equipped: Dictionary = definitions.get(str(skills[index]), {})
            if str(equipped.get("slot", "")) in ["basic", "mobility"]:
                skills.remove_at(index)
        skills.append("tmb.skill.%s.basic.immortal.base" % school)
        skills.append("tmb.skill.%s.mobility.immortal.base" % school)
    if divine_lineage in ["a", "b"]:
        var divine_branch: Dictionary = V63DivineSkillCombatSystem.branch_definitions().get(str(disciple.v63_combat_branch_id), {})
        if divine_branch.is_empty():
            divine_branch = branch_definitions().get(str(disciple.v63_combat_branch_id), {})
        if divine_branch.is_empty():
            return _failure("divine_branch_definition_missing")
        for index in range(skills.size() - 1, -1, -1):
            if str(definitions[str(skills[index])].get("slot", "")) in ["basic", "mobility"]:
                skills.remove_at(index)
        skills.append("tmb.skill.%s.basic.divine.base" % str(divine_branch.school))
        skills.append("tmb.skill.%s.mobility.divine.base" % str(divine_branch.school))
        actor["v63_divine_innate_id"] = str(divine_branch.divine_innate_node_ids[divine_lineage])
    skills.sort()
    actor["v63_skill_loadout"] = skills
    actor["v63_passive_ids"] = passives
    actor["v63_combat_branch_id"] = str(disciple.v63_combat_branch_id)
    if not branch.is_empty():
        actor["v63_innate_skill_id"] = str(branch.get("innate_node_ids", {}).get(immortal_lineage, branch.get("innate_node_id", "")))
    if not divine_lineage.is_empty():
        actor["v63_innate_skill_id"] = str(actor.v63_divine_innate_id)
    actor["v63_combat_lineage"] = divine_lineage if not divine_lineage.is_empty() else immortal_lineage
    actor["v63_skill_ready"] = {}
    actor["v63_combat_enabled"] = true
    actor["r24_technique_effects"] = V63LearningSystem.combat_effects(state,disciple)
    actor["r24_earned_practice"] = EconomySystem.new().r24_funded_jobs_enabled(state) and state.sect.v63_learning_opt_in
    if V63FeatureGates.is_enabled("spiritual_root_v2", preview_overrides):
        if not bool(actor.get("v63_spiritual_root_enabled", false)):
            return _failure("spiritual_root_v2_not_applied_to_combat_loadout")
        var root_values: Dictionary = actor.get("v63_root_values", {}).duplicate(true)
        var root_factors: Dictionary = {}
        var root_mastery_factors: Dictionary = {}
        var factor_ids: Array = skills.duplicate()
        var innate_for_root := str(actor.get("v63_innate_skill_id", ""))
        if not innate_for_root.is_empty() and not factor_ids.has(innate_for_root):
            factor_ids.append(innate_for_root)
        for factor_id_value in factor_ids:
            var factor_id := str(factor_id_value)
            var definition: Dictionary = definitions.get(factor_id, {})
            if definition.is_empty():
                continue
            var root_factor := V63SpiritualRootEvaluator.skill_effect_factor(root_values, definition)
            if not bool(root_factor.get("ok", false)):
                return _failure("invalid_spiritual_root_skill_factor:" + factor_id)
            var factor := float(root_factor.get("factor", 1.0))
            if factor > 1.0:
                root_factors[factor_id] = factor
            var mastery_factor := V63SpiritualRootEvaluator.skill_mastery_factor(root_values, definition)
            if not bool(mastery_factor.get("ok", false)):
                return _failure("invalid_spiritual_root_mastery_factor:" + factor_id)
            var mastery_multiplier := float(mastery_factor.get("factor", 1.0))
            if mastery_multiplier > 1.0:
                root_mastery_factors[factor_id] = mastery_multiplier
        var skill_factor_map: Dictionary = actor.get("skill_factors", {}).duplicate(true)
        skill_factor_map["__v63_root_skill_effect_factors"] = root_factors
        skill_factor_map["__v63_root_skill_mastery_factors"] = root_mastery_factors
        actor["skill_factors"] = skill_factor_map
    for skill_id in skills:
        var skill: Dictionary = definitions[skill_id]
        if str(skill.get("slot","")) == "basic":
            actor["v63_basic_skill_id"] = skill_id
            actor["basic_ratio"] = float(skill.damage_ratio) * V63SpiritualRootEvaluator.attached_skill_effect_factor(actor, skill_id)
            actor["range"] = float(skill.range)
            actor["basic_range"] = float(skill.range)
            actor["basic_element"] = str(skill.element)
    if not divine_lineage.is_empty():
        V63DivineSkillCombatSystem.attach_divine_state(actor, disciple, divine_lineage, V63LearningSystem.divine_lineage_stage(disciple, str(disciple.v63_combat_branch_id), divine_lineage))
    elif not immortal_lineage.is_empty():
        V63ImmortalSkillCombatSystem.attach_immortal_state(actor, immortal_lineage)
    return {"ok":true,"attached":not skills.is_empty(),"skill_ids":skills}

static func _valid_id(value: String) -> bool:
    return value.length() >= 12 and value.length() <= 128 and value.begins_with("tmb.")

static func _valid_slug(value: String) -> bool:
    if value.is_empty() or value.length() > 48:
        return false
    for character in value:
        if not ((character >= "a" and character <= "z") or (character >= "0" and character <= "9") or character == "_"):
            return false
    return true

static func _failure(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason}

static func basic_element(actor: Dictionary) -> String:
    return str(actor.get("basic_element",""))

static func handles_actor(actor: Dictionary) -> bool:
    return bool(actor.get("v63_custom_boss_ai",false)) or bool(actor.get("v63_combat_enabled",false)) or not actor.get("v63_skill_loadout",[]).is_empty()

static func effective_attack_stats(actor: Dictionary, input_stats: Dictionary) -> Dictionary:
    var stats := input_stats.duplicate(true)
    if not bool(actor.get("v63_combat_enabled",false)):
        return stats
    var factor := 1.0
    var crit := 0.0
    var attack_speed := 0.0
    var cast_speed := 0.0
    var cooldown_recovery := 0.0
    var lifesteal := 0.0
    for skill_id in _passive_ids(actor):
        var mods := _root_scaled_passive_modifiers(actor, str(skill_id))
        factor *= 1.0+clampf(float(mods.get("outgoing_factor",0.0)),-0.5,0.5)
        crit += clampf(float(mods.get("crit_bonus",0.0)),-0.25,0.25)
        attack_speed += clampf(float(mods.get("attack_speed_factor",0.0)),-0.5,0.5)
        cast_speed += clampf(float(mods.get("cast_speed_factor",0.0)),-0.5,0.5)
        cooldown_recovery += clampf(float(mods.get("cooldown_recovery_factor",0.0)),-0.5,0.5)
        lifesteal += clampf(float(mods.get("lifesteal",0.0)),0.0,0.1)
    var innate_id := str(actor.get("v63_innate_skill_id",""))
    if not innate_id.is_empty():
        var innate := _root_scaled_passive_modifiers(actor, innate_id)
        factor *= 1.0+clampf(float(innate.get("outgoing_factor",0.0)),-0.5,0.5)
        crit += clampf(float(innate.get("crit_bonus",0.0)),-0.25,0.25)
        attack_speed += clampf(float(innate.get("attack_speed_factor",0.0)),-0.5,0.5)
        cast_speed += clampf(float(innate.get("cast_speed_factor",0.0)),-0.5,0.5)
        cooldown_recovery += clampf(float(innate.get("cooldown_recovery_factor",0.0)),-0.5,0.5)
        lifesteal += clampf(float(innate.get("lifesteal",0.0)),0.0,0.1)
    if float(actor.get("v63_combat_clock", INF)) < float(actor.get("v63_blood_frenzy_until", -1.0)):
        factor *= 1.25
    if str(actor.get("v63_blood_mode", "")) == "blood_covenant":
        factor *= 1.2
    stats["attack"] = float(stats.get("attack",0.0))*factor
    stats["crit_chance"] = clampf(float(stats.get("crit_chance",0.0))+crit,0.0,0.95)
    stats["attack_speed"] = clampf(float(stats.get("attack_speed",0.0))+attack_speed+V63LearningSystem.combat_bonus(actor,"attack_speed"),-0.9,2.0)
    stats["cast_speed"] = clampf(float(stats.get("cast_speed",0.0))+cast_speed,-0.9,2.0)
    stats["cooldown_recovery"] = clampf(float(stats.get("cooldown_recovery",0.0))+cooldown_recovery,-0.9,2.0)
    stats["lifesteal"] = 0.0 if str(actor.get("v63_blood_mode", "")) in ["blood_ma", "blood_covenant"] else clampf(float(stats.get("lifesteal",0.0))+lifesteal,0.0,0.5)
    return stats

static func effective_defense_stats(actor: Dictionary, input_stats: Dictionary) -> Dictionary:
    var stats := input_stats.duplicate(true)
    if not bool(actor.get("v63_combat_enabled",false)):
        return stats
    var factor := 1.0
    for skill_id in _passive_ids(actor):
        factor *= clampf(float(_root_scaled_passive_modifiers(actor, str(skill_id)).get("guard_factor",1.0)),0.5,1.0)
    var innate_id := str(actor.get("v63_innate_skill_id",""))
    if not innate_id.is_empty():
        factor *= clampf(float(_root_scaled_passive_modifiers(actor, innate_id).get("guard_factor",1.0)),0.5,1.0)
    var reduction := clampf(float(stats.get("damage_reduction",0.0)),0.0,0.95)
    stats["damage_reduction"] = 1.0-(1.0-reduction)*factor
    return stats

static func marked_damage_factor(attacker: Dictionary, target: Dictionary, now: float, source_skill_id: String = "") -> float:
    var marks: Dictionary = target.get("v63_marks",{})
    var mark: Dictionary = marks.get(str(attacker.get("id","")),{})
    if mark.is_empty() or now >= float(mark.get("until",-1.0)):
        return 1.0
    if str(mark.get("school","")) == "blade" and not source_skill_id.begins_with("tmb.skill.blade."):
        return 1.0
    var maximum_factor := 1.15 if str(mark.get("school","")) == "blade" else 1.5
    return clampf(float(mark.get("damage_factor",1.0)),1.0,maximum_factor)

static func effective_poison_factor(actor: Dictionary) -> float:
    var factor := 1.0
    for raw_id in _passive_ids(actor):
        factor *= 1.0 + clampf(float(_root_scaled_passive_modifiers(actor, str(raw_id)).get("poison_factor", 0.0)), 0.0, 0.5)
    var innate_id := str(actor.get("v63_innate_skill_id", ""))
    if not innate_id.is_empty():
        factor *= 1.0 + clampf(float(_root_scaled_passive_modifiers(actor, innate_id).get("poison_factor", 0.0)), 0.0, 0.5)
    return factor

static func effective_heal_factor(actor: Dictionary) -> float:
    var factor := 1.0
    for raw_id in _passive_ids(actor):
        factor *= 1.0 + clampf(float(_root_scaled_passive_modifiers(actor, str(raw_id)).get("heal_factor", 0.0)), 0.0, 0.25)
    var innate_id := str(actor.get("v63_innate_skill_id", ""))
    if not innate_id.is_empty():
        factor *= 1.0 + clampf(float(_root_scaled_passive_modifiers(actor, innate_id).get("heal_factor", 0.0)), 0.0, 0.25)
    return factor

static func _root_scaled_passive_modifiers(actor: Dictionary, skill_id: String) -> Dictionary:
    var definition := skill_definition(skill_id)
    if str(definition.get("school", "")) == "talisman" and not bool(actor.get("v63_talisman_combat_enabled", false)):
        return {}
    if str(definition.get("school", "")) == "curse" and not bool(actor.get("v63_curse_combat_enabled", false)):
        return {}
    if str(definition.get("school", "")) == "formation" and not bool(actor.get("v63_formation_combat_enabled", false)):
        return {}
    if str(definition.get("school", "")) == "summon" and not bool(actor.get("v63_summon_combat_enabled", false)):
        return {}
    var modifiers: Dictionary = definition.get("passive_modifiers", {}).duplicate(true)
    var factor := V63SpiritualRootEvaluator.attached_skill_effect_factor(actor, skill_id)
    if factor <= 1.0:
        return modifiers
    # Only the authored numeric passive-effect magnitudes scale. Durations,
    # cooldowns, target counts and proc/receipt limits are never modified here.
    # Root affinity amplifies the magnitude of an authored skill effect,
    # not generic crit, attack/cast speed, cooldown recovery or lifesteal.
    # Those channels already have their own source-specific Root V2 passives.
    for field in ["outgoing_factor", "poison_factor", "heal_factor"]:
        if modifiers.has(field):
            modifiers[field] = float(modifiers[field]) * factor
    if modifiers.has("guard_factor"):
        var guard_factor := clampf(float(modifiers["guard_factor"]), 0.5, 1.0)
        modifiers["guard_factor"] = clampf(1.0 - (1.0 - guard_factor) * factor, 0.5, 1.0)
    return modifiers

static func _passive_ids(actor: Dictionary) -> Array:
    var value = actor.get("v63_passive_ids",[])
    return value if value is Array else []

# Positioning must follow an equipped offensive skill, never an invented
# radius. Ranged cultivators retain their maximum authored reach on cooldown;
# support/mobility skills cannot artificially extend attack distance.
static func preferred_offensive_range(actor: Dictionary) -> float:
    var basic := maxf(0.0, float(actor.get("range", 1.8)))
    basic = maxf(basic,V63SwordSkillCombatSystem.preferred_offensive_range(actor))
    basic = maxf(basic,V63SpearSkillCombatSystem.preferred_offensive_range(actor))
    basic = maxf(basic,V63DualBladeSkillCombatSystem.preferred_offensive_range(actor))
    basic = maxf(basic,V63PalmSkillCombatSystem.preferred_offensive_range(actor))
    basic = maxf(basic,V63TalismanSkillCombatSystem.preferred_offensive_range(actor))
    basic = maxf(basic,V63CurseSkillCombatSystem.preferred_offensive_range(actor))
    basic = maxf(basic,V63FormationSkillCombatSystem.preferred_offensive_range(actor))
    basic = maxf(basic,V63SummonSkillCombatSystem.preferred_offensive_range(actor))
    if str(actor.get("side", "")) != "disciple" or str(actor.get("role", "")) not in ["mage", "ranged"]:
        return basic
    if not bool(actor.get("v63_combat_enabled", false)):
        return basic
    for raw_id in actor.get("v63_skill_loadout", []):
        var definition := skill_definition(str(raw_id))
        # A saved or preview actor must not retain ranged positioning from a
        # candidate school while that school's runtime gate is OFF.
        if str(definition.get("school", "")) == "talisman" and not V63TalismanSkillCombatSystem.can_cast(actor, str(raw_id)):
            continue
        if str(definition.get("school", "")) == "curse" and not V63CurseSkillCombatSystem.can_cast(actor, str(raw_id)):
            continue
        if str(definition.get("slot", "")) not in ["active", "ultimate"]:
            continue
        if str(definition.get("effect", "")) in ["heal", "cleanse", "guard", "mobility"]:
            continue
        basic = maxf(basic, float(definition.get("range", 0.0)))
    return basic

static func try_cast(battle: MapBattleV2, actor: Dictionary, target: Dictionary, guard_only: bool = false) -> bool:
    if battle == null or guard_only or target.is_empty():
        return false
    if bool(actor.get("v63_custom_boss_ai",false)) and str(actor.get("side","")) == "monster":
        return bool(actor.get("v63_combat_enabled",false)) and _try_boss_cast(battle,actor,target)
    return bool(actor.get("v63_combat_enabled",false)) and _try_human_cast(battle,actor,target)

static func _try_human_cast(battle: MapBattleV2, actor: Dictionary, enemy: Dictionary) -> bool:
    var ready: Dictionary = actor.get("v63_skill_ready",{})
    var loadout: Array = actor.get("v63_skill_loadout",[])
    var counters: Dictionary = {}
    var priority: Array = []
    if not battle.continuous_mode and not battle.pending_casts.is_empty():
        var tactics = preload("res://src/simulation/combat/pve_tactical_v1.gd")
        var warnings: Array[Dictionary] = tactics.packets(battle)
        if not warnings.is_empty():
            var stats := effective_attack_stats(actor,actor.get("stats",{}))
            for raw in loadout:
                var key := str(raw)
                if battle.now < float(ready.get(key,0.0)):
                    continue
                var counter: Dictionary = tactics.counter_target(battle,actor,skill_definition(key),float(stats.get("cast_speed",0.0)),warnings)
                if not counter.is_empty():
                    counters[key] = counter
                    priority.append(raw)
    for raw in loadout:
        if not counters.has(str(raw)):
            priority.append(raw)
    for raw_id in priority:
        var id := str(raw_id)
        var skill := skill_definition(id)
        var slot := str(skill.get("slot",""))
        var effect := str(skill.get("effect",""))
        if str(skill.get("school","")) == "sword" and not V63SwordSkillCombatSystem.can_cast(actor,id):
            continue
        if str(skill.get("school","")) == "blade" and not V63BladeSkillCombatSystem.can_cast(actor,id):
            continue
        if str(skill.get("school","")) == "spear" and not V63SpearSkillCombatSystem.can_cast(actor,id):
            continue
        if str(skill.get("school","")) == "dual_blade" and not V63DualBladeSkillCombatSystem.can_cast(actor,id):
            continue
        if str(skill.get("school","")) == "palm" and not V63PalmSkillCombatSystem.can_cast(actor,id):
            continue
        if str(skill.get("school","")) == "talisman" and not V63TalismanSkillCombatSystem.can_cast(actor,id):
            continue
        if str(skill.get("school","")) == "curse" and not V63CurseSkillCombatSystem.can_cast(actor,id):
            continue
        if str(skill.get("school","")) == "formation" and not V63FormationSkillCombatSystem.can_cast(actor,id):
            continue
        if str(skill.get("school","")) == "summon" and not V63SummonSkillCombatSystem.can_cast(actor,id):
            continue
        if skill.is_empty() or slot not in ["active","ultimate","mobility"] or battle.now < float(ready.get(id,0.0)):
            continue
        if effect == "mobility":
            if _try_mobility(battle,actor,enemy,id,skill,ready):
                return true
            continue
        var target: Dictionary = counters.get(id,{})
        if target.is_empty():
            target = _support_target(battle,actor,skill) if effect in ["guard","heal","cleanse"] else _lineage_enemy_target(battle,actor,skill,enemy)
        if target.is_empty() or (effect not in ["guard","heal","cleanse"] and str(target.side) == str(actor.side)):
            continue
        if (actor["position"] as Vector2).distance_to(target["position"]) > float(skill.range):
            continue
        if str(skill.get("school", "")) == "curse" and not V63CurseSkillCombatSystem.should_cast(battle, actor, target, skill):
            continue
        if str(skill.get("school", "")) == "formation" and not V63FormationSkillCombatSystem.should_cast(battle, actor, target, skill):
            continue
        if str(skill.get("school", "")) == "summon" and not V63SummonSkillCombatSystem.should_cast(battle, actor, skill):
            continue
        if str(skill.get("school", "")) == "summon" and not _p1_summon_guard_policy_allows(battle,actor,skill):
            continue
        _begin_cast(battle,actor,target,id,skill,ready)
        return true
    return false

static func _is_p1_lineage_skill(skill: Dictionary) -> bool:
    var branch := str(skill.get("branch",""))
    var family_slot := str(skill.get("family_slot",""))
    var generation := str(skill.get("generation",skill.get("tier","")))
    var allowed_slots: Array = []
    var allowed_generations: Array = ["immortal","divine"]
    match branch:
        "liet_duong_chuong", "han_ngoc_chuong":
            allowed_slots = ["active_01","active_03","active_04","ultimate"]
        "hoi_phong_chuong", "loi_phu":
            allowed_slots = ["active_01","active_03","active_04"]
        "hoa_phu":
            allowed_slots = ["active_01","active_03"]
        "phong_an_phu":
            allowed_slots = ["active_03"]
            allowed_generations = ["divine"]
        "kiem_linh", "linh_thu", "khoi_loi_ho_phap":
            allowed_slots = ["active_03"]
        _:
            return false
    if str(skill.get("school","")) not in ["palm","talisman","summon"]:
        return false
    if family_slot not in allowed_slots or generation not in allowed_generations:
        return false
    return str(skill.get("lineage","")) in ["a","b"]

static func _lineage_enemy_target(battle: MapBattleV2, actor: Dictionary, skill: Dictionary, fallback: Dictionary) -> Dictionary:
    if not _is_p1_lineage_skill(skill):
        # In the open field, choose an actual target/heading maximizing
        # geometry rather than always casting at the nearest enemy.
        if battle.world_mode and str(skill.get("shape","")) in ["circle","line"]:
            var valid := _valid_enemy_targets(battle,actor,skill)
            if valid.is_empty():
                return {}
            if str(skill.get("shape","")) == "circle":
                return _best_circle_target(battle,actor,skill,valid,false)
            return _best_line_target(actor,skill,valid,battle)
        return fallback
    var branch := str(skill.get("branch",""))
    var lineage := str(skill.get("lineage",""))
    var candidates := _valid_enemy_targets(battle,actor,skill)
    if candidates.is_empty():
        return fallback
    match branch:
        "liet_duong_chuong":
            if lineage == "a" and str(skill.get("shape","")) == "circle":
                return _best_circle_target(battle,actor,skill,candidates,false)
            if lineage == "b":
                return _best_durable_enemy(actor,candidates)
        "han_ngoc_chuong":
            if lineage == "a":
                return _best_engaged_enemy(battle,actor,candidates,skill)
            return _best_near_carry_enemy(battle,actor,candidates)
        "loi_phu":
            if lineage == "a" and str(skill.get("shape","")) == "line":
                return _best_line_target(actor,skill,candidates,battle)
            if lineage == "b":
                return _best_owner_marked_enemy(actor,candidates,battle.now)
        "hoa_phu":
            if lineage == "a" and str(skill.get("shape","")) == "circle":
                return _best_circle_target(battle,actor,skill,candidates,false)
            if lineage == "b":
                return _best_durable_enemy(actor,candidates)
        "phong_an_phu":
            if str(skill.get("effect","")) == "mark":
                if lineage == "a" and str(skill.get("shape","")) == "circle":
                    return _best_circle_target(battle,actor,skill,candidates,true)
                if lineage == "a":
                    return _best_unmarked_enemy(actor,candidates,battle.now)
                return _best_owner_marked_enemy(actor,candidates,battle.now)
    return fallback if not fallback.is_empty() else candidates[0]

static func _valid_enemy_targets(battle: MapBattleV2, actor: Dictionary, skill: Dictionary, range_override: float = -1.0) -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    var origin: Vector2 = actor.get("position",Vector2.ZERO)
    var range_limit := range_override if range_override >= 0.0 else maxf(0.0,float(skill.get("range",0.0)))
    var ids: Array = battle.actors.keys()
    ids.sort()
    for raw_id in ids:
        var candidate: Dictionary = battle.actors[raw_id]
        if str(candidate.get("side","")) == str(actor.get("side","")) or float(candidate.get("hp",0.0)) <= 0.0:
            continue
        var position: Vector2 = candidate.get("position",Vector2.ZERO)
        if not battle.is_world_position_allowed(position) or origin.distance_to(position) > range_limit:
            continue
        result.append(candidate)
    return result

static func _best_circle_target(battle: MapBattleV2, actor: Dictionary, skill: Dictionary, candidates: Array[Dictionary], unmarked_only: bool) -> Dictionary:
    var best: Dictionary = {}
    var best_count := -1
    var owner_id := str(actor.get("id",""))
    var radius := maxf(0.0,float(skill.get("radius",0.0)))
    var limit := mini(int(skill.get("target_limit",1)),MAX_TARGETS)
    # Legal cast centres are constrained by cast range; victims are not.
    # In an open world, include enemies inside the actual impact radius
    # beyond that range, just as _cast_targets does at release.
    var victims := candidates
    if battle.world_mode:
        victims = _valid_enemy_targets(battle,actor,skill,maxf(0.0,float(skill.get("range",0.0)))+radius)
    for center in candidates:
        var center_position: Vector2 = center.get("position",Vector2.ZERO)
        var count := 0
        for target in victims:
            if (target.get("position",Vector2.ZERO) as Vector2).distance_to(center_position) > radius:
                continue
            if unmarked_only and _has_live_owner_mark(target,owner_id,battle.now):
                continue
            count += 1
        count = mini(count,limit)
        var distance := (actor.get("position",Vector2.ZERO) as Vector2).distance_squared_to(center_position)
        var best_distance := INF if best.is_empty() else (actor.get("position",Vector2.ZERO) as Vector2).distance_squared_to(best.get("position",Vector2.ZERO))
        if count > best_count or (count == best_count and (distance < best_distance or (is_equal_approx(distance,best_distance) and str(center.get("id","")) < str(best.get("id",""))))):
            best = center
            best_count = count
    return best

static func _best_line_target(actor: Dictionary, skill: Dictionary, candidates: Array[Dictionary], battle: MapBattleV2 = null) -> Dictionary:
    var best: Dictionary = {}
    var best_count := -1
    var origin: Vector2 = actor.get("position",Vector2.ZERO)
    var length := maxf(0.0,float(skill.get("radius",0.0)))
    # A line with authored radius=0 uses its authored range, not a zero-length ray.
    if length <= 0.0 or str(skill.get("id","")) in BOW_LINE_RANGE_SKILL_IDS or (str(skill.get("branch","")) == "loi_phu" and _is_p1_lineage_skill(skill)):
        length = maxf(length,float(skill.get("range",length)))
    var limit := mini(int(skill.get("target_limit",1)),MAX_TARGETS)
    # Aim at a legal in-range enemy, but score the full authored line.
    var victims := candidates
    if battle != null and battle.world_mode:
        victims = _valid_enemy_targets(battle,actor,skill,Vector2(length,0.85).length())
    for endpoint in candidates:
        var direction := ((endpoint.get("position",Vector2.ZERO) as Vector2)-origin).normalized()
        if direction.length_squared() <= 0.000001:
            continue
        var count := 0
        for candidate in victims:
            var offset: Vector2 = candidate.get("position",Vector2.ZERO)-origin
            var along := offset.dot(direction)
            if along >= 0.0 and along <= length and absf(offset.cross(direction)) <= 0.85:
                count += 1
        count = mini(count,limit)
        var distance := origin.distance_squared_to(endpoint.get("position",Vector2.ZERO))
        var best_distance := INF if best.is_empty() else origin.distance_squared_to(best.get("position",Vector2.ZERO))
        if count > best_count or (count == best_count and (distance < best_distance or (is_equal_approx(distance,best_distance) and str(endpoint.get("id","")) < str(best.get("id",""))))):
            best = endpoint
            best_count = count
    return best

static func _best_durable_enemy(actor: Dictionary, candidates: Array[Dictionary]) -> Dictionary:
    var sorted := candidates.duplicate()
    sorted.sort_custom(func(a: Dictionary,b: Dictionary):
            var a_leader := _enemy_leader_priority(a)
            var b_leader := _enemy_leader_priority(b)
            if a_leader != b_leader:
                return a_leader > b_leader
            var a_hp := float(a.get("max_hp",a.get("hp",0.0)))
            var b_hp := float(b.get("max_hp",b.get("hp",0.0)))
            if not is_equal_approx(a_hp,b_hp):
                return a_hp > b_hp
            var origin: Vector2 = actor.get("position",Vector2.ZERO)
            var a_distance := origin.distance_squared_to(a.get("position",Vector2.ZERO))
            var b_distance := origin.distance_squared_to(b.get("position",Vector2.ZERO))
            return a_distance < b_distance if not is_equal_approx(a_distance,b_distance) else str(a.get("id","")) < str(b.get("id","")))
    return sorted[0] if not sorted.is_empty() else {}

static func _enemy_leader_priority(enemy: Dictionary) -> int:
    if bool(enemy.get("is_boss",false)) or str(enemy.get("tier","")) == "boss":
        return 3
    if bool(enemy.get("is_leader",false)) or bool(enemy.get("is_pack_leader",false)) or str(enemy.get("behavior_id","")) == "pack_leader":
        return 2
    if bool(enemy.get("elite",false)) or str(enemy.get("tier","")) == "elite":
        return 1
    return 0

static func _best_engaged_enemy(battle: MapBattleV2, actor: Dictionary, candidates: Array[Dictionary], skill: Dictionary) -> Dictionary:
    var best: Dictionary = {}
    var best_count := -1
    var party_allies: Array[Dictionary] = []
    for raw_ally in battle.actors.values():
        var ally: Dictionary = raw_ally
        if str(ally.get("side","")) == str(actor.get("side","")) and float(ally.get("hp",0.0)) > 0.0 \
                and _same_p0_support_party(actor,ally) \
                and (actor.get("position",Vector2.ZERO) as Vector2).distance_to(ally.get("position",Vector2.ZERO)) <= float(skill.get("range",0.0)):
            party_allies.append(ally)
    for enemy in candidates:
        var engaged := 0
        var aggro := float(enemy.get("aggro_range",0.0))
        for ally in party_allies:
            var within_aggro := aggro > 0.0 and (enemy.get("position",Vector2.ZERO) as Vector2).distance_to(ally.get("position",Vector2.ZERO)) <= aggro
            var pending_target := _enemy_pending_cast_targets(battle,enemy,str(ally.get("id","")))
            if within_aggro or pending_target:
                engaged += 1
        var distance := (actor.get("position",Vector2.ZERO) as Vector2).distance_squared_to(enemy.get("position",Vector2.ZERO))
        var best_distance := INF if best.is_empty() else (actor.get("position",Vector2.ZERO) as Vector2).distance_squared_to(best.get("position",Vector2.ZERO))
        if engaged > best_count or (engaged == best_count and (distance < best_distance or (is_equal_approx(distance,best_distance) and str(enemy.get("id","")) < str(best.get("id",""))))):
            best = enemy
            best_count = engaged
    return best

static func _best_near_carry_enemy(battle: MapBattleV2, actor: Dictionary, candidates: Array[Dictionary]) -> Dictionary:
    var carry := _carry_ally(battle,actor)
    if carry.is_empty():
        return candidates[0] if not candidates.is_empty() else {}
    var sorted := candidates.duplicate()
    sorted.sort_custom(func(a: Dictionary,b: Dictionary):
            var carry_position: Vector2 = carry.get("position",Vector2.ZERO)
            var a_distance := carry_position.distance_squared_to(a.get("position",Vector2.ZERO))
            var b_distance := carry_position.distance_squared_to(b.get("position",Vector2.ZERO))
            if not is_equal_approx(a_distance,b_distance):
                return a_distance < b_distance
            var a_attack := float(a.get("stats",{}).get("attack",0.0))
            var b_attack := float(b.get("stats",{}).get("attack",0.0))
            return a_attack > b_attack if not is_equal_approx(a_attack,b_attack) else str(a.get("id","")) < str(b.get("id","")))
    return sorted[0] if not sorted.is_empty() else {}

static func _carry_ally(battle: MapBattleV2, actor: Dictionary) -> Dictionary:
    var allies: Array[Dictionary] = []
    for raw in battle.actors.values():
        var ally: Dictionary = raw
        if str(ally.get("side","")) == str(actor.get("side","")) and float(ally.get("hp",0.0)) > 0.0 and not bool(ally.get("is_v63_summon",false)) and _same_p0_support_party(actor,ally):
            allies.append(ally)
    if allies.is_empty():
        return actor
    allies.sort_custom(func(a: Dictionary,b: Dictionary):
            var a_explicit := bool(a.get("is_core",false)) or bool(a.get("is_carry",false)) or str(a.get("combat_role","")) in ["core","carry"]
            var b_explicit := bool(b.get("is_core",false)) or bool(b.get("is_carry",false)) or str(b.get("combat_role","")) in ["core","carry"]
            if a_explicit != b_explicit:
                return a_explicit
            var a_attack := float(a.get("stats",{}).get("attack",0.0))
            var b_attack := float(b.get("stats",{}).get("attack",0.0))
            return a_attack > b_attack if not is_equal_approx(a_attack,b_attack) else str(a.get("id","")) < str(b.get("id","")))
    return allies[0]

static func _best_owner_marked_enemy(actor: Dictionary, candidates: Array[Dictionary], now_value: float) -> Dictionary:
    var owner_id := str(actor.get("id",""))
    var marked: Array[Dictionary] = []
    for candidate in candidates:
        if _has_live_owner_mark(candidate,owner_id,now_value):
            marked.append(candidate)
    if marked.is_empty():
        return candidates[0] if not candidates.is_empty() else {}
    return _nearest_candidate(actor,marked)

static func _best_unmarked_enemy(actor: Dictionary, candidates: Array[Dictionary], now_value: float) -> Dictionary:
    var owner_id := str(actor.get("id",""))
    var unmarked: Array[Dictionary] = []
    for candidate in candidates:
        if not _has_live_owner_mark(candidate,owner_id,now_value):
            unmarked.append(candidate)
    return _nearest_candidate(actor,unmarked) if not unmarked.is_empty() else (candidates[0] if not candidates.is_empty() else {})

static func _has_live_owner_mark(target: Dictionary, owner_id: String, now_value: float) -> bool:
    var mark: Dictionary = target.get("v63_marks",{}).get(owner_id,{})
    return not mark.is_empty() and str(mark.get("owner_id",owner_id)) == owner_id and float(mark.get("until",-1.0)) > now_value

static func _nearest_candidate(actor: Dictionary, candidates: Array[Dictionary]) -> Dictionary:
    var sorted := candidates.duplicate()
    var origin: Vector2 = actor.get("position",Vector2.ZERO)
    sorted.sort_custom(func(a: Dictionary,b: Dictionary):
            var a_distance := origin.distance_squared_to(a.get("position",Vector2.ZERO))
            var b_distance := origin.distance_squared_to(b.get("position",Vector2.ZERO))
            return a_distance < b_distance if not is_equal_approx(a_distance,b_distance) else str(a.get("id","")) < str(b.get("id","")))
    return sorted[0] if not sorted.is_empty() else {}

static func _enemy_pending_cast_targets(battle: MapBattleV2, enemy: Dictionary, target_id: String) -> bool:
    var cast: Dictionary = enemy.get("v63_pending_cast",{})
    if not cast.is_empty() and str(cast.get("target_id","")) == target_id:
        return true
    for row in battle.pending_casts:
        if str(row.get("caster","")) == str(enemy.get("id","")) and str(row.get("target_id","")) == target_id:
            return true
    return false

static func _ally_is_threatened(battle: MapBattleV2, ally: Dictionary) -> bool:
    var ally_id := str(ally.get("id",""))
    for enemy in battle.actors.values():
        if str(enemy.get("side","")) == str(ally.get("side","")) or float(enemy.get("hp",0.0)) <= 0.0:
            continue
        if _enemy_pending_cast_targets(battle,enemy,ally_id):
            return true
        var pursued: Dictionary = battle._nearest_enemy(enemy)
        if not pursued.is_empty() and str(pursued.get("id","")) == ally_id:
            return true
    for event in battle.events:
        if str(event.get("type","")) == "hit" and str(event.get("target","")) == ally_id and float(event.get("time",-INF)) >= battle.now-MapBattleV2.STEP_SECONDS-0.000001:
            return true
    return false

static func _p1_summon_guard_policy_allows(battle: MapBattleV2, actor: Dictionary, skill: Dictionary) -> bool:
    if not _is_p1_lineage_skill(skill) or str(skill.get("effect","")) != "guard":
        return true
    if not _ally_is_threatened(battle,actor):
        return false
    if str(skill.get("lineage","")) == "a":
        return true
    var owner_id := str(actor.get("id",""))
    var branch := str(skill.get("branch",""))
    var guard_range := float(skill.get("range",0.0))
    for summon in battle.actors.values():
        if not bool(summon.get("is_v63_summon",false)) or str(summon.get("summon_owner_id","")) != owner_id \
                or float(summon.get("hp",0.0)) <= 0.0 or battle.now >= float(summon.get("summon_expires_at",-1.0)):
            continue
        var summon_skill_id := str(summon.get("summon_skill_id",""))
        if branch == "kiem_linh" and summon_skill_id.begins_with("tmb.skill.summon.kiem_linh."):
            return true
        if branch == "linh_thu" and summon_skill_id.begins_with("tmb.skill.summon.linh_thu."):
            for enemy in battle.actors.values():
                if str(enemy.get("side","")) == str(actor.get("side","")) or float(enemy.get("hp",0.0)) <= 0.0:
                    continue
                if _enemy_pending_cast_targets(battle,enemy,owner_id) or str(battle._nearest_enemy(enemy).get("id","")) == owner_id:
                    if (summon.get("position",Vector2.ZERO) as Vector2).distance_to(enemy.get("position",Vector2.ZERO)) <= guard_range:
                        return true
        if branch == "khoi_loi_ho_phap" and summon_skill_id.begins_with("tmb.skill.summon.khoi_loi_ho_phap.") \
                and str(summon.get("summon_form","")) == "guardian_construct" \
                and (str(summon.get("summon_behavior","")) == "guardian" or str(summon.get("role","")) == "frontline"):
            for enemy in battle.actors.values():
                if str(enemy.get("side","")) == str(actor.get("side","")) or float(enemy.get("hp",0.0)) <= 0.0:
                    continue
                if not (_enemy_pending_cast_targets(battle,enemy,owner_id) or str(battle._nearest_enemy(enemy).get("id","")) == owner_id):
                    continue
                var owner_to_enemy: Vector2 = enemy.get("position",Vector2.ZERO)-actor.get("position",Vector2.ZERO)
                var summon_from_owner: Vector2 = summon.get("position",Vector2.ZERO)-actor.get("position",Vector2.ZERO)
                if owner_to_enemy.length_squared() <= 0.000001:
                    continue
                var progress := summon_from_owner.dot(owner_to_enemy)/owner_to_enemy.length_squared()
                var summon_to_enemy := (summon.get("position",Vector2.ZERO) as Vector2).distance_to(enemy.get("position",Vector2.ZERO))
                if progress > 0.0 and progress < 1.0 and summon_to_enemy < (actor.get("position",Vector2.ZERO) as Vector2).distance_to(enemy.get("position",Vector2.ZERO)):
                    return true
    return false

static func _same_p0_support_party(caster: Dictionary, ally: Dictionary) -> bool:
    # NPC monster-side support keeps its legacy faction behavior.
    # Independent sect hunters are not automatically one 30-person party.
    # Solo actors may always heal/guard THEMSELVES.
    if str(caster.get("side","")) != "disciple":
        return true
    if str(caster.get("id","")) == str(ally.get("id","")):
        return true
    var group := str(caster.get("party_id",""))
    return not group.is_empty() and group == str(ally.get("party_id",""))

static func _support_target(battle: MapBattleV2, actor: Dictionary, skill: Dictionary) -> Dictionary:
    var effect := str(skill.get("effect",""))
    var p1 := _is_p1_lineage_skill(skill)
    var branch := str(skill.get("branch",""))
    var lineage := str(skill.get("lineage",""))
    if effect == "guard":
        if p1 and branch == "hoi_phong_chuong" and lineage == "b":
            var allies := _support_candidates(battle,actor,skill,true)
            var threatened := _most_threatened_ally(battle,actor,allies)
            return threatened if not threatened.is_empty() else actor
        if str(skill.get("school","")) in ["blade", "spear", "palm", "curse"] and str(skill.get("guard_target_policy","self")) == "weakest_ally":
            var guard_candidates := _support_candidates(battle,actor,skill,true)
            guard_candidates.sort_custom(func(a: Dictionary,b: Dictionary):
                var a_ratio := float(a.get("hp",0.0)) / maxf(1.0,float(a.get("max_hp",1.0)))
                var b_ratio := float(b.get("hp",0.0)) / maxf(1.0,float(b.get("max_hp",1.0)))
                return a_ratio < b_ratio if not is_equal_approx(a_ratio,b_ratio) else str(a.get("id","")) < str(b.get("id","")))
            return guard_candidates[0] if not guard_candidates.is_empty() else {}
        return actor
    var candidates := _support_candidates(battle,actor,skill,false)
    if effect == "cleanse":
        if p1 and lineage == "b" and branch in ["hoi_phong_chuong","phong_an_phu"]:
            candidates.sort_custom(func(a: Dictionary,b: Dictionary):
                var a_priority := _dangerous_debuff_priority(a)
                var b_priority := _dangerous_debuff_priority(b)
                return a_priority > b_priority if a_priority != b_priority else str(a.get("id","")) < str(b.get("id","")))
        else:
            candidates.sort_custom(func(a: Dictionary,b: Dictionary):
                var a_count := _status_count(a)
                var b_count := _status_count(b)
                return a_count > b_count if a_count != b_count else str(a.get("id","")) < str(b.get("id","")))
        return candidates[0] if not candidates.is_empty() else {}
    if p1 and branch == "hoi_phong_chuong" and lineage == "b":
        var threatened_heal := _most_threatened_ally(battle,actor,candidates)
        if not threatened_heal.is_empty():
            return threatened_heal
    candidates.sort_custom(func(a: Dictionary,b: Dictionary):
        var a_ratio := float(a.get("hp",0.0)) / maxf(1.0,float(a.get("max_hp",1.0)))
        var b_ratio := float(b.get("hp",0.0)) / maxf(1.0,float(b.get("max_hp",1.0)))
        return a_ratio < b_ratio if not is_equal_approx(a_ratio,b_ratio) else str(a.get("id","")) < str(b.get("id","")))
    return candidates[0] if not candidates.is_empty() else {}

static func _support_candidates(battle: MapBattleV2, actor: Dictionary, skill: Dictionary, include_all: bool) -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    var ids: Array = battle.actors.keys()
    ids.sort()
    for raw_id in ids:
        var ally: Dictionary = battle.actors[raw_id]
        if str(ally.get("side","")) != str(actor.get("side","")) or float(ally.get("hp",0.0)) <= 0.0 \
                or not _same_p0_support_party(actor,ally):
            continue
        if (actor.get("position",Vector2.ZERO) as Vector2).distance_to(ally.get("position",Vector2.ZERO)) > float(skill.get("range",0.0)):
            continue
        if not include_all and str(skill.get("effect","")) == "heal":
            var missing_hp := maxf(0.0,float(ally.get("max_hp",0.0))-float(ally.get("hp",0.0)))
            if missing_hp <= 0.001:
                continue
            var potential_heal := minf(float(ally.get("max_hp",0.0))*clampf(float(skill.get("power",0.0)),0.0,0.5),missing_hp)
            var effective_heal := V63ImmortalSkillCombatSystem.healing_amount(actor,ally,potential_heal) \
                if str(ally.get("v63_combat_generation","")) == "immortal" else V63DivineSkillCombatSystem.healing_amount(actor,ally,potential_heal)
            if effective_heal <= 0.001:
                continue
            if str(skill.get("school","")) == "poison" and V63PoisonEvolutionV1.heal_capacity(ally,battle.now) <= 0.001:
                continue
        if not include_all and str(skill.get("effect","")) == "cleanse" and _status_count(ally) <= 0:
            continue
        result.append(ally)
    return result

static func _ally_threat_count(battle: MapBattleV2, ally: Dictionary) -> int:
    var count := 0
    for enemy in battle.actors.values():
        if str(enemy.get("side","")) == str(ally.get("side","")) or float(enemy.get("hp",0.0)) <= 0.0:
            continue
        if _enemy_pending_cast_targets(battle,enemy,str(ally.get("id",""))) \
                or str(battle._nearest_enemy(enemy).get("id","")) == str(ally.get("id","")):
            count += 1
    return count

static func _most_threatened_ally(battle: MapBattleV2, actor: Dictionary, candidates: Array[Dictionary]) -> Dictionary:
    var threatened: Array[Dictionary] = []
    for ally in candidates:
        if _ally_is_threatened(battle,ally):
            threatened.append(ally)
    if threatened.is_empty():
        return {}
    threatened.sort_custom(func(a: Dictionary,b: Dictionary):
            var a_threats := _ally_threat_count(battle,a)
            var b_threats := _ally_threat_count(battle,b)
            if a_threats != b_threats:
                return a_threats > b_threats
            var a_ratio := float(a.get("hp",0.0))/maxf(1.0,float(a.get("max_hp",1.0)))
            var b_ratio := float(b.get("hp",0.0))/maxf(1.0,float(b.get("max_hp",1.0)))
            return a_ratio < b_ratio if not is_equal_approx(a_ratio,b_ratio) else str(a.get("id","")) < str(b.get("id","")))
    return threatened[0]

static func _dangerous_debuff_priority(ally: Dictionary) -> int:
    var statuses: Dictionary = ally.get("status_effects",{})
    if statuses.has("v63_poison") or statuses.has("poison") or statuses.has("burn"):
        return 3
    if statuses.has("weaken"):
        return 2
    if statuses.has("slow"):
        return 1
    return 0

static func _status_count(actor: Dictionary) -> int:
    var statuses: Dictionary = actor.get("status_effects",{})
    return int(statuses.get("v63_poison",[]).size())+int(statuses.has("burn"))+int(statuses.has("weaken"))+int(statuses.has("slow"))

# A movement receipt is emitted only after actual displacement, never on a
# queued world move or on a manual move order.
static func complete_earned_mobility(battle: MapBattleV2, actor: Dictionary, skill_id: String, origin: Vector2) -> void:
    if str(actor.get("side","")) != "disciple" or float(actor.get("hp",0.0)) <= 0.0 or not actor.get("v63_skill_loadout",[]).has(skill_id):
        return
    if (actor.get("position",origin) as Vector2).distance_to(origin) < 0.1:
        return
    actor["r24_last_mobility_at"] = battle.now
    var mobility_phu := R24EarnedGear.ready_talisman(actor,"design.phu.04",battle.now)
    if not mobility_phu.is_empty() and R24EarnedGear.commit_talisman(actor,mobility_phu,battle.now):
        actor["r24_talisman_move_until"] = battle.now+5.0
        battle._event("r24_talisman_used",{"actor_id":str(actor["id"]),"item_id":str(mobility_phu["item_id"]),"variant":str(mobility_phu["variant"])})
    var imprint := R24EarnedGear.ready_chanvan(actor,"design.chanvan.04",battle.now)
    if not imprint.is_empty():
        actor["r24_chanvan_move_until"] = battle.now+4.0
        R24EarnedGear.commit_chanvan(actor,imprint,battle.now)
    var artifact := R24EarnedGear.ready_artifact(actor,["design.phapbao.05"],battle.now)
    if not artifact.is_empty():
        actor["r24_artifact_move_until"] = battle.now+5.0
        actor["r24_artifact_move_bonus"] = 0.12*float(artifact["magnitude"])
        R24EarnedGear.commit_artifact(actor,artifact,battle.now)
    if bool(actor.get("r24_earned_practice",false)):
        actor["v63_cast_sequence"] = int(actor.get("v63_cast_sequence",0))+1
        var event_id := "%s/%s/%d"%[battle.encounter_id,str(actor["id"]),int(actor["v63_cast_sequence"])]
        record_cast_mastery(actor,skill_id,event_id,false,true)

static func _try_mobility(battle: MapBattleV2, actor: Dictionary, target: Dictionary, id: String, skill: Dictionary, ready: Dictionary) -> bool:
    if str(actor.get("side", "")) != "disciple":
        return false
    var attack_range := maxf(1.0, preferred_offensive_range(actor))
    if battle.world_mode:
        return _try_world_mobility(battle,actor,target,id,skill,ready,attack_range)
    var distance := (actor["position"] as Vector2).distance_to(target["position"])
    if distance <= attack_range+0.2 or distance > float(skill.range):
        return false
    var direction := ((target["position"] as Vector2)-(actor["position"] as Vector2)).normalized()
    var destination := battle._keep_inside((target["position"] as Vector2)-direction*(attack_range-0.15))
    if not battle._position_allowed(destination):
        return false
    var origin: Vector2 = actor["position"]
    actor["position"] = destination
    complete_earned_mobility(battle,actor,id,origin)
    actor["v63_evasion_until"] = battle.now+maxf(MapBattleV2.STEP_SECONDS,float(skill.get("duration",1.0))*R24EarnedGear.owned_non_damage_factor(actor,id,"skill_effect"))
    ready[id] = battle.now+maxf(MapBattleV2.STEP_SECONDS,float(skill.cooldown))
    actor["v63_skill_ready"] = ready
    actor["next_skill"] = battle.now+MapBattleV2.STEP_SECONDS
    battle._event("v63_mobility",{"actor_id":str(actor.id),"skill_id":id,"position":destination,"evasion_until":float(actor.v63_evasion_until)})
    battle.actions += 1
    return true

static func _try_world_mobility(battle: MapBattleV2, actor: Dictionary, target: Dictionary, id: String, skill: Dictionary, ready: Dictionary, attack_range: float) -> bool:
    if battle.world_navigation.is_empty():
        return false
    var origin: Vector2 = actor["position"]
    var path: Array[Vector2i] = battle._world_path(origin,target["position"])
    if path.size() < 2:
        return false
    var route_distance := battle._world_route_distance(origin,path)
    if route_distance <= attack_range+0.2 or route_distance > float(skill.get("range",0.0)):
        return false

    # World mobility follows the same blocked-cell route used by auto-hunt.
    # The move order advances through walkable cells over normal simulation steps.
    var desired_progress := maxf(0.0,route_distance-maxf(0.0,attack_range-0.15))
    var travelled := 0.0
    var previous := origin
    var destination := origin
    for path_index in range(1,path.size()):
        var waypoint := Vector2(path[path_index])+Vector2(0.5,0.5)
        travelled += previous.distance_to(waypoint)
        previous = waypoint
        destination = waypoint
        if travelled >= desired_progress:
            break
    if destination.distance_to(origin) < 0.1 or not battle._position_allowed(destination):
        return false
    actor["move_order_position"] = destination
    actor["move_order_active"] = true
    actor["r24_pending_mobility"] = {"skill_id":id,"origin":origin,"destination":destination}
    actor["v63_evasion_until"] = battle.now+maxf(MapBattleV2.STEP_SECONDS,float(skill.get("duration",1.0))*R24EarnedGear.owned_non_damage_factor(actor,id,"skill_effect"))
    var mobility_stats := effective_attack_stats(actor,actor.get("stats",{}))
    mobility_stats["cast_speed"] = (1.0+float(mobility_stats.get("cast_speed",0.0)))*R24EarnedGear.owned_non_damage_factor(actor,id,"cast_speed")-1.0
    var timing := MapBattleV2.world_skill_timing(skill,mobility_stats)
    ready[id] = battle.now+float(timing["cooldown"])
    actor["world_recover_until"] = battle.now+MapBattleV2.WORLD_SKILL_RECOVERY
    actor["v63_skill_ready"] = ready
    actor["next_skill"] = battle.now+MapBattleV2.STEP_SECONDS
    battle._event("v63_mobility",{"actor_id":str(actor.id),"skill_id":id,"position":destination,
        "route_distance":route_distance,"world_path":true,"evasion_until":float(actor.v63_evasion_until)})
    battle.actions += 1
    return true

static func _begin_cast(battle: MapBattleV2, actor: Dictionary, target: Dictionary, id: String, skill: Dictionary, ready: Dictionary) -> void:
    var stats := effective_attack_stats(actor,actor.get("stats",{}))
    if battle.now < float(actor.get("r24_chanvan_cast_until",-1.0)):
        stats["cast_speed"] = float(stats.get("cast_speed",0.0))+0.10
    var cast_rate := maxf(0.1,1.0+float(stats.get("cast_speed",0.0)))
    stats["cooldown_recovery"] = float(stats.get("cooldown_recovery",0.0))+V63LearningSystem.combat_bonus(actor,"cooldown_recovery",id)
    var cooldown_rate := maxf(0.1,1.0+float(stats.get("cooldown_recovery",0.0)))
    var distance := (actor["position"] as Vector2).distance_to(target["position"])
    var speed := float(skill.get("projectile_speed",0.0))
    var windup_seconds := maxf(MapBattleV2.STEP_SECONDS,float(skill.cast_time)/cast_rate)
    var world_timing := MapBattleV2.world_skill_timing(skill,stats) if battle.world_mode else {}
    if battle.world_mode:
        windup_seconds = float(world_timing["windup"])
    var projectile_seconds := distance/speed if speed > 0.0 else 0.0
    if battle.world_mode:
        projectile_seconds *= MapBattleV2.WORLD_COMBAT_TIME_FACTOR
    var deadline := battle.now+windup_seconds+projectile_seconds
    actor["v63_cast_sequence"] = int(actor.get("v63_cast_sequence", 0)) + 1
    var cast := _cast_record(actor,target,id,skill,deadline)
    cast["mastery_event_id"] = "%s/%s/%d" % [battle.encounter_id,str(actor.id),int(actor.v63_cast_sequence)]
    var armor_phu := R24EarnedGear.ready_armor_talisman(actor,target,skill,battle.now)
    if not armor_phu.is_empty():
        cast["r24_armor_talisman"] = armor_phu.duplicate(true)
    if str(actor.get("side","")) == "disciple" and actor.get("v63_skill_loadout",[]).has(id):
        var element := str(skill.get("element",""))
        var effect := str(skill.get("effect",""))
        if effect in ["damage","poison","mark","consume_poison","slow"] and float(skill.get("damage_ratio",0.0)) > 0.0:
            if element in ["water","ice"]:
                var cold := R24EarnedGear.ready_talisman(actor,"design.phu.08",battle.now)
                if not cold.is_empty():
                    cast["r24_action_talisman"] = cold.duplicate(true)
                    cast["ratio"] = float(cast["ratio"])*1.08
                    if effect in ["poison","mark"]:
                        cast["power"] = float(cast["power"])*1.08
            elif element == "lightning":
                var lightning := R24EarnedGear.ready_talisman(actor,"design.phu.09",battle.now)
                if not lightning.is_empty():
                    cast["r24_action_talisman"] = lightning.duplicate(true)
            elif element == "fire" and battle.now < float(actor.get("r24_talisman_fire_until",-1.0)):
                cast["r24_fire_armed"] = true
                cast["ratio"] = float(cast["ratio"])*1.08
                if effect in ["poison","mark"]:
                    cast["power"] = float(cast["power"])*1.08
    if str(actor.get("side","")) == "disciple" and str(target.get("side","")) == "monster" and actor.get("v63_skill_loadout",[]).has(id) and str(skill.get("effect","")) in ["damage","consume_poison","mark","slow","poison"] and float(skill.get("damage_ratio",0.0)) > 0.0:
        var artifact_groups: Array = []
        if str(skill.get("element","")) == "lightning":
            artifact_groups.append("design.phapbao.07")
        if str(target.get("tier","")) == "boss":
            artifact_groups.append("design.phapbao.11")
        var artifact := R24EarnedGear.ready_artifact(actor,artifact_groups,battle.now,str(cast["mastery_event_id"]))
        if not artifact.is_empty():
            cast["r24_action_artifact"] = artifact.duplicate(true)
            R24EarnedGear.commit_artifact(actor,artifact,battle.now,str(cast["mastery_event_id"]))
    if str(skill.get("shape","")) == "circle":
        cast["center"] = target["position"]
    elif str(skill.get("shape", "")) == "line":
        cast["line_origin"] = actor["position"]
        cast["line_direction"] = ((target["position"] as Vector2) - (actor["position"] as Vector2)).normalized()
    actor["v63_pending_cast"] = cast
    ready[id] = battle.now+float(world_timing["cooldown"]) if battle.world_mode else battle.now+maxf(MapBattleV2.STEP_SECONDS,float(skill.cooldown)/cooldown_rate)
    actor["v63_skill_ready"] = ready
    actor["next_skill"] = battle.now+MapBattleV2.STEP_SECONDS
    var cast_id := str(cast.get("mastery_event_id",""))
    var cast_event := {"actor_id":str(actor.id),"caster":str(actor.id),"target":str(target.id),"target_id":str(target.id),
        "skill_id":id,"generation":str(skill.get("generation",skill.get("tier","human"))),
        "lineage":str(skill.get("lineage","")),"release_at":deadline,
        "windup_seconds":windup_seconds,"projectile_seconds":projectile_seconds,
        "cooldown_ready_at":float(ready[id]),"combat_family":"v63_human","effect":str(skill.effect),
        "shape":str(skill.get("shape","single_target")),"target_limit":int(skill.get("target_limit",1)),
        "radius":float(skill.get("radius",0.0)),"caster_position":actor.get("position",Vector2.ZERO),
        "target_position":target.get("position",Vector2.ZERO),"caster_position_at_cast":cast.get("caster_position_at_cast",Vector2.ZERO),
        "target_position_at_cast":cast.get("target_position_at_cast",Vector2.ZERO)}
    if not cast_id.is_empty():
        cast_event["cast_id"] = cast_id
        cast_event["event_id"] = cast_id+"/skill_cast"
    if cast.has("center"):
        cast_event["center"] = cast["center"]
    if cast.has("line_origin"):
        cast_event["line_origin"] = cast["line_origin"]
        cast_event["line_direction"] = cast.get("line_direction",Vector2.ZERO)
    battle._event("skill_cast",cast_event)
    battle.actions += 1

static func _try_boss_cast(battle: MapBattleV2, actor: Dictionary, target: Dictionary) -> bool:
    var boss_id := str(actor.get("v63_boss_id",""))
    var boss := boss_definition(boss_id)
    if str(boss.get("tier_band", "")) == "divine":
        return V63DivineSkillCombatSystem.try_boss_cast(battle, actor, target)
    if str(boss.get("tier_band", "")) == "immortal":
        return V63ImmortalSkillCombatSystem.try_boss_cast(battle, actor, target)
    var definitions := boss_skill_definitions(boss_id)
    var ready: Dictionary = actor.get("v63_skill_ready",{})
    var phase := clampi(int(actor.get("v63_boss_phase",1)),1,3)
    for raw_id in boss.get("skill_ids",[]):
        var id := str(raw_id)
        var skill: Dictionary = definitions.get(id,{})
        if skill.is_empty() or phase < int(skill.minimum_phase) or battle.now < float(ready.get(id,0.0)):
            continue
        var cast_target: Dictionary = actor if str(skill.effect) == "guard" else target
        if (actor["position"] as Vector2).distance_to(cast_target["position"]) > float(skill.range):
            continue
        var timing := MapBattleV2.world_skill_timing(skill,actor.get("stats",{})) if battle.world_mode else {}
        var windup := float(timing["windup"]) if battle.world_mode else maxf(MapBattleV2.STEP_SECONDS,float(skill.cast_time))
        var cooldown := float(timing["cooldown"]) if battle.world_mode else maxf(MapBattleV2.STEP_SECONDS,float(skill.cooldown))
        var deadline := battle.now+windup
        var cast := _cast_record(actor,cast_target,id,skill,deadline,boss_id)
        if str(skill.shape) == "circle":
            cast["center"] = cast_target["position"]
        actor["v63_pending_cast"] = cast
        ready[id] = battle.now+cooldown
        actor["v63_skill_ready"] = ready
        actor["next_skill"] = battle.now+MapBattleV2.STEP_SECONDS
        battle._event("telegraph",{"caster":str(actor.id),"boss_id":boss_id,"skill":id,"skill_id":id,"center":cast_target["position"],"radius":float(skill.radius),"release_at":deadline,"phase":phase})
        battle.actions += 1
        return true
    return false

static func _cast_record(caster: Dictionary, target: Dictionary, id: String, skill: Dictionary, deadline: float, boss_id: String = "") -> Dictionary:
    var root_factor := V63SpiritualRootEvaluator.attached_skill_effect_factor(caster, id)
    var effect := str(skill.get("effect", "damage"))
    var ratio := float(skill.get("damage_ratio", 0.0)) * root_factor
    var power := float(skill.get("power", 0.0))
    if effect in ["poison", "heal", "guard", "mark"]:
        power *= root_factor
    if effect == "guard":
        power *= R24EarnedGear.owned_non_damage_factor(caster,id,"skill_effect")
    var cast := {"caster":str(caster.id),"target_id":str(target.id),"v63_skill_id":id,"ready":deadline,
        "ratio":ratio,"element":str(skill.element),"effect":effect,"shape":str(skill.shape),
        "caster_position_at_cast":caster.get("position",Vector2.ZERO),"target_position_at_cast":target.get("position",Vector2.ZERO),
        "power":power,"duration":float(skill.get("duration",0.0)),
        "poison_stacks":int(skill.get("poison_stacks",1)),"radius":float(skill.get("radius",0.0)),
        "range":float(skill.get("range",0.0)),"maximum":mini(int(skill.get("target_limit",1)),MAX_TARGETS),
        "hit_count":clampi(int(skill.get("hit_count",1)),1,3),"guard_target_policy":str(skill.get("guard_target_policy","self")),
        "guard_mode":str(skill.get("guard_mode","mitigation")),"guard_capacity_ratio":clampf(float(skill.get("guard_capacity_ratio",0.0)),0.0,0.8),
        "health_cost_ratio":clampf(float(skill.get("health_cost_ratio",0.0)),0.0,0.08),
        "health_trade_bonus_ratio":clampf(float(skill.get("health_trade_bonus_ratio",0.0))*root_factor,0.0,1.2),
        "slow_movement_factor":clampf(float(skill.get("slow_movement_factor",1.0)),0.5,1.0),
        "boss_effect_strength_factor":clampf(float(skill.get("boss_effect_strength_factor",0.35)),0.0,1.0),
        "boss_duration_factor":clampf(float(skill.get("boss_duration_factor",0.4)),0.0,1.0)}
    if not boss_id.is_empty():
        cast["v63_boss_id"] = boss_id
    return cast

static func _emit_cast_event(battle: MapBattleV2, cast: Dictionary, kind: String, payload: Dictionary, detail: String = "") -> void:
    var cast_id := str(cast.get("mastery_event_id",""))
    if cast_id.is_empty():
        battle._event(kind,payload)
        return
    var target_id := str(payload.get("target",payload.get("target_id",payload.get("actor_id",""))))
    var event_detail := detail
    if event_detail.is_empty():
        event_detail = str(payload.get("hit_index",payload.get("status",payload.get("reason",""))))
    var event_id := cast_id+"/"+kind
    if not target_id.is_empty():
        event_id += "/"+target_id
    if not event_detail.is_empty():
        event_id += "/"+event_detail
    payload["cast_id"] = cast_id
    payload["event_id"] = event_id
    payload["caster_position_at_cast"] = cast.get("caster_position_at_cast",Vector2.ZERO)
    payload["target_position_at_cast"] = cast.get("target_position_at_cast",Vector2.ZERO)
    payload["shape"] = str(cast.get("shape","single_target"))
    payload["target_limit"] = int(cast.get("maximum",1))
    payload["radius"] = float(cast.get("radius",0.0))
    var caster_id := str(payload.get("caster",payload.get("actor_id",cast.get("caster",""))))
    var caster_actor: Dictionary = battle.actors.get(caster_id,{})
    if not caster_actor.is_empty():
        payload["caster_position"] = caster_actor.get("position",Vector2.ZERO)
    if not target_id.is_empty():
        var target_actor: Dictionary = battle.actors.get(target_id,{})
        if not target_actor.is_empty():
            payload["target_position"] = target_actor.get("position",Vector2.ZERO)
    if cast.has("center"):
        payload["center"] = cast["center"]
    if cast.has("line_origin"):
        payload["line_origin"] = cast["line_origin"]
        payload["line_direction"] = cast.get("line_direction",Vector2.ZERO)
    battle._event(kind,payload)

static func release_cast(battle: MapBattleV2, cast: Dictionary, caster: Dictionary) -> void:
    var skill_id := str(cast.get("v63_skill_id", ""))
    if V63SwordSkillCombatSystem.is_sword_skill(skill_id):
        V63SwordSkillCombatSystem.release_cast(battle,cast,caster)
        return
    if V63BladeSkillCombatSystem.is_blade_skill(skill_id):
        V63BladeSkillCombatSystem.release_cast(battle,cast,caster)
        return
    if V63SpearSkillCombatSystem.is_spear_skill(skill_id):
        V63SpearSkillCombatSystem.release_cast(battle,cast,caster)
        return
    if V63DualBladeSkillCombatSystem.is_dual_blade_skill(skill_id):
        V63DualBladeSkillCombatSystem.release_cast(battle,cast,caster)
        return
    if V63PalmSkillCombatSystem.is_palm_skill(skill_id):
        V63PalmSkillCombatSystem.release_cast(battle,cast,caster)
        return
    if V63TalismanSkillCombatSystem.is_talisman_skill(skill_id):
        V63TalismanSkillCombatSystem.release_cast(battle,cast,caster)
        return
    if V63CurseSkillCombatSystem.is_curse_skill(skill_id):
        V63CurseSkillCombatSystem.release_cast(battle,cast,caster)
        return
    if V63FormationSkillCombatSystem.is_formation_skill(skill_id):
        V63FormationSkillCombatSystem.release_cast(battle,cast,caster)
        return
    if V63SummonSkillCombatSystem.is_summon_skill(skill_id):
        V63SummonSkillCombatSystem.release_cast(battle,cast,caster)
        return
    if V63DivineSkillCombatSystem.is_divine_skill(skill_id) or V63DivineSkillCombatSystem.is_divine_boss(str(cast.get("v63_boss_id", ""))):
        V63DivineSkillCombatSystem.release_cast(battle, cast, caster)
        return
    if V63ImmortalSkillCombatSystem.is_immortal_skill(skill_id):
        V63ImmortalSkillCombatSystem.release_cast(battle, cast, caster)
        return
    release_cast_base(battle, cast, caster)


# Only the existing hostile finite-status application path is checked. Old
# saves/ungated actors and guaranteed/immune specialist mechanics are unchanged.
static func _r24_status_allowed(battle: MapBattleV2, caster: Dictionary, target: Dictionary, definition: Dictionary, cast: Dictionary) -> bool:
    if bool(definition.get("guaranteed_status",false)) or bool(definition.get("status_immune",false)):
        return true
    var effect := str(cast.get("effect",definition.get("effect","")))
    var tier := str(definition.get("generation",definition.get("tier","")))
    if tier not in ["human","immortal","divine"]:
        var boss_id := str(cast.get("v63_boss_id",""))
        if not boss_id.is_empty():
            tier = str(boss_definition(boss_id).get("tier_band",""))
    var root := str(cast.get("mastery_event_id",""))
    var skill_id := str(cast.get("v63_skill_id",""))
    var plan := R24EarnedGear.status_check_plan(caster,target,effect,tier,str(cast.get("element","")),skill_id,root,battle.now)
    if not bool(plan.get("check",false)):
        return true
    R24EarnedGear.commit_status_check(caster,target,plan,battle.now,root)
    var chance := float(plan["chance"])
    var passed := chance >= 1.0 or (chance > 0.0 and battle.rng.chance(chance))
    _emit_cast_event(battle,cast,"r24_status_check",{"caster":str(caster["id"]),"target":str(target["id"]),"skill_id":skill_id,"status":effect,"chance":chance,"base_chance":float(plan["base_chance"]),"passed":passed})
    return passed

static func release_cast_base(battle: MapBattleV2, cast: Dictionary, caster: Dictionary) -> void:
    var id := str(cast.get("v63_skill_id",""))
    var cast_id := str(cast.get("mastery_event_id",""))
    var boss_id := str(cast.get("v63_boss_id",""))
    var definition: Dictionary = boss_skill_definitions(boss_id).get(id,{}) if not boss_id.is_empty() else skill_definition(id)
    if definition.is_empty():
        return
    var effect := str(cast.get("effect",definition.get("effect","damage")))
    var generation := str(definition.get("generation",definition.get("tier","human")))
    var lineage := str(definition.get("lineage",""))
    var meaningful := false
    var damage_practice := false
    var effect_practice := false
    var group_artifact: Dictionary = {}
    var group_artifact_committed := false
    if effect == "guard" and int(cast.get("maximum",1)) > 1 and not cast_id.is_empty() and caster.get("v63_skill_loadout",[]).has(id):
        group_artifact = R24EarnedGear.ready_artifact(caster,["design.phapbao.08"],battle.now,cast_id)
    for target in _cast_targets(battle,caster,cast,effect):
        var caster_position: Vector2 = caster.get("position",Vector2.ZERO)
        var target_position: Vector2 = target.get("position",Vector2.ZERO)
        if not battle.is_world_position_allowed(caster_position) or not battle.is_world_position_allowed(target_position):
            _emit_cast_event(battle,cast,"skill_miss",{"caster":str(caster.get("id","")),"target":str(target.get("id","")),"skill_id":id,"generation":generation,"lineage":lineage,"reason":"invalid_position"})
            continue
        if str(cast.get("shape",definition.get("shape",""))) == "single_target" and caster_position.distance_to(target_position) > float(definition.get("range",0.0)):
            _emit_cast_event(battle,cast,"skill_miss",{"caster":str(caster.get("id","")),"target":str(target.get("id","")),"skill_id":id,"generation":generation,"lineage":lineage,"reason":"target_out_of_range_at_release"})
            continue
        var before := float(target.hp)
        var practice_applied := false
        var caster_before := float(caster.hp)
        var curse_marks_before: Dictionary = target.get("v63_marks", {}).duplicate(true)
        var curse_guard_factor_before := float(target.get("learned_guard_factor", 1.0))
        var curse_guard_until_before := float(target.get("learned_guard_until", -1.0))
        var curse_shield_before := float(target.get("v63_capacity_shield_remaining", 0.0))
        var curse_shield_until_before := float(target.get("v63_capacity_shield_until", -1.0))
        var damage := 0.0
        if effect in ["damage","poison","mark","consume_poison","slow"]:
            var ratio := float(cast.ratio)
            var dual_blade_trade := str(definition.get("school", "")) == "dual_blade" and float(cast.get("health_cost_ratio", definition.get("health_cost_ratio", 0.0))) > 0.0
            var health_cost := maxf(0.0,float(caster.get("max_hp",0.0))*clampf(float(cast.get("health_cost_ratio",definition.get("health_cost_ratio",0.0))),0.0,0.08)) if dual_blade_trade else 0.0
            if dual_blade_trade and float(caster.get("hp",0.0))-health_cost < 1.0:
                _emit_cast_event(battle,cast,"skill_miss",{"caster":str(caster.get("id","")),"target":str(target.get("id","")),"skill_id":id,"generation":generation,"lineage":lineage,"reason":"insufficient_hp_for_bounded_trade"})
                continue
            if dual_blade_trade:
                ratio += clampf(float(cast.get("health_trade_bonus_ratio",definition.get("health_trade_bonus_ratio",0.0))),0.0,1.2)
            if effect == "consume_poison":
                var owned_stacks: Array = target.get("status_effects", {}).get("v63_poison", [])
                if str(definition.get("school", "")) == "poison":
                    ratio += V63PoisonEvolutionV1.consume_bonus_ratio(owned_stacks, str(caster.id), battle.now)
                else:
                    var owned := 0
                    for stack in owned_stacks:
                        if str(stack.get("owner_id", "")) == str(caster.id):
                            owned += 1
                    ratio += minf(0.75, float(owned) * 0.05)
            var mark_bonus := 0.0
            var counter_bonus := 0.0
            if str(definition.get("school", "")) == "poison":
                mark_bonus = V63PoisonEvolutionV1.peek_mark_bonus(caster, target, battle.now)
                counter_bonus = V63PoisonEvolutionV1.peek_cleanse_counter(caster, battle.now)
            var repeated_hit_count := clampi(int(definition.get("hit_count",cast.get("hit_count",1))),1,3) if str(definition.get("school", "")) in ["blade", "dual_blade"] and effect == "damage" else 1
            for repeated_hit_index in range(repeated_hit_count):
                if float(target.get("hp",0.0)) <= 0.0:
                    break
                var strike_ratio := ratio / float(repeated_hit_count)
                var hit_context: Dictionary = {}
                if not cast_id.is_empty():
                    hit_context = {"cast_id":cast_id,"event_id":cast_id+"/hit/"+str(target.get("id",""))+"/"+str(repeated_hit_index+1),
                        "skill_id":id,"shape":str(cast.get("shape",definition.get("shape","single_target"))),
                        "caster_position_at_cast":cast.get("caster_position_at_cast",Vector2.ZERO),
                        "target_position_at_cast":cast.get("target_position_at_cast",Vector2.ZERO)}
                var armor_entry: Dictionary = cast.get("r24_armor_talisman",{})
                if not armor_entry.is_empty() and not cast_id.is_empty() and str(armor_entry.get("group","")) == "design.phu.10":
                    hit_context["r24_armor_talisman"] = true
                var action_phu: Dictionary = cast.get("r24_action_talisman",{})
                if str(action_phu.get("group","")) == "design.phu.09" and str(cast.element) == "lightning":
                    hit_context["r24_talisman_crit"] = 0.05
                var action_artifact: Dictionary = cast.get("r24_action_artifact",{})
                if not action_artifact.is_empty():
                    if str(action_artifact.get("group","")) == "design.phapbao.07" and str(cast.element) == "lightning":
                        hit_context["r24_artifact_crit_damage"] = 0.12*float(action_artifact["magnitude"])
                    elif str(action_artifact.get("group","")) == "design.phapbao.11" and str(target.get("side","")) == "monster" and str(target.get("tier","")) == "boss":
                        strike_ratio *= 1.0+0.12*float(action_artifact["magnitude"])
                var strike_damage := battle._deal_direct(caster,target,strike_ratio,"v63_skill",true,str(cast.element),true,id,hit_context)
                damage += strike_damage
                if str(definition.get("school","")) == "blade" and repeated_hit_count > 1 and strike_damage > 0.0:
                    _emit_cast_event(battle,cast,"v63_blade_swing_hit",{"caster":str(caster.id),"target":str(target.id),"skill_id":id,
                        "hit_index":repeated_hit_index+1,"hit_count":repeated_hit_count,"damage":strike_damage})
                elif str(definition.get("school", "")) == "dual_blade" and strike_damage > 0.0:
                    _emit_cast_event(battle,cast,"v63_dual_blade_hit",{"caster":str(caster.id),"target":str(target.id),"skill_id":id,
                        "hit_index":repeated_hit_index+1,"hit_count":repeated_hit_count,"damage":strike_damage,"branch":str(definition.get("branch", ""))})
            if dual_blade_trade and damage > 0.0:
                var hp_before_trade := float(caster.get("hp",0.0))
                var hp_after_trade := maxf(1.0,hp_before_trade-health_cost)
                caster["hp"] = hp_after_trade
                battle._event("v63_dual_blade_hp_trade",{"caster":str(caster.get("id","")),"target":str(target.get("id","")),"skill_id":id,
                    "hp_before":hp_before_trade,"hp_cost":hp_before_trade-hp_after_trade,"hp_after":hp_after_trade,
                    "max_hp_ratio":float(cast.get("health_cost_ratio",definition.get("health_cost_ratio",0.0)))})
            if damage > 0.0 and float(target.get("hp", 0.0)) > 0.0 \
                    and str(definition.get("school", "")) == "poison":
                if mark_bonus > 0.0:
                    V63PoisonEvolutionV1.commit_mark_bonus(caster, battle.now)
                    _consume_mark(battle, caster, target, id)
                    # Separate proc: not crit-eligible, not lifesteal-eligible,
                    # and already consumed the mark to avoid double amplification.
                    var proc_mark := battle._deal_direct(caster,target,mark_bonus,
                        "v63_skill",false,str(cast.element),false)
                    battle._event("poison_mark_punish", {"caster":str(caster.id),"target":str(target.id),
                        "skill_id":id,"bonus_ratio":mark_bonus,"actual_damage":proc_mark,"icd":8.0})
                if counter_bonus > 0.0 and float(target.get("hp", 0.0)) > 0.0:
                    V63PoisonEvolutionV1.commit_cleanse_counter(caster, battle.now)
                    var proc_counter := battle._deal_direct(caster,target,counter_bonus,
                        "v63_skill",false,str(cast.element),false)
                    battle._event("poison_cleanse_counter", {"caster":str(caster.id),"target":str(target.id),
                        "skill_id":id,"bonus_ratio":counter_bonus,"actual_damage":proc_counter,"icd":12.0})
        if damage > 0.0 and boss_id.is_empty():
            R24EarnedGear.armor_break_source(battle,caster,target,definition,cast_id,damage)
        var root_status_allowed := true
        if effect == "poison":
            if damage > 0.0 or str(definition.get("school", "")) != "poison":
                root_status_allowed = _r24_status_allowed(battle,caster,target,definition,cast)
            if root_status_allowed and (damage > 0.0 or str(definition.get("school", "")) != "poison"):
                _apply_poison(battle,caster,target,id,float(cast.power),float(cast.duration),int(cast.poison_stacks),str(cast.element),true)
                if damage > 0.0 and str(definition.get("school", "")) == "poison":
                    V63PoisonEvolutionV1.spread_one(battle,caster,target,id,float(cast.power),
                        float(cast.duration),str(cast.element))
        elif effect == "guard":
            var guard_until := battle.now+clampf(float(cast.duration),0.5,12.0)
            if str(cast.get("guard_mode",definition.get("guard_mode","mitigation"))) == "capacity_shield":
                var capacity := maxf(0.0,float(target.get("max_hp",0.0))*clampf(float(cast.get("guard_capacity_ratio",definition.get("guard_capacity_ratio",0.0))),0.0,0.8))
                capacity *= R24EarnedGear.support_factor(caster,target,"shield_effect",true,int(cast.get("maximum",1)) > 1)*R24EarnedGear.owned_non_damage_factor(caster,id,"skill_effect")
                if str(definition.get("school","")) == "sword" and capacity > 0.0:
                    var imprint := R24EarnedGear.ready_chanvan(caster,"design.chanvan.08",battle.now)
                    if not imprint.is_empty() and capacity*1.10 > float(target.get("v63_capacity_shield_remaining",0.0)):
                        capacity *= 1.10
                        R24EarnedGear.commit_chanvan(caster,imprint,battle.now)
                if not group_artifact.is_empty() and capacity > 0.0:
                    var enhanced_capacity := capacity*(1.0+0.12*float(group_artifact["magnitude"]))
                    if enhanced_capacity > float(target.get("v63_capacity_shield_remaining",0.0)):
                        capacity = enhanced_capacity
                        if not group_artifact_committed:
                            R24EarnedGear.commit_artifact(caster,group_artifact,battle.now,cast_id)
                            group_artifact_committed = true
                if capacity > 0.0:
                    target["v63_capacity_shield_remaining"] = maxf(float(target.get("v63_capacity_shield_remaining",0.0)),capacity)
                    target["v63_capacity_shield_until"] = maxf(float(target.get("v63_capacity_shield_until",-1.0)),guard_until)
                    target["v63_capacity_shield_skill_id"] = id
                    var shield_cast_id := str(cast.get("mastery_event_id",""))
                    if str(target.get("v63_capacity_shield_origin_cast_id","")) != shield_cast_id:
                        target["v63_capacity_shield_absorption_sequence"] = 0
                    target["v63_capacity_shield_origin_cast_id"] = shield_cast_id
                    target["v63_capacity_shield_origin_caster_id"] = str(caster.id)
                    target["v63_capacity_shield_caster_position_at_cast"] = cast.get("caster_position_at_cast",caster.get("position",Vector2.ZERO))
                    _emit_cast_event(battle,cast,"status_applied",{"caster":str(caster.id),"target":str(target.id),"status":"capacity_shield","skill_id":id,"generation":generation,"lineage":lineage,"until":float(target.v63_capacity_shield_until),"capacity":float(target.v63_capacity_shield_remaining)})
            else:
                target["learned_guard_factor"] = minf(float(target.get("learned_guard_factor",1.0)),1.0-clampf(float(cast.power),0.05,0.8))
                target["learned_guard_until"] = maxf(float(target.get("learned_guard_until",-1.0)),guard_until)
                _emit_cast_event(battle,cast,"status_applied",{"caster":str(caster.id),"target":str(target.id),"status":"guard","skill_id":id,"generation":generation,"lineage":lineage,"until":float(target.learned_guard_until)})
        elif effect == "heal":
            _heal_target(battle,caster,target,id,float(cast.power),cast)
        elif effect == "cleanse":
            var cleared := _cleanse_target(battle,caster,target,id,int(round(float(cast.power))),cast)
            practice_applied = cleared > 0
            if str(definition.get("school", "")) == "curse" and cleared > 0:
                battle._event("v63_curse_cleanse_applied",{"caster":str(caster.id),"target":str(target.id),"skill_id":id,"removed_debuff_count":cleared})
            if str(definition.get("school", "")) == "poison":
                V63PoisonEvolutionV1.arm_cleanse_counter(caster, cleared, battle.now)
                if cleared > 0 and V63PoisonEvolutionV1.rule_for_actor(caster) == "cleanse_heal_fatal_save":
                    _heal_target(battle,caster,target,id,0.03)
        elif effect == "mark":
            var mark_school := str(definition.get("school",""))
            var eligible_mark := (damage > 0.0 and mark_school in ["blade","poison"]) or mark_school not in ["blade","poison"]
            root_status_allowed = eligible_mark and _r24_status_allowed(battle,caster,target,definition,cast)
            if root_status_allowed:
                _apply_mark(battle,caster,target,id,float(cast.power),float(cast.duration),cast)
                if id == "tmb.bossskill.loi_nguc_tien_tuong.immortal_2" and boss_id == "tmb.boss.loi_nguc_tien_tuong" and str(target.get("side","")) == "disciple" and bool(target.get("r24_earned_practice",false)) and float(target.get("hp",0.0)) > 0.0:
                    var seal_factor := clampf(1.0+R24EarnedGear.status_context_bonus(target,caster,"control_duration","seal","lightning",true,"immortal"),0.25,1.0)
                    var seal_until := battle.now+clampf(float(cast.duration),0.5,12.0)*seal_factor
                    if seal_until > float(target.get("next_skill",0.0)):
                        target["next_skill"] = seal_until
                        _emit_cast_event(battle,cast,"r24_seal_applied",{"caster":str(caster.id),"target":str(target.id),"skill_id":id,"tier":"immortal","until":seal_until})
        elif effect == "consume_poison":
            if damage > 0.0 or str(definition.get("school", "")) != "poison":
                _consume_poison(battle,caster,target,id)
        elif effect == "slow" and damage > 0.0 and float(target.get("hp",0.0)) > 0.0:
            practice_applied = _apply_finite_slow(battle,caster,target,id,cast,definition)
        if damage > 0.0 and effect in ["damage", "consume_poison"] and str(definition.get("combat_trait", "")) == "co_doc_b":
            _consume_mark(battle,caster,target,id)
        if damage > 0.0 and str(definition.get("school", "")) == "spear" and str(definition.get("shape", "")) == "line":
            battle._event("v63_spear_line_hit",{"caster":str(caster.id),"target":str(target.id),"skill_id":id,"damage":damage,"target_limit":int(definition.get("target_limit",1))})
        var allied := str(target.get("side","")) == "disciple"
        var hostile := str(target.get("side","")) == "monster"
        if effect == "guard" and allied:
            # A real protection increase, never an empty cast.
            practice_applied = float(target.get("learned_guard_factor",1.0)) < curse_guard_factor_before or float(target.get("v63_capacity_shield_remaining",0.0)) > curse_shield_before
            practice_applied = practice_applied or (curse_guard_until_before <= battle.now and float(target.get("learned_guard_until",-1.0)) > battle.now and float(target.get("learned_guard_factor",1.0)) < 1.0)
            practice_applied = practice_applied or (curse_shield_until_before <= battle.now and float(target.get("v63_capacity_shield_until",-1.0)) > battle.now and float(target.get("v63_capacity_shield_remaining",0.0)) > 0.0)
        elif effect == "heal":
            practice_applied = allied and float(target.hp) > before
        elif effect == "mark" and hostile:
            var owner_id := str(caster.get("id",""))
            var applied_mark: Dictionary = target.get("v63_marks",{}).get(owner_id,{})
            practice_applied = str(applied_mark.get("skill_id","")) == id and float(applied_mark.get("until",-1.0)) > battle.now and applied_mark != curse_marks_before.get(owner_id,{})
        var valid_effect := (allied and effect in ["guard","heal","cleanse"]) or (hostile and effect in ["mark","slow"])
        effect_practice = effect_practice or (valid_effect and practice_applied)
        damage_practice = damage_practice or (damage > 0.0 and hostile)
        var poison_school := str(definition.get("school", "")) == "poison"
        meaningful = meaningful or damage > 0.0 or effect in ["guard", "cleanse"] \
            or (not poison_school and str(definition.get("school","")) != "blade" and effect in ["mark", "poison"]) or float(target.hp) > before
        _emit_cast_event(battle,cast,"v63_skill_hit",{"caster":str(caster.id),"target":str(target.id),"skill_id":id,"generation":generation,"lineage":lineage,"effect":effect,"damage":damage,"caster_hp_before":caster_before,"caster_hp_after":float(caster.hp),"target_hp_before":before,"target_hp_after":float(target.hp)})
        if str(definition.get("school", "")) == "curse":
            if damage > 0.0:
                battle._event("v63_curse_hit",{"caster":str(caster.id),"target":str(target.id),"skill_id":id,"damage":damage,"element":str(cast.get("element", "")),"shape":str(definition.get("shape", "")),"target_limit":int(definition.get("target_limit", 1))})
            if effect == "mark":
                var curse_mark: Dictionary = target.get("v63_marks", {}).get(str(caster.get("id", "")), {})
                var previous_curse_mark: Dictionary = curse_marks_before.get(str(caster.get("id", "")), {})
                if str(curse_mark.get("skill_id", "")) == id and curse_mark != previous_curse_mark:
                    battle._event("v63_curse_mark_applied",{"caster":str(caster.id),"target":str(target.id),"owner_id":str(caster.id),"skill_id":id,"damage_factor":float(curse_mark.get("damage_factor",1.0)),"until":float(curse_mark.get("until",battle.now))})
            elif effect == "heal":
                var healed := maxf(0.0, float(target.get("hp", 0.0)) - before)
                if healed > 0.0:
                    battle._event("v63_curse_heal_applied",{"caster":str(caster.id),"target":str(target.id),"skill_id":id,"amount":healed,"hp_after":float(target.hp)})
            elif effect == "guard":
                var guard_changed := float(target.get("learned_guard_factor", 1.0)) < curse_guard_factor_before - 0.000001 or float(target.get("learned_guard_until", -1.0)) > curse_guard_until_before + 0.000001
                guard_changed = guard_changed or float(target.get("v63_capacity_shield_remaining", 0.0)) > curse_shield_before + 0.000001 or float(target.get("v63_capacity_shield_until", -1.0)) > curse_shield_until_before + 0.000001
                if guard_changed:
                    battle._event("v63_curse_guard_applied",{"caster":str(caster.id),"target":str(target.id),"skill_id":id,"guard_factor":float(target.get("learned_guard_factor", 1.0)),"until":float(target.get("learned_guard_until", -1.0)),"capacity":float(target.get("v63_capacity_shield_remaining", 0.0))})
        if str(definition.get("school", "")) == "talisman":
            var owner_mark: Dictionary = target.get("v63_marks", {}).get(str(caster.get("id", "")), {})
            if effect == "mark" and str(owner_mark.get("skill_id", "")) == id:
                _emit_cast_event(battle,cast,"v63_talisman_mark_applied",{"caster":str(caster.id),"target":str(target.id),"owner_id":str(caster.id),"skill_id":id,"damage_factor":float(owner_mark.get("damage_factor",1.0)),"until":float(owner_mark.get("until",battle.now)),"shape":str(definition.get("shape","")),"target_limit":int(definition.get("target_limit",1))})
            elif damage > 0.0:
                _emit_cast_event(battle,cast,"v63_talisman_hit",{"caster":str(caster.id),"target":str(target.id),"skill_id":id,"damage":damage,"element":str(cast.get("element","")),"shape":str(definition.get("shape","")),"target_limit":int(definition.get("target_limit",1))})
        if effect == "mark" and root_status_allowed and str(definition.get("branch", "")) == "huyet_quyen" and float(target.hp) > 0.0:
            record_blood_mark(battle, caster, target, id)
        if damage > 0.0:
            V63ImmortalSkillCombatSystem.apply_elemental_reaction(battle,caster,target,id,str(cast.get("element", "")))
            V63DivineSkillCombatSystem.apply_elemental_reaction(battle,caster,target,id,str(cast.get("element", "")))

    if (damage_practice or effect_practice) and boss_id.is_empty() and not cast_id.is_empty() and str(caster.get("side","")) == "disciple" and caster.get("v63_skill_loadout",[]).has(id):
        var armor_used: Dictionary = cast.get("r24_armor_talisman",{})
        if damage_practice and not armor_used.is_empty() and R24EarnedGear.commit_talisman(caster,armor_used,battle.now):
            battle._event("r24_talisman_used",{"actor_id":str(caster["id"]),"item_id":str(armor_used["item_id"]),"variant":str(armor_used["variant"]),"cast_id":cast_id})
        var phu: Dictionary = cast.get("r24_action_talisman",{})
        if not phu.is_empty() and R24EarnedGear.commit_talisman(caster,phu,battle.now):
            battle._event("r24_talisman_used",{"actor_id":str(caster["id"]),"item_id":str(phu["item_id"]),"variant":str(phu["variant"]),"cast_id":cast_id})
        if str(cast.get("element","")) == "fire":
            if bool(cast.get("r24_fire_armed",false)):
                caster.erase("r24_talisman_fire_until")
            else:
                var fire := R24EarnedGear.ready_talisman(caster,"design.phu.01",battle.now)
                if not fire.is_empty() and R24EarnedGear.commit_talisman(caster,fire,battle.now):
                    caster["r24_talisman_fire_until"] = battle.now+5.0
                    battle._event("r24_talisman_used",{"actor_id":str(caster["id"]),"item_id":str(fire["item_id"]),"variant":str(fire["variant"]),"cast_id":cast_id})
    if meaningful:
        record_cast_mastery(caster, id, str(cast.get("mastery_event_id", "")),damage_practice,effect_practice)
        # The completed root cast must be owned and have authored windup.
        if (damage_practice or effect_practice) and boss_id.is_empty() and not cast_id.is_empty() and str(caster.get("side","")) == "disciple" and caster.get("v63_skill_loadout",[]).has(id) and float(definition.get("cast_time",0.0)) > 0.0:
            var cast_imprint := R24EarnedGear.ready_chanvan(caster,"design.chanvan.10",battle.now)
            if not cast_imprint.is_empty():
                caster["r24_chanvan_cast_until"] = battle.now+4.0
                R24EarnedGear.commit_chanvan(caster,cast_imprint,battle.now)

static func record_cast_mastery(caster: Dictionary, skill_id: String, event_id: String, damage_practice: bool = false, effect_practice: bool = false) -> bool:
    var disciple = caster.get("linked_disciple", null)
    if event_id.is_empty() or event_id.length() > 512:
        return false
    # Real PvE deliberately detaches character pointers from combat actors.
    # Queue the authored cast receipt in the durable battle snapshot rather
    # than silently dropping mastery or mutating the character during combat.
    if not (disciple is DiscipleState):
        return V63PveMasteryReceipts.queue_cast(caster, skill_id, event_id,damage_practice,effect_practice)
    if not disciple.v63_learned_skill_nodes.has(skill_id):
        return false
    var record: Dictionary = disciple.v63_learned_skill_nodes[skill_id].duplicate(true)
    if V63LearningSystem.record_cast_receipt(record,"mastery_cast_receipts",str(disciple.id),event_id) != 1:
        return false
    var mastery_multiplier := V63SpiritualRootEvaluator.attached_skill_mastery_factor(caster, skill_id)
    record["mastery_xp"] = minf(1000000.0,
        float(record.get("mastery_xp", 0.0)) + mastery_multiplier)
    var maximum := 12 if str(skill_definition(skill_id).get("generation", "human")) == "human" else 3
    record["level"] = mini(maximum, 1 + int(float(record.mastery_xp) / 100.0))
    disciple.v63_learned_skill_nodes[skill_id] = record
    return true

static func _cast_targets(battle: MapBattleV2, caster: Dictionary, cast: Dictionary, effect: String) -> Array:
    var result: Array = []
    var allies := effect in ["guard","heal","cleanse"]
    if str(cast.get("shape","")) == "circle":
        var center: Vector2 = cast.get("center",caster.get("position",Vector2.ZERO))
        var ids: Array = battle.actors.keys()
        var definition := skill_definition(str(cast.get("v63_skill_id","")))
        var prioritize_unmarked := _is_p1_lineage_skill(definition) \
            and str(definition.get("branch","")) == "phong_an_phu" \
            and str(definition.get("lineage","")) == "a" \
            and str(effect) == "mark"
        if prioritize_unmarked:
            var owner_id := str(caster.get("id",""))
            ids.sort_custom(func(a_id: Variant,b_id: Variant):
                    var a: Dictionary = battle.actors[a_id]
                    var b: Dictionary = battle.actors[b_id]
                    var a_marked := _has_live_owner_mark(a,owner_id,battle.now)
                    var b_marked := _has_live_owner_mark(b,owner_id,battle.now)
                    if a_marked != b_marked:
                        return not a_marked
                    var a_distance := center.distance_squared_to(a.get("position",Vector2.ZERO))
                    var b_distance := center.distance_squared_to(b.get("position",Vector2.ZERO))
                    return a_distance < b_distance if not is_equal_approx(a_distance,b_distance) else str(a.get("id","")) < str(b.get("id","")))
        elif battle.world_mode:
            # Nearest to the real AoE centre, not actor-ID order. Support
            # party/effect filtering below still applies before the cap.
            ids.sort_custom(func(a_id: Variant,b_id: Variant) -> bool:
                var a: Dictionary = battle.actors[a_id]
                var b: Dictionary = battle.actors[b_id]
                var da := center.distance_squared_to(a.get("position",Vector2.ZERO))
                var db := center.distance_squared_to(b.get("position",Vector2.ZERO))
                return da < db if not is_equal_approx(da,db) else str(a_id) < str(b_id))
        else:
            ids.sort()
        for raw_id in ids:
            var target: Dictionary = battle.actors[raw_id]
            var same_side := str(target.get("side","")) == str(caster.get("side",""))
            if float(target.get("hp",0.0)) <= 0.0 or same_side != allies \
                    or (allies and not _same_p0_support_party(caster,target)):
                continue
            if (target.position as Vector2).distance_to(center) <= float(cast.get("radius",0.0)):
                result.append(target)
                if result.size() >= mini(int(cast.get("maximum",MAX_TARGETS)),MAX_TARGETS):
                    break
        return result
    if str(cast.get("shape", "")) == "line":
        var origin: Vector2 = cast.get("line_origin", caster.get("position", Vector2.ZERO))
        var direction: Vector2 = cast.get("line_direction", Vector2.ZERO).normalized()
        var length := maxf(0.0, float(cast.get("radius", 0.0)))
        var definition := skill_definition(str(cast.get("v63_skill_id", "")))
        if length <= 0.0 or BOW_LINE_RANGE_SKILL_IDS.has(str(cast.get("v63_skill_id", ""))) or (str(definition.get("branch", "")) == "loi_phu" and _is_p1_lineage_skill(definition)):
            length = maxf(length, float(cast.get("range", length)))
        if direction.length_squared() <= 0.000001:
            return result
        var ids: Array = battle.actors.keys()
        if battle.world_mode:
            # The frontmost valid enemies are hit first along a line. Keep
            # the authored length, width, target cap and party rules.
            ids.sort_custom(func(a_id: Variant,b_id: Variant) -> bool:
                var a: Vector2 = battle.actors[a_id].get("position",Vector2.ZERO)-origin
                var b: Vector2 = battle.actors[b_id].get("position",Vector2.ZERO)-origin
                var da := a.dot(direction)
                var db := b.dot(direction)
                if not is_equal_approx(da,db):
                    return da < db
                var wa := absf(a.cross(direction))
                var wb := absf(b.cross(direction))
                return wa < wb if not is_equal_approx(wa,wb) else str(a_id) < str(b_id))
        else:
            ids.sort()
        for raw_id in ids:
            var candidate: Dictionary = battle.actors[raw_id]
            var same_side := str(candidate.get("side", "")) == str(caster.get("side", ""))
            if float(candidate.get("hp", 0.0)) <= 0.0 or same_side != allies \
                    or (allies and not _same_p0_support_party(caster,candidate)):
                continue
            var offset: Vector2 = candidate["position"] - origin
            if ContactGeometryV1.directed_strip_contains(offset, direction, length, 0.85):
                result.append(candidate)
                if result.size() >= mini(int(cast.get("maximum", MAX_TARGETS)), MAX_TARGETS):
                    break
        return result
    var target: Dictionary = battle.actors.get(str(cast.get("target_id","")),{})
    if not target.is_empty() and float(target.get("hp",0.0)) > 0.0:
        var same_side := str(target.get("side","")) == str(caster.get("side",""))
        if same_side == allies and (not allies or _same_p0_support_party(caster,target)):
            result.append(target)
    return result

static func _heal_target(battle: MapBattleV2, caster: Dictionary, target: Dictionary, skill_id: String, power: float, cast: Dictionary = {}) -> void:
    var owned_heal := not cast.is_empty() and str(skill_definition(skill_id).get("effect","")) == "heal"
    var factor := effective_heal_factor(caster)*(1.0+V63LearningSystem.combat_bonus(caster,"heal_factor",skill_id))*R24EarnedGear.support_factor(caster,target,"healing_done",owned_heal,int(cast.get("maximum",1)) > 1)*R24EarnedGear.support_factor(target,caster,"healing_received",owned_heal)
    var before := float(target.hp)
    var amount := minf(maxf(0.0,float(target.max_hp)*clampf(power,0.0,0.5)*factor),maxf(0.0,float(target.max_hp)-before))
    var adjusted_amount := amount
    if str(target.get("v63_combat_generation", "")) == "immortal":
        adjusted_amount = V63ImmortalSkillCombatSystem.healing_amount(caster, target, amount)
    else:
        adjusted_amount = V63DivineSkillCombatSystem.healing_amount(caster, target, amount)
    amount = minf(adjusted_amount, maxf(0.0, float(target.max_hp) - before))
    if str(skill_definition(skill_id).get("school", "")) == "poison":
        amount = V63PoisonEvolutionV1.heal_allowed(target, amount, battle.now)
    if owned_heal and amount > 0.0 and str(caster.get("id","")) != str(target.get("id","")):
        var imprint := R24EarnedGear.ready_chanvan(caster,"design.chanvan.07",battle.now)
        if not imprint.is_empty():
            var extra := 0.04*float(caster.get("max_hp",0.0))
            if str(target.get("v63_combat_generation","")) == "immortal":
                extra = V63ImmortalSkillCombatSystem.healing_amount(caster,target,extra)
            else:
                extra = V63DivineSkillCombatSystem.healing_amount(caster,target,extra)
            extra = minf(extra,maxf(0.0,float(target.max_hp)-before-amount))
            if str(skill_definition(skill_id).get("school","")) == "poison":
                extra = 0.0 # preserve existing poison recovery budget
            if extra > 0.0:
                amount += extra
                R24EarnedGear.commit_chanvan(caster,imprint,battle.now)
    if owned_heal and amount > 0.0 and str(caster.get("id","")) != str(target.get("id","")) and str(skill_definition(skill_id).get("school","")) != "poison":
        var root_id := str(cast.get("mastery_event_id",""))
        var artifact := R24EarnedGear.ready_artifact(caster,["design.phapbao.03"],battle.now,root_id)
        if not artifact.is_empty():
            var extra := 0.05*float(caster.get("max_hp",0.0))*float(artifact["magnitude"])
            if str(target.get("v63_combat_generation","")) == "immortal":
                extra = V63ImmortalSkillCombatSystem.healing_amount(caster,target,extra)
            else:
                extra = V63DivineSkillCombatSystem.healing_amount(caster,target,extra)
            extra = minf(extra,maxf(0.0,float(target.max_hp)-before-amount))
            if extra > 0.0:
                amount += extra
                R24EarnedGear.commit_artifact(caster,artifact,battle.now,root_id)
    target["hp"] = before+amount
    battle._sync_linked_hp(target)
    _emit_cast_event(battle,cast,"heal",{"caster":str(caster.id),"target":str(target.id),"skill_id":skill_id,"amount":amount,"hp_after":float(target.hp)})

static func _apply_finite_slow(battle: MapBattleV2, caster: Dictionary, target: Dictionary, skill_id: String, cast: Dictionary, definition: Dictionary) -> bool:
    if str(definition.get("school","")) not in ["palm", "curse", "formation"]:
        return false
    var requested_movement_factor := clampf(float(cast.get("slow_movement_factor",definition.get("slow_movement_factor",1.0))),0.5,1.0)
    var strength := 1.0-requested_movement_factor
    var duration := clampf(float(cast.get("duration",definition.get("duration",0.0)))*R24EarnedGear.status_duration_factor(caster,target,skill_id,"slow",str(definition.get("element",""))),MapBattleV2.STEP_SECONDS,8.0)
    var boss_resisted := str(target.get("tier","")) == "boss" or not str(target.get("v63_boss_id","")).is_empty()
    if boss_resisted:
        strength *= clampf(float(cast.get("boss_effect_strength_factor",definition.get("boss_effect_strength_factor",0.35))),0.0,1.0)
        duration *= clampf(float(cast.get("boss_duration_factor",definition.get("boss_duration_factor",0.4))),0.0,1.0)
    var factor := clampf(1.0-strength,0.5,1.0)
    var row := {"caster":str(caster.get("id","")),"skill_id":skill_id,"until":battle.now+duration,"movement_factor":factor,"boss_resisted":boss_resisted}
    var statuses: Dictionary = target.get("status_effects",{})
    var existing: Dictionary = statuses.get("slow",{})
    var existing_factor := float(existing.get("movement_factor",1.0))
    var existing_expired := not existing.is_empty() and battle.now >= float(existing.get("until",-1.0))
    var replace := existing.is_empty() or existing_expired or factor < existing_factor-0.000001 \
        or (is_equal_approx(factor,existing_factor) and float(row["until"]) > float(existing.get("until",-1.0)))
    if not replace or not _r24_status_allowed(battle,caster,target,definition,cast):
        return false
    statuses["slow"] = row
    target["status_effects"] = statuses
    _emit_cast_event(battle,cast,"status_applied",{"caster":str(caster.get("id","")),"target":str(target.get("id","")),"status":"slow","skill_id":skill_id,"until":float(row["until"]),"movement_factor":factor,"boss_resisted":boss_resisted})
    if str(definition.get("school", "")) == "curse":
        _emit_cast_event(battle,cast,"v63_curse_slow_applied",{"caster":str(caster.get("id","")),"target":str(target.get("id","")),"skill_id":skill_id,"until":float(row["until"]),"movement_factor":factor,"boss_resisted":boss_resisted})
    elif str(definition.get("school", "")) == "formation":
        _emit_cast_event(battle,cast,"v63_formation_slow_applied",{"caster":str(caster.get("id","")),"target":str(target.get("id","")),"skill_id":skill_id,"until":float(row["until"]),"movement_factor":factor,"boss_resisted":boss_resisted})
    elif str(definition.get("school", "")) == "palm":
        _emit_cast_event(battle,cast,"v63_palm_slow_applied",{"caster":str(caster.get("id","")),"target":str(target.get("id","")),"skill_id":skill_id,"until":float(row["until"]),"movement_factor":factor,"boss_resisted":boss_resisted})
    return true

static func _cleanse_target(battle: MapBattleV2, caster: Dictionary, target: Dictionary, skill_id: String, count: int, cast: Dictionary = {}) -> int:
    var statuses: Dictionary = target.get("status_effects",{})
    var poison: Array = statuses.get("v63_poison",[])
    var removed := mini(poison.size(),maxi(1,count))
    for _i in range(removed):
        poison.pop_front()
    if poison.is_empty():
        statuses.erase("v63_poison")
    else:
        statuses["v63_poison"] = poison
    var cleared: Array[String] = []
    # Strict global cleanse budget applies to Poison only; bow/fist keep their
    # existing contract until independently reviewed.
    var poison_school := str(skill_definition(skill_id).get("school", "")) == "poison"
    var remaining := maxi(0, maxi(1,count) - removed) if poison_school else maxi(1,count)
    for status_id in ["burn","weaken","slow"]:
        if statuses.has(status_id) and cleared.size() < remaining:
            statuses.erase(status_id)
            cleared.append(status_id)
    var extra_available := poison.size()
    for status_id in ["burn","weaken","slow"]:
        if statuses.has(status_id):
            extra_available += 1
    if extra_available > 0:
        var extra_amount := float(maxi(1,count))*maxf(0.0,R24EarnedGear.owned_non_damage_factor(caster,skill_id,"skill_effect")-1.0)
        var extra := mini(extra_available,floori(extra_amount))
        if extra < extra_available and extra_amount-float(extra) > 0.0 and battle.rng.chance(extra_amount-float(extra)):
            extra += 1
        while extra > 0 and not poison.is_empty():
            poison.pop_front()
            removed += 1
            extra -= 1
        for status_id in ["burn","weaken","slow"]:
            if extra > 0 and statuses.has(status_id):
                statuses.erase(status_id)
                cleared.append(status_id)
                extra -= 1
        if poison.is_empty():
            statuses.erase("v63_poison")
        else:
            statuses["v63_poison"] = poison
    target["status_effects"] = statuses
    var removed_debuff_count := removed + cleared.size()
    _emit_cast_event(battle,cast,"cleanse",{"caster":str(caster.id),"target":str(target.id),"skill_id":skill_id,"poison_stacks":removed,"statuses":cleared,"removed_debuff_count":removed_debuff_count})
    return removed_debuff_count

static func _apply_mark(battle: MapBattleV2, caster: Dictionary, target: Dictionary, skill_id: String, power: float, duration: float, cast: Dictionary = {}) -> void:
    var marks: Dictionary = target.get("v63_marks",{})
    var definition := skill_definition(skill_id)
    var mark_school := str(definition.get("school",""))
    var maximum_factor := 1.15 if mark_school == "blade" else 1.5
    duration *= R24EarnedGear.status_duration_factor(caster,target,skill_id,"mark",str(definition.get("element","")))
    marks[str(caster.id)] = {"owner_id":str(caster.id),"skill_id":skill_id,"school":mark_school,
        "damage_factor":clampf(power,1.0,maximum_factor),"until":battle.now+clampf(duration,0.5,12.0)}
    target["v63_marks"] = marks
    _emit_cast_event(battle,cast,"status_applied",{"caster":str(caster.id),"target":str(target.id),"status":"mark","skill_id":skill_id,"until":float(marks[str(caster.id)].until)})

static func record_blood_mark(battle: MapBattleV2, caster: Dictionary, target: Dictionary, skill_id: String) -> void:
    var definition := skill_definition(skill_id)
    if definition.is_empty() or str(definition.get("branch", "")) != "huyet_quyen" or str(definition.get("effect", "")) != "mark":
        return
    var generation := str(definition.get("generation", definition.get("tier", "human")))
    if generation in ["immortal", "divine"] and str(definition.get("lineage", "")) != "a":
        return
    var marks: Dictionary = target.get("v63_blood_marks", {})
    for key in marks.keys():
        if battle.now >= float(marks[key]):
            marks.erase(key)
    marks[str(caster.id) + "/" + skill_id] = battle.now + 10.0
    target["v63_blood_marks"] = marks
    if marks.size() >= 2 and battle.now >= float(caster.get("v63_blood_frenzy_ready", -1.0)):
        caster["v63_blood_frenzy_until"] = battle.now + 5.0
        caster["v63_blood_frenzy_ready"] = battle.now + 35.0
        battle._event("blood_frenzy", {"caster":str(caster.id),"skill_id":skill_id,"generation":generation,"lineage":str(definition.get("lineage", "")),"until":battle.now+5.0,"family_icd":35.0})

static func _consume_mark(battle: MapBattleV2, caster: Dictionary, target: Dictionary, skill_id: String) -> int:
    var marks: Dictionary = target.get("v63_marks", {})
    var owner_id := str(caster.id)
    var mark: Dictionary = marks.get(owner_id, {})
    if mark.is_empty() or battle.now >= float(mark.get("until", -1.0)):
        return 0
    marks.erase(owner_id)
    if marks.is_empty():
        target.erase("v63_marks")
    else:
        target["v63_marks"] = marks
    battle._event("mark_consumed",{"caster":owner_id,"target":str(target.id),"skill_id":skill_id,"source_skill_id":str(mark.get("skill_id", "")),"stacks":1})
    return 1

static func _apply_poison(battle: MapBattleV2, caster: Dictionary, target: Dictionary, skill_id: String, ratio: float, duration: float, requested: int, element: String, root_cast: bool = false) -> void:
    var statuses: Dictionary = target.get("status_effects",{})
    var stacks: Array = statuses.get("v63_poison",[])
    var owner := str(caster.id)
    var owner_count := 0
    for stack in stacks:
        if str(stack.get("owner_id","")) == owner:
            owner_count += 1
    var boss_source := bool(caster.get("v63_custom_boss_ai",false))
    var owner_cap := POISON_OWNER_CAP
    var add_count := mini(maxi(0,owner_cap-owner_count),maxi(0,POISON_BOSS_TARGET_CAP-stacks.size()))
    add_count = mini(add_count,maxi(1,requested))
    var snapshot := effective_attack_stats(caster,caster.get("stats",{}))
    var poison_factor := effective_poison_factor(caster)*(1.0+V63LearningSystem.combat_bonus(caster,"poison_factor",skill_id))
    if not boss_source and str(caster.get("side","")) == "disciple" and caster.get("v63_skill_loadout",[]).has(skill_id) and not bool(caster.get("is_v63_summon",false)):
        poison_factor *= R24EarnedGear.owned_poison_factor(caster,"dot_potency",target)
        duration *= R24EarnedGear.owned_poison_factor(caster,"control_duration")
    var applied_duration := clampf(duration,1.0,10.0)
    # Only a new stack from an actual owned root cast may spend the imprint.
    # Spread, refresh and capped durations cannot consume it or create ticks.
    if root_cast and add_count > 0 and not boss_source and str(caster.get("side","")) == "disciple" and str(target.get("side","")) == "monster" and float(target.get("hp",0.0)) > 0.0 and caster.get("v63_skill_loadout",[]).has(skill_id):
        var imprint := R24EarnedGear.ready_chanvan(caster,"design.chanvan.11",battle.now)
        var extended := clampf(duration*1.10,1.0,10.0)
        if not imprint.is_empty() and extended > applied_duration:
            applied_duration = extended
            R24EarnedGear.commit_chanvan(caster,imprint,battle.now)
    var ordinals: Dictionary = target.get("v63_poison_ordinals", {})
    var previous_ordinal := int(ordinals.get(owner, 0))
    ordinals[owner] = previous_ordinal + add_count
    target["v63_poison_ordinals"] = ordinals
    for _i in range(add_count):
        stacks.append({"owner_id":owner,"source_skill_id":skill_id,"source_skill_generation_id":skill_id,"stack_ordinal":previous_ordinal+_i+1,"attack_snapshot":snapshot.duplicate(true),
            "ratio":clampf(ratio*poison_factor,0.0,0.2),"element":element,"applied_at":battle.now,
            "next_tick":battle.now+POISON_TICK_INTERVAL_SECONDS,"expires_at":battle.now+applied_duration})
    statuses["v63_poison"] = stacks
    target["status_effects"] = statuses
    if add_count == 0 and owner_count >= owner_cap and \
            V63PoisonEvolutionV1.rule_for_actor(caster) == "owned_poison_maintain":
        if V63PoisonEvolutionV1.refresh_oldest_owned_poison(target, owner, duration, battle.now):
            battle._event("poison_owned_refresh", {"caster":owner,"target":str(target.id),
                "skill_id":skill_id,"stack_count":owner_count})
    battle._event("status_applied",{"caster":owner,"target":str(target.id),"status":"poison","skill_id":skill_id,
        "added":add_count,"owner_stack_count":owner_count+add_count,"target_stack_count":stacks.size(),
        "owner_cap":owner_cap,"target_cap":POISON_BOSS_TARGET_CAP})

static func _consume_poison(battle: MapBattleV2, caster: Dictionary, target: Dictionary, skill_id: String) -> void:
    var statuses: Dictionary = target.get("status_effects",{})
    var stacks: Array = statuses.get("v63_poison",[])
    var retained: Array = []
    var count := 0
    for stack in stacks:
        if str(stack.get("owner_id","")) == str(caster.id):
            count += 1
        else:
            retained.append(stack)
    if retained.is_empty():
        statuses.erase("v63_poison")
    else:
        statuses["v63_poison"] = retained
    target["status_effects"] = statuses
    battle._event("poison_consumed",{"caster":str(caster.id),"target":str(target.id),"skill_id":skill_id,"stacks":count})

static func process_status_effects(battle: MapBattleV2) -> void:
    if battle == null:
        return
    var ids: Array = battle.actors.keys()
    ids.sort()
    for raw_id in ids:
        var target: Dictionary = battle.actors[raw_id]
        if float(target.get("hp",0.0)) <= 0.0:
            continue
        var statuses: Dictionary = target.get("status_effects",{})
        var stacks: Array = statuses.get("v63_poison",[])
        if not stacks.is_empty():
            var kept: Array = []
            var valid_count := 0
            for candidate in stacks:
                var source: Dictionary = battle.actors.get(str(candidate.get("owner_id", "")), {})
                if not source.is_empty() and float(source.get("hp", 0.0)) > 0.0 and battle.now < float(candidate.get("expires_at", -1.0)):
                    valid_count += 1
            var effective_count := float(mini(valid_count, 12)) + float(clampi(valid_count - 12, 0, 12)) * 0.5 + float(maxi(0, valid_count - 24)) * 0.25
            var fair_factor := effective_count / maxf(1.0, float(valid_count))
            var ordinal := 0
            for value in stacks:
                if not (value is Dictionary):
                    continue
                var stack: Dictionary = value
                var owner: Dictionary = battle.actors.get(str(stack.get("owner_id","")),{})
                if owner.is_empty() or float(owner.get("hp",0.0)) <= 0.0 or str(owner.side) == str(target.side) or battle.now >= float(stack.get("expires_at",-1.0)):
                    continue
                kept.append(stack)
                if float(stack.get("next_tick",INF)) <= battle.now+0.000001:
                    var factor := fair_factor
                    var proxy: Dictionary = owner.duplicate(true)
                    proxy["stats"] = stack.get("attack_snapshot",{}).duplicate(true)
                    proxy["hp"] = 1.0
                    proxy["max_hp"] = 1.0
                    proxy["context_sources"] = []
                    proxy["v63_combat_enabled"] = false
                    var event_start := battle.events.size()
                    var kill_start := battle._pending_kill_events.size()
                    var hp_before := float(target.get("hp", 0.0))
                    var damage := battle._deal_direct(proxy,target,float(stack.get("ratio",0.0))*factor,"v63_poison",false,str(stack.get("element","nether")),false)
                    _attribute_poison_tick(battle,target,owner,stack,event_start,kill_start)
                    if damage > 0.0 and owner.get("v63_skill_loadout",[]).has(str(stack.get("source_skill_id",""))):
                        R24EarnedGear.arm_dot_artifact(owner,target,battle.now)
                    battle._event("status_tick",{"caster":str(owner.id),"target":str(target.id),"status":"poison","damage":damage,
                        "source_skill_id":str(stack.get("source_skill_id","")),"source_skill_generation_id":str(stack.get("source_skill_generation_id", "")),
                        "owner_id":str(owner.id),"stack_ordinal":int(stack.get("stack_ordinal", ordinal+1)),"diminishing_factor":factor,
                        "target_hp_before":hp_before,"target_hp_after":float(target.get("hp", 0.0))})
                    stack["next_tick"] = float(stack.get("next_tick",battle.now))+POISON_TICK_INTERVAL_SECONDS
                ordinal += 1
            if kept.is_empty():
                statuses.erase("v63_poison")
            else:
                statuses["v63_poison"] = kept
        target["status_effects"] = statuses
        var marks: Dictionary = target.get("v63_marks",{})
        for owner_id in marks.keys():
            if battle.now >= float(marks[owner_id].get("until",-1.0)):
                marks.erase(owner_id)
        target["v63_marks"] = marks
    V63FormationSkillCombatSystem.process_zones(battle)
    V63SummonSkillCombatSystem.process_summons(battle)

static func _attribute_poison_tick(battle: MapBattleV2, target: Dictionary, owner: Dictionary, stack: Dictionary, event_start: int, kill_start: int) -> void:
    var owner_id := str(owner.get("id", ""))
    var target_id := str(target.get("id", ""))
    var source_skill_id := str(stack.get("source_skill_id", ""))
    var source_generation_id := str(stack.get("source_skill_generation_id", ""))
    var stack_ordinal := int(stack.get("stack_ordinal", 0))
    var attribution := {"damage_source":"poison_dot","source_skill_id":source_skill_id,
        "source_skill_generation_id":source_generation_id,"poison_stack_ordinal":stack_ordinal}
    for event_index in range(event_start, battle.events.size()):
        var event: Dictionary = battle.events[event_index]
        var event_type := str(event.get("type", ""))
        if event_type == "hit" and str(event.get("attacker", "")) == owner_id and str(event.get("target", "")) == target_id and str(event.get("kind", "")) == "v63_poison":
            event.merge(attribution, true)
            battle.events[event_index] = event
        elif event_type == "downed" and str(event.get("actor_id", "")) == target_id:
            event.merge(attribution, true)
            event["killer_actor_id"] = owner_id
            battle.events[event_index] = event
    for kill_index in range(kill_start, battle._pending_kill_events.size()):
        var kill: Dictionary = battle._pending_kill_events[kill_index]
        if str(kill.get("monster_instance_id", "")) == target_id and str(kill.get("killer_actor_id", "")) == owner_id and str(kill.get("damage_kind", "")) == "v63_poison":
            kill.merge(attribution, true)
            battle._pending_kill_events[kill_index] = kill

static func observe_boss_damage(battle: MapBattleV2, actor: Dictionary, hp_before: float,
        attacker: Dictionary = {}, element: String = "", kind: String = "") -> void:
    if battle == null or not bool(actor.get("v63_custom_boss_ai",false)) or not bool(actor.get("v63_combat_enabled",false)):
        return
    if V63DivineSkillCombatSystem.is_divine_boss(str(actor.get("v63_boss_id", ""))):
        V63DivineSkillCombatSystem.observe_boss_damage(battle, actor, hp_before, attacker, element, kind)
        return
    if V63ImmortalSkillCombatSystem.is_immortal_boss(str(actor.get("v63_boss_id", ""))):
        V63ImmortalSkillCombatSystem.observe_boss_damage(battle, actor, hp_before, attacker, element, kind)
        return
    var boss := boss_definition(str(actor.get("v63_boss_id","")))
    var thresholds: Array = boss.get("phase_thresholds",[0.7,0.35])
    var hp_ratio := float(actor.hp)/maxf(1.0,float(actor.get("max_hp",1.0)))
    var phase := clampi(int(actor.get("v63_boss_phase",1)),1,3)
    while phase < 3 and hp_ratio <= float(thresholds[phase-1]):
        phase += 1
        actor["v63_boss_phase"] = phase
        battle._event("v63_boss_phase",{"boss_id":str(actor.v63_boss_id),"actor_id":str(actor.id),"phase":phase,
            "threshold":float(thresholds[phase-2]),"hp_before":hp_before,"hp_after":float(actor.hp),"hp_ratio":hp_ratio})

# Explicit scaled challenge rule: tier bands match the canonical 30 realms.
# Legacy snapshots retain their original realm-1 spawn provenance.
static func boss_challenge_coordinates(boss: Dictionary) -> Vector2i:
    match str(boss.get("tier_band","")):
        "human": return Vector2i(1,1)
        "immortal": return Vector2i(11,1)
        "divine": return Vector2i(int(boss.get("zone_realm_index",30)),int(boss.get("zone_floor_index",10)))
        _: return Vector2i.ZERO

# D16 authored candidate routes; apply only to new ranked finite encounters.
const R24_NAMED_BOSS_ROUTES := {"tmb.boss.thiet_giap_son_vien":{"rank":"thu_linh","region":"thanh_truc_lam","realm":1,"floor":5,"cooldown":120},"tmb.boss.xich_viem_lang_vuong":{"rank":"dai_yeu","region":"bach_thach_khe","realm":1,"floor":7,"cooldown":240},"tmb.boss.bach_doc_chu_hau":{"rank":"yeu_vuong","region":"hac_phong_coc","realm":1,"floor":9,"cooldown":480},"tmb.boss.loi_nguc_tien_tuong":{"rank":"thu_linh","region":"hunt_r11","realm":11,"floor":6,"cooldown":240},"tmb.boss.han_nguyet_ao_hau":{"rank":"dai_yeu","region":"hunt_r15","realm":15,"floor":7,"cooldown":480},"tmb.boss.u_minh_co_tien":{"rank":"yeu_vuong","region":"hunt_r20","realm":20,"floor":10,"cooldown":960},"tmb.boss.cuu_tieu_kiep_long":{"rank":"thu_linh","region":"hunt_r30","realm":30,"floor":10,"cooldown":360},"tmb.boss.bat_diet_huyet_ma_ton":{"rank":"dai_yeu","region":"hunt_r30","realm":30,"floor":10,"cooldown":720},"tmb.boss.thai_so_phap_tac_de":{"rank":"yeu_vuong","region":"hunt_r30","realm":30,"floor":10,"cooldown":1440}}

# Owner decision 2026-12-04: four times faster than D16 candidate.
# The original route values remain the reference. Future paid acceleration
# must use the same life/cooldown authority, not spawn a duplicate life.
const R24_BOSS_COOLDOWN_DIVISOR := 4

static func ranked_boss_cooldown_ticks(boss_id: String) -> int:
    var route: Dictionary = R24_NAMED_BOSS_ROUTES.get(boss_id,{})
    if route.is_empty():
        return 0
    return maxi(1,ceili(float(route["cooldown"])/float(R24_BOSS_COOLDOWN_DIVISOR)))

# D16 candidate recovery coefficients, applied only between attempts.
# One simulation tick is one minute; no offline combat or rewards.
static func ranked_boss_recovery_rate(boss_id: String) -> float:
    match str(R24_NAMED_BOSS_ROUTES.get(boss_id,{}).get("rank","")):
        "thu_linh": return 0.002
        "dai_yeu": return 0.0015
        "yeu_vuong": return 0.001
    return 0.0

static func ranked_boss_recovery(state: SimulationState, boss_id: String) -> Dictionary:
    var latest: Dictionary = {}
    var latest_id := ""
    for key in state.sect.v2_pve_settlement_receipts:
        var receipt = state.sect.v2_pve_settlement_receipts[key]
        if not receipt is Dictionary or str(receipt.get("v63_boss_id","")) != boss_id:
            continue
        if latest.is_empty() or int(receipt.get("settled_tick",0)) > int(latest.get("settled_tick",0)) or (int(receipt.get("settled_tick",0)) == int(latest.get("settled_tick",0)) and str(key) > latest_id):
            latest = receipt
            latest_id = str(key)
    if latest.is_empty() or str(latest.get("outcome","")) == "win":
        return {}
    var life: Dictionary = latest.get("r24_boss_recovery",{})
    if life.is_empty():
        return {}
    var hp := float(life.get("hp_ratio",0.0))
    var phase := int(life.get("phase",0))
    var summoned := int(life.get("summoned_phase",0))
    if not is_finite(hp) or hp <= 0.0 or hp > 1.0 or phase < 1 or phase > 3 or summoned < 1 or summoned > phase or not HuntingMapV2.valid_choice(str(R24_NAMED_BOSS_ROUTES[boss_id]["region"]),int(life.get("difficulty",0))) or str(life.get("life_id","")).is_empty():
        return {"invalid":true}
    var result := life.duplicate(true)
    var elapsed := maxi(0,state.tick-int(latest.get("settled_tick",0)))*60
    result["hp_ratio"] = minf(1.0,hp+float(maxi(0,elapsed-20))*ranked_boss_recovery_rate(boss_id))
    result["available_tick"] = int(latest.get("settled_tick",0))+(8 if bool(life.get("retreated",false)) else 1)
    return result

# Authoritative territory and timing projection, derived from the existing
# settlement/active-run ledger. Reading a marker never spawns or rerolls.
static func ranked_boss_coordinates(boss_id: String) -> Vector2i:
    var route: Dictionary = R24_NAMED_BOSS_ROUTES.get(boss_id,{})
    return Vector2i(int(route.get("realm",0)),int(route.get("floor",0)))

static func ranked_boss_world_status(state: SimulationState, boss_id: String) -> Dictionary:
    var route: Dictionary = R24_NAMED_BOSS_ROUTES.get(boss_id,{})
    if state == null or route.is_empty():
        return {"ok":false,"phase":"unknown"}
    var region := str(route["region"])
    var result := {"ok":true,"boss_id":boss_id,"region":region,"rank":str(route["rank"]),"phase":"ready","available_tick":0,"can_challenge":true}
    for raw in state.sect.v2_pve_active_runs.values():
        if raw is Dictionary and str(raw.get("v63_boss_id","")) == boss_id:
            result["phase"] = "active"
            result["can_challenge"] = false
            return result
    var admission := ranked_boss_admission(state,boss_id,region)
    var life := ranked_boss_recovery(state,boss_id)
    if bool(life.get("invalid",false)):
        result["phase"] = "invalid"
        result["can_challenge"] = false
        return result
    if not life.is_empty():
        result["hp_ratio"] = float(life["hp_ratio"])
        result["boss_phase"] = int(life["phase"])
        result["difficulty"] = int(life["difficulty"])
        result["life_id"] = str(life["life_id"])
        result["available_tick"] = int(life["available_tick"])
        result["can_challenge"] = bool(admission.get("ok",false))
        result["phase"] = "ready" if result["can_challenge"] else ("retreated" if bool(life.get("retreated",false)) else "recovering")
        return result
    var ready_tick := int(admission.get("available_tick",0))
    if not bool(admission.get("ok",false)) and str(admission.get("reason","")) != "named_boss_cooldown":
        result["phase"] = "invalid"
        result["can_challenge"] = false
        return result
    # Cooldown remains exactly the owner-approved fourfold duration.
    # D16 warning 30/60/90s is rounded up to existing simulation minutes.
    if ready_tick > state.tick:
        var warning := 2 if str(route["rank"]) == "yeu_vuong" else 1
        result["available_tick"] = ready_tick
        result["can_challenge"] = false
        result["phase"] = "warning" if ready_tick-state.tick <= warning else "cooldown"
    return result

static func ranked_boss_admission(state: SimulationState, boss_id: String, region: String) -> Dictionary:
    var route: Dictionary = R24_NAMED_BOSS_ROUTES.get(boss_id,{})
    if route.is_empty() or str(route["region"]) != region:
        return _failure("ranked_boss_wrong_territory")
    for snapshot in state.sect.v2_pve_active_runs.values():
        if snapshot is Dictionary and str(snapshot.get("v63_boss_id","")) == boss_id:
            return _failure("named_boss_life_already_active")
    var recovery := ranked_boss_recovery(state,boss_id)
    if bool(recovery.get("invalid",false)):
        return _failure("invalid_ranked_boss_recovery")
    if not recovery.is_empty():
        if state.tick < int(recovery["available_tick"]):
            return {"ok":false,"reason":"named_boss_recovering","available_tick":int(recovery["available_tick"])}
        return {"ok":true,"route":route.duplicate(true),"cooldown_ticks":ranked_boss_cooldown_ticks(boss_id),"recovery":recovery}
    var available_tick := 0
    for receipt in state.sect.v2_pve_settlement_receipts.values():
        if receipt is Dictionary and str(receipt.get("v63_boss_id","")) == boss_id:
            available_tick = maxi(available_tick,int(receipt.get("settled_tick",0))+ranked_boss_cooldown_ticks(boss_id))
    if state.tick < available_tick:
        return {"ok":false,"reason":"named_boss_cooldown","available_tick":available_tick}
    return {"ok":true,"route":route.duplicate(true),"cooldown_ticks":ranked_boss_cooldown_ticks(boss_id)}

static func install_boss_spawn(spawn_data: Dictionary, boss_id: String, scale_to_tier: bool = false, ranked: bool = false) -> Dictionary:
    var boss := boss_definition(boss_id)
    var monsters = spawn_data.get("monsters",null)
    if boss.is_empty() or not bool(spawn_data.get("ok",false)) or not (monsters is Array) or monsters.is_empty():
        return _failure("unknown_boss_or_spawn")
    # A named challenge is installed exactly once. Restore reconstructs from
    # a fresh seeded spawn, not from an already installed challenge.
    if not str(spawn_data.get("v63_boss_id","")).is_empty():
        return _failure("boss_challenge_already_installed")
    for entry in monsters:
        if not (entry is Dictionary) or bool(entry.get("v63_custom_boss_ai",false)) or not str(entry.get("v63_boss_id","")).is_empty():
            return _failure("boss_challenge_duplicate_or_invalid_actor")
    var region_id := str(spawn_data.get("region_id",""))
    var level := int(spawn_data.get("level",0))
    if not HuntingMapV2.valid_choice(region_id,level):
        return _failure("boss_spawn_map_identity_invalid")
    var row: Dictionary = monsters[0]
    var coords := Vector2i.ZERO
    var ranked_route: Dictionary = R24_NAMED_BOSS_ROUTES.get(boss_id,{})
    if ranked:
        if ranked_route.is_empty() or str(ranked_route["region"]) != region_id:
            return _failure("ranked_boss_wrong_territory")
        coords = Vector2i(int(ranked_route["realm"]),int(ranked_route["floor"]))
    elif HuntingMapV2.R24_REGIONS.has(region_id):
        # R24 regions have authored actor floors, not a legacy map floor.
        # Do not read a missing REGION_CONTENT key or downscale the region.
        var region: Dictionary = HuntingMapV2.R24_REGIONS[region_id]
        if int(row.get("realm_index",0)) != int(region["realm"]):
            return _failure("boss_spawn_region_realm_mismatch")
        coords = Vector2i(int(region["realm"]),int(row.get("floor_index",0)))
        if coords.y < 1 or coords.y > 10:
            return _failure("boss_spawn_region_floor_invalid")
    else:
        var region: Dictionary = HuntingMapV2.REGION_CONTENT[region_id]
        coords = Vector2i(int(region.realm),int(region.floor))
    if not ranked and scale_to_tier and str(boss.get("tier_band","")) != "human":
        var required := boss_challenge_coordinates(boss)
        if not HuntingMapV2.R24_REGIONS.has(region_id) or required.x*10+required.y > coords.x*10+coords.y:
            coords = required
    var origin := MonsterCatalogueV2.create_actor(str(boss.origin_species_id),coords.x,coords.y,str(spawn_data.encounter_id)+"/v63_boss")
    if not bool(origin.get("ok",false)):
        return origin
    var spec: Dictionary = HuntingMapV2.LEVELS[level]
    var base: Dictionary = MonsterCatalogueV2.TIERS[str(origin.tier)]
    var boss_tier: Dictionary = MonsterCatalogueV2.TIERS["boss"]
    var stats: Dictionary = origin.stats.duplicate(true)
    for stat in ["max_hp","attack","defense"]:
        var key: String = "hp" if stat == "max_hp" else str(stat)
        stats[stat] = float(stats[stat])*float(spec[key])*float(boss_tier[stat])/maxf(0.001,float(base[stat]))*float(boss.get("boss_"+key+"_factor",1.0))
    origin["id"] = str(row.get("id",""))
    origin["encounter_id"] = str(spawn_data.encounter_id)+"/"+str(row.get("id",""))
    origin["position"] = row.get("position",Vector2(23,8))
    origin["region_id"] = region_id
    origin["difficulty_level"] = level
    origin["tier"] = "boss"
    origin["stats"] = stats
    origin["hp"] = float(stats.max_hp)
    origin["v63_boss_id"] = boss_id
    origin["v63_custom_boss_ai"] = true
    origin["v63_combat_enabled"] = true
    origin["v63_boss_phase"] = 1
    origin["v63_skill_ready"] = {}
    origin["v63_boss_counter_window"] = {}
    origin["v63_boss_break_gauge"] = 0
    origin["v63_boss_stagger_until"] = -1.0
    var result: Dictionary = spawn_data.duplicate(true)
    var updated: Array = monsters.duplicate(true)
    updated[0] = origin
    if not ranked and scale_to_tier and str(boss.get("tier_band","")) != "human":
        # Rebuild every escort with its original species and spawn identity.
        for i in range(1,updated.size()):
            var prior: Dictionary = updated[i]
            var escort := MonsterCatalogueV2.create_actor(str(prior["species_id"]),coords.x,coords.y,str(prior["encounter_id"]))
            if not bool(escort.get("ok",false)):
                return escort
            for key in ["id","position","region_id","difficulty_level"]:
                escort[key] = prior[key]
            var escort_stats: Dictionary = escort["stats"]
            for stat in ["max_hp","attack","defense"]:
                var channel := "hp" if stat == "max_hp" else str(stat)
                escort_stats[stat] = float(escort_stats[stat])*float(spec[channel])
            escort["hp"] = float(escort_stats["max_hp"])
            updated[i] = escort
    if scale_to_tier:
        result["v63_boss_scale_version"] = 1
    if ranked:
        origin["r24_boss_rank"] = str(ranked_route["rank"])
        updated[0] = origin
        result["r24_named_boss_rank_version"] = 1
    result["monsters"] = updated
    result["has_boss"] = true
    result["v63_boss_id"] = boss_id
    return {"ok":true,"spawn_data":result,"boss_actor":origin.duplicate(true)}

static func validate_battle(battle: MapBattleV2, expected_boss_id: String = "") -> Array[String]:
    var errors: Array[String] = []
    if battle == null:
        return ["missing_human_battle"]
    var observed_boss := ""
    for raw_id in battle.actors.keys():
        var actor: Dictionary = battle.actors[raw_id]
        var loadout = actor.get("v63_skill_loadout",[])
        var ready = actor.get("v63_skill_ready",{})
        if not (loadout is Array) or not (ready is Dictionary):
            errors.append("invalid_v63_actor_action_state:"+str(raw_id))
            continue
        var boss_id := str(actor.get("v63_boss_id",""))
        var custom_boss := bool(actor.get("v63_custom_boss_ai",false))
        var valid_actions: Dictionary = {}
        if custom_boss:
            var boss := boss_definition(boss_id)
            if boss.is_empty() or not observed_boss.is_empty():
                errors.append("unknown_or_duplicate_v63_boss:"+boss_id)
            else:
                var species: Dictionary = MonsterCatalogueV2.SPECIES.get(str(boss.origin_species_id),{})
                if str(actor.get("side","")) != "monster" or str(actor.get("species_id","")) != str(boss.origin_species_id) or str(actor.get("race_id","")) != str(species.get("race_id","")) or str(actor.get("tier","")) != "boss":
                    errors.append("v63_boss_identity_mismatch:"+boss_id)
                var phase = actor.get("v63_boss_phase",1)
                if not (phase is int or phase is float) or not is_finite(float(phase)) or float(phase) != floor(float(phase)) or float(phase) < 1.0 or float(phase) > 3.0:
                    errors.append("invalid_v63_boss_phase:"+boss_id)
                for action_id in boss.skill_ids:
                    valid_actions[str(action_id)] = true
            observed_boss = boss_id
        elif not boss_id.is_empty():
            errors.append("v63_boss_marker_without_ai:"+str(raw_id))
        for raw_skill_id in loadout:
            var skill_id := str(raw_skill_id)
            if skill_definition(skill_id).is_empty() or valid_actions.has(skill_id):
                errors.append("unknown_or_duplicate_v63_actor_skill:"+skill_id)
            valid_actions[skill_id] = true
        var innate_id := str(actor.get("v63_innate_skill_id",""))
        if not innate_id.is_empty():
            var innate := skill_definition(innate_id)
            if innate.is_empty() or str(innate.slot) != "innate" or str(innate.branch) != str(actor.get("v63_combat_branch_id","")):
                errors.append("invalid_v63_derived_innate:"+innate_id)
        for ready_id in ready.keys():
            var value = ready[ready_id]
            if not valid_actions.has(str(ready_id)) or not (value is int or value is float) or is_nan(float(value)) or is_inf(float(value)) or float(value) < 0.0 or float(value) > battle.now+90.0:
                errors.append("invalid_v63_skill_cooldown:"+str(ready_id))
        var pending = actor.get("v63_pending_cast",{})
        if not (pending is Dictionary):
            errors.append("invalid_v63_pending_cast_record:"+str(raw_id))
        elif not pending.is_empty():
            var cast_id := str(pending.get("v63_skill_id",""))
            var cast_boss := str(pending.get("v63_boss_id",""))
            var definition: Dictionary = boss_skill_definitions(cast_boss).get(cast_id,{}) if not cast_boss.is_empty() else skill_definition(cast_id)
            var target: Dictionary = battle.actors.get(str(pending.get("target_id","")),{})
            var deadline = pending.get("ready",null)
            var effect := str(pending.get("effect",""))
            var same_side := str(target.get("side","")) == str(actor.get("side",""))
            var valid := not definition.is_empty() and valid_actions.has(cast_id)
            valid = valid and (cast_boss == boss_id if custom_boss else cast_boss.is_empty())
            if target.is_empty() or (same_side and effect not in ["guard","heal","cleanse"]) or not valid or not EFFECTS.has(effect):
                errors.append("invalid_v63_pending_cast:"+cast_id)
            if not (deadline is int or deadline is float) or is_nan(float(deadline)) or is_inf(float(deadline)) or float(deadline) < battle.now or float(deadline) > battle.now+90.0:
                errors.append("invalid_v63_pending_cast_deadline:"+cast_id)
            var ratio = pending.get("ratio",null)
            var valid_ratio: bool = (ratio is int or ratio is float) and is_finite(float(ratio)) and float(ratio) > 0.0
            # CI275: a non-damaging Formation guard legitimately snapshots zero damage.
            # Bind the exception to its existing definition; never accept a zero damage cast.
            if (ratio is int or ratio is float) and float(ratio) == 0.0 and valid and not custom_boss and cast_boss.is_empty():
                var power = pending.get("power",null)
                var duration = pending.get("duration",null)
                valid_ratio = str(actor.get("side","")) == "disciple" and str(definition.get("school","")) == "formation" \
                    and effect == "guard" and str(definition.get("effect","")) == "guard" \
                    and float(definition.get("damage_ratio",-1.0)) == 0.0 \
                    and str(pending.get("element","")) == str(definition.get("element","")) \
                    and (power is int or power is float) and is_finite(float(power)) and float(power) > 0.0 \
                    and (duration is int or duration is float) and is_finite(float(duration)) and float(duration) > 0.0
            if not valid_ratio or not CombatStatsV2.ELEMENTS.has(str(pending.get("element",""))):
                errors.append("invalid_v63_pending_cast_values:"+cast_id)
    if expected_boss_id.is_empty() and not observed_boss.is_empty():
        errors.append("unexpected_v63_boss")
    elif not expected_boss_id.is_empty() and observed_boss != expected_boss_id:
        errors.append("v63_boss_identity_mismatch")
    return errors

# Derived basic/movement nodes inherit the equipped lineage, not personal XP.
static func is_derived_equipped_move(disciple: DiscipleState, skill_id: String) -> bool:
    if disciple == null:
        return false
    var definition := skill_definition(skill_id)
    var generation := str(definition.get("generation",""))
    var slot := str(definition.get("slot",""))
    var school := str(definition.get("school",""))
    var own: Dictionary = branch_definitions().get(str(disciple.v63_combat_branch_id),{})
    if generation not in ["immortal","divine"] or slot not in ["basic","mobility"] \
        or str(own.get("school","")) != school or skill_id != "tmb.skill.%s.%s.%s.base" % [school,slot,generation]:
        return false
    var best := ""
    for raw_id in disciple.v63_equipped_skill_ids:
        var id := str(raw_id)
        if not disciple.v63_learned_skill_nodes.has(id):
            continue
        var equipped := skill_definition(id)
        if str(equipped.get("branch","")) != str(disciple.v63_combat_branch_id) or str(equipped.get("lineage","")) not in ["a","b"]:
            continue
        if str(equipped.get("generation","")) == "divine":
            best = "divine"
        elif str(equipped.get("generation","")) == "immortal" and best.is_empty():
            best = "immortal"
    return best == generation

static func validate_state(state: SimulationState) -> Array[String]:
    if state == null:
        return ["missing_human_combat_state"]
    var errors: Array[String] = []
    var loaded := load_catalogue()
    if not bool(loaded.get("ok",false)):
        errors.append_array(loaded.get("errors",[]))
        return errors
    var definitions := skill_definitions()
    var branches := branch_definitions()
    for raw_disciple in state.disciples.values():
        var disciple: DiscipleState = raw_disciple
        var branch_id := str(disciple.v63_combat_branch_id)
        if not branch_id.is_empty() and not branches.has(branch_id):
            errors.append("%s has an unknown Human branch." % disciple.display_name)
        for raw_id in disciple.v63_learned_skill_nodes.keys():
            var id := str(raw_id)
            var record = disciple.v63_learned_skill_nodes[raw_id]
            var skill: Dictionary = definitions.get(id,{})
            var valid_source := false
            if record is Dictionary and not skill.is_empty():
                if is_sect_training_skill(skill):
                    var own: Dictionary = branches.get(branch_id,{})
                    var skill_branch := str(skill.get("branch",""))
                    var generation := str(skill.get("generation","human"))
                    var expected_source := "sect_training_e3" if generation == "human" else "sect_training_e4"
                    valid_source = str(record.get("source_kind","")) == expected_source and str(record.get("source_codex_id","")).is_empty() \
                        and not branch_id.is_empty() and str(own.get("school","")) == str(skill.get("school","")) \
                        and (skill_branch.is_empty() or skill_branch == branch_id)
                    if str(skill.get("variant_type","")) == "rare_replacement":
                        valid_source = valid_source and rare_study_owned(state,disciple,id)
                    if generation != "human":
                        var parent_id := str(skill.get("parent_skill_id",""))
                        var parent: Dictionary = definitions.get(parent_id,{})
                        valid_source = valid_source and disciple.v63_learned_skill_nodes.has(parent_id) \
                            and not parent.is_empty() and str(parent.get("family_id","")) == str(skill.get("family_id",""))
                else:
                    valid_source = bool(skill.get("archivable",false)) and str(record.get("source_codex_id","")) == str(skill.get("source_codex_id",""))
            if not valid_source or int(record.get("learned_tick",-1)) < 0 or float(record.get("mastery_xp",-1.0)) < 0.0:
                errors.append("%s has invalid Human skill knowledge %s." % [disciple.display_name,id])
        var seen: Dictionary = {}
        var seen_families: Dictionary = {}
        var equipped_immortal_lineages: Dictionary = {}
        var counts := {"basic":0,"active":0,"ultimate":0,"mobility":0,"passive":0}
        for raw_id in disciple.v63_equipped_skill_ids:
            var id := str(raw_id)
            var skill: Dictionary = definitions.get(id,{})
            var slot := str(skill.get("slot",""))
            var skill_branch := str(skill.get("branch",""))
            var family_id := str(skill.get("family_id", ""))
            if skill.is_empty() or not disciple.v63_learned_skill_nodes.has(id) or seen.has(id):
                errors.append("%s has an unlearned or duplicate Human skill." % disciple.display_name)
            elif not skill_branch.is_empty() and skill_branch != branch_id:
                errors.append("%s has a Human skill equipped from another branch." % disciple.display_name)
            else:
                seen[id] = true
                if not family_id.is_empty() and seen_families.has(family_id):
                    errors.append("%s has multiple active successors in skill family %s." % [disciple.display_name,family_id])
                elif not family_id.is_empty():
                    seen_families[family_id] = id
                if str(skill.get("generation", "")) in ["immortal", "divine"]:
                    var lineage := str(skill.get("lineage", ""))
                    if equipped_immortal_lineages.has(skill_branch) and str(equipped_immortal_lineages[skill_branch]) != lineage:
                        errors.append("%s has both A/B Immortal paths equipped in %s." % [disciple.display_name,skill_branch])
                    else:
                        equipped_immortal_lineages[skill_branch] = lineage
                if counts.has(slot):
                    counts[slot] += 1
        if disciple.v63_equipped_skill_ids.size() > MAX_SKILLS_PER_DISCIPLE or counts.active > 4 or counts.passive > 5 or counts.basic > 1 or counts.ultimate > 1 or counts.mobility > 1:
            errors.append("%s exceeds Human skill slot bounds." % disciple.display_name)
    return errors
