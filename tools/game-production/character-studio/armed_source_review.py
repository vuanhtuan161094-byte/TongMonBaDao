"""Existing Character Studio: research-only armed source audition, 10 candidates.
Uses original FBX/PSK meshes, skeletons, skin weights and textures. No runtime.
Pose and grip are diagnostics, not native animation or owner acceptance.
"""
import bpy, sys, pathlib, urllib.request, urllib.parse, hashlib, json, math, zipfile
from concurrent.futures import ThreadPoolExecutor
from mathutils import Vector, Matrix
import numpy as np

actor,out_name,addon_dir=sys.argv[sys.argv.index("--")+1:]
OUT=pathlib.Path(out_name).resolve();OUT.mkdir(parents=True,exist_ok=True)
SRC=OUT.parent/("source-"+actor);SRC.mkdir(exist_ok=True)
entry=json.loads(pathlib.Path(__file__).with_name("armed_source_roster.json").read_text())[actor]
receipt={"actor":actor,"source":entry["repo"],"pin":entry["pin"],"weapon":entry["label"],
         "status":"INTAKE","rights":"research candidate only; no release clearance",
         "motion":"NO_NATIVE_ACTIONS_PROVEN","materials":[],"grips":[]}
def save():
    (OUT/"receipt.json").write_text(json.dumps(receipt,indent=2,ensure_ascii=False),encoding="utf-8")
def acquire(row):
    p=SRC/row["path"];p.parent.mkdir(parents=True,exist_ok=True)
    url="https://raw.githubusercontent.com/"+entry["repo"]+"/"+entry["pin"]+"/"+urllib.parse.quote(row["path"],safe="/")
    with urllib.request.urlopen(url,timeout=120) as response: raw=response.read()
    assert len(raw)==row["bytes"] and hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()==row["blob"],row["path"]
    p.write_bytes(raw);return {"path":row["path"],"sha256":hashlib.sha256(raw).hexdigest(),"bytes":len(raw),"git_blob":row["blob"]}
with ThreadPoolExecutor(max_workers=5) as pool: receipt["files"]=list(pool.map(acquire,entry["files"]))
save()
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
if entry["kind"]=="Wuwa":
    sys.path.insert(0,str(pathlib.Path(addon_dir)))
    wheel=next(pathlib.Path(addon_dir).glob("io_scene_psk_psa/wheels/*.whl"))
    wd=SRC/"wheel-unpacked"
    with zipfile.ZipFile(wheel) as z: z.extractall(wd)
    sys.path.insert(0,str(wd))
    import io_scene_psk_psa as addon
    addon.register()
    from psk_psa_py.psk.reader import read_psk_from_file
    from io_scene_psk_psa.psk.importer import PskImportOptions,import_psk
def import_source(path):
    old=set(bpy.data.objects)
    if path.suffix.lower()==".fbx":
        bpy.ops.import_scene.fbx(filepath=str(path),use_anim=False,use_image_search=True,automatic_bone_orientation=False,ignore_leaf_bones=False)
    else:
        psk=read_psk_from_file(str(path));opts=PskImportOptions();opts.bone_orientation="ORIGINAL";opts.scale=.01;opts.bone_length=1.0
        res=import_psk(psk,bpy.context,path.stem,opts)
        assert res.mesh_object
    return [o for o in bpy.data.objects if o not in old]
def normalized(s):return "".join(c for c in s.lower() if c.isalnum())
def mat_preview(mat,path):
    if not mat or not path or not path.exists():return False
    mat.use_nodes=True;nt=mat.node_tree;nt.nodes.clear()
    t=nt.nodes.new("ShaderNodeTexImage");t.image=bpy.data.images.load(str(path),check_existing=True)
    # Genshin diffuse alpha is a packed shader mask, not blanket opacity.
    # CHANNEL_PACKED preserves RGB independently; do not link Alpha.
    t.image.alpha_mode="CHANNEL_PACKED"
    bs=nt.nodes.new("ShaderNodeBsdfPrincipled")
    nt.links.new(t.outputs["Color"],bs.inputs["Base Color"])
    nt.links.new(t.outputs["Color"],bs.inputs["Emission Color"])
    bs.inputs["Emission Strength"].default_value=.35
    bs.inputs["Roughness"].default_value=.78;bs.inputs["Alpha"].default_value=1.0
    out=nt.nodes.new("ShaderNodeOutputMaterial");nt.links.new(bs.outputs["BSDF"],out.inputs["Surface"])
    receipt["materials"].append({"material":mat.name,"diffuse":str(path.relative_to(SRC)),"alpha":"OPAQUE_DIAGNOSTIC"})
    return True
def resolve_wuwa(mat,folder):
    meta=next((p for p in folder.glob("*.json") if normalized(p.stem)==normalized(mat.name)),None)
    if meta is None:return None
    tex=json.loads(meta.read_text()).get("Textures",{})
    val=next((tex[k] for k in ("MainTex","PM_Diffuse","Diffuse","BaseColor","BaseColorTexture") if isinstance(tex.get(k),str)),None)
    if not val:val=next((v for v in tex.values() if isinstance(v,str) and v.split(".")[-1].endswith("_D")),None)
    return next((p for p in folder.glob("*.png") if val and p.name.lower()==(val.split(".")[-1]+".png").lower()),None)
def materials(objs,folder,is_weapon=False):
    for o in objs:
        if o.type!="MESH":continue
        n=o.name.lower()
        # Hide nonphysical effect helper meshes, not skin/clothing.
        if "effectmesh" in n or "eyestar" in n:o.hide_render=True;continue
        for mat in o.data.materials:
            if mat is None:continue
            if entry["kind"]=="Wuwa":
                path=resolve_wuwa(mat,folder)
            elif is_weapon:
                path=next(iter(sorted(folder.glob("*_01_Tex_Diffuse.png"))),None)
                if path is None:path=next(iter(sorted(folder.glob("*Diffuse.png"))),None)
            else:
                k=mat.name.lower()
                kind="Hair" if "hair" in k else "Face" if any(t in k for t in ("face","eye","brow")) or n in ("brow","face_eye") else "Body"
                path=next(iter(sorted(folder.glob("*_Tex_"+kind+"_Diffuse.png"))),None)
            if not mat_preview(mat,path):
                receipt["materials"].append({"material":mat.name,"status":"UNRESOLVED_SOURCE_MATERIAL"})
    return [o for o in objs if o.type=="MESH" and not o.hide_render]
body_path=SRC/entry["body"];body=import_source(body_path)
arms=[o for o in body if o.type=="ARMATURE"];assert len(arms)==1
arm=arms[0];mesh=materials(body,body_path.parent)
weighted=[o for o in mesh if o.vertex_groups and any(m.type=="ARMATURE" for m in o.modifiers)]
assert weighted
receipt["bones"]=len(arm.data.bones)
receipt["bone_names"]=[b.name for b in arm.data.bones]
receipt["weighted_meshes"]=[{"name":o.name,"vertices":len(o.data.vertices),"groups":len(o.vertex_groups)} for o in weighted]
receipt["imported_actions"]=[a.name for a in bpy.data.actions]
bone_map={normalized(b.name):b for b in arm.pose.bones}
def bone(name):return bone_map.get(normalized("Bip001"+name))
def world(b):return arm.matrix_world@b.head
def points(objs):
    dg=bpy.context.evaluated_depsgraph_get()
    return [e.matrix_world@Vector(v) for o in objs for e in [o.evaluated_get(dg)] for v in e.bound_box]
def bounds(vs):return Vector([min(v[i] for v in vs) for i in range(3)]),Vector([max(v[i] for v in vs) for i in range(3)])
bpy.context.view_layer.update()
lo,hi=bounds(points(weighted));h=hi.z-lo.z;assert h>1e-5
up=Vector((0,0,1))
r=bone("RUpperArm");l=bone("LUpperArm");assert r and l
right=(world(r)-world(l));right.z=0;right.normalize()
foot=bone("RFoot");toe=bone("RToe0")
front=right.cross(up);front.normalize()
if foot and toe:
    f=world(toe)-world(foot);f.z=0
    if f.length>h*.005 and f.dot(front)<0:front.negate()
# Native bone pose, not new skeleton. Rotate using child joint direction, not
# imported display tails (which can point differently from anatomy).
def aim_joint(b,child,desired):
    if not b or not child:return
    current=(child.head-b.head)
    target=arm.matrix_world.to_3x3().inverted()@desired
    if current.length<1e-7 or target.length<1e-7:return
    q=current.normalized().rotation_difference(target.normalized())
    loc=b.head.copy()
    b.matrix=Matrix.Translation(loc)@q.to_matrix().to_4x4()@Matrix.Translation(-loc)@b.matrix
    bpy.context.view_layer.update()
for side,sign in (("R",1),("L",-1)):
    upper=bone(side+"UpperArm");lower=bone(side+"Forearm") or bone(side+"LowerArm");hand=bone(side+"Hand")
    assert upper and lower and hand,(side,arm.name)
    aim_joint(upper,lower,right*sign*.28+front*.13-up*.94)
    aim_joint(lower,hand,front*(.85 if side=="R" or entry["type"]=="gauntlet" else .32)+up*(.20 if side=="R" or entry["type"]=="gauntlet" else -.90)+right*sign*.16)
# Find hand and finger bases after the native pose; keep weapon independent.
def palm_basis(side):
    hand=bone(side+"Hand");i=bone(side+"Finger1");p=bone(side+"Finger4");m=bone(side+"Finger2")
    assert hand and i and p and m
    across=(world(i)-world(p)).normalized()
    along=(world(m)-world(hand)).normalized()
    pos=(world(i)+world(p))*.5-along*h*.008
    return hand,pos,across,along
weapon_meshes=[]
for index,rel in enumerate(entry["weapons"]):
    path=SRC/rel;objs=import_source(path);physical=materials(objs,path.parent,True);assert physical
    bpy.context.view_layer.update()
    side="L" if entry["type"]=="gauntlet" and "_L." in path.name else "R"
    hand,pos,across,along=palm_basis(side)
    source_xyz=np.array([list(o.matrix_world@v.co) for o in physical for v in o.data.vertices])
    assert len(source_xyz)>10
    mean=source_xyz.mean(0);_,_,vh=np.linalg.svd(source_xyz-mean,full_matrices=False)
    axis=Vector(vh[0]);proj=(source_xyz-mean)@vh[0]
    length=float(proj.max()-proj.min())
    assert length>1e-6
    # Geometry-based preview grip: weapon origin only if consistent with shaft.
    # Sword grip is near the end closest to native origin; spear grip near center.
    origin=Vector((0,0,0));origin_proj=(origin-Vector(mean)).dot(axis)
    if entry["type"]=="gauntlet":
        grip=Vector(mean);target=along;frac=.5
    else:
        if abs(origin_proj-proj.max())<abs(origin_proj-proj.min()):axis.negate();proj=-proj;origin_proj=-origin_proj
        if entry["type"]=="pole":frac=.43
        else:frac=.12
        grip=Vector(mean)+axis*float(proj.min()+frac*(proj.max()-proj.min()))
        target=across
    q=axis.rotation_difference(target)
    root=bpy.data.objects.new("ResearchGrip_"+side+"_"+path.stem,None);scene.collection.objects.link(root)
    for o in objs:
        if o.parent not in objs:
            mw=o.matrix_world.copy();o.parent=root;o.matrix_world=mw
    root.matrix_world=Matrix.Translation(pos)@q.to_matrix().to_4x4()@Matrix.Translation(-grip)
    bpy.context.view_layer.update();mw=root.matrix_world.copy()
    root.parent=arm;root.parent_type="BONE";root.parent_bone=hand.name;root.matrix_world=mw
    bpy.context.view_layer.update()
    receipt["grips"].append({"weapon":rel,"hand":hand.name,"shaft_to_body_height":length/h,"position_fraction":frac,
          "status":"GEOMETRIC_PREVIEW; finger contact and final orientation not approved"})
    weapon_meshes.extend(physical)
# Render true imported geometry. Neutral materials approximate game shaders.
scene.render.resolution_x=1280;scene.render.resolution_y=720;scene.render.resolution_percentage=100
scene.render.fps=60
try:scene.render.engine="BLENDER_EEVEE_NEXT"
except:scene.render.engine="BLENDER_EEVEE"
scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGB"
scene.world=bpy.data.worlds.new("Studio neutral");scene.world.use_nodes=True
bg=scene.world.node_tree.nodes["Background"];bg.inputs[0].default_value=(.17,.19,.23,1);bg.inputs[1].default_value=.65
try:scene.view_settings.view_transform="Standard"
except:pass
center=(lo+hi)*.5
camd=bpy.data.cameras.new("Armed research");cam=bpy.data.objects.new("Armed research",camd);scene.collection.objects.link(cam);scene.camera=cam;camd.type="ORTHO";camd.clip_start=max(.00001,h*.0001);camd.clip_end=max(100,h*30)
def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
for name,pos,power in [("Key",front*1.8-right+up*1.6,500),("Fill",front*.7+right+up*.8,220),("Rim",-front*1.5+up*1.4,350)]:
    d=bpy.data.lights.new(name,"AREA");o=bpy.data.objects.new(name,d);scene.collection.objects.link(o);o.location=center+pos*h;aim(o,center);d.energy=power*(h/1.75)**2;d.size=h*.9
def view(angle,pts):
    a=math.radians(angle)
    cam.location=center+(front*math.cos(a)+right*math.sin(a)+up*.06)*h*4;aim(cam,center)
    q=cam.rotation_euler.to_matrix();r=q@Vector((1,0,0));u=q@Vector((0,1,0))
    xs=[v.dot(r) for v in pts];ys=[v.dot(u) for v in pts]
    cam.location+=r*((min(xs)+max(xs))/2-cam.location.dot(r))+u*((min(ys)+max(ys))/2-cam.location.dot(u))
    camd.ortho_scale=1.15*max(max(xs)-min(xs),(max(ys)-min(ys))*1280/720)
def render(name):
    scene.render.filepath=str(OUT/(name+".png"));bpy.ops.render.render(write_still=True)
allpts=points(weighted+weapon_meshes)
view(12,allpts);render("armed_front")
view(65,allpts);render("armed_angle")
receipt["status"]="ARMED_RENDERED_PENDING_VISUAL"
receipt["renders"]=[p.name for p in OUT.glob("*.png")]
save()
