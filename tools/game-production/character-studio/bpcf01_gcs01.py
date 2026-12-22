"""GCS01: one real sewn robe pilot, not a final character asset.
Pinned OpenSew algorithm; CC0 male fitting avatar. No JX3 garment geometry.
"""
import sys, json, math, hashlib, time
from pathlib import Path
import bpy
import numpy as np
from mathutils import Vector
up,out=map(lambda x:Path(x).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
receipt={"status":"STARTED","revision":"R2","master_approved":False,"runtime_activation":False,
         "backend":"OpenSew / Blender Cloth","upstream":"86b432238464d88e3d2c5e1cf3fbf693f1e51722",
         "avatar":"OpenSew Theo CC0 MakeHuman full fitting body",
         "blender":bpy.app.version_string,"renders":[]}
def save():
    (out/"receipt.json").write_text(json.dumps(receipt,indent=2))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
save()
# Add panel-space UV loops to the pinned builder, before sewing/weld. No solver edits.
bp=up/"clothing_design/build.py"
s=bp.read_text()
a="    dl = bm.verts.layers.deform.verify()\n    vmaps = {}"
b="    dl = bm.verts.layers.deform.verify()\n    pattern_uv = bm.loops.layers.uv.verify()\n    vmaps = {}"
assert s.count(a)==1
s=s.replace(a,b)
a="                bm.faces.new([vmap[i] for i in poly.vertices])"
b="""                face = bm.faces.new([vmap[i] for i in poly.vertices])
                xmin = min(v.co.x for v in ob.data.vertices)
                xmax = max(v.co.x for v in ob.data.vertices)
                zmin = min(v.co.z for v in ob.data.vertices)
                zmax = max(v.co.z for v in ob.data.vertices)
                local = {vmap[i]: ob.data.vertices[i].co for i in poly.vertices}
                for loop in face.loops:
                    co = local[loop.vert]
                    u = (co.x-xmin)/max(1e-8,xmax-xmin)
                    v = (co.z-zmin)/max(1e-8,zmax-zmin)
                    loop[pattern_uv].uv = ((gi%3 + .025+.95*u)/3, (gi//3 + .025+.95*v)/2)"""
assert s.count(a)==1
# Move bounds calculation outside per-face loop (exact same coordinates).
b=b.replace("                xmin = min(v.co.x for v in ob.data.vertices)\n                xmax = max(v.co.x for v in ob.data.vertices)\n                zmin = min(v.co.z for v in ob.data.vertices)\n                zmax = max(v.co.z for v in ob.data.vertices)\n","")
s=s.replace(a,b)
a="        bm.verts.ensure_lookup_table()\n        for poly in ob.data.polygons:"
b="""        bm.verts.ensure_lookup_table()
        xmin = min(v.co.x for v in ob.data.vertices)
        xmax = max(v.co.x for v in ob.data.vertices)
        zmin = min(v.co.z for v in ob.data.vertices)
        zmax = max(v.co.z for v in ob.data.vertices)
        for poly in ob.data.polygons:"""
assert s.count(a)==1
bp.write_text(s.replace(a,b))
sys.path.insert(0,str(up))
bpy.ops.wm.read_factory_settings(use_empty=True)
import clothing_design
clothing_design.register()
from clothing_design import avatar, library, patterns, build, sim
ctx=bpy.context;sc=ctx.scene
assert bpy.ops.cd.import_character(figure='MAN')=={'FINISHED'}
body=sc.cd.avatar
assert body and len(body.data.vertices)>2000
m=avatar.measure(ctx,body,force=True)
assert m and m["height"]>1
receipt["measurements_m"]={k:float(avatar.z_of(m,k)) for k in ("neck","shoulder","chest","waist","hip","knee","ankle")}
receipt["body_vertices"]=len(body.data.vertices)
receipt["avatar_blend_sha256"]=sha(up/"clothing_design/assets/default_man.blend")
save()
# R2: tailor-derived front halves and back, stronger fitted set-in sleeve block.
# Keep neckline and shoulder seams of the upstream jacket; close front below neck.
old=library.PRESETS["JACKET"]
draft={}
def robe(m,fit=.14):
    arm=sum(m["limbs"][k]["len"] for k in ("arm_l","farm_l"))
    pieces,seams=library.preset_jacket(m,fit=fit,length_to="ankle",sleeve_len=arm*1.15,closed_front=True)
    seams += [("Front_L","lapel_L","Front_R","lapel_R",True),
              ("Front_L","vent_L","Front_R","vent_R",True)]
    for p in pieces:
        if p["name"] in ("Front_L","Front_R","Back"):
            bottom=min(float(v.y) for _,ps in p["segs"] for v in ps)
            def remap(v):
                y=float(v.y)
                t=max(0,min(1,(-y-.44)/max(.01,-bottom-.44)))
                return Vector((v.x*(1+.24*t),y+.08*t))
            p["segs"]=[(k,[remap(v) for v in vs]) for k,vs in p["segs"]]
            p["height"]+=.04/m["height"]
        else:
            # Do not widen or warp the cap. Move initial sleeve toward shoulder.
            p["height"]=.12
            p["ease"]=.045
    draft["pieces"]=[{"name":p["name"],"anchor":p["anchor"],"segments":[{"name":n,"xy_m":[list(map(float,v)) for v in vs]} for n,vs in p["segs"]]} for p in pieces]
    draft["seams"]=[list(s) for s in seams]
    return pieces,seams
library.PRESETS["JACKET"]=("Thanh Van tailored long robe R2",robe)
sc.cd.resolution=.018
sc.cd.fabric='CRISP'
sc.cd.stiff_bend=9.0
sc.cd.shrink=0.0
sc.cd.stitch_frames=50;sc.cd.settle_frames=90
sc.cd.stitch_gravity=.12
sc.cd.quality=12
sc.cd.self_collision=True
sc.cd.subdiv_levels=1;sc.cd.subdiv_render=2
assert bpy.ops.cd.add_garment(preset='JACKET',fit=.14,name="ThanhVan") == {'FINISHED'}
library.PRESETS["JACKET"]=old
g=build.garment_object(ctx,create=False)
assert g and len(g.data.vertices)>300
receipt["panels"]=len(draft["pieces"])
receipt["seams"]=len(draft["seams"])
receipt["initial_sewing_edges"]=len(build.loose_edges(g.data))
receipt["initial_vertices"]=len(g.data.vertices)
assert receipt["panels"]==5 and receipt["initial_sewing_edges"]>30
assert g.data.uv_layers
# 2D pattern archive: exact outlines and seam labels, not generated garment illustration.
(out/"pattern.json").write_text(json.dumps(draft,indent=2))
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1750" height="900" viewBox="0 0 1750 900"><rect width="1750" height="900" fill="#f6f4ef"/>']
for i,p in enumerate(draft["pieces"]):
    coords=[v for seg in p["segments"] for v in seg["xy_m"]]
    lo=[min(v[k] for v in coords) for k in (0,1)]
    hi=[max(v[k] for v in coords) for k in (0,1)]
    scale=min(310/max(.001,hi[0]-lo[0]),720/max(.001,hi[1]-lo[1]))
    x=30+i*350;y=90
    def xy(v):return (x+(v[0]-lo[0])*scale,y+(hi[1]-v[1])*scale)
    path=" ".join("%.2f,%.2f"%xy(v) for v in coords)
    svg.append('<text x="%d" y="50" font-size="22">%s</text><polygon points="%s" fill="#bdd7d2" stroke="#23494a" stroke-width="1.5"/>'%(x,p["name"],path))
    for n,seg in enumerate(p["segments"]):
        vv=seg["xy_m"]
        xx,yy=xy(vv[len(vv)//2])
        svg.append('<text x="%.1f" y="%.1f" font-size="10" fill="#173a40">%s</text>'%(xx,yy,seg["name"]))
svg.append('</svg>')
(out/"pattern.svg").write_text("\n".join(svg))
# Save source state before actual solver, not as result.
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/"01_arranged.blend"))
pre=np.array([tuple(v.co) for v in g.data.vertices])
start=sc.frame_current;t=time.monotonic()
receipt["status"]="SIMULATING";save()
assert bpy.ops.cd.sew()=={'FINISHED'}
assert sc.frame_current>start
with sim.sim_cage_only(g):
    ctx.view_layer.update()
    e=g.evaluated_get(ctx.evaluated_depsgraph_get())
    vv=[e.matrix_world@v.co for v in e.data.vertices]
    bvh=avatar.body_bvh(ctx)
    inside=0
    for v in vv:
        loc,nrm,_,_=bvh.find_nearest(v)
        if loc is not None and (v-loc).dot(nrm)<-.004:inside+=1
receipt.update({"sim_seconds":round(time.monotonic()-t,2),
                "frames_advanced":sc.frame_current-start,"post_vertices":len(vv),
                "inside_vertices_4mm":inside,"inside_fraction":inside/max(1,len(vv)),
                "hem_z":min(v.z for v in vv),"upper_z":max(v.z for v in vv),
                "remaining_loose_edges":len(build.loose_edges(g.data))})
assert all(math.isfinite(c) for v in vv for c in v)
assert sim.freeze_garment(ctx,g)
assert g.data.uv_layers and len(g.data.polygons)>100
import bmesh
bm=bmesh.new();bm.from_mesh(g.data)
receipt["boundary_edges_after_weld"]=sum(e.is_boundary for e in bm.edges)
receipt["nonmanifold_nonboundary_edges"]=sum(not e.is_manifold and not e.is_boundary for e in bm.edges)
bm.free()
receipt["uv_loops_after_weld"]=len(g.data.uv_layers.active.data)
receipt["status"]="SIMULATED_PENDING_VISUAL";save()
# Authored pattern-space silk atlas, not a borrowed JX3 texture.
N=1024
Y,X=np.mgrid[0:N,0:N];u=((X/N*3)%1-.025)/.95;v=((Y/N*2)%1-.025)/.95
tile=np.minimum(2,(X*3//N))+3*(Y>=N/2).astype(int)
base=np.zeros((N,N,4),np.float32);base[:,:,:3]=[.055,.22,.24];base[:,:,3]=1
weave=.015*(np.sin(X*.63)*np.sin(Y*.78))
base[:,:,:3]+=weave[:,:,None]
# Restrained dark silk facing, hem embroidery and repeating diamond lattice.
border=((v>.035)&(v<.105)) | ((u>.025)&(u<.075)) | ((u>.925)&(u<.975))
lattice=(np.abs(np.sin((u*10+v*12)*math.pi))<.10)|(np.abs(np.sin((u*10-v*12)*math.pi))<.10)
gold=(border&lattice) | (np.abs(v-.035)<.003) | (np.abs(v-.105)<.003)
base[border,:3]=[.016,.062,.068]
base[gold,:3]=[.56,.36,.15]
img=bpy.data.images.new("GCS01 woven brocade 1024",width=N,height=N,alpha=True)
img.pixels.foreach_set(np.clip(base,0,1).ravel())
img.filepath_raw=str(out/"silk_albedo.png");img.file_format='PNG';img.save();img.pack()
mat=bpy.data.materials.new("GCS01 jade silk | woven trim");mat.use_nodes=True
nt=mat.node_tree;bs=nt.nodes.get("Principled BSDF")
bs.inputs["Roughness"].default_value=.64
if "Sheen Weight" in bs.inputs:bs.inputs["Sheen Weight"].default_value=.18
if "Anisotropic IOR Level" in bs.inputs:bs.inputs["Anisotropic IOR Level"].default_value=.08
tex=nt.nodes.new("ShaderNodeTexImage");tex.image=img
nt.links.new(tex.outputs["Color"],bs.inputs["Base Color"])
uv=nt.nodes.new("ShaderNodeUVMap");uv.uv_map=g.data.uv_layers.active.name
nt.links.new(uv.outputs["UV"],tex.inputs["Vector"])
noise=nt.nodes.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=180
nt.links.new(uv.outputs["UV"],noise.inputs["Vector"])
bump=nt.nodes.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.09;bump.inputs["Distance"].default_value=.0007
nt.links.new(noise.outputs["Fac"],bump.inputs["Height"]);nt.links.new(bump.outputs["Normal"],bs.inputs["Normal"])
g.data.materials.clear();g.data.materials.append(mat)
for poly in g.data.polygons:poly.material_index=0;poly.use_smooth=True
sim.add_thickness(g,.0015)
for ob in sc.objects:
    if getattr(ob,"cd",None) and ob.cd.is_pattern:ob.hide_render=True
# Keep fitting avatar as-is; no synthetic face/hair or JX3 source transfer.
sc.render.engine="CYCLES";sc.cycles.device="CPU";sc.cycles.samples=24
sc.cycles.use_denoising=True
sc.render.resolution_x=768;sc.render.resolution_y=960;sc.render.resolution_percentage=100
sc.render.film_transparent=True;sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA'
sc.world=bpy.data.worlds.new("GCS01 neutral lookdev");sc.world.use_nodes=True;sc.world.node_tree.nodes["Background"].inputs[1].default_value=.35
fwd,side=avatar.basis(sc.cd.facing)
center=Vector((0,0,m["zmin"]+m["height"]*.5))
def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
for label,delta,power,size in [
    ("Key",fwd*2+side*-1.6+Vector((0,0,2)),180,2),
    ("Fill",fwd*1.5+side*1.6+Vector((0,0,.8)),80,2),
    ("Rim",-fwd*1.8+Vector((0,0,1.5)),160,1.6)]:
    d=bpy.data.lights.new(label,'AREA');d.energy=power;d.shape='DISK';d.size=size
    ob=bpy.data.objects.new(label,d);sc.collection.objects.link(ob);ob.location=center+delta;aim(ob,center)
cd=bpy.data.cameras.new("GCS01 review");cam=bpy.data.objects.new(cd.name,cd);sc.collection.objects.link(cam);sc.camera=cam;cd.type='ORTHO'
for label,ang,elev,focus,scale in [("front",0,0,.5,1.22),("game",45,31.3,.5,1.22),("back",180,0,.5,1.22),("detail",20,0,.75,.65)]:
    a=math.radians(ang);el=math.radians(elev)
    target=Vector((0,0,m["zmin"]+m["height"]*focus))
    direction=(fwd*math.cos(a)+side*math.sin(a))*math.cos(el)+Vector((0,0,math.sin(el)))
    cam.location=target+direction*4;aim(cam,target);cd.ortho_scale=m["height"]*scale
    p=out/(label+".png");sc.render.filepath=str(p);bpy.ops.render.render(write_still=True)
    assert p.stat().st_size>1000
    receipt["renders"].append({"name":p.name,"sha256":sha(p)})
    save()
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(out/"02_sewn_robe.blend"))
bpy.ops.object.select_all(action='DESELECT');g.hide_set(False);g.select_set(True);ctx.view_layer.objects.active=g
bpy.ops.export_scene.gltf(filepath=str(out/"robe.glb"),export_format='GLB',use_selection=True,export_apply=True)
receipt["blend_sha256"]=sha(out/"02_sewn_robe.blend")
receipt["glb_sha256"]=sha(out/"robe.glb")
receipt["status"]="RENDERED_PENDING_VISUAL"
receipt["fit_candidate"]=receipt["inside_fraction"]<.02 and receipt["remaining_loose_edges"]==0
receipt["limitations"]="Tailored five-panel closed robe block, not historical cross-collar Hanfu; fitting avatar only; no JX3 head fit, texture baking or production retopology claimed. UV transfer preserved through solver; procedural silk image + shader, no sculpt normal/AO bake."
save()
