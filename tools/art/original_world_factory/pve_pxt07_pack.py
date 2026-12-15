"""Pack exact 3x art study and preserve source receipt; no map registry edit."""
import sys,json,hashlib
from pathlib import Path
from PIL import Image
out,review=map(Path,sys.argv[1:]);review.mkdir(parents=True,exist_ok=True)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
r=json.loads((out/"receipt.json").read_text())
assert r["art_only"] and not r["physical_activation"] and not r["map_composition"] and r["approval"]=="PENDING_VISUAL"
assert sha(out/"studio.png")==r["studio_sha256"] and sha(out/"studio.blend")==r["blend_sha256"]
im=Image.open(out/"studio.png").convert("RGB");w,h=r["dimensions"];assert im.size==(w*3,h*3)
chunks=[]
for y in range(0,h,240):
    for x in range(0,w,256):
        tw=min(256,w-x);th=min(240,h-y);tile=im.crop((x*3,y*3,(x+tw)*3,(y+th)*3))
        for lod in (0,1):
            t=tile if lod==0 else tile.resize((tw,th),Image.Resampling.LANCZOS)
            name=f"tile_{x}_{y}_{lod}.webp";t.save(review/name,lossless=True,method=0)
            chunks.append({"file":name,"lod":lod,"rect":[x,y,tw,th],"rgba8_bytes":t.width*t.height*4,"sha256":sha(review/name)})
r["chunks"]=chunks;(review/"registry.json").write_text(json.dumps(r,indent=2))
