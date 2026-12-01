extends SceneTree

# R6: actual map geometry, population, old map identity and target selection.
var checks := 0

func _init() -> void:
    call_deferred("_run")

func _check(valid: bool, detail: String) -> bool:
    checks += 1
    if not valid:
        push_error("PVE R6 MAP/TARGET FAIL: "+detail)
        quit(1)
        return false
    return true

func _actor(id: String, side: String, p: Vector2, party: String = "") -> Dictionary:
    return {"id":id,"side":side,"position":p,"hp":100.0,"max_hp":100.0,"party_id":party}

func _run() -> void:
    var legacy := SectIsometricWorldV1.pve_navigation_grid()
    var nav := SectIsometricWorldV1.pve_open_field_navigation_grid()
    if not _check(str(nav["source_blob_sha"]) != str(legacy["source_blob_sha"])
        and str(legacy["source_map"]) == "sect_isometric_source_a_pve_v1"
        and not (nav["blocked"] as PackedByteArray).has(1),"new map is all walkable, legacy unchanged"):
        return
    var built := PveOpenWorldTopologyV1.build(nav)
    if not _check(bool(built.get("ok",false)) and int(built.get("slots_per_camp",0)) == 15
        and (built.get("slot_positions",{}) as Dictionary).size() == 300
        and (built.get("camp_positions",[]) as Array).size() == 20,"20 camps x 15 real spawn slots"):
        return
    var occupied: Dictionary = {}
    for point in built["slot_positions"].values():
        var at: Vector2 = point
        if not _check(not occupied.has(at) and PveOpenWorldTopologyV1._walkable(nav,Vector2i(at.floor())),"unique walkable slot"):
            return
        occupied[at] = true
    var registry := PveMultiCampPopulationV1.new_registry(15)
    if not _check(PveMultiCampPopulationV1.verify_structure(registry).is_empty(),"300-slot registry valid"):
        return
    var b := MapBattleV2.new(20261201)
    b.world_mode = true
    var caster := _actor("caster","disciple",Vector2(4,4),"party_a")
    b.actors = {
        "caster":caster,
        "z_near":_actor("z_near","monster",Vector2(5,4)),
        "a_far":_actor("a_far","monster",Vector2(7,4)),
        "b_behind":_actor("b_behind","monster",Vector2(3,4)),
        "c_off_line":_actor("c_off_line","monster",Vector2(5,6)),
        "friend":_actor("friend","disciple",Vector2(5.1,4),"party_a")}
    var line := {"shape":"line","line_origin":Vector2(4,4),"line_direction":Vector2.RIGHT,
        "radius":0.0,"range":4.0,"maximum":1}
    var selected := V63HumanSkillCombatSystem._cast_targets(b,caster,line,"damage")
    if not _check(selected.size() == 1 and str(selected[0]["id"]) == "z_near","line hits nearest forward enemy, not ID order"):
        return
    line["maximum"] = 3
    selected = V63HumanSkillCombatSystem._cast_targets(b,caster,line,"damage")
    if not _check(selected.size() == 2 and str(selected[1]["id"]) == "a_far","line excludes rear, allies and off-axis"):
        return
    var circle := {"shape":"circle","center":Vector2(5,4),"radius":3.0,"maximum":1}
    selected = V63HumanSkillCombatSystem._cast_targets(b,caster,circle,"damage")
    if not _check(selected.size() == 1 and str(selected[0]["id"]) == "z_near","circle prioritizes nearest actual centre"):
        return
    print("PVE R6 MAP/TARGET PASS checks=%d slots=300" % checks)
    quit(0)
