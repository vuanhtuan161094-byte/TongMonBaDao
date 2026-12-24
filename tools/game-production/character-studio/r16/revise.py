from pathlib import Path
def replace(file,a,b):
 p=Path(file+'.py');s=p.read_text();assert a in s;p.write_text(s.replace(a,b))
replace("actor","command(i/lengths[num],sign) if num==15 else ","")
replace("actor","if num==15:pos[5]=flying_sword(i/lengths[num],BLADE,W)","if num==15:pos[5]=np.zeros_like(BLADE)")
replace("actor","-10*bump(t,.04,.31,.44)+18*bump(t,.32,.49,.81)","-5*bump(t,.06,.33,.54)+8*bump(t,.36,.6,.92)")
replace("actor","12*math.sin(phase+.45)","7*math.sin(phase+.45)")
replace("actor",".45+.16*math.sin(phase*2)",".48+.065*math.sin(phase*2)")
replace("actor","6+14*bump","5+8*bump")
s=Path('form.py').read_text()
replace("form",s[s.index(' elif n==13:'):s.index(' else:')],''' elif n in (13,15):
  # Sword hand trails the waist. Other forearm folds inward, palm upright.
  lift=bump(t,.08,.51,.98)
  send=bump(t,.39,.61,.88) if n==15 else 0.
  if sg<0:
   ae=[-.48,.64+.32*lift,-1]
   et=[-.23,.93,-.41+.52*lift]
   palm=[-.17,1,.21]
  else:
   ae=[.56,-.52-.55*send,-.93+.35*lift]
   et=[-1+.65*send,-.64-1.2*send,.81+.51*lift-.75*send]
   palm=[-.18,-.25-.88*send,1-.65*send]
''')
replace('build',"root=Path('../r14/out')","root=Path('out')")
replace("build","13:[-.48,.86,.18]","13:[.18,1,.36+.16*np.sin(2*np.pi*t)]")
replace("build","15:[-.73,.64,.22]","15:[.18,1,.41]")
replace("build","if n in (13,15):aux","if n==13:aux")
replace("build","if n<12:\n    x.astype",'''if n<12:
    # Low-pass secondary jitter while keeping impact timing and the rigid blade.
    if 0<i<N-1:
     strength=.07 if 4<=n<=8 else .15
     x[:10556]+=strength*(A[n][i-1,:10556]+A[n][i+1,:10556]-2*x[:10556])
     x[ids]=A[n][idx,ids]
    x.astype''')
