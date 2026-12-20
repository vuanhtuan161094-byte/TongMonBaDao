"""FBR01: artist-authored alternative head auditions, not new master design.
Uses official CC0 Blender Studio asset bundle. F01 remains frozen.
Render cropped head/neck only, no identity deformation, no runtime integration.
"""
import bpy, sys, json, math, hashlib
from pathlib import Path
from mathutils import Vector
bundle,out=map(lambda s:Path(s).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
sha=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
files=sorted(bundle.rglob("*.blend"))
assert files,"No BLEND in official bundle"
inventory=[]
for f in files:
    with bpy.data.libraries.load(str(f),link=False) as (src,dst):
        inventory.extend((f,n) for n in src.collections if n.lower().startswith("body female"))
(out/"collection_inventory.json").write_text(json.dumps([[str(p.relative_to(bundle)),n] for p,n in inventory],indent=2))
receipt={"status":"PENDING_VISUAL","source_url":"https://download.blender.org/demo/asset-bundles/human-base-meshes/human-base-meshes-bundle-v1.2.0.zip","source_kind":"artist-authored Blender Studio CC0 fallback","requested_sources":{"reconpeanut":"AUTH_REQUIRED_NOT_ACQUIRED","scan_049":"DIRECT_BINARY_NOT_VERIFIED"},"master_approved":False,"runtime_activation":False,"candidates":[]}
def save():
    (out/"receipt.json").write_text(json.dumps(receipt,indent=2))
save()
def choose(style):
    options=[(f,n) for f,n in inventory if style in n.lower() and ("unrealistic" not in n.lower())]
    assert options,(style,[n for _,n in inventory])
    # Prefer a finished anatomical asset rather than an assembly of primitives.
    return sorted(options,key=lambda x:("primitive" in x[1].lower(),len(x[1]),x[1]))[0]
def aim(o,p):o.rotation_euler=(p-o.location).to_track_quat("-Z","Y").to_euler()
for style in ("realistic","stylized"):
    f,name=choose(style)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    with bpy.data.libraries.load(str(f),link=False) as (src,dst):
        dst.collections=[name]
    collection=dst.collections[0]
    assert collection is not None
    scene=bpy.context.scene
    scene.collection.children.link(collection)
    bpy.context.view_layer.update()
    meshes=[o for o in collection.all_objects if o.type=="MESH" and not o.hide_render]
    assert meshes,"No visible source mesh"
    # A full anatomical body is source material, but only head and neck are framed.
    body=max(meshes,key=lambda o:len(o.data.vertices))
    deps=bpy.context.evaluated_depsgraph_get()
    # Object bounds are sufficient to establish head framing; no sculpt changes.
    ev=body.evaluated_get(deps)
    points=[ev.matrix_world@Vector(v) for v in ev.bound_box]
    lo=Vector([min(p[i] for p in points) for i in range(3)])
    hi=Vector([max(p[i] for p in points) for i in range(3)])
    h=hi.z-lo.z
    assert h>0 and math.isfinite(h)
    center=(hi+lo)*.5
    # Measure actual upper-body vertices to locate the head center independently
    # of the source scene's offset, body pose and arm span.
    head=[ev.matrix_world@v.co for v in ev.data.vertices if (ev.matrix_world@v.co).z>hi.z-h*.16]
    assert len(head)>20
    target=Vector(((min(p.x for p in head)+max(p.x for p in head))/2,
                   (min(p.y for p in head)+max(p.y for p in head))/2,hi.z-h*.095))
    rec={"id":style,"collection":name,"source_blend_sha256":sha(f),"source_meshes":[{"name":o.name,"vertices":len(o.data.vertices),"polygons":len(o.data.polygons),"uv_layers":[u.name for u in o.data.uv_layers]} for o in meshes],"source_geometry_modified":False,"renders":[]}
    receipt["candidates"].append(rec);save()
    dst=out/style;dst.mkdir(exist_ok=True)
    scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.samples=32
    scene.cycles.use_denoising=False;scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.035
    scene.cycles.max_bounces=4;scene.render.threads_mode="FIXED";scene.render.threads=4
    scene.render.resolution_x=640;scene.render.resolution_y=640;scene.render.resolution_percentage=100
    scene.render.film_transparent=True;scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA"
    scene.view_settings.view_transform="AgX"
    scene.world=bpy.data.worlds.new("FBR neutral studio");scene.world.use_nodes=True
    scene.world.node_tree.nodes["Background"].inputs[0].default_value=(.8,.85,.9,1)
    scene.world.node_tree.nodes["Background"].inputs[1].default_value=.28
    cd=bpy.data.cameras.new("FBR head camera");cam=bpy.data.objects.new(cd.name,cd);scene.collection.objects.link(cam)
    scene.camera=cam;cd.type="ORTHO";cd.ortho_scale=h*.23;cd.clip_end=h*20
    clay=bpy.data.materials.new("FBR neutral clay");clay.use_nodes=True
    bs=clay.node_tree.nodes["Principled BSDF"];bs.inputs["Base Color"].default_value=(.34,.34,.34,1);bs.inputs["Roughness"].default_value=.75
    lights=[]
    for label,pos,energy,size in [("Key",(-.32,-.46,.28),24,.38),("Fill",(.34,-.30,.12),13,.42),("Rim",(.1,.4,.34),19,.30)]:
        ld=bpy.data.lights.new(label,"AREA");ld.energy=energy*h*h/3.0;ld.shape="DISK";ld.size=size*h
        light=bpy.data.objects.new(label,ld);scene.collection.objects.link(light);lights.append((light,Vector(pos)*h))
    bpy.context.view_layer.material_override=clay
    # Both ±Y views are included, so a source orientation cannot be mistaken
    # for poor anatomy. No material or Asian identity claim is inferred.
    for angle,label in [(0,"az000"),(45,"az045"),(90,"az090"),(180,"az180")]:
        a=math.radians(angle)
        def rot(v):return Vector((math.cos(a)*v.x-math.sin(a)*v.y,math.sin(a)*v.x+math.cos(a)*v.y,v.z))
        cam.location=target+rot(Vector((0,-h,0)));aim(cam,target)
        for light,off in lights:light.location=target+rot(off);aim(light,target)
        image=dst/(label+"_clay.png");scene.render.filepath=str(image)
        bpy.ops.render.render(write_still=True)
        assert image.stat().st_size>1000
        rec["renders"].append({"file":str(image.relative_to(out)),"sha256":sha(image)});save()
    bpy.context.view_layer.material_override=None
    cam.location=target+Vector((0,-h,0));aim(cam,target)
    for light,off in lights:light.location=target+off;aim(light,target)
    bpy.ops.file.pack_all()
    bpy.context.preferences.filepaths.save_version=0
    blend=dst/(style+"_source.blend")
    bpy.ops.wm.save_as_mainfile(filepath=str(blend))
    rec["blend_sha256"]=sha(blend);save()
assert len(receipt["candidates"])==2
assert sum(len(c["renders"]) for c in receipt["candidates"])==8
receipt["status"]="RENDERED_PENDING_VISUAL";save()
