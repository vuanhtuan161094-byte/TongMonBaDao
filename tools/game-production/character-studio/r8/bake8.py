import hashlib
from pathlib import Path
assert hashlib.sha256(Path('r6/components.json').read_bytes()).hexdigest()=='c14e3e3e15edb153150df90c971278157902297ee2051315e790e0232688e6a5'
import hashlib
assert hashlib.sha256(open('JX3-R7.blend','rb').read()).hexdigest()=='acbddc4a65506899700057852fbaf8b2c8b068bad87553c45cb4d668c5e0b52e'
import bpy, numpy as np,json,math
from mathutils import Vector as V,Matrix as M,Quaternion as Q
from pathlib import Path
s=bpy.context.scene
r=bpy.data.objects['JX3_R2_CP_Rig'];b=r.pose.bones
m=bpy.data.objects['DrawCall_0979'];c=json.load(open('r6/components.json'))[m.name]
w=next(o for o in s.objects if o.name.startswith('JX3_Auth'))
h=b['hand.R'].bone.matrix_local.copy()
s.frame_set(1)
def points(o):
 e=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
 return np.array([tuple(e.matrix_world@v.co) for v in e.data.vertices])

import bpy,json,numpy as np
m=bpy.data.objects['DrawCall_0979'];c=json.load(open('r6/components.json'))[m.name]
for z in [.72]:
 g={i:set() for i in c[0]['idx'] if m.data.vertices[i].co.z<z}
 for e in m.data.edges:
  a,b=e.vertices
  if a in g and b in g:g[a].add(b);g[b].add(a)
 out=[]
 while g:
  todo={next(iter(g))};vs=[]
  while todo:
   v=todo.pop()
   if v in g:todo.update(g.pop(v));vs.append(v)
  out.append(vs)

legs={};soles={}
for g in out:
 if len(g) not in (105,20):continue
 side='R' if np.mean([m.data.vertices[i].co.x for i in g])<-.05 else 'L'
 (legs if len(g)==105 else soles)[side]=g
cloth=[v.index for v in m.data.vertices if any(m.vertex_groups[g.group].name.startswith(('panel.','edge.')) and g.weight>0 for g in v.groups)]
leg=set(sum(legs.values(),[])+sum(soles.values(),[])+sum([c[k]['idx'] for k in [5,9,10,22,41,42,43,50,56,57,79]],[]))
from mathutils.bvhtree import BVHTree
def tris(ids):return [tuple(t.vertices) for t in m.data.loop_triangles if all(i in ids for i in t.vertices)]
tl=tris(leg);tc=tris(set(cloth))
def overlaps(a):
 x=a.tolist()
 return BVHTree.FromPolygons(x,tc,all_triangles=True).overlap(BVHTree.FromPolygons(x,tl,all_triangles=True))
b=r.pose.bones

def clusters(ids):
 g={i:set() for i in ids}
 for e in m.data.edges:
  a,b=e.vertices
  if a in g and b in g:g[a].add(b);g[b].add(a)
 while g:
  todo={next(iter(g))};vs=[]
  while todo:
   v=todo.pop()
   if v in g:todo.update(g.pop(v));vs.append(v)
  yield vs
groups=sorted(clusters(cloth),key=len,reverse=True)

from mathutils import Euler
F=range(1,81)
old=[];poses=[];handles=[]
tips={'index':[3794,3795,3796,3808,3809,3811],'middle':[3840,3841,3850,3851,3839,3852],'ring':[3783,3788,3785,3789,3784,3787],'little':[3741,3742,3743,3745,3771],'thumb':[1584,1586,1587,1589,1591]}
tree=BVHTree.FromObject(w,bpy.context.evaluated_depsgraph_get())
def contact(a):
 inv=w.matrix_world.inverted()
 def dist(i):
  p=inv@V(a[i]);near,n,_,d=tree.find_nearest(p)
  return round(d*1000*(1 if (p-near).dot(n)>0 else -1),3)
 return {k:[dist(i) for i in ids] for k,ids in tips.items()}
for f in F:
 s.frame_set(f);old.append(points(m));poses.append({p.name:p.matrix.copy() for p in b})
 handles.append(b['hand.R'].matrix.inverted()@w.matrix_world)
 if f==1:print('R7',contact(old[-1]))
old=np.array(old)
assert max((a.translation-handles[0].translation).length for a in handles)<.0001
local=handles[0].copy()
local.translation=V((.020,.078,.002))
# Geometry and chain centers in the palm coordinate system in mm.
chains={
 'index':[(-4,79,-15),(2,104,-14),(14,121,-13),(29,134,-13)],
 'middle':[(-5,79,2),(2,102,2),(21,119,3),(43,127,3)],
 'ring':[(-4,76,17),(0,99,17),(15,116,17),(35,123,15)],
 'little':[(0,72,31),(2,92,31),(16,107,32),(34,112,29)],
 'thumb':[(10,52,-30),(13,74,-34),(16,96,-31)]}
# Relative flexion for each joint. Keep the same cut and wrist orientation.
curl={'index': [-0.5084655845910864, -0.8949795587410061, -0.7536960000101346], 'middle': [-0.4089512948294699, -0.8488805870256235, -0.964086387450084], 'ring': [-0.6236215419514898, -0.6897428465098985, -0.8609804327569724], 'little': [-0.738859851505812, -0.7974279006913754, -0.7804215948914638], 'thumb': [-0.00132779879494066, -0.21793083299006344]}
bones=[]
bpy.context.view_layer.objects.active=r;r.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
E=r.data.edit_bones
def add(name,x,y,parent,deform=True):
 t=E.new(name);t.head=x;t.tail=y;t.parent=E[parent];t.use_deform=deform;bones.append(name);return name
for n,chain in chains.items():
 parent='hand.R'
 for j,(x,y) in enumerate(zip(chain,chain[1:])):
  parent=add(n+str(j)+'.R',h@(V(x)*.001),h@(V(y)*.001),parent)
# Separate the true grip from the authored sword origin.
E['hilt.R'].head=h@local.translation;E['hilt.R'].tail=h@(local@V((0,.08,0)))
el=V((-.191,-.028,1.055));wrist=V((-.232,-.075,.887))
add('upperFit.R',E['upper_arm.R'].head,el,'upper_arm.R')
add('foreFit.R',el,wrist,'forearm.R')
for name,x,y in [('loop',(-.097,.001,1.563),(-.152,.016,1.528)),('pin',(-.07,0,1.56),(-.075,.01,1.652)),('dropR',(-.123,-.079,1.461),(-.124,-.079,1.378)),('dropL',(.003,-.079,1.461),(.004,-.079,1.378))]:
 add(name,x,y,'head')
bpy.ops.object.mode_set(mode='OBJECT')
b=r.pose.bones
def bind(o,i,weights):
 v=o.data.vertices[i]
 for g in list(v.groups):o.vertex_groups[g.group].remove([i])
 for n,t in weights.items():
  if t>1e-6:
   group=o.vertex_groups.get(n) or o.vertex_groups.new(name=n)
   group.add([i],float(t),'REPLACE')
def smooth(t):
 t=max(0,min(1,t));return t*t*(3-2*t)
def pose(n,mat,f=None):
 pb=b[n];pb.matrix=mat
 if f is not None:
  pb.keyframe_insert('location',frame=f,group=n);pb.keyframe_insert('rotation_quaternion',frame=f,group=n)
def around(p,q):return M.Translation(p)@q.to_matrix().to_4x4()@M.Translation(-p)
# Assign weights along each digit, including coincident UV seams.
fingerids=[]
for i in c[1]['idx']:
 v=m.data.vertices[i];x,y,z=np.array(h.inverted()@v.co)*1000
 if y<40:
  t=smooth((y+35)/55);a=smooth((v.co.z-1.017)/.08)
  bind(m,i,{'hand.R':t,'foreFit.R':(1-t)*(1-a),'upperFit.R':(1-t)*a})
  continue
 if (z<-27 or (z<-22 and x>10)) and y<101:n='thumb'
 elif z<-5:n='index'
 elif z<10:n='middle'
 elif z<25:n='ring'
 else:n='little'
 chain=chains[n];weights={};last='hand.R'
 for j,joint in enumerate(chain[:-1]):
  t=smooth((y-joint[1]+7)/14)
  weights[last]=1-t
  last=n+str(j)+'.R'
  if t<1:break
 weights[last]=t
 bind(m,i,weights)
 if y>45:fingerids.append(i)
for k in (6,15,19,47,85):
 for i in c[k]['idx']:
  t=smooth((.923-m.data.vertices[i].co.z)/.06)
  bind(m,i,{'foreFit.R':1-t,'hand.R':t})
for n,chain in chains.items():
 for j,angle in enumerate(curl[n]):
  name=n+str(j)+'.R';rot=Q(h.to_3x3().col[2].normalized(),angle)
  localq=b[name].bone.matrix_local.to_quaternion()
  b[name].rotation_quaternion=localq.inverted()@rot@localq
hair=bpy.data.objects['DrawCall_0908'];hc=json.load(open('r6/components.json'))[hair.name]
for k,n in [(1,'loop'),(2,'loop'),(3,'loop'),(5,'loop'),(13,'dropL'),(14,'dropR'),(15,'pin')]:
 for i in hc[k]['idx']:
  p=hair.data.vertices[i].co
  t=1 if n.startswith('drop') else smooth((p-b[n].bone.head_local).length/.086)
  bind(hair,i,{'head':1-t,n:t})
# Drive head accessories with damped inertial lag, calculated in head coordinates.
ang=np.unwrap(np.array([list(p['head'].to_euler()) for p in poses]),axis=0)
lag=np.zeros((4,3));vel=lag.copy()
for f in F:
 s.frame_set(f);p=poses[f-1];hand=p['hand.R']
 for name,base,x,y in [('upperFit.R','upper_arm.R',p['upper_arm.R'].translation,p['forearm.R'].translation),('foreFit.R','forearm.R',p['forearm.R'].translation,hand.translation)]:
  t=b[name];d=p[base].to_quaternion()@b[base].bone.matrix_local.to_quaternion().inverted()
  q=d@t.bone.matrix_local.to_quaternion()
  q=(q@V((0,1,0))).rotation_difference(y-x)@q
  pose(name,M.Translation(x)@q.to_matrix().to_4x4(),f)
 w.location=hand@local.translation;w.keyframe_insert('location',frame=f)
 dv=ang[f-1]-ang[max(0,f-2)]
 for k,n in enumerate(['loop','pin','dropR','dropL']):
  vel[k]=.71*vel[k]-.125*lag[k]-dv*([.44,.13,.88,.84][k])
  lag[k]+=vel[k];a=np.clip(lag[k],-.25,.25)
  q=Euler((a[0]+a[2]*.4,a[1]-a[2]*.6,a[2]*.5)).to_quaternion()
  l=b[n].bone.matrix_local.to_quaternion()
  b[n].rotation_quaternion=l.inverted()@q@l;b[n].keyframe_insert('rotation_quaternion',frame=f,group=n)
s.frame_set(1);bpy.context.view_layer.update()
print('pre',contact(points(m)))

# Precompute in posed coordinates. Complementary support directions for the side panels.
import numpy as np
def solve(old,cloth,groups,legs,rest,ov):
 a=old.copy()
 mapped={v:g[0] for g in groups for v in g}
 dirs={34:-1,1753:-1,1884:-1,1840:-1,1861:-1,60:1,1779:1,1058:1,2916:1,572:1,2162:1}
 strength=np.zeros((80,len(rest),3))
 for f in range(80):
  p=old[f]
  left=p[legs['L']];right=p[legs['R']]
  yaw=left[:,:2].mean(0)-right[:,:2].mean(0)
  yaw=yaw/np.linalg.norm(yaw)
  # Use the lateral direction from actual posed legs. The panel should stay on its own side.
  for key,side in dirs.items():
   ids=next(i for i in groups if i[0]==key)
   verts=left if side>0 else right
   for i in ids:
    z=p[i,2];mask=np.abs(verts[:,2]-z)<.11
    if not sum(mask):continue
    center=verts[mask,:2].mean(0)
    d=side*yaw
    along=(p[i,:2]-center)@d
    out=max(0,.095-along)
    strength[f,i,:2]=out*d
 # support envelopes for front and train
  for key,sign in [(94,1),(2976,1),(183,-1),(3111,-1)]:
   ids=next(i for i in groups if i[0]==key)
   for i in ids:
    z=p[i,2];d=sign*np.array([-yaw[1],yaw[0]])
    for verts in [left,right]:
     mask=np.abs(verts[:,2]-z)<.11
     if not sum(mask):continue
     sep=p[i,:2]-verts[mask,:2].mean(0)
     if abs(sep@yaw)<.235:
      v=np.clip((.235-abs(sep@yaw))/.09,0,1)*max(0,.104-sep@d)
      if v>strength[f,i,:2]@d:strength[f,i,:2]=v*d
  # Extra lead through the crossover, where sparse long triangles bridge the two knees.
  for key,sign in [(94,1),(2976,1),(183,-1),(3111,-1)]:
   ids=next(i for i in groups if i[0]==key)
   gain=np.exp(-((f-36.5)/5.0)**2)
   for i in ids:
    strength[f,i,:2]+=gain*np.clip((.72-rest[i,2])/.31,0,1)*(.13 if sign==1 else .06)*sign*np.array([-yaw[1],yaw[0]])
 # Couple matching trims to the nearest original sheet vertex.
 main=[i for g in groups if g[0] in list(dirs)+[94,2976,183,3111] for i in g]
 for g in groups:
  if len(g)>6 or g[0]==3672:continue
  for i in g:
   j=main[np.argmin(np.linalg.norm(rest[main]-rest[i],axis=1))]
   strength[:,i]=strength[:,j]
 for _ in range(4):
  strength[1:-1]=.25*strength[:-2]+.5*strength[1:-1]+.25*strength[2:]
 return old+strength

rest=np.array([v.co[:] for v in m.data.vertices])
data=solve(old,cloth,groups,legs,rest,None)
print('solved',flush=True)
def arr():
 a=np.empty(len(rest)*3,dtype=np.float32)
 m.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.vertices.foreach_get('co',a)
 return a.reshape(-1,3).astype(float)
base=m.shape_key_add(name='Basis',from_mix=False)
probe=m.shape_key_add(name='probe',from_mix=False)
def setkey(key,a):key.data.foreach_set('co',a.astype('f').ravel());m.data.update()
def delta_for(delta,baseline,ids):
 cols=[]
 for vec in np.eye(3)*.01:
  setkey(probe,rest+vec);probe.value=1;bpy.context.view_layer.update()
  cols.append((arr()[ids]-baseline[ids])/.01)
 probe.value=0;bpy.context.view_layer.update()
 return np.linalg.solve(np.stack(cols,axis=2),delta[ids,:,None])[:,:,0]
assert np.allclose(m.matrix_world,np.eye(4))
# One corrective for the held grasp in bind space. Evaluate distances on the actual sword triangles.
s.frame_set(1)
# Solve the grasp against cross sections of the actual double-tapered grip.
def fit(start):
 inv=w.matrix_world.inverted()
 ids=c[1]['idx']
 unique,first,idx=np.unique(np.round(start[ids],5),axis=0,return_index=True,return_inverse=True)
 idx=idx.flatten()
 points0=np.array([inv@V(start[ids[i]]) for i in first])*1000
 lookup=dict(zip(ids,idx))
 p=points0.copy()
 for i,t in {1584:(24,31,-9),1586:(16,28,-4),1587:(20,34,3),1581:(-4,28,-19),1583:(9,32,-19),1585:(-6,38,-12),1588:(1,45,-15)}.items():
  p[lookup[i]]=t
 tri=np.array([[lookup[i] for i in t] for t in tris(set(ids))])
 tri=tri[(p[tri,1].max(1)>-52)&(p[tri,1].min(1)<55)]
 # Grip section from mesh vertices. Resolve hand edges as well as endpoints.
 uv=np.array([[i/16,j/16,(16-i-j)/16] for i in range(17) for j in range(17-i)])
 loops=np.array([[w.data.vertices[i].co[:] for i in section] for section in [[266,265,264,267],[262,261,260,263],[253,256,257,254]]])*1000
 def section(y):
  frac=np.clip(np.abs(y)/np.where(y>0,64.5,69),0,1)
  return loops[1][:,[0,2]][None,:,:]*(1-frac[:,None,None])+loops[np.where(y>0,2,0)][:,:,[0,2]]*frac[:,None,None]
 def signed(x):
  sec=section(x[:,1])
  edges=np.roll(sec,-1,axis=1)-sec
  n=edges[:,:,[1,0]]*np.array([1,-1])
  n/=np.linalg.norm(n,axis=2)[:,:,None]
  return ((x[:,None,[0,2]]-sec)*n).sum(2),n
 for step in range(65):
  v=(uv@p[tri]).reshape(-1,3)
  sd,ns=signed(v);d=sd.max(1)
  near=d.reshape(-1,len(uv)).argmin(1)+np.arange(len(tri))*len(uv)
  gap=d[near]
  if min(gap)>.56:break
  bad=gap<.75
  q=near[bad];coeff=uv[q%len(uv)]
  normal=ns[q,sd[q].argmax(1)]
  push=np.minimum(3,.9-gap[bad])[:,None]*normal
  delta=np.zeros((len(p),2));weight=np.zeros(len(p))
  for j in range(3):
   np.add.at(delta,tri[bad,j],push*coeff[:,j,None])
   np.add.at(weight,tri[bad,j],coeff[:,j]**2)
  p[:,[0,2]]+=.34*delta/np.maximum(weight,.45)[:,None]
 print('solver',min(gap),np.max(np.linalg.norm(p-points0,axis=1)))
 result=start.copy()
 for i in ids:
  result[i]=w.matrix_world@V(p[lookup[i]]*.001)
 return result

start=arr();target=fit(start)
fingerids=c[1]['idx']
# Rotate the decorative two-sided pendant card about its guard mount, clear of the fist.
w.shape_key_add(name='Basis',from_mix=False)
swing=w.shape_key_add(name='Pendant_swing',from_mix=False)
pivot=w.data.vertices[226].co.copy()
for i in range(224,232):
 swing.data[i].co=pivot+Q((0,0,1),-1.12)@(w.data.vertices[i].co-pivot)
for f in F:
 swing.value=.93+.06*math.sin(f*.19);swing.keyframe_insert('value',frame=f)
s.frame_set(1)
corr=rest.copy();corr[fingerids]+=delta_for(target-start,start,fingerids)
k=m.shape_key_add(name='Hilt_pad_contact',from_mix=False);setkey(k,corr);k.value=1
bakes=[];s.frame_set(1)
print('fingers',contact(points(m)),flush=True)
for f in F:
 s.frame_set(f);orig=arr();delta=data[f-1]-orig
 a=rest.copy();a[cloth]+=delta_for(delta,orig,cloth)
 bakes.append(a)
m.shape_key_remove(probe)
for f,a in enumerate(bakes,1):
 key=m.shape_key_add(name='Hem_%02d'%f,from_mix=False);setkey(key,a)
 for i in [f-1,f,f+1]:
  key.value=float(i==f);key.keyframe_insert('value',frame=i)
for fc in m.data.shape_keys.animation_data.action.fcurves:
 for kp in fc.keyframe_points:kp.interpolation='LINEAR'
s.frame_set(1);r.animation_data.action.name='R8_TC_Strike_contact';w.animation_data.action.name='R8_Sword'
s.render.use_persistent_data=True
bpy.ops.wm.save_as_mainfile(filepath=str(Path('R8.blend').resolve()),compress=True)
print('saved',flush=True)
