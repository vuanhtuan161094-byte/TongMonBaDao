extends SceneTree
const V3 = preload("res://src/simulation/economy/economy_v3_r1_r3.gd")
var errors: Array[String] = []

func check(condition: bool, label: String) -> void:
    if not condition:
        errors.append(label)

func _initialize() -> void:
    for name in V3.TABLE_COUNTS:
        check(V3.table(name).size() == int(V3.TABLE_COUNTS[name]),"table:"+name)
    var q1 := V3.medicine_plan(&"sx02_recipe_heal_r01",1)
    check(q1.get("output",0) == 30 and q1.get("cycle_minutes",0) == 2,"exact R1 heal")
    var b := V3.merged_medicine_bom(q1)
    check(b.get("thanh_linh_thao",0) == 300 and b.get("linh_moc",0) == 50,"exact half-unit BOM")
    check(not V3.legacy_requirements(b).get("ok",false),"no half-unit rounding")
    var q4 := V3.medicine_plan(&"sx02_recipe_tuvi_r03",4)
    check(V3.merged_medicine_bom(q4).get("tu_van_thao",0) == 700,"merge catalysts once")
    check(not V3.legacy_requirements(V3.merged_medicine_bom(q4)).get("ok",false),"refined source not silently substituted")
    var q5 := V3.gear_plan("design.gear.r01.weapon",5)
    check(str(q5.get("status","")).begins_with("HOLD"),"Q5 HOLD")
    check(not V3.legacy_requirements(q5.get("bom",{})).get("ok",false),"no rare grants")
    var exact := V3.legacy_requirements({"thanh_thiet":300,"yeu_dan":1})
    check(exact.get("ok",false) and exact.get("legacy_requirements",{}).get("thanh_thiet",0) == 3 and exact.get("legacy_requirements",{}).get("yeu_dan",0) == 1,"bulk/discrete distinction")
    check(not V3.legacy_requirements({"choice:r02_hung_bi|r02_xa_lan":100}).get("ok",false),"unresolved alternative")
    check(not V3.legacy_requirements({"thanh_thiet":-1}).get("ok",false),"reject negative")
    check(V3.rebase_bulk_quantity("thanh_linh_thao",12).get("quantity",0) == 1200,"protected bulk quantity rebase only")
    check(V3.rebase_bulk_quantity("yeu_dan",1).get("quantity",0) == 1,"rare unchanged")
    check(not V3.rebase_bulk_quantity("thanh_thiet",V3.MAX_SAFE_STACK).get("ok",false),"overflow rejected")
    check(not V3.preflight_legacy_warehouse(null,b).get("activation_allowed",true),"no implicit activation")
    print("ECONOMY_V3_R1_R3_PREFLIGHT " + ("PASS" if errors.is_empty() else "FAIL") + " " + str(errors))
    quit(0 if errors.is_empty() else 1)
