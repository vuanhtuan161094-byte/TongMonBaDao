extends Node2D
# F01 visual candidate only. Original VFX18.1 light shader, AS48 sockets,
# and original Effekseer Jade secondary charge. No damage or gameplay.
const Actor = preload("res://actor/performer.gd")
const STONE = preload("res://actor/pve_stone_clearing.webp")
const LIGHT = preload("res://light_core_2d.gdshader")
const DURATION := 0.84
const RELEASE := 0.20
var actor := Actor.new()
var emitter: Node2D
var blades: Array[Sprite2D] = []
var t := 0.0
var rate := 1.0
var phase := 0
var bright := false
var origin := Vector2.ZERO
var frozen := false
var bridge: JavaScriptObject
var stamp := 0
func smooth(v:float) -> float:
	var q := clampf(v,0.0,1.0)
	return q*q*(3.0-2.0*q)
func _ready() -> void:
	add_child(actor)
	actor.position = Vector2(345,425)
	actor.scale = Vector2.ONE*4.1
	actor.z_index = 2
	actor.sample(0.0)
	origin = actor.to_global(actor.tips[2])
	var image := Image.create(4,4,false,Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var tex := ImageTexture.create_from_image(image)
	for i in range(12):
		var b := Sprite2D.new()
		b.texture = tex
		var m := ShaderMaterial.new()
		m.shader = LIGHT
		m.set_shader_parameter("seed",float(i)*0.49)
		m.set_shader_parameter("width_bias",1.5 if i==0 else 1.0)
		b.material = m
		b.visible = false
		b.z_index = 3 if i%2==0 else 1
		add_child(b)
		blades.append(b)
	emitter = ClassDB.instantiate(&"EffekseerEmitter2D") as Node2D
	emitter.set("autoplay",false)
	emitter.set("effect",load("res://Jade.efkefc"))
	add_child(emitter)
	emitter.z_index = 3
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.jadeF01={seek:-1,stamp:0,light:false}",true)
		bridge = JavaScriptBridge.get_interface("jadeF01")
	sample()
	print("JADE F01 CANDIDATE READY ",Engine.get_version_info().string," ",emitter.get_class())
func light(i:int,tip:Vector2,axis:Vector2,length:float,height:float,power:float,progress:float) -> void:
	var b := blades[i]
	b.visible = power>0.025
	var f := axis.normalized()
	b.position = tip-f*length*0.375
	b.rotation = f.angle()
	b.scale = Vector2(length,height)/4.0
	var m := b.material as ShaderMaterial
	m.set_shader_parameter("energy",clampf(power,0.0,1.0))
	m.set_shader_parameter("phase",clampf(progress,0.0,1.0))
	m.set_shader_parameter("sheath_tint",Color("146eaa") if not bright else Color("17627d"))
	m.set_shader_parameter("edge_tint",Color("70ffe8"))
func head(u:float) -> Vector2:
	var q := clampf(u,0.0,1.0)
	return origin+Vector2(35.0+415.0*pow(q,0.86),-82.0*sin(PI*q)-18.0*q)
func sample() -> void:
	actor.sample(t)
	for b in blades:
		b.visible=false
	var tip := actor.to_global(actor.tips[actor.pose])
	if t>=0.015 and t<RELEASE:
		var u := clampf((t-0.015)/0.185,0.0,1.0)
		for i in range(6):
			var a := float(i)*TAU/6.0+u*4.6
			var radius := lerpf(104.0,20.0,u)
			var at := tip+Vector2(cos(a)*radius,sin(a)*radius*0.62)
			light(i,at,(tip-at).normalized(),lerpf(96.0,40.0,u),58.0,smooth(u*4.0)*0.85,u)
	if t>=RELEASE and t<0.69:
		var u := clampf((t-RELEASE)/0.49,0.0,1.0)
		var power := smooth(u/0.13)*(1.0-smooth((u-0.62)/0.38))
		var at := head(u)
		var axis := (head(minf(1.0,u+0.025))-head(maxf(0.0,u-0.025))).normalized()
		var n := axis.orthogonal()
		# Single dominant white-hot blade with two asymmetric depth layers.
		light(0,at,axis,lerpf(160.0,420.0,smooth(u/0.38)),230.0,power,u)
		light(1,at-axis*26.0+n*23.0,axis.rotated(0.17),315.0,152.0,power*0.68,u)
		light(2,at-axis*57.0-n*28.0,axis.rotated(-0.22),280.0,142.0,power*0.72,u)
		# Offset tangential wake strokes follow the actual flight history.
		for i in range(3,9):
			var j := float(i-2)
			var lag := j*0.049
			var q := maxf(0.0,u-lag)
			var side := -1.0 if i%2==0 else 1.0
			var spread := sin(PI*u)*side*(19.0+j*8.0)
			var tangent := (head(minf(1.0,q+0.04))-head(maxf(0.0,q-0.04))).normalized()
			light(i,head(q)+n*spread,tangent.rotated(side*0.18),156.0-j*8.0,82.0,power*(0.58-j*0.045)*smooth(u/lag),q)
		for i in range(9,12):
			var j := float(i-8)
			light(i,at-axis*(35.0+j*27.0)+n*sin(u*14.0+j*2.5)*48.0,axis,55.0+j*9.0,31.0,power*0.55,u)
	queue_redraw()
func _process(delta:float) -> void:
	if bridge and float(bridge.seek)>=0.0:
		frozen=true
		t=clampf(float(bridge.seek),0.0,DURATION)
		bright=bool(bridge.light)
		bridge.seek=-1
		emitter.call("stop")
		sample()
		stamp+=1
		bridge.stamp=stamp
		return
	if frozen:
		return
	t+=delta*rate
	if t>=DURATION:
		t=fmod(t,DURATION)
		emitter.call("stop")
		phase=0
	if t>=0.035 and t<RELEASE:
		var tip := actor.to_global(actor.tips[actor.pose])
		emitter.position=tip
		emitter.scale=Vector2.ONE*9.0
		if phase==0:
			phase=1
			emitter.set("speed",5.0*rate)
			emitter.call("play")
	elif phase==1:
		emitter.call("stop")
		phase=2
	sample()
func _input(event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_B:
			bright=not bright
		if event.keycode==KEY_1 or event.keycode==KEY_3:
			frozen=false
			rate=1.0 if event.keycode==KEY_1 else 0.25
			emitter.call("stop")
			t=0.0
			phase=0
func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("9daba6") if bright else Color("0b1420"))
	draw_texture_rect(STONE,Rect2(0,72,1280,580),false,Color(1,1,1,0.36 if bright else 0.18))
	draw_rect(Rect2(0,0,1280,65),Color("0e161e"))
	draw_string(ThemeDB.fallback_font,Vector2(32,42),"F01 / LIGHTCORE - HERO SLASH R2",HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("e3e9eb"))
	draw_string(ThemeDB.fallback_font,Vector2(32,690),"VFX18.1 source | %.2fx | B background | 1 normal | 3 slow | art only" % rate,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("83a5b7") if not bright else Color("254b59"))
