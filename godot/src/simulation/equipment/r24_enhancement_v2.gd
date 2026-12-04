extends RefCounted

# Single source for the existing six-grade enhancement XP anchor. Keep the
# arithmetic module independent of the earned gear runtime that preloads it.
const QUALITY_SCHEMA := 2
const SIX_XP_ANCHOR := [1,3,5,7,9,12]

static func xp_grade(item: Dictionary) -> int:
    var grade := int(item.get("r24_grade",0))
    return int(SIX_XP_ANCHOR[grade-1]) if int(item.get("r24_quality_schema",0)) == QUALITY_SCHEMA and grade >= 1 and grade <= 6 else grade

# Physical costs are existing earned crafting materials, not free item grants.
const LEGACY_V2_MULTIPLIERS := [1.0,1.04,1.08,1.12,1.16,1.25,1.30,1.35,1.40,1.45,1.60,1.66,1.72,1.78,1.84,2.05,2.12,2.19,2.26,2.33,2.65,2.75,2.85,2.95,3.05,3.50]
const MULTIPLIERS := [1.0,1.04,1.08,1.12,1.16,1.25,1.30,1.35,1.40,1.45,1.55,1.60,1.65,1.70,1.75,1.90,1.95,2.00,2.05,2.10,2.25,2.32,2.39,2.46,2.53,2.75]
const PROBABILITIES := [0.0,1.0,1.0,1.0,0.95,0.90,0.85,0.80,0.75,0.70,0.65,0.60,0.55,0.50,0.45,0.40,0.37,0.34,0.31,0.28,0.25,0.23,0.21,0.19,0.17,0.15]
const MILESTONES := [5,10,15,20,25]
const SLOTS := ["weapon","head","armor","cloak","bracers","gloves","belt","boots","pendant","ring"]
const SLOT_LINES := {
    "weapon":[["crit_chance",0.02],["crit_damage",0.08],["defense_penetration",0.03],["attack_speed",0.04],["crit_damage",0.12]],
    "head":[["effect_resistance",0.015],["crit_resistance",0.02],["max_hp",0.025],["effect_resistance",0.025],["cooldown_recovery",0.04]],
    "armor":[["defense",0.025],["damage_reduction",0.015],["max_hp",0.04],["damage_reduction",0.025],["defense",0.06]],
    "cloak":[["move_speed",0.02],["effect_resistance",0.015],["damage_reduction",0.015],["move_speed",0.035],["effect_resistance",0.03]],
    "bracers":[["defense",0.02],["crit_resistance",0.02],["damage_reduction",0.015],["effect_resistance",0.02],["defense",0.05]],
    "gloves":[["attack_speed",0.02],["effect_hit",0.02],["attack",0.03],["attack_speed",0.035],["effect_hit",0.035]],
    "belt":[["max_hp",0.02],["crit_resistance",0.015],["max_hp",0.035],["lifesteal_reduction",0.025],["damage_reduction",0.025]],
    "boots":[["move_speed",0.02],["defense",0.02],["move_speed",0.03],["effect_resistance",0.025],["damage_reduction",0.02]],
    "pendant":[["effect_hit",0.015],["cooldown_recovery",0.02],["effect_resistance",0.025],["cast_speed",0.035],["cooldown_recovery",0.04]],
    "ring":[["crit_chance",0.015],["crit_damage",0.05],["lifesteal",0.015],["defense_penetration",0.025],["crit_damage",0.10]]
}
const SET_LINES := [["max_hp",0.03],["defense",0.04],["attack",0.05],["damage_reduction",0.05],["cooldown_recovery",0.06]]

static func multiplier(level: int) -> float:
    return float(MULTIPLIERS[level]) if level >= 0 and level < MULTIPLIERS.size() else 0.0

static func material_tier(realm: int) -> int:
    return clampi(ceili(float(realm)/6.0),1,5)

# Keep existing five resource IDs and six-realm bands (save-compatible).
const CRYSTAL_BATCH := [4,5,6,7,8]
const FEE_SCALE := [1.0,0.85,0.75,0.70,0.65]
const BOSS_CRYSTALS := [2,3,4,6,8]
const BOSS_WARDS := [0,0,1,1,2]

static func tier_start(realm: int) -> int:
    return 1+6*(material_tier(realm)-1)

static func boss_supply(realm: int, difficulty: int) -> Dictionary:
    if realm < 1 or realm > 30 or difficulty < 1 or difficulty > 5:
        return {}
    var tier := material_tier(realm)
    var crystals := int(BOSS_CRYSTALS[difficulty-1])+tier-1+int((realm-tier_start(realm))/3)
    var result := {crystal_id(tier):crystals}
    var wards := int(BOSS_WARDS[difficulty-1])
    if wards > 0:
        result[ward_id(tier)] = wards
    return result

# Fixed units of portable, crystallized enhancement investment. The ratios
# are based on the canonical tier production cash costs, not on combat EXP.
const CRYSTAL_XP := [100,200,600,2100,9500]

static func crystal_xp(tier: int) -> int:
    return int(CRYSTAL_XP[tier-1]) if tier >= 1 and tier <= 5 else 0

static func xp_threshold(realm: int, grade: int, level: int) -> int:
    if realm < 1 or realm > 30 or grade < 1 or grade > 12 or level < 0 or level > 25:
        return -1
    var weight := crystal_xp(material_tier(realm))
    var factor := 100+10*(realm-tier_start(realm))+5*(grade-1)
    var groups := floori(float(level)/5.0)
    var units := int(5*groups*(groups+1)/2.0)+(level%5)*(groups+1)
    return int(units*weight*factor/100.0)

static func level_for_xp(realm: int, grade: int, xp: int) -> int:
    if xp < 0 or xp_threshold(realm,grade,0) < 0:
        return -1
    for level in range(25,0,-1):
        if xp >= xp_threshold(realm,grade,level):
            return level
    return 0

static func transfer_terms(a_realm: int, b_realm: int, a_grade: int, b_grade: int, level: int, value: int, portable_xp: int = -1, a_quality: int = -1, b_quality: int = -1) -> Dictionary:
    if a_realm < 1 or b_realm > 30 or b_realm < a_realm or b_realm > a_realm+1 or a_grade < 1 or b_grade < a_grade or b_grade > 12 or level < 0 or level > 25 or value <= 0:
        return {"ok":false,"reason":"invalid_transfer_progression"}
    var xp := portable_xp if portable_xp >= 0 else xp_threshold(a_realm,a_grade,level)
    if xp <= 0 or xp > xp_threshold(a_realm,a_grade,25)+crystal_xp(material_tier(a_realm))-1 or level_for_xp(a_realm,a_grade,xp) > level:
        return {"ok":false,"reason":"no_transferable_enhancement_xp"}
    var target := level_for_xp(b_realm,b_grade,xp)
    var grade_delta := b_grade-a_grade
    if a_quality >= 1 and b_quality >= a_quality and b_quality <= 6:
        grade_delta = b_quality-a_quality
    var rate := 0.004+0.002*(b_realm-a_realm)+0.001*grade_delta
    var fee := maxi(1,ceili(float(value)*rate*maxi(1,level)*(1.0+0.05*(b_grade-1))))
    return {"ok":true,"target":target,"fee_lt":fee,"before":level,"bom":{},
        "xp":xp,"next_threshold":xp_threshold(b_realm,b_grade,mini(25,target+1)),
        "tier_crossing":material_tier(a_realm) != material_tier(b_realm)}

# Legacy equipped items retain their achieved combat level, but only actual
# recorded successful crystals can become portable XP. Pre-V3 levels with
# no material receipt cannot generate a new refund or portable investment.
static func progress(item: Dictionary, row: Dictionary) -> Dictionary:
    var realm := int(row.get("realm",0))
    var grade := xp_grade(item)
    var level := int(item.get("r24_enhancement",0))
    if item.has("r24_enhancement_xp"):
        return {"xp":int(item["r24_enhancement_xp"]),"portable":int(item.get("r24_enhancement_portable_xp",0)),
            "stock":Dictionary(item.get("r24_enhancement_refund_stock",{})).duplicate(true)}
    var xp := maxi(0,xp_threshold(realm,grade,level))
    var portable := 0
    var stock: Dictionary = {}
    var ledger := retained_investment(item,level)
    for key in ledger:
        var entry: Dictionary = ledger[key]
        var id := str(entry["id"])
        var count := int(entry["count"])
        stock[id] = int(stock.get(id,0))+count
        for tier in range(1,6):
            if id == crystal_id(tier):
                portable += mini(count,ceili(float(int(str(key)))/5.0))*crystal_xp(tier)
                break
    return {"xp":xp,"portable":mini(xp,portable),"stock":stock}

static func valid_progress(item: Dictionary, row: Dictionary) -> bool:
    if not item.has("r24_enhancement_xp"):
        return not item.has("r24_enhancement_portable_xp") and not item.has("r24_enhancement_refund_stock")
    var xp = item.get("r24_enhancement_xp")
    var portable = item.get("r24_enhancement_portable_xp",-1)
    var stock = item.get("r24_enhancement_refund_stock")
    if not (xp is int or xp is float) or not (portable is int or portable is float) or not stock is Dictionary:
        return false
    if not is_finite(float(xp)) or not is_finite(float(portable)) or int(xp) != xp or int(portable) != portable or xp < 0 or portable < 0 or portable > xp:
        return false
    var realm := int(row.get("realm",0))
    var grade := xp_grade(item)
    if int(xp) > xp_threshold(realm,grade,25)+crystal_xp(material_tier(realm))-1 or level_for_xp(realm,grade,int(xp)) != int(item.get("r24_enhancement",0)):
        return false
    var stock_value := 0
    for id in stock:
        var amount = stock[id]
        if not (amount is int or amount is float) or not is_finite(float(amount)) or int(amount) != amount or amount <= 0 or amount > 100000:
            return false
        var weight := 0
        for tier in range(1,6):
            if str(id) == crystal_id(tier):
                weight = crystal_xp(tier)
        if weight <= 0:
            return false
        stock_value += int(amount)*weight
    # Legacy successful boosted attempts can retain their existing refund
    # entitlement; current attempts credit only the base crystal investment.
    return stock_value <= 4*int(xp)

static func write_progress(item: Dictionary, xp: int, portable: int, stock: Dictionary) -> void:
    item["r24_enhancement_xp"] = xp
    item["r24_enhancement_portable_xp"] = portable
    item["r24_enhancement_refund_stock"] = stock.duplicate(true)
    item.erase("r24_enhancement_investment")

static func settle_progress(item: Dictionary, row: Dictionary, admitted: Dictionary, outcome: Dictionary) -> Dictionary:
    var old := progress(item,row)
    var xp := int(old["xp"])
    var portable := int(old["portable"])
    var stock: Dictionary = old["stock"]
    var realm := int(row["realm"])
    var grade := xp_grade(item)
    var current := int(item["r24_enhancement"])
    var next := int(outcome["level"])
    if int(admitted.get("version",0)) == 4 and int(admitted.get("xp_before",-1)) != xp:
        return {}
    if next > current:
        if int(admitted.get("version",0)) == 4:
            var count := int(admitted.get("base_crystal_count",0))
            var weight := crystal_xp(material_tier(realm))
            var id := crystal_id(material_tier(realm))
            var need := xp_threshold(realm,grade,next)-xp
            if count <= 0 or count != ceili(float(need)/weight) or str(admitted.get("crystal_id","")) != id:
                return {}
            var gain := count*weight
            xp += gain
            portable += gain
            stock[id] = int(stock.get(id,0))+count
        else:
            # Already prepaid V3/V2 work is settled under its original terms.
            var old_xp := xp
            xp = xp_threshold(realm,grade,next)
            if int(admitted.get("version",0)) == 3:
                var id := str(admitted.get("crystal_id",""))
                var count := int(admitted.get("crystal_count",0))
                if id == crystal_id(material_tier(realm)) and count > 0:
                    portable += mini(xp-old_xp,mini(count,ceili(float(next)/5.0))*crystal_xp(material_tier(realm)))
                    stock[id] = int(stock.get(id,0))+count
    elif next < current:
        var remaining := xp_threshold(realm,grade,next)
        var ratio := float(remaining)/float(maxi(1,xp))
        portable = floori(float(portable)*ratio)
        for id in stock.keys():
            var retained := floori(float(stock[id])*ratio)
            if retained <= 0:
                stock.erase(id)
            else:
                stock[id] = retained
        xp = remaining
    if level_for_xp(realm,grade,xp) != next:
        return {}
    return {"xp":xp,"portable":mini(xp,portable),"stock":stock}

static func crystal_id(tier: int) -> String:
    return "r24.enhance.crystal.%d"%tier

static func ward_id(tier: int) -> String:
    return "r24.enhance.ward.%d"%tier

static func material_order(row: Dictionary, kind: String) -> Dictionary:
    if row.is_empty() or kind not in ["enhance_crystal","enhance_ward"]:
        return {"ok":false,"reason":"invalid_enhancement_material_order"}
    var realm := int(row.get("realm",0))
    if realm < 1 or realm > 30:
        return {"ok":false,"reason":"invalid_enhancement_material_realm"}
    var tier := material_tier(realm)
    var inputs: Dictionary = {}
    for id in row.get("bom",{}):
        inputs[str(id)] = maxi(1,ceili(float(row["bom"][id])*(0.25 if kind == "enhance_crystal" else 0.15)))
    if inputs.is_empty():
        return {"ok":false,"reason":"missing_enhancement_material_basis"}
    if kind == "enhance_ward":
        inputs[crystal_id(tier)] = 3
    var wages: Array = []
    for wage in row["wage_cents"]:
        wages.append(maxi(1,ceili(float(wage)*0.12)))
    return {"ok":true,"bom":inputs,"fee_lt":maxi(1,ceili(float(row["value"])*(0.018 if kind == "enhance_crystal" else 0.025))),
        "seconds":maxi(60,ceili(float(row["seconds"])*0.12)),"wage_cents":wages,
        "output_id":crystal_id(tier) if kind == "enhance_crystal" else ward_id(tier),
        "output_count":int(CRYSTAL_BATCH[tier-1]) if kind == "enhance_crystal" else 1}

static func quote(row: Dictionary, legacy: Dictionary, grade: int, current: int, packs: int = 1, protected: bool = false, item_xp: int = -1) -> Dictionary:
    if row.is_empty() or legacy.is_empty() or grade < 1 or grade > 12 or current < 0 or current >= 25 or packs < 1 or packs > 4:
        return {"ok":false,"reason":"invalid_enhancement_quote"}
    var target := current+1
    var probability := minf(1.0,float(PROBABILITIES[target])*packs)
    var drop_chance := 0.0 if target < 15 else (0.25 if target < 20 else (0.40 if target < 25 else 0.50))
    var drop_levels := 0 if target < 15 else (2 if target == 25 else 1)
    if protected and (drop_levels == 0 or probability >= 1.0):
        return {"ok":false,"reason":"protection_not_needed"}
    var material_bom: Dictionary = row.get("bom",{})
    var craft_wages: Array = row.get("wage_cents",[])
    if material_bom.is_empty() or craft_wages.size() != 5 or int(row.get("value",0)) <= 0 or int(row.get("seconds",0)) <= 0:
        return {"ok":false,"reason":"missing_earned_cost_basis"}
    var grade_factor := 1.0+0.05*(grade-1)
    var material_factor := (0.12+0.025*target+0.001*target*target)*grade_factor
    var bom: Dictionary = {}
    var protection_bom: Dictionary = {}
    for resource in material_bom:
        var base := int(material_bom[resource])
        if base <= 0:
            return {"ok":false,"reason":"invalid_earned_cost_basis"}
        bom[str(resource)] = maxi(1,ceili(base*material_factor))*packs
        if protected:
            var extra := maxi(1,ceili(base*(0.30+0.025*(target-15))*grade_factor))
            protection_bom[str(resource)] = extra
            bom[str(resource)] += extra
    var tier := material_tier(int(row["realm"]))
    var crystal := crystal_id(tier)
    var realm := int(row["realm"])
    var xp_before := item_xp if item_xp >= 0 else xp_threshold(realm,grade,current)
    if level_for_xp(realm,grade,xp_before) != current:
        return {"ok":false,"reason":"invalid_enhancement_xp"}
    var next_threshold := xp_threshold(realm,grade,target)
    var weight := crystal_xp(tier)
    var base_crystal_count := ceili(float(next_threshold-xp_before)/weight)
    # Extra packs buy probability, never extra transferable XP. Fractional
    # remainder from the base pack stays on this item after success.
    var crystal_count := base_crystal_count*packs
    bom[crystal] = crystal_count
    if protected:
        var ward := ward_id(tier)
        var ward_count := 2 if target >= 25 else 1
        bom[ward] = ward_count
        protection_bom[ward] = ward_count
    var unit_fee := maxi(1,ceili(float(row["value"])*(0.012+0.0018*target+0.00018*target*target)*grade_factor*float(FEE_SCALE[tier-1])))
    var protection_fee := maxi(1,ceili(unit_fee*0.25)) if protected else 0
    var seconds_factor := 0.04+0.012*target
    var seconds := maxi(1,ceili(float(row["seconds"])*seconds_factor))
    var wage_cents: Array = []
    for craft_wage in craft_wages:
        wage_cents.append(maxi(1,ceili(float(craft_wage)*seconds_factor)))
    return {"ok":true,"version":4,"target":target,"packs":packs,"protected":protected,"crystal_id":crystal,"crystal_count":crystal_count,"base_crystal_count":base_crystal_count,"xp_before":xp_before,"xp_after":xp_before+base_crystal_count*weight,"xp_threshold":next_threshold,
        "probability":probability,"drop_chance":drop_chance,"drop_levels":drop_levels,
        "actual_drop_probability":0.0 if protected else (1.0-probability)*drop_chance,
        "bom":bom,"protection_bom":protection_bom,"fee_lt":unit_fee*packs+protection_fee,
        "protection_fee_lt":protection_fee,"seconds":seconds,"passive_seconds":maxi(0,(target-10)*5),
        "wage_cents":wage_cents}

static func settle_level(current: int, plan: Dictionary, roll: float) -> Dictionary:
    var target := int(plan.get("target",0))
    var probability := float(plan.get("probability",-1.0))
    var drop_chance := float(plan.get("drop_chance",0.0))
    var drop_levels := int(plan.get("drop_levels",0))
    if current < 0 or current >= 25 or target != current+1 or not is_finite(roll) or roll < 0.0 or roll >= 1.0 or not is_finite(probability) or probability < 0.0 or probability > 1.0 or not is_finite(drop_chance) or drop_chance < 0.0 or drop_chance > 1.0 or drop_levels < 0 or drop_levels > 2:
        return {"ok":false,"reason":"invalid_enhancement_attempt"}
    if roll < probability:
        return {"ok":true,"level":target,"outcome":"success"}
    if not bool(plan.get("protected",false)) and drop_levels > 0 and roll < probability+(1.0-probability)*drop_chance:
        return {"ok":true,"level":maxi(0,current-drop_levels),"outcome":"downgrade"}
    return {"ok":true,"level":current,"outcome":"protected_failure" if bool(plan.get("protected",false)) else "failure"}

static func _source(id: String, line: Array) -> Dictionary:
    var channel := str(line[0])
    var mode := "percentage_points"
    if channel in ["attack","defense","max_hp","move_speed","attack_speed","cast_speed","cooldown_recovery"]:
        mode = "percent_add"
    elif channel == "crit_damage":
        mode = "multiplier_add"
    elif channel == "damage_reduction":
        mode = "remaining_reduction"
    return {"source_id":id,"channel":channel,"mode":mode,"value":float(line[1])}

static func item_sources(id: String, slot: String, level: int) -> Array:
    var result: Array = []
    if id.is_empty() or not SLOT_LINES.has(slot) or level < 0 or level > 25:
        return result
    var lines: Array = SLOT_LINES[slot]
    for i in range(MILESTONES.size()):
        if level >= int(MILESTONES[i]):
            result.append(_source("r24/enhancement/item/%s/%d"%[id,MILESTONES[i]],lines[i]))
    return result

static func whole_set_sources(levels: Dictionary) -> Array:
    var weakest := 25
    for slot in SLOTS:
        var level := int(levels.get(slot,-1))
        if level < 0 or level > 25:
            return []
        weakest = mini(weakest,level)
    var result: Array = []
    for i in range(MILESTONES.size()):
        if weakest >= int(MILESTONES[i]):
            result.append(_source("r24/enhancement/full/%d"%MILESTONES[i],SET_LINES[i]))
    return result

# A recorded success can be recovered only once and only while its level
# survives. Legacy levels never mint unrecorded resources.
static func retained_investment(item: Dictionary, level: int) -> Dictionary:
    var result: Dictionary = {}
    var ledger = item.get("r24_enhancement_investment",{})
    if not ledger is Dictionary:
        return result
    for key in ledger:
        var step := int(str(key))
        var entry = ledger[key]
        if step < 1 or step > level or str(step) != str(key) or not entry is Dictionary:
            continue
        var id := str(entry.get("id",""))
        var count := int(entry.get("count",0))
        var permitted := false
        for tier in range(1,6):
            if id == crystal_id(tier):
                permitted = true
        if permitted and count > 0 and count <= ceili(float(step)/5.0)*4:
            result[str(step)] = {"id":id,"count":count}
    return result

static func recovered_materials(item: Dictionary) -> Dictionary:
    var totals: Dictionary = {}
    if item.has("r24_enhancement_xp"):
        totals = Dictionary(item.get("r24_enhancement_refund_stock",{})).duplicate(true)
    else:
        for entry in retained_investment(item,int(item.get("r24_enhancement",0))).values():
            var id := str(entry["id"])
            totals[id] = int(totals.get(id,0))+int(entry["count"])
    var result: Dictionary = {}
    for id in totals:
        var recovered := int(floor(float(totals[id])*0.30))
        if recovered > 0:
            result[id] = recovered
    return result

# High-level effects use actual direct-hit settlement, not additional damage
# packets, summons or independent RNG. Shared actor timers stop multi-hit abuse.
const PROC_RULES := {
    "weapon":{"threshold":20,"group":"keen","bonus":0.08,"icd":12.0},
    "armor":{"threshold":20,"group":"guard","bonus":0.12,"icd":18.0},
    "ring":{"threshold":25,"group":"finish","bonus":0.10,"icd":15.0},
    "pendant":{"threshold":25,"group":"ward","bonus":0.10,"icd":20.0}
}

static func proc_source(id: String, slot: String, level: int) -> Dictionary:
    var rule: Dictionary = PROC_RULES.get(slot,{})
    if rule.is_empty() or level < int(rule["threshold"]) or id.is_empty():
        return {}
    var result := rule.duplicate(true)
    result["source_id"] = "r24/enhancement/proc/"+id
    result["channel"] = "enhancement_proc"
    return result

static func ready_proc(actor: Dictionary, group: String, now: float) -> Dictionary:
    if str(actor.get("side","")) != "disciple" or bool(actor.get("is_v63_summon",false)) or now < float(actor.get("r24_enhancement_ready",{}).get(group,-1.0)):
        return {}
    for entry in actor.get("r24_context_effects",[]):
        if entry is Dictionary and str(entry.get("channel","")) == "enhancement_proc" and str(entry.get("group","")) == group:
            return entry
    return {}

static func commit_proc(actor: Dictionary, proc: Dictionary, now: float) -> void:
    if proc.is_empty():
        return
    var ready: Dictionary = actor.get("r24_enhancement_ready",{})
    ready[str(proc["group"])] = now+float(proc["icd"])
    actor["r24_enhancement_ready"] = ready
