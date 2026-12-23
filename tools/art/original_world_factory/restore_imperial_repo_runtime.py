#!/usr/bin/env python3
"""Restore exact original MAP01 runtime from Git, with no Drive dependency."""
import argparse,hashlib,io,json,zlib,zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[3]
BANK=ROOT/'runtime_data/map01'
PINS={
 'native':(13,15335124,'680c3a868480a234984566e7e6a158bc15d4807f5239674f7ccaa1a439148168','godot/art/map01/imperial_native'),
 'living':(35,41468849,'dc96fa806de0897539722c041ea7e95be01e4e6a9ddeaf0a0aec2dda4bd2f414','godot/art/map01/imperial_native/living'),
 'runtime':(0,1120268,'1ac478774ce7c73b8e716e68a8ef21a4374b88978a5c02a3fa88f5807f9f71c1','godot/art/map01/imperial')}
def sha(b):return hashlib.sha256(b).hexdigest()
def checked(p,h):
    b=p.read_bytes();assert sha(b)==h,('digest mismatch',str(p));return b
def write(p,b):
    if p.exists():
        assert p.read_bytes()==b,('refuse to overwrite different locked bytes',str(p));return
    p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(b)
def restore(bank,out):
    n=0
    for key,(parts,size,pin,dest) in PINS.items():
        if parts:
            paths=[bank/key/('part%03d.bin'%i) for i in range(parts)]
            assert len(list((bank/key).glob('part*.bin')))==parts,key
            b=b''.join(p.read_bytes() for p in paths)
        else:b=(bank/'imperial_runtime.zip').read_bytes()
        assert len(b)==size and sha(b)==pin,key
        with zipfile.ZipFile(io.BytesIO(b)) as z:
            assert z.testzip() is None,key
            for row in z.infolist():
                if row.is_dir():continue
                path=Path(row.filename)
                assert len(path.parts)==1 and path.suffix in ('.png','.json','.bin') and not path.is_absolute() and '..' not in path.parts and ((row.external_attr>>16)&0o170000)!=0o120000,row.filename
                write(out/dest/path,z.read(row));n+=1
        print('MAP01_RUNTIME_EXACT',key,size,flush=True)
    packed=checked(bank/'evaluated_routes.deflate','25faec7fd15114e715adb438f89c1c875a08016622cbcc615023d44d34c09c2f')
    b=zlib.decompress(packed,-15);assert len(b)==928075 and sha(b)=='5b0d357d80937c183cd11e14a57d6c8784f6f15d5d689c274843f40052bccec1'
    native=out/'godot/art/map01/imperial_native';living=native/'living';runtime=out/'godot/art/map01/imperial'
    write(living/'evaluated_routes.json',b);n+=1
    m=json.loads(checked(native/'manifest.json','c9f529f7c098330e525315cf4934fb7e1287236445b81716e6f5fdb11fac9552'))
    l=json.loads(checked(living/'complete_manifest.json','84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901'))
    rm=json.loads((runtime/'manifest.json').read_text())
    assert m['source_blend_sha256']==l['source_blend_sha256']==rm['source_blend_sha256']=='5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475'
    for folder,doc in [(native,m),(runtime,rm)]:
        for ref in [v for pair in doc['sites'].values() for v in pair.values()]+list(doc['decor'].values()):checked(folder/ref['file'],ref['sha256'])
    for ref in list(l['groups'].values())+[l['worker_slots']]:checked(living/ref['file'],ref['sha256'])
    for ref in [m['world']['geometry'],m['world']['heightfield']]+[r for layer in m['world']['layers'].values() for r in layer['tiles']]:checked(native/ref['file'],ref['sha256'])
    g=json.loads((native/m['world']['geometry']['file']).read_text())
    assert sum(map(len,g['architecture'].values()))==11956 and len(g['scenery_placements'])==825 and len(g['roads'])==20 and len(g['water'])==7 and len(g['bridges'])==4
    assert next(r for r in g['roads'] if r['id']=='hall_plaza')['rect']==[88,34,36,10]
    print('MAP01_DURABLE_RUNTIME_PASS',n,'files; original source preserved',flush=True)
def floor_candidate(inputs,out):
    from golden_sect_private_stage import reconstruct_floor,FLOOR,OVERLAY
    from PIL import Image
    import numpy as np
    inputs.mkdir(parents=True,exist_ok=True)
    p=inputs/'FL02-image-mapping-pilot.png'
    if not p.is_file():reconstruct_floor(inputs)
    im=Image.open(io.BytesIO(checked(p,FLOOR))).convert('RGBA');assert im.size==(1024,1024)
    q=np.arange(1024,dtype=np.float32);d=np.minimum(q,1023-q);f=np.clip(d/112,0,1);f=f*f*(3-2*f)
    im.putalpha(Image.fromarray((np.minimum(f[:,None],f[None,:])*255+.5).astype(np.uint8)))
    buf=io.BytesIO();im.save(buf,format='PNG',compress_level=6);assert sha(buf.getvalue())==OVERLAY
    write(out/'godot/art/map01/golden_sect/FL02_plaza_overlay.png',buf.getvalue())
    print('MAP01_EXACT_OWNER_FLOOR_CANDIDATE',OVERLAY,flush=True)
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--bank',type=Path,default=BANK);p.add_argument('--out',type=Path,default=ROOT);p.add_argument('--floor-inputs',type=Path);a=p.parse_args()
    restore(a.bank,a.out)
    if a.floor_inputs:floor_candidate(a.floor_inputs,a.out)
