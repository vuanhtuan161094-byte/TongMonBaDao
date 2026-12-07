#!/usr/bin/env python3
"""Read-only complete tracked-path inventory helper. Run on the actual repo, not the review package."""
import argparse, hashlib, json, subprocess
from pathlib import Path
from collections import Counter

def main(root,out):
 git=lambda *a:subprocess.check_output(['git','-C',str(root),*a])
 atlas=json.loads((root/'godot/data/presentation/pixel_fantasy_skill_atlas_v1.json').read_text())
 reg=json.loads((root/'godot/labs/combat_lab/vfx_factory/registry.json').read_text());studio=json.loads((root/'tools/vfx/studio_v2/materials.json').read_text())
 tracked=git('ls-files','-z').decode().split('\0');tracked_set=set(tracked)
 refs={};rows=[]
 for e in reg['entries']:
  paths=set()
  for phase in e.get('phase_sources',{}).values():
   for node in [phase]+phase.get('frames',[]):
    if 'path' in node:paths.add('godot/'+node['path'].removeprefix('res://'))
  for path in paths:
   if path in refs:continue
   f=root/path;refs[path]={'tracked':path in tracked_set,'exists':f.is_file(),'sha256':hashlib.sha256(f.read_bytes()).hexdigest() if f.is_file() else None}
  rows.append({'skill_id':e['skill_id'],'school':e.get('school'),'branch':e.get('branch'),'owner_status':e.get('owner_status'),'native_ready':e.get('native_ready',False),'sources':sorted(paths)})
 # Name-filtered candidates are not proven unused. Full dependency/rights review remains separate.
 art=[p for p in tracked if any(x in p.lower() for x in ('vfx','combat_lab','effect','skill_atlas'))]
 data={'head':git('rev-parse','HEAD').decode().strip(),'scope':'tracked path and registry reference inspection; no owner art decision','tracked_vfx_path_candidates':art,'registry_count':len(rows),'registry_rows':rows,'registry_source_inventory':refs,'studio_materials':studio['materials'],'profiles':{k:{'identity':v['identity'],'palette':v['palette'],'registered':sum(f"{e['school']}/{e['branch']}"==k for e in rows)} for k,v in atlas['profiles'].items()},'owner_counts':dict(Counter(e['owner_status'] for e in rows)),'pve_hold':True}
 out.parent.mkdir(parents=True,exist_ok=True);out.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args();main(a.repo.resolve(),a.out.resolve())
