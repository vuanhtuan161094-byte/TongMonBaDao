class_name B3DemoSetup
extends RefCounted

# Dedicated new-demo bootstrap: real recruitment/learning/crafting APIs and
# actual starting Warehouse debits. Never used to upgrade an existing live save.
static func prepare(runtime: LiveGameRuntimeV2) -> Dictionary:
    var state := runtime.state()
    var disciple: DiscipleState
    var disciple_ids: Array = state.disciples.keys()
    disciple_ids.sort()
    for raw_id in disciple_ids:
        var existing: DiscipleState = state.disciples[raw_id]
        if DiscipleRealmProgressV2.progression_ready(existing):
            disciple = existing
            break
    if disciple == null:
        var workforce := WorkforceSystem.new()
        for id in state.disciples.keys():
            workforce.issue_command(state,StringName(id),WorkforceSystem.COMMAND_HOLD,"",1000000)
        var candidate := DiscipleGeneratorOpenPoints.new().generate_candidate(
            state,DiscipleGeneratorV2.SOURCE_ORDINARY,99441)
        if candidate == null:
            return {"ok":false,"reason":"b3_demo_recruit_unavailable"}
        state.recruitment_candidates[candidate.id] = candidate
        var accepted := RecruitmentSystem.new().accept_candidate(state,candidate.id)
        if not accepted["ok"]:
            return accepted
        disciple = state.disciples[candidate.id]
        disciple.current_action = &"HOLD"
    elif B3MedicalAutoplayV1.busy(state,disciple):
        return {"ok":false,"reason":"b3_demo_disciple_busy","disciple_id":str(disciple.id)}
    else:
        WorkforceSystem.new().issue_command(state,disciple.id,WorkforceSystem.COMMAND_HOLD,"",1000000)
        disciple.current_action = &"HOLD"

    CombatSkillSystem.new().learn_skill(state,disciple,&"thanh_phong_tram")
    var equipment := EquipmentSystem.new()
    var weapon := equipment.equipped_item(state,disciple,EquipmentSystem.SLOT_WEAPON)
    var weapon_id := str(weapon.get("id",""))
    if weapon_id.is_empty():
        var item := equipment.craft(state,&"thanh_thiet_kiem",false)
        if item.is_empty() or not equipment.manual_equip(state,disciple.id,StringName(item["id"])):
            return {"ok":false,"reason":"b3_demo_craft_failed"}
        weapon_id = str(item["id"])
    var saved := runtime.save(state.runtime_last_wall_unix)
    if not saved["ok"]:
        return saved
    return {"ok":true,"disciple_id":disciple.id,"equipped_item_id":weapon_id}
