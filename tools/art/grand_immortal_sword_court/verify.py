import pathlib,json,sys,hashlib
from PIL import Image,ImageDraw
p=pathlib.Path("sword_output")/sys.argv[1];rows=json.loads((p/"raw.json").read_text())
expected=28 if p.name in ("jian","crystal","flame") else 4
assert len(rows)==expected
assets=sorted({r["asset"] for r in rows})
for asset in assets:
    rr=[r for r in rows if r["asset"]==asset]
    assert len(rr)==4 and {r["rotation"] for r in rr}=={0,1,2,3}
    for r in rr:
        im=Image.open(p/r["raw"]).convert("RGBA");mask=im.getchannel("A").point(lambda a:255 if a>=8 else 0);bb=mask.getbbox()
        assert bb and bb[0]>1 and bb[1]>1 and bb[2]<im.width-1 and bb[3]<im.height-1,(asset,bb)
        assert mask.getextrema()==(0,255)
        name=asset+"_r"+str(r["rotation"])+".png";im.crop(bb).save(p/name)
        r.update(sprite=name,anchor_2x=[r["anchor_2x"][0]-bb[0],r["anchor_2x"][1]-bb[1]],sha256=hashlib.sha256((p/name).read_bytes()).hexdigest())
        assert (p/r["blend"]).is_file()
        if r["nav"]:
            nav=json.loads((p/r["nav"]).read_text())
            assert nav["art_revision"]=="V3 premium polish"
            assert nav["v2_retention"]["all_v2_nodes_and_edges_retained"]
            assert nav["v2_retention"]["exact_slots"] and nav["v2_retention"]["exact_entry"]
            assert nav["v2_retention"]["footprint_unchanged"]
(p/"manifest.json").write_text(json.dumps({"records":rows,"camera":[50,26],"scope":"visual candidates only; no gameplay edits"},indent=2))
height=480 if len(assets)==1 else 220
sheet=Image.new("RGB",(1400,height*len(assets)),"#d0d9cd");d=ImageDraw.Draw(sheet)
for i,a in enumerate(assets):
    for r in [r for r in rows if r["asset"]==a]:
        im=Image.open(p/r["sprite"]);im.thumbnail((335,height-34),Image.Resampling.LANCZOS)
        x=r["rotation"]*350;y=i*height
        sheet.paste(im,(x+(350-im.width)//2,y+25),im);d.text((x+8,y+5),a+" / "+str(r["rotation"]*90),fill="#294336")
sheet.save(p/"review.jpg",quality=92)
# Exact game zoom references from actual source bake, not newly rendered concepts.
if len(assets)==1:
    r=next(r for r in rows if r["rotation"]==0);im=Image.open(p/r["sprite"])
    for z in (.34,1.,1.8):
        sz=tuple(max(1,round(v*z/2)) for v in im.size)
        cut=im.resize(sz,Image.Resampling.LANCZOS);ax,ay=r["anchor_2x"]
        # Exact game-scale viewport plus an unclipped full-asset close review.
        bg=Image.new("RGBA",(1280,720),"#a7baa1")
        bg.alpha_composite(cut,(round(640-ax*z/2),round(400-ay*z/2)))
        bg.convert("RGB").save(p/("zoom_%03d.jpg"%round(100*z)),quality=93)
        full=Image.new("RGBA",(max(1280,sz[0]+80),max(720,sz[1]+80)),"#a7baa1")
        full.alpha_composite(cut,((full.width-sz[0])//2,(full.height-sz[1])//2))
        full.convert("RGB").save(p/("zoom_%03d_full.jpg"%round(100*z)),quality=95)
print("SWORD_BATCH_QA_PASS",p.name,len(rows),flush=True)
