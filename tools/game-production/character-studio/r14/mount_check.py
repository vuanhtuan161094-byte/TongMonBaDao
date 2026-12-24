import bpy,numpy as np
s=bpy.context.scene
m=next(x for x in s.objects if x.type=='MESH' and x.name.startswith('red-deer'))
a=np.load('stag.npz')['V'];start=s.timeline_markers['StagRide'].frame
verts=np.empty_like(a[0]);errors=[]
for i in [-1,*range(120),120]:
 s.frame_set(start+i)
 assert m.hide_viewport==(i in (-1,120))
 if m.hide_viewport:continue
 o=m.evaluated_get(bpy.context.evaluated_depsgraph_get())
 o.data.vertices.foreach_get('co',verts.ravel())
 x=np.array(o.matrix_world);v=verts@x[:3,:3].T+x[:3,3]
 diff=abs(v-a[2*i%24]-[0,0,.017]).max()
 if i<3:print(i,diff,flush=True)
 errors.append(diff)
print('DEER',max(errors),flush=True)
assert max(errors)<.0001
