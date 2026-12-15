extends Node2D
# F01 Human native art proof. One existing static release cel, no new animation.
const Actor=preload("res://actor/performer.gd")
const CASES=["F01_L02_COAT","F01_L03_SEAL","F01_L04_GATHER","F01_L05_RIBBON","F01_L06_CUT","F01_L07_EDGE","F01_L08_CONTACT","F01_L09_DECAY"]
const TOTAL:=240
var tick:int=0
var case_id:String="F01_COMPOSITE_HIT"
var mode:String="slow"
var rate:float=.25
var tracks:Array[Dictionary]=[]
var items:Array[Dictionary]=[]
var events:Array[Dictionary]=[]
var effects:Dictionary={}
var active_frames:int=0
var peak:int=0
var cycle:int=-1
var actor:Node2D
var composite:bool=false
func track(t:int,id:String,pos:Vector2,size:Vector2,angle:float=0.0)->void:
	tracks.append({"t":t,"id":id,"position":pos,"size":size,"angle":angle})
func setup()->void:
	if composite:
		actor=Actor.new()
		add_child(actor)
		actor.position=Vector2(350,490)
		actor.scale=Vector2(4.8,4.8)
		actor.z_index=1
		actor.call("sample",0.23)
		var weapon:Dictionary=actor.get("weapon")
		var socket:Transform2D=actor.call("socket",2)
		var g:Array=weapon.asset_grip_px
		var p:Array=weapon.asset_tip_px
		var grip:Vector2=actor.to_global(socket*Vector2(g[0],g[1]))
		var tip:Vector2=actor.to_global(socket*Vector2(p[0],p[1]))
		var angle:float=(tip-grip).angle()
		var length:float=grip.distance_to(tip)
		var mid:Vector2=grip.lerp(tip,0.53)
		var cut:Vector2=grip.lerp(tip,0.83)
		var contact:Vector2=tip+(tip-grip).normalized()*32.0
		track(0,"F01_L03_SEAL",actor.position+Vector2(12,-2),Vector2(42,25))
		track(1,"F01_L04_GATHER",grip,Vector2(47,47))
		track(0,"F01_L02_COAT",mid,Vector2(length/4.65,length/4.8),angle)
		track(2,"F01_L05_RIBBON",mid,Vector2(length/4.65,length/4.7),angle)
		# One physical slash, locked base release frame 12; no falling sword.
		track(12,"F01_L06_CUT",cut,Vector2(66,69),angle)
		track(12,"F01_L07_EDGE",cut,Vector2(66,69),angle)
		if case_id=="F01_COMPOSITE_HIT":
			# Isolated illustrative contact accent. IMP01 remains untouched.
			track(16,"F01_L08_CONTACT",contact,Vector2(37,37),angle)
		track(22,"F01_L09_DECAY",cut,Vector2(66,69),angle)
	else:
		var size:=Vector2(79,79)
		match case_id:
			"F01_L02_COAT","F01_L05_RIBBON":size=Vector2(96,100)
			"F01_L03_SEAL":size=Vector2(95,73)
			"F01_L04_GATHER","F01_L08_CONTACT":size=Vector2(111,111)
			"F01_L06_CUT","F01_L07_EDGE","F01_L09_DECAY":size=Vector2(85,85)
		track(4,case_id,Vector2(640,365),size)
func _ready()->void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--case="):
			case_id=arg.trim_prefix("--case=")
		elif arg.begins_with("--mode="):
			mode=arg.trim_prefix("--mode=")
	composite=case_id.begins_with("F01_COMPOSITE_")
	rate=1.0 if mode=="fast" else .25
	if (not composite and case_id not in CASES) or not ClassDB.class_exists(&"EffekseerEmitter2D"):
		push_error("F01_NATIVE_MISSING")
		get_tree().quit(2)
		return
	for id in CASES:
		var res:Resource=ResourceLoader.load("res://energy/"+id+".efkefc")
		if res==null or res.get_class()!="EffekseerEffect":
			push_error("F01_EFFECT_MISSING "+id)
			get_tree().quit(3)
			return
		effects[id]=res
	setup()
	print("F01_READY ",case_id," ",mode," tracks=",tracks.size()," engine=",Engine.get_version_info().string)
func start_track(tr:Dictionary)->void:
	var e:Node2D=ClassDB.instantiate(&"EffekseerEmitter2D") as Node2D
	e.set("autoplay",false)
	e.set("effect",effects[tr["id"]])
	e.position=tr["position"]
	e.scale=tr["size"]
	e.rotation=float(tr["angle"])
	e.set("speed",rate)
	e.z_index=0 if tr["id"]=="F01_L03_SEAL" else (2 if tr["id"]=="F01_L04_GATHER" else 3)
	add_child(e)
	e.call("play")
	items.append({"emitter":e,"born":tick})
	events.append({"cycle":cycle,"display_frame":tick,"author_frame":tr["t"],"id":tr["id"]})
func clear_items()->void:
	for item in items:
		var e:Node2D=item["emitter"]
		if is_instance_valid(e):
			e.call("stop")
			e.queue_free()
	items.clear()
func _process(_delta:float)->void:
	if effects.size()!=CASES.size():return
	var period:int=120 if mode=="fast" else TOTAL
	var next_cycle:int=floori(float(tick)/period)
	var local:int=tick%period
	if next_cycle!=cycle:
		clear_items()
		cycle=next_cycle
	for tr in tracks:
		if roundi(float(tr["t"])/rate)==local:start_track(tr)
	var now:int=0
	for i in range(items.size()-1,-1,-1):
		var item:Dictionary=items[i]
		var e:Node2D=item["emitter"]
		if bool(e.call("is_playing")):now+=1
		elif tick-int(item["born"])>3:
			e.queue_free()
			items.remove_at(i)
	if now>0:active_frames+=1
	peak=maxi(peak,now)
	tick+=1
	if tick>=TOTAL:finish()
func finish()->void:
	var f:=FileAccess.open(OS.get_environment("F01_RECEIPT"),FileAccess.WRITE)
	if f==null:
		push_error("F01_RECEIPT_WRITE")
		get_tree().quit(4)
		return
	f.store_string(JSON.stringify({"case":case_id,"mode":mode,"events":events,"frames":TOTAL,"active_frames":active_frames,"peak_emitters":peak,"native":true,"revision":"PAINTED_R2_NATIVE","character_animation":false,"static_original_held_reference":composite,"K01_replaced":false,"gameplay":false,"contact":"illustrative only"},"  "))
	f.close()
	clear_items()
	print("F01_DONE ",case_id," ",mode," active=",active_frames," events=",events.size())
	get_tree().quit(0 if active_frames>8 and events.size()==tracks.size()*(2 if mode=="fast" else 1) else 5)
func _draw()->void:
	var bright:bool=mode=="light"
	var bg:=Color("d9d2c4") if bright else Color("101820")
	var fg:=Color("514637") if bright else Color("e9e2d2")
	draw_rect(Rect2(0,0,1280,720),bg)
	var title:String=case_id.replace("F01_","").replace("_"," ")
	draw_string(ThemeDB.fallback_font,Vector2(32,42),"F01 PAINTED R2 / NHAN / "+title,HORIZONTAL_ALIGNMENT_LEFT,-1,23,fg)
	var suffix:String=" / original held reference; K01 not replaced" if composite else " / isolated energy layer"
	draw_string(ThemeDB.fallback_font,Vector2(32,686),"Native Effekseer | "+("1x" if mode=="fast" else "0.25x")+suffix,HORIZONTAL_ALIGNMENT_LEFT,-1,16,fg)
