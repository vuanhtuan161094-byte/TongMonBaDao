extends SceneTree
var v
var seq=0
func _initialize():
 run.call_deferred()
func shoot(count,name=""):
 for k in count:
  v.tick(1.0/15)
  v.render()
  if k==0 and name!="":v.canvas.save_png("/mnt/data/"+name+".png")
  v.canvas.save_jpg("/tmp/frames/%04d.jpg"%seq,0.96)
  seq+=1
func tap(x,y):
 v.click_at(Vector2(x,y))
 v.render()
func run():
 v=load("res://VoHoc.tscn").instantiate()
 root.add_child(v)
 v.set_process(false)
 shoot(22,"Nhan")
 tap(988,655)
 tap(506,38)
 shoot(23,"Tien")
 tap(600,37)
 shoot(22,"Than")
 for p in [Vector2(444,230),Vector2(634,231),Vector2(729,231),Vector2(824,231),Vector2(352,332)]:
  tap(p.x,p.y)
  tap(978,658)
  shoot(7)
 tap(349,234)
 shoot(20,"NoiTai")
 tap(1160,40)
 tap(908,645)
 shoot(36,"HUD")
 shoot(68,"HoiChieu")
 tap(1170,40)
 for k in range(1,12):
  tap(60,110+k*50)
  tap(395,38)
  shoot(10)
  tap(490,38)
  shoot(10)
  tap(591,38)
  shoot(14)
 print("frames ",seq)
 quit()
