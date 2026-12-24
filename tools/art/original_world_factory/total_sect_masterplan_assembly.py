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
# TSM02 is a derivative of TSM01 only. Keep the original plan JSON and all
# thirteen binary masters untouched; alter their world placement Z only.
plan['revision']='TSM03_GRAND_MOUNTAIN_SECT'
plan['parent_run']=51565359010
height_map={0:0,.6:2.8,1.6:6.8,2.8:11.5}
sites=[dict(v,z=height_map[v['z']]) for v in plan['sites']]
W,H=plan['extent']; assert len(sites)==13
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
# Start with a clean assembly scene. All original scene dependencies stay
# untouched; filter only lights/cameras and render-hidden objects when wrapping.
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene;scene.name='TSM03_TOTAL_SECT'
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
    for start,end,a,b in [(-91,-71,0,2.8),(-15,2,2.8,6.8),(70,86,6.8,11.5)]:
        if y<start:return a
        if y<=end:return a+(b-a)*(y-start)/(end-start)
    return 11.5
# Keep the 360x340 functional core. Extend scenery to 460x440.
# High north/west ridges and lower eastern foothills protect game-camera readability.
def river_center(x):return -190+4.5*math.sin(x*.025)+2.2*math.sin(x*.061+1.3)
def river_halfwidth(x):return 9.2+1.5*math.sin(x*.037+.8)
def smooth(t):
    t=max(0.,min(1.,t));return t*t*(3-2*t)
peaks=[(-204,-105,19,27,46),(-206,-31,29,28,45),(-205,48,38,27,45),(-195,121,43,28,37),(-150,190,47,40,30),(-65,200,57,39,28),(22,200,46,39,31),(108,195,54,40,30),(192,155,39,27,37),(210,66,23,25,43),(208,-30,15,25,44)]
def terrain_z(x,y):
    base=level(y)-.23
    if y<-170:
        d=abs(y-river_center(x));hw=river_halfwidth(x)
        return -.23-4.6*(1-smooth((d-hw+3)/7))
    fade=max(smooth((abs(x)-176)/18),smooth((y-158)/24))
    if fade<=0:return base
    high=max(h*math.exp(-((x-cx)/rx)**2-((y-cy)/ry)**2) for cx,cy,h,rx,ry in peaks)
    noise=1+.10*math.sin(x*.16+y*.07)+.07*math.sin(y*.29-x*.08)+.035*math.cos(x*.43+y*.32)
    return base+fade*high*noise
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
roadmat=image_material('TSM02 axial EM01 FL02 stone',road_path)
service_mat=image_material('TSM02 weathered side road',road_path)
nt=service_mat.node_tree; tex=next(n for n in nt.nodes if n.type=='TEX_IMAGE')
tone=nt.nodes.new('ShaderNodeMixRGB');tone.blend_type='MULTIPLY';tone.inputs[0].default_value=.42;tone.inputs[2].default_value=(.55,.48,.37,1)
nt.links.new(tex.outputs['Color'],tone.inputs[1]);nt.links.new(tone.outputs[0],nt.nodes.get('Principled BSDF').inputs['Base Color'])
xs=sorted(set([float(x) for x in range(-230,231,2)]+[-180,-176,176,180]))
ys=sorted(set([float(y) for y in range(-220,221,2)]+[-170,-91,-71,-15,2,70,86,158,170]))
v=[(x,y,terrain_z(x,y)) for y in ys for x in xs]
f=[(j*len(xs)+i,j*len(xs)+i+1,(j+1)*len(xs)+i+1,(j+1)*len(xs)+i) for j in range(len(ys)-1) for i in range(len(xs)-1)]
groundobj=geom('continuous terraced common terrain',v,f,groundmat)
uv(groundobj,lambda x,y:(x/24,y/24))
for p in groundobj.data.polygons:p.use_smooth=True
# Exact source rock material (copy only) on the mountain's exposed slopes.
rock_col,rock_info=G(4,'Reused rock_moss_set_01.003')
rock_material=next(ma for ob in rock_col.all_objects if ob.type=='MESH' for ma in ob.data.materials if ma and ma.use_nodes and any(n.type=='TEX_IMAGE' and n.image for n in ma.node_tree.nodes))
cliffmat=rock_material.copy();cliffmat.name='TSM03 source rock slope material'
nt=cliffmat.node_tree
tc=nt.nodes.new('ShaderNodeTexCoord');vs=nt.nodes.new('ShaderNodeVectorMath');vs.operation='SCALE';vs.inputs[3].default_value=.12
nt.links.new(tc.outputs['Object'],vs.inputs[0])
for node in list(nt.nodes):
    if node.type=='TEX_IMAGE' and node.image:
        node.projection='BOX';node.projection_blend=.24;node.extension='REPEAT'
        nt.links.new(vs.outputs[0],node.inputs['Vector'])
groundobj.data.materials.append(cliffmat)
for poly in groundobj.data.polygons:
    c=poly.center
    if (abs(c.x)>181 or c.y>162) and (poly.normal.z<.80 or c.z>level(c.y)+26):poly.material_index=1
# Actual Golden B water material on the new lowered, meandering channel.
wc,wa=source('GOLDEN_B_GOLDEN_B','GOLDEN B shallow curved river')
wm0=next(ma for ob in wc.all_objects if ob.type=='MESH' for ma in ob.data.materials if ma and ma.use_nodes)
watermat=wm0.copy();watermat.name='TSM03 Golden B river material'
wp=next((n for n in watermat.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
if wp:
    wp.inputs['Base Color'].default_value=(.035,.23,.19,1);wp.inputs['Roughness'].default_value=.27
rv=[];rf=[]
for x in range(-230,231,2):
    yy=river_center(x);hw=river_halfwidth(x)+1.1
    rv.extend([(x,yy-hw,-1.95),(x,yy+hw,-1.95)])
for i in range(len(rv)//2-1):rf.append((2*i,2*i+2,2*i+3,2*i+1))
river=geom('Golden B material meandering river',rv,rf,watermat)
uv(river,lambda x,y:(x/32,y/32))

# Road union, no duplicate coplanar surfaces. Preserve all compound footprints.
rects=[]
def rect(name,x0,x1,y0,y1):
    assert x1>x0 and y1>y0,name
    r=(x0,x1,y0,y1)
    assert all(not intersects(r,b) for b in bounds),(name,r)
    rects.append(dict(name=name,bounds=r))
rect('south arrival avenue',-8,8,-170,-147)
rect('south approach landing',-8,8,-220,-208)
rect('southern cross road',-153,153,-161,-155)
rect('west longitudinal service road',-86.5,-80.5,-158,154)
rect('east longitudinal service road',80.5,86.5,-158,154)
rect('lower transverse road',-152,152,-84.5,-78.5)
rect('middle transverse road',-152,152,-11,-5)
rect('upper transverse road',-152,152,75,81)
rect('north perimeter promenade',-155,155,151,155)
rect('main axis between gate and hall',-8,8,-93,2)
rect('rear hall approach',-5,5,70,150)
for site in sites:
    if site['key'] in ('gate','main_hall'):continue
    low=site['y']-site['h']/2
    start=-154 if site['y']==-120 else -77.5 if site['y']==-44 else -4 if site['y']==36 else 82
    rect('entrance '+site['key'],site['x']-3,site['x']+3,start,low)
# Central grand plaza, no overlap with guidance or adjacent road boundaries.
plaza=(-18,18,-70,-16)
assert all(not intersects(plaza,b) for b in bounds)
# The garden is a curved pedestrian link, not a rectangular road grid.
curve_controls=[(18,-45),(26,-46),(35,-52),(44,-53),(55,-46),(65,-37),(74,-39),(80.5,-45)]
def catmull(points):
    pts=[]
    for i in range(len(points)-1):
        p0=Vector(points[max(0,i-1)]);p1=Vector(points[i]);p2=Vector(points[i+1]);p3=Vector(points[min(len(points)-1,i+2)])
        for j in range(8):
            t=j/8
            pts.append(.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t*t+(-p0+3*p1-3*p2+p3)*t*t*t))
    pts.append(Vector(points[-1]));return pts
curve_points=catmull(curve_controls)
garden_clearances=[(min(a.x,b.x)-2.8,max(a.x,b.x)+2.8,min(a.y,b.y)-2.8,max(a.y,b.y)+2.8) for a,b in zip(curve_points,curve_points[1:])]
assert all(not intersects(r,b) for r in garden_clearances for b in bounds)
# Include slope breakpoints and subdivide road cells along ramp directions.
rb=[r['bounds'] for r in rects]
xx=sorted({t for r in rb for t in r[:2]})
yy=sorted({t for r in rb for t in r[2:]}|{-91,-71,-15,2,70,86,-158,158})
vertices=[];faces=[]
for a,b in zip(xx,xx[1:]):
    for c,d in zip(yy,yy[1:]):
        if any(l<=(a+b)/2<=r and lo<=(c+d)/2<=hi for l,r,lo,hi in rb):
            n=len(vertices);vertices.extend((x,y,terrain_z(x,y)+.25) for x,y in ((a,c),(b,c),(b,d),(a,d)));faces.append((n,n+1,n+2,n+3))
road=geom('hierarchical connected FL02 road mesh',vertices,faces,roadmat,roads_col);uv(road,lambda x,y:(x/12,y/12))
road.data.materials.append(service_mat)
for poly in road.data.polygons:
    mx=sum(road.data.vertices[i].co.x for i in poly.vertices)/len(poly.vertices)
    my=sum(road.data.vertices[i].co.y for i in poly.vertices)/len(poly.vertices)
    primary=abs(mx)<=8.01 and (my<-147 or -93<=my<=2)
    poly.material_index=0 if primary else 1
# Continuous curved ribbon; slight height difference avoids z-fighting
# at the two small intersections with the plaza and service road.
cv=[];cf=[]
for i,p in enumerate(curve_points):
    t=curve_points[min(i+1,len(curve_points)-1)]-curve_points[max(0,i-1)]
    t.normalize();n=Vector((-t.y,t.x))*2.2
    for q in (p-n,p+n):
        cv.append((q.x,q.y,terrain_z(q.x,q.y)+.27))
for i in range(len(curve_points)-1):cf.append((2*i,2*i+2,2*i+3,2*i+1))
garden_path=geom('curved garden pedestrian path',cv,cf,service_mat,roads_col)
uv(garden_path,lambda x,y:(x/12,y/12))
# Readable broad ceremonial stair surfaces follow the existing ramp. These
# are assembly-only: no object inside a locked master is edited.
def broad_stairs(y0,y1,n,width):
    vs=[];fs=[]
    for i in range(n):
        a=y0+(y1-y0)*i/n;b=y0+(y1-y0)*(i+1)/n
        z=level(b)+.065;prev=level(a)+.065
        j=len(vs);vs.extend([(-width/2,a,prev),(width/2,a,prev),(-width/2,a,z),(width/2,a,z),(-width/2,b,z),(width/2,b,z)])
        fs.extend([(j,j+1,j+3,j+2),(j+2,j+3,j+5,j+4)])
    o=geom('ceremonial ascending stone stairs',vs,fs,roadmat,roads_col);uv(o,lambda x,y:(x/12,y/12))
broad_stairs(-91,-71,7,12.8)
broad_stairs(-15,2,10,12.8)
# Broad inlaid ceremonial court drawn over real stone capture, no micro geometry.
atlas=Image.new('RGB',(1024,1536))
for iy,y in enumerate(range(0,1536,256)):
    for ix,x in enumerate(range(0,1024,256)):
        t=stone.resize((256,256),Image.Resampling.LANCZOS)
        if ix%2:t=ImageOps.mirror(t)
        if iy%2:t=ImageOps.flip(t)
        atlas.paste(t,(x,y))
ov=Image.new('RGBA',atlas.size);d=ImageDraw.Draw(ov)
dark=(39,66,55,220);gold=(184,151,82,235);jade=(53,101,83,145)
for off,c,lw in [(24,dark,12),(49,gold,8),(72,dark,6)]:
    d.rectangle((off,off,1024-off,1536-off),outline=c,width=lw)
cx,cy=512,768
for r,c,lw in [(385,dark,20),(351,gold,10),(321,dark,12),(130,gold,9)]:
    d.ellipse((cx-r,cy-r,cx+r,cy+r),outline=c,width=lw)
for i in range(8):
    a=i*math.tau/8
    pts=[(cx+130*math.cos(a),cy+130*math.sin(a)),(cx+235*math.cos(a-.19),cy+235*math.sin(a-.19)),(cx+310*math.cos(a),cy+310*math.sin(a)),(cx+235*math.cos(a+.19),cy+235*math.sin(a+.19))]
    d.polygon(pts,fill=jade,outline=gold)
plaza_path=out/'FL02_GRAND_PLAZA_ARTWORK.png';Image.alpha_composite(atlas.convert('RGBA'),ov).convert('RGB').save(plaza_path)
pm=image_material('TSM01 ceremonial stone inlay',plaza_path,False)
pl=geom('grand central plaza',[(x,y,level(y)+.075) for x,y in ((-18,-70),(18,-70),(18,-16),(-18,-16))],[(0,1,2,3)],pm,roads_col)
uv(pl,lambda x,y:((x+18)/36,(y+70)/54))
# New common stone bridge. Real opening below the arch and continuous
# top walking surface from the exterior landing to the gate approach.
def bridge_surface(y):
    t=(y+208)/38
    return .035+3.5*math.sin(math.pi*max(0,min(1,t)))
bv=[];bf=[]
for y in range(-208,-169):
    z=bridge_surface(y)
    underside=-2.7+4.9*math.sin(math.pi*(y+208)/38)
    bv.extend([(-8,y,z),(8,y,z),(-8,y,underside),(8,y,underside)])
for i in range(38):
    j=4*i;k=j+4
    bf.extend([(j,j+1,k+1,k),(j+2,k+2,k+3,j+3),(j,k,k+2,j+2),(j+1,j+3,k+3,k+1)])
bf.extend([(0,2,3,1),(152,153,155,154)])
bridge=geom('grand open arch stone bridge',bv,bf,roadmat,roads_col);uv(bridge,lambda x,y:(x/12,y/12))
for side in (-1,1):
    v=[];f=[]
    for y in range(-208,-169):
        z=bridge_surface(y)
        v.extend([(side*7.65-.35,y,z+.1),(side*7.65+.35,y,z+.1),(side*7.65-.35,y,z+1.35),(side*7.65+.35,y,z+1.35)])
    for i in range(38):
        j=4*i;k=j+4;f.extend([(j,k,k+2,j+2),(j+1,j+3,k+3,k+1),(j+2,k+2,k+3,j+3)])
    rail=geom('bridge stone parapet',v,f,roadmat,roads_col);uv(rail,lambda x,y:(x/6,y/6))
post,post_meta=source('JX3D_SECT_GOLDEN_R12','bridge post')
for side in (-1,1):
    for y in range(-207,-170,5):
        o=bpy.data.objects.new('JX3D source bridge post',None);roads_col.objects.link(o)
        o.instance_type='COLLECTION';o.instance_collection=post
        scale=1.65/post_meta['size'][2];o.scale=(scale,)*3
        o.location=(side*7.65,y,bridge_surface(y))
# A common approach, not decorative bridges inside locked sites.

# Common landscape only: real tree/garden/rock collections, outside all compounds.
rng=random.Random(20261224);plant_records=[]
def plant(asset,name,x,y,width,rot=0):
    c,a=asset;dx,dy,dz=a['size'];s=width/max(dx,dy)
    radius=width*.51
    if any(intersects((x-radius,x+radius,y-radius,y+radius),b) for b in bounds):return False
    if any(intersects((x-radius,x+radius,y-radius,y+radius),b) for b in rb+[plaza]+garden_clearances):return False
    if abs(x)+radius>W/2 or abs(y)+radius>H/2:return False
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
# Fill the broad negative space in TSM01 with clustered groves, rather
# than a uniform tree grid. Keep clear circulation and all 13 footprints.
cluster_centers=[(-57,-136),(-57,-108),(57,-137),(57,-108),(-56,19),(-56,52),(57,17),(57,52),
                 (30,-64),(65,-62),(32,-25),(62,-24),(-15,154),(18,153)]
for idx,(cx,cy) in enumerate(cluster_centers):
    for j in range(18):
        angle=rng.uniform(0,math.tau);r=rng.uniform(2,18)
        x=cx+r*math.cos(angle);y=cy+r*math.sin(angle)
        if any(math.hypot(x-q['xy'][0],y-q['xy'][1])<5.8 for q in plant_records if 'tree' in q['name'] or 'canopy' in q['name'] or 'grove' in q['name']):continue
        if plant(blossom if (idx+j)%6==0 else oak if j%3 else maple,'cluster mature canopy',x,y,rng.uniform(9,14),rng.randrange(360)):
            dx=rng.uniform(-3,3);dy=rng.uniform(-3,3)
            plant(garden if j%2 else bamboo,'cluster understory',x+dx,y+dy,rng.uniform(4,6),rng.randrange(360))
# Natural edge bands: irregular clustered rocks and canopy break the
# rectangular model silhouette while preserving the boundary of the site.
for side in (-1,1):
    for y in range(-140,146,17):
        x=side*(161+rng.uniform(3,10));yy=y+rng.uniform(-5,5)
        plant(rock,'outer hill rock cluster',x,yy,rng.uniform(6,9),rng.randrange(360))
        plant(oak if y%3 else maple,'outer mountain canopy',side*(165+rng.uniform(-2,5)),yy+5,rng.uniform(10,13),rng.randrange(360))
# Rock masses and source canopies anchor the new mountain silhouettes.
# Existing 13 compound instances are untouched. Avoid the southern river.
rock_variants=[G(4,'Reused rock_moss_set_01'+('.%03d'%i if i else '')) for i in range(4)]
for i,(cx,cy,h,rx,ry) in enumerate(peaks):
    for j in range(11):
        a=rng.uniform(0,math.tau);dist=rng.uniform(.35,.85)
        x=cx+rx*dist*math.cos(a);y=cy+ry*dist*math.sin(a)
        if abs(x)>220 or y>210 or y<-156:continue
        if abs(x)<188 and y<174:continue
        plant(rock_variants[(i+j)%4],'mountain exposed source rock',x,y,rng.uniform(13,22),rng.randrange(360))
        if j%2==0:plant(oak,'mountain woodland canopy',x+2,y-2,rng.uniform(8,13),rng.randrange(360))
# Source rocks at the actual banks, not a white artificial ring.
for x in range(-215,216,12):
    if abs(x)<17:continue
    for side in (-1,1):
        y=river_center(x)+side*(river_halfwidth(x)+4.2)
        plant(rock_variants[rng.randrange(4)],'riverbank source rock',x,y,rng.uniform(3.5,6.5),rng.randrange(360))
        if rng.random()<.55:
            plant(oak if side>0 else bamboo,'riverbank woodland',x+3,y+side*4.2,rng.uniform(6,10),rng.randrange(360))
# Unified lighting/cameras: do not inherit 13 different scene lights.
world=bpy.data.worlds.new('TSM01 unified sky');world.use_nodes=True;scene.world=world
bg=world.node_tree.nodes.get('Background');bg.inputs[0].default_value=(.62,.69,.76,1);bg.inputs[1].default_value=.85
sun=bpy.data.lights.new('TSM01 broad daylight','SUN');sun.energy=2.8;sun.angle=math.radians(5)
so=bpy.data.objects.new('TSM01 broad daylight',sun);root.objects.link(so);so.rotation_euler=(math.radians(28),math.radians(-32),math.radians(-24))
scene.render.engine='CYCLES';scene.cycles.samples=24;scene.cycles.use_denoising=True
scene.render.resolution_x=1280;scene.render.resolution_y=720;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.render.film_transparent=False
scene.view_settings.view_transform='AgX';scene.view_settings.exposure=.25
el=math.asin(13/25);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
def camera(name,target,scale,top=False):
    d=bpy.data.cameras.new(name);d.type='ORTHO';d.ortho_scale=scale;d.clip_end=1800
    o=bpy.data.objects.new(name,d);root.objects.link(o)
    t=Vector(target);o.location=t+(Vector((0,0,1)) if top else direction)*850
    o.rotation_euler=(t-o.location).to_track_quat('-Z','Y').to_euler();return o
views=[('01_TOTAL_OVERVIEW',camera('whole sect game projection',(0,0,15),755)),
       ('02_TOTAL_MASTERPLAN',camera('north-up site plan',(0,0,0),815,True)),
       ('03_CENTRAL_AXIS',camera('central axis',(0,-100,6),365)),
       ('04_WEST_PRODUCTION',camera('west production',(-105,20,5),240)),
       ('05_EAST_PRODUCTION',camera('east production',(105,24,6),240)),
       ('06_NORTH_TRAINING',camera('north training',(0,122,15),235)),
       ('07_RIVER_GATE_APPROACH',camera('river gate approach',(0,-178,5),145))]
scene.camera=views[0][1];bpy.context.window.scene=scene
# Save only the assembly scene and its actual dependencies. No changes to the
# original input files. Source textures and new artwork are packed.
bpy.ops.file.pack_all()
master=out/'TSM03_TOTAL_SECT_MASTER.blend'
bpy.data.libraries.write(str(master),{scene},fake_user=True,compress=True)
rec={'revision':plan['revision'],'status':'CANDIDATE_NOT_BEAUTY_LOCKED','lock':plan['lock'],'extent':plan['extent'],'sites':input_receipts,'road_regions':rects,'road_quads':len(faces),'plaza_bounds':plaza,'terrain_levels':[0,2.8,6.8,11.5],'parent_run':51565359010,'scenery_extent':[460,440],'mountain_peaks':peaks,'water_source':wa['collection'],'bridge_post_source':post_meta['collection'],'bridge_span':38,'garden_curve_points':[list(p) for p in curve_points],'ceremonial_stairs':2,'common_planting':plant_records,'verified_landscape_libraries':sorted(verified),'ground_source_image':im.name,'ground_source_crop':best[2],'ground_artwork_sha256':sha(ground_path),'road_artwork_sha256':sha(road_path),'plaza_artwork_sha256':sha(plaza_path),'master_sha256':sha(master),'images':{},'note':'Offline assembly; original compounds immutable. Footprint nonoverlap checked at planned bounds, no Godot collision or runtime acceptance.'}
def write():(out/'receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
write()
for n,c in views:
    scene.camera=c;scene.render.filepath=str(out/(n+'.png'))
    bpy.ops.render.render(scene=scene.name,write_still=True)
    rec['images'][n+'.png']=sha(out/(n+'.png'));write()
assert all(sha(next((masters/s['key']).glob('*.blend')))==s['sha256'] for s in sites)
print('TSM03_REAL_RENDER',len(input_receipts),len(rec['images']),len(plant_records),flush=True)
