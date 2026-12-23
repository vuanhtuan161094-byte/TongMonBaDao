"""Offline source-bound environment prefab candidates. Never writes to Godot."""
import bpy, sys, json, hashlib, math, re, traceback
from pathlib import Path
from mathutils import Vector, Matrix
root,out=map(Path,sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
def sha(p):
    h=hashlib.sha256()
    with open(p,'rb') as f:
        for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
    return h.hexdigest()
files=[p for p in root.rglob('*') if p.is_file() and p.suffix.lower() in ('.glb','.blend')]
inventory=[{'path':str(p.relative_to(root)),'sha256':sha(p),'bytes':p.stat().st_size} for p in files]
by_hash={v['sha256']:root/v['path'] for v in inventory}
receipts={}
for p in root.rglob('*.json'):
    if p.name not in ('source_receipt.json','review_receipt.json'):continue
    try:
        x=json.loads(p.read_text())
        if isinstance(x,list):
            for r in x:
                if isinstance(r,dict) and r.get('id'):
                    receipts.setdefault(r['id'],[]).append(r)
    except Exception:pass
status={}
templates={}
def bounds(obs):
    vs=[o.matrix_world@Vector(v) for o in obs for v in o.bound_box]
    return Vector(tuple(min(v[i] for v in vs) for i in range(3))),Vector(tuple(max(v[i] for v in vs) for i in range(3)))
def get_file(code,ext):
    for r in receipts.get(code,[]):
        for k in ('sha256','blend_sha256','source_sha256'):
            p=by_hash.get(r.get(k))
            if p and p.suffix.lower()==ext:return p
    return None
def make_template(key,obs,p):
    if not obs:raise RuntimeError('No verified mesh selection')
    bpy.context.view_layer.update()
    lo,hi=bounds(obs); center=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
    c=bpy.data.collections.new('ASSET_'+key)
    for o in obs:
        n=o.copy();n.data=o.data;n.parent=None;n.matrix_world=Matrix.Translation(-center)@o.matrix_world
        c.objects.link(n)
    c.use_fake_user=True
    templates[key]=(c,hi-lo)
    status[key]={'state':'SOURCE_MESH','file':str(p.relative_to(root)),'sha256':sha(p),'mesh_names':[o.name for o in obs],'size':list(hi-lo)}
def glb(code,parts):
    p=get_file(code,'.glb')
    if not p:
        for key,_ in parts:status[key]={'state':'HOLD','reason':code+' verified GLB missing'}
        return
    sc=bpy.context.scene
    before=set(bpy.data.objects)
    try:
        bpy.ops.import_scene.gltf(filepath=str(p))
        obs=[o for o in set(bpy.data.objects)-before if o.type=='MESH']
        for key,patterns in parts:
            sel=[o for o in obs if not patterns or any(o.name==s or o.name.startswith(s+'.') for s in patterns)]
            try:make_template(key,sel,p)
            except Exception as e:status[key]={'state':'HOLD','reason':str(e),'available':[o.name for o in obs]}
    except Exception as e:
        for key,_ in parts:status[key]={'state':'HOLD','reason':str(e)}
    finally:
        for o in list(set(bpy.data.objects)-before):
            if not any(c.name.startswith('ASSET_') for c in o.users_collection):
                bpy.data.objects.remove(o,do_unlink=True)
def gv(code):
    p=get_file(code,'.blend')
    if not p:status[code]={'state':'HOLD','reason':'verified blend missing'};return
    try:
        with bpy.data.libraries.load(str(p),link=False) as (s,t):
            t.scenes=list(s.scenes)
        scene=next((s for s in t.scenes if s and any(o.type=='MESH' for o in s.objects)),None)
        if not scene:raise RuntimeError('No scene meshes')
        obs=[o for o in scene.objects if o.type=='MESH' and not o.hide_render and not o.name.startswith('REVIEW_GROUND')]
        excluded=[o.name for o in scene.objects if o.name.startswith('REVIEW_GROUND')]
        make_template(code,obs,p)
        status[code]['excluded_review_only']=excluded
        if max(templates[code][1].x,templates[code][1].y)>=100:raise RuntimeError('Review-stage extent still present')
        status[code]['state']='SOURCE_ASSEMBLY'
        # Retain source scene data; never save over input.
    except Exception as e:
        templates.pop(code,None)
        status[code]={'state':'HOLD','reason':str(e)}
glb('EM01',[('FLAGSTONE',['Flagstones'])])
glb('EM02',[('DRY_GROUND',['Source dry ground — static color bake'])])
glb('EM03',[(n.upper().replace(' PALETTE',''),[n+' trunk and branches',n+' canopy']) for n in ['Oak','Willow palette','Maple','Blossom']])
glb('EM04',[('GARDEN',[])])
glb('EM05',[('ORCHARD',[])])
glb('EM06',[('STORE',[])])
glb('EM07',[('ACADEMY',[]),('ACADEMY_ENTRANCE',['Minh Duc Thu Vien · entrance']),('ACADEMY_HALL',['Minh Duc Thu Vien · reading hall']),('CLOISTER',['Minh Duc Thu Vien · cloister'])])
glb('EM08',[('COTTAGE',[])])
glb('EM09',[('WELL',[])])
glb('EM10',[('CARTWRIGHT',[]),('WORKSHOP',['Cartwright · workshop']),('OPEN_BARN',['Cartwright · open barn'])])
glb('EM11',[('BRIDGE',[])])
glb('EM12',[('PROP_GROUP',[])])
glb('AM01',[('JX_WORKSHOP',[])])
glb('AM02',[('JX_ACADEMY',[])])
glb('AM03',[('JX_RUIN',[])])
for c in ['GV01','GV02','GV03','GV04','GV05']:gv(c)
# Only use explicitly named source collection, never entire map as one prop.
for p in files:
    if p.name!='GOLDEN_R12.blend':continue
    try:
        with bpy.data.libraries.load(str(p),link=False) as (s,t):
            names=[n for n in s.collections if n=='AG05_JX_HERB_PLOT' or n.startswith('AG05_JX_HERB_PLOT.')]
            t.collections=names
        for c in t.collections:
            if c:
                obs=[o for o in c.all_objects if o.type=='MESH']
                if obs:make_template('HERB_PLOT',obs,p);break
    except Exception as e:status['HERB_PLOT']={'state':'HOLD','reason':str(e)}
status.setdefault('HERB_PLOT',{'state':'HOLD','reason':'named collection not found; no invented crop/mesh'})
# Recipes are new compositions, not new assets. Coordinates relative to local prefab center.
# missing required distinct objects remain HOLD even if a partial composition is renderable.
def item(k,x,y,w,h=None,r=0):return [k,x,y,w,h or w,r]
recipes={
'LC01':('Oak courtyard',[item('GV05',0,0,12)],['bench']),
'LC02':('Bamboo garden',[item('GV02',0,0,10),item('GARDEN',-7,2,5)],['bamboo']),
'LC03':('Pond garden',[item('BRIDGE',0,0,3,9),item('WILLOW',-6,3,4),item('GV04',6,2,5)],['pond']),
'LC04':('Blossom garden',[item('GARDEN',0,0,12,8),item('BLOSSOM',-4.5,3,4),item('BLOSSOM',4.5,3,4),item('GV02',0,-4.5,11,3)],[]),
'LC05':('Ceremonial court',[item('FLAGSTONE',0,0,14,12),item('GV01',0,-9,8,4),item('BLOSSOM',-9,4,4),item('BLOSSOM',9,4,4)],['incense','lantern','FL02']),
'LC06':('Cloister garden',[item('ACADEMY',0,2,15,13),item('GARDEN',0,-6,10,4)],[]),
'LC07':('Logistics yard',[item('STORE',-5,4,7,5),item('PROP_GROUP',6,-3,5,3),item('OPEN_BARN',6,5,7,5)],['crate']),
'LC08':('Herb garden',[item('HERB_PLOT',-4,0,6,5),item('HERB_PLOT',4,0,6,5),item('WELL',0,-5,2),item('COTTAGE',0,6,6,5)],[]),
'LC09':('Mining yard',[item('GV04',0,5,12,7),item('WORKSHOP',-5,-3,6,5),item('PROP_GROUP',5,-4,5,3)],['ore','mine entrance']),
'LC10':('Rest garden',[item('COTTAGE',0,3,8,7),item('GARDEN',0,-3,10,4),item('MAPLE',-5,2,4),item('GV02',0,-6,9,3)],['bench']),
'LC11':('Mountain trail',[item('GV01',0,-3,10,6),item('GV04',0,4,12,8),item('GV02',0,-8,7,4)],[]),
'LC12':('Entrance courtyard',[item('ACADEMY_ENTRANCE',0,3,8,5),item('FLAGSTONE',0,-4,10,7),item('BLOSSOM',-7,-2,3),item('BLOSSOM',7,-2,3)],['wall','lantern']),
'FB01':('Sect gate',[item('FLAGSTONE',0,-3,14,10),item('BLOSSOM',-9,0,4),item('BLOSSOM',9,0,4)],['exact sect gate']),
'FB02':('Main hall',[item('FLAGSTONE',0,-3,20,12),item('CLOISTER',-12,3,5,12,90),item('CLOISTER',12,3,5,12,90),item('GV01',0,-12,8,4)],['exact imperial main hall','incense']),
'FB03':('Cultivation',[item('JX_ACADEMY',0,5,15,8),item('FLAGSTONE',0,-5,13,10)],['cultivation formation']),
'FB04':('Body training',[item('ACADEMY_HALL',0,6,11,6),item('FLAGSTONE',0,-3,14,10)],['dummy','weapon rack']),
'FB05':('Alchemy',[item('JX_WORKSHOP',0,4,12,8),item('WELL',-7,-4,2),item('HERB_PLOT',5,-4,5,4)],['alchemy furnace','drying rack']),
'FB06':('Forge',[item('JX_WORKSHOP',0,5,13,8),item('STORE',-9,-4,6,5),item('PROP_GROUP',6,-4,6,4)],['exact forge furnace','anvil']),
'FB07':('Spirit field',[item('HERB_PLOT',x,y,6,5) for x in [-7,0,7] for y in [-4,3]]+[item('COTTAGE',-9,9,6,5),item('WELL',9,9,2)],['irrigation channel']),
'FB08':('Spirit forest',[item('OAK',-6,4,6),item('OAK',4,6,6),item('MAPLE',6,-4,5),item('GV02',0,0,8,5),item('COTTAGE',-8,-5,5,4)],['exact conifer','bamboo']),
'FB09':('Mine',[item('GV04',0,6,14,8),item('WORKSHOP',-5,-4,7,5),item('PROP_GROUP',5,-4,6,4)],['exact mine entrance','ore']),
'FB10':('Warehouse',[item('STORE',-6,4,8,6),item('STORE',6,4,8,6),item('PROP_GROUP',0,-5,6,3)],['crate']),
'FB13':('Residence',[item('COTTAGE',-6,4,7,6),item('COTTAGE',6,4,7,6),item('WELL',0,-4,2),item('GARDEN',0,-8,8,4)],[]),
'FB14':('Medicine',[item('ACADEMY_HALL',0,5,12,6),item('COTTAGE',-8,-3,6,5),item('HERB_PLOT',6,-3,6,4),item('WELL',0,-7,2)],['medical-specific props']),
'FB15':('Guidance',[item('ACADEMY_ENTRANCE',0,4,8,5),item('FLAGSTONE',0,-3,12,8)],['exact guidance architecture']),
}
def instantiate(sc,key,x,y,w,h,rot):
    c,dim=templates[key]
    o=bpy.data.objects.new(key,None);sc.collection.objects.link(o)
    o.instance_type='COLLECTION';o.instance_collection=c
    # Uniform fit within requested footprint, no distortion.
    a=math.radians(rot); dx=abs(math.cos(a))*dim.x+abs(math.sin(a))*dim.y; dy=abs(math.sin(a))*dim.x+abs(math.cos(a))*dim.y
    factor=min(w/max(dx,.001),h/max(dy,.001))
    o.scale=(factor,)*3;o.rotation_euler.z=math.radians(rot);o.location=(x,y,0)
    return o,dim.z*factor
def stage(sc,ext):
    # Neutral presentation surface only; not a new production asset.
    m=bpy.data.meshes.new('REVIEW_STAGE');s=ext*1.3
    m.from_pydata([(-s,-s,-.03),(s,-s,-.03),(s,s,-.03),(-s,s,-.03)],[],[(0,1,2,3)]);m.update()
    ob=bpy.data.objects.new('REVIEW_STAGE',m);sc.collection.objects.link(ob)
    mat=bpy.data.materials.get('Neutral review only') or bpy.data.materials.new('Neutral review only');mat.diffuse_color=(.32,.36,.32,1);m.materials.append(mat)
    sc.world=bpy.data.worlds.new(sc.name+'_world');sc.world.use_nodes=True;sc.world.node_tree.nodes['Background'].inputs[0].default_value=(.35,.39,.43,1);sc.world.node_tree.nodes['Background'].inputs[1].default_value=.6
    light=bpy.data.lights.new('Sun','SUN');light.energy=2.5;o=bpy.data.objects.new('Sun',light);sc.collection.objects.link(o);o.rotation_euler=(.50,-.4,-.5)
    cam=bpy.data.cameras.new('Camera');cam.type='ORTHO'
    o=bpy.data.objects.new('Camera',cam);sc.collection.objects.link(o)
    # Fit actual source-instance geometry, not planned extents or studio ground.
    bpy.context.view_layer.update()
    points=[]
    for inst in sc.collection.objects:
        if inst.instance_type!='COLLECTION' or not inst.instance_collection:continue
        for obj in inst.instance_collection.all_objects:
            if obj.type=='MESH':
                points.extend(inst.matrix_world@obj.matrix_world@Vector(v) for v in obj.bound_box)
    if not points:raise RuntimeError('No renderable source instance bounds')
    direction=Vector((0.72,-1.3,1.12)).normalized()
    q=(-direction).to_track_quat('-Z','Y')
    local=[q.inverted()@v for v in points]
    lo=Vector(tuple(min(v[i] for v in local) for i in range(3)))
    hi=Vector(tuple(max(v[i] for v in local) for i in range(3)))
    center=q@((lo+hi)/2)
    o.location=center+direction*max(30,ext*3)
    o.rotation_euler=q.to_euler()
    cam.ortho_scale=max(hi.x-lo.x,(hi.y-lo.y)*960/720)*1.18
    cam.clip_end=max(1000,ext*10)
    sc.camera=o
    sc.render.engine='CYCLES';sc.cycles.samples=24;sc.cycles.use_denoising=True
    sc.render.resolution_x=960;sc.render.resolution_y=720;sc.render.resolution_percentage=100
    sc.render.image_settings.file_format='PNG'
records=[]
for code,(name,items,missing) in recipes.items():
    sc=bpy.data.scenes.new(code+'_'+name);bpy.context.window.scene=sc
    placed=[];unresolved=list(missing)
    for k,x,y,w,h,r in items:
        if k not in templates:unresolved.append(k);continue
        o,ht=instantiate(sc,k,x,y,w,h,r);placed.append({'asset':k,'position':[x,y,0],'scale':o.scale.x,'height':ht})
    rec={'id':code,'name':name,'placed':placed,'missing':sorted(set(unresolved)),'status':'PARTIAL' if unresolved else 'CANDIDATE','rendered':False}
    records.append(rec)
    if placed:
        ext=max(max(abs(x)+w/2,abs(y)+h/2) for k,x,y,w,h,r in items)+2
        stage(sc,ext)
        sc.render.filepath=str(out/(code+'.png'))
        try:
            bpy.ops.render.render(write_still=True)
            rec['rendered']=True;rec['image_sha256']=sha(out/(code+'.png'))
        except Exception as e:rec['render_error']=str(e)
    (out/'receipt.json').write_text(json.dumps({'status':'REVIEW_CANDIDATES_NOT_LOCKED','inventory':inventory,'assets':status,'prefabs':records,'limits':['No Godot changes','No exact Imperial or Golden A/B/C unless source available','No proxy mesh for missing components','Source assembly is not individual prop']},indent=2))
if not any(r['rendered'] for r in records):raise RuntimeError('No actual rendered candidates')
# Pack only the new candidate scene, preserve original masters.
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(out/'TMB_MODULAR_ENVIRONMENT_CANDIDATES.blend'))
print('MODULAR_FACTORY_RENDERED',sum(r['rendered'] for r in records),flush=True)
