from pathlib import Path
from PIL import Image
import json,sys,hashlib
p=Path(sys.argv[1])
# Explicit aspect-fit preview, not claimed to be a phone runtime test.
im=Image.open(p/"dasheng_pve_boss_static.png").convert("RGB")
assert im.size==(1280,720)
w,h=844,390;im.thumbnail((w,h),Image.Resampling.LANCZOS)
screen=Image.new("RGB",(w,h),(12,12,12));screen.paste(im,((w-im.width)//2,(h-im.height)//2))
screen.save(p/"dasheng_boss_phone_aspect_fit.png")
if (p/"motion_manifest.json").is_file():
 m=json.loads((p/"motion_manifest.json").read_text())
 for clip in m["clips"].values():
  for row in clip["frames"]:
   q=p/row["file"];assert hashlib.file_digest(q.open("rb"),"sha256").hexdigest()==row["sha256"]
   alpha=Image.open(q).convert("RGBA").getchannel("A")
   box=alpha.getbbox();assert box and min(box[0],box[1],512-box[2],512-box[3])>1, str(q)
