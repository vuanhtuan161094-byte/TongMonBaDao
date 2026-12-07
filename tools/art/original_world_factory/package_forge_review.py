#!/usr/bin/env python3
"""Check actual Blender RGBA outputs and assemble a review sheet; no image generation."""
import sys, json, hashlib
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFont

root=Path(sys.argv[1]); manifest=json.loads((root/'forge_receipt.json').read_text())
for name,digest in manifest['hashes'].items():
    assert hashlib.sha256((root/name).read_bytes()).hexdigest()==digest,name
images=[Image.open(root/manifest['states'][state]['image']).convert('RGBA') for state in ('CLOSED','OPEN')]
assert all(list(im.size)==manifest['render_size'] for im in images)
for im in images:
    a=im.getchannel('A'); assert a.getextrema()==(0,255) and a.getbbox() is not None
assert ImageChops.difference(images[0].convert('RGB'),images[1].convert('RGB')).getbbox() is not None
assert manifest['scale']==1 and manifest['source_zone_meshes']==1343
# Identical crop for visual comparison, never independently recenter each state.
a,b=[im.getchannel('A').getbbox() for im in images]
box=(max(0,min(a[0],b[0])-16),max(0,min(a[1],b[1])-16),min(images[0].width,max(a[2],b[2])+16),min(images[0].height,max(a[3],b[3])+16))
fontpath='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
def font(n):
    try:return ImageFont.truetype(fontpath,n)
    except OSError:return ImageFont.load_default()
w,h=box[2]-box[0],box[3]-box[1]
W,H=2*w+90,h+210
sheet=Image.new('RGB',(W,H),'#f1eee4');d=ImageDraw.Draw(sheet)
d.text((24,18),'IMPERIAL LIVING ARCHITECTURE / FORGE',font=font(24),fill='#243d36')
d.text((25,52),'CI261 original workshop | same camera, anchor, native scale',font=font(15),fill='#56675d')
for i,state in enumerate(('CLOSED','OPEN')):
    x=24+i*(w+42);y=108
    d.text((x,79),state,font=font(20),fill='#264c40')
    d.rounded_rectangle((x-5,y-5,x+w+5,y+h+5),radius=8,fill='#dedfd0')
    crop=images[i].crop(box);sheet.paste(crop,(x,y),crop)
    if state=='OPEN':
        for socket in manifest['sockets']:
            u,v=socket['foot_px'];px=x+u-box[0];py=y+v-box[1]
            color='#aa3928' if socket['open_head_occluded'] else '#236f68'
            d.ellipse((px-12,py-12,px+12,py+12),fill=color,outline='#fffdf4',width=2)
            d.text((px,py),socket['id'][1:],font=font(12),anchor='mm',fill='white')
d.text((24,h+126),'OPEN markers: candidate art anchors, not runtime workers or capacity.',font=font(14),fill='#4a5e55')
d.text((24,h+151),'01 Hearth    02 Anvil    03 Bench    04 Material handling',font=font(14),fill='#4a5e55')
visible=sum(not s['open_head_occluded'] for s in manifest['sockets']);hidden=sum(s['closed_head_occluded'] for s in manifest['sockets'])
d.text((24,h+177),f'Head-ray visibility: CLOSED occluded {hidden}/4; OPEN visible {visible}/4. Visual owner review required.',font=font(14),fill='#4a5e55')
sheet.save(root/'forge_review.jpg',quality=94,subsampling=0)
check={'status':'RASTER_AND_HASH_CHECK_COMPLETE','image_sizes':[list(i.size) for i in images],'alpha_bounds':[list(a),list(b)],'same_crop':list(box),'closed_socket_heads_occluded':hidden,'open_socket_heads_visible':visible,'all_sockets_head_visibility_pass':visible==hidden==len(manifest['sockets']),'shadow_method':'state-dependent Cycles rendering; separate shadow masks not yet exported','review_sha256':hashlib.sha256((root/'forge_review.jpg').read_bytes()).hexdigest()}
(root/'forge_validation.json').write_text(json.dumps(check,indent=2)+'\n')
print(json.dumps(check),flush=True)
# Actual visual acceptance remains separate; retain outputs even if ray test needs correction.
assert check['all_sockets_head_visibility_pass'], 'One or more candidate anchor head rays require visual correction'
