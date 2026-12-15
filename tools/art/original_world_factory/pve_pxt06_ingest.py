"""PXT06 offline art ingest. Powered by Poly Haven (CC0); exact source hashes retained."""
import argparse, hashlib, json, pathlib, time, urllib.request, urllib.parse
TEXTURES=("leafy_grass","forest_floor","grass_path_2","mossy_rock","wood_planks","grassy_cobblestone")
MODELS=("rock_moss_set_01","fern_02","shrub_02","shrub_04","weed_plant_02")
UA="TongMonBaDao-PXT06-OfflineArtStudio/1.0"
def fetch(url):
    assert url.startswith("https://"),url
    for i in range(3):
        try:
            with urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":UA}),timeout=120) as r:
                return r.read()
        except Exception:
            if i==2:raise
            time.sleep(2**i)
def file_record(entry):
    if isinstance(entry,dict) and "url" in entry:return entry
    raise ValueError("Unexpected asset file schema")
def keys_ci(data):
    return {str(k).casefold():v for k,v in data.items()} if isinstance(data,dict) else {}
def choose(data,key,fmt):
    levels=keys_ci(keys_ci(data).get(key.casefold(),{}))
    for res in ("2k","1k","4k"):
        e=keys_ci(levels.get(res,{}))
        for ext in fmt:
            value=e.get(ext.casefold())
            if isinstance(value,dict) and "url" in value:
                return value,res
    raise ValueError(f"No usable {key} in {list(data)}; available resolutions: {list(levels)}")
def safe_path(root,key):
    p=pathlib.PurePosixPath(urllib.parse.unquote(key).replace("\\","/"))
    assert not p.is_absolute() and ".." not in p.parts,p
    return root.joinpath(*p.parts)
def download(root,path,entry,records):
    entry=file_record(entry);dest=safe_path(root,path);dest.parent.mkdir(parents=True,exist_ok=True)
    data=fetch(entry["url"])
    assert len(data)>0
    if entry.get("size") is not None:assert len(data)==int(entry["size"]),(path,len(data),entry["size"])
    if entry.get("md5"):assert hashlib.md5(data).hexdigest()==entry["md5"],path
    dest.write_bytes(data)
    records.append({"path":str(dest.relative_to(root)),"url":entry["url"],"bytes":len(data),"sha256":hashlib.sha256(data).hexdigest(),"provider_md5":entry.get("md5")})
    return dest
def basename(entry):return urllib.parse.unquote(urllib.parse.urlparse(entry["url"]).path.rsplit("/",1)[-1])
def main(root):
    root.mkdir(parents=True,exist_ok=True);manifest={"provider":"Poly Haven","credit":"Powered by Poly Haven","license":"CC0","assets":{}}
    for aid in TEXTURES+MODELS:
        raw=fetch("https://api.polyhaven.com/files/"+aid);data=json.loads(raw)
        if "data" in data and isinstance(data["data"],dict):data=data["data"]
        print("PXT06_SOURCE_SCHEMA",aid,list(data),flush=True)
        data=keys_ci(data)
        records=[];base=root/aid;base.mkdir(exist_ok=True)
        a={"license":"CC0","source":"https://polyhaven.com/a/"+aid,"files":records}
        if aid in TEXTURES:
            a["kind"]="material";a["maps"]={}
            for key,aliases in (("diff",("diff","diffuse")),("nor_gl",("nor_gl","normal_gl")),("rough",("rough","roughness"))):
                alias=next((x for x in aliases if x in data),None)
                if alias is None and key!="diff":continue
                entry,res=choose(data,alias or key,("jpg","png","exr"))
                p=download(base,basename(entry),entry,records)
                a["maps"][key]=str(p.relative_to(root))
            assert "diff" in a["maps"]
        else:
            a["kind"]="model";entry,res=choose(data,"gltf",("gltf","glb"));name=basename(entry)
            model=download(base,name,entry,records)
            includes=entry.get("include",entry.get("includes",{}))
            if isinstance(includes,dict):
                for path,e in includes.items():download(base,path,e,records)
            else:
                assert not includes,"Unrecognized glTF dependency schema"
            if model.suffix==".gltf":
                gltf=json.loads(model.read_text())
                # Fail closed if a referenced dependency was not delivered.
                for d in gltf.get("buffers",[])+gltf.get("images",[]):
                    uri=d.get("uri","")
                    if uri and not uri.startswith("data:"):
                        assert safe_path(base,uri).is_file(),(aid,uri)
            a["model"]=str(model.relative_to(root));a["resolution"]=res
        manifest["assets"][aid]=a
        print("PXT06_SOURCE",aid,len(records),sum(f["bytes"] for f in records),flush=True)
    (root/"provenance.json").write_text(json.dumps(manifest,indent=2))
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("--out",required=True);a=p.parse_args();main(pathlib.Path(a.out).resolve())
