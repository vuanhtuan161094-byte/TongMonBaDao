class_name EconomySystem
extends RefCounted

const HEAL_FEE := 15
const SUPPLY_FEE := 20
const MIN_TREASURY_RESERVE := 200
# Shared ordinary expedition duration. Simulation must not import the UI
# command bridge (which depends on real Source A textures).
const PVE_ORDINARY_TRIP_SECONDS := 120

func market_buy_price(state: SimulationState, item_id: String) -> int:
    var base_price := int(state.sect.base_prices.get(item_id, 1))
    var stock := int(state.sect.market_stock.get(item_id, 0))
    var multiplier := clampf(1.15 - float(stock) * 0.01, 0.8, 1.2)
    return maxi(1, int(round(float(base_price) * multiplier)))

func sell_inventory(state: SimulationState, disciple: DiscipleState) -> int:
    var earned := 0
    var sold: Dictionary = {}
    var item_keys: Array = disciple.inventory.keys()
    item_keys.sort()

    for item_key in item_keys:
        var item_id := str(item_key)
        var quantity := int(disciple.inventory[item_key])
        if quantity <= 0:
            continue

        var unit_price := market_buy_price(state, item_id)
        var spendable := maxi(0, state.sect.treasury - MIN_TREASURY_RESERVE)
        var affordable_quantity := mini(quantity, int(spendable / maxi(unit_price, 1)))
        if affordable_quantity <= 0:
            continue

        var transfer := unit_price * affordable_quantity
        state.sect.treasury -= transfer
        disciple.wallet += transfer
        state.sect.market_stock[item_id] = int(state.sect.market_stock.get(item_id, 0)) + affordable_quantity
        earned += transfer
        sold[item_id] = affordable_quantity

    for item_id in sold.keys():
        var remaining := int(disciple.inventory.get(item_id, 0)) - int(sold[item_id])
        if remaining <= 0:
            disciple.inventory.erase(item_id)
        else:
            disciple.inventory[item_id] = remaining

    if earned > 0:
        disciple.metrics["sales"] = int(disciple.metrics.get("sales", 0)) + 1

    return earned

func heal(state: SimulationState, disciple: DiscipleState) -> bool:
    if disciple.wallet < HEAL_FEE:
        return false
    disciple.wallet -= HEAL_FEE
    state.sect.treasury += HEAL_FEE
    disciple.hp = minf(disciple.max_hp, disciple.hp + 55.0)
    disciple.metrics["heals"] = int(disciple.metrics.get("heals", 0)) + 1
    return true

func buy_supplies(state: SimulationState, disciple: DiscipleState) -> bool:
    if disciple.wallet < SUPPLY_FEE:
        return false
    disciple.wallet -= SUPPLY_FEE
    state.sect.treasury += SUPPLY_FEE
    disciple.stamina = minf(100.0, disciple.stamina + 30.0)
    disciple.metrics["buys"] = int(disciple.metrics.get("buys", 0)) + 1
    return true


# ECONOMY-A: independent, optional V2 Stone accounting. Pilot values live in
# SectState.economy_a_policy and are NOT locked balance. Old P2 money is untouched.
const V2_MAX_STONES := 9000000000000000
const V2_DAY_TICKS := 1440

# SX-V55-D stage 1-2 is deliberately QA-locked. These source-backed gross
# work values are the EXACT first two rows of the approved 30-realm workbook.
# Existing Economy-A remains live; no player/UI command enables this pilot.
const SX_V55_R12_POLICY := "sx_v55_r12_economy"
const SX_V55_R12_RATES := {
    1: {"gross_per_minute":1000,"wage_per_job":2000},
    2: {"gross_per_minute":2000,"wage_per_job":4000}
}
# T2 design BASE scenarios: 70% Mine, 30% Forest, 40% Field.
# Kept stage-1/2 only; no imaginary r3+ real-work source.
const SX_V55_R12_TAX := {"mine":70,"linh_forest":30,"spirit_field":40}

func sx_v55_r12_enabled(state: SimulationState) -> bool:
    return state != null and state.sect.economy_a_enabled \
        and state.sect.p3_7_resources_enabled and state.p3_7_buildings_enabled \
        and bool(state.sect.economy_a_policy.get("sx_v55_bulk_production",false)) \
        and bool(state.sect.economy_a_policy.get(SX_V55_R12_POLICY,false))

# This is pinned at job START so a realm change, later policy adjustment or
# cold Save cannot retroactively mint extra pay for unfinished old jobs.
func sx_v55_r12_work_snapshot(state: SimulationState, worker: DiscipleState,
        building_type: StringName, plan_id: String, duration: int) -> Dictionary:
    if not sx_v55_r12_enabled(state) or worker == null or plan_id.is_empty() \
            or duration <= 0 or duration > 1440 or not DiscipleRealmProgressV2.progression_ready(worker):
        return {}
    var track = worker.v2_realm_progress.get("cultivation",{})
    var realm := int(track.get("realm",0))
    if not SX_V55_R12_RATES.has(realm) or not SX_V55_R12_TAX.has(str(building_type)):
        return {}
    var rate: Dictionary = SX_V55_R12_RATES[realm]
    var gross := int(rate["gross_per_minute"])*duration
    var tax_pct := int(SX_V55_R12_TAX[str(building_type)])
    var tax := gross*tax_pct/100
    return {"version":1,"realm":realm,"minutes":duration,"plan_id":plan_id,
        "site":str(building_type),"gross":gross,"tax":tax,
        "net":gross-tax,"wage":int(rate["wage_per_job"]),
        "tax_pct":tax_pct}

# ECO-04 reusable read-only arithmetic: never credits money or claims a
# producer job. The optional QA entry point explores tax 0-100 without exposing
# player tax controls or bypassing frozen real-job tax.
func _r12_cash_split(gross: int, wage_floor: int, tax_pct: int,
        sect_cash: int, worker_cash: int, reserve: int) -> Dictionary:
    if gross <= 0 or gross > V2_MAX_STONES or wage_floor < 0 \
            or tax_pct < 0 or tax_pct > 100 or sect_cash < 0 \
            or worker_cash < 0 or reserve < 0:
        return {"ok":false,"reason":"invalid_r12_cash_input"}
    var topup_due := maxi(wage_floor-gross,0)
    var topup_paid := mini(topup_due,maxi(0,sect_cash-reserve))
    var taxable := gross+topup_paid
    var tax := int(taxable*tax_pct/100)
    var worker_net := taxable-tax
    var sect_delta := tax-topup_paid
    if taxable > V2_MAX_STONES or worker_cash > V2_MAX_STONES-worker_net \
            or (sect_delta >= 0 and sect_cash > V2_MAX_STONES-sect_delta) \
            or (sect_delta < 0 and sect_cash < -sect_delta):
        return {"ok":false,"reason":"r12_money_overflow"}
    return {"ok":true,"gross":gross,"tax":tax,"net":worker_net,
        "taxable":taxable,"wage_floor":wage_floor,
        "wage_due":topup_due,"wage_paid":topup_paid,"tax_pct":tax_pct,
        "sect_delta":sect_delta}

func sx_v55_r1_tax_preview_qa(minutes: int, tax_pct: int, sect_cash: int,
        worker_cash: int = 0, reserve: int = 0) -> Dictionary:
    # Math-only design laboratory; NOT an authorization, settlement or faucet.
    if minutes < 1 or minutes > 1440:
        return {"ok":false,"reason":"invalid_qa_duration"}
    var rate: Dictionary = SX_V55_R12_RATES[1]
    return _r12_cash_split(int(rate["gross_per_minute"])*minutes,
        int(rate["wage_per_job"]),tax_pct,sect_cash,worker_cash,reserve)

# Preview must be approved BEFORE Warehouse credit, so overflow or malformed
# saved snapshots cannot create a product while its money receipt is rejected.
# V5.5-D W2 is an EARNINGS FLOOR, not an additional wage per batch.
# Topup is the uncovered shortfall: max(0, floor - LT2 gross). Settled
# topup is a Sect→worker transfer, and only actually paid topup is taxable.
func sx_v55_r12_can_settle(state: SimulationState, worker: DiscipleState,
        job_id: String, snapshot: Dictionary) -> Dictionary:
    if not sx_v55_r12_enabled(state) or worker == null or job_id.is_empty() \
            or snapshot.is_empty() or not state.disciples.has(worker.id):
        return {"ok":false,"reason":"r12_context_not_authorized"}
    if state.sect.economy_a_receipts.has("sxv55-work:"+job_id) \
            or state.sect.economy_a_receipts.has("wage:"+job_id):
        return {"ok":false,"reason":"already_settled"}
    var realm := int(snapshot.get("realm",0))
    var rate: Dictionary = SX_V55_R12_RATES.get(realm,{})
    var site := str(snapshot.get("site",""))
    var minutes := int(snapshot.get("minutes",0))
    if int(snapshot.get("version",0)) != 1 or rate.is_empty() \
            or not SX_V55_R12_TAX.has(site) or minutes <= 0 or minutes > 1440 \
            or str(snapshot.get("plan_id","")).is_empty():
        return {"ok":false,"reason":"invalid_r12_snapshot"}
    var gross := int(rate.get("gross_per_minute",0))*minutes
    var tax_pct := int(SX_V55_R12_TAX[site])
    var gross_tax := gross*tax_pct/100
    var wage_floor := int(rate.get("wage_per_job",0))
    # Legacy in-flight snapshots have no tax_pct, so preserve their ORIGINAL
    # fixed-base policy, not a new runtime migration or surprise withholding.
    if int(snapshot.get("gross",-1)) != gross or int(snapshot.get("tax",-1)) != gross_tax \
            or int(snapshot.get("net",-1)) != gross-gross_tax \
            or int(snapshot.get("wage",-1)) != wage_floor \
            or int(snapshot.get("tax_pct",tax_pct)) != tax_pct:
        return {"ok":false,"reason":"tampered_r12_work_value"}
    var reserve := maxi(0,int(state.sect.economy_a_policy.get("sect_pay_reserve",0)))
    var verdict := _r12_cash_split(gross,wage_floor,tax_pct,
        state.sect.spirit_stones,worker.spirit_stones,reserve)
    if not bool(verdict.get("ok",false)):
        return verdict
    verdict["realm"] = realm
    verdict["minutes"] = minutes
    return verdict

# Called only after actual Warehouse deposit has succeeded. All money remains
# in existing Sect/Disciple accounts; W2 is a real Sect-funded shortfall only.
func sx_v55_r12_settle(state: SimulationState, worker: DiscipleState,
        job_id: String, snapshot: Dictionary) -> Dictionary:
    var verdict := sx_v55_r12_can_settle(state,worker,job_id,snapshot)
    if not bool(verdict.get("ok",false)):
        return verdict
    var tax := int(verdict["tax"])
    var net := int(verdict["net"])
    var paid := int(verdict["wage_paid"])
    var due := int(verdict["wage_due"])
    state.sect.spirit_stones += tax-paid
    worker.spirit_stones += net
    state.sect.economy_a_receipts["sxv55-work:"+job_id] = {
        "kind":"sx_v55_work_income","job_id":job_id,"worker_id":str(worker.id),
        "plan_id":str(snapshot["plan_id"]),"site":str(snapshot["site"]),
        "realm":int(verdict["realm"]),"minutes":int(verdict["minutes"]),
        "gross":int(verdict["gross"]),"taxable":int(verdict["taxable"]),
        "tax":tax,"net":net,"tax_pct":int(verdict["tax_pct"]),
        "w2_floor":int(verdict["wage_floor"]),"tick":state.tick
    }
    # Old wage arrears tooling reads due/paid from the SAME receipt family.
    # Long jobs with gross >= floor correctly have due=0 and NO phantom debt.
    state.sect.economy_a_receipts["wage:"+job_id] = {
        "kind":"wage","job_id":job_id,"worker_id":str(worker.id),
        "paid":paid,"due":due,"w2_floor":int(verdict["wage_floor"]),
        "gross":int(verdict["gross"]),"tick":state.tick}
    state.sect.economy_a_event_count += 2
    return {"ok":true,"already_settled":false,"gross":int(verdict["gross"]),
        "tax":tax,"net":net,"wage_floor":int(verdict["wage_floor"]),
        "wage_paid":paid,"wage_due":due}

func enable_v1(state: SimulationState) -> Dictionary:
    if state == null or not state.p3_7_buildings_enabled or not state.sect.p3_7_resources_enabled:
        return {"ok":false,"reason":"v2_economy_requires_canonical_warehouse"}
    state.sect.economy_a_enabled = true
    # Genuine live New Game has already installed Hall and SX01. Keep
    # legacy/isolated Economy-A activation unchanged.
    if state.sect.v2_training_enabled and state.sect.disciple_v2_birth_enabled \
            and SectHallSystemV1.installed(state) and SX01PillPolicy.active(state):
        state.sect.economy_a_policy["r24_funded_jobs"] = true
        install_r12_live_consumers(state)
    return {"ok":true}

func configure_v1(state: SimulationState, key: String, value: Variant) -> Dictionary:
    if state == null or not state.sect.economy_a_enabled:
        return {"ok":false,"reason":"economy_a_disabled"}
    var policy: Dictionary = state.sect.economy_a_policy
    if not policy.has(key):
        return {"ok":false,"reason":"unknown_policy"}
    if key == SX_V55_R12_POLICY:
        return {"ok":false,"reason":"design_hold_r12_no_player_activation"}
    if key == PveR12BalanceV1.POLICY_KEY:
        return {"ok":false,"reason":"design_hold_pve_r12_no_player_activation"}
    if key == "pve_hunt_share":
        # Existing policy dictionary, not a new Save ledger. Only explicit
        # player modes; zero preserves all old/legacy assignment behavior.
        if not (value is int or value is float) or int(value) != value or int(value) not in [0,25,50,75]:
            return {"ok":false,"reason":"policy_out_of_bounds"}
        policy[key] = int(value)
    elif key == "economy_v3_r1_r3":
        if not (value is bool) or not bool(value) or not live_business_enabled(state):
            return {"ok":false,"reason":"v3_requires_live_funded_economy"}
        var adapter = load("res://src/simulation/economy/economy_v3_r1_r3.gd")
        if adapter == null or adapter.table("materials").size() != 11 or adapter.table("medicine").size() != 48:
            return {"ok":false,"reason":"v3_authored_tables_unavailable"}
        if bool(policy.get(key,false)):
            return {"ok":true,"already_enabled":true,"key":key,"value":true}
        policy[key] = true
    elif key in ["auto_hp_service","r24_funded_jobs"]:
        if not (value is bool):
            return {"ok":false,"reason":"policy_type"}
        if key == "r24_funded_jobs" and not bool(value) and bool(policy.get("economy_v3_r1_r3",false)):
            return {"ok":false,"reason":"v3_exact_job_authority_required"}
        policy[key] = value
    else:
        if not (value is int or value is float) or int(value) != value:
            return {"ok":false,"reason":"policy_type"}
        var minimum := 0 if key in ["sect_pay_reserve","wage_per_batch","auto_hp_daily_stone_limit","market_daily_units"] else 1
        var maximum := 100000 if key != "resource_duration_ticks" else 1440
        if key in ["r24_hunt_tax_pct","labor_tax_pct"]:
            minimum = 0
            maximum = 100
        if int(value) < minimum or int(value) > maximum:
            return {"ok":false,"reason":"policy_out_of_bounds"}
        policy[key] = int(value)
    if key == "r24_funded_jobs" and bool(value) and SectHallSystemV1.installed(state) and SX01PillPolicy.active(state):
        # Existing player-facing funded-job switch owns activation.
        # Fixtures/legacy modes keep their original explicit contracts.
        install_r12_live_consumers(state)
    state.sect.economy_a_event_count += 1
    return {"ok":true,"key":key,"value":policy[key]}

# Only a completed, genuinely delivered work receipt may pay wages. A missing
# budget creates a durable unpaid receipt (zero money minted), not a phantom wage.
# R23 exact source and authored r1/r2 recipe wage ceilings, in hundredths of LT.
# Higher recipe tiers are not yet authored runtime content. The catalogue never
# grants recipes, output, EXP or a job by itself.
const R24_SOURCE_WAGE_CENTS := {"thanh_linh_thao":300,"linh_coc":300,"tu_van_thao":438,"huyet_linh_sam":2289,"kim_cot_thao":6985,"tien_tuy_lien":40927,"linh_moc":100,"huyen_thiet":250,"than_mach_tinh":69389,"bat_hoai_tuy_dich":35527,"hon_don_tuy_hoa":211758,"thanh_thiet":200}
const R24_RECIPE_WAGE_CENTS := {"sx02_recipe_heal_r01:q1":4500,"sx02_recipe_heal_r01:q2":4500,"sx02_recipe_heal_r01:q3":4500,"sx02_recipe_heal_r01:q4":4500,"sx02_recipe_tuvi_r01:q1":4500,"sx02_recipe_tuvi_r01:q2":4500,"sx02_recipe_tuvi_r01:q3":4500,"sx02_recipe_tuvi_r01:q4":4500,"sx02_recipe_body_r01:q1":4500,"sx02_recipe_body_r01:q2":4500,"sx02_recipe_body_r01:q3":4500,"sx02_recipe_body_r01:q4":4500,"sx02_recipe_break_r01:q1":4500,"sx02_recipe_break_r01:q2":4500,"sx02_recipe_break_r01:q3":4500,"sx02_recipe_break_r01:q4":4500,"sx02_recipe_heal_r02:q1":5175,"sx02_recipe_heal_r02:q2":5363,"sx02_recipe_heal_r02:q3":5625,"sx02_recipe_heal_r02:q4":5625,"sx02_recipe_tuvi_r02:q1":5075,"sx02_recipe_tuvi_r02:q2":5263,"sx02_recipe_tuvi_r02:q3":5625,"sx02_recipe_tuvi_r02:q4":5625,"sx02_recipe_body_r02:q1":5425,"sx02_recipe_body_r02:q2":5613,"sx02_recipe_body_r02:q3":5625,"sx02_recipe_body_r02:q4":5625,"sx02_recipe_break_r02:q1":5613,"sx02_recipe_break_r02:q2":5625,"sx02_recipe_break_r02:q3":5625,"sx02_recipe_break_r02:q4":5625,"sx02_recipe_heal_r03:q1":6773,"sx02_recipe_heal_r03:q2":6961,"sx02_recipe_heal_r03:q3":7031,"sx02_recipe_heal_r03:q4":7031,"sx02_recipe_tuvi_r03:q1":6811,"sx02_recipe_tuvi_r03:q2":6998,"sx02_recipe_tuvi_r03:q3":7031,"sx02_recipe_tuvi_r03:q4":7031,"sx02_recipe_body_r03:q1":6541,"sx02_recipe_body_r03:q2":6728,"sx02_recipe_body_r03:q3":7031,"sx02_recipe_body_r03:q4":7031,"sx02_recipe_break_r03:q1":7031,"sx02_recipe_break_r03:q2":7031,"sx02_recipe_break_r03:q3":7031,"sx02_recipe_break_r03:q4":7031,"sx02_recipe_heal_r04:q1":7097,"sx02_recipe_heal_r04:q2":7285,"sx02_recipe_heal_r04:q3":8789,"sx02_recipe_heal_r04:q4":8789,"sx02_recipe_tuvi_r04:q1":7135,"sx02_recipe_tuvi_r04:q2":7322,"sx02_recipe_tuvi_r04:q3":8789,"sx02_recipe_tuvi_r04:q4":8789,"sx02_recipe_body_r04:q1":6757,"sx02_recipe_body_r04:q2":6944,"sx02_recipe_body_r04:q3":7672,"sx02_recipe_body_r04:q4":8588,"sx02_recipe_break_r04:q1":8783,"sx02_recipe_break_r04:q2":8789,"sx02_recipe_break_r04:q3":8789,"sx02_recipe_break_r04:q4":8789,"sx02_recipe_heal_r05:q1":7503,"sx02_recipe_heal_r05:q2":7691,"sx02_recipe_heal_r05:q3":9907,"sx02_recipe_heal_r05:q4":10986,"sx02_recipe_tuvi_r05:q1":7541,"sx02_recipe_tuvi_r05:q2":7728,"sx02_recipe_tuvi_r05:q3":9944,"sx02_recipe_tuvi_r05:q4":10986,"sx02_recipe_body_r05:q1":7027,"sx02_recipe_body_r05:q2":7215,"sx02_recipe_body_r05:q3":8078,"sx02_recipe_body_r05:q4":9129,"sx02_recipe_break_r05:q1":9594,"sx02_recipe_break_r05:q2":9782,"sx02_recipe_break_r05:q3":10986,"sx02_recipe_break_r05:q4":10986,"sx02_recipe_heal_r06:q1":8010,"sx02_recipe_heal_r06:q2":8198,"sx02_recipe_heal_r06:q3":10921,"sx02_recipe_heal_r06:q4":13733,"sx02_recipe_tuvi_r06:q1":8048,"sx02_recipe_tuvi_r06:q2":8235,"sx02_recipe_tuvi_r06:q3":10958,"sx02_recipe_tuvi_r06:q4":13733,"sx02_recipe_body_r06:q1":7365,"sx02_recipe_body_r06:q2":7553,"sx02_recipe_body_r06:q3":8585,"sx02_recipe_body_r06:q4":9805,"sx02_recipe_break_r06:q1":10608,"sx02_recipe_break_r06:q2":10796,"sx02_recipe_break_r06:q3":13518,"sx02_recipe_break_r06:q4":13733,"sx02_recipe_heal_r07:q1":7493,"sx02_recipe_heal_r07:q2":8065,"sx02_recipe_heal_r07:q3":9886,"sx02_recipe_heal_r07:q4":12279,"sx02_recipe_tuvi_r07:q1":6761,"sx02_recipe_tuvi_r07:q2":7333,"sx02_recipe_tuvi_r07:q3":9154,"sx02_recipe_tuvi_r07:q4":11547,"sx02_recipe_body_r07:q1":7277,"sx02_recipe_body_r07:q2":7849,"sx02_recipe_body_r07:q3":8838,"sx02_recipe_body_r07:q4":10399,"sx02_recipe_break_r07:q1":8419,"sx02_recipe_break_r07:q2":8992,"sx02_recipe_break_r07:q3":10812,"sx02_recipe_break_r07:q4":13205,"sx02_recipe_heal_r08:q1":10356,"sx02_recipe_heal_r08:q2":10928,"sx02_recipe_heal_r08:q3":15462,"sx02_recipe_heal_r08:q4":20568,"sx02_recipe_tuvi_r08:q1":9762,"sx02_recipe_tuvi_r08:q2":10334,"sx02_recipe_tuvi_r08:q3":14868,"sx02_recipe_tuvi_r08:q4":19974,"sx02_recipe_body_r08:q1":9908,"sx02_recipe_body_r08:q2":10480,"sx02_recipe_body_r08:q3":12373,"sx02_recipe_body_r08:q4":14838,"sx02_recipe_break_r08:q1":14033,"sx02_recipe_break_r08:q2":14605,"sx02_recipe_break_r08:q3":19139,"sx02_recipe_break_r08:q4":21458,"sx02_recipe_heal_r09:q1":11346,"sx02_recipe_heal_r09:q2":11919,"sx02_recipe_heal_r09:q3":17443,"sx02_recipe_heal_r09:q4":23539,"sx02_recipe_tuvi_r09:q1":10752,"sx02_recipe_tuvi_r09:q2":11324,"sx02_recipe_tuvi_r09:q3":16848,"sx02_recipe_tuvi_r09:q4":22944,"sx02_recipe_body_r09:q1":10568,"sx02_recipe_body_r09:q2":11140,"sx02_recipe_body_r09:q3":13363,"sx02_recipe_body_r09:q4":16158,"sx02_recipe_break_r09:q1":16013,"sx02_recipe_break_r09:q2":16586,"sx02_recipe_break_r09:q3":22110,"sx02_recipe_break_r09:q4":26822,"sx02_recipe_heal_r10:q1":12584,"sx02_recipe_heal_r10:q2":13157,"sx02_recipe_heal_r10:q3":19919,"sx02_recipe_heal_r10:q4":27253,"sx02_recipe_tuvi_r10:q1":11990,"sx02_recipe_tuvi_r10:q2":12562,"sx02_recipe_tuvi_r10:q3":19324,"sx02_recipe_tuvi_r10:q4":26658,"sx02_recipe_body_r10:q1":11393,"sx02_recipe_body_r10:q2":11966,"sx02_recipe_body_r10:q3":14601,"sx02_recipe_body_r10:q4":17809,"sx02_recipe_break_r10:q1":18489,"sx02_recipe_break_r10:q2":19062,"sx02_recipe_break_r10:q3":25824,"sx02_recipe_break_r10:q4":33158,"sx02_recipe_heal_r11:q1":14331,"sx02_recipe_heal_r11:q2":15728,"sx02_recipe_heal_r11:q3":23411,"sx02_recipe_heal_r11:q4":32492,"sx02_recipe_tuvi_r11:q1":12087,"sx02_recipe_tuvi_r11:q2":13483,"sx02_recipe_tuvi_r11:q3":21167,"sx02_recipe_tuvi_r11:q4":30248,"sx02_recipe_body_r11:q1":13932,"sx02_recipe_body_r11:q2":15329,"sx02_recipe_body_r11:q3":18822,"sx02_recipe_body_r11:q4":23711,"sx02_recipe_break_r11:q1":19508,"sx02_recipe_break_r11:q2":20905,"sx02_recipe_break_r11:q3":28588,"sx02_recipe_break_r11:q4":37669,"sx02_recipe_heal_r12:q1":17716,"sx02_recipe_heal_r12:q2":19113,"sx02_recipe_heal_r12:q3":30181,"sx02_recipe_heal_r12:q4":42647,"sx02_recipe_tuvi_r12:q1":15472,"sx02_recipe_tuvi_r12:q2":16869,"sx02_recipe_tuvi_r12:q3":27937,"sx02_recipe_tuvi_r12:q4":40403,"sx02_recipe_body_r12:q1":16189,"sx02_recipe_body_r12:q2":17586,"sx02_recipe_body_r12:q3":22206,"sx02_recipe_body_r12:q4":28224,"sx02_recipe_break_r12:q1":26277,"sx02_recipe_break_r12:q2":27675,"sx02_recipe_break_r12:q3":38743,"sx02_recipe_break_r12:q4":51209,"sx02_recipe_heal_r13:q1":18017,"sx02_recipe_heal_r13:q2":19414,"sx02_recipe_heal_r13:q3":30633,"sx02_recipe_heal_r13:q4":43250,"sx02_recipe_tuvi_r13:q1":15910,"sx02_recipe_tuvi_r13:q2":17307,"sx02_recipe_tuvi_r13:q3":28527,"sx02_recipe_tuvi_r13:q4":41143,"sx02_recipe_body_r13:q1":17937,"sx02_recipe_body_r13:q2":19334,"sx02_recipe_body_r13:q3":24005,"sx02_recipe_body_r13:q4":30073,"sx02_recipe_break_r13:q1":36590,"sx02_recipe_break_r13:q2":37987,"sx02_recipe_break_r13:q3":49206,"sx02_recipe_break_r13:q4":61823,"sx02_recipe_heal_r14:q1":20472,"sx02_recipe_heal_r14:q2":21869,"sx02_recipe_heal_r14:q3":35545,"sx02_recipe_heal_r14:q4":50617,"sx02_recipe_tuvi_r14:q1":18366,"sx02_recipe_tuvi_r14:q2":19763,"sx02_recipe_tuvi_r14:q3":33438,"sx02_recipe_tuvi_r14:q4":48510,"sx02_recipe_body_r14:q1":19574,"sx02_recipe_body_r14:q2":20971,"sx02_recipe_body_r14:q3":26460,"sx02_recipe_body_r14:q4":33347,"sx02_recipe_break_r14:q1":43957,"sx02_recipe_break_r14:q2":45354,"sx02_recipe_break_r14:q3":59029,"sx02_recipe_break_r14:q4":74101,"sx02_recipe_heal_r15:q1":26484,"sx02_recipe_heal_r15:q2":33305,"sx02_recipe_heal_r15:q3":47568,"sx02_recipe_heal_r15:q4":68651,"sx02_recipe_tuvi_r15:q1":13529,"sx02_recipe_tuvi_r15:q2":20350,"sx02_recipe_tuvi_r15:q3":34613,"sx02_recipe_tuvi_r15:q4":55696,"sx02_recipe_body_r15:q1":38046,"sx02_recipe_body_r15:q2":44867,"sx02_recipe_body_r15:q3":54169,"sx02_recipe_body_r15:q4":70292,"sx02_recipe_break_r15:q1":34870,"sx02_recipe_break_r15:q2":41691,"sx02_recipe_break_r15:q3":55954,"sx02_recipe_break_r15:q4":77038,"sx02_recipe_heal_r16:q1":38227,"sx02_recipe_heal_r16:q2":45049,"sx02_recipe_heal_r16:q3":71055,"sx02_recipe_heal_r16:q4":103882,"sx02_recipe_tuvi_r16:q1":25272,"sx02_recipe_tuvi_r16:q2":32094,"sx02_recipe_tuvi_r16:q3":58100,"sx02_recipe_tuvi_r16:q4":90927,"sx02_recipe_body_r16:q1":45875,"sx02_recipe_body_r16:q2":52696,"sx02_recipe_body_r16:q3":65913,"sx02_recipe_body_r16:q4":85950,"sx02_recipe_break_r16:q1":70101,"sx02_recipe_break_r16:q2":76922,"sx02_recipe_break_r16:q3":102928,"sx02_recipe_break_r16:q4":127898,"sx02_recipe_heal_r17:q1":43023,"sx02_recipe_heal_r17:q2":49845,"sx02_recipe_heal_r17:q3":80647,"sx02_recipe_heal_r17:q4":118270,"sx02_recipe_tuvi_r17:q1":30068,"sx02_recipe_tuvi_r17:q2":36890,"sx02_recipe_tuvi_r17:q3":67692,"sx02_recipe_tuvi_r17:q4":105315,"sx02_recipe_body_r17:q1":49072,"sx02_recipe_body_r17:q2":55893,"sx02_recipe_body_r17:q3":70708,"sx02_recipe_body_r17:q4":92344,"sx02_recipe_break_r17:q1":84489,"sx02_recipe_break_r17:q2":91310,"sx02_recipe_break_r17:q3":122112,"sx02_recipe_break_r17:q4":159735,"sx02_recipe_heal_r18:q1":71053,"sx02_recipe_heal_r18:q2":88817,"sx02_recipe_heal_r18:q3":136556,"sx02_recipe_heal_r18:q4":199840,"sx02_recipe_tuvi_r18:q1":36351,"sx02_recipe_tuvi_r18:q2":54115,"sx02_recipe_tuvi_r18:q3":101854,"sx02_recipe_tuvi_r18:q4":167357,"sx02_recipe_body_r18:q1":114852,"sx02_recipe_body_r18:q2":132615,"sx02_recipe_body_r18:q3":160371,"sx02_recipe_body_r18:q4":199840,"sx02_recipe_break_r18:q1":113604,"sx02_recipe_break_r18:q2":131368,"sx02_recipe_break_r18:q3":179107,"sx02_recipe_break_r18:q4":199840,"sx02_recipe_heal_r19:q1":78547,"sx02_recipe_heal_r19:q2":96311,"sx02_recipe_heal_r19:q3":151544,"sx02_recipe_heal_r19:q4":224541,"sx02_recipe_tuvi_r19:q1":43845,"sx02_recipe_tuvi_r19:q2":61609,"sx02_recipe_tuvi_r19:q3":116842,"sx02_recipe_tuvi_r19:q4":189839,"sx02_recipe_body_r19:q1":119847,"sx02_recipe_body_r19:q2":137611,"sx02_recipe_body_r19:q3":167865,"sx02_recipe_body_r19:q4":215882,"sx02_recipe_break_r19:q1":136086,"sx02_recipe_break_r19:q2":153850,"sx02_recipe_break_r19:q3":209083,"sx02_recipe_break_r19:q4":249800,"sx02_recipe_heal_r20:q1":87915,"sx02_recipe_heal_r20:q2":105678,"sx02_recipe_heal_r20:q3":170279,"sx02_recipe_heal_r20:q4":252644,"sx02_recipe_tuvi_r20:q1":53213,"sx02_recipe_tuvi_r20:q2":70976,"sx02_recipe_tuvi_r20:q3":135577,"sx02_recipe_tuvi_r20:q4":217942,"sx02_recipe_body_r20:q1":126093,"sx02_recipe_body_r20:q2":143856,"sx02_recipe_body_r20:q3":177232,"sx02_recipe_body_r20:q4":228372,"sx02_recipe_break_r20:q1":164189,"sx02_recipe_break_r20:q2":181952,"sx02_recipe_break_r20:q3":246553,"sx02_recipe_break_r20:q4":312250,"sx02_recipe_heal_r21:q1":106164,"sx02_recipe_heal_r21:q2":140859,"sx02_recipe_heal_r21:q3":206778,"sx02_recipe_heal_r21:q4":307392,"sx02_recipe_tuvi_r21:q1":72045,"sx02_recipe_tuvi_r21:q2":106739,"sx02_recipe_tuvi_r21:q3":172659,"sx02_recipe_tuvi_r21:q4":273273,"sx02_recipe_body_r21:q1":390313,"sx02_recipe_body_r21:q2":390313,"sx02_recipe_body_r21:q3":390313,"sx02_recipe_body_r21:q4":390313,"sx02_recipe_break_r21:q1":134282,"sx02_recipe_break_r21:q2":168977,"sx02_recipe_break_r21:q3":234896,"sx02_recipe_break_r21:q4":335510,"sx02_recipe_heal_r22:q1":148123,"sx02_recipe_heal_r22:q2":182817,"sx02_recipe_heal_r22:q3":290696,"sx02_recipe_heal_r22:q4":433268,"sx02_recipe_tuvi_r22:q1":114003,"sx02_recipe_tuvi_r22:q2":148698,"sx02_recipe_tuvi_r22:q3":256576,"sx02_recipe_tuvi_r22:q4":399149,"sx02_recipe_body_r22:q1":434979,"sx02_recipe_body_r22:q2":469673,"sx02_recipe_body_r22:q3":487891,"sx02_recipe_body_r22:q4":487891,"sx02_recipe_break_r22:q1":260158,"sx02_recipe_break_r22:q2":294853,"sx02_recipe_break_r22:q3":402731,"sx02_recipe_break_r22:q4":487891,"sx02_recipe_heal_r23:q1":166569,"sx02_recipe_heal_r23:q2":201263,"sx02_recipe_heal_r23:q3":327437,"sx02_recipe_heal_r23:q4":488306,"sx02_recipe_tuvi_r23:q1":132587,"sx02_recipe_tuvi_r23:q2":167281,"sx02_recipe_tuvi_r23:q3":293455,"sx02_recipe_tuvi_r23:q4":454323,"sx02_recipe_body_r23:q1":516565,"sx02_recipe_body_r23:q2":551260,"sx02_recipe_body_r23:q3":609864,"sx02_recipe_body_r23:q4":609864,"sx02_recipe_break_r23:q1":406713,"sx02_recipe_break_r23:q2":441407,"sx02_recipe_break_r23:q3":567581,"sx02_recipe_break_r23:q4":609864,"sx02_recipe_heal_r24:q1":189439,"sx02_recipe_heal_r24:q2":224133,"sx02_recipe_heal_r24:q3":373177,"sx02_recipe_heal_r24:q4":556916,"sx02_recipe_tuvi_r24:q1":155457,"sx02_recipe_tuvi_r24:q2":190151,"sx02_recipe_tuvi_r24:q3":339195,"sx02_recipe_tuvi_r24:q4":522934,"sx02_recipe_body_r24:q1":531812,"sx02_recipe_body_r24:q2":566506,"sx02_recipe_body_r24:q3":639317,"sx02_recipe_body_r24:q4":746823,"sx02_recipe_break_r24:q1":498193,"sx02_recipe_break_r24:q2":532887,"sx02_recipe_break_r24:q3":681931,"sx02_recipe_break_r24:q4":762330,"sx02_recipe_heal_r25:q1":218026,"sx02_recipe_heal_r25:q2":252720,"sx02_recipe_heal_r25:q3":430352,"sx02_recipe_heal_r25:q4":642677,"sx02_recipe_tuvi_r25:q1":184044,"sx02_recipe_tuvi_r25:q2":218738,"sx02_recipe_tuvi_r25:q3":396370,"sx02_recipe_tuvi_r25:q4":608695,"sx02_recipe_body_r25:q1":550870,"sx02_recipe_body_r25:q2":585564,"sx02_recipe_body_r25:q3":667904,"sx02_recipe_body_r25:q4":784939,"sx02_recipe_break_r25:q1":612542,"sx02_recipe_break_r25:q2":647236,"sx02_recipe_break_r25:q3":824867,"sx02_recipe_break_r25:q4":952912,"sx02_recipe_heal_r26:q1":304086,"sx02_recipe_heal_r26:q2":409965,"sx02_recipe_heal_r26:q3":602473,"sx02_recipe_heal_r26:q4":900859,"sx02_recipe_tuvi_r26:q1":127735,"sx02_recipe_tuvi_r26:q2":233614,"sx02_recipe_tuvi_r26:q3":426122,"sx02_recipe_tuvi_r26:q4":724508,"sx02_recipe_body_r26:q1":940438,"sx02_recipe_body_r26:q2":1046317,"sx02_recipe_body_r26:q3":1181072,"sx02_recipe_body_r26:q4":1191140,"sx02_recipe_break_r26:q1":458492,"sx02_recipe_break_r26:q2":564371,"sx02_recipe_break_r26:q3":756878,"sx02_recipe_break_r26:q4":1055265,"sx02_recipe_heal_r27:q1":440797,"sx02_recipe_heal_r27:q2":546676,"sx02_recipe_heal_r27:q3":875894,"sx02_recipe_heal_r27:q4":1310990,"sx02_recipe_tuvi_r27:q1":264446,"sx02_recipe_tuvi_r27:q2":370325,"sx02_recipe_tuvi_r27:q3":699543,"sx02_recipe_tuvi_r27:q4":1134639,"sx02_recipe_body_r27:q1":1031578,"sx02_recipe_body_r27:q2":1137457,"sx02_recipe_body_r27:q3":1317782,"sx02_recipe_body_r27:q4":1488925,"sx02_recipe_break_r27:q1":1005334,"sx02_recipe_break_r27:q2":1111213,"sx02_recipe_break_r27:q3":1440431,"sx02_recipe_break_r27:q4":1488925,"sx02_recipe_heal_r28:q1":496781,"sx02_recipe_heal_r28:q2":602661,"sx02_recipe_heal_r28:q3":987713,"sx02_recipe_heal_r28:q4":1478645,"sx02_recipe_tuvi_r28:q1":320568,"sx02_recipe_tuvi_r28:q2":426447,"sx02_recipe_tuvi_r28:q3":811500,"sx02_recipe_tuvi_r28:q4":1302431,"sx02_recipe_body_r28:q1":1209375,"sx02_recipe_body_r28:q2":1315254,"sx02_recipe_body_r28:q3":1514190,"sx02_recipe_body_r28:q4":1819006,"sx02_recipe_break_r28:q1":1228861,"sx02_recipe_break_r28:q2":1334740,"sx02_recipe_break_r28:q3":1719792,"sx02_recipe_break_r28:q4":1861156,"sx02_recipe_heal_r29:q1":566575,"sx02_recipe_heal_r29:q2":672454,"sx02_recipe_heal_r29:q3":1127300,"sx02_recipe_heal_r29:q4":1688024,"sx02_recipe_tuvi_r29:q1":390361,"sx02_recipe_tuvi_r29:q2":496240,"sx02_recipe_tuvi_r29:q3":951086,"sx02_recipe_tuvi_r29:q4":1511811,"sx02_recipe_body_r29:q1":1255904,"sx02_recipe_body_r29:q2":1361783,"sx02_recipe_body_r29:q3":1583984,"sx02_recipe_body_r29:q4":1912064,"sx02_recipe_break_r29:q1":1508034,"sx02_recipe_break_r29:q2":1613913,"sx02_recipe_break_r29:q3":2068758,"sx02_recipe_break_r29:q4":2326445,"sx02_recipe_heal_r30:q1":566575,"sx02_recipe_heal_r30:q2":672454,"sx02_recipe_heal_r30:q3":1127300,"sx02_recipe_heal_r30:q4":1688024,"sx02_recipe_tuvi_r30:q1":390361,"sx02_recipe_tuvi_r30:q2":496240,"sx02_recipe_tuvi_r30:q3":951086,"sx02_recipe_tuvi_r30:q4":1511811,"sx02_recipe_body_r30:q1":1255904,"sx02_recipe_body_r30:q2":1361783,"sx02_recipe_body_r30:q3":1583984,"sx02_recipe_body_r30:q4":1912064}

func r24_funded_jobs_enabled(state: SimulationState) -> bool:
    return state != null and state.sect.economy_a_enabled \
        and bool(state.sect.economy_a_policy.get("r24_funded_jobs",false))

# Only new normal V2 production must have an authored funded quote. The -1
# sentinel is still valid for legacy in-flight settlement and unpaid self-study.
# Keep that distinction at producer admission, not in generic cash admission.
func r24_production_quote_required(state: SimulationState, worker: DiscipleState) -> bool:
    return r24_funded_jobs_enabled(state) and worker != null \
        and DiscipleRealmProgressV2.owns_v2_progression(worker) \
        and not bool(state.sect.economy_a_policy.get("sx_v55_bulk_production",false))

func r24_quote_cents(state: SimulationState, worker: DiscipleState,
        profession: StringName, content_id: String, quality: int = 0) -> int:
    if not r24_funded_jobs_enabled(state) or worker == null \
            or bool(state.sect.economy_a_policy.get("sx_v55_bulk_production",false)):
        return -1
    var cap := int(R24_RECIPE_WAGE_CENTS.get("%s:q%d" % [content_id,quality],-1)) if quality > 0 \
        else int(R24_SOURCE_WAGE_CENTS.get(content_id,-1))
    if cap < 0:
        return -1
    var level := WorkforceSystem.new().profession_level_for_state(state,worker,profession)
    return r24_bounded_wage_cents(cap,level)

# Prospective funded contracts only. The legacy wage-per-batch floor remains
# authoritative for sentinel/old jobs, but cannot override an authored R24 cap.
# Never mutate an admitted job's frozen entitlement or its fractional carry.
static func r24_bounded_wage_cents(cap_cents: int, level: int) -> int:
    if cap_cents < 0:
        return -1
    var share := 100 if level >= 500 else (95 if level >= 250 else (90 if level >= 100 else (85 if level >= 25 else 80)))
    return int(cap_cents*share/100)

func r24_recipe_wage_reference_cents(state: SimulationState, content_id: String, quality: int, level: int) -> int:
    if not r24_funded_jobs_enabled(state) or bool(state.sect.economy_a_policy.get("sx_v55_bulk_production",false)):
        return -1
    return r24_bounded_wage_cents(int(R24_RECIPE_WAGE_CENTS.get("%s:q%d"%[content_id,quality],-1)),level)

# New explicitly bounded services do not inherit the legacy minimum batch
# wage; otherwise tiny delivered batches could exceed their authorized cap.
func r24_service_wage_cents(state: SimulationState, worker: DiscipleState, profession: StringName, cap_cents: int) -> int:
    if not r24_funded_jobs_enabled(state) or worker == null or cap_cents <= 0 or not WorkforceSystem.VALID_PROFESSIONS.has(profession):
        return -1
    var level := WorkforceSystem.new().profession_level_for_state(state,worker,profession)
    return r24_bounded_wage_cents(cap_cents,level)

# Reserved wage remains in treasury, but cannot finance a second task or a
# purchase. Scan the canonical pending jobs/plots, never a shadow ledger.
# Exclude only the job currently being settled. Old jobs have no reservation.
func r24_reserved_wages(state: SimulationState, exclude_job_id: String = "") -> int:
    if state == null or not state.sect.economy_a_enabled:
        return 0
    var total := 0
    for value in state.buildings.values():
        if not value is BuildingState:
            continue
        var data: Dictionary = (value as BuildingState).production_state
        for key in ["jobs","economy_a_jobs","plots"]:
            var rows = data.get(key,[])
            if not rows is Array:
                continue
            for raw in rows:
                if not raw is Dictionary:
                    continue
                var id := str(raw.get("job_id",raw.get("economy_a_wage_job_id","")))
                var cents := int(raw.get("r24_wage_cents",-1))
                var mentor_cents := int(raw.get("r24_mentor_wage_cents",-1))
                var mentor_job := id+":mentor"
                if not id.is_empty() and mentor_cents >= 0 and mentor_job != exclude_job_id and not state.sect.economy_a_receipts.has("wage:"+mentor_job):
                    total += int((mentor_cents+99)/100)
                if id.is_empty() or id == exclude_job_id or cents < 0 \
                        or state.sect.economy_a_receipts.has("wage:"+id):
                    continue
                total += int((cents+99)/100)
    # Reserve the existing maximum escort slot until terminal settlement.
    for raw_run in state.sect.v2_pve_active_runs:
        var encounter := str(raw_run)
        var trip: Dictionary = state.sect.economy_a_receipts.get("pve-trip:"+encounter,{})
        var escort_id := "formation-escort:"+encounter
        if str(trip.get("status","")) == "active" and escort_id != exclude_job_id and not state.sect.economy_a_receipts.has("wage:"+escort_id):
            total += maxi(0,int(trip.get("formation_sect_reserved",0)))
    var dispatch := r7_active_dispatch(state)
    if not dispatch.is_empty() and str(dispatch.get("job_id","")) != exclude_job_id and not state.sect.economy_a_receipts.has("wage:"+str(dispatch.get("job_id",""))):
        total += int((maxi(0,int(dispatch.get("wage_cents",0)))+99)/100)
    var expedition := r10_active_expedition(state)
    if not expedition.is_empty():
        # Reserve downstream wage headroom until delivery or recall.
        total += int((maxi(0,int(expedition.get("downstream_wage_cents",0)))+99)/100)
        for role in ["gather","haul"]:
            var id := str(expedition["job_id"])+":"+str(role)
            if id != exclude_job_id and not state.sect.economy_a_receipts.has("wage:"+id):
                total += int((maxi(0,int(expedition.get(role+"_wage",0)))+99)/100)
    return total

func r24_available_cash(state: SimulationState, exclude_job_id: String = "",
        include_arrears: bool = true) -> int:
    if state == null:
        return 0
    var reserved := r24_reserved_wages(state,exclude_job_id)
    var debt := int(unpaid_work_wages(state).get("total",0)) if include_arrears else 0
    # Disabling new funded orders cannot erase earned outstanding obligations.
    # Preserve legacy no-reservation behavior when there is no funded liability.
    if not r24_funded_jobs_enabled(state) and reserved == 0 and debt == 0:
        return state.sect.spirit_stones
    var floor_cash := maxi(0,int(state.sect.economy_a_policy.get("sect_pay_reserve",0)))
    return maxi(0,state.sect.spirit_stones-reserved-floor_cash-debt)

func r24_can_admit(state: SimulationState, wage_cents: int, extra_cost: int = 0) -> bool:
    if state == null or wage_cents < -1 or extra_cost < 0:
        return false
    # -1 is the historical no-frozen-wage sentinel, not a free extra-cost bypass.
    if wage_cents == -1:
        return r24_available_cash(state) >= extra_cost
    return r24_available_cash(state) >= extra_cost+int((wage_cents+99)/100)

# Owner-directed prospective real labor source. 1 LT per active second.
# Never pay a clock tick alone. Real producer admission freezes the active
# time and terminal output/accepted work owns the sole wage receipt.
const LABOR_TAX_PCT := 30
const LABOR_QUALITY_PCT := [0,0,10,25,50]
const LABOR_GEAR_QUALITY_PCT := [0,0,5,10,25,35,50]
const LABOR_MAX_SECONDS := 2592000

func live_labor_enabled(state: SimulationState, worker: DiscipleState) -> bool:
    return r24_funded_jobs_enabled(state) and state.runtime_last_wall_unix > 0 \
        and state.sect.v2_training_enabled and SectHallSystemV1.installed(state) \
        and SX01PillPolicy.active(state) and worker != null \
        and DiscipleRealmProgressV2.owns_v2_progression(worker) \
        and not bool(state.sect.economy_a_policy.get("sx_v55_bulk_production",false))

func labor_snapshot(state: SimulationState, worker: DiscipleState,
        profession: StringName, seconds: int, premium: bool = false, premium_reference_cents: int = 0) -> Dictionary:
    if not live_labor_enabled(state,worker) or not WorkforceSystem.VALID_PROFESSIONS.has(profession) \
            or seconds <= 0 or seconds > LABOR_MAX_SECONDS:
        return {}
    return {"version":2,"worker_id":str(worker.id),"profession":str(profession),
        "seconds":seconds,"tax_pct":clampi(int(state.sect.economy_a_policy.get("labor_tax_pct",LABOR_TAX_PCT)),0,100),"premium":premium,
        "worker_realm":clampi(int(worker.v2_realm_progress.get("cultivation",{}).get("realm",1)),1,30),
        "premium_reference_lt":clampi(int(premium_reference_cents/100),0,LABOR_MAX_SECONDS) if premium else 0}

# A Sect-funded specialist uses existing active seconds and tax, but
# transfers real treasury cash instead of issuing new currency.
func sect_specialist_contract(state: SimulationState, worker: DiscipleState, profession: StringName, seconds: int) -> Dictionary:
    if profession not in [WorkforceSystem.PROF_TALISMAN,WorkforceSystem.PROF_FORMATION]:
        return {}
    var contract := labor_snapshot(state,worker,profession,seconds)
    if not contract.is_empty():
        contract["treasury_funded"] = true
    return contract

func labor_delivery_preview(state: SimulationState, worker: DiscipleState, job_id: String,
        contract: Dictionary, quality: int = 1, other_sect_credit: int = 0) -> Dictionary:
    if contract.is_empty():
        return {"ok":true}
    var version := int(contract.get("version",0))
    var tax_pct := int(contract.get("tax_pct",-1))
    var profession := StringName(str(contract.get("profession","")))
    var premiums: Array = LABOR_GEAR_QUALITY_PCT if version == 2 and profession == WorkforceSystem.PROF_FORGING else LABOR_QUALITY_PCT
    if state == null or not state.sect.economy_a_enabled or worker == null or job_id.is_empty() \
            or not state.disciples.has(worker.id) or str(contract.get("worker_id","")) != str(worker.id) \
            or version not in [1,2] or tax_pct < 0 or tax_pct > 100 or (version == 1 and tax_pct != LABOR_TAX_PCT) \
            or not WorkforceSystem.VALID_PROFESSIONS.has(profession) \
            or quality < 1 or quality >= premiums.size() or other_sect_credit < 0:
        return {"ok":false,"reason":"invalid_labor_contract"}
    if state.sect.economy_a_receipts.has("wage:"+job_id):
        return {"ok":false,"reason":"labor_already_settled"}
    var seconds := int(contract.get("seconds",0))
    if seconds <= 0 or seconds > LABOR_MAX_SECONDS:
        return {"ok":false,"reason":"invalid_labor_seconds"}
    var reference := int(contract.get("premium_reference_lt",0))
    if reference < 0 or reference > LABOR_MAX_SECONDS:
        return {"ok":false,"reason":"invalid_labor_premium_reference"}
    # Base remains exactly one LT per frozen active second. Quality reward
    # uses the higher of active work and the pre-existing bounded quote.
    # No new reference means the original time-only premium, including
    # historical v1/v2 jobs. The actual output quality still decides the rate.
    var bonus := int(maxi(seconds,reference)*int(premiums[quality])/100) if bool(contract.get("premium",false)) else 0
    if contract.has("quality_mix"):
        var mix: Array = contract.get("quality_mix",[])
        if profession != WorkforceSystem.PROF_ALCHEMY or not bool(contract.get("premium",false)) or mix.size() != 4:
            return {"ok":false,"reason":"invalid_labor_quality_mix"}
        var count := 0
        var weighted := 0
        var highest := 0
        for index in range(4):
            var amount := int(mix[index])
            if amount < 0 or amount > 1000000 or float(mix[index]) != float(amount):
                return {"ok":false,"reason":"invalid_labor_quality_count"}
            count += amount
            weighted += amount*int(LABOR_QUALITY_PCT[index+1])
            if amount > 0:
                highest = index+1
        if count <= 0 or count > 1000000 or highest != quality:
            return {"ok":false,"reason":"invalid_labor_quality_total"}
        bonus = int(float(maxi(seconds,reference))*float(weighted)/float(100*count))
    var gross := seconds+bonus
    var numerator := gross*tax_pct+clampi(int(worker.metrics.get("labor_tax_carry",0)),0,99)
    var tax := int(numerator/100)
    var net := gross-tax
    if bool(contract.get("treasury_funded",false)):
        if profession not in [WorkforceSystem.PROF_TALISMAN,WorkforceSystem.PROF_FORMATION] or bool(contract.get("premium",false)) or r24_available_cash(state,job_id) < gross:
            return {"ok":false,"reason":"specialist_treasury_unfunded"}
    if worker.spirit_stones > V2_MAX_STONES-net or state.sect.spirit_stones > V2_MAX_STONES-tax-other_sect_credit:
        return {"ok":false,"reason":"labor_money_overflow"}
    return {"ok":true,"base":seconds,"bonus":bonus,"gross":gross,"tax":tax,
        "net":net,"carry":numerator%100}

# Same wage receipt namespace, NOT an additional salary. Legacy contracts
# have no snapshot and retain their originally reserved treasury wages.
func settle_production_income(state: SimulationState, worker: DiscipleState, job_id: String,
        frozen_cents: int, delivered: Dictionary, contract: Dictionary, quality: int = 1) -> Dictionary:
    if contract.is_empty():
        return settle_work_wage(state,worker,job_id,frozen_cents,delivered)
    if state == null or worker == null:
        return {"ok":false,"reason":"invalid_labor_context"}
    var receipt_id := "wage:"+job_id
    if state.sect.economy_a_receipts.has(receipt_id):
        var previous: Dictionary = state.sect.economy_a_receipts[receipt_id]
        if str(previous.get("worker_id","")) != str(worker.id) or not R24EarnedGear.persisted_values_match(previous.get("labor_contract",{}),contract) or int(previous.get("labor_quality",-1)) != quality:
            return {"ok":false,"reason":"conflicting_labor_replay"}
        return {"ok":true,"already_settled":true,"receipt":previous.duplicate(true)}
    var result := labor_delivery_preview(state,worker,job_id,contract,quality)
    if not bool(result.get("ok",false)):
        return result
    var funded := bool(contract.get("treasury_funded",false))
    if funded:
        state.sect.spirit_stones -= int(result["gross"])
    state.sect.spirit_stones += int(result["tax"])
    worker.spirit_stones += int(result["net"])
    worker.metrics["labor_tax_carry"] = int(result["carry"])
    # Executable NPC quote at delivery, not earned cash or inventory valuation.
    var output_quote_lt := 0
    var input_quote_lt := 0
    var unpriced_output_units := 0
    var outputs_v3: Dictionary = delivered.get("outputs_v3",{})
    var inputs_v3: Dictionary = delivered.get("inputs_v3",{})
    for resource in delivered.get("outputs",{}):
        if outputs_v3.has(str(resource)):
            continue # whole-lot read projection, not another delivery
        var quantity := maxi(0,int(delivered["outputs"][resource]))
        var price := market_sell_price(StringName(str(resource)),state)
        if price > 0:
            output_quote_lt += quantity*price
        else:
            unpriced_output_units += quantity
    for resource in outputs_v3:
        var id := StringName(resource)
        var scale := WarehouseSystem.v3_unit_scale(id)
        var amount := maxi(0,int(outputs_v3[resource]))
        var price := market_sell_price(id,state)
        if scale > 0 and price > 0:
            output_quote_lt += floori(float(amount)*float(price)/float(scale))
        elif scale > 0:
            unpriced_output_units += ceili(float(amount)/float(scale))
    for resource in delivered.get("inputs",{}):
        if not inputs_v3.has(str(resource)):
            input_quote_lt += maxi(0,int(delivered["inputs"][resource]))*maxi(0,market_purchase_price(state,StringName(str(resource))))
    for resource in inputs_v3:
        var id := StringName(resource)
        var scale := WarehouseSystem.v3_unit_scale(id)
        if scale > 0:
            input_quote_lt += ceili(float(maxi(0,int(inputs_v3[resource])))*float(maxi(0,market_purchase_price(state,id)))/float(scale))
    var receipt := {"kind":"wage","job_id":job_id,"worker_id":str(worker.id),
        "paid":0,"due":0,"tick":state.tick,"delivery":delivered.duplicate(true),
        "output_npc_sell_quote_lt":output_quote_lt,"input_npc_buy_quote_lt":input_quote_lt,"unpriced_output_units":unpriced_output_units,
        "frozen_wage_cents":0,"labor_contract":contract.duplicate(true),
        "labor_base":int(result["base"]),"labor_bonus":int(result["bonus"]),
        "labor_gross":int(result["gross"]),"labor_tax":int(result["tax"]),
        "labor_worker_net":int(result["net"]),"labor_quality":quality}
    if funded:
        receipt["treasury_debit"] = int(result["gross"])
        receipt["treasury_net_cost"] = int(result["net"])
    state.sect.economy_a_receipts[receipt_id] = receipt
    state.sect.economy_a_event_count += 1
    return {"ok":true,"already_settled":false,"receipt":receipt.duplicate(true)}

func settle_work_wage(state: SimulationState, worker: DiscipleState, job_id: String,
        frozen_cents: int = -1, delivered: Dictionary = {}) -> Dictionary:
    if state == null or not state.sect.economy_a_enabled or worker == null or job_id.is_empty():
        return {"ok":false,"reason":"invalid_wage_context"}
    var receipt_id := "wage:%s" % job_id
    if state.sect.economy_a_receipts.has(receipt_id):
        return {"ok":true,"already_settled":true,"receipt":state.sect.economy_a_receipts[receipt_id]}
    var wage := maxi(int(state.sect.economy_a_policy.get("wage_per_batch",2)),0)
    var reserve := maxi(int(state.sect.economy_a_policy.get("sect_pay_reserve",0)),0)
    var available := mini(maxi(0,state.sect.spirit_stones-reserve),r24_available_cash(state,job_id,false))
    if frozen_cents >= 0:
        var carry := clampi(int(worker.metrics.get("r24_wage_fraction_cents",0)),0,99)
        var total_cents := frozen_cents+carry
        wage = int(total_cents/100)
        worker.metrics["r24_wage_fraction_cents"] = total_cents%100
    var paid := wage if available >= wage and worker.spirit_stones <= V2_MAX_STONES - wage else 0
    if paid > 0:
        state.sect.spirit_stones -= paid
        worker.spirit_stones += paid
    var receipt := {"kind":"wage","job_id":job_id,"worker_id":str(worker.id),"paid":paid,"due":wage,"tick":state.tick}
    # Optional actual delivered-work evidence, attached at original settlement.
    # No separate currency ledger, no inferred output on a legacy replay.
    if not delivered.is_empty():
        receipt["delivery"] = delivered.duplicate(true)
        receipt["frozen_wage_cents"] = frozen_cents
    state.sect.economy_a_receipts[receipt_id] = receipt
    state.sect.economy_a_event_count += 1
    return {"ok":true,"already_settled":false,"receipt":receipt.duplicate(true)}


# W2 debt foundation: use persisted receipts, not a second SaveService ledger.
# Original wage receipts remain immutable; late payments belong to today's cashflow.
func unpaid_work_wages(state: SimulationState) -> Dictionary:
    if state == null or not state.sect.economy_a_enabled:
        return {"total":0,"entries":[]}
    var receipts: Dictionary = state.sect.economy_a_receipts
    var later_paid: Dictionary = {}
    for raw in receipts.values():
        if not (raw is Dictionary) or str(raw.get("kind","")) != "wage_arrears_payment":
            continue
        for raw_line in raw.get("lines",[]):
            if not (raw_line is Dictionary):
                continue
            var source := str(raw_line.get("wage_receipt_id",""))
            if not source.is_empty():
                later_paid[source] = maxi(0,int(later_paid.get(source,0))) + maxi(0,int(raw_line.get("paid",0)))
    var keys: Array = receipts.keys()
    keys.sort()
    var entries: Array = []
    var total := 0
    for raw_id in keys:
        var wage_id := str(raw_id)
        var original = receipts[raw_id]
        if not (original is Dictionary) or str(original.get("kind","")) != "wage":
            continue
        var due := maxi(0,int(original.get("due",0)))
        var credited := maxi(0,int(original.get("paid",0))) + maxi(0,int(later_paid.get(wage_id,0)))
        var remaining := maxi(0,due-credited)
        if remaining <= 0:
            continue
        var worker_id := StringName(original.get("worker_id",""))
        if not state.disciples.has(worker_id):
            continue
        entries.append({"wage_receipt_id":wage_id,"worker_id":str(worker_id),
            "remaining":remaining,"tick":int(original.get("tick",0))})
        total += remaining
    return {"total":total,"entries":entries}

# A real treasury-to-disciple transfer; no Stone creation or retroactive salary.
# Stable request_id prevents a second debit across cold Save/Load and retries.
func pay_work_wage_arrears(state: SimulationState, request_id: String) -> Dictionary:
    if state == null or not state.sect.economy_a_enabled:
        return {"ok":false,"reason":"economy_a_disabled"}
    if request_id.is_empty() or request_id.length() > 120:
        return {"ok":false,"reason":"invalid_request_id"}
    var receipt_id := "wage-arrears:%s" % request_id
    if state.sect.economy_a_receipts.has(receipt_id):
        var existing = state.sect.economy_a_receipts[receipt_id]
        if not (existing is Dictionary) or str(existing.get("kind","")) != "wage_arrears_payment":
            return {"ok":false,"reason":"conflicting_arrears_replay"}
        return {"ok":true,"already_settled":true,"receipt":existing.duplicate(true)}
    var reserve := maxi(0,int(state.sect.economy_a_policy.get("sect_pay_reserve",0)))
    var available := mini(maxi(0,state.sect.spirit_stones-reserve),r24_available_cash(state,"",false))
    var entries: Array = unpaid_work_wages(state).get("entries",[])
    # ECO-04: preflight ALL r1/r2 W2 rows before changing ANY wallet.
    # Old Economy-A wage arrears have no W2 evidence and retain full payment.
    var r12_contexts: Dictionary = {}
    for item in entries:
        var wage_id := str(item.get("wage_receipt_id",""))
        var original = state.sect.economy_a_receipts.get(wage_id,{})
        if not (original is Dictionary):
            return {"ok":false,"reason":"invalid_wage_receipt"}
        if not original.has("w2_floor"):
            continue
        var job_id := str(original.get("job_id",""))
        var income = state.sect.economy_a_receipts.get("sxv55-work:"+job_id,{})
        if not (income is Dictionary) or str(income.get("kind","")) != "sx_v55_work_income" \
                or str(income.get("job_id","")) != job_id \
                or str(income.get("worker_id","")) != str(item.get("worker_id","")) \
                or int(income.get("gross",-1)) != int(original.get("gross",-2)) \
                or int(original.get("due",-1)) != maxi(
                    int(original.get("w2_floor",0))-int(original.get("gross",0)),0):
            return {"ok":false,"reason":"unverified_r12_wage_arrears"}
        var site := str(income.get("site",""))
        if not SX_V55_R12_TAX.has(site):
            return {"ok":false,"reason":"unverified_r12_tax_site"}
        var pct := int(income.get("tax_pct",SX_V55_R12_TAX[site]))
        if pct < 0 or pct > 100:
            return {"ok":false,"reason":"invalid_r12_tax_percent"}
        r12_contexts[wage_id] = {"gross":int(original.get("gross",0)),
            "due":int(original.get("due",0)),"tax_pct":pct}
    var paid_lines: Array = []
    var spent := 0
    var cleared := 0
    var withheld := 0
    for item in entries:
        if available <= 0:
            break
        var worker_id := StringName(item.get("worker_id",""))
        if not state.disciples.has(worker_id):
            continue
        var worker: DiscipleState = state.disciples[worker_id]
        var room := maxi(0,V2_MAX_STONES-worker.spirit_stones)
        var payment := mini(int(item.get("remaining",0)),mini(available,room))
        if payment <= 0:
            continue
        var wage_id := str(item.get("wage_receipt_id",""))
        var tax_on_late_w2 := 0
        if r12_contexts.has(wage_id):
            var r12: Dictionary = r12_contexts[wage_id]
            # Tax on actual funded topup, with cumulative rounding:
            # splitting 1000 LT into 1-LT requests cannot evade T2.
            var gross := int(r12["gross"])
            var already_funded := int(r12["due"])-int(item.get("remaining",0))
            var pct := int(r12["tax_pct"])
            tax_on_late_w2 = int((gross+already_funded+payment)*pct/100) \
                -int((gross+already_funded)*pct/100)
        var net_paid := payment-tax_on_late_w2
        available -= payment # Funding must exist for gross W2 liability.
        cleared += payment
        withheld += tax_on_late_w2
        spent += net_paid
        worker.spirit_stones += net_paid
        paid_lines.append({"wage_receipt_id":wage_id,
            "worker_id":str(worker_id),"paid":payment,
            "net_paid":net_paid,"tax_withheld":tax_on_late_w2})
    if cleared <= 0:
        return {"ok":false,"reason":"no_payable_arrears_or_funds"}
    state.sect.spirit_stones -= spent
    var receipt := {"kind":"wage_arrears_payment","request_id":request_id,
        "paid":spent,"gross_cleared":cleared,"tax_withheld":withheld,
        "lines":paid_lines,"tick":state.tick}
    state.sect.economy_a_receipts[receipt_id] = receipt
    state.sect.economy_a_event_count += 1
    return {"ok":true,"already_settled":false,"receipt":receipt.duplicate(true)}

# Resource-sale income is earned against Warehouse stock. The NPC also
# stocks one paid Tầm Mạch Bàn per day for the real Mine Lv10+ gates.
# Selling building components back would enable artificial market recycling.
# V5.7: paid NPC route for EXISTING registered Body-gate ingredients.
# Prices are pilot base values; market markup is applied by the live buyer.
# These cannot be sold back to the NPC; no exploitative buy->sell loop.
const V57_BODY_GATE_BASE_PRICES := {
    "thanh_linh_thao":6,
    "tinh_lang_bi":10,
    "tu_van_thao":16,
    "linh_tuy":14,
    "huyet_linh_sam":120,
    "huyet_thu_tinh_huyet":180,
    "kim_cot_thao":350,
    "linh_thu_cot_ngoc":600,
    "tien_tuy_lien":1500,
    "tien_thu_chan_cot":2500,
    "bat_hoai_tuy_dich":6500,
    "dai_la_kim_cot":9500,
    "than_mach_tinh":23000,
    "than_thu_cot":38000,
    "hon_don_tuy_hoa":125000,
    "bat_diet_than_cot":195000,
    "an_nhan_gioi":9000,
    "an_tien_gioi":380000,
    "an_than_gioi":9500000
}
const V57_BODY_GATE_DAILY_STOCK := 40

static func body_gate_source_available(state: SimulationState, source_realm: int) -> bool:
    if state == null or not state.sect.economy_a_enabled or source_realm < 1 or source_realm > 29:
        return false
    var recipe := DiscipleBodyGateContentV2.recipe(source_realm)
    if recipe.is_empty():
        return false
    var registry := ResourceRegistry.new()
    for field in ["main_id","aux_id"]:
        var item_id := str(recipe.get(field,""))
        if not V57_BODY_GATE_BASE_PRICES.has(item_id) or not registry.has(StringName(item_id)):
            return false
    var seal_id := str(recipe.get("seal_id",""))
    return seal_id.is_empty() or (
        V57_BODY_GATE_BASE_PRICES.has(seal_id) and registry.has(StringName(seal_id))
    )

const V2_MARKET_SELLABLE := ["linh_moc", "thanh_thiet", "thanh_linh_thao", "linh_coc", "huyen_thiet", "tinh_lang_bi"]
const V2_MARKET_CATALOG := ["linh_moc","thanh_thiet","thanh_linh_thao","linh_coc","huyen_thiet","tam_mach_ban","linh_tuyen_chi_tam_manh","tinh_lang_bi","tu_van_thao","linh_tuy","huyet_linh_sam","huyet_thu_tinh_huyet","kim_cot_thao","linh_thu_cot_ngoc","tien_tuy_lien","tien_thu_chan_cot","bat_hoai_tuy_dich","dai_la_kim_cot","than_mach_tinh","than_thu_cot","hon_don_tuy_hoa","bat_diet_than_cot","an_nhan_gioi","an_tien_gioi","an_than_gioi"]
# A second earned source for the 100-fragment Field heart beyond rare actual
# harvest drops. Each fragment is paid, is never resellable to this NPC, and
# conversion still needs 100 real owned fragments.
const V2_MARKET_DAILY_SPECIAL_STOCK := {"tam_mach_ban": 1, "linh_tuyen_chi_tam_manh": 20}

# Merchant stock is separate from the Sect Warehouse and legacy P2 market.
# Daily replenishment uses the canonical simulation tick; existing stock from
# player sales survives until purchased.
func sync_market_day(state: SimulationState) -> void:
    if state == null or not state.sect.economy_a_enabled:
        return
    var day := int(state.tick / V2_DAY_TICKS)
    if state.sect.economy_a_market_stock_day == day:
        return
    var target := maxi(int(state.sect.economy_a_policy.get("market_stock_target",20)),0)
    for raw_id in V2_MARKET_CATALOG:
        var restock_target := V57_BODY_GATE_DAILY_STOCK if V57_BODY_GATE_BASE_PRICES.has(raw_id) else int(V2_MARKET_DAILY_SPECIAL_STOCK.get(raw_id,target))
        state.sect.economy_a_market_stock[raw_id] = maxi(
            int(state.sect.economy_a_market_stock.get(raw_id,0)),restock_target)
    state.sect.economy_a_market_stock_day = day
    state.sect.economy_a_market_units_bought = 0
    if state.sect.economy_a_market_day != day:
        state.sect.economy_a_market_day = day
        state.sect.economy_a_market_units_sold = 0

# ECO-03: read-only affordability quote. This does NOT reserve or debit any
# money, does not create a seed/item, and does not promise future wages:
# actual wage settlement at harvest is authoritative, including arrears.
func field_seed_preflight_v1(state: SimulationState, crop_id: StringName) -> Dictionary:
    var registry := SpiritCropRegistry.new()
    if state == null or not state.sect.p3_7_resources_enabled or not registry.has(crop_id):
        return {"ok":false,"reason":"unauthored_or_unavailable_crop"}
    var cost := registry.cost(crop_id)
    if cost <= 0:
        return {"ok":false,"reason":"invalid_crop_cost"}
    var cash := state.sect.spirit_stones
    var free_cash := r24_available_cash(state)
    var wage_due := maxi(int(state.sect.economy_a_policy.get("wage_per_batch",2)),0) \
        if state.sect.economy_a_enabled else 0
    var reserve := maxi(int(state.sect.economy_a_policy.get("sect_pay_reserve",0)),0)
    var after_seed := maxi(0,cash-cost)
    var expected_unfunded_wage := maxi(0,wage_due-maxi(0,after_seed-reserve))
    return {
        "ok":free_cash >= cost,
        "reason":"" if free_cash >= cost else "insufficient_spirit_stones",
        "crop_id":str(crop_id),"cost":cost,
        "sect_cash":cash,"cash_after_seed":after_seed,
        "spendable_cash":free_cash,"spendable_after_seed":maxi(0,free_cash-cost),
        "wage_due_estimate":wage_due,
        "wage_unfunded_if_no_new_income":expected_unfunded_wage
    }

# Called only after canonical building payment succeeds. This is accounting
# evidence, never a second debit or authority to construct/upgrade a site.
func record_capital_payment(state: SimulationState, operation_id: String, site_id: String, kind: String, cost: Dictionary) -> void:
    if state == null or not state.sect.economy_a_enabled or operation_id.is_empty() or kind not in ["building_upgrade","production_annex","forge_construction","forge_upgrade","production_fee"]:
        return
    var receipt_id := "capital:"+operation_id
    if state.sect.economy_a_receipts.has(receipt_id):
        return
    var amount := maxi(0,int(cost.get("spirit_stones",0)))
    var materials := cost.duplicate(true)
    materials.erase("spirit_stones")
    state.sect.economy_a_receipts[receipt_id] = {"kind":kind,"site_id":site_id,"cost":amount,
        "materials":materials,"day":int(state.tick/V2_DAY_TICKS),"tick":state.tick}
    state.sect.economy_a_event_count += 1

# Native integration, not a second economy. Existing live funded saves
# get missing defaults once; explicit field/mode choices are preserved.
const R12_LIVE_KEY := "r12_live_consumers"

func install_r12_live_consumers(state: SimulationState) -> bool:
    if not r24_funded_jobs_enabled(state) or BuildingSystem.new().sx_v55_bulk_enabled(state):
        return false
    var hall := _r7_dispatch_hall(state)
    if hall == null:
        return false
    if bool(hall.production_state.get(R12_LIVE_KEY,false)):
        return true
    var data := hall.production_state.duplicate(true)
    data[R12_LIVE_KEY] = true
    if not data.has(R11_CAPITAL_KEY):
        data[R11_CAPITAL_KEY] = "balanced"
    hall.production_state = data
    state.building_event_count += 1
    return true

func r12_live_consumers_enabled(state: SimulationState) -> bool:
    if not r24_funded_jobs_enabled(state):
        return false
    var hall := _r7_dispatch_hall(state)
    return hall != null and bool(hall.production_state.get(R12_LIVE_KEY,false))

# The existing zero-capital source is work, not an automatic cash grant.
# Only explicit personal mining opt-in may borrow an idle worker for recovery;
# canonical ECO01 admission still owns occupation, finish time and cooldown.
func auto_capital_recovery(state: SimulationState) -> Dictionary:
    if not r12_live_consumers_enabled(state) or not state.sect.workforce_enabled or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION or bool(state.sect.economy_a_policy.get("sx_v55_bulk_production",false)) or r24_available_cash(state) > 0:
        return {"ok":false,"reason":"auto_recovery_policy_or_funds"}
    var origin := Eco01OriginVein.new()
    var status := origin.snapshot(state)
    if not bool(status.get("ready",false)) or bool(status.get("busy",false)):
        return {"ok":false,"reason":"auto_recovery_site_or_cooldown"}
    var workforce := WorkforceSystem.new()
    for id in origin.eligible_workers(state):
        var worker: DiscipleState = state.disciples[id]
        if int(worker.work_preferences.get("mining",0)) <= 0 or workforce.command_kind(worker) != &"" or not [&"IDLE",&"EVALUATE",&"HOLD"].has(worker.current_action):
            continue
        var started := origin.start(state,worker.id)
        if bool(started.get("ok",false)):
            return started
    return {"ok":false,"reason":"auto_recovery_no_opted_worker"}

func r12_field_default(state: SimulationState, field_data: Dictionary) -> bool:
    if field_data.has("r9_lifecycle"):
        return bool(field_data["r9_lifecycle"])
    return r12_live_consumers_enabled(state)

# D16 prospective discretionary producer investment controls. Preserve
# mandatory progression and first Forge construction, and legacy saves.
const R11_CAPITAL_MODES := {"conserve":20,"balanced":50,"growth":75}
const R11_CAPITAL_KEY := "r11_capital_mode"

func set_r11_capital_mode(state: SimulationState, mode: String) -> Dictionary:
    var hall := _r7_dispatch_hall(state)
    if hall == null or not r24_funded_jobs_enabled(state) or not R11_CAPITAL_MODES.has(mode):
        return {"ok":false,"reason":"capital_mode_unavailable"}
    var data := hall.production_state.duplicate(true)
    data[R11_CAPITAL_KEY] = mode
    hall.production_state = data
    state.building_event_count += 1
    return {"ok":true,"mode":mode,"position":r11_capital_budget(state)}

func r11_is_optional_capital_type(building_type: StringName) -> bool:
    return building_type in [BuildingSystem.TYPE_MINE,BuildingSystem.TYPE_LINH_FOREST,BuildingSystem.TYPE_SPIRIT_FIELD,BuildingSystem.TYPE_ALCHEMY_HALL,BuildingSystem.TYPE_R24_FORGE]

func r11_capital_budget(state: SimulationState) -> Dictionary:
    var free := r24_available_cash(state)
    var hall := _r7_dispatch_hall(state)
    var mode := str(hall.production_state.get(R11_CAPITAL_KEY,"")) if hall != null else ""
    var pct := int(R11_CAPITAL_MODES.get(mode,100))
    if state == null or not R11_CAPITAL_MODES.has(mode) or not r24_funded_jobs_enabled(state):
        return {"mode":"legacy","free_cash":free,"spent_today":0,"remaining":free}
    var day := int(state.tick/V2_DAY_TICKS)
    var spent := 0
    for raw in state.sect.economy_a_receipts.values():
        if not raw is Dictionary or int(raw.get("day",-1)) != day:
            continue
        var kind := str(raw.get("kind",""))
        if kind in ["production_annex","forge_upgrade"]:
            spent += maxi(0,int(raw.get("cost",0)))
        elif kind == "building_upgrade":
            var site: BuildingState = state.buildings.get(str(raw.get("site_id","")))
            if site != null and r11_is_optional_capital_type(site.building_type):
                spent += maxi(0,int(raw.get("cost",0)))
    # Reconstruct the daily discretionary base from cash still available
    # plus actually paid eligible investment. No forecast or stock value.
    # Repeated purchases cannot each claim a fresh percentage of cash.
    var remaining := mini(free,maxi(0,int((free+spent)*pct/100)-spent))
    var operating_floor := 0
    if state.runtime_last_wall_unix > 0 and state.sect.v2_training_enabled and SX01PillPolicy.active(state):
        for raw in state.sect.economy_a_receipts.values():
            if not raw is Dictionary or int(raw.get("tick",-1)) < maxi(0,state.tick-V2_DAY_TICKS):
                continue
            if str(raw.get("kind","")) in ["field_seed","market_buy","production_fee"]:
                operating_floor += maxi(0,int(raw.get("cost",0)))
        # A high one-off order must not permanently freeze optional capital.
        # Protect at most half of today's free cash; existing wage/debt and
        # owner reserve have already been subtracted by r24_available_cash.
        operating_floor = mini(operating_floor,int(free/2))
        remaining = mini(remaining,maxi(0,free-operating_floor))
    return {"mode":mode,"share_pct":pct,"free_cash":free,"spent_today":spent,"remaining":remaining,"operating_cash_floor":operating_floor}

func r11_can_invest(state: SimulationState, amount: int) -> bool:
    return amount >= 0 and amount <= int(r11_capital_budget(state).get("remaining",0))

# Posted cash, encumbrances and actual new capital admission are different.
# Never treat a stock valuation or a planned realm income ceiling as cash.
func r24_capital_position(state: SimulationState) -> Dictionary:
    if state == null:
        return {}
    return {"posted_cash":state.sect.spirit_stones,"reserved_wages":r24_reserved_wages(state),
        "arrears":int(unpaid_work_wages(state).get("total",0)),
        "policy_reserve":maxi(0,int(state.sect.economy_a_policy.get("sect_pay_reserve",0))),
        "spendable_cash":r24_available_cash(state),"discretionary_investment":r11_capital_budget(state)}

# Read-only daily accounting from genuine canonical receipts. The result is
# still PARTIAL: old capital payments, cultivation and recruitment sinks are
# not reconstructed or fabricated here.
func daily_market_cashflow(state: SimulationState) -> Dictionary:
    if state == null or not state.sect.economy_a_enabled:
        return {"income":0,"origin_income":0,"purchases":0,
            "seed_costs":0,"wages":0,"net_market_and_wages":0,
            "net_recorded":0}
    var day := int(state.tick/V2_DAY_TICKS)
    var income := 0
    var business_distributed := 0
    var origin_income := 0
    var hunt_gross := 0
    var hunt_tax := 0
    var region_income := 0
    var regional_personal_income := 0
    var study_income := 0
    var personal_service_income := 0
    var merchant_internal_income := 0
    var merchant_buyback_cost := 0
    var merchant_personal_export_gross := 0
    var merchant_personal_export_tax := 0
    var legacy_work_gross := 0
    var legacy_work_tax := 0
    var labor_gross := 0
    var labor_tax := 0
    var labor_bonus := 0
    var labor_worker_net := 0
    var treasury_funded_labor_gross := 0
    var treasury_funded_labor_net := 0
    var purchases := 0
    var seed_costs := 0
    var capital_costs := 0
    var production_fees := 0
    var wages := 0
    var deliveries: Dictionary = {}
    var labor_by_realm: Dictionary = {}
    for raw_receipt in state.sect.economy_a_receipts.values():
        if not (raw_receipt is Dictionary):
            continue
        var receipt: Dictionary = raw_receipt
        var receipt_day := int(receipt.get("day",int(receipt.get("tick",-V2_DAY_TICKS))/V2_DAY_TICKS))
        if receipt_day != day:
            continue
        match str(receipt.get("kind","")):
            "market":
                income += maxi(int(receipt.get("earned",0)),0)
                business_distributed += clampi(int(receipt.get("business_distributed",0)),0,maxi(0,int(receipt.get("earned",0))))
            "eco01_origin_vein":
                origin_income += maxi(int(receipt.get("gross",0)),0)
            "r24_hunt_day":
                hunt_gross += maxi(int(receipt.get("gross",0)),0)
                hunt_tax += maxi(int(receipt.get("tax",0)),0)
            "r24_region_day":
                region_income += maxi(int(receipt.get("gross",0)),0)
                regional_personal_income += clampi(int(receipt.get("merchant_distributed",0)),0,maxi(0,int(receipt.get("gross",0))))
            "personal_hp_service":
                personal_service_income += maxi(int(receipt.get("cost",0)),0)
            "merchant_pill", "merchant_equipment":
                merchant_internal_income += maxi(int(receipt.get("cost",0))-maxi(0,int(receipt.get("refund",0))),0)
            "pve_autonomous_trip":
                merchant_internal_income += maxi(0,int(receipt.get("formation_tax",0)))
            "merchant_buyback":
                merchant_buyback_cost += maxi(int(receipt.get("cost",0)),0)
            "merchant_personal_export":
                merchant_personal_export_gross += maxi(int(receipt.get("gross",0)),0)
                merchant_personal_export_tax += maxi(int(receipt.get("tax",0)),0)
            "sx_v55_work_income":
                legacy_work_gross += maxi(int(receipt.get("gross",0)),0)
                legacy_work_tax += maxi(int(receipt.get("tax",0)),0)
            "market_buy":
                purchases += maxi(int(receipt.get("cost",0)),0)
            "field_seed":
                seed_costs += maxi(int(receipt.get("cost",0)),0)
            "building_upgrade", "production_annex", "forge_construction", "forge_upgrade":
                capital_costs += maxi(int(receipt.get("cost",0)),0)
            "production_fee":
                production_fees += maxi(int(receipt.get("cost",0)),0)
            "wage", "wage_arrears_payment":
                wages += maxi(int(receipt.get("paid",0)),0)
                labor_gross += maxi(int(receipt.get("labor_gross",0)),0)
                labor_tax += maxi(int(receipt.get("labor_tax",0)),0)
                labor_bonus += maxi(int(receipt.get("labor_bonus",0)),0)
                labor_worker_net += maxi(int(receipt.get("labor_worker_net",0)),0)
                if bool(receipt.get("labor_contract",{}).get("treasury_funded",false)):
                    treasury_funded_labor_gross += maxi(0,int(receipt.get("treasury_debit",0)))
                    treasury_funded_labor_net += maxi(0,int(receipt.get("treasury_net_cost",0)))
                if int(receipt.get("labor_gross",0)) > 0:
                    var contract: Dictionary = receipt.get("labor_contract",{})
                    var realm_key := str(int(contract.get("worker_realm",0)))
                    var realm_row: Dictionary = labor_by_realm.get(realm_key,{"jobs":0,"base":0,"bonus":0,"gross":0,"tax":0,"worker_net":0})
                    realm_row["jobs"] = int(realm_row["jobs"])+1
                    for field in ["base","bonus","gross","tax","worker_net"]:
                        realm_row[field] = int(realm_row[field])+maxi(0,int(receipt.get("labor_"+field,0)))
                    labor_by_realm[realm_key] = realm_row
                var delivery: Dictionary = receipt.get("delivery",{})
                var profession := str(delivery.get("profession",""))
                if profession.is_empty():
                    continue
                var row: Dictionary = deliveries.get(profession,{"batches":0,"outputs":{},"inputs":{},"seed_lt":0,"paid_wage_lt":0,"due_wage_lt":0,"elapsed_ticks":0})
                row["batches"] = int(row["batches"])+1
                row["seed_lt"] = int(row["seed_lt"])+maxi(0,int(delivery.get("seed_lt",0)))
                row["paid_wage_lt"] = int(row["paid_wage_lt"])+maxi(0,int(receipt.get("paid",0)))
                row["due_wage_lt"] = int(row["due_wage_lt"])+maxi(0,int(receipt.get("due",0)))
                row["elapsed_ticks"] = int(row["elapsed_ticks"])+maxi(0,int(delivery.get("elapsed_ticks",0)))
                for field in ["base","bonus","gross","tax","worker_net"]:
                    var metric: String = "labor_"+str(field)
                    row[metric] = int(row.get(metric,0))+maxi(0,int(receipt.get(metric,0)))
                for metric in ["output_npc_sell_quote_lt","input_npc_buy_quote_lt","unpriced_output_units"]:
                    row[metric] = int(row.get(metric,0))+maxi(0,int(receipt.get(metric,0)))
                for category in ["outputs","inputs"]:
                    var totals: Dictionary = row[category]
                    var quantities: Dictionary = delivery.get(category,{})
                    for item_id in quantities:
                        totals[str(item_id)] = int(totals.get(str(item_id),0))+maxi(0,int(quantities[item_id]))
                    row[category] = totals
                # Keep exact V3 quantities separate from legacy whole-lot
                # summaries; neither reference value nor a projection is cash.
                for category in ["inputs_v3","outputs_v3"]:
                    var exact: Dictionary = delivery.get(category,{})
                    if exact.is_empty():
                        continue
                    var exact_totals: Dictionary = row.get(category,{})
                    for item_id in exact:
                        exact_totals[str(item_id)] = int(exact_totals.get(str(item_id),0))+maxi(0,int(exact[item_id]))
                    row[category] = exact_totals
                deliveries[profession] = row
    # New R24 internal study fees are transfers from reserved personal cash,
    # recorded only by the authoritative completed study operation.
    for raw in state.sect.v63_learning_operation_receipts.values():
        if raw is Dictionary and str(raw.get("operation","")) == "study_completed" \
                and int(int(raw.get("tick",-V2_DAY_TICKS))/V2_DAY_TICKS) == day:
            study_income += maxi(0,int(raw.get("r24_internal_fee_paid",0)))
    return {
        "income":income,"business_distributed":business_distributed,"business_sect_net":income-business_distributed,"origin_income":origin_income,
        "hunt_gross":hunt_gross,"hunt_tax":hunt_tax,"study_income":study_income,"region_income":region_income,"regional_personal_income":regional_personal_income,
        "purchases":purchases,"seed_costs":seed_costs,"wages":wages,
        "capital_costs":capital_costs,"production_fees":production_fees,"capital_position":r24_capital_position(state),
        "recorded_deliveries":deliveries,
        "personal_service_income":personal_service_income,"merchant_internal_income":merchant_internal_income,"merchant_buyback_cost":merchant_buyback_cost,"merchant_personal_export_gross":merchant_personal_export_gross,"merchant_personal_export_tax":merchant_personal_export_tax,
        "legacy_work_gross":legacy_work_gross,"legacy_work_tax":legacy_work_tax,
        "labor_gross":labor_gross,"labor_tax":labor_tax,
        "labor_bonus":labor_bonus,"labor_worker_net":labor_worker_net,"labor_by_worker_realm":labor_by_realm,
        # Only classified receipt types; other gameplay sinks remain outside.
        "recorded_external_gross":income+origin_income+hunt_gross+region_income+legacy_work_gross+labor_gross-treasury_funded_labor_gross+merchant_personal_export_gross,
        "recorded_external_outflow":purchases+seed_costs+capital_costs+production_fees,
        "recorded_internal_net_to_sect":hunt_tax+study_income+personal_service_income+merchant_internal_income-merchant_buyback_cost+merchant_personal_export_tax+legacy_work_tax-wages-treasury_funded_labor_net,
        "net_market_and_wages":income-business_distributed-purchases-wages-treasury_funded_labor_net,
        "net_recorded":income-business_distributed+origin_income+hunt_tax+study_income+region_income-regional_personal_income+personal_service_income+merchant_internal_income-merchant_buyback_cost+merchant_personal_export_tax+legacy_work_tax+labor_tax-treasury_funded_labor_gross-purchases-seed_costs-capital_costs-production_fees-wages
    }

# SX-05: market throughput scales only after the Sect actually has 30+
# owned disciples. All sales still require available Warehouse resources and
# all purchases still debit real Spirit Stones and merchant stock.
func effective_market_daily_units(state: SimulationState) -> int:
    if state == null:
        return 0
    var baseline := maxi(int(state.sect.economy_a_policy.get("market_daily_units",20)),1)
    # A smaller roster later in the same market day cannot invalidate
    # previously settled, legitimate 480-player purchases and sales.
    var day := int(state.tick/V2_DAY_TICKS)
    var sold := state.sect.economy_a_market_units_sold if state.sect.economy_a_market_day == day else 0
    var bought := state.sect.economy_a_market_units_bought if state.sect.economy_a_market_stock_day == day else 0
    var dispatch := r7_active_dispatch(state)
    var committed := maxi(0,int(dispatch.get("quantity",0))) if int(dispatch.get("day",-1)) == day else 0
    var settled := maxi(sold+committed,bought)
    # Genuine live business grows with the roster from the first disciple.
    # Old isolated/legacy scenarios preserve the original 30-person cutoff.
    if state.disciples.size() < 30 and not live_business_enabled(state):
        return maxi(baseline,settled)
    # CI216: 7 actual disciples generated 72 more ore and 43 wood in
    # 300 ticks with no further export revenue. Increase ordinary trade
    # throughput in live mode only. Keep the shared quota and explicit
    # zero-market checks; historic buyer contracts remain unchanged.
    var units_per_disciple := 48 if live_business_enabled(state) else 8
    return maxi(maxi(baseline,mini(4000,state.disciples.size()*units_per_disciple)),settled)

func market_buy_remaining(state: SimulationState) -> int:
    if state == null or not state.sect.economy_a_enabled:
        return 0
    # ECO-02: zero capacity is an explicit no-buyer/no-seller scenario.
    # A 30+ roster must not silently re-enable the market.
    if int(state.sect.economy_a_policy.get("market_daily_units",20)) == 0:
        return 0
    var day := int(state.tick / V2_DAY_TICKS)
    var bought := state.sect.economy_a_market_units_bought if state.sect.economy_a_market_stock_day == day else 0
    return maxi(effective_market_daily_units(state)-bought,0)

# Existing authored prices for regular monster materials, not Boss loot.
# Legacy/fixture buyers keep the funded escrow. Live game-first trade uses
# the same external buyer quota as ordinary ore/wood, with real stock debit.
const R24_SALE_PRICES := {"tmb.monster.material.r03.essence":51,"tmb.monster.material.r03.bone":17,"tmb.monster.material.r04.essence":64,"tmb.monster.material.r04.bone":21,"tmb.monster.material.r05.essence":81,"tmb.monster.material.r05.bone":27,"tmb.monster.material.r06.essence":101,"tmb.monster.material.r06.bone":33,"tmb.monster.material.r07.essence":49,"tmb.monster.material.r07.bone":16,"tmb.monster.material.r08.essence":158,"tmb.monster.material.r08.bone":52,"tmb.monster.material.r09.essence":198,"tmb.monster.material.r09.bone":66,"tmb.monster.material.r10.essence":247,"tmb.monster.material.r10.bone":82,"tmb.monster.material.r11.bone":83,"tmb.monster.material.r12.essence":386,"tmb.monster.material.r12.bone":128,"tmb.monster.material.r13.essence":392,"tmb.monster.material.r13.bone":130,"tmb.monster.material.r14.essence":491,"tmb.monster.material.r14.bone":163,"tmb.monster.material.r15.essence":297,"tmb.monster.material.r15.bone":99,"tmb.monster.material.r16.essence":767,"tmb.monster.material.r16.bone":255,"tmb.monster.material.r17.essence":959,"tmb.monster.material.r17.bone":319,"tmb.monster.material.r18.bone":399,"tmb.monster.material.r19.essence":1498,"tmb.monster.material.r19.bone":499,"tmb.monster.material.r20.essence":1873,"tmb.monster.material.r20.bone":624,"tmb.monster.material.r21.essence":1249,"tmb.monster.material.r22.essence":2927,"tmb.monster.material.r22.bone":975,"tmb.monster.material.r23.essence":3659,"tmb.monster.material.r23.bone":1219,"tmb.monster.material.r24.essence":4573,"tmb.monster.material.r24.bone":1524,"tmb.monster.material.r25.essence":5717,"tmb.monster.material.r25.bone":1905,"tmb.monster.material.r26.essence":3465,"tmb.monster.material.r26.bone":1155,"tmb.monster.material.r27.essence":8933,"tmb.monster.material.r27.bone":2977,"tmb.monster.material.r28.essence":11166,"tmb.monster.material.r28.bone":3722,"tmb.monster.material.r29.essence":13958,"tmb.monster.material.r29.bone":4652}

# Freeze this flag for new dispatches. In-flight saves without it retain the
# original escrow obligation; settled receipts are never repriced.
func market_requires_funded_buyer(state: SimulationState, resource_id: StringName) -> bool:
    return R24_SALE_PRICES.has(str(resource_id)) and not live_business_enabled(state)

func r24_market_escrow_remaining(state: SimulationState) -> int:
    var day := int(state.tick/V2_DAY_TICKS)
    var balance := 0
    for receipt in state.sect.economy_a_receipts.values():
        if not receipt is Dictionary or int(receipt.get("day",int(int(receipt.get("tick",-V2_DAY_TICKS))/V2_DAY_TICKS))) != day:
            continue
        if str(receipt.get("kind","")) == "market_buy":
            balance += maxi(0,int(receipt.get("cost",0)))
        elif str(receipt.get("kind","")) == "market" and bool(receipt.get("r24_funded_buyer",false)):
            balance -= maxi(0,int(receipt.get("earned",0)))
    var dispatch := r7_active_dispatch(state)
    if int(dispatch.get("day",-1)) == day and bool(dispatch.get("r24_funded_buyer",R24_SALE_PRICES.has(str(dispatch.get("resource_id",""))))):
        balance -= maxi(0,int(dispatch.get("earned",0)))
    return maxi(0,balance)

# New live merchant prices use the existing authored grade BOM and standard
# productive work; never use XP potency as a currency multiplier.
func _merchant_material_value(registry: ResourceRegistry, resource_id: StringName) -> int:
    var key := str(resource_id)
    if R24_SALE_PRICES.has(key):
        return int(R24_SALE_PRICES[key])
    var value := int(registry.definition(resource_id).get("market_value",0))
    return value if value > 0 else int(V57_BODY_GATE_BASE_PRICES.get(key,0))

static var _merchant_medicine_cache: Dictionary = {}

func merchant_medicine_prices(resource_id: StringName) -> Dictionary:
    if _merchant_medicine_cache.has(str(resource_id)):
        return Dictionary(_merchant_medicine_cache[str(resource_id)]).duplicate(true)
    var quoted := _merchant_medicine_prices_uncached(resource_id)
    if not quoted.is_empty():
        _merchant_medicine_cache[str(resource_id)] = quoted.duplicate(true)
    return quoted

func _merchant_medicine_prices_uncached(resource_id: StringName) -> Dictionary:
    var registry := ResourceRegistry.new()
    if resource_id in [&"hoi_xuan_dan",&"tu_khi_dan"]:
        var requirements := AlchemyRecipeRegistry.new().inputs(resource_id)
        var material := 0
        for ingredient in requirements:
            material += int(requirements[ingredient])*_merchant_material_value(registry,StringName(ingredient))
        return {"reference":maxi(1,material),"internal":maxi(1,material),"export":0,"buyback":0}
    var parsed := MedicineCatalogueV2.parse_item(resource_id)
    if parsed.is_empty():
        return {}
    var realm := int(parsed["realm"])
    var quality := int(parsed["quality"])
    var family := str(parsed["family"])
    var recipe := MedicineCatalogueV2.recipe_id(family,realm)
    var definition := MedicineCatalogueV2.recipe_definition(recipe)
    if definition.is_empty():
        return {}
    var inputs: Dictionary = {}
    var batch := 6 if family == MedicineCatalogueV2.FAMILY_BREAK else 36
    if realm >= 3:
        var plan := MedicineCatalogueV2.r24_plan(recipe,quality)
        if plan.is_empty():
            return {}
        inputs = plan["inputs"]
        batch = int(plan["output_quantity"])
    else:
        inputs = Dictionary(definition["inputs"]).duplicate(true)
        if family == MedicineCatalogueV2.FAMILY_HEAL:
            inputs["linh_moc"] = int(inputs.get("linh_moc",0))+1
        elif family == MedicineCatalogueV2.FAMILY_TUVI:
            inputs["thanh_thiet"] = int(inputs.get("thanh_thiet",0))+2
            inputs["linh_moc"] = int(inputs.get("linh_moc",0))+1
        for ingredient in BuildingSystem.V57_QUALITY_CATALYSTS[quality]:
            inputs[ingredient] = int(inputs.get(ingredient,0))+int(BuildingSystem.V57_QUALITY_CATALYSTS[quality][ingredient])
    var materials := 0
    for ingredient in inputs:
        var unit := _merchant_material_value(registry,StringName(ingredient))
        if unit <= 0:
            return {}
        materials += unit*int(inputs[ingredient])
    if batch <= 0:
        return {}
    var wage_ref := int(R24_RECIPE_WAGE_CENTS.get("%s:q%d"%[recipe,quality],0)/100)
    var labor := 180+int(maxi(180,wage_ref)*int(LABOR_QUALITY_PCT[quality])/100)
    var reference := maxi(1,ceili(float(materials+labor)/float(batch)))
    # Rarity value is a floor, not a replacement for expensive actual BOMs.
    if quality > 1:
        var base_id := MedicineCatalogueV2.item_id(family,realm,1)
        var base_quote := merchant_medicine_prices(base_id)
        reference = maxi(reference,int(base_quote.get("reference",0))*int([1,2,4,8][quality-1]))
    var internal_price := ceili(float(reference)*1.2)
    return {"reference":reference,"internal":internal_price,"export":ceili(float(internal_price)*1.5),"buyback":maxi(1,int(internal_price*70/100))}

# Real item and effect are committed by the existing B3 sequence first.
# No discounted pill inventory, no duplicate charge, no new currency.
# Only ordinary tradeable resources from personal sources enter this stock.
# Sect-funded jobs still settle into Sect Warehouse and pay earned labor.
func personal_goods_eligible(state: SimulationState, resource_id: StringName) -> bool:
    return live_business_enabled(state) and (V2_MARKET_SELLABLE.has(str(resource_id)) or R24_SALE_PRICES.has(str(resource_id)) or resource_id == &"yeu_dan") and market_sell_price(resource_id,state) > 0

func merchant_buy_personal_goods(state: SimulationState, actor: DiscipleState, resource_id: StringName, quantity: int, request_id: String) -> Dictionary:
    if not personal_goods_eligible(state,resource_id) or actor == null or state.disciples.get(actor.id) != actor or request_id.is_empty() or quantity <= 0:
        return {"ok":false,"reason":"merchant_invalid_personal_sale"}
    var key := "merchant-buy:"+request_id
    if state.sect.economy_a_receipts.has(key):
        var prior: Dictionary = state.sect.economy_a_receipts[key]
        if str(prior.get("disciple_id","")) != str(actor.id) or str(prior.get("resource_id","")) != str(resource_id) or int(prior.get("quantity",0)) != quantity:
            return {"ok":false,"reason":"merchant_sale_conflict"}
        return {"ok":true,"replay":true,"receipt":prior.duplicate(true)}
    if actor.hp <= 0.0 or actor.region_id != &"sect" or not actor.active_pve_encounter_id.is_empty():
        return {"ok":false,"reason":"merchant_seller_unavailable"}
    var stock := int(actor.merchant_goods.get(str(resource_id),0))
    var unit := maxi(1,int(market_sell_price(resource_id,state)*70/100))
    if quantity > stock or quantity > int(V2_MAX_STONES/unit):
        return {"ok":false,"reason":"merchant_personal_stock_missing"}
    var cost := unit*quantity
    if r24_available_cash(state) < cost or actor.spirit_stones > V2_MAX_STONES-cost:
        return {"ok":false,"reason":"merchant_buyback_cash_shortage"}
    # Owner-approved reuse of the legacy technique material contribution
    # rule on an actual Sect buyback. No historical receipt is credited.
    var contribution := TechniqueSystem.material_contribution(resource_id,quantity) if state.sect.techniques_enabled else 0
    if contribution > 0 and actor.contribution_points > 9223372036854775807-contribution:
        return {"ok":false,"reason":"merchant_contribution_overflow"}
    if not WarehouseSystem.new().add(state,resource_id,quantity):
        return {"ok":false,"reason":"merchant_warehouse_capacity"}
    if stock == quantity:
        actor.merchant_goods.erase(str(resource_id))
    else:
        actor.merchant_goods[str(resource_id)] = stock-quantity
    state.sect.spirit_stones -= cost
    actor.spirit_stones += cost
    actor.contribution_points += contribution
    var receipt := {"kind":"merchant_buyback","disciple_id":str(actor.id),"resource_id":str(resource_id),"quantity":quantity,"unit_price":unit,"cost":cost,"tick":state.tick,"day":int(state.tick/V2_DAY_TICKS)}
    if contribution > 0:
        receipt["contribution"] = contribution
    state.sect.economy_a_receipts[key] = receipt
    state.sect.economy_a_event_count += 1
    return {"ok":true,"replay":false,"receipt":receipt.duplicate(true)}

# A real external buyer provides a fallback when the Sect has no funds.
# Uses the same shared NPC quota and stock as Sect exports, not a new market.
# No stock can be bought at an internal discount and resold through this path.
func merchant_export_personal_goods(state: SimulationState, actor: DiscipleState, resource_id: StringName, quantity: int, request_id: String) -> Dictionary:
    if not personal_goods_eligible(state,resource_id) or actor == null or state.disciples.get(actor.id) != actor or request_id.is_empty() or quantity <= 0:
        return {"ok":false,"reason":"merchant_invalid_personal_export"}
    var key := "merchant-export:"+request_id
    if state.sect.economy_a_receipts.has(key):
        var prior: Dictionary = state.sect.economy_a_receipts[key]
        if str(prior.get("disciple_id","")) != str(actor.id) or str(prior.get("resource_id","")) != str(resource_id) or int(prior.get("quantity",0)) != quantity:
            return {"ok":false,"reason":"merchant_export_conflict"}
        return {"ok":true,"replay":true,"receipt":prior.duplicate(true)}
    if actor.hp <= 0.0 or actor.region_id != &"sect" or not actor.active_pve_encounter_id.is_empty():
        return {"ok":false,"reason":"merchant_export_seller_unavailable"}
    var stock := int(actor.merchant_goods.get(str(resource_id),0))
    var unit := market_sell_price(resource_id,state)
    var per_sale := maxi(1,int(state.sect.economy_a_policy.get("market_max_per_sale",5)))
    if unit <= 0 or quantity > stock or quantity > market_remaining(state) or quantity > per_sale or quantity > int(V2_MAX_STONES/unit):
        return {"ok":false,"reason":"merchant_export_stock_or_quota"}
    var gross := unit*quantity
    var tax := int(gross*clampi(int(state.sect.economy_a_policy.get("labor_tax_pct",30)),0,100)/100)
    if actor.spirit_stones > V2_MAX_STONES-(gross-tax) or state.sect.spirit_stones > V2_MAX_STONES-tax:
        return {"ok":false,"reason":"merchant_export_overflow"}
    var npc_stock := int(state.sect.economy_a_market_stock.get(str(resource_id),0))
    if quantity > WarehouseSystem.MAX_SAFE_STACK-npc_stock:
        return {"ok":false,"reason":"merchant_export_npc_capacity"}
    sync_market_day(state)
    npc_stock = int(state.sect.economy_a_market_stock.get(str(resource_id),0))
    if quantity > WarehouseSystem.MAX_SAFE_STACK-npc_stock:
        return {"ok":false,"reason":"merchant_export_npc_capacity"}
    if stock == quantity:
        actor.merchant_goods.erase(str(resource_id))
    else:
        actor.merchant_goods[str(resource_id)] = stock-quantity
    state.sect.economy_a_market_stock[str(resource_id)] = npc_stock+quantity
    state.sect.economy_a_market_units_sold += quantity
    actor.spirit_stones += gross-tax
    state.sect.spirit_stones += tax
    var receipt := {"kind":"merchant_personal_export","disciple_id":str(actor.id),"resource_id":str(resource_id),"quantity":quantity,"unit_price":unit,"gross":gross,"tax":tax,"personal":gross-tax,"tick":state.tick,"day":int(state.tick/V2_DAY_TICKS)}
    state.sect.economy_a_receipts[key] = receipt
    state.sect.economy_a_event_count += 1
    return {"ok":true,"replay":false,"receipt":receipt.duplicate(true)}

# Share half of the already credited regional commission with the actual
# normal expedition members. The existing daily cap/gross is unchanged.
# Called ONLY after the canonical victory claim and commission settlement.
func merchant_share_regional_commission(state: SimulationState, members: Array[String], commission: int) -> Dictionary:
    if not live_business_enabled(state) or members.is_empty() or commission <= 0:
        return {}
    var day := int(state.tick/V2_DAY_TICKS)
    var key := "r24-region-day:%d"%day
    if not state.sect.economy_a_receipts.has(key):
        return {}
    var receipt: Dictionary = state.sect.economy_a_receipts[key]
    var pool := mini(int(commission/2),state.sect.spirit_stones)
    var distributed := 0
    var shares: Dictionary = {}
    for index in range(members.size()):
        var actor: DiscipleState = state.disciples.get(StringName(members[index]))
        if actor == null:
            continue
        var amount := mini(int(pool/members.size())+(1 if index < pool%members.size() else 0),maxi(0,V2_MAX_STONES-actor.spirit_stones))
        if amount <= 0:
            continue
        actor.spirit_stones += amount
        shares[members[index]] = amount
        distributed += amount
    state.sect.spirit_stones -= distributed
    receipt["merchant_distributed"] = int(receipt.get("merchant_distributed",0))+distributed
    receipt["merchant_sect_net"] = int(receipt.get("gross",0))-int(receipt["merchant_distributed"])
    return shares

# Buy only material that the Sect actually needs. Preserve working cash;
# if supply is sufficient or the buying budget is used up, export directly.
# Single-unit drops can be sold immediately to fill a genuine shortage.
# R25: derive the minimum useful ordinary-loot reserve from one real
# authored operation, not roster size alone. This is a read-only cache of
# the existing catalogue, not a new stock, recipe or price authority.
# Optional specialized/chase craft and rare/protected materials retain
# explicit player planning. No per-disciple catalogue scan each tick.
static var _merchant_material_floor_cache: Dictionary = {}

static func _collect_merchant_material_floor(inputs: Dictionary, multiplier: int = 1) -> void:
    for raw in inputs:
        var key := str(raw)
        if not R24_SALE_PRICES.has(key) and key != "yeu_dan":
            continue
        var needed := maxi(0,int(inputs[raw]))*maxi(1,multiplier)
        _merchant_material_floor_cache[key] = maxi(int(_merchant_material_floor_cache.get(key,0)),needed)

static func merchant_material_bom_floor(resource_id: StringName) -> int:
    var key := str(resource_id)
    if not R24_SALE_PRICES.has(key) and key != "yeu_dan":
        return 0
    if _merchant_material_floor_cache.is_empty():
        for recipe in MedicineCatalogueV2.authored_recipes():
            _collect_merchant_material_floor(MedicineCatalogueV2.recipe_definition(recipe).get("inputs",{}))
            for quality in range(1,5):
                _collect_merchant_material_floor(MedicineCatalogueV2.r24_plan(recipe,quality).get("inputs",{}))
        for row in R24EarnedGear.catalogue().get("gear",{}).values():
            _collect_merchant_material_floor(row.get("bom",{}),maxi(1,int(row.get("research_multiplier",1))))
        for catalog in [R24EarnedGear.artifact_catalogue(),R24EarnedGear.talisman_catalogue()]:
            for row in catalog.values():
                _collect_merchant_material_floor(row.get("inputs",{}))
                _collect_merchant_material_floor(row.get("research_inputs",{}))
                for stage in row.get("refinement_levels",[]):
                    _collect_merchant_material_floor(stage.get("inputs",{}))
    return int(_merchant_material_floor_cache.get(key,0))

# One real NPC order per planning review, not a grant or a new market.
# Leave the quoted fee and protected operating cash available for admission.
func auto_buy_workshop_shortfall(state: SimulationState, inputs: Dictionary, fee: int, purpose: String) -> Dictionary:
    var productive_market := live_business_enabled(state) and state.sect.work_policy == WorkforceSystem.POLICY_PRODUCTION and state.sect.equipment_policy == EquipmentSystem.POLICY_COMBAT and (purpose.begins_with("talisman-") or purpose == "mission")
    if (WorkforceSystem.pve_priority_share(state) <= 0 and not productive_market) or purpose.is_empty() or not r11_can_invest(state,fee):
        return {"ok":false,"reason":"workshop_supply_policy_or_capital"}
    var warehouse := WarehouseSystem.new()
    sync_market_day(state)
    var ids: Array = inputs.keys()
    ids.sort()
    for raw in ids:
        if bool(warehouse.rule(state,StringName(str(raw))).get("locked",false)):
            return {"ok":false,"reason":"workshop_supply_locked"}
    for raw in ids:
        var id := StringName(str(raw))
        var missing := maxi(0,int(inputs[raw])-warehouse.available_quantity(state,id))
        var price := market_purchase_price(state,id)
        if missing <= 0 or price <= 0:
            continue
        var request := "workshop-supply:%s:%s:%d"%[purpose,str(id),state.tick]
        if state.sect.economy_a_receipts.has("market-buy:"+request):
            continue
        var stock := int(state.sect.economy_a_market_stock.get(str(id),0))
        var cap := mini(stock,market_buy_remaining(state))
        cap = mini(cap,maxi(1,int(state.sect.economy_a_policy.get("market_max_per_buy",5))))
        var quantity := mini(missing,mini(cap,int(maxi(0,r24_available_cash(state)-fee)/price)))
        if quantity <= 0 or not r11_can_invest(state,fee+quantity*price):
            continue
        var bought := buy_from_npc_v1(state,id,quantity,request)
        if bool(bought.get("ok",false)):
            return bought
    return {"ok":false,"reason":"workshop_supply_no_real_npc_stock_or_budget"}

func auto_personal_trade(state: SimulationState, returned_ids: Array = [], trip_encounter: String = "") -> void:
    if not live_business_enabled(state):
        return
    # A genuine returning expedition may request immediate trade for its
    # own members only. All normal quotas, real goods and cash still apply.
    var ids: Array = returned_ids.duplicate() if not returned_ids.is_empty() else state.disciples.keys()
    ids.sort()
    var warehouse := WarehouseSystem.new()
    var buying_budget := int(r24_available_cash(state)/4)
    var workshop_inputs: Dictionary = R24EarnedGear.priority_talisman_supply_plan(state).get("inputs",{})
    for raw_id in ids:
        var actor: DiscipleState = state.disciples.get(StringName(str(raw_id)))
        if actor == null or actor.hp <= 0.0 or actor.region_id != &"sect" or not actor.active_pve_encounter_id.is_empty():
            continue
        var resources: Array = actor.merchant_goods.keys()
        resources.sort()
        for raw_resource in resources:
            var resource := StringName(raw_resource)
            if not personal_goods_eligible(state,resource):
                continue
            var unit := maxi(1,int(market_sell_price(resource,state)*70/100))
            var held := int(actor.merchant_goods[raw_resource])
            var rule := warehouse.rule(state,resource)
            var target := maxi(8,state.disciples.size()*2) if R24_SALE_PRICES.has(str(resource)) else maxi(40,state.disciples.size()*4)
            target = maxi(target,maxi(int(rule.get("reserve_min",0)),merchant_material_bom_floor(resource)))
            target = maxi(target,int(workshop_inputs.get(str(resource),0)))
            var shortage := 0 if bool(rule.get("locked",false)) else maxi(0,target-warehouse.available_quantity(state,resource))
            var quantity := mini(held,mini(shortage,int(mini(buying_budget,r24_available_cash(state))/unit)))
            var request := "auto:%s:%s:%d"%[actor.id,resource,state.tick]
            if quantity > 0:
                var bought := merchant_buy_personal_goods(state,actor,resource,quantity,request)
                if bool(bought.get("ok",false)) and not bool(bought.get("replay",false)):
                    buying_budget -= unit*quantity
                    record_pve_trip_sale(state,trip_encounter,bought["receipt"])
            var remaining := int(actor.merchant_goods.get(str(resource),0))
            if remaining > 0:
                # Rich disciples retain one unit when the Sect is already
                # supplied; cash-poor sellers or unmet need can sell all.
                var keep := 1 if shortage <= 0 and actor.spirit_stones > unit*4 else 0
                var export_quantity := mini(maxi(0,remaining-keep),mini(market_remaining(state),maxi(1,int(state.sect.economy_a_policy.get("market_max_per_sale",5)))))
                if export_quantity > 0:
                    var exported := merchant_export_personal_goods(state,actor,resource,export_quantity,request)
                    if bool(exported.get("ok",false)) and not bool(exported.get("replay",false)):
                        record_pve_trip_sale(state,trip_encounter,exported["receipt"])

# Real R1 ordinary expedition service and cost accounting. The existing
# economy receipt dictionary is the sole journal; no separate wallet or clock.
static func pve_formation_escort_skill(state: SimulationState, member: DiscipleState) -> String:
    if state == null or member == null or not V63LearningSystem.formation_auto_intent(state,member) or not DiscipleRealmProgressV2.progression_ready(member):
        return ""
    if maxi(int(member.v2_realm_progress.get("cultivation",{}).get("realm",0)),int(member.v2_realm_progress.get("body",{}).get("realm",0))) != 1:
        return ""
    var overrides := V63FeatureGates.persisted_preview_overrides(state)
    if not V63HumanSkillCombatSystem.is_enabled(state,overrides) or not V63FeatureGates.is_enabled("formation_skill_combat",overrides):
        return ""
    var best := ""
    var best_priority := -1
    for raw in member.v63_equipped_skill_ids:
        var id := str(raw)
        if not member.v63_learned_skill_nodes.has(id):
            continue
        var skill := V63FormationSkillCombatSystem.skill_definition(id)
        if str(skill.get("slot","")) not in ["active","ultimate"]:
            continue
        var priority := int({"guard":3,"slow":2,"formation_zone":1,"damage":0}.get(str(skill.get("effect","")),-1))
        if priority > best_priority:
            best = id
            best_priority = priority
    return best

static func pve_formation_escort_role(skill_id: String) -> String:
    var skill := V63FormationSkillCombatSystem.skill_definition(skill_id)
    return str({"guard":"protection","slow":"control","formation_zone":"zone_damage","damage":"damage"}.get(str(skill.get("effect","")),"unknown"))

# Previous net already includes the previous escort fee. Restore only that
# actual fee and remove any specialist income before comparing a new quote.
# Unknown/unpriced goods never become forecast revenue.
# Only completed ordinary trips, not learners/withdrawals/interrupted work.
static func _latest_commercial_trip_member(state: SimulationState, member: DiscipleState) -> Dictionary:
    if state == null or member == null:
        return {}
    var latest_tick := -1
    var latest: Dictionary = {}
    var ids: Array = state.sect.economy_a_receipts.keys()
    ids.sort()
    for raw in ids:
        var trip: Dictionary = state.sect.economy_a_receipts[raw]
        if str(trip.get("kind","")) != "pve_autonomous_trip" or str(trip.get("status","")) != "completed" or bool(trip.get("interrupted",false)):
            continue
        var row: Dictionary = trip.get("members",{}).get(str(member.id),{})
        var tick := int(trip.get("settled_tick",-1))
        if row.is_empty() or not row.has("net_cents") or bool(row.get("practice",false)) or bool(row.get("withdrawn",false)) or tick < latest_tick or tick > state.tick:
            continue
        latest_tick = tick
        latest = {"row":row,"tick":tick}
    return latest

# Realized net plus the most favorable existing gross sell quote for each
# unresolved unit. Unknown expenses can only decrease net. Never settle
# these goods, pay a wage, mint LT or label an incomplete trip as complete.
static func pve_trip_cash_ceiling(state: SimulationState, row: Dictionary) -> Dictionary:
    if state == null or not row.has("net_cents") or not row.has("unsold") or not row["unsold"] is Dictionary:
        return {}
    var cents := int(row["net_cents"])
    var economy := EconomySystem.new()
    for resource in row["unsold"]:
        var quantity := int(row["unsold"][resource])
        if quantity <= 0:
            continue
        var unit := economy.market_sell_price(StringName(str(resource)),state)
        if unit <= 0 or not economy.personal_goods_eligible(state,StringName(str(resource))) or quantity > int(V2_MAX_STONES/unit):
            return {}
        var gross_cents := quantity*unit*100
        if cents > V2_MAX_STONES*100-gross_cents:
            return {}
        cents += gross_cents
    return {"cents":cents}

static func pve_escort_can_profit(state: SimulationState, member: DiscipleState, new_fee: int) -> bool:
    if member == null or new_fee <= 0:
        return false
    var latest := _latest_commercial_trip_member(state,member)
    if latest.is_empty():
        return int(member.metrics.get("pve_last_trip_complete",0)) != 1 or int(member.metrics.get("pve_last_trip_net_cents",0)) > new_fee*100
    var row: Dictionary = latest["row"]
    var ceiling := pve_trip_cash_ceiling(state,row)
    if ceiling.is_empty():
        return not bool(row.get("complete",false))
    var comparable := int(ceiling["cents"])+100*(int(row.get("formation_paid",0))-int(row.get("formation_received",0)))
    return comparable > new_fee*100

static func _formation_practice_observed(record: Dictionary, field: String, encounter: String) -> bool:
    var maps: Dictionary = record.get(field,{})
    for raw in maps.values():
        if raw is Dictionary and bool(raw.get(encounter,false)):
            return true
    return false

static func pve_trip_talisman_cost_cents(price: int, acquired: int, remaining: int, used: int) -> int:
    if price <= 0 or acquired <= 0 or remaining < 0 or remaining > acquired or used < 0 or used > remaining:
        return -1
    # Cumulative allocation preserves every cent across partial trips.
    var before := floori(float(price)*100.0*float(acquired-remaining)/float(acquired))
    var after := floori(float(price)*100.0*float(acquired-remaining+used)/float(acquired))
    return after-before

func _pve_trip_talisman_basis(state: SimulationState, member: DiscipleState) -> Dictionary:
    var result: Dictionary = {}
    for entry in R24EarnedGear.equipped_talismans(state,member):
        var item_id := str(entry["item_id"])
        var latest := -1
        for raw in state.sect.economy_a_receipts:
            if not str(raw).begins_with("merchant-special:"):
                continue
            var receipt: Dictionary = state.sect.economy_a_receipts[raw]
            if str(receipt.get("product_kind","")) != "talisman_attune" or str(receipt.get("disciple_id","")) != str(member.id) or str(receipt.get("item_id","")) != item_id or str(receipt.get("variant","")) != str(entry.get("variant","")) or int(receipt.get("tick",-1)) < latest:
                continue
            var acquired := int(receipt.get("charges_at_purchase",0))
            var remaining := int(entry.get("charges",0))
            if pve_trip_talisman_cost_cents(int(receipt.get("cost",0)),acquired,remaining,0) < 0:
                continue
            latest = int(receipt["tick"])
            result[item_id] = {"price":int(receipt["cost"]),"acquired":acquired,"remaining":remaining,"receipt":str(raw)}
    return result

func open_pve_trip(state: SimulationState, battle: MapBattleV2, offer: Dictionary) -> Dictionary:
    if state == null or battle == null or not battle.encounter_id.begins_with("pve:auto_hunter:") or not live_business_enabled(state):
        return {"ok":true}
    var key := "pve-trip:"+battle.encounter_id
    if state.sect.economy_a_receipts.has(key):
        return {"ok":false,"reason":"duplicate_trip_admission"}
    var members: Dictionary = {}
    for raw in battle.actors:
        var actor: Dictionary = battle.actors[raw]
        if str(actor.get("side","")) != "disciple" or bool(actor.get("is_v63_summon",false)):
            continue
        var member: DiscipleState = state.disciples.get(StringName(str(raw)))
        if member == null or member.active_pve_encounter_id != battle.encounter_id:
            return {"ok":false,"reason":"trip_owner_mismatch"}
        var formation_loadout := false
        for skill_id in actor.get("v63_skill_loadout",[]):
            if V63FormationSkillCombatSystem.is_formation_skill(str(skill_id)):
                formation_loadout = true
                break
        members[str(raw)] = {"opening_goods":member.merchant_goods.duplicate(true),"unsold":{},"bounty":0,"sales":0,"formation_paid":0,"formation_received":0,"medicine_quote":0,"talisman_basis":_pve_trip_talisman_basis(state,member),"practice":V63LearningSystem.formation_opening_practice_needed(state,member),"formation_loadout":formation_loadout}
    var provider_id := str(offer.get("provider",""))
    var fees: Dictionary = offer.get("fees",{})
    var gross := 0
    var tax := 0
    var provider: DiscipleState = null
    var skill := str(offer.get("skill",""))
    var sect_fee := int(offer.get("sect_fee",0))
    if sect_fee != 0 and (sect_fee != PVE_ORDINARY_TRIP_SECONDS or not fees.is_empty() or r24_available_cash(state) < sect_fee or members.size() < 2):
        return {"ok":false,"reason":"formation_sect_budget_or_party"}
    if not fees.is_empty() or sect_fee > 0:
        provider = state.disciples.get(StringName(provider_id))
        var actual: Dictionary = battle.actors.get(provider_id,{})
        if provider == null or not members.has(provider_id) or not bool(actual.get("v63_formation_combat_enabled",false)) or not actual.get("v63_skill_loadout",[]).has(skill) or skill.is_empty() or pve_formation_escort_skill(state,provider) != skill:
            return {"ok":false,"reason":"formation_escort_not_in_actual_loadout"}
        for buyer_id in fees:
            var buyer: DiscipleState = state.disciples.get(StringName(str(buyer_id)))
            var buyer_actor: Dictionary = battle.actors.get(str(buyer_id),{})
            var cost := int(fees[buyer_id])
            if buyer == null or buyer == provider or not members.has(str(buyer_id)) or str(buyer_actor.get("party_id","")) != str(actual.get("party_id","")) or not merchant_auto_investment_can_spend(state,buyer,cost,key):
                return {"ok":false,"reason":"formation_escort_buyer_unavailable"}
            gross += cost
        # One existing 120s expedition slot at the locked labor-time anchor.
        if gross+sect_fee != PVE_ORDINARY_TRIP_SECONDS:
            return {"ok":false,"reason":"formation_escort_quote_changed"}
        if sect_fee > 0:
            for id in members:
                if str(battle.actors.get(id,{}).get("party_id","")) != str(actual.get("party_id","")):
                    return {"ok":false,"reason":"formation_sect_party_mismatch"}
        tax = int(gross*clampi(int(state.sect.economy_a_policy.get("labor_tax_pct",LABOR_TAX_PCT)),0,100)/100)
        if provider.spirit_stones > V2_MAX_STONES-(gross-tax) or state.sect.spirit_stones > V2_MAX_STONES-tax:
            return {"ok":false,"reason":"formation_escort_wallet_overflow"}
    # All preconditions passed. Pay the real participant for the reserved
    # escort slot, not a fabricated effect; no minted labor or XP on admission.
    for buyer_id in fees:
        var buyer: DiscipleState = state.disciples[StringName(str(buyer_id))]
        var cost := int(fees[buyer_id])
        buyer.spirit_stones -= cost
        members[str(buyer_id)]["formation_paid"] = cost
    if gross > 0:
        provider.spirit_stones += gross-tax
        state.sect.spirit_stones += tax
        members[provider_id]["formation_received"] = gross-tax
    state.sect.economy_a_receipts[key] = {"kind":"pve_autonomous_trip","status":"active","encounter_id":battle.encounter_id,"tick":state.tick,"day":int(state.tick/V2_DAY_TICKS),"members":members,"formation_provider":provider_id,"formation_skill":skill,"formation_gross":gross,"formation_tax":tax,"formation_net":gross-tax,"formation_sect_reserved":sect_fee,"formation_sect_paid":0}
    state.sect.economy_a_event_count += 1
    return {"ok":true}

func record_pve_trip_kill(state: SimulationState, encounter: String, receipt: Dictionary) -> void:
    var trip: Dictionary = state.sect.economy_a_receipts.get("pve-trip:"+encounter,{})
    var row: Dictionary = trip.get("members",{}).get(str(receipt.get("killer_actor_id","")),{})
    if str(trip.get("status","")) != "active" or row.is_empty():
        return
    row["bounty"] = int(row["bounty"])+maxi(0,int(receipt.get("stones",0)))
    var unsold: Dictionary = row["unsold"]
    for resource in receipt.get("personal_items",{}):
        unsold[str(resource)] = int(unsold.get(str(resource),0))+int(receipt["personal_items"][resource])

func record_pve_trip_sale(state: SimulationState, encounter: String, receipt: Dictionary) -> void:
    if encounter.is_empty():
        return
    var trip: Dictionary = state.sect.economy_a_receipts.get("pve-trip:"+encounter,{})
    var row: Dictionary = trip.get("members",{}).get(str(receipt.get("disciple_id","")),{})
    if str(trip.get("status","")) != "active" or row.is_empty():
        return
    var resource := str(receipt.get("resource_id",""))
    var quantity := int(receipt.get("quantity",0))
    if quantity <= 0:
        return
    # FIFO: old goods are not income of this expedition. Unsold new goods
    # remain unresolved rather than being valued as if cash were received.
    var opening: Dictionary = row["opening_goods"]
    var unsold: Dictionary = row["unsold"]
    var old := mini(quantity,maxi(0,int(opening.get(resource,0))))
    opening[resource] = int(opening.get(resource,0))-old
    var fresh := mini(quantity-old,maxi(0,int(unsold.get(resource,0))))
    if fresh <= 0:
        return
    unsold[resource] = int(unsold[resource])-fresh
    var cash := int(receipt.get("cost",0)) if str(receipt.get("kind","")) == "merchant_buyback" else int(receipt.get("personal",0))
    row["sales"] = int(row["sales"])+floori(float(cash)*float(fresh)/float(quantity))

func record_pve_trip_medicine(state: SimulationState, encounter: String, member_id: String, pill: StringName) -> void:
    var trip: Dictionary = state.sect.economy_a_receipts.get("pve-trip:"+encounter,{})
    var row: Dictionary = trip.get("members",{}).get(member_id,{})
    if str(trip.get("status","")) == "active" and not row.is_empty():
        row["medicine_quote"] = int(row["medicine_quote"])+maxi(0,int(merchant_medicine_prices(pill).get("internal",0)))

# A player may withdraw one member while leaving the original trip alive.
# Preserve the actual observed use journal before removing that actor.
# No retrospective refund or invented cost; mixed/manual trips are incomplete.
func record_pve_trip_withdrawal(state: SimulationState, encounter: String, member_id: String, actor: Dictionary) -> void:
    var trip: Dictionary = state.sect.economy_a_receipts.get("pve-trip:"+encounter,{})
    var row: Dictionary = trip.get("members",{}).get(member_id,{})
    if str(trip.get("status","")) != "active" or row.is_empty():
        return
    row["withdrawn"] = true
    row["withdrawal_usage"] = actor.get("r24_talisman_usage",{}).duplicate(true)
    row["withdrawal_spent"] = actor.get("r24_talisman_spent",{}).duplicate(true)
    trip["interrupted"] = true

func close_pve_trip(state: SimulationState, battle: MapBattleV2) -> void:
    var trip: Dictionary = state.sect.economy_a_receipts.get("pve-trip:"+battle.encounter_id,{})
    if str(trip.get("status","")) != "active" or not state.sect.v2_pve_settlement_receipts.has(battle.encounter_id):
        return
    var members: Dictionary = trip["members"]
    # Completed shared escort only, actual elapsed seconds capped at the
    # reserved ordinary slot. A withdrawn/interrupted party is not a delivery.
    var reserved := int(trip.get("formation_sect_reserved",0))
    var provider_id := str(trip.get("formation_provider",""))
    if reserved > 0 and not bool(trip.get("interrupted",false)) and members.has(provider_id) and battle.actors.has(provider_id):
        var provider: DiscipleState = state.disciples.get(StringName(provider_id))
        var seconds := mini(reserved,maxi(0,floori(battle.now)))
        var contract := sect_specialist_contract(state,provider,WorkforceSystem.PROF_FORMATION,seconds)
        if not contract.is_empty():
            var paid := settle_production_income(state,provider,"formation-escort:"+battle.encounter_id,0,{"profession":"formation","encounter_id":battle.encounter_id,"skill":str(trip.get("formation_skill",""))},contract)
            if bool(paid.get("ok",false)):
                var salary: Dictionary = paid["receipt"]
                trip["formation_sect_paid"] = int(salary["labor_gross"])
                trip["formation_gross"] = int(salary["labor_gross"])
                trip["formation_tax"] = int(salary["labor_tax"])
                trip["formation_net"] = int(salary["labor_worker_net"])
                members[provider_id]["formation_received"] = int(salary["labor_worker_net"])
    for id in members:
        var row: Dictionary = members[id]
        var actor: Dictionary = battle.actors.get(str(id),{})
        var used: Dictionary = {}
        var usage: Dictionary = row.get("withdrawal_usage",{}) if bool(row.get("withdrawn",false)) else actor.get("r24_talisman_usage",{})
        var spent: Dictionary = row.get("withdrawal_spent",{}) if bool(row.get("withdrawn",false)) else actor.get("r24_talisman_spent",{})
        for item_id in usage:
            used[str(item_id)] = int(usage[item_id].get("count",0))
        for item_id in spent:
            used[str(item_id)] = maxi(1,int(used.get(str(item_id),0)))
        var cost_cents := 0
        var complete := not actor.is_empty() and not bool(trip.get("interrupted",false))
        # Sustained upkeep is a separate seven-day warehouse credit; the
        # current charge ledger cannot price it as a consumed personal item.
        for entry in actor.get("r24_context_effects",[]):
            if str(entry.get("channel","")) != "talisman":
                continue
            var talisman_row: Dictionary = R24EarnedGear.talisman_catalogue().get(str(entry.get("variant","")),{})
            # Life-only sustained Phu has no PvE upkeep consumer.
            if str(talisman_row.get("mode","")) == "sustained" and str(talisman_row.get("life_kind","")).is_empty():
                complete = false
        for item_id in used:
            var basis: Dictionary = row["talisman_basis"].get(item_id,{})
            var cents := pve_trip_talisman_cost_cents(int(basis.get("price",0)),int(basis.get("acquired",0)),int(basis.get("remaining",0)),int(used[item_id]))
            if cents < 0:
                complete = false
            else:
                cost_cents += cents
        for amount in row["unsold"].values():
            if int(amount) > 0:
                complete = false
        var net := 100*(int(row["bounty"])+int(row["sales"])+int(row["formation_received"])-int(row["formation_paid"]))-cost_cents
        row["talisman_cost_cents"] = cost_cents
        row["net_cents"] = net
        row["net_after_sect_medicine_quote_cents"] = net-100*int(row["medicine_quote"])
        row["complete"] = complete
        var member: DiscipleState = state.disciples.get(StringName(str(id)))
        if member != null and not bool(row.get("practice",false)):
            member.metrics["pve_last_trip_day"] = int(state.tick/V2_DAY_TICKS)
            member.metrics["pve_last_trip_net_cents"] = net
            member.metrics["pve_last_trip_complete"] = 1 if complete else 0
            var ceiling := pve_trip_cash_ceiling(state,row) if not bool(trip.get("interrupted",false)) and not bool(row.get("withdrawn",false)) else {}
            member.metrics["pve_last_trip_ceiling_known"] = 1 if not ceiling.is_empty() else 0
            member.metrics["pve_last_trip_ceiling_cents"] = int(ceiling.get("cents",0))
    # The canonical terminal mastery receipts have already been settled.
    # This is proof of applied skill practice, not a damage-prevented estimate.
    var skill_id := str(trip.get("formation_skill",""))
    if not provider_id.is_empty() and not skill_id.is_empty():
        var specialist: DiscipleState = state.disciples.get(StringName(provider_id))
        if specialist != null:
            var learned: Dictionary = specialist.v63_learned_skill_nodes.get(skill_id,{})
            trip["formation_delivery"] = {"role":pve_formation_escort_role(skill_id),"skill_id":skill_id,"effect_observed":_formation_practice_observed(learned,"r24_effect_practice",battle.encounter_id),"damage_observed":_formation_practice_observed(learned,"r24_damage_practice",battle.encounter_id)}
    trip["status"] = "completed"
    trip["settled_tick"] = state.tick
    trip["combat_seconds"] = battle.now
    state.sect.economy_a_event_count += 1

# Only an authoritative terminal receipt can close the commercial journal.
# This is called at the same terminal Save barrier (including defeat and
# explicit return), not just from the autonomous command's happy path.
func settle_pve_trip_terminal(state: SimulationState, battle: MapBattleV2) -> void:
    var trip: Dictionary = state.sect.economy_a_receipts.get("pve-trip:"+battle.encounter_id,{})
    if str(trip.get("status","")) != "active" or not state.sect.v2_pve_settlement_receipts.has(battle.encounter_id):
        return
    var members: Array = []
    for raw in battle.actors:
        var actor: Dictionary = battle.actors[raw]
        if str(actor.get("side","")) == "disciple" and not bool(actor.get("is_v63_summon",false)):
            if trip.get("members",{}).has(str(raw)):
                members.append(str(raw))
            else:
                trip["interrupted"] = true
    if members.size() != trip.get("members",{}).size():
        trip["interrupted"] = true
    if not members.is_empty():
        auto_personal_trade(state,members,battle.encounter_id)
    close_pve_trip(state,battle)

# Read-only supply check for the existing workforce planner. No new
# occupation or pricing rule: use the same provider qualifications and
# minimum possible split of the authored 120-second slot.
static func pve_formation_supply_blocked(state: SimulationState, member: DiscipleState) -> bool:
    if member == null or V63LearningSystem.formation_opening_practice_needed(state,member) or not pve_formation_escort_skill(state,member).is_empty():
        return false
    if maxi(int(member.v2_realm_progress.get("cultivation",{}).get("realm",0)),int(member.v2_realm_progress.get("body",{}).get("realm",0))) != 1:
        return false
    var has_supplier := false
    var available := false
    for raw in state.disciples.values():
        var provider: DiscipleState = raw
        if not WorkforceSystem.pve_hunt_intent(state,provider) or pve_formation_escort_skill(state,provider).is_empty():
            continue
        has_supplier = true
        if WorkforceSystem.pve_priority_ready(provider) and R24EarnedGear.worker_available_for_mentoring(state,provider):
            var talisman := R24EarnedGear.hunt_talisman_status(state,provider)
            if not bool(talisman.get("required",false)) or bool(talisman.get("ready",false)):
                available = true
    if not has_supplier:
        return false
    var customers := clampi(WorkforceSystem.pve_priority_target(state)-1,1,5)
    var minimum := ceili(float(PVE_ORDINARY_TRIP_SECONDS)/float(customers))
    var economy := EconomySystem.new()
    return not available or not economy.merchant_auto_investment_can_spend(state,member,minimum,"pve-formation-funding:"+str(member.id))

# A nonpositive complete trip or provably nonpositive optimistic ceiling
# suspends commercial hunts for the same game day. Unknown remains unknown.
# Practice and specialist contracts keep their existing separate routes.
static func pve_trip_loss_blocked(state: SimulationState, member: DiscipleState) -> bool:
    if state == null or member == null or int(member.metrics.get("pve_last_trip_day",-1)) != int(state.tick/V2_DAY_TICKS) or int(member.metrics.get("pve_last_trip_net_cents",1)) > 0 or V63LearningSystem.formation_opening_practice_needed(state,member):
        return false
    if int(member.metrics.get("pve_last_trip_complete",0)) == 1:
        return true
    if member.metrics.has("pve_last_trip_ceiling_known"):
        return int(member.metrics["pve_last_trip_ceiling_known"]) == 1 and int(member.metrics.get("pve_last_trip_ceiling_cents",1)) <= 0
    # Existing earned saves have no ceiling metric; read their exact latest
    # terminal receipt without rewriting old history or granting money.
    var latest := _latest_commercial_trip_member(state,member)
    if latest.is_empty() or int(int(latest["tick"])/V2_DAY_TICKS) != int(state.tick/V2_DAY_TICKS):
        return false
    var row: Dictionary = latest["row"]
    if int(row.get("net_cents",1)) != int(member.metrics.get("pve_last_trip_net_cents",1)):
        return false
    var ceiling := pve_trip_cash_ceiling(state,row)
    return not ceiling.is_empty() and int(ceiling["cents"]) <= 0

# Existing paid timed attunements reserve personal cash by their own job
# snapshot. No second ledger and cancellation releases the reservation.
func merchant_reserved_personal_cash(state: SimulationState, actor: DiscipleState, except_receipt: String = "") -> int:
    var reserved := 0
    if state == null or actor == null:
        return reserved
    for site in state.buildings.values():
        if not site is BuildingState or site.building_type != BuildingSystem.TYPE_R24_FORGE:
            continue
        for job in site.production_state.get("jobs",[]):
            if str(job.get("merchant_buyer","")) != str(actor.id):
                continue
            var key := "merchant-special:"+str(job.get("job_id",""))
            if key != except_receipt and not state.sect.economy_a_receipts.has(key):
                reserved += maxi(0,int(job.get("merchant_price",0)))
    return reserved

# Personal purchases do not consume the last basic recovery budget. The
# authored item value or material + service quote scales with content tier.
func merchant_recovery_reserve(actor: DiscipleState) -> int:
    if actor == null:
        return 0
    var realm := clampi(int(actor.v2_realm_progress.get("cultivation",{}).get("realm",1)),1,30)
    return maxi(10,2*int(merchant_medicine_prices(MedicineCatalogueV2.item_id(MedicineCatalogueV2.FAMILY_HEAL,realm,1)).get("internal",0)))

func merchant_can_spend(state: SimulationState, actor: DiscipleState, cost: int, receipt_key: String, reserve: bool = true) -> bool:
    if actor == null or state == null or cost <= 0 or state.disciples.get(actor.id) != actor or state.sect.economy_a_receipts.has(receipt_key) or state.sect.spirit_stones > V2_MAX_STONES-cost:
        return false
    var floor_cash := merchant_recovery_reserve(actor) if reserve else 0
    var available := maxi(0,actor.spirit_stones-merchant_reserved_personal_cash(state,actor,receipt_key))
    return available >= cost and available-cost >= floor_cash

# D16 balanced optional budget from actual receipts and reserved cash.
func merchant_optional_budget(state: SimulationState, actor: DiscipleState) -> int:
    if state == null or actor == null:
        return 0
    var reserved := merchant_reserved_personal_cash(state,actor)
    var free := maxi(0,actor.spirit_stones-merchant_recovery_reserve(actor)-reserved)
    if free <= 0:
        return 0
    var spent := 0
    var day := int(state.tick/V2_DAY_TICKS)
    for raw in state.sect.economy_a_receipts.values():
        if not raw is Dictionary or int(raw.get("day",-1)) != day:
            continue
        if str(raw.get("kind","")) == "merchant_equipment" and str(raw.get("disciple_id","")) == str(actor.id):
            spent += maxi(0,int(raw.get("cost",0))-int(raw.get("refund",0)))
        elif str(raw.get("kind","")) == "pve_autonomous_trip":
            var member: Dictionary = raw.get("members",{}).get(str(actor.id),{})
            spent += maxi(0,int(member.get("formation_paid",0)))
    return clampi(int(float(free+reserved+spent)*0.30)-reserved-spent,0,free)

func merchant_auto_investment_can_spend(state: SimulationState, actor: DiscipleState, cost: int, receipt_key: String) -> bool:
    if not merchant_can_spend(state,actor,cost,receipt_key):
        return false
    if cost > int(float(maxi(0,actor.spirit_stones-merchant_recovery_reserve(actor)))*0.30):
        return false
    return cost <= merchant_optional_budget(state,actor)

# Protect the next real funded medicine BOM; non-overlapping orders may run.
func optional_inputs_preserve_medicine(state: SimulationState, inputs: Dictionary) -> bool:
    if not live_business_enabled(state) or inputs.is_empty() or not SX01PillPolicy.active(state):
        return true
    var hall := BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_ALCHEMY_HALL)
    if hall == null:
        return true
    var plan := SX01PillPolicy.funded_demand_plan(state,hall,null,false)
    var requirements: Dictionary = plan.get("requirements",{})
    var warehouse := WarehouseSystem.new()
    for resource in inputs:
        var protected_quantity := maxi(0,int(requirements.get(resource,0)))
        if protected_quantity > 0 and warehouse.available_quantity(state,StringName(str(resource))) < int(inputs[resource])+protected_quantity:
            return false
    return true

static func merchant_gear_grade_quote(base: int, grade: int) -> int:
    return maxi(1,ceili(float(base)*float([1.0,1.25,1.65,2.3,3.5,5.0][clampi(grade,1,6)-1])))

func merchant_gear_price(item: Dictionary) -> int:
    if not bool(item.get("r24_earned",false)) or not R24EarnedGear.valid_item(item):
        return 0
    return merchant_gear_grade_quote(int(item.get("price",0)),R24EarnedGear.xp_grade(item))

# A trade-in is allowed only against the actual receipt of the current
# owner's last paid acquisition. No grant, investment or historic item is
# silently priced as cash. The net charge remains a nonnegative transfer.
func merchant_trade_in_credit(state: SimulationState, actor: DiscipleState, old_item: Dictionary, new_price: int) -> int:
    if old_item.is_empty() or new_price <= 1 or str(old_item.get("owner_id","")) != str(actor.id):
        return 0
    var receipt_key := str(old_item.get("merchant_purchase_receipt",""))
    var receipt: Dictionary = state.sect.economy_a_receipts.get(receipt_key,{})
    if receipt_key.is_empty() or str(receipt.get("kind","")) != "merchant_equipment" or str(receipt.get("product_kind","")) != "gear" or str(receipt.get("disciple_id","")) != str(actor.id) or str(receipt.get("item_id","")) != str(old_item.get("id","")):
        return 0
    return mini(new_price-1,mini(int(merchant_gear_price(old_item)/2),int(maxi(0,int(receipt.get("cost",0)))/2)))

# The same conservative internal trade-in convention as gear. Only the
# actual paid current owner can receive a discount; no standalone cash grant.
func merchant_talisman_trade_in_credit(state: SimulationState, actor: DiscipleState, old_item: Dictionary, purchase_key: String, new_price: int) -> int:
    if state == null or actor == null or new_price <= 1 or str(old_item.get("owner_id","")) != str(actor.id):
        return 0
    var row: Dictionary = R24EarnedGear.talisman_catalogue().get(str(old_item.get("variant","")),{})
    var realm := int(actor.v2_realm_progress.get("cultivation",{}).get("realm",0))
    if str(row.get("life_kind","")) != "cultivation" or realm <= int(row.get("life_realm_max",30)):
        return 0
    var paid: Dictionary = state.sect.economy_a_receipts.get(purchase_key,{})
    if not purchase_key.begins_with("merchant-special:") or str(paid.get("kind","")) != "merchant_equipment" or str(paid.get("product_kind","")) != "talisman_attune" or str(paid.get("disciple_id","")) != str(actor.id) or str(paid.get("item_id","")) != str(old_item.get("id","")) or str(paid.get("variant","")) != str(old_item.get("variant","")) or int(paid.get("tick",-1)) != int(old_item.get("life_attuned_tick",-2)):
        return 0
    var original := maxi(0,int(paid.get("cost",0))-int(paid.get("refund",0)))
    var old_quote := merchant_special_price(row,old_item,false)
    return maxi(0,mini(new_price-1,mini(int(old_quote/2),int(original/2))))

# Internal enhancement service price from the existing real recipe.
# Crystal and ward values use authored material batches, NOT NPC sale rights.
# For new late-game personal services, price the actually consumed owned
# materials against the existing realizable NPC sale value. Unsellable
# inputs retain their authored reference; never grant a new sale right.
func _merchant_enhancement_input_value(registry: ResourceRegistry, resource: StringName, state: SimulationState, use_sale_value: bool) -> int:
    var reference := _merchant_material_value(registry,resource)
    if use_sale_value:
        var sale := market_sell_price(resource,state)
        if sale > 0:
            return sale
    return reference

func _merchant_enhancement_unit(template_id: String, resource: StringName, registry: ResourceRegistry, state: SimulationState, use_sale_value: bool) -> int:
    var ordinary := _merchant_enhancement_input_value(registry,resource,state,use_sale_value)
    if ordinary > 0:
        return ordinary
    var crystal := R24EarnedGear.enhancement_material_quote(template_id,"enhance_crystal")
    if not bool(crystal.get("ok",false)):
        return 0
    var crystal_cost := int(crystal["fee_lt"])+maxi(int(crystal["seconds"]),ceili(float(crystal["wage_cents"][0])/100.0))
    for ingredient in crystal["bom"]:
        var value := _merchant_enhancement_input_value(registry,StringName(ingredient),state,use_sale_value)
        if value <= 0:
            return 0
        crystal_cost += value*int(crystal["bom"][ingredient])
    var crystal_unit := ceili(float(crystal_cost)/float(maxi(1,int(crystal["output_count"]))))
    if resource == StringName(crystal["output_id"]):
        return crystal_unit
    var ward := R24EarnedGear.enhancement_material_quote(template_id,"enhance_ward")
    if not bool(ward.get("ok",false)) or resource != StringName(ward["output_id"]):
        return 0
    var ward_cost := int(ward["fee_lt"])+maxi(int(ward["seconds"]),ceili(float(ward["wage_cents"][0])/100.0))
    for ingredient in ward["bom"]:
        var value := crystal_unit if str(ingredient) == str(crystal["output_id"]) else _merchant_enhancement_input_value(registry,StringName(ingredient),state,use_sale_value)
        if value <= 0:
            return 0
        ward_cost += value*int(ward["bom"][ingredient])
    return ceili(float(ward_cost)/float(maxi(1,int(ward["output_count"]))))

func merchant_enhancement_price(template_id: String, inputs: Dictionary, fee: int, wage_cents: int, state: SimulationState = null) -> int:
    if fee < 0 or wage_cents < 0 or inputs.is_empty():
        return 0
    var registry := ResourceRegistry.new()
    var materials := 0
    var use_sale_value := live_business_enabled(state) and int(R24EarnedGear.definition(template_id).get("realm",0)) >= 25
    for resource in inputs:
        var unit := _merchant_enhancement_unit(template_id,StringName(resource),registry,state,use_sale_value)
        if unit <= 0 or int(inputs[resource]) <= 0:
            return 0
        materials += unit*int(inputs[resource])
    # Charge the authored fee and contracted wage once, at face value.
    # Only materials carry the existing 20% internal merchant margin.
    var cost := ceili(float(materials)*1.2)+fee+ceili(float(wage_cents)/100.0)
    return cost if cost > 0 and cost <= int(V2_MAX_STONES/2) else 0

# One independent starter-product NPC channel, sharing the existing finite
# sale quota. External sale consumes actual stock; production wage is paid
# once by treasury, not a second time by the market.
const STARTER_TALISMAN_ID := "design.phu.02.r01"
const TALISMAN_EXPORT_PREFIX := "talisman-export:"

func _talisman_export_margin(state: SimulationState, row: Dictionary, item: Dictionary, inputs: Dictionary, fee: int, net_wage: int) -> Dictionary:
    var retail := merchant_special_price(row,item,false)
    var price := int(retail*90/100)
    var material := 0
    for key in inputs:
        var unit := market_purchase_price(state,StringName(str(key)))
        if unit <= 0 or int(inputs[key]) <= 0:
            return {"ok":false,"reason":"talisman_replacement_quote_unavailable"}
        material += unit*int(inputs[key])
    var retained := price-int(price*BUSINESS_DISCIPLE_SHARE_PCT/100)
    var margin := retained-material-fee-net_wage
    return {"ok":price > 0 and margin > 0,"price":price,"replacement_cost":material,"fee":fee,"net_wage":net_wage,"sect_margin_floor":margin}

func npc_starter_talisman_demand(state: SimulationState, row: Dictionary) -> bool:
    if not live_business_enabled(state) or str(row.get("id","")) != STARTER_TALISMAN_ID or market_remaining(state) <= 0:
        return false
    var gross := int(row["minutes"])*60
    var tax := int(gross*clampi(int(state.sect.economy_a_policy.get("labor_tax_pct",LABOR_TAX_PCT)),0,100)/100)
    return bool(_talisman_export_margin(state,row,{"charges":int(row["charges"])},row["inputs"],int(row["fee_lt"]),gross-tax).get("ok",false))

func sell_talisman_to_npc(state: SimulationState, site: BuildingState, item_id: String) -> Dictionary:
    if not live_business_enabled(state) or site == null or state.buildings.get(str(site.id)) != site or site.building_type != BuildingSystem.TYPE_R24_FORGE or item_id.is_empty():
        return {"ok":false,"reason":"talisman_export_invalid"}
    var request := TALISMAN_EXPORT_PREFIX+item_id
    var key := "market:"+request
    var items: Dictionary = site.production_state.get("talismans",{})
    if state.sect.economy_a_receipts.has(key):
        var prior: Dictionary = state.sect.economy_a_receipts[key]
        if str(prior.get("item_id","")) != item_id or str(prior.get("product_kind","")) != "talisman_export" or items.has(item_id):
            return {"ok":false,"reason":"talisman_export_replay_conflict"}
        return {"ok":true,"already_settled":true,"receipt":prior.duplicate(true)}
    if site.status != BuildingSystem.STATUS_ACTIVE or market_remaining(state) <= 0:
        return {"ok":false,"reason":"talisman_export_no_buyer"}
    var item: Dictionary = items.get(item_id,{})
    var job_id := str(item.get("craft_job",""))
    var row: Dictionary = R24EarnedGear.talisman_catalogue().get(str(item.get("variant","")),{})
    if row.is_empty() or not R24EarnedGear.talisman_valid(item) or not R24EarnedGear.talisman_occupies_slot(item) or str(item.get("id","")) != item_id or item_id != "r24_talisman:"+job_id or not str(item.get("owner_id","")).is_empty() or R24EarnedGear.item_reserved(state,item_id) or int(item.get("charges",0)) != int(item.get("admitted_charges",-1)):
        return {"ok":false,"reason":"talisman_export_unavailable"}
    if not str(row.get("life_kind","")).is_empty():
        return {"ok":false,"reason":"life_talisman_internal_market_only"}
    var terminal: Dictionary = site.production_state.get("settled_jobs",{}).get(job_id,{})
    var wage: Dictionary = state.sect.economy_a_receipts.get("wage:"+job_id,{})
    var delivery: Dictionary = wage.get("delivery",{})
    var capital: Dictionary = state.sect.economy_a_receipts.get("capital:"+job_id,{})
    var inputs: Dictionary = delivery.get("inputs",{})
    if str(terminal.get("status","")) != "completed" or str(terminal.get("kind","")) != "talisman_craft" or str(terminal.get("worker_id","")) != str(wage.get("worker_id","")) or str(delivery.get("order_kind","")) != "talisman_craft" or str(delivery.get("template_id","")) != str(item["variant"]) or int(delivery.get("outputs",{}).get(item_id,0)) != 1 or not bool(wage.get("labor_contract",{}).get("treasury_funded",false)) or int(wage.get("labor_gross",0)) <= 0 or str(capital.get("kind","")) != "production_fee" or str(capital.get("site_id","")) != str(site.id) or not R24EarnedGear.persisted_values_match(capital.get("materials",{}),inputs):
        return {"ok":false,"reason":"talisman_export_missing_paid_delivery"}
    var quote := _talisman_export_margin(state,row,item,inputs,int(capital.get("cost",0)),int(wage.get("treasury_net_cost",0)))
    if not bool(quote.get("ok",false)):
        return {"ok":false,"reason":"talisman_export_not_profitable"}
    var price := int(quote["price"])
    if price > V2_MAX_STONES-state.sect.spirit_stones:
        return {"ok":false,"reason":"talisman_export_overflow"}
    sync_market_day(state)
    var day := int(state.tick/V2_DAY_TICKS)
    if state.sect.economy_a_market_day != day:
        state.sect.economy_a_market_day = day
        state.sect.economy_a_market_units_sold = 0
    items.erase(item_id)
    site.production_state["talismans"] = items
    state.sect.economy_a_market_units_sold += 1
    state.sect.spirit_stones += price
    var receipt := {"kind":"market","request_id":request,"product_kind":"talisman_export","resource_id":str(item["variant"]),"item_id":item_id,"craft_job":job_id,"worker_id":str(terminal["worker_id"]),"quantity":1,"unit_price":price,"earned":price,"day":day,"tick":state.tick,"r24_funded_buyer":false,"quote":quote.duplicate(true)}
    _split_business_revenue(state,price,receipt)
    state.sect.economy_a_receipts[key] = receipt
    state.sect.economy_a_event_count += 1
    state.building_event_count += 1
    return {"ok":true,"already_settled":false,"receipt":receipt.duplicate(true)}

func merchant_special_price(row: Dictionary, item: Dictionary, artifact: bool) -> int:
    if row.is_empty():
        return 0
    var registry := ResourceRegistry.new()
    var material := 0
    for ingredient in row.get("inputs",{}):
        var price := _merchant_material_value(registry,StringName(ingredient))
        if price <= 0:
            return 0
        material += price*int(row["inputs"][ingredient])
    var base := maxi(1,ceili(1.2*float(material+int(row.get("fee_lt",0))+60*int(row.get("minutes",0)))))
    if artifact:
        var refined := ceili(float(base)*(1.0+0.25*float(int(item.get("level",0)))))
        return merchant_gear_grade_quote(refined,clampi(int(item.get("craft_grade",1)),1,3))
    if str(row.get("mode","")) == "sustained":
        return base
    return maxi(1,ceili(float(base)*float(int(item.get("charges",0)))/float(maxi(1,int(row.get("charges",1))))))

# Call ONLY after the canonical item owner has committed the transfer, and
# after merchant_can_spend in the same synchronous transaction.
func merchant_record_spend(state: SimulationState, actor: DiscipleState, cost: int, receipt_key: String, product: String, kind: String) -> void:
    actor.spirit_stones -= cost
    state.sect.spirit_stones += cost
    state.sect.economy_a_receipts[receipt_key] = {"kind":"merchant_equipment","product_kind":kind,"disciple_id":str(actor.id),"item_id":product,"cost":cost,"tick":state.tick,"day":int(state.tick/V2_DAY_TICKS)}
    state.sect.economy_a_event_count += 1

# Same non-mutating price/affordability decision for auto-selection and
# the actual purchase. The B3 consumption and receipt still own settlement.
func merchant_pill_charge_quote(state: SimulationState, actor: DiscipleState, resource_id: StringName) -> Dictionary:
    if state == null or actor == null or state.disciples.get(actor.id) != actor or actor.hp <= 0.0:
        return {"ok":false,"reason":"merchant_invalid_buyer"}
    if not live_business_enabled(state):
        return {"ok":true,"listed":0,"charged":0}
    var listed := int(merchant_medicine_prices(resource_id).get("internal",0))
    if listed <= 0:
        return {"ok":false,"reason":"merchant_unpriced_pill"}
    var charged := listed
    var healing := resource_id == &"hoi_xuan_dan" or str(MedicineCatalogueV2.parse_item(resource_id).get("family","")) == MedicineCatalogueV2.FAMILY_HEAL
    if actor.spirit_stones-merchant_reserved_personal_cash(state,actor) < charged:
        if healing and actor.hp/maxf(actor.max_hp,1.0) <= 0.35:
            charged = 0
        else:
            return {"ok":false,"reason":"merchant_personal_cash_shortage"}
    if state.sect.spirit_stones > V2_MAX_STONES-charged:
        return {"ok":false,"reason":"merchant_treasury_overflow"}
    return {"ok":true,"listed":listed,"charged":charged}

func merchant_consume_pill(state: SimulationState, actor: DiscipleState, resource_id: StringName, sequence: int) -> Dictionary:
    if state == null or actor == null:
        return {"ok":false,"reason":"merchant_invalid_buyer"}
    if not live_business_enabled(state):
        return B3PillSatietyV1.consume(state,actor,resource_id,sequence)
    if state.disciples.get(actor.id) != actor or actor.hp <= 0.0:
        return {"ok":false,"reason":"merchant_invalid_buyer"}
    if sequence <= int(actor.b3_pill_state.get("sequence",0)):
        return B3PillSatietyV1.consume(state,actor,resource_id,sequence)
    var key := "merchant-pill:%s:%d"%[actor.id,sequence]
    if state.sect.economy_a_receipts.has(key):
        return {"ok":false,"reason":"merchant_receipt_conflict"}
    var quote := merchant_pill_charge_quote(state,actor,resource_id)
    if not bool(quote.get("ok",false)):
        return quote
    var listed := int(quote["listed"])
    var charged := int(quote["charged"])
    var used := B3PillSatietyV1.consume(state,actor,resource_id,sequence)
    if not bool(used.get("ok",false)) or bool(used.get("replay",false)):
        return used
    actor.spirit_stones -= charged
    state.sect.spirit_stones += charged
    var receipt := {"kind":"merchant_pill","disciple_id":str(actor.id),"resource_id":str(resource_id),
        "sequence":sequence,"quantity":1,"listed_price":listed,"cost":charged,"emergency_subsidy":charged == 0,
        "tick":state.tick,"day":int(state.tick/V2_DAY_TICKS)}
    state.sect.economy_a_receipts[key] = receipt
    state.sect.economy_a_event_count += 1
    used["merchant_receipt"] = receipt.duplicate(true)
    return used

func market_sell_price(resource_id: StringName, state: SimulationState = null) -> int:
    if ResourceRegistry.V3_SPECIAL_HERBS.has(str(resource_id)):
        if not live_business_enabled(state) or not bool(state.sect.economy_a_policy.get("economy_v3_r1_r3",false)):
            return 0
        return market_sell_price(ResourceRegistry.v3_special_base(resource_id),state)
    if ResourceRegistry.v3_crop_grade(resource_id) > 1:
        # Explicit surplus liquidation, same base price until measured
        # marginal grade valuation is accepted. No speculative rarity mint.
        if not live_business_enabled(state) or not bool(state.sect.economy_a_policy.get("economy_v3_r1_r3",false)):
            return 0
        return market_sell_price(ResourceRegistry.v3_crop_base(resource_id),state)
    if R24_SALE_PRICES.has(str(resource_id)):
        return int(R24_SALE_PRICES[str(resource_id)])
    if V2_MARKET_SELLABLE.has(str(resource_id)):
        return int(ResourceRegistry.new().definition(resource_id).get("market_value",0))
    if not live_business_enabled(state):
        return 0
    if R24_SOURCE_WAGE_CENTS.has(str(resource_id)) or BuildingSystem.FOREST_MATERIAL_OPTIONS.has(str(resource_id)) or str(resource_id) in ["ore_r01_c2","ore_r02_c2","yeu_dan"]:
        return maxi(1,int(_merchant_material_value(ResourceRegistry.new(),resource_id)/2))
    if not MedicineCatalogueV2.parse_item(resource_id).is_empty():
        return int(merchant_medicine_prices(resource_id).get("export",0))
    return 0

func market_purchase_price(state: SimulationState, resource_id: StringName) -> int:
    if not V2_MARKET_CATALOG.has(str(resource_id)):
        return 0
    # Internal PVE-BAL01 Shop prices use existing NPC stock/quota/receipt
    # and keep the player/legacy prices untouched while pilot is disabled.
    var base_value := PveR12BalanceV1.npc_purchase_base_price(state,resource_id)
    if base_value <= 0:
        base_value = int(V57_BODY_GATE_BASE_PRICES.get(str(resource_id),0))
    if base_value <= 0:
        base_value = int(ResourceRegistry.new().definition(resource_id).get("market_value",0))
    return base_value * maxi(int(state.sect.economy_a_policy.get("market_buy_markup",2)),1)

# Player buys from durable NPC stock; Warehouse receives the actual item before
# Sect Stones are debited. Every rejection leaves currency and goods unchanged.
func buy_from_npc_v1(state: SimulationState, resource_id: StringName, quantity: int, request_id: String) -> Dictionary:
    if state == null or not state.sect.economy_a_enabled:
        return {"ok":false,"reason":"economy_a_disabled"}
    if request_id.is_empty():
        return {"ok":false,"reason":"missing_request_id"}
    var receipt_id := "market-buy:%s" % request_id
    if state.sect.economy_a_receipts.has(receipt_id):
        var prior = state.sect.economy_a_receipts[receipt_id]
        if not (prior is Dictionary) or str(prior.get("resource_id","")) != str(resource_id) or int(prior.get("quantity",-1)) != quantity:
            return {"ok":false,"reason":"conflicting_market_replay"}
        return {"ok":true,"already_settled":true,"receipt":prior.duplicate(true)}
    # ECO-02: a closed NPC market must reject before even generating
    # merchant restock. An attempted purchase is not a valid stock source.
    if int(state.sect.economy_a_policy.get("market_daily_units",20)) == 0:
        return {"ok":false,"reason":"npc_no_buyers_or_daily_quota"}
    sync_market_day(state)
    var per_buy := maxi(int(state.sect.economy_a_policy.get("market_max_per_buy",5)),1)
    var unit_price := market_purchase_price(state,resource_id)
    if quantity <= 0 or quantity > per_buy or quantity > market_buy_remaining(state) or unit_price <= 0:
        return {"ok":false,"reason":"invalid_or_over_demand_buy"}
    var available := int(state.sect.economy_a_market_stock.get(str(resource_id),0))
    if available < quantity:
        return {"ok":false,"reason":"merchant_stock_missing"}
    var cost := unit_price*quantity
    if r24_available_cash(state) < cost:
        return {"ok":false,"reason":"insufficient_spirit_stones"}
    var warehouse := WarehouseSystem.new()
    if not warehouse.add(state,resource_id,quantity):
        return {"ok":false,"reason":"warehouse_rejected"}
    state.sect.economy_a_market_stock[str(resource_id)] = available-quantity
    state.sect.economy_a_market_units_bought += quantity
    state.sect.spirit_stones -= cost
    if resource_id == &"linh_tuyen_chi_tam_manh":
        # Keep the existing exact 100 fragments -> one real heart rule.
        # A purchase never creates a heart until the Warehouse has 100.
        BuildingSystem.new().convert_linh_tuyen_fragments(state)
    var day := int(state.tick / V2_DAY_TICKS)
    var receipt := {"kind":"market_buy","request_id":request_id,"resource_id":str(resource_id),"quantity":quantity,"unit_price":unit_price,"cost":cost,"day":day,"tick":state.tick}
    state.sect.economy_a_receipts[receipt_id] = receipt
    state.sect.economy_a_event_count += 1
    return {"ok":true,"already_settled":false,"receipt":receipt.duplicate(true)}

# SX-05: one click can buy the currently missing Body-gate kit without
# issuing dozens of 5-unit market orders. Partial, source-limited purchases
# are reported as partial and never claim the gate has become clear.
# All stock, player funds and Warehouse effects settle under one receipt.
func buy_missing_body_gate_materials(state: SimulationState,
        disciple_id: StringName, request_id: String) -> Dictionary:
    if state == null or not state.sect.economy_a_enabled or request_id.is_empty()             or request_id.length() > 160 or not state.disciples.has(disciple_id):
        return {"ok":false,"reason":"invalid_body_bundle_request"}
    var receipt_id := "market-body-bundle:"+request_id
    if state.sect.economy_a_receipts.has(receipt_id):
        var old: Dictionary = state.sect.economy_a_receipts[receipt_id]
        var current_realm := int((state.disciples[disciple_id] as DiscipleState).v2_realm_progress.get(
            "body",{}).get("realm",0))
        if str(old.get("disciple_id","")) != str(disciple_id) or int(old.get("source_realm",0)) != current_realm:
            return {"ok":false,"reason":"body_bundle_request_conflict"}
        return {"ok":true,"already_settled":true,"receipt":old.duplicate(true)}
    var preview := DiscipleBodyGateTransactionV2.new().preview_gate(state,disciple_id)
    if not bool(preview.get("ok",false)) or not bool(preview.get("content_available",false)):
        return {"ok":false,"reason":str(preview.get("reason","body_gate_content_missing"))}
    sync_market_day(state)
    var remaining := market_buy_remaining(state)
    var stones := r24_available_cash(state)
    var lines: Array[Dictionary] = []
    var total_cost := 0
    var total_qty := 0
    var warehouse := WarehouseSystem.new()
    for raw_component in preview.get("requirements",[]):
        if not (raw_component is Dictionary):
            continue
        var comp: Dictionary = raw_component
        var item := StringName(comp.get("item_id",""))
        var missing := maxi(0,int(comp.get("need",0))-int(comp.get("available",0)))
        if missing == 0:
            continue
        if bool(comp.get("locked",false)):
            return {"ok":false,"reason":"body_bundle_warehouse_locked"}
        var unit := market_purchase_price(state,item)
        if unit <= 0:
            return {"ok":false,"reason":"body_bundle_item_not_purchasable"}
        var merchant := maxi(0,int(state.sect.economy_a_market_stock.get(str(item),0)))
        var amount := mini(missing,mini(merchant,remaining))
        amount = mini(amount,int((stones-total_cost)/unit))
        if amount <= 0:
            continue
        if amount > WarehouseSystem.MAX_SAFE_STACK-warehouse.quantity(state,item):
            return {"ok":false,"reason":"body_bundle_warehouse_overflow"}
        lines.append({"resource_id":str(item),"quantity":amount,"unit_price":unit})
        total_cost += amount*unit
        total_qty += amount
        remaining -= amount
    if total_qty <= 0 or total_cost <= 0:
        return {"ok":false,"reason":"body_bundle_out_of_stock_quota_or_stones"}
    if total_cost > stones or total_qty > market_buy_remaining(state):
        return {"ok":false,"reason":"body_bundle_balance_changed"}
    var resources_before := state.sect.warehouse_resources.duplicate(true)
    var warehouse_events_before := state.sect.warehouse_event_count
    for line in lines:
        if not warehouse.add(state,StringName(line["resource_id"]),int(line["quantity"])):
            state.sect.warehouse_resources = resources_before
            state.sect.warehouse_event_count = warehouse_events_before
            return {"ok":false,"reason":"body_bundle_stock_commit_failed"}
    for line in lines:
        var id := str(line["resource_id"])
        state.sect.economy_a_market_stock[id] = int(state.sect.economy_a_market_stock.get(id,0))-int(line["quantity"])
    state.sect.economy_a_market_units_bought += total_qty
    state.sect.spirit_stones -= total_cost
    var receipt := {"kind":"market_buy","bundle":"body_gate",
        "disciple_id":str(disciple_id),"source_realm":int(preview.get("source_realm",0)),
        "request_id":request_id,"lines":lines.duplicate(true),
        "quantity":total_qty,"cost":total_cost,
        "day":int(state.tick/V2_DAY_TICKS),"tick":state.tick}
    state.sect.economy_a_receipts[receipt_id] = receipt
    state.sect.economy_a_event_count += 1
    var after := DiscipleBodyGateTransactionV2.new().preview_gate(state,disciple_id)
    var missing_after := 0
    for component in after.get("requirements",[]):
        if component is Dictionary:
            missing_after += maxi(0,int(component.get("need",0))-int(component.get("available",0)))
    return {"ok":true,"already_settled":false,"receipt":receipt.duplicate(true),
        "complete":missing_after == 0,"remaining_missing_units":missing_after}

func market_remaining(state: SimulationState) -> int:
    if state == null or not state.sect.economy_a_enabled:
        return 0
    if int(state.sect.economy_a_policy.get("market_daily_units",20)) == 0:
        return 0
    var current_day := int(state.tick / V2_DAY_TICKS)
    var spent := state.sect.economy_a_market_units_sold if state.sect.economy_a_market_day == current_day else 0
    var dispatch := r7_active_dispatch(state)
    var pending := int(dispatch.get("quantity",0)) if int(dispatch.get("day",-1)) == current_day else 0
    return maxi(effective_market_daily_units(state)-spent-pending,0)

# ECO-02: read-only, canonical sell quote. One truth for the Hall UI
# and the transaction: warehouse reserve/lock, NPC quota and exact sale price.
# A quote never debits stock, pays money, or replenishes NPC stock.
func sell_quote_v1(state: SimulationState, resource_id: StringName, quantity: int) -> Dictionary:
    if state == null or not state.sect.economy_a_enabled:
        return {"ok":false,"reason":"economy_a_disabled","max_quantity":0}
    var warehouse := WarehouseSystem.new()
    var stock := warehouse.quantity(state,resource_id)
    var rule := warehouse.rule(state,resource_id)
    var locked := bool(rule.get("locked",false))
    var reserve_min := int(rule.get("reserve_min",0))
    var available := warehouse.available_quantity(state,resource_id)
    var unit_price := market_sell_price(resource_id,state)
    var quota := market_remaining(state)
    var per_sale := maxi(int(state.sect.economy_a_policy.get("market_max_per_sale",5)),1)
    var maximum := mini(available,mini(per_sale,quota)) if unit_price > 0 else 0
    var funded_buyer := market_requires_funded_buyer(state,resource_id)
    if funded_buyer and unit_price > 0:
        maximum = mini(maximum,int(r24_market_escrow_remaining(state)/unit_price))
    var reason := ""
    if unit_price <= 0:
        reason = "resource_not_sellable"
    elif quota <= 0:
        reason = "npc_no_buyers_or_daily_quota"
    elif locked or available <= 0:
        reason = "stock_missing_or_reserved"
    elif funded_buyer and maximum <= 0:
        reason = "r24_buyer_cash_unavailable"
    elif quantity <= 0 or quantity > maximum:
        reason = "invalid_or_over_demand_sale"
    return {
        "ok":reason.is_empty(),"reason":reason,"resource_id":str(resource_id),
        "stock":stock,"reserve_min":reserve_min,"locked":locked,
        "available":available,"quota":quota,"max_per_sale":per_sale,
        "max_quantity":maximum,"quantity":quantity,"unit_price":unit_price,
        "r24_funded_buyer":funded_buyer,
        "earned":unit_price*quantity if reason.is_empty() else 0
    }

# Game-first business income. No separate investment accounts or imaginary
# profit. Split the actual proceeds of a completed sale once, in its receipt.
# Legacy/fixture modes and already-admitted legacy dispatch retain their terms.
const BUSINESS_DISCIPLE_SHARE_PCT := 25
const BUSINESS_COMMON_GOODS := ["thanh_thiet","linh_moc","thanh_linh_thao","linh_coc","ore_r01_c2","ore_r02_c2","huyen_thiet","forest_r01_wood2","forest_r02_wood","forest_r02_wood2"]

func live_business_enabled(state: SimulationState) -> bool:
    return state != null and r24_funded_jobs_enabled(state) and state.runtime_last_wall_unix > 0 \
        and state.sect.v2_training_enabled and SectHallSystemV1.installed(state) \
        and SX01PillPolicy.active(state) and not bool(state.sect.economy_a_policy.get("sx_v55_bulk_production",false))

# Called only after canonical goods debit and actual buyer payment. All
# living owned V2 disciples share the proceeds, including cultivators and
# hunters. Base labor remains the incentive for productive professions.
# Equal shares; integer remainder goes to the lowest personal balance first.
# Wallet overflow/unallocated shares stay in treasury. No new money is minted.
func _split_business_revenue(state: SimulationState, earned: int, receipt: Dictionary) -> void:
    if not live_business_enabled(state) or earned <= 0:
        return
    var ids: Array = []
    for raw_id in state.disciples.keys():
        var actor: DiscipleState = state.disciples[raw_id]
        if actor != null and actor.hp > 0.0 and DiscipleRealmProgressV2.progression_ready(actor):
            ids.append(raw_id)
    ids.sort_custom(func(a,b):
        var lhs: DiscipleState = state.disciples[a]
        var rhs: DiscipleState = state.disciples[b]
        return str(a) < str(b) if lhs.spirit_stones == rhs.spirit_stones else lhs.spirit_stones < rhs.spirit_stones
    )
    var pool := mini(int(earned*BUSINESS_DISCIPLE_SHARE_PCT/100),state.sect.spirit_stones)
    var distributed := 0
    var shares: Dictionary = {}
    if not ids.is_empty():
        var each_share := int(pool/ids.size())
        var remainder := pool%ids.size()
        for index in range(ids.size()):
            var actor: DiscipleState = state.disciples[ids[index]]
            var amount := mini(each_share+(1 if index < remainder else 0),maxi(0,V2_MAX_STONES-actor.spirit_stones))
            if amount <= 0:
                continue
            actor.spirit_stones += amount
            shares[str(actor.id)] = amount
            distributed += amount
    state.sect.spirit_stones -= distributed
    receipt["business_share_pct"] = BUSINESS_DISCIPLE_SHARE_PCT
    receipt["business_distributed"] = distributed
    receipt["business_shares"] = shares
    receipt["business_sect_net"] = earned-distributed

# NPC purchases create external Stones only against an actual, unreserved Sect
# Warehouse debit. request_id is user-action idempotency key across reloads.
func sell_to_npc_v1(state: SimulationState, resource_id: StringName, quantity: int, request_id: String) -> Dictionary:
    if state == null or not state.sect.economy_a_enabled:
        return {"ok":false,"reason":"economy_a_disabled"}
    # Dispatch owns this receipt namespace; an immediate sale must never
    # settle an in-flight contract by consuming a second Warehouse batch.
    if request_id.begins_with(R7_DISPATCH_PREFIX) or request_id.begins_with(TALISMAN_EXPORT_PREFIX):
        return {"ok":false,"reason":"dispatch_receipt_namespace_reserved"}
    if request_id.is_empty():
        return {"ok":false,"reason":"missing_request_id"}
    var receipt_id := "market:%s" % request_id
    if state.sect.economy_a_receipts.has(receipt_id):
        var prior = state.sect.economy_a_receipts[receipt_id]
        if not (prior is Dictionary) or str(prior.get("resource_id","")) != str(resource_id) or int(prior.get("quantity",-1)) != quantity:
            return {"ok":false,"reason":"conflicting_market_replay"}
        return {"ok":true,"already_settled":true,"receipt":prior.duplicate(true)}
    var quote := sell_quote_v1(state,resource_id,quantity)
    if not bool(quote.get("ok",false)):
        return {"ok":false,"reason":str(quote.get("reason","invalid_or_over_demand_sale"))}
    # No callback can mint Stones without the canonical quote plus actual
    # Warehouse.consume below. Do not mutate even NPC restock on rejection.
    sync_market_day(state)
    var unit_price := int(quote["unit_price"])
    var earned := int(quote["earned"])
    if earned > V2_MAX_STONES-state.sect.spirit_stones:
        return {"ok":false,"reason":"stone_overflow"}
    var merchant_stock := int(state.sect.economy_a_market_stock.get(str(resource_id),0))
    if quantity > WarehouseSystem.MAX_SAFE_STACK-merchant_stock:
        return {"ok":false,"reason":"merchant_stock_overflow"}
    var warehouse := WarehouseSystem.new()
    if not warehouse.consume(state,resource_id,quantity):
        return {"ok":false,"reason":"stock_missing_or_reserved"}
    var day := int(state.tick / V2_DAY_TICKS)
    if state.sect.economy_a_market_day != day:
        state.sect.economy_a_market_day = day
        state.sect.economy_a_market_units_sold = 0
    state.sect.economy_a_market_units_sold += quantity
    state.sect.economy_a_market_stock[str(resource_id)] = merchant_stock+quantity
    state.sect.spirit_stones += earned
    var receipt := {"kind":"market","request_id":request_id,"resource_id":str(resource_id),"quantity":quantity,"unit_price":unit_price,"earned":earned,"day":day,"tick":state.tick,"r24_funded_buyer":bool(quote["r24_funded_buyer"])}
    if bool(state.sect.economy_a_policy.get("economy_v3_r1_r3",false)) and WarehouseSystem.v3_unit_scale(resource_id) == WarehouseSystem.V3_BULK_SCALE:
        # Existing NPC sells complete legacy lots, equivalent to 100 V3
        # units. A fractional remainder is never sold or rounded upward.
        receipt["quantity_v3"] = quantity*WarehouseSystem.V3_BULK_SCALE
        receipt["unit_schema"] = 3
        var crop_grade := ResourceRegistry.v3_crop_grade(resource_id)
        if crop_grade > 0:
            receipt["crop_grade"] = crop_grade
            receipt["crop_base_id"] = str(ResourceRegistry.v3_crop_base(resource_id))
    _split_business_revenue(state,earned,receipt)
    state.sect.economy_a_receipts[receipt_id] = receipt
    state.sect.economy_a_event_count += 1
    return {"ok":true,"already_settled":false,"receipt":receipt.duplicate(true)}


# R7 funded local dispatch: a single existing Hall worksite slot carries real
# Warehouse stock to the existing NPC buyer. Ordinary NPC sales keep their
# authorized external-income quota; legacy monster contracts additionally
# reserve funded escrow. New live trades freeze the game-first buyer flag.
const R7_DISPATCH_KEY := "r7_funded_dispatch"
const R7_DISPATCH_PREFIX := "r7-dispatch:"
const R7_DISPATCH_TICKS := 1

static func r7_dispatch_worker(actor: DiscipleState) -> bool:
    return actor != null and str(actor.active_job_id).begins_with(R7_DISPATCH_PREFIX)

func _r7_dispatch_hall(state: SimulationState) -> BuildingState:
    if state == null or not state.p3_7_buildings_enabled:
        return null
    return BuildingSystem.new().primary_building(state,BuildingSystem.TYPE_MAIN_HALL)

func r7_active_dispatch(state: SimulationState) -> Dictionary:
    var hall := _r7_dispatch_hall(state)
    if hall == null:
        return {}
    var raw = hall.production_state.get(R7_DISPATCH_KEY,{})
    return raw.duplicate(true) if raw is Dictionary else {}

func _r7_write_dispatch(hall: BuildingState, job: Dictionary) -> void:
    var data := hall.production_state.duplicate(true)
    if job.is_empty():
        data.erase(R7_DISPATCH_KEY)
    else:
        data[R7_DISPATCH_KEY] = job.duplicate(true)
    hall.production_state = data

# Production policy authorizes sale of ordinary common-goods surplus only,
# with a conservative default stock floor. Existing explicit lock/reserve,
# quotas, buyer funds and canonical goods debit remain authoritative.
# Rare goods still require explicit rules and a qualified logistics worker.
# Prior completed game-day consumption of real graded pills by realm/family.
# Read existing merchant receipts once per dispatch review; no quota/price
# changes, forecasted output, or new persistent counter.
func observed_medicine_day_use(state: SimulationState) -> Dictionary:
    var result: Dictionary = {}
    var day := int(state.tick/V2_DAY_TICKS)-1
    if day < 0 or not live_business_enabled(state):
        return result
    for raw in state.sect.economy_a_receipts.values():
        if not raw is Dictionary or str(raw.get("kind","")) != "merchant_pill" or int(raw.get("day",-1)) != day:
            continue
        var parsed := MedicineCatalogueV2.parse_item(StringName(str(raw.get("resource_id",""))))
        var family := str(parsed.get("family",""))
        var realm := int(parsed.get("realm",0))
        if realm <= 0 or family not in [MedicineCatalogueV2.FAMILY_HEAL,MedicineCatalogueV2.FAMILY_TUVI]:
            continue
        var key := "%d:%s"%[realm,family]
        result[key] = int(result.get(key,0))+maxi(0,int(raw.get("quantity",0)))
    return result

func auto_surplus_dispatch(state: SimulationState) -> Dictionary:
    if not r12_live_consumers_enabled(state) or not state.sect.workforce_enabled or state.sect.work_policy != WorkforceSystem.POLICY_PRODUCTION or not r7_active_dispatch(state).is_empty():
        return {"ok":false,"reason":"auto_dispatch_policy_or_slot"}
    var warehouse := WarehouseSystem.new()
    var workforce := WorkforceSystem.new()
    var organization := OrganizationSystem.new()
    if market_remaining(state) <= 0:
        return {"ok":false,"reason":"auto_dispatch_no_authorized_surplus"}
    var resource_ids: Array = state.sect.warehouse_rules.keys()
    var workshop_inputs: Dictionary = R24EarnedGear.priority_talisman_supply_plan(state).get("inputs",{})
    var business := live_business_enabled(state)
    var observed_medicine := observed_medicine_day_use(state) if business else {}
    var occupied_realms: Dictionary = {}
    if not observed_medicine.is_empty():
        for raw in state.disciples.values():
            var resident: DiscipleState = raw
            if resident != null and resident.hp > 0.0 and DiscipleRealmProgressV2.progression_ready(resident):
                occupied_realms[int(resident.v2_realm_progress.get("cultivation",{}).get("realm",0))] = true
    if business:
        for common in BUSINESS_COMMON_GOODS:
            if not resource_ids.has(common):
                resource_ids.append(common)
        # Include existing priced producer outputs at every authored tier.
        # No new sale rights, Boss drops, gate seals or unknown resources.
        for stored_id in state.sect.warehouse_resources:
            var key := str(stored_id)
            var produced := R24_SOURCE_WAGE_CENTS.has(key) or BuildingSystem.FOREST_MATERIAL_OPTIONS.has(key)
            if (produced or R24_SALE_PRICES.has(key) or key == "yeu_dan" or not MedicineCatalogueV2.parse_item(StringName(stored_id)).is_empty()) and not resource_ids.has(stored_id):
                resource_ids.append(stored_id)
    resource_ids.sort()
    var best := {}
    var common_best := {}
    for raw_id in resource_ids:
        var resource := StringName(raw_id)
        if market_sell_price(resource,state) <= 0:
            continue
        var rule := warehouse.rule(state,resource)
        if bool(rule.get("locked",false)):
            continue
        var floor_stock := int(rule.get("reserve_min",0))
        var common := BUSINESS_COMMON_GOODS.has(str(resource))
        var ordinary_loot := R24_SALE_PRICES.has(str(resource)) or resource == &"yeu_dan"
        var produced := R24_SOURCE_WAGE_CENTS.has(str(resource)) or BuildingSystem.FOREST_MATERIAL_OPTIONS.has(str(resource))
        var medicine := MedicineCatalogueV2.parse_item(resource)
        if floor_stock <= 0:
            # Explicit zero reserve retains old no-auto-sale meaning.
            if not business or (not common and not ordinary_loot and not produced and medicine.is_empty()) or state.sect.warehouse_rules.has(str(resource)):
                continue
            # Loot has no ordinary NPC buyback; retain a larger buffer and
            # require an actual qualified logistics worker for its auto-sale.
            floor_stock = maxi(40,state.disciples.size()*4) if common or produced else maxi(80,state.disciples.size()*8)
            if ordinary_loot:
                floor_stock = maxi(floor_stock,merchant_material_bom_floor(resource))
            if not medicine.is_empty():
                var family := str(medicine["family"])
                if family not in [MedicineCatalogueV2.FAMILY_HEAL,MedicineCatalogueV2.FAMILY_TUVI]:
                    continue
                var policy_key := "target_hoi_xuan_dan" if family == MedicineCatalogueV2.FAMILY_HEAL else "target_tu_khi_dan"
                floor_stock = maxi(floor_stock,int(state.sect.sx01_pill_policy.get(policy_key,0)))
        # Keep the next demanded BOM *in addition to* any player reserve.
        # This is only an automatic sale floor, not a lock on consumption.
        floor_stock = maxi(floor_stock,int(rule.get("reserve_min",0))+int(workshop_inputs.get(str(resource),0)))
        var surplus := maxi(0,warehouse.quantity(state,resource)-floor_stock)
        if surplus > 0 and not medicine.is_empty():
            var realm := int(medicine.get("realm",0))
            var family := str(medicine.get("family",""))
            var daily := int(observed_medicine.get("%d:%s"%[realm,family],0))
            if occupied_realms.has(realm) and daily > 0:
                var held := 0
                for quality in range(1,MedicineCatalogueV2.MAX_QUALITY+1):
                    held += warehouse.quantity(state,MedicineCatalogueV2.item_id(family,realm,quality))
                surplus = mini(surplus,maxi(0,held-daily))
        if surplus <= 0:
            continue
        var first := sell_quote_v1(state,resource,1)
        if not bool(first.get("ok",false)):
            continue
        var quote := sell_quote_v1(state,resource,mini(surplus,int(first["max_quantity"])))
        if bool(quote.get("ok",false)):
            if int(quote["earned"]) > int(best.get("earned",0)):
                best = quote
            # Routine pills are genuine surplus after the medicine floor
            # above. Permit the Hall to sell them if no hauler is available.
            var routine_medicine := not medicine.is_empty() and str(medicine.get("family","")) in [MedicineCatalogueV2.FAMILY_HEAL,MedicineCatalogueV2.FAMILY_TUVI]
            if (common or (business and routine_medicine)) and int(quote["earned"]) > int(common_best.get("earned",0)):
                common_best = quote
    if best.is_empty():
        return {"ok":false,"reason":"auto_dispatch_no_authorized_surplus"}
    var ids: Array = state.disciples.keys()
    ids.sort()
    var wages: Dictionary = {}
    for id in ids:
        var candidate: DiscipleState = state.disciples[id]
        wages[id] = r24_service_wage_cents(state,candidate,WorkforceSystem.PROF_LOGISTICS,300)
    ids.sort_custom(func(a,b):
        var wa := int(wages[a])
        var wb := int(wages[b])
        return str(a) < str(b) if wa == wb else wa < wb
    )
    for id in ids:
        var worker: DiscipleState = state.disciples[id]
        if organization.combat_role_for_disciple(state,worker.id) != OrganizationSystem.ROLE_LOGISTICS:
            continue
        var group: Dictionary = state.sect.work_groups.get(str(worker.work_group_id),{})
        var priorities: Dictionary = group.get("priorities",{})
        # The existing explicit logistics role is a valid default for a
        # live dispatch, but a personal or group zero still forbids it.
        var role_default := business and not worker.work_preferences.has("logistics") and not priorities.has("logistics")
        if workforce.effective_priority(state,worker,WorkforceSystem.PROF_LOGISTICS) <= 0 and not role_default:
            continue
        var wage := r24_service_wage_cents(state,worker,WorkforceSystem.PROF_LOGISTICS,300)
        if wage >= 0 and live_labor_enabled(state,worker):
            wage = 0
        if wage < 0 or int(best["earned"]) <= int((wage+99)/100) or not r24_can_admit(state,wage):
            continue
        var order := start_funded_dispatch(state,worker.id,StringName(best["resource_id"]),int(best["quantity"]),"auto:%d"%state.tick,true)
        if bool(order.get("ok",false)):
            return order
    # No need to assign a dedicated hauler just to clear a small early-game
    # surplus. A real logistics worker is still preferred for all trade,
    # earns work income/XP, and remains mandatory for automated rare goods.
    if business and not common_best.is_empty():
        return sell_to_npc_v1(state,StringName(common_best["resource_id"]),int(common_best["quantity"]),"auto-hall-sale:%d"%state.tick)
    return {"ok":false,"reason":"auto_dispatch_no_funded_worker"}

func start_funded_dispatch(state: SimulationState, worker_id: StringName, resource_id: StringName, quantity: int, request_id: String, auto_dispatch: bool = false) -> Dictionary:
    if not r24_funded_jobs_enabled(state) or request_id.is_empty() or request_id.length() > 100 or market_sell_price(resource_id,state) <= 0:
        return {"ok":false,"reason":"funded_dispatch_not_authorized"}
    var id := R7_DISPATCH_PREFIX+request_id
    var receipt_id := "market:"+id
    var cancelled_id := "cancel:"+id
    for key in [receipt_id,cancelled_id]:
        if state.sect.economy_a_receipts.has(key):
            var prior: Dictionary = state.sect.economy_a_receipts[key]
            if str(prior.get("worker_id","")) != str(worker_id) or str(prior.get("resource_id","")) != str(resource_id) or int(prior.get("quantity",0)) != quantity:
                return {"ok":false,"reason":"dispatch_request_conflict"}
            return {"ok":true,"already_settled":true,"receipt":prior.duplicate(true)}
    if state.sect.economy_a_receipts.has("wage:"+id):
        return {"ok":false,"reason":"dispatch_incomplete_settlement"}
    var hall := _r7_dispatch_hall(state)
    if hall == null or hall.status != BuildingSystem.STATUS_ACTIVE:
        return {"ok":false,"reason":"dispatch_hall_unavailable"}
    var active := r7_active_dispatch(state)
    if not active.is_empty():
        if str(active.get("job_id","")) == id and str(active.get("worker_id","")) == str(worker_id) and str(active.get("resource_id","")) == str(resource_id) and int(active.get("quantity",0)) == quantity:
            return {"ok":true,"already_started":true,"job":active}
        return {"ok":false,"reason":"dispatch_slot_busy"}
    var worker: DiscipleState = state.disciples.get(worker_id)
    # A balanced assigned hauler can leave an unreserved natural training
    # minute for an actual funded dispatch. Explicit/manual orders and
    # cultivation-focus, paid Body slots, active work stay protected.
    var balanced_window := auto_dispatch and worker != null and live_business_enabled(state) and worker.current_action == &"CULTIVATE" and DiscipleTrainingPolicyV2.current_policy(worker) == DiscipleTrainingPolicyV2.POLICY_BALANCED and WorkforceSystem.pve_priority_ready(worker)
    if worker == null or not state.sect.workforce_enabled or worker.region_id != &"sect" or worker.hp <= 0.0 or worker.injury_level != 0 or worker.active_job_id != &"" or not worker.active_pve_encounter_id.is_empty() or not worker.direct_command.is_empty() or not worker.v63_study_job.is_empty() or not worker.work_cycle_state.is_empty() or (not [&"IDLE",&"EVALUATE",&"HOLD"].has(worker.current_action) and not balanced_window):
        return {"ok":false,"reason":"dispatch_worker_unavailable"}
    if OrganizationSystem.new().combat_role_for_disciple(state,worker_id) != OrganizationSystem.ROLE_LOGISTICS or R24EarnedGear.worker_busy(state,worker_id) or PveInjuryTreatmentV1.treatment_in_progress(state,worker) or DiscipleBodyTrainingFacilityV2.has_reserved_slot(state,worker):
        return {"ok":false,"reason":"dispatch_requires_available_logistics_worker"}
    var buildings := BuildingSystem.new()
    if buildings.disciple_has_active_timed_recipe(state,worker_id) or buildings.disciple_has_active_spirit_plot(state,worker_id) or not buildings.active_resource_timer_for_worker(state,worker_id).is_empty():
        return {"ok":false,"reason":"dispatch_worker_reserved"}
    var day := int(state.tick/V2_DAY_TICKS)
    if int((state.tick+R7_DISPATCH_TICKS)/V2_DAY_TICKS) != day:
        return {"ok":false,"reason":"dispatch_market_day_ending"}
    var quote := sell_quote_v1(state,resource_id,quantity)
    if not bool(quote.get("ok",false)):
        return quote
    var wage := r24_service_wage_cents(state,worker,WorkforceSystem.PROF_LOGISTICS,300)
    var labor := labor_snapshot(state,worker,WorkforceSystem.PROF_LOGISTICS,12) if wage >= 0 else {}
    if not labor.is_empty():
        wage = 0
    if wage < 0 or not r24_can_admit(state,wage):
        return {"ok":false,"reason":"dispatch_wage_unfunded"}
    if not WarehouseSystem.new().consume(state,resource_id,quantity):
        return {"ok":false,"reason":"dispatch_stock_unavailable"}
    # Cargo leaves free Warehouse stock exactly once; the Hall job is its
    # sole in-flight owner. Buyer escrow and sale quota are encumbered below.
    var workforce := WorkforceSystem.new()
    var xp := workforce.expected_profession_xp_gain(state,worker,WorkforceSystem.PROF_LOGISTICS,WorkforceSystem.r24_workload_base_xp(12.0))
    var job := {"job_id":id,"worker_id":str(worker_id),"resource_id":str(resource_id),
        "quantity":quantity,"unit_price":int(quote["unit_price"]),"earned":int(quote["earned"]),
        "wage_cents":wage,"profession_xp_gain":xp,"day":day,"started_tick":state.tick,"finish_tick":state.tick+R7_DISPATCH_TICKS,
        "labor_contract":labor,"r24_funded_buyer":bool(quote["r24_funded_buyer"])}
    _r7_write_dispatch(hall,job)
    worker.active_job_id = StringName(id)
    worker.current_action = &"HOLD"
    state.building_event_count += 1
    return {"ok":true,"job":job.duplicate(true)}

func _r7_release_dispatch(state: SimulationState, hall: BuildingState, job: Dictionary) -> void:
    var worker: DiscipleState = state.disciples.get(StringName(job.get("worker_id","")))
    if worker != null and str(worker.active_job_id) == str(job["job_id"]):
        worker.active_job_id = &""
        worker.current_action = &"EVALUATE"
    _r7_write_dispatch(hall,{})
    state.building_event_count += 1

func cancel_funded_dispatch(state: SimulationState, job_id: String) -> Dictionary:
    var hall := _r7_dispatch_hall(state)
    if hall == null or not job_id.begins_with(R7_DISPATCH_PREFIX):
        return {"ok":false,"reason":"dispatch_missing"}
    # A stale in-flight snapshot must never refund already sold cargo.
    if state.sect.economy_a_receipts.has("market:"+job_id):
        return {"ok":false,"reason":"dispatch_already_delivered"}
    if state.sect.economy_a_receipts.has("wage:"+job_id):
        return {"ok":false,"reason":"dispatch_incomplete_settlement"}
    var receipt_id := "cancel:"+job_id
    if state.sect.economy_a_receipts.has(receipt_id):
        return {"ok":true,"already_settled":true,"receipt":state.sect.economy_a_receipts[receipt_id].duplicate(true)}
    var job := r7_active_dispatch(state)
    if job.is_empty() or str(job.get("job_id","")) != job_id:
        return {"ok":false,"reason":"dispatch_missing"}
    if not WarehouseSystem.new().add(state,StringName(job["resource_id"]),int(job["quantity"])):
        return {"ok":false,"reason":"dispatch_return_capacity"}
    var receipt := {"kind":"dispatch_cancelled","worker_id":str(job["worker_id"]),"resource_id":str(job["resource_id"]),
        "quantity":int(job["quantity"]),"tick":state.tick}
    state.sect.economy_a_receipts[receipt_id] = receipt
    state.sect.economy_a_event_count += 1
    _r7_release_dispatch(state,hall,job)
    return {"ok":true,"receipt":receipt.duplicate(true)}

func process_funded_dispatch(state: SimulationState) -> void:
    var hall := _r7_dispatch_hall(state)
    if hall == null:
        return
    var job := r7_active_dispatch(state)
    if job.is_empty():
        return
    var id := str(job["job_id"])
    if state.sect.economy_a_receipts.has("market:"+id) or state.sect.economy_a_receipts.has("cancel:"+id):
        _r7_release_dispatch(state,hall,job)
        return
    # A wage without its terminal delivery is inconsistent, not permission
    # to sell or return the same cargo again. Preserve evidence for recovery.
    if state.sect.economy_a_receipts.has("wage:"+id):
        return
    var worker: DiscipleState = state.disciples.get(StringName(job["worker_id"]))
    var day := int(state.tick/V2_DAY_TICKS)
    if not state.sect.economy_a_enabled or day != int(job["day"]) or worker == null or not r7_dispatch_worker(worker) or str(worker.active_job_id) != id or worker.hp <= 0.0 or worker.injury_level != 0 or worker.region_id != &"sect" or not worker.active_pve_encounter_id.is_empty():
        cancel_funded_dispatch(state,id)
        return
    if state.tick < int(job["finish_tick"]):
        return
    var resource := str(job["resource_id"])
    var quantity := int(job["quantity"])
    var earned := int(job["earned"])
    sync_market_day(state)
    var stock := int(state.sect.economy_a_market_stock.get(resource,0))
    if quantity <= 0 or earned <= 0 or market_sell_price(StringName(resource),state) <= 0 or earned != int(job["unit_price"])*quantity or int(job["unit_price"]) != market_sell_price(StringName(resource),state) or quantity > WarehouseSystem.MAX_SAFE_STACK-stock or state.sect.spirit_stones > V2_MAX_STONES-earned:
        cancel_funded_dispatch(state,id)
        return
    var labor: Dictionary = job.get("labor_contract",{})
    if not bool(labor_delivery_preview(state,worker,id,labor,1,earned).get("ok",false)):
        return
    # Original quota and any frozen legacy buyer escrow remain reserved.
    # Live ordinary loot sales follow the same external buyer quota as ore.
    state.sect.economy_a_market_stock[resource] = stock+quantity
    state.sect.economy_a_market_units_sold += quantity
    state.sect.spirit_stones += earned
    var market_receipt := {"kind":"market","request_id":id,"worker_id":str(worker.id),
        "resource_id":resource,"quantity":quantity,"unit_price":int(job["unit_price"]),"earned":earned,
        "day":day,"tick":state.tick,"r24_funded_buyer":bool(job.get("r24_funded_buyer",R24_SALE_PRICES.has(resource))),"dispatch":true}
    state.sect.economy_a_receipts["market:"+id] = market_receipt
    state.sect.economy_a_event_count += 1
    settle_production_income(state,worker,id,int(job["wage_cents"]),
        {"profession":"logistics","site_id":str(hall.id),"inputs":{resource:quantity},"outputs":{"npc_delivered":quantity},"elapsed_ticks":R7_DISPATCH_TICKS},labor)
    # Pay the hauler's frozen earned labor before distributing sale proceeds
    # so the existing wallet overflow preflight remains valid.
    if not labor.is_empty():
        _split_business_revenue(state,earned,market_receipt)
        state.sect.economy_a_receipts["market:"+id] = market_receipt
    var workforce := WorkforceSystem.new()
    # New contracts freeze the entitlement at admission; preserve the old
    # calculation for already admitted legacy dispatches without this field.
    var xp := float(job["profession_xp_gain"]) if job.has("profession_xp_gain") else workforce.expected_profession_xp_gain(state,worker,WorkforceSystem.PROF_LOGISTICS,WorkforceSystem.r24_workload_base_xp(12.0))
    xp = R24EarnedGear.life_profession_xp(state,worker,"logistics",xp,int(job.get("started_tick",-1)),{},str(hall.id))
    worker.profession_xp["logistics"] = workforce.profession_xp(worker,WorkforceSystem.PROF_LOGISTICS)+xp
    worker.metrics["logistics_completions"] = int(worker.metrics.get("logistics_completions",0))+1
    state.sect.workforce_event_count += 1
    _r7_release_dispatch(state,hall,job)


# D16 regional gathering sites. C06 is a logical destination, not a
# walkable navigation graph; canonical region and reward authority remain A.
const R10_SOURCES := {
    "hunt_r18":{"resource":"bat_hoai_tuy_dich","realm":18,"regrow":24,"seconds":90},
    "hunt_r26":{"resource":"hon_don_tuy_hoa","realm":26,"regrow":36,"seconds":120}
}
const R10_KEY := "r10_regional_expedition"
const R10_PREFIX := "r10-expedition:"
const R10_CAPACITY := 12
const R10_CARGO := 2
const R10_LEG_TICKS := 2

func r10_active_expedition(state: SimulationState) -> Dictionary:
    var hall := _r7_dispatch_hall(state)
    if hall == null:
        return {}
    var raw = hall.production_state.get(R10_KEY,{})
    return raw.duplicate(true) if raw is Dictionary else {}

func r10_owns_worker(state: SimulationState, worker_id: StringName) -> bool:
    var job := r10_active_expedition(state)
    return not job.is_empty() and str(worker_id) in [str(job.get("gather_id","")),str(job.get("haul_id",""))]

func r10_verified_region(state: SimulationState, region: String) -> bool:
    if state == null or not HuntingMapV2.R24_REGIONS.has(region):
        return false
    for id in state.sect.v2_pve_settlement_receipts:
        var receipt: Dictionary = state.sect.v2_pve_settlement_receipts[id]
        if str(receipt.get("region_id","")) == region and str(receipt.get("outcome","")) == "win" and bool(receipt.get("reward_claimed",false)) and bool(state.sect.v2_pve_reward_claims.get(id,false)):
            return true
    return false

func r10_source_snapshot(state: SimulationState, region: String) -> Dictionary:
    var hall := _r7_dispatch_hall(state)
    if hall == null or not R10_SOURCES.has(region):
        return {}
    var spec: Dictionary = R10_SOURCES[region]
    var nodes: Dictionary = hall.production_state.get("r10_source_nodes",{})
    var raw: Dictionary = nodes.get(region,{})
    var last := clampi(int(raw.get("last_tick",state.tick)),0,state.tick)
    var intervals := int((state.tick-last)/int(spec["regrow"]))
    return {"stock":mini(R10_CAPACITY,clampi(int(raw.get("stock",R10_CAPACITY)),0,R10_CAPACITY)+intervals*R10_CARGO),
        "last_tick":last+intervals*int(spec["regrow"])}

func _r10_write(hall: BuildingState, job: Dictionary, region: String = "", node: Dictionary = {}) -> void:
    var data := hall.production_state.duplicate(true)
    if job.is_empty():
        data.erase(R10_KEY)
    else:
        data[R10_KEY] = job.duplicate(true)
    if not region.is_empty():
        var nodes: Dictionary = data.get("r10_source_nodes",{}).duplicate(true)
        nodes[region] = node.duplicate(true)
        data["r10_source_nodes"] = nodes
    hall.production_state = data

func _r10_worker_ready(state: SimulationState, actor: DiscipleState, realm: int) -> bool:
    if actor == null or not DiscipleRealmProgressV2.owns_v2_progression(actor) or not DiscipleRealmProgressV2.valid_profile(actor.v2_realm_progress) or not Eco01OriginVein.new()._worker_ready(state,actor):
        return false
    var progress := DiscipleRealmProgressV2.current(actor)
    return maxi(int(progress["cultivation"]["realm"]),int(progress["body"]["realm"])) >= realm

func start_regional_expedition(state: SimulationState, region: String, gather_id: StringName, haul_id: StringName, request_id: String, downstream_wage_cents: int = 0) -> Dictionary:
    if not r24_funded_jobs_enabled(state) or not R10_SOURCES.has(region) or bool(state.sect.economy_a_policy.get("sx_v55_bulk_production",false)) or request_id.is_empty() or request_id.length() > 80 or gather_id == haul_id:
        return {"ok":false,"reason":"expedition_not_authorized"}
    var id := R10_PREFIX+request_id
    var key := "regional:"+id
    if state.sect.economy_a_receipts.has(key):
        var prior: Dictionary = state.sect.economy_a_receipts[key]
        if str(prior.get("region","")) != region or str(prior.get("gather_id","")) != str(gather_id) or str(prior.get("haul_id","")) != str(haul_id):
            return {"ok":false,"reason":"expedition_request_conflict"}
        return {"ok":true,"already_settled":true,"receipt":prior.duplicate(true)}
    if state.sect.economy_a_receipts.has("wage:"+id+":gather") or state.sect.economy_a_receipts.has("wage:"+id+":haul"):
        return {"ok":false,"reason":"expedition_incomplete_settlement"}
    var hall := _r7_dispatch_hall(state)
    if hall == null or hall.status != BuildingSystem.STATUS_ACTIVE:
        return {"ok":false,"reason":"expedition_hall_unavailable"}
    var active := r10_active_expedition(state)
    if not active.is_empty():
        if str(active["job_id"]) == id and str(active["region"]) == region and str(active["gather_id"]) == str(gather_id) and str(active["haul_id"]) == str(haul_id):
            return {"ok":true,"already_started":true,"job":active}
        return {"ok":false,"reason":"expedition_slot_busy"}
    if not r10_verified_region(state,region):
        return {"ok":false,"reason":"expedition_region_not_verified"}
    var spec: Dictionary = R10_SOURCES[region]
    var gather: DiscipleState = state.disciples.get(gather_id)
    var haul: DiscipleState = state.disciples.get(haul_id)
    if not state.sect.workforce_enabled or not _r10_worker_ready(state,gather,int(spec["realm"])) or not _r10_worker_ready(state,haul,int(spec["realm"])) or OrganizationSystem.new().combat_role_for_disciple(state,haul_id) != OrganizationSystem.ROLE_LOGISTICS:
        return {"ok":false,"reason":"expedition_workers_unavailable"}
    var resource := str(spec["resource"])
    if not ResourceRegistry.new().has(StringName(resource)):
        return {"ok":false,"reason":"expedition_resource_missing"}
    var node := r10_source_snapshot(state,region)
    if int(node.get("stock",0)) < R10_CARGO:
        return {"ok":false,"reason":"expedition_node_depleted"}
    var gather_wage := r24_quote_cents(state,gather,WorkforceSystem.PROF_MINING,resource)
    var haul_wage := r24_service_wage_cents(state,haul,WorkforceSystem.PROF_LOGISTICS,6000)
    var gather_contract := labor_snapshot(state,gather,WorkforceSystem.PROF_MINING,int(spec["seconds"])) if gather_wage >= 0 else {}
    var haul_contract := labor_snapshot(state,haul,WorkforceSystem.PROF_LOGISTICS,2*R10_LEG_TICKS*60) if haul_wage >= 0 else {}
    if not gather_contract.is_empty():
        gather_wage = 0
    if not haul_contract.is_empty():
        haul_wage = 0
    if gather_wage < 0 or haul_wage < 0 or downstream_wage_cents < 0 or r24_available_cash(state) < int((gather_wage+99)/100)+int((haul_wage+99)/100)+int((downstream_wage_cents+99)/100):
        return {"ok":false,"reason":"expedition_wages_unfunded"}
    var workforce := WorkforceSystem.new()
    var level := workforce.profession_level_for_state(state,gather,WorkforceSystem.PROF_MINING)
    var speed := ProfessionModifierSystem.new().total_work_speed_factor(state,gather,level)*R24EarnedGear.paid_profession_factor(state,gather,"mining","profession_work_speed",gather_wage,true)
    var extract_ticks := maxi(1,ceili(float(spec["seconds"])/60.0/maxf(0.25,speed)))
    var job := {"job_id":id,"region":region,"site":"C06","resource":resource,"quantity":R10_CARGO,"cargo":0,
        "gather_id":str(gather_id),"haul_id":str(haul_id),"gather_wage":gather_wage,"haul_wage":haul_wage,"downstream_wage_cents":downstream_wage_cents,
        "gather_labor":gather_contract,"haul_labor":haul_contract,
        "gather_xp":workforce.expected_profession_xp_gain(state,gather,WorkforceSystem.PROF_MINING,WorkforceSystem.r24_workload_base_xp(float(spec["seconds"])))*R24EarnedGear.paid_profession_factor(state,gather,"mining","profession_xp",gather_wage),
        "haul_xp":workforce.expected_profession_xp_gain(state,haul,WorkforceSystem.PROF_LOGISTICS,WorkforceSystem.r24_workload_base_xp(240.0)),
        "phase":"outbound","started_tick":state.tick,"finish_tick":state.tick+R10_LEG_TICKS,"extract_ticks":extract_ticks}
    node["stock"] = int(node["stock"])-R10_CARGO
    _r10_write(hall,job,region,node)
    for worker in [gather,haul]:
        worker.active_job_id = StringName(id)
        worker.current_action = &"HOLD"
    state.building_event_count += 1
    return {"ok":true,"job":job.duplicate(true)}

func recall_regional_expedition(state: SimulationState, job_id: String) -> Dictionary:
    if state == null or not job_id.begins_with(R10_PREFIX):
        return {"ok":false,"reason":"expedition_missing"}
    if state.sect.economy_a_receipts.has("regional:"+job_id):
        return {"ok":true,"already_settled":true,"receipt":state.sect.economy_a_receipts["regional:"+job_id].duplicate(true)}
    if state.sect.economy_a_receipts.has("wage:"+job_id+":gather") or state.sect.economy_a_receipts.has("wage:"+job_id+":haul"):
        return {"ok":false,"reason":"expedition_incomplete_settlement"}
    var hall := _r7_dispatch_hall(state)
    var job := r10_active_expedition(state)
    if hall == null or job.is_empty() or str(job["job_id"]) != job_id:
        return {"ok":false,"reason":"expedition_missing"}
    if str(job["phase"]) in ["return","recall"]:
        return {"ok":true,"already_returning":true}
    job["phase"] = "recall"
    job["finish_tick"] = state.tick+R10_LEG_TICKS
    _r10_write(hall,job)
    state.building_event_count += 1
    return {"ok":true}

func process_regional_expedition(state: SimulationState) -> void:
    var hall := _r7_dispatch_hall(state)
    var job := r10_active_expedition(state)
    if hall == null or job.is_empty() or not state.sect.economy_a_enabled:
        return
    var id := str(job["job_id"])
    var key := "regional:"+id
    var region := str(job["region"])
    var spec: Dictionary = R10_SOURCES.get(region,{})
    if spec.is_empty() or str(job.get("resource","")) != str(spec["resource"]) or int(job.get("quantity",0)) != R10_CARGO:
        return
    var gather: DiscipleState = state.disciples.get(StringName(job["gather_id"]))
    var haul: DiscipleState = state.disciples.get(StringName(job["haul_id"]))
    if state.sect.economy_a_receipts.has(key):
        for worker in [gather,haul]:
            if worker != null and str(worker.active_job_id) == id:
                worker.active_job_id = &""
                worker.current_action = &"EVALUATE"
        _r10_write(hall,{})
        state.building_event_count += 1
        return
    # The existing synchronous settlement writes both wages and the terminal
    # receipt together. A partial historical snapshot cannot establish
    # whether Warehouse delivery already happened; never replay its cargo.
    if state.sect.economy_a_receipts.has("wage:"+id+":gather") or state.sect.economy_a_receipts.has("wage:"+id+":haul"):
        return
    for worker in [gather,haul]:
        if worker == null or str(worker.active_job_id) != id or worker.hp <= 0.0 or worker.injury_level != 0 or worker.region_id != &"sect" or not worker.active_pve_encounter_id.is_empty():
            job["finish_tick"] = int(job["finish_tick"])+1
            _r10_write(hall,job)
            return
    if state.tick < int(job["finish_tick"]):
        return
    match str(job["phase"]):
        "outbound":
            job["phase"] = "extract"
            job["finish_tick"] = state.tick+int(job["extract_ticks"])
        "extract":
            job["cargo"] = R10_CARGO
            job["phase"] = "return"
            job["finish_tick"] = state.tick+R10_LEG_TICKS
        "return","recall":
            var delivered := str(job["phase"]) == "return"
            var resource := StringName(job["resource"])
            var gather_contract: Dictionary = job.get("gather_labor",{})
            var haul_contract: Dictionary = job.get("haul_labor",{})
            if delivered:
                var gather_quote := labor_delivery_preview(state,gather,id+":gather",gather_contract)
                var haul_quote := labor_delivery_preview(state,haul,id+":haul",haul_contract,1,int(gather_quote.get("tax",0)))
                if not bool(gather_quote.get("ok",false)) or not bool(haul_quote.get("ok",false)):
                    return
            if delivered and (int(job.get("cargo",0)) != R10_CARGO or not WarehouseSystem.new().add(state,resource,R10_CARGO)):
                return
            if not delivered:
                var node := r10_source_snapshot(state,region)
                node["stock"] = mini(R10_CAPACITY,int(node["stock"])+R10_CARGO)
                _r10_write(hall,job,region,node)
            var workforce := WorkforceSystem.new()
            if delivered:
                var paid := settle_production_income(state,gather,id+":gather",int(job["gather_wage"]),{"profession":"mining","outputs":{str(resource):R10_CARGO},"elapsed_ticks":int(job["extract_ticks"])},gather_contract)
                if not bool(paid.get("already_settled",false)):
                    var gather_xp := R24EarnedGear.life_profession_xp(state,gather,"mining",float(job["gather_xp"]),int(job.get("started_tick",-1)))
                    gather.profession_xp["mining"] = workforce.profession_xp(gather,WorkforceSystem.PROF_MINING)+gather_xp
            var haul_paid: Dictionary = {}
            if delivered or haul_contract.is_empty():
                haul_paid = settle_production_income(state,haul,id+":haul",int(job["haul_wage"]),{"profession":"logistics","elapsed_ticks":2*R10_LEG_TICKS},haul_contract)
            if delivered and not bool(haul_paid.get("already_settled",false)):
                var haul_xp := R24EarnedGear.life_profession_xp(state,haul,"logistics",float(job["haul_xp"]),int(job.get("started_tick",-1)))
                haul.profession_xp["logistics"] = workforce.profession_xp(haul,WorkforceSystem.PROF_LOGISTICS)+haul_xp
            state.sect.economy_a_receipts[key] = {"kind":"regional_expedition","region":region,"gather_id":str(gather.id),"haul_id":str(haul.id),"resource_id":str(resource),"quantity":R10_CARGO if delivered else 0,"tick":state.tick}
            state.sect.economy_a_event_count += 1
            for worker in [gather,haul]:
                worker.active_job_id = &""
                worker.current_action = &"EVALUATE"
            job = {}
        _:
            return
    _r10_write(hall,job)
    state.building_event_count += 1

# Actual HP restoration service; never alters Injury, EXP, equipment or any
# Sect-owned resource. Personal Stone debit is matched by Sect Stone credit.
func buy_personal_hp_service(state: SimulationState, disciple_id: StringName, request_id: String) -> Dictionary:
    if state == null or not state.sect.economy_a_enabled or not state.disciples.has(disciple_id) or request_id.is_empty():
        return {"ok":false,"reason":"invalid_personal_service"}
    var receipt_id := "service:%s" % request_id
    if state.sect.economy_a_receipts.has(receipt_id):
        var previous = state.sect.economy_a_receipts[receipt_id]
        if not (previous is Dictionary) or str(previous.get("disciple_id","")) != str(disciple_id):
            return {"ok":false,"reason":"conflicting_service_replay"}
        return {"ok":true,"already_settled":true,"receipt":previous.duplicate(true)}
    var actor: DiscipleState = state.disciples[disciple_id]
    # The new pilot has no Stone-for-HP service. Injury is treated at the
    # clinic; normal HP comes from medicines and battle skills.
    # Retain historical HP service for old Saves when the pilot is OFF.
    # All authentic V2 disciples follow medicines/skills for HP and the
    # Injury clinic for wounds, even while PVE reward pilot stays disabled.
    # Existing non-V2 saves keep the legacy HP-service behavior.
    if DiscipleRealmProgressV2.owns_v2_progression(actor):
        return {"ok":false,"reason":"hp_service_replaced_by_injury_care_and_pills"}
    var cost := maxi(int(state.sect.economy_a_policy.get("personal_heal_cost",3)),1)
    # No circular dependency on BuildingSystem: inspect the actual saved
    # worker reservations already owned by each building's production_state.
    var reserved := actor.work_group_id == &"body_training_crew"
    for building_value in state.buildings.values():
        if not (building_value is BuildingState):
            continue
        var stored: Dictionary = (building_value as BuildingState).production_state
        for job_key in ["jobs","economy_a_jobs"]:
            var jobs = stored.get(job_key,[])
            if jobs is Array:
                for saved_job in jobs:
                    if saved_job is Dictionary and str(saved_job.get("worker_id","")) == str(disciple_id):
                        reserved = true
        var plots = stored.get("plots",[])
        if plots is Array:
            for saved_plot in plots:
                if saved_plot is Dictionary and str(saved_plot.get("status","")) == "growing" and str(saved_plot.get("assigned_worker_id","")) == str(disciple_id):
                    reserved = true
    if actor.region_id != &"sect" or not actor.active_pve_encounter_id.is_empty() or not actor.work_cycle_state.is_empty() or reserved:
        return {"ok":false,"reason":"personal_service_worker_busy"}
    if actor.hp >= actor.max_hp or actor.hp <= 0.0 or actor.spirit_stones < cost:
        return {"ok":false,"reason":"personal_service_unavailable"}
    if state.sect.spirit_stones > V2_MAX_STONES-cost:
        return {"ok":false,"reason":"stone_overflow"}
    var restored := minf(10.0,actor.max_hp-actor.hp)
    actor.spirit_stones -= cost
    state.sect.spirit_stones += cost
    actor.hp += restored
    var receipt := {"kind":"personal_hp_service","disciple_id":str(disciple_id),"cost":cost,"hp_restored":restored,"tick":state.tick}
    state.sect.economy_a_receipts[receipt_id] = receipt
    state.sect.economy_a_event_count += 1
    return {"ok":true,"already_settled":false,"receipt":receipt.duplicate(true)}

func auto_personal_service_tick(state: SimulationState, actor: DiscipleState) -> void:
    if not state.sect.economy_a_enabled or not bool(state.sect.economy_a_policy.get("auto_hp_service",false)) or PveR12BalanceV1.active(state):
        return
    if DiscipleRealmProgressV2.owns_v2_progression(actor):
        return
    if actor.hp <= 0.0 or actor.hp >= actor.max_hp*0.5:
        return
    var cost := maxi(int(state.sect.economy_a_policy.get("personal_heal_cost",3)),1)
    if actor.spirit_stones < cost:
        return
    var day := int(state.tick / V2_DAY_TICKS)
    if state.sect.economy_a_auto_spend_day != day:
        state.sect.economy_a_auto_spend_day = day
        state.sect.economy_a_auto_spend_by_disciple.clear()
    var actor_id := str(actor.id)
    var spent := int(state.sect.economy_a_auto_spend_by_disciple.get(actor_id,0))
    var limit := maxi(int(state.sect.economy_a_policy.get("auto_hp_daily_stone_limit",6)),0)
    if cost > limit-spent:
        return
    var result := buy_personal_hp_service(state,actor.id,"auto:%s:%d" % [actor_id,state.tick])
    if bool(result.get("ok",false)) and not bool(result.get("already_settled",false)):
        state.sect.economy_a_auto_spend_by_disciple[actor_id] = spent+cost

func validate_v1(state: SimulationState) -> Array[String]:
    var errors: Array[String] = []
    if not state.sect.economy_a_enabled:
        return errors
    if not state.sect.p3_7_resources_enabled or not state.p3_7_buildings_enabled:
        errors.append("Economy-A must use canonical Warehouse.")
    if state.sect.spirit_stones < 0 or state.sect.spirit_stones > V2_MAX_STONES:
        errors.append("Economy-A Sect Stone balance invalid.")
    var day := int(state.tick/V2_DAY_TICKS)
    if state.sect.economy_a_market_units_sold < 0 or (state.sect.economy_a_market_day == day and state.sect.economy_a_market_units_sold > effective_market_daily_units(state)):
        errors.append("Economy-A market quota invalid.")
    if state.sect.economy_a_market_units_bought < 0 or (state.sect.economy_a_market_stock_day == day and state.sect.economy_a_market_units_bought > effective_market_daily_units(state)):
        errors.append("Economy-A market buy quota invalid.")
    for raw_id in state.sect.economy_a_market_stock.keys():
        var known_product := ResourceRegistry.V3_SPECIAL_HERBS.has(str(raw_id)) or ResourceRegistry.v3_crop_grade(StringName(raw_id)) > 1 or str(raw_id) in ["yeu_dan","ore_r01_c2","ore_r02_c2"] or R24_SOURCE_WAGE_CENTS.has(str(raw_id)) or BuildingSystem.FOREST_MATERIAL_OPTIONS.has(str(raw_id)) or not MedicineCatalogueV2.parse_item(StringName(raw_id)).is_empty()
        if (not V2_MARKET_CATALOG.has(str(raw_id)) and not R24_SALE_PRICES.has(str(raw_id)) and not known_product) or int(state.sect.economy_a_market_stock[raw_id]) < 0 or int(state.sect.economy_a_market_stock[raw_id]) > WarehouseSystem.MAX_SAFE_STACK:
            errors.append("Economy-A merchant stock invalid.")
    for raw_id in state.sect.economy_a_auto_spend_by_disciple.keys():
        if not state.disciples.has(StringName(raw_id)) or int(state.sect.economy_a_auto_spend_by_disciple[raw_id]) < 0:
            errors.append("Economy-A auto spending record invalid.")
    for actor in state.disciples.values():
        if (actor as DiscipleState).spirit_stones < 0 or (actor as DiscipleState).spirit_stones > V2_MAX_STONES:
            errors.append("Economy-A personal Stone balance invalid.")
        for resource_id in (actor as DiscipleState).merchant_goods:
            var amount := int((actor as DiscipleState).merchant_goods[resource_id])
            if amount <= 0 or amount > WarehouseSystem.MAX_SAFE_STACK or not ResourceRegistry.new().has(StringName(resource_id)):
                errors.append("Economy-A personal goods invalid.")
    for key in state.sect.economy_a_receipts.keys():
        var receipt = state.sect.economy_a_receipts[key]
        if not (receipt is Dictionary) or str(key).is_empty():
            errors.append("Economy-A has malformed receipt.")
            continue
        if str(receipt.get("kind","")) == "merchant_buyback" and receipt.has("contribution"):
            var quantity := int(receipt.get("quantity",0))
            var expected := TechniqueSystem.material_contribution(StringName(str(receipt.get("resource_id",""))),quantity)
            if quantity <= 0 or quantity > WarehouseSystem.MAX_SAFE_STACK or expected <= 0 or int(receipt["contribution"]) != expected:
                errors.append("Economy-A material contribution receipt invalid.")
        if str(receipt.get("kind","")) == "r24_hunt_day" and receipt.has("priority_by_hunter"):
            if not receipt["priority_by_hunter"] is Dictionary:
                errors.append("PvE bounty roster malformed.")
                continue
            var paid_total := 0
            for paid in receipt["priority_by_hunter"].values():
                if int(paid) < 0 or int(paid) > PvePerKillRewardV1.PRIORITY_HUNTER_DAY_CAP:
                    errors.append("PvE personal daily bounty exceeds capacity.")
                paid_total += int(paid)
            var gross := int(receipt.get("gross",0))
            var tax := int(receipt.get("tax",0))
            var personal := int(receipt.get("personal",0))
            if paid_total != int(receipt.get("priority_gross",-1)) or gross < paid_total or gross-paid_total > PvePerKillRewardV1.R24_HUNT_DAILY_CAP or tax < 0 or personal < 0 or gross != tax+personal:
                errors.append("PvE daily bounty conservation invalid.")
    return errors
