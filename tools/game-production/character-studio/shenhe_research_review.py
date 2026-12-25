"""Shenhe/Santika research audition in existing Character Studio.
No raw source redistribution, no runtime import, no new rig. Native rest and
a diagnostic weapon grip only; animation production follows visual approval.
"""
import bpy, sys, pathlib, urllib.request, urllib.parse, hashlib, json, math
import numpy as np
from mathutils import Vector, Quaternion, Matrix

PIN = "6a778708787b5c7abb0c2536f14a39b2f7f500ba"
BASE = "https://raw.githubusercontent.com/rayshire/GI_Assets/" + PIN + "/"
FILES = [
  {
    "path": "Models/Characters/Shenhe/Avatar_Lady_Pole_Shenhe_Tex_Body_Diffuse.png",
    "blob": "080010b70e3078ae300d197fcbd4b372d91da304",
    "bytes": 2650810
  },
  {
    "path": "Models/Characters/Shenhe/Avatar_Lady_Pole_Shenhe_Tex_Body_Lightmap.png",
    "blob": "d0074f8af1bd2f150605e499bf0a44c73a171316",
    "bytes": 1014159
  },
  {
    "path": "Models/Characters/Shenhe/Avatar_Lady_Pole_Shenhe_Tex_Body_Shadow_Ramp.png",
    "blob": "d3a4deb73791f9cc763c6c7112bba9dc7fe7e980",
    "bytes": 748
  },
  {
    "path": "Models/Characters/Shenhe/Avatar_Lady_Pole_Shenhe_Tex_Face_Diffuse.png",
    "blob": "b1506d46092b4a13ee7f9a1e1a292a74c85a4999",
    "bytes": 996838
  },
  {
    "path": "Models/Characters/Shenhe/Avatar_Lady_Pole_Shenhe_Tex_Hair_Diffuse.png",
    "blob": "55b45890803cd2b1b7b9f2d108b2c86ff9888d30",
    "bytes": 2001459
  },
  {
    "path": "Models/Characters/Shenhe/Avatar_Lady_Pole_Shenhe_Tex_Hair_Lightmap.png",
    "blob": "68a43bca98cc1754cd379e67259639d2b6efc8af",
    "bytes": 1719837
  },
  {
    "path": "Models/Characters/Shenhe/Avatar_Lady_Pole_Shenhe_Tex_Hair_Shadow_Ramp.png",
    "blob": "45f43a6aaffe7039f1de482bf466bad874ea2a28",
    "bytes": 408
  },
  {
    "path": "Models/Characters/Shenhe/Avatar_Lady_Tex_FaceLightmap.png",
    "blob": "64089ffdf13fcb191e441b27aa12bdf528813544",
    "bytes": 105314
  },
  {
    "path": "Models/Characters/Shenhe/Avatar_Tex_Face_Shadow.png",
    "blob": "178e0bb2261e189cbe911e511ddd6b3c670fe478",
    "bytes": 14136
  },
  {
    "path": "Models/Characters/Shenhe/Avatar_Tex_MetalMap.png",
    "blob": "48be26b6250dd9c0d40c39a6168ffef8e19d7fc8",
    "bytes": 14599
  },
  {
    "path": "Models/Characters/Shenhe/NPC_Avatar_Lady_Pole_Shenhe_Edit (merge).fbx",
    "blob": "f570ddd8891d791bfe629302c2746c09b8250ce2",
    "bytes": 1385824
  },
  {
    "path": "Models/Weapons/Pole/Santika/Avatar_Tex_MetalMap.png",
    "blob": "48be26b6250dd9c0d40c39a6168ffef8e19d7fc8",
    "bytes": 14599
  },
  {
    "path": "Models/Weapons/Pole/Santika/Eff_Gradient_Repeat_01.png",
    "blob": "c586de76ae0d84bdb81baef27040361df3af48bb",
    "bytes": 1090
  },
  {
    "path": "Models/Weapons/Pole/Santika/Eff_WeaponsTotem_Dissolve_00.png",
    "blob": "57d8ee50ed0d16277e8e64f173a40aa4fcacba34",
    "bytes": 338
  },
  {
    "path": "Models/Weapons/Pole/Santika/Eff_WeaponsTotem_Grain_00.png",
    "blob": "c862f47f22884ddf3209a9015639deb9597062cc",
    "bytes": 65449
  },
  {
    "path": "Models/Weapons/Pole/Santika/Equip_Pole_Santika.fbx",
    "blob": "3895255476f3e045cb3c225d7fed04cddd522222",
    "bytes": 89296
  },
  {
    "path": "Models/Weapons/Pole/Santika/Equip_Pole_Santika_01_Tex_Diffuse.png",
    "blob": "f8de625b5041cf7f8b63e46c3f70dd48b28faefc",
    "bytes": 368836
  },
  {
    "path": "Models/Weapons/Pole/Santika/Equip_Pole_Santika_01_Tex_Lightmap.png",
    "blob": "5370b54b911f9c752e9cbe4facdfe7feea7db469",
    "bytes": 119050
  },
  {
    "path": "Models/Weapons/Pole/Santika/Equip_Pole_Santika_02_Tex_Diffuse.png",
    "blob": "c60b4ba74c23efd4563201130ddad46038fad131",
    "bytes": 460611
  }
]
OUT = pathlib.Path(sys.argv[sys.argv.index("--")+1]).resolve()
OUT.mkdir(parents=True, exist_ok=True)
SRC = OUT.parent / "shenhe-source"
SRC.mkdir(exist_ok=True)
receipt = {"actor":"Shenhe","weapon":"Santika / Calamity Queller",
           "source_commit":PIN,"files":[],"status":"INTAKE",
           "rights":"research-only candidate; no distribution clearance",
           "motion_status":"SOURCE_MISSING; no native combat clips",
           "rig_policy":"original FBX bones and weights; no rig creation"}
def save():
    (OUT/"receipt.json").write_text(json.dumps(receipt,indent=2,ensure_ascii=False))
def download(entry):
    path=entry["path"]
    target=SRC/path
    target.parent.mkdir(parents=True,exist_ok=True)
    with urllib.request.urlopen(BASE+urllib.parse.quote(path),timeout=90) as r:
        raw=r.read()
    assert len(raw)==entry["bytes"], path
    assert hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()==entry["blob"],path
    target.write_bytes(raw)
    receipt["files"].append({"path":path,"git_blob":entry["blob"],"sha256":hashlib.sha256(raw).hexdigest(),"bytes":len(raw)})
    return target
for entry in FILES:
    download(entry)
save()
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
character=next((SRC/"Models/Characters/Shenhe").glob("*.fbx"))
weapon=next((SRC/"Models/Weapons/Pole/Santika").glob("*.fbx"))
def import_fbx(path):
    old=set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=str(path),use_image_search=True,automatic_bone_orientation=False,ignore_leaf_bones=False)
    return [o for o in bpy.data.objects if o not in old]
body=import_fbx(character)
arms=[o for o in body if o.type=="ARMATURE"]
assert len(arms)==1, [o.name for o in arms]
arm=arms[0]
mesh=[o for o in body if o.type=="MESH"]
weighted=[o for o in mesh if o.vertex_groups and any(m.type=="ARMATURE" for m in o.modifiers)]
assert weighted, "no native skinned meshes"
required=["Bip001 R Hand","Bip001 L Hand","Bip001 R UpperArm","Bip001 R Forearm","Bip001 Pelvis","Bip001 R Foot","Bip001 L Foot"]
assert all(n in arm.pose.bones for n in required), [b.name for b in arm.pose.bones]
receipt.update({"armature":arm.name,"bone_count":len(arm.data.bones),
    "bone_names":[b.name for b in arm.data.bones],
    "weighted_meshes":[{"name":o.name,"vertices":len(o.data.vertices),"groups":len(o.vertex_groups)} for o in weighted],
    "native_actions":[a.name for a in bpy.data.actions],
    "hair_bones":[b.name for b in arm.data.bones if "hair" in b.name.lower()],
    "garment_bones":[b.name for b in arm.data.bones if any(k in b.name.lower() for k in ("skirt","sleeve","hem","cloak"))]})
# Reuse original diffuse maps; keep existing FBX UVs and geometry. These are
# neutral diagnostic materials, not the proprietary game shader.
def diffuse(material,path):
    if not material or not path.exists(): return
    material.use_nodes=True
    nodes=material.node_tree.nodes
    bs=next((n for n in nodes if n.type=="BSDF_PRINCIPLED"),None)
    if bs is None: return
    tex=nodes.new("ShaderNodeTexImage")
    tex.image=bpy.data.images.load(str(path),check_existing=True)
    material.node_tree.links.new(tex.outputs["Color"],bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value=.72
    # Hair, face and clothing may have native cutouts.
    if "Alpha" in tex.outputs:
        material.node_tree.links.new(tex.outputs["Alpha"],bs.inputs["Alpha"])
    if hasattr(material,"surface_render_method"): material.surface_render_method="DITHERED"
cp=character.parent
for o in mesh:
    for material in o.data.materials:
        if not material: continue
        key=material.name.lower()
        kind="Hair" if "hair" in key else "Face" if "face" in key else "Body" if ("body" in key or "dress" in key) else None
        if kind: diffuse(material,cp/("Avatar_Lady_Pole_Shenhe_Tex_"+kind+"_Diffuse.png"))
# Weapon import remains separate. No joining to the body or weight rewriting.
wp=import_fbx(weapon)
weapon_mesh=[o for o in wp if o.type=="MESH"]
assert weapon_mesh
for o in weapon_mesh:
    for material in o.data.materials:
        if material: diffuse(material,weapon.parent/"Equip_Pole_Santika_01_Tex_Diffuse.png")
# Effect helper is not the physical weapon surface.
for o in weapon_mesh:
    if "effectmesh" in o.name.lower(): o.hide_render=True
physical=[o for o in weapon_mesh if not o.hide_render]
assert physical
bpy.context.view_layer.update()
def points(objs):
    return [o.matrix_world @ Vector(v) for o in objs for v in o.bound_box]
def bounds(vs):
    return Vector([min(v[i] for v in vs) for i in range(3)]),Vector([max(v[i] for v in vs) for i in range(3)])
lo,hi=bounds(points(weighted)); h=hi.z-lo.z
assert h>1e-5
# Use exact mesh vertices to discover the shaft's long axis, not a fixed
# FBX orientation assumption. Record source scale rather than silently resize.
xyz=np.array([list(o.matrix_world@v.co) for o in physical for v in o.data.vertices])
assert len(xyz)>20
mean=xyz.mean(0); _,_,vh=np.linalg.svd(xyz-mean,full_matrices=False)
axis=Vector(vh[0]); proj=(xyz-mean)@vh[0]
# choose a neutral grip at 42% of shaft extent; inspection is still required.
grip=Vector(mean)+axis*float(proj.min()+.42*(proj.max()-proj.min()))
extent=float(proj.max()-proj.min())
receipt["weapon_length_to_body_height"]=extent/h
# Parent independent weapon to the source right-hand bone without changing
# rig. A genuine authored socket is used as position when the FBX importer
# retained it, otherwise the palm center from native finger bases.
hand=arm.pose.bones["Bip001 R Hand"]
finger1=arm.pose.bones.get("Bip001 R Finger1")
finger4=arm.pose.bones.get("Bip001 R Finger4")
socket=arm.pose.bones.get("WeaponR")
socket_obj=next((o for o in body if o.name=="WeaponR"),None)
def world_head(b): return arm.matrix_world@b.head
def palm():
    if finger1 and finger4: return (world_head(finger1)+world_head(finger4))*.5
    return arm.matrix_world@hand.tail
# Keep source transform scale and orient the spear along the palm width.
palm_axis=(world_head(finger1)-world_head(finger4)).normalized() if finger1 and finger4 else Vector((0,0,1))
location=(arm.matrix_world@socket.head if socket else socket_obj.matrix_world.translation.copy() if socket_obj else palm())
rot=axis.rotation_difference(palm_axis)
root=bpy.data.objects.new("Santika_GRIP_DIAGNOSTIC",None);scene.collection.objects.link(root)
for o in wp:
    if o.parent not in wp:
        mw=o.matrix_world.copy();o.parent=root;o.matrix_world=mw
root.matrix_world=Matrix.Translation(location)@rot.to_matrix().to_4x4()@Matrix.Translation(-grip)
bpy.context.view_layer.update()
m=root.matrix_world.copy()
root.parent=arm;root.parent_type="BONE";root.parent_bone=hand.name;root.matrix_world=m
receipt["grip"]={"parent_bone":hand.name,"source_socket":socket.name if socket else socket_obj.name if socket_obj else None,
    "placement":"diagnostic only; hand closure and orientation need visual approval","shaft_ratio":extent/h}
# Neutral studio renders. No fake animation; a static rig import is not motion.
scene.render.resolution_x=1280;scene.render.resolution_y=720;scene.render.resolution_percentage=100
scene.render.fps=60
try: scene.render.engine="BLENDER_EEVEE_NEXT"
except: scene.render.engine="BLENDER_EEVEE"
scene.render.image_settings.file_format="PNG"
scene.world=bpy.data.worlds.new("Neutral review")
scene.world.use_nodes=True
bg=scene.world.node_tree.nodes.get("Background");bg.inputs[0].default_value=(.18,.20,.25,1);bg.inputs[1].default_value=.6
def aim(o,target): o.rotation_euler=(target-o.location).to_track_quat("-Z","Y").to_euler()
center=(lo+hi)*.5
camd=bpy.data.cameras.new("Character Studio review");cam=bpy.data.objects.new("Character Studio review",camd);scene.collection.objects.link(cam);scene.camera=cam
camd.type="ORTHO";camd.clip_start=max(.00001,h*.00005);camd.clip_end=max(100,h*30)
for name,xyz0,energy in [("Key",(-1,-1.8,1.8),650),("Fill",(1,-.7,.7),300),("Rim",(.2,1.5,1.4),450)]:
    light=bpy.data.lights.new(name,"AREA");obj=bpy.data.objects.new(name,light);scene.collection.objects.link(obj)
    obj.location=center+Vector(xyz0)*h;aim(obj,center);light.energy=energy*(h/1.75)**2;light.size=h*.9
def view(angle,vs):
    a=math.radians(angle)
    cam.location=center+Vector((math.sin(a),-math.cos(a),.10))*h*4;aim(cam,center)
    q=cam.rotation_euler.to_matrix();right=q@Vector((1,0,0));up=q@Vector((0,1,0))
    xs=[v.dot(right) for v in vs];ys=[v.dot(up) for v in vs]
    cam.location+=right*((min(xs)+max(xs))/2-cam.location.dot(right))+up*((min(ys)+max(ys))/2-cam.location.dot(up))
    camd.ortho_scale=1.17*max(max(xs)-min(xs),(max(ys)-min(ys))*1280/720)
def render(name):
    scene.render.filepath=str(OUT/(name+".png"));bpy.ops.render.render(write_still=True)
bpy.context.view_layer.update()
vs=points(weighted+physical)
for name,ang in [("native_grip_front",0),("native_grip_side",90),("native_grip_back",180)]:
    view(ang,vs);render(name)
# Real bone geometry from imported armature. Render only core hierarchy and
# hand bones for legibility, with garment/hair in a separate color.
overlay=[]
def material(name,color):
    m=bpy.data.materials.new(name);m.diffuse_color=(*color,1);m.use_nodes=True
    nodes=m.node_tree.nodes;bs=nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value=(*color,1)
    bs.inputs["Emission Color"].default_value=(*color,1);bs.inputs["Emission Strength"].default_value=.6
    return m
core=material("Core skeleton",(.08,.8,1));aux=material("Hair and cloth",(1,.65,.12))
for bone in arm.pose.bones:
    n=bone.name.lower()
    if not ("bip001" in n or any(k in n for k in ("hair","skirt","sleeve","hem","weapon"))):continue
    a=arm.matrix_world@bone.head;b=arm.matrix_world@bone.tail
    if (a-b).length<h*.001:continue
    c=bpy.data.curves.new("NativeBoneLine","CURVE");c.dimensions="3D";c.bevel_depth=h*.0025;c.bevel_resolution=1
    s=c.splines.new("POLY");s.points.add(1)
    s.points[0].co=(*a,1);s.points[1].co=(*b,1)
    o=bpy.data.objects.new("Bone:"+bone.name,c);scene.collection.objects.link(o);c.materials.append(core if "bip001" in n else aux);overlay.append(o)
# Skeleton views are separate from beauty; meshes hidden so bones are readable.
for o in mesh+weapon_mesh:o.hide_render=True
view(0,points(weighted));render("native_skeleton_front")
view(90,points(weighted));render("native_skeleton_side")
for o in overlay:o.hide_render=True
for o in mesh:o.hide_render=False
for o in physical:o.hide_render=False
receipt["status"]="STATIC_GRIP_RENDERED_PENDING_OWNER_VISUAL"
receipt["motion_status"]="NOT_AUTHORED; native FBX has no combat actions, grip gate first"
receipt["renders"]=[x.name for x in OUT.glob("*.png")]
save()
# Do not export, publish or retain raw model bytes in the public Actions artifact.
