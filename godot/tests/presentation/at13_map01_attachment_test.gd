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
    actor.queue_free()
    await process_frame
    print("AT13_MAP01_ASSET_AND_ATTACHMENT_PASS 8 jobs, 2 walk sets, 6 directional idle fallbacks")
    quit(0)
