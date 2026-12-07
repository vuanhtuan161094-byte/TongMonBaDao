#!/usr/bin/env python3
"""Crop and verify real transparent Blender module renders for MAP01."""
import argparse,hashlib,json
from pathlib import Path
from PIL import Image
ap=argparse.ArgumentParser();ap.add_argument('--raw',type=Path);ap.add_argument('--out',type=Path,required=True);ap.add_argument('--verify',action='store_true');a=ap.parse_args()
SHA='5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475'
SITES=set('main_hall warehouse forge residence cultivation ren_than_duong alchemy_hall mine linh_forest spirit_field guidance gate'.split())
DECOR={'bamboo','peach','rock_cluster'}
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def verify():
    m=json.loads((a.out/'manifest.json').read_text())
    assert m['schema']=='tmb.map01.imperial.runtime.v1' and m['source_blend_sha256']==SHA and m['pixel_scale']==2 and m['projection']==[50,26]
    assert set(m['sites'])==SITES and set(m['decor'])==DECOR
    for k,pair in m['sites'].items():
        assert set(pair)=={'A','B'}
        assert pair['A']['fit_scale']==pair['B']['fit_scale']
        assert pair['A']['file']==k+'_0.png' and pair['B']['file']==k+'_1.png'
    for k,v in m['decor'].items():assert v['file']=='decor_'+k+'.png'
    for v in [v for pair in m['sites'].values() for v in pair.values()]+list(m['decor'].values()):
        p=a.out/v['file'];assert sha(p)==v['sha256'];im=Image.open(p)
        assert im.mode=='RGBA' and list(im.size)==v['size'] and im.getchannel('A').getbbox() and im.getchannel('A').getextrema()[0]==0
    print('IMPERIAL_RUNTIME_PACK_VERIFIED 24 site views + 3 decor',flush=True)
if a.verify:verify();raise SystemExit(0)
assert a.raw
r=json.loads((a.raw/'runtime_raw_receipt.json').read_text())
assert r['source_unchanged'] and r['source_blend_sha256']==SHA and r['source_mesh_count']==11956 and r['source_scenery_count']==825
assert set(r['sites'])==SITES and set(r['decor'])==DECOR
a.out.mkdir(parents=True,exist_ok=True)
def entry(v):
    p=a.raw/v['raw'];assert sha(p)==v['raw_sha256'];im=Image.open(p).convert('RGBA')
    box=im.getchannel('A').getbbox();assert box and im.getchannel('A').getextrema()[0]==0
    box=(max(0,box[0]-2),max(0,box[1]-2),min(im.width,box[2]+2),min(im.height,box[3]+2))
    im=im.crop(box);p=a.out/v['file'];im.save(p,optimize=True)
    anchor=[round(v['anchor_raw'][0]-box[0],6),round(v['anchor_raw'][1]-box[1],6)]
    return {**{k:val for k,val in v.items() if k not in ('raw','raw_sha256','anchor_raw','source_names')},'source_mesh_names_sha256':hashlib.sha256(json.dumps(v['source_names'],ensure_ascii=False).encode()).hexdigest(),'size':list(im.size),'anchor':anchor,'sha256':sha(p)}
m={'schema':'tmb.map01.imperial.runtime.v1','source_blend_sha256':SHA,'source_architecture_digest':r['source_architecture_digest'],'pixel_scale':2,'projection':[50,26],'sites':{k:{view:entry(v) for view,v in pair.items()} for k,pair in r['sites'].items()},'decor':{k:entry(v) for k,v in r['decor'].items()},'limits':r['limits']}
(a.out/'manifest.json').write_text(json.dumps(m,indent=2))
verify()
