extends SceneTree
# Actual Godot landscape-only render using the same R01 renderer, atlas,
# camera and shadows. No actors, simulated progress, Save or live route claims.
func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    if DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args().is_empty():
        push_error("Realm art batch requires actual GUI and output directory")
        quit(1)
        return
    var out:=str(OS.get_cmdline_user_args()[0])
    DirAccess.make_dir_recursive_absolute(out)
    var receipts: Array[Dictionary]=[]
    for realm in range(2,31):
        var viewport:=SubViewport.new()
        viewport.size=Vector2i(1280,720)
        viewport.world_2d=World2D.new()
        viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
        root.add_child(viewport)
        var world:=SectIsometricWorldV1.new()
        world.configure_pve_landscape(realm)
        viewport.add_child(world)
        world.set_process(false)
        if world.pve_realm_art_profile.is_empty():
            push_error("Missing realm profile "+str(realm))
            quit(1)
            return
        world.camera.position=SectIsometricWorldV1.project(Vector2(95.5,95.5))
        world.camera.zoom=Vector2.ONE*0.115
        world.camera.force_update_scroll()
        world.call("_update_chunks")
        world.queue_redraw()
        for frame in range(3):
            await process_frame
            await RenderingServer.frame_post_draw
        var overview:=viewport.get_texture().get_image()
        var overview_name:="R%02d_full.png"%realm
        if overview==null or overview.save_png(out.path_join(overview_name))!=OK:
            push_error("Realm overview failed "+str(realm))
            quit(1)
            return
        world.set_pve_camera(Vector2(43,48),0.55)
        world.camera.force_update_scroll()
        world.queue_redraw()
        for frame in range(3):
            await process_frame
            await RenderingServer.frame_post_draw
        var detail:=viewport.get_texture().get_image()
        var detail_name:="R%02d_detail.png"%realm
        if detail==null or detail.save_png(out.path_join(detail_name))!=OK:
            push_error("Realm close-up failed "+str(realm))
            quit(1)
            return
        var receipt:=world.pve_world_atlas_receipt()
        if int(receipt["pages"])!=4 or (receipt["drawn_ids"] as Array).size()<8:
            push_error("Realm atlas consumption failed "+str(realm))
            quit(1)
            return
        var row: Dictionary=world.pve_realm_art_profile.duplicate(true)
        row["actual_draw_receipt"]=receipt
        row["overview"]=overview_name
        row["detail"]=detail_name
        receipts.append(row)
        print("PVE_REALM_ART_CANDIDATE R%02d "%realm+str(row["name"])+" drawn="+str((receipt["drawn_ids"] as Array).size()))
        viewport.queue_free()
        await process_frame
        await process_frame
    var file:=FileAccess.open(out.path_join("realm_art_receipt.json"),FileAccess.WRITE)
    if file==null:
        quit(1)
        return
    file.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"scope":"layout candidates only; not playable maps","count":receipts.size(),"profiles":receipts},"  "))
    file.close()
    print("PVE_REALM_ART_BATCH_PASS candidates=",receipts.size())
    quit(0)
