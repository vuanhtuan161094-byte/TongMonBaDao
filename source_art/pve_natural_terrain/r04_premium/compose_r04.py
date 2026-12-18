from pathlib import Path
import numpy as np,json,hashlib,math
from PIL import Image, ImageDraw
from scipy.ndimage import map_coordinates, gaussian_filter
ROOT=Path(__file__).resolve().parent
# Existing pinned PVE_VISUAL_TRAILS (renderer 5b4e7835); not gameplay coordinates.
TRAILS=[[(0,84),(11.7,80.9),(17.9,76.9),(28,66),(42,61.3),(49.7,61.1),(59.3,63.9),(66.7,67.9),(80,78),(95,72),(107.5,69.7),(114.7,71.9),(128,82),(146,78),(160,66.3),(167.5,63.9),(176.5,66.1),(182.4,69),(191,76)],[(28,66),(21.8,55.1),(20.9,48.3),(23.1,38.7),(22.5,32.4),(18.5,25.6),(19.9,21.9),(27.1,19.1),(34,19.5),(44,23.5),(50.6,24.8),(60,24)],[(80,78),(73,62.4),(73,54.7),(78,46.3),(82.6,40.6),(89.4,34.4),(92.9,30.2),(96,24)],[(128,82),(121,65.6),(121.2,57),(126.8,47),(130.1,38.8),(132.9,28.2),(137.1,22.9),(144.9,20.1),(152.2,21.4),(162.8,27.6),(168.3,28.7),(173,24)],[(28,66),(31.1,83.9),(29.1,93.2),(21.9,103.8),(19,110.6),(19,117.4),(22.1,122.2),(29.9,127.8),(37.8,127.6),(50.2,121.4),(57.4,122.5),(63.6,131.5),(63.4,139),(56.6,149),(54.9,156.3),(57.1,164.7),(53.6,169.3),(42.4,172.7),(33.8,172.7),(19,168)],[(95,72),(99.7,89.2),(98.8,97.7),(93.2,107.3),(92.1,113),(94.9,118),(98.9,123.7),(109,137),(101.2,149.5),(98.3,156.3),(96,168)],[(146,78),(154.6,93.6),(160.5,102.8),(169.5,115.2),(170.4,122.6),(161,132),(150.9,148.4),(144.9,156.3),(137.1,164.7),(138.4,169.8),(149.6,174.2),(158.2,174.2),(173,168)],[(109,137),(123,128.4),(128.5,124.7),(132.5,121.3),(137.1,121.8),(144.9,126.2),(150.9,128.9),(161,132)]]
def distance(X,Y):
 best=np.full(np.broadcast(X,Y).shape,12.,dtype=np.float32)
 for rid,r in enumerate(TRAILS):
  for (ax,ay),(bx,by) in zip(r,r[1:]):
   dx,dy=bx-ax,by-ay;u=np.clip(((X-ax)*dx+(Y-ay)*dy)/(dx*dx+dy*dy),0,1);best=np.minimum(best,np.hypot(X-ax-u*dx,Y-ay-u*dy)/(1 if rid==0 else .62))
 return best
def camp(X,Y):
 cx=np.floor((np.clip(np.floor(X*5/192),0,4)+.5)*192/5+.5);cy=np.floor((np.clip(np.floor(Y*4/192),0,3)+.5)*48+.5)
 return np.minimum(np.hypot(X-cx,Y-cy),np.hypot(X-95,Y-72))
def arena(x,y):return max(abs((x-y)*25)/780,abs((x+y-191)*13)/400)
def valid(x,y):return 2<=x<190 and 2<=y<190 and arena(x,y)>=.92 and camp(x,y)>=12 and distance(x,y)>=2
def smooth(a,b,x):f=np.clip((x-a)/(b-a),0,1);return f*f*(3-2*f)
# Continuous material bake, using all 9 corrected swatches; map-only view, no new path authority.
N=3072;n=768;axis=-16.5+(np.arange(n,dtype=np.float32)+.5)*224/n;X,Y=np.meshgrid(axis,axis)
d=distance(X,Y);c=camp(X,Y);route=1-smooth(1.1,4.4,d+.22*np.sin(X*.8+Y*.71));quiet=1-smooth(5,15,c)
rng=np.random.default_rng(704);noise=gaussian_filter(rng.random((n,n)).astype(np.float32),11);noise=(noise-noise.min())/(noise.max()-noise.min());macro=.5+.3*np.sin(X*.046+1.4*np.sin(Y*.038))+.2*np.cos(Y*.047-X*.037)
# varied rock precincts, no checkerboard. preserve legibility of old trails.
W=np.array([.5+.4*(1-macro),.16+.7*macro,.15+.35*noise,.15+.55*(1-noise),.07+.4*smooth(.52,.85,macro),.08+.32*smooth(.55,.85,noise),.10+4.5*route+.4*quiet,.1+.4*quiet+.35*route,.07+.32*smooth(.55,.85,macro)],np.float32)
W[:6]*=(1-route*.86);W[8]*=(1-route*.86);W=W**3.0;W/=W.sum(axis=0)
tiles=[np.asarray(Image.open(ROOT/'tiles'/f'CAV_G_{i:02}.png').convert('RGB'),np.float32) for i in range(1,10)]
# two phase-offset samples at different repeat scales per material, using smooth crossfade, avoids a single uniform repetition.
out=np.empty((N,N,3),np.uint8)
for cy in range(3):
 for cx in range(3):
  size=1024;px=np.arange(cx*size,(cx+1)*size,dtype=np.float32);py=np.arange(cy*size,(cy+1)*size,dtype=np.float32);xx,yy=np.meshgrid(-16.5+(px+.5)*224/N,-16.5+(py+.5)*224/N);wx,wy=np.meshgrid((px+.5)*n/N-.5,(py+.5)*n/N-.5);rgb=np.zeros((size,size,3),np.float32)
  for i,mat in enumerate(tiles):
   w=map_coordinates(W[i],[wy,wx],order=1,mode='nearest');h,m=mat.shape[:2];per=13.5+(i%3)*2.7
   u=(xx/per*m+37*i)%(m-1);v=(yy/per*h+67*i)%(h-1);u2=(xx/(per*1.37)*m+91*i+77)%(m-1);v2=(yy/(per*1.37)*h+31*i+103)%(h-1);mix=smooth(.25,.75,.5+.5*np.sin(xx*.13+np.cos(yy*.11)+i))
   for k in range(3):rgb[:,:,k]+=w*(map_coordinates(mat[:,:,k],[v,u],order=1,mode='wrap')*mix+map_coordinates(mat[:,:,k],[v2,u2],order=1,mode='wrap')*(1-mix))
  # lightening for legibility, preserve violet chroma. Existing cave ambient tint replaced only by premium gate.
  rgb=rgb*1.12+4+map_coordinates(route,[wy,wx],order=1,mode="nearest")[:,:,None]*7;out[cy*size:(cy+1)*size,cx*size:(cx+1)*size]=np.uint8(np.clip(rgb,0,255))
p=ROOT/'atlas/R04_premium_ground.webp';Image.fromarray(out).save(p,'WEBP',quality=97,method=4);sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
# Authored focal clusters, retaining existing clearance predicates, not collision or route changes.
requested=[
 ('R04_H_05',53,57,520),('R04_W_01',31,42,370),('R04_W_03',36,42,330),('R04_W_05',41,41,420),('R04_W_10',46,39,250),('R04_W_04',56,39,365),('R04_W_02',61,40,405),('R04_W_08',66,41,340),
 ('R04_W_13',30,46,155),('CAV_P_17',40,46,115),('CAV_P_09',43,43,95),('CAV_P_15',55,43,125),('R04_W_14',58,41,135),('CAV_P_04',65,45,110),
 ('R04_H_01',140,59,400),('R04_W_11',130,52,365),('R04_W_04',135,56,315),('R04_W_06',145,62,300),('CAV_P_18',150,65,145),('CAV_P_12',132,54,105),('CAV_P_07',142,61,115),('R04_A_13',152,67,90),
 ('R04_W_09',15,100,360),('CAV_P_20',18,104,115),('R04_W_03',30,108,395),('R04_W_05',35,110,370),('R04_W_10',40,112,280),('R04_W_13',17,102,145),('CAV_P_09',32,110,100),('CAV_P_26',42,114,74),('R04_H_03',71,115,350),
 ('R04_W_01',76,176,350),('R04_W_07',84,177,410),('CAV_P_17',91,181,150),('R04_H_04',108,183,440),('R04_W_04',116,179,340),('R04_W_08',124,177,350),('CAV_P_08',78,178,130),('R04_W_16',110,185,120),('CAV_P_18',126,179,145),
 ('R04_H_02',48,52,310),('R04_A_02',48,57,100),('R04_A_04',57,56,110),('R04_A_13',50,55,88),('R04_A_13',56,60,88),('CAV_P_26',49,53,65),('CAV_P_17',58,53,125),('CAV_P_08',47,55,90),('CAV_P_19',59,54,130),('R04_A_06',64,49,115),('CAV_P_28',34,44,78),('R04_A_14',38,48,110),
 ('R04_W_05',41,73,330),('R04_W_10',45,77,220),('R04_W_13',44,71,140),('CAV_P_18',46,73,112),('R04_W_08',80,60,310),('R04_W_11',83,64,280),('R04_W_16',77,58,140),('CAV_P_17',79,64,110)]
# Keep only actual valid anchors, find near original intended position if source guard rejects; no relaxation.
placed=[];occupied=set();adjust=[]
for id,x,y,h in requested:
 candidates=[(x+dx,y+dy) for dx in range(-4,5) for dy in range(-4,5) if dx*dx+dy*dy<=16];candidates.sort(key=lambda a:((a[0]-x)**2+(a[1]-y)**2,a[0],a[1]));hit=next((a for a in candidates if a not in occupied and valid(*a)),None)
 if hit is None:adjust.append([id,x,y,'omitted']);continue
 occupied.add(hit);placed.append([id,*hit,h]);
 if hit!=(x,y):adjust.append([id,x,y,list(hit)])
masses=[[15,16,12,10,18,'R04_W_01','CAV_P_09',210],[43,13,18,9,18,'R04_W_04','CAV_P_06',220],[82,17,19,11,16,'R04_W_03','CAV_P_17',220],[119,16,14,10,15,'R04_W_08','CAV_P_04',195],[165,29,15,17,19,'R04_W_06','CAV_P_20',225],[181,72,8,19,15,'R04_W_11','CAV_P_07',215],[13,109,8,22,17,'R04_W_09','CAV_P_09',210],[30,147,13,14,15,'R04_W_05','CAV_P_18',205],[56,178,15,8,16,'R04_W_10','CAV_P_12',200],[145,147,17,13,18,'R04_W_08','CAV_P_26',220],[169,174,14,13,16,'R04_W_03','CAV_P_17',210]]
layout={'realm':4,'status':'premium_cave_candidate_native_pending','ground':'NG_R04_PREMIUM','fringe':'NG_R04_PREMIUM','natural_ground':{'file':p.name,'sha256':sha(p),'size':[3072,3072],'origin':[-16.5,-16.5],'extent':[224,224],'source':'R04 only: 9 periodic CAV-G01 material sources, original PVE_VISUAL_TRAILS and camp clearance, continuous material bake'},'premium_atlas':'r04_premium_atlas.json','golden_landmarks':placed,'golden_masses':masses,'landmarks':['R04_H_05','R04_H_01','R04_H_03','R04_H_04'],'tall':['R04_W_01','R04_W_04','R04_W_05','R04_W_09'],'low':['CAV_P_09','CAV_P_17','CAV_P_26','R04_W_13'],'golden_art_direction':'Premium dark cave: authored cave mouth, coherent basalt wall precincts, dark continuous floor, source artwork only. R04 presentation candidate. No physical underground collision, route or encounter changes.'}
(ROOT/'layout_candidate.json').write_text(json.dumps(layout,indent=2)+'\n');(ROOT/'review/layout_clearance.json').write_text(json.dumps({'requested':len(requested),'placed':len(placed),'adjusted_or_omitted':adjust,'clearance':'exact static predicate reproduction; native gate pending'},indent=2)+'\n');print('BAKE',p.stat().st_size,'ANCHORS',len(placed),'of',len(requested),'adjust',adjust)
# Offline visual composition: actual source sprites with pinned 50:26 projection. Explicitly not Godot.
manifest=json.loads((ROOT/'asset_manifest.json').read_text());meta={e['id']:e for e in manifest['assets']};ground=np.asarray(Image.open(p).convert('RGB'))
# match deterministic golden mass placement, approximate Godot round for nonnegative cells.
allrows=placed.copy();occ=set(occupied)
for j,(mx,my,rx,ry,count,tall,low,ht) in enumerate(masses):
 for i in range(count):
  seed=(4*7919+j*104729+i*1543)%65521;th=i*2.399963+j*.63;f=math.sqrt((i+.5)/count);x,y=round(mx+math.cos(th)*rx*f),round(my+math.sin(th)*ry*f);small=i%3==0
  if not 2<=x<190 or not 2<=y<190 or (x,y) in occ or arena(x,y)<(.87 if small else 1.15) or distance(x,y)<3.1 or camp(x,y)<(7.5 if small else 13):continue
  if any(math.hypot(x-a[1],y-a[2])<(4 if small else 9) for a in placed):continue
  occ.add((x,y));allrows.append([low if small else tall,x,y,30+seed%29 if small else ht*(.78+seed%37/100)])
for label,cam,zoom in [('entrance',(53,57),.55),('detail',(43,48),.55),('full',(95.5,95.5),.115)]:
 yy,xx=np.indices((720,1280),np.float32);u=(xx-640)/zoom/25;v=(yy-360)/zoom/13;gx=cam[0]+(u+v)/2;gy=cam[1]+(v-u)/2;tx=(gx+16.5)/224*3072;ty=(gy+16.5)/224*3072;validmask=(tx>=0)&(tx<3071)&(ty>=0)&(ty<3071);img=np.zeros((720,1280,3),np.uint8)+18
 for k in range(3):img[:,:,k]=np.where(validmask,map_coordinates(ground[:,:,k],[ty,tx],order=1,mode='nearest'),18)
 canvas=Image.fromarray(img).convert('RGBA')
 for id,x,y,h in sorted(allrows,key=lambda a:a[1]+a[2]):
  im=Image.open(ROOT/'sprites'/f'{id}.png').convert('RGBA');dh=max(1,round(h*zoom));dw=max(1,round(im.width*dh/im.height));im=im.resize((dw,dh),Image.Resampling.LANCZOS);a=meta[id]['anchor'];px=640+((x+.5-y-.5)-(cam[0]-cam[1]))*25*zoom;py=360+((x+y+1)-(cam[0]+cam[1]))*13*zoom;left=round(px-dw*a[0]);top=round(py-dh*a[1]);
  if left<1280 and left+dw>0 and top<720 and top+dh>0:canvas.alpha_composite(im,(left,top))
 dr=ImageDraw.Draw(canvas);dr.rectangle((0,0,1280,25),fill=(20,20,25,220));dr.text((12,6),'R04 | OFFLINE COMPOSITION PREVIEW - NOT GODOT RUNTIME',fill='white');canvas.convert('RGB').save(ROOT/'review'/f'R04_{label}_offline.png')
