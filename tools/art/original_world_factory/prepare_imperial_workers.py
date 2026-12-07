#!/usr/bin/env python3
"""Existing AT13 frames for eight canonical Workforce professions; art fixture only."""
import argparse,hashlib,json
from pathlib import Path
from PIL import Image,ImageDraw
from collections import Counter
ap=argparse.ArgumentParser();ap.add_argument('--out',type=Path,required=True);a=ap.parse_args()
ROOT=Path(__file__).resolve().parents[3];AT=ROOT/'godot/art/map01/at13';a.out.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
manifest=json.loads((AT/'manifest.json').read_text());assert manifest['canvas']==[256,256] and manifest['pivot_candidate']==[128,236]
ws=(ROOT/'godot/src/simulation/workforce/workforce_system.gd').read_text()
assert 'const VALID_PROFESSIONS := [PROF_FORGING, PROF_ALCHEMY, PROF_HERBALISM, PROF_MINING, PROF_FORESTRY, PROF_LOGISTICS, PROF_TALISMAN, PROF_FORMATION]' in ws
roles={'mining':('01_khai_khoang','mining'),'forestry':('02_linh_lam','agroforestry'),'herbalism':('03_linh_thuc','agroforestry'),'forging':('05_luyen_khi','manufacturing'),'alchemy':('04_luyen_dan','manufacturing'),'talisman':('06_che_phu','manufacturing'),'formation':('08_tran_phap','cultivation'),'logistics':('02_linh_lam','logistics')}
# Canonical logistics has no dedicated AT13 uniform. Existing forestry carry
# pose is explicitly representative in this offline fixture, never a runtime binding.
cache={};sources={}
def source(folder,kind):
    rel=folder+'/'+kind+'.png';p=AT/rel
    if rel not in cache:
        assert sha(p)==manifest['files'][rel],rel
        im=Image.open(p).convert('RGBA');assert im.width%256==0 and im.height%256==0
        cache[rel]=im;sources[rel]={'sha256':sha(p),'size':list(im.size)}
    return cache[rel]
def tile(im,col,row):
    assert 0<=col<im.width//256 and 0<=row<im.height//256
    return im.crop((col*256,row*256,(col+1)*256,(row+1)*256))
records=[]
for role,(folder,plot) in roles.items():
    for i in range(5):
        direction=(0,1,3,0,2)[i];frame=(i*2+1)%8;mode='idle'
        if role in ('mining','forestry','herbalism'):
            mode='work' if i<4 else ('carry' if role in ('mining','forestry') else 'idle')
        elif role=='logistics':mode='carry'
        elif i in (0,2):mode='work' # art staging only, no paid production claim
        if mode=='work':
            im=tile(source(folder,'work'),frame%4,frame//4)
            exact=[{'file':folder+'/work.png','frame':frame,'direction':'single_authored'}]
        elif mode=='carry':
            frame=i%4;body=tile(source(folder,'walk'),frame,direction);cargo=tile(source(folder,'cargo'),frame,direction)
            im=Image.alpha_composite(body,cargo) if direction==2 else Image.alpha_composite(cargo,body)
            exact=[{'file':folder+'/walk.png','frame':frame,'direction':direction},{'file':folder+'/cargo.png','frame':frame,'direction':direction}]
        else:
            im=tile(source(folder,'idle'),direction,0)
            exact=[{'file':folder+'/idle.png','frame':0,'direction':direction}]
        box=im.getchannel('A').getbbox();assert box and box[3]>150,(role,i,box)
        name=f'{role}_{i+1:02d}.png';im.save(a.out/name)
        records.append({'id':f'visual_fixture_{role}_{i+1:02d}','profession':role,'plot':plot,'mode':mode,'asset':name,'sha256':sha(a.out/name),'source':exact,'alpha_bbox':list(box),'pivot':[128,236],'canvas':[256,256],'representative_only':role=='logistics'})
sheet=Image.new('RGB',(1000,510),(42,47,47));draw=ImageDraw.Draw(sheet)
for j,role in enumerate(roles):
    r=next(v for v in records if v['profession']==role);x=(j%4)*250;y=(j//4)*255
    sprite=Image.open(a.out/r['asset']).convert('RGBA');sprite.thumbnail((210,210),Image.Resampling.LANCZOS)
    sheet.paste(sprite,(x+(250-sprite.width)//2,y+15),sprite)
    draw.text((x+12,y+230),role.upper()+(' (REPRESENTATIVE)' if role=='logistics' else ''),fill=(230,225,210))
sheet.save(a.out/'AT13_EIGHT_PROFESSION_CONTACT.jpg',quality=94)
assert Counter(v['profession'] for v in records)==Counter({k:5 for k in roles})
(a.out/'worker_packet.json').write_text(json.dumps({'status':'VISUAL_FIXTURE_ONLY','source_manifest_sha256':sha(AT/'manifest.json'),'sources':sources,'records':records,'count':40,'canonical_professions':list(roles),'logistics_limit':'Representative forestry transport pose; no exact logistics uniform. Artifact is a craft activity, not a canonical standalone profession.','walk_limit':'Only mining and forestry have authored walk; still renders do not prove animation.'},indent=2))
print('IMPERIAL_WORKER_PACKET',len(records),list(roles),flush=True)
