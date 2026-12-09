extends SceneTree

const ASCHAR := preload("res://src/presentation/p3/pve_aschar_frame_renderer_v1.gd")
const BRIDGE := preload("res://src/presentation/p3/sect_aschar_candidate_bridge_v1.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scale := ASCHAR.game_view_scale(1.0)
	if not is_equal_approx(scale, 0.22):
		_fail("1x scale did not resolve to the shared PvE world scale")
		return
	if not is_equal_approx(ASCHAR.game_view_scale(1.5), 0.33):
		_fail("spectator zoom was not applied to the shared actor scale")
		return
	var foot := Vector2(420.0, 500.0)
	var body_count := 0
	for school in BRIDGE.SCHOOL_IDS:
		var manifest := ASCHAR._manifest(BRIDGE.actor_id(str(school), "male"))
		if manifest.is_empty():
			_fail("candidate AS-CHAR manifest is missing for " + str(school))
			return
		var body := ASCHAR.resolve_preview_anchor(str(school), "male", "idle", Vector2.RIGHT,
			0.0, foot, scale, "body_center")
		if not bool(body.get("ok", false)) or not (body.get("position", null) is Vector2):
			_fail("metadata-backed body anchor did not resolve for " + str(school) + ": " + str(body))
			return
		var resolved_foot := ASCHAR.resolve_preview_anchor(str(school), "male", "idle", Vector2.RIGHT,
			0.0, foot, scale, "foot")
		if not bool(resolved_foot.get("ok", false)) or resolved_foot.get("position") != foot:
			_fail("foot anchor did not preserve the world foot pivot for " + str(school))
			return
		body_count += 1

	# Authored sockets use the original 384px source canvas. The Web pipeline
	# may import frame textures at a smaller resolution, so verify that world
	# anchors stay identical to source-space metadata instead of using texture px.
	var blade_manifest := ASCHAR._manifest(50)
	var blade_rows := ASCHAR._rows(50,blade_manifest)
	var idle_right: Array = blade_rows.get("idle_right",[])
	if idle_right.is_empty():
		_fail("AS50 authored idle_right frame is missing")
		return
	var idle_row: Dictionary = idle_right[0]
	var idle_texture := ASCHAR._cel(str(idle_row.get("path","")))
	var authored_canvas := ASCHAR._source_canvas_size(idle_row,blade_manifest,idle_texture)
	var baseline := float(idle_row.get("source_foot_baseline_y_px",359.0))
	var grips: Dictionary = idle_row.get("grip_sockets",{})
	var main_hand: Dictionary = grips.get("main_hand",{})
	var hand_px: Array = main_hand.get("body_grip_px",[])
	if idle_texture == null or authored_canvas != Vector2(384.0,384.0) or hand_px.size() != 2:
		_fail("AS50 source canvas or authored main-hand metadata changed")
		return
	var expected_hand := foot+(Vector2(float(hand_px[0]),float(hand_px[1]))-
		Vector2(authored_canvas.x*0.5,baseline))*scale
	var resolved_hand := ASCHAR.resolve_preview_anchor("blade","male","idle",Vector2.RIGHT,
		0.0,foot,scale,"main_hand")
	if not bool(resolved_hand.get("ok",false)) or Vector2(resolved_hand.get("position",Vector2.ZERO)).distance_to(expected_hand) > 0.001:
		_fail("AS50 source-space hand anchor shifted after texture import scaling: " + str(resolved_hand))
		return

	var dao_override := {
		"asset_id": "curved_dao",
		"anchor_slot": "main_hand",
		"asset_scale": 0.68,
		"align_tip_to_direction": Vector2.RIGHT,
		"restore_hand_slots": ["main_hand"]
	}
	var anchors := ASCHAR.resolve_preview_anchors("blade", "male", "attack", Vector2.RIGHT,
		0.14, foot, scale, 0.28, dao_override)
	var grip: Dictionary = anchors.get("weapon_grip", {})
	var tip: Dictionary = anchors.get("weapon_tip", {})
	if not bool(anchors.get("ok", false)) or not bool(grip.get("ok", false)) or not bool(tip.get("ok", false)):
		_fail("candidate curved-DAO grip/tip did not resolve from existing socket and weapon metadata: " + str(anchors))
		return
	if str(tip.get("asset_id", "")) != "curved_dao" or str(grip.get("asset_id", "")) != "curved_dao":
		_fail("resolved weapon anchors lost their candidate asset identity")
		return
	if float(tip["tip_position"].x) <= float(grip["grip_position"].x):
		_fail("aligned candidate DAO tip does not point toward the target")
		return
	if not is_equal_approx(float(tip.get("weapon_scale", 0.0)), 0.68):
		_fail("preview weapon scale override did not resolve through the renderer")
		return
	if not anchors.has("main_hand") or not anchors.has("off_hand") or not anchors.has("hand_r") or not anchors.has("hand_l"):
		_fail("selected actor socket entries are missing from the plural resolver")
		return
	var no_props := ASCHAR.resolve_preview_anchors("bow", "male", "attack", Vector2.RIGHT,
		0.14, foot, scale, 0.28, {"suppress_attachments":true})
	if not bool(no_props.get("attachments_suppressed",false)) or no_props.has("weapon_tip"):
		_fail("unverified bow attachments were not cleanly suppressed")
		return

	# Same consumer that the two actual PvE presenters now call. Keep the
	# legacy anchor tests above untouched; the painted pair must not borrow
	# those 384px hand/tip sockets or draw legacy equipment on top.
	var directions := {"front":Vector2.DOWN,"right":Vector2.RIGHT,
		"back":Vector2.UP,"left":Vector2.LEFT}
	var authored_actions := ["idle","walk","attack","cast","hit","downed"]
	var v3_clips := 0
	for actor_id in [48,49]:
		var v3 := ASCHAR._live_v3_frames(actor_id)
		if v3 == null or v3.get_animation_names().size() != 24:
			_fail("AS48/49 V3 SpriteFrames missing or invalid")
			return
		for direction in directions:
			for action in authored_actions:
				var row := ASCHAR.live_v3_frame(actor_id,action,directions[direction],0.0)
				if row.is_empty() or row.get("clip") != action+"_"+direction or row.get("root") != Vector2(140,244) or not row.get("baked_weapon",false):
					_fail("V3 directional/anchor mismatch: "+str(row))
					return
				if row.get("frame_index") != 0:
					_fail("V3 first frame not selected")
					return
				v3_clips += 1
		var held := ASCHAR.live_v3_frame(actor_id,"die",Vector2.DOWN,20.0)
		var looped := ASCHAR.live_v3_frame(actor_id,"idle",Vector2.DOWN,1.31)
		var contact := ASCHAR.live_v3_frame(actor_id,"attack",Vector2.RIGHT,0.0,
			{"action":"attack","started":0.0,"until":0.45,"windup":0.0})
		var release := ASCHAR.live_v3_frame(actor_id,"cast",Vector2.DOWN,0.3,
			{"action":"cast","started":0.0,"until":0.6,"windup":0.3})
		if held.get("frame_index") != 5 or looped.get("frame_index") != 0 or contact.get("frame_index") != 3 or release.get("frame_index") != 3:
			_fail("V3 authored timing / receipt phase mismatch")
			return
		if ASCHAR._live_v3_frames(actor_id) != v3:
			_fail("V3 SpriteFrames cache did not preserve shared resources")
			return
	if not ASCHAR.live_v3_frame(50,"idle",Vector2.DOWN,0.0).is_empty():
		_fail("V3 pilot leaked to an unapproved actor")
		return
	print("ASCHAR_V3_LIVE_RESOURCE_PASS actors=2 clips=%d baked_weapon=true root=140,244 legacy_preview_preserved=true" % v3_clips)
	print("ASCHAR_RENDERER_ANCHOR_PASS schools=%d game_scale=0.22 actor_metadata=12/12 AS50_texture=%dx%d source_canvas=384x384 weapon=curved_dao tip_right=true suppress=PASS" % [body_count,idle_texture.get_width(),idle_texture.get_height()])
	quit(0)

func _fail(reason: String) -> void:
	printerr("ASCHAR_RENDERER_ANCHOR_FAIL " + reason)
	quit(1)
