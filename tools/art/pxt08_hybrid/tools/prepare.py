"""Build a production raster library from two original art sheets; no map."""
from pathlib import Path
import argparse, json, hashlib
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt, label
SPECS=[
 ("bamboo_full","AG03",260),("bamboo_young","AG03",180),("bamboo_lean","AG03",240),("plum_ancient","AG03",260),
 ("fern","AG03",91),("shrub","AG03",94),("meadow_tuft","AG03",82),("moss_shelf","AG02",168),
 ("red_bridge","AG05",205),("crane_stele","AG05",104),("stone_lantern","AG05",90),("riparian_reeds","AG04",105)]
TEX=[("meadow","AG01"),("forest","AG01"),("trail","AG01"),("pavers","AG01")]
def hash_file(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def build(props,ground,out):
 out.mkdir(parents=True,exist_ok=True)
 entries=[]
 def save(im,name,group,kind,height):
  path=out/(name+".webp");im.save(path,"WEBP",quality=94,method=6,exact=True)
  entries.append(dict(id=name,group=group,kind=kind,file=path.name,size=list(im.size),display_height=height,anchor=[.5,.94] if kind=="prop" else [.5,.5],sha256=hash_file(path),approval="PENDING_VISUAL"))
 atlas=Image.open(props).convert("RGBA")
 if atlas.size!=(1448,1086):raise ValueError("Unexpected sprite source size")
 xcuts=((0,365,724,1083,1448),(0,362,722,1090,1448),(0,385,725,1063,1448))
 ycuts=(0,362,702,1086)
 for i,(name,group,height) in enumerate(SPECS):
  r,c=divmod(i,4)
  im=atlas.crop((xcuts[r][c],ycuts[r],xcuts[r][c+1],ycuts[r+1]))
  v=np.array(im);a=v[:,:,3]
  # reject alpha-only specks and strongly contaminated edge RGB, retain soft foliage
  a=np.clip((a.astype(float)-10)*255/235,0,255).astype(np.uint8)
  components,n=label(a>15);sizes=np.bincount(components.ravel());sizes[0]=0
  a[(components>0)&(sizes[components]<5)]=0
  v[:,:,3]=a
  opaque=a>160
  if opaque.any():
   nearest=distance_transform_edt(~opaque,return_distances=False,return_indices=True)
   mask=(a<90)
   v[mask,:3]=v[nearest[0][mask],nearest[1][mask],:3]
  im=Image.fromarray(v,"RGBA"); bbox=im.getchannel("A").getbbox()
  assert bbox and min(bbox[2]-bbox[0],bbox[3]-bbox[1])>80,name
  im=im.crop(bbox)
  # maintain source resolution; safe neutral transparent padding for sampling
  padded=Image.new("RGBA",(im.width+20,im.height+20));padded.paste(im,(10,10))
  save(padded,name,group,"prop",height)
 tex=Image.open(ground).convert("RGB");assert tex.size==(1254,1254)
 for i,(name,group) in enumerate(TEX):
  r,c=divmod(i,2)
  im=tex.crop((c*627+8,r*627+8,(c+1)*627-8,(r+1)*627-8)).resize((512,512),Image.Resampling.LANCZOS)
  ar=np.asarray(im).astype(float).copy()
  # periodicize boundary strips, not full texture mirroring.
  for axis in (0,1):
   a=np.swapaxes(ar,0,axis); edge=(a[0]+a[-1])/2
   for k in range(24):
    weight=(1-k/24)**2
    a[k]=a[k]*(1-weight)+edge*weight;a[-1-k]=a[-1-k]*(1-weight)+edge*weight
  save(Image.fromarray(np.uint8(np.clip(ar,0,255))),name,group,"material",256)
 meta=dict(revision="PXT08_HYBRID_ART_FACTORY",art_only=True,map_composition=False,physical_activation=False,approval="PENDING_VISUAL",
  source_hashes={"props":hash_file(props),"grounds":hash_file(ground)},imagegen_scope="PVE_ENVIRONMENT_ASSETS_ONLY",
  preserved=[{"id":"AG02_ROCK_VARIANTS","reference":"PXT07 R2 e4d655e3","approval":"PRESERVE"},{"id":"AG05_PAVILION","reference":"PXT07 R2 e4d655e3","approval":"PRESERVE"}],assets=entries)
 (out/"registry.json").write_text(json.dumps(meta,indent=2)+"\n")
 return entries
if __name__=="__main__":
 p=argparse.ArgumentParser();p.add_argument("props",type=Path);p.add_argument("grounds",type=Path);p.add_argument("out",type=Path);a=p.parse_args()
 print("Built",len(build(a.props,a.grounds,a.out)),"assets")
