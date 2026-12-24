"""Execute original Effekseer effects using official 1.80.8 WebGL runtime.
F11 pass is source-layer placement only: no invented sword or native gameplay.
"""
import base64, hashlib, http.server, json, os, pathlib, re, shutil, subprocess, sys, threading, time, urllib.parse, zipfile, tarfile
from PIL import Image, ImageDraw
from playwright.sync_api import sync_playwright
P=pathlib.Path
root=P(os.environ.get("RUNNER_TEMP","/tmp"))/"f11-source-mastery"
out=P(os.environ.get("F11_EVIDENCE","f11-source-evidence")).resolve()
site=root/"site"; downloads=root/"downloads"; originals=site/"originals"
for p in (out,site,downloads,originals):p.mkdir(parents=True,exist_ok=True)
status={"runtime":"EffekseerForWebGL 1.80.8","source_preview":[],"f11_layer_pass":None,"beauty":"UNREVIEWED","limitations":["Native authored source playback, not original editor UI","No giant sword model or rig is substituted","F11 layer pass is not full F11"]}
def run(*args,**kw):return subprocess.run(list(map(str,args)),check=True,**kw)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dl(url,dst,expected=None):
 run("curl","--fail","--location","--silent","--show-error","--retry","2","--connect-timeout","20","--max-time","120","-o",dst,url)
 h=sha(dst)
 if expected and h!=expected:raise RuntimeError("sha256 mismatch "+str(dst))
 return {"url":url,"sha256":h,"bytes":dst.stat().st_size}
def unzip(path,dst):
 dst.mkdir(parents=True,exist_ok=True)
 with zipfile.ZipFile(path) as z:
  for name in z.namelist():
   if not (dst.resolve()/(name)).resolve().is_relative_to(dst.resolve()):raise RuntimeError("unsafe archive member")
  z.extractall(dst)
def save():
 (out/"receipt.json").write_text(json.dumps(status,indent=2,ensure_ascii=False))
def fetch():
 status["downloads"]={}
 p=downloads/"runtime.zip"
 status["downloads"]["runtime"]=dl("https://github.com/effekseer/Effekseer/releases/download/1808/EffekseerForWebGL1.80.8.zip",p,"cf52e634f7db0c46d925561341170b0c44cfb33b3299c852ee72018e18fce57e")
 unzip(p,root/"runtime")
 runtime=next((root/"runtime").rglob("effekseer.wasm"))
 js=next((x for x in runtime.parent.glob("effekseer*.js") if x.name in ("effekseer.js","effekseer.min.js")),None)
 if not js:raise RuntimeError("runtime JS missing")
 shutil.copy2(runtime,site/"effekseer.wasm");shutil.copy2(js,site/"effekseer.js")
 shutil.copy2(next((root/"runtime").rglob("three.min.js")),site/"three.min.js")
 p=downloads/"EffectMaterials.zip"
 status["downloads"]["cc0"]=dl("https://codeload.github.com/effekseer/EffectMaterials/zip/162a780db4f967e6dbb0e2cf634520b5700a0a3f",p)
 unzip(p,root/"cc0");src=next((root/"cc0").glob("*/Effects"))
 shutil.copytree(src,originals/"cc0",dirs_exist_ok=True)
 try:
  p=downloads/"Pierre02_130.zip"
  status["downloads"]["pierre"]=dl("https://effekseer.github.io/contributes/Pierre02_130.zip",p)
  unzip(p,originals/"pierre")
 except Exception as exc:status["pierre_acquisition_error"]=str(exc)
 shutil.copy2(P(__file__).with_name("capture.html"),site/"capture.html")
 # Archive complete original source packages, not just screenshots.
 for p in downloads.glob("*.zip"):shutil.copy2(p,out/p.name)
 inventory=[]
 for p in originals.rglob("*"):
  if p.is_file():inventory.append({"path":p.relative_to(originals).as_posix(),"bytes":p.stat().st_size,"sha256":sha(p)})
 (out/"source_inventory.json").write_text(json.dumps(inventory,indent=2))
 save()
def uri(p):return "/"+urllib.parse.quote(p.relative_to(site).as_posix(),safe="/")
def encode(frames,video,fps=60):
 run("ffmpeg","-y","-v","error","-framerate",fps,"-i",frames/"%04d.png","-c:v","libx264","-crf",19,"-pix_fmt","yuv420p","-movflags","+faststart",video)
def capture(page,key,events,frames,mode,video):
 folder=root/"frames"/key;folder.mkdir(parents=True,exist_ok=True)
 page.evaluate("args=>window.setup(args[0],args[1])",[mode,events])
 for i in range(frames):
  data=page.evaluate("()=>window.step()")
  (folder/f"{i:04d}.png").write_bytes(base64.b64decode(data.split(",",1)[1]))
 encode(folder,video)
 sample=[]
 for i in [min(frames-1,x) for x in ([12,30,60,90] if mode=="source" else [30,65,105,145,191,221,235,270])]:
  im=Image.open(folder/f"{i:04d}.png").convert("RGB")
  im.thumbnail((480,270));sample.append((i,im.copy()))
 return sample
class Quiet(http.server.SimpleHTTPRequestHandler):
 def log_message(self,*args):pass
def render():
 import functools
 server=http.server.ThreadingHTTPServer(("127.0.0.1",0),functools.partial(Quiet,directory=str(site)))
 threading.Thread(target=server.serve_forever,daemon=True).start()
 with sync_playwright() as pw:
  exe=shutil.which("google-chrome") or shutil.which("chromium") or shutil.which("chromium-browser")
  browser=pw.chromium.launch(executable_path=exe,headless=True,args=["--no-sandbox","--disable-dev-shm-usage","--use-gl=angle","--use-angle=swiftshader","--enable-unsafe-swiftshader"])
  page=browser.new_page(viewport={"width":1280,"height":720},device_scale_factor=1)
  page.on("pageerror",lambda e:status.setdefault("page_errors",[]).append(str(e)))
  page.goto(f"http://127.0.0.1:{server.server_port}/capture.html")
  status["webgl"]=page.evaluate("()=>window.boot(1280,720)")
  cc0=originals/"cc0"
  requested=[("holy",cc0/"ef_holy01.efkefc"),("storm",cc0/"ef_wind03.efkefc"),("lightning",cc0/"ef_lightning03.efkefc"),("impact",cc0/"ef_parts_hit01.efkefc")]
  # Legacy Pierre files are run without any rewriting if distributable runtime binaries exist.
  legacy=[p for p in (originals/"pierre").rglob("*") if p.suffix.lower() in (".efk",".efkefc")]
  order=lambda p: (not bool(re.search(r"gate|storm|lightning|sacred|cosmic|moon",p.stem,re.I)),p.name)
  for i,p in enumerate(sorted(legacy,key=order)[:6]):requested.append(("pierre_"+str(i),p))
  loaded={}; tiles=[]
  for key,p in requested:
   record={"key":key,"source":p.relative_to(originals).as_posix(),"sha256":sha(p) if p.exists() else None}
   try:
    page.evaluate("args=>window.load(args[0],args[1])",[key,uri(p)])
    samples=capture(page,key,[{"frame":0,"key":key}],96,"source",out/(key+"_original.mp4"))
    loaded[key]=p;record["status"]="native_capture";record["video"]=key+"_original.mp4"
    tiles.append((p.stem,samples[1][1],samples[2][1]))
   except Exception as e:record.update(status="FAILED",error=str(e))
   status["source_preview"].append(record);save()
  # Compose actual authored source layers only. No synthetic sword geometry or invented art.
  # Exact role timing follows F11 storyboard; scales/placement are review parameters.
  required=["holy","storm","lightning","impact"]
  if all(k in loaded for k in required):
   events=[{"frame":0,"key":"holy","x":-4,"y":0.2,"z":2,"scale":0.8},
    {"frame":39,"key":"storm","x":0,"y":8.5,"z":0,"scale":1.7},
    {"frame":49,"key":"lightning","x":0,"y":7,"z":0,"scale":1.4},
    {"frame":78,"key":"holy","x":0,"y":0.1,"z":0,"scale":1.8},
    {"frame":101,"key":"holy","x":0,"y":8,"z":0,"scale":1.5},
    {"frame":207,"key":"lightning","x":0,"y":4,"z":0,"scale":1.2},
    {"frame":222,"key":"impact","x":0,"y":0.2,"z":0,"scale":2.0},
    {"frame":222,"key":"storm","x":0,"y":0.3,"z":0,"scale":0.8}]
   gate=next((k for k,p in loaded.items() if k.startswith("pierre") and re.search("gate",p.stem,re.I)),None)
   if gate:events.append({"frame":48,"key":gate,"x":0,"y":8,"z":0,"scale":1.4})
   (out/"F11_source_layers_timeline.json").write_text(json.dumps(events,indent=2))
   samples=capture(page,"F11_layers",events,300,"f11",out/"F11_native_source_layers.mp4")
   sheet=Image.new("RGB",(960,4*302),(20,26,37));d=ImageDraw.Draw(sheet)
   for i,(f,im) in enumerate(samples):
    x=(i%2)*480;y=(i//2)*302;sheet.paste(im,(x,y));d.text((x+8,y+274),f"{f/60:.2f} s — native effect layer pass",fill="white")
   sheet.save(out/"F11_source_layers.jpg",quality=92)
   status["f11_layer_pass"]={"status":"CAPTURED_INCOMPLETE_F11","frames":300,"fps":60,"resolution":[1280,720],"source_gate":gate,"missing":["giant sword manifestation","actor animation","final map","beauty acceptance"]}
  if tiles:
   sheet=Image.new("RGB",(960,len(tiles)*300),(20,26,37));d=ImageDraw.Draw(sheet)
   for i,(name,a,b) in enumerate(tiles):
    y=i*300;sheet.paste(a,(0,y));sheet.paste(b,(480,y));d.text((10,y+274),name+" — original native playback",fill="white")
   sheet.save(out/"original_native_sources.jpg",quality=91)
  browser.close();save()
 server.shutdown()
try:fetch();render()
except Exception as e:status["fatal"]=str(e);save();raise
