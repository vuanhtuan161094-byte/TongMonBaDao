extends SceneTree
const WORLD = preload("res://src/presentation/p3/sect_isometric_world_v1.gd")
const BIND = preload("res://src/presentation/p3/at13_job_binding.gd")
const SAVE_SHA := "fa7c84a3b98217ae968ccbdc9163ee2542c85f69958c9294bd76cc2edf713ef2"

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var args := OS.get_cmdline_user_args()
    assert(args.size() == 3)
    var source_root := args[0]
    var living_root := args[1]
    var save_path := args[2]
    assert(FileAccess.get_sha256(save_path) == SAVE_SHA)
    # Strict real SaveService read. No RuntimeOwner start, ticking, fallback
    # seed, save writing or phase manipulation. This is exact earned state
    # projected through the production map/AT13 classes.
    var state := SaveService.new().load_from_path(save_path)
    assert(state != null)
    assert(state.tick == 5485 and state.disciples.size() == 12 and state.buildings.size() == 10)
    var before := state.to_dict().duplicate(true)
    var world := WORLD.new()
    world.configure_map_layout_version(state.sect.world_layout_version)
    assert(world.prepare_imperial_space(source_root),world.imperial_space.status)
    assert(world.imperial_space.load_living_source(living_root))
    world.refresh_from_state(state)
    var jobs := BIND.build_index(state)
    world.update_imperial_living_bindings(state,jobs)
    var targets: Dictionary = world.imperial_living_bindings
    assert(jobs.has("lam_thanh_vu") and jobs.has("tran_mac"))
    assert(targets.has("lam_thanh_vu") and targets.has("tran_mac"))
    assert(targets["lam_thanh_vu"]["building_id"] == "mine_001")
    assert(targets["tran_mac"]["building_id"] == "linh_forest_001")
    assert(targets["lam_thanh_vu"]["job_id"] == "mine_001:v1:641")
    assert(targets["tran_mac"]["job_id"] == "linh_forest_001:v1:343")
    assert(not targets.has("visual_fixture_mining_01"))
    for id in targets:
        assert(state.disciples.has(StringName(id)) and jobs.has(id))
        assert(targets[id]["binding"] == "SOURCE_SLOT_CANDIDATE")
        var target: Dictionary = targets[id]
        assert(world.imperial_space.unproject_at_height(target["world"],target["height"]).distance_to(target["xy"]) < 0.001)
    assert(world.imperial_spatial_audit.get("status") == "translation_overlap")
    assert(state.to_dict() == before)
    assert(FileAccess.get_sha256(save_path) == SAVE_SHA)
    print("IMPERIAL_LIVING_EARNED_SOURCE_BINDING_PASS tick5485 actual jobs=",jobs.size()," source targets=",targets.size()," held=",world.imperial_space.living_holds.size()," no mutation; NOT native world activation")
    world.free()
    quit(0)
