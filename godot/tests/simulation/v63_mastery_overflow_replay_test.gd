extends SceneTree

const SKILL := "tmb.skill.bow.liep_anh.active_01.human"
const ENCOUNTER := "overflow-live"
const DISCIPLE := "overflow-owner"

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    var state := SimulationState.new()
    var disciple := DiscipleState.new({"id":DISCIPLE,"name":"Overflow owner"})
    state.disciples[disciple.id] = disciple
    disciple.active_pve_encounter_id = ENCOUNTER
    var legacy: Dictionary = {}
    for index in range(1,4097):
        legacy["legacy/"+DISCIPLE+"/"+str(index)] = true
    disciple.v63_learned_skill_nodes[SKILL] = {"mastery_xp":4096.0,"level":12,"mastery_cast_receipts":legacy}
    var actor := {"id":DISCIPLE,"side":"disciple","v63_combat_enabled":true,"v63_skill_loadout":[SKILL],"skill_factors":{}}
    var battle := MapBattleV2.new(123)
    battle.encounter_id = ENCOUNTER
    battle.actors[DISCIPLE] = actor
    var prefix := ENCOUNTER+"/"+DISCIPLE+"/"
    for sequence in [3,1,2,2,5]:
        if not V63PveMasteryReceipts.queue_cast(actor,SKILL,prefix+str(sequence)):
            push_error("overflow queue failed")
            quit(1)
            return
        var settled := V63PveMasteryReceipts.settle(state,battle)
        if not bool(settled.get("ok",false)):
            push_error("overflow settlement failed: "+str(settled))
            quit(1)
            return
    var record: Dictionary = disciple.v63_learned_skill_nodes[SKILL]
    if float(record["mastery_xp"]) != 4100.0 or record["mastery_cast_receipts"].size() != 4096 or record["mastery_cast_receipts_ranges"].get(ENCOUNTER) != ["1:3","5:5"] or V63LearningSystem.distinct_practice_count(record,DISCIPLE) != 2:
        push_error("overflow exact range, gap or practice count mismatch")
        quit(1)
        return
    var cold := DiscipleState.from_dict(disciple.to_dict())
    var cold_record: Dictionary = cold.v63_learned_skill_nodes[SKILL]
    if V63LearningSystem.record_cast_receipt(cold_record,"mastery_cast_receipts",DISCIPLE,prefix+"3") != 0 or V63LearningSystem.record_cast_receipt(cold_record,"mastery_cast_receipts",DISCIPLE,prefix+"4") != 1 or cold_record["mastery_cast_receipts_ranges"][ENCOUNTER] != ["1:5"]:
        push_error("overflow replay or gap after reconstruction")
        quit(1)
        return
    var technique := {"r24_practice_receipts":legacy.duplicate(true)}
    if V63LearningSystem.record_cast_receipt(technique,"r24_practice_receipts",DISCIPLE,prefix+"1") != 1 or V63LearningSystem.record_cast_receipt(technique,"r24_practice_receipts",DISCIPLE,prefix+"1") != 0 or V63LearningSystem.record_cast_receipt(technique,"r24_practice_receipts",DISCIPLE,"invalid") != -1:
        push_error("technique receipt overflow or invalid identity")
        quit(1)
        return
    print("V63 MASTERY OVERFLOW EXACT REPLAY PASS")
    quit(0)
