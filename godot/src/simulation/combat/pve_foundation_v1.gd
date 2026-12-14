extends RefCounted
# PVF01 preview plus PVF02 new-life adapter. Existing combat owns HP, actions,
# kills and settlement; this registry is not a second spawn or Save authority.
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

const ACTION_PATH := "res://data/combat/pve_foundation_actions_v1.json"
static var _actions: Dictionary = {}

static func load_actions() -> Dictionary:
    if _actions.is_empty():
        var parsed = JSON.parse_string(FileAccess.get_file_as_string(ACTION_PATH))
        if parsed is Dictionary and int(parsed.get("schema",0)) == 1 and parsed.get("actions") is Dictionary:
            _actions = parsed["actions"]
    return _actions

static func packet_element(element: String, native: String, actual: String) -> String:
    if element == "physical":
        return ""
    return actual if element == native else element

# MIV02 core band: exact source anchor, no fabricated edge/deep physical
# habitats. R30's explicit fallback remains at R29.4. Immutable V2 ticket.
static func floor_for(seed: int, life_id: String, generation: int, species: String, anchor: int, region: String) -> int:
    if region == "hunt_r30":
        return anchor
    var roll := ticket(seed,life_id,generation,species,"floor_v2",100)
    if anchor == 1:
        return 1 if roll < 60 else (2 if roll < 90 else 3)
    if anchor == 10:
        return 8 if roll < 10 else (9 if roll < 40 else 10)
    return anchor-1 if roll < 25 else (anchor if roll < 75 else anchor+1)

static func core_value(baseline: float, role: String, grade: int, channel: int, source_floor: int, floor_index: int) -> int:
    var role_factors: Dictionary = {
        "balanced":[1.0,1.0,1.0],"vital":[1.12,0.94,1.0],
        "fierce":[0.88,1.06,1.0],"armored":[1.0,0.94,1.15],"nimble":[1.0,1.06,0.85]
    }
    var factors: Array = role_factors[role]
    return maxi(1,int(floorf(baseline*pow(1.03,floor_index-source_floor)*float(factors[channel])*(1.0+(0.02 if channel == 0 else -0.01)*grade)+0.5)))

# Only real source constructors invoke this for fresh lives, never restore.
# Native legacy boss, local leader, named boss and boss escort rosters stay fixed.
static func prepare_new_life(row: Dictionary, seed: int, generation: int) -> bool:
    if row.has("pvf01_life") or not str(row.get("v63_boss_id","")).is_empty() or not str(row.get("r24_local_leader_id","")).is_empty() or str(row.get("tier","")) == "boss":
        return true
    var db := load_registry()
    var p := profile(db,str(row.get("species_id","")))
    var action: Dictionary = load_actions().get(str(row.get("species_id","")),{})
    if p.is_empty() or action.is_empty() or not bool(p.get("source_direct",false)):
        return false
    var v := preview_individual(db,row,seed,generation)
    if not bool(v.get("ok",false)):
        return false
    var original: Dictionary = row["stats"]
    if not is_equal_approx(float(row.get("hp",0.0)),float(original["max_hp"])):
        return false
    var stats: Dictionary = v["candidate_stats"]
    var basic: Dictionary = p["basic"].duplicate(true)
    var native := str(p["native_element"])
    var actual := str(v["preview_element"])
    # Use raw source core, apply the floor/role/micro product exactly once.
    # Do not multiply already-rounded V1 candidate stats a second time.
    var source_floor := int(v["source_floor"])
    var source_region := str(row.get("region_id",""))
    var rolled_floor := floor_for(seed,str(v["life_id"]),generation,str(p["id"]),source_floor,source_region)
    var factors: Dictionary = {}
    for i in range(CORE.size()):
        var channel: String = CORE[i]
        stats[channel] = core_value(float(original[channel]),str(v["role"]),int(v["micro_grade"]),i,source_floor,rolled_floor)
        factors[channel] = float(stats[channel])/float(original[channel])
    var skill: Dictionary = action.duplicate(true)
    skill["element"] = packet_element(str(skill["element"]),native,actual)
    basic["element"] = packet_element(str(basic["element"]),native,actual)
    row["pvf01_life"] = {"version":2,"profile_id":str(p["id"]),
        "life_id":str(v["life_id"]),"generation":generation,"realm":int(v["source_realm"]),
        "source_floor":source_floor,"source_region":source_region,"floor":rolled_floor,
        "level":10*(int(v["source_realm"])-1)+rolled_floor,
        "role":str(v["role"]),"micro_grade":int(v["micro_grade"]),
        "native_element":native,"element":actual,"source_core":{},
        "core_factors":factors,"basic":basic,"signature":skill,
        "typed_resistances":v["typed_resistances"]}
    for channel in CORE:
        row["pvf01_life"]["source_core"][channel] = float(original[channel])
    row["stats"] = stats
    row["hp"] = float(stats["max_hp"])
    row["element"] = actual
    row["primary_element"] = actual
    row["resistances"] = v["candidate_resistances"]
    return true

# Bind the existing MapBattle actor's actual ordinary action and movement fields.
# Do not copy profile dictionaries into unrelated human or boss actors.
static func bind_actor(actor: Dictionary, row: Dictionary) -> void:
    var life = row.get("pvf01_life",{})
    if not life is Dictionary or life.is_empty():
        return
    actor["pvf01_life"] = life.duplicate(true)
    # Expose actual level to consumers without rewriting the source roster.
    if int(life.get("version",1)) == 2:
        actor["realm_index"] = int(life["realm"])
        actor["floor_index"] = int(life["floor"])
        actor["combat_level"] = int(life["level"])
    var basic: Dictionary = life["basic"]
    actor["range"] = float(basic["range"])
    actor["basic_interval"] = float(basic["interval"])
    actor["basic_ratio"] = float(basic["ratio"])
    actor["basic_element"] = str(basic["element"])
    actor["move_speed"] = float(actor.get("move_speed",2.2))*float(row["stats"]["move_speed"])

static func valid_saved_life(actor: Dictionary) -> bool:
    if not actor.has("pvf01_life"):
        return true
    var life = actor["pvf01_life"]
    if not life is Dictionary or int(life.get("version",0)) not in [1,2] or str(actor.get("side","")) != "monster" or str(actor.get("tier","")) == "boss":
        return false
    var version := int(life["version"])
    if str(life.get("profile_id","")) != str(actor.get("species_id","")) or str(life.get("life_id","")).is_empty():
        return false
    if str(life.get("element","")) != str(actor.get("primary_element","")) or not CombatStatsV2.ELEMENTS.has(str(life.get("element",""))):
        return false
    if int(life.get("realm",0)) < 1 or int(life.get("realm",0)) > 30 or int(life.get("floor",0)) < 1 or int(life.get("floor",0)) > 10:
        return false
    if not ["balanced","vital","fierce","armored","nimble"].has(str(life.get("role",""))) or int(life.get("micro_grade",99)) < -2 or int(life.get("micro_grade",99)) > 2:
        return false
    if actor.has("slot_generation") and (int(life.get("generation",-1)) != int(actor["slot_generation"]) or str(life["life_id"]) != str(actor["id"])):
        return false
    if version == 2:
        var anchor := int(life.get("source_floor",0))
        var floor_index := int(life["floor"])
        var realm := int(life["realm"])
        if anchor < 1 or anchor > 10 or floor_index < clampi(anchor-1,1,8) or floor_index > clampi(anchor+1,3,10):
            return false
        if str(life.get("source_region","")) == "hunt_r30" and (realm != 29 or anchor != 4 or floor_index != 4):
            return false
        if int(life.get("level",0)) != 10*(realm-1)+floor_index or int(actor.get("realm_index",0)) != realm or int(actor.get("floor_index",0)) != floor_index or int(actor.get("combat_level",0)) != int(life["level"]):
            return false
    var core = life.get("source_core",{})
    var factors = life.get("core_factors",{})
    if not core is Dictionary or not factors is Dictionary:
        return false
    for i in range(CORE.size()):
        var channel: String = CORE[i]
        var value := float(core.get(channel,0.0))
        var factor := float(factors.get(channel,0.0))
        var actual := float(actor.get("stats",{}).get(channel,0.0))
        if not is_finite(value) or value <= 0.0 or not is_finite(factor) or factor < 0.7 or factor > 1.3 or not is_equal_approx(actual,value*factor):
            return false
        if version == 2 and not is_equal_approx(actual,float(core_value(value,str(life["role"]),int(life["micro_grade"]),i,int(life["source_floor"]),int(life["floor"])))):
            return false
    var basic = life.get("basic",{})
    var action = life.get("signature",{})
    if not basic is Dictionary or not action is Dictionary:
        return false
    if str(action.get("id","")) != "tmb.monster.skill."+str(actor["species_id"])+".signature":
        return false
    for key in ["range","interval","ratio","windup","recovery"]:
        var value := float(basic.get(key,-1.0))
        if not is_finite(value) or value < 0.0 or value > 30.0:
            return false
    if float(basic["interval"]) <= 0.0 or float(basic["range"]) <= 0.0:
        return false
    for key in ["range","extent","width","ratio","windup","cooldown","recovery","amount","duration","chance"]:
        var value := float(action.get(key,-1.0))
        if not is_finite(value) or value < 0.0 or value > 180.0:
            return false
    if float(action["ratio"]) > 3.0 or float(action["range"]) > 12.0 or float(action["extent"]) > 12.0 or float(action["chance"]) > 1.0 or float(action["cooldown"]) <= 0.0:
        return false
    var shape := str(action.get("shape",""))
    if not ["single","line","circle","cone","shield","guard","pack_buff","dash_single","projectile","lateral_single"].has(shape):
        return false
    if shape in ["projectile","lateral_single"] and version != 2:
        return false
    if shape == "projectile":
        var speed := float(action.get("projectile_speed",0.0))
        var species := str(actor["species_id"])
        if not ((species == "bich_thuy_xa" and is_equal_approx(speed,8.0)) or (species == "quy_hoa_phap_su" and is_equal_approx(speed,8.5))):
            return false
    if shape == "lateral_single" and (str(actor["species_id"]) != "u_minh_mieu" or not is_equal_approx(float(action["extent"]),2.0)):
        return false
    if not CombatStatsV2.ELEMENTS.has(str(action.get("element",""))) and not str(action.get("element","")).is_empty():
        return false
    return true

# Existing finite Save compatibility check: native identity first; then compare
# the frozen baseline, not current HP or current catalogue re-roll.
static func matches_source(actor: Dictionary, original: Dictionary, seed: int, generation: int = 0) -> bool:
    if not actor.has("pvf01_life"):
        return is_equal_approx(float(actor.get("max_hp",0.0)),float(original["stats"]["max_hp"]))
    if not valid_saved_life(actor):
        return false
    var life: Dictionary = actor["pvf01_life"]
    if str(life["life_id"]) != str(original.get("encounter_id","")) or int(life["generation"]) != generation or int(life["realm"]) != int(original["realm_index"]):
        return false
    var anchor := int(original["floor_index"])
    var floor_index := anchor
    if int(life["version"]) == 2:
        var region := str(original.get("region_id",""))
        if int(life["source_floor"]) != anchor or str(life.get("source_region","")) != region:
            return false
        floor_index = floor_for(seed,str(life["life_id"]),generation,str(life["profile_id"]),anchor,region)
    if int(life["floor"]) != floor_index:
        return false
    # Versioned deterministic source proof; no trust in a claimed multiplier.
    var roll := ticket(seed,str(life["life_id"]),generation,str(life["profile_id"]),"role",100)
    var role := "balanced" if roll < 50 else ("vital" if roll < 65 else ("fierce" if roll < 80 else ("armored" if roll < 90 else "nimble")))
    var grade := ticket(seed,str(life["life_id"]),generation,str(life["profile_id"]),"micro",5)-2
    if str(life["role"]) != role or int(life["micro_grade"]) != grade:
        return false
    for i in range(CORE.size()):
        var channel: String = CORE[i]
        var baseline := float(original["stats"][channel])
        var expected := core_value(baseline,role,grade,i,anchor,floor_index)
        if not is_equal_approx(float(life["source_core"][channel]),baseline) or not is_equal_approx(float(actor["stats"][channel]),float(expected)):
            return false
    return true

# Continuous source is exactly the existing R1 constructor. Pre-PVF saves
# continue using native validation; V1/V2 lives retain their own source proof.
static func matches_world_source(actor: Dictionary, seed: int) -> bool:
    if not actor.has("pvf01_life"):
        return true
    var source := MonsterCatalogueV2.create_actor(str(actor.get("species_id","")),1,1,str(actor.get("id","")))
    if not bool(source.get("ok",false)):
        return false
    source["region_id"] = PveMultiCampPopulationV1.ZONE
    return matches_source(actor,source,seed,int(actor.get("slot_generation",0)))

static func _contact(battle, origin: Vector2, at: Vector2, reach: float) -> bool:
    if origin.distance_to(at) > reach+0.08:
        return false
    if not battle.world_mode or Vector2i(origin.floor()) == Vector2i(at.floor()):
        return true
    var path: Array[Vector2i] = battle._world_path(origin,at)
    return battle._world_route_distance(origin,path) <= reach+0.08

static func _pack_allies(battle, actor: Dictionary, reach: float) -> Array:
    var result: Array = []
    var ids: Array = battle.actors.keys()
    ids.sort()
    for id in ids:
        var ally: Dictionary = battle.actors[id]
        if str(ally["id"]) == str(actor["id"]) or str(ally["side"]) != "monster" or float(ally["hp"]) <= 0.0:
            continue
        if not ["thanh_lang","huyet_lang_dau_dan"].has(str(ally.get("species_id",""))):
            continue
        if battle.world_mode and str(ally.get("spawn_slot_id","")).substr(0,3) != str(actor.get("spawn_slot_id","")).substr(0,3):
            continue
        if _contact(battle,actor["position"],ally["position"],reach) and not battle._nearest_enemy_in_range(ally,float(ally.get("aggro_range",8.0))).is_empty():
            result.append(ally)
    return result

# One pending action in existing battle.pending_casts. All times use the
# existing world tempo exactly once; no new scheduler or target cap.
static func try_signature(battle, actor: Dictionary, target: Dictionary) -> bool:
    var life: Dictionary = actor.get("pvf01_life",{})
    if life.is_empty() or battle.now < float(actor.get("next_skill",0.0)):
        return false
    var spec: Dictionary = life["signature"]
    if not bool(spec.get("enabled",false)):
        return false
    var shape := str(spec["shape"])
    var origin: Vector2 = actor["position"]
    var center: Vector2 = target["position"]
    var reach := float(spec["range"])
    if shape in ["shield","guard"]:
        if float(actor["hp"]) >= float(actor["max_hp"])*0.85:
            return false
        center = origin
    elif shape == "pack_buff":
        if _pack_allies(battle,actor,reach).is_empty():
            return false
        center = origin
    elif not _contact(battle,origin,center,reach):
        return false
    var direction := (center-origin).normalized()
    if direction == Vector2.ZERO:
        direction = Vector2.RIGHT
    var pace: float = battle.WORLD_COMBAT_TIME_FACTOR if battle.world_mode else 1.0
    var stats: Dictionary = actor["stats"]
    var windup := maxf(battle.STEP_SECONDS,float(spec["windup"])/maxf(0.1,1.0+float(stats.get("cast_speed",0.0))))*pace
    var cooldown := maxf(battle.STEP_SECONDS,float(spec["cooldown"])/maxf(0.1,1.0+float(stats.get("cooldown_recovery",0.0))))*pace
    var sequence := int(actor.get("pvf01_cast_sequence",0))+1
    actor["pvf01_cast_sequence"] = sequence
    var cast_id := "%s/%s/pvf/%d" % [battle.encounter_id,str(actor["id"]),sequence]
    battle.pending_casts.append({"pvf01_signature":true,"caster":str(actor["id"]),"target_id":str(target["id"]),
        "center":center,"origin":origin,"direction":direction,"ready":battle.now+windup,
        "skill_id":str(spec["id"]),"cast_id":cast_id,"shape":shape})
    actor["next_skill"] = battle.now+windup+cooldown
    battle._event("telegraph",{"caster":actor["id"],"center":center,
        "radius":float(spec["extent"]) if shape == "circle" else reach,
        "shape":shape,"origin":origin,"direction":direction,"extent":float(spec["extent"]),"width":float(spec["width"]),
        "skill":str(spec["id"]),"skill_id":str(spec["id"]),"cast_id":cast_id,"release_at":battle.now+windup})
    return true

static func valid_cast(actor: Dictionary, cast: Dictionary) -> bool:
    if not valid_saved_life(actor) or not actor.has("pvf01_life"):
        return false
    var spec: Dictionary = actor["pvf01_life"]["signature"]
    return bool(spec.get("enabled",false)) and str(cast.get("skill_id","")) == str(spec["id"]) and str(cast.get("shape","")) == str(spec["shape"]) and cast.get("origin") is Vector2 and cast.get("direction") is Vector2 and is_finite((cast["origin"] as Vector2).x) and is_finite((cast["origin"] as Vector2).y) and is_equal_approx((cast["direction"] as Vector2).length(),1.0) and not str(cast.get("cast_id","")).is_empty()

static func _targets(battle, caster: Dictionary, cast: Dictionary, spec: Dictionary) -> Array:
    var selected: Array = []
    var shape := str(spec["shape"])
    var origin: Vector2 = cast["origin"]
    var direction: Vector2 = cast["direction"]
    var center: Vector2 = cast["center"]
    var reach := float(spec["range"])
    var extent := float(spec["extent"])
    var width := float(spec["width"])
    var ids: Array = battle.actors.keys()
    ids.sort()
    for id in ids:
        var enemy: Dictionary = battle.actors[id]
        if str(enemy["side"]) == str(caster["side"]) or float(enemy["hp"]) <= 0.0:
            continue
        var at: Vector2 = enemy["position"]
        var delta := at-origin
        var hit := false
        if shape == "single":
            hit = str(enemy["id"]) == str(cast["target_id"]) and _contact(battle,caster["position"],at,reach)
        elif shape == "circle":
            hit = at.distance_to(center) <= extent and _contact(battle,center,at,extent)
        elif shape == "cone":
            hit = delta.length() <= extent and (delta.length_squared() < 0.00001 or direction.dot(delta.normalized()) >= cos(deg_to_rad(width*0.5))) and _contact(battle,origin,at,extent)
        elif shape == "line":
            var along := delta.dot(direction)
            hit = along >= 0.0 and along <= extent and absf(delta.cross(direction)) <= width*0.5 and _contact(battle,origin,at,extent+width*0.5)
        if hit:
            selected.append(enemy)
    return selected

static func release_signature(battle, caster: Dictionary, cast: Dictionary) -> void:
    if not valid_cast(caster,cast):
        return
    var spec: Dictionary = caster["pvf01_life"]["signature"]
    var shape := str(spec["shape"])
    var amount := float(spec["amount"])
    var duration := float(spec["duration"])
    var skill_id := str(spec["id"])
    battle._event("skill_release",{"caster":caster["id"],"target":str(cast["target_id"]),
        "skill_id":skill_id,"cast_id":str(cast["cast_id"]),"shape":shape,"center":cast["center"],"release_at":battle.now})
    caster["pvf01_recover_until"] = battle.now+float(spec["recovery"])*(battle.WORLD_COMBAT_TIME_FACTOR if battle.world_mode else 1.0)
    if shape == "projectile":
        launch_projectile(battle,caster,cast,spec)
        return
    if shape == "shield":
        var remaining := float(caster.get("v63_capacity_shield_remaining",0.0)) if battle.now < float(caster.get("v63_capacity_shield_until",-1.0)) else 0.0
        caster["v63_capacity_shield_remaining"] = maxf(remaining,float(caster["max_hp"])*amount)
        caster["v63_capacity_shield_until"] = battle.now+duration
        caster["v63_capacity_shield_skill_id"] = skill_id
        caster["v63_capacity_shield_origin_cast_id"] = str(cast["cast_id"])
        caster["v63_capacity_shield_origin_caster_id"] = str(caster["id"])
        caster["v63_capacity_shield_absorption_sequence"] = 0
        caster["v63_capacity_shield_caster_position_at_cast"] = caster["position"]
        battle._event("status_applied",{"caster":caster["id"],"target":caster["id"],"skill_id":skill_id,"status":"capacity_shield","until":battle.now+duration,"capacity":caster["v63_capacity_shield_remaining"]})
        return
    if shape == "guard":
        var previous := float(caster.get("learned_guard_factor",1.0)) if battle.now < float(caster.get("learned_guard_until",-1.0)) else 1.0
        caster["learned_guard_factor"] = minf(previous,1.0-amount)
        caster["learned_guard_until"] = battle.now+duration
        battle._event("status_applied",{"caster":caster["id"],"target":caster["id"],"skill_id":skill_id,"status":"guard","until":battle.now+duration})
        return
    if shape == "pack_buff":
        for ally in _pack_allies(battle,caster,float(spec["range"])):
            apply_effect(battle,caster,ally,spec,"attack_buff")
        return
    var targets: Array = []
    if shape == "lateral_single":
        var target: Dictionary = battle.actors.get(str(cast["target_id"]),{})
        if not target.is_empty() and float(target["hp"]) > 0.0 and str(target["side"]) != str(caster["side"]) and _contact(battle,caster["position"],target["position"],float(spec["range"])) and lateral_strike(battle,caster,target,cast,spec):
            targets.append(target)
    elif shape == "dash_single":
        if blocked(caster,"root",battle.now):
            return
        var target: Dictionary = battle.actors.get(str(cast["target_id"]),{})
        if not target.is_empty() and float(target["hp"]) > 0.0 and _contact(battle,caster["position"],target["position"],float(spec["range"])):
            var start: Vector2 = caster["position"]
            var at: Vector2 = target["position"]
            var reach := float(caster.get("range",1.5))
            displace(battle,caster,at-start,minf(float(spec["extent"]),maxf(0.0,start.distance_to(at)-reach*0.8)))
            if _contact(battle,caster["position"],target["position"],reach):
                targets.append(target)
    else:
        targets = _targets(battle,caster,cast,spec)
    settle_targets(battle,caster,cast,spec,targets)

static func settle_targets(battle, caster: Dictionary, cast: Dictionary, spec: Dictionary, targets: Array) -> void:
    var loss_sum := 0.0
    var effect := str(spec["effect"])
    var amount := float(spec["amount"])
    var skill_id := str(spec["id"])
    for enemy in targets:
        if float(caster["hp"]) <= 0.0 or float(enemy["hp"]) <= 0.0 or str(caster["side"]) == str(enemy["side"]):
            continue
        var hit_context := {"cast_id":str(cast["cast_id"]),"event_id":str(cast["cast_id"])+"/hit/"+str(enemy["id"]),
            "pvf01_penetration":amount if effect == "pen" else 0.0}
        var damage: float = battle._deal_direct(caster,enemy,float(spec["ratio"]),"learned_skill",effect!="heal_loss",str(spec["element"]),true,skill_id,hit_context)
        loss_sum += damage
        if damage > 0.0:
            battle._event("skill_hit",{"caster":caster["id"],"target":enemy["id"],"skill_id":skill_id,"cast_id":str(cast["cast_id"]),"damage":damage})
            if float(enemy["hp"]) <= 0.0:
                continue
            if effect == "push":
                if roll_effect(battle,caster,enemy,spec,"knockback"):
                    displace(battle,enemy,(enemy["position"] as Vector2)-(caster["position"] as Vector2),amount)
            elif effect in ["poison","burn"]:
                apply_dot(battle,caster,enemy,spec,effect)
            elif effect == "root_poison":
                var root_spec := spec.duplicate(true)
                root_spec["amount"] = 0.0
                root_spec["duration"] = 0.8
                apply_effect(battle,caster,enemy,root_spec,"root")
                apply_dot(battle,caster,enemy,spec,"poison")
            elif effect not in ["heal_loss","pen"]:
                apply_effect(battle,caster,enemy,spec,effect)
    if effect == "heal_loss" and loss_sum > 0.0 and float(caster["hp"]) > 0.0:
        var heal := minf(float(caster["max_hp"])-float(caster["hp"]),minf(loss_sum*amount,float(caster["max_hp"])*float(spec.get("heal_cap",1.0))))
        if heal > 0.0:
            caster["hp"] = float(caster["hp"])+heal
            battle._event("heal",{"caster":caster["id"],"target":caster["id"],"amount":heal,"skill_id":skill_id})

# Lightweight typed effects, strongest active category without stacking.
static func apply_effect(battle, caster: Dictionary, target: Dictionary, spec: Dictionary, effect: String) -> void:
    if not ["attack_buff","slow","weaken","stun","root","shred","mark","silence"].has(effect):
        return
    var resist_key := "attack_down" if effect == "weaken" else ("defense_down" if effect == "shred" else effect)
    if effect != "attack_buff" and not roll_effect(battle,caster,target,spec,resist_key):
        return
    var statuses: Dictionary = target.get("pvf01_effects",{})
    var old: Dictionary = statuses.get(effect,{})
    var amount := float(spec["amount"])
    var until: float = battle.now+float(spec["duration"])
    if not old.is_empty() and float(old.get("until",-1.0)) > battle.now and float(old.get("amount",0.0)) > amount:
        return
    statuses[effect] = {"amount":amount,"until":until,"caster":str(caster["id"])}
    target["pvf01_effects"] = statuses
    var event := {"caster":caster["id"],"target":target["id"],"skill_id":str(spec["id"]),"status":effect,"until":until}
    if spec.has("pvf04_root"):
        event["cast_id"] = str(spec["pvf04_root"])
    battle._event("status_applied",event)

static func status(actor: Dictionary, key: String, now: float, source: String = "") -> float:
    var row: Dictionary = actor.get("pvf01_effects",{}).get(key,{})
    if row.is_empty() or float(row.get("until",-1.0)) <= now or (not source.is_empty() and str(row.get("caster","")) != source):
        return 0.0
    return float(row.get("amount",0.0))

static func blocked(actor: Dictionary, key: String, now: float) -> bool:
    return float(actor.get("pvf01_effects",{}).get(key,{}).get("until",-1.0)) > now

static func valid_effects(actor: Dictionary) -> bool:
    var statuses = actor.get("pvf01_effects",{})
    if not statuses is Dictionary or statuses.size() > 8:
        return false
    for key in statuses:
        if not ["attack_buff","slow","weaken","stun","root","shred","mark","silence"].has(str(key)):
            return false
        var row = statuses[key]
        if not row is Dictionary or not is_finite(float(row.get("amount",-1.0))) or float(row.get("amount",-1.0)) < 0.0 or float(row.get("amount",-1.0)) > 1.0 or not is_finite(float(row.get("until",-1.0))) or float(row.get("until",-1.0)) < 0.0 or str(row.get("caster","")).is_empty():
            return false
    return true

static func displace(battle, actor: Dictionary, direction: Vector2, distance: float) -> bool:
    if direction.length_squared() < 0.000001 or distance <= 0.0 or float(actor.get("hp",0.0)) <= 0.0:
        return false
    var start: Vector2 = actor["position"]
    var at := start
    var unit := direction.normalized()
    var remaining := distance
    # Stop before every blocked sub-cell; never cross a wall or move outside
    # the authoritative map. Existing world body avoidance resolves crowding.
    while remaining > 0.000001:
        var step := minf(0.25,remaining)
        var next := at+unit*step
        if not battle.is_world_position_allowed(next):
            break
        if battle.world_mode:
            next = battle._world_monster_step(actor,next,start+unit*distance)
            if not battle.is_world_position_allowed(next) or next.distance_to(at) > step+0.001 or (next-at).dot(unit) <= 0.000001:
                break
        at = next
        actor["position"] = at
        remaining -= step
    if start.distance_to(at) > 0.00001:
        battle._event("move",{"actor_id":actor["id"],"position":at,"pvf01_displacement":true})
        return true
    return false

static func roll_effect(battle, caster: Dictionary, target: Dictionary, spec: Dictionary, typed_key: String) -> bool:
    var typed: Dictionary = target.get("pvf01_life",{}).get("typed_resistances",{})
    var base := float(spec["chance"])-float(typed.get(typed_key,0.0))
    var p := clampf(base+float(caster["stats"].get("effect_hit",0.0))-float(target["stats"].get("effect_resistance",0.0)),0.0,1.0)
    var root := str(spec.get("pvf04_root",""))
    if not root.is_empty() and bool(target.get("r24_earned_practice",false)):
        var named := str(caster.get("v63_boss_id",""))
        var tier := str(spec.get("pvf04_tier","human"))
        var plan: Dictionary = {}
        if not named.is_empty():
            plan = R24EarnedGear.status_check_plan(caster,target,typed_key,tier,str(spec["element"]),str(spec["id"]),root,battle.now,base)
            if bool(plan.get("check",false)):
                p = float(plan["chance"])
                R24EarnedGear.commit_status_check(caster,target,plan,battle.now,root)
        elif not str(caster.get("r24_local_leader_id","")).is_empty():
            plan = R24EarnedGear.leader_control_chance(caster,target,tier,battle.now,typed_key,base)
            p = float(plan["chance"])
            var phu: Dictionary = plan.get("phu",{})
            var imprint: Dictionary = plan.get("chanvan",{})
            if not phu.is_empty():
                R24EarnedGear.commit_talisman(target,phu,battle.now)
            if not imprint.is_empty():
                R24EarnedGear.commit_chanvan(target,imprint,battle.now)
        if not plan.is_empty() and plan.has("chance"):
            var passed: bool = p >= 1.0 or (p > 0.0 and battle.rng.chance(p))
            battle._event("r24_status_check",{"caster":caster["id"],"target":target["id"],"skill_id":spec["id"],"cast_id":root,"status":typed_key,"chance":p,"base_chance":plan["base_chance"],"passed":passed})
            return passed
    return p >= 1.0 or (p > 0.0 and battle.rng.chance(p))

# Native hit settlement owns HP and death. One timed snapshot per source and
# DoT family; the same source refreshes instead of accumulating stacks.
static func apply_dot(battle, caster: Dictionary, target: Dictionary, spec: Dictionary, effect: String) -> void:
    if not roll_effect(battle,caster,target,spec,effect):
        return
    var rows: Dictionary = target.get("pvf01_dots",{})
    var key := effect+"/"+str(caster["id"])
    var attack := float(caster["stats"]["attack"])*(1.0+status(caster,"attack_buff",battle.now))*(1.0-status(caster,"weaken",battle.now))
    rows[key] = {"source":str(caster["id"]),"family":effect,"skill_id":str(spec["id"]),"element":str(spec["element"]),
        "attack":attack,"penetration":float(caster["stats"].get("defense_penetration",0.0)),
        "ratio":float(spec["amount"]),"next_tick":battle.now+1.0,"until":battle.now+float(spec["duration"])}
    target["pvf01_dots"] = rows
    battle._event("status_applied",{"caster":caster["id"],"target":target["id"],"status":effect,"skill_id":spec["id"],"until":rows[key]["until"]})

static func tick_dots(battle) -> void:
    var ids: Array = battle.actors.keys()
    ids.sort()
    for id in ids:
        var target: Dictionary = battle.actors[id]
        if not target.has("pvf01_dots") or float(target["hp"]) <= 0.0:
            continue
        var rows: Dictionary = target["pvf01_dots"]
        var keys: Array = rows.keys()
        keys.sort()
        for key in keys:
            var row: Dictionary = rows[key]
            var caster: Dictionary = battle.actors.get(str(row["source"]),{})
            if caster.is_empty() or float(caster["hp"]) <= 0.0:
                rows.erase(key)
                continue
            if float(row["next_tick"]) <= battle.now+0.000001 and float(row["next_tick"]) <= float(row["until"])+0.000001:
                battle._deal_direct(caster,target,float(row["ratio"]),"dot",false,str(row["element"]),false,str(row["skill_id"]),{"pvf01_dot_attack":float(row["attack"]),"pvf01_dot_penetration":float(row["penetration"])})
                battle._event("status_tick",{"caster":caster["id"],"target":target["id"],"status":row["family"],"skill_id":row["skill_id"]})
                row["next_tick"] = float(row["next_tick"])+1.0
            if battle.now >= float(row["until"]):
                rows.erase(key)
            if float(target["hp"]) <= 0.0:
                rows.clear()
                break
        if rows.is_empty():
            target.erase("pvf01_dots")

static func valid_dots(actor: Dictionary, now: float, max_time: float) -> bool:
    var rows = actor.get("pvf01_dots",{})
    if not rows is Dictionary or rows.size() > 80:
        return false
    for key in rows:
        var row = rows[key]
        if not row is Dictionary or not ["burn","poison"].has(str(row.get("family",""))) or str(key) != str(row.get("family",""))+"/"+str(row.get("source","")) or str(row.get("source","")).is_empty():
            return false
        var skill_id := str(row.get("skill_id",""))
        if not (skill_id.begins_with("tmb.monster.skill.") or skill_id.begins_with("tmb.bossskill.")) or not CombatStatsV2.ELEMENTS.has(str(row.get("element",""))):
            return false
        for field in ["attack","penetration","ratio","next_tick","until"]:
            if not is_finite(float(row.get(field,-1.0))) or float(row.get(field,-1.0)) < 0.0:
                return false
        if float(row["attack"]) <= 0.0 or float(row["ratio"]) > 0.2 or float(row["penetration"]) > 1.0 or float(row["until"]) > max_time+90.0 or float(row["next_tick"]) > float(row["until"])+1.0:
            return false
        if float(actor.get("hp",0.0)) > 0.0 and float(row["until"]) > now and float(row["next_tick"]) <= now:
            return false
    return true

static func clear_segment(battle, start: Vector2, finish: Vector2) -> bool:
    if not battle.is_world_position_allowed(start) or not battle.is_world_position_allowed(finish):
        return false
    if not battle.world_mode:
        return true
    var count := maxi(1,ceili(start.distance_to(finish)/0.125))
    var previous := start
    for i in range(1,count+1):
        var at := start.lerp(finish,float(i)/float(count))
        if not battle.is_world_position_allowed(at):
            return false
        var before := Vector2i(previous.floor())
        var after := Vector2i(at.floor())
        if before.x != after.x and before.y != after.y:
            var first := Vector2(float(after.x)+0.5,float(before.y)+0.5)
            var second := Vector2(float(before.x)+0.5,float(after.y)+0.5)
            if not battle.is_world_position_allowed(first) or not battle.is_world_position_allowed(second):
                return false
        previous = at
    return true

# Sidestep perpendicular to the committed direction. A blocked side can use
# the other side; no teleport, clone, i-frame, or free attack if both fail.
static func lateral_strike(battle, caster: Dictionary, target: Dictionary, cast: Dictionary, spec: Dictionary) -> bool:
    if blocked(caster,"root",battle.now):
        return false
    var start: Vector2 = caster["position"]
    var direction: Vector2 = cast["direction"]
    var lateral := Vector2(-direction.y,direction.x)
    for sign_value in [1.0,-1.0]:
        var side := lateral*float(sign_value)
        var finish := start+side*float(spec["extent"])
        if not clear_segment(battle,start,finish) or not _contact(battle,finish,target["position"],float(spec["range"])):
            continue
        if displace(battle,caster,side,float(spec["extent"])) and _contact(battle,caster["position"],target["position"],float(spec["range"])):
            return true
        # A partially blocked movement is a failed strike, not a second dash.
        if caster["position"] != start:
            return false
    return false

const PROJECTILE_CONTACT_RADIUS := 0.35

static func flight_event(battle, caster: Dictionary, cast: Dictionary, kind: String, at: Vector2, reason: String = "") -> void:
    var spec: Dictionary = caster["pvf01_life"]["signature"]
    battle._event(kind,{"caster":caster["id"],"attacker":caster["id"],"target":str(cast["target_id"]),
        "target_id":str(cast["target_id"]),"skill_id":str(spec["id"]),"cast_id":str(cast["cast_id"]),
        "position":at,"source_position":cast.get("flight_origin",caster["position"]),
        "target_position":cast.get("flight_aim",cast["center"]),"element":str(spec["element"]),
        "projectile_speed":float(spec["projectile_speed"]),"reason":reason})

# Reuse the existing pending-cast lane. Launch changes phase, never target HP.
# Flight is bounded by the authored range; no retargeting, splash or wall-pass.
static func launch_projectile(battle, caster: Dictionary, cast: Dictionary, spec: Dictionary) -> void:
    var target: Dictionary = battle.actors.get(str(cast["target_id"]),{})
    var origin: Vector2 = caster["position"]
    if target.is_empty() or float(target["hp"]) <= 0.0 or str(target["side"]) == str(caster["side"]):
        flight_event(battle,caster,cast,"projectile_miss",origin,"target_unavailable")
        return
    var aim: Vector2 = target["position"]
    if origin.distance_to(aim) > float(spec["range"])+0.00001 or not battle.is_world_position_allowed(aim):
        flight_event(battle,caster,cast,"projectile_miss",origin,"out_of_range")
        return
    cast["pvf03_flight"] = true
    cast["flight_origin"] = origin
    cast["flight_aim"] = aim
    cast["flight_pos"] = origin
    cast["flight_distance"] = origin.distance_to(aim)
    cast["flight_traveled"] = 0.0
    cast["flight_launch_at"] = battle.now
    cast["ready"] = battle.now+battle.STEP_SECONDS
    flight_event(battle,caster,cast,"projectile_launch",origin)
    # The snake retreats one existing movement step after release. No extra hit.
    if str(caster["species_id"]) == "bich_thuy_xa" and not blocked(caster,"root",battle.now):
        var away := (origin-aim).normalized()
        var distance: float = battle._effective_move_speed(caster)*battle.STEP_SECONDS
        if clear_segment(battle,origin,origin+away*distance):
            displace(battle,caster,away,distance)

static func valid_flight(battle, caster: Dictionary, cast: Dictionary) -> bool:
    if not bool(cast.get("pvf03_flight",false)) or not valid_cast(caster,cast):
        return false
    var spec: Dictionary = caster["pvf01_life"]["signature"]
    if str(spec["shape"]) != "projectile":
        return false
    for key in ["flight_origin","flight_aim","flight_pos"]:
        if not cast.get(key) is Vector2 or not battle.is_world_position_allowed(cast[key]):
            return false
    for key in ["flight_distance","flight_traveled","flight_launch_at"]:
        if not is_finite(float(cast.get(key,-1.0))) or float(cast.get(key,-1.0)) < 0.0:
            return false
    var origin: Vector2 = cast["flight_origin"]
    var aim: Vector2 = cast["flight_aim"]
    var position: Vector2 = cast["flight_pos"]
    var distance := float(cast["flight_distance"])
    var traveled := float(cast["flight_traveled"])
    if not is_equal_approx(distance,origin.distance_to(aim)) or distance > float(spec["range"])+0.00001 or traveled > distance or float(cast["flight_launch_at"]) > battle.now:
        return false
    var expected := origin.lerp(aim,traveled/distance) if distance > 0.000001 else origin
    if not position.is_equal_approx(expected):
        return false
    return float(cast.get("ready",-1.0)) >= battle.now and float(cast["ready"]) <= battle.now+battle.STEP_SECONDS+0.00001

# True elapsed flight at STEP_SECONDS, swept in bounded substeps. Only the
# intended living target can receive the root hit, once. Existing settlement
# still controls evasion, HP loss, shields, resistance and loss-based healing.
static func advance_projectile(battle, cast: Dictionary) -> bool:
    var caster: Dictionary = battle.actors.get(str(cast["caster"]),{})
    if caster.is_empty():
        return false
    if float(caster["hp"]) <= 0.0:
        flight_event(battle,caster,cast,"projectile_miss",cast["flight_pos"],"source_down")
        return false
    if battle.now+0.000001 < float(cast["ready"]):
        return true
    var target: Dictionary = battle.actors.get(str(cast["target_id"]),{})
    var at: Vector2 = cast["flight_pos"]
    if target.is_empty() or float(target["hp"]) <= 0.0 or str(target["side"]) == str(caster["side"]):
        flight_event(battle,caster,cast,"projectile_miss",at,"target_unavailable")
        return false
    var spec: Dictionary = caster["pvf01_life"]["signature"]
    var origin: Vector2 = cast["flight_origin"]
    var aim: Vector2 = cast["flight_aim"]
    var distance := float(cast["flight_distance"])
    var travel_start := float(cast["flight_traveled"])
    var travel_end := minf(distance,travel_start+float(spec["projectile_speed"])*battle.STEP_SECONDS)
    var count := maxi(1,ceili((travel_end-travel_start)/0.125))
    var previous := at
    for i in range(1,count+1):
        var progress := lerpf(travel_start,travel_end,float(i)/float(count))
        at = origin.lerp(aim,progress/distance) if distance > 0.000001 else origin
        if not clear_segment(battle,previous,at):
            flight_event(battle,caster,cast,"projectile_miss",previous,"terrain")
            return false
        var target_at: Vector2 = target["position"]
        if at.distance_to(target_at) <= PROJECTILE_CONTACT_RADIUS and clear_segment(battle,at,target_at):
            flight_event(battle,caster,cast,"projectile_impact",at)
            settle_targets(battle,caster,cast,spec,[target])
            return false
        previous = at
    cast["flight_pos"] = at
    cast["flight_traveled"] = travel_end
    if travel_end >= distance-0.000001:
        flight_event(battle,caster,cast,"projectile_miss",at,"target_left_trajectory")
        return false
    cast["ready"] = battle.now+battle.STEP_SECONDS
    flight_event(battle,caster,cast,"projectile_step",at)
    return true
