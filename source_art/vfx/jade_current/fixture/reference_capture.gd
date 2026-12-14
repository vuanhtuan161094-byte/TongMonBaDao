extends Node
# Isolated free_native_lab override, rendering only the imported Effekseer asset.
var stream: Node2D
var on_paper := false
var rate := 1.0
var loops := 0

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("09121e"))
	stream = ClassDB.instantiate(&"EffekseerEmitter2D") as Node2D
	stream.position = Vector2(640,360)
	stream.scale = Vector2.ONE * 71.111
	stream.set("autoplay",false)
	stream.set("effect",load("res://Jade.efkefc"))
	add_child(stream)
	print("JADE WEB ",Engine.get_version_info().string," ",stream.get_class()," ",stream.get("effect").get_class())
	stream.call("play")

func _process(_delta:float) -> void:
	if not stream.call("is_playing"):
		loops += 1
		print("JADE replay ",loops)
		stream.call("play")

func _input(event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_B:
			on_paper = not on_paper
			RenderingServer.set_default_clear_color(Color("ede8d6") if on_paper else Color("09121e"))
		if event.keycode==KEY_S:
			rate = 0.25 if rate==1.0 else 1.0
			stream.set("speed",rate)
