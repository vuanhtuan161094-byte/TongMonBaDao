import sys,pathlib,json,hashlib
from PIL import Image,ImageDraw
p=pathlib.Path("world_factory_output")/sys.argv[1];rows=json.loads((p/"raw.json").read_text())
assert len(rows)==8
for r in rows:
    im=Image.open(p/r["raw"]).convert("RGBA");mask=im.getchannel("A").point(lambda a:255 if a>=8 else 0);bb=mask.getbbox()
    assert bb and bb[0]>1 and bb[1]>1 and bb[2]<im.width-1 and bb[3]<im.height-1,(r,bb)
    assert mask.getextrema()==(0,255)
    name=r["asset"]+"_r"+str(r["rotation"])+".png";im.crop(bb).save(p/name)
    r["sprite"]=name;r["anchor_2x"]=[r["anchor_2x"][0]-bb[0],r["anchor_2x"][1]-bb[1]];r["sha256"]=hashlib.sha256((p/name).read_bytes()).hexdigest()
    assert (p/r["blend"]).is_file()
for a in {r["asset"] for r in rows}:assert {r["rotation"] for r in rows if r["asset"]==a}=={0,1,2,3}
(p/"manifest.json").write_text(json.dumps({"records":rows,"geometry":"original authored via Blender Python; no imported models","navigation":"not validated; landmarks only","camera":[50,26]},indent=2))
sheet=Image.new("RGB",(1280,760),"#cad7c4");d=ImageDraw.Draw(sheet)
for i,a in enumerate(sorted({r["asset"] for r in rows})):
    for r in [r for r in rows if r["asset"]==a]:
        im=Image.open(p/r["sprite"]);im.thumbnail((310,325),Image.Resampling.LANCZOS);x=320*r["rotation"];y=i*380
        sheet.paste(im,(x+(320-im.width)//2,y+36),im);d.text((x+10,y+10),a+" / "+str(r["rotation"]*90),fill="#334b40")
sheet.save(p/"review.jpg",quality=93)
print("ORIGINAL_SPRITES_PASS",len(rows),flush=True)
