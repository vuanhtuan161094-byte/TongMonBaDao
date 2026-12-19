extends Node2D
# Immediate texture batches. The same xy/uv/rgba stream is used for the headless renderer.
var imgs = []
var names = {}
var stream = PackedFloat32Array()
# Optional native presentation UV bounds; the original 17-float replay stream stays unchanged.
var ribbon_uv = {}
var items = []
var add_mat = CanvasItemMaterial.new()
var camera_scale = 1.0
var center = Vector2(640,390)
var detail = 0
var add = true
var zoom = 1.8
var pressure = 0.0
var tier_hold = 0.0

func prepare(dump):
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var list = JSON.parse_string(FileAccess.get_file_as_string("res://assets.json"))
	var file
	if dump:
		file = FileAccess.open("res://capture/maps.bin",FileAccess.WRITE)
		file.store_32(list.size())
	for key in list:
		var im = Image.load_from_file("res://tex/"+key+".png")
		im.convert(Image.FORMAT_RGBA8)
		names[key] = imgs.size()
		im.generate_mipmaps()
		imgs.append(ImageTexture.create_from_image(im))
		if dump:
			var layers = 1
			while min(im.get_width(),im.get_height()) >> layers >= 2:
				layers += 1
			file.store_32(layers)
			var data=im.get_data()
			for j in layers:
				var w=im.get_width()>>j
				var h=im.get_height()>>j
				var offset=im.get_mipmap_offset(j)
				file.store_32(w)
				file.store_32(h)
				file.store_buffer(data.slice(offset,offset+4*w*h))
	if dump: file.close()

func choose_lod(count,dt,cost,coverage):
	pressure = lerpf(pressure,cost,1.0-exp(-dt*6.0))
	tier_hold -= dt
	var tier = 3 if count>=22 or pressure>27 else (2 if count>=9 or coverage>1.9 or pressure>21 else (1 if count>=4 or zoom<1.3 or pressure>17.5 else 0))
	if tier>detail or tier_hold<=0.0 and tier<detail and pressure<16.5:
		detail=tier
		tier_hold=.45

func quad(key,a,b,c,d,col,op,end,plus=true,u=1.0,v=1.0):
	if max(op,end)<.002: return
	if max(a.x,b.x,c.x,d.x)<0 or min(a.x,b.x,c.x,d.x)>1280 or max(a.y,b.y,c.y,d.y)<0 or min(a.y,b.y,c.y,d.y)>720:return
	stream.append_array(PackedFloat32Array([names[key],int(plus),col.r,col.g,col.b,clampf(op,0,1),clampf(end,0,1),u,v,a.x,a.y,b.x,b.y,c.x,c.y,d.x,d.y]))

func tile(key,p,w,h,theta,col,op,plus=true,squash=1.0):
	if op<.002:return
	var i=Vector2.from_angle(theta)*w*.5
	var j=-Vector2.from_angle(theta).orthogonal()*h*.5
	i.y*=squash
	j.y*=squash
	quad(key,p-i-j,p+i-j,p+i+j,p-i+j,col,op,op,plus)

func apply_canvas():
	var batch=0
	var i=0
	while i<stream.size():
		var key=int(stream[i])
		var plus=stream[i+1]>0
		var idx=PackedInt32Array()
		var pts=PackedVector2Array()
		var colors=PackedColorArray()
		var uv=PackedVector2Array()
		while i<stream.size() and int(stream[i])==key and (stream[i+1]>0)==plus:
			var j=pts.size()
			idx.append_array(PackedInt32Array([j,j+1,j+3,j+2,j+3,j+1]))
			for k in 4:
				var rx=k==1 or k==2
				pts.append(Vector2(stream[i+9+k*2],stream[i+10+k*2]))
				var bounds=ribbon_uv.get(i,Vector2(-1,-1))
				var ux=(bounds.y if rx else bounds.x) if bounds.x>=0 else .5+(.5 if rx else -.5)*stream[i+7]
				uv.append(Vector2(ux,.5+(.5 if k>=2 else -.5)*stream[i+8]))
				colors.append(Color(stream[i+2],stream[i+3],stream[i+4],stream[i+6] if rx else stream[i+5]))
			i+=17
		if items.size()<=batch:
			var ci=RenderingServer.canvas_item_create()
			RenderingServer.canvas_item_set_parent(ci,get_canvas_item())
			RenderingServer.canvas_item_set_default_texture_filter(ci,RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
			items.append(ci)
		var rid=items[batch]
		RenderingServer.canvas_item_set_draw_index(rid,batch)
		RenderingServer.canvas_item_clear(rid)
		RenderingServer.canvas_item_set_material(rid,add_mat.get_rid() if plus else RID())
		RenderingServer.canvas_item_add_triangle_array(rid,idx,pts,colors,uv,PackedInt32Array(),PackedFloat32Array(),imgs[key].get_rid())
		batch+=1
	for j in range(batch,items.size()):RenderingServer.canvas_item_clear(items[j])

func _exit_tree():
	for item in items:RenderingServer.free_rid(item)
