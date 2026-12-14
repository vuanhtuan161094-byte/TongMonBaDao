extends SceneTree
# Read-only native art evidence fixture. No game scene, Save, navigation or gameplay.
class ArtCanvas extends Node2D:
	var art: Array = []
	var textures: Dictionary = {}
	var surface: Texture2D
	var shadow: Texture2D
	var view_zoom: float = 1.0
	var cached_rects: Array[Rect2] = []
	var rebuilds: int = 0
	func visible_now() -> int:
		var count: int=0
		for rect in cached_rects:
			if Rect2(rect.position+position,rect.size).intersects(Rect2(0,0,1280,720)):
				count+=1
		return count
	func _draw() -> void:
		# Cache immutable commands for one zoom and realm, moving the canvas
		# during pan. Margin bounds the exact +/-34, +/-24px review motion.
		rebuilds+=1
		cached_rects.clear()
		var clip:=Rect2(-36,-26,1352,772)
		var center:=Vector2(640,360)
		draw_rect(clip,Color("#26372f"))
		if surface==null or textures.is_empty():
			return
		var step:=512.0*view_zoom
		var origin:=center-Vector2(step,step)
		var x0:=floori((clip.position.x-origin.x)/step)
		var x1:=ceili((clip.end.x-origin.x)/step)
		var y0:=floori((clip.position.y-origin.y)/step)
		var y1:=ceili((clip.end.y-origin.y)/step)
		for y in range(y0,y1):
			for x in range(x0,x1):
				draw_texture_rect(surface,Rect2(origin+Vector2(x,y)*step,Vector2(step,step)),false)
		var commands: Array=[]
		for row: Dictionary in art:
			var pt: Vector2=center+(row["position"]-center)*view_zoom
			var asset: Dictionary=row["asset"]
			var lod_key: String="1" if view_zoom<1.0 else "0"
			var lod: Dictionary=asset["lod"][lod_key]
			var rr: Array=lod["rect"]
			var pivot: Array=asset["pivot"]
			var size: Array=asset["size"]
			var scale_factor: float=view_zoom*.50
			var rect:=Rect2(pt-Vector2(pivot[0],pivot[1])*scale_factor,Vector2(size[0],size[1])*scale_factor)
			if not rect.intersects(clip):continue
			cached_rects.append(rect)
			commands.append({"pt":pt,"rect":rect,"source":Rect2(rr[0],rr[1],rr[2],rr[3]),"page":lod["page"],"detail":asset["layer"]=="ground_detail"})
		# Ground details first; a single common baked shadow texture in its
		# own pass; then depth-sorted atlas commands without transform churn.
		for cmd: Dictionary in commands:
			if cmd["detail"]:
				draw_texture_rect_region(textures[cmd["page"]],cmd["rect"],cmd["source"])
		for cmd: Dictionary in commands:
			if not cmd["detail"]:
				draw_texture_rect(shadow,Rect2(cmd["pt"]-Vector2(24,8.4)*view_zoom,Vector2(48,16.8)*view_zoom),false)
		for cmd: Dictionary in commands:
			if not cmd["detail"]:
				draw_texture_rect_region(textures[cmd["page"]],cmd["rect"],cmd["source"])

var canvas: ArtCanvas
var folder: String
var data: Dictionary
func _initialize() -> void:
	call_deferred("_run")
func _texture(path: String) -> Texture2D:
	var image := Image.load_from_file(path)
	assert(image != null and not image.is_empty(),path)
	return ImageTexture.create_from_image(image)
func _run() -> void:
	folder=OS.get_cmdline_user_args()[0]
	data=JSON.parse_string(FileAccess.get_file_as_string(folder+"/registry.json"))
	root.size=Vector2i(1280,720)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	canvas=ArtCanvas.new()
	var shadow_image:=Image.create_empty(64,32,false,Image.FORMAT_RGBA8)
	for y in range(32):
		for x in range(64):
			var d:=Vector2((float(x)+.5-32.0)/32.0,(float(y)+.5-16.0)/16.0).length()
			var a:=.18*clampf((1.0-d)*3.0,0.0,1.0)
			shadow_image.set_pixel(x,y,Color(.02,.04,.025,a))
	canvas.shadow=ImageTexture.create_from_image(shadow_image)
	root.add_child(canvas)
	var results: Array = []
	for realm in range(1,4):
		canvas.textures.clear()
		canvas.art.clear()
		canvas.surface=null
		var raw_bytes: int=0
		var active_lod: int=-1
		var surface: Dictionary=data["surfaces"][realm-1]
		canvas.surface=_texture(folder+"/"+str(surface["chunk"]))
		raw_bytes+=int(surface["rgba8_bytes"])
		var available: Array=[]
		for asset: Dictionary in data["assets"]:
			if int(asset["realm"])==realm and int(asset["rotation"])==0:
				available.append(asset)
		assert(available.size()==6)
		# Repeat raster modules in a visual stress gallery, not a physical world layout.
		for i in range(144):
			var x:=float(i%12)
			var y:=float(i/12)
			var pos:=Vector2(100+x*99.0+sin(float(i)*2.1)*20.0,90+y*51.0)
			canvas.art.append({"position":pos,"asset":available[(i*5+i/12)%6]})
		canvas.art.sort_custom(func(a,b):
			var a_layer: int=0 if a["asset"]["layer"]=="ground_detail" else 1
			var b_layer: int=0 if b["asset"]["layer"]=="ground_detail" else 1
			return a_layer<b_layer if a_layer!=b_layer else a["position"].y<b["position"].y)
		for zoom in [1.0,1.8,2.4,0.65]:
			canvas.view_zoom=zoom
			var wanted_lod: int=1 if zoom<1.0 else 0
			if active_lod!=wanted_lod:
				canvas.textures.clear()
				canvas.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				raw_bytes=int(surface["rgba8_bytes"])+64*32*4
				for page: Dictionary in data["pages"]:
					if int(page["realm"])==realm and int(page["lod"])==wanted_lod:
						canvas.textures[page["file"]]=_texture(folder+"/"+str(page["file"]))
						raw_bytes+=int(page["rgba8_bytes"])
				assert(not canvas.textures.is_empty())
				active_lod=wanted_lod
			canvas.position=Vector2.ZERO
			canvas.queue_redraw()
			for i in range(8):
				await process_frame
				await RenderingServer.frame_post_draw
			var tag: String="r%02d_%03d"%[realm,roundi(zoom*100)]
			var error:=root.get_texture().get_image().save_png(folder+"/"+tag+"_godot.png")
			assert(error==OK)
			var samples: Array[float]=[]
			var visible_max: int=0
			var rebuilds_before: int=canvas.rebuilds
			for i in range(120):
				canvas.position=Vector2(sin(i*.07)*34.0,cos(i*.06)*24.0)
				var start:=Time.get_ticks_usec()
				await process_frame
				await RenderingServer.frame_post_draw
				samples.append(float(Time.get_ticks_usec()-start)/1000.0)
				visible_max=maxi(visible_max,canvas.visible_now())
			assert(canvas.rebuilds==rebuilds_before,"static commands rebuilt during pan")
			samples.sort()
			var sum_ms: float=0.0
			for ms in samples:sum_ms+=ms
			results.append({"realm":realm,"zoom":zoom,"samples":samples.size(),"mean_ms":sum_ms/samples.size(),"p95_ms":samples[113],"fixture_fps":1000.0/(sum_ms/samples.size()),"peak_visible_objects":visible_max,"cached_draw_candidates":canvas.cached_rects.size(),"pan_command_rebuilds":canvas.rebuilds-rebuilds_before,"resident_rgba8_estimate":raw_bytes,"active_lod":active_lod,"resident_atlas_pages":canvas.textures.size(),"renderer":RenderingServer.get_video_adapter_name(),"art_only":true})
		canvas.textures.clear()
		canvas.surface=null
		canvas.art.clear()
		canvas.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
	var f:=FileAccess.open(folder+"/godot_performance.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"scope":"isolated native art gallery; cached static draw commands, same 144-instance layout and 120 pan samples; not Web or combat benchmark","results":results}, "\t"))
	f.close()
	print("UWL_GODOT_REVIEW ", JSON.stringify(results))
	quit()
