"""R2 material compositor: actual authored cels in, layered candidate out."""
import argparse, hashlib, json, math, shutil
from pathlib import Path
from PIL import Image, ImageChops, ImageFilter, ImageOps, ImageDraw
HERE=Path(__file__).resolve().parent
PHASES=("charge","release","flight","contact","fade")
def read(p): return json.loads(p.read_text(encoding="utf-8"))
def write(p,v): p.write_text(json.dumps(v,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def bounded(x,lo,hi):
    if isinstance(x,bool) or not isinstance(x,(int,float)) or not math.isfinite(x) or not lo<=x<=hi: raise ValueError("invalid numeric value")
def validate(m):
    if m["schema"]!="tmb.studio.motion.v2" or set(m["phases"])!=set(PHASES): raise ValueError("schema")
    bounded(m["contact_window"],.08,.5); bounded(m["fade_window"],.08,.8)
    if m["travel_easing"] not in ("linear","smoothstep"): raise ValueError("easing")
    for phase in PHASES:
        p=m["phases"][phase]
        for f in ("halo","trail","core"): bounded(p[f],0,.35)
        k=p["keys"]; ts=[x["t"] for x in k]
        if len(k)<2 or ts[0]!=0 or ts[-1]!=1 or ts!=sorted(set(ts)): raise ValueError("key order")
        for x in k:
            bounded(x["t"],0,1); bounded(x["scale"],.5,1.3); bounded(x["alpha"],0,1); bounded(x["angle"],-.3,.3)
            if len(x["offset"])!=2: raise ValueError("offset")
            for v in x["offset"]: bounded(v,-16,16)
def gain(mask,g): return mask.point(lambda a:round(a*g))
def derive(cell,p,prev):
    a=cell.getchannel("A")
    halo=Image.new("RGBA",cell.size,(80,173,255,0))
    halo.putalpha(gain(ImageChops.subtract(a.filter(ImageFilter.GaussianBlur(7)),a),p["halo"]))
    trail=Image.new("RGBA",cell.size)
    if prev is not None:
        trail=prev.copy(); trail.putalpha(gain(trail.getchannel("A"),p["trail"]))
    hot=gain(ImageChops.multiply(ImageOps.grayscale(cell).point(lambda v:max(0,min(255,(v-165)*3))),a),p["core"])
    hero=ImageChops.add(cell.convert("RGB"),Image.merge("RGB",(hot,hot,hot))).convert("RGBA")
    hero.putalpha(a)
    return Image.alpha_composite(Image.alpha_composite(halo,trail),hero),halo,trail,hero
def apply(out,m):
    validate(m); path=out/"atlas.png"; backup=out/"atlas_base.png"
    if backup.exists(): raise ValueError("already composed")
    c=read(out/"candidate.json"); manifest=read(out/"manifest.json")
    if sha(path)!=manifest["atlas_sha256"]: raise ValueError("base hash")
    shutil.copyfile(path,backup)
    with Image.open(backup) as im: base=im.convert("RGBA")
    final=Image.new("RGBA",base.size); layers={k:Image.new("RGBA",base.size) for k in ("halo","trail","hero")}
    checks=[]
    for phase in PHASES:
        prev=None
        for f in c["phase_sources"][phase]["frames"]:
            x,y,w,h=f["region"]; cell=base.crop((x,y,x+w,y+h))
            composed,*parts=derive(cell,m["phases"][phase],prev); prev=cell
            final.paste(composed,(x,y))
            for k,part in zip(layers,parts): layers[k].paste(part,(x,y))
            checks.append({"phase":phase,"region":f["region"],"pixel_sha256":hashlib.sha256(composed.tobytes()).hexdigest()})
    final.save(path)
    for k,im in layers.items(): im.save(out/(k+"_layer.png"))
    sheet=Image.new("RGB",(6*210,10*210),(22,26,34)); d=ImageDraw.Draw(sheet)
    for n,phase in enumerate(PHASES):
        row=c["phase_sources"][phase]; fs=row["frames"]; size=round(row["display_width_px"])
        for b,bg in enumerate(((25,32,44),(214,203,185))):
            yy=(n*2+b)*210; d.rectangle((0,yy,sheet.width,yy+209),fill=bg)
            for j,f in enumerate((fs[0],fs[len(fs)//2],fs[-1])):
                x,y,w,h=f["region"]
                for k,src in enumerate((base,final)):
                    tile=src.crop((x,y,x+w,y+h)).resize((size,size),Image.Resampling.LANCZOS)
                    xx=(j*2+k)*210
                    sheet.paste(tile,(xx+(210-size)//2,yy+26),tile)
                    d.text((xx+5,yy+5),phase+(" V2" if k==0 else " R2"),fill="white" if b==0 else "black")
    sheet.save(out/"r2_source_comparison.png")
    c.update(studio_motion=m,source_revision=m["revision"],name_vi="Kiếm Vũ Hồi Phong — Studio R2",source_g3="DERIVED_MATERIAL_ART_PENDING",motion_status="R2_CANDIDATE")
    # Only this disposable Studio pilot opts into world pacing.
    c["studio_world_timing"] = True
    c["review_timeline"].update(contact_window_seconds=m["contact_window"],fade_window_seconds=m["fade_window"])
    c["phase_sources"]["fade"]["fade_seconds"]=m["fade_window"]
    write(out/"candidate.json",c)
    manifest.update(base_atlas_sha256=sha(backup),atlas_sha256=sha(path),motion=m,material_derivation="Derived halo/trail/hero; baked core, no native ADD or new master",derived_frames=checks,layers={k:sha(out/(k+"_layer.png")) for k in layers})
    write(out/"manifest.json",manifest)
    print("STUDIO_R2_COMPOSE_OK",len(checks),"ART=PENDING PVE=HOLD")
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("--out",type=Path,required=True);p.add_argument("--motion",type=Path,default=HERE/"motion.json");a=p.parse_args();apply(a.out,read(a.motion))
