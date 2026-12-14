extends Node2D
# Native energy tracks only. No actor, skill code, gameplay or sword replacement.
const TOTAL := 360
const PERIOD := 180
var tick: int = 0
var skill: String = "F01"
var effects: Dictionary = {}
var tracks: Array[Dictionary] = []
var items: Array[Dictionary] = []
var events: Array[Dictionary] = []
var active_frames: int = 0
var peak: int = 0
var cycle: int = -1

func event(t: int, id: String, origin: Vector2, dest: Vector2, size: float, travel: int = 0, angle: float = 0.0) -> void:
	tracks.append({"t":t,"id":id,"origin":origin,"dest":dest,"size":size,"travel":travel,"angle":angle})

func still(t: int, id: String, pos: Vector2, size: float, angle: float = 0.0) -> void:
	event(t,id,pos,pos,size,0,angle)

func setup() -> void:
	var c := Vector2(640,365)
	match skill:
		"F01":
			still(8,"SF_CHARGE",Vector2(410,345),40)
			still(42,"SF_RING",Vector2(710,445),52)
			event(90,"SF_THRUST",Vector2(710,175),Vector2(710,420),68,20,PI/2.0)
			still(100,"E01_COMPOSITE",Vector2(710,365),67,0.48)
			still(156,"SF_RESIDUE",Vector2(710,425),43)
		"F03":
			var a := Vector2(390,405)
			var b := a+Vector2(288,0)
			still(12,"SF_RING",a,35)
			for i in range(3):
				event(29+i*5,"SF_WAKE",a+Vector2(i*35,-5-i*8),b+Vector2(i*10,-5-i*8),57,20,0)
			still(49,"SF_CHARGE",b,28)
			still(74,"SF_RESIDUE",b,34)
		"F05":
			still(6,"SF_CHARGE",c,39)
			still(29,"SF_RING",c+Vector2(0,98),52)
			still(31,"SF_BARRIER",c,64)
			still(80,"E01_COMPOSITE",c+Vector2(100,0),43,PI/2.0)
			still(95,"SF_RESIDUE",c+Vector2(115,0),32)
		"F08":
			var a := Vector2(415,365)
			var b := Vector2(850,330)
			still(7,"SF_CHARGE",a,35)
			still(27,"SF_RING",a,34)
			event(40,"SF_THRUST",a,b,52,24,(b-a).angle())
			event(44,"SF_WAKE",a,b,42,25,(b-a).angle())
			still(68,"SF_RESIDUE",b,30)
			event(82,"SF_THRUST",b,a,48,24,(a-b).angle())
			event(86,"SF_WAKE",b,a,39,25,(a-b).angle())
		"F10":
			var target := Vector2(640,415)
			still(4,"SF_CHARGE",Vector2(640,265),49)
			still(24,"SF_RING",target,69)
			for i in range(9):
				var a := TAU*float(i)/9.0-PI/2.0
				var origin := Vector2(640+cos(a)*258,315+sin(a)*145)
				still(28+i*2,"SF_CHARGE",origin,17)
				event(72+i*4,"SF_THRUST",origin,target,32,24,(target-origin).angle())
			still(110,"SF_RING",target,54)
			still(132,"SF_RESIDUE",target,59)

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--case="):
			skill=a.trim_prefix("--case=")
	if skill not in ["F01","F03","F05","F08","F10"] or not ClassDB.class_exists(&"EffekseerEmitter2D"):
		push_error("FACTORY_NATIVE_MISSING")
		get_tree().quit(2)
		return
	for id in ["E01_COMPOSITE","SF_CHARGE","SF_RING","SF_BARRIER","SF_WAKE","SF_THRUST","SF_RESIDUE"]:
		var res: Resource = ResourceLoader.load("res://energy/"+id+".efkefc")
		if res == null or res.get_class() != "EffekseerEffect":
			push_error("FACTORY_EFFECT_MISSING "+id)
			get_tree().quit(3)
			return
		effects[id]=res
	setup()
	print("FACTORY_READY ",skill," ",Engine.get_version_info().string," tracks=",tracks.size())

func start_track(track: Dictionary) -> void:
	var e: Node2D = ClassDB.instantiate(&"EffekseerEmitter2D") as Node2D
	e.set("autoplay",false)
	e.set("effect",effects[track["id"]])
	e.position=track["origin"]
	e.scale=Vector2.ONE*float(track["size"])
	e.rotation=float(track["angle"])
	e.set("speed",1.0)
	add_child(e)
	e.call("play")
	items.append({"emitter":e,"track":track,"born":tick})
	events.append({"cycle":cycle,"frame":tick,"id":track["id"],"moving":int(track["travel"])>0})

func clear_items() -> void:
	for item in items:
		var e: Node2D = item["emitter"]
		if is_instance_valid(e):
			e.call("stop")
			e.queue_free()
	items.clear()

func _process(_delta: float) -> void:
	if effects.is_empty():
		return
	var next_cycle: int = floori(float(tick)/PERIOD)
	var local: int = tick % PERIOD
	if next_cycle != cycle:
		clear_items()
		cycle=next_cycle
		queue_redraw()
	for track in tracks:
		if int(track["t"])==local:
			start_track(track)
	var now: int = 0
	for i in range(items.size()-1,-1,-1):
		var item: Dictionary = items[i]
		var e: Node2D = item["emitter"]
		var track: Dictionary = item["track"]
		var age: int = tick-int(item["born"])
		var travel: int = int(track["travel"])
		if travel>0:
			var t: float = clampf(float(age)/float(travel),0.0,1.0)
			var origin: Vector2 = track["origin"]
			var dest: Vector2 = track["dest"]
			e.position=origin.lerp(dest,t*t*(3.0-2.0*t))
		if bool(e.call("is_playing")):
			now+=1
		elif age>3:
			e.queue_free()
			items.remove_at(i)
	if now>0: active_frames+=1
	peak=maxi(peak,now)
	tick+=1
	if tick>=TOTAL:
		finish()

func finish() -> void:
	var file: FileAccess = FileAccess.open(OS.get_environment("FACTORY_RECEIPT"),FileAccess.WRITE)
	if file==null:
		push_error("FACTORY_RECEIPT_WRITE")
		get_tree().quit(4)
		return
	file.store_string(JSON.stringify({"skill":skill,"frames":TOTAL,"events":events,"active_frames":active_frames,"peak_emitters":peak,"native":true,"gameplay":false,"actor_animation":false},"  "))
	file.close()
	clear_items()
	print("FACTORY_DONE ",skill," events=",events.size()," active=",active_frames," peak=",peak)
	get_tree().quit(0 if active_frames>40 and events.size()==tracks.size()*2 else 5)

func _draw() -> void:
	var light: bool = cycle==1
	var bg := Color("ded8cb") if light else Color("101a25")
	var fg := Color("344457") if light else Color("d4e2ed")
	draw_rect(Rect2(0,0,1280,720),bg)
	draw_string(ThemeDB.fallback_font,Vector2(32,42),skill+" / NHAN / ENERGY MODULES",HORIZONTAL_ALIGNMENT_LEFT,-1,24,fg)
	draw_string(ThemeDB.fallback_font,Vector2(32,686),"Effekseer native | "+("LIGHT" if light else "DARK")+" | no actor / no replacement sword",HORIZONTAL_ALIGNMENT_LEFT,-1,17,fg)
