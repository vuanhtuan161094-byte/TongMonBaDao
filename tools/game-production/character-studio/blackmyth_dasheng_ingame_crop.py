"""Prepare the single native RGBA sprite and actual ground pivot."""
from pathlib import Path
import json,sys,hashlib
from PIL import Image
out=Path(sys.argv[1]);p=out/"receipt.json";r=json.loads(p.read_text())
assert r["status"]=="STATIC_ALPHA_RENDERED"
im=Image.open(out/"dasheng_raw.png").convert("RGBA")
box=im.getchannel("A").getbbox()
assert box and box[2]-box[0]>20 and box[3]-box[1]>50
assert im.getchannel("A").getextrema()==(0,255)
im=im.crop(box);im.save(out/"dasheng.png")
a=[r["foot_pixel"][0]-box[0],r["foot_pixel"][1]-box[1]]
assert 0<=a[0]<=im.width and .7*im.height<=a[1]<=im.height+8,(a,im.size)
meta={"anchor":a,"size":list(im.size),"source_sha256":r["raw_png_sha256"],"sha256":hashlib.file_digest((out/"dasheng.png").open("rb"),"sha256").hexdigest(),"native_motion":False}
(out/"sprite.json").write_text(json.dumps(meta,indent=2))
