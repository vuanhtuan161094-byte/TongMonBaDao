"""Compare actual native renders using an identical canvas and ground anchor."""
import pathlib,json,hashlib
import numpy as np
from PIL import Image,ImageDraw
out=pathlib.Path("calibration_output")
modes="ABCD";r=[json.loads((out/(m+".json")).read_text()) for m in modes]
assert len({x["geometry_sha256"] for x in r})==1
assert len({tuple(x["anchor_2x"]) for x in r})==1
assert len({tuple(x["size"]) for x in r})==1
images=[Image.open(out/(m+".png")).convert("RGBA") for m in modes]
for m,x in zip(modes,r):
    assert hashlib.sha256((out/(m+".png")).read_bytes()).hexdigest()==x["png_sha256"]
    assert hashlib.sha256((out/(m+"_depth.npz")).read_bytes()).hexdigest()==x["depth_sha256"]
a=np.array(images[0])[:,:,3]>=128
for i,im in enumerate(images):
    b=np.array(im)[:,:,3]>=128
    iou=float(np.count_nonzero(a&b)/max(1,np.count_nonzero(a|b)))
    assert iou>.985,iou
    r[i]["opaque_mask_iou_vs_A"]=iou
    x=np.load(out/"A_depth.npz")["depth"];y=np.load(out/(modes[i]+"_depth.npz"))["depth"]
    common=(x>-1e7)&(y>-1e7)
    assert common.any() and np.max(np.abs(x[common]-y[common]))<1e-5
    r[i]["common_depth_match"]=True
# Same union crop, same scale across four samples; no independently resized models.
boxes=[im.getbbox() for im in images];box=(max(0,min(v[0] for v in boxes)-12),max(0,min(v[1] for v in boxes)-12),min(images[0].width,max(v[2] for v in boxes)+12),min(images[0].height,max(v[3] for v in boxes)+12))
labels=["A | Original Cycles","B | 128 samples + OIDN","C | B + pigment and soft fill","D | C + subtle contact AO"]
for zoom in [.34,1,1.8]:
    w=max(1,round((box[2]-box[0])*zoom/2));h=max(1,round((box[3]-box[1])*zoom/2))
    cellw=max(240,w+32);cellh=h+52
    sheet=Image.new("RGB",(cellw*2,cellh*2),(224,230,219));d=ImageDraw.Draw(sheet)
    for i,im in enumerate(images):
        x=i%2*cellw;y=i//2*cellh;crop=im.crop(box).resize((w,h),Image.Resampling.LANCZOS)
        sheet.paste(crop,(x+(cellw-w)//2,y+28),crop)
        d.text((x+12,y+8),labels[i],fill=(36,55,42))
    sheet.save(out/("comparison_%03d.jpg"%round(zoom*100)),quality=95)
(out/"comparison_report.json").write_text(json.dumps({"status":"technical comparison PASS; art approval pending","shared_crop_2x":box,"variants":r},indent=2))
print("COMPARISON_PASS")
