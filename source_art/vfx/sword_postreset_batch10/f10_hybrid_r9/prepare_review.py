#!/usr/bin/env python3
"""Source RGBA QA only, not art approval or runtime proof."""
import sys,json,hashlib
from pathlib import Path
from PIL import Image,ImageDraw
root=Path(sys.argv[1])
allrows=[]
failed=False
for name in ("gather","ribbon","formation","knot","closure"):
    p=root/name
    if not (p/"receipt.json").exists():
        failed=True
        continue
    j=json.loads((p/"receipt.json").read_text())
    fixed=p/"rgba";fixed.mkdir(exist_ok=True)
    entries=[]
    for f in sorted(p.glob("cel_*.png")):
        im=Image.open(f).convert("RGBA")
        if j["alpha"]=="premultiplied":
            im.putdata([(min(255,round(r*255/a)),min(255,round(g*255/a)),min(255,round(b*255/a)),a) if a else (0,0,0,0) for r,g,b,a in im.getdata()])
        dest=fixed/f.name
        im.save(dest)
        a=im.getchannel("A")
        lo,hi=a.getextrema()
        bbox=a.point(lambda x:255 if x>=24 else 0).getbbox()
        entries.append({"file":str(dest.relative_to(root)),"alpha":[lo,hi],"bbox":bbox,"sha256":hashlib.sha256(dest.read_bytes()).hexdigest()})
    visible=[e for e in entries if e["bbox"]]
    if len(entries)!=j["frames"] or len(visible)<3 or any(e["alpha"][0]!=0 for e in entries):
        failed=True
    # shared canvas/anchor for each sequence, fixed scale; no per-pose crop/rescale.
    count=min(6,len(entries));indices=sorted(set(round(i*(len(entries)-1)/max(1,count-1)) for i in range(count)))
    panel=Image.new("RGB",(256*len(indices),2*256+32),(22,26,34));d=ImageDraw.Draw(panel)
    d.text((9,8),name+" / SOURCE ONLY / shared scale and anchor / top dark, bottom light",fill="white")
    for col,i in enumerate(indices):
        src=Image.open(root/entries[i]["file"]).convert("RGBA").resize((256,256),Image.Resampling.LANCZOS)
        for row,bg in enumerate(((25,32,44,255),(214,203,185,255))):
            tile=Image.new("RGBA",(256,256),bg);tile.alpha_composite(src);panel.paste(tile.convert("RGB"),(col*256,32+row*256))
            ImageDraw.Draw(panel).text((col*256+6,32+row*256+6),f'{j["samples"][i]["t"]:.3f}s',fill="white" if row==0 else "black")
    panel.save(root/(name+"_source_review.png"))
    (p/"rgba_manifest.json").write_text(json.dumps({"source":j,"files":entries,"status":"MANUAL_G3_PENDING","alpha_conversion":j["alpha"]},indent=2))
    allrows.append({"module":name,"frames":len(entries),"visible":len(visible),"alpha":j["alpha"],"renderer":j["renderer"]})
(root/"source_summary.json").write_text(json.dumps({"status":"TECHNICAL_SOURCE_BAKE_ONLY","G3":"PENDING","modules":allrows},indent=2))
if failed or len(allrows)!=5: sys.exit(1)
