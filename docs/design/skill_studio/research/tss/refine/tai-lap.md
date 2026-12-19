# Tái lập TSS09 ngoài game

[Kết quả](can-bang.md) · [Sáu ca có bộ thử riêng](sau-ca.md)

Python 3.12.16, thư mục tạm, UTF-8. Lấy khối đầu trong [TSS08](../practical/tai-lap.md) thành sim8.py. Đặt [bo-chieu.csv](../myth/bo-chieu.csv), [noi-tai.csv](../practical/noi-tai.csv) và godot/data/combat/pve_ranked_actions_v1.json đổi tên thành boss.json cạnh nó, từ mốc 6f1246ed. Lưu năm khối dưới theo tiêu đề. Các đoạn đọc và chỉnh mô hình TSS08 trong bộ nhớ để tách đối chứng, không chạy trong dự án Godot.

    python trial9.py boss.json
    python isolate9.py boss.json
    python active9.py boss.json
    python time9.py boss.json
    python focus9.py boss.json

Kết quả theo thứ tự là cap.csv và doi.csv, kiem-doi-chung.csv, chu-dong.csv, nhip.csv, chon-chieu.csv. Chỉ số bậc 0–2 ứng với Nhân, Tiên, Thần. Mã đội 0–11 theo thứ tự trong bo-chieu.csv. Boss −1 là đấu người, 0–8 theo thứ tự [hồ sơ](../practical/boss.csv). Điểm hòa là 0,5. hpMargin là chênh tỷ lệ HP còn lại của Kiếm trừ đối thủ.

- trial9 chạy 3.168 đơn và 2.304 đội. isolate9 chạy 2.112 lượt, active9 chạy 40 × 176 lượt. Hai phép sau lặp lại đối chứng của phép đầu.
- time9 chạy 3 × (3.168 + 288 + 288) lượt. focus9 chạy 2 × (1.584 + 288 + 288) lượt với hạt khác. Tổng số lượt chạy gồm các lần lặp, không suy ra số quan sát độc lập.
- Đồng hồ thay thế dùng tổng niệm và hồi thân để xếp lượt kế, chưa dời toàn bộ thời điểm tiếp xúc. Các mốc Kiếm còn ước lượng, nhất là F03 chỉ tính phần đi và F27 tính ba đoạn. F10 Trận chưa có hình học từng cạnh. Trong mô hình cố định không được dùng số lượt thắng để suy ra lợi thế thật của tầm đánh.

## trial9.py

~~~python
from pathlib import Path
src=Path('sim8.py').read_text().split("N=int(sys.argv")[0]
def swap(a,b):
 global src
 assert src.count(a)==1,a
 src=src.replace(a,b)
src=src.replace('\nprobes()\n','\n')
swap("for j,i in enumerate(order):unit(i,j//6,j%6,life)","""for j,i in enumerate(order):
  member=unit(i,j if len(order)==2 else j//6,1 if len(order)==2 else j%6,life)
  if mode=='auto' and i==0 and h>=1 and seed%2==1:member.state['water']=1""")
swap("   if not gate(s,rule,t,e,z.i,flags):continue","""   if (i,key) in {(7,'P24'),(7,'P30'),(8,'P12'),(8,'P24'),(0,'P14')}:continue
   if i==0 and key=='P24':
    if t<s[key]:continue
    s['trio']=[v for v in (s['trio'] or []) if t-v<=6]+[t]
    if len(s['trio'])<3:continue
    s['trio']=[];s[key]=t+cool
   elif i==0 and key=='P30':
    if t<s[key]:continue
    mark=('mark30',z.i)
    if t>=s['open30',z.i]:
     s[mark]=[v for v in (s[mark] or []) if t-v<=8]+[t]
     if len(s[mark])==3:s['open30',z.i]=t+3;s[mark]=[]
     continue
    s['open30',z.i]=0;s[key]=t+cool
   elif not gate(s,rule,t,e,z.i,flags):continue""")
swap("  if i==0 and k=='E':cd=max", """  if i==0 and k=='E' and s['water']:x,cd=(160,1.8) if h==1 else (210,1.7)
  if i==0 and k=='E':cd=max""")
swap("m=min(2,s['qi']);","m=min(1 if mode!='core' and s['debt']>0 else 2,s['qi']);")
swap("   return bias+roll()*1.5", """   if mode!='core':
    if i==8 and k=='F11' and s['pole']>=2:bias=3
    if i==8 and k=='F20' and s['pole']==1 and 'F11' in kit and a.cd['F11']<=t+2:bias=-3
    if i==9 and k=='F10' and friend.hp>.9*life:bias=-3
    if i==9 and k=='F15' and s['pool']>0:bias=1.2
    if i==2 and k=='F15' and a.hp>.92*life:bias=-3
    if i==2 and k=='F10' and z.hp>.15*z.mx:bias=1.1
    if i==5 and k=='F11':bias=2 if s['debt']>0 else -3
    if i==3 and k=='F07' and len(area(en,z,'l'))>1:bias=1
    if i==10 and k=='F05' and friend.hp>.75*life:bias=-2
    if i==11 and k=='F10' and s['pet']>t+4:bias=1.5
    if i==1 and k=='F08' and z.end>t and z.shield>0:bias=2
    if i==6 and k=='F29' and s['heat']==3:bias=1.5
    if i==4 and k=='F01' and len(area(en,z,'a'))==1:bias=1.5
    if i==7 and k=='F13':bias=2 if any(w.state['poison']>t for w in team) else -1
   return bias+roll()*1.5""")
swap("if mode=='tuned':x*=tune.get((i,k),(1,1,1))[h]","if mode=='delta':x*=change.get((i,k),(1,1,1))[h]")
swap("record=mode=='tuned'","record=False")
exec(src)
change={(1,'F10'):(.95,1,1),(2,'F01'):(1.2,1.15,1.15),(2,'F10'):(1.1,1.15,1.15),(3,'F07'):(1,1.1,1.1),(4,'F07'):(1,1.15,1.12),(5,'F07'):(1.18,1.15,1.18),(6,'F10'):(.95,1,1),(7,'F08'):(1.1,1.1,1.1),(8,'F10'):(.95,1,1.1),(9,'F01'):(1.14,1.1,1.1),(10,'F07'):(1,1.1,1.12),(11,'F01'):(1.05,1.12,1.12)}
summary=[];duels=[];freq=[]
for h in range(3):
 for i,j in itertools.combinations(range(12),2):
  vals=[]
  for n in range(8):
   seed=931000+h*10000+i*500+j*10+n
   for side in [(i,j),(j,i)]:
    row=play(side,h,seed,'policy')
    vals.append((row[6] if side[0]==i else 1-row[6],row[5]))
  duels.append([h,names[i],names[j],sum(x[0] for x in vals),len(vals),round(st.median(x[1] for x in vals),2)])
 for n in range(48):
  seed=950000+1000*h+n
  perm=random.Random(seed).sample(range(12),12)
  for side in (perm,perm[6:]+perm[:6]):
   for mode in ('core','policy','auto','delta'):
    summary.append(play(side,h,seed,mode))
    summary.append(play(side[:6],h,seed,mode,3*h+n%3))
 for m in ('core','policy','auto','delta'):
  team=[r for r in summary if r[0]==m and r[1]==h and r[3]==-1]
  print(h,m,[round(st.mean(r[6] for r in team if str(i) in r[4].split('-'))*100,1) for i in range(12)],flush=True)
write('cap','age left right scoreLeft games medianSeconds',duels)
write('doi','mode age seed boss team seconds win hp foe phase',summary)
~~~

## isolate9.py

~~~python
from pathlib import Path
s=Path('trial9.py').read_text().split('summary=[]')[0]
patch="""swap("if direct and z.i==0 and z.stun<=t and mode!='off':","if direct and z.i==0 and z.stun<=t and mode not in ('off','no09'):")
swap("opts=[k for k in kit if k!='E' and valid(k)]","opts=[] if mode=='plain' else [k for k in kit if k!='E' and valid(k)]")
swap("def play(order,h,seed,mode,b=-1):","def play(order,h,seed,mode,b=-1):\\n plain=mode=='plain'\\n if plain:mode='off'")
swap("opts=[] if mode=='plain'", "opts=[] if plain")
"""
exec(s.replace('exec(src)',patch+'exec(src)'))
out=[]
for h in range(3):
 for j in range(1,12):
  for m in ('plain','off','no09','policy'):
   group=[]
   for n in range(8):
    for order in [(0,j),(j,0)]:
     x=play(order,h,931000+h*10000+j*10+n,m)
     group.append((x[6] if order[0]==0 else 1-x[6],x[7]-x[8] if order[0]==0 else x[8]-x[7],x[5]))
   out.append([h,names[j],m,sum(x[0] for x in group),len(group),round(st.mean(x[1] for x in group),5),round(st.mean(x[2] for x in group),2)])
write('kiem-doi-chung','age opponent mode swordScore games hpMargin seconds',out)
for h in range(3):
 print(h,[(m,sum(row[3] for row in out if row[0]==h and row[2]==m), round(st.mean(row[5] for row in out if row[0]==h and row[2]==m),3)) for m in ('plain','off','no09','policy')])
~~~

## active9.py

~~~python
from pathlib import Path
s=Path('trial9.py').read_text().split('summary=[]')[0]
s=s.replace('exec(src)',"""swap("opts=[k for k in kit if k!='E' and valid(k)]","opts=[k for k in kit if k!='E' and valid(k) and not (i==0 and k in skip)]")
exec(src)""")
exec(s)
out=[]
for h in range(3):
 for omit in ['baseline']+[k for k in F[0,h] if k!='E']+['F01+F10']:
  skip=omit.split('+')
  q=[]
  for j in range(1,12):
   for n in range(8):
    for order in [(0,j),(j,0)]:
     r=play(order,h,931000+h*10000+j*10+n,'policy')
     q.append((r[6] if order[0]==0 else 1-r[6],(r[7]-r[8])*(1 if order[0]==0 else -1)))
  out.append([h,omit,len(q),sum(x[0] for x in q),round(st.mean(x[1] for x in q),5)])
 print(h,sorted([r for r in out if r[0]==h],key=lambda r:r[4])[:5])
write('chu-dong','age omitted n swordScore hpMargin',out)
~~~

## time9.py

~~~python
from pathlib import Path
import math
s=Path('trial9.py').read_text().split('summary=[]')[0]
exec(s.split('\nexec(src)')[0])
swap("  wait+=s.pop('delay',0)", """  if k!='E':
   if i:
    wait=.30 if k in ('F03','F05','F06') else .95 if k in ('F10','F20','F29') else .70 if k in ('F19','F21','F27') else .50
   else:
    wait={'F03':(.4,.6,.75)[h],'F06':.5,'F08':.5,'F13':.6,'F15':.8,'F20':1.35,'F21':1,'F27':1.6,'F29':.9}.get(k,wait)
  wait+=s.pop('delay',0)""")
swap("  if real:\\n   emit(a,'hit'".replace('\\n','\n'),"""  if real:
   if i==5 and mode!='clock' and k in ('E','F01','F07','F10','F15','F19','F27'):
    s['qi']=min(5,s['qi']+1)
   emit(a,'hit'""")
src=src.replace("min(3,s['qi']+","min(3 if mode=='clock' else 5,s['qi']+")
swap("   if i==11:\n    if k=='F10'", """   if i==5 and mode=='fist':
    if k=='F06':return s['qi']>=1 and raid
    if k=='F11':return s['debt']>0 and s['qi']>=1
    if k=='F13':return s['qi']<=3 and a.hp>=.48*life and not s['debt']
    if k=='F21':return s['qi']>=2
    if k=='F29':return s['capital']>0 and s['paidUntil']>t
   if i==11:
    if k=='F10'""")
swap("  if i==5:\n   if k=='F13'", """  if i==5:
   if mode=='fist':
    if k=='F06':s['qi']-=1
    if k=='F21':s['qi']-=2
    if k=='F13':s['capital']=.08*life;s['paidUntil']=t+8
    if k=='F29':s['field']=t+6;s['balance']=x;tag='u'
    if k=='F11':
     used=min(3,s['qi'],math.ceil(s['debt']/x));s['qi']-=used;x*=used
   if k=='F13'""")
swap("m=min(1 if mode!='core' and s['debt']>0 else 2,s['qi']);", """m=min(2,max(0,s['qi']-int(s['debt']>0))) if mode=='fist' else min(1 if s['debt']>0 else 2,s['qi']);""")
swap("      real=hit(a,w,v)", """      before=w.hp
      if mode=='fist' and i==5 and k=='F10' and w!=z:v=.7*x
      real=hit(a,w,v)
      if mode=='fist' and i==5 and k=='F15':heal(a,min(.4*x,.3*(before-w.hp)))""")
swap("  status(a,z,k,realn,x)", """  if mode=='fist' and i==5 and realn and min(s['field'],s['paidUntil'])>t and k in ('E','F01','F07','F10','F15','F19','F27'):
   n=min(s['capital'],s['balance'],kit['F29'][1]/4,a.mx-a.hp)
   heal(a,n);s['capital']-=n;s['balance']-=n
  status(a,z,k,realn,x)""")
swap("   if delay:put(t+2,'debt',z,a,delay)", """   if delay:
    if mode=='fist':
     for d in (1,2,3):
      token=('bill',seq);z.state[token]=delay/3;put(t+d,'bill',z,a,token)
    else:put(t+2,'debt',z,a,delay)""")
swap("  if what=='debt':", """  if what=='bill':
   _,src,token=args
   n=s.pop(token,0)
   if not n:continue
   if s.pop('defer',0)>t:s[token]=n;put(t+1,'bill',a,src,token);continue
   s['debt']=max(0,s['debt']-n);a.hp=max(0,a.hp-n)
   if a.hp>0:emit(a,'debt',src)
   continue
  if what=='debt':""")
swap("   if k=='F11':s['debt']=max(0,s['debt']-x);tag='u'", """   if k=='F11':
    if mode=='fist':
     rem=x
     for due,num,ev,args0 in sorted(q):
      if ev!='bill' or args0[0]!=a:continue
      tok=args0[2];y=min(rem,s[tok]);s[tok]-=y;rem-=y
      if rem<=0:break
    s['debt']=max(0,s['debt']-x);tag='u'""")
exec(src)
out=[]
for h in range(3):
 for m in ('clock','qi','fist'):
  wins=[0]*12;team=[0]*12;boss=[0]*12;duel=[0]*12
  for i,j in itertools.combinations(range(12),2):
   for n in range(8):
    seed=931000+h*10000+i*500+j*10+n
    for side in [(i,j),(j,i)]:
     r=play(side,h,seed,m);wins[side[0]]+=r[6];wins[side[1]]+=1-r[6]
     if i==0:duel[j]+=r[6] if side[0]==j else 1-r[6]
  for n in range(48):
   seed=950000+1000*h+n;perm=random.Random(seed).sample(range(12),12)
   for side in (perm,perm[6:]+perm[:6]):
    a=play(side,h,seed,m)[6];b=play(side[:6],h,seed,m,3*h+n%3)[6]
    for i in side[:6]:team[i]+=a;boss[i]+=b
  assert sum(wins)==1056
  for i in range(12):out.append([m,h,names[i],wins[i],team[i],boss[i],duel[i] if i else ''])
  print(h,m,wins,team,boss,flush=True)
write('nhip','mode age school duel176 team48 boss48 vsSword16',out)
~~~

## focus9.py

~~~python
from pathlib import Path
s=Path('time9.py').read_text().split('\nexec(src)\nout=[]')[0]
exec(s)
swap('   if i==5 and mode==',"""   if i in focus:
    if i==5:
     if k in ('F03','F06'):return False
     if k=='F13':return False
     if k=='F07' and s['qi']<2:return False
    if i==7:
     ill=any(w.state['poison']>t for w in team)
     if k in ('F03','F27'):return False
     if k=='F05':return s['poison']>t
     if k=='F13':return ill
     if k=='F15':return False
     if k=='F29':return ill and s['dose']>0
     if k=='F11':return s['mark',z.i]>t
     if k in ('F07','F10') and s['host']!=z.i:return False
    if i==10:
     if k in ('F03','F06','F08','F15','F21'):return False
     if k=='F05' and friend.hp>.35*life:return False
     if k=='F11':return s['eye']>=2 and z.state['dash']>t
     if k=='F27':return s['eye']==3
     if k=='F29':return s['eye']==3 and friend.hp<.65*life
     if k=='F19':return s['eye']>=1 and friend.hp<.8*life
   if i==5 and mode==""")
swap("   return bias+roll()", """   if i in focus:
    if i==5 and k in ('F07','F10','F15','F19'):bias+=2
    if i==7 and k in ('F01','F08','F11','F19','F20'):bias+=2
    if i==10 and k in ('F01','F07','F10'):bias+=2
   return bias+roll()""")
swap("  if i==7 and k=='F01' and s['bonus',z.i]", """  if 7 in focus and i==7 and k=='F11' and realn:s['mark',z.i]=0
  if i==7 and k=='F01' and s['bonus',z.i]""")
exec(src)
out=[]
for h in range(3):
 for focus in [(),(5,7,10)]:
  win=[0]*12;sw=[0]*12;bs=[];groups=[0]*12
  for i,j in itertools.combinations(range(12),2):
   for n in range(4):
    seed=1011000+h*10000+i*500+j*10+n
    for side in [(i,j),(j,i)]:
     r=play(side,h,seed,'fist');win[side[0]]+=r[6];win[side[1]]+=1-r[6]
  for n in range(48):
   seed=1050000+1000*h+n;perm=random.Random(seed).sample(range(12),12)
   for side in (perm,perm[6:]+perm[:6]):
    a=play(side,h,seed,'fist')[6];b=play(side[:6],h,seed,'fist',3*h+n%3)
    bs.append(b)
    for i in side[:6]:groups[i]+=a
  assert sum(win)==528
  for i in range(12):
   members=[r for r in bs if str(i) in r[4].split('-')]
   out.append(['focus' if focus else 'control',h,names[i],win[i],groups[i],sum(r[6] for r in members),round(st.median(r[5] for r in members),2)])
  print(h,focus,win,groups,sum(r[6] for r in bs),st.median(r[5] for r in bs),flush=True)
write('chon-chieu','mode age school duel88 team48 boss48 seconds',out)
~~~
