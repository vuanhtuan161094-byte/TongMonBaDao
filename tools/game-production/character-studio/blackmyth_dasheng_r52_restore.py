"""Exact R51 private input for R52. Existing OAuth secret or local owner ZIP.
No new credentials, no Blender, no asset publishing.
"""
from pathlib import Path
import os,sys,json,urllib.parse,tempfile,hashlib,shutil
ROOT=Path(__file__).resolve().parents[3]
sys.path.insert(0,str(ROOT/"tools"/"qa"))
from restore_pinned_artifact import read_json,download,verify,extract,Unavailable
PIN={"bytes":47969686,"sha256":"3203142f7a3c5bc4967eb7ac396337a7c8c0be0c2be92174085d32e58ab4b2cb"}
FILE_ID="1aiw_u8qH3c-H50YIRu2eoHP8RRin4Lq5"
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
try:
 with tempfile.TemporaryDirectory(prefix="dasheng-r52-") as d:
  tmp=Path(d);archive=tmp/"input.zip"
  if len(sys.argv)>2:
   shutil.copyfile(Path(sys.argv[2]),archive)
   print("R52_INPUT_SOURCE local_owner_zip")
  else:
   cfg=json.loads(os.environ.get("TMB_ARCHIVE_DRIVE_AUTH","{}"))
   if not all(isinstance(cfg.get(k),str) and cfg[k].strip() for k in ("client_id","client_secret","refresh_token")):
    raise Unavailable("drive_config","SECRET_MISSING_OR_INVALID")
   token=read_json("https://oauth2.googleapis.com/token",data=urllib.parse.urlencode({"client_id":cfg["client_id"],"client_secret":cfg["client_secret"],"refresh_token":cfg["refresh_token"],"grant_type":"refresh_token"}).encode(),stage="oauth_token").get("access_token")
   if not isinstance(token,str) or not token:raise Unavailable("oauth_token","TOKEN_MISSING")
   print("R52_PRIVATE_DRIVE oauth_token PASS",flush=True)
   download("https://www.googleapis.com/drive/v3/files/"+FILE_ID+"?alt=media",archive,PIN["bytes"],token,stage="r51_verified_evidence")
  verify(archive,PIN)
  extract(archive,out,tmp)
 m=json.loads((out/"motion_manifest.json").read_text())
 r=json.loads((out/"motion_receipt.json").read_text())
 assert r["selected_attack_source"]=="AS_Wukong_V3_q2"
 assert r["geometry_rig_uv_weight_before"]==r["geometry_rig_uv_weight_after"]
 assert m["fps"]==30 and m["source_fps"]==30
 assert {k:len(v["frames"]) for k,v in m["clips"].items()}=={"idle":49,"walk":61,"dash":19,"cast":13,"attack":42}
 for c in m["clips"].values():
  for cel in c["frames"]:
   p=out/cel["file"];assert p.suffix==".webp" and cel["visible_rgba_exact"]
   assert hashlib.file_digest(p.open("rb"),"sha256").hexdigest()==cel["sha256"]
 print("R52_EXACT_184_WEBP PASS")
except Unavailable as e:
 print("R52_PRIVATE_INPUT_BLOCKED",e.stage,e.code,file=sys.stderr);sys.exit(2)
except Exception as e:
 print("R52_INPUT_BLOCKED",type(e).__name__,file=sys.stderr);sys.exit(2)
