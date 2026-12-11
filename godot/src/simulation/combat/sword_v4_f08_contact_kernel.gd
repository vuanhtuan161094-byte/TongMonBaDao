extends RefCounted
# RGC01 / Sword V4 F08: native contact-selection kernel, not a cast or damage
# authority. The actual combat scheduler supplies legal swept segments, live
# actor generation keys and persistent per-cast admission/receipt ledgers.
# Base Nhân F08 design: L5, half-width .65, speed8, hover1s, return to origin.
# Intentionally no catalogue/learning/Save/HP changes or implicit activation.
const HALF_WIDTH := 0.65
const MAX_DISTINCT_TARGETS := 3
const OUTBOUND_PRIORITY_RAW := 0.95
const OUTBOUND_COLLATERAL_RAW := 0.60
const RETURN_RAW := 0.80

# contacts: caller-filtered legal hostile generation candidates with id,
# generation_key (nonempty, stable across the encounter), side, hp, position.
# cast_targets: Dictionary of previously admitted distinct generation keys.
# pass_hits: Dictionary of previous contacts on THIS pass only.
# Returns decisions; caller owns atomic ledger/settlement, not this function.
static func select_segment_contacts(start: Vector2, finish: Vector2, owner_side: String, priority_generation: String, contacts: Array, cast_targets: Dictionary, pass_hits: Dictionary, returning: bool) -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    if owner_side.is_empty() or not start.is_finite() or not finish.is_finite():
        return result
    var delta := finish - start
    var length_sq := delta.length_squared()
    if length_sq <= 0.000001 or not is_finite(length_sq):
        return result
    var candidates: Array[Dictionary] = []
    for raw in contacts:
        if not (raw is Dictionary):
            continue
        var actor: Dictionary = raw
        var key := str(actor.get("generation_key", ""))
        var actor_id := str(actor.get("id", ""))
        var side := str(actor.get("side", ""))
        var hp := float(actor.get("hp", 0.0))
        var point: Variant = actor.get("position", null)
        if key.is_empty() or actor_id.is_empty() or side.is_empty() or side == owner_side or not is_finite(hp) or hp <= 0.0 or pass_hits.has(key) or not (point is Vector2):
            continue
        var position: Vector2 = point
        if not position.is_finite():
            continue
        var fraction := (position - start).dot(delta) / length_sq
        # Bounded swept segment. Do not pay for targets beyond either end.
        if fraction < 0.0 or fraction > 1.0:
            continue
        if position.distance_squared_to(start + delta * fraction) > HALF_WIDTH * HALF_WIDTH + 0.000001:
            continue
        candidates.append({"generation_key":key, "actor_id":actor_id, "fraction":fraction})
    candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
        var a_fraction := float(a["fraction"])
        var b_fraction := float(b["fraction"])
        if a_fraction != b_fraction:
            return a_fraction < b_fraction
        var a_key := str(a["generation_key"])
        var b_key := str(b["generation_key"])
        return a_key < b_key if a_key != b_key else str(a["actor_id"]) < str(b["actor_id"]))
    var accepted := cast_targets.duplicate()
    var seen := pass_hits.duplicate()
    for candidate in candidates:
        var key := str(candidate["generation_key"])
        if seen.has(key):
            continue
        if not accepted.has(key) and accepted.size() >= MAX_DISTINCT_TARGETS:
            continue
        accepted[key] = true
        seen[key] = true
        var raw_ratio := RETURN_RAW if returning else (OUTBOUND_PRIORITY_RAW if key == priority_generation else OUTBOUND_COLLATERAL_RAW)
        candidate["raw_ratio"] = raw_ratio
        candidate["pass"] = "return" if returning else "outbound"
        result.append(candidate)
    return result
