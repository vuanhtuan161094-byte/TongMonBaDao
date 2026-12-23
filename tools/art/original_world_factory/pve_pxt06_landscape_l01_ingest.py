"""Acquire only missing cliff scans using existing verified Poly Haven ingest."""
import json,sys
from pathlib import Path
from pve_pxt06_ingest import fetch,choose,download,basename,safe_path
root=Path(sys.argv[1]).resolve();root.mkdir(parents=True,exist_ok=True)
rows={}
for aid in ("rock_face_01","rock_face_02","coastal_cliff_01"):
    data=json.loads(fetch("https://api.polyhaven.com/files/"+aid));data=data.get("data",data)
    entry,res=choose(data,"gltf",("gltf","glb"))
    base=root/aid;base.mkdir(exist_ok=True);records=[]
    model=download(base,basename(entry),entry,records)
    includes=entry.get("include",entry.get("includes",{}))
    assert isinstance(includes,dict),aid
    for path,e in includes.items():download(base,path,e,records)
    if model.suffix==".gltf":
        g=json.loads(model.read_text())
        for d in g.get("buffers",[])+g.get("images",[]):
            uri=d.get("uri","")
            if uri and not uri.startswith("data:"):assert safe_path(base,uri).is_file(),(aid,uri)
    rows[aid]={"source":"https://polyhaven.com/a/"+aid,"license":"CC0","resolution":res,"model":str(model.relative_to(root)),"files":records}
    (root/"cliff_receipt.json").write_text(json.dumps(rows,indent=2))
    print("L01_CLIFF_SOURCE",aid,res,sum(f["bytes"] for f in records),flush=True)
assert len(rows)==3
