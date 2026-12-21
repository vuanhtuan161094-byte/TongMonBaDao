"""Existing VFX Studio: imported master spectral audition, no gameplay.
Blender 4.0+; -- <kind> <input.glb> <output-dir>.
Dragon: genuine source Fly action, three azimuths. Fairy: STATIC material audition only.
"""
import bpy, math, sys, json, hashlib, struct
from pathlib import Path
from mathutils import Vector
kind, src, out = sys.argv[sys.argv.index("--")+1:]
src, out = Path(src), Path(out)
out.mkdir(parents=True, exist_ok=True)
raw = src.read_bytes()
assert raw[:4] == b"glTF" and struct.unpack_from("<I",raw,8)[0] == len(raw)
n, typ = struct.unpack_from("<II",raw,12)
assert typ == 0x4E4F534A
g = json.loads(raw[20:20+n])
assert all("uri" not in x or x["uri"].startswith("data:") for x in g.get("buffers",[])+g.get("images",[])), "External dependencies not allowed"
sha = hashlib.sha256(raw).hexdigest()
if kind == "fairy":
    assert sha == "1c4784138063471067f417834faa50b1d5437b7a1fb089df44fe197b8f5ae6e8"
else:
    assert g.get("skins") and any("fly" in a.get("name","").lower() for a in g.get("animations",[])), "No real Fly animation"
(out/"original.glb").write_bytes(raw)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(out/"original.glb"))
s=bpy.context.scene
s.render.engine="CYCLES"
s.cycles.device="CPU"
s.cycles.samples=16
s.cycles.use_denoising=False
s.cycles.use_adaptive_sampling=True
s.cycles.adaptive_threshold=.12
s.cycles.transparent_max_bounces=12
s.render.threads_mode="FIXED"
s.render.threads=4
s.render.resolution_x=512
s.render.resolution_y=512
s.render.resolution_percentage=100
s.render.film_transparent=True
s.render.image_settings.file_format="PNG"
s.render.image_settings.color_mode="RGBA"
s.render.fps=24
s.view_settings.view_transform="Standard"
meshes=[o for o in s.objects if o.type=="MESH" and not o.hide_render]
assert meshes
receipt={"candidate":kind,"source_sha256":sha,"source_animations":[a.get("name","") for a in g.get("animations",[])],"skins":len(g.get("skins",[])),"blender":bpy.app.version_string,"status":"IMPORTED_PENDING_RENDER","native_game":False,"owner_accepted":False}
def save(): (out/"receipt.json").write_text(json.dumps(receipt,indent=2))
save()
# glTF import typically uses NLA tracks per named source clip. Only select Fly.
ranges=[]
if kind=="dragon":
    for obj in s.objects:
        ad=obj.animation_data
        if not ad: continue
        hit=[tr for tr in ad.nla_tracks if "fly" in tr.name.lower() or any(st.action and "fly" in st.action.name.lower() for st in tr.strips)]
        if hit:
            ad.action=None
            for tr in ad.nla_tracks: tr.mute=tr not in hit
            for tr in hit:
                for st in tr.strips: ranges.append((st.frame_start,st.frame_end))
        elif ad.action and "fly" in ad.action.name.lower():
            ranges.append(tuple(ad.action.frame_range))
        else:
            for tr in ad.nla_tracks: tr.mute=True
            ad.action=None
    assert ranges, "Imported Fly action not assigned"
    start=max(r[0] for r in ranges); end=min(r[1] for r in ranges)
    assert end-start>=6
    frames=[round(start+(end-start)*i/15) for i in range(16)]
    assert len(set(frames))>=12
else:
    frames=[1]
receipt["source_frames"]=frames
# Fix a single camera fit for the entire source motion and all view directions.
points=[]
for f in frames:
    s.frame_set(f); bpy.context.view_layer.update()
    dg=bpy.context.evaluated_depsgraph_get()
    for ob in meshes:
        ev=ob.evaluated_get(dg)
        points.extend(ev.matrix_world@Vector(c) for c in ev.bound_box)
lo=Vector(tuple(min(p[i] for p in points) for i in range(3)))
hi=Vector(tuple(max(p[i] for p in points) for i in range(3)))
center=(lo+hi)/2; extent=max(hi-lo)
assert extent>0.0001
camdata=bpy.data.cameras.new("TMB fixed orthographic review")
camdata.type="ORTHO"; camdata.ortho_scale=extent*1.55; camdata.clip_end=max(100,extent*20)
cam=bpy.data.objects.new("Review camera",camdata);s.collection.objects.link(cam);s.camera=cam
# Preserve source base material detail in a separate spectral derivation.
for mat in list(bpy.data.materials):
    if not mat.use_nodes: continue
    nt=mat.node_tree; nodes=nt.nodes; links=nt.links
    p=next((x for x in nodes if x.type=="BSDF_PRINCIPLED"),None)
    output=next((x for x in nodes if x.type=="OUTPUT_MATERIAL"),None)
    if not p or not output: continue
    rgb=nodes.new("ShaderNodeRGBToBW")
    base=p.inputs["Base Color"]
    if base.is_linked: links.new(base.links[0].from_socket,rgb.inputs[0])
    else:
        c=nodes.new("ShaderNodeRGB");c.outputs[0].default_value=base.default_value;links.new(c.outputs[0],rgb.inputs[0])
    ramp=nodes.new("ShaderNodeValToRGB")
    colors=[(.0,(.10,.018,.002,1)),(.50,(.82,.28,.028,1)),(.84,(1,.81,.33,1)),(1,(1,.98,.85,1))] if kind=="dragon" else [(.0,(.055,.021,.15,1)),(.50,(.32,.19,.58,1)),(.84,(.79,.67,1,1)),(1,(.96,.94,1,1))]
    cr=ramp.color_ramp
    for j,(pos,col) in enumerate(colors):
        e=cr.elements[j] if j<2 else cr.elements.new(pos)
        e.position=pos;e.color=col
    links.new(rgb.outputs[0],ramp.inputs[0])
    layer=nodes.new("ShaderNodeLayerWeight")
    power=nodes.new("ShaderNodeMath");power.operation="POWER";power.inputs[1].default_value=2.0
    links.new(layer.outputs["Fresnel"],power.inputs[0])
    strength=nodes.new("ShaderNodeMapRange");strength.inputs["To Min"].default_value=.65;strength.inputs["To Max"].default_value=1.7;links.new(power.outputs[0],strength.inputs["Value"])
    emission=nodes.new("ShaderNodeEmission");links.new(ramp.outputs[0],emission.inputs["Color"]);links.new(strength.outputs[0],emission.inputs["Strength"])
    transparency=nodes.new("ShaderNodeBsdfTransparent")
    alpha=nodes.new("ShaderNodeMapRange");alpha.inputs["To Min"].default_value=.38;alpha.inputs["To Max"].default_value=.88;links.new(power.outputs[0],alpha.inputs["Value"])
    mix=nodes.new("ShaderNodeMixShader")
    links.new(alpha.outputs[0],mix.inputs[0]);links.new(transparency.outputs[0],mix.inputs[1]);links.new(emission.outputs[0],mix.inputs[2]);links.new(mix.outputs[0],output.inputs["Surface"])
    mat.name+=" | TMB spectral candidate"
bpy.ops.file.pack_all()
s.frame_set(frames[0])
bpy.context.preferences.filepaths.save_version=0
for angle in (0,135,270):
    a=math.radians(angle+45); el=math.radians(31.3)
    cam.location=center+Vector((math.sin(a)*math.cos(el),-math.cos(a)*math.cos(el),math.sin(el)))*extent*3
    cam.rotation_euler=(center-cam.location).to_track_quat("-Z","Y").to_euler()
    if angle==0: bpy.ops.wm.save_as_mainfile(filepath=str(out/"spectral_candidate.blend"))
    d=out/f"az{angle:03d}";d.mkdir(exist_ok=True)
    for i,f in enumerate(frames):
        s.frame_set(f);s.render.filepath=str(d/f"{i:03d}.png")
        bpy.ops.render.render(write_still=True)
        assert Path(s.render.filepath).stat().st_size>1000
receipt["status"]="RENDERED_PENDING_VISUAL" if kind=="dragon" else "STATIC_MATERIAL_ONLY"
receipt["directions"]=[0,135,270];receipt["frame_count"]=len(frames)*3
save()
