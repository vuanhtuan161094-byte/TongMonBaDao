"""Crop and validate actual render bytes; compose on MAP01 grid."""
import json, math, pathlib, hashlib
from PIL import Image, ImageDraw
P=pathlib.Path("pilot_output")
raw=json.loads((P/"raw_manifest.json").read_text())
assert len(raw)==8
assert {(r["asset"],r["angle"]) for r in raw}=={(a,d) for a in ("pavilion","house") for d in (0,90,180,270)}
sprites={}
for r in raw:
    im=Image.open(P/r["raw_file"]).convert("RGBA")
    mask=im.getchannel("A").point(lambda a:255 if a>=8 else 0)
    bb=mask.getbbox()
    assert bb and bb[0]>1 and bb[1]>1 and bb[2]<im.width-1 and bb[3]<im.height-1,(r,bb)
    assert mask.getextrema()==(0,255)
    cut=im.crop(bb)
    file=r["asset"]+"_"+str(r["angle"])+"_sprite.png"
    cut.save(P/file)
    r["sprite"]=file
    r["anchor_2x"]=[r["ground_anchor_2x"][0]-bb[0],r["ground_anchor_2x"][1]-bb[1]]
    r["sprite_sha256"]=hashlib.sha256((P/file).read_bytes()).hexdigest()
    r["crop"]=list(bb)
    sprites[(r["asset"],r["angle"])]=(cut,r)
sheet=Image.new("RGB",(1200,680),"#d8ded2")
d=ImageDraw.Draw(sheet)
for i,asset in enumerate(("pavilion","house")):
    for j,angle in enumerate((0,90,180,270)):
        im,_=sprites[(asset,angle)]
        thumb=im.copy()
        thumb.thumbnail((285,290),Image.Resampling.LANCZOS)
        sheet.paste(thumb,(j*300+(300-thumb.width)//2,i*340+22),thumb)
        d.text((j*300+14,i*340+10),asset+" / "+str(angle)+" deg",fill="#273735")
sheet.save(P/"four_directions.jpg",quality=90)
# Independent test map, no live building coordinates or Save writes.
placements=[("pavilion",0,5,5),("house",90,15,6),("house",180,6,16),("pavilion",270,16,17)]
occupied=[]
for asset,angle,x,y in placements:
    _,r=sprites[(asset,angle)]
    w,h=r["envelope_tiles"]
    rect=(x-w/2,y-h/2,x+w/2,y+h/2)
    for q in occupied:
        assert rect[2]<=q[0] or q[2]<=rect[0] or rect[3]<=q[1] or q[3]<=rect[1],(rect,q)
    occupied.append(rect)
for zoom in (0.34,1.0,1.8):
    im=Image.new("RGBA",(1280,720),"#aebda7")
    draw=ImageDraw.Draw(im)
    def proj(x,y):
        return (640+25*zoom*((x-10)-(y-10)),325+13*zoom*((x-10)+(y-10)))
    for x in range(0,23):
        for y in range(0,23):
            pts=[proj(x-.5,y-.5),proj(x+.5,y-.5),proj(x+.5,y+.5),proj(x-.5,y+.5)]
            tone=("#b9c4ac","#b4c0a9","#b7c2ad")[(x+y*7)%3]
            if x in (10,11) or y in (10,11): tone="#d0c8b4"
            draw.polygon(pts,fill=tone,outline="#a4b39f")
    for asset,angle,x,y in sorted(placements,key=lambda row:row[2]+row[3]):
        cut,r=sprites[(asset,angle)]
        point=proj(x,y);factor=zoom/2
        sz=(max(1,round(cut.width*factor)),max(1,round(cut.height*factor)))
        scaled=cut.resize(sz,Image.Resampling.LANCZOS)
        anchor=r["anchor_2x"]
        im.alpha_composite(scaled,(round(point[0]-anchor[0]*factor),round(point[1]-anchor[1]*factor)))
    im.convert("RGB").save(P/("map_%03d.jpg"%round(zoom*100)),quality=91)
(P/"manifest.json").write_text(json.dumps({"status":"BAKE_AND_STATIC_ASSEMBLY_PASS","sprites":raw,"placement_test":placements,"ground_envelope_non_overlap":True,"navigation":"not validated; conservative envelope only","gameplay_changed":False},indent=2))
print("REAL_MODEL_BAKE_STATIC_PASS 8/8, MAP01 projection, alpha, anchors, sandbox placements",flush=True)
