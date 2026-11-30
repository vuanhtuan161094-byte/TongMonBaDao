extends SceneTree

const BOSS_ID := "tmb.boss.thiet_giap_son_vien"
const SKILL_ID := "tmb.skill.bow.liep_anh.active_01.human"

func _init() -> void:
    call_deferred("_run")

func _fail(message: String) -> void:
    push_error("V63_D7_COMBAT_HUD_FAIL: " + message)
    quit(1)

func _run() -> void:
    var state := SimulationState.new()
    var battle := MapBattleV2.new(707707)
    battle.encounter_id = "d7_hud_fixture"
    battle.active = true
    battle.outcome = "active"
    var loadout: Array = [SKILL_ID]
    for index in range(6):
        var id := "d7_hud_%02d" % index
        state.disciples[StringName(id)] = DiscipleState.new({"id":id,"name":"Đội %d" % index})
        battle.actors[id] = {"id":id,"side":"disciple","hp":80.0-float(index),"max_hp":100.0,
            "skill_loadout":["hoa_cau"] if index == 0 else [],
            "skill_ready":{"hoa_cau":2.5} if index == 0 else {},
            "v63_skill_loadout":loadout.duplicate(),"v63_skill_ready":{SKILL_ID:0.0}}
    battle.actors["boss"] = {"id":"boss","side":"monster","hp":700.0,"max_hp":1000.0,
        "v63_boss_id":BOSS_ID,"v63_boss_phase":2,"v63_boss_counter_window":{"until":5.0}}
    battle.events.append({"sequence":1,"type":"telegraph","boss_id":BOSS_ID,"skill_id":"tmb.bossskill.thiet_giap.slam","release_at":2.0})
    var hud := V63CombatHudV1.new()
    root.add_child(hud)
    await process_frame
    hud.set_authority(state,battle,true,"d7_hud_03")
    if str(hud.get("selected_actor_id")) != "d7_hud_03":
        _fail("new battle should inspect the caller's real selected participant")
        return
    var skill_summary := hud.get("_skills") as Label
    if skill_summary == null or skill_summary.text.contains("Hỏa Cầu"):
        _fail("selected participant's own empty skill loadout was not shown")
        return
    hud.set_authority(state,battle,true,"d7_hud_00")
    if str(hud.get("selected_actor_id")) != "d7_hud_03":
        _fail("routine authority refresh overrode the player's current inspected actor")
        return
    if not hud.inspect_actor("d7_hud_00") or str(hud.get("selected_actor_id")) != "d7_hud_00":
        _fail("world selection could not move the combat HUD inspection to that disciple")
        return
    if not skill_summary.text.contains("Kỹ năng · Đội 0") \
            or not skill_summary.text.contains("P2 tự thi triển · Hỏa Cầu · hồi 2.5s"):
        _fail("inspecting a different disciple did not show that actor's learned skill and cooldown")
        return
    var rows := hud.get("_rows") as VBoxContainer
    var boss_name := hud.get("_boss_name") as Label
    var event_label := hud.get("_event") as Label
    var gate_button := hud.get("_gate_button") as Button
    var vfx := hud.get_node_or_null("CombatHudColumn/OriginalCombatVFX")
    if rows == null or rows.get_child_count() != 6:
        _fail("HUD did not render exactly six authoritative party cards")
        return
    var boss_definition := V63HumanSkillCombatSystem.boss_definition(BOSS_ID)
    var expected_boss_name := str(boss_definition.get("name_vi","")).strip_edges()
    if expected_boss_name.is_empty():
        expected_boss_name = str(boss_definition.get("name",boss_definition.get("display_name",""))).strip_edges()
    if boss_name == null or expected_boss_name.is_empty() \
            or boss_name.text != "Boss · "+expected_boss_name or boss_name.text.contains(BOSS_ID):
        _fail("HUD Boss card must display one authored localized name without repeating the raw Boss ID")
        return
    var presenter := B3CareCombatV5Presenter.new()
    presenter.compact_source_a_actor_overlays = true
    if presenter.should_show_combat_actor_name(false,false) \
            or not presenter.should_show_combat_actor_name(true,false) \
            or not presenter.should_show_combat_actor_name(false,true):
        _fail("compact Source A nameplates must retain only the selected actor and Boss")
        return
    presenter.compact_source_a_actor_overlays = false
    if not presenter.should_show_combat_actor_name(false,false):
        _fail("expanded Source A mode must preserve the full authored nameplate list")
        return
    if event_label == null or not event_label.text.contains("BÁO CHIÊU"):
        _fail("HUD did not surface the actual Combat V2 telegraph")
        return
    if skill_summary == null or not skill_summary.text.contains("P2 tự thi triển · Hỏa Cầu · hồi 2.5s") \
            or not skill_summary.text.contains("V6.3 thử nghiệm: bật"):
        _fail("HUD must distinguish the learned P2 cooldown from the V6.3 preview state")
        return
    var gate_changes: Array[bool] = []
    hud.preview_gate_toggled.connect(func(enabled: bool) -> void: gate_changes.append(enabled))
    if gate_button == null or gate_button.text != "V6.3: Bật":
        _fail("HUD did not show the saved skill-preview state accurately")
        return
    gate_button.emit_signal("pressed")
    if gate_button.text != "V6.3: Tắt" or gate_changes != [false]:
        _fail("explicit skill-preview toggle did not update its player-facing label and signal")
        return
    if vfx == null or (vfx as Control).size.y < 52.0 or (vfx as Control).get_parent() != hud.get("_rows").get_parent():
        _fail("original event VFX does not have a visible HUD layout slot")
        return
    if vfx == null or str(vfx.get("_cue_kind")) != "telegraph":
        _fail("original vector VFX did not consume the authoritative telegraph event")
        return
    battle.events.append({"sequence":2,"type":"status_applied","status":"burn",
        "skill_id":"hoa_cau","target":"boss"})
    hud.set_authority(state,battle,true)
    if not event_label.text.contains("HIỆU ỨNG · Thiêu đốt → "+expected_boss_name) \
            or event_label.text.contains("boss") or event_label.text.contains("burn"):
        _fail("combat HUD must translate status and resolve authored target names")
        return
    print("V63 D7 COMBAT HUD PASS: six party cards, localized Boss label, compact nameplates, phase/HP/counter, real telegraph and original event VFX")
    presenter.free()
    hud.queue_free()
    await process_frame
    quit(0)
