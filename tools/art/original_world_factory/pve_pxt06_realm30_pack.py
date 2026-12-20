"""Web-oriented lossless RGB + quantized camera depth pack, and diagnostic cutouts."""
import sys,math,json,hashlib,shutil,subprocess
from pathlib import Path
import numpy as np
import OpenEXR, Imath
from PIL import Image
out,actor=map(lambda p:Path(p).resolve(),sys.argv[1:])
def sha(p):
    with open(p,"rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def depth(path):
    f=OpenEXR.InputFile(str(path))
    try:
        head=f.header();win=head["dataWindow"];w=win.max.x-win.min.x+1;h=win.max.y-win.min.y+1
        keys=list(head["channels"])
        dk=next((x for x in keys if x.endswith(".Depth.Z") or x.endswith(".Z") or x=="Z"),None)
        ik=next((x for x in keys if ".IndexOB." in x or x.endswith(".IndexOB") or x=="IndexOB" or x.endswith(".Object Index.X") or x=="Object Index.X"),None)
        assert dk and ik,(path,keys)
        read=lambda key:np.frombuffer(f.channel(key,Imath.PixelType(Imath.PixelType.FLOAT)),dtype=np.float32).reshape(h,w).copy()
        return read(dk),read(ik)
    finally:f.close()
info=json.loads((out/"bake_receipt.json").read_text())
master=Image.open(out/"approved_master.png").convert("RGB");rgb=np.asarray(master)
assert master.size==(1280,720) and sha(out/"approved_master.png")==info["master_png_sha256"]
full,idx=depth(out/"full_depth.exr");surface,sidx=depth(out/"surface_depth.exr")
assert full.shape==surface.shape==(720,1280)
valid=np.isfinite(full)&np.isfinite(surface)&(full>0)&(full<500)&(surface>0)&(surface<500)
assert valid.mean()>.99,valid.mean()
# Positive distance from camera; nearer opaque geometry hides actor pixels.
mask=valid&(full<surface-.055)
assert mask.sum()>5000,mask.sum()
near=float(min(full[valid].min(),surface[valid].min())-1);far=float(max(full[valid].max(),surface[valid].max())+1)
def encode(z):
    q=np.uint16(np.rint(np.clip((np.where(valid,z,far)-near)/(far-near),0,1)*65535))
    return np.stack(((q>>8).astype(np.uint8),(q&255).astype(np.uint8),mask.astype(np.uint8)*255),axis=-1)
runtime=out/"runtime";runtime.mkdir(exist_ok=True)
def transport(im,name,source=None):
    png=runtime/(name+".png");webp=runtime/(name+".webp")
    if source:shutil.copyfile(source,png)
    else:im.save(png,optimize=True)
    im.save(webp,lossless=True,quality=100,method=6,exact=True)
    assert np.array_equal(np.asarray(Image.open(webp).convert(im.mode)),np.asarray(im))
    chosen=min((png,webp),key=lambda p:p.stat().st_size)
    stats={"file":chosen.name,"png_bytes":png.stat().st_size,"webp_bytes":webp.stat().st_size,"bytes":chosen.stat().st_size,"sha256":sha(chosen),"pixel_exact":True}
    for p in (png,webp):
        if p!=chosen:p.unlink()
    return stats
beauty=transport(master,"beauty",out/"approved_master.png")
dp=transport(Image.fromarray(encode(full),"RGB"),"depth")
# Visible prop pixels copied exactly from approved RGB, not recolored/recomposed.
# These are diagnostic layers; overlapping and antialiased edges cannot be reconstructed
# as independent sprites from a single visible-pixel pass.
def cutout(name,m):
    a=np.dstack((rgb,m.astype(np.uint8)*255));p=out/(name+".png");Image.fromarray(a,"RGBA").save(p,optimize=True)
    return int(m.sum())
category=np.rint(np.nan_to_num(idx,nan=0,posinf=0,neginf=0)).astype(np.int32)
counts={"visible_props":cutout("visible_props_rgba",mask),
"vegetation":cutout("visible_vegetation_rgba",mask&(category==3)),
"architecture":cutout("visible_architecture_rgba",mask&(category==4)),
"other":cutout("visible_other_props_rgba",mask&~np.isin(category,[3,4])),
"water":cutout("visible_water_rgba",(category==2)&~mask)}
assert counts["vegetation"]>0 and counts["architecture"]>0,counts
if info["realm_profile"]["water"]:assert counts["water"]>0,counts
# Use an existing repository sprite only as a technical occlusion probe. No gameplay state.
sprite=Image.open(actor).convert("RGBA");bbox=sprite.getchannel("A").getbbox();assert bbox
sprite=sprite.crop(bbox);sprite=sprite.resize((max(1,round(sprite.width*70/sprite.height)),70),Image.Resampling.LANCZOS)
sprite.save(runtime/"actor.png",optimize=True);alpha=np.asarray(sprite.getchannel("A"))>127
aw,ah=sprite.size;yy=np.arange(ah)[:,None];slope=math.tan(info["elevation"])*info["unit_per_pixel"]
# Find both fully visible and partial cover using surface depth and the actual sprite silhouette.
# A probe is not a spawn point: nothing in canonical navigation or gameplay is modified.
openpos=[];partial=[]
for y in range(100,680,5):
    for x in range(aw//2+10,1280-aw//2-10,5):
        left=x-aw//2;top=y-ah
        if not valid[y-1,x] or mask[y-2:y+2,x-2:x+3].any() or int(round(float(sidx[y-1,x])))==2:continue
        foot=float(surface[y-1,x]);ad=foot-(ah-yy-.5)*slope
        m=mask[top:y,left:left+aw]&(full[top:y,left:left+aw]<ad-.055)&alpha
        ratio=float(m.sum()/alpha.sum())
        rec={"x":x,"y":y,"depth":foot,"expected_hidden_fraction":ratio}
        if .16<ratio<.72:partial.append(rec)
        elif ratio==0:openpos.append(rec)
assert partial and openpos,"no partial/open occlusion probes"
partial.sort(key=lambda q:abs(q["expected_hidden_fraction"]-.40))
def choose_spaced(seq,chosen):
    return next((q for q in seq if all(math.hypot(q["x"]-p["x"],q["y"]-p["y"])>150 for p in chosen)),None)
probes=[partial[0]]
q=choose_spaced(partial,probes)
if q:probes.append(q)
openpos.sort(key=lambda q:math.hypot(q["x"]-640,q["y"]-430))
q=choose_spaced(openpos,probes)
assert q;probes.append(q)
q=choose_spaced(openpos,probes)
if q:probes.append(q)
config={**info,"depth_near":near,"depth_far":far,"depth_quantization_step":(far-near)/65535,"actor_depth_slope":slope,"actor_dimensions":[aw,ah],"actor_source":str(actor).split("/godot/")[-1],"actor_source_sha256":sha(actor),"probes":probes,"beauty":beauty,"depth":dp,"visible_layer_pixels":counts,"runtime_transport_bytes":beauty["bytes"]+dp["bytes"]+(runtime/"actor.png").stat().st_size,"resident_rgba8_upper_bound":2*1280*720*4+aw*ah*4,"shadow_policy":"original exact beauty contains approved shadows; surface-only and visible cutouts diagnostic, no double-shadow or isolated physical shadow claim","web_status":"lossless transport and resident texture estimate only; not browser FPS/export","actor_scale":"70 px art-only probe, not gameplay sizing"}
(runtime/"registry.json").write_text(json.dumps(config,indent=2))
(out/"pack_receipt.json").write_text(json.dumps(config,indent=2))
print("GOLDEN_PACK",json.dumps({k:config[k] for k in ("candidate","visible_layer_pixels","runtime_transport_bytes","resident_rgba8_upper_bound","probes")}),flush=True)
