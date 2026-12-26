"""Derive isolated actor probes from actual JX3D camera depth, not gameplay."""
from pathlib import Path
import hashlib,json,sys,shutil
from PIL import Image,ImageDraw
import numpy as np
p=Path(sys.argv[1]); old=Path(sys.argv[2])
H=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
r=json.loads((p/'exact_receipt.json').read_text())
prior=json.loads((old/'transfer_receipt.json').read_text())
assert r['status']=='EXACT_SOURCE_DEPTH_CAPTURE_COMPLETE' and r['backend']=='WebGL2' and not r['post_GTAO']
c=r['camera']; assert c['webgl'] and c['orthographic']
assert np.max(np.abs(np.array(c['matrix'])-prior['static_study']['camera']['matrix']))<1e-7
assert np.max(np.abs(np.array(c['projection'])-prior['static_study']['camera']['projection']))<1e-7
for row in r['frames']:
    assert H(p/row['name'])==row['sha256']
src=old/'01_central_static_beauty.png'
assert H(src)=='21a4b97b54b4244aeba2cb6ea53e45e75fa9c479297f4353272c093e2220d7e3'
shutil.copyfile(src,p/'GOLDEN_EXACT_BEAUTY.png')
beauty=np.array(Image.open(src).convert('RGB')).astype(np.int16)
reg=np.array(Image.open(p/'REGISTRATION_BEAUTY.png').convert('RGB')).astype(np.int16)
delta=np.abs(reg-beauty)
mae=float(delta.mean())
# Registration capture is not a new beauty master. Fail closed if source/camera
# differs enough that old beauty and fresh depth are not reliably registered.
assert mae<0.75 and float((delta.max(axis=2)>20).mean())<0.005,(mae,float((delta.max(axis=2)>20).mean()))
W,Hh=1280,720
def depth(kind):
    a=np.asarray(Image.open(p/f'DEPTH_{kind}.png').convert('RGBA')).astype(np.uint16)
    assert a.shape==(Hh,W,4)
    assert np.all(a[:,:,2]==173) and np.all(a[:,:,3]==255),'Depth encoding/color transformation mismatch'
    q=a[:,:,0]*256+a[:,:,1]
    assert np.unique(q).size>100,'Depth attachment empty or uniform'
    return q.astype(np.float64)/65535
full,ground,arch=[depth(k) for k in ('FULL','GROUND','ARCHITECTURE')]
M=np.array(c['matrix']).reshape((4,4),order='F')
P=np.array(c['projection']).reshape((4,4),order='F')
V=np.linalg.inv(M); inv=np.linalg.inv(P@V); vp=P@V
span=c['far']-c['near']; tol=0.13/span
def unproject(x,y,z):
    a=inv@np.array([(x+.5)*2/W-1,1-(y+.5)*2/Hh,z*2-1,1])
    return a[:3]/a[3]
def project(q):
    a=vp@np.r_[q,1]; a=a/a[3]
    return np.array([(a[0]+1)*W/2-.5,(1-a[1])*Hh/2-.5,(a[2]+1)/2])
# Ground elevation sanity checks catch wrong readback orientation or gamma.
samples=[unproject(x,y,ground[y,x])[1] for y in range(100,650,50) for x in range(100,1200,100) if ground[y,x]<.999]
assert len(samples)>80 and np.percentile(np.abs(samples),90)<3.0,('ground-depth registration sanity',np.percentile(np.abs(samples),90))
visible=np.abs(full-ground)<=tol
occ=(ground-full)>tol
is_arch=(np.abs(full-arch)<=tol)&occ
is_veg=occ&~is_arch
color=np.zeros((Hh,W,3),dtype=np.uint8);color[visible]=[80,130,85];color[is_arch]=[209,151,76];color[is_veg]=[74,155,190]
Image.fromarray(color).save(p/'VISIBLE_SURFACE_DEPTH_CLASSES.png')
# Diagnostic upright human-sized marker, not character art, not a walkability
# claim. Foot world point is reconstructed from actual ground depth. Each row
# of the upright billboard has its own projected depth. The camera right axis
# is horizontal, so depth is constant across each row.
right=M[:3,0];right[1]=0;right/=np.linalg.norm(right)
height=1.85;width=.68
def candidate(x,y):
    if not visible[y,x] or ground[y,x]>=.999:return None
    foot=unproject(x,y,ground[y,x]); foot[1]+=.05
    f=project(foot);t=project(foot+[0,height,0]);l=project(foot-right*width/2);rr=project(foot+right*width/2)
    x0=int(np.floor(l[0]));x1=int(np.ceil(rr[0]));y0=int(np.floor(t[1]));y1=int(np.ceil(f[1]))
    if x0<2 or y0<2 or x1>=W-2 or y1>=Hh-2 or x1-x0<7 or y1-y0<15:return None
    hh=y1-y0+1;ww=x1-x0+1
    im=Image.new('RGBA',(ww,hh));draw=ImageDraw.Draw(im)
    def pt(a,b):return (round(a*(ww-1)),round(b*(hh-1)))
    draw.ellipse([pt(.28,.01),pt(.72,.23)],fill=(248,221,160,255))
    draw.polygon([pt(.31,.23),pt(.69,.23),pt(.98,.61),pt(.72,.65),pt(.66,.97),pt(.52,.97),pt(.5,.67),pt(.48,.97),pt(.34,.97),pt(.28,.65),pt(.02,.61)],fill=(229,86,73,255))
    raw=np.array(im);a=raw[:,:,3]>0
    yy=np.arange(y0,y1+1);frac=np.clip((f[1]-yy)/(f[1]-t[1]),0,1)
    dd=f[2]+frac*(t[2]-f[2]);front=full[y0:y1+1,x0:x1+1]+tol<dd[:,None]
    cut=a&front;n=int(a.sum());blocked=int(cut.sum())
    return dict(foot=foot.tolist(),bounds=[x0,y0,x1,y1],total=n,blocked=blocked,ratio=blocked/n,
      arch=int((cut&is_arch[y0:y1+1,x0:x1+1]).sum()),veg=int((cut&is_veg[y0:y1+1,x0:x1+1]).sum()),raw=raw,cut=cut,depth=[float(f[2]),float(t[2])])
candidates=[]
for y in range(120,690,9):
    for x in range(35,1245,9):
        v=candidate(x,y)
        if v:candidates.append(v)
assert candidates
front=min(candidates,key=lambda a:(a['ratio'],abs(a['bounds'][0]-640)+abs(a['bounds'][1]-450)))
partial=[a for a in candidates if .15<a['ratio']<.85]
assert front['ratio']<.02 and partial,'No true visible and partially occluded probes'
# Prefer distinct architecture and foliage cover where actual source supports it.
choices=[('front',front)]
for name,key in [('architecture','arch'),('foliage','veg')]:
    pool=[a for a in partial if a[key]>max(12,a['blocked']*.65) and all(abs(a['bounds'][0]-b['bounds'][0])+abs(a['bounds'][1]-b['bounds'][1])>35 for _,b in choices)]
    if pool:choices.append((name,min(pool,key=lambda a:abs(a['ratio']-.45))))
assert len(choices)>=2,'No classified partial-occlusion witness'
probes=[]
for name,a in choices:
    x0,y0,x1,y1=a['bounds'];raw=a.pop('raw');cut=a.pop('cut')
    base=Image.new('RGBA',(W,Hh));base.paste(Image.fromarray(raw),(x0,y0))
    un=f'PROBE_{name}_UNCLIPPED.png';base.save(p/un)
    raw[cut,3]=0;clip=Image.new('RGBA',(W,Hh));clip.paste(Image.fromarray(raw),(x0,y0))
    cl=f'PROBE_{name}_DEPTH_CLIPPED.png';clip.save(p/cl)
    probes.append({'name':name,**a,'unclipped':un,'clipped':cl})
assert np.allclose(r['ortho']['pixelsPerWorldUnit'][0],r['ortho']['pixelsPerWorldUnit'][1],rtol=0,atol=1e-9)
names=['GOLDEN_EXACT_BEAUTY.png','FL02_CALIBRATED.png','DEPTH_FULL.png','DEPTH_GROUND.png','DEPTH_ARCHITECTURE.png','VISIBLE_SURFACE_DEPTH_CLASSES.png']+[a[k] for a in probes for k in ('unclipped','clipped')]
manifest={'schema':'tmb.jx3d.exact.beauty.v1','gameplay_active':False,'source_artifact':17891028002,'source_zip_sha256':'3780fb05f53fc59b5bd7ce52ddb2f368917a5359e766d4f84c12b05479a080b4','beauty_sha256':hashlib.sha256(src.read_bytes()).hexdigest(),'registration_mae':mae,'registration_max_channel_gt20':float((delta.max(axis=2)>20).mean()),'camera':c,'ortho':r['ortho'],'depth_quantization_world_units':span/65535,'depth_tolerance_world_units':.13,'probes':probes,'files':[{'file':n,'sha256':hashlib.sha256((p/n).read_bytes()).hexdigest()} for n in names],'limits':'Fixed camera, static source-visible depth attachment; probes are diagnostic billboards, not canonical disciples or navigation; edge alpha/transparent materials and dynamic camera/lighting not accepted. Original TS source, no BLEND.'}
(p/'exact_manifest.json').write_text(json.dumps(manifest,indent=2))
print('JX3D_EXACT_MANIFEST_PASS',mae,[(a['name'],a['ratio']) for a in probes])
