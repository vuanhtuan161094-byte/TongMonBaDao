extends SceneTree
const Player=preload("res://src/presentation/p3/r17_motion.gd")
const Factory=preload("res://src/presentation/p3/r01_v4_delivery_world.gd")
const ORDER=[13,15,1,4,5,6,7,8,9,3,2,0,14,12,10,11]
const DIR=[0,7,3,2,1,7,6,1,2,7,0,1,0,1,6,1]
const NAMES=["Tĩnh tâm","Thủ kiếm","Đi bộ","Chạy","Chém chéo","Hoành kiếm","Phản kiếm","Hồi phong","Trảm địa","Né ngang","Trúng đòn","Gục ngã","Tọa thiền","Ngự kiếm","Cưỡi linh lộc","Kết ấn"]
const COMPASS=["Nam","Đông Nam","Đông","Đông Bắc","Bắc","Tây Bắc","Tây","Tây Nam"]
func _initialize():
    start.call_deferred()
func caption(layer: CanvasLayer,position: Vector2,font_size: int,color: Color) -> Label:
    var label:=Label.new()
    layer.add_child(label)
    label.position=position
    label.add_theme_font_size_override("font_size",font_size)
    label.add_theme_color_override("font_color",color)
    label.add_theme_color_override("font_outline_color",Color(.02,.05,.06,.85))
    label.add_theme_constant_override("outline_size",6)
    return label
func start():
    var output:=OS.get_environment("R17_OUT")
    var grid:=OS.get_environment("GRID")=="1"
    var trial:=OS.get_environment("TRIAL")=="1"
    var viewport:=Vector2i(1920,1080) if grid else Vector2i(1280,720)
    root.content_scale_size=viewport
    root.size=viewport
    var world:=Factory.make_live_world()
    world.configure_pve_landscape()
    world.set_meta(&"r17_review",true)
    root.add_child(world)
    await process_frame
    var battle:=MapBattleV2.new()
    var center:=world.inverse(world.project(Vector2(95,72))-Vector2(285,80))
    var rows:={}
    var actors:=8 if grid else 1
    var layer:=CanvasLayer.new()
    root.add_child(layer)
    var title:=caption(layer,Vector2(32,18),31,Color("fff5d4"))
    var detail:=caption(layer,Vector2(34,61),18,Color("fffbed"))
    for j in actors:
        var id:="r17_%d"%j
        battle.actors[id]={"id":id,"side":"disciple","position":center,"hp":100.0,"max_hp":100.0}
        rows[id]={"aschar_school":"kiem","aschar_sex":"female"}
        if grid:
            var tag:=caption(layer,Vector2(j%4*480+120,floori(j/4.0)*480+541),22,Color("fff6d9"))
            tag.size.x=240
            tag.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
            tag.text=COMPASS[j]
    world.set_pve_snapshot(battle,rows,[])
    world.set_process(false)
    world.set_physics_process(false)
    world.set_pve_camera(center,1.0)
    var index:=0
    for n in ORDER:
        var count:=int(Player.FRAMES[n])
        var action:=str(Player.ACTION.find_key(n))
        var zoom:=2.4 if not grid else (1.8 if n in [13,14,7,8,11] else 2.1)
        if not grid and n in [2,3,0]: zoom={2:1.8,3:1.0,0:2.4}[n]
        world.camera.zoom=Vector2.ONE*zoom
        title.text=NAMES[n]
        detail.text="KIẾM TU   /   R17     ·     %s     ·     %d%%"%[("8 hướng" if grid else COMPASS[DIR[n]]),roundi(zoom*100)]
        for j in actors:
            var id:="r17_%d"%j
            var k:int=j if grid else DIR[n]
            var axis:=Vector2(sin(k*PI/4),cos(k*PI/4))
            world.pve_actor_actions[id]={"action":action,"started":0.0,"until":count/30.0}
            world.pve_actor_facings[id]=world.inverse(axis*100.0).normalized()
        for i in range(count):
            if trial and not i in [0,count/2,count-1]: continue
            var t:=i/30.0
            world.pve_clock=t
            var speed:=float({2:77.,3:173.,13:242.,14:212.}.get(n,0.0))
            var ramp_time:=float({13:1.4,14:1.87}.get(n,0.0))
            var length:=count/30.0
            var travel:=speed*(clampf(t,ramp_time,length-ramp_time)-length*.5)
            var dir:=Vector2(sin(DIR[n]*PI/4),cos(DIR[n]*PI/4))
            var focus:=world.project(center)+(Vector2.ZERO if grid else dir*travel)
            for j in actors:
                var id:="r17_%d"%j
                var delta:=Vector2(j%4*480-720,floori(j/4.0)*480-240+36) if grid else Vector2.ZERO
                var pos:=world.inverse(focus+delta/zoom)
                world.pve_render_positions[id]=pos
                world.pve_target_positions[id]=pos
            world.camera.position=focus+Vector2(0,-(79 if n==14 else 68 if n==13 else 51))
            world.camera.force_update_scroll()
            if i==0 or speed>0: world._update_chunks()
            Player.drawn.clear()
            world.queue_redraw()
            await RenderingServer.frame_post_draw
            for j in actors:
                var id:="r17_%d"%j
                if Player.drawn.get(id,Vector3i(-1,-1,-1))!=Vector3i(n,j if grid else DIR[n],i):
                    printerr("R17 MISSING ",id," ",n," ",i," ",Player.drawn)
                    quit(3)
                    return
            var img:=root.get_texture().get_image()
            if img.save_jpg(output.path_join("%05d.jpg"%index),.99)!=OK:
                quit(4)
                return
            index+=1
        print("CLIP ",n," FRAMES ",index," DIRECTIONS ",actors)
    print("R17 DONE ",index*actors)
    quit()
