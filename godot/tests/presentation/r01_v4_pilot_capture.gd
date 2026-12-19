extends SceneTree
# Native CI589 capture reuses the same original authoring code as delivery.
const WORLD_KIT := preload("res://src/presentation/p3/r01_v4_delivery_world.gd")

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
    var export_runtime:=args.size()==3 and str(args[2])=="--export-runtime"
    if DisplayServer.get_name()=="headless" or (args.size()!=2 and not export_runtime):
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
    for mode in (["pilot"] if export_runtime else ["before","pilot"]):
        var vp:=SubViewport.new()
        vp.size=Vector2i(1280,720)
        vp.world_2d=World2D.new()
        vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
        root.add_child(vp)
        var world: SectIsometricWorldV1
        var pilot: Variant=WORLD_KIT.GroundMaterialWorld.new() if mode=="pilot" else WORLD_KIT.SwordWorldLandscape.new()
        pilot.manifest=manifest
        pilot.textures=textures
        world=pilot
        world.configure_pve_landscape(1)
        vp.add_child(world)
        world.set_process(false)
        if mode=="pilot":
            var factory: Variant=world
            if not await factory.bake_regions():
                push_error("Ground material factory bake failed")
                quit(1)
                return
            if export_runtime and not _export_runtime_pack(factory,input,out.path_join("runtime_pack")):
                push_error("R01 delivery pre-bake export failed")
                quit(1)
                return
        for view in [["full",Vector2(95.5,95.5),0.115],["detail",Vector2(43,48),0.55],["grove",Vector2(37,43),0.75]]:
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
        receipt["ground_derivative"]="PXT08_R2_variants_native_region_rasters" if mode=="pilot" else "original_periodic_ground_nodes_review_grade_candidate"
        receipt["material_layers"]=["meadow","forest","trail","pavers"] if mode=="pilot" else ["G04","G01","G05","G06","G03","G07"]
        receipt["shadow_method"]="shorter_weighted_projected_alpha_and_root_contact"
        receipt["composition_revision"]="CI588_unchanged_props_ground_factory" if mode=="pilot" else "swordworld_woodland_edges_candidate"
        receipt["depth_method"]="canonical_foot_sort"
        var drawn: Array=receipt["drawn_ids"]
        var expected: Array=["G02","BT02","RK01"] if mode=="pilot" else ["G02","G01","G04","BT02","RK01"]
        if mode=="pilot":
            var factory: Variant=world
            receipt["material_factory"]=factory.material_receipt
            receipt["material_factory"]["drawn_regions"]=factory.region_drawn.size()
            if factory.region_drawn.size()!=factory.region_rasters.size():
                push_error("Missing native region raster consumption")
                quit(1)
                return
        for id in expected:
            if not drawn.has(id):
                push_error("Actual ground source consumption missing: "+str(id))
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

# Author once on the same native GPU path as CI589. Export original 4px gutters
# exactly into nine lossless block pages; distant LOD only is downsampled.
func _export_runtime_pack(factory: Variant,input: String,out: String) -> bool:
    DirAccess.make_dir_recursive_absolute(out.path_join("props"))
    var files: Dictionary={}
    for name in ["pilot_manifest.json","R01_V4_ground.webp","props/BT01.png","props/BT02.png","props/BT03.png","props/RK01.png","props/RK02.png","props/RK03.png"]:
        if DirAccess.copy_absolute(input.path_join(name),out.path_join(name))!=OK:
            return false
        files[name]=FileAccess.get_sha256(out.path_join(name))
    var blocks: Dictionary={}
    var overview:=Image.create_empty(1536,1536,false,Image.FORMAT_RGBA8)
    for by in range(3):
        for bx in range(3):
            var atlas:=Image.create_empty(1568,1568,false,Image.FORMAT_RGBA8)
            for ry in range(4):
                for rx in range(4):
                    var key:=Vector2i(bx*4+rx,by*4+ry)
                    var tex: Texture2D=factory.region_rasters.get(key) as Texture2D
                    if tex==null:
                        return false
                    var img:=tex.get_image()
                    if img==null or img.get_size()!=Vector2i(392,392):
                        return false
                    img.convert(Image.FORMAT_RGBA8)
                    atlas.blit_rect(img,Rect2i(0,0,392,392),Vector2i(rx*392,ry*392))
                    var small:=img.get_region(Rect2i(4,4,384,384))
                    small.resize(128,128,Image.INTERPOLATE_LANCZOS)
                    overview.blit_rect(small,Rect2i(0,0,128,128),key*128)
            var key: String="%d_%d"%[bx,by]
            var name: String="block_"+key+".webp"
            if atlas.save_webp(out.path_join(name),false)!=OK:
                return false
            var check:=Image.load_from_file(out.path_join(name))
            if check==null:
                return false
            check.convert(Image.FORMAT_RGBA8)
            if check.get_data()!=atlas.get_data():
                push_error("R01 native lossless block roundtrip mismatch "+key)
                return false
            var digest:=FileAccess.get_sha256(out.path_join(name))
            files[name]=digest
            blocks[key]={"file":name,"size":[1568,1568],"sha256":digest}
    if overview.save_webp(out.path_join("overview.webp"),false)!=OK:
        return false
    files["overview.webp"]=FileAccess.get_sha256(out.path_join("overview.webp"))
    var manifest:=FileAccess.open(out.path_join("runtime_manifest.json"),FileAccess.WRITE)
    if manifest==null:
        return false
    manifest.store_string(JSON.stringify({"target":"c1ba2b06e4d449fe84f01095aaf8da2ea96f7d07","composition":"CI589 exact frozen","blocks":blocks,"files":files,"overview":[1536,1536],"cache_max_blocks":4,"native_bake":factory.material_receipt,"state":"PREBAKED_NATIVE_SOURCE_RUNTIME_ACCEPTANCE_PENDING"},"  "))
    manifest.close()
    return true
