"""Pack new source composition; preserve exact RGB, validate actual camera depth."""
import sys,json,hashlib
from pathlib import Path
import numpy as np
from PIL import Image
p=Path(sys.argv[1]);h=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
r=json.loads((p/'academy_receipt.json').read_text())
assert r['status']=='ACADEMY_DIRECT_SOURCE_CAPTURE_COMPLETE' and r['backend']=='WebGL2' and not r['post_GTAO']
sizes={'alchemy_hall':(60,52),'forge':(64,54),'cultivation':(60,52),'spirit_field':(66,54),'linh_forest':(66,60),'mine':(68,58),'warehouse':(62,50),'formation_study':(46,40)}
key=r['facility'];assert key==r['layout']['key'] and key in sizes
w,hh=sizes[key];assert r['layout']['parcel']==[-w/2,-hh/2,w/2,hh/2]
assert len(r['layout']['records'])>=3
if key not in ('spirit_field','linh_forest','mine'):
    gate=next(x for x in r['layout']['records'] if x['name']=='Paifang original gate')
    assert gate['vertices']==173176 and gate['triangles']==82804
for row in r['frames']:assert h(p/row['name'])==row['sha256']
c=r['camera'];assert c['webgl'] and c['orthographic']
M=np.asarray(c['matrix']).reshape(4,4,order='F');P=np.asarray(c['projection']).reshape(4,4,order='F')
assert not np.array_equal(M,np.eye(4))
inv=np.linalg.inv(P@np.linalg.inv(M))
span=c['far']-c['near'];tol=.13/span
def depth(name):
    a=np.asarray(Image.open(p/('DEPTH_'+name+'.png')).convert('RGBA')).astype(np.uint16)
    assert a.shape==(720,1280,4) and (a[:,:,2]==173).all() and (a[:,:,3]==255).all()
    q=a[:,:,0]*256+a[:,:,1];assert np.unique(q).size>100
    return q.astype(np.float64)/65535
full,ground,arch=[depth(k) for k in ('FULL','GROUND','ARCHITECTURE')]
valid=(full>0)&(full<1)&(ground>0)&(ground<1)
assert valid.mean()>.98
ys=[]
for y in range(100,650,50):
    for x in range(100,1200,100):
        if not valid[y,x]:continue
        a=inv@np.array([(x+.5)*2/1280-1,1-(y+.5)*2/720,ground[y,x]*2-1,1])
        ys.append((a/a[3])[1])
assert len(ys)>80 and np.percentile(np.abs(ys),90)<.5
occ=valid&((ground-full)>tol)
is_arch=occ&(np.abs(full-arch)<=tol)
is_veg=occ&~is_arch
assert is_arch.sum()>1000 and is_veg.sum()>1000
colors=np.zeros((720,1280,3),np.uint8);colors[valid&~occ]=[80,130,85];colors[is_arch]=[209,151,76];colors[is_veg]=[74,155,190]
Image.fromarray(colors).save(p/'VISIBLE_SURFACE_DEPTH_CLASSES.png')
assert abs(r['ortho']['pixelsPerWorldUnit'][0]-r['ortho']['pixelsPerWorldUnit'][1])<1e-9
names=['GOLDEN_EXACT_BEAUTY.png','02_TOP.png','FL02_CALIBRATED.png','DEPTH_FULL.png','DEPTH_GROUND.png','DEPTH_ARCHITECTURE.png','VISIBLE_SURFACE_DEPTH_CLASSES.png']
m={'schema':'tmb.jx3d.exact.beauty.v1','gameplay_active':False,'source_master_kind':'editable TS composition plus immutable original source archive','source_commit':r['source_commit'],'source_archive_sha256':r['source_archive_sha256'],'beauty_sha256':h(p/names[0]),'camera':c,'ortho':r['ortho'],'layout':r['layout'],'depth_encoding':'actual WebGL2 orthographic device depth uint16 RG, B173/A255; zero/one invalid','valid_fraction':float(valid.mean()),'occluder_pixels':int(occ.sum()),'architecture_pixels':int(is_arch.sum()),'other_occluder_pixels':int(is_veg.sum()),'probes':[],'files':[{'file':n,'sha256':h(p/n)} for n in names],'limits':'review-only new composition; no live actor, navigation, canonical placement, WebGPU GTAO or BLEND; rights not verified'}
(p/'exact_manifest.json').write_text(json.dumps(m,indent=2))
print('DIRECT_FACILITY_PACK_PASS',key,m['valid_fraction'],m['occluder_pixels'])
