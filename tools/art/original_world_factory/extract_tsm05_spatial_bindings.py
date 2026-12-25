"""Harvest real compound geometry and semantic anchors for TSM05 cutover.
No render, no source edits, no inferred paid ownership, no Save writes.
Output is spatial source data, not canonical collision or work-slot authority."""
import bpy,sys,json,hashlib,re,math
from pathlib import Path
from mathutils import Vector,Matrix
src,out=map(Path,sys.argv[sys.argv.index('--')+1:])
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
pin='4fdf90f717686f1dc69b181955f12c4b4f622ed1740be68c1f21f8aab345a334'
receipt=json.loads((src.parent/'craft_receipt.json').read_text())
assert sha(src)==receipt['master_sha256']==pin
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
bpy.context.view_layer.update()
sc=bpy.context.scene
sites=sorted((o for o in sc.objects if o.name.startswith('SITE_')),key=lambda o:o.name)
assert len(sites)==13
def points(obj,mat,seen):
    """Read actual bounds including nested collection instance transforms."""
    if obj.hide_render:return []
    if obj.type=='MESH':
        return [mat@Vector(v) for v in obj.bound_box]
    col=obj.instance_collection if obj.instance_type=='COLLECTION' else None
    if col is None or col.name in seen:return []
    base=mat@Matrix.Translation(-col.instance_offset)
    result=[]
    for member in col.all_objects:
        result.extend(points(member,base@member.matrix_world,seen|{col.name}))
    return result
def xyz(v):return [round(v.x,5),round(-v.y,5),round(v.z,5)]
def bounds(ps):
    if not ps:return None
    lo=Vector(tuple(min(p[i] for p in ps) for i in range(3)))
    hi=Vector(tuple(max(p[i] for p in ps) for i in range(3)))
    assert all(math.isfinite(v) for v in (*lo,*hi))
    return {'min':[round(lo.x,5),round(-hi.y,5),round(lo.z,5)],'max':[round(hi.x,5),round(-lo.y,5),round(hi.z,5)]}
def roles(key,name):
    n=re.sub(r'\.\d+$','',name.lower())
    ans=[]
    rules={
        'gate': [('entrance_component',r'gatehouse|passage|gate wall|gate pier|gate arch|gate lintel')],
        'main_hall':[('entrance_component',r'ceremonial entrance|stair tread|portico')],
        'cultivation':[('work_fixture',r'meditation cushion|central cushion|meditation seat|cultivation seat')],
        'ren_than_duong':[('work_fixture',r'striking target pad|training station timber platform|practice post')],
        'forge':[('work_fixture',r'anvil flat working face|furnace mouth|raised forge working pad'),('building_component',r'industrial forge workshop|portico')],
        'spirit_field':[('field_fixture',r'cultivation field'),('crossing_component',r'channel footbridge'),('water_component',r'irrigation water')],
        'linh_forest':[('path_component',r'continuous winding fl02 forest path'),('water_component',r'pond|water')],
        'mine':[('entrance_component',r'massive timber entrance pier|heavy timber lintel'),('work_fixture',r'ore cluster|ore logistics'),('path_component',r'mine haul rail|rail sleeper')],
        'warehouse':[('building_component',r'^store$|warehouse administration'),('work_fixture',r'timber shipping chest|dispatch carts')],
        'residence':[('housing_fixture',r'^store$|^cottage$'),('porch_component',r'covered corridor')],
        'medicine':[('work_fixture',r'recovery couch|woven recovery mat|medical preparation'),('building_component',r'medicine clinic')],
        'guidance':[('work_fixture',r'registration counter|waiting bench'),('entrance_component',r'reception entrance|dais approach step')],
        'alchemy_hall':[('work_fixture',r'furnace|cauldron|alchem|herb|dan lo|ding'),('entrance_component',r'gate|entrance|stair')]
    }
    for role,pattern in rules.get(key,[]):
        if re.search(pattern,n):ans.append(role)
    return ans
result={'schema':'tmb.tsm05.spatial_binding_source.v1','source_sha256':pin,'blender':bpy.app.version_string,'status':'MEASURED_GEOMETRY_NOT_CANONICAL_ACTIVATION','compounds':{},'holds':['walkable interior and actor clearance','stable mapping of existing building IDs and cells','individual house art and expansion','worker fixture capacity and actual job ownership','dynamic forge and field art states','occlusion and Save migration']}
for site in sites:
    lock=receipt['locked_sites'][site.name]
    assert site['input_sha256']==lock['sha'] and [list(r) for r in site.matrix_world]==lock['matrix']
    key=site.name.removeprefix('SITE_')
    rows=[]
    for member in sorted(site.instance_collection.all_objects,key=lambda o:o.name):
        matrix=site.matrix_world@Matrix.Translation(-site.instance_collection.instance_offset)@member.matrix_world
        ps=points(member,matrix,{site.instance_collection.name})
        bb=bounds(ps)
        if bb is None:continue
        rows.append({'object':member.name,'type':member.type,'instance_collection':member.instance_collection.name if member.instance_collection else None,'source_origin':xyz(matrix.translation),'bounds':bb,'roles':roles(key,member.name),'source_matrix':[[round(float(v),7) for v in row] for row in matrix]})
    assert rows,key
    selected=[r for r in rows if r['roles']]
    result['compounds'][key]={'lock_sha256':lock['sha'],'site_matrix':lock['matrix'],'source_objects':rows,'named_fixtures':len(selected),'role_counts':{role:sum(role in r['roles'] for r in rows) for role in sorted({x for r in rows for x in r['roles']})}}
assert sha(src)==pin
(out/'spatial_binding_source.json').write_text(json.dumps(result,indent=2,ensure_ascii=False))
print('TSM05_MEASURED_SPATIAL_SOURCE',json.dumps({k:{'objects':len(v['source_objects']),'named_fixtures':v['named_fixtures'],'roles':v['role_counts']} for k,v in result['compounds'].items()}),flush=True)
