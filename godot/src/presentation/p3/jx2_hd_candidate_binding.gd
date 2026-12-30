extends Node2D
## Opt-in exact-source JX2 candidate binding. Not a canonical equipment resolver.
## Mount at the original logical foot with the same authored world scale.
## No independent animation clock; the existing caller supplies native frame indices.
const Consumer = preload("res://src/presentation/p3/jx2_compact_atlas_consumer.gd")
const SCHEMA := "jx2-hd-private-v1"
var _consumer: Node2D
var _baseline: CanvasItem
var _baseline_was_visible := true
var _catalog: Dictionary = {}
var _directory := ""
var _active_key := ""
var _active_rgba_bytes := 0
var _active_frame := -1
var _active_row: Dictionary = {}
var last_load_usec := 0

func _ready() -> void:
	_ensure_consumer()

func _ensure_consumer() -> void:
	if not is_instance_valid(_consumer):
		_consumer = Consumer.new()
		add_child(_consumer)
		_consumer.hide()

func open_catalog(path: String) -> bool:
	rollback()
	_catalog.clear()
	_directory = ""
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return false
	if parsed.get("schema") != SCHEMA or not parsed.get("entries") is Dictionary:
		return false
	_catalog = parsed["entries"]
	_directory = path.get_base_dir()
	return true

## Explicitly bind the approved source key, identity and existing visual.
## expected must come from caller's exact compatible asset mapping, not a
## fuzzy family match. Baked outfit and held weapon combinations are atomic.
## No auto-mapping or extra weapon child. Directional candidates require exact yaw identity.
func activate(key: String, expected: Dictionary, baseline: CanvasItem, frame_index: int) -> bool:
	rollback()
	_ensure_consumer()
	if not is_instance_valid(baseline) or baseline == self or baseline.is_ancestor_of(self) or is_ancestor_of(baseline):
		return false
	var entry: Variant = _catalog.get(key)
	if not entry is Dictionary or not entry.get("row") is Dictionary:
		return false
	var row: Dictionary = entry["row"]
	for field in ["family", "action", "weapon_id", "source_sha256", "frames", "interval_raw"]:
		if not row.has(field) or not expected.has(field) or expected[field] != row[field]:
			return false
	for field in ["id", "parts", "source_clip"]:
		if row.has(field) and (not expected.has(field) or expected[field] != row[field]):
			return false
	for field in ["direction_id", "camera_yaw_rad", "profile"]:
		if row.has("direction_id") or expected.has("direction_id"):
			if not row.has(field) or not expected.has(field) or row[field] != expected[field]:
				return false
	var digest := str(row.get("sha256", ""))
	if digest.length() != 64:
		return false
	for i in range(digest.length()):
		if not "0123456789abcdef".contains(digest.substr(i, 1)):
			return false
	var relative := "pages/" + digest + ".bin"
	if entry.get("file") != relative:
		return false
	# Drop the old HD texture before loading a new clip. Only metadata is retained.
	var t0 := Time.get_ticks_usec()
	var data := FileAccess.get_file_as_bytes(_directory.path_join(relative))
	if data.is_empty() or data.size() != int(entry.get("encoded_bytes", -1)):
		return false
	var hashing := HashingContext.new()
	if hashing.start(HashingContext.HASH_SHA256) != OK or hashing.update(data) != OK:
		return false
	if hashing.finish().hex_encode() != digest:
		return false
	var image := Image.new()
	if image.load_png_from_buffer(data) != OK:
		return false
	var size: Array = row.get("physical_atlas_size", [])
	if size.size() != 2 or image.get_width() != int(size[0]) or image.get_height() != int(size[1]):
		return false
	if image.get_width() > 4096 or image.get_height() > 4096:
		return false
	var bytes := image.get_width() * image.get_height() * 4
	if bytes != int(entry.get("rgba_bytes", -1)):
		return false
	var texture := ImageTexture.create_from_image(image)
	if not _consumer.call("configure_clip", texture, row, frame_index):
		return false
	_baseline = baseline
	_baseline_was_visible = baseline.visible
	_baseline.hide()
	_active_key = key
	_active_frame = frame_index
	_active_row = row.duplicate(true)
	_active_rgba_bytes = bytes
	last_load_usec = Time.get_ticks_usec() - t0
	return true

func set_source_frame(frame_index: int) -> bool:
	if _active_key.is_empty():
		return false
	if not is_instance_valid(_baseline) or not _consumer.call("set_source_frame", frame_index):
		rollback()
		return false
	_active_frame = frame_index
	return true

## Explicitly selected same-clock direction or source slot assembly only.
## The caller owns canonical IDs, action mapping, and time semantics.
func switch_same_clock(key: String, expected: Dictionary) -> bool:
	if _active_key.is_empty() or not is_instance_valid(_baseline):
		rollback()
		return false
	var entry: Variant = _catalog.get(key)
	if not entry is Dictionary or not entry.get("row") is Dictionary:
		rollback()
		return false
	var row: Dictionary = entry["row"]
	for field in ["family", "weapon_id", "action", "source_sha256", "source_clip", "frames", "interval_raw", "profile"]:
		if not _active_row.has(field) or not row.has(field) or _active_row[field] != row[field]:
			rollback()
			return false
	if not row.has("direction_id") or not _active_row.has("direction_id"):
		rollback()
		return false
	var baseline: CanvasItem = _baseline
	var frame_index := _active_frame
	return activate(key, expected, baseline, frame_index)

func active_receipt() -> Dictionary:
	return {"key": _active_key, "source_frame": _active_frame, "active_rgba_bytes": _active_rgba_bytes,
		"page_decode_upload_cpu_usec": last_load_usec, "active_pages": 0 if _active_key.is_empty() else 1}

func rollback() -> void:
	if is_instance_valid(_consumer):
		_consumer.call("clear_clip")
	if is_instance_valid(_baseline):
		_baseline.visible = _baseline_was_visible
	_baseline = null
	_active_key = ""
	_active_frame = -1
	_active_row.clear()
	_active_rgba_bytes = 0
	last_load_usec = 0

func _exit_tree() -> void:
	rollback()
