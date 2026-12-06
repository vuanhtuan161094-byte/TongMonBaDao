import pathlib, json, sys, hashlib, urllib.request
root=pathlib.Path("sword_models");root.mkdir(exist_ok=True)
group=sys.argv[1]; defs=json.loads(pathlib.Path(__file__).with_name("sources.json").read_text())
ids={group} if group in ("jian","crystal","flame") else {"jian","crystal","flame"}
records=[]
for r in defs:
    if r["id"] not in ids:continue
    for url in (r["url"],r["url"].replace("vinish-models.pages.dev","models.vinish.dev")):
        try:
            def get(u,limit):
                with urllib.request.urlopen(urllib.request.Request(u,headers={"User-Agent":"Mozilla/5.0 TMB game art"}),timeout=45) as f:
                    data=f.read(limit+1);assert len(data)<=limit;return data
            page=get(r["page"],5_000_000).decode("utf-8",errors="replace")
            assert "CC BY 4.0" in page and r["slug"].replace("-"," ").lower() in page.lower()
            data=get(url,8_000_000)
            assert data[:4]==b"glTF" and int.from_bytes(data[4:8],"little")==2 and int.from_bytes(data[8:12],"little")==len(data)
            n=int.from_bytes(data[12:16],"little");g=json.loads(data[20:20+n]);assert g.get("meshes")
            assert not any(v.get("uri","") and not v["uri"].startswith("data:") for k in ("buffers","images") for v in g.get(k,[]))
            assert hashlib.sha256(data).hexdigest()==r["expected_sha256"],"source hash changed; review required"
            p=root/(r["id"]+".glb");p.write_bytes(data)
            records.append(dict(r,download_url=url,sha256=hashlib.sha256(data).hexdigest(),copyright=g["asset"].get("copyright"),nodes=[x.get("name","") for x in g.get("nodes",[])]))
            print("SOURCE_OK",r["id"],records[-1]["sha256"],flush=True);break
        except Exception as e:print("SOURCE_REJECT",r["id"],repr(e),flush=True)
    else:raise RuntimeError("licensed GLB unavailable: "+r["id"])
assert {r["id"] for r in records}==ids
(root/"sources.json").write_text(json.dumps(records,indent=2))
