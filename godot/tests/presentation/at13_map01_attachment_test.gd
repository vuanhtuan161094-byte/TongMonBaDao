extends SceneTree
const BIND = preload("res://src/presentation/p3/at13_job_binding.gd")
const VIS = preload("res://src/presentation/p3/at13_worker_visual.gd")

func _init() -> void:
    call_deferred("_run")

func _fail(message: String) -> void:
    push_error("AT13 MAP01: "+message)
    quit(1)

func _run() -> void:
    if BIND.FOLDERS.size() != 8 or not BIND.build_index(null).is_empty():
        _fail("job resolver contract")
        return
    # Pure presentation policy: actual indoor work is hidden unless the
    # owner deliberately opened an approved, physically bound interior.
    for action: StringName in [&"REST",&"HEAL",&"CULTIVATE",&"TRAIN_BODY",&"BREAKTHROUGH",&"STUDY"]:
        if not BIND.map_actor_indoor(action,{},&"residence",false):
            _fail("indoor action visible "+str(action))
            return
    if BIND.map_actor_indoor(&"IDLE",{},&"courtyard",false) or BIND.map_actor_indoor(&"WORK_MINING",BIND.row("mining","work","mine",true),&"mine",true):
        _fail("outdoor activity hidden")
        return
    if not BIND.map_actor_indoor(&"WORK_ALCHEMY",BIND.row("alchemy","work","hall",false),&"alchemy_hall",true):
        _fail("unopened indoor job visible")
        return
    if not BIND.map_actor_indoor(&"IDLE",{},&"spirit_field",false,true,false) or BIND.map_actor_indoor(&"IDLE",{},&"spirit_field",false,true,true):
        _fail("field roof policy")
        return
    if not BIND.map_actor_indoor(&"WORK_FORGING",BIND.row("forging","work","forge",false),&"forge",true,false,false,true,false) or BIND.map_actor_indoor(&"WORK_FORGING",BIND.row("forging","work","forge",false),&"forge",true,false,false,true,true):
        _fail("forge roof policy")
        return
    var actor := ModularDiscipleActor.new()
    root.add_child(actor)
    var original := actor.fallback_visual.visible
    for job in BIND.FOLDERS:
        var folder := str(BIND.FOLDERS[job])
        for key in ["idle","work","cargo","job_icon"]:
            if VIS.texture_for(folder,key) == null:
                _fail("missing "+folder+"/"+key)
                return
        var walk := VIS.texture_for(folder,"walk")
        if (walk != null) != (job in ["mining","forestry"]):
            _fail("walk fallback "+folder)
            return
        VIS.sync_actor(actor,BIND.row(job,"work","test_only",false),true)
        var node := actor.get_node_or_null("AT13WorkerVisual")
        if node == null or node.get("job") != folder or actor.fallback_visual.visible:
            _fail("visual attachment "+folder)
            return
        VIS.sync_actor(actor,{},false)
        if actor.has_node("AT13WorkerVisual") or actor.fallback_visual.visible != original:
            _fail("visual cleanup "+folder)
            return
        var moving_row:=BIND.row(job,"move","test_only",true)
        moving_row["moving"]=true
        VIS.sync_actor(actor,moving_row,true)
        if actor.has_node("AT13WorkerVisual")!=(walk!=null):
            _fail("moving body fallback "+folder)
            return
        moving_row["moving"]=false
        VIS.sync_actor(actor,moving_row,true)
        if actor.has_node("AT13WorkerVisual") or actor.current_clip!=DiscipleActorVisualCatalog.CLIP_IDLE:
            _fail("stationary shared idle "+folder)
            return
    # Real logistics keeps the ordinary body; unsupported goods must not
    # receive a fabricated ore/wood prop.
    var haul := BIND.logistics_row("linh_moc",true,"warehouse")
    if not (haul["cargo_only"] and haul["cargo"] and haul["job"] == BIND.FOLDERS["forestry"]):
        _fail("logistics commodity binding")
        return
    VIS.sync_actor(actor,haul,true)
    var cargo_node := actor.get_node_or_null("AT13WorkerVisual")
    if cargo_node == null or not bool(cargo_node.get("cargo_only")) or actor.fallback_visual.visible != original:
        _fail("logistics generic body / cargo attachment")
        return
    VIS.sync_actor(actor,BIND.logistics_row("unknown_resource",true,"gate"),true)
    if actor.has_node("AT13WorkerVisual") or actor.fallback_visual.visible != original:
        _fail("unsupported logistics commodity fallback")
        return
    # The existing native MAP01 bridge must normalize real imported pixels
    # back to the unchanged authored source canvas for male/female bodies.
    # This tests actual imported resources, not invented job admission.
    for sex: String in ["male","female"]:
        var baked:=ModularDiscipleActor.new()
        if not baked.set_baked_visual(SectASCharCandidateBridgeV1.scene_for("dual_blade",sex),true):
            _fail("native premium missing actual "+sex+" body")
            return
        root.add_child(baked)
        await process_frame
        baked.baked_sprite.play(&"idle_front")
        baked.baked_sprite.set_frame_and_progress(0,0.0)
        baked.baked_sprite.call("refresh_native_registration")
        var receipt: Dictionary=baked.baked_sprite.call("native_registration_receipt")
        if receipt.get("authored",[])!=[384.0,384.0] or int(receipt.get("visible_props",0))!=2 or float(receipt.get("foot_error_px",99.0))>0.01 or float(receipt.get("grip_error_world_px",99.0))>0.01:
            _fail("native premium source registration "+sex+" "+JSON.stringify(receipt))
            return
        baked.baked_sprite.flip_h=true
        baked.baked_sprite.call("refresh_native_registration")
        receipt=baked.baked_sprite.call("native_registration_receipt")
        if not bool(receipt.get("mirrored",false)) or float(receipt.get("grip_error_world_px",99.0))>0.01:
            _fail("native premium mirror registration "+sex)
            return
        print("MAP01_NATIVE_PREMIUM_IMPORT_PASS ",sex," ",JSON.stringify(receipt))
        for pair: Array in [[Vector2(0,1),"front"],[Vector2(1,0),"right"],[Vector2(0,-1),"back"],[Vector2(-1,0),"left"]]:
            baked.play_walk_for_delta(Vector2(pair[0]))
            var expected_walk:=StringName("walk_"+str(pair[1]))
            if baked.baked_sprite.animation!=expected_walk or baked.baked_sprite.sprite_frames.get_frame_count(expected_walk)<2 or not baked.baked_sprite.is_playing():
                _fail("authored shared walk "+sex+" "+str(pair[1]))
                return
            baked.play_map_idle()
            var expected_idle:=StringName("idle_"+str(pair[1]))
            if baked.baked_sprite.animation!=expected_idle or baked.baked_sprite.sprite_frames.get_frame_count(expected_idle)<2 or not baked.baked_sprite.is_playing():
                _fail("authored shared idle "+sex+" "+str(pair[1]))
                return
        VIS.sync_actor(baked,BIND.row("herbalism","work","field",true),true)
        if baked.baked_sprite.visible:
            _fail("work did not attach occupational body")
            return
        var fallback_row:=BIND.row("herbalism","move","field",true)
        fallback_row["moving"]=true
        VIS.sync_actor(baked,fallback_row,true)
        if baked.has_node("AT13WorkerVisual") or not baked.baked_sprite.visible or baked.baked_sprite.animation!=&"walk_left":
            _fail("work to shared walk did not restore authored body")
            return
        var played: Dictionary={}
        for sample in range(8):
            await create_timer(0.10).timeout
            played[baked.baked_sprite.frame]=true
        if played.size()<2:
            _fail("shared walking source frames did not advance")
            return
        fallback_row["moving"]=false
        VIS.sync_actor(baked,fallback_row,true)
        if baked.baked_sprite.animation!=&"idle_left":
            _fail("shared walk to idle transition")
            return
        baked.queue_free()
        await process_frame
    actor.queue_free()
    await process_frame
    print("AT13_MAP01_ASSET_AND_ATTACHMENT_PASS 8 jobs, 2 occupational walks, 6 shared locomotion fallbacks; indoor/roof policy and actual AS-CHAR frame playback")
    quit(0)
