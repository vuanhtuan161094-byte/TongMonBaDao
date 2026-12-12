#!/usr/bin/env python3
"""Stage only F10 refoundation and existing character source, no previous VFX atlas."""
import argparse
import hashlib
import re
import shutil
from pathlib import Path

ap=argparse.ArgumentParser()
ap.add_argument("--stage",type=Path,required=True)
a=ap.parse_args()
repo=Path.cwd().resolve()
stage=a.stage.resolve()
assert repo not in stage.parents and stage!=repo
godot=repo/"godot"
stage.mkdir(parents=True,exist_ok=True)
root="labs/combat_lab/sword_batch6_20261124/f10_refoundation"
actor="labs/character_family/aschar_v9_batch1/"
monster="assets/actors/v5_sa_monster_1113031_1/animations.tres"
paths=[actor+"assets/atlases/AS48_attack_front_consistency_v2_atlas.png",
       actor+"assets/weapons/AS48_KIEMTU_JIAN_CANDIDATE.png",
       actor+"meta/AS48_ATTACK_FRONT_SOCKET_V9_3.json",monster]
paths+=re.findall(r'path="res://([^"\s]+)"',(godot/monster).read_text())
paths += [str(p.relative_to(godot)) for p in (godot/root).iterdir() if p.suffix in {".gd",".tscn",".svg"}]
for p in sorted(set(paths)):
    out=stage/p
    out.parent.mkdir(parents=True,exist_ok=True)
    shutil.copy2(godot/p,out)
    assert out.read_bytes()==(godot/p).read_bytes()
project=(godot/"project.godot").read_text()
project=re.sub(r'(?m)^run/main_scene=.*$','run/main_scene="res://'+root+'/f10_review.tscn"',project)
(stage/"project.godot").write_text(project)
print("F10_STAGE_PASS sources="+str(len(set(paths)))+" old_vfx_atlas=0")
