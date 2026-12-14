extends Node2D
## Studio V2 isolated fixture. No simulation calls, receipts or native skill IDs.
const Arc = preload("crescent.gd")
const Actor = preload("performer.gd")
const Strokes = preload("strokes.gd")
const STONE = preload("res://art/onegame_world_r2/pve_stone_clearing.webp")
const DURATION := .84
const LAYERS := ["charge","body","core","filaments","dissolve","ribbon","sparks","halo"]
const LABELS := ["Tụ lực","Thân","Lõi","Vân","Phân rã","Dư ảnh","Tia","Quầng"]
const GOLD := Color("f4ce86")
const GREY := Color("a4b6c2")
const INK := Color("0e161e")
const TRACK := Rect2(42,607,1196,30)
var layers := {}
var meshes: Array[MeshInstance2D] = []
var passes: Array[ShaderMaterial] = []
var sparks: Array[Node2D] = []
var actor := Actor.new()
var arc := Arc.mesh()
var additive := CanvasItemMaterial.new()
var playing := true
var seconds := 0.
var speed := 1.
var zoom := 5.
var bright := false
var geometry := false
var contact := true
var dragging := false
var count := 1
var bridge: JavaScriptObject
var overlay := Node2D.new()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for key in LAYERS:
		layers[key] = true
	for shader in [preload("body.gdshader"),preload("core.gdshader")]:
		var mat := ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("silhouette",preload("shape.png"))
		mat.set_shader_parameter("current",preload("flow.png"))
		mat.set_shader_parameter("erosion",preload("erosion.png"))
		passes.append(mat)
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	overlay.z_index = 10
	add_child(overlay)
	overlay.draw.connect(_overlay)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.f01={seek:-1, count:1, stamp:0}",true)
		bridge = JavaScriptBridge.get_interface("f01")
	layout()
	print("F01 STUDIO READY ",Engine.get_version_info().string," ",RenderingServer.get_video_adapter_name())

func layout() -> void:
	# Baseline, 1, 6 and 30 use the same actor and background. Pool growth only on demand.
	if not actor.is_inside_tree():
		add_child(actor)
	if count!=1:
		zoom = 1.
	var center := Vector2(640,340)-Vector2(44,-32)*zoom
	actor.position = center
	actor.scale = Vector2.ONE*zoom
	while sparks.size()<count:
		for mat in passes:
			var m := MeshInstance2D.new()
			m.mesh = arc
			m.material = mat
			meshes.append(m)
			add_child(m)
		var p := Strokes.new()
		p.material = additive
		p.layers = layers
		p.tips = actor.tips
		add_child(p)
		sparks.append(p)
	for i in sparks.size():
		var origin := center
		if count>1:
			var cols := 6 if count==30 else 3
			var rows := 5 if count==30 else 2
			origin = Vector2((i%cols+.5)*1280./cols-44.,90.+(floori(float(i)/cols)+.5)*494./rows+32.)
		for n in [sparks[i],meshes[2*i],meshes[2*i+1]]:
			n.position = origin
			n.scale = Vector2.ONE*zoom
			n.visible = i<count
	queue_redraw()
	sample()

func sample() -> void:
	actor.sample(seconds)
	for mat in passes:
		mat.set_shader_parameter("seconds",seconds)
		mat.set_shader_parameter("filaments",layers.filaments)
		mat.set_shader_parameter("dissolve",layers.dissolve)
	for i in count:
		var visible_now := seconds>=.2 and seconds<.605
		meshes[2*i].visible = layers.body and visible_now
		meshes[2*i+1].visible = layers.core and visible_now
		sparks[i].sample(seconds,contact)
	overlay.queue_redraw()

func _process(delta: float) -> void:
	if bridge:
		if count!=int(bridge.count):
			count = int(bridge.count) if int(bridge.count) in [0,1,6,30] else 1
			zoom = 1.
			layout()
		if bridge.seek>=0.:
			playing = false
			seconds = clampf(bridge.seek,0,DURATION)
			bridge.seek = -1
			sample()
		if not playing:
			bridge.layers = JSON.stringify(layers)
		bridge.time = seconds
		bridge.nodes = get_tree().get_node_count()
		bridge.objects = Performance.get_monitor(Performance.OBJECT_COUNT)
		bridge.memory = Performance.get_monitor(Performance.MEMORY_STATIC)
		bridge.history = sparks[0].history.size() if count else 0
		bridge.draws = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		bridge.stamp += 1
	if playing:
		seconds = fmod(seconds+delta*speed,DURATION)
		sample()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		var p: Vector2 = event.position
		dragging = event.pressed and TRACK.has_point(p)
		if event.pressed and p.y>=647 and p.y<=695 and p.x>=42 and p.x<1238:
			var i := int((p.x-42.)/150.)
			layers[LAYERS[i]] = not layers[LAYERS[i]]
			sample()
	if dragging and (event is InputEventMouseMotion or event is InputEventMouseButton):
		playing = false
		seconds = DURATION*clampf((event.position.x-TRACK.position.x)/TRACK.size.x,0,1)
		sample()
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: playing = not playing
			KEY_R:
				seconds = 0.
				playing = true
			KEY_1: speed = 1.
			KEY_2: speed = .5
			KEY_3: speed = .25
			KEY_B: bright = not bright
			KEY_G: geometry = not geometry
			KEY_C: contact = not contact
			KEY_Z: zoom = 1. if zoom>1. else 5.
		layout()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("efe6cd") if bright else Color("0c1620"))
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	draw_texture_rect(STONE,Rect2(0,80,1280,480),true,Color(1,1,1,.22 if bright else .11))
	draw_rect(Rect2(0,0,1280,80),INK)
	draw_rect(Rect2(0,560,1280,160),INK)

func label_line(x: float,y: float,txt: String,size:=15,color:=GREY) -> void:
	overlay.draw_string(ThemeDB.fallback_font,Vector2(x,y),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func wire() -> void:
	var offset := actor.position
	var tint := Color("2699aa") if bright else Color("69e2cf")
	var half_width := 13.*sqrt(2.)*.5
	var reach := 25.*sqrt(2.)*2.6
	overlay.draw_rect(Rect2(offset-Vector2(0,half_width)*zoom,Vector2(reach,half_width*2)*zoom),tint,false,1.)
	var data := arc.surface_get_arrays(0)
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	var idx: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var pts: PackedVector2Array = data[Mesh.ARRAY_VERTEX]
	var uv_points := PackedVector2Array()
	for i in pts.size():
		pts[i] = offset+(pts[i]+Arc.motion(uv[i],seconds-.20))*zoom
		uv_points.append(Vector2(850,115)+uv[i]*Vector2(372,133))
	for values in [pts,uv_points]:
		var lines := PackedVector2Array()
		for i in range(0,idx.size(),3):
			for j in 3:
				lines.append(values[idx[i+j]])
				lines.append(values[idx[i+(j+1)%3]])
		overlay.draw_multiline(lines,Color(tint,.46),-1.)
	label_line(850,106,"UV   /   M01     ·     96 × 8",14,tint)
	label_line(42,112,"F01-R8   /   Lv100    ·    2.6 × 1.0",15,tint)

func _overlay() -> void:
	if geometry:
		wire()
	label_line(42,36,"F01     /     PHÁ PHONG",23,GOLD)
	label_line(42,62,"LIÊN KIẾM PHÁ GIỚI     ·     NHÂN     /     KIM",14)
	label_line(644,34,"DESIGN-DRIVEN VFX PREVIEW — NOT LIVE COMBAT IMPLEMENTATION.",15)
	label_line(644,61,"[B]  Nền     [Z]  %.0f×     [G]  Lưới     [C]  %s" % [zoom,"Chạm thử  0.32 s" if contact else "Trượt"],15,GOLD)
	label_line(42,591,"%.3f s    /    %.2f×    ·    %s" % [seconds,speed,"Đang phát" if playing else "Tạm dừng"],17,GOLD)
	label_line(450,590,"[Space]  Phát / dừng      [R]  Phát lại      [1 / 2 / 3]  1× / 0.5× / 0.25×      Kéo để tua",16)
	overlay.draw_rect(Rect2(42,620,1196,4),Color("364553"))
	for mark in [.2,.32,.5]:
		overlay.draw_rect(Rect2(42+1196*mark/DURATION,614,2,16),GREY)
	var x := 1196*seconds/DURATION
	overlay.draw_rect(Rect2(42,620,x,4),GOLD)
	overlay.draw_circle(Vector2(42+x,622),6,GOLD)
	for i in LAYERS.size():
		var on: bool = layers[LAYERS[i]]
		var left := 42+150*i
		overlay.draw_rect(Rect2(left,647,143,45),Color("22343b") if on else Color("181e24"))
		overlay.draw_circle(Vector2(left+19,670),4.,GOLD if on else GREY,on,-1. if on else 1.,true)
		label_line(left+33,675,LABELS[i],16,GOLD if on else GREY)
