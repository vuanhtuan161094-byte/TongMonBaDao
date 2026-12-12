#!/usr/bin/env python3
"""Stage the ordinary R5 candidate alongside the unchanged R4 actor/route helpers."""
import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

ap=argparse.ArgumentParser()
ap.add_argument("--stage",type=Path,required=True)
ap.add_argument("--evidence",type=Path,required=True)
a=ap.parse_args()
repo=Path.cwd().resolve()
stage=a.stage.resolve()
out=a.evidence.resolve()
assert repo not in stage.parents and stage!=repo
out.mkdir(parents=True,exist_ok=True)
root=Path("labs/combat_lab/sword_batch6_20261124/f10_refoundation")
subprocess.run([sys.executable,"tools/vfx/stage_f10_refoundation.py","--stage",str(stage)],check=True)
for part in ("r5","r5_art"):
    shutil.copytree(repo/"godot"/root/part,stage/root/part,dirs_exist_ok=True)
regen=stage.parent/"f10-r5-regenerated"
subprocess.run(["node","tools/vfx/paint_f10_r5.mjs",str(regen)],check=True)
files=[]
for path in sorted((stage/root/"r5_art").glob("*.png")):
    data=path.read_bytes()
    assert data[:8]==b"\x89PNG\r\n\x1a\n"
    assert data==(regen/path.name).read_bytes(),path.name
    assert data[25]==6,path.name
    files.append(dict(name=path.name,sha256=hashlib.sha256(data).hexdigest(),bytes=len(data)))
assert len(files)==6,files
project=stage/"project.godot"
project.write_text(re.sub(r'(?m)^run/main_scene=.*$','run/main_scene="res://'+str(root)+'/r5/f10_storyboard_r5.tscn"',project.read_text()))
(out/"source_receipt.json").write_text(json.dumps(dict(source="original authored raster brush strokes, programmatically rasterized",files=files,byte_exact_regeneration=True,not_handpainted_by_human=True),indent=2)+"\n")
print("F10_R5_SOURCE_PASS textures=6 exact_regeneration=6/6")
