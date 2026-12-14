extends Node2D
## Studio-only sampler. Absolute time makes seeks independent of playback history.
var library: Dictionary
var pool: Array[Sprite2D] = []
var textures := {}
var tracks := []
var active := 0
var plus := CanvasItemMaterial.new()
var edges := {}
var lens := ShaderMaterial.new()

func _ready() -> void:
	z_index = 5
	plus.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lens.shader = preload("refraction.gdshader")
	library = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir()+"/components.json"))

	for id in library:
		if library[id].has("bounds"):
			var b: Array = library[id].bounds
			var mat := ShaderMaterial.new()
			mat.shader = preload("feather.gdshader")
			mat.set_shader_parameter("bounds",Vector4(b[0],b[1],b[2],b[3]))
			edges[id] = mat

func configure(rows: Array, contact_time: float) -> void:
	tracks.clear()
	var times := {}
	for index in mini(24,rows.size()):
		var row: Dictionary = rows[index]
		if not library.has(row.id):
			continue
		var at := float(row.delay)
		if row.trigger == "contact":
			if contact_time < 0:
				continue
			at += contact_time
		elif row.trigger == "parent":
			if not times.has(int(row.parent)):
				continue
			at += times[int(row.parent)]
		if not row.on:
			continue
		times[index] = at
		if not textures.has(row.id):
			textures[row.id] = load(get_script().resource_path.get_base_dir()+"/"+library[row.id].file)
		tracks.append({"at":at,"row":row,"color":Color.from_string(row.tint,Color.WHITE)})
	if rows.is_empty():
		for sprite in pool:
			sprite.queue_free()
		pool.clear()
		textures.clear()

func display(t: float, magnification: float) -> void:
	position = Vector2(640,320)
	scale = Vector2.ONE*magnification
	active = 0
	for track in tracks:
		var row: Dictionary = track.row
		var u := (t-float(track.at))/maxf(.01,row.life)
		if u < 0 or u >= 1 or not row.on:
			continue
		var spec: Dictionary = library[row.id]
		var total := clampi(int(row.count),1,20)
		for i in total:
			if active == pool.size():
				var sprite := Sprite2D.new()
				add_child(sprite)
				pool.append(sprite)
			var s := pool[active]
			active += 1
			s.show()
			s.texture = textures[row.id]
			s.hframes = int(spec.cols)
			s.vframes = int(spec.rows)
			s.frame = int(u*s.hframes*s.vframes)
			s.material = lens if row.blend=="lens" else (plus if row.blend=="add" else edges.get(row.id))
			s.z_index = clampi(row.z,-4,4)
			var size := s.texture.get_size()/Vector2(s.hframes,s.vframes)
			s.offset = size*(Vector2(.5,.5)-Vector2(row.px,row.py))
			var growth := 1.
			var fade := smoothstep(0.,.12,u)*(1.-smoothstep(.56,1.,u))
			var angle := deg_to_rad(row.angle+row.spin*u)
			var motion := Vector2(row.x,row.y)+Vector2(row.dx,row.dy)*u
			motion.y -= 4.*row.arc*u*(1.-u)
			match spec.motion:
				"wave": growth = .13+1.24*(1.-pow(1.-u,3.))
				"burst":
					growth = .48+.66*(1.-pow(1.-u,6.))
					fade = smoothstep(0.,.045,u)*(1.-smoothstep(.22,1.,u))
				"gather": growth = 1.35-.85*u
				"decal": growth = .35+.65*smoothstep(0.,.28,u)
				"mist": growth = .6+.6*u
				"fade": growth = 1.+.32*u
				"float": motion.y -= sin(u*PI)*14.
				"sweep": angle += lerpf(-.52,.52,u)
			if total>1:
				var a := TAU*((float(i)+.35*sin(8.3*i))/total-.25)
				var spread: float = u*(2.-u)*row.radius*(.72+.28*cos(i*13.7))
				motion += Vector2(cos(a),sin(a)*.64)*spread
				angle += a
				if spec.motion=="scatter":
					motion.y += row.arc*u*(.95*sin(i*4.74)+.3)
					angle += sin(i*3.64)*u*2.
				growth *= .78+.22*sin(i*2.3)
			s.rotation = angle
			s.position = motion
			s.scale = Vector2.ONE*(spec.width*row.scale*growth/size.x)
			s.modulate = Color(track.color,fade*row.opacity)
	for i in range(active,pool.size()):
		pool[i].hide()
