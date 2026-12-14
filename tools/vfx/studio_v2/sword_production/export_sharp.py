"""Stage only the F01 preview dependencies with the existing Godot Web preset."""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[4]
LAB = 'labs/combat_lab/sword_batch6_20261124/f01_sharp_energy'
AS48 = 'labs/character_family/aschar_v9_batch1'
parser = argparse.ArgumentParser()
parser.add_argument('output',type=Path,help='Studio V2 authoring output directory, outside the project')
parser.add_argument('--godot',default='godot')
parser.add_argument('--studio',action='store_true',help='Instrument the temporary copy for Studio V2')
args = parser.parse_args()
out = args.output.resolve()
out.mkdir(exist_ok=True,parents=True)
source = ROOT/'godot'
with tempfile.TemporaryDirectory(prefix='f01-export-') as tmp:
    stage=Path(tmp)
    for item in [AS48+'/assets/atlases/AS48_attack_front_consistency_v2_atlas.png',
                 AS48+'/assets/weapons/AS48_KIEMTU_JIAN_CANDIDATE.png',
                 AS48+'/meta/AS48_ATTACK_FRONT_SOCKET_V9_3.json',
                 'art/onegame_world_r2/pve_stone_clearing.webp']:
        (stage/item).parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(source/item,stage/item)
    shutil.copytree(source/LAB,stage/LAB,ignore=shutil.ignore_patterns('*.import','*.uid'))
    if args.studio:
        import sys
        sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
        from studio_stage import install
        install(source,stage,LAB,out)
    for file,before,after in [
            ('project.godot','res://scenes/p3/p3_2_landscape_sect.tscn','res://'+LAB+'/review.tscn'),
            ('export_presets.cfg','exclude_filter="labs/*,','exclude_filter="')]:
        text=(source/file).read_text()
        if text.count(before)!=1:
            raise RuntimeError('Check active project settings before staging '+file)
        (stage/file).write_text(text.replace(before,after))
    cmd=[args.godot,'--headless','--path',str(stage)]
    for action in [['--import'],['--export-release','Web',str(out/'index.html')]]:
        subprocess.run(cmd+action,check=True)
