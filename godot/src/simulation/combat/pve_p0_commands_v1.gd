class_name PveP0CommandsV1
extends RefCounted

# Canonical command bridge for the future P3.2 integration writer.
# UI never alters its renderer's battle snapshot directly. One runtime owner,
# one SaveService authority; every successful command returns save_required.
# Caller MUST complete a canonical SaveService barrier: async + await on
# threaded platforms, or the synchronous runtime save on the single-thread Web export.

const ROLES := ["frontline","ranged","mage","healer"]
const AUTO_HUNT_PREFIX := "pve:auto_hunter:"
# Use the existing natural opening probe envelope, not a new combat clock.
const AUTO_HUNT_TRIP_SECONDS := float(EconomySystem.PVE_ORDINARY_TRIP_SECONDS)
const AUTO_HUNT_RECOVERED_HP := 0.72

static func build_members(state: SimulationState, selected_ids: Array,
        roles: Dictionary = {}, voluntary_parties: Dictionary = {}) -> Dictionary:
    # Never auto-create a six-member team. Unknown/duplicate/injured/busy
    # disciples fail closed before the game attempts to begin a hunt.
    if state == null or selected_ids.is_empty() \
            or selected_ids.size() > MapBattleV2.MAX_DISCIPLES:
        return {"ok":false,"reason":"p0_invalid_selected_hunter_count"}
    var seen: Dictionary = {}
    var members: Array = []
    for index in range(selected_ids.size()):
        var id := str(selected_ids[index])
        if id.is_empty() or seen.has(id) or not state.disciples.has(StringName(id)):
            return {"ok":false,"reason":"p0_unknown_or_duplicate_hunter"}
        seen[id] = true
        var member: DiscipleState = state.disciples[StringName(id)]
        if not DiscipleRealmProgressV2.progression_ready(member):
            return {"ok":false,"reason":"p0_member_not_v2"}
        if member.hp <= 0.0 or member.injury_level != 0 \
                or member.region_id != &"sect" \
                or not [&"IDLE",&"EVALUATE",&"HOLD"].has(member.current_action) \
                or not member.active_pve_encounter_id.is_empty() \
                or member.active_job_id != &"" \
                or not member.v63_study_job.is_empty() \
                or Eco01OriginVein.owns_worker(member) \
                or PveInjuryTreatmentV1.treatment_in_progress(state,member) \
                or R24EarnedGear.worker_busy(state,member.id) \
                or not member.work_cycle_state.is_empty() \
                or not member.work_progress.is_empty():
            # Assignment alone is not a timed occupation. Keep the assignment
            # for the return to Sect; actual job/plot/study locks still reject.
            return {"ok":false,"reason":"p0_member_busy_injured_or_outside_sect"}
        var buildings := BuildingSystem.new()
        if buildings.disciple_has_active_spirit_plot(state,member.id) \
                or buildings.disciple_has_active_timed_recipe(state,member.id) \
                or not buildings.active_resource_timer_for_worker(state,member.id).is_empty() \
                or DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,member):
            return {"ok":false,"reason":"p0_member_has_reserved_occupation"}
        var chosen_role := str(roles.get(id,"frontline"))
        var group_id := str(voluntary_parties.get(id,"solo:"+id))
        if not ROLES.has(chosen_role) or group_id.is_empty():
            return {"ok":false,"reason":"p0_invalid_role_or_group"}
        var profile := DiscipleRealmProgressV2.current(member)
        var cultivation: Dictionary = profile["cultivation"]
        var body: Dictionary = profile["body"]
        members.append({
            "disciple_id":id,"party_id":group_id,"role":chosen_role,
            # begin_multicamp() replaces these finite-arena preflight
            # positions with REAL Source A topology (up to 30 unique cells).
            "position":Vector2(8.0+float(index%6)*0.55,
                8.7+float(int(index/6))*0.55),
            "realm":int(cultivation["realm"]),"floor":int(cultivation["floor"]),
            "body_realm":int(body["realm"]),"body_floor":int(body["floor"])
        })
    var counts: Dictionary = {}
    for raw in members:
        var party_id := str(raw["party_id"])
        counts[party_id] = int(counts.get(party_id,0))+1
        if int(counts[party_id]) > 6:
            return {"ok":false,"reason":"p0_voluntary_team_max_six"}
    return {"ok":true,"members":members,"solo_default":voluntary_parties.is_empty()}

static func deploy(owner: SimulationRuntimeOwnerV2, encounter_id: String,
        seed: int,selected_ids: Array, source_a_options: Dictionary,
        roles: Dictionary = {}, voluntary_parties: Dictionary = {}) -> Dictionary:
    if owner == null or owner.state == null or owner.durable_path.is_empty():
        return {"ok":false,"reason":"p0_requires_durable_new_game"}
    if not bool(source_a_options.get("ok",false)):
        return {"ok":false,"reason":"p0_requires_real_source_a_view"}
    var formed := build_members(owner.state,selected_ids,roles,voluntary_parties)
    if not bool(formed.get("ok",false)):
        return formed
    # The caller must supply topology extracted from the real Source A view.
    # Do not inject fake nav, teleport people or bypass birth/workforce checks.
    var options := source_a_options.duplicate(false)
    options["p0_distributed_world"] = true
    var session := HuntingPveRunV2.new()
    var launched := session.begin_multicamp(
        owner,encounter_id,seed,formed["members"],
        PveOpenWorldTopologyV1.slots_for_navigation(options.get("navigation",{})),options)
    if not bool(launched.get("ok",false)):
        return launched
    launched["p0_distributed_world"] = true
    launched["voluntary_party_count"] = (
        (formed["members"] as Array).size() if bool(formed["solo_default"]) \
        else _distinct_party_count(formed["members"]))
    return launched

static func _distinct_party_count(members: Array) -> int:
    var groups: Dictionary = {}
    for raw in members:
        groups[str(raw.get("party_id",""))] = true
    return groups.size()

static func _active(owner: SimulationRuntimeOwnerV2) -> Dictionary:
    if owner == null or owner.state == null or owner.durable_path.is_empty() \
            or owner.b3_write_blocked or owner.runtime_write_blocked:
        return {"ok":false,"reason":"p0_runtime_save_retry_required"}
    var encounter := HuntingPveRunV2.active_multicamp_id(owner.state)
    if encounter.is_empty():
        return {"ok":false,"reason":"p0_no_active_hunt"}
    var session := owner.get_active_multicamp_session(encounter)
    if session == null:
        var overrides := owner.scheduler.v63_preview_overrides \
            if owner.scheduler != null else {}
        var restored := HuntingPveRunV2.resume_active(
            owner.state,encounter,overrides)
        if not bool(restored.get("ok",false)):
            return restored
        session = restored["session"]
        if not owner.cache_active_multicamp_session(session):
            return {"ok":false,"reason":"p0_failed_to_cache_restored_world"}
    if not PveDistributedWorldV1.enabled(session.camp_population):
        return {"ok":false,"reason":"p0_non_distributed_legacy_world"}
    return {"ok":true,"session":session}

static func _strict_selected(battle: MapBattleV2, ids: Array) -> Dictionary:
    if ids.is_empty() or ids.size() > MapBattleV2.MAX_DISCIPLES:
        return {"ok":false,"reason":"p0_no_selected_hunters"}
    var seen: Dictionary = {}
    var ordered: Array[String] = []
    for value in ids:
        var id := str(value)
        var actor: Dictionary = battle.actors.get(id,{})
        if id.is_empty() or seen.has(id) or actor.is_empty() \
                or str(actor.get("side","")) != "disciple" \
                or float(actor.get("hp",0.0)) <= 0.0:
            return {"ok":false,"reason":"p0_invalid_or_duplicate_selected_hunter"}
        seen[id] = true
        ordered.append(id)
    ordered.sort()
    return {"ok":true,"ids":ordered}

static func move(owner: SimulationRuntimeOwnerV2, ids: Array,
        destination: Vector2, arrival_policy: String = "keep") -> Dictionary:
    var current := _active(owner)
    if not bool(current.get("ok",false)):
        return current
    var session: HuntingPveRunV2 = current["session"]
    var selected := _strict_selected(session.battle,ids)
    if not bool(selected.get("ok",false)):
        return selected
    if not ["keep","auto","hold"].has(arrival_policy) \
            or not session.battle.is_world_position_allowed(destination):
        return {"ok":false,"reason":"p0_invalid_world_destination_or_arrival_mode"}
    var moved := session.battle.order_group_move(
        selected["ids"],destination,arrival_policy)
    if not bool(moved.get("ok",false)):
        return moved
    var checkpoint := session._persist_live_state()
    if not bool(checkpoint.get("ok",false)):
        return checkpoint
    return {"ok":true,"ordered_ids":selected["ids"],"destination":moved["destination"],
        "arrival_policy":arrival_policy,"save_required":true}

static func hunt_policy(owner: SimulationRuntimeOwnerV2, ids: Array,
        policy: String) -> Dictionary:
    var current := _active(owner)
    if not bool(current.get("ok",false)):
        return current
    var session: HuntingPveRunV2 = current["session"]
    var selected := _strict_selected(session.battle,ids)
    if not bool(selected.get("ok",false)):
        return selected
    var ordered := session.battle.set_disciple_hunt_policy(selected["ids"],policy)
    if not bool(ordered.get("ok",false)):
        return ordered
    var checkpoint := session._persist_live_state()
    if not bool(checkpoint.get("ok",false)):
        return checkpoint
    return {"ok":true,"ordered_ids":selected["ids"],
        "policy":policy,"save_required":true}


static func join_one(owner: SimulationRuntimeOwnerV2, disciple_id: String,
        role: String = "frontline", party_id: String = "") -> Dictionary:
    # New member walks onto the real world at its fixed entrance. No local
    # teleport to a remote hunting zone, free resource, or phantom recruit.
    var current := _active(owner)
    if not bool(current.get("ok",false)):
        return current
    var session: HuntingPveRunV2 = current["session"]
    if not session.battle.active or session.battle._count_alive("disciple") <= 0:
        return {"ok":false,"reason":"p0_world_not_accepting_joiners"}
    var parties := {}
    if not party_id.is_empty():
        parties[disciple_id] = party_id
    var formed := build_members(owner.state,[disciple_id],
        {disciple_id:role},parties)
    if not bool(formed.get("ok",false)):
        return formed
    # The active encounter may already have a legacy reservation snapshot
    # for this same disciple; never double-deploy an ID across worlds.
    if session.battle.actors.has(disciple_id) \
            or HuntingPveRunV2._actor_in_active_saved_run(owner.state,disciple_id):
        return {"ok":false,"reason":"p0_hunter_already_active"}
    var entry := Vector2(SectIsometricWorldV1.PVE_SPAWN_CELL)+Vector2(0.5,0.5)
    var position := PveDistributedWorldV1.safe_spawn_position(session.battle,entry)
    if not is_finite(position.x) or not is_finite(position.y):
        return {"ok":false,"reason":"p0_world_entrance_occupied"}
    var record: Dictionary = formed["members"][0]
    var disciple: DiscipleState = owner.state.disciples[StringName(disciple_id)]
    var actor := DiscipleCombatLoadoutV2.build(
        owner.state,disciple,
        int(record["realm"]),int(record["floor"]),
        int(record["body_realm"]),int(record["body_floor"]),
        str(record["role"]),position,str(record["party_id"]),session.v63_preview_overrides)
    if not bool(actor.get("ok",false)):
        return actor
    var attached := V63HumanSkillCombatSystem.attach_disciple_loadout(
        owner.state,actor,session.v63_preview_overrides)
    if not bool(attached.get("ok",false)):
        return attached
    actor["disciple"] = null
    var prior_events: Array = session.battle.events.duplicate(true)
    var added := session.battle.add_world_disciple(actor)
    if not bool(added.get("ok",false)):
        return added
    # The new event is useful for UI but must disappear on an unsuccessful
    # checkpoint, just like the actor and the canonical reservation.
    var prior_reservation := disciple.active_pve_encounter_id
    disciple.active_pve_encounter_id = session.battle.encounter_id
    var checkpoint := session._persist_live_state()
    if not bool(checkpoint.get("ok",false)):
        session.battle.actors.erase(disciple_id)
        session.battle.events = prior_events
        disciple.active_pve_encounter_id = prior_reservation
        return {"ok":false,"reason":"p0_join_checkpoint_failed",
            "detail":checkpoint.get("reason","unknown")}
    return {"ok":true,"joined":disciple_id,
        "party_id":str(record["party_id"]),
        "participants":int(added.get("participants",0)),
        "entry_position":position,
        "save_required":true}

static func return_one(owner: SimulationRuntimeOwnerV2,
        disciple_id: String) -> Dictionary:
    # Withdraw exactly one character. Never finish/settle the whole world.
    # Returning the last living hunter remains the existing explicit
    # "Về tông môn" retreat command; it has its own terminal receipt.
    var current := _active(owner)
    if not bool(current.get("ok",false)):
        return current
    var session: HuntingPveRunV2 = current["session"]
    var actor: Dictionary = session.battle.actors.get(disciple_id,{})
    if str(actor.get("side","")) != "disciple":
        return {"ok":false,"reason":"p0_not_an_active_hunter"}
    var disciple: DiscipleState = owner.state.disciples.get(
        StringName(disciple_id),null)
    if disciple == null or disciple.active_pve_encounter_id != session.battle.encounter_id:
        return {"ok":false,"reason":"p0_hunter_reservation_mismatch"}
    var hp := float(actor.get("hp",-1.0))
    var max_hp := float(actor.get("max_hp",0.0))
    if not is_finite(hp) or not is_finite(max_hp) \
            or hp < 0.0 or max_hp <= 0.0 or hp > max_hp \
            or disciple.max_hp <= 0.0:
        return {"ok":false,"reason":"p0_invalid_return_hp"}
    var downed := hp <= 0.0
    var returned_hp := disciple.max_hp if downed else minf(
        disciple.max_hp,CombatStatsV2.rescale_current_hp(
            hp,max_hp,disciple.max_hp))
    var actor_snapshot := actor.duplicate(true)
    var old_events := session.battle.events.duplicate(true)
    var previous := {
        "hp":disciple.hp,
        "injury_level":disciple.injury_level,
        "injury_recover_at_tick":disciple.injury_recover_at_tick,
        "region_id":disciple.region_id,
        "target_region_id":disciple.target_region_id,
        "current_action":disciple.current_action,
        "reservation":disciple.active_pve_encounter_id
    }
    var withdrew := session.battle.withdraw_world_disciple(disciple_id)
    if not bool(withdrew.get("ok",false)):
        return withdrew
    disciple.hp = returned_hp
    disciple.injury_level = 1 if downed else 0
    disciple.injury_recover_at_tick = owner.state.tick+120 if downed else 0
    disciple.region_id = &"sect"
    disciple.target_region_id = &""
    disciple.current_action = &"EVALUATE"
    disciple.active_pve_encounter_id = ""
    var checkpoint := session._persist_live_state()
    if not bool(checkpoint.get("ok",false)):
        session.battle.actors[disciple_id] = actor_snapshot
        session.battle.events = old_events
        disciple.hp = float(previous["hp"])
        disciple.injury_level = int(previous["injury_level"])
        disciple.injury_recover_at_tick = int(previous["injury_recover_at_tick"])
        disciple.region_id = StringName(str(previous["region_id"]))
        disciple.target_region_id = StringName(str(previous["target_region_id"]))
        disciple.current_action = StringName(str(previous["current_action"]))
        disciple.active_pve_encounter_id = str(previous["reservation"])
        return {"ok":false,"reason":"p0_return_checkpoint_failed",
            "detail":checkpoint.get("reason","unknown")}
    EconomySystem.new().record_pve_trip_withdrawal(owner.state,session.battle.encounter_id,disciple_id,actor_snapshot)
    return {"ok":true,"returned":disciple_id,"injured":downed,
        "hp":returned_hp,"remaining_alive":int(withdrew["remaining_alive"]),
        "save_required":true}


# Existing explicit hunter role + funded Production is the opt-in. No worker
# is reassigned, no combat frame advanced here, and manual/Boss runs are never
# adopted. The encounter ID is durable across the existing Save schema.
static func is_autonomous_encounter(encounter: String) -> bool:
    return encounter.begins_with(AUTO_HUNT_PREFIX)

static func _autonomous_intent(state: SimulationState, member: DiscipleState) -> bool:
    return WorkforceSystem.pve_hunt_intent(state,member)

static func _autonomous_idle(state: SimulationState, member: DiscipleState) -> bool:
    if not _autonomous_intent(state,member) or not WorkforceSystem.pve_priority_ready(member) or WorkforceSystem.pve_paid_preparation_blocked(state,member) or WorkforceSystem.pve_funding_work(state,member) != &"":
        return false
    if WorkforceSystem.pve_priority_share(state) > 0:
        # Finish an already paid equipment service before using its next
        # loadout. Never hold an expedition for a merely hypothetical order.
        for item_id in member.equipped_items.values():
            if R24EarnedGear.item_reserved(state,str(item_id)):
                return false
    return true

static func _auto_roster_signature(ids: Array) -> String:
    var ordered: Array = ids.duplicate()
    ordered.sort()
    return "|".join(PackedStringArray(ordered)).sha256_text().substr(0,24)

# Keep independent automatic R1 hunters out of the same depleted camp.
# Use existing walkable movement orders, not spawn relocation or extra monsters.
# Leave the first group at the real entrance and route the rest only when
# the path fits the unchanged trip time. Manual parties are not touched.
static func _route_priority_batch(owner: SimulationRuntimeOwnerV2, ids: Array, topology: Dictionary) -> Dictionary:
    if ids.size() < 2:
        return {"ok":true,"routes":[]}
    var current := _active(owner)
    if not bool(current.get("ok",false)):
        return current
    var session: HuntingPveRunV2 = current["session"]
    var centers: Array = topology.get("camp_positions",[])
    if centers.size() < 2:
        return {"ok":true,"routes":[]}
    var ordered: Array = ids.duplicate()
    ordered.sort()
    # Independent hunters in a small batch should not compete for the same
    # kills when a second walkable camp exists. Keep at most four groups for
    # larger rosters and all existing distance, movement and Save checks.
    var group_size := maxi(1,ceili(float(ordered.size())/4.0))
    var used: Dictionary = {0:true}
    var routes: Array = []
    for start in range(group_size,ordered.size(),group_size):
        var group: Array = ordered.slice(start,mini(start+group_size,ordered.size()))
        var leader: Dictionary = session.battle.actors.get(str(group[0]),{})
        if leader.is_empty():
            continue
        var origin: Vector2 = leader["position"]
        var candidates: Array = []
        for index in range(1,centers.size()):
            if not used.has(index):
                candidates.append(index)
        candidates.sort_custom(func(x,y):
            var dx := origin.distance_squared_to(centers[x])
            var dy := origin.distance_squared_to(centers[y])
            return int(x) < int(y) if is_equal_approx(dx,dy) else dx < dy)
        for index in candidates:
            var destination: Vector2 = centers[index]
            var speed := INF
            for raw_id in group:
                var actor: Dictionary = session.battle.actors.get(str(raw_id),{})
                speed = minf(speed,maxf(0.1,float(actor.get("move_speed",0.1))))
            var max_distance := speed*AUTO_HUNT_TRIP_SECONDS*0.35
            if origin.distance_to(destination) > max_distance:
                break
            var path := session.battle._world_path(origin,destination)
            if path.size() < 2:
                continue
            var distance := session.battle._world_route_distance(origin,path)
            if distance > max_distance:
                continue
            var moved := session.battle.order_group_move(group,destination,"auto")
            if not bool(moved.get("ok",false)):
                continue
            used[index] = true
            routes.append({"camp":int(index),"hunters":group,"route_distance":distance})
            break
    if not routes.is_empty():
        var checkpoint := session._persist_live_state()
        if not bool(checkpoint.get("ok",false)):
            return checkpoint
        var durable := HuntingPveRunV2.commit_owner(owner)
        if not bool(durable.get("ok",false)):
            return durable
    return {"ok":true,"routes":routes}

# Choose an actually qualified willing R1 specialist from the same existing
# eligible roster. Training remains bounded; no free formation buff or forced
# school change. A real shared party retains existing combat semantics.
static func _formation_solo_fallback(state: SimulationState, batch: Array) -> Dictionary:
    var solo: Array = []
    for raw_id in batch:
        var member: DiscipleState = state.disciples.get(StringName(str(raw_id)))
        if member != null and not EconomySystem.pve_trip_loss_blocked(state,member):
            solo.append(str(raw_id))
    return {"ok":not solo.is_empty(),"ids":solo,"offer":{},"parties":{}}

static func _formation_offer(state: SimulationState, batch: Array, eligible: Array, practice: Dictionary) -> Dictionary:
    var suppliers: Array = []
    var supplier_exists := false
    for id in state.disciples:
        var provider: DiscipleState = state.disciples[id]
        if _autonomous_intent(state,provider) and not EconomySystem.pve_formation_escort_skill(state,provider).is_empty():
            supplier_exists = true
            if eligible.has(str(id)):
                suppliers.append(str(id))
    if not supplier_exists or suppliers.is_empty():
        return _formation_solo_fallback(state,batch)
    suppliers.sort()
    var provider_id := str(suppliers[0])
    for id in batch:
        if suppliers.has(str(id)):
            provider_id = str(id)
            break
    var provider: DiscipleState = state.disciples[StringName(provider_id)]
    var clients: Array = []
    var learners: Array = []
    # The same ready roster can include a buyer beyond a provider-only
    # first batch. Keep the configured target, at least one paying slot.
    var client_limit := clampi(WorkforceSystem.pve_priority_target(state)-1,1,5)
    var candidates: Array = batch.duplicate()
    for possible_id in eligible:
        if not candidates.has(possible_id):
            candidates.append(possible_id)
    for id in candidates:
        if str(id) == provider_id:
            continue
        if bool(practice.get(str(id),false)):
            if batch.has(id):
                learners.append(str(id))
        elif clients.size() < client_limit:
            var buyer: DiscipleState = state.disciples[StringName(str(id))]
            if not EconomySystem.pve_trip_loss_blocked(state,buyer):
                clients.append(str(id))
    var economy := EconomySystem.new()
    var fee_total := int(AUTO_HUNT_TRIP_SECONDS)
    # Commercial ordinary hunters must fund their own shared escort.
    # Treasury-funded stock production remains separate from buyer admission.
    # Recompute split after removing buyers who cannot protect their real
    # recovery reserve. Never substitute a sect grant for a missing wallet.
    var fees: Dictionary = {}
    while not clients.is_empty():
        fees.clear()
        var rejected: Array = []
        for index in range(clients.size()):
            var id := str(clients[index])
            var fee := int(fee_total/clients.size())+(1 if index < fee_total%clients.size() else 0)
            var buyer: DiscipleState = state.disciples[StringName(id)]
            var previous_priced := int(buyer.metrics.get("pve_last_trip_complete",0)) == 1
            var can_profit := not previous_priced or int(buyer.metrics.get("pve_last_trip_net_cents",0)) > fee*100
            if can_profit and economy.merchant_can_spend(state,buyer,fee,"pve-formation-preview:"+id):
                fees[id] = fee
            else:
                rejected.append(id)
        if rejected.is_empty():
            break
        for id in rejected:
            clients.erase(id)
    if clients.is_empty():
        # No paying demand: ordinary profitable solo work remains available.
        return _formation_solo_fallback(state,batch)
    var roster: Array = [provider_id]
    roster.append_array(clients)
    for id in learners:
        if roster.size() < 6:
            roster.append(id)
    var parties: Dictionary = {}
    for id in roster:
        parties[str(id)] = "formation-escort:"+provider_id
    return {"ok":true,"ids":roster,"offer":{"provider":provider_id,"skill":EconomySystem.pve_formation_escort_skill(state,provider),"fees":fees},"parties":parties}

static func review_autonomous(owner: SimulationRuntimeOwnerV2, allow_launch: bool = true) -> Dictionary:
    if owner == null or owner.state == null or owner.durable_path.is_empty() \
            or owner.runtime_write_blocked or owner.b3_write_blocked:
        return {"ok":true,"action":"save_barrier_wait"}
    var state := owner.state
    if not state.sect.b3_hunt.is_empty():
        return {"ok":true,"action":"manual_world"}
    if not state.sect.v2_pve_active_runs.is_empty():
        if state.sect.v2_pve_active_runs.size() != 1:
            return {"ok":true,"action":"other_active_runs"}
        var encounter := str(state.sect.v2_pve_active_runs.keys()[0])
        if not is_autonomous_encounter(encounter):
            return {"ok":true,"action":"manual_encounter"}
        return _review_autonomous_active(owner,encounter)
    if not allow_launch or not state.p1_organization_enabled \
            or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION \
            or not EconomySystem.new().live_business_enabled(state):
        return {"ok":true,"action":"not_launching"}

    var ids: Array = state.disciples.keys()
    ids.sort()
    # A returned hunter must get an actual sect tick for the existing recovery,
    # trade and reinvestment consumers. Never relaunch repeatedly in one tick.
    var last_return: Dictionary = {}
    for raw_id in state.sect.v2_pve_settlement_receipts:
        if not is_autonomous_encounter(str(raw_id)):
            continue
        var receipt: Dictionary = state.sect.v2_pve_settlement_receipts[raw_id]
        for member_id in receipt.get("members",{}):
            last_return[str(member_id)] = maxi(int(last_return.get(str(member_id),-2)),
                int(receipt.get("settled_tick",-2)))
    # Rotate by the oldest genuine return, then stable ID. An eligible
    # second hunter must not starve behind the same alphabetic first actor.
    # Opening formation learners need distinct real encounters to become
    # qualified teachers. Preserve oldest-return order within each class.
    var practice_priority: Dictionary = {}
    for id in ids:
        var apprentice: DiscipleState = state.disciples[id]
        practice_priority[str(id)] = V63LearningSystem.formation_opening_practice_needed(state,apprentice)
    ids.sort_custom(func(a,b):
        var ap := bool(practice_priority[str(a)])
        var bp := bool(practice_priority[str(b)])
        if ap != bp:
            return ap
        var at := int(last_return.get(str(a),-2))
        var bt := int(last_return.get(str(b),-2))
        return str(a) < str(b) if at == bt else at < bt)
    for raw_id in ids:
        var member: DiscipleState = state.disciples[raw_id]
        var id := str(member.id)
        if not _autonomous_idle(state,member) or state.tick <= int(last_return.get(id,-2))+1:
            continue
        var formed := build_members(state,[id])
        if not bool(formed.get("ok",false)):
            continue
        var encounter := "%s%d:%d:%s" % [AUTO_HUNT_PREFIX,state.seed,state.tick,id]
        if state.sect.v2_pve_settlement_receipts.has(encounter) or state.sect.v2_pve_reward_claims.has(encounter):
            continue
        var seed := state.seed ^ state.tick ^ int(hash(encounter))
        var record: Dictionary = formed["members"][0]
        var realm := clampi(maxi(int(record["realm"]),int(record["body_realm"])),1,30)
        if realm == 1:
            # Real P0 supports independent solo hunters in one shared world.
            # Batch only eligible same-realm actors and cap by native limits.
            # Existing manual/finite/Boss encounters remain unchanged.
            var batch_ids: Array = [id]
            var target := maxi(1,WorkforceSystem.pve_priority_target(state))
            if target > 1:
                for other_id in ids:
                    if batch_ids.size() >= target:
                        break
                    if str(other_id) == id:
                        continue
                    var other: DiscipleState = state.disciples[other_id]
                    if not _autonomous_idle(state,other) or state.tick <= int(last_return.get(str(other_id),-2))+1:
                        continue
                    var other_formed := build_members(state,[str(other_id)])
                    if not bool(other_formed.get("ok",false)):
                        continue
                    var other_record: Dictionary = other_formed["members"][0]
                    if maxi(int(other_record["realm"]),int(other_record["body_realm"])) != 1:
                        continue
                    batch_ids.append(str(other_id))
            var eligible: Array = []
            for possible_id in ids:
                var possible: DiscipleState = state.disciples[possible_id]
                if not _autonomous_idle(state,possible) or state.tick <= int(last_return.get(str(possible_id),-2))+1:
                    continue
                if maxi(int(possible.v2_realm_progress.get("cultivation",{}).get("realm",0)),int(possible.v2_realm_progress.get("body",{}).get("realm",0))) == 1 and bool(build_members(state,[str(possible_id)]).get("ok",false)):
                    eligible.append(str(possible_id))
            var formation := _formation_offer(state,batch_ids,eligible,practice_priority)
            if not bool(formation.get("ok",false)):
                continue
            batch_ids = formation["ids"]
            id = str(batch_ids[0])
            encounter = "%s%d:%d:%s" % [AUTO_HUNT_PREFIX,state.seed,state.tick,id]
            if batch_ids.size() > 1:
                encounter = "%s%d:%d:batch:%s" % [AUTO_HUNT_PREFIX,state.seed,state.tick,_auto_roster_signature(batch_ids)]
            if state.sect.v2_pve_settlement_receipts.has(encounter):
                continue
            seed = state.seed ^ state.tick ^ int(hash(encounter))
            # The same pinned Source A navigation used by the real P0 entry.
            var navigation := SectIsometricWorldV1.pve_navigation_grid()
            var topology := PveOpenWorldTopologyV1.build(navigation,
                Vector2(SectIsometricWorldV1.PVE_SPAWN_CELL)+Vector2(0.5,0.5))
            if not bool(topology.get("ok",false)):
                return {"ok":false,"reason":"autonomous_real_source_a_unavailable","detail":topology}
            topology["pve_formation_offer"] = formation["offer"]
            var launched := deploy(owner,encounter,seed,batch_ids,topology,{},formation["parties"])
            if not bool(launched.get("ok",false)):
                return launched
            var routing := _route_priority_batch(owner,batch_ids,topology) if WorkforceSystem.pve_priority_share(state) > 0 and formation["parties"].is_empty() else {"ok":true,"routes":[]}
            if not bool(routing.get("ok",false)):
                return routing
            return {"ok":true,"changed":true,"action":"launched","encounter_id":encounter,
                "hunter":id,"hunters":batch_ids.duplicate(),"region":PveMultiCampPopulationV1.ZONE,
                "priority_hunt_routes":routing.get("routes",[])}
        # R24 finite regions use exactly the existing instance, selected
        # difficulty, loadout and claim owner. Preflight the identical spawn
        # seed; decline any leader/Elite/Boss, without rerolling or modifying
        # the authored Boss path. A later real tick may offer another trip.
        var region := "hunt_r%02d" % realm
        var level := HuntingMapV2.selected_level(state,region)
        if not HuntingMapV2.valid_choice(region,level):
            continue
        var leader_allowed := R24EarnedGear.enabled(state) and HuntingMapV2.local_leader_available(state,region)
        var preview := HuntingMapV2.spawn(region,level,encounter,seed,leader_allowed)
        if not bool(preview.get("ok",false)):
            return preview
        if bool(preview.get("has_boss",false)) or int(preview.get("elite_count",0)) > 0:
            continue
        var choice := HuntingMapV2.choose_level(state,region,level)
        if not bool(choice.get("ok",false)):
            continue
        var session := HuntingPveRunV2.new()
        var started := session.begin(state,region,encounter,seed,formed["members"],"",
            V63FeatureGates.persisted_preview_overrides(state))
        if not bool(started.get("ok",false)):
            return started
        var saved := HuntingPveRunV2.commit_owner(owner)
        if not bool(saved.get("ok",false)):
            return saved
        return {"ok":true,"changed":true,"action":"launched","encounter_id":encounter,
            "hunter":id,"hunters":[id],"region":region}
    return {"ok":true,"action":"no_eligible_hunter"}

# Use the real return window before the next launch. Normal scheduled
# consumers remain intact; this is bounded by one actual terminal receipt,
# not per render frame. Never spend without the existing price/stock gates.
static func _priority_return_services(state: SimulationState, members: Array, trip_battle: MapBattleV2 = null) -> void:
    var economy := EconomySystem.new()
    if trip_battle != null:
        # Canonical terminal owns settlement; this fallback is idempotent.
        economy.settle_pve_trip_terminal(state,trip_battle)
        if not state.sect.economy_a_receipts.has("pve-trip:"+trip_battle.encounter_id) and WorkforceSystem.pve_priority_share(state) > 0:
            economy.auto_personal_trade(state,members)
    elif WorkforceSystem.pve_priority_share(state) > 0:
        economy.auto_personal_trade(state,members)
    if WorkforceSystem.pve_priority_share(state) <= 0:
        return
    var equipment := EquipmentSystem.new()
    if state.sect.equipment_policy != EquipmentSystem.POLICY_COMBAT:
        return
    for id in members:
        var member: DiscipleState = state.disciples.get(StringName(str(id)))
        if member != null and R24EarnedGear.worker_available_for_mentoring(state,member):
            equipment.try_auto_upgrade(state,member)
    # Existing commands admit at most one job each and retain their own
    # occupation, material, protected cash and +25 caps. A paid service
    # reserves the actual participant/item, so next launch respects it.
    R24EarnedGear.auto_special_stock_attune(state,false)
    R24EarnedGear.auto_personal_enhancement(state)
    V63LearningSystem.new().auto_study(state,V63FeatureGates.persisted_preview_overrides(state))

static func _review_autonomous_active(owner: SimulationRuntimeOwnerV2, encounter: String) -> Dictionary:
    var state := owner.state
    var envelope: Dictionary = state.sect.v2_pve_active_runs[encounter]
    if not str(envelope.get("v63_boss_id","")).is_empty() \
            or not str(envelope.get("r24_local_leader_id","")).is_empty():
        return {"ok":true,"action":"excluded_boss"}
    var multicamp := str(envelope.get("mode","encounter")) == "multicamp"
    var session: HuntingPveRunV2
    if multicamp:
        var current := _active(owner)
        if not bool(current.get("ok",false)):
            return current
        session = current["session"]
    else:
        # The canonical clock advances finite encounters. Only inspect their
        # snapshot after a terminal receipt; never advance a settled battle.
        if not state.sect.v2_pve_settlement_receipts.has(encounter):
            return {"ok":true,"action":"fighting"}
        var restored := HuntingPveRunV2.resume_active(state,encounter,
            V63FeatureGates.persisted_preview_overrides(state))
        if not bool(restored.get("ok",false)):
            return restored
        session = restored["session"]
    var members: Array[String] = []
    for raw_id in session.battle.actors:
        if str(session.battle.actors[raw_id].get("side","")) == "disciple":
            members.append(str(raw_id))
    # A manual join, a removed original hunter or a manual hold means this
    # controller must not return the player's party on its own.
    if members.is_empty():
        return {"ok":true,"action":"manual_or_mixed_roster"}
    members.sort()
    var exact_solo := members.size() == 1 and encounter.ends_with(":"+members[0])
    var exact_batch := multicamp and members.size() > 1 and encounter.ends_with(":batch:"+_auto_roster_signature(members))
    if not exact_solo and not exact_batch:
        return {"ok":true,"action":"manual_or_mixed_roster"}
    if not multicamp:
        if not HuntingMapV2.R24_REGIONS.has(session.region_id) \
                or bool(session.spawn_data.get("has_boss",false)) \
                or int(session.spawn_data.get("elite_count",0)) > 0 \
                or session.battle.active or session.battle.outcome != "win":
            return {"ok":true,"action":"excluded_or_nonwinning_terminal"}
        var claimed := session.claim()
        if not bool(claimed.get("ok",false)):
            return claimed
        _priority_return_services(state,members)
        var durable := HuntingPveRunV2.commit_owner(owner)
        if not bool(durable.get("ok",false)):
            return durable
        return {"ok":true,"changed":true,"action":"claimed","encounter_id":encounter,
            "items":claimed.get("items",{}),"hunter":members[0]}
    if not session.battle.active:
        return {"ok":true,"action":"terminal_pending"}
    var safe := session.battle.now < AUTO_HUNT_TRIP_SECONDS
    for member_id in members:
        var member: DiscipleState = state.disciples.get(StringName(member_id),null)
        if member == null:
            return {"ok":false,"reason":"autonomous_hunter_missing"}
        var actor: Dictionary = session.battle.actors[member_id]
        if str(actor.get("hunt_policy","auto")) != "auto":
            return {"ok":true,"action":"manual_hunt_policy"}
        var health := float(actor.get("hp",0.0))/maxf(1.0,float(actor.get("max_hp",1.0)))
        if not _autonomous_intent(state,member) or health <= member.retreat_hp_ratio():
            safe = false
    if safe:
        return {"ok":true,"action":"fighting"}
    if not session.battle.pending_kill_events().is_empty():
        return {"ok":true,"action":"pending_authoritative_kill"}
    # Whole solo expedition retreat retains its terminal roster. P0 per-kill
    # receipts have already settled through the canonical HP0 journal; this
    # return must never claim a second region reward. Carry the same partial
    # minute as the existing runtime clock does for natural terminal events.
    var phase := session.minute_phase
    var retreated := session.retreat_multicamp()
    if not bool(retreated.get("ok",false)):
        return retreated
    state.runtime_unconsumed_wall_seconds += phase
    session.minute_phase = 0.0
    # Return the entire original automatic batch atomically. Do not lose
    # individual pending mastery by removing members from the battle first.
    _priority_return_services(state,members,session.battle)
    var durable := HuntingPveRunV2.commit_owner(owner)
    if not bool(durable.get("ok",false)):
        return durable
    return {"ok":true,"changed":true,"action":"returned","encounter_id":encounter,
        "hunter":members[0],"hunters":members.duplicate(),"kills":int(retreated.get("kills",0))}
