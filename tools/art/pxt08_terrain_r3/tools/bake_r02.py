"""R02-only offline composition using PXT08 R3 and authored directional AT08.
All coordinates are presentation-only; no navigation or gameplay output.
Run with --source containing NG01/02/06_quilt.png and AT08_DIRECTIONAL.png.
"""
import argparse, hashlib, json, time, sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates
# Prefer canonical production module; local comparison implementation for the isolated run.
try:
    from chunk_bake import bake
except ImportError:
    from chunk_compare import bake

TRAILS=[[(0,84),(11.7,80.9),(17.9,76.9),(28,66),(42,61.3),(49.7,61.1),(59.3,63.9),(66.7,67.9),(80,78),(95,72),(107.5,69.7),(114.7,71.9),(128,82),(146,78),(160,66.3),(167.5,63.9),(176.5,66.1),(182.4,69),(191,76)],[(28,66),(21.8,55.1),(20.9,48.3),(23.1,38.7),(22.5,32.4),(18.5,25.6),(19.9,21.9),(27.1,19.1),(34,19.5),(44,23.5),(50.6,24.8),(60,24)],[(80,78),(73,62.4),(73,54.7),(78,46.3),(82.6,40.6),(89.4,34.4),(92.9,30.2),(96,24)],[(128,82),(121,65.6),(121.2,57),(126.8,47),(130.1,38.8),(132.9,28.2),(137.1,22.9),(144.9,20.1),(152.2,21.4),(162.8,27.6),(168.3,28.7),(173,24)],[(28,66),(31.1,83.9),(29.1,93.2),(21.9,103.8),(19,110.6),(19,117.4),(22.1,122.2),(29.9,127.8),(37.8,127.6),(50.2,121.4),(57.4,122.5),(63.6,131.5),(63.4,139),(56.6,149),(54.9,156.3),(57.1,164.7),(53.6,169.3),(42.4,172.7),(33.8,172.7),(19,168)],[(95,72),(99.7,89.2),(98.8,97.7),(93.2,107.3),(92.1,113),(94.9,118),(98.9,123.7),(109,137),(101.2,149.5),(98.3,156.3),(96,168)],[(146,78),(154.6,93.6),(160.5,102.8),(169.5,115.2),(170.4,122.6),(161,132),(150.9,148.4),(144.9,156.3),(137.1,164.7),(138.4,169.8),(149.6,174.2),(158.2,174.2),(173,168)],[(109,137),(123,128.4),(128.5,124.7),(132.5,121.3),(137.1,121.8),(144.9,126.2),(150.9,128.9),(161,132)]]
N=3072; SIZE=224.; ORIGIN=-16.5; CHUNK=1024; GUTTER=8

def smooth(lo,hi,x):
    v=np.clip((x-lo)/(hi-lo),0,1);return v*v*(3-2*v)
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def main(source,out):
    t=time.perf_counter();out.mkdir(parents=True,exist_ok=True)
    files={k:source/(k+'_quilt.png') for k in ('NG01','NG02','NG06')}
    mats={k:np.asarray(Image.open(p).convert('RGB')) for k,p in files.items()}
    at8=source/'AT08_DIRECTIONAL.png'; tran=np.asarray(Image.open(at8).convert('RGB'),np.float32)[4:412,4:412]
    # AT08 NT01 left grass -> right soil; remove the endpoint color ramp so it
    # can contribute authored brush/edge structure without tint discontinuity.
    left=tran[:,:24].mean(axis=1,keepdims=True);right=tran[:,-24:].mean(axis=1,keepdims=True)
    f=np.linspace(0,1,408,dtype=np.float32)[None,:,None]; residual=tran-(left*(1-f)+right*f)
    # Use continuous nearest-segment distance; the reference routes match
    # PVE_VISUAL_TRAILS in the pinned renderer, not physical navigation.
    n=768; axis=ORIGIN+(np.arange(n,dtype=np.float32)+.5)*SIZE/n
    X,Y=np.meshgrid(axis,axis); best=np.full_like(X,1000.); mainbest=np.full_like(X,1000.); along=np.zeros_like(X)
    for rid,route in enumerate(TRAILS):
        arc=0.
        for (ax,ay),(bx,by) in zip(route,route[1:]):
            dx,dy=bx-ax,by-ay; length=(dx*dx+dy*dy)**.5
            u=np.clip(((X-ax)*dx+(Y-ay)*dy)/(length*length),0,1)
            dist=np.hypot(X-ax-u*dx,Y-ay-u*dy)
            best=np.minimum(best,dist/(1. if rid==0 else .62))
            if rid==0:
                take=dist<mainbest;along=np.where(take,arc+u*length,along);mainbest=np.minimum(mainbest,dist)
            arc+=length
    canvas=np.empty((N,N,3),np.uint8)
    for cy in range(3):
        for cx in range(3):
            px=np.arange(cx*CHUNK,(cx+1)*CHUNK,dtype=np.float32); py=np.arange(cy*CHUNK,(cy+1)*CHUNK,dtype=np.float32)
            xx,yy=np.meshgrid(ORIGIN+(px+.5)*SIZE/N,ORIGIN+(py+.5)*SIZE/N)
            coords=np.meshgrid((px+.5)*n/N-.5,(py+.5)*n/N-.5)
            coords=[coords[1],coords[0]]
            d=map_coordinates(best,coords,order=1,mode='nearest');md=map_coordinates(mainbest,coords,order=1,mode='nearest');arc=map_coordinates(along,coords,order=1,mode='nearest')
            # Calm clearings and a continuous curving route, not a per-camp medallion.
            col=np.clip(np.floor(xx*5/192),0,4);row=np.clip(np.floor(yy*4/192),0,3)
            camp=np.minimum(np.hypot(xx-np.floor((col+.5)*192/5+.5),yy-np.floor((row+.5)*48+.5)),np.hypot(xx-95,yy-72))
            macro=.5+.28*np.sin(xx*.049+1.3*np.sin(yy*.037))+.22*np.cos(yy*.056-xx*.032)
            rough=.23*np.sin(xx*.89+yy*.55)+.15*np.sin(yy*1.38-xx*.81)
            grass=smooth(.22,.72,macro)*.8+.16
            grass*=smooth(5.,17.,camp)*.72+.28
            # Broad central combat clearing; soft shape, no rectangular mask.
            arena=np.sqrt(((xx-95.5)/25)**2+((yy-95.5)/25)**2)
            grass*=.33+.67*smooth(.45,1.65,arena)
            path=1-smooth(1.25,4.2,d+rough)
            grass*=1-path
            gravel=.20*path+.20*(1-grass)*smooth(.28,.83,.5+.5*np.sin(xx*.16+yy*.12))
            bake_tiles={k:bake(v,cx,cy,True,True)[GUTTER:-GUTTER,GUTTER:-GUTTER].astype(np.float32) for k,v in mats.items()}
            color=bake_tiles['NG01']*(1-grass[...,None])+bake_tiles['NG02']*grass[...,None]
            color=color*(1-gravel[...,None])+bake_tiles['NG06']*gravel[...,None]
            # Use actual AT08 in a narrow main-route shoulder, tangent repeats
            # along arclength only. No across-material wrapping; bounded residual.
            transverse=np.clip((4.2-(md+rough))/(4.2-1.25),0,1)
            tu=transverse*407; tv=np.mod(arc*44,408)
            band=np.sin(np.pi*transverse)**2*(1-smooth(.9,2.0,np.abs(d-md)))
            rr=np.stack([map_coordinates(residual[:,:,c],[tv,tu],order=1,mode='grid-wrap') for c in range(3)],axis=-1)
            color+=np.clip(rr,-18,18)*band[...,None]*.42
            canvas[cy*CHUNK:(cy+1)*CHUNK,cx*CHUNK:(cx+1)*CHUNK]=np.clip(np.rint(color),0,255).astype(np.uint8)
    p=out/'R02_natural_baked.webp';Image.fromarray(canvas).save(p,lossless=True,method=4)
    im=Image.fromarray(canvas);im.resize((1024,1024),Image.Resampling.LANCZOS).save(out/'R02_offline_overview.jpg',quality=94)
    # Exact crop (not actual Godot view) of the central encounter floor.
    im.crop((1160,1160,1912,1912)).save(out/'R02_offline_detail.png')
    rec={'scope':'offline world-coordinate material only, not Godot runtime','size':[N,N],'world_origin':[ORIGIN,ORIGIN],'world_extent':[SIZE,SIZE],'source_sha256':{**{k:sha(v) for k,v in files.items()},'AT08':sha(at8)},'output_sha256':sha(p),'output_bytes':p.stat().st_size,'bake':'PXT08 R3 variance cap + preserve direction, 3x3 contiguous chunks, AT08 NT01 bounded tangent residual','seconds':round(time.perf_counter()-t,2),'routes':'PVE_VISUAL_TRAILS pinned e18bb9cf; view only','r01':'unchanged'}
    (out/'R02_natural_bake.json').write_text(json.dumps(rec,indent=2)+'\n');print(json.dumps(rec))
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--source',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args();main(a.source,a.out)
