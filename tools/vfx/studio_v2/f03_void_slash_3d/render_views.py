
from pathlib import Path
import bpy,math
from mathutils import Vector,Matrix
R=Path(bpy.data.filepath).parent
sc=bpy.context.scene;sc.frame_set(21);cam=sc.camera;cam.animation_data_clear()
sc.cycles.samples=6;sc.render.resolution_percentage=100
for name,a in [('front',4),('quarter',48),('side',75)]:
    a=math.radians(a);cam.location=(14.8*math.sin(a),1.6,14.8*math.cos(a))
    forward=(Vector((.15,-.05,0))-cam.location).normalized()
    right=forward.cross(Vector((0,1,0))).normalized();up=right.cross(forward).normalized()
    cam.rotation_euler=Matrix((right,up,-forward)).transposed().to_euler()
    bpy.context.view_layer.update()
    print('STATIC ANGLE',name,tuple(cam.location),flush=True)
    sc.render.filepath=str(R/('view_'+name+'.png'));bpy.ops.render.render(write_still=True)
