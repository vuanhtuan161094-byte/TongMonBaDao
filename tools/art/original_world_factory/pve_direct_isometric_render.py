"""Render seven original, isolated PvE prop families from pinned UWL/PXT07 blends.
No map generation, simulation, new models or Studio. 3 ground assets are reused.
Called only by the explicit pve-isometric native capture.
"""
import bpy, sys, math, json, hashlib
from pathlib import Path
from mathutils import Vector, Matrix
from bpy_extras.object_utils import world_to_camera_view
args=sys.argv[sys.argv.index("--")+1:]
src, out=map(Path,args[:2])
out.mkdir(parents=True,exist_ok=True)
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
specs=[
 ("V01","uwl/r01/r01_bamboo_grove.blend",None,None,2),
 ("V02","uwl/r01/r01_bamboo_screen.blend",None,None,2),
 ("V03","ag03/studio.blend","AG03_PLUM",None,4),
 ("V04","ag03/studio.blend","AG03_TUFT_0",None,2),
 ("R01","ag02/studio.blend","AG02_ROCK_VARIANTS","rock_moss_set_01_0",4),
 ("R02","ag02/studio.blend","AG02_SHELF",None,4),
 ("A01","ag05/studio.blend","AG05_PAVILION",None,4),
]
records=[]
for asset, rel, collection, only, count in specs:
    path=src/rel
    if not path.is_file():
        matches=list((src/rel.split("/")[0]).rglob(Path(rel).name))
        assert len(matches)==1,(rel,matches)
        path=matches[0]
    bpy.ops.wm.open_mainfile(filepath=str(path.resolve()))
    scene=bpy.context.scene
    bpy.context.view_layer.update()
    if collection is None:
        selected=[o for o in scene.objects if o.type=="MESH"]
        pivot=Vector((0,0,0))
    else:
        c=bpy.data.collections[collection]
        selected=[o for o in c.all_objects if o.type=="MESH" and (only is None or o.name==only)]
        pivot=Vector(c.get("origin",(0,0,0)))
        receipt=json.loads((path.parent/"receipt.json").read_text())
        assert sha(path)==receipt["blend_sha256"]
        row=next(a for a in receipt["assets"] if a["id"]==collection)
        pivot=Vector(row["origin"])
        if only is not None:
            assert len(selected)==1,(asset,[o.name for o in c.all_objects])
            pivot=selected[0].matrix_world.translation.copy()
    assert selected,(asset,collection)
    originals={o.name:o.matrix_world.copy() for o in selected}
    for o in scene.objects:
        if o.type=="LIGHT": o.hide_render=True
        elif o.type in {"MESH","CURVE","SURFACE","FONT","META"}:
            o.hide_render=o not in selected
    for o in selected:
        o.parent=None
        o.matrix_world=originals[o.name]
        o.hide_render=False
    scene.render.engine="CYCLES"
    scene.cycles.device="CPU";scene.cycles.samples=20
    scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.06
    scene.cycles.use_denoising=True
    scene.cycles.max_bounces=4
    scene.render.threads_mode="FIXED";scene.render.threads=4
    scene.render.resolution_percentage=100
    scene.render.film_transparent=True
    scene.render.image_settings.file_format="PNG"
    scene.render.image_settings.color_mode="RGBA"
    scene.render.image_settings.color_depth="8"
    scene.view_settings.view_transform="Standard";scene.view_settings.exposure=.08
    scene.world=bpy.data.worlds.new("PvE shared daylight")
    scene.world.use_nodes=True
    bg=scene.world.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value=(.78,.91,1,1)
    bg.inputs["Strength"].default_value=.86
    sun=bpy.data.lights.new("PvE shared key","SUN");sun.color=(1,.94,.80);sun.energy=2.65;sun.angle=math.radians(8)
    lamp=bpy.data.objects.new(sun.name,sun);scene.collection.objects.link(lamp)
    lamp.rotation_euler=(-Vector((-.55,-.39,.74))).to_track_quat("-Z","Y").to_euler()
    el=math.asin(26/50)
    direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
    cd=bpy.data.cameras.new("PvE exact 25:13");cd.type="ORTHO";cd.clip_end=300
    cam=bpy.data.objects.new(cd.name,cd);scene.collection.objects.link(cam)
    cam.rotation_euler=(-direction).to_track_quat("-Z","Y").to_euler()
    scene.camera=cam
    rot=cam.rotation_euler.to_matrix();right=rot@Vector((1,0,0));up=rot@Vector((0,1,0))
    ppu=2*25*math.sqrt(2)
    for turn in range(count):
        rotation=Matrix.Rotation(-turn*math.tau/count,4,"Z")
        for o in selected:
            o.matrix_world=rotation@Matrix.Translation(-pivot)@originals[o.name]
        bpy.context.view_layer.update()
        points=[o.matrix_world@Vector(v) for o in selected for v in o.bound_box]
        xs=[right.dot(v) for v in points];ys=[up.dot(v) for v in points]
        mid=right*((min(xs)+max(xs))/2)+up*((min(ys)+max(ys))/2)
        n=max(384,math.ceil((max(max(xs)-min(xs),max(ys)-min(ys))*ppu+96)/64)*64)
        assert n<=2048,(asset,n)
        scene.render.resolution_x=n;scene.render.resolution_y=n
        cd.ortho_scale=n/ppu
        cam.location=mid+direction*60
        bpy.context.view_layer.update()
        def screen(v):
            q=world_to_camera_view(scene,cam,Vector(v));return (q.x*n,(1-q.y)*n)
        a=screen((0,0,0));b=screen((1,0,0));c=screen((0,1,0))
        assert abs((b[0]-a[0])/2-25)<.02 and abs((b[1]-a[1])/2-13)<.02
        assert abs(abs(c[0]-a[0])/2-25)<.02 and abs(abs(c[1]-a[1])/2-13)<.02
        raw=out/("%s_r%d.png"%(asset,turn))
        scene.render.filepath=str(raw.resolve())
        bpy.ops.render.render(write_still=True)
        assert raw.stat().st_size>1000
        records.append({"id":asset,"turn":turn,"file":raw.name,"anchor":a,"raw_sha256":sha(raw),"source":rel,"source_sha256":sha(path),"camera_elevation":math.degrees(el),"camera_azimuth":45,"projection":[50,26]})
        (out/"raw_receipt.json").write_text(json.dumps(records,indent=2))
        print("PVE_ISOMETRIC_RENDERED",asset,turn,raw.stat().st_size,flush=True)
assert len(records)==22
