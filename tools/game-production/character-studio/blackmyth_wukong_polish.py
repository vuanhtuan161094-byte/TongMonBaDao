"""WK R2 lookdev: polish existing packed Blender master only, preserve native rig/action."""
import bpy,sys,pathlib,json,hashlib,math
import numpy as np
from mathutils import Vector
src,out=map(pathlib.Path,sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False)
s=bpy.context.scene
arm=next(o for o in s.objects if o.type=="ARMATURE" and len(o.data.bones)==254)
mesh=next(o for o in s.objects if o.type=="MESH" and len(o.data.vertices)==668081 and any(m.type=="ARMATURE" for m in o.modifiers))
assert arm.animation_data and arm.animation_data.action
s.frame_set(0);bpy.context.view_layer.update()
def rgb(h):
    def l(x):return x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4
    return tuple(l(int(h[i:i+2],16)/255) for i in (0,2,4))+(1,)
# Explicit authored palette. Preserve original UVs, texture luminance, normals and transparency.
# Mid tones deliberately lifted for game-scale readability. Gold is warm yellow, not dark copper.
pal={
"rope":("67401e","c69345","f4d38a",.12,.52),
"cloth":("50131b","aa2631","e9584b",.0,.47),
"leather":("2e1b13","6b452a","b18452",.04,.56),
"metal":("65421c","c69a48","f5dd97",.78,.32),
"object":("674023","c2934e","e8c781",.38,.40),
"staff":("531416","9e2723","f2d28c",.48,.32),
"skin":("7e5038","bc906c","dfb98e",0,.55),
"fur":("30201a","785333","bd9459",0,.57),
"eyes":("412814","98632d","ebc475",0,.24)}
kinds=["rope","cloth","skin","leather","metal","object","fur","fur","fur","skin","fur","staff","eyes","skin","fur","fur","fur","cloth"]
receipt={"status":"R2_PENDING_VISUAL","source_ci":51719102615,"source_blend_sha256":hashlib.sha256(src.read_bytes()).hexdigest(),"source_action":arm.animation_data.action.name,"vertices":len(mesh.data.vertices),"bones":len(arm.data.bones),"art_direction":"bright antique gold, vermilion silk, natural warm fur, neutral softbox","original_shader_restored":False,"materials":[]}
for i,m in enumerate(mesh.data.materials):
    kind=kinds[i];low,mid,high,metal,rough=pal[kind]
    nt=m.node_tree;bs=next(n for n in nt.nodes if n.type=="BSDF_PRINCIPLED")
    bs.inputs["Metallic"].default_value=metal;bs.inputs["Roughness"].default_value=rough
    cr=next((n for n in nt.nodes if n.type=="VALTORGB"),None)
    if cr:
        ramp=cr.color_ramp
        while len(ramp.elements)>2:ramp.elements.remove(ramp.elements[1])
        ramp.elements[0].position=0;ramp.elements[0].color=rgb(low)
        ramp.elements[1].position=.48;ramp.elements[1].color=rgb(high)
        ramp.elements.new(.10 if kind in ("metal","object","rope") else .14).color=rgb(mid)
        ramp.interpolation="EASE"
    else:bs.inputs["Base Color"].default_value=rgb(mid)
    for n in nt.nodes:
        if n.type=="NORMAL_MAP":n.inputs["Strength"].default_value=.32 if kind in ("skin","fur") else .72 if kind in ("metal","object") else .42
    if kind=="skin":
        bs.inputs["Subsurface Weight"].default_value=.075
        bs.inputs["Subsurface Radius"].default_value=(1,.42,.22)
    if kind=="fur":
        bs.inputs["Sheen Weight"].default_value=.14
    if kind=="cloth":
        bs.inputs["Sheen Weight"].default_value=.24
        bs.inputs["Coat Weight"].default_value=.08
        bs.inputs["Coat Roughness"].default_value=.38
    if kind=="metal":
        bs.inputs["Coat Weight"].default_value=.12
        bs.inputs["Coat Roughness"].default_value=.22
    if kind=="staff":
        # Select source blue shaft from RGB; keep carved ends gold.
        tx=next((n for n in nt.nodes if n.type=="TEX_IMAGE" and n.image and "jgb_01_d" in n.image.name.lower()),None)
        if tx:
            sep=nt.nodes.new("ShaderNodeSeparateColor");nt.links.new(tx.outputs["Color"],sep.inputs[0])
            mul=nt.nodes.new("ShaderNodeMath");mul.operation="MULTIPLY";mul.inputs[1].default_value=1.15;nt.links.new(sep.outputs["Red"],mul.inputs[0])
            delta=nt.nodes.new("ShaderNodeMath");delta.operation="SUBTRACT";nt.links.new(sep.outputs["Blue"],delta.inputs[0]);nt.links.new(mul.outputs[0],delta.inputs[1])
            mask=nt.nodes.new("ShaderNodeMapRange");mask.clamp=True;mask.inputs["From Min"].default_value=.005;mask.inputs["From Max"].default_value=.07;nt.links.new(delta.outputs[0],mask.inputs["Value"])
            gold=cr
            if gold:
                gold.color_ramp.elements[0].color=rgb("69431c");gold.color_ramp.elements[-1].color=rgb("f5d78c")
                gold.color_ramp.elements[1].color=rgb("bd9146")
                mix=nt.nodes.new("ShaderNodeMixRGB");mix.blend_type="MIX";nt.links.new(mask.outputs[0],mix.inputs[0]);nt.links.new(gold.outputs["Color"],mix.inputs[1]);mix.inputs[2].default_value=rgb("a22421")
                nt.links.new(mix.outputs[0],bs.inputs["Base Color"])
                rm=nt.nodes.new("ShaderNodeMapRange");rm.inputs["To Min"].default_value=.8;rm.inputs["To Max"].default_value=.12;nt.links.new(mask.outputs[0],rm.inputs["Value"]);nt.links.new(rm.outputs[0],bs.inputs["Metallic"])
    receipt["materials"].append({"slot":i,"kind":kind,"name":m.name,"metallic":metal,"roughness":rough,"source_uv_retained":True})
# Rebuild only lighting, do not touch armature or mesh.
for ob in list(s.objects):
    if ob.type=="LIGHT":bpy.data.objects.remove(ob,do_unlink=True)
ev=mesh.evaluated_get(bpy.context.evaluated_depsgraph_get())
pts=np.empty(len(ev.data.vertices)*3,dtype=np.float32);ev.data.vertices.foreach_get("co",pts);pts=pts.reshape(-1,3)
M=np.array(mesh.matrix_world);pts=pts@M[:3,:3].T+M[:3,3]
lo=pts.min(0);hi=pts.max(0);center=Vector((lo+hi)/2);h=float(hi[2]-lo[2]);assert .8<h<5
def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
# A bright broad source illuminates eyes and puts actual specular reflection into metal.
s.world.use_nodes=True;s.world.node_tree.nodes["Background"].inputs[0].default_value=(.35,.40,.46,1);s.world.node_tree.nodes["Background"].inputs[1].default_value=.62
for name,xyz,power,color,size in [
    ("R2 large key",(1.15,-1.5,1.4),1100,(1,.91,.81),1.0),
    ("R2 soft fill",(1.45,1.1,.35),750,(.86,.93,1),.95),
    ("R2 gold edge",(-1.0,.2,1.4),1250,(1,.79,.48),.58),
    ("R2 face card",(1.0,-.15,.18),175,(1,.96,.90),.65),
    ("R2 cool edge",(-.6,-1.3,.65),350,(.67,.80,1),.6)]:
    d=bpy.data.lights.new(name,"AREA");o=bpy.data.objects.new(name,d);s.collection.objects.link(o)
    d.energy=power*(h/1.8)**2;d.color=color;d.size=h*size;o.location=center+Vector(xyz)*h;aim(o,center)
s.render.engine="CYCLES";s.cycles.samples=32;s.cycles.use_denoising=True
s.render.resolution_x=1600;s.render.resolution_y=900;s.render.resolution_percentage=100;s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB"
s.view_settings.view_transform="AgX";s.view_settings.exposure=.35
cam=s.camera;cam.data.type="ORTHO";cam.data.clip_end=100
def set_shot(angle,close=False):
    target=center.copy()
    if close:
        head=next(p for p in arm.pose.bones if p.name.lower()=="head")
        target=arm.matrix_world@head.head+Vector((0,0,.06))
    cam.location=target+Vector((math.cos(angle),math.sin(angle),.06))*h*3;aim(cam,target)
    if close:cam.data.ortho_scale=h*.66
    else:
        rot=cam.rotation_euler.to_matrix();right=np.array(rot@Vector((1,0,0)));up=np.array(rot@Vector((0,1,0)));xs=pts@right;ys=pts@up
        cam.location+=Vector(right)*((xs.min()+xs.max())/2-cam.location.dot(Vector(right)))+Vector(up)*((ys.min()+ys.max())/2-cam.location.dot(Vector(up)))
        cam.data.ortho_scale=1.08*max(float(np.ptp(xs)),float(np.ptp(ys))*16/9)
set_shot(-.48)
bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(out/"WK_R2_lookdev.blend"),compress=True)
(out/"receipt.json").write_text(json.dumps(receipt,ensure_ascii=False,indent=2))
for name,angle,close in [("WK_R2_threequarter",-.48,False),("WK_R2_front",-.76,False),("WK_R2_face",-.55,True)]:
    set_shot(angle,close);s.render.filepath=str(out/(name+".png"));bpy.ops.render.render(write_still=True)
receipt["status"]="R2_RENDERED_PENDING_VISUAL"
receipt["renders"]=[{"file":p.name,"sha256":hashlib.sha256(p.read_bytes()).hexdigest()} for p in out.glob("*.png")]
(out/"receipt.json").write_text(json.dumps(receipt,ensure_ascii=False,indent=2))
