from pathlib import Path
from PIL import Image
import numpy as np, cairosvg, hashlib, json, io, sys
D=Path(__file__).parent
src=Path(sys.argv[1]) if len(sys.argv)>1 else D/'AS48_FRONT_V2_illustration.png'
raw=Image.open(src).convert('RGBA'); a=np.array(raw); al=a[:,:,3]; a[al<16]=0; a[:,:,3][al>=250]=255
# Do not alter illustration proportions, facial features, grip or pose.
body=Image.fromarray(a,'RGBA')
# Fixed 1:1 vector geometry. Blade x=90; place x=232 so x=322 matches visible grip.
# Guard ends above the first finger; hand and exposed grip are original source pixels.
svg=(D/'jian_front_rigid.svg').read_bytes(); wp=Image.open(io.BytesIO(cairosvg.svg2png(bytestring=svg,output_width=720,output_height=2160))).convert('RGBA').resize((180,540),Image.Resampling.LANCZOS)
wp.save(D/'AS48_JIAN_RIGID.png')
x,y=232,216
layer=Image.new('RGBA',body.size); layer.alpha_composite(wp,(x,y)); comp=Image.alpha_composite(body,layer)
# The original handle and hand region must remain exactly as cleaned input.
# Finger region starts below y=758 (manually inspected crop).
assert np.array_equal(np.array(comp)[758:925,270:382],a[758:925,270:382])
# Safe padding; body is not resized. Provisional ground pivot is authoring-only.
canvas=Image.new('RGBA',(1536,1536)); offset=(159,132); canvas.alpha_composite(comp,offset)
canvas.save(D/'AS48_FRONT_MASTER_V2.png',optimize=True)
# Native-sized inspection strip: these are full-canvas previews, not runtime screenshots.
strip=Image.new('RGBA',(520,282),(40,48,61,255)); from PIL import ImageDraw
for size,cx in [(72,58),(96,175),(192,374)]:
 p=canvas.resize((size,size),Image.Resampling.LANCZOS); strip.alpha_composite(p,(cx-size//2,232-size)); ImageDraw.Draw(strip).text((cx-14,240),str(size)+'px',fill=(235,238,244))
strip.convert('RGB').save(D/'AS48_SCALE_REVIEW.png')
# Rigid blade mask is symmetric about its fixed axis; evaluate geometry, not brightness.
# Anti-alias discretization may produce subpixel differences on the raster.
m=np.array(wp)[:,:,3]; centers=[]
for yy in range(70,425):
 xs=np.flatnonzero(m[yy]>=128); centers.append((xs[0]+xs[-1])/2)
rec={'status':'STATIC_CANDIDATE_OWNER_REVIEW_OPEN','source_size':list(raw.size),'canvas_size':list(canvas.size),'weapon_asset':'original vector blade/guard inspired by AS48 source jian; original illustrated grip retained','weapon_placement_xy':[x,y],'axis_source_x':322,'axis_canvas_x':481,'blade_sample_rows':len(centers),'blade_mask_midpoint_minmax': [float(min(centers)),float(max(centers))],'blade_mask_midpoint_max_abs_dev_from_raster_axis':float(max(abs(np.array(centers)-89.5))),'grip_region_unchanged_after_cleanup':True,'body_transform':'translation only; alpha <16 zero and >=250 opaque','canvas_offset':list(offset),'provisional_ground_pivot':[756,1420],'runtime_acceptance':False,'owner_art_approval':False,'files':{}}
for p in [src,D/'jian_front_rigid.svg',D/'AS48_JIAN_RIGID.png',D/'AS48_FRONT_MASTER_V2.png',D/'AS48_SCALE_REVIEW.png',Path(__file__)]:
 data=p.read_bytes();rec['files'][p.name]={'bytes':len(data),'sha256':hashlib.sha256(data).hexdigest(),'git_blob_sha1':hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()}
(D/'receipt.json').write_text(json.dumps(rec,indent=2));print(json.dumps(rec,indent=2))
