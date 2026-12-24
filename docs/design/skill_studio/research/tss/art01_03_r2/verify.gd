extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var v=load("res://VoHoc.tscn").instantiate()
 root.add_child(v)
 v.set_process(false)
 var total=0
 var levels=0
 var unique={}
 for k in 12:
  v.choose(k)
  for j in 29:
   v.select(j)
   var c=v.cards()[j]
   var key=str(k)+c.id
   assert(not unique.has(key))
   unique[key]=true
   if c.r>1:
    v.change(c.r-1)
    v.equip()
    assert(v.bars[k].is_empty())
   for lvl in range(int(c.r),31,10):
    v.change(lvl)
    assert(v.stage(c)==(lvl-int(c.r))/10)
    v.render()
    assert(v.canvas.get_size()==Vector2i(1280,720))
    levels+=1
   v.equip()
   if c.id.begins_with("F"):
    assert(j in v.bars[k])
    v.open_hud()
    v.cast(j)
    assert(v.pulse==j)
    v.tick(1.0)
    v.cast(j)
    assert(v.last==0)
    v.tick(3.1)
    v.cast(j)
    assert(v.last>4)
    v.open_hud()
    v.equip()
   assert(v.bars[k].is_empty())
   total+=1
  v.change(30)
  for j in 29:
   v.select(j)
   v.equip()
  assert(v.bars[k].size()==6)
  print(v.names[k]," 29")
 print("OK ",total," | ",levels)
 quit()
