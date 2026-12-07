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
    assert(master.entry_for_site("invalid","A").is_empty())
    var world := WORLD.new()
    world.map_layout_version = SectResidenceSiteV1.ISOMETRIC_LAYOUT
    assert(world.master_art.load_all())
    assert(world._master_active())
    world.pve_landscape = true
    assert(not world._master_active())
    world.free()
    print("MAP01 MASTER RESOURCE GATE PASS: 26 site views, 4 original Blender decor, 2 materials; PvE excluded. Visual acceptance still required.")
    quit(0)
