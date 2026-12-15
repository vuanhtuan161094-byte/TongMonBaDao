extends SceneTree
# Native isolated asset studio capture. No map/gameplay scene loaded.
class Studio extends Node2D:
	var items: Array = []
	var redraws: int = 0
	func _draw() -> void:
		redraws += 1
		for item: Dictionary in items:
			draw_texture_rect(item["texture"],item["dest"],false)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var folder: String=OS.get_cmdline_user_args()[0]
	var reg: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(folder+"/registry.json"))
	assert(reg["revision"]=="PXT07_TOTAL_ASSET_PRODUCTION" and reg["art_only"] and not reg["map_composition"] and not reg["physical_activation"])
	assert(reg["approval"]=="PENDING_VISUAL")
	root.size=Vector2i(1280,720)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	var studio:=Studio.new()
	root.add_child(studio)
	var results:Array=[]
	var center:=Vector2(reg["focus"][0],reg["focus"][1])
	var shots:Array=[["100",1.0,Vector2(640,360)],["180",1.8,center],["240",2.4,center]]
	match str(reg["group"]):
		"AG01":
			shots.append_array([["left_materials_240",2.4,Vector2(330,280)],["right_materials_240",2.4,Vector2(950,280)]])
		"AG02":
			shots.append_array([["left_rocks_240",2.4,Vector2(330,360)],["right_rocks_240",2.4,Vector2(950,360)]])
		"AG03":
			shots.append_array([["young_truc_240",2.4,Vector2(350,380)],["plum_240",2.4,Vector2(965,410)]])
		"AG05":
			shots.append_array([["ornaments_240",2.4,Vector2(330,350)],["bridge_240",2.4,Vector2(955,395)]])
	for shot:Array in shots:
		var zoom:float=shot[1]
		studio.position=Vector2.ZERO
		studio.items.clear()
		var focus:Vector2=shot[2]
		var origin:=focus-Vector2(640,360)/zoom
		var bytes:int=0
		for c:Dictionary in reg["chunks"]:
			if int(c["lod"])!=(1 if zoom==1.0 else 0):continue
			var q:Array=c["rect"]
			var dest:=Rect2((Vector2(q[0],q[1])-origin)*zoom,Vector2(q[2],q[3])*zoom)
			if not dest.intersects(Rect2(-36,-26,1352,772)):continue
			var im:=Image.load_from_file(folder+"/"+str(c["file"]))
			assert(im!=null and not im.is_empty())
			studio.items.append({"texture":ImageTexture.create_from_image(im),"dest":dest})
			bytes+=int(c["rgba8_bytes"])
		assert(studio.items.size()>0 and bytes<=40*1024*1024)
		studio.queue_redraw()
		for i in range(8):
			await process_frame
			await RenderingServer.frame_post_draw
		var tag:String=str(reg["group"]).to_lower()+"_"+str(shot[0])
		assert(root.get_texture().get_image().save_png(folder+"/pxt07_"+tag+"_godot.png")==OK)
		var times:Array[float]=[]
		var before:int=studio.redraws
		for i in range(90):
			studio.position=Vector2(sin(i*.06)*14,cos(i*.06)*12)
			var start:=Time.get_ticks_usec()
			await process_frame
			await RenderingServer.frame_post_draw
			times.append(float(Time.get_ticks_usec()-start)/1000.0)
		assert(studio.redraws==before)
		times.sort()
		var total:float=0
		for t in times:total+=t
		results.append({"shot":shot[0],"zoom":zoom,"fixture_fps":90000.0/total,"p95_ms":times[85],"resident_rgba8_estimate":bytes,"pan_rebuilds":studio.redraws-before})
	var f:=FileAccess.open(folder+"/performance.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"group":reg["group"],"scope":"independent asset studio; not gameplay benchmark","results":results},"\t"));f.close()
	print("PXT07_CAPTURE ",reg["group"]," ",JSON.stringify(results))
	quit()
