extends SceneTree
const MASTER = preload("res://src/presentation/p3/map01_master_art.gd")
const WORLD = preload("res://src/presentation/p3/sect_isometric_world_v1.gd")

func _initialize() -> void:
    # Regression for CI256: JSON numbers are float Variants, not literal ints.
    var parsed_projection: Dictionary = JSON.parse_string('{"pixel_scale":2,"projection":[50,26]}')
    assert(MASTER.projection_matches(parsed_projection["pixel_scale"],parsed_projection["projection"]))
    assert(MASTER.projection_matches(2,[50,26]))
    assert(not MASTER.projection_matches(2,[50.1,26]))
    assert(not MASTER.projection_matches(2,[50,25]))
    assert(not MASTER.projection_matches("2",[50,26]))
    assert(not MASTER.projection_matches(2,["50",26]))
    assert(not MASTER.projection_matches(2,[50]))
    var master := MASTER.new()
    var installed := FileAccess.file_exists(MASTER.MANIFEST)
    var require_master := "--require-master" in OS.get_cmdline_user_args()
    if not installed:
        assert(not master.load_all())
        assert(not master.ready)
        assert(master.entry_for_site("main_hall","A").is_empty())
        assert(master.material_texture("paving") == null)
        if require_master:
            push_error("MASTER REQUIRED: runtime pack absent")
            quit(1)
        else:
            print("MAP01 MASTER CODE SMOKE ONLY: pack absent; NOT art acceptance")
            quit(0)
        return
    if not master.load_all():
        push_error("MAP01 MASTER INVALID: "+master.status)
        quit(1)
        return
    for kind: String in MASTER.REQUIRED_SITES:
        for view: String in ["A","B"]:
            var entry := master.entry_for_site(kind,view)
            assert(not entry.is_empty())
            assert(entry["texture"] is Texture2D)
    for kind: String in MASTER.REQUIRED_DECOR:
        assert(not master.entry_for_decor(kind).is_empty())
    for kind: String in MASTER.REQUIRED_MATERIALS:
        assert(master.material_texture(kind) != null)
    assert(master.ready)
    if "--require-imperial" in OS.get_cmdline_user_args():
        if not master.imperial_active or master.imperial_manifest_sha256.length() != 64:
            push_error("IMPERIAL R1 runtime pack required but inactive")
            quit(1)
            return
        print("IMPERIAL R1 runtime resource gate PASS: 24 closed site views, 3 decor")
    assert(master.entry_for_site("invalid","A").is_empty())
    # Shared world UVs agree across both chunk axes, including periodic wraps.
    for cell: Vector2i in [Vector2i(7,7),Vector2i(15,15),Vector2i(16,16),Vector2i(96,94)]:
        var uv := WORLD.master_meadow_uvs(cell)
        var ux := WORLD.master_meadow_uvs(cell+Vector2i(1,0))
        var uy := WORLD.master_meadow_uvs(cell+Vector2i(0,1))
        assert(is_equal_approx(fposmod(uv[1].x,1.0),fposmod(ux[0].x,1.0)))
        assert(is_equal_approx(uv[1].y,ux[0].y))
        assert(is_equal_approx(fposmod(uv[3].y,1.0),fposmod(uy[0].y,1.0)))
        assert(is_equal_approx(uv[3].x,uy[0].x))
    # All 16 adjacency masks are bounded by the canonical road diamond.
    # Each enabled neighbor has the matching complete edge-width endpoints.
    var r: float = WORLD.MASTER_ROAD_HALF_WIDTH
    for mask in range(16):
        var polygon: PackedVector2Array = WORLD.master_road_local_polygon(mask)
        assert(polygon.size() >= 4)
        for point in polygon:
            assert(absf(point.x) <= 0.5 and absf(point.y) <= 0.5)
        var required_edges := [
            [Vector2(0.5,-r),Vector2(0.5,r)],[Vector2(-0.5,-r),Vector2(-0.5,r)],
            [Vector2(-r,0.5),Vector2(r,0.5)],[Vector2(-r,-0.5),Vector2(r,-0.5)]
        ]
        for side in range(4):
            if (mask & (1 << side)) != 0:
                for edge_point in required_edges[side]:
                    assert(edge_point in polygon)
    var world := WORLD.new()
    world.map_layout_version = SectResidenceSiteV1.ISOMETRIC_LAYOUT
    assert(world._master_required())
    assert(not world._master_active())
    assert(world.master_art.load_all())
    assert(world._master_active())
    world.pve_landscape = true
    assert(not world._master_active())
    assert(not world._master_required())
    world.free()
    print("MAP01 MASTER RESOURCE GATE PASS: 26 site views, 4 original Blender decor, 2 materials; PvE excluded. Visual acceptance still required.")
    quit(0)
