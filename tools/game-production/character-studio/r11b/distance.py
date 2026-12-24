"""Compare actual R4 limb samples to the posed study surface. All distances in mm."""
import bpy,json,numpy as np
from mathutils.bvhtree import BVHTree
from pathlib import Path
s=bpy.context.scene;s.frame_set(190)
body=bpy.data.objects['R11.Body'].evaluated_get(bpy.context.evaluated_depsgraph_get())
tree=BVHTree.FromPolygons([v.co[:] for v in body.data.vertices],[tuple(f.vertices) for f in body.data.polygons],all_triangles=True)
res={}
for name,(V,F) in json.load(open('parts.json')).items():
    d=np.array([tree.find_nearest(p)[3]*1000 for p in V])
    z=np.array(V)[:,2]
    sub=z<(.884 if name.endswith('arm') else .115)
    row={}
    for tag,idx in [('all',z>0),('distal',sub),('proximal',~sub)]:
        row[tag]=dict(n=int(sum(idx)),median=round(float(np.median(d[idx])),3),p95=round(float(np.percentile(d[idx],95)),3),max=round(float(max(d[idx])),3))
    res[name]=row
print(res)
Path('surface_distances.json').write_text(json.dumps(res,indent=2))
