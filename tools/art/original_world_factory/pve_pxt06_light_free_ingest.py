"""Small source-first acquisition. Original files private offline; runtime candidates only."""
import sys,json,zipfile,io,hashlib,traceback
from pathlib import Path
from PIL import Image
from pve_pxt06_ingest import fetch,download,basename,safe_path,keys_ci
root=Path(sys.argv[1]);out=Path(sys.argv[2]);root.mkdir(parents=True,exist_ok=True);out.mkdir(parents=True,exist_ok=True)
def sha(b):return hashlib.sha256(b).hexdigest()
rows=[];errors=[]
def flush():
    (out/"source_receipt.json").write_text(json.dumps({"sources":rows,"errors":errors,"canonical_activation":False},indent=2))
for aid in ("Ice002","Ground109"):
    try:
        url="https://ambientcg.com/get?file="+aid+"_1K-JPG.zip"
        data=fetch(url);z=zipfile.ZipFile(io.BytesIO(data));assert z.testzip() is None
        (root/(aid+".zip")).write_bytes(data)
        n=next(n for n in z.namelist() if "_color." in n.lower() and n.lower().endswith((".jpg",".jpeg",".png")))
        raw=z.read(n);im=Image.open(io.BytesIO(raw)).convert("RGB");im.thumbnail((1024,1024),Image.Resampling.LANCZOS)
        target=out/(aid+"_albedo.jpg");im.save(target,quality=90,optimize=True,subsampling=0)
        rows.append({"id":aid,"license":"CC0","source_url":url,"source_zip_sha256":sha(data),"source_bytes":len(data),"member":n,"member_sha256":sha(raw),"candidate":target.name,"sha256":sha(target.read_bytes()),"dimensions":im.size,"bytes":target.stat().st_size,"status":"CANDIDATE_REVIEW"})
    except Exception as e:errors.append({"id":aid,"error":str(e)});print(traceback.format_exc(),flush=True)
    flush()
try:
    aid="mountainside";base=root/aid;base.mkdir(exist_ok=True)
    raw=json.loads(fetch("https://api.polyhaven.com/files/"+aid));data=keys_ci(raw.get("data",raw))
    gltf=keys_ci(keys_ci(data["gltf"])["1k"]);entry=next(gltf[x] for x in ("gltf","glb") if x in gltf)
    records=[];model=download(base,basename(entry),entry,records)
    for path,e in entry.get("include",entry.get("includes",{})).items():download(base,path,e,records)
    if model.suffix==".gltf":
        g=json.loads(model.read_text())
        for d in g.get("buffers",[])+g.get("images",[]):
            uri=d.get("uri","")
            if uri and not uri.startswith("data:"):assert safe_path(base,uri).is_file(),uri
    rows.append({"id":aid,"license":"CC0","source_url":"https://polyhaven.com/a/mountainside","resolution":"1k","model":str(model.relative_to(root)),"files":records,"status":"ACQUIRED_PENDING_RENDER"})
except Exception as e:errors.append({"id":"mountainside","error":str(e)});print(traceback.format_exc(),flush=True)
flush()
# Retain independently acquired outputs even if a provider fails.
assert rows,"no source acquired"
