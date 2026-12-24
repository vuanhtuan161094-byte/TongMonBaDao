"""Measure the existing R8-Fit control skeleton. Does not save or modify the input."""
import bpy,numpy as np,csv,json,math,hashlib
from pathlib import Path
from mathutils import Quaternion,Matrix
assert hashlib.sha256(Path(bpy.data.filepath).read_bytes()).hexdigest()=='8f77e7c19de694dbedf09f5a1e774fd43589d55fd1763df15a934f9268f18d0d'
s=bpy.context.scene;s.frame_set(1)
r=bpy.data.objects['JX3_R2_CP_Rig'];r.animation_data_clear()
bones=r.pose.bones;assert len(bones)==50
for p in bones:p.matrix_basis=Matrix.Identity(4)
meshes=sorted([o for o in s.objects if o.type=='MESH'],key=lambda o:o.name)
body='DrawCall_0979'
def coords():
 bpy.context.view_layer.update()
 dep=bpy.context.evaluated_depsgraph_get()
 res={}
 for o in meshes:
  m=o.evaluated_get(dep);v=np.empty(3*len(m.data.vertices),dtype=np.float32);m.data.vertices.foreach_get('co',v)
  tr=np.array(r.matrix_world.inverted()@m.matrix_world)
  res[o.name]=(v.reshape(-1,3)@tr[:3,:3].T+tr[:3,3])*1000
 return res
base=coords();a=base[body];reg=json.load(open('../regions.json'))
for t,sg in [('R',-1),('L',1)]:
 reg[t+'_cap']=np.where(((a[:,0]+55)*sg>105)&(a[:,2]>=1200)&(a[:,2]<1350))[0]
regions=['R_cap','L_cap','R_arm','L_arm','R_leg','L_leg','cloth_and_trim','wrist_ornaments']
with open('joints.csv','w',encoding='utf-8-sig',newline='') as out:
 w=csv.writer(out);w.writerow(['bone','parent','head_x_mm','head_y_mm','head_z_mm','tail_x_mm','tail_y_mm','tail_z_mm','length_mm','direct_weight_vertices','moved_including_children','peak_mm']+[m.name for m in meshes]+regions+['section_n','xy_section_offset_mm','parent_tail_distance_mm'])
 for p in bones:
  n=p.name;b=p.bone;h=np.array(b.head_local)*1000;t=np.array(b.tail_local)*1000
  moved={k:np.zeros(len(v)) for k,v in base.items()}
  q=b.matrix_local.to_quaternion()
  for ax in [(1,0,0),(0,1,0),(0,0,1)]:
   p.rotation_quaternion=q.inverted()@Quaternion(ax,math.radians(12))@q
   for k,v in coords().items():moved[k]=np.maximum(moved[k],np.linalg.norm(v-base[k],axis=1))
  p.matrix_basis=Matrix.Identity(4)
  direct=sum(1 for o in meshes if n in o.vertex_groups for v in o.data.vertices for g in v.groups if g.group==o.vertex_groups[n].index and g.weight>1e-5)
  counts=[int(sum(v>.1)) for v in moved.values()];areas=[int(sum(moved[body][reg[i]]>.1)) for i in regions]
  tag=n.split('.')[0];sect=[]
  if tag in ('forearm','hand','shin','foot','thigh'):
   ids=reg[n[-1]+('_arm' if tag in ('forearm','hand') else '_leg')]
   sect=a[ids];sect=sect[abs(sect[:,2]-h[2])<=20,:2]
  dist=round(float(np.linalg.norm((sect.min(0)+sect.max(0))/2-h[:2])),2) if len(sect)>=4 else ''
  gap=round(float((b.parent.tail_local-b.head_local).length*1000),2) if b.parent else ''
  w.writerow([n,b.parent.name if b.parent else '']+list(np.round(np.r_[h,t,b.length*1000],3))+[direct,sum(counts),round(max(float(v.max()) for v in moved.values()),3)]+counts+areas+[len(sect),dist,gap])
