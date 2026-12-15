extends SceneTree
# Independent PXT art capture; no game scene, navigation, Save or combat.
class ArtCanvas extends Node2D:
	var ground: Array = []
	var props: Array = []
	var textures: Dictionary = {}
	var shadow: Texture2D
	var rebuilds: int = 0
	var baked_shadows: bool = false
	func _draw() -> void:
		rebuilds+=1
		draw_rect(Rect2(-36,-26,1352,772),Color("#24362f"))
		for item: Dictionary in ground:
			draw_texture_rect(textures[item["file"]],item["dest"],false)
		for item: Dictionary in props:
			if item["detail"]:
				draw_texture_rect_region(textures[item["file"]],item["dest"],item["src"])
		for item: Dictionary in props:
			if not item["detail"] and not baked_shadows:
				draw_texture_rect(shadow,item["shadow"],false)
		for item: Dictionary in props:
			if not item["detail"]:
				draw_texture_rect_region(textures[item["file"]],item["dest"],item["src"])
var canvas: ArtCanvas
var folder: String
func _initialize() -> void:
	call_deferred("_run")
func load_texture(file: String) -> Texture2D:
	var im := Image.load_from_file(folder+"/"+file)
	assert(im!=null and not im.is_empty(),file)
	return ImageTexture.create_from_image(im)
func _run() -> void:
	folder=OS.get_cmdline_user_args()[0]
	var reg: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(folder+"/registry.json"))
	assert(reg["terrain_studies"].size()==3 and reg["assets"].size()==33)
	for m: Dictionary in reg["maps"]:
		assert(not m["physical_activation"])
	root.size=Vector2i(1280,720)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	canvas=ArtCanvas.new()
	root.add_child(canvas)
	var shadow_image:=Image.create_empty(64,32,false,Image.FORMAT_RGBA8)
	for y in range(32):
		for x in range(64):
			var d:=Vector2((float(x)+.5-32)/32,(float(y)+.5-16)/16).length()
			shadow_image.set_pixel(x,y,Color(.04,.09,.055,.30*clampf((1.0-d)*2,0,1)))
	canvas.shadow=ImageTexture.create_from_image(shadow_image)
	var assets: Dictionary={}
	for a: Dictionary in reg["assets"]:
		assets[a["id"]]=a
	var results: Array=[]
	var margin:=Rect2(-36,-26,1352,772)
	for r in range(1,4):
		var study: Dictionary=reg["terrain_studies"][r-1]
		assert(not study["physical_activation"])
		assert(study["layout_kind"]=="classic_open_training_field" and float(study["open_ground_footprint_proxy"])>=.70)
		assert(int(study["bake_scale"])==3 and int(study["material_uv_scale"])==3)
		canvas.baked_shadows=study["shadow_mode"]=="source_alpha_directional_baked"
		assert(canvas.baked_shadows)
		for zoom_value in [1.0,1.8,2.4]:
			var zoom: float=float(zoom_value)
			canvas.position=Vector2.ZERO
			canvas.ground.clear()
			canvas.props.clear()
			canvas.textures.clear()
			canvas.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var center: Vector2=Vector2(768,512) if zoom==1.0 else Vector2(study["focus"][0],study["focus"][1])
			var origin: Vector2=center-Vector2(640,360)/zoom
			var lod: int=1 if zoom<=1.0 else 0
			var memory: int=64*32*4
			for chunk: Dictionary in study["chunks"]:
				if int(chunk["lod"])!=lod:continue
				var q: Array=chunk["rect"]
				var dest: Rect2=Rect2((Vector2(q[0],q[1])-origin)*zoom,Vector2(q[2],q[3])*zoom)
				if not dest.intersects(margin):continue
				var file: String=chunk["file"]
				canvas.textures[file]=load_texture(file)
				memory+=int(chunk["rgba8_bytes"])
				canvas.ground.append({"file":file,"dest":dest})
			var atlas_pages: int=0
			for page: Dictionary in reg["pages"]:
				if int(page["realm"])==r and int(page["lod"])==lod:
					var file: String=page["file"]
					canvas.textures[file]=load_texture(file)
					memory+=int(page["rgba8_bytes"])
					atlas_pages+=1
			assert(atlas_pages==1 and canvas.ground.size()>0)
			assert(memory<=40*1024*1024,"art fixture texture estimate over 40 MiB")
			for row: Dictionary in study["placements"]:
				var a: Dictionary=assets[row["asset_id"]]
				var entry: Dictionary=a["lod"][str(lod)]
				var rr: Array=entry["rect"]
				var scale_factor: float=float(row["scale"])*zoom*.5
				var pt: Vector2=(Vector2(row["anchor"][0],row["anchor"][1])-origin)*zoom
				var pivot: Array=a["pivot"]
				var sz: Array=a["size"]
				var rect: Rect2=Rect2(pt-Vector2(pivot[0],pivot[1])*scale_factor,Vector2(sz[0],sz[1])*scale_factor)
				if not rect.intersects(margin):continue
				var w: float=minf(46.0,float(sz[0])*.13)*zoom*float(row["scale"])
				canvas.props.append({"file":entry["page"],"dest":rect,"src":Rect2(rr[0],rr[1],rr[2],rr[3]),"detail":row["layer"]=="ground_detail","shadow":Rect2(pt-Vector2(w,w*.34),Vector2(2*w,.68*w))})
			canvas.queue_redraw()
			for i in range(8):
				await process_frame
				await RenderingServer.frame_post_draw
			var tag: String="pxt_r%02d_%03d"%[r,roundi(zoom*100)]
			assert(root.get_texture().get_image().save_png(folder+"/"+tag+"_godot.png")==OK)
			var samples: Array[float]=[]
			var rebuilds_before: int=canvas.rebuilds
			for i in range(120):
				canvas.position=Vector2(sin(i*.07)*34,cos(i*.06)*24)
				var start:=Time.get_ticks_usec()
				await process_frame
				await RenderingServer.frame_post_draw
				samples.append(float(Time.get_ticks_usec()-start)/1000.0)
			assert(canvas.rebuilds==rebuilds_before,"static pan redrew terrain")
			samples.sort()
			var total: float=0.0
			for ms in samples:total+=ms
			results.append({"realm":r,"zoom":zoom,"mean_ms":total/120.0,"p95_ms":samples[113],"fixture_fps":120000.0/total,"samples":120,"resident_rgba8_estimate":memory,"terrain_chunks":canvas.ground.size(),"atlas_pages":atlas_pages,"cached_props":canvas.props.size(),"pan_rebuilds":canvas.rebuilds-rebuilds_before,"terrain_bake_scale":3,"baked_sprite_shadows":canvas.baked_shadows,"renderer":RenderingServer.get_video_adapter_name(),"art_only":true})
	var f:=FileAccess.open(folder+"/pxt_performance.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"scope":"isolated baked terrain and art composition, not Web gameplay benchmark","results":results},"\t"))
	f.close()
	print("PXT_NATIVE_REVIEW ",JSON.stringify(results))
	quit()
