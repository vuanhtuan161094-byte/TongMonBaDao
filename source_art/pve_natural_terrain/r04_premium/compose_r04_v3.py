from pathlib import Path
import numpy as np,json,hashlib,math
from PIL import Image,ImageDraw,ImageOps
from scipy.ndimage import map_coordinates
ROOT=Path(__file__).resolve().parent
exec((ROOT/'compose_r04.py').read_text().split('# Continuous material bake')[0])
meta={e['id']:e for e in json.loads((ROOT/'asset_manifest.json').read_text())['assets']};layout=json.loads((ROOT/'layout_candidate_v2.json').read_text());old=json.loads((ROOT/'review/layout_v2_receipt.json').read_text())['placements'];rows=[];occ=set();joints=[];prev={}
def project(x,y):return np.array([(x-y)*25,(x+y+1)*13])
def offsets(id,h,f):
 e=meta[id];s=e['socket_candidates'];d=(np.array([s['left'],s['right']])-e['anchor'])*[e['size'][0]/e['size'][1]*h,h];d[:,0]*=-1 if f else 1;return d
def foot(id,x,y,h,f):
 if not meta[id].get('socket_candidates'):return True
 d=offsets(id,h,f);u=d[:,0]/25;v=d[:,1]/13;t=np.linspace(0,1,17);xs=x+.5+np.interp(t,[0,1],(u+v)/2);ys=y+.5+np.interp(t,[0,1],(v-u)/2);return bool(distance(xs,ys).min()>=2 and camp(xs,ys).min()>=8)
def add(id,x,y,h,f):
 if (x,y) in occ or not valid(x,y) or not foot(id,x,y,h,f):return False
 occ.add((x,y));rows.append([id,int(x),int(y),int(h),bool(f)]);return True
# Re-use approved focal sites. Remove repeated low props in peripheral rows. Refine consecutive wall socket contacts without moving travel paths.
coords=np.array([(x,y) for y in range(2,190) for x in range(2,190)]);m=(np.maximum(np.abs((coords[:,0]-coords[:,1])*25)/780,np.abs((coords[:,0]+coords[:,1]-191)*13)/400)>=.92)&(camp(coords[:,0],coords[:,1])>=12)&(distance(coords[:,0],coords[:,1])>=2);vc=coords[m]
for r in old:
 id=r['id'];x,y=r['cell'];h=r['height'];f=r['flip_h'];z=r['zone']
 if z.endswith('_foot') and z.startswith(('09','10','11','12')):continue
 if not meta[id].get('socket_candidates') or h<220:
  add(id,x,y,h,f);continue
 prior=prev.get(z);best=None
 if prior:
  p=project(prior[1],prior[2])+offsets(prior[0],prior[3],prior[4]);before=float(np.linalg.norm(p[:,None]-(project(x,y)+offsets(id,h,f))[None,:],axis=2).min())
  if before<260:
   candidates=[]
   for xx,yy in vc[(abs(vc[:,0]-x)<=4)&(abs(vc[:,1]-y)<=4)]:
    if (int(xx),int(yy)) in occ:continue
    for hh in (h,round(h*.9),round(h*1.08)):
     gap=float(np.linalg.norm(p[:,None]-(project(xx,yy)+offsets(id,hh,f))[None,:],axis=2).min());candidates.append((gap+4*math.hypot(xx-x,yy-y)+.07*abs(hh-h),gap,int(xx),int(yy),hh))
   for cost,gap,xx,yy,hh in sorted(candidates)[:12]:
    if gap+8<before and add(id,xx,yy,hh,f):best=True;joints.append({'zone':z,'before':round(before,2),'after':round(gap,2),'a':prior[:3],'b':[id,xx,yy]});break
 if best or add(id,x,y,h,f):prev[z]=rows[-1]
# Existing hanging module, only at viable focal chamber wall anchors.
for x,y,h,f in [(34,42,420,False),(42,35,390,True),(127,42,390,False),(55,100,365,True),(103,163,370,False)]:
 for xx,yy in sorted(vc[(abs(vc[:,0]-x)<=4)&(abs(vc[:,1]-y)<=4)],key=lambda v:(v[0]-x)**2+(v[1]-y)**2):
  if add('R04_W_12',int(xx),int(yy),h,f):break
# Chamber-side framing: local view targets around three landmarks, not another global perimeter.
# Align anchors on safe cells; no new wall footprints or passage restrictions.
framing=[((140,59),'R04_W_04',130,290,420,False),((140,59),'R04_W_01',300,240,390,True),((140,59),'R04_W_05',80,530,380,False),((140,59),'R04_W_13',285,420,145,True),((71,115),'R04_W_04',165,280,440,False),((71,115),'R04_W_03',1090,350,435,False),((71,115),'R04_W_07',380,185,420,False),((71,115),'R04_W_11',85,555,350,True),((108,183),'R04_W_04',200,310,420,False),((108,183),'R04_W_01',1070,345,435,False),((108,183),'R04_W_05',140,520,370,False)]
framed=0
for (cx,cy),id,sx,sy,h,f in framing:
 u=(sx-640)/.55/25;v=(sy-360)/.55/13-1;x=cx+(u+v)/2;y=cy+(v-u)/2
 for xx,yy in sorted(vc[(abs(vc[:,0]-x)<=4)&(abs(vc[:,1]-y)<=4)],key=lambda q:(q[0]-x)**2+(q[1]-y)**2):
  if any((xx-a[1])**2+(yy-a[2])**2<13 for a in rows if a[3]>200):continue
  if add(id,int(xx),int(yy),h,f):framed+=1;break
# Independent cave lighting on the existing 9-material world bake. No new art; no change to routes.
N=3072;n=512;axis=-16.5+(np.arange(n,dtype=np.float32)+.5)*224/n;X,Y=np.meshgrid(axis,axis);D=distance(X,Y);C=camp(X,Y);U=(X-Y)*25;V=(X+Y)*13
chambers=[('entrance',53,57,17,13),('east sanctuary',140,59,17,13),('crystal shrine',71,115,17,14),('deep chamber',108,183,18,13),('central combat',95,95,30,26)];ch=np.zeros_like(X)
for _,x,y,rx,ry in chambers:ch=np.maximum(ch,np.exp(-.5*(((X-x)/rx)**2+((Y-y)/ry)**2)))
trail=1-smooth(2.4,10,D);clear=1-smooth(4,15,C);light=np.clip(.32+.25*trail+.43*ch+.17*clear,.32,1.02);shadow=np.zeros_like(X);purple=np.zeros_like(X)
for id,x,y,h,f in rows:
 if meta[id]['kind']=='hanging':continue
 p=project(x,y)
 if meta[id].get('socket_candidates') and h>=180:
  a,b=p+offsets(id,h,f);dx,dy=b-a;t=np.clip(((U-a[0])*dx+(V-a[1])*dy)/(dx*dx+dy*dy+1e-6),0,1);dist=np.sqrt((U-a[0]-t*dx)**2+((V-a[1]-t*dy)/.72)**2);radius=max(16,h*.095);oc=.53*np.exp(-.5*(dist/radius)**2)
 else:
  radius=max(12,min(65,h*.17));dist=np.sqrt((U-p[0])**2+((V-p[1])/.58)**2);oc=.40*np.exp(-.5*(dist/radius)**2)
 shadow=np.maximum(shadow,oc)
 if ('crystal' in meta[id]['name'] or id.startswith('R04_H_')):purple=np.maximum(purple,np.exp(-.5*(((X-x)/3)**2+((Y-y)/3)**2))*(.10 if id.startswith('CAV') else .18))
edge=np.minimum(np.minimum(X+.5,191.5-X),np.minimum(Y+.5,191.5-Y));light*=.55+.45*np.maximum(smooth(-8,10,edge),trail);light*=1-shadow*(1-.52*trail);src=ROOT/'atlas'/layout['natural_ground']['file'];base=np.asarray(Image.open(src).convert('RGB'));out=np.empty_like(base)
for y0 in range(0,N,512):
 y1=min(N,y0+512);xx,yy=np.meshgrid((np.arange(N)+.5)*n/N-.5,(np.arange(y0,y1)+.5)*n/N-.5);l=map_coordinates(light,[yy,xx],order=1,mode='nearest');g=map_coordinates(purple,[yy,xx],order=1,mode='nearest');out[y0:y1]=np.clip(base[y0:y1].astype(np.float32)*l[:,:,None]*[.89,.93,1.06]+g[:,:,None]*[48,20,64],0,255).astype(np.uint8)
# Ground-only mineral veins, cracks and scree from the existing processed decals.
# Projection maps the authored screen-plane decal to the unchanged world UV bake.
decals=[]
for cx,cy in [(53,57),(140,59),(71,115),(108,183)]:
 for k,(dx,dy,id,w) in enumerate([(-5,5,'CAV_P_31',180),(7,-3,'CAV_P_34',240),(3,8,'CAV_P_35',145),(-8,-1,'CAV_P_36',205),(-2,11,'CAV_P_33',210)]):
  x,y=cx+dx,cy+dy;im=Image.open(ROOT/'sprites'/f'{id}.png').convert('RGBA');a=np.asarray(im,dtype=np.float32);h=w*im.height/im.width;u0=(x-y)*25;v0=(x+y)*13
  radius=math.ceil((w/25+h/13)/2)+2;px0=max(0,int((x-radius+16.5)*N/224));px1=min(N,int((x+radius+16.5)*N/224)+1);py0=max(0,int((y-radius+16.5)*N/224));py1=min(N,int((y+radius+16.5)*N/224)+1)
  xx,yy=np.meshgrid(-16.5+(np.arange(px0,px1)+.5)*224/N,-16.5+(np.arange(py0,py1)+.5)*224/N);u=((xx-yy)*25-u0)/w+.5;v=((xx+yy)*13-v0)/h+.5
  sample=[map_coordinates(a[:,:,i],[v*(im.height-1),u*(im.width-1)],order=1,mode='constant',cval=0) for i in range(4)];alpha=sample[3]/255*.57;rgb=np.stack(sample[:3],axis=-1)*[.76,.79,.89];patch=out[py0:py1,px0:px1];out[py0:py1,px0:px1]=np.clip(patch*(1-alpha[:,:,None])+rgb*alpha[:,:,None],0,255).astype(np.uint8);decals.append([id,x,y,w])
p=ROOT/'atlas/R04_premium_ground_v3.webp';Image.fromarray(out).save(p,'WEBP',quality=96,method=4);sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest();layout['natural_ground'].update(file=p.name,sha256=sha(p),source='V2 nine-material bake with V3 chamber ambient and contact shadows, same routes');layout.update(status='premium_cave_v3_native_pending',golden_landmarks=rows,golden_masses=[],golden_art_direction='V3 chamber lighting, selected socket refinements and hanging modules; no physical changes.')
(ROOT/'layout_candidate_v3.json').write_text(json.dumps(layout,indent=2)+'\n');rec={'count':len(rows),'mirrored':sum(r[4] for r in rows),'all_anchor_guards':all(valid(r[1],r[2]) for r in rows),'socket_refinements':joints,'chambers':chambers,'added_local_framing':framed,'ground_decals':decals,'ground_sha256':sha(p),'source_ground_sha256':sha(src),'status':'offline candidate; sockets are silhouette estimates; no native approval'};(ROOT/'review/layout_v3_receipt.json').write_text(json.dumps(rec,indent=2)+'\n')
reg=json.loads((ROOT/'atlas/r04_premium_atlas.json').read_text());pages={k:Image.open(ROOT/'atlas'/v['file']).convert('RGBA') for k,v in reg['pages'].items()};images={}
for id in {r[0] for r in rows}:
 e=reg['entries'][id];x,y,w,h=e['rect'];images[id]=pages[e['page']].crop((x,y,x+w,y+h))
ground=np.asarray(Image.open(p).convert('RGB'))
for label,cam,zoom in [('entrance',(53,57),.55),('detail',(43,48),.55),('full',(95.5,95.5),.115),('east',(140,59),.55),('shrine',(71,115),.55)]:
 yy,xx=np.indices((720,1280),np.float32);u=(xx-640)/zoom/25;v=(yy-360)/zoom/13;gx=cam[0]+(u+v)/2;gy=cam[1]+(v-u)/2;tx=(gx+16.5)/224*3072;ty=(gy+16.5)/224*3072;vm=(tx>=0)&(tx<3071)&(ty>=0)&(ty<3071);img=np.zeros((720,1280,3),np.uint8)+12
 for k in range(3):img[:,:,k]=np.where(vm,map_coordinates(ground[:,:,k],[ty,tx],order=1,mode='nearest'),12)
 canvas=Image.fromarray(img).convert('RGBA')
 for id,x,y,h,f in sorted(rows,key=lambda a:a[1]+a[2]):
  im=images[id];dh=max(1,round(h*zoom));dw=max(1,round(im.width*dh/im.height));a=reg['entries'][id]['anchor'];px=640+((x-y)-(cam[0]-cam[1]))*25*zoom;py=360+((x+y+1)-(cam[0]+cam[1]))*13*zoom;left=round(px-dw*(1-a[0] if f else a[0]));top=round(py-dh*a[1]);
  if left<1280 and left+dw>0 and top<720 and top+dh>0:
   im=im.resize((dw,dh),Image.Resampling.LANCZOS)
   if f:im=ImageOps.mirror(im)
   canvas.alpha_composite(im,(left,top))
 dr=ImageDraw.Draw(canvas);dr.rectangle((0,0,1280,25),fill=(20,20,25,220));dr.text((12,6),'R04 V3 | OFFLINE COMPOSITION - NOT GODOT RUNTIME',fill='white');canvas.convert('RGB').save(ROOT/'review'/f'R04_{label}_v3_offline.png')
print('V3',len(rows),'anchors',len(joints),'refined socket pairs',sum(r[4] for r in rows),'flips')
