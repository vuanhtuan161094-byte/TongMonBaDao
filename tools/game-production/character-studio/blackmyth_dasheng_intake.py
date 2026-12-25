"""Only outfit 19 (Great Sage). Recover exact editor packages, reuse known converter and decoder."""
import pathlib,sys,os,json,hashlib,urllib.request,urllib.parse,subprocess,re,base64
out=pathlib.Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
base=pathlib.Path(__file__).parent
catalog=json.loads((base/"blackmyth_wk_nlt_catalog.json").read_text(encoding="utf-8"))
repo=catalog["source"];pin=catalog["pin"];rows=[x for x in catalog["files"] if "/衣19/" in x["path"]]
assert len(rows)==50,len(rows)
receipt={"source":repo,"pin":pin,"files":[],"mesh_exports":[],"status":"PARTIAL"}
def save(): (out/"intake_receipt.json").write_text(json.dumps(receipt,ensure_ascii=False,indent=2),encoding="utf-8")
def get(url,limit):
 with urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"TMB-dasheng-only"}),timeout=120) as f:b=f.read(limit+1)
 assert len(b)<=limit;return b
def pointer(row):
 p=row["path"];oid=row["git_blob"];raw=get("https://raw.githubusercontent.com/"+repo+"/"+pin+"/"+urllib.parse.quote(p,safe="/"),1024)
 if hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()!=oid:
  raw=base64.b64decode(json.loads(get("https://api.github.com/repos/"+repo+"/git/blobs/"+oid,10000))["content"])
 assert hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()==oid
 m=re.fullmatch(rb"version https://git-lfs.github.com/spec/v1\r?\noid sha256:([0-9a-f]{64})\r?\nsize ([0-9]+)\r?\n?",raw);assert m
 return m[1].decode(),int(m[2])
source=out.parent/"dasheng-unreal"
for row in rows:
 path=row["path"];name=pathlib.PurePosixPath(path).stem
 istex=bool(re.search(r"_[dnp]$",name,re.I)) and "/CZ/" in path
 ismesh="_dashengtao_mo" in name and "PhysicsAsset" not in name
 if not (istex or ismesh):continue
 try:
  sha,n=pointer(row);assert n<400_000_000
  info={"path":path,"sha256":sha,"bytes":n,"kind":"texture" if istex else "mesh_or_skeleton"}
  receipt["files"].append(info)
  if ismesh:
   raw=get("https://media.githubusercontent.com/media/"+repo+"/"+pin+"/"+urllib.parse.quote(path,safe="/"),n)
   assert len(raw)==n and hashlib.sha256(raw).hexdigest()==sha and raw[:4]==bytes.fromhex("c1832a9e")
   p=source/path;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(raw)
  save()
 except Exception as e:receipt.setdefault("errors",[]).append({"path":path,"error":repr(e)});save()
exe=pathlib.Path(os.environ["BLACKMYTH_PATCHED_CLI"])
import struct
def chunks(p):
 b=p.read_bytes();o=0;d={}
 while o<len(b):
  k,f,s,n=struct.unpack_from("<20siii",b,o);o+=32
  assert s>=0 and n>=0 and o+s*n<=len(b)
  d[k.rstrip(b"\0").decode()]=n;o+=s*n
 return d
for part in ("arm","body","foot","head"):
 name="衣19_SK_wukong_"+part+"_dashengtao_mo.uasset"
 dest=out/"mesh"/part;dest.mkdir(parents=True,exist_ok=True)
 try:
  p=subprocess.run([str(exe),"-i",str(source/"BlackMyth"),"-g","GAME_UE5_4","-p","*/"+name,"-o",str(dest),"--mesh-format","ActorX","-v"],capture_output=True,timeout=240)
  (out/(part+".log")).write_bytes(p.stdout+b"\n"+p.stderr)
  mesh=max((x for x in dest.rglob("*") if x.suffix.lower() in (".psk",".pskx")),key=lambda x:x.stat().st_size);c=chunks(mesh)
  assert c.get("PNTS0000",0)>0 and c.get("RAWWEIGHTS",0)>0 and c.get("REFSKELT",0)>0 and sum(v for k,v in c.items() if k.startswith("FACE"))>0
  receipt["mesh_exports"].append({"part":part,"path":mesh.relative_to(out).as_posix(),"sha256":hashlib.sha256(mesh.read_bytes()).hexdigest(),"chunks":c})
 except Exception as e:receipt.setdefault("errors",[]).append({"part":part,"error":repr(e)})
 save()
# Reuse the established Oodle editor decoder; only change the texture search scope.
prior=out.parent/"dasheng-texture-input";prior.mkdir(exist_ok=True)
(prior/"receipt.json").write_text(json.dumps({"source":repo,"pin":pin,"files":[x for x in receipt["files"] if x["kind"]=="texture"]},ensure_ascii=False),encoding="utf-8")
s=(base/"blackmyth_editor_source_review.py").read_text(encoding="utf-8")
assert 'pattern="*/悟空人物/CZ/*"' in s
s=s.replace('pattern="*/悟空人物/CZ/*"','pattern="*/衣19/CZ/*"')
decoder=out.parent/"dasheng_texture_decoder.py";decoder.write_text(s,encoding="utf-8")
p=subprocess.run([sys.executable,"-X","utf8",str(decoder),"--","texture",str(prior),str(out/"decoded")],capture_output=True,timeout=1200)
(out/"texture.log").write_bytes(p.stdout+b"\n"+p.stderr)
rec=out/"decoded"/"receipt.json"
receipt["texture_result"]=json.loads(rec.read_text(encoding="utf-8")).get("recovered_textures",0) if rec.exists() else 0
receipt["status"]="OUTFIT_INTAKE_COMPLETE" if len(receipt["mesh_exports"])==4 and receipt["texture_result"]>0 else "OUTFIT_INTAKE_PARTIAL"
save()
assert receipt["status"]=="OUTFIT_INTAKE_COMPLETE",receipt.get("errors")
