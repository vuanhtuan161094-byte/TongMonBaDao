# TSS07 · Tái lập ngoại tuyến

Trong thư mục tạm, sao chép [bo-chieu.csv](bo-chieu.csv) và godot/data/combat/pve_ranked_actions_v1.json từ def418ad. Lưu khối Python đầu thành study.py. Dùng Python 3.12, lệnh sau ghi đè năm CSV kết quả trong thư mục tạm.

    python study.py pve_ranked_actions_v1.json 80

age 0/1/2 là Nhân/Tiên/Thần. boss −1 là 6v6, 0–8 theo bảng kết quả. team liệt kê chỉ số phái 0–11 theo thứ tự bo-chieu.csv. Khôi phục đối thủ từ seed bằng mã dưới. base tắt phối hợp, full bật, test bật và thay X thử riêng cho 6v6. hp và foe là tỷ phần máu. phase bằng 1 trong 6v6. X và C là % công và giây ở cấp 100. P dùng follow và pay riêng.

```python
import csv,random,heapq,json,sys,itertools,statistics as st
from collections import Counter,defaultdict
from types import SimpleNamespace as S
D=list(csv.reader(open('bo-chieu.csv',encoding='utf8')))[1:]
B=[p for p in json.load(open(sys.argv[1]))['profiles'].values() if p['kind']=='named_boss']
assert len(B)==9 and len(D)==348 and sum(len(p['actions']) for p in B)==38
names=[r[1] for r in D[::29]]
F={};P=defaultdict(list)
for h in range(3):
 for row in D:
  i,n,k,_,rank,tag,source,gift=row[:8];i=int(i)
  if int(rank)>10*(1+h):continue
  if k.startswith('P'):P[i,h,source].append((k,tag,gift))
  else:F.setdefault((i,h),{})[k]=(tag,*map(float,row[8+2*h:10+2*h]))
C=Counter();BC=Counter();R=Counter();L=Counter()
def write(file,header,rows):
 with open(file+'.csv','w',encoding='utf8') as f:
  w=csv.writer(f,lineterminator='\n');w.writerow(header.split());w.writerows(rows)
def play(order,h,seed,mode,b=-1):
 rng=random.Random(seed);roll=rng.random
 plus=mode!='base';raid=b!=-1;zone='boss' if raid else 'team'
 record=mode=='full'
 scale=(1,1.32,1.75)[h];life=6900*scale
 if raid:profile=B[b]
 teams=[[],[]];units={};signals=[{},{}];q=[];seq=0;phase=1
 def put(t,what,*a):
  nonlocal seq
  seq+=1;heapq.heappush(q,(round(t,5),seq,what,a))
 def unit(i,j,pos,maxhp):
  a=S(i=i,j=j,p=pos,hp=maxhp,mx=maxhp,shield=0,end=0,cd=Counter(),state=Counter(),turn=0,hold=0,stun=0,slow=0,mark=0,amp=1,loss=0,blocked=0,ready=0,focus=None,last=None,used=Counter())
  units[i]=a;teams[j].append(a);put(.25+roll()*.45,'turn',a);return a
 for j,i in enumerate(order):unit(i,j//6,j%6,life)
 boss=unit(12,1,1,LIFE[b]*scale) if raid else None
 pending=None
 def live(j):return [z for z in teams[j] if z.hp>0]
 def cnt(i,k):
  if record:C[zone,i,k]+=1
 def event(k,num=1):
  if record:R[zone,k]+=num
 def guard(a,v,d=2):
  if a.hp>0 and (a.end<=t or a.shield<v):a.shield=v;a.end=t+d
 def heal(a,v):
  if a.hp>0:a.hp=min(a.mx,a.hp+v*(1-a.state['loss'] if a.loss>t else 1))
 def crack(z):
  if pending and pending.need and t<pending.first and not pending.down:
   pending.score+=z
   if pending.score>=pending.need:
    pending.down=True
    if record:BC[pending.spec['id'],'break']+=1
 def hit(a,z,v,direct=True,el='',pierce=0):
  if z.hp<=0 or v<=0:return 0
  if direct and z.i==0 and z.stun<=t:
   event('incoming');p=roll()
   if p<(.2,.25,.30)[h]:
    cnt(0,'P09');event('evade')
    if p<(.05,.07,.1)[h] and a.hp>0 and z.ready<=t and z.state['until']<=t:
     z.focus=a;z.state['until']=t+4+h;z.state['when']=t;z.ready=t+6-h;event('grant')
    return 0
  if z.end<=t:z.shield=0
  v*= (1-.17*(1-pierce))*(z.amp if z.mark>t else 1)
  if z.blocked>t and direct:
   saved=min(z.state['limit'],v*(.45,.55,.65)[h]);v-=saved;z.state['limit']-=saved
  if el=='earth':z.shield=max(0,z.shield-v*.25)
  n=min(v,z.shield);z.shield-=n;v-=n
  hp=min(z.hp,v);z.hp-=hp
  if el=='wood':heal(a,hp*.15)
  if el=='water' and z!=boss:z.slow=max(z.slow,t+.7);z.state['slow']=.20
  return hp+n
 def select(en,a):
  return min(en,key=lambda z:(abs(z.p%3-a.p%3),z.p//3,z.hp))
 def area(en,z,kind):
  if kind in ('a','t'):return [v for v in en if abs(v.p%3-z.p%3)+abs(v.p//3-z.p//3)<=1]
  if kind=='l':return [v for v in en if v.p%3==z.p%3]
  return [z]
 def motif(a,i,k,z,friend):
  if not plus:return
  sig=signals[a.j]
  for key,tag,reward in P[i,h,k]:
   if reward=='native':continue
   if tag not in sig or a.cd[key]>t:continue
   donor,start=sig[tag]
   if donor==a or donor.hp<=0 or not start<t<=start+4:continue
   if reward=='k' and z.hp<=0:continue
   if reward=='h' and friend.hp>=friend.mx:continue
   del sig[tag];cnt(i,key);a.cd[key]=t+8
   if record:L[zone,donor.i,i,key]+=1
   if reward=='v':a.state['pace']=1
   if reward=='g':guard(donor,86*scale)
   if reward=='h':heal(friend,78*scale)
   if reward=='k':hit(a,z,65*scale,False)
   if reward=='b':
    if raid:crack(10)
    else:z.slow=max(z.slow,t+.9);z.state['slow']=.18
   break
 while q and live(0) and live(1):
  t,_,what,args=heapq.heappop(q)
  if t>120:t=120;break
  assert seq<50000
  a=args[0];i=a.i;s=a.state;en=live(1-a.j)
  if what=='tick':
   _,z,v,direct,el=args
   if z.hp>0:hit(a,z,v,direct,el)
   continue
  if a.hp<=0:continue
  if what=='pet':
   _,w,v,key=args
   if s['pet' if key=='F01' else 'sword']>t:hit(a,w if w.hp>0 else select(en,a),v)
   continue
  if what=='box':
   _,z,v,idx=args
   if z.hp<=0:
    if h!=2:continue
    z=select(en,a)
   el=rng.choice(['metal','wood','water','fire','earth']);event('blade');event(el)
   if roll()<.5:put(t+.24,'box',a,z,v*.72,idx+1)
   if idx==1:event('box')
   if hit(a,z,v*(.7 if el=='fire' else 1),True,el,.15 if el=='metal' else 0) and el=='fire':put(t+.6,'tick',a,z,v*.3,False,'')
   continue
  if what=='pillar':
   _,z,v,m=args;event('post'+str(m))
   if m<3:continue
   targets=area(en,z,'a')
   if not targets:continue
   split=m==4 and roll()<.25
   if split:event('lid')
   first=min(targets,key=lambda w:(abs(w.p-z.p),w.p))
   for w in targets:
    landed=hit(a,w,v*(.5 if m==3 else .65 if split else 1))
    if landed and w==first and m==4 and w!=boss and w.hold<=t:w.hold=t+.8
    if split:put(t+.45,'tick',a,w,v*.35,True,'')
   continue
  if what=='packet':
   _,cast,index=args
   if cast.down:continue
   d=cast.spec;fx=d['effect'];amt=d['amount'];shape=d['shape'];duration=d['duration']
   if record and not index:BC[d['id'],'release']+=1
   if fx=='shield':guard(a,amt*a.mx,duration);continue
   if fx=='heal_self':heal(a,amt*a.mx);continue
   if fx=='cleanse':a.mark=a.slow=0;continue
   if fx=='attack_buff':s['buff']=t+duration;s['power']=amt;continue
   z=cast.z
   if d.get('centers')=='distinct' and index:z=en[(index+1)%len(en)]
   group=area(en,z,{'line':'l','circle':'a','cone':'a','self_circle':'a'}.get(shape,'x'))
   v=POWER[b]*scale*d['ratio']/len(d['offsets'])*(1+(s['power'] if s['buff']>t else 0))
   for w in group:
    if not hit(a,w,v,True,'',amt if fx=='pen' else 0) or w.hp<=0 or roll()>=d['chance']:continue
    if fx=='mark':w.mark=t+duration;w.amp=1+amt
    if fx=='stun':w.stun=t+duration
    if fx=='root':w.state['root']=t+duration
    if fx=='push':w.state['delay']=.25
    if fx=='heal_loss':w.loss=t+duration;w.state['loss']=amt
    if fx=='slow':w.slow=t+duration;w.state['slow']=amt
    if fx in ('burn','poison'):
     for m in range(int(duration)):put(t+1+m,'tick',a,w,POWER[b]*scale*amt,False,'')
   continue
  if 9 in units and units[9].j!=a.j and units[9].state['seal']>t:
   contract=units[9].state;contract['debit']=min(3,contract['debit']+1)
  if i==12:
   phase=max(phase,1+sum(a.hp<=a.mx*q0 for q0 in profile['phase_thresholds']))
   pool=[d for d in profile['actions'].values() if d['min_phase']<=phase and a.cd[d['id']]<=t]
   if pool:d=max(pool,key=lambda d:(d['min_phase'],t-a.cd[d['id']],d['ratio']))
   else:d=dict(profile['basic'],id=profile['id']+'.E',effect='none',duration=0,amount=0,shape='single',offsets=[0],chance=1,cooldown=profile['basic']['interval'])
   if record:BC[d['id'],'cast']+=1
   z=rng.choice(en);first=t+d['windup']
   pending=S(z=z,spec=d,first=first,need=d.get('break_points',0),down=False,score=0)
   for m,dt in enumerate(d['offsets']):put(first+dt,'packet',a,pending,m)
   a.cd[d['id']]=first+d['cooldown']
   put(max(first+max(d['offsets'])+d['recovery'],t+(0 if pool else d['interval'])),'turn',a);continue
  if a.stun>t+.00001:put(a.stun,'turn',a);continue
  z=select(en,a);team=live(a.j);friend=min(team,key=lambda w:w.hp/w.mx);kit=F[i,h]
  def valid(k):
   if a.cd[k]>t+.00001 or (k!='E' and a.hold>t):return False
   if kit[k][0]=='m' and s['root']>t:return False
   if i==11:
    if k=='F29':return s['tower']>t and a.hp>.3*life
    if k in ('F11','F20'):return s['sword']>t
    if k=='F15':return s['tower']>t
    if k in ('F07','F21'):return s['pet']>t
   if i==8 and k=='F11':return s['pole']>=2
   if i==8 and k=='F20':return s['pole']>0
   if i==8 and k=='F15':return s['ban']>t
   if i==9 and k=='F20':return s['seal']>t and t-s['sign']>=3
   if i==9 and k in ('F07','F10'):return s['debit']>0
   if i==7 and k in ('F07','F10','F27'):return s['gu']>t and (k=='F27' or t>=s['born']+2)
   if i==8 and k in ('F03','F07','F10','F27','F29'):return s['paper']>=(2 if k=='F29' else 1)
   if i==10 and k in ('F10','F07','F03','F05'):return s['eye']>=(3 if k=='F10' else 1 if k in ('F03','F05') else 2)
   if i==9 and k in ('F15','F29','F06'):return s['contract']>t
   return True
  opts=[k for k in kit if k!='E' and valid(k)]
  breaking=raid and pending and pending.need and not pending.down and pending.first>t
  def score(k):
   tag=kit[k][0]
   return roll()*1.5-min(3,a.used[k])*.6+1.6*(breaking and tag=='b')+.7*(friend.hp<.6*life and tag=='h')+.75*((i,k) in starters)+.65*(k in ('F10','F20','F29'))
  k=max(opts,key=score) if opts and (a.turn%3!=0 or breaking) else 'E'
  if k=='E' and a.cd[k]>t+.00001:put(a.cd[k],'turn',a);continue
  tag,x,cd=kit[k];a.used[k]+=1;cnt(i,k);a.turn+=1
  if mode=='test' and i!=0:x*=fit[h][i]
  if i==0 and k=='E':cd=max(.25,cd/(1+s['haste']))
  a.cd[k]=t+cd
  wait=cd if k=='E' else 1.4 if k in ('F10','F20','F29') else .94
  if i==0 and k=='F01':wait=(.5,1,1.5)[h]
  wait+=s.pop('delay',0)
  if a.slow>t:wait*=1+s['slow']
  if s.pop('pace',0):wait=max(.25,wait-.12)
  put(t+wait,'turn',a)
  if i==7 and k=='F01':s['born']=t;s['gu']=t+9
  if i==7 and k=='F10':s['gu']=0
  if i==8:
   if k=='F13':s['ban']=t+9
   if k=='F15':s['ban']=0
   if k=='F08':s['pole']=min(3,s['pole']+1)
   if k in ('F11','F20'):s['pole']=0
   if k=='F01':s['paper']=min(3,s['paper']+1)
   if k in ('F03','F07','F29'):s['paper']-=1+(k=='F29')
   if k=='F10':x*=s['paper'];s['paper']=0
  if i==10:
   if k in ('F01','F13'):s['eye']=min(3,s['eye']+1)
   if k=='F05':s['eye']-=1
   if k=='F10':s['eye']=0
  if i==9:
   if k=='F01':s['seal']=t+13;s['sign']=t;s['debit']=0
   if k=='F20':s['seal']=0;s['debit']=0
   if k=='F07':s['debit']-=1
   if k=='F10':x*=s['debit'];s['debit']=0
   if k=='F13':s['contract']=t+12
   if k=='F29':s['contract']=0
  if i==11:
   if k=='F13':s['tower']=t+12
   if k=='F01':s['pet']=t+12
   if k=='F08':s['sword']=t+12
   if k=='F20':s['sword']=0;s['merge']=3;s['force']=x;s['merged']=t+5
   if k=='E' and s['merge'] and s['merged']>t:x+=s['force'];s['merge']-=1
  if i==6 and k in ('E','F13','F15','F27'):s['heat']=min(3,s['heat']+1)
  if i==0 and k=='F07':s['flame']=t+4+h
  if i==0 and k=='F05':a.blocked=t+2+h;a.state['limit']=scale*300
  if i==0 and k=='E':
   cnt(i,'P04');s['haste']=min((.12,.20,.32)[h],s['haste']+(.03,.05,.08)[h])
   origin=x
   if s['flame']>t:x*=1.2+.1*h
   if a.focus is z and s['when']<t<s['until']:
    x+=origin*(.5+.25*h);s['until']=0;event('spend')
  paid=tag in ('u','m','g','h','t') or (i,k) in ((0,'F19'),(6,'F29'),(10,'F20'),(11,'F29'))
  if tag=='g' and not (i==0 and k=='F05'):guard(friend if k in ('F13','F19','F27','F29') else a,x or 90*scale,3)
  if tag=='h':heal(friend if i not in (2,5) else a,x*(1.5 if k=='F29' else 1))
  if tag=='m':s['pace']=1
  if tag=='u' and (i,k) not in [(0,'F07'),(11,'F20')]:s['align']=t+3
  if tag in ('x','a','d','l','b','t','m') and x:
   if s['align']>t:x*=1.06;s['align']=0
   if i==0 and k=='F19':put(t+.35,'box',a,z,x,1)
   elif i==10 and k=='F20':
    m=4 if raid else 4-sum(roll()<.11 for _ in range(len(en)))
    put(t+1.2,'pillar',a,z,x,m)
   else:
    rays=area(en,z,tag)
    if i==6 and k=='F29':
     split=s['heat']==3 and roll()<.3;x*=1+.08*s['heat'];s['heat']=0;event('finger');event('finger2',int(split))
     for w in rays:
      v=x*(1.5 if w==z else .75)
      put(t+.9,'tick',a,w,v*(.7 if split else 1),True,'')
      if split:put(t+1.45,'tick',a,w,v*.3,True,'')
    elif i==11 and k=='F29':
     back=s['pet']>t and roll()<.30;event('car');event('return',int(back))
     for w in rays:
      put(t+.8,'tick',a,w,x*(.65 if back else 1),True,'')
      if back:put(t+2.1,'tick',a,w,x*.35,True,'')
    else:
     count=mult.get((i,k),1);v=x
     if i==0 and k=='F15':count=3+h
     if i==0 and k=='F27':v=x*3+420
     if i==0 and k=='F01':
      for w in area(en,z,'l'):
       for n,r in enumerate(((1,),(.25,.30,.45),(.12,.15,.18,.20,.35))[h]):put(t+.2+n*.25,'tick',a,w,x*r,True,'')
      paid=True;rays=[]
     if i==0 and k=='F10':
      for w in rays:hit(a,w,x*(.3+.7/len(rays)))
      paid=True;rays=[]
     if i==3 and k=='F20' and raid:
      for n,r in enumerate((.4,.3,.3)):put(t+.36*n,'tick',a,z,3*x*r,True,'')
      paid=True;rays=[]
     if tag=='d':count=3;v=x/3 if (i,k) not in [(7,'F19'),(4,'F21')] else x
     for w in rays:
      if i==0 and k=='F27' and w!=z:continue
      if i==0 and k=='E':
       key=('holes',w.i);p=roll()
       s[key]+=int(p<(.35,.45,.55)[h])+int(p<(.05,.08,.12)[h])
       if s[key]>=3:v+=(80,140,220)[h];s[key]=0;cnt(i,'P02')
       if s['flame']>t and a.cd['P07']<=t:
        a.cd['P07']=t+4;cnt(i,'P07')
        for n in range(3+h):put(t+1+n,'tick',a,w,(120,180,260)[h]/(3+h),False,'')
      if (i,k) in [(11,'F01'),(11,'F08')]:
       for n in range(1,count+1):put(t+spacing[i,k]*n,'pet',a,w,v,k)
       paid=True;continue
      real=hit(a,w,v);paid=paid or bool(real)
      if real and raid and tag in ('b','t'):crack(35 if tag=='b' else 10)
      if real and tag=='t' and not raid:w.slow=t+.9;w.state['slow']=.2
      if not real and tag=='d':continue
      for m in range(1,count):put(t+(1 if tag=='d' else spacing.get((i,k),.2))*m,'tick',a,w,v,tag!='d','')
  if not paid:continue
  motif(a,i,k,z,friend)
  signals[a.j][tag]=(a,t)
 hp=[sum(a.hp/a.mx for a in team)/len(team) for team in teams]
 return [mode,h,seed,b,'-'.join(map(str,order[:6])),round(t,3),int(not hp[1]) if raid else (1 if hp[0]>hp[1] else 0 if hp[0]<hp[1] else .5),round(hp[0],5),round(hp[1],5),phase]
starters={(11,'F13'),(11,'F01'),(11,'F08'),(7,'F01'),(8,'F01'),(9,'F13'),(10,'F01')}
mult={(1,'F10'):9,(1,'F27'):2,(2,'F01'):2,(2,'F10'):12,(2,'F19'):2,(2,'F20'):3,(3,'F21'):2,(4,'F15'):2,(4,'F20'):3,(4,'F27'):2,(4,'F29'):4,(5,'F19'):3,(11,'F01'):5,(11,'F08'):4,(0,'F29'):2}
spacing={(1,'F10'):.16,(2,'F10'):.12,(11,'F01'):1.4,(11,'F08'):1.6,(4,'F29'):.45}
LIFE=[32500,42700,38100,48000,48000,53500,41600,36300,43900];POWER=[770,900,825,960,960,1000,850,825,870]
fit=[[1.0, 1.103, 1.728, 1.265, 1.342, 1.327, 1.114, 1.592, 1.142, 1.599, 1.303, 1.771], [1.0, 1.768, 2.2, 1.942, 1.873, 2.2, 1.533, 2.2, 1.984, 2.2, 2.2, 2.2], [1.0, 1.624, 2.054, 1.862, 1.634, 1.844, 1.415, 2.2, 2.2, 1.858, 2.2, 2.2]]
N=int(sys.argv[2]);cases=[]
for h in range(3):
 for n in range(N):
  seed=721000+h*1000+n
  o=random.Random(seed).sample(range(12),12)
  for order in (o,o[6:]+o[:6]):
   for mode in ('base','full','test'):
    cases.append(play(order,h,seed,mode))
    if mode=='test':continue
    for b in range(3*h,3*h+3):cases.append(play(order[:6],h,seed,mode,b))
write('tran-dau','mode age seed boss team seconds win hp foe phase',cases)
write('do-phu','school key name team boss',[[r[1],r[2],r[3],*[C[m,int(r[0]),r[2]] for m in ('team','boss')]] for r in D])
write('boss','boss id name cast break release',[[p['name'],d['id'],d['name'],*[BC[d['id'],m] for m in ('cast','break','release')]] for p in B for d in [dict(id=p['id']+'.E',name='E'),*p['actions'].values()]])
write('thong-ke','mode key count',[[*k,v] for k,v in sorted(R.items())])
write('lien-phai','mode from to key count',[[z,names[i],names[j],key,v] for (z,i,j,key),v in sorted(L.items())])
for b in range(-1,9):
 sub=[r for r in cases if r[3]==b and r[0]=='full']
 print(b,len(sub),round(st.mean(r[5] for r in sub),1),round(st.mean(r[6] for r in sub),2),round(st.mean(r[8] for r in sub),2))
print([r[1]+r[2] for r in D if not sum(C[m,int(r[0]),r[2]] for m in ('team','boss'))])
print(R)
```

## Tìm lại hệ số thử

Lưu khối hai thành train.py cạnh study.py và chạy với cùng đường dẫn JSON. Sáu vòng, mỗi vòng 56 cặp đổi bên mỗi bậc từ 700000 + 1000 × bậc, độc lập tập đo 721000. Cận 0,8–2,2 chỉ là khoảng dò trong phòng thử. So dòng cuối với biến fit. Đọc [giới hạn](README.md) trước khi diễn giải.

```python
exec(open('study.py').read().split("N=int(sys.argv")[0])
import math
for h in range(3):
 fit[h]=[1]*12
 for run in range(6):
  scores=[0]*12
  for n in range(56):
   seed=700000+h*1000+n
   o=random.Random(seed).sample(range(12),12)
   for order in (o,o[6:]+o[:6]):
    row=play(order,h,seed,'test')
    for i in order[:6]:scores[i]+=row[6]
  v=[n/56 for n in scores]
  fit[h]=[round(min(2.2,max(.8,c*math.exp((v[0]-v[i])*(.53 if run<3 else .3)))),3) for i,c in enumerate(fit[h])]
  print(h,run,[round(s,2) for s in v],fit[h],flush=True)
print(fit)
```
