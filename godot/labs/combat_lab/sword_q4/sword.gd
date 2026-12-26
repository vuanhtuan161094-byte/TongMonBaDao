extends Node2D
## Visual consumer only. Sample with a TEC01 cue stream in battle cells, an
## absolute clock in seconds and the current caster cell. Position this root
## at the caster's feet, scale externally for zoom. No game writes or timers.
@export var family: String
const MAT := preload("ink.gdshader")
const GRID := {"mantle":Vector2i(6,5),"cinder":Vector2i(5,5),"quill":Vector2i(5,4),
 "river":Vector2i(5,3),"sol":Vector2i(4,4),"luna":Vector2i(4,4),"rift":Vector2i(4,8),
 "seal":Vector2i(6,4),"pulse":Vector2i(4,4),"fold":Vector2i(5,6),
 "burst":Vector2i(5,5),"spray":Vector2i(5,4),"seed":Vector2i(5,4)}
const TILE := Vector2(64,33.28)
const CHEST := Vector2(0,-58)
const PALM := Vector2(28,-64)
const MINT := Color(.40,.97,1.0)
const AMBER := Color(1.0,.63,.19)
var pool: Array[Sprite2D]=[]
@export var textures: Dictionary
var ink := ShaderMaterial.new()
var used := 0
var cell := Vector2.ZERO

func _ready() -> void:
	ink.shader=MAT

func _point(xy:Array) -> Vector2:
	var delta := Vector2(xy[0],xy[1])-cell
	return Vector2(delta.x-delta.y,delta.x+delta.y)*TILE

func _cel(key:String, at:Vector2, phase:float, angle:float=0.0, size:Vector2=Vector2.ONE, opacity:float=1.0, tint:Color=Color.WHITE, depth:int=1) -> void:
	if phase<0.0 or phase>=1.0 or opacity<=0.0: return
	if used==pool.size():
		var s:=Sprite2D.new()
		add_child(s)
		s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		s.material=ink
		pool.append(s)
	var sprite:=pool[used]
	used+=1
	sprite.show()
	sprite.texture=textures[key]
	var grid:Vector2i=GRID[key]
	sprite.hframes=grid.x
	sprite.vframes=grid.y
	sprite.frame=mini(int(phase*grid.x*grid.y),grid.x*grid.y-1)
	sprite.position=at
	sprite.rotation=angle
	sprite.scale=size
	sprite.modulate=Color(tint,clampf(opacity,0,1))
	sprite.z_index=depth

func _span(key:String, a:Vector2, b:Vector2, u:float, width:float, height:float=1., strength:float=1., tint:Color=Color.WHITE, depth:int=1) -> void:
	if a.distance_squared_to(b)<1.: return
	_cel(key,(a+b)*.5,u,(b-a).angle(),Vector2(a.distance_to(b)/width,height),strength,tint,depth)

func _wings(t:float, cues:Array) -> void:
	for e in cues:
		var elapsed:=t-float(e.start)
		if elapsed<0: continue
		var p:=_point(e.a)
		if e.id=="E":
			if e.kind=="line" and elapsed<.32:
				_span("quill",p+PALM,_point(e.b)+CHEST,elapsed/.32,304,.43,.59)
			continue
		match e.kind:
			"area":
				_cel("mantle",Vector2(0,-40),elapsed/1.96,0,Vector2(1.,.92),.96,Color.WHITE,-1)
			"feather":
				_span("quill",p+CHEST,_point(e.b)+CHEST,elapsed/e.life,304,.84,.89)
			"impact":
				_cel("cinder",p,elapsed/.75,0,Vector2.ONE*.43,.73)
				_cel("burst",p+CHEST*.61,elapsed/.4,0,Vector2.ONE*.28,.88)

func _return(t:float, cues:Array) -> void:
	var flights:Array=cues.filter(func(e):return e.kind=="flight")
	for e in cues:
		var u:=t-float(e.start)
		if e.kind=="charge": _cel("seed",PALM,u/.29,0,Vector2.ONE*.59,1.,MINT)
		if e.kind=="impact": _cel("spray",_point(e.a)+CHEST,u/.74,0,Vector2.ONE,.91)
	for i in flights.size():
		var e:Dictionary=flights[i]
		var age:=t-float(e.start)
		var last:bool=i==flights.size()-1
		var end:float=e.life+.14 if last else float(flights[i+1].start)-float(e.start)
		if age<0 or age>=end: continue
		var u:=clampf(age/e.life,0,1)
		var d:=_point(e.b)-_point(e.a)
		var angle:=d.angle()
		# Hold at the measured endpoint during the recall delay. Rotate a single
		# tip to its next segment, never spawn blades for the five strands.
		if not last:
			var nxt:Dictionary=flights[i+1]
			var next_angle:=(_point(nxt.b)-_point(nxt.a)).angle()
			angle=lerp_angle(angle,next_angle,smoothstep(end-.10,end,age))
		var direction:=Vector2.from_angle(angle)
		var tip:=_point(e.a)+d*u+CHEST
		# Contract into the guard during a reversal so the wake cannot
		# sweep through the caster as the point pivots.
		var reach:=lerpf(.32,1.,smoothstep(.0,.38 if i==0 else .16,age))
		if not last: reach*=1.-.68*smoothstep(end-.18,end-.04,age)
		var fade:=1.-smoothstep(end-.14,end,age) if last else 1.
		_cel("river",tip-direction*161*reach,fmod(t*2.,1.),angle,Vector2(reach,1.),fade)
		return

func _wheels(t:float,cues:Array,stock:Array) -> void:
	var elapsed:=t-float(cues[0].start)
	for slot in stock:
		var outer:=int(slot[1])==1
		var dir:float=-1. if outer else 1.
		var a:float=slot[2]+dir*elapsed*2.8
		var point:=Vector2(cos(a)-sin(a),cos(a)+sin(a))*TILE*(3.6 if outer else 1.8)
		var tangent:=Vector2(-sin(a)-cos(a),cos(a)-sin(a))*TILE*dir
		var depth:=int(point.y>0.)*2-1
		var s:float=(.94+point.y*.0011)*(.83 if not outer else 1.21)
		_cel("luna" if outer else "sol",point+Vector2(0,-35),fposmod(t*1.3+slot[0]*.192,1.),tangent.angle(),Vector2.ONE*s,smoothstep(0,.22,elapsed),Color.WHITE,depth)
	for e in cues:
		var u:float=(t-e.start)/e.life
		match e.kind:
			"flight":
				var a:=_point(e.a)+Vector2(0,-35)
				var b:=_point(e.b)+CHEST
				_cel("luna",a.lerp(b,u),u,(b-a).angle(),Vector2.ONE*1.2)
			"line":_span("pulse",_point(e.a)+CHEST,_point(e.b)+CHEST,u,238,.56,1.,AMBER)
			"impact":_cel("burst",_point(e.a)+CHEST,u,0,Vector2.ONE*.58)

func _cross(t:float,cues:Array) -> void:
	for e in cues:
		var dt:=t-float(e.start)
		var a:=_point(e.a)
		match e.kind:
			"charge":_cel("seed",PALM,dt/.77,0,Vector2.ONE*.84,.81,AMBER)
			"line":
				var b:=_point(e.b)
				_span("rift",a,b,dt/1.25,810,.84,.89,Color.WHITE,-1)
				_span("rift",a+CHEST,b+CHEST,dt/.61,810,.32,.78)
			"area":_cel("fold",a,dt/.88,0,Vector2.ONE*.88,.7)
			"impact":_cel("burst",a+CHEST,dt/.76,0,Vector2.ONE*1.1,.46)

func _palace(t:float,cues:Array,nodes:Array) -> void:
	var start:=float(cues[0].start)
	var closing:float=-1.
	var center:=Vector2.ZERO
	for e in cues:
		if e.kind=="line": center=_point(e.b)
		if e.kind=="area": closing=e.start
	var elapsed:=t-start
	var collapse:=smoothstep(closing,closing+.42,t) if closing>=0 else 0.
	var a:=smoothstep(0.,.32,elapsed)*(1.-collapse)
	_cel("seal",center,fposmod(elapsed*.71,1.),0,Vector2.ONE*1.39,a*.93,Color.WHITE,-2)
	for node in nodes:
		# [cell, ring, alive, spent]. Destroyed nodes vanish. Spent nodes
		# retain a weaker seal for the separately allocated terminal event.
		if not node[2]: continue
		var outer:bool=node[1]==0
		var p:=_point(node[0]).lerp(center,collapse)
		var dir:=(center-p).angle()
		var k:float=1.28 if outer else 1.02
		var f:=a*(.55 if node[3] else 1.)
		_cel("seal",p,fposmod(elapsed,1.),0,Vector2.ONE*.18,f,MINT if outer else AMBER,-1)
		_cel("luna" if outer else "sol",p+Vector2(0,-44),fposmod(elapsed*1.7,1.),PI*.5,Vector2.ONE*k,f)
		_span("pulse",p,center,fposmod(elapsed*.6+dir,1.),238,.35,.18*f,Color.WHITE,-1)
	for e in cues:
		var dt:=t-float(e.start)
		match e.kind:
			"line":_span("pulse",_point(e.a)+Vector2(0,-31),center+CHEST,dt/e.life,238,.95,.86)
			"area":_cel("fold",center,dt/.91,0,Vector2.ONE*1.17)
			"impact":_cel("burst",_point(e.a)+CHEST,dt/.55,0,Vector2.ONE*(1.2 if dt>=0. and collapse>0. else .47),.8)

## One activation per instance. Pass chronological TEC01 event dictionaries
## {id, kind, start, life, a, b}, times in seconds and endpoints [x,y] in cells.
## F13 stock entries [blade_id, ring, initial_angle] and F21 nodes
## [[x,y], ring, alive, spent] come from the current simulation snapshot.
## Use an empty cue list to clear all sprites, including persistent fields.
func sample(t:float, caster:Vector2, cues:Array, stock:Array=[], nodes:Array=[]) -> void:
	used=0
	cell=caster
	if not cues.is_empty():
		match family:
			"F07": _wings(t,cues)
			"F08": _return(t,cues)
			"F13": _wheels(t,cues,stock)
			"F20": _cross(t,cues)
			"F21": _palace(t,cues,nodes)
	for i in range(used,pool.size()): pool[i].hide()
