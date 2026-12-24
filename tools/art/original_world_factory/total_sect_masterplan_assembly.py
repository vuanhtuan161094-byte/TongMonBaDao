"""TSM01: append exactly 13 approved scene masters as whole compounds.
Only new common terrain, connecting roads, plaza and planting are authored.
Immutable input binaries are checksum-pinned; no Godot changes."""
import bpy, math, sys, json, hashlib, random, io
from pathlib import Path
from mathutils import Vector
from array import array
masters,source_root,capture_dir,out,deps=sys.argv[sys.argv.index('--')+1:]
masters,source_root,capture_dir,out,deps=map(Path,(masters,source_root,capture_dir,out,deps))
sys.path.insert(0,str(deps))
from PIL import Image,ImageDraw,ImageOps,ImageEnhance
out.mkdir(parents=True,exist_ok=True)
plan=json.loads(Path(__file__).with_name('total_sect_masterplan_tsm01.json').read_text())
sites=plan['sites']; W,H=plan['extent']; assert len(sites)==13
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
# Start with a clean assembly scene. All original scene dependencies stay
# untouched; filter only lights/cameras and render-hidden objects when wrapping.
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene;scene.name='TSM01_TOTAL_SECT'
root=scene.collection
compound=bpy.data.collections.new('TSM01_LOCKED_COMPOUND_INSTANCES');root.children.link(compound)
land=bpy.data.collections.new('TSM01_COMMON_LANDSCAPE');root.children.link(land)
roads_col=bpy.data.collections.new('TSM01_COMMON_ROADS_AND_PLAZA');root.children.link(roads_col)
bounds=[];input_receipts=[]
def intersects(a,b):
    return min(a[1],b[1])>max(a[0],b[0])+1e-5 and min(a[3],b[3])>max(a[2],b[2])+1e-5
for site in sites:
    k=site['key'];folder=masters/k
    receipt=json.loads((folder/'receipt.json').read_text())
    candidates=list(folder.glob('*.blend'));assert len(candidates)==1,(k,candidates)
    file=candidates[0]
    assert sha(file)==site['sha256']==receipt['master_sha256'],k
    assert list(receipt['site'])==[site['w'],site['h']],k
    if k!='alchemy_hall':assert receipt['key']==k,k
    else:assert receipt['revision']=='R11_GAME_SCALE_COMPOSITION'
    with bpy.data.libraries.load(str(file),link=False) as (a,b):
        expected=[n for n in a.scenes if (n=='DAN_VIEN_R11_GAME_SCALE_COMPOSITION' if k=='alchemy_hall' else n.endswith('_'+k))]
        assert len(expected)==1,(k,a.scenes)
        b.scenes=expected
    imported=b.scenes[0];assert imported
    visible=set()
    def visit(layer):
        if layer.exclude or layer.collection.hide_render:return
        for o in layer.collection.objects:
            if o and not o.hide_render and o.type not in ('LIGHT','CAMERA'):visible.add(o)
        for child in layer.children:visit(child)
    visit(imported.view_layers[0].layer_collection)
    assert visible,k
    wrapper=bpy.data.collections.new('LOCKED_'+k)
    wrapper.instance_offset=(0,0,0)
    for o in visible:wrapper.objects.link(o)
    obj=bpy.data.objects.new('SITE_'+k,None);compound.objects.link(obj)
    obj.instance_type='COLLECTION';obj.instance_collection=wrapper
    obj.location=(site['x'],site['y'],site['z'])
    obj['input_sha256']=site['sha256'];obj['source_artifact_id']=str(site['artifact_id'])  # External GitHub identifier; Blender IDProperty integer width is limited
    box=(site['x']-site['w']/2,site['x']+site['w']/2,site['y']-site['h']/2,site['y']+site['h']/2)
    assert all(not intersects(box,b) for b in bounds),k
    assert box[0]>=-W/2 and box[1]<=W/2 and box[2]>=-H/2 and box[3]<=H/2,k
    bounds.append(box)
    input_receipts.append(dict(site,source_scene=imported.name,visible_objects=len(visible),actual_sha256=sha(file),bounds=box))
    print('TSM01_EXACT_MASTER',k,len(visible),flush=True)
    # Do not keep the imported scene as a separate scene in the delivered file.
    # Wrapper already owns all visible scene objects; their instance collections
    # and other dependencies remain referenced normally.
    bpy.data.scenes.remove(imported)
assert len(compound.objects)==13
# Source-only additional landscaping, reuse exact library checksums.
index=next(source_root.rglob('archive-index.json'))
catalog={};manifests={}
for p in index.parent.glob('*.json'):
    m=json.loads(p.read_text())
    if isinstance(m,dict) and 'assets' in m and 'source_id' in m:
        sid=m['source_id'];manifests[sid]=m
        for a in m['assets']:catalog[a['collection']]=dict(a,source_id=sid)
assert len(manifests)==26 and len(catalog)==2058
files={p.name:p for p in source_root.rglob('*.blend')}
loaded={};verified=set()
def source(sid,name):
    key=sid+'__'+name;a=catalog[key]
    if key not in loaded:
        file=files[sid+'.blend']
        if sid not in verified:
            assert sha(file)==manifests[sid]['library_sha256'],sid
            verified.add(sid)
        with bpy.data.libraries.load(str(file),link=False) as (f,t):
            assert key in f.collections,key;t.collections=[key]
        loaded[key]=t.collections[0]
    return loaded[key],a
E=lambda n,name:source('EM_GLB_EM%02d'%n,name)
G=lambda n,name:source('GV_EDITABLE_GV%02d'%n,name)
B=lambda name:source('GOLDEN_A_GOLDEN_A',name)
# Four horizontal terraces. Full site footprints remain on their corresponding
# flat level. Only common lanes slope, never alter source geometry.
def level(y):
    for start,end,a,b in [(-91,-71,0,.6),(-15,2,.6,1.6),(70,86,1.6,2.8)]:
        if y<start:return a
        if y<=end:return a+(b-a)*(y-start)/(end-start)
    return 2.8
def terrain_z(x,y):
    z=level(y)-.23
    # Low rounded outer banks, outside all site and road footprints.
    edge=max(0,abs(x)-161,abs(y)-158)
    return z+min(3.1,(edge/16)**2*2.4)*(0.8+.2*math.sin(x*.11+y*.07))
def geom(name,vertices,faces,material,col=land):
    m=bpy.data.meshes.new(name);m.from_pydata(vertices,[],faces);m.update()
    o=bpy.data.objects.new(name,m);col.objects.link(o);m.materials.append(material);return o
def image_material(name,path,repeat=True):
    m=bpy.data.materials.new(name);m.use_nodes=True
    n=m.node_tree.nodes;p=n.get('Principled BSDF');p.inputs['Roughness'].default_value=.86
    t=n.new('ShaderNodeTexImage');t.image=bpy.data.images.load(str(path),check_existing=False);t.image.pack()
    t.extension='REPEAT' if repeat else 'EXTEND'
    m.node_tree.links.new(t.outputs['Color'],p.inputs['Base Color']);return m
def uv(o,fn):
    u=o.data.uv_layers.new(name='TSM01_UV')
    for loop in o.data.loops:
        x,y,z=o.data.vertices[loop.vertex_index].co;u.data[loop.index].uv=fn(x,y)
# Genuine EM02 source ground texture, crop a vegetated section without baked
# crossroads, mirror it into a continuous repeat tile.
gc,ga=E(2,'Source dry ground — static color bake')
images=[]
for ob in gc.all_objects:
    if ob and ob.type=='MESH':
        for ma in ob.data.materials:
            if ma and ma.use_nodes:
                for n in ma.node_tree.nodes:
                    if n.type=='TEX_IMAGE' and n.image and n.image.size[0]>32 and n.image.size[1]>32 and n.image.colorspace_settings.name!='Non-Color':images.append(n.image)
assert images,'EM02 source color texture not found'
im=max(images,key=lambda i:i.size[0]*i.size[1])
if im.packed_file:
    ground=Image.open(io.BytesIO(bytes(im.packed_file.data))).convert('RGB')
else:
    # Decode the actual Blender image data if the source is stored as pixels.
    pix=array('f',[0.0])*(len(im.pixels));im.pixels.foreach_get(pix)
    ground=Image.frombytes('RGBA',tuple(im.size),bytes(max(0,min(255,round(v*255))) for v in pix)).transpose(Image.Transpose.FLIP_TOP_BOTTOM).convert('RGB')
gw,gh=ground.size;side=min(gw,gh)//4
assert side>=32
best=None
for ix in range(7):
    for iy in range(7):
        x=round((gw-side)*ix/6);y=round((gh-side)*iy/6)
        crop=ground.crop((x,y,x+side,y+side))
        small=crop.resize((32,32))
        score=sum((g-r)*.65+(g-b)*.5 for r,g,b in small.getdata())
        if best is None or score>best[0]:best=(score,crop,(x,y,side,side))
g=best[1].resize((512,512),Image.Resampling.LANCZOS)
tile=Image.new('RGB',(1024,1024))
for iy in range(2):
    for ix in range(2):
        t=ImageOps.mirror(g) if ix else g
        if iy:t=ImageOps.flip(t)
        tile.paste(t,(ix*512,iy*512))
ground_path=out/'EM02_COMMON_GROUND_TILE.png';tile.save(ground_path)
# EM01 actual capture from R11 (not a generated substitute).
r11=json.loads((masters/'alchemy_hall'/'receipt.json').read_text())
capture=capture_dir/'EM01_ACTUAL_TOP_CAPTURE.png'
assert sha(capture)==r11['source_capture_sha256']
x,y,w,h=r11['source_capture_crop']
stone=Image.open(capture).convert('RGB').crop((x,y,x+w,y+h))
stone=Image.blend(ImageEnhance.Color(stone).enhance(.8),Image.new('RGB',stone.size,(149,142,125)),.10)
st=stone.resize((512,512),Image.Resampling.LANCZOS)
tile=Image.new('RGB',(1024,1024))
for iy in range(2):
    for ix in range(2):
        t=ImageOps.mirror(st) if ix else st
        if iy:t=ImageOps.flip(t)
        tile.paste(t,(ix*512,iy*512))
road_path=out/'FL02_COMMON_ROAD_TILE.png';tile.save(road_path)
groundmat=image_material('TSM01 genuine EM02 common ground',ground_path)
roadmat=image_material('TSM01 genuine EM01 FL02 stone',road_path)
xs=sorted(set([float(x) for x in range(-180,181,3)]+[-161,161]))
ys=sorted(set([float(y) for y in range(-170,171,2)]+[-91,-71,-15,2,70,86,-158,158]))
v=[(x,y,terrain_z(x,y)) for y in ys for x in xs]
f=[(j*len(xs)+i,j*len(xs)+i+1,(j+1)*len(xs)+i+1,(j+1)*len(xs)+i) for j in range(len(ys)-1) for i in range(len(xs)-1)]
groundobj=geom('continuous terraced common terrain',v,f,groundmat)
uv(groundobj,lambda x,y:(x/24,y/24))
for p in groundobj.data.polygons:p.use_smooth=True
# Road union, no duplicate coplanar surfaces. Preserve all compound footprints.
rects=[]
def rect(name,x0,x1,y0,y1):
    assert x1>x0 and y1>y0,name
    r=(x0,x1,y0,y1)
    assert all(not intersects(r,b) for b in bounds),(name,r)
    rects.append(dict(name=name,bounds=r))
rect('south arrival avenue',-6,6,-170,-147)
rect('southern cross road',-153,153,-162,-154)
rect('west longitudinal service road',-87.5,-79.5,-158,154)
rect('east longitudinal service road',79.5,87.5,-158,154)
rect('lower transverse road',-152,152,-85.5,-77.5)
rect('middle transverse road',-152,152,-12,-4)
rect('upper transverse road',-152,152,74,82)
rect('north perimeter promenade',-155,155,150,157)
rect('main axis between gate and hall',-6,6,-93,2)
rect('rear hall approach',-5,5,70,150)
for site in sites:
    if site['key'] in ('gate','main_hall'):continue
    low=site['y']-site['h']/2
    start=-154 if site['y']==-120 else -77.5 if site['y']==-44 else -4 if site['y']==36 else 82
    rect('entrance '+site['key'],site['x']-4,site['x']+4,start,low)
# Central grand plaza, no overlap with guidance or adjacent road boundaries.
plaza=(-16,16,-67,-23)
assert all(not intersects(plaza,b) for b in bounds)
# Garden connections on the east of the central arrival zone.
rect('east garden approach',16,75,-51,-45)
rect('east garden north walk',44,50,-45,-19)
rect('east garden south walk',44,50,-69,-51)
rect('east garden upper connector',44,83.5,-19,-15)
rect('east garden lower connector',44,83.5,-73,-69)
# Include slope breakpoints and subdivide road cells along ramp directions.
rb=[r['bounds'] for r in rects]
xx=sorted({t for r in rb for t in r[:2]})
yy=sorted({t for r in rb for t in r[2:]}|{-91,-71,-15,2,70,86,-158,158})
vertices=[];faces=[]
for a,b in zip(xx,xx[1:]):
    for c,d in zip(yy,yy[1:]):
        if any(l<=(a+b)/2<=r and lo<=(c+d)/2<=hi for l,r,lo,hi in rb):
            n=len(vertices);vertices.extend((x,y,terrain_z(x,y)+.25) for x,y in ((a,c),(b,c),(b,d),(a,d)));faces.append((n,n+1,n+2,n+3))
road=geom('single connected FL02 road mesh',vertices,faces,roadmat,roads_col);uv(road,lambda x,y:(x/12,y/12))
# Broad inlaid ceremonial court drawn over real stone capture, no micro geometry.
atlas=Image.new('RGB',(1024,1408))
for iy,y in enumerate(range(0,1408,256)):
    for ix,x in enumerate(range(0,1024,256)):
        t=stone.resize((256,256),Image.Resampling.LANCZOS)
        if ix%2:t=ImageOps.mirror(t)
        if iy%2:t=ImageOps.flip(t)
        atlas.paste(t,(x,y))
ov=Image.new('RGBA',atlas.size);d=ImageDraw.Draw(ov)
dark=(39,66,55,220);gold=(184,151,82,235);jade=(53,101,83,145)
for off,c,lw in [(24,dark,12),(49,gold,8),(72,dark,6)]:
    d.rectangle((off,off,1024-off,1408-off),outline=c,width=lw)
cx,cy=512,704
for r,c,lw in [(385,dark,20),(351,gold,10),(321,dark,12),(130,gold,9)]:
    d.ellipse((cx-r,cy-r,cx+r,cy+r),outline=c,width=lw)
for i in range(8):
    a=i*math.tau/8
    pts=[(cx+130*math.cos(a),cy+130*math.sin(a)),(cx+235*math.cos(a-.19),cy+235*math.sin(a-.19)),(cx+310*math.cos(a),cy+310*math.sin(a)),(cx+235*math.cos(a+.19),cy+235*math.sin(a+.19))]
    d.polygon(pts,fill=jade,outline=gold)
plaza_path=out/'FL02_GRAND_PLAZA_ARTWORK.png';Image.alpha_composite(atlas.convert('RGBA'),ov).convert('RGB').save(plaza_path)
pm=image_material('TSM01 ceremonial stone inlay',plaza_path,False)
pl=geom('grand central plaza',[(x,y,.65) for x,y in ((-16,-67),(16,-67),(16,-23),(-16,-23))],[(0,1,2,3)],pm,roads_col)
uv(pl,lambda x,y:((x+16)/32,(y+67)/44))
# Common landscape only: real tree/garden/rock collections, outside all compounds.
rng=random.Random(20261224);plant_records=[]
def plant(asset,name,x,y,width,rot=0):
    c,a=asset;dx,dy,dz=a['size'];s=width/max(dx,dy)
    radius=width*.51
    if any(intersects((x-radius,x+radius,y-radius,y+radius),b) for b in bounds):return False
    if any(intersects((x-radius,x+radius,y-radius,y+radius),b) for b in rb+[plaza]):return False
    ob=bpy.data.objects.new(name,None);land.objects.link(ob);ob.instance_type='COLLECTION';ob.instance_collection=c
    ob.location=(x,y,terrain_z(x,y)+.02);ob.scale=(s,)*3;ob.rotation_euler.z=math.radians(rot)
    plant_records.append({'name':name,'source':a['collection'],'xy':[x,y],'scale':s})
    return True
oak=E(3,'Oak');maple=E(3,'Maple');blossom=E(3,'Blossom');bamboo=B('AG03_BAMBOO_FULL');garden=E(4,'Garden');rock=G(4,'Reused rock_moss_set_01')
# Tall perimeter groves create a continuous mountain-sect silhouette.
for side in (-1,1):
    for i,y in enumerate(range(-143,148,13)):
        plant(oak if i%4 else maple,'outer mature tree',side*(169+rng.uniform(-1.6,1.6)),y,11.5,rng.randrange(360))
        if i%2==0:plant(rock,'outer natural rock',side*175,y+5,6.0,rng.randrange(360))
    for i,x in enumerate(range(-150,151,16)):
        plant(oak if i%3 else blossom,'north and south border grove',x,side*164,9.5,rng.randrange(360))
# Distinct east arrival garden, not another square building plot.
for x,y,w in [(27,-61,11),(32,-31,12),(64,-61,13),(65,-31,11),(57,-58,9),(35,-57,8),(61,-23,8),(24,-35,9)]:
    plant(oak if int(x)%2 else blossom,'arrival garden canopy',x,y,w,rng.randrange(360))
for x,y in [(28,-24),(70,-57),(28,-60),(65,-24),(37,-33),(57,-35),(56,-62)]:
    plant(garden,'source landscaped garden',x,y,8.0,rng.randrange(360))
for x,y in [(28,-72),(65,-72),(72,-37),(24,-21),(17,-105),(-17,-105),(62,-130),(-62,-130),(-62,-102),(62,-102),(52,2),(-52,2),(-52,65),(52,65),(-76,92),(77,94)]:
    plant(bamboo,'bamboo transition',x,y,5.8,rng.randrange(360))
# Fill spacious inner arrival shoulders and the north central approach.
for x,y,w in [(-57,-132,12),(-57,-111,11),(57,-131,12),(57,-110,11),(-60,20,12),(60,20,12),(-60,50,11),(60,50,11),(-58,-7,7),(58,-7,7),(0,163,8)]:
    plant(blossom if y<0 else oak,'inner ceremonial grove',x,y,w,rng.randrange(360))
for x,y in [(-64,-145),(64,-145),(-47,-99),(47,-99),(-56,14),(56,14),(-55,63),(55,63)]:
    plant(garden,'transition planting',x,y,8.0,rng.randrange(360))
# Unified lighting/cameras: do not inherit 13 different scene lights.
world=bpy.data.worlds.new('TSM01 unified sky');world.use_nodes=True;scene.world=world
bg=world.node_tree.nodes.get('Background');bg.inputs[0].default_value=(.62,.69,.76,1);bg.inputs[1].default_value=.62
sun=bpy.data.lights.new('TSM01 broad daylight','SUN');sun.energy=2.7;sun.angle=math.radians(8)
so=bpy.data.objects.new('TSM01 broad daylight',sun);root.objects.link(so);so.rotation_euler=(math.radians(28),math.radians(-32),math.radians(-24))
scene.render.engine='CYCLES';scene.cycles.samples=24;scene.cycles.use_denoising=True
scene.render.resolution_x=1280;scene.render.resolution_y=720;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.render.film_transparent=False
scene.view_settings.view_transform='AgX';scene.view_settings.exposure=.05
el=math.asin(13/25);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
def camera(name,target,scale,top=False):
    d=bpy.data.cameras.new(name);d.type='ORTHO';d.ortho_scale=scale;d.clip_end=1800
    o=bpy.data.objects.new(name,d);root.objects.link(o)
    t=Vector(target);o.location=t+(Vector((0,0,1)) if top else direction)*850
    o.rotation_euler=(t-o.location).to_track_quat('-Z','Y').to_euler();return o
views=[('01_TOTAL_OVERVIEW',camera('whole sect game projection',(0,0,7),585)),
       ('02_TOTAL_MASTERPLAN',camera('north-up site plan',(0,0,0),640,True)),
       ('03_CENTRAL_AXIS',camera('central axis',(0,-46,5),280)),
       ('04_WEST_PRODUCTION',camera('west production',(-105,20,5),240)),
       ('05_EAST_PRODUCTION',camera('east production',(105,24,6),240)),
       ('06_NORTH_TRAINING',camera('north training',(0,105,6),190))]
scene.camera=views[0][1];bpy.context.window.scene=scene
# Save only the assembly scene and its actual dependencies. No changes to the
# original input files. Source textures and new artwork are packed.
bpy.ops.file.pack_all()
master=out/'TSM01_TOTAL_SECT_MASTER.blend'
bpy.data.libraries.write(str(master),{scene},fake_user=True,compress=True)
rec={'revision':plan['revision'],'status':'CANDIDATE_NOT_BEAUTY_LOCKED','lock':plan['lock'],'extent':plan['extent'],'sites':input_receipts,'road_regions':rects,'road_quads':len(faces),'plaza_bounds':plaza,'terrain_levels':[0,.6,1.6,2.8],'common_planting':plant_records,'verified_landscape_libraries':sorted(verified),'ground_source_image':im.name,'ground_source_crop':best[2],'ground_artwork_sha256':sha(ground_path),'road_artwork_sha256':sha(road_path),'plaza_artwork_sha256':sha(plaza_path),'master_sha256':sha(master),'images':{},'note':'Offline assembly; original compounds immutable. Footprint nonoverlap checked at planned bounds, no Godot collision or runtime acceptance.'}
def write():(out/'receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
write()
for n,c in views:
    scene.camera=c;scene.render.filepath=str(out/(n+'.png'))
    bpy.ops.render.render(scene=scene.name,write_still=True)
    rec['images'][n+'.png']=sha(out/(n+'.png'));write()
assert all(sha(next((masters/s['key']).glob('*.blend')))==s['sha256'] for s in sites)
print('TSM01_REAL_RENDER',len(input_receipts),len(rec['images']),len(plant_records),flush=True)
