extends SceneTree

# Truthful earned-only ONE-SAVE longitudinal probe. Not a grant-based 30-realm
# fixture: every elapsed minute is consumed by the canonical LiveGameRuntime.
# Deliberately capped by wall-time and simulation-ticks; an unearned milestone
# MUST remain unaccepted, not be fabricated to make CI green.
const SAVE_PATH := "user://qa_r24_earned_late_game_one_save.json"
const CHECKPOINT_PATH := "user://qa_r24_earned_late_game_checkpoint.json"
# The first successful earned-only Save predated the QA sidecar. Only this
# exact, independently checked CI #209 checkpoint may bootstrap the lineage.
const ROOT_RUN := "47481991283"
const ROOT_ARTIFACT := "earned-late-game-one-save-7b26f23382e279b95b49bc38cc7c63eb9b7b486c"
const ROOT_ACTOR := &"lam_thanh_vu"
# CI235 consumed 156 wall seconds for one real 120-second battle and
# advanced only 37 sect ticks within the former five-minute probe. Use
# twelve minutes inside the existing 25-minute job; no game-time multiplier.
const RESUME_WALL_BUDGET_MS := 720000
const FIRST_TRIP_WALL_RESERVE_MS := 180000
const START_WALL := 1814000000
const SEED := 20261205
const CHUNK_MINUTES := 60
const MAX_SIM_MINUTES := 28800
const WALL_BUDGET_MS := 150000
const GATE_RETRY_WINDOW_MINUTES := 720
const HUNT_SECONDS := 120
const HUNT_FRAME_SECONDS := 5

var runtime: LiveGameRuntimeV2
var state: SimulationState
var selected: StringName = &""
var gate_attempt := 0
var gates_passed := 0
var gates_failed := 0
var gate_block_reason := ""
var gate_block_started_tick := -1
var error_seen := false
var cold_reloads := 0
var milestones: Array = [1]
var samples: Array = []
var hunt_evidence: Dictionary = {}
var pill_policy_evidence: Dictionary = {}
var lineage_root := ""
var recovery_status := ""
var recovery_actions := 0
var resumed := false
var next_workshop_tick := -1
var formation_review_tick := -1

func _init() -> void:
    call_deferred("_run")

func _abort(reason: String, detail: Variant = "") -> void:
    error_seen = true
    printerr("R24_EARNED_LATE_GAME_FAIL " + JSON.stringify({
        "reason":reason,"detail":str(detail),"tick":state.tick if state != null else -1
    }))
    quit(1)

func _clean() -> void:
    for suffix in ["",".bak",".tmp"]:
        var path: String = SAVE_PATH + str(suffix)
        if FileAccess.file_exists(path):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _cumulative_xp(actor: DiscipleState, track: String) -> float:
    var p: Dictionary = actor.v2_realm_progress[track]
    var realm := int(p["realm"])
    var floor_index := int(p["floor"])
    var result := float(p["xp"])
    for old_realm in range(1,realm):
        result += float(DiscipleProgressionBalanceV2.realm_total_xp(old_realm))
    for old_floor in range(1,floor_index):
        result += float(DiscipleProgressionBalanceV2.floor_cost(realm,old_floor))
    return result

func _snapshot() -> Dictionary:
    var actor: DiscipleState = state.disciples[selected]
    var p: Dictionary = actor.v2_realm_progress["cultivation"]
    var body: Dictionary = actor.v2_realm_progress["body"]
    var batches := 0
    for raw_building in state.buildings.values():
        if raw_building is BuildingState:
            batches += int(raw_building.metrics.get("production_batches",0))
    var warehouse := WarehouseSystem.new()
    var origin_gross := 0
    var origin_receipts := 0
    var labor_gross := 0
    var labor_tax := 0
    var labor_bonus := 0
    var labor_seconds := 0
    var service_by_disciple: Dictionary = {}
    var service_by_kind: Dictionary = {}
    var priority_bounty := 0
    var labor_jobs_by_profession: Dictionary = {}
    var labor_gross_by_profession: Dictionary = {}
    var business_gross := 0
    var business_distributed := 0
    var hunt_gross := 0
    var hunt_tax := 0
    var hunt_personal := 0
    var merchant_buyback := 0
    var earned_material_contribution := 0
    var contribution_by_disciple: Dictionary = {}
    var merchant_export := 0
    var merchant_export_tax := 0
    var npc_purchases := 0
    var invested := 0
    var trade_by_disciple: Dictionary = {}
    for receipt in state.sect.economy_a_receipts.values():
        if receipt is Dictionary:
            var kind := str(receipt.get("kind",""))
            match kind:
                "r24_hunt_day":
                    hunt_gross += int(receipt.get("gross",0))
                    hunt_tax += int(receipt.get("tax",0))
                    hunt_personal += int(receipt.get("personal",0))
                    priority_bounty += int(receipt.get("priority_gross",0))
                "merchant_pill","merchant_equipment","personal_hp_service":
                    var buyer_id := str(receipt.get("disciple_id",""))
                    var product := str(receipt.get("product_kind",kind))
                    var paid := maxi(0,int(receipt.get("cost",0))-int(receipt.get("refund",0)))
                    service_by_disciple[buyer_id] = int(service_by_disciple.get(buyer_id,0))+paid
                    service_by_kind[product] = int(service_by_kind.get(product,0))+paid
                "merchant_buyback","merchant_personal_export":
                    var id := str(receipt.get("disciple_id",""))
                    var row: Dictionary = trade_by_disciple.get(id,{"buyback":0,"export_gross":0,"export_tax":0,"units":0})
                    row["units"] = int(row["units"])+int(receipt.get("quantity",0))
                    if kind == "merchant_buyback":
                        merchant_buyback += int(receipt.get("cost",0))
                        var points := int(receipt.get("contribution",0))
                        earned_material_contribution += points
                        if points > 0:
                            contribution_by_disciple[id] = int(contribution_by_disciple.get(id,0))+points
                        row["buyback"] = int(row["buyback"])+int(receipt.get("cost",0))
                    else:
                        merchant_export += int(receipt.get("gross",0))
                        merchant_export_tax += int(receipt.get("tax",0))
                        row["export_gross"] = int(row["export_gross"])+int(receipt.get("gross",0))
                        row["export_tax"] = int(row["export_tax"])+int(receipt.get("tax",0))
                    trade_by_disciple[id] = row
                "market_buy":
                    npc_purchases += int(receipt.get("cost",0))
                "building_upgrade","forge_upgrade","forge_construction","production_annex":
                    invested += int(receipt.get("cost",0))
        if receipt is Dictionary and str(receipt.get("kind","")) == "market":
            business_gross += maxi(0,int(receipt.get("earned",0)))
            business_distributed += maxi(0,int(receipt.get("business_distributed",0)))
        if receipt is Dictionary and str(receipt.get("kind","")) == "eco01_origin_vein":
            origin_gross += int(receipt.get("gross",0))
            origin_receipts += 1
        if receipt is Dictionary and int(receipt.get("labor_gross",0)) > 0:
            labor_gross += int(receipt["labor_gross"])
            labor_tax += int(receipt.get("labor_tax",0))
            labor_bonus += int(receipt.get("labor_bonus",0))
            labor_seconds += int(receipt.get("labor_contract",{}).get("seconds",0))
            var prof := str(receipt.get("labor_contract",{}).get("profession",""))
            labor_jobs_by_profession[prof] = int(labor_jobs_by_profession.get(prof,0))+1
            labor_gross_by_profession[prof] = int(labor_gross_by_profession.get(prof,0))+int(receipt["labor_gross"])
    var auto_settlements := 0
    var auto_kills := 0
    var auto_hunter_visits := 0
    var auto_largest_batch := 0
    var auto_region_claims := 0
    for raw_id in state.sect.v2_pve_settlement_receipts:
        if PveP0CommandsV1.is_autonomous_encounter(str(raw_id)):
            var receipt: Dictionary = state.sect.v2_pve_settlement_receipts[raw_id]
            auto_settlements += 1
            auto_kills += int(receipt.get("kills",0))
            var roster_count: int = receipt.get("members",{}).size()
            auto_hunter_visits += roster_count
            auto_largest_batch = maxi(auto_largest_batch,roster_count)
            if bool(receipt.get("reward_claimed",false)):
                auto_region_claims += 1
    var assigned: Dictionary = {}
    var roster_details: Dictionary = {}
    for value in state.disciples.values():
        var member: DiscipleState = value
        var group := str(member.work_group_id)
        assigned[group] = int(assigned.get(group,0))+1
        roster_details[str(member.id)] = {"group":group,"site":str(member.worksite_building_id),
            "role":str(OrganizationSystem.new().combat_role_for_disciple(state,member.id)),
            "training_policy":DiscipleTrainingPolicyV2.current_policy(member),
            "profession_preferences":member.work_preferences.duplicate(true),
            "injury":member.injury_level,"active_job":str(member.active_job_id),
            "wallet":member.spirit_stones,"contribution":member.contribution_points,"hp":member.hp,"max_hp":member.max_hp,"stamina":member.stamina,
            "branch":str(member.v63_combat_branch_id),"personal_goods":member.merchant_goods.duplicate(true),
            "basic_practice":int(member.v63_learned_skill_nodes.get("tmb.skill.formation.basic.human",{}).get("r24_damage_practice",{}).get("hunt_r01",{}).size()),
            "basic_formation_equipped":member.v63_equipped_skill_ids.has("tmb.skill.formation.basic.human")}
    var forge := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    # Separate completed, paid service receipts from deposits and work in progress.
    var workshop_settled: Dictionary = forge.production_state.get("settled_jobs",{}) if forge != null else {}
    # Finished product receipts are distinct from research wages.
    var talisman_lifecycle: Dictionary = {"research":0,"learn":0,"craft":0,"attune":0,"formation_setup":0}
    for row in workshop_settled.values():
        if row is Dictionary and str(row.get("status","")) == "completed":
            var order_kind := str(row.get("kind",""))
            if order_kind == "formation_setup":
                talisman_lifecycle["formation_setup"] = int(talisman_lifecycle["formation_setup"])+1
            if order_kind.begins_with("talisman_") and talisman_lifecycle.has(order_kind.trim_prefix("talisman_")):
                var stage := order_kind.trim_prefix("talisman_")
                talisman_lifecycle[stage] = int(talisman_lifecycle[stage])+1
    var body_hall := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_BODY_TRAINING)
    var paid_enhancement_orders := 0
    var paid_enhancement_completed := 0
    var paid_enhancement_net := 0
    var paid_product_counts: Dictionary = {}
    var paid_product_amounts: Dictionary = {}
    var trip_evidence := {"active":0,"completed":0,"interrupted":0,"formation_paid_trips":0,"formation_gross":0,"formation_tax":0,"formation_net":0,"fully_priced_members":0,"nonpositive_members":0,"talisman_cost_cents":0,"realized_sales":0,"formation_solo_visits":0,"formation_solo_bounty":0}
    var talisman_exports := 0
    var talisman_export_gross := 0
    var formation_mentor_paid := 0
    for raw in state.sect.v63_learning_operation_receipts.values():
        if raw is Dictionary and str(raw.get("operation","")) == "study_completed":
            formation_mentor_paid += maxi(0,int(raw.get("formation_wage",0)))
    for raw_key in state.sect.economy_a_receipts:
        var transaction: Dictionary = state.sect.economy_a_receipts[raw_key]
        if str(transaction.get("kind","")) == "market" and str(transaction.get("product_kind","")) == "talisman_export":
            talisman_exports += int(transaction.get("quantity",0))
            talisman_export_gross += int(transaction.get("earned",0))
        if str(transaction.get("kind","")) == "pve_autonomous_trip":
            var status := str(transaction.get("status",""))
            if status in ["active","completed"]:
                trip_evidence[status] = int(trip_evidence[status])+1
            if bool(transaction.get("interrupted",false)):
                trip_evidence["interrupted"] = int(trip_evidence["interrupted"])+1
            if int(transaction.get("formation_gross",0)) > 0:
                trip_evidence["formation_paid_trips"] = int(trip_evidence["formation_paid_trips"])+1
                for field in ["formation_gross","formation_tax","formation_net"]:
                    trip_evidence[field] = int(trip_evidence[field])+int(transaction.get(field,0))
            for row in transaction.get("members",{}).values():
                if status == "completed" and bool(row.get("formation_loadout",false)) and int(row.get("formation_paid",0)) == 0 and int(row.get("formation_received",0)) == 0 and int(row.get("bounty",0)) > 0:
                    trip_evidence["formation_solo_visits"] = int(trip_evidence["formation_solo_visits"])+1
                    trip_evidence["formation_solo_bounty"] = int(trip_evidence["formation_solo_bounty"])+int(row["bounty"])
                trip_evidence["talisman_cost_cents"] = int(trip_evidence["talisman_cost_cents"])+int(row.get("talisman_cost_cents",0))
                trip_evidence["realized_sales"] = int(trip_evidence["realized_sales"])+int(row.get("sales",0))
                if bool(row.get("complete",false)):
                    trip_evidence["fully_priced_members"] = int(trip_evidence["fully_priced_members"])+1
                    if int(row.get("net_cents",0)) <= 0:
                        trip_evidence["nonpositive_members"] = int(trip_evidence["nonpositive_members"])+1
        if str(transaction.get("kind","")) != "merchant_equipment":
            continue
        var amount := maxi(0,int(transaction.get("cost",0))-int(transaction.get("refund",0)))
        if amount <= 0:
            continue
        var product_kind := str(transaction.get("product_kind",""))
        paid_product_counts[product_kind] = int(paid_product_counts.get(product_kind,0))+1
        paid_product_amounts[product_kind] = int(paid_product_amounts.get(product_kind,0))+amount
        if product_kind == "enhance" and str(raw_key).begins_with("merchant-enhance:"):
            paid_enhancement_orders += 1
            var job_id := str(raw_key).trim_prefix("merchant-enhance:")
            var settlement: Dictionary = workshop_settled.get(job_id,{})
            if str(settlement.get("status","")) == "completed" and str(settlement.get("kind","")) == "enhance":
                paid_enhancement_completed += 1
                paid_enhancement_net += amount
    var hall := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    var stock := SX01PillPolicy.stock_plan(state,hall) if hall != null and SX01PillPolicy.active(state) else {}
    return {
        "tick":state.tick,"talisman_exports":talisman_exports,"talisman_export_gross":talisman_export_gross,"formation_mentor_paid":formation_mentor_paid,
        "actor":str(selected),
        "cultivation_realm":int(p["realm"]),
        "cultivation_floor":int(p["floor"]),
        "cultivation_xp":float(p["xp"]),
        "cultivation_cumulative_earned":_cumulative_xp(actor,"cultivation"),
        "body_realm":int(body["realm"]),
        "body_floor":int(body["floor"]),
        "body_cumulative_earned":_cumulative_xp(actor,"body"),
        "treasury":state.sect.spirit_stones,
        "origin_gross":origin_gross,
        "origin_receipts":origin_receipts,
        "labor_gross":labor_gross,"labor_tax":labor_tax,"labor_bonus":labor_bonus,"labor_seconds":labor_seconds,
        "service_by_disciple":service_by_disciple,"service_by_kind":service_by_kind,"priority_bounty_gross":priority_bounty,
        "labor_jobs_by_profession":labor_jobs_by_profession,"labor_gross_by_profession":labor_gross_by_profession,
        "business_gross":business_gross,"business_distributed":business_distributed,"business_sect_net":business_gross-business_distributed,
        "hunt_gross":hunt_gross,"hunt_tax":hunt_tax,"hunt_personal":hunt_personal,
        "merchant_buyback":merchant_buyback,"earned_material_contribution":earned_material_contribution,"contribution_by_disciple":contribution_by_disciple,"merchant_export":merchant_export,"merchant_export_tax":merchant_export_tax,
        "trade_by_disciple":trade_by_disciple,"npc_purchases":npc_purchases,"invested":invested,
        "transmission":state.sect.v63_learning_opt_in,"equipment_policy":str(state.sect.equipment_policy),
        "forge_level":forge.level if forge != null else 0,
        "workshop_next_demand":R24EarnedGear.priority_talisman_supply_plan(state),
        "workshop_source_plan":BuildingSystem.new().workshop_source_plan(state,R24EarnedGear.priority_talisman_supply_plan(state).get("inputs",{})),
        "paid_product_counts":paid_product_counts,"paid_product_amounts":paid_product_amounts,"pve_trip_evidence":trip_evidence,
        "talisman_lifecycle":talisman_lifecycle,
        "life_formation_installations":forge.production_state.get("life_formations",{}).duplicate(true) if forge != null else {},
        "life_formation_paid_setups":int(talisman_lifecycle.get("formation_setup",0)),
        "talisman_item_count":forge.production_state.get("talismans",{}).size() if forge != null else 0,
        "body_paid_training_minutes":int(body_hall.production_state.get("paid_training_minutes",0)) if body_hall != null else 0,
        "body_gate_receipts":state.sect.v2_body_gate_receipts.size(),
        "paid_enhancement_orders":paid_enhancement_orders,"paid_enhancement_completed":paid_enhancement_completed,
        "paid_enhancement_completed_lt":paid_enhancement_net,
        "pve_priority_share":WorkforceSystem.pve_priority_share(state),"pve_priority_target":WorkforceSystem.pve_priority_target(state),
        "worker_group_counts":assigned,"roster_details":roster_details,
        "all_quality_tuvi_stock":int(stock.get("held_tqd",0)),
        "all_quality_heal_stock":int(stock.get("held_hxd",0)),
        "tuvi_stock_deficit":int(stock.get("deficit_tqd",0)),
        "actor_wallet":actor.spirit_stones,
        "ore":warehouse.quantity(state,&"thanh_thiet"),
        "wood":warehouse.quantity(state,&"linh_moc"),
        "herb":warehouse.quantity(state,&"thanh_linh_thao"),
        "legacy_tuvi_pills":warehouse.quantity(state,SX01PillPolicy.TQD),
        "daily_tuvi_pills_used":int(state.sect.sx01_pill_policy.get("auto_tu_khi_used",{}).get(str(selected),0)),
        "pve_receipts":state.sect.v2_pve_reward_claims.size(),
        "pve_auto_settlements":auto_settlements,"pve_auto_kills":auto_kills,
        "pve_auto_hunter_visits":auto_hunter_visits,"pve_auto_largest_batch":auto_largest_batch,
        "pve_auto_region_claims":auto_region_claims,
        "production_batches":batches,
        "roster":state.disciples.size(),
        "gate_attempts":gate_attempt,
        "gates_passed":gates_passed,
        "gates_failed":gates_failed
    }

func _probe_gate() -> bool:
    var actor: DiscipleState = state.disciples[selected]
    var p: Dictionary = actor.v2_realm_progress["cultivation"]
    if int(p["realm"]) >= 30 or int(p["floor"]) != 10:
        gate_block_reason = ""
        gate_block_started_tick = -1
        return true
    var required := float(DiscipleProgressionBalanceV2.floor_cost(int(p["realm"]),10))
    if float(p["xp"]) + 0.0000001 < required:
        gate_block_reason = ""
        gate_block_started_tick = -1
        return true
    var preview := CultivationGateV57.preview(state,selected)
    if not bool(preview.get("ok",false)):
        var reason := str(preview.get("reason","gate_preview_failed"))
        if reason != gate_block_reason:
            gate_block_reason = reason
            gate_block_started_tick = state.tick
        if state.tick-gate_block_started_tick >= GATE_RETRY_WINDOW_MINUTES:
            print("R24_EARNED_FIRST_BLOCKER " + JSON.stringify({
                "realm":int(p["realm"]),"reason":reason,
                "blocked_minutes":state.tick-gate_block_started_tick,
                "evidence":_snapshot()
            }))
            return false
        return true
    gate_block_reason = ""
    gate_block_started_tick = -1
    gate_attempt += 1
    var receipt_id := "qa_earned_gate_r%02d_a%03d" % [int(p["realm"]),gate_attempt]
    var result := CultivationGateV57.attempt(state,selected,receipt_id)
    if not bool(result.get("ok",false)):
        _abort("canonical_breakthrough_transaction_failed",result)
        return false
    if bool(result.get("success",false)):
        gates_passed += 1
        print("R24_EARNED_GATE_PASS "+JSON.stringify({
            "request":receipt_id,"realm":int(actor.v2_realm_progress["cultivation"]["realm"]),
            "tick":state.tick,"without_pill":true
        }))
    else:
        gates_failed += 1
        print("R24_EARNED_GATE_CHANCE_FAIL "+JSON.stringify({
            "request":receipt_id,"realm":int(p["realm"]),"tick":state.tick,
            "loss_is_canonical":true
        }))
    return true

func _cold_reopen(now_unix: int) -> bool:
    var before := _snapshot()
    var saved := runtime.save(now_unix)
    if not bool(saved.get("ok",false)):
        _abort("save_failed",saved)
        return false
    var reopened := LiveGameRuntimeV2.new()
    var loaded := reopened.start(SAVE_PATH,now_unix,SEED)
    if not bool(loaded.get("ok",false)) or not bool(loaded.get("loaded",false)):
        _abort("cold_reopen_failed",loaded)
        return false
    runtime = reopened
    state = runtime.state()
    var after := _snapshot()
    # JSON roundtrip may represent installation ticks as integral floats.
    # Compare the newly persisted subtree exactly by value; all other earned
    # fields retain the original strict snapshot comparison.
    var comparable_after := after.duplicate()
    if R24EarnedGear.persisted_values_match(before.get("life_formation_installations",{}),after.get("life_formation_installations",{})):
        comparable_after["life_formation_installations"] = before["life_formation_installations"]
    if before != comparable_after:
        _abort("cold_reload_changed_earned_state",{"before":before,"after":after})
        return false
    cold_reloads += 1
    return true


# Player-authored policy switches only. All warehouse medicine must first be
# manufactured with actual inputs, wages, time and site capacity.
func _enable_earned_farm_and_pills() -> bool:
    var economy := EconomySystem.new()
    var funded := economy.configure_v1(state,"r24_funded_jobs",true)
    if not bool(funded.get("ok",false)):
        _abort("player_funded_production_switch_failed",funded)
        return false
    if not WorkforceSystem.new().set_work_policy(state,WorkforceSystem.POLICY_PRODUCTION):
        _abort("production_policy_switch_failed")
        return false
    for key in ["recipe_mode","auto_tu_khi_per_day","target_tu_khi_dan",
            "target_hoi_xuan_dan","heal_hp_percent","auto_production",
            "auto_use_tu_khi_dan","auto_use_hoi_xuan_dan"]:
        var value: Variant
        match key:
            "recipe_mode": value = "demand"
            "auto_tu_khi_per_day": value = 20
            "target_tu_khi_dan": value = 120
            "target_hoi_xuan_dan": value = 24
            "heal_hp_percent": value = 75
            _: value = true
        var result := SX01PillPolicy.configure(state,key,value)
        if not bool(result.get("ok",false)):
            _abort("player_pill_policy_rejected",{"key":key,"reply":result})
            return false
    var prior := SX01PillPolicy.set_tuvi_priority(state,selected,true)
    if not bool(prior.get("ok",false)):
        _abort("player_tuvi_pill_priority_rejected",prior)
        return false
    pill_policy_evidence = {
        "target_tuvi_stock":120,"auto_tuvi_pills_per_day":20,
        "target_heal_stock":24,"heal_threshold_percent":75,
        "demand_recipe":true,"funded_jobs":true,
        "auto_production":true,"actual_use_requires_earned_stock":true
    }
    print("R24_EARNED_PILL_FARM_POLICY "+JSON.stringify(pill_policy_evidence))
    return true

# Player performs a paid residence build and recruits an actual candidate to
# make a distinct real hunter. Never create a combat actor from a QA fixture.
func _recruit_real_hunter() -> StringName:
    var sites := SectResidenceSiteV1.available_plots(state)
    if sites.is_empty():
        print("R24_EARNED_RECRUIT_BLOCKER "+JSON.stringify({
            "reason":"no_paid_residence_plot","tick":state.tick
        }))
        return &""
    var build := SectResidenceSystemV1.construct(
        state,"qa_paid_recruit_house",sites[0]
    )
    if not bool(build.get("ok",false)):
        print("R24_EARNED_RECRUIT_BLOCKER "+JSON.stringify(build))
        return &""
    var duration := SectResidenceSystemV1.construction_duration_ticks(2)
    var advanced := runtime.poll(START_WALL + duration*60,duration)
    if not bool(advanced.get("ok",false)) or int(advanced.get("steps_run",0)) != duration:
        _abort("paid_residence_clock_failed",advanced)
        return &""
    var candidates: Array = state.recruitment_candidates.keys()
    candidates.sort()
    if candidates.is_empty():
        print("R24_EARNED_RECRUIT_BLOCKER "+JSON.stringify({
            "reason":"no_authored_recruit_candidate","tick":state.tick
        }))
        return &""
    var id := StringName(str(candidates[0]))
    var recruited := RecruitmentSystem.new().accept_candidate(state,id)
    if not bool(recruited.get("ok",false)):
        print("R24_EARNED_RECRUIT_BLOCKER "+JSON.stringify(recruited))
        return &""
    print("R24_EARNED_REAL_RECRUIT "+JSON.stringify({
        "id":str(id),"paid_residence":str(build.get("building_id","")),
        "tick":state.tick,"real_v2":DiscipleRealmProgressV2.progression_ready(state.disciples[id])
    }))
    return id

# The real Combat V2 AI chooses movement and strikes. No direct HP0, synthetic
# loot, hand-injected damage, or artificial battle combat-stat overrides.
func _autonomous_hunt(hunter_id: StringName, start_wall: int) -> Dictionary:
    if hunter_id == &"":
        return {"ok":false,"reason":"no_earned_hunter","end_wall":start_wall}
    var navigation := SectIsometricWorldV1.pve_navigation_grid()
    var topology := PveOpenWorldTopologyV1.build(
        navigation,Vector2(SectIsometricWorldV1.PVE_SPAWN_CELL)+Vector2(0.5,0.5)
    )
    if not bool(topology.get("ok",false)):
        return {"ok":false,"reason":"source_a_topology_unavailable","end_wall":start_wall}
    var encounter := "qa_earned_natural_opening"
    var started := PveP0CommandsV1.deploy(
        runtime.owner,encounter,SEED,[str(hunter_id)],topology
    )
    if not bool(started.get("ok",false)):
        return {"ok":false,"reason":"pve_deploy_blocked","detail":started,"end_wall":start_wall}
    var wall := start_wall
    var started_kills := 0
    var last_kills := 0
    var frames := 0
    var stopped := "bounded_real_auto_combat"
    for index in range(int(HUNT_SECONDS/HUNT_FRAME_SECONDS)):
        wall += HUNT_FRAME_SECONDS
        var step := runtime.poll(wall)
        if not bool(step.get("ok",false)):
            return {"ok":false,"reason":"pve_runtime_poll_failed",
                "detail":step,"end_wall":wall}
        frames += int(step.get("frames_run",0))
        var active := HuntingPveRunV2.active_multicamp_id(state)
        if active.is_empty():
            stopped = "battle_terminal"
            break
        var current := HuntingPveRunV2.resume_active(state,active)
        if not bool(current.get("ok",false)):
            return {"ok":false,"reason":"pve_checkpoint_restore_failed",
                "detail":current,"end_wall":wall}
        var session: HuntingPveRunV2 = current["session"]
        last_kills = int(session.camp_population.get("world_total_kills",0))
        if int(session.battle._count_alive("disciple")) == 0:
            stopped = "all_hunters_downed"
            break
    if not HuntingPveRunV2.active_multicamp_id(state).is_empty():
        # This is the same explicit player "Return to sect" action.
        var ret := PveP0CommandsV1.return_one(runtime.owner,str(hunter_id))
        if not bool(ret.get("ok",false)):
            return {"ok":false,"reason":"manual_hunter_return_blocked",
                "detail":ret,"end_wall":wall}
        # A final legal combat frame settles the empty party / claim barrier.
        wall += HUNT_FRAME_SECONDS
        var last := runtime.poll(wall)
        if not bool(last.get("ok",false)):
            return {"ok":false,"reason":"pve_return_settlement_failed",
                "detail":last,"end_wall":wall}
        stopped = "explicit_player_retreat"
    var still_active := not HuntingPveRunV2.active_multicamp_id(state).is_empty()
    var saved := runtime.save(wall)
    return {
        "ok":bool(saved.get("ok",false)) and not still_active,
        "reason":"pve_world_still_active" if still_active else "completed",
        "end_wall":wall,"combat_frames":frames,
        "organic_kills":last_kills-started_kills,
        "outcome":stopped,
        "save_ok":bool(saved.get("ok",false)),
        "no_damage_injection":true
    }


# A QA player may explicitly assign a real idle member with no worksite.
# Runtime never changes a role. Protect the original cultivation actor,
# occupied producers, existing role holders and all canonical reservations.
# QA player recruits a real spare for the new policy. No role override or
# forced transfer of an existing producer, no free house or candidate.
func _try_earned_priority_spare() -> void:
    if WorkforceSystem.pve_priority_share(state) <= 0:
        return
    # Two free, real formation apprentices are needed for the unchanged
    # ten-practice + paid-mentor gate. Never pull the current forester out
    # of the essential crew. At most two spare apprentices on this lineage.
    var formation_spares := 0
    for member in state.disciples.values():
        if WorkforceSystem.pve_priority_unassigned(state,member) and str(member.v63_combat_branch_id) == "tu_linh_tran":
            formation_spares += 1
    if formation_spares >= 2:
        return
    if not RecruitmentSystem.new().can_accept_more(state):
        var house := SectResidenceSystemV1.construct(state,"qa-pve-priority-spare-house:%d"%state.disciples.size())
        print("R24_EARNED_PRIORITY_HOUSE "+JSON.stringify({"tick":state.tick,"reply":house}))
        return
    var ids: Array = state.recruitment_candidates.keys()
    ids.sort()
    if ids.is_empty():
        return
    var id := StringName(str(ids[0]))
    var accepted := RecruitmentSystem.new().accept_candidate(state,id)
    if bool(accepted.get("ok",false)):
        var member: DiscipleState = state.disciples[id]
        if member.v63_combat_branch_id == &"":
            var branch := SectASCharCandidateBridgeV1.assign_branch(state,member,"tu_linh_tran")
            if bool(branch.get("ok",false)):
                WorkforceSystem.new().set_work_preference(state,id,WorkforceSystem.PROF_FORMATION,3)
        print("R24_EARNED_PRIORITY_SPARE "+JSON.stringify({"tick":state.tick,"id":str(id),"reply":accepted,"no_role_override":true}))
    else:
        print("R24_EARNED_PRIORITY_SPARE_BLOCK "+JSON.stringify(accepted))

func _try_earned_hunter_intent() -> void:
    var organization := OrganizationSystem.new()
    for raw_id in state.disciples:
        if organization.combat_role_for_disciple(state,StringName(raw_id)) == OrganizationSystem.ROLE_HUNTER:
            return
    var ids: Array = state.disciples.keys()
    ids.sort()
    for raw_id in ids:
        var worker: DiscipleState = state.disciples[raw_id]
        if worker.id == selected or worker.worksite_building_id != &"" or worker.work_group_id != &"" \
                or organization.combat_role_for_disciple(state,worker.id) != &"" \
                or not worker.direct_command.is_empty() \
                or DiscipleTrainingPolicyV2.current_policy(worker) != DiscipleTrainingPolicyV2.POLICY_BALANCED:
            continue
        var formed := PveP0CommandsV1.build_members(state,[str(worker.id)])
        if not bool(formed.get("ok",false)):
            continue
        if organization.assign_combat_role(state,worker.id,OrganizationSystem.ROLE_HUNTER):
            print("R24_EARNED_HUNTER_INTENT "+JSON.stringify({"hunter":str(worker.id),
                "tick":state.tick,"player_role_command":true,"worksite_preserved":true}))
            return
    # All eight existing disciples may already have a useful occupation.
    # Prefer a real new recruit and paid residence, not poaching a producer.
    if RecruitmentSystem.new().can_accept_more(state):
        var candidates: Array = state.recruitment_candidates.keys()
        candidates.sort()
        if not candidates.is_empty():
            var candidate_id := StringName(str(candidates[0]))
            var recruited := RecruitmentSystem.new().accept_candidate(state,candidate_id)
            if bool(recruited.get("ok",false)) and organization.assign_combat_role(state,candidate_id,OrganizationSystem.ROLE_HUNTER):
                var hunter: DiscipleState = state.disciples[candidate_id]
                if hunter.v63_combat_branch_id == &"":
                    var branch := SectASCharCandidateBridgeV1.assign_branch(state,hunter,"ngu_kiem")
                    print("R24_EARNED_HUNTER_BRANCH "+JSON.stringify(branch))
                WorkforceSystem.new().set_work_preference(state,candidate_id,WorkforceSystem.PROF_TALISMAN,3)
                print("R24_EARNED_HUNTER_RECRUIT "+JSON.stringify({"tick":state.tick,"hunter":str(candidate_id),"reply":recruited}))
                return
    else:
        var house := SectResidenceSystemV1.construct(state,"qa-autonomous-hunter-house")
        print("R24_EARNED_HUNTER_RESIDENCE "+JSON.stringify({"tick":state.tick,"reply":house}))
    print("R24_EARNED_HUNTER_BLOCK "+JSON.stringify({"tick":state.tick,"reason":"no_unoccupied_real_hunter"}))

# One actual trip per continuation, using the same command consumer as Web.
# Poll only real elapsed seconds and drain only existing wall debt; no direct
# damage, scripted reward, extra simulation clock, or manual claim shortcut.
func _earned_autonomous_cycle(start_wall: int) -> Dictionary:
    var before_trip := _snapshot()
    var launched := PveP0CommandsV1.review_autonomous(runtime.owner,true)
    if not bool(launched.get("ok",false)):
        return {"ok":false,"detail":launched,"end_wall":start_wall}
    var encounter := str(launched.get("encounter_id",""))
    if str(launched.get("action","")) != "launched":
        return {"ok":true,"action":launched.get("action","blocked"),"end_wall":start_wall}
    var wall := start_wall
    var frames := 0
    var ticks := 0
    for index in range(600):
        if not state.sect.v2_pve_active_runs.has(encounter):
            break
        if state.runtime_unconsumed_wall_seconds < MapBattleV2.STEP_SECONDS:
            wall += HUNT_FRAME_SECONDS
        var progressed := runtime.poll(wall,1)
        if not bool(progressed.get("ok",false)):
            return {"ok":false,"reason":"auto_clock_failed","detail":progressed,"end_wall":wall}
        frames += int(progressed.get("frames_run",0))
        ticks += int(progressed.get("steps_run",0))
        var reviewed := PveP0CommandsV1.review_autonomous(runtime.owner,false)
        if not bool(reviewed.get("ok",false)):
            return {"ok":false,"reason":"auto_review_failed","detail":reviewed,"end_wall":wall}
    if state.sect.v2_pve_active_runs.has(encounter):
        return {"ok":false,"reason":"auto_cycle_not_closed","encounter_id":encounter,"end_wall":wall}
    var receipt: Dictionary = state.sect.v2_pve_settlement_receipts.get(encounter,{})
    if receipt.is_empty():
        return {"ok":false,"reason":"auto_terminal_receipt_missing","encounter_id":encounter,"end_wall":wall}
    if str(receipt.get("outcome","")) == "win" and HuntingMapV2.R24_REGIONS.has(str(launched.get("region",""))) \
            and not bool(receipt.get("reward_claimed",false)):
        return {"ok":false,"reason":"auto_region_win_unclaimed","end_wall":wall}
    var before_replay := _snapshot()
    var replay := PveP0CommandsV1.review_autonomous(runtime.owner,false)
    if not bool(replay.get("ok",false)) or _snapshot() != before_replay:
        return {"ok":false,"reason":"auto_terminal_replay_changed_state","end_wall":wall}
    # A lawful terminal event may return a partial minute to the same shared
    # remainder. Drain only already accrued time before the cold-reload gate.
    var drained := runtime.poll(wall)
    if not bool(drained.get("ok",false)):
        return {"ok":false,"reason":"auto_remaining_clock_failed","detail":drained,"end_wall":wall}
    ticks += int(drained.get("steps_run",0))
    var after_trip := _snapshot()
    var hunter_id := str(launched.get("hunter",""))
    var hunters: Array = launched.get("hunters",[hunter_id])
    var member_before: Dictionary = {}
    var member_after: Dictionary = {}
    for id in hunters:
        member_before[str(id)] = before_trip["roster_details"].get(str(id),{})
        member_after[str(id)] = after_trip["roster_details"].get(str(id),{})
    var gross := int(after_trip["hunt_gross"])-int(before_trip["hunt_gross"])
    var tax := int(after_trip["hunt_tax"])-int(before_trip["hunt_tax"])
    var personal := int(after_trip["hunt_personal"])-int(before_trip["hunt_personal"])
    var buyback := 0
    var exported := 0
    var export_tax := 0
    var services := 0
    for id in hunters:
        var prior_trade: Dictionary = before_trip["trade_by_disciple"].get(str(id),{})
        var next_trade: Dictionary = after_trip["trade_by_disciple"].get(str(id),{})
        buyback += int(next_trade.get("buyback",0))-int(prior_trade.get("buyback",0))
        exported += int(next_trade.get("export_gross",0))-int(prior_trade.get("export_gross",0))
        export_tax += int(next_trade.get("export_tax",0))-int(prior_trade.get("export_tax",0))
        services += int(after_trip["service_by_disciple"].get(str(id),0))-int(before_trip["service_by_disciple"].get(str(id),0))
    var active_seconds := float(frames)*MapBattleV2.STEP_SECONDS*float(hunters.size())
    var base_labor := active_seconds
    if gross < 0 or tax < 0 or personal < 0 or gross != tax+personal:
        return {"ok":false,"reason":"hunt_money_receipt_not_conserved","gross":gross,"tax":tax,"personal":personal,"end_wall":wall}
    # Cross-check the actual earned ordinary-trip journal against independently
    # observed wallet receipts. Finite realms retain their existing claim path.
    var trip: Dictionary = state.sect.economy_a_receipts.get("pve-trip:"+encounter,{})
    if str(launched.get("region","")) == str(PveMultiCampPopulationV1.ZONE):
        if str(trip.get("status","")) != "completed":
            return {"ok":false,"reason":"earned_trip_journal_not_closed","end_wall":wall}
        var recorded_bounty := 0
        var fees := 0
        var providers := 0
        for row in trip.get("members",{}).values():
            recorded_bounty += int(row.get("bounty",0))
            fees += int(row.get("formation_paid",0))
            providers += int(row.get("formation_received",0))
            var expected_net := 100*(int(row.get("bounty",0))+int(row.get("sales",0))+int(row.get("formation_received",0))-int(row.get("formation_paid",0)))-int(row.get("talisman_cost_cents",0))
            if int(row.get("net_cents",0)) != expected_net:
                return {"ok":false,"reason":"earned_trip_member_net_mismatch","end_wall":wall}
        var sect_paid := int(trip.get("formation_sect_paid",0))
        if recorded_bounty != personal or fees+sect_paid != int(trip.get("formation_gross",0)) or providers != int(trip.get("formation_net",0)) or fees+sect_paid != providers+int(trip.get("formation_tax",0)):
            return {"ok":false,"reason":"earned_trip_receipts_not_conserved","end_wall":wall,"recorded_bounty":recorded_bounty,"personal":personal,"fees":fees,"providers":providers}
    return {"ok":true,"action":"terminal","encounter_id":encounter,"earned_trip_receipt":trip.duplicate(true),
        "hunter":hunter_id,"hunters":hunters,"member_before":member_before,"member_after":member_after,"region":launched.get("region",""),
        "priority_hunt_routes":launched.get("priority_hunt_routes",[]),
        "hunter_before":before_trip["roster_details"].get(hunter_id,{}),
        "hunter_after":after_trip["roster_details"].get(hunter_id,{}),
        "hunt_gross_delta":gross,"hunt_tax_delta":tax,"hunt_personal_delta":personal,
        "priority_bounty_delta":int(after_trip["priority_bounty_gross"])-int(before_trip["priority_bounty_gross"]),
        "hunter_buyback_delta":buyback,"hunter_export_gross_delta":exported,"hunter_export_tax_delta":export_tax,
        "hunter_service_spend_delta":services,"hunter_active_seconds":active_seconds,"labor_base_comparison":base_labor,
        "hunter_return_window_realized_cashflow":personal+buyback+exported-export_tax-services,
        "bounty_per_actor_second":float(gross)/maxf(1.0,active_seconds),
        "realized_personal_before_expenses":personal+buyback+exported-export_tax,
        "outcome":receipt.get("outcome",""),"kills":int(receipt.get("kills",0)),
        "reward_claimed":bool(receipt.get("reward_claimed",false)),
        "frames":frames,"ticks":ticks,"end_wall":wall,"no_damage_injection":true}

# Restore the unmodified durable game at its own authoritative wall time.
# The sidecar is QA-only: never loaded as game state or used to grant anything.
func _resume_existing() -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        _abort("resume_save_missing_no_new_game")
        return false
    var durable: SimulationState = SaveService.new().load_from_path(SAVE_PATH)
    if durable == null or durable.seed != SEED or durable.runtime_last_wall_unix <= 0:
        _abort("resume_save_invalid")
        return false
    var source_run := OS.get_environment("R24_EARNED_SOURCE_RUN_ID")
    var source_artifact := OS.get_environment("R24_EARNED_SOURCE_ARTIFACT")
    lineage_root = ROOT_RUN
    if FileAccess.file_exists(CHECKPOINT_PATH):
        var metadata: Variant = JSON.parse_string(FileAccess.get_file_as_string(CHECKPOINT_PATH))
        if not (metadata is Dictionary):
            _abort("resume_checkpoint_unreadable")
            return false
        var meta: Dictionary = metadata
        if int(meta.get("schema",0)) != 1 or str(meta.get("root_run","")) != ROOT_RUN \
                or str(meta.get("run_id","")) != source_run \
                or str(meta.get("artifact_name","")) != source_artifact \
                or str(meta.get("save_sha256","")) != FileAccess.get_sha256(SAVE_PATH) \
                or int(meta.get("tick",-1)) != durable.tick \
                or int(meta.get("wall_unix",-1)) != durable.runtime_last_wall_unix:
            _abort("resume_checkpoint_lineage_or_hash_mismatch")
            return false
        selected = StringName(str(meta.get("actor","")))
        gate_attempt = int(meta.get("gate_attempt",0))
        gates_passed = int(meta.get("gates_passed",0))
        gates_failed = int(meta.get("gates_failed",0))
        gate_block_reason = str(meta.get("gate_block_reason",""))
        gate_block_started_tick = int(meta.get("gate_block_started_tick",-1))
        cold_reloads = int(meta.get("cold_reloads",0))
        milestones.clear()
        for target in meta.get("milestones",[]):
            milestones.append(int(target))
        if gate_attempt != gates_passed+gates_failed or not milestones.has(1):
            _abort("resume_qa_gate_metadata_invalid")
            return false
    else:
        if source_run != ROOT_RUN or source_artifact != ROOT_ARTIFACT or durable.tick != 300:
            _abort("resume_sidecar_missing_not_ci209")
            return false
        selected = ROOT_ACTOR
    if selected != ROOT_ACTOR or not durable.disciples.has(selected):
        _abort("resume_original_actor_missing")
        return false
    state = durable
    var before := _snapshot()
    if not FileAccess.file_exists(CHECKPOINT_PATH):
        if int(before["cultivation_realm"]) != 1 or int(before["cultivation_floor"]) != 1 \
                or float(before["cultivation_cumulative_earned"]) != 531000.0 \
                or int(before["treasury"]) != 0 or int(before["roster"]) != 7 \
                or int(before["ore"]) != 10 or int(before["wood"]) != 1:
            _abort("ci209_checkpoint_does_not_match_runtime_log",before)
            return false
    var wall := durable.runtime_last_wall_unix
    runtime = LiveGameRuntimeV2.new()
    var loaded := runtime.start(SAVE_PATH,wall,SEED)
    if not bool(loaded.get("ok",false)) or not bool(loaded.get("loaded",false)) \
            or int(loaded.get("catch_up_steps",-1)) != 0:
        _abort("resume_not_exact_cold_load",loaded)
        return false
    state = runtime.state()
    if _snapshot() != before:
        _abort("resume_changed_earned_snapshot",{"before":before,"after":_snapshot()})
        return false
    cold_reloads += 1
    print("R24_EARNED_RESUME "+JSON.stringify({
        "source_run":source_run,"source_artifact":source_artifact,
        "root_run":lineage_root,"save_sha256":FileAccess.get_sha256(SAVE_PATH),
        "wall_unix":wall,"snapshot":before,"no_new_game":true
    }))
    return true

# This is the same free-to-start paid work command exposed in the Hall UI.
# It creates a real 60-tick job; only the scheduler settles its wage and gross.
# Exercise the already-authorized paid workshop lifecycle on the same
# earned journey. No fixture resources, research, worker, XP or instant job.
# Use an actual free recruit only when the existing residence has capacity.
func _try_earned_dispatch() -> void:
    var economy := EconomySystem.new()
    if not economy.live_business_enabled(state) or not economy.r7_active_dispatch(state).is_empty():
        return
    var snapshot := _snapshot()
    if int(snapshot.get("labor_jobs_by_profession",{}).get("logistics",0)) > 0:
        return
    var workforce := WorkforceSystem.new()
    var organization := OrganizationSystem.new()
    var warehouse := WarehouseSystem.new()
    for member in state.disciples.values():
        var hauler: DiscipleState = member
        if organization.combat_role_for_disciple(state,hauler.id) != OrganizationSystem.ROLE_LOGISTICS or hauler.id == selected:
            continue
        if hauler.work_preferences.has("logistics") and int(hauler.work_preferences["logistics"]) <= 0:
            continue
        if R24EarnedGear._available(state,hauler) and workforce.command_kind(hauler) == &"":
            # A dedicated existing hauler is not an additional forge slot.
            # Release only its idle forge assignment via the player API.
            if hauler.work_group_id == &"forge_hall":
                workforce.assign_group(state,hauler.id,&"")
            if not hauler.work_preferences.has("logistics"):
                workforce.set_work_preference(state,hauler.id,WorkforceSystem.PROF_LOGISTICS,4)
            var workshop_inputs: Dictionary = R24EarnedGear.priority_talisman_supply_plan(state).get("inputs",{})
            for resource in [&"thanh_thiet",&"linh_moc"]:
                var surplus := maxi(0,warehouse.available_quantity(state,resource)-maxi(40,int(workshop_inputs.get(str(resource),0))))
                if surplus <= 0:
                    continue
                var quote := economy.sell_quote_v1(state,resource,1)
                if not bool(quote.get("ok",false)):
                    continue
                var quantity := mini(surplus,int(quote.get("max_quantity",0)))
                if quantity <= 0:
                    continue
                var order := economy.start_funded_dispatch(state,hauler.id,resource,quantity,"qa-earned-dispatch:%d"%state.tick)
                print("R24_EARNED_LOGISTICS_ORDER "+JSON.stringify({"tick":state.tick,"worker":str(hauler.id),"reply":order}))
                if bool(order.get("ok",false)):
                    return
        print("R24_EARNED_LOGISTICS_BLOCK "+JSON.stringify({"tick":state.tick,"worker":str(hauler.id),"action":str(hauler.current_action),"active_job":str(hauler.active_job_id)}))

# Buy only the genuine shortfall from the real NPC quota/stock/cash.
# Never acquire an input with a zero price or a made-up supplier.
func _try_paid_workshop_inputs(inputs: Dictionary,tag: String) -> void:
    var economy := EconomySystem.new()
    var warehouse := WarehouseSystem.new()
    economy.sync_market_day(state)
    for raw in inputs:
        var item := StringName(str(raw))
        var missing := maxi(0,int(inputs[raw])-warehouse.available_quantity(state,item))
        if missing == 0:
            continue
        var unit_price := economy.market_purchase_price(state,item)
        if unit_price <= 0:
            continue
        # Multiple normal orders may use the real remaining NPC quota in
        # the same review. Every order has a distinct request; never bypass
        # per-sale limits, stock, protected cash or the actual missing BOM.
        for batch in range(8):
            missing = maxi(0,int(inputs[raw])-warehouse.available_quantity(state,item))
            var available := int(state.sect.economy_a_market_stock.get(str(item),0))
            var quantity := mini(missing,mini(available,economy.market_buy_remaining(state)))
            quantity = mini(quantity,maxi(1,int(state.sect.economy_a_policy.get("market_max_per_buy",5))))
            if quantity <= 0:
                if batch == 0:
                    print("R24_EARNED_WORKSHOP_SUPPLY_BLOCK "+JSON.stringify({"tick":state.tick,"item":str(item),"missing":missing,"npc_stock":available,"buy_remaining":economy.market_buy_remaining(state),"no_grant":true}))
                break
            var bought := economy.buy_from_npc_v1(state,item,quantity,"%s:%d:%s:%d"%[tag,state.tick,str(item),batch])
            print("R24_EARNED_WORKSHOP_INPUT "+JSON.stringify({"tick":state.tick,"item":str(item),"missing":missing,"reply":bought}))
            if not bool(bought.get("ok",false)) or bool(bought.get("already_settled",false)):
                break

# Simulate the one explicit player weapon choice which production AI is
# deliberately forbidden to make. Only issue an existing earned item to
# an eligible dedicated Hunter's empty unlocked slot; never spawn equipment.
func _try_earned_hunter_weapon() -> void:
    var organization := OrganizationSystem.new()
    var equipment := EquipmentSystem.new()
    var ids: Array = state.disciples.keys()
    ids.sort()
    var items: Array = state.sect.equipment_items.keys()
    items.sort()
    for actor_id in ids:
        var hunter: DiscipleState = state.disciples[actor_id]
        if organization.combat_role_for_disciple(state,hunter.id) != OrganizationSystem.ROLE_HUNTER or not R24EarnedGear.worker_available_for_mentoring(state,hunter) or bool(hunter.locked_equipment_slots.get("weapon",false)) or not str(hunter.equipped_items.get("weapon","")).is_empty() or not hunter.direct_command.is_empty():
            continue
        for raw_item_id in items:
            var item: Dictionary = state.sect.equipment_items[raw_item_id]
            if str(item.get("slot","")) != "weapon" or str(item.get("location","")) != "storage" or not bool(item.get("r24_earned",false)) or not str(item.get("r24_source_kind","")) in ["craft","loot"] or str(item.get("r24_source_receipt","")).is_empty() or not R24EarnedGear.can_equip(hunter,item):
                continue
            if equipment.manual_equip(state,hunter.id,StringName(str(raw_item_id)),false):
                print("R24_EARNED_PLAYER_WEAPON_ISSUE "+JSON.stringify({"tick":state.tick,"hunter":str(hunter.id),"item":str(raw_item_id),"source":str(item["r24_source_receipt"])}))
                return

func _try_earned_workshop() -> void:
    next_workshop_tick = -1
    if not R24EarnedGear.enabled(state):
        return
    var snapshot := _snapshot()
    var counts: Dictionary = snapshot.get("labor_jobs_by_profession",{})
    if int(counts.get("forging",0)) > 0 and int(counts.get("talisman",0)) > 0:
        return
    var buildings := BuildingSystem.new()
    var workforce := WorkforceSystem.new()
    var organization := OrganizationSystem.new()
    var site := buildings.primary_building(state,BuildingSystem.TYPE_R24_FORGE)
    var worker_id: StringName = &""
    var ids: Array = state.disciples.keys()
    ids.sort()
    # Respect the existing specialist even if currently occupied. This QA
    # player must not consume a free formation apprentice to bypass a wait.
    var staffed := false
    for id in ids:
        var worker: DiscipleState = state.disciples[id]
        if worker.work_group_id != &"forge_hall" or worker.id == selected or organization.combat_role_for_disciple(state,worker.id) != &"":
            continue
        staffed = true
        if DiscipleTrainingPolicyV2.current_policy(worker) != DiscipleTrainingPolicyV2.POLICY_BALANCED or not R24EarnedGear._available(state,worker) or workforce.command_kind(worker) != &"":
            continue
        worker_id = worker.id
        break
    if worker_id == &"" and staffed:
        return
    if worker_id == &"":
        for id in ids:
            var worker: DiscipleState = state.disciples[id]
            if worker.id == selected or organization.combat_role_for_disciple(state,worker.id) != &"" or DiscipleTrainingPolicyV2.current_policy(worker) != DiscipleTrainingPolicyV2.POLICY_BALANCED:
                continue
            if worker.work_group_id != &"" or worker.worksite_building_id != &"" or not R24EarnedGear._available(state,worker) or workforce.command_kind(worker) != &"":
                continue
            if str(worker.v63_combat_branch_id) in ["tu_linh_tran","phong_toa_tran","sat_phat_tran"] or int(worker.work_preferences.get("formation",0)) > 0:
                continue
            worker_id = worker.id
            break
    if worker_id == &"":
        # Never recruit another worker while the workshop already has a
        # non-logistics member, even if that member is temporarily busy.
        for worker in state.disciples.values():
            if worker.work_group_id == &"forge_hall" and worker.id != selected and organization.combat_role_for_disciple(state,worker.id) == &"":
                return
        if state.disciples.size() >= state.sect.disciple_capacity:
            print("R24_EARNED_WORKSHOP_BLOCK "+JSON.stringify({"tick":state.tick,"reason":"roster_capacity_full","capacity":state.sect.disciple_capacity}))
            return
        var candidates: Array = state.recruitment_candidates.keys()
        candidates.sort()
        if candidates.is_empty():
            print("R24_EARNED_WORKSHOP_BLOCK "+JSON.stringify({"tick":state.tick,"reason":"no_real_candidate"}))
            return
        var candidate_id := StringName(str(candidates[0]))
        var recruited := RecruitmentSystem.new().accept_candidate(state,candidate_id)
        if not bool(recruited.get("ok",false)) or not state.disciples.has(candidate_id):
            print("R24_EARNED_WORKSHOP_BLOCK "+JSON.stringify(recruited))
            return
        worker_id = candidate_id
        print("R24_EARNED_WORKSHOP_RECRUIT "+str(worker_id))
    if not workforce.assign_group(state,worker_id,&"forge_hall"):
        return
    if site == null:
        var built := R24EarnedGear.start_build(state,worker_id)
        _remember_workshop_finish(built)
        print("R24_EARNED_WORKSHOP_BUILD "+JSON.stringify(built))
        return
    if site.status != BuildingSystem.STATUS_ACTIVE or not workforce.assign_worksite(state,worker_id,site.id):
        return
    if not buildings.active_worker_ids(state,site).has(worker_id):
        print("R24_EARNED_WORKSHOP_BLOCK "+JSON.stringify({"tick":state.tick,"reason":"forge_slot_occupied","worker":str(worker_id),"active_workers":buildings.active_worker_ids(state,site)}))
        return
    var worker: DiscipleState = state.disciples[worker_id]
    var data := site.production_state
    var reply: Dictionary = {}
    if int(counts.get("forging",0)) == 0:
        # Preserve a paid cloak research investment if the earlier run
        # already admitted/completed it. Otherwise buy no unnecessary rare
        # ingredients: the ordinary first sword consumes only ore and wood.
        var template := "design.gear.r01.cloak" if data.get("blueprints",{}).has("design.gear.r01.cloak") else "design.gear.r01.weapon"
        var kind := "craft" if data.get("learned",{}).get(str(worker_id),{}).has(template) else ("learn" if data.get("blueprints",{}).has(template) else "research")
        if template == "design.gear.r01.cloak" and kind == "craft":
            var shortage := maxi(0,2-WarehouseSystem.new().available_quantity(state,&"tinh_lang_bi"))
            if shortage > 0:
                var purchased := EconomySystem.new().buy_from_npc_v1(state,&"tinh_lang_bi",shortage,"qa-forge-leather:%d"%state.tick)
                print("R24_EARNED_WORKSHOP_INPUT "+JSON.stringify(purchased))
        reply = R24EarnedGear.start_order(state,worker_id,template,kind)
    else:
        # Explicit player profession preference now exists before the
        # facility gate, so the live demand planner can act autonomously.
        if not worker.work_preferences.has("talisman"):
            workforce.set_work_preference(state,worker_id,WorkforceSystem.PROF_TALISMAN,3)
        var variant := "design.phu.02.r01"
        if data.get("talisman_blueprints",{}).has("design.phu.01.r01"):
            variant = "design.phu.01.r01"
        var row: Dictionary = R24EarnedGear.talisman_catalogue().get(variant,{})
        if row.is_empty():
            print("R24_EARNED_WORKSHOP_BLOCK "+JSON.stringify({"reason":"talisman_catalogue_unavailable","variant":variant}))
            return
        if site.level < int(row["facility"]):
            # The existing minimum Lv20 is real, not an admission bug.
            # Pay every level and wait for the canonical queue. Raise the
            # governing Hall only when the authored next forge plan requires it.
            var plan: Dictionary = R24EarnedGear.catalogue().get("forge_upgrades",{}).get(str(site.level),{})
            var hall := buildings.primary_building(state,BuildingSystem.TYPE_MAIN_HALL)
            if hall != null and not plan.is_empty() and hall.level < int(plan["hall_min"]):
                if hall.status == BuildingSystem.STATUS_ACTIVE:
                    reply = buildings.start_upgrade(state,hall.id,"qa-workshop-hall:%d"%hall.level)
            else:
                if not plan.is_empty() and EconomySystem.new().r11_can_invest(state,int(plan["fee"])):
                    _try_paid_workshop_inputs(plan.get("bom",{}),"qa-forge-upgrade-input")
                reply = R24EarnedGear.start_upgrade(state,worker_id)
            _remember_workshop_finish(reply)
            var missing: Dictionary = {}
            for raw in plan.get("bom",{}):
                var shortage := maxi(0,int(plan["bom"][raw])-WarehouseSystem.new().available_quantity(state,StringName(str(raw))))
                if shortage > 0:
                    missing[str(raw)] = shortage
            print("R24_EARNED_WORKSHOP_UPGRADE "+JSON.stringify({"tick":state.tick,"forge_level":site.level,"reply":reply,
                "capital":EconomySystem.new().r11_capital_budget(state),"missing_inputs":missing,"required_fee":int(plan.get("fee",0))}))
            return
        var kind := "talisman_craft" if data.get("talisman_learned",{}).get(str(worker_id),{}).has(variant) else ("talisman_learn" if data.get("talisman_blueprints",{}).has(variant) else "talisman_research")
        if kind == "talisman_research":
            _try_paid_workshop_inputs(row.get("research_inputs",{}),"qa-talisman-research-input")
        elif kind == "talisman_craft":
            _try_paid_workshop_inputs(row.get("inputs",{}),"qa-talisman-craft-input")
        reply = R24EarnedGear.start_talisman_order(state,worker_id,kind,variant)
    _remember_workshop_finish(reply)
    print("R24_EARNED_WORKSHOP_ORDER "+JSON.stringify({"tick":state.tick,"worker":str(worker.id),"reply":reply}))

# Poll the real admitted deadline rather than waiting a full QA hour after
# short workshop orders. No change to production timers or the game clock.
func _remember_workshop_finish(reply: Dictionary) -> void:
    if bool(reply.get("ok",false)):
        var finish := int(reply.get("finish_tick",-1))
        if finish > state.tick:
            next_workshop_tick = finish

# Existing paid study route only. A qualified natural teacher may first need
# to learn an actually offered skill; no direct skill or profession grants.
# Protect the journey actor, work occupations and combat roles.
func _try_earned_formation() -> void:
    if state.tick < formation_review_tick:
        return
    formation_review_tick = state.tick+60
    var snapshot := _snapshot()
    if int(snapshot.get("labor_jobs_by_profession",{}).get("formation",0)) > 0:
        return
    var learning := V63LearningSystem.new()
    var workforce := WorkforceSystem.new()
    var organization := OrganizationSystem.new()
    var ids: Array = state.disciples.keys()
    ids.sort()
    var routes: Array = V63LearningSystem.r24_skill_routes().keys()
    routes.sort()
    # The prior Save has zero selected formation branches. Simulate the
    # real player's one-time school choice only for a ready uncommitted
    # disciple; never rewrite a chosen branch, skill or profession level.
    var formation_branch := "tu_linh_tran"
    var formation_members := 0
    for id in ids:
        var member: DiscipleState = state.disciples[id]
        if str(member.v63_combat_branch_id) == formation_branch and member.id != selected \
                and organization.combat_role_for_disciple(state,member.id) == &"":
            formation_members += 1
    if formation_members < 2:
        for id in ids:
            var member: DiscipleState = state.disciples[id]
            if member.id == selected or organization.combat_role_for_disciple(state,member.id) != &"" \
                    or member.v63_combat_branch_id != &"" or not R24EarnedGear.worker_available_for_mentoring(state,member) \
                    or workforce.command_kind(member) != &"" or (member.work_preferences.has("formation") and int(member.work_preferences["formation"]) <= 0):
                continue
            var admitted := SectASCharCandidateBridgeV1.assign_branch(state,member,formation_branch)
            print("R24_EARNED_FORMATION_BRANCH "+JSON.stringify({"tick":state.tick,"member":str(member.id),"reply":admitted}))
            if bool(admitted.get("ok",false)):
                workforce.set_work_preference(state,member.id,WorkforceSystem.PROF_FORMATION,3)
                formation_members += 1
                if formation_members >= 2:
                    break
    var overrides := V63FeatureGates.persisted_preview_overrides(state)
    var branch_counts: Dictionary = {}
    var rejection_counts: Dictionary = {}
    var candidates_by_skill: Dictionary = {}
    for id in ids:
        var learner: DiscipleState = state.disciples[id]
        if learner.id == selected or organization.combat_role_for_disciple(state,learner.id) != &"":
            continue
        var branch := str(learner.v63_combat_branch_id)
        if branch not in ["tu_linh_tran","phong_toa_tran","sat_phat_tran"]:
            continue
        branch_counts[branch] = int(branch_counts.get(branch,0))+1
        if workforce.command_kind(learner) != &"" or not R24EarnedGear.worker_available_for_mentoring(state,learner):
            continue
        if learner.work_preferences.has("formation") and int(learner.work_preferences["formation"]) <= 0:
            continue
        for raw in routes:
            var key := str(raw)
            if not key.begins_with("tmb.skill.formation."+branch+".") or learner.v63_learned_skill_nodes.has(key):
                continue
            var check := learning.can_start_study(state,learner,StringName(key),overrides)
            if not bool(check.get("ok",false)):
                var reason := str(check.get("reason","unknown"))
                rejection_counts[reason] = int(rejection_counts.get(reason,0))+1
                continue
            if int(check.get("cost",{}).get("spirit_stones",0)) < 2:
                continue
            var mentor_id := V63LearningSystem.formation_mentor_for(state,learner,key,false)
            if mentor_id != &"" and mentor_id != selected:
                var mentor: DiscipleState = state.disciples[mentor_id]
                if organization.combat_role_for_disciple(state,mentor_id) == &"" and workforce.command_kind(mentor) == &"" and (not mentor.work_preferences.has("formation") or int(mentor.work_preferences["formation"]) > 0):
                    var result := learning.start_study(state,learner,StringName(key),"qa-formation:%d:%s"%[state.tick,str(learner.id)],overrides,mentor_id)
                    print("R24_EARNED_FORMATION_ORDER "+JSON.stringify({"tick":state.tick,"learner":str(learner.id),"mentor":str(mentor_id),"skill":key,"reply":result}))
                    if bool(result.get("ok",false)):
                        return
            var eligible: Array = candidates_by_skill.get(key,[])
            eligible.append(learner.id)
            candidates_by_skill[key] = eligible
    # Establish a teacher only when a second real, affordable learner can
    # use that exact skill, and nobody in the roster already owns it.
    for key in candidates_by_skill:
        var eligible: Array = candidates_by_skill[key]
        if eligible.size() < 2:
            continue
        var has_teacher := false
        for member in state.disciples.values():
            if member.v63_learned_skill_nodes.has(str(key)):
                has_teacher = true
                break
        if has_teacher:
            continue
        var teacher: DiscipleState = state.disciples[eligible[0]]
        var result := learning.start_study(state,teacher,StringName(key),"qa-formation-first:%d:%s"%[state.tick,str(teacher.id)],overrides)
        print("R24_EARNED_FORMATION_FIRST_STUDY "+JSON.stringify({"tick":state.tick,"teacher":str(teacher.id),"skill":str(key),"reply":result}))
        if bool(result.get("ok",false)):
            return
    print("R24_EARNED_FORMATION_BLOCK "+JSON.stringify({"tick":state.tick,"formation_branches":branch_counts,"study_rejections":rejection_counts,"eligible_skills":candidates_by_skill.size(),"reason":"no_admitted_paid_pair"}))

func _try_capital_recovery() -> void:
    if state.sect.spirit_stones > 0:
        return
    var origin := Eco01OriginVein.new()
    var status := origin.snapshot(state)
    var reason := ""
    if not bool(status.get("ok",false)):
        reason = str(status.get("reason","origin_unavailable"))
    elif bool(status.get("busy",false)):
        reason = "in_flight"
    elif not bool(status.get("ready",false)):
        reason = "cooldown"
    else:
        var workers := origin.eligible_workers(state)
        reason = "no_available_non_cultivator"
        for worker_id in workers:
            if worker_id == selected:
                continue
            var started := origin.start(state,worker_id)
            if bool(started.get("ok",false)):
                recovery_actions += 1
                reason = "real_hall_work_started"
                print("R24_EARNED_CAPITAL_JOB "+JSON.stringify(started))
                break
            reason = str(started.get("reason","origin_start_rejected"))
    if reason != recovery_status:
        recovery_status = reason
        print("R24_EARNED_CAPITAL_STATUS "+JSON.stringify({
            "tick":state.tick,"reason":reason,"origin":status
        }))

func _write_checkpoint() -> bool:
    var sha := FileAccess.get_sha256(SAVE_PATH)
    var artifact_name := OS.get_environment("R24_EARNED_OUTPUT_ARTIFACT")
    if sha.is_empty() or lineage_root.is_empty() or artifact_name.is_empty():
        _abort("checkpoint_provenance_missing")
        return false
    var file := FileAccess.open(CHECKPOINT_PATH,FileAccess.WRITE)
    if file == null:
        _abort("checkpoint_sidecar_open_failed")
        return false
    file.store_string(JSON.stringify({
        "schema":1,"root_run":lineage_root,
        "run_id":OS.get_environment("GITHUB_RUN_ID"),
        "source_sha":OS.get_environment("GITHUB_SHA"),
        "artifact_name":artifact_name,
        "source_run":OS.get_environment("R24_EARNED_SOURCE_RUN_ID"),
        "source_artifact":OS.get_environment("R24_EARNED_SOURCE_ARTIFACT"),
        "save_sha256":sha,"actor":str(selected),"tick":state.tick,
        "wall_unix":state.runtime_last_wall_unix,
        "milestones":milestones,"gate_attempt":gate_attempt,
        "gates_passed":gates_passed,"gates_failed":gates_failed,
        "gate_block_reason":gate_block_reason,
        "gate_block_started_tick":gate_block_started_tick,
        "cold_reloads":cold_reloads,"snapshot":_snapshot()
    }))
    file.close()
    print("R24_EARNED_CHECKPOINT "+JSON.stringify({
        "root_run":lineage_root,"save_sha256":sha,"tick":state.tick,
        "artifact_name":artifact_name
    }))
    return true

func _run() -> void:
    if not SAVE_PATH.begins_with("user://qa_r24_earned_late_game_"):
        _abort("qa_namespace_invalid")
        return
    resumed = OS.get_environment("R24_EARNED_RESUME") == "1"
    var baseline: Dictionary
    var wall_start := Time.get_ticks_msec()
    var sim_wall := START_WALL
    if resumed:
        if not _resume_existing():
            return
        baseline = _snapshot()
        samples.append(baseline)
        sim_wall = state.runtime_last_wall_unix
        wall_start = Time.get_ticks_msec()
    else:
        lineage_root = OS.get_environment("GITHUB_RUN_ID")
        if FileAccess.file_exists(CHECKPOINT_PATH):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(CHECKPOINT_PATH))
        _clean()
        runtime = LiveGameRuntimeV2.new()
        var started := runtime.start(SAVE_PATH,START_WALL,SEED)
        if not bool(started.get("ok",false)) or not bool(started.get("created",false)):
            _abort("new_game_failed",started)
            return
        state = runtime.state()
        if state.disciples.size() != 6 or not state.sect.v2_training_enabled:
            _abort("authentic_new_game_contract_failed",{"roster":state.disciples.size()})
            return

        # Player-valid policy command; no direct XP, wallet, inventory or stats edits.
        var best_aptitude := -1.0
        for raw_id in state.disciples.keys():
            var actor: DiscipleState = state.disciples[raw_id]
            if DiscipleRealmProgressV2.progression_ready(actor) and actor.aptitude > best_aptitude:
                best_aptitude = actor.aptitude
                selected = actor.id
        if selected == &"":
            _abort("no_authentic_v2_founder")
            return
        var policy := DiscipleTrainingPolicyV2.set_policy(
            state,selected,DiscipleTrainingPolicyV2.POLICY_CULTIVATION
        )
        if not bool(policy.get("ok",false)):
            _abort("player_training_policy_rejected",policy)
            return

        if not _enable_earned_farm_and_pills():
            return
        baseline = _snapshot()
        samples.append(baseline)
        print("R24_EARNED_START "+JSON.stringify(baseline))
        wall_start = Time.get_ticks_msec()
        var hunter_id := _recruit_real_hunter()
        if error_seen:
            return
        sim_wall = START_WALL + state.tick*60
        hunt_evidence = _autonomous_hunt(hunter_id,sim_wall)
        sim_wall = int(hunt_evidence.get("end_wall",sim_wall))
        print("R24_EARNED_NATURAL_HUNT "+JSON.stringify(hunt_evidence))
        if not bool(hunt_evidence.get("ok",false)):
            _abort("earned_hunt_blocker",hunt_evidence)
            return
    var simulated := 0
    var status := "TIMEBOX_NO_UNEARNED_REALM"
    var last_cold_tick := 0
    var autonomous_cycles: Array = []
    var autonomous_attempts := 0
    # CI225 already proved two trips on this lineage. Spend this run on the
    # next actual trip and missing professions instead of repeating all three.
    var playtest_first := resumed and OS.get_environment("R24_PLAYTEST_FIRST") == "1"
    var pve_closure := playtest_first and OS.get_environment("R24_PVE_CLOSURE") == "1"
    var trip_target := (3 if pve_closure else 1) if playtest_first else maxi(2,3-int(baseline.get("pve_auto_settlements",0)))
    # The CI311 lineage already has 24 terminal trips. For this explicit R2
    # scope, retain one ordinary observation instead of repeating two costly
    # combat probes. Runtime admissions, natural jobs and gate calls stay live.
    var breakthrough_first := resumed and not playtest_first and OS.get_environment("R24_FIRST_BREAKTHROUGH") == "1"
    if breakthrough_first:
        trip_target = 1
    if resumed and not state.sect.v63_learning_opt_in:
        if not V63FeatureGates.apply_player_preview_choice(state,true,true):
            _abort("player_transmission_choice_blocked")
            return
        runtime.owner.scheduler.v63_preview_overrides = V63FeatureGates.persisted_preview_overrides(state)
        print("R24_EARNED_TRANSMISSION "+JSON.stringify({"tick":state.tick,"explicit_player_choice":true,"enabled":state.sect.v63_learning_opt_in}))
    if resumed and state.sect.equipment_policy != EquipmentSystem.POLICY_COMBAT:
        if not EquipmentSystem.new().set_policy(state,EquipmentSystem.POLICY_COMBAT):
            _abort("player_combat_equipment_policy_blocked")
            return
        print("R24_EARNED_COMBAT_POLICY "+str(state.sect.equipment_policy))
    if resumed and WorkforceSystem.pve_priority_share(state) <= 0:
        var priority := EconomySystem.new().configure_v1(state,"pve_hunt_share",50)
        if not bool(priority.get("ok",false)):
            _abort("player_pve_priority_rejected",priority)
            return
        print("R24_EARNED_PRIORITY_POLICY "+JSON.stringify({"tick":state.tick,"share":50,"target":WorkforceSystem.pve_priority_target(state),"player_choice":true}))
    # Extended bounded observation, no economy coaching or grants.
    var budget := (RESUME_WALL_BUDGET_MS if pve_closure else 300000) if playtest_first else (RESUME_WALL_BUDGET_MS if resumed else WALL_BUDGET_MS)
    var limit := (45 if pve_closure else 15) if playtest_first else MAX_SIM_MINUTES
    if breakthrough_first:
        # More real runtime time within the existing 35-minute CI job.
        # This changes the probe wall budget only, never the game clock.
        budget = 1080000
    if playtest_first:
        status = "PVE_CLOSURE_BOUNDED" if pve_closure else "PLAYTEST_SMOKE_BOUNDED"
    var last_trip_wall_ms := 0
    while simulated < limit and Time.get_ticks_msec()-wall_start < budget:
        # Short uncoached player-state smoke. No forced economic progression.
        if not playtest_first:
            _try_capital_recovery()
            _try_earned_dispatch()
            _try_earned_hunter_weapon()
            _try_earned_workshop()
            _try_earned_formation()
            if resumed:
                _try_earned_priority_spare()
        var minutes := mini(CHUNK_MINUTES,limit-simulated)
        # CI230 completed a real trip, then an unbounded 60-minute poll
        # consumed the remaining job deadline before artifact upload.
        # Keep every continuation poll bounded, including after a hunt.
        # Same elapsed clock, unchanged admissions and settlement assertions.
        if resumed:
            minutes = mini(minutes,5)
        if next_workshop_tick > state.tick:
            minutes = mini(minutes,next_workshop_tick-state.tick)
        sim_wall += minutes * 60
        var advanced := runtime.poll(sim_wall,minutes)
        if not bool(advanced.get("ok",false)):
            _abort("canonical_runtime_poll_failed",advanced)
            return
        if int(advanced.get("steps_run",0)) != minutes:
            status = "CLOCK_BACKLOG_OR_BATTLE_BARRIER"
            print("R24_EARNED_CLOCK_BLOCK "+JSON.stringify(advanced))
            break
        simulated += minutes
        var remaining_wall_ms := budget-int(Time.get_ticks_msec()-wall_start)
        var trip_headroom := FIRST_TRIP_WALL_RESERVE_MS if autonomous_cycles.is_empty() else last_trip_wall_ms+20000
        if resumed and autonomous_cycles.size() < trip_target and remaining_wall_ms > trip_headroom:
            autonomous_attempts += 1
            if not playtest_first:
                _try_earned_hunter_intent()
            var trip_started_ms := Time.get_ticks_msec()
            var cycle := _earned_autonomous_cycle(sim_wall)
            last_trip_wall_ms = int(Time.get_ticks_msec()-trip_started_ms)
            print("R24_EARNED_AUTONOMOUS_CYCLE "+JSON.stringify(cycle))
            if not bool(cycle.get("ok",false)):
                _abort("earned_autonomous_cycle_failed",cycle)
                return
            sim_wall = int(cycle.get("end_wall",sim_wall))
            simulated += int(cycle.get("ticks",0))
            if str(cycle.get("action","")) == "terminal":
                autonomous_cycles.append(cycle)
                # A completed expedition must survive a fresh runtime, not
                # just a snapshot held by the same in-memory session.
                if not _cold_reopen(sim_wall):
                    return
                last_cold_tick = simulated
            hunt_evidence = {"attempts":autonomous_attempts,
                "completed_cycles":autonomous_cycles.duplicate(true),
                "last_review":cycle,"three_cycle_target_met":int(_snapshot()["pve_auto_settlements"]) >= 3,
                "multi_hunter_target_met":int(_snapshot()["pve_auto_largest_batch"]) >= 2}

        var p: Dictionary = state.disciples[selected].v2_realm_progress["cultivation"]
        for target in [11,21,30]:
            if int(p["realm"]) >= target and not milestones.has(target):
                milestones.append(target)
                print("R24_EARNED_MILESTONE "+JSON.stringify({
                    "target":target,"evidence":_snapshot(),"no_grant":true
                }))
        if int(p["realm"]) == 30:
            status = "REALM_30_CULTIVATION_REACHED"
            break
        if not playtest_first and not _probe_gate():
            if error_seen:
                return
            status = "VERIFIED_GATE_BLOCKER"
            break

        if simulated % 1440 == 0:
            var snap := _snapshot()
            samples.append(snap)
            print("R24_EARNED_DAY "+JSON.stringify(snap))
        if simulated-last_cold_tick >= 720:
            if not _cold_reopen(sim_wall):
                return
            last_cold_tick = simulated

    if not _cold_reopen(sim_wall):
        return
    var final_state := _snapshot()
    var errors := state.validate_invariants()
    if not errors.is_empty():
        _abort("canonical_state_invariants_failed",errors)
        return
    if float(final_state["cultivation_cumulative_earned"]) <= 0.0:
        _abort("no_earned_cultivation_xp_from_real_clock",final_state)
        return
    if int(final_state["tick"]) <= int(baseline["tick"]):
        _abort("clock_never_advanced",final_state)
        return
    if not _write_checkpoint():
        return
    # Read-only closure evidence in the existing one-Save result, not a
    # second fixture or an extra run. A bounded probe can legitimately pass
    # below the previously observed failure tick; do not call that closure.
    var continuation_source := OS.get_environment("R24_EARNED_SOURCE_RUN_ID")
    var continuity: Dictionary = {"source_run":continuation_source,
        "initial_tick":int(baseline["tick"]),"final_cold_loaded_tick":int(final_state["tick"]),
        "cold_reloads":cold_reloads,"state_invariants_ok":true}
    if resumed and continuation_source == "47676755338":
        continuity["prior_ci275_failure_tick"] = 5517
        continuity["crossed_prior_failure_tick"] = int(baseline["tick"]) == 5485 and int(final_state["tick"]) > 5517
    var deltas: Dictionary = {}
    for key in ["production_batches","pve_auto_kills","pve_auto_settlements","paid_enhancement_completed","formation_mentor_paid","all_quality_heal_stock","all_quality_tuvi_stock","treasury","roster","cultivation_cumulative_earned","body_cumulative_earned"]:
        deltas[key] = float(final_state.get(key,0))-float(baseline.get(key,0))
    var lifecycle_delta: Dictionary = {}
    for stage in final_state.get("talisman_lifecycle",{}):
        lifecycle_delta[stage] = int(final_state["talisman_lifecycle"][stage])-int(baseline.get("talisman_lifecycle",{}).get(stage,0))
    var profession_deltas: Dictionary = {}
    var prior_jobs: Dictionary = baseline.get("labor_jobs_by_profession",{})
    var final_jobs: Dictionary = final_state.get("labor_jobs_by_profession",{})
    for profession in WorkforceSystem.VALID_PROFESSIONS:
        var key := str(profession)
        profession_deltas[key] = int(final_jobs.get(key,0))-int(prior_jobs.get(key,0))
    print("R24_EARNED_ONE_SAVE_PROBE_PASS "+JSON.stringify({
        "continuity":continuity,"earned_deltas":deltas,"profession_job_deltas":profession_deltas,
        "talisman_lifecycle_delta":lifecycle_delta,
        "body_paid_minute_delta":int(final_state["body_paid_training_minutes"])-int(baseline["body_paid_training_minutes"]),
        "body_gate_delta":int(final_state["body_gate_receipts"])-int(baseline["body_gate_receipts"]),
        "status":status,
        "resumed":resumed,"root_run":lineage_root,
        "recovery_actions":recovery_actions,"recovery_status":recovery_status,
        "source_authority": "checked_out_github_commit",
        "save_path":SAVE_PATH,
        "elapsed_wall_ms":Time.get_ticks_msec()-wall_start,
        "simulated_minutes":simulated,
        "cold_reloads":cold_reloads,
        "milestones":milestones,
        "gate_block_reason":gate_block_reason,
        "initial":baseline,
        "last":final_state,
        "samples":samples,
        "pill_farm_policy":pill_policy_evidence,
        "natural_hunt":hunt_evidence,
        "no_exp_grant":true,
        "no_resource_or_stone_grant":true,
        "no_stat_spoofing":true
    }))
    # Retain the genuine QA Save for GitHub artifact inspection / continuation.
    quit(0)
