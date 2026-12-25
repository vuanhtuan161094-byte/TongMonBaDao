"""Targeted residence derivative export. No full map render or source edits.
Use the original camera, exact native registration and source instance transforms.
One reusable house+porch template and residual residence court, from TSM05.
"""
import bpy,sys,json,hashlib,math
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
src,native,geo,out,deps=map(Path,sys.argv[sys.argv.index('--')+1:])
sys.path.insert(0,str(deps))
from PIL import Image
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
pin='4fdf90f717686f1dc69b181955f12c4b4f622ed1740be68c1f21f8aab345a334'
assert sha(src)==pin
assert sha(geo)=='d43d757419e2f701f276467493243dcd72a301743ef5a4248acc457c10bb268a'
m=json.loads((native/'manifest.json').read_text())
g=json.loads(geo.read_text())
assert m['source_sha256']==g['source_sha256']==pin
r=next(q for q in m['compounds'] if q['key']=='residence')
assert sha(native/r['file'])==r['sha256']
rg=g['compounds']['residence'];assert rg['lock_sha256']==r['source_sha256']
houses=sorted([x for x in rg['source_objects'] if 'housing_fixture' in x['roles']],key=lambda x:x['object'])
porches=sorted([x for x in rg['source_objects'] if 'porch_component' in x['roles']],key=lambda x:x['object'])
assert len(houses)==len(porches)==6
def lin(x):return [row[:3] for row in x['source_matrix'][:3]]
def diff(a,b):return [round(x-y,4) for x,y in zip(a,b)]
pairs=[]
for h in houses:
    near=min(porches,key=lambda p:math.dist(p['source_origin'],h['source_origin']))
    assert h['instance_collection']==houses[0]['instance_collection'] and lin(h)==lin(houses[0])
    assert near['instance_collection']==porches[0]['instance_collection'] and lin(near)==lin(porches[0])
    assert diff(near['source_origin'],h['source_origin'])==diff(porches[0]['source_origin'],houses[0]['source_origin'])
    pairs.append({'house':h['object'],'porch':near['object'],'xyz':h['source_origin'],'bounds':h['bounds'],'porch_bounds':near['bounds']})
assert len({p['porch'] for p in pairs})==6
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
sc=bpy.context.scene;vl=bpy.context.view_layer
site=sc.objects['SITE_residence'];assert site['input_sha256']==r['source_sha256']
cam=sc.objects['whole sect game projection'];sc.camera=cam
W,H=m['size'];sc.render.resolution_x=W;sc.render.resolution_y=H;sc.render.resolution_percentage=100
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA'
sc.render.film_transparent=True;sc.cycles.samples=24;sc.cycles.device='CPU';sc.cycles.use_denoising=True
vl.update()
def pixel(xyz):
    v=Vector((xyz[0],-xyz[1],xyz[2]))
    p=world_to_camera_view(sc,cam,v)
    return (p.x*W,(1-p.y)*H)
assert math.dist(pixel([0,0,0]),m['origin_px'])<0.01
for o in sc.objects:
    if o.type not in {'LIGHT','CAMERA'}:o.hide_render=True
site.hide_render=False
members={o.name:o for o in site.instance_collection.all_objects}
removed={p[k] for p in pairs for k in ('house','porch')}
assert removed<=members.keys()
original={n:o.hide_render for n,o in members.items()}
assert not any(original[n] for n in removed)
def render(name,rect):
    x,y,w,h=rect;box=(x,y,x+w,y+h)
    sc.render.use_border=True;sc.render.use_crop_to_border=False
    sc.render.border_min_x=max(0,x-2)/W;sc.render.border_max_x=min(W,x+w+2)/W
    sc.render.border_min_y=1-min(H,y+h+2)/H;sc.render.border_max_y=1-max(0,y-2)/H
    p=out/name;sc.render.filepath=str(p);vl.update();bpy.ops.render.render(write_still=True)
    with Image.open(p) as im:
        assert im.size==(W,H)
        exact=im.convert('RGBA').crop(box)
    assert exact.getchannel('A').getbbox()
    exact.save(p)
    return {'file':name,'rect':rect,'sha256':sha(p)}
for n,o in members.items():o.hide_render=original[n] or n in removed
residual=render('residence_empty_court.png',r['rect'])
first=pairs[0]
for n,o in members.items():o.hide_render=original[n] or n not in (first['house'],first['porch'])
ext=[]
for b in (first['bounds'],first['porch_bounds']):
    for x in (b['min'][0],b['max'][0]):
        for y in (b['min'][1],b['max'][1]):
            for z in (b['min'][2],b['max'][2]):ext.append(pixel([x,y,z]))
x0=max(0,math.floor(min(p[0] for p in ext))-16);x1=min(W,math.ceil(max(p[0] for p in ext))+16)
y0=max(0,math.floor(min(p[1] for p in ext))-16);y1=min(H,math.ceil(max(p[1] for p in ext))+16)
template=render('residence_house_porch.png',[x0,y0,x1-x0,y1-y0])
template['source_xyz']=first['xyz']
template['pivot_px']=[pixel(first['xyz'])[0]-x0,pixel(first['xyz'])[1]-y0]
for n,o in members.items():o.hide_render=original[n]
assert sha(src)==pin
doc={'schema':'tmb.tsm05.residence_split.v1','source_sha256':pin,'lock_sha256':rg['lock_sha256'],
     'native_manifest_sha256':sha(native/'manifest.json'),'status':'INDEPENDENT_ART_NOT_PAID_ALLOCATION',
     'court':residual,'template':template,'source_placements':pairs,
     'holds':['canonical logical cell chart and expansion','physical house door and route','paid BuildingState allocation and Save parity','depth sorting with actors']}
(out/'residence_split.json').write_text(json.dumps(doc,indent=2,ensure_ascii=False))
print('TSM05_RESIDENCE_SPLIT_COMPLETE',len(pairs),template['sha256'],residual['sha256'],flush=True)
