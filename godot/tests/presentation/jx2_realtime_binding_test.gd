extends SceneTree
# Isolated presentation contract. Never opens or fabricates a Save.
const Binding = preload("res://src/presentation/p3/jx2_realtime_native_binding.gd")

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var actor := ModularDiscipleActor.new()
    root.add_child(actor)
    var subject := DiscipleState.new({"id":"candidate_0016","name":"QA"})
    actor.configure(subject)
    var path := OS.get_environment("TMB_JX2_REALTIME_PALETTE")
    assert(not actor.install_jx2_realtime(subject,path))
    subject.equipped_items["weapon"]=ModularDiscipleActor.JX2_PILOT_ITEM
    assert(not actor.install_jx2_realtime(subject,"res://project.godot"))
    assert(actor.jx2_rt==null and actor.fallback_visual.visible)
    if path.is_empty():
        print("JX2 DEFAULT FALLBACK PASS (no private fixture)")
        actor.free()
        quit()
        return
    var item_state := subject.equipped_items.duplicate(true)
    var original_count := actor.get_child_count()
    var damaged := OS.get_environment("TMB_JX2_TEST_DAMAGED_PALETTE")
    if not damaged.is_empty():
        for attempt in 4:
            assert(not actor.install_jx2_realtime(subject,damaged))
            assert(actor.jx2_rt==null and actor.fallback_visual.visible)
            assert(actor.get_child_count()==original_count)
    for cycle in 3:
        actor.configure(subject)
        assert(actor.install_jx2_realtime(subject,path))
        assert(not actor.install_jx2_realtime(subject,path))
        var live := actor.jx2_rt as Binding
        assert(live.parts.size()==3 and live.visible and live.action=="idle")
        actor._refresh_placeholder_mode()
        assert(not actor.visual_root.visible and not actor.fallback_visual.visible)
        var foot := actor.position
        actor.play_walk_for_delta(Vector2.RIGHT)
        assert(live.action=="walk" and actor.position==foot)
        actor.hide()
        assert(not live.is_processing() and live.viewport.render_target_update_mode==SubViewport.UPDATE_DISABLED)
        actor.show()
        assert(live.is_processing())
        actor.set_native_map_lod(true,.1,Color.WHITE,false)
        assert(not live.visible and not actor.fallback_visual.visible)
        actor.set_native_map_lod(false,1.,Color.WHITE,false)
        actor.sync_action(&"COMBAT")
        assert(not live.visible and actor.fallback_visual.visible)
        actor.sync_action(&"IDLE")
        actor.set_jx2_realtime_job({"profession":"forestry","mode":"work"})
        assert(not live.visible and actor.fallback_visual.visible)
        actor.set_jx2_realtime_job({})
        assert(live.visible)
        subject.equipped_items.erase("weapon")
        actor.sync_action(&"IDLE")
        assert(not live.visible and actor.fallback_visual.visible)
        subject.equipped_items.assign(item_state)
        actor.sync_action(&"IDLE")
        assert(live.visible)
        for clip: String in ["idle","walk","run","meditation"]:
            assert(live.play_source(clip,"down"))
            for index in int(live.data.clips[clip].frames):
                live._pose(index)
                assert(live.frame==index)
        if cycle==2:
            actor.configure(DiscipleState.new({"id":"candidate_0020","name":"QA other"}))
            assert(not is_instance_valid(live) and actor.jx2_rt==null)
            assert(not actor.install_jx2_realtime(subject,path))
        actor.reset_for_reuse()
        assert(not is_instance_valid(live) and actor.get_child_count()==original_count)
        assert(actor.jx2_rt_actor==null and actor.jx2_rt_job.is_empty())
    assert(subject.equipped_items==item_state)
    actor.free()
    print("JX2 PRIVATE BINDING PASS 3 cycles, 63 poses per cycle, no Save")
    quit()
