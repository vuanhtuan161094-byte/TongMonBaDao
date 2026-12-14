"""Pack original raster output, generate periodic surfaces, one registry and review fixtures."""
import argparse, hashlib, json, math, random, re, shutil
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter
p=argparse.ArgumentParser();p.add_argument("--input",required=True);p.add_argument("--out",required=True)
a=p.parse_args();root=Path(a.input);out=Path(a.out);out.mkdir(parents=True,exist_ok=True)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def save_json(p,j):p.write_text(json.dumps(j,indent=2,ensure_ascii=False))
def periodic_field(size,cells,rng):
    src=Image.new("L",(cells,cells));src.putdata([rng.randrange(256) for _ in range(cells*cells)])
    repeat=Image.new("L",(3*cells,3*cells))
    for y in range(3):
        for x in range(3):repeat.paste(src,(x*cells,y*cells))
    return repeat.resize((3*size,3*size),Image.Resampling.BICUBIC).crop((size,size,2*size,2*size))
def ground(realm):
    # 1024px periodic ground, hand-shaped brush details distributed by local ecology masks.
    rng=random.Random(7400+realm);N=1024
    fields=[periodic_field(N,c,rng) for c in (4,11,23,61,149)]
    fp=[f.load() for f in fields]
    # Bamboo litter / mountain slate and moss / moist marshy soil.
    colors=[((50,70,36),(101,120,65),(116,100,61)),((45,58,53),(91,107,82),(112,117,102)),((36,62,51),(75,103,76),(104,94,66))][realm-1]
    im=Image.new("RGB",(N,N));px=im.load()
    for y in range(N):
        for x in range(N):
            a,b,c,d,e=(f[x,y]/255 for f in fp)
            t=.58*a+.29*b+.13*c
            soil=max(0,min(.74,(.57*b+.28*c+.15*d-.46)*1.9))
            grain=(d-.5)*14+(e-.5)*6
            px[x,y]=tuple(max(0,min(255,round((lo*(1-t)+hi*t)*(1-soil)+s*soil+grain))) for lo,hi,s in zip(*colors))
    # Transparent physical brush strokes on the ground plane, no directional stripe pattern.
    overlay=Image.new("RGBA",(N,N));dr=ImageDraw.Draw(overlay)
    def stamp(x,y,pts,color,edge=None):
        for ox in (-N,0,N):
            for oy in (-N,0,N):
                if -13<=x+ox<=N+13 and -13<=y+oy<=N+13:
                    p=[(x+ox+a,y+oy+b) for a,b in pts]
                    dr.polygon(p,fill=color)
                    if edge:dr.line([p[0],p[1]],fill=edge,width=1)
    for _ in range(23500):
        x=rng.randrange(N);y=rng.randrange(N);m=fp[2][x,y]/255;macro=fp[1][x,y]/255
        if rng.random()>.20+.74*m:continue
        angle=rng.uniform(0,math.tau);cs=math.cos(angle);sn=math.sin(angle)
        length=rng.uniform(1.2,6.5);width=rng.uniform(.5,1.5)
        pts=[(-length*.35*cs,-length*.35*sn),(width*-sn,width*cs),(length*.65*cs,length*.65*sn),(width*.43*sn,-width*.43*cs)]
        if realm==1 and macro>.52 and rng.random()<.32:
            c=(155,125,61,rng.randint(34,100));edge=(71,62,33,85)
        elif realm==2 and macro>.56 and rng.random()<.32:
            c=(153,158,139,rng.randint(30,91));edge=(65,77,70,94)
        elif realm==3 and macro>.50 and rng.random()<.28:
            c=(107,92,59,rng.randint(26,85));edge=(47,58,35,77)
        elif rng.random()<.23:
            c=(25,42,24,rng.randint(24,83));edge=None
        else:
            c=(*colors[1],rng.randint(27,97));edge=None
        stamp(x,y,pts,c,edge)
    # Larger but rare litter/stone flecks to keep a legible surface at 240%.
    for i in range(630):
        x=rng.randrange(N);y=rng.randrange(N)
        if fp[1][x,y]<137:continue
        a=rng.uniform(0,math.tau);cs=math.cos(a);sn=math.sin(a);l=rng.uniform(3.0,9.0);w=rng.uniform(1.3,2.9)
        pts=[(-l*.5*cs,-l*.5*sn),(-w*sn,w*cs),(l*.5*cs,l*.5*sn),(w*sn,-w*cs)]
        col=[(148,116,58,85),(150,154,137,86),(125,109,65,75)][realm-1]
        stamp(x,y,pts,col,(44,54,32,76))
    return Image.alpha_composite(im.convert("RGBA"),overlay)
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
        assert sha(directory/r["blend"])==r["blend_sha256"]
        img=Image.open(path).convert("RGBA");box=img.getbbox();assert box and min(box[0],box[1],img.width-box[2],img.height-box[3])>=1,(r["id"],box)
        img=img.crop(box);r["pivot"]=[round(r["anchor"][0]-box[0],3),round(r["anchor"][1]-box[1],3)]
        r["size"]=list(img.size);r["original_geometry"]=True;items.append((r,img))
    assert len({r["family"] for r,_ in items})==6
    registry["pages"]+=atlas(items,realm,0)+atlas(items,realm,1)
    registry["assets"] += [r for r,_ in items]
    profile=profiles[realm-1];profile["asset_ids"]=[r["id"] for r,_ in items]
    chunk=ground(realm);tile=chunk.resize((256,256),Image.Resampling.LANCZOS)
    tile_name=f"r{realm:02d}_ground.webp";tile.save(out/tile_name,lossless=True)
    name=f"r{realm:02d}_chunk.webp";chunk.save(out/name,lossless=True)
    registry["surfaces"].append({"realm":realm,"tile":tile_name,"chunk":name,"width":1024,"height":1024,"rgba8_bytes":4194304,"sha256":sha(out/name),"tile_sha256":sha(out/tile_name)})
    # Blender render contact sheet: display real alpha-cropped source renders, not engine mockups.
    first=[(r,img) for r,img in items if r["rotation"]==0];sheet=Image.new("RGB",(1200,840),(43,54,52));draw=ImageDraw.Draw(sheet)
    for i,(r,img) in enumerate(first):
        x=(i%3)*400;y=(i//3)*420
        thumb=img.copy();ratio=min(365/thumb.width,366/thumb.height,2.0);thumb=thumb.resize((max(1,round(thumb.width*ratio)),max(1,round(thumb.height*ratio))),Image.Resampling.LANCZOS)
        sheet.paste(thumb,(x+(400-thumb.width)//2,y+12+(366-thumb.height)//2),thumb)
        draw.text((x+14,y+388),r["family"],fill=(229,232,214))
    sheet.save(out/f"r{realm:02d}_blender_contact.png")
assert len({r["id"] for r in registry["assets"]})==len(registry["assets"])==33
assert len({r["family"] for r in registry["assets"]})==18
assert all(not m["physical_activation"] for m in profiles)
save_json(out/"registry.json",registry)
print("UWL_PACK",len(profiles),len(registry["assets"]),len(registry["pages"]),flush=True)
