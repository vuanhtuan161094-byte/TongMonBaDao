import concurrent.futures, json, pathlib, urllib.request, re
from html.parser import HTMLParser
class Page(HTMLParser):
 def __init__(self):super().__init__();self.links=[];self.cur=None;self.title=False;self.t=[];self.buttons=[]
 def handle_starttag(self,tag,attrs):
  a=dict(attrs)
  if tag=='title':self.title=True
  if tag=='a':self.cur=[a.get('href',''),'']
  if tag=='button':self.buttons.append({k:v for k,v in a.items() if k in ('id','class','type','title')})
 def handle_data(self,d):
  if self.title:self.t.append(d)
  if self.cur is not None:self.cur[1]+=d
 def handle_endtag(self,t):
  if t=='title':self.title=False
  if t=='a' and self.cur is not None:self.links.append(self.cur);self.cur=None
def inspect(i):
 u=f'https://www.cgmszj.com/model/{i}.html';r={'id':i,'page':u}
 try:
  with urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'}),timeout=20) as res:
   b=res.read(2000000);r.update(http=res.status,resolved=res.geturl())
  h=b.decode('utf-8','replace');p=Page();p.feed(h)
  r.update(title=''.join(p.t),html_size=len(b),download_anchors=[{'text':a[1].strip()[:100],'href':a[0]} for a in p.links if ('下载' in a[1] or 'download' in a[1].lower())][:20],has_download_text='立即下载' in h,has_free='官方价格' in h and '免费' in h,downloaded=False)
 except Exception as e:r.update(error=str(e),downloaded=False)
 return r
ids=[103806,133330,103155,112085,130450,130452,123082,122065]
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as ex:rows=list(ex.map(inspect,ids))
pathlib.Path('cfp07-output').mkdir(exist_ok=True);pathlib.Path('cfp07-output/cg-official-page-audit.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2));print(json.dumps(rows,ensure_ascii=False,indent=2))
