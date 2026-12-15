extends RefCounted
## AT13 MAP01 presentation-only resolver. Never writes simulation, receipts or Save.
## Indoor jobs use existing workshop door staging; no new physical worksite.
const FOLDERS := {"mining":"01_khai_khoang", "forestry":"02_linh_lam", "herbalism":"03_linh_thuc", "alchemy":"04_luyen_dan", "forging":"05_luyen_khi", "talisman":"06_che_phu", "artifact":"07_luyen_phap_bao", "formation":"08_tran_phap"}
const FIELD_MOTION := preload("res://src/presentation/uiux/field_work_motion.gd")
const RESOURCE_ACTION := {"mining":&"WORK_MINING", "forestry":&"WORK_FORESTRY", "herbalism":&"WORK_HERBALISM"}
const RESOURCE_TYPE := {"mining":BuildingSystem.TYPE_MINE, "forestry":BuildingSystem.TYPE_LINH_FOREST, "herbalism":BuildingSystem.TYPE_SPIRIT_FIELD}

static func ready_worker(worker: DiscipleState) -> bool:
    return worker != null and worker.hp > 0.0 and worker.injury_level == 0 and worker.region_id == &"sect" and worker.active_pve_encounter_id.is_empty() and worker.current_action not in [&"REST", &"HEAL"]

static func row(kind: String, mode: String, building_id: String, outside: bool, cargo: bool = false) -> Dictionary:
    var dest := "mine" if kind == "mining" else ("linh_forest" if kind == "forestry" else ("spirit_field" if kind == "herbalism" else ("alchemy_hall" if kind == "alchemy" else ("cultivation" if kind == "formation" else "forge"))))
    return {"job":FOLDERS[kind],"profession":kind,"mode":mode,"building_id":building_id,"outdoor":outside,"cargo":cargo,"destination":dest}

# Presentation-only indoor policy. Explicit open-roof inspection overrides
# indoor work for the accepted Field V9 / Forge B2 bound actors only.
static func map_actor_indoor(action: StringName,job: Dictionary,destination: StringName,assigned: bool,field_inside: bool=false,field_open: bool=false,forge_bound: bool=false,forge_open: bool=false) -> bool:
    if field_inside:
        return not field_open
    if forge_bound:
        return not forge_open
    if str(job.get("mode",""))=="work" and not bool(job.get("outdoor",false)):
        return true
    if action in [&"REST",&"HEAL",&"CULTIVATE",&"TRAIN_BODY",&"BREAKTHROUGH",&"STUDY"]:
        return true
    return assigned and destination in [&"forge",&"alchemy_hall",&"cultivation"] and (str(action).begins_with("WORK_") or action in [&"HOLD",&"IDLE",&"EVALUATE"])

# Keep the ordinary disciple body. Display existing commodity-specific cargo
# only for a real job owning that exact supported resource.
static func logistics_row(resource_id: String, carrying: bool, destination: String) -> Dictionary:
    var folder := ""
    if carrying:
        match resource_id:
            "thanh_thiet": folder = FOLDERS["mining"]
            "linh_moc": folder = FOLDERS["forestry"]
    return {"job":folder,"profession":"logistics","mode":"carry" if carrying else "move","building_id":"","destination":destination,"outdoor":true,"cargo":carrying and not folder.is_empty(),"cargo_only":true}

static func bind_logistics(state: SimulationState, result: Dictionary) -> void:
    if not state.sect.economy_a_enabled:
        return
    var economy := EconomySystem.new()
    var dispatch := economy.r7_active_dispatch(state)
    var id := str(dispatch.get("job_id",""))
    var worker: DiscipleState = state.disciples.get(StringName(dispatch.get("worker_id","")))
    if not id.is_empty() and ready_worker(worker) and str(worker.active_job_id) == id and not result.has(str(worker.id)):
        if state.tick >= int(dispatch.get("started_tick",state.tick+1)) and state.tick < int(dispatch.get("finish_tick",-1)) and int(dispatch.get("quantity",0)) > 0:
            if not state.sect.economy_a_receipts.has("market:"+id) and not state.sect.economy_a_receipts.has("cancel:"+id) and not state.sect.economy_a_receipts.has("wage:"+id):
                result[str(worker.id)] = logistics_row(str(dispatch.get("resource_id","")),true,"gate")
                result[str(worker.id)]["job_id"] = id
    var expedition := economy.r10_active_expedition(state)
    id = str(expedition.get("job_id",""))
    worker = state.disciples.get(StringName(expedition.get("haul_id","")))
    var gather: DiscipleState = state.disciples.get(StringName(expedition.get("gather_id","")))
    if id.is_empty() or not ready_worker(worker) or not ready_worker(gather) or result.has(str(worker.id)) or str(worker.active_job_id) != id or str(gather.active_job_id) != id:
        return
    if state.sect.economy_a_receipts.has("regional:"+id) or state.sect.economy_a_receipts.has("wage:"+id+":haul") or state.sect.economy_a_receipts.has("wage:"+id+":gather"):
        return
    if state.tick < int(expedition.get("started_tick",state.tick+1)) or state.tick >= int(expedition.get("finish_tick",-1)):
        return
    match str(expedition.get("phase","")):
        "outbound": result[str(worker.id)] = logistics_row("",false,"gate")
        "return": result[str(worker.id)] = logistics_row(str(expedition.get("resource","")),int(expedition.get("cargo",0)) > 0,"warehouse")
        "recall": result[str(worker.id)] = logistics_row("",false,"warehouse")
    if result.has(str(worker.id)):
        result[str(worker.id)]["job_id"] = id

static func live_job(state: SimulationState, site: BuildingState, job: Dictionary) -> bool:
    var id := str(job.get("job_id",""))
    if id.is_empty() or not str(job.get("blocked_reason","")).is_empty():
        return false
    if state.tick < int(job.get("started_tick",state.tick+1)) or state.tick >= int(job.get("finish_tick",-1)):
        return false
    if site.production_state.get("settled_jobs",{}).has(id) or state.sect.economy_a_receipts.has("wage:"+id) or state.sect.economy_a_receipts.has("wage:"+id+":mentor"):
        return false
    var worker: DiscipleState = state.disciples.get(StringName(job.get("worker_id","")))
    if not ready_worker(worker):
        return false
    var mentor_id := StringName(job.get("mentor_id",""))
    return mentor_id == &"" or ready_worker(state.disciples.get(mentor_id))

# Presentation timing only: the same reserved V3 lot travels along the
# existing certified route in the final 30 seconds of its original timer.
const PAID_MINE_HAUL_WINDOW_SECONDS := 30.0

static func paid_mine_haul_seconds(state: SimulationState,job: Dictionary) -> float:
    if state==null or int(job.get("mine_reserved_v3",0))<=0 or not HuntingPveRunV2.active_multicamp_id(state).is_empty():
        return -1.0
    var finish:=int(job.get("mine_finish_tick",-1))
    if state.tick<int(job.get("mine_started_tick",0)) or state.tick>=finish:
        return -1.0
    return float(finish-state.tick)*60.0-clampf(state.runtime_unconsumed_wall_seconds,0.0,59.999)

static func paid_mine_haul_due(state: SimulationState,job: Dictionary) -> bool:
    var seconds:=paid_mine_haul_seconds(state,job)
    return seconds>0.0 and seconds<=PAID_MINE_HAUL_WINDOW_SECONDS

# Actual R24/V3 order kinds. A study is not hammering; a material
# refinement is not a finished equipment craft. Presentation only.
static func forge_activity(kind: String) -> String:
    match kind:
        "research","learn","rare_learn":
            return "study"
        "v3_refine_material":
            return "material"
        "craft","v3_field_tool","enhance_crystal","enhance_ward","inscribe":
            return "craft"
        "enhance","promote","ascend","transfer","reroll","refine":
            return "enhance"
    return ""

static func build_index(state: SimulationState) -> Dictionary:
    var result: Dictionary = {}
    if state == null:
        return result
    var system := BuildingSystem.new()
    for value in state.buildings.values():
        if not (value is BuildingState):
            continue
        var site: BuildingState = value
        if site.status != BuildingSystem.STATUS_ACTIVE:
            continue
        # Inspect actual field plot rows without a mutating normalization
        # helper. A passive phased crop is not an active worker.
        if site.building_type == BuildingSystem.TYPE_SPIRIT_FIELD:
            for raw in site.production_state.get("plots",[]):
                if not raw is Dictionary or str(raw.get("status","")) != "growing":
                    continue
                var phase := str(raw.get("r9_phase",""))
                if phase not in ["","plant","harvest","propagate","v3_project","v3_special_work"] or state.tick < int(raw.get("started_tick",state.tick+1)) or state.tick >= int(raw.get("finish_tick",-1)):
                    continue
                var worker: DiscipleState = state.disciples.get(StringName(raw.get("assigned_worker_id","")))
                var wage_id := str(raw.get("economy_a_wage_job_id",""))
                if not ready_worker(worker) or (not wage_id.is_empty() and state.sect.economy_a_receipts.has("wage:"+wage_id)):
                    continue
                result[str(worker.id)] = row("herbalism","work",str(site.id),true)
                result[str(worker.id)]["job_id"] = wage_id
                var profile:=FIELD_MOTION.profile(raw)
                if not profile.is_empty():
                    result[str(worker.id)]["field_work_profile"]=profile
            continue
        var bucket := "jobs"
        if site.building_type in [BuildingSystem.TYPE_MINE, BuildingSystem.TYPE_LINH_FOREST]:
            bucket = "economy_a_jobs"
        elif site.building_type not in [BuildingSystem.TYPE_ALCHEMY_HALL, BuildingSystem.TYPE_R24_FORGE]:
            continue
        for raw in site.production_state.get(bucket,[]):
            if not (raw is Dictionary) or not live_job(state,site,raw):
                continue
            var kind := ""
            var outside := false
            if site.building_type == BuildingSystem.TYPE_MINE:
                kind = "mining"
                outside = true
            elif site.building_type == BuildingSystem.TYPE_LINH_FOREST:
                kind = "forestry"
                outside = true
            elif site.building_type == BuildingSystem.TYPE_ALCHEMY_HALL:
                kind = "alchemy"
            else:
                match str(raw.get("kind","")):
                    "artifact_craft", "artifact_refine": kind = "artifact"
                    "talisman_craft": kind = "talisman"
                    _:
                        if not forge_activity(str(raw.get("kind",""))).is_empty():
                            kind = "forging"
            if not kind.is_empty():
                result[str(raw.get("worker_id",""))] = row(kind,"work",str(site.id),outside)
                result[str(raw.get("worker_id",""))]["job_id"] = str(raw.get("job_id",""))
                if kind=="forging":
                    var forge_row: Dictionary=result[str(raw.get("worker_id",""))]
                    forge_row["forge_live_job"]=true
                    forge_row["forge_activity"]=forge_activity(str(raw.get("kind","")))
                    forge_row["forge_order_kind"]=str(raw.get("kind",""))
                    forge_row["forge_template_id"]=str(raw.get("template_id",""))
                if kind=="mining":
                    result[str(raw.get("worker_id",""))]["mine_paid_job"]=true
                    result[str(raw.get("worker_id",""))]["resource_id"]=str(raw.get("resource_id",""))
                    var reserved:=int(raw.get("v3_node_reserved",0))
                    if site.instance_index==1 and reserved>0 and reserved==int(raw.get("v3_output_units",0)) and str(raw.get("production_plan_id",""))=="v3:"+str(raw.get("resource_id","")) and not raw.get("labor_contract",{}).is_empty():
                        var paid: Dictionary=result[str(raw.get("worker_id",""))]
                        paid["mine_reserved_v3"]=reserved
                        paid["mine_started_tick"]=int(raw.get("started_tick",0))
                        paid["mine_finish_tick"]=int(raw.get("finish_tick",-1))
    for worker in state.disciples.values():
        if not (worker is DiscipleState) or not ready_worker(worker):
            continue
        var id := str(worker.id)
        # Do not erase an exact paid Field job with legacy cycle presentation.
        if result.has(id) and (not str(result[id].get("field_work_profile","")).is_empty() or bool(result[id].get("mine_paid_job",false)) or bool(result[id].get("forge_live_job",false))):
            continue
        var cycle: Dictionary = worker.work_cycle_state
        var kind := str(cycle.get("profession_id",cycle.get("profession","")))
        if not RESOURCE_ACTION.has(kind) or worker.current_action != RESOURCE_ACTION[kind]:
            continue
        var site = state.buildings.get(StringName(cycle.get("building_id","")))
        if not (site is BuildingState) or site.building_type != RESOURCE_TYPE[kind] or site.status != BuildingSystem.STATUS_ACTIVE:
            continue
        if not system.active_worker_ids(state,site).has(worker.id):
            continue
        match str(cycle.get("phase","")):
            "travel_out": result[id] = row(kind,"move",str(site.id),true)
            "haul_back":
                var carrying := int(cycle.get("carried_units",0)) > 0
                var haul := row(kind,"carry" if carrying else "move","",true,carrying)
                haul["destination"] = "warehouse"
                result[id] = haul
            "mining", "harvesting", "tending": result[id] = row(kind,"work",str(site.id),true)
        if result.has(id) and kind=="mining":
            result[id]["resource_id"]=str(cycle.get("resource_id",str(system.mine_selected_ore(site))))
        if result.has(id) and cycle.has("job_id"):
            result[id]["job_id"] = str(cycle["job_id"])
    # Paid formation mentorship has no persisted spatial worksite. Use existing
    # cultivation entrance as display-only study staging, not a new building.
    if V63LearningSystem.is_enabled(state):
        for learner_id in state.sect.v63_learning_active_jobs:
            var learner: DiscipleState = state.disciples.get(StringName(learner_id))
            if not ready_worker(learner) or learner.current_action != &"STUDY":
                continue
            var study: Dictionary = learner.v63_study_job
            var mentor_id := StringName(study.get("formation_mentor_id",""))
            var mentor: DiscipleState = state.disciples.get(mentor_id)
            if not ready_worker(mentor) or result.has(str(mentor_id)):
                continue
            var job_id := str(study.get("job_id",""))
            if job_id.is_empty() or str(learner.active_job_id) != job_id or str(state.sect.v63_learning_active_jobs[learner_id]) != job_id:
                continue
            if int(study.get("progress_ticks",0)) >= int(study.get("duration_ticks",0)) or int(study.get("duration_ticks",0)) <= 0:
                continue
            if not V63FormationSkillCombatSystem.is_formation_skill(StringName(study.get("technique_id",""))):
                continue
            if int(study.get("formation_wage",0)) <= 0 and study.get("formation_labor",{}).is_empty():
                continue
            result[str(mentor_id)] = row("formation","work","",false)
            result[str(mentor_id)]["job_id"] = job_id
    bind_logistics(state,result)
    return result
