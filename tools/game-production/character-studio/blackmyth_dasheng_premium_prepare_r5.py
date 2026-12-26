from pathlib import Path
ROOT=Path(__file__).resolve().parents[3]
p=ROOT/"godot/src/presentation/p3/sect_isometric_world_v1.gd"
s=p.read_text();a=s.index("func _draw_pve_actor(data: Dictionary)");b=s.index("\n# One label per real authoritative",a)
part=s[a:b]
old='    var drawn := false\n    if side == "disciple" and row.has("aschar_school"):'
new='    var drawn := false\n    if has_meta(&"dasheng_r4_review") and r18_ids.has(id) and pve_battle != null:\n        drawn = r18_player.paint(self,id,action,foot,project(facing),age,crowd_scale,visual,pve_clock,pve_battle.encounter_id)\n    if not drawn and side == "disciple" and row.has("aschar_school"):'
assert part.count(old)==1
s=s[:a]+part.replace(old,new)+s[b:]
old='        if ally and r18_ids.has(id) and r18_player.states.has(id):\n'
assert s.count(old)==1
s=s.replace(old,'        if (ally or has_meta(&"dasheng_r4_review")) and r18_ids.has(id) and r18_player.states.has(id):\n')
# R5.4: optional nameplate adapter in the disposable review checkout only.
old='func _draw_pve_nameplates() -> void:\n    if pve_battle == null or camera == null:\n        return\n'
new=old+'    if has_meta(&"dasheng_r54_readability") and r18_player != null:\n        r18_player.draw_readability(self,pve_battle.actors)\n        return\n'
assert s.count(old)==1
s=s.replace(old,new)
p.write_text(s)
print("R5 transient review-only hook installed")
