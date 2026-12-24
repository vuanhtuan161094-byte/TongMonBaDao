from support import *
from form import *
from render import src,prepare,render,save
M={k:np.array(v) for k,v in json.load(open('../r11/marks.json')).items()}
labels=json.load(open('../regions.json'))
C=[np.array(i['idx']) for i in json.load(open('../r6/components.json'))['DrawCall_0979']]
V,HA,HB,FACE,BACK,BLADE=[item['V'].copy() for item in src]
W=np.load('local.npy');G=np.load('fist.npy')
# Rotate the duplicated guard pendant planes away from the knuckles.
pivot=W[:3,3]+W[:3,:3]@[-.014,.105,0]
BLADE[224:232]=(BLADE[224:232]-pivot)@rot(W[:3,2],43).T+pivot
pel=np.array([-.057,-.0945,.837]);chest=np.array([-.057,-.065,1.205]);neck=np.array([-.057,-.06,1.348]);origin=np.array([-.057,-.07,0])
def comb(a,b,t):return a+(b-a)*np.asarray(t)[...,None]
# Remove crossing bridges between disconnected material zones on the copy.
limbs={}
# Fit the detached right anklet to the foot surface on the copy.
V[C[22],2]+=np.maximum(0,.029-V[C[22],2])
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
rings=[(-.028,.018),(-.018,.039),(.002,.049),(.04,.055),(.08,.052),(.12,.045),(.152,.043),(.158,.046),(.166,.043),(.171,.039)]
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
def frame(num,i,track=None):
 if num<4:i=i%period[num]
 phase=2*np.pi*i/period[num] if num<4 else i*.046
 def wave(freq):return math.sin(phase*round(freq*period[num]/(2*np.pi)) if num<4 else i*freq)
 special=num>=12
 t=i/lengths[num]
 p,shift,lean,fall=pose(1 if special else num,i)
 if special:
  phase=t*2*math.pi
  b=math.sin(phase*([1,1,5,1][num-12]))
  if num==14:b=math.sin(2*math.pi*i/24)
  if num==15:lean=-10*bump(t,.04,.31,.44)+18*bump(t,.32,.49,.81)
  if num==12:lean=1.5+b*3
  if num==13:lean=6+14*bump(t,.05,.36,.82)
  if num==14:lean=21+7*b
 if 4<=num<=8:
  wind=bump(t,.02,.31,.57);strike=bump(t,.28,.57,.84)
  lean+=-9*wind+12*strike
  shift[1]+=.115*wind-.29*strike
 old=pose(1 if special else num,i-6 if num<4 else max(0,i-6))[0];lag=old['Hips']-p['Hips']
 # Basis from paired limb anchors rather than the source FBX bone roll.
 def torso(q):return basis(q['LeftArm']-q['RightArm'],q['Neck']-q['Hips'])
 H=basis(p['LeftUpLeg']-p['RightUpLeg'],p['Spine']-p['Hips'])
 U=rot(X,lean)@torso(p);Q=swing(U,.71);D=rot(X,lean*.37)@H
 headrot=rot(Z,(9*math.sin(phase) if num in (0,1) else 0))@rot(X,-4+lean*.22+2.4*math.sin(phase))@swing(U,.78)
 hip=(p['Hips']-np.array([0,0,.96]))*.83+np.array([0,0,.837])
 if special:
  U=rot(X,lean)@rot(Z,(-18+14*b if num==13 else 0));D=I.copy();Q=swing(U,.6)
  headrot=rot(Z,9*b if num==13 else 0)@rot(X,(-12 if num==12 else 0)+lean*.34)
  hip=np.array([0.,0.,.148 if num==12 else .785 if num==13 else .78])
  if num==12:hip[2]+=.005*b
  if num==13:hip[2]-=.064*bump(t,.1,.47,.89)
  if num==15:
   U=rot(X,lean)@rot(Z,-22+44*bump(t,.28,.49,.85))
   Q=swing(U,.71);hip[1]=-.095*bump(t,.35,.54,.82);hip[2]-=.062*bump(t,.35,.54,.82)
   headrot=rot(X,lean*.28)
  lag=np.array([0.,.018 if num==13 else .006,0.])
 targets={}
 # Establish available reach before solving either knee, preserving both lengths.
 limit=1.e3
 for side in limbs:
  A,K,L,O=[M[side+n] for n in ['UpLeg','Leg','Foot','ToeBase']]
  lids=limbs[side][1]
  ankle,foot=contact(1 if special else num,i,side,p,L,O,V[labels[side[0]+'_leg']][V[labels[side[0]+'_leg'],2]<.115])
  sg=1 if side=="Left" else -1
  if num==12:
   ankle=hip+[-.09*sg,-.30,-.118+.024*sg];foot=rot(Z,-sg*90)@rot(X,22)
  if num==13:
   foot=rot(Z,sg*9-8)@rot(Z,-np.degrees(np.arctan2(O[0]-L[0],L[1]-O[1])))
   ankle[:2]=[.020*sg,-.156*sg-.025]
  if num==14:
   ankle=hip+[.43*sg,-.136,-.483+.042*b];foot=rot(Z,sg*12)@rot(X,21)
  targets[side]=ankle,foot
  h=D@(A-pel)
  horizontal=np.linalg.norm((ankle-hip-h)[:2])
  reach=np.linalg.norm(A-K)+np.linalg.norm(K-L)-.002
  limit=min(limit,ankle[2]-h[2]+math.sqrt(max(0,reach**2-horizontal**2)))
 # Smooth minimum to avoid hyperextension snaps.
 desired=hip[2]-.014
 if num in (9,10):desired+=shift[2]*.75
 if num==11:desired-=.16*bump(i,4,49,95)
 if num not in (12,14):hip[2]=.5*(limit+desired-math.hypot(limit-desired,.021))
 spine=hip+Q@(chest-pel);top=spine+U@(neck-chest)
 def place(v,m,c,t):return (v-c)@m.T+t
 def upper(v):return place(v,U,chest,spine)
 def lower(v):return place(v,D,pel,hip)
 def head(v):return place(v,headrot,neck,top)
 def bone(name,c,r):
  if track is not None:track[name]=np.column_stack([r,c])
 bone('Hips',hip,D);bone('Spine',hip,Q);bone('Chest',spine,U);bone('Head',top,headrot)
 z=V[:,2];body=comb(lower(V),upper(V),ramp(z,.91,1.225))
 body=comb(body,head(V),ramp(z,1.333,1.405))
 hair=head(HA);orn=head(HB);face=head(FACE)
 delay=lag*.42+.014*wave(.155)*U[:,0]
 hair+=ramp(HA[:,2],1.55,1.635)[:,None]*delay*.36
 hair+=ramp(HA[:,2],1.487,1.38)[:,None]*(.75*delay+.05*(torso(old)-U)[:,0])
 orn+=ramp(HB[:,2],1.50,1.416)[:,None]*delay*.12
 back=place(BACK,U@rot(Y,52)@rot(X,13),[-.062,.02,1.036],upper(np.array([-.06,.103,1.058])))
 sleeves=[];feet=[];legs=[]
 for side,sign in [('Right',-1),('Left',1)]:
  ids,lids=limbs[side]
  S,E,T,A,K,L,O=[M[side+n] for n in ['Arm','ForeArm','Hand','UpLeg','Leg','Foot','ToeBase']]
  # Segment lengths are inherited from R11B, rotations and clavicular elevation from TC.
  ae=p[side+'ForeArm']-p[side+'Arm'];et=p[side+'Hand']-p[side+'ForeArm']
  if special:
   ae,et,hand=command(i/lengths[num],sign) if num==15 else arms(num,i/lengths[num],sign,b)
   ae=U@ae;et=U@et
  if num==11:
   # Open the arms along the ground plane during the fall.
   lay=ramp(i,62,119)
   ae=comb(unit(ae),unit([sign*.162,.105,-.132]),lay)
   et=comb(unit(et),unit([sign*.096,.015,-.147]),lay)
  medial=neck+[sign*.021,.006,-.045];base=upper(medial)
  local=U.T@unit(ae)
  elevation=ramp(local[2],-.67,.84)
  clav=U@rot(Z,sign*local[1]*10)@rot(Y,-sign*(16*elevation-2))
  s=base+clav@(S-medial)
  bone(side+'Clavicle',base,clav)
  u=aim(U@(E-S),ae)@U;v=aim(u@(T-E),et)@u
  e=s+u@(E-S);t=e+v@(T-E)
  if special:
   B=aim(v@(-Z),U@hand)@v
   if sign<0:sword=blade_board(BLADE,W) if num==13 else np.zeros_like(BLADE)
  elif sign==-1:
   d=unit(p['tip']-p['RightHand'])
   if num==11:d=unit(comb(d,unit([-.7,.016,.43]),lay))
   axis=unit(p['hand_r_wep']-p['RightHand'])
   # Reduce wrist roll by matching the palm to the forearm projected off the blade.
   guide=unit(et)
   radial=unit(guide-d*(guide@d))
   axis=unit(axis*.34+radial*.66)
   B=basis(d,unit(np.cross(d,axis)))@basis(W[:3,1],np.cross(W[:3,1],W[:3,3]-T)).T
   sword=place(BLADE,B,T,t)
  else:
   B=aim(v@(-Z),p['LeftHandMiddle1']-p['LeftHand'])@v
   if num==11:B=aim(B@(-Z),comb(B@(-Z),unit(et),lay))@B
  bone(side+'Arm',s,u);bone(side+'ForeArm',e,v);bone(side+'Hand',t,B)
  a=V[ids];zz=a[:,2]
  h=a.copy()
  if sign==-1 and not special:
   w=np.isin(ids,labels['R_arm']);h[w]=comb(h[w],G[ids[w]],ramp(zz[w],.88,.847))
   # Flex pads toward the elliptical hilt in the socket frame.
   rel=(h-W[:3,3])@W[:3,:3]
   rho=np.linalg.norm(rel[:,[0,2]],axis=1)
   grip=ramp(zz,.858,.828)*w
   scale=1-grip*np.clip((rho-.016)/np.maximum(rho,.001),0,.16)
   rel[:,[0,2]]*=scale[:,None]
   h[w]=(rel@W[:3,:3].T+W[:3,3])[w]
  arm=comb(place(a,u,S,s),place(a,v,E,e),ramp(zz,1.1,1.013))
  # Quaternion interpolation around the wrist, preserving cuff volume through twist.
  amount=ramp(zz,T[2]+.066,T[2]-.031)
  delta=Rotation.from_matrix(v.T@B).as_rotvec()
  curved=Rotation.from_rotvec(amount[:,None]*delta).apply(h-T)@v.T+t
  body[ids]=comb(arm,curved,ramp(zz,T[2]+.086,T[2]+.064))
  sleeves.append(sleeve(s,e))
  # Follow the shoulder cap without dragging the chest panel across the torso.
  mask=ramp((V[:,0]+.057)*sign,.087,.153)*ramp(z,1.136,1.214)*ramp(z,1.361,1.30)
  mask[ids]=0
  cap=ramp((V[:,0]+.057)*sign,.068,.138)*ramp(z,1.163,1.245)*ramp(z,1.354,1.31)
  cap[ids]=0
  body=comb(body,place(V,clav,medial,base),cap)
  mask*=.80*ramp(z,1.327,1.244)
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
  ankle,foot=targets[side]
  pole=p[side+'Leg']-p[side+'UpLeg']
  guide=np.array([sign,-.64,.02]) if num==12 else np.array([sign*.35,-1,0]) if num==14 else .25*pole+foot@[0,-.28,0]
  knee=knee_solve(hip0,ankle,np.linalg.norm(K-A),np.linalg.norm(L-K),guide)
  ua=aim(D@(K-A),knee-hip0)@D;la=aim(ua@(L-K),ankle-knee)@ua
  bone(side+'UpLeg',hip0,ua);bone(side+'Leg',knee,la);bone(side+'Foot',ankle,foot)
  a=V[lids];zz=a[:,2]
  thigh=comb(place(a,ua,A,hip0),place(a,la,K,knee),ramp(zz,.503,.36))
  body[lids]=comb(thigh,place(a,foot,L,ankle),ramp(zz,.183,.121))
  feet.append(body[lids,2].min());legs.append((hip0,knee,ankle))
 # The sewn side, front and back panels ride separate leg envelopes.
 skip=np.concatenate([*sum([list(u) for u in limbs.values()],[]),C[2],C[3]])
 ids=np.where((z<.884)&~np.isin(np.arange(len(z)),skip))[0]
 skirtframe=basis(D[:,0],Z)
 panel,body[ids]=cloth(legs,hip,skirtframe,ids,i,lag,wave,phase,num)
 for j,side in enumerate(['Right','Left']):
  lids=limbs[side][1];v=body[lids]
  # Keep the invisible upper cut edge underneath the overlapping lining.
  rel=(v-hip)@skirtframe
  rel[:,:2]*=1-.24*ramp(V[lids,2],.27,.45)[:,None]
  body[lids]=hip+rel@skirtframe.T
 if num in (12,14):
  seated(num,body,ids,V,pel,hip,panel,shift)
  for fl in [C[2],C[3]]:
   if num==12:
    body[fl,1]+=.22*ramp(V[fl,2],.86,.18)
    body[fl,2]=np.maximum(.012,body[fl,2])
 if num==13:
  for fl in [C[2],C[3],ids]:
   w=ramp(V[fl,2],.83,.1)
   body[fl,1]+=.31*w;body[fl,2]+=.15*w
 pos=[body,hair,orn,face,back,sword,*sleeves,panel]
 floor=0
 if num==7:shift[2]+=.42*bump(i/143,.11,.43,.77)
 if num in (9,10,11):shift[2]=0
 if num==8:shift[2]+=.205*bump(i/lengths[num],.025,.25,.49)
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
  minz+=(center[2]-.185-minz)*ramp(fall,49,89)
  minz=minz*ramp(fall,45,85)+min(pos[0][li,2].min() for _,li in limbs.values())*(1-ramp(fall,45,85))
  for vtx in pos:vtx[:,2]-=minz
  # Rigid blade and grasp throughout the landing. Let the elbows lead the wrists.
  land=ramp(i/151,.56,.82)
  drops={}
  for side in limbs:
   ids=limbs[side][0]
   hand=ids[V[ids,2]<.855]
   low=pos[0][hand,2].min()
   if side=='Right':low=min(low,pos[5][:,2].min())
   drop=min(low-.005,land*(low-.009))
   drops[side]=drop
   pos[0][ids,2]-=drop*ramp(V[ids,2],1.09,.887)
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
  for j in [4,8]:pos[j][:,2]*=1-.7*settle
  fabric=ramp(V[:,2],.91,.38)
  for ids,_ in limbs.values():fabric[ids]=0
  pos[0][:,2]*=1-.72*settle*fabric
 else:
  for vtx in pos:
   if vtx is not sword:vtx[:,2]=np.maximum(vtx[:,2],.003)
 if num==15:pos[5]=flying_sword(i/lengths[num],BLADE,W)
 if num==13:
  R=rot(X,5*b)@rot(Y,12*math.sin(phase+.45))
  pos=[v@R.T+[.23*b,0,.45+.16*math.sin(phase*2)] for v in pos]
 if num==14:
  from stag import gallop
  deer,seat=gallop(i)
  pos=[v+seat-hip for v in pos]+[deer]
 if num in (12,14):pos[5]=np.empty((0,3))
 if num==7:
  q=rot(Z,360*ramp(i/143,.14,.71))
  pos=[v@q.T for v in pos]
 if track is not None:
  for name,m in track.items():
   m[:,3]+=shift
   if fall:m[:,:3]=q@m[:,:3];m[:,3]=q@(m[:,3]-center)+center-[0,0,minz]
   if fall and name.endswith('Hand'):m[2,3]-=drops[name[:-4]]
   if fall and name=='Head':m[2,3]-=drop
   if num==7:m[:]=q@m
   if num==13:
    m[:]=R@m;m[:,3]+=[.23*b,0,.45+.16*math.sin(phase*2)]
   if num==14:m[:,3]+=seat-hip
 return pos
