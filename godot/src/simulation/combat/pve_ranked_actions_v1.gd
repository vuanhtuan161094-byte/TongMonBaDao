extends RefCounted
# PVF04: one encounter kernel, one pending-cast lane. Source identity, core
# stats, cooldown/admission and canonical reward/Save owners stay unchanged.
const PVF = preload("res://src/simulation/combat/pve_foundation_v1.gd")
const PATH := "res://data/combat/pve_ranked_actions_v1.json"
static var _db: Dictionary = {}

static func registry() -> Dictionary:
    if _db.is_empty():
        var data = JSON.parse_string(FileAccess.get_file_as_string(PATH))
        if data is Dictionary and int(data.get("schema",0)) == 1 and data.get("profiles") is Dictionary:
            _db = data["profiles"]
    return _db

static func identity(actor: Dictionary) -> String:
    var named := str(actor.get("v63_boss_id",""))
    return named if not named.is_empty() else str(actor.get("r24_local_leader_id",""))

static func definition(actor: Dictionary) -> Dictionary:
    return registry().get(str(actor.get("pvf04_id","")),{})

static func enabled(actor: Dictionary) -> bool:
    return int(actor.get("pvf04_version",0)) == 1 and not str(actor.get("pvf04_id","")).is_empty()

# Called only at real new-life admission (or an explicitly versioned retry).
# Never bind on snapshot load, view change, or a reward preview.
static func bind(actor: Dictionary, recovery: Dictionary = {}) -> bool:
    var id := identity(actor)
    var p: Dictionary = registry().get(id,{})
    if p.is_empty() or str(actor.get("side","")) != "monster" or str(actor.get("tier","")) != "boss" or str(actor.get("species_id","")) != str(p["species"]):
        return false
    var old_once = recovery.get("pvf04_once",{})
    if not valid_once(old_once,p):
        return false
    actor["pvf04_version"] = 1
    actor["pvf04_id"] = id
    actor["pvf04_once"] = old_once.duplicate(true)
    actor["pvf04_ready"] = {}
    actor["pvf04_sequence"] = 0
    actor["pvf04_phase_pending"] = false
    var basic: Dictionary = p["basic"]
    actor["range"] = float(basic["range"])
    actor["basic_interval"] = float(basic["interval"])
    actor["basic_ratio"] = float(basic["ratio"])
    actor["basic_element"] = str(basic["element"])
    return true

static func valid_once(value, p: Dictionary) -> bool:
    if not value is Dictionary or value.size() > p.get("actions",{}).size():
        return false
    for key in value:
        var spec: Dictionary = p["actions"].get(str(key),{})
        if not bool(spec.get("once",false)) or not value[key] is bool or not bool(value[key]):
            return false
    return true

static func valid_actor(actor: Dictionary, now: float, max_time: float) -> bool:
    if not actor.has("pvf04_version") and not actor.has("pvf04_id"):
        return not actor.has("pvf04_once") and not actor.has("pvf04_ready")
    if not enabled(actor) or identity(actor) != str(actor["pvf04_id"]) or str(actor.get("side","")) != "monster" or str(actor.get("tier","")) != "boss":
        return false
    var p := definition(actor)
    if p.is_empty() or str(p["species"]) != str(actor.get("species_id","")) or not valid_once(actor.get("pvf04_once",{}),p):
        return false
    var basic: Dictionary = p["basic"]
    for key in ["range","basic_interval","basic_ratio"]:
        var source_key: String = "interval" if key == "basic_interval" else ("ratio" if key == "basic_ratio" else str(key))
        if not is_equal_approx(float(actor.get(key,-1.0)),float(basic[source_key])):
            return false
    if str(actor.get("basic_element","")) != str(basic["element"]):
        return false
    var ready = actor.get("pvf04_ready",{})
    if not ready is Dictionary or ready.size() > p["actions"].size() or int(actor.get("pvf04_sequence",-1)) < 0:
        return false
    for key in ready:
        if not p["actions"].has(str(key)) or not is_finite(float(ready[key])) or float(ready[key]) < 0.0 or float(ready[key]) > max_time+90.0:
            return false
    if not actor.get("pvf04_phase_pending",false) is bool:
        return false
    var stagger := float(actor.get("pvf04_stagger_until",-1.0))
    if not is_finite(stagger) or stagger < -1.0 or stagger > max_time+90.0:
        return false
    return now >= 0.0

static func observe_damage(battle, actor: Dictionary, before: float) -> void:
    if not enabled(actor) or float(actor["hp"]) <= 0.0 or float(actor["hp"]) >= before:
        return
    var p := definition(actor)
    var ratio := float(actor["hp"])/float(actor["max_hp"])
    if str(p["kind"]) == "named_boss":
        var phase := int(actor.get("v63_boss_phase",1))
        var limits: Array = p["phase_thresholds"]
        while phase < 3 and ratio <= float(limits[phase-1]):
            phase += 1
            actor["v63_boss_phase"] = phase
            # Existing recovery requires this monotonic latch; no new
            # summon actors are created by ECO01 actions.
            actor["v63_summoned_phase"] = phase
            battle._event("v63_boss_phase",{"boss_id":identity(actor),"actor_id":actor["id"],"phase":phase,"hp_ratio":ratio,"threshold":limits[phase-2]})
    else:
        for spec in p["actions"].values():
            if bool(spec.get("is_phase",false)) and not actor["pvf04_once"].has(str(spec["id"])) and ratio <= float(spec["threshold"]):
                actor["pvf04_phase_pending"] = true

static func foes(battle, caster: Dictionary, reach: float) -> Array:
    var result: Array = []
    var ids: Array = battle.actors.keys()
    ids.sort()
    for id in ids:
        var other: Dictionary = battle.actors[id]
        if float(other["hp"]) > 0.0 and str(other["side"]) != str(caster["side"]) and PVF._contact(battle,caster["position"],other["position"],reach):
            result.append(other)
    return result

static func allies(battle, caster: Dictionary, spec: Dictionary, injured: bool) -> Array:
    var result: Array = []
    var ids: Array = battle.actors.keys()
    ids.sort()
    for id in ids:
        var other: Dictionary = battle.actors[id]
        if str(other["id"]) == str(caster["id"]) or float(other["hp"]) <= 0.0 or str(other["side"]) != str(caster["side"]):
            continue
        if injured and float(other["hp"]) >= float(other["max_hp"]):
            continue
        if bool(spec.get("same_species",false)) and not ["hac_lang_vuong","hac_lang","thanh_lang","huyet_lang_dau_dan"].has(str(other.get("species_id",""))):
            continue
        if PVF._contact(battle,caster["position"],other["position"],float(spec["range"])):
            result.append(other)
    return result

static func has_cleanse(actor: Dictionary, now: float) -> bool:
    for key in ["root","silence","mark","shred","slow","weaken"]:
        if PVF.blocked(actor,key,now):
            return true
    if not actor.get("pvf01_dots",{}).is_empty():
        return true
    var statuses: Dictionary = actor.get("status_effects",{})
    return not statuses.get("v63_poison",[]).is_empty() or statuses.has("slow") or statuses.has("burn") or statuses.has("weaken")

static func select_target(battle, caster: Dictionary, spec: Dictionary, candidates: Array) -> Dictionary:
    var best: Dictionary = {}
    var best_score := -INF
    var origin: Vector2 = caster["position"]
    for row in candidates:
        var at: Vector2 = row["position"]
        var score := -origin.distance_to(at)
        if str(spec.get("target_policy","")) == "weakest":
            score = -float(row["hp"])/float(row["max_hp"])*100.0
        elif str(spec.get("target_policy","")) == "isolated":
            score = 0.0
            for other in candidates:
                if str(row["id"]) != str(other["id"]) and at.distance_to(other["position"]) <= 3.0:
                    score -= 1.0
        elif str(spec["shape"]) == "circle":
            score = 0.0
            for other in candidates:
                if at.distance_to(other["position"]) <= float(spec["extent"]):
                    score += 1.0
        if identity(caster) == "tmb.boss.xich_viem_lang_vuong" and PVF.status(row,"mark",battle.now,str(caster["id"])) > 0.0:
            score += 1000.0
        if score > best_score:
            best = row
            best_score = score
    return best

static func legal_target(battle, caster: Dictionary, spec: Dictionary) -> Dictionary:
    var kind := str(spec["shape"])
    var effect := str(spec["effect"])
    if kind in ["self","shield"]:
        if effect in ["heal_self","shield"] and float(caster["hp"]) >= float(caster["max_hp"])*0.85:
            return {}
        if effect == "cleanse" and not has_cleanse(caster,battle.now):
            return {}
        if effect == "shield" and battle.now < float(caster.get("v63_capacity_shield_until",-1.0)) and not bool(spec.get("is_phase",false)):
            return {}
        return caster
    if kind == "ally_heal":
        if allies(battle,caster,spec,true).is_empty() and not bool(spec.get("is_phase",false)):
            return {}
        return caster
    if kind == "pack_buff":
        return caster if not allies(battle,caster,spec,false).is_empty() else {}
    if effect == "heal_slow":
        return caster
    var candidates := foes(battle,caster,float(spec["range"]))
    if candidates.is_empty():
        return {}
    return caster if kind == "self_circle" else select_target(battle,caster,spec,candidates)

static func try_begin(battle, caster: Dictionary) -> bool:
    if not enabled(caster) or PVF.blocked(caster,"silence",battle.now) or battle.now < float(caster.get("pvf04_stagger_until",-1.0)) or battle.now < float(caster.get("next_skill",0.0)):
        return false
    var p := definition(caster)
    var phase := int(caster.get("v63_boss_phase",1))
    var ready: Dictionary = caster["pvf04_ready"]
    var chosen: Dictionary = {}
    var chosen_target: Dictionary = {}
    var priority := -INF
    var ids: Array = p["actions"].keys()
    ids.sort()
    for id in ids:
        var spec: Dictionary = p["actions"][id]
        if phase < int(spec["min_phase"]) or battle.now < float(ready.get(id,0.0)) or caster["pvf04_once"].has(id):
            continue
        if bool(spec.get("is_phase",false)) and not bool(caster.get("pvf04_phase_pending",false)):
            continue
        var target := legal_target(battle,caster,spec)
        if target.is_empty():
            continue
        var score := 100.0*float(spec["min_phase"])+float(spec["ratio"])
        if bool(spec.get("is_phase",false)):
            score += 10000.0
        if str(spec["effect"]) in ["shield","heal_self","cleanse","heal_allies","attack_buff"]:
            score += 10.0
        if str(spec["effect"]) == "heal_loss" and float(caster["hp"]) < float(caster["max_hp"])*0.8:
            score += 3.0
        if score > priority:
            chosen = spec
            chosen_target = target
            priority = score
    if chosen.is_empty():
        return false
    return begin_action(battle,caster,chosen_target,chosen)

static func begin_action(battle, caster: Dictionary, target: Dictionary, spec: Dictionary) -> bool:
    var origin: Vector2 = caster["position"]
    var aim: Vector2 = target["position"]
    var direction := (aim-origin).normalized()
    if direction == Vector2.ZERO:
        direction = Vector2.RIGHT
    var seq := int(caster["pvf04_sequence"])+1
    caster["pvf04_sequence"] = seq
    var cast_id := "%s/%s/pvf04/%d" % [battle.encounter_id,str(caster["id"]),seq]
    var protected := int(spec.get("break_points",0)) > 0
    var windup := float(spec["windup"])
    if not protected:
        windup /= maxf(0.1,1.0+float(caster["stats"].get("cast_speed",0.0)))
    windup = maxf(battle.STEP_SECONDS,windup)
    var first: float = battle.now+windup
    var directions: Array = []
    var centers: Array = []
    var offsets: Array = spec["offsets"]
    var candidates := foes(battle,caster,float(spec["range"]))
    for i in range(offsets.size()):
        var angles: Array = spec.get("angles",[])
        var heading := direction.rotated(deg_to_rad(float(angles[i]))) if i < angles.size() else direction
        directions.append(heading)
        var center := aim
        if str(spec.get("centers","")) == "distinct" and i > 0:
            var chosen := false
            for row in candidates:
                var at: Vector2 = row["position"]
                if not centers.has(at):
                    center = at
                    chosen = true
                    break
            if not chosen:
                var side := Vector2(-direction.y,direction.x)*(float(spec["extent"])*0.75)*(1.0 if i%2 == 1 else -1.0)
                var alternate := aim+side
                if PVF._contact(battle,origin,alternate,float(spec["range"])):
                    center = alternate
        centers.append(center)
        battle._event("telegraph",{"caster":caster["id"],"boss_id":identity(caster),"skill":spec["id"],"skill_id":spec["id"],"cast_id":cast_id,"shape":spec["shape"],"center":center,"origin":origin,"direction":heading,"radius":float(spec["extent"]),"extent":float(spec["extent"]),"width":float(spec["width"]),"release_at":first+float(offsets[i]),"packet":i+1})
    if bool(spec.get("decoy",false)):
        var false_center := aim+Vector2(-direction.y,direction.x)*2.5
        if battle.is_world_position_allowed(false_center):
            battle._event("boss_decoy",{"caster":caster["id"],"skill_id":spec["id"],"cast_id":cast_id,"center":false_center,"radius":spec["extent"],"no_hit":true})
    if float(spec.get("visual_mark",0.0)) > 0.0:
        battle._event("boss_target_mark",{"caster":caster["id"],"target":target["id"],"skill_id":spec["id"],"cast_id":cast_id,"until":battle.now+float(spec["visual_mark"])})
    if bool(spec.get("once",false)):
        caster["pvf04_once"][str(spec["id"])] = true
    if bool(spec.get("is_phase",false)):
        caster["pvf04_phase_pending"] = false
        battle._event("r24_leader_phase",{"actor_id":caster["id"],"skill_id":spec["id"],"name":spec["name"],"cast_id":cast_id,"threshold":spec["threshold"],"release_at":first})
    var cast := {"pvf04_cast":true,"caster":str(caster["id"]),"target_id":str(target["id"]),"skill_id":str(spec["id"]),"cast_id":cast_id,"center":aim,
        "origin":origin,"directions":directions,"centers":centers,"first":first,"ready":first,"packet":0,"effect_targets":{},"break_roots":{},"break_score":0,"cancelled":false}
    battle.pending_casts.append(cast)
    if protected:
        battle._event("boss_break_window",{"caster":caster["id"],"skill_id":spec["id"],"cast_id":cast_id,"points":spec["break_points"],"until":first})
    return true

# Accept only actual native status/interrupt events, one cast root per
# protected window. Never turn ordinary HP damage/DoT into break points.
static func observe_control(battle, kind: String, payload: Dictionary) -> void:
    if kind != "status_applied" and kind != "skill_interrupt" and kind != "v63_skill_interrupt":
        return
    var target: Dictionary = battle.actors.get(str(payload.get("target",payload.get("target_id",""))),{})
    if not enabled(target):
        return
    var source: Dictionary = battle.actors.get(str(payload.get("caster",payload.get("attacker",""))),{})
    if source.is_empty() or str(source["side"]) == str(target["side"]):
        return
    var status := str(payload.get("status",""))
    var interrupt := kind != "status_applied"
    var points := 35 if interrupt else (25 if status in ["root","stun","freeze","silence"] else (10 if status == "slow" else 0))
    if points <= 0:
        return
    for cast in battle.pending_casts:
        if not bool(cast.get("pvf04_cast",false)) or str(cast["caster"]) != str(target["id"]) or int(cast["packet"]) != 0 or battle.now > float(cast["first"]) or bool(cast.get("cancelled",false)):
            continue
        var spec: Dictionary = definition(target)["actions"].get(str(cast["skill_id"]),{})
        var need := int(spec.get("break_points",0))
        if need == 0:
            if interrupt or status in ["stun","freeze"]:
                cast["cancelled"] = true
            continue
        var root := str(payload.get("cast_id",""))
        # Same root contributes the strongest actually landed category,
        # never one point award per child or repeated status.
        var previous := int(cast["break_roots"].get(root,0))
        if root.is_empty() or points <= previous:
            continue
        cast["break_roots"][root] = points
        cast["break_score"] = int(cast["break_score"])+points-previous
        battle._event("boss_break_progress",{"caster":target["id"],"cast_id":cast["cast_id"],"skill_id":spec["id"],"points":cast["break_score"],"required":need})
        if int(cast["break_score"]) >= need:
            cast["cancelled"] = true
            target["pvf04_stagger_until"] = battle.now+2.0
            battle._event("boss_break",{"caster":target["id"],"cast_id":cast["cast_id"],"skill_id":spec["id"],"stagger_until":target["pvf04_stagger_until"]})

static func valid_cast(battle, caster: Dictionary, cast: Dictionary) -> bool:
    if not enabled(caster) or not bool(cast.get("pvf04_cast",false)):
        return false
    var spec: Dictionary = definition(caster)["actions"].get(str(cast.get("skill_id","")),{})
    if spec.is_empty() or not battle.actors.has(str(cast.get("target_id",""))) or str(cast.get("cast_id","")).is_empty():
        return false
    if not cast.get("origin") is Vector2 or not battle.is_world_position_allowed(cast["origin"]):
        return false
    var centers = cast.get("centers")
    var dirs = cast.get("directions")
    var count: int = spec["offsets"].size()
    if not centers is Array or not dirs is Array or centers.size() != count or dirs.size() != count:
        return false
    for i in range(count):
        if not centers[i] is Vector2 or not battle.is_world_position_allowed(centers[i]) or not dirs[i] is Vector2 or not is_equal_approx((dirs[i] as Vector2).length(),1.0):
            return false
    var index := int(cast.get("packet",-1))
    var first := float(cast.get("first",-1.0))
    if index < 0 or index >= count or not is_finite(first) or first < 0.0 or not cast.get("cancelled",false) is bool:
        return false
    if bool(spec.get("once",false)) and not caster["pvf04_once"].has(str(spec["id"])):
        return false
    var roots = cast.get("break_roots",{})
    var effects = cast.get("effect_targets",{})
    if not roots is Dictionary or roots.size() > 70 or not effects is Dictionary or effects.size() > 76:
        return false
    var score := 0
    for key in roots:
        if str(key).is_empty() or int(roots[key]) not in [10,25,35]:
            return false
        score += int(roots[key])
    if score != int(cast.get("break_score",-1)):
        return false
    if bool(cast.get("flight",false)):
        if str(spec["shape"]) != "projectile" or index != 0:
            return false
        for key in ["flight_origin","flight_aim","flight_pos"]:
            if not cast.get(key) is Vector2 or not battle.is_world_position_allowed(cast[key]):
                return false
        var distance: float = (cast["flight_origin"] as Vector2).distance_to(cast["flight_aim"])
        var traveled := float(cast.get("flight_traveled",-1.0))
        if not is_finite(traveled) or traveled < 0.0 or traveled > distance or distance > float(spec["range"])+0.00001:
            return false
        var expected: Vector2 = (cast["flight_origin"] as Vector2).lerp(cast["flight_aim"],traveled/distance) if distance > 0.000001 else cast["flight_origin"]
        return expected.is_equal_approx(cast["flight_pos"]) and float(cast["ready"]) <= battle.now+battle.STEP_SECONDS+0.00001
    return is_equal_approx(float(cast["ready"]),first+float(spec["offsets"][index]))

static func shield(battle, caster: Dictionary, cast: Dictionary, spec: Dictionary, ratio: float, duration: float) -> void:
    var old := float(caster.get("v63_capacity_shield_remaining",0.0)) if battle.now < float(caster.get("v63_capacity_shield_until",-1.0)) else 0.0
    caster["v63_capacity_shield_remaining"] = maxf(old,float(caster["max_hp"])*ratio)
    caster["v63_capacity_shield_until"] = battle.now+duration
    caster["v63_capacity_shield_skill_id"] = str(spec["id"])
    caster["v63_capacity_shield_origin_cast_id"] = str(cast["cast_id"])
    caster["v63_capacity_shield_origin_caster_id"] = str(caster["id"])
    caster["v63_capacity_shield_absorption_sequence"] = 0
    caster["v63_capacity_shield_caster_position_at_cast"] = caster["position"]
    battle._event("status_applied",{"caster":caster["id"],"target":caster["id"],"skill_id":spec["id"],"cast_id":cast["cast_id"],"status":"capacity_shield","until":caster["v63_capacity_shield_until"],"capacity":caster["v63_capacity_shield_remaining"]})

static func heal(battle, caster: Dictionary, target: Dictionary, spec: Dictionary, amount: float) -> void:
    if float(target["hp"]) <= 0.0:
        return
    amount = minf(amount,float(target["max_hp"])-float(target["hp"]))
    if amount > 0.0:
        target["hp"] = float(target["hp"])+amount
        battle._sync_linked_hp(target)
        battle._event("heal",{"caster":caster["id"],"target":target["id"],"skill_id":spec["id"],"amount":amount})

static func cleanse(battle, caster: Dictionary, spec: Dictionary) -> void:
    var remaining := int(spec["amount"])
    var effects: Dictionary = caster.get("pvf01_effects",{})
    var dots: Dictionary = caster.get("pvf01_dots",{})
    var native: Dictionary = caster.get("status_effects",{})
    for key in ["root","silence","poison","burn","mark","shred","slow","weaken"]:
        if remaining <= 0:
            break
        if effects.has(key) and PVF.blocked(caster,key,battle.now):
            effects.erase(key)
            remaining -= 1
        elif key in ["poison","burn"]:
            var ids: Array = dots.keys()
            ids.sort()
            for id in ids:
                if remaining > 0 and str(dots[id]["family"]) == key:
                    dots.erase(id)
                    remaining -= 1
            if key == "poison" and remaining > 0:
                var poison: Array = native.get("v63_poison",[])
                while remaining > 0 and not poison.is_empty():
                    poison.pop_front()
                    remaining -= 1
                if poison.is_empty():
                    native.erase("v63_poison")
                else:
                    native["v63_poison"] = poison
        if remaining > 0 and key in ["slow","burn","weaken"] and native.has(key):
            native.erase(key)
            remaining -= 1
    caster["pvf01_effects"] = effects
    caster["pvf01_dots"] = dots
    caster["status_effects"] = native
    battle._event("cleanse",{"caster":caster["id"],"target":caster["id"],"skill_id":spec["id"],"removed":int(spec["amount"])-remaining})

static func impact(battle, caster: Dictionary, cast: Dictionary, spec: Dictionary, targets: Array) -> void:
    var effect := str(spec["effect"])
    var loss_sum := 0.0
    var packet := int(cast["packet"])
    var packet_id := str(cast["cast_id"])+"/p"+str(packet)
    var ratio := float(spec["ratio"])/float(spec["offsets"].size())
    var elements: Array = spec.get("elements",[])
    var element := str(elements[packet]) if packet < elements.size() else str(spec["element"])
    var payload := spec.duplicate(true)
    payload["element"] = element
    payload["pvf04_root"] = str(cast["cast_id"])
    var realm := int(definition(caster)["realm"])
    payload["pvf04_tier"] = "human" if realm <= 10 else ("immortal" if realm <= 20 else "divine")
    for target in targets:
        if float(caster["hp"]) <= 0.0 or float(target["hp"]) <= 0.0 or str(target["side"]) == str(caster["side"]):
            continue
        var damage_kind := "v63_skill" if not str(caster.get("v63_boss_id","")).is_empty() else "learned_skill"
        var loss: float = battle._deal_direct(caster,target,ratio,damage_kind,effect!="heal_loss",element,true,str(spec["id"]),{"cast_id":str(cast["cast_id"]),"event_id":packet_id+"/hit/"+str(target["id"]),"pvf01_penetration":float(spec["amount"]) if effect == "pen" else 0.0})
        loss_sum += loss
        if loss <= 0.0:
            continue
        battle._event("skill_hit",{"caster":caster["id"],"target":target["id"],"skill_id":spec["id"],"cast_id":cast["cast_id"],"packet":packet+1,"damage":loss,"element":element})
        if float(target["hp"]) <= 0.0:
            continue
        if bool(spec.get("effect_once",false)):
            if cast["effect_targets"].has(str(target["id"])):
                continue
            cast["effect_targets"][str(target["id"])] = true
        if effect == "push":
            if PVF.roll_effect(battle,caster,target,payload,"knockback"):
                PVF.displace(battle,target,(target["position"] as Vector2)-(caster["position"] as Vector2),float(spec["amount"]))
        elif effect in ["poison","burn"]:
            PVF.apply_dot(battle,caster,target,payload,effect)
        elif effect in ["mark","shred","slow","root","stun","silence"]:
            var adjusted := payload.duplicate(true)
            if bool(target.get("r24_earned_practice",false)) and effect in ["slow","root","stun","silence"]:
                adjusted["duration"] = float(payload["duration"])*clampf(1.0+R24EarnedGear.status_context_bonus(target,caster,"control_duration",effect,element,true,str(payload["pvf04_tier"])),0.25,1.0)
            PVF.apply_effect(battle,caster,target,adjusted,effect)
            # Preserve the existing earned Immortal seal contract; only when
            # this exact named mark actually lands. No extra RNG or charge.
            if str(spec["id"]) == "tmb.bossskill.loi_nguc_tien_tuong.immortal_2" and bool(target.get("r24_earned_practice",false)) and PVF.status(target,"mark",battle.now,str(caster["id"])) > 0.0:
                var seal_factor := clampf(1.0+R24EarnedGear.status_context_bonus(target,caster,"control_duration","seal","lightning",true,"immortal"),0.25,1.0)
                var seal_until: float = battle.now+float(spec["duration"])*seal_factor
                if seal_until > float(target.get("next_skill",0.0)):
                    target["next_skill"] = seal_until
                    battle._event("r24_seal_applied",{"caster":caster["id"],"target":target["id"],"skill_id":spec["id"],"cast_id":cast["cast_id"],"tier":"immortal","until":seal_until})
        if float(spec.get("extra_mark",0.0)) > 0.0:
            payload["amount"] = spec["extra_mark"]
            payload["chance"] = spec["extra_mark_chance"]
            payload["duration"] = spec["extra_mark_duration"]
            PVF.apply_effect(battle,caster,target,payload,"mark")
    if effect == "heal_loss" and loss_sum > 0.0:
        heal(battle,caster,caster,spec,minf(loss_sum*float(spec["amount"]),float(caster["max_hp"])*float(spec["heal_cap"])))

static func release_packet(battle, caster: Dictionary, cast: Dictionary, spec: Dictionary) -> void:
    var effect := str(spec["effect"])
    var shape := str(spec["shape"])
    if effect == "shield":
        shield(battle,caster,cast,spec,float(spec["amount"]),float(spec["duration"]))
        return
    if effect == "heal_self":
        heal(battle,caster,caster,spec,float(caster["max_hp"])*float(spec["amount"]))
        return
    if effect == "cleanse":
        cleanse(battle,caster,spec)
        return
    if shape == "ally_heal":
        var rows := allies(battle,caster,spec,true)
        var total := 0.0
        for ally in rows:
            total += minf(float(ally["max_hp"])*float(spec["amount"]),float(ally["max_hp"])-float(ally["hp"]))
        var scale := minf(1.0,float(caster["max_hp"])*float(spec["heal_cap"])/maxf(0.000001,total))
        for ally in rows:
            heal(battle,caster,ally,spec,minf(float(ally["max_hp"])*float(spec["amount"]),float(ally["max_hp"])-float(ally["hp"]))*scale)
        if float(spec.get("shield",0.0)) > 0.0:
            shield(battle,caster,cast,spec,float(spec["shield"]),float(spec["shield_duration"]))
        return
    if shape == "pack_buff":
        for ally in allies(battle,caster,spec,false):
            PVF.apply_effect(battle,caster,ally,spec,"attack_buff")
        return
    var packet := int(cast["packet"])
    var origin: Vector2 = cast["origin"]
    var center: Vector2 = cast["centers"][packet]
    var direction: Vector2 = cast["directions"][packet]
    var geometry := {"origin":origin,"center":center,"direction":direction,"target_id":cast["target_id"]}
    var targets: Array = []
    if shape == "dash_single":
        var target: Dictionary = battle.actors.get(str(cast["target_id"]),{})
        if target.is_empty() or float(target["hp"]) <= 0.0 or PVF.blocked(caster,"root",battle.now) or not PVF._contact(battle,caster["position"],target["position"],float(spec["range"])):
            return
        var delta: Vector2 = (target["position"] as Vector2)-(caster["position"] as Vector2)
        var reach := float(caster["range"])
        PVF.displace(battle,caster,delta,minf(float(spec["extent"]),maxf(0.0,delta.length()-reach*0.8)))
        if PVF._contact(battle,caster["position"],target["position"],reach):
            targets.append(target)
    else:
        var actual := spec.duplicate(true)
        if shape == "self_circle":
            actual["shape"] = "circle"
            geometry["center"] = origin
        targets = PVF._targets(battle,caster,geometry,actual)
    if effect == "heal_slow":
        heal(battle,caster,caster,spec,float(caster["max_hp"])*float(spec["amount"]))
        var pulse := spec.duplicate(true)
        pulse["amount"] = float(spec["pulse_slow"])
        for target in targets:
            PVF.apply_effect(battle,caster,target,pulse,"slow")
        return
    impact(battle,caster,cast,spec,targets)

static func launch(battle, caster: Dictionary, cast: Dictionary, spec: Dictionary) -> bool:
    var target: Dictionary = battle.actors.get(str(cast["target_id"]),{})
    var origin: Vector2 = caster["position"]
    if target.is_empty() or float(target["hp"]) <= 0.0 or not PVF._contact(battle,origin,target["position"],float(spec["range"])):
        battle._event("projectile_miss",{"caster":caster["id"],"skill_id":spec["id"],"cast_id":cast["cast_id"],"reason":"target_unavailable"})
        return false
    cast["flight"] = true
    cast["flight_origin"] = origin
    cast["flight_aim"] = target["position"]
    cast["flight_pos"] = origin
    cast["flight_traveled"] = 0.0
    cast["ready"] = battle.now+battle.STEP_SECONDS
    battle._event("projectile_launch",{"caster":caster["id"],"target":target["id"],"skill_id":spec["id"],"cast_id":cast["cast_id"],"position":origin,"target_position":target["position"],"element":spec["element"],"projectile_speed":spec["projectile_speed"]})
    return true

static func advance_flight(battle, caster: Dictionary, cast: Dictionary, spec: Dictionary) -> bool:
    var target: Dictionary = battle.actors.get(str(cast["target_id"]),{})
    if target.is_empty() or float(target["hp"]) <= 0.0:
        return false
    var origin: Vector2 = cast["flight_origin"]
    var aim: Vector2 = cast["flight_aim"]
    var distance := origin.distance_to(aim)
    var start := float(cast["flight_traveled"])
    var finish := minf(distance,start+float(spec["projectile_speed"])*battle.STEP_SECONDS)
    var count := maxi(1,ceili((finish-start)/0.125))
    var at: Vector2 = cast["flight_pos"]
    for i in range(1,count+1):
        var progress := lerpf(start,finish,float(i)/float(count))
        var next := origin.lerp(aim,progress/distance) if distance > 0.000001 else origin
        if not PVF.clear_segment(battle,at,next):
            battle._event("projectile_miss",{"caster":caster["id"],"skill_id":spec["id"],"cast_id":cast["cast_id"],"position":at,"reason":"terrain"})
            return false
        at = next
        if at.distance_to(target["position"]) <= 0.35 and PVF.clear_segment(battle,at,target["position"]):
            battle._event("projectile_impact",{"caster":caster["id"],"target":target["id"],"skill_id":spec["id"],"cast_id":cast["cast_id"],"position":at,"element":spec["element"]})
            impact(battle,caster,cast,spec,[target])
            return false
    if finish >= distance-0.000001:
        battle._event("projectile_miss",{"caster":caster["id"],"skill_id":spec["id"],"cast_id":cast["cast_id"],"position":at,"reason":"target_left_trajectory"})
        return false
    cast["flight_pos"] = at
    cast["flight_traveled"] = finish
    cast["ready"] = battle.now+battle.STEP_SECONDS
    battle._event("projectile_step",{"caster":caster["id"],"skill_id":spec["id"],"cast_id":cast["cast_id"],"position":at,"element":spec["element"]})
    return true

static func advance(battle, cast: Dictionary) -> bool:
    var caster: Dictionary = battle.actors.get(str(cast["caster"]),{})
    if not enabled(caster) or float(caster["hp"]) <= 0.0:
        return false
    var spec: Dictionary = definition(caster)["actions"].get(str(cast["skill_id"]),{})
    if spec.is_empty():
        return false
    if bool(cast.get("cancelled",false)) or (int(spec.get("break_points",0)) == 0 and PVF.blocked(caster,"stun",battle.now) and not bool(cast.get("flight",false))):
        caster["pvf04_ready"][str(spec["id"])] = battle.now+float(spec["cooldown"])
        caster["pvf01_recover_until"] = battle.now+float(spec["recovery"])
        battle._event("skill_cancel",{"caster":caster["id"],"skill_id":spec["id"],"cast_id":cast["cast_id"],"reason":"pvf04_interrupt"})
        return false
    if battle.now+0.000001 < float(cast["ready"]):
        return true
    if bool(cast.get("flight",false)):
        if advance_flight(battle,caster,cast,spec):
            return true
        caster["pvf01_recover_until"] = battle.now+float(spec["recovery"])
        return false
    var index := int(cast["packet"])
    if index == 0:
        caster["pvf04_ready"][str(spec["id"])] = battle.now+float(spec["cooldown"])/maxf(0.1,1.0+float(caster["stats"].get("cooldown_recovery",0.0)))
    battle._event("skill_release",{"caster":caster["id"],"target":cast["target_id"],"skill_id":spec["id"],"cast_id":cast["cast_id"],"center":cast["centers"][index],"packet":index+1,"shape":spec["shape"],"release_at":battle.now})
    if str(spec["shape"]) == "projectile":
        if launch(battle,caster,cast,spec):
            return true
    else:
        release_packet(battle,caster,cast,spec)
    index += 1
    if index < spec["offsets"].size():
        cast["packet"] = index
        cast["ready"] = float(cast["first"])+float(spec["offsets"][index])
        return true
    caster["pvf01_recover_until"] = battle.now+float(spec["recovery"])
    return false
