#!/usr/bin/env python3
"""Top-down Blender design review of the approved 184x160 plan.
Assemble each original CI261 compound at native scale. No runtime art activation.
blender -b -t 4 --python-exit-code 1 --python render_native_masterplan.py -- /path/to/mesh_packet_dir /path/to/review
"""
import bpy, math, sys, json, hashlib, numpy as np
from pathlib import Path
from mathutils import Vector, Matrix
from bpy_extras.object_utils import world_to_camera_view
ROOT=Path(__file__).resolve().parent
args=sys.argv[sys.argv.index('--')+1:];PACKET=Path(args[0]).resolve();DEST=Path(args[1]).resolve();DEST.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
def git_blob(p):
    b=Path(p).read_bytes();return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
pins={'factory.py':'9ce46f58daa4f89950585c97538e6d48e501e04c','imperial_review.py':'d66fc85353f5b21929e4fbcdb1c3dc76bbef7b12','imperial_zones.py':'afceb7708f104e18ab07922a0499e5bc06a555cb','compose_living_world.py':'bd83a18f22ad9a92972b5a6c18d635518b89043c'}
for f,h in pins.items():assert git_blob(ROOT/f)==h,f
planfile=ROOT/'imperial_technical_plan.json';assert sha(planfile)=='429e081c5c063a598e5ee1121770092f92da2f30d5b9e97a93082e047ed9626f';plan=json.loads(planfile.read_text());packet=json.loads((PACKET/'native_masterplan_mesh_packet.json').read_text());assert packet['approved_plan_sha256']==sha(planfile)
assert plan['grid']==[184,160] and len(plan['plots'])==10
# Load only immutable generator definitions, not old fitting/scene execution.
argv_saved=sys.argv[:];file_saved=__file__;sys.argv=['blender','--','hall'];__file__=str(ROOT/'imperial_review.py');review=(ROOT/'imperial_review.py').read_text();marker='\nif kind in ("hall","gate"):\n';assert review.count(marker)==1
exec(compile(review.split(marker)[0],__file__,'exec'),globals());sys.argv=argv_saved;__file__=file_saved
exec(compile((ROOT/'imperial_zones.py').read_text(),str(ROOT/'imperial_zones.py'),'exec'),globals());scene=bpy.context.scene

def collection(name):
    col=bpy.data.collections.new(name);scene.collection.children.link(col);bpy.context.view_layer.active_layer_collection=bpy.context.view_layer.layer_collection.children[col.name];return col

def local_meshes(col):return [o for o in col.objects if o.type=='MESH']
def move_objects(objs,tr):
    for o in objs:o.matrix_world=Matrix.Translation(Vector(tr))@o.matrix_world
    bpy.context.view_layer.update()
def footprint(lo,hi):return [lo.x,-hi.y,hi.x-lo.x,hi.y-lo.y]
def within(a,b,tol=.002):return a[0]>=b[0]-tol and a[1]>=b[1]-tol and a[0]+a[2]<=b[0]+b[2]+tol and a[1]+a[3]<=b[1]+b[3]+tol

receipt={'status':'TOP_DOWN_DESIGN_REVIEW_ONLY','plan_sha256':sha(planfile),'source_git_blobs':pins,'grid':plan['grid'],'compounds':{},'terrain':packet['validation'],'scenery':[],'bridge_details':[],'limits':['Actual Blender top view only, no isometric perspective rendered.','Original internal compounds retain their local paving and ground; only external gaps connected.','Exterior approach geometry is not proven door clearance, navigation or worker behavior.','No runtime integration, Save, economy, character or VFX changes.']}
arch=[]
for k,p in plan['plots'].items():
    assert p['placement']['scale']==1 and p['placement']['rotation_degrees']==0
    if k=='guidance':continue
    col=collection('CI261_'+k)
    if k in ('hall','gate'):
        palette('indigo');(imperial_hall if k=='hall' else imperial_gate)()
    else:ZONE_BUILDERS[k]()
    objs=local_meshes(col);assert len(objs)==p['source']['source_mesh_objects'],(k,len(objs),p['source']['source_mesh_objects']);lo,hi=bounds(objs)
    assert max(abs(v-w) for v,w in zip(lo,p['source']['bounds_min']))<.002 and max(abs(v-w) for v,w in zip(hi,p['source']['bounds_max']))<.002,(k,lo[:],hi[:])
    tr=p['placement']['origin'];move_objects(objs,tr);a,b=bounds(objs);fp=footprint(a,b)
    assert within(fp,p['rect']) and max(abs(v-w) for v,w in zip(fp,p['source']['planned_bounds']))<.002,(k,fp)
    for o in objs:o['source_ci']=261;o['native_compound']=k
    receipt['compounds'][k]={'source_ci':261,'mesh_count':len(objs),'scale':1,'origin':tr,'actual_footprint':fp,'height':[a.z,b.z]};arch.extend(objs);print('NATIVE_COMPOUND',k,len(objs),flush=True)
assert len(arch)==11631,len(arch)
# Extract exactly the existing CI265 Guidance constructor, not its scaling adapter.
col=collection('CI265_guidance');garden_palette('jade');src=(ROOT/'compose_living_world.py').read_text();start=src.index("polygon_cylinder('Guidance lower marble terrace'");end=src.index("bpy.context.view_layer.update();objs=[o for o in active.objects",start);exec(compile(src[start:end],'<preserved CI265 Guidance>','exec'),globals());obs=local_meshes(col);assert len(obs)==325,len(obs)
lo,hi=bounds(obs);p=plan['plots']['guidance'];cx,cy,z=p['placement']['origin'];move_objects(obs,(cx-(lo.x+hi.x)/2,cy-(lo.y+hi.y)/2,z-lo.z));a,b=bounds(obs);fp=footprint(a,b);assert within(fp,p['rect']) and max(abs(v-w) for v,w in zip(fp,p['source']['planned_bounds']))<.002,(fp,p['source']['planned_bounds'])
receipt['compounds']['guidance']={'source_ci':265,'mesh_count':len(obs),'scale':1,'actual_footprint':fp,'height':[a.z,b.z]};arch.extend(obs)
# Terrain is the exact approved sampled heightfield, with the original flat foundations preserved.
collection('APPROVED_TERRAIN');hf=np.load(PACKET/'imperial_terrain_heightfield.npz');xs,ys,Z=hf['x'],hf['y'],hf['z'];assert list(Z.shape)==packet['terrain_shape'];nx=len(xs)
def ground(y):return float(np.interp(y,*zip(*plan['terrain']['profile_y_z'])))
def height_at(x,y):
    i=int(np.clip(np.searchsorted(xs,x)-1,0,len(xs)-2));j=int(np.clip(np.searchsorted(ys,y)-1,0,len(ys)-2));u=(x-xs[i])/(xs[i+1]-xs[i]);v=(y-ys[j])/(ys[j+1]-ys[j]);return float((1-u)*(1-v)*Z[j,i]+u*(1-v)*Z[j,i+1]+(1-u)*v*Z[j+1,i]+u*v*Z[j+1,i+1])
mat('terrain_meadow',(.19,.29,.12),.94,0,.26);mat('terrain_rock',(.30,.33,.27),.88,0,.28);mat('terrain_shore',(.31,.37,.22),.93,0,.23)
v=[(float(x),-float(y),float(Z[j,i])) for j,y in enumerate(ys) for i,x in enumerate(xs)];faces=[(j*nx+i,(j+1)*nx+i,(j+1)*nx+i+1,j*nx+i+1) for j in range(len(ys)-1) for i in range(nx-1)];terrain=mesh('Approved 0.5-cell terrain',v,faces,'terrain_meadow',True);terrain.data.materials.append(M['terrain_rock']);terrain.data.materials.append(M['terrain_shore'])
for poly in terrain.data.polygons:
    if poly.normal.z<.77 and poly.center.z>2:poly.material_index=1
    elif poly.center.z<-.05:poly.material_index=2
# Disjoint exact surfaces (main, service, exterior entries, seven waters, four bridges).
collection('APPROVED_ROAD_WATER');mat('main_stone',(.64,.53,.34),.82,0,.16);mat('service_stone',(.50,.48,.36),.87,0,.19);mat('bridge_stone',(.61,.59,.45),.77,0,.14);mat('plan_water',(.044,.28,.28),.29,.10,.16)
for name,mx in packet['surfaces'].items():
    if not mx['faces']:continue
    mt='main_stone' if name=='main' else 'service_stone' if name in ('service','external_entries') else 'bridge_stone' if name.startswith('B') else 'plan_water'
    mesh('PLAN_'+name,mx['vertices'],mx['faces'],mt,False)
# Brick detail, same common palette, not overlapping planar pieces.
for key in ('main_stone','service_stone','bridge_stone'):
    mm=M[key];nodes=mm.node_tree.nodes;links=mm.node_tree.links;tex=nodes.new('ShaderNodeTexBrick');coords=nodes.new('ShaderNodeTexCoord');tex.inputs['Scale'].default_value=1.0;tex.inputs['Mortar Size'].default_value=.012;tex.inputs['Brick Width'].default_value=.85;tex.inputs['Row Height'].default_value=.46;col=tuple(mm.diffuse_color[:3]);tex.inputs['Color1'].default_value=(*col,1);tex.inputs['Color2'].default_value=(*(q*.84 for q in col),1);tex.inputs['Mortar'].default_value=(.28,.28,.24,1);links.new(coords.outputs['Object'],tex.inputs['Vector']);links.new(tex.outputs['Color'],nodes.get('Principled BSDF').inputs['Base Color'])
# Four bridge details follow the approved deck rectangles and grade. No fake bridge elsewhere.
collection('BRIDGE_DETAILS')
for b in plan['bridges']:
    x,y,w,d=b['rect'];north_south=b['id']=='B01';length=d if north_south else w;count=max(2,round(length/1.3));edge=.19
    for side in (0,1):
        pts=[(x+(edge if side==0 else w-edge),y+d*i/count) if north_south else (x+w*i/count,y+(edge if side==0 else d-edge)) for i in range(count+1)]
        for xx,yy in pts:
            zz=ground(yy)+.08;slab('Bridge marble post base',xx,-yy,zz,.30,.30,.13,'stone');slab('Bridge marble post',xx,-yy,zz+.13,.21,.21,.59,'cream_marble');sphere('Bridge post finial',(xx,-yy,zz+.76),.12,'cream_marble')
        for (ax,ay),(bx,by) in zip(pts,pts[1:]):
            for dz in (.31,.63):rod((ax,-ay,ground(ay)+.08+dz),(bx,-by,ground(by)+.08+dz),.075,'cream_marble',n=8)
    receipt['bridge_details'].append({'id':b['id'],'rect':b['rect'],'orientation':'north-south' if north_south else 'east-west','deck_height_offset':.08,'rail_inset':edge,'geometry_review_only':True})
# Reuse established scenery models, fit only decorative assets to their measured reservations.
templates={}
for family in sorted({p['asset_family'] for p in plan['scenery']['placements']}):
    col=collection('SCENERY_TEMPLATE_'+family)
    if family=='pine':palette('jade');landscape_mats();pine(0,0,3.9,411)
    else:build_world(family)
    obs=local_meshes(col);lo,hi=bounds(obs);rad=max(math.hypot(x,y) for x in (lo.x,hi.x) for y in (lo.y,hi.y));assert rad>0
    sanitize_render_geometry(obs);templates[family]=(col,rad,lo.z);scene.collection.children.unlink(col)
col=collection('APPROVED_SCENERY_INSTANCES')
for p in plan['scenery']['placements']:
    template,r,base=templates[p['asset_family']];x,y=p['xy'];sc=min(1.,p['clearance_radius']/r);assert r*sc<=p['clearance_radius']+1e-6;ob=bpy.data.objects.new(p['id'],None);ob.instance_type='COLLECTION';ob.instance_collection=template;col.objects.link(ob);ob.location=(x,-y,height_at(x,y)-base*sc);ob.scale=(sc,sc,sc);ob.rotation_euler[2]=int(hashlib.sha256(p['id'].encode()).hexdigest()[:8],16)/0xffffffff*2*pi;receipt['scenery'].append({'id':p['id'],'xy':[x,y],'actual_radius_upper_bound':r*sc,'reservation_radius':p['clearance_radius'],'decor_scale':sc})
assert len(receipt['scenery'])==254
# Actual overhead review, north up; save the fully editable model before sanitizing architecture.
scene.render.engine='CYCLES';scene.cycles.device='CPU';scene.cycles.samples=16;scene.cycles.use_denoising=True;scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.10;scene.cycles.max_bounces=4;scene.render.threads_mode='FIXED';scene.render.threads=4
scene.render.resolution_x=3584;scene.render.resolution_y=3328;scene.render.resolution_percentage=100;scene.render.image_settings.file_format='PNG';scene.render.image_settings.color_mode='RGB';scene.render.film_transparent=False
scene.world=bpy.data.worlds.new('Common sky');scene.world.use_nodes=True;bg=scene.world.node_tree.nodes.get('Background');bg.inputs['Color'].default_value=(.82,.90,1,1);bg.inputs['Strength'].default_value=.80;scene.view_settings.view_transform='AgX'
try:scene.view_settings.look='AgX - Medium High Contrast'
except Exception:pass
light=bpy.data.lights.new('CI261 warm daylight','SUN');light.energy=2.5;light.angle=math.radians(14);light.color=(1,.88,.76);ob=bpy.data.objects.new('CI261 warm daylight',light);scene.collection.objects.link(ob);ob.rotation_euler=Vector((.55,.35,-1)).to_track_quat('-Z','Y').to_euler()
cd=bpy.data.cameras.new('NORTH_UP_PLAN');cd.type='ORTHO';cd.ortho_scale=216;cd.clip_end=500;cam=bpy.data.objects.new('NORTH_UP_PLAN',cd);scene.collection.objects.link(cam);cam.location=(92,-81,100);cam.rotation_euler=(0,0,0);scene.camera=cam;bpy.context.view_layer.update()
uvs=[world_to_camera_view(scene,cam,Vector((x,-y,z))) for x in (-12,196) for y in (-14,176) for z in (0,14)];assert all(.01<u.x<.99 and .01<u.y<.99 for u in uvs),'plan camera fit'
receipt['render_size']=[3584,3328];receipt['camera']='orthographic true top-down north-up; plan review, not game projection';receipt['blender']=bpy.app.version_string;receipt['ci261_mesh_objects']=11631;receipt['guidance_mesh_objects']=325;receipt['rendered']=False
blend=DEST/'TMB_IMPERIAL_NATIVE_MASTERPLAN.blend';png=DEST/'TMB_IMPERIAL_NATIVE_MASTERPLAN_TOP.png';scene.render.filepath=str(png);bpy.ops.wm.save_as_mainfile(filepath=str(blend));(DEST/'native_plan_receipt.json').write_text(json.dumps(receipt,indent=2));sanitize_render_geometry(arch);bpy.ops.render.render(write_still=True)
receipt['rendered']=True;receipt['hashes']={blend.name:sha(blend),png.name:sha(png)};(DEST/'native_plan_receipt.json').write_text(json.dumps(receipt,indent=2));print('NATIVE_MASTERPLAN_COMPLETE',len(receipt['compounds']),len(receipt['scenery']),flush=True)
