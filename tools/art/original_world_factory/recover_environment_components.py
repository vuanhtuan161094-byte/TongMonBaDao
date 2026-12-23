"""Recover reusable source collections without rendering or changing any source master.
Run one Blender process per input master; preserve mesh datablocks and material dependencies.
"""
import bpy, json, sys, hashlib, re, math
from pathlib import Path
from mathutils import Matrix, Vector

src,out,source_id= sys.argv[sys.argv.index('--')+1:]
src,out=Path(src),Path(out)
out.mkdir(parents=True,exist_ok=True)
def digest(p):
    h=hashlib.sha256()
    with open(p,'rb') as f:
        for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
    return h.hexdigest()
source_sha=digest(src)
if src.suffix.lower()=='.blend':
    bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False)
else:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(src))
bpy.context.view_layer.update()
# Only exclude named review infrastructure, never an inferred landscape component.
def review(o):
    return o.name.upper().startswith(('REVIEW_GROUND','REVIEW_STAGE','STUDIO_GROUND','STUDIO_BACKDROP'))
source_objects=list(bpy.data.objects)
source_collections=list(bpy.data.collections)
meshes=[o for o in source_objects if o.type=='MESH' and not review(o)]
asset_collections=[]
manifest={'source_id':source_id,'source_name':src.name,'source_sha256':source_sha,
          'blender':bpy.app.version_string,'source_mesh_objects':len(meshes),
          'excluded_review_objects':[o.name for o in source_objects if review(o)],
          'source_collections':[{'name':c.name,'objects':len(c.all_objects)} for c in source_collections],
          'assets':[],'holds':[],'materials':[],'source_inventory':[]}
used_materials=set()
def mesh_ok(o):
    # Retain dependent assemblies as intact collections; do not pretend
    # detaching a constrained/modified object preserves appearance.
    return not (o.constraints or o.modifiers or o.animation_data or o.data.shape_keys)
def make_asset(name,objects,kind):
    if not objects:return
    pts=[o.matrix_world@Vector(v) for o in objects for v in o.bound_box]
    if not pts:return
    lo=Vector(tuple(min(v[i] for v in pts) for i in range(3)))
    hi=Vector(tuple(max(v[i] for v in pts) for i in range(3)))
    if not all(math.isfinite(v) for v in [*lo,*hi]):return
    pivot=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
    label=source_id+'__'+name
    c=bpy.data.collections.new(label)
    c.use_fake_user=True
    for o in objects:
        n=o.copy()
        n.parent=None
        n.matrix_world=Matrix.Translation(-pivot)@o.matrix_world
        n.hide_render=False
        c.objects.link(n)
        for slot in n.material_slots:
            if slot.material:used_materials.add(slot.material)
    c.asset_mark()
    c.asset_data.description='Recovered source '+kind+'; original geometry/materials, base-center pivot; '+source_id
    c['source_sha256']=source_sha
    c['source_kind']=kind
    c['source_pivot']=list(pivot)
    asset_collections.append(c)
    manifest['assets'].append({'collection':c.name,'kind':kind,'source_objects':[o.name for o in objects],
        'source_pivot':list(pivot),'size':list(hi-lo),'mesh_datablocks':[o.data.name for o in objects],
        'materials':sorted({s.material.name for o in objects for s in o.material_slots if s.material})})
# Inventory everything; deduplicate genuinely linked mesh data with matching
# object-level material slots and scale. No destructive mesh separation.
seen={}
for o in sorted(meshes,key=lambda o:o.name):
    mats=tuple(s.material.name if s.material else '' for s in o.material_slots)
    scale=tuple(round(v,6) for v in o.matrix_world.to_scale())
    row={'name':o.name,'mesh':o.data.name,'vertices':len(o.data.vertices),'polygons':len(o.data.polygons),
         'materials':list(mats),'world_matrix':[list(v) for v in o.matrix_world],
         'collections':[c.name for c in o.users_collection]}
    manifest['source_inventory'].append(row)
    if not mesh_ok(o):
        manifest['holds'].append({'object':o.name,'reason':'dependent modifiers/constraints/animation/shape keys; retain in original master'})
        continue
    key=(o.data.name,mats,scale)
    if key in seen:
        row['shared_asset']=seen[key];continue
    before=len(manifest['assets'])
    make_asset(o.name,[o],'SOURCE_MESH_OR_MERGED_COMPONENT')
    if len(manifest['assets'])>before:seen[key]=manifest['assets'][-1]['collection'];row['asset']=seen[key]
# Named source groupings. For mixed props already fused into one source mesh,
# keep the fused component, not fabricated individual objects.
groups={
    'EM03':{n:[n+' trunk and branches',n+' canopy'] for n in ['Oak','Maple','Blossom','Willow palette']},
    'EM04':{'Garden':['Stone edging','Grass, shrubs and flowers','Garden rock group']},
    'EM06':{'Storehouse':['Storehouse behind market','Storehouse · embankment']},
    'EM08':{'Cottage':['Well keeper’s cottage','Well · hedgerow']},
}
for name,names in groups.get(src.stem,{}).items():
    obs=[o for o in meshes if o.name in names]
    if len(obs)==len(names) and all(mesh_ok(o) for o in obs):make_asset(name,obs,'SOURCE_NAMED_GROUP')
    else:manifest['holds'].append({'group':name,'reason':'exact named members incomplete or dependent','expected':names})
# The EM/AM GLB is itself a legitimate source assembly. GV retains its module
# (excluding studio ground); Golden/ECT keep only named original asset collections.
if src.stem.startswith(('EM','AM','GV')) or src.stem=='mint_hall':
    if meshes and all(mesh_ok(o) for o in meshes):
        make_asset('SOURCE_ASSEMBLY',meshes,'SOURCE_ASSEMBLY')
    else:manifest['holds'].append({'group':'SOURCE_ASSEMBLY','reason':'dependent objects; original master remains authoritative'})
else:
    for c in source_collections:
        if not re.match(r'^(AG03|AG04|AG05)(?:$|[_ .-])',c.name,re.I):continue
        obs=[o for o in c.all_objects if o.type=='MESH' and not review(o)]
        # If an asset group has collection-instance empties, preserve that
        # group in its source master rather than silently omitting instances.
        nested=[o.name for o in c.all_objects if o.instance_type=='COLLECTION']
        if obs and not nested and all(mesh_ok(o) for o in obs):
            make_asset(c.name,obs,'SOURCE_NAMED_COLLECTION')
        elif obs or nested:
            manifest['holds'].append({'group':c.name,'reason':'nested instances/dependencies; source collection retained in original master'})
# Pack available original textures. Never synthesize a replacement.
for mat in sorted(used_materials,key=lambda m:m.name):
    mat.use_fake_user=True
    if not mat.asset_data:mat.asset_mark()
    manifest['materials'].append(mat.name)
bpy.ops.file.pack_all()
missing=[]
for im in bpy.data.images:
    if im.source=='FILE' and not im.packed_file:
        path=Path(bpy.path.abspath(im.filepath,library=im.library))
        if not path.is_file():missing.append({'image':im.name,'source_path':im.filepath})
manifest['unpacked_missing_images']=missing
if not asset_collections:raise RuntimeError('No recoverable asset collections in '+source_id)
dest=out/(source_id+'.blend')
bpy.data.libraries.write(str(dest),set(asset_collections)|used_materials,fake_user=True,compress=True)
manifest['library_sha256']=digest(dest)
manifest['library_bytes']=dest.stat().st_size
manifest['status']='PARTIAL' if manifest['holds'] or missing else 'EXTRACTED'
assert digest(src)==source_sha
(out/(source_id+'.json')).write_text(json.dumps(manifest,ensure_ascii=False,indent=2))
print('SOURCE_RECOVERY',source_id,len(asset_collections),'asset collections',len(used_materials),'materials',len(manifest['holds']),'holds',flush=True)
