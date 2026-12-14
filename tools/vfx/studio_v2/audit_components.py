"""Index tracked VFX material, including sparse paths and individual CC0 members."""
import argparse
import csv
import hashlib
import json
import re
import subprocess
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
RULES = [
    'energy|spirit|soul|linh_khi|current', 'charge|gather|cast|channel',
    'slash|crescent|sharp|sweep|cleave', 'trail|streak|ribbon|flow',
    'hit|contact|impact|burst|explos', 'wave|shock|pulse|ripple',
    'ground|decal|crack|fracture|seismic|field', 'debris|shard|fragment|rock',
    'dust|smoke|mist|cloud|fog', 'formation|array|realm|circle',
    'rune|seal|talisman|glyph|sigil', 'projectile|sword|arrow|flight|bolt|missile',
    'aura|ward|guard|halo|shield', 'distort|refract|noise|warp|spaceseam',
    'particle|spark|twinkle|ember', 'element|fire|flame|ice|water|earth|metal|wood|thunder|poison|lightning|venom',
    'fade|residue|aftermath|dissolve|erosion', 'inkpaint|ink_wash|brush|painterly|inkwash']
SCOPE = re.compile(r'vfx|combat_lab|imperial|spirit.pixel|effect|particle|shader|flipbook|atlas|\.frag$|\.glsl$',re.I)
LIBRARY = json.loads((HERE/'components.json').read_text())
SELECTED = {item['source']:key for key,item in LIBRARY.items()}

def rights(path):
    if path.startswith('source_art/vfx/resource_library/r1/'):
        return 'MIT / retain notices'
    if '/cc0_20261127/' in path or '/external_slash_r6/' in path:
        return 'CC0 / verify provenance'
    if '/flare_20261127/' in path or '/external_element_r7/' in path:
        return 'CC BY-SA 3.0 / attribution + share alike review'
    return 'unverified / HOLD'

def run(dest):
    raw = subprocess.check_output(['git','ls-tree','-rlz','HEAD'],cwd=ROOT)
    with dest.open('w',newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['path','bytes','git_blob_or_sha256','groups','basis','commercial','use'])
        def record(path,size,digest,license_info):
            key = SELECTED.get(path)
            groups = [key[:3]] if key else [f'V{i:02}' for i,r in enumerate(RULES,1) if re.search(r,path.lower())]
            writer.writerow([path,size,digest,' '.join(groups) or 'unclassified',
                             key or 'path heuristic',license_info,'Studio candidate' if key else 'review only'])
        for entry in raw.split(b'\0'):
            if not entry:
                continue
            meta,name = entry.split(b'\t',1)
            path=name.decode()
            if not SCOPE.search(path) and path not in SELECTED:
                continue
            _,_,blob,size=meta.decode().split()
            record(path,size,blob,rights(path))
            if path.endswith('.zip') and '/cc0_20261127/' in path:
                archive=ROOT/path
                manifest=json.loads(archive.with_suffix('.source.json').read_text())
                if hashlib.sha256(archive.read_bytes()).hexdigest()!=manifest['sha256']:
                    raise ValueError(path)
                with zipfile.ZipFile(archive) as z:
                    for member in z.infolist():
                        if not member.is_dir():
                            record(path+'!'+member.filename,member.file_size,hashlib.sha256(z.read(member)).hexdigest(),
                                   manifest['license']+' '+manifest['source'])
        for item in json.loads((ROOT/'source_art/external_vfx/inventory.json').read_text())['records']:
            record(item['source']+'!'+item.get('image',item['id']),'',item.get('sha256',''),item['license']+' / review only')

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('csv',type=Path)
    run(parser.parse_args().csv)
