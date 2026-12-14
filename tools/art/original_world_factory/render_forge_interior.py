#!/usr/bin/env python3
"""Design-only roof/interior proof for the exact CI261 southwest forge hall.
Blender offline authoring, not Godot runtime. One source model, two view layers.
Run: blender -b -t 4 --python-exit-code 1 --python render_forge_interior.py -- OUTDIR
"""
from pathlib import Path
import sys, json, hashlib, math, struct
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from bpy_extras.object_utils import world_to_camera_view

ROOT = Path(__file__).resolve().parent
DEST = Path(sys.argv[sys.argv.index('--') + 1]).resolve()
DEST.mkdir(parents=True, exist_ok=True)
EXPECTED = {'factory.py':'9ce46f58daa4f89950585c97538e6d48e501e04c', 'imperial_review.py':'d66fc85353f5b21929e4fbcdb1c3dc76bbef7b12', 'imperial_zones.py':'afceb7708f104e18ab07922a0499e5bc06a555cb'}
def git_blob(path):
    raw = path.read_bytes()
    return hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()
assert all(git_blob(ROOT/name)==digest for name,digest in EXPECTED.items()), 'CI261 source identity changed'
# Same definitions and initial palette/scene reset as CI261. Do not execute its render loop.
saved_argv, saved_file = sys.argv[:], __file__
sys.argv = ['blender','--','manufacturing']; __file__=str(ROOT/'imperial_review.py')
source = (ROOT/'imperial_review.py').read_text(encoding='utf-8')
marker = '\nif kind in ("hall","gate"):\n'
assert source.count(marker)==1
exec(compile(source.split(marker)[0], __file__, 'exec'), globals())
sys.argv, __file__ = saved_argv, saved_file
exec(compile((ROOT/'imperial_zones.py').read_text(encoding='utf-8'), str(ROOT/'imperial_zones.py'), 'exec'),globals())
scene = bpy.context.scene
FX,FY=-11.,-11.5
selected=[]; roof_objects=[]; front_objects=[]; collecting=False

def meshes():
    return [o for o in scene.objects if o.type=='MESH']
def new_objects(before):
    return [o for o in meshes() if o.as_pointer() not in before]
def snapshot():
    return {o.as_pointer() for o in meshes()}

original_hall, original_roof, original_lattice= court_hall,roof_tier,lattice

def tag_roof(*args,**kwargs):
    before=snapshot() if collecting else None
    result=original_roof(*args,**kwargs)
    if collecting: roof_objects.extend(new_objects(before))
    return result

def tag_lattice(cx,cy,z,w,h,front=True):
    before=snapshot() if collecting else None
    result=original_lattice(cx,cy,z,w,h,front)
    # Camera is southeast (positive X, negative Y), exactly as CI261.
    if collecting and ((front and cy<FY) or (not front and cx>FX)):
        front_objects.extend(new_objects(before))
    return result

def tag_hall(x,y,*args,**kwargs):
    global collecting
    target=(x,y)==(FX,FY)
    before=snapshot() if target else None
    collecting=target
    try: result=original_hall(x,y,*args,**kwargs)
    finally: collecting=False
    if target: selected.extend(new_objects(before))
    return result

court_hall,roof_tier,lattice=tag_hall,tag_roof,tag_lattice
manufacturing()
source_count=len(meshes()); assert source_count==1343,source_count
assert selected and roof_objects and front_objects
bpy.context.view_layer.update()
for ob in selected:
    lo,hi=bounds([ob]); midpoint=(lo+hi)/2
    # Doors and their brass parts face south. Upper front/east beams are occluders;
    # keep columns, foundations, stairs and rear enclosure unchanged.
    if ob.name.startswith(('grand double doors','golden door divider','door brass bosses')):
        front_objects.append(ob)
    elif ob.name.startswith(('continuous main lintel','gold frieze')) and midpoint.y<FY:
        front_objects.append(ob)
    elif ob.name.startswith('return lintel') and midpoint.x>FX:
        front_objects.append(ob)
roof_ids={o.as_pointer() for o in roof_objects}; front_ids={o.as_pointer() for o in front_objects}
assert not roof_ids & front_ids
sel_ids={o.as_pointer() for o in selected}; assert roof_ids|front_ids <= sel_ids
for ob in meshes():
    if ob.as_pointer() not in sel_ids: bpy.data.objects.remove(ob,do_unlink=True)
# Preserve every original mesh and its transform. Only collection membership changes.
def mesh_digest(objs):
    h=hashlib.sha256()
    for o in sorted(objs,key=lambda o:o.name):
        h.update(o.name.encode()); h.update(str([m.name for m in o.data.materials]).encode())
        for row in o.matrix_world:
            h.update(struct.pack('<4d',*row))
        for v in o.data.vertices: h.update(struct.pack('<3d',*v.co))
        for p in o.data.polygons: h.update(str(tuple(p.vertices)).encode())
    return h.hexdigest()
source_digest=mesh_digest(selected)
source_lo,source_hi=bounds(selected)
cols={}
for name in ('BASE','REAR','FRONT_OCCLUDER','ROOF','INTERIOR','SHADOW','ANCHORS'):
    col=bpy.data.collections.new(name);scene.collection.children.link(col);cols[name]=col

def move_to(o,name):
    col=cols[name]; col.objects.link(o)
    for prev in list(o.users_collection):
        if prev!=col: prev.objects.unlink(o)
    o['art_layer']=name
for o in selected:
    ptr=o.as_pointer()
    layer='ROOF' if ptr in roof_ids else 'FRONT_OCCLUDER' if ptr in front_ids else 'BASE' if o.name.startswith(('raised hall podium','projecting marble podium','Dressed stone entrance stair','balustrade square foot','carved marble post','post cornice','carved finial','marble hall threshold')) else 'REAR'
    move_to(o,layer)
    o['source_ci']=261
assert mesh_digest(selected)==source_digest,'original geometry changed'
# Add furnishings only in the revealed interior. Closed view excludes the collection entirely.
# Existing marble threshold upper surface z=.70. No new exterior silhouette/footprint.
Z=.70
for key,color,rough,metal in [('forge_steel',(.26,.31,.33),.33,.70),('forge_dark_steel',(.09,.12,.13),.45,.65),('forge_ash',(.12,.095,.065),.95,0),('forge_coal',(.052,.043,.035),.9,0),('forge_cloth',(.24,.13,.075),.85,0),('forge_copper',(.50,.20,.075),.43,.55)]:
    mat(key,color,rough,metal,.12)
# Hot coals are static prop material, not a gameplay particle/VFX.
mat('forge_hot',(.82,.23,.026),.6,0,.06)
node=M['forge_hot'].node_tree.nodes.get('Principled BSDF')
if 'Emission Color' in node.inputs:
    node.inputs['Emission Color'].default_value=(1,.14,.018,1)
    node.inputs['Emission Strength'].default_value=.8

def c(name,x,y,z,w,d,h,m,b=.025):return cube(name,(FX+x,FY+y,Z+z),(w,d,h),m,b)
def cyl(name,x,y,z,r,h,m,n=24):return polygon_cylinder(name,(FX+x,FY+y,Z+z),r,h,m,n)
def r(a,b,radius,m,n=10):return rod((FX+a[0],FY+a[1],Z+a[2]),(FX+b[0],FY+b[1],Z+b[2]),radius,m,n=n)
# Deliberate floor strip inlay, below all tools. Keep open circulation down the center.
before=snapshot()
for i in range(8):
    c('interior worn stone tile',-3.85+i*1.10,0,.025,1.04,4.40,.035,'paving_stone',.01)
# Stone/bronze hearth behind the forge operator, low enough to see from camera.
c('hearth carved stone plinth',-3.20,1.40,.16,2.15,1.65,.31,'stone')
c('hearth firebrick course',-3.20,1.40,.60,1.98,1.49,.60,'terracotta')
c('hearth recessed black bed',-3.20,1.38,.93,1.50,1.10,.08,'forge_coal')
for i in range(4):
    for j in range(3):
        ellipsoids('rough glowing coals',[(FX-3.72+i*.32,FY+1.00+j*.30,Z+1.00,.13,.12,.075)],'forge_hot' if (i+j)%3 else 'forge_coal')
for dx in (-.95,.95):c('hearth side bronze rim',-3.20+dx,1.40,1.00,.12,1.50,.14,'bronze')
c('hearth back bronze rim',-3.20,2.07,1.00,1.88,.12,.16,'bronze')
# Smithing anvil station, on left of central aisle.
c('anvil hardwood stump',-1.75,.35,.32,.76,.76,.64,'wood')
c('anvil steel base',-1.75,.35,.68,.85,.60,.14,'forge_dark_steel')
c('anvil waist',-1.75,.35,.83,.55,.34,.28,'forge_steel')
c('anvil striking face',-1.75,.35,1.04,1.12,.52,.17,'forge_steel')
mesh('anvil tapered horn',[(FX-1.17,FY+.10,Z+.97),(FX-1.17,FY+.60,Z+.97),(FX-1.17,FY+.35,Z+1.125),(FX-.73,FY+.35,Z+1.01)],[(0,1,2),(0,3,1),(1,3,2),(2,3,0)],'forge_steel')
# Quench tub. Visible inner surface below rim, no external water flow.
cyl('quench wooden vat',-3.45,-.35,0,.53,.68,'wood',24)
cyl('quench water surface',-3.45,-.35,.675,.45,.018,'water',32)
for zz in (.12,.54): ring(FX-3.45,FY-.35,Z+zz,.54,'bronze',.043)
ring(FX-3.45,FY-.35,Z+.71,.50,'wood_light',.055)
# Workbench and shelving on the right/rear, with tools and material trays.
for x in (1.83,4.12):
    for y in (.88,1.80):c('bench turned timber leg',x,y,.40,.22,.22,.80,'wood')
c('craft bench board',2.98,1.34,.86,2.64,1.24,.14,'wood_light')
c('bench lower shelf',2.98,1.34,.29,2.46,1.02,.10,'wood')
for xx in (2.10,3.62):c('ingot tray',xx,1.50,.98,.68,.56,.12,'forge_dark_steel')
for i in range(3):
    c('worked metal ingot',1.95+i*.24,1.50,1.10,.20,.35,.12,'forge_steel')
r((2.55,.96,1.02),(3.33,1.08,1.02),.045,'wood')
c('smith hammer head',3.36,1.08,1.02,.31,.16,.14,'forge_steel')
# Rack on rear wall, discrete from CI261 structure.
for x in (-.62,1.00):c('tool rack timber upright',x,2.06,.81,.14,.16,1.62,'wood')
for zz in (.49,1.28):c('tool rack cross member',.19,2.06,zz,1.72,.18,.13,'wood_light')
for i in range(4):
    x=-.40+i*.38
    r((x,1.93,.52),(x,1.93,1.54),.038,'forge_dark_steel')
    c('tool rack tool head',x,1.93,1.54,.20,.12,.12,'forge_steel')
for x,y in ((3.85,-.54),(3.85,-1.28)):
    c('ore storage crate',x,y,.26,.71,.61,.51,'wood')
    for dx in (-.24,.24):c('crate bronze strap',x+dx,y,.52,.07,.63,.035,'bronze')
# Two instrument trays by the hearth; no decorative NPC or fabricated worker.
for i in range(3):c('ore blank',-4.05+i*.23,-1.28,.10,.20,.34,.19,'forge_steel')
interior=new_objects(before)
for ob in interior:move_to(ob,'INTERIOR')
assert mesh_digest(selected)==source_digest
inside_lo,inside_hi=bounds(interior)
assert inside_lo.x>=FX-4.70 and inside_hi.x<=FX+4.70 and inside_lo.y>=FY-2.49 and inside_hi.y<=FY+2.49,(inside_lo[:],inside_hi[:])
# CI266 F04 head was occluded by the front pillar. Move only that
# candidate marker toward the open central aisle; the existing evaluated
# head-ray gate must still prove the new position. No accepted source mesh changes.
# Art sockets only: real existing profession 'forging' is a future presentation input.
# No new tasks, worker count, production slots, collision or gameplay assignments.
sockets=[('F01','hearth',(-3.20,.23)),('F02','anvil',(-1.75,-.65)),('F03','bench',(2.98,.25)),('F04','materials',(2.15,-.85))]
for id,role,(x,y) in sockets:
    ob=bpy.data.objects.new(id+' '+role,None);cols['ANCHORS'].objects.link(ob)
    ob.empty_display_type='CIRCLE';ob.empty_display_size=.23;ob.location=(FX+x,FY+y,Z+.05)
    ob['purpose']='candidate visual socket; no capacity or gameplay authority';ob['profession']='forging'
# Exactly same projection and daylight as CI261; camera reframed (translation only)
# around isolated workshop, not the full 44x46 compound. No model transform/scale.
N=896
s,cam=scene_setup(source_lo,source_hi,N)
cam.data.ortho_scale=N/(25*math.sqrt(2));cam.data.clip_end=250
bpy.context.view_layer.update()
pts=[world_to_camera_view(s,cam,o.matrix_world@Vector(v)) for o in selected for v in o.bound_box]
shift=Vector(((min(v.x for v in pts)+max(v.x for v in pts))/2-.5,(min(v.y for v in pts)+max(v.y for v in pts))/2-.5))
cam.location+=cam.matrix_world.to_quaternion()@Vector((shift.x*cam.data.ortho_scale,shift.y*cam.data.ortho_scale,60))
bpy.context.view_layer.update()
origin=screen(s,cam,(FX,FY,0),N);pa=screen(s,cam,(FX+1,FY,0),N);pb=screen(s,cam,(FX,FY-1,0),N)
projection=[[pa[i]-origin[i] for i in range(2)],[pb[i]-origin[i] for i in range(2)]]
assert all(abs(projection[j][i]-((25,13),(-25,13))[j][i])<.02 for j in range(2) for i in range(2)),projection
pts=[world_to_camera_view(s,cam,o.matrix_world@Vector(v)) for o in selected+interior for v in o.bound_box]
assert all(.015<v.x<.985 and .015<v.y<.985 and v.z>0 for v in pts),'clipping'
s.cycles.samples=24;s.cycles.adaptive_threshold=.08;s.cycles.max_bounces=4;s.cycles.seed=261
s.render.threads_mode='FIXED';s.render.threads=4
for ob in list(s.objects):
    if ob.type=='LIGHT':bpy.data.objects.remove(ob,do_unlink=True)
sun=bpy.data.lights.new('Imperial warm daylight','SUN');sun.energy=2.5;sun.angle=math.radians(14);sun.color=(1,.88,.76)
sun_ob=bpy.data.objects.new('Imperial warm daylight',sun);s.collection.objects.link(sun_ob);sun_ob.rotation_euler=Vector((.55,.35,-1)).to_track_quat('-Z','Y').to_euler()
s.world.node_tree.nodes.get('Background').inputs['Strength'].default_value=.80
closed=bpy.context.view_layer;closed.name='CLOSED';opened=s.view_layers.new('OPEN')
for layer,names in [(closed,('INTERIOR','ANCHORS')),(opened,('ROOF','FRONT_OCCLUDER','ANCHORS'))]:
    for name in names:layer.layer_collection.children[name].exclude=True
    layer.use=False
closed.use=True
# Store one editable blend, both view layers; default exterior. SHADOW is empty:
# shadows derive from the geometry visible in each view, not a baked roof layer.
s['source_ci']=261;s['review_only']=True;s['source_hall_local_xy']=[FX,FY]
blend=DEST/'forge_living_architecture.blend';bpy.ops.wm.save_as_mainfile(filepath=str(blend))
# Sanitize geometry as the original CI261 render does, on a transient copy in memory.
# Interior must be visible during modifier evaluation. Temporarily remove exclusions.
for name in ('INTERIOR','ANCHORS'):closed.layer_collection.children[name].exclude=False
sanitize_render_geometry(selected+interior)
closed.layer_collection.children['INTERIOR'].exclude=True;closed.layer_collection.children['ANCHORS'].exclude=True
bpy.context.view_layer.update()
# Ray test from each prospective disciple head to the camera. Use actual evaluated mesh
# triangles. Visibility audit for proposal only, no claim of runtime character binding.
def bvh(objects):
    vertices=[];faces=[]
    for o in objects:
        off=len(vertices);vertices.extend(tuple(o.matrix_world@v.co) for v in o.data.vertices)
        faces.extend(tuple(off+i for i in p.vertices) for p in o.data.polygons)
    return BVHTree.FromPolygons(vertices,faces,all_triangles=True)
closed_tree=bvh(selected)
open_objs=[o for o in selected if o.as_pointer() not in roof_ids|front_ids]+interior
open_tree=bvh(open_objs)
cam_dir=cam.matrix_world.to_quaternion()@Vector((0,0,1))
receipt_sockets=[]
for id,role,(x,y) in sockets:
    foot=Vector((FX+x,FY+y,Z+.05));head=foot+Vector((0,0,.95))
    def blocked(tree):return tree.ray_cast(head+cam_dir*30,-cam_dir,29.98)[0] is not None
    rec={'id':id,'visual_station':role,'world_source_xyz':list(foot),'local_to_hall_xyz':[x,y,Z+.05],'foot_px':screen(s,cam,foot,N),'head_px':screen(s,cam,head,N),'closed_head_occluded':blocked(closed_tree),'open_head_occluded':blocked(open_tree),'profession':'forging','status':'candidate visual anchor only'}
    receipt_sockets.append(rec)
print('SOCKET_VISIBILITY',json.dumps(receipt_sockets),flush=True)
# Render actual combined images with state-specific visibility/shadows.
for layer,name in [(closed,'forge_CLOSED.png'),(opened,'forge_OPEN.png')]:
    for v in s.view_layers:v.use=(v==layer)
    s.render.filepath=str(DEST/name)
    bpy.ops.render.render(write_still=True,layer=layer.name)
    assert (DEST/name).is_file()
    print('RENDER_COMPLETE',name,flush=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
receipt={'status':'SOURCE_ART_CANDIDATE_OWNER_REVIEW_REQUIRED','source_ci':261,'source_git_blobs':EXPECTED,'source_zone_meshes':source_count,'extracted_hall_meshes':len(selected),'source_geometry_sha256':source_digest,'source_hall_call':{'x':FX,'y':FY,'w':12,'d':7.6,'h':2.9,'upper':False},'source_hall_bounds':[list(source_lo),list(source_hi)],'scale':1,'projection':projection,'ground_anchor_px':origin,'render_size':[N,N],'blender':bpy.app.version_string,'collections':{k:len(v.objects) for k,v in cols.items()},'states':{'CLOSED':{'excluded':['INTERIOR','ANCHORS'],'image':'forge_CLOSED.png'},'OPEN':{'excluded':['ROOF','FRONT_OCCLUDER','ANCHORS'],'image':'forge_OPEN.png'}},'lighting':'CI261 sunlight, state-specific Cycles geometry shadows; no reused closed roof shadow sprite','camera':'CI261 25:13 axes and pixel density; translated to frame original selected hall','sockets':receipt_sockets,'hashes':{name:sha(DEST/name) for name in ('forge_CLOSED.png','forge_OPEN.png',blend.name)},'limits':['Only one original hall at one orientation; not entire compound pixel-identical comparison. Interior hidden in CLOSED to preserve exterior.','SHADOW collection reserved, no separately baked layer/shadow masks yet.','Sockets are proposed art anchors, not actual runtime disciples, verified job assignment, navigation, capacity or gameplay.','No runtime, Save, economy, character or VFX changes. No perspective masterplan render.']}
(DEST/'forge_receipt.json').write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8')
print('FORGE_LIVING_ART_COMPLETE',json.dumps(receipt),flush=True)
