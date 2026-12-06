"""Acquire actual public GLB bytes from explicitly selected licensed sources."""
import hashlib,json,pathlib,re,urllib.request,sys,html as h
from urllib.parse import urljoin,urlparse
group=sys.argv[1]; folder=pathlib.Path(__file__).parent
root=pathlib.Path("premium_models")/group;root.mkdir(parents=True,exist_ok=True)
rows=json.loads((folder/"candidates.json").read_text())
def get(url,limit=20_000_000):
    req=urllib.request.Request(url,headers={"User-Agent":"Mozilla/5.0 TMB licensed art review"})
    with urllib.request.urlopen(req,timeout=30) as r:
        data=r.read(limit+1)
        if len(data)>limit: raise ValueError("file too large")
        return data,r.geturl()
cache={};sources=[];rejected=[]
for row in [r for r in rows if r["group"]==group]:
    try:
        page=row["page"]
        if page not in cache: cache[page]=h.unescape(get(page,5_000_000)[0].decode("utf-8",errors="replace"))
        html=cache[page]
        if row["provider"]=="vinish":
            if "CC BY 4.0" not in html: raise ValueError("license text missing")
            urls=[urljoin(page,s) for s in re.findall(r"""(?:https?://[^ "'<>\\]+|/[A-Za-z0-9_./-]+)\.glb(?:\?[^ "'<>\\]+)?""",html,re.I) if row["slug"]+".glb" in s]
            urls += [f"https://{host}/{row['pack']}/{row['slug']}.glb" for host in ("models.vinish.dev","vinish-models.pages.dev")]
            allowed={"models.vinish.dev","vinish-models.pages.dev"}
            license_url="https://creativecommons.org/licenses/by/4.0/"
        else:
            if "CC0" not in html: raise ValueError("license text missing")
            urls=re.findall(r'<model-viewer[^>]*\bsrc=["\x27]([^"\x27]+)',html,re.I)
            urls += re.findall(r'https://cdn\.mint\.gg/owned-artifacts/[a-f0-9]{64}',html,re.I)
            allowed={"cdn.mint.gg"}
            license_url="https://creativecommons.org/publicdomain/zero/1.0/"
        errors=[]
        for url in dict.fromkeys(urls):
            if urlparse(url).hostname not in allowed: continue
            try:
                data,final=get(url)
                if urlparse(final).hostname not in allowed: raise ValueError("unexpected final download host")
                if len(data)<20 or data[:4]!=b"glTF" or int.from_bytes(data[4:8],"little")!=2 or int.from_bytes(data[8:12],"little")!=len(data): raise ValueError("invalid GLB")
                n=int.from_bytes(data[12:16],"little")
                doc=json.loads(data[20:20+n])
                if not doc.get("meshes"): raise ValueError("no mesh")
                # Reject external resource references; GLB must be self-contained.
                if any(x.get("uri","") and not x["uri"].startswith("data:") for k in ("buffers","images") for x in doc.get(k,[])): raise ValueError("external resource reference")
                p=root/(row["id"]+".glb");p.write_bytes(data)
                sources.append(dict(row,file=str(p),download_url=final,license_url=license_url,sha256=hashlib.sha256(data).hexdigest(),embedded_copyright=doc.get("asset",{}).get("copyright"),mesh_count=len(doc["meshes"])))
                print("SOURCE_OK",row["id"],sources[-1]["sha256"],flush=True)
                break
            except Exception as e: errors.append(str(e))
        else: raise RuntimeError("no usable file: "+str(errors[-3:]))
    except Exception as e:
        rejected.append(dict(id=row["id"],stage="download",reason=str(e)))
        print("SOURCE_REJECT",row["id"],str(e),flush=True)
(root/"sources.json").write_text(json.dumps(sources,indent=2))
(root/"rejected.json").write_text(json.dumps(rejected,indent=2))
