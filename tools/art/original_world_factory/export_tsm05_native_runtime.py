"""Export exact TSM05 into the existing 2.5D World Factory native source format.
No edits to source .blend or gameplay; native projection, tiled ground,
separate compound alpha layers, sampled terrain and measured weather anchors.
Release remains HOLD until canonical routes, dynamic housing and work slots bind.
"""
import bpy,sys,math,json,hashlib,array,re,os,shutil
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
src,assembly,out,deps=map(Path,sys.argv[sys.argv.index('--')+1:])
sys.path.insert(0,str(deps))
from PIL import Image
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with Path(p).open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
receipt=json.loads((src.parent/'craft_receipt.json').read_text())
base=json.loads((assembly/'receipt.json').read_text())
RIVER='172354aa6ed6b689fec6f46a45fc5f5e625fb71cc28613135940925a016a34fb'
FINAL='3495e5c6b39578d3e83ddf09054a459ce4c26457e1bcafc55b40d6ef5729dfe2'
final=src.name=='TSM_G1_FINAL_BEAUTY_CANDIDATE.blend'
river=final or src.name=='TSM_G1_IMPERIAL_GRID_JX3D_RIVER_CANDIDATE.blend'
assert receipt['master_sha256']==sha(src)==(FINAL if final else RIVER if river else '4fdf90f717686f1dc69b181955f12c4b4f622ed1740be68c1f21f8aab345a334')
assert base['master_sha256']=='918a165e8f6c02c9f7412711b87c3c28ca19332bbfa19af8d6bfd511f3c4a13d'
if final:
    assert receipt['revision']=='G1_FINAL_BEAUTY_REVIEW' and receipt['source_artifact']==17899783254
    assert receipt['river']['width']==26 and receipt['terrain_z']==-.23
elif river:
    assert receipt['revision']=='TSM_G1_IMPERIAL_GRID_JX3D_RIVER_SOURCE_CANDIDATE' and receipt['r1_xy_restored'] and receipt['candidate_placement_not_authority']
    assert receipt['site_base_z']==0 and not receipt['height_rework'] and receipt['river_visual_only'] and not receipt['exterior_ponds']
else:
    assert base['master_sha256']==receipt['source_sha256']
assert bpy.app.version[:3]==(5,3,0)
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
sc=bpy.context.scene;vl=bpy.context.view_layer;vl.update()
sites={o.name:o for o in sc.objects if o.name.startswith('SITE_')}
assert len(sites)==13
for name,o in sites.items():
    lock=receipt['locked_sites_candidate' if river else 'locked_sites'][name]
    assert o['input_sha256']==lock['sha'] and [list(r) for r in o.matrix_world]==lock['matrix']
    if river and not final:
        original=receipt['locked_sites_original'][name]
        assert original['sha']==lock['sha'] and original['collection']==lock['collection']==o.instance_collection.name
        assert original['matrix'][:2]==lock['matrix'][:2] and abs(o.location.z)<1e-6
plan=json.loads(Path(__file__).with_name('total_sect_masterplan_tsm01.json').read_text())
assert len(plan['sites'])==13
cam=sc.objects['whole sect game projection'];sc.camera=cam
# Preserve exact camera rotation and center; higher resolution than beauty
# evidence. Match existing native game convention x=+25,y=+13 per unit.
W,H=6144,3456
sc.render.resolution_x=W;sc.render.resolution_y=H;sc.render.resolution_percentage=100
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA'
sc.render.film_transparent=not final
sc.render.use_border=False;sc.render.use_crop_to_border=False
sc.cycles.samples=16 if final else 24;sc.cycles.device='CPU';sc.cycles.use_denoising=True
vl.update()
def pixel(v):
    p=world_to_camera_view(sc,cam,Vector(v))
    return Vector((p.x*W,(1-p.y)*H))
origin=pixel((0,0,0));ax=pixel((1,0,0))-origin;ay=pixel((0,-1,0))-origin;az=pixel((0,0,1))-origin
assert ax.x>0 and az.y<0 and abs(ax.y/ax.x-13/25)<.001 and abs(ax.x+ay.x)<.01 and abs(ax.y-ay.y)<.01
factor=25/ax.x
def native(p):
    return [(p[0]-origin.x)*factor,(p[1]-origin.y)*factor]
def file_rec(p,rect):
    return {'file':p.name,'sha256':sha(p),'rect':list(rect)}
manifest={'schema':'tmb.map01.tsm05.native_candidate.v1','activation':'HOLD_CANONICAL_SPATIAL_BINDING','source_run':51918848457 if final else 51763803785 if river else 51694734502,
 'source_sha256':sha(src),'source_lock':base['lock'],'blender':bpy.app.version_string,
 'extent':[360,340],'size':[W,H],'origin_px':list(origin),'axes_px':[list(ax),list(ay),list(az)],'pixel_to_world':factor,
 'ground':[],'compounds':[],'roads':[],'water':[],'lanterns':[],'blossoms':[],'bridges':[],
 'hold':['paid_residence_and_expansion','canonical_gate_to_door_routes','producer_worker_slots','forge_open_roof_and_field_states','actor_occlusion_and_save_placement_parity']}
if river:
    manifest['review_scope']='G1_FINAL_BEAUTY_PRESENTATION_ONLY' if final else 'G1_RIVER_PRESENTATION_ONLY'
    manifest['source_receipt_sha256']=sha(src.parent/'craft_receipt.json')
    manifest['river_artwork']=receipt['river']
    manifest['locked_site_matrices']={k.removeprefix('SITE_'):v['matrix'] for k,v in receipt['locked_sites_candidate'].items()}
    manifest['hold']+=['canonical_528_residence_plot_mapping','canonical_188_producer_geometry_mapping','five_existing_route_holds','release_rights_unverified']
def write():
    (out/'manifest.json').write_text(json.dumps(manifest,indent=2,ensure_ascii=False))
def render(path,box=None):
    if box:
        x0,y0,x1,y1=box
        # Keep full-frame pixel origin; Blender internally rounds normalized borders.
        # Render a padded region and crop exact integer pixels with Pillow afterwards.
        sc.render.use_border=True;sc.render.use_crop_to_border=False
        sc.render.border_min_x=max(0,x0-2)/W;sc.render.border_max_x=min(W,x1+2)/W
        sc.render.border_min_y=1-min(H,y1+2)/H;sc.render.border_max_y=1-max(0,y0-2)/H
    else:
        sc.render.use_border=False;sc.render.use_crop_to_border=False
    sc.render.filepath=str(path)
    bpy.ops.render.render(write_still=True)
    assert path.exists()
    if box:
        # Do not pad a rounded cropped render (would shift source registration).
        with Image.open(path) as im:
            assert im.size==(W,H),(path.name,im.size)
            exact=im.convert('RGBA').crop(box)
        exact.save(path)
def tile(image,kind):
    rows=[]
    for y in range(0,H,1024):
        for x in range(0,W,1024):
            r=(x,y,min(x+1024,W),min(y+1024,H))
            im=image.crop(r)
            if not im.getchannel('A').getbbox():continue
            p=out/f'{kind}_{x//1024}_{y//1024}.png';im.save(p)
            rows.append(file_rec(p,[x,y,im.width,im.height]))
    return rows
# Exact common roads from assembly receipt, coordinates use native y=-Blender y.
for row in base['road_regions']+[{'name':'central plaza','bounds':base['plaza_bounds']}]:
    x0,x1,y0,y1=row['bounds']
    if river and row['name']=='central plaza':x0,x1,y0,y1=-18.4,18.4,-75,-12
    manifest['roads'].append({'id':row['name'],'rect':[x0,-y1,x1-x0,y1-y0]})
# Sample the actual common ground (including GN modifier input mesh, no plant
# raycasts). Native heightfield is terrain support only, NOT a walkability grid.
ground=next(o for o in sc.objects if o.name.startswith('continuous terraced common terrain'))
if river:
    # Actual flattened source mesh, not vegetation GN ray hits. This is
    # visual support only; original canonical terrain stays untouched.
    zs=[(ground.matrix_world@v.co).z for v in ground.data.vertices]
    assert zs and max(zs)-min(zs)<1e-5 and abs(zs[0]-receipt['terrain_z'])<1e-5
    heights=array.array('f',[zs[0]])*(361*341)
else:
    g=ground.evaluated_get(bpy.context.evaluated_depsgraph_get())
    inv=g.matrix_world.inverted();ray=inv.to_3x3()@Vector((0,0,-1))
    heights=array.array('f')
    for j in range(341):
        for i in range(361):
            x=max(-179.999,min(179.999,i-180));y=max(-169.999,min(169.999,170-j))
            hit,co,normal,index=g.ray_cast(inv@Vector((x,y,80)),ray)
            assert hit,(x,y)
            heights.append((g.matrix_world@co).z)
if sys.byteorder!='little':heights.byteswap()
hp=out/'terrain.f32';hp.write_bytes(heights.tobytes())
manifest['heightfield']={'file':hp.name,'sha256':sha(hp),'shape':[361,341],'origin':[-180,-170],'step':1.0}
# Source-derived weather surfaces and light points. Exact planar mesh face
# polygons only; never infer a lake from pixels or flood a footprint.
depsgraph=bpy.context.evaluated_depsgraph_get()
for inst in depsgraph.object_instances:
    o=inst.object
    if o.type!='MESH' or not inst.show_self or o.hide_render:continue
    name=o.original.name.lower();matnames=[m.name.lower() if m else '' for m in o.data.materials]
    if not any(k in name or any(k in m for m in matnames) for k in ('water','pond','lake','canal','lantern','lamp','blossom')):continue
    m=inst.matrix_world.copy()
    if not o.data.vertices:continue
    points=[m@v.co for v in o.data.vertices]
    lo=Vector(tuple(min(p[i] for p in points) for i in range(3)))
    hi=Vector(tuple(max(p[i] for p in points) for i in range(3)))
    center=(lo+hi)*.5
    if not (-180<=center.x<=180 and -170<=center.y<=170 and -2<=center.z<=80):continue
    if any(k in name for k in ('lantern','lamp')) and any(k in name or any(k in v for v in matnames) for k in ('glass','paper','flame','emiss')):
        manifest['lanterns'].append({'id':o.original.name,'xyz':[center.x,-center.y,center.z]})
    if 'blossom' in name and hi.z-lo.z>1:
        manifest['blossoms'].append({'id':o.original.name,'xyz':[center.x,-center.y,center.z],'radius':max(hi.x-lo.x,hi.y-lo.y)*.5,'height':hi.z-lo.z})
    if hi.z-lo.z>.15 or max(hi.x-lo.x,hi.y-lo.y)<.5:continue
    # A planar water mesh may be triangulated; recover boundary loops by
    # counting top-face edges and ordering the single closed outer ring.
    faces=[]
    for poly in o.data.polygons:
        mat=matnames[poly.material_index] if poly.material_index<len(matnames) else ''
        water_material=any(k in mat for k in ('water','pond','lake','canal'))
        water_name=any(k in name for k in ('water surface','pond water','lake water','canal water'))
        if not (water_material or water_name):continue
        vs=list(poly.vertices)
        if len(vs)>=3 and max(points[i].z for i in vs)-min(points[i].z for i in vs)<.08:
            faces.append(vs)
    if not faces:continue
    from collections import Counter,defaultdict
    edges=Counter(tuple(sorted((a,b))) for f in faces for a,b in zip(f,f[1:]+f[:1]))
    adj=defaultdict(list)
    for (a,b),count in edges.items():
        if count==1:adj[a].append(b);adj[b].append(a)
    if len(adj)<3 or any(len(v)!=2 for v in adj.values()):continue
    start=min(adj);ring=[start];prev=-1;cur=start
    for _ in range(len(adj)):
        nxt=next(v for v in adj[cur] if v!=prev)
        if nxt==start:break
        if nxt in ring:break
        ring.append(nxt);prev,cur=cur,nxt
    if nxt!=start or len(ring)!=len(adj):continue
    poly=[[points[i].x,-points[i].y] for i in ring]
    z=sum(points[i].z for i in ring)/len(ring)
    area=abs(sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(poly,poly[1:]+poly[:1])))*.5
    if area<.25:continue
    manifest['water'].append({'id':o.original.name,'polygon':poly,'levels':[[min(p[1] for p in poly),z],[max(p[1] for p in poly),z]]})
# Source inventory, no synthetic anchors. Consumers still verify masks and
# occluders before activating rain, foliage or light overlays.
manifest['water']=manifest['water'][:120];manifest['lanterns']=manifest['lanterns'][:160];manifest['blossoms']=manifest['blossoms'][:160]
write()
# Final LOCK is a single full-resolution source bake, with original shadows.
# Reuse the existing thirteen source-registered alpha pick layers, no
# material re-render per compound, no old scenery painted into the atlas.
if final:
    prior_root=Path(os.environ['TMB_G1_PREVIOUS_NATIVE'])
    prior_path=prior_root/'manifest.json'
    assert sha(prior_path)=='be288a3949b24233199d50e3907661a2ba0512a6c583798c6a8706f91966a2a5'
    prior=json.loads(prior_path.read_text())
    assert prior['source_sha256']==RIVER and prior['review_scope']=='G1_RIVER_PRESENTATION_ONLY'
    assert prior['locked_site_matrices']==manifest['locked_site_matrices']
    old_origin=Vector(prior['origin_px'])
    ratio=ax.x/prior['axes_px'][0][0]
    for current,previous in zip((ax,ay,az),prior['axes_px']):
        assert (current-Vector(previous)*ratio).length<.012
    for row in prior['compounds']:
        key=row['key'];site=sites['SITE_'+key]
        assert row['source_sha256']==site['input_sha256']
        p=prior_root/row['file'];assert sha(p)==row['sha256']
        shutil.copyfile(p,out/p.name)
        x,y,w,h=row['rect']
        rect=[origin.x+(x-old_origin.x)*ratio,origin.y+(y-old_origin.y)*ratio,w*ratio,h*ratio]
        manifest['compounds'].append(dict(row,rect=rect))
    assert len(manifest['compounds'])==13
    manifest['render_mode']='EXACT_BEAUTY_ATLAS_WITH_REGISTERED_PICK_MASKS'
    manifest['approved_beauty_sha256']=receipt['render_sha256']
    manifest['pick_mask_source_artifact']=17843495026
    manifest['pick_mask_projection_ratio']=ratio
    manifest['pick_mask_projection_max_error_px']=max((current-Vector(previous)*ratio).length for current,previous in zip((ax,ay,az),prior['axes_px']))
    manifest['approved_camera_overview']={'center_world':[(W/2-origin.x)*factor,(H/2-origin.y)*factor],'zoom':1280/(W*factor)}
    tmp=out/'_final_full.png';render(tmp)
    with Image.open(tmp) as im:
        assert im.size==(W,H)
        manifest['parity']=tile(im.convert('RGBA'),'parity')
    tmp.unlink()
    manifest['ground']=manifest['parity']
    manifest['status']='EXPORTED_CANDIDATE_NOT_GAMEPLAY_ACTIVE'
    write()
    print('G1_FINAL_NATIVE_ATLAS_EXPORTED',len(manifest['ground']),len(manifest['compounds']),flush=True)
    sys.exit(0)

# Render full high-resolution parity image once and ground/common layer once.
# Preserve native master appearance; no stretching of the 1280 beauty image.
tmp=out/'_full.png';render(tmp)
with Image.open(tmp) as im:
    assert im.size==(W,H)
    manifest['parity']=tile(im.convert('RGBA'),'parity')
tmp.unlink()
hidden={o.name:o.hide_render for o in sc.objects}
for o in sites.values():o.hide_render=True
tmp=out/'_common.png';render(tmp)
with Image.open(tmp) as im:
    assert im.size==(W,H);manifest['ground']=tile(im.convert('RGBA'),'ground')
tmp.unlink()
# Compound layers are transparent and registered in exact same projection.
# Crop generously based on full measured instance bounds; no flattening all
# site art into one screenshot. Ground/road geometry stays in its own layer.
for o in sc.objects:
    if o.type not in {'LIGHT','CAMERA'}:o.hide_render=True
for name,site in sites.items():
    site.hide_render=False;vl.update()
    # Collection instances including source children. Derivative bounds only.
    ext=[]
    for member in site.instance_collection.all_objects:
        if member.type!='MESH' or member.hide_render:continue
        for corner in member.bound_box:
            p=site.matrix_world@member.matrix_world@Vector(corner)
            ext.append(pixel(p))
    assert ext,name
    x0=max(0,math.floor(min(v.x for v in ext))-12);x1=min(W,math.ceil(max(v.x for v in ext))+12)
    y0=max(0,math.floor(min(v.y for v in ext))-12);y1=min(H,math.ceil(max(v.y for v in ext))+12)
    assert x1>x0 and y1>y0,name
    key=name.removeprefix('SITE_')
    p=out/f'site_{key}.png';render(p,(x0,y0,x1,y1))
    with Image.open(p) as im:
        assert im.size==(x1-x0,y1-y0),(name,im.size,(x1-x0,y1-y0))
        assert im.getchannel('A').getbbox(),name
    q=next(x for x in plan['sites'] if x['key']==key)
    xy=site.matrix_world.translation
    if river:assert abs(xy.x-q['x'])<1e-5 and abs(xy.y-q['y'])<1e-5 and abs(xy.z)<1e-5
    manifest['compounds'].append({'key':key,'source_sha256':site['input_sha256'],'file':p.name,'sha256':sha(p),
      'rect':[x0,y0,x1-x0,y1-y0],'xyz':[xy.x,-xy.y,xy.z],'footprint':[q['w'],q['h']],
      'south_boundary':[xy.x,-xy.y+q['h']/2],'depth':xy.x-xy.y})
    site.hide_render=True;write()
assert len(manifest['compounds'])==13 and sha(src)==manifest['source_sha256']
manifest['status']='EXPORTED_CANDIDATE_NOT_GAMEPLAY_ACTIVE'
write()
print('TSM05_NATIVE_SOURCE_EXPORTED',len(manifest['ground']),len(manifest['compounds']),len(manifest['water']),len(manifest['lanterns']),flush=True)
