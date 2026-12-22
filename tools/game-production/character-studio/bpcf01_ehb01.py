"""EHB01: exact artist-body + Mint head + independent opaque fitting layers.
Candidate only. No new human primitives, rig, runtime or protected asset change.
"""
import sys, math, json, hashlib
from pathlib import Path
import bpy, bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
bodypath, headpath, out = map(lambda s:Path(s).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(bodypath)=="43b1426b76268ee33e0c52cde4d32015bfa509bebc6eb6713e9f4a239d4824ca"
assert sha(headpath)=="1c4784138063471067f417834faa50b1d5437b7a1fb089df44fe197b8f5ae6e8"
r={"status":"STARTED","master_approved":False,"runtime_activation":False,"sources":{"body":sha(bodypath),"head":sha(headpath)},"blender":bpy.app.version_string,"renders":[],"method":"BPCF01 sources; GCS01 BVH clearance; no cloth solver rerun"}
def save():(out/"receipt.json").write_text(json.dumps(r,indent=2))
save()
bpy.ops.wm.open_mainfile(filepath=str(bodypath))
scene=bpy.context.scene
src=next(o for o in scene.objects if o.type=="MESH" and o.name=="GEO-body_female_realistic")
assert len(src.data.vertices)==10582
def world_mesh(o):
    bm=bmesh.new();bm.from_mesh(o.data);bm.transform(o.matrix_world);bm.normal_update();return bm
def bounds(bm):
    return ([min(v.co[i] for v in bm.verts) for i in range(3)],[max(v.co[i] for v in bm.verts) for i in range(3)])
def section(bm,z,xc=None,dx=None):
    ps=[]
    for e in bm.edges:
        a,b=[v.co for v in e.verts]
        if (a.z-z)*(b.z-z)<0:
            p=a.lerp(b,(z-a.z)/(b.z-a.z))
            if xc is None or abs(p.x-xc)<dx:ps.append(p)
    if len(ps)<5:return None
    lo=Vector([min(p[i] for p in ps) for i in range(3)]);hi=Vector([max(p[i] for p in ps) for i in range(3)])
    return (lo+hi)/2,hi-lo
def clip(bm,z,above):
    bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),dist=1e-7,plane_co=(0,0,z),plane_no=(0,0,1),clear_inner=above,clear_outer=not above)
    assert len(bm.faces)>0
    lo,hi=bounds(bm)
    assert (lo[2]>=z-1e-5 if above else hi[2]<=z+1e-5),(lo,hi,z,above)
    bm.normal_update()
def obj(bm,name,mats):
    m=bpy.data.meshes.new(name)
    for ma in mats:
        if ma:m.materials.append(ma)
    bm.to_mesh(m);m.update()
    o=bpy.data.objects.new(name,m);scene.collection.objects.link(o)
    for f in m.polygons:f.use_smooth=True
    return o
def fabric(name,color,rough=.65):
    m=bpy.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;p=nt.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value=(*color,1);p.inputs["Roughness"].default_value=rough
    if "Sheen Weight" in p.inputs:p.inputs["Sheen Weight"].default_value=.15
    n=nt.nodes.new("ShaderNodeTexNoise");n.inputs["Scale"].default_value=180
    b=nt.nodes.new("ShaderNodeBump");b.inputs["Strength"].default_value=.1;b.inputs["Distance"].default_value=.0006
    nt.links.new(n.outputs["Fac"],b.inputs["Height"]);nt.links.new(b.outputs["Normal"],p.inputs["Normal"])
    return m
base=world_mesh(src);lo,hi=bounds(base);h=hi[2]-lo[2];xc=(hi[0]+lo[0])/2
assert h>0
options=[]
for i in range(51):
    z=lo[2]+h*(.79+.10*i/50);q=section(base,z,xc,.13*h)
    if q and q[1].x>.025*h and q[1].y>.025*h:options.append((q[1].x*q[1].y,z,q))
assert options,"No body neck intersection"
_,neck,(bc,bd)=min(options,key=lambda t:t[0])
r["body_bounds"]=[lo,hi];r["body_neck"]={"z":neck,"center":list(bc),"span":list(bd)};save()
for o in list(scene.objects):bpy.data.objects.remove(o,do_unlink=True)
bpy.ops.import_scene.gltf(filepath=str(headpath))
donor=max((o for o in scene.objects if o.type=="MESH"),key=lambda o:len(o.data.vertices))
assert len(donor.data.polygons)==19204
head=world_mesh(donor);mats=list(donor.data.materials);dl,dh=bounds(head);dheight=dh[2]-dl[2]
# Local actual GLB cross-section: 84% height is narrow collar/neck below chin.
dz=dl[2]+.84*dheight;q=section(head,dz);assert q
dc,dd=q;clip(head,dz,True)
scale=(hi[2]-neck)/(dh[2]-dz)
assert .45<scale<1.5,scale
sx=bd.x/(dd.x*scale);sy=bd.y/(dd.y*scale)
assert .35<sx<2.8 and .35<sy<2.8,(sx,sy)
for v in head.verts:
    p=v.co-dc;t=max(0,min(1,1-p.z/(.025*dheight)))
    v.co=bc+Vector((p.x*scale*(1+(sx-1)*t),p.y*scale*(1+(sy-1)*t),p.z*scale-.001*h))
head.normal_update()
for o in list(scene.objects):bpy.data.objects.remove(o,do_unlink=True)
ho=obj(head,"EHB01_Mint_head_hair",mats)
assert ho.data.uv_layers
r["head"]={"triangles":sum(len(f.verts)-2 for f in head.faces),"uv_layers":len(ho.data.uv_layers),"uniform_scale":scale,"neck_only_xy_adjustment":[sx,sy],"source_cut":dz,"seam":"unwelded overlap diagnostic"}
# Neutral fully covered surface-fitting outfit. Body stays editable, hidden in review.
torso=base.copy();clip(torso,neck,False)
bo=obj(torso,"EHB01_BODY_derivative",[fabric("Neutral body",(.45,.31,.24))])
for f in bo.data.polygons:f.material_index=0
bo.hide_render=True;bo.hide_set(True)
bvh=BVHTree.FromBMesh(base);waist=lo[2]+h*.56
def garment(name,low,high,material,clearance):
    bm=base.copy()
    if low is not None:clip(bm,low,True)
    if high is not None:clip(bm,high,False)
    for v in bm.verts:v.co+=v.normal*clearance
    for _ in range(4):
        bmesh.ops.smooth_vert(bm,verts=list(bm.verts),factor=.35,use_axis_x=True,use_axis_y=True,use_axis_z=True);bm.normal_update()
    before=after=0;minimum=1e9
    for v in bm.verts:
        loc,nrm,idx,dist=bvh.find_nearest(v.co)
        if loc is None:continue
        d=(v.co-loc).dot(nrm);before+=d<.002*h
        if d<clearance*.45:v.co=loc+nrm*(clearance*.55)
        loc,nrm,idx,dist=bvh.find_nearest(v.co)
        if loc is not None:
            d=(v.co-loc).dot(nrm);minimum=min(minimum,d);after+=d<-.002*h
    bm.normal_update();o=obj(bm,name,[material])
    for f in o.data.polygons:f.material_index=0
    solid=o.modifiers.new("Independent fabric thickness","SOLIDIFY");solid.thickness=.0015*h;solid.offset=1
    r.setdefault("garments",[]).append({"object":name,"vertices":len(bm.verts),"faces":len(bm.faces),"boundary_edges":sum(e.is_boundary for e in bm.edges),"pre_clearance_repair":before,"inside_vertices_after_2mm_per_m":after,"min_signed_distance":minimum,"uv_layers":len(o.data.uv_layers)})
    bm.free();return o
garment("EHB01_jacket",waist-.035*h,neck+.004*h,fabric("Jade woven fabric",(.045,.18,.21)),.017*h)
garment("EHB01_trousers",None,waist+.015*h,fabric("Midnight woven fabric",(.026,.035,.055)),.012*h)
garment("EHB01_waistband",waist-.028*h,waist+.012*h,fabric("Muted brass trim",(.34,.22,.09),.45),.026*h)
r["limitations"]=["Full-coverage surface-derived test outfit includes hands and feet; not a sewn garment or final art.","Head-neck interface not welded or retopologized.","Vertex clearance is not full triangle collision or animated fit.","Body hidden in presentation; original source retained separately."]
base.free();head.free();torso.free();save()
scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.samples=24;scene.cycles.use_denoising=True;scene.cycles.max_bounces=4
scene.render.resolution_x=768;scene.render.resolution_y=960;scene.render.resolution_percentage=100
scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA";scene.render.film_transparent=True
scene.world=bpy.data.worlds.new("EHB01 lookdev");scene.world.use_nodes=True;scene.world.node_tree.nodes["Background"].inputs[1].default_value=.35
scene.view_settings.view_transform="AgX";bpy.context.view_layer.material_override=None
center=Vector((xc,bc.y,lo[2]+h*.5))
def aim(o,t):o.rotation_euler=(t-o.location).to_track_quat("-Z","Y").to_euler()
for name,d,power,size in [("Key",(-1,-2,2),180,1.4),("Fill",(1.6,-1.4,.8),75,1.6),("Rim",(.3,1.5,1.4),130,1.2)]:
    ld=bpy.data.lights.new(name,"AREA");ld.energy=power*h*h/3;ld.shape="DISK";ld.size=size*h
    l=bpy.data.objects.new(name,ld);scene.collection.objects.link(l);l.location=center+Vector(d)*h;aim(l,center)
cd=bpy.data.cameras.new("EHB01 review");cam=bpy.data.objects.new(cd.name,cd);scene.collection.objects.link(cam);scene.camera=cam;cd.type="ORTHO";cd.clip_end=h*20
for name,ang,elev,focus,sc in [("front",0,0,.5,1.45),("three_quarter",35,8,.5,1.45),("back",180,0,.5,1.45),("head_neck",15,0,.89,.36)]:
    a=math.radians(ang);el=math.radians(elev);target=Vector((xc,bc.y,lo[2]+h*focus))
    cam.location=target+Vector((math.sin(a)*math.cos(el),-math.cos(a)*math.cos(el),math.sin(el)))*h*3;aim(cam,target);cd.ortho_scale=h*sc
    p=out/(name+".png");scene.render.filepath=str(p);bpy.ops.render.render(write_still=True)
    assert p.stat().st_size>1000
    r["renders"].append({"name":p.name,"sha256":sha(p)});save()
bpy.context.preferences.filepaths.save_version=0;bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(out/"EHB01_editable.blend"))
r["blend_sha256"]=sha(out/"EHB01_editable.blend");r["status"]="RENDERED_PENDING_VISUAL";save()
