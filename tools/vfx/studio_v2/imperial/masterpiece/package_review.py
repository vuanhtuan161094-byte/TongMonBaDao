"""Package actual Blender PNGs only. No art PASS; no runtime binding."""
import sys, json, hashlib, subprocess, shutil
from pathlib import Path
from PIL import Image, ImageDraw
out=Path(sys.argv[1]);frames=sorted((out/'rgba').glob('frame_*.png'));assert len(frames)==63
meta=json.loads((out/'render.json').read_text());assert meta['renderer']=='Blender Cycles CPU'
assert (out/'van_kiem_quy_tong.blend').stat().st_size>0
for mode,bg in [('dark',(13,25,32,255)),('light',(168,178,174,255))]:
    folder=out/mode;folder.mkdir(exist_ok=True)
    for i,path in enumerate(frames):
        im=Image.open(path);assert im.mode=='RGBA' and im.size==(960,540)
        canvas=Image.new('RGBA',im.size,bg);canvas.alpha_composite(im)
        canvas.convert('RGB').save(folder/('%03d.png'%i))
    subprocess.run(['ffmpeg','-v','error','-y','-framerate','24','-i',str(folder/'%03d.png'),'-c:v','libx264','-pix_fmt','yuv420p','-crf','18',str(out/(mode+'.mp4'))],check=True)
    subprocess.run(['ffmpeg','-v','error','-i',str(out/(mode+'.mp4')),'-f','null','-'],check=True)
    if mode=='dark':
        subprocess.run(['ffmpeg','-v','error','-y','-framerate','24','-i',str(folder/'%03d.png'),'-vf','fps=16,scale=768:-1:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse',str(out/'preview.gif')],check=True)
    sheet=Image.new('RGB',(960,540),bg[:3])
    for j,f in enumerate([8,24,36,47,49,59]):
        cell=Image.open(folder/('%03d.png'%f)).resize((320,180),Image.Resampling.LANCZOS)
        sheet.paste(cell,((j%3)*320,(j//3)*180))
    sheet.save(out/(mode+'_contact.png'))
    shutil.rmtree(folder)
# Compare the actual rendered hero with the existing illustrated Jian candidate.
# A comparison is evidence for owner review, never an automatic art PASS.
ref=Path('godot/assets/p3/baked_candidates/aschar48/AS48_KIEMTU_JIAN_CANDIDATE.png')
assert hashlib.sha256(ref.read_bytes()).hexdigest()=='8c9869ba06e39799c5eb3b6b2e3060284c04197abc034993b1831f1572c60285'
panel=Image.new('RGB',(1120,1050),(16,26,35));draw=ImageDraw.Draw(panel)
for i,(p,label) in enumerate([(ref,'Existing illustrated Jian (preserved)'),(out/'hero_review.png','New Blender geometry (review candidate)')]):
    im=Image.open(p).convert('RGBA');box=im.getchannel('A').getbbox();assert box
    im=im.crop(box)
    if i==0:im=im.rotate(180)
    im.thumbnail((490,940),Image.Resampling.LANCZOS)
    panel.paste(im,(i*560+(560-im.width)//2,60+(940-im.height)//2),im)
    draw.text((i*560+24,20),label,fill=(225,239,247))
panel.save(out/'hero_comparison.png')
meta.update({'source_commit':subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip(),
             'owner_art_gate':'PENDING','native_runtime':'NOT_EXECUTED','art_status':'REVIEW_CANDIDATE_ONLY',
             'sha256':{str(p.relative_to(out)):hashlib.sha256(p.read_bytes()).hexdigest() for p in out.rglob('*') if p.is_file()}})
(out/'manifest.json').write_text(json.dumps(meta,indent=2))
