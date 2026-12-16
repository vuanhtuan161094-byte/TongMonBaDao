"""Crop actual Blender RGBA output and retain a shared 0.5/0.70 ground pivot."""
import sys,json,math,hashlib
from pathlib import Path
from PIL import Image,ImageDraw
raw,out=map(Path,sys.argv[1:3]);out.mkdir(parents=True,exist_ok=True)
rows=json.loads((raw/"raw_receipt.json").read_text())
assert len(rows)==22
for r in rows:
    src=raw/r["file"]
    assert hashlib.sha256(src.read_bytes()).hexdigest()==r["raw_sha256"]
    im=Image.open(src).convert("RGBA")
    bb=im.getchannel("A").point(lambda a:255 if a>5 else 0).getbbox()
    assert bb is not None and bb[0]>0 and bb[1]>0 and bb[2]<im.width and bb[3]<im.height,(r["file"],bb)
    ax,ay=map(round,r["anchor"])
    left,top,right,bottom=bb
    half=max(ax-left,right-ax,1)+4
    # keep the pivot at 70 percent height, without clipping front-facing roots
    height=10*math.ceil(max((ay-top+4)/7,(bottom-ay+4)/3,2))
    anchor_y=height*7//10
    canvas=Image.new("RGBA",(half*2,height))
    canvas.paste(im.crop(bb),(half+left-ax,anchor_y+top-ay))
    target=out/r["file"];canvas.save(target,optimize=True)
    r["runtime_anchor"]=[.5,.70];r["size"]=list(canvas.size)
    r["sha256"]=hashlib.sha256(target.read_bytes()).hexdigest()
(out/"receipt.json").write_text(json.dumps({"ground_reuse":["meadow.webp","trail.webp","pavers.webp"],"props":rows},indent=2))
preview=Image.new("RGB",(1280,720),(53,68,54));draw=ImageDraw.Draw(preview)
for i,r in enumerate([x for x in rows if x["turn"]==0]):
    im=Image.open(out/r["file"]).convert("RGBA");im.thumbnail((280,290))
    x=160+(i%4)*320;y=310+(i//4)*360
    preview.paste(im,(x-im.width//2,y-im.height),im)
    draw.text((x-12,y+5),r["id"],fill=(238,230,203))
preview.save(out/"blender_contact.png")
