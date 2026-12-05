"""Acquire public licensed model bytes; fail closed. No procedural fallback."""
import hashlib, json, pathlib, re, shutil, urllib.request, zipfile
from urllib.parse import urljoin
ROOT=pathlib.Path("pilot_models")
ROOT.mkdir(exist_ok=True)
PAGE="https://vinish.dev/free-3d-models/chinese-buildings"
LICENSE="https://creativecommons.org/licenses/by/4.0/"
CC0_PAGE="https://store.godotengine.org/asset/vvaytoyek/chinese-four-corner-pavilion-free/"
CC0_DOWNLOAD=CC0_PAGE+"download/1144/"
def get(url,limit=30_000_000):
    req=urllib.request.Request(url,headers={"User-Agent":"Mozilla/5.0 TMB-asset-pilot","Referer":PAGE})
    with urllib.request.urlopen(req,timeout=45) as r:
        data=r.read(limit+1)
        if len(data)>limit: raise ValueError("download exceeds limit")
        return data,r.geturl()
try:
    html=get(PAGE)[0].decode("utf-8",errors="replace")
except Exception as exc:
    print("CATALOG_FETCH",str(exc),flush=True)
    html=""
def provider(slug,asset_id):
    candidates=[]
    for s in re.findall(r"""(?:https?://[^ "'<>\\]+|/[A-Za-z0-9_./-]+)\.glb(?:\?[^ "'<>\\]+)?""",html,re.I):
        if slug in s: candidates.append(urljoin(PAGE,s))
    for domain in ("https://models.vinish.dev/","https://vinish-models.pages.dev/"):
        candidates.append(domain+"chinese-buildings/"+slug+".glb")
    for url in dict.fromkeys(candidates):
        try:
            data,final=get(url)
            if len(data)<20 or data[:4]!=b"glTF" or int.from_bytes(data[4:8],"little")!=2 or int.from_bytes(data[8:12],"little")!=len(data):
                raise ValueError("not a complete GLB v2")
            p=ROOT/(asset_id+".glb")
            p.write_bytes(data)
            return {"id":asset_id,"file":str(p),"download_url":final,"source_url":PAGE,"author":"vinish.dev","license":"CC BY 4.0","license_url":LICENSE,"title":slug.replace("-"," ").title(),"sha256":hashlib.sha256(data).hexdigest(),"meters_per_tile":2.5}
        except Exception as e:
            print("DOWNLOAD_REJECT",url,str(e),flush=True)
    raise RuntimeError("No valid GLB for "+slug)
def cc0_pavilion():
    data,final=get(CC0_DOWNLOAD)
    archive=ROOT/"pavilion_source.zip"
    archive.write_bytes(data)
    target=ROOT/"cc0_pavilion"
    target.mkdir(exist_ok=True)
    with zipfile.ZipFile(archive) as z:
        if sum(i.file_size for i in z.infolist())>100_000_000: raise ValueError("expanded archive too large")
        for i in z.infolist():
            dest=(target/i.filename).resolve()
            if not dest.is_relative_to(target.resolve()): raise ValueError("unsafe archive path")
            if i.is_dir(): dest.mkdir(parents=True,exist_ok=True); continue
            dest.parent.mkdir(parents=True,exist_ok=True)
            dest.write_bytes(z.read(i))
    choices=[p for p in target.rglob("*") if p.is_file() and p.suffix.lower() in (".glb",".gltf",".fbx",".blend",".obj")]
    if not choices: raise RuntimeError("CC0 archive contains no supported model")
    rank={".glb":0,".blend":1,".fbx":2,".gltf":3,".obj":4}
    p=sorted(choices,key=lambda p:(rank[p.suffix.lower()],-p.stat().st_size,str(p)))[0]
    return {"id":"pavilion","file":str(p),"download_url":final,"source_url":CC0_PAGE,"author":"VVayToyek","license":"CC0 1.0","license_url":"https://creativecommons.org/publicdomain/zero/1.0/","title":"Chinese Four-corner Pavilion","sha256":hashlib.sha256(p.read_bytes()).hexdigest(),"archive_sha256":hashlib.sha256(data).hexdigest(),"meters_per_tile":2.5}
rows=[]
try:
    rows.append(provider("hexagonal-garden-pavilion","pavilion"))
except Exception:
    rows.append(cc0_pavilion())
rows.append(provider("courtyard-house","house"))
(ROOT/"sources.json").write_text(json.dumps(rows,indent=2),encoding="utf-8")
print("MODEL_SOURCES",json.dumps(rows),flush=True)
