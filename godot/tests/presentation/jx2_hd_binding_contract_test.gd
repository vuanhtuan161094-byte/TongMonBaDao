extends SceneTree
## Run with real private fixture catalog:
## godot --headless --path godot --script res://tests/presentation/jx2_hd_binding_contract_test.gd -- /private/catalog.json
## This is an isolated binding contract, not canonical gameplay or Web evidence.
const Binding = preload("res://src/presentation/p3/jx2_hd_candidate_binding.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		push_error("Provide one verified private catalog.json")
		quit(2)
		return
	var catalog_path := args[0]
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(catalog_path))
	if not parsed is Dictionary or not parsed.get("entries") is Dictionary:
		quit(2)
		return
	var entries: Dictionary = parsed["entries"]
	var anchor := Node2D.new()
	root.add_child(anchor)
	var original := Sprite2D.new()
	anchor.add_child(original)
	var binding := Binding.new()
	anchor.add_child(binding)
	var ok := binding.open_catalog(catalog_path)
	var count := 0
	for key in entries:
		var row: Dictionary = entries[key]["row"]
		var accepted: bool = binding.activate(key, row.duplicate(true), original, 0)
		ok = ok and accepted and not original.visible
		if not accepted:
			break
		var state: Dictionary = binding.active_receipt()
		ok = ok and state["active_pages"] == 1 and state["active_rgba_bytes"] == entries[key]["rgba_bytes"]
		for frame in range(int(row["frames"])):
			var frame_ok: bool = binding.set_source_frame(frame)
			ok = ok and frame_ok
		# Wrong identity must restore original, never retain old HD.
		if row.has("direction_id"):
			var wrong_direction := row.duplicate(true)
			wrong_direction["direction_id"] = "invalid-direction"
			var direction_rejected: bool = not binding.activate(key, wrong_direction, original, 0)
			ok = ok and direction_rejected and original.visible
			var last_frame := int(row["frames"]) - 1
			var direction_restored: bool = binding.activate(key, row, original, last_frame)
			ok = ok and direction_restored
			for other_key in entries:
				var other: Dictionary = entries[other_key]["row"]
				if other_key == key or other.get("direction_id", "") == row["direction_id"]:
					continue
				var matches := true
				for field in ["family", "weapon_id", "action", "source_sha256", "source_clip", "frames", "interval_raw", "profile", "id", "parts"]:
					matches = matches and other.get(field) == row.get(field)
				if not matches:
					continue
				var switched: bool = binding.switch_same_clock(other_key, other)
				ok = ok and switched and not original.visible and binding.active_receipt()["source_frame"] == last_frame
				break
		var wrong := row.duplicate(true)
		wrong["weapon_id"] = -100
		var rejected: bool = not binding.activate(key, wrong, original, 0)
		ok = ok and rejected and original.visible and binding.active_receipt()["active_pages"] == 0
		var again: bool = binding.activate(key, row, original, 0)
		var bad_frame: bool = not binding.set_source_frame(int(row["frames"]))
		ok = ok and again and bad_frame and original.visible
		count += 1
	binding.rollback()
	ok = ok and count == entries.size() and count > 0 and original.visible
	print("JX2_HD_PRIVATE_BINDING_CONTRACT=", "PASS" if ok else "FAIL", " clips=", count)
	anchor.queue_free()
	quit(0 if ok else 1)
