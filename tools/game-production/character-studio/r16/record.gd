extends SceneTree
const Player = preload("res://src/presentation/p3/r16_motion.gd")
const Factory = preload("res://src/presentation/p3/r01_v4_delivery_world.gd")
const ACTOR = "r16_review"
const ORDER = [13,15,14,12,0,1,2,3,4,5,6,7,8,9,10,11]
func _initialize():
    start.call_deferred()
func start():
    var output := OS.get_environment("R16_OUT")
    var private_pack := not OS.get_environment("TMB_R16_ATLAS").is_empty()
    root.content_scale_size = Vector2i(426,512)
    root.size = Vector2i(426,512)
    var world := Factory.make_live_world()
    world.configure_pve_landscape()
    root.add_child(world)
    await process_frame
    var battle := MapBattleV2.new()
    var center := Vector2(95,72)
    battle.actors[ACTOR]={"id":ACTOR,"side":"disciple","position":center,"hp":100.0,"max_hp":100.0,"name":"Kiếm Tu"}
    world.set_pve_snapshot(battle,{ACTOR:{"aschar_school":"kiem","aschar_sex":"female"}},[])
    world.set_process(false)
    world.set_physics_process(false)
    world.pve_actor_facings[ACTOR]=Vector2(-1,0)
    var layer := CanvasLayer.new()
    root.add_child(layer)
    var label := Label.new()
    layer.add_child(label)
    label.position=Vector2(18,20)
    label.add_theme_font_size_override("font_size",18)
    label.add_theme_constant_override("outline_size",5)
    var names := ["Tĩnh tâm","Thủ kiếm","Đi bộ","Chạy","Chém chéo","Hoành kiếm","Phản kiếm","Hồi phong","Trảm địa","Né ngang","Trúng đòn","Gục ngã","Tọa thiền","Ngự kiếm","Cưỡi linh lộc","Kết ấn"]
    var index := 0
    for z in [1.0,1.8,2.4]:
        world.set_pve_camera(center,1.0)
        world.camera.zoom=Vector2.ONE*z
        world.camera.position=world.project(center)+Vector2(0,-35)
        world.camera.force_update_scroll()
        world._update_chunks()
        await process_frame
        for n in ORDER:
            var count := int(Player.FRAMES[n]) if private_pack else 2
            var action := str(Player.ACTION.find_key(n)) if private_pack else "idle"
            label.text="R16   /   PvE   ·   %d%%     %s"%[roundi(z*100),names[n] if private_pack else "Kiểm tra camera"]
            world.pve_actor_actions[ACTOR]={"action":action,"started":0.0,"until":count/30.0}
            for i in range(count):
                world.pve_clock=i/30.0
                var t:=i/30.0
                var speed:=float({2:1.1,3:3.1,13:5.2,14:4.1}.get(n,0.0))
                var ramp_time:=float({13:1.4,14:1.87}.get(n,0.0))
                var length:=count/30.0
                var travel:=-speed*(clampf(t,ramp_time,length-ramp_time)-length*.5)
                var pos:=center+Vector2(travel,-travel)*.5
                world.pve_render_positions[ACTOR]=pos
                world.pve_target_positions[ACTOR]=pos
                world.camera.position=world.project(pos)+Vector2(0,-35)
                world.camera.force_update_scroll()
                world.queue_redraw()
                await RenderingServer.frame_post_draw
                if private_pack and Player.drawn.get(n,-1)!=i:
                    printerr("R16 wrong pose ",n," ",i," ",Player.drawn)
                    quit(3)
                    return
                var img := root.get_texture().get_image()
                if img.save_jpg(output.path_join("%05d.jpg"%index),.97)!=OK:
                    quit(4)
                    return
                index+=1
            if not private_pack: break
        print("R16 CAMERA ",world.camera.zoom," frames ",index)
    print("R16 DONE ",index)
    quit()
