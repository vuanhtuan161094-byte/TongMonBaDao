extends SceneTree
const WORLD = preload("res://src/presentation/p3/sect_isometric_world_v1.gd")
const BIND = preload("res://src/presentation/p3/at13_job_binding.gd")
const SAVE_SHA := "fa7c84a3b98217ae968ccbdc9163ee2542c85f69958c9294bd76cc2edf713ef2"

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var args := OS.get_cmdline_user_args()
    assert(args.size() == 3 or (args.size() == 4 and args[3] == "--require-mining-r61"))
    var require_mining: bool = args.size() == 4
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
    assert(world.imperial_space.native_visual_ready)
    var mining_r61: bool = world.imperial_space.mining_r61_active
    assert(not require_mining or mining_r61,"Locked CI450 mining source must be active in the canonical Web pack.")
    # CI450 replaces only the primary mining paths; forestry and all other
    # immutable CI291 paths keep their original derived-union contract.
    var route_count:=0
    for role: String in ["mining","forestry"]:
        var count: int = 10 if mining_r61 and role=="mining" else 5
        for slot in range(count):
            var id: String="%s:%d"%[role,slot]
            if role=="forestry" and slot==2:
                assert(not world.imperial_space.native_motion_routes.has(id))
                continue
            var motion: Dictionary=world.imperial_space.native_motion_routes.get(id,{})
            assert(not motion.is_empty())
            var path: PackedVector2Array=motion["path"]
            if mining_r61 and role=="mining":
                var anchor: Dictionary=world.imperial_space.living_slots["mining"][slot]
                var xyz: Array=anchor["xyz"]
                var point: Vector2=world.imperial_space.project_native(Vector2(float(xyz[0]),float(xyz[1])),float(xyz[2]))
                assert(path.size()>1 and path[0].distance_to(point)<0.01)
                assert(path[0].distance_to(path[-1])>1.0 and float(motion["length"])>0.0)
                route_count+=1
                continue
            var connector: PackedVector2Array=world.imperial_space.native_route_paths[id]
            var haul_id: String="lam_thanh_vu" if role=="mining" else "tran_mac"
            var haul: PackedVector2Array=world.imperial_space.native_route_paths[haul_id]
            var join:=haul.find(connector[-1])
            assert(join>=0 and path.size()==connector.size()+haul.size()-join-1)
            assert(path[0]==connector[0] and path[-1]==haul[-1])
            var sample:=world.imperial_space.native_motion_at_fraction(id,0.5)
            assert(Vector2(sample["point"]).is_finite())
            route_count+=1
    assert(route_count==(14 if mining_r61 else 9))
    if mining_r61:
        var ore_counts: Dictionary={}
        for slot: Dictionary in world.imperial_space.living_slots["mining"]:
            var ore: String=str(slot["ore_appearance"])
            ore_counts[ore]=int(ore_counts.get(ore,0))+1
        assert(ore_counts=={"thanh_thiet":2,"ore_r01_c2":2,"huyen_thiet":2,"ore_r02_c2":2,"than_mach_tinh":2})
        print("IMPERIAL_LOCKED_MINING_PACK_PASS 10 exact routes / 5 ores")
    print("IMPERIAL_NATIVE_MOTION_ROUTE_UNION_PASS derived=",route_count," immutable receipt remains ",world.imperial_space.native_route_rows.size())
    world.refresh_from_state(state)
    assert(world.imperial_native_active)
    assert(world.imperial_native_rows.size()>=13)
    assert(world.imperial_annex_road!=null and world.imperial_annex_road.get_surface_count()==1)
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
    var chart: Dictionary = world.imperial_spatial_audit.get("residence_chart",{})
    assert(not chart.is_empty() and world.imperial_space.residence_chart_ready)
    var house_bindings: Dictionary = chart["bindings"]
    assert(house_bindings.size() == 2)
    assert(house_bindings["residence_001"]["logical_origin"] == Vector2i(76,97))
    assert(house_bindings["residence_002"]["logical_origin"] == Vector2i(71,97))
    for house_id in house_bindings:
        var row: Dictionary = house_bindings[house_id]
        assert(not row["source_coverage"] and row["visual_coverage"] and row["fit_scale"] == 1.0 and row.has("sprite_rect"))
        assert(row["status"] == "HOLD_PHYSICAL_PLACEMENT")
        var rect: Rect2 = row["native_safe_rect"]
        assert(world.imperial_space.residence_extension_pad.encloses(rect))
        var xy: Vector2 = row["native_xy"]
        assert(is_equal_approx(world.imperial_space.residence_display_height(xy),world.imperial_space.residence_extension_z))
    assert(chart["legal_new_plot_count"] == SectResidenceSiteV1.available_plots(state).size())
    assert(chart["legal_new_plots_outside_visual"] == 0 and chart["status"] == "HOLD_PHYSICAL_PLACEMENT")
    var source_rect: Rect2 = chart["source_coverage_rect"]
    assert(not source_rect.intersects(chart["extension_pad"]))
    assert(world.imperial_space.residence_zone_origin_count == 689)
    var first: Dictionary = house_bindings["residence_001"]
    var logical := Vector2(first["logical_origin"])
    var origin_xy := world.imperial_space.residence_native_cell(logical)
    assert(world.imperial_space.residence_plot_from_world(world.imperial_space.project_native(origin_xy,world.imperial_space.residence_extension_z)) == Vector2i(logical))
    var seam_xy := Vector2(source_rect.position.x,100)
    assert(absf(world.imperial_space.residence_display_height(seam_xy)-world.imperial_space.height_at(seam_xy)) < .001)
    var extension_view := Rect2(world.imperial_space.project_native(first["native_xy"],world.imperial_space.residence_extension_z)-Vector2(640,360),Vector2(1280,720))
    var terrain := world.imperial_space.visible_residence_terrain(extension_view)
    assert(not terrain.is_empty())
    for item: Dictionary in terrain:
        assert((item["mesh"] as ArrayMesh).get_surface_count() == 1)
    print("IMPERIAL_RESIDENCE_EXTENSION_PASS actual legal plots=",chart["legal_new_plot_count"]," native coverage all; source untouched; native view registered, route holds retained")
    # Focused mathematical registration of every existing legal producer
    # ordinal, using the exact R1 module bounds. No BuildingState creation,
    # fake job, earned credit or Save mutation. Actual paid IDs are separate.
    var producer_rows: Array[Dictionary] = []
    for kind: String in ["mine","linh_forest","spirit_field","alchemy_hall"]:
        for ordinal in range(2,BuildingSystem.MAX_PRODUCER_INSTANCES+1):
            producer_rows.append({"destination":kind,"instance_index":ordinal,"building_id":"%s_%03d"%[kind,ordinal],"managed":true})
    assert(world.imperial_space.configure_producer_annex(producer_rows))
    assert(world.imperial_space.producer_annex_bindings.size()==4*(BuildingSystem.MAX_PRODUCER_INSTANCES-1))
    for id: String in world.imperial_space.producer_annex_bindings:
        var expanded: Dictionary = world.imperial_space.producer_annex_bindings[id]
        assert(world.imperial_space.residence_extension_bounds.encloses(expanded["parcel"]))
        assert(not world.imperial_space.residence_extension_pad.intersects(expanded["parcel"]))
        assert(expanded["status"]=="HOLD_EXPANDED_ROUTE")
    assert(world.imperial_space.configure_producer_annex(world.display_instances))
    print("IMPERIAL_EXPANDED_PRODUCER_REGISTRATION_PASS source geometry 188 existing ordinal candidates; no earned state changed; local/global route HOLD")
    assert(state.to_dict() == before)
    assert(FileAccess.get_sha256(save_path) == SAVE_SHA)
    print("IMPERIAL_LIVING_EARNED_SOURCE_BINDING_PASS tick5485 actual jobs=",jobs.size()," source targets=",targets.size()," held=",world.imperial_space.living_holds.size()," no mutation; native rows registered; browser visual acceptance separate")
    world.free()
    quit(0)
