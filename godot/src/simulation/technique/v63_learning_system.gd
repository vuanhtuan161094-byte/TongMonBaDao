class_name V63LearningSystem
extends RefCounted

const SwordV4G1Progression = preload("res://src/simulation/combat/sword_v4_g1_progression.gd")
const CATALOGUE_PATH := "res://data/combat/v63_learning_catalog.json"
const MAX_OPERATION_ID_LENGTH := 160
const MAX_MASTERY_DELTA := 1000000.0
const VALID_SLOTS := ["main", "aux_1", "aux_2"]
const R24_TECHNIQUE_PATH := "res://data/combat/r24_earned_techniques.json"
static var _r24_definitions: Dictionary = {}
static var _r24_loaded := false
static var _r24_legacy_effects: Dictionary = {}
static var _r24_skill_routes: Dictionary = {}

static func r24_skill_routes() -> Dictionary:
    if _r24_skill_routes.is_empty():
        var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/r24_direct_skill_study.json"))
        if parsed is Dictionary:
            _r24_skill_routes = parsed
    return _r24_skill_routes

static func study_definition(key: StringName) -> Dictionary:
    var route: Dictionary = r24_skill_routes().get(str(key),{})
    if not route.is_empty():
        return route.duplicate(true)
    return definition(key)

# Planner-only early rejection. The canonical admission still repeats all
# gates in its original order; public rejection reasons remain unchanged.
static func _auto_direct_source_blocked(learner: DiscipleState, key: String) -> bool:
    var route: Dictionary = r24_skill_routes().get(key,{})
    return not route.is_empty() and bool(route.get("r24_skill_study",false)) and not direct_skill_source_reason(learner,route).is_empty()

static func uses_r24_skill_study(state: SimulationState, skill_id: String) -> bool:
    return EconomySystem.new().r24_funded_jobs_enabled(state) and r24_skill_routes().has(skill_id)

static func _direct_skill_practice_reason(disciple: DiscipleState, route: Dictionary) -> String:
    if not DiscipleRealmProgressV2.progression_ready(disciple) or R24EarnedGear.realm(disciple) < int(route["required_realm"]):
        return "r24_skill_realm_required"
    var parent_id := str(route.get("required_parent_node",""))
    if not parent_id.is_empty() and not disciple.v63_learned_skill_nodes.has(parent_id):
        return "r24_skill_predecessor_required"
    var source_id := str(route["source_skill_id"])
    var known: Dictionary = disciple.v63_learned_skill_nodes.get(source_id,{})
    if known.is_empty():
        return "r24_skill_source_not_learned"
    var practice_kind := str(route.get("practice_kind","damage"))
    var practice_key := "r24_effect_practice" if practice_kind == "effect" else "r24_damage_practice"
    var encounters: Dictionary = known.get(practice_key,{}).get(str(route["required_map"]),{})
    if encounters.size() < int(route["practice_receipts"]):
        return "r24_skill_distinct_%s_practice_required:%d/%d"%[practice_kind,encounters.size(),int(route["practice_receipts"])]
    if float(known.get("mastery_xp",0.0)) < float(route["previous_mastery"]):
        return "r24_skill_predecessor_mastery_required"
    return ""

static func direct_skill_source_reason(disciple: DiscipleState, route: Dictionary) -> String:
    var reason := _direct_skill_practice_reason(disciple,route)
    if not reason.is_empty():
        return reason
    if int(route["required_realm"]) >= 11:
        var skill := V63HumanSkillCombatSystem.skill_definition(str(route["id"]))
        var main := definition(disciple.active_technique_main)
        var mastery: Dictionary = disciple.known_techniques.get(str(disciple.active_technique_main),{})
        if str(main.get("school","")) != str(skill.get("school","")) or int(mastery.get("mastery_stage",0)) < 3:
            return "r24_skill_main_mastery_3_required"
    return ""

# Read-only CSD03 G1 source preflight, using the SAME realm, known source,
# distinct practice and raw mastery checks as canonical R24. The caller's
# calibration thresholds are NOT an authored paid study route or entitlement.
# Intentionally cannot pass uses_r24_skill_study/start_study or grant anything.
static func sword_v4_g1_source_preflight(disciple: DiscipleState, family_id: String, practice_min: int, raw_mastery_min: float = 0.0) -> Dictionary:
    var realm := SwordV4G1Progression.first_learn_realm(family_id)
    var map_id := SwordV4G1Progression.practice_map(family_id)
    if disciple == null or realm <= 0 or practice_min < 1 or practice_min > 64 or not is_finite(raw_mastery_min) or raw_mastery_min < 0.0 or raw_mastery_min > 1000000.0:
        return {"ok":false,"can_learn":false,"reason":"invalid_v4_preflight"}
    if map_id != "hunt_r01" and not HuntingMapV2.R24_REGIONS.has(map_id):
        return {"ok":false,"can_learn":false,"reason":"v4_source_map_unavailable"}
    var route := {"required_realm":realm,"required_parent_node":"","source_skill_id":SwordV4G1Progression.COMMON_SOURCE_ID,"practice_kind":"damage","required_map":map_id,"practice_receipts":practice_min,"previous_mastery":raw_mastery_min}
    var reason := _direct_skill_practice_reason(disciple,route)
    if reason.is_empty() and realm >= 11:
        var main := definition(disciple.active_technique_main)
        var mastery: Dictionary = disciple.known_techniques.get(str(disciple.active_technique_main),{})
        if str(main.get("school","")) != "sword" or int(mastery.get("mastery_stage",0)) < 3:
            reason = "r24_skill_main_mastery_3_required"
    return {"ok":true,"can_learn":false,"practice_ready":reason.is_empty(),"practice_reason":reason,"reason":"v4_entitlement_and_paid_quote_pending","family_id":family_id,"realm":realm,"required_map":map_id,"source_skill_id":SwordV4G1Progression.COMMON_SOURCE_ID,"practice_min":practice_min,"raw_mastery_min":raw_mastery_min}

# Stage a DETACHED candidate family record with existing exactly-once history.
# No DiscipleState mutation and no Save schema/owner activation. Only the future
# authorized canonical producer may pass a meaningful accepted root and global
# simulation clock. A fixture or caller-supplied boolean is not a source grant.
static func stage_sword_v4_g1_practice(record: Dictionary, family_id: String, disciple_id: String, encounter_id: String, event_id: String, clock_ms: int, meaningful: bool) -> Dictionary:
    if str(record.get("family_id","")) != family_id or str(record.get("owner_id","")) != disciple_id or disciple_id.is_empty() or encounter_id.is_empty() or event_id.length() > 512:
        return {"ok":false,"reason":"candidate_identity"}
    var prefix := "%s/%s/"%[encounter_id,disciple_id]
    var suffix := event_id.substr(prefix.length()) if event_id.begins_with(prefix) else ""
    if not suffix.is_valid_int() or int(suffix) <= 0 or int(suffix) > 9007199254740991 or str(int(suffix)) != suffix:
        return {"ok":false,"reason":"candidate_receipt_identity"}
    var next := record.duplicate(true)
    var receipt_status := record_cast_receipt(next,"family_practice_receipts",disciple_id,event_id)
    if receipt_status != 1:
        return {"ok":false,"reason":"duplicate_receipt" if receipt_status == 0 else "invalid_receipt_history"}
    var transition := SwordV4G1Progression.practice_candidate(family_id,int(record.get("credit_ms",-1)),int(record.get("last_practice_ms",-2)),clock_ms,meaningful)
    if not bool(transition.get("ok",false)):
        return transition
    next["credit_ms"] = transition["credit_ms"]
    next["last_practice_ms"] = transition["last_practice_ms"]
    # XP and level are derived from credit, not independently mutable counters.
    return {"ok":true,"record":next,"xp":transition["xp"],"level":transition["level"],"preview_only":true}

static func r24_legacy_effects() -> Dictionary:
    if _r24_legacy_effects.is_empty():
        var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/r24_technique_legacy_effects.json"))
        if parsed is Dictionary:
            _r24_legacy_effects = parsed
    return _r24_legacy_effects

# One strongest eligible effect per authored branch. Main/aux never stack
# another generation or lineage of the same branch effect.
static func combat_effects(state: SimulationState, disciple: DiscipleState) -> Array:
    var result: Dictionary = {}
    if not EconomySystem.new().r24_funded_jobs_enabled(state) or not state.sect.v63_learning_opt_in:
        return []
    var selected := str(disciple.v63_combat_branch_id)
    var branch: Dictionary = V63HumanSkillCombatSystem.branch_definitions().get(selected,{})
    var slots: Array = [str(disciple.active_technique_main)]
    slots.append_array(disciple.active_technique_aux)
    for index in range(slots.size()):
        var key := str(slots[index])
        if key.is_empty() or not disciple.known_techniques.has(key):
            continue
        var info := definition(StringName(key))
        if str(info.get("school","")) != str(branch.get("school","")) or str(info.get("branch","")) != selected:
            continue
        var profile: Dictionary = info.get("effect",r24_legacy_effects().get(key,{}))
        var values: Array = profile.get("mastery_values",[])
        var record: Dictionary = disciple.known_techniques[key]
        var xp := float(record.get("mastery_xp",0.0))
        if not is_finite(xp) or xp < 0.0 or values.size() != 5:
            continue
        var amount := float(values[mastery_stage_for_xp(xp)])*(1.0 if index == 0 else float(profile.get("aux_factor",0.5)))
        var group := str(profile.get("unique_group",selected))
        var previous: Dictionary = result.get(group,{})
        if amount > float(previous.get("value",0.0)):
            result[group] = {"id":key,"channel":str(profile.get("channel","")),"condition":str(profile.get("condition","")),"school":str(info["school"]),"branch":selected,"value":amount}
    return result.values()

static func combat_bonus(actor: Dictionary, channel: String, skill_id: String = "", element: String = "", guarding: bool = false) -> float:
    var amount := 0.0
    var skill: Dictionary = V63HumanSkillCombatSystem.skill_definition(skill_id) if not skill_id.is_empty() else {}
    for effect in actor.get("r24_technique_effects",[]):
        if not effect is Dictionary or str(effect.get("channel","")) != channel:
            continue
        if not skill_id.is_empty() and (str(skill.get("school","")) != str(effect.get("school","")) or (not str(skill.get("branch","")).is_empty() and str(skill.get("branch","")) != str(effect.get("branch","")))):
            continue
        var condition := str(effect.get("condition",""))
        if condition in ["active guard, only valid incoming damage","valid incoming damage during guard"] and not guarding:
            continue
        if condition in ["eligible fire palm damage","owned fire skill, not consumable item"] and element != "fire":
            continue
        if condition == "owned lightning skill, not consumable item" and element != "lightning":
            continue
        if condition == "owned line direct skill" and str(skill.get("shape","")) != "line":
            continue
        if condition == "owned ranged sword packet" and (skill_id.is_empty() or float(skill.get("range",0.0)) <= 2.0):
            continue
        if is_finite(float(effect.get("value",0.0))):
            amount += float(effect["value"])
    return amount

# Preserve legacy exact keys. Overflow stores exact sequence intervals per
# encounter, not a lossy high-water mark. 1=new, 0=replay, -1=invalid.
static func record_cast_receipt(record: Dictionary, history_key: String, disciple_id: String, event_id: String) -> int:
    var raw_history = record.get(history_key,{})
    var range_key := history_key+"_ranges"
    var raw_ranges = record.get(range_key,{})
    if not raw_history is Dictionary or not raw_ranges is Dictionary or event_id.is_empty():
        return -1
    var history: Dictionary = raw_history
    var ranges: Dictionary = raw_ranges
    if history.has(event_id):
        return 0
    if history.size() < 4096 and ranges.is_empty():
        history[event_id] = true
        record[history_key] = history
        return 1
    var delimiter := "/"+disciple_id+"/"
    var index := event_id.rfind(delimiter)
    if disciple_id.is_empty() or index <= 0:
        return -1
    var encounter := event_id.substr(0,index)
    var suffix := event_id.substr(index+delimiter.length())
    if not suffix.is_valid_int():
        return -1
    var sequence := int(suffix)
    if sequence <= 0 or sequence > 9007199254740991 or str(sequence) != suffix:
        return -1
    var raw_intervals = ranges.get(encounter,[])
    if not raw_intervals is Array:
        return -1
    var intervals: Array = []
    var last_end := 0
    for raw_interval in raw_intervals:
        if not raw_interval is String:
            return -1
        var parts := str(raw_interval).split(":")
        if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
            return -1
        var lo := int(parts[0])
        var hi := int(parts[1])
        if lo <= last_end or hi < lo or hi > 9007199254740991 or str(lo) != parts[0] or str(hi) != parts[1]:
            return -1
        if sequence >= lo and sequence <= hi:
            return 0
        intervals.append([lo,hi])
        last_end = hi
    intervals.append([sequence,sequence])
    intervals.sort_custom(func(a,b): return int(a[0]) < int(b[0]))
    var merged: Array = []
    for interval in intervals:
        if not merged.is_empty() and int(interval[0]) <= int(merged[-1][1])+1:
            merged[-1][1] = maxi(int(merged[-1][1]),int(interval[1]))
        else:
            merged.append(interval)
    var encoded: Array = []
    for interval in merged:
        encoded.append("%d:%d"%[int(interval[0]),int(interval[1])])
    ranges[encounter] = encoded
    record[range_key] = ranges
    return 1

# Award only to the personally equipped main technique from a genuine owned
# matching-school cast receipt. Uses the existing mastery scale, not Tu Vi.
static func apply_cast_practice(disciple: DiscipleState, known: Dictionary, skill_id: String, event_id: String, xp_delta: float) -> bool:
    var key := str(disciple.active_technique_main)
    if not known.has(key):
        return false
    var info := definition(StringName(key))
    var skill := V63HumanSkillCombatSystem.skill_definition(skill_id)
    if info.is_empty() or skill.is_empty() or str(info.get("school","")) != str(skill.get("school","")):
        return false
    if str(info.get("branch","")) != "common" and str(info.get("branch","")) != str(disciple.v63_combat_branch_id):
        return false
    var record: Dictionary = known[key].duplicate(true)
    var xp := float(record.get("mastery_xp",0.0))
    if not is_finite(xp) or xp < 0.0:
        return false
    if record_cast_receipt(record,"r24_practice_receipts",str(disciple.id),event_id) != 1:
        return false
    record["mastery_xp"] = minf(1000000.0,xp+xp_delta)
    record["mastery_stage"] = mastery_stage_for_xp(float(record["mastery_xp"]))
    known[key] = record
    return true

static func r24_definitions() -> Dictionary:
    if not _r24_loaded:
        _r24_loaded = true
        var parsed = JSON.parse_string(FileAccess.get_file_as_string(R24_TECHNIQUE_PATH))
        if not parsed is Dictionary or not parsed.get("techniques",[]) is Array:
            return _r24_definitions
        var candidate: Dictionary = {}
        for raw in parsed["techniques"]:
            if not raw is Dictionary:
                return _r24_definitions
            var key := str(raw.get("id",""))
            if not _valid_content_id(key) or candidate.has(key) or not bool(raw.get("r24_skill_source",false)) or str(raw.get("source_skill_id","")).is_empty():
                return _r24_definitions
            candidate[key] = raw
        if candidate.size() != 252:
            return _r24_definitions
        for row in candidate.values():
            for predecessor in row.get("prerequisite_technique_ids",[]):
                if not candidate.has(str(predecessor)) or str(predecessor) == str(row["id"]):
                    return _r24_definitions
        _r24_definitions = candidate
    return _r24_definitions

# Meaningful casts are committed by V63PveMasteryReceipts. Count unique
# encounters, not repeated casts in one battle; no new EXP or reward source.
static func distinct_practice_count(record: Dictionary, disciple_id: String) -> int:
    var encounters: Dictionary = {}
    var delimiter := "/"+disciple_id+"/"
    for event_id in record.get("mastery_cast_receipts",{}):
        if not bool(record["mastery_cast_receipts"][event_id]):
            continue
        var key := str(event_id)
        var index := key.rfind(delimiter)
        if index <= 0:
            continue
        var suffix := key.substr(index+delimiter.length())
        if suffix.is_valid_int() and int(suffix) > 0:
            encounters[key.substr(0,index)] = true
    var compacted = record.get("mastery_cast_receipts_ranges",{})
    if compacted is Dictionary:
        for encounter_id in compacted:
            if not str(encounter_id).is_empty() and compacted[encounter_id] is Array and not compacted[encounter_id].is_empty():
                encounters[str(encounter_id)] = true
    return encounters.size()

static func r24_source_reason(disciple: DiscipleState, info: Dictionary) -> String:
    var skill_id := str(info.get("source_skill_id",""))
    var definition := V63HumanSkillCombatSystem.skill_definition(skill_id)
    var owned: Dictionary = disciple.v63_learned_skill_nodes.get(skill_id,{})
    if definition.is_empty() or owned.is_empty() or str(definition.get("school","")) != str(info.get("school","")):
        return "r24_source_skill_not_learned"
    if distinct_practice_count(owned,str(disciple.id)) < int(info.get("practice_receipts",0)):
        return "r24_distinct_practice_required"
    return ""

static func r24_study_reason(state: SimulationState, disciple: DiscipleState, info: Dictionary, overrides: Dictionary) -> String:
    if not EconomySystem.new().r24_funded_jobs_enabled(state) or not state.sect.v63_learning_opt_in or not V63FeatureGates.is_enabled("sect_school_training",overrides):
        return "r24_earned_learning_opt_in_required"
    var branch: Dictionary = V63HumanSkillCombatSystem.branch_definitions().get(str(disciple.v63_combat_branch_id),{})
    if str(branch.get("school","")) != str(info.get("school","")) or (str(info.get("branch","")) != "common" and str(info.get("branch","")) != str(disciple.v63_combat_branch_id)):
        return "r24_technique_school_or_branch_required"
    if not DiscipleRealmProgressV2.progression_ready(disciple) or R24EarnedGear.realm(disciple) < int(info.get("required_realm",1)):
        return "r24_technique_realm_required"
    var source_reason := r24_source_reason(disciple,info)
    if not source_reason.is_empty():
        return source_reason
    if str(info.get("generation","human")) != "human":
        var main := definition(disciple.active_technique_main)
        var mastery: Dictionary = disciple.known_techniques.get(str(disciple.active_technique_main),{})
        if str(main.get("school","")) != str(info.get("school","")) or int(mastery.get("mastery_stage",0)) < 3:
            return "r24_main_mastery_3_required"
        for predecessor in info.get("prerequisite_technique_ids",[]):
            if int(disciple.known_techniques.get(str(predecessor),{}).get("mastery_stage",0)) < 3:
                return "r24_predecessor_mastery_3_required"
        if str(info.get("generation","")) == "divine" and not V63FeatureGates.is_enabled("divine_skill_combat",overrides):
            return "divine_skill_combat_disabled"
    return ""

static func load_catalogue(path: String = CATALOGUE_PATH) -> Dictionary:
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return {"ok":false,"errors":["cannot_open_learning_catalogue"],"data":{}}
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if not (parsed is Dictionary):
        return {"ok":false,"errors":["learning_catalogue_not_object"],"data":{}}
    var data: Dictionary = parsed
    var errors := validate_catalogue(data)
    return {"ok":errors.is_empty(),"errors":errors,"data":data}

static func validate_catalogue(data: Dictionary) -> Array[String]:
    var errors: Array[String] = []
    if int(data.get("schema_version", -1)) != 1 or bool(data.get("enabled", true)):
        errors.append("bad_learning_schema_or_release_gate")
    if not (data.get("techniques", null) is Array) or not (data.get("mastery_thresholds_xp", null) is Array):
        errors.append("missing_learning_catalogue_arrays")
        return errors
    if str(data.get("balance_status", "")) != "candidate":
        errors.append("learning_economy_must_remain_candidate")
    var thresholds: Array = data.mastery_thresholds_xp
    if thresholds.size() != 5 or int(thresholds[0]) != 0:
        errors.append("learning_catalogue_requires_five_ordered_mastery_milestones")
    else:
        for index in range(1, thresholds.size()):
            if int(thresholds[index]) <= int(thresholds[index - 1]):
                errors.append("learning_mastery_thresholds_not_strictly_increasing")
                break
    var archive_codices: Dictionary = {}
    for raw_codex in V63SectArchiveSystem.codices():
        archive_codices[str(raw_codex.get("id", ""))] = raw_codex
    var rows: Array = data.techniques
    if rows.size() != 84:
        errors.append("wrong_v63_technique_count")
    var ids: Dictionary = {}
    for raw in rows:
        if not (raw is Dictionary):
            errors.append("learning_technique_not_object")
            continue
        var row: Dictionary = raw
        var technique_id := str(row.get("id", ""))
        var source_codex_id := str(row.get("source_codex_id", ""))
        if not _valid_content_id(technique_id) or not technique_id.begins_with("tmb.technique.") or ids.has(technique_id):
            errors.append("bad_or_duplicate_learning_technique_id:" + technique_id)
        ids[technique_id] = true
        if str(row.get("name", "")).is_empty() or not ["bow", "fist", "poison"].has(str(row.get("school", ""))):
            errors.append("bad_learning_technique_identity:" + technique_id)
        if not archive_codices.has(source_codex_id) or not bool(archive_codices.get(source_codex_id, {}).get("archivable", false)):
            errors.append("learning_source_is_not_an_archivable_codex:" + technique_id)
        if not (row.get("slot_types", null) is Array) or not row.get("slot_types", []).has("main") or not row.get("slot_types", []).has("aux"):
            errors.append("learning_technique_must_support_main_and_aux_slots:" + technique_id)
        if bool(row.get("combat_effects_enabled", true)) or str(row.get("balance_status", "")) != "candidate":
            errors.append("d3_technique_effect_or_balance_gate_invalid:" + technique_id)
        var cost = row.get("cost", {})
        if not (cost is Dictionary) or int(cost.get("contribution", -1)) < 0 or int(cost.get("spirit_stones", -1)) < 0:
            errors.append("bad_learning_candidate_cost:" + technique_id)
        if int(row.get("study_ticks", 0)) <= 0:
            errors.append("bad_learning_candidate_duration:" + technique_id)
        if not (row.get("prerequisite_technique_ids", null) is Array):
            errors.append("bad_learning_prerequisite_list:" + technique_id)
        if str(row.get("generation", "human")) == "immortal":
            var candidate_prerequisites = row.get("candidate_prerequisites", null)
            if not (candidate_prerequisites is Dictionary) or int(candidate_prerequisites.get("cultivation_realm", 0)) != 11 \
                or int(candidate_prerequisites.get("body_realm", 0)) != 11 or int(candidate_prerequisites.get("main_mastery_stage", -1)) != 3 \
                or int(candidate_prerequisites.get("human_active_skill_level", 0)) != 7 or int(candidate_prerequisites.get("human_ultimate_skill_level", 0)) != 4:
                errors.append("bad_immortal_learning_prerequisites:" + technique_id)
    for raw in rows:
        if not (raw is Dictionary):
            continue
        for prerequisite in raw.get("prerequisite_technique_ids", []):
            var prerequisite_id := str(prerequisite)
            if not ids.has(prerequisite_id) or prerequisite_id == str(raw.get("id", "")):
                errors.append("unknown_or_self_learning_prerequisite:" + str(raw.get("id", "")))
    return errors

static func techniques() -> Array[Dictionary]:
    var loaded := load_catalogue()
    var result: Array[Dictionary] = []
    if not bool(loaded.get("ok", false)):
        return result
    for raw in loaded.data.techniques:
        if str(raw.get("generation","")) != "human" or str(raw.get("lineage","")) != "base":
            continue
        result.append(raw.duplicate(true))
    return result

static func definition(technique_id: StringName) -> Dictionary:
    var extension: Dictionary = r24_definitions().get(str(technique_id),{})
    if not extension.is_empty():
        return extension.duplicate(true)
    var loaded := load_catalogue()
    if not bool(loaded.get("ok", false)):
        return {}
    for raw in loaded.data.techniques:
        if str(raw.get("id", "")) == str(technique_id):
            return raw.duplicate(true)
    return {}

static func mastery_thresholds() -> Array:
    var loaded := load_catalogue()
    return Array(loaded.data.get("mastery_thresholds_xp", [])).duplicate() if bool(loaded.get("ok", false)) else [0, 100, 400, 1000, 2500]

static func mastery_stage_for_xp(xp: float) -> int:
    var stage := 0
    var thresholds := mastery_thresholds()
    for index in range(thresholds.size()):
        if xp >= float(thresholds[index]):
            stage = index
    return stage

static func is_enabled(state: SimulationState, preview_overrides: Dictionary = {}) -> bool:
    return state != null and state.sect.v63_learning_opt_in \
        and V63FeatureGates.is_enabled("technique_learning", preview_overrides) \
        and V63SectArchiveSystem.is_enabled(state, preview_overrides)

static func has_active_job(disciple: DiscipleState) -> bool:
    return disciple != null and (disciple.active_job_id != &"" or not disciple.v63_study_job.is_empty())

func can_start_study(state: SimulationState, disciple: DiscipleState, technique_id: StringName,
        preview_overrides: Dictionary = {}) -> Dictionary:
    if not is_enabled(state, preview_overrides):
        return _failure("technique_learning_disabled")
    if disciple == null or not state.disciples.has(disciple.id):
        return _failure("unknown_disciple")
    var info := study_definition(technique_id)
    if info.is_empty():
        return _failure("unknown_v63_technique")
    var skill_study := bool(info.get("r24_skill_study",false))
    if skill_study:
        if not uses_r24_skill_study(state,str(technique_id)):
            return _failure("r24_skill_study_disabled")
        if disciple.v63_learned_skill_nodes.has(str(technique_id)):
            return _failure("already_known")
        var offer := V63HumanSkillCombatSystem.sect_training_offer(state,disciple,V63HumanSkillCombatSystem.skill_definition(str(technique_id)),preview_overrides)
        if not bool(offer.get("ok",false)):
            return offer
        var source_reason := direct_skill_source_reason(disciple,info)
        if not source_reason.is_empty():
            return _failure(source_reason)
    elif disciple.known_techniques.has(str(technique_id)):
        return _failure("already_known")
    if has_active_job(disciple):
        return _failure("another_active_job")
    var source_codex := str(info.get("source_codex_id", ""))
    var extension := bool(info.get("r24_skill_source",false))
    if skill_study:
        pass
    elif extension:
        var reason := r24_study_reason(state,disciple,info,preview_overrides)
        if not reason.is_empty():
            return _failure(reason)
    elif not V63SectArchiveSystem.transmission_available_for_disciple(state, disciple.id, source_codex, preview_overrides):
        return _failure("required_manual_not_archived")
    for prerequisite in info.get("prerequisite_technique_ids", []):
        if not disciple.known_techniques.has(str(prerequisite)):
            return _failure("technique_prerequisite_missing:" + str(prerequisite))
    if not skill_study and not extension and str(info.get("generation", "human")) == "immortal":
        var prerequisite_reason := _immortal_prerequisite_reason(disciple, info)
        if not prerequisite_reason.is_empty():
            return _failure(prerequisite_reason)
    if not skill_study and not extension and str(info.get("generation", "human")) == "divine":
        if not V63FeatureGates.is_enabled("divine_skill_combat", preview_overrides):
            return _failure("divine_skill_combat_disabled")
        var reason := _divine_prerequisite_reason(disciple, info)
        if not reason.is_empty():
            return _failure(reason)
    var buildings := BuildingSystem.new()
    if not disciple.active_pve_encounter_id.is_empty() or disciple.region_id != &"sect":
        return _failure("disciple_not_at_sect")
    if disciple.injury_level != 0 or disciple.hp <= 0.0:
        return _failure("disciple_not_eligible_by_life_state")
    if not [&"EVALUATE", &"IDLE", &"HOLD"].has(disciple.current_action):
        return _failure("disciple_has_conflicting_action")
    if R24EarnedGear.worker_busy(state,disciple.id) or Eco01OriginVein.owns_worker(disciple) or PveInjuryTreatmentV1.treatment_in_progress(state,disciple) or not buildings.active_resource_timer_for_worker(state,disciple.id).is_empty():
        return _failure("disciple_has_reserved_occupation")
    if not disciple.work_cycle_state.is_empty() \
        or buildings.disciple_has_active_spirit_plot(state, disciple.id) \
        or buildings.disciple_has_active_timed_recipe(state, disciple.id) \
        or disciple.work_group_id == &"body_training_crew" \
        or DiscipleBodyTrainingFacilityV2.has_reserved_slot(state, disciple):
        return _failure("disciple_has_reserved_occupation")
    var cost: Dictionary = info.get("cost", {})
    if disciple.contribution_points < int(cost.get("contribution", 0)):
        return _failure("insufficient_contribution")
    var spendable_stones := disciple.spirit_stones
    var economy := EconomySystem.new()
    if economy.live_business_enabled(state):
        spendable_stones -= economy.merchant_reserved_personal_cash(state,disciple)
    if spendable_stones < int(cost.get("spirit_stones", 0)):
        return _failure("insufficient_personal_spirit_stones")
    return {"ok":true,"definition":info,"source_codex_id":source_codex,"cost":cost.duplicate(true)}

static func lineage_study_complete(disciple: DiscipleState, branch: String, lineage: String) -> bool:
    if disciple == null or lineage not in ["a", "b"]:
        return false
    var row: Dictionary = V63ImmortalSkillCombatSystem.branch_definitions().get(branch, {})
    if row.is_empty():
        return false
    var technique_id := str(row.get("lineage_technique_ids", {}).get(lineage, ""))
    return not technique_id.is_empty() and disciple.known_techniques.has(technique_id)

static func divine_lineage_stage(disciple: DiscipleState, branch: String, lineage: String) -> int:
    var row: Dictionary = V63DivineSkillCombatSystem.branch_definitions().get(branch, {})
    var ids: Array = row.get("divine_technique_ids", {}).get(lineage, [])
    var stage := 0
    for id in ids:
        if not disciple.known_techniques.has(str(id)):
            break
        stage += 1
    return stage

static func _divine_prerequisite_reason(disciple: DiscipleState, info: Dictionary) -> String:
    var stage := clampi(int(info.get("divine_stage", 1)), 1, 3)
    var realm: int = [21, 25, 29][stage - 1]
    var profile: Dictionary = disciple.v2_realm_progress
    if not DiscipleRealmProgressV2.valid_profile(profile) or maxi(int(profile.get("cultivation", {}).get("realm", 0)), int(profile.get("body", {}).get("realm", 0))) < realm:
        return "divine_realm_gate_required"
    var main := definition(disciple.active_technique_main)
    var knowledge: Dictionary = disciple.known_techniques.get(str(disciple.active_technique_main), {})
    if str(main.get("school", "")) != str(info.get("school", "")) or int(knowledge.get("mastery_stage", 0)) < 3:
        return "divine_compatible_main_mastery_3_required"
    if stage == 1:
        if str(main.get("generation", "")) != "immortal":
            return "divine_immortal_main_required"
        var ultimate := "tmb.skill.%s.%s.ultimate.immortal.%s" % [str(info.school), str(info.branch), str(info.lineage)]
        if int(disciple.v63_learned_skill_nodes.get(ultimate, {}).get("level", 0)) < 2:
            return "divine_immortal_ultimate_2_required"
    return ""

static func _immortal_prerequisite_reason(disciple: DiscipleState, info: Dictionary) -> String:
    var profile: Dictionary = disciple.v2_realm_progress
    if not DiscipleRealmProgressV2.valid_profile(profile):
        return "immortal_realm_profile_required"
    var cultivation: Dictionary = profile.get("cultivation", {})
    var body: Dictionary = profile.get("body", {})
    if int(cultivation.get("realm", 0)) < 11 and int(body.get("realm", 0)) < 11:
        return "immortal_realm_or_body_11_required"
    var school := str(info.get("school", ""))
    var main_id := str(disciple.active_technique_main)
    if main_id.is_empty() or not disciple.known_techniques.has(main_id):
        return "immortal_compatible_main_technique_required"
    var main_info := definition(StringName(main_id))
    var main_knowledge: Dictionary = disciple.known_techniques.get(main_id, {})
    if main_info.is_empty() or str(main_info.get("school", "")) != school \
        or not main_info.get("slot_types", []).has("main") or int(main_knowledge.get("mastery_stage", 0)) < 3:
        return "immortal_main_technique_mastery_stage_3_required"
    var branch := str(info.get("branch", ""))
    var active_id := "tmb.skill.%s.%s.active_01.human" % [school, branch]
    var ultimate_id := "tmb.skill.%s.%s.ultimate.human" % [school, branch]
    if not disciple.v63_learned_skill_nodes.has(active_id) or int(disciple.v63_learned_skill_nodes[active_id].get("level", 0)) < 7:
        return "human_branch_active_level_7_required"
    if not disciple.v63_learned_skill_nodes.has(ultimate_id) or int(disciple.v63_learned_skill_nodes[ultimate_id].get("level", 0)) < 4:
        return "human_branch_ultimate_level_4_required"
    return ""

# A selected formation branch is existing profession intent. Explicit zero
# personal/group priority always opts out; legacy automation stays unchanged.
static func formation_auto_intent(state: SimulationState, disciple: DiscipleState) -> bool:
    if disciple == null or WorkforceSystem.new().command_kind(disciple) != &"":
        return false
    if disciple.work_preferences.has("formation"):
        return int(disciple.work_preferences["formation"]) > 0
    var group: Dictionary = state.sect.work_groups.get(str(disciple.work_group_id),{})
    var priorities: Dictionary = group.get("priorities",{})
    if priorities.has("formation"):
        return int(priorities["formation"]) > 0
    return str(disciple.v63_combat_branch_id) in ["tu_linh_tran","phong_toa_tran","sat_phat_tran"]

# Paid teaching service; all personal study prerequisites remain mandatory.
# Bounded training exception: an opted-in apprentice with the real basic
# equipped and an unmet authored opening practice gate. No synthetic receipt.
static func formation_opening_practice_needed(state: SimulationState, disciple: DiscipleState) -> bool:
    if disciple == null or not formation_auto_intent(state,disciple) or not DiscipleRealmProgressV2.progression_ready(disciple):
        return false
    var branch := str(disciple.v63_combat_branch_id)
    if branch not in ["tu_linh_tran","phong_toa_tran","sat_phat_tran"] or not disciple.v63_equipped_skill_ids.has("tmb.skill.formation.basic.human"):
        return false
    var key := "tmb.skill.formation."+branch+".active_01.human"
    var route: Dictionary = r24_skill_routes().get(key,{})
    if route.is_empty() or disciple.v63_learned_skill_nodes.has(key) or int(route.get("required_realm",0)) != 1 or int(disciple.v2_realm_progress.get("cultivation",{}).get("realm",0)) != 1 or int(disciple.v2_realm_progress.get("body",{}).get("realm",0)) != 1:
        return false
    return direct_skill_source_reason(disciple,route).begins_with("r24_skill_distinct_")

static func formation_mentor_for(state: SimulationState, learner: DiscipleState, skill_id: String, automatic: bool = false) -> StringName:
    if learner == null or not EconomySystem.new().r24_funded_jobs_enabled(state) or not V63LearningSystem.uses_r24_skill_study(state,skill_id) or not V63FormationSkillCombatSystem.is_formation_skill(skill_id):
        return &""
    var ids: Array = state.disciples.keys()
    ids.sort()
    var best: StringName = &""
    var best_mastery := -1.0
    for id in ids:
        var mentor: DiscipleState = state.disciples[id]
        if mentor == learner or not R24EarnedGear.worker_available_for_mentoring(state,mentor) or not mentor.v63_learned_skill_nodes.has(skill_id):
            continue
        if automatic:
            var willing := formation_auto_intent(state,mentor) if EconomySystem.new().live_business_enabled(state) else int(mentor.work_preferences.get("formation",0)) > 0
            if not willing or WorkforceSystem.new().command_kind(mentor) != &"":
                continue
        var definition := V63HumanSkillCombatSystem.skill_definition(skill_id)
        if str(definition.get("variant_type","")) == "rare_replacement" and not V63HumanSkillCombatSystem.rare_study_owned(state,mentor,skill_id):
            continue
        var mastery := float(mentor.v63_learned_skill_nodes[skill_id].get("mastery_xp",0.0))
        if mastery > best_mastery:
            best_mastery = mastery
            best = mentor.id
    return best

# Advanced study follows an already equipped, personally owned A/B choice.
static func auto_study_lineage(disciple: DiscipleState) -> String:
    var selected := str(disciple.v63_combat_branch_id)
    var choices: Dictionary = {}
    var main := definition(disciple.active_technique_main)
    if disciple.known_techniques.has(str(disciple.active_technique_main)) and str(main.get("branch","")) == selected and str(main.get("generation","")) in ["immortal","divine"] and str(main.get("lineage","")) in ["a","b"]:
        choices[str(main["lineage"])] = true
    for raw in disciple.v63_equipped_skill_ids:
        var key := str(raw)
        if not disciple.v63_learned_skill_nodes.has(key):
            continue
        var skill := V63HumanSkillCombatSystem.skill_definition(key)
        if str(skill.get("branch","")) == selected and str(skill.get("generation","")) in ["immortal","divine"] and str(skill.get("lineage","")) in ["a","b"]:
            choices[str(skill["lineage"])] = true
    if choices.is_empty():
        for raw in disciple.v63_learned_skill_nodes:
            var skill := V63HumanSkillCombatSystem.skill_definition(str(raw))
            if str(skill.get("branch","")) == selected and str(skill.get("generation","")) in ["immortal","divine"] and str(skill.get("variant_type","")) == "successor" and str(skill.get("lineage","")) in ["a","b"]:
                choices[str(skill["lineage"])] = true
        for raw in disciple.known_techniques:
            var info := definition(StringName(str(raw)))
            if str(info.get("branch","")) == selected and str(info.get("generation","")) in ["immortal","divine"] and str(info.get("lineage","")) in ["a","b"]:
                choices[str(info["lineage"])] = true
    return str(choices.keys()[0]) if choices.size() == 1 else ""

# A strict, authored successor replaces only its equipped direct parent.
# Rare choices, lateral swaps, cross-family and competing lineage stay manual.
static func auto_skill_successor(learner: DiscipleState, skill_id: String, lineage: String) -> bool:
    if learner == null or lineage not in ["a","b"] or not learner.v63_learned_skill_nodes.has(skill_id) or learner.v63_equipped_skill_ids.has(skill_id) or not r24_skill_routes().has(skill_id):
        return false
    var skill := V63HumanSkillCombatSystem.skill_definition(skill_id)
    if not V63HumanSkillCombatSystem.is_sect_training_skill(skill) or str(skill.get("variant_type","")) != "successor" or str(skill.get("branch","")) != str(learner.v63_combat_branch_id) or str(skill.get("lineage","")) != lineage:
        return false
    var parent_id := str(skill.get("parent_skill_id",""))
    if parent_id.is_empty() or not learner.v63_equipped_skill_ids.has(parent_id) or not learner.v63_learned_skill_nodes.has(parent_id):
        return false
    var parent := V63HumanSkillCombatSystem.skill_definition(parent_id)
    var generation := str(skill.get("generation",""))
    # The canonical equip command can replace multiple skills on a lineage
    # switch. Autonomy is strictly a one-for-one direct-parent replacement.
    var replacement_count := 0
    for raw_old_id in learner.v63_equipped_skill_ids:
        var old := V63HumanSkillCombatSystem.skill_definition(str(raw_old_id))
        if str(old.get("family_id","")) == str(skill.get("family_id","")) or (generation in ["immortal","divine"] and str(old.get("generation","")) in ["immortal","divine"] and str(old.get("branch","")) == str(skill.get("branch","")) and str(old.get("lineage","")) != lineage):
            if str(raw_old_id) != parent_id:
                return false
            replacement_count += 1
    return replacement_count == 1 and str(parent.get("family_id","")) == str(skill.get("family_id","")) and str(parent.get("slot","")) == str(skill.get("slot","")) and ((str(parent.get("generation","")) == "human" and generation == "immortal") or (str(parent.get("generation","")) == "immortal" and str(parent.get("lineage","")) == lineage and generation == "divine"))

static func auto_main_successor(learner: DiscipleState, candidate: String, lineage: String) -> bool:
    if learner == null or lineage not in ["a","b"] or not learner.known_techniques.has(candidate) or candidate == str(learner.active_technique_main):
        return false
    var old_id := str(learner.active_technique_main)
    if old_id.is_empty() or not learner.known_techniques.has(old_id) or int(learner.known_techniques[old_id].get("mastery_stage",0)) < 3:
        return false
    var info := definition(StringName(candidate))
    var previous := definition(StringName(old_id))
    if not bool(info.get("r24_skill_source",false)) or str(info.get("branch","")) != str(learner.v63_combat_branch_id) or str(previous.get("branch","")) != str(info.get("branch","")) or str(previous.get("school","")) != str(info.get("school","")) or str(info.get("lineage","")) != lineage or not info.get("slot_types",[]).has("main") or not info.get("prerequisite_technique_ids",[]).has(old_id):
        return false
    var old_generation := str(previous.get("generation",""))
    var new_generation := str(info.get("generation",""))
    if old_generation == "human":
        return new_generation == "immortal"
    return str(previous.get("lineage","")) == lineage and ((old_generation == "immortal" and new_generation == "divine") or (old_generation == "divine" and new_generation == "divine" and int(info.get("divine_stage",0)) == int(previous.get("divine_stage",0))+1))

# Production can authorize an existing paid Formation mentorship, but
# not general autonomous combat study or an invented qualified teacher.
# All ordinary knowledge, practice, school, realm, cost and occupation
# gates are still checked by can_start_study/start_study.
func _auto_paid_formation_study(state: SimulationState, overrides: Dictionary) -> Dictionary:
    var workforce := WorkforceSystem.new()
    var ids: Array = state.disciples.keys()
    ids.sort()
    var routes: Array = r24_skill_routes().keys()
    routes.sort()
    for id in ids:
        var learner: DiscipleState = state.disciples[id]
        if not R24EarnedGear.worker_available_for_mentoring(state,learner) or workforce.command_kind(learner) != &"":
            continue
        if not formation_auto_intent(state,learner):
            continue
        var branch := str(learner.v63_combat_branch_id)
        if branch not in ["tu_linh_tran","phong_toa_tran","sat_phat_tran"]:
            continue
        for raw in routes:
            var key := str(raw)
            if not key.begins_with("tmb.skill.formation."+branch+".") or learner.v63_learned_skill_nodes.has(key):
                continue
            if _auto_direct_source_blocked(learner,key):
                continue
            var mentor_id := formation_mentor_for(state,learner,key,true)
            if mentor_id == &"":
                continue
            var check := can_start_study(state,learner,StringName(key),overrides)
            if not bool(check.get("ok",false)) or int(check.get("cost",{}).get("spirit_stones",0)) < 2:
                continue
            var request := "auto-study:%d:%s"%[state.sect.v63_learning_event_count,str(learner.id).sha256_text().substr(0,16)]
            var result := start_study(state,learner,StringName(key),request,overrides,mentor_id,true)
            if bool(result.get("ok",false)):
                return result
    # A first willing apprentice may self-study the actual opening skill.
    # Keep realm, ten distinct combat receipts, fee and occupation checks.
    for id in ids:
        var learner: DiscipleState = state.disciples[id]
        if not formation_auto_intent(state,learner) or not R24EarnedGear.worker_available_for_mentoring(state,learner) or workforce.command_kind(learner) != &"":
            continue
        var branch := str(learner.v63_combat_branch_id)
        if branch not in ["tu_linh_tran","phong_toa_tran","sat_phat_tran"]:
            continue
        var key := "tmb.skill.formation."+branch+".active_01.human"
        if learner.v63_learned_skill_nodes.has(key) or _auto_direct_source_blocked(learner,key):
            continue
        var check := can_start_study(state,learner,StringName(key),overrides)
        if not bool(check.get("ok",false)):
            continue
        var request := "auto-study:%d:%s"%[state.sect.v63_learning_event_count,str(learner.id).sha256_text().substr(0,16)]
        var result := start_study(state,learner,StringName(key),request,overrides)
        if bool(result.get("ok",false)):
            return result
    return _failure("auto_formation_no_admitted_study")

# Start the actual authored common basic skill before asking for ten
# distinct practice receipts of that skill. No advanced skill, mastery,
# technique, contribution or practice is granted here. Respect the player's
# explicit branch, transmission, occupation and profession/role intent.
func _auto_foundation_skill(state: SimulationState, overrides: Dictionary) -> Dictionary:
    var ids: Array = state.disciples.keys()
    ids.sort()
    var organization := OrganizationSystem.new()
    var workforce := WorkforceSystem.new()
    var branches := V63HumanSkillCombatSystem.branch_definitions()
    for id in ids:
        var learner: DiscipleState = state.disciples[id]
        if not R24EarnedGear.worker_available_for_mentoring(state,learner) or workforce.command_kind(learner) != &"":
            continue
        var school := str(branches.get(str(learner.v63_combat_branch_id),{}).get("school",""))
        if school.is_empty():
            continue
        var hunter := organization.combat_role_for_disciple(state,learner.id) == OrganizationSystem.ROLE_HUNTER or (WorkforceSystem.pve_priority_share(state) > 0 and WorkforceSystem.pve_hunt_intent(state,learner))
        if not hunter and (school != "formation" or not formation_auto_intent(state,learner)):
            continue
        var basic_id := "tmb.skill.%s.basic.human"%school
        var definition := V63HumanSkillCombatSystem.skill_definition(basic_id)
        if definition.is_empty() or str(definition.get("slot","")) != "basic" or not V63HumanSkillCombatSystem.is_sect_training_skill(definition):
            continue
        var has_basic := false
        for equipped_id in learner.v63_equipped_skill_ids:
            if str(V63HumanSkillCombatSystem.skill_definition(str(equipped_id)).get("slot","")) == "basic":
                has_basic = true
                break
        if has_basic:
            continue
        if not learner.v63_learned_skill_nodes.has(basic_id):
            var learned := V63HumanSkillCombatSystem.learn_skill(state,learner,basic_id,overrides)
            if not bool(learned.get("ok",false)):
                continue
            if not learner.v63_learned_skill_nodes.has(basic_id):
                return learned
        var equipped := V63HumanSkillCombatSystem.equip_skill(state,learner,basic_id,overrides)
        if bool(equipped.get("ok",false)):
            return equipped
    return _failure("auto_foundation_no_eligible_skill")

# Existing policy authorizes only directly earned, same-family progression.
func auto_study(state: SimulationState, overrides: Dictionary = {}) -> Dictionary:
    if not is_enabled(state,overrides) or not EconomySystem.new().r24_funded_jobs_enabled(state) or not state.sect.workforce_enabled or state.sect.equipment_policy != EquipmentSystem.POLICY_COMBAT:
        return _failure("auto_study_policy")
    var production := state.sect.work_policy == WorkforceSystem.POLICY_PRODUCTION and EconomySystem.new().live_business_enabled(state)
    if production:
        var foundation := _auto_foundation_skill(state,overrides)
        if bool(foundation.get("ok",false)):
            return foundation
        var teaching := _auto_paid_formation_study(state,overrides)
        if bool(teaching.get("ok",false)):
            return teaching
    if not production and state.sect.work_policy != WorkforceSystem.POLICY_CULTIVATION:
        return _failure("auto_study_policy")
    var workforce := WorkforceSystem.new()
    var organization := OrganizationSystem.new()
    var branches := V63HumanSkillCombatSystem.branch_definitions()
    var ids: Array = state.disciples.keys()
    ids.sort()
    for id in ids:
        var learner: DiscipleState = state.disciples[id]
        if not R24EarnedGear.worker_available_for_mentoring(state,learner) or workforce.command_kind(learner) != &"":
            continue
        # Explicitly assigned hunters can maintain their owned Build during
        # production policy. Occupied workers, direct orders, all study fees,
        # source/prerequisite gates and the original policy remain unchanged.
        if production and organization.combat_role_for_disciple(state,learner.id) != OrganizationSystem.ROLE_HUNTER and not (WorkforceSystem.pve_priority_share(state) > 0 and WorkforceSystem.pve_hunt_intent(state,learner)):
            continue
        var branch_id := str(learner.v63_combat_branch_id)
        var school := str(branches.get(branch_id,{}).get("school",""))
        if school.is_empty():
            continue
        var common := "tmb.technique.%s.common.human.base.0"%school
        var personal := "tmb.technique.%s.%s.human.base.0"%[school,branch_id]
        if learner.active_technique_main == &"" and learner.known_techniques.has(personal):
            var equipped := equip_slot(state,learner,"main",StringName(personal),overrides)
            if bool(equipped.get("ok",false)):
                return equipped
        var candidates: Array = [common,personal]
        var lineage := auto_study_lineage(learner)
        if not lineage.is_empty():
            var known: Array = learner.known_techniques.keys()
            known.sort()
            for raw_known in known:
                if auto_main_successor(learner,str(raw_known),lineage):
                    var promoted := equip_slot(state,learner,"main",StringName(str(raw_known)),overrides)
                    if bool(promoted.get("ok",false)):
                        return promoted
            var advanced: Array = r24_definitions().keys()
            advanced.sort()
            for raw_technique in advanced:
                var info: Dictionary = r24_definitions()[raw_technique]
                if str(info.get("school","")) == school and str(info.get("branch","")) == branch_id and str(info.get("generation","")) in ["immortal","divine"] and str(info.get("lineage","")) == lineage and not learner.known_techniques.has(str(raw_technique)):
                    candidates.append(str(raw_technique))
        var route_ids: Array = r24_skill_routes().keys()
        route_ids.sort()
        for raw in route_ids:
            var key := str(raw)
            if not key.begins_with("tmb.skill."+school+"."+branch_id+"."):
                continue
            var definition := V63HumanSkillCombatSystem.skill_definition(key)
            if str(definition.get("slot","")) not in ["active","ultimate","passive"]:
                continue
            var generation := str(definition.get("generation",""))
            if generation != "human":
                if not lineage.is_empty() and generation in ["immortal","divine"] and str(definition.get("lineage","")) == lineage and V63HumanSkillCombatSystem.is_sect_training_skill(definition) and str(definition.get("variant_type","")) == "successor":
                    if auto_skill_successor(learner,key,lineage):
                        var promoted := V63HumanSkillCombatSystem.equip_skill(state,learner,key,overrides)
                        if bool(promoted.get("ok",false)):
                            return promoted
                    elif not learner.v63_learned_skill_nodes.has(key):
                        candidates.append(key)
                continue
            var slot := str(definition["slot"])
            var limit := 4 if slot == "active" else (5 if slot == "passive" else 1)
            var count := 0
            var family_present := false
            for equipped_id in learner.v63_equipped_skill_ids:
                var current := V63HumanSkillCombatSystem.skill_definition(str(equipped_id))
                if str(current.get("slot","")) == slot:
                    count += 1
                if str(current.get("family_id","")) == str(definition.get("family_id","")):
                    family_present = true
            if count >= limit or family_present or learner.v63_equipped_skill_ids.size() >= V63HumanSkillCombatSystem.MAX_SKILLS_PER_DISCIPLE:
                continue
            if learner.v63_learned_skill_nodes.has(key):
                var equipped := V63HumanSkillCombatSystem.equip_skill(state,learner,key,overrides)
                if bool(equipped.get("ok",false)):
                    return equipped
            else:
                candidates.append(key)
        for raw in candidates:
            var key := str(raw)
            if _auto_direct_source_blocked(learner,key):
                continue
            var check := can_start_study(state,learner,StringName(key),overrides)
            if not bool(check.get("ok",false)):
                continue
            var mentor_id := formation_mentor_for(state,learner,key,true) if int(check["cost"].get("spirit_stones",0)) >= 2 else &""
            var request := "auto-study:%d:%s"%[state.sect.v63_learning_event_count,str(learner.id).sha256_text().substr(0,16)]
            var result := start_study(state,learner,StringName(key),request,overrides,mentor_id,true)
            if bool(result.get("ok",false)):
                return result
    return _failure("auto_study_no_eligible_candidate")

func start_study(state: SimulationState, disciple: DiscipleState, technique_id: StringName,
        request_id: String, preview_overrides: Dictionary = {}, formation_mentor_id: StringName = &"", automatic_mentor: bool = false) -> Dictionary:
    if not is_enabled(state, preview_overrides):
        return _failure("technique_learning_disabled")
    if not _valid_operation_id(request_id):
        return _failure("invalid_request_id")
    var prior := _prior_operation(state, request_id, "study_started", str(disciple.id) if disciple != null else "", str(technique_id))
    if not prior.is_empty():
        return prior
    var check := can_start_study(state, disciple, technique_id, preview_overrides)
    if not bool(check.get("ok", false)):
        return check
    if state.sect.v63_learning_job_index >= 2147483647:
        return _failure("learning_job_index_overflow")
    var cost: Dictionary = check.cost
    var contribution_cost := int(cost.get("contribution", 0))
    var stone_cost := int(cost.get("spirit_stones", 0))
    var duration := int(check.definition.get("study_ticks", 0))
    if contribution_cost < 0 or stone_cost < 0 or duration <= 0:
        return _failure("invalid_learning_definition")
    var formation_mentor: DiscipleState = null
    var formation_wage := 0
    var formation_xp := 0.0
    var formation_labor: Dictionary = {}
    if formation_mentor_id != &"":
        if formation_mentor_for(state,disciple,str(technique_id),automatic_mentor) != formation_mentor_id or stone_cost < 2:
            return _failure("formation_mentor_unavailable")
        formation_mentor = state.disciples[formation_mentor_id]
        formation_wage = int(stone_cost/2)
        var effects := R24EarnedGear.equipped_context_effects(state,formation_mentor) if state.sect.equipment_enabled else []
        var formation_level := WorkforceSystem.new().profession_level_for_state(state,formation_mentor,WorkforceSystem.PROF_FORMATION)
        var speed := ProfessionModifierSystem.new().total_work_speed_factor(state,formation_mentor,formation_level)*R24EarnedGear.profession_effect_factor(effects,"formation","profession_work_speed",true)
        var standard_xp := WorkforceSystem.r24_workload_base_xp(float(duration)*60.0)
        duration = maxi(1,ceili(float(duration)/speed))
        # Future teaching income is the already reserved learner fee split.
        # Old in-flight labor snapshots remain valid at settlement.
        formation_xp = WorkforceSystem.new().expected_profession_xp_gain(state,formation_mentor,WorkforceSystem.PROF_FORMATION,standard_xp)*R24EarnedGear.profession_effect_factor(effects,"formation","profession_xp")
    var next_job_index := state.sect.v63_learning_job_index + 1
    var job_id := "study:%s:%06d" % [str(disciple.id), next_job_index]
    if not _valid_operation_id(job_id) or not _valid_operation_id("study:complete:" + job_id):
        return _failure("learning_job_id_too_long_or_invalid")
    state.sect.v63_learning_job_index = next_job_index
    var finish_tick := state.tick + duration
    var job := {
        "job_id":job_id,
        "technique_id":str(technique_id),
        "source_codex_id":str(check.source_codex_id),
        "start_request_id":request_id,
        "resume_action":str(disciple.current_action),
        "started_tick":state.tick,
        "finish_tick":finish_tick,
        "duration_ticks":duration,
        "progress_ticks":0,
        "last_processed_tick":state.tick,
        "reserved_cost":{"contribution":contribution_cost,"spirit_stones":stone_cost},
        "cost_committed":false,
        "r24_internal_study_fee":EconomySystem.new().r24_funded_jobs_enabled(state),
        "r24_source_skill_id":str(check.definition.get("source_skill_id","")),
        "r24_skill_study":bool(check.definition.get("r24_skill_study",false)),
        "formation_mentor_id":str(formation_mentor_id),"formation_wage":formation_wage,"formation_xp":formation_xp,
        "formation_labor":formation_labor
    }
    # Both personal balances are reserved atomically with the durable job receipt.
    disciple.contribution_points -= contribution_cost
    disciple.spirit_stones -= stone_cost
    disciple.active_job_id = StringName(job_id)
    disciple.v63_study_job = job
    disciple.current_action = &"STUDY"
    if formation_mentor != null:
        formation_mentor.current_action = &"HOLD"
    state.sect.v63_learning_active_jobs[str(disciple.id)] = job_id
    var receipt := {"request_id":request_id,"operation":"study_started","disciple_id":str(disciple.id),
        "technique_id":str(technique_id),"job_id":job_id,"tick":state.tick,
        "reserved_cost":{"contribution":contribution_cost,"spirit_stones":stone_cost}}
    state.sect.v63_learning_operation_receipts[request_id] = receipt
    state.sect.v63_learning_event_count += 1
    return {"ok":true,"reason":"study_started","job":job.duplicate(true),"receipt":receipt.duplicate(true)}

func cancel_study(state: SimulationState, disciple: DiscipleState, request_id: String,
        expected_job_id: String = "", preview_overrides: Dictionary = {}) -> Dictionary:
    if not is_enabled(state, preview_overrides):
        return _failure("technique_learning_disabled")
    if disciple == null or not state.disciples.has(disciple.id):
        return _failure("unknown_disciple")
    if not _valid_operation_id(request_id):
        return _failure("invalid_request_id")
    var current_job_id := str(disciple.v63_study_job.get("job_id", ""))
    var target_job_id := expected_job_id if not expected_job_id.is_empty() else current_job_id
    if target_job_id.is_empty() and state.sect.v63_learning_operation_receipts.has(request_id):
        var old_receipt = state.sect.v63_learning_operation_receipts[request_id]
        if old_receipt is Dictionary:
            target_job_id = str(old_receipt.get("job_id", ""))
    var prior := _prior_operation(state, request_id, "study_cancelled", str(disciple.id), "", target_job_id)
    if not prior.is_empty():
        return prior
    if current_job_id.is_empty() or current_job_id != target_job_id:
        return _failure("no_matching_active_study_job")
    var job: Dictionary = disciple.v63_study_job.duplicate(true)
    if bool(job.get("cost_committed", false)):
        return _failure("study_cost_already_committed")
    var reserved: Dictionary = job.get("reserved_cost", {})
    var contribution_refund := int(reserved.get("contribution", 0))
    var stone_refund := int(reserved.get("spirit_stones", 0))
    if contribution_refund < 0 or stone_refund < 0:
        return _failure("invalid_reserved_cost")
    disciple.contribution_points += contribution_refund
    disciple.spirit_stones += stone_refund
    if disciple.active_job_id == StringName(current_job_id):
        disciple.active_job_id = &""
    if disciple.current_action == &"STUDY":
        disciple.current_action = StringName(job.get("resume_action", "EVALUATE"))
    var mentor_id := StringName(job.get("formation_mentor_id",""))
    if mentor_id != &"" and state.disciples.has(mentor_id):
        state.disciples[mentor_id].current_action = &"EVALUATE"
    disciple.v63_study_job.clear()
    state.sect.v63_learning_active_jobs.erase(str(disciple.id))
    var receipt := {"request_id":request_id,"operation":"study_cancelled","disciple_id":str(disciple.id),
        "technique_id":str(job.get("technique_id", "")),"job_id":current_job_id,"tick":state.tick,
        "lost_progress_ticks":int(job.get("progress_ticks", 0)),
        "refunded_cost":{"contribution":contribution_refund,"spirit_stones":stone_refund}}
    state.sect.v63_learning_operation_receipts[request_id] = receipt
    state.sect.v63_learning_event_count += 1
    return {"ok":true,"reason":"study_cancelled","receipt":receipt.duplicate(true)}

func process_tick(state: SimulationState, preview_overrides: Dictionary = {}) -> int:
    if state == null or state.sect.v63_learning_active_jobs.is_empty():
        return 0
    var learning_enabled := is_enabled(state, preview_overrides)
    var completed := 0
    var disciple_ids: Array = state.sect.v63_learning_active_jobs.keys()
    disciple_ids.sort()
    for raw_id in disciple_ids:
        var disciple_id := StringName(raw_id)
        if not state.disciples.has(disciple_id):
            continue
        var disciple: DiscipleState = state.disciples[disciple_id]
        if disciple.v63_study_job.is_empty():
            continue
        var job: Dictionary = disciple.v63_study_job.duplicate(true)
        if str(state.sect.v63_learning_active_jobs[str(disciple_id)]) != str(job.get("job_id", "")):
            continue
        var duration := int(job.get("duration_ticks", 0))
        if duration <= 0:
            continue
        var previous_tick := int(job.get("last_processed_tick", job.get("started_tick", state.tick)))
        if state.tick <= previous_tick:
            continue
        var elapsed := clampi(int(job.get("progress_ticks", 0)), 0, duration)
        var mentor_id := StringName(job.get("formation_mentor_id",""))
        var mentor: DiscipleState = state.disciples.get(mentor_id) if mentor_id != &"" else null
        var mentor_ready := mentor_id == &"" or (mentor != null and mentor.hp > 0.0 and mentor.injury_level == 0 and mentor.region_id == &"sect" and mentor.active_pve_encounter_id.is_empty())
        if learning_enabled and mentor_ready and (str(job.get("r24_source_skill_id","")).is_empty() or (disciple.hp > 0.0 and disciple.injury_level == 0 and disciple.region_id == &"sect" and disciple.active_pve_encounter_id.is_empty())):
            elapsed = mini(elapsed + state.tick - previous_tick, duration)
        job["progress_ticks"] = elapsed
        job["last_processed_tick"] = state.tick
        job["finish_tick"] = state.tick + maxi(duration - elapsed, 0)
        disciple.v63_study_job = job
        if learning_enabled and mentor_ready and duration > 0 and elapsed >= duration:
            var result := _complete_study(state, disciple, job)
            if bool(result.get("ok", false)):
                completed += 1
    return completed

func equip_slot(state: SimulationState, disciple: DiscipleState, slot: String, technique_id: StringName,
        preview_overrides: Dictionary = {}) -> Dictionary:
    if not is_enabled(state, preview_overrides):
        return _failure("technique_learning_disabled")
    if disciple == null or not state.disciples.has(disciple.id) or not disciple.active_pve_encounter_id.is_empty():
        return _failure("disciple_unavailable")
    if not VALID_SLOTS.has(slot):
        return _failure("invalid_technique_slot")
    var normalized_id := str(technique_id)
    if not normalized_id.is_empty():
        var info := definition(technique_id)
        if info.is_empty() or not disciple.known_techniques.has(normalized_id):
            return _failure("technique_not_known")
        var slot_kind := "main" if slot == "main" else "aux"
        if not info.get("slot_types", []).has(slot_kind):
            return _failure("technique_not_allowed_in_slot")
        if _is_equipped_in_other_slot(disciple, normalized_id, slot):
            return _failure("technique_already_equipped")
    match slot:
        "main": disciple.active_technique_main = technique_id
        "aux_1": disciple.active_technique_aux[0] = normalized_id
        "aux_2": disciple.active_technique_aux[1] = normalized_id
    return {"ok":true,"reason":"loadout_updated","slot":slot,"technique_id":normalized_id}

func record_mastery_event(state: SimulationState, disciple: DiscipleState, technique_id: StringName,
        event_id: String, xp_delta: float, preview_overrides: Dictionary = {}) -> Dictionary:
    if not is_enabled(state, preview_overrides):
        return _failure("technique_learning_disabled")
    if disciple == null or not state.disciples.has(disciple.id):
        return _failure("unknown_disciple")
    if not _valid_operation_id(event_id) or not _valid_operation_id("mastery:" + event_id) \
        or not is_finite(xp_delta) or xp_delta <= 0.0 or xp_delta > MAX_MASTERY_DELTA:
        return _failure("invalid_mastery_event")
    var request_id := "mastery:%s" % event_id
    var prior := _prior_operation(state, request_id, "mastery_recorded", str(disciple.id), str(technique_id), "", xp_delta)
    if not prior.is_empty():
        return prior
    var key := str(technique_id)
    if definition(technique_id).is_empty() or not disciple.known_techniques.has(key):
        return _failure("technique_not_known")
    var record: Dictionary = disciple.known_techniques[key].duplicate(true)
    var old_xp := float(record.get("mastery_xp", 0.0))
    if not is_finite(old_xp) or old_xp < 0.0 or old_xp > 1.0e12 - xp_delta:
        return _failure("mastery_xp_overflow")
    var new_xp := old_xp + xp_delta
    var new_stage := mastery_stage_for_xp(new_xp)
    record["mastery_xp"] = new_xp
    record["mastery_stage"] = new_stage
    disciple.known_techniques[key] = record
    var receipt := {"request_id":request_id,"operation":"mastery_recorded","disciple_id":str(disciple.id),
        "technique_id":key,"xp_delta":xp_delta,"mastery_xp":new_xp,"mastery_stage":new_stage,"tick":state.tick}
    state.sect.v63_learning_operation_receipts[request_id] = receipt
    state.sect.v63_learning_event_count += 1
    return {"ok":true,"reason":"mastery_recorded","receipt":receipt.duplicate(true)}

static func study_progress(state: SimulationState, disciple: DiscipleState) -> Dictionary:
    if state == null or disciple == null or disciple.v63_study_job.is_empty():
        return {"active":false,"progress":0.0,"remaining_ticks":0,"job":{}}
    var job: Dictionary = disciple.v63_study_job
    var duration := maxi(int(job.get("duration_ticks", 0)), 1)
    var elapsed := clampi(int(job.get("progress_ticks", 0)), 0, duration)
    return {"active":true,"progress":float(elapsed) / float(duration),
        "remaining_ticks":maxi(duration - elapsed, 0),
        "job":job.duplicate(true)}

static func validate_state(state: SimulationState) -> Array[String]:
    var errors: Array[String] = []
    if state == null:
        errors.append("V6.3 learning state is missing.")
        return errors
    var loaded := load_catalogue()
    if not bool(loaded.get("ok", false)):
        errors.append("V6.3 learning catalogue is invalid.")
        return errors
    if state.sect.v63_learning_job_index < 0 or state.sect.v63_learning_event_count < 0:
        errors.append("V6.3 learning counter is negative.")
    var definitions: Dictionary = {}
    for raw in loaded.data.techniques:
        definitions[str(raw.get("id", ""))] = raw
    definitions.merge(r24_definitions())
    definitions.merge(r24_skill_routes())
    var mapped_jobs: Dictionary = {}
    var seen_job_ids: Dictionary = {}
    for raw_id in state.sect.v63_learning_active_jobs.keys():
        var disciple_id := str(raw_id)
        var job_id := str(state.sect.v63_learning_active_jobs[raw_id])
        if not state.disciples.has(StringName(disciple_id)):
            errors.append("Learning job index references a missing disciple %s." % disciple_id)
            continue
        var owner: DiscipleState = state.disciples[StringName(disciple_id)]
        if owner.v63_study_job.is_empty() or str(owner.v63_study_job.get("job_id", "")) != job_id:
            errors.append("Learning job index does not match disciple state %s." % disciple_id)
        mapped_jobs[disciple_id] = job_id
    for raw_d in state.disciples.keys():
        var disciple: DiscipleState = state.disciples[raw_d]
        var seen_slots: Dictionary = {}
        var main_id := str(disciple.active_technique_main)
        if not main_id.is_empty():
            if not disciple.known_techniques.has(main_id):
                errors.append("Unknown main technique is equipped for %s." % disciple.id)
            seen_slots[main_id] = true
        if disciple.active_technique_aux.size() != 2:
            errors.append("Auxiliary technique slots must remain exactly two for %s." % disciple.id)
        for raw_aux in disciple.active_technique_aux:
            var aux_id := str(raw_aux)
            if aux_id.is_empty():
                continue
            if not disciple.known_techniques.has(aux_id):
                errors.append("Unknown auxiliary technique is equipped for %s." % disciple.id)
            if seen_slots.has(aux_id):
                errors.append("A technique is equipped more than once for %s." % disciple.id)
            seen_slots[aux_id] = true
        for raw_technique_id in disciple.known_techniques.keys():
            var technique_id := str(raw_technique_id)
            var row = disciple.known_techniques[raw_technique_id]
            if not definitions.has(technique_id) or not (row is Dictionary):
                errors.append("Unknown or malformed known technique %s for %s." % [technique_id, disciple.id])
                continue
            var xp := float(row.get("mastery_xp", -1.0))
            var stage := int(row.get("mastery_stage", -1))
            if not is_finite(xp) or xp < 0.0 or stage != mastery_stage_for_xp(xp):
                errors.append("Invalid personal mastery for %s on %s." % [disciple.id, technique_id])
            var source_codex_id := str(row.get("source_codex_id", ""))
            if bool(definitions[technique_id].get("r24_skill_source",false)):
                if not source_codex_id.is_empty() or str(row.get("r24_source_skill_id","")) != str(definitions[technique_id]["source_skill_id"]) or not disciple.v63_learned_skill_nodes.has(str(row.get("r24_source_skill_id",""))):
                    errors.append("Known R24 technique lost personal source for %s." % technique_id)
            elif source_codex_id != str(definitions[technique_id].get("source_codex_id", "")) \
                or not bool(state.sect.v63_archived_codices.get(source_codex_id, false)):
                errors.append("Known technique lost its archived manual source for %s." % technique_id)
        if not disciple.v63_study_job.is_empty():
            var job: Dictionary = disciple.v63_study_job
            var job_id := str(job.get("job_id", ""))
            var technique_id := str(job.get("technique_id", ""))
            var start_request_id := str(job.get("start_request_id", ""))
            if not definitions.has(technique_id) or not _valid_operation_id(job_id) or not _valid_operation_id(start_request_id):
                errors.append("Malformed active study job for %s." % disciple.id)
            else:
                if disciple.current_action != &"STUDY" or not [&"EVALUATE", &"IDLE", &"HOLD"].has(StringName(job.get("resume_action", ""))):
                    errors.append("Study does not own the disciple action for %s." % disciple.id)
                if seen_job_ids.has(job_id):
                    errors.append("Duplicate active study job id %s." % job_id)
                seen_job_ids[job_id] = true
                var started := int(job.get("started_tick", -1))
                var finish := int(job.get("finish_tick", -1))
                var duration := int(job.get("duration_ticks", 0))
                var progress := int(job.get("progress_ticks", -1))
                var reserved = job.get("reserved_cost", {})
                var last_processed := int(job.get("last_processed_tick", started))
                if started < 0 or finish < started or duration <= 0 or progress < 0 or progress >= duration or last_processed < started or last_processed > state.tick \
                    or not (reserved is Dictionary) or int(reserved.get("contribution", -1)) < 0 or int(reserved.get("spirit_stones", -1)) < 0 \
                    or bool(job.get("cost_committed", true)):
                    errors.append("Invalid active study job timing/cost for %s." % disciple.id)
                if str(job.get("source_codex_id", "")) != str(definitions[technique_id].get("source_codex_id", "")):
                    errors.append("Active study job source mismatch for %s." % disciple.id)
                if (bool(definitions[technique_id].get("r24_skill_source",false)) or bool(definitions[technique_id].get("r24_skill_study",false))) and (str(job.get("r24_source_skill_id","")) != str(definitions[technique_id]["source_skill_id"]) or not disciple.v63_learned_skill_nodes.has(str(job.get("r24_source_skill_id","")))):
                    errors.append("Active R24 study lost personal source for %s." % disciple.id)
                var start_receipt = state.sect.v63_learning_operation_receipts.get(start_request_id, {})
                if not (start_receipt is Dictionary) or str(start_receipt.get("operation", "")) != "study_started" \
                    or str(start_receipt.get("job_id", "")) != job_id:
                    errors.append("Active study job has no start receipt for %s." % disciple.id)
                if str(state.sect.v63_learning_active_jobs.get(str(disciple.id), "")) != job_id:
                    errors.append("Active study job is missing from the One Active Job index for %s." % disciple.id)
                if str(disciple.active_job_id) != job_id:
                    errors.append("Disciple active job id does not match study for %s." % disciple.id)
                if not disciple.active_pve_encounter_id.is_empty() or not disciple.work_cycle_state.is_empty():
                    errors.append("Study overlaps a PvE or active work cycle for %s." % disciple.id)
                var buildings := BuildingSystem.new()
                if buildings.disciple_has_active_spirit_plot(state, disciple.id) or buildings.disciple_has_active_timed_recipe(state, disciple.id) or DiscipleBodyTrainingFacilityV2.has_reserved_slot(state, disciple):
                    errors.append("Study overlaps another reserved occupation for %s." % disciple.id)
                mapped_jobs[str(disciple.id)] = job_id
        elif disciple.active_job_id != &"":
            var economy := EconomySystem.new()
            var dispatch := economy.r7_active_dispatch(state)
            var expedition := economy.r10_active_expedition(state)
            var origin := Eco01OriginVein.new().snapshot(state)
            var owns_dispatch := str(dispatch.get("job_id","")) == str(disciple.active_job_id) and str(dispatch.get("worker_id","")) == str(disciple.id)
            var owns_expedition := str(expedition.get("job_id","")) == str(disciple.active_job_id) and economy.r10_owns_worker(state,disciple.id)
            var owns_origin := bool(origin.get("busy",false)) and str(origin.get("job_id","")) == str(disciple.active_job_id) and str(origin.get("worker_id","")) == str(disciple.id)
            if not (owns_dispatch or owns_expedition or owns_origin):
                errors.append("Disciple active job id has no D3 study or canonical economy record for %s." % disciple.id)
        elif disciple.current_action == &"STUDY":
            errors.append("Study action has no active D3 job for %s." % disciple.id)
        if state.sect.v63_learning_active_jobs.has(str(disciple.id)) and disciple.v63_study_job.is_empty():
            errors.append("One Active Job index has stale study entry for %s." % disciple.id)
    var valid_operations := ["study_started", "study_cancelled", "study_completed", "mastery_recorded"]
    for raw_request_id in state.sect.v63_learning_operation_receipts.keys():
        var request_id := str(raw_request_id)
        var receipt = state.sect.v63_learning_operation_receipts[raw_request_id]
        if not _valid_operation_id(request_id) or not (receipt is Dictionary) or str(receipt.get("operation", "")) not in valid_operations:
            errors.append("Invalid learning operation receipt %s." % request_id)
            continue
        if str(receipt.get("request_id", "")) != request_id:
            errors.append("Learning receipt key mismatch %s." % request_id)
        if not state.disciples.has(StringName(str(receipt.get("disciple_id", "")))):
            errors.append("Learning receipt references a missing disciple %s." % request_id)
        var technique_id := str(receipt.get("technique_id", ""))
        if not definitions.has(technique_id):
            errors.append("Learning receipt references an unknown technique %s." % request_id)
        if str(receipt.get("operation", "")) == "study_completed":
            var owner: DiscipleState = state.disciples.get(StringName(str(receipt.get("disciple_id", ""))))
            if owner == null or (not owner.v63_learned_skill_nodes.has(technique_id) if bool(definitions.get(technique_id,{}).get("r24_skill_study",false)) else not owner.known_techniques.has(technique_id)):
                errors.append("Completed study receipt did not grant personal knowledge %s." % request_id)
    if state.sect.v63_learning_active_jobs.size() != mapped_jobs.size():
        errors.append("Learning active-job index size does not match disciple jobs.")
    return errors

func _complete_study(state: SimulationState, disciple: DiscipleState, job: Dictionary) -> Dictionary:
    var job_id := str(job.get("job_id", ""))
    var technique_id := str(job.get("technique_id", ""))
    var request_id := "study:complete:" + job_id
    var prior := _prior_operation(state, request_id, "study_completed", str(disciple.id), technique_id, job_id)
    if not prior.is_empty():
        return prior
    var info := study_definition(StringName(technique_id))
    var skill_study := bool(info.get("r24_skill_study",false))
    if info.is_empty() or (disciple.v63_learned_skill_nodes.has(technique_id) if skill_study else disciple.known_techniques.has(technique_id)):
        return _failure("study_completion_conflict")
    var source_codex_id := str(job.get("source_codex_id", ""))
    if skill_study:
        if not bool(job.get("r24_skill_study",false)) or str(job.get("r24_source_skill_id","")) != str(info["source_skill_id"]) or not direct_skill_source_reason(disciple,info).is_empty():
            return _failure("r24_skill_practice_source_missing")
    elif bool(info.get("r24_skill_source",false)):
        if str(job.get("r24_source_skill_id","")) != str(info["source_skill_id"]) or not r24_source_reason(disciple,info).is_empty():
            return _failure("r24_personal_source_missing")
    elif not bool(state.sect.v63_archived_codices.get(source_codex_id, false)):
        return _failure("required_manual_transmission_missing")
    var cost: Dictionary = job.get("reserved_cost", {})
    if int(job.get("progress_ticks", 0)) < int(job.get("duration_ticks", 0)) or bool(job.get("cost_committed", true)):
        return _failure("study_not_ready_or_cost_committed")
    var internal_fee := int(cost.get("spirit_stones",0)) if bool(job.get("r24_internal_study_fee",false)) else 0
    var mentor_id := StringName(job.get("formation_mentor_id",""))
    var mentor: DiscipleState = state.disciples.get(mentor_id) if mentor_id != &"" else null
    var mentor_wage := int(job.get("formation_wage",0))
    var mentor_xp := float(job.get("formation_xp",0.0))
    var formation_labor: Dictionary = job.get("formation_labor",{})
    var wage_valid := mentor_wage == 0 if not formation_labor.is_empty() else mentor_wage > 0 and mentor_wage == int(internal_fee/2)
    if mentor_id != &"" and (mentor == null or mentor == disciple or not V63FormationSkillCombatSystem.is_formation_skill(technique_id) or not mentor.v63_learned_skill_nodes.has(technique_id) or not wage_valid or mentor.spirit_stones > EconomySystem.V2_MAX_STONES-mentor_wage or not is_finite(mentor_xp) or mentor_xp < 0.0):
        return _failure("formation_mentor_settlement_invalid")
    if mentor_id == &"" and (mentor_wage != 0 or mentor_xp != 0.0 or not formation_labor.is_empty()):
        return _failure("formation_mentor_missing")
    if internal_fee < 0 or state.sect.spirit_stones > EconomySystem.V2_MAX_STONES-(internal_fee-mentor_wage):
        return _failure("study_fee_settlement_overflow")
    if not bool(EconomySystem.new().labor_delivery_preview(state,mentor,job_id+":formation",formation_labor,1,internal_fee-mentor_wage).get("ok",false)):
        return _failure("formation_labor_settlement_blocked")
    # Knowledge and the cost commit share this saved completion receipt. The reserved
    # personal balances were deducted at start and are never charged a second time.
    if skill_study:
        var skill := V63HumanSkillCombatSystem.skill_definition(technique_id)
        if not V63HumanSkillCombatSystem.is_sect_training_skill(skill):
            return _failure("r24_skill_definition_unavailable")
        disciple.v63_learned_skill_nodes[technique_id] = {"source_kind":"sect_training_e3" if str(skill.get("generation","")) == "human" else "sect_training_e4","source_codex_id":"","learned_tick":state.tick,"mastery_xp":0.0,"level":1,"branch_id":str(skill.get("branch","")),"r24_study_job_id":job_id}
    else:
        disciple.known_techniques[technique_id] = {
            "mastery_xp":0.0,
            "mastery_stage":0,
            "learned_tick":state.tick,
            "source_codex_id":source_codex_id,
            "r24_source_skill_id":str(job.get("r24_source_skill_id",""))
        }
    job["cost_committed"] = true
    state.sect.spirit_stones += internal_fee-mentor_wage
    if mentor != null:
        mentor.spirit_stones += mentor_wage
        if not formation_labor.is_empty():
            EconomySystem.new().settle_production_income(state,mentor,job_id+":formation",0,{"profession":"formation","technique_id":technique_id,"learner_id":str(disciple.id),"elapsed_ticks":int(job["duration_ticks"])},formation_labor)
        mentor_xp = R24EarnedGear.life_profession_xp(state,mentor,"formation",mentor_xp,int(job.get("started_tick",-1)))
        mentor.profession_xp["formation"] = float(mentor.profession_xp.get("formation",0.0))+mentor_xp
        mentor.current_action = &"EVALUATE"
        state.sect.workforce_event_count += 1
    var receipt := {"request_id":request_id,"operation":"study_completed","disciple_id":str(disciple.id),
        "technique_id":technique_id,"job_id":job_id,"tick":state.tick,
        "committed_cost":cost.duplicate(true),"r24_internal_fee_paid":internal_fee-mentor_wage,"formation_mentor_id":str(mentor_id),"formation_wage":mentor_wage,"formation_xp":mentor_xp}
    state.sect.v63_learning_operation_receipts[request_id] = receipt
    state.sect.v63_learning_active_jobs.erase(str(disciple.id))
    if disciple.active_job_id == StringName(job_id):
        disciple.active_job_id = &""
    if disciple.current_action == &"STUDY":
        disciple.current_action = StringName(job.get("resume_action", "EVALUATE"))
    disciple.v63_study_job.clear()
    state.sect.v63_learning_event_count += 1
    return {"ok":true,"reason":"study_completed","receipt":receipt.duplicate(true)}

func _prior_operation(state: SimulationState, request_id: String, operation: String,
        disciple_id: String, technique_id: String = "", job_id: String = "", xp_delta: float = -1.0) -> Dictionary:
    if not state.sect.v63_learning_operation_receipts.has(request_id):
        return {}
    var receipt = state.sect.v63_learning_operation_receipts[request_id]
    if not (receipt is Dictionary) or str(receipt.get("operation", "")) != operation \
        or str(receipt.get("disciple_id", "")) != disciple_id:
        return _failure("request_id_collision")
    if not technique_id.is_empty() and str(receipt.get("technique_id", "")) != technique_id:
        return _failure("request_id_collision")
    if not job_id.is_empty() and str(receipt.get("job_id", "")) != job_id:
        return _failure("request_id_collision")
    if xp_delta >= 0.0 and absf(float(receipt.get("xp_delta", -1.0)) - xp_delta) > 0.000001:
        return _failure("request_id_collision")
    return {"ok":true,"reason":"already_committed","duplicate":true,"receipt":receipt.duplicate(true)}

func _is_equipped_in_other_slot(disciple: DiscipleState, technique_id: String, slot: String) -> bool:
    if slot != "main" and str(disciple.active_technique_main) == technique_id:
        return true
    for index in range(disciple.active_technique_aux.size()):
        var other_slot := "aux_1" if index == 0 else "aux_2"
        if other_slot != slot and str(disciple.active_technique_aux[index]) == technique_id:
            return true
    return false

static func _valid_operation_id(value: String) -> bool:
    if value.is_empty() or value.length() > MAX_OPERATION_ID_LENGTH:
        return false
    for ch in value:
        if not "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:._-".contains(ch):
            return false
    return true

static func _valid_content_id(value: String) -> bool:
    if not value.begins_with("tmb.") or value.ends_with(".") or value.find("..") >= 0:
        return false
    for ch in value:
        if not "abcdefghijklmnopqrstuvwxyz0123456789_.".contains(ch):
            return false
    return true

static func _failure(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason}

