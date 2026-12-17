"""PXT08 R3 isolated terrain bake candidate. No runtime or map activation."""
import argparse, hashlib, json, time
from collections import OrderedDict
from pathlib import Path
import numpy as np
from PIL import Image

CHUNK=512
DENSITY=2
GUTTER=8  # pixels on each side; retain when sampling a cached texture
PATCH=192  # world units; four smoothly blended, independently seeded patches

def hashed(x,y,salt):
    # uint32 overflow is intentional; stable for negative world coordinates too.
    a=(np.asarray(x,dtype=np.int64)*73856093 ^ np.asarray(y,dtype=np.int64)*19349663 ^ salt)&0xffffffff
    a=a.astype(np.uint64)
    a=((a^(a>>16))*0x7feb352d)&0xffffffff
    a=((a^(a>>15))*0x846ca68b)&0xffffffff
    return (a^(a>>16)).astype(np.float64)/4294967296.0

def bake(source,cx,cy,variance=False,preserve_direction=False):
    src=np.asarray(source,dtype=np.float32)
    h,w=src.shape[:2]
    span=PATCH*DENSITY*2
    if min(h,w)<span+2 or src.ndim!=3 or src.shape[2]!=3:
        raise ValueError('RGB source must be at least 770x770; use broad native source')
    n=CHUNK*DENSITY+2*GUTTER
    x=(cx*CHUNK*DENSITY+np.arange(n)-GUTTER)[None,:]/DENSITY
    y=(cy*CHUNK*DENSITY+np.arange(n)-GUTTER)[:,None]/DENSITY
    ix=np.floor(x/PATCH).astype(np.int64); iy=np.floor(y/PATCH).astype(np.int64)
    fx=x/PATCH-ix; fy=y/PATCH-iy
    sx=fx*fx*(3-2*fx); sy=fy*fy*(3-2*fy)
    result=np.zeros((n,n,3),np.float32); total=np.zeros((n,n),np.float32)
    sumsq=np.zeros((n,n),np.float32) if variance else None
    for dx,dy in ((0,0),(1,0),(0,1),(1,1)):
        ax=ix+dx; ay=iy+dy
        u=(fx-dx)*PATCH*DENSITY; v=(fy-dy)*PATCH*DENSITY
        u=u+np.zeros_like(v); v=v+np.zeros_like(u)
        # Eight orthogonal transformations avoid stretched grass or fixed diagonals.
        rot=np.zeros_like(ax+ay) if preserve_direction else (hashed(ax,ay,901)*8).astype(np.int64)
        a=np.where(rot&1,-u,u); b=np.where(rot&2,-v,v)
        uu=np.where(rot&4,b,a); vv=np.where(rot&4,a,b)
        xx=np.floor(hashed(ax,ay,213)*(w-span-1)+span/2+uu+.5).astype(np.int64)
        yy=np.floor(hashed(ax,ay,761)*(h-span-1)+span/2+vv+.5).astype(np.int64)
        weight=((sx if dx else 1-sx)*(sy if dy else 1-sy))**2
        result+=src[yy,xx]*weight[:,:,None]; total+=weight.astype(np.float32)
        if variance: sumsq+=(weight**2).astype(np.float32)
    blended=result/total[:,:,None]
    if variance:
        # Approximate variance preservation, not full histogram transport.
        # Cap gain to avoid turning natural brushwork into high-contrast noise.
        mean=src.mean(axis=(0,1))
        gain=np.minimum(total/np.sqrt(sumsq),1.30)
        blended=mean+(blended-mean)*gain[:,:,None]
    return np.clip(np.rint(blended),0,255).astype(np.uint8)

class Cache:
    def __init__(self,source,limit=12,variance=False,preserve_direction=False):
        if limit<1: raise ValueError('positive limit required')
        self.source=source; self.limit=limit; self.data=OrderedDict(); self.evictions=0
        self.variance=variance; self.preserve_direction=preserve_direction
    def get(self,key):
        if key not in self.data:
            self.data[key]=bake(self.source,*key,self.variance,self.preserve_direction)
            if len(self.data)>self.limit:
                self.data.popitem(last=False); self.evictions+=1
        self.data.move_to_end(key)
        return self.data[key]

def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()

def run(source,out,source_kind,variance=False,preserve_direction=False):
    out.mkdir(parents=True,exist_ok=True)
    c=Cache(source,3,variance,preserve_direction); started=time.perf_counter()
    a=c.get((0,0)); b=c.get((1,0)); d=c.get((0,1)); n=GUTTER*2
    assert np.array_equal(a[:,-n:],b[:,:n]),'horizontal overlap mismatch'
    assert np.array_equal(a[-n:,:],d[:n,:]),'vertical overlap mismatch'
    for key in ((-1,0),(0,-1),(2,0)): c.get(key)
    assert len(c.data)==3 and c.evictions==3
    assert np.array_equal(c.get((0,0)),a),'rebake mismatch'
    for name,pixels in [('chunk_0_0',a),('chunk_1_0',b),('chunk_0_1',d)]:
        Image.fromarray(pixels).save(out/(name+'.png'))
    g=GUTTER
    preview=np.concatenate([a[g:-g,g:-g],b[g:-g,g:-g]],axis=1)
    Image.fromarray(preview).save(out/'two_chunk_preview.png')
    receipt={'revision':'PXT08_R3_CPU_CANDIDATE','source_kind':source_kind,'variance_cap':variance,'preserve_direction':preserve_direction,'scope':'offline bake, not Godot/Web runtime','chunk_world':CHUNK,'density':DENSITY,'gutter_px':GUTTER,'patch_world':PATCH,'overlap_horizontal':'PASS','overlap_vertical':'PASS','deterministic_rebake':'PASS','lru_limit':3,'evictions':c.evictions,'elapsed_seconds':round(time.perf_counter()-started,3),'approval':'PENDING_NATIVE_AND_OWNER','map_composition':False,'physical_activation':False}
    (out/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n'); print(json.dumps(receipt))

if __name__=='__main__':
    p=argparse.ArgumentParser(); p.add_argument('--source',type=Path); p.add_argument('--out',type=Path,required=True); p.add_argument('--self-test',action='store_true'); p.add_argument('--variance-cap',action='store_true'); p.add_argument('--preserve-direction',action='store_true'); a=p.parse_args()
    if a.self_test:
        rng=np.random.default_rng(721); source=rng.integers(30,210,(1254,1254,3),dtype=np.uint8); kind='synthetic_test_only'
    elif a.source:
        source=np.asarray(Image.open(a.source).convert('RGB')); kind='source_sha256:'+sha(a.source)
    else: p.error('use --source or --self-test')
    run(source,a.out,kind,a.variance_cap,a.preserve_direction)
