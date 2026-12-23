from pathlib import Path
from PIL import Image, ImageDraw,ImageFont
import hashlib,json, subprocess, numpy as np
import sys
P=Path(sys.argv[1]); base=P/'GM06_bake';r=json.loads((base/'receipt_bake.json').read_text());assert len(r['records'])==58
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',15); head=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',24); small=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',18)
size=128; labels=100; sheet=Image.new('RGB',(labels+12*size,55+6*(size+14)),(26,33,40));d=ImageDraw.Draw(sheet);d.text((labels+10,8),'SE | Front 3/4',font=head,fill=(240,244,248));d.text((labels+6*size+10,8),'NE | Rear 3/4',font=head,fill=(240,244,248))
for j,action in enumerate(r['clip_map']):
 y=55+j*(size+14);d.text((10,y+8),action.upper(),font=font,fill=(220,228,235))
 for i,direction in enumerate(('se','ne')):
  items=[x for x in r['records'] if x['action']==action and x['direction']==direction];assert len(items)==r['clip_map'][action][1];hashes=[]
  for k,x in enumerate(items):
   f=base/x['path'];a=Image.open(f).convert('RGBA');assert a.size==(256,256);bb=a.getchannel('A').getbbox();assert bb and all(v>0 for v in bb[:2]) and bb[2]<256 and bb[3]<256;hashes.append(hashlib.sha256(a.tobytes()).hexdigest());a=a.resize((size,size),Image.Resampling.LANCZOS);sheet.paste(a,(labels+(i*6+k)*size,y),a)
  assert len(set(hashes))==len(hashes),(direction,action)
sheet.save(P/'GM06_contact_sheet.png')
cell=256;pad=2;cols=8;atlas=Image.new('RGBA',(cols*(cell+pad*2),8*(cell+pad*2)),(0,0,0,0));regions={}
for k,x in enumerate(r['records']):
 pos=((k%cols)*(cell+pad*2)+pad,(k//cols)*(cell+pad*2)+pad);a=Image.open(base/x['path']).convert('RGBA');atlas.paste(a,pos);regions.setdefault(x['direction'],{}).setdefault(x['action'],[]).append({'frame':x['frame'],'rect':[pos[0],pos[1],cell,cell],'pivot':x['pivot'],'source_frame':x['source_frame'],'source_sha256':x['sha256']})
atlas.save(base/'GM06_candidate_atlas.webp',lossless=True,method=4)
a=Image.open(base/'GM06_candidate_atlas.webp').convert('RGBA');assert a.size==atlas.size
for x in r['records']:
 f=regions[x['direction']][x['action']][x['frame']];l,t,w,h=f['rect'];raw=np.array(Image.open(base/x['path']).convert('RGBA'));packed=np.array(a.crop((l,t,l+w,t+h)));assert np.array_equal(raw[:,:,3],packed[:,:,3]);mask=raw[:,:,3]>0;assert np.array_equal(raw[mask],packed[mask])
manifest={'schema':'tmb_monster_runtime_atlas_candidate_v1','id':'gm06_cerberus','species_id':None,'status':'CANDIDATE_UNASSIGNED','owner_approval':'pending','runtime_binding':False,'texture':'GM06_candidate_atlas.webp','texture_sha256':hashlib.sha256((base/'GM06_candidate_atlas.webp').read_bytes()).hexdigest(),'texture_size':list(a.size),'cell_size':[256,256],'pivot':[128,166],'directions':regions,'source_clip_mapping':r['clip_map'],'source_clip_ranges':r['clip_ranges'],'source_fps':r['fps'],'source_model_sha256':r['model_sha256'],'visual_contact_frame':'OPEN','mirror':'review_required','frame_count':58,'alpha_nonempty':58,'rect_pixel_parity':'PASS visible RGBA + exact alpha'};(base/'candidate_atlas.json').write_text(json.dumps(manifest,indent=2))
proc=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','1280x720','-r','30','-i','-','-an','-c:v','libx264','-pix_fmt','yuv420p','-movflags','+faststart',str(P/'GM06_Cerberus_sprite_motion.mp4')],stdin=subprocess.PIPE)
for action,(clip,n,loop) in r['clip_map'].items():
 duration=(r['clip_ranges'][clip][1]-r['clip_ranges'][clip][0])/r['fps'];cycle=max(1,round(duration*30));total=cycle*(2 if loop else 1)
 images={(di,k):Image.open(base/'frames'/di/action/f'{k:02d}.png').convert('RGBA').resize((512,512),Image.Resampling.NEAREST) for di in ('se','ne') for k in range(n)}
 for q in range(total):
  k=min(n-1,int((q%cycle)/cycle*n));im=Image.new('RGB',(1280,720),(27,34,42));dr=ImageDraw.Draw(im);dr.text((38,28),'GM06 | CERBERUS | BLENDER SPRITE REVIEW',font=head,fill=(237,245,248));dr.text((38,70),f'{action.upper()} / SOURCE: {clip} / {n} authored samples per direction',font=small,fill=(168,197,210))
  for j,di in enumerate(('se','ne')):
   a=images[di,k];im.paste(a,(64+j*640,130),a);dr.text((250+j*640,650),di.upper(),font=head,fill=(230,235,240))
  proc.stdin.write(np.array(im).tobytes())
proc.stdin.close();assert proc.wait()==0
print('58 verified frames, atlas bytes', (base/'GM06_candidate_atlas.webp').stat().st_size, 'sha',manifest['texture_sha256'])
