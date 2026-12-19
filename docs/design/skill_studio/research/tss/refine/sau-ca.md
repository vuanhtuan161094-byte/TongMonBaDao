# Sáu nội tại · thử bằng chuỗi hành động

[Mục lục](README.md) · [Chi tiết 256 hạt, 7 cấu hình](sau-ca.csv)

Tách khỏi tỷ lệ thắng để tránh cộng các tình huống dựng vào trận thường. Bài thử ở Thần 100, hạt 910000–910255. Không ghi đè 342 mã đã thấy trong TSS08. Các đích và nguồn hiệu ứng được đưa vào phòng thử có chủ đích, không giả định cả chín Boss đều mang độc hay có lợi ích tước được.

## Kiếm P12 và P26

36s, tầm cố định, 12% trượt giả định dùng cùng dãy, tính riêng E chính. Địch có một lợi ích cố định và một lợi ích tước được trong 4s đầu mỗi 7s. Ở 2 ô, E thường trúng 5.202 lần, E Thủy trúng 4.743 lần. Ở 5 ô E thường không tới, E Thủy vẫn chạm 4.743 lần và P26 tước 766 lần. Chọn Thủy trước phiên có giá trị khoảng cách và đánh đổi lực. P26 chỉ xử lý sau trúng và không tự thêm sát thương. Không coi việc chọn thế là hàng nghìn lần kích P12.

Kiểm thêm P24 với ba gốc đánh hai địch. P30 dùng lượt 0, 3, 7 rồi 9s. Lần thứ tư sau lúc mở 3,1s không nhận.

## Độc P24 và P30

60s, 5 bạn 1.000 HP, cách 1–5 ô. Mỗi 3s thêm một độc bốn kỳ. Không phát liều sẵn. Tập trung riêng F13, F15 và F29. P24 loại thời gian chờ ở 119 trên 1.530 lần F13. Lịch độc chia giây nên chưa suy được số mạng cứu do bỏ 0,4s. P30 tạo 640 khiên trên 745 liều đã dùng. Chỉ 4.125 trong 83.200 lực chắn được dùng trước khi hết hạn do nguồn thử thưa. Không tăng X dựa trên số khiên tạo. L50 ưu tiên giữ chống độc khi thực sự còn kỳ khác.

## Phù P12 và P24

60s, cực được cung cấp cách 2s, mô phỏng hai đầu khi bắt đầu và khi nhả, bỏ qua thời gian ra tay đặt cực. F20 dùng trước khi sẵn sàng trong P0. P1 ưu tiên F11 khi có hai cực, địch trên tuyến và khoảng cách ban đầu ≤5 ô. Số lần nối thành công từ 1.495 lên 1.535, số lần F20 cùng là 768. P12 dùng điện khi tái nối trong 5s tăng từ 401 tới 430. P24 cứu được 275 và 278 lần nối nhờ thêm đúng một ô khi cả hai đầu đi xa. Không suy ra lực F20 giữ nguyên vì số cực mỗi lượt có thể khác. Cho thử P1, giữ quyền chọn trước khi cả hai tuyến khả thi.

Các cột A–F của tệp dữ liệu theo từng nhóm

- K2E/K5E là E thường, K2T/K5T là E Thủy ở 2 hoặc 5 ô. A–C là lần chạm, lực thô, lượt tước.
- D là F13, P24, F29, P30, khiên tạo, khiên dùng.
- P0/P1 là lần thử nối, đứt, nối thành công, tiêu điện, bắc cầu, F20.

## Tái lập

Chạy Python 3.12 trong thư mục trống. Đầu ra là sau-ca.csv.

~~~python
import csv,random,math
from collections import Counter
# R30 L100, room for six independent source/target identities
def sword(water,d,seeds):
 x,cd,reach,speed=(210,1.7,6,12) if water else (280,1.5517,3,0)
 a=Counter();ready=0
 for j in range(24):
  start=j*cd
  if d>reach:continue
  t=start+.4*cd+(d/speed if speed else 0)
  if t>=36:break
  if seeds[j]<.12:continue
  a['hit']+=1;a['force']+=x
  # one hostile permanent and one dispellable buff renewed every 7s
  batch=int(t/7)
  if t%7<4 and a['batch']!=batch+1 and t>=ready:
   a['strip']+=1;a['batch']=batch+1;ready=t+12
 return a
def poison(seed):
 r=random.Random(seed);a=Counter();cd13=cd29=p24=p30=0;doses=0
 # five partners, no automatic movement. toxin pays after each second
 sh=[0]*5;end=[0]*5;hp=[1000]*5;dist=[1,2,3,4,5];q=[[] for _ in hp];risk=[-1]*5
 for t in range(60):
  if t%3==0:
   j=r.randrange(5);q[j].append([t+1,r.choice([45,65,110,150]),4])
  for j in range(5):
   if hp[j]<=0:continue
   for tick in q[j]:
    if tick[0]==t and tick[2]:
     blocked=min(tick[1],sh[j]) if t<end[j] else 0;sh[j]-=blocked;a['blocked']+=blocked;hp[j]-=tick[1]-blocked;tick[2]-=1;tick[0]+=1
     if blocked<tick[1] and 0<hp[j]<300 and dist[j]<=4:risk[j]=t+2
   q[j]=[w for w in q[j] if w[2]]
  live=[j for j in range(5) if hp[j]>0 and q[j]]
  if not live:continue
  j=min(live,key=lambda j:(risk[j]<t,hp[j],j))
  dose=bool(doses and t>=cd29 and (t<cd13 or len(live)>1))
  if not dose and t<cd13:continue
  target=max(q[j],key=lambda w:w[1]*w[2]);rest=target[1]*target[2]
  if dose:
   a['F29']+=1;doses-=1;cd29=t+24
   if rest>130 and t>=p30:a['P30']+=1;a['shield']+=130;sh[j]=130;end[j]=t+2;p30=t+10
  else:
   a['F13']+=1;cd13=t+10
   wait=.4
   if risk[j]>=t and t>=p24:a['P24']+=1;wait=0;p24=t+9;risk[j]=-1
   assert t+wait<target[0]
   if t>=a['extract']:
    doses=min(doses+1,2);a['extract']=t+7.44
  q[j].remove(target);hp[j]=min(1000,hp[j]+(300 if dose else 162.5))
 return a
def rune(seed,prefer):
 # paired external movement trace, observations only at declaration and release
 r=random.Random(seed);a=Counter();poles=0;f11=f20=p12=p24=0;stored=-1
 for t in range(60):
  distance=r.choice((3,4,5,6));left=r.choice((0,.5,1));right=r.choice((0,.5,1));has=r.random()<.78;lost=r.random()<.06
  if t%2==0:poles=min(3,poles+1)
  legal=poles>=2 and t>=f11 and distance<=5 and has
  if t>=f20 and poles and not(prefer and legal):
   a['F20']+=1;f20=t+22;poles=0;continue
  if not legal:continue
  a['try']+=1;after=distance+left+right
  bridge=(not lost and t>=p24 and left>0 and right>0 and 5<after<=6)
  if lost or (after>5 and not bridge):
   a['break']+=1
   if t>=p12 and stored<t:stored=t+5
   if lost:poles-=1
   continue
  if bridge:a['P24']+=1;p24=t+9
  if stored>=t:a['P12']+=1;a['bonus']+=117;stored=-1;p12=t+6
  a['F11']+=1;f11=t+8;poles-=2
 assert a['try']==a['break']+a['F11'] and a['P12']<=a['break'] and a['P24']<=a['F11']
 return a
assert not sword(False,5,[1]*24)['hit'] and sword(True,5,[1]*24)['hit']
assert not sword(True,6.1,[1]*24)['hit'] and not sword(True,5,[0]*24)['strip']
assert sword(True,5,[1]*24)['strip']<=3
def judge(ts):
 history=[];open_until=-1
 for t in ts:
  if t<open_until:return True
  history=[u for u in history if t-u<=8]+[t]
  if len(history)>=3:open_until=t+3;history=[]
 return False
assert judge([0,3,7,9]) and not judge([0,3,7,10.1]) and not judge([0,4,8.2,9])
def clone(roots):return len({r for t,r,enemy in roots if 6-t<=6})>=3
assert clone([(0,1,1),(3,2,2),(6,3,1)]) and not clone([(1,1,1),(2,1,1),(4,2,1)])
rows=[]
for n in range(256):
 seed=910000+n;r=random.Random(seed);rolls=[r.random() for _ in range(24)]
 for d in [2,5]:
  for w in [False,True]:
   a=sword(w,d,rolls);rows.append([seed,'K'+str(d)+('T' if w else 'E'),a['hit'],a['force'],a['strip']])
 a=poison(seed);rows.append([seed,'D',a['F13'],a['P24'],a['F29'],a['P30'],a['shield'],a['blocked']])
 for v in [0,1]:
  a=rune(seed,v);rows.append([seed,'P'+str(v),a['try'],a['break'],a['F11'],a['P12'],a['P24'],a['F20']])
with open('sau-ca.csv','w') as f:
 w=csv.writer(f,lineterminator='\n');w.writerow(['seed','case','A','B','C','D','E','F']);w.writerows([r+['']*(8-len(r)) for r in rows])
for k in dict.fromkeys(r[1] for r in rows):print(k,[sum(z) for z in zip(*(r[2:] for r in rows if r[1]==k))])
~~~
