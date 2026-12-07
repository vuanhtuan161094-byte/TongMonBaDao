"""Research only. Use the public free-download UI; never bypass login, paywall or CAPTCHA."""
import hashlib,json,pathlib,re,sys,zipfile,shutil,stat
from playwright.sync_api import sync_playwright
root=pathlib.Path(sys.argv[1]); out=pathlib.Path(sys.argv[2])
root.mkdir(parents=True,exist_ok=True); out.mkdir(parents=True,exist_ok=True)
SOURCES=[
 ("CN134126","https://www.cgmszj.com/model/134126.html","Chinese chibi swordsman; research candidate"),
 ("CN133060","https://www.cgmszj.com/model/133060.html","Chinese chibi scholar; research candidate"),
 ("CN133230","https://www.cgmszj.com/model/133230.html","Chinese chibi Taoist mage; research candidate"),
 ("CN133237","https://www.cgmszj.com/model/133237.html","Chinese chibi talisman user; research candidate"),
 ("CN135760","https://www.cgmszj.com/model/135760.html","Chinese black-gold cultivator; proportion to review"),
 ("GOLD","https://xiuxian2025.itch.io/01-gold-cultivator","Xianxia rigged; confirm chibi visually"),
 ("WATER","https://xiuxian2025.itch.io/you-own-this-xianxia-cultivator","Xianxia rigged; confirm chibi visually"),
 ("EARTH","https://xiuxian2025.itch.io/low-poly-3d-xianxia-daoist-cultivator-model-rigged-and-animated-for-fantasy-rpgs","Xianxia rigged; confirm chibi visually"),
 ("INK_FAN","https://www.meshy.ai/posts/01a1eee9-a601-77ed-b11c-78b10d05d6f5","Q-style Chinese hanfu scholar; guofeng silhouette reference only; confirm actual suitability"),
 ("CN_QUAD_MAYA","https://www.aigei.com/item/q_ban_gu_dai_xi.html","Chinese Q-style swordsman quad topology; Maya MB format metadata-only, not Blender-compatible"),
]
EXT={".glb",".gltf",".fbx",".blend",".bin",".png",".jpg",".jpeg",".webp",".tga",".bmp",".dds"}
MODEL={".glb",".gltf",".fbx",".blend"}
records=[]
def sha(p):
 h=hashlib.sha256()
 with p.open("rb") as f:
  for b in iter(lambda:f.read(1024*1024),b""):h.update(b)
 return h.hexdigest()
def unpack(p,d):
 if p.stat().st_size>180*1024*1024:raise ValueError("download exceeds 180 MiB")
 if p.suffix.lower() in MODEL:
  dest=d/p.name
  if p!=dest:shutil.copy2(p,dest)
 elif zipfile.is_zipfile(p):
  with zipfile.ZipFile(p) as z:
   files=[x for x in z.infolist() if not x.is_dir() and pathlib.PurePosixPath(x.filename).suffix.lower() in EXT]
   if sum(x.file_size for x in files)>450*1024*1024:raise ValueError("archive expansion limit")
   for x in files:
    q=pathlib.PurePosixPath(x.filename.replace("\\","/"))
    if q.is_absolute() or ".." in q.parts or ":" in q.parts[0] or stat.S_ISLNK(x.external_attr>>16):raise ValueError("unsafe archive member")
    dst=d.joinpath(*q.parts);dst.parent.mkdir(parents=True,exist_ok=True)
    with z.open(x) as src,dst.open("wb") as f:shutil.copyfileobj(src,f)
 else:raise ValueError("not an allowed model or ZIP")
 return sorted(str(x.relative_to(root)) for x in d.rglob("*") if x.is_file() and x.suffix.lower() in MODEL and x!=p)
def choose(page,pattern):
 for role in ("button","link"):
  loc=page.get_by_role(role,name=re.compile(pattern,re.I))
  for i in range(min(loc.count(),6)):
   el=loc.nth(i)
   if el.is_visible():
    el.click(timeout=6000);return True
 loc=page.get_by_text(re.compile(pattern,re.I),exact=True)
 if loc.count() and loc.first.is_visible():
  loc.first.click(timeout=6000);return True
 return False
try:
 with sync_playwright() as pw:
  try:browser=pw.chromium.launch(channel="chrome",headless=True,args=["--no-sandbox"])
  except Exception:
   browser=pw.chromium.launch(headless=True,args=["--no-sandbox"])
  for ident,url,description in SOURCES:
   row={"id":ident,"url":url,"description":description,"status":"HOLD","scope":"RESEARCH ONLY; no redistribution of raw files"}
   ctx=browser.new_context(accept_downloads=True)
   downloads=[]
   ctx.on("page",lambda p:p.on("download",lambda d:downloads.append(d)))
   page=ctx.new_page()
   try:
    page.goto(url,wait_until="domcontentloaded",timeout=25000)
    page.wait_for_timeout(1600)
    row["title"]=page.title()
    body=page.locator("body").inner_text(timeout=8000)
    row["page_text_excerpt"]=body[:3500]
    row["observed_url"]=page.url
    row["license_status"]="UNVERIFIED_RESEARCH_ONLY"
    row["observed_price"]="UNVERIFIED"
    row["declared_metadata"]={}
    for key,pattern in (("vertices",r"顶点数\s*([0-9,]+)"),("faces",r"面数\s*([0-9,]+)"),("materials",r"材质数\s*([0-9,]+)"),("textures",r"贴图数\s*([0-9,]+)")):
     hit=re.search(pattern,body)
     if hit:row["declared_metadata"][key]=int(hit.group(1).replace(",",""))
    if "itch.io" in url:
     hit=re.search(r"\$\s*([0-9]+(?:\.[0-9]+)?)\s*USD",body,re.I)
     if hit:row["observed_price"]="USD "+hit.group(1)
     elif re.search(r"Name your own price|free download",body,re.I):row["observed_price"]="FREE_OR_PWYW_VISIBLE"
     if not re.search(r"Name your own price|free download",body,re.I):
      row["reason"]="No explicit free/PWYW route visible"
     else:
      choose(page,r"^Download Now$")
      page.wait_for_timeout(1000)
      choose(page,r"^No thanks, just take me to the downloads$")
      page.wait_for_timeout(1300)
      if len(ctx.pages)>1:page=ctx.pages[-1]
      if not downloads:choose(page,r"^Download$")
      page.wait_for_timeout(3000)
    elif "cgmszj.com" in url:
     if "免费" in body:row["observed_price"]="FREE_ADVERTISED"
     if "免费" not in body:row["reason"]="Free status not visible"
     else:
      choose(page,r"^立即下载$")
      page.wait_for_timeout(2200)
      if len(ctx.pages)>1:page=ctx.pages[-1]
      current=page.locator("body").inner_text(timeout=5000)
      if re.search(r"手机号登录|微信登录|请输入密码|验证码|扫码登录",current):
       row["reason"]="Requires login/CAPTCHA; not bypassed"
      else:
       choose(page,r"^免费下载$|^下载文件$|^确认下载$")
       page.wait_for_timeout(2500)
    elif "meshy.ai" in url:
     # Only normal public UI. No preview-buffer extraction, account creation or hidden endpoints.
     row["license_status"]="CC0_ADVERTISED_NOT_INDEPENDENTLY_VERIFIED" if "CC0" in body else "UNVERIFIED_RESEARCH_ONLY"
     row["observed_price"]="FREE_ADVERTISED" if re.search(r"free|CC0",body,re.I) else "UNVERIFIED"
     if row["license_status"].startswith("CC0") and choose(page,r"^Download(?: Free 3D Model| Model)?$"):
      page.wait_for_timeout(1500)
      if len(ctx.pages)>1:page=ctx.pages[-1]
      current=page.locator("body").inner_text(timeout=6000)
      if re.search(r"Sign in to download|Log in to download|Create an account to download|登录后下载",current,re.I):
       row["reason"]="Requires account; not bypassed"
      elif not downloads:
       choose(page,r"^GLB$|^Download GLB$")
       page.wait_for_timeout(3000)
     else:row["reason"]="No explicit public CC0 download control visible"
    elif "aigei.com" in url:
     row["status"]="HOLD_FORMAT"
     row["reason"]="Metadata-only Maya binary (.mb); no supported Blender source format verified"
    if downloads:
     dl=downloads[0];filename=pathlib.Path(dl.suggested_filename).name
     incoming=root/("_incoming_"+ident);incoming.mkdir(exist_ok=True)
     p=incoming/filename;dl.save_as(p)
     d=root/ident;d.mkdir(exist_ok=True)
     models=unpack(p,d)
     row.update(download_name=filename,download_sha256=sha(p),bytes=p.stat().st_size,models=models,status="DOWNLOADED" if models else "HOLD")
    elif "reason" not in row:row["reason"]="No actual file offered by public UI; may require login or manual access"
   except Exception as e:row["reason"]=str(e)[:700]
   finally:
    records.append(row)
    ctx.close()
    (out/"source_registry.json").write_text(json.dumps(records,indent=2,ensure_ascii=False))
  browser.close()
except Exception as e:
 records.append({"status":"BLOCKED","reason":"Browser unavailable: "+str(e)[:1000]})
finally:
 (out/"source_registry.json").write_text(json.dumps(records,indent=2,ensure_ascii=False))
print(json.dumps([{k:r.get(k) for k in ("id","status","reason","models")} for r in records],ensure_ascii=False))
