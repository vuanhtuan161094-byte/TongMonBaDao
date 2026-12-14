extends RefCounted
# PVF01 is preparation for the existing combat owner, not a new world,
# spawn, damage, loot, progression or Save authority. Never pass previews
# to a production battle. Existing live actors and RNG remain untouched.
const DATA_PATH := "res://data/combat/pve_foundation_profiles_v1.json"
const CORE := ["max_hp", "attack", "defense"]
static var _registry: Dictionary = {}

static func load_registry() -> Dictionary:
    if _registry.is_empty():
        var parsed = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
        if not parsed is Dictionary or int(parsed.get("schema",0)) != 1:
            return {}
        if not parsed.get("profiles",{}) is Dictionary or not parsed.get("variation",{}) is Dictionary:
            return {}
        _registry = parsed
    return _registry

static func profile(registry: Dictionary, profile_id: String) -> Dictionary:
    var profiles: Dictionary = registry.get("profiles",{})
    var row = profiles.get(profile_id,{})
    return row.duplicate(true) if row is Dictionary else {}

static func actor_profile_id(actor: Dictionary) -> String:
    var named := str(actor.get("v63_boss_id",""))
    if not named.is_empty():
        return named
    var leader := str(actor.get("r24_local_leader_id",""))
    if not leader.is_empty():
        return leader
    return str(actor.get("species_id",""))

# Domain separation: no GameRng or roster/reward RNG consumed or modified.
static func ticket(seed: int, life_id: String, generation: int, profile_id: String, domain: String, size: int) -> int:
    if size <= 0:
        return 0
    var key := JSON.stringify(["tmb.pve.foundation.v1",str(seed),life_id,str(generation),profile_id,domain])
    return key.sha256_text().substr(0,8).hex_to_int() % size

# Call only with an already-built source actor. Return a candidate record,
# not an actor or a new life. Real floor and admission stay authoritative.
static func preview_individual(registry: Dictionary, actor: Dictionary, seed: int, generation: int) -> Dictionary:
    if not bool(actor.get("ok",false)) or generation < 0:
        return {"ok":false,"reason":"invalid_source_actor"}
    var id := actor_profile_id(actor)
    var life_id := str(actor.get("encounter_id",""))
    var p := profile(registry,id)
    if life_id.is_empty() or p.is_empty() or not bool(p.get("source_direct",false)):
        return {"ok":false,"reason":"missing_or_hold_profile"}
    var source_stats: Dictionary = actor.get("stats",{})
    var realm := int(actor.get("realm_index",0))
    var floor_index := int(actor.get("floor_index",0))
    if realm < 1 or realm > 30 or floor_index < 1 or floor_index > 10:
        return {"ok":false,"reason":"invalid_source_floor"}
    for channel in CORE:
        var n := float(source_stats.get(channel,0.0))
        if not is_finite(n) or n <= 0.0:
            return {"ok":false,"reason":"invalid_source_stats"}
    var fixed := str(p.get("kind")) != "species" or str(p.get("tier")) == "boss"
    var variation: Dictionary = registry.get("variation",{})
    var role: Dictionary = {"id":"fixed","hp":1.0,"attack":1.0,"defense":1.0,"move":1.0,"resist_delta":0.0}
    var grade := 0
    var native := str(p.get("native_element",""))
    var preview_element := native
    if not fixed:
        var roll := ticket(seed,life_id,generation,id,"role",100)
        var cursor := 0
        for candidate in variation.get("profiles",[]):
            cursor += int(candidate.get("weight",0))
            if roll < cursor:
                role = candidate
                break
        if str(role["id"]) == "fixed":
            return {"ok":false,"reason":"invalid_role_weights"}
        var grades: Array = variation.get("micro_grades",[])
        if grades.is_empty():
            return {"ok":false,"reason":"missing_micro_grades"}
        grade = int(grades[ticket(seed,life_id,generation,id,"micro",grades.size())])
        var alternate = p.get("alternate_element")
        if alternate is String and not alternate.is_empty() and ticket(seed,life_id,generation,id,"affinity",100) < int(variation.get("alternate_weight",0)):
            preview_element = alternate
    var stats: Dictionary = source_stats.duplicate(true)
    stats.merge(p.get("secondary",{}),true)
    if not fixed:
        for channel in CORE:
            var factor := float(role["hp" if channel == "max_hp" else channel])
            var micro := float(variation["hp_per_grade"] if channel == "max_hp" else variation["attack_defense_per_grade"])
            stats[channel] = maxi(1,int(floorf(float(source_stats[channel])*factor*(1.0+micro*grade)+0.5)))
        stats["move_speed"] = float(stats["move_speed"])*float(role["move"])
    var resist: Dictionary = p.get("resistances",{}).duplicate(true)
    if preview_element != native:
        var old := float(resist.get(native,0.0))
        resist[native] = float(resist.get(preview_element,0.0))
        resist[preview_element] = old
    if float(resist.get(preview_element,0.0)) > 0.0:
        resist[preview_element] = clampf(float(resist[preview_element])+float(role["resist_delta"]),0.0,1.0)
    return {
        "ok":true,"preview_only":true,"profile_id":id,"life_id":life_id,
        "generation":generation,"source_realm":realm,"source_floor":floor_index,
        "level":10*(realm-1)+floor_index,"fixed_rank":fixed,
        "role":str(role["id"]),"micro_grade":grade,
        "source_element":str(actor.get("element","")),"preview_element":preview_element,
        "source_stats":source_stats.duplicate(true),"candidate_stats":stats,
        "candidate_resistances":resist,"typed_resistances":p.get("typed_resistances",{}).duplicate(true),
        "skill_execution_ready":false
    }
