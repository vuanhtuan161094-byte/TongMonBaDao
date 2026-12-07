#!/usr/bin/env python3
"""Extract closed MAP01 runtime modules from the exact locked CI272 Blender scene.
One existing V4 renderer/footprint; never import the flattened scene or modify Save.
"""
import ast,bpy,bmesh,hashlib,json,math,sys,array
from pathlib import Path
from mathutils import Matrix,Vector
from bpy_extras.object_utils import world_to_camera_view

ROOT=Path(__file__).resolve().parent
OUT=Path(sys.argv[sys.argv.index('--')+1]).resolve();OUT.mkdir(parents=True,exist_ok=True)
NATIVE='--native-world' in sys.argv[sys.argv.index('--')+2:]
SRC=Path(bpy.data.filepath)
SHA='5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475'
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
assert sha(SRC)==SHA
receipt=json.loads(SRC.with_name('art_receipt.json').read_text())
assert receipt['rendered'] and receipt['blend_sha256']==SHA and receipt['architecture_unchanged']
assert receipt['core_grid']==[184,160] and receipt['placement_checks']['placements']==825
planfile=ROOT/'imperial_technical_plan.json'
assert sha(planfile)=='429e081c5c063a598e5ee1121770092f92da2f30d5b9e97a93082e047ed9626f'
plan=json.loads(planfile.read_text())
base=json.loads((ROOT.parents[2]/'godot/art/map01/master/manifest.json').read_text())
original=bpy.context.scene;rotation=original.camera.rotation_euler.copy()
bpy.context.view_layer.update()
arch={}
for kind in plan['plots']:
    col=bpy.data.collections['CI265_guidance' if kind=='guidance' else 'CI261_'+kind]
    arch[kind]=[o for o in col.objects if o.type=='MESH']
assert sum(map(len,arch.values()))==11956
assert len(bpy.data.collections['IMPERIAL_NATIVE_SCENERY'].objects)==825
# Native-world source transfer: exact ground and semantic geometry, not a
# flattened city. No placement/Save authority is granted by this package.
native_world=None
if NATIVE:
    context=plan['context_bounds']
    terrain=bpy.data.objects['Approved 0.5-cell terrain']
    step=float(plan['terrain']['sampling_step'])
    nx=round((context[2]-context[0])/step)+1
    ny=round((context[3]-context[1])/step)+1
    assert (nx,ny)==(417,381) and len(terrain.data.vertices)==nx*ny
    z=array.array('f')
    for index,vertex in enumerate(terrain.data.vertices):
        pos=terrain.matrix_world@vertex.co
        assert abs(pos.x-(context[0]+(index%nx)*step))<1e-4
        assert abs(-pos.y-(context[1]+(index//nx)*step))<1e-4
        assert math.isfinite(pos.z)
        z.append(pos.z)
    if sys.byteorder!='little':z.byteswap()
    heightfile=OUT/'terrain_z_f32le.bin';heightfile.write_bytes(z.tobytes())
    def object_record(o):
        return {'name':o.name,'mesh':o.data.name if o.type=='MESH' else None,
                'matrix_world':[list(row) for row in o.matrix_world],
                'bounds_world':[list(o.matrix_world@Vector(v)) for v in o.bound_box] if o.type=='MESH' else [],
                'materials':[m.name if m else None for m in o.data.materials] if o.type=='MESH' else []}
    scenery=bpy.data.collections['IMPERIAL_NATIVE_SCENERY'].objects
    records={r['id']:r for r in receipt['scenery']}
    placements=[]
    for o in sorted(scenery,key=lambda o:o.name):
        assert o.instance_type=='COLLECTION' and o.instance_collection
        key=o.name.split('_',2);sid='_'.join(key[:2])
        record=records[sid];loc=o.matrix_world.translation
        assert abs(loc.x-record['xy'][0])<1e-4 and abs(-loc.y-record['xy'][1])<1e-4
        assert all(abs(v-1)<1e-5 for v in o.scale)
        placements.append({'id':sid,'template':o.instance_collection.name,
                           'source':record,'matrix_world':[list(row) for row in o.matrix_world]})
    assert len({r['id'] for r in placements})==825==len(records)
    templates={c.name:[object_record(o) for o in sorted(c.objects,key=lambda o:o.name) if o.type=='MESH']
               for c in bpy.data.collections if c.name.startswith('IMPERIAL_TEMPLATE_')}
    assert len(templates)==33 and all(templates.values())
    assert all(r['template'] in templates for r in placements)
    environment_names=['APPROVED_TERRAIN','APPROVED_ROAD_WATER','IMPERIAL_FLUSH_ROAD_INLAYS','BRIDGE_DETAILS']
    environment={name:[object_record(o) for o in sorted(bpy.data.collections[name].objects,key=lambda o:o.name) if o.type=='MESH']
                 for name in environment_names}
    assert all(environment.values())
    geometry={'schema':'tmb.imperial.native.geometry.v1','source_blend_sha256':SHA,'core_grid':plan['grid'],
              'context_bounds':context,'design_axes':'Blender x,-y,z; no V4 mapping',
              'architecture':{key:[object_record(o) for o in sorted(objects,key=lambda o:o.name)] for key,objects in arch.items()},
              'scenery_placements':placements,'scenery_templates':templates,'environment':environment,
              'roads':plan['roads'],'water':plan['water'],'bridges':plan['bridges'],
              'plots':plan['plots'],'approaches':plan['approaches'],'function_refs':plan['function_refs'],
              'heightfield':{'file':heightfile.name,'sha256':sha(heightfile),'shape':[ny,nx],
                             'origin_xy':context[:2],'step':step,'encoding':'row-major float32 little-endian'}}
    geomfile=OUT/'world_geometry.json';geomfile.write_text(json.dumps(geometry,separators=(',',':')))
    # The camera and world geometry stay exact. Only isolate ground surfaces
    # and bridge occluders; no architecture or tree is painted into ground.
    allowed={o.name for name in environment_names[:3] for o in bpy.data.collections[name].objects}
    rails={o.name for o in bpy.data.collections['BRIDGE_DETAILS'].objects}
    assert not (allowed & rails)
    scene=original
    old_hidden={o.name:o.hide_render for o in scene.objects}
    old_settings=(scene.render.film_transparent,scene.render.image_settings.file_format,
                  scene.render.image_settings.color_mode,scene.render.filepath,scene.render.resolution_percentage)
    width,height=scene.render.resolution_x,scene.render.resolution_y
    assert (width,height)==(4608,2688)
    scene.render.resolution_percentage=100
    def pixel(v):
        q=world_to_camera_view(scene,scene.camera,Vector(v))
        return [q.x*width,(1-q.y)*height]
    origin=pixel((0,0,0))
    axes=[[pixel(v)[i]-origin[i] for i in range(2)] for v in [(1,0,0),(0,-1,0),(0,0,1)]]
    assert abs(axes[0][0]+axes[1][0])<.02 and abs(axes[0][1]-axes[1][1])<.02
    assert abs(axes[0][1]/axes[0][0]-13/25)<.001
    scene.render.film_transparent=True;scene.render.image_settings.file_format='PNG'
    scene.render.image_settings.color_mode='RGBA'
    layers={}
    try:
        for layer,names in [('ground',allowed),('bridge_occluders',rails)]:
            for o in scene.objects:
                if o.type not in {'CAMERA','LIGHT'}:
                    o.hide_render=old_hidden[o.name] or o.name not in names
            bpy.context.view_layer.update()
            file=OUT/('raw_'+layer+'.png')
            scene.render.filepath=str(file);bpy.ops.render.render(write_still=True)
            assert file.is_file()
            layers[layer]={'raw':file.name,'sha256':sha(file),'size':[width,height],
                           'source_objects':sorted(names),'origin_px':origin,'axes_px':axes}
            print('IMPERIAL_NATIVE_SOURCE_LAYER',layer,len(names),flush=True)
    finally:
        for o in scene.objects:o.hide_render=old_hidden[o.name]
        (scene.render.film_transparent,scene.render.image_settings.file_format,
         scene.render.image_settings.color_mode,scene.render.filepath,scene.render.resolution_percentage)=old_settings
        bpy.context.view_layer.update()
    native_world={'geometry':{'file':geomfile.name,'sha256':sha(geomfile)},
                  'heightfield':geometry['heightfield'],'layers':layers,'core_grid':plan['grid'],
                  'source_architecture_meshes':11956,'source_scenery_placements':825,
                  'source_scenery_templates':33,'activation':'HOLD_SPATIAL_BINDING'}
    print('IMPERIAL_NATIVE_SOURCE_GEOMETRY',nx,ny,len(placements),flush=True)
# Named feature windows in source-local Blender x/y units. Select complete
# original mesh objects, not screen crops or the entire multi-building district.
# Real visual completeness must be checked in Godot/Chromium.
spec={
 'main_hall':('hall',(-7.65,7.65,-3.25,6.65),1.69,2,'central three-tier palace'),
 'warehouse':('logistics',(-9.25,9.25,3.4,15.5),-.01,2,'central granary hall'),
 'forge':('manufacturing',(-19,-3.2,-18.2,-4.7),-.01,2,'western workshop and furnace'),
 'residence':('residence',(-17.8,-6.25,-11.0,0.15),-.01,2,'one residential lodge'),
 'cultivation':('cultivation',(-9.25,9.25,-9.0,13.0),-.01,0,'central cultivation tower'),
 'ren_than_duong':('body_training',(-9.6,9.6,-12.2,5.0),-.01,0,'martial platform and pillars'),
 'alchemy_hall':('manufacturing',(3.2,19.5,-18.2,-4.7),-.01,0,'eastern workshop and cauldrons'),
 'mine':('mining',(-13.1,13.1,1.65,19.0),-.01,0,'central quarry entrance'),
 'linh_forest':('agroforestry',(3.15,11.9,-20.0,-8.2),-.01,0,'small original forest stand'),
 'spirit_field':('agroforestry',(-18.65,-1.55,-17.55,-8.55),-.01,0,'one lower growing bed'),
 'guidance':('guidance',None,-100,0,'single original guidance structure'),
 'gate':('gate',(-5.2,5.2,-3.6,3.6),.69,1,'central open gate span')
}
def pts(o):return [o.matrix_world@Vector(v) for v in o.bound_box]
def ext(points):
    return Vector(tuple(min(v[i] for v in points) for i in range(3))),Vector(tuple(max(v[i] for v in points) for i in range(3)))
sets={}
for kind,(zone,window,zmin,rot,label) in spec.items():
    ox,oy,oz=plan['plots'][zone]['placement']['origin'];objects=[]
    for o in arch[zone]:
        if window is None:objects.append(o);continue
        if o.name.startswith(('local review foundation','landscaped court','Imperial stone paving union')):continue
        lo,hi=ext(pts(o));a,b,c,d=window
        if lo.x>=ox+a-.025 and hi.x<=ox+b+.025 and lo.y>=oy+c-.025 and hi.y<=oy+d+.025 and lo.z>=oz+zmin-.025:objects.append(o)
    assert len(objects)>=4,(kind,'empty source module',len(objects))
    assert window is None or len(objects)<len(arch[zone]),(kind,'whole district selected')
    sets[kind]=(objects,rot,label)
    print('IMPERIAL_RUNTIME_SOURCE_MODULE',kind,len(objects),label,flush=True)
for kind,template in {'bamboo':'bamboo','peach':'blossom','rock_cluster':'rock'}.items():
    col=bpy.data.collections['IMPERIAL_TEMPLATE_'+template+'_0']
    objects=[o for o in col.objects if o.type=='MESH'];assert objects
    sets['decor:'+kind]=(objects,0,'exact R1 scenery template '+template)
# Capture the original source matrices before switching to a transient scene.
source_data={key:[(o,o.matrix_world.copy(),pts(o)) for o in objects] for key,(objects,rot,label) in sets.items()}
stage=bpy.data.scenes.new('MAP01_RUNTIME_BAKE_ONLY')
stage.world=original.world
stage.render.engine='CYCLES';stage.cycles.device='CPU';stage.cycles.samples=16
stage.cycles.use_denoising=True;stage.cycles.use_adaptive_sampling=True;stage.cycles.adaptive_threshold=.10
stage.cycles.max_bounces=4;stage.render.threads_mode='FIXED';stage.render.threads=4
stage.render.film_transparent=True;stage.render.image_settings.file_format='PNG';stage.render.image_settings.color_mode='RGBA'
stage.view_settings.view_transform=original.view_settings.view_transform
stage.view_settings.look=original.view_settings.look
stage.view_settings.exposure=original.view_settings.exposure
stage.view_settings.gamma=original.view_settings.gamma
for source in original.objects:
    if source.type=='LIGHT' and source.data.type=='SUN':
        ob=source.copy();ob.parent=None;stage.collection.objects.link(ob);ob.matrix_world=source.matrix_world.copy()
assert any(o.type=='LIGHT' for o in stage.objects)
camera=bpy.data.objects.new('R1_runtime_camera',bpy.data.cameras.new('R1_runtime_camera'))
stage.collection.objects.link(camera);camera.data.type='ORTHO';camera.data.clip_end=1000
camera.rotation_euler=rotation;stage.camera=camera
bpy.context.window.scene=stage
R=rotation.to_matrix();right=R@Vector((1,0,0));up=R@Vector((0,1,0));toward=R@Vector((0,0,1))
f=(ROOT/'factory.py').read_bytes()
assert hashlib.sha1(b'blob '+str(len(f)).encode()+b'\0'+f).hexdigest()=='9ce46f58daa4f89950585c97538e6d48e501e04c'
node=next(n for n in ast.parse(f).body if isinstance(n,ast.FunctionDef) and n.name=='sanitize_render_geometry')
exec(compile(ast.Module(body=[node],type_ignores=[]),str(ROOT/'factory.py'),'exec'),globals())
raw={'schema':'tmb.imperial.native.source.bake.v1' if NATIVE else 'tmb.imperial.runtime.bake.v1','source_blend_sha256':SHA,'source_architecture_digest':receipt['architecture_digest_before_after'],'source_mesh_count':11956,'source_scenery_count':825,'source_unchanged':False,'sites':{},'decor':{},'limits':['Closed modular visual adaptations to existing V4 footprints, not native 184x160 layout.','Spatial complete-mesh selections are candidates; visual completeness and door clearance need runtime review.','Medicine, pond, meadow and paving retain current V4 assets.']}
if NATIVE:
    raw['world']=native_world
    raw['limits']=['Native-scale source transfer, not gameplay activation.','Ground and bridge occluders are separate aligned layers. Architecture and scenery inventories preserve original coordinates; the 12 feature windows are only a subset of the source.','No V4 fit, Save rewrite, physical plot binding or runtime acceptance.']
def render_module(key,data,rotation_base,label):
    decor=key.startswith('decor:');kind=key.split(':')[-1]
    source_points=[v for o,m,points in data for v in points]
    low,high=ext(source_points)
    center=Vector(((low.x+high.x)/2,(low.y+high.y)/2,low.z))
    if decor:
        center=Vector((0,0,0));variants=[('A',0)];fit=1.;offset=(0,0);footprint=None
    elif NATIVE:
        variants=[('A',0),('B',1)];fit=1.;offset=(0,0);footprint=None
    else:
        old=base['sites'][kind]['A'];w,h=old['footprint'];offset=old['center_offset'];footprint=[w,h]
        variants=[('A',rotation_base),('B',rotation_base+1)] if kind!='gate' else [('A',1),('B',3)]
        scales=[]
        for view,r in variants:
            rot=Matrix.Rotation(-r*math.pi/2,4,'Z');a,b=ext([rot@(v-center) for v in source_points])
            scales.append(min(w*.90/max(b.x-a.x,.001),h*.90/max(b.y-a.y,.001)))
        fit=min(1.,*scales);assert fit>.025,(kind,fit)
    copies=[];matrices=[]
    for o,m,points in data:
        ob=o.copy();ob.parent=None;stage.collection.objects.link(ob);ob.matrix_world=m;copies.append(ob);matrices.append(m)
    bpy.context.view_layer.update()
    sanitize_render_geometry(copies)
    records={}
    for view,r in variants:
        rot=Matrix.Rotation(-r*math.pi/2,4,'Z')
        T=Matrix.Translation(Vector((float(offset[0]),-float(offset[1]),0)))@Matrix.Scale(fit,4)@rot@Matrix.Translation(-center)
        for ob,m in zip(copies,matrices):ob.matrix_world=T@m
        bpy.context.view_layer.update()
        points=[v for ob in copies for v in pts(ob)];a,b=ext(points)
        if footprint:
            w,h=footprint;cx,cy=offset
            assert a.x>=cx-w/2-.02 and b.x<=cx+w/2+.02 and a.y>=-cy-h/2-.02 and b.y<=-cy+h/2+.02,(kind,view,a[:],b[:],footprint)
        xx=[v.dot(right) for v in points];yy=[v.dot(up) for v in points];ppu=(25 if NATIVE else 50)*math.sqrt(2)
        N=max(256,math.ceil((max(max(xx)-min(xx),max(yy)-min(yy))*ppu+50)/64)*64);assert N<=(4096 if NATIVE else 1536),(kind,N)
        stage.render.resolution_x=N;stage.render.resolution_y=N;stage.render.resolution_percentage=100
        camera.data.ortho_scale=N/ppu
        camera.location=right*((min(xx)+max(xx))/2)+up*((min(yy)+max(yy))/2)+toward*200
        bpy.context.view_layer.update()
        def px(v):
            p=world_to_camera_view(stage,camera,Vector(v));return [p.x*N,(1-p.y)*N]
        origin=px((0,0,0));x=px((1,0,0));y=px((0,-1,0))
        proj=[[x[i]-origin[i] for i in range(2)],[y[i]-origin[i] for i in range(2)]]
        target=((25,13),(-25,13)) if NATIVE else ((50,26),(-50,26))
        assert all(abs(proj[j][i]-target[j][i])<.035 for j in range(2) for i in range(2)),proj
        assert all(2<=p[0]<=N-2 and 2<=p[1]<=N-2 for p in map(px,points)),(kind,'camera crop')
        name=('decor_'+kind if decor else kind+('_0' if view=='A' else '_1'))+'.png'
        path=OUT/('raw_'+name);stage.render.filepath=str(path);bpy.ops.render.render(write_still=True)
        records[view]={'file':name,'raw':path.name,'raw_sha256':sha(path),'anchor_raw':origin,'source_meshes':len(data),'source_names':[o.name for o,m,points in data],'source_feature':label,**({'source_origin_xyz':[center.x,-center.y,center.z]} if NATIVE else {}),'source_bounds':[list(low),list(high)],'actual_bounds':[list(a),list(b)],'fit_scale':fit,'footprint':footprint,'center_offset':list(offset),'rotation_quarters':r%4,'projection':proj}
        print('IMPERIAL_RUNTIME_BAKE',kind,view,len(data),N,round(fit,4),flush=True)
    for ob in copies:
        mesh=ob.data;bpy.data.objects.remove(ob,do_unlink=True)
        if mesh.users==0:bpy.data.meshes.remove(mesh)
    return records
for key,(objects,rot,label) in sets.items():
    r=render_module(key,source_data[key],rot,label)
    if key.startswith('decor:'):raw['decor'][key.split(':')[-1]]=r['A']
    else:raw['sites'][key]=r
    (OUT/'runtime_raw_receipt.json').write_text(json.dumps(raw,indent=2))
assert sha(SRC)==SHA
raw['source_unchanged']=True
(OUT/'runtime_raw_receipt.json').write_text(json.dumps(raw,indent=2))
print('IMPERIAL_RUNTIME_BAKE_COMPLETE',len(raw['sites']),len(raw['decor']),flush=True)
