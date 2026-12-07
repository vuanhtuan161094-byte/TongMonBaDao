#!/usr/bin/env python3
"""Crop and verify real transparent Blender module renders for MAP01."""
import argparse,hashlib,json,shutil
from pathlib import Path
from PIL import Image
ap=argparse.ArgumentParser();ap.add_argument('--raw',type=Path);ap.add_argument('--out',type=Path,required=True);ap.add_argument('--verify',action='store_true');ap.add_argument('--native-world',action='store_true');a=ap.parse_args()
SHA='5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475'
SITES=set('main_hall warehouse forge residence cultivation ren_than_duong alchemy_hall mine linh_forest spirit_field guidance gate'.split())
DECOR={'bamboo','peach','rock_cluster'}
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def verify():
    m=json.loads((a.out/'manifest.json').read_text())
    schema='tmb.map01.imperial.native_source.v1' if a.native_world else 'tmb.map01.imperial.runtime.v1'
    assert m['schema']==schema and m['source_blend_sha256']==SHA and m['pixel_scale']==(1 if a.native_world else 2) and m['projection']==([25,13] if a.native_world else [50,26])
    assert set(m['sites'])==SITES and set(m['decor'])==DECOR
    for k,pair in m['sites'].items():
        assert set(pair)=={'A','B'}
        assert pair['A']['fit_scale']==pair['B']['fit_scale']
        assert pair['A']['file']==k+'_0.png' and pair['B']['file']==k+'_1.png'
    for k,v in m['decor'].items():assert v['file']=='decor_'+k+'.png'
    for v in [v for pair in m['sites'].values() for v in pair.values()]+list(m['decor'].values()):
        p=a.out/v['file'];assert sha(p)==v['sha256'];im=Image.open(p)
        assert im.mode=='RGBA' and list(im.size)==v['size'] and im.getchannel('A').getbbox() and im.getchannel('A').getextrema()[0]==0
    if a.native_world:
        world=m['world']
        assert world['activation']=='HOLD_SPATIAL_BINDING' and world['core_grid']==[184,160]
        assert all(v['fit_scale']==1 and v['footprint'] is None for pair in m['sites'].values() for v in pair.values())
        assert all('source_origin_xyz' in v for pair in m['sites'].values() for v in pair.values())
        for key in ['geometry','heightfield']:
            ref=world[key];assert sha(a.out/ref['file'])==ref['sha256']
        geometry=json.loads((a.out/world['geometry']['file']).read_text())
        assert geometry['source_blend_sha256']==SHA
        assert sum(map(len,geometry['architecture'].values()))==11956
        assert len(geometry['scenery_placements'])==825 and len(geometry['scenery_templates'])==33
        assert len(geometry['roads'])==20 and len(geometry['water'])==7 and len(geometry['bridges'])==4
        assert world['heightfield']['shape']==[381,417]
        assert (a.out/world['heightfield']['file']).stat().st_size==381*417*4
        assert set(world['layers'])=={'ground','bridge_occluders'}
        for name,layer in world['layers'].items():
            width,height=layer['size'];assert (width,height)==(4608,2688)
            expected={(x,y,min(1024,width-x),min(1024,height-y)) for y in range(0,height,1024) for x in range(0,width,1024)}
            assert {tuple(t['rect']) for t in layer['tiles']}==expected
            assert len(layer['tiles'])==len(expected)
            for tile in layer['tiles']:
                file=a.out/tile['file'];assert sha(file)==tile['sha256']
                with Image.open(file) as im:
                    assert im.mode=='RGBA' and list(im.size)==tile['rect'][2:]
        print('IMPERIAL_NATIVE_SOURCE_VERIFIED 24 unscaled feature views, 3 decor, 2 aligned tiled layers, exact heightfield and source inventory; NOT runtime activation',flush=True)
    else:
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
m={'schema':'tmb.map01.imperial.native_source.v1' if a.native_world else 'tmb.map01.imperial.runtime.v1','source_blend_sha256':SHA,'source_architecture_digest':r['source_architecture_digest'],'pixel_scale':1 if a.native_world else 2,'projection':[25,13] if a.native_world else [50,26],'sites':{k:{view:entry(v) for view,v in pair.items()} for k,pair in r['sites'].items()},'decor':{k:entry(v) for k,v in r['decor'].items()},'limits':r['limits']}
if a.native_world:
    assert r['schema']=='tmb.imperial.native.source.bake.v1'
    world=r['world']
    for key in ['geometry','heightfield']:
        ref=world[key];src=a.raw/ref['file'];assert sha(src)==ref['sha256']
        shutil.copyfile(src,a.out/ref['file'])
    for name,layer in world['layers'].items():
        src=a.raw/layer['raw'];assert sha(src)==layer['sha256']
        with Image.open(src) as image:
            im=image.convert('RGBA');assert list(im.size)==layer['size']
            assert im.getchannel('A').getbbox()
            width,height=im.size;tiles=[]
            for y in range(0,height,1024):
                for x in range(0,width,1024):
                    right,bottom=min(x+1024,width),min(y+1024,height)
                    path=a.out/f'{name}_{x//1024}_{y//1024}.png'
                    im.crop((x,y,right,bottom)).save(path,optimize=True)
                    tiles.append({'file':path.name,'rect':[x,y,right-x,bottom-y],'sha256':sha(path)})
        layer['tiles']=tiles
    m['world']=world
else:
    assert r['schema']=='tmb.imperial.runtime.bake.v1'
(a.out/'manifest.json').write_text(json.dumps(m,indent=2))
verify()
