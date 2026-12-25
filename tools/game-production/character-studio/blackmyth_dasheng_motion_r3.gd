extends SceneTree
# Replay source-derived cels through the existing PvE painter. Actor remains
# a review disciple slot; this is NOT a new Boss encounter or gameplay change.
const Factory=preload("res://src/presentation/p3/r01_v4_delivery_world.gd")
class Candidate extends RefCounted:
    var clips:={}
    var anchor:=Vector2.ZERO
    var base_h:=1.0
    var states:={}
    var coverage:={}
    var fallback:={}
    func paint(canvas:CanvasItem,id:String,action:String,foot:Vector2,_facing:Vector2,age:float,scale:float,visual:Dictionary,_clock:float,_battle:String)->bool:
        var key:="idle"
        match action:
            "run": key="walk"
            "attack": key="attack"
            "idle": key="idle"
            _: fallback[action]=int(fallback.get(action,0))+1
        var frames:Array=clips.get(key,[])
        if frames.is_empty(): return false
        var i:=mini(floori(age*10.0),frames.size()-1)
        if key=="idle": i=posmod(i,frames.size())
        if key=="attack":
            var duration:=float(visual.get("until",0.0))-float(visual.get("started",0.0))
            if duration>0.0 and is_finite(duration):
                i=clampi(floori(age/duration*frames.size()),0,frames.size()-1)
        var tex:Texture2D=frames[i]
        var px:=220.0*scale/base_h
        canvas.draw_texture_rect(tex,Rect2(foot-anchor*px,tex.get_size()*px),false)
        states[id]={"offset":base_h*px+5.0}
        coverage[key]=int(coverage.get(key,0))+1
        return true
var world:SectIsometricWorldV1
var sim:=MapBattleV2.new(18024)
var out:=OS.get_environment("DASHENG_REVIEW_OUT")
func _initialize():
    start.call_deferred()
func fail(reason):
    printerr("DASHENG_MOTION_FAIL ",reason)
    quit(3)
func start():
    var meta:Variant=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("motion_manifest.json")))
    if not meta is Dictionary:
        fail("motion manifest")
        return
    var player:=Candidate.new()
    player.anchor=Vector2(float(meta.anchor[0]),float(meta.anchor[1]))
    player.base_h=float(meta.base_pixel_height)
    for key in meta.clips:
        var textures:=[]
        for row in meta.clips[key].frames:
            var im:=Image.load_from_file(out.path_join(str(row.file)))
            if im==null or im.is_empty():
                fail("missing cel")
                return
            textures.append(ImageTexture.create_from_image(im))
        player.clips[key]=textures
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
    var party:=[{"id":"DASHENG_R3_REVIEW","party_id":"review","position":pos,"stats":{"max_hp":390.,"attack":27.,"defense":8.},"basic_range":2.05,"basic_interval":1.05,"skill_loadout":[]}]
    var enemies:=[{"id":"M00","position":enemy_pos,"tier":"normal","species_id":"thanh_lang","spawn_slot_id":"M00","slot_generation":1,"aggro_range":14.,"stats":{"max_hp":300.,"attack":10.,"defense":5.}}]
    if not world.pve_monster_animation_atlas.has_species("thanh_lang"):
        fail("monster atlas")
        return
    var r:=sim.setup_open_world("DASHENG_RETARGET_R3",party,enemies,{"navigation":nav,"bounds":Rect2(0,0,nav.width,nav.height)})
    if not r.ok:
        fail(r)
        return
    world.enable_r18_visuals("",["DASHENG_R3_REVIEW"])
    world.r18_player=player
    var rows:={"DASHENG_R3_REVIEW":{"aschar_school":"kiem","aschar_sex":"male","display_name":"Dai Thanh R3"}}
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
    label.text="DAI THANH R3 | RETARGET PILOT | BOSS SCALE | 10 CEL/S"
    var dir:=out.path_join("game_frames")
    DirAccess.make_dir_recursive_absolute(dir)
    var elapsed:=0.0
    for frame in 480:
        elapsed+=1.0/60.0
        while sim.now+.25<=elapsed+.00001:
            var tick:=sim.step(true)
            if not tick.ok:
                fail(tick)
                return
            world.set_pve_snapshot(sim,rows,["DASHENG_R3_REVIEW"])
        world._process(1.0/60.0)
        await RenderingServer.frame_post_draw
        var im:=root.get_texture().get_image()
        if im.get_size()!=Vector2i(1280,720) or im.save_jpg(dir.path_join("%05d.jpg"%frame),.94)!=OK:
            fail("viewport capture")
            return
    var bins:={}
    for e in sim.events: bins[e.type]=int(bins.get(e.type,0))+1
    var report:={"status":"GODOT_RETARGET_REVIEW_PENDING","frames":480,"output_fps":60,"sprite_fps":10,"source_fps":30,"coverage":player.coverage,"static_fallback":player.fallback,"combat_events":bins,"native_motion":false,"boss_gameplay":false,"single_camera":true,"map_source_sha":r.get("navigation_source_sha","")}
    var f:=FileAccess.open(out.path_join("motion_godot_receipt.json"),FileAccess.WRITE)
    f.store_string(JSON.stringify(report));f.close()
    print("DASHENG_RETARGET ",JSON.stringify(report))
    quit()
