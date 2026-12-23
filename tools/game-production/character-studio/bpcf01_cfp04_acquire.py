"""Download selected free high-detail public source files. Never bypass gates."""
import concurrent.futures,hashlib,json,pathlib,struct,sys,urllib.request
manifest,out=map(pathlib.Path,sys.argv[1:]);out.mkdir(parents=True,exist_ok=True)
def acquire(row):
 r=dict(row); name=r["name"]
 try:
  req=urllib.request.Request(r["url"],headers={"User-Agent":"TMB-asset-review/1.0"})
  with urllib.request.urlopen(req,timeout=90) as f:
   b=f.read(65*1024*1024+1);r["resolved_url"]=f.geturl()
  assert 20<len(b)<=65*1024*1024 and b[:4]==b"glTF","Not a bounded GLB download"
  ver,sz=struct.unpack_from("<II",b,4);assert ver==2 and sz==len(b)
  n,typ=struct.unpack_from("<II",b,12);assert typ==0x4e4f534a
  j=json.loads(b[20:20+n]);assert j.get("meshes")
  assert all("uri" not in x or x["uri"].startswith("data:") for x in j.get("buffers",[])+j.get("images",[]))
  acc=j["accessors"];pr=[x for m in j["meshes"] for x in m["primitives"]]
  weighted=sum("JOINTS_0" in x["attributes"] and "WEIGHTS_0" in x["attributes"] for x in pr)
  clips=[{"name":c.get("name",""),"duration_s":max((acc[s["input"]].get("max",[0])[0] for s in c["samplers"]),default=0),"channels":len(c["channels"])} for c in j.get("animations",[])]
  skins=j.get("skins",[])
  r.update(bytes=len(b),sha256=hashlib.sha256(b).hexdigest(),triangles=sum(acc[x["indices"]]["count"]//3 if "indices" in x else acc[x["attributes"]["POSITION"]]["count"]//3 for x in pr if x.get("mode",4)==4),images=len(j.get("images",[])),skins=len(skins),joints=sum(len(s["joints"]) for s in skins),clips=clips,weighted_primitives=weighted)
  r["status"]="ACQUIRED_SKINNED_ANIMATED" if skins and weighted and clips else "ACQUIRED_STATIC_REFERENCE"
  if r["expect_skin"] and r["status"]!="ACQUIRED_SKINNED_ANIMATED":r["warning"]="Publisher rig expected but not present in downloaded file"
  (out/(name+".glb")).write_bytes(b)
 except Exception as e:r.update(status="FAILED",error=repr(e))
 print(json.dumps(r),flush=True);return r
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as ex: rows=list(ex.map(acquire,json.loads(manifest.read_text())))
(out/"source_receipt.json").write_text(json.dumps(rows,indent=2))
assert any(x["status"].startswith("ACQUIRED_") for x in rows)
