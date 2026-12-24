from pathlib import Path
def sub(file,old,new):
 p=Path(file+'.py');s=p.read_text();assert old in s;p.write_text(s.replace(old,new))
sub('form','lift=bump(t,.08,.51,.98)','lift=bump(t,.015,.44,.995)')
sub('form','send=bump(t,.39,.61,.88)','send=bump(t,.34,.55,.93)')
sub('form','-.48,.64+.32*lift,-1','-.63,.64+.41*lift,-.94')
sub('form','-.23,.93,-.41+.52*lift','-.33,.98,-.30+.55*lift')
sub('form','.56,-.52-.55*send,-.93+.35*lift','.74,-.41-.71*send,-.92+.38*lift')
sub('form','-1+.65*send,-.64-1.2*send,.81+.51*lift-.75*send','-.97+.84*send,-.83-1.5*send,1.02+.55*lift-1.03*send')
sub('actor','U=rot(X,lean)@torso(p);Q=', '''# Hips initiate the cut. Shoulder and head settle on different beats.
 if 4<=num<=8:
  coil=(-1 if num in (5,7) else 1)*(12*bump(t,.015,.255,.51)-15*bump(t,.36,.57,.92))
  H=rot(Z,coil*.48)@H
 else:coil=0.
 U=rot(Z,coil)@rot(X,lean)@torso(p);Q=''')
sub('actor','(-18+14*b if num==13 else 0)','(-14+9*b if num==13 else 0)')
sub('actor','-22+44*bump(t,.28,.49,.85)','-15+31*bump(t,.22,.55,.93)')
sub('actor','if num==14:lean=21+7*b','if num==14:lean=15+5*math.sin(2*np.pi*i/24-.64)')
sub('actor','5+8*bump(t,.05,.36,.82)','3+9*bump(t,.05,.43,.93)')
sub('actor',' hair=head(HA);',''' # Light settling in stance and balanced opposite arm swing.
 hair=head(HA);''')
sub('actor',' pos=[body,hair,orn,face,back,sword,*sleeves,panel]',''' # Travelling waves are weighted toward free edges. No displacement at seams.
 if not fall:
  flow={0:.18,1:.23,2:.34,3:.74,12:.11,13:1.,14:.66,15:.53}.get(num,.56)
  cycle=phase*(2 if num in (2,3,13,14) else 1)
  gust=flow*np.array([.038*np.sin(cycle-.6),.075+.037*np.cos(cycle),.018*np.sin(cycle-.7)])
  hair+=ramp(HA[:,2],1.49,1.377)[:,None]*gust*.44
  orn+=ramp(HB[:,2],1.51,1.41)[:,None]*gust*.22
  for k,fl in enumerate([C[2],C[3]]):
   edge=ramp(V[fl,2],1.15,.22)
   phase_lag=cycle-2.25*edge+k*.67
   body[fl]+=edge[:,None]*(gust+[0,.10*flow,.035*flow]+flow*np.column_stack([.068*np.sin(phase_lag),.04*np.cos(phase_lag),.027*np.sin(phase_lag+.7)]))
  for piece in (panel,body[ids]):
   edge=ramp(piece[:,2]-hip[2],-.22,-.62)
   piece+=edge[:,None]*gust*.42
  body[ids]+=ramp(body[ids,2]-hip[2],-.22,-.62)[:,None]*gust*.42
 pos=[body,hair,orn,face,back,sword,*sleeves,panel]''')
sub('actor','for piece in (panel,body[ids]):','for piece in (panel,):')
sub('build','13:[.18,1,.36+.16*np.sin(2*np.pi*t)]','13:[-.13,1,.29+.15*np.sin(2*np.pi*t)]')
sub('build','15:[.18,1,.41]','15:[-.17,1,.33+.15*np.sin(2*np.pi*t)]')
