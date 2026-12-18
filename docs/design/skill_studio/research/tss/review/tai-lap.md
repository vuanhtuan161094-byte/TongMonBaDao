# Phép thử độc lập của TSS06

[Đọc kết quả](doikhang.md) · [Dữ liệu đầu vào 9cd7c9ee](https://github.com/vuanhtuan161094-byte/TongMonBaDao/blob/9cd7c9eedffd1ce3f1897aa2151e769c13f708a1/docs/design/skill_studio/research/tss/cards.csv)

**Harness.** Tại HEAD 9cd7c9eedffd1ce3f1897aa2151e769c13f708a1, gọi trực tiếp các hàm xuất sẵn routeTask, recoveryPacket và selfTest trong tmb_skill_router.cjs với GAMEPLAY_INDEX và CURRENT_CHECKPOINT từ GitHub, nhánh integration/pve-p0-playable-ui-20261103. 44 kiểm tra, 13 tình huống định tuyến. Đây là kiểm tra đường dẫn ngữ cảnh, không phải kiểm tra game. Không chạy lớp CLI kiểm cây Git. Mô hình số chạy độc lập dưới đây.

## Cách đọc

- Dùng Python 3 và thư viện chuẩn. Lưu hai khối Python vào thư mục tạm có bản gốc cards.csv ở liên kết trên. Không đọc lại bảng 348.csv đã chỉnh vì sẽ nhân hệ số hai lần. Mã chỉ là phép thử ngoại tuyến, không phải mô-đun của game.
- Mỗi trận dùng hai bản chiếu ở cấp 100 cùng bậc. Công chuẩn hóa 100, máu 2.100/3.000/3.940 theo bậc, đổi hệ số máu qua LIFE. Không có chênh trang bị. Ba cấu hình mở cách 2, 6, 4 ô. Cấu hình thứ ba giảm xác suất tiếp xúc vì cơ động. Độ trễ phụ thuộc cự ly ban đầu và nhiễu 0–0,25 giây. Xử lý theo giờ nhả, hẹn tác động, hồi thân và thời gian hồi. Không dựng hình học, đường di chuyển, xác suất chính xác của game hay AI native.
- Chọn hành động sẵn sàng đầu tiên trong policy, kiểm tra một số tài nguyên đặc trưng. E dự phòng. Các hành động ngoài danh sách không phát. Mỗi cặp đấu hai lượt đổi bên cùng hạt giống. Trước/sau dùng chung hạt giống nhưng không bảo đảm cùng chuỗi rút sau khi lịch hành động phân kỳ. Tham số ban đầu được thăm dò riêng ở seed 6201. Chạy số công bố dưới đây với hạt khác.
- Xấp xỉ tiếp xúc 92% thường, 83% tuyệt kỹ trước các điều chỉnh vị trí và trạng thái. Lực ngẫu nhiên từ 87% đến 113% dùng cho mô hình. Làm chậm được thể hiện bằng thay đổi xác suất chạm, phong ấn ngăn lựa chọn F tiếp theo. Đỡ được rút thành quỹ theo thời gian. Khế có xác suất ghi khoản giả định. Mắt và lá dùng lịch tuổi. Hạp có rủi ro bị cắt 9% mỗi bước trong đấu đơn, khác với phép thử chuỗi không bị cắt. Kim xấp xỉ bằng hệ số lực, Hỏa và Thổ không giải riêng. Cú chỉ trong đấu đơn không được cấp nhiệt từ địch thứ hai. Xác suất trúng, di chuyển, né, chiều dài đợt và ưu tiên là tham số mô hình, không được chép vào thẻ.
- Hạn trận 35s, so HP còn lại nếu quá hạn, không có lượt quá hạn trong năm tập công bố. Không có engine, vòng lặp Save, cảnh Godot hay logic nhận thưởng. Thay đổi thời gian nhả hoặc số hành động có thể làm đổi kết quả. Chỉ so định hướng, không đánh đồng hội tụ số với đã cân bằng trong trận thật.

### Lệnh tái lập

```sh
LIFE=1 python3 sim.py 64 718310 0 pre
LIFE=1 python3 sim.py 64 718310 1 post
LIFE=.72 python3 sim.py 32 39914 1 short2
LIFE=.72 python3 sim.py 32 39914 2 adapt2
LIFE=1.35 python3 sim.py 32 518301 1 long
python3 stress.py
```

Trong năm tệp kết quả, realm 0–2 lần lượt là Nhân, Tiên, Thần. zone 0–2 là gần, xa, cơ động. Hai chỉ số phái bắt đầu từ 0 theo thứ tự xuất hiện trong dữ liệu. Lấy left_points chia n. Điểm phía kia bằng 1 trừ kết quả này. Lấy trung bình trên 11 đối thủ ở các cấu hình muốn so. Cột trong cap-dau.csv lưu tử số, mẫu số ghi ở tên cột.

### sim.py

```python
# Python 3.11+, chạy tại thư mục chứa cards.csv gốc của TSS05.
import csv, math, random, statistics as st, itertools as it, heapq, sys
from collections import Counter
raw=list(csv.DictReader(open('cards.csv',encoding='utf8')))
names=list(dict.fromkeys(x['school'] for x in raw))
D={(names.index(x['school']),x['card']):x for x in raw}
# Thiết diện 1 đối 1. Mỗi dòng là những hành động được khảo sát, theo ưu tiên.
policy=['10 19 08 01','20 10 01 05 08','10 13 01 05 08','10 07 01 05 08','10 07 01 05 27','20 10 07 01 05 15','29 10 08 01 05','01 10 20 08 11 19','10 07 01 19 21','20 07 19 01 08 11 21','20 10 07 01','01 13 29 10 08 07']
sword={'E':([140,210,280],[1.8,1.6667,1.5517]),'F01':([300,480,750],[6]*3),'F08':([300,450,650],[14,13,12]),'F10':([750,1050,1400],[32,28,25]),'F19':([0,245,340],[0,18,16])}
reach=[2,2,1.5,4,6,1.5,2,5,6,5,5,5]
# location, risk, exposure. A unit of attack is one percent of ATK.
def stats(i,k,h):
 if i==0:return (sword[k][0][h],sword[k][1][h])
 d=D[i,k]; s=d[['Nhan_L1_L100','Tien_L1_L100','Than_L1_L100'][h]]
 if not s:return (0,0)
 v=float(s.split('→')[1])
 return (v,float(d['cycle_or_cd_s'])) if d['scaling']=='X' else (0,v)
P={}
for h in range(3):
 for i in range(12):
  P[i,h]=[(k,*stats(i,k,h)) for k in ['F'+x for x in policy[i].split()]+['E'] if stats(i,k,h)[1]]
# Tinh chỉnh trên tập thử. Không sửa thẻ đã chọn.
tune={(0, 'F19'): (0.64, 0.64, 0.64), (1, 'F01'): (1.35, 1.4, 1.5), (1, 'F10'): (1.23, 1.26, 1.33), (1, 'E'): (1.22, 1.25, 1.39), (2, 'F10'): (0.88, 1.22, 1.45), (2, 'F01'): (0.94, 1.16, 1.38), (3, 'F10'): (0.68, 1, 1.2), (3, 'F07'): (0.86, 1.11, 1.33), (4, 'F07'): (1.25, 1.4, 1.34), (4, 'E'): (1.14, 1.28, 1.26), (4, 'F10'): (1.15, 1.28, 1.18), (5, 'F20'): (0.74, 0.45, 0.62), (5, 'F10'): (0.96, 0.82, 0.94), (5, 'F15'): (0.8, 0.8, 0.8), (6, 'F01'): (1.18, 1.3, 1.45), (6, 'F08'): (1.34, 1.58, 1.55), (6, 'E'): (1.16, 1.3, 1.3), (6, 'F29'): (1, 1, 1.3), (7, 'E'): (1.25, 1.22, 1.5), (8, 'F01'): (1.35, 1.32, 1.27), (8, 'F07'): (1.3, 1.27, 1.25), (8, 'E'): (1.33, 1.31, 1.4), (9, 'E'): (1.61, 1.41, 1.6), (9, 'F01'): (1.4, 1.25, 1.22), (9, 'F07'): (1.32, 1.25, 1.24), (10, 'F01'): (1.2, 1.31, 1.51), (10, 'F07'): (1.25, 1.62, 1.56), (10, 'E'): (1.18, 1.28, 1.41), (11, 'F10'): (0.98, 1.1, 1.1), (11, 'F08'): (0.94, 1.04, 1.09)}
def fight(i,j,h,seed,zone,post):
 rng=random.Random(seed); roll=rng.random
 actors=[i,j];Q=[];seq=0
 hp0=[2100,3000,3940][h]*float(__import__('os').environ.get('LIFE','1')); hp=[hp0,hp0]; shield=[0,0]; expiry=[0,0]; slow=[0,0]; ban=[0,0]
 live=[{},{}];cd=[{},{}]; root=[0,0]
 def add(t,a,v,hit=1,cc=0,arm=0,kind='hit'):
  nonlocal seq
  seq+=1;heapq.heappush(Q,(round(t,5),seq,a,v,hit,cc,arm,kind))
 for a,x in enumerate(actors):
  r=reach[x]+(x==0 and h==2)
  add(max(0,[2,6,4][zone]-r)/4+roll()*.25,a,0,kind='act')
 t=0
 while Q and min(hp)>0:
  assert seq<2000
  t,_,a,v,hit,cc,arm,kind=heapq.heappop(Q)
  if t>35:break
  b=1-a;x=actors[a];y=actors[b];s=live[a];u=live[b]
  if kind=='bite':
   if t<=s.get('pack',0) and s.get('extra',0)>0:
    v+=s['buff'];s['extra']-=1
  if kind=='guard':
   shield[a]=max(shield[a] if expiry[a]>t else 0,v);expiry[a]=t+arm;continue
  if kind=='heal':
   hp[a]=min(hp0,hp[a]+v);continue
  if kind!='act':
   if roll()>hit:continue
   if kind=='dot' and t>s.get('spent',1e9)+1e-6:continue
   if kind=='seal':ban[b]=max(ban[b],t+cc)
   if kind=='push':slow[b]=max(slow[b],t+cc)
   if kind=='e' and x==2:
    root[a]=root[a]+1 if t-s.get('last',-30)<=2 else 1;s['last']=t
    if root[a]==3 and t>=s.get('hand',0):v+=stats(2,'P02',h)[0];root[a]=0;s['hand']=t+3
   if kind=='e' and x==5:s['qi']=min(5,s.get('qi',0)+1)
   if expiry[b]<=t:shield[b]=0
   value=v*rng.uniform(.87,1.13)
   absorbed=min(shield[b],value);shield[b]-=absorbed;paid=min(hp[b],value-absorbed);hp[b]-=paid
   if arm:hp[a]=min(hp0,hp[a]+paid*arm)
   continue
  
  deck=P[x,h]
  if post==2:
   priorities={2:"05 13 01 10 08",8:"07 01 19 10 21",10:"10 07 01 20",11:"01 08 07 10 13 29"}
   if (x in priorities) and (x!=11) and (x!=8 or h!=0 or zone==0):
    order=['F'+m for m in priorities[x].split()]+['E']
    deck=sorted(deck,key=lambda row:order.index(row[0]))
  for k,v,c in deck:
   if k!='E' and (cd[a].get(k,0)>t+1e-6 or t<ban[a]):continue
   if x==10 and k=='F01' and len([m for m in s.get('eyes',[]) if m>t])>=3:continue
   if x==7 and (k=='F10' and not s.get('ripe',99)<=t+.55<s.get('gone',0) or k=='F20' and t<s.get('gone',0) or k=='F11' and t>=s.get('cut',0)):continue
   if x==8 and (k in ('F07','F10') and not any(r>t for r in s.get('paper',[]))):continue
   if x==9 and (k=='F07' and not (s.get('curse',99)+1<t<s.get('curse',99)+8 and s.get('charge',0)) or k=='F20' and not s.get('curse',99)+3<=t<s.get('curse',99)+8 or k=='F19' and t>s.get('watch',-1)):continue
   if x==10 and (k=='F10' and len([m for m in s.get('eyes',[]) if m>t+.55])<3 or k=='F07' and len([m for m in s.get('eyes',[]) if m>t])<2):continue
   if x==11 and (k=='F29' and t>s.get('cart',-1) or k=='F10' and t>s.get('wolf',-1)):continue
   break
  e=k=='E';ult=k in ('F10','F20','F29'); wind=c*.4 if e else .55 if ult else .25
  dur=c if e else .95 if ult else .5
  if x==0:wind,dur={'F01':([.3,.3,.35][h],[.65,1.25,1.8][h]),'F08':(.15,.5),'F10':([.4,.5,.65][h],[.75,1,1.25][h]),'F19':(.45,.8)}.get(k,(wind,dur))
  start=t+wind;cd[a][k]=t+(0 if e else wind+c)
  if post:v*=tune.get((x,k),[1]*3)[h]
  mobile=zone==2
  acc=(.92 if not ult else .83)-(.10 if mobile else 0)-(.05 if zone==1 and reach[x]<3 else 0)
  if t<slow[b]:acc=min(.99,acc+.1)
  if t<slow[a]:acc-=.09
  def atk(dt=0,f=1,p=acc,cc=0,kind='hit',leech=0):add(start+dt,a,v*f,p,cc,leech,kind)
  if e:
   atk(0,1,acc,0,'e')
   if x==7 and t>=s.get('sample',0) and roll()<acc:
    s['sample']=start+3
    for n in range(1,4):atk(n,.2,1)
  elif x==0:
   if k=='F10':
    n=[3,6,12][h];end=[1.45,2.05,2.75][h];mode=roll()
    on_path=roll()<(0.78 if mobile else .90)
    for m in range(n):atk(.24+.045*m,.7/n,acc if on_path else .35)
    atk(end-wind,.3,min(.99,acc+.06*(mode<[.2,.25,.3][h])) if on_path else .22)
   elif k=='F01':
    for m,f in enumerate([[1],[.25,.30,.45],[.12,.15,.18,.20,.35]][h]):atk(.30*m,f)
   elif k=='F08':atk(.28,.6);atk([1.1,1.7,2.4][h],.4,acc-.12)
   else:
    n=0
    while True:
     elem=rng.randrange(5);dt=.35+.24*n;power=.72**n
     atk(dt+.28,power*[1.07,1,1,1,1][elem],acc,.7 if elem==2 else 0,'push' if elem==2 else 'hit',.15 if elem==1 else 0)
     n+=1
     if roll()>=.5 or roll()<.09 or dt>35:break
  elif k=='F05' and x in (1,2,3,4,5,6) or (x,k) in [(5,'F20'),(8,'F19'),(11,'F13')]:
   if (x,k)==(11,'F13'):s['cart']=start+12
   if x!=4 or reach[y]>=4:add(start,a,v,arm=1.2 if k=='F05' else 2,kind='guard')
  elif x in (1,2) and k=='F10':
   count=9 if x==1 else 12;step=.16 if x==1 else .12;dur+=step*(count-1)
   contacts=rng.randrange(3,count+1) if roll()<(.57 if mobile else .34) else count
   for m in range(contacts):atk(m*step)
  elif x==2 and k=='F01':atk();atk(.16)
  elif x==2 and k=='F13':
   atk()
   if roll()<.50: 
    for n in (1,2,3):atk(n,1/3)
  elif x==3 and k=='F10':atk(.1,1,acc,1,'push')
  elif x==4 and k=='F10':dur+=.6;atk(.9,1.08)
  elif x==4 and k=='F27':atk(.3);atk(.8,1,acc-.14);dur+=.5
  elif x==5 and k=='F07':
   q=min(2,s.get('qi',0));s['qi']=s.get('qi',0)-q;atk(0,1+q*.25)
  elif x==5 and k=='F15':atk(leech=.3)
  elif x==6 and k=='F29':
   core=roll()<(.35 if mobile else .62);split=roll()<.3 and s.get('hot',0)>=3
   factor=(1.5 if core else .75)*(1+.08*min(3,s.get('hot',0)));s['hot']=0
   atk(.9,factor*(.7 if split else 1),acc,.65 if core else .25,'seal' if core else 'push')
   if split:atk(1.45,.3*factor)
  elif x==6 and k=='F10':atk(.7,1,acc,.5,'push')
  elif x==7:
   if k=='F01':
    if roll()<acc:
     s['ripe']=start+2;s['gone']=start+4;s['venom']=v
     s['spent']=1e9
     for m in range(1,5):atk(m,.25,1,0,'dot')
   elif k=='F10':
    owed=max(0,4-int(start-(s['ripe']-2)))
    s['spent']=start;s['gone']=0;atk(0,1+.75*owed*.25*s['venom']/v,1)
   elif k=='F08':
    if roll()<acc:add(start,a,v);s['cut']=start+4
   elif k in ('F11','F19'):
    for m in (1,2,3):atk(m,1/3 if k=='F11' else 1)
   else:atk(.45)
  elif x==8:
   if k=='F01':s.setdefault('paper',[]).append(start+6);atk()
   elif k in ('F07','F10'):
    s['paper']=[r for r in s.get('paper',[]) if r>start]
    for m in range(len(s['paper']) if k=='F10' else min(1,len(s['paper']))):s['paper'].pop(0);atk(.3*m,1 if k=='F10' else 1.15)
   else:atk(.3)
  elif x==9:
   if k=='F01':s['curse']=start;s['charge']=roll()<.75;atk()
   elif k=='F08':
    s['watch']=start+1 if roll()<.68 else -1
    if s['watch']>0:atk(.35,1,1)
   elif k=='F07':s['charge']=0;atk(0,1,acc,.25,'seal')
   elif k=='F11':dur+=1;atk(1,1,acc,2,'push')
   elif k=='F20':atk(0,1,acc,3,'push')
   elif k=='F19':atk(0,1,acc,.35,'seal')
   else:atk(.5,1,.7)
  elif x==10:
   if k=='F20':
    n=sum(roll()>(.21 if mobile else .1) for _ in range(4))
    split=n==4 and roll()<.25
    if n>=3:atk(1.2,.5 if n==3 else .65 if split else 1,acc,.8 if n==4 else 0,'seal')
    if split:atk(1.65,.35,acc)
   elif k=='F01':s.setdefault('eyes',[]).append(start+9);atk(0,1,acc,.5,'push')
   elif k=='F10':
    s['eyes']=[]
    for m in range(3):atk(.4*m,1,acc-.15)
   else:atk()
  elif x==11:
   if k=='F01':
    s['wolf']=start+12
    for m in range(1,9):atk(1.4*m,1,acc*.84,0,'bite')
   elif k=='F10':
    s.update(pack=start+6,extra=4,buff=v)
   elif k=='F08':
    for m in range(1,8):atk(1.6*m+.2,1,acc*.85)
   elif k=='F29':
    back=s.get('wolf',0)>start and roll()<.3
    atk(.9,.65 if back else 1,acc,.45,'push')
    if back:atk(2.1,.35,acc-.1)
   else:atk()
  else:atk()
  add(t+dur,a,0,kind='act')
 return (.5 if hp[0]==hp[1] else float(hp[0]>hp[1])),min(35,t),min(hp)>0
def batch(arg):
 h,i,j,n,seed,post=arg;out=[]
 for z in range(3):
  r=[fight(*([j,i] if a else [i,j]),h,seed+z*1000000+h*100000+i*5000+j*200+m,z,post) for m in range(n) for a in [0,1]]
  out.append((sum(1-v if a%2 else v for a,(v,_,_) in enumerate(r)),sum(t for _,t,_ in r),sum(d for *_,d in r)))
 return (h,i,j,out)
def run(n,seed,post,file):
 import multiprocessing
 with multiprocessing.Pool(5) as p:
  results=p.map(batch,[(h,i,j,n,seed,post) for h in range(3) for i,j in it.combinations(range(12),2)])
 out=csv.writer(open(file+'.csv','w'));out.writerow(['realm','left','right','zone','n','left_points','seconds','timeouts'])
 for h,i,j,v in results:
  for z,(s,t,d) in enumerate(v):out.writerow([h,i,j,z,2*n,s,round(t,4),d])
if __name__=='__main__':run(int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]),sys.argv[4])

```

### stress.py

```python
from random import Random
from statistics import mean
from collections import Counter
from math import sqrt
r=Random(912240)
N=200000
hist=[];elements=Counter();powers=[]
for _ in range(N):
 n=0
 while True:
  n+=1;elements[r.randrange(5)]+=1
  if r.random()>=.5:break
 hist.append(n);powers.append(217.6*(1-.72**n)/.28)
hist.sort()
print('Hap',mean(hist),[hist[int(N*q)-1] for q in [.5,.95,.99,1]],sum(x>=8 for x in hist),sum(x>=12 for x in hist),mean(powers),elements)
for p in [.0,.1,.21,.4]:
 a=Counter(sum(r.random()>=p for k in range(4)) for _ in range(N))
 assert sum(a.values())==N
 print('Quan',p,round(a[4]/N,5),round((a[4]+.5*a[3])/N,5))
for x in [.5,1.3,1.300001,2,3.5,3.50001]:
 f=1.5 if x<=1.3 else .75 if x<=3.5 else 0
 print('Chi',x,round(533*1.24*f,3))
for alive in (False,True):
 for back in (False,True):
  for out,ret in [(0,0),(1,0),(0,1),(1,1)]:
   paid=(.65 if back else 1)*out+.35*(alive and back)*ret
   assert 0<=paid<=1
for loss in range(1001):
 for pool in [0,50,250,500]:
  for guard in [200,300,330,800]:
   transfer=min(.25*loss,pool,max(0,guard-300))
   self_damage=loss-transfer;debt=.35*self_damage
   assert abs(loss-transfer-debt-(self_damage-debt))<1e-8 and guard-transfer>=min(guard,300)
print('16 carriage & 16016 share/debt cases OK')

```
