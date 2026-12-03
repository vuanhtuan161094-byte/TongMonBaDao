class_name DiscipleCombatLoadoutV2
extends RefCounted

# Bridge from ACTUAL owned P2 gear and LEARNED P2 skills to a V2 actor.
# V2 realm/body progress remains explicit input until DV2-03 owns persistence.
# Never transform legacy "combat_power" into V2 ATK.
static func build(
    state: SimulationState, disciple: DiscipleState,
    realm: int, floor_index: int, body_realm: int, body_floor: int,
    role: String, position: Vector2, party_id: String,
    preview_overrides: Dictionary = {}
) -> Dictionary:
    if state == null or disciple == null or party_id.is_empty():
        return {"ok":false,"reason":"missing_state_disciple_or_party"}
    if not ["frontline","ranged","mage","healer"].has(role):
        return {"ok":false,"reason":"invalid_role"}
    var sources: Array = []
    var gear := EquipmentSystem.new()
    var basic_ratio_bonus := 0.0
    var range_bonus := 0.0
    var item_ids: Array = []
    var root_values: Dictionary = {}
    var root_summary: Dictionary = {}
    var root_all_damage_bonus := 0.0
    var root_v2_enabled := V63FeatureGates.is_enabled("spiritual_root_v2", preview_overrides)
    if root_v2_enabled:
        root_summary = V63SpiritualRootEvaluator.current_values_for_disciple(disciple)
        if not bool(root_summary.get("ok", false)):
            return {"ok": false, "reason": "invalid_spiritual_root_profile", "detail": str(root_summary.get("reason", ""))}
        root_values = Dictionary(root_summary.get("root_values", {})).duplicate(true)
        var root_sources := V63SpiritualRootEvaluator.combat_stat_sources(root_values, str(disciple.id))
        if not bool(root_sources.get("ok", false)):
            return {"ok": false, "reason": "invalid_spiritual_root_sources", "detail": str(root_sources.get("reason", ""))}
        for source in root_sources.get("sources", []):
            if not CombatStatsV2.valid_source(source):
                return {"ok": false, "reason": "unregistered_spiritual_root_source", "source": source}
            sources.append(source)
        root_all_damage_bonus = float(root_sources.get("global_all_damage_bonus", 0.0))
    if state.sect.equipment_enabled:
        for slot in EquipmentSystem.VALID_SLOTS:
            var item: Dictionary = gear.equipped_item(state,disciple,slot)
            if item.is_empty():
                continue
            var id := str(item.get("id",disciple.equipped_items.get(str(slot),"")))
            item_ids.append(id)
            var stat: Dictionary = item.get("stats",{})
            var prefix := "equipped/"+id
            if float(stat.get("defense_reduction",0.0)) > 0.0:
                sources.append({"source_id":prefix,"channel":"damage_reduction",
                    "mode":"remaining_reduction",
                    "value":clampf(float(stat["defense_reduction"]),0.0,0.99)})
            if float(stat.get("basic_speed",0.0)) != 0.0:
                sources.append({"source_id":prefix,"channel":"attack_speed",
                    "mode":"percent_add","value":float(stat["basic_speed"])})
            if float(stat.get("move_speed",0.0)) != 0.0:
                sources.append({"source_id":prefix,"channel":"move_speed",
                    "mode":"percent_add","value":float(stat["move_speed"])})
            range_bonus += float(stat.get("basic_range",0.0))
            basic_ratio_bonus += float(stat.get("basic_ratio",0.0))
            # "combat_power" and skill_effect are NOT global ATK channels.
        # Only delivered and actually assigned R24 instances contribute flat core stats.
        for slot in EquipmentSystem.R24_SLOTS:
            var item := gear.equipped_item(state,disciple,slot)
            if not bool(item.get("r24_earned",false)) or not R24EarnedGear.can_equip(disciple,item):
                continue
            var item_id := str(item["id"])
            if not item_ids.has(item_id):
                item_ids.append(item_id)
            for channel in CombatStatsV2.CORE_CHANNELS:
                var amount := float(item.get("stats",{}).get(channel,0.0))
                if amount != 0.0:
                    sources.append({"source_id":"r24/equipped/"+item_id,"channel":channel,"mode":"flat","value":amount})
            sources.append_array(R24EarnedGear.item_affix_sources(item))
        sources.append_array(R24EarnedGear.set_combat_sources(state,disciple))
    var r24_context: Array = R24EarnedGear.equipped_context_effects(state,disciple) if state.sect.equipment_enabled else []
    var calculated := CombatStatsV2.derive(
        realm,floor_index,body_realm,body_floor,disciple.potential,sources,
        disciple.foundation_model_version >= FoundationSystem.MODEL_D7
    )
    if not bool(calculated.get("ok",false)):
        return calculated
    var stats: Dictionary = calculated["stats"]
    var style := CombatSkillSystem.new().style_profile(state,disciple)
    var basic_range := maxf(0.5,float(style.get("basic_range",1.5))+range_bonus)
    var basic_ratio := maxf(0.1,float(style.get("basic_ratio",1.0))*(1.0+basic_ratio_bonus))
    var move_speed := maxf(0.1,float(style.get("move_speed",2.5))*float(stats["move_speed"]))
    var base_interval := maxf(0.25,float(style.get("basic_interval",1.6)))
    var learned_damage_skills: Array = []
    var skill_factors: Dictionary = {}
    var deferred_skills: Array = []
    if state.sect.combat_skills_enabled:
        var skill_system := CombatSkillSystem.new()
        for skill_id in skill_system.usable_skills(state,disciple):
            var definition := skill_system.definition(skill_id)
            if not CombatSkillSystem.is_pve_effect_supported(str(definition.get("effect",""))):
                deferred_skills.append(str(skill_id))
                continue
            var factor := skill_system.effect_multiplier(state,disciple,skill_id)
            if state.sect.equipment_enabled:
                factor *= gear.skill_effect_multiplier(
                    state,disciple,StringName(definition["path"]),StringName(definition["element"])
                )
            if root_v2_enabled:
                var root_factor := V63SpiritualRootEvaluator.skill_effect_factor(root_values, definition)
                if not bool(root_factor.get("ok", false)):
                    return {"ok": false, "reason": "invalid_spiritual_root_skill_factor", "skill_id": str(skill_id)}
                factor *= float(root_factor.get("factor", 1.0))
            learned_damage_skills.append(str(skill_id))
            skill_factors[str(skill_id)] = factor
    learned_damage_skills.sort()
    # Source attribution retained for player breakdown; no hidden gear buff.
    # Legacy and V2 HP scales differ. Do not mutate persistent DiscipleState.hp
    # until the V2 max-HP migration commits its own correct ratio authority.
    var safe_live_link = disciple if is_equal_approx(disciple.max_hp,float(stats["max_hp"])) else null
    return {
        "ok":true,"id":str(disciple.id),"party_id":party_id,
        "role":role,"position":position,"disciple":safe_live_link,
        "origin_disciple_id":str(disciple.id),
        "hp":CombatStatsV2.rescale_current_hp(
            disciple.hp,maxf(0.0001,disciple.max_hp),float(stats["max_hp"])
        ),
        "stats":stats,"resistances":calculated["resistances"],
        "stat_breakdown":calculated["core_breakdown"],
        "applied_sources":calculated["applied_sources"],
        "v63_spiritual_root_enabled":root_v2_enabled,
        "v63_root_values":root_values,
        "v63_root_global_all_damage_bonus":root_all_damage_bonus,
        "v63_root_summary":root_summary,
        "equipped_item_ids":item_ids,"r24_context_effects":r24_context,
        "basic_range":basic_range,"basic_ratio":basic_ratio,
        "move_speed":move_speed,"basic_interval":base_interval,
        "skill_loadout":learned_damage_skills,
        "skill_factors":skill_factors,
        "deferred_skill_ids":deferred_skills
    }
