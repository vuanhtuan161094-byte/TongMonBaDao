"""Package and verify actual research evidence, never imply production approval."""
import sys,pathlib,json,hashlib,math
from PIL import Image,ImageDraw
out=pathlib.Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
def digest(p):
 h=hashlib.sha256()
 with p.open("rb") as f:
  for b in iter(lambda:f.read(1048576),b""):h.update(b)
 return h.hexdigest()
allrows=[];thumbs=[];errors=[]
for d in sorted(x for x in out.iterdir() if x.is_dir()):
 p=d/"receipt.json"
 if not p.exists():continue
 rec=json.loads(p.read_text());validation=[];issues=[];groups=[]
 receipts={r["file"]:r for r in rec.get("renders",[])}
 for f in sorted(d.glob("*.png")):
  im=Image.open(f);a=im.getchannel("A") if im.mode=="RGBA" else None
  b=a.getbbox() if a else None
  touch=bool(b and (b[0]==0 or b[1]==0 or b[2]==im.width or b[3]==im.height))
  extrema=a.getextrema() if a else None
  rr=receipts.get(f.name,{})
  match=rr.get("sha256")==digest(f)
  if not b or extrema!=(0,255) or touch or not match:issues.append(f.name+": alpha, clipping or receipt checksum")
  validation.append({"name":f.name,"mode":im.mode,"size":list(im.size),"alpha_bounds":b,"alpha_extrema":extrema,"touch_border":touch,"receipt_sha_match":match,"subject_height_fraction":(b[3]-b[1])/im.height if b else None})
 for name in receipts:
  if not (d/name).is_file():issues.append("missing render "+name)
 for prefix,label in [("turn_","STATIC_TURNTABLE"),("anim_","SOURCE_ACTION"),("compare_base_","RESEARCH_AB_BASE"),("compare_premium_","RESEARCH_AB_PREMIUM")]:
  paths=sorted(d.glob(prefix+"*.png"))
  if len(paths)<2:continue
  if prefix=="anim_" and not rec.get("pose_changed"):continue
  imgs=[Image.open(x).convert("RGBA") for x in paths]
  if any(im.size!=imgs[0].size for im in imgs):issues.append(label+": inconsistent frame dimensions");continue
  g=d/(label+".gif")
  imgs[0].save(g,save_all=True,append_images=imgs[1:],duration=160 if prefix=="anim_" else 400,loop=0,disposal=2)
  with Image.open(g) as gif:gif_count=gif.n_frames;gif_size=list(gif.size);gif_loop=gif.info.get("loop")
  if gif_loop!=0 or gif_size!=list(imgs[0].size) or (prefix!="anim_" and d.name=="AT10" and gif_count!=len(imgs)):issues.append(label+": GIF mismatch")
  w,h=imgs[0].size;cols=4;atlas=Image.new("RGBA",(w*cols,h*math.ceil(len(imgs)/cols)))
  entries=[]
  for i,(im,f) in enumerate(zip(imgs,paths)):
   x=(i%cols)*w;y=(i//cols)*h;atlas.paste(im,(x,y))
   rr=receipts.get(f.name,{})
   entries.append({"source":f.name,"rect":[x,y,w,h],"ground_anchor_px":rr.get("anchor_px"),"anchor_semantics":rr.get("anchor_semantics","comparison_center")})
  atlas_path=d/(label+"_atlas.png");atlas.save(atlas_path)
  with Image.open(atlas_path) as saved:
   exact=all(saved.crop((e["rect"][0],e["rect"][1],e["rect"][0]+w,e["rect"][1]+h)).tobytes()==im.tobytes() for e,im in zip(entries,imgs))
  if not exact:issues.append(label+": saved atlas pixel mismatch")
  (d/(label+"_atlas.json")).write_text(json.dumps(entries,indent=2))
  groups.append({"label":label,"frames":len(paths),"gif_frames":gif_count,"gif_loop":gif_loop,"atlas_size":list(atlas.size),"atlas_pixel_exact":exact})
 for f in [d/"turn_00.png",d/"variant_dark_blue.png",d/"compare_base_00.png",d/"compare_premium_00.png"]:
  if f.exists():thumbs.append((d.name+" / "+f.stem,f))
 if d.name=="AT10":
  required={"STATIC_TURNTABLE":4,"RESEARCH_AB_BASE":4,"RESEARCH_AB_PREMIUM":4}
  found={g["label"]:g["frames"] for g in groups}
  if any(found.get(k)!=v for k,v in required.items()):issues.append("required AT10 comparison frames missing")
  if rec.get("source_sha256")!="1f5057a3ae14da11cec9073d06386680e8a60e95affbf617cd63c56087c3a7c6":issues.append("AT10 source digest mismatch")
  ab=rec.get("research_ab",{})
  if not ab.get("ground_anchor_world"):issues.append("measured AT10 anchor absent")
  base=[r for r in rec.get("renders",[]) if r["kind"]=="RESEARCH_AB_BASE"]
  premium=[r for r in rec.get("renders",[]) if r["kind"]=="RESEARCH_AB_PREMIUM"]
  if len(base)==len(premium)==4:
   for b,q in zip(base,premium):
    if b["angle_deg"]!=q["angle_deg"] or max(abs(a-c) for a,c in zip(b["anchor_px"],q["anchor_px"]))>.25:issues.append("A/B camera or ground anchor drift")
  errors.extend("AT10: "+i for i in issues)
 allrows.append({"id":d.name,"blender":rec.get("blender"),"mesh_count":len(rec.get("meshes",[])),"armature_count":len(rec.get("armatures",[])),"animation_status":rec.get("animation_status","PARTIAL"),"rgba":validation,"groups":groups,"technical_issues":issues})
if not any(r["id"]=="AT10" for r in allrows):errors.append("AT10 receipt missing")
if thumbs:
 w=400;h=432;cols=min(2,len(thumbs));sheet=Image.new("RGB",(w*cols,h*math.ceil(len(thumbs)/cols)),(39,43,52));draw=ImageDraw.Draw(sheet)
 for i,(label,p) in enumerate(thumbs):
  im=Image.open(p).convert("RGBA");im.thumbnail((w,w),Image.Resampling.LANCZOS);x=(i%cols)*w;y=(i//cols)*h;sheet.paste(im,(x+(w-im.width)//2,y+(w-im.height)//2),im);draw.text((x+10,y+410),label,fill=(240,240,240))
 sheet.save(out/"comparison.jpg",quality=94)
registry_path=out/"source_registry.json";runs_path=out/"model_runs.json"
registry=json.loads(registry_path.read_text()) if registry_path.is_file() else []
runs=json.loads(runs_path.read_text()) if runs_path.is_file() else []
downloaded=[r for r in registry if r.get("status")=="DOWNLOADED" and r.get("download_sha256") and r.get("models")]
rendered=[r["id"] for r in runs if r.get("status")=="RENDERED_REVIEW_PENDING" and any(a["id"]==r["id"] and not a["technical_issues"] for a in allrows)]
if not registry_path.is_file():errors.append("source registry missing")
if not runs_path.is_file():errors.append("model runs receipt missing")
gate="HOLD_NO_DOWNLOADED_MODELS" if not downloaded else ("HOLD_NO_VALID_EXTERNAL_RENDER" if not rendered else "HOLD_STYLE_AND_LICENSE_REVIEW")
review={"scope":"research only, not production approval","technical_evidence":"FAIL" if errors else "PASS","technical_errors":errors,"models":allrows,"sources_checked":len(registry),"external_models_downloaded":len(downloaded),"external_models_rendered":rendered,"external_source_gate":gate,"visual_review":"OWNER_REVIEW_REQUIRED","overall_visual_lab":"HOLD"}
(out/"technical_review.json").write_text(json.dumps(review,indent=2))
files=[p for p in sorted(out.rglob("*")) if p.is_file() and p.name!="SHA256SUMS.txt"]
with (out/"SHA256SUMS.txt").open("w") as f:
 for p in files:f.write(digest(p)+"  "+str(p.relative_to(out))+"\n")
print(json.dumps({k:review[k] for k in ("technical_evidence","technical_errors","external_source_gate","overall_visual_lab")}))
if errors:raise SystemExit("Technical evidence incomplete: "+"; ".join(errors))
