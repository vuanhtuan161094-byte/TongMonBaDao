#!/usr/bin/env python3
# Actual native-video crops and objective presence checks. No synthetic VFX and no art PASS.
import json, subprocess, sys, hashlib
from pathlib import Path
from io import BytesIO
from PIL import Image, ImageDraw, ImageChops, ImageFont
p=Path(sys.argv[1])
rows=[]
def frame(video,t):
    raw=subprocess.check_output(["ffmpeg","-v","error","-ss",f"{t:.4f}","-i",str(video),"-frames:v","1","-f","image2pipe","-vcodec","png","-"])
    return Image.open(BytesIO(raw)).convert("RGB")
beats=[.05,.15,.30,.50,.62,.74,.78,.80,.87,1.02,1.10,1.24]
for tag in ("maneki_dark","maneki_light","maneki_dark_close","maneki_light_close"):
    video=p/(tag+".mp4")
    receipt=p/(tag+"_receipt.json")
    if not video.exists() or not receipt.exists(): continue
    r=json.loads(receipt.read_text())
    probe=json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams","-show_format","-of","json",str(video)]))
    vs=next(x for x in probe["streams"] if x["codec_type"]=="video")
    assert (vs["width"],vs["height"])==(1280,720),vs
    assert vs["r_frame_rate"]=="60/1",vs
    closeup=tag.endswith("_close")
    baseline=frame(video,.10)
    sh=Image.new("RGB",(3*360,4*210+38),(21,25,33))
    d=ImageDraw.Draw(sh)
    d.text((12,12),tag+" / actual Compatibility movie / 1x crops; no game scene",fill="#ffffff")
    changed=[]
    for i,t in enumerate(beats):
        target=min(r["samples"],key=lambda x:abs(x["t"]-t))
        im=frame(video,t+r["lead_frames"]/60)
        im.save(p/(tag+"_t"+str(i+1).zfill(2)+".png"))
        cx,cy=target["center"]
        if closeup:
            cx=640+144*__import__("math").cos(__import__("math").radians(target["angle"]))
            cy=360+144*__import__("math").sin(__import__("math").radians(target["angle"]))
        x=max(0,min(1280-360,round(cx)-180)); y=max(0,min(720-180,round(cy)-90))
        crop=im.resize((360,202),Image.Resampling.LANCZOS).crop((0,11,360,191)) if closeup else im.crop((x,y,x+360,y+180))
        if closeup and i in (2,4,8):
            # Actual high-resolution closeup native render, crop only, no upscaling.
            w,h=(960,480) if i!=8 else (960,600)
            xx=max(0,min(1280-w,round(cx)-w//2)); yy=max(0,min(720-h,round(cy)-h//2))
            im.crop((xx,yy,xx+w,yy+h)).save(p/(tag+"_detail_"+str(i)+".png"))
        diff=ImageChops.difference(im,baseline).convert("L")
        active=sum(diff.histogram()[15:])
        changed.append({"t":t,"changed_pixels":active,"center":target["center"]})
        col=i%3;row=i//3
        sh.paste(crop,(col*360,38+row*210))
        d.text((col*360+8,38+row*210+184),f"{t:.2f}s",fill="#ffffff")
    sh.save(p/(tag+"_motion_sheet.png"))
    if max(x["changed_pixels"] for x in changed)<80:
        raise RuntimeError(tag+" no meaningful visible render")
    rows.append({"tag":tag,"size":[1280,720],"fps":60,"duration":float(probe["format"]["duration"]),"visible_samples":changed,"video_sha256":hashlib.sha256(video.read_bytes()).hexdigest(),"anchor_samples":len(r["anchor_errors"]),"max_anchor_error_px":r["max_anchor_error_px"]})
(p/"native_review.json").write_text(json.dumps({"scope":"actual native single rigid blade source tool","results":rows,"G3_full_skill":"HOLD","art":"MANUAL_OWNER_PENDING"},indent=2))
if len(rows)!=4: sys.exit(2)
