extends Node2D
## Private exact-source fixture. Run this scene only in a staged review build.
## No canonical actor/equipment assignment, no gameplay or Save.
const Binding = preload("res://src/presentation/p3/jx2_hd_candidate_binding.gd")
const CATALOG_PATH := "res://private_jx2_r4/catalog.json"
const BASE := "res://private_jx2_r4/"
const ACTIONS := ["guard", "run", "critical"]
const OUTFIT_ACTIONS := ["guard", "run", "attack"]
const OUTFITS := ["CF02-05", "CF02-11", "FM_SEX"]
var _catalog: Dictionary = {}
var _entries: Dictionary = {}
var _before: Sprite2D
var _fallback: Sprite2D
var _outfit_fallback: Sprite2D
var _binding: Node2D
var _outfit_binding: Node2D
var _base_texture: AtlasTexture
var _row: Dictionary = {}
var _outfit_row: Dictionary = {}
var _base_rects: Array = []
var _status: Label
var _weapon := 3
var _action := 0
var _outfit := 0
var _ms := 0.0
var _ready_for_play := false
var _hd := true

func _ready() -> void:
	set_process(false)
	_label("JX2 HD R4 | exact-source Godot fixture (not live gameplay)", Vector2(30,18))
	_label("Original Practical", Vector2(110,94))
	_label("HD compact 2x", Vector2(730,94))
	_label("Native outfit candidate (unarmed, no A/B)", Vector2(30,400))
	_status = _label("Loading verified private source...", Vector2(30,680))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
	if not parsed is Dictionary or not parsed.get("entries") is Dictionary:
		_status.text = "BLOCKED: private catalog missing or invalid"
		return
	_catalog = parsed
	_entries = parsed["entries"]
	var left := _anchor(Vector2(320,340), 1.0)
	var right := _anchor(Vector2(960,340), 1.0)
	var bottom := _anchor(Vector2(280,650), 1.1)
	_before = _sprite(left)
	_fallback = _sprite(right)
	_outfit_fallback = _sprite(bottom)
	_binding = Binding.new()
	right.add_child(_binding)
	_outfit_binding = Binding.new()
	bottom.add_child(_outfit_binding)
	if not _binding.call("open_catalog", CATALOG_PATH) or not _outfit_binding.call("open_catalog", CATALOG_PATH):
		_status.text = "BLOCKED: binding catalog"
		return
	_button("Weapon 1 / 3", Vector2(30,50), _switch_weapon)
	_button("Action", Vector2(180,50), _switch_action)
	_button("Outfit", Vector2(300,50), _switch_outfit)
	_button("HD / rollback", Vector2(420,50), _switch_hd)
	_draw_icon_pairs()
	_refresh()

func _label(value: String, at: Vector2) -> Label:
	var node := Label.new()
	node.text = value
	node.position = at
	add_child(node)
	return node

func _button(value: String, at: Vector2, action: Callable) -> void:
	var node := Button.new()
	node.text = value
	node.position = at
	node.pressed.connect(action)
	add_child(node)

func _anchor(at: Vector2, visual_scale: float) -> Node2D:
	var node := Node2D.new()
	node.position = at
	node.scale = Vector2.ONE * visual_scale
	add_child(node)
	return node

func _sprite(parent: Node2D) -> Sprite2D:
	var node := Sprite2D.new()
	node.centered = false
	node.position = Vector2(-192,-235)
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	parent.add_child(node)
	return node

func _verified_texture(record: Dictionary, webp: bool = false) -> ImageTexture:
	var digest := str(record.get("sha256", ""))
	var ext := ".webp" if webp else ".bin"
	if digest.length() != 64 or record.get("file") != "pages/" + digest + ext:
		return null
	for i in range(digest.length()):
		if not "0123456789abcdef".contains(digest.substr(i,1)):
			return null
	var raw := FileAccess.get_file_as_bytes(BASE.path_join(str(record["file"])))
	var h := HashingContext.new()
	if raw.is_empty() or h.start(HashingContext.HASH_SHA256) != OK or h.update(raw) != OK:
		return null
	if h.finish().hex_encode() != digest:
		return null
	var image := Image.new()
	var result := image.load_webp_from_buffer(raw) if webp else image.load_png_from_buffer(raw)
	if result != OK:
		return null
	return ImageTexture.create_from_image(image)

func _region(raw: Array) -> Rect2:
	return Rect2(float(raw[0]), float(raw[1]), float(raw[2]), float(raw[3]))

func _refresh() -> void:
	_ready_for_play = false
	set_process(false)
	_binding.call("rollback")
	_outfit_binding.call("rollback")
	_ms = 0.0
	var key := "R1/atlas/MA_STD_%02d_%s.png" % [_weapon, ACTIONS[_action]]
	var outfit_key := "R2/atlas/%s_%s.png" % [OUTFITS[_outfit], OUTFIT_ACTIONS[_action]]
	var entry: Dictionary = _entries.get(key, {})
	var outfit_entry: Dictionary = _entries.get(outfit_key, {})
	if entry.is_empty() or outfit_entry.is_empty() or not entry.get("baseline") is Dictionary:
		_status.text = "BLOCKED: missing exact source keys"
		return
	_row = entry["row"]
	_outfit_row = outfit_entry["row"]
	var original: Dictionary = entry["baseline"]
	var texture := _verified_texture(original)
	if texture == null:
		_status.text = "BLOCKED: baseline hash or decode"
		return
	_base_rects = original["rects"]
	if _base_rects.size() != int(_row["frames"]):
		_status.text = "BLOCKED: baseline frame count"
		return
	_base_texture = AtlasTexture.new()
	_base_texture.atlas = texture
	_base_texture.region = _region(_base_rects[0])
	_base_texture.filter_clip = true
	_before.texture = _base_texture
	_fallback.texture = _base_texture
	_fallback.show()
	_outfit_fallback.texture = null
	_outfit_fallback.show()
	if not _outfit_binding.call("activate", outfit_key, _outfit_row, _outfit_fallback, 0):
		_status.text = "BLOCKED: outfit binding"
		return
	if _hd and not _binding.call("activate", key, _row, _fallback, 0):
		_status.text = "BLOCKED: HD binding; original preserved"
		return
	_ready_for_play = true
	_status.text = "%s | %s | HD=%s" % [key, outfit_key, str(_hd)]
	set_process(true)

func _process(delta: float) -> void:
	if not _ready_for_play:
		return
	_ms += delta * 1000.0
	var frame := int(floor(_ms / float(_row["interval_raw"]))) % int(_row["frames"])
	var outfit_frame := int(floor(_ms / float(_outfit_row["interval_raw"]))) % int(_outfit_row["frames"])
	_base_texture.region = _region(_base_rects[frame])
	if _hd and not _binding.call("set_source_frame", frame):
		_status.text = "BLOCKED: HD frame; original restored"
		_ready_for_play = false
		set_process(false)
		return
	if not _outfit_binding.call("set_source_frame", outfit_frame):
		_status.text = "BLOCKED: outfit frame"
		_ready_for_play = false
		set_process(false)

func _switch_weapon() -> void:
	_weapon = 1 if _weapon == 3 else 3
	_refresh()

func _switch_action() -> void:
	_action = (_action + 1) % ACTIONS.size()
	_refresh()

func _switch_outfit() -> void:
	_outfit = (_outfit + 1) % OUTFITS.size()
	_refresh()

func _switch_hd() -> void:
	_hd = not _hd
	_refresh()

func _draw_icon_pairs() -> void:
	_label("Exact-source equipment icons | original / HD", Vector2(560,400))
	var icons: Array = _catalog.get("icons", [])
	for i in range(icons.size()):
		var icon: Dictionary = icons[i]
		var identity: Dictionary = icon["identity"]
		var region := _region(identity["region"])
		for j in range(2):
			var record: Dictionary = icon["original"] if j == 0 else icon["hd"]
			var texture := _verified_texture(record, true)
			if texture == null or region.end.x > texture.get_width() or region.end.y > texture.get_height():
				_label("ICON FAIL", Vector2(560+i*130, 455+j*74))
				continue
			var crop := AtlasTexture.new()
			crop.atlas = texture
			crop.region = region
			crop.filter_clip = true
			var rect := TextureRect.new()
			rect.position = Vector2(560+i*130, 440+j*74)
			rect.size = Vector2(64,64)
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rect.texture = crop
			add_child(rect)
