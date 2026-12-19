# Thử lại ở thư mục tạm

Python 3.12. Lấy sim8.py và dữ liệu theo [TSS08](../practical/tai-lap.md), trial9.py và time9.py theo [TSS09](../refine/tai-lap.md). Dùng cùng bo-chieu.csv, noi-tai.csv và boss.json như TSS09. Lưu hai khối bên dưới cùng thư mục rồi chạy lần lượt python test10.py boss.json và python iso.py boss.json. Không sửa Godot. Cột on là bật nhóm thử. age từ 0 tới 2, ID phái theo bo-chieu.csv, Boss theo thứ tự hồ sơ.

## test10.py

~~~python
from pathlib import Path
exec(Path('time9.py').read_text().split('\nexec(src)\nout=[]')[0])
swap("  a=S(i=i", """  if i==5 and on:maxhp*=1+(.12,.22,.32)[h]
  a=S(i=i""")
swap("  if i==12 or mode=='off' or not index8.get", "  if i!=0 or mode=='off' or not index8.get")
swap(" def hit(a,z,v,direct=True,el='',pierce=0):", """ rng10=random.Random(seed+4357)
 def hit(a,z,v,direct=True,el='',pierce=0,key=''):
  pure=0
  if on and direct and z.i==2 and z.state['step']>t and rng10.random()<(.08,.12,.16)[h]:return 0
  if on and key=='E' and a.state['blind']>t:
   a.state['blind']=0
   if rng10.random()<(.10,.16,.22)[h]:return 0""")
swap("  v*= (1-.17*(1-pierce))*(z.amp if z.mark>t else 1)", """  if on and a.i<12 and key:
   if 10 in units and units[10].hp>0 and units[10].j==a.j and units[10].state['eye'] and abs(units[10].p-a.p)<=1:v*=1+(.06,.10,.14)[h]
   if a.i==3 and key=='E':pierce=(.10,.18,.25)[h]
   if a.i==6 and key=='E' and a.state['wind']>t:pure=(.15,.25,.35)[h];a.state['wind']=0
   if a.i==6 and key=='E':v*=1+a.state['heat']*(.03,.05,.07)[h]
   if a.i==9 and key=='E':v*=1+a.state['debit']*(.03,.05,.07)[h]
  if key:
   crit=.1
   if on and a.i==1:crit+=(.08,.13,.18)[h]
   if on and a.i==4 and key=='E':
    if a.state['prey']!=z.i:a.state['chain']=0
    crit+=a.state['chain']*(.04,.06,.08)[h]
    a.state['prey']=z.i;a.state['chain']=min(3,a.state['chain']+1)
   if rng10.random()<crit:v*=1.5
  v*=(pure+(1-pure)*200/(200+60*(1-pierce)))*(z.amp if z.mark>t else 1)""")
swap("      real=hit(a,w,v)", """      real=hit(a,w,v,key=k if w==z else '')
      if on and real and w==z:
       if i==2 and k in ('E','F01','F07'):
        s['step']=t+2
        if s['last2']!=w.i:s['streak']=0
        s['last2']=w.i;s['streak']+=1
        if s['streak']==3:s['streak']=0;hit(a,w,(50,65,82.5)[h],False)
       if i==6 and k=='E' and w!=boss:s['wind']=t+2
       if i==7 and k=='E':put(t+1,'tick',a,w,min(65,w.mx*(.006,.010,.014)[h]),False,'')
       if i==8 and k in ('F01','F07') and rng10.random()<(.2,.35,.5)[h]:put(t+.3,'tick',a,w,.6*v,True,'')
       if i==9 and k=='E' and w!=boss:w.state['blind']=t+2""")
swap("    if hit(a,w,v):", """    if on and key=='F01':v*=1+(.12,.20,.28)[h]
    if hit(a,w,v):""")
swap("  if i==0 and k=='F07':", """  if i==10 and k=='F10':
   for dt in (.4,.8):put(t+dt,'tick',a,z,x,True,'')
  if i==0 and k=='F07':""")
exec(src)
out=[]
for h in range(3):
 for on in (0,1):
  for i,j in itertools.combinations(range(12),2):
   for n in range(3):
    seed=1120000+10000*h+i*500+j*10+n
    for side in [(i,j),(j,i)]:
     r=play(side,h,seed,'fist')
     out.append([on,h,'solo',seed,*side,r[6],r[5]])
  for n in range(18):
   seed=1160000+h*1000+n;perm=random.Random(seed).sample(range(12),12)
   for side in (perm,perm[6:]+perm[:6]):
    for b in [-1,h*3+n%3]:
     r=play(side if b<0 else side[:6],h,seed,'fist',b)
     out.append([on,h,'team' if b<0 else 'boss',seed,r[4],b,r[6],r[5]])
  print(h,on,len(out),flush=True)
write('test10','on age mode seed left rightOrBoss score seconds',out)

~~~

## iso.py

~~~python
from pathlib import Path
exec(Path('time9.py').read_text().split('\nexec(src)\nout=[]')[0])
swap("  a=S(i=i", """  if i==5 and i!=skip:maxhp*=1+(.12,.22,.32)[h]
  a=S(i=i""")
swap("  if i==12 or mode=='off' or not index8.get", "  if i!=0 or mode=='off' or not index8.get")
swap(" def hit(a,z,v,direct=True,el='',pierce=0):", """ rng10=random.Random(seed+4357)
 def hit(a,z,v,direct=True,el='',pierce=0,key=''):
  pure=0
  if z.i!=skip and direct and z.i==2 and z.state['step']>t and rng10.random()<(.08,.12,.16)[h]:return 0
  if skip!=9 and key=='E' and a.state['blind']>t:
   a.state['blind']=0
   if rng10.random()<(.10,.16,.22)[h]:return 0""")
swap("  v*= (1-.17*(1-pierce))*(z.amp if z.mark>t else 1)", """  if on and a.i<12 and key:
   if skip!=10 and 10 in units and units[10].hp>0 and units[10].j==a.j and units[10].state['eye'] and abs(units[10].p-a.p)<=1:v*=1+(.06,.10,.14)[h]
   if skip!=3 and a.i==3 and key=='E':pierce=(.10,.18,.25)[h]
   if skip!=6 and a.i==6 and key=='E' and a.state['wind']>t:pure=(.15,.25,.35)[h];a.state['wind']=0
   if skip!=6 and a.i==6 and key=='E':v*=1+a.state['heat']*(.03,.05,.07)[h]
   if skip!=9 and a.i==9 and key=='E':v*=1+a.state['debit']*(.03,.05,.07)[h]
  if key:
   crit=.1
   if a.i!=skip and a.i==1:crit+=(.08,.13,.18)[h]
   if a.i!=skip and a.i==4 and key=='E':
    if a.state['prey']!=z.i:a.state['chain']=0
    crit+=a.state['chain']*(.04,.06,.08)[h]
    a.state['prey']=z.i;a.state['chain']=min(3,a.state['chain']+1)
   if rng10.random()<crit:v*=1.5
  v*=(pure+(1-pure)*200/(200+60*(1-pierce)))*(z.amp if z.mark>t else 1)""")
swap("      real=hit(a,w,v)", """      real=hit(a,w,v,key=k if w==z else '')
      if i!=skip and real and w==z:
       if i==2 and k in ('E','F01','F07'):
        s['step']=t+2
        if s['last2']!=w.i:s['streak']=0
        s['last2']=w.i;s['streak']+=1
        if s['streak']==3:s['streak']=0;hit(a,w,(50,65,82.5)[h],False)
       if i==6 and k=='E' and w!=boss:s['wind']=t+2
       if i==7 and k=='E':put(t+1,'tick',a,w,min(65,w.mx*(.006,.010,.014)[h]),False,'')
       if i==8 and k in ('F01','F07') and rng10.random()<(.2,.35,.5)[h]:put(t+.3,'tick',a,w,.6*v,True,'')
       if i==9 and k=='E' and w!=boss:w.state['blind']=t+2""")
swap("    if hit(a,w,v):", """    if skip!=11 and key=='F01':v*=1+(.12,.20,.28)[h]
    if hit(a,w,v):""")
swap("  if i==0 and k=='F07':", """  if i==10 and k=='F10':
   for dt in (.4,.8):put(t+dt,'tick',a,z,x,True,'')
  if i==0 and k=='F07':""")
exec(src)
on=1
out=[]
for h in range(3):
 for i in range(1,12):
  for skip in (i,-1):
   score=hp=0
   for j in range(12):
    if j==i:continue
    for n in range(3):
     seed=1120000+10000*h+min(i,j)*500+max(i,j)*10+n
     for side in [(i,j),(j,i)]:
      r=play(side,h,seed,'fist')
      score+=r[6] if side[0]==i else 1-r[6]
      hp+=(r[7]-r[8])*(1 if side[0]==i else -1)
   out.append([h,names[i],int(skip<0),score,round(hp/66,5)])
write('iso','age school on score66 hpMargin',out)
skip=-1
out=[]
initial=LIFE[:]
for h in range(3):
 for n in range(18):
  seed=1160000+h*1000+n;perm=random.Random(seed).sample(range(12),12)
  for side in (perm,perm[6:]+perm[:6]):
   for ratio in (1,1.5,2):
    LIFE=[v*ratio for v in initial]
    r=play(side[:6],h,seed,'fist',h*3+n%3)
    out.append([ratio,B[r[3]]['name'],seed,r[4],r[6],r[5],r[8]])
write('stress','ratio boss seed team win sec remaining',out)

~~~
