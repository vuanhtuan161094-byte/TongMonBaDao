# TSS08 · Tái lập ở thư mục tạm

Dùng Python 3.12. Lấy [bảng E/F](../myth/bo-chieu.csv), [bảng P](noi-tai.csv) và godot/data/combat/pve_ranked_actions_v1.json tại a3aed031, đặt bên cạnh hai khối mã dưới. Tên tệp lần lượt là bo-chieu.csv, noi-tai.csv, boss.json. Mỗi lần chạy ghi lại CSV đầu ra ở thư mục làm việc. Không kết nối game.

    python sim8.py boss.json 48 823000 off core tuned
    python ablate8.py boss.json

## sim8.py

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
rules=list(csv.reader(open('noi-tai.csv',encoding='utf8')))[1:]
index8=defaultdict(list);mon=Counter();total=Counter();pair=Counter()
for row in rules:
 i,n,k,name,r,start,end,sec,kind,cond,*nums=row
 if kind=='native':continue
 for h in range(3):
  if int(r)<=10*(1+h):
   for e in {start,end}-{'-'}:index8[int(i),h,e].append((k,start,end,float(sec),kind,cond,*map(float,nums[2*h:2*h+2])))
def gate(mem,rule,t,e,tid,flags):
 k,start,end,sec,kind,cond,x,cool=rule
 if t<mem.get(k,0):return False
 need=int(cond[-1]) if cond in ('same2','same3','same4') else 2
 key=('watch',k)
 old=[a for a in mem.get(key,[]) if t-a[0]<=sec+1e-8 and (not (cond.startswith('same') or cond in ('pierced','alone2')) or tid==a[1])]
 ok=start=='-' or len(old)>=need-1
 if cond=='distinct':ok=ok and old[-1][1]!=tid
 elif cond=='alone2':ok=ok and t-old[0][0]>=2
 elif cond and not cond.startswith('same'):ok=ok and cond in flags
 if e==end and ok:
  mem[k]=t+cool;mem[key]=[];return True
 if e==start or (e==end and need>2 and old):
  if cond=='pierced' and 'many' not in flags:return False
  mem[key]=(old+[(t,tid)])[-(need-1):]
 return False
def probes():
 out=[]
 for i,n,k,name,r,start,end,sec,kind,cond,*nums in rules:
  if kind=='native':continue
  rule=next(q for q in index8[int(i),2,end] if q[0]==k)
  def run(case):
   m={};t=1.;count=0
   flags={cond,'many'}
   if case=='wrong':flags=set()
   for j in range(int(cond[-1])-1 if cond in ('same3','same4') else int(start!='-')):
    if case!='missing':gate(m,rule,t,start,0,flags)
    t+=.01
   t=1+float(sec)+(0.01 if case=='late' else 0) if start!='-' else 1.
   dst=1 if cond=='distinct' else 0
   if case=='wrong' and (cond.startswith('same') or cond in ('distinct','alone2')):dst=1-dst
   if case=='cool':m[k]=t+.1
   return gate(m,rule,t,end,dst,flags)
  tests=['yes']+(['missing','late'] if start!='-' else [])+(['wrong'] if cond else [])+(['cool'] if rule[-1] else [])
  for case in tests:
   actual=run(case);assert actual==(case=='yes'),(n,k,case)
   out.append((n,k,case,int(actual)))
 write('bien','phai id case proc',out)
probes()

def play(order,h,seed,mode,b=-1):
 rng=random.Random(seed);roll=rng.random
 raid=b!=-1;zone='boss' if raid else 'team'
 record=mode=='tuned'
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
  total[mode,zone,h,i,k]+=1
 def event(k,num=1):
  if record:R[zone,k]+=num
 def guard(a,v,d=2):
  if a.hp>0 and (a.end<=t or a.shield<v):a.shield=v;a.end=t+d
 def heal(a,v):
  if a.hp>0:
   prev=a.hp;a.hp=min(a.mx,a.hp+v*(1-a.state['loss'] if a.loss>t else 1))
   if a.i<12:pair[mode,zone,h,a.i,'received']+=a.hp-prev
 def crack(z):
  if pending and pending.need and t<pending.first and not pending.down:
   pending.score+=z
   if pending.score>=pending.need:
    pending.down=True
    if record:BC[pending.spec['id'],'break']+=1
 def hit(a,z,v,direct=True,el='',pierce=0):
  if z.hp<=0 or v<=0:return 0
  if direct:z.state['targeted']=t+1.5
  if direct and z.i==0 and z.stun<=t and mode!='off':
   event('incoming');p=roll()
   if p<(.2,.25,.30)[h]:
    cnt(0,'P09');event('evade');emit(z,'dodge',a)
    if p<(.05,.07,.1)[h] and a.hp>0 and z.ready<=t and z.state['until']<=t:
     z.focus=a;z.state['until']=t+4+h;z.state['when']=t;z.ready=t+6-h;event('grant')
    return 0
  if z.end<=t:z.shield=0
  v*= (1-.17*(1-pierce))*(z.amp if z.mark>t else 1)
  if z.blocked>t and direct:
   saved=min(z.state['limit'],v*(.45,.55,.65)[h]);v-=saved;z.state['limit']-=saved
  if el=='earth':z.shield=max(0,z.shield-v*.25)
  if direct and z.state['brace']>t:v*=.8;z.state['brace']=0
  n=min(v,z.shield);z.shield-=n;v-=n
  if direct and n>0:
   broken=z.shield==0
   emit(z,'block',a,{'heavy'} if n>=10 else set(),n)
   if broken:emit(z,'shatter',a,({'closed'} if z.state['eye']>=3 else set())|({'energy2'} if z.state['qi']>=2 else set()),n)
  if direct and v>0 and 9 in units and units[9].j==z.j and z.i!=9:
   u=units[9];ss=u.state
   if u.hp>0 and ss['link']==z.i and min(ss['contract'],ss['share'])>t and ss['pool']>0:
    w=min(v*.25,ss['pool'],max(0,u.hp-.3*life));v-=w;ss['pool']-=w;u.hp-=w
    if w:emit(u,'split',a,{'weak'} if u.hp<life*.5 else set())
    if u.hp<=.3*life:emit(u,'floor',a);ss['share']=0
  if direct and v>0 and z.i==5 and z.state['loan']>t:
   delay=min(z.state['cap'],.35*v);v-=delay;z.state['debt']+=delay;z.state['cap']-=delay
   if delay:put(t+2,'debt',z,a,delay)
  prev=z.hp
  if z.hp<=v and direct and z.i==0 and z.state['copy']>t:
   emit(z,'lethal',a,{'copy'})
   if z.state.pop('save',0):v=z.hp-1
  hp=min(z.hp,v);z.hp-=hp
  if direct and hp and z.hp>0:
   if z.hp<.3*z.mx<=prev:emit(z,'low',a)
   emit(z,'hurt',a,({'owing'} if z.state['debt']>0 else set())|({'debuff'} if z.slow>t else set()))
  if a.i<12:pair[mode,zone,h,a.i,'hp']+=hp;pair[mode,zone,h,a.i,'absorbed']+=n
  if el=='wood':heal(a,hp*.15)
  if el=='water' and z!=boss:z.slow=max(z.slow,t+.7);z.state['slow']=.20
  return hp+n
 def select(en,a):
  return min(en,key=lambda z:(abs(z.p%3-a.p%3),z.p//3,z.hp))
 def area(en,z,kind):
  if kind in ('a','t'):return [v for v in en if abs(v.p%3-z.p%3)+abs(v.p//3-z.p//3)<=1]
  if kind=='l':return [v for v in en if v.p%3==z.p%3]
  return [z]
 def emit(a,e,z,flags=(),v=0):
  i=a.i
  if i==12 or mode=='off' or not index8.get((i,h,e)) or a.hp<=0:return
  s=a.state
  for rule in index8[i,h,e]:
   key,start,end,sec,kind,cond,x,cool=rule
   if e==end and record:mon[zone,i,key,'try']+=1
   if not gate(s,rule,t,e,z.i,flags):continue
   if record:mon[zone,i,key,'gate']+=1
   friends=[w for w in teams[a.j] if w!=a and w.hp>0]
   friend=min(friends,key=lambda w:w.hp/w.mx) if friends else a
   if kind in ('damage','next','burn','shieldhit','hot','riposte','incubate') and z.hp<=0:continue
   if kind in ('damage','riposte'):hit(a,z,x,False)
   elif kind=='next':s['align']=t+3
   elif kind=='guard':
    if cond=='energy2':s['qi']-=2
    guard(a,x or 80)
   elif kind in ('ally','share'):guard(friend,min(x,v) if kind=='share' else x)
   elif kind=='quick':s['pace']=1
   elif kind=='speedally':friend.state['pace']=1
   elif kind in ('aim','element'):s['align']=t+3
   elif kind=='brace':s['brace']=t+2
   elif kind in ('heal','aid'):
    y=a if kind=='heal' else friend
    if y.hp>=y.mx:continue
    heal(y,x)
   elif kind=='burn':
    for step in (1,2):put(t+step,'tick',a,z,x/2,False,'')
   elif kind=='break':crack(pending.need*x/100)
   elif kind=='clone':
    s['copy']=t+5
    for step in (1,2,3):put(t+step,'copy',a,z,x)
   elif kind=='rescue':s['copy']=0;s['save']=1
   elif kind=='dispel':z.state['buff']=0
   elif kind=='ledger':s['pressure',z.i]=min(200*x,s['pressure',z.i]+v)
   elif kind in ('hot','shieldhit'):
    if kind=='hot':s['heat']-=1
    z.shield=max(0,z.shield-x)
   elif kind=='heat':s['heat']=min(3,s['heat']+1)
   elif kind=='energy':s['qi']=min(3,s['qi']+1)
   elif kind in ('extend','defer'):s[kind]=t+2
   elif kind in ('store','ember'):s['addon']=40 if kind=='ember' else (25*x if i==9 else x);s['addend']=t+3
   elif kind=='fund':s['fund']=40
   elif kind=='reserve':s['fund']=min(x,v)
   elif kind=='eye':s['eyeUntil']=t+1
   elif kind=='paper' and s['dry']>t:s['dry']+=1;put(s['dry'],'timed',a,z,'dry','dry')
   elif kind=='bond':s['contract']+=1
   elif kind=='refill':a.cd['F01']=max(t,a.cd['F01']-1)
   elif kind=='reflect' and z!=boss:z.slow=t+(a.slow-t)/2;z.state['slow']=a.state['slow']
   elif kind=='incubate':s['bonus',z.i]=x
   elif kind=='move':
    choices=live(1-a.j)
    if not choices:continue
    put(t+.6,'tick',a,choices[0],.6*s['residue'],False,'');s['gu']=0
   elif kind in ('second','last'):
    targets=area(live(1-a.j),z,'l')
    if len(targets)<2:continue
    hit(a,targets[1 if kind=='second' else -1],x,False)
   elif kind=='stance':continue
   cnt(i,key)
 def status(a,z,k,real,amount):
  i=a.i;s=a.state
  if i==12 or mode=='off':return
  flags=set()
  if real>=2:flags.add('many')
  if real==1:flags.add('single')
  if a.hp<life*.5:flags.add('weak')
  if a.hp>=life:flags.add('full')
  if a.slow>t:flags.add('debuff')
  if z.shield and z.end>t:flags.add('shield')
  if s['heat']==3 and 'shield' in flags:flags.add('shieldhot')
  if s['tower']>t:flags.add('tower')
  if s['targeted']>t:flags.add('threat')
  if z.state['dash']>t:flags.add('dash')
  if z.state['buff']>t:flags.add('buff')
  if s['energySpent']==t:flags.add('spend')
  if s['debt']>0:flags.add('owing')
  if s['eye']>=3:flags.add('closed')
  if s['eye']>=3 and t-s['closed']>=3:flags.add('closed3')
  if s['pet']>t or s['sword']>t:flags.add('spirit')
  if s['mark',z.i]>t:flags.add('marked')
  if s['host']==z.i and s['gu']>t and t-s['born']<2:flags.add('young')
  if t-s['sample',z.i]>=1 and s['sample',z.i]>0 and t-s['sample',z.i]<3:flags.add('aged')
  if s['ripe']==t:flags.add('mature')
  if s['dose']==2:flags.add('dose')
  if s['paid']==t:flags.add('debit')
  if not s['paper']:flags.add('empty')
  if s['papers']==7:flags.add('three')
  if s['recovered']>=3:flags.add('threeheal')
  if z.state['release'] and 0<=t-z.state['release']<=.3:flags.add('recover')
  if not s['qi'] and t-s['lastTouch']>=2:flags.add('fresh')
  if raid and pending and pending.need and not pending.down and pending.first>t:flags.add('cast')
  if 7 in units and units[7].j==a.j and units[7].state['mist']>t:flags.add('mist')
  if any(w!=a and 0<w.hp<.4*life for w in teams[a.j]):flags.add('hurtally')
  if any(w.hp>0 and w.state['poison']>t for w in teams[a.j]):flags.add('poison')
  if any(w.hp>0 and w.hp<.3*life and w.state['poison']>t for w in teams[a.j]):flags.add('critical')
  if s['pierce',z.i]>t:flags.add('pierced')
  if k=='F08' and real>=2:s['pierce',z.i]=t+4
  if real:
   emit(a,'hit',z,flags);s['lastTouch']=t
   if real>=2:emit(a,'multi',z,flags)
  emit(a,k.removeprefix('F'),z,flags)
  if i==0 and k in ('E','F20') and real:emit(a,'judge',z,flags)
  if z.hp<=0 and real:emit(a,'kill',z,flags)
  if i==7 and k in ('F13','F29') and 'poison' in flags:
   s['dose']=min(2,s['dose']+1)
   for w in sorted((q for q in teams[a.j] if q.state['poison']>t),key=lambda q:q.hp)[:1 if k=='F13' else 2]:w.state['poison']=0
  if i==7 and k=='F29':s['dose']=0
  if i==8 and k=='F20':s['papers']=0
 while q and live(0) and live(1):
  t,_,what,args=heapq.heappop(q)
  if t>120:t=120;break
  assert seq<50000
  a=args[0];i=a.i;s=a.state;en=live(1-a.j)
  if what=='poison' and args[1].state['poison']+1e-6<t:continue
  if what in ('tick','poison'):
   _,z,v,direct,el=args
   if z.hp>0:hit(a,z,v,direct,el)
   continue
  if a.hp<=0:continue
  if what=='timed':
   _,z,key,clock=args
   if abs(s[clock]-t)>.0001:continue
   if key=='dry' and not s['paper']:continue
   if key=='dry' and s['paper']:s['paper']-=1
   if key=='dry' and s['burned']>=s['placed']:continue
   if key=='swordEnd' and s['fired']:emit(a,key,z,{'fired'})
   elif key=='sealEnd':emit(a,key,z,{'idle'} if not s['debit'] else set());s['debit']=0
   elif key=='sample' and z.hp>0:emit(a,key,z)
   elif key=='settle':emit(a,key,z,{'still'} if s['dash']<t-1 else set())
   elif key!='swordEnd':emit(a,key,z)
   continue
  if what=='debt':
   _,src,n=args
   if s.pop('defer',0)>t:put(t+1,'debt',a,src,n);continue
   n=min(n,s['debt']);s['debt']-=n;a.hp=max(0,a.hp-n)
   if n and a.hp>0:emit(a,'debt',src)
   continue
  if what=='copy':
   _,z,v=args
   if s['copy']>t:hit(a,z,v,False)
   continue
  if what=='expire':
   if abs(a.end-t)<1e-5 and a.shield>0:emit(a,'expire',args[1],v=a.shield);a.shield=0
   continue
  if what=='echo':
   _,w,v,direct,key=args
   if w.hp>0 and hit(a,w,v,direct):
    if a.hp>0:emit(a,key,w)
    if w.hp<=0:emit(a,'kill',w)
   continue
  if what=='pet':
   _,w,v,key=args
   if s['pet' if key=='F01' else 'sword']>t:
    w=w if w.hp>0 else select(en,a)
    if key=='F01' and s['pack']>=t and s['extra']>0:v+=s['bite'];s['extra']-=1
    if hit(a,w,v):
     if key=='F08':s['fired']=1
     emit(a,'pet' if key=='F01' else 'sword',w,({'tower'} if s['tower']>t else set())|({'threat'} if s['targeted']>t else set()))
     if w.hp<=0:emit(a,'kill',w)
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
    if fx=='poison':w.state['poison']=t+duration
    if fx in ('burn','poison'):
     for m in range(int(duration)):put(t+1+m,'poison' if fx=='poison' else 'tick',a,w,POWER[b]*scale*amt,False,'')
   continue
  if 9 in units and units[9].hp>0 and units[9].j!=a.j and units[9].state['seal']>t and units[9].state['victim']==a.i:
   contract=units[9].state;contract['debit']=min(3,contract['debit']+1)
  if i==12:
   phase=max(phase,1+sum(a.hp<=a.mx*q0 for q0 in profile['phase_thresholds']))
   pool=[d for d in profile['actions'].values() if d['min_phase']<=phase and a.cd[d['id']]<=t]
   if pool:d=max(pool,key=lambda d:(d['min_phase'],t-a.cd[d['id']],d['ratio']))
   else:d=dict(profile['basic'],id=profile['id']+'.E',effect='none',duration=0,amount=0,shape='single',offsets=[0],chance=1,cooldown=profile['basic']['interval'])
   if record:BC[d['id'],'cast']+=1
   z=rng.choice(en);z.state['targeted']=t+max(1,d['windup']);s['release']=t+d['windup'];first=t+d['windup']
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
    if k=='F10':return s['pet']>t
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
   bias=0
   if mode=='tuned':
    if (i,k) in useful:bias=1.25
    if (i,k)==(10,'F13') and s['eye']<3:bias=1.4
    if i==7 and k=='F13' and any(w.state['poison']>t for w in team):bias=2
    if i==9 and k=='F10' and friend.hp>.90*life:bias=-1.2
   return bias+roll()*1.5-min(3,a.used[k])*.6+1.6*(breaking and tag=='b')+.7*(friend.hp<.6*life and tag=='h')+.75*((i,k) in starters)+.65*(k in ('F10','F20','F29'))
  k=max(opts,key=score) if opts and (a.turn%3!=0 or breaking) else 'E'
  if k=='E' and a.cd[k]>t+.00001:put(a.cd[k],'turn',a);continue
  tag,x,cd=kit[k];a.used[k]+=1;cnt(i,k);a.turn+=1
  realn=0;s['release']=t;z.state['targeted']=t+1.3
  if mode=='tuned':x*=tune.get((i,k),(1,1,1))[h]
  if tag=='m':s['dash']=t+1
  if tag in ('x','a','l','b') and s['addend']>t and (i!=8 or k=='E'):
   x+=s.pop('addon',0);s['addend']=0
  if i==1 and k=='F29':x+=s.pop(('pressure',z.i),0)
  if i==5:
   if k=='F13' and a.hp>=.48*life:a.hp-=.08*life;s['qi']=min(3,s['qi']+2)
   if k=='F07':
    m=min(2,s['qi']);s['qi']-=m;x*=1+.25*m
    if m==2:s['energySpent']=t
   if k=='F08':s['loan']=t+3;s['cap']=x;tag='u'
   if k=='F11':s['debt']=max(0,s['debt']-x);tag='u'
  if i==7:
   if k=='F08':s['mark',z.i]=t+4
   if k=='F01':z.state['poison']=t+3
   if k=='F19':s['mist']=t+3
   if k=='F10' and t-s['born']>=3:s['ripe']=t
  if i==8:
   if k=='F01':s['papers']=int(s['papers'])|1;s['placed']=t
   if k=='F08':s['papers']=int(s['papers'])|2
   if k=='F13':s['papers']=int(s['papers'])|4
   if k=='F07':s['burned']=t
   if k=='F15':s['ban']=0
  if i==9:
   if k=='F07':s['paid']=t
   if k=='F13':s['link']=friend.i;s['pool']=x
   if k=='F15':s['share']=t+4
  if i==10 and k=='F19':x+=s.pop('fund',0)
  if i==11 and k=='F08':s['fired']=0
  if (i,k) in timed:
   key,clock,dt=timed[i,k];s[clock]=t+dt;put(t+dt,'timed',a,z,key,clock)
  if i==0 and k=='E':cd=max(.25,cd/(1+s['haste']))
  a.cd[k]=t+cd
  wait=cd if k=='E' else 1.4 if k in ('F10','F20','F29') else .94
  if i==0 and k=='F01':wait=(.5,1,1.5)[h]
  wait+=s.pop('delay',0)
  if a.slow>t:wait*=1+s['slow']
  if s.pop('pace',0):wait=max(.25,wait-.12)
  put(t+wait,'turn',a)
  if i==7 and k=='F01':s['born']=t;s['gu']=t+9;s['host']=z.i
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
   if k in ('F01','F13'):
    if s['eye']==2:s['closed']=t
    s['eye']=min(3,s['eye']+1)
   if k=='F05':s['eye']-=1
   if k=='F10':s['eye']=0
  if i==9:
   if k=='F01':s['victim']=z.i;s['seal']=t+13;s['sign']=t;s['debit']=0
   if k=='F20':s['seal']=0;s['debit']=0
   if k=='F07':s['debit']-=1
   if k=='F10':x*=s['debit'];s['debit']=0
   if k=='F13':s['contract']=t+12
   if k=='F29':s['contract']=0
  if i==11:
   if k=='F13':s['tower']=t+12
   if k=='F01':s['pet']=t+12
   if k=='F10':s['pack']=t+6;s['extra']=4;s['bite']=x;tag='u'
   if k=='F08':s['sword']=t+12
   if k=='F20':s['sword']=0;s['merge']=3;s['force']=x;s['merged']=t+5
   if k=='E' and s['merge'] and s['merged']>t:x+=s['force'];s['merge']-=1
  if i==6 and k in ('E','F13','F15','F27'):s['heat']=min(3,s['heat']+1)
  if i==0 and k=='F07':s['flame']=t+4+h
  if i==0 and k=='F05':a.blocked=t+2+h;a.state['limit']=scale*300
  if i==0 and k=='E':
   if mode!='off':
    cnt(i,'P04');s['haste']=min((.12,.20,.32)[h],s['haste']+(.03,.05,.08)[h])
   origin=x
   if s['flame']>t:x*=1.2+.1*h
   if a.focus is z and s['when']<t<s['until']:
    x+=origin*(.5+.25*h);s['until']=0;event('spend')
  paid=tag in ('u','m','g','h','t') or (i,k) in ((0,'F19'),(6,'F29'),(10,'F20'),(11,'F29'))
  if tag=='g' and not (i==0 and k=='F05'):guard(friend if k in ('F13','F19','F27','F29') else a,x or 90*scale,3)
  if i==1 and k=='F15':put(t+3,'expire',a,z)
  if tag=='h':
   if i==10 and k=='F29':
    group=[w for w in team if w.hp<w.mx];s['recovered']=len(group)
    for w in group:heal(w,x/len(group))
   else:heal(friend if i not in (2,5) else a,x*(1.5 if k=='F29' else 1))
  if tag=='m':s['pace']=1
  if tag=='u' and (i,k) not in [(0,'F07'),(11,'F20'),(11,'F10')]:s['align']=t+3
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
      if i==0 and k=='F29':v=x
      if i==0 and k=='E' and mode!='off':
       key=('holes',w.i);p=roll()
       s[key]+=int(p<(.35,.45,.55)[h])+int(p<(.05,.08,.12)[h])
       if s[key]>=3:v+=(80,140,220)[h];s[key]=0;cnt(i,'P02')
       if s['flame']>t and a.cd['P07']<=t:
        a.cd['P07']=t+4;cnt(i,'P07')
        for n in range(3+h):put(t+1+n,'tick',a,w,(120,180,260)[h]/(3+h),False,'')
      if (i,k) in [(11,'F01'),(11,'F08')]:
       for n in range(1,count+1):put(t+spacing[i,k]*n,'pet',a,w,v,k)
       paid=True;continue
      real=hit(a,w,v)
      if real:
       realn+=1
       if i==7 and k=='E':
        s['sample',w.i]=t;s['done']=t+3;put(t+3,'timed',a,w,'sample','done')
        for j in (1,2,3):put(t+j,'tick',a,w,v*.2,False,'')
       if i==7 and k=='F01':s['residue']=v*2
      paid=paid or bool(real)
      if real and raid and tag in ('b','t'):crack(35 if tag=='b' else 10)
      if real and tag=='t' and not raid:w.slow=t+.9;w.state['slow']=.2
      if not real and tag=='d':continue
      for m in range(1,count):
       label=echoes.get((i,k),'none')
       delay=(1 if tag=='d' else spacing.get((i,k),.2))*m
       put(t+delay,'echo',a,w,v,tag!='d',label)
  if not paid:emit(a,'fail',z,{'marked'} if s['mark',z.i]>t else set());continue
  status(a,z,k,realn,x)
  if i==7 and k=='F01' and s['bonus',z.i]:put(t+2,'tick',a,z,s.pop(('bonus',z.i)),False,'')
 hp=[sum(a.hp/a.mx for a in team)/len(team) for team in teams]
 return [mode,h,seed,b,'-'.join(map(str,order[:6])),round(t,3),int(not hp[1]) if raid else (1 if hp[0]>hp[1] else 0 if hp[0]<hp[1] else .5),round(hp[0],5),round(hp[1],5),phase]
starters={(11,'F13'),(11,'F01'),(11,'F08'),(7,'F01'),(8,'F01'),(9,'F13'),(10,'F01')}
mult={(1,'F10'):9,(1,'F27'):2,(2,'F01'):2,(2,'F10'):12,(2,'F19'):2,(2,'F20'):3,(3,'F21'):2,(4,'F15'):2,(4,'F20'):3,(4,'F27'):2,(4,'F29'):4,(5,'F19'):3,(11,'F01'):8,(11,'F08'):7,(0,'F29'):2}
spacing={(1,'F10'):.16,(2,'F10'):.12,(11,'F01'):1.4,(11,'F08'):1.6,(4,'F29'):.45}
LIFE=[32500,42700,38100,48000,48000,53500,41600,36300,43900];POWER=[770,900,825,960,960,1000,850,825,870]
useful={(2,'F01'),(2,'F10'),(3,'F07'),(4,'F07'),(4,'F15'),(5,'F07'),(5,'F10'),(7,'F01'),(7,'F08'),(7,'F19'),(8,'F01'),(8,'F07'),(9,'F01'),(9,'F13'),(9,'F15'),(10,'F01'),(10,'F07'),(11,'F01'),(11,'F08'),(11,'F10')}
timed={(6,'F08'):('melt','ice',4),(6,'F13'):('sunset','sun',4),(6,'F20'):('settle','ring',2),(8,'F01'):('dry','dry',6),(8,'F13'):('silenceEnd','ban',9),(9,'F01'):('sealEnd','seal',13),(11,'F08'):('swordEnd','sword',12)}
echoes={(2,'F19'):'echo19',(4,'F20'):'echo20',(4,'F21'):'dot21',(7,'F19'):'dot19'}
spacing[2,'F19']=.12
tune={(1,'F10'):(.88,1,1),(2,'F01'):(1.2,1.27,1.35),(2,'F10'):(1.16,1.25,1.3),(3,'F07'):(1.08,1.10,1.1),(4,'F07'):(1.15,1.22,1.28),(5,'F07'):(1.24,1.32,1.38),(5,'F10'):(1.12,1.25,1.31),(6,'F10'):(.96,1,1),(7,'F08'):(1.18,1.25,1.31),(7,'F10'):(1.16,1.23,1.28),(8,'F10'):(.86,1,1.1),(9,'F01'):(1.22,1.28,1.34),(9,'F10'):(1.2,1.27,1.36),(10,'F07'):(1.08,1.22,1.3),(11,'F01'):(1.14,1.2,1.26)}
N=int(sys.argv[2]);begin=int(sys.argv[3]);cases=[]
for h in range(3):
 for n in range(N):
  seed=begin+h*1000+n
  o=random.Random(seed).sample(range(12),12)
  for order in (o,o[6:]+o[:6]):
   for mode in sys.argv[4:]:
    cases.append(play(order,h,seed,mode))
    for b in range(3*h,3*h+3):cases.append(play(order[:6],h,seed,mode,b))
write('tran','mode age seed boss team seconds win hp foe phase',cases)
write('kich-hoat','school key name team boss tryTeam tryBoss gateTeam gateBoss',[[r[1],r[2],r[3],*[C[m,int(r[0]),r[2]] for m in ('team','boss')],*[mon[m,int(r[0]),r[2],key] for key in ('try','gate') for m in ('team','boss')]] for r in D])
write('boss','boss id name cast break release',[[p['name'],d['id'],d['name'],*[BC[d['id'],m] for m in ('cast','break','release')]] for p in B for d in [dict(id=p['id']+'.E',name='E'),*p['actions'].values()]])
write('luc','mode zone age id hp absorbed received',[[mode,m,h,i,*[round(pair[mode,m,h,i,key],1) for key in ['hp','absorbed','received']]] for mode in sys.argv[4:] for m in ['team','boss'] for h in range(3) for i in range(12)])
for mode in sys.argv[4:]:
 for h in range(3):
  sub=[row for row in cases if row[0]==mode and row[1]==h and row[3]<0]
  print(mode,h,[round(100*sum(row[6] for row in sub if str(i) in row[4].split('-'))/N) for i in range(12)])
  print('hp',[round(pair[mode,'team',h,i,'hp']/N) for i in range(12)])
print('miss',[(r[1],r[2]) for r in D if not sum(C[m,int(r[0]),r[2]] for m in ('team','boss'))])
```

## ablate8.py

```python
# Standalone execution beside sim8.py, separate directory with same inputs
from pathlib import Path
s=Path('sim8.py').read_text().split('N=int(sys.argv')[0]
s=s.replace('mode,b=-1):','mode,b=-1,mute=-1):').replace("mode!='off'","mode!='off' and mute!=0").replace("i==12 or mode=='off'","i==12 or i==mute or mode=='off'")
exec(s)
paired=[]
for h in range(3):
 for n in range(24):
  seed=858000+h*1000+n
  order=random.Random(seed).sample(range(12),12)
  for side in (order,order[6:]+order[:6]):
   for b in [-1,3*h+n%3]:
    squad=side if b<0 else side[:6]
    ctrl=play(squad,h,seed,'core',b)
    for mute in side[:6]:
     trial=play(squad,h,seed,'core',b,mute)
     paired.append([h,seed,b,names[mute],ctrl[6],trial[6],ctrl[7],trial[7],ctrl[8],trial[8]])
write('tach-phai','age seed boss school full muted teamHp mutedTeamHp foeHp mutedFoeHp',paired)
```

## pilot8.py

    python pilot8.py boss.json

```python
from pathlib import Path
s=Path('sim8.py').read_text().split("N=int(sys.argv")[0]
s=s.replace("  if a.i<12:pair[mode,zone,h,a.i,'hp']", """  if hp and a.i<12:
   bucket=int(t/3)
   a.state['pressureOut',bucket]+=hp
  if a.i<12:pair[mode,zone,h,a.i,'hp']""")
s=s.replace("  return min(en,key=lambda z:", """  if not raid and mode in ('focus','local') and t>=3:
   pool=[v for v in en if mode=='focus' or abs(v.p%3-a.p%3)<=1]
   if pool:
    best=max(pool,key=lambda v:v.state['pressureOut',int(t/3)-1])
    if best.state['pressureOut',int(t/3)-1]>=.08*life:return best
  return min(en,key=lambda z:""")
# Separate effects of adjusted priority and X.
s=s.replace("if mode=='tuned':\n    if (i,k) in useful","if mode=='priority':\n    if (i,k) in useful")
s=s.replace("if mode=='tuned':x*=","if mode=='coeff':x*=")
exec(s)
out=[]
for h in range(3):
 for n in range(64):
  seed=870000+h*1000+n
  order=random.Random(seed).sample(range(12),12)
  for side in (order,order[6:]+order[:6]):
   for mode in ('core','focus','local','coeff','priority'):
    out.append(play(side,h,seed,mode))
    if mode not in ('focus','local'):out.append(play(side[:6],h,seed,mode,3*h+n%3))
write('kiem-lai','mode age seed boss team seconds win hp foe phase',out)
for mode in ('core','focus','local','coeff','priority'):
 for h in range(3):
  x=[r for r in out if r[0]==mode and r[1]==h and r[3]<0]
  print(mode,h,[round(100*st.mean(r[6] for r in x if str(i) in r[4].split('-'))) for i in range(12)])
```

## cases8.py

    python cases8.py

```python
import csv
out=[]
def check(id,label,got,expected):
 assert got==expected,(id,label,got,expected)
 out.append([id,label,got,expected])
# P12 uses the pre-fight assignment only.
def water(age,before,chosen,distance):
 if not before or not chosen or age<1 or distance>(4,6)[age-1]:return 0
 return (160,210)[age-1]
for spec,v in [((1,True,True,4),160),((2,True,True,6),210),((2,False,True,4),0),((0,True,True,1),0),((2,True,True,6.01),0)]:
 check('Kiếm P12',str(spec),water(*spec),v)
def strip(hit,buffs,cd):
 if hit and cd<=0 and any(buffs):return sum(buffs)-1,12
 return sum(buffs),cd
for test,v in [((True,[True,True],0),(1,12)),((False,[True],0),(1,0)),((True,[False],0),(0,0)),((True,[True],1),(1,1))]:
 check('Kiếm P26',str(test),strip(*test),v)
def urgent(ratio,distance,dt,poison,release):
 if not release:return -1
 return 0 if ratio<.30 and distance<=4 and 0<=dt<=2 and poison else .4
for test,v in [((.29,4,2,True,True),0),((.30,3,1,True,True),.4),((.29,4.01,1,True,True),.4),((.1,2,2.01,True,True),.4),((.1,2,1,False,True),.4),((.1,2,1,True,False),-1)]:
 check('Độc P24',str(test),urgent(*test),v)
def cover(remaining,cleanse,cd):return (130,2,10) if cleanse and remaining>130 and cd<=0 else (0,0,cd)
for test,v in [((130,True,0),(0,0,0)),((131,True,0),(130,2,10)),((800,False,0),(0,0,0)),((131,True,1),(0,0,1))]:
 check('Độc P30',str(test),cover(*test),v)
def residual(links):
 until=None;bonus=[]
 for t,start,finish in links:
  if start and not finish:until=t+5
  if start and finish and until is not None and t<=until:
   bonus.append(117);until=None
 return sum(bonus)
for test,v in [([(0,1,0),(5,1,1)],117),([(0,1,0),(5.01,1,1)],0),([(0,0,0),(1,1,1)],0),([(0,1,0),(1,1,0),(2,1,1),(3,1,1)],117)]:
 check('Phù P12',str(test),residual(test),v)
def bridge(valid,start,end,both,ready):
 return valid and start<=5 and (end<=5 or (ready and both and start<end<=6))
for test,v in [((True,5,6,True,True),True),((True,5,6.01,True,True),False),((False,5,6,True,True),False),((True,5,6,False,True),False),((True,5,6,True,False),False),((True,5.1,5.8,True,True),False)]:
 check('Phù P24',str(test),bridge(*test),v)
def dodge(p,h,direct,guaranteed):
 if not direct or guaranteed:return 'bỏ qua'
 if p<(.05,.07,.10)[h]:return 'né hiếm'
 return 'né' if p<(.2,.25,.30)[h] else 'trúng'
for h in range(3):
 results=[dodge(n/100,h,True,False) for n in range(100)]
 check('Kiếm P09',str(h),(results.count('né hiếm'),results.count('né'),results.count('trúng')),[(5,15,80),(7,18,75),(10,20,70)][h])
for flags in ((True,True),(False,False)):check('Kiếm P09',str(flags),dodge(.01,2,*flags),'bỏ qua')
def holes(initial,roll):
 if initial>=3:return (0,220)
 return (initial+(roll<.55)+(roll<.12),0)
for test,v in [((2,.1),(4,0)),((3,.1),(0,220)),((1,.55),(1,0)),((0,.12),(1,0))]:check('Kiếm P02',str(test),holes(*test),v)
for h,n in enumerate((.12,.20,.32)):
 check('Kiếm P04',str(h),round(min(4,5)*n/4,3),n)
for h,(x,n) in enumerate(((120,3),(180,4),(260,5))):
 check('Kiếm P07',str(h),sum([x/n]*n),x)
for v in (100,400,800):
 for free in (0,20,500):
  transfer=min(.25*v,free)
  delay=.35*(v-transfer)
  check('Chú + Quyền',str((v,free)),round(v-transfer-delay,4),round(.65*(v-min(free,v/4)),4))
with open('ca-rieng.csv','w') as f:
 w=csv.writer(f,lineterminator='\n');w.writerow(['Thẻ','Đầu vào','Kết quả','Kỳ vọng']);w.writerows(out)
print(len(out))
```
