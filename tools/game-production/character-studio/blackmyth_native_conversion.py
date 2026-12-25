"""Bounded read-only source conversion, existing Character Studio.
Pinned release, original Unreal paths, no guessed rig, no gameplay.
"""
import pathlib, os, json, hashlib, urllib.request, urllib.parse, subprocess, zipfile, sys, traceback
root=pathlib.Path(os.environ["RUNNER_TEMP"])/"blackmyth-conversion"
root.mkdir(exist_ok=True)
source=root/"source"; output=root/"export"; output.mkdir(exist_ok=True)
repo="wendaining/BlackMyth_Wukong"
pin="8af668bc9c1f0f6302520570de29cd619cd753e2"
prefix="BlackMyth/Content/BlackMythWukong/人物/"
rows=[["Wukong","skeleton","悟空人物/悟空人/悟空_SK_Wukong_LOD0_001_Skeleton.uasset","e91adeefcb2d93c64b2b1315a8accc6d865982ea1ad2daecdcf044e159bde5d7",69186],["Erlang","skeleton","杨戬/杨戬_Skeleton.uasset","53f2d89a1bf4ef943a0b815f20fc8f0207f63e890f9911b8874499919d2582af",60843],["Wukong","idle","悟空人物/悟空人/动作/IdleWalkRun/AS_Wukong_V4_stand.uasset","bfeda28894086681b1679dae5d5b3d373af54fce9b502daac102019844da269c",1781413],["Wukong","dash","悟空人物/悟空人/动作/IdleWalkRun/AS_Wukong_V2_dash.uasset","9cf5705157143a333dd5744cc6f6a4ad91bbc02d4686cd996b6ee20adc3cec8f",551462],["Wukong","strike","悟空人物/悟空人/动作/Attack/V3/AS_Wukong_V3_q1.uasset","208efca79f97afe00cd2590d8d454cf3a1795aa8e8f4a4c5dcbba4da4c58c170",1376198],["Erlang","stance","杨戬/动作/AS_mgd_yangjian_01_bstd_01.uasset","5d79e198215dc28c002f84f2c24196f0835c7bfaef3bd678a33f8bdcdc7c5e73",3635170],["Wukong","head_texture","悟空人物/CZ/T_wukong_head_d.uasset","686eec09954b45348aede1f1a2454ce725712316bcf31e37cd68bf599f2b41f8",4473924],["Erlang","head_texture","杨戬/CZ/T_mgd_yangjian_01_head_d.uasset","92c11a8c5cc101c9129aa6a53fea3c8cff9fc484a61ae5b471f4593703d74cf4",8524866],["Wukong","mesh","悟空人物/悟空人/悟空_SK_Wukong_LOD0_001.uasset","2706d4667d7ec53ce759db20a605469d527f7bac77a354a94b5b7958422441a5",138193860],["Erlang","mesh","杨戬/杨戬.uasset","efcfacfa9a49453353c87acd2e68cb047f64c5293e872aedc427014ceb5a171a",141095317]]
texture_candidates=[["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_HGS_WuKong_JGB_01_D.uasset","2a941ecc13b1a6e63496058c471fae063bd1907a"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_HGS_WuKong_JGB_01_N.uasset","49e2d27c5eb369d220be1bd3a4f6b349bfbb7ede"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_HGS_WuKong_JGB_01_P.uasset","8a3d694d4ed79c87fa585495dceceeeec3e5aaa9"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Cloth_01_D.uasset","1c790f4154ca91494c915727c566a429871591be"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Cloth_01_N.uasset","bc29136a9acbbc2306689d5281405d823bc92ee7"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Cloth_01_P.uasset","64f854bce9f4722bb7945599a81a549d51ac0ca1"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Leather_01_D.uasset","4b9bb2f6c9b6413f8a69f3a7db42a5143b232dc8"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Leather_01_N.uasset","92f05b4b03ce0ff2ef9e0816ebef61e190656bf7"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Leather_01_P.uasset","188f0d7032436cd5b4511036f3c529910dcd1303"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Metal_01_D.uasset","cc547b55b195064d4ac2a1d2f80e71a9be0be549"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Metal_01_N.uasset","c2df4113eeab787f4abd5994266adcecde02b557"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Metal_01_P.uasset","14761b3f8af954febc2e8cee3884747fb4c60b3c"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Object_01_D.uasset","9233238fb7f6c7321da160791551f8d70abe0278"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Object_01_N.uasset","557d1477f3d38cef024824275ea7c65acb91c0d4"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Object_01_P.uasset","b8dfe242a18fd5e38964c8fbc876a952b1d73357"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Rope_01_D.uasset","a88ac2f3e17b0cde41d6506f24700b2a6b178272"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Rope_01_N.uasset","3b92d2a67952769f43549b070f6625f26cd7aac8"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_WuKong_Rope_01_P.uasset","d0a44c9a81e8d175c06cff309fe9c179d7c70066"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_wukong_body_d.uasset","019a959b8069806a1c2f5fb4a4fd99b6ca77d888"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_wukong_body_n.uasset","72907750d5518055a27c11bbde9721cc60b40ac0"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_wukong_body_rsat.uasset","8d13ec30dc6b7c3acec6d5c7a78fd666d7623352"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_wukong_head_n.uasset","23630387f4b4082f75709febcea2b1a968cd511f"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_wukong_head_rsat.uasset","80f19728d5dd3adb17b70c04c80ce1a039f2ed71"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_wukong_mouth_d.uasset","70aded4e47cc92580f4255d4ce9f6205c60bb8dc"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_wukong_mouth_n.uasset","8d44652e84aa1ad2d0cb80af5a1c04994f3aad5e"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/T_wukong_mouth_rsat.uasset","8ac314787c175f604f035646d8bdc7a7cde4a654"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/HairTexture_ambientocclusion.uasset","18c4ef0ea70815cfd23bd2afd5d35e9d2772c88b"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/HairTexture_basecolor.uasset","93bace377f3a338b3e975b14e31125214fa777a0"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/HairTexture_normal.uasset","7f2373843276074421320b4922fd2e15ffbd6433"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/T_WuKong_HuPi_haircards_Alpha.uasset","6e90769720b18962732e6032ff23d9d34664096e"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/T_wukong_hair_alpha.uasset","473ec41cf9c4a1148e7a71d959c4031541ad84d1"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/eyelashes_color_map_2k.uasset","341994a3fe980fd269f5f3ae37b2e3399d60ba6f"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/不透明头发CZ.uasset","de2954b6875ab3e1a64f397798566648f0639507"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/不透明头发CZ_2.uasset","019ec9fe7595daacbd24906ee00bf9fa3ac8e667"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/发CZ.uasset","ef6219ebc972fa18e6ee5fe75845e6c9e5b8d839"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/发CZ_2.uasset","48fa059fe3e7767dc7c8187f3b286b14973a966f"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/发CZ_Inst.uasset","2ad0f25e464e82e2aa4412055da124cc2d49f716"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/眉毛CZ.uasset","4dfde43f1a0a26580d2df9368972212a4dc1912e"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/透明CZ.uasset","32f47182547d4dd0990d2acb963eda05861f3601"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/发CZ/透明头发CZ.uasset","7d379004870a5442ebb989d1aa1d729c411cc58a"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/眼睛CZ/T_EyeIrisBaseColor.uasset","bb1c402098329c5339454157d178be825d63b0f2"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/眼睛CZ/T_EyeSclera_D.uasset","ae9062c26619c9e34f3ce2c7e73eebc71cbdbc4d"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/眼睛CZ/T_EyeSclera_N.uasset","d90bda6eb4739ca877a58a65e964bfe4b59b0f66"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/眼睛CZ/T_PSD_ZhiZhu_03_Eye_D.uasset","883b9d7247a9d10c4dd8a4abe808bd9a34702ef8"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/眼睛CZ/T_PSD_ZhiZhu_03_Eye_N.uasset","35915bc62b4331a37c6af6a4f344fe6e5f1e1e00"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/眼睛CZ/T_PSD_ZhiZhu_03_Eye_P.uasset","6cd7ead9658b4f158571e1e4a192c2ebe083e6bd"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/眼睛CZ/眼睛01CZ.uasset","795bbab9210c356ce9214612feb2151424890971"],["BlackMyth/Content/BlackMythWukong/人物/悟空人物/CZ/透明眉毛.uasset","870ea54686618955fcc9da141ee1e76b35851dec"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_clothes1_d.uasset","0bfc94358b1db665748f0fcc7f31a502c1e992e2"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_clothes1_n.uasset","761863797995163a961d5fccf038b1c6af02bc2b"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_clothes1_p.uasset","86ebf2dea02b9a0d87dae1ba608807188f0e98b8"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_clothes2_d.uasset","0e286d6ce6c0cd721a30af64e09b108648d529a6"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_clothes2_n.uasset","965a71af3ce5a8075289d8d05d8578074e0c2cba"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_clothes2_p.uasset","673a5e4a7c2a3c8e6dba4745e5cecfcec336d6b3"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_hand_d.uasset","bcdadf5eb6c0a5108670644f294db95c7f7f470f"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_hand_n.uasset","b985d384c2bed6748dac8bb735339fe356d990f8"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_hand_rsat.uasset","20bb90102e012227b56ceeec2d3bec17715792e6"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_head_n.uasset","e61a46f8e1908187d9b44919c981cfbc8b638a67"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_head_rsat.uasset","af31d62fa1e66fb2eff2f9808ba40c5aef9f8893"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_tuijia_d.uasset","98128550c7d59219cdc0667de50b70aae9ca2ffc"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_tuijia_n.uasset","e24ee978ce4ffbca918f74a0cdd007bfefda022a"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_tuijia_p.uasset","a57c2a3923a8c4ca89299f28b329aa4278d811f1"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_xiongjia_d.uasset","765c223fb3f5bb519b1a35b5876b0da24e092a59"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_xiongjia_n.uasset","961716a2ed58810b7781b937d6b9fa8784a4ebcc"],["BlackMyth/Content/BlackMythWukong/人物/杨戬/CZ/T_mgd_yangjian_01_xiongjia_p.uasset","e08014d9d24fbe3b7b8493f3dfc8bedf440ee7c8"]]
report={"source":repo,"pin":pin,"converter":"joric/CUE4Parse.CLI cli-0.2.0","files":[],"operations":[],"rendered":False,"release_clearance":False}
budget=1_500_000_000
def save():
 (root/"receipt.json").write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding="utf-8")
def urlopen(url):return urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"TMB-bounded-character-conversion"}),timeout=90)
def transfer(url,target,size,sha):
 global budget
 if size>budget:raise RuntimeError("download budget exceeded")
 target.parent.mkdir(parents=True,exist_ok=True)
 h=hashlib.sha256();n=0
 with urlopen(url) as f, target.open("wb") as dst:
  while chunk:=f.read(1024*1024):
   n+=len(chunk)
   if n>size:raise RuntimeError("size exceeded")
   h.update(chunk);dst.write(chunk)
 if n!=size or h.hexdigest()!=sha:
  target.unlink(missing_ok=True);raise RuntimeError("LFS integrity mismatch")
 budget-=n
def fetch(path,sha,size):
 dest=source/path
 if dest.exists():return
 url="https://media.githubusercontent.com/media/"+repo+"/"+pin+"/"+urllib.parse.quote(path,safe="/")
 transfer(url,dest,size,sha)
 with dest.open("rb") as f:
  if f.read(4)!=bytes.fromhex("c1832a9e"):raise RuntimeError("invalid UE signature")
 report["files"].append({"path":path,"sha256":sha,"bytes":size})
 save()
def run(exe,args,label,timeout=180):
 try:
  p=subprocess.run([str(exe),*args],capture_output=True,timeout=timeout)
  data=p.stdout+b"\n--- STDERR ---\n"+p.stderr
  (root/(label+".log")).write_bytes(data[:6_000_000])
  report["operations"].append({"label":label,"returncode":p.returncode,"tail":data[-5000:].decode("utf-8","replace")})
 except Exception as e:report["operations"].append({"label":label,"error":str(e)})
 save()
def inventory():
 return [{"path":str(p.relative_to(output)),"bytes":p.stat().st_size} for p in output.rglob("*") if p.is_file()]
def main():
 for actor,kind,p,sha,n in rows:fetch(prefix+p,sha,n)
 tool=root/"cli.zip"
 transfer("https://github.com/joric/CUE4Parse.CLI/releases/download/cli-0.2.0/CUE4Parse.CLI-0.2.0-Win64-bin.zip",tool,17133627,"547f3c584fafb9ea0e0628eceb6a680f9ef0d71814605f4a8896612adaf8347e")
 with zipfile.ZipFile(tool) as z:z.extractall(root/"cli")
 exes=[p for p in (root/"cli").rglob("*.exe") if "cue4parse" in p.name.lower()]
 if len(exes)!=1:raise RuntimeError("unexpected executable inventory "+str(exes))
 exe=exes[0]
 run(exe,["--version"],"version",30)
 run(exe,["--help"],"help",30)
 args=["-i",str(source),"-g","GAME_UE5_4"]
 run(exe,args+["-l"],"list",90)
 for actor in ("Wukong","Erlang"):
  for a,kind,p,sha,n in rows:
   if a!=actor or kind not in ("mesh","skeleton","idle","dash","strike","stance","head_texture"):continue
   name=pathlib.PurePosixPath(p).name
   # Select one exact basename; the provider's canonical mount prefix can differ.
   cmd=args+["-p","*/"+name,"-o",str(output/actor),"--mesh-format","ActorX","--texture-format","Png","-v"]
   run(exe,cmd,actor+"-"+kind,150)
  # Export glTF independently; avoid claiming motions without skin and animation data.
  p=next(x[2] for x in rows if x[0]==actor and x[1]=="mesh")
  run(exe,args+["-p","*/"+pathlib.PurePosixPath(p).name,"-o",str(output/actor/"gltf"),"--mesh-format","Gltf2","--texture-format","Png","-v"],actor+"-gltf",180)
 report["exports"]=inventory()
 # Only download the additional texture dependencies if actual mesh output exists.
 mesh_ok=any(pathlib.Path(x["path"]).suffix.lower() in (".psk",".pskx",".glb",".uemodel") and x["bytes"]>1024 for x in report["exports"])
 if mesh_ok:
  for path,blob in texture_candidates:
   try:
    # Contents API returns the small committed LFS pointer; verify Git blob too.
    api="https://api.github.com/repos/"+repo+"/git/blobs/"+blob
    import base64,re
    with urlopen(api) as f: raw=base64.b64decode(json.load(f)["content"])
    assert hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()==blob
    m=re.fullmatch(rb"version https://git-lfs.github.com/spec/v1\r?\noid sha256:([0-9a-f]{64})\r?\nsize ([0-9]+)\r?\n?",raw)
    if not m:continue
    fetch(path,m[1].decode(),int(m[2]))
   except Exception as e:report.setdefault("texture_blockers",[]).append({"path":path,"error":str(e)});save()
  for actor,pat in [("Wukong","*/悟空人物/CZ/*"),("Erlang","*/杨戬/CZ/*")]:
   run(exe,args+["-p",pat,"-o",str(output/actor/"textures"),"--texture-format","Png"],actor+"-textures",240)
 report["exports"]=inventory()
 report["status"]="CONVERTED_PENDING_VALIDATION" if mesh_ok else "BLOCKED_NO_CONVERTED_MESH"
 save()
 return 0 if mesh_ok else 1
try:sys.exit(main())
except Exception as e:
 report["status"]="BLOCKED";report["error"]=str(e);traceback.print_exc();save();sys.exit(1)
