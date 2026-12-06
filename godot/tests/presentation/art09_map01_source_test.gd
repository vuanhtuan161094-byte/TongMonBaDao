extends SceneTree

const SOURCE = preload("res://src/presentation/p3/art09_map01_source.gd")
const MANIFEST := "res://art/art09_map01/source_manifest.json"

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    var file := FileAccess.open(MANIFEST,FileAccess.READ)
    if file == null:
        push_error("ART09 source manifest missing")
        quit(1)
        return
    var manifest: Dictionary = JSON.parse_string(file.get_as_text())
    var sources: Dictionary = manifest["sources"]
    for kind in sources:
        var rec: Dictionary = sources[kind]
        var path := SOURCE.ROOT + str(rec["file"])
        var tex := SOURCE.texture_for(kind)
        if tex == null or FileAccess.get_sha256(path) != rec["sha256"]:
            push_error("ART09 source failed: "+str(kind))
            quit(1)
            return
        # The production draw callback does not hold a local reference until render.
        var retained: WeakRef = weakref(tex) as WeakRef
        var original_rid: RID = tex.get_rid()
        tex = null
        if retained.get_ref() == null:
            push_error("ART09 texture freed after draw scope: "+str(kind))
            quit(1)
            return
        tex = SOURCE.texture_for(kind)
        if tex == null or tex.get_rid() != original_rid:
            push_error("ART09 texture lifetime/RID changed: "+str(kind))
            quit(1)
            return
        var anchor := SOURCE.anchor_for(kind)
        if anchor.x < 0 or anchor.y < 0 or anchor.x > tex.get_width() or anchor.y > tex.get_height():
            push_error("ART09 ground anchor invalid: "+str(kind))
            quit(1)
            return
    if sources.size() != 6 or SOURCE.ACCENTS.size() != 16:
        push_error("ART09 import scope changed")
        quit(1)
        return
    print("ART09 MAP01 SOURCE PASS: 6 original sprites, retained texture RIDs, 16 existing accent slots")
    quit(0)
