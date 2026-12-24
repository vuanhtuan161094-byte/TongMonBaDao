from motion import *
# Foot placement in metres. t=0 is flat support for each limb, opposite limbs
# are offset by half a cycle. Translate the floor in +Y for in-place clips.
def step(n,i,side):
 run=n==3;L=period[n];mid=(20 if run else 34)
 if side=='Left':mid-=L//2
 f=((i-mid+L/2)%L)-L/2
 return f,L,(.040 if run else .015), (5 if run else 16)
def contact(n,i,side,p,L,O,Vfoot):
 sign=1 if side=='Left' else -1
 v=p[side+'Foot'];tip=p[side+'ToeBase']
 yaw=sign*9;pitch=0.;height=0.
 x,y=.176*sign,(-.122 if sign>0 else .121)
 if n in (2,3):
  f,period0,speed,w=step(n,i,side)
  x=sign*(.061 if n==3 else .081)
  # Quintic blend between successive linear stance trajectories.
  phase=(f%period0-w)/(period0-2*w)
  u=np.clip(phase,0.,1.)
  y=speed*(f%period0-period0*u**3*(10-15*u+6*u*u))
  swingweight=ramp(abs(f),w,w+6)
  height=swingweight*max(0,min(v[2]-.134,tip[2]-.029))*.73
  pitch=swingweight*np.clip(np.degrees(np.arctan2(v[2]-tip[2],np.linalg.norm(v[:2]-tip[:2])))-33,-29,60)
  yaw=sign*4
 elif n==9:
  t=i/89;root=-.61*ramp(t,.15,.68)
  start,end=(.10,.52) if sign<0 else (.34,.79)
  x+=-.61*ramp(t,start,end)-root
  height=.104*bump(t,start,(start+end)/2,end)
 elif n==10:
  hit=bump(i/81,.04,.23,.78)
  x-=.06*hit;y-=.18*hit
 elif n>=4 and n!=11:
  x,y=v[:2]*.754
  height=max(0,min(v[2]-.136,tip[2]-.032))*.81
  yaw=np.degrees(np.arctan2(tip[0]-v[0],v[1]-tip[1]))
  pitch=np.clip(np.degrees(np.arctan2(v[2]-tip[2],np.linalg.norm(v[:2]-tip[:2])))-33,-32,52)
 elif n==11:
  u=ramp(i,24,72)
  x=x*(1-u)+sign*.122*u;y=y*(1-u)-.09*u
 # Correct donor yaw relative to each asymmetric R4 shoe, then set the sole.
 foot=rot(Z,yaw)@rot(X,pitch)@rot(Z,-np.degrees(np.arctan2(O[0]-L[0],L[1]-O[1])))
 ankle=np.array([x,y,.003+height-((Vfoot-L)@foot.T)[:,2].min()])
 return ankle,foot

def knee_solve(h,a,thigh,calf,pole):
 axis=unit(a-h);length=np.linalg.norm(a-h)
 assert abs(thigh-calf)<length<thigh+calf+1.e-7
 w=(thigh**2-calf**2+length**2)/(2*length)
 guide=unit(pole-axis*np.dot(axis,pole))
 return h+axis*w+guide*math.sqrt(max(0,thigh**2-w*w))
