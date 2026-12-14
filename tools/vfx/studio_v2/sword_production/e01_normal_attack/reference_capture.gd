extends Node2D
# Isolated art fixture. Never loaded by the canonical game.
const Actor = preload("res://actor/performer.gd")
const STONE = preload("res://actor/pve_stone_clearing.webp")
const WAKE = preload("res://art/kim_wake.png")
const WAKE_CORE = preload("res://art/kim_wake_core.png")
const BLADE = preload("res://art/thuy_blade.png")
const BLADE_CORE = preload("res://art/thuy_blade_core.png")
const IMPACT = preload("res://art/impact.webp")
const T0 = [1.8, 1.6667, 1.5517]
const TAIL = [0.12, 0.16, 0.20]
const AGE = ["NHAN / HUMAN", "TIEN / IMMORTAL", "THAN / DIVINE"]
const CELL_PX = 96.0
const FPS = 60
const FRAMES = 480
var tier: int = 0
var mode: String = "normal"
var actor: Node2D
var opponent: Node2D
var distant: Node2D
var add_mat := CanvasItemMaterial.new()
var native_effect: Resource
var pool: Array[Node2D] = []
var fx: Array[Dictionary] = []
var events: Array[Dictionary] = []
var frame: int = 0
var segment: int = -1
var root_id: int = -1
var did_primary := false
var did_projection := false
var local_t := 0.0
var clock := 0.0
var interval := 0.25
var rate := 1.0
var hit_state := ""
var current_emitter := 0

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--tier="):
			tier = clampi(int(arg.trim_prefix("--tier=")), 0, 2)
		elif arg.begins_with("--mode="):
			mode = arg.trim_prefix("--mode=")
	rate = 0.25 if mode == "slow" else 1.0
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	actor = make_actor(Vector2(300, 490), 4.4, false)
	opponent = make_actor(Vector2(610, 490), 4.0, true)
	distant = make_actor(Vector2(810, 490), 3.7, true)
	distant.visible = tier == 2
	native_effect = load("res://Jade.efkefc")
	if native_effect == null or not ClassDB.class_exists(&"EffekseerEmitter2D"):
		push_error("E01: native Effekseer dependency unavailable")
		get_tree().quit(2)
		return
	for i in range(4):
		var e := ClassDB.instantiate(&"EffekseerEmitter2D") as Node2D
		e.set("autoplay", false)
		e.set("effect", native_effect)
		add_child(e)
		e.z_index = 2
		pool.append(e)
	print("E01_READY ", Engine.get_version_info().string, " tier=", tier, " mode=", mode, " native=", pool[0].get_class())

func make_actor(at: Vector2, factor: float, mirror: bool) -> Node2D:
	var a: Node2D = Actor.new()
	add_child(a)
	a.position = at
	a.scale = Vector2(-factor if mirror else factor, factor)
	a.call("sample", 0.0)
	a.z_index = 1
	return a

func clear_fx() -> void:
	for item in fx:
		for key in ["body","core"]:
			if is_instance_valid(item.get(key)):
				item[key].queue_free()
	fx.clear()
	for e in pool:
		e.call("stop")

func sprite(tex: Texture2D, additive: bool) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.z_index = 4 if additive else 3
	if additive:
		s.material = add_mat
	add_child(s)
	return s

func emit_art(kind: String, start: Vector2, finish: Vector2, born: float, life: float, width: float, positive: bool, root: int, angle: float = 0.0) -> void:
	var tex: Texture2D = WAKE if kind == "cut" else (BLADE if kind == "projection" else IMPACT)
	var core: Texture2D = WAKE_CORE if kind == "cut" else (BLADE_CORE if kind == "projection" else IMPACT)
	var b := sprite(tex, false)
	var c := sprite(core, true)
	b.position = start
	c.position = start
	b.rotation = angle
	c.rotation = angle
	var unit := width / float(tex.get_width())
	b.scale = Vector2.ONE * unit
	c.scale = Vector2.ONE * unit
	var item := {"kind":kind,"body":b,"core":c,"start":start,"end":finish,"born":born,"life":life,"unit":unit,"positive":positive,"root":root,"angle":angle,"emitter":-1}
	if kind == "projection":
		var slot := current_emitter % pool.size()
		current_emitter += 1
		var e := pool[slot]
		e.call("stop")
		e.position = start - Vector2(25,0)
		e.scale = Vector2(4.2,2.8) if tier == 1 else Vector2(6.0,3.2)
		e.rotation = 0.0
		e.set("speed", 8.0 * rate)
		e.call("play")
		item.emitter = slot
	fx.append(item)

func receipt(kind: String, stamp: float, root: int, positive: bool = false) -> void:
	events.append({"segment":segment,"root":root,"kind":kind,"t":stamp,"interval":interval,"positive":positive})

func pose_for(p: float) -> void:
	# The existing four hand-masked AS48 frames, no generated replacement.
	var sample_time := 0.0
	if p >= 0.12 and p < 0.4:
		sample_time = 0.1
	elif p >= 0.4 and p < 0.69:
		sample_time = 0.23
	elif p >= 0.69 and p < 0.9:
		sample_time = 0.48
	actor.call("sample", sample_time)

func blade_points() -> Array[Vector2]:
	var points: Array[Vector2] = []
	var pose: int = actor.get("pose")
	var data: Dictionary = actor.get("weapon")
	var transform: Transform2D = actor.call("socket",pose)
	var grip_px: Array = data.asset_grip_px
	var tip_px: Array = data.asset_tip_px
	points.append(actor.to_global(transform * Vector2(grip_px[0],grip_px[1])))
	points.append(actor.to_global(transform * Vector2(tip_px[0],tip_px[1])))
	return points

func _process(_delta: float) -> void:
	if pool.is_empty():
		return
	var display_time := float(frame) / FPS
	var next_segment := 1 if mode == "slow" or display_time >= 4.0 else 0
	if next_segment != segment:
		clear_fx()
		segment = next_segment
		root_id = -1
		did_primary = false
		did_projection = false
		hit_state = ""
	clock = (display_time - (4.0 if mode == "normal" and segment == 1 else 0.0)) * rate
	interval = 0.25 if segment == 1 else float(T0[tier])
	var idx := floori((clock + 0.000001) / interval)
	if idx != root_id:
		root_id = idx
		did_primary = false
		did_projection = false
		hit_state = ""
		receipt("root", root_id * interval, root_id)
	local_t = clock - root_id * interval
	pose_for(clampf(local_t / interval,0.0,0.999999))
	var hit := root_id % 4 != 3
	if local_t + 0.000001 >= interval * 0.4 and not did_primary:
		did_primary = true
		var pts := blade_points()
		var release := (root_id + 0.4) * interval
		var angle := (pts[1] - pts[0]).angle()
		var anchor := pts[0].lerp(pts[1], 0.57)
		# Body/core are separately rasterized from original painted source.
		emit_art("cut", anchor, anchor + Vector2(28,7), release, float(TAIL[tier]), 232.0 if tier == 0 else (246.0 if tier == 1 else 260.0), hit, root_id, angle)
		receipt("primary", release, root_id, hit)
		hit_state = "CONTACT" if hit else "MISS"
		if hit:
			emit_art("impact", pts[1], pts[1], release, 0.10, 76.0, true, root_id)
			receipt("primary_impact", release, root_id, true)
	if tier > 0 and local_t + 0.000001 >= interval * 0.64 and not did_projection:
		did_projection = true
		var release := (root_id + 0.64) * interval
		var origin := actor.position + Vector2(34,-108)
		var cells := 3.0 if tier == 1 else 5.0
		var endpoint := origin + Vector2(cells * CELL_PX,0)
		# Standard split form only; no fan, focus, Vô Ảnh, or new skill.
		emit_art("projection", origin, endpoint, release, cells / 12.0, 106.0 if tier == 1 else 142.0, hit, root_id)
		receipt("projection_launch", release, root_id)
	update_fx()
	queue_redraw()
	frame += 1
	if frame >= FRAMES:
		finish()

func update_fx() -> void:
	for i in range(fx.size()-1,-1,-1):
		var f: Dictionary = fx[i]
		var age := maxf(0.0,clock - float(f.born))
		var u := clampf(age / float(f.life),0.0,1.0)
		var kind: String = f.kind
		var b: Sprite2D = f.body
		var c: Sprite2D = f.core
		var p: Vector2 = f.start.lerp(f.end,u)
		var fade := 1.0 - smoothstep(0.18,1.0,u)
		var k := float(f.unit)
		if kind == "cut":
			b.rotation = float(f.angle) + lerpf(-0.32,0.48,u)
			c.rotation = b.rotation
			b.scale = Vector2.ONE * k * lerpf(0.78,1.14,u)
			c.scale = b.scale
			b.modulate = Color(0.83,0.90,0.98,fade*0.79)
			c.modulate = Color(0.90,0.97,1.0,fade*0.52)
		elif kind == "projection":
			# The detached source is distinct from the actor's held blade.
			b.scale = Vector2.ONE*k
			c.scale = b.scale
			b.modulate = Color(0.75,0.94,1.0,0.88)
			c.modulate = Color(0.65,0.90,1.0,0.55)
			var e := pool[int(f.emitter)]
			e.position = p - Vector2(30,0)
		else:
			b.scale = Vector2.ONE*k*lerpf(0.65,1.05,u)
			c.scale = b.scale
			b.modulate = Color(0.83,0.92,1.0,fade*0.8)
			c.modulate = Color(1.0,0.98,0.86,fade*0.24)
		b.position = p
		c.position = p
		if u >= 1.0:
			b.queue_free()
			c.queue_free()
			fx.remove_at(i)
			if kind == "projection":
				pool[int(f.emitter)].call("stop")
				var stamp := float(f.born)+float(f.life)
				receipt("projection_settle", stamp, int(f.root), bool(f.positive))
				if bool(f.positive):
					emit_art("impact", p, p, stamp, 0.10, 82.0, true, int(f.root))
					receipt("projection_impact", stamp, int(f.root), true)

func finish() -> void:
	clear_fx()
	var out := OS.get_environment("E01_RECEIPT")
	var file := FileAccess.open(out,FileAccess.WRITE)
	if file == null:
		push_error("E01 receipt file could not be opened")
		get_tree().quit(3)
		return
	file.store_string(JSON.stringify({"schema":"e01-art-fixture-v1","engine":Engine.get_version_info().string,"tier":tier,"mode":mode,"native":pool[0].get_class(),"frames":FRAMES,"fps":FPS,"events":events,"gameplay":false}, "  "))
	file.close()
	print("E01_FINISHED tier=",tier," mode=",mode," events=",events.size())
	get_tree().quit()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("101e24"))
	draw_texture_rect(STONE,Rect2(0,110,1280,550),false,Color(0.77,0.85,0.88,0.70))
	draw_rect(Rect2(0,0,1280,86),Color("101820"))
	draw_rect(Rect2(0,657,1280,63),Color("101820"))
	var font := ThemeDB.fallback_font
	draw_string(font,Vector2(35,40),"E01  /  "+AGE[tier],HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("edf0ed"))
	var label := "BASE CADENCE" if segment == 0 else "4 ATTACKS / SEC"
	draw_string(font,Vector2(35,67),"%s   I %.4fs   %s playback" % [label,interval,"0.25x" if mode=="slow" else "1x"],HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("a9bcc6"))
	draw_string(font,Vector2(35,687),"ISOLATED ART FIXTURE  |  staged receipts only  |  "+hit_state,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("c5d5d9"))
