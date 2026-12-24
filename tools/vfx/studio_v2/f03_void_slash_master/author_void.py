
from pathlib import Path
import numpy as np,cv2,json
from PIL import Image
from scipy.interpolate import CubicSpline
R=Path(__file__).parent
S=800
src=np.asarray(Image.open(R/'concept_reference.png').convert('RGB').crop((0,0,887,887)).resize((S,S),Image.Resampling.LANCZOS),dtype=np.float32)/255
def lin(x):return np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4)
def sm(a,b,x):
    q=np.clip((x-a)/(b-a),0,1);return q*q*(3-2*q)
# Reference background is a dark gradient, estimate it from the unpainted
# boundary and remove the underlying color from every projected layer.
L=lin(src)
bg=np.median(L[:,0:12,:],axis=1)
bg=cv2.GaussianBlur(bg[:,None,:],(0,0),13)[:,0,:]
D=np.maximum(L-bg[:,None,:]*1.12,0)
# center path and inner/outer half width. Deliberate asymmetry follows the
# accepted key art, not a circle. The artwork is mapped into local UVs.
specs=[
 dict(name='body',pts=[[42,662],[172,635],[277,610],[383,587],[480,553],[565,505],[630,438],[668,366],[681,292],[666,217],[630,154],[571,102],[495,64]],wi=[0,12,29,44,45,43,37,35,28,24,17,9,0],wo=[0,12,20,28,37,37,33,26,25,20,15,7,0],z=0.02,amp=1.0),
 dict(name='core',pts=[[50,668],[173,636],[278,613],[384,589],[480,555],[565,505],[631,435],[669,361],[680,284],[665,214],[630,153],[571,103],[498,65]],wi=[0,3,7,10,10,11,10,8,7,5,4,2,0],wo=[0,3,7,10,10,11,10,8,7,5,4,2,0],z=.30,amp=1.15),
 dict(name='inner_tear',pts=[[48,523],[142,559],[220,570],[316,553],[401,519],[484,470],[550,409],[600,331],[623,257],[616,194],[565,131],[461,67]],wi=[0,12,30,34,35,31,28,24,20,17,12,0],wo=[0,9,17,25,27,27,25,20,20,16,9,0],z=-.21,amp=.91),
 dict(name='outer_tear',pts=[[255,707],[371,661],[464,610],[550,552],[627,490],[682,415],[718,338],[727,261],[712,196],[674,143],[605,99],[527,65]],wi=[0,13,19,23,29,23,24,20,15,10,9,0],wo=[0,11,19,23,27,22,19,19,14,10,7,0],z=-.07,amp=.88),
 dict(name='lower_split',pts=[[28,514],[115,552],[202,583],[278,586],[348,569],[420,549]],wi=[0,6,13,14,12,0],wo=[0,7,11,10,8,0],z=.10,amp=1.0),
 dict(name='outer_seam',pts=[[269,716],[370,674],[465,626],[550,571],[633,511],[687,445],[725,366],[751,292],[748,222]],wi=[0,3,5,5,5,5,4,4,0],wo=[0,3,5,5,5,5,4,4,0],z=.34,amp=1.2),
 dict(name='inner_seam',pts=[[256,550],[291,515],[350,495],[408,487],[464,456],[514,413],[556,366],[609,325],[644,305]],wi=[0,3,4,5,5,4,4,3,0],wo=[0,3,4,5,5,4,4,3,0],z=.35,amp=1.2),
 dict(name='inner_split',pts=[[72,466],[151,518],[237,550],[315,529],[390,500],[476,454],[544,398]],wi=[0,6,10,12,13,10,0],wo=[0,5,8,11,12,7,0],z=.11,amp=.85)
]
# Reconstruct source geometry from manually specified splines and irregular cross sections.
# Normals point to the outer side of the stroke, perpendicular to tangent.
def smooth(a,b,x):return sm(a,b,x)
def path(sp,n):
    p=np.array(sp['pts'],float); t=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))];t/=t[-1]
    u=np.linspace(0,1,n)
    c=CubicSpline(t,p,axis=0)(u)
    tangent=CubicSpline(t,p,axis=0)(u,1);tangent/=np.linalg.norm(tangent,axis=1)[:,None]
    normal=np.stack([-tangent[:,1],tangent[:,0]],-1)
    wi=np.maximum(0,CubicSpline(t,sp['wi'])(u));wo=np.maximum(0,CubicSpline(t,sp['wo'])(u))
    return c,normal,wi,wo
rng=np.random.default_rng(14601)
for sp in specs:
    n,m=1024,256
    c,nn,wi,wo=path(sp,n)
    v=np.linspace(-1,1,m)[:,None];u=np.linspace(0,1,n)[None,:]
    off=v*np.where(v<0,wi[None,:],wo[None,:])
    xy=c[None,:,:]+off[:,:,None]*nn[None,:,:]
    q=cv2.remap(D,xy[:,:,0].astype('float32'),xy[:,:,1].astype('float32'),cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT)
    energy=np.max(q,axis=2)
    # Core gets only its own bright pressure edge; rift layers retain dark
    # blue pockets and cutouts, while the underlying flat navy is removed.
    edge=1-sm(.82,1,np.abs(v))
    longitudinal=sm(0,.035,u)*(1-sm(.96,1,u))
    if sp['name']=='core':
        a=sm(.035,.40,energy)*edge*longitudinal*.98
    elif 'tear' in sp['name'] or 'split' in sp['name']:
        a=sm(.0015,.09,energy)*edge*longitudinal*.68
    else:
        a=sm(.002,.17,energy)*edge*longitudinal*.91
    # Independent local color: solve a premultiplied radiance/coverage
    # representation against the extracted dark source. No background RGB.
    a=np.maximum(a,np.minimum(.98,energy)*edge*longitudinal*.78)
    color=q/(np.maximum(a[:,:,None],.015))
    color=np.clip(color,0,1.4)
    # Controlled pearl-white highlight and deep blue on bright terrain.
    if 'tear' in sp['name'] or 'split' in sp['name']:
        # Retain cool spectral color instead of desaturated gray on bright ground.
        color[:,:,0]*=.67
        color[:,:,1]*=.86
        color[:,:,2]=np.maximum(color[:,:,2],color[:,:,1]*1.72)
        a*=.83
    color*=sp['amp']
    color=np.clip(color,0,1)
    packed=np.concatenate([color,a[:,:,None]],axis=2)
    packed=np.flipud(packed)
    cv2.imwrite(str(R/(sp['name']+'_uv.png')),np.uint16(np.clip(packed[:,:,[2,1,0,3]],0,1)*65535))
    # Editable sampled geometry, never a full image card.
    c,nn,wi,wo=path(sp,161)
    sp['centers']=c.tolist();sp['normals']=nn.tolist();sp['inner']=wi.tolist();sp['outer']=wo.tolist()
# Small detached fragments, manually placed at pointed reference highlights.
# Generate thin triangular rift geometry rather than opaque image cutouts.
shards=[
 [621,71,643,88,630,83],[692,111,704,125,694,117],
 [746,182,754,211,749,204],[726,315,769,286,741,325],
 [693,484,714,468,702,490],[410,437,388,450,403,447],
 [303,488,283,496,293,489],[362,671,333,691,350,683],
 [484,622,459,645,478,638],[112,510,82,480,100,500],
 [211,574,171,559,199,564],[165,629,127,641,150,633]
]
(R/'geometry.json').write_text(json.dumps({'strips':specs,'shards':shards},ensure_ascii=False))
