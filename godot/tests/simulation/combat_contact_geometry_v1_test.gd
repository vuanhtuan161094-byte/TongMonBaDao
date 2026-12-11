extends SceneTree
const Geometry = preload("res://src/simulation/combat/combat_contact_geometry_v1.gd")
const HSC = preload("res://src/simulation/combat/v63_human_skill_combat_system.gd")
var checks := 0
var failures := 0
func _initialize() -> void:
    call_deferred("_run")
func _expect(ok: bool, label: String) -> void:
    checks += 1
    if not ok:
        failures += 1
        push_error("COMBAT_CONTACT_GEOMETRY_FAIL " + label)
func _actor(id: String, at: Vector2, side: String = "monster", hp: float = 100.0) -> Dictionary:
    return {"id":id,"position":at,"side":side,"hp":hp}
func _ids(rows: Array) -> Array:
    var result: Array = []
    for row in rows:
        result.append(row["id"])
    return result
func _run() -> void:
    var direction := Vector2.RIGHT
    # Exact current native line predicate on a representative deterministic grid.
    for x in range(-2, 13):
        for y in range(-5, 6):
            var offset := Vector2(float(x) * 0.5, float(y) * 0.2)
            var expected := offset.dot(direction) >= 0.0 and offset.dot(direction) <= 5.0 and absf(offset.cross(direction)) <= 0.85
            _expect(Geometry.directed_strip_contains(offset,direction,5.0,0.85)==expected,"existing line predicate")
    _expect(Geometry.swept_segment_fraction(Vector2.ZERO,Vector2(5,0),Vector2(2,.65),.65)>=0.0,"F08 edge")
    _expect(Geometry.swept_segment_fraction(Vector2.ZERO,Vector2(5,0),Vector2(2,.66),.65)<0.0,"F08 miss")
    _expect(Geometry.swept_segment_fraction(Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,.65)<0.0,"hover no hit")
    _expect(is_equal_approx(Geometry.swept_segment_fraction(Vector2(5,0),Vector2.ZERO,Vector2(1,0),.65),.8),"return travel fraction")
    var battle := MapBattleV2.new(1201)
    var caster := _actor("owner",Vector2.ZERO,"disciple")
    battle.actors = {"owner":caster,"a_far":_actor("a_far",Vector2(4,0)),
        "z_near":_actor("z_near",Vector2(1,0)),"m_mid":_actor("m_mid",Vector2(2,.8)),
        "b_fourth":_actor("b_fourth",Vector2(3,0)),
        "c_outside":_actor("c_outside",Vector2(2,.86)),
        "d_dead":_actor("d_dead",Vector2(.1,0),"monster",0.0),
        "e_ally":_actor("e_ally",Vector2(.2,0),"disciple")}
    var cast := {"shape":"line","line_origin":Vector2.ZERO,"line_direction":Vector2.RIGHT,"radius":5.0,"maximum":3,"v63_skill_id":""}
    battle.world_mode = true
    _expect(_ids(HSC._cast_targets(battle,caster,cast,"damage"))==["z_near","m_mid","b_fourth"],"actual native world line selects frontmost three legal enemies")
    battle.world_mode = false
    _expect(_ids(HSC._cast_targets(battle,caster,cast,"damage"))==["a_far","b_fourth","m_mid"],"actual native nonworld preserves actor ID order")
    cast["maximum"] = 1
    _expect(_ids(HSC._cast_targets(battle,caster,cast,"damage"))==["a_far"],"actual native authored smaller cap")
    print("COMBAT_CONTACT_GEOMETRY_RESULT ", "PASS" if failures==0 else "FAIL", " checks=",checks," failures=",failures," v4_live_cast=HOLD")
    quit(0 if failures==0 else 1)
