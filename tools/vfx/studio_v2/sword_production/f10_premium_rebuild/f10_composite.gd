extends Node2D
# F10 Premium reconstruction, isolated visual fixture. No combat events.
const Actor = preload("res://actor/performer.gd")
const BLADE = preload("res://blade.png")
const IMPACT = preload("res://impact_atlas.png")
const STONE = preload("res://actor/pve_stone_clearing.webp")
const FLOW = preload("res://blade_flow.gdshader")
const RIBBON = preload("res://ribbon.gdshader")
const PILLAR = preload("res://pillar.gdshader")
const CENTER := Vector2(790,420)
const BIRTH := 0.20
const FINAL := 3.14
const WAVE := [1.04,1.53,2.02,2.51]
const CYCLE := 5.0
var swords: Array[Sprite2D] = []
var ribbons: Array[MeshInstance2D] = []
var mats: Array[ShaderMaterial] = []
var actor := Actor.new()
var front := Node2D.new()
var pillar := Sprite2D.new()
var column_mat := ShaderMaterial.new()
var t := 0.0
var speed := 1.0
var bright := false
var recording := false
var frames := 0
var paused := false
var camera_scale := 1.0
func envelope(v:float) -> float:
	var u := clampf(v,0.0,1.0)
	return u*u*(3.0-2.0*u)
func project(x:float,y:float,z:float=0.0) -> Vector2:
	return CENTER+Vector2((x-y)*25.0,(x+y)*13.0-z)
func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg=="--capture": recording=true
		if arg=="--slow": speed=0.5
		if arg=="--light": bright=true
		if arg=="--game-scale": camera_scale=0.73
	actor.position=Vector2(284,466)
	actor.scale=Vector2.ONE*2.8
	actor.z_index=2
	add_child(actor)
	actor.sample(0.0)
	for layer in range(3):
		var m := ShaderMaterial.new()
		m.shader=FLOW
		m.set_shader_parameter("layer",layer)
		mats.append(m)
	for i in range(36):
		for layer in range(3):
			var s := Sprite2D.new()
			s.texture=BLADE
			s.material=mats[layer]
			s.visible=false
			add_child(s)
			swords.append(s)
	for i in range(4):
		var m := ShaderMaterial.new()
		m.shader=RIBBON
		m.set_shader_parameter("variant",float(i))
		var ribbon := MeshInstance2D.new()
		ribbon.material=m
		ribbon.z_index=1 if i<2 else 4
		add_child(ribbon)
		ribbons.append(ribbon)
	var img := Image.create(4,4,false,Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	pillar.texture=ImageTexture.create_from_image(img)
	pillar.scale=Vector2(260,560)/4.0
	pillar.position=CENTER+Vector2(0,-190)
	column_mat.shader=PILLAR
	pillar.material=column_mat
	pillar.z_index=5
	pillar.visible=false
	add_child(pillar)
	front.z_index=6
	add_child(front)
	front.draw.connect(draw_front)
	print("F10_REBUILD_READY swords=",swords.size()," ribbons=",ribbons.size()," waves=",WAVE.size())
	sample()
func home(i:int,at:float) -> Vector2:
	var group := floori(float(i)/3.0)
	var slot := i%3
	var a := float(group)*TAU/12.0+at*0.75+float(slot-1)*0.10
	var r := 8.0+float(slot)*0.82+0.45*sin(at*4.0+float(group))
	var z := 76.0+float(slot)*24.0+25.0*sin(a*2.0+at)
	return project(cos(a)*r,sin(a)*r,z)
func target(i:int) -> Vector2:
	var group := floori(float(i)/3.0)
	var a := float(group)*TAU/12.0
	return project(cos(a)*1.45,sin(a)*1.45,7.0+float(i%3)*3.0)
func launch(i:int) -> float:
	return float(WAVE[floori(float(i)/3.0)%4])+float(i%3)*0.036
func flight(i:int,at:float) -> Vector2:
	var start := launch(i)
	if at<start:
		var grow := envelope((at-BIRTH)/0.48)
		return (actor.position+Vector2(48,-102)).lerp(home(i,at),grow)
	var u := clampf((at-start)/0.40,0.0,1.0)
	var a := home(i,start)
	var b := target(i)
	return a.lerp(b,pow(u,1.42))+Vector2(0,-96.0*sin(PI*u))
func sample() -> void:
	actor.sample(0.10 if t<0.8 else (0.23 if t<3.20 else 0.65))
	for m in mats:
		m.set_shader_parameter("clock",t)
	for i in range(36):
		var start := launch(i)
		var age := t-start
		var power := envelope((t-BIRTH-float(i%3)*0.035)/0.35)*(1.0-envelope((age-0.36)/0.11))
		var at := flight(i,t)
		var f := target(i)-at
		if age>0.0:
			f=flight(i,minf(start+0.40,t+0.02))-flight(i,maxf(start,t-0.025))
		if f.length_squared()<0.01:
			f=Vector2(0,1)
		f=f.normalized()
		var size := lerpf(78.0,135.0,envelope(age/0.19))*camera_scale
		for layer in range(3):
			var s := swords[i*3+layer]
			s.visible=power>0.005
			var factor := 1.0 if layer==1 else (1.17 if layer==0 else 0.88)
			s.scale=Vector2.ONE*(size*factor/float(BLADE.get_width()))
			s.position=at-f*(size*0.27+(1.0 if layer==2 else 0.0)*22.0*envelope(age/0.1))
			s.rotation=f.angle()
			s.z_index=3 if at.y>CENTER.y-95 else 1
			var color := Color(0.69,0.76,1.0,power)
			if layer==2:
				color=Color(0.51,0.39,1.0,power*0.40*envelope(age/0.08))
			s.modulate=color
	for i in range(4):
		build_ribbon(i)
	var burst := t-FINAL
	pillar.visible=burst>=0.0 and burst<0.88
	column_mat.set_shader_parameter("age",clampf(burst/0.88,0.0,1.0))
	front.queue_redraw()
	queue_redraw()
func ribbon_point(i:int,u:float) -> Vector2:
	var a := float(i)*PI*0.5+t*(1.35 if i%2==0 else -1.1)+u*PI*1.55
	var shrink := 1.0-0.73*envelope((t-2.63)/0.50)
	var r := (7.0+1.3*sin(u*PI)+float(i%2)*1.7)*shrink
	var z := 25.0+float(i%2)*64.0+56.0*sin(u*PI)+14.0*sin(a*2.0)
	return project(cos(a)*r,sin(a)*r,z)
func build_ribbon(i:int) -> void:
	var m := ribbons[i].material as ShaderMaterial
	var power := envelope((t-0.18)/0.6)*(1.0-envelope((t-FINAL)/0.48))
	m.set_shader_parameter("clock",t)
	m.set_shader_parameter("power",power)
	ribbons[i].visible=power>0.01
	if power<=0.01:
		return
	var verts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for j in range(65):
		var u := float(j)/64.0
		var pos := ribbon_point(i,u)
		var delta := ribbon_point(i,minf(1.0,u+0.01))-ribbon_point(i,maxf(0.0,u-0.01))
		var normal := delta.normalized().orthogonal()
		var width := (3.0+17.0*sin(PI*u))*camera_scale
		verts.append(pos-normal*width)
		verts.append(pos+normal*width)
		uvs.append(Vector2(u,0))
		uvs.append(Vector2(u,1))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=verts
	arrays[Mesh.ARRAY_TEX_UV]=uvs
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	ribbons[i].mesh=mesh
func arc_points(radius:float,start:float,span:float,z:float=0.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	for j in range(65):
		var a := start+span*float(j)/64.0
		points.append(project(cos(a)*radius,sin(a)*radius,z))
	return points
func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("b2b7b2") if bright else Color("111a28"))
	draw_texture_rect(STONE,Rect2(0,0,1280,720),false,Color(1,1,1,0.80 if bright else 0.54))
	var k := envelope(t/0.60)*(1.0-envelope((t-3.6)/1.15))
	for ring in range(3):
		var rad := 7.8+float(ring)*0.62
		for i in range(12):
			var a := float(i)*TAU/12.0+t*0.18*(1.0 if ring%2==0 else -1.0)
			var points := arc_points(rad,a,TAU/12.0*0.82)
			draw_polyline(points,Color(0.28,0.35,1.0,k*0.13),10.0,true)
			draw_polyline(points,Color(0.45,0.80,1.0,k*0.65),1.8,true)
			if ring==1:
				var b := project(cos(a)*rad,sin(a)*rad)
				var c := project(cos(a)*(rad-0.39),sin(a)*(rad-0.39))
				draw_line(b,c,Color(0.65,0.86,1.0,k*0.66),2.0,true)
	var age := t-FINAL
	if age>=0.0:
		var strength := envelope(age/0.1)*(1.0-envelope((age-0.65)/1.1))
		for i in range(12):
			var a := float(i)*TAU/12.0+0.12*sin(float(i)*5.0)
			var points := PackedVector2Array([CENTER])
			for j in range(1,7):
				var b := a+0.12*sin(float(j)*4.3+float(i)*2.1)
				points.append(project(cos(b)*float(j)*0.88,sin(b)*float(j)*0.88))
			draw_polyline(points,Color(0.02,0.025,0.065,strength*0.85),5.0,true)
			draw_polyline(points,Color(0.48,0.58,1.0,strength*0.75),1.8,true)
func impact_frame(frame:int,at:Vector2,size:float,alpha:float) -> void:
	var cell := Vector2(IMPACT.get_width()/4.0,IMPACT.get_height()/6.0)
	var region := Rect2(Vector2(frame%4,floori(float(frame)/4.0))*cell,cell)
	front.draw_texture_rect_region(IMPACT,Rect2(at-Vector2(size*0.5,size*0.60),Vector2.ONE*size),region,Color(0.88,0.83,1.0,alpha))
func draw_front() -> void:
	for group in range(12):
		var a := t-launch(group*3)-0.38
		if a>=0.0 and a<0.43:
			var u := a/0.43
			impact_frame(18+mini(5,int(u*6.0)),target(group*3),210.0,1.0-envelope(u*0.9))
	var age := t-FINAL
	if age>=0.0 and age<1.65:
		var u := age/1.65
		impact_frame(18+mini(5,int(age*9.0)),CENTER,490.0,1.0-envelope((age-0.38)/0.95))
		# FX09–12: local fracture, ballistic stone silhouettes, dust and lingering motes.
		for i in range(42):
			var a := float(i)*2.399963
			var radius := (30.0+float(i%8)*13.0)*envelope(age/0.84)
			var height := maxf(0.0,(100.0+float(i%5)*27.0)*age-165.0*age*age)
			var pos := CENTER+Vector2(cos(a)*radius*2.0,sin(a)*radius)-Vector2(0,height)
			var fade := 1.0-envelope((age-0.45)/1.0)
			if i<16 and height>0.0:
				var s := 3.0+float(i%4)*2.1
				front.draw_colored_polygon(PackedVector2Array([pos+Vector2(-s,0),pos+Vector2(0,-s*0.7),pos+Vector2(s,0),pos+Vector2(0,s*0.5)]),Color(0.35,0.40,0.51,fade))
			else:
				front.draw_circle(pos,2.0+float(i%3),Color(0.64,0.72,1.0,fade*0.48))
		for i in range(14):
			var a := float(i)*TAU/14.0
			var pos := CENTER+Vector2(cos(a)*age*160,sin(a)*age*70)
			front.draw_circle(pos,8.0+age*9.0,Color(0.42,0.46,0.61,0.035*(1.0-u)))
	front.draw_rect(Rect2(0,0,1280,49),Color(0.04,0.07,0.12,0.92))
	front.draw_string(ThemeDB.fallback_font,Vector2(25,31),"F10  /  VAN KIEM NGU LENH   |   PREMIUM RECONSTRUCTION",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("cde5ff"))
	front.draw_string(ThemeDB.fallback_font,Vector2(25,695),"36 blades / 12 clusters / 4 waves / Final 3.14 s   |   %.2f s   |   ART FIXTURE" % t,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("b4c9ec"))
func _process(delta:float) -> void:
	if paused:
		return
	frames+=1
	t=fposmod(float(frames)/60.0*speed if recording else t+delta*speed,CYCLE)
	sample()
	if recording and frames==600:
		print("F10_REBUILD_DONE frames=600")
func _input(event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: paused=not paused
			KEY_R: t=0.0;frames=0;sample()
			KEY_1: speed=1.0
			KEY_2: speed=0.5
			KEY_B: bright=not bright;sample()
