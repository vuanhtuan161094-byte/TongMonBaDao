"""Optional instrumentation of the disposable Sharp export. Never edit the fixture."""
from pathlib import Path
import json
import hashlib
import shutil
import subprocess

HERE = Path(__file__).resolve().parent
def read(path):
    return json.loads(path.read_text())

def replace(path, before, after):
    text = path.read_text()
    if text.count(before) != 1:
        raise ValueError(f'Fixture changed: {path.name} {before}')
    path.write_text(text.replace(before,after))

def install(source, stage, lab, output):
    dest = stage / lab
    registry = read(source/'labs/combat_lab/vfx_factory/registry.json')['entries']
    captures = source/'labs/combat_lab/sword_factory_batch1_20261125/review/native'
    runs = read(captures/'sword_batch1_capture_index.json')['skills']
    pilot = read(HERE/'pilot.json')
    run = next(r for r in runs if r['skill_id']==pilot['skill_id'])
    events = []
    for r in [run,next(r for r in runs if 'status_applied' in r['event_types'])]:
        manifest = next(entry['receipt_manifest'] for entry in registry if entry['skill_id']==r['skill_id'])
        events.append(dict(run=r,manifest=manifest))
    (dest/'trace.json').write_text(json.dumps(events))
    material = read(HERE/'materials.json')['materials'][0]
    atlas = source/material['source']
    digest = hashlib.sha256(atlas.read_bytes()).hexdigest()
    if digest!=read(source/material['manifest'])['atlas_sha256']:
        raise ValueError('Source provenance mismatch')
    shutil.copyfile(atlas,dest/'pilot.png')
    shutil.copyfile(HERE/'pilot.json',dest/'pilot.json')
    monster = 'assets/actors/v5_sa_monster_1113031_1'
    shutil.copytree(source/monster,stage/monster,ignore=shutil.ignore_patterns('*.import','*.tscn'))
    shutil.copyfile(source/'labs/visual_bridge_v1/asset_vfx_readonly_bridge_v1.gd',dest/'router.gd')
    shutil.copyfile(HERE/'studio_adapter.gd',dest/'studio_adapter.gd')
    replace(dest/'review.tscn','/review.gd','/studio_adapter.gd')
    replace(dest/'crescent.gd','static func point','static var taper := 0.0\n\nstatic func point')
    vertices=[float(line.split()[1]) for line in (HERE/'imperial/meshes/soul_ribbon.obj').read_text().splitlines() if line.startswith('v ')]
    widths=[abs(b-a) for a,b in zip(vertices[::2],vertices[1::2])]
    profile=[round(w/max(widths),5) for w in widths]
    replace(dest/'crescent.gd','static var taper',f'const PROFILE = {profile}\nstatic var taper')
    replace(dest/'crescent.gd','normal * width','normal * width * (1.0+taper*(float(PROFILE[roundi(u*(PROFILE.size()-1))])-.5))')
    stroke=dest/'strokes.gd'
    replace(stroke,'var hit := true','var hit := true\nvar width_factor := 1.0\nvar life := .182\nvar lod := false')
    replace(stroke,'age/.182','age/life')
    replace(stroke,'fade*5.2','fade*5.2*width_factor')
    replace(stroke,'if layers.halo and alpha','if not lod and layers.halo and alpha')
    replace(stroke,'for i in 12:', 'for i in range(0,12,2 if lod else 1):')
    sha=subprocess.check_output(['git','rev-parse','HEAD'],cwd=HERE,text=True).strip()
    (output/'build.json').write_text(json.dumps(dict(sha=sha,atlas=digest)))
    # Package the existing editor and its read-only references alongside the Web export.
    for name in ['editor.html','tracks.mjs','workspace.mjs','workspace.css','pilot.json','sp01_a.json']:
        shutil.copyfile(HERE/name,output/name)
    for item in ['pilot.png','shape.png','flow.png','erosion.png','halo.png','spark.png']:
        shutil.copyfile(dest/item,output/item)
    for item in ['sword_batch1_native_1280x720.mp4','sword_batch1_contact_sheet_1280x720.png']:
        shutil.copyfile(captures/item,output/item)
    shutil.copyfile(HERE/'imperial/meshes/soul_ribbon.obj',output/'soul_ribbon.obj')
    shutil.copyfile(HERE/'imperial/review_contact.jpg',output/'imperial.jpg')
    import re
    bible=(source.parent/'.agents/skills/tmb-vfx-art-director/references/TMB_VFX_STYLE_BIBLE.md').read_text()
    videos=re.findall(r'^\| (V0[1-4]) \| \[(.*?)\]\((https://www.youtube.com/watch\?v=[\w-]+)\) \| ([^|]+)',bible,re.M)
    if len(videos)!=4:
        raise ValueError('Check Style Bible reference table')
    (output/'reference.json').write_text(json.dumps(dict(videos=videos,material=material,phases=run['phase_samples'],start=run['video_start_seconds'])))
    # Import only the curated selection. Source paths never come from an editor document.
    library = read(HERE/'components.json')
    for key, item in library.items():
        src = source.parent/item['source']
        item['sha256'] = hashlib.sha256(src.read_bytes()).hexdigest()
        item['file'] = key + src.suffix
        shutil.copyfile(src,dest/item['file'])
    for folder in [dest,output]:
        (folder/'components.json').write_text(json.dumps(library,ensure_ascii=False))
    for name in ['LICENSE','THIRD_PARTY.md']:
        shutil.copyfile(source.parent/'source_art/vfx/resource_library/r1/maneki'/name,output/('maneki-'+name))
    shutil.copyfile(HERE/'components.mjs',output/'components.mjs')
    for name in ['component_player.gd','refraction.gdshader','feather.gdshader']:
        shutil.copyfile(HERE/name,dest/name)
    replace(dest/'review.gd','const DURATION := .84','var DURATION := .84')
