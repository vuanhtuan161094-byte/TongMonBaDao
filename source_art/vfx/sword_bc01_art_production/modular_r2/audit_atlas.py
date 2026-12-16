from PIL import Image,ImageDraw
from pathlib import Path
import numpy as np,json,hashlib
r=Path(__file__).parent; out=[]
for p in sorted((r/'masters').glob('*.png')):
 im=Image.open(p).convert('RGBA');w,h=im.size;cells=[]
 for row in range(4):
  for col in range(4):
   rect=(round(col*w/4),round(row*h/4),round((col+1)*w/4),round((row+1)*h/4))
   a=np.asarray(im.crop(rect))[:,:,3];edge=np.concatenate([a[:3,:].ravel(),a[-3:,:].ravel(),a[:,:3].ravel(),a[:,-3:].ravel()])
   status='HOLD_SEAM' if np.any(edge>96) else ('HOLD_HALO' if np.any(edge>32) else 'CANDIDATE')
   cells.append({'row':row,'column':col,'rect':rect,'edge_gt96':int(np.sum(edge>96)),'edge_gt32':int(np.sum(edge>32)),'status':status})
 out.append({'file':p.name,'size':[w,h],'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'cells':cells})
 bg=Image.new('RGBA',im.size,'#252832');bg.alpha_composite(im);bg.thumbnail((750,750));bg.convert('RGB').save(r/'review'/(p.stem+'.jpg'))
 print(p.name, {status:sum(c['status']==status for c in cells) for status in ('CANDIDATE','HOLD_HALO','HOLD_SEAM')})
(r/'new_atlas_manifest.json').write_text(json.dumps(out,indent=2))
