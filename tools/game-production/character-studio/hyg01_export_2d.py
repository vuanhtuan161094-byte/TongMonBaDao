"""Reproduce isolated HYG01 clean six-cel sprite export. Requires Pillow, numpy, scipy.
Pass the exact original 1536x1024 RGBA source and output folder. Source binary
is not in Git; recover from the user package and verify SHA256 first.
"""
import sys, hashlib, json
from pathlib import Path
from PIL import Image
import numpy as np
from scipy.ndimage import distance_transform_edt
src,out=map(Path,sys.argv[1:]);out.mkdir(parents=True,exist_ok=True)
m=json.loads(Path(__file__).with_name("hyg01_2d_manifest.json").read_text())
sha=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
assert sha(src)==m["source_sha256"]
im=Image.open(src).convert("RGBA");assert im.size==(1536,1024)
frames=[];atlas=Image.new("RGBA",(1680,280))
for i,row in enumerate(m["output"]["frames"]):
    x,y,w,h=row["crop"];raw=im.crop((x,y,x+w,y+h));arr=np.array(raw)
    a=arr[:,:,3].astype(float)
    dist=distance_transform_edt(a<180);w=np.clip((6-dist)/4,0,1);w=w*w*(3-2*w)
    arr[:,:,3]=np.round(np.clip((a-12)/241,0,1)*255*w).astype("uint8")
    arr[arr[:,:,3]==0,:3]=0
    clean=Image.fromarray(arr,"RGBA")
    frame=Image.new("RGBA",(280,280));frame.paste(clean.resize((215,215),Image.Resampling.LANCZOS),(43,42))
    f=out/f"{i+1:02d}_{row['name']}_280.png";frame.save(f)
    assert sha(f)==row["sha256_280"],"Encoder/version or pixel mismatch"
    atlas.paste(frame,(i*280,0));frames.append(frame)
f=out/"HYG01_attack_atlas.png";atlas.save(f);assert sha(f)==m["output"]["atlas_sha256"]
frames[0].save(out/"HYG01_attack.apng",save_all=True,append_images=frames[1:],duration=[r["duration_ms"] for r in m["output"]["frames"]],loop=0,disposal=0,blend=0)
