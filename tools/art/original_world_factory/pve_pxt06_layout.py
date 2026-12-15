"""PXT06 independent R1 composition: authored landscape masks, no previous procedural pigment."""
import argparse,hashlib,json,math
from pathlib import Path
import numpy as np
from PIL import Image
W,H=1536,1024;X0,Y0=-192,-320;STEP=8;NX,NY=241,265
K=math.sqrt(50**2-26**2)*math.sqrt(2)/2
REV="PXT06_R1_ART_DIRECTION"
REG_SHA="c8b4f3fa8f79bcaf3476424756debbe7c58226a7cb49a4e419f8c7c4a4198aad"
# Artist-directed route, focal court and four asymmetrical habitat masses.
ROAD=[(-100,790),(175,705),(320,604),(500,592),(700,568),(930,574),(1140,507),(1350,435),(1610,370)]
BRANCH=[(725,568),(774,488),(815,429),(906,352),(1018,250)]
CREEK=[(175,-100,27),(196,70,36),(242,172,43),(201,265,31),(250,365,25),(286,445,34),(312,516,29),(320,604,32),(290,700,44),(245,805,38),(262,940,31),(206,1120,32)]
# A single memorable composition: reed pool west, bamboo ridge north,
# sunlit training meadow center and jade sanctuary east.
RIDGES=[(145,220,174,144,1.15),(480,110,255,120,1.55),(1190,135,230,130,1.22),(1450,265,137,215,1.32),(1370,935,170,154,.82),(100,950,150,130,.78)]
COURT=(825,405,82,48)
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def smooth(a):
    t=np.clip(a,0,1);return t*t*(3-2*t)
def field(u,v,pts):
    shape=np.broadcast_shapes(u.shape,v.shape);d=np.full(shape,1e12);w=np.zeros(shape)
    for p,q in zip(pts,pts[1:]):
        ax,ay=p[:2];bx,by=q[:2];dx,dy=bx-ax,by-ay
        t=np.clip(((u-ax)*dx+(v-ay)*dy)/(dx*dx+dy*dy),0,1)
        dd=(u-ax-dx*t)**2+(v-ay-dy*t)**2
        if len(p)>2:w=np.where(dd<d,p[2]+(q[2]-p[2])*t,w)
        d=np.minimum(d,dd)
    return np.sqrt(d),w
def terrain(u,v):
    pd,_=field(u,v,ROAD);bd,_=field(u,v,BRANCH);rd,rw=field(u,v,CREEK)
    ridge=np.zeros(np.broadcast_shapes(u.shape,v.shape))
    for x,y,rx,ry,h in RIDGES:ridge+=h*np.exp(-2.6*(((u-x)/rx)**2+((v-y)/ry)**2))
    road=np.maximum(smooth((65-pd)/36),smooth((42-bd)/24))
    clear=smooth((1.16-np.sqrt(((u-720)/235)**2+((v-620)/150)**2))/.38)
    clear=np.maximum(clear,smooth((1.16-np.sqrt(((u-1100)/185)**2+((v-755)/105)**2))/.38))
    z=.70+ridge*(1-np.maximum(road,clear))+.028*np.sin(u*.028)*np.cos(v*.021)
    court=smooth((1.4-np.sqrt(((u-COURT[0])/COURT[2])**2+((v-COURT[1])/COURT[3])**2))/.5)
    z=z*(1-court)+.73*court
    basin=smooth((rw+23-rd)/30);z=z*(1-basin)+(.27+.03*np.sin(v*.03))*basin
    return z
def sample(a,u,v):
    x=np.clip((u-X0)/STEP,0,NX-1.001);y=np.clip((v-Y0)/STEP,0,NY-1.001);ix=np.floor(x).astype(int);iy=np.floor(y).astype(int);fx=x-ix;fy=y-iy
    return a[iy,ix]*(1-fx)*(1-fy)+a[iy,ix+1]*fx*(1-fy)+a[iy+1,ix]*(1-fx)*fy+a[iy+1,ix+1]*fx*fy
def author(base,source,out):
    out.mkdir(parents=True,exist_ok=True)
    assert sha(base/"registry.json")==REG_SHA
    reg=json.loads((base/"registry.json").read_text());assert len(reg["maps"])==30 and not any(m["physical_activation"] for m in reg["maps"])
    u,v=np.meshgrid(X0+np.arange(NX)*STEP,Y0+np.arange(NY)*STEP)
    z=terrain(u,v).astype("float32");assert np.isfinite(z).all();np.savez_compressed(out/"relief.npz",bed=z)
    w,h=(NX-1)*STEP,(NY-1)*STEP
    u,v=np.meshgrid(X0+np.arange(w,dtype="float32"),Y0+np.arange(h,dtype="float32"))
    pd,_=field(u,v,ROAD);bd,_=field(u,v,BRANCH);rd,rw=field(u,v,CREEK)
    edge=4*np.sin(u*.07+v*.024)+2*np.cos(v*.12-u*.06)
    road=np.maximum(smooth((57-pd+edge)/17),smooth((34-bd+edge*.6)/11))
    bank=smooth((rw+23-rd+edge)/20)
    woodland=np.zeros_like(road)
    for x,y,rx,ry,_ in RIDGES:woodland=np.maximum(woodland,np.exp(-1.4*(((u-x)/rx)**2+((v-y)/ry)**2)))
    woodland=np.maximum(woodland,smooth((rw+60-rd)/45)*.62)
    court=smooth((1.1-np.sqrt(((u-COURT[0])/COURT[2])**2+((v-COURT[1])/COURT[3])**2))/.16)
    mask=np.uint8(np.clip(np.stack((road,bank,woodland,court),axis=-1)*255,0,255))
    Image.fromarray(mask,"RGBA").save(out/"composition_mask.png")
    provenance=json.loads((source/"provenance.json").read_text())
    rec=dict(revision=REV,map_id="hunt_r01",physical_activation=False,authority="art_study_only",dimensions=[W,H],projection=[25,13,K],grid=[X0,Y0,STEP,NX,NY],bake_scale=3,source_registry_sha256=REG_SHA,approval="PENDING_VISUAL_R1",inherited_gameplay=False,legacy_prop_sprites=0,layout_kind="authored_ridge_stream_meadow",source_manifest_sha256=sha(source/"provenance.json"),source_asset_count=len(provenance["assets"]),relief_sha256=sha(out/"relief.npz"),mask_sha256=sha(out/"composition_mask.png"))
    (out/"source.json").write_text(json.dumps(rec,indent=2))
def pack(out,source,review):
    review.mkdir(parents=True,exist_ok=True)
    rec=json.loads((out/"source.json").read_text());receipt=json.loads((out/"scene_receipt.json").read_text())
    assert rec["revision"]==REV and receipt["art_only"] and not receipt["physical_activation"]
    assert receipt["terrain_sha256"]==sha(out/"terrain.png") and receipt["blend_sha256"]==sha(out/"terrain.blend")
    assert receipt["open_ground_footprint_proxy"]>=.70
    assert rec["source_manifest_sha256"]==sha(source/"provenance.json")
    im=Image.open(out/"terrain.png").convert("RGB");assert im.size==(W*3,H*3)
    chunks=[]
    for y in range(4):
        for x in range(6):
            tile=im.crop((x*768,y*768,(x+1)*768,(y+1)*768))
            for lod in (0,1):
                img=tile if lod==0 else tile.resize((256,256),Image.Resampling.LANCZOS)
                name=f"r01_{x}_{y}_l{lod}.webp";img.save(review/name,lossless=True,method=0)
                chunks.append(dict(file=name,lod=lod,rect=[x*256,y*256,256,256],rgba8_bytes=img.width*img.height*4,sha256=sha(review/name)))
    rec["chunks"]=chunks;rec["scene"]=receipt
    (review/"registry.json").write_text(json.dumps(rec,indent=2));(review/"provenance.json").write_bytes((source/"provenance.json").read_bytes())
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("mode",choices=["author","pack"]);p.add_argument("--base");p.add_argument("--source",required=True);p.add_argument("--out",required=True);p.add_argument("--review");a=p.parse_args()
    if a.mode=="author":author(Path(a.base),Path(a.source),Path(a.out))
    else:pack(Path(a.out),Path(a.source),Path(a.review))
