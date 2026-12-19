"""OBCF01 female sword cultivator, isolated editable Blender art study.
Original Hanfu source is retained byte-for-byte; this is a derivative static
candidate, not a modular rig or an approved master. No gameplay integration.
"""
import bpy, sys, math, json, hashlib, io, shutil
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter
from mathutils import Vector
from collections import defaultdict

source, output = map(lambda x: Path(x).resolve(), sys.argv[sys.argv.index("--")+1:])
output.mkdir(parents=True, exist_ok=True)
raw=source.read_bytes()
assert hashlib.sha256(raw).hexdigest()=="1c4784138063471067f417834faa50b1d5437b7a1fb089df44fe197b8f5ae6e8"
shutil.copyfile(source,output/"original.glb")
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(source))
body=next(o for o in bpy.context.scene.objects if o.type=="MESH")
assert len(body.data.vertices)==14269 and len(body.data.polygons)==19204
body.name="OBCF01 female - edited source mesh"
# preserve imported UVs and seam correspondence. Refine the existing geometry,
# never reconstruct a face from primitive spheres or paste a new face texture.
mesh=body.data
orig=np.array([v.co[:] for v in mesh.vertices],dtype=np.float64)
world=np.array([(body.matrix_world@v.co)[:] for v in mesh.vertices],dtype=np.float64)
assert np.allclose(world,orig,atol=1e-5), "Source transform unexpectedly changed"
x,y,z=world.T
def smoothstep(a,b,v):
    t=np.clip((v-a)/(b-a),0,1)
    return t*t*(3-2*t)
front=smoothstep(.065,.145,-y)
skinface=smoothstep(.565,.62,z)*(1-smoothstep(.80,.84,z))*front
# local nose bridge and tip; conservative 3-5 mm edits in model units.
nose=np.exp(-((x+.002)/.020)**2-((z-.695)/.064)**2)*skinface
tip=np.exp(-((x+.002)/.026)**2-((z-.655)/.027)**2)*skinface
jaw=np.exp(-((z-.61)/.052)**2)*skinface
moved=orig.copy()
moved[:,1]-=.0045*nose+.0030*tip
moved[:,0]*=1-.035*jaw
# shape the real robe: wider hem, flowing outer panels, subtle asymmetric drape.
lower=1-smoothstep(-.89,-.26,z)
skirt=(1-smoothstep(.42,.58,abs(x)))*lower
moved[:,0]*=1+.075*skirt
moved[:,1]*=1+.025*skirt
moved[:,1]+=.011*skirt*np.sin(x*8+z*4)
for v,p in zip(mesh.vertices,moved):v.co=tuple(p)
mesh.update()

# Texture art on actual source UVs, not a global hue rotation. Rasterize world
# position into the original UV atlas; mask skin, hair and hands by geometry.
image=bpy.data.images.get("diffuse")
assert image and image.packed_file
im=Image.open(io.BytesIO(bytes(image.packed_file.data))).convert("RGB")
W,H=im.size
pixels=np.asarray(im,dtype=np.float32)/255
maps=np.full((H,W,3),np.nan,dtype=np.float32)
uv=mesh.uv_layers.active.data
for face in mesh.polygons:
    loops=list(face.loop_indices)
    if len(loops)!=3: continue
    u=np.array([uv[i].uv[:] for i in loops],np.float64)
    p=u*np.array([W-1,-(H-1)])+np.array([0,H-1])
    ids=[mesh.loops[i].vertex_index for i in loops]
    lo=np.maximum(np.floor(p.min(axis=0)).astype(int),0)
    hi=np.minimum(np.ceil(p.max(axis=0)).astype(int),[W-1,H-1])
    if np.any(hi<lo):continue
    a,b,c=p
    v0=b-a;v1=c-a
    det=v0[0]*v1[1]-v0[1]*v1[0]
    if abs(det)<1e-8:continue
    xx,yy=np.meshgrid(np.arange(lo[0],hi[0]+1),np.arange(lo[1],hi[1]+1))
    dx=xx-a[0];dy=yy-a[1]
    w1=(dx*v1[1]-dy*v1[0])/det
    w2=(v0[0]*dy-v0[1]*dx)/det
    w0=1-w1-w2
    valid=(w0>=-.015)&(w1>=-.015)&(w2>=-.015)
    if not np.any(valid):continue
    coords=w0[...,None]*world[ids[0]]+w1[...,None]*world[ids[1]]+w2[...,None]*world[ids[2]]
    region=maps[lo[1]:hi[1]+1,lo[0]:hi[0]+1]
    region[valid]=coords[valid]
mx,my,mz=np.nan_to_num(maps,nan=999).transpose(2,0,1)
valid=np.isfinite(maps[:,:,0])
# The upper neckline and outer hand region are kept byte-identical.
cloth=valid&(mz<.49)&~((abs(mx)>.46)&(mz>-.02))&~((mz>.40)&(abs(mx)<.115)&(my<-.075))
cloth&=(pixels.max(axis=2)>.30)
# soft masks avoid hard texture seams; actual source shadows retain their relief.
lum=pixels@np.array([.2126,.7152,.0722],dtype=np.float32)
shade=np.clip(lum/.78,.45,1.15)
ivory=np.array([.91,.96,.955],dtype=np.float32)
jade=np.array([.19,.57,.54],dtype=np.float32)
deep=np.array([.075,.34,.34],dtype=np.float32)
silver=np.array([.78,.84,.79],dtype=np.float32)
gold=np.array([.83,.73,.48],dtype=np.float32)
# sea-glass gradient with a pale main robe and deep jade lower panel
fade=(1-smoothstep(-.90,-.35,mz))*.76
belt=np.exp(-((mz-.055)/.035)**6)
hem=np.exp(-((mz+.85)/.037)**6)
weight=np.clip(fade+belt*.90+hem*.95,0,1)
base=ivory[None,None,:]*(1-weight[...,None])+jade[None,None,:]*weight[...,None]
# Double embroidered borders and an original continuous cloud-wave hem design.
line=np.maximum(np.exp(-((mz+.78)/.008)**2),np.exp(-((mz+.90)/.006)**2))
beltline=np.maximum(np.exp(-((mz-.092)/.005)**2),np.exp(-((mz-.018)/.005)**2))
band=np.clip(line+beltline,0,1)
base=base*(1-band[...,None])+gold*band[...,None]
phase=mx*32+my*14
wave=-.72+.025*np.cos(phase)+.007*np.cos(2*phase)
cloud=np.exp(-((mz-wave)/.0055)**2)*(1-smoothstep(-.67,-.62,mz))
base=base*(1-cloud[...,None]*.8)+silver*cloud[...,None]*.8
woven=.985+.015*np.cos(mx*550)*np.cos(mz*580)
paint=np.clip(base*shade[...,None]*woven[...,None],0,1)
# Keep the source face/skin unchanged. Extend painted UV islands only into a
# narrow unoccupied gutter, not into other mapped islands.
alpha=np.asarray(Image.fromarray((cloth*255).astype("uint8")).filter(ImageFilter.GaussianBlur(.7)),dtype=np.float32)/255
alpha*=cloth
painted=np.clip(pixels*(1-alpha[...,None])+paint*alpha[...,None],0,1)
tex=output/"jade_silk_diffuse.png"
Image.fromarray(np.rint(painted*255).astype("uint8")).save(tex)
new_img=bpy.data.images.load(str(tex));new_img.colorspace_settings.name="sRGB";new_img.pack()
mat=body.data.materials[0]
for node in mat.node_tree.nodes:
    if node.type=="TEX_IMAGE" and node.image==image:node.image=new_img
# keep material normal/ORM source maps rather than inventing facial detail
def material(name,col,metal=0,rough=.35):
    m=bpy.data.materials.new(name);m.diffuse_color=(*col,1);m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF");bs.inputs["Base Color"].default_value=(*col,1)
    bs.inputs["Metallic"].default_value=metal;bs.inputs["Roughness"].default_value=rough
    return m
steel=material("Forged silver blade",(.60,.76,.82),.82,.23)
goldmat=material("Champagne-gold inlay",(.72,.50,.19),.72,.30)
jademat=material("Celadon nephrite",(.08,.44,.36),.22,.22)
dark=material("Deep teal silk wrap",(.035,.12,.13),.05,.55)
hairmat=material("Obsidian silk hair",(.022,.015,.016),.04,.37)
def mesh_obj(name,verts,faces,mat,collection):
    m=bpy.data.meshes.new(name);m.from_pydata(verts,[],faces);m.update()
    o=bpy.data.objects.new(name,m);collection.objects.link(o);m.materials.append(mat)
    return o
def curve(name,pts,radius,mat,collection):
    cu=bpy.data.curves.new(name,"CURVE");cu.dimensions="3D";cu.resolution_u=20;cu.bevel_depth=radius;cu.bevel_resolution=3
    sp=cu.splines.new("BEZIER");sp.bezier_points.add(len(pts)-1)
    for b,p in zip(sp.bezier_points,pts):b.co=p;b.handle_left_type="AUTO";b.handle_right_type="AUTO"
    o=bpy.data.objects.new(name,cu);collection.objects.link(o);cu.materials.append(mat);return o
scene=bpy.context.scene
haircol=bpy.data.collections.new("Original hair ornaments and locks");scene.collection.children.link(haircol)
# New tapered ribbon locks follow the real bun and back, not the face.
# Broad at crown, taper to a point; separate editable mesh.
for side in (-1,1):
    centers=[Vector((side*.066,.062,.855)),Vector((side*.090,.091,.75)),Vector((side*.098,.103,.60)),Vector((side*.112,.127,.45)),Vector((side*.125,.145,.30))]
    widths=[.020,.024,.021,.016,.002]
    verts=[];faces=[]
    for p,w in zip(centers,widths):
        verts.extend([tuple(p+Vector((-w,0,0))),tuple(p+Vector((0,-w*.32,0))),tuple(p+Vector((w,0,0)))])
    for i in range(len(centers)-1):
        for j in range(2):
            a=i*3+j;faces.append((a,a+1,a+4,a+3))
    o=mesh_obj("Tapered back hair lock",verts,faces,hairmat,haircol)
    sub=o.modifiers.new("Smooth authored hair ribbon","SUBSURF");sub.levels=2
    sol=o.modifiers.new("Hair thickness","SOLIDIFY");sol.thickness=.004
    for p in o.data.polygons:p.use_smooth=True
curve("Hairpin gold arc",[(-.135,.04,.872),(0,.11,.90),(.14,.043,.868)],.005,goldmat,haircol)
curve("Jade hairpin",[(-.12,.025,.875),(.15,.025,.895),(.19,.025,.92)],.007,jademat,haircol)
# Independent designed straight sword: diamond cross-section blade, distinct
# guard, grip, jade pommel and fine gold filigree. No baked weapon into the body.
weapons=bpy.data.collections.new("OBCF01 independent spirit sword");scene.collection.children.link(weapons)
# sword local coordinate around origin; placed beside model for review only
levels=[(-.42,.025,.008),(-.34,.034,.010),(.05,.030,.008),(.39,.024,.006),(.54,.0007,.0004)]
v=[];f=[]
for zz,w,t in levels:v.extend([(-w,0,zz),(0,-t,zz),(w,0,zz),(0,t,zz)])
for i in range(len(levels)-1):
    for k in range(4):
        a=i*4+k;b=i*4+(k+1)%4;f.append((a,b,b+4,a+4))
f.extend([(3,2,1,0),(16,17,18,19)])
mesh_obj("Silver diamond-section blade",v,f,steel,weapons)
curve("Swept gilt crossguard",[(-.095,0,-.44),(-.055,0,-.46),(0,0,-.435),(.055,0,-.46),(.095,0,-.44)],.012,goldmat,weapons)
def spindle(name,rings,mat):
    vv=[];ff=[];N=16
    for zz,rr in rings:
        vv.extend([(rr*math.cos(i*2*math.pi/N),rr*math.sin(i*2*math.pi/N),zz) for i in range(N)])
    for j in range(len(rings)-1):
        for i in range(N):
            a=j*N+i;b=j*N+(i+1)%N;ff.append((a,b,b+N,a+N))
    ff.extend([tuple(reversed(range(N))),tuple((len(rings)-1)*N+i for i in range(N))])
    o=mesh_obj(name,vv,ff,mat,weapons)
    for p in o.data.polygons:p.use_smooth=True
    return o
spindle("Woven grip",[(-.59,.019),(-.58,.022),(-.48,.018),(-.455,.022)],dark)
spindle("Jade pommel",[(-.65,.004),(-.635,.023),(-.61,.026),(-.59,.018)],jademat)
for i in range(5):
    zz=-.58+i*.025
    curve("Gilt winding",[(.020*math.cos(j*math.pi/4),.020*math.sin(j*math.pi/4),zz+j*.0027) for j in range(9)],.0028,goldmat,weapons)
for o in weapons.objects:o.location.x=.79;o.location.z=-.18
# Studio setup: reuse measured BPCF corrected exposure, no unavailable OIDN.
scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.samples=48
scene.cycles.use_denoising=False;scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.025
scene.cycles.max_bounces=4;scene.render.threads_mode="FIXED";scene.render.threads=4
scene.render.film_transparent=True;scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA"
scene.view_settings.view_transform="AgX"
scene.world=bpy.data.worlds.new("Neutral art studio");scene.world.use_nodes=True
scene.world.node_tree.nodes.get("Background").inputs[0].default_value=(.72,.78,.86,1)
scene.world.node_tree.nodes.get("Background").inputs[1].default_value=.24
cd=bpy.data.cameras.new("OBCF orthographic camera");cam=bpy.data.objects.new("OBCF orthographic camera",cd);scene.collection.objects.link(cam);scene.camera=cam;cd.type="ORTHO"
def point(o,t):o.rotation_euler=(Vector(t)-o.location).to_track_quat("-Z","Y").to_euler()
lights=[]
for name,loc,power,size,col in [("Key",(-1.8,-2.7,2.3),105,1.4,(1,.94,.86)),("Fill",(2,-1.8,1.1),65,1.6,(.80,.91,1)),("Rim",(.4,2,2.4),95,1.1,(.90,1,.96))]:
    ld=bpy.data.lights.new(name,"AREA");ld.energy=power;ld.shape="DISK";ld.size=size;ld.color=col
    l=bpy.data.objects.new(name,ld);scene.collection.objects.link(l);lights.append((l,Vector(loc)))
clay=material("Neutral geometry audit",(.32,.32,.32),0,.78)
receipt={"source_sha256":hashlib.sha256(raw).hexdigest(),"candidate":"OBCF01_FEMALE_JADE_SWORD","base":"Mint Hanfu derivative","static_only":True,"runtime_activation":False,"master_approved":False,
"edited_vertices":int(np.sum(np.linalg.norm(moved-orig,axis=1)>1e-5)),"max_vertex_displacement":float(np.max(np.linalg.norm(moved-orig,axis=1))),
"painted_texels":int(cloth.sum()),"face_texture_unchanged":True,"weapon_objects":len(weapons.objects),"hair_objects":len(haircol.objects),"renders":[]}
def save():
    (output/"receipt.json").write_text(json.dumps(receipt,indent=2))
save()
def shot(name,angle,elev,target,scale,res,clay_mode=False,show_sword=False):
    a=math.radians(angle);e=math.radians(elev);target=Vector(target)
    cam.location=target+Vector((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e)))*4
    point(cam,target);cd.ortho_scale=scale
    scene.render.resolution_x,scene.render.resolution_y=res
    for l,v in lights:
        l.location=(math.cos(a)*v.x-math.sin(a)*v.y,math.sin(a)*v.x+math.cos(a)*v.y,v.z);point(l,(0,0,.15))
    for o in weapons.objects:o.hide_render=not show_sword
    bpy.context.view_layer.material_override=clay if clay_mode else None
    f=output/(name+".png");scene.render.filepath=str(f);bpy.ops.render.render(write_still=True)
    receipt["renders"].append({"file":f.name,"sha256":hashlib.sha256(f.read_bytes()).hexdigest()});save()
for name,a in [("front",0),("threequarter",45),("side",90),("back",180)]:
    shot(name,a,0,(0,0,0),2.16,(768,1024))
shot("face_material",0,0,(0,-.02,.705),.49,(768,768))
shot("face_clay",0,0,(0,-.02,.705),.49,(768,768),True)
shot("body_clay",0,0,(0,0,0),2.16,(768,1024),True)
shot("game_angle",45,31.3,(0,0,0),2.16,(768,1024))
shot("character_and_sword",0,0,(.24,0,0),2.45,(1024,1024),False,True)
bpy.context.view_layer.material_override=None
bpy.ops.file.pack_all()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(output/"OBCF01_Female_JadeSword.blend"))
receipt["status"]="RENDERED_PENDING_VISUAL";save()
print(json.dumps(receipt))
