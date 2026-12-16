"""Generate anti-repeat variants from pinned PXT08 R1 materials, without replacing them."""
from pathlib import Path
import argparse,json,hashlib
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

N=256; G=4; CELL=N+2*G
MATERIALS={
 "meadow":(.62,.63,.72,(109,137,77)),
 "forest":(.69,.68,.63,(86,102,58)),
 "trail":(.74,.76,.77,(151,122,83)),
 "pavers":(.78,.80,.72,(118,122,101))}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def periodic(a):
 # Smooth global correction of the periodic boundary; no stretched seam strip.
 n,m=a.shape[:2];v=np.zeros_like(a,dtype=np.float64)
 v[0,:,:]=a[-1,:,:]-a[0,:,:];v[-1,:,:]=-v[0,:,:]
 edge=a[:,-1,:]-a[:,0,:];v[:,0,:]+=edge;v[:,-1,:]-=edge
 den=2*np.cos(2*np.pi*np.arange(n)/n)[:,None]+2*np.cos(2*np.pi*np.arange(m)/m)[None,:]-4
 den[0,0]=1
 vh=np.fft.fft2(v,axes=(0,1))/den[:,:,None];vh[0,0,:]=0
 return a-np.fft.ifft2(vh,axes=(0,1)).real
def build(src,dest):
 dest.mkdir(parents=True,exist_ok=True);records=[]
 for name,(macro,detail,saturation,tint) in MATERIALS.items():
  p=src/(name+".webp");im=Image.open(p).convert("RGB")
  assert im.size==(512,512)
  # Exclude the imperfect R1 border blend. Four genuinely different overlapping crops.
  variants=[];atlas=np.zeros((CELL*2,CELL*2,3),np.uint8)
  for i,(dx,dy) in enumerate(((28,28),(164,36),(36,164),(164,164))):
   a=np.array(im.crop((dx,dy,dx+320,dy+320)).resize((N,N),Image.Resampling.LANCZOS),dtype=float)
   a=periodic(a);low=gaussian_filter(a,(9,9,0),mode="wrap")
   high=a-low;mean=low.mean((0,1),keepdims=True)
   a=np.array(tint)[None,None,:]+(low-mean)*macro+high*detail
   gray=(a*np.array([.2126,.7152,.0722])).sum(2,keepdims=True)
   a=gray+(a-gray)*saturation
   # Palette blend: retain distinct material hues with no harsh repeating highlights.
   a=np.clip(a,0,255).astype(np.uint8)
   gutter=np.pad(a,((G,G),(G,G),(0,0)),mode="wrap")
   x=(i%2)*CELL;y=(i//2)*CELL;atlas[y:y+CELL,x:x+CELL]=gutter
   variants.append({"id":i,"source_crop":[dx,dy,320,320],"rect":[x+G,y+G,N,N]})
  output=dest/(name+"_variants.webp");Image.fromarray(atlas).save(output,"WEBP",quality=92,method=4)
  records.append({"id":name,"source":p.name,"source_sha256":sha(p),"file":output.name,"sha256":sha(output),"variants":variants,"atlas_size":[CELL*2,CELL*2]})
 receipt={"revision":"PXT08_R2_TERRAIN_READABILITY","art_only":True,"map_composition":False,"physical_activation":False,"approval":"PENDING_VISUAL","variants_per_material":4,"tile_size":N,"gutter":G,"materials":records,"scope":"isolated terrain laboratory; no R1 world layout or gameplay"}
 (dest/"registry.json").write_text(json.dumps(receipt,indent=2)+"\n")
if __name__=="__main__":
 p=argparse.ArgumentParser();p.add_argument("src",type=Path);p.add_argument("dest",type=Path);a=p.parse_args();build(a.src,a.dest)
