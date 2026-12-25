"""Lossless visible-pixel WebP and ground pivot per cel. No source frame interpolation."""
from pathlib import Path
from PIL import Image
import numpy as np,json,hashlib,sys
p=Path(sys.argv[1]);m=json.loads((p/"motion_manifest_raw.json").read_text())
sha=lambda x:hashlib.file_digest(x.open("rb"),"sha256").hexdigest()
stats={"source_png_bytes":0,"webp_bytes":0,"source_rgba_bytes":0,"cropped_rgba_bytes":0,"frames":0}
for clip in m["clips"].values():
 for row in clip["frames"]:
  raw=p/row["file"];assert sha(raw)==row["sha256"]
  im=Image.open(raw).convert("RGBA");box=im.getchannel("A").getbbox()
  assert box and min(box[0],box[1],im.width-box[2],im.height-box[3])>1,"clipped source sprite"
  x0,y0,x1,y1=box;box=(x0-2,y0-2,x1+2,y1+2)
  crop=im.crop(box);wp=raw.with_suffix(".webp")
  crop.save(wp,"WEBP",lossless=True,quality=90,method=4,exact=True)
  a=np.asarray(crop);b=np.asarray(Image.open(wp).convert("RGBA"));vis=a[...,3]>0
  assert np.array_equal(a[...,3],b[...,3]) and np.array_equal(a[vis],b[vis])
  stats["source_png_bytes"]+=raw.stat().st_size;stats["webp_bytes"]+=wp.stat().st_size
  stats["source_rgba_bytes"]+=im.width*im.height*4;stats["cropped_rgba_bytes"]+=crop.width*crop.height*4;stats["frames"]+=1
  row.update(raw_sha256=row["sha256"],file=wp.relative_to(p).as_posix(),sha256=sha(wp),crop=list(box),size=list(crop.size),anchor=[row["anchor"][0]-box[0],row["anchor"][1]-box[1]],visible_rgba_exact=True)
  raw.unlink()
m["codec_stats"]=stats;m["codec"]="WebP lossless trimmed, per-frame pivot"
(p/"motion_manifest.json").write_text(json.dumps(m,indent=2))
print("R5_CODEC_STATS",json.dumps(stats))
