extends SceneTree
# Actual isolated Godot renderer of new baked art. No gameplay activation.
class ArtCanvas extends Node2D:
	var tiles: Array = []
	var redraws: int = 0
	func _draw() -> void:
		redraws += 1
		for tile: Dictionary in tiles:
			draw_texture_rect(tile["tex"],tile["dest"],false)
var canvas: ArtCanvas
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var folder: String=OS.get_cmdline_user_args()[0]
	var reg: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(folder+"/registry.json"))
	assert(reg["revision"]=="PXT06_R1_ART_DIRECTION" and not reg["physical_activation"])
	assert(reg["scene"]["legacy_prop_sprites"]==0 and reg["chunks"].size()==48)
	root.size=Vector2i(1280,720)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	canvas=ArtCanvas.new()
	root.add_child(canvas)
	var results: Array=[]
	var shots: Array=[["100",1.0,Vector2(768,512)],["180",1.8,Vector2(810,380)],["240",2.4,Vector2(810,380)],["stream_240",2.4,Vector2(345,580)],["forest_240",2.4,Vector2(520,230)],["ridge_240",2.4,Vector2(1190,220)],["ground_240",2.4,Vector2(715,600)]]
	for shot: Array in shots:
		var zoom: float=shot[1]
		var origin: Vector2=shot[2]-Vector2(640,360)/zoom
		canvas.position=Vector2.ZERO
		canvas.tiles.clear()
		var memory: int=0
		for chunk: Dictionary in reg["chunks"]:
			if int(chunk["lod"])!=(1 if zoom==1.0 else 0):continue
			var q: Array=chunk["rect"]
			var dest:=Rect2((Vector2(q[0],q[1])-origin)*zoom,Vector2(q[2],q[3])*zoom)
			if not dest.intersects(Rect2(-36,-26,1352,772)):continue
			var image:=Image.load_from_file(folder+"/"+str(chunk["file"]))
			assert(image!=null and not image.is_empty())
			canvas.tiles.append({"tex":ImageTexture.create_from_image(image),"dest":dest})
			memory+=int(chunk["rgba8_bytes"])
		assert(canvas.tiles.size()>0 and memory<=40*1024*1024)
		canvas.queue_redraw()
		for i in range(8):
			await process_frame
			await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(folder+"/pxt06_r01_"+str(shot[0])+"_godot.png")==OK)
		var times: Array[float]=[]
		var before: int=canvas.redraws
		for i in range(120):
			canvas.position=Vector2(sin(i*.07)*28,cos(i*.06)*18)
			var start:=Time.get_ticks_usec()
			await process_frame
			await RenderingServer.frame_post_draw
			times.append(float(Time.get_ticks_usec()-start)/1000.0)
		assert(canvas.redraws==before)
		times.sort()
		var total: float=0.0
		for ms in times:total+=ms
		results.append({"shot":shot[0],"zoom":zoom,"mean_ms":total/120,"p95_ms":times[113],"fps":120000/total,"resident_rgba8_estimate":memory,"pan_rebuilds":canvas.redraws-before,"art_only":true})
	var f:=FileAccess.open(folder+"/pxt06_performance.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"scope":"independent Godot art review, not gameplay performance","results":results},"\t"))
	f.close()
	print("PXT06_R1_CAPTURE ",JSON.stringify(results))
	quit()
