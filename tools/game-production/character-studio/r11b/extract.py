import bpy,numpy as np,json,hashlib
from pathlib import Path
assert hashlib.sha256(Path(bpy.data.filepath).read_bytes()).hexdigest()=='c3dd569df9671e386e945e91bf607abdc0b8c0193076236ecb0be54170e119ec'
a=bpy.data.objects['Armature'];m=bpy.data.objects['Motus_Man_v50']
v=np.array([m.matrix_world@p.co for p in m.data.vertices]);N=[g.name for g in m.vertex_groups]
W=np.zeros((len(v),len(N)))
for p in m.data.vertices:
 for g in p.groups:W[p.index,g.group]=g.weight
b={p.name:[list(a.matrix_world@p.head_local),p.parent and p.parent.name] for p in a.data.bones}
F=[list(f.vertices) for f in m.data.polygons]
np.savez('donor.npz',v=v,W=W,N=N)
Path('ref.json').write_text(json.dumps([b,F]))
print(len(v),len(F),W.sum(1).min(),W.sum(1).max())
for z in np.arange(0,1.84,.05):
 x=v[(abs(v[:,2]-z)<.025)&(abs(v[:,0])<.265)]
 if len(x):print(round(z,2),len(x),x.min(0).round(3),x.max(0).round(3))
