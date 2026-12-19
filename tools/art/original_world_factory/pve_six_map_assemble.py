"""Compile exact Batch02/03 sprites and terrain material pages, not a game screenshot."""
from pathlib import Path
import hashlib,json,zipfile,io,math,argparse
import numpy as np
from PIL import Image
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--source-dir',type=Path,required=True)
parser.add_argument('--out-dir',type=Path,required=True)
args=parser.parse_args();SRC=args.source_dir;OUT=args.out_dir;OUT.mkdir(parents=True,exist_ok=True)
TRAILS=[[(0,84),(11.7,80.9),(17.9,76.9),(28,66),(42,61.3),(49.7,61.1),(59.3,63.9),(66.7,67.9),(80,78),(95,72),(107.5,69.7),(114.7,71.9),(128,82),(146,78),(160,66.3),(167.5,63.9),(176.5,66.1),(182.4,69),(191,76)],[(28,66),(21.8,55.1),(20.9,48.3),(23.1,38.7),(22.5,32.4),(18.5,25.6),(19.9,21.9),(27.1,19.1),(34,19.5),(44,23.5),(50.6,24.8),(60,24)],[(80,78),(73,62.4),(73,54.7),(78,46.3),(82.6,40.6),(89.4,34.4),(92.9,30.2),(96,24)],[(128,82),(121,65.6),(121.2,57),(126.8,47),(130.1,38.8),(132.9,28.2),(137.1,22.9),(144.9,20.1),(152.2,21.4),(162.8,27.6),(168.3,28.7),(173,24)],[(28,66),(31.1,83.9),(29.1,93.2),(21.9,103.8),(19,110.6),(19,117.4),(22.1,122.2),(29.9,127.8),(37.8,127.6),(50.2,121.4),(57.4,122.5),(63.6,131.5),(63.4,139),(56.6,149),(54.9,156.3),(57.1,164.7),(53.6,169.3),(42.4,172.7),(33.8,172.7),(19,168)],[(95,72),(99.7,89.2),(98.8,97.7),(93.2,107.3),(92.1,113),(94.9,118),(98.9,123.7),(109,137),(101.2,149.5),(98.3,156.3),(96,168)],[(146,78),(154.6,93.6),(160.5,102.8),(169.5,115.2),(170.4,122.6),(161,132),(150.9,148.4),(144.9,156.3),(137.1,164.7),(138.4,169.8),(149.6,174.2),(158.2,174.2),(173,168)],[(109,137),(123,128.4),(128.5,124.7),(132.5,121.3),(137.1,121.8),(144.9,126.2),(150.9,128.9),(161,132)]]
def sha(b):return hashlib.sha256(b).hexdigest()
def sm(a,b,x):
 t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def distances(x,y):
 d=np.full(np.broadcast_shapes(np.shape(x),np.shape(y)),12.,np.float32)
 for i,r in enumerate(TRAILS):
  for a,b in zip(r,r[1:]):
   dx=b[0]-a[0];dy=b[1]-a[1];t=np.clip(((x-a[0])*dx+(y-a[1])*dy)/(dx*dx+dy*dy),0,1)
   d=np.minimum(d,np.hypot(x-a[0]-dx*t,y-a[1]-dy*t)/(1 if i==0 else .62))
 cx=np.floor((np.clip(np.floor(x*5/192),0,4)+.5)*192/5+.5);cy=np.floor((np.clip(np.floor(y*4/192),0,3)+.5)*192/4+.5)
 c=np.minimum(np.hypot(x-cx,y-cy),np.hypot(x-95,y-72));return d,c

def pool(x,y,d,c):
 n=np.hypot((x-196)/28,(y-111)/51)+.10*np.sin(x*.17+y*.08)+.07*np.cos(y*.18-x*.09)
 arena=sm(.8,1.42,np.maximum(abs((x-y)*25)/780,abs((x+y-191)*13)/400))
 return (1-sm(.75,1.13,n))*sm(12,19,c)*sm(3.1,7,d)*arena

def ground(z,m,r):
 N=3072; M=768;q=(np.arange(M,dtype=np.float32)+.5)*224/M-16.5;x,y=np.meshgrid(q,q);d,c=distances(x,y)
 macro=.5+.5*np.sin(x*.042+1.3*np.sin(y*.036));band=.5+.5*np.sin(y*.083+1.25*np.sin(x*.052));rough=.32*np.sin(x*.84+y*.64)+.17*np.cos(y*1.36-x*.66)
 road=1-sm(.95,2.85,d+rough); shoulder=(1-sm(2.7,4.8,d+rough))*(1-road)
 weights=[sm(.26,.83,band)*.55,sm(.51,.9,macro)*sm(5,13,d)*sm(9,18,c)*.60,np.clip(road+shoulder*.5+(1-sm(9,18,c))*.25,0,1)]
 if r==5:weights += [sm(.008,.32,pool(x,y,d,c)),sm(.42,.90,pool(x,y,d,c))]
 def mask(a):return np.asarray(Image.fromarray(a.astype(np.float32),mode='F').resize((N,N),Image.Resampling.BILINEAR),dtype=np.float32)
 def tile(n,period,phase=0):
  item=m['items'][n-1];name=item.get('macro',{}).get('path',item['path']) if r==6 and n!=7 else item['path']; im=Image.open(io.BytesIO(z.read(name))).convert('RGB'); px=round(period*N/224); a=np.asarray(im.resize((px,px),Image.Resampling.LANCZOS));return a[((np.arange(N)+phase*2)%px)[:,None],((np.arange(N)+phase)%px)[None,:]]
 base=tile(1,9.4 if r==5 else 24.6).astype(np.float32)
 mats=[(8 if r==5 else 2,11.3 if r==5 else 29.5,73),(3 if r==5 else 6,13.4 if r==5 else 25.8,143),(5 if r==5 else 7,8.8,39)]
 if r==5:mats += [(5,10.2,98),(9,8.4,122)]
 for (idx,p,ph),w in zip(mats,weights):
  w=mask(w);base*=1-w[:,:,None];base+=tile(idx,p,ph)*w[:,:,None]
 base*=mask(.95+.07*macro)[:,:,None];f=OUT/f'R{r:02d}_six_ground.webp';Image.fromarray(np.clip(np.rint(base),0,255).astype(np.uint8),'RGB').save(f,quality=96 if r==5 else 93,method=4);return f

def layout(m,r):
 groups={Path(v['path']).stem.split('_')[0]+'_'+Path(v['path']).stem.split('_')[1]:Path(v['path']).stem for v in m['items'] if v['path'].startswith('sprites/')};prefix='VOL' if r==5 else 'WST'; H=f'R{r:02d}-H01';W=f'{prefix}-W01';P=f'{prefix}-P01';selected=[];occupied=[]
 def place(kind,n,xy,height,span):
  id=groups[f'{kind}_{n:02d}'];x,y=xy
  for a,b in [(x,y)]+[(x+dx,y+dy) for rad in [2,4,6,8,10] for dx,dy in [(rad,0),(-rad,0),(0,rad),(0,-rad),(rad,rad),(-rad,rad),(rad,-rad),(-rad,-rad)]]:
   if not 2<=a<190 or not 2<=b<190:continue
   d,c=distances(a,b)
   if d<4.2 or c<13 or max(abs((a-b)*25)/780,abs((a+b-191)*13)/400)<.92 or any(math.hypot(a-u,b-v)<(span+s)*.55 for u,v,s in occupied):continue
   if r==5 and pool(a,b,d,c)>.2:continue
   selected.append([id,a,b,height]);occupied.append((a,b,span));return
 if r==5:
  rows=[(H,2,(43,43),410,10),(H,4,(162,136),295,11),(H,3,(155,18),340,10),(W,10,(35,46),150,6),(W,13,(49,39),135,6),(W,11,(182,90),146,7),(W,12,(184,129),155,7),(W,16,(174,148),105,5),(W,3,(10,148),140,5),(W,10,(50,183),120,5),(W,13,(126,11),145,5)];zones=[(14,12),(45,44),(64,10),(121,12),(151,17),(180,44),(181,96),(177,144),(154,151),(15,146),(48,181),(119,180)];low=[19,20,21,22,23,24,13,15,17,18,32,33,34,35,7,6]
 else:
  rows=[(H,1,(40,43),380,10),(H,3,(154,143),350,12),(H,2,(123,12),310,9),(W,6,(11,16),285,7),(W,8,(47,39),235,6),(W,7,(75,10),245,6),(W,9,(151,16),290,9),(W,7,(178,45),240,6),(W,6,(12,146),290,7),(W,8,(40,181),225,6),(W,9,(122,181),260,8),(W,7,(173,147),240,6),(W,10,(151,149),125,5),(W,4,(154,138),160,6)];zones=[(11,13),(39,43),(77,9),(124,12),(151,16),(178,46),(10,146),(42,181),(122,181),(154,142),(174,147),(184,95)];low=[7,8,9,10,11,12,13,15,16,17,19,20,21,22,25,26,27,29]
 for row in rows:place(*row)
 for k,(x,y) in enumerate(zones):
  for n,(dx,dy) in enumerate([(4,3),(-5,3),(2,-5),(7,-2)]):place(P,low[(k*3+n)%len(low)],(x+dx,y+dy),45+((k*11+n*13)%37),2.4)
 assert len(selected)>30;return selected

for r in (5,6):
 fn=next(SRC.glob(f'TMB_R0{r}_Production*.zip'));z=zipfile.ZipFile(fn);assert z.testzip() is None;m=json.loads(z.read('manifest.json'));pages={};entries={};masters={}
 for n in z.namelist():
  if n.startswith('atlases/') and n.endswith('.png'):
   data=z.read(n);im=Image.open(io.BytesIO(data)).convert('RGBA');target=OUT/f'R{r:02d}_{Path(n).stem}.webp';im.save(target,lossless=True,method=4,exact=True)
   if not np.array_equal(np.asarray(im),np.asarray(Image.open(target).convert('RGBA'))):target.unlink();target=OUT/f'R{r:02d}_{Path(n).name}';target.write_bytes(data)
   page=f'r{r:02d}_'+Path(n).stem;masters[page]=im;pages[page]={'file':target.name,'size':list(im.size),'sha256':sha(target.read_bytes()),'source_sha256':sha(data),'source_file':n}
 for row in m['items']:
  if not row['path'].startswith('sprites/'):continue
  id=Path(row['path']).stem;im=Image.open(io.BytesIO(z.read(row['path']))).convert('RGBA');box=im.getchannel('A').getbbox();page=f'r{r:02d}_'+Path(row['atlas']).stem;x,y,w,h=row['atlas_region_xywh'];assert np.array_equal(np.asarray(im),np.asarray(masters[page].crop((x,y,x+w,y+h))))
  ax,ay=row['anchor_px'];entries[id]={'page':page,'rect':[x,y,w,h],'anchor':[ax/w,ay/h],'visible_height':box[3]-box[1],'source_file':row['path'],'source_sha256':sha(z.read(row['path'])),'anchor_status':row['anchor_status'],'socket_status':row['socket_status']}
 g=ground(z,m,r);positions=layout(m,r);manifest={'schema':'tmb.pve.six_map_batch.v1','realm':r,'source_zip_sha256':sha(fn.read_bytes()),'pages':pages,'entries':entries,'natural_ground':{'file':g.name,'sha256':sha(g.read_bytes()),'size':[3072,3072],'origin':[-16.5,-16.5],'extent':[224,224],'source':'Batch02 periodic / Batch03 macro originals and canonical visual route/camp/hazard masks'},'placements':positions,'status':'SOURCE_ASSEMBLED_NATIVE_PENDING','notes':'No collision or gameplay. Sparse distinctive art; exact atlas pixels. Pivots provisional pending native. No module sockets claimed.'}
 (OUT/f'R{r:02d}_six_map.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n');print('R',r,'pages',[(p['file'],(OUT/p['file']).stat().st_size,p['sha256']) for p in pages.values()],'ground',g.stat().st_size,manifest['natural_ground']['sha256'],'placements',len(positions),'entries',len(entries),flush=True)
