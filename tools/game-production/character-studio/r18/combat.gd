extends SceneTree
const Factory=preload("res://src/presentation/p3/r01_v4_delivery_world.gd")
const Motion=preload("res://src/presentation/p3/r18_motion.gd")
var world:SectIsometricWorldV1
var sim:=MapBattleV2.new(18024)
var rows:={}
var origin:=Vector2(95,72)
var ids:=[]
var solo:=OS.get_environment("TMB_R18_SOLO")=="1"
var crowd:=OS.get_environment("CROWD")=="1"
var bench:=OS.get_environment("BENCH")=="1"
var trial:=OS.get_environment("TRIAL")=="1"
var sequence:=OS.get_environment("SEQUENCE")=="1"
var out:=OS.get_environment("R18_OUT")
var lab:Label
var subtitle:Label
var frames:=0
var prev:=0
var intervals:Array[float]=[]
var bins:={}
var visible_min:=100
var visible_max:=0
func _initialize():
    start.call_deferred()
func fail(reason):
    printerr("FAIL ",reason)
    quit(3)
func actor_pos(x:float,y:float)->Vector2:
    return origin+world.inverse(Vector2(x,y))
func spawn():
    var party:=[]
    var enemies:=[]
    var species:=["thanh_lang","hac_lang","truc_thu","nham_giap_thu"]
    var teams:=5 if crowd else 1
    for g in teams:
        var center:=Vector2((g%3-1)*386.,(g/3-.5)*315.) if crowd else Vector2.ZERO
        if crowd and g>2: center.x+=193.
        for j in (1 if solo else 6):
            var id:="D%02d"%(g*6+j)
            var local:=center+Vector2(-74-(j/3)*66,(j%3-1)*85+(j/3)*26)
            var pos:=actor_pos(local.x,local.y)
            ids.append(id)
            rows[id]={"aschar_school":"kiem","aschar_sex":"female","display_name":"Kiếm Tu"}
            party.append({"id":id,"party_id":"p%d"%g,"position":pos,"stats":{"max_hp":550. if crowd else (65. if j==1 else 390.),"attack":27.,"defense":8.},"basic_range":2.05,"basic_interval":1.05+.1*(j%3),"skill_loadout":["ngu_kiem_thuat"] if j>=4 or solo else (["thanh_phong_tram"] if j==2 else [])})
        for j in (1 if solo else 8):
            var id:="M%02d"%(g*8+j)
            var local:=center+Vector2(67+(j/4)*74,(j%4-1.5)*70+(j/4)*19)
            var pos:=actor_pos(local.x,local.y)
            var sp:String=species[(j+g)%4]
            if not world.pve_monster_animation_atlas.has_species(sp): return {"ok":false,"asset":sp}
            enemies.append({"id":id,"position":pos,"tier":"normal","species_id":sp,"spawn_slot_id":id,"slot_generation":1,"aggro_range":14.,"stats":{"max_hp":420. if crowd else 94.+10*j,"attack":20.,"defense":5.}})
    var nav:=world.pve_open_field_navigation_grid()
    return sim.setup_open_world("R18",party,enemies,{"navigation":nav,"bounds":Rect2(0,0,nav.width,nav.height)})
func label(layer:CanvasLayer,y:float,px:int)->Label:
    var l:=Label.new()
    layer.add_child(l)
    l.position=Vector2(25,y)
    l.add_theme_font_size_override("font_size",px)
    l.add_theme_constant_override("outline_size",5)
    l.add_theme_color_override("font_outline_color",Color("11211d"))
    l.add_theme_color_override("font_color",Color("fff5d9"))
    return l
func start():
    world=Factory.make_live_world()
    world.configure_pve_landscape()
    root.add_child(world)
    await process_frame
    world.set_process(false)
    world.set_physics_process(false)
    var layer:=CanvasLayer.new()
    root.add_child(layer)
    lab=label(layer,15,24)
    subtitle=label(layer,48,16)
    origin=world.inverse(world.project(origin)-Vector2(240,80))
    if sequence:
        await exercise()
        return
    var result:Dictionary=spawn()
    if not result.ok:
        fail(result)
        return
    world.enable_r18_visuals(OS.get_environment("TMB_R18_PACK"),ids)
    if crowd: world.r18_player.fast=OS.get_environment("TMB_R18_FAST")
    world.set_pve_snapshot(sim,rows,[])
    world.set_pve_camera(origin,1.)
    var z:=.91 if crowd else 1.67
    if OS.get_environment("TMB_R18_ZOOM") in ["100","180","240"]:
        z=float(OS.get_environment("TMB_R18_ZOOM"))/100.
    world.camera.zoom=Vector2.ONE*z
    world.camera.position=world.project(origin)-Vector2(0,49)
    world.camera.force_update_scroll()
    world._update_chunks()
    await world.r18_cache_fixed_ground()
    lab.text="Kiếm Tu   /   PvE     ·     %s"%("30 × 40" if crowd else ("1 × 1" if solo else "6 × 8"))
    await RenderingServer.frame_post_draw
    var elapsed:=0.
    # Preserve legacy 30 Hz replay unless a private capture explicitly selects 60 Hz.
    var hz:=60.0 if OS.get_environment("TMB_R18_FPS")=="60" else 30.0
    var stop:=4. if trial else (16. if bench else (10. if crowd else 18.))
    prev=Time.get_ticks_usec()
    while (elapsed<stop if bench else frames<roundi(stop*hz)):
        var dt:=1./hz if not bench else 0.000001*(Time.get_ticks_usec()-prev)
        if bench:
            if elapsed>=2.: intervals.append(dt*1000.)
            prev=Time.get_ticks_usec()
        elapsed+=dt
        while sim.now+.25<=elapsed+.00001:
            var r:=sim.step(true)
            if not r.ok:
                fail(r)
                return
            world.set_pve_snapshot(sim,rows,[])
        world._process(dt)
        var allies:=0
        var mobs:=0
        var visible:=0
        for actor in sim.actors.values():
            if actor.hp<=0: continue
            if actor.side=="disciple": allies+=1
            else: mobs+=1
            if Rect2(Vector2.ZERO,Vector2(1280,720)).has_point(world.get_canvas_transform()*world.project(actor.position)): visible+=1
        visible_min=mini(visible_min,visible)
        visible_max=maxi(visible_max,visible)
        subtitle.text="%.1f s     ·     %d đệ tử     ·     %d quái"%[sim.now,allies,mobs]
        await RenderingServer.frame_post_draw
        if not bench: save()
        frames+=1
    for e in sim.events:
        bins[e.type]=bins.get(e.type,0)+1
    print("EVENTS ",bins," DOWN ",sim.downed_disciples," TIME ",sim.now)
    if bench and intervals.size()>0:
        intervals.sort()
        print("FPS ",1000.*intervals.size()/intervals.reduce(func(a,b):return a+b)," P50 ",intervals[intervals.size()/2]," P95 ",intervals[int(intervals.size()*.95)]," MAX ",intervals.back()," N ",intervals.size()," ALIVE IN VIEW ",visible_min,"-",visible_max)
        if not out.is_empty():
            var metrics:=FileAccess.open(out.path_join("benchmark.json"),FileAccess.WRITE)
            if metrics==null:
                fail("Cannot write benchmark")
                return
            var report:={"zoom":z,"actors":sim.actors.size(),"visible_min":visible_min,"visible_max":visible_max,
                "samples":intervals.size(),"warmup_seconds":2,"misses":world.r18_player.misses,
                "mean_fps":1000.*intervals.size()/intervals.reduce(func(a,b):return a+b),
                "p95_ms":intervals[int(intervals.size()*.95)],"renderer":RenderingServer.get_video_adapter_name()}
            metrics.store_string(JSON.stringify(report))
            metrics.close()
    finish()
func save():
    if root.get_texture().get_image().save_jpg(out.path_join("%05d.jpg"%frames),.98)!=OK: fail("write")
func finish():
    var p=world.r18_player
    print("R18 ",frames," transitions ",p.changes," turns ",p.turns," seen ",p.seen.size()," misses ",p.misses," decoded ",p.decoded," bytes ",p.used," joined ",p.joined)
    if p.misses or p.states.size()!=ids.size() or (not sequence and not bins.has("hit")): fail("incomplete")
    else: quit()
func exercise():
    var order:=[0,14,13,12,2,3,1,15,4,5,6,7,8,9,10,11]
    var titles:=["Tĩnh tâm","Thủ kiếm","Đi bộ","Chạy","Chém chéo","Hoành kiếm","Phản kiếm","Hồi phong","Trảm địa","Né ngang","Trúng đòn","Gục ngã","Tọa thiền","Ngự kiếm","Cưỡi linh lộc","Kết ấn"]
    world.set_meta(&"r18_sequence",true)
    var z:=1.32
    sim.encounter_id="R18-review"
    for k in 8:
        var id:="A%d"%k
        ids.append(id)
        rows[id]={"aschar_school":"kiem","aschar_sex":"female"}
        var pos:=origin+world.inverse(Vector2(k%4*312-468,(k/4)*313-114)/z)
        sim.actors[id]={"id":id,"side":"disciple","hp":100.,"max_hp":100.,"position":pos}
        var tag:=label(lab.get_parent(),(k/4)*313+360,16)
        tag.position.x=k%4*312+62
        tag.size.x=220
        tag.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
        tag.text=["Nam","Đông Nam","Đông","Đông Bắc","Bắc","Tây Bắc","Tây","Tây Nam"][k]
    world.enable_r18_visuals(OS.get_environment("TMB_R18_PACK"),ids)
    if crowd: world.r18_player.fast=OS.get_environment("TMB_R18_FAST")
    world.set_pve_snapshot(sim,rows,[])
    world.set_pve_camera(origin,1.)
    world.camera.zoom=Vector2.ONE*z
    world.camera.position=world.project(origin)-Vector2(0,60)
    world.camera.force_update_scroll()
    world._update_chunks()
    await world.r18_cache_fixed_ground()
    subtitle.text="R18    /    Kiểm tra chuyển tư thế    ·    8 hướng"
    for k in 8: world.pve_actor_facings[ids[k]]=world.inverse(Vector2(sin(k*PI/4),cos(k*PI/4))*100.).normalized()
    var armed:bool=world.r18_player.is_armed()
    if armed:
        order.assign([0,1,2,3,4,5,6,9,10,15,16,12,13,14,11])
        titles[6]="Đâm kiếm"
        titles[14]="Tư thế cưỡi"
        titles[15]="Chỉ kiếm"
        titles.append("Xuất chiêu")
    for n in order:
        lab.text=titles[n]
        var count:=int(world.r18_player.armed_counts[n] if armed else Motion.FRAMES[n])
        var action:String=Motion.ARMED_MAP.find_key(n) if armed else Motion.ACTION.find_key(n)
        for i in range(0 if n==0 or armed else -5,count):
            world.pve_clock=frames/30.
            for id in ids:
                world.pve_actor_actions[id]={"action":action,"pose":i,"started":0.,"until":INF}
            world.queue_redraw()
            await RenderingServer.frame_post_draw
            for k in 8:
                var s:Dictionary=world.r18_player.states.get(ids[k],{})
                if s.is_empty() or s.dir!=k or s.clip!=n or s.index!=maxi(i,0) or s.link!=(i<0):
                    fail([n,k,i])
                    return
            save()
            frames+=1
        print("POSE ",n," ",frames)
    if world.r18_player.seen.size()!=(120 if armed else 128) or world.r18_player.joined!=(0 if armed else 600):
        fail("coverage")
        return
    finish()
