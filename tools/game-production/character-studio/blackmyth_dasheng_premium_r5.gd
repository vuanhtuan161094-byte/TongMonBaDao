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
        feet[id]=screen_foot
        verbs[id]=action
        actor_draws[id]=int(actor_draws.get(id,0))+1
        rects[id]=box
        order.append(id)
        return true

    func observe_native_boss(id:String,action:String,foot:Vector2,adapter:RefCounted)->void:
        feet[id]=foot
        verbs[id]=action
        actor_draws[id]=int(actor_draws.get(id,0))+1
        rects[id]=adapter.last_box
        order.append(id)
        states[id]={"offset":adapter.last_offset}
        var key: String="boss_"+str(adapter.last_key)
        if action in ["hit","die"]: key="boss_"+action
        seen[key]=int(seen.get(key,0))+1
        peak_cache_count=adapter.peak_cache_count
        peak_cache_rgba_bytes=adapter.peak_cache_rgba_bytes
        cache_hits=adapter.cache_hits
        cache_misses=adapter.cache_misses

    # Presentation-only callouts. Exact foot points; never move the actors.
    var feet:Dictionary={}
    var verbs:Dictionary={}
    var label_rects:Dictionary={}
    var leader_lengths:Dictionary={}
    var label_pass_frames:=0
    var label_overlap_frames:=0
    var label_clip_frames:=0
    var peak_leader_px:=0.0
    func draw_readability(canvas:CanvasItem,actors:Dictionary)->void:
        label_rects.clear()
        leader_lengths.clear()
        if not feet.has("BOSS"):
            return
        var font:=ThemeDB.fallback_font
        var view:=Rect2(12,68,1256,640)
        var reserved:Array[Rect2]=[]
        var anchors:Dictionary={}
        var styles:Dictionary={}
        var boss_foot:Vector2=feet["BOSS"]
        # The label uses the body reference, not the cropped plume extent.
        var boss_anchor:=boss_foot+Vector2(42,-boss_h+28)
        var boss_box:=Rect2(Vector2(clampf(boss_foot.x+126,view.position.x,view.end.x-144),clampf(boss_anchor.y-14,view.position.y,view.end.y-34)),Vector2(144,34))
        label_rects["BOSS"]=boss_box
        anchors["BOSS"]=boss_anchor
        reserved.append(boss_box.grow(5))
        var ids:Array=feet.keys()
        ids.erase("BOSS")
        ids.sort_custom(func(a:Variant,b:Variant)->bool:
            var pa:Vector2=feet[a]
            var pb:Vector2=feet[b]
            if not is_equal_approx(pa.y,pb.y): return pa.y>pb.y
            return str(a)<str(b))
        for raw_id in ids:
            var id:=str(raw_id)
            var foot:Vector2=feet[id]
            var best:=Rect2()
            var best_cost:=INF
            # Place compact labels around the feet; reserve labels and
            # avoid covering actor reference rectangles where possible.
            for radius in [26.0,46.0,66.0,88.0,112.0,140.0,172.0]:
                for angle in [90.0,55.0,125.0,20.0,160.0,0.0,180.0,-35.0,-145.0]:
                    var target:Vector2=foot+Vector2.from_angle(deg_to_rad(float(angle)))*float(radius)
                    var box:=Rect2(target-Vector2(29,10),Vector2(58,20))
                    if not view.encloses(box): continue
                    var collision:=false
                    for used in reserved:
                        if used.intersects(box.grow(3)):
                            collision=true
                            break
                    if collision: continue
                    var cover:=0.0
                    for body_id in rects:
                        var body:Rect2=rects[body_id]
                        cover+=box.intersection(body).get_area()/box.get_area()
                    var cost:float=radius+cover*125.0+maxf(0.0,foot.y-target.y)*0.6
                    if cost<best_cost:
                        best_cost=cost
                        best=box
            if best.size.x<=0.0:
                # Deterministic reserved off-combat rail if no local slot.
                for j in range(24):
                    var candidate:=Rect2(18,76+j*24,58,20)
                    var blocked:=false
                    for used in reserved:
                        if used.intersects(candidate.grow(3)): blocked=true
                    if not blocked:
                        best=candidate
                        break
            if best.size.x<=0.0: continue
            label_rects[id]=best
            anchors[id]=foot
            reserved.append(best.grow(4))
        canvas.draw_set_transform_matrix(canvas.get_canvas_transform().affine_inverse())
        # Draw thin leaders first; labels on top, not duplicated damage text.
        for id in label_rects:
            var box:Rect2=label_rects[id]
            var anchor:Vector2=anchors[id]
            var edge:=Vector2(clampf(anchor.x,box.position.x,box.end.x),clampf(anchor.y,box.position.y,box.end.y))
            var boss:bool=id=="BOSS"
            var accent:=Color("e9c078") if boss else Color("b8ddd1")
            canvas.draw_line(anchor,edge,Color(0.035,0.055,0.055,0.86),3.0,true)
            canvas.draw_line(anchor,edge,Color(accent,0.65),1.25,true)
            if not boss:
                canvas.draw_circle(anchor,4.5,Color("152426"))
                canvas.draw_circle(anchor,2.4,accent)
            leader_lengths[id]=anchor.distance_to(edge)
            peak_leader_px=maxf(peak_leader_px,float(leader_lengths[id]))
        for id in label_rects:
            var box:Rect2=label_rects[id]
            var a:Dictionary=actors.get(id,{})
            var hp:=clampf(float(a.get("hp",0.0))/maxf(1.0,float(a.get("max_hp",1.0))),0.0,1.0)
            var boss:bool=id=="BOSS"
            var action:=str(verbs.get(id,"idle"))
            var accent:=Color("e9c078") if boss else Color("a9d9c1")
            if not boss and action=="hit": accent=Color("f0a378")
            elif not boss and action=="cast": accent=Color("8bdbe7")
            elif not boss and action=="attack": accent=Color("e3c68a")
            canvas.draw_rect(box.grow(1),Color("101a1a"))
            canvas.draw_rect(box,Color(0.07,0.13,0.13,0.94))
            canvas.draw_rect(box,Color(accent,0.75),false,1.0)
            if boss:
                canvas.draw_string(font,box.position+Vector2(9,15),"ĐẠI THÁNH",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("f2dfb4"))
                var track:=Rect2(box.position+Vector2(9,21),Vector2(box.size.x-18,5))
                canvas.draw_rect(track,Color("493735"))
                canvas.draw_rect(Rect2(track.position,Vector2(track.size.x*hp,track.size.y)),Color("e27756"))
            else:
                canvas.draw_string(font,box.position+Vector2(6,15),str(int(str(id).substr(1))+1),HORIZONTAL_ALIGNMENT_LEFT,-1,14,accent)
                var track:=Rect2(box.position+Vector2(22,8),Vector2(29,5))
                canvas.draw_rect(track,Color("344745"))
                canvas.draw_rect(Rect2(track.position,Vector2(track.size.x*hp,track.size.y)),Color("86ce9b") if hp>0.3 else Color("e3a05e"))
        canvas.draw_set_transform(Vector2.ZERO)
        var overlaps:=false
        var clipped:=false
        var keys:Array=label_rects.keys()
        for i in range(keys.size()):
            var a:Rect2=label_rects[keys[i]]
            if not view.encloses(a): clipped=true
            for j in range(i+1,keys.size()):
                if a.intersects(label_rects[keys[j]]): overlaps=true
        if overlaps: label_overlap_frames+=1
        if clipped: label_clip_frames+=1
        if not overlaps and not clipped and keys.size()==7: label_pass_frames+=1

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
    if not world.enable_private_dasheng_visual(source):
        fail("private boss adapter input unavailable")
        return
    root.add_child(world)
    await process_frame
    world.set_process(false)
    world.set_physics_process(false)
    world.set_meta(&"dasheng_r4_review",true)
    world.set_meta(&"dasheng_r54_readability",true)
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
    rows["BOSS"]={"display_name":"Dai Thanh","boss_visual_key":"dasheng"}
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
    title.text="DAI THANH | SIMPLE BOSS | %d / %d px | 6 vs 1"%[int(boss_h),int(disciple_h)]
    var label:=Label.new()
    layer.add_child(label)
    label.position=Vector2(24,44)
    label.add_theme_font_size_override("font_size",15)
    label.add_theme_constant_override("outline_size",5)
    label.text="Native PvE adapter | private review"
    var dir:=out.path_join("frames")
    DirAccess.make_dir_recursive_absolute(dir)
    var elapsed:=0.0
    var samples:=[]
    for frame in 480:
        player.rects.clear()
        player.order.clear()
        player.feet.clear()
        player.verbs.clear()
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
            m["labels"]=player.label_rects.size()
            m["label_rects"]=str(player.label_rects)
            m["leader_lengths"]=player.leader_lengths.duplicate()
            if player.rects.has("BOSS"):
                var boss_rect:Rect2=player.rects["BOSS"]
                m["boss_top_px"]=boss_rect.position.y
                m["boss_bottom_px"]=boss_rect.end.y
            samples.append(m)
    var bins:={}
    for e in sim.events: bins[e.type]=int(bins.get(e.type,0))+1
    var report:={"status":"R4_GODOT_READABILITY_CAPTURED_PENDING_VISUAL","boss_target_px":boss_h,"disciple_target_px":disciple_h,"boss_reference_crown_px_estimate":player.boss_reference_height,"disciple_reference_rects":str(player.disciple_ref),"frames":480,"output_fps":60,"sprite_fps":30,"source_fps":30,"coverage":player.seen,"fallback":player.fallback,"missing":player.missing,"combat_events":bins,"native_motion":false,"boss_gameplay_implementation":false,"fixed_camera":true,"map_source_sha":r.get("navigation_source_sha",""),"overlap_method":"conservative bounding rectangle proxy; disciple reference idle rect, not pixel-perfect occlusion","samples":samples}
    report["status"]="DASHENG_PRIVATE_BOSS_CAPTURED_PENDING_VISUAL"
    report["native_pve_visual_adapter"]=true
    report["boss_clip_count"]=world.dasheng_visual.clips.size()
    report["boss_sprite_count"]=0
    for clip in world.dasheng_visual.clips.values(): report["boss_sprite_count"]+=clip.frames.size()
    report["boss_cast_binding"]="actual area_slam telegraph; hair spell pose only, no clone gameplay"
    report["source_release_clearance"]=false
    report["label_pass_frames"]=player.label_pass_frames
    report["label_overlap_frames"]=player.label_overlap_frames
    report["label_clip_frames"]=player.label_clip_frames
    report["peak_leader_px"]=player.peak_leader_px
    report["presentation_only"]=true
    report["actor_position_offsets"]=false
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
    if player.missing>0 or not (player.seen.has("boss_attack") or player.seen.has("boss_attack_q3")) or not bins.has("hit") or player.actor_draws.size()!=7 or player.peak_cache_count>12:
        fail("missing visual or combat coverage")
        return
    for sample in samples:
        if int(sample["actors_drawn"])!=7 or int(sample["labels"])!=7:
            fail("incomplete seven actor sample")
            return
    if player.peak_cache_count>12:
        fail("missing visual or combat coverage")
        return
    quit()
