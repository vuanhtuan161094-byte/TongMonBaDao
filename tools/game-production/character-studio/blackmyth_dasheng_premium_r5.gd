extends SceneTree
# Existing PvE world + exact current disciple atlas + R3 controlled motion.
# Both variants use identical seed, fixture stats, positions and fixed camera.
# The boss is a review enemy fixture, not a new production boss implementation.
const Factory=preload("res://src/presentation/p3/r01_v4_delivery_world.gd")
class ReviewPlayer extends RefCounted:
    var clips:={}
    var clip_boxes:={}
    var source_dir:=""
    var cache:={}
    var lru:Array[String]=[]
    var boss_reference_height:=345.0
    var zoom:=1.0
    var boss_h:=360.0
    var disciple_h:=180.0
    var disciple_ref:={}
    var states:={}
    var seen:={}
    var fallback:={}
    var rects:={}
    var order:=[]
    var missing:=0
    var peak_cache_count:=0
    var peak_cache_rgba_bytes:=0
    var actor_draws:={}
    var cache_misses:=0
    var cache_hits:=0
    func prepare(path:String)->bool:
        var data:Variant=JSON.parse_string(FileAccess.get_file_as_string(path.path_join("motion_manifest.json")))
        if not data is Dictionary: return false
        source_dir=path
        boss_reference_height=float(data.body_reference_px)
        for key in data.clips:
            var frames:Array=data.clips[key].frames
            if frames.is_empty(): return false
            clips[key]=frames
        if not PveASCharFrameRendererV1.pvo03_pair_ready(): return false
        for sex in ["male","female"]:
            var file:=PveASCharFrameRendererV1.PVO03_ROOT+("/male_right.webp" if sex=="male" else "/female_right.webp")
            var t:=load(file) as Texture2D
            if t==null: return false
            var im:=t.get_image()
            if im==null or im.is_empty(): return false
            if im.is_compressed() and im.decompress()!=OK: return false
            var used:=im.get_region(Rect2i(0,0,240,160)).get_used_rect()
            if used.size.y<=0: return false
            disciple_ref[sex]=Rect2(used)
        return true
    func cel(row:Dictionary)->Texture2D:
        var key:=str(row.file)
        if cache.has(key):
            cache_hits+=1
            lru.erase(key)
            lru.append(key)
            return cache[key] as Texture2D
        cache_misses+=1
        var im:=Image.load_from_file(source_dir.path_join(key))
        if im==null or im.is_empty(): return null
        var tex:=ImageTexture.create_from_image(im)
        if lru.size()>=12: cache.erase(lru.pop_front())
        cache[key]=tex
        lru.append(key)
        peak_cache_count=maxi(peak_cache_count,cache.size())
        var resident:=0
        for item in cache.values():
            var t:Texture2D=item
            resident+=t.get_width()*t.get_height()*4
        peak_cache_rgba_bytes=maxi(peak_cache_rgba_bytes,resident)
        return tex
    func paint(canvas:CanvasItem,id:String,action:String,foot:Vector2,facing:Vector2,age:float,_crowd:float,cue:Dictionary,_clock:float,_battle:String)->bool:
        var screen_foot:=canvas.get_canvas_transform()*foot
        var box:=Rect2()
        if id=="BOSS":
            var key:="idle"
            match action:
                "idle": key="idle"
                "run","walk": key="walk"
                "attack": key="attack"
                "dash": key="dash" if clips.has("dash") else "walk"
                "cast": key="cast" if clips.has("cast") else "idle"
                _: fallback[action]=int(fallback.get(action,0))+1
            var frames:Array=clips.get(key,[])
            if frames.is_empty():
                missing+=1
                return false
            var i:=mini(floori(maxf(age,0.0)*30.0),frames.size()-1)
            if key=="idle" or key=="walk": i=posmod(floori(maxf(age,0.0)*30.0),frames.size())
            if key in ["attack","cast"]:
                var duration:=float(cue.get("until",0.0))-float(cue.get("started",0.0))
                if duration>0.0 and is_finite(duration): i=clampi(floori(age/duration*frames.size()),0,frames.size()-1)
            var row:Dictionary=frames[i]
            var tex:=cel(row)
            if tex==null:
                missing+=1
                return false
            var anchor:=Vector2(float(row.anchor[0]),float(row.anchor[1]))
            var px:=boss_h/(boss_reference_height*zoom)
            canvas.draw_texture_rect(tex,Rect2(foot-anchor*px,tex.get_size()*px),false)
            box=Rect2(screen_foot-anchor*px*zoom,tex.get_size()*px*zoom)
            states[id]={"offset":anchor.y*px+8.0}
            seen["boss_"+key]=int(seen.get("boss_"+key,0))+1
        else:
            var sex:="female" if int(id.substr(1))%2==1 else "male"
            var ref:Rect2=disciple_ref[sex]
            var scale:=disciple_h/(ref.size.y*zoom)
            var ok:=PveASCharFrameRendererV1.draw_pvo03_actor(canvas,"sword",sex,action,foot,facing,age,scale/PveASCharFrameRendererV1.PVO03_GAIN,cue)
            if not ok:
                missing+=1
                return false
            var offset:=ref.position-PveASCharFrameRendererV1.PVO03_ANCHOR
            if facing.x<0.0: offset.x=-offset.x-ref.size.x
            box=Rect2(screen_foot+offset*scale*zoom,ref.size*scale*zoom)
            states[id]={"offset":(PveASCharFrameRendererV1.PVO03_ANCHOR.y-ref.position.y)*scale+6.0}
            seen["disciple_"+action]=int(seen.get("disciple_"+action,0))+1
        actor_draws[id]=int(actor_draws.get(id,0))+1
        rects[id]=box
        order.append(id)
        return true
    func overlap_sample()->Dictionary:
        var boss_cover:=0.0
        var disciples_cover:=0.0
        var visible:=0
        var view:=Rect2(0,0,1280,720)
        for id in rects:
            var box:Rect2=rects[id]
            if view.encloses(box): visible+=1
            var area:=maxf(1.0,box.get_area())
            var cover:=0.0
            var ix:=order.find(id)
            for j in range(ix+1,order.size()):
                var other:String=order[j]
                if other!=id and rects.has(other):
                    cover+=box.intersection(rects[other]).get_area()/area
            if id=="BOSS": boss_cover=clampf(cover,0.0,1.0)
            else: disciples_cover=maxf(disciples_cover,clampf(cover,0.0,1.0))
        return {"boss_bbox_cover_proxy":boss_cover,"max_disciple_bbox_cover_proxy":disciples_cover,"fully_in_view_reference_bbox":visible}
var world:SectIsometricWorldV1
var sim:=MapBattleV2.new(18024)
var out:=OS.get_environment("DASHENG_R5_OUT")
var source:=OS.get_environment("DASHENG_R5_SOURCE")
var boss_h:=float(OS.get_environment("DASHENG_R5_BOSS"))
var disciple_h:=float(OS.get_environment("DASHENG_R5_DISCIPLE"))
func _initialize():
    start.call_deferred()
func fail(reason):
    printerr("DASHENG_R5_FAIL ",reason)
    quit(3)
func start():
    if boss_h<=0 or disciple_h<=0:
        fail("size")
        return
    var player:=ReviewPlayer.new()
    player.boss_h=boss_h
    player.disciple_h=disciple_h
    player.zoom=1.0
    if not player.prepare(source):
        fail("exact source sprite/atlas unavailable")
        return
    world=Factory.make_live_world()
    world.configure_pve_landscape()
    root.add_child(world)
    await process_frame
    world.set_process(false)
    world.set_physics_process(false)
    world.set_meta(&"dasheng_r4_review",true)
    var origin:=world.inverse(world.project(Vector2(95,72))-Vector2(240,80))
    var nav:=world.pve_open_field_navigation_grid()
    var party:=[]
    var ids:=[]
    var rows:={}
    # Same six positions and same real navigation in both variants.
    # Preserve clearance around boss; do not change actual range or collision.
    for j in 6:
        var id:="D%02d"%j
        var local:=Vector2(-155.0-float(j/3)*75.0,float(j%3-1)*90.0+float(j/3)*25.0)
        var pos:=origin+world.inverse(local)
        ids.append(id)
        rows[id]={"aschar_school":"sword","aschar_sex":"female" if j%2==1 else "male","display_name":"Disciple %d"%(j+1)}
        party.append({"id":id,"party_id":"review","position":pos,"stats":{"max_hp":1000.,"attack":27.,"defense":8.},"basic_range":2.05,"basic_interval":1.05+.1*(j%3),"skill_loadout":["ngu_kiem_thuat"] if j>=4 else (["thanh_phong_tram"] if j==2 else [])})
    var boss_pos:=origin+world.inverse(Vector2(120,45))
    var enemies:=[{"id":"BOSS","position":boss_pos,"tier":"boss","species_id":"thanh_lang","spawn_slot_id":"BOSS","slot_generation":1,"aggro_range":14.,"stats":{"max_hp":5000.,"attack":15.,"defense":5.}}]
    rows["BOSS"]={"display_name":"Dai Thanh R5"}
    ids.append("BOSS")
    var r:=sim.setup_open_world("DASHENG_R5_REVIEW",party,enemies,{"navigation":nav,"bounds":Rect2(0,0,nav.width,nav.height)})
    if not r.ok:
        fail(r)
        return
    world.enable_r18_visuals("",ids)
    world.r18_player=player
    world.set_pve_snapshot(sim,rows,["BOSS"])
    world.set_pve_camera(origin,1.0)
    world.camera.zoom=Vector2.ONE
    world.camera.position=world.project(origin)-Vector2(0,170)
    world.camera.force_update_scroll()
    world._update_chunks()
    await world.r18_cache_fixed_ground()
    var layer:=CanvasLayer.new()
    root.add_child(layer)
    var title:=Label.new()
    layer.add_child(title)
    title.position=Vector2(24,15)
    title.add_theme_font_size_override("font_size",20)
    title.add_theme_constant_override("outline_size",6)
    title.text="DAI THANH R5.2 | %d / %d px | 6 vs 1 | RETARGET REVIEW"%[int(boss_h),int(disciple_h)]
    var label:=Label.new()
    layer.add_child(label)
    label.position=Vector2(24,44)
    label.add_theme_font_size_override("font_size",15)
    label.add_theme_constant_override("outline_size",5)
    label.text="Crown-to-foot 300px (plumes excluded) | staff retarget | 30 source cels/s"
    var dir:=out.path_join("frames")
    DirAccess.make_dir_recursive_absolute(dir)
    var elapsed:=0.0
    var samples:=[]
    for frame in 480:
        player.rects.clear()
        player.order.clear()
        elapsed+=1.0/60.0
        while sim.now+.25<=elapsed+.00001:
            var tick:=sim.step(true)
            if not tick.ok:
                fail(tick)
                return
            world.set_pve_snapshot(sim,rows,["BOSS"])
        world._process(1.0/60.0)
        world.queue_redraw()
        await RenderingServer.frame_post_draw
        var im:=root.get_texture().get_image()
        if im.get_size()!=Vector2i(1280,720) or im.save_jpg(dir.path_join("%05d.jpg"%frame),.94)!=OK:
            fail("capture")
            return
        if frame in [0,120,240,360,479]:
            if im.save_png(out.path_join("phase_%03d.png"%frame))!=OK:
                fail("phase capture")
                return
            var m:=player.overlap_sample()
            m["frame"]=frame
            m["seconds"]=float(frame)/60.0
            m["actors_drawn"]=player.rects.size()
            m["actor_ids"]=player.rects.keys()
            if player.rects.has("BOSS"):
                var boss_rect:Rect2=player.rects["BOSS"]
                m["boss_top_px"]=boss_rect.position.y
                m["boss_bottom_px"]=boss_rect.end.y
            samples.append(m)
    var bins:={}
    for e in sim.events: bins[e.type]=int(bins.get(e.type,0))+1
    var report:={"status":"R4_GODOT_READABILITY_CAPTURED_PENDING_VISUAL","boss_target_px":boss_h,"disciple_target_px":disciple_h,"boss_reference_crown_px_estimate":player.boss_reference_height,"disciple_reference_rects":str(player.disciple_ref),"frames":480,"output_fps":60,"sprite_fps":30,"source_fps":30,"coverage":player.seen,"fallback":player.fallback,"missing":player.missing,"combat_events":bins,"native_motion":false,"boss_gameplay_implementation":false,"fixed_camera":true,"map_source_sha":r.get("navigation_source_sha",""),"overlap_method":"conservative bounding rectangle proxy; disciple reference idle rect, not pixel-perfect occlusion","samples":samples}
    report["status"]="R52_GODOT_CAPTURED_PENDING_VISUAL"
    report["actor_draws"]=player.actor_draws
    report["peak_cache_count"]=player.peak_cache_count
    report["peak_cache_rgba_bytes"]=player.peak_cache_rgba_bytes
    report["cache_hits"]=player.cache_hits
    report["cache_misses"]=player.cache_misses
    report["cache_measurement"]="actual resident texture dimensions times 4; not driver VRAM"
    report["capture_is_not_realtime_benchmark"]=true
    var f:=FileAccess.open(out.path_join("receipt.json"),FileAccess.WRITE)
    f.store_string(JSON.stringify(report));f.close()
    print("DASHENG_R5 ",JSON.stringify(report))
    if player.missing>0 or not player.seen.has("boss_attack") or not bins.has("hit") or player.actor_draws.size()!=7 or player.peak_cache_count>12:
        fail("missing visual or combat coverage")
        return
    for sample in samples:
        if int(sample["actors_drawn"])!=7:
            fail("incomplete seven actor sample")
            return
    if player.peak_cache_count>12:
        fail("missing visual or combat coverage")
        return
    quit()
