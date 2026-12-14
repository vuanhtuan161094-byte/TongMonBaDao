extends Node2D
# Native Effekseer art proof only. No actor, combat or game data.
var tick := 0
var name_id := "E01_COMPOSITE"
var mode := "slow"
var emitter: Node2D
var active := 0
var starts := 0
var bright := false
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--case="):
			name_id = a.trim_prefix("--case=")
		elif a.begins_with("--mode="):
			mode = a.trim_prefix("--mode=")
	bright = mode == "light"
	if not ClassDB.class_exists(&"EffekseerEmitter2D"):
		push_error("E01_NATIVE_EXTENSION_MISSING")
		get_tree().quit(2)
		return
	var effect := ResourceLoader.load("res://energy/"+name_id+".efkefc")
	if effect == null or effect.get_class() != "EffekseerEffect":
		push_error("E01_NATIVE_EFFECT_MISSING")
		get_tree().quit(3)
		return
	emitter = ClassDB.instantiate(&"EffekseerEmitter2D") as Node2D
	emitter.set("autoplay",false)
	emitter.set("effect",effect)
	emitter.position = Vector2(640,365)
	emitter.scale = Vector2(85,85)
	emitter.set("speed",1.0 if mode == "fast" else 0.25)
	add_child(emitter)
	print("E01_ENERGY_READY ",name_id," ",mode," ",Engine.get_version_info().string)
func _process(_delta:float) -> void:
	if not is_instance_valid(emitter):
		return
	var gap := 15 if mode == "fast" else 60
	if tick % gap == 2:
		emitter.call("stop")
		emitter.call("play")
		starts += 1
	if bool(emitter.call("is_playing")):
		active += 1
	tick += 1
	if tick >= 240:
		print("E01_ENERGY_DONE case=",name_id," mode=",mode," frames=",tick," starts=",starts," active=",active)
		get_tree().quit(0 if active>8 else 4)
func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("ded8cb") if bright else Color("101a25"))
	var fg := Color("344457") if bright else Color("d4e2ed")
	draw_string(ThemeDB.fallback_font,Vector2(34,42),name_id+"  /  KIM  /  HUMAN",HORIZONTAL_ALIGNMENT_LEFT,-1,25,fg)
	draw_string(ThemeDB.fallback_font,Vector2(34,687),"Native Effekseer   |   "+("4 attacks/sec" if mode=="fast" else "0.25x slow motion")+"   |   no character",HORIZONTAL_ALIGNMENT_LEFT,-1,18,fg)
