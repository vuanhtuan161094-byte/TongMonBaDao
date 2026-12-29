extends Node2D
## Opt-in JX2 R1/R2 candidate atlas consumer. Not a canonical actor mapping.
## The caller owns the exact family/outfit/weapon/action/facing selection and
## source frame clock. Never infer a direction or substitute an equipment ID.
## R1/R2 weapon clips already contain the weapon: do not add a second prop.
## Coordinates: logical destination = physical crop/density - logical pivot.
## Preserve the parent's existing foot position and presentation scale.

var _page: Texture2D
var _regions: Array[Rect2] = []
var _destination := Rect2()
var _frame := -1
var _interval_ms := 0.0
var _source_identity: Dictionary = {}

static func _pair(raw: Variant) -> Vector2:
	if not raw is Array or raw.size() != 2:
		return Vector2(INF, INF)
	for value in raw:
		if not (value is int or value is float):
			return Vector2(INF, INF)
	return Vector2(float(raw[0]), float(raw[1]))

static func _rect(raw: Variant) -> Rect2:
	if not raw is Array or raw.size() != 4:
		return Rect2(Vector2(INF, INF), Vector2.ZERO)
	var a := _pair(raw.slice(0, 2))
	var b := _pair(raw.slice(2, 4))
	return Rect2(a, b)

static func _positive_integer_pair(value: Vector2) -> bool:
	return value.is_finite() and value.x > 0.0 and value.y > 0.0 and value == value.floor()

func clear_clip() -> void:
	_page = null
	_regions.clear()
	_destination = Rect2()
	_frame = -1
	_interval_ms = 0.0
	_source_identity.clear()
	hide()
	queue_redraw()

## Fail closed on invalid data; leave the caller's original visual untouched.
## Page must be imported at exact physical size, never silently downscaled.
## expected_sha256 is checked by the private staging tool before Godot import.
## Use an explicit manifest row, not a fuzzy match by display name.
func configure_clip(page: Texture2D, row: Dictionary, frame_index: int = 0) -> bool:
	clear_clip()
	if page == null or float(row.get("pixel_density", 0)) != 2.0:
		return false
	var density := 2.0
	var tile := _pair(row.get("logical_tile", []))
	var pivot := _pair(row.get("logical_pivot", []))
	var trim := _pair(row.get("logical_trim_origin", []))
	var extent := _pair(row.get("logical_trim_size", []))
	var physical_trim := _pair(row.get("physical_trim_origin", []))
	var physical_pivot := _pair(row.get("physical_pivot", []))
	var page_size := _pair(row.get("physical_atlas_size", []))
	if tile != Vector2(384, 320) or pivot != Vector2(192, 235):
		return false
	if not trim.is_finite() or not extent.is_finite() or not physical_trim.is_finite() or not physical_pivot.is_finite():
		return false
	if extent.x <= 0.0 or extent.y <= 0.0 or trim.x < 0.0 or trim.y < 0.0:
		return false
	if trim.x + extent.x > tile.x or trim.y + extent.y > tile.y:
		return false
	if physical_trim != trim * density or physical_pivot != pivot * density:
		return false
	if not _positive_integer_pair(page_size) or page_size != page.get_size() or maxf(page_size.x, page_size.y) > 4096.0:
		return false
	var raw_regions: Variant = row.get("physical_frame_rects", [])
	var count := int(row.get("frames", 0))
	var interval := float(row.get("interval_raw", 0.0))
	if not raw_regions is Array or raw_regions.size() != count or count <= 0 or frame_index < 0 or frame_index >= count:
		return false
	if not is_finite(interval) or interval <= 0.0:
		return false
	var checked: Array[Rect2] = []
	for raw in raw_regions:
		var region := _rect(raw)
		if not region.position.is_finite() or not _positive_integer_pair(region.size):
			return false
		if region.position.x < 0.0 or region.position.y < 0.0 or region.position != region.position.floor():
			return false
		if region.end.x > page_size.x or region.end.y > page_size.y or region.size != extent * density:
			return false
		checked.append(region)
	_page = page
	_regions = checked
	_destination = Rect2(trim - pivot, extent)
	_interval_ms = interval
	_frame = frame_index
	# Preserve original keys exactly. No Save or gameplay writes.
	for key in ["kind", "id", "family", "parts", "weapon_id", "action", "source_clip", "source_sha256", "atlas", "sha256"]:
		if row.has(key):
			_source_identity[key] = row[key]
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	show()
	queue_redraw()
	return true

## Advance by the already-authoritative native frame index. The adapter
## has no independent timer, interpolation, direction remapping or events.
func set_source_frame(frame_index: int) -> bool:
	if _page == null or frame_index < 0 or frame_index >= _regions.size():
		clear_clip()
		return false
	if frame_index != _frame:
		_frame = frame_index
		queue_redraw()
	return true

func frame_count() -> int:
	return _regions.size()

func source_interval_ms() -> float:
	return _interval_ms

func logical_destination() -> Rect2:
	return _destination

func source_identity() -> Dictionary:
	return _source_identity.duplicate(true)

func _draw() -> void:
	if _page == null or _frame < 0 or _frame >= _regions.size():
		return
	draw_texture_rect_region(_page, _destination, _regions[_frame], Color.WHITE, false, true)
