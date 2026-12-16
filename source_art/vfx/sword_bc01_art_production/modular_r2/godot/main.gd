extends Node2D
const ATLAS = preload("res://assets/reuse_atlas.png")
var cells:Array
var clock := 0.0
var step := 0
func _ready() -> void:
 var f := FileAccess.open("res://assets/reuse_manifest.json",FileAccess.READ)
 cells = JSON.parse_string(f.get_as_text())
 print("MODULE_SOURCE: ",cells.size()," atlas=",ATLAS.get_size())
func _process(_dt:float)->void:
 step+=1
 clock=fmod(float(step)/24.0,2.0)
 queue_redraw()
 if "--verify" in OS.get_cmdline_user_args() and step>=48:
  print("SOURCE_ONLY: ",step," steps; ",cells.size()," independent cells; no native pixel capture")
  get_tree().quit()
func _draw()->void:
 draw_rect(Rect2(0,0,1200,900),Color("#253142"))
 var u:=clock/2.0
 for i in range(cells.size()):
  var item:Dictionary=cells[i]
  var name:String=item["id"]
  var rr:Array=item["rect"]
  var src:=Rect2(float(rr[0]),float(rr[1]),float(rr[2]),float(rr[3]))
  var p:=Vector2((i%4)*300+150,int(i/4.0)*300+150)
  var w:=244.0
  var h:=minf(244.0,w*src.size.y/src.size.x)
  w=minf(w,h*src.size.x/src.size.y)
  var a:=sin(PI*u)
  if name in ["ribbon","water","fire","slash"]:
   for j in range(24):
    var v0:=float(j)/24
    var v1:=float(j+1)/24
    var x0:=p.x+(v0-.5)*w
    var x1:=p.x+(v1-.5)*w
    var y0:=p.y+sin(v0*TAU+clock*5)*17
    var y1:=p.y+sin(v1*TAU+clock*5)*17
    var pts:=PackedVector2Array([Vector2(x0,y0-h/2),Vector2(x1,y1-h/2),Vector2(x1,y1+h/2),Vector2(x0,y0+h/2)])
    var uv:=PackedVector2Array([Vector2(src.position.x+src.size.x*v0,src.position.y),Vector2(src.position.x+src.size.x*v1,src.position.y),Vector2(src.position.x+src.size.x*v1,src.end.y),Vector2(src.position.x+src.size.x*v0,src.end.y)])
    for k in range(uv.size()): uv[k]/=ATLAS.get_size()
    draw_polygon(pts,PackedColorArray([Color(1,1,1,a)]),uv,ATLAS)
  elif name=="mote":
   for j in range(18):
    var v:=fmod(u+float(j)/18,1.)
    var angle:=v*TAU+j*.65
    var center:=p+Vector2.from_angle(angle)*((1-v)*105)
    var radius:=7.0+4.0*sin(PI*v)
    draw_texture_rect_region(ATLAS,Rect2(center-Vector2.ONE*radius,Vector2.ONE*radius*2),src,Color(1,1,1,sin(PI*v)))
  else:
   var scale_:=.3+.7*a
   var rot:=0.0
   if name=="outer":rot=clock*.7
   if name=="inner":rot=-clock*1.1
   if name=="core":p.x+=lerpf(-70,70,fmod(u*3,1.));a=sin(PI*fmod(u*3,1.))
   draw_set_transform(p,rot,Vector2.ONE*scale_)
   draw_texture_rect_region(ATLAS,Rect2(-w/2,-h/2,w,h),src,Color(1,1,1,a))
   draw_set_transform(Vector2.ZERO)
