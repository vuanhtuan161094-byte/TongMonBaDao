"""Great Sage final polish from R3. No geometry, rig, texture or outfit replacement."""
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
assert prior["status"]=="R3_RENDERED_PENDING_VISUAL" and prior["verified_textures"]==27
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False)
s=bpy.context.scene
parts={}
for row in prior["source_meshes"]:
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
assert before==prior["rig_geometry_weight_after"],"R3 source signature mismatch"
rec={"status":"FINAL_WORKING","source_run":51727165192,"source_blend_sha256":sha(src),"source_meshes":prior["source_meshes"],"verified_textures":27,"pose":prior["pose"],"original_shader_restored":False,"rig_geometry_weight_before":before,"materials":[]}
def save(): (out/"receipt.json").write_text(json.dumps(rec,ensure_ascii=False,indent=2),encoding="utf8")
def rgb(h):
    def l(x):return x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4
    return tuple(l(int(h[i:i+2],16)/255) for i in (0,2,4))+(1,)
# Restrained final pass: preserve gold, normal maps, source UVs, mesh, rig and textures.
def ramp_colors(nt,colors,positions=None):
    n=next((n for n in nt.nodes if n.type=="VALTORGB"),None)
    if n is None:return False
    e=n.color_ramp.elements
    assert len(e)==3
    for i,x in enumerate(e):x.color=rgb(colors[i])
    if positions:
        for i,x in enumerate(e):x.position=positions[i]
    return True
def maprange(nt,link,a,b,c=0,d=1):
    n=nt.nodes.new("ShaderNodeMapRange");n.clamp=True;n.interpolation_type="SMOOTHERSTEP"
    for k,v in (("From Min",a),("From Max",b),("To Min",c),("To Max",d)):n.inputs[k].default_value=v
    nt.links.new(link,n.inputs["Value"]);return n.outputs[0]
def multiply(nt,a,b):
    n=nt.nodes.new("ShaderNodeMath");n.operation="MULTIPLY";nt.links.new(a,n.inputs[0]);nt.links.new(b,n.inputs[1]);return n.outputs[0]
for row in prior["materials"]:
    o=parts[row["part"]];i=row["slot"];kind=row["kind"];m=o.data.materials[i]
    nt=m.node_tree;bs=next(n for n in nt.nodes if n.type=="BSDF_PRINCIPLED")
    edits=[]
    if kind=="silk":
        if not ramp_colors(nt,("390610","a91c26","d24a3b"),(.025,.135,.45)):
            bs.inputs["Base Color"].default_value=rgb("a91c26")
        bs.inputs["Sheen Weight"].default_value=.18
        edits.append("vermilion lifted; dark fold detail retained")
    elif kind=="fur":
        ramp_colors(nt,("21150d","624123","aa8050"))
        # Existing transparent hair cards only: a restrained opacity lift, not new hair geometry.
        for lk in list(bs.inputs["Alpha"].links):
            alpha=lk.from_socket
            m1=nt.nodes.new("ShaderNodeMath");m1.operation="POWER";m1.inputs[1].default_value=.82
            nt.links.new(alpha,m1.inputs[0]);nt.links.new(m1.outputs[0],bs.inputs["Alpha"])
            edits.append("native hair coverage + subtle opacity")
        bs.inputs["Specular IOR Level"].default_value=.29
    elif kind=="skin":
        if not ramp_colors(nt,("573a27","a67753","cba17a")):
            bs.inputs["Base Color"].default_value=rgb("a67753")
        bs.inputs["Subsurface Weight"].default_value=.04
        bs.inputs["Roughness"].default_value=.62
        # Upper head only: soften the bare-looking scalp using the existing skin surface.
        # Coordinates derived from this slot's actual bind mesh, not guessed anatomy.
        # Do not touch the face below the upper scalp or create extra mesh/hair cards.
        if row["part"]=="head" and "head_d" in str(row.get("source_diffuse","")).lower():
            vi=sorted({v for p in o.data.polygons if p.material_index==i for v in p.vertices})
            q=np.array([o.data.vertices[v].co[:] for v in vi],dtype=float)
            lo=q.min(0);hi=q.max(0);span=hi-lo
            assert span[2]>0 and span[0]>0
            tc=nt.nodes.new("ShaderNodeTexCoord")
            sep=nt.nodes.new("ShaderNodeSeparateXYZ");nt.links.new(tc.outputs["Object"],sep.inputs[0])
            # Start near top quarter, with smooth falloff and reduced weight on the forward-facing forehead.
            zmask=maprange(nt,sep.outputs["Z"],lo[2]+.72*span[2],lo[2]+.91*span[2])
            xmask=maprange(nt,sep.outputs["X"],lo[0]+.36*span[0],lo[0]+.83*span[0],1,.38)
            mask=multiply(nt,zmask,xmask)
            # Fine directional tonal variation on scalp, material-only; source texture still underlies blend.
            v=nt.nodes.new("ShaderNodeVectorMath");v.operation="MULTIPLY";v.inputs[1].default_value=(1.4,1.4,.22)
            nt.links.new(tc.outputs["Object"],v.inputs[0])
            noise=nt.nodes.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=1.9;noise.inputs["Detail"].default_value=2.0
            nt.links.new(v.outputs["Vector"],noise.inputs["Vector"])
            nr=nt.nodes.new("ShaderNodeValToRGB")
            nr.color_ramp.elements[0].color=rgb("352417");nr.color_ramp.elements[1].color=rgb("705034")
            nt.links.new(noise.outputs["Fac"],nr.inputs[0])
            mix=nt.nodes.new("ShaderNodeMixRGB");mix.blend_type="MIX"
            for lk in list(bs.inputs["Base Color"].links):nt.links.new(lk.from_socket,mix.inputs[1])
            if not mix.inputs[1].is_linked:mix.inputs[1].default_value=bs.inputs["Base Color"].default_value
            nt.links.new(mask,mix.inputs[0]);nt.links.new(nr.outputs["Color"],mix.inputs[2]);nt.links.new(mix.outputs[0],bs.inputs["Base Color"])
            edits.append("scalp-only chestnut tonal coverage (shader, no geometry)")
            rec["scalp_mask_bind_bounds"]={"min":lo.tolist(),"max":hi.tolist()}
        edits.append("warm skin, softer specular")
    elif kind=="eye":
        ramp_colors(nt,("1f130c","704b27","b58b50"))
        bs.inputs["Roughness"].default_value=.28
        bs.inputs["Specular IOR Level"].default_value=.34
        edits.append("restrained iris highlights")
    rec["materials"].append({**row,"final_edits":edits})
# Preserve the R3 studio setup and gold shader. Gentle midtone lift only.
s.view_settings.exposure=-.22
for o in s.objects:
    if o.type=="LIGHT" and o.name in ("Front fill","Face light"):
        o.data.energy*=1.10 if o.name=="Front fill" else 1.06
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
rec["status"]="FINAL_MATERIALS_READY";rec["exposure"]=s.view_settings.exposure;rec["look"]=s.view_settings.look;rec["lights"]={o.name:o.data.energy for o in s.objects if o.type=="LIGHT"};save()
shot(-.48);bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(out/"WK_Dasheng_FINAL_review.blend"),compress=True)
for name,a,close in [("WK_Dasheng_FINAL_full",-.48,False),("WK_Dasheng_FINAL_face",-.35,True)]:
    shot(a,close);s.render.filepath=str(out/(name+".png"));bpy.ops.render.render(write_still=True)
    rec.setdefault("renders",[]).append({"file":name+".png","sha256":sha(out/(name+".png"))});save()
rec["status"]="FINAL_RENDERED_PENDING_VISUAL";save()
