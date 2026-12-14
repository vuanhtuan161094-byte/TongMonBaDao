extends Node2D
# Isolated art candidate: original AS48 performer and original Jade effect.
const Actor = preload("res://actor/performer.gd")
const STONE = preload("res://actor/pve_stone_clearing.webp")
const DURATION = 0.84
var actor := Actor.new()
var emitter: Node2D
var t := 0.0
var rate := 1.0
var phase := 0
var bright := false
var loops := 0
func _ready() -> void:
	add_child(actor)
	actor.position = Vector2(420,435)
	actor.scale = Vector2.ONE*5.0
	actor.sample(0.0)
	emitter = ClassDB.instantiate(&"EffekseerEmitter2D") as Node2D
	emitter.set("autoplay",false)
	emitter.set("effect",load("res://Jade.efkefc"))
	add_child(emitter)
	emitter.z_index = 1
	print("JADE F01 CANDIDATE READY ",Engine.get_version_info().string," ",emitter.get_class())
func _process(delta:float) -> void:
	t += delta*rate
	if t >= DURATION:
		t = fmod(t,DURATION)
		emitter.call("stop")
		phase = 0
		loops += 1
	actor.sample(t)
	var tip := actor.to_global(actor.tips[actor.pose])
	var hand := actor.to_global(actor.socket(actor.pose).origin)
	var direction := (tip-hand).normalized()
	if direction.length_squared() < 0.01:
		direction = Vector2.RIGHT
	if t >= 0.045 and phase == 0:
		phase = 1
		emitter.position = tip-direction*26.0
		emitter.rotation = direction.angle()
		emitter.scale = Vector2.ONE*5.5
		emitter.set("speed",6.0*rate)
		emitter.call("play")
	if phase == 1 and t < 0.2:
		emitter.position = tip-direction*26.0
		emitter.rotation = direction.angle()
		emitter.scale = Vector2.ONE*lerpf(4.5,8.0,clampf((t-0.045)/0.155,0.0,1.0))
	if t >= 0.2 and phase == 1:
		emitter.call("stop")
		phase = 2
		emitter.set("speed",8.0*rate)
		emitter.position = tip + Vector2(95,-16)
		emitter.rotation = -0.18
		emitter.scale = Vector2(20.0,12.0)
		emitter.call("play")
	if phase == 2:
		var u := clampf((t-0.2)/0.37,0.0,1.0)
		emitter.position = tip + Vector2(95+210.0*u,-16-32.0*u)
		emitter.rotation = lerpf(-0.48,0.22,u)
		emitter.scale = Vector2(20.0,12.0)*lerpf(1.0,0.72,u)
		if t >= 0.70:
			emitter.call("stop")
			phase = 3
	queue_redraw()
func _input(event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B:
			bright = not bright
		if event.keycode == KEY_1 or event.keycode == KEY_3:
			rate = 1.0 if event.keycode == KEY_1 else 0.25
			emitter.call("stop")
			t = 0.0
			phase = 0
func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("efe6cd") if bright else Color("0c1620"))
	draw_texture_rect(STONE,Rect2(0,80,1280,560),false,Color(1,1,1,0.25 if bright else 0.16))
	draw_rect(Rect2(0,0,1280,70),Color("0e161e"))
	draw_string(ThemeDB.fallback_font,Vector2(32,43),"F01 / JADE CURRENT - ISOLATED ART CANDIDATE",HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("e3e9eb"))
	draw_string(ThemeDB.fallback_font,Vector2(32,690),"%.2fx | B background | 1 normal | 3 slow | no gameplay" % rate,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("83a5b7") if not bright else Color("254b59"))
