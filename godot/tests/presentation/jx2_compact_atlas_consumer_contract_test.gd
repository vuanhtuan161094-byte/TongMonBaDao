extends SceneTree
## Focused Godot contract test (synthetic texture; not art or Web evidence).
const Consumer = preload("res://src/presentation/p3/jx2_compact_atlas_consumer.gd")

func _initialize() -> void:
	var image := Image.create(300, 220, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var page := ImageTexture.create_from_image(image)
	var view := Consumer.new()
	root.add_child(view)
	var row := {
		"family": "MA_STD", "weapon_id": 3, "action": "guard",
		"pixel_density": 2, "logical_tile": [384, 320],
		"logical_pivot": [192, 235], "physical_pivot": [384, 470],
		"logical_trim_origin": [177, 134], "physical_trim_origin": [354, 268],
		"logical_trim_size": [64, 104], "physical_atlas_size": [300, 220],
		"frames": 2, "interval_raw": 160.0,
		"physical_frame_rects": [[2, 2, 128, 208], [134, 2, 128, 208]]
	}
	var ok := view.configure_clip(page, row)
	ok = ok and view.logical_destination() == Rect2(-15, -101, 64, 104)
	ok = ok and view.source_interval_ms() == 160.0 and view.frame_count() == 2
	ok = ok and view.source_identity().get("weapon_id") == 3
	ok = ok and view.set_source_frame(1)
	ok = ok and not view.set_source_frame(2) and not view.visible
	var invalid := row.duplicate(true)
	invalid["physical_atlas_size"] = [150, 110]
	ok = ok and not view.configure_clip(page, invalid)
	ok = ok and view.configure_clip(page, row, 0)
	invalid = row.duplicate(true)
	invalid["physical_frame_rects"][1] = [200, 2, 128, 208]
	ok = ok and not view.configure_clip(page, invalid)
	view.queue_free()
	print("JX2_COMPACT_ATLAS_CONTRACT=", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
