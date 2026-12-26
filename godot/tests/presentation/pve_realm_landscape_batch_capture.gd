extends SceneTree
const R01_DELIVERY := preload("res://src/presentation/p3/r01_v4_delivery_world.gd")
const SIX_MAP := preload("res://src/presentation/p3/pve_six_map_batch_world.gd")
const REALM30_RUNTIME_WORLD := preload("res://src/presentation/p3/pve_realm30_runtime_world_v1.gd")
const APPROVED_FINITE := preload("res://src/presentation/p3/pve_approved_finite_geometry_v1.gd")
const APPROVED_ART := preload("res://src/presentation/p3/pve_approved_realm_art_v1.gd")
# Actual Godot landscape-only render using the same R01 renderer, atlas,
# camera and shadows. No actors, simulated progress, Save or live route claims.
func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    if DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args().is_empty():
        push_error("Realm art batch requires actual GUI and output directory")
        quit(1)
        return
    var out:=str(OS.get_cmdline_user_args()[0])
    DirAccess.make_dir_recursive_absolute(out)
    # Explicit one-commit R01 V4 review; use existing CI batch, no new workflow.
    var git_output: Array=[]
    var godot_dir:=ProjectSettings.globalize_path("res://")
    var git_ok:=OS.execute("git",["-C",godot_dir,"log","-1","--format=%B"],git_output,true)
    var message: String="\n".join(git_output)
    var six_only:=git_ok==0 and "[pve-six-map]" in message
    var camera_focus: bool="--camera-six" in OS.get_cmdline_user_args()
    var pk_beauty: bool="--pk-beauty" in OS.get_cmdline_user_args()
    var approved_only: bool=pk_beauty or camera_focus or "--approved-geometry" in OS.get_cmdline_user_args()
    var realm30_runtime:=approved_only or (git_ok==0 and "[pve-map-runtime]" in message)
    if "--prepare-r01-runtime" in OS.get_cmdline_user_args():
        if not six_only or not _capture_v4_depth(out,godot_dir,true):
            push_error("R01 exact native delivery preparation failed")
            quit(1)
            return
        quit(0)
        return
    if git_ok==0 and "\u005br01-v4-depth\u005d" in message:
        if not _capture_v4_depth(out,godot_dir):
            push_error("R01 V4 depth capture failed")
            quit(1)
            return
    var receipts: Array[Dictionary]=[]
    var bindings: Array[Dictionary]=[]
    for realm in range(2,31):
        var route: String="hunt_r%02d"%realm
        var profile:=SectIsometricWorldV1.pve_biome_profile_for_route(route)
        if int(profile.get("realm",0))!=realm or not HuntingMapV2.valid_choice(route,1):
            push_error("Invalid live route/biome binding "+route)
            quit(1)
            return
        bindings.append({"route_id":route,"realm":realm,"map_id":str(profile["map_id"])})
    var atlas_root:="res://art/pve_direct_map/atlas/"
    var manifest: Variant=JSON.parse_string(FileAccess.get_file_as_string(atlas_root+"biome_atlas.json"))
    if not manifest is Dictionary:
        push_error("Biome manifest unavailable")
        quit(1)
        return
    var page_hashes: Dictionary={}
    for page_id in manifest["pages"]:
        var page: Dictionary=manifest["pages"][page_id]
        var digest:=FileAccess.get_sha256(atlas_root+str(page["file"]))
        if digest!=str(page["sha256"]):
            push_error("Biome page hash mismatch "+str(page_id))
            quit(1)
            return
        page_hashes[str(page_id)]=digest
    if FileAccess.get_sha256(atlas_root+"biome_atlas.json")!="813c5b59428699c7e47766a82945b94a3fe1dc5d5592321dede1369ea7591134":
        push_error("Biome manifest hash mismatch")
        quit(1)
        return
    var natural_only:=OS.get_environment("TMB_NATURAL_R02_REVIEW")=="1"
    var golden_only:=OS.get_environment("TMB_GOLDEN_MAP_REVIEW")=="1"
    var r03_landscape_only:=OS.get_environment("TMB_NATURAL_R03_REVIEW")=="1"
    var r04_landscape_only:=OS.get_environment("TMB_NATURAL_R04_REVIEW")=="1"
    var r02_profile:=SectIsometricWorldV1.pve_biome_profile_for_route("hunt_r02")
    var natural: Dictionary=r02_profile.get("natural_ground",{})
    if not natural.is_empty():
        var actual_hash:=FileAccess.get_sha256(atlas_root+str(natural["file"]))
        if actual_hash!=str(natural["sha256"]):
            push_error("R02 natural source hash mismatch")
            quit(1)
            return
        page_hashes["r02_natural"]=actual_hash
    var r04_profile:=SectIsometricWorldV1.pve_biome_profile_for_route("hunt_r04")
    var premium_entries: Dictionary={}
    var premium_page_count:=0
    if not str(r04_profile.get("premium_atlas", "")).is_empty():
        var premium_manifest: Variant=JSON.parse_string(FileAccess.get_file_as_string(atlas_root+str(r04_profile["premium_atlas"])))
        if not premium_manifest is Dictionary:
            push_error("R04 premium registry unavailable")
            quit(1)
            return
        premium_entries=premium_manifest["entries"]
        premium_page_count=(premium_manifest["pages"] as Dictionary).size()
        for premium_page in premium_manifest["pages"]:
            var premium_info: Dictionary=premium_manifest["pages"][premium_page]
            var premium_hash:=FileAccess.get_sha256(atlas_root+str(premium_info["file"]))
            if premium_hash!=str(premium_info["sha256"]):
                push_error("R04 premium atlas hash mismatch "+str(premium_page))
                quit(1)
                return
            page_hashes[str(premium_page)]=premium_hash
        var r04_ground: Dictionary=r04_profile["natural_ground"]
        var r04_hash:=FileAccess.get_sha256(atlas_root+str(r04_ground["file"]))
        if r04_hash!=str(r04_ground["sha256"]):
            push_error("R04 premium ground hash mismatch")
            quit(1)
            return
        page_hashes["r04_premium_ground"]=r04_hash
    var landscape_realms: Array=[1,2,3,4,5,6] if six_only else ([1,2,3,4] if r04_landscape_only else ([1,2,3] if r03_landscape_only else ([1,2] if natural_only else ([1,2,3,5,9] if golden_only else range(1,31)))))
    if approved_only:
        landscape_realms.clear()
    for realm in landscape_realms:
        var viewport:=SubViewport.new()
        viewport.size=Vector2i(1280,720)
        viewport.world_2d=World2D.new()
        viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
        root.add_child(viewport)
        var world: SectIsometricWorldV1
        var runtime_receipt:Dictionary={}
        if six_only and realm==1:
            world=R01_DELIVERY.make_live_world()
            world.configure_pve_landscape(realm)
        elif six_only and realm in [5,6]:
            world=SIX_MAP.new()
            world.configure_pve_landscape(realm)
        elif realm30_runtime and realm>1:
            var runtime_world=REALM30_RUNTIME_WORLD.new()
            runtime_receipt=runtime_world.configure_route("hunt_r%02d"%realm)
            if not bool(runtime_receipt.get("ok",false)):
                push_error("REALM30_RUNTIME_CONFIG_FAIL "+str(runtime_receipt))
                quit(1)
                return
            world=runtime_world as SectIsometricWorldV1
        else:
            world=SectIsometricWorldV1.new()
            world.configure_pve_landscape(realm)
        viewport.add_child(world)
        world.set_process(false)
        if realm>1 and world.pve_realm_art_profile.is_empty():
            push_error("Missing realm profile "+str(realm))
            quit(1)
            return
        world.camera.position=SectIsometricWorldV1.project(Vector2(95.5,95.5))
        world.camera.zoom=Vector2.ONE*0.115
        world.camera.force_update_scroll()
        world.call("_update_chunks")
        world.queue_redraw()
        for frame in range(3):
            await process_frame
            await RenderingServer.frame_post_draw
        var overview:=viewport.get_texture().get_image()
        var overview_name:="R%02d_full.png"%realm
        if overview==null or overview.save_png(out.path_join(overview_name))!=OK:
            push_error("Realm overview failed "+str(realm))
            quit(1)
            return
        world.set_pve_camera(Vector2(43,48),0.55)
        world.camera.force_update_scroll()
        world.queue_redraw()
        for frame in range(3):
            await process_frame
            await RenderingServer.frame_post_draw
        var detail:=viewport.get_texture().get_image()
        var detail_name:="R%02d_detail.png"%realm
        if detail==null or detail.save_png(out.path_join(detail_name))!=OK:
            push_error("Realm close-up failed "+str(realm))
            quit(1)
            return
        var receipt:=world.pve_world_atlas_receipt()
        var realm_natural: Dictionary=world.pve_realm_art_profile.get("natural_ground",{})
        var new_batch: bool=six_only and realm in [5,6]
        var natural_active: bool=(realm in [2,3,4] or new_batch) and not realm_natural.is_empty()
        var natural_id: String=str(world.pve_realm_art_profile.get("ground",""))
        var expected_pages:=4 if realm==1 else (6 if natural_active else 5)
        var expected_regions:=43 if realm==1 else (84 if natural_active else 83)
        if realm==4 and not premium_entries.is_empty():
            expected_pages+=premium_page_count
            expected_regions+=premium_entries.size()
        var new_entries: Dictionary={}
        if new_batch:
            expected_pages=9
            expected_regions=140
            var pack: Dictionary=world.get("six_pack")
            new_entries=pack.get("entries",{})
            if not bool(receipt.get("six_map_candidate",false)) or int(receipt.get("rejected_placements",-1))!=0 or int(receipt.get("actual_placements",0))<30:
                push_error("SIX MAP actual source assembly missing R%02d"%realm)
                quit(1)
                return
        if six_only and realm==1:
            expected_pages=11
            expected_regions=50
            if not bool(receipt.get("r01_delivery_active",false)):
                push_error("R01 actual delivery pack not consumed")
                quit(1)
                return
        if int(receipt["pages"])!=expected_pages or int(receipt["regions"])!=expected_regions or (receipt["drawn_ids"] as Array).size()<(3 if natural_active else (5 if golden_only and realm>1 else 8)):
            push_error("Realm atlas consumption failed "+str(realm))
            quit(1)
            return
        if realm>1:
            for id in receipt["drawn_ids"]:
                if not manifest["entries"].has(id) and not (natural_active and str(id)==natural_id) and not (realm==4 and premium_entries.has(id)) and not (new_batch and new_entries.has(id)):
                    push_error("Non-biome asset drawn R%02d "%realm+str(id))
                    quit(1)
                    return
        if natural_active:
            if not (receipt["drawn_ids"] as Array).has(natural_id) or str(receipt.get("natural_page_sha256",""))!=str(realm_natural["sha256"]):
                push_error("Natural page was not drawn R%02d"%realm)
                quit(1)
                return
            world.set_pve_camera(Vector2(95.5,95.5) if realm==2 else (Vector2(53,57) if realm==4 else (Vector2(43,43) if new_batch else Vector2(55,53))),0.55)
            world.camera.force_update_scroll()
            world.queue_redraw()
            for frame in range(3):
                await process_frame
                await RenderingServer.frame_post_draw
            var center_image:=viewport.get_texture().get_image()
            var extra_name: String="R%02d_landmark.png"%realm if new_batch else ("R02_center.png" if realm==2 else ("R04_entrance.png" if realm==4 else "R03_shore.png"))
            if center_image==null or center_image.save_png(out.path_join(extra_name))!=OK:
                push_error("Natural detail capture failed R%02d"%realm)
                quit(1)
                return
        if realm==4 and (r04_landscape_only or six_only):
            # Same native viewport and renderer: inspect internal room and passage,
            # not just the two camera positions around the entrance.
            for cave_view in [["R04_east_chamber.png",Vector2(140,59)],["R04_inner_passage.png",Vector2(127,100)],["R04_shrine_chamber.png",Vector2(71,115)]]:
                world.set_pve_camera(cave_view[1],0.55)
                world.camera.force_update_scroll()
                world.queue_redraw()
                for frame in range(3):
                    await process_frame
                    await RenderingServer.frame_post_draw
                var cave_image:=viewport.get_texture().get_image()
                if cave_image==null or cave_image.save_png(out.path_join(str(cave_view[0])))!=OK:
                    push_error("R04 native chamber capture failed "+str(cave_view[0]))
                    quit(1)
                    return
        if realm==4 and not premium_entries.is_empty():
            receipt=world.pve_world_atlas_receipt()
            if not (receipt["drawn_ids"] as Array).has("R04_H_05") or not (receipt["drawn_ids"] as Array).has("R04_W_05"):
                push_error("R04 premium hero or wall was not drawn")
                quit(1)
                return
        var row: Dictionary=world.pve_realm_art_profile.duplicate(true) if realm>1 else {"realm":1,"name":"Thanh Trúc Lâm","status":"R01_delivery_capture" if six_only else "R01_regression_capture"}
        if realm30_runtime and realm>1:
            runtime_receipt=world.call("runtime_receipt")
            row["runtime_integration"]=runtime_receipt
        row["actual_draw_receipt"]=receipt
        row["overview"]=overview_name
        row["detail"]=detail_name
        receipts.append(row)
        print("PVE_REALM_ART_CANDIDATE R%02d "%realm+str(row["name"])+" drawn="+str((receipt["drawn_ids"] as Array).size()))
        viewport.queue_free()
        await process_frame
        await process_frame
    var finite_receipts: Array[Dictionary]=[]
    var finite_realms: Array=[] if (six_only or r03_landscape_only or r04_landscape_only) else ([2] if natural_only else ([2,3,5,9] if golden_only else [2,14,30]))
    if approved_only:
        var eligible: Array[int]=[]
        var routes:=APPROVED_FINITE.all_rows()
        if routes.size()!=30:
            push_error("REALM30_GEOMETRY_REGISTRY_INCOMPLETE")
            quit(1)
            return
        for index in range(1,31):
            var route_id: String="thanh_truc_lam" if index==1 else "hunt_r%02d"%index
            var art_row:=APPROVED_ART.entry_for_route(route_id)
            var texture:=APPROVED_ART.load_route(route_id)
            if texture==null or art_row.is_empty():
                push_error("REALM30_APPROVED_ART_IMPORT_FAIL "+route_id)
                quit(1)
                return
            var row: Dictionary=routes.get(route_id,{})
            if str(row.get("activation",""))=="verified_finite_projection":
                var projected=APPROVED_FINITE.new()
                if not projected.configure(route_id,art_row):
                    push_error("REALM30_PROJECTION_IMPORT_FAIL "+route_id)
                    quit(1)
                    return
                for probe in [Vector2.ZERO,Vector2(4.2,3.6),Vector2(18,10),Vector2(32.9,17.3),Vector2(36,20)]:
                    if projected.inverse(projected.project(probe)).distance_to(probe)>0.025:
                        push_error("REALM30_GEOMETRY_INVERSE_FAIL "+route_id)
                        quit(1)
                        return
                eligible.append(index)
        # Capture the verified finite routes directly once each; no repeated
        # legacy landscape captures or Blender. Explicitly retain the
        # original continuous R01 topology and validate the source-UV candidate
        # remains separate from its canonical navigation identity.
        finite_realms=[2] if camera_focus else eligible.duplicate()
        if pk_beauty:
            var pk_registry: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://art/pve_direct_map/pk_review/registry.json"))
            if not pk_registry is Dictionary or pk_registry.get("schema")!="tmb.realm30.pk_beauty_review.v1" or not bool(pk_registry.get("review_only",false)):
                push_error("PK review registry missing")
                quit(1)
                return
            finite_realms=[]
            for raw_realm in pk_registry.get("capture_realms",[]):
                var requested:=int(raw_realm)
                var record: Dictionary=pk_registry.get("maps",{}).get("hunt_r%02d"%requested,{})
                if requested in [2,5,9] or bool(record.get("owner_art_lock",true)) or finite_realms.has(requested):
                    push_error("PK capture attempted locked/duplicate map "+str(requested))
                    quit(1)
                    return
                finite_realms.append(requested)
            if finite_realms.is_empty():
                push_error("No new PK review map")
                quit(1)
                return
            for realm in finite_realms:
                if not eligible.has(realm):
                    push_error("PK visual review requires existing certified arena "+str(realm))
                    quit(1)
                    return
        if camera_focus and not eligible.has(2):
            push_error("R02 approved geometry is unavailable")
            quit(1)
            return
        var r01_nav:=SectIsometricWorldV1.pve_open_field_navigation_grid()
        var r01_topology:=PveOpenWorldTopologyV1.build(r01_nav,Vector2(SectIsometricWorldV1.PVE_SPAWN_CELL)+Vector2(0.5,0.5))
        var r01_row: Dictionary=routes.get("thanh_truc_lam",{})
        var r01_candidate: Dictionary=r01_row.get("r01_uv_navigation_candidate",{})
        if not bool(r01_topology.get("ok",false)) or str(r01_nav.get("source_map",""))!=PveOpenWorldTopologyV1.OPEN_FIELD_MAP or int(r01_topology.get("camp_count",0))!=20 or int(r01_topology.get("slots_per_camp",0))!=15:
            push_error("R01_CANONICAL_NAVIGATION_FAIL")
            quit(1)
            return
        if r01_candidate.is_empty() or bool(r01_candidate.get("physical_activation",true)):
            push_error("R01_SOURCE_UV_CANDIDATE_FAIL")
            quit(1)
            return
        var nav_receipt: Dictionary={"canonical_source_map":r01_nav["source_map"],"canonical_source_blob_sha":r01_nav["source_blob_sha"],"canonical_grid":[r01_nav["width"],r01_nav["height"]],"canonical_camps":r01_topology["camp_count"],"canonical_slots_per_camp":r01_topology["slots_per_camp"],"canonical_party_spawns":r01_topology["party_spawn_points"].size(),"source_uv_candidate":r01_candidate,"replacement_activated":false,"reason":"canonical X/Y and source UV are different topology; approved plate is partial coverage"}
        var nf:=FileAccess.open(out.path_join("R01_navigation_receipt.json"),FileAccess.WRITE)
        if nf==null:
            quit(1)
            return
        nf.store_string(JSON.stringify(nav_receipt,"  "))
        nf.close()
        print("REALM30_APPROVED_IMPORT count=30 finite_ready=",eligible," R01 canonical topology retained")
    for realm in finite_realms:
        var route: String="hunt_r%02d"%realm
        var state:=SimulationState.new()
        state.sect.v2_pve_enabled=true
        state.sect.p3_7_resources_enabled=true
        state.sect.disciple_capacity=1
        var id: String="biome_fixture_%02d"%realm
        var disciple_definition: Dictionary={"id":id,"name":"Đệ tử thử nghiệm"}
        # Isolated R02 visual fixture: deterministic existing AS48 starter
        # appearance, no learned skill injection or live Save changes.
        if realm==2 and natural_only and golden_only:
            disciple_definition["profile_seed"]=12
            disciple_definition["sex_id"]="male"
        state.disciples[StringName(id)]=DiscipleState.new(disciple_definition)
        var choice:=HuntingMapV2.choose_level(state,route,1)
        var party: Array=[{"disciple_id":id,"party_id":"biome_fixture","role":"frontline","position":Vector2(8,8),"realm":int(realm) if golden_only else 1,"floor":1,"body_realm":int(realm) if golden_only else 1,"body_floor":1}]
        if camera_focus:
            state.sect.disciple_capacity=6
            state.disciples.clear()
            party.clear()
            for slot in range(6):
                var member_id: String="camera_fixture_%02d"%slot
                var definition: Dictionary={"id":member_id,"name":"Đệ tử %d"%(slot+1),"profile_seed":12+slot,"sex_id":"male" if slot%2==0 else "female"}
                state.disciples[StringName(member_id)]=DiscipleState.new(definition)
                party.append({"disciple_id":member_id,"party_id":"biome_fixture","role":"frontline","position":Vector2(4.0+8.0*float(slot%2),4.0+6.0*floorf(float(slot)/2.0)),"realm":1,"floor":1,"body_realm":1,"body_floor":1})
        var session:=HuntingPveRunV2.new()
        var begun:=session.begin(state,route,"pve:biome_fixture:"+route,902106+realm,party)
        if not bool(choice.get("ok",false)) or not bool(begun.get("ok",false)):
            push_error("Real finite encounter rejected "+route+" "+str(begun))
            quit(1)
            return
        var before:=session.battle.actors.duplicate(true)
        var before_time: float=session.battle.now
        var viewport:=SubViewport.new()
        viewport.size=Vector2i(1280,720)
        viewport.world_2d=World2D.new()
        viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
        root.add_child(viewport)
        var presenter:=B3CareCombatV5Presenter.new()
        presenter.stage_rect=Rect2(Vector2.ZERO,Vector2(1280,720))
        presenter.enable_source_vl_art=true
        presenter.enable_source_a_combat_visuals=true
        presenter.enable_spectator_framing=true
        presenter.draw_pilot_ground=true
        viewport.add_child(presenter)
        presenter.attach_session(session.battle)
        presenter.set_biome_region(session.region_id)
        # PK map-only review deliberately uses existing diagnostic actor markers.
        # Do not load unbacked AS48 V3 sheets or modify character assets.
        if not pk_beauty and (approved_only or (realm==2 and natural_only and golden_only)):
            var view_rows: Dictionary={}
            for member in party:
                var member_id:=str(member["disciple_id"])
                var disciple: DiscipleState=state.disciples[StringName(member_id)]
                view_rows[member_id]={"display_name":disciple.display_name,
                    "aschar_school":SectASCharCandidateBridgeV1.visual_school_for_disciple(disciple),
                    "aschar_sex":str(DiscipleActorVisualCatalog.visual_sex_for_disciple(disciple))}
            presenter.set_actor_view_metadata(view_rows)
        if approved_only:
            presenter._biome_intro_active=false
            presenter._biome_intro_factor=1.0
            presenter._sync_biome_camera()
            presenter.queue_redraw()
        for frame in range(12 if approved_only else (100 if realm30_runtime else 5)):
            await process_frame
            await RenderingServer.frame_post_draw
        var actual:=presenter.biome_draw_receipt()
        if pk_beauty and str(actual.get("pk_beauty_review_sha256","")).length()!=64:
            push_error("PK review artwork did not load "+route)
            quit(1)
            return
        if approved_only and (str(actual.get("camera_mode",""))!="normal" or absf(float(actual.get("actor_native_draw_scale",0.0))-1.50)>0.01 or absf(float(actual.get("visible_source_fraction",0.0))-1.0/2.25)>0.01):
            push_error("REALM30_NORMAL_CAMERA_FAIL "+route+" "+str(actual.get("visible_source_fraction",0.0)))
            quit(1)
            return
        if realm30_runtime:
            for probe in [Vector2(4.0,3.0),Vector2(18.0,10.0),Vector2(32.0,17.0)]:
                var screen_point:Vector2=presenter.point_on_map(probe)
                var recovered:Vector2=presenter.logical_from_map(screen_point)
                if recovered.distance_to(probe)>0.025:
                    push_error("REALM30_ISOMETRIC_INPUT_ROUNDTRIP_FAIL realm="+str(realm)+" probe="+str(probe)+" recovered="+str(recovered))
                    quit(1)
                    return
            if not bool(actual.get("tactical_minimap",false)) or int(actual.get("minimap_actor_count",0))<=0:
                push_error("REALM30_TACTICAL_RADAR_MISSING realm="+str(realm)+" receipt="+str(actual))
                quit(1)
                return
            if not approved_only and int(actual.get("foreground_items",0))<=0:
                push_error("REALM30_FOREGROUND_OCCLUSION_QUEUE_EMPTY realm="+str(realm)+" receipt="+str(actual))
                quit(1)
                return
        var image:=viewport.get_texture().get_image()
        var image_name: String="R%02d_finite_encounter.png"%realm
        var visual_ok: bool=bool(actual.get("approved_finite_geometry_active",false)) and not bool(actual.get("legacy_atlas_surface_drawn",true)) if approved_only else (int(actual.get("pages",0))==(6 if realm==2 and not natural.is_empty() else 5) and not (actual.get("drawn_ids",[]) as Array).is_empty())
        if str(actual.get("route_id",""))!=route or not visual_ok or before!=session.battle.actors or before_time!=session.battle.now or image==null or image.save_png(out.path_join(image_name))!=OK:
            push_error("Finite encounter renderer gate failed "+route)
            quit(1)
            return
        if approved_only and realm==2 and not pk_beauty:
            # One actual overview and close frame, using existing fixture.
            # Validate modes without modifying the authority.
            for mode in [{"zoom":1.0,"name":"overview"},{"zoom":2.10,"name":"close"}]:
                presenter.set_spectator_zoom(float(mode["zoom"]))
                presenter.queue_redraw()
                await process_frame
                await RenderingServer.frame_post_draw
                var probe_receipt:=presenter.biome_draw_receipt()
                if absf(float(probe_receipt.get("actor_native_draw_scale",0.0))-float(mode["zoom"]))>0.01:
                    push_error("REALM30_CAMERA_MODE_FAIL "+str(mode))
                    quit(1)
                    return
                var shot:=viewport.get_texture().get_image()
                if shot==null or shot.save_png(out.path_join("R02_"+str(mode["name"])+".png"))!=OK:
                    quit(1)
                    return
            presenter.reset_spectator_camera()
        var clip: Dictionary={}
        if camera_focus:
            var disciple_count:=0
            var monster_count:=0
            for actor in session.battle.actors.values():
                if str(actor.get("side",""))=="disciple":
                    disciple_count+=1
                elif str(actor.get("side",""))=="monster":
                    monster_count+=1
            if disciple_count!=6 or monster_count==0:
                push_error("REALM30_SIX_CAMERA_PARTY_FAIL")
                quit(1)
                return
            presenter.set_process(false)
            presenter.set_spectator_zoom(1.5)
            var stepped_count:=0
            var contact_found:=false
            var contact_step:=-1
            var contact_receipt: Dictionary={}
            for step_index in range(80):
                if not session.battle.active:
                    break
                var event_start:=session.battle.events.size()
                var stepped:=session.advance(true)
                if not bool(stepped.get("ok",false)):
                    push_error("REALM30_SIX_CAMERA_STEP_FAIL "+str(stepped))
                    quit(1)
                    return
                stepped_count+=1
                presenter.refresh_from_authority()
                presenter._process(0.25)
                for event_index in range(event_start,session.battle.events.size()):
                    var event: Dictionary=session.battle.events[event_index]
                    # Authoritative event type is separate from damage kind.
                    # Prior code read kind first and missed settled basic hits.
                    if not contact_found and str(event.get("type",""))=="hit" and float(event.get("damage",0.0))>0.0:
                        contact_found=true
                        contact_step=stepped_count
                        contact_receipt=event.duplicate(true)
                presenter.queue_redraw()
                await process_frame
                await RenderingServer.frame_post_draw
                if contact_found and contact_step==stepped_count:
                    var first_contact:=viewport.get_texture().get_image()
                    if first_contact==null or first_contact.save_png(out.path_join("R02_six_first_contact.png"))!=OK:
                        push_error("REALM30_SIX_FIRST_CONTACT_CAPTURE_FAIL")
                        quit(1)
                        return
                # Keep the bounded existing 20-second run to expose downed frames
                # as well as the first settled hit. Never invent a cast or hit.
            var action_shot:=viewport.get_texture().get_image()
            if action_shot==null or action_shot.save_png(out.path_join("R02_six_normal_combat.png"))!=OK:
                push_error("REALM30_SIX_CAMERA_CAPTURE_FAIL")
                quit(1)
                return
            clip={"scope":"isolated real session; no Save or catalogue changes","disciple_count":disciple_count,"monster_count":monster_count,"steps":stepped_count,"simulation_seconds":session.battle.now-before_time,"contact_event_observed":contact_found,"contact_step":contact_step,"first_contact_receipt":contact_receipt,"first_contact_image":"R02_six_first_contact.png" if contact_found else "","authority_event_count":session.battle.events.size(),"combat_image":"R02_six_normal_combat.png","combat_art":presenter.r02_combat_art_receipt(),"missing_exact_monster_atlas_species":actual.get("missing_exact_monster_atlas_species",[])}
        if golden_only and not approved_only:
            # Isolated real encounter. Advance through the existing session
            # authority, never fabricate casts, impact or actor positions.
            var frame_dir:=out.path_join("R%02d_frames"%realm)
            DirAccess.make_dir_recursive_absolute(frame_dir)
            presenter.set_process(false)
            var captured:=0
            for frame in range(144 if realm==2 and natural_only else 72):
                if frame%3==0 and session.battle.active:
                    var step:=session.advance(true)
                    if not bool(step.get("ok",false)):
                        push_error("Golden encounter step failed "+route+" "+str(step))
                        quit(1)
                        return
                    presenter.refresh_from_authority()
                presenter._process(1.0/12.0)
                await process_frame
                await RenderingServer.frame_post_draw
                var shot:=viewport.get_texture().get_image()
                if shot==null or shot.save_png(frame_dir.path_join("%04d.png"%frame))!=OK:
                    push_error("Golden movie frame failed "+route)
                    quit(1)
                    return
                captured+=1
            clip={"frames":captured,"fps":12,"simulation_seconds":session.battle.now-before_time,"authority_event_count":session.battle.events.size(),"outcome":session.battle.outcome,"movie":"R%02d_combat.mp4"%realm}
        var finite_row: Dictionary={"route_id":route,"encounter_id":session.battle.encounter_id,"actor_count":session.battle.actors.size(),"mode":session.mode,"unchanged_authority_at_attach":true,"atlas":actual,"image":image_name,"clip":clip}
        if realm==2 and natural_only and golden_only:
            finite_row["combat_art"]=presenter.r02_combat_art_receipt()
        finite_receipts.append(finite_row)
        viewport.queue_free()
        await process_frame
        await process_frame
    var file:=FileAccess.open(out.path_join("realm_art_receipt.json"),FileAccess.WRITE)
    if file==null:
        quit(1)
        return
    file.store_string(JSON.stringify({"source_sha":OS.get_environment("GITHUB_SHA"),"scope":"landscape only; no actor/combat capture" if (six_only or r03_landscape_only or r04_landscape_only) else "landscape review and finite R24 presenter fixtures; not continuous maps","count":receipts.size(),"biome_page_sha256":page_hashes,"profiles":receipts,"route_bindings":bindings,"finite_encounters":finite_receipts},"  "))
    file.close()
    print("PVE_REALM_ART_BATCH_PASS including_R01_regression=",receipts.size())
    quit(0)

# Materialize exact private repository parts, verify the assembled ZIP before
# reading only the allowlisted inputs. Nothing is extracted into res://.
func _capture_v4_depth(out: String, godot_dir: String, export_runtime: bool=false) -> bool:
    var temp:=OS.get_environment("RUNNER_TEMP")
    if temp.is_empty():
        temp=OS.get_user_data_dir()
    var folder:=temp.path_join("tmb_r01_v4_depth")
    DirAccess.make_dir_recursive_absolute(folder.path_join("props"))
    var repo_root:=godot_dir.path_join("..").simplify_path()
    var zip_path:=folder.path_join("pilot.zip")
    var zip_file:=FileAccess.open(zip_path,FileAccess.WRITE)
    if zip_file==null:
        return false
    for i in range(20):
        var part:=repo_root.path_join("source_art/pve/r01_v4_pilot/package.part%02d"%i)
        if not FileAccess.file_exists(part):
            zip_file.close()
            return false
        zip_file.store_buffer(FileAccess.get_file_as_bytes(part))
    zip_file.close()
    if FileAccess.get_sha256(zip_path)!="309f665631eb1a678301de7832136a05a7c148669b84ef736bf72d05f6fd1b6e":
        push_error("R01 V4 exact ZIP hash mismatch")
        return false
    var reader:=ZIPReader.new()
    if reader.open(zip_path)!=OK:
        return false
    for name in ["pilot_manifest.json","R01_V4_ground.webp","props/BT01.png","props/BT02.png","props/BT03.png","props/RK01.png","props/RK02.png","props/RK03.png"]:
        if not reader.file_exists(name):
            reader.close()
            return false
        var file:=FileAccess.open(folder.path_join(name),FileAccess.WRITE)
        if file==null:
            reader.close()
            return false
        file.store_buffer(reader.read_file(name))
        file.close()
    reader.close()
    var child_output: Array=[]
    var args: PackedStringArray=["--path",godot_dir,"--rendering-method","gl_compatibility","--script","res://tests/presentation/r01_v4_pilot_capture.gd","--",folder,out.path_join("R01_V4_DEPTH")]
    if export_runtime:
        args.append("--export-runtime")
    var child_exit:=OS.execute(OS.get_executable_path(),args,child_output,true)
    print("R01 V4 native child exit=",child_exit," output=",child_output)
    return child_exit==0
