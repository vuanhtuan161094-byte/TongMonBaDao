extends Node2D
const DIRS=["SE","SW","NE","NW"]
const SIZES=[64,96,128,192]
const STATES=["Idle","Run","Idle","Attack","Idle","Cast","Idle","Hit","Idle","Defeat","Idle","Victory","Idle"]
const STONE=preload("res://pve_stone_clearing.webp")
var meta:Dictionary
var sheets=[]
var ticks:=0.0
func _ready():
	meta=JSON.parse_string(FileAccess.get_file_as_string("res://audit.json"))
	for d in DIRS:
		sheets.append(load("res://"+d+".png"))
	print("CHR01 Web ",Engine.get_version_info().string," ",sheets.size()," directions")
func _process(delta):
	ticks+=delta*10
	queue_redraw()
func _draw():
	draw_texture_rect(STONE,Rect2(0,0,1280,720),true,Color(.55,.56,.64))
	var frame:=int(ticks)%78
	var state="Run"
	var local=frame
	for action in STATES:
		var length=meta.clips[action].size()
		if local<length:
			state=action
			break
		local-=length
	if frame>=66:
		state="Run"
		local=frame%6
	var seq:Array=meta.clips[state]
	var index=int(seq[local%seq.size()])
	var font=ThemeDB.fallback_font
	draw_string(font,Vector2(52,62),"U MINH HỒ CƠ    /    V5      •      "+state+"     "+str(index+1)+" / 36",-1,-1,25)
	for i in 4:
		var d=(i+int(ticks/78)+maxi(0,frame-66)/3)%4
		var size=SIZES[i]
		var scale_px=float(size)/meta.idle_height[DIRS[d]]
		var foot=Vector2(160+i*320,434)
		var dir0=(i+int(ticks/78))%4
		var first=Vector2([1,-1,1,-1][dir0],[1,1,-1,-1][dir0]*.52)
		foot+=first*clampf(fmod(ticks,78.0)-6,0,6)*6
		if frame>=66:
			var v=Vector2([1,-1,1,-1][d],[1,1,-1,-1][d]*.52)
			var t=fmod(ticks,78.0)-66
			foot-=first*3*t
			foot+=v*sin(PI*fmod(t,3.0)/3.0)*10
		var rect=Rect2(foot-Vector2(140,244)*scale_px,Vector2.ONE*280*scale_px)
		draw_texture_rect_region(sheets[d],rect,Rect2(index%6*280,index/6*280,280,280))
		draw_string(font,Vector2(100+i*320,580),DIRS[d]+"   ·   "+str(size)+" px",-1,-1,20)
