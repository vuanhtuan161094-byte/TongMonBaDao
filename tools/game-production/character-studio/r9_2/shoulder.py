import bpy,numpy as np,json,math,sys
from pathlib import Path
from mathutils import Vector as V, Quaternion as Q, Matrix as M
s=bpy.context.scene;r=bpy.data.objects['JX3_R2_CP_Rig'];b=r.pose.bones;m=bpy.data.objects['DrawCall_0979']
s.frame_set(1);r.animation_data_clear()
cam=s.camera
s.render.engine='CYCLES';s.cycles.samples=7;s.cycles.use_denoising=False;s.cycles.max_bounces=3;s.render.resolution_percentage=100;s.render.film_transparent=False;s.render.image_settings.file_format='PNG';s.render.use_persistent_data=True
s.render.resolution_x=540;s.render.resolution_y=474
labels=json.load(open('../regions.json'));rest=np.array([v.co[:] for v in m.data.vertices])
def view(angle):
 center=V((-.056,-.056,1.174));u=V((math.sin(angle),-math.cos(angle),.08)).normalized()
 cam.location=center+u*9;cam.rotation_euler=(-u).to_track_quat('-Z','Y').to_euler();cam.data.ortho_scale=.86
 return u
def test(deg,side):
 for t in 'RL':
  p=b['upper_arm.'+t];q=p.bone.matrix_local.to_quaternion()
  p.rotation_quaternion=q.inverted()@Q((0,1,0),math.radians(deg if t in side else 0)*(1 if t=='R' else -1))@q
 bpy.context.view_layer.update()
def draw(name):
 s.render.filepath=str(Path('frames',name+'.png').resolve());bpy.ops.render.render(write_still=True)
def pts():
 e=m.evaluated_get(bpy.context.evaluated_depsgraph_get())
 return np.array([v.co[:] for v in e.data.vertices])
view(0);stats={}
for side in ['R','L']:
 ids=labels[side+'_arm'];cap=np.where(((rest[:,0]+.055)*(1 if side=='L' else -1)>.105)&(rest[:,2]>=1.2)&(rest[:,2]<1.35))[0]
 test(45,side);p=pts()
 a=np.linalg.norm(p-rest,axis=1)*1000
 stats[side]=dict(cap_count=len(cap),cap_still=int(sum(a[cap]<.1)),arm_count=len(ids),arm_moving=int(sum(a[ids]>1)),max_arm_mm=float(a[ids].max()),max_opp_mm=float(a[labels[('L' if side=='R' else 'R')+'_arm']].max()),arm_top_mm=float(rest[ids,2].max()*1000),pivot_mm=list(1000*b['upper_arm.'+side].bone.head_local))
 print(stats[side],flush=True)
Path('shoulder.json').write_text(json.dumps(stats,indent=2))
for label,angle in [('front',0),('quarter',-.91)]:
 view(angle)
 for i in range(13):
  test(45*i/12,'RL');draw(label+str(i))
test(0,'RL')
# Orthographic markers projected in front of the measured surface. No change to the saved rig.
def color(name,tint):
 mat=bpy.data.materials.new(name);mat.use_nodes=True
 n=mat.node_tree.nodes.new('ShaderNodeEmission');n.inputs[0].default_value=(*tint,1);n.inputs[1].default_value=2
 mat.node_tree.links.new(n.outputs[0],mat.node_tree.nodes.get('Material Output').inputs[0]);return mat
red=color('upper arm',(1,.04,.012));teal=color('other',(.01,.95,.77))
for label,angle in [('front',0),('quarter',-.91),('back',math.pi),('side',math.pi/2)]:
 u=view(angle);temp=[]
 for n in ['neck','clavicle.R','clavicle.L','forearm.R','forearm.L','upper_arm.R','upper_arm.L','hand.R','hand.L']:
  pb=b[n];a=pb.head+u*.7;d=pb.tail-pb.head
  if n=='neck':continue
  bpy.ops.mesh.primitive_cylinder_add(vertices=10,radius=.0019,depth=d.length,location=a+d*.5)
  obj=bpy.context.object;obj.rotation_euler=d.to_track_quat('Z','Y').to_euler();obj.data.materials.append(teal);temp.append(obj)
  bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=.009 if n.startswith('upper') else .005,location=a+u*.03)
  obj=bpy.context.object;obj.data.materials.append(red if n.startswith('upper') else teal);temp.append(obj)
 for obj in temp:obj.visible_shadow=False
 draw(label+'Rig')
 for obj in temp:bpy.data.objects.remove(obj,do_unlink=True)
