"""Pack one new Golden compound without changing its beauty PNG."""
from pathlib import Path
import sys,json,hashlib,shutil
import numpy as np
import OpenEXR,Imath
from PIL import Image
p=Path(sys.argv[1]);H=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
r=json.loads((p/'receipt.json').read_text())
assert r['revision']=='G2_GOLDEN_PREMIUM_TALISMAN_ACADEMY_CANDIDATE' and r['planning_only'] and not r['new_map_placement']
assert H(p/'01_GAME_SCALE.png')==r['images']['01_GAME_SCALE.png']
assert H(next(p.glob('*.blend')))==r['master_sha256']
# Refuse stale identity/non-rigid world matrices before a future depth consumer.
cam=r['camera'];cm=np.asarray(cam['matrix_world'],dtype=np.float64)
assert cm.shape==(4,4) and np.isfinite(cm).all()
assert np.allclose(cm[:3,3],cam['location'],atol=1e-5,rtol=0), 'stale camera translation'
assert np.allclose(cm[3],[0,0,0,1],atol=1e-6) and np.allclose(cm[:3,:3].T@cm[:3,:3],np.eye(3),atol=1e-5), 'non-rigid camera matrix'
assert np.linalg.det(cm[:3,:3])>.9999, 'invalid camera rotation'
def depth(name):
    f=OpenEXR.InputFile(str(p/name))
    try:
        head=f.header();win=head['dataWindow'];w=win.max.x-win.min.x+1;h=win.max.y-win.min.y+1
        k=next(x for x in head['channels'] if x.endswith('.Depth.Z') or x.endswith('.Z') or x=='Z')
        return np.frombuffer(f.channel(k,Imath.PixelType(Imath.PixelType.FLOAT)),dtype=np.float32).reshape(h,w).copy()
    finally:f.close()
full=depth('full_depth.exr');surface=depth('surface_depth.exr')
assert full.shape==surface.shape==(720,1280)
valid=np.isfinite(full)&np.isfinite(surface)&(full>0)&(full<600)&(surface>0)&(surface<600)
assert valid.mean()>.97,valid.mean()
occ=valid&(full<surface-.10)
assert int(occ.sum())>10000
near=float(min(full[valid].min(),surface[valid].min())-1);far=float(max(full[valid].max(),surface[valid].max())+1)
for n,z in [('DEPTH_FULL',full),('DEPTH_GROUND',surface)]:
    q=np.uint16(np.rint(np.clip((np.where(valid,z,far)-near)/(far-near),0,1)*65535))
    Image.fromarray(np.stack(((q>>8).astype('uint8'),(q&255).astype('uint8'),valid.astype('uint8')*255),axis=-1),'RGB').save(p/(n+'.png'))
Image.fromarray(occ.astype('uint8')*255,'L').save(p/'VISIBLE_OCCLUDER_MASK.png')
shutil.copyfile(p/'01_GAME_SCALE.png',p/'GOLDEN_EXACT_BEAUTY.png')
names=['GOLDEN_EXACT_BEAUTY.png','FL02_SITE_ARTWORK.png','DEPTH_FULL.png','DEPTH_GROUND.png','VISIBLE_OCCLUDER_MASK.png']
m={'schema':'tmb.jx3d.exact.beauty.v1','gameplay_active':False,'source_master_kind':'actual editable Blender compound','source_master_sha256':r['master_sha256'],'beauty_sha256':H(p/'GOLDEN_EXACT_BEAUTY.png'),'camera':r['camera'],'ortho':r['fl02'],'depth_encoding':'RG big endian normalized positive camera distance; B=255 valid, B=0 invalid; nearer smaller','depth_near':near,'depth_far':far,'depth_quantization_step':(far-near)/65535,'valid_fraction':float(valid.mean()),'visible_occluder_pixels':int(occ.sum()),'probes':[],'files':[{'file':n,'sha256':H(p/n)} for n in names],'limits':'review-only fixed camera; actual Cycles Z; no dynamic actors, no canonical placement, no rights inferred'}
(p/'exact_manifest.json').write_text(json.dumps(m,indent=2))
print('G2_GOLDEN_EXACT_PACK',json.dumps({k:m[k] for k in ['valid_fraction','visible_occluder_pixels','depth_quantization_step','beauty_sha256']}))
