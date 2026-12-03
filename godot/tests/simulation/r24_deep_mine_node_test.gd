extends SceneTree

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    var buildings := BuildingSystem.new()
    var mine := buildings.create_building(BuildingSystem.TYPE_MINE)
    var initial := buildings.r24_deep_node_snapshot(mine,100)
    if int(initial["stock"]) != 16 or int(initial["last_regrow_tick"]) != 100:
        push_error("R24 deep node initial balance")
        quit(1)
        return
    mine.production_state["r24_deep_node"] = {"stock":0,"last_regrow_tick":100}
    if int(buildings.r24_deep_node_snapshot(mine,115)["stock"]) != 0 \
        or int(buildings.r24_deep_node_snapshot(mine,116)["stock"]) != 2 \
        or int(buildings.r24_deep_node_snapshot(mine,1000)["stock"]) != 16 \
        or int(mine.production_state["r24_deep_node"]["stock"]) != 0:
        push_error("R24 deep node bounded read-only regeneration")
        quit(1)
        return
    var state := P37Factory.create_state(3031101)
    var primary := buildings.primary_building(state,BuildingSystem.TYPE_MINE)
    if bool(buildings.select_mine_ore(state,primary.id,BuildingSystem.R24_DEEP_ORE).get("ok",false)):
        push_error("R24 deep ore admitted without required facility/policy")
        quit(1)
        return
    print("R24 deep node snapshot and locked selection PASS")
    quit(0)
