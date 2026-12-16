from PIL import Image
from pathlib import Path
import json, hashlib
r=Path(__file__).parent
items=json.loads((r/'reuse_manifest.json').read_text())
old=Image.open(r/'assets'/'reuse_atlas.png').convert('RGBA')
masters={p['file']:p for p in json.loads((r/'new_atlas_manifest.json').read_text())}
pick={'ribbon':('AT01_ENERGY.png',0,3),'core':('AT01_ENERGY.png',1,2),'mote':('AT01_ENERGY.png',2,0),'water':('AT07_ELEMENT.png',1,1),'fire':('AT07_ELEMENT.png',2,0),'slash':('AT07_ELEMENT.png',0,1)}
out=Image.new('RGBA',old.size);meta=[]
for i,item in enumerate(items):
 n=item['id'];x,y,w,h=item['rect']
 if n in pick:
  fn,row,col=pick[n];p=masters[fn];c=[c for c in p['cells'] if c['row']==row and c['column']==col][0]
  assert c['status']=='CANDIDATE'
  im=Image.open(r/'masters'/fn).convert('RGBA').crop(c['rect'])
  b=im.getchannel('A').point(lambda v:255 if v>12 else 0).getbbox()
  if b:im=im.crop(b)
  im.thumbnail((354,354),Image.Resampling.LANCZOS)
  item={'id':n,'source':fn,'source_sha256':p['sha256'],'source_cell':[row,col],'cell':i}
 else:im=old.crop((x,y,x+w,y+h))
 xx=(i%4)*384+(384-im.width)//2;yy=(i//4)*384+(384-im.height)//2
 out.paste(im,(xx,yy));item['rect']=[xx,yy,im.width,im.height];meta.append(item)
out.save(r/'mixed'/'assets'/'reuse_atlas.png');(r/'mixed'/'reuse_manifest.json').write_text(json.dumps(meta,indent=2))
