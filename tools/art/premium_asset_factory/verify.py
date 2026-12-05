"""Only publish four-direction assets which pass image and anchor checks."""
import pathlib,json,sys,hashlib
from PIL import Image,ImageDraw
p=pathlib.Path("premium_output")/sys.argv[1]
raw=json.loads((p/"raw_manifest.json").read_text());rejected=json.loads((p/"rejected.json").read_text())
accepted=[]
for asset in sorted({r["asset"] for r in raw}):
    rows=[r for r in raw if r["asset"]==asset]
    saved=[]
    try:
        assert {r["angle"] for r in rows}=={0,90,180,270} and len(rows)==4
        assert len({r["source_sha256"] for r in rows})==1
        for r in rows:
            im=Image.open(p/r["raw_file"]).convert("RGBA")
            mask=im.getchannel("A").point(lambda a:255 if a>=8 else 0)
            bb=mask.getbbox()
            assert bb and bb[0]>2 and bb[1]>2 and bb[2]<im.width-2 and bb[3]<im.height-2,("clipped",bb)
            assert mask.getextrema()==(0,255)
            bb=(bb[0]-2,bb[1]-2,bb[2]+2,bb[3]+2)
            cut=im.crop(bb);file=asset+"_"+str(r["angle"])+"_sprite.png";cut.save(p/file);saved.append(p/file)
            r.update(sprite=file,anchor_2x=[r["ground_anchor_2x"][i]-bb[i] for i in range(2)],sprite_sha256=hashlib.sha256((p/file).read_bytes()).hexdigest(),crop=list(bb))
        accepted.extend(rows)
    except Exception as e:
        rejected.append({"id":asset,"stage":"QA","reason":str(e)})
        for f in saved: f.unlink(missing_ok=True)
(p/"manifest.json").write_text(json.dumps({"sprites":accepted,"rejected":rejected},indent=2))
print("BATCH_QA",len(accepted)//4,"assets,",len(accepted),"sprites;",len(rejected),"rejected")
