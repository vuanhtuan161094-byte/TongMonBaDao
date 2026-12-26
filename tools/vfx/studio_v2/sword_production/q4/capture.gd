extends Node2D
# Studio V2 native Movie Maker fixture. Drive the production scenes with recorded
# TEC01 inputs, and the R16 playback API with absolute presentation time.
const Actor=preload("r16_motion.gd")
const ORIGIN={"F07":Vector2(431,286),"F08":Vector2(352,258),"F13":Vector2(551,374),"F20":Vector2(236,220),"F21":Vector2(436,300)}
const ACTION={"F07":["slash",.76,1.08],"F08":["attack",-.14,.76],"F13":["spin",0.,1.53],"F20":["slash",.08,1.25],"F21":["cast",-.15,1.22]}
var key:String
var data:Dictionary
var fx:Node2D
var tick:=0
var first:Vector2
var time:float
var wolves:Array[Sprite2D]=[]
var clips:Dictionary={}
var holder:Node2D
var cut:ColorRect
var cast_cell:Vector2
var selected:Array
var final:int

func _ready()->void:
	key=OS.get_cmdline_user_args()[0]
	data=JSON.parse_string(FileAccess.get_file_as_string("res://"+key+".json"))
	final=data.rows.size()*3+54
	first=pt(data.rows[0][0])
	OS.set_environment("TMB_R16_ATLAS",ProjectSettings.globalize_path("res://sheets"))
	OS.set_environment("TMB_R16_ACTOR","sword")
	for k in ["bg",key]:
		var s:=Sprite2D.new()
		s.texture=load("res://"+k+".png")
		s.centered=false
		s.z_index=-10 if k=="bg" else 8
		add_child(s)
	fx=load("res://sword/"+key+".tscn").instantiate()
	add_child(fx)
	for k in ["idle0","idle1","idle2","idle3","hit0","hit1"]:
		clips[k]=load("res://"+k+".png")
	for enemy in data.rows[0][1]:
		var w:=Sprite2D.new()
		w.centered=false
		add_child(w)
		wolves.append(w)
	cut=ColorRect.new()
	cut.size=Vector2(1280,720)
	cut.color=Color.BLACK
	cut.z_index=20
	add_child(cut)

func pt(p:Array)->Vector2:
	return Vector2(p[0],p[1])

func project(p:Vector2)->Vector2:
	var d:=p-first
	return ORIGIN[key]+Vector2((d.x-d.y)*64.,(d.x+d.y)*33.28)

func _process(_dt:float)->void:
	time=(tick-27)/60.
	var index:=clampi(floori(time*20+.0001),0,data.rows.size()-1)
	selected=data.rows[index]
	var after:Array=data.rows[mini(index+1,data.rows.size()-1)]
	var blend:=clampf(time*20-index,0,1)
	cast_cell=pt(selected[0]).lerp(pt(after[0]),blend)
	fx.position=project(cast_cell)
	fx.sample(time,cast_cell,data.events,selected[2],selected[3])
	for i in wolves.size():
		var w:=wolves[i]
		var pos:=pt(selected[1][i]).lerp(pt(after[1][i]),blend)
		var delay:=99.
		for e in data.events:
			if e.kind!="impact" or e.start>time or time-e.start>.36:continue
			var row:Array=data.rows[clampi(roundi(e.start*20),0,data.rows.size()-1)]
			if pt(row[1][i]).distance_to(pt(e.a))<.16:delay=minf(delay,time-e.start)
		var hit:=delay<.32
		var tex:Texture2D=clips[("hit"+str(int(delay>.14))) if hit else ("idle"+str((tick/11+i)%4))]
		w.texture=tex
		w.offset=Vector2(-tex.get_width()*.5,-tex.get_height())
		w.scale=Vector2.ONE*(.89 if key=="F07" else 1.68)
		w.position=project(pos)
		w.modulate=Color.WHITE*(1.+.58*exp(-delay*15))
		w.modulate.a=1.
		w.rotation=-.14*sin(clampf(delay/.32,0,1)*PI)
	cut.modulate.a=maxf(1.-smoothstep(0,12,tick),smoothstep(final-17,final-1,tick))
	queue_redraw()
	tick+=1

func _draw()->void:
	if selected.is_empty():return
	var ref:Array=ACTION[key]
	var age:float=time-ref[1]
	var action:String=ref[0] if age>=0 and age<ref[2] else "ready"
	var visual:Dictionary={"started":0.,"until":ref[2]} if action!="ready" else {}
	if key=="F08" and time>.61 and time<1.10:
		action="walk"
		visual={}
	Actor.paint(self,"sword",action,fx.position,Vector2.RIGHT,maxf(0.,age) if action!="ready" else absf(time),2.02,visual)
