"""HYG01: six offline pose guides, never a runtime rig or final character.
Use previously recovered VRoid rig only as an anatomical pose reference.
No F01 morph, no AI-to-3D, no new Studio, no production asset changes.
"""
import bpy, sys, json, math, hashlib, struct
from pathlib import Path
from mathutils import Vector, Quaternion
source,out=map(lambda x:Path(x).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(source/"original.vrm")=="adfd242317aaabc773f31f7fff7b013979fbb5baa47e97427a78913d9cb4e979"
assert sha(source/"editable_source.blend")=="a0a7aa391bd78f9a55e58eedd17be8c17a29791b89eff1b969dd9c3c46e41446"
raw=(source/"original.vrm").read_bytes()
doc=json.loads(raw[20:20+struct.unpack_from("<I",raw,12)[0]])
names={x["bone"]:doc["nodes"][x["node"]]["name"] for x in doc["extensions"]["VRM"]["humanoid"]["humanBones"]}
scene=bpy.context.scene
arm=next(o for o in scene.objects if o.type=="ARMATURE" and names["hips"] in o.pose.bones)
pb={k:arm.pose.bones[v] for k,v in names.items() if v in arm.pose.bones}
for o in list(scene.objects):
    if o.type in ("LIGHT","CAMERA"):bpy.data.objects.remove(o,do_unlink=True)
    elif o.type=="MESH" and o.name not in ("Face","Body"):o.hide_render=True
body=bpy.data.objects["Body"]
face=bpy.data.objects["Face"]
# Use exact imported anatomy; hide distracting source hair and clothing color.
for o in (body,face):o.hide_render=False
def update():bpy.context.view_layer.update()
def wp(k):return arm.matrix_world@pb[k].head
def aim_bone(k,child,direction):
    # Rotate the actual parent->child vector in world space, then convert
    # the resulting pose matrix back to armature space.
    update()
    b=pb[k]
    a=wp(child)-wp(k)
    assert a.length>1e-5,(k,child)
    q=a.normalized().rotation_difference(Vector(direction).normalized())
    w=arm.matrix_world@b.matrix
    pos=w.translation.copy()
    w=q.to_matrix().to_4x4()@w
    w.translation=pos
    b.matrix=arm.matrix_world.inverted()@w
    update()
def rotate_world(k,axis,deg):
    b=pb[k];w=arm.matrix_world@b.matrix;pos=w.translation.copy()
    w=Quaternion(Vector(axis),math.radians(deg)).to_matrix().to_4x4()@w
    w.translation=pos;b.matrix=arm.matrix_world.inverted()@w;update()
def reset():
    for b in arm.pose.bones:b.matrix_basis.identity()
    update()
def bounds():
    deps=bpy.context.evaluated_depsgraph_get()
    pts=[]
    for o in (body,face):
        ev=o.evaluated_get(deps)
        pts.extend(ev.matrix_world@v.co for v in ev.data.vertices)
    return Vector([min(v[i] for v in pts) for i in range(3)]),Vector([max(v[i] for v in pts) for i in range(3)])
reset()
lo,hi=bounds();h=hi.z-lo.z
assert .7<h<2.5,(lo,hi)
origin=Vector((wp("hips").x,wp("hips").y,lo.z))
# VRM front is +Y after glTF import; left arm is negative X.
# Each pose is a deliberate whole-body beat with same planted stance.
# Direction vectors below are world-space segment targets; sword is guide-only.
# Right arm winds to actor right, crosses front during release, then recovers.
poses=[
("01_ready", -8, ( .62,.43,-.60),(.05,.90,.35),(-.50,.38,-.77),(-.18,.80,.34),(.65,.62,.24),120),
("02_windup", -30,( .85,-.20,.40),(.36,-.25,.90),(-.55,.45,-.65),(.25,.88,.35),(.75,-.45,.45),110),
("03_release", -12,( .75,.56,.12),(.16,.96,.10),(-.65,.05,-.74),(-.40,.80,.32),(.45,.89,.04),90),
("04_contact", 22,(-.18,.97,-.04),(-.72,.68,-.05),(-.58,-.48,-.62),(-.70,.55,.28),(-.93,.36,.01),60),
("05_follow", 39,(-.58,.72,-.36),(-.86,.16,-.49),(-.78,-.19,-.60),(-.65,.50,.39),(-.77,-.22,-.50),100),
("06_recover", 8,( .40,.40,-.82),(-.12,.95,.25),(-.49,.30,-.80),(-.14,.81,.30),(.50,.60,.62),140)]
def mat(name,color):
    m=bpy.data.materials.new(name);m.use_nodes=True
    bs=m.node_tree.nodes["Principled BSDF"];bs.inputs["Base Color"].default_value=(*color,1);bs.inputs["Roughness"].default_value=.76
    return m
clay=mat("Guide neutral clay",(.37,.40,.44))
for o in (body,face):
    for i in range(len(o.data.materials)):o.data.materials[i]=clay
# Sword guide: straight jian, independent rigid prop aligned to wrist pose.
# Simple prop is not final artwork.
v=[(-.012,0,-.09),(.012,0,-.09),(.012,0,.08),(-.012,0,.08),(-.023,0,.08),(.023,0,.08),(0,0,.76)]
mesh=bpy.data.meshes.new("Guide jian silhouette");mesh.from_pydata(v,[],[(0,1,2,3),(4,5,6)]);mesh.update()
sword=bpy.data.objects.new("Guide jian only",mesh);scene.collection.objects.link(sword);mesh.materials.append(mat("Guide sword",(.25,.55,.53)))
guard=bpy.data.curves.new("Guide crossguard","CURVE");guard.dimensions="3D";guard.bevel_depth=.006
sp=guard.splines.new("POLY");sp.points.add(1);sp.points[0].co=(-.065,0,.08,1);sp.points[1].co=(.065,0,.08,1)
g=bpy.data.objects.new("Guide crossguard",guard);scene.collection.objects.link(g);g.parent=sword;guard.materials.append(mesh.materials[0])
scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.samples=16;scene.cycles.use_denoising=False
scene.render.threads_mode="FIXED";scene.render.threads=4
scene.render.resolution_x=512;scene.render.resolution_y=512;scene.render.resolution_percentage=100
scene.render.film_transparent=True;scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA"
scene.view_settings.view_transform="AgX"
scene.world=bpy.data.worlds.new("Guide studio");scene.world.use_nodes=True;scene.world.node_tree.nodes["Background"].inputs[1].default_value=.35
cd=bpy.data.cameras.new("Fixed isometric pose camera");cam=bpy.data.objects.new(cd.name,cd);scene.collection.objects.link(cam);scene.camera=cam;cd.type="ORTHO";cd.ortho_scale=h*1.77
target=origin+Vector((0,0,h*.48))
az=math.radians(45);el=math.radians(31.3)
cam.location=target+Vector((math.sin(az)*math.cos(el),math.cos(az)*math.cos(el),math.sin(el)))*h*4
cam.rotation_euler=(target-cam.location).to_track_quat("-Z","Y").to_euler()
for name,offset,power,size in [("Key",(-1,2,2.4),130,1.6),("Fill",(2,1,1),75,1.5)]:
    ld=bpy.data.lights.new(name,"AREA");ld.energy=power;ld.size=size
    l=bpy.data.objects.new(name,ld);scene.collection.objects.link(l);l.location=target+Vector(offset)*h
    l.rotation_euler=(target-l.location).to_track_quat("-Z","Y").to_euler()
receipt={"status":"POSE_GUIDE_PENDING_VISUAL","source_run":50520689384,"source_blend_sha256":sha(source/"editable_source.blend"),"camera":{"azimuth":45,"elevation":31.3,"scale":cd.ortho_scale},"scope":"isolated offline guide; original 2D art not generated by this script; no runtime rig","frames":[]}
for n,tw,ru,rl,lu,ll,sd,ms in poses:
    reset()
    rotate_world("chest",(0,0,1),tw*.6)
    rotate_world("upperChest",(0,0,1),tw*.4)
    for k,ch,d in [("rightUpperLeg","rightLowerLeg",(.18,-.15,-1)),("rightLowerLeg","rightFoot",(.03,.10,-1)),("leftUpperLeg","leftLowerLeg",(-.24,.26,-1)),("leftLowerLeg","leftFoot",(-.02,-.14,-1)),("rightUpperArm","rightLowerArm",ru),("rightLowerArm","rightHand",rl),("leftUpperArm","leftLowerArm",lu),("leftLowerArm","leftHand",ll)]:
        aim_bone(k,ch,d)
    # Keep head looking into the strike, not rotating with chest completely.
    rotate_world("head",(0,0,1),-tw*.45)
    # Set rigid guide prop from actual posed hand, no runtime socket claim.
    hand=wp("rightHand")
    sword.location=hand+Vector(sd).normalized()*.035
    sword.rotation_euler=Vector(sd).to_track_quat("Z","Y").to_euler()
    update()
    f=out/(n+".png");scene.render.filepath=str(f);bpy.ops.render.render(write_still=True)
    receipt["frames"].append({"name":n,"duration_ms":ms,"sha256":sha(f),"wrist_world":list(hand),"sword_direction":list(Vector(sd).normalized())})
    (out/"receipt.json").write_text(json.dumps(receipt,indent=2))
# Editable guide source only. Pose recipes retained in script, no gameplay rig.
bpy.ops.file.pack_all();bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/"HYG01_offline_guide.blend"))
receipt["status"]="RENDERED_PENDING_VISUAL"
(out/"receipt.json").write_text(json.dumps(receipt,indent=2))
