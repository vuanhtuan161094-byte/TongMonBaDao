extends SceneTree
var folder:String
var target:String
var assets:Dictionary={}
var root_control:Control
var font:Font
const BG=Color(0.16,0.23,0.20)
func _initialize():
 call_deferred("run")
func put_label(t:String,p:Vector2,sz:int=20):
 var l:=Label.new()
 l.text=t;l.position=p;l.add_theme_font_size_override("font_size",sz)
 root_control.add_child(l)
func panel(rect:Rect2,color:Color):
 var c:=ColorRect.new();c.position=rect.position;c.size=rect.size;c.color=color;root_control.add_child(c);return c
func sprite(id:String,anchor:Vector2,h:float,tint:Color=Color.WHITE):
 var a:Dictionary=assets[id];var tx:Texture2D=a.texture
 var s:=Sprite2D.new();s.texture=tx;s.centered=false
 var scale_factor=h/float(tx.get_height())
 s.scale=Vector2.ONE*scale_factor
 var pivot:Vector2=Vector2(tx.get_width()*.5,tx.get_height()*.94)*scale_factor
 s.position=anchor-pivot;s.modulate=tint;root_control.add_child(s)
func flat_texture(id:String,rect:Rect2):
 var t:=TextureRect.new();t.texture=assets[id].texture;t.position=rect.position;t.size=rect.size
 t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;t.stretch_mode=TextureRect.STRETCH_TILE
 root_control.add_child(t)
func clear(title:String):
 for c in root_control.get_children():
  root_control.remove_child(c);c.queue_free()
 panel(Rect2(0,0,1280,720),BG)
 put_label(title,Vector2(28,15),26)
func props_page(title:String,ids:Array,zoom:float):
 clear(title)
 for i in range(ids.size()):
  var id:String=ids[i];var col:int=i%2;var row:int=i/2
  var x:float=28+col*624;var y:float=62+row*324
  panel(Rect2(x,y,600,306),Color(0.24,0.33,0.27))
  var h:float=minf(260.,float(assets[id].display_height)*zoom)
  sprite(id,Vector2(x+300,y+274),h)
  put_label(id,Vector2(x+12,y+9),18)
func hero_page(id:String):
 clear("Asset close-up | "+id+" | 240%")
 panel(Rect2(340,58,600,640),Color(0.24,0.33,0.27))
 sprite(id,Vector2(640,676),float(assets[id].display_height)*2.4)
func terrain_page():
 clear("AG01 | four independent material swatches / repeated sampling")
 for i in range(4):
  var id:String=["meadow","forest","trail","pavers"][i]
  var rect:=Rect2(28+(i%2)*624,88+(i/2)*310,600,270)
  flat_texture(id,rect);put_label(id,rect.position+Vector2(10,-29),18)
func brook_page(phase:float):
 clear("AG04 | isolated shallow-water shader test")
 flat_texture("trail",Rect2(80,165,1120,390))
 var water:=ColorRect.new();water.position=Vector2(80,165);water.size=Vector2(1120,390)
 var mat:=ShaderMaterial.new();mat.shader=load("res://brook.gdshader");mat.set_shader_parameter("phase",phase);water.material=mat;root_control.add_child(water)
 sprite("riparian_reeds",Vector2(190,190),115);sprite("riparian_reeds",Vector2(1030,570),125)
func lighting_page():
 clear("AG06 | isolated day / mist / sunset tint presets (baked sprites)")
 var tints:Array=[Color(1.04,1.02,.92),Color(.83,.96,1.05),Color(1.09,.86,.67)]
 for i in range(3):
  var x:float=28+i*414
  panel(Rect2(x,80,394,580),Color(0.24,0.33,0.28)*tints[i])
  put_label(["DAY","MIST","SUNSET"][i],Vector2(x+12,89),20)
  sprite("plum_ancient",Vector2(x+197,403),270,tints[i])
  sprite("stone_lantern",Vector2(x+197,610),139,tints[i])
func capture(name:String):
 await process_frame;await RenderingServer.frame_post_draw
 await process_frame;await RenderingServer.frame_post_draw
 var im:=root.get_texture().get_image()
 assert(im!=null and not im.is_empty())
 assert(im.save_png(target.path_join(name+".png"))==OK)
func run():
 var args:=OS.get_cmdline_user_args()
 assert(args.size()>=2)
 folder=args[0];target=args[1]
 var reg:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("registry.json")))
 assert(reg.art_only and not reg.map_composition and not reg.physical_activation and reg.assets.size()==16)
 for a in reg.assets:
  var im:=Image.load_from_file(folder.path_join(a.file))
  assert(im!=null and not im.is_empty())
  assert(im.get_size()==Vector2i(a.size[0],a.size[1]))
  var item:Dictionary=a.duplicate();item.texture=ImageTexture.create_from_image(im)
  assets[a.id]=item
 if "--validate-only" in args:
  print("PXT08_VALIDATED ",assets.size());quit();return
 DirAccess.make_dir_recursive_absolute(target)
 root.size=Vector2i(1280,720)
 root_control=Control.new();root.add_child(root_control)
 terrain_page();await capture("01_AG01_ground")
 props_page("AG02/AG03 | structural assets",["bamboo_full","bamboo_young","bamboo_lean","plum_ancient"],1.0);await capture("02_AG03_canopy_100")
 props_page("AG03 | close asset test",["bamboo_full","bamboo_young","bamboo_lean","plum_ancient"],1.8);await capture("03_AG03_canopy_detail")
 props_page("AG02/AG03/AG04 | understory and shelf",["fern","shrub","meadow_tuft","moss_shelf"],1.8);await capture("04_AG02_AG03_small")
 props_page("AG05/AG04 | structures and ornaments",["red_bridge","crane_stele","stone_lantern","riparian_reeds"],1.5);await capture("05_AG05_props")
 brook_page(0.0);await capture("06_AG04_water_A")
 brook_page(2.8);await capture("07_AG04_water_B")
 lighting_page();await capture("08_AG06_tints")
 hero_page("bamboo_full");await capture("09_bamboo_full_240")
 hero_page("plum_ancient");await capture("10_plum_ancient_240")
 print("PXT08_CAPTURE_PASS 10")
 quit()
