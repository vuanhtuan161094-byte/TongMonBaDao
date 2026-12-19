extends SceneTree
const World = preload("res://golden_landscape_review.gd")
var canvas: Node2D
func _initialize() -> void:
	call_deferred("_run")
func shot(path: String) -> void:
	for i in range(5):
		await process_frame
		await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	assert(im.get_size() == Vector2i(1280,720))
	assert(im.save_png(path) == OK)
func _run() -> void:
	var folder: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280,720)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	canvas = World.new()
	root.add_child(canvas)
	canvas.load_pack(folder + "/runtime")
	await shot(folder + "/godot_master.png")
	canvas.add_probes()
	canvas.set_occlusion(false)
	await shot(folder + "/godot_no_occlusion.png")
	canvas.set_occlusion(true)
	await shot(folder + "/godot_occlusion.png")
	var times: Array[float] = []
	for i in range(60):
		var start := Time.get_ticks_usec()
		await process_frame
		await RenderingServer.frame_post_draw
		times.append(float(Time.get_ticks_usec() - start) / 1000.0)
	times.sort()
	var total: float = 0.0
	for ms in times:
		total += ms
	var receipt := {"scope":"isolated native Godot capture, software GL, not browser or game FPS","engine":Engine.get_version_info()["string"],"frames":60,"mean_ms":total/60.0,"p95_ms":times[56],"fps":60000.0/total,"actor_count":canvas.actors.size(),"texture_memory_rgba8_upper_bound":canvas.config["resident_rgba8_upper_bound"],"physical_activation":false}
	var f := FileAccess.open(folder + "/godot_receipt.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(receipt,"\t"))
	f.close()
	print("GOLDEN_GODOT_NATIVE ", JSON.stringify(receipt))
	quit()
