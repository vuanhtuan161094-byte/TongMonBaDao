"""Crop all layers together. Require four actual directions before accepting a component."""
import sys,json,pathlib,hashlib
import numpy as np
from PIL import Image
p=pathlib.Path("hybrid_output")/sys.argv[1];m=json.loads((p/"raw.json").read_text());accepted=[]
for name in sorted({r["id"] for r in m["records"]}):
    rows=[r for r in m["records"] if r["id"]==name];local=[];files=[]
    try:
        assert len(rows)==4 and {r["rotation"] for r in rows}=={0,1,2,3}
        for r in rows:
            im=Image.open(p/r["raw"]).convert("RGBA");a=np.asarray(im)[:,:,3];bb=Image.fromarray((a>=8).astype(np.uint8)*255).getbbox()
            assert bb and bb[0]>2 and bb[1]>2 and bb[2]<im.width-2 and bb[3]<im.height-2
            b=(bb[0]-2,bb[1]-2,bb[2]+2,bb[3]+2)
            depth=np.load(p/r["raw_depth"])["depth"];assert depth.shape==a.shape
            # Repair only antialias edge misses by a one-pixel depth neighbor; no invented surfaces.
            for _ in range(2):
                d=np.pad(depth,1,constant_values=-1e8);mx=np.maximum.reduce([d[1+dy:1+dy+a.shape[0],1+dx:1+dx+a.shape[1]] for dy,dx in ((-1,0),(1,0),(0,-1),(0,1))])
                sel=(a>=8)&(depth<-1e7)&(mx>-1e7);depth[sel]=mx[sel]
            depth[a<8]=-1e8
            assert np.count_nonzero((a>=128)&(depth<-1e7))==0
            stem=name+"_r"+str(r["rotation"]);out=p/(stem+".png");dep=p/(stem+"_depth.npz")
            im.crop(b).save(out);np.savez_compressed(dep,depth=depth[b[1]:b[3],b[0]:b[2]])
            files.extend([out,dep]);r.update(sprite=out.name,depth=dep.name,anchor_2x=[r["origin_2x"][0]-b[0],r["origin_2x"][1]-b[1]],sprite_sha256=hashlib.sha256(out.read_bytes()).hexdigest(),depth_sha256=hashlib.sha256(dep.read_bytes()).hexdigest());local.append(r)
        accepted.extend(local)
    except Exception as e:
        m["rejected"].append({"id":name,"reason":str(e)})
        for f in files:f.unlink(missing_ok=True)
(p/"manifest.json").write_text(json.dumps({"records":accepted,"rejected":m["rejected"],"camera":[50,26],"pixel_scale":2},indent=2))
print("HYBRID_QA",len(accepted)//4,"components",len(accepted),"directional sprites",m["rejected"],flush=True)
