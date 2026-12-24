import bpy,numpy as np,json
from mathutils.bvhtree import BVHTree
s=bpy.context.scene;body=bpy.data.objects['R11.Body'];r=bpy.data.objects['R11.Anatomy']
def coords(o):
    e=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
    a=np.empty(len(e.data.vertices)*3,np.float32);e.data.vertices.foreach_get('co',a)
    return a.reshape(-1,3).astype(float)
P=np.array([p.co[:] for p in body.data.vertices]);F=[tuple(f.vertices) for f in body.data.polygons]
E=np.array([e.vertices[:] for e in body.data.edges])
def lens(p):return np.linalg.norm(p[E[:,0]]-p[E[:,1]],axis=1)
base=lens(P);stats=[]
def check(f):
    s.frame_set(f);p=coords(body)
    tree=BVHTree.FromPolygons(p.tolist(),F,all_triangles=True)
    pairs=[(i,j) for i,j in tree.overlap(tree) if i<j and set(F[i]).isdisjoint(F[j])]
    if f in [1,89,190]:print('DETAIL',f,[(i,j,P[list(F[i])].mean(0).round(4).tolist()) for i,j in pairs[:6]],flush=True)
    strain=lens(p)/base
    ids=[F[i][0] for i,j in pairs]
    print(f,len(pairs),'regions',np.unique((P[ids]*10).round().astype(int),axis=0)[:9].tolist(),'edge',np.round(np.percentile(strain,[.1,99.9,100]),2),'max',np.round(P[E[strain.argmax()][0]],3),flush=True)
    stats.append([f,len(pairs),*np.percentile(strain,[.1,99.9,100])])
for f in list(range(1,174))+[190]:check(f)
with open("sweep.json","w") as out:json.dump(stats,out)
