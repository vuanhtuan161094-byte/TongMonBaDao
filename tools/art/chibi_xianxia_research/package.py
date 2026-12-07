import sys,pathlib,json,hashlib,math
from PIL import Image,ImageDraw
out=pathlib.Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
allrows=[];thumbs=[]
for d in sorted(x for x in out.iterdir() if x.is_dir()):
 p=d/"receipt.json"
 if not p.exists():continue
 rec=json.loads(p.read_text());validation=[]
 for f in sorted(d.glob("*.png")):
  im=Image.open(f);a=im.getchannel("A") if im.mode=="RGBA" else None
  b=a.getbbox() if a else None
  validation.append({"name":f.name,"mode":im.mode,"size":im.size,"alpha_bounds":b,"touch_border":bool(b and (b[0]==0 or b[1]==0 or b[2]==im.width or b[3]==im.height))})
 for prefix,label in [("turn_","STATIC_TURNTABLE"),("anim_","SOURCE_ACTION")]:
  paths=sorted(d.glob(prefix+"*.png"))
  if len(paths)<2:continue
  imgs=[Image.open(x).convert("RGBA") for x in paths]
  imgs[0].save(d/(label+".gif"),save_all=True,append_images=imgs[1:],duration=160 if prefix=="anim_" else 400,loop=0,disposal=2)
  w,h=imgs[0].size;cols=4;atlas=Image.new("RGBA",(w*cols,h*math.ceil(len(imgs)/cols)))
  entries=[]
  for i,(im,f) in enumerate(zip(imgs,paths)):
   x=(i%cols)*w;y=(i//cols)*h;atlas.paste(im,(x,y))
   if atlas.crop((x,y,x+w,y+h)).tobytes()!=im.tobytes():raise RuntimeError("atlas pixel mismatch")
   rr=next((r for r in rec["renders"] if r["file"]==f.name),{})
   entries.append({"source":f.name,"rect":[x,y,w,h],"ground_anchor_px":rr.get("anchor_px")})
  atlas.save(d/(label+"_atlas.png"));(d/(label+"_atlas.json")).write_text(json.dumps(entries,indent=2))
 for f in [d/"turn_00.png",d/"variant_dark_blue.png"]:
  if f.exists():thumbs.append((d.name+" / "+f.stem,f))
 allrows.append({"id":d.name,"blender":rec.get("blender"),"mesh_count":len(rec.get("meshes",[])),"armature_count":len(rec.get("armatures",[])),"animation_status":rec.get("animation_status","PARTIAL"),"rgba":validation})
if thumbs:
 w=384;h=416;cols=min(3,len(thumbs));sheet=Image.new("RGB",(w*cols,h*math.ceil(len(thumbs)/cols)),(39,43,52));draw=ImageDraw.Draw(sheet)
 for i,(label,p) in enumerate(thumbs):
  im=Image.open(p).convert("RGBA");x=(i%cols)*w;y=(i//cols)*h;sheet.paste(im,(x,y),im);draw.text((x+10,y+390),label,fill=(240,240,240))
 sheet.save(out/"comparison.jpg",quality=94)
(out/"technical_review.json").write_text(json.dumps({"scope":"research, not production approval","models":allrows,"visual_review":"PENDING"},indent=2))
files=[p for p in sorted(out.rglob("*")) if p.is_file() and p.name!="SHA256SUMS.txt"]
with (out/"SHA256SUMS.txt").open("w") as f:
 for p in files:
  h=hashlib.sha256()
  with p.open("rb") as src:
   for b in iter(lambda:src.read(1048576),b""):h.update(b)
  f.write(h.hexdigest()+"  "+str(p.relative_to(out))+"\n")
if not allrows or not any(r["id"]=="AT10" and len(r["rgba"])>=4 for r in allrows):raise SystemExit("AT10 actual render missing; inspect partial evidence")
