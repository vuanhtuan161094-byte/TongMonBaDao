#!/usr/bin/env python3
"""Stage explicit private JX2 icon bindings from the pinned R1/R9 archives.
No source editing, inferred mappings, or canonical project/export changes.
"""
import argparse
import hashlib
import io
import json
from pathlib import Path
import zipfile
from PIL import Image

R1 = '870e3252c8495fb1c0bfbdb98a6aaee1c60cf3e25001def676626b66c6e23635'
R9 = 'e3540de8a0dbfc8b64842a76a3c2d9293c11b9c10f8963a596e46201be915ccc'
PREFIX = 'JX2_HD_NATIVE_R1/equipment/'
ALLOWED = {'huyen_thiet', 'spirit_stone'}  # exact existing SectItemVisual CELLS, bounded private pilot

def require(condition, why):
    if not condition:
        raise ValueError(why)

def digest(data):
    return hashlib.sha256(data).hexdigest()

def file_sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

def stage(r1, r9, mapping, out):
    require(file_sha(r1) == R1 and file_sha(r9) == R9, 'archive pin mismatch')
    require(not out.exists(), 'output must be new private directory')
    requested = json.loads(mapping.read_text(encoding='utf-8'))
    require(isinstance(requested, list) and 0 < len(requested) <= len(ALLOWED), 'mapping count')
    entries, pages = {}, {}
    with zipfile.ZipFile(r1) as art, zipfile.ZipFile(r9) as source:
        rows = [json.loads(line) for line in art.read(PREFIX+'catalog.jsonl').splitlines()]
        pins = {r['atlas']:r for r in json.loads(art.read(PREFIX+'polish_manifest.json'))['atlases']}
        originals = {r['sha256']:r for r in map(json.loads, source.read('asset_index.jsonl').splitlines())}
        for req in requested:
            target, source_sha, path = req['target_id'], req['source_sha256'], req['source_path']
            require(target in ALLOWED and target not in entries, 'target ID absent or duplicate')
            require(req.get('selection') == 'PRIVATE_VISUAL_EQUIVALENT_CANDIDATE', 'selection status')
            hits = [r for r in rows if r['sha256']==source_sha and path in r['paths']]
            require(len(hits)==1, 'ambiguous or missing icon identity')
            row = hits[0]; original = originals[source_sha]
            require(original['native_kind']=='sprite' and path in original['paths'], 'source identity mismatch')
            require(any(a['pak']==row['pak'] and a['uid'] in row['uids'] for a in original['aliases']), 'source alias mismatch')
            page = art.read(PREFIX+row['atlas']); pin = pins[row['atlas']]; sha = digest(page)
            require(sha==pin['output_sha256'] and len(page)<=4*1024*1024, 'page pin or size mismatch')
            with Image.open(io.BytesIO(page)) as image:
                size = list(image.size); image.verify()
            require(size==pin['size'] and max(size)<=4096, 'page dimensions')
            x,y,w,h = row['region']
            require(all(type(v) is int for v in row['region']) and min(x,y)>=0 and min(w,h)>0 and x+w<=size[0] and y+h<=size[1], 'region bounds')
            pages[sha] = page
            entries[target] = {'source_sha256':source_sha,'source_path':path,'selection':req['selection'],
                'file':'pages/'+sha+'.bin','page_sha256':sha,'encoded_bytes':len(page),'size':size,'region':row['region']}
    out.mkdir(parents=True); (out/'pages').mkdir()
    for sha,page in pages.items(): (out/'pages'/(sha+'.bin')).write_bytes(page)
    (out/'catalog.json').write_text(json.dumps({'schema':'jx2-private-item-icons-v1','entries':entries},ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps({'mapped_candidates':len(entries),'pages':len(pages),'encoded_bytes':sum(map(len,pages.values())),'status':'PRIVATE_STAGE_PASS_NOT_RUNTIME'}))

if __name__=='__main__':
    p=argparse.ArgumentParser(__doc__)
    for name in ('r1','r9','mapping','out'): p.add_argument('--'+name,type=Path,required=True)
    a=p.parse_args(); stage(a.r1,a.r9,a.mapping,a.out)
