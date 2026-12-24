import bpy,numpy as np,json
s=bpy.context.scene;o=bpy.data.objects['R13.JX3-04'];r=bpy.data.objects['R13.Rig']
print('CACHE',o.modifiers[0].filepath,flush=True)
assert len(r.pose.bones)==18
errors=[];maximum=0;start=1
v=np.empty((12697,3),np.float32)
for n in range(12):
 ref=np.load('out/%02d.npy'%n,mmap_mode='r')
 for i in range(len(ref)):
  s.frame_set(start+i)
  o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.vertices.foreach_get('co',v.ravel())
  diff=np.linalg.norm(v-ref[i],axis=1)*1000
  if i==0:print(n,'error mm',diff.max(),diff.argmax(),flush=True)
  errors.append(float(diff.max()))
  if errors[-1]>.1:raise ValueError((n,i,diff.max(),diff.argmax(),v[diff.argmax()],ref[i,diff.argmax()]))
 start+=len(ref)
print('RELOAD',len(errors),max(errors),flush=True)
