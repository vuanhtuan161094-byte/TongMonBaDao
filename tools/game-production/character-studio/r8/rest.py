import hashlib
from pathlib import Path
assert hashlib.sha256(Path('r6/components.json').read_bytes()).hexdigest()=='c14e3e3e15edb153150df90c971278157902297ee2051315e790e0232688e6a5'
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

mask=bpy.data.images.load(str(Path('r4/textures/body_skin_mask.png').resolve()))
W,H=mask.size;px=np.empty(W*H*4,'f');mask.pixels.foreach_get(px);px=px.reshape(H,W,4)[:,:,0]
uv=m.data.uv_layers.active.data
groups={k:set() for k in ['mask','cloth','legs','trim','uncertain']}
bits={}
for face in m.data.polygons:
 u,v=np.mean([uv[j].uv[:] for j in face.loop_indices],0)
 bits[face.index]=px[int(v*H)%H,int(u*W)%W]
skinids=set(i for f in m.data.polygons if bits[f.index]>.1 for i in f.vertices)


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

islands=list(clusters(skinids))
def island(i):return next(v for v in islands if i in v)
left=set(island(3664)+island(1395))
assert len(left)==205
rest=np.array([v.co[:] for v in m.data.vertices])
# Keep the diagnostic entirely separate. No combat action or driven cloth on this armature.
for o in list(s.objects):
 if o.hide_render or o==w:bpy.data.objects.remove(o,do_unlink=True)
for o in s.objects:
 if o.type=='MESH' and o.data.shape_keys:o.shape_key_clear()
r.animation_data_clear();r.location=(0,0,0)
for joint in r.pose.bones:
 for constraint in list(joint.constraints):joint.constraints.remove(constraint)
for p in r.pose.bones:p.matrix_basis=M.Identity(4)
bpy.context.view_layer.update()
bpy.context.view_layer.objects.active=r;r.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
E=r.data.edit_bones
record={}
def fit(n,start,end):
 eb=E[n];record[n]=dict(old=list(eb.head),proposed=list(start),change_mm=round((V(start)-eb.head).length*1000,1))
 eb.use_connect=False;eb.head=start;eb.tail=end
for n in list(E):
 if n.name.startswith(('upperFit','foreFit','leg.','calf.','boot.','grasp.','hand_target','foot_target','elbow_pole','knee_pole')):E.remove(n)
hips=(-.059,-.075,.83);sp=(-.057,-.068,.98);ch=(-.057,-.065,1.12);neck=(-.06,-.067,1.298)
fit('pelvis',hips,sp);fit('spine',sp,ch);fit('chest',ch,neck);fit('neck',neck,(-.06,-.06,1.41))
for side,shoulder,elbow,wrist,fingers,hip,knee,ankle,toe in [
 ('R',(-.18,-.041,1.242),(-.191,-.028,1.055),(-.235,-.072,.887),(-.245,-.085,.789),(-.109,-.072,.83),(-.089,-.052,.432),(-.066,-.041,.096),(-.115,-.139,.042)),
 ('L',(.079,-.055,1.241),(.083,-.055,1.055),(.115,-.118,.904),(.103,-.123,.8),(-.012,-.112,.83),(-.018,-.131,.43),(-.026,-.117,.093),(-.007,-.218,.045))]:
 for n,u,v in [('clavicle',(-.058,-.065,1.248),shoulder),('upper_arm',shoulder,elbow),('forearm',elbow,wrist),('hand',wrist,fingers),('thigh',hip,knee),('shin',knee,ankle),('foot',ankle,toe)]:
  fit(n+'.'+side,u,v)
 t=E.new('toe.'+side);t.head=toe;t.tail=V(toe)+V((0,-.031,-.01));t.parent=E['foot.'+side]
bpy.ops.object.mode_set(mode='OBJECT');b=r.pose.bones
def smooth(t):
 t=min(1,max(0,t));return t*t*(3-2*t)
def weights(i,weights):
 for g in list(m.data.vertices[i].groups):m.vertex_groups[g.group].remove([i])
 for name,val in weights.items():
  if val>1e-7:(m.vertex_groups.get(name) or m.vertex_groups.new(name=name)).add([i],val,'REPLACE')
for side,arm in [('L',left),('R',set(c[1]['idx']))]:
 for i in arm:
  z=rest[i,2]
  if side=='R' and z<.86:continue
  t=smooth((z-(.868 if side=='L' else .86))/.067);a=smooth((z-1.017)/.08)
  weights(i,{'hand.'+side:1-t,'forearm.'+side:t*(1-a),'upper_arm.'+side:t*a})
 for i in legs[side]+soles[side]+sum([c[k]['idx'] for k in ([10,42,50] if side=='L' else [5,9,22,41,43,56,57,79])],[]):
  x,y,z=rest[i];a=smooth((z-.12)/.09);k=smooth((z-.36)/.15)
  t=smooth(((-.185 if side=='L' else -.104)-y)/.036)
  weights(i,{'toe.'+side:t*(1-a),'foot.'+side:(1-t)*(1-a),'shin.'+side:a*(1-k),'thigh.'+side:k*a})
# Separate source assignments. Unresolved surfaces stay explicit rather than filling the body.
labels={}
for name,ids in [('R_arm',c[1]['idx']),('L_arm',list(left)),('R_leg',legs['R']+soles['R']),('L_leg',legs['L']+soles['L']),('cloth_and_trim',cloth),('wrist_ornaments',sum([c[k]['idx'] for k in (4,6,15,16,17,18,19,40,47,83,84,85)],[]))]:
 labels[name]=sorted(ids)
 vg=m.vertex_groups.new(name='review_'+name);vg.add(ids,1,'REPLACE')
labels['skin_mask_only']=sorted(skinids)
labels['unclassified_vertices']=sorted(set(range(len(rest)))-set(sum(labels.values(),[])))
Path('regions.json').write_text(json.dumps(labels))
for p in b:p.rotation_mode='QUATERNION'
# Pose tests on each limb independently, world X flexion around the local joint.
s.frame_start=1;s.frame_end=9;s.render.fps=1
tests=['forearm.L','forearm.R','shin.L','shin.R','hand.L','hand.R','foot.L','foot.R']
def isolate(k):
 for name in tests:
  q=b[name].bone.matrix_local.to_quaternion()
  ang={'forearm':-55,'shin':55,'hand':-25,'foot':20}[name.split('.')[0]] if name==k else 0
  b[name].rotation_quaternion=q.inverted()@Q((1,0,0),math.radians(ang))@q
 bpy.context.view_layer.update()
check={}
for fi,k in enumerate(['rest']+tests,1):
 isolate(k);a=points(m)
 for name in tests:b[name].keyframe_insert('rotation_quaternion',frame=fi,group=name)
 if fi==1:baseline=a;continue
 side=k[-1];opp='R' if side=='L' else 'L';part='arm' if k.split('.')[0] in ['hand','forearm'] else 'leg'
 disp=np.linalg.norm(a-baseline,axis=1)*1000
 check[k]=dict(frame=fi,own_peak=float(max(disp[labels[side+'_'+part]])),opposite_peak=float(max(disp[labels[opp+'_'+part]])))
for fc in r.animation_data.action.fcurves:
 for p in fc.keyframe_points:p.interpolation='CONSTANT'
s.frame_set(1);s.render.fps=1
print(check,flush=True)
Path('rest_audit.json').write_text(json.dumps(dict(joints=record,tests=check),indent=2))
bpy.ops.wm.save_as_mainfile(filepath=str(Path('R8-Fit.blend').resolve()),compress=True)
