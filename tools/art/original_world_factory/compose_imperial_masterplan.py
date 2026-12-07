#!/usr/bin/env python3
"""Review-only 144x128 composition from verified Imperial and original World Factory renders.
Run: python compose_imperial_masterplan.py --inputs /path/to/artifact_zips --out /path/to/output
Requires Pillow; no runtime or save input/output.
"""
import argparse, hashlib, io, json, math, random, zipfile
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter

P=argparse.ArgumentParser()
P.add_argument('--inputs',type=Path,required=True)
P.add_argument('--out',type=Path,required=True)
P.add_argument('--plan',type=Path,default=Path(__file__).with_name('masterplan_144x128.json'))
a=P.parse_args(); a.out.mkdir(parents=True,exist_ok=True)
plan=json.loads(a.plan.read_text()); zones=plan['zones']; parcels=plan['reference_parcels']
assert plan['grid']==[144,128] and len(zones)==9 and len(parcels)==16
for x,y,w,d in zones.values(): assert x>=0 and y>=0 and x+w<=144 and y+d<=128
for i,(x,y,w,d) in enumerate(zones.values()):
    for X,Y,W,D in list(zones.values())[i+1:]: assert x+w<=X or X+W<=x or y+d<=Y or Y+D<=y
sha=lambda b:hashlib.sha256(b).hexdigest()
W,H=7520,4320; OR=(3500,330)
def xy(x,y): return (round(OR[0]+25*(x-y)),round(OR[1]+13*(x+y)))
def corners(r):
    x,y,w,d=r; return [xy(x,y),xy(x+w,y),xy(x+w,y+d),xy(x,y+d)]
def center(r): return (r[0]+r[2]/2,r[1]+r[3]/2)
def font(size,bold=False): return ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf'%('-Bold' if bold else ''),size)
# Grass in the exact projection; all new texture and scenery placement is review-only.
rng=random.Random(261)
small=Image.new('RGB',(376,216)); pix=small.load()
for j in range(small.height):
    for i in range(small.width):
        v=5*math.sin(i*.11+j*.09)+4*math.cos(j*.14-i*.04)+rng.uniform(-5,5)
        pix[i,j]=tuple(round(c+v) for c in (137,155,109))
base=small.resize((W,H),Image.Resampling.BICUBIC).convert('RGBA'); draw=ImageDraw.Draw(base)
draw.polygon(corners([0,0,144,128]),fill=(145,163,115,255),outline=(94,111,81,255),width=8)
# Boundary, exact source-image primary road topology, and shared garden margins.
for r in plan['roads']: draw.polygon(corners(r),fill=(209,199,165,255),outline=(179,172,145,255),width=3)
for r in ([.8,.8,142.4,.65],[.8,126.55,142.4,.65],[.8,.8,.65,126.4],[142.55,.8,.65,126.4]): draw.polygon(corners(r),fill=(180,179,146,255))
# Southern river lies outside the design grid; visual approach only.
line=[xy(x,130.8+.55*math.sin(x*.19)) for x in range(-4,150)]
draw.line(line,fill=(62,111,116,255),width=82,joint='curve');draw.line(line,fill=(78,137,137,255),width=60,joint='curve')
for off in (-.6,.45): draw.line([xy(x,130.8+off+.55*math.sin(x*.19)) for x in range(-4,150)],fill=(134,174,162,255),width=2)
# Preserve the Dẫn Tiên Đài reservation without fabricating its missing asset.
r=parcels['guidance']; draw.polygon(corners(r),fill=(169,177,135,255),outline=(114,139,103,255),width=5)
draw.polygon(corners([r[0]+1,r[1]+1,r[2]-2,r[3]-2]),fill=(159,170,126,255),outline=(184,191,149,255),width=3)
# Verified source-image sprites. The whole-zone renders keep their true scale.
placements=[]; receipt={}; bank={}
def add(name,im,anchor,x,y,digest,source,depth=None):
    assert im.mode=='RGBA'; px,py=xy(x,y); placements.append((x+y if depth is None else depth,name,im,(round(px-anchor[0]),round(py-anchor[1]))))
    receipt.setdefault('placements',[]).append({'asset':name,'tile':[x,y],'source':source,'sha256':digest,'anchor_px':anchor,'size':list(im.size)})
for name in zones:
    path=a.inputs/f'imperial_{name}_CI261.zip'
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None; m=json.loads(z.read('manifest.json')); raw=z.read(m['image']); assert sha(raw)==m['image_sha256']; assert sha(z.read(m['blend']))==m['blend_sha256']
        assert all(abs(m['projection'][j][k]-plan['projection'][j][k])<.02 for j in range(2) for k in range(2))
        im=Image.open(io.BytesIO(raw)).convert('RGBA');im.load();x,y=center(parcels[name] if name in ('hall','gate') else zones[name]);add(name,im,m['anchor_px'],x,y,m['image_sha256'],path.name)
        receipt.setdefault('ci261',{})[name]={'zip_sha256':sha(path.read_bytes()),'image_sha256':m['image_sha256'],'blend_sha256':m['blend_sha256'],'mesh_objects':m['mesh_objects']}
for group in plan['scenery_artifacts']:
    path=a.inputs/f'imperial_inherited_{group}.zip'
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None
        for m in json.loads(z.read('manifest.json'))['records']:
            if m.get('rotation') not in (0,1,2,3): continue
            raw=z.read(m['sprite']);assert sha(raw)==m['sha256'];assert all(abs(m['projection'][j][k]-plan['projection'][j][k])<.02 for j in range(2) for k in range(2))
            im=Image.open(io.BytesIO(raw)).convert('RGBA');im.load();bank[m['asset'],m['rotation']]=(im,m['anchor_2x'],m['sha256'],path.name)
def decor(name,rot,x,y):
    im,anchor,digest,source=bank[name,rot];add(name,im,anchor,x,y,digest,source)
# These are candidate decorative placements, not a claim of exact old vegetation coordinates.
for spec in [('scripture_library',0,72,5),('cloudwatch_pagoda',0,55,12),('cloudwatch_pagoda',0,89,12),('peach_blossom_grove',1,89,28),('moon_lotus_pond',0,89,91),('rain_bridge',1,72,130.8)]: decor(*spec)
for x,y in [(56,7),(60,6),(84,6),(88,7),(54,23),(57,30),(86,33),(90,33),(55,105),(59,111),(86,111),(90,105),(56,122),(86,122)]:
    decor('bamboo_court' if (x+y)%3 else 'peach_blossom_grove',(x+y)%4,x,y)
for x in (8,23,38,56,87,105,121,136):
    decor('peach_blossom_grove' if x%2 else 'cloud_rockery',x%4,x,1)
for y in (15,34,51,69,90,111,123):
    decor('bamboo_court',y%4,1.5,y);decor('cloud_rockery' if y%2 else 'peach_blossom_grove',y%4,142.5,y)
for _,name,im,pos in sorted(placements,key=lambda p:p[0]):base.alpha_composite(im,pos)
# Crop to the actual plan composition envelope, retain exact projection in the receipt.
base=base.convert('RGB');draw=ImageDraw.Draw(base)
draw.rounded_rectangle((72,48,2330,250),radius=32,fill='#203b36');draw.text((112,76),'GRAND IMPERIAL LIVING SECT',font=font(72,True),fill='#f4dfaa');draw.text((114,170),'144 x 128 | CI 261 actual Blender renders | Design review',font=font(36),fill='#d5e4d5')
draw.rounded_rectangle((72,H-158,W-72,H-42),radius=22,fill='#203b36');draw.text((106,H-130),'Nine-zone placement reconstructed from original plan image. Dẫn Tiên Đài reserved. Individual parcel alignment and navigation not accepted.',font=font(35),fill='#f3e4c2')
base.save(a.out/'TMB_IMPERIAL_MASTERPLAN_144x128.jpg',quality=94,subsampling=0)
preview=base.copy();preview.thumbnail((3200,1900),Image.Resampling.LANCZOS);preview.save(a.out/'TMB_IMPERIAL_MASTERPLAN_PREVIEW.jpg',quality=94)
# Standalone reference footprint map, not a claim that the new geometry is aligned.
mapim=Image.new('RGB',(1840,1480),'#f2efe4');d=ImageDraw.Draw(mapim); scale=10; ox,oy=60,110
names={'cultivation':'Tu Luyện','hall':'Đại Điện','body_training':'Luyện Thể','residence':'Đệ Tử Xá','logistics':'Hậu Cần','manufacturing':'Chế Tạo','agroforestry':'Nông Lâm','gate':'Sơn Môn','mining':'Khai Khoáng'}
colors={'cultivation':'#98b8b1','hall':'#d5bd8d','body_training':'#bba9c9','residence':'#a6bc91','logistics':'#d1c8a4','manufacturing':'#d3ab88','agroforestry':'#a8c68e','gate':'#a4c8c7','mining':'#b6b39e'}
def box(r): x,y,w,h=r; return (ox+x*scale,oy+y*scale,ox+(x+w)*scale,oy+(y+h)*scale)
d.text((60,24),'144 × 128 — Quy hoạch khôi phục từ ảnh gốc',font=font(42,True),fill='#203b36')
d.rectangle(box([0,0,144,128]),fill='#e3e8d7',outline='#456653',width=3)
for name,r in zones.items():d.rounded_rectangle(box(r),radius=10,fill=colors[name],outline='#526a57',width=2); x,y,_,_=box(r);d.text((x+8,y+8),names[name],font=font(23,True),fill='#203b36')
for name,r in parcels.items():
    rect=box(r);d.rectangle(rect,fill='#f7f1e4',outline='#ad7f45' if name in ('talisman','formation') else '#456653',width=3);x,y,X,Y=rect;d.text(((x+X)/2,(y+Y)/2),name.replace('_',' '),font=font(20),fill='#203b36',anchor='mm')
for i,line in enumerate(['9 khu / 16 lô','Nguồn: ảnh masterplan gốc','Đọc lưới, không phải JSON gốc','Cụm CI261 chưa khớp từng lô','Guidance: giữ ô dự trữ','Chưa tích hợp / gameplay']):d.text((1530,126+52*i),line,font=font(18,i==0),fill='#203b36')
mapim.save(a.out/'TMB_IMPERIAL_RECONSTRUCTED_GRID.png');receipt['status']=plan['status'];receipt['source_ci']=plan['source_ci'];receipt['limits']=plan['limits'];(a.out/'composition_receipt.json').write_text(json.dumps(receipt,indent=2));print('COMPOSED',len(placements),'placements; 9 CI261, 16 reference parcels')
