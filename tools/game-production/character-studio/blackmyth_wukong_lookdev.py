"""WK premium lookdev: reuse recovered mesh, source PNGs and PSA; no retarget.
Blender 5.3.1, static approval only. Artist-authored PBR palette, not original game shader.
"""
import bpy,sys,pathlib,zipfile,json,hashlib,math,re,struct
import numpy as np
from mathutils import Vector
prior,tex,pose,addon,out=map(pathlib.Path,sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
receipt={"status":"LOOKDEV_PENDING_VISUAL","source_run":51708430931,"texture_run":51711360880,"art_direction":"antique gold / oxblood silk / warm brown fur","materials":[],"original_shader_restored":False}
def save(): (out/"receipt.json").write_text(json.dumps(receipt,ensure_ascii=False,indent=2),encoding="utf8")
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
wheel=next(addon.glob("io_scene_psk_psa/wheels/*.whl"));unpack=out.parent/"lookdev-wheel"
with zipfile.ZipFile(wheel) as z:z.extractall(unpack)
sys.path[:0]=[str(unpack),str(addon)]
import io_scene_psk_psa as plug
plug.register()
from psk_psa_py.psk.reader import read_psk_from_file
from io_scene_psk_psa.psk.importer import PskImportOptions,import_psk
from psk_psa_py.psa.reader import PsaReader
from io_scene_psk_psa.psa.importer import PsaImportOptions,import_psa
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
src=max((prior/"export"/"Wukong").rglob("*.pskx"),key=lambda p:p.stat().st_size)
assert sha(src)=="d705864867537694a0bb9a7384d4174243f269f31dbf9d16a923956e6216a810"
opts=PskImportOptions();opts.bone_orientation="ORIGINAL";opts.scale=.01
res=import_psk(read_psk_from_file(str(src)),bpy.context,"Wukong",opts)
mesh=res.mesh_object;arm=res.armature_object
assert len(mesh.data.vertices)==668081 and len(arm.data.bones)==254
# Preserve native transforms and geometry; compare imported action bounds to known sane source pose.
psa=next(pose.rglob("AS_Wukong_V4_stand.psa"))
receipt.update(mesh_sha256=sha(src),psa_sha256=sha(psa),vertices=len(mesh.data.vertices),bones=len(arm.data.bones),blender=bpy.app.version_string)
ad=arm.animation_data_create()
with PsaReader.from_path(str(psa)) as reader:
    po=PsaImportOptions(sequence_names=list(reader.sequences),fps_source="CUSTOM",fps_custom=60,translation_scale=1.0,should_use_fake_user=True,should_write_metadata=False)
    result=import_psa(bpy.context,reader,arm,po)
action=next(a for a in bpy.data.actions if a.name=="AS_Wukong_V4_stand")
ad.action=action;ad.action_slot=action.slots[0]
s.render.fps=60;s.frame_set(0);bpy.context.view_layer.update()
def chunks(raw):
    c={};o=0
    while o<len(raw):
        k,f,sz,n=struct.unpack_from("<20siii",raw,o);o+=32
        assert sz>=0 and n>=0 and o+sz*n<=len(raw)
        c[k.rstrip(b"\0").decode()]=(sz,n,raw[o:o+sz*n]);o+=sz*n
    return c
# Exact independent ActorX FK comparison, no synthetic pose.
from mathutils import Quaternion
c=chunks(src.read_bytes());ac=chunks(psa.read_bytes());b=c["REFSKELT"][2]
bones=[struct.unpack_from("<64siii4f3f",b,i) for i in range(0,len(b),120)]
nb=len(bones);parents=[x[3] for x in bones]
def world(q,p,sc):
    m=np.zeros((nb,4,4));m[:,3,3]=1
    for i in range(nb):
        x,y,z,w=q[i];qq=Quaternion((w,x,y,z))
        if i:qq.conjugate()
        m[i,:3,:3]=np.array(qq.to_matrix())*sc[i][None,:]
        m[i,:3,3]=p[i]
        if i and parents[i]>=0:m[i]=m[parents[i]]@m[i]
    return m
bp=np.array([x[8:11] for x in bones]);bq=np.array([x[4:8] for x in bones])
bind=world(bq,bp,np.ones_like(bp))
keys=np.frombuffer(ac["ANIMKEYS"][2],dtype="<f4").reshape(-1,nb,8)
scale=np.frombuffer(ac["SCALEKEYS"][2],dtype="<f4").reshape(-1,nb,4)
g=world(keys[0,:,3:7],keys[0,:,:3],scale[0,:,:3])
p0=np.frombuffer(c["PNTS0000"][2],dtype="<f4").reshape(-1,3)
W=np.frombuffer(c["RAWWEIGHTS"][2],dtype=[("w","<f4"),("v","<i4"),("b","<i4")])
local=np.einsum("nij,nj->ni",np.linalg.inv(bind)[W["b"]],np.column_stack([p0,np.ones(len(p0))])[W["v"]])
v=np.einsum("nij,nj->ni",g[W["b"],:3,:],local)*W["w"][:,None]
target=np.stack([np.bincount(W["v"],weights=v[:,k],minlength=len(p0)) for k in range(3)],axis=-1)
# Imported rest coordinates equal the PSK point array, in cm; verify instead of assuming.
rest=np.empty(len(p0)*3,dtype=np.float32);mesh.data.vertices.foreach_get("co",rest);rest=rest.reshape(-1,3)
assert np.max(np.abs(rest-p0))<.001,"unexpected importer coordinate/vertex ordering"
ev=mesh.evaluated_get(bpy.context.evaluated_depsgraph_get());actual=np.empty(len(p0)*3,dtype=np.float32);ev.data.vertices.foreach_get("co",actual);actual=actual.reshape(-1,3)
err=np.linalg.norm(actual-target,axis=1)
receipt["pose_check"]={"translation_scale":1.0,"mean_cm_error":float(err.mean()),"p99_cm_error":float(np.quantile(err,.99)),"warnings":result.warnings}
# If Blender evaluation is not equivalent, render a verified FK snapshot only; native rig remains intact.
hero=mesh
if np.quantile(err,.99)>1.0:
    hero=mesh.copy();hero.data=mesh.data.copy();s.collection.objects.link(hero)
    hero.name="LOOKDEV_SOURCE_FK_FRAME0";hero.modifiers.clear();hero.parent=None
    hero.matrix_world=mesh.matrix_world.copy();hero.data.vertices.foreach_set("co",target.astype("f4").ravel())
    hero.data.update();mesh.hide_render=True;mesh.hide_set(True)
    receipt["pose_check"]["mode"]="independent_native_FK_static_snapshot; original armature preserved"
else:receipt["pose_check"]["mode"]="native_Blender_action_verified_against_FK"
save()
# Full source PNGs, not the downsampled RGBA contact sheet.
images={p.stem.casefold():p for p in (tex/"textures"/"Wukong").glob("*.png")}
def texnode(nt,key,noncolor=False):
    p=images.get(key.casefold())
    if not p:return None
    im=bpy.data.images.load(str(p),check_existing=True)
    # Alpha is not opacity for diffuse. STRAIGHT avoids premultiplication of packed masks.
    im.alpha_mode="CHANNEL_PACKED"
    if noncolor:im.colorspace_settings.name="Non-Color"
    n=nt.nodes.new("ShaderNodeTexImage");n.image=im
    return n
def rgb(s):
    def l(x):return x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4
    return tuple(l(int(s[i:i+2],16)/255) for i in (0,2,4))+(1,)
def ramp(nt,link,low,high,bs):
    g=nt.nodes.new("ShaderNodeRGBToBW");nt.links.new(link,g.inputs[0])
    cr=nt.nodes.new("ShaderNodeValToRGB");nt.links.new(g.outputs[0],cr.inputs[0]);cr.color_ramp.elements[0].position=.015;cr.color_ramp.elements[0].color=rgb(low);cr.color_ramp.elements[1].position=.75;cr.color_ramp.elements[1].color=rgb(high)
    nt.links.new(cr.outputs["Color"],bs.inputs["Base Color"])
# Source material slots (duplicates are intentional). Palette is a deliberate restyle, not original color recovery.
palette={
"rope":("4b2813","d9ad5c",.18,.53),
"cloth":("350910","c54436",.03,.55),
"leather":("24110a","895333",.08,.55),
"metal":("4a260c","efc276",.82,.32),
"object":("39200e","cda05a",.42,.42),
"staff":("390b09","e4b66b",.62,.36),
"skin":("472c20","c79670",0,.65),
"fur":("26130b","a66d35",0,.72),
"eyes":("3c210c","c79735",0,.2)
}
slotkind=["rope","cloth","skin","leather","metal","object","fur","fur","fur","skin","fur","staff","eyes","skin","fur","fur","fur","cloth"]
for i,m0 in enumerate(mesh.data.materials):
    # Separate all slots to avoid changing other materials sharing an object.
    m=m0.copy();mesh.data.materials[i]=m
    if hero!=mesh:hero.data.materials[i]=m
    kind=slotkind[i];low,high,metal,rough=palette[kind];m.use_nodes=True;nt=m.node_tree;nt.nodes.clear()
    output=nt.nodes.new("ShaderNodeOutputMaterial");bs=nt.nodes.new("ShaderNodeBsdfPrincipled");nt.links.new(bs.outputs["BSDF"],output.inputs["Surface"])
    bs.inputs["Base Color"].default_value=rgb(high);bs.inputs["Metallic"].default_value=metal;bs.inputs["Roughness"].default_value=rough
    key=re.sub(r"\.\d{3}$","",m0.name).removesuffix("CZ")
    if kind=="fur":key="HairTexture_basecolor"
    elif kind=="eyes":key="T_EyeIrisBaseColor"
    tx=texnode(nt,key)
    if tx:
        # Preserve source engraved patterns / woven details, with artist-defined palette.
        # For skin, validate actual RGB before using: blank texture gets honest fallback.
        arr=np.empty(len(tx.image.pixels),dtype=np.float32);tx.image.pixels.foreach_get(arr)
        valid=float(np.max(arr.reshape(-1,4)[:,:3]))>.005
        if valid:ramp(nt,tx.outputs["Color"],low,high,bs)
        else:bs.inputs["Base Color"].default_value=rgb("9d6d4c" if kind=="skin" else high)
    else:valid=False
    if kind=="skin":
        bs.inputs["Subsurface Weight"].default_value=.055
        bs.inputs["Subsurface Radius"].default_value=(1,.42,.23)
    if kind=="cloth":bs.inputs["Sheen Weight"].default_value=.32
    normalkey=key[:-2]+"_N" if key.lower().endswith("_d") else ("HairTexture_normal" if kind=="fur" else "")
    n=texnode(nt,normalkey,True) if normalkey else None
    if n:
        nm=nt.nodes.new("ShaderNodeNormalMap");nm.inputs["Strength"].default_value=.55
        nt.links.new(n.outputs["Color"],nm.inputs["Color"]);nt.links.new(nm.outputs["Normal"],bs.inputs["Normal"])
    # Only the slots explicitly labelled transparent use authored hair alpha; opaque hair uses strand color.
    alpha=None
    if i in (7,10):
        alpha=texnode(nt,"T_wukong_hair_alpha",True)
        if alpha:
            nt.links.new(alpha.outputs["Color"],bs.inputs["Alpha"])
            if hasattr(m,"surface_render_method"):m.surface_render_method="DITHERED"
    receipt["materials"].append({"slot":i,"source":m0.name,"kind":kind,"diffuse":tx.image.name if tx and valid else None,"normal":n.image.name if n else None,"alpha":alpha.image.name if alpha else None,"palette_fallback":not valid})
save()
s.render.engine="CYCLES";s.cycles.samples=16;s.cycles.use_denoising=True
s.render.resolution_x=1280;s.render.resolution_y=720;s.render.resolution_percentage=100;s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB"
s.view_settings.view_transform="AgX"
s.world=bpy.data.worlds.new("Warm neutral studio");s.world.use_nodes=True;s.world.node_tree.nodes["Background"].inputs[0].default_value=(.12,.15,.20,1);s.world.node_tree.nodes["Background"].inputs[1].default_value=.35
bpy.context.view_layer.update()
ev=hero.evaluated_get(bpy.context.evaluated_depsgraph_get())
pts=np.empty(len(ev.data.vertices)*3,dtype=np.float32);ev.data.vertices.foreach_get("co",pts);pts=pts.reshape(-1,3)
M=np.array(hero.matrix_world);pts=pts@M[:3,:3].T+M[:3,3]
lo=pts.min(0);hi=pts.max(0);center=Vector((lo+hi)/2);h=float(hi[2]-lo[2]);assert .8<h<5
# Source facing is +X (prior geometry review); camera on +X. Keep complete weapon in full views.
camd=bpy.data.cameras.new("WK beauty");cam=bpy.data.objects.new("WK beauty",camd);s.collection.objects.link(cam);s.camera=cam;camd.type="ORTHO";camd.clip_end=100
def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
lights=[]
for name,xyz,power,color in [("Soft key",(2,-2,2.2),500,(1,.83,.66)),("Cool fill",(2,2,1),180,(.68,.81,1)),("Golden rim",(-1,0,2),650,(1,.68,.36))]:
    d=bpy.data.lights.new(name,"AREA");o=bpy.data.objects.new(name,d);s.collection.objects.link(o);d.energy=power*(h/1.8)**2;d.color=color;d.size=h*.85;o.location=center+Vector(xyz)*h;aim(o,center);lights.append(o)
def shot(name,angle,close=False):
    v=Vector((math.cos(angle),math.sin(angle),.1))
    target=center.copy()
    if close:
        target.z=float(hi[2])-h*.15
        # use actual head bone when available, not arbitrary overall weapon bounds
        head=next((p for p in arm.pose.bones if p.name.lower()=="head"),None)
        if head and hero==mesh:target=arm.matrix_world@head.head+Vector((0,0,.10))
    cam.location=target+v*h*3;aim(cam,target)
    if close:camd.ortho_scale=h*.63
    else:
        q=cam.rotation_euler.to_matrix();right=np.array(q@Vector((1,0,0)));up=np.array(q@Vector((0,1,0)))
        xs=pts@right;ys=pts@up
        cam.location+=Vector(right)*((xs.min()+xs.max())/2-cam.location.dot(Vector(right)))+Vector(up)*((ys.min()+ys.max())/2-cam.location.dot(Vector(up)))
        camd.ortho_scale=1.12*max(float(xs.ptp()) if hasattr(xs,"ptp") and np.__version__.startswith("1.") else float(np.ptp(xs)),float(np.ptp(ys))*1280/720)
    s.render.filepath=str(out/(name+".png"));bpy.ops.render.render(write_still=True)
# Save before rendering; avoid prior timeout losing the editable file. Review only, not golden.
bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(out/"WK_lookdev_review.blend"))
for n,a,c in [("WK_threequarter",-.48,False),("WK_front",0,False),("WK_face",-.32,True)]:shot(n,a,c)
receipt["status"]="RENDERED_PENDING_VISUAL";receipt["renders"]=[{"file":p.name,"sha256":sha(p)} for p in out.glob("*.png")];save()
