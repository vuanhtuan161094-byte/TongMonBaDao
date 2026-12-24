from motion import *
from render import src,prepare,render,save
M={k:np.array(v) for k,v in json.load(open('../r11/marks.json')).items()}
labels=json.load(open('../regions.json'))
C=[np.array(i['idx']) for i in json.load(open('../r6/components.json'))['DrawCall_0979']]
V,HA,HB,FACE,BACK,BLADE=[item['V'].copy() for item in src]
W=np.load('local.npy');G=np.load('fist.npy')
pel=np.array([-.057,-.0945,.837]);chest=np.array([-.057,-.065,1.205]);neck=np.array([-.057,-.06,1.348]);origin=np.array([-.057,-.07,0])
def comb(a,b,t):return a+(b-a)*np.asarray(t)[...,None]
# Remove crossing bridges between disconnected material zones on the copy.
limbs={}
for side,sign in [('Right',-1),('Left',1)]:
 k=side[0]
 arm=set(labels[k+'_arm'])
 for j in ([6,15,19,47,85] if sign==-1 else [4,16,17,18,40,83,84]):arm.update(C[j])
 leg=set(labels[k+'_leg'])
 for j in ([5,9,22,41,43,56,57,79] if sign==-1 else [10,42,50]):leg.update(C[j])
 for group in (arm,leg):
  mask=np.isin(src[0]['F'],list(group))
  keep=mask.all(1)|~mask.any(1)
  for name in ['F','uv']:src[0][name]=np.ascontiguousarray(src[0][name][keep])
 limbs[side]=np.array(sorted(arm)),np.array(sorted(leg))
# Exclude concealed polygons strictly within the new opaque underskirt.
legs_hidden=np.concatenate([j for i,j in limbs.values()]);mask=np.isin(src[0]['F'],legs_hidden).all(1)
show=~(mask&(V[src[0]['F'],2].min(1)>.422))
for name in ['F','uv']:src[0][name]=np.ascontiguousarray(src[0][name][show])
# Supplemental short brocade sleeves bridge the absent proximal arm segments.
rings=[(-.021,.009),(-.015,.034),(.002,.047),(.04,.05),(.08,.048),(.12,.046),(.152,.043),(.158,.044),(.166,.04),(.171,.039)]
fac=[];tex=[]
for j in range(len(rings)-1):
 for k in range(24):
  a,b=24*j+k,24*j+(k+1)%24
  fac.extend([(a,b,a+24),(b,b+24,a+24)])
  u=.1 if j in (2,6,8) else (.40 if j==7 else .78)
  tex.extend([[(u,.5)]*3]*2)
for _ in range(2):
 item=dict(F=fac,uv=tex,tex=np.array([[[.86,.66,.32,1],[.5,.41,.67,1],[.25,.21,.4,1]]]))
 prepare(item);src.append(item)
def sleeve(A,B):
 d=unit(B-A);ax=unit(np.cross(d,[0,1,.1]));ay=np.cross(d,ax);t=np.arange(24)*np.pi/12
 return np.concatenate([A+d*z+r*(np.outer(np.cos(t),ax)+np.outer(np.sin(t),ay)) for z,r in rings])
exec(open('panels.py').read())
def frame(num,i):
 p,shift,lean,fall=pose(num,i)
 old=pose(num,max(0,i-6))[0];lag=old['Hips']-p['Hips']
 # Basis from paired limb anchors rather than the source FBX bone roll.
 def torso(q):return basis(q['LeftArm']-q['RightArm'],q['Neck']-q['Hips'])
 H=basis(p['LeftUpLeg']-p['RightUpLeg'],p['Spine']-p['Hips'])
 U=rot(X,lean)@torso(p);Q=swing(U,.71);D=rot(X,lean*.37)@H
 headrot=rot(Z,(9*math.sin(i*.042) if num in (0,1) else 0))@rot(X,-4+lean*.22+2.4*math.sin(i*.046))@swing(U,.78)
 hip=(p['Hips']-np.array([0,0,.96]))*.83+np.array([0,0,.837])
 spine=hip+Q@(chest-pel);top=spine+U@(neck-chest)
 def place(v,m,c,t):return (v-c)@m.T+t
 def upper(v):return place(v,U,chest,spine)
 def lower(v):return place(v,D,pel,hip)
 def head(v):return place(v,headrot,neck,top)
 z=V[:,2];body=comb(lower(V),upper(V),ramp(z,.91,1.225))
 body=comb(body,head(V),ramp(z,1.333,1.405))
 hair=head(HA);orn=head(HB);face=head(FACE)
 delay=lag*.42+.014*math.sin(i*.155)*U[:,0]
 hair+=ramp(HA[:,2],1.55,1.635)[:,None]*delay*.36
 hair+=ramp(HA[:,2],1.487,1.38)[:,None]*(.75*delay+.05*(torso(old)-U)[:,0])
 orn+=ramp(HB[:,2],1.50,1.416)[:,None]*delay*.12
 back=place(BACK,U@rot(Y,52)@rot(X,13),[-.062,.02,1.036],upper(np.array([-.06,.103,1.058])))
 sleeves=[];feet=[];legs=[]
 for side,sign in [('Right',-1),('Left',1)]:
  ids,lids=limbs[side]
  S,E,T,A,K,L,O=[M[side+n] for n in ['Arm','ForeArm','Hand','UpLeg','Leg','Foot','ToeBase']]
  # Segment lengths are inherited from R11B, rotations and clavicular elevation from TC.
  s=upper(S)+(p[side+'Arm']-(p['LeftArm']+p['RightArm'])*.5-U@(X*.177*sign))*.27
  ae=p[side+'ForeArm']-p[side+'Arm'];et=p[side+'Hand']-p[side+'ForeArm']
  u=aim(U@(E-S),ae)@U;v=aim(u@(T-E),et)@u
  e=s+u@(E-S);t=e+v@(T-E)
  if sign==-1:
   d=unit(p['tip']-p['RightHand'])
   axis=unit(p['hand_r_wep']-p['RightHand'])
   B=basis(d,unit(np.cross(d,axis)))@basis(W[:3,1],np.cross(W[:3,1],W[:3,3]-T)).T
   sword=place(BLADE,B,T,t)
  else:
   B=aim(v@(-Z),p['LeftHandMiddle1']-p['LeftHand'])@v
  a=V[ids];zz=a[:,2]
  h=a.copy()
  if sign==-1:
   w=np.isin(ids,labels['R_arm']);h[w]=comb(h[w],G[ids[w]],ramp(zz[w],.88,.847))
  arm=comb(place(a,u,S,s),place(a,v,E,e),ramp(zz,1.1,1.013))
  body[ids]=comb(arm,place(h,B,T,t),ramp(zz,T[2]+.032,T[2]-.026))
  sleeves.append(sleeve(s,e))
  # Follow the shoulder cap without dragging the chest panel across the torso.
  mask=ramp((V[:,0]+.057)*sign,.087,.153)*ramp(z,1.136,1.214)*ramp(z,1.361,1.30)
  mask[ids]=0
  body=comb(body,place(V,u,S,s),mask)
  fl=C[2 if sign<0 else 3];a=V[fl]
  # Drape from attachment, delay lower ends with hip and arm momentum.
  follow=swing(u@U.T,.48)@U
  oldarm=old[side+'ForeArm']-old[side+'Arm']
  tail=(s+.072*unit(ae))+(a-S+[0,0,.072])@swing(U,.73).T
  tail+=ramp(a[:,2],1.2,.27)[:,None]*(lag+.28*(oldarm-ae)+[sign*.026,.07,0])
  body[fl]=comb(place(a,u,S,s),tail,ramp(a[:,2],1.22,.971))
  # Leg chain and shoe orientation.
  hip0=lower(A)
  fast=p[side+'Leg']-p[side+'UpLeg'];shin=p[side+'Foot']-p[side+'Leg']
  ua=aim(D@(K-A),fast)@D;la=aim(ua@(L-K),shin)@ua
  foot=aim(la@(O-L),p[side+'ToeBase']-p[side+'Foot'])@la
  knee=hip0+ua@(K-A);ankle=knee+la@(L-K)
  a=V[lids];zz=a[:,2]
  thigh=comb(place(a,ua,A,hip0),place(a,la,K,knee),ramp(zz,.503,.36))
  body[lids]=comb(thigh,place(a,foot,L,ankle),ramp(zz,.175,.108))
  feet.append(body[lids,2].min());legs.append((hip0,knee,ankle))
 # The sewn side, front and back panels ride separate leg envelopes.
 skip=np.concatenate([*sum([list(u) for u in limbs.values()],[]),C[2],C[3]])
 ids=np.where((z<.884)&~np.isin(np.arange(len(z)),skip))[0]
 skirtframe=basis(D[:,0],Z)
 panel,body[ids]=cloth(legs,hip,skirtframe,ids,i,lag)
 for j,side in enumerate(['Right','Left']):
  lids=limbs[side][1];v=body[lids]
  # Keep the invisible upper cut edge underneath the overlapping lining.
  rel=(v-hip)@skirtframe
  rel[:,:2]*=1-.24*ramp(V[lids,2],.27,.45)[:,None]
  body[lids]=hip+rel@skirtframe.T
 pos=[body,hair,orn,face,back,sword,*sleeves,panel]
 floor=min(feet)
 if num in (2,3):floor-=.015
 if num==7:
  shift[2]+=.185*bump(i/143,.11,.43,.77)
 for (ids,lids),fz,j in zip(limbs.values(),feet,[0,1]):
  low=p[['RightFoot','LeftFoot'][j]][2]-.135
  target=max(0,low*.76)
  body[lids,2]+=(target-(fz-floor))*ramp(V[lids,2],.60,.15)
 if num==11:
  flat=ramp(fall,0,88)
  for j,side in enumerate(['Right','Left']):
   ids=limbs[side][1]
   body[ids]=comb(body[ids],V[ids]-pel+hip+[(-.08 if j==0 else .08),.048,0],flat)
  back[:]=comb(back,back+D[:,1]*(-.062),flat)
 for vtx in pos:vtx+=shift-[0,0,floor]
 if fall:
  center=hip+shift-[0,0,floor];q=rot(X,-fall)
  pos=[(vtx-center)@q.T+center for vtx in pos]
  core=pos[0][(V[:,2]>.86)&(V[:,2]<1.42)]
  minz=min(pos[1][:,2].min(),core[:,2].min(),pos[3][:,2].min())
  minz=minz*ramp(fall,45,85)+min(pos[0][li,2].min() for _,li in limbs.values())*(1-ramp(fall,45,85))
  for vtx in pos:vtx[:,2]-=minz
  # Rigid blade and grasp throughout the landing. Let the elbows lead the wrists.
  land=ramp(i/151,.56,.82)
  for side in limbs:
   ids=limbs[side][0]
   hand=ids[V[ids,2]<.855]
   low=pos[0][hand,2].min()
   if side=='Right':low=min(low,pos[5][:,2].min())
   drop=land*(low-.009)
   pos[0][ids,2]-=drop*ramp(V[ids,2],1.237,.884)
   if side=='Right':pos[5][:,2]-=drop
  settle=ramp(i/151,.49,.93)
  for j in [0,1,2,3,4,6,7,8]:
   pos[j][:,2]=np.maximum(.003,pos[j][:,2])
  # Let the head rest on its hair.
  drop=settle*(min(pos[j][:,2].min() for j in [1,2,3])-.009)
  for j in [1,2,3]:pos[j][:,2]-=drop
  pos[0][:,2]-=drop*ramp(V[:,2],1.29,1.386)
  for side in limbs:
   lids=limbs[side][1];pos[0][lids,2]*=1-.70*settle
  for j in [4,6,7,8]:pos[j][:,2]*=1-.7*settle
  fabric=ramp(V[:,2],.91,.38)
  for ids,_ in limbs.values():fabric[ids]=0
  pos[0][:,2]*=1-.72*settle*fabric
 else:
  for vtx in pos:vtx[:,2]=np.maximum(vtx[:,2],.003)
 if num==7:
  q=rot(Z,360*ramp(i/143,.23,.79))
  pos=[v@q.T for v in pos]
 return pos
