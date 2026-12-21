import sys,json,hashlib
from pathlib import Path
from PIL import Image
out,demo,refs=map(Path,sys.argv[1:])
dst=demo/"xcp_review";dst.mkdir(exist_ok=True)
r=json.loads((out/"receipt.json").read_text());assert r["status"]=="R2_RENDERED_PENDING_VISUAL"
meta={}
for row in r["frames"]:
    p=out/row["file"];assert hashlib.sha256(p.read_bytes()).hexdigest()==row["sha256"]
    im=Image.open(p).convert("RGBA");b=im.getchannel("A").getbbox()
    assert b and min(b[:2])>0 and b[2]<im.width and b[3]<im.height,(p,b)
    if p.stem=="r2_game" or p.stem.startswith("armed_"):
        im.save(dst/p.name);meta[p.stem]={"root":row["root"],"height":b[3]-b[1]}
for n in (48,49):
    p=refs/("AS%d"%n);m=json.loads((p/"manifest.json").read_text());a=p/"front.png"
    assert hashlib.sha256(a.read_bytes()).hexdigest()==m["directions"]["front"]["sha256"]
    im=Image.open(a).convert("RGBA").crop((0,0,280,280));im.save(dst/("AS%d.png"%n))
    b=im.getchannel("A").getbbox();meta["AS%d"%n]={"root":m["preview_root_px"],"height":b[3]-b[1]}
(dst/"meta.json").write_text(json.dumps(meta));(out/"native_inputs.json").write_text(json.dumps(meta,indent=2))
