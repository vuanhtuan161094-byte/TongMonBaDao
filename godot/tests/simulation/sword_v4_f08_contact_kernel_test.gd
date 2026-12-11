extends SceneTree
const Kernel = preload("res://src/simulation/combat/sword_v4_f08_contact_kernel.gd")
var checks := 0
var failures := 0
func _initialize() -> void:
    call_deferred("_run")
func _expect(ok: bool, label: String) -> void:
    checks += 1
    if not ok:
        failures += 1
        push_error("SWORD_V4_F08_FAIL " + label)
func _actor(id: String, key: String, at: Vector2, side: String = "monster", hp: float = 100.0) -> Dictionary:
    return {"id":id,"generation_key":key,"position":at,"side":side,"hp":hp}
func _keys(hits: Array) -> Array:
    var result: Array = []
    for hit in hits:
        result.append(hit["generation_key"])
    return result
func _run() -> void:
    var actors := [_actor("fourth","g4",Vector2(4,0)),_actor("priority","g2",Vector2(2,0)),
        _actor("first","g1",Vector2(1,.65)),_actor("third","g3",Vector2(3,0)),
        _actor("friendly","ally",Vector2(.2,0),"disciple"),
        _actor("dead","dead",Vector2(.3,0),"monster",0.0),
        _actor("outside","off",Vector2(.4,.66)),_actor("beyond","beyond",Vector2(5.1,0)),
        _actor("first","g1",Vector2(1,.65)),_actor("missing","",Vector2(.1,0))]
    var outward := Kernel.select_segment_contacts(Vector2.ZERO,Vector2(5,0),"disciple","g2",actors,{},{},false)
    _expect(_keys(outward)==["g1","g2","g3"],"ordered actual contact, distinct generation cap and denial")
    if outward.size()==3:
        _expect(is_equal_approx(float(outward[0]["raw_ratio"]),.60) and is_equal_approx(float(outward[1]["raw_ratio"]),.95),"outbound priority differs from collateral")
    var paid := {"g1":true,"g2":true,"g3":true}
    var same_pass := Kernel.select_segment_contacts(Vector2.ZERO,Vector2(5,0),"disciple","g2",actors,paid,paid,false)
    _expect(same_pass.is_empty(),"no duplicate per pass or fourth generation")
    var backward := Kernel.select_segment_contacts(Vector2(5,0),Vector2.ZERO,"disciple","g2",actors,paid,{},true)
    _expect(_keys(backward)==["g3","g2","g1"],"real return path opposite order, same cast cap")
    for hit in backward:
        _expect(is_equal_approx(float(hit["raw_ratio"]),.80),"return distinct raw ratio")
    var moved := [_actor("priority","g2",Vector2(2,1.0)),_actor("third","g3",Vector2(3,0))]
    var miss := Kernel.select_segment_contacts(Vector2(5,0),Vector2.ZERO,"disciple","g2",moved,paid,{},true)
    _expect(_keys(miss)==["g3"],"moving opponent can evade return")
    _expect(Kernel.select_segment_contacts(Vector2(5,0),Vector2(5,0),"disciple","g2",actors,paid,{},false).is_empty(),"hover or no travel never contacts")
    _expect(Kernel.select_segment_contacts(Vector2.ZERO,Vector2(5,0),"","g2",actors,{},{},false).is_empty(),"no owner admission")
    _expect(paid.size()==3,"selection does not mutate caller ledgers")
    print("SWORD_V4_F08_KERNEL_RESULT ", "PASS" if failures==0 else "FAIL", " checks=",checks," failures=",failures," live_integration=HOLD")
    quit(0 if failures==0 else 1)
