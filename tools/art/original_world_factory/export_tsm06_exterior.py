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
from PIL import Image, ImageFilter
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
# Invert the measured orthographic projection at both terrain elevation
# limits. All four image corners must land inside the derivative mesh.
vl.update()
o=np.asarray(pixel((0,0,0)),dtype=np.float64)
basis=np.column_stack(((np.asarray(pixel((100,0,0)))-o)/100,
                       (np.asarray(pixel((0,100,0)))-o)/100))
inverse=np.linalg.inv(basis)
footprint=[]
for h in (-5.0,8.0):
    origin_h=np.asarray(pixel((0,0,h)))
    for px in (0.0,float(sc.render.resolution_x)):
        for py in (0.0,float(sc.render.resolution_y)):
            footprint.append((inverse@(np.array([px,py])-origin_h)).tolist())
required=max(abs(v) for q in footprint for v in q)
E=int(math.ceil((required+80)/20)*20)
assert E>=required+60
print('TSM06_FRUSTUM_GROUND',json.dumps({'corners_xy':footprint,'required_extent':required,'chosen_extent':E}),flush=True)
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
# A bank of genuine source meadow crops. Rank for vegetated colour,
# avoid baked road patches, and retain independent crop origins. The
# stochastic rotation/shift approach is informed by Terrain3D; this is a
# separate offline NumPy implementation, not its shader copied into Blender.
patchsize=round(sw*24/360)
candidates=[]
for x in range(0,sw-patchsize+1,max(1,patchsize//2)):
    for y in range(0,sh-patchsize+1,max(1,patchsize//2)):
        q=source[y:y+patchsize,x:x+patchsize].astype(np.float32)
        green=q[:,:,1]-q[:,:,0]
        score=float(green.mean()-.22*green.std()-.04*q.mean())
        candidates.append((score,x,y))
selected=[]
for score,x,y in sorted(candidates,reverse=True):
    if all(math.hypot(x-a,y-b)>patchsize*1.4 for _,a,b in selected):
        selected.append((score,x,y))
    if len(selected)==10:break
assert len(selected)>=6
crops=[Image.fromarray(source[y:y+patchsize,x:x+patchsize]).resize((128,128),Image.Resampling.LANCZOS) for _,x,y in selected]
base_color=np.mean([np.asarray(c,dtype=np.float32).mean(axis=(0,1)) for c in crops],axis=0)
# Remove baked broad shading from each crop so it cannot become a repeated
# diagonal stripe. Retain real source detail at moderate contrast.
bank=[]
for c in crops:
    q=np.asarray(c,dtype=np.float32)
    low=np.asarray(c.filter(ImageFilter.GaussianBlur(12)),dtype=np.float32)
    bank.append(np.clip(base_color+(q-low)*.82,0,255))
bank=np.stack(bank).astype(np.float32)
patch_origins=[[x,y] for _,x,y in selected]
print('TSM06_SOURCE_PATCH_BANK',json.dumps({'origins':patch_origins,'patch_size':patchsize,'base_color':base_color.tolist()}),flush=True)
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
def fade(v):
    t=np.clip(v,0,1)
    return t*t*(3-2*t)
def hash2(x,y,salt):
    # Stable uint32 lattice hash (no periodic sine pattern or global RNG).
    a=np.asarray(x,dtype=np.int64).astype(np.uint32)
    b=np.asarray(y,dtype=np.int64).astype(np.uint32)
    h=(a*np.uint32(374761393))^(b*np.uint32(668265263))^np.uint32(salt)
    h=(h^(h>>np.uint32(13)))*np.uint32(1274126177)
    h=h^(h>>np.uint32(16))
    return (h&np.uint32(16777215)).astype(np.float32)/16777216.0
def field_noise(x,y,scale,salt):
    gx=x/scale;gy=y/scale
    ix=np.floor(gx).astype(np.int64);iy=np.floor(gy).astype(np.int64)
    u=fade(gx-ix);v=fade(gy-iy)
    a=hash2(ix,iy,salt)*(1-u)+hash2(ix+1,iy,salt)*u
    b=hash2(ix,iy+1,salt)*(1-u)+hash2(ix+1,iy+1,salt)*u
    return (a*(1-v)+b*v).astype(np.float32)
def meadow(x,y):
    # Four independently transformed source samples blend continuously.
    # Random orientation, scale, offset and crop index break UV repetition.
    step=38.0;gx=x/step;gy=y/step
    ix=np.floor(gx).astype(np.int64);iy=np.floor(gy).astype(np.int64)
    u=fade(gx-ix).astype(np.float32);v=fade(gy-iy).astype(np.float32)
    shape=np.broadcast_shapes(x.shape,y.shape)
    result=np.zeros((*shape,3),dtype=np.float32)
    for dx,dy in ((0,0),(1,0),(0,1),(1,1)):
        cx=ix+dx;cy=iy+dy
        angle=hash2(cx,cy,173)*math.tau
        cs=np.cos(angle);sn=np.sin(angle)
        scale=19.0+18.0*hash2(cx,cy,619)
        lx=x-cx*step;ly=y-cy*step
        pu=mirror((lx*cs-ly*sn)/scale+hash2(cx,cy,1921)*2)
        pv=mirror((lx*sn+ly*cs)/scale+hash2(cx,cy,2521)*2)
        # Bilinear lookup in real patch bank, without hard tile boundaries.
        a=pu*127;b=pv*127
        ax=np.floor(a).astype(np.int32);by=np.floor(b).astype(np.int32)
        fx=(a-ax)[...,None];fy=(b-by)[...,None]
        k=np.minimum(len(bank)-1,(hash2(cx,cy,4103)*len(bank)).astype(np.int32))
        bx=np.minimum(ax+1,127);ey=np.minimum(by+1,127)
        rgb=(bank[k,by,ax]*(1-fx)+bank[k,by,bx]*fx)*(1-fy)+(bank[k,ey,ax]*(1-fx)+bank[k,ey,bx]*fx)*fy
        w=(u if dx else 1-u)*(v if dy else 1-v)
        result+=rgb.astype(np.float32)*w[...,None]
    return result
# Continuous, art-directed grass/dry meadow/bare-earth masks at three
# spatial scales. No periodic macro waves or duplicated original road grid.
# Sample a reflected strip of the genuine source meadow rather than
# extending the last texel into directional smears. Broader colour matching
# uses a low-pass copy; detailed exterior grass remains stochastic.
edge_low=np.asarray(Image.fromarray(source).filter(ImageFilter.GaussianBlur(11)),dtype=np.float32)
N=4096
xx=np.linspace(-E,E,N,dtype=np.float32)[None,:]
atlas=np.empty((N,N,3),np.uint8)
for start in range(0,N,64):
    stop=min(start+64,N);yy=np.linspace(E,-E,N,dtype=np.float32)[start:stop,None]
    d=np.maximum(np.maximum(np.abs(xx)-180,np.abs(yy)-170),0)
    t=fade(d/29)
    ox=np.int32(mirror((xx+180)/360)*(sw-1))
    oy=np.int32(mirror((170-yy)/340)*(sh-1))
    orig=source[oy,ox].astype(np.float32)
    edge=edge_low[oy,ox]
    softness=fade(d/4.0)[...,None]
    orig=orig*(1-softness)+edge*softness
    grass=meadow(xx,yy)
    large=field_noise(xx,yy,235,9721)
    medium=field_noise(xx,yy,82,17319)
    small=field_noise(xx,yy,24,25913)
    moisture=large*.58+medium*.31+small*.11
    dry=fade((.51-moisture)/.25)
    lush=fade((moisture-.48)/.30)
    worn=fade((medium*.67+small*.33-.68)/.24)*dry*.52
    gray=grass.mean(axis=-1,keepdims=True)
    grass=grass*(1-dry[...,None]*.24)+gray*dry[...,None]*.24
    grass+=dry[...,None]*np.array([12,5,-8],np.float32)
    grass+=lush[...,None]*np.array([-10,2,-5],np.float32)
    grass*= (.91+.16*large+.08*medium)[...,None]
    soil=grass*.44+np.array([143,125,93],np.float32)*.56
    grass=grass*(1-worn[...,None])+soil*worn[...,None]
    # Gate paving continues into a worn, curved soil lane with soft shoulders.
    v=np.maximum(0,-yy-186)
    cx=26*np.sin(v*.009)+8*np.sin(v*.019)
    width=7.6-3.4*fade(v/460)+small*.8
    path=fade((width+3.5-np.abs(xx-cx))/3.5)*fade((-yy-174)/18)
    path*=fade((890+yy)/130)
    track=fade((width*.72+1-np.abs(xx-cx))/1.8)*path
    soil=grass*.38+np.array([154,135,104],np.float32)*.62
    grass=grass*(1-path[...,None]*.72)+soil*path[...,None]*.72
    grass*=1-track[...,None]*.075
    joined=orig*(1-t[...,None])+grass*t[...,None]
    # Dirt underlay must be present beneath the fading paving even within
    # the transition strip. Never paint over the original gameplay art.
    join=path*fade(d/3)*.74
    joined=joined*(1-join[...,None])+soil*join[...,None]
    atlas[start:stop]=np.uint8(np.clip(joined,0,255))
tex=out/'TSM06_meadow_source_derivative.png';Image.fromarray(atlas).save(tex)
del atlas,source,bank,edge_low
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
# Fade the final paving into the already authored dirt underlay.
# Copy the material: the original FL02 material and the master remain intact.
paving_mat=road.material_slots[0].material.copy()
paving_mat.name='TSM06 independent weathered gate paving'
paving=mesh('TSM06 gate approach continuation',vr,fr,paving_mat,lambda x,y:(x/12,y/12))
fade_attr=paving.data.attributes.new(name='TSM06_PAVING_BLEND',type='FLOAT',domain='POINT')
for vertex in paving.data.vertices:
    fade_attr.data[vertex.index].value=1.0-smooth((-vertex.co.y-177.0)/25.0)
nt=paving_mat.node_tree
output=next(n for n in nt.nodes if n.type=='OUTPUT_MATERIAL' and n.is_active_output)
surface=output.inputs['Surface']
assert surface.is_linked
original=surface.links[0].from_socket
attr=nt.nodes.new('ShaderNodeAttribute');attr.attribute_name='TSM06_PAVING_BLEND'
transparent=nt.nodes.new('ShaderNodeBsdfTransparent')
blend=nt.nodes.new('ShaderNodeMixShader')
nt.links.new(attr.outputs['Fac'],blend.inputs[0])
nt.links.new(transparent.outputs[0],blend.inputs[1])
nt.links.new(original,blend.inputs[2])
nt.links.new(blend.outputs[0],surface)
# Select actual source tree collections; preserve original proportions, vary
# yaw/scale and use clustered Poisson-like placement outside the core.
protos={}
understory={}
for ob in land.objects:
    if ob.instance_type!='COLLECTION' or not ob.instance_collection:continue
    label=ob.name.lower()
    if 'bamboo transition' in label:
        understory.setdefault(ob.instance_collection.name,ob)
    elif any(k in label for k in ('outer mature tree','border grove','cluster mature canopy')):
        protos.setdefault(ob.instance_collection.name,ob)
assert len(protos)>=2,list(protos)
pool=list(protos.values());small_pool=list(understory.values())
rng=random.Random(261225);points=[];placed=[]
def plant(x,y,kind='canopy'):
    d=dz(x,y)
    # Keep actual core, and the approach corridor, entirely clear.
    if d<13 or d>710 or (y<-168 and abs(x-road_center(y))<19):return False
    if len(placed)>=330:return False
    gap=10.5 if kind=='canopy' else 7.5
    if any(math.hypot(x-a,y-b)<max(gap,r) for a,b,r in points):return False
    p=rng.choice(small_pool if kind=='understory' and small_pool else pool)
    o=bpy.data.objects.new('TSM06 source '+kind,None);col.objects.link(o)
    o.instance_type='COLLECTION';o.instance_collection=p.instance_collection
    o.location=(x,y,z(x,y)+.02)
    # Preserve true proportions; vary scale only uniformly.
    factor=rng.uniform(.84,1.16) if kind=='canopy' else rng.uniform(.78,1.02)
    o.scale=(p.scale.x*factor,)*3;o.rotation_euler.z=rng.uniform(0,math.tau)
    points.append((x,y,gap))
    placed.append({'collection':p.instance_collection.name,'xyz':[x,-y,z(x,y)],'scale':o.scale.x,'kind':kind})
    return True
# Asymmetric shelter belts and irregular groves, varying extent/density.
# Long axis follows natural field margins, not a rectangular plantation.
groves=[(-226,-103,47,94,.23),(-253,104,54,112,-.42),
        (229,78,47,121,.18),(252,-137,68,58,-.6),
        (-118,239,105,41,.22),(116,253,76,53,-.4),
        (-128,-248,74,48,.55),(142,-285,62,91,-.34),
        (-403,323,109,63,.70),(352,379,139,58,-.24),
        (-396,-386,119,67,-.42),(405,-414,88,68,.72),
        (32,468,126,43,.15),(-587,102,89,110,.5),
        (590,192,100,63,-.4)]
for idx,(cx,cy,rx,ry,angle) in enumerate(groves):
    c=math.cos(angle);ss=math.sin(angle)
    for j in range(36 if idx<8 else 23):
        a=rng.uniform(0,math.tau);r=math.sqrt(rng.random())
        dx=rx*r*math.cos(a);dy=ry*r*math.sin(a)
        x=cx+dx*c-dy*ss;y=cy+dx*ss+dy*c
        plant(x,y,'understory' if j%7==0 and small_pool else 'canopy')
# Solitary trees in field margins, not uniform noise across the plain.
for j in range(60):
    x=rng.uniform(-650,650);y=rng.uniform(-650,650)
    if rng.random()<.37:plant(x,y)
assert len(placed)>=100
print('TSM06_VEGETATION',json.dumps({'count':len(placed),'collections':sorted(set(p['collection'] for p in placed))}),flush=True)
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
     'source_tree_collections':sorted(set(protos)|set(understory)),'trees':placed,'gate_approach':True,
     'art_revision':'PREMIUM_STOCHASTIC_R2_1','parent_exterior_artifact':17826226575,'seam_transition_units':29,'paving_fade_units':25,'source_patch_origins':patch_origins,'source_patch_size':patchsize,'frustum_required_extent':required,
     'projection_max_error_px':projection_error,'coverage':coverage,'camera_clip_end':cam.data.clip_end,'full_map_rerender':False,'locked_compounds_rendered':0,'terrain_bounds':[-E,E,-E,E],
     'references':{'jx3d':'3882274d58905ed8f01ed8d6dd57eb2c1db53c08','blender_skills':'04fbfe6f4e93a9c9df623144e4ba64e43645a58b','terrain3d':'ea9067bfcecf8f91d2db0cf96697b4ff7010f5a7'}}
(out/'tsm06_exterior.json').write_text(json.dumps(doc,indent=2,ensure_ascii=False)+'\n')
print('TSM06_EXTERIOR_EXPORTED',len(placed),p.name,sha(p),rect,flush=True)
