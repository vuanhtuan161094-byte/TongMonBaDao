extends SceneTree
class Review extends Node2D:
	var meta: Dictionary = {}
	var tex: Dictionary = {}
	var elapsed := 0.0
	func _ready() -> void:
		meta = JSON.parse_string(FileAccess.get_file_as_string("res://xcp_review/meta.json"))
		for k in meta:
			tex[k] = ImageTexture.create_from_image(Image.load_from_file("res://xcp_review/"+k+".png"))
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	func _process(delta: float) -> void:
		elapsed += delta
		queue_redraw()
	func sprite(k: String, pos: Vector2, scale_factor: float) -> void:
		var m: Dictionary = meta[k]
		var t: Texture2D = tex[k]
		var anchor := Vector2(float(m.root[0]),float(m.root[1]))
		draw_texture_rect(t,Rect2(pos-anchor*scale_factor,t.get_size()*scale_factor),false)
	func _draw() -> void:
		if tex.is_empty(): return
		var font := ThemeDB.fallback_font
		draw_rect(Rect2(0,0,1280,720),Color("#283631"))
		draw_string(font,Vector2(50,43),"XCP01 R3 | native Godot 4.7.2 candidate comparison",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color.WHITE)
		draw_string(font,Vector2(50,72),"Projected heights: diagnostics only; JX2 zoom not calibrated. Not live PvE.",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#c8d3ca"))
		var keys := ["AS48","AS49","r3_game"]
		var sizes := [70.0,84.0,100.0,120.0]
		for i in range(4):
			var y: float = 210.0+i*130.0
			draw_line(Vector2(60,y),Vector2(1210,y),Color("#52665d"))
			draw_string(font,Vector2(65,y-12),str(int(sizes[i]))+"px",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
			for j in range(3):
				var k: String = keys[j]
				var x: float = 285.0+j*245.0
				sprite(k,Vector2(x,y),sizes[i]/float(meta[k].height))
				if i==0:draw_string(font,Vector2(x-30,y+24),k,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color.WHITE)
			var frame := int(elapsed*12.0)%7
			sprite("armed_%02d"%frame,Vector2(1080,y),sizes[i]/float(meta["r3_game"].height))
		draw_string(font,Vector2(1020,234),"R3 attack",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color.WHITE)
func _initialize() -> void:
	root.add_child(Review.new())
