extends SceneTree
# Native New Game PvE capture. Real recruitment, actual party picker and
# authoritative runtime clock. No spawned dummy actors, forced damage or gates.
const PREFIX := "user://qa_onegame_pve_movie_"
var ui: Control
var path := ""
var out := ""

func _init() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error("ONEGAME_PVE_CAPTURE_FAIL "+reason)
    _cleanup()
    quit(1)

func _cleanup() -> void:
    if ui != null:
        for key in ["runtime_poll_timer","autosave_timer"]:
            var timer := ui.get(key) as Timer
            if timer != null:
                timer.stop()
        ui.set("runtime_ready",false)
        ui.queue_free()
    if path.begins_with(PREFIX):
        for suffix in ["",".tmp",".bak"]:
            if FileAccess.file_exists(path+suffix):
                DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))

func _capture(name: String) -> bool:
    await process_frame
    await RenderingServer.frame_post_draw
    var image := root.get_texture().get_image()
    return image != null and image.get_size() == Vector2i(1280,720) and image.save_png(out.path_join(name)) == OK

func _capture_sequence(stem: String,frame_count: int) -> int:
    var captured := 0
    for frame in range(frame_count):
        await process_frame
        await RenderingServer.frame_post_draw
        var image := root.get_texture().get_image()
        var filename := "%s_%02d.png" % [stem,frame]
        if image != null and image.get_size() == Vector2i(1280,720) \
                and image.save_png(out.path_join(filename)) == OK:
            captured += 1
    return captured

func _run() -> void:
    if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().is_empty():
        _fail("Real display and evidence directory required")
        return
    out = str(OS.get_cmdline_user_args()[0])
    DirAccess.make_dir_recursive_absolute(out)
    path = PREFIX+str(OS.get_process_id())+".json"
    ProjectSettings.set_setting("runtime/live_save_path",path)
    DisplayServer.window_set_size(Vector2i(1280,720))
    var packed := load("res://scenes/p3/p3_2_landscape_sect.tscn") as PackedScene
    if packed == null:
        _fail("Missing OneGame main scene")
        return
    ui = packed.instantiate() as Control
    root.add_child(ui)
    for _frame in range(8):
        await process_frame
    var state: SimulationState = ui.get("state")
    var runtime: LiveGameRuntimeV2 = ui.get("runtime_session")
    if state == null or runtime == null or not bool(ui.get("runtime_ready")):
        _fail("New Game runtime unavailable")
        return
    for key in ["runtime_poll_timer","autosave_timer"]:
        var timer := ui.get(key) as Timer
        if timer != null:
            timer.stop()
    var ids: Array[StringName] = []
    var branches := ["ngu_kiem","doc_cham"]
    for i in range(2):
        var candidates: Array = state.recruitment_candidates.keys()
        candidates.sort()
        if candidates.is_empty():
            _fail("No real recruitment candidate")
            return
        var id := StringName(str(candidates[0]))
        var result := RecruitmentSystem.new().accept_candidate(state,id)
        if not bool(result.get("ok",false)) or not DiscipleRealmProgressV2.progression_ready(state.disciples[id]):
            _fail("Canonical V2 recruitment rejected")
            return
        var disciple: DiscipleState = state.disciples[id]
        var school := SectASCharCandidateBridgeV1.assign_branch(state,disciple,branches[i])
        if not bool(school.get("ok",false)):
            _fail("Canonical school assignment rejected: "+str(school))
            return
        ids.append(id)
    # Field a complete real starter squad so this runtime review can observe
    # more than the first damage exchange and the actual learned-skill cooldown.
    var roster_ids: Array = state.disciples.keys()
    roster_ids.sort()
    for raw_id in roster_ids:
        if ids.size() >= 6:
            break
        var party_id := StringName(str(raw_id))
        if ids.has(party_id):
            continue
        var member: DiscipleState = state.disciples[party_id]
        if not DiscipleRealmProgressV2.progression_ready(member) or member.hp <= 0.0 \
                or member.injury_level > 0 or member.region_id != &"sect" \
                or not [&"EVALUATE",&"IDLE",&"HOLD"].has(member.current_action) \
                or not member.active_pve_encounter_id.is_empty():
            continue
        ids.append(party_id)
    # Follow the shipped player route: open the disciple profile, enter the
    # existing school/skills screen, and learn a real P2.5 skill through its
    # visible action button. This isolated New Game Save is removed at exit.
    var learner: DiscipleState = state.disciples[ids[0]]
    ui.call("_open_disciple_deep_screen",ids[0],"Tổng Quan")
    await process_frame
    var school_button := ui.find_child("DeepSchoolSkillsButton",true,false) as Button
    if school_button == null:
        _fail("Player disciple profile did not expose school/skills entry")
        return
    school_button.pressed.emit()
    await process_frame
    var skill_screen := ui.find_child("SectSchoolSkillsScreenV1",true,false)
    var skill_button := ui.find_child("BasicSkillLearn_hoa_cau",true,false) as Button
    if skill_screen == null or skill_button == null or skill_button.disabled:
        _fail("Player skill screen could not offer eligible Hỏa Cầu")
        return
    var scroll_node: Node = skill_button.get_parent()
    while scroll_node != null and scroll_node != skill_screen and not (scroll_node is ScrollContainer):
        scroll_node = scroll_node.get_parent()
    if not (scroll_node is ScrollContainer):
        _fail("Player skill card is not inside its scrollable skill list")
        return
    var skill_scroll := scroll_node as ScrollContainer
    await _scroll_item_into_view(skill_scroll,skill_button)
    await process_frame
    await process_frame
    if not skill_scroll.get_global_rect().encloses(skill_button.get_global_rect()):
        _fail("Player could not scroll Hỏa Cầu into the visible skill list")
        return
    skill_button.pressed.emit()
    var skill_save_completed := false
    for _frame in range(300):
        await process_frame
        if bool(learner.learned_combat_skills.get("hoa_cau",false)) \
                and str(skill_screen.get("_feedback")).contains("Đã lưu"):
            skill_save_completed = true
            break
    if not skill_save_completed:
        _fail("Player skill action did not learn and Save Hỏa Cầu")
        return
    for _frame in range(3):
        await process_frame
    var learned_skill_button := ui.find_child("BasicSkillLearn_hoa_cau",true,false) as Button
    var learned_scroll_node: Node = learned_skill_button.get_parent() if learned_skill_button != null else null
    while learned_scroll_node != null and learned_scroll_node != skill_screen \
            and not (learned_scroll_node is ScrollContainer):
        learned_scroll_node = learned_scroll_node.get_parent()
    if learned_skill_button == null or not (learned_scroll_node is ScrollContainer):
        _fail("Saved Hỏa Cầu card was not restored in the school screen")
        return
    var learned_scroll := learned_scroll_node as ScrollContainer
    await _scroll_item_into_view(learned_scroll,learned_skill_button)
    for _frame in range(3):
        await process_frame
    if not learned_scroll.get_global_rect().encloses(learned_skill_button.get_global_rect()):
        _fail("Saved Hỏa Cầu card did not remain visible after the player scroll")
        return
    if not await _capture("00_real_school_skill_learning.png"):
        _fail("Learned P2.5 player screen frame missing")
        return
    ui.call("_open_pve_party_picker")
    ui.set("pve_party_selected_ids",ids)
    ui.call("_populate_pve_party_picker")
    var start := ui.get_node_or_null("PvePartyPickerShade/PvePartyPicker/PvePartyPickerStart") as Button
    if start == null or start.disabled or not await _capture("00_real_party_picker.png"):
        _fail("Actual two-hunter picker unavailable")
        return
    state.runtime_last_wall_unix = int(Time.get_unix_time_from_system())
    state.runtime_unconsumed_wall_seconds = 0.0
    var start_capture: Dictionary = await _start_and_capture_live_cue(start,state,ids,runtime)
    if not bool(start_capture.get("ok",false)):
        _fail(str(start_capture.get("reason","real hunt did not open")))
        return
    ui.set_process(false)
    var encounter := str(start_capture.get("encounter",""))
    var session := start_capture.get("session") as HuntingPveRunV2
    var view := start_capture.get("view") as PveSectWorldViewV1
    if session == null or view == null or not view.is_visible_in_tree():
        _fail("Real hunting map did not open")
        return
    var loaded_actor: Dictionary = session.battle.actors.get(str(ids[0]),{})
    if not loaded_actor.get("skill_loadout",[]).has("hoa_cau"):
        _fail("A learned player skill was not carried into the authoritative hunt loadout")
        return
    var combat_command_selection_synced := bool(start_capture.get("combat_command_selection_synced",false))
    if not combat_command_selection_synced:
        _fail("Selecting the real combat HUD disciple did not enable its live map commands")
        return
    var selected: Array[String] = view.selected_actor_ids.duplicate()
    if selected != [str(ids[0])]:
        _fail("The real combat HUD row selected a different hunter for map commands")
        return
    view.camera_zoom = PveSectWorldViewV1.MAX_ZOOM
    view._clamp_camera()
    await ui.call("_on_p0_hunt_policy_ordered",selected,"auto")
    view.camera_zoom = PveSectWorldViewV1.MAX_ZOOM
    view._clamp_camera()
    var observed_hit := false
    var observed_cast := bool(start_capture.get("observed_cast",false))
    var skill_cast_receipts: Dictionary = start_capture.get("skill_cast_receipts",{}).duplicate()
    var party_actor_ids: Array[String] = []
    for party_member in ids:
        party_actor_ids.append(str(party_member))
    var captured_skill_cast := bool(start_capture.get("captured_skill_cast",false))
    var p2_vfx_cues_seen := int(start_capture.get("p2_vfx_cues_seen",0))
    var p2_vfx_contact_cues_seen := int(start_capture.get("p2_vfx_contact_cues_seen",0))
    var p2_vfx_contact_sequence_frames := int(start_capture.get("p2_vfx_contact_sequence_frames",0))
    var skill_cast_target_present := bool(start_capture.get("skill_cast_target_present",false))
    var p2_vfx_renderer_present := bool(start_capture.get("p2_vfx_renderer_present",false))
    var p2_vfx_encounter := str(start_capture.get("p2_vfx_encounter",""))
    var skill_cast_capture_frame := str(start_capture.get("skill_cast_capture_frame",""))
    var world_renderer := view.get("world") as SectIsometricWorldV1
    var spell_renderer: Object = world_renderer.get("pve_v9_p2_spell_vfx") if world_renderer != null else null
    var initial_battle: MapBattleV2 = view.battle if view.battle != null else session.battle
    for event in initial_battle.events:
        if str(event.get("type","")) == "skill_cast" \
                and str(event.get("skill_id","")) == "hoa_cau" \
                and str(event.get("caster","")) in [str(ids[0]),str(ids[1])]:
            var receipt_id := str(event.get("event_id",""))
            if not receipt_id.is_empty():
                skill_cast_receipts[receipt_id] = true
                observed_cast = true
                skill_cast_target_present = initial_battle.actors.has(str(event.get("target","")))
    var opening_skill_cast_cue := bool(start_capture.get("opening_skill_cast_cue",false))
    if spell_renderer != null:
        p2_vfx_renderer_present = true
        p2_vfx_encounter = str(spell_renderer.get("_encounter"))
        p2_vfx_contact_cues_seen = maxi(p2_vfx_contact_cues_seen,
            _matching_skill_hit_cue_count(spell_renderer,skill_cast_receipts))
    var hit_receipts := {}
    var hunter_hits := {}
    var damage_summary := {"monster_hits":0,"monster_damage":0.0,"monster_max_hit":0.0,
        "disciple_hits":0,"disciple_damage":0.0,"disciple_max_hit":0.0}
    var monster_examples: Dictionary = {}
    var closest_monster_pair := INF
    var crowded_monster_pair_samples := 0
    var monster_pair_samples := 0
    var captured_hit := false
    var elapsed_ticks := 0
    var contact_sequence_attempted := p2_vfx_contact_sequence_frames > 0
    var gs01_frames := 0
    var gs01_receipts: Array = []
    for tick in range(45):
        var wall_target := int(state.runtime_last_wall_unix)+1
        var step := runtime.poll(wall_target)
        var drains := 0
        while true:
            if not bool(step.get("ok",false)):
                _fail("Runtime poll rejected: "+str(step))
                return
            if bool(step.get("barrier",false)):
                var save: Dictionary = await runtime.owner.saves.wait_for_async_save(self)
                if not bool(save.get("ok",false)) or bool(save.get("pending",false)):
                    _fail("Runtime save barrier failed")
                    return
            if not bool(step.get("backlog_pending",false)):
                break
            drains += 1
            if drains > 64:
                _fail("Runtime backlog did not drain")
                return
            step = runtime.poll(wall_target)
        # Use the same cache-or-restore path as the shipped hunt panel. Runtime
        # Save may evict the in-memory session; reading the cache directly here
        # would end the review before the next actual skill cooldown expires.
        var restored: Dictionary = ui.call("_active_multicamp_session",encounter)
        if not bool(restored.get("ok",false)):
            if HuntingPveRunV2.active_multicamp_id(state).is_empty():
                break # The real party ended; capture its actual result screen.
            _fail("Real hunt session could not resume after its Save barrier: "+str(restored))
            return
        session = restored.get("session") as HuntingPveRunV2
        if session == null or session.battle == null:
            break
        elapsed_ticks = tick+1
        var battle := session.battle
        if spell_renderer != null:
            p2_vfx_renderer_present = true
            p2_vfx_encounter = str(spell_renderer.get("_encounter"))
        ui.call("_refresh_multicamp_hunt_panel")
        # Observe real paid receipt reveal only; zero drops is valid evidence of no capture.
        # Existing fixed-fps movie includes the full animated frames; no synthetic rewards.
        var loot_feed := ui.find_child("GS01LootFeed",true,false) as Control
        if gs01_frames == 0 and loot_feed != null and int(loot_feed.get("queued_rows")) > 0 and loot_feed.is_visible_in_tree():
            var pending: Array = loot_feed.get("_pending")
            if not pending.is_empty():
                gs01_receipts = Array(pending[0].get("receipts",[])).duplicate()
            else:
                gs01_receipts = Array(loot_feed.get("last_revealed_receipts")).duplicate()
            if not gs01_receipts.is_empty():
                gs01_frames = await _capture_sequence("gs01_paid_loot",18)
        view.focus_living_hunters(0.70)
        battle = view.battle if view.battle != null else session.battle
        view.camera_zoom = PveSectWorldViewV1.MAX_ZOOM
        view._clamp_camera()
        var living_monsters: Array[Vector2] = []
        for actor_id in battle.actors:
            var monster: Dictionary = battle.actors[actor_id]
            if str(monster.get("side","")) == "monster" and float(monster.get("hp",0.0)) > 0.0:
                living_monsters.append(monster.get("position",Vector2.ZERO))
        for i in range(living_monsters.size()):
            for j in range(i+1,living_monsters.size()):
                var gap := living_monsters[i].distance_to(living_monsters[j])
                closest_monster_pair = minf(closest_monster_pair,gap)
                monster_pair_samples += 1
                if gap < 1.25:
                    crowded_monster_pair_samples += 1
        for actor_id in battle.actors:
            var monster: Dictionary = battle.actors[actor_id]
            if str(monster.get("side","")) == "monster":
                var species := str(monster.get("species_id",""))
                if not species.is_empty() and not monster_examples.has(species):
                    monster_examples[species] = {"tier":str(monster.get("tier","")),
                        "max_hp":float(monster.get("max_hp",0.0)),
                        "attack":float(monster.get("stats",{}).get("attack",0.0)),
                        "defense":float(monster.get("stats",{}).get("defense",0.0))}
        for event in battle.events:
            if str(event.get("type","")) == "skill_cast" and str(event.get("caster","")) in [str(ids[0]),str(ids[1])]:
                observed_cast = true
                if str(event.get("skill_id","")) == "hoa_cau":
                    skill_cast_receipts[str(event.get("event_id",""))] = true
                    skill_cast_target_present = battle.actors.has(str(event.get("target","")))
            if str(event.get("type","")) == "hit" and float(event.get("damage",0.0)) > 0.0:
                var receipt := str(event.get("event_id",""))
                if not receipt.is_empty():
                    if not hit_receipts.has(receipt):
                        var attacker: Dictionary = battle.actors.get(str(event.get("attacker","")),{})
                        var side := str(attacker.get("side",""))
                        if side in ["monster","disciple"]:
                            var damage := float(event.get("damage",0.0))
                            damage_summary[side+"_hits"] = int(damage_summary[side+"_hits"])+1
                            damage_summary[side+"_damage"] = float(damage_summary[side+"_damage"])+damage
                            damage_summary[side+"_max_hit"] = maxf(float(damage_summary[side+"_max_hit"]),damage)
                    hit_receipts[receipt] = true
                observed_hit = true
                if str(event.get("attacker","")) in party_actor_ids and not receipt.is_empty():
                    hunter_hits[receipt] = true
        p2_vfx_cues_seen = maxi(p2_vfx_cues_seen,
            _matching_skill_cue_count(spell_renderer,skill_cast_receipts))
        var current_contact_cues := _matching_skill_hit_cue_count(spell_renderer,skill_cast_receipts)
        p2_vfx_contact_cues_seen = maxi(p2_vfx_contact_cues_seen,current_contact_cues)
        if current_contact_cues > 0 and not contact_sequence_attempted:
            contact_sequence_attempted = true
            p2_vfx_contact_sequence_frames = await _capture_sequence("p2_contact",24)
        if not captured_skill_cast and skill_cast_receipts.size() > 0:
            p2_vfx_cues_seen = maxi(p2_vfx_cues_seen,
                _matching_skill_cue_count(spell_renderer,skill_cast_receipts))
            p2_vfx_contact_cues_seen = maxi(p2_vfx_contact_cues_seen,
                _matching_skill_hit_cue_count(spell_renderer,skill_cast_receipts))
            if p2_vfx_cues_seen > 0:
                captured_skill_cast = await _capture("02_live_skill_cast.png")
                if captured_skill_cast:
                    skill_cast_capture_frame = "02_live_skill_cast.png"
            for _frame in range(2):
                await process_frame
                p2_vfx_cues_seen = maxi(p2_vfx_cues_seen,
                    _matching_skill_cue_count(spell_renderer,skill_cast_receipts))
                p2_vfx_contact_cues_seen = maxi(p2_vfx_contact_cues_seen,
                    _matching_skill_hit_cue_count(spell_renderer,skill_cast_receipts))
        for _frame in range(24):
            await process_frame
        if observed_hit and not captured_hit:
            captured_hit = await _capture("03_live_positive_hit.png")
        # Capture the actual evolving fight, not just the first burst of
        # receipts. Never invent hits or keep a defeated battle advancing.
        if battle._count_alive("disciple") <= 0:
            break
        if elapsed_ticks >= 30 and hunter_hits.size() >= 4:
            break
    var final_frame := await _capture("04_live_world_end.png")
    # Art-only review camera: real rendered viewport after organic combat.
    if OS.get_environment("TMB_PVE_LAYOUT_REVIEW")=="1" and world_renderer != null:
        view.set_process(false)
        world_renderer.camera.position=SectIsometricWorldV1.project(Vector2(95.5,95.5))
        world_renderer.camera.zoom=Vector2.ONE*0.115
        world_renderer.call("_update_chunks")
        world_renderer.queue_redraw()
        for _frame in range(3):
            await process_frame
            await RenderingServer.frame_post_draw
        var overview := world_renderer.get_viewport().get_texture().get_image()
        if overview != null:
            overview.save_png(out.path_join("05_actual_full_map.png"))
        var layout_views: Array[Vector2]=[Vector2(58,24),Vector2(134,24),Vector2(58,120),Vector2(134,168),Vector2(111,69)]
        for i in range(layout_views.size()):
            world_renderer.set_pve_camera(layout_views[i],0.55)
            world_renderer.queue_redraw()
            for _frame in range(2):
                await process_frame
                await RenderingServer.frame_post_draw
            var frame := world_renderer.get_viewport().get_texture().get_image()
            if frame != null:
                frame.save_png(out.path_join("06_region_%02d.png" % i))

    if OS.get_environment("TMB_PVE_ATLAS_REVIEW")=="1" and world_renderer!=null:
        var atlas_receipt:=world_renderer.pve_world_atlas_receipt()
        var file_atlas:=FileAccess.open(out.path_join("world_atlas_receipt.json"),FileAccess.WRITE)
        if file_atlas!=null:
            file_atlas.store_string(JSON.stringify(atlas_receipt,"  "))
            file_atlas.close()
        print("PVE_WORLD_ATLAS_CAPTURE "+JSON.stringify(atlas_receipt))
        var delivery_active:=bool(atlas_receipt.get("r01_delivery_active",false))
        if OS.get_environment("TMB_SIX_MAP_REVIEW")=="1" and not delivery_active:
            _fail("R01 pre-baked delivery not consumed by actual live PvE")
            return
        if int(atlas_receipt["pages"])!=(11 if delivery_active else 4) or int(atlas_receipt["regions"])!=(50 if delivery_active else 43) or (atlas_receipt["drawn_ids"] as Array).size()<15:
            _fail("World atlas was not actually consumed")
            return
    var pvo03_pair_ready := PveASCharFrameRendererV1.pvo03_pair_ready()
    var pvo03_art_draws := PveASCharFrameRendererV1.pvo03_draw_receipts()
    var report := {
        "gs01_observed_paid_receipts":gs01_receipts,"gs01_native_frames":gs01_frames,
        "gs01_status":"OBSERVED" if gs01_frames > 0 else "NO_PAID_REVEAL_CAPTURED",
        "pvo03_pair_ready":pvo03_pair_ready,"pvo03_actual_draw_receipts":pvo03_art_draws,
        "source_sha":OS.get_environment("GITHUB_SHA"),"new_game":true,
        "real_party_members":ids,"observed_positive_hit":observed_hit,
        "observed_skill_cast":observed_cast,"unique_hit_receipts":hit_receipts.size(),
        "learned_skill":"hoa_cau","learned_skill_saved":skill_save_completed,
        "learned_skill_loadout":loaded_actor.get("skill_loadout",[]),
        "skill_cast_receipts":skill_cast_receipts.size(),
        "captured_skill_cast":captured_skill_cast,"p2_vfx_cues_seen":p2_vfx_cues_seen,
        "p2_vfx_contact_cues_seen":p2_vfx_contact_cues_seen,
        "p2_vfx_contact_sequence_frames":p2_vfx_contact_sequence_frames,
        "skill_cast_capture_frame":skill_cast_capture_frame,
        "native_p2_vfx_cue_observed":p2_vfx_cues_seen > 0,
        "native_p2_vfx_contact_cue_observed":p2_vfx_contact_cues_seen > 0,
        "native_p2_vfx_contact_sequence_captured":p2_vfx_contact_sequence_frames >= 8,
        "skill_cast_target_present":skill_cast_target_present,
        "p2_vfx_renderer_present":p2_vfx_renderer_present,"p2_vfx_encounter":p2_vfx_encounter,
        "combat_command_selection_synced":combat_command_selection_synced,
        "hunter_hit_receipts":hunter_hits.size(),"damage_summary":damage_summary,
        "observed_monster_stats":monster_examples,
        "monster_spacing":{"closest_cells":closest_monster_pair if not is_inf(closest_monster_pair) else -1.0,
            "crowded_pair_samples":crowded_monster_pair_samples,"total_pair_samples":monster_pair_samples},
        "simulated_wall_ticks":elapsed_ticks,"forced_damage":false,"forced_feature_gates":false,
        "natural_entry_zoom":float(start_capture.get("natural_entry_zoom",-1.0)),
        "camera_zoom":view.camera_zoom,"camera_max_zoom":PveSectWorldViewV1.MAX_ZOOM,
        "capture_kind":"actual_OneGame_scene_virtual_display_max_native_zoom"
    }
    var file := FileAccess.open(out.path_join("pve_capture_report.json"),FileAccess.WRITE)
    if file != null:
        file.store_string(JSON.stringify(report,"  "))
        file.close()
    print("ONEGAME_PVE_CAPTURE "+JSON.stringify(report))
    _cleanup()
    quit(0 if observed_hit and not hunter_hits.is_empty() and captured_hit and final_frame \
        and skill_cast_receipts.size() > 0 and captured_skill_cast and p2_vfx_cues_seen > 0
        and pvo03_pair_ready and not pvo03_art_draws.is_empty() else 1)

func _scroll_item_into_view(scroll: ScrollContainer,control: Control) -> void:
    # New/refresh-built VBox cards receive their final minimum sizes and
    # scroll range on deferred layout. Use Godot's real scroll API only after
    # layout, and keep the original full-rectangle visibility gate.
    await process_frame
    await process_frame
    for _attempt in range(12):
        if scroll.get_global_rect().encloses(control.get_global_rect()):
            return
        scroll.ensure_control_visible(control)
        await process_frame
        await process_frame
    var bar := scroll.get_v_scroll_bar()
    print("PVO03_SCROLL_VISIBILITY view=",scroll.get_global_rect()," item=",control.get_global_rect(),
        " vertical=",scroll.scroll_vertical," max=",bar.max_value," page=",bar.page)

func _start_and_capture_live_cue(start_button: Button,state: SimulationState,
        ids: Array,runtime: LiveGameRuntimeV2) -> Dictionary:
    var encounter := ""
    var session: HuntingPveRunV2 = null
    var view: PveSectWorldViewV1 = null
    var renderer: Object = null
    var receipts: Dictionary = {}
    var observed_cast := false
    var target_present := false
    var cues_seen := 0
    var contact_cues_seen := 0
    var contact_sequence_frames := 0
    var contact_sequence_attempted := false
    var captured := false
    var capture_frame := ""
    var opening_cue := false
    var entry_frame_captured := false
    var natural_entry_zoom := -1.0
    var renderer_present := false
    var renderer_encounter := ""
    var action_complete := false
    var action_complete_frame := -1
    var hud_selection_requested := false
    var command_selection_synced := false
    var picker_shade := ui.get_node_or_null("PvePartyPickerShade") as Control
    var hunt_panel := ui.get("b3_hunt_panel") as Control
    start_button.pressed.emit()
    for frame in range(900):
        await process_frame
        encounter = HuntingPveRunV2.active_multicamp_id(state)
        if not encounter.is_empty():
            session = runtime.owner.get_active_multicamp_session(encounter)
            view = ui.get("b3_pve_world_view") as PveSectWorldViewV1
            if view != null and view.is_visible_in_tree() and not hud_selection_requested:
                var combat_hud := ui.get("v63_combat_hud") as V63CombatHudV1
                var row_ids: Array = combat_hud.get("_party_row_actor_ids") if combat_hud != null else []
                var rows: Array = combat_hud.get("_party_rows") if combat_hud != null else []
                var row_index := row_ids.find(str(ids[0]))
                if row_index >= 0 and row_index < rows.size():
                    var row := rows[row_index] as Button
                    if row != null and row.is_visible_in_tree():
                        row.pressed.emit()
                        hud_selection_requested = true
                        var auto_button := view.get("_hunt_auto_button") as Button
                        var hold_button := view.get("_hunt_hold_button") as Button
                        command_selection_synced = view.selected_actor_ids == [str(ids[0])] \
                            and view.world.pve_selected_actor_ids.has(str(ids[0])) \
                            and auto_button != null and hold_button != null \
                            and not auto_button.disabled and not hold_button.disabled
            var world_renderer := view.get("world") as SectIsometricWorldV1 if view != null else null
            renderer = world_renderer.get("pve_v9_p2_spell_vfx") if world_renderer != null else null
            var observed_battle: MapBattleV2 = view.battle if view != null else null
            if session != null and observed_battle != null and renderer != null:
                renderer_present = true
                renderer_encounter = str(renderer.get("_encounter"))
                for event in observed_battle.events:
                    if str(event.get("type","")) != "skill_cast" \
                            or str(event.get("skill_id","")) != "hoa_cau" \
                            or str(event.get("caster","")) not in [str(ids[0]),str(ids[1])]:
                        continue
                    var receipt_id := str(event.get("event_id",""))
                    if receipt_id.is_empty():
                        continue
                    receipts[receipt_id] = true
                    observed_cast = true
                    target_present = observed_battle.actors.has(str(event.get("target","")))
                cues_seen = maxi(cues_seen,_matching_skill_cue_count(renderer,receipts))
                var current_contact_cues := _matching_skill_hit_cue_count(renderer,receipts)
                contact_cues_seen = maxi(contact_cues_seen,current_contact_cues)
                if current_contact_cues > 0 and not contact_sequence_attempted:
                    contact_sequence_attempted = true
                    contact_sequence_frames = await _capture_sequence("p2_contact",24)
                if cues_seen > 0 and not captured:
                    var cue_frame := "01_live_world_entry.png" if not entry_frame_captured else "02_live_skill_cast.png"
                    captured = await _capture(cue_frame)
                    if captured:
                        capture_frame = cue_frame
                        opening_cue = cue_frame == "01_live_world_entry.png"
                        entry_frame_captured = true
            if view != null and view.is_visible_in_tree() and natural_entry_zoom < 0.0 and observed_battle != null:
                natural_entry_zoom = view.camera_zoom
                await _capture("01_natural_entry_zoom.png")
            if view != null and view.is_visible_in_tree() and not entry_frame_captured:
                entry_frame_captured = await _capture("01_live_world_entry.png")
            if view != null and view.is_visible_in_tree() and picker_shade != null \
                    and not picker_shade.visible and hunt_panel != null and hunt_panel.visible \
                    and not runtime.owner.runtime_write_blocked:
                if not action_complete:
                    action_complete = true
                    action_complete_frame = frame
                elif captured or frame-action_complete_frame >= 90:
                    break
    if encounter.is_empty() or session == null or view == null or not view.is_visible_in_tree():
        return {"ok":false,"reason":"Real hunting map did not open through the player start button"}
    if not entry_frame_captured:
        entry_frame_captured = await _capture("01_live_world_entry.png")
    if not entry_frame_captured:
        return {"ok":false,"reason":"World entry frame missing"}
    if not hud_selection_requested or not command_selection_synced:
        return {"ok":false,"reason":"Combat HUD selection did not sync to enabled live map commands"}
    return {"ok":true,"encounter":encounter,"session":session,"view":view,
        "observed_cast":observed_cast,"skill_cast_receipts":receipts,
        "skill_cast_target_present":target_present,"p2_vfx_cues_seen":cues_seen,
        "p2_vfx_contact_cues_seen":contact_cues_seen,
        "p2_vfx_contact_sequence_frames":contact_sequence_frames,
        "captured_skill_cast":captured,"skill_cast_capture_frame":capture_frame,
        "opening_skill_cast_cue":opening_cue,"natural_entry_zoom":natural_entry_zoom,"p2_vfx_renderer_present":renderer_present,
        "p2_vfx_encounter":renderer_encounter,
        "combat_command_selection_synced":command_selection_synced}

func _matching_skill_cue_count(renderer: Object,cast_receipts: Dictionary) -> int:
    if renderer == null:
        return 0
    var cues: Dictionary = renderer.get("_cues")
    var count := 0
    for raw_cast_id in cues:
        var cue: Dictionary = cues[raw_cast_id]
        if str(cue.get("skill","")) == "hoa_cau" \
                and cast_receipts.has(str(raw_cast_id)+"/skill_cast"):
            count += 1
    return count

func _matching_skill_hit_cue_count(renderer: Object,cast_receipts: Dictionary) -> int:
    if renderer == null:
        return 0
    var cues: Dictionary = renderer.get("_cues")
    var count := 0
    for raw_cast_id in cues:
        var cue: Dictionary = cues[raw_cast_id]
        if str(cue.get("skill","")) == "hoa_cau" \
                and cast_receipts.has(str(raw_cast_id)+"/skill_cast") \
                and bool(cue.get("hit",false)):
            count += 1
    return count
