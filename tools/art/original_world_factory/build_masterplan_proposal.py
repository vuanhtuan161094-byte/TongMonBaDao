import json, zipfile, hashlib, math, random, html, argparse
from pathlib import Path
from shapely.geometry import box, Point
from shapely.ops import unary_union
import cairosvg
ap=argparse.ArgumentParser(description='Design-only Imperial masterplan; no Blender render or runtime changes.')
ap.add_argument('--inputs',type=Path,required=True,help='Directory of nine exact CI261 ZIPs')
ap.add_argument('--receipt',type=Path,required=True,help='Exact CI265 layout_receipt.json')
ap.add_argument('--out',type=Path,required=True)
args=ap.parse_args(); A=args.inputs; D=args.out; D.mkdir(parents=True,exist_ok=True)
# North at the top, logical x east/y south. Source compounds remain intact at unit scale.
plots={
 'cultivation':('04','Tu Luyện',[6,8,45,35],'#3d7779'),
 'hall':('01','Đại Điện',[94,14,24,20],'#325673'),
 'body_training':('05','Luyện Thể',[132,8,44,35],'#74667e'),
 'residence':('03','Đệ Tử Xá',[6,51,45,37],'#497c69'),
 'logistics':('09','Hậu Cần',[57,51,43,37],'#795d81'),
 'manufacturing':('07','Chế Tạo',[132,51,44,46],'#987143'),
 'agroforestry':('06','Nông Lâm',[6,103,45,47],'#64834d'),
 'gate':('02','Sơn Môn',[98,136,16,12],'#325673'),
 'mining':('08','Khai Khoáng',[132,111,44,38],'#72746c'),
 'guidance':('02b','Dẫn Tiên Đài',[62,107,18,18],'#347e70')}
# Road rectangles join at edges or overlap intentionally. No road bisects source compound rectangles.
roads=[
 ('axis_north','main',[102,34,8,102]),('axis_south','main',[102,148,8,12]),
 ('hall_plaza','plaza',[88,34,36,10]),('gate_plaza','plaza',[90,128,32,8]),
 ('north_cross','service',[6,44,170,6]),('west_spine','service',[51,44,6,111]),
 ('east_spine','service',[126,44,6,111]),('mid_cross','service',[6,97,170,6]),
 ('south_cross','service',[6,150,170,5]),
 ('cultivation_entry','entry',[25,43,7,1]),('body_entry','entry',[150.5,43,7,1]),
 ('residence_entry','entry',[25,88,7,9]),('logistics_entry','entry',[74.5,88,8,9]),
 ('manufacturing_entry','entry',[150.5,97,7,1]),
 ('field_entry','entry',[26.5,150,4,1]),('mine_entry','entry',[150.5,149,7,1]),
 ('guidance_entry','entry',[69,125,4,7]),('guidance_link','entry',[69,128,21,4])]
# Source internal semantic positions; NOT final gameplay lot / collision data.
refs=[('01','hall','Đại Điện',(106,24),'hall'),('02','gate','Sơn Môn',(106,142),'gate'),('03','guidance','Dẫn Tiên Đài',(71,116),'guidance'),
 ('04','residence_1','Đệ Tử Xá I',(16.5,74.5),'residence'),('05','residence_2','Đệ Tử Xá II',(40.5,74.5),'residence'),
 ('06','cultivation','Tu Luyện Đài',(28.5,21.7),'cultivation'),('07','body_training','Rèn Thân Đường',(154,29),'body_training'),
 ('08','spirit_field','Linh Điền',(18.5,126.5),'agroforestry'),('09','spirit_forest','Linh Lâm',(39.5,126.5),'agroforestry'),
 ('10','forge','Luyện Khí',(143,85.5),'manufacturing'),('11','alchemy','Luyện Đan',(165,85.5),'manufacturing'),('12','talisman','Phù Lục',(143,62),'manufacturing'),('13','formation','Trận Pháp',(165,62),'manufacturing'),
 ('14','mine','Mỏ Linh Khoáng',(154,126),'mining'),('15','warehouse','Kho',(78.5,59.5),'logistics'),('16','medicine','Dược Phòng',(91.5,68),'logistics')]
# Use exact CI261 manifests plus actual CI265 guidance footprint dimensions.
source={}; receipt=json.loads(args.receipt.read_text())
for k,(n,label,r,c) in plots.items():
 if k=='guidance':
  a=receipt['parcels']['guidance']; source[k]={'ci':265,'original_scale':a['scale'],'bounds_size':[a['actual_footprint'][2],a['actual_footprint'][3]],'basis':'CI265 new candidate; keep at existing 1:1 scale; actual anchor to verify'}
 else:
  zpath=A/f'imperial_{k}_CI261.zip'
  with zipfile.ZipFile(zpath) as z:
   assert z.testzip() is None
   m=json.loads(z.read('manifest.json')); assert hashlib.sha256(z.read(m['image'])).hexdigest()==m['image_sha256'];assert hashlib.sha256(z.read(m['blend'])).hexdigest()==m['blend_sha256']
   lo,hi=m['bounds_min'],m['bounds_max'];source[k]={'ci':261,'original_scale':1,'bounds_min':lo,'bounds_max':hi,'bounds_size':[hi[0]-lo[0],hi[1]-lo[1]],'source_mesh_objects':m['mesh_objects'],'image_sha256':m['image_sha256'],'blend_sha256':m['blend_sha256']}
 # exact translated full source 2D bounds inside assigned reserved envelope (guidance measured width/depth)
 x,y,w,h=r;cx=x+w/2;cy=y+h/2
 if k!='guidance':
  lo,hi=source[k]['bounds_min'],source[k]['bounds_max']; actual=[cx+lo[0],cy-hi[1],hi[0]-lo[0],hi[1]-lo[1]]
 else:
  sw,sd=source[k]['bounds_size'];actual=[cx-sw/2,cy-sd/2,sw,sd]
 source[k]['planned_bounds']=actual
 assert actual[0]>=x-1e-6 and actual[1]>=y-1e-6 and actual[0]+actual[2]<=x+w+1e-6 and actual[1]+actual[3]<=y+h+1e-6,(k,actual,r)
B=lambda r:box(r[0],r[1],r[0]+r[2],r[1]+r[3])
for k,(_,_,r,_) in plots.items():
 assert B([0,0,184,160]).covers(B(r))
 for j,(_,_,q,_) in plots.items():
  if k<j:assert B(r).intersection(B(q)).area<1e-7,(k,j)
 for n,kind,q in roads: assert B(r).intersection(B(q)).area<1e-7,(k,n)
for n,kind,r in roads: assert B([0,0,184,160]).covers(B(r)),n
network=unary_union([B(r) for _,_,r in roads]); assert network.geom_type=='Polygon',network.geom_type
for k,(_,_,r,_) in plots.items():assert B(r).distance(network)<1e-7,k
assert len(refs)==16 and len({r[1] for r in refs})==16
for num,k,lab,p,par in refs: assert B(plots[par][2]).covers(Point(p)),k
# Landscape zones are reservations, not imported models, gameplay or finished terrain.
landscapes=[
 {'name':'Ngự uyển / hồ sen','polygon':[[59,8],[90,8],[91,15],[90,31],[83,40],[59,40],[58,25]],'purpose':'palace garden and library reserve'},
 {'name':'Trúc lâm ven đại lộ','polygon':[[112,52],[124,52],[124,93],[112,93]],'purpose':'screen the ceremonial axis from service circulation'},
 {'name':'Vườn tiếp dẫn','polygon':[[59,105],[101,105],[101,127],[88,127],[88,135],[82,143],[58,146],[58,129],[61,129],[61,106]],'purpose':'garden around guidance; exclude its parcel and entry paths'},
 {'name':'Hồ cảnh Sơn Môn','polygon':[[112,105],[124,106],[124,127],[112,127]],'purpose':'lake / rocks and quiet southern approach'},
 {'name':'Đai rừng / sườn núi','purpose':'outer 6-8 cell margin; nonrectangular hill and tree clusters, no mandatory built boundary'},
 {'name':'Suối và cầu đá mái che','purpose':'outside south core y>=160; ceremonial access x106; detail to review separately'}]
plan={'status':'PLAN_ONLY_OWNER_REVIEW_REQUIRED','grid':[184,160],'previous_grid':[144,128],'world_target_unchanged':[512,512],'coordinate_system':'x east, y south, origin NW; design cells, not runtime coordinates','source_ci':{'architecture':261,'guidance':265},'primary_axis':{'center_x':106,'width':8,'gate_passage':'symbolic only; match actual gate doors in later visual review','center_offset_from_map':14},'design_choice':'Retain complete 7 compound compositions plus Hall/Gate at native 1:1; no grouping or uniform shrink. Expand plan before rendering. 9 functional areas; 16 reference functions inside compounds, not forced individual lots. Guidance stays in Gate district.','plots':{k:{'district_number':n,'label':label,'rect':r,'scale':1,'source':source[k]} for k,(n,label,r,c) in plots.items()},'function_refs':[{'number':n,'id':k,'label':lab,'indicative_anchor':p,'compound':par,'status':'semantic reference; exact runtime asset assignment not approved'} for n,k,lab,p,par in refs],'roads':[{'id':n,'kind':kind,'rect':r} for n,kind,r in roads],'landscape_reservations':landscapes,'validation':{'reserved_rects':len(plots),'all_source_footprints_fit_at_1_to_1':True,'reserved_rects_overlap_area':0,'road_reserved_overlap_area':0,'road_components':1,'all_reserved_rects_touch_road':True,'reference_functions':16,'ci265_groups_below_0_5':8,'ci265_groups_below_0_75':15,'ci265_min_scale':min(v['scale'] for v in receipt['parcels'].values())},'limits':'Design-only proposed expansion; not previous JSON recovery, not approved map/land/unlock/door/pathfinding. Internal silhouettes approximate source construction calls; exact new terrain, path to each door, subfunction-specific asset binding and appearance await owner approval. No render of new perspective or runtime activation.'}
(D/'imperial_masterplan_proposal.json').write_text(json.dumps(plan,ensure_ascii=False,indent=2)+'\n')
# SVG technical presentation. Main map at 10 px/cell, plus readable review notes.
W,H=2580,2120; ox,oy=66,220; S=10
els=[]
def E(s):els.append(s)
def T(x,y,s,size=26,fill='#203c36',weight=400,anchor='start'):
 E(f'<text x="{x}" y="{y}" font-family="DejaVu Sans, sans-serif" font-size="{size}" font-weight="{weight}" fill="{fill}" text-anchor="{anchor}">{html.escape(str(s))}</text>')
def R(x,y,w,h,fill,stroke='none',sw=1,rx=0,extra=''):
 E(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" {extra}/>')
def Mrect(r,fill,stroke='none',sw=1,rx=0,extra=''):
 x,y,w,h=r; R(ox+x*S,oy+y*S,w*S,h*S,fill,stroke,sw,rx,extra)
def C(x,y,r,fill,stroke='none',sw=1,extra=''):
 E(f'<circle cx="{ox+x*S}" cy="{oy+y*S}" r="{r*S}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" {extra}/>')
def P(pts,fill,stroke='none',sw=1,extra=''):
 E(f'<polygon points="{" ".join(f"{ox+x*S},{oy+y*S}" for x,y in pts)}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" {extra}/>')
def line(pts,stroke,sw,extra=''):
 E(f'<polyline points="{" ".join(f"{ox+x*S},{oy+y*S}" for x,y in pts)}" fill="none" stroke="{stroke}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round" {extra}/>')
def roof(x,y,w,h,color):
 # diagram, not a rendering or actual collision outline
 Mrect([x-w/2-.35,y-h/2-.35,w+.7,h+.7],'#d8cbb1','#857e6b',1.0,3)
 Mrect([x-w/2,y-h/2,w,h],color,'#364640',2.0,3)
 line([(x-w*.36,y),(x+w*.36,y)],'#f3e4b9',1.6)
 line([(x-w/2,y-h/2),(x-w*.36,y),(x-w/2,y+h/2)],'#b7c6b5',1.1)
 line([(x+w/2,y-h/2),(x+w*.36,y),(x+w/2,y+h/2)],'#b7c6b5',1.1)
def tree(x,y,r=1.2,color='#7d9c71'):
 C(x,y,r,color,'#52765b',1.0);C(x-.25,y-.28,r*.51,'#a9ba8d','none')
def pond(x,y,rx,ry):
 pts=[(x+rx*(1+.09*math.sin(i*.8))*math.cos(i*math.pi/12),y+ry*(1+.10*math.cos(i*.9))*math.sin(i*math.pi/12)) for i in range(24)]
 P(pts,'#9dc2b8','#628f85',2.2); line([(x-rx*.5,y),(x,y+ry*.12),(x+rx*.5,y-.1*ry)],'#d5e7d9',1.8)
def marker(n,x,y):
 C(x,y,1.17,'#f9f3e4','#324f43',1.8);T(ox+x*S,oy+y*S+5,n,13,'#244538',700,'middle')
def zone_label(k):
 n,label,r,col=plots[k];x,y,w,h=r
 if k in ('hall','gate','guidance'):return
 T(ox+(x+1.0)*S,oy+(y+2.8)*S,f'{n}  {label.upper()}',22,'#203c36',700)
E(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">')
R(0,0,W,H,'#f4f1e7');T(66,76,'TÔNG MÔN BÁ ĐẠO  /  IMPERIAL MASTERPLAN',48,'#193a32',700)
T(68,126,'Bản quy hoạch để duyệt  •  mặt bằng từ trên xuống  •  không phải phối cảnh Blender',25,'#5e7165')
T(68,174,'184 × 160 ô   |   9 khu chức năng   |   16 vị trí tham chiếu   |   1:1 kích thước kiến trúc CI261',27,'#274f40',700)
R(ox-12,oy-12,184*S+24,160*S+24,'#d5ddca','#b2bda8',2,9)
Mrect([0,0,184,160],'#dce3ce','#52745d',3)
# grid very subtle, every 8 cells
for x in range(0,185,8):line([(x,0),(x,160)],'#c9d4bd',.85)
for y in range(0,161,8):line([(0,y),(184,y)],'#c9d4bd',.85)
# organic scenic reservations (subtle, not rectangular district fill)
for land in landscapes:
 if 'polygon' in land:P(land['polygon'],'#b7cba5','#829d79',1.6)
pond(73,24,10,8);pond(118,72,4.4,13);pond(118,116,4.5,7)
# broad outer natural landscape ribbons
P([(0,0),(184,0),(184,5),(162,6),(145,3),(126,7),(106,4),(83,6),(58,3),(40,7),(20,4),(0,7)],'#afc6a0')
P([(0,0),(5,0),(3,23),(5,46),(2,67),(5,91),(3,119),(5,146),(0,160)],'#a8bf99')
P([(184,0),(179,0),(181,20),(178,46),(182,73),(178,98),(182,126),(179,149),(184,160)],'#a8bf99')
# road union drawn continuous via base rectangles. Border each road lightly, then inset central stroke.
for n,kind,r in roads:Mrect(r,'#b7aa8f' if kind in ('main','plaza') else '#b8b59f')
for n,kind,r in roads:
 x,y,w,h=r; d=.09;Mrect([x+d,y+d,w-2*d,h-2*d],'#e2d0a4' if kind in ('main','plaza') else '#efe7d0')
# gate axis design reserve (dashed line only; not navigational proof)
line([(106,136),(106,148)],'#c6a46b',3,'stroke-dasharray="5 5"')
# reserve native-size compound boundaries, lightly tinted. Show source-based internal forms.
for k,(n,label,r,col) in plots.items():
 Mrect(r,'#e9e8d6' if k!='agroforestry' else '#d1dec1','#7b9279',1.8,7,extra='stroke-dasharray="8 6"')
 zone_label(k)
# palace and gate native silhouette diagrams
roof(106,23,15.5,12.4,'#30577a');roof(98.0,24,5.0,8.0,'#30577a');roof(114,24,5.0,8.0,'#30577a')
Mrect([101,29.2,10,4.3],'#cfc4aa','#99947f',1.4)
roof(106,141,13.5,4.9,'#30577a');roof(101,143,3.1,5.0,'#30577a');roof(111,143,3.1,5.0,'#30577a')


# seven source compound internal geometry cues, extracted conceptually from source call positions
for k,(n,label,r,col) in plots.items():
 if k in ('hall','gate','guidance'):continue
 x,y,w,h=r;cx,cy=x+w/2,y+h/2
 def localroof(a,b,ww,hh):roof(cx+a,cy-b,ww,hh,col)
 def localrect(a,b,ww,hh,fill,stroke='none',sw=1):Mrect([cx+a-ww/2,cy-b-hh/2,ww,hh],fill,stroke,sw,4)
 def localcircle(a,b,rr,fill,stroke='#a29980'):C(cx+a,cy-b,rr,fill,stroke,1.5)
 if k=='residence':
  localrect(0,-2,7,25,'#d9ceb6');localrect(0,-2,30,9,'#d9ceb6');localroof(0,9,13.8,7.5)
  for side in (-1,1):
   localroof(side*12,-5,9,7);localroof(side*12,7,8,6.3);localcircle(side*15.3,-13,2,col)
  localcircle(0,-4,2.45,'#8fb9ae')
 if k=='cultivation':
  localrect(0,-5,7,22,'#d9ceb6');localcircle(0,3.8,8.8,'#d5cbb0');localcircle(0,3.8,5.0,col)
  for side in (-1,1):
   for yy in (-7.8,8.5):localcircle(side*13,yy,3,col)
 if k=='body_training':
  localrect(0,-3,17.5,15.5,'#d6cbb4');localcircle(0,-3,6,'#e8deca');localroof(0,11,14.8,5.4)
  for side in (-1,1):localroof(side*15,4.5,7,5);localrect(side*14.5,-11.5,3.8,1.5,'#967c58')
 if k=='agroforestry':
  localrect(0,0,4,39,'#e6dbba');localroof(-10,15.2,10,5.3);localroof(10,15.2,10,5.3)
  for yy in (-13,-3,7):
   localrect(-10,yy,15.2,8.1,'#a8ba80','#879563',1.5)
   for j in range(5):localrect(-10,yy-3.1+j*1.55,13.5,.8,'#738f5b')
  for row in range(4):
   for c in range(4):tree(cx+5.5+c*4.05,cy-(-17.5+row*7),1.45,'#73986b')
 if k=='manufacturing':
  localrect(0,0,7,38,'#d9ceb6');localrect(0,0,34,7,'#d9ceb6')
  for side in (-1,1):localroof(side*11,12,12,7.6);localroof(side*11,-11.5,12,7.6)
  for xx in (-17,-12):localcircle(xx,-6,1.2,'#a17955')
  for xx in (8,13,18):localcircle(xx,-6.3,.8,'#b09353')
 if k=='logistics':
  localrect(0,-3,8,27,'#d9ceb6');localrect(0,-3,31,8,'#d9ceb6');localroof(0,10,15.2,7.8)
  for side in (-1,1):
   localroof(side*13,1.5,9.2,6.8);localroof(side*13,-10.8,8,5.4)
   for j in range(3):localrect(side*(6.3+j*1.42),-5.2,1.1,1.0,'#b39a70')
 if k=='mining':
  localrect(0,-7,7,20,'#d9ceb6');localrect(0,10,23,12,'#a6a69b','#74796e',1.5)
  P([(cx-12,cy-5),(cx-14,cy-12),(cx-9,cy-15),(cx-4,cy-13),(cx+2,cy-16),(cx+8,cy-14),(cx+13,cy-9),(cx+10,cy-5)],'#8d978a','#606b61',2)
  localroof(0,3.7,7.5,3.1);localroof(-14,-8.8,8,5.2);localroof(14,-8.8,8,5.2)
# Guidance, preserving scale, distinct from cultivation.
C(71,116,6.8,'#d5cbb0','#9f9a7b',2);C(71,116,5.5,'#dfe4cb','#b3a46e',2);C(71,116,1.35,'#5c9c82','#b79a5d',2)
for i in range(8):C(71+4.3*math.cos(i*math.pi/4),116+4.3*math.sin(i*math.pi/4),.42,'#b5a064','#826d42',1.1)
roof(65.75,111,3.6,3.6,'#347e70');roof(76.25,111,3.6,3.6,'#347e70')

# Candidate garden features and specimen trees. Do not show actual coordinates as restored historical plants.
roof(79,13,10,5,'#50736c');T(ox+79*S,oy+10.3*S,'Tàng Kinh Các*',14,'#38594a',600,'middle')
for i in range(8):
 a=i*2*math.pi/8;tree(73+12*math.cos(a),24+10*math.sin(a),1.2,'#7e9f70')
# Add trees organically outside reserves and roads, no isolated phantom building sites.
rng=random.Random(20261207); reserved=unary_union([B(r) for _,_,r,_ in plots.values()]+[B(r) for _,_,r in roads])
water_bounds=[box(62,15,84,33),box(112,58,124,86),box(112,108,124,124)]
centers=[]
for i in range(1300):
 if len(centers)>=135:break
 x=rng.uniform(1.8,182.2);y=rng.uniform(1.8,158.2);rad=rng.uniform(.75,1.35)
 if reserved.distance(Point(x,y))<rad+.55 or any(b.distance(Point(x,y))<rad for b in water_bounds):continue
 if any(math.hypot(x-X,y-Y)<2.1 for X,Y in centers):continue
 centers.append((x,y));tree(x,y,rad,rng.choice(['#799e72','#88a479','#9bb187','#79936d']))
# Labels are on top of tree symbols.
for lx,ly,lab,ww in [(106,13,'01  ĐẠI ĐIỆN',17),(106,135.1,'02  SƠN MÔN',17),(71,106,'02b  DẪN TIÊN ĐÀI',19)]:
 Mrect([lx-ww/2,ly-1.8,ww,2.3],'#e9e8d6',rx=4);T(ox+lx*S,oy+ly*S,lab,19,'#23413b',700,'middle')
# central ceremonial avenue labels and functional reference numbered anchors.
for num,k,lab,p,par in refs:marker(num,*p)
T(ox+106*S,oy+41*S,'QUẢNG TRƯỜNG',16,'#786442',700,'middle')
T(ox+106*S,oy+132.8*S,'TIỀN ĐÌNH',16,'#786442',700,'middle')
E(f'<text x="{ox+106*S+6}" y="{oy+73*S}" transform="rotate(-90 {ox+106*S+6} {oy+73*S})" font-family="DejaVu Sans" font-size="20" font-weight="700" fill="#886e46" text-anchor="middle">ĐẠI LỘ 8 Ô</text>')
# River outside southern core with ceremonial bridge reserve. Does not claim traversable doors.
line([(x,164.2+1.1*math.sin(x*.075)+.4*math.sin(x*.19)) for x in range(0,185,2)],'#689f9e',62)
line([(x,164.2+1.1*math.sin(x*.075)+.4*math.sin(x*.19)) for x in range(0,185,2)],'#8bb8ac',37)
Mrect([102,159.8,8,12.5],'#cbb58b','#8b7d60',2,5);T(ox+106*S,oy+174*S,'CẦU / LỐI VÀO',18,'#34574b',700,'middle')
# scale bar and north arrow
line([(0,177),(16,177)],'#31594a',5);line([(0,176.4),(0,177.6)],'#31594a',3);line([(16,176.4),(16,177.6)],'#31594a',3);T(ox+17*S,oy+177*S+6,'16 ô',20)
# side information, limited compact legend
sx=1945; R(sx-12,oy-12,585,1600,'#f9f6ed','#d6d7c9',2,14)
T(sx+25,oy+40,'ĐỊNH HƯỚNG QUY HOẠCH',24,'#24493c',700)
T(sx+25,oy+82,'↑ BẮC   •   Đại Điện ở phía Bắc',21,'#526b5c',600)
T(sx+25,oy+125,'0,265× → 1,00×',34,'#2c6f56',700)
T(sx+25,oy+159,'Không còn ép nhóm kiến trúc vào lô nhỏ.',19,'#536a5c')
T(sx+25,oy+202,'16 VỊ TRÍ CHỨC NĂNG',23,'#24493c',700)
for i,(n,k,label,_,par) in enumerate(refs):
 yy=oy+244+i*44; R(sx+25,yy-24,36,29,'#e4e9d9','#80987b',1,8);T(sx+43,yy-4,n,16,'#284c3d',700,'middle');T(sx+76,yy-4,label,21,'#203c36',600)
T(sx+25,oy+985,'NGÔN NGỮ MẶT BẰNG',23,'#24493c',700)
leg=[('#30577a','Mái / khối kiến trúc nguồn'),('#e9e8d6','Ranh giới quần thể 1:1'),('#e2d0a4','Đại lộ / quảng trường'),('#efe7d0','Đường liên khu 6 ô'),('#b7cba5','Vườn, rừng, địa hình dự kiến'),('#9dc2b8','Hồ, suối, thủy cảnh')]
for i,(col,lab) in enumerate(leg):
 yy=oy+1033+i*42;R(sx+25,yy-22,36,27,col,'#829481',1,5);T(sx+76,yy,lab,19,'#465f50')
T(sx+25,oy+1315,'CHỐT TRƯỚC KHI RENDER',23,'#24493c',700)
for i,l in enumerate(['01  Duyệt kích thước lõi 184 × 160.','02  Duyệt trục lễ nghi và vị trí 9 khu.','03  Duyệt mật độ cây, hồ, cao độ.','04  Sau đó mới dựng phối cảnh 3D.']):T(sx+25,oy+1358+i*43,l,19,'#455f50',500)
T(sx+25,oy+1552,'* Chi tiết phụ trợ chỉ là gợi ý thiết kế.',17,'#7c6f58')
T(66,2072,'PHẠM VI: thiết kế concept · 16 chức năng không phải 16 lô runtime · sơ đồ mái là ký hiệu mặt bằng · không thay đổi gameplay.',22,'#5c6d60')
E('</svg>')
svg='\n'.join(els); (D/'TMB_IMPERIAL_MASTERPLAN_PROPOSAL.svg').write_text(svg)
cairosvg.svg2png(bytestring=svg.encode(),write_to=str(D/'TMB_IMPERIAL_MASTERPLAN_PROPOSAL.png'),output_width=W,output_height=H)
print('PLAN_VALIDATED',json.dumps(plan['validation']));print('PNG',D/'TMB_IMPERIAL_MASTERPLAN_PROPOSAL.png')
