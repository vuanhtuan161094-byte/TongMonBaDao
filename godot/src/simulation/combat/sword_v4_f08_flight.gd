extends RefCounted
# CSD04: native F08 base Human, one MapBattleV2 pending-cast record.
# Arena-only candidate adapter. NO production entitlement, mastery writer,
# persistent-world flight, new skill ID, or legacy catalogue migration.
# Existing battle clock and _deal_direct own timing and damage settlement.
const Contact = preload("res://src/simulation/combat/sword_v4_f08_contact_kernel.gd")
const FAMILY := "F08"
const RANGE := 5.0
const SPEED := 8.0
const WINDUP := 0.75
const HOVER := 1.0
const RECOVERY := 0.75
const COOLDOWN := 14.0
const EPS := 0.000001

static func begin_arena_candidate(battle, owner_id: String, target_id: String) -> Dictionary:
    if not battle.active or battle.world_mode or battle.continuous_mode:
        return {"ok":false,"reason":"persistent_world_admission_hold"}
    var caster: Dictionary = battle.actors.get(owner_id,{})
    var target: Dictionary = battle.actors.get(target_id,{})
    if caster.is_empty() or target.is_empty() or str(caster.get("side","")) != "disciple" or str(target.get("side","")) != "monster" or bool(caster.get("is_v63_summon",false)) or float(caster.get("hp",0.0)) <= 0.0 or float(target.get("hp",0.0)) <= 0.0:
        return {"ok":false,"reason":"invalid_live_actors"}
    if battle._actor_casting(owner_id) or float(battle.now) < float(caster.get("sword_v4_f08_candidate_ready",0.0)):
        return {"ok":false,"reason":"occupied_or_cooldown"}
    for pending in battle.pending_casts:
        if str(pending.get("caster","")) == owner_id and str(pending.get("sword_v4_family","")) == FAMILY:
            return {"ok":false,"reason":"flight_already_pending"}
    var origin: Vector2 = caster["position"]
    var aim: Vector2 = target["position"]
    var distance := origin.distance_to(aim)
    if not origin.is_finite() or not aim.is_finite() or distance <= EPS or distance > RANGE:
        return {"ok":false,"reason":"invalid_fixed_line"}
    var endpoint := origin + (aim-origin).normalized()*RANGE
    # Rectangular non-world arena only. A route reaching outside it is denied,
    # not magically clipped/homed. Real terrain admission remains HOLD.
    if not battle.is_world_position_allowed(origin) or not battle.is_world_position_allowed(endpoint):
        return {"ok":false,"reason":"line_outside_arena"}
    var sequence := int(caster.get("skill_cast_sequence",0))+1
    caster["skill_cast_sequence"] = sequence
    var cast_id := "%s/%s/cast/%d" % [str(battle.encounter_id),owner_id,sequence]
    var cast := {"caster":owner_id,"target_id":target_id,"sword_v4_family":FAMILY,
        "cast_id":cast_id,"ready":float(battle.now)+WINDUP,"phase":"windup",
        "origin":origin,"endpoint":endpoint,"position":origin,
        "priority_generation":target_id,"cast_targets":{},"pass_hits":{},
        "damage":0.0,"positive_hits":0,"occupancy_until":0.0}
    caster["sword_v4_f08_candidate_ready"] = float(battle.now)+COOLDOWN
    battle.pending_casts.append(cast)
    battle.actions += 1
    _event(battle,cast,"sword_v4_f08_windup",{"release_at":cast["ready"],"origin":origin,"endpoint":endpoint})
    return {"ok":true,"cast_id":cast_id}

static func occupies(cast: Dictionary, now: float) -> bool:
    return str(cast.get("phase","")) == "windup" or now+EPS < float(cast.get("occupancy_until",0.0))

static func _event(battle, cast: Dictionary, kind: String, extra: Dictionary = {}) -> void:
    var payload := {"caster":str(cast["caster"]),"target_id":str(cast["target_id"]),
        "cast_id":str(cast["cast_id"]),"skill_family":FAMILY,"phase":str(cast["phase"])}
    payload.merge(extra,true)
    battle._event(kind,payload)

static func _cancel(battle, cast: Dictionary, reason: String) -> bool:
    _event(battle,cast,"sword_v4_f08_cancel",{"reason":reason,"damage":float(cast["damage"])})
    return false

# Called only by the existing MapBattleV2._release_casts scheduler.
# Returns true while this one root still has a future phase.
static func advance(battle, cast: Dictionary) -> bool:
    var owner: Dictionary = battle.actors.get(str(cast["caster"]),{})
    if battle.world_mode or battle.continuous_mode:
        return _cancel(battle,cast,"persistent_world_admission_hold")
    if owner.is_empty() or float(owner.get("hp",0.0)) <= 0.0 or str(owner.get("side","")) != "disciple":
        return _cancel(battle,cast,"owner_unavailable")
    var now := float(battle.now)
    if now+EPS < float(cast["ready"]):
        return true
    var phase := str(cast["phase"])
    if phase == "windup":
        if (owner["position"] as Vector2).distance_squared_to(cast["origin"]) > EPS:
            return _cancel(battle,cast,"committed_origin_changed")
        cast["phase"] = "outbound"
        cast["last_advance_at"] = now
        cast["ready"] = now
        cast["occupancy_until"] = now+RECOVERY
        _event(battle,cast,"sword_v4_f08_release",{"origin":cast["origin"],"endpoint":cast["endpoint"]})
        return true
    if phase == "hover":
        cast["phase"] = "return"
        cast["pass_hits"] = {}
        cast["last_advance_at"] = now
        cast["ready"] = now
        _event(battle,cast,"sword_v4_f08_return_launch",{"origin":cast["endpoint"],"endpoint":cast["origin"]})
        return true
    if phase != "outbound" and phase != "return":
        return _cancel(battle,cast,"invalid_phase")
    var dt := maxf(0.0,now-float(cast["last_advance_at"]))
    cast["last_advance_at"] = now
    var start: Vector2 = cast["position"]
    var returning := phase == "return"
    var destination: Vector2 = cast["origin"] if returning else cast["endpoint"]
    var finish := start.move_toward(destination,SPEED*dt)
    if start.distance_squared_to(finish) > EPS:
        var contacts: Array = []
        # Non-persistent arena IDs are unique for the lifetime of the battle.
        # Real open-world slot/generation keys must be wired before activation.
        for value in battle.actors.values():
            var actor: Dictionary = value
            if str(actor.get("side","")) == "monster":
                contacts.append({"id":str(actor["id"]),"generation_key":str(actor["id"]),
                    "side":"monster","position":actor["position"],"hp":float(actor["hp"])})
        var accepted: Array[Dictionary] = Contact.select_segment_contacts(start,finish,"disciple",str(cast["priority_generation"]),contacts,cast["cast_targets"],cast["pass_hits"],returning)
        for contact in accepted:
            if float(owner.get("hp",0.0)) <= 0.0:
                break
            var key := str(contact["generation_key"])
            var target: Dictionary = battle.actors.get(str(contact["actor_id"]),{})
            if target.is_empty() or float(target.get("hp",0.0)) <= 0.0 or str(target.get("side","")) != "monster":
                continue
            cast["cast_targets"][key] = true
            cast["pass_hits"][key] = true
            # No canonical skill ID or fake owner/legacy mastery credit.
            # The actual Core settles HP/DEF/guard/resistance and the standard crit roll.
            var damage: float = battle._deal_direct(owner,target,float(contact["raw_ratio"]),"v63_skill",false,"metal",true,"",
                {"cast_id":str(cast["cast_id"]),"event_id":str(cast["cast_id"])+"/"+phase+"/hit/"+key,
                "skill_family":FAMILY,"flight_pass":phase,"source_position":start,
                "target_position":target["position"]})
            cast["damage"] = float(cast["damage"])+damage
            if damage > 0.0:
                cast["positive_hits"] = int(cast["positive_hits"])+1
            _event(battle,cast,"sword_v4_f08_contact",{"target_id":key,"damage":damage,
                "event_id":str(cast["cast_id"])+"/"+phase+"/contact/"+key})
        cast["position"] = finish
        _event(battle,cast,"sword_v4_f08_segment",{"from":start,"to":finish})
    if float(owner.get("hp",0.0)) <= 0.0:
        return _cancel(battle,cast,"owner_downed_during_contact")
    if finish.distance_squared_to(destination) > EPS:
        return true
    if not returning:
        cast["phase"] = "hover"
        cast["ready"] = now+HOVER
        _event(battle,cast,"sword_v4_f08_hover",{"position":finish,"until":cast["ready"]})
        return true
    cast["phase"] = "complete"
    _event(battle,cast,"sword_v4_f08_complete",{"damage":cast["damage"],
        "positive_hits":cast["positive_hits"],"distinct_targets":cast["cast_targets"].size(),
        "meaningful":int(cast["positive_hits"]) > 0})
    return false
