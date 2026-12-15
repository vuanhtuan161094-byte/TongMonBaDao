"""PXT05 R1 Gold Standard: new authored environment, independent of PXT04 raster art."""
import argparse, hashlib, json, math, random
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from pve_premium_terrain import W,H,X0,Y0,STEP,NX,NY,K,DESIGNS,BROOK,SCENIC,REG_SHA,Library,path_field,smooth,noise_field,sample

S=3
# Double terrain relief sampling density for continuous shoreline intersections.
STEP=8
NX,NY=241,265
def sample(a,u,v):
    # Local sampler deliberately uses PXT05's finer grid, not PXT04 globals.
    x=np.clip((u-X0)/STEP,0,NX-1.001);y=np.clip((v-Y0)/STEP,0,NY-1.001)
    ix=np.floor(x).astype(int);iy=np.floor(y).astype(int);fx=x-ix;fy=y-iy
    return a[iy,ix]*(1-fx)*(1-fy)+a[iy,ix+1]*fx*(1-fy)+a[iy+1,ix]*(1-fx)*fy+a[iy+1,ix+1]*fx*fy
REV="PXT05_R1_GOLD_STANDARD"
D=DESIGNS[1]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,obj): p.write_text(json.dumps(obj,indent=2),encoding="utf8")
def creek(v): return 20+5.2*np.sin(v*.017)+2.8*np.sin(v*.048)+1.3*np.sin(v*.087)
def relief(u,v):
    pd,_=path_field(u,v,D["path"]); bd,_=path_field(u,v,D["branch"])
    rd,_=path_field(u,v,BROOK)
    edge=np.maximum.reduce([np.broadcast_to(smooth((155-u)/155),np.broadcast_shapes(u.shape,v.shape)),
      np.broadcast_to(smooth((u-(W-150))/150),np.broadcast_shapes(u.shape,v.shape)),
      np.broadcast_to(smooth((155-v)/155),np.broadcast_shapes(u.shape,v.shape)),
      np.broadcast_to(smooth((v-(H-130))/130),np.broadcast_shapes(u.shape,v.shape))])
    z=.68+.023*np.sin(u*.014+v*.009)*np.cos(v*.021)+.19*edge
    trail=np.maximum(smooth((58-pd)/18),smooth((37-bd)/14))
    for cx,cy,rx,ry,_ in (D["clear"],D["extra"]):
        trail=np.maximum(trail,smooth((1.1-np.sqrt(((u-cx)/rx)**2+((v-cy)/ry)**2))/.25))
    z=z*(1-trail)+.68*trail
    cut=smooth((creek(v)+23-rd)/28)
    return z*(1-cut)+.405*cut

def author(lib,out):
    out.mkdir(parents=True,exist_ok=True)
    assert any(m["id"]=="hunt_r01" and not m["physical_activation"] for m in lib.reg["maps"])
    u,v=np.meshgrid(X0+np.arange(NX)*STEP,Y0+np.arange(NY)*STEP)
    bed=relief(u,v).astype("float32")
    assert np.isfinite(bed).all() and float(bed.max()-bed.min())<.55
    np.savez_compressed(out/"relief.npz",bed=bed)
    w,h=(NX-1)*STEP,(NY-1)*STEP
    n0=noise_field(w,h,13,5120); n1=noise_field(w,h,49,5121); n2=noise_field(w,h,180,5122); n3=noise_field(w,h,520,5123)
    u,v=np.meshgrid(X0+np.arange(w,dtype="float32"),Y0+np.arange(h,dtype="float32"))
    pd,_=path_field(u,v,D["path"]); bd,_=path_field(u,v,D["branch"]); rd,_=path_field(u,v,BROOK)
    # Landscape-scale coherent grass communities, not continuously mottled fog.
    a=smooth((n0+.25*n1-.51)/.22).astype("float32")
    b=smooth((n1+.18*n2-.60)/.16).astype("float32")*(1-a*.45)
    col=np.zeros((h,w,3),dtype="float32"); col[:]=(83,112,63)
    col+=a[...,None]*np.array([30,31,13],dtype="float32")
    col+=b[...,None]*np.array([-22,-12,-5],dtype="float32")
    col+=((n2-.5)*16+(n3-.5)*9)[...,None]
    # Distinct compacted earth core, irregular crisp shoulder, gravel transition.
    d=np.minimum(pd/(44+10*n1),bd/(22+7*n1))+(n1-.5)*.24+(n2-.5)*.21
    road=smooth((1.10-d)/.32).astype("float32")
    core=smooth((.75-d)/.36).astype("float32")
    soil=np.zeros_like(col);soil[:]=(151,129,91)
    soil+=core[...,None]*np.array([22,18,12],dtype="float32")
    soil+=((n1-.5)*12+(n2-.5)*19+(n3-.5)*16)[...,None]
    # Distinct packed dirt, exposed clay and weathered gravel along trail shoulders.
    clay=smooth((n1+.35*n2-.73)/.21)*road
    soil+=clay[...,None]*np.array([8,-7,-13],dtype='float32')
    col=col*(1-road[...,None])+soil*road[...,None]
    shoulder=smooth((1.18-d)/.17)*(1-road)
    col+=shoulder[...,None]*np.array([12,9,-4],dtype="float32")
    # Wet bank, mineral sand, riverbed visible through actual water geometry.
    shore=rd-creek(v)+(n2-.5)*6
    wet=smooth((16-shore)/20).astype("float32")
    sand=np.zeros_like(col);sand[:]=(107,108,75);sand+=((n2-.5)*17+(n3-.5)*12)[...,None]
    col=col*(1-wet[...,None])+sand*wet[...,None]
    base=Image.fromarray(np.uint8(np.clip(col,0,255)),"RGB"); pix=base.load()
    image=base.resize((w*S,h*S),Image.Resampling.BICUBIC)
    del col,soil,sand,u,v,a,b,pd,bd,rd,core,wet
    draw=ImageDraw.Draw(image,"RGBA"); rng=random.Random(51005)
    counts=dict(grass_tufts=0,leaf_litter=0,gravel=0,shore_stones=0)
    def line(points,c,width=1):
        draw.line([(round(x*S),round(y*S)) for x,y in points],fill=c,width=max(1,round(width*S)))
    def polygon(points,c):
        draw.polygon([(round(x*S),round(y*S)) for x,y in points],fill=c)
    def tint(c,delta,alpha):
        return tuple(max(0,min(255,round(x+y))) for x,y in zip(c,delta))+(alpha,)
    for i in range(84000):
        x=rng.randrange(8,w-8);y=rng.randrange(8,h-8)
        d0=float(d[y,x]); sh=float(shore[y,x]);c=pix[x,y]
        if sh<-4:continue
        if sh<8 or d0<1.16:
            if rng.random()>(.62 if sh<8 or d0>.83 else .23):continue
            l=rng.uniform(.8,3.7);e=rng.uniform(.45,.8)
            pts=[(x-l,y),(x-l*.5,y-l*e),(x+l*.35,y-l*e*.75),(x+l,y+.1*l),(x+.3*l,y+.6*l),(x-.6*l,y+.4*l)]
            polygon([(a+.4,b+.6) for a,b in pts],tint(c,(-39,-37,-28),170))
            polygon(pts,tint(c,(9,7,0) if i%3 else (-16,-14,-10),202))
            line(pts[:3],tint(c,(34,30,21),180),.36)
            counts["shore_stones" if sh<8 else "gravel"]+=1
        else:
            if rng.random()>.15+.68*float(n1[y,x])**1.6:continue
            if i%5==0:
                a0=rng.random()*math.tau; l=rng.uniform(3.1,7.5);cs,sn=math.cos(a0),math.sin(a0)
                pts=[(x-l*cs/2,y-l*sn/2),(x-.8*sn,y+.8*cs),(x+l*cs/2,y+l*sn/2),(x+.65*sn,y-.65*cs)]
                polygon(pts,tint(c,(47,20,-17),205));line([pts[0],pts[2]],tint(c,(59,32,0),165),.25)
                counts["leaf_litter"]+=1;continue
            for j in range(rng.randint(3,6)):
                a0=rng.uniform(-2.8,-.25);l=rng.uniform(2,5.5)
                xx=x+rng.uniform(-2.0,2.0); yy=y+rng.uniform(-.8,.8)
                tx=xx+math.cos(a0)*l;ty=yy+math.sin(a0)*l
                polygon([(xx-.35,yy),(xx+.45,yy),(tx,ty),(xx+.38*(tx-xx)-.35,yy+.38*(ty-yy))],tint(c,(-21,10,-15) if j%3 else (26,40,3),190))
            counts["grass_tufts"]+=1
    image.save(out/"pigment.png",compress_level=3)
    rec=dict(revision=REV,map_id="hunt_r01",physical_activation=False,authority="art_study_only",
       dimensions=[W,H],projection=[25,13,K],grid=[X0,Y0,STEP,NX,NY],bake_scale=S,
       focus=[810,380],source_registry_sha256=REG_SHA,material_counts=counts,
       relief_sha256=sha(out/"relief.npz"),pigment_sha256=sha(out/"pigment.png"),
       layout_kind="classic_open_training_field",approval="PENDING_VISUAL_R1",art_iteration="PXT05_R2_BLOCKER_REPAIR",
       inherited_gameplay=False,legacy_prop_sprites=0)
    dump(out/"source.json",rec)

def pack(out,review):
    review.mkdir(parents=True,exist_ok=True)
    rec=json.loads((out/"source.json").read_text())
    baked=json.loads((out/"scene_receipt.json").read_text())
    assert rec["revision"]==REV and not rec["physical_activation"]
    assert baked["terrain_sha256"]==sha(out/"terrain.png") and baked["blend_sha256"]==sha(out/"terrain.blend")
    assert baked["art_only"] and baked["legacy_prop_sprites"]==0 and baked["open_ground_footprint_proxy"]>=.70
    im=Image.open(out/"terrain.png").convert("RGB");assert im.size==(W*S,H*S)
    chunks=[]
    for y in range(4):
        for x in range(6):
            tile=im.crop((x*256*S,y*256*S,(x+1)*256*S,(y+1)*256*S))
            for lod in (0,1):
                img=tile if lod==0 else tile.resize((256,256),Image.Resampling.LANCZOS)
                name=f"r01_{x}_{y}_l{lod}.webp";img.save(review/name,lossless=True,method=0)
                chunks.append(dict(file=name,lod=lod,rect=[x*256,y*256,256,256],rgba8_bytes=img.width*img.height*4,sha256=sha(review/name)))
    rec["chunks"]=chunks;rec["scene"]=baked
    dump(review/"registry.json",rec)

if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("mode",choices=["author","pack"]);p.add_argument("--out",required=True);p.add_argument("--library");p.add_argument("--review");a=p.parse_args()
    if a.mode=="author":author(Library(a.library),Path(a.out))
    else:pack(Path(a.out),Path(a.review))
