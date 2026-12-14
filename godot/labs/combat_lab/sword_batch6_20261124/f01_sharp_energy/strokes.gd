extends Node2D
## Deterministic short-lived particles and ribbon. All instances share this additive material.
const Arc = preload("crescent.gd")
const SPARK = preload("spark.png")
const HALO = preload("halo.png")
const WARM := Color("ffad49")
const WHITE := Color("fffae8")
const CONTACT := .32
const RELEASE := .20
const STEP := 1./300.
var layers: Dictionary
var tips: PackedVector2Array
var clock := 0.
var hit := true
var history := PackedVector2Array()
var last_tick := -1
var strip := PackedVector2Array()
var colors := PackedColorArray()
var triangles := PackedInt32Array()


func trail_point(s: float) -> Vector2:
	# The cels are discrete. Interpolate their registered anchors only for the motion path.
	if s>.256:
		# Continue the registered tip along the SAME stroke, leaving a short trailing edge.
		var progress := smoothstep(.256,.493,s)
		var edge_u := .42+.55*progress
		var edge := Arc.edge(edge_u)+Arc.motion(Vector2(edge_u,.72),minf(s,.493)-RELEASE)
		return tips[2].lerp(edge,smoothstep(.256,.287,s))
	var u := smoothstep(.176,.256,s)
	return tips[1].bezier_interpolate(tips[1]+Vector2(15,2),tips[2]+Vector2(6,-18),tips[2],u)

func sample(s: float, contact_enabled: bool) -> void:
	clock = s
	hit = contact_enabled
	var tick := int(floor(s/STEP))
	if last_tick < 0 or tick < last_tick or tick-last_tick > 64 or s >= .71:
		history.clear()
		last_tick = tick-65
	if layers.ribbon and s >= .176 and s < .71:
		for k in range(maxi(last_tick+1,tick-64),tick+1):
			var p := trail_point(k*STEP)
			if history.size() and history[-1].distance_to(p) > 22.:
				history.clear()
			history.append(p)
			if history.size()>65:
				history.remove_at(0)
	else:
		history.clear()
	last_tick = tick if not history.is_empty() else -1
	queue_redraw()

func ribbon() -> void:
	strip.clear()
	colors.clear()
	triangles.clear()
	var normal := Vector2.ZERO
	var last := Vector2.ZERO
	var old_color := Color.TRANSPARENT
	for i in history.size():
		var age := clock-(last_tick-history.size()+1+i)*STEP
		var taper := sin(PI*clampf((clock-age-.176)/.08,0,1))
		if clock-age>.256:
			taper = .39*sin(PI*clampf((clock-age-.256)/.237,0,1))
		var fade := pow(clampf(1.-age/.182,0,1),1.5)*taper
		var p := history[i]
		var color := Color(WARM,fade*.48)
		if i and p.distance_squared_to(last)>.001 and fade>.0001:
			var n := (p-last).normalized().orthogonal()*fade*5.2
			if normal == Vector2.ZERO:
				normal = n*.025
			var k := strip.size()
			strip.append_array(PackedVector2Array([last+normal,p+n,p-n,last-normal,last,p,p-n*.13,last-normal*.13]))
			colors.append_array(PackedColorArray([old_color,color,Color(WARM,0),Color(WARM,0),old_color,color,color,old_color]))
			triangles.append_array(PackedInt32Array([k,k+1,k+2,k,k+2,k+3,k+4,k+5,k+6,k+4,k+6,k+7]))
			normal = n
		old_color = color
		last = p
	if not triangles.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),triangles,strip,colors,PackedVector2Array())

func light(at: Vector2, size: Vector2, alpha: float) -> void:
	if layers.halo and alpha > 0.:
		draw_texture_rect(HALO,Rect2(at-size*.5,size),false,Color(WARM,alpha))

func streak(at: Vector2, angle: float, length: float, thickness: float, tint: Color) -> void:
	draw_set_transform(at,angle)
	var size := Vector2(length,thickness)
	draw_texture_rect(SPARK,Rect2(-size*.5,size),false,tint)

func charge() -> void:
	var at := tips[0] if clock<.085 else tips[1]
	var pulse := smoothstep(.0,.206,clock)
	var axis := Vector2.from_angle(deg_to_rad(-5. if clock<.085 else -60.))
	light(at,Vector2.ONE*(14.+pulse*30.),pulse*.85)
	streak(at-axis*16.,axis.angle(),52.*pulse,11.,Color(WARM,pulse*.68))
	draw_set_transform(Vector2.ZERO)
	for i in 8:
		var u := clampf((clock-.012*i)/.118,0,1)
		var ray := Vector2.from_angle(i*2.4+.45*u)
		streak(at+ray*(1.-u)*(12.+i*2.),ray.angle(),11.*sin(u*PI),2.,Color(WARM,sin(u*PI)*pulse))
	streak(at,-.26,31.*pulse,6.,Color(WHITE,pulse))
	streak(at,1.3,13.*pulse,3.,Color(WHITE,pulse))
	draw_set_transform(Vector2.ZERO)

func spray(t: float) -> void:
	# Twelve slipping edge chips, spaced by arc length and emitted behind the reveal front.
	for i in 12:
		var u := .16+.56*fmod(.618*i,1.)
		var birth := .142*pow(u,1./1.56)+.007
		var age := (t-birth)/(.14+.021*(i%5))
		if age<=0 or age>=1:
			continue
		var dir := Vector2.from_angle(-.16-u*u*.97+.1*sin(i*3.))
		var p := Arc.edge(u)+Arc.motion(Vector2(u,.72),birth)
		p += dir*(age*(2.-age))*(9.+i)
		p += dir.orthogonal()*((6.+i*.8)*age*(-1 if i%3==0 else 1))
		streak(p,dir.angle(),8.+(i%4)*5.,2.+i%3,Color(WARM,sin(age*PI)))
	draw_set_transform(Vector2.ZERO)

func impact(t: float) -> void:
	var origin := Arc.edge(.69)+Arc.motion(Vector2(.69,.72),CONTACT-RELEASE)
	var flash := 1.-smoothstep(0.,.098,t)
	light(origin,Vector2(39,28),flash)
	streak(origin,-.46,58.*flash,8.,Color(WHITE,flash))
	streak(origin,1.09,21.*flash,4.,Color(WHITE,flash))
	# Five narrow triangular, translucent flakes. Share one canvas command.
	strip.clear()
	colors.clear()
	triangles.clear()
	for i in 16:
		var k := t/(.095+.032*(i%7))
		if k>=1.:
			continue
		var angle := -.47+.84*sin(2.4*i)
		var ray := Vector2.from_angle(angle)
		var at := origin+ray*(13.+float((i*13)%35))*k*(2.-k)+Vector2(0,k*k*9.)
		var fade := 1.-k*k
		streak(at,angle,fade*(9.+i),3.,Color(WHITE if i%3==0 else WARM,fade))
		if i%3 != 1:
			continue
		var n := strip.size()
		strip.append_array(PackedVector2Array([at-3.*ray,at-2.*ray+.8*ray.orthogonal(),at+5.*ray]))
		colors.append_array(PackedColorArray([Color(WARM,0),Color(WARM,(1.-k*k)*.86),Color(WHITE,1.-k)]))
		triangles.append_array(PackedInt32Array([n,n+1,n+2]))
	draw_set_transform(Vector2.ZERO)
	if not triangles.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),triangles,strip,colors,PackedVector2Array())

func _draw() -> void:
	if layers.ribbon:
		ribbon()
	if clock < RELEASE:
		if layers.charge:
			charge()
		return
	var t := clock-RELEASE
	if layers.halo and t < .39:
		for i in 8:
			var u := .08+i*.094
			var w := smoothstep(.142*pow(u,1./1.56),.16,t)*(1.-smoothstep(.155,.245+.16*u,t))
			light(Arc.edge(u)+Arc.motion(Vector2(u,.72),t),Vector2(42,36),.38*w)
	if layers.sparks:
		spray(t)
		if hit and clock>=CONTACT:
			impact(clock-CONTACT)
