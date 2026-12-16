extends SceneTree
# Isolated material/readability lab. No combat receipts, no map or game runtime.
const SIZE=Vector2(1280,720)
const BASE_NAMES=["meadow","forest","trail","pavers"]
const HUMAN_BASE="godot/assets/p3/baked_candidates/aschar48/frames/"
const MOBS="godot/assets/monster_art/r1_calibration/atlas-000.webp"
const VFX="godot/assets/p3/vfx/factory_r2/"
var stage:Node2D
var ground:ColorRect
var cached:ShaderMaterial
var cache_ms:float=0.0
var mat:ShaderMaterial
var assets:Dictionary={}
var sources:Dictionary={}
var folder:String
var old_folder:String
var repo:String
var target:String
var observed:Array=[]
func _initialize():
 call_deferred("run")
func image_file(path:String)->Image:
 var im=Image.load_from_file(path)
 assert(im!=null and not im.is_empty(),path)
 return im
func texture_file(path:String)->ImageTexture:
 return ImageTexture.create_from_image(image_file(path))
func crop(path:String,region:Rect2i)->ImageTexture:
 var im=image_file(path)
 assert(region.end.x<=im.get_width() and region.end.y<=im.get_height(),path)
 return ImageTexture.create_from_image(im.get_region(region))
func actor(t:Texture2D,world:Vector2,scale_factor:float,foot:Vector2,z:float,origin:Vector2):
 var s:=Sprite2D.new()
 s.texture=t;s.centered=false;s.scale=Vector2.ONE*scale_factor*z
 s.position=SIZE*.5+(world-origin)*z-foot*s.scale
 stage.add_child(s)
func png_name(mode:String,z:float)->String:
 return mode+"_"+str(int(round(z*100.0)))+".png"
func frame(mode:String,z:float,origin:Vector2):
 for c in stage.get_children():
  stage.remove_child(c);c.queue_free()
 ground.material=mat if mode=="R1" else cached
 var m:ShaderMaterial=ground.material
 m.set_shader_parameter("zoom",z);m.set_shader_parameter("camera_origin",origin)
 if mode=="R1":m.set_shader_parameter("before",true)
 # Static existing frame samples, at identical locations in both comparisons.
 # Scale is a review parameter only; no game authority is modified.
 for j in range(5):
  var pos:Vector2=[Vector2(-148,-59),Vector2(-55,-24),Vector2(18,-82),Vector2(92,-16),Vector2(153,-67)][j]
  actor(sources["human_idle" if j%2==0 else "human_cast"],pos,.24,Vector2(192,360),z,origin)
 for j in range(5):
  var pos:Vector2=[Vector2(-135,34),Vector2(-61,59),Vector2(22,27),Vector2(111,65),Vector2(161,41)][j]
  var mob:int=j%3
  actor(sources["monster"+str(mob)],pos,float([.34,.48,.52][mob]),Vector2(64,120),z,origin)
 # Two existing source VFX frames, intentionally static; no fake damage or casts.
 actor(sources["vfx_gold"],Vector2(-45,2),180.0/512.0,Vector2(256,256),z,origin)
 actor(sources["vfx_blue"],Vector2(120,-1),220.0/512.0,Vector2(256,256),z,origin)
 await process_frame;await RenderingServer.frame_post_draw
 await process_frame;await RenderingServer.frame_post_draw
 var result=root.get_texture().get_image()
 assert(result!=null and result.get_size()==Vector2i(1280,720))
 assert(result.save_png(target.path_join(png_name(mode,z)))==OK)
 var ms:Array[float]=[]
 for i in range(30):
  var tick:=Time.get_ticks_usec()
  await process_frame;await RenderingServer.frame_post_draw
  ms.append(float(Time.get_ticks_usec()-tick)/1000.0)
 ms.sort()
 observed.append({"mode":mode,"zoom":z,"camera_origin":[origin.x,origin.y],"p95_ms":ms[28],"median_ms":ms[15],"sample_frames":30})
func run():
 var args:=OS.get_cmdline_user_args()
 assert(args.size()>=4);folder=args[0];old_folder=args[1];repo=args[2];target=args[3]
 var receipt:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("registry.json")))
 assert(receipt.art_only and not receipt.map_composition and not receipt.physical_activation and receipt.materials.size()==4)
 mat=ShaderMaterial.new();mat.shader=load("res://terrain.gdshader")
 for id in BASE_NAMES:
  var ot:=texture_file(old_folder.path_join(id+".webp"))
  var nt:=texture_file(folder.path_join(id+"_variants.webp"))
  assert(ot.get_size()==Vector2(512,512) and nt.get_size()==Vector2(528,528))
  mat.set_shader_parameter(id+"_old",ot);mat.set_shader_parameter(id+"_new",nt)
 if "--validate-only" in args:
  print("PXT08_R2_TEXTURES_PASS 16");quit();return
 sources["human_idle"]=texture_file(repo.path_join(HUMAN_BASE+"idle_front/AS48_idle_front_00.png"))
 sources["human_cast"]=texture_file(repo.path_join(HUMAN_BASE+"cast_front/AS48_cast_front_01.png"))
 var mobs_path=repo.path_join(MOBS)
 var rects:Array=[Rect2i(662,398,128,128),Rect2i(134,1586,128,128),Rect2i(2,1190,128,128)]
 for j in range(3):sources["monster"+str(j)]=crop(mobs_path,rects[j])
 sources["vfx_gold"]=crop(repo.path_join(VFX+"3a2c6aa53320_sword_10_24f.png"),Rect2i(1024,1536,512,512))
 sources["vfx_blue"]=crop(repo.path_join(VFX+"67fbb31ef33e_sword_11_24f.png"),Rect2i(0,1536,512,512))
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 Engine.max_fps=0
 root.size=Vector2i(1280,720)
 DirAccess.make_dir_recursive_absolute(target)
 # Cache isolated material test field once at 2x world resolution. No production map.
 var bake:=SubViewport.new()
 bake.size=Vector2i(5120,2560);bake.render_target_update_mode=SubViewport.UPDATE_ONCE
 root.add_child(bake)
 var patch:=ColorRect.new();patch.size=Vector2(bake.size);patch.material=mat.duplicate()
 var bm:ShaderMaterial=patch.material
 bm.set_shader_parameter("viewport_size",Vector2(bake.size))
 bm.set_shader_parameter("zoom",2.0);bm.set_shader_parameter("camera_origin",Vector2(512,224));bm.set_shader_parameter("before",false)
 bake.add_child(patch)
 var start:=Time.get_ticks_usec()
 await process_frame;await RenderingServer.frame_post_draw
 await process_frame;await RenderingServer.frame_post_draw
 var baked_image:=bake.get_texture().get_image()
 assert(baked_image.get_size()==bake.size)
 cache_ms=float(Time.get_ticks_usec()-start)/1000.0
 cached=ShaderMaterial.new();cached.shader=load("res://cached.gdshader")
 cached.set_shader_parameter("baked",ImageTexture.create_from_image(baked_image))
 root.remove_child(bake);bake.queue_free()
 ground=ColorRect.new();ground.size=SIZE;ground.material=mat;root.add_child(ground)
 stage=Node2D.new();root.add_child(stage)
 for z in [1.0,1.8,2.4]:
  for mode in ["R1","R21"]:await frame(mode,z,Vector2.ZERO)
 # Pan sample across a larger world-coordinate span, checking same pattern phase.
 await frame("R21_pan",1.0,Vector2(1024,448))
 var f:=FileAccess.open(target.path_join("receipt.json"),FileAccess.WRITE)
 f.store_string(JSON.stringify({"scope":"isolated visual fixture, not gameplay","actors":"Existing AS48 front frames and 3 monster R1 atlas species (visual references only)","vfx":"Existing factory samples; no event or animation QA","static_actors":10,"vfx_samples":2,"cache_once_ms":cache_ms,"cache_pixels":[5120,2560],"frames":observed,"map_composition":false,"physical_activation":false,"approval":"PENDING_VISUAL"}))
 print("PXT08_R21_CAPTURE_PASS ",observed.size())
 quit()
