#!/usr/bin/env python3
"""Design-only single Blender scene from unchanged CI261 architecture source.
Run Blender in background: --python compose_living_world.py -- /path/to/output
No Godot, Save, game entities, production slots or runtime assets are read/written.
"""
import bpy, math, sys, json, hashlib, random
from pathlib import Path
from collections import defaultdict
from mathutils import Matrix, Vector
from bpy_extras.object_utils import world_to_camera_view

ROOT=Path(__file__).resolve().parent
OUTDIR=Path(sys.argv[sys.argv.index('--')+1]).resolve()
OUTDIR.mkdir(parents=True,exist_ok=True)
layout=json.loads((ROOT/'living_layout.json').read_text())
baseplan=json.loads((ROOT/'masterplan_144x128.json').read_text())
assert layout['grid']==baseplan['grid']==[144,128]
assert layout['zones']==baseplan['zones'] and layout['reference_parcels']==baseplan['reference_parcels']
lots={**layout['reference_parcels'],**layout['decor_lots']}
roads=layout['roads']
EXPECTED={'hall':2442,'gate':1126,'residence':1768,'cultivation':1043,'body_training':1124,'agroforestry':746,'manufacturing':1343,'mining':621,'logistics':1418}
OMIT={'residence':3,'cultivation':3,'body_training':3,'agroforestry':4,'manufacturing':3,'mining':3,'logistics':3}
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
assert sha(ROOT/'factory.py')=='a752f514ec065f908b7008e668011a9e14bad8cc2455e011ade17a9bdaf488d9'
assert sha(ROOT/'imperial_zones.py')=='f9876fba8c088bd21e7662a1329bd2a6c850c530ad9f2197ec7bbb063807908d'
review_bytes=(ROOT/'imperial_review.py').read_bytes()
assert hashlib.sha1(b'blob '+str(len(review_bytes)).encode()+b'\0'+review_bytes).hexdigest()=='d66fc85353f5b21929e4fbcdb1c3dc76bbef7b12'
assert len(layout['reference_parcels'])==16 and len(layout['zones'])==9

def intersects(a,b,eps=1e-6):
    return max(a[0],b[0])<min(a[0]+a[2],b[0]+b[2])-eps and max(a[1],b[1])<min(a[1]+a[3],b[1]+b[3])-eps

def center(rect):return rect[0]+rect[2]/2,rect[1]+rect[3]/2
for n,a in lots.items():
    assert a[0]>=0 and a[1]>=0 and a[0]+a[2]<=144 and a[1]+a[3]<=128,n
    for k,b in lots.items():
        if n<k:assert not intersects(a,b),(n,k)
    if n not in ('hall','gate'):
        inner=[a[0]+.45,a[1]+.45,a[2]-.9,a[3]-.9]
        assert all(not intersects(inner,r) for r in roads),n
for y in range(30,109):
    assert any(r[0]<=69.75 and r[0]+r[2]>=74.25 and r[1]<=y and r[1]+r[3]>=y+1 for r in roads),y
# Load the exact CI261 definitions, never its single-parcel main routine.
# The old module creates a scratch output folder and initializes the Blender scene.
# No generator file is modified or replaced by this layout adapter.
argv_saved=sys.argv[:]; file_saved=__file__
sys.argv=['blender','--','hall'];__file__=str(ROOT/'imperial_review.py')
src=(ROOT/'imperial_review.py').read_text(encoding='utf-8')
marker='\nif kind in ("hall","gate"):\n'
assert src.count(marker)==1
exec(compile(src.split(marker)[0],__file__,'exec'),globals())
sys.argv=argv_saved;__file__=file_saved
exec(compile((ROOT/'imperial_zones.py').read_text(encoding='utf-8'),str(ROOT/'imperial_zones.py'),'exec'),globals())
# Collect entire semantic construction calls, not individual roof pieces.
# In particular court_hall, oct_pavilion, pine, rock_garden and rails cannot be split by a parcel boundary.
scene=bpy.context.scene
active=None; tags={}; source_zone=None
original={name:globals()[name] for name in ('court_hall','oct_pavilion','pine','rock_garden','lantern_post','stone_rail','grounds','paving','paving_union')}

def new_collection(name):
    col=bpy.data.collections.new(name);scene.collection.children.link(col)
    bpy.context.view_layer.active_layer_collection=bpy.context.view_layer.layer_collection.children[col.name]
    return col

def classify(zone,x,y,fn=None):
    if zone=='residence':
        if fn=='court_hall' and abs(x)<1:return 'residence_commons'
        if abs(x)<6.4:return 'residence_garden'
        return 'residence_1' if x<0 else 'residence_2'
    if zone=='cultivation':return 'cultivation' if abs(x)<9.5 else 'cultivation_garden'
    if zone=='body_training':
        if fn=='court_hall' and abs(x)<1:return 'body_hall'
        return 'body_training' if abs(x)<10 else 'body_garden'
    if zone=='agroforestry':return 'spirit_field' if x<0 else 'spirit_forest'
    if zone=='manufacturing':return ('forge' if x<0 else 'alchemy') if y<0 else ('talisman' if x<0 else 'formation')
    if zone=='mining':return 'mine_accent' if abs(x)>12.5 or (abs(x)>10.9 and y<7.3) else 'mine'
    if zone=='logistics':
        if fn=='court_hall' and abs(x)<1:return 'warehouse'
        if x<0:return 'warehouse_yard'
        return 'medicine' if y<0 else 'medicine_court'
    return zone

def tagged(fn):
    f=original[fn]
    def run(*args,**kw):
        before={o.as_pointer() for o in active.objects}; result=f(*args,**kw)
        made=[o for o in active.objects if o.type=='MESH' and o.as_pointer() not in before]
        if made:
            if fn=='stone_rail':x,y=(args[0][0]+args[1][0])/2,(args[0][1]+args[1][1])/2
            else:x,y=float(args[0]),float(args[1])
            group=classify(source_zone,x,y,fn)
            for o in made:tags[o.as_pointer()]=group
        return result
    return run

def bounds_world(objects):
    # Original mesh generator bounds include all vertex-space local geometry.
    pts=[o.matrix_world@Vector(v) for o in objects for v in o.bound_box]
    return Vector(tuple(min(v[k] for v in pts) for k in range(3))),Vector(tuple(max(v[k] for v in pts) for k in range(3)))

def fit_group(name,objects,zone,keep_anchor=False):
    assert objects and name in lots,(name,zone)
    rect=lots[name];cx,cy=center(rect);lo,hi=bounds_world(objects)
    if keep_anchor:
        sc=1.;tr=Matrix.Translation(Vector((cx,-cy,0)))
    else:
        sc=min(1.,(rect[2]-.9)/max(hi.x-lo.x,1e-6),(rect[3]-.9)/max(hi.y-lo.y,1e-6))
        source_center=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
        tr=Matrix.Translation(Vector((cx,-cy,0)) - sc*source_center)@Matrix.Scale(sc,4)
    col=bpy.data.collections.new('PARCEL_'+name);scene.collection.children.link(col)
    for o in objects:
        world=o.matrix_world.copy();o.parent=None;o.matrix_world=tr@world
        col.objects.link(o)
        for prev in list(o.users_collection):
            if prev!=col:prev.objects.unlink(o)
        o['source_ci']=261;o['source_zone']=zone;o['review_parcel']=name
    bpy.context.view_layer.update()
    low,high=bounds_world(objects);fx=[low.x,-high.y,high.x-low.x,high.y-low.y]
    assert low.x>=rect[0]-.02 and high.x<=rect[0]+rect[2]+.02 and -high.y>=rect[1]-.02 and -low.y<=rect[1]+rect[3]+.02,(name,low[:],high[:],rect)
    assert all(not intersects(fx,r,.025) for r in roads),(name,fx,'road collision')
    return dict(source=zone,parcel=rect,mesh_objects=len(objects),scale=sc,actual_footprint=fx,z_max=high.z,kind='visual_only_satellite' if name in layout['decor_lots'] else 'reference_parcel')

receipt={'status':'DESIGN_ONLY','source_ci':layout['source_ci'],'plan_status':layout['status'],'grid':layout['grid'],'source_counts':{},'parcels':{},'roads':roads,'limits':layout['limits']}
for source_zone in EXPECTED:
    active=new_collection('SOURCE_CI261_'+source_zone); tags.clear()
    if source_zone in ('hall','gate'):
        # Same helpers, same original dimensions, exact anchor translation only.
        (imperial_hall if source_zone=='hall' else imperial_gate)()
    else:
        for fn in ('court_hall','oct_pavilion','pine','rock_garden','lantern_post','stone_rail'):globals()[fn]=tagged(fn)
        globals()['grounds']=lambda w,d,theme:garden_palette(theme)
        globals()['paving']=lambda *a,**k:None
        globals()['paving_union']=lambda *a,**k:None
        ZONE_BUILDERS[source_zone]()
        for fn,f in original.items():globals()[fn]=f
    bpy.context.view_layer.update()
    objs=[o for o in active.objects if o.type=='MESH']
    assert len(objs)==EXPECTED[source_zone]-OMIT.get(source_zone,0),(source_zone,len(objs),EXPECTED[source_zone],OMIT.get(source_zone,0))
    receipt['source_counts'][source_zone]={'original':EXPECTED[source_zone],'retained':len(objs),'replaced_shared_ground_meshes':OMIT.get(source_zone,0)}
    groups=defaultdict(list)
    for o in objs:
        if o.as_pointer() in tags:n=tags[o.as_pointer()]
        else:
            lo,hi=bounds_world([o]);x,y=(lo.x+hi.x)/2,(lo.y+hi.y)/2;n=classify(source_zone,x,y)
        groups[n].append(o)
    for n,objects in groups.items():
        assert n not in receipt['parcels'],n
        receipt['parcels'][n]=fit_group(n,objects,source_zone,keep_anchor=source_zone in ('hall','gate'))
    bpy.data.collections.remove(active)
    print('CI261_LAYOUT_REUSE',source_zone,receipt['source_counts'][source_zone],flush=True)
# New Guidance / Dan Tien Dai only: open jade-gold ceremonial court, not another cultivation tower.
source_zone='guidance';active=new_collection('GUIDANCE_ORIGINAL_CANDIDATE');garden_palette('jade')
polygon_cylinder('Guidance lower marble terrace',(0,0,0),6.8,.38,'cream_marble',64)
polygon_cylinder('Guidance upper ritual floor',(0,0,.38),5.5,.30,'stone',64)
for rad in (4.85,3.45,2.10):ring(0,0,.685,rad,'imperial_gold',.045)
for i in range(8):
    a=2*pi*i/8;x,y=4.3*cos(a),4.3*sin(a)
    polygon_cylinder('Eight jade stele plinth',(x,y,.68),.52,.20,'cream_marble',8)
    rod((x,y,.88),(x,y,2.08),.25,'vermillion',n=12)
    rod((x,y,1.88),(x,y,2.08),.33,'imperial_gold',n=12)
    sphere('Carved jade ritual pearl',(x,y,2.25),.23,'jade')
    rod((2.18*cos(a),2.18*sin(a),.69),(3.38*cos(a),3.38*sin(a),.69),.035,'imperial_gold',n=6)
polygon_cylinder('Ascension central lotus pedestal',(0,0,.68),1.35,.50,'cream_marble',16)
polygon_cylinder('Ascension central jade medallion',(0,0,1.18),1.05,.17,'glazed_jade',16)
ring(0,0,1.36,.83,'imperial_gold',.07)
# Real geometry crystal with gold mounting; no new power or animated VFX.
mesh('Guidance faceted spirit jewel',[(.55*cos(i*pi/3),.55*sin(i*pi/3),1.40) for i in range(6)]+[(.40*cos(i*pi/3),.40*sin(i*pi/3),2.18) for i in range(6)]+[(0,0,2.85)],[(i,(i+1)%6,(i+1)%6+6,i+6) for i in range(6)]+[(i+6,(i+1)%6+6,12) for i in range(6)]+[tuple(reversed(range(6)))],'jade')
stair(0,-8.0,-5.4,3.8,.68,5)
for side in (-1,1):
    oct_pavilion(side*5.25,5.0,.12,1.8,1.9,.86)
    lantern_post(side*3.0,-6.5,.12)
    rock_garden(side*6.2,-4.5,921+side,.67)
bpy.context.view_layer.update();objs=[o for o in active.objects if o.type=='MESH'];receipt['parcels']['guidance']=fit_group('guidance',objs,'guidance_new_visual');bpy.data.collections.remove(active)
assert set(receipt['parcels'])==set(lots),(set(lots)-set(receipt['parcels']),set(receipt['parcels'])-set(lots))
# One shared landscape, no old square compounds or coplanar paving layers.
active=new_collection('SHARED_LANDSCAPE');garden_palette('jade')
mat('meadow_shared',(.20,.29,.12),.93,0,.28);mat('river_shared',(.035,.20,.22),.31,.12,.11)
mat('path_shared',(.53,.49,.37),.84,0,.13)
# Terrain inside the plan is level for all parcels and roads. Outside, hills and an organic river valley.
def height(x,y):
    if 0<=x<=144 and 0<=y<=128:return 0.
    outdist=max(0.,-x,x-144,-y,y-128)
    if y>128:
        if y>=136.35 and abs(x-72)<2.6:return 0.
        river=131.5+.5*sin(x*.18)
        return -.62*math.exp(-((y-river)/1.65)**2)+min(.9,max(0,y-136)*.12)
    return min(3.2,outdist*.17)*( .62+.25*sin(x*.19+y*.14)+.13*cos(x*.27-y*.12))
xs=list(range(-14,159,2));ys=list(range(-14,145,2));verts=[(x,-y,height(x,y)) for y in ys for x in xs];nx=len(xs)
faces=[(j*nx+i,(j+1)*nx+i,(j+1)*nx+i+1,j*nx+i+1) for j in range(len(ys)-1) for i in range(nx-1)]
mesh('Continuous sculpted meadow',verts,faces,'meadow_shared',True)
# Support raised hall podiums where adapting to the shared terrain creates a gap.
# Do not pave whole farm, forest or quarry parcels.
for o in list(scene.objects):
    if o.type=='MESH' and o.name.startswith('raised hall podium') and 'review_parcel' in o:
        lo,hi=bounds_world([o])
        if lo.z>.035:slab('Terrain support beneath reused hall', (lo.x+hi.x)/2,(lo.y+hi.y)/2,.003,(hi.x-lo.x)*.995,(hi.y-lo.y)*.995,lo.z-.003,'stone')
# Single union road surface: exact rectangular boundaries and no overlapping top faces.
X=sorted({v for x,y,w,d in roads for v in (x,x+w)});Y=sorted({v for x,y,w,d in roads for v in (y,y+d)})
verts=[];faces=[]
for xa,xb in zip(X,X[1:]):
    for ya,yb in zip(Y,Y[1:]):
        x,y=(xa+xb)/2,(ya+yb)/2
        if not any(a<x<a+w and b<y<b+d for a,b,w,d in roads):continue
        o=len(verts);verts +=[(xa,-ya,.043),(xa,-yb,.043),(xb,-yb,.043),(xb,-ya,.043)];faces.append((o,o+1,o+2,o+3))
road=mesh('Continuous 4.5-cell axis and side avenues',verts,faces,'path_shared')
# Brick texture on the union road plane creates real-looking mortar without thousands of extra meshes.
m=M['path_shared'];nodes=m.node_tree.nodes;links=m.node_tree.links
tex=nodes.new('ShaderNodeTexBrick');coords=nodes.new('ShaderNodeTexCoord');tex.inputs['Scale'].default_value=1.05;tex.inputs['Mortar Size'].default_value=.014;tex.inputs['Brick Width'].default_value=1.1;tex.inputs['Row Height'].default_value=.58;tex.inputs['Color1'].default_value=(.49,.46,.37,1);tex.inputs['Color2'].default_value=(.60,.55,.44,1);tex.inputs['Mortar'].default_value=(.34,.34,.27,1);links.new(coords.outputs['Object'],tex.inputs['Vector']);links.new(tex.outputs['Color'],nodes.get('Principled BSDF').inputs['Base Color'])
# River outside the original grid; genuine 3D water surface and inherited bridge.
rv=[]
for x in range(-13,158):
    cy=131.5+.5*sin(x*.18);rv.extend([(x,-(cy-1.75),-.10),(x,-(cy+1.75),-.10)])
mesh('Meandering jade stream',rv,[(2*i,2*i+1,2*i+3,2*i+2) for i in range(len(rv)//2-1)],'river_shared',True)
# Reuse original World Factory scenery templates as linked instances.
templates={};rng=random.Random(20261207)
for asset in ('cloud_rockery','peach_blossom_grove','bamboo_court','moon_lotus_pond','rain_bridge','pine'):
    active=new_collection('TEMPLATE_'+asset)
    if asset=='pine':palette('jade');landscape_mats();pine(0,0,3.9,411)
    else:build_world(asset)
    bpy.context.view_layer.update();obs=[o for o in active.objects if o.type=='MESH'];lo,hi=bounds_world(obs)
    # Only source template meshes are sanitized. Instances share their immutable mesh data.
    sanitize_render_geometry(obs)
    templates[asset]=(active,max(math.hypot(x,y) for x in (lo.x,hi.x) for y in (lo.y,hi.y)))
    scene.collection.children.unlink(active)
active=new_collection('SCENERY_INSTANCES');scenery=[];occupied=[]

def instance(asset,x,y,scale=1.,rot=0.,special=False):
    col,rad=templates[asset];R=rad*scale;rect=[x-R,y-R,2*R,2*R]
    if not special:
        if any(intersects(rect,b) for b in list(lots.values())+roads+occupied):return False
        # No trees/rocks in the water course or across the core boundary roads.
        if y>128 and abs(y-(131.5+.5*sin(x*.18)))<R+2.1:return False
        occupied.append(rect)
    ob=bpy.data.objects.new(asset,None);ob.instance_type='COLLECTION';ob.instance_collection=col;active.objects.link(ob);ob.location=(x,-y,0 if special else height(x,y));ob.rotation_euler[2]=rot;ob.scale=(scale,)*3
    scenery.append({'asset':asset,'cell':[x,y],'scale':scale,'rotation_radians':rot,'decor_only':True})
    return True
instance('rain_bridge',72,131.5,1.40,math.pi/2,True)
# Varied tree/rock clusters, preserving reference parcels and continuous road footprints.
for i in range(500):
    if len(scenery)>=91:break
    x=rng.uniform(-10,154);y=rng.uniform(-10,142)
    asset=rng.choices(['pine','cloud_rockery','peach_blossom_grove','bamboo_court','moon_lotus_pond'],[50,14,12,16,8])[0]
    instance(asset,x,y,rng.uniform(.62,1.18),rng.uniform(0,2*pi))
receipt['scenery']=scenery;receipt['source_hashes']={f:sha(ROOT/f) for f in ('factory.py','imperial_review.py','imperial_zones.py','living_layout.json')}
receipt['retained_ci261_mesh_objects']=sum(v['retained'] for v in receipt['source_counts'].values())
receipt['new_guidance_mesh_objects']=receipt['parcels']['guidance']['mesh_objects']
# Camera uses the same 25:13 axis ratio; full estate render is lower pixels/cell than single-zone sprites.
scene.render.engine='CYCLES';scene.cycles.device='CPU';scene.cycles.samples=20;scene.cycles.use_denoising=True;scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.085;scene.cycles.max_bounces=4
scene.render.threads_mode='FIXED';scene.render.threads=4
scene.render.resolution_x=4608;scene.render.resolution_y=2688;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.render.image_settings.color_mode='RGB';scene.render.film_transparent=False
scene.world=bpy.data.worlds.new('Imperial common sky');scene.world.use_nodes=True;bg=scene.world.node_tree.nodes.get('Background');bg.inputs['Color'].default_value=(.78,.86,.96,1);bg.inputs['Strength'].default_value=.72
scene.view_settings.view_transform='AgX'
try:scene.view_settings.look='AgX - Medium High Contrast'
except Exception:pass
light=bpy.data.lights.new('Imperial shared warm daylight','SUN');light.energy=2.5;light.angle=math.radians(12);light.color=(1,.88,.76);sun=bpy.data.objects.new('Imperial shared warm daylight',light);scene.collection.objects.link(sun);sun.rotation_euler=Vector((.55,.35,-1)).to_track_quat('-Z','Y').to_euler()
cam_data=bpy.data.cameras.new('MAP01 25:13 world review');cam_data.type='ORTHO';cam_data.clip_end=600;cam=bpy.data.objects.new('MAP01 25:13 world review',cam_data);scene.collection.objects.link(cam);target=Vector((72,-64,0));direction=Vector((cos(EL)/sqrt(2),-cos(EL)/sqrt(2),sin(EL)));cam.location=target+300*direction;cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler();cam_data.ortho_scale=244;scene.camera=cam
# Fit all corner bounds with margin, including outer landscape and architectural height.
bpy.context.view_layer.update();frame=[Vector((x,-y,z)) for x in (-14,158) for y in (-14,144) for z in (-.7,14.)]
uv=[world_to_camera_view(scene,cam,v) for v in frame];mn=Vector((min(p.x for p in uv),min(p.y for p in uv)));mx=Vector((max(p.x for p in uv),max(p.y for p in uv)));shift=(mn+mx)/2-Vector((.5,.5));cam.location += cam.matrix_world.to_quaternion()@Vector((shift.x*cam_data.ortho_scale,shift.y*cam_data.ortho_scale*scene.render.resolution_y/scene.render.resolution_x,0));cam_data.ortho_scale*=max((mx.x-mn.x)/.92,(mx.y-mn.y)/.88,1.)
bpy.context.view_layer.update();uv=[world_to_camera_view(scene,cam,v) for v in frame];assert all(.02<p.x<.98 and .02<p.y<.98 for p in uv),'camera fit'
def project(v):
    q=world_to_camera_view(scene,cam,Vector(v));return Vector((q.x*scene.render.resolution_x,(1-q.y)*scene.render.resolution_y))
p0=project((0,0,0));p1=project((1,0,0))-p0;p2=project((0,-1,0))-p0
assert abs(p1.y/p1.x-13/25)<.002 and abs(p2.y/p2.x+13/25)<.002,(p1[:],p2[:])
receipt['projection']=[list(p1),list(p2)];receipt['blender']=bpy.app.version_string;receipt['render_size']=[4608,2688];receipt['guidance']='original new open ceremonial visual; no BuildingState change';receipt['main_axis_clear']=True
# Sanitize geometry before render as in CI261. Preserve editable source meshes via original scripts/files.
# Sanitizing this assembled scene does not modify original CI261 .blend files or source generators.
all_mesh=[o for o in scene.objects if o.type=='MESH'];sanitize_render_geometry(all_mesh)
blend=OUTDIR/'TMB_IMPERIAL_LIVING_WORLD.blend';image=OUTDIR/'TMB_IMPERIAL_LIVING_WORLD.png';scene.render.filepath=str(image);bpy.ops.wm.save_as_mainfile(filepath=str(blend))
(OUTDIR/'layout_receipt.json').write_text(json.dumps(receipt,indent=2));bpy.ops.render.render(write_still=True)
receipt['blend_sha256']=sha(blend);receipt['image_sha256']=sha(image);(OUTDIR/'layout_receipt.json').write_text(json.dumps(receipt,indent=2));print('IMPERIAL_LIVING_WORLD_RENDER_COMPLETE',len(receipt['parcels']),len(scenery),receipt['retained_ci261_mesh_objects'],flush=True)
