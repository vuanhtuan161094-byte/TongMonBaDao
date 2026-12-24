"""Offline JX3 R7 only. Run from directory with extracted r6 and r4. No source writes."""
import bpy,numpy as np,json,hashlib
from pathlib import Path
from mathutils import Vector as V, Matrix as M, Quaternion as Q
src=Path('r6/JX3_R6_full_body_candidate.blend')
for name in [src,Path('r6/components.json')]:
 assert hashlib.sha256(name.read_bytes()).hexdigest()==json.load(open('r6/manifest.json'))['files'][name.name]['sha256']
assert hashlib.sha256(Path('r6/components.json').read_bytes()).hexdigest()=='c14e3e3e15edb153150df90c971278157902297ee2051315e790e0232688e6a5'
assert hashlib.sha256(src.read_bytes()).hexdigest()=='e9e7915e13b6cb393ab28aa583d63120907f39402aa80c1c0e5c4b6c7627cf28'
bpy.ops.wm.open_mainfile(filepath=str(src.resolve()),use_scripts=False)
s=bpy.context.scene
r=bpy.data.objects['JX3_R2_CP_Rig']
w=next(o for o in s.objects if o.name.startswith('JX3_Auth'))
update=bpy.context.view_layer.update
frames=range(1,81)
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
legs={}; soles={}
for group in out:
 if len(group) not in [105,20]:continue
 side='R' if np.mean([m.data.vertices[i].co.x for i in group])<-.05 else 'L'
 (legs if len(group)==105 else soles)[side]=group
assert sum(map(len,legs.values()))==210 and sum(map(len,soles.values()))==40
def sample():
 e=m.evaluated_get(bpy.context.evaluated_depsgraph_get())
 return np.array([tuple(e.matrix_world@v.co) for v in e.data.vertices])
def smooth(x):
 x=min(1,max(0,x));return x*x*(3-2*x)
def mat(q,p):return M.Translation(p)@q.to_matrix().to_4x4()
B=r.pose.bones
poses=[];old=[];sockets=[]
for f in frames:
 s.frame_set(f)
 poses.append({b.name:r.matrix_world@b.matrix for b in B})
 old.append(sample());sockets.append(poses[-1]['hand.R'].inverted()@w.matrix_world)
# Catch reference mismatches before changing the rig.
assert max((a.translation-sockets[0].translation).length for a in sockets)<1e-4
bpy.context.view_layer.objects.active=r;r.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
E=r.data.edit_bones
added=[]
def helper(name,head,tail,parent='root',deform=True):
 b=E.new(name);b.head=head;b.tail=tail;b.parent=E[parent];b.use_deform=deform;added.append(name)
for side in 'RL':
 for layer,z in [('panel',.44),('edge',.09)]:
  x=-.13 if side=='R' else .02
  helper(layer+'.'+side,(x,-.07,z),(x,-.07,z+.1))
# Correct the left boot bind in the asymmetric posed mesh without moving rest geometry.
helper('boot.L',(-.026,-.117,.095),(-.016,-.219,.035))
helper('calf.L',(-.018,-.131,.43),(-.026,-.117,.095))
helper('leg.L',(-.018,-.105,.83),(-.018,-.131,.43))
h=E['hand.R'].matrix.copy()
helper('grasp.R',h@V((.003,.078,0)),h@V((.003,.132,0)),'hand.R')
helper('hilt.R',h@V((.021,.079,0)),h@V((.021,.079,-.08)),'hand.R',False)
bpy.ops.object.mode_set(mode='OBJECT')
B=r.pose.bones
for n in added:m.vertex_groups.new(name=n)
changed=set()
def bind(i,weights):
 v=m.data.vertices[i]
 for g in list(v.groups):m.vertex_groups[g.group].remove([i])
 assert abs(sum(weights.values())-1)<1e-5
 for name,val in weights.items():
  if val>1e-8:m.vertex_groups[name].add([i],val,'REPLACE')
 changed.add(i)
for side in 'RL':
 for i in legs[side]+soles[side]:
  z=m.data.vertices[i].co.z
  a=smooth((z-.12)/.09);b=smooth((z-.36)/.15)
  names=['foot.R','shin.R','thigh.R'] if side=='R' else ['boot.L','calf.L','leg.L']
  bind(i,dict(zip(names,[1-a,a*(1-b),a*b])))
# Reattach separate left greave components. Keep actual right outsole on the right foot.
for k in [10,42,50]:
 for i in c[k]['idx']:
  a=smooth((m.data.vertices[i].co.z-.12)/.09)
  bind(i,{'boot.L':1-a,'calf.L':a})
for k in [22,56,57]:
 for i in c[k]['idx']:bind(i,{'foot.R':1})
cloth=[]
for k in [0,2,3,7,12,23,24,51,52,53,54,58,*range(61,78),82]:
 for i in c[k]['idx']:
  x,y,z=m.data.vertices[i].co
  if z>=.79 or i in changed:continue
  cloth.append(i)
  a=smooth((.79-z)/.36);b=smooth((.44-z)/.36)
  t=smooth((x+.174)/.237)
  bind(i,{'pelvis':1-a,'panel.R':a*(1-b)*(1-t),'panel.L':a*(1-b)*t,'edge.R':a*b*(1-t),'edge.L':a*b*t})
for k in [1,19,85]:
 for i in c[k]['idx']:
  local=h.inverted()@m.data.vertices[i].co
  if local.y>.055:
   t=smooth((local.y-.055)/.042)
   bind(i,{'hand.R':1-t,'grasp.R':t})
# Right support before lift and after landing. Left foot retains in-place travel until recovery.
def lock(side,f):
 if side=='R':return 1-smooth((f-9)/8)+smooth((f-35)/8)
 return smooth((f-51)/10)
def orient(side,f):
 n='foot.'+side
 a=poses[f-1][n]
 anchor=poses[(4 if f<25 else 47) if side=='R' else 67][n]
 t=lock(side,f)
 q=a.to_quaternion().slerp(anchor.to_quaternion(),t)
 p=a.translation.lerp(anchor.translation,t)
 orig=r.data.bones['foot.R' if side=='R' else 'boot.L'].head_local
 # Align the deforming sole to ground, preserve toe clearance during swing.
 ids=soles[side]+(c[22]['idx'] if side=='R' else [])
 rot=q@r.data.bones[n].matrix_local.to_quaternion().inverted()
 height=-min((rot@(m.data.vertices[i].co-orig)).z for i in ids)
 p.z=max(height,p.z*(1-t)+height*t)
 return p,q
def key(b,f):
 b.keyframe_insert('rotation_quaternion',frame=f,group=b.name)
 b.keyframe_insert('location',frame=f,group=b.name)
def apply(n,p,q,f):
 b=B[n];b.matrix=mat(q,p);update();key(b,f)
def delta(n):return B[n].matrix.to_quaternion()@B[n].bone.matrix_local.to_quaternion().inverted()
prev={};r.animation_data.action.name='JX3_R7_contact';w.animation_data.action.name='JX3_R7_hilt'
for f in frames:
 s.frame_set(f);r.location=(0,0,0);r.keyframe_insert('location',frame=f);update()
 d=poses[f-1]
 for side in 'RL':
  a,b,e=['%s.%s'%(n,side) for n in ['thigh','shin','foot']]
  start=B[a].head.copy();end,q=orient(side,f)
  l1,l2=B[a].length,B[b].length
  u=end-start;dist=min(u.length,l1+l2-.00001);u.normalize()
  pole=d[b].translation-start;pole=(pole-u*pole.dot(u)).normalized()
  along=(l1*l1+dist*dist-l2*l2)/(2*dist)
  knee=start+along*u+pole*max(0,l1*l1-along*along)**.5
  for name,p,v in [(a,start,knee-start),(b,knee,end-knee)]:
   orig=d[name].to_quaternion()
   apply(name,p,(orig@V((0,1,0))).rotation_difference(v)@orig,f)
  apply(e,B[e].head.copy(),q,f)
  if side=='L':
   for name,ref in [('leg.L',a),('calf.L',b),('boot.L',e)]:
    apply(name,B[ref].head.copy(),delta(ref)@B[name].bone.matrix_local.to_quaternion(),f)
 # Cloth control points follow the legs with separate, damped translation and body yaw.
 yaw=delta('pelvis').to_euler('XYZ').z
 for layer,z,ref,follow in [('panel',.44,'shin',.54),('edge',.09,'foot',.36)]:
  for side in 'RL':
   name=layer+'.'+side;rest=B[name].bone.head_local
   q=Q((0,0,1),yaw*.82)
   target=B[ref+'.'+side].head.copy()
   center=B['pelvis'].head+q@(rest-B['pelvis'].bone.head_local)
   p=center.lerp(target,.87 if layer=='panel' else .86)
   p+=q@V((-.047 if side=='R' else .047,-.012,0))
   p.z=z+(.55*(target.z-z) if layer=='panel' else max(.009,.42*(target.z-.115)))
   p=prev.get(name,p).lerp(p,follow);prev[name]=p.copy()
   apply(name,p,q@B[name].bone.matrix_local.to_quaternion(),f)
 hand=B['hand.R'].matrix.copy()
 base=hand@V((.003,.078,0))
 apply('grasp.R',base,hand.to_quaternion()@Q((0,0,1),-1.03)@h.to_quaternion().inverted()@B['grasp.R'].bone.matrix_local.to_quaternion(),f)
 w.location=B['hilt.R'].head.copy();w.keyframe_insert('location',frame=f)
# Re-evaluate baked actions, including mesh vertices rather than controller positions.
new=[];grip=[]
for f in frames:
 s.frame_set(f);new.append(sample());grip.append((w.location-B['hilt.R'].head).length)
def metrics(arr):
 a=np.array(arr);result={}
 for side,i,j in [('R',1,9),('R',43,80),('L',61,80)]:
  x=a[i-1:j,soles[side],:2].mean(1)
  result[side+str(i)+'-'+str(j)]=round(float(np.linalg.norm(x-x[0],axis=1).max()*1000),3)
 result['cloth_below_zero_frames']=int((a[:,cloth,2].min(1)<-.001).sum())
 result['cloth_lowest_mm']=round(float(a[:,cloth,2].min()*1000),2)
 return result
report=dict(units='mm at 1 BU = 1 m. Sole drift is XY displacement relative to first frame of each selected support interval.',R6=metrics(old),R7=metrics(new),cloth_vertices=len(cloth),bones=len(B),reweighted=len(changed),hilt_socket_max_mm=max(grip)*1000,frames=80,fps=60)
for side in 'RL':
 ids=soles[side]+(c[22]['idx'] if side=='R' else [])
 a=np.array(new)[:,ids,2].min(axis=1)
 report['R7'][side+'_lowest_mm']=round(float(a.min()*1000),3)
assert all(abs(sum(g.weight for g in m.data.vertices[i].groups)-1)<1e-5 for i in changed)
assert np.isfinite(new).all() and len(B)==42 and max(grip)<1e-5
assert report['R7']['cloth_below_zero_frames']==0
assert max(report['R7'][k] for k in ['R1-9','R43-80','L61-80'])<1
print(report);Path('metrics.json').write_text(json.dumps(report,indent=2))
s.frame_set(1)
outpath=Path('JX3-R7.blend').resolve()
if outpath.exists():raise FileExistsError(outpath)
bpy.ops.wm.save_as_mainfile(filepath=str(outpath))
bpy.ops.wm.open_mainfile(filepath=str(outpath),use_scripts=False)
s=bpy.context.scene;m=bpy.data.objects['DrawCall_0979']
for f in frames:
 s.frame_set(f)
 assert np.allclose(new[f-1],sample(),atol=1e-5),f
print('Reopened and matched 80 frames')
