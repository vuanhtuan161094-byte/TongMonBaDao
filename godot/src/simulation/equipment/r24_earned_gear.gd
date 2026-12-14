class_name R24EarnedGear
extends RefCounted

const DATA := "res://data/equipment/r24_earned_gear.json"
const MAX_ENHANCEMENT := 25
const EnhancementV2 := preload("res://src/simulation/equipment/r24_enhancement_v2.gd")
static var _catalog: Dictionary = {}
static var _sets_loaded: bool = false
static var _set_catalog: Dictionary = {}
static var _set_templates: Dictionary = {}
static var _affix_catalog: Dictionary = {}
static var _affix_loaded := false
static var _rare_routes: Dictionary = {}
static var _chanvan_catalog: Dictionary = {}
static var _artifact_catalog: Dictionary = {}

static func chanvan_catalogue() -> Dictionary:
    if _chanvan_catalog.is_empty():
        var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/equipment/r24_chanvan.json"))
        if parsed is Dictionary:
            _chanvan_catalog = parsed
    return _chanvan_catalog

static func valid_chanvan(item: Dictionary, row: Dictionary, grade: int) -> bool:
    var imprint := str(item.get("r24_chanvan",""))
    if imprint.is_empty():
        return true
    var variant: Dictionary = chanvan_catalogue().get(imprint,{})
    return grade == (6 if current_quality(item) else 12) and not variant.is_empty() and str(variant.get("slot","")) == str(row["slot"]) and int(variant.get("realm",0)) == int(row["realm"]) and not str(item.get("r24_chanvan_job","")).is_empty()

# The combat actor owns ICD state, persisted by existing battle snapshots.
# Read without consuming; consume only when the eligible event commits.
static func ready_chanvan(actor: Dictionary, group: String, now: float) -> Dictionary:
    for entry in actor.get("r24_context_effects",[]):
        if not entry is Dictionary or str(entry.get("channel","")) != "chanvan" or str(entry.get("group","")) != group:
            continue
        var id := str(entry.get("source_id",""))
        if not id.is_empty() and now >= float(actor.get("r24_chanvan_ready",{}).get(id,-1.0)):
            return entry
    return {}

static func commit_chanvan(actor: Dictionary, entry: Dictionary, now: float) -> void:
    if entry.is_empty():
        return
    var ready: Dictionary = actor.get("r24_chanvan_ready",{})
    ready[str(entry["source_id"])] = now+float(entry["icd"])
    actor["r24_chanvan_ready"] = ready

static func artifact_catalogue() -> Dictionary:
    if _artifact_catalog.is_empty():
        var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/equipment/r24_artifacts.json"))
        if parsed is Dictionary:
            _artifact_catalog = parsed
    return _artifact_catalog

static func artifact_valid(item: Dictionary) -> bool:
    var row: Dictionary = artifact_catalogue().get(str(item.get("variant","")),{})
    var grade := int(item.get("craft_grade",1))
    return grade in [1,2,3] and float(item.get("craft_grade",1)) == float(grade) and not row.is_empty() and not str(item.get("craft_job","")).is_empty() and not str(item.get("id","")).is_empty() and int(item.get("level",0)) in [0,1,2,3,4,5] and int(item.get("slot",-1)) in [-1,0,1] and (str(item.get("owner_id","")).is_empty() == (int(item.get("slot",-1)) == -1))

static func artifact_magnitude(item: Dictionary) -> float:
    if not artifact_valid(item):
        return 0.0
    var level := int(item.get("level",0))
    var row: Dictionary = artifact_catalogue()[str(item["variant"])]
    var refinement := 1.0 if level == 0 else float(row["refinement_levels"][level-1]["magnitude_factor"])
    # Prospective basic craft grades reuse the authored +4/+8% refinement
    # increments, not a second damage formula. Historical items default Q1.
    var grade := int(item.get("craft_grade",1))
    var quality := float(row["refinement_levels"][grade-1]["magnitude_factor"])
    return refinement + quality - 1.0

static func equipped_artifacts(state: SimulationState, disciple: DiscipleState) -> Array:
    var result: Array = []
    if not enabled(state) or disciple == null or not DiscipleRealmProgressV2.progression_ready(disciple):
        return result
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null:
        return result
    var items: Dictionary = site.production_state.get("artifacts",{})
    var used_groups: Array = []
    for slot in [0,1]:
        for id in items:
            var item: Dictionary = items[id]
            if not artifact_valid(item) or str(item.get("id","")) != str(id) or str(item.get("owner_id","")) != str(disciple.id) or int(item.get("slot",-1)) != slot or item_reserved(state,str(id)):
                continue
            var row: Dictionary = artifact_catalogue()[str(item["variant"])]
            if used_groups.has(row["group"]) or int(disciple.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(row["realm"]):
                continue
            used_groups.append(row["group"])
            result.append({"source_id":"r24/artifact/"+str(id),"channel":"artifact","group":row["group"],"icd":float(row["icd"]),"magnitude":artifact_magnitude(item),"slot":slot,"effect_tier":str(row.get("effect_tier",""))})
            break
    return result

# A stable slot order selects a single eligible artifact for each event.
static func ready_artifact(actor: Dictionary, groups: Array, now: float, root_id: String = "") -> Dictionary:
    if str(actor.get("side","")) != "disciple" or (not root_id.is_empty() and str(actor.get("r24_artifact_last_root","")) == root_id):
        return {}
    for entry in actor.get("r24_context_effects",[]):
        if entry is Dictionary and str(entry.get("channel","")) == "artifact" and groups.has(str(entry.get("group",""))) and now >= float(actor.get("r24_artifact_ready",{}).get(str(entry["source_id"]),-1.0)):
            return entry
    return {}

static func commit_artifact(actor: Dictionary, entry: Dictionary, now: float, root_id: String = "") -> void:
    if entry.is_empty():
        return
    var ready: Dictionary = actor.get("r24_artifact_ready",{})
    ready[str(entry["source_id"])] = now+float(entry["icd"])
    actor["r24_artifact_ready"] = ready
    if not root_id.is_empty():
        actor["r24_artifact_last_root"] = root_id

static func artifact_slots(state: SimulationState, site: BuildingState, owner_id: String, group: String, excluded_id: String) -> int:
    var occupied: Array = []
    var items: Dictionary = site.production_state.get("artifacts",{})
    for id in items:
        if str(id) == excluded_id:
            continue
        var item: Dictionary = items[id]
        if str(item.get("owner_id","")) != owner_id:
            continue
        if str(artifact_catalogue().get(str(item.get("variant","")),{}).get("group","")) == group:
            return -1
        occupied.append(int(item.get("slot",-1)))
    for job in site.production_state.get("jobs",[]):
        if str(job.get("kind","")) != "artifact_attune" or str(job.get("worker_id","")) != owner_id:
            continue
        if str(artifact_catalogue().get(str(job.get("template_id","")),{}).get("group","")) == group:
            return -1
        occupied.append(int(job.get("target",-1)))
    for slot in [0,1]:
        if not occupied.has(slot):
            return slot
    return -1

static func start_artifact_order(state: SimulationState, worker_id: StringName, kind: String, variant_id: String, item_id: String = "") -> Dictionary:
    if not enabled(state) or not state.disciples.has(worker_id):
        return {"ok":false,"reason":"artifact_disabled"}
    var worker: DiscipleState = state.disciples[worker_id]
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var row: Dictionary = artifact_catalogue().get(variant_id,{})
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE or row.is_empty() or site.level < int(row["facility"]) or not _available(state,worker):
        return {"ok":false,"reason":"artifact_workshop_or_worker_gate"}
    if kind != "artifact_attune" and (worker.work_group_id != &"forge_hall" or not buildings.active_worker_ids(state,site).has(worker_id)):
        return {"ok":false,"reason":"artifact_forge_worker_required"}
    var data := site.production_state.duplicate(true)
    var jobs: Array = data.get("jobs",[])
    if occupied_job_slots(jobs) >= buildings.worker_slots(site):
        return {"ok":false,"reason":"forge_station_full"}
    for pending in jobs:
        if str(pending.get("kind","")) == "upgrade" or (kind == "artifact_research" and str(pending.get("kind","")) == kind and str(pending.get("template_id","")) == variant_id):
            return {"ok":false,"reason":"artifact_order_conflict"}
    var books: Dictionary = data.get("artifact_blueprints",{})
    var personal: Dictionary = data.get("artifact_learned",{}).get(str(worker_id),{})
    var items: Dictionary = data.get("artifacts",{})
    var item: Dictionary = items.get(item_id,{})
    var inputs: Dictionary = {}
    var fee := 0
    var minutes := 0
    var target := 0
    match kind:
        "artifact_research":
            if books.has(variant_id):
                return {"ok":false,"reason":"artifact_blueprint_already_known"}
            inputs = row["research_inputs"].duplicate(true)
            fee = int(row["research_fee"])
            minutes = int(row["research_minutes"])
        "artifact_learn":
            if not books.has(variant_id) or personal.has(variant_id):
                return {"ok":false,"reason":"artifact_learning_gate"}
            minutes = int(row["learn_minutes"])
        "artifact_craft":
            if not books.has(variant_id) or not personal.has(variant_id):
                return {"ok":false,"reason":"artifact_recipe_not_learned"}
            inputs = row["inputs"].duplicate(true)
            fee = int(row["fee_lt"])
            minutes = int(row["minutes"])
        "artifact_refine", "artifact_attune":
            if not artifact_valid(item) or str(item["variant"]) != variant_id or item_reserved(state,item_id):
                return {"ok":false,"reason":"artifact_item_unavailable"}
            var previous_owner := StringName(str(item.get("owner_id","")))
            if previous_owner != &"" and state.disciples.has(previous_owner):
                var previous: DiscipleState = state.disciples[previous_owner]
                if not previous.active_pve_encounter_id.is_empty() or previous.region_id != &"sect":
                    return {"ok":false,"reason":"artifact_owner_in_field"}
            if kind == "artifact_refine":
                if not personal.has(variant_id) or int(item["level"]) >= 5:
                    return {"ok":false,"reason":"artifact_refinement_gate"}
                target = int(item["level"])+1
                var plan: Dictionary = row["refinement_levels"][target-1]
                inputs = plan["inputs"].duplicate(true)
                fee = int(plan["fee_lt"])
                minutes = int(plan["minutes"])
            else:
                if int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(row["realm"]) or previous_owner == worker_id:
                    return {"ok":false,"reason":"artifact_attunement_realm_or_owner_gate"}
                target = artifact_slots(state,site,str(worker_id),str(row["group"]),item_id)
                if target < 0:
                    return {"ok":false,"reason":"artifact_slots_full_or_duplicate"}
                minutes = int(row["attune_minutes"])
        _:
            return {"ok":false,"reason":"unknown_artifact_order"}
    var income_contract := EconomySystem.new().labor_snapshot(state,worker,WorkforceSystem.PROF_FORGING,minutes*60) if kind in ["artifact_craft","artifact_refine"] else {}
    if minutes <= 0 or EconomySystem.new().r24_available_cash(state) < fee or not WarehouseSystem.new().consume_requirements(state,inputs):
        return {"ok":false,"reason":"artifact_unfunded"}
    state.sect.spirit_stones -= fee
    var sequence := int(data.get("sequence",0))+1
    var job_id := "r24-forge:%s:%d"%[str(site.id),sequence]
    if fee > 0:
        var paid_cost := inputs.duplicate(true)
        paid_cost["spirit_stones"] = fee
        EconomySystem.new().record_capital_payment(state,job_id,str(site.id),"production_fee",paid_cost)
    jobs.append({"job_id":job_id,"worker_id":str(worker_id),"kind":kind,"template_id":variant_id,"item_id":item_id,"target":target,"inputs":inputs,"fee":fee,"started_tick":state.tick,"finish_tick":state.tick+minutes,"r24_wage_cents":-1 if income_contract.is_empty() else 0,
        "labor_contract":income_contract,"artifact_success":float(row["refinement_levels"][target-1]["success"]) if kind == "artifact_refine" else -1.0})
    if not income_contract.is_empty() and kind in ["artifact_craft","artifact_refine"]:
        var workforce := WorkforceSystem.new()
        var level := workforce.profession_level_for_state(state,worker,WorkforceSystem.PROF_FORGING)
        var standard_xp := WorkforceSystem.r24_workload_base_xp(float(minutes)*60.0)
        jobs.back()["forge_xp"] = workforce.expected_profession_xp_gain(state,worker,WorkforceSystem.PROF_FORGING,standard_xp)*forge_gear_factor(state,worker,"profession_xp")
        if kind == "artifact_craft":
            var factor := ProfessionModifierSystem.new().production_quality_factor(state,worker,WorkforceSystem.PROF_FORGING,level,site.level)
            jobs.back()["admitted_artifact_grade"] = new_grade(craft_quality_roll(state.seed,job_id,factor),"basic")
    if kind in ["artifact_refine","artifact_attune"]:
        jobs.back()["special_item_snapshot"] = item.duplicate(true)
    _init_work_clock(jobs.back())
    data["jobs"] = jobs
    data["sequence"] = sequence
    site.production_state = data
    worker.current_action = &"HOLD"
    state.building_event_count += 1
    return {"ok":true,"job_id":job_id,"finish_tick":state.tick+minutes}

static func complete_artifact_order(state: SimulationState, data: Dictionary, job: Dictionary, worker: DiscipleState) -> bool:
    var id := str(job.get("template_id",""))
    var row: Dictionary = artifact_catalogue().get(id,{})
    if row.is_empty():
        return false
    var kind := str(job["kind"])
    var job_id := str(job["job_id"])
    var owner := str(worker.id)
    var books: Dictionary = data.get("artifact_blueprints",{})
    var learned: Dictionary = data.get("artifact_learned",{})
    var personal: Dictionary = learned.get(owner,{})
    var items: Dictionary = data.get("artifacts",{})
    var item_id := str(job.get("item_id",""))
    var item: Dictionary = items.get(item_id,{})
    if not _special_snapshot_matches(data,job):
        return false
    match kind:
        "artifact_research":
            if books.has(id):
                return false
            books[id] = job_id
        "artifact_learn":
            if not books.has(id) or personal.has(id):
                return false
            personal[id] = job_id
            learned[owner] = personal
        "artifact_craft":
            if not books.has(id) or not personal.has(id):
                return false
            var crafted_id := "r24_artifact:"+job_id
            if items.has(crafted_id):
                return false
            var grade := int(job.get("admitted_artifact_grade",1))
            if grade not in [1,2,3]:
                return false
            var delivered := {"id":crafted_id,"variant":id,"craft_job":job_id,"level":0,"owner_id":"","slot":-1}
            if job.has("admitted_artifact_grade"):
                delivered["craft_grade"] = grade
            if not artifact_valid(delivered):
                return false
            items[crafted_id] = delivered
        "artifact_refine":
            if not artifact_valid(item) or str(item["variant"]) != id or not personal.has(id) or int(job["target"]) != int(item["level"])+1 or int(job["target"]) > 5:
                return false
            var plan: Dictionary = row["refinement_levels"][int(job["target"])-1]
            var roll := float(posmod((str(state.seed)+":"+job_id).hash(),1000000))/1000000.0
            var chance := float(job.get("artifact_success",plan["success"]))
            if not is_finite(chance) or chance < 0.0 or chance > 1.0:
                return false
            if roll < chance:
                item["level"] = int(job["target"])
            items[item_id] = item
        "artifact_attune":
            if not artifact_valid(item) or str(item["variant"]) != id or int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(row["realm"]) or int(job["target"]) not in [0,1]:
                return false
            var previous_owner := StringName(str(item.get("owner_id","")))
            if previous_owner != &"" and state.disciples.has(previous_owner):
                var previous: DiscipleState = state.disciples[previous_owner]
                if not previous.active_pve_encounter_id.is_empty() or previous.region_id != &"sect":
                    return false
            for other_id in items:
                var other: Dictionary = items[other_id]
                if str(other_id) != item_id and str(other.get("owner_id","")) == owner and (int(other.get("slot",-1)) == int(job["target"]) or str(artifact_catalogue().get(str(other.get("variant","")),{}).get("group","")) == str(row["group"])):
                    return false
            item["owner_id"] = owner
            item["slot"] = int(job["target"])
            items[item_id] = item
        _:
            return false
    data["artifact_blueprints"] = books
    data["artifact_learned"] = learned
    data["artifacts"] = items
    return true


# R3.10: paid talisman profession on the existing forge scheduler. Only
# families with an authoritative event consumer may enter the live catalogue.
static var _talisman_catalog: Dictionary = {}

static func talisman_catalogue() -> Dictionary:
    if _talisman_catalog.is_empty():
        var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/equipment/r24_talismans.json"))
        if parsed is Dictionary:
            for id in parsed:
                if bool(parsed[id].get("enabled",false)):
                    _talisman_catalog[id] = parsed[id]
    return _talisman_catalog

static func talisman_valid(item: Dictionary) -> bool:
    var row: Dictionary = talisman_catalogue().get(str(item.get("variant","")),{})
    var charges := int(item.get("charges",-1))
    var mode := str(row.get("mode",""))
    return not row.is_empty() and not str(item.get("craft_job","")).is_empty() \
        and not str(item.get("id","")).is_empty() and charges <= int(item.get("admitted_charges",row.get("charges",0))) \
        and charges >= (0 if mode in ["charged","sustained"] else 1) \
        and int(item.get("slot",-2)) in [-1,0,1,2] \
        and (str(item.get("owner_id","")).is_empty() == (int(item.get("slot",-2)) == -1))


static func talisman_occupies_slot(item: Dictionary) -> bool:
    if not talisman_valid(item):
        return false
    var row: Dictionary = talisman_catalogue()[str(item["variant"])]
    return str(row["mode"]) == "sustained" or int(item.get("charges",0)) > 0

static func _talisman_owner_slot(data: Dictionary, owner: String, group: String, exclude: String) -> int:
    var occupied: Array = []
    for id in data.get("talismans",{}):
        if str(id) == exclude:
            continue
        var item: Dictionary = data["talismans"][id]
        if str(item.get("owner_id","")) != owner or not talisman_occupies_slot(item):
            continue
        if str(talisman_catalogue().get(str(item.get("variant","")),{}).get("group","")) == group:
            return -1
        occupied.append(int(item.get("slot",-1)))
    for job in data.get("jobs",[]):
        if str(job.get("kind","")) != "talisman_attune" or str(job.get("worker_id","")) != owner:
            continue
        if str(talisman_catalogue().get(str(job.get("template_id","")),{}).get("group","")) == group:
            return -1
        occupied.append(int(job.get("target",-1)))
    for slot in [0,1,2]:
        if not occupied.has(slot):
            return slot
    return -1


# Read-only purchase route, including an expired paid cultivation Phu.
# New item stays in existing stock until the timed attunement commits.
static func _talisman_purchase_quote(state: SimulationState, data: Dictionary, buyer: DiscipleState, row: Dictionary, listed: int, item_id: String = "") -> Dictionary:
    if buyer == null or row.is_empty() or listed <= 0:
        return {}
    var realm := int(buyer.v2_realm_progress.get("cultivation",{}).get("realm",0))
    var group := str(row.get("group",""))
    if realm < int(row.get("realm",31)) or (not str(row.get("life_kind","")).is_empty() and not life_talisman_realm_matches(row,realm)):
        return {}
    var slot := _talisman_owner_slot(data,str(buyer.id),group,item_id)
    if slot >= 0:
        return {"slot":slot,"price":listed}
    if str(row.get("life_kind","")) != "cultivation":
        return {}
    var economy := EconomySystem.new()
    var items: Dictionary = data.get("talismans",{})
    var ids: Array = items.keys()
    ids.sort()
    for raw_id in ids:
        var old_id := str(raw_id)
        var old: Dictionary = items[raw_id]
        if old_id == item_id or str(old.get("owner_id","")) != str(buyer.id) or not talisman_occupies_slot(old) or item_reserved(state,old_id):
            continue
        var previous_row: Dictionary = talisman_catalogue().get(str(old.get("variant","")),{})
        if str(previous_row.get("group","")) != group or realm <= int(previous_row.get("life_realm_max",30)):
            continue
        slot = _talisman_owner_slot(data,str(buyer.id),group,old_id)
        if slot < 0:
            continue
        slot = int(old.get("slot",-1))
        if slot not in [0,1,2]:
            continue
        var receipt_ids: Array = state.sect.economy_a_receipts.keys()
        receipt_ids.sort()
        for raw_key in receipt_ids:
            var receipt_key := str(raw_key)
            if not receipt_key.begins_with("merchant-special:"):
                continue
            var credit := economy.merchant_talisman_trade_in_credit(state,buyer,old,receipt_key,listed)
            if credit > 0:
                return {"slot":slot,"price":listed-credit,"trade_in":{"item_id":old_id,"receipt":receipt_key,"credit":credit,"listed_price":listed,"snapshot":old.duplicate(true)}}
    return {}

static func _talisman_trade_in_matches(state: SimulationState, data: Dictionary, job: Dictionary, buyer: DiscipleState) -> bool:
    if not job.has("talisman_trade_in"):
        return true
    if buyer == null or str(job.get("kind","")) != "talisman_attune" or not job["talisman_trade_in"] is Dictionary:
        return false
    var trade: Dictionary = job["talisman_trade_in"]
    var old_id := str(trade.get("item_id",""))
    var old: Dictionary = data.get("talismans",{}).get(old_id,{})
    if old_id.is_empty() or old_id == str(job.get("item_id","")) or not talisman_occupies_slot(old) or str(old.get("id","")) != old_id or not trade.has("snapshot") or not trade["snapshot"] is Dictionary or not persisted_values_match(old,trade["snapshot"]) or str(old.get("owner_id","")) != str(buyer.id) or int(old.get("slot",-1)) != int(job.get("target",-2)):
        return false
    var row: Dictionary = talisman_catalogue().get(str(job.get("template_id","")),{})
    var old_row: Dictionary = talisman_catalogue().get(str(old.get("variant","")),{})
    var listed := int(trade.get("listed_price",0))
    var credit := int(trade.get("credit",0))
    var economy := EconomySystem.new()
    var replacement: Dictionary = data.get("talismans",{}).get(str(job.get("item_id","")),{})
    if listed != economy.merchant_special_price(row,replacement,false):
        return false
    return str(row.get("life_kind","")) == "cultivation" and str(row.get("group","")) == str(old_row.get("group","")) and life_talisman_realm_matches(row,int(buyer.v2_realm_progress.get("cultivation",{}).get("realm",0))) and credit > 0 and credit == economy.merchant_talisman_trade_in_credit(state,buyer,old,str(trade.get("receipt","")),listed) and int(job.get("merchant_price",0)) == listed-credit and str(job.get("merchant_buyer","")) == str(buyer.id)

# Life talismans and sect formations share the existing special-item owner.
# Provisional R1/R2 pilot: +5% on the existing eligible channel; no new
# EXP event, clock, ordinary item slot, wage/yield or permanent Core stat.
static func life_talisman_realm_matches(row: Dictionary, cultivation_realm: int) -> bool:
    return not row.is_empty() and cultivation_realm >= int(row.get("realm",31)) and cultivation_realm <= int(row.get("life_realm_max",30))

static func _life_owned_item(state: SimulationState, disciple: DiscipleState, kind: String, profession: String = "", local_data: Dictionary = {}) -> Dictionary:
    if state == null or disciple == null or not enabled(state) or not state.sect.equipment_enabled or not DiscipleRealmProgressV2.progression_ready(disciple) or disciple.hp <= 0.0:
        return {}
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null:
        return {}
    var data: Dictionary = local_data if not local_data.is_empty() else site.production_state
    var items: Dictionary = data.get("talismans",{})
    var ids: Array = items.keys()
    ids.sort()
    for id in ids:
        var item: Dictionary = items[id]
        if str(item.get("owner_id","")) != str(disciple.id) or not talisman_occupies_slot(item) or item_reserved(state,str(id)):
            continue
        var row: Dictionary = talisman_catalogue().get(str(item.get("variant","")),{})
        if str(row.get("life_kind","")) != kind or (kind == "profession" and str(row.get("life_profession","")) != profession):
            continue
        if not life_talisman_realm_matches(row,int(disciple.v2_realm_progress.get("cultivation",{}).get("realm",0))) or int(item.get("life_attuned_tick",-1)) < 0:
            continue
        return {"site":site,"data":data,"item_id":str(id),"item":item,"row":row}
    return {}

# Actual training owner decides context. Preview never debits the Warehouse.
static func life_training_offer(state: SimulationState, disciple: DiscipleState, track: String) -> Dictionary:
    if disciple == null or disciple.region_id != &"sect" or disciple.injury_level != 0 or not disciple.active_pve_encounter_id.is_empty():
        return {}
    var formation := life_formation_training_source(state,disciple,track)
    var owned := _life_owned_item(state,disciple,track) if formation.is_empty() else {}
    if formation.is_empty() and owned.is_empty():
        return {}
    if track == "cultivation" and not _available(state,disciple):
        return {}
    if track == "body" and not DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,disciple):
        return {}
    if not formation.is_empty():
        return {"source":formation,"formation":true}
    var item: Dictionary = owned["item"]
    var row: Dictionary = owned["row"]
    if int(item.get("upkeep_tick",-1)) != state.tick and int(item.get("upkeep_minutes",0)) <= 0 and not WarehouseSystem.new().can_consume_requirements(state,row["inputs"]):
        return {}
    owned["source"] = {"source_id":"r24/life-phu/"+str(owned["item_id"]),"channel":"cultivation_xp_gain" if track == "cultivation" else "body_xp_gain","mode":"percent_add","value":float(row["life_bonus"])}
    return owned

static func _commit_life_training_minute(state: SimulationState, disciple: DiscipleState, track: String, offer: Dictionary) -> bool:
    if bool(offer.get("formation",false)):
        return not life_formation_training_source(state,disciple,track).is_empty()
    var actual := _life_owned_item(state,disciple,track)
    if actual.is_empty() or str(actual["item_id"]) != str(offer.get("item_id","")):
        return false
    var site: BuildingState = actual["site"]
    var item: Dictionary = actual["item"]
    var row: Dictionary = actual["row"]
    if int(item.get("upkeep_tick",-1)) == state.tick:
        return true
    var credit := clampi(int(item.get("upkeep_minutes",0)),0,7*EconomySystem.V2_DAY_TICKS)
    if credit == 0:
        if not WarehouseSystem.new().consume_requirements(state,row["inputs"]):
            return false
        credit = 7*EconomySystem.V2_DAY_TICKS
    item["upkeep_minutes"] = credit-1
    item["upkeep_tick"] = state.tick
    site.production_state["talismans"][str(actual["item_id"])] = item
    state.building_event_count += 1
    return true

# The natural source remains the sole grant. Charge only if it improves
# actual applied XP (not overflow at a major gate), rollback on failed upkeep.
static func grant_life_training_xp(state: SimulationState, disciple: DiscipleState, track: String, base: float, costs: Dictionary, sources: Array, eligible: bool, preview: bool = false) -> Dictionary:
    var offer := life_training_offer(state,disciple,track) if eligible else {}
    if offer.is_empty():
        return DiscipleRealmProgressV2.grant_xp(disciple,track,base,"natural",costs,sources,preview)
    var plain := DiscipleRealmProgressV2.grant_xp(disciple,track,base,"natural",costs,sources,true)
    var boosted_sources := sources.duplicate(true)
    boosted_sources.append(offer["source"])
    var boosted := DiscipleRealmProgressV2.grant_xp(disciple,track,base,"natural",costs,boosted_sources,true)
    if not bool(plain.get("ok",false)) or not bool(boosted.get("ok",false)) or float(boosted.get("applied_xp",0.0)) <= float(plain.get("applied_xp",0.0))+0.000001:
        return DiscipleRealmProgressV2.grant_xp(disciple,track,base,"natural",costs,sources,preview)
    if preview:
        return boosted
    var old_progress := disciple.v2_realm_progress.duplicate(true)
    var old_hp := disciple.hp
    var old_max_hp := disciple.max_hp
    var result := DiscipleRealmProgressV2.grant_xp(disciple,track,base,"natural",costs,boosted_sources)
    if not bool(result.get("ok",false)):
        return result
    if _commit_life_training_minute(state,disciple,track,offer):
        return result
    disciple.v2_realm_progress = old_progress
    disciple.hp = old_hp
    disciple.max_hp = old_max_hp
    return DiscipleRealmProgressV2.grant_xp(disciple,track,base,"natural",costs,sources)

# Paid completed job only. Preserve frozen ordinary XP, consume one charge
# only for positive additional profession XP. In-flight jobs from before
# ownership cannot be affected. local_data is the forge's transactional
# copy when settlement itself is inside process_site.
static func life_profession_xp(state: SimulationState, worker: DiscipleState, profession: String, xp: float, started_tick: int, local_data: Dictionary = {}, worksite_id: String = "") -> float:
    if xp <= 0.0 or started_tick < 0 or not EconomySystem.new().live_business_enabled(state):
        return xp
    # Actual consumer passes its physical site; no regional/global fallback.
    # A paid array and an individual Phu never add two bonuses to one event.
    var formation := life_formation_profession_source(state,worker,profession,worksite_id,started_tick)
    if not formation.is_empty():
        # Bounded current-installation counters on the existing actor metrics.
        # These measure actual incremental XP, not invented revenue or output.
        var metric := "life_formation:"+profession+":"+worksite_id
        var installed_tick := int(formation["installed_tick"])
        if int(worker.metrics.get(metric+":installed_tick",-1)) != installed_tick:
            worker.metrics[metric+":installed_tick"] = installed_tick
            worker.metrics[metric+":jobs"] = 0
            worker.metrics[metric+":xp_milli"] = 0
        worker.metrics[metric+":jobs"] = int(worker.metrics.get(metric+":jobs",0))+1
        worker.metrics[metric+":xp_milli"] = int(worker.metrics.get(metric+":xp_milli",0))+roundi(xp*50.0)
        return xp*1.05
    var owned := _life_owned_item(state,worker,"profession",profession,local_data)
    if owned.is_empty():
        return xp
    var item: Dictionary = owned["item"]
    if int(item.get("life_attuned_tick",-1)) > started_tick or int(item.get("charges",0)) <= 0:
        return xp
    item["charges"] = int(item["charges"])-1
    var data: Dictionary = owned["data"]
    data["talismans"][str(owned["item_id"])] = item
    if local_data.is_empty():
        var site: BuildingState = owned["site"]
        site.production_state["talismans"] = data["talismans"]
    state.building_event_count += 1
    return xp*(1.0+float(owned["row"]["life_bonus"]))

# Only a paid event that can deliver the corresponding profession XP counts.
# Research/attunement and cancelled forge work are not craft completions.
static func _life_paid_profession_receipt(state: SimulationState, receipt: Dictionary, worker: DiscipleState, profession: String) -> bool:
    if worker == null or str(receipt.get("kind","")) != "wage" or str(receipt.get("worker_id","")) != str(worker.id) or int(receipt.get("labor_gross",receipt.get("paid",0))) <= 0:
        return false
    var delivery: Dictionary = receipt.get("delivery",{})
    if str(delivery.get("profession",receipt.get("labor_contract",{}).get("profession",""))) != profession or str(delivery.get("kind","")) == "forge_cancelled":
        return false
    var order := str(delivery.get("order_kind",""))
    match profession:
        "talisman":
            return str(delivery.get("kind","")) == "forge_completed" and order == "talisman_craft"
        "forging":
            return str(delivery.get("kind","")) == "forge_completed" and order in ["craft","enhance","promote","ascend","transfer","enhance_crystal","enhance_ward","reroll","refine","artifact_craft","artifact_refine"]
        "formation":
            return (str(delivery.get("kind","")) == "forge_completed" and order == "formation_setup") or (not str(delivery.get("technique_id","")).is_empty() and not str(delivery.get("learner_id","")).is_empty())
        "logistics":
            if int(delivery.get("outputs",{}).get("npc_delivered",0)) > 0:
                return true
            # Regional haulers count only after actual terminal delivery.
            var job_id := str(receipt.get("job_id",""))
            if not job_id.begins_with(EconomySystem.R10_PREFIX) or not job_id.ends_with(":haul"):
                return false
            var regional: Dictionary = state.sect.economy_a_receipts.get("regional:"+job_id.trim_suffix(":haul"),{})
            return str(regional.get("kind","")) == "regional_expedition" and str(regional.get("haul_id","")) == str(worker.id) and int(regional.get("quantity",0)) > 0
        "mining","forestry","alchemy":
            return not delivery.get("outputs",{}).is_empty()
        "herbalism":
            return not str(delivery.get("site_id","")).is_empty() and int(delivery.get("elapsed_ticks",0)) > 0
    return false

static func _life_receipt_at_site(receipt: Dictionary, site: BuildingState) -> bool:
    if site == null:
        return false
    var delivered_site := str(receipt.get("delivery",{}).get("site_id",""))
    if not delivered_site.is_empty():
        return delivered_site == str(site.id)
    # Existing Forge receipts predate explicit site_id, but their exact job
    # namespace and terminal settlement identify the physical station.
    if site.building_type == BuildingSystem.TYPE_R24_FORGE:
        var id := str(receipt.get("job_id",""))
        var terminal: Dictionary = site.production_state.get("settled_jobs",{}).get(id,{})
        return id.begins_with("r24-forge:%s:"%str(site.id)) and str(terminal.get("status","")) == "completed"
    return false

static func _life_recent_site_events(state: SimulationState, worker: DiscipleState, profession: String, site: BuildingState) -> int:
    var count := 0
    var start := maxi(0,state.tick-LIFE_FORMATION_TERM_TICKS)
    for raw in state.sect.economy_a_receipts.values():
        if raw is Dictionary and int(raw.get("tick",-1)) >= start and int(raw.get("tick",-1)) <= state.tick and _life_paid_profession_receipt(state,raw,worker,profession) and _life_receipt_at_site(raw,site):
            count += 1
    return count

# Life purchase is not an automatic purchase just because cash exists.
# Match a real role/observed productive XP or actual training intent.
# Existing D16 discretionary 30% default is a conservative ceiling, not
# a forced spend. Compare marginal XP/quoted LT only within this channel.
static func life_talisman_utility(state: SimulationState, buyer: DiscipleState, row: Dictionary, price: int, charges: int) -> float:
    var kind := str(row.get("life_kind",""))
    if kind.is_empty() or buyer == null or buyer.hp <= 0.0 or buyer.injury_level != 0 or not DiscipleRealmProgressV2.progression_ready(buyer) or not buyer.direct_command.is_empty():
        return 0.0
    if not life_talisman_realm_matches(row,int(buyer.v2_realm_progress.get("cultivation",{}).get("realm",0))):
        return 0.0
    var group: Dictionary = state.sect.work_groups.get(str(buyer.work_group_id),{})
    if int(buyer.work_preferences.get("talisman",1)) == 0 or int(group.get("priorities",{}).get("talisman",1)) == 0:
        return 0.0
    # Fail irrelevant candidates before scanning the actual paid receipts.
    var profession := StringName(str(row.get("life_profession","")))
    var earned := 0.0
    var policy := str(buyer.v2_realm_progress.get("training_policy",""))
    if kind == "profession":
        if not WorkforceSystem.VALID_PROFESSIONS.has(profession) or charges <= 0:
            return 0.0
        var wf := WorkforceSystem.new()
        earned = wf.profession_xp(buyer,profession)
        var role := wf.effective_priority(state,buyer,profession)>0
        if profession == WorkforceSystem.PROF_FORMATION:
            role = role or V63LearningSystem.formation_auto_intent(state,buyer)
        if not role or earned <= 0.0:
            return 0.0
    elif kind == "cultivation":
        if buyer.current_action != &"CULTIVATE" and policy != "cultivation_focus":
            return 0.0
    elif kind == "body":
        if policy != "body_focus" and buyer.current_action != &"TRAIN_BODY":
            return 0.0
    else:
        return 0.0
    var economy := EconomySystem.new()
    if not economy.merchant_auto_investment_can_spend(state,buyer,price,"life-demand:"+str(row["group"])):
        return 0.0
    var paid_completions := 0
    var recent_paid_completions := 0
    # Demand forecast is bounded by recent real paid events, not lifetime work.
    var recent_start := maxi(0,state.tick-7*EconomySystem.V2_DAY_TICKS)
    for receipt in state.sect.economy_a_receipts.values():
        if not receipt is Dictionary:
            continue
        if kind == "profession" and _life_paid_profession_receipt(state,receipt,buyer,str(profession)):
            paid_completions += 1
            var completed_tick := int(receipt.get("tick",-1))
            if completed_tick >= recent_start and completed_tick <= state.tick:
                recent_paid_completions += 1
    var bonus := float(row.get("life_bonus",0.0))
    if kind == "profession":
        if paid_completions <= 0 or recent_paid_completions <= 0:
            return 0.0
        var installed := _life_formation_installation(state,buyer,str(profession))
        if not installed.is_empty():
            var covered_site: BuildingState = state.buildings.get(str(installed.get("target_site","")))
            recent_paid_completions = maxi(0,recent_paid_completions-_life_recent_site_events(state,buyer,str(profession),covered_site))
        var completed := maxi(paid_completions,int(buyer.metrics.get(str(profession)+"_completions",0)))
        return bonus*earned/float(completed)*float(mini(charges,recent_paid_completions))/float(price)
    if not life_formation_training_source(state,buyer,kind).is_empty():
        return 0.0
    var rule: Dictionary = state.sect.v2_training_rules.get(kind,{})
    var costs: Dictionary = rule.get("floor_costs",{})
    var base := float(rule.get("base_tuvi_per_minute",0.0))*float(rule.get("cultivate_multiplier",1.0)) if kind == "cultivation" else DiscipleBodyTrainingFacilityV2.BASE_BODY_XP_PER_MINUTE
    if base <= 0.0:
        return 0.0
    var sources: Array = rule.get("sources",[]).duplicate(true) if kind == "cultivation" else []
    if kind == "cultivation":
        sources.append_array(SectHallSystemV1.cultivation_sources(state,buyer))
    var normal := DiscipleRealmProgressV2.grant_xp(buyer,kind,base,"natural",costs,sources,true)
    sources.append({"source_id":"life-demand-preview","channel":"cultivation_xp_gain" if kind == "cultivation" else "body_xp_gain","mode":"percent_add","value":bonus})
    var plus := DiscipleRealmProgressV2.grant_xp(buyer,kind,base,"natural",costs,sources,true)
    if not bool(normal.get("ok",false)) or not bool(plus.get("ok",false)) or not WarehouseSystem.new().can_consume_requirements(state,row["inputs"]):
        return 0.0
    var upkeep_value := 0
    var registry := ResourceRegistry.new()
    for material in row["inputs"]:
        var unit := economy._merchant_material_value(registry,StringName(material))
        if unit <= 0:
            return 0.0
        upkeep_value += unit*int(row["inputs"][material])
    return maxf(0.0,float(plus.get("applied_xp",0.0))-float(normal.get("applied_xp",0.0)))/float(price+upkeep_value)

static func _life_buyer_available(state: SimulationState, buyer: DiscipleState) -> bool:
    return buyer != null and (worker_available_for_mentoring(state,buyer) or (buyer.current_action == &"CULTIVATE" and _available(state,buyer))) and WorkforceSystem.new().command_kind(buyer) == &""

static func _talisman_row_demand(state: SimulationState, buyer: DiscipleState, row: Dictionary, price: int, charges: int) -> bool:
    if not str(row.get("life_kind","")).is_empty():
        return life_talisman_utility(state,buyer,row,price,charges)>0.0
    if EconomySystem.pve_trip_loss_blocked(state,buyer):
        return false
    var family := str(row.get("group",""))
    if family in ["design.phu.01","design.phu.04","design.phu.08","design.phu.09","design.phu.11"]:
        var tier := str(row.get("effect_tier",""))
        var has_consumer := false
        for raw in buyer.v63_equipped_skill_ids:
            var id := str(raw)
            if not buyer.v63_learned_skill_nodes.has(id):
                continue
            var skill := V63HumanSkillCombatSystem.skill_definition(id)
            var effect := str(skill.get("effect",""))
            var element := str(skill.get("element",""))
            var slot := str(skill.get("slot",""))
            if family == "design.phu.04" and slot == "mobility":
                has_consumer = true
            elif slot in ["active","ultimate"]:
                if family == "design.phu.11":
                    has_consumer = str(skill.get("generation","")) == tier and effect in ["slow","mark","poison"]
                elif effect in ["damage","poison","mark","consume_poison","slow"] and float(skill.get("damage_ratio",0.0)) > 0.0:
                    has_consumer = (family == "design.phu.01" and element == "fire") or (family == "design.phu.08" and element in ["water","ice"]) or (family == "design.phu.09" and element == "lightning")
            if has_consumer:
                break
        if not has_consumer:
            return false
    return _talisman_customer_intent(state,buyer)

static func _talisman_supply_key(row: Dictionary) -> String:
    var group := str(row.get("group",""))
    if str(row.get("life_kind","")) == "cultivation":
        return group+"@"+str(int(row.get("life_realm_max",30)))
    return group+"@"+str(row.get("effect_tier","")) if group == "design.phu.11" else group


# Group service uses the existing Forge timed queue and treasury specialist
# contract. No persistent new scheduler. The array is an installation, not
# an altered combat skill. Two named beneficiaries; no map-wide free buff.
const LIFE_FORMATION_SETUP_MINUTES := 12
const LIFE_FORMATION_TERM_TICKS := 7*1440
const LIFE_FORMATION_INPUTS := {"linh_moc":3,"yeu_dan":3}
const LIFE_FORMATION_FEE := 24
const LIFE_FORMATION_SKILL := "tmb.skill.formation.tu_linh_tran.active_01.human"

static func life_formation_target_type(track: String) -> StringName:
    match track:
        "cultivation","logistics":
            return BuildingSystem.TYPE_MAIN_HALL
        "body":
            return BuildingSystem.TYPE_BODY_TRAINING
        "mining":
            return BuildingSystem.TYPE_MINE
        "forestry":
            return BuildingSystem.TYPE_LINH_FOREST
        "herbalism":
            return BuildingSystem.TYPE_SPIRIT_FIELD
        "alchemy":
            return BuildingSystem.TYPE_ALCHEMY_HALL
        "forging","talisman","formation":
            return BuildingSystem.TYPE_R24_FORGE
    return &""

static func life_formation_tracks() -> Array:
    return ["cultivation","body","mining","forestry","herbalism","alchemy","forging","logistics","talisman","formation"]

# Same installation, terminal job and wage receipt for every consumer.
# Existing CI302/306 training records keep their exact keys and fields.
static func life_formation_record_track(key: String) -> String:
    return key.get_slice("@",0)

static func _life_formation_key(track: String, site_id: String) -> String:
    return track if track in ["cultivation","body"] else track+"@"+site_id

static func _life_formation_site_record(formations: Dictionary, track: String, site_id: String) -> Dictionary:
    var exact: Dictionary = formations.get(_life_formation_key(track,site_id),{})
    if not exact.is_empty():
        return exact
    var legacy: Dictionary = formations.get(track,{})
    return legacy if str(legacy.get("target_site","")) == site_id else {}

static func _life_formation_sites(state: SimulationState, track: String) -> Array[BuildingState]:
    var result: Array[BuildingState] = []
    var buildings := BuildingSystem.new()
    var expected := life_formation_target_type(track)
    if track in ["cultivation","body","logistics","forging","talisman","formation"]:
        # Those current consumers are owned by the canonical primary site.
        var primary := buildings.primary_building(state,expected)
        if primary != null and primary.status == BuildingSystem.STATUS_ACTIVE:
            result.append(primary)
        return result
    var site_ids: Array = state.buildings.keys()
    site_ids.sort()
    for raw_id in site_ids:
        var site: BuildingState = state.buildings[raw_id]
        if site.building_type == expected and site.status == BuildingSystem.STATUS_ACTIVE:
            result.append(site)
    return result

static func _life_formation_installation(state: SimulationState, disciple: DiscipleState, track: String, worksite_id: String = "") -> Dictionary:
    if state == null or disciple == null or not enabled(state) or disciple.region_id != &"sect" or disciple.hp <= 0.0 or not disciple.active_pve_encounter_id.is_empty():
        return {}
    var forge := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if forge == null:
        return {}
    var formations: Dictionary = forge.production_state.get("life_formations",{})
    var keys: Array = formations.keys()
    keys.sort()
    for raw_key in keys:
        if life_formation_record_track(str(raw_key)) != track:
            continue
        var install: Dictionary = formations[raw_key]
        if not worksite_id.is_empty() and str(install.get("target_site","")) != worksite_id:
            continue
        if not _life_formation_record_valid(state,disciple,track,forge,install):
            continue
        return install
    return {}

static func _life_formation_record_valid(state: SimulationState, disciple: DiscipleState, track: String, forge: BuildingState, install: Dictionary) -> bool:
    if install.is_empty() or int(install.get("installed_tick",-1)) > state.tick or int(install.get("expires_tick",0)) <= state.tick or not install.get("beneficiaries",[]).has(str(disciple.id)):
        return false
    var target: BuildingState = state.buildings.get(str(install.get("target_site","")))
    var expected := life_formation_target_type(track)
    if expected == &"" or target == null or target.building_type != expected or target.status != BuildingSystem.STATUS_ACTIVE:
        return false
    var id := str(install.get("job_id",""))
    var terminal: Dictionary = forge.production_state.get("settled_jobs",{}).get(id,{})
    var wage: Dictionary = state.sect.economy_a_receipts.get("wage:"+id,{})
    var delivery: Dictionary = wage.get("delivery",{})
    if str(terminal.get("kind","")) != "formation_setup" or str(terminal.get("status","")) != "completed" or str(delivery.get("profession","")) != "formation" or str(delivery.get("formation_track","")) != track or str(delivery.get("formation_target","")) != str(target.id) or not persisted_values_match(delivery.get("formation_beneficiaries",[]),install.get("beneficiaries",[])) or int(install.get("expires_tick",0)) != int(terminal.get("tick",-1))+LIFE_FORMATION_TERM_TICKS or int(install.get("installed_tick",-1)) != int(terminal.get("tick",-2)) or str(terminal.get("worker_id","")) != str(install.get("provider_id","")) or int(wage.get("labor_gross",0)) <= 0 or not bool(wage.get("labor_contract",{}).get("treasury_funded",false)):
        return false
    return true

static func life_formation_training_source(state: SimulationState, disciple: DiscipleState, track: String) -> Dictionary:
    if track not in ["cultivation","body"]:
        return {}
    var install := _life_formation_installation(state,disciple,track)
    if install.is_empty():
        return {}
    return {"source_id":"r24/life-formation/"+str(install["job_id"]),"channel":"cultivation_xp_gain" if track == "cultivation" else "body_xp_gain","mode":"percent_add","value":0.05}

static func life_formation_profession_source(state: SimulationState, worker: DiscipleState, profession: String, worksite_id: String, started_tick: int) -> Dictionary:
    if worker == null or worker.injury_level != 0 or not DiscipleRealmProgressV2.progression_ready(worker) or not WorkforceSystem.VALID_PROFESSIONS.has(StringName(profession)) or worksite_id.is_empty():
        return {}
    var install := _life_formation_installation(state,worker,profession,worksite_id)
    if install.is_empty() or str(install.get("target_site","")) != worksite_id or started_tick < int(install.get("installed_tick",-1)):
        return {}
    return install


static func _life_formation_job_valid(state: SimulationState, job: Dictionary) -> bool:
    var track := str(job.get("formation_track",""))
    if not life_formation_tracks().has(track) or str(job.get("template_id","")) != "life.formation."+track+".r01" or int(job.get("fee",-1)) != LIFE_FORMATION_FEE or not persisted_values_match(job.get("inputs",{}),LIFE_FORMATION_INPUTS):
        return false
    var provider: DiscipleState = state.disciples.get(StringName(str(job.get("worker_id",""))))
    var target: BuildingState = state.buildings.get(str(job.get("formation_target","")))
    var expected := life_formation_target_type(track)
    var people: Array = job.get("formation_beneficiaries",[])
    var labor: Dictionary = job.get("labor_contract",{})
    if provider == null or target == null or target.building_type != expected or people.size() != 2 or str(people[0]) == str(people[1]) or people.has(str(provider.id)):
        return false
    if not provider.v63_learned_skill_nodes.has(LIFE_FORMATION_SKILL) or not bool(labor.get("treasury_funded",false)) or str(labor.get("profession","")) != "formation" or str(labor.get("worker_id","")) != str(provider.id) or int(labor.get("seconds",0)) != LIFE_FORMATION_SETUP_MINUTES*60:
        return false
    if int(job.get("r24_wage_cents",-1)) != LIFE_FORMATION_SETUP_MINUTES*6000 or int(job.get("work_total_ticks",0)) != LIFE_FORMATION_SETUP_MINUTES or not is_finite(float(job.get("formation_xp",-1.0))) or float(job.get("formation_xp",-1.0)) < 0.0:
        return false
    for id in people:
        if not state.disciples.has(StringName(str(id))):
            return false
    return true

# A distinct life-array service, NOT a modification of the qualified guard
# skill. Two actual training-focused recipients, same Hall/Body authority,
# paid setup and material BOM, seven calendar days, no automatic renewal
# while active. Price basis reuses the authored R2 Tu Linh Phu BOM.
static func auto_life_formation_order(state: SimulationState) -> Dictionary:
    var economy := EconomySystem.new()
    if not enabled(state) or not state.sect.workforce_enabled or not state.sect.v2_training_enabled or not economy.live_business_enabled(state) or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION:
        return {"ok":false,"reason":"life_formation_policy"}
    var buildings := BuildingSystem.new()
    var forge := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if forge == null or forge.status != BuildingSystem.STATUS_ACTIVE:
        return {"ok":false,"reason":"life_formation_site"}
    var data := forge.production_state.duplicate(true)
    var jobs: Array = data.get("jobs",[])
    if occupied_job_slots(jobs) >= buildings.worker_slots(forge):
        return {"ok":false,"reason":"life_formation_capacity"}
    for job in jobs:
        if str(job.get("kind","")) in ["upgrade","formation_setup"]:
            return {"ok":false,"reason":"life_formation_pending"}
    var ids: Array = state.disciples.keys()
    ids.sort()
    var provider: DiscipleState = null
    var workforce := WorkforceSystem.new()
    for id in ids:
        var candidate: DiscipleState = state.disciples[id]
        if not V63LearningSystem.formation_auto_intent(state,candidate) or not candidate.v63_learned_skill_nodes.has(LIFE_FORMATION_SKILL) or not _available(state,candidate) or workforce.command_kind(candidate) != &"":
            continue
        if not worker_available_for_mentoring(state,candidate) and not (candidate.current_action == &"CULTIVATE" and str(candidate.v2_realm_progress.get("training_policy","")) == "balanced"):
            continue
        provider = candidate
        break
    if provider == null:
        return {"ok":false,"reason":"life_formation_no_qualified_provider"}
    for raw_track in life_formation_tracks():
        var track := str(raw_track)
        for target in _life_formation_sites(state,track):
            var installed := _life_formation_site_record(data.get("life_formations",{}),track,str(target.id))
            if int(installed.get("expires_tick",0)) > state.tick:
                continue
            var beneficiaries: Array = []
            var observed_events := 0
            var profession_site: bool = track not in ["cultivation","body"]
            for id in ids:
                var buyer: DiscipleState = state.disciples[id]
                if buyer == provider or buyer.region_id != &"sect" or buyer.hp <= 0.0 or buyer.injury_level != 0 or not buyer.active_pve_encounter_id.is_empty() or not buyer.direct_command.is_empty() or not DiscipleRealmProgressV2.progression_ready(buyer):
                    continue
                if profession_site:
                    var profession_id := StringName(track)
                    var intent := workforce.effective_priority(state,buyer,profession_id)>0
                    if profession_id == WorkforceSystem.PROF_FORMATION:
                        intent = intent or V63LearningSystem.formation_auto_intent(state,buyer)
                    if not intent or workforce.profession_xp(buyer,profession_id)<=0.0 or not _life_owned_item(state,buyer,"profession",track).is_empty() or not _life_formation_installation(state,buyer,track).is_empty():
                        continue
                    # Explicit or canonical group assignment, not just old
                    # output from a station the actor has since left.
                    if track in ["mining","forestry","herbalism","alchemy"] and not buildings.active_worker_ids(state,target).has(buyer.id):
                        continue
                    var delivered := _life_recent_site_events(state,buyer,track,target)
                    if delivered<=0:
                        continue
                    beneficiaries.append(str(buyer.id))
                    observed_events += delivered
                    if beneficiaries.size()==2:
                        break
                    continue
                var policy := str(buyer.v2_realm_progress.get("training_policy",""))
                if track == "cultivation":
                    if not (policy == "cultivation_focus" or buyer.current_action == &"CULTIVATE") or not _available(state,buyer):
                        continue
                elif not DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,buyer) or buyer.current_action != &"TRAIN_BODY":
                    continue
                if not _life_owned_item(state,buyer,track).is_empty():
                    continue
                var rule: Dictionary = state.sect.v2_training_rules.get(track,{})
                var costs: Dictionary = rule.get("floor_costs",{})
                var base := float(rule.get("base_tuvi_per_minute",0.0))*float(rule.get("cultivate_multiplier",1.0)) if track == "cultivation" else DiscipleBodyTrainingFacilityV2.BASE_BODY_XP_PER_MINUTE
                var sources: Array = rule.get("sources",[]).duplicate(true) if track == "cultivation" else []
                if track == "cultivation":
                    sources.append_array(SectHallSystemV1.cultivation_sources(state,buyer))
                var plain := DiscipleRealmProgressV2.grant_xp(buyer,track,base,"natural",costs,sources,true)
                sources.append({"source_id":"formation-demand-preview","channel":"cultivation_xp_gain" if track == "cultivation" else "body_xp_gain","mode":"percent_add","value":0.05})
                var plus := DiscipleRealmProgressV2.grant_xp(buyer,track,base,"natural",costs,sources,true)
                if not bool(plain.get("ok",false)) or not bool(plus.get("ok",false)) or float(plus.get("applied_xp",0.0)) <= float(plain.get("applied_xp",0.0))+0.000001:
                    continue
                beneficiaries.append(str(buyer.id))
                if beneficiaries.size() == 2:
                    break
            if beneficiaries.size() != 2:
                continue
            if profession_site:
                # Compare the same +5% XP service on observed paid events over
                # seven days with the replacement quote of charged personal Phu.
                # This is a service-cost screen, NOT realized cash ROI.
                var personal_row: Dictionary = talisman_catalogue().get("design.phu.life."+track+".r01",{})
                var charge_count := int(personal_row.get("charges",0))
                var personal_quote := economy.merchant_special_price(personal_row,{"charges":charge_count},false)
                var array_quote := economy.merchant_special_price({"inputs":LIFE_FORMATION_INPUTS,"fee_lt":LIFE_FORMATION_FEE,"minutes":LIFE_FORMATION_SETUP_MINUTES,"mode":"sustained"},{},false)
                if charge_count<=0 or personal_quote<=0 or array_quote<=0 or float(observed_events)*float(personal_quote)/float(charge_count)<float(array_quote):
                    continue
            var labor := economy.sect_specialist_contract(state,provider,WorkforceSystem.PROF_FORMATION,LIFE_FORMATION_SETUP_MINUTES*60)
            var wage := LIFE_FORMATION_SETUP_MINUTES*6000
            # Same treasury reservation and investment gate; no new source of LT.
            if labor.is_empty() or not economy.r11_can_invest(state,LIFE_FORMATION_FEE+LIFE_FORMATION_SETUP_MINUTES*60) or not economy.r24_can_admit(state,wage,LIFE_FORMATION_FEE):
                continue
            if not economy.optional_inputs_preserve_medicine(state,LIFE_FORMATION_INPUTS) or not WarehouseSystem.new().consume_requirements(state,LIFE_FORMATION_INPUTS):
                continue
            state.sect.spirit_stones -= LIFE_FORMATION_FEE
            var sequence := int(data.get("sequence",0))+1
            var job_id := "r24-forge:%s:%d"%[str(forge.id),sequence]
            var paid := LIFE_FORMATION_INPUTS.duplicate(true)
            paid["spirit_stones"] = LIFE_FORMATION_FEE
            economy.record_capital_payment(state,job_id,str(forge.id),"production_fee",paid)
            var job := {"job_id":job_id,"worker_id":str(provider.id),"kind":"formation_setup","template_id":"life.formation."+track+".r01","item_id":"","target":-1,"inputs":LIFE_FORMATION_INPUTS.duplicate(true),"fee":LIFE_FORMATION_FEE,"started_tick":state.tick,"finish_tick":state.tick+LIFE_FORMATION_SETUP_MINUTES,"r24_wage_cents":wage,"mentor_id":"","labor_contract":labor,"formation_track":track,"formation_target":str(target.id),"formation_beneficiaries":beneficiaries,"formation_xp":workforce.expected_profession_xp_gain(state,provider,WorkforceSystem.PROF_FORMATION,WorkforceSystem.r24_workload_base_xp(float(LIFE_FORMATION_SETUP_MINUTES*60)))}
            _init_work_clock(job)
            jobs.append(job)
            data["jobs"] = jobs
            data["sequence"] = sequence
            forge.production_state = data
            provider.current_action = &"HOLD"
            state.building_event_count += 1
            return {"ok":true,"job_id":job_id,"track":track,"beneficiaries":beneficiaries}
    return {"ok":false,"reason":"life_formation_no_funded_two_person_demand"}

static func _complete_life_formation(state: SimulationState, data: Dictionary, job: Dictionary, worker: DiscipleState) -> bool:
    if not _life_formation_job_valid(state,job):
        return false
    var track := str(job["formation_track"])
    var formations: Dictionary = data.get("life_formations",{})
    var target: BuildingState = state.buildings.get(str(job["formation_target"]))
    if target == null or target.status != BuildingSystem.STATUS_ACTIVE:
        return false
    if int(_life_formation_site_record(formations,track,str(target.id)).get("expires_tick",0)) > state.tick:
        return false
    # Replace only an expired legacy record for this same physical site.
    if str(formations.get(track,{}).get("target_site","")) == str(target.id) and track not in ["cultivation","body"]:
        formations.erase(track)
    formations[_life_formation_key(track,str(target.id))] = {"job_id":str(job["job_id"]),"provider_id":str(worker.id),"target_site":str(target.id),"beneficiaries":job["formation_beneficiaries"].duplicate(true),"installed_tick":state.tick,"expires_tick":state.tick+LIFE_FORMATION_TERM_TICKS}
    data["life_formations"] = formations
    return true

# Stock allocation uses the same timed attunement and reservations as
# manual commands. It cannot manufacture or take another owner's item.
# A PvE-first player policy also expresses combat demand, but explicit
# zero personal/group talisman preferences remain an opt-out. Profession
# admission is still restricted to the actual assigned opted-in crafter.
# First real output opens the commercial gate. A completed craft remains
# evidence even when stock is consumed. Manual/Boss commands do not use it.
static func hunt_talisman_status(state: SimulationState, member: DiscipleState) -> Dictionary:
    if state == null or member == null or not enabled(state):
        return {"required":false,"ready":false,"reason":"talisman_system_unavailable"}
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null:
        return {"required":false,"ready":false,"reason":"talisman_supply_bootstrap"}
    var settled: Dictionary = site.production_state.get("settled_jobs",{})
    var produced := false
    for job_id in settled:
        var job: Dictionary = settled[job_id]
        var delivered: Dictionary = state.sect.economy_a_receipts.get("wage:"+str(job_id),{}).get("delivery",{})
        var crafted: Dictionary = talisman_catalogue().get(str(delivered.get("template_id",job.get("template_id",""))),{})
        if str(job.get("status","")) == "completed" and str(job.get("kind","")) == "talisman_craft" and str(crafted.get("life_kind","")).is_empty():
            produced = true
            break
    if not produced:
        return {"required":false,"ready":false,"reason":"talisman_supply_bootstrap"}
    var usable: Dictionary = {}
    for entry in equipped_talismans(state,member):
        if int(entry.get("charges",0)) > 0 and str(talisman_catalogue().get(str(entry.get("variant","")),{}).get("life_kind","")).is_empty():
            usable[str(entry["item_id"])] = true
    if not usable.is_empty():
        for raw_key in state.sect.economy_a_receipts:
            var key := str(raw_key)
            if not key.begins_with("merchant-special:"):
                continue
            var receipt: Dictionary = state.sect.economy_a_receipts[raw_key]
            var terminal: Dictionary = settled.get(key.trim_prefix("merchant-special:"),{})
            if str(receipt.get("kind","")) == "merchant_equipment" and str(receipt.get("product_kind","")) == "talisman_attune" and str(receipt.get("disciple_id","")) == str(member.id) and usable.has(str(receipt.get("item_id",""))) and int(receipt.get("cost",0)) > 0 and str(terminal.get("status","")) == "completed" and str(terminal.get("kind","")) == "talisman_attune" and str(terminal.get("worker_id","")) == str(member.id):
                return {"required":true,"ready":true,"reason":"paid_usable_talisman","receipt":key,"item_id":str(receipt["item_id"])}
    return {"required":true,"ready":false,"reason":"paid_usable_talisman_required"}

static func _talisman_customer_intent(state: SimulationState, member: DiscipleState) -> bool:
    if member == null:
        return false
    var priority := WorkforceSystem.new().effective_priority(state,member,WorkforceSystem.PROF_TALISMAN)
    if priority > 0:
        return true
    var group: Dictionary = state.sect.work_groups.get(str(member.work_group_id),{})
    if member.work_preferences.has("talisman") or group.get("priorities",{}).has("talisman"):
        return false
    return WorkforceSystem.pve_priority_share(state) > 0 and WorkforceSystem.pve_hunt_intent(state,member)

static func _combat_customer_ids(state: SimulationState, ids: Array) -> Array:
    if WorkforceSystem.pve_priority_share(state) <= 0:
        return ids
    var hunters: Array = []
    var others: Array = []
    for id in ids:
        var member: DiscipleState = state.disciples.get(StringName(str(id)))
        if WorkforceSystem.pve_hunt_intent(state,member):
            hunters.append(id)
        else:
            others.append(id)
    return hunters+others

static func auto_special_stock_attune(state: SimulationState, artifact: bool) -> Dictionary:
    if not enabled(state) or not EconomySystem.new().r24_funded_jobs_enabled(state) or not state.sect.workforce_enabled or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION or state.sect.equipment_policy != EquipmentSystem.POLICY_COMBAT:
        return {"ok":false,"reason":"auto_special_policy"}
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE or occupied_job_slots(site.production_state.get("jobs",[])) >= buildings.worker_slots(site):
        return {"ok":false,"reason":"auto_special_site_or_capacity"}
    var data := site.production_state
    for job in data.get("jobs",[]):
        if str(job.get("kind","")) == "upgrade":
            return {"ok":false,"reason":"auto_special_upgrade"}
    var workforce := WorkforceSystem.new()
    var items: Dictionary = data.get("artifacts" if artifact else "talismans",{})
    var item_ids: Array = items.keys()
    item_ids.sort()
    var disciple_ids: Array = state.disciples.keys()
    disciple_ids.sort()
    disciple_ids = _combat_customer_ids(state,disciple_ids)
    for raw_id in disciple_ids:
        var worker: DiscipleState = state.disciples[raw_id]
        var ordinary_available := worker_available_for_mentoring(state,worker) and workforce.command_kind(worker) == &""
        if not ordinary_available and (artifact or not _life_buyer_available(state,worker)):
            continue
        var cultivation := int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0))
        for raw_item_id in item_ids:
            var item_id := str(raw_item_id)
            var item: Dictionary = items[raw_item_id]
            if str(item.get("id","")) != item_id or not str(item.get("owner_id","")).is_empty() or item_reserved(state,item_id):
                continue
            var variant := str(item.get("variant",""))
            var row: Dictionary = artifact_catalogue().get(variant,{}) if artifact else talisman_catalogue().get(variant,{})
            if row.is_empty() or site.level < int(row["facility"]) or cultivation < int(row["realm"]):
                continue
            var economy := EconomySystem.new()
            var price := 0
            var purchase: Dictionary = {}
            var next_job_id := "r24-forge:%s:%d"%[str(site.id),int(data.get("sequence",0))+1]
            if economy.live_business_enabled(state):
                price = economy.merchant_special_price(row,item,artifact)
                if not artifact:
                    purchase = _talisman_purchase_quote(state,data,worker,row,price,item_id)
                    if purchase.is_empty():
                        continue
                    price = int(purchase["price"])
                if not economy.merchant_auto_investment_can_spend(state,worker,price,"merchant-special:"+next_job_id):
                    continue
            if not artifact:
                var life := not str(row.get("life_kind","")).is_empty()
                if life:
                    if not _life_buyer_available(state,worker) or life_talisman_utility(state,worker,row,price,int(item.get("charges",0))) <= 0.0:
                        continue
                elif not ordinary_available or not (_talisman_row_demand(state,worker,row,price,int(item.get("charges",0))) if economy.live_business_enabled(state) else int(worker.work_preferences.get("talisman",0)) > 0):
                    continue
            var order: Dictionary = {}
            if artifact:
                if not artifact_valid(item) or artifact_slots(state,site,str(worker.id),str(row["group"]),item_id) < 0:
                    continue
                order = start_artifact_order(state,worker.id,"artifact_attune",variant,item_id)
            else:
                if not talisman_occupies_slot(item) or (purchase.is_empty() and _talisman_owner_slot(data,str(worker.id),str(row["group"]),item_id) < 0):
                    continue
                order = start_talisman_order(state,worker.id,"talisman_attune",variant,item_id,&"",not purchase.is_empty())
            if bool(order.get("ok",false)):
                if price > 0:
                    # Frozen purchase terms follow the existing timed job.
                    for pending in site.production_state.get("jobs",[]):
                        if str(pending.get("job_id","")) == str(order["job_id"]):
                            pending["merchant_price"] = price
                            pending["merchant_buyer"] = str(worker.id)
                            break
                return order
    return {"ok":false,"reason":"auto_special_no_eligible_stock"}

# Supply an actual affordable artifact demand through the existing forge
# learning/crafting transactions. No synthetic blueprint or free item.
static func auto_artifact_order(state: SimulationState) -> Dictionary:
    var allocated := auto_special_stock_attune(state,true)
    if bool(allocated.get("ok",false)):
        return allocated
    var economy := EconomySystem.new()
    if not enabled(state) or not economy.live_business_enabled(state) or not state.sect.workforce_enabled or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION or state.sect.equipment_policy != EquipmentSystem.POLICY_COMBAT:
        return {"ok":false,"reason":"auto_artifact_policy"}
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE:
        return {"ok":false,"reason":"auto_artifact_site"}
    var data := site.production_state
    var jobs: Array = data.get("jobs",[])
    if occupied_job_slots(jobs) >= buildings.worker_slots(site):
        return {"ok":false,"reason":"auto_artifact_capacity"}
    for job in jobs:
        if str(job.get("kind","")) == "upgrade":
            return {"ok":false,"reason":"auto_artifact_upgrade"}
    var books: Dictionary = data.get("artifact_blueprints",{})
    var variants: Array = books.keys()
    variants.sort()
    var workforce := WorkforceSystem.new()
    var buyer_ids: Array = state.disciples.keys()
    buyer_ids.sort()
    for raw_variant in variants:
        var variant := str(raw_variant)
        var row: Dictionary = artifact_catalogue().get(variant,{})
        if row.is_empty() or site.level < int(row["facility"]):
            continue
        var group := str(row["group"])
        var supplied := false
        for pending in jobs:
            if str(pending.get("kind","")) in ["artifact_craft","artifact_learn"] and str(artifact_catalogue().get(str(pending.get("template_id","")),{}).get("group","")) == group:
                supplied = true
                break
        if supplied:
            continue
        var price := economy.merchant_special_price(row,{"level":0,"craft_grade":3},true)
        var demand := false
        for id in buyer_ids:
            var buyer: DiscipleState = state.disciples[id]
            if not worker_available_for_mentoring(state,buyer) or workforce.command_kind(buyer) != &"" or int(buyer.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(row["realm"]) or artifact_slots(state,site,str(buyer.id),group,"") < 0:
                continue
            if not economy.merchant_auto_investment_can_spend(state,buyer,price,"merchant-demand:"+variant):
                continue
            var stocked := false
            for stock in data.get("artifacts",{}).values():
                if not artifact_valid(stock) or not str(stock.get("owner_id","")).is_empty() or item_reserved(state,str(stock.get("id",""))):
                    continue
                var stock_row: Dictionary = artifact_catalogue().get(str(stock["variant"]),{})
                if str(stock_row.get("group","")) != group or int(stock_row.get("facility",101)) > site.level or int(stock_row.get("realm",31)) > int(buyer.v2_realm_progress.get("cultivation",{}).get("realm",0)):
                    continue
                if economy.merchant_auto_investment_can_spend(state,buyer,economy.merchant_special_price(stock_row,stock,true),"merchant-demand-stock:"+str(stock["id"])):
                    stocked = true
                    break
            if not stocked:
                demand = true
                break
        if not demand:
            continue
        var workers: Array = buildings.active_worker_ids(state,site)
        workers.sort()
        for id in workers:
            var worker: DiscipleState = state.disciples.get(id)
            if not worker_available_for_mentoring(state,worker) or workforce.command_kind(worker) != &"" or workforce.effective_priority(state,worker,WorkforceSystem.PROF_FORGING) <= 0 or worker.work_group_id != &"forge_hall":
                continue
            var learned: Dictionary = data.get("artifact_learned",{}).get(str(worker.id),{})
            var kind := "artifact_craft" if learned.has(variant) else "artifact_learn"
            if kind == "artifact_craft" and (not economy.optional_inputs_preserve_medicine(state,row["inputs"]) or not WarehouseSystem.new().can_consume_requirements(state,row["inputs"]) or economy.r24_available_cash(state) < int(row["fee_lt"])):
                continue
            var admitted := start_artifact_order(state,worker.id,kind,variant)
            if bool(admitted.get("ok",false)):
                return admitted
    return {"ok":false,"reason":"auto_artifact_no_funded_demand"}

# One canonical self-supply order; explicit personal preference and
# production/combat policies authorize only existing researched recipes.
# Read-only demand for the NEXT ordinary talisman investment. The same
# plan protects inputs from automatic exports and drives actual paid orders.
# A customer may be hunting right now: the forecast checks owned wallet and
# compatible slot, not fictional income or an automatic payment from afar.
# No player reserve/lock is changed. No advance purchase of a whole tech tree.
static func priority_talisman_supply_plan(state: SimulationState) -> Dictionary:
    if not enabled(state) or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION or state.sect.equipment_policy != EquipmentSystem.POLICY_COMBAT:
        return {}
    var buildings := BuildingSystem.new()
    var economy := EconomySystem.new()
    if not economy.live_business_enabled(state):
        return {}
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var hall := buildings.primary_building(state,BuildingSystem.TYPE_MAIN_HALL)
    if site == null or hall == null or site.status != BuildingSystem.STATUS_ACTIVE:
        return {}
    var data: Dictionary = site.production_state
    var has_jobs: bool = not data.get("jobs",[]).is_empty()
    # An admitted upgrade already owns its BOM. Other jobs must not release
    # the next upgrade's stock protection while waiting for the forge.
    for job in data.get("jobs",[]):
        if str(job.get("kind","")) == "upgrade":
            return {}
    var workers: Array = []
    var worker_ids: Array = buildings.active_worker_ids(state,site)
    worker_ids.sort()
    for id in worker_ids:
        var worker: DiscipleState = state.disciples.get(id)
        if worker != null and worker.hp > 0.0 and worker.injury_level == 0 and DiscipleRealmProgressV2.progression_ready(worker) and worker.work_group_id == &"forge_hall" and WorkforceSystem.new().effective_priority(state,worker,WorkforceSystem.PROF_TALISMAN) > 0 and worker.direct_command.is_empty():
            workers.append(worker)
    if workers.is_empty():
        return {}
    var customers: Array = []
    var customer_ids: Array = state.disciples.keys()
    customer_ids.sort()
    for id in _combat_customer_ids(state,customer_ids):
        var customer: DiscipleState = state.disciples.get(id)
        if customer != null and customer.hp > 0.0 and customer.direct_command.is_empty() and DiscipleRealmProgressV2.progression_ready(customer):
            customers.append(customer)
    var books: Dictionary = data.get("talisman_blueprints",{})
    var covered: Dictionary = {}
    var stock_groups: Dictionary = {}
    var learned: Dictionary = data.get("talisman_learned",{})
    for id in books:
        var known: Dictionary = talisman_catalogue().get(str(id),{})
        if not known.is_empty():
            var group := _talisman_supply_key(known)
            covered[group] = mini(int(covered.get(group,31)),int(known["realm"]))
    for raw in data.get("talismans",{}).values():
        var item: Dictionary = raw
        var row: Dictionary = talisman_catalogue().get(str(item.get("variant","")),{})
        if not row.is_empty() and str(item.get("owner_id","")).is_empty() and talisman_occupies_slot(item):
            var group := _talisman_supply_key(row)
            covered[group] = mini(int(covered.get(group,31)),int(row["realm"]))
            stock_groups[group] = true
    var variants: Array = talisman_catalogue().keys()
    variants.sort_custom(func(a,b):
        var ar: Dictionary = talisman_catalogue()[a]
        var br: Dictionary = talisman_catalogue()[b]
        if int(ar["realm"]) != int(br["realm"]):
            return int(ar["realm"]) < int(br["realm"])
        if int(ar["facility"]) != int(br["facility"]):
            return int(ar["facility"]) < int(br["facility"])
        if int(ar["research_fee"]) != int(br["research_fee"]):
            return int(ar["research_fee"]) < int(br["research_fee"])
        return str(a) < str(b))
    for raw_variant in variants:
        var variant := str(raw_variant)
        var row: Dictionary = talisman_catalogue()[variant]
        var npc_demand := economy.npc_starter_talisman_demand(state,row) and not stock_groups.has(_talisman_supply_key(row))
        if WorkforceSystem.pve_priority_share(state) <= 0 and not npc_demand and str(row.get("life_kind","")).is_empty():
            continue
        var known_recipe := books.has(variant)
        if known_recipe:
            # Existing stock or an in-flight job already covers this group.
            # Only a personally learned recipe can demand real craft inputs.
            if stock_groups.has(_talisman_supply_key(row)) or has_jobs or site.level < int(row["facility"]):
                continue
        elif int(covered.get(_talisman_supply_key(row),31)) <= int(row["realm"]):
            continue
        var chosen: DiscipleState = null
        for worker in workers:
            if int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0)) >= int(row["realm"]) and (not known_recipe or learned.get(str(worker.id),{}).has(variant)):
                chosen = worker
                if worker_available_for_mentoring(state,worker):
                    break
        if chosen == null:
            continue
        var charges := int(row["charges"])
        if str(row.get("mode","")) == "charged":
            charges += maxi(1,ceili(float(charges)*0.5))
        var price := economy.merchant_special_price(row,{"charges":charges},false)
        var buyer: DiscipleState = null
        for customer in customers:
            if customer == chosen or int(customer.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(row["realm"]):
                continue
            var purchase := _talisman_purchase_quote(state,data,customer,row,price)
            if purchase.is_empty():
                continue
            var net_price := int(purchase["price"])
            var funded := economy.merchant_auto_investment_can_spend(state,customer,net_price,"merchant-research-demand:"+variant)
            # Advanced investment requires an actual solvent customer.
            # Only the profitable starter NPC quote permits bounded stock.
            if funded and _talisman_row_demand(state,customer,row,net_price,charges):
                buyer = customer
                break
        if buyer == null and not npc_demand:
            continue
        var fee := int(row["research_fee"])
        var inputs: Dictionary = row["research_inputs"]
        var kind := "talisman_research"
        if known_recipe:
            kind = "talisman_craft"
            fee = int(row["fee_lt"])
            inputs = row["inputs"]
            var wage := economy.r24_service_wage_cents(state,chosen,WorkforceSystem.PROF_TALISMAN,fee*100)
            if wage >= 0 and economy.live_labor_enabled(state,chosen):
                wage = int(row["minutes"])*6000
            if wage < 0 or not economy.r24_can_admit(state,wage,fee):
                continue
        elif site.level < int(row["facility"]):
            var upgrade: Dictionary = catalogue().get("forge_upgrades",{}).get(str(site.level),{})
            if upgrade.is_empty():
                return {}
            kind = "upgrade"
            fee = int(upgrade["fee"])
            inputs = upgrade["bom"]
            if hall.level < int(upgrade["hall_min"]):
                # Use the canonical governing Hall quote, including its
                # actual material gate. A paid Hall already on its way to
                # the required level permits supply for the next forge BOM.
                if hall.status == BuildingSystem.STATUS_UPGRADING:
                    if hall.upgrade_target_level < int(upgrade["hall_min"]):
                        return {}
                elif hall.status == BuildingSystem.STATUS_ACTIVE and not has_jobs:
                    var hall_check := buildings.can_start_upgrade(state,hall.id)
                    if not bool(hall_check.get("ok",false)) and str(hall_check.get("reason","")) != "missing_material":
                        return {}
                    var hall_cost := buildings.sx_v55_upgrade_cost(state,hall)
                    if hall_cost.is_empty():
                        return {}
                    kind = "hall_upgrade"
                    fee = int(hall_cost.get("spirit_stones",0))
                    inputs = hall_cost.duplicate(true)
                    inputs.erase("spirit_stones")
                else:
                    return {}
        if has_jobs and kind != "upgrade":
            continue
        if not economy.r11_can_invest(state,fee):
            return {}
        var warehouse := WarehouseSystem.new()
        for resource in inputs:
            if bool(warehouse.rule(state,StringName(str(resource))).get("locked",false)):
                return {}
        if not economy.optional_inputs_preserve_medicine(state,inputs):
            continue
        return {"kind":kind,"variant":variant,"worker":str(chosen.id),"buyer":str(buyer.id) if buyer != null else "npc","inputs":inputs.duplicate(true),"fee":fee,"site":str(site.id)}
    return {}

static func auto_talisman_order(state: SimulationState) -> Dictionary:
    var economy := EconomySystem.new()
    if not enabled(state) or not economy.r24_funded_jobs_enabled(state) or not state.sect.workforce_enabled or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION or state.sect.equipment_policy != EquipmentSystem.POLICY_COMBAT:
        return {"ok":false,"reason":"auto_talisman_policy"}
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE:
        return {"ok":false,"reason":"auto_talisman_site"}
    var data: Dictionary = site.production_state
    var jobs: Array = data.get("jobs",[])
    if occupied_job_slots(jobs) >= buildings.worker_slots(site):
        return {"ok":false,"reason":"auto_talisman_capacity"}
    for job in jobs:
        if str(job.get("kind","")) == "upgrade":
            return {"ok":false,"reason":"auto_talisman_upgrade"}
    var attuned := auto_special_stock_attune(state,false)
    if bool(attuned.get("ok",false)):
        return attuned
    var workforce := WorkforceSystem.new()
    var warehouse := WarehouseSystem.new()
    var ids: Array = buildings.active_worker_ids(state,site)
    ids.sort()
    var books: Dictionary = data.get("talisman_blueprints",{})
    var book_ids: Array = books.keys()
    book_ids.sort()
    var items: Dictionary = data.get("talismans",{})
    var item_ids: Array = items.keys()
    item_ids.sort()
    var live_demand := economy.live_business_enabled(state)
    if live_demand:
        # Local paid attunement had first refusal. Unsold finished stock
        # can leave via the existing finite market without a hunter buyer.
        for raw_item in item_ids:
            var sale_row: Dictionary = talisman_catalogue().get(str(items[raw_item].get("variant","")),{})
            if not str(sale_row.get("life_kind","")).is_empty():
                continue
            var exported := economy.sell_talisman_to_npc(state,site,str(raw_item))
            if bool(exported.get("ok",false)) and not bool(exported.get("already_settled",false)):
                return exported
    # CI301 earned Save: personally learned, funded craft waiting with
    # zero stock while its balanced specialist is in fallback CULTIVATE.
    # Give existing funded craft first refusal before another worker learns.
    # No interruption of explicit training, another job or a direct command.
    if live_demand and jobs.is_empty():
        var craft_demand := priority_talisman_supply_plan(state)
        if str(craft_demand.get("kind","")) == "talisman_craft":
            var crafter: DiscipleState = state.disciples.get(StringName(craft_demand.get("worker","")))
            if crafter != null and _available(state,crafter) and workforce.command_kind(crafter) == &"" and crafter.work_group_id == &"forge_hall" and ids.has(crafter.id) and workforce.effective_priority(state,crafter,WorkforceSystem.PROF_TALISMAN) > 0:
                var eligible_action := worker_available_for_mentoring(state,crafter) or (crafter.current_action == &"CULTIVATE" and str(crafter.v2_realm_progress.get("training_policy","")) == "balanced")
                var craft_variant := str(craft_demand.get("variant",""))
                if eligible_action and data.get("talisman_learned",{}).get(str(crafter.id),{}).has(craft_variant) and warehouse.can_consume_requirements(state,craft_demand.get("inputs",{})):
                    var crafted := start_talisman_order(state,crafter.id,"talisman_craft",craft_variant)
                    if bool(crafted.get("ok",false)):
                        return crafted
    var customers: Array = []
    if live_demand:
        var customer_ids: Array = state.disciples.keys()
        customer_ids.sort()
        customer_ids = _combat_customer_ids(state,customer_ids)
        for id in customer_ids:
            var customer: DiscipleState = state.disciples[id]
            # Same resolved personal/group opt-in as stock attunement.
            if _life_buyer_available(state,customer):
                customers.append(customer)
    for worker_id in ids:
        var worker: DiscipleState = state.disciples.get(worker_id)
        var talisman_priority := workforce.effective_priority(state,worker,WorkforceSystem.PROF_TALISMAN) if worker != null and economy.live_business_enabled(state) else (int(worker.work_preferences.get("talisman",0)) if worker != null else 0)
        if not worker_available_for_mentoring(state,worker) or workforce.command_kind(worker) != &"" or talisman_priority <= 0 or worker.work_group_id != &"forge_hall":
            continue
        var cultivation := int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0))
        var stock_groups := {}
        for raw_item_id in item_ids:
            var item_id := str(raw_item_id)
            var item: Dictionary = items[raw_item_id]
            var variant := str(item.get("variant",""))
            var row: Dictionary = talisman_catalogue().get(variant,{})
            if row.is_empty() or str(item.get("id","")) != item_id or not str(item.get("owner_id","")).is_empty() or not talisman_occupies_slot(item) or site.level < int(row["facility"]) or cultivation < int(row["realm"]):
                continue
            stock_groups[_talisman_supply_key(row)] = true
        var personal: Dictionary = data.get("talisman_learned",{}).get(str(worker.id),{})
        for raw_variant in book_ids:
            var variant := str(raw_variant)
            var row: Dictionary = talisman_catalogue().get(variant,{})
            if row.is_empty() or site.level < int(row["facility"]) or cultivation < int(row["realm"]):
                continue
            if not live_demand and (stock_groups.has(_talisman_supply_key(row)) or _talisman_owner_slot(data,str(worker.id),str(row["group"]),"") < 0):
                continue
            var pending := false
            for job in jobs:
                var planned: Dictionary = talisman_catalogue().get(str(job.get("template_id","")),{})
                if str(job.get("kind","")) in ["talisman_craft","talisman_learn"] and _talisman_supply_key(planned) == _talisman_supply_key(row):
                    pending = true
                    break
            if pending:
                continue
            if live_demand:
                var maximum_charges := int(row["charges"])
                if str(row.get("mode","")) == "charged":
                    maximum_charges += maxi(1,ceili(float(maximum_charges)*0.5))
                var price := economy.merchant_special_price(row,{"charges":maximum_charges},false)
                var demanded := economy.npc_starter_talisman_demand(state,row) and not stock_groups.has(_talisman_supply_key(row))
                for raw_customer in customers:
                    var customer: DiscipleState = raw_customer
                    var purchase := _talisman_purchase_quote(state,data,customer,row,price)
                    if purchase.is_empty():
                        continue
                    var net_price := int(purchase["price"])
                    if not _talisman_row_demand(state,customer,row,net_price,maximum_charges) or (str(row.get("life_kind","")).is_empty() and not worker_available_for_mentoring(state,customer)) or not economy.merchant_auto_investment_can_spend(state,customer,net_price,"merchant-demand:"+variant):
                        continue
                    var supplied := false
                    for item_id in item_ids:
                        var stock: Dictionary = items[item_id]
                        if not str(stock.get("owner_id","")).is_empty() or not talisman_occupies_slot(stock) or item_reserved(state,str(item_id)):
                            continue
                        var stock_row: Dictionary = talisman_catalogue().get(str(stock.get("variant","")),{})
                        if _talisman_supply_key(stock_row) != _talisman_supply_key(row) or site.level < int(stock_row.get("facility",101)) or int(customer.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(stock_row.get("realm",31)):
                            continue
                        var stock_quote := _talisman_purchase_quote(state,data,customer,stock_row,economy.merchant_special_price(stock_row,stock,false),str(item_id))
                        if stock_quote.is_empty():
                            continue
                        var stock_price := int(stock_quote["price"])
                        if _talisman_row_demand(state,customer,stock_row,stock_price,int(stock.get("charges",0))) and economy.merchant_auto_investment_can_spend(state,customer,stock_price,"merchant-demand-stock:"+str(item_id)):
                            supplied = true
                            break
                    if not supplied:
                        demanded = true
                        break
                if not demanded:
                    continue
            var kind := "talisman_craft" if personal.has(variant) else "talisman_learn"
            if kind == "talisman_craft":
                var wage := economy.r24_service_wage_cents(state,worker,WorkforceSystem.PROF_TALISMAN,int(row["fee_lt"])*100)
                if wage >= 0 and economy.live_labor_enabled(state,worker):
                    wage = int(row["minutes"])*6000
                if wage < 0 or not economy.r24_can_admit(state,wage,int(row["fee_lt"])):
                    continue
                if not economy.optional_inputs_preserve_medicine(state,row["inputs"]):
                    continue
                if not warehouse.can_consume_requirements(state,row["inputs"]):
                    var purchased := economy.auto_buy_workshop_shortfall(state,row["inputs"],int(row["fee_lt"])+ceili(float(wage)/100.0),"talisman-craft:"+variant)
                    if bool(purchased.get("ok",false)):
                        return purchased
                    continue
            # Learning the already researched design has no craft BOM.
            # Its own canonical admission owns all actual fees/mentor gates.
            # A paid mentor is optional: both workers explicitly opt into
            # talisman work, and the existing quote owns all costs and slots.
            if kind == "talisman_learn" and int(worker.work_preferences.get("talisman",0)) == 4:
                for mentor_id in ids:
                    if mentor_id == worker.id:
                        continue
                    var mentor: DiscipleState = state.disciples.get(mentor_id)
                    if not worker_available_for_mentoring(state,mentor) or workforce.command_kind(mentor) != &"" or int(mentor.work_preferences.get("talisman",0)) != 4 or not data.get("talisman_learned",{}).get(str(mentor_id),{}).has(variant):
                        continue
                    var taught := start_talisman_order(state,worker.id,kind,variant,"",mentor_id)
                    if bool(taught.get("ok",false)):
                        return taught
            var order := start_talisman_order(state,worker.id,kind,variant)
            if bool(order.get("ok",false)):
                return order
    if live_demand:
        var demand := priority_talisman_supply_plan(state)
        if demand.is_empty():
            return {"ok":false,"reason":"auto_talisman_no_funded_priority_demand"}
        if not warehouse.can_consume_requirements(state,demand["inputs"]):
            return economy.auto_buy_workshop_shortfall(state,demand["inputs"],int(demand["fee"]),"talisman-invest:"+str(demand["variant"]))
        if str(demand["kind"]) == "hall_upgrade":
            var governing_hall := buildings.primary_building(state,BuildingSystem.TYPE_MAIN_HALL)
            if governing_hall == null or governing_hall.status != BuildingSystem.STATUS_ACTIVE:
                return {"ok":false,"reason":"auto_talisman_hall_unavailable"}
            return buildings.start_upgrade(state,governing_hall.id,"auto-talisman-hall:%s:%d"%[str(governing_hall.id),governing_hall.level+1])
        var crafter: DiscipleState = state.disciples.get(StringName(demand["worker"]))
        if not worker_available_for_mentoring(state,crafter):
            return {"ok":false,"reason":"auto_talisman_priority_worker_busy"}
        if str(demand["kind"]) == "upgrade":
            if not jobs.is_empty():
                return {"ok":false,"reason":"auto_talisman_waiting_for_upgrade_slot"}
            return start_upgrade(state,crafter.id)
        # A learned, demanded craft can now drive the same finite supply mission.
        return start_talisman_order(state,crafter.id,str(demand["kind"]),str(demand["variant"]))
    # The prior live planner could only consume a blueprint somebody
    # manually researched. An explicit talisman craft preference and a
    # separate affordable customer justify the next ordinary paid investment.
    # Never auto-research the entire catalogue or override a known route.
    if live_demand and not customers.is_empty():
        var variants: Array = talisman_catalogue().keys()
        variants.sort_custom(func(a,b):
            var ar: Dictionary = talisman_catalogue()[a]
            var br: Dictionary = talisman_catalogue()[b]
            return str(a) < str(b) if int(ar["realm"]) == int(br["realm"]) else int(ar["realm"]) < int(br["realm"]))
        for worker_id in ids:
            var worker: DiscipleState = state.disciples.get(worker_id)
            if not worker_available_for_mentoring(state,worker) or workforce.command_kind(worker) != &"" or int(worker.work_preferences.get("talisman",0)) <= 0 or worker.work_group_id != &"forge_hall":
                continue
            var realm_index := int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0))
            for raw_variant in variants:
                var variant := str(raw_variant)
                var row: Dictionary = talisman_catalogue()[variant]
                if not bool(row.get("enabled",false)) or int(row["realm"]) > realm_index or books.has(variant):
                    continue
                var covered := false
                for known_variant in book_ids:
                    var known: Dictionary = talisman_catalogue().get(str(known_variant),{})
                    if _talisman_supply_key(known) == _talisman_supply_key(row) and int(known.get("realm",31)) <= int(row["realm"]):
                        covered = true
                        break
                for job in jobs:
                    var pending: Dictionary = talisman_catalogue().get(str(job.get("template_id","")),{})
                    if str(pending.get("group","")) == str(row["group"]):
                        covered = true
                        break
                for raw_item in items.values():
                    var held: Dictionary = raw_item
                    var held_row: Dictionary = talisman_catalogue().get(str(held.get("variant","")),{})
                    if str(held.get("owner_id","")).is_empty() and talisman_occupies_slot(held) and str(held_row.get("group","")) == str(row["group"]):
                        covered = true
                        break
                if covered:
                    continue
                var maximum_charges := int(row["charges"])
                if str(row.get("mode","")) == "charged":
                    maximum_charges += maxi(1,ceili(float(maximum_charges)*0.5))
                var price := economy.merchant_special_price(row,{"charges":maximum_charges},false)
                var demanded := false
                for raw_customer in customers:
                    var customer: DiscipleState = raw_customer
                    var requested := _talisman_customer_intent(state,customer) if WorkforceSystem.pve_priority_share(state) > 0 else int(customer.work_preferences.get("talisman",0)) > 0
                    if customer == worker or not requested or int(customer.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(row["realm"]):
                        continue
                    if _talisman_owner_slot(data,str(customer.id),str(row["group"]),"") >= 0 and economy.merchant_auto_investment_can_spend(state,customer,price,"merchant-research-demand:"+variant):
                        demanded = true
                        break
                if not demanded:
                    continue
                if site.level < int(row["facility"]):
                    # Same authored next level, Hall, budget, inputs and
                    # queue as the player command. No level grant or forced
                    # Hall upgrade. Stop once this requested recipe is open.
                    if jobs.is_empty():
                        var upgrade := start_upgrade(state,worker.id)
                        if bool(upgrade.get("ok",false)):
                            return upgrade
                    continue
                if not economy.r11_can_invest(state,int(row["research_fee"])) or not warehouse.can_consume_requirements(state,row["research_inputs"]):
                    continue
                var researched := start_talisman_order(state,worker.id,"talisman_research",variant)
                if bool(researched.get("ok",false)):
                    return researched
    return {"ok":false,"reason":"auto_talisman_no_eligible_demand"}

static func start_talisman_order(state: SimulationState, worker_id: StringName, kind: String, variant_id: String, item_id: String = "", mentor_id: StringName = &"", auto_paid: bool = false) -> Dictionary:
    if not enabled(state) or not state.disciples.has(worker_id):
        return {"ok":false,"reason":"talisman_disabled"}
    var worker: DiscipleState = state.disciples[worker_id]
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var row: Dictionary = talisman_catalogue().get(variant_id,{})
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE or row.is_empty() or site.level < int(row["facility"]) or not _available(state,worker):
        return {"ok":false,"reason":"talisman_workshop_or_worker_gate"}
    if kind == "talisman_attune" and not str(row.get("life_kind","")).is_empty() and not life_talisman_realm_matches(row,int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0))):
        return {"ok":false,"reason":"life_talisman_realm_scope"}
    if kind != "talisman_attune" and (worker.work_group_id != &"forge_hall" or not buildings.active_worker_ids(state,site).has(worker_id)):
        return {"ok":false,"reason":"talisman_workshop_worker_required"}
    if int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(row["realm"]):
        return {"ok":false,"reason":"talisman_cultivation_gate"}
    var data := site.production_state.duplicate(true)
    var jobs: Array = data.get("jobs",[])
    if occupied_job_slots(jobs)+(2 if mentor_id != &"" else 1) > buildings.worker_slots(site):
        return {"ok":false,"reason":"forge_station_full"}
    for job in jobs:
        if str(job.get("kind","")) == "upgrade" or (kind == "talisman_research" and str(job.get("kind","")) == kind and str(job.get("template_id","")) == variant_id):
            return {"ok":false,"reason":"talisman_order_conflict"}
    var books: Dictionary = data.get("talisman_blueprints",{})
    var personal: Dictionary = data.get("talisman_learned",{}).get(str(worker_id),{})
    var item: Dictionary = data.get("talismans",{}).get(item_id,{})
    var inputs: Dictionary = {}
    var fee := 0
    var minutes := 0
    var target := -1
    var xp := 0.0
    var purchase: Dictionary = {}
    match kind:
        "talisman_research":
            if books.has(variant_id):
                return {"ok":false,"reason":"talisman_blueprint_known"}
            inputs = row["research_inputs"].duplicate(true)
            fee = int(row["research_fee"])
            minutes = int(row["research_minutes"])
        "talisman_learn":
            if not books.has(variant_id) or personal.has(variant_id):
                return {"ok":false,"reason":"talisman_learning_gate"}
            minutes = int(row["learn_minutes"])
        "talisman_craft":
            if not books.has(variant_id) or not personal.has(variant_id):
                return {"ok":false,"reason":"talisman_recipe_not_learned"}
            inputs = row["inputs"].duplicate(true)
            fee = int(row["fee_lt"])
            var workforce := WorkforceSystem.new()
            var level := workforce.profession_level_for_state(state,worker,WorkforceSystem.PROF_TALISMAN)
            var effects := equipped_context_effects(state,worker)
            # Sustained talismans are the existing complex inscription class;
            # apply the set bonus only to this active production timer.
            var speed := ProfessionModifierSystem.new().total_work_speed_factor(state,worker,level)*profession_effect_factor(effects,"talisman","profession_work_speed",str(row.get("mode","")) == "sustained")
            minutes = maxi(1,ceili(float(row["minutes"])/speed))
            var standard_xp := WorkforceSystem.r24_workload_base_xp(float(row["minutes"])*60.0)
            xp = workforce.expected_profession_xp_gain(state,worker,WorkforceSystem.PROF_TALISMAN,standard_xp)*profession_effect_factor(effects,"talisman","profession_xp")
        "talisman_attune":
            if not talisman_occupies_slot(item) or str(item["variant"]) != variant_id or item_reserved(state,item_id):
                return {"ok":false,"reason":"talisman_item_unavailable"}
            var previous := StringName(str(item.get("owner_id","")))
            if previous == worker_id:
                return {"ok":false,"reason":"talisman_already_owned"}
            if previous != &"" and state.disciples.has(previous):
                var previous_owner: DiscipleState = state.disciples[previous]
                if previous_owner.region_id != &"sect" or not previous_owner.active_pve_encounter_id.is_empty():
                    return {"ok":false,"reason":"talisman_owner_in_field"}
            target = _talisman_owner_slot(data,str(worker_id),str(row["group"]),item_id)
            if auto_paid:
                var economy := EconomySystem.new()
                if previous != &"" or not economy.live_business_enabled(state):
                    return {"ok":false,"reason":"talisman_auto_paid_stock_required"}
                purchase = _talisman_purchase_quote(state,data,worker,row,economy.merchant_special_price(row,item,false),item_id)
                var purchase_key := "merchant-special:r24-forge:%s:%d"%[str(site.id),int(data.get("sequence",0))+1]
                if purchase.is_empty() or not economy.merchant_auto_investment_can_spend(state,worker,int(purchase.get("price",0)),purchase_key):
                    return {"ok":false,"reason":"talisman_auto_paid_budget"}
                target = int(purchase["slot"])
            if target < 0:
                return {"ok":false,"reason":"talisman_slots_full_or_duplicate"}
            minutes = int(row["attune_minutes"])
        _:
            return {"ok":false,"reason":"unknown_talisman_order"}
    var mentor: DiscipleState = null
    var wage := -1
    if kind == "talisman_craft":
        # Separate funded labor from the authored fee. Until a detailed
        # talisman labor catalogue is approved, use that fee as a ceiling
        # (the existing mentor reference), not as an extra currency source.
        wage = EconomySystem.new().r24_service_wage_cents(state,worker,WorkforceSystem.PROF_TALISMAN,int(row["fee_lt"])*100)
        if wage < 0:
            return {"ok":false,"reason":"talisman_craft_wage_unavailable"}
    if mentor_id != &"":
        mentor = state.disciples.get(mentor_id)
        if kind != "talisman_learn" or mentor_id == worker_id or not _available(state,mentor) or not buildings.active_worker_ids(state,site).has(mentor_id):
            return {"ok":false,"reason":"talisman_mentor_unavailable"}
        var workforce := WorkforceSystem.new()
        if not data.get("talisman_learned",{}).get(str(mentor_id),{}).has(variant_id) or workforce.profession_level_for_state(state,mentor,WorkforceSystem.PROF_TALISMAN) <= workforce.profession_level_for_state(state,worker,WorkforceSystem.PROF_TALISMAN):
            return {"ok":false,"reason":"talisman_mentor_requires_personal_recipe_and_higher_level"}
        # Use the authored craft fee as a conservative separate service ceiling,
        # prorated to study time, never debit or redirect the production fee.
        wage = mini(int(row["fee_lt"])*100,mentor_quote_cents(int(row["fee_lt"])*100,int(row["minutes"]),minutes))
        if not EconomySystem.new().r24_funded_jobs_enabled(state) or wage <= 0 or not EconomySystem.new().r24_can_admit(state,wage,fee):
            return {"ok":false,"reason":"talisman_mentor_unfunded"}
    var income_contract: Dictionary = {}
    # Research delivers a blueprint; craft delivers stock. Pay the actual
    # commissioned worker from treasury using the existing active time rate.
    if kind in ["talisman_research","talisman_craft"] and mentor_id == &"":
        var active_seconds := int(row["research_minutes"] if kind == "talisman_research" else row["minutes"])*60
        income_contract = EconomySystem.new().sect_specialist_contract(state,worker,WorkforceSystem.PROF_TALISMAN,active_seconds)
        if not income_contract.is_empty():
            wage = active_seconds*100
    if minutes <= 0 or not EconomySystem.new().r24_can_admit(state,wage,fee) or not WarehouseSystem.new().consume_requirements(state,inputs):
        return {"ok":false,"reason":"talisman_unfunded"}
    state.sect.spirit_stones -= fee
    var sequence := int(data.get("sequence",0))+1
    var job_id := "r24-forge:%s:%d"%[str(site.id),sequence]
    if fee > 0:
        var paid_cost := inputs.duplicate(true)
        paid_cost["spirit_stones"] = fee
        EconomySystem.new().record_capital_payment(state,job_id,str(site.id),"production_fee",paid_cost)
    var admitted_charges := int(row["charges"]) if kind == "talisman_craft" else -1
    if kind == "talisman_craft" and not income_contract.is_empty() and str(row.get("mode","")) == "charged":
        var level := WorkforceSystem.new().profession_level_for_state(state,worker,WorkforceSystem.PROF_TALISMAN)
        var factor := ProfessionModifierSystem.new().production_quality_factor(state,worker,WorkforceSystem.PROF_TALISMAN,level,site.level)
        var roll := ProfessionModifierSystem.production_roll(state.seed,job_id,"talisman")
        if roll < 0.02*factor:
            admitted_charges += maxi(1,int(ceil(float(admitted_charges)*0.5)))
        elif roll < 0.15*factor:
            admitted_charges += 1
    jobs.append({"job_id":job_id,"worker_id":str(worker_id),"kind":kind,"template_id":variant_id,"item_id":item_id,"target":target,"inputs":inputs,"fee":fee,"started_tick":state.tick,"finish_tick":state.tick+minutes,"r24_wage_cents":wage,"profession_xp_gain":xp,"mentor_id":str(mentor_id),
        "talisman_charges":admitted_charges,
        "labor_contract":income_contract})
    if kind == "talisman_attune":
        jobs.back()["special_item_snapshot"] = item.duplicate(true)
        if not purchase.is_empty():
            jobs.back()["merchant_price"] = int(purchase["price"])
            jobs.back()["merchant_buyer"] = str(worker.id)
            if purchase.has("trade_in"):
                jobs.back()["talisman_trade_in"] = purchase["trade_in"].duplicate(true)
    _init_work_clock(jobs.back())
    data["jobs"] = jobs
    data["sequence"] = sequence
    site.production_state = data
    worker.current_action = &"HOLD"
    if mentor != null:
        mentor.current_action = &"HOLD"
    state.building_event_count += 1
    return {"ok":true,"job_id":job_id,"finish_tick":state.tick+minutes}

static func complete_talisman_order(state: SimulationState, data: Dictionary, job: Dictionary, worker: DiscipleState, worksite_id: String = "") -> bool:
    var id := str(job.get("template_id",""))
    var row: Dictionary = talisman_catalogue().get(id,{})
    if row.is_empty():
        return false
    var kind := str(job["kind"])
    var job_id := str(job["job_id"])
    var owner := str(worker.id)
    var books: Dictionary = data.get("talisman_blueprints",{})
    var learned: Dictionary = data.get("talisman_learned",{})
    var personal: Dictionary = learned.get(owner,{})
    var items: Dictionary = data.get("talismans",{})
    var item_id := str(job.get("item_id",""))
    var item: Dictionary = items.get(item_id,{})
    if not _special_snapshot_matches(data,job) or not _talisman_trade_in_matches(state,data,job,worker):
        return false
    match kind:
        "talisman_research":
            if books.has(id):
                return false
            books[id] = job_id
        "talisman_learn":
            if not books.has(id) or personal.has(id):
                return false
            personal[id] = job_id
            learned[owner] = personal
        "talisman_craft":
            if not books.has(id) or not personal.has(id):
                return false
            var crafted_id := "r24_talisman:"+job_id
            if items.has(crafted_id):
                return false
            var charges := int(job.get("talisman_charges",row["charges"]))
            # Sustained families are authored with zero charges; the
            # upkeep clock, not a fabricated charge, owns their lifetime.
            if (str(row["mode"]) == "sustained" and charges != 0) or (str(row["mode"]) != "sustained" and charges <= 0):
                return false
            items[crafted_id] = {"id":crafted_id,"variant":id,"craft_job":job_id,"charges":charges,"admitted_charges":charges,"owner_id":"","slot":-1}
            var xp_key := str(WorkforceSystem.PROF_TALISMAN)
            var craft_xp := maxf(0.0,float(job.get("profession_xp_gain",0.0)))
            data["talismans"] = items
            if int(job.get("r24_wage_cents",-1)) >= 0:
                craft_xp = life_profession_xp(state,worker,"talisman",craft_xp,int(job.get("started_tick",-1)),data,worksite_id)
            worker.profession_xp[xp_key] = WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_TALISMAN)+craft_xp
        "talisman_attune":
            if not talisman_occupies_slot(item) or str(item["variant"]) != id or int(job["target"]) not in [0,1,2] or int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(row["realm"]):
                return false
            var previous := StringName(str(item.get("owner_id","")))
            if previous != &"" and state.disciples.has(previous):
                var previous_owner: DiscipleState = state.disciples[previous]
                if previous_owner.region_id != &"sect" or not previous_owner.active_pve_encounter_id.is_empty():
                    return false
            var trade_id := str(job.get("talisman_trade_in",{}).get("item_id",""))
            for other_id in items:
                var other: Dictionary = items[other_id]
                if str(other_id) != item_id and str(other_id) != trade_id and str(other.get("owner_id","")) == owner and (int(other.get("slot",-1)) == int(job["target"]) or str(talisman_catalogue().get(str(other.get("variant","")),{}).get("group","")) == str(row["group"])):
                    if talisman_occupies_slot(other):
                        return false
            if not trade_id.is_empty():
                # Transfer the exact reserved old item to existing stock,
                # only once the replacement and frozen debit can settle.
                var returned: Dictionary = items[trade_id]
                returned["owner_id"] = ""
                returned["slot"] = -1
                items[trade_id] = returned
            for other_id in items:
                var other: Dictionary = items[other_id]
                if str(other_id) != item_id and str(other.get("owner_id","")) == owner and not talisman_occupies_slot(other) and (int(other.get("slot",-1)) == int(job["target"]) or str(talisman_catalogue().get(str(other.get("variant","")),{}).get("group","")) == str(row["group"])):
                    other["owner_id"] = ""
                    other["slot"] = -1
                    items[other_id] = other
            item["owner_id"] = owner
            item["slot"] = int(job["target"])
            if not str(row.get("life_kind","")).is_empty():
                item["life_attuned_tick"] = state.tick
                # Do not transfer a former owner's prepaid life minutes.
                if previous != worker.id:
                    item.erase("upkeep_minutes")
                    item.erase("upkeep_tick")
            items[item_id] = item
        _:
            return false
    data["talisman_blueprints"] = books
    data["talisman_learned"] = learned
    data["talismans"] = items
    return true

static func equipped_talismans(state: SimulationState, disciple: DiscipleState) -> Array:
    var result: Array = []
    if not enabled(state) or disciple == null or not DiscipleRealmProgressV2.progression_ready(disciple):
        return result
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null:
        return result
    var items: Dictionary = site.production_state.get("talismans",{})
    var groups: Array = []
    for slot in [0,1,2]:
        for id in items:
            var item: Dictionary = items[id]
            if not talisman_occupies_slot(item) or str(item["id"]) != str(id) or str(item["owner_id"]) != str(disciple.id) or int(item["slot"]) != slot or item_reserved(state,str(id)):
                continue
            var row: Dictionary = talisman_catalogue()[str(item["variant"])]
            if groups.has(row["group"]) or int(disciple.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(row["realm"]):
                continue
            groups.append(row["group"])
            result.append({"source_id":"r24/talisman/"+str(id),"channel":"talisman","group":row["group"],"item_id":str(id),"variant":item["variant"],"slot":slot,"charges":int(item["charges"]),"effect_tier":str(row.get("effect_tier",""))})
            break
    return result


# Sustained talismans buy exactly one base BOM for seven eligible simulation
# days. The existing item holds prepaid minutes and the last admitted tick.
# Idle/sect time does not debit credit. No second scheduler or free upkeep.
static func refresh_sustained_talismans(state: SimulationState, battle: MapBattleV2) -> bool:
    if state == null or battle == null or not battle.active:
        return false
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE) if enabled(state) else null
    var items: Dictionary = site.production_state.get("talismans",{}) if site != null else {}
    var changed := false
    for actor in battle.actors.values():
        if str(actor.get("side","")) != "disciple" or bool(actor.get("is_v63_summon",false)):
            continue
        var active_groups: Array = []
        if site != null and float(actor.get("hp",0.0)) > 0.0:
            var owner := StringName(str(actor.get("id","")))
            var disciple: DiscipleState = state.disciples.get(owner)
            if disciple != null and disciple.active_pve_encounter_id == battle.encounter_id:
                for entry in actor.get("r24_context_effects",[]):
                    if not entry is Dictionary or str(entry.get("channel","")) != "talisman":
                        continue
                    var group := str(entry.get("group",""))
                    if group not in ["design.phu.06","design.phu.12"] or active_groups.has(group):
                        continue
                    var id := str(entry.get("item_id",""))
                    var item: Dictionary = items.get(id,{})
                    if not talisman_occupies_slot(item) or str(item.get("owner_id","")) != str(owner) or str(item.get("variant","")) != str(entry.get("variant","")) or item_reserved(state,id):
                        continue
                    var row: Dictionary = talisman_catalogue()[str(item["variant"])]
                    if str(row["group"]) != group or int(disciple.v2_realm_progress.get("cultivation",{}).get("realm",0)) < int(row["realm"]):
                        continue
                    # A previously committed tick remains active at zero remaining
                    # credit until the next distinct simulation minute.
                    if int(item.get("upkeep_tick",-1)) == state.tick:
                        active_groups.append(group)
                        continue
                    var credit := clampi(int(item.get("upkeep_minutes",0)),0,7*EconomySystem.V2_DAY_TICKS)
                    if credit == 0:
                        if not WarehouseSystem.new().consume_requirements(state,row["inputs"]):
                            continue
                        credit = 7*EconomySystem.V2_DAY_TICKS
                    item["upkeep_minutes"] = credit-1
                    item["upkeep_tick"] = state.tick
                    items[id] = item
                    changed = true
                    active_groups.append(group)
        actor["r24_sustained_groups"] = active_groups
    if changed:
        site.production_state["talismans"] = items
        state.building_event_count += 1
    return changed

static func sustained_talisman_factor(actor: Dictionary, group: String, target: Dictionary = {}) -> float:
    if str(actor.get("side","")) != "disciple" or bool(actor.get("is_v63_summon",false)) or not actor.get("r24_sustained_groups",[]).has(group):
        return 1.0
    if group == "design.phu.06":
        return 1.06
    if group == "design.phu.12" and str(target.get("side","")) == "monster" and str(target.get("tier","")) in ["elite","boss"]:
        return 1.06
    return 1.0

# One extra packet per eligible root. Stable Chân Văn priority, then the
# existing artifact slot selector; no new skill action and no proc recursion.
static func ready_special_packet(actor: Dictionary, skill_id: String, element: String, critical: bool, now: float, root_id: String) -> Dictionary:
    if root_id.is_empty() or str(actor.get("r24_special_packet_root","")) == root_id or str(actor.get("side","")) != "disciple" or bool(actor.get("is_v63_summon",false)) or not actor.get("v63_skill_loadout",[]).has(skill_id):
        return {}
    if skill_id.begins_with("tmb.skill.sword."):
        var sword := ready_chanvan(actor,"design.chanvan.01",now)
        if not sword.is_empty():
            return {"source":sword,"ratio":0.12,"element":""}
    if element == "lightning" and critical:
        var lightning := ready_chanvan(actor,"design.chanvan.06",now)
        if not lightning.is_empty():
            return {"source":lightning,"ratio":0.10,"element":"lightning"}
    if skill_id.begins_with("tmb.skill.sword."):
        var artifact := ready_artifact(actor,["design.phapbao.01"],now,root_id)
        if not artifact.is_empty():
            return {"source":artifact,"ratio":0.16*float(artifact["magnitude"]),"element":""}
    return {}

static func commit_special_packet(actor: Dictionary, packet: Dictionary, now: float, root_id: String) -> void:
    var source: Dictionary = packet.get("source",{})
    if source.is_empty():
        return
    actor["r24_special_packet_root"] = root_id
    if str(source.get("channel","")) == "artifact":
        commit_artifact(actor,source,now,root_id)
    else:
        commit_chanvan(actor,source,now)

# Owned poison tick is called with the live owner, never the attack snapshot proxy.
static func arm_dot_artifact(actor: Dictionary, target: Dictionary, now: float) -> void:
    if str(actor.get("side","")) != "disciple" or str(target.get("side","")) != "monster" or bool(actor.get("is_v63_summon",false)) or float(actor.get("hp",0.0)) <= 0.0 or float(target.get("hp",0.0)) <= 0.0:
        return
    var artifact := ready_artifact(actor,["design.phapbao.10"],now)
    if artifact.is_empty():
        return
    actor["r24_dot_artifact"] = {"target":str(target["id"]),"until":now+5.0,"bonus":0.10*float(artifact["magnitude"]),"root":""}
    commit_artifact(actor,artifact,now)

static func dot_artifact_bonus(actor: Dictionary, target: Dictionary, now: float, root_id: String) -> float:
    var row: Dictionary = actor.get("r24_dot_artifact",{})
    if row.is_empty() or root_id.is_empty() or str(row.get("target","")) != str(target.get("id","")):
        return 0.0
    var used_root := str(row.get("root",""))
    if (used_root.is_empty() and now < float(row.get("until",-1.0))) or used_root == root_id:
        return clampf(float(row.get("bonus",0.0)),0.0,0.116)
    return 0.0

static func commit_dot_artifact(actor: Dictionary, root_id: String) -> void:
    var row: Dictionary = actor.get("r24_dot_artifact",{})
    if not row.is_empty() and str(row.get("root","")).is_empty() and not root_id.is_empty():
        row["root"] = root_id
        actor["r24_dot_artifact"] = row

# Hộ Thân: only real incoming direct HP loss at <=40% HP; one use.
static func ready_talisman_ward(actor: Dictionary, damage: float) -> Dictionary:
    if str(actor.get("side","")) != "disciple" or bool(actor.get("is_v63_summon",false)) or damage <= 0.0 or float(actor.get("hp",0.0)) <= 0.0 or float(actor.get("max_hp",0.0)) <= 0.0 or float(actor["hp"]) > 0.4*float(actor["max_hp"]):
        return {}
    for entry in actor.get("r24_context_effects",[]):
        if not entry is Dictionary or str(entry.get("channel","")) != "talisman" or str(entry.get("group","")) != "design.phu.02":
            continue
        var item_id := str(entry.get("item_id",""))
        var row: Dictionary = talisman_catalogue().get(str(entry.get("variant","")),{})
        if not item_id.is_empty() and str(row.get("group","")) == "design.phu.02" and not actor.get("r24_talisman_spent",{}).has(item_id):
            return entry
    return {}

static func commit_talisman_ward(actor: Dictionary, entry: Dictionary) -> void:
    if entry.is_empty():
        return
    var spent: Dictionary = actor.get("r24_talisman_spent",{})
    spent[str(entry["item_id"])] = str(entry["variant"])
    actor["r24_talisman_spent"] = spent


# Cumulative use counts per immutable crafted item in the existing battle snapshot.
static func ready_talisman(actor: Dictionary, group: String, now: float) -> Dictionary:
    if str(actor.get("side","")) != "disciple" or bool(actor.get("is_v63_summon",false)) or float(actor.get("hp",0.0)) <= 0.0 or now < float(actor.get("r24_talisman_ready",{}).get(group,-1.0)):
        return {}
    for entry in actor.get("r24_context_effects",[]):
        if not entry is Dictionary or str(entry.get("channel","")) != "talisman" or str(entry.get("group","")) != group:
            continue
        var id := str(entry.get("item_id",""))
        var row: Dictionary = talisman_catalogue().get(str(entry.get("variant","")),{})
        if id.is_empty() or str(row.get("group","")) != group:
            continue
        var used: Dictionary = actor.get("r24_talisman_usage",{}).get(id,{})
        if int(used.get("count",0)) < clampi(int(entry.get("charges",0)),0,int(row["charges"])):
            return entry
    return {}

static func commit_talisman(actor: Dictionary, entry: Dictionary, now: float) -> bool:
    if entry.is_empty():
        return false
    var group := str(entry.get("group",""))
    var ready := ready_talisman(actor,group,now)
    if ready.is_empty() or str(ready.get("item_id","")) != str(entry.get("item_id","")):
        return false
    var id := str(ready["item_id"])
    var row: Dictionary = talisman_catalogue()[str(ready["variant"])]
    var journal: Dictionary = actor.get("r24_talisman_usage",{})
    var previous: Dictionary = journal.get(id,{})
    journal[id] = {"variant":str(ready["variant"]),"count":int(previous.get("count",0))+1}
    actor["r24_talisman_usage"] = journal
    var cooldowns: Dictionary = actor.get("r24_talisman_ready",{})
    cooldowns[group] = now+float(row["icd"])
    actor["r24_talisman_ready"] = cooldowns
    return true


# R24 only: explicit finite hostile root-status check. The existing chance
# evaluator owns the probability formula; guaranteed/immune effects never
# consume special gear. No new status family, no tier promotion.
# Contextual status sources are evaluated only for a genuine resistible
# hostile status attempt. Global stat sources are already in the snapshot.
static func status_context_bonus(actor: Dictionary, other: Dictionary, channel: String, effect: String, element: String, incoming: bool, effect_tier: String = "") -> float:
    var total := 0.0
    if effect.is_empty() or str(actor.get("side","")) != "disciple" or str(other.get("side","")) != "monster":
        return total
    var elite := str(other.get("tier","")) in ["elite","boss"]
    var boss := str(other.get("tier","")) == "boss"
    for entry in actor.get("r24_context_effects",[]):
        if not entry is Dictionary or str(entry.get("channel","")) != channel:
            continue
        var applies := false
        match str(entry.get("condition","")):
            "incoming boss debuff": applies = incoming and boss and channel == "effect_resistance"
            "incoming slow": applies = incoming and effect == "slow" and channel == "effect_resistance"
            "elite or boss encounter": applies = incoming and elite and channel == "effect_resistance"
            "owned debuff vs elite": applies = not incoming and elite and channel == "effect_hit"
            "water/ice": applies = not incoming and element in ["water","ice"] and channel == "effect_hit"
            "incoming control reduction","incoming resistible control": applies = incoming and effect in ["slow","stun","knockback"] and channel == "control_duration"
            "incoming slow reduction": applies = incoming and effect == "slow" and channel == "control_duration"
            "incoming control or seal, only matching allowed tier":
                applies = incoming and effect in ["slow","stun","knockback","seal"] and channel == "control_duration" and effect_tier in ["human","immortal","divine"] and effect_tier == str(entry.get("effect_tier",""))
            "incoming seal of eligible tier reduction":
                applies = incoming and effect == "seal" and channel == "control_duration" and effect_tier in ["human","immortal","divine"] and effect_tier == str(entry.get("effect_tier",""))
            "owned eligible slow/chill": applies = not incoming and effect == "slow" and channel == "control_duration"
            "owned eligible debuff": applies = not incoming and effect in ["slow","mark"] and channel == "control_duration"
        var value := float(entry.get("value",0.0))
        if applies and is_finite(value):
            total += value
    return total

static func status_check_plan(caster: Dictionary, target: Dictionary, effect: String, tier: String, element: String, skill_id: String, root_id: String, now: float, base_probability: float = 1.0) -> Dictionary:
    if effect not in ["slow","mark","poison"] or tier not in ["human","immortal","divine"] or float(target.get("hp",0.0)) <= 0.0 or str(caster.get("side","")) == str(target.get("side","")):
        return {"check":false}
    if bool(caster.get("is_v63_summon",false)) or bool(target.get("is_v63_summon",false)):
        return {"check":false}
    var owned: bool = str(caster.get("side","")) == "disciple" and bool(caster.get("r24_earned_practice",false)) and not root_id.is_empty() and caster.get("v63_skill_loadout",[]).has(skill_id)
    var incoming := str(caster.get("side","")) == "monster" and str(target.get("side","")) == "disciple" and bool(target.get("r24_earned_practice",false)) and not str(caster.get("v63_boss_id","")).is_empty()
    if not owned and not incoming:
        return {"check":false}
    var attack: Dictionary = caster.get("stats",{}).duplicate(true)
    var defense: Dictionary = target.get("stats",{}).duplicate(true)
    var hit_phu: Dictionary = {}
    var resist_cv: Dictionary = {}
    var hit_artifact: Dictionary = {}
    # The prior ordinary root status was unconditional; use 1.0 as its
    # authored base probability under R24 only. Existing resistance and
    # hit stats now participate. Guaranteed mechanics stay outside this hook.
    if owned:
        attack["effect_hit"] = float(attack.get("effect_hit",0.0))+status_context_bonus(caster,target,"effect_hit",effect,element,false)
    if incoming:
        defense["effect_resistance"] = float(defense.get("effect_resistance",0.0))+status_context_bonus(target,caster,"effect_resistance",effect,element,true)
    var before := CombatStatsV2.ordinary_status_chance(base_probability,attack,defense)
    if owned:
        var phu := ready_talisman(caster,"design.phu.11",now)
        if not phu.is_empty() and str(phu.get("effect_tier","")) == tier:
            attack["effect_hit"] = float(attack.get("effect_hit",0.0))+0.08
            hit_phu = phu
        if element in ["water","ice"]:
            var artifact := ready_artifact(caster,["design.phapbao.06"],now,root_id)
            if not artifact.is_empty() and str(artifact.get("effect_tier","")) == tier:
                attack["effect_hit"] = float(attack.get("effect_hit",0.0))+0.10*float(artifact["magnitude"])
                hit_artifact = artifact
    if incoming:
        var imprint := ready_chanvan(target,"design.chanvan.05",now)
        if not imprint.is_empty() and str(imprint.get("effect_tier","")) == tier:
            defense["effect_resistance"] = float(defense.get("effect_resistance",0.0))+0.12
            resist_cv = imprint
    var after := CombatStatsV2.ordinary_status_chance(base_probability,attack,defense)
    # Don't spend a finite charge/cooldown when probability is already capped.
    if is_equal_approx(before,after):
        hit_phu = {}
        hit_artifact = {}
        resist_cv = {}
    return {"check":true,"chance":after,"base_chance":before,"phu":hit_phu,"artifact":hit_artifact,"chanvan":resist_cv}

static func commit_status_check(caster: Dictionary, target: Dictionary, plan: Dictionary, now: float, root_id: String) -> void:
    if not bool(plan.get("check",false)):
        return
    var phu: Dictionary = plan.get("phu",{})
    if not phu.is_empty():
        commit_talisman(caster,phu,now)
    var artifact: Dictionary = plan.get("artifact",{})
    if not artifact.is_empty():
        commit_artifact(caster,artifact,now,root_id)
    var imprint: Dictionary = plan.get("chanvan",{})
    if not imprint.is_empty():
        commit_chanvan(target,imprint,now)

static func talisman_recovery_amount(actor: Dictionary) -> float:
    var hp := float(actor.get("hp",0.0))
    var maximum := float(actor.get("max_hp",0.0))
    if hp <= 0.0 or maximum <= 0.0 or hp > 0.35*maximum or str(actor.get("v63_blood_mode","")) in ["blood_ma","blood_covenant"]:
        return 0.0
    return minf(maximum-hp,maximum*0.08)

static func _talisman_applied_count(item: Dictionary, encounter: String) -> int:
    return int(item.get("use_count",0)) if str(item.get("use_encounter","")) == encounter else 0

# This is the existing encounter checkpoint's consumption ledger, not a
# second save system. Replay of the same actor snapshot cannot consume twice.
static func pending_talisman_uses(state: SimulationState, battle: MapBattleV2) -> bool:
    if not enabled(state) or battle == null:
        return false
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null:
        return false
    var items: Dictionary = site.production_state.get("talismans",{})
    for actor in battle.actors.values():
        if str(actor.get("side","")) != "disciple":
            continue
        for id in actor.get("r24_talisman_spent",{}):
            if items.has(id):
                return true
        for id in actor.get("r24_talisman_usage",{}):
            if items.has(id) and int(actor["r24_talisman_usage"][id].get("count",0)) > _talisman_applied_count(items[id],battle.encounter_id):
                return true
    return false

static func settle_talisman_uses(state: SimulationState, battle: MapBattleV2) -> bool:
    if not pending_talisman_uses(state,battle):
        return true
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var data := site.production_state.duplicate(true)
    var items: Dictionary = data.get("talismans",{})
    for actor in battle.actors.values():
        if str(actor.get("side","")) != "disciple":
            continue
        var owner := StringName(str(actor.get("id","")))
        for id in actor.get("r24_talisman_spent",{}):
            if not items.has(id):
                continue
            var item: Dictionary = items[id]
            if not state.disciples.has(owner) or str(state.disciples[owner].active_pve_encounter_id) != battle.encounter_id or not talisman_valid(item) or str(item["id"]) != str(id) or str(item["owner_id"]) != str(owner) or str(item["variant"]) != str(actor["r24_talisman_spent"][id]):
                return false
            items.erase(id)
        for id in actor.get("r24_talisman_usage",{}):
            if not items.has(id):
                continue
            var item: Dictionary = items[id]
            var usage: Dictionary = actor["r24_talisman_usage"][id]
            var count := int(usage.get("count",0))
            var previous := _talisman_applied_count(item,battle.encounter_id)
            if count <= previous:
                continue
            if not state.disciples.has(owner) or str(state.disciples[owner].active_pve_encounter_id) != battle.encounter_id or not talisman_valid(item) or str(item["id"]) != str(id) or str(item["owner_id"]) != str(owner) or str(item["variant"]) != str(usage.get("variant","")) or count-previous > int(item["charges"]):
                return false
            item["charges"] = int(item["charges"])-(count-previous)
            item["use_encounter"] = battle.encounter_id
            item["use_count"] = count
            var row: Dictionary = talisman_catalogue()[str(item["variant"])]
            if int(item["charges"]) == 0 and str(row["mode"]) == "consumable":
                items.erase(id)
            else:
                items[id] = item
    data["talismans"] = items
    site.production_state = data
    state.building_event_count += 1
    return true

static func rare_routes() -> Dictionary:
    if _rare_routes.is_empty():
        var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/equipment/r24_rare_routes.json"))
        if parsed is Dictionary:
            _rare_routes = parsed
    return _rare_routes

static func chase_grade(roll: float) -> int:
    return 8 if roll < 60.0 else (9 if roll < 88.0 else (10 if roll < 98.0 else (11 if roll < 99.8 else 12)))

# Called only after the canonical victorious claim commits. One shared
# deterministic pool, one new template right, no material or currency payout.
static func record_boss_blueprint(state: SimulationState, spawn_data: Dictionary, battle: MapBattleV2) -> String:
    if not enabled(state) or battle == null or battle.active or battle.outcome != "win" or battle.world_mode:
        return ""
    if not state.sect.v2_pve_reward_claims.has(battle.encounter_id) or str(spawn_data.get("encounter_id","")) != battle.encounter_id:
        return ""
    var boss_id := str(spawn_data.get("v63_boss_id",""))
    var local_id := str(spawn_data.get("r24_local_leader_id",""))
    var matching_realm := 0
    var probability := 0.0
    var defeated := false
    if not local_id.is_empty():
        var region := str(spawn_data.get("region_id",""))
        var leader := HuntingMapV2.local_leader(region)
        if int(spawn_data.get("r24_local_leader_version",0)) != 1 or str(leader.get("id","")) != local_id or not boss_id.is_empty():
            return ""
        var canonical := HuntingMapV2.spawn(region,int(spawn_data.get("level",0)),battle.encounter_id,int(spawn_data.get("reward_seed",0)),true)
        if not bool(canonical.get("ok",false)) or str(canonical.get("r24_local_leader_id","")) != local_id:
            return ""
        var expected: Dictionary = canonical["monsters"][0]
        var actual: Dictionary = battle.actors.get(str(expected["id"]),{})
        defeated = str(actual.get("side","")) == "monster" and str(actual.get("tier","")) == "boss" and str(actual.get("species_id","")) == str(expected["species_id"]) and is_equal_approx(float(actual.get("max_hp",0.0)),float(expected["stats"]["max_hp"])) and float(actual.get("hp",1.0)) <= 0.0
        matching_realm = int(leader["realm"])
        var route: Dictionary = rare_routes().get(str(matching_realm),{})
        if str(route.get("local_leader","")) != local_id:
            return ""
        probability = float(leader["blueprint_probability"])
        boss_id = local_id
    else:
        if int(spawn_data.get("v63_boss_scale_version",0)) != 1 or boss_id.is_empty() or V63HumanSkillCombatSystem.boss_definition(boss_id).is_empty():
            return ""
        for actor in battle.actors.values():
            if str(actor.get("side","")) == "monster" and str(actor.get("v63_boss_id","")) == boss_id and float(actor.get("hp",1.0)) <= 0.0:
                defeated = true
                break
        for tier in rare_routes():
            var named_route: Dictionary = rare_routes()[tier]
            if named_route.get("bosses",[]).has(boss_id):
                matching_realm = int(tier)
                probability = float(named_route.get("probability",0.0))
                break
    if not defeated or matching_realm <= 0:
        return ""
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE:
        return ""
    var snapshot := site.production_state.duplicate(true)
    var claims: Dictionary = snapshot.get("rare_boss_claims",{})
    if claims.has(battle.encounter_id):
        return ""
    var books: Dictionary = snapshot.get("rare_blueprints",{})
    var options: Array = []
    var all := templates()
    for template_id in all:
        if int(all[template_id]["realm"]) == matching_realm and not books.has(str(template_id)):
            options.append(str(template_id))
    for variant_id in chanvan_catalogue():
        if int(chanvan_catalogue()[variant_id]["realm"]) == matching_realm and not books.has(str(variant_id)):
            options.append(str(variant_id))
    options.sort()
    var rng := RandomNumberGenerator.new()
    rng.seed = (str(state.seed)+":"+battle.encounter_id+":rare_blueprint").hash()
    var selected := ""
    if rng.randf() < probability and not options.is_empty():
        selected = str(options[rng.randi_range(0,options.size()-1)])
        books[selected] = {"encounter_id":battle.encounter_id,"boss_id":boss_id}
    claims[battle.encounter_id] = selected
    snapshot["rare_blueprints"] = books
    snapshot["rare_boss_claims"] = claims
    site.production_state = snapshot
    state.building_event_count += 1
    return selected

const QUALITY_SCHEMA := EnhancementV2.QUALITY_SCHEMA
const SIX_NAMES := ["Phàm phẩm","Lương phẩm","Thượng phẩm","Cực phẩm","Tuyệt phẩm","Thần phẩm"]
const SIX_BASE := [1.0,1.08,1.17,1.27,1.38,1.495]
const SIX_AFFIX := [1.0,1.05,1.10,1.15,1.20,1.275]
const SIX_NORMAL := [0,2,3,4,5,6]
const SIX_RARE := [0,0,0,1,1,2]
const OLD_TO_SIX := [1,2,2,3,3,4,4,5,5,6,6,6]
const SIX_XP_ANCHOR := EnhancementV2.SIX_XP_ANCHOR

static func six_grade(old_grade: int) -> int:
    return int(OLD_TO_SIX[old_grade-1]) if old_grade >= 1 and old_grade <= 12 else 0

static func current_quality(item: Dictionary) -> bool:
    return int(item.get("r24_quality_schema",0)) == QUALITY_SCHEMA

static func xp_grade(item: Dictionary) -> int:
    return EnhancementV2.xp_grade(item)

static func quality_key(grade: int, six: bool) -> String:
    return ("r24_grade6_%d" if six else "r24_grade_%d")%grade

# Better craftsmen shift the percentile, never bypass the paid basic /
# specialized / rare-chase material and blueprint gates.
static func craft_quality_roll(seed: int, job_id: String, factor: float = 0.0) -> float:
    if factor <= 0.0:
        return float(posmod((str(seed)+":"+job_id).hash(),10000))/100.0
    var roll := ProfessionModifierSystem.production_roll(seed,job_id,"forge")
    return minf(99.9999,100.0*(1.0-pow(1.0-roll,clampf(factor,0.75,2.5))))

static func new_grade(roll: float, distribution: String) -> int:
    if distribution == "chase":
        return 4 if roll < 60.0 else (5 if roll < 95.0 else 6)
    if distribution == "specialized":
        return 3 if roll < 55.0 else (4 if roll < 90.0 else 5)
    return 1 if roll < 70.0 else (2 if roll < 95.0 else 3)

static func make_earned_item(template_id: String, grade: int, id: String, source_kind: String, receipt: String, seed_key: String, six: bool = true) -> Dictionary:
    var row := definition(template_id)
    if row.is_empty() or id.is_empty() or receipt.is_empty() or source_kind not in ["craft","loot"] or grade < 1 or grade > (6 if six else 12):
        return {}
    var result := {"id":id,"recipe_id":template_id,"name":row["name"],"slot":row["slot"],
        "quality":quality_key(grade,six),"path":"","element":"","stats":flat_stats(row,grade,0,six),
        "price":int(row["value"]),"location":"storage","owner_id":"","r24_earned":true,
        "r24_grade":grade,"r24_enhancement":0,"weapon_family":row["weapon_family"],
        "r24_affixes":roll_global_affixes(str(row["slot"]),grade,seed_key,six),
        "r24_source_kind":source_kind,"r24_source_receipt":receipt}
    if source_kind == "craft":
        result["r24_craft_job"] = receipt
    if six:
        result["r24_quality_schema"] = QUALITY_SCHEMA
        EnhancementV2.write_progress(result,0,0,{})
    return result if valid_item(result) else {}

# Convert only a validated historical instance. Pending paid jobs retain
# their old grade until settlement; the loader calls migrate_unreserved_items
# after reconstructing all forge reservations.
static func migrate_quality(item: Dictionary) -> bool:
    if current_quality(item) or not bool(item.get("r24_earned",false)):
        return true
    if not valid_item(item):
        return false
    var row := definition(str(item["recipe_id"]))
    var old := int(item["r24_grade"])
    var grade := six_grade(old)
    var old_profile := _affix_grade(old)
    var next_profile := _affix_grade(grade,true)
    var previous := enhancement_progress(item)
    var copy := item.duplicate(true)
    var lines: Array = copy.get("r24_affixes",[])
    var defs: Dictionary = affix_catalogue().get("lines",{})
    for line in lines:
        var definition_row: Dictionary = defs[str(line["id"])]
        var old_factor := float(old_profile["affix_value_factor"])*float(definition_row["sign"])
        var low := float(definition_row["min_magnitude"])
        var high := float(definition_row["max_magnitude"])
        var u := 0.0 if is_equal_approx(low,high) else clampf((float(line["value"])/old_factor-low)/(high-low),0.0,1.0)
        line["value"] = lerpf(low,high,u)*float(next_profile["affix_value_factor"])*float(definition_row["sign"])
        line["percentile"] = u
    copy["r24_quality_schema"] = QUALITY_SCHEMA
    copy["r24_grade"] = grade
    copy["quality"] = quality_key(grade,true)
    var old_level := int(copy["r24_enhancement"])
    var realm_id := int(row["realm"])
    var new_anchor := xp_grade(copy)
    var old_floor := EnhancementV2.xp_threshold(realm_id,old,old_level)
    var new_floor := EnhancementV2.xp_threshold(realm_id,new_anchor,old_level)
    var surplus := maxi(0,int(previous["xp"])-old_floor)
    var xp := maxi(int(previous["xp"]),new_floor+surplus)
    var cap := EnhancementV2.xp_threshold(realm_id,new_anchor,25)+EnhancementV2.crystal_xp(EnhancementV2.material_tier(realm_id))-1
    if xp > cap:
        copy["r24_migration_remainder"] = int(copy.get("r24_migration_remainder",0))+xp-cap
    xp = mini(xp,cap)
    var new_level := EnhancementV2.level_for_xp(realm_id,new_anchor,xp)
    copy["r24_enhancement"] = new_level
    copy["stats"] = flat_stats(row,grade,new_level,true)
    EnhancementV2.write_progress(copy,xp,mini(int(previous["portable"]),xp),previous["stock"])
    if not valid_item(copy):
        return false
    item.clear()
    item.merge(copy)
    return true

static func migrate_unreserved_items(state: SimulationState) -> bool:
    for id in state.sect.equipment_items:
        var item: Dictionary = state.sect.equipment_items[id]
        if bool(item.get("r24_earned",false)) and not current_quality(item) and not item_reserved(state,str(id)):
            if not migrate_quality(item):
                return false
    return true

# EQ08: pure, deterministic loot planning. Only the existing verified
# victory and HP0 transaction owners call delivery; no separate reward API.
const LOOT_CHANCES := [0.005,0.05,0.25,0.60,1.0]
const LOOT_GRADES := [[85,15,0,0,0,0],[35,40,20,5,0,0],[0,45,40,13,2,0],[0,0,55,30,13,2],[0,0,0,65,30,5]]
const LOOT_SET_CHANCE := [0.0,0.05,0.15,0.35,0.60]
static var _loot_pools: Dictionary = {}

static func _loot_pool(realm_id: int, slot: String, set_piece: bool) -> Array:
    var key := "%d:%s:%s"%[realm_id,slot,str(set_piece)]
    if not _loot_pools.has(key):
        var source: Dictionary = set_templates() if set_piece else catalogue().get("gear",{})
        var options: Array = []
        for id in source:
            var row: Dictionary = source[id]
            if int(row["realm"]) == realm_id and str(row["slot"]) == slot:
                options.append(str(id))
        options.sort()
        _loot_pools[key] = options
    return _loot_pools[key]

static func loot_grade(tier: int, roll: int) -> int:
    if tier < 0 or tier >= LOOT_GRADES.size() or roll < 1 or roll > 100:
        return 0
    for i in range(6):
        roll -= int(LOOT_GRADES[tier][i])
        if roll <= 0:
            return i+1
    return 0

static func loot_tier(mob: Dictionary) -> int:
    match str(mob.get("tier","")):
        "normal": return 0
        "elite": return 1
        # Existing generic/local leaders have no proven higher boss rank.
        # Never infer rank from difficulty or name.
        "boss":
            match str(mob.get("r24_boss_rank","")):
                "dai_yeu": return 3
                "yeu_vuong": return 4
                _: return 2
    return -1

static func plan_equipment_loot(state: SimulationState, region: String, mobs: Array, receipt_prefix: String) -> Dictionary:
    var result := {"ok":true,"gear":{},"budget":state.sect.r24_equipment_loot_budget.duplicate(true),"budget_before":state.sect.r24_equipment_loot_budget.duplicate(true)}
    if not enabled(state) or region.is_empty() or receipt_prefix.is_empty():
        return result
    var budget: Dictionary = result["budget"]
    var hour := floori(float(state.tick)/60.0)
    if int(budget.get("hour",-1)) < hour:
        budget = {"hour":hour,"total":0,"regions":{}}
    # Fail closed for rewound/malformed budget; base loot still settles.
    if int(budget.get("hour",-1)) != hour or not budget.get("regions",{}) is Dictionary:
        return result
    var regions: Dictionary = budget.get("regions",{}).duplicate(true)
    var gear: Dictionary = {}
    for raw in mobs:
        if not raw is Dictionary:
            return {"ok":false,"reason":"invalid_loot_roster"}
        var mob: Dictionary = raw
        var realm_id := int(mob.get("realm_index",0))
        var mob_id := str(mob.get("id",""))
        var tier := loot_tier(mob)
        if bool(mob.get("v63_summon_no_reward",false)) or not str(mob.get("v63_summon_parent","")).is_empty():
            continue
        if realm_id < 1 or realm_id > 30 or mob_id.is_empty() or tier < 0:
            continue
        if tier < 2 and (int(budget.get("total",0)) >= 24 or int(regions.get(region,0)) >= 6):
            continue
        var receipt := receipt_prefix+":"+mob_id
        var id := "r24_loot:"+receipt
        if state.sect.equipment_items.has(id) or gear.has(id):
            return {"ok":false,"reason":"equipment_loot_identity_collision"}
        var rng := GameRng.new(int(hash(str(state.seed)+":"+receipt+":equipment")))
        if not rng.chance(float(LOOT_CHANCES[tier])):
            continue
        var slots := EquipmentSystem.R24_SLOTS
        var slot := str(slots[rng.randi_range(0,slots.size()-1)])
        var set_piece := rng.chance(float(LOOT_SET_CHANCE[tier]))
        var options := _loot_pool(realm_id,slot,set_piece)
        if options.is_empty() and set_piece:
            options = _loot_pool(realm_id,slot,false)
        if options.is_empty():
            return {"ok":false,"reason":"equipment_loot_pool_missing"}
        var template := str(options[rng.randi_range(0,options.size()-1)])
        var grade := loot_grade(tier,rng.randi_range(1,100))
        var item := make_earned_item(template,grade,id,"loot",receipt,str(state.seed)+":"+receipt)
        if item.is_empty():
            return {"ok":false,"reason":"equipment_loot_invalid_instance"}
        gear[id] = item
        if tier < 2:
            budget["total"] = int(budget.get("total",0))+1
            regions[region] = int(regions.get(region,0))+1
    budget["regions"] = regions
    result["gear"] = gear
    result["budget"] = budget
    return result

# Caller has already authenticated the kill/victory and committed the existing
# material/EXP transaction. Dictionary insertion is the final infallible step.
static func deliver_equipment_loot(state: SimulationState, plan: Dictionary) -> Array:
    var ids: Array = []
    if not bool(plan.get("ok",false)):
        return ids
    var gear: Dictionary = plan.get("gear",{})
    if plan.has("budget_before") and not persisted_values_match(plan["budget_before"],state.sect.r24_equipment_loot_budget):
        return ids
    for id in gear:
        var item = gear[id]
        if state.sect.equipment_items.has(id) or not item is Dictionary or not valid_item(item) or str(item.get("id","")) != str(id) or str(item.get("r24_source_kind","")) != "loot" or str(id) != "r24_loot:"+str(item.get("r24_source_receipt","")) or str(item.get("location","")) != "storage" or not str(item.get("owner_id","")).is_empty():
            return ids
    for id in gear:
        if not state.sect.equipment_items.has(id):
            state.sect.equipment_items[id] = gear[id].duplicate(true)
            state.sect.equipment_event_count += 1
            ids.append(str(id))
    if plan.has("budget"):
        state.sect.r24_equipment_loot_budget = Dictionary(plan["budget"]).duplicate(true)
    return ids

static func catalogue() -> Dictionary:
    if _catalog.is_empty():
        var parsed = JSON.parse_string(FileAccess.get_file_as_string(DATA))
        if parsed is Dictionary:
            _catalog = parsed
    return _catalog

static func affix_catalogue() -> Dictionary:
    if not _affix_loaded:
        _affix_loaded = true
        var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/equipment/r24_earned_affixes.json"))
        if parsed is Dictionary:
            _affix_catalog = parsed
    return _affix_catalog

static func _affix_source(line: Dictionary, magnitude: float, source_id: String) -> Dictionary:
    var mode := str(line.get("unit",""))
    if str(line.get("channel","")) == "crit_damage":
        mode = "multiplier_add"
    elif mode == "remaining_damage_fraction":
        mode = "remaining_reduction"
    var channel := str(line.get("channel",""))
    if channel == "elemental_resistance" and CombatStatsV2.ELEMENTS.has(str(line.get("condition",""))):
        channel += "/"+str(line["condition"])
    return {"source_id":source_id,"channel":channel,"mode":mode,"value":magnitude}

# Global sources are only unconditional or element-specific resistance keys.
static func special_affix_binding(item_id: String, line: Dictionary) -> String:
    if item_id.is_empty():
        return ""
    var condition := str(line.get("condition",""))
    var key := (item_id+"/"+str(line.get("id",""))).sha256_text()
    var index := key.substr(0,7).hex_to_int()
    if condition == "matching authored element":
        return str(CombatStatsV2.ELEMENTS[index%CombatStatsV2.ELEMENTS.size()])
    if condition == "owned tagged skill":
        return "active" if index%2 == 0 else "ultimate"
    return ""

static func _global_affix(line: Dictionary) -> bool:
    var condition := str(line.get("condition",""))
    return (condition == "always" or (str(line.get("channel","")) == "elemental_resistance" and CombatStatsV2.ELEMENTS.has(condition))) and CombatStatsV2.valid_source(_affix_source(line,float(line.get("min_magnitude",0.0)),"check"))

static func _context_affix(line: Dictionary) -> bool:
    var channel := str(line.get("channel",""))
    var condition := str(line.get("condition",""))
    if channel == "direct_damage":
        return condition in ["direct skill","target HP<=35%","target has own debuff","target defense-down","owned counter skill","owned counter skill vs elite"]
    if channel == "basic_attack_damage":
        return condition in ["basic","basic vs elite"]
    if channel == "crit_damage":
        return condition in ["direct hit","direct owned weapon skill vs target HP<=35%"]
    if channel == "damage_reduction":
        return condition in ["direct hit","self HP<=35%","elite/boss direct hit","direct hit while guarding","direct hit after actual mobility skill 3s"]
    if channel == "effect_resistance":
        return condition in ["incoming boss debuff","incoming slow"]
    if channel == "effect_hit":
        return condition == "owned debuff vs elite"
    if channel == "control_duration":
        return condition in ["incoming control reduction","incoming slow reduction","owned eligible debuff","incoming seal of eligible tier reduction"]
    if channel == "dot_potency":
        return condition in ["owned DoT","owned DoT vs elite"]
    if channel == "move_speed":
        return condition in ["after actual displacement 3s","after actual owned displacement 3s"]
    if channel == "skill_effect":
        return condition in ["metal","wood","water","fire","earth","wind skill","owned wind skill vs chilled target","matching owned weapon skill","owned weapon skill vs elite/boss","owned cast skill","owned cast skill vs elite","owned hand skill","owned guard skill","owned debuff","owned mobility","actual mobility skill","owned real counter matchup","matching authored element","owned cleanse magnitude not tier","owned real synergy","owned tagged skill"]
    if channel == "cast_speed":
        return condition == "owned mobility skill"
    return false

static func _support_affix(line: Dictionary) -> bool:
    var channel := str(line.get("channel",""))
    var condition := str(line.get("condition",""))
    return (channel == "healing_received" and condition in ["always","actual healing","self HP<=35%","self HP<=20%"]) or (channel == "healing_done" and condition in ["owned healing","ally HP<=35%"]) or (channel == "shield_effect" and condition in ["owned guard shield","owned shield skill","owned shield","ally HP<=35%","owned guard skill","owned guard at HP<=35%"])

static func _forge_affix(line: Dictionary) -> bool:
    return str(line.get("pool","")) == "C" and str(line.get("condition","")) in ["one eligible forging job","one eligible alchemy job","one eligible herbalism job","one eligible mining job","one eligible talisman job","one eligible formation job"] and str(line.get("channel","")) in ["profession_work_speed","profession_xp"]

static func _affix_supported(line: Dictionary) -> bool:
    return (str(line.get("pool","")) in ["A","B","rare"] and (_global_affix(line) or _context_affix(line) or _support_affix(line) or (str(line.get("channel","")) == "elemental_resistance" and str(line.get("condition","")) == "matching authored element"))) or _forge_affix(line)

static func _affix_grade(grade: int, six: bool = false) -> Dictionary:
    if six:
        if grade < 1 or grade > 6:
            return {}
        return {"normal":SIX_NORMAL[grade-1],"rare":SIX_RARE[grade-1],"affix_value_factor":SIX_AFFIX[grade-1]}
    var grades: Array = affix_catalogue().get("grades",[])
    if grade < 1 or grade > grades.size():
        return {}
    return grades[grade-1]

static func roll_global_affixes(slot: String, grade: int, identity: String, six: bool = false) -> Array:
    var profile := _affix_grade(grade,six)
    var capacity := int(profile.get("normal",0))
    var defs: Dictionary = affix_catalogue().get("lines",{})
    var pool: Array = []
    for id in defs:
        var line: Dictionary = defs[id]
        if str(line.get("slot","")) == slot and grade >= (six_grade(int(line.get("minimum_grade",99))) if six else int(line.get("minimum_grade",99))) and _affix_supported(line) and str(line.get("pool","")) != "rare" and int(line.get("weight",0)) > 0:
            pool.append(str(id))
    pool.sort()
    var result: Array = []
    var rng := RandomNumberGenerator.new()
    rng.seed = (identity+":affix").hash()
    while result.size() < capacity and not pool.is_empty():
        var total := 0
        for id in pool:
            total += int(defs[id]["weight"])
        var roll := rng.randi_range(1,total)
        var selected := 0
        for i in range(pool.size()):
            roll -= int(defs[pool[i]]["weight"])
            if roll <= 0:
                selected = i
                break
        var id := str(pool.pop_at(selected))
        var line: Dictionary = defs[id]
        var value := rng.randf_range(float(line["min_magnitude"]),float(line["max_magnitude"]))*float(profile["affix_value_factor"])*float(line["sign"])
        var entry := {"id":id,"value":value}
        if six:
            var factor := float(profile["affix_value_factor"])*float(line["sign"])
            var minimum := float(line["min_magnitude"])
            var maximum := float(line["max_magnitude"])
            entry["percentile"] = 0.0 if is_equal_approx(minimum,maximum) else clampf((value/factor-minimum)/(maximum-minimum),0.0,1.0)
        result.append(entry)
        var general_count := 0
        for rolled_entry in result:
            if str(defs[rolled_entry["id"]]["pool"]) == "A":
                general_count += 1
        if general_count >= 2:
            for candidate in pool.duplicate():
                if str(defs[candidate]["pool"]) == "A":
                    pool.erase(candidate)
    # Independent rare capacity; existing ordinary roll seed/order is retained.
    var rare_pool: Array = []
    for id in defs:
        var line: Dictionary = defs[id]
        if str(line.get("slot","")) == slot and str(line.get("pool","")) == "rare" and grade >= (six_grade(int(line.get("minimum_grade",99))) if six else int(line.get("minimum_grade",99))) and _affix_supported(line) and int(line.get("weight",0)) > 0:
            rare_pool.append(str(id))
    rare_pool.sort()
    rng.seed = (identity+":rare_affix").hash()
    for _i in range(int(profile.get("rare",0))):
        if rare_pool.is_empty():
            break
        var total := 0
        for id in rare_pool:
            total += int(defs[id]["weight"])
        var roll := rng.randi_range(1,total)
        var selected := 0
        for i in range(rare_pool.size()):
            roll -= int(defs[rare_pool[i]]["weight"])
            if roll <= 0:
                selected = i
                break
        var id := str(rare_pool.pop_at(selected))
        var line: Dictionary = defs[id]
        var value := rng.randf_range(float(line["min_magnitude"]),float(line["max_magnitude"]))*float(profile["affix_value_factor"])*float(line["sign"])
        var entry := {"id":id,"value":value}
        if six:
            var factor := float(profile["affix_value_factor"])*float(line["sign"])
            var minimum := float(line["min_magnitude"])
            var maximum := float(line["max_magnitude"])
            entry["percentile"] = 0.0 if is_equal_approx(minimum,maximum) else clampf((value/factor-minimum)/(maximum-minimum),0.0,1.0)
        result.append(entry)
    return result

static func valid_affixes(item: Dictionary, row: Dictionary, grade: int) -> bool:
    var raw = item.get("r24_affixes",[])
    if not raw is Array:
        return false
    var six := current_quality(item)
    var profile := _affix_grade(grade,six)
    if profile.is_empty():
        return false
    if raw.size() > int(profile.get("normal",0))+int(profile.get("rare",0)):
        return false
    var seen: Dictionary = {}
    var general_count := 0
    var rare_count := 0
    var normal_count := 0
    var defs: Dictionary = affix_catalogue().get("lines",{})
    for entry in raw:
        if not entry is Dictionary or not entry.has("value"):
            return false
        var id := str(entry.get("id",""))
        var line: Dictionary = defs.get(id,{})
        if seen.has(id) or not _affix_supported(line) or str(line.get("slot","")) != str(row["slot"]) or grade < (six_grade(int(line.get("minimum_grade",99))) if six else int(line.get("minimum_grade",99))):
            return false
        var value := float(entry["value"])
        var factor := float(profile["affix_value_factor"])*float(line["sign"])
        var low := float(line["min_magnitude"])*factor
        var high := float(line["max_magnitude"])*factor
        if not is_finite(value) or value < minf(low,high)-0.000001 or value > maxf(low,high)+0.000001:
            return false
        if six and entry.has("percentile"):
            var percentile := float(entry["percentile"])
            if not is_finite(percentile) or percentile < 0.0 or percentile > 1.0 or absf(value-lerpf(low,high,percentile)) > 0.000001:
                return false
        if entry.has("locked") and not entry["locked"] is bool:
            return false
        if str(line["pool"]) == "rare":
            rare_count += 1
            if rare_count > int(profile.get("rare",0)):
                return false
        else:
            normal_count += 1
            if normal_count > int(profile.get("normal",0)):
                return false
        if str(line["pool"]) == "A":
            general_count += 1
            if general_count > 2:
                return false
        seen[id] = true
    return true

static func item_affix_sources(item: Dictionary) -> Array:
    var result: Array = []
    if not valid_item(item):
        return result
    var defs: Dictionary = affix_catalogue().get("lines",{})
    for entry in item.get("r24_affixes",[]):
        var id := str(entry["id"])
        var line: Dictionary = defs[id]
        if str(line.get("channel","")) == "elemental_resistance" and str(line.get("condition","")) == "matching authored element":
            var bound := line.duplicate(true)
            bound["condition"] = special_affix_binding(str(item["id"]),line)
            if _global_affix(bound):
                result.append(_affix_source(bound,float(entry["value"]),"r24/affix/"+str(item["id"])+"/"+id))
        elif _global_affix(line):
            result.append(_affix_source(line,float(entry["value"]),"r24/affix/"+str(item["id"])+"/"+id))
    result.append_array(EnhancementV2.item_sources(str(item["id"]),str(item["slot"]),int(item.get("r24_enhancement",0))))
    return result

static func set_catalogue() -> Dictionary:
    if not _sets_loaded:
        _sets_loaded = true
        var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/equipment/r24_earned_sets.json"))
        if parsed is Dictionary:
            _set_catalog = parsed
    return _set_catalog

static func set_templates() -> Dictionary:
    if _set_templates.is_empty():
        var ordinary: Dictionary = catalogue().get("gear",{})
        var pieces: Dictionary = set_catalogue().get("pieces",{})
        for id in pieces:
            var p: Array = pieces[id]
            var base: Dictionary = ordinary.get(str(p[0]),{})
            if base.is_empty():
                continue
            var row := base.duplicate(true)
            row["name"] = p[1]
            row["set_lineage"] = p[2]
            row["set_generation"] = p[3]
            row["bom"] = p[4].duplicate(true)
            row["seconds"] = int(p[5])
            row["wage_cents"] = p[6].duplicate(true)
            row["value"] = maxi(int(base["value"]),int(p[7]))
            _set_templates[id] = row
    return _set_templates

static func templates() -> Dictionary:
    var all: Dictionary = catalogue().get("gear",{}).duplicate()
    all.merge(set_templates())
    return all

static func definition(id: String) -> Dictionary:
    if id.begins_with("design.set."):
        return set_templates().get(id,{})
    return catalogue().get("gear",{}).get(id,{})
    
# The equipped item recipe is the canonical lineage, not mutable item metadata.
# Only unconditional, registered global combat channels are activated in this lot.
static func equipped_set_effects(state: SimulationState, disciple: DiscipleState) -> Array:
    var groups: Dictionary = {}
    var gear := EquipmentSystem.new()
    for slot in EquipmentSystem.R24_SLOTS:
        var item := gear.equipped_item(state,disciple,slot)
        if not bool(item.get("r24_earned",false)) or not can_equip(disciple,item):
            continue
        var row := definition(str(item["recipe_id"]))
        var lineage := str(row.get("set_lineage",""))
        if lineage.is_empty():
            continue
        var generation := str(row["set_generation"])
        var key := lineage+":"+generation
        var group: Dictionary = groups.get(key,{"lineage":lineage,"generation":generation,"tiers":[]})
        group["tiers"].append(int(row["realm"]))
        groups[key] = group
    var result: Array = []
    for key in groups:
        var group: Dictionary = groups[key]
        var tiers: Array = group["tiers"]
        if tiers.size() < 2:
            continue
        tiers.sort()
        var minimum_realm := maxi(1,maxi(int(tiers.back())-1,realm(disciple)-2))
        var eligible: Array = []
        for tier in tiers:
            if int(tier) >= minimum_realm:
                eligible.append(tier)
        tiers = eligible
        if tiers.size() < 2:
            continue
        var weakest := int(tiers[0])
        var rule: Dictionary = set_catalogue().get("sets",{}).get(group["lineage"],{})
        var scale := float(rule.get("generation_scale",{}).get(group["generation"],0.0))*(1.0+0.01*float((weakest-1)%10))
        for threshold in [2,3,4]:
            if tiers.size() < threshold:
                continue
            var effects: Array = rule.get("thresholds",{}).get(str(threshold),[])
            for i in range(effects.size()):
                var effect: Dictionary = effects[i]
                var scaled := effect.duplicate(true)
                scaled["source_id"] = "r24/set/%s/%d/%d"%[str(key),threshold,i]
                scaled["value"] = float(effect["value"])*scale
                if str(effect.get("condition","")) == "incoming control or seal, only matching allowed tier":
                    scaled["effect_tier"] = str(group["generation"])
                result.append(scaled)
    return result

static func set_combat_sources(state: SimulationState, disciple: DiscipleState) -> Array:
    var result: Array = []
    var levels: Dictionary = {}
    var equipment := EquipmentSystem.new()
    for slot in EquipmentSystem.R24_SLOTS:
        var item := equipment.equipped_item(state,disciple,slot)
        if bool(item.get("r24_earned",false)) and can_equip(disciple,item) and int(definition(str(item["recipe_id"]))["realm"]) >= maxi(1,realm(disciple)-2):
            levels[str(slot)] = int(item.get("r24_enhancement",0))
    result.append_array(EnhancementV2.whole_set_sources(levels))
    for effect in equipped_set_effects(state,disciple):
        if str(effect.get("channel","")) == "elemental_resistance" and str(effect.get("condition","")) == "matching element, each of ten keys":
            for element in CombatStatsV2.ELEMENTS:
                result.append({"source_id":str(effect["source_id"]),"channel":"elemental_resistance/"+element,"mode":"remaining_reduction","value":float(effect["value"])})
        elif str(effect.get("condition","")) == "always":
            var source := _affix_source(effect,float(effect["value"]),str(effect["source_id"]))
            if CombatStatsV2.valid_source(source):
                result.append(source)
    return result

static func equipped_context_effects(state: SimulationState, disciple: DiscipleState) -> Array:
    var result := equipped_set_effects(state,disciple)
    var gear := EquipmentSystem.new()
    var defs: Dictionary = affix_catalogue().get("lines",{})
    for slot in EquipmentSystem.R24_SLOTS:
        var item := gear.equipped_item(state,disciple,slot)
        if not bool(item.get("r24_earned",false)) or not can_equip(disciple,item):
            continue
        var enhancement_proc := EnhancementV2.proc_source(str(item["id"]),str(slot),int(item.get("r24_enhancement",0)))
        if not enhancement_proc.is_empty():
            result.append(enhancement_proc)
        var imprint := str(item.get("r24_chanvan",""))
        if not imprint.is_empty():
            var variant: Dictionary = chanvan_catalogue().get(imprint,{})
            if not variant.is_empty():
                result.append({"source_id":"r24/chanvan/"+str(item["id"]),"channel":"chanvan","group":variant["group"],"icd":float(variant["icd"]),"effect_tier":str(variant.get("effect_tier",""))})
        for entry in item.get("r24_affixes",[]):
            var line: Dictionary = defs.get(str(entry["id"]),{})
            if _context_affix(line) or _support_affix(line) or _forge_affix(line):
                var context := {"source_id":"r24/affix/"+str(item["id"])+"/"+str(entry["id"]),"channel":line["channel"],"condition":line["condition"],"value":float(entry["value"]),"weapon_family":str(item.get("weapon_family",""))}
                var binding := special_affix_binding(str(item["id"]),line)
                if not binding.is_empty():
                    context["binding"] = binding
                if str(line["condition"]) == "incoming seal of eligible tier reduction":
                    var item_realm := int(definition(str(item["recipe_id"])).get("realm",0))
                    if item_realm < 1 or item_realm > 30:
                        continue
                    context["effect_tier"] = "human" if item_realm <= 10 else ("immortal" if item_realm <= 20 else "divine")
                result.append(context)
    result.append_array(equipped_artifacts(state,disciple))
    result.append_array(equipped_talismans(state,disciple))
    return result

# No new combat action, no proc RNG: effects are evaluated only at a real
# direct hit. Conditions that need an unimplemented event remain inert.
static func support_factor(actor: Dictionary, target: Dictionary, channel: String, owned: bool, group_skill: bool = false) -> float:
    var bonus := 0.0
    var self_low := float(actor.get("hp",0.0)) <= 0.35*float(actor.get("max_hp",1.0))
    var ally := str(actor.get("id","")) != str(target.get("id",""))
    var ally_low := ally and float(target.get("hp",0.0)) <= 0.35*float(target.get("max_hp",1.0))
    for effect in actor.get("r24_context_effects",[]):
        if not effect is Dictionary or str(effect.get("channel","")) != channel:
            continue
        var condition := str(effect.get("condition",""))
        var applies := false
        match condition:
            "always","actual healing": applies = true
            "owned eligible recovery except lifesteal": applies = owned
            "self HP<=35%": applies = self_low
            "self HP<=20%": applies = float(actor.get("hp",0.0)) <= 0.2*float(actor.get("max_hp",1.0))
            "owned healing","owned guard shield","owned shield skill","owned shield","owned guard skill": applies = owned
            "owned guard at HP<=35%": applies = owned and self_low
            "owned shield targets ally": applies = owned and ally
            "owned group shield skill","owned group support skill": applies = owned and group_skill
            "ally HP <=35%","ally HP<=35%": applies = owned and ally_low
        if applies and is_finite(float(effect.get("value",0.0))):
            bonus += float(effect["value"])
    return maxf(0.0,1.0+bonus)

# Only the actual paid profession job admission calls this consumer. Do not
# apply to the generic learning multiplier or to an unrelated job.
static func profession_effect_factor(effects: Array, profession: String, channel: String, complex_stage: bool = false) -> float:
    if not profession in ["forging","alchemy","herbalism","mining","talisman","formation"] or not channel in ["profession_work_speed","profession_xp"]:
        return 1.0
    var bonus := 0.0
    for entry in effects:
        if not entry is Dictionary or str(entry.get("channel","")) != channel:
            continue
        var condition := str(entry.get("condition",""))
        if condition not in [profession,"one eligible "+profession+" job"] and not (complex_stage and channel == "profession_work_speed" and condition == profession+" eligible complex active stage"):
            continue
        var value := float(entry.get("value",0.0))
        if is_finite(value):
            bonus += value
    return maxf(0.25,1.0+bonus)

static func paid_profession_factor(state: SimulationState, worker: DiscipleState, profession: String, channel: String, wage_cents: int, complex_stage: bool = false) -> float:
    if wage_cents < 0 or not state.sect.equipment_enabled or not enabled(state):
        return 1.0
    return profession_effect_factor(equipped_context_effects(state,worker),profession,channel,complex_stage)

# Forge effects are frozen at paid admission; passive wait never benefits.
static func forge_gear_factor(state: SimulationState, worker: DiscipleState, channel: String, complex_stage: bool = false) -> float:
    if not enabled(state):
        return 1.0
    return profession_effect_factor(equipped_context_effects(state,worker),"forging",channel,complex_stage)

# Only active, source-owned status records can qualify; weaken is attack-down,
# never silently treated as defense-down.
static func has_owned_status(actor: Dictionary, target: Dictionary, now: float, dot_only: bool = false) -> bool:
    var owner := str(actor.get("id",""))
    if owner.is_empty():
        return false
    var statuses: Dictionary = target.get("status_effects",{})
    for stack in statuses.get("v63_poison",[]):
        if stack is Dictionary and str(stack.get("owner_id","")) == owner and now < float(stack.get("expires_at",-1.0)):
            return true
    var keys := ["burn"] if dot_only else ["burn","weaken","slow"]
    for key in keys:
        var row: Dictionary = statuses.get(key,{})
        if str(row.get("caster","")) == owner and now < float(row.get("until",-1.0)):
            return true
    if not dot_only:
        var armor: Dictionary = target.get("r24_player_defense_down",{})
        if str(armor.get("caster","")) == owner and armor_down_value(target,now) > 0.0:
            return true
        var mark: Dictionary = target.get("v63_marks",{}).get(owner,{})
        if now < float(mark.get("until",-1.0)):
            return true
    return false

static func recent_owned_mobility(actor: Dictionary, now: float) -> bool:
    var last := float(actor.get("r24_last_mobility_at",-1000.0))
    return str(actor.get("side","")) == "disciple" and not bool(actor.get("is_v63_summon",false)) and now >= last and now < last+3.0

static func mobility_move_factor(actor: Dictionary, now: float) -> float:
    if not recent_owned_mobility(actor,now):
        return 1.0
    var bonus := 0.0
    for entry in actor.get("r24_context_effects",[]):
        if entry is Dictionary and str(entry.get("channel","")) == "move_speed" and str(entry.get("condition","")) in ["after actual displacement 3s","after actual owned displacement 3s"]:
            var value := float(entry.get("value",0.0))
            if is_finite(value):
                bonus += value
    return maxf(0.25,1.0+bonus)

static func status_duration_factor(caster: Dictionary, target: Dictionary, skill_id: String, effect: String, element: String) -> float:
    var bonus := 0.0
    if bool(caster.get("r24_earned_practice",false)) and caster.get("v63_skill_loadout",[]).has(skill_id) and not bool(caster.get("is_v63_summon",false)):
        bonus += status_context_bonus(caster,target,"control_duration",effect,element,false)
    if bool(target.get("r24_earned_practice",false)) and not bool(target.get("is_v63_summon",false)):
        var definition := V63HumanSkillCombatSystem.skill_definition(skill_id)
        bonus += status_context_bonus(target,caster,"control_duration",effect,element,true,str(definition.get("generation","")))
    return maxf(0.25,1.0+bonus)

static func owned_poison_factor(actor: Dictionary, channel: String, target: Dictionary = {}) -> float:
    var bonus := 0.0
    for entry in actor.get("r24_context_effects",[]):
        if not entry is Dictionary or str(entry.get("channel","")) != channel:
            continue
        var condition := str(entry.get("condition",""))
        var elite_dot := condition == "owned DoT vs elite" and str(target.get("side","")) == "monster" and str(target.get("tier","")) in ["elite","boss"]
        if (channel == "dot_potency" and (condition in ["always","owned DoT"] or elite_dot)) or (channel == "control_duration" and condition == "eligible own DoT duration; no extra payout without genuine ticks"):
            bonus += float(entry.get("value",0.0))
    return maxf(0.0,1.0+bonus)

# Contextual bonuses require the equipped source, never a guessed tag
# or an unrelated proc. Weapon matching uses the actual crafted weapon family.
static func owned_skill_context(actor: Dictionary, skill_id: String) -> Dictionary:
    if skill_id.is_empty() or str(actor.get("side","")) != "disciple" or bool(actor.get("is_v63_summon",false)) or not actor.get("v63_skill_loadout",[]).has(skill_id):
        return {}
    return V63HumanSkillCombatSystem.skill_definition(skill_id)

static func skill_condition_matches(condition: String, source: Dictionary, skill: Dictionary, elite: bool = false, low: bool = false) -> bool:
    if skill.is_empty():
        return false
    var school := str(skill.get("school",""))
    var effect := str(skill.get("effect",""))
    var weapon := str(source.get("weapon_family",""))
    var matching_weapon := not weapon.is_empty() and (school == weapon or (weapon == "fist" and school == "palm") or (weapon == "blade" and school == "dual_blade"))
    var cast_skill := float(skill.get("cast_time",0.0)) > 0.0 and str(skill.get("slot","")) in ["active","ultimate"]
    match condition:
        "matching owned weapon skill": return matching_weapon
        "owned weapon skill vs elite/boss": return matching_weapon and elite
        "direct owned weapon skill vs target HP<=35%": return matching_weapon and low
        "owned cast skill": return cast_skill
        "owned cast skill vs elite": return cast_skill and elite
        "owned hand skill": return school == "palm"
        "owned guard skill": return effect == "guard"
        "owned defensive sword skill","owned guard/counter sword action": return school == "sword" and effect == "guard"
        "owned debuff": return effect in ["slow","mark","poison"]
        "owned mobility","actual mobility skill","owned mobility skill": return effect == "mobility"
        "owned wind or mobility skill": return effect == "mobility" or str(skill.get("element","")) == "wind"
        "matching authored element": return CombatStatsV2.ELEMENTS.has(str(source.get("binding",""))) and str(skill.get("element","")) == str(source.get("binding",""))
        "owned tagged skill": return str(source.get("binding","")) in ["active","ultimate"] and str(skill.get("slot","")) == str(source.get("binding",""))
        "owned cleanse magnitude not tier": return effect == "cleanse"
    return false

static func owned_non_damage_factor(actor: Dictionary, skill_id: String, channel: String) -> float:
    var skill := owned_skill_context(actor,skill_id)
    if skill.is_empty():
        return 1.0
    var bonus := 0.0
    for entry in actor.get("r24_context_effects",[]):
        if not entry is Dictionary or str(entry.get("channel","")) != channel:
            continue
        if skill_condition_matches(str(entry.get("condition","")),entry,skill):
            var value := float(entry.get("value",0.0))
            if is_finite(value):
                bonus += value
    return maxf(0.25,1.0+bonus)

# Only actual guarded reflection by a personally equipped passive qualifies.
static func counter_factor(actor: Dictionary, target: Dictionary, passive_id: String, school: String) -> float:
    if str(actor.get("side","")) != "disciple" or bool(actor.get("is_v63_summon",false)) or not actor.get("v63_passive_ids",[]).has(passive_id):
        return 1.0
    var skill := V63HumanSkillCombatSystem.skill_definition(passive_id)
    if str(skill.get("school","")) != school or float(skill.get("passive_modifiers",{}).get("absorbed_reflect_ratio",0.0)) <= 0.0:
        return 1.0
    var bonus := 0.0
    for entry in actor.get("r24_context_effects",[]):
        if not entry is Dictionary or str(entry.get("channel","")) not in ["direct_damage","skill_effect"]:
            continue
        var condition := str(entry.get("condition",""))
        var allowed := condition == "owned counter skill" or (condition == "owned counter skill vs elite" and str(target.get("tier","")) in ["elite","boss"]) or (school == "sword" and condition in ["owned counter sword action","owned guard/counter sword action"])
        if allowed and is_finite(float(entry.get("value",0.0))):
            bonus += float(entry["value"])
    return maxf(0.0,1.0+bonus)

static func harvest_rare_factor(effects: Array) -> float:
    var bonus := 0.0
    for entry in effects:
        if entry is Dictionary and str(entry.get("channel","")) == "lucky_harvest_chance" and str(entry.get("condition","")) == "one actual crop-cycle check":
            var value := float(entry.get("value",0.0))
            if is_finite(value):
                bonus += value
    return maxf(0.0,1.0+bonus)

# Synergy: a different, personally equipped skill created an unexpired mark
# on this actual target. A same-skill repeat, summon or another owner is not a combo.
static func owned_mark_synergy(actor: Dictionary, target: Dictionary, skill_id: String, now: float) -> bool:
    if owned_skill_context(actor,skill_id).is_empty():
        return false
    var owner := str(actor.get("id",""))
    var mark: Dictionary = target.get("v63_marks",{}).get(owner,{})
    var source := str(mark.get("skill_id",""))
    if owner.is_empty() or str(mark.get("owner_id","")) != owner or now >= float(mark.get("until",-1.0)) or source == skill_id:
        return false
    return str(owned_skill_context(actor,source).get("effect","")) == "mark"

static func direct_modifiers(effects: Array, self_actor: Dictionary, other: Dictionary, kind: String, element: String, incoming: bool, critical: bool, now: float, premitigation: float = 0.0, matchup: float = 1.0, skill_id: String = "") -> Dictionary:
    var out := {"ratio_bonus":0.0,"crit_chance":0.0,"crit_damage":0.0,"remaining":1.0}
    var basic := kind == "basic"
    var skill := kind in ["v63_skill","learned_skill"]
    var direct := basic or skill or kind in ["area_burst","area_slam"]
    if not direct:
        return out
    var self_low := float(self_actor.get("hp",0.0)) <= 0.35*float(self_actor.get("max_hp",1.0))
    var other_low := float(other.get("hp",0.0)) <= 0.35*float(other.get("max_hp",1.0))
    var elite := str(other.get("tier","")) in ["elite","boss"]
    var elemental := CombatStatsV2.ELEMENTS.has(element) and skill
    var owned_definition := owned_skill_context(self_actor,skill_id) if skill and not incoming else {}
    for effect in effects:
        if not effect is Dictionary:
            continue
        var channel := str(effect.get("channel",""))
        var condition := str(effect.get("condition",""))
        var applies := false
        match condition:
            "always": applies = channel in ["direct_damage","basic_attack_damage"]
            "basic","basic hit": applies = basic
            "direct hit": applies = true
            "direct skill": applies = skill
            "eligible direct skill critical hit": applies = skill and critical
            "self HP <= 35%","self HP<=35%": applies = self_low
            "basic vs elite": applies = basic and elite
            "elite/boss direct hit": applies = incoming and elite
            "direct hit after actual mobility skill 3s": applies = incoming and recent_owned_mobility(self_actor,now)
            "within 3s of actual owned mobility skill displacement": applies = not incoming and skill and not owned_definition.is_empty() and recent_owned_mobility(self_actor,now)
            "owned wind or mobility skill": applies = not incoming and skill and not owned_definition.is_empty() and (element == "wind" or str(owned_definition.get("effect","")) == "mobility")
            "owned wind skill vs chilled target","water/ice vs chilled target":
                var slow: Dictionary = other.get("status_effects",{}).get("slow",{})
                var slow_skill := V63HumanSkillCombatSystem.skill_definition(str(slow.get("skill_id","")))
                applies = not incoming and skill and not owned_definition.is_empty() and (element == "wind" if condition == "owned wind skill vs chilled target" else element in ["water","ice"]) and now < float(slow.get("until",-1.0)) and str(slow_skill.get("element","")) in ["water","ice"]
            "direct hit while guarding": applies = incoming and (now < float(self_actor.get("guard_until",-1.0)) or (now < float(self_actor.get("learned_guard_until",-1.0)) and float(self_actor.get("learned_guard_factor",1.0)) < 1.0))
            "target has own active DoT": applies = not incoming and has_owned_status(self_actor,other,now,true)
            "target has own debuff": applies = not incoming and has_owned_status(self_actor,other,now)
            "target defense-down": applies = not incoming and armor_down_value(other,now) > 0.0 and (skill or channel == "all_damage")
            "owned skill actual counter matchup","owned real counter matchup": applies = not incoming and skill and not owned_definition.is_empty() and elemental and matchup > 1.0
            "target HP<=35%","target HP <=35%": applies = other_low
            "elite or boss": applies = elite
            "direct skill vs elite or boss": applies = skill and elite
            "target DEF >= attacker ATK or shield active":
                applies = float(other.get("stats",{}).get("defense",0.0)) >= float(self_actor.get("stats",{}).get("attack",0.0)) or (float(other.get("v63_capacity_shield_remaining",0.0)) > 0.0 and now < float(other.get("v63_capacity_shield_until",-1.0)))
            "direct premitigation packet >= 20% target max_hp": applies = premitigation >= 0.2*float(self_actor.get("max_hp",1.0))
            "five-element skill": applies = skill and element in ["metal","wood","water","fire","earth"]
            "water/ice": applies = skill and element in ["water","ice"]
            "lightning skill","direct lightning skill": applies = skill and element == "lightning"
            "wind skill": applies = skill and element == "wind"
            "metal","wood","water","fire","earth": applies = skill and element == condition
            "elemental skill": applies = elemental
            "elemental skill with actual unfavorable matchup": applies = elemental and matchup < 1.0
            "owned real synergy","owned actual synergy": applies = not incoming and skill and owned_mark_synergy(self_actor,other,skill_id,now)
            "matching authored element": applies = not incoming and skill and element == str(effect.get("binding","")) and skill_condition_matches(condition,effect,owned_definition)
            "owned tagged skill": applies = not incoming and skill and skill_condition_matches(condition,effect,owned_definition)
            "matching owned weapon skill","owned weapon skill vs elite/boss","direct owned weapon skill vs target HP<=35%","owned cast skill","owned cast skill vs elite","owned hand skill","owned debuff":
                applies = not incoming and skill_condition_matches(condition,effect,owned_definition,elite,other_low)
        if not applies:
            continue
        var value := float(effect.get("value",0.0))
        if not is_finite(value):
            continue
        if incoming:
            if channel == "damage_reduction":
                out["remaining"] *= 1.0-clampf(value,0.0,0.99)
        else:
            if channel in ["direct_damage","all_damage"] or (channel == "basic_attack_damage" and basic) or (channel == "skill_effect" and skill):
                out["ratio_bonus"] += value
            elif channel == "crit_chance":
                out["crit_chance"] += value
            elif channel == "crit_damage":
                out["crit_damage"] += value
    return out

static func enabled(state: SimulationState) -> bool:
    return state != null and state.sect.equipment_enabled and state.p3_7_buildings_enabled \
        and state.sect.p3_7_resources_enabled and EconomySystem.new().r24_funded_jobs_enabled(state) \
        and not BuildingSystem.new().sx_v55_bulk_enabled(state)

static func realm(worker: DiscipleState) -> int:
    return maxi(int(worker.v2_realm_progress.get("cultivation",{}).get("realm",0)),int(worker.v2_realm_progress.get("body",{}).get("realm",0)))

static func flat_stats(row: Dictionary, grade: int, enhancement: int = 0, six: bool = false) -> Dictionary:
    var grades: Array = catalogue().get("grades",[])
    if grade < 1 or grade > (6 if six else grades.size()) or enhancement < 0 or enhancement > MAX_ENHANCEMENT:
        return {}
    var result: Dictionary = {}
    var multiplier := (float(SIX_BASE[grade-1]) if six else float(grades[grade-1]["factor"]))*EnhancementV2.multiplier(enhancement)
    for channel in row.get("stats",{}):
        result[channel] = float(row["stats"][channel])*multiplier
    return result

# Only exact legacy stat caches migrate; no identity or ownership changes.
static func migrate_legacy_enhancement(item: Dictionary) -> void:
    if not bool(item.get("r24_earned",false)) or current_quality(item) or valid_item(item):
        return
    var row := definition(str(item.get("recipe_id","")))
    var grade := int(item.get("r24_grade",0))
    var level := int(item.get("r24_enhancement",-1))
    var grades: Array = catalogue().get("grades",[])
    if row.is_empty() or grade < 1 or grade > grades.size() or level < 1 or level > MAX_ENHANCEMENT:
        return
    if str(item.get("slot","")) != str(row["slot"]) or str(item.get("quality","")) != "r24_grade_%d"%grade or not valid_affixes(item,row,grade) or not valid_chanvan(item,row,grade):
        return
    var actual = item.get("stats",{})
    if not actual is Dictionary or actual.size() != Dictionary(row.get("stats",{})).size():
        return
    var legacy_factor := float(grades[grade-1]["factor"])*(1.0+0.02*level)
    var v2_factor := float(grades[grade-1]["factor"])*float(EnhancementV2.LEGACY_V2_MULTIPLIERS[level])
    var legacy_match := true
    var v2_match := true
    for channel in row["stats"]:
        if not actual.has(channel):
            return
        legacy_match = legacy_match and is_equal_approx(float(actual[channel]),float(row["stats"][channel])*legacy_factor)
        v2_match = v2_match and is_equal_approx(float(actual[channel]),float(row["stats"][channel])*v2_factor)
    if legacy_match or v2_match:
        item["stats"] = flat_stats(row,grade,level)

# One production price per material tier. Picking a cheap ring or expensive
# set piece cannot change the output economics for the same crystal ID.
static func enhancement_material_quote(template_id: String, kind: String) -> Dictionary:
    var row := definition(template_id)
    if row.is_empty():
        return {"ok":false,"reason":"unknown_enhancement_template"}
    var base := definition("design.gear.r%02d.weapon"%EnhancementV2.tier_start(int(row["realm"])))
    return EnhancementV2.material_order(base,kind)

static func enhancement_progress(item: Dictionary) -> Dictionary:
    return EnhancementV2.progress(item,definition(str(item.get("recipe_id",""))))

static func enhancement_quote(template_id: String, grade: int, current: int, packs: int = 1, protected: bool = false, item_xp: int = -1, six: bool = false) -> Dictionary:
    var row := definition(template_id)
    if row.is_empty():
        return {"ok":false,"reason":"unknown_enhancement_template"}
    var legacy: Dictionary = catalogue().get("enhancements",{}).get(str(row["base_template"])+":"+str(current+1),{})
    var basis := definition(str(row["base_template"]))
    if six:
        # Preserve family-specific authored costs where the ordinary template is available.
        var ordinary_id := template_id
        if template_id.begins_with("design.set."):
            ordinary_id = str(set_catalogue().get("pieces",{}).get(template_id,[])[0])
        basis = definition(ordinary_id)
        if grade < 1 or grade > 6:
            return {"ok":false,"reason":"invalid_quality_grade"}
    else:
        basis = row
    return EnhancementV2.quote(basis,legacy,int(SIX_XP_ANCHOR[grade-1]) if six else grade,current,packs,protected,item_xp)

static func valid_item(item: Dictionary) -> bool:
    var row := definition(str(item.get("recipe_id","")))
    var grade := int(item.get("r24_grade",0))
    var level := int(item.get("r24_enhancement",0))
    if row.is_empty() or grade < 1 or grade > (6 if current_quality(item) else 12) or level < 0 or level > MAX_ENHANCEMENT:
        return false
    if str(item.get("slot","")) != str(row["slot"]) or str(item.get("quality","")) != quality_key(grade,current_quality(item)):
        return false
    if str(item.get("weapon_family","")) != str(row["weapon_family"]):
        return false
    var source := str(item.get("r24_source_kind",""))
    var receipt := str(item.get("r24_source_receipt",""))
    if not source.is_empty() and (source not in ["craft","loot"] or receipt.is_empty() or (source == "craft" and str(item.get("r24_craft_job","")) != receipt)):
        return false
    if not valid_service_credit(item.get("r24_service_credit",{})):
        return false
    var expected := flat_stats(row,grade,level,current_quality(item))
    var actual: Dictionary = item.get("stats",{})
    if actual.size() != expected.size():
        return false
    for channel in expected:
        if not actual.has(channel) or not is_equal_approx(float(expected[channel]),float(actual[channel])):
            return false
    return valid_affixes(item,row,grade) and valid_chanvan(item,row,grade) and EnhancementV2.valid_progress(item,row)

static func can_equip(worker: DiscipleState, item: Dictionary) -> bool:
    return worker != null and DiscipleRealmProgressV2.progression_ready(worker) \
        and valid_item(item) and realm(worker) >= int(definition(str(item["recipe_id"]))["realm"])

static func occupied_job_slots(jobs: Array) -> int:
    var occupied := jobs.size()
    for job in jobs:
        if job is Dictionary and not str(job.get("mentor_id","")).is_empty():
            occupied += 1
    return occupied

static func worker_available_for_mentoring(state: SimulationState, worker: DiscipleState) -> bool:
    return _available(state,worker) and worker.current_action in [&"HOLD",&"IDLE",&"EVALUATE"]

static func production_mentor_quote(state: SimulationState, site: BuildingState, learner: DiscipleState, mentor_id: StringName, profession: StringName, resource_id: String, learner_wage: int, extra_cost: int = 0) -> int:
    if mentor_id == &"" or learner == null or mentor_id == learner.id or learner_wage < 0 or not worker_available_for_mentoring(state,learner):
        return -1
    var mentor: DiscipleState = state.disciples.get(mentor_id)
    if not worker_available_for_mentoring(state,mentor) or not BuildingSystem.new().active_worker_ids(state,site).has(mentor_id):
        return -1
    var workforce := WorkforceSystem.new()
    if workforce.profession_level_for_state(state,mentor,profession) <= workforce.profession_level_for_state(state,learner,profession):
        return -1
    var economy := EconomySystem.new()
    var quote := economy.r24_quote_cents(state,mentor,profession,resource_id)
    if quote < 0 or economy.r24_available_cash(state) < extra_cost+ceili(float(learner_wage)/100.0)+ceili(float(quote)/100.0):
        return -1
    return quote

static func worker_busy(state: SimulationState, worker_id: StringName) -> bool:
    if state == null or not state.p3_7_buildings_enabled:
        return false
    var disciple: DiscipleState = state.disciples.get(worker_id)
    if EconomySystem.r7_dispatch_worker(disciple):
        return true
    if disciple != null and str(disciple.active_job_id).begins_with(EconomySystem.R10_PREFIX) and EconomySystem.new().r10_owns_worker(state,worker_id):
        return true
    for learner_id in state.sect.v63_learning_active_jobs:
        var learner: DiscipleState = state.disciples.get(StringName(learner_id))
        if learner != null and str(learner.v63_study_job.get("formation_mentor_id","")) == str(worker_id):
            return true
    if disciple != null and (int(disciple.metrics.get("r24_mentor_active_until",-1)) > state.tick or int(disciple.metrics.get("r24_logistics_busy_until",-1)) > state.tick):
        return true
    for value in state.buildings.values():
        if not value is BuildingState:
            continue
        if value.building_type in [BuildingSystem.TYPE_R24_FORGE,BuildingSystem.TYPE_ALCHEMY_HALL]:
            for job in value.production_state.get("jobs",[]):
                if str(job.get("mentor_id","")) == str(worker_id) or (value.building_type == BuildingSystem.TYPE_R24_FORGE and str(job.get("worker_id","")) == str(worker_id)):
                    return true
        elif value.building_type in [BuildingSystem.TYPE_MINE,BuildingSystem.TYPE_LINH_FOREST]:
            for job in value.production_state.get("economy_a_jobs",[]):
                if str(job.get("mentor_id","")) == str(worker_id):
                    return true
    return false

static func _available(state: SimulationState, worker: DiscipleState) -> bool:
    if worker == null or not DiscipleRealmProgressV2.progression_ready(worker) or worker.hp <= 0.0 \
            or worker.injury_level != 0 or worker.region_id != &"sect" or not worker.active_pve_encounter_id.is_empty() \
            or worker.active_job_id != &"" or not worker.v63_study_job.is_empty() or not worker.work_cycle_state.is_empty() \
            or Eco01OriginVein.owns_worker(worker) or PveInjuryTreatmentV1.treatment_in_progress(state,worker) \
            or worker_busy(state,worker.id):
        return false
    var buildings := BuildingSystem.new()
    return not buildings.disciple_has_active_timed_recipe(state,worker.id) \
        and not buildings.disciple_has_active_spirit_plot(state,worker.id) \
        and buildings.active_resource_timer_for_worker(state,worker.id).is_empty() \
        and not DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,worker)

# Explicit paid first station, not a starter grant. Construction uses the
# canonical tick clock and occupies a real worker. Map parcel placement is
# not part of this first runtime slice.
static func start_build(state: SimulationState, worker_id: StringName) -> Dictionary:
    if not enabled(state) or not state.disciples.has(worker_id):
        return {"ok":false,"reason":"forge_not_enabled"}
    var worker: DiscipleState = state.disciples[worker_id]
    var buildings := BuildingSystem.new()
    if buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE) != null \
            or buildings.primary_building(state,BuildingSystem.TYPE_MAIN_HALL) == null \
            or not _available(state,worker):
        return {"ok":false,"reason":"forge_site_or_worker_unavailable"}
    var inputs := {"linh_moc":8,"thanh_thiet":10}
    if EconomySystem.new().r24_available_cash(state) < 30 or not WarehouseSystem.new().consume_requirements(state,inputs):
        return {"ok":false,"reason":"forge_construction_unfunded"}
    state.sect.spirit_stones -= 30
    var site := buildings.create_building(BuildingSystem.TYPE_R24_FORGE)
    site.status = BuildingSystem.STATUS_CONSTRUCTING
    site.production_state = {"jobs":[{"job_id":"r24-forge-build:"+str(site.id),"kind":"build", "worker_id":str(worker_id),
        "started_tick":state.tick,"finish_tick":state.tick+38,"r24_wage_cents":-1,"inputs":inputs}],
        "blueprints":{},"learned":{},"sequence":0}
    state.buildings[str(site.id)] = site
    worker.current_action = &"HOLD"
    state.building_event_count += 1
    var paid_cost := inputs.duplicate(true)
    paid_cost["spirit_stones"] = 30
    EconomySystem.new().record_capital_payment(state,"r24-forge-build:"+str(site.id),str(site.id),"forge_construction",paid_cost)
    return {"ok":true,"building_id":str(site.id),"finish_tick":state.tick+38}

# A direct transmission is the existing timed learning job, with an actual
# qualified mentor reserved alongside the apprentice. The apprentice earns
# no wage or XP merely for studying. The mentor is the only paid worker.
static func mentor_quote_cents(normal_quote: int, normal_seconds: int, study_seconds: int) -> int:
    if normal_quote < 0 or normal_seconds <= 0 or study_seconds <= 0:
        return -1
    return int(floor(float(normal_quote)*float(study_seconds)/float(normal_seconds)))

# EQ02/03: cumulative non-refundable canonical enhancement service.
# Crystal XP is a separate account. Service uses the actual ordinary recipe
# and the band-0 wage basis so higher-paid workers do not mint more credit.
static func service_cost(template_id: String, grade: int, level: int) -> Dictionary:
    var result := {"fee_lt":0,"bom":{},"seconds":0,"wage_cents":0}
    for i in range(level):
        var plan := enhancement_quote(template_id,grade,i,1,false,-1,true)
        if not bool(plan.get("ok",false)):
            return {}
        result["fee_lt"] = int(result["fee_lt"])+int(plan["fee_lt"])
        result["seconds"] = int(result["seconds"])+int(plan["seconds"])
        result["wage_cents"] = int(result["wage_cents"])+int(plan["wage_cents"][0])
        for material in plan["bom"]:
            if str(material).begins_with("r24.enhance."):
                continue
            result["bom"][material] = int(result["bom"].get(material,0))+int(plan["bom"][material])
    return result

static func valid_service_credit(raw: Variant) -> bool:
    if not raw is Dictionary:
        return false
    var credit: Dictionary = raw
    for key in ["fee_lt","seconds","wage_cents"]:
        var value = credit.get(key,0)
        if not (value is int or value is float) or not is_finite(float(value)) or float(value) < 0.0 or float(value) > float(WarehouseSystem.MAX_SAFE_STACK) or float(value) != floor(float(value)):
            return false
    var bom = credit.get("bom",{})
    if not bom is Dictionary:
        return false
    var registry := ResourceRegistry.new()
    for id in bom:
        var value = bom[id]
        if str(id).begins_with("r24.enhance.") or not registry.has(StringName(id)) or not (value is int or value is float) or not is_finite(float(value)) or float(value) <= 0.0 or float(value) > float(WarehouseSystem.MAX_SAFE_STACK) or float(value) != floor(float(value)):
            return false
    return true

static func _service_limit(credit: Dictionary, ceiling: Dictionary) -> Dictionary:
    var result := {"fee_lt":0,"bom":{},"seconds":0,"wage_cents":0}
    for key in ["fee_lt","seconds","wage_cents"]:
        result[key] = clampi(int(credit.get(key,0)),0,int(ceiling.get(key,0)))
    for material in ceiling.get("bom",{}):
        var amount := clampi(int(credit.get("bom",{}).get(material,0)),0,int(ceiling["bom"][material]))
        if amount > 0:
            result["bom"][material] = amount
    return result

static func _service_difference(required: Dictionary, credit: Dictionary) -> Dictionary:
    var result := {"fee_lt":0,"bom":{},"seconds":0,"wage_cents":0}
    for key in ["fee_lt","seconds","wage_cents"]:
        result[key] = maxi(0,int(required.get(key,0))-int(credit.get(key,0)))
    for material in required.get("bom",{}):
        var amount := maxi(0,int(required["bom"][material])-int(credit.get("bom",{}).get(material,0)))
        if amount > 0:
            result["bom"][material] = amount
    return result

static func _add_service(a: Dictionary, b: Dictionary) -> Dictionary:
    var result := {"fee_lt":0,"bom":{},"seconds":0,"wage_cents":0}
    for key in ["fee_lt","seconds","wage_cents"]:
        result[key] = int(a.get(key,0))+int(b.get(key,0))
    for source in [a,b]:
        for material in source.get("bom",{}):
            result["bom"][material] = int(result["bom"].get(material,0))+int(source["bom"][material])
    return result

# SaveService encodes binary float64 values exactly; ordinary JSON integer
# fields may load as floats while known schema fields normalize back to ints.
# Compare persisted values, not Variant representation. No tolerance, no
# omitted keys, no number/string coercion, no resampling or revaluation.
static func persisted_values_match(a: Variant, b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size() != b.size():
            return false
        for key in a:
            if not b.has(key) or not persisted_values_match(a[key],b[key]):
                return false
        return true
    if a is Array and b is Array:
        if a.size() != b.size():
            return false
        for index in range(a.size()):
            if not persisted_values_match(a[index],b[index]):
                return false
        return true
    if a is int and b is float:
        return is_finite(b) and absf(b) <= 9007199254740991.0 and b == floor(b) and a == int(b)
    if a is float and b is int:
        return persisted_values_match(b,a)
    if a is float and b is float:
        return is_finite(a) and is_finite(b) and a == b
    if (a is String or a is StringName) and (b is String or b is StringName):
        return str(a) == str(b)
    return typeof(a) == typeof(b) and a == b

static func service_receipt_matches(state: SimulationState, item: Dictionary) -> bool:
    var receipt_id := str(item.get("r24_service_receipt",""))
    if receipt_id.is_empty():
        return false
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null:
        return false
    var record = site.production_state.get("settled_jobs",{}).get(receipt_id,{})
    var credit = item.get("r24_service_credit",{})
    if not record is Dictionary or not valid_service_credit(credit):
        return false
    return str(record.get("status","")) == "completed" and str(record.get("kind","")) in ["enhance","promote","ascend","transfer"] and str(record.get("service_item","")) == str(item.get("id","")) and record.has("service_credit") and persisted_values_match(record["service_credit"],credit)

static func verified_service_credit(state: SimulationState, item: Dictionary) -> Dictionary:
    if not service_receipt_matches(state,item):
        return {}
    return item.get("r24_service_credit",{}).duplicate(true)

static func _record_enhancement_service(item: Dictionary, old_level: int, next_level: int, admitted: Dictionary) -> void:
    if not current_quality(item):
        return
    var credit: Dictionary = item.get("r24_service_credit",{})
    var ceiling: Dictionary = admitted.get("service_ceilings",{}).get(str(next_level),{})
    var gain: Dictionary = admitted.get("service_gain",{})
    if ceiling.is_empty():
        # Historical prepaid orders without service snapshots retain existing
        # credit; never fabricate new service value from today's recipe.
        if next_level < old_level:
            credit = _service_limit(credit,service_cost(str(item["recipe_id"]),int(item["r24_grade"]),next_level))
        item["r24_service_credit"] = credit
        return
    if next_level > old_level and valid_service_credit(gain):
        credit = _add_service(credit,gain)
    item["r24_service_credit"] = _service_limit(credit,ceiling)

static func successor_template(template_id: String) -> String:
    var row := definition(template_id)
    if row.is_empty() or int(row["realm"]) >= 30:
        return ""
    var candidate := template_id.replace(".r%02d."%int(row["realm"]),".r%02d."%(int(row["realm"])+1))
    if candidate == template_id:
        return ""
    var next := definition(candidate)
    if next.is_empty() or int(next["realm"]) != int(row["realm"])+1 or str(next["slot"]) != str(row["slot"]) or str(next["weapon_family"]) != str(row["weapon_family"]) or str(next.get("set_lineage","")) != str(row.get("set_lineage","")):
        return ""
    return candidate

static func _rare_growth_allowed(data: Dictionary, site: BuildingState, worker: DiscipleState, template_id: String, level: int) -> bool:
    return site.level >= 75 and level >= 100 and data.get("rare_blueprints",{}).has(template_id) and data.get("rare_learned",{}).get(str(worker.id),{}).has(template_id)

static func _growth_plan(state: SimulationState, site: BuildingState, worker: DiscipleState, item_id: String, kind: String, option: String, level: int, band: int) -> Dictionary:
    var item: Dictionary = state.sect.equipment_items.get(item_id,{})
    if not _enhancement_storage_eligible(state,item,item_id) or not current_quality(item):
        return {"ok":false,"reason":"growth_requires_current_unreserved_storage_item"}
    var template_id := str(item["recipe_id"])
    var row := definition(template_id)
    var grade := int(item["r24_grade"])
    var data := site.production_state
    var target_recipe := template_id
    var target_grade := grade
    var old_progress := enhancement_progress(item)
    var reserved: Array = [item_id]
    var fodder: Array = []
    var fee := 0
    var seconds := 0
    var wage := 0
    var inputs: Dictionary = {}
    var chance := 1.0
    var guarantee := 0
    var destination_id := ""
    var final_level := int(item["r24_enhancement"])
    var xp := int(old_progress["xp"])
    if kind == "promote":
        if grade >= 6:
            return {"ok":false,"reason":"max_quality"}
        target_grade += 1
        var need := int([1,1,2,2,3][grade-1])
        var ids: Array = state.sect.equipment_items.keys()
        ids.sort()
        for raw_id in ids:
            var id := str(raw_id)
            if id == item_id:
                continue
            var other: Dictionary = state.sect.equipment_items[id]
            if _enhancement_storage_eligible(state,other,id) and current_quality(other) and str(other["recipe_id"]) == template_id and int(other["r24_grade"]) == grade and int(enhancement_progress(other)["xp"]) == 0 and str(other.get("r24_chanvan","")).is_empty() and str(other.get("r24_dormant_chanvan","")).is_empty():
                fodder.append(id)
                if fodder.size() == need:
                    break
        if fodder.size() != need:
            return {"ok":false,"reason":"matching_fodder_missing","required":need,"available":fodder.size()}
        reserved.append_array(fodder)
        var scale := float([0.5,0.75,1.0,1.5,2.0][grade-1])
        for material in row["bom"]:
            inputs[material] = ceili(float(row["bom"][material])*scale)
        fee = ceili(float(row["value"])*float([0.05,0.08,0.12,0.18,0.25][grade-1]))
        var work := float([0.25,0.35,0.50,0.65,0.85][grade-1])
        seconds = ceili(float(row["seconds"])*work)
        wage = ceili(float(row["wage_cents"][band])*work)
        chance = float([1.0,0.85,0.65,0.45,0.25][grade-1])
        guarantee = int([1,5,8,12,16][grade-1])
        if int(item.get("r24_promotion_failures",0))+1 >= guarantee:
            chance = 1.0
    elif kind == "ascend":
        target_recipe = successor_template(template_id)
        if target_recipe.is_empty():
            return {"ok":false,"reason":"authored_successor_missing"}
        row = definition(target_recipe)
        var access := false
        for disciple in state.disciples.values():
            if DiscipleRealmProgressV2.progression_ready(disciple) and realm(disciple) >= int(row["realm"]):
                access = true
                break
        if not access:
            return {"ok":false,"reason":"target_realm_not_reached"}
        var multiplier := 1 if grade <= 3 else (2 if grade <= 5 else 4)
        for material in row["bom"]:
            inputs[material] = int(row["bom"][material])*multiplier
        seconds = int(row["seconds"])
        wage = int(row["wage_cents"][band])
        fee = maxi(1,ceili(float(row["value"])*0.05))
    elif kind == "transfer":
        destination_id = option
        var other: Dictionary = state.sect.equipment_items.get(destination_id,{})
        var transfer := enhancement_transfer_quote(state,item_id,destination_id)
        if not bool(transfer.get("ok",false)) or not current_quality(other):
            return transfer if not bool(transfer.get("ok",false)) else {"ok":false,"reason":"transfer_schema_mismatch"}
        target_recipe = str(other["recipe_id"])
        target_grade = int(other["r24_grade"])
        row = definition(target_recipe)
        reserved.append(destination_id)
        xp = int(old_progress["portable"])
        fee = int(transfer["fee_lt"])
        seconds = 60
        wage = maxi(1,ceili(float(row["wage_cents"][band])*0.05))
    else:
        return {"ok":false,"reason":"unknown_growth_action"}
    if kind != "transfer":
        if not data.get("blueprints",{}).has(target_recipe) or not data.get("learned",{}).get(str(worker.id),{}).has(target_recipe):
            return {"ok":false,"reason":"target_blueprint_not_learned"}
        if target_grade >= 4 and site.level < 20:
            return {"ok":false,"reason":"specialized_forge_level_required"}
        if target_grade == 6:
            if not _rare_growth_allowed(data,site,worker,target_recipe,level):
                return {"ok":false,"reason":"rare_growth_entitlement_required"}
            var material := str(rare_routes().get(str(int(row["realm"])),{}).get("material",""))
            if material.is_empty():
                return {"ok":false,"reason":"rare_growth_source_missing"}
            inputs[material] = int(inputs.get(material,0))+ceili(float(row["realm"])/5.0)
    var minimum_level := int(row["level"])
    if int(row["realm"]) >= 3:
        for material in row["bom"]:
            if str(material).begins_with("tmb.monster.material."):
                minimum_level = maxi(30,minimum_level)
    if site.level < minimum_level:
        return {"ok":false,"reason":"target_forge_level_required","required_level":minimum_level}
    var target_anchor := int(SIX_XP_ANCHOR[target_grade-1])
    final_level = EnhancementV2.level_for_xp(int(row["realm"]),target_anchor,xp)
    var required := service_cost(target_recipe,target_grade,final_level)
    if required.is_empty():
        return {"ok":false,"reason":"service_alignment_missing"}
    var existing := verified_service_credit(state,item)
    var alignment := _service_difference(required,existing)
    for material in alignment["bom"]:
        inputs[material] = int(inputs.get(material,0))+int(alignment["bom"][material])
    fee += int(alignment["fee_lt"])
    seconds += int(alignment["seconds"])
    wage += ceili(float(alignment["wage_cents"])*float(row["wage_cents"][band])/maxf(1.0,float(row["wage_cents"][0])))
    return {"ok":true,"kind":kind,"source_id":item_id,"source_recipe":template_id,"source_grade":grade,"source_level":int(item["r24_enhancement"]),"source_xp":int(old_progress["xp"]),
        "target_recipe":target_recipe,"target_grade":target_grade,"target_level":final_level,"xp":xp,"destination_id":destination_id,"reserved_ids":reserved,"fodder":fodder,
        "chance":chance,"guarantee":guarantee,"inputs":inputs,"fee_lt":fee,"seconds":maxi(1,seconds),"wage_cents":wage,"service_credit":required,"alignment":alignment,
        "paid_base_bom":_admitted_base_bom(_salvage_basis(target_recipe),inputs) if kind == "ascend" else {}}

static func growth_quote(state: SimulationState, worker_id: StringName, item_id: String, kind: String, option: String = "") -> Dictionary:
    if not enabled(state) or not state.disciples.has(worker_id):
        return {"ok":false,"reason":"forge_not_enabled"}
    var worker: DiscipleState = state.disciples[worker_id]
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE or not _available(state,worker) or not buildings.active_worker_ids(state,site).has(worker_id):
        return {"ok":false,"reason":"no_eligible_forge_worker"}
    var level := WorkforceSystem.new().profession_level_for_state(state,worker,WorkforceSystem.PROF_FORGING)
    var band := 4 if level >= 500 else (3 if level >= 250 else (2 if level >= 100 else (1 if level >= 25 else 0)))
    return _growth_plan(state,site,worker,item_id,kind,option,level,band)

static func _growth_storage_snapshot(state: SimulationState, id: String) -> Dictionary:
    var item: Dictionary = state.sect.equipment_items.get(id,{})
    if item.is_empty() or not current_quality(item) or not valid_item(item) or str(item.get("location","")) != "storage" or not str(item.get("owner_id","")).is_empty():
        return {}
    return item.duplicate(true)

static func _complete_growth(state: SimulationState, job: Dictionary) -> bool:
    var plan: Dictionary = job.get("growth_plan",{})
    if not bool(plan.get("ok",false)):
        return false
    var kind := str(plan["kind"])
    var source_id := str(plan["source_id"])
    var source := _growth_storage_snapshot(state,source_id)
    if source.is_empty() or str(source["recipe_id"]) != str(plan["source_recipe"]) or int(source["r24_grade"]) != int(plan["source_grade"]) or int(source["r24_enhancement"]) != int(plan["source_level"]) or int(enhancement_progress(source)["xp"]) != int(plan["source_xp"]):
        return false
    for id in plan["fodder"]:
        var other := _growth_storage_snapshot(state,str(id))
        if other.is_empty() or str(other["recipe_id"]) != str(source["recipe_id"]) or int(other["r24_grade"]) != int(source["r24_grade"]) or int(enhancement_progress(other)["xp"]) != 0 or not str(other.get("r24_chanvan","")).is_empty() or not str(other.get("r24_dormant_chanvan","")).is_empty():
            return false
    var job_id := str(job["job_id"])
    var success := float(posmod(hash(str(state.seed)+":"+job_id+":growth"),1000000))/1000000.0 < float(plan["chance"])
    var result := source.duplicate(true)
    var destination_id := str(plan["destination_id"])
    if kind == "transfer":
        result = _growth_storage_snapshot(state,destination_id)
        if result.is_empty() or int(enhancement_progress(result)["xp"]) != 0 or str(result["recipe_id"]) != str(plan["target_recipe"]) or int(result["r24_grade"]) != int(plan["target_grade"]):
            return false
    if success:
        var old_grade := int(source["r24_grade"])
        var target_grade := int(plan["target_grade"])
        var target_recipe := str(plan["target_recipe"])
        var row := definition(target_recipe)
        var progress := enhancement_progress(source)
        var target_level := int(plan["target_level"])
        if kind != "transfer":
            var old_profile := _affix_grade(old_grade,true)
            var new_profile := _affix_grade(target_grade,true)
            var defs: Dictionary = affix_catalogue().get("lines",{})
            var lines: Array = result.get("r24_affixes",[])
            var seen: Dictionary = {}
            var normals := 0
            var rares := 0
            var generals := 0
            for entry in lines:
                var def: Dictionary = defs[str(entry["id"])]
                var low := float(def["min_magnitude"])
                var high := float(def["max_magnitude"])
                var u := float(entry.get("percentile",0.0 if is_equal_approx(low,high) else clampf((float(entry["value"])/(float(old_profile["affix_value_factor"])*float(def["sign"]))-low)/(high-low),0.0,1.0)))
                entry["percentile"] = u
                entry["value"] = lerpf(low,high,u)*float(new_profile["affix_value_factor"])*float(def["sign"])
                seen[str(entry["id"])] = true
                if str(def["pool"]) == "rare": rares += 1
                else: normals += 1
                if str(def["pool"]) == "A": generals += 1
            if target_grade > old_grade:
                # Roll only vacancies, preserving existing IDs/percentiles.
                var additions := roll_global_affixes(str(row["slot"]),target_grade,job_id+":promotion",true)
                for entry in additions:
                    var def: Dictionary = defs[str(entry["id"])]
                    var rare := str(def["pool"]) == "rare"
                    if seen.has(str(entry["id"])) or (rare and rares >= int(new_profile["rare"])) or (not rare and normals >= int(new_profile["normal"])) or (str(def["pool"]) == "A" and generals >= 2):
                        continue
                    lines.append(entry)
                    seen[str(entry["id"])] = true
                    if rare: rares += 1
                    else: normals += 1
                    if str(def["pool"]) == "A": generals += 1
            result["r24_affixes"] = lines
            result["recipe_id"] = target_recipe
            result["name"] = row["name"]
            result["price"] = int(row["value"])
            result["quality"] = quality_key(target_grade,true)
            result["r24_grade"] = target_grade
            result["r24_promotion_failures"] = 0
            if kind == "ascend":
                var imprint := str(result.get("r24_chanvan",""))
                if not imprint.is_empty():
                    result["r24_dormant_chanvan"] = imprint
                    result.erase("r24_chanvan")
                    result.erase("r24_chanvan_job")
                # Never reconstruct refundable inputs from a possibly retuned live recipe.
                result["r24_paid_base_bom"] = _admitted_base_bom(plan.get("paid_base_bom",{}),job.get("inputs",{}))
                result["r24_paid_base_bom_receipt"] = job_id
        result["r24_enhancement"] = target_level
        result["stats"] = flat_stats(row,target_grade,target_level,true)
        EnhancementV2.write_progress(result,int(plan["xp"]),int(progress["portable"]),progress["stock"])
        result["r24_service_credit"] = plan["service_credit"].duplicate(true)
        if kind == "transfer":
            source["r24_enhancement"] = 0
            source["stats"] = flat_stats(definition(str(source["recipe_id"])),int(source["r24_grade"]),0,true)
            EnhancementV2.write_progress(source,0,0,{})
            source.erase("r24_service_credit")
            source.erase("r24_service_receipt")
            source.erase("r24_last_enhancement")
            if not valid_item(source):
                return false
        result.erase("r24_last_enhancement")
    else:
        if kind != "promote":
            return false
        result["r24_promotion_failures"] = int(result.get("r24_promotion_failures",0))+1
    result["r24_last_growth"] = {"job_id":job_id,"kind":kind,"success":success,"target_grade":plan["target_grade"],"target_recipe":plan["target_recipe"]}
    if not valid_item(result):
        return false
    for id in plan["fodder"]:
        state.sect.equipment_items.erase(str(id))
        state.sect.equipment_event_count += 1
    if kind == "transfer":
        state.sect.equipment_items[source_id] = source
        state.sect.equipment_items[destination_id] = result
        state.sect.equipment_event_count += 2
    else:
        state.sect.equipment_items[source_id] = result
        state.sect.equipment_event_count += 1
    return true

# EQ03 uses the existing paid job/warehouse/wage authority.
# Monetary/material/time fractions are the already approved EQ03 baseline;
# economic owner B may revise them without altering the item transition.
static func _affix_candidates(item: Dictionary, line_id: String, rare: bool) -> Array:
    var row := definition(str(item["recipe_id"]))
    var grade := int(item["r24_grade"])
    var defs: Dictionary = affix_catalogue().get("lines",{})
    var used: Dictionary = {}
    var a_count := 0
    for line in item.get("r24_affixes",[]):
        if str(line["id"]) == line_id:
            continue
        used[str(line["id"])] = true
        if str(defs[str(line["id"])]["pool"]) == "A":
            a_count += 1
    var options: Array = []
    for raw_id in defs:
        var id := str(raw_id)
        var def: Dictionary = defs[id]
        if id == line_id or used.has(id) or str(def["slot"]) != str(row["slot"]) or six_grade(int(def["minimum_grade"])) > grade or not _affix_supported(def) or int(def["weight"]) <= 0 or (str(def["pool"]) == "rare") != rare or (str(def["pool"]) == "A" and a_count >= 2):
            continue
        options.append(id)
    options.sort()
    return options

static func _affix_index(item: Dictionary, line_id: String) -> int:
    var lines: Array = item.get("r24_affixes",[])
    for i in range(lines.size()):
        if str(lines[i]["id"]) == line_id:
            return i
    return -1

static func set_affix_lock(state: SimulationState, item_id: String, line_id: String, locked: bool) -> bool:
    var item: Dictionary = state.sect.equipment_items.get(item_id,{})
    if not enabled(state) or not _enhancement_storage_eligible(state,item,item_id) or not current_quality(item):
        return false
    var index := _affix_index(item,line_id)
    if index < 0:
        return false
    var lines: Array = item["r24_affixes"]
    if locked:
        var unlocked := 0
        for line in lines:
            if not bool(line.get("locked",false)):
                unlocked += 1
        if unlocked <= 1 and not bool(lines[index].get("locked",false)):
            return false
    lines[index]["locked"] = locked
    state.sect.equipment_event_count += 1
    return true

static func _affix_plan(state: SimulationState, site: BuildingState, worker: DiscipleState, item_id: String, kind: String, option: String, level: int, band: int) -> Dictionary:
    var item: Dictionary = state.sect.equipment_items.get(item_id,{})
    if not _enhancement_storage_eligible(state,item,item_id) or not current_quality(item):
        return {"ok":false,"reason":"affix_requires_current_unreserved_storage_item"}
    var recipe := str(item["recipe_id"])
    var row := definition(recipe)
    var grade := int(item["r24_grade"])
    var data := site.production_state
    if not data.get("blueprints",{}).has(recipe) or not data.get("learned",{}).get(str(worker.id),{}).has(recipe):
        return {"ok":false,"reason":"affix_recipe_not_learned"}
    var index := _affix_index(item,option)
    if index < 0:
        return {"ok":false,"reason":"affix_line_missing"}
    var line: Dictionary = item["r24_affixes"][index]
    if bool(line.get("locked",false)):
        return {"ok":false,"reason":"affix_line_locked"}
    var defs: Dictionary = affix_catalogue().get("lines",{})
    var def: Dictionary = defs[option]
    var rare := str(def["pool"]) == "rare"
    var profile := _affix_grade(grade,true)
    var low := float(def["min_magnitude"])
    var high := float(def["max_magnitude"])
    var u := float(line.get("percentile",0.0 if is_equal_approx(low,high) else clampf((float(line["value"])/(float(profile["affix_value_factor"])*float(def["sign"]))-low)/(high-low),0.0,1.0)))
    if kind == "refine" and (u >= 1.0-0.000001 or is_equal_approx(low,high)):
        return {"ok":false,"reason":"affix_already_perfect"}
    var candidates := _affix_candidates(item,option,rare) if kind == "reroll" else []
    if kind == "reroll" and candidates.is_empty():
        return {"ok":false,"reason":"no_distinct_legal_affix"}
    var inputs: Dictionary = {}
    var cost_factor := 2.0 if rare else 1.0
    for material in row["bom"]:
        inputs[material] = ceili(float(row["bom"][material])*0.25*cost_factor)
    if rare:
        if not _rare_growth_allowed(data,site,worker,recipe,level):
            return {"ok":false,"reason":"rare_affix_entitlement_required"}
        var material := str(rare_routes().get(str(int(row["realm"])),{}).get("material",""))
        if material.is_empty():
            return {"ok":false,"reason":"rare_affix_source_missing"}
        inputs[material] = int(inputs.get(material,0))+1
    var locked_count := 0
    for other in item["r24_affixes"]:
        if bool(other.get("locked",false)):
            locked_count += 1
    var fee := ceili(float(row["value"])*(0.05 if kind == "refine" else 0.03)*cost_factor*(1.0+0.25*locked_count if kind == "reroll" else 1.0))
    return {"ok":true,"kind":kind,"item_id":item_id,"recipe":recipe,"grade":grade,"line_id":option,"before":line.duplicate(true),"candidates":candidates,"percentile":u,
        "reserved_ids":[item_id],"inputs":inputs,"fee_lt":fee,"seconds":maxi(1,ceili(float(row["seconds"])*0.15*cost_factor)),"wage_cents":ceili(float(row["wage_cents"][band])*0.15*cost_factor)}

static func affix_quote(state: SimulationState, worker_id: StringName, item_id: String, kind: String, line_id: String) -> Dictionary:
    if not enabled(state) or not state.disciples.has(worker_id) or kind not in ["reroll","refine"]:
        return {"ok":false,"reason":"forge_not_enabled"}
    var worker: DiscipleState = state.disciples[worker_id]
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE or not _available(state,worker) or not buildings.active_worker_ids(state,site).has(worker_id):
        return {"ok":false,"reason":"no_eligible_forge_worker"}
    var level := WorkforceSystem.new().profession_level_for_state(state,worker,WorkforceSystem.PROF_FORGING)
    var band := 4 if level >= 500 else (3 if level >= 250 else (2 if level >= 100 else (1 if level >= 25 else 0)))
    return _affix_plan(state,site,worker,item_id,kind,line_id,level,band)

static func _complete_affix(state: SimulationState, job: Dictionary) -> bool:
    var plan: Dictionary = job.get("growth_plan",{})
    if not bool(plan.get("ok",false)):
        return false
    var id := str(plan["item_id"])
    var item := _growth_storage_snapshot(state,id)
    if item.is_empty() or str(item["recipe_id"]) != str(plan["recipe"]) or int(item["r24_grade"]) != int(plan["grade"]):
        return false
    var index := _affix_index(item,str(plan["line_id"]))
    if index < 0 or not persisted_values_match(item["r24_affixes"][index],plan["before"]):
        return false
    var defs: Dictionary = affix_catalogue().get("lines",{})
    var line_id := str(plan["line_id"])
    var u := minf(1.0,float(plan["percentile"])+0.05)
    if str(plan["kind"]) == "reroll":
        var rare := str(defs[line_id]["pool"]) == "rare"
        var candidates := _affix_candidates(item,line_id,rare)
        if not persisted_values_match(candidates,plan["candidates"]) or candidates.is_empty():
            return false
        var total := 0
        for candidate in candidates:
            total += int(defs[candidate]["weight"])
        var rng := RandomNumberGenerator.new()
        rng.seed = (str(state.seed)+":"+str(job["job_id"])+":affix-reroll").hash()
        var roll := rng.randi_range(1,total)
        for candidate in candidates:
            roll -= int(defs[candidate]["weight"])
            if roll <= 0:
                line_id = str(candidate)
                break
        u = rng.randf()
    var def: Dictionary = defs[line_id]
    var profile := _affix_grade(int(item["r24_grade"]),true)
    item["r24_affixes"][index] = {"id":line_id,"percentile":u,"value":lerpf(float(def["min_magnitude"]),float(def["max_magnitude"]),u)*float(profile["affix_value_factor"])*float(def["sign"])}
    if not valid_item(item):
        return false
    item["r24_last_affix_job"] = str(job["job_id"])
    state.sect.equipment_items[id] = item
    state.sect.equipment_event_count += 1
    return true

# The existing production + combat policies authorize a bounded self-gear
# demand. Only personally learned ordinary recipes, empty unlocked nonweapon
# slots and actual paid work qualify. Do not auto research or mass manufacture.
# V3 uses the existing forge queue, worker reservation, scheduler clock,
# warehouse and terminal receipt. The data helper does not create items.
const V3_PRODUCTION_DATA := "res://src/simulation/economy/economy_v3_r1_r3.gd"

static func v3_production_active(state: SimulationState) -> bool:
    return enabled(state) and bool(state.sect.economy_a_policy.get("economy_v3_r1_r3",false)) and EconomySystem.new().live_business_enabled(state)

static func v3_refinement_candidate(state: SimulationState, worker: DiscipleState) -> String:
    if not v3_production_active(state) or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION or not _available(state,worker):
        return ""
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE or worker.work_group_id != site.worker_group_id or not buildings.active_worker_ids(state,site).has(worker.id) or occupied_job_slots(site.production_state.get("jobs",[])) >= buildings.worker_slots(site):
        return ""
    var hall := buildings.primary_building(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    if hall == null or not bool(state.sect.sx01_pill_policy.get("auto_production",false)) or str(state.sect.sx01_pill_policy.get("recipe_mode","")) != "fixed":
        return ""
    var demand := buildings.v3_alchemy_requirements(state,hall)
    var adapter = load(V3_PRODUCTION_DATA)
    if adapter == null:
        return ""
    var wh := WarehouseSystem.new()
    var level := WorkforceSystem.new().profession_level_for_state(state,worker,WorkforceSystem.PROF_FORGING)
    for id in demand:
        if ResourceRegistry.v3_refined_base(StringName(id)).is_empty():
            continue
        var pending := 0
        for job in site.production_state.get("jobs",[]):
            if str(job.get("kind","")) == "v3_refine_material" and str(job.get("template_id","")) == str(id):
                pending += int(job.get("v3_output_units",0))
        if wh.v3_available_quantity(state,StringName(id))+pending >= int(demand[id]):
            continue
        if bool(wh.rule(state,StringName(id)).get("locked",false)):
            continue
        var plan: Dictionary = adapter.refinement_plan(StringName(id))
        if not plan.is_empty() and site.level >= int(plan["facility_level"]) and level >= int(plan["profession_min"]) and realm(worker) >= int(plan["prep_realm"]) and wh.can_consume_v3_requirements(state,plan["inputs_v3"]):
            return str(id)
    return ""

static func _v3_start_production(state: SimulationState, worker_id: StringName, template_id: String, grade: int, material: bool) -> Dictionary:
    if not v3_production_active(state):
        return {"ok":false,"reason":"v3_forge_inactive"}
    var worker: DiscipleState = state.disciples.get(worker_id)
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE or not _available(state,worker) or worker.work_group_id != site.worker_group_id or not buildings.active_worker_ids(state,site).has(worker_id):
        return {"ok":false,"reason":"no_eligible_forge_worker"}
    var data := site.production_state.duplicate(true)
    var jobs: Array = data.get("jobs",[])
    if occupied_job_slots(jobs) >= buildings.worker_slots(site):
        return {"ok":false,"reason":"forge_station_full"}
    for pending in jobs:
        if str(pending.get("kind","")) == "upgrade":
            return {"ok":false,"reason":"forge_upgrade_pending"}
    var adapter = load(V3_PRODUCTION_DATA)
    if adapter == null:
        return {"ok":false,"reason":"v3_source_data_missing"}
    var wh := WarehouseSystem.new()
    var plan: Dictionary = {}
    var field_tool := ResourceRegistry.v3_field_tool_grade(StringName(template_id)) > 0
    if material:
        plan = adapter.field_tool_plan(StringName(template_id)) if field_tool else adapter.refinement_plan(StringName(template_id))
    else:
        var row := definition(template_id)
        if row.is_empty() or not data.get("blueprints",{}).has(template_id) or not data.get("learned",{}).get(str(worker_id),{}).has(template_id):
            return {"ok":false,"reason":"blueprint_not_learned"}
        if grade < 1 or grade > 4:
            return {"ok":false,"reason":"v3_Q5_Q6_rare_source_hold"}
        plan = adapter.gear_admission(state,template_id,grade)
        if grade == 1 and (plan.is_empty() or not wh.can_consume_v3_requirements(state,plan.get("inputs_v3",{}))):
            var alternate: Dictionary = adapter.gear_admission(state,template_id,1,true)
            if not alternate.is_empty() and bool(alternate.get("fiber_alternative",false)) and wh.can_consume_v3_requirements(state,alternate.get("inputs_v3",{})):
                plan = alternate
    if plan.is_empty():
        return {"ok":false,"reason":"v3_forge_recipe_or_source_missing"}
    var level := WorkforceSystem.new().profession_level_for_state(state,worker,WorkforceSystem.PROF_FORGING)
    if site.level < int(plan["facility_level"]) or level < int(plan["profession_min"]) or realm(worker) < int(plan["prep_realm"]):
        return {"ok":false,"reason":"v3_forge_level_profession_or_realm_required",
            "required_level":int(plan["facility_level"]),"required_profession":int(plan["profession_min"]),"required_realm":int(plan["prep_realm"])}
    var economy := EconomySystem.new()
    var standard := int(plan["standard_work"])
    var contract := economy.labor_snapshot(state,worker,WorkforceSystem.PROF_FORGING,standard,not material,0)
    if contract.is_empty() or not economy.r24_can_admit(state,0):
        return {"ok":false,"reason":"v3_forge_labor_unavailable"}
    var sequence := int(data.get("sequence",0))+1
    var id := "r24-forge:%s:%d"%[str(site.id),sequence]
    if data.get("settled_jobs",{}).has(id) or state.sect.economy_a_receipts.has("wage:"+id):
        return {"ok":false,"reason":"forge_job_sequence_conflict"}
    var exact: Dictionary = plan["inputs_v3"].duplicate(true)
    if not wh.consume_v3_requirements(state,exact):
        return {"ok":false,"reason":"insufficient_or_reserved_v3_inputs","requirements_v3":exact}
    var speed := clampf(ProfessionModifierSystem.new().total_work_speed_factor(state,worker,level)*forge_gear_factor(state,worker,"profession_work_speed"),0.25,2.1)
    var duration := maxi(1,ceili(float(plan["cycle_minutes"])/speed))
    var xp := WorkforceSystem.new().expected_profession_xp_gain(state,worker,WorkforceSystem.PROF_FORGING,WorkforceSystem.r24_workload_base_xp(float(standard)))*forge_gear_factor(state,worker,"profession_xp")
    var job := {"job_id":id,"worker_id":str(worker_id),"kind":("v3_field_tool" if field_tool else "v3_refine_material") if material else "craft",
        "template_id":template_id,"item_id":"","target":0,"distribution":"v3_q%d"%grade,
        "inputs":{},"inputs_v3":exact,"unit_schema":3,"quality_schema":QUALITY_SCHEMA,
        "v3_grade":grade,"v3_fiber_alternative":bool(plan.get("fiber_alternative",false)),
        "started_tick":state.tick,"finish_tick":state.tick+duration,"r24_wage_cents":0,
        "fee":0,"forge_xp":xp,"mentor_id":"","labor_contract":contract,"item_snapshots":{}}
    if material:
        job["v3_output_units"] = int(plan["output_v3"])
    else:
        # Salvage remains conservative in legacy whole lots; exact paid
        # inputs are retained separately. Never return unspent raw material.
        job["paid_base_bom"] = _admitted_base_bom(_salvage_basis(template_id),adapter.whole_lot_floor(exact))
    _init_work_clock(job)
    job["work_has_passive"] = false
    jobs.append(job)
    data["jobs"] = jobs
    data["sequence"] = sequence
    site.production_state = data
    worker.current_action = &"HOLD"
    state.building_event_count += 1
    return {"ok":true,"job_id":id,"finish_tick":job["finish_tick"],"requirements_v3":exact,"quality":grade}

static func _v3_frozen_job_valid(job: Dictionary) -> bool:
    if int(job.get("unit_schema",0)) != 3:
        return not job.has("inputs_v3") and str(job.get("kind","")) not in ["v3_refine_material","v3_field_tool"]
    var adapter = load(V3_PRODUCTION_DATA)
    if adapter == null or not job.get("inputs",{}).is_empty() or int(job.get("r24_wage_cents",-1)) != 0 or not str(job.get("mentor_id","")).is_empty() or int(job.get("fee",-1)) != 0:
        return false
    var contract: Dictionary = job.get("labor_contract",{})
    if str(contract.get("profession","")) != "forging" or str(contract.get("worker_id","")) != str(job.get("worker_id","")):
        return false
    if str(job.get("kind","")) in ["v3_refine_material","v3_field_tool"]:
        var plan: Dictionary = adapter.field_tool_plan(StringName(job.get("template_id",""))) if str(job["kind"]) == "v3_field_tool" else adapter.refinement_plan(StringName(job.get("template_id","")))
        return not plan.is_empty() and int(job.get("v3_output_units",0)) == int(plan["output_v3"]) and int(contract.get("seconds",0)) == int(plan["standard_work"]) and not bool(contract.get("premium",false)) and persisted_values_match(job.get("inputs_v3",{}),plan["inputs_v3"])
    if str(job.get("kind","")) != "craft" or not bool(contract.get("premium",false)) or not adapter.frozen_gear_matches(job):
        return false
    var basis := _admitted_base_bom(_salvage_basis(str(job["template_id"])),adapter.whole_lot_floor(job["inputs_v3"]))
    return persisted_values_match(basis,job.get("paid_base_bom",{}))

static func auto_forge_candidate(state: SimulationState, worker: DiscipleState) -> String:
    var refine_candidate := v3_refinement_candidate(state,worker)
    if not refine_candidate.is_empty():
        return refine_candidate
    if not enabled(state) or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION or state.sect.equipment_policy != EquipmentSystem.POLICY_COMBAT or not _available(state,worker):
        return ""
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE or worker.work_group_id != &"forge_hall" or not buildings.active_worker_ids(state,site).has(worker.id):
        return ""
    var data: Dictionary = site.production_state
    var jobs: Array = data.get("jobs",[])
    if occupied_job_slots(jobs) >= buildings.worker_slots(site):
        return ""
    var pending_slots: Dictionary = {}
    for job in jobs:
        if str(job.get("kind","")) == "upgrade":
            return ""
        if str(job.get("kind","")) == "craft":
            var pending_row := definition(str(job.get("template_id","")))
            pending_slots[str(pending_row.get("slot",""))] = true
    var stocked_slots: Dictionary = {}
    var stocked_items: Dictionary = {}
    var economy := EconomySystem.new()
    var live_demand := economy.live_business_enabled(state)
    var customers: Array = []
    if live_demand:
        var roster: Array = state.disciples.keys()
        roster.sort()
        for id in roster:
            var customer: DiscipleState = state.disciples[id]
            if customer == worker or (customer != null and customer.direct_command.is_empty() and worker_available_for_mentoring(state,customer)):
                customers.append(customer)
    for raw_item_id in state.sect.equipment_items:
        var item_id := str(raw_item_id)
        var value = state.sect.equipment_items[raw_item_id]
        # Match automatic storage issue: only an identified, earned and
        # currently unreserved item can satisfy this worker's demand.
        if not value is Dictionary or str(value.get("id","")) != item_id or str(value.get("location","")) != "storage" or not str(value.get("owner_id","")).is_empty() or not bool(value.get("r24_earned",false)):
            continue
        if str(value.get("r24_source_kind","")) not in ["craft","loot"] or str(value.get("r24_source_receipt","")).is_empty() or item_reserved(state,item_id) or not valid_item(value):
            continue
        var stock_slot := str(value.get("slot",""))
        if can_equip(worker,value):
            stocked_slots[stock_slot] = true
        if live_demand:
            var entries: Array = stocked_items.get(stock_slot,[])
            entries.append(value)
            stocked_items[stock_slot] = entries
    var personal: Dictionary = data.get("learned",{}).get(str(worker.id),{})
    var ids: Array = personal.keys()
    ids.sort()
    var warehouse := WarehouseSystem.new()
    var level := WorkforceSystem.new().profession_level_for_state(state,worker,WorkforceSystem.PROF_FORGING)
    var band := 4 if level >= 500 else (3 if level >= 250 else (2 if level >= 100 else (1 if level >= 25 else 0)))
    var best := ""
    var best_realm := -1
    for raw_id in ids:
        var id := str(raw_id)
        var row := definition(id)
        if row.is_empty() or not data.get("blueprints",{}).has(id) or not str(row.get("set_lineage","")).is_empty():
            continue
        var slot := str(row["slot"])
        if slot == "weapon" or not EquipmentSystem.R24_SLOTS.has(StringName(slot)) or pending_slots.has(slot):
            continue
        if not live_demand and (bool(worker.locked_equipment_slots.get(slot,false)) or not str(worker.equipped_items.get(slot,"")).is_empty() or stocked_slots.has(slot)):
            continue
        var required := int(row["level"])
        if int(row["realm"]) >= 3:
            for material in row["bom"]:
                if str(material).begins_with("tmb.monster.material."):
                    required = maxi(30,required)
        var v3_exact := false
        var inputs_ready := warehouse.can_consume_requirements(state,row["bom"])
        if v3_production_active(state):
            var adapter = load(V3_PRODUCTION_DATA)
            var v3_row: Dictionary = adapter.gear_row(id) if adapter != null else {}
            if not v3_row.is_empty():
                v3_exact = true
                var plan: Dictionary = adapter.gear_admission(state,id,1)
                if plan.is_empty() or not warehouse.can_consume_v3_requirements(state,plan.get("inputs_v3",{})):
                    plan = adapter.gear_admission(state,id,1,true)
                inputs_ready = not plan.is_empty() and warehouse.can_consume_v3_requirements(state,plan.get("inputs_v3",{})) and level >= int(plan["profession_min"]) and realm(worker) >= int(plan["prep_realm"])
                required = int(plan.get("facility_level",required))
        if site.level < required or (not v3_exact and realm(worker) < int(row["realm"])) or not inputs_ready:
            continue
        if live_demand:
            # Actual solvent customer demand, not the craftsman's own slots.
            # Price the highest basic grade to avoid an unaffordable roll.
            var demanded := false
            var maximum_price := EconomySystem.merchant_gear_grade_quote(int(row.get("value",0)),1 if v3_exact else 3)
            for raw_customer in customers:
                var customer: DiscipleState = raw_customer
                if realm(customer) < int(row["realm"]) or bool(customer.locked_equipment_slots.get(slot,false)) or not str(customer.equipped_items.get(slot,"")).is_empty() or not economy.merchant_auto_investment_can_spend(state,customer,maximum_price,"merchant-demand:"+id):
                    continue
                var supplied := false
                for available_item in stocked_items.get(slot,[]):
                    if can_equip(customer,available_item) and economy.merchant_auto_investment_can_spend(state,customer,economy.merchant_gear_price(available_item),"merchant-demand-stock:"+str(available_item["id"])):
                        supplied = true
                        break
                if not supplied:
                    demanded = true
                    break
            if not demanded:
                continue
        var labor := WorkforceSystem.r24_craft_workload_quote(int(row["seconds"]),int(row["wage_cents"][band]),"basic")
        if labor.is_empty() or not economy.r24_can_admit(state,0 if economy.live_labor_enabled(state,worker) else int(labor["wage_cents"])):
            continue
        if int(row["realm"]) > best_realm:
            best = id
            best_realm = int(row["realm"])
    return best

# Keep the existing equipped ownership and reserve the real item in its slot.
static func _personal_enhancement_owner(state: SimulationState, item: Dictionary, id: String) -> DiscipleState:
    if not bool(item.get("r24_earned",false)) or str(item.get("id","")) != id or str(item.get("location","")) != "equipped" or not valid_item(item):
        return null
    var owner: DiscipleState = state.disciples.get(StringName(item.get("owner_id","")))
    if owner == null or str(owner.equipped_items.get(str(item.get("slot","")),"")) != id:
        return null
    return owner

static func _personal_enhancement_paid(state: SimulationState, job: Dictionary) -> bool:
    var amount := int(job.get("personal_enhancement_cost",0))
    if amount <= 0 or str(job.get("kind","")) != "enhance":
        return false
    var id := str(job.get("item_id",""))
    var item: Dictionary = state.sect.equipment_items.get(id,{})
    var owner := _personal_enhancement_owner(state,item,id)
    if owner == null or str(owner.id) != str(job.get("personal_enhancement_owner","")):
        return false
    var receipt: Dictionary = state.sect.economy_a_receipts.get("merchant-enhance:"+str(job["job_id"]),{})
    return str(receipt.get("kind","")) == "merchant_equipment" and str(receipt.get("product_kind","")) == "enhance" and str(receipt.get("disciple_id","")) == str(owner.id) and str(receipt.get("item_id","")) == id and int(receipt.get("cost",0)) == amount and int(receipt.get("refund",0)) == 0

static func auto_personal_enhancement(state: SimulationState) -> Dictionary:
    var economy := EconomySystem.new()
    if not enabled(state) or not economy.live_business_enabled(state) or not state.sect.workforce_enabled or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION or state.sect.equipment_policy != EquipmentSystem.POLICY_COMBAT:
        return {"ok":false,"reason":"personal_enhancement_policy"}
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE or occupied_job_slots(site.production_state.get("jobs",[])) >= buildings.worker_slots(site):
        return {"ok":false,"reason":"personal_enhancement_site"}
    for pending in site.production_state.get("jobs",[]):
        if str(pending.get("kind","")) == "upgrade":
            return {"ok":false,"reason":"personal_enhancement_upgrade_pending"}
    var workforce := WorkforceSystem.new()
    var warehouse := WarehouseSystem.new()
    var ids: Array = state.sect.equipment_items.keys()
    ids.sort()
    if WorkforceSystem.pve_priority_share(state) > 0:
        var hunter_items: Array = []
        var other_items: Array = []
        for raw_id in ids:
            var candidate: Dictionary = state.sect.equipment_items[raw_id]
            var buyer: DiscipleState = state.disciples.get(StringName(str(candidate.get("owner_id",""))))
            if WorkforceSystem.pve_hunt_intent(state,buyer):
                hunter_items.append(raw_id)
            else:
                other_items.append(raw_id)
        ids = hunter_items+other_items
    for worker_id in buildings.active_worker_ids(state,site):
        var worker: DiscipleState = state.disciples.get(worker_id)
        if not worker_available_for_mentoring(state,worker) or workforce.command_kind(worker) != &"" or workforce.effective_priority(state,worker,WorkforceSystem.PROF_FORGING) <= 0:
            continue
        var profession_level := workforce.profession_level_for_state(state,worker,WorkforceSystem.PROF_FORGING)
        var band := 4 if profession_level >= 500 else (3 if profession_level >= 250 else (2 if profession_level >= 100 else (1 if profession_level >= 25 else 0)))
        for raw_id in ids:
            var id := str(raw_id)
            var item: Dictionary = state.sect.equipment_items[raw_id]
            if str(item.get("location","")) != "equipped" or item_reserved(state,id) or int(item.get("r24_enhancement",0)) >= MAX_ENHANCEMENT:
                continue
            var owner := _personal_enhancement_owner(state,item,id)
            if owner == null or owner.hp <= 0.0 or owner.region_id != &"sect" or not owner.active_pve_encounter_id.is_empty() or bool(owner.locked_equipment_slots.get(str(item["slot"]),false)):
                continue
            var template := str(item["recipe_id"])
            # Auto orders never deliberately risk an existing enhancement
            # level. Manual commands retain their authored protection choice.
            var protected := int(item["r24_enhancement"]) >= 14
            var plan := enhancement_quote(template,int(item["r24_grade"]),int(item["r24_enhancement"]),1,protected,int(enhancement_progress(item)["xp"]),current_quality(item))
            if not bool(plan.get("ok",false)):
                continue
            var fee := int(plan["fee_lt"])
            var wage := int(plan["wage_cents"][band])
            var price := economy.merchant_enhancement_price(template,plan["bom"],fee,wage,state)
            if price <= 0 or price > int(maxi(0,owner.spirit_stones-economy.merchant_reserved_personal_cash(state,owner))/4) or not economy.merchant_auto_investment_can_spend(state,owner,price,"merchant-enhance-preview:"+id) or not economy.r24_can_admit(state,wage,fee):
                continue
            if not economy.optional_inputs_preserve_medicine(state,plan["bom"]):
                continue
            if not warehouse.can_consume_requirements(state,plan["bom"]):
                # Only procure a real funded owner's missing input through
                # the existing finite market. No stock or cash grant.
                var purchased := economy.auto_buy_workshop_shortfall(state,plan["bom"],fee+ceili(float(wage)/100.0),"enhance:"+id)
                if bool(purchased.get("ok",false)):
                    return purchased
                continue
            var result := start_order(state,worker.id,template,"enhance",id,"basic",&"",1,protected)
            if bool(result.get("ok",false)):
                return result
    return {"ok":false,"reason":"personal_enhancement_no_funded_order"}

static func start_order(state: SimulationState, worker_id: StringName, template_id: String, kind: String, item_id: String = "", distribution: String = "basic", mentor_id: StringName = &"", enhancement_packs: int = 1, enhancement_protected: bool = false) -> Dictionary:
    if v3_production_active(state):
        if kind in ["craft","v3_refine_material"] and not ResourceRegistry.v3_refined_base(StringName(template_id)).is_empty():
            return _v3_start_production(state,worker_id,template_id,0,true)
        if kind == "v3_field_tool" and ResourceRegistry.v3_field_tool_grade(StringName(template_id)) > 0:
            return _v3_start_production(state,worker_id,template_id,0,true)
        if kind == "craft":
            var adapter = load(V3_PRODUCTION_DATA)
            var v3_row: Dictionary = adapter.gear_row(template_id) if adapter != null else {}
            if not v3_row.is_empty():
                var grade := 1 if distribution == "basic" else (4 if distribution == "specialized" else (int(distribution.trim_prefix("v3_q")) if distribution.begins_with("v3_q") else 0))
                if mentor_id != &"":
                    return {"ok":false,"reason":"v3_forge_mentor_not_supported"}
                return _v3_start_production(state,worker_id,template_id,grade,false)
            if distribution.begins_with("v3_q"):
                return {"ok":false,"reason":"v3_only_R1_R3"}
    if not enabled(state) or not state.disciples.has(worker_id):
        return {"ok":false,"reason":"forge_not_enabled"}
    var worker: DiscipleState = state.disciples[worker_id]
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var row := definition(template_id)
    if site == null or site.status != BuildingSystem.STATUS_ACTIVE or row.is_empty() \
            or not _available(state,worker) or worker.work_group_id != &"forge_hall" \
            or not buildings.active_worker_ids(state,site).has(worker_id):
        return {"ok":false,"reason":"no_eligible_forge_worker_or_template"}
    var minimum_level := int(row["level"])
    if int(row["realm"]) >= 3:
        for material in row["bom"]:
            if str(material).begins_with("tmb.monster.material."):
                minimum_level = maxi(30,minimum_level)
    if v3_production_active(state) and kind in ["research","learn"]:
        var adapter = load(V3_PRODUCTION_DATA)
        var v3_row: Dictionary = adapter.gear_row(template_id) if adapter != null else {}
        if not v3_row.is_empty():
            minimum_level = int(v3_row["grade_variants"][0]["facility_level"])
            if realm(worker) < maxi(1,int(v3_row["realm"])-1):
                return {"ok":false,"reason":"v3_blueprint_preparation_realm"}
    if site.level < minimum_level:
        return {"ok":false,"reason":"forge_level_required","required_level":minimum_level}
    var data := site.production_state.duplicate(true)
    var jobs: Array = data.get("jobs",[])
    var occupied := occupied_job_slots(jobs)
    if occupied+(2 if mentor_id != &"" else 1) > buildings.worker_slots(site):
        return {"ok":false,"reason":"forge_station_full"}
    for pending in jobs:
        if str(pending.get("kind","")) == "upgrade":
            return {"ok":false,"reason":"forge_upgrade_pending"}
    var books: Dictionary = data.get("blueprints",{})
    var learned: Dictionary = data.get("learned",{})
    var personal: Dictionary = learned.get(str(worker_id),{})
    var inputs: Dictionary = {}
    var seconds := 0
    var passive_seconds := 0
    var forge_xp := 0.0
    var wage := -1
    var fee := 0
    var level := WorkforceSystem.new().profession_level_for_state(state,worker,WorkforceSystem.PROF_FORGING)
    var band := 4 if level >= 500 else (3 if level >= 250 else (2 if level >= 100 else (1 if level >= 25 else 0)))
    var target := 0
    var enhancement_plan: Dictionary = {}
    var material_plan: Dictionary = {}
    var growth_plan: Dictionary = {}
    var enhancement_owner: DiscipleState = null
    var personal_enhancement_cost := 0
    match kind:
        "reroll","refine":
            growth_plan = _affix_plan(state,site,worker,item_id,kind,distribution,level,band)
            if not bool(growth_plan.get("ok",false)):
                return growth_plan
            inputs = growth_plan["inputs"].duplicate(true)
            fee = int(growth_plan["fee_lt"])
            seconds = int(growth_plan["seconds"])
            wage = int(growth_plan["wage_cents"])
        "promote","ascend","transfer":
            growth_plan = _growth_plan(state,site,worker,item_id,kind,distribution,level,band)
            if not bool(growth_plan.get("ok",false)):
                return growth_plan
            inputs = growth_plan["inputs"].duplicate(true)
            fee = int(growth_plan["fee_lt"])
            seconds = int(growth_plan["seconds"])
            wage = int(growth_plan["wage_cents"])
        "enhance_crystal","enhance_ward":
            material_plan = enhancement_material_quote(template_id,kind)
            if not bool(material_plan.get("ok",false)):
                return material_plan
            inputs = material_plan["bom"].duplicate(true)
            fee = int(material_plan["fee_lt"])
            seconds = int(material_plan["seconds"])
            wage = int(material_plan["wage_cents"][band])
        "research":
            if books.has(template_id):
                return {"ok":false,"reason":"blueprint_already_researched"}
            for pending in jobs:
                if str(pending.get("template_id","")) == template_id and str(pending.get("kind","")) == "research":
                    return {"ok":false,"reason":"research_pending"}
            for key in row["bom"]:
                inputs[key] = int(row["bom"][key])*int(row["research_multiplier"])
            fee = int(row["research_fee"])
            seconds = int(row["research_minutes"])*60
        "learn":
            if not books.has(template_id) or personal.has(template_id):
                return {"ok":false,"reason":"blueprint_learning_gate"}
            seconds = int(row["learn_minutes"])*60
        "rare_learn":
            var rare_books: Dictionary = data.get("rare_blueprints",{})
            var rare_personal: Dictionary = data.get("rare_learned",{}).get(str(worker_id),{})
            if site.level < 75 or level < 100 or not personal.has(template_id) or not rare_books.has(template_id) or rare_personal.has(template_id):
                return {"ok":false,"reason":"rare_blueprint_learning_gate"}
            seconds = int(row["learn_minutes"])*60
        "craft":
            if not books.has(template_id) or not personal.has(template_id):
                return {"ok":false,"reason":"blueprint_not_learned"}
            if distribution not in ["basic","specialized","chase"]:
                return {"ok":false,"reason":"unknown_grade_distribution"}
            if distribution == "specialized" and site.level < 20:
                return {"ok":false,"reason":"specialized_forge_level_required"}
            var multiplier := 4 if distribution == "chase" else (2 if distribution == "specialized" else 1)
            for key in row["bom"]:
                inputs[key] = int(row["bom"][key])*multiplier
            if distribution == "chase":
                var rare_books: Dictionary = data.get("rare_blueprints",{})
                var rare_personal: Dictionary = data.get("rare_learned",{}).get(str(worker_id),{})
                var route: Dictionary = rare_routes().get(str(int(row["realm"])),{})
                var material := str(route.get("material",""))
                if site.level < 75 or level < 100 or not rare_books.has(template_id) or not rare_personal.has(template_id) or material.is_empty():
                    return {"ok":false,"reason":"rare_chase_source_or_specialty_required"}
                inputs[material] = int(inputs.get(material,0))+ceili(float(row["realm"])/5.0)
                fee = 20*int(row["realm"])
            var labor := WorkforceSystem.r24_craft_workload_quote(int(row["seconds"]),int(row["wage_cents"][band]),distribution)
            if labor.is_empty():
                return {"ok":false,"reason":"craft_labor_quote_unavailable"}
            seconds = int(labor["seconds"])
            wage = int(labor["wage_cents"])
        "inscribe":
            var item: Dictionary = state.sect.equipment_items.get(item_id,{})
            var variant: Dictionary = chanvan_catalogue().get(distribution,{})
            if site.level < 100 or level < 100 or not personal.has(template_id) or not data.get("rare_blueprints",{}).has(distribution) or variant.is_empty():
                return {"ok":false,"reason":"chanvan_blueprint_or_specialty_required"}
            if not _enhancement_storage_eligible(state,item,item_id) or int(item.get("r24_grade",0)) != (6 if current_quality(item) else 12) or str(item.get("location","")) != "storage" or str(item.get("recipe_id","")) != template_id or not str(item.get("r24_chanvan","")).is_empty() or str(variant["slot"]) != str(row["slot"]) or int(variant["realm"]) != int(row["realm"]):
                return {"ok":false,"reason":"chanvan_requires_matching_empty_max_grade_item"}
            for pending in jobs:
                if str(pending.get("item_id","")) == item_id:
                    return {"ok":false,"reason":"item_reserved"}
            inputs = variant["inscription_inputs"].duplicate(true)
            fee = int(variant["fee_lt"])
            seconds = int(variant["minutes"])*60
        "enhance":
            var item: Dictionary = state.sect.equipment_items.get(item_id,{})
            if str(item.get("recipe_id","")) != template_id:
                return {"ok":false,"reason":"enhancement_template_mismatch"}
            if not _enhancement_storage_eligible(state,item,item_id):
                if EconomySystem.new().live_business_enabled(state) and not item_reserved(state,item_id):
                    enhancement_owner = _personal_enhancement_owner(state,item,item_id)
                if enhancement_owner == null or enhancement_owner.hp <= 0.0 or enhancement_owner.region_id != &"sect" or not enhancement_owner.active_pve_encounter_id.is_empty():
                    return {"ok":false,"reason":"enhancement_requires_storage_or_present_owner"}
            for pending in jobs:
                if str(pending.get("item_id","")) == item_id:
                    return {"ok":false,"reason":"item_reserved"}
            target = int(item.get("r24_enhancement",0))+1
            if target > MAX_ENHANCEMENT:
                return {"ok":false,"reason":"enhancement_max_reached","max_level":MAX_ENHANCEMENT}
            enhancement_plan = enhancement_quote(template_id,int(item["r24_grade"]),target-1,enhancement_packs,enhancement_protected,int(enhancement_progress(item)["xp"]),current_quality(item))
            if not bool(enhancement_plan.get("ok",false)):
                return enhancement_plan
            inputs = enhancement_plan["bom"].duplicate(true)
            fee = int(enhancement_plan["fee_lt"])
            seconds = int(enhancement_plan["seconds"])
            passive_seconds = int(enhancement_plan["passive_seconds"])
            wage = int(enhancement_plan["wage_cents"][band])
        _:
            return {"ok":false,"reason":"unknown_order"}
    if kind == "enhance":
        var service_item: Dictionary = state.sect.equipment_items[item_id]
        if current_quality(service_item):
            var service_grade := int(service_item["r24_grade"])
            var before_service := service_cost(template_id,service_grade,target-1)
            var after_service := service_cost(template_id,service_grade,target)
            enhancement_plan["service_gain"] = _service_difference(after_service,before_service)
            enhancement_plan["service_ceilings"] = {}
            for service_level in range(maxi(0,target-3),target+1):
                enhancement_plan["service_ceilings"][str(service_level)] = service_cost(template_id,service_grade,service_level)
    var mentor: DiscipleState = null
    if mentor_id != &"":
        if kind not in ["learn","rare_learn"] or mentor_id == worker_id:
            return {"ok":false,"reason":"mentor_requires_distinct_learning_pair"}
        mentor = state.disciples.get(mentor_id)
        if not _available(state,mentor) or mentor.work_group_id != &"forge_hall" or not buildings.active_worker_ids(state,site).has(mentor_id):
            return {"ok":false,"reason":"mentor_not_available"}
        var mentor_level := WorkforceSystem.new().profession_level_for_state(state,mentor,WorkforceSystem.PROF_FORGING)
        var mentor_books: Dictionary = data.get("rare_learned" if kind == "rare_learn" else "learned",{}).get(str(mentor_id),{})
        if mentor_level <= level or not mentor_books.has(template_id):
            return {"ok":false,"reason":"mentor_requires_owned_blueprint_and_higher_profession"}
        var mentor_band := 4 if mentor_level >= 500 else (3 if mentor_level >= 250 else (2 if mentor_level >= 100 else (1 if mentor_level >= 25 else 0)))
        wage = mentor_quote_cents(int(row["wage_cents"][mentor_band]),int(row["seconds"]),seconds)
        if wage < 0:
            return {"ok":false,"reason":"mentor_quote_unavailable"}
    if kind in ["craft","enhance","promote","ascend","transfer","enhance_crystal","enhance_ward","reroll","refine"] and seconds > 0:
        var speed := ProfessionModifierSystem.new().total_work_speed_factor(state,worker,level)*forge_gear_factor(state,worker,"profession_work_speed",kind == "craft" and distribution == "chase")
        var standard_xp := WorkforceSystem.r24_workload_base_xp(float(seconds))
        seconds = maxi(1,ceili(float(seconds)/speed))
        forge_xp = WorkforceSystem.new().expected_profession_xp_gain(state,worker,WorkforceSystem.PROF_FORGING,standard_xp)*forge_gear_factor(state,worker,"profession_xp")
    var income_contract := EconomySystem.new().labor_snapshot(state,worker,WorkforceSystem.PROF_FORGING,seconds,kind == "craft",wage) if kind in ["craft","enhance_crystal","enhance_ward"] and mentor_id == &"" and wage >= 0 and passive_seconds == 0 else {}
    if not income_contract.is_empty():
        wage = 0
    var sequence := int(data.get("sequence",0))+1
    var job_id := "r24-forge:%s:%d"%[str(site.id),sequence]
    var merchant := EconomySystem.new()
    var purchase_key := "merchant-enhance:"+job_id
    if enhancement_owner != null:
        personal_enhancement_cost = merchant.merchant_enhancement_price(template_id,inputs,fee,wage,state)
        if not merchant.merchant_can_spend(state,enhancement_owner,personal_enhancement_cost,purchase_key):
            return {"ok":false,"reason":"personal_enhancement_unaffordable","price":personal_enhancement_cost}
    if seconds <= 0 or not merchant.r24_can_admit(state,wage,fee) \
            or merchant.r24_available_cash(state) < fee \
            or not WarehouseSystem.new().consume_requirements(state,inputs):
        return {"ok":false,"reason":"forge_order_unfunded_or_materials_missing"}
    state.sect.spirit_stones -= fee
    if enhancement_owner != null:
        merchant.merchant_record_spend(state,enhancement_owner,personal_enhancement_cost,purchase_key,item_id,"enhance")
    if fee > 0:
        var paid_cost := inputs.duplicate(true)
        paid_cost["spirit_stones"] = fee
        EconomySystem.new().record_capital_payment(state,job_id,str(site.id),"production_fee",paid_cost)
    jobs.append({"job_id":job_id,"worker_id":str(worker_id),"kind":kind,"template_id":template_id,
        "item_id":item_id,"target":target,"distribution":distribution,"inputs":inputs,
        "quality_schema":QUALITY_SCHEMA,"started_tick":state.tick,"finish_tick":state.tick+maxi(1,ceili(float(seconds+passive_seconds)/60.0)),
        "paid_base_bom":_admitted_base_bom(_salvage_basis(template_id),inputs) if kind == "craft" else {},
        "r24_wage_cents":wage,"fee":fee,"forge_xp":forge_xp,"mentor_id":str(mentor_id),"enhancement_plan":enhancement_plan,"enhancement_material_plan":material_plan,"growth_plan":growth_plan,
        "labor_contract":income_contract})
    _init_work_clock(jobs.back())
    # Passive work cannot be priced as active labor without a phase contract.
    jobs.back()["work_has_passive"] = passive_seconds > 0
    jobs.back()["admitted_wage_band"] = band
    if kind == "craft" and not income_contract.is_empty():
        jobs.back()["craft_quality_factor"] = ProfessionModifierSystem.new().production_quality_factor(state,worker,WorkforceSystem.PROF_FORGING,level,site.level)
    if enhancement_owner != null:
        jobs.back()["personal_enhancement_owner"] = str(enhancement_owner.id)
        jobs.back()["personal_enhancement_cost"] = personal_enhancement_cost
    var snapshots: Dictionary = {}
    if kind in ["enhance","promote","ascend","transfer","reroll","refine","inscribe"] and not item_id.is_empty():
        snapshots[item_id] = state.sect.equipment_items[item_id].duplicate(true)
    for reserved_id in growth_plan.get("reserved_ids",[]):
        snapshots[str(reserved_id)] = state.sect.equipment_items[str(reserved_id)].duplicate(true)
    jobs.back()["item_snapshots"] = snapshots
    data["jobs"] = jobs
    data["sequence"] = sequence
    site.production_state = data
    worker.current_action = &"HOLD"
    if mentor != null:
        mentor.current_action = &"HOLD"
    state.building_event_count += 1
    return {"ok":true,"job_id":job_id,"finish_tick":jobs.back()["finish_tick"],"mentor_id":str(mentor_id),"enhancement_plan":enhancement_plan,"growth_plan":growth_plan,"personal_enhancement_cost":personal_enhancement_cost}

static func start_upgrade(state: SimulationState, worker_id: StringName) -> Dictionary:
    if not enabled(state) or not state.disciples.has(worker_id):
        return {"ok":false,"reason":"forge_not_enabled"}
    var worker: DiscipleState = state.disciples[worker_id]
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var hall := buildings.primary_building(state,BuildingSystem.TYPE_MAIN_HALL)
    if site == null or hall == null or site.status != BuildingSystem.STATUS_ACTIVE \
            or not _available(state,worker) or worker.work_group_id != &"forge_hall" \
            or not buildings.active_worker_ids(state,site).has(worker_id):
        return {"ok":false,"reason":"forge_upgrade_worker_missing"}
    var data := site.production_state.duplicate(true)
    if not Array(data.get("jobs",[])).is_empty():
        return {"ok":false,"reason":"forge_busy"}
    var plan: Dictionary = catalogue().get("forge_upgrades",{}).get(str(site.level),{})
    if plan.is_empty() or hall.level < int(plan["hall_min"]):
        return {"ok":false,"reason":"forge_or_hall_level_gate"}
    var fee := int(plan["fee"])
    var inputs: Dictionary = plan["bom"].duplicate(true)
    if not EconomySystem.new().r11_can_invest(state,fee) or not WarehouseSystem.new().consume_requirements(state,inputs):
        return {"ok":false,"reason":"forge_upgrade_unfunded_or_capital_limit"}
    state.sect.spirit_stones -= fee
    var sequence := int(data.get("sequence",0))+1
    var job_id := "r24-forge:%s:%d"%[str(site.id),sequence]
    var duration := maxi(1,int(plan["minutes"]))
    var paid_cost := inputs.duplicate(true)
    paid_cost["spirit_stones"] = fee
    EconomySystem.new().record_capital_payment(state,job_id,str(site.id),"forge_upgrade",paid_cost)
    data["jobs"] = [{"job_id":job_id,"kind":"upgrade","worker_id":str(worker_id),
        "target":site.level+1,"started_tick":state.tick,"finish_tick":state.tick+duration,
        "r24_wage_cents":-1,"inputs":inputs,"fee":fee}]
    _init_work_clock(data["jobs"][0])
    data["sequence"] = sequence
    site.production_state = data
    worker.current_action = &"HOLD"
    state.building_event_count += 1
    return {"ok":true,"job_id":job_id,"finish_tick":state.tick+duration}

static func item_reserved(state: SimulationState, item_id: String) -> bool:
    for value in state.buildings.values():
        if value is BuildingState and value.building_type == BuildingSystem.TYPE_R24_FORGE:
            for job in value.production_state.get("jobs",[]):
                if str(job.get("item_id","")) == item_id or str(job.get("talisman_trade_in",{}).get("item_id","")) == item_id or job.get("growth_plan",{}).get("reserved_ids",[]).has(item_id):
                    return true
    return false

# Prospective work clock on the existing simulation tick. No character EXP,
# wage-rate or duration formula changes; missing historic clocks are not guessed.
static func _init_work_clock(job: Dictionary) -> void:
    job["work_total_ticks"] = maxi(1,int(job["finish_tick"])-int(job["started_tick"]))
    job["work_done_ticks"] = 0
    job["work_last_tick"] = int(job["started_tick"])
    job["work_has_passive"] = false

static func _advance_work_clock(job: Dictionary, now: int, active: bool) -> void:
    if not job.has("work_total_ticks"):
        return
    var elapsed := maxi(0,now-int(job["work_last_tick"]))
    if active:
        job["work_done_ticks"] = mini(int(job["work_total_ticks"]),int(job["work_done_ticks"])+elapsed)
    job["work_last_tick"] = maxi(now,int(job["work_last_tick"]))

# Preserve the frozen remaining active work even when processing resumes
# after multiple ticks. Legacy jobs keep their historical one-tick behavior.
static func _pause_work_clock(job: Dictionary, now: int) -> void:
    if job.has("work_total_ticks"):
        var elapsed := maxi(0,now-int(job["work_last_tick"]))
        job["finish_tick"] = int(job["finish_tick"])+elapsed
    else:
        job["finish_tick"] = int(job["finish_tick"])+1
    _advance_work_clock(job,now,false)

# Cents are a share of the already contracted wage, rounded down; remainder
# stays reserved. This is a prospective whole-active-envelope rule only.
static func _earned_work_cents(job: Dictionary) -> int:
    if int(job.get("r24_wage_cents",-1)) <= 0:
        return 0
    if not job.has("work_total_ticks") or bool(job.get("work_has_passive",false)):
        return -1
    var total := maxi(1,int(job["work_total_ticks"]))
    var done := clampi(int(job["work_done_ticks"]),0,total)
    return floori(float(job["r24_wage_cents"])*float(done)/float(total))

# EQ07: cancellation and reassignment use the same queue and Job ID.
# Until B supplies partial-labor/refund terms, started paid jobs fail closed.
static func cancel_order_quote(state: SimulationState, job_id: String) -> Dictionary:
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site == null or job_id.is_empty():
        return {"ok":false,"reason":"forge_job_missing"}
    for raw in site.production_state.get("jobs",[]):
        var job: Dictionary = raw
        if str(job.get("job_id","")) != job_id:
            continue
        if site.production_state.get("settled_jobs",{}).has(job_id) or state.sect.economy_a_receipts.has("wage:"+job_id):
            return {"ok":false,"reason":"forge_job_already_settled"}
        if str(job.get("kind","")) == "build":
            return {"ok":false,"reason":"forge_construction_cancel_policy_required"}
        if not _valid_handoff_history(state,job):
            return {"ok":false,"reason":"forge_handoff_history_invalid"}
        if not _special_snapshot_matches(site.production_state,job):
            return {"ok":false,"reason":"forge_cancel_special_snapshot_conflict"}
        for reserved_id in job.get("item_snapshots",{}):
            if not persisted_values_match(state.sect.equipment_items.get(str(reserved_id),{}),job["item_snapshots"][reserved_id]):
                return {"ok":false,"reason":"forge_cancel_item_snapshot_conflict"}
        var unstarted := state.tick == int(job.get("started_tick",-1))
        var personal_refund := 0
        if job.has("personal_enhancement_cost"):
            if not _personal_enhancement_paid(state,job):
                return {"ok":false,"reason":"personal_enhancement_receipt_conflict"}
            if unstarted:
                personal_refund = maxi(0,int(job["personal_enhancement_cost"])-int(job.get("fee",0)))
                var payer: DiscipleState = state.disciples.get(StringName(job["personal_enhancement_owner"]))
                if payer == null or payer.spirit_stones > EconomySystem.V2_MAX_STONES-personal_refund or EconomySystem.new().r24_available_cash(state,job_id) < personal_refund:
                    return {"ok":false,"reason":"personal_enhancement_refund_unavailable"}
        if not unstarted and int(job.get("r24_wage_cents",-1)) > 0 and int(job.get("work_last_tick",-1)) != state.tick:
            return {"ok":false,"reason":"forge_wait_for_scheduler_accounting"}
        var due := 0 if unstarted else _earned_work_cents(job)
        if due < 0:
            return {"ok":false,"reason":"historical_or_passive_partial_wage_policy_required"}
        var payee_id := str(job.get("mentor_id",""))
        if payee_id.is_empty():
            payee_id = str(job["worker_id"])
        if due > 0 and (not state.sect.economy_a_enabled or not state.disciples.has(StringName(payee_id))):
            return {"ok":false,"reason":"forge_cancel_payee_unavailable"}
        var returned: Dictionary = job.get("inputs",{}).duplicate(true) if unstarted else {}
        var warehouse := WarehouseSystem.new()
        var exact_return: Dictionary = job.get("inputs_v3",{}).duplicate(true) if unstarted and int(job.get("unit_schema",0)) == 3 else {}
        if not exact_return.is_empty() and not bool(warehouse._v3_changes(state,exact_return,false).get("ok",false)):
            return {"ok":false,"reason":"forge_cancel_exact_return_capacity"}
        for material in returned:
            if int(returned[material]) > WarehouseSystem.MAX_SAFE_STACK-warehouse.quantity(state,StringName(material)):
                return {"ok":false,"reason":"forge_cancel_return_capacity"}
        return {"ok":true,"job_id":job_id,"job":job.duplicate(true),"tick":state.tick,
            "items":returned,"items_v3":exact_return,"fee_refund":0,"wage_due_cents":due,"payee_id":payee_id,
            "wage_released_cents":maxi(0,int(job.get("r24_wage_cents",-1))-due),"personal_refund":personal_refund}
    return {"ok":false,"reason":"forge_job_missing"}

static func cancel_order(state: SimulationState, job_id: String, confirmed: Dictionary) -> Dictionary:
    var quote := cancel_order_quote(state,job_id)
    if not bool(quote.get("ok",false)):
        return quote
    if quote != confirmed:
        return {"ok":false,"reason":"forge_cancel_confirmation_required_or_stale"}
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var before := state.sect.warehouse_resources.duplicate(true)
    var before_parts := state.sect.warehouse_bulk_remainders.duplicate(true)
    var events := state.sect.warehouse_event_count
    var warehouse := WarehouseSystem.new()
    var exact_return: Dictionary = quote.get("items_v3",{})
    if not exact_return.is_empty() and not warehouse.add_v3_requirements(state,exact_return):
        return {"ok":false,"reason":"forge_cancel_exact_return_failed"}
    for material in quote["items"]:
        if not warehouse.add(state,StringName(material),int(quote["items"][material])):
            state.sect.warehouse_resources = before
            state.sect.warehouse_bulk_remainders = before_parts
            state.sect.warehouse_event_count = events
            return {"ok":false,"reason":"forge_cancel_return_failed"}
    var data := site.production_state.duplicate(true)
    var remaining: Array = []
    var job: Dictionary = quote["job"]
    if int(quote["wage_due_cents"]) > 0:
        var payee: DiscipleState = state.disciples.get(StringName(str(quote["payee_id"])))
        var economy := EconomySystem.new()
        var partial: Dictionary = job.get("labor_contract",{}).duplicate(true)
        var delivery := {"kind":"forge_cancelled","work_ticks":int(job.get("work_done_ticks",0))}
        var wage_result: Dictionary
        if bool(partial.get("treasury_funded",false)) and int(quote["wage_due_cents"]) >= 100:
            partial["seconds"] = int(int(quote["wage_due_cents"])/100)
            wage_result = economy.settle_production_income(state,payee,job_id,0,delivery,partial)
        else:
            wage_result = economy.settle_work_wage(state,payee,job_id,int(quote["wage_due_cents"]),delivery)
        if not bool(wage_result.get("ok",false)) or bool(wage_result.get("already_settled",false)):
            state.sect.warehouse_resources = before
            state.sect.warehouse_bulk_remainders = before_parts
            state.sect.warehouse_event_count = events
            return {"ok":false,"reason":"forge_cancel_wage_settlement_failed"}
    var refund := int(quote.get("personal_refund",0))
    if refund > 0:
        var payer: DiscipleState = state.disciples.get(StringName(job["personal_enhancement_owner"]))
        state.sect.spirit_stones -= refund
        payer.spirit_stones += refund
        state.sect.economy_a_receipts["merchant-enhance:"+job_id]["refund"] = refund
        state.sect.economy_a_event_count += 1
    for pending in data.get("jobs",[]):
        if str(pending.get("job_id","")) != job_id:
            remaining.append(pending)
    var settled: Dictionary = data.get("settled_jobs",{})
    settled[job_id] = {"status":"cancelled","kind":str(job["kind"]),"worker_id":str(job["worker_id"]),
        "tick":state.tick,"returned":quote["items"].duplicate(true),"fee_refund":0,"wage_due_cents":int(quote["wage_due_cents"]),"payee_id":str(quote["payee_id"])}
    if not exact_return.is_empty():
        settled[job_id]["returned_v3"] = exact_return.duplicate(true)
    if job.has("handoffs"):
        settled[job_id]["handoffs"] = job["handoffs"].duplicate(true)
        settled[job_id]["original_wage_cents"] = int(job["original_wage_cents"])
        settled[job_id]["final_wage_cents"] = int(job["r24_wage_cents"])
        settled[job_id]["released_wage_cents"] = int(quote["wage_released_cents"])
        if job.has("original_labor_seconds"):
            settled[job_id]["original_labor_seconds"] = int(job["original_labor_seconds"])
            settled[job_id]["labor_contract"] = job["labor_contract"].duplicate(true)
    data["settled_jobs"] = settled
    data["jobs"] = remaining
    site.production_state = data
    for owner_id in [str(job["worker_id"]),str(job.get("mentor_id",""))]:
        var owner: DiscipleState = state.disciples.get(StringName(owner_id))
        if owner != null and owner.region_id == &"sect" and owner.current_action == &"HOLD" and not worker_busy(state,owner.id):
            owner.current_action = &"EVALUATE"
    state.building_event_count += 1
    return quote

# A zero-elapsed, zero-wage research/upgrade job can be reassigned without
# changing any paid quote, outcome seed, learner identity or accrued wage.
# Other jobs require the B-owned remaining wage/qualification quote.
static func reassign_unstarted_order(state: SimulationState, job_id: String, replacement_id: StringName) -> Dictionary:
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var replacement: DiscipleState = state.disciples.get(replacement_id)
    if site == null or not _available(state,replacement) or replacement.work_group_id != &"forge_hall" or not buildings.active_worker_ids(state,site).has(replacement_id):
        return {"ok":false,"reason":"forge_replacement_unavailable"}
    var data := site.production_state.duplicate(true)
    if data.get("settled_jobs",{}).has(job_id) or state.sect.economy_a_receipts.has("wage:"+job_id):
        return {"ok":false,"reason":"forge_job_already_settled"}
    for job in data.get("jobs",[]):
        if str(job.get("job_id","")) != job_id:
            continue
        if int(job.get("r24_wage_cents",-1)) > 0 or not str(job.get("mentor_id","")).is_empty() or str(job.get("kind","")) not in ["research","upgrade"]:
            return {"ok":false,"reason":"forge_reassignment_requires_remaining_work_quote"}
        var previous: DiscipleState = state.disciples.get(StringName(str(job["worker_id"])))
        job["worker_id"] = str(replacement_id)
        site.production_state = data
        replacement.current_action = &"HOLD"
        if previous != null and previous.region_id == &"sect" and previous.current_action == &"HOLD" and not worker_busy(state,previous.id):
            previous.current_action = &"EVALUATE"
        state.building_event_count += 1
        return {"ok":true,"job_id":job_id,"worker_id":str(replacement_id),"finish_tick":int(job["finish_tick"])}
    return {"ok":false,"reason":"forge_job_missing"}

# Paid handoff: preserve original material/fee/seed and total contracted cents.
# Limit to whole-active material production and craft with equal wage band.
# Other categories require a specialized qualification/remaining-work quote.
static func paid_reassignment_quote(state: SimulationState, job_id: String, replacement_id: StringName) -> Dictionary:
    var buildings := BuildingSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var replacement: DiscipleState = state.disciples.get(replacement_id)
    if site == null or not _available(state,replacement) or replacement.work_group_id != &"forge_hall" or not buildings.active_worker_ids(state,site).has(replacement_id):
        return {"ok":false,"reason":"forge_replacement_unavailable"}
    var data := site.production_state
    if data.get("settled_jobs",{}).has(job_id) or state.sect.economy_a_receipts.has("wage:"+job_id):
        return {"ok":false,"reason":"forge_job_already_settled"}
    for job in data.get("jobs",[]):
        if str(job.get("job_id","")) != job_id:
            continue
        if not _special_snapshot_matches(data,job):
            return {"ok":false,"reason":"forge_handoff_special_snapshot_conflict"}
        for reserved_id in job.get("item_snapshots",{}):
            if not persisted_values_match(state.sect.equipment_items.get(str(reserved_id),{}),job["item_snapshots"][reserved_id]):
                return {"ok":false,"reason":"forge_handoff_item_snapshot_conflict"}
        var kind := str(job["kind"])
        if int(job.get("unit_schema",0)) == 3:
            return {"ok":false,"reason":"v3_forge_handoff_exact_contract_required"}
        if kind not in ["enhance_crystal","enhance_ward","craft"] or not str(job.get("mentor_id","")).is_empty() or int(job.get("r24_wage_cents",-1)) < 0 or not state.sect.economy_a_enabled or int(job.get("work_last_tick",-1)) != state.tick:
            return {"ok":false,"reason":"forge_handoff_specialized_quote_required"}
        if not _valid_handoff_history(state,job):
            return {"ok":false,"reason":"forge_handoff_history_invalid"}
        var due := _earned_work_cents(job)
        var left := int(job.get("work_total_ticks",0))-int(job.get("work_done_ticks",0))
        if due < 0 or left <= 0:
            return {"ok":false,"reason":"forge_handoff_work_not_eligible"}
        var level := WorkforceSystem.new().profession_level_for_state(state,replacement,WorkforceSystem.PROF_FORGING)
        var band := 4 if level >= 500 else (3 if level >= 250 else (2 if level >= 100 else (1 if level >= 25 else 0)))
        if band != int(job.get("admitted_wage_band",-1)):
            return {"ok":false,"reason":"forge_handoff_different_wage_band"}
        var template_id := str(job["template_id"])
        if kind == "craft":
            if not data.get("blueprints",{}).has(template_id) or not data.get("learned",{}).get(str(replacement_id),{}).has(template_id):
                return {"ok":false,"reason":"forge_handoff_recipe_not_learned"}
            if str(job.get("distribution","")) == "chase" and not _rare_growth_allowed(data,site,replacement,template_id,level):
                return {"ok":false,"reason":"forge_handoff_rare_recipe_gate"}
        var prior: DiscipleState = state.disciples.get(StringName(str(job["worker_id"])))
        if due > 0 and prior == null:
            return {"ok":false,"reason":"forge_handoff_payee_missing"}
        var wage_left := int(job["r24_wage_cents"])-due
        var income_contract: Dictionary = job.get("labor_contract",{})
        var earned_seconds := 0
        var remaining_seconds := 0
        if not income_contract.is_empty():
            var total_seconds := int(income_contract["seconds"])
            earned_seconds = mini(total_seconds-1,floori(float(total_seconds)*float(job["work_done_ticks"])/float(job["work_total_ticks"])))
            remaining_seconds = total_seconds-earned_seconds
        var segment := job_id+":handoff:"+str(int(job.get("handoff_count",0))+1)
        if state.sect.economy_a_receipts.has("wage:"+segment) or EconomySystem.new().r24_available_cash(state,job_id) < ceili(float(due)/100.0)+ceili(float(wage_left)/100.0):
            return {"ok":false,"reason":"forge_handoff_unfunded_or_replayed"}
        if earned_seconds > 0:
            var completed_contract := income_contract.duplicate(true)
            completed_contract["seconds"] = earned_seconds
            completed_contract["premium"] = false
            if not bool(EconomySystem.new().labor_delivery_preview(state,prior,segment,completed_contract).get("ok",false)):
                return {"ok":false,"reason":"forge_handoff_labor_unavailable"}
        return {"ok":true,"job_id":job_id,"job":job.duplicate(true),"replacement_id":str(replacement_id),"tick":state.tick,
            "segment":segment,"earned_cents":due,"remaining_cents":wage_left,"remaining_ticks":left,
            "earned_labor_seconds":earned_seconds,"remaining_labor_seconds":remaining_seconds}
    return {"ok":false,"reason":"forge_job_missing"}

static func reassign_paid_order(state: SimulationState, job_id: String, replacement_id: StringName, confirmed: Dictionary) -> Dictionary:
    var quote := paid_reassignment_quote(state,job_id,replacement_id)
    if not bool(quote.get("ok",false)):
        return quote
    if quote != confirmed:
        return {"ok":false,"reason":"forge_handoff_confirmation_required_or_stale"}
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var before := site.production_state
    var data := before.duplicate(true)
    var old: Dictionary = quote["job"]
    var replacement: DiscipleState = state.disciples[replacement_id]
    var previous: DiscipleState = state.disciples.get(StringName(str(old["worker_id"])))
    for job in data.get("jobs",[]):
        if str(job.get("job_id","")) != job_id:
            continue
        job["worker_id"] = str(replacement_id)
        job["original_wage_cents"] = int(old.get("original_wage_cents",old["r24_wage_cents"]))
        job["r24_wage_cents"] = int(quote["remaining_cents"])
        job["work_total_ticks"] = int(quote["remaining_ticks"])
        job["work_done_ticks"] = 0
        job["work_last_tick"] = state.tick
        job["finish_tick"] = state.tick+int(quote["remaining_ticks"])
        job["handoff_count"] = int(job.get("handoff_count",0))+1
        # Do not award the replacement XP for another worker's elapsed work.
        job["forge_xp"] = float(old.get("forge_xp",0.0))*float(quote["remaining_ticks"])/float(old["work_total_ticks"])
        job.erase("blocked_reason")
        var history: Array = job.get("handoffs",[])
        history.append({"segment":quote["segment"],"previous":str(old["worker_id"]),"replacement":str(replacement_id),"earned_cents":quote["earned_cents"],"tick":state.tick})
        var income_contract: Dictionary = old.get("labor_contract",{})
        if not income_contract.is_empty():
            job["original_labor_seconds"] = int(old.get("original_labor_seconds",income_contract["seconds"]))
            job["labor_contract"] = income_contract.duplicate(true)
            job["labor_contract"]["seconds"] = int(quote["remaining_labor_seconds"])
            if income_contract.has("premium_reference_lt"):
                job["labor_contract"]["premium_reference_lt"] = floori(float(income_contract["premium_reference_lt"])*float(quote["remaining_labor_seconds"])/float(income_contract["seconds"]))
            job["labor_contract"]["worker_id"] = str(replacement_id)
            history.back()["labor_seconds"] = int(quote["earned_labor_seconds"])
        job["handoffs"] = history
        # Release the old encumbrance before paying its accrued segment;
        # the remaining contract is still included in B's reservation scan.
        site.production_state = data
        if int(quote["earned_cents"]) > 0:
            var paid := EconomySystem.new().settle_work_wage(state,previous,str(quote["segment"]),int(quote["earned_cents"]),{"kind":"forge_handoff","parent_job":job_id})
            if not bool(paid.get("ok",false)) or bool(paid.get("already_settled",false)):
                site.production_state = before
                return {"ok":false,"reason":"forge_handoff_wage_settlement_failed"}
        if int(quote.get("earned_labor_seconds",0)) > 0:
            var completed_contract := income_contract.duplicate(true)
            completed_contract["seconds"] = int(quote["earned_labor_seconds"])
            completed_contract["premium"] = false
            var paid := EconomySystem.new().settle_production_income(state,previous,str(quote["segment"]),0,{"kind":"forge_handoff","parent_job":job_id,"profession":"forging"},completed_contract)
            if not bool(paid.get("ok",false)) or bool(paid.get("already_settled",false)):
                site.production_state = before
                return {"ok":false,"reason":"forge_handoff_labor_settlement_failed"}
        replacement.current_action = &"HOLD"
        if previous != null and previous.region_id == &"sect" and previous.current_action == &"HOLD" and not worker_busy(state,previous.id):
            previous.current_action = &"EVALUATE"
        state.building_event_count += 1
        return quote
    return {"ok":false,"reason":"forge_job_missing"}

# Automatic recovery uses only the existing paid, same-band handoff.
# Explicit production policy and positive forging preference are required.
# Never cancel work, invent a missing payee, or transfer a specialist contract.
static func auto_recover_paused_order(state: SimulationState, site: BuildingState) -> Dictionary:
    if not enabled(state) or site == null or not state.sect.workforce_enabled or site.status != BuildingSystem.STATUS_ACTIVE or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION:
        return {"ok":false,"reason":"auto_handoff_policy"}
    var workforce := WorkforceSystem.new()
    var ids: Array = BuildingSystem.new().active_worker_ids(state,site)
    ids.sort()
    for raw in site.production_state.get("jobs",[]):
        if not raw is Dictionary or str(raw.get("blocked_reason","")) != "worker_unavailable":
            continue
        var job_id := str(raw.get("job_id",""))
        if job_id.is_empty():
            continue
        for id in ids:
            var replacement: DiscipleState = state.disciples.get(id)
            if replacement == null or workforce.effective_priority(state,replacement,WorkforceSystem.PROF_FORGING) <= 0 or workforce.command_kind(replacement) != &"" or not [&"EVALUATE",&"IDLE",&"HOLD"].has(replacement.current_action):
                continue
            var quote := paid_reassignment_quote(state,job_id,replacement.id)
            if not bool(quote.get("ok",false)):
                continue
            var result := reassign_paid_order(state,job_id,replacement.id,quote)
            if bool(result.get("ok",false)):
                return result
    return {"ok":false,"reason":"auto_handoff_no_eligible_contract"}

# Validate the paid handoff chain without repricing or replaying any wage.
static func _valid_handoff_history(state: SimulationState, job: Dictionary) -> bool:
    var history = job.get("handoffs",[])
    if not history is Array or int(job.get("handoff_count",0)) != history.size():
        return false
    var previous := ""
    var total := 0
    var labor_total := 0
    var previous_tick := int(job.get("started_tick",0))
    for index in range(history.size()):
        var entry = history[index]
        if not entry is Dictionary:
            return false
        var segment := str(job.get("job_id",""))+":handoff:"+str(index+1)
        var from_id := str(entry.get("previous",""))
        var to_id := str(entry.get("replacement",""))
        var earned := int(entry.get("earned_cents",-1))
        var tick := int(entry.get("tick",-1))
        if str(entry.get("segment","")) != segment or from_id.is_empty() or to_id.is_empty() or from_id == to_id or earned < 0 or tick < previous_tick or tick > state.tick or (not previous.is_empty() and previous != from_id):
            return false
        var receipt = state.sect.economy_a_receipts.get("wage:"+segment,{})
        if earned > 0:
            if not receipt is Dictionary or str(receipt.get("kind","")) != "wage" or str(receipt.get("worker_id","")) != from_id or int(receipt.get("frozen_wage_cents",-1)) != earned or str(receipt.get("delivery",{}).get("parent_job","")) != str(job.get("job_id","")):
                return false
        elif int(entry.get("labor_seconds",0)) > 0:
            var seconds := int(entry["labor_seconds"])
            if not receipt is Dictionary or str(receipt.get("kind","")) != "wage" or str(receipt.get("worker_id","")) != from_id or int(receipt.get("labor_base",-1)) != seconds or int(receipt.get("labor_bonus",-1)) != 0 or str(receipt.get("delivery",{}).get("parent_job","")) != str(job.get("job_id","")):
                return false
            labor_total += seconds
        elif state.sect.economy_a_receipts.has("wage:"+segment):
            return false
        previous = to_id
        previous_tick = tick
        total += earned
    if history.is_empty():
        return true
    if job.has("original_labor_seconds") and int(job["original_labor_seconds"]) != labor_total+int(job.get("labor_contract",{}).get("seconds",0)):
        return false
    if not job.has("original_labor_seconds") and labor_total > 0:
        return false
    return previous == str(job.get("worker_id","")) and int(job.get("original_wage_cents",-1)) == total+int(job.get("r24_wage_cents",-1))

# Only prospective jobs have a frozen special-item snapshot; do not
# manufacture historical snapshots from the current catalogue or ownership.
static func _special_snapshot_matches(data: Dictionary, job: Dictionary) -> bool:
    var kind := str(job.get("kind",""))
    var bucket := "artifacts" if kind in ["artifact_refine","artifact_attune"] else ("talismans" if kind == "talisman_attune" else "")
    if bucket.is_empty():
        return not job.has("special_item_snapshot")
    var id := str(job.get("item_id",""))
    var items = data.get(bucket,{})
    if id.is_empty() or not items is Dictionary:
        return false
    var current = items.get(id,{})
    if not current is Dictionary or current.is_empty() or str(current.get("id","")) != id or str(current.get("variant","")) != str(job.get("template_id","")):
        return false
    if not (artifact_valid(current) if bucket == "artifacts" else talisman_occupies_slot(current)):
        return false
    return not job.has("special_item_snapshot") or (job["special_item_snapshot"] is Dictionary and persisted_values_match(current,job["special_item_snapshot"]))

# Terminal handoffs must retain the same chain as their active job.
static func _terminal_handoff_matches(state: SimulationState, id: String, record: Dictionary) -> bool:
    if not record.has("handoffs"):
        return true
    var history = record["handoffs"]
    if not history is Array or history.is_empty():
        return false
    var final_cents := int(record.get("final_wage_cents",-1))
    if final_cents < 0:
        return false
    var job := {"job_id":id,"worker_id":record.get("worker_id",""),"handoff_count":history.size(),"handoffs":history,"original_wage_cents":record.get("original_wage_cents",-1),"r24_wage_cents":final_cents}
    if record.has("original_labor_seconds"):
        job["original_labor_seconds"] = record["original_labor_seconds"]
        job["labor_contract"] = record.get("labor_contract",{}).duplicate(true)
    if not _valid_handoff_history(state,job):
        return false
    var cancelled := str(record.get("status","")) == "cancelled"
    var due := int(record.get("wage_due_cents",-1)) if cancelled else final_cents
    if cancelled and (due < 0 or int(record.get("released_wage_cents",-1)) < 0 or due+int(record["released_wage_cents"]) != final_cents):
        return false
    var receipt_id := "wage:"+id
    if cancelled and due == 0:
        return not state.sect.economy_a_receipts.has(receipt_id)
    var receipt = state.sect.economy_a_receipts.get(receipt_id,{})
    if not receipt is Dictionary or str(receipt.get("kind","")) != "wage" or str(receipt.get("job_id","")) != id or str(receipt.get("worker_id","")) != str(record.get("worker_id","")):
        return false
    if int(receipt.get("frozen_wage_cents",-1)) != due:
        return false
    var delivery = receipt.get("delivery",{})
    return delivery is Dictionary and str(delivery.get("kind","")) == ("forge_cancelled" if cancelled else "forge_completed")

# EQ07 transaction boundary: validate persisted queues before offline replay.
static func validate_transaction_state(state: SimulationState) -> String:
    var jobs_seen: Dictionary = {}
    var workers_seen: Dictionary = {}
    var items_seen: Dictionary = {}
    var personal_service_items: Dictionary = {}
    for value in state.buildings.values():
        if not value is BuildingState or value.building_type != BuildingSystem.TYPE_R24_FORGE:
            continue
        var site: BuildingState = value
        var data: Dictionary = site.production_state
        var raw_jobs = data.get("jobs",[])
        var receipts = data.get("settled_jobs",{})
        if not raw_jobs is Array or not receipts is Dictionary or int(data.get("sequence",0)) < 0:
            return "forge_queue_shape"
        var prefix := "r24-forge:%s:"%str(site.id)
        var sequence := int(data.get("sequence",0))
        for receipt_id in receipts:
            var record = receipts[receipt_id]
            var key := str(receipt_id)
            if not record is Dictionary or str(record.get("status","")) not in ["completed","cancelled"] or str(record.get("worker_id","")).is_empty():
                return "forge_settlement_shape:"+key
            if key != "r24-forge-build:"+str(site.id) and (not key.begins_with(prefix) or not key.trim_prefix(prefix).is_valid_int() or int(key.trim_prefix(prefix)) <= 0 or int(key.trim_prefix(prefix)) > sequence):
                return "forge_settlement_sequence:"+key
            if not _terminal_handoff_matches(state,key,record):
                return "forge_terminal_handoff:"+key
        for raw in raw_jobs:
            if not raw is Dictionary:
                return "forge_job_shape"
            var job: Dictionary = raw
            var id := str(job.get("job_id",""))
            var kind := str(job.get("kind",""))
            var worker := str(job.get("worker_id",""))
            var mentor := str(job.get("mentor_id",""))
            if id.is_empty() or jobs_seen.has(id) or receipts.has(id) or worker.is_empty() or workers_seen.has(worker) or int(job.get("finish_tick",0)) <= int(job.get("started_tick",-1)):
                return "forge_job_identity_or_timer:"+id
            if id != "r24-forge-build:"+str(site.id) and (not id.begins_with(prefix) or not id.trim_prefix(prefix).is_valid_int() or int(id.trim_prefix(prefix)) <= 0 or int(id.trim_prefix(prefix)) > sequence):
                return "forge_job_sequence:"+id
            if kind not in ["build","upgrade","research","learn","rare_learn","craft","enhance","enhance_crystal","enhance_ward","promote","ascend","transfer","reroll","refine","inscribe","artifact_research","artifact_learn","artifact_craft","artifact_refine","artifact_attune","talisman_research","talisman_learn","talisman_craft","talisman_attune","formation_setup","v3_refine_material","v3_field_tool"]:
                return "forge_job_kind:"+id
            if not _v3_frozen_job_valid(job):
                return "forge_v3_exact_contract:"+id
            if int(job.get("r24_wage_cents",-1)) < -1 or int(job.get("fee",0)) < 0 or not job.get("inputs",{}) is Dictionary:
                return "forge_job_payment:"+id
            var registry := ResourceRegistry.new()
            for material in job.get("inputs",{}):
                var quantity = job["inputs"][material]
                if not registry.has(StringName(material)) or not (quantity is int or quantity is float) or not is_finite(float(quantity)) or float(quantity) <= 0.0 or float(quantity) > float(WarehouseSystem.MAX_SAFE_STACK) or float(quantity) != floor(float(quantity)):
                    return "forge_job_input:"+id
            if job.has("work_total_ticks"):
                var total := int(job.get("work_total_ticks",0))
                var done := int(job.get("work_done_ticks",-1))
                var last := int(job.get("work_last_tick",-1))
                if total <= 0 or done < 0 or done > total or last < int(job["started_tick"]) or last > state.tick:
                    return "forge_work_clock:"+id
            if kind == "formation_setup" and not _life_formation_job_valid(state,job):
                return "forge_life_formation_job:"+id
            if not _valid_handoff_history(state,job):
                return "forge_handoff_history:"+id
            if not _special_snapshot_matches(data,job):
                return "forge_special_snapshot:"+id
            if not _talisman_trade_in_matches(state,data,job,state.disciples.get(StringName(worker))):
                return "forge_talisman_trade_in:"+id
            if job.has("personal_enhancement_cost"):
                if not _personal_enhancement_paid(state,job):
                    return "forge_personal_enhancement_receipt:"+id
                personal_service_items[str(job.get("item_id",""))] = true
            if not job.get("item_snapshots",{}) is Dictionary:
                return "forge_item_snapshot_shape:"+id
            jobs_seen[id] = true
            workers_seen[worker] = true
            if not mentor.is_empty():
                if workers_seen.has(mentor):
                    return "forge_mentor_conflict:"+id
                workers_seen[mentor] = true
            var reserved: Array = []
            var item_id := str(job.get("item_id",""))
            if not item_id.is_empty():
                reserved.append(item_id)
            var trade_id := str(job.get("talisman_trade_in",{}).get("item_id",""))
            if not trade_id.is_empty():
                if reserved.has(trade_id):
                    return "forge_duplicate_trade_in:"+id
                reserved.append(trade_id)
            var growth = job.get("growth_plan",{})
            if not growth is Dictionary or not growth.get("reserved_ids",[]) is Array:
                return "forge_growth_shape:"+id
            var growth_seen: Dictionary = {}
            for raw_id in growth.get("reserved_ids",[]):
                var key := str(raw_id)
                if key.is_empty() or growth_seen.has(key):
                    return "forge_duplicate_reservation:"+id
                growth_seen[key] = true
                if not reserved.has(key):
                    reserved.append(key)
            for key in reserved:
                if items_seen.has(key):
                    return "forge_item_conflict:"+str(key)
                items_seen[key] = true
                var reserved_item: Dictionary = state.sect.equipment_items.get(key,{})
                if kind in ["enhance","promote","ascend","transfer","reroll","refine","inscribe"] and not (kind == "enhance" and job.has("personal_enhancement_cost") and str(key) == str(job.get("item_id",""))) and (reserved_item.is_empty() or str(reserved_item.get("location","")) != "storage" or not str(reserved_item.get("owner_id","")).is_empty()):
                    return "forge_reserved_item_missing_or_owned:"+key
            for key in job.get("item_snapshots",{}):
                if not reserved.has(str(key)) or not persisted_values_match(state.sect.equipment_items.get(str(key),{}),job["item_snapshots"][key]):
                    return "forge_item_snapshot_conflict:"+str(key)
    for key in state.sect.equipment_items:
        var item: Dictionary = state.sect.equipment_items[key]
        if not bool(item.get("r24_earned",false)):
            continue
        if str(item.get("id","")) != str(key) or not valid_item(item):
            return "invalid_r24_item:"+str(key)
        if not str(item.get("r24_service_receipt","")).is_empty() and not service_receipt_matches(state,item):
            return "invalid_r24_service_receipt:"+str(key)
        var source := str(item.get("r24_source_kind",""))
        var receipt := str(item.get("r24_source_receipt",""))
        if str(key).begins_with("r24_loot:") and (source != "loot" or str(key) != "r24_loot:"+receipt):
            return "invalid_loot_identity:"+str(key)
        if str(key).begins_with("r24_item:") and str(key) != "r24_item:"+str(item.get("r24_craft_job","")):
            return "invalid_craft_identity:"+str(key)
        var location := str(item.get("location",""))
        var owner := str(item.get("owner_id",""))
        if location == "equipped":
            var disciple: DiscipleState = state.disciples.get(StringName(owner))
            if disciple == null or str(disciple.equipped_items.get(str(item["slot"]),"")) != str(key) or (items_seen.has(key) and not personal_service_items.has(str(key))):
                return "invalid_r24_equipped_mapping:"+str(key)
        elif location not in ["storage","shop"] or not owner.is_empty():
            return "invalid_r24_storage_mapping:"+str(key)
    for disciple in state.disciples.values():
        for slot in disciple.equipped_items:
            var key := str(disciple.equipped_items[slot])
            var item: Dictionary = state.sect.equipment_items.get(key,{})
            if bool(item.get("r24_earned",false)) and (str(item.get("owner_id","")) != str(disciple.id) or str(item.get("slot","")) != str(slot) or str(item.get("location","")) != "equipped"):
                return "invalid_r24_reverse_mapping:"+key
    return ""

static func process_site(state: SimulationState, site: BuildingState) -> void:
    if site.production_state.get("jobs",[]).is_empty():
        return
    var data := site.production_state.duplicate(true)
    var jobs: Array = data.get("jobs",[])
    var remaining: Array = []
    var settled: Dictionary = data.get("settled_jobs",{})
    for job in jobs:
        var identity := str(job.get("job_id",""))
        if identity.is_empty():
            remaining.append(job)
            continue
        if settled.has(identity):
            continue
        if not _valid_handoff_history(state,job) or not _special_snapshot_matches(data,job) or not _v3_frozen_job_valid(job):
            job["blocked_reason"] = "transaction_snapshot_or_handoff_conflict"
            remaining.append(job)
            continue
        if state.sect.economy_a_receipts.has("wage:"+identity):
            # Legacy ambiguous settlement: quarantine rather than mint a
            # second product or XP using an already-paid wage identity.
            job["blocked_reason"] = "legacy_wage_receipt_conflict"
            remaining.append(job)
            continue
        if int(job.get("r24_wage_cents",-1)) >= 0 and not state.sect.economy_a_enabled:
            job["blocked_reason"] = "wage_authority_unavailable"
            remaining.append(job)
            continue
        var worker_id := StringName(job.get("worker_id",""))
        var worker: DiscipleState = state.disciples.get(worker_id)
        var mentor_id := StringName(job.get("mentor_id",""))
        var mentor: DiscipleState = state.disciples.get(mentor_id) if mentor_id != &"" else null
        if mentor_id != &"" and (mentor == null or mentor.hp <= 0.0 or mentor.injury_level != 0 or mentor.region_id != &"sect" or not mentor.active_pve_encounter_id.is_empty()):
            _pause_work_clock(job,state.tick)
            job["blocked_reason"] = "mentor_unavailable"
            remaining.append(job)
            continue
        if worker == null or worker.hp <= 0.0 or worker.injury_level != 0 or worker.region_id != &"sect" \
                or not worker.active_pve_encounter_id.is_empty():
            _pause_work_clock(job,state.tick)
            job["blocked_reason"] = "worker_unavailable"
            remaining.append(job)
            continue
        job.erase("blocked_reason")
        _advance_work_clock(job,state.tick,true)
        if state.tick < int(job["finish_tick"]):
            remaining.append(job)
            continue
        var kind := str(job["kind"])
        var template_id := str(job.get("template_id",""))
        var row := definition(template_id)
        var job_id := str(job["job_id"])
        var snapshot_conflict := false
        for reserved_id in job.get("item_snapshots",{}):
            if not persisted_values_match(state.sect.equipment_items.get(str(reserved_id),{}),job["item_snapshots"][reserved_id]):
                snapshot_conflict = true
                break
        if snapshot_conflict:
            job["blocked_reason"] = "reserved_item_snapshot_conflict"
            remaining.append(job)
            continue
        var income_contract: Dictionary = job.get("labor_contract",{})
        var income_quality := 1
        if not income_contract.is_empty() and kind == "craft":
            if int(job.get("unit_schema",0)) == 3:
                income_quality = int(job["v3_grade"])
            else:
                var quality_roll := craft_quality_roll(state.seed,job_id,float(job.get("craft_quality_factor",0.0)))
                income_quality = new_grade(quality_roll,str(job["distribution"]))
        if not bool(EconomySystem.new().labor_delivery_preview(state,worker,job_id,income_contract,income_quality).get("ok",false)):
            job["blocked_reason"] = "labor_income_delivery_blocked"
            remaining.append(job)
            continue
        var merchant_cost := int(job.get("merchant_price",0))
        var merchant_key := "merchant-special:"+job_id
        if merchant_cost > 0 and (kind not in ["artifact_attune","talisman_attune"] or str(job.get("merchant_buyer","")) != str(worker.id) or not EconomySystem.new().merchant_can_spend(state,worker,merchant_cost,merchant_key,false)):
            job["blocked_reason"] = "merchant_purchase_cash_shortage"
            remaining.append(job)
            continue
        if kind == "build":
            site.status = BuildingSystem.STATUS_ACTIVE
        elif kind == "upgrade":
            if int(job.get("target",0)) != site.level+1 or site.level >= 100:
                remaining.append(job)
                continue
            site.level += 1
            if BuildingSystem.MILESTONE_LEVELS.has(site.level) and not site.unlocked_milestones.has(site.level):
                site.unlocked_milestones.append(site.level)
            site.metrics["upgrade_completions"] = int(site.metrics.get("upgrade_completions",0))+1
        elif kind == "formation_setup":
            if not _complete_life_formation(state,data,job,worker):
                remaining.append(job)
                continue
        elif kind.begins_with("talisman_"):
            if not complete_talisman_order(state,data,job,worker,str(site.id)):
                remaining.append(job)
                continue
        elif kind.begins_with("artifact_"):
            if not complete_artifact_order(state,data,job,worker):
                remaining.append(job)
                continue
        elif kind in ["v3_refine_material","v3_field_tool"]:
            if not WarehouseSystem.new().add_v3_requirements(state,{template_id:int(job["v3_output_units"])}):
                remaining.append(job)
                continue
        elif row.is_empty():
            remaining.append(job)
            continue
        elif kind in ["enhance_crystal","enhance_ward"]:
            var production: Dictionary = job.get("enhancement_material_plan",{})
            var output_id := StringName(str(production.get("output_id","")))
            var count := int(production.get("output_count",0))
            if count <= 0 or not WarehouseSystem.new().add(state,output_id,count):
                job["blocked_reason"] = "output_invalid_or_warehouse_full"
                remaining.append(job)
                continue
        elif kind == "research":
            var books: Dictionary = data.get("blueprints",{})
            books[template_id] = job_id
            data["blueprints"] = books
        elif kind == "learn":
            var learned: Dictionary = data.get("learned",{})
            var personal: Dictionary = learned.get(str(worker_id),{})
            personal[template_id] = job_id
            learned[str(worker_id)] = personal
            data["learned"] = learned
        elif kind == "rare_learn":
            if not data.get("rare_blueprints",{}).has(template_id):
                remaining.append(job)
                continue
            var learned: Dictionary = data.get("rare_learned",{})
            var personal: Dictionary = learned.get(str(worker_id),{})
            personal[template_id] = job_id
            learned[str(worker_id)] = personal
            data["rare_learned"] = learned
        elif kind == "craft":
            # Same deterministic roll as the actual grade-based labor receipt.
            var roll := craft_quality_roll(state.seed,job_id,float(job.get("craft_quality_factor",0.0)))
            var grade := 1 if roll < 70.0 else (2 if roll < 95.0 else 3)
            if str(job["distribution"]) == "specialized":
                grade = 4 if roll < 55.0 else (5 if roll < 85.0 else (6 if roll < 97.0 else 7))
            elif str(job["distribution"]) == "chase":
                grade = chase_grade(roll)
            var id := "r24_item:"+job_id
            if data.get("consumed_items",{}).has(id) or state.sect.equipment_items.has(id):
                # Existing output without a terminal receipt is ambiguous,
                # not authorization for a second wage or profession XP.
                job["blocked_reason"] = "craft_output_without_terminal_receipt"
                remaining.append(job)
                continue
            if not state.sect.equipment_items.has(id):
                var six := int(job.get("quality_schema",0)) == QUALITY_SCHEMA
                if int(job.get("unit_schema",0)) == 3:
                    grade = int(job["v3_grade"])
                elif six:
                    grade = new_grade(roll,str(job["distribution"]))
                var delivered := make_earned_item(template_id,grade,id,"craft",job_id,str(state.seed)+":"+job_id,six)
                if delivered.is_empty() or (not six and not migrate_quality(delivered)):
                    remaining.append(job)
                    continue
                delivered["r24_paid_base_bom"] = job["paid_base_bom"].duplicate(true) if int(job.get("unit_schema",0)) == 3 else _admitted_base_bom(job.get("paid_base_bom",{}),job.get("inputs",{}))
                delivered["r24_paid_base_bom_receipt"] = job_id
                state.sect.equipment_items[id] = delivered
                state.sect.equipment_event_count += 1
        elif kind in ["reroll","refine"]:
            if not _complete_affix(state,job):
                remaining.append(job)
                continue
        elif kind in ["promote","ascend","transfer"]:
            if not _complete_growth(state,job):
                remaining.append(job)
                continue
        elif kind == "inscribe":
            var id := str(job["item_id"])
            var item: Dictionary = state.sect.equipment_items.get(id,{}).duplicate(true)
            var variant_id := str(job["distribution"])
            var variant: Dictionary = chanvan_catalogue().get(variant_id,{})
            if not valid_item(item) or str(item.get("location","")) != "storage" or not str(item.get("r24_chanvan","")).is_empty() or not data.get("rare_blueprints",{}).has(variant_id) or variant.is_empty():
                remaining.append(job)
                continue
            item["r24_chanvan"] = variant_id
            item["r24_chanvan_job"] = job_id
            if not valid_item(item):
                remaining.append(job)
                continue
            state.sect.equipment_items[id] = item
            state.sect.equipment_event_count += 1
        elif kind == "enhance":
            var id := str(job["item_id"])
            var item: Dictionary = state.sect.equipment_items.get(id,{}).duplicate(true)
            var target := int(job["target"])
            var personal: bool = job.has("personal_enhancement_cost")
            if personal:
                var customer := _personal_enhancement_owner(state,item,id)
                if not _personal_enhancement_paid(state,job) or customer == null or customer.hp <= 0.0 or customer.region_id != &"sect" or not customer.active_pve_encounter_id.is_empty():
                    job["blocked_reason"] = "personal_enhancement_owner_or_payment"
                    remaining.append(job)
                    continue
            if target < 1 or target > MAX_ENHANCEMENT or not valid_item(item) or (not personal and str(item.get("location","")) != "storage") or int(item["r24_enhancement"])+1 != target:
                remaining.append(job)
                continue
            var plan: Dictionary = catalogue().get("enhancements",{}).get(str(row["base_template"])+":"+str(target),{})
            if plan.is_empty():
                remaining.append(job)
                continue
            var roll := float(posmod((str(state.seed)+":"+job_id).hash(),1000000))/1000000.0
            var admitted: Dictionary = job.get("enhancement_plan",{})
            # Existing prepaid jobs retain their original probability and no downgrade.
            if admitted.is_empty():
                admitted = {"target":target,"probability":float(plan["probability"])}
            var outcome := EnhancementV2.settle_level(target-1,admitted,roll)
            if not bool(outcome.get("ok",false)):
                remaining.append(job)
                continue
            var next_level := int(outcome["level"])
            var progress := EnhancementV2.settle_progress(item,row,admitted,outcome)
            if progress.is_empty():
                remaining.append(job)
                continue
            item["r24_enhancement"] = next_level
            item["stats"] = flat_stats(row,int(item["r24_grade"]),next_level,current_quality(item))
            EnhancementV2.write_progress(item,int(progress["xp"]),int(progress["portable"]),progress["stock"])
            if current_quality(item):
                item["r24_service_credit"] = verified_service_credit(state,item)
            _record_enhancement_service(item,target-1,next_level,admitted)
            item["r24_last_enhancement"] = {"job_id":job_id,"before":target-1,"after":next_level,
                "outcome":outcome["outcome"],"protected":bool(admitted.get("protected",false)),
                "packs":int(admitted.get("packs",1)),"probability":float(admitted["probability"]),
                "fee_lt":int(job.get("fee",0)),"inputs":job.get("inputs",{}).duplicate(true)}
            if not valid_item(item):
                remaining.append(job)
                continue
            state.sect.equipment_items[id] = item
            state.sect.equipment_event_count += 1
        else:
            remaining.append(job)
            continue
        if merchant_cost > 0:
            EconomySystem.new().merchant_record_spend(state,worker,merchant_cost,merchant_key,str(job["item_id"]),kind)
            if kind == "talisman_attune":
                var paid_snapshot: Dictionary = job.get("special_item_snapshot",{})
                var purchase: Dictionary = state.sect.economy_a_receipts[merchant_key]
                purchase["charges_at_purchase"] = int(paid_snapshot.get("charges",0))
                purchase["variant"] = str(paid_snapshot.get("variant",""))
                if job.has("talisman_trade_in"):
                    var trade: Dictionary = job["talisman_trade_in"]
                    purchase["trade_in_item_id"] = str(trade["item_id"])
                    purchase["trade_in_receipt"] = str(trade["receipt"])
                    purchase["trade_in_credit"] = int(trade["credit"])
                    purchase["listed_price"] = int(trade["listed_price"])
        if mentor != null:
            var transmissions: Dictionary = data.get("mentor_transmissions",{})
            transmissions[job_id] = {"mentor_id":str(mentor_id),"learner_id":str(worker_id),"template_id":template_id,"kind":kind,"tick":state.tick}
            data["mentor_transmissions"] = transmissions
            mentor.current_action = &"EVALUATE"
        if int(job.get("r24_wage_cents",-1)) >= 0:
            var delivery := {"kind":"forge_completed","order_kind":kind,"template_id":template_id,"site_id":str(site.id),"elapsed_ticks":int(job.get("work_done_ticks",0)),"inputs":job.get("inputs",{}).duplicate(true)}
            if int(job.get("unit_schema",0)) == 3:
                delivery["inputs_v3"] = job["inputs_v3"].duplicate(true)
                delivery["unit_schema"] = 3
                if kind in ["v3_refine_material","v3_field_tool"]:
                    delivery["outputs_v3"] = {template_id:int(job["v3_output_units"])}
            if not income_contract.is_empty():
                delivery["profession"] = str(income_contract["profession"])
                if kind == "craft":
                    delivery["outputs"] = {"r24_item:"+job_id:1}
                elif kind == "talisman_craft":
                    delivery["outputs"] = {"r24_talisman:"+job_id:1}
                elif kind == "talisman_research":
                    delivery["blueprint_id"] = template_id
                elif kind == "formation_setup":
                    delivery["formation_track"] = str(job["formation_track"])
                    delivery["formation_target"] = str(job["formation_target"])
                    delivery["formation_beneficiaries"] = job["formation_beneficiaries"].duplicate(true)
                elif kind == "artifact_craft":
                    delivery["outputs"] = {"r24_artifact:"+job_id:1}
                elif kind in ["enhance_crystal","enhance_ward"]:
                    var output: Dictionary = job.get("enhancement_material_plan",{})
                    delivery["outputs"] = {str(output.get("output_id","")):int(output.get("output_count",0))}
            EconomySystem.new().settle_production_income(state,mentor if mentor != null else worker,job_id,int(job["r24_wage_cents"]),delivery,income_contract,income_quality)
        if kind == "formation_setup":
            var setup_xp := life_profession_xp(state,worker,"formation",float(job.get("formation_xp",0.0)),int(job.get("started_tick",-1)),data,str(site.id))
            worker.profession_xp["formation"] = WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_FORMATION)+setup_xp
        if kind in ["craft","enhance","promote","ascend","transfer","enhance_crystal","enhance_ward","reroll","refine","artifact_craft","artifact_refine","v3_refine_material","v3_field_tool"] and float(job.get("forge_xp",0.0)) > 0.0:
            var profession_key := str(WorkforceSystem.PROF_FORGING)
            var forge_xp := float(job["forge_xp"])
            if int(job.get("r24_wage_cents",-1)) >= 0:
                forge_xp = life_profession_xp(state,worker,"forging",forge_xp,int(job.get("started_tick",-1)),data,str(site.id))
            worker.profession_xp[profession_key] = WorkforceSystem.new().profession_xp(worker,WorkforceSystem.PROF_FORGING)+forge_xp
        var settlement := {"status":"completed","kind":kind,"worker_id":str(worker_id),"tick":state.tick}
        if kind == "talisman_craft":
            settlement["template_id"] = template_id
        if int(job.get("unit_schema",0)) == 3:
            settlement["unit_schema"] = 3
            settlement["inputs_v3"] = job["inputs_v3"].duplicate(true)
            settlement["template_id"] = template_id
            if kind in ["v3_refine_material","v3_field_tool"]:
                settlement["outputs_v3"] = {template_id:int(job["v3_output_units"])}
            else:
                settlement["v3_grade"] = int(job["v3_grade"])
        if job.has("handoffs"):
            settlement["handoffs"] = job["handoffs"].duplicate(true)
            settlement["original_wage_cents"] = int(job["original_wage_cents"])
            settlement["final_wage_cents"] = int(job["r24_wage_cents"])
            if job.has("original_labor_seconds"):
                settlement["original_labor_seconds"] = int(job["original_labor_seconds"])
                settlement["labor_contract"] = job["labor_contract"].duplicate(true)
        if kind in ["craft","ascend"]:
            var salvage_id := "r24_item:"+job_id if kind == "craft" else str(job.get("item_id",""))
            var delivered_item: Dictionary = state.sect.equipment_items.get(salvage_id,{})
            if str(delivered_item.get("r24_paid_base_bom_receipt","")) == job_id:
                settlement["salvage_item"] = salvage_id
                settlement["salvage_bom"] = delivered_item.get("r24_paid_base_bom",{}).duplicate(true)
        if kind in ["enhance","promote","ascend","transfer"]:
            var service_id := str(job.get("item_id",""))
            if kind == "transfer":
                service_id = str(job.get("growth_plan",{}).get("destination_id",""))
            var service_item: Dictionary = state.sect.equipment_items.get(service_id,{})
            var last_growth: Dictionary = service_item.get("r24_last_growth",{})
            var growth_succeeded := str(last_growth.get("job_id","")) == job_id and bool(last_growth.get("success",false))
            if not service_item.is_empty() and (kind == "enhance" or growth_succeeded) and service_item.has("r24_service_credit"):
                service_item["r24_service_receipt"] = job_id
                settlement["service_item"] = service_id
                settlement["service_credit"] = service_item["r24_service_credit"].duplicate(true)
        settled[job_id] = settlement
        worker.current_action = &"EVALUATE"
        state.building_event_count += 1
    data["settled_jobs"] = settled
    data["jobs"] = remaining
    site.production_state = data
    # A finished historical order releases its item for one-time migration.
    migrate_unreserved_items(state)


# R3.14 finite local leaders only. Existing battle owns damage and receipts.
static func leader_definition(actor: Dictionary) -> Dictionary:
    var id := str(actor.get("r24_local_leader_id",""))
    if id.is_empty() or str(actor.get("side","")) != "monster" or str(actor.get("tier","")) != "boss":
        return {}
    var row := HuntingMapV2.local_leader(id.get_slice("/",0))
    if str(row.get("id","")) != id or str(row.get("species_id","")) != str(actor.get("species_id","")):
        return {}
    return row

static func leader_phase_bonus(actor: Dictionary, channel: String, now: float) -> float:
    if now >= float(actor.get("r24_leader_phase_until",-1.0)):
        return 0.0
    var row := leader_definition(actor)
    var modifier: Dictionary = row.get("phase_modifier",{})
    return float(modifier.get("value",0.0)) if str(modifier.get("channel","")) == channel else 0.0

# Authored target policies are evaluated against real living targets in
# cast range. Stable IDs break ties; never redirect a pending cast on load.
static func leader_select_target(battle: MapBattleV2, actor: Dictionary, skill: Dictionary, fallback: Dictionary) -> Dictionary:
    var policy := str(skill.get("target_policy","nearest"))
    if policy in ["nearest","allies"]:
        return fallback
    if not policy in ["lowest_hp","highest_hp","highest_defense","cluster"]:
        return {}
    var origin: Vector2 = actor["position"]
    var reach := float(skill.get("range",0.0))
    var ids: Array = battle.actors.keys()
    ids.sort()
    var candidates: Array = []
    for id in ids:
        var candidate: Dictionary = battle.actors[id]
        if str(candidate.get("side","")) == "disciple" and float(candidate.get("hp",0.0)) > 0.0 and not bool(candidate.get("is_v63_summon",false)) and origin.distance_to(candidate["position"]) <= reach:
            candidates.append(candidate)
    var best: Dictionary = {}
    var best_score := -INF
    for candidate in candidates:
        var score := 0.0
        match policy:
            "lowest_hp": score = -float(candidate["hp"])
            "highest_hp": score = float(candidate["hp"])
            "highest_defense": score = float(candidate.get("stats",{}).get("defense",0.0))
            "cluster":
                for other in candidates:
                    if _leader_matches(other["position"],origin,candidate["position"],str(skill["shape"]),reach):
                        score += 1.0
        if is_finite(score) and (best.is_empty() or score > best_score):
            best = candidate
            best_score = score
    return best

static func leader_try_begin(battle: MapBattleV2, actor: Dictionary, target: Dictionary) -> bool:
    if battle.world_mode or target.is_empty() or float(actor.get("hp",0.0)) <= 0.0:
        return false
    var row := leader_definition(actor)
    if row.is_empty():
        return false
    var origin: Vector2 = actor["position"]
    var center: Vector2 = target["position"]
    var phase: Dictionary = row.get("phase_modifier",{})
    if not phase.is_empty() and not bool(actor.get("r24_leader_phase_spent",false)) and float(actor["hp"])/float(actor["max_hp"]) <= float(row["phase_threshold"]):
        actor["r24_leader_phase_spent"] = true
        var delay := float(phase["telegraph_seconds"])
        battle.pending_casts.append({"caster":str(actor["id"]),"center":origin,"ready":battle.now+delay,"radius":0.0,"ratio":0.0,"maximum":0,"r24_leader_action":"phase"})
        battle._event("telegraph",{"caster":str(actor["id"]),"center":origin,"radius":0.0,"release_at":battle.now+delay,"skill":"r24_local_leader_phase"})
        return true
    var skill: Dictionary = row.get("control_signature",row.get("signature",{}))
    if skill.is_empty() or battle.now < float(actor["next_skill"]):
        return false
    var shape := str(skill["shape"])
    var chosen := target
    if shape in ["self_guard","ally_buff"]:
        center = origin
    else:
        chosen = leader_select_target(battle,actor,skill,target)
        if chosen.is_empty():
            return false
        center = chosen["position"]
        if origin.distance_to(center) > float(skill["range"]):
            return false
    var delay := float(skill["cast_seconds"])
    # D16 lacks angle/width/radius: use 90-degree cone, 0.8-cell half-width
    # line, and existing boss circle radius 2.8. Save fixed origin/aim.
    var radius := 2.8 if shape == "circle" else float(skill["range"])
    battle.pending_casts.append({"caster":str(actor["id"]),"center":center,"ready":battle.now+delay,
        "radius":radius,"ratio":float(skill["damage_ratio"]),"maximum":int(skill["target_limit"]),
        "r24_leader_action":"control" if row.has("control_signature") else "signature","origin_x":origin.x,"origin_y":origin.y,"target_id":str(chosen["id"])})
    actor["next_skill"] = battle.now+float(skill["cooldown_seconds"])
    battle._event("telegraph",{"caster":str(actor["id"]),"center":center,"radius":radius,"release_at":battle.now+delay,"skill":str(skill["id"]),"shape":shape})
    return true

static func leader_control_chance(caster: Dictionary, target: Dictionary, tier: String, now: float, effect: String = "", base_probability: float = 1.0) -> Dictionary:
    var defense: Dictionary = target.get("stats",{}).duplicate(true)
    var attack: Dictionary = caster.get("stats",{})
    if bool(target.get("r24_earned_practice",false)):
        defense["effect_resistance"] = float(defense.get("effect_resistance",0.0))+status_context_bonus(target,caster,"effect_resistance",effect,"",true)
    var before := CombatStatsV2.ordinary_status_chance(base_probability,attack,defense)
    var phu: Dictionary = {}
    var imprint: Dictionary = {}
    if bool(target.get("r24_earned_practice",false)):
        imprint = ready_chanvan(target,"design.chanvan.05",now)
        if not imprint.is_empty() and str(imprint.get("effect_tier","")) == tier:
            defense["effect_resistance"] = float(defense.get("effect_resistance",0.0))+0.12
        else:
            imprint = {}
        phu = ready_talisman(target,"design.phu.05",now)
        if not phu.is_empty() and str(phu.get("effect_tier","")) == tier:
            var before_phu := CombatStatsV2.ordinary_status_chance(base_probability,attack,defense)
            defense["effect_resistance"] = float(defense.get("effect_resistance",0.0))+0.10
            if is_equal_approx(before_phu,CombatStatsV2.ordinary_status_chance(base_probability,attack,defense)):
                phu = {}
        else:
            phu = {}
    var chance := CombatStatsV2.ordinary_status_chance(base_probability,attack,defense)
    if is_equal_approx(before,chance):
        phu = {}
        imprint = {}
    return {"chance":chance,"base_chance":before,"phu":phu,"chanvan":imprint}

static func _leader_matches(point: Vector2, origin: Vector2, aim: Vector2, shape: String, reach: float) -> bool:
    var delta := point-origin
    var direction := (aim-origin).normalized()
    if shape == "circle":
        return delta.length() <= reach+2.8 and point.distance_to(aim) <= 2.8
    if direction.is_zero_approx() or delta.length() > reach:
        return false
    if shape == "cone":
        return delta.is_zero_approx() or delta.normalized().dot(direction) >= 0.70710678
    if shape == "charge_line":
        return delta.dot(direction) >= 0.0 and absf(delta.cross(direction)) <= 0.8
    return false

static func leader_release(battle: MapBattleV2, cast: Dictionary, caster: Dictionary) -> void:
    if battle.world_mode or float(caster.get("hp",0.0)) <= 0.0:
        return
    var row := leader_definition(caster)
    if row.is_empty():
        return
    if str(cast.get("r24_leader_action","")) == "phase":
        if not bool(caster.get("r24_leader_phase_spent",false)) or caster.has("r24_leader_phase_until"):
            return
        var phase: Dictionary = row.get("phase_modifier",{})
        caster["r24_leader_phase_until"] = battle.now+float(phase["duration_seconds"])
        battle._event("r24_leader_phase",{"actor_id":str(caster["id"]),"channel":str(phase["channel"]),"value":float(phase["value"]),"until":caster["r24_leader_phase_until"]})
        return
    if str(cast.get("r24_leader_action","")) == "signature":
        _leader_release_signature(battle,cast,caster,row)
        return
    if str(cast.get("r24_leader_action","")) != "control":
        return
    var skill: Dictionary = row.get("control_signature",{})
    if skill.is_empty():
        return
    var origin := Vector2(float(cast.get("origin_x",INF)),float(cast.get("origin_y",INF)))
    var aim: Vector2 = cast["center"]
    if not battle.is_world_position_allowed(origin) or origin.distance_to(aim) > float(skill["range"])+0.001:
        return
    var ids: Array = battle.actors.keys()
    ids.sort()
    var candidates: Array = []
    for raw_id in ids:
        var target: Dictionary = battle.actors[raw_id]
        if str(target.get("side","")) != "disciple" or float(target.get("hp",0.0)) <= 0.0 or bool(target.get("is_v63_summon",false)):
            continue
        if _leader_matches(target["position"],origin,aim,str(skill["shape"]),float(skill["range"])):
            candidates.append(target)
    candidates.sort_custom(func(a,b):
        var da: float = (a["position"] as Vector2).distance_squared_to(aim)
        var db: float = (b["position"] as Vector2).distance_squared_to(aim)
        return str(a["id"]) < str(b["id"]) if is_equal_approx(da,db) else da < db)
    var realm := int(row["realm"])
    var tier := "human" if realm <= 10 else ("immortal" if realm <= 20 else "divine")
    var effect: Dictionary = skill["effect"]
    for i in range(mini(candidates.size(),int(skill["target_limit"]))):
        var target: Dictionary = candidates[i]
        var damage := battle._deal_direct(caster,target,float(skill["damage_ratio"]),"area_slam",false,str(skill["element"]),false)
        if damage <= 0.0 or float(target["hp"]) <= 0.0:
            continue
        var status := str(effect["id"])
        var duration_factor := 1.0
        if bool(target.get("r24_earned_practice",false)):
            duration_factor = clampf(1.0+status_context_bonus(target,caster,"control_duration",status,"",true,tier),0.25,1.0)
        var until := battle.now+float(effect["duration_seconds"])*duration_factor
        var lock_key := "r24_leader_slow_until" if status == "slow" else "r24_leader_action_lock_until"
        var displacement := Vector2.ZERO
        if status == "knockback":
            var pos: Vector2 = target["position"]
            displacement = battle._keep_inside(pos+(pos-origin).normalized()*float(effect["magnitude"]))-pos
        if until <= float(target.get(lock_key,-1.0)) and displacement.is_zero_approx():
            continue
        var plan := leader_control_chance(caster,target,tier,battle.now,status)
        var phu: Dictionary = plan["phu"]
        if not phu.is_empty() and commit_talisman(target,phu,battle.now):
            battle._event("r24_talisman_used",{"actor_id":str(target["id"]),"item_id":str(phu["item_id"]),"variant":str(phu["variant"])})
        var imprint: Dictionary = plan["chanvan"]
        if not imprint.is_empty():
            commit_chanvan(target,imprint,battle.now)
        var chance := float(plan["chance"])
        var passed := chance >= 1.0 or (chance > 0.0 and battle.rng.chance(chance))
        battle._event("r24_status_check",{"caster":str(caster["id"]),"target":str(target["id"]),"skill_id":str(skill["id"]),"status":status,"chance":chance,"base_chance":float(plan["base_chance"]),"passed":passed})
        if not passed:
            continue
        target[lock_key] = maxf(float(target.get(lock_key,-1.0)),until)
        if status == "knockback" and not displacement.is_zero_approx():
            target["position"] = (target["position"] as Vector2)+displacement
            battle._event("move",{"actor_id":str(target["id"]),"position":target["position"]})
        battle._event("r24_leader_control",{"caster":str(caster["id"]),"target":str(target["id"]),"skill_id":str(skill["id"]),"status":status,"until":until})

# Authored non-control signatures. Effects are finite and use canonical HP
# settlement. A monster's defense-down cannot be re-labelled as a player skill.
static func _leader_release_signature(battle: MapBattleV2, cast: Dictionary, caster: Dictionary, row: Dictionary) -> void:
    var skill: Dictionary = row.get("signature",{})
    if skill.is_empty():
        return
    var effect: Dictionary = skill["effect"]
    var kind := str(effect["id"])
    var shape := str(skill["shape"])
    var value := float(effect["magnitude"])
    var duration := float(effect["duration_seconds"])
    var origin := Vector2(float(cast.get("origin_x",INF)),float(cast.get("origin_y",INF)))
    var aim: Vector2 = cast["center"]
    if not battle.is_world_position_allowed(origin) or origin.distance_to(aim) > float(skill["range"])+0.001:
        return
    var ids: Array = battle.actors.keys()
    ids.sort()
    if kind == "shield":
        caster["r24_leader_shield_hp"] = float(caster["max_hp"])*value
        caster["r24_leader_shield_until"] = battle.now+duration
        battle._event("r24_leader_shield",{"actor_id":str(caster["id"]),"skill_id":str(skill["id"]),"capacity":caster["r24_leader_shield_hp"],"until":caster["r24_leader_shield_until"]})
        return
    if kind == "attack_buff":
        var allies: Array = []
        for id in ids:
            var ally: Dictionary = battle.actors[id]
            if str(ally.get("side","")) == "monster" and float(ally.get("hp",0.0)) > 0.0 and origin.distance_to(ally["position"]) <= float(skill["range"]):
                allies.append(ally)
        allies.sort_custom(func(a,b):
            var da: float = (a["position"] as Vector2).distance_squared_to(origin)
            var db: float = (b["position"] as Vector2).distance_squared_to(origin)
            return str(a["id"]) < str(b["id"]) if is_equal_approx(da,db) else da < db)
        for i in range(mini(allies.size(),int(skill["target_limit"]))):
            var ally: Dictionary = allies[i]
            ally["r24_leader_attack_buff"] = {"value":value,"until":battle.now+duration}
            battle._event("r24_leader_attack_buff",{"caster":str(caster["id"]),"target":str(ally["id"]),"skill_id":str(skill["id"]),"value":value,"until":battle.now+duration})
        return
    var targets: Array = []
    if shape == "cone":
        for id in ids:
            var candidate: Dictionary = battle.actors[id]
            if str(candidate.get("side","")) == "disciple" and float(candidate.get("hp",0.0)) > 0.0 and not bool(candidate.get("is_v63_summon",false)) and _leader_matches(candidate["position"],origin,aim,shape,float(skill["range"])):
                targets.append(candidate)
        targets.sort_custom(func(a,b):
            var da: float = (a["position"] as Vector2).distance_squared_to(aim)
            var db: float = (b["position"] as Vector2).distance_squared_to(aim)
            return str(a["id"]) < str(b["id"]) if is_equal_approx(da,db) else da < db)
    else:
        var target: Dictionary = battle.actors.get(str(cast.get("target_id","")),{})
        if not target.is_empty() and str(target.get("side","")) == "disciple" and float(target.get("hp",0.0)) > 0.0 and not bool(target.get("is_v63_summon",false)) and origin.distance_to(target["position"]) <= float(skill["range"]):
            targets.append(target)
            if shape == "dash_single":
                var destination: Vector2 = target["position"]
                var direction := (destination-origin).normalized()
                caster["position"] = battle._keep_inside(destination-direction*1.0)
                battle._event("move",{"actor_id":str(caster["id"]),"position":caster["position"]})
    for i in range(mini(targets.size(),int(skill["target_limit"]))):
        var target: Dictionary = targets[i]
        var damage := battle._deal_direct(caster,target,float(skill["damage_ratio"]),"area_slam",false,str(skill["element"]),false)
        if damage <= 0.0:
            continue
        if kind == "lifesteal":
            var restore := minf(float(caster["max_hp"])-float(caster["hp"]),damage*value)
            if restore > 0.0:
                caster["hp"] = float(caster["hp"])+restore
                battle._event("r24_leader_lifesteal",{"actor_id":str(caster["id"]),"amount":restore,"skill_id":str(skill["id"])})
            continue
        if float(target["hp"]) <= 0.0:
            continue
        var chance := CombatStatsV2.ordinary_status_chance(1.0,caster["stats"],target["stats"])
        if chance <= 0.0 or (chance < 1.0 and not battle.rng.chance(chance)):
            continue
        var status := {"caster":str(caster["id"]),"skill_id":str(skill["id"]),"value":value,"until":battle.now+duration}
        if kind == "poison":
            status["next_tick"] = battle.now+1.0
            status["element"] = str(skill["element"])
        target["r24_leader_"+kind] = status
        battle._event("r24_leader_status",{"caster":str(caster["id"]),"target":str(target["id"]),"skill_id":str(skill["id"]),"status":kind,"until":battle.now+duration})

static func leader_status_value(actor: Dictionary, kind: String, now: float, caster_id: String = "") -> float:
    var status: Dictionary = actor.get("r24_leader_"+kind,{})
    if now >= float(status.get("until",-1.0)) or (not caster_id.is_empty() and str(status.get("caster","")) != caster_id):
        return 0.0
    return clampf(float(status.get("value",0.0)),0.0,0.5)

static func leader_tick_poison(battle: MapBattleV2) -> void:
    if battle.world_mode:
        return
    var ids: Array = battle.actors.keys()
    ids.sort()
    for id in ids:
        var target: Dictionary = battle.actors[id]
        var status: Dictionary = target.get("r24_leader_poison",{})
        if status.is_empty():
            continue
        var caster: Dictionary = battle.actors.get(str(status.get("caster","")),{})
        var row := leader_definition(caster)
        var skill: Dictionary = row.get("signature",{})
        if float(target.get("hp",0.0)) <= 0.0 or float(caster.get("hp",0.0)) <= 0.0 or str(skill.get("id","")) != str(status.get("skill_id","")) or str(skill.get("effect",{}).get("id","")) != "poison":
            target.erase("r24_leader_poison")
            continue
        var due := float(status.get("next_tick",INF))
        if due <= battle.now+0.000001 and due <= float(status.get("until",-1.0)):
            status["next_tick"] = due+1.0
            battle._deal_direct(caster,target,float(skill["effect"]["magnitude"]),"dot",false,str(skill["element"]),false)
        if battle.now >= float(status.get("until",-1.0)):
            target.erase("r24_leader_poison")

# R3.15B: source-limited armor break. The authored spear family is the only
# player source. Finite 16% / 3s uses the existing local-leader armor-down
# magnitude as an implementation choice, not a Core stat or passive grant.
const R24_ARMOR_BREAK_FAMILY := "tmb.skill.spear.pha_tran_thuong.active_02"

static func armor_down_value(target: Dictionary, now: float) -> float:
    var player: Dictionary = target.get("r24_player_defense_down",{})
    var value := 0.0
    if now < float(player.get("until",-1.0)) and str(player.get("skill_id","")) in [R24_ARMOR_BREAK_FAMILY+".human",R24_ARMOR_BREAK_FAMILY+".immortal.a",R24_ARMOR_BREAK_FAMILY+".immortal.b",R24_ARMOR_BREAK_FAMILY+".divine.a",R24_ARMOR_BREAK_FAMILY+".divine.b"]:
        value = 0.16
    return maxf(value,leader_status_value(target,"defense_down",now))

static func armor_break_source(battle: MapBattleV2, caster: Dictionary, target: Dictionary, skill: Dictionary, cast_id: String, damage: float) -> bool:
    var id := str(skill.get("id",""))
    if damage <= 0.0 or cast_id.is_empty() or str(skill.get("family_id","")) != R24_ARMOR_BREAK_FAMILY or str(caster.get("side","")) != "disciple" or str(target.get("side","")) != "monster" or float(target.get("hp",0.0)) <= 0.0 or bool(caster.get("is_v63_summon",false)) or not bool(caster.get("r24_earned_practice",false)) or not caster.get("v63_skill_loadout",[]).has(id):
        return false
    var chance := CombatStatsV2.ordinary_status_chance(1.0,caster["stats"],target["stats"])
    if chance <= 0.0 or (chance < 1.0 and not battle.rng.chance(chance)):
        return false
    target["r24_player_defense_down"] = {"caster":str(caster["id"]),"skill_id":id,"until":battle.now+3.0}
    battle._event("r24_defense_down",{"caster":str(caster["id"]),"target":str(target["id"]),"skill_id":id,"cast_id":cast_id,"value":0.16,"until":battle.now+3.0})
    return true

static func ready_armor_talisman(actor: Dictionary, target: Dictionary, skill: Dictionary, now: float) -> Dictionary:
    var id := str(skill.get("id",""))
    if not bool(actor.get("r24_earned_practice",false)) or str(target.get("side","")) != "monster" or float(target.get("hp",0.0)) <= 0.0 or not actor.get("v63_skill_loadout",[]).has(id) or str(skill.get("slot","")) not in ["active","ultimate"] or str(skill.get("effect","")) not in ["damage","consume_poison","mark","slow","poison"] or float(skill.get("damage_ratio",0.0)) <= 0.0 or armor_down_value(target,now) <= 0.0:
        return {}
    return ready_talisman(actor,"design.phu.10",now)

# Transfer is a paid, atomic exchange, never a copy. Only unowned storage
# items are eligible and no active forge reservation is bypassed.
static func enhancement_transfer_quote(state: SimulationState, source_id: String, destination_id: String) -> Dictionary:
    if not enabled(state) or source_id == destination_id:
        return {"ok":false,"reason":"invalid_enhancement_transfer"}
    var a: Dictionary = state.sect.equipment_items.get(source_id,{})
    var b: Dictionary = state.sect.equipment_items.get(destination_id,{})
    if not _enhancement_storage_eligible(state,a,source_id) or not _enhancement_storage_eligible(state,b,destination_id):
        return {"ok":false,"reason":"transfer_requires_unreserved_storage_items"}
    var a_row := definition(str(a["recipe_id"]))
    var b_row := definition(str(b["recipe_id"]))
    var level := int(a["r24_enhancement"])
    var delta := int(b_row["realm"])-int(a_row["realm"])
    var source := enhancement_progress(a)
    var destination := enhancement_progress(b)
    if int(source["portable"]) <= 0 or int(destination["xp"]) != 0 or int(b["r24_enhancement"]) != 0 or str(a_row["slot"]) != str(b_row["slot"]) or str(a_row["weapon_family"]) != str(b_row["weapon_family"]) or current_quality(a) != current_quality(b) or xp_grade(b) < xp_grade(a) or delta < 0 or delta > 1:
        return {"ok":false,"reason":"transfer_requires_portable_xp_empty_destination_same_slot_family_equal_or_higher_grade_adjacent_realm"}
    return EnhancementV2.transfer_terms(int(a_row["realm"]),int(b_row["realm"]),xp_grade(a),xp_grade(b),level,int(b_row["value"]),int(source["portable"]),int(a["r24_grade"]) if current_quality(a) else -1,int(b["r24_grade"]) if current_quality(b) else -1)

static func _enhancement_storage_eligible(state: SimulationState, item: Dictionary, id: String) -> bool:
    return not id.is_empty() and str(item.get("id","")) == id and bool(item.get("r24_earned",false)) and str(item.get("location","")) == "storage" and str(item.get("owner_id","")).is_empty() and not item_reserved(state,id) and valid_item(item)

static func transfer_enhancement(state: SimulationState, source_id: String, destination_id: String) -> Dictionary:
    var quote := enhancement_transfer_quote(state,source_id,destination_id)
    if not bool(quote.get("ok",false)):
        return quote
    if current_quality(state.sect.equipment_items[source_id]):
        return {"ok":false,"reason":"transfer_requires_paid_forge_order"}
    var fee := int(quote["fee_lt"])
    if EconomySystem.new().r24_available_cash(state) < fee or not WarehouseSystem.new().consume_requirements(state,quote["bom"]):
        return {"ok":false,"reason":"transfer_unfunded_or_materials_missing"}
    var a: Dictionary = state.sect.equipment_items[source_id].duplicate(true)
    var b: Dictionary = state.sect.equipment_items[destination_id].duplicate(true)
    var target := int(quote["target"])
    var source := enhancement_progress(a)
    var xp := int(quote["xp"])
    EnhancementV2.write_progress(b,xp,xp,source["stock"])
    EnhancementV2.write_progress(a,0,0,{})
    a["r24_enhancement"] = 0
    b["r24_enhancement"] = target
    a["stats"] = flat_stats(definition(str(a["recipe_id"])),int(a["r24_grade"]),0,current_quality(a))
    b["stats"] = flat_stats(definition(str(b["recipe_id"])),int(b["r24_grade"]),target,current_quality(b))
    a.erase("r24_last_enhancement")
    b.erase("r24_last_enhancement")
    state.sect.spirit_stones -= fee
    state.sect.equipment_items[source_id] = a
    state.sect.equipment_items[destination_id] = b
    state.sect.equipment_event_count += 2
    return quote

# EQ05: refundable base material is the frozen, actually debited base BOM,
# not the present recipe, quality premium, alignment materials or a guessed legacy receipt.
static func _salvage_basis(template_id: String) -> Dictionary:
    var row := definition(template_id)
    if row.is_empty():
        return {}
    var ordinary := template_id
    if template_id.begins_with("design.set."):
        var piece: Array = set_catalogue().get("pieces",{}).get(template_id,[])
        if piece.is_empty():
            return {}
        ordinary = str(piece[0])
    var basis: Dictionary = definition(ordinary).get("bom",{}).duplicate(true)
    basis.erase(str(rare_routes().get(str(int(row["realm"])),{}).get("material","")))
    return basis

static func _admitted_base_bom(base: Dictionary, debited: Dictionary) -> Dictionary:
    var result: Dictionary = {}
    var registry := ResourceRegistry.new()
    for id in base:
        var amount := int(base[id])
        if amount > 0 and amount <= int(debited.get(id,0)) and registry.has(StringName(id)):
            result[str(id)] = amount
    return result

# Quote only. The confirmed command must supply the same quote, including the
# instance revision, and recheck warehouse capacity and ownership before mutation.
static func dismantle_quote(state: SimulationState, item_id: String) -> Dictionary:
    if not enabled(state):
        return {"ok":false,"reason":"forge_not_enabled"}
    var item: Dictionary = state.sect.equipment_items.get(item_id,{})
    if not _enhancement_storage_eligible(state,item,item_id):
        return {"ok":false,"reason":"dismantle_requires_unreserved_storage_item"}
    for disciple in state.disciples.values():
        if disciple.equipped_items.values().has(item_id):
            return {"ok":false,"reason":"dismantle_item_still_referenced"}
    var row := definition(str(item["recipe_id"]))
    var base: Dictionary = {}
    var rate := 0.0
    var source := str(item.get("r24_source_kind",""))
    var receipt := str(item.get("r24_source_receipt",""))
    var base_receipt := str(item.get("r24_paid_base_bom_receipt",""))
    var paid = item.get("r24_paid_base_bom",{})
    # Existing earned craft items have a canonical instance ID and craft job.
    # New ascensions retain their own independent paid basis receipt.
    var known_craft := source == "craft" and not receipt.is_empty() and item_id == "r24_item:"+receipt and str(item.get("r24_craft_job","")) == receipt
    var paid_basis := false
    var capital: Dictionary = state.sect.economy_a_receipts.get("capital:"+base_receipt,{})
    # A legacy positive-fee job can prove actual debited materials through the
    # existing economy receipt; a constructor field or prefix alone cannot.
    if not base_receipt.is_empty() and (known_craft and base_receipt == receipt or str(item.get("r24_last_growth",{}).get("job_id","")) == base_receipt) and str(capital.get("kind","")) == "production_fee" and paid is Dictionary:
        paid = _admitted_base_bom(paid,capital.get("materials",{}))
        paid_basis = true
    # New paid receipts survive later growth; the immutable settlement record
    # links the original debit to this item even after another operation.
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var settlement: Dictionary = site.production_state.get("settled_jobs",{}).get(base_receipt,{}) if site != null else {}
    var settled_basis := str(settlement.get("status","")) == "completed" and str(settlement.get("kind","")) in ["craft","ascend"] and str(settlement.get("salvage_item","")) == item_id
    if settled_basis:
        paid_basis = true
        paid = settlement.get("salvage_bom",{})
    if paid_basis and paid is Dictionary:
        base = paid.duplicate(true)
        if not settled_basis:
            var allowed := _salvage_basis(str(item["recipe_id"]))
            for id in base.keys():
                if not allowed.has(id):
                    base.erase(id)
        rate = 0.30
    elif source == "loot" and not receipt.is_empty() and item_id == "r24_loot:"+receipt:
        # Only ordinary base materials, never premium set or rare-source inputs.
        var ordinary := str(item["recipe_id"])
        if ordinary.begins_with("design.set."):
            var piece: Array = set_catalogue().get("pieces",{}).get(ordinary,[])
            if piece.is_empty():
                return {"ok":false,"reason":"dismantle_unknown_set_base"}
            ordinary = str(piece[0])
        base = definition(ordinary).get("bom",{}).duplicate(true)
        var rare := str(rare_routes().get(str(int(row["realm"])),{}).get("material",""))
        if not rare.is_empty():
            base.erase(rare)
        rate = 0.15
    var recovered := EnhancementV2.recovered_materials(item)
    var registry := ResourceRegistry.new()
    for id in base:
        if not registry.has(StringName(id)) or int(base[id]) <= 0:
            return {"ok":false,"reason":"dismantle_invalid_base_material"}
        var amount := floori(float(base[id])*rate)
        if amount > 0:
            recovered[str(id)] = int(recovered.get(str(id),0))+amount
    var warehouse := WarehouseSystem.new()
    for id in recovered:
        if not registry.has(StringName(id)) or int(recovered[id]) <= 0 or int(recovered[id]) > WarehouseSystem.MAX_SAFE_STACK-warehouse.quantity(state,StringName(id)):
            return {"ok":false,"reason":"warehouse_overflow"}
    return {"ok":true,"item_id":item_id,"revision":hash(JSON.stringify(item)),
        "items":recovered,"receipt":"r24-dismantle:"+item_id}

static func dismantle_equipment(state: SimulationState, item_id: String, confirmed: Dictionary) -> Dictionary:
    var quote := dismantle_quote(state,item_id)
    if not bool(quote.get("ok",false)):
        return quote
    if confirmed != quote:
        return {"ok":false,"reason":"dismantle_confirmation_required_or_stale"}
    var warehouse := WarehouseSystem.new()
    var before := state.sect.warehouse_resources.duplicate(true)
    var events := state.sect.warehouse_event_count
    for id in quote["items"]:
        if not warehouse.add(state,StringName(id),int(quote["items"][id])):
            state.sect.warehouse_resources = before
            state.sect.warehouse_event_count = events
            return {"ok":false,"reason":"dismantle_warehouse_commit_failed"}
    # Durable consumption evidence is retained in the existing forge authority.
    var site := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    if site != null:
        var consumed: Dictionary = site.production_state.get("consumed_items",{})
        consumed[item_id] = {"kind":"dismantle","tick":state.tick,"source_receipt":str(state.sect.equipment_items[item_id].get("r24_source_receipt",""))}
        site.production_state["consumed_items"] = consumed
    state.sect.equipment_items.erase(item_id)
    state.sect.equipment_event_count += 1
    return quote

static func recovery_quote(state: SimulationState, item_id: String) -> Dictionary:
    if not enabled(state):
        return {"ok":false,"reason":"forge_not_enabled"}
    var item: Dictionary = state.sect.equipment_items.get(item_id,{})
    if not _enhancement_storage_eligible(state,item,item_id) or int(enhancement_progress(item)["xp"]) <= 0:
        return {"ok":false,"reason":"recover_requires_enhanced_unreserved_storage_item"}
    return {"ok":true,"item_id":item_id,"revision":hash(JSON.stringify(item)),"items":EnhancementV2.recovered_materials(item),"level":0}

static func recover_enhancement(state: SimulationState, item_id: String, confirmed: Dictionary = {}) -> Dictionary:
    if not enabled(state):
        return {"ok":false,"reason":"forge_not_enabled"}
    var item: Dictionary = state.sect.equipment_items.get(item_id,{})
    if not _enhancement_storage_eligible(state,item,item_id) or int(enhancement_progress(item)["xp"]) <= 0:
        return {"ok":false,"reason":"recover_requires_enhanced_unreserved_storage_item"}
    var recovered := EnhancementV2.recovered_materials(item)
    if not confirmed.is_empty() and confirmed != recovery_quote(state,item_id):
        return {"ok":false,"reason":"recovery_confirmation_stale"}
    if recovered.is_empty() and confirmed.is_empty():
        return {"ok":false,"reason":"zero_recovery_requires_confirmation"}
    var warehouse := WarehouseSystem.new()
    for id in recovered:
        if int(recovered[id]) > warehouse.MAX_SAFE_STACK-warehouse.quantity(state,StringName(id)):
            return {"ok":false,"reason":"warehouse_overflow"}
    var before := state.sect.warehouse_resources.duplicate(true)
    var events := state.sect.warehouse_event_count
    for id in recovered:
        if not warehouse.add(state,StringName(id),int(recovered[id])):
            state.sect.warehouse_resources = before
            state.sect.warehouse_event_count = events
            return {"ok":false,"reason":"recover_warehouse_commit_failed"}
    item["r24_enhancement"] = 0
    EnhancementV2.write_progress(item,0,0,{})
    item["stats"] = flat_stats(definition(str(item["recipe_id"])),int(item["r24_grade"]),0,current_quality(item))
    item.erase("r24_last_enhancement")
    item.erase("r24_service_credit")
    item.erase("r24_service_receipt")
    state.sect.equipment_items[item_id] = item
    state.sect.equipment_event_count += 1
    return {"ok":true,"items":recovered,"level":0}
