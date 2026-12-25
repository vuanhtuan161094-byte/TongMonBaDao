"""TSM06 exterior-only derivative of the exact TSM05 master.
No core geometry, locked compounds, or original native layers are rerendered.
A continuous meadow underlay, source tree collections, and a gate approach
use the original orthographic orientation and world registration.
"""
import bpy,sys,json,hashlib,math,random,io
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
src,native,out,deps=map(Path,sys.argv[sys.argv.index('--')+1:])
sys.path.insert(0,str(deps))
import numpy as np
from PIL import Image
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
PIN='4fdf90f717686f1dc69b181955f12c4b4f622ed1740be68c1f21f8aab345a334'
assert sha(src)==PIN
m=json.loads((native/'manifest.json').read_text())
r=json.loads((src.parent/'craft_receipt.json').read_text())
assert m['source_sha256']==r['master_sha256']==PIN
assert len(m['compounds'])==13
for row in m['ground']+m['compounds']+[m['heightfield']]:
    assert sha(native/row['file'])==row['sha256']
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
sc=bpy.context.scene;vl=bpy.context.view_layer
# Fail fast BEFORE texture synthesis, tree scatter and rendering.
# Compare actual projections at both camera scales. A unit-length difference
# in Blender float32 screen coordinates is ill-conditioned for extrapolation.
cam=sc.objects['whole sect game projection'];sc.camera=cam
W,H=m['size'];sc.render.resolution_x=W;sc.render.resolution_y=H;sc.render.resolution_percentage=100
vl.update()
def pixel(v):
    q=world_to_camera_view(sc,cam,Vector(v))
    return (float(q.x)*sc.render.resolution_x,(1.0-float(q.y))*sc.render.resolution_y)
assert math.dist(pixel((0,0,0)),m['origin_px'])<.02
assert math.dist(np.subtract(pixel((1,0,0)),pixel((0,0,0))),m['axes_px'][0])<.02
probes=[(0,0,0),(180,-170,0),(-180,170,3),(0,-170,0),(180,170,0),(-180,-170,3)]
old_pixels=[pixel(v) for v in probes]
cam.data=cam.data.copy();cam.data.ortho_scale*=2.6
sc.render.resolution_x=4096;sc.render.resolution_y=2304
# Orthographic projection does not depend on camera distance. The original
# 850-unit camera can clip a large plain on both ends. Fit the full derivative
# terrain volume BEFORE art work; do not relax the final alpha coverage gate.
E=1000
corners=[Vector((x,y,z)) for x in (-E,E) for y in (-E,E) for z in (-5,100)]
vl.update()
def depths():
    inv=cam.matrix_world.inverted()
    return [-(inv@v).z for v in corners]
before=depths()
back=max(0.0,20.0-min(before))
cam.location+=cam.matrix_world.to_quaternion()@Vector((0,0,back))
vl.update()
after=depths()
cam.data.clip_start=0.1
cam.data.clip_end=max(cam.data.clip_end,max(after)+100.0)
assert min(after)>cam.data.clip_start and max(after)<cam.data.clip_end
print('TSM06_CLIP_PREFLIGHT',json.dumps({'before':before,'after':after,'camera_back':back,'clip_end':cam.data.clip_end}),flush=True)

origin=pixel((0,0,0))
ratio=W*2.6/sc.render.resolution_x
rect=[m['origin_px'][0]-origin[0]*ratio,m['origin_px'][1]-origin[1]*ratio,4096*ratio,2304*ratio]
errors=[]
for v,old in zip(probes,old_pixels):
    q=pixel(v)
    errors.append(math.dist((rect[0]+q[0]*ratio,rect[1]+q[1]*ratio),old))
projection_error=max(errors)
print('TSM06_PROJECTION_PREFLIGHT',json.dumps({'source_pixel_errors':errors,'ratio':ratio,'rect':rect}),flush=True)
# Both projections must agree to a small fraction of one source pixel.
assert projection_error<.05,errors
land=bpy.data.collections['TSM01_COMMON_LANDSCAPE']
core=next(o for o in land.objects if o.name.startswith('continuous terraced common terrain'))
road=next(o for o in sc.objects if o.name.startswith('hierarchical connected FL02 road mesh'))
groundmat=core.material_slots[0].material
node=next(n for n in groundmat.node_tree.nodes if n.type=='TEX_IMAGE' and n.image and n.image.packed_file and ('BC' in n.image.name or 'BC' in n.image.filepath))
source=np.array(Image.open(io.BytesIO(bytes(node.image.packed_file.data))).convert('RGB'))
sh,sw=source.shape[:2]
# Select a genuinely grassy source patch, away from the painted internal roads.
# Mirror-repeat this patch; blend to the original atlas over the first 20 units.
patchsize=round(sw*24/360)
candidates=[]
for x in range(0,sw-patchsize+1,patchsize):
    for y in range(0,sh-patchsize+1,patchsize):
        if not (x<patchsize or x>sw-2*patchsize or y<patchsize or y>sh-2*patchsize):continue
        q=source[y:y+patchsize,x:x+patchsize].astype(np.float32)
        candidates.append((float((q[:,:,1]-q[:,:,0]).mean()),x,y))
_,sx,sy=max(candidates)
patch=source[sy:sy+patchsize,sx:sx+patchsize]
# Actual boundary heights from the previously exported native field, not a
# new heightfield for gameplay. Only exterior elevations gently settle to plains.
field=m['heightfield'];elev=np.fromfile(native/field['file'],dtype='<f4').reshape(341,361)
assert np.isfinite(elev).all()
def dz(x,y):return max(abs(x)-180,abs(y)-170,0)
def smooth(t):t=max(0,min(1,t));return t*t*(3-2*t)
def z(x,y):
    a=max(0,min(360,round(x+180)));b=max(0,min(340,round(170-y)))
    blend=smooth(dz(x,y)/62)
    return (float(elev[b,a])-.12)*(1-blend)+(.30+.38*math.sin(x*.011+y*.008)*math.cos(y*.013-x*.005))*blend
def road_center(y):
    d=max(0,-y-186)
    return 26*math.sin(d*.009)+8*math.sin(d*.019)
def mirror(v):return 1-np.abs(np.mod(v,2)-1)
# Continuous source texture: no cloned building imagery or artificially
# generated terrain color. Broad variation is a restrained material modulation.
N=4096
xx=np.linspace(-E,E,N,dtype=np.float32)[None,:]
atlas=np.empty((N,N,3),np.uint8)
for start in range(0,N,128):
    stop=min(start+128,N);yy=np.linspace(E,-E,N,dtype=np.float32)[start:stop,None]
    d=np.maximum(np.maximum(np.abs(xx)-180,np.abs(yy)-170),0)
    t=np.clip(d/22,0,1);t=t*t*(3-2*t)
    ox=np.minimum(sw-1,np.int32(mirror((xx+180)/360)*(sw-1)))
    oy=np.minimum(sh-1,np.int32(mirror((170-yy)/340)*(sh-1)))
    orig=source[oy,ox].astype(np.float32)
    px=np.int32(mirror((xx+55)/24)*(patchsize-1))
    py=np.int32(mirror((yy-31)/24)*(patchsize-1))
    grass=patch[py,px].astype(np.float32)
    macro=.92+.08*np.sin(xx*.019+yy*.011)+.055*np.cos(yy*.031-xx*.017)
    grass*=macro[...,None]
    # A continuation of the entrance lane gradually becomes a dirt path.
    v=np.maximum(0,-yy-186);cx=26*np.sin(v*.009)+8*np.sin(v*.019)
    width=5.2-1.3*np.clip(v/350,0,1)
    dirt=np.clip((width+2-np.abs(xx-cx))/2.4,0,1)*np.clip((-yy-184)/16,0,1)
    dirt*=np.clip((720+yy)/90,0,1)
    soil=grass*.68+np.array([146,127,91],np.float32)*.32
    grass=grass*(1-dirt[...,None]*.80)+soil*dirt[...,None]*.80
    atlas[start:stop]=np.uint8(np.clip(orig*(1-t[...,None])+grass*t[...,None],0,255))
tex=out/'TSM06_meadow_source_derivative.png';Image.fromarray(atlas).save(tex)
del atlas,source
# Keep master untouched: hide the original scene, then render only exterior
# derivatives with its original lights. Terrain underlap is just a backing plane.
for o in list(sc.objects):
    if o.type not in {'LIGHT','CAMERA'}:o.hide_render=True
col=bpy.data.collections.new('TSM06_EXTERIOR_DERIVATIVES');sc.collection.children.link(col)
def mesh(name,vertices,faces,mat,uv_fn):
    data=bpy.data.meshes.new(name);data.from_pydata(vertices,[],faces);data.update()
    ob=bpy.data.objects.new(name,data);col.objects.link(ob);data.materials.append(mat)
    uv=data.uv_layers.new(name='SOURCE_UV')
    for loop in data.loops:
        x,y,_=data.vertices[loop.vertex_index].co;uv.data[loop.index].uv=uv_fn(x,y)
    for poly in data.polygons:poly.use_smooth=True
    return ob
mat=bpy.data.materials.new('TSM06 source EM02 continued meadow');mat.use_nodes=True
nt=mat.node_tree;bs=nt.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.88
im=nt.nodes.new('ShaderNodeTexImage');im.image=bpy.data.images.load(str(tex));im.extension='EXTEND'
nt.links.new(im.outputs['Color'],bs.inputs['Base Color'])
# Dense samples at old boundaries, coarse distant plain. No mountains.
xs=sorted(set(range(-E,E+1,20))|{-184,-180,-176,176,180,184})
ys=sorted(set(range(-E,E+1,20))|{-174,-170,-166,166,170,174})
verts=[(x,y,z(x,y)) for y in ys for x in xs]
faces=[]
for j in range(len(ys)-1):
    for i in range(len(xs)-1):
        k=j*len(xs)+i;faces.append((k,k+1,k+1+len(xs),k+len(xs)))
mesh('TSM06 continuous exterior meadow only',verts,faces,mat,lambda x,y:((x+E)/(2*E),(y+E)/(2*E)))
# Preserve original gate road width and source paving at the seam. It narrows
# gently and ends where the unpaved path begins; no new navigable cells.
vr=[];fr=[]
for i,y in enumerate(range(-168,-206,-2)):
    t=smooth((-y-170)/35);cx=road_center(y);width=8-3*t
    vr.extend([(cx-width,y,z(cx-width,y)+.37),(cx+width,y,z(cx+width,y)+.37)])
    if i:fr.append((i*2-2,i*2-1,i*2+1,i*2))
mesh('TSM06 gate approach continuation',vr,fr,road.material_slots[0].material,lambda x,y:(x/12,y/12))
# Select actual source tree collections; preserve original proportions, vary
# yaw/scale and use clustered Poisson-like placement outside the core.
protos={}
for ob in land.objects:
    if ob.instance_type!='COLLECTION' or not ob.instance_collection:continue
    if not any(k in ob.name.lower() for k in ('outer mature tree','border grove','cluster mature canopy','bamboo transition')):continue
    protos.setdefault(ob.instance_collection.name,ob)
assert len(protos)>=2, list(protos)
pool=list(protos.values())
rng=random.Random(261225);points=[];placed=[]
def plant(x,y):
    d=dz(x,y)
    if d<18 or d>530 or (y<-168 and abs(x-road_center(y))<15):return False
    if any(math.hypot(x-a,y-b)<12 for a,b in points):return False
    p=rng.choice(pool);o=bpy.data.objects.new('TSM06 source canopy',None);col.objects.link(o)
    o.instance_type='COLLECTION';o.instance_collection=p.instance_collection
    o.location=(x,y,z(x,y)+.02);o.scale=tuple(v*rng.uniform(.80,1.08) for v in [p.scale.x]*3)
    # Uniform scale, never squash the source tree.
    o.scale=(o.scale.x,)*3;o.rotation_euler.z=rng.uniform(0,math.tau)
    points.append((x,y));placed.append({'collection':p.instance_collection.name,'xyz':[x,-y,z(x,y)],'scale':o.scale.x})
    return True
# Near irregular shelter belts and distant small groves, with wide open fields.
centers=[(-213,-125),(-227,56),(-223,163),(222,-142),(228,24),(239,157),
         (-129,218),(8,230),(140,226),(-142,-226),(115,-236),
         (-340,300),(330,300),(-330,-300),(340,-320),(20,380),(-250,400),(240,420)]
for cx,cy in centers:
    for j in range(20):
        a=rng.uniform(0,math.tau);rr=rng.uniform(3,42)
        plant(cx+math.cos(a)*rr,cy+math.sin(a)*rr)
for j in range(90):
    plant(rng.uniform(-540,540),rng.uniform(-490,490))
assert len(placed)>=60
sc.render.film_transparent=True;sc.render.use_border=False;sc.render.use_crop_to_border=False
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA'
sc.cycles.samples=16;sc.cycles.device='CPU';sc.cycles.use_denoising=True
p=out/'tsm06_exterior.png';sc.render.filepath=str(p)
bpy.ops.render.render(write_still=True)
with Image.open(p) as q:
    assert q.size==(4096,2304)
    alpha=np.asarray(q.getchannel('A'))
    coverage=float(np.mean(alpha>250))
    print('TSM06_ALPHA_COVERAGE',coverage,flush=True)
    assert coverage>.995,('exterior camera uncovered',coverage)
    q.convert('RGB').save(out/'tsm06_exterior_rgb.png')
p.unlink();p=out/'tsm06_exterior_rgb.png'
assert sha(src)==PIN
doc={'schema':'tmb.tsm06.exterior.v1','source_sha256':PIN,'native_manifest_sha256':sha(native/'manifest.json'),
     'status':'VISUAL_EXTERIOR_ONLY_NO_GAMEPLAY_EXPANSION','file':p.name,'sha256':sha(p),'rect':rect,
     'size':[4096,2304],'core_extent':[360,340],'source_texture':node.image.name,'source_texture_derivative_sha256':sha(tex),
     'source_tree_collections':sorted(protos),'trees':placed,'gate_approach':True,
     'projection_max_error_px':projection_error,'coverage':coverage,'camera_clip_end':cam.data.clip_end,'full_map_rerender':False,'locked_compounds_rendered':0,'terrain_bounds':[-E,E,-E,E],
     'references':{'jx3d':'3882274d58905ed8f01ed8d6dd57eb2c1db53c08','blender_skills':'04fbfe6f4e93a9c9df623144e4ba64e43645a58b'}}
(out/'tsm06_exterior.json').write_text(json.dumps(doc,indent=2,ensure_ascii=False)+'\n')
print('TSM06_EXTERIOR_EXPORTED',len(placed),p.name,sha(p),rect,flush=True)
