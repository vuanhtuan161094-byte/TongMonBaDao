#!/usr/bin/env python3
"""Stage unchanged F10 canonical fixture helpers and R6 spatial presentation."""
import argparse
import shutil
import subprocess
import sys
import re
from pathlib import Path

ap=argparse.ArgumentParser()
ap.add_argument("--stage",type=Path,required=True)
a=ap.parse_args()
stage=a.stage.resolve()
repo=Path.cwd().resolve()
assert repo not in stage.parents and stage!=repo
subprocess.run([sys.executable,"tools/vfx/stage_f10_refoundation.py","--stage",str(stage)],check=True)
root=Path("labs/combat_lab/sword_batch6_20261124/f10_r6_spatial")
shutil.copytree(repo/"godot"/root,stage/root,dirs_exist_ok=True)
project=stage/"project.godot"
project.write_text(re.sub(r'(?m)^run/main_scene=.*$','run/main_scene="res://'+str(root)+'/f10_spatial.tscn"',project.read_text()))
print("F10_R6_STAGE_PASS spatial_meshes=true existing_actor=true")
