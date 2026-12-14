extends "review.gd"
## Only loaded into the temporary Studio export. Never routes events into a simulation.
const Router = preload("router.gd")
const Monster = preload("res://assets/actors/v5_sa_monster_1113031_1/animations.tres")
const Pilot = preload("pilot.png")
var trace: Array = []
var contact_track: Dictionary
var config := {}
var factory := false
var composing := false
var components := preload("component_player.gd").new()

var target := Sprite2D.new()
var impact_layer := Node2D.new()

func _ready() -> void:
	super()
	add_child(components)
	var records: Array = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir()+"/trace.json"))
	var pilot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir()+"/pilot.json"))
	for phase in pilot.phases:
		if phase.id=="contact":
			contact_track = phase
	var router := Router.new()
	for record in records:
		var run: Dictionary = record.run
		router.begin_encounter(run.encounter_id)
		for row in run.event_trace:
			if not row.accepted:
				continue
			var input := {"encounter_id":run.encounter_id,"event_id":row.event_id,"skill_id":row.skill_id,
				"type":row.event_type,"actor_id":row.caster_id,"target_ids":row.target_ids}
			var routed := router.route_authoritative_event(input,record.manifest)
			if not routed.ok:
				push_error(str(routed))
				continue
			for emission in routed.emissions:
				emission["at"] = row.capture_frame_seconds-run.video_start_seconds
				emission["video"] = row.capture_frame_seconds
				emission["simulation"] = row.simulation_event_time_seconds
				trace.append(emission)
	target.texture = Monster.get_frame_texture("walk",0)
	target.hide()
	add_child(target)
	add_child(impact_layer)
	impact_layer.draw.connect(draw_contacts)
	if bridge:
		var sockets := []
		for i in actor.tips.size():
			var tip: Vector2 = actor.tips[i]
			var g: Array = actor.weapon.asset_grip_px
			var grip: Vector2 = actor.socket(i)*Vector2(g[0],g[1])
			sockets.append([[tip.x,tip.y],[grip.x,grip.y]])
		bridge.sockets = JSON.stringify(sockets)
		bridge.trace = JSON.stringify(trace)
		bridge.command = ""

func _process(delta: float) -> void:
	if bridge and bridge.command:
		var cmd: Dictionary = JSON.parse_string(bridge.command)
		bridge.command = ""
		if cmd.has("settings"):
			config = cmd.settings
			factory = config.factory
			composing = config.has("library")
			DURATION = 2. if composing else .84
			seconds = minf(seconds,DURATION)
			var contact_time := -1.
			if composing and not config.scene in ["miss","outside"]:
				for e in trace:
					if e.visual_phase=="contact" and "ngu_kiem.active_02" in e.skill_id:
						contact_time = e.at
						break
			components.configure(config.get("library",[]),contact_time)
			bridge.anchor = contact_time
			if not is_equal_approx(Arc.taper,config.taper):
				Arc.taper = config.taper
				arc = Arc.mesh()
				for m in meshes:
					m.mesh = arc
			for mat in passes:
				for field in ["flow_speed","body_opacity","edge_width"]:
					mat.set_shader_parameter(field,config[field])
			for key in LAYERS:
				layers[key] = config.layers[key]
			zoom = 1. if factory else config.zoom
			contact = config.hit and not factory
			bright = config.bright
			speed = config.speed
			geometry = config.wire and not factory
			bridge.count = 0 if factory or composing else config.count
			count = int(bridge.count) if int(bridge.count) in [0,1,6,30] else 1
			layout()
		if cmd.has("time"):
			seconds = clampf(cmd.time,0,DURATION)
			sample()
		if cmd.has("play"):
			playing = cmd.play
	super(delta)
	if bridge:
		bridge.running = playing

func sample() -> void:
	for p in sparks:
		p.width_factor = config.get("width",1.)
		p.life = config.get("life",.182)
		p.lod = config.get("lod",false)
	super()
	actor.visible = not composing
	components.visible = composing
	if composing:
		components.display(seconds,config.zoom)
		bridge.live = components.active
		bridge.poolSize = components.pool.size()
		bridge.tracks = components.tracks.size()
	elif bridge:
		bridge.live = 0
		bridge.poolSize = 0
		bridge.tracks = 0
	target.visible = factory
	impact_layer.visible = factory
	if factory:
		target.z_index = 2 if contact_track.layer=="BEHIND" else 0
		impact_layer.z_index = 1
		actor.position = Vector2(462,365)
		actor.scale = Vector2.ONE
		target.scale = Vector2.ONE*.34
		target.position = target_foot(0,seconds)-Vector2(0,32)
		target.texture = Monster.get_frame_texture("walk",int(seconds*8)%Monster.get_frame_count("walk") if config.scene=="moving" else 0)
		impact_layer.queue_redraw()

func target_foot(index:int,t:float) -> Vector2:
	var distance := float({"near":2,"mid":4,"far":7,"outside":9}.get(config.scene,4))
	var foot := actor.position+Vector2(25,0)*sqrt(2.)*distance+Vector2(56,22)*index
	if config.scene=="moving":
		# Factory review _moving_monster_foot, a display offset only.
		foot += Vector2(sin(t*1.15)*34.,sin(t*.75)*10.)
	return foot

func draw_contacts() -> void:
	var seen := {}
	var hits := 0
	for e in trace:
		if e.visual_phase!="contact" or not "ngu_kiem.active_02" in e.skill_id:
			continue
		if not seen.has(e.target_id):
			seen[e.target_id] = seen.size()
		var i: int = seen[e.target_id]
		if i and config.scene!="multi":
			continue
		var pos := target_foot(i,seconds)
		if i:
			impact_layer.draw_texture_rect(target.texture,Rect2(pos-Vector2(49,65),Vector2(98,66)),false)
		var age: float = seconds-e.at
		if age<0 or config.scene in ["miss","outside"]:
			continue
		hits+=1
		var cel := int(age*float(contact_track.fps))
		if cel<contact_track.frames.size():
			var frame := int(contact_track.frames[cel])
			var at := target_foot(i,e.at)
			var size := Vector2.ONE*float(contact_track.width)
			var cell := Vector2(Pilot.get_width()/4.,Pilot.get_height()/6.)
			var uv := Vector2(frame%4,floori(frame/4.))*cell
			impact_layer.draw_texture_rect_region(Pilot,Rect2(at-size*.5,size),Rect2(uv,cell))
	if bridge:
		bridge.contacts = hits
		bridge.foot = JSON.stringify([target.position.x,target.position.y+32])
	if config.wire:
		var tone := Color("63b9c6")
		impact_layer.draw_line(actor.position,actor.position+Vector2(25*sqrt(2.)*7,0),tone)
		impact_layer.draw_set_transform(target_foot(0,seconds),0.,Vector2(1,13./25.))
		impact_layer.draw_arc(Vector2.ZERO,25*sqrt(2.)*1.4,0,TAU,64,tone)

func _input(event: InputEvent) -> void:
	if composing and event is InputEventKey and event.keycode not in [KEY_SPACE,KEY_R]:
		return
	if (composing or factory) and event is InputEventKey and event.keycode in [KEY_C,KEY_G,KEY_Z]:
		return
	if (composing or factory) and event is InputEventMouseButton and event.position.y>644:
		return
	super(event)

func _overlay() -> void:
	if composing:
		overlay.draw_rect(Rect2(0,0,1280,80),INK)
		overlay.draw_rect(Rect2(0,560,1280,160),INK)
		var title := "COMPOSITE    /    "+str(config.library.size())+" TRACKS"
		if config.library.size()==1 and components.library.has(config.library[0].id):
			title = config.library[0].id+"    /    "+components.library[config.library[0].id].title
		label_line(42,49,title,24,GOLD)
		label_line(890,46,"STUDIO V2    /    COMPONENT LAB",18)
		overlay.draw_rect(Rect2(42,620,1196,4),GREY)
		if bridge.anchor >= 0:
			overlay.draw_rect(Rect2(42+598*bridge.anchor,611,2,22),GOLD)
		overlay.draw_circle(Vector2(42+598*seconds,622),6,GOLD)
		label_line(42,676,"%.3f s     /     %s×     /     %s× camera     /     %d sprites" % [seconds,speed,config.zoom,components.active],18)
		label_line(920,676,"CANDIDATE    ·    VFX HOLD",17,GOLD)
		return
	super()
	if factory:
		overlay.draw_rect(Rect2(0,0,1280,80),INK)
		label_line(42,36,"FACTORY    /    KVHP     ·     "+str(config.scene).to_upper(),23,GOLD)
		label_line(42,62,"MAPBATTLE FIXTURE  /  Recorded events · synthetic layout · contact inspection only",15)
		label_line(900,46,"STUDIO V2     /     PVE HOLD",18,GOLD)
		overlay.draw_rect(Rect2(0,600,1280,120),INK)
		overlay.draw_rect(Rect2(42,620,1196,4),GREY)
		for e in trace:
			if "ngu_kiem.active_02" in e.skill_id:
				overlay.draw_rect(Rect2(42+1196*e.at/DURATION,612,2,20),GOLD)
		overlay.draw_circle(Vector2(42+1196*seconds/DURATION,622),6,GOLD)
		label_line(42,674,"KVHP   /   Contact track · 1280 × 720 · 1×     /     Recorded timing · synthetic layout",17,GOLD)
