"""Native Blender composition of pinned ART09 models, never an old-scene recovery.
Run with original verified ZIPs. Source files never edited. Candidate scenery only.
"""
import sys, pathlib, json, hashlib, zipfile, math
ROOT=pathlib.Path(__file__).resolve().parent
CONFIG=json.loads((ROOT/"native_guofeng_sources.json").read_text())
def sha(data): return hashlib.sha256(data).hexdigest()
def prepare(source,out):
    out.mkdir(parents=True,exist_ok=True)
    records=[]
    for group in CONFIG:
        p=source/("github-actions-artifact-%s.zip"%group["artifact"])
        assert sha(p.read_bytes())==group["sha256"],p
        with zipfile.ZipFile(p) as z:
            assert z.testzip() is None
            manifest=json.loads(z.read("manifest.json"))
            for model in group["models"]:
                name=model["name"]; raw=z.read(name+".blend")
                assert sha(raw)==model["sha256"],name
                target=out/(name+".blend"); target.write_bytes(raw)
                rec=next(r for r in manifest["records"] if r["asset"]==name and r["rotation"]==0)
                lo,hi=rec["bounds_min"],rec["bounds_max"]
                x,y=model["x"],model["y"]
                # logical grid x,-y Blender. Court preserves 20x20 review reserve.
                box=[x+lo[0],y-hi[1],x+hi[0],y-lo[1]]
                if name=="sword_court_t4": box=[x-10,y-10,x+10,y+10]
                records.append(dict(model,artifact=group["artifact"],bounds=box,mesh_bounds=[lo,hi]))
                if name=="sword_court_t4":
                    for f in z.namelist():
                        if f.endswith(".json"): (out/("court_source_"+pathlib.Path(f).name)).write_bytes(z.read(f))
    for i,a in enumerate(records):
        for b in records[i+1:]:
            l,t,r,d=a["bounds"]; L,T,R,D=b["bounds"]
            assert not (min(r,R)>max(l,L) and min(d,D)>max(t,T)),(a["name"],b["name"])
    (out/"sources_verified.json").write_text(json.dumps(records,indent=2))
    print("EXACT_SOURCE_AND_STATIC_AABB_PASS",len(records),flush=True)
def render(source,out):
    import bpy
    from mathutils import Vector, Matrix
    from bpy_extras.object_utils import world_to_camera_view
    bpy.ops.wm.read_factory_settings(use_empty=True)
    out.mkdir(parents=True,exist_ok=True)
    records=json.loads((source/"sources_verified.json").read_text())
    s=bpy.context.scene
    for rec in records:
        name=rec["name"]; path=source/(name+".blend")
        assert sha(path.read_bytes())==rec["sha256"]
        # Append only the actual mesh hierarchy, never individual source cameras/lights.
        with bpy.data.libraries.load(str(path.resolve()),link=False) as (src,dst):
            dst.objects=list(src.objects)
        meshes=[o for o in dst.objects if o is not None and o.type=="MESH"]
        assert meshes,name
        keep=set(meshes)
        for ob in meshes:
            parent=ob.parent
            while parent is not None:
                keep.add(parent);parent=parent.parent
        col=bpy.data.collections.new("ART09 "+name);s.collection.children.link(col)
        root=bpy.data.objects.new("Placement "+name,None);col.objects.link(root)
        for ob in keep: col.objects.link(ob)
        bpy.context.view_layer.update()
        for ob in keep:
            if ob.parent not in keep:
                world=ob.matrix_world.copy();ob.parent=root;ob.matrix_world=world
        root.location=(rec["x"],-rec["y"],0)
        rec["mesh_count"]=len(meshes)
        print("APPENDED_UNCHANGED_MODEL",name,len(meshes),flush=True)
    def material(name,colors,scale,roughness):
        m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;l=m.node_tree.links
        bs=n.get("Principled BSDF");bs.inputs["Roughness"].default_value=roughness
        tex=n.new("ShaderNodeTexNoise");tex.inputs["Scale"].default_value=scale;tex.inputs["Detail"].default_value=3
        coord=n.new("ShaderNodeTexCoord");l.new(coord.outputs["Object"],tex.inputs["Vector"])
        ramp=n.new("ShaderNodeValToRGB");ramp.color_ramp.elements[0].position=.18;ramp.color_ramp.elements[0].color=(*colors[0],1);ramp.color_ramp.elements[1].position=.82;ramp.color_ramp.elements[1].color=(*colors[1],1)
        l.new(tex.outputs["Fac"],ramp.inputs["Fac"]);l.new(ramp.outputs["Color"],bs.inputs["Base Color"])
        bump=n.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.16;bump.inputs["Distance"].default_value=.065;l.new(tex.outputs["Fac"],bump.inputs["Height"]);l.new(bump.outputs["Normal"],bs.inputs["Normal"])
        return m
    grass=material("Jade terrain review support",((.15,.24,.12),(.36,.45,.24)),.44,.94)
    stone=material("Warm pale stone review support",((.38,.36,.28),(.63,.60,.47)),3.8,.85)
    def plane(name,verts,faces,mat):
        me=bpy.data.meshes.new(name);me.from_pydata(verts,[],faces);me.update();o=bpy.data.objects.new(name,me);s.collection.objects.link(o);me.materials.append(mat);return o
    plane("Ground support only",[(-180,-180,-.09),(180,-180,-.09),(180,180,-.09),(-180,180,-.09)],[(0,1,2,3)],grass)
    # Review-only paths; do not claim restoration of the missing original navigation graph.
    def paving(name,x0,y0,x1,y1):
        verts=[(x0,-y1,-.035),(x1,-y1,-.035),(x1,-y0,-.035),(x0,-y0,-.035)]
        plane(name,verts,[(0,1,2,3)],stone)
    paving("Main approach",-11.15,-10,-8.85,18)
    paving("West garden branch",-21,2,-11,3.65)
    paving("East profession branch",-9,-3,6,-1.3)
    paving("Court approach",6.1,-1.5,8,1)
    # One shared physical lighting environment for all unmodified original models.
    s.render.engine="CYCLES";s.cycles.device="CPU";s.cycles.samples=16;s.cycles.use_denoising=False;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.07;s.cycles.max_bounces=4
    s.render.threads_mode="FIXED";s.render.threads=2
    s.world=bpy.data.worlds.new("Guofeng daylight");s.world.use_nodes=True
    bg=s.world.node_tree.nodes.get("Background");bg.inputs["Color"].default_value=(.78,.86,1,1);bg.inputs["Strength"].default_value=.65
    sun=bpy.data.lights.new("Warm morning","SUN");sun.energy=2.3;sun.angle=math.radians(18);sun.color=(1,.88,.73);o=bpy.data.objects.new("Warm morning",sun);s.collection.objects.link(o);o.rotation_euler=Vector((.55,.35,-1)).to_track_quat("-Z","Y").to_euler()
    s.view_settings.view_transform="AgX"
    s.render.resolution_x=1280;s.render.resolution_y=720;s.render.resolution_percentage=100;s.render.film_transparent=False;s.render.image_settings.file_format="PNG"
    camera=bpy.data.cameras.new("MAP01 orthographic");camera.type="ORTHO";camera.clip_end=500;c=bpy.data.objects.new("MAP01 orthographic",camera);s.collection.objects.link(c);s.camera=c
    el=math.asin(26/50);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
    def view(zoom,focus):
        center=Vector(focus);c.location=center+120*direction;c.rotation_euler=(center-c.location).to_track_quat("-Z","Y").to_euler()
        camera.ortho_scale=1280/(25*math.sqrt(2)*zoom)
        bpy.context.view_layer.update()
        def screen(p):
            v=world_to_camera_view(s,c,Vector(p));return Vector((1280*v.x,720*(1-v.y)))
        a=screen((0,0,0));p=screen((1,0,0))-a;q=screen((0,-1,0))-a
        for actual,expected in [(p,(25*zoom,13*zoom)),(q,(-25*zoom,13*zoom))]:
            assert (actual-Vector(expected)).length<.02,(actual,expected)
        return [list(p),list(q)]
    views=[("map_034",.34,(-1,0,2.5)),("map_100",1,(-9,4,2.5)),("map_180",1.8,(-10,10,2.5))]
    proof={}
    view(*views[0][1:]);bpy.ops.wm.save_as_mainfile(filepath=str((out/"MASTER_GUOFENG_scene.blend").resolve()))
    for name,z,focus in views:
        proof[name]={"zoom":z,"projection":view(z,focus),"focus":focus}
        s.render.filepath=str((out/(name+".png")).resolve());bpy.ops.render.render(write_still=True)
        proof[name]["sha256"]=sha((out/(name+".png")).read_bytes())
    (out/"composition_manifest.json").write_text(json.dumps({"status":"NEW NATIVE ART CANDIDATE; NOT RECOVERED GRAND PREMIUM; NO RUNTIME OR NAVIGATION ACCEPTANCE","assets":records,"views":proof,"blender":bpy.app.version_string,"limitations":"Only 15 existing editable models; not all 801 files or all 15 historic sites. No old layout or 84-slot graph restored. Ground and paths are new review-only supports; no terrain gameplay changes."},indent=2))
if __name__=="__main__":
    args=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    action,source,out=args
    (prepare if action=="prepare" else render)(pathlib.Path(source),pathlib.Path(out))
