class_name R24LocalLeaderCombat
extends RefCounted

# R3.14 finite local leaders only. Existing battle owns damage and receipts.
static func definition(actor: Dictionary) -> Dictionary:
    var id := str(actor.get("r24_local_leader_id",""))
    if id.is_empty() or str(actor.get("side","")) != "monster" or str(actor.get("tier","")) != "boss":
        return {}
    var row := HuntingMapV2.local_leader(id.get_slice("/",0))
    if str(row.get("id","")) != id or str(row.get("species_id","")) != str(actor.get("species_id","")):
        return {}
    return row

static func phase_bonus(actor: Dictionary, channel: String, now: float) -> float:
    if now >= float(actor.get("r24_leader_phase_until",-1.0)):
        return 0.0
    var row := definition(actor)
    var modifier: Dictionary = row.get("phase_modifier",{})
    return float(modifier.get("value",0.0)) if str(modifier.get("channel","")) == channel else 0.0

static func try_begin(battle: MapBattleV2, actor: Dictionary, target: Dictionary) -> bool:
    if battle.world_mode or target.is_empty() or float(actor.get("hp",0.0)) <= 0.0:
        return false
    var row := definition(actor)
    if row.is_empty():
        return false
    var origin: Vector2 = actor["position"]
    var center: Vector2 = target["position"]
    var phase: Dictionary = row.get("phase_modifier",{})
    if not phase.is_empty() and not bool(actor.get("r24_leader_phase_spent",false)) and float(actor["hp"])/float(actor["max_hp"]) <= float(row["phase_threshold"]):
        actor["r24_leader_phase_spent"] = true
        var delay := float(phase["telegraph_seconds"])
        battle.pending_casts.append({"caster":str(actor["id"]),"center":origin,"ready":battle.now+delay,"radius":0.0,"ratio":0.0,"maximum":0,"r24_leader_action":"phase"})
        battle._event("telegraph",{"caster":str(actor["id"]),"center":origin,"radius":0.0,"release_at":battle.now+delay,"skill":"r24_local_leader_phase"})
        return true
    var skill: Dictionary = row.get("control_signature",{})
    if skill.is_empty() or battle.now < float(actor["next_skill"]) or origin.distance_to(center) > float(skill["range"]):
        return false
    var delay := float(skill["cast_seconds"])
    var shape := str(skill["shape"])
    # D16 lacks angle/width/radius: use 90-degree cone, 0.8-cell half-width
    # line, and existing boss circle radius 2.8. Save fixed origin/aim.
    var radius := 2.8 if shape == "circle" else float(skill["range"])
    battle.pending_casts.append({"caster":str(actor["id"]),"center":center,"ready":battle.now+delay,
        "radius":radius,"ratio":float(skill["damage_ratio"]),"maximum":int(skill["target_limit"]),
        "r24_leader_action":"control","origin_x":origin.x,"origin_y":origin.y})
    actor["next_skill"] = battle.now+float(skill["cooldown_seconds"])
    battle._event("telegraph",{"caster":str(actor["id"]),"center":center,"radius":radius,"release_at":battle.now+delay,"skill":str(skill["id"]),"shape":shape})
    return true

static func control_chance(caster: Dictionary, target: Dictionary, tier: String, now: float) -> Dictionary:
    var defense: Dictionary = target.get("stats",{}).duplicate(true)
    var attack: Dictionary = caster.get("stats",{})
    var before := CombatStatsV2.ordinary_status_chance(1.0,attack,defense)
    var phu: Dictionary = {}
    var imprint: Dictionary = {}
    if bool(target.get("r24_earned_practice",false)):
        imprint = R24EarnedGear.ready_chanvan(target,"design.chanvan.05",now)
        if not imprint.is_empty() and str(imprint.get("effect_tier","")) == tier:
            defense["effect_resistance"] = float(defense.get("effect_resistance",0.0))+0.12
        else:
            imprint = {}
        phu = R24EarnedGear.ready_talisman(target,"design.phu.05",now)
        if not phu.is_empty() and str(phu.get("effect_tier","")) == tier:
            var before_phu := CombatStatsV2.ordinary_status_chance(1.0,attack,defense)
            defense["effect_resistance"] = float(defense.get("effect_resistance",0.0))+0.10
            if is_equal_approx(before_phu,CombatStatsV2.ordinary_status_chance(1.0,attack,defense)):
                phu = {}
        else:
            phu = {}
    var chance := CombatStatsV2.ordinary_status_chance(1.0,attack,defense)
    if is_equal_approx(before,chance):
        phu = {}
        imprint = {}
    return {"chance":chance,"base_chance":before,"phu":phu,"chanvan":imprint}

static func _matches(point: Vector2, origin: Vector2, aim: Vector2, shape: String, reach: float) -> bool:
    var delta := point-origin
    var direction := (aim-origin).normalized()
    if shape == "circle":
        return delta.length() <= reach+2.8 and point.distance_to(aim) <= 2.8
    if direction.is_zero_approx() or delta.length() > reach:
        return false
    if shape == "cone":
        return delta.is_zero_approx() or delta.normalized().dot(direction) >= 0.70710678
    if shape == "charge_line":
        return delta.dot(direction) >= 0.0 and absf(delta.cross(direction)) <= 0.8
    return false

static func release(battle: MapBattleV2, cast: Dictionary, caster: Dictionary) -> void:
    if battle.world_mode or float(caster.get("hp",0.0)) <= 0.0:
        return
    var row := definition(caster)
    if row.is_empty():
        return
    if str(cast.get("r24_leader_action","")) == "phase":
        if not bool(caster.get("r24_leader_phase_spent",false)) or caster.has("r24_leader_phase_until"):
            return
        var phase: Dictionary = row.get("phase_modifier",{})
        caster["r24_leader_phase_until"] = battle.now+float(phase["duration_seconds"])
        battle._event("r24_leader_phase",{"actor_id":str(caster["id"]),"channel":str(phase["channel"]),"value":float(phase["value"]),"until":caster["r24_leader_phase_until"]})
        return
    if str(cast.get("r24_leader_action","")) != "control":
        return
    var skill: Dictionary = row.get("control_signature",{})
    if skill.is_empty():
        return
    var origin := Vector2(float(cast.get("origin_x",INF)),float(cast.get("origin_y",INF)))
    var aim: Vector2 = cast["center"]
    if not battle.is_world_position_allowed(origin) or origin.distance_to(aim) > float(skill["range"])+0.001:
        return
    var ids: Array = battle.actors.keys()
    ids.sort()
    var candidates: Array = []
    for raw_id in ids:
        var target: Dictionary = battle.actors[raw_id]
        if str(target.get("side","")) != "disciple" or float(target.get("hp",0.0)) <= 0.0 or bool(target.get("is_v63_summon",false)):
            continue
        if _matches(target["position"],origin,aim,str(skill["shape"]),float(skill["range"])):
            candidates.append(target)
    candidates.sort_custom(func(a,b):
        var da: float = (a["position"] as Vector2).distance_squared_to(aim)
        var db: float = (b["position"] as Vector2).distance_squared_to(aim)
        return str(a["id"]) < str(b["id"]) if is_equal_approx(da,db) else da < db)
    var realm := int(row["realm"])
    var tier := "human" if realm <= 10 else ("immortal" if realm <= 20 else "divine")
    var effect: Dictionary = skill["effect"]
    for i in range(mini(candidates.size(),int(skill["target_limit"]))):
        var target: Dictionary = candidates[i]
        var damage := battle._deal_direct(caster,target,float(skill["damage_ratio"]),"area_slam",false,str(skill["element"]),false)
        if damage <= 0.0 or float(target["hp"]) <= 0.0:
            continue
        var status := str(effect["id"])
        var until := battle.now+float(effect["duration_seconds"])
        var lock_key := "r24_leader_slow_until" if status == "slow" else "r24_leader_action_lock_until"
        var displacement := Vector2.ZERO
        if status == "knockback":
            var pos: Vector2 = target["position"]
            displacement = battle._keep_inside(pos+(pos-origin).normalized()*float(effect["magnitude"]))-pos
        if until <= float(target.get(lock_key,-1.0)) and displacement.is_zero_approx():
            continue
        var plan := control_chance(caster,target,tier,battle.now)
        var phu: Dictionary = plan["phu"]
        if not phu.is_empty() and R24EarnedGear.commit_talisman(target,phu,battle.now):
            battle._event("r24_talisman_used",{"actor_id":str(target["id"]),"item_id":str(phu["item_id"]),"variant":str(phu["variant"])})
        var imprint: Dictionary = plan["chanvan"]
        if not imprint.is_empty():
            R24EarnedGear.commit_chanvan(target,imprint,battle.now)
        var chance := float(plan["chance"])
        var passed := chance >= 1.0 or (chance > 0.0 and battle.rng.chance(chance))
        battle._event("r24_status_check",{"caster":str(caster["id"]),"target":str(target["id"]),"skill_id":str(skill["id"]),"status":status,"chance":chance,"base_chance":float(plan["base_chance"]),"passed":passed})
        if not passed:
            continue
        target[lock_key] = maxf(float(target.get(lock_key,-1.0)),until)
        if status == "knockback" and not displacement.is_zero_approx():
            target["position"] = (target["position"] as Vector2)+displacement
            battle._event("move",{"actor_id":str(target["id"]),"position":target["position"]})
        battle._event("r24_leader_control",{"caster":str(caster["id"]),"target":str(target["id"]),"skill_id":str(skill["id"]),"status":status,"until":until})
