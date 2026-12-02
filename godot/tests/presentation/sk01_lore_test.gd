extends SceneTree
func _init() -> void:
    call_deferred("_run")
func _run() -> void:
    var lore := V63SkillPresentationCatalogV1.skill_lore_catalog()
    if lore.get("nodes",{}).size() != 2196:
        quit(1)
        return
    var view := Control.new()
    view.set_script(load("res://src/presentation/p2_skill_lore_view.gd"))
    root.add_child(view)
    await process_frame
    var schools := view.find_child("LoreSchool",true,false) as OptionButton
    var detail := view.find_child("LoreDetail",true,false) as RichTextLabel
    if schools == null or schools.item_count != 12 or detail == null or not detail.text.contains("Khẩu quyết"):
        quit(1)
        return
    print("SK01 ARCHIVE VIEW SMOKE PASS")
    quit(0)
