extends RefCounted
# PVF05: read the existing authoritative pending-cast lane. No new clock,
# RNG, hit settlement, stats, reward, or saved fields.
const RANKED = preload("res://src/simulation/combat/pve_ranked_actions_v1.gd")
const AREA_SHAPES := ["circle","line","cone","self_circle"]
const MARGIN := 0.12

static func packets(battle) -> Array[Dictionary]:
    var rows: Array[Dictionary] = []
    if battle == null:
        return rows
    for raw in battle.pending_casts:
        var cast: Dictionary = raw
        var ranked := bool(cast.get("pvf04_cast",false))
        if (not ranked and not bool(cast.get("pvf01_signature",false))) or bool(cast.get("cancelled",false)):
            continue
        var caster: Dictionary = battle.actors.get(str(cast.get("caster","")),{})
        if caster.is_empty() or str(caster.get("side","")) != "monster" or float(caster.get("hp",0.0)) <= 0.0:
            continue
        var spec: Dictionary = RANKED.definition(caster).get("actions",{}).get(str(cast.get("skill_id","")),{}) if ranked else caster.get("pvf01_life",{}).get("signature",{})
        if spec.is_empty():
            continue
        var index := int(cast.get("packet",0))
        var offsets: Array = spec.get("offsets",[0.0]) if ranked else [0.0]
        if bool(cast.get("flight",false)) or bool(cast.get("pvf03_flight",false)):
            var at: Vector2 = cast["flight_pos"]
            var aim: Vector2 = cast["flight_aim"]
            rows.append({"ranked":ranked,"caster":str(caster["id"]),"cast_id":str(cast["cast_id"]),"name":str(spec.get("name",spec["id"])),"shape":"flight","origin":at,"center":aim,"direction":(aim-at).normalized(),"extent":0.35,"width":0.7,"target_id":str(cast["target_id"]),"release_at":float(battle.now)+at.distance_to(aim)/maxf(0.01,float(spec.get("projectile_speed",1.0))),"packet":index+1,"total":offsets.size(),"primary":true,"break_required":0,"break_score":0,"element":str(spec.get("element","neutral"))})
            continue
        for i in range(index,offsets.size()):
            var origin: Vector2 = cast["origin"]
            var center: Vector2 = cast["centers"][i] if ranked else cast["center"]
            var direction: Vector2 = cast["directions"][i] if ranked else cast["direction"]
            var shape := str(spec["shape"])
            if shape == "self_circle":
                center = origin
            elif shape in ["single","dash_single","projectile"]:
                var target: Dictionary = battle.actors.get(str(cast.get("target_id","")),{})
                center = target.get("position",center)
            elif shape in ["self","shield","guard","ally_heal","pack_buff"]:
                center = caster["position"]
            var release_at := float(cast["first"])+float(offsets[i]) if ranked else float(cast["ready"])
            if release_at+0.000001 < float(battle.now):
                continue
            rows.append({"ranked":ranked,"caster":str(caster["id"]),"cast_id":str(cast["cast_id"]),"name":str(spec.get("name",spec["id"])),"shape":shape,"origin":origin,"center":center,"direction":direction,"extent":float(spec["extent"]),"width":float(spec["width"]),"target_id":str(cast.get("target_id","")),"release_at":release_at,"packet":i+1,"total":offsets.size(),"primary":i==index,"break_required":int(spec.get("break_points",0)) if i==0 and index==0 else 0,"break_score":int(cast.get("break_score",0)),"element":str(spec.get("element","neutral"))})
    rows.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
        if float(a["release_at"]) != float(b["release_at"]):
            return float(a["release_at"]) < float(b["release_at"])
        if str(a["cast_id"]) != str(b["cast_id"]):
            return str(a["cast_id"]) < str(b["cast_id"])
        return int(a["packet"]) < int(b["packet"]))
    return rows

# Match the finite hit geometry in Foundation._targets. Targeted strikes
# are not areas; flight avoidance applies only to the original target.
static func clearance(row: Dictionary, at: Vector2, actor_id: String = "") -> float:
    var shape := str(row["shape"])
    var origin: Vector2 = row["origin"]
    var center: Vector2 = row["center"]
    var delta := at-origin
    var direction: Vector2 = row["direction"]
    var extent := float(row["extent"])
    var width := float(row["width"])
    if shape in ["circle","self_circle"]:
        return at.distance_to(center)-extent
    if shape == "line":
        var along := delta.dot(direction)
        return maxf(maxf(-along,along-extent),absf(delta.cross(direction))-width*0.5)
    if shape == "cone":
        var angle := absf(direction.angle_to(delta)) if delta.length_squared()>0.00001 else 0.0
        return maxf(delta.length()-extent,(angle-deg_to_rad(width*0.5))*delta.length())
    if shape == "flight" and actor_id == str(row["target_id"]):
        return at.distance_to(Geometry2D.get_closest_point_to_segment(at,origin,center))-extent
    return INF

static func _danger(rows: Array[Dictionary], at: Vector2, id: String) -> float:
    var value := 0.0
    for row in rows:
        var distance := clearance(row,at,id)
        if distance < MARGIN:
            value += MARGIN-distance
    return value

# Finite ranked encounters only. Existing cast/recovery gates call this
# after their checks. Never override HOLD, manual orders or world routing.
static func try_evade(battle, actor: Dictionary, rows: Array[Dictionary]) -> bool:
    if battle.world_mode or battle.continuous_mode or str(actor.get("side",""))!="disciple" or str(actor.get("hunt_policy","auto"))!="auto" or bool(actor.get("move_order_active",false)):
        return false
    var threats: Array[Dictionary] = []
    for row in rows:
        if bool(row["ranked"]) and bool(row["primary"]) and float(row["release_at"])>float(battle.now):
            threats.append(row)
    if threats.is_empty():
        return false
    var at: Vector2 = actor["position"]
    var id := str(actor["id"])
    var current := _danger(threats,at,id)
    if current<=0.000001:
        return false
    var budget: float = battle._effective_move_speed(actor)*battle.STEP_SECONDS
    if budget<=0.000001:
        return false
    var best := at
    var best_danger := current
    var best_spacing := -INF
    for i in range(16):
        var point: Vector2 = battle._keep_inside(at+Vector2.RIGHT.rotated(TAU*float(i)/16.0)*budget)
        if not battle.is_world_position_allowed(point):
            continue
        var danger := _danger(threats,point,id)
        if danger>=current-0.000001:
            continue
        var spacing := 2.0
        for other in battle.actors.values():
            if str(other["id"])!=id and str(other["side"])=="disciple" and float(other["hp"])>0.0 and str(other.get("party_id",""))==str(actor.get("party_id","")):
                spacing = minf(spacing,point.distance_to(other["position"]))
        if danger<best_danger-0.000001 or (is_equal_approx(danger,best_danger) and spacing>best_spacing):
            best = point
            best_danger = danger
            best_spacing = spacing
    if best==at:
        return false
    actor["position"] = best
    battle._event("move",{"actor_id":id,"position":best,"tactic":"pvf05_evade"})
    return true

# Only existing native slow producers. Never grant a skill, open a school
# gate, bypass resistance, fabricate hard CC, or add break score directly.
static func counter_target(battle, actor: Dictionary, skill: Dictionary, cast_speed: float, rows: Array[Dictionary]) -> Dictionary:
    if battle.world_mode or battle.continuous_mode or str(actor.get("side",""))!="disciple" or str(skill.get("effect",""))!="slow" or str(skill.get("school","")) not in ["palm","curse","formation"]:
        return {}
    for row in rows:
        if not bool(row["primary"]) or int(row["break_required"])<=0 or int(row["break_score"])>=int(row["break_required"]):
            continue
        var target: Dictionary = battle.actors.get(str(row["caster"]),{})
        if target.is_empty():
            continue
        var distance: float = (actor["position"] as Vector2).distance_to(target["position"])
        if distance>float(skill.get("range",0.0)):
            continue
        var speed := float(skill.get("projectile_speed",0.0))
        var deadline := float(battle.now)+maxf(battle.STEP_SECONDS,float(skill.get("cast_time",0.0))/maxf(0.1,1.0+cast_speed))+(distance/speed if speed>0.0 else 0.0)
        var tick: float = battle.STEP_SECONDS
        if ceilf((deadline-0.000001)/tick)*tick<=float(row["release_at"])+0.000001:
            return target
    return {}
