extends SceneTree
# Run in the isolated export only. No Save, activation or simulated workers.
const Source = preload("res://src/presentation/p3/tsm05_native_source.gd")

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var host := Control.new()
    root.add_child(host)
    host.size = Vector2(1280,720)
    var source := Source.new()
    host.add_child(source)
    var ok := source.configure(host,Source.SOURCE_ROOT,true,true)
    if ok:
        print("G1 RESTORE PASS compounds=",source.manifest["compounds"].size()," ",source.manifest["activation"])
    else:
        push_error("G1 RESTORE FAIL "+source.source_error)
    host.free()
    quit(0 if ok else 1)
