extends RefCounted
## Read-only non-combat Imperial UI02 binding. No Save, clock, job, reward or
## combat authority. Facility-frame overlays are UI indicators, not anvil sockets.
const SKIN = preload("res://src/presentation/uiux/imperial_ui02_skin.gd")
var _baseline: Dictionary = {}
var _state_id := 0
var _last_tick := -1
var _panel_site := ""

func site_for(state: SimulationState, destination: StringName, selected: BuildingState) -> BuildingState:
    if state == null:
        return null
    if destination == SectMapPresentation.DEST_FORGE:
        return BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    return selected

func _metrics(site: BuildingState) -> Dictionary:
    return {"level":site.level,"upgrades":int(site.metrics.get("upgrade_completions",0)),
        "batches":int(site.metrics.get("production_batches",0)),
        "units":int(site.metrics.get("units_produced",0)),
        "milestones":site.unlocked_milestones.duplicate()}

func observe(state: SimulationState) -> Dictionary:
    var events: Dictionary = {}
    if state == null:
        _baseline.clear()
        _state_id = 0
        _last_tick = -1
        return events
    var identity := state.get_instance_id()
    if identity != _state_id or state.tick < _last_tick:
        _baseline.clear()
    _state_id = identity
    _last_tick = state.tick
    var next: Dictionary = {}
    for raw in state.buildings.values():
        var site := raw as BuildingState
        if site == null:
            continue
        var key := str(site.id)
        var current := _metrics(site)
        next[key] = current
        if not _baseline.has(key):
            continue # first observation/cold load/new site cannot replay history
        var previous: Dictionary = _baseline[key]
        var modes: Array[String] = []
        # _deposit_resources advances both counters only after accepted output.
        if site.building_type == BuildingSystem.TYPE_ALCHEMY_HALL and state.sect.p3_7_resources_enabled and int(current["batches"]) > int(previous["batches"]) and int(current["units"]) > int(previous["units"]):
            modes.append("pill_completion")
        # Both BuildingSystem and R24EarnedGear advance after actual level-up.
        if int(current["upgrades"]) > int(previous["upgrades"]) and int(current["level"]) > int(previous["level"]):
            modes.append("upgrade")
            for milestone in current["milestones"]:
                if not previous["milestones"].has(milestone):
                    modes.append("achievement") # existing building milestone, no new reward
                    break
        if not modes.is_empty():
            events[key] = modes
    _baseline = next
    return events

func _available_worker(state: SimulationState, id: String) -> bool:
    var actor: DiscipleState = state.disciples.get(StringName(id))
    return actor != null and actor.hp > 0.0 and actor.injury_level == 0 and actor.region_id == &"sect" and actor.active_pve_encounter_id.is_empty()

func forge_active(state: SimulationState, site: BuildingState) -> bool:
    if state == null or site == null or site.building_type != BuildingSystem.TYPE_R24_FORGE or site.status != BuildingSystem.STATUS_ACTIVE:
        return false
    var settled: Dictionary = site.production_state.get("settled_jobs",{})
    for raw in site.production_state.get("jobs",[]):
        if not raw is Dictionary:
            continue
        var job: Dictionary = raw
        var id := str(job.get("job_id",""))
        var kind := str(job.get("kind",""))
        # Metalworking only, not research/learning/formation/queued completion.
        if kind not in ["craft","enhance","enhance_crystal","enhance_ward","inscribe"] or id.is_empty() or settled.has(id) or state.sect.economy_a_receipts.has("wage:"+id):
            continue
        if not str(job.get("blocked_reason","")).is_empty() or int(job.get("started_tick",state.tick+1)) > state.tick or int(job.get("finish_tick",state.tick)) <= state.tick:
            continue
        if int(job.get("r24_wage_cents",-1)) >= 0 and not state.sect.economy_a_enabled:
            continue
        if not _available_worker(state,str(job.get("worker_id",""))):
            continue
        var mentor := str(job.get("mentor_id",""))
        if mentor.is_empty() or _available_worker(state,mentor):
            return true
    return false

func formation_active(state: SimulationState, site: BuildingState) -> bool:
    if state == null or site == null or site.status != BuildingSystem.STATUS_ACTIVE:
        return false
    var forge := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if forge == null:
        return false
    var installs: Dictionary = forge.production_state.get("life_formations",{})
    for raw_key in installs:
        var record: Dictionary = installs[raw_key]
        if str(record.get("target_site","")) != str(site.id):
            continue
        var track := R24EarnedGear.life_formation_record_track(str(raw_key))
        var job_id := str(record.get("job_id",""))
        for id in record.get("beneficiaries",[]):
            var actor: DiscipleState = state.disciples.get(StringName(str(id)))
            if actor == null:
                continue
            # Existing source check verifies terminal setup + paid delivery,
            # exact target/beneficiaries and expiry, never a pending setup.
            if track in ["cultivation","body"]:
                var training := R24EarnedGear.life_formation_training_source(state,actor,track)
                if str(training.get("source_id","")) == "r24/life-formation/"+job_id:
                    return true
            else:
                var profession := R24EarnedGear.life_formation_profession_source(state,actor,track,str(site.id),state.tick)
                if not profession.is_empty() and str(profession.get("job_id","")) == job_id:
                    return true
    return false

func _stage(panel: Control) -> Control:
    return panel.get_node_or_null("BuildingOperationArtFrame/BuildingOperationArt") as Control if panel != null else null

func _loop(stage: Control, key: String, mode: String, active: bool, at: Vector2, extent: Vector2) -> void:
    if not active and stage.get_node_or_null(key) == null:
        return
    var fx := SKIN.fx_node(stage,key,at,extent)
    fx.visible = active
    fx.call("set_context",mode,active)

func sync_panel(panel: Control, state: SimulationState, site: BuildingState) -> void:
    var stage := _stage(panel)
    if stage == null:
        return
    var key := str(site.id) if site != null else ""
    var changed := key != _panel_site
    _panel_site = key
    _loop(stage,"ImperialUI02ForgeJob","forge",forge_active(state,site),
        Vector2(maxf(0,stage.size.x-90),maxf(0,stage.size.y-90)),Vector2(84,84))
    _loop(stage,"ImperialUI02LifeFormation","formation",formation_active(state,site),
        Vector2(8,maxf(0,stage.size.y-104)),Vector2(96,96))
    for mode in ["pill_completion","upgrade","achievement"]:
        var fx := stage.get_node_or_null("ImperialReceipt_"+mode) as Control
        if fx == null:
            continue
        if changed:
            fx.set("burst_time",0.0)
            fx.set("burst_mode","")
            fx.set_process(false)
            fx.queue_redraw()
        # Facility artwork refresh hides siblings; restore only in-flight receipt.
        fx.visible = not changed and float(fx.get("burst_time")) > 0.0

func play_receipts(panel: Control, site: BuildingState, events: Dictionary) -> void:
    var stage := _stage(panel)
    if stage == null or site == null or not panel.is_visible_in_tree() or _panel_site != str(site.id):
        return
    for raw in events.get(str(site.id),[]):
        var mode := str(raw)
        var at := Vector2(maxf(0,stage.size.x-100),8)
        if mode == "pill_completion":
            at = Vector2(maxf(0,stage.size.x-100),maxf(0,stage.size.y-100))
        elif mode == "achievement":
            at = Vector2(8,8)
        var fx := SKIN.fx_node(stage,"ImperialReceipt_"+mode,at,Vector2(92,92))
        fx.show()
        fx.call("play",mode)

func clear_panel(panel: Control) -> void:
    var stage := _stage(panel)
    _panel_site = ""
    if stage == null:
        return
    for key in ["ImperialUI02ForgeJob","ImperialUI02LifeFormation","ImperialReceipt_pill_completion","ImperialReceipt_upgrade","ImperialReceipt_achievement"]:
        var fx := stage.get_node_or_null(key) as Control
        if fx == null:
            continue
        fx.set("burst_time",0.0)
        fx.set("burst_mode","")
        fx.call("set_context","",false)
        fx.set_process(false)
        fx.hide()
        fx.queue_redraw()
