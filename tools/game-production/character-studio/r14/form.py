from motion import *
# Hip-local arm directions in the three cultivation poses.
def arms(n,t,sg,b):
 if n==12:
  gather=bump(t,.04,.32,.87)
  ae=[sg*(.45-.14*gather),-.46-.42*gather,-1]
  et=[-sg*(.81+.38*gather),-1+.44*gather,-.42+2.6*gather]
  palm=[-sg,-.53,.12+2.7*gather]
 elif n==13:
  turn=math.sin(2*np.pi*t)
  lift=ramp(t,.06,.3)-.7*ramp(t,.69,.97)
  ae=[sg*(.44+.46*lift),.26+sg*.51,-.96+.64*lift+sg*.19*turn]
  et=[sg*(.35+.62*lift),.15+sg*.59,-.76+.64*lift-sg*.32*turn]
  palm=[sg,.38*sg,-.14-.23*sg*turn]
 else:
  ae=[sg*.32,-.44-.14*b,-1]
  et=[-sg*.36,-1,-.41+b*.21]
  palm=[-sg*.45,-1,-.4]
 return np.array(ae),np.array(et),np.array(palm)
def seated(n,body,ids,V,pel,hip,panel,shift):
 # Reshape the cloth on the copy around the crossed legs / straddling knees.
 if n==12:
  h=np.repeat(np.linspace(0,1,23),60);a0=np.tile(np.arange(60)*np.pi/30,23)
  radius=(.128+.435*h)*(1+.052*np.cos(12*a0+.5*h))
  zz=.035*bump(h,0,.31,.78)-.143*ramp(h,.39,1)
  panel[:]=hip+np.stack([radius*np.cos(a0),-.12*h+.96*radius*np.sin(a0),zz],1)
 for region,rest,k in [(body,V[ids]-pel,ids),(panel,panel-hip,np.arange(len(panel)))]:
  if n==12 and region is panel:continue
  a=rest.copy();f=np.clip(-a[:,2]/(.715 if region is body else .58),0,1)
  theta=np.arctan2(a[:,1],a[:,0]);c=np.cos(theta);d=np.sin(theta)
  fl=1+.053*np.cos(12*theta+.6*f)
  if n==12:
   radius=.142+.48*f
   shape=np.stack([c*fl*radius,-.14*f+d*radius*.95*fl,-.004+.064*bump(f,.015,.39,.74)-.139*ramp(f,.41,.92)+.013*f*np.cos(7*theta)],1)
   shape[:,2]+=np.maximum(0,-d)*.025
  else:
   radius=.146+.315*ramp(f,0,.68)
   shape=np.stack([c*fl*radius,d*(.15+.35*f)+.13*f,-.01-.536*f+.21*d*d*f+.09*d*f],1)
  if region is panel:shape[:,:2]*=.939;shape[:,2]-=.020
  w=ramp(f,.012,.22)[:,None]
  region[k]=hip+a*(1-w)+shape*w
def blade_board(BLADE,W):
 p=(BLADE-W[:3,3])@W[:3,:3]
 # World -Y is forward. The broad face supports the stance.
 return np.stack([p[:,0]*5.9,1.225-3.3*p[:,1],-.036+p[:,2]*1.94],1)

def command(t,sg):
 # Shoulder leads the command. The free arm counterbalances behind the hip.
 a=ramp(t,.02,.27);c=bump(t,.34,.49,.81);end=ramp(t,.76,.99)
 if sg<0:
  upper=[-.48-.41*a+.82*c,-.22-.94*c,-.92+.57*a+.52*c-.36*end]
  lower=[.42-.72*a,-.54-.56*c,.12+.75*a-.95*c-.66*end]
  palm=[.1,-.85,.72*a-.72*c-.55*end]
 else:
  upper=[.5+.57*c,.21+.81*c,-.85+.32*c]
  lower=[.01+.58*c,-.66+1.3*c,-.55+.57*c]
  palm=[.24,-.42+.86*c,-.4]
 return tuple(map(np.array,[upper,lower,palm]))
def flying_sword(t,V,W):
 # Sweep from behind the shoulder, accelerate forward, tip up and return outside the body.
 from scipy.interpolate import PchipInterpolator
 spline=PchipInterpolator([0,.22,.34,.43,.56,.65,.80,.92,1],
 [[-.62,.28,.82,77],[-.62,.06,1.32,53],[-.57,-.12,1.43,-4],[-.51,-.37,1.35,-6],[-.42,-1.94,1.1,-11],[-.4,-2,1.13,29],[-.61,-1,1.33,166],[-.67,-.12,1.30,193],[-.62,.28,.82,77+360]])
 x,y,z,angle=spline(t)
 q=(V-W[:3,3])@W[:3,:3]
 q=np.stack([q[:,2],-q[:,1],q[:,0]],1)
 return q@rot(X,-angle).T+[x,y,z]
