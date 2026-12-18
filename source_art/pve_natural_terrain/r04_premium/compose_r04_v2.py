"""R04 composition V2; use only processed artwork. Existing route/camp guards retained.
Offline previews use pinned projection, not Godot runtime."""
from pathlib import Path
import numpy as np, json, math, hashlib
from PIL import Image, ImageDraw, ImageOps
from scipy.ndimage import map_coordinates
ROOT=Path(__file__).resolve().parent
# Reuse exact existing source coordinate/clearance functions without invoking the V1 bake.
exec((ROOT/'compose_r04.py').read_text().split('# Continuous material bake')[0])
meta={e['id']:e for e in json.loads((ROOT/'asset_manifest.json').read_text())['assets']}
layout=json.loads((ROOT/'layout_candidate.json').read_text()); base=layout['natural_ground']; ground=np.asarray(Image.open(ROOT/'atlas'/base['file']).convert('RGB'))
rows=[];occupied=set();records=[]
# Contact placement for cave-facing rows. No arbitrary raster rotation of standing art.
# Anchors are the existing renderer foot coordinate; target contact is a silhouette estimate.
coords=np.array([(x,y) for y in range(2,190) for x in range(2,190)])
mask=(np.maximum(np.abs((coords[:,0]-coords[:,1])*25)/780,np.abs((coords[:,0]+coords[:,1]-191)*13)/400)>=.92)&(camp(coords[:,0],coords[:,1])>=12)&(distance(coords[:,0],coords[:,1])>=2)
validcells=coords[mask]; world=np.column_stack(((validcells[:,0]-validcells[:,1])*25,(validcells[:,0]+validcells[:,1]+1)*13))
def add(id,x,y,h,flip=False,zone='',radius=5, exact=False):
 candidates=[(int(a),int(b)) for a,b in validcells if (a-x)**2+(b-y)**2<=radius**2 and (a,b) not in occupied];candidates.sort(key=lambda a:((a[0]-x)**2+(a[1]-y)**2,a[0],a[1]));hit=None
 e=meta[id];sock=e.get('socket_candidates');original_h=h
 if candidates and sock:
  c=np.array(candidates,dtype=float);p=np.array([sock['left'],sock['right']]);a=np.array(e['anchor']);ts=np.linspace(0,1,17)
  for factor in (1.0,.9,.8):
   h=round(original_h*factor);w=e['size'][0]/e['size'][1]*h;u=(p[:,0]-a[0])*w*(-1 if flip else 1)/25;v=(p[:,1]-a[1])*h/13
   dx=(u+v)/2;dy=(v-u)/2;xs=c[:,0,None]+.5+dx[0]*(1-ts)+dx[1]*ts;ys=c[:,1,None]+.5+dy[0]*(1-ts)+dy[1]*ts
   ok=(distance(xs,ys).min(axis=1)>=2)&(camp(xs,ys).min(axis=1)>=8)
   if np.any(ok):hit=candidates[int(np.flatnonzero(ok)[0])];break
 elif candidates:hit=candidates[0]
 if hit is None:return False
 occupied.add(hit); rows.append([id,*hit,h,flip]); records.append({'id':id,'cell':list(hit),'height':h,'flip_h':flip,'zone':zone,'target':[round(x,2),round(y,2)],'requested_height':original_h,'socket_foot_checked':bool(sock)});return True
def screen(id,sx,sy,h,flip=False,zone='',cam=(53,57),zoom=.55,radius=5):
 u=(sx-640)/zoom/25;v=(sy-360)/zoom/13-1;return add(id,cam[0]+(u+v)/2,cam[1]+(v-u)/2,h,flip,zone,radius)
# First anchor the principal landmark and architectural framing, then attach walls around them.
add('R04_H_05',53,57,570,False,'01_main_mouth',0)
# The western and eastern chains intentionally form converging diagonal walls instead of isolated spires.
# Approximate contact targets in the actual entrance review camera (not an arbitrary perspective).
chains=[
 ('02_left_wall', [('R04_W_04',115,285,470,False),('R04_W_02',275,315,475,True),('R04_W_05',397,348,385,False),('R04_W_13',470,374,185,False),('R04_W_04',87,460,385,False),('R04_W_10',220,505,250,True),('R04_W_11',125,620,390,True),('R04_W_09',-10,715,435,False)]),
 ('03_right_wall', [('R04_W_01',900,335,460,False),('R04_W_03',1050,400,435,False),('R04_W_02',1195,475,450,False),('R04_W_08',1250,560,355,False),('R04_W_13',885,397,185,True),('R04_W_11',1110,640,340,False),('R04_W_09',1290,735,450,True)]),
 ('04_rear_ridge', [('R04_W_03',155,135,510,False),('R04_W_04',355,150,510,False),('R04_W_01',585,150,560,False),('R04_W_02',780,170,520,True),('R04_W_04',1065,190,520,True),('R04_W_07',1205,225,490,False)]),
 ('05_left_foot', [('R04_W_14',220,378,135,False),('R04_W_13',350,411,145,True),('CAV_P_18',285,450,110,False),('CAV_P_09',160,539,75,False),('CAV_P_21',96,590,138,True),('CAV_P_04',410,416,70,True),('CAV_P_26',465,420,55,False)]),
 ('06_right_foot', [('R04_W_16',925,444,150,False),('R04_W_13',1035,515,140,False),('CAV_P_17',895,465,120,False),('CAV_P_18',1150,552,105,True),('CAV_P_09',1000,559,70,True),('CAV_P_21',1230,632,145,False)]),
 ('07_gate_forecourt', [('R04_A_02',460,408,115,False),('R04_A_04',790,410,115,False),('R04_A_13',512,437,100,False),('R04_A_13',748,437,100,False),('R04_A_11',367,470,115,False),('R04_A_12',913,470,115,False),('CAV_P_15',444,455,65,False),('CAV_P_15',825,455,65,True)])]
for zone,points in chains:
 for id,sx,sy,h,f in points:screen(id,sx,sy,h,f,zone,radius=4)
# Build additional chambers along the entire map; perimeter ridges use ordered chains instead of random golden masses.
for id,x,y,h in [('R04_H_01',140,59,440),('R04_H_03',71,115,420),('R04_H_04',108,183,475)]: add(id,x,y,h,False,'08_secondary_chambers',4)
# Long wall paths separated by gaps at the existing travel and camp constraints.
polylines=[('09_north_boundary',[(10,16),(26,10),(39,17),(54,7),(69,14),(87,10),(105,20),(119,12),(139,20),(158,11),(179,25)]),('10_west_boundary',[(10,16),(5,34),(14,53),(6,68),(11,91),(5,110),(17,129),(9,145),(20,164),(27,177)]),('11_east_boundary',[(179,25),(185,43),(176,61),(186,83),(178,101),(185,118),(172,137),(180,153),(171,172)]),('12_south_boundary',[(27,177),(43,185),(61,173),(79,185),(95,178),(116,185),(133,174),(151,181),(171,172)]),('13_east_chamber',[(115,34),(132,39),(150,42),(166,48),(170,58)]),('14_west_chamber',[(18,98),(29,104),(43,112),(59,115),(71,115)]),('15_lower_chamber',[(74,163),(86,174),(106,177),(126,174),(142,162)]),('16_inner_west_ridge',[(37,77),(41,91),(45,104)]),('17_inner_east_ridge',[(124,100),(135,114),(151,129)]),('18_lower_west_ridge',[(27,145),(41,155),(58,165)]),('19_lower_east_ridge',[(127,142),(144,145),(162,148)])]
for z,pts in polylines:
 for si,(a,b) in enumerate(zip(pts,pts[1:])):
  dx,dy=b[0]-a[0],b[1]-a[1];num=max(1,math.ceil(math.hypot(dx,dy)/7.8))
  for i in range(num):
   t=i/num;x=a[0]+dx*t;y=a[1]+dy*t; n=len(rows)
   if any((x-r[1])**2+(y-r[2])**2<22 for r in rows if r[3]>200):continue
   # east-west authored modules; alternate actual silhouettes, use flips only for natural rock.
   rising=(dx-dy)*(dx+dy)<0
   id=(['R04_W_01','R04_W_03','R04_W_02','R04_W_10','R04_W_06','R04_W_09','R04_W_11'] if rising else ['R04_W_04','R04_W_02','R04_W_03','R04_W_11','R04_W_08','R04_W_15','R04_W_05'])[n%7]
   flip=(not rising and id in ['R04_W_02','R04_W_03']) or (rising and id=='R04_W_10' and n%2==0)
   h=[350,440,310,250,400,520,330][n%7]
   if add(id,x,y,h,flip,z,2):
    # foreground feet are offset along world depth, avoid routes with same clearance.
    if n%2==0:add(['R04_W_13','R04_W_14','CAV_P_09','CAV_P_18'][n%4],x+2,y+3,[130,165,72,100][n%4],n%3==0,z+'_foot',2)
# Secondary local landmark framing and low-detail scree, spaced around existing clearings.
for id,x,y,h,f in [('R04_A_07',135,60,160,False),('R04_A_06',143,65,100,False),('R04_A_14',68,111,155,False),('R04_A_02',74,119,115,False),('R04_A_16',106,174,110,False),('R04_A_04',112,176,105,False),('CAV_P_20',26,96,140,False),('CAV_P_17',45,111,100,True),('CAV_P_21',130,45,120,False),('CAV_P_26',147,48,80,False),('CAV_P_13',108,175,115,False),('CAV_P_12',124,174,80,True),('CAV_P_19',81,171,120,False),('CAV_P_08',31,133,70,True),('CAV_P_11',164,130,80,False)]:add(id,x,y,h,f,'20_chamber_details',3)
# Preserve central arena and valid clearings; no random scenery mass to dilute the composition.
layout.update(status='premium_cave_v2_corridors_native_pending',golden_landmarks=rows,golden_masses=[],golden_art_direction='R04 V2 authored wall chains, two diagonal orientations and selective horizontal mirror with reflected pivot; framed cave entrance and separated chambers. Existing route/camp/arena guard retained. No gameplay or collision changes.')
(ROOT/'layout_candidate_v2.json').write_text(json.dumps(layout,indent=2)+'\n');(ROOT/'review/layout_v2_receipt.json').write_text(json.dumps({'placed':len(rows),'mirrored':sum(r[4] for r in rows),'zones':len(set(r['zone'] for r in records)),'all_unique':len(occupied)==len(rows),'all_static_guards':all(valid(r[1],r[2]) for r in rows),'ground_sha256':base['sha256'],'socket_foot_checked':sum(r['socket_foot_checked'] for r in records),'note':'Offline anchor guards plus sampled candidate socket contact segment: trail >=2, camp >=8. Full silhouette, exact socket fit and native readability still require visual fit.','placements':records},indent=2)+'\n')
# Preview exactly the intended transform and reflected pivot, same camera/projection; no physical claims.
images={id:Image.open(ROOT/'sprites'/f'{id}.png').convert('RGBA') for id in {r[0] for r in rows}}
for label,cam,zoom in [('entrance',(53,57),.55),('detail',(43,48),.55),('full',(95.5,95.5),.115)]:
 yy,xx=np.indices((720,1280),np.float32);u=(xx-640)/zoom/25;v=(yy-360)/zoom/13;gx=cam[0]+(u+v)/2;gy=cam[1]+(v-u)/2;tx=(gx+16.5)/224*3072;ty=(gy+16.5)/224*3072;vm=(tx>=0)&(tx<3071)&(ty>=0)&(ty<3071);img=np.zeros((720,1280,3),np.uint8)+18
 for k in range(3):img[:,:,k]=np.where(vm,map_coordinates(ground[:,:,k],[ty,tx],order=1,mode='nearest'),18)
 canvas=Image.fromarray(img).convert('RGBA')
 for id,x,y,h,flip in sorted(rows,key=lambda a:a[1]+a[2]):
  im=images[id];dh=max(1,round(h*zoom));dw=max(1,round(im.width*dh/im.height));a=meta[id]['anchor'];px=640+((x-y)-(cam[0]-cam[1]))*25*zoom;py=360+((x+y+1)-(cam[0]+cam[1]))*13*zoom;ax=1-a[0] if flip else a[0];left=round(px-dw*ax);top=round(py-dh*a[1]);
  if left<1280 and left+dw>0 and top<720 and top+dh>0:
   im=im.resize((dw,dh),Image.Resampling.LANCZOS)
   if flip:im=ImageOps.mirror(im)
   canvas.alpha_composite(im,(left,top))
 dr=ImageDraw.Draw(canvas);dr.rectangle((0,0,1280,25),fill=(20,20,25,220));dr.text((12,6),'R04 V2 | OFFLINE COMPOSITION - NOT GODOT RUNTIME',fill='white');canvas.convert('RGB').save(ROOT/'review'/f'R04_{label}_v2_offline.png')
print('V2',len(rows),'anchors',sum(r[4] for r in rows),'flips',len(set(r['zone'] for r in records)),'zones')
