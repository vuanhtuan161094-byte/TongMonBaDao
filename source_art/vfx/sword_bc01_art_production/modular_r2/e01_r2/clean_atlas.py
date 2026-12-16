from PIL import Image
from pathlib import Path
import numpy as np, json, hashlib, sys
root=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parent.parent
out=Path(sys.argv[2]) if len(sys.argv)>2 else Path(__file__).resolve().parent/'atlas'
out.mkdir(parents=True,exist_ok=True)
def smooth(x): x=np.clip(x,0,1);return x*x*(3-2*x)
manifest=[]
for p in sorted((root/'masters').glob('*.png')):
 im=Image.open(p).convert('RGBA');w,h=im.size
 clean=Image.new('RGBA',(w,h));records=[]
 for row in range(4):
  for col in range(4):
   box=(round(col*w/4),round(row*h/4),round((col+1)*w/4),round((row+1)*h/4))
   a=np.array(im.crop(box));alpha=a[:,:,3].astype('float32');H,W=alpha.shape
   y,x=np.mgrid[0:H,0:W];dist=np.minimum(np.minimum(x,W-1-x),np.minimum(y,H-1-y))
   edge=alpha[dist<3];strip=alpha[dist<18]
   # Preserve any significant painted contour crossing the boundary. No reconstruction claim.
   hold=bool((edge>96).any())
   base=float(np.percentile(edge,80))
   # Technical removal of residual transparent fog and a 12px smooth gutter. Do not shift colors.
   cutoff=min(32,max(5,base+4))
   corrected=np.clip((alpha-cutoff)*255/(255-cutoff),0,255)*smooth(dist/12.)
   modified=a.copy();modified[:,:,3]=np.uint8(corrected+.5)
   modified[modified[:,:,3]==0,:3]=0
   high_before=int((alpha>128).sum());high_after=int((corrected>128).sum())
   # high alphas retained >90% in safe cell. Risk of losing strong contour near edge -> HOLD.
   retain=high_after/max(1,high_before)
   if retain<.90:hold=True
   status='HOLD_STRONG_SEAM' if hold else 'ALPHA_CLEAN_CANDIDATE'
   # Held cells intentionally blank in derived source atlas (original preserved).
   if not hold: clean.paste(Image.fromarray(modified,'RGBA'),box[:2])
   records.append(dict(row=row,column=col,rect=box,status=status,edge_before_max=int(edge.max()),edge_after_max=int(corrected[dist<3].max()),cutoff=cutoff,strong_alpha_retained=round(retain,4)))
 dest=out/(p.stem+'_clean.png');clean.save(dest,optimize=True)
 manifest.append(dict(source=p.name,source_sha256=hashlib.sha256(p.read_bytes()).hexdigest(),derived=dest.name,sha256=hashlib.sha256(dest.read_bytes()).hexdigest(),cells=records))
 print(p.name,len([r for r in records if r['status']=='ALPHA_CLEAN_CANDIDATE']),'candidate,',len([r for r in records if r['status']!='ALPHA_CLEAN_CANDIDATE']),'held')
(out/'manifest.json').write_text(json.dumps(manifest,indent=2))
