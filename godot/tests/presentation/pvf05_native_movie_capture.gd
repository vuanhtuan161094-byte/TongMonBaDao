extends SceneTree
const FIXTURE = preload("res://tests/simulation/pvf05_tactical_fixture.gd")

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    var args := OS.get_cmdline_user_args()
    var out := str(args[0]) if not args.is_empty() else "user://pvf05_native"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
    var stage := Node2D.new()
    root.add_child(stage)
    var background := ColorRect.new()
    background.color = Color("152b28")
    background.size = Vector2(1280,720)
    stage.add_child(background)
    var header := Label.new()
    header.position = Vector2(36,18)
    header.add_theme_font_size_override("font_size",24)
    header.add_theme_color_override("font_color",Color("f2dfac"))
    stage.add_child(header)
    var note := Label.new()
    note.position = Vector2(38,52)
    note.text = "PVF05 · Runtime fixture · AI AUTO / HOLD · Native battle, not earned progression"
    note.add_theme_font_size_override("font_size",14)
    stage.add_child(note)
    var presenter := B3CareCombatV5Presenter.new()
    presenter.stage_rect = Rect2(34,90,868,585)
    presenter.enable_source_vl_art = true
    presenter.enable_source_a_combat_visuals = true
    presenter.draw_pilot_ground = true
    stage.add_child(presenter)
    var hud := V63CombatHudV1.new()
    hud.position = Vector2(922,96)
    hud.size = Vector2(330,570)
    stage.add_child(hud)
    await process_frame
    for item in FIXTURE.CASES:
        var fixture: Dictionary = FIXTURE.build(str(item[0]),str(item[1]))
        if fixture.is_empty():
            push_error("PVF05_CAPTURE source unavailable")
            quit(1)
            return
        var battle: MapBattleV2 = fixture["battle"]
        var spec: Dictionary = fixture["spec"]
        header.text = "PVF05 · "+str(spec["name"])
        presenter.attach_session(battle)
        hud.set_authority(null,battle,false)
        for frame in range(12):
            await process_frame
        await RenderingServer.frame_post_draw
        if root.get_texture().get_image().save_png(out.path_join(str(spec["shape"])+"_warning.png"))!=OK:
            quit(1)
            return
        # Same actual battle snapshot; compact HUD must retain the warning.
        hud.set_compact_live(true)
        for frame in range(3):
            await process_frame
        var warning := hud.get("_event") as Label
        if warning == null or not warning.is_visible_in_tree() or warning.text.is_empty():
            push_error("FG03 compact warning missing: "+str(spec["shape"]))
            quit(1)
            return
        await RenderingServer.frame_post_draw
        if root.get_texture().get_image().save_png(out.path_join(str(spec["shape"])+"_compact_warning.png"))!=OK:
            quit(1)
            return
        hud.set_compact_live(false)
        var moved := false
        for tick in range(40):
            if battle.pending_casts.is_empty():
                break
            var old: Vector2 = battle.actors["hunter_0"]["position"]
            if not bool(battle.step().get("ok",false)):
                quit(1)
                return
            moved = moved or old!=battle.actors["hunter_0"]["position"]
            presenter.refresh_from_authority()
            hud.set_authority(null,battle,false)
            for frame in range(6):
                await process_frame
        if not moved or not battle.pending_casts.is_empty():
            push_error("PVF05_CAPTURE no evade or unresolved cast")
            quit(1)
            return
        for frame in range(12):
            await process_frame
        await RenderingServer.frame_post_draw
        if root.get_texture().get_image().save_png(out.path_join(str(spec["shape"])+"_after.png"))!=OK:
            quit(1)
            return
        print("PVF05_CAPTURE_CASE "+str(spec["shape"])+" "+str(battle.now))
    print("PVF05_NATIVE_CAPTURE_PASS cases=3 source=MapBattleV2 fixture_only=true")
    stage.queue_free()
    await process_frame
    quit(0)
