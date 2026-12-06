"""Assemble licensed accepted sprites only, without changing the game."""
import json,pathlib,hashlib,math
from PIL import Image,ImageDraw,ImageFont
P=pathlib.Path("premium_final");P.mkdir(exist_ok=True)
folder=pathlib.Path(__file__).parent
candidates=json.loads((folder/"candidates.json").read_text());plans=json.loads((folder/"site_plans.json").read_text())
sprites={};credits=[];rejected=[];allrows=[]
for path in sorted(pathlib.Path("premium_inputs").rglob("manifest.json")):
    m=json.loads(path.read_text())
    rejected+=m["rejected"]
    src=json.loads((path.parent/"sources.json").read_text());credits+=src
    for r in m["sprites"]:
        f=path.parent/r["sprite"];assert hashlib.sha256(f.read_bytes()).hexdigest()==r["sprite_sha256"]
        key=(r["asset"],r["angle"]);assert key not in sprites
        sprites[key]=(Image.open(f).convert("RGBA"),r);allrows.append(r)
ids=sorted({a for a,d in sprites})
assert ids,"no rendered models"
for a in ids: assert all((a,d) in sprites for d in (0,90,180,270))
sheet=Image.new("RGB",(1200,220*len(ids)),"#d7dfd4");draw=ImageDraw.Draw(sheet)
for i,a in enumerate(ids):
    for j,d in enumerate((0,90,180,270)):
        im,_=sprites[(a,d)];thumb=im.copy();thumb.thumbnail((280,185),Image.Resampling.LANCZOS)
        sheet.paste(thumb,(j*300+(300-thumb.width)//2,i*220+26),thumb);draw.text((j*300+10,i*220+8),f"{a} / {d}",fill="#243b35")
sheet.save(P/"four_directions.jpg",quality=90)
# Spread plots 12 tiles apart with open pedestrian space. These are design test layouts, not runtime footprint.
placements=[];coverage=[]
def rect(a,d,x,y):
    w,h=sprites[(a,d)][1]["envelope_tiles"]
    # MAP01 world y is negative Blender Y; rectangle extents unaffected.
    return x-w/2,y-h/2,x+w/2,y+h/2
def fits(r,other):
    return all(r[2]+.15<=q[0] or q[2]+.15<=r[0] or r[3]+.15<=q[1] or q[3]+.15<=r[1] for q in other)
for k,plan in enumerate(plans):
    cx=(k%5)*12;cy=(k//5)*12;local=[];objects=[];missing=[]
    arch=next((a for a in plan["arch"] if a in ids),None)
    if plan["arch"] and not arch: missing.append("architecture")
    def add(a,d,tx,ty):
        options=sorted([(x/2,y/2) for x in range(-10,11) for y in range(-10,11)],key=lambda p:(p[0]-tx)**2+(p[1]-ty)**2)
        for x,y in options:
            r=rect(a,d,cx+x,cy+y)
            if r[0]<cx-5.2 or r[2]>cx+5.2 or r[1]<cy-5.2 or r[3]>cy+5.2 or not fits(r,local):continue
            local.append(r);objects.append((a,d,cx+x,cy+y));return True
        return False
    if arch and not add(arch,(k%4)*90,0,-1.9):missing.append("architecture placement")
    for i,a in enumerate(plan["props"]):
        if a not in ids:missing.append(a);continue
        if not add(a,((k+i)%4)*90,(-2.6,0,2.6,-1.6,1.6)[i%5],2.7 if i<3 else 4.4):missing.append(a+" placement")
    placements+=objects
    coverage.append({"id":plan["id"],"title":plan["title"],"architecture":arch,"objects":objects,"missing":missing,"status":"candidate_complete" if not missing and objects else "partial"})
def render(zoom,center,size):
    W,H=size
    im=Image.new("RGBA",size,"#a8baa1");draw=ImageDraw.Draw(im)
    def proj(x,y):return W/2+25*zoom*((x-center[0])-(y-center[1])),H*.53+13*zoom*((x-center[0])+(y-center[1]))
    for x in range(-7,56):
        for y in range(-7,32):
            localx=(x+6)%12;localy=(y+6)%12
            road=localx in (0,11) or localy in (0,11)
            if road:tone=("#b9b9a5","#c1bfac","#c4c0af")[(x+y*7)%3]
            elif 1<=localx<=10 and 1<=localy<=10:tone=("#c8c6b2","#cfccbb","#d1cebb")[(x+y*7)%3]
            else:tone="#b5c3ab"
            pts=[proj(x-.5,y-.5),proj(x+.5,y-.5),proj(x+.5,y+.5),proj(x-.5,y+.5)]
            draw.polygon(pts,fill=tone,outline="#b6b9a8")
    for a,d,x,y in sorted(placements,key=lambda z:z[2]+z[3]):
        cut,r=sprites[(a,d)];point=proj(x,y);factor=zoom/2
        sz=tuple(max(1,round(v*factor)) for v in cut.size)
        ax,ay=r["anchor_2x"];im.alpha_composite(cut.resize(sz,Image.Resampling.LANCZOS),(round(point[0]-ax*factor),round(point[1]-ay*factor)))
    return im.convert("RGB")
for z in (.34,1.,1.8):render(z,(24,12),(1280,720)).save(P/f"map_{round(z*100):03d}.jpg",quality=92)
render(.50,(24,12),(1680,1000)).save(P/"overview.jpg",quality=92)
# Each worksite gets a close-up without fabricating missing assets.
gallery=Image.new("RGB",(1200,300*math.ceil(len(plans)/3)),"#d7dfd4");d=ImageDraw.Draw(gallery)
for k,plan in enumerate(plans):
    im=render(1.0,((k%5)*12,(k//5)*12),(400,270))
    x=(k%3)*400;y=(k//3)*300
    gallery.paste(im,(x,y+25));d.text((x+10,y+8),plan["title"]+" / "+coverage[k]["status"],fill="#273735")
gallery.save(P/"site_catalogue.jpg",quality=91)
missing_ids=sorted({r["id"] for r in candidates}-set(ids))
(P/"report.json").write_text(json.dumps({"status":"candidate_batch_review","requested":len(candidates),"accepted_models":ids,"missing_models":missing_ids,"sprites":len(allrows),"site_coverage":coverage,"rejections":rejected,"navigation":"not validated","native_web":"not tested","gameplay_changed":False},indent=2))
(P/"source_credits.json").write_text(json.dumps(credits,indent=2))
(P/"sprite_manifest.json").write_text(json.dumps(allrows,indent=2))
(P/"CREDITS.txt").write_text("\n".join(f'{r["title"]} by {r["author"]} ({r["page"]}), {r["license"]} ({r["license_url"]}). Modified: uniformly scaled, rotated, material adjustments, rendered to RGBA sprites.' for r in credits if r["id"] in ids))
print("FACTORY_REVIEW",len(ids),"models",len(allrows),"sprites",sum(x["status"]=="candidate_complete" for x in coverage),"/15 candidate sites; missing",missing_ids)
