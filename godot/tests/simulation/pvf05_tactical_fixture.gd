extends RefCounted
const RANKED = preload("res://src/simulation/combat/pve_ranked_actions_v1.gd")
const TACTIC = preload("res://src/simulation/combat/pve_tactical_v1.gd")
const HSC = preload("res://src/simulation/combat/v63_human_skill_combat_system.gd")
const CASES := [
    ["tmb.boss.xich_viem_lang_vuong","tmb.bossskill.xich_viem_lang_vuong.ultimate"],
    ["tmb.boss.thiet_giap_son_vien","tmb.bossskill.thiet_giap_son_vien.ultimate"],
    ["tmb.boss.bach_doc_chu_hau","tmb.bossskill.bach_doc_chu_hau.ultimate"]
]

# Real source admission and native scheduler; isolated ready timers and
# durable defenders. Not an earned progression or balance acceptance.
static func build(profile_id: String, skill_id: String) -> Dictionary:
    var profile: Dictionary = RANKED.registry().get(profile_id,{})
    if profile.is_empty() or not profile["actions"].has(skill_id):
        return {}
    var region := str(HSC.R24_NAMED_BOSS_ROUTES[profile_id]["region"])
    var encounter := "pvf05_"+str(profile["species"])
    var source := HuntingMapV2.spawn(region,5,encounter,42,false)
    if not bool(source.get("ok",false)):
        return {}
    var installed := HSC.install_boss_spawn(source,profile_id,true,true)
    if not bool(installed.get("ok",false)):
        return {}
    var monster: Dictionary = installed["spawn_data"]["monsters"][0].duplicate(true)
    monster["position"] = Vector2(15.0,10.0)
    var realm := mini(30,int(profile["realm"])+2)
    var stats: Dictionary = CombatStatsV2.derive(realm,1,realm,1,0.0)["stats"]
    stats["max_hp"] = float(stats["max_hp"])*100.0
    var party: Array = []
    for i in range(3):
        var at := Vector2(16.4+float(i)*0.4,10.0)
        party.append({"id":"hunter_%d"%i,"party_id":"fixture","role":"ranged","position":at,"basic_range":9.0,"stats":stats.duplicate(true),"hp":stats["max_hp"],"hunt_policy":"hold" if i==2 else "auto"})
    var battle := MapBattleV2.new(42)
    if not bool(battle.setup(encounter,party,[monster]).get("ok",false)):
        return {}
    var boss: Dictionary = battle.actors[str(monster["id"])]
    if not RANKED.bind(boss):
        return {}
    boss["hp"] = float(boss["max_hp"])*0.3
    if battle._deal_direct(battle.actors["hunter_0"],boss,0.001,"basic",false,"",false)<=0.0 or int(boss["v63_boss_phase"])!=3:
        return {}
    for actor in battle.actors.values():
        actor["next_basic"] = 90.0
        actor["next_skill"] = 90.0
    boss["next_skill"] = 0.0
    for id in profile["actions"]:
        if str(id)!=skill_id:
            boss["pvf04_ready"][id] = 90.0
    if not bool(battle.step().get("ok",false)) or battle.pending_casts.size()!=1 or str(battle.pending_casts[0].get("skill_id",""))!=skill_id:
        return {}
    return {"battle":battle,"boss_id":str(boss["id"]),"spec":profile["actions"][skill_id]}

static func run() -> bool:
    var shapes: Array[String] = []
    for item in CASES:
        var fixture := build(str(item[0]),str(item[1]))
        if fixture.is_empty():
            push_error("PVF05 source "+str(item[0]))
            return false
        var battle: MapBattleV2 = fixture["battle"]
        var spec: Dictionary = fixture["spec"]
        var packets := TACTIC.packets(battle)
        if packets.size()!=spec["offsets"].size() or str(packets[0]["shape"])!=str(spec["shape"]) or int(packets[0]["break_required"])!=int(spec["break_points"]):
            push_error("PVF05 pending geometry "+str(item[1]))
            return false
        var holder: Vector2 = battle.actors["hunter_2"]["position"]
        var before: Vector2 = battle.actors["hunter_0"]["position"]
        if TACTIC.clearance(packets[0],before,"hunter_0")>0.0:
            push_error("PVF05 fixture starts outside danger "+str(item[1]))
            return false
        var restored := MapBattleSnapshotV2.load(MapBattleSnapshotV2.save(battle))
        if not bool(restored.get("ok",false)):
            push_error("PVF05 snapshot "+str(restored.get("reason","")))
            return false
        var replay: MapBattleV2 = restored["battle"]
        if TACTIC.packets(replay)!=packets:
            return false
        for i in range(40):
            if battle.pending_casts.is_empty():
                break
            if not bool(battle.step().get("ok",false)) or not bool(replay.step().get("ok",false)):
                return false
            for actor_id in battle.actors:
                var live: Dictionary = battle.actors[actor_id]
                var copied: Dictionary = replay.actors[actor_id]
                if live["position"]!=copied["position"] or not is_equal_approx(float(live["hp"]),float(copied["hp"])):
                    push_error("PVF05 replay divergence "+str(actor_id))
                    return false
            if battle.actors["hunter_2"]["position"]!=holder:
                push_error("PVF05 HOLD moved")
                return false
        var found := false
        for event in battle.events:
            if str(event.get("tactic",""))=="pvf05_evade" and str(event.get("actor_id",""))=="hunter_0":
                found = true
        if battle.actors["hunter_0"]["position"]==before or not found or not battle.pending_casts.is_empty():
            push_error("PVF05 native AI evade "+str(item[1]))
            return false
        shapes.append(str(spec["shape"]))
    print("PVF05_TACTICAL_PASS "+JSON.stringify({"shapes":shapes,"native_ai_evade_cases":shapes.size(),"hold_cases":shapes.size(),"snapshot_replays":shapes.size(),"fixture_only":true,"earned_progression":false}))
    return true
