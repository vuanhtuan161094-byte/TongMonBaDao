#!/usr/bin/env python3
"""Private MAP01 source transport. No source bytes written to Git or CI artifacts.
Credentials and file IDs are injected into this process only; no public link sharing."""
import argparse, hashlib, io, json, os, re, zipfile
from pathlib import Path
from PIL import Image
import numpy as np
PINS={
 "native":("16043614847-map01-imperial-native-source.zip","680c3a868480a234984566e7e6a158bc15d4807f5239674f7ccaa1a439148168","godot/art/map01/imperial_native"),
 "living":("16046799898-map01-imperial-living-source.zip","dc96fa806de0897539722c041ea7e95be01e4e6a9ddeaf0a0aec2dda4bd2f414","godot/art/map01/imperial_native/living"),
 "runtime":("16045176946-map01-imperial-runtime.zip","1ac478774ce7c73b8e716e68a8ef21a4374b88978a5c02a3fa88f5807f9f71c1","godot/art/map01/imperial"),
 "routes":("16080549972-one-game-export-proof.zip","71a28edab15c320a06f54701c801f75f487a50e199e71bf5d5a81dde11d7626f",None)}
SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
FLOOR="ac604233febfcc0cbf4ab06da05d0949cf81691938bb52eca3ec50abb86fd625"
OVERLAY="995bfc420a30ab62f236d488f63953cc135a026fc81ec5b83882643fb7f6bee5"
def sha(b):return hashlib.sha256(b).hexdigest()
def checked(path,pin):
    b=path.read_bytes();assert sha(b)==pin,path.name;return b
def write(path,b):
    if path.exists():
        assert path.read_bytes()==b,("immutable destination conflict",path.name);return
    path.parent.mkdir(parents=True,exist_ok=True);path.write_bytes(b)
def fetch_private(root):
    # A service account shared as viewer with the four specific source files.
    # No general Drive browse, no secret logging, no change of permissions.
    from google.oauth2 import service_account
    from google.auth.transport.requests import AuthorizedSession
    cfg=json.loads(os.environ.pop("TMB_MAP01_DRIVE_SOURCE"))
    ids=cfg["files"]
    assert all(k in ids for k in PINS),"four private file IDs required"
    credentials=service_account.Credentials.from_service_account_info(cfg["service_account"],scopes=["https://www.googleapis.com/auth/drive.readonly"])
    with AuthorizedSession(credentials) as session:
        for key in list(PINS)+(["floor"] if ids.get("floor") else []):
            fid=ids[key];assert re.fullmatch(r"[A-Za-z0-9_-]{10,150}",fid)
            name,pin,_=PINS[key] if key!="floor" else ("FL02-image-mapping-pilot.png",FLOOR,None)
            with session.get("https://www.googleapis.com/drive/v3/files/"+fid,params={"alt":"media","supportsAllDrives":"true"},stream=True,timeout=(20,120)) as resp:
                if resp.status_code!=200:raise RuntimeError("Drive private read failed for "+key+" HTTP "+str(resp.status_code))
                b=bytearray()
                for chunk in resp.iter_content(1024*1024):
                    b.extend(chunk)
                    if len(b)>100*1024*1024:raise RuntimeError("unexpected private archive size")
            assert sha(b)==pin,("private source digest mismatch",key)
            write(root/name,bytes(b));print("PRIVATE_SOURCE_VERIFIED",key,len(b),flush=True)
def reconstruct_floor(root):
    # Reproduce the already-approved original from exact earlier public CI
    # review images. This is not new art; exact SHA is mandatory.
    em=checked(root/"EM-review.zip","9db08279893d0af928589c430d4ce8f831335180da18fc22051bd8046b3e19a9")
    fl=checked(root/"FL-review.zip","019ed16481a070a09d32515df6810c7fa7568c4e58ea1bf908b30a8279158077")
    with zipfile.ZipFile(io.BytesIO(em)) as z:b=z.read("EM01.png")
    assert sha(b)=="cd9c8ee5f660a795b39c628e3517209383474014178fcf775b9ece2fcf988268"
    scene=Image.open(io.BytesIO(b)).convert("RGB")
    with zipfile.ZipFile(io.BytesIO(fl)) as z:b=z.read("FL02_inlay.png")
    assert sha(b)=="94697dcbc20a27c50036fd1332145772fdb08dbedc382bf7e72c8eb1df4239f5"
    mask=Image.open(io.BytesIO(b)).convert("L")
    n=1024;u=np.array([20.06,10.45]);v=np.array([20.06,-10.45]);p0=np.array([640,361])-8*u+8*v;dx=u*16/n;dy=-v*16/n
    base=scene.transform((n,n),Image.Transform.AFFINE,(dx[0],dy[0],p0[0],dx[1],dy[1],p0[1]),resample=Image.Resampling.BICUBIC)
    a=np.asarray(base.convert("RGB"),dtype=np.float32)/255.
    yy,xx=np.mgrid[0:n,0:n].astype(np.float32);x=(xx/(n-1)-.5)*16;y=(.5-yy/(n-1))*16;r=np.hypot(x,y)
    def smooth(lo,hi,q):
        t=np.clip((q-lo)/(hi-lo),0,1);return t*t*(3-2*t)
    a=np.clip((a-.50)*1.12+.46,0,1);field=smooth(.03,.22,3.55-r)
    b=a*np.array([.85,.93,.91],dtype=np.float32);disk=a*np.array([.54,.67,.66],dtype=np.float32)
    b=b*(1-field[...,None]*.76)+disk*field[...,None]*.76
    rim=smooth(3.36,3.46,r)*(1-smooth(3.57,3.66,r))
    b=b*(1-rim[...,None]*.64)+(a*np.array([.87,.79,.62]))*rim[...,None]*.64
    motif=np.asarray(mask.resize((n,n),Image.Resampling.LANCZOS),dtype=np.float32)/255.
    contrast=np.where(r<1.36,1.04,.88);pale=np.clip(a*np.array([1.10,1.04,.87])+0.055,0,1);weight=np.clip(motif*contrast,0,.92)
    b=b*(1-weight[...,None])+pale*weight[...,None]
    shift=max(1,round(n/512));edge=np.roll(np.roll(motif,shift,0),shift,1)-np.roll(np.roll(motif,-shift,0),-shift,1)
    b=np.clip(b+edge[...,None]*.035,0,1);buf=io.BytesIO();Image.fromarray(np.uint8(b*255)).save(buf,format="PNG")
    assert sha(buf.getvalue())==FLOOR,"exact FL02 reproduction failed; use retained original Drive file"
    write(root/"FL02-image-mapping-pilot.png",buf.getvalue())
def stage(root,out):
    count=0
    for key,(name,pin,dest) in PINS.items():
        b=checked(root/name,pin)
        with zipfile.ZipFile(io.BytesIO(b)) as z:
            assert z.testzip() is None,key
            for inf in z.infolist():
                if inf.is_dir():continue
                path=Path(inf.filename)
                assert not path.is_absolute() and ".." not in path.parts and (inf.external_attr>>16)&0o170000!=0o120000
                if dest is None and inf.filename!="imperial-evaluated-routes.json":continue
                target=out/dest/path if dest else out/"godot/art/map01/imperial_native/living/evaluated_routes.json"
                write(target,z.read(inf));count+=1
    native=out/"godot/art/map01/imperial_native";living=native/"living";runtime=out/"godot/art/map01/imperial"
    m=json.loads(checked(native/"manifest.json","c9f529f7c098330e525315cf4934fb7e1287236445b81716e6f5fdb11fac9552"))
    l=json.loads(checked(living/"complete_manifest.json","84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"))
    checked(living/"evaluated_routes.json","5b0d357d80937c183cd11e14a57d6c8784f6f15d5d689c274843f40052bccec1")
    rm=json.loads((runtime/"manifest.json").read_text())
    assert m["source_blend_sha256"]==l["source_blend_sha256"]==rm["source_blend_sha256"]==SOURCE
    for p,manifest in [(native,m),(runtime,rm)]:
        for ref in [v for pair in manifest["sites"].values() for v in pair.values()]+list(manifest["decor"].values()):checked(p/ref["file"],ref["sha256"])
    for ref in list(l["groups"].values())+[l["worker_slots"]]:checked(living/ref["file"],ref["sha256"])
    for ref in [m["world"]["geometry"],m["world"]["heightfield"]]+[r for layer in m["world"]["layers"].values() for r in layer["tiles"]]:checked(native/ref["file"],ref["sha256"])
    g=json.loads((native/m["world"]["geometry"]["file"]).read_text())
    assert sum(map(len,g["architecture"].values()))==11956 and len(g["scenery_placements"])==825 and len(g["roads"])==20
    assert next(r for r in g["roads"] if r["id"]=="hall_plaza")["rect"]==[88,34,36,10]
    med=next(r for r in g["environment"]["IMPERIAL_FLUSH_ROAD_INLAYS"] if r["name"]=="INLAY_imperial_medallion")
    bounds=np.array(med["bounds_world"]);assert np.allclose(bounds.min(0),[103,-42,1.535],atol=1e-5) and np.allclose(bounds.max(0),[109,-36,1.535],atol=1e-5)
    floor=root/"FL02-image-mapping-pilot.png"
    if not floor.is_file():reconstruct_floor(root)
    raw=checked(floor,FLOOR);im=Image.open(io.BytesIO(raw)).convert("RGBA");assert im.size==(1024,1024)
    q=np.arange(1024,dtype=np.float32);d=np.minimum(q,1023-q);f=np.clip(d/112,0,1);f=f*f*(3-2*f)
    alpha=(np.minimum(f[:,None],f[None,:])*255+.5).astype(np.uint8);im.putalpha(Image.fromarray(alpha))
    buf=io.BytesIO();im.save(buf,format="PNG",compress_level=6);assert sha(buf.getvalue())==OVERLAY
    write(out/"godot/art/map01/golden_sect/FL02_plaza_overlay.png",buf.getvalue())
    print("GOLDEN_SECT_PRIVATE_STAGE_PASS",count,"registered source files; exact FL02 overlay",flush=True)
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("--inputs",type=Path,required=True);p.add_argument("--out",type=Path,required=True);p.add_argument("--fetch",action="store_true");a=p.parse_args()
    a.inputs.mkdir(parents=True,exist_ok=True)
    if a.fetch:fetch_private(a.inputs)
    else:stage(a.inputs,a.out)
