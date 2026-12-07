extends SceneTree
const SPACE = preload("res://src/presentation/p3/map01_imperial_space.gd")

func _initialize() -> void:
    var space := SPACE.new()
    # Small numerical fixture only, not a new map, source or runtime proof.
    var ax := Vector2(25,13)
    var ay := Vector2(-25,13)
    var az := Vector2(0,-30.2)
    assert(space.configure_grid(Vector2.ZERO,Vector2i(3,3),1.0,PackedFloat32Array([0,0,0,0,0,0,0,0,0]),ax,ay,az))
    assert(space.height_at(Vector2(1.2,0.8)) == 0.0)
    assert(is_nan(space.height_at(Vector2(-1,0))))
    var hit := space.pick_ground(space.project_native(Vector2(1.2,0.8),0))
    assert(not hit.is_empty())
    assert(Vector2(hit["xy"]).distance_to(Vector2(1.2,0.8)) < 0.0001)
    assert(space.pick_ground(Vector2(-1000,-1000)).is_empty())
    # Bilinear mixed term plus varying heights across a cell boundary.
    assert(space.configure_grid(Vector2.ZERO,Vector2i(3,3),1.0,PackedFloat32Array([0,0.10,0.20,0.05,0.20,0.35,0.10,0.30,0.50]),ax,ay,az))
    for point: Vector2 in [Vector2(0.3,0.6),Vector2(1.0,1.0),Vector2(1.3,1.6),Vector2(0.5,1.4)]:
        var z := space.height_at(point)
        var screen := space.project_native(point,z)
        assert(space.unproject_at_height(screen,z).distance_to(point) < 0.0001)
        hit = space.pick_ground(screen)
        assert(not hit.is_empty())
        assert(Vector2(hit["xy"]).distance_to(point) < 0.0001)
        assert(absf(float(hit["z"])-z) < 0.0001)
    assert(not space.configure_grid(Vector2.ZERO,Vector2i(3,3),1.0,PackedFloat32Array([0]),ax,ay,az))
    # Same mathematical contract, using measured source lodge anchors.
    # A reversible coordinate chart is not evidence of available terrain.
    var west := Vector2(16.328481674194336,75.10400390625)
    var east := Vector2(40.704458236694336,75.10400390625)
    assert(space.configure_residence_chart(west,east,Vector2(10.99691390991211,9.96600341796875)))
    var half := Vector2(SectResidenceSiteV1.HOUSE_FOOTPRINT)*0.5
    assert(space.residence_native_cell(Vector2(76,97)+half).distance_to(west) < 0.001)
    assert(space.residence_native_cell(Vector2(71,97)+half).distance_to(east) < 0.001)
    for origin: Vector2i in [Vector2i(71,97),Vector2i(76,97),Vector2i(123,109)]:
        assert(space.residence_logical_cell(space.residence_native_cell(Vector2(origin))).distance_to(Vector2(origin)) < 0.001)
    assert(not space.residence_safe_native_rect(Vector2i(71,97)).intersects(space.residence_safe_native_rect(Vector2i(76,97))))
    print("IMPERIAL_SPATIAL_MATH_PASS projection, bilinear ray, bounds, reversible residence chart; math only")
    var root_path := ""
    for arg: String in OS.get_cmdline_user_args():
        if arg.begins_with("--native-root="):
            root_path = arg.trim_prefix("--native-root=")
    if not root_path.is_empty():
        assert(space.load_source(root_path),space.status)
        assert(space.ready and space.status == "source_ready_binding_hold")
        assert(space.grid_size == Vector2i(417,381))
        for point: Vector2 in [Vector2(106,38),Vector2(28.5,44.5),Vector2(154,99),Vector2(78.5,98)]:
            var z := space.height_at(point)
            assert(is_finite(z))
            var projected := space.project_native(point,z)
            assert(space.unproject_at_height(projected,z).distance_to(point) < 0.001)
            hit = space.pick_ground(projected)
            assert(not hit.is_empty())
            # A mountain or higher ground may be in front; the returned ray
            # intersection must lie on the source surface and reproject.
            assert(space.project_native(hit["xy"],hit["z"]).distance_to(projected) < 0.002)
        assert(space.source_surface(Vector2(106,38)) == "road")
        assert(space.source_surface(Vector2(106,165)) == "bridge")
        assert(space.source_surface(Vector2(73,24)) == "water")
        assert(space.visible_layer_tiles("ground",Rect2(-100000,-100000,200000,200000)).size() == 15)
        assert(space.visible_layer_tiles("ground",Rect2(-100000,-100000,10,10)).is_empty())
        var houses: Array[Dictionary] = [{"id":"residence_001","origin":Vector2(76,97)},{"id":"residence_002","origin":Vector2(71,97)}]
        var audit := space.audit_translation(houses)
        assert(audit["status"] == "translation_overlap" and audit["collisions"].size() == 1)
        print("IMPERIAL_SPATIAL_EXACT_SOURCE_PASS projection, source samples, bridge/road/water metadata, culling, CI252 recorded origin overlap; NOT activation")
    quit(0)
