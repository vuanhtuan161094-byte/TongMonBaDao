import json,struct,hashlib,pathlib,urllib.request,sys,concurrent.futures
out=pathlib.Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
packs={"bears":["grizzly-bear"],"big-cats":["white-tiger","black-leopard"],"birds":["bald-eagle"],"spiders-and-scorpions":["tarantula"],"mythical-creatures":["kitsune","basilisk","phoenix","hellhound","griffin","minotaur"],"monsters":["stone-golem","gargoyle","antler-wraith"]}
def get(pair):
 pack,name=pair;url=f"https://vinish-models.pages.dev/{pack}/{name}.glb"
 r={"name":name,"pack":pack,"url":url,"publisher_page":f"https://vinish.dev/free-3d-models/{pack}","author":"vinish.dev","license":"CC BY 4.0","license_url":"https://creativecommons.org/licenses/by/4.0/"}
 try:
  with urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"TMB creature acquisition"}),timeout=45) as f:b=f.read(32*1024*1024+1)
  assert 20<len(b)<=32*1024*1024 and b[:4]==b"glTF"
  ver,n=struct.unpack_from("<II",b,4);assert ver==2 and n==len(b)
  n,t=struct.unpack_from("<II",b,12);assert t==0x4e4f534a
  j=json.loads(b[20:20+n]);a=j["accessors"];pr=[x for m in j["meshes"] for x in m["primitives"]]
  assert not any("uri" in x and not x["uri"].startswith("data:") for x in j.get("buffers",[])+j.get("images",[]))
  skins=j.get("skins",[]);clips=j.get("animations",[])
  r.update(bytes=len(b),sha256=hashlib.sha256(b).hexdigest(),triangles=sum(a[x["indices"]]["count"]//3 if "indices" in x else a[x["attributes"]["POSITION"]]["count"]//3 for x in pr if x.get("mode",4)==4),skins=len(skins),joints=sum(len(s["joints"]) for s in skins),images=len(j.get("images",[])),materials=len(j.get("materials",[])),clips=[{"name":c.get("name",""),"channels":len(c["channels"]),"duration":max((a[s["input"]].get("max",[0])[0] for s in c["samplers"]),default=0)} for c in clips],weighted_primitives=sum("JOINTS_0" in x["attributes"] and "WEIGHTS_0" in x["attributes"] for x in pr))
  (out/(name+".glb")).write_bytes(b)
  r["status"]="ACQUIRED_SKINNED_ANIMATED" if skins and clips and r["weighted_primitives"] else "ACQUIRED_REFERENCE_ONLY"
 except Exception as e:r.update(status="FAILED",error=repr(e))
 print(json.dumps(r),flush=True);return r
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as ex:rows=list(ex.map(get,[(p,n) for p,names in packs.items() for n in names]))
(out/"source_receipt.json").write_text(json.dumps(rows,indent=2))
assert any(x["status"]=="ACQUIRED_SKINNED_ANIMATED" for x in rows)
