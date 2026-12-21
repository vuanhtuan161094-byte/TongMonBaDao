class_name PveSectWorldViewV1
extends Control

signal move_ordered(actor_ids: Array, destination: Vector2)
signal selection_changed(actor_ids: Array)
signal hunt_policy_ordered(actor_ids: Array, policy: String)

const MINIMAP_MARGIN := 10.0
const MIN_ZOOM := 0.28
const MAX_ZOOM := 1.65
const APPROVED_REALM_ART := preload("res://src/presentation/p3/pve_approved_realm_art_v1.gd")
const APPROVED_ARRIVAL_SECONDS := 1.55

class InputOverlay:
	extends Control
	var event_handler: Callable
	var draw_handler: Callable

	func _gui_input(event: InputEvent) -> void:
		if event_handler.is_valid():
			event_handler.call(event)
		accept_event()

	func _draw() -> void:
		if draw_handler.is_valid():
			draw_handler.call(self)

var topology: Dictionary = {}
var battle: MapBattleV2
var population: Dictionary = {}
var camp_index := 0
var selected_actor_ids: Array[String] = []
var touch_group_select_enabled := false
var _selection_encounter_id := ""
var source_error := ""
var world: SectIsometricWorldV1
var prepare_world_call_count := 0
var topology_build_count := 0
var minimap_build_count := 0
var _cached_source_blob_sha := ""
var _cached_source_map := ""
var _cached_navigation: Dictionary = {}
var _cached_topology: Dictionary = {}
var _cached_minimap: Texture2D
var _approved_arrival_texture: Texture2D
var _approved_arrival_remaining := 0.0
var _container: SubViewportContainer
var _viewport: SubViewport
var _overlay: InputOverlay
var _p2_world_layer: Node2D
var _p2_fx_nodes: Dictionary = {}
var _p2_fx_atlases: Dictionary = {}
var _disciples: Dictionary = {}
var _view_rows: Dictionary = {}
var _zoom_in_button: Button
var _zoom_out_button: Button
var _hunt_auto_button: Button
var _hunt_hold_button: Button
var _hunt_group_select_button: Button
var _follow_button: Button
var follow_squad := false
var performance_logging_enabled := false
var performance_vfx_draw_count := 0
var performance_vfx_draw_usec_total := 0
var performance_vfx_draw_usec_max := 0
var _dragging := false
var _left_dragging := false
var _drag_position := Vector2.ZERO
var _drag_distance := 0.0
var _screen_touch_index := -1
var _screen_touch_map_start := false
var _screen_touch_start_position := Vector2.ZERO
var _screen_touch_drag_distance := 0.0
var _screen_touch_points: Dictionary = {}
var _screen_touch_pinching := false
var _screen_pinch_first_index := -1
var _screen_pinch_second_index := -1
var _screen_pinch_distance := 0.0
var _screen_pinch_midpoint := Vector2.ZERO

var camera_zoom: float:
	get: return world.camera.zoom.x if world != null and world.camera != null else 0.0
	set(value):
		if world != null and world.camera != null:
			world.camera.zoom = Vector2.ONE*clampf(value,MIN_ZOOM,MAX_ZOOM)
			world._update_chunks()
			_queue_overlay_redraw()

var camera_center: Vector2:
	get: return SectIsometricWorldV1.inverse(world.camera.position) if world != null and world.camera != null else Vector2.ZERO
	set(value):
		if world != null and world.camera != null:
			world.camera.position = SectIsometricWorldV1.project(value)
			_clamp_camera()

var source_a_atlas: CombatV5SourceAAtlas:
	get: return world.pve_source_atlas if world != null else null

var _render_positions: Dictionary:
	get: return world.pve_render_positions if world != null else {}

func _ready() -> void:
	performance_logging_enabled = OS.get_environment("TMB_PVE_PERF_LOG") == "1"
	clip_contents = true
	_container = SubViewportContainer.new()
	_container.name = "SectPveWorldViewportContainer"
	_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# The P3.2 layout sizes this viewport explicitly on every resize.
	# Keeping stretch enabled conflicts with assigning SubViewport.size and
	# emits a warning during hunt open/refresh, so this is an exact-size child.
	_container.stretch = false
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_container)
	_viewport = SubViewport.new()
	_viewport.name = "SectPveWorldSubViewport"
	_viewport.size = Vector2i(maxi(1,roundi(size.x)),maxi(1,roundi(size.y)))
	# Hidden hunt UI should not keep rendering. While visible, UPDATE_WHEN_VISIBLE
	# still updates each frame for actor motion, camera changes, and live VFX.
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_viewport.gui_disable_input = true
	_container.add_child(_viewport)
	world = preload("res://src/presentation/p3/r01_v4_delivery_world.gd").make_live_world()
	world.name = "SectIsometricWorldV1PveAdapter"
	world.configure_pve_landscape()
	_viewport.add_child(world)
	_p2_world_layer = Node2D.new()
	_p2_world_layer.name = "ReceiptBoundP2WorldSprites"
	_p2_world_layer.z_index = 20
	_viewport.add_child(_p2_world_layer)
	_overlay = InputOverlay.new()
	_overlay.name = "PveWorldInputAndMinimap"
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.event_handler = Callable(self,"_handle_pointer_event")
	_overlay.draw_handler = Callable(self,"_draw_overlay")
	add_child(_overlay)
	_create_zoom_controls()
	_create_hunt_controls()
	_overlay.queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _viewport != null:
		_viewport.size = Vector2i(maxi(1,roundi(size.x)),maxi(1,roundi(size.y)))
		if world != null:
			world._update_chunks()
			world.queue_redraw()
		if _overlay != null:
			_overlay.queue_redraw()

func _process(_delta: float) -> void:
	if world == null:
		return
	if _approved_arrival_remaining>0.0:
		_approved_arrival_remaining=maxf(0.0,_approved_arrival_remaining-_delta) if is_visible_in_tree() else 0.0
		if _approved_arrival_remaining<=0.0:
			_approved_arrival_texture=null
		_queue_overlay_redraw()
	if follow_squad and battle != null and battle.active and is_visible_in_tree():
		focus_living_hunters(clampf(_delta*4.0,0.0,1.0))
	if world.pve_jx_sword_vfx.active_count() > 0:
		_queue_overlay_redraw()
	if world.pve_v9_p2_spell_vfx.active_count() > 0:
		_sync_p2_spell_sprites()
	else:
		_clear_p2_spell_sprites()

func _sync_p2_spell_sprites() -> void:
	if _p2_world_layer == null or world == null:
		return
	var active_casts: Dictionary = {}
	for visual in world.pve_v9_p2_spell_vfx.render_cues(world.pve_render_positions,
			Callable(world,"_a3_project")):
		var cast_id := str(visual.get("cast_id",""))
		if cast_id.is_empty():
			continue
		active_casts[cast_id] = true
		var sprite: Sprite2D = _p2_fx_nodes.get(cast_id) as Sprite2D
		var atlas_texture: AtlasTexture = _p2_fx_atlases.get(cast_id) as AtlasTexture
		if sprite == null:
			sprite = Sprite2D.new()
			sprite.name = "P2Spell_%s" % str(_p2_fx_nodes.size()+1)
			sprite.centered = true
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			sprite.z_index = 1
			_p2_world_layer.add_child(sprite)
			_p2_fx_nodes[cast_id] = sprite
			atlas_texture = AtlasTexture.new()
			atlas_texture.atlas = visual["texture"] as Texture2D
			_p2_fx_atlases[cast_id] = atlas_texture
		elif atlas_texture == null:
			atlas_texture = AtlasTexture.new()
			atlas_texture.atlas = visual["texture"] as Texture2D
			_p2_fx_atlases[cast_id] = atlas_texture
		var region: Rect2 = visual["region"]
		atlas_texture.region = region
		sprite.texture = atlas_texture
		var world_size: Vector2 = visual["size"]
		sprite.scale = world_size/region.size
		sprite.position = visual["center"]
		sprite.rotation = float(visual["angle"])
		sprite.modulate = Color(1.0,1.0,1.0,float(visual["alpha"]))
	for cast_id in _p2_fx_nodes.keys().duplicate():
		if active_casts.has(str(cast_id)):
			continue
		var stale_sprite: Sprite2D = _p2_fx_nodes[cast_id] as Sprite2D
		if stale_sprite != null:
			stale_sprite.queue_free()
		_p2_fx_nodes.erase(cast_id)
		_p2_fx_atlases.erase(cast_id)

func _clear_p2_spell_sprites() -> void:
	for cast_id in _p2_fx_nodes.keys().duplicate():
		var sprite: Sprite2D = _p2_fx_nodes[cast_id] as Sprite2D
		if sprite != null:
			sprite.queue_free()
		_p2_fx_nodes.erase(cast_id)
		_p2_fx_atlases.erase(cast_id)

func _input(event: InputEvent) -> void:
	# Handle the wheel in the input phase before fullscreen HUD parents or other
	# Controls can consume it as a scroll event. The map overlay still owns
	# click, drag, and touch input; this only routes wheel zoom reliably.
	if not visible or not is_inside_tree() or world == null or world.camera == null:
		return
	if not event is InputEventMouseButton:
		return
	var mouse := event as InputEventMouseButton
	if not mouse.pressed or mouse.button_index not in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		return
	var hovered := get_viewport().gui_get_hovered_control()
	if hovered != null and (not is_ancestor_of(hovered) or hovered is BaseButton):
		return
	var local_point: Vector2 = get_global_transform_with_canvas().affine_inverse()*mouse.position
	if not Rect2(Vector2.ZERO,size).has_point(local_point):
		return
	var factor := 1.12 if mouse.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0/1.12
	_zoom_at_map(local_point,factor)
	get_viewport().set_input_as_handled()

func _create_zoom_controls() -> void:
	_zoom_in_button = _make_zoom_button("PveWorldZoomIn","+","Phóng to bản đồ")
	_zoom_out_button = _make_zoom_button("PveWorldZoomOut","−","Thu nhỏ bản đồ")
	for entry in [[_zoom_in_button,278.0],[_zoom_out_button,326.0]]:
		var button: Button = entry[0]
		# The right edge is covered by the live Combat V2 facts panel in the
		# 1280x720 P3.2 layout. Keep the controls in the clear left gutter below
		# the status card so both mouse and touch can reach them.
		button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		button.offset_left = -60.0
		button.offset_top = float(entry[1])
		button.offset_right = -12.0
		button.offset_bottom = float(entry[1])+44.0
		add_child(button)
	_zoom_in_button.pressed.connect(_zoom_in_at_center)
	_zoom_out_button.pressed.connect(_zoom_out_at_center)

func _create_hunt_controls() -> void:
	# Compact game commands below the two zoom icons. Never display enabled
	# actions until the exclusive P3.2 writer connects the authoritative
	# runtime+SaveService callbacks; avoid inert/misleading UI.
	_hunt_auto_button = _make_zoom_button(
		"PveP0HuntAuto","Tự săn","Đệ tử đã chọn tự săn gần vị trí đang đứng")
	_hunt_hold_button = _make_zoom_button(
		"PveP0HuntHold","Giữ vị trí","Đệ tử đã chọn giữ vị trí, đánh trong tầm")
	_hunt_group_select_button = _make_zoom_button(
		"PveP0HuntGroupSelect","Nhóm: Tắt",
		"Bật để chạm chọn nhiều đệ tử; tắt để chạm chọn một người. Chạm đất để ra lệnh cho nhóm.")
	_follow_button = _make_zoom_button("PveFollowSquad","Theo đội: Tắt","Theo nhóm đang săn gần đệ tử được chọn. Kéo bản đồ để ngừng theo.")
	for entry in [[_hunt_auto_button,386.0],[_hunt_hold_button,430.0],
		[_hunt_group_select_button,474.0],[_follow_button,518.0]]:
		var button: Button = entry[0]
		button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		button.offset_left = -132.0
		button.offset_top = float(entry[1])
		button.offset_right = -12.0
		button.offset_bottom = float(entry[1])+40.0
		button.custom_minimum_size = Vector2(112,40)
		button.add_theme_font_size_override("font_size",15)
		add_child(button)
	_hunt_auto_button.pressed.connect(func(): _emit_hunt_policy("auto"))
	_hunt_hold_button.pressed.connect(func(): _emit_hunt_policy("hold"))
	_hunt_group_select_button.pressed.connect(_toggle_touch_group_select)
	_follow_button.pressed.connect(_toggle_follow_squad)
	_apply_touch_group_select_style()
	refresh_hunt_controls()

func refresh_hunt_controls() -> void:
	if _hunt_auto_button == null or _hunt_hold_button == null \
		or _hunt_group_select_button == null:
		return
	var p0 := battle != null and battle.active and battle.world_mode \
		and PveDistributedWorldV1.enabled(population)
	var authoritative_listener := hunt_policy_ordered.has_connections()
	for button in [_hunt_auto_button,_hunt_hold_button]:
		button.visible = p0 and authoritative_listener
		button.disabled = not p0 or not authoritative_listener \
			or selected_actor_ids.is_empty()
		if p0 and authoritative_listener:
			button.tooltip_text = "Chọn đệ tử còn sống trên bản đồ trước khi giao lệnh." if selected_actor_ids.is_empty() else ("%d đệ tử đang được chọn · %s" % [selected_actor_ids.size(),"Tự săn quanh vị trí" if button == _hunt_auto_button else "Giữ vị trí, đánh trong tầm"])
	_hunt_group_select_button.visible = p0 and authoritative_listener
	_hunt_group_select_button.disabled = not p0 or not authoritative_listener
	if _follow_button != null:
		_follow_button.visible = p0
		_follow_button.text = "Theo đội: Bật" if follow_squad else "Theo đội: Tắt"
	_hunt_group_select_button.add_theme_font_size_override("font_size",13)
	var selection_summary := "Nhóm" if selected_actor_ids.is_empty() else "%d chọn" % selected_actor_ids.size()
	_hunt_group_select_button.text = "%s · %s" % [selection_summary,
		"Bật" if touch_group_select_enabled else "Tắt"]
	_hunt_group_select_button.tooltip_text = (
		"Đang chọn %d đệ tử; chạm người trên bản đồ để thêm/bỏ, chạm đất để ra lệnh cho nhóm." % selected_actor_ids.size()
		if touch_group_select_enabled else
		("Đang chọn %d đệ tử. Chạm để chọn một người; bật chế độ nhóm để thêm/bỏ nhiều người." % selected_actor_ids.size()))

func _toggle_follow_squad() -> void:
	follow_squad = not follow_squad
	refresh_hunt_controls()
	if follow_squad:
		focus_living_hunters()

func focus_living_hunters(weight: float = 1.0) -> void:
	if battle == null or world == null or world.camera == null:
		return
	var points: Array[Vector2] = []
	var anchor := camera_center
	for raw_id in selected_actor_ids:
		var actor: Dictionary = battle.actors.get(str(raw_id),{})
		if float(actor.get("hp",0.0)) > 0.0:
			anchor = world.pve_render_positions.get(str(raw_id),actor.get("position",anchor))
			break
	for raw_id in battle.actors:
		var actor: Dictionary = battle.actors[raw_id]
		if str(actor.get("side","")) != "disciple" or float(actor.get("hp",0.0)) <= 0.0:
			continue
		var point: Vector2 = world.pve_render_positions.get(str(raw_id),actor.get("position",Vector2.ZERO))
		if point.distance_to(anchor) <= 12.0:
			points.append(point)
	if points.is_empty():
		# Long travel may leave the old camera's entire local radius empty.
		var nearest := INF
		var fallback := anchor
		for raw_id in battle.actors:
			var actor: Dictionary = battle.actors[raw_id]
			if str(actor.get("side","")) != "disciple" or float(actor.get("hp",0.0)) <= 0.0:
				continue
			var at: Vector2 = world.pve_render_positions.get(str(raw_id),actor.get("position",Vector2.ZERO))
			var distance := at.distance_squared_to(anchor)
			if distance < nearest:
				nearest = distance
				fallback = at
		if not is_finite(nearest):
			return
		points.append(fallback)
	var low := points[0]
	var high := points[0]
	for point in points:
		low = low.min(point)
		high = high.max(point)
	var goal := (low+high)*0.5
	if camera_center.distance_to(goal) > 0.05:
		camera_center = camera_center.lerp(goal,weight)

func _stop_follow_squad() -> void:
	if follow_squad:
		follow_squad = false
		refresh_hunt_controls()

func _apply_touch_group_select_style() -> void:
	if _hunt_group_select_button == null:
		return
	var group_style := StyleBoxFlat.new()
	group_style.bg_color = Color("276653") if touch_group_select_enabled else Color(0.035,0.105,0.085,0.96)
	group_style.border_color = Color("f1d488") if touch_group_select_enabled else Color("d7c695")
	group_style.set_border_width_all(2 if touch_group_select_enabled else 1)
	group_style.set_corner_radius_all(6)
	_hunt_group_select_button.add_theme_stylebox_override("normal",group_style)
	_hunt_group_select_button.add_theme_stylebox_override("hover",group_style)

func _toggle_touch_group_select() -> void:
	touch_group_select_enabled = not touch_group_select_enabled
	_apply_touch_group_select_style()
	refresh_hunt_controls()
	_queue_overlay_redraw()

func select_actor_for_orders(actor_id: String) -> bool:
	if battle == null or not battle.world_mode \
		or not PveDistributedWorldV1.enabled(population):
		return false
	var actor: Dictionary = battle.actors.get(actor_id,{})
	if str(actor.get("side","")) != "disciple" or float(actor.get("hp",0.0)) <= 0.0:
		return false
	selected_actor_ids = [actor_id]
	_publish_selection()
	return true

func _publish_selection() -> void:
	selection_changed.emit(selected_actor_ids.duplicate())
	refresh_hunt_controls()
	world.pve_selected_actor_ids = selected_actor_ids.duplicate()
	world.queue_redraw()
	if _overlay != null:
		_overlay.queue_redraw()

func _emit_hunt_policy(policy: String) -> void:
	if not ["auto","hold"].has(policy) or selected_actor_ids.is_empty() \
		or not hunt_policy_ordered.has_connections() \
		or battle == null or not battle.active or not battle.world_mode \
		or not PveDistributedWorldV1.enabled(population):
		return
	var selected: Array[String] = []
	for raw_id in selected_actor_ids:
		var id := str(raw_id)
		var actor: Dictionary = battle.actors.get(id,{})
		if str(actor.get("side","")) != "disciple" \
			or float(actor.get("hp",0.0)) <= 0.0:
			return
		selected.append(id)
	selected.sort()
	hunt_policy_ordered.emit(selected,policy)

func _make_zoom_button(node_name: String,text_value: String,tooltip: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = text_value
	button.tooltip_text = tooltip
	button.custom_minimum_size = Vector2(48.0,44.0)
	button.add_theme_font_size_override("font_size",22)
	button.add_theme_color_override("font_color",Color("f3efdd"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.035,0.105,0.085,0.96)
	normal.border_color = Color("d7c695")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)
	button.add_theme_stylebox_override("normal",normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("315a49")
	button.add_theme_stylebox_override("hover",hover)
	button.add_theme_stylebox_override("pressed",hover)
	return button

func _zoom_in_at_center() -> void:
	_zoom_at_map(size*0.5,1.12)

func _zoom_out_at_center() -> void:
	_zoom_at_map(size*0.5,1.0/1.12)

func consume_vfx_draw_metrics() -> Dictionary:
	var result := {
		"count":performance_vfx_draw_count,
		"total_usec":performance_vfx_draw_usec_total,
		"max_usec":performance_vfx_draw_usec_max
	}
	performance_vfx_draw_count = 0
	performance_vfx_draw_usec_total = 0
	performance_vfx_draw_usec_max = 0
	return result

func prepare_world(saved_navigation: Dictionary = {}) -> Dictionary:
	prepare_world_call_count += 1
	if world == null:
		source_error = "source_a_world_renderer_missing"
		return {"ok":false,"reason":source_error}
	# SectIsometricWorldV1 builds this immutable navigation and minimap once
	# during _ready. Reuse those exact objects: the live HUD refreshes every
	# 250 ms, while generating forest identity, topology BFS and a 192x192 image
	# on every refresh caused visible stutter without changing gameplay state.
	if not saved_navigation.is_empty() and (str(saved_navigation.get("source_blob_sha","")) != str(world.pve_navigation.get("source_blob_sha","")) or str(saved_navigation.get("source_map","")) != str(world.pve_navigation.get("source_map",""))):
		var canonical := SectIsometricWorldV1.pve_open_field_navigation_grid() if str(saved_navigation.get("source_map","")) == PveOpenWorldTopologyV1.OPEN_FIELD_MAP else SectIsometricWorldV1.pve_navigation_grid()
		if str(saved_navigation.get("source_blob_sha","")) != str(canonical["source_blob_sha"]) or str(saved_navigation.get("source_map","")) != str(canonical["source_map"]) or int(saved_navigation.get("width",0)) != int(canonical["width"]) or int(saved_navigation.get("height",0)) != int(canonical["height"]) or PackedByteArray(saved_navigation.get("blocked",[])) != PackedByteArray(canonical["blocked"]):
			source_error = "unknown_or_modified_saved_map"
			return {"ok":false,"reason":source_error}
		world.apply_pve_navigation(canonical)
	var navigation: Dictionary = world.pve_navigation
	var source_sha := str(navigation.get("source_blob_sha",""))
	var source_map := str(navigation.get("source_map",""))
	if source_sha.length() != 40 or source_map.is_empty():
		source_error = "source_a_world_identity_missing"
		return {"ok":false,"reason":source_error}
	var cache_matches := source_sha == _cached_source_blob_sha and source_map == _cached_source_map
	if cache_matches:
		topology = _cached_topology
	else:
		var built := PveOpenWorldTopologyV1.build(navigation,Vector2(SectIsometricWorldV1.PVE_SPAWN_CELL)+Vector2(0.5,0.5))
		if not bool(built.get("ok",false)):
			source_error = str(built.get("reason","source_a_world_topology_failed"))
			return {"ok":false,"reason":source_error}
		if str(built.get("source_blob_sha","")) != source_sha or str(built.get("source_map","")) != source_map:
			source_error = "source_a_topology_identity_mismatch"
			return {"ok":false,"reason":source_error}
		topology_build_count += 1
		var minimap := world.pve_mini_texture
		if minimap == null:
			minimap = SectIsometricWorldV1._pve_minimap_texture(navigation,world.pve_path_cells)
			minimap_build_count += 1
		_cached_source_blob_sha = source_sha
		_cached_source_map = source_map
		_cached_navigation = navigation
		_cached_topology = built
		_cached_minimap = minimap
		topology = _cached_topology
	world.pve_topology = topology
	world.pve_navigation = _cached_navigation
	world.pve_mini_texture = _cached_minimap
	source_error = ""
	if not world.pve_camera_initialized:
		var camps: Array = topology.get("camp_positions",[])
		if not camps.is_empty():
			world.set_pve_camera(camps[0],1.15)
	_overlay.queue_redraw()
	return {"ok":true,"topology":topology,"source_map":str(topology.get("source_map",""))}

func get_open_world_options() -> Dictionary:
	# New hunts always use R6. In-progress old hunts keep their stored grid.
	var result := prepare_world(SectIsometricWorldV1.pve_open_field_navigation_grid())
	if not bool(result.get("ok",false)):
		return result
	var options: Dictionary = topology.duplicate(true)
	options["respawn_delay_sim_seconds"] = 30.0
	options["auto_hunt"] = true
	return options

# Fast motion refresh for the already validated same-world authority.
# Full panel continues to own selection, topology, roster, and HUD.
func refresh_live_motion(snapshot: MapBattleV2, world_population: Dictionary,
		view_rows: Dictionary) -> bool:
	if snapshot == null or world == null or battle == null or not snapshot.world_mode:
		return false
	if snapshot.encounter_id != _selection_encounter_id or str(snapshot.world_navigation.get("source_blob_sha","")) != _cached_source_blob_sha:
		return false
	battle = snapshot
	population = world_population.duplicate(false)
	_view_rows = view_rows.duplicate(true)
	world.set_pve_snapshot(snapshot,_view_rows,selected_actor_ids,topology.get("camp_positions",[]))
	_queue_overlay_redraw()
	return true

func show_authority_snapshot(snapshot: MapBattleV2, world_population: Dictionary = {},
		current_camp_index: int = 0, disciples: Dictionary = {}, view_rows: Dictionary = {}) -> void:
	# Reapply after the hunt panel becomes visible: the viewport may have been
	# promoted to UPDATE_ALWAYS by the previous hidden/visible parent lifecycle.
	if _viewport != null:
		_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	battle = snapshot
	var next_encounter_id := snapshot.encounter_id if snapshot != null else ""
	if next_encounter_id != _selection_encounter_id:
		_selection_encounter_id = next_encounter_id
		_approved_arrival_texture=APPROVED_REALM_ART.load_route("thanh_truc_lam") if snapshot!=null else null
		_approved_arrival_remaining=APPROVED_ARRIVAL_SECONDS if _approved_arrival_texture!=null else 0.0
		follow_squad = snapshot != null
		touch_group_select_enabled = false
		_apply_touch_group_select_style()
	population = world_population.duplicate(false)
	camp_index = clampi(current_camp_index,0,PveMultiCampPopulationV1.CAMP_COUNT-1)
	_disciples = disciples.duplicate(false)
	_view_rows = view_rows.duplicate(true)
	# Visual identity comes from the canonical disciple Save state, never from
	# the temporary battle actor or V6.3 skill unlock state.
	for raw_id in disciples:
		var disciple: Variant = disciples[raw_id]
		if not (disciple is DiscipleState):
			continue
		var school := SectASCharCandidateBridgeV1.visual_school_for_disciple(disciple)
		if school.is_empty():
			continue
		var id := str(raw_id)
		var row: Dictionary = _view_rows.get(id,{})
		row["aschar_school"] = school
		row["aschar_sex"] = str(DiscipleActorVisualCatalog.visual_sex_for_disciple(disciple))
		_view_rows[id] = row
	if battle == null:
		selected_actor_ids.clear()
		refresh_hunt_controls()
		world.set_pve_snapshot(null,{},selected_actor_ids)
		_overlay.queue_redraw()
		return
	var current_disciples: Array[String] = []
	for raw_id in battle.actors:
		var actor: Dictionary = battle.actors[raw_id]
		if str(actor.get("side","")) == "disciple" and float(actor.get("hp",0.0)) > 0.0:
			current_disciples.append(str(raw_id))
	var had_selection := not selected_actor_ids.is_empty()
	var kept: Array[String] = []
	for id in selected_actor_ids:
		if current_disciples.has(id):
			kept.append(id)
	# Legacy six-member pilot starts with the whole squad selected. P0
	# independent world MUST start with no implicit selection: otherwise a
	# single minimap click unintentionally orders every deployed hunter.
	if kept.is_empty() and not had_selection and not PveDistributedWorldV1.enabled(population):
		kept = current_disciples.duplicate()
	selected_actor_ids = kept
	refresh_hunt_controls()
	world.set_pve_snapshot(battle,_view_rows,selected_actor_ids,topology.get("camp_positions",[]))
	_clamp_camera()
	_overlay.queue_redraw()

func _handle_pointer_event(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_RIGHT:
			_dragging = mouse.pressed
			_drag_position = mouse.position
			_drag_distance = 0.0
		elif mouse.button_index == MOUSE_BUTTON_LEFT:
			if mouse.pressed:
				_left_dragging = map_rect().has_point(mouse.position) and not minimap_rect().has_point(mouse.position)
				_drag_position = mouse.position
				_drag_distance = 0.0
				if minimap_rect().has_point(mouse.position):
					_focus_minimap(mouse.position)
			else:
				# A click orders/selects; a real drag pans and must never issue a move.
				var short_click := _left_dragging and _drag_distance < 6.0
				_left_dragging = false
				if short_click and map_rect().has_point(mouse.position) and not minimap_rect().has_point(mouse.position):
					_select_or_move_map(mouse.position,mouse.shift_pressed)
	elif event is InputEventMouseMotion and (_dragging or _left_dragging):
		var motion := event as InputEventMouseMotion
		_drag_distance += motion.relative.length()
		if _left_dragging and _drag_distance < 6.0:
			return
		_stop_follow_squad()
		world.camera.position -= motion.relative/maxf(world.camera.zoom.x,0.001)
		_clamp_camera()
		_drag_position = motion.position
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if _screen_touch_pinching:
				return
			if _screen_touch_index >= 0:
				if not _screen_touch_map_start \
					or not map_rect().has_point(touch.position) \
					or minimap_rect().has_point(touch.position):
					return
				_screen_pinch_first_index = _screen_touch_index
				_screen_pinch_second_index = touch.index
				_screen_touch_points[touch.index] = touch.position
				_screen_touch_pinching = true
				_screen_touch_index = -1
				_screen_touch_map_start = false
				var first_position: Vector2 = _screen_touch_points.get(
					_screen_pinch_first_index,_screen_touch_start_position)
				_screen_touch_points[_screen_pinch_first_index] = first_position
				_screen_pinch_distance = first_position.distance_to(touch.position)
				_screen_pinch_midpoint = (first_position+touch.position)*0.5
				return
			_screen_touch_index = touch.index
			_screen_touch_start_position = touch.position
			_screen_touch_drag_distance = 0.0
			_screen_touch_points[touch.index] = touch.position
			_screen_touch_map_start = map_rect().has_point(touch.position) \
				and not minimap_rect().has_point(touch.position)
			if minimap_rect().has_point(touch.position):
				_focus_minimap(touch.position)
		elif _screen_touch_pinching:
			_screen_touch_points.erase(touch.index)
			if _screen_touch_points.size() < 2:
				_screen_touch_points.clear()
				_screen_touch_pinching = false
				_screen_pinch_first_index = -1
				_screen_pinch_second_index = -1
				_screen_pinch_distance = 0.0
			return
		elif touch.index == _screen_touch_index:
			_screen_touch_points.erase(touch.index)
			_screen_touch_drag_distance = maxf(_screen_touch_drag_distance,
				_screen_touch_start_position.distance_to(touch.position))
			var is_tap := _screen_touch_drag_distance < 6.0
			var issue_map_command := _screen_touch_map_start \
				and map_rect().has_point(touch.position) \
				and not minimap_rect().has_point(touch.position)
			_screen_touch_index = -1
			_screen_touch_map_start = false
			_screen_touch_drag_distance = 0.0
			if is_tap and issue_map_command:
				_select_or_move_map(touch.position,false)
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if _screen_touch_pinching:
			if not _screen_touch_points.has(drag.index):
				return
			_screen_touch_points[drag.index] = drag.position
			if not _screen_touch_points.has(_screen_pinch_first_index) \
				or not _screen_touch_points.has(_screen_pinch_second_index):
				return
			var first_position: Vector2 = _screen_touch_points[_screen_pinch_first_index]
			var second_position: Vector2 = _screen_touch_points[_screen_pinch_second_index]
			var next_distance := first_position.distance_to(second_position)
			var next_midpoint := (first_position+second_position)*0.5
			if _screen_pinch_distance > 1.0 and next_distance > 1.0:
				_zoom_between_map_points(_screen_pinch_midpoint,next_midpoint,
					next_distance/_screen_pinch_distance)
			_screen_pinch_distance = next_distance
			_screen_pinch_midpoint = next_midpoint
			return
		if drag.index != _screen_touch_index or not _screen_touch_map_start:
			return
		_screen_touch_drag_distance += drag.relative.length()
		if _screen_touch_drag_distance < 6.0:
			return
		_stop_follow_squad()
		world.camera.position -= drag.relative/maxf(world.camera.zoom.x,0.001)
		_clamp_camera()

func _select_or_move_map(screen: Vector2,shift: bool) -> void:
	var nearest := ""
	var best := 22.0*22.0
	if battle != null:
		for raw_id in battle.actors:
			var actor: Dictionary = battle.actors[raw_id]
			if str(actor.get("side","")) != "disciple" or float(actor.get("hp",0.0)) <= 0.0:
				continue
			var point := _world_to_screen(world.pve_render_positions.get(str(raw_id),actor.get("position",Vector2.ZERO)))
			var distance := point.distance_squared_to(screen)
			if distance < best:
				best = distance
				nearest = str(raw_id)
	if not nearest.is_empty():
		if shift or touch_group_select_enabled:
			if selected_actor_ids.has(nearest):
				selected_actor_ids.erase(nearest)
			else:
				selected_actor_ids.append(nearest)
		else:
			selected_actor_ids = [nearest]
		_publish_selection()
		return
	if selected_actor_ids.is_empty() or battle == null or not battle.active:
		return
	var cell := world.pve_screen_to_cell(screen,size)
	var nav: Dictionary = battle.world_navigation if battle.world_mode else topology.get("navigation",{})
	var target := PveOpenWorldTopologyV1._nearest_walkable(nav,Vector2i(floori(cell.x),floori(cell.y)))
	if target.x >= 0:
		move_ordered.emit(selected_actor_ids.duplicate(),Vector2(target)+Vector2(0.5,0.5))

func _zoom_at_map(screen: Vector2,factor: float) -> void:
	_zoom_between_map_points(screen,screen,factor)

func _zoom_between_map_points(previous_screen: Vector2,next_screen: Vector2,factor: float) -> void:
	var old_zoom := world.camera.zoom.x
	var projected_anchor := world.camera.position+(previous_screen-size*0.5)/old_zoom
	var next_zoom := clampf(old_zoom*factor,MIN_ZOOM,MAX_ZOOM)
	world.camera.zoom = Vector2.ONE*next_zoom
	world.camera.position = projected_anchor-(next_screen-size*0.5)/next_zoom
	_clamp_camera()

func _focus_minimap(screen: Vector2) -> void:
	var uv := (screen-minimap_inner_rect().position)/minimap_inner_rect().size
	var bounds: Rect2 = topology.get("bounds",Rect2(Vector2.ZERO,Vector2(SectIsometricWorldV1.GRID)))
	var cell := Vector2(clampf(uv.x,0.0,1.0)*bounds.size.x,clampf(uv.y,0.0,1.0)*bounds.size.y)
	# Age-of-Empires-style minimap command: selected hunters GO to the
	# clicked area. No selected actors means an ordinary camera focus.
	# Only emit an order; the canonical P3.2 owner validates and persists it.
	if not selected_actor_ids.is_empty() and battle != null and battle.active \
		and battle.world_mode:
		var navigation: Dictionary = battle.world_navigation
		var walkable := PveOpenWorldTopologyV1._nearest_walkable(
			navigation,Vector2i(floori(cell.x),floori(cell.y)))
		if walkable.x >= 0:
			move_ordered.emit(selected_actor_ids.duplicate(),
				Vector2(walkable)+Vector2(0.5,0.5))
		return
	world.camera.position = SectIsometricWorldV1.project(cell)
	_clamp_camera()

func _world_to_screen(cell: Vector2) -> Vector2:
	return size*0.5+(SectIsometricWorldV1.project(cell)-world.camera.position)*world.camera.zoom.x

func _screen_to_cell(screen: Vector2) -> Vector2:
	return world.pve_screen_to_cell(screen,size)

func map_rect() -> Rect2:
	return Rect2(Vector2.ZERO,size)

func minimap_rect() -> Rect2:
	# The full-screen world HUD occupies the upper right. Keep the minimap
	# in the free left gutter, under zoom and hunt controls, above action buttons.
	if size.x >= 1100.0 and size.y >= 620.0:
		return Rect2(Vector2(size.x-182.0,112.0),Vector2(170.0,156.0))
	return Rect2(Vector2(size.x-170.0,10.0),Vector2(160.0,156.0))

func minimap_inner_rect() -> Rect2:
	return Rect2(minimap_rect().position+Vector2(6.0,20.0),minimap_rect().size-Vector2(12.0,26.0))

func minimap_world_to_screen(cell: Vector2) -> Vector2:
	return _minimap_point(cell,minimap_inner_rect())

func world_to_screen(cell: Vector2) -> Vector2:
	return _world_to_screen(cell)

func _gui_input(event: InputEvent) -> void:
	_handle_pointer_event(event)

func _zoom_at(screen: Vector2,factor: float) -> void:
	_zoom_at_map(screen,factor)

func _select_or_move(screen: Vector2,shift: bool) -> void:
	_select_or_move_map(screen,shift)

func _clamp_camera() -> void:
	if world == null or world.camera == null:
		return
	var center := SectIsometricWorldV1.inverse(world.camera.position)
	var view_size := size
	if view_size.x > 0.0 and view_size.y > 0.0:
		# Keep the complete viewport over the authored isometric ground, not just
		# its center. The old center-only clamp exposed the SubViewport's gray
		# clear color whenever the player or camera approached a map edge.
		var half_view := view_size*0.5/maxf(world.camera.zoom.x,0.001)
		var min_view_cell := Vector2(INF,INF)
		var max_view_cell := Vector2(-INF,-INF)
		for corner in [Vector2(-half_view.x,-half_view.y),
			Vector2(half_view.x,-half_view.y),Vector2(half_view.x,half_view.y),
			Vector2(-half_view.x,half_view.y)]:
			var offset_cell := SectIsometricWorldV1.inverse(corner)
			min_view_cell = min_view_cell.min(offset_cell)
			max_view_cell = max_view_cell.max(offset_cell)
		var ground_min := Vector2(-0.5,-0.5)
		var ground_max := Vector2(SectIsometricWorldV1.GRID)-Vector2(0.5,0.5)
		var min_center := ground_min-min_view_cell
		var max_center := ground_max-max_view_cell
		center.x = clampf(center.x,min_center.x,max_center.x) if min_center.x <= max_center.x else (min_center.x+max_center.x)*0.5
		center.y = clampf(center.y,min_center.y,max_center.y) if min_center.y <= max_center.y else (min_center.y+max_center.y)*0.5
	else:
		center.x = clampf(center.x,0.0,float(SectIsometricWorldV1.GRID.x-1))
		center.y = clampf(center.y,0.0,float(SectIsometricWorldV1.GRID.y-1))
	world.camera.position = SectIsometricWorldV1.project(center)
	world._update_chunks()
	_queue_overlay_redraw()

func _draw_overlay(canvas: CanvasItem) -> void:
	var font := ThemeDB.fallback_font
	for index in range(topology.get("camp_positions",[]).size()):
		var center: Vector2 = topology["camp_positions"][index]
		# Keep the close-up battlefield quiet; the minimap retains every camp.
		if world.is_pve_open_field() and world.camera.zoom.x >= 0.85 and index != camp_index:
			continue
		var point := _world_to_screen(center)
		if not map_rect().grow(22).has_point(point):
			continue
		var radius := maxf(8.0,6.0*world.camera.zoom.x)
		canvas.draw_circle(point,radius,Color(0.78,0.63,0.37,0.035))
		canvas.draw_arc(point,radius,0.0,TAU,20,Color("d7c18d",0.42),1.0,true)
		if index == camp_index and font != null:
			canvas.draw_string_outline(font,point+Vector2(7,-6),"C%02d" % (index+1),HORIZONTAL_ALIGNMENT_LEFT,-1,9,2,Color(0.02,0.03,0.02,0.9))
			canvas.draw_string(font,point+Vector2(7,-6),"C%02d" % (index+1),HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("f1d488"))
	_draw_move_order_feedback(canvas,font)
	var frame := minimap_rect()
	canvas.draw_rect(frame,Color("09110e",0.94))
	var inner := minimap_inner_rect()
	var mini := world.pve_minimap_texture()
	if mini != null:
		canvas.draw_texture_rect(mini,inner,false)
	for index in range(topology.get("camp_positions",[]).size()):
		var center: Vector2 = topology["camp_positions"][index]
		canvas.draw_circle(_minimap_point(center,inner),2.0,Color("f2d385") if index == camp_index else Color(0.84,0.71,0.46,0.82))
	var move_goal := _selected_move_goal_feedback()
	if not move_goal.is_empty():
		var source_point := _minimap_point(move_goal["source"],inner)
		var destination_point := _minimap_point(move_goal["destination"],inner)
		canvas.draw_dashed_line(source_point,destination_point,Color("09110e",0.94),3.0,4.0,true)
		canvas.draw_dashed_line(source_point,destination_point,Color("f1d488",0.92),1.25,4.0,true)
	if battle != null:
		for raw_id in battle.actors:
			var actor: Dictionary = battle.actors[raw_id]
			var point := _minimap_point(actor.get("position",Vector2.ZERO),inner)
			var is_disciple := str(actor.get("side","")) == "disciple"
			var alive := float(actor.get("hp",0.0)) > 0.0
			if battle.active and is_disciple and alive and selected_actor_ids.has(str(raw_id)):
				canvas.draw_circle(point,4.0,Color("09110e",0.96))
				canvas.draw_arc(point,3.4,0.0,TAU,16,Color("fff0be"),1.0,true)
			canvas.draw_circle(point,2.0,Color("65ddc6") if is_disciple else Color("ed806b") if alive else Color("888a7e"))
	if not move_goal.is_empty():
		var goal_point := _minimap_point(move_goal["destination"],inner)
		canvas.draw_circle(goal_point,5.0,Color("09110e",0.96))
		canvas.draw_arc(goal_point,4.0,0.0,TAU,16,Color("fff0be"),1.1,true)
		canvas.draw_line(goal_point+Vector2(-2.5,0),goal_point+Vector2(2.5,0),Color("f1d488"),1.2,true)
		canvas.draw_line(goal_point+Vector2(0,-2.5),goal_point+Vector2(0,2.5),Color("f1d488"),1.2,true)
	var corners: Array[Vector2] = []
	for screen_corner in [Vector2.ZERO,Vector2(size.x,0),size,Vector2(0,size.y)]:
		corners.append(_minimap_point(_screen_to_cell(screen_corner),inner))
	var polygon := PackedVector2Array(corners)
	canvas.draw_colored_polygon(polygon,Color(0.94,0.77,0.35,0.09))
	canvas.draw_polyline(PackedVector2Array([polygon[0],polygon[1],polygon[2],polygon[3],polygon[0]]),Color("f2d385"),1.1,true)
	canvas.draw_rect(frame,Color("d3c494"),false,1.0)
	canvas.draw_rect(Rect2(frame.position+Vector2(1,1),Vector2(frame.size.x-2,18)),Color(0.035,0.075,0.072,0.92))
	if font != null:
		var minimap_label := world.pve_weather_label().to_upper() if world.is_pve_open_field() else "BẢN ĐỒ NHỎ"
		canvas.draw_string(font,frame.position+Vector2(5,14),minimap_label,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("f1d488"))
		# Avoid a permanent tutorial banner covering the active battlefield.
		# Existing selection and movement buttons retain contextual tooltips.

	if not source_error.is_empty() and font != null:
		canvas.draw_string(font,Vector2(12,44),source_error,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("f0a474"))
	if _approved_arrival_texture!=null and _approved_arrival_remaining>0.0:
		var alpha:=smoothstep(0.0,0.65,_approved_arrival_remaining)
		APPROVED_REALM_ART.draw_card(canvas,Rect2(Vector2.ZERO,size),_approved_arrival_texture,"Thanh Trúc Lâm","R01  ·  VÀO KHU VỰC SĂN",alpha,Color("d3c494"))
	if world == null or world.pve_jx_sword_vfx.comparison_style == "source_a":
		return
	var vfx_draw_started_usec := Time.get_ticks_usec() if performance_logging_enabled else 0
	for cue in world.pve_jx_sword_vfx.render_cues():
		var position := _world_to_screen(cue.get("at",Vector2.ZERO))
		if not map_rect().grow(80.0).has_point(position) or minimap_rect().has_point(position):
			continue
		var phase := str(cue.get("phase",""))
		var drew_effect: bool = world.pve_jx_sword_vfx.atlas.draw_effect(canvas,str(cue.get("effect","")),position,
			float(cue.get("elapsed",0.0)),float(cue.get("scale",0.4))*world.camera.zoom.x)
		if phase in ["flight","await_hit"]:
			var from := _world_to_screen(cue.get("from",Vector2.ZERO))
			var to := _world_to_screen(cue.get("to",Vector2.ZERO))
			var direction := to-from
			if direction.length_squared() > 0.001:
				canvas.draw_line(position-direction.normalized()*12.0,position-direction.normalized()*3.0,
					Color(0.88,0.83,0.58,0.62),1.8,true)
	if performance_logging_enabled:
		var elapsed_usec := Time.get_ticks_usec()-vfx_draw_started_usec
		performance_vfx_draw_count += 1
		performance_vfx_draw_usec_total += elapsed_usec
		performance_vfx_draw_usec_max = maxi(performance_vfx_draw_usec_max,elapsed_usec)

func _selected_move_goal_feedback() -> Dictionary:
	if battle == null or not battle.active or not battle.world_mode or selected_actor_ids.is_empty():
		return {}
	var source_sum := Vector2.ZERO
	var destination_sum := Vector2.ZERO
	var count := 0
	for raw_id in selected_actor_ids:
		var id := str(raw_id)
		var actor: Dictionary = battle.actors.get(id,{})
		if str(actor.get("side","")) != "disciple" or float(actor.get("hp",0.0)) <= 0.0 \
				or not bool(actor.get("move_order_active",false)):
			continue
		var raw_destination: Variant = actor.get("move_order_position",Vector2.INF)
		if not (raw_destination is Vector2):
			continue
		var destination: Vector2 = raw_destination
		if destination == Vector2.INF:
			continue
		var current: Vector2 = world.pve_render_positions.get(
			id,actor.get("position",Vector2.ZERO))
		source_sum += current
		destination_sum += destination
		count += 1
	if count == 0:
		return {}
	return {"source":source_sum/float(count),
		"destination":destination_sum/float(count),"count":count}

func _draw_move_order_feedback(canvas: CanvasItem,font: Font) -> void:
	var feedback := _selected_move_goal_feedback()
	if feedback.is_empty():
		return
	var source := _world_to_screen(feedback["source"])
	var destination := _world_to_screen(feedback["destination"])
	if not map_rect().grow(24.0).has_point(destination):
		return
	canvas.draw_dashed_line(source,destination,Color("09110e",0.86),3.4,6.0,true)
	canvas.draw_dashed_line(source,destination,Color("f1d488",0.92),1.6,6.0,true)
	canvas.draw_circle(destination,10.0,Color("0d292b",0.94))
	canvas.draw_arc(destination,9.0,0.0,TAU,24,Color("f1d488"),1.8,true)
	canvas.draw_line(destination+Vector2(-4,0),destination+Vector2(4,0),Color("fff0be"),1.3,true)
	canvas.draw_line(destination+Vector2(0,-4),destination+Vector2(0,4),Color("fff0be"),1.3,true)
	if font == null:
		return
	var count := int(feedback.get("count",0))
	var caption := "ĐÍCH NHÓM · %d" % count if count > 1 else "ĐÍCH"
	var text_position := destination+Vector2(12,-7)
	canvas.draw_string_outline(font,text_position,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,9,2,Color("09110e"))
	canvas.draw_string(font,text_position,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("fff0be"))

func _minimap_point(cell: Vector2,inner: Rect2) -> Vector2:
	var bounds: Rect2 = topology.get("bounds",Rect2(Vector2.ZERO,Vector2(SectIsometricWorldV1.GRID)))
	return inner.position+Vector2(cell.x/bounds.size.x*inner.size.x,cell.y/bounds.size.y*inner.size.y)

func _queue_overlay_redraw() -> void:
	if _overlay != null:
		_overlay.queue_redraw()

