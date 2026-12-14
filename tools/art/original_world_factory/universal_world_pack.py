"""Pack original raster output, generate periodic surfaces, one registry and review fixtures."""
import argparse, hashlib, json, math, random, re, shutil
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter
p=argparse.ArgumentParser();p.add_argument("--input",required=True);p.add_argument("--out",required=True)
a=p.parse_args();root=Path(a.input);out=Path(a.out);out.mkdir(parents=True,exist_ok=True)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def save_json(p,j):p.write_text(json.dumps(j,indent=2,ensure_ascii=False))
def ground(realm):
    # Periodic multiscale raster texture with deterministic original palette, not external image.
    rng=random.Random(4100+realm);N=256
    pal=[(91,119,70),(100,116,91),(80,111,96)][realm-1]
    waves=[(rng.randint(1,7),rng.randint(1,7),rng.random()*math.tau,rng.uniform(.7,3.5)) for _ in range(18)]
    im=Image.new("RGBA",(N,N));pix=im.load()
    for y in range(N):
        for x in range(N):
            v=sum(w*math.sin(math.tau*(fx*x+fy*y)/N+phase) for fx,fy,phase,w in waves)
            grain=2.5*math.sin(math.tau*(29*x+17*y)/N)
            pix[x,y]=tuple(max(0,min(255,round(c+v+grain))) for c in pal)+(255,)
    return im
def atlas(items,realm,lod):
    pages=[];im=None;x=y=2;row=0
    def page():
        nonlocal im,x,y,row
        im=Image.new("RGBA",(2048,2048));pages.append(im);x=y=2;row=0
    page()
    for record,img in items:
        scale=1 if lod==0 else .5
        if lod:img=img.resize((max(1,round(img.width*scale)),max(1,round(img.height*scale))),Image.Resampling.LANCZOS)
        w,h=img.size
        if x+w+2>2048:x=2;y+=row+4;row=0
        if y+h+2>2048:page()
        assert w+4<=2048 and h+4<=2048
        im.paste(img,(x,y))
        # Extruded two-pixel padding avoids neighboring sprite bleed.
        im.paste(img.crop((0,0,1,h)).resize((2,h)),(x-2,y))
        im.paste(img.crop((w-1,0,w,h)).resize((2,h)),(x+w,y))
        im.paste(img.crop((0,0,w,1)).resize((w,2)),(x,y-2))
        im.paste(img.crop((0,h-1,w,h)).resize((w,2)),(x,y+h))
        record.setdefault("lod",{})[str(lod)]={"page":f"r{realm:02d}_l{lod}_{len(pages)-1:02d}.webp","rect":[x,y,w,h],"scale":scale}
        x+=w+4;row=max(row,h)
    result=[]
    for i,img in enumerate(pages):
        # Crop only unused page rows/columns, round up to power-of-two.
        bbox=img.getbbox();w=2**math.ceil(math.log2(max(64,bbox[2]+2)));h=2**math.ceil(math.log2(max(64,bbox[3]+2)))
        name=f"r{realm:02d}_l{lod}_{i:02d}.webp"
        img.crop((0,0,w,h)).save(out/name,lossless=True)
        result.append({"file":name,"width":w,"height":h,"rgba8_bytes":w*h*4,"sha256":sha(out/name),"realm":realm,"lod":lod})
    return result
source=Path("godot/src/simulation/combat/hunting_map_v2.gd").read_text()
maps=json.loads(re.search(r"^const R24_REGIONS := (.*)$",source,re.M).group(1))
maps["hunt_r01"]={"name":"Thanh Trúc Lâm","realm":1}
profiles=[{"id":k,"name":v["name"],"realm":v["realm"],"state":"candidate_source" if v["realm"]<=3 else "HOLD","asset_ids":[],"physical_activation":False} for k,v in sorted(maps.items())]
assert len(profiles)==30
registry={"schema":"tmb.universal.world.art.v1","authority":"art_fixture_only","maps":profiles,"assets":[],"pages":[],"surfaces":[],"reuse":"original_world_factory/factory.py original geometry only","source_a":False}
for realm in (1,2,3):
    match=list(root.glob(f"**/r{realm:02d}/raw.json"))
    if not match:match=list(root.glob(f"**/raw.json"));match=[f for f in match if json.loads(f.read_text())[0]["realm"]==realm]
    assert len(match)==1,(realm,match)
    directory=match[0].parent;raw=json.loads(match[0].read_text());items=[]
    for r in raw:
        path=directory/r["raw"];assert sha(path)==r["sha256"]
        img=Image.open(path).convert("RGBA");box=img.getbbox();assert box and min(box[0],box[1],img.width-box[2],img.height-box[3])>=1,(r["id"],box)
        img=img.crop(box);r["pivot"]=[round(r["anchor"][0]-box[0],3),round(r["anchor"][1]-box[1],3)]
        r["size"]=list(img.size);r["original_geometry"]=True;items.append((r,img))
    assert len({r["family"] for r,_ in items})==6
    registry["pages"]+=atlas(items,realm,0)+atlas(items,realm,1)
    registry["assets"] += [r for r,_ in items]
    profile=profiles[realm-1];profile["asset_ids"]=[r["id"] for r,_ in items]
    tile=ground(realm);tile_name=f"r{realm:02d}_ground.webp";tile.save(out/tile_name,lossless=True)
    # Bake a 16x16-art-cell static surface sample from periodic raster. No collision or map coordinates.
    chunk=Image.new("RGBA",(1024,1024))
    for y in range(0,1024,256):
        for x in range(0,1024,256):chunk.paste(tile,(x,y))
    name=f"r{realm:02d}_chunk.webp";chunk.save(out/name,lossless=True)
    registry["surfaces"].append({"realm":realm,"tile":tile_name,"chunk":name,"width":1024,"height":1024,"rgba8_bytes":4194304,"sha256":sha(out/name),"tile_sha256":sha(out/tile_name)})
    # Blender render contact sheet: display real alpha-cropped source renders, not engine mockups.
    first=[(r,img) for r,img in items if r["rotation"]==0];sheet=Image.new("RGB",(1200,840),(43,54,52));draw=ImageDraw.Draw(sheet)
    for i,(r,img) in enumerate(first):
        x=(i%3)*400;y=(i//3)*420
        thumb=img.copy();thumb.thumbnail((365,366),Image.Resampling.LANCZOS)
        sheet.paste(thumb,(x+(400-thumb.width)//2,y+12+(366-thumb.height)//2),thumb)
        draw.text((x+14,y+388),r["family"],fill=(229,232,214))
    sheet.save(out/f"r{realm:02d}_blender_contact.png")
assert len({r["id"] for r in registry["assets"]})==len(registry["assets"])
save_json(out/"registry.json",registry)
print("UWL_PACK",len(profiles),len(registry["assets"]),len(registry["pages"]),flush=True)
