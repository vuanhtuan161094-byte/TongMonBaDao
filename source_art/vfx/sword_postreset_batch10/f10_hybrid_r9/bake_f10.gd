extends Node
# Source-art baking ONLY, no TMB gameplay, no actual F10 scene.
const Vfx = preload("res://addons/maneki_vfx/maneki_vfx.gd")
const SIZE := Vector2i(512,512)
var vp: SubViewport
var samples: Array = []
func _ready() -> void:
    _run.call_deferred()
func _frame() -> void:
    await get_tree().process_frame
    RenderingServer.force_draw(false)
    await RenderingServer.frame_post_draw
func _run() -> void:
    var args: PackedStringArray = OS.get_cmdline_user_args()
    if args.size()!=3:
        push_error("SOURCE_BAKE_BAD_ARGS"); get_tree().quit(2); return
    var spec_path: String=args[0]
    var out: String=args[1]
    var fps: int=int(args[2])
    if fps != 24:
        push_error("SOURCE_BAKE_FPS"); get_tree().quit(2); return
    DirAccess.make_dir_recursive_absolute(out)
    var loaded: Dictionary=Vfx.load_effect(spec_path,{"seed":260913})
    if not loaded.ok:
        push_error("SOURCE_BAKE_SPEC_FAILED "+JSON.stringify(loaded.errors)); get_tree().quit(3); return
    var player: Node2D=loaded.player as Node2D
    if player==null:
        push_error("SOURCE_BAKE_NOT_2D"); get_tree().quit(4); return
    vp=SubViewport.new()
    vp.size=SIZE
    vp.disable_3d=true
    vp.transparent_bg=true
    vp.use_hdr_2d=false
    vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    add_child(vp)
    var calibrate:=ColorRect.new()
    calibrate.color=Color(.8,.4,.2,.5)
    calibrate.size=Vector2(64,64)
    vp.add_child(calibrate)
    await _frame()
    await _frame()
    var pix: Color=vp.get_texture().get_image().get_pixel(32,32)
    # Determine alpha convention from actual render; do not assume straight/premultiplied.
    var premul: bool=abs(pix.r-.4)<.075 and abs(pix.a-.5)<.075
    var straight: bool=abs(pix.r-.8)<.075 and abs(pix.a-.5)<.075
    if not premul and not straight:
        push_error("SOURCE_BAKE_ALPHA_UNCERTAIN "+str(pix)); get_tree().quit(5); return
    vp.remove_child(calibrate)
    calibrate.queue_free()
    vp.add_child(player)
    player.position=Vector2(SIZE)/2.0
    player.drive_camera=false
    player.autofree=false
    player.cull=false
    var duration: float=float(player.duration())
    var frames: int=ceili(duration*fps)+1
    var visible_count: int=0
    for i in range(frames):
        var t: float=minf(float(i)/fps,duration)
        player.seek(t)
        await _frame()
        await _frame()
        var im: Image=vp.get_texture().get_image()
        im.convert(Image.FORMAT_RGBA8)
        var bounds: Rect2i=im.get_used_rect()
        if bounds.has_area(): visible_count+=1
        var path: String=out+"/cel_%03d.png"%i
        if im.save_png(path)!=OK:
            push_error("SOURCE_BAKE_PNG_FAILED"); get_tree().quit(6); return
        samples.append({"frame":i,"t":t,"bbox":[bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y]})
    var result: Dictionary={"type":"MANEKI_NATIVE_SOURCE_BAKE_NOT_GAME","spec":spec_path,"frames":frames,"fps":fps,"duration":duration,"visible":visible_count,"canvas":[512,512],"origin":[256,256],"alpha":"premultiplied" if premul else "straight","calibration":[pix.r,pix.g,pix.b,pix.a],"renderer":RenderingServer.get_current_rendering_method(),"warnings":loaded.warnings,"samples":samples}
    var file:=FileAccess.open(out+"/receipt.json",FileAccess.WRITE)
    if file==null:
        push_error("SOURCE_BAKE_RECEIPT_FAILED"); get_tree().quit(7); return
    file.store_string(JSON.stringify(result,"  "))
    file.close()
    print("F10_SOURCE_BAKE "+JSON.stringify(result))
    get_tree().quit(0 if visible_count>=3 else 8)
