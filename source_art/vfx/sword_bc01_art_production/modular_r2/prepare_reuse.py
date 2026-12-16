from PIL import Image, ImageDraw
from pathlib import Path
import json, hashlib
R=Path(__file__).parent
R.joinpath('assets').mkdir(exist_ok=True)
sources=[
('ribbon','generated_images/exec-f3864e75-e909-4bf3-8e1c-f0d1a495ef4a.png'),
('core','generated_images/exec-97441f0f-51c8-481d-ae56-70f6a03a69e2.png'),
('mote','generated_images/exec-449820a3-c24e-46d0-bcac-c6a58085c5bd.png'),
('outer','generated_images/exec-fffff9ab-c526-40bc-81aa-239882a7fd8a.png'),
('inner','generated_images/exec-cb992db9-8091-4a32-9a4f-97310005f227.png'),
('contact','generated_images/exec-7eae14e1-6ff3-490a-a1e7-84faa2e885f2.png'),
('fracture','generated_images/exec-a3270695-d740-4b31-9822-8aed0986b766.png'),
('water','sword_factory/pack/modules/TR02.png'),
('fire','sword_factory/pack/modules/TR03.png'),
('slash','sword_factory/pack/modules/SL01.png'),
('water_hit','sword_factory/pack/modules/IM02.png'),
('fire_hit','sword_factory/pack/modules/IM03.png')]
cell=384
out=Image.new('RGBA',(cell*4,cell*3))
meta=[]
for i,(name,source) in enumerate(sources):
 p=Path(source);im=Image.open(p).convert('RGBA')
 b=im.getchannel('A').point(lambda v:255 if v>12 else 0).getbbox()
 if b: im=im.crop(b)
 im.thumbnail((cell-30,cell-30),Image.Resampling.LANCZOS)
 x=(i%4)*cell+(cell-im.width)//2;y=(i//4)*cell+(cell-im.height)//2
 out.paste(im,(x,y))
 meta.append({'id':name,'source':p.name,'source_sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'rect':[x,y,im.width,im.height],'cell':i})
out.save(R/'assets'/'reuse_atlas.png')
(R/'reuse_manifest.json').write_text(json.dumps(meta,indent=2))
print(out.size,'reused',len(meta))
