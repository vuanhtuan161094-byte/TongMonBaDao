
import bpy,json
from mathutils import Vector
sc=bpy.context.scene;sc.frame_set(21)
data=[]
for o in bpy.data.objects:
    if o.type=='MESH' and o.name!='3D stage floor':
        pts=[o.matrix_world@Vector(p) for p in o.bound_box]
        d=[round(max(p[i] for p in pts)-min(p[i] for p in pts),3) for i in range(3)]
        data.append({'name':o.name,'vertices':len(o.data.vertices),'faces':len(o.data.polygons),'bounds_xyz':d})
print('VFX_GEOMETRY_JSON',json.dumps(data))
