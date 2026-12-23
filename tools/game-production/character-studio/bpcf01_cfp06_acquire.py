"""Acquire publicly offered free downloads only; never bypass login/payment."""
import requests, pathlib, json, re, hashlib, zipfile, io
from bs4 import BeautifulSoup
out=pathlib.Path("cfp06-output");out.mkdir(exist_ok=True)
rows=[]
s=requests.Session();s.headers["User-Agent"]="Mozilla/5.0"
url="https://easyforge.itch.io/giant-monster-spiders-free-sample"
r={"source":url,"name":"Squinty"}
try:
 p=s.get(url,timeout=30);p.raise_for_status();html=BeautifulSoup(p.text,"html.parser")
 assert "giant-monster-spiders-free-sample" in p.url
 # Normal itch.io free download UI: generate the download page, then follow its free download link.
 csrf=html.find("meta",attrs={"name":"csrf_token"})
 token=csrf.get("content") if csrf else s.cookies.get("itchio_token","")
 r["page_status"]=p.status_code
 r["download_buttons"]=[{"text":x.get_text(" ",strip=True)[:80],"href":x.get("href"),"upload_id":x.get("data-upload_id")} for x in html.select("a.download_btn, a[data-upload_id], button[data-upload_id]")]
 gen=s.post(url+"/download_url",data={"csrf_token":token},headers={"X-Requested-With":"XMLHttpRequest","Referer":url},timeout=30)
 gen.raise_for_status();j=gen.json();nexturl=j.get("url")
 assert nexturl and nexturl.startswith("https://easyforge.itch.io/"), "No official free download page"
 page=s.get(nexturl,timeout=30);page.raise_for_status();h=BeautifulSoup(page.text,"html.parser")
 links=h.select("a.download_btn[data-upload_id],button[data-upload_id],a[data-upload_id]")
 r["free_downloads"]=[{"text":x.get_text(" ",strip=True)[:100],"upload_id":x.get("data-upload_id")} for x in links]
 assert len(links)==1,"Expected exactly one public free sample upload"
 upload=links[0]["data-upload_id"];assert upload.isdigit()
 csrf=h.find("meta",attrs={"name":"csrf_token"});token=csrf.get("content") if csrf else token
 q=s.post(url+"/file/"+upload,data={"csrf_token":token},headers={"X-Requested-With":"XMLHttpRequest","Referer":page.url},timeout=30)
 q.raise_for_status();a=q.json();download=a.get("url")
 assert download and download.startswith("https://"),"No official signed free download URL"
 with s.get(download,stream=True,timeout=90) as b:
  b.raise_for_status(); buf=bytearray()
  for chunk in b.iter_content(1024*1024):
   buf.extend(chunk);assert len(buf)<99*1024*1024,"Too large for bounded sample"
 z=zipfile.ZipFile(io.BytesIO(buf));assert z.testzip() is None
 r.update(status="ACQUIRED",bytes=len(buf),sha256=hashlib.sha256(buf).hexdigest(),members=[{"name":x.filename,"size":x.file_size} for x in z.infolist() if x.filename.lower().endswith((".glb",".fbx","license.txt"))])
 (out/"Squinty-free-original.zip").write_bytes(buf)
except Exception as e:r.update(status="NOT_ACQUIRED",error=repr(e))
rows.append(r)
for n in [130450,130452,122065,134799]:
 u=f"https://www.cgmszj.com/model/{n}.html";r={"source":u,"id":n}
 try:
  p=s.get(u,timeout=20);h=BeautifulSoup(p.text,"html.parser");r.update(http=p.status_code,title=h.title.get_text(strip=True) if h.title else "",download_links=[{"text":x.get_text(" ",strip=True)[:100],"href":x.get("href")} for x in h.select("a[href]") if "下载" in x.get_text(" ",strip=True)][:20],status="PAGE_INSPECTED_ONLY")
 except Exception as e:r.update(status="NOT_ACQUIRED",error=repr(e))
 rows.append(r)
(out/"receipt.json").write_text(json.dumps(rows,ensure_ascii=False,indent=2));print(json.dumps(rows,ensure_ascii=False,indent=2))
