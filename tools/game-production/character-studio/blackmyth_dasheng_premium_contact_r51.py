from pathlib import Path
from PIL import Image,ImageDraw
import sys,json
p=Path(sys.argv[1]);m=json.loads((p/"motion_manifest.json").read_text())
keys=list(m["clips"]);sheet=Image.new("RGB",(960,260*len(keys)),(28,35,40));d=ImageDraw.Draw(sheet)
for j,key in enumerate(keys):
 rows=m["clips"][key]["frames"]
 d.text((12,j*260+10),key+" | "+m["clips"][key]["source"],fill="white")
 for i,k in enumerate([0,len(rows)//3,2*len(rows)//3,len(rows)-1]):
  row=rows[k];im=Image.open(p/row["file"]).convert("RGBA");im.thumbnail((228,210),Image.Resampling.LANCZOS)
  sheet.paste(im,(i*240+(240-im.width)//2,j*260+28+(210-im.height)//2),im)
  d.text((i*240+8,j*260+243),"Source frame "+str(row["source_frame"]),fill="white")
sheet.save(p/"R51_actual_sprite_contact.png")
