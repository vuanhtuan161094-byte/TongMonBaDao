extends RefCounted
# CSD01: shared pure spatial predicates. Callers retain all admission,
# cap, ordering, phase, terrain, actor lifecycle and damage authority.
# The existing V63 directed strip is deliberately not converted into a
# swept projectile or assigned a different half-width.
static func directed_strip_contains(offset: Vector2, unit_direction: Vector2, length: float, half_width: float) -> bool:
    var along := offset.dot(unit_direction)
    var across := absf(offset.cross(unit_direction))
    return along >= 0.0 and along <= length and across <= half_width

# Returns fraction along bounded swept segment, or -1 for no contact.
# Geometry identical to RGC01 F08; zero travel/hover has no hit.
static func swept_segment_fraction(start: Vector2, finish: Vector2, point: Vector2, half_width: float) -> float:
    if not start.is_finite() or not finish.is_finite() or not point.is_finite() or not is_finite(half_width) or half_width < 0.0:
        return -1.0
    var delta := finish - start
    var length_sq := delta.length_squared()
    if length_sq <= 0.000001 or not is_finite(length_sq):
        return -1.0
    var fraction := (point - start).dot(delta) / length_sq
    if fraction < 0.0 or fraction > 1.0:
        return -1.0
    if point.distance_squared_to(start + delta * fraction) > half_width * half_width + 0.000001:
        return -1.0
    return fraction
