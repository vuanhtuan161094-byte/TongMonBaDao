"""Final color correction on the existing packed Great Sage R2 .blend.
No intake, geometry edits, rig edits, animation edits or new studio.
"""
import bpy,sys,pathlib,json,hashlib,math
import numpy as np
from mathutils import Vector
src,receipt_path,out=map(pathlib.Path,sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    h=hashlib.sha256()
    with p.open("rb") as f:
        for b in iter(lambda:f.read(1<<20),b""):h.update(b)
    return h.hexdigest()
prior=json.loads(receipt_path.read_text(encoding="utf8"))
assert prior["status"]=="OUTFIT_RENDERED_PENDING_VISUAL" and prior["verified_textures"]==27
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False)
s=bpy.context.scene
parts={}
for row in prior["parts"]:
    candidates=[o for o in s.objects if o.type=="MESH" and not o.hide_render and len(o.data.vertices)==row["vertices"] and any(m.type=="ARMATURE" for m in o.modifiers)]
    assert len(candidates)==1,(row["part"],len(candidates))
    parts[row["part"]]=candidates[0]
assert set(parts)=={"head","body","arm","foot"}
def signature():
    h=hashlib.sha256()
    for part,o in sorted(parts.items()):
        h.update(part.encode())
        a=np.empty(len(o.data.vertices)*3,dtype="f4");o.data.vertices.foreach_get("co",a);h.update(a.tobytes())
        for v in o.data.vertices:
            for g in v.groups:h.update(("%d:%d:%.9g;"%(v.index,g.group,g.weight)).encode())
        arm=next(m.object for m in o.modifiers if m.type=="ARMATURE")
        for bone in arm.data.bones:
            h.update(bone.name.encode());h.update(np.array(bone.matrix_local,dtype="f4").tobytes())
    return h.hexdigest()
before=signature()
rec={"status":"R3_WORKING","source_run":51725827933,"source_blend_sha256":sha(src),"source_meshes":prior["parts"],"verified_textures":27,"pose":prior["pose"],"original_shader_restored":False,"rig_geometry_weight_before":before,"materials":[]}
def save(): (out/"receipt.json").write_text(json.dumps(rec,ensure_ascii=False,indent=2),encoding="utf8")
def rgb(h):
    def l(x):return x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4
    return tuple(l(int(h[i:i+2],16)/255) for i in (0,2,4))+(1,)
# Saturated yet controlled antique-gold, vermilion, warm chestnut fur.
# The positions operate on linear-light luminance, not sRGB values.
pal={
 "gold":("35210f","92601f","d6ad54",.065,.19,.56,.82,.35),
 "silk":("24030b","821019","b32c2c",.035,.15,.45,.00,.54),
 "rope":("342111","885823","c29a50",.045,.18,.53,.06,.60),
 "plume":("1d1513","793722","b37540",.030,.15,.50,.00,.64),
 "skin":("4f2d1d","9f6d48","c49a74",.04,.22,.65,.00,.58),
 "fur":("1c120c","593b22","9b7143",.045,.22,.64,.00,.66),
 "eye":("1f140d","80501d","c38f42",.03,.19,.65,.00,.25),
 "other":("28211b","62462c","92734f",.04,.20,.6,.04,.68)
}
for row in prior["materials"]:
    o=parts[row["part"]];i=row["slot"];kind=row["palette"]
    m=o.data.materials[i].copy();o.data.materials[i]=m;m.name="R3_"+row["part"]+"_"+str(i)+"_"+kind
    nt=m.node_tree;bs=next(n for n in nt.nodes if n.type=="BSDF_PRINCIPLED")
    low,mid,hi,p0,p1,p2,metal,rough=pal[kind]
    cr=next((n for n in nt.nodes if n.type=="VALTORGB"),None)
    if cr:
        ramp=cr.color_ramp
        while len(ramp.elements)>2:ramp.elements.remove(ramp.elements[1])
        ramp.elements[0].position=p0;ramp.elements[0].color=rgb(low)
        ramp.elements[1].position=p2;ramp.elements[1].color=rgb(hi)
        ramp.elements.new(p1).color=rgb(mid);ramp.interpolation="LINEAR"
        # A subtle local cavity multiplier darkens real engraved recesses; no painted screen effects.
        if kind=="gold":
            ao=nt.nodes.new("ShaderNodeAmbientOcclusion");ao.inputs["Distance"].default_value=.018
            ao.inputs["Color"].default_value=(1,1,1,1)
            mix=nt.nodes.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";mix.inputs[0].default_value=.32
            nt.links.new(cr.outputs["Color"],mix.inputs[1]);nt.links.new(ao.outputs["AO"],mix.inputs[2])
            nt.links.new(mix.outputs[0],bs.inputs["Base Color"])
    else:bs.inputs["Base Color"].default_value=rgb(mid)
    bs.inputs["Metallic"].default_value=metal;bs.inputs["Roughness"].default_value=rough
    if kind=="gold":
        for link in list(bs.inputs["Metallic"].links):
            n=link.from_node
            if n.type=="MAP_RANGE":
                n.inputs["From Min"].default_value=.035;n.inputs["From Max"].default_value=.26
                n.inputs["To Min"].default_value=.58;n.inputs["To Max"].default_value=.94
        for link in list(bs.inputs["Roughness"].links):
            n=link.from_node
            if n.type=="MAP_RANGE":
                n.inputs["From Min"].default_value=.035;n.inputs["From Max"].default_value=.48
                n.inputs["To Min"].default_value=.52;n.inputs["To Max"].default_value=.29
        bs.inputs["Coat Weight"].default_value=.035
    else:
        bs.inputs["Coat Weight"].default_value=.025 if kind=="silk" else 0
        bs.inputs["Specular IOR Level"].default_value=.32 if kind in ("skin","fur","plume") else .42
    if kind=="silk":bs.inputs["Sheen Weight"].default_value=.14
    if kind=="fur":bs.inputs["Sheen Weight"].default_value=.025
    if kind=="skin":
        bs.inputs["Subsurface Weight"].default_value=.035
        bs.inputs["Subsurface Scale"].default_value=.012
    for n in nt.nodes:
        if n.type=="NORMAL_MAP":n.inputs["Strength"].default_value=.64 if kind=="gold" else .30 if kind=="skin" else .42
    rec["materials"].append({"part":row["part"],"slot":i,"kind":kind,"palette":[low,mid,hi],"source_diffuse":row["diffuse"],"source_normal":row["normal"],"source_alpha":row["alpha"]})
# Correct the flat high-key R2 lights, retaining the same positions and rig.
factors={"Silk softbox":.53,"Front fill":.25,"Gold rim":.47,"Face light":.22,"Cool edge":.34}
for o in s.objects:
    if o.type=="LIGHT":
        f=factors.get(o.name,.35);o.data.energy*=f
        if o.name=="Gold rim":o.data.color=(1,.84,.56)
# Separate visible backdrop from ambient illumination for controlled dark background.
w=s.world.node_tree;n=w.nodes;bg=n.get("Background")
bg.inputs["Color"].default_value=(.24,.28,.35,1);bg.inputs["Strength"].default_value=.19
outnode=next(x for x in n if x.type=="OUTPUT_WORLD")
camera_bg=n.new("ShaderNodeBackground");camera_bg.inputs["Color"].default_value=(.042,.055,.075,1);camera_bg.inputs["Strength"].default_value=.75
lp=n.new("ShaderNodeLightPath");mix=n.new("ShaderNodeMixShader")
w.links.new(lp.outputs["Is Camera Ray"],mix.inputs[0]);w.links.new(bg.outputs[0],mix.inputs[1]);w.links.new(camera_bg.outputs[0],mix.inputs[2]);w.links.new(mix.outputs[0],outnode.inputs["Surface"])
s.view_settings.view_transform="AgX"
try:s.view_settings.look="AgX - Medium High Contrast"
except TypeError:pass
s.view_settings.exposure=-.40
s.render.engine="CYCLES";s.cycles.samples=32;s.cycles.use_denoising=True
s.render.resolution_x=1600;s.render.resolution_y=900;s.render.resolution_percentage=100
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB"
bpy.context.view_layer.update()
pts=[]
for o in parts.values():
    ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
    p=np.empty(len(ev.data.vertices)*3,dtype="f4");ev.data.vertices.foreach_get("co",p);p=p.reshape(-1,3)
    M=np.array(o.matrix_world);pts.append(p@M[:3,:3].T+M[:3,3])
pts=np.concatenate(pts);lo=pts.min(0);hi=pts.max(0);center=Vector((lo+hi)/2);h=float(hi[2]-lo[2])
cam=s.camera
def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
def shot(angle,close=False):
    target=center.copy()
    if close:
        ar=next(m.object for m in parts["head"].modifiers if m.type=="ARMATURE")
        head=ar.pose.bones.get("head8") or ar.pose.bones.get("head")
        assert head
        target=ar.matrix_world@head.head+Vector((0,0,-.06))
    cam.location=target+Vector((math.cos(angle),math.sin(angle),.07))*h*3;aim(cam,target)
    if close:cam.data.ortho_scale=h*.52
    else:
        rot=cam.rotation_euler.to_matrix();right=np.array(rot@Vector((1,0,0)));up=np.array(rot@Vector((0,1,0)));xs=pts@right;ys=pts@up
        cam.location+=Vector(right)*((xs.min()+xs.max())/2-cam.location.dot(Vector(right)))+Vector(up)*((ys.min()+ys.max())/2-cam.location.dot(Vector(up)))
        cam.data.ortho_scale=1.10*max(float(np.ptp(xs)),float(np.ptp(ys))*16/9)
rec["rig_geometry_weight_after"]=signature();assert rec["rig_geometry_weight_after"]==before
rec["status"]="R3_MATERIALS_READY";rec["exposure"]=s.view_settings.exposure;rec["look"]=s.view_settings.look;rec["lights"]={o.name:o.data.energy for o in s.objects if o.type=="LIGHT"};save()
shot(-.48);bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(out/"WK_Dasheng_R3_review.blend"),compress=True)
for name,a,close in [("WK_Dasheng_R3_full",-.48,False),("WK_Dasheng_R3_face",-.35,True)]:
    shot(a,close);s.render.filepath=str(out/(name+".png"));bpy.ops.render.render(write_still=True)
    rec.setdefault("renders",[]).append({"file":name+".png","sha256":sha(out/(name+".png"))});save()
rec["status"]="R3_RENDERED_PENDING_VISUAL";save()
