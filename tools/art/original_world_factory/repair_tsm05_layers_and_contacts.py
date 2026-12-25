"""Repair only clipped compound rasters and derive conservative contact paths.
Inputs: pinned native source, measured geometry and unchanged TSM05 master.
No full-map render, no ownership or Save writes. Bounds route candidates are
not canonical movement until triangle support, actor scale and job proof pass.
"""
import bpy,sys,json,hashlib,math,re,collections
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
src,native,geo,out,deps=map(Path,sys.argv[sys.argv.index('--')+1:])
sys.path.insert(0,str(deps))
from PIL import Image
import numpy as np
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
pin='4fdf90f717686f1dc69b181955f12c4b4f622ed1740be68c1f21f8aab345a334'
assert sha(src)==pin
assert sha(geo)=='d43d757419e2f701f276467493243dcd72a301743ef5a4248acc457c10bb268a'
m=json.loads((native/'manifest.json').read_text());g=json.loads(geo.read_text())
assert m['source_sha256']==g['source_sha256']==pin and len(m['compounds'])==13
for r in m['compounds']+[m['heightfield']]:
    assert sha(native/r['file'])==r['sha256']
assert m['heightfield']['shape']==[361,341] and m['heightfield']['origin']==[-180,-170] and m['heightfield']['step']==1
field=np.fromfile(native/m['heightfield']['file'],dtype='<f4').reshape(341,361)
assert np.isfinite(field).all()
# Actual 231 named fixtures and all additional source-object bounds.
# Radius and clearance are conservative trial actor dimensions, not a
# change to simulation speed, physical character scale or capacity.
STEP=.5;RADIUS=.55;BODY=1.8;MAX_STEP=.26
patterns={
 'alchemy_hall':r'^AK05_production_furnace','cultivation':r'^(central cushion|meditation cushion)',
 'ren_than_duong':r'^solid wooden practice post','forge':r'^anvil flat working face',
 'spirit_field':r'^cultivation field','linh_forest':r'^large spirit canopy',
 'mine':r'^ore cluster','warehouse':r'^timber shipping chest','residence':r'^store\.',
 'medicine':r'^recovery couch','guidance':r'^registration counter',
 'main_hall':r'^ceremonial entrance','gate':r'^central raised mountain gatehouse'}
def build_site(s):
    key=s['key'];cx,cy,cz=s['xyz'];w,h=s['footprint']
    xs=np.arange(cx-w/2,cx+w/2+STEP*.1,STEP);ys=np.arange(cy-h/2,cy+h/2+STEP*.1,STEP)
    X,Y=np.meshgrid(xs,ys);px=X+180;py=Y+170
    ix=np.clip(np.floor(px).astype(int),0,359);iy=np.clip(np.floor(py).astype(int),0,339)
    u=px-ix;v=py-iy
    z=(1-u)*(1-v)*field[iy,ix]+u*(1-v)*field[iy,ix+1]+(1-u)*v*field[iy+1,ix]+u*v*field[iy+1,ix+1]
    objects=g['compounds'][key]['source_objects'];supports=set()
    assert g['compounds'][key]['lock_sha256']==s['source_sha256']
    for o in objects:
        lo,hi=o['bounds']['min'],o['bounds']['max'];n=o['object'].lower()
        if n.startswith(('source ground panel','fl02 continuous site floor','terrain_panel_','r10 fl02 image-mapped ancient stone court')) and hi[2]-lo[2]<.035:
            inside=(X>=lo[0])&(X<=hi[0])&(Y>=lo[1])&(Y<=hi[1])
            z[inside]=np.maximum(z[inside],hi[2]);supports.add(o['object'])
    blocked=np.zeros(X.shape,bool)
    for o in objects:
        if o['object'] in supports:continue
        lo,hi=o['bounds']['min'],o['bounds']['max']
        a=max(0,int(np.searchsorted(xs,lo[0]-RADIUS,'left')));b=min(len(xs),int(np.searchsorted(xs,hi[0]+RADIUS,'right')))
        c=max(0,int(np.searchsorted(ys,lo[1]-RADIUS,'left')));d=min(len(ys),int(np.searchsorted(ys,hi[1]+RADIUS,'right')))
        if a>=b or c>=d:continue
        q=z[c:d,a:b]
        blocked[c:d,a:b]|=((hi[2]>q+.10)&(lo[2]<q+BODY))|('water_component' in o['roles'])
    start=(len(ys)-1,int(np.argmin(np.abs(xs-cx))))
    parents={};D=np.full(z.shape,-1,np.int32);queue=collections.deque()
    if not blocked[start]:D[start]=0;queue.append(start)
    while queue:
        y,x=queue.popleft()
        for ny,nx in ((y-1,x),(y+1,x),(y,x-1),(y,x+1)):
            if 0<=ny<len(ys) and 0<=nx<len(xs) and D[ny,nx]<0 and not blocked[ny,nx] and abs(z[ny,nx]-z[y,x])<=MAX_STEP:
                D[ny,nx]=D[y,x]+1;parents[(ny,nx)]=(y,x);queue.append((ny,nx))
    def path(q):
        pts=[]
        while True:
            iy,ix=q;pts.append([float(xs[ix]),float(ys[iy]),round(float(z[q]),4)])
            if q==start:break
            q=parents[q]
        return list(reversed(pts))
    targets=[]
    for o in objects:
        if not re.search(patterns[key],o['object'],re.I):continue
        lo,hi=o['bounds']['min'],o['bounds']['max']
        dx=np.maximum(np.maximum(lo[0]-X,0),X-hi[0]);dy=np.maximum(np.maximum(lo[1]-Y,0),Y-hi[1]);dist=np.hypot(dx,dy)
        ok=(D>=0)&(dist>=.58)&(dist<=1.85)&(z<=hi[2]+.2)&(z+BODY>=lo[2])
        iy,ix=np.where(ok)
        rec={'id':o['object'],'fixture_bounds':o['bounds'],'status':'HOLD_NO_CONNECTED_CLEAR_STANCE'}
        if len(ix):
            i=int(np.argmin(dist[iy,ix]+D[iy,ix]*.002));pos=(int(iy[i]),int(ix[i]));P=path(pos)
            rec.update(foot_xyz=P[-1],route_xyz=P,status='AABB_CLEAR_CANDIDATE')
        targets.append(rec)
    return {'site':key,'lock_sha256':s['source_sha256'],'grid_cells':int(z.size),'connected_cells':int((D>=0).sum()),
            'blocked_cells':int(blocked.sum()),'start_clear':not bool(blocked[start]),'targets':targets}
routes=[build_site(s) for s in m['compounds']]
contact_doc={'schema':'tmb.tsm05.conservative_contact_routes.v1','source_sha256':pin,'geometry_sha256':sha(geo),
 'native_manifest_sha256':sha(native/'manifest.json'),'step':STEP,'actor_radius':RADIUS,'actor_height':BODY,'max_step':MAX_STEP,
 'status':'AABB_CANDIDATES_NOT_CANONICAL_COLLISION','sites':routes,
 'holds':['actual triangle contact and support','actor depth / roof occlusion','canonical worker job capacity','paid house logical chart and expansion']}
(out/'physical_contact_candidates.json').write_text(json.dumps(contact_doc,ensure_ascii=False,separators=(',',':')))
print('TSM05_CONTACT_ROUTE_CANDIDATES',[(s['site'],sum(t['status']=='AABB_CLEAR_CANDIDATE' for t in s['targets']),len(s['targets'])) for s in routes],flush=True)
# Detect ACTUAL raster edge clipping; do not rerender clean layers merely
# because a conservative projected bounding box extends past their crop.
clipped=[]
for row in m['compounds']:
    with Image.open(native/row['file']) as im:
        a=np.array(im.convert('RGBA'))[:,:,3]
    edge=[int((a[0]>20).sum()),int((a[-1]>20).sum()),int((a[:,0]>20).sum()),int((a[:,-1]>20).sum())]
    if any(edge):clipped.append((row,edge))
assert {r['key'] for r,e in clipped}=={'main_hall','alchemy_hall','linh_forest','mine','warehouse'},[(r['key'],e) for r,e in clipped]
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
sc=bpy.context.scene;vl=bpy.context.view_layer;cam=sc.objects['whole sect game projection'];sc.camera=cam
W,H=m['size'];sc.render.resolution_x=W;sc.render.resolution_y=H;sc.render.resolution_percentage=100
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA'
sc.render.film_transparent=True;sc.cycles.samples=24;sc.cycles.device='CPU';sc.cycles.use_denoising=True
vl.update()
def pixel(xyz):
    p=world_to_camera_view(sc,cam,Vector((xyz[0],-xyz[1],xyz[2])))
    return (p.x*W,(1-p.y)*H)
assert math.dist(pixel([0,0,0]),m['origin_px'])<.01
for o in sc.objects:
    if o.type not in {'LIGHT','CAMERA'}:o.hide_render=True
fixed=[]
for old,edge in clipped:
    key=old['key'];site=sc.objects['SITE_'+key]
    assert site['input_sha256']==old['source_sha256']
    ext=[]
    for o in g['compounds'][key]['source_objects']:
        lo,hi=o['bounds']['min'],o['bounds']['max']
        for x in (lo[0],hi[0]):
            for y in (lo[1],hi[1]):
                for z in (lo[2],hi[2]):ext.append(pixel([x,y,z]))
    x0=max(0,math.floor(min(p[0] for p in ext))-20);x1=min(W,math.ceil(max(p[0] for p in ext))+20)
    y0=max(0,math.floor(min(p[1] for p in ext))-20);y1=min(H,math.ceil(max(p[1] for p in ext))+20)
    assert x1>x0 and y1>y0
    site.hide_render=False;vl.update()
    sc.render.use_border=True;sc.render.use_crop_to_border=False
    sc.render.border_min_x=max(0,x0-2)/W;sc.render.border_max_x=min(W,x1+2)/W
    sc.render.border_min_y=1-min(H,y1+2)/H;sc.render.border_max_y=1-max(0,y0-2)/H
    p=out/old['file'];sc.render.filepath=str(p);bpy.ops.render.render(write_still=True)
    with Image.open(p) as im:
        assert im.size==(W,H);exact=im.convert('RGBA').crop((x0,y0,x1,y1))
    a=np.array(exact)[:,:,3]
    new_edge=[int((a[0]>20).sum()),int((a[-1]>20).sum()),int((a[:,0]>20).sum()),int((a[:,-1]>20).sum())]
    assert not any(new_edge),(key,new_edge)
    exact.save(p)
    fixed.append({'key':key,'old_sha256':old['sha256'],'old_rect':old['rect'],'old_edge_alpha':edge,
                  'file':p.name,'rect':[x0,y0,x1-x0,y1-y0],'sha256':sha(p),'edge_alpha':new_edge,'source_sha256':old['source_sha256']})
    site.hide_render=True
    print('TSM05_CLIPPED_LAYER_REPAIRED',key,edge,new_edge,flush=True)
assert sha(src)==pin
doc={'schema':'tmb.tsm05.corrected_compound_layers.v1','source_sha256':pin,'native_manifest_sha256':sha(native/'manifest.json'),
     'geometry_sha256':sha(geo),'status':'CORRECTED_SOURCE_ART','repaired':fixed,'contact_candidates_sha256':sha(out/'physical_contact_candidates.json')}
(out/'corrected_compound_layers.json').write_text(json.dumps(doc,indent=2))
print('TSM05_SELECTIVE_REPAIR_COMPLETE',len(fixed),flush=True)
