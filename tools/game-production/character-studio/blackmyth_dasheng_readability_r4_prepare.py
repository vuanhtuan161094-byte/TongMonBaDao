"""R4 private review input, exact pin. Uses the established archive restore helper.
No credential output, no access to unrelated Drive files, no Drive sharing changes.
Only patch the disposable CI checkout's presentation hook, never the tracked engine.
"""
from pathlib import Path
import os,sys,json,urllib.parse,tempfile,hashlib
ROOT=Path(__file__).resolve().parents[3]
sys.path.insert(0,str(ROOT/"tools"/"qa"))
from restore_pinned_artifact import read_json,download,verify,extract,Unavailable
PIN={"bytes":15296791,"sha256":"8a97ef022c7c172c023daf9a33d30cee11b5c41edbaba20b5e26583ceff35934"}
FILE_ID="1zeLOvAfHIvfKP8q5fTrJNjllw7SBTMIw"
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
try:
 cfg=json.loads(os.environ.get("TMB_ARCHIVE_DRIVE_AUTH","{}"))
 assert all(isinstance(cfg.get(k),str) and cfg[k].strip() for k in ("client_id","client_secret","refresh_token"))
 token=read_json("https://oauth2.googleapis.com/token",data=urllib.parse.urlencode({"client_id":cfg["client_id"],"client_secret":cfg["client_secret"],"refresh_token":cfg["refresh_token"],"grant_type":"refresh_token"}).encode(),stage="oauth_token").get("access_token")
 assert isinstance(token,str) and token
 with tempfile.TemporaryDirectory(prefix="dasheng-r4-") as d:
  tmp=Path(d);archive=tmp/"input.zip"
  download("https://www.googleapis.com/drive/v3/files/"+FILE_ID+"?alt=media",archive,PIN["bytes"],token,stage="dasheng_r3_exact_input")
  verify(archive,PIN)
  extract(archive,out,tmp)
except Unavailable as e:
 print("R4_PRIVATE_INPUT_BLOCKED",e.stage,e.code,file=sys.stderr);sys.exit(2)
except Exception as e:
 print("R4_PRIVATE_INPUT_BLOCKED",type(e).__name__,file=sys.stderr);sys.exit(2)
m=json.loads((out/"motion_manifest.json").read_text());r=json.loads((out/"motion_receipt.json").read_text())
assert r["status"]=="RETARGET_SPRITES_RENDERED_VISUAL_PENDING" and r["native_motion"] is False
assert r["geometry_rig_uv_weight_before"]==r["geometry_rig_uv_weight_after"]
assert sum(len(x["frames"]) for x in m["clips"].values())==70
for c in m["clips"].values():
 for cel in c["frames"]:
  p=out/cel["file"];assert hashlib.file_digest(p.open("rb"),"sha256").hexdigest()==cel["sha256"]
p=ROOT/"godot/src/presentation/p3/sect_isometric_world_v1.gd"
s=p.read_text();a=s.index("func _draw_pve_actor(data: Dictionary)");b=s.index("\n# One label per real authoritative",a)
part=s[a:b]
old='    var drawn := false\n    if side == "disciple" and row.has("aschar_school"):'
new='    var drawn := false\n    if has_meta(&"dasheng_r4_review") and r18_ids.has(id) and pve_battle != null:\n        drawn = r18_player.paint(self,id,action,foot,project(facing),age,crowd_scale,visual,pve_clock,pve_battle.encounter_id)\n    if not drawn and side == "disciple" and row.has("aschar_school"):'
assert part.count(old)==1
s=s[:a]+part.replace(old,new)+s[b:]
old='        if ally and r18_ids.has(id) and r18_player.states.has(id):\n'
assert s.count(old)==1
s=s.replace(old,'        if (ally or has_meta(&"dasheng_r4_review")) and r18_ids.has(id) and r18_player.states.has(id):\n')
p.write_text(s)
print("R4_INPUT_VERIFIED_70_CELS; transient review-only hook installed")
