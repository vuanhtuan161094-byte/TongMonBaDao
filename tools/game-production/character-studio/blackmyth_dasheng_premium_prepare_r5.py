from pathlib import Path
ROOT=Path(__file__).resolve().parents[3]
p=ROOT/"godot/src/presentation/p3/sect_isometric_world_v1.gd"
s=p.read_text()
# Disposable R5 review hooks only. The native adapter is opt-in by explicit row key.
def replace_once(a,b):
    global s
    assert s.count(a)==1,a
    s=s.replace(a,b)
replace_once('    var drawn := false\n    if dasheng_visual_enabled and side=="monster" and tier=="boss" and str(row.get("boss_visual_key",""))=="dasheng":\n        drawn = dasheng_visual.paint(self,action,foot,age,visual,camera.zoom.x if camera != null else 1.0,300.0)\n    if not drawn and side == "disciple" and row.has("aschar_school"):','    var drawn := false\n    if dasheng_visual_enabled and side=="monster" and tier=="boss" and str(row.get("boss_visual_key",""))=="dasheng":\n        drawn = dasheng_visual.paint(self,action,foot,age,visual,camera.zoom.x if camera != null else 1.0,300.0)\n        if drawn and has_meta(&"dasheng_r4_review") and r18_player.has_method("observe_native_boss"):\n            r18_player.observe_native_boss(id,action,get_canvas_transform()*foot,dasheng_visual)\n    if not drawn and has_meta(&"dasheng_r4_review") and r18_ids.has(id) and pve_battle != null:\n        drawn = r18_player.paint(self,id,action,foot,project(facing),age,crowd_scale,visual,pve_clock,pve_battle.encounter_id)\n    if not drawn and side == "disciple" and row.has("aschar_school"):')
replace_once('        if ally and r18_ids.has(id) and r18_player.states.has(id):','        if (ally or has_meta(&"dasheng_r4_review")) and r18_ids.has(id) and r18_player.states.has(id):')
replace_once('func _draw_pve_nameplates() -> void:\n    if pve_battle == null or camera == null:\n        return\n','func _draw_pve_nameplates() -> void:\n    if pve_battle == null or camera == null:\n        return\n    if has_meta(&"dasheng_r54_readability") and r18_player != null:\n        r18_player.draw_readability(self,pve_battle.actors)\n        return\n')
p.write_text(s)
print("Private Dasheng transient review hook installed")
