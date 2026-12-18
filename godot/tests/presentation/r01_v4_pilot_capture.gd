extends SceneTree
# Isolated native R01 review, external assets; no production references.
class PilotWorld extends SectIsometricWorldV1:
    var manifest: Dictionary={}
    var textures: Dictionary={}
    var pilot_ready:=false
    func _pve_uses_natural_ground() -> bool:
        return pilot_ready
    func _prepare_pve_open_field_ground_art() -> void:
        super._prepare_pve_open_field_ground_art()
        if pve_world_atlas_entries.size()!=43:
            push_error("Missing original atlas")
            return
        var land: Texture2D=textures["ground"]
        pve_open_field_ground_texture=land
        pve_world_atlas_pages["v4_ground"]=land
        pve_world_atlas_entries["V4_GROUND"]={"page":"v4_ground","rect":[0,0,3072,3072]}
        for raw in manifest["props"]:
            var row: Dictionary=raw
            var id:=str(row["id"])
            var tex: Texture2D=textures[id]
            var size:=tex.get_size()
            pve_world_atlas_pages["v4_"+id]=tex
            pve_world_atlas_entries[id]={"page":"v4_"+id,"rect":[0,0,int(size.x),int(size.y)],"anchor":row["anchor"],"visible_height":float(row["visible_height"])}
            pve_world_atlas_textures[id]=tex
        pve_realm_art_profile={"realm":1,"ground":"V4_GROUND","fringe":"V4_GROUND","ground_layers":["G02","G03","G05","G04","G07","G06"],"natural_ground":manifest["ground"]}
        pilot_ready=true
    func _pve_meadow_scenery() -> Array[Dictionary]:
        var result: Array[Dictionary]=[]
        var occupied: Dictionary={}
        if not pilot_ready:
            return result
        for raw in manifest["layout"]:
            var row: Array=raw
            var id:=str(row[0])
            var at:=Vector2i(int(row[1]),int(row[2]))
            if not Rect2i(Vector2i(2,2),GRID-Vector2i(4,4)).has_point(at) or occupied.has(at) or not pve_world_atlas_textures.has(id):
                push_error("Invalid V4 placement "+str(row))
                return []
            if id!="A01" and (_pve_visual_camp_distance(Vector2(at))<13.0 or _pve_visual_trail_distance(Vector2(at))<4.2):
                push_error("Invalid V4 clearance "+str(row))
                return []
            occupied[at]=true
            result.append({"id":id,"cell":at,"height":float(row[3]),"scale":1.0})
        return result

func _init() -> void:
    call_deferred("_run")

func _texture(path: String, digest: String, size: Vector2i) -> Texture2D:
    if not FileAccess.file_exists(path) or FileAccess.get_sha256(path)!=digest:
        push_error("Asset hash mismatch: "+path)
        return null
    var img:=Image.load_from_file(path)
    if img==null or img.is_empty() or img.get_size()!=size:
        push_error("Invalid asset: "+path)
        return null
    return ImageTexture.create_from_image(img)

func _run() -> void:
    var args:=OS.get_cmdline_user_args()
    if DisplayServer.get_name()=="headless" or args.size()!=2:
        push_error("GUI required: -- <absolute-pilot-dir> <absolute-output-dir>")
        quit(1)
        return
    var input:=str(args[0])
    var out:=str(args[1])
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(input.path_join("pilot_manifest.json")))
    if not raw is Dictionary or raw.get("status","")!="OFFLINE_ASSET_PILOT_ONLY":
        push_error("Invalid external manifest")
        quit(1)
        return
    var manifest: Dictionary=raw
    var ground: Dictionary=manifest["ground"]
    var textures: Dictionary={"ground":_texture(input.path_join("R01_V4_ground.webp"),str(ground["sha256"]),Vector2i(3072,3072))}
    if textures["ground"]==null:
        quit(1)
        return
    for entry in manifest["props"]:
        var row: Dictionary=entry
        var id:=str(row["id"])
        if not id in ["BT01","BT02","BT03","RK01","RK02","RK03"] or textures.has(id):
            quit(1)
            return
        var size: Array=row["size"]
        textures[id]=_texture(input.path_join("props/"+id+".png"),str(row["sha256"]),Vector2i(int(size[0]),int(size[1])))
        if textures[id]==null:
            quit(1)
            return
    if textures.size()!=7:
        quit(1)
        return
    DirAccess.make_dir_recursive_absolute(out)
    var receipts: Dictionary={}
    for mode in ["before","pilot"]:
        var vp:=SubViewport.new()
        vp.size=Vector2i(1280,720)
        vp.world_2d=World2D.new()
        vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
        root.add_child(vp)
        var world: SectIsometricWorldV1
        if mode=="pilot":
            var pilot:=PilotWorld.new()
            pilot.manifest=manifest
            pilot.textures=textures
            world=pilot
        else:
            world=SectIsometricWorldV1.new()
        world.configure_pve_landscape(1)
        vp.add_child(world)
        world.set_process(false)
        for view in [["full",Vector2(95.5,95.5),0.115],["detail",Vector2(43,48),0.55]]:
            if view[0]=="full":
                world.camera.position=SectIsometricWorldV1.project(view[1])
                world.camera.zoom=Vector2.ONE*float(view[2])
            else:
                world.set_pve_camera(view[1],float(view[2]))
            world.camera.force_update_scroll()
            world.call("_update_chunks")
            world.queue_redraw()
            for frame in range(3):
                await process_frame
                await RenderingServer.frame_post_draw
            var img:=vp.get_texture().get_image()
            if img==null or img.get_size()!=Vector2i(1280,720) or img.save_png(out.path_join("R01_"+mode+"_"+str(view[0])+".png"))!=OK:
                quit(1)
                return
        var receipt:=world.pve_world_atlas_receipt()
        var drawn: Array=receipt["drawn_ids"]
        if mode=="pilot" and (not drawn.has("V4_GROUND") or not drawn.has("BT02") or not drawn.has("RK01")):
            push_error("Actual V4 texture consumption missing")
            quit(1)
            return
        receipts[mode]=receipt
        vp.queue_free()
        await process_frame
    var file:=FileAccess.open(out.path_join("R01_V4_native_receipt.json"),FileAccess.WRITE)
    if file==null:
        quit(1)
        return
    file.store_string(JSON.stringify({"status":"NATIVE_CAPTURE_ONLY_VISUAL_PENDING","ground_sha256":ground["sha256"],"receipts":receipts},"  "))
    file.close()
    print("R01_V4_NATIVE_CAPTURE_COMPLETE_VISUAL_PENDING")
    quit(0)
