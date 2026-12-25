extends SceneTree
# Candidate-only invocation of the existing R01 PvE world and MapBattleV2.
# One still pose only: no movement/attack/skill or false animation acceptance.
const Factory=preload("res://src/presentation/p3/r01_v4_delivery_world.gd")
class StaticCandidate extends RefCounted:
    var tex: ImageTexture
    var anchor:=Vector2.ZERO
    var states:={}
    var seen:=0
    func paint(canvas:CanvasItem,id:String,_action:String,foot:Vector2,_facing:Vector2,_age:float,scale:float,_visual:Dictionary,_clock:float,_battle:String)->bool:
        if tex==null: return false
        var px:=220.0*scale/float(tex.get_height())
        canvas.draw_texture_rect(tex,Rect2(foot-anchor*px,tex.get_size()*px),false)
        states[id]={"offset":anchor.y*px+5.0}
        seen+=1
        return true
var world:SectIsometricWorldV1
var sim:=MapBattleV2.new(18024)
var out:=OS.get_environment("DASHENG_REVIEW_OUT")
func _initialize():
    start.call_deferred()
func fail(reason):
    printerr("DASHENG_REVIEW_FAIL ",reason)
    quit(3)
func start():
    var meta:Variant=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("sprite.json")))
    if not meta is Dictionary:
        fail("sprite manifest")
        return
    var image:=Image.load_from_file(out.path_join("dasheng.png"))
    if image==null or image.is_empty():
        fail("sprite missing")
        return
    var candidate:=StaticCandidate.new()
    candidate.tex=ImageTexture.create_from_image(image)
    candidate.anchor=Vector2(float(meta.anchor[0]),float(meta.anchor[1]))
    world=Factory.make_live_world()
    world.configure_pve_landscape()
    root.add_child(world)
    await process_frame
    world.set_process(false)
    world.set_physics_process(false)
    var origin:=world.inverse(world.project(Vector2(95,72))-Vector2(240,80))
    var pos:=origin+world.inverse(Vector2(-65,0))
    var enemy_pos:=origin+world.inverse(Vector2(65,0))
    var nav:=world.pve_open_field_navigation_grid()
    if not world.pve_monster_animation_atlas.has_species("thanh_lang"):
        fail("real monster atlas missing")
        return
    var party:=[{"id":"DASHENG_R3_REVIEW","party_id":"review","position":pos,"stats":{"max_hp":390.,"attack":27.,"defense":8.},"basic_range":2.05,"basic_interval":1.05,"skill_loadout":[]}]
    var enemies:=[{"id":"M00","position":enemy_pos,"tier":"normal","species_id":"thanh_lang","spawn_slot_id":"M00","slot_generation":1,"aggro_range":14.,"stats":{"max_hp":94.,"attack":20.,"defense":5.}}]
    var r:=sim.setup_open_world("DASHENG_STATIC_R1",party,enemies,{"navigation":nav,"bounds":Rect2(0,0,nav.width,nav.height)})
    if not r.ok:
        fail(r)
        return
    world.enable_r18_visuals("",["DASHENG_R3_REVIEW"])
    world.r18_player=candidate
    var rows:={"DASHENG_R3_REVIEW":{"aschar_school":"kiem","aschar_sex":"male","display_name":"Dai Thanh R3 (Boss scale candidate)"}}
    world.set_pve_snapshot(sim,rows,["DASHENG_R3_REVIEW"])
    world.set_pve_camera(origin,1.0)
    world.camera.zoom=Vector2.ONE*1.3
    world.camera.position=world.project(origin)-Vector2(0,49)
    world.camera.force_update_scroll()
    world._update_chunks()
    await world.r18_cache_fixed_ground()
    var layer:=CanvasLayer.new()
    root.add_child(layer)
    var label:=Label.new()
    layer.add_child(label)
    label.position=Vector2(24,15)
    label.add_theme_font_size_override("font_size",20)
    label.add_theme_constant_override("outline_size",6)
    label.text="DAI THANH R3 | BOSS SCALE REVIEW | STATIC ONLY"
    world.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    if candidate.seen<1:
        fail("existing actor renderer did not consume candidate")
        return
    var shot:=root.get_texture().get_image()
    if shot.get_size()!=Vector2i(1280,720):
        fail("viewport resolution "+str(shot.get_size()))
        return
    if shot.save_png(out.path_join("dasheng_pve_boss_static.png"))!=OK:
        fail("capture")
        return
    var report:={"status":"GODOT_PVE_BOSS_STATIC_CAPTURED_PENDING_VISUAL","actor":"DASHENG_R3_REVIEW","render_calls":candidate.seen,"viewport":[1280,720],"native_motion":false,"combat_stepped":false,"map_source_sha":r.get("navigation_source_sha",""),"world_class":world.get_script().resource_path,"zoom":world.camera.zoom.x}
    var f:=FileAccess.open(out.path_join("godot_receipt.json"),FileAccess.WRITE)
    f.store_string(JSON.stringify(report))
    f.close()
    print("DASHENG_REVIEW ",JSON.stringify(report))
    quit()
