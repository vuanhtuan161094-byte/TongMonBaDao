extends SceneTree
# Existing world renderer + authored Golden mass layout, no live game or Save.
const LAYOUT := "res://art/pve_direct_map/realm30_production_layouts.json"
class ProductionWorld extends SectIsometricWorldV1:
    var actual_placements: Array[Dictionary] = []
    var composition_built := false
    func configure_production(realm: int, plan: Dictionary) -> void:
        configure_pve_landscape(realm)
        pve_realm_art_profile = pve_realm_art_profile.duplicate(true)
        pve_realm_art_profile["golden_masses"] = plan["golden_masses"]
        pve_realm_art_profile["golden_landmarks"] = plan["golden_landmarks"]
        # Preserve the original biome's ground/material/hazard shader. Use
        # grouped art composition independently of the old Golden ground flag.
        pve_realm_art_profile["status"] = "realm30_art_production_candidate"
    func _pve_realm_candidate_scenery() -> Array[Dictionary]:
        if composition_built:
            return actual_placements
        var resolved: Array = []
        var taken: Dictionary = {}
        for raw: Array in pve_realm_art_profile["golden_landmarks"]:
            var desired := Vector2i(int(raw[1]), int(raw[2]))
            var chosen := Vector2i(-1,-1)
            var best := INF
            for dy in range(-15,16):
                for dx in range(-15,16):
                    var cell := desired + Vector2i(dx,dy)
                    var pos := Vector2(cell)
                    if taken.has(cell) or not Rect2i(2,2,188,188).has_point(cell):
                        continue
                    if _pve_golden_arena_clearance(pos) < 0.92 or _pve_visual_camp_distance(pos) < 12.0 or _pve_visual_trail_distance(pos) < 2.0 or _pve_biome_pool_alpha(pos) > 0.25:
                        continue
                    var distance := float(dx*dx+dy*dy)
                    if distance < best:
                        best = distance
                        chosen = cell
            if chosen.x >= 0:
                taken[chosen] = true
                resolved.append([raw[0],chosen.x,chosen.y,raw[3]])
        pve_realm_art_profile["golden_landmarks"] = resolved
        actual_placements = _pve_golden_scenery()
        composition_built = true
        return actual_placements
func _initialize() -> void:
    call_deferred("_run")
func _shot(viewport: SubViewport, world: SectIsometricWorldV1, point: Vector2, zoom: float, path: String) -> bool:
    world.camera.position = SectIsometricWorldV1.project(point)
    world.camera.zoom = Vector2.ONE * zoom
    world.camera.force_update_scroll()
    world.call("_update_chunks")
    world.queue_redraw()
    for i in range(4):
        await process_frame
        await RenderingServer.frame_post_draw
    var im := viewport.get_texture().get_image()
    return im != null and im.get_size() == Vector2i(1280,720) and im.save_png(path) == OK
func _run() -> void:
    var args := OS.get_cmdline_user_args()
    if args.size() != 3 or DisplayServer.get_name() == "headless":
        quit(2)
        return
    var out := args[0]
    var first := int(args[1])
    var last := int(args[2])
    DirAccess.make_dir_recursive_absolute(out)
    var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT))
    for realm in range(first,last+1):
        var key := "R%02d" % realm
        var plan: Dictionary = catalog["maps"][key]
        var vp := SubViewport.new()
        vp.size = Vector2i(1280,720)
        vp.world_2d = World2D.new()
        vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
        root.add_child(vp)
        var world := ProductionWorld.new()
        world.configure_production(realm,plan)
        vp.add_child(world)
        world.set_process(false)
        if world.actual_placements.is_empty():
            push_error("No authored placements " + key)
            quit(3)
            return
        var hero: Array = world.pve_realm_art_profile["golden_landmarks"]
        if hero.is_empty():
            push_error("No safe hero site " + key)
            quit(3)
            return
        if not await _shot(vp,world,Vector2(95.5,95.5),0.115,out.path_join(key+"_full.png")):
            quit(4)
            return
        var detail := Vector2(float(hero[0][1]),float(hero[0][2]))
        if not await _shot(vp,world,detail,0.55,out.path_join(key+"_detail.png")):
            quit(4)
            return
        var placements: Array = []
        for item: Dictionary in world.actual_placements:
            var cell: Vector2i = item["cell"]
            placements.append({"id":item["id"],"cell":[cell.x,cell.y],"height":item["height"],"scale":item["scale"],"flip_h":item.get("flip_h",false)})
        var row := {"schema":"tmb.realm30.native_map.v1","source_sha":OS.get_environment("GITHUB_SHA"),"realm":realm,"name":plan["name"],"map_id":plan["map_id"],"route_id":plan["route_id"],"art_direction":plan["art_direction"],"ground":plan["ground"],"grid":[192,192],"art_only":true,"physical_activation":false,"canonical_gameplay_changed":false,"source_profile":world.pve_realm_art_profile,"actual_placements":placements,"atlas_draw_receipt":world.pve_world_atlas_receipt(),"detail_camera_cell":[detail.x,detail.y],"overview":key+"_full.png","detail":key+"_detail.png","overview_sha256":FileAccess.get_sha256(out.path_join(key+"_full.png")),"detail_sha256":FileAccess.get_sha256(out.path_join(key+"_detail.png"))}
        var f := FileAccess.open(out.path_join(key+"_map.json"),FileAccess.WRITE)
        f.store_string(JSON.stringify(row,"\t"))
        f.close()
        print("REALM30_PRODUCED ",key," ",plan["name"]," placements=",placements.size())
        vp.queue_free()
        await process_frame
        await process_frame
    quit(0)
