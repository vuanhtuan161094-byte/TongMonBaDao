
from pathlib import Path
import bpy,math
from mathutils import Vector,Matrix
R=Path(__file__).parent
sc=bpy.context.scene;cam=sc.camera
cam.animation_data_clear();cam.data.lens=32
def cam_pose(angle):
    a=math.radians(angle)
    cam.location=(14.8*math.sin(a),1.6,14.8*math.cos(a))
    forward=(Vector((.15,-.05,0))-cam.location).normalized()
    right=forward.cross(Vector((0,1,0))).normalized()
    up=right.cross(forward).normalized()
    cam.rotation_euler=Matrix((right,up,-forward)).transposed().to_euler()
for fr,a in [(1,3),(15,12),(25,32),(38,53),(60,65)]:
    cam_pose(a);cam.keyframe_insert('location',frame=fr);cam.keyframe_insert('rotation_euler',frame=fr)
sc.frame_set(21)
sc.cycles.samples=8
bpy.ops.wm.save_as_mainfile(filepath=str(R/'VoidSlash_3D.blend'))
for name,a in [('front',4),('quarter',48),('side',75)]:
    sc.frame_set(21);cam_pose(a)
    sc.render.filepath=str(R/(name+'.png'))
    bpy.ops.render.render(write_still=True)
