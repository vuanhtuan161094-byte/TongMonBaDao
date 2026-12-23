import ast, hashlib, json, os, pathlib, sys, urllib.request, zipfile, io, shutil
out=pathlib.Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
pins=[
("CMesh","cmesh-v3.3.2/01_NeoX_CMesh_Blender_Addon_3.3.2.zip",75243,"295afb45c4c0f48a37f118f991441bc07a0e86f2a7d7931bce1029edd3233313"),
("Action","action-physics-v0.10.0/03_NeoX_Action_Physics_0.10.0.zip",388127,"f6ebb9f184fb98f0a6d7c30fd84e318a86681b9be19dee93bb3cc04f47ca7375")]
result={"scope":"static inspection only","runner":os.environ.get("RUNNER_OS"),"free_disk":shutil.disk_usage(out).free,"native_nsh_sample":False,"plugin_executed":False,"releases":[]}
for name,rel,size,sha in pins:
    item={"name":name,"expected_sha256":sha};result["releases"].append(item)
    try:
        url="https://github.com/FTthinker/frxy-neox-blender/releases/download/"+rel
        with urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"TMB-NSH02"}),timeout=45) as response:
            data=response.read(size+1)
        item.update(bytes=len(data),sha256=hashlib.sha256(data).hexdigest())
        assert len(data)==size and item["sha256"]==sha
        with zipfile.ZipFile(io.BytesIO(data)) as zz:
            assert sum(x.file_size for x in zz.infolist())<50000000
            assert zz.testzip() is None
            item["files"]=[x.filename for x in zz.infolist()]
            item["python"]=[]
            for x in zz.infolist():
                if x.filename.endswith(".py"):
                    src=zz.read(x).decode("utf-8-sig");tree=ast.parse(src)
                    item["python"].append({"path":x.filename,"lines":len(src.splitlines()),"imports":sorted({a.name for n in ast.walk(tree) if isinstance(n,ast.Import) for a in n.names}|{n.module or "" for n in ast.walk(tree) if isinstance(n,ast.ImportFrom)}),"format_lines":[{"line":i,"text":s.strip()[:180]} for i,s in enumerate(src.splitlines(),1) if any(k in s.lower() for k in ("gisacl","cmesh","armature","keyframe_insert","vertex_group","nishuihan","逆水寒"))][:60]})
        item["status"]="ZIP_HASH_CRC_AST_OK"
    except Exception as e:item.update(status="BLOCKED",error=str(e))
    (out/"receipt.json").write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding="utf-8")
print([(x["name"],x["status"]) for x in result["releases"]])
sys.exit(0 if all(x["status"]=="ZIP_HASH_CRC_AST_OK" for x in result["releases"]) else 1)
