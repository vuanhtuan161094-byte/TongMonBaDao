"""Extend recovered WK/NLT native motion only. Reuse verified meshes and four JSON exports.
No invented clips, no retarget, no new rig. Montage metadata remains separate.
"""
import argparse, pathlib, json, hashlib, urllib.request, urllib.parse, re, base64, zipfile, subprocess, struct, os, traceback
import numpy as np
p=argparse.ArgumentParser()
p.add_argument("prior");p.add_argument("previous");p.add_argument("output")
a=p.parse_args()
prior=pathlib.Path(a.prior);previous=pathlib.Path(a.previous);out=pathlib.Path(a.output);out.mkdir(parents=True,exist_ok=True)
catalog=json.loads(pathlib.Path(__file__).with_name("blackmyth_wk_nlt_catalog.json").read_text(encoding="utf-8"))
repo=catalog["source"];pin=catalog["pin"];work=out.parent/"motion-work";work.mkdir(exist_ok=True)
source=work/"source";meta=out/"json";meta.mkdir(exist_ok=True)
report={"pin":pin,"status":"PARTIAL","rows":[],"counts":{},"visual_approval":False}
def save():
 report["counts"]={s:sum(r.get("status")==s for r in report["rows"]) for s in sorted({r.get("status","PENDING") for r in report["rows"]})}
 (out/"receipt.json").write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding="utf-8")
def request(url):
 return urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"TMB-native-motion-library","Accept":"application/vnd.github+json"}),timeout=100)
def download(url,limit):
 with request(url) as f: b=f.read(limit+1)
 assert len(b)<=limit
 return b
def fetch(row):
 path=row["path"];oid=row["git_blob"]
 # Read the Git blob, not an unverified LFS URL. Raw pointer first, API only when needed.
 rawurl="https://raw.githubusercontent.com/"+repo+"/"+pin+"/"+urllib.parse.quote(path,safe="/")
 try:raw=download(rawurl,1024)
 except Exception:raw=b""
 def gitsha(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
 if gitsha(raw)!=oid:
  raw=base64.b64decode(json.loads(download("https://api.github.com/repos/"+repo+"/git/blobs/"+oid,100000))["content"])
 assert gitsha(raw)==oid
 m=re.fullmatch(rb"version https://git-lfs.github.com/spec/v1\r?\noid sha256:([a-f0-9]{64})\r?\nsize ([0-9]+)\r?\n?",raw)
 assert m, "not a valid LFS pointer"
 sha=m[1].decode();n=int(m[2]);assert 0<n<128*1024*1024
 dst=source/path;dst.parent.mkdir(parents=True,exist_ok=True)
 b=download("https://media.githubusercontent.com/media/"+repo+"/"+pin+"/"+urllib.parse.quote(path,safe="/"),n)
 assert len(b)==n and hashlib.sha256(b).hexdigest()==sha and b[:4]==bytes.fromhex("c1832a9e")
 dst.write_bytes(b);return sha,n
def chunks(b):
 off=0
 while off+32<=len(b):
  name,flag,size,count=struct.unpack_from("<20siii",b,off);off+=32
  assert size>=0 and count>=0 and off+size*count<=len(b)
  yield name.rstrip(b"\0"),size,count,b[off:off+size*count]
  off+=size*count
 assert off==len(b)
def skeleton(actor):
 src=max((prior/"export"/actor).rglob("*.pskx"),key=lambda f:f.stat().st_size)
 ch={k:(z,n,b) for k,z,n,b in chunks(src.read_bytes())}
 assert ch[b"PNTS0000"][1]>0 and ch[b"RAWWEIGHTS"][1]>0
 size,nb,braw=ch[b"REFSKELT"];assert size==120
 bones=[struct.unpack_from("<64siii4f3f",braw,i) for i in range(0,len(braw),120)]
 names=[x[0].split(b"\0")[0].decode("utf-8") for x in bones]
 assert len(set(names))==len(names)==nb
 return braw,names,np.array([x[8:11] for x in bones]),np.array([x[4:8] for x in bones])
def cv(curve,frames):
 ts=curve["Times"];vs=curve["Values"];assert len(ts)==len(vs)
 if not ts:
  assert curve["bHasDefaultValue"];return np.full(len(frames),curve["DefaultValue"],dtype=float)
 xs=np.array([x["Value"] for x in ts]);ys=np.array([x["Value"] for x in vs])
 assert np.all(np.diff(xs)>0) and np.isfinite(ys).all()
 assert len(xs)<2 or np.max(np.diff(xs))<=1,"sparse curve: exact interpolation not implemented"
 return np.interp(frames,xs,ys)
def ue_q(rot):
 r,p,y=np.moveaxis(np.radians(rot)*.5,-1,0);sr,sp,sy=np.sin(r),np.sin(p),np.sin(y);cr,cp,cy=np.cos(r),np.cos(p),np.cos(y)
 return np.stack([cr*sp*sy-sr*cp*cy,-cr*sp*cy-sr*cp*sy,cr*cp*sy-sr*sp*cy,cr*cp*cy+sr*sp*sy],axis=-1)
def chunk(name,size,count,raw):
 assert len(raw)==size*count
 return struct.pack("<20siii",name.encode(),20090127 if name=="ANIMHEAD" else 0,size,count)+raw
def convert(jpath,actor,clip):
 braw,names,bp,bq=skels[actor];nb=len(names)
 d={x["Type"]:x.get("Properties",{}) for x in json.loads(jpath.read_bytes())}
 assert d["FKControlRig"]["ApplyMode"].endswith("::Direct")
 assert d["MovieScene"]["TickResolution"]["Numerator"]==30 and d["MovieScene"]["TickResolution"].get("Denominator",1)==1
 cc=d["MovieSceneControlRigParameterSection"]["TransformParameterNamesAndCurves"];cm={x["ParameterName"].removesuffix("_CONTROL"):x for x in cc}
 assert len(cm)==len(cc) and set(cm)<=set(names)
 missing=sorted(set(names)-set(cm))
 n=round(d["AnimSequence"]["SequenceLength"]*30)+1;assert 1<n<=3600
 frames=np.arange(n);t=np.broadcast_to(bp,(n,nb,3)).copy();q=np.broadcast_to(bq,(n,nb,4)).copy();sc=np.ones_like(t)
 for i,name in enumerate(names):
  if name not in cm:continue
  x=cm[name];v=lambda k:np.stack([cv(x[k+(f"[{b}]" if b else "")],frames) for b in range(3)],axis=-1)
  t[:,i]=v("Translation");t[:,i,1]*=-1;q[:,i]=ue_q(v("Rotation"));q[:,i,1]*=-1
  if i==0:q[:,i,3]*=-1
  sc[:,i]=v("Scale")
 for f in range(1,n):
  flip=np.sum(q[f]*q[f-1],axis=1)<0;q[f,flip]*=-1
 assert np.isfinite(t).all() and np.isfinite(q).all() and np.isfinite(sc).all()
 assert np.max(np.abs(np.linalg.norm(q,axis=-1)-1))<1e-3
 key=np.concatenate([t,q,np.ones((n,nb,1))],axis=-1).astype("<f4").tobytes()
 scale=np.concatenate([sc,np.ones((n,nb,1))],axis=-1).astype("<f4").tobytes()
 assert len(clip.encode())<64
 info=struct.pack("<64s64s4i3f3i",clip.encode(),b"None",nb,0,0,n*nb,0.,float(n),30.,0,0,n)
 psa=out/actor/(clip+".psa");psa.parent.mkdir(exist_ok=True)
 psa.write_bytes(chunk("ANIMHEAD",0,0,b"")+chunk("BONENAMES",120,nb,braw)+chunk("ANIMINFO",168,1,info)+chunk("ANIMKEYS",32,n*nb,key)+chunk("SCALEKEYS",16,n*nb,scale))
 return {"status":"PSA_RECOVERED_PENDING_PLAYBACK" if not missing else "PSA_RECOVERED_WITH_UNMATCHED_BONES","psa":str(psa.relative_to(out)),"sha256":hashlib.sha256(psa.read_bytes()).hexdigest(),"source_frames":n,"source_fps":30,"bone_count":nb,"missing_controls_at_bind":missing}
skels={x:skeleton(x) for x in ("Wukong","Erlang")}
tool=download("https://github.com/joric/CUE4Parse.CLI/releases/download/cli-0.2.0/CUE4Parse.CLI-0.2.0-Win64-bin.zip",17133627)
assert len(tool)==17133627 and hashlib.sha256(tool).hexdigest()=="547f3c584fafb9ea0e0628eceb6a680f9ef0d71814605f4a8896612adaf8347e"
z=work/"cli.zip";z.write_bytes(tool)
with zipfile.ZipFile(z) as f:f.extractall(work/"cli")
exe=next((work/"cli").rglob("cue4parse.exe"))
rows=[x for x in catalog["files"] if x["kind"] in ("sequence","montage")]
# Fetch all missing packages first so montage references can resolve against the same source tree.
for row in rows:
 clip=pathlib.PurePosixPath(row["path"]).stem;actor="Erlang" if "/杨戬/" in row["path"] else "Wukong"
 info={**row,"actor":actor,"clip":clip,"status":"PENDING"};report["rows"].append(info)
 if clip in catalog["prior_sequences"]:
  prior_json=next(previous.rglob(clip+".json"),None)
  if prior_json:
   info["reused_json"]=str(prior_json);continue
 try:
  sha,n=fetch(row);info.update({"source_sha256":sha,"source_bytes":n})
 except Exception as e:info.update(status="SOURCE_BLOCKED",error=str(e))
 save()
for info in report["rows"]:
 if info["status"]=="SOURCE_BLOCKED":continue
 clip=info["clip"];actor=info["actor"];target=meta/actor/clip;target.mkdir(parents=True,exist_ok=True)
 try:
  if info.get("reused_json"):
   jpath=target/(clip+".json");jpath.write_bytes(pathlib.Path(info["reused_json"]).read_bytes())
  else:
   # Source names are unique in the two-character catalogue.
   rr=subprocess.run([str(exe),"-i",str(source/"BlackMyth"),"-g","GAME_UE5_4","-p","*/"+clip+".uasset","-f","json","-o",str(target),"-v"],capture_output=True,timeout=150)
   (target/"parse.log").write_bytes(rr.stdout+b"\n"+rr.stderr)
   jpath=next(target.rglob(clip+".json"))
  info["json_sha256"]=hashlib.sha256(jpath.read_bytes()).hexdigest()
  d=json.loads(jpath.read_bytes())
  classes={x.get("Type") for x in d}
  if "AnimSequence" in classes:
   info["kind"]="sequence";info.update(convert(jpath,actor,clip))
  elif "AnimMontage" in classes:
   info["kind"]="montage"
   info["status"]="MONTAGE_METADATA_RECOVERED_PENDING_SEQUENCE_BIND"
   info["montage_json"]=str(jpath.relative_to(out))
  else:raise ValueError("missing native animation class")
 except Exception as e:info.update(status="CONVERSION_BLOCKED",error=str(e))
 save()
clips={x["clip"]:x for x in report["rows"] if x.get("psa")}
schedules={}
for row in report["rows"]:
 if row.get("status")!="MONTAGE_METADATA_RECOVERED_PENDING_SEQUENCE_BIND":continue
 try:
  m=next(x for x in json.loads((out/row["montage_json"]).read_bytes()) if x["Type"]=="AnimMontage")["Properties"]
  tracks=[]
  for tr in m["SlotAnimTracks"]:
   segs=[]
   for seg in tr["AnimTrack"]["AnimSegments"]:
    clip=seg["AnimReference"]["ObjectName"].split("'")[1]
    assert clip in clips,clip
    assert seg["AnimEndTime"]<=(clips[clip]["source_frames"]-1)/30+1e-4
    segs.append({"sequence":clip,"start_position_seconds":seg["StartPos"],"source_start_seconds":seg["AnimStartTime"],"source_end_seconds":seg["AnimEndTime"],"play_rate":seg["AnimPlayRate"],"loops":seg["LoopingCount"]})
   tracks.append({"slot":tr["SlotName"],"segments":segs})
  schedules[row["clip"]]={"source_length_seconds":m["SequenceLength"],"rate_scale":m.get("RateScale",1.0),"tracks":tracks,"source_sections":m.get("CompositeSections",[]),"source_notifies":m.get("Notifies",[]),"runtime_playback_verified":False}
  row["status"]="MONTAGE_REFERENCES_RESOLVED_PENDING_PLAYBACK"
 except Exception as e:row.update(status="CONVERSION_BLOCKED",error=repr(e))
(out/"montage_schedules.json").write_text(json.dumps(schedules,ensure_ascii=False,indent=2),encoding="utf-8")
report["status"]="INTAKE_COMPLETE_PENDING_PLAYBACK"
save()
# A blocked clip is visible in the receipt and is never treated as a completed action.
if any(x["status"] in ("SOURCE_BLOCKED","CONVERSION_BLOCKED","PENDING") for x in report["rows"]):raise SystemExit(1)
