extends RefCounted

# Physical costs are existing earned crafting materials, not free item grants.
const MULTIPLIERS := [1.0,1.04,1.08,1.12,1.16,1.25,1.30,1.35,1.40,1.45,1.60,1.66,1.72,1.78,1.84,2.05,2.12,2.19,2.26,2.33,2.65,2.75,2.85,2.95,3.05,3.50]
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

static func quote(row: Dictionary, legacy: Dictionary, grade: int, current: int, packs: int = 1, protected: bool = false) -> Dictionary:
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
    var unit_fee := maxi(1,ceili(float(row["value"])*(0.012+0.0018*target+0.00028*target*target)*grade_factor))
    var protection_fee := maxi(1,ceili(unit_fee*0.25)) if protected else 0
    var seconds_factor := 0.04+0.012*target
    var seconds := maxi(1,ceili(float(row["seconds"])*seconds_factor))
    var wage_cents: Array = []
    for craft_wage in craft_wages:
        wage_cents.append(maxi(1,ceili(float(craft_wage)*seconds_factor)))
    return {"ok":true,"version":2,"target":target,"packs":packs,"protected":protected,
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
