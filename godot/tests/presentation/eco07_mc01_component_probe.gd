extends RefCounted
## Scoped data and render probe called only by existing ECO07 MC01 mode.
const CJ = preload("res://src/presentation/uiux/celestial_jade_living_v2.gd")
const PROFILE = preload("res://src/presentation/uiux/profiles/r5_mc01_frame.tres")
const SCENE = preload("res://scenes/uiux/r5_mc01_window_frame.tscn")

func check(runner: SceneTree, ok: bool, message: String) -> bool:
    if not ok:
        push_error("MC01 NATIVE: "+message)
        runner.quit(1)
    return ok

func run(runner: SceneTree, out: String) -> void:
    DisplayServer.window_set_size(Vector2i(1280,720))
    runner.root.size = Vector2i(1280,720)
    var host := Control.new()
    runner.root.add_child(host)
    host.size = Vector2(1280,720)
    var bg := ColorRect.new()
    bg.color = Color("253a39")
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    host.add_child(bg)
    bg.size = host.size
    var window := SCENE.instantiate() as Control
    host.add_child(window)
    var paint := window.get_node("PaintedFrame") as Panel
    await runner.process_frame
    var base_style := paint.get_theme_stylebox("panel") as StyleBoxTexture
    if not check(runner,base_style!=null and base_style.texture!=null and base_style.texture.get_size()==Vector2(963,567),"MC01 native texture"):
        return
    if not check(runner,window.size==Vector2(910,561) and paint.size==Vector2(963,567) and paint.position==Vector2(-25,0),"original geometry"):
        return
    var frames: Array[Dictionary] = []
    var images: Array[Image] = []
    for dims: Vector2 in [Vector2(910,561),Vector2(800,500),Vector2(1040,600)]:
        window.position = Vector2(200,54) if dims==Vector2(910,561) else (Vector2(1280,720)-dims)*0.5
        window.size = dims
        await runner.process_frame
        if not check(runner,paint.size.is_equal_approx(dims+Vector2(53,6)) and paint.position.is_equal_approx(Vector2(-25,0)),"adaptive overflow"):
            return
        var filename := "frame_%dx%d.png" % [int(dims.x),int(dims.y)]
        if not bool(await runner.call("_capture",out.path_join(filename))):
            return
        images.append(Image.load_from_file(out.path_join(filename)))
        var rect := paint.get_global_rect()
        frames.append({"file":filename,"rect":[int(rect.position.x),int(rect.position.y),int(rect.size.x),int(rect.size.y)]})
    var max_corner_mean := 0.0
    for k in range(1,images.size()):
        for corner in range(4):
            var delta := 0.0
            var a: Array = frames[0]["rect"]
            var b: Array = frames[k]["rect"]
            for y in range(2,62,4):
                for x in range(2,62,4):
                    var ax := int(a[0])+(x if corner%2==0 else int(a[2])-1-x)
                    var ay := int(a[1])+(y if corner<2 else int(a[3])-1-y)
                    var bx := int(b[0])+(x if corner%2==0 else int(b[2])-1-x)
                    var by := int(b[1])+(y if corner<2 else int(b[3])-1-y)
                    var c1 := images[0].get_pixel(ax,ay)
                    var c2 := images[k].get_pixel(bx,by)
                    delta += (absf(c1.r-c2.r)+absf(c1.g-c2.g)+absf(c1.b-c2.b))/3.0
            max_corner_mean = maxf(max_corner_mean,delta/225.0)
    if not check(runner,max_corner_mean<=0.03,"rendered corner mean RGB drift "+str(max_corner_mean)):
        return
    window.position = Vector2(200,54)
    window.size = Vector2(910,561)
    var a_profile: Resource = PROFILE.duplicate(true)
    var b_profile: Resource = PROFILE.duplicate(true)
    var original_modules: Dictionary = PROFILE.get("modules")
    a_profile.set("modules",original_modules.duplicate(true))
    b_profile.set("modules",original_modules.duplicate(true))
    var base_a := CJ.native_style("panel_jade",Color.WHITE,a_profile) as StyleBoxTexture
    var base_b := CJ.native_style("panel_jade",Color.WHITE,b_profile) as StyleBoxTexture
    var modules_a: Dictionary = a_profile.get("modules")
    modules_a["controls"]["style_content_margins"]["panel_jade"] = [4,5,6,7]
    a_profile.set("modules",modules_a)
    a_profile.emit_changed()
    CJ.invalidate_profile(a_profile)
    var refreshed := CJ.native_style("panel_jade",Color.WHITE,a_profile) as StyleBoxTexture
    if not check(runner,refreshed!=null and refreshed!=base_a and refreshed.get_content_margin(SIDE_LEFT)==4.0 and CJ.native_style("panel_jade",Color.WHITE,b_profile)==base_b and base_b.get_content_margin(SIDE_LEFT)==0.0 and base_style.get_content_margin(SIDE_LEFT)==0.0,"cache/profile isolation"):
        return
    if not check(runner,bool(paint.call("apply_frame_profile",a_profile,Color(1,1,1,0.65))),"live frame A"):
        return
    if not bool(await runner.call("_capture",out.path_join("live_alpha_A.png"))):
        return
    var live_image := Image.load_from_file(out.path_join("live_alpha_A.png"))
    var alpha_delta := 0.0
    for y in range(180,540,16):
        for x in range(300,1000,16):
            var p1 := images[0].get_pixel(x,y)
            var p2 := live_image.get_pixel(x,y)
            alpha_delta = maxf(alpha_delta,absf(p1.r-p2.r)+absf(p1.g-p2.g)+absf(p1.b-p2.b))
    if not check(runner,alpha_delta>0.05,"live alpha pixels unchanged"):
        return
    if not check(runner,bool(paint.call("apply_frame_profile",b_profile,Color.WHITE)),"live frame B"):
        return
    if not bool(await runner.call("_capture",out.path_join("live_restore_B.png"))):
        return
    var restored_image := Image.load_from_file(out.path_join("live_restore_B.png"))
    if not check(runner,restored_image.get_data()==images[0].get_data(),"A/B raster restore"):
        return
    var profile_path := "user://mc01_profile_probe.tres"
    if not check(runner,ResourceSaver.save(a_profile,profile_path)==OK,"Resource save"):
        return
    var loaded_profile := ResourceLoader.load(profile_path,"Resource",ResourceLoader.CACHE_MODE_IGNORE)
    if not check(runner,loaded_profile!=null and loaded_profile.get("modules")==a_profile.get("modules"),"Resource load"):
        return
    var loaded_style := CJ.native_style("panel_jade",Color.WHITE,loaded_profile) as StyleBoxTexture
    if not check(runner,loaded_style!=null and loaded_style.get_content_margin(SIDE_LEFT)==4.0,"Resource native consumer"):
        return
    var tab_profile: Resource = CJ.review_profile("celestial")
    var face: Font = ThemeDB.fallback_font
    var face_path: String = tab_profile.call("font_path","body")
    if not face_path.is_empty() and ResourceLoader.exists(face_path,"Font"):
        var actual_font := ResourceLoader.load(face_path,"Font") as Font
        if actual_font!=null:
            face=actual_font
    var rows: Array[Dictionary] = []
    var labels := ["Tổng quan","Điều hành","Tình trạng","Lịch sử","Thiết lập","Nghiên cứu","Thành tựu"]
    for count: int in [3,5,7]:
        var rail := HBoxContainer.new()
        rail.name = "ProbeTabs"
        rail.position = Vector2(40,105)
        rail.size = Vector2(830,52)
        rail.add_theme_constant_override("separation",8)
        window.add_child(rail)
        rail.owner = window
        var group := ButtonGroup.new()
        for i in range(count):
            var button := Button.new()
            button.name = "ProbeTab%d" % i
            button.text = labels[i]
            button.toggle_mode = true
            button.button_group = group
            button.button_pressed = i==0
            button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            CJ.native_button(button,false,i==0,face,face,tab_profile)
            rail.add_child(button)
            button.owner = window
        for _i in range(4):
            await runner.process_frame
        var last_edge := rail.get_global_rect().position.x
        var widths: Array[float] = []
        for node in rail.get_children():
            var button := node as Button
            var rect := button.get_global_rect()
            if not check(runner,rect.position.x>=last_edge-0.1 and rail.get_global_rect().grow(1).encloses(rect) and window.get_global_rect().encloses(rect) and button.size.x>=button.get_combined_minimum_size().x,"tab bounds count="+str(count)):
                return
            last_edge = rect.end.x
            widths.append(rect.size.x)
        var last := rail.get_child(count-1) as Button
        await runner.call("_v9_click_roof",last)
        if not check(runner,last.button_pressed and not (rail.get_child(0) as Button).button_pressed,"native pointer selection "+str(count)):
            return
        for node in rail.get_children():
            var button := node as Button
            CJ.native_button(button,false,button.button_pressed,face,face,tab_profile)
        if not bool(await runner.call("_capture",out.path_join("tabs_%d.png" % count))):
            return
        rows.append({"count":count,"widths":widths,"pointer_selection":true})
        if count==7:
            var packed := PackedScene.new()
            if not check(runner,packed.pack(window)==OK,"PackedScene pack"):
                return
            var scene_path := "user://mc01_scene_probe.tscn"
            if not check(runner,ResourceSaver.save(packed,scene_path)==OK,"PackedScene save"):
                return
            var restored := ResourceLoader.load(scene_path,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
            if not check(runner,restored!=null,"PackedScene load"):
                return
            var instance := restored.instantiate() as Control
            var restored_rail := instance.get_node_or_null("ProbeTabs")
            var valid := instance.size==Vector2(910,561) and instance.get_node_or_null("PaintedFrame")!=null and restored_rail!=null and restored_rail.get_child_count()==7
            instance.free()
            if not check(runner,valid,"PackedScene ownership"):
                return
            if not check(runner,DirAccess.copy_absolute(ProjectSettings.globalize_path(scene_path),out.path_join("roundtrip_scene.tscn"))==OK,"scene receipt"):
                return
        window.remove_child(rail)
        rail.queue_free()
        await runner.process_frame
    if not check(runner,DirAccess.copy_absolute(ProjectSettings.globalize_path(profile_path),out.path_join("roundtrip_profile.tres"))==OK,"profile receipt"):
        return
    var receipt := FileAccess.open(out.path_join("mc01-feasibility.json"),FileAccess.WRITE)
    if not check(runner,receipt!=null,"receipt"):
        return
    receipt.store_string(JSON.stringify({"scope":"isolated_native_component_only","gameplay_active":false,"canonical_web_acceptance":false,"owner_acceptance":false,"engine":Engine.get_version_info(),"viewport":[1280,720],"frame_cases":frames,"corner_mean_rgb_max":max_corner_mean,"profile_isolation":true,"live_alpha_max_rgb_delta":alpha_delta,"ab_raster_roundtrip":true,"resource_roundtrip":true,"packed_scene_roundtrip":true,"tab_cases":rows,"font":face.resource_path,"web_bridge":"NOT_EXECUTED","art05_reuse":"NOT_EXECUTED","efficiency":"NOT_MEASURED"},"\t"))
    receipt.close()
    host.queue_free()
    for _i in range(5):
        await runner.process_frame
    await RenderingServer.frame_post_draw
    print("MC01_NATIVE_COMPONENT_FEASIBILITY_COMPLETE isolated native only")
    runner.quit(0)
