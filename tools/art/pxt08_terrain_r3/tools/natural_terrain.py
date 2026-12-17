"""Offline AT07/AT08 benchmark. Independent implementation of patch quilting.
Directional transitions are never forced periodic across the material boundary.
No global blur, no generated gameplay, no runtime activation.
"""
import argparse, hashlib, json, time
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.fft import dct, idct, fft, ifft


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def cut(error):
    """Minimum-cost top-to-bottom seam through an overlap."""
    h,w=error.shape
    cost=error[0].copy(); parents=np.zeros((h,w),np.int32)
    cols=np.arange(w)
    for y in range(1,h):
        choices=np.stack([np.r_[np.inf,cost[:-1]],cost,np.r_[cost[1:],np.inf]])
        step=np.argmin(choices,axis=0)-1
        parents[y]=cols+step
        cost=error[y]+choices[step+1,cols]
    seam=np.zeros(h,np.int32); seam[-1]=np.argmin(cost)
    for y in range(h-1,0,-1): seam[y-1]=parents[y,seam[y]]
    return np.arange(w)[None,:]>=seam[:,None]


def quilt(src,size=1224,patch=112,overlap=28,seed=20261217):
    """Patch selection by overlap SSD; choose among near-best, not average.
    Exact pixel copies preserve brush marks; no rotated directional materials.
    """
    rng=np.random.default_rng(seed); stride=patch-overlap
    n=(size-patch+stride-1)//stride*stride+patch
    canvas=np.zeros((n,n,3),np.uint8)
    for y in range(0,n-patch+1,stride):
        for x in range(0,n-patch+1,stride):
            old=canvas[y:y+patch,x:x+patch]
            candidates=[src[i:i+patch,j:j+patch] for i,j in zip(rng.integers(0,src.shape[0]-patch+1,64),rng.integers(0,src.shape[1]-patch+1,64))]
            mask=np.zeros((patch,patch),bool)
            if y: mask[:overlap]=True
            if x: mask[:,:overlap]=True
            if mask.any():
                scores=np.array([np.mean((p[mask].astype(np.float32)-old[mask])**2) for p in candidates])
                eligible=np.flatnonzero(scores<=scores.min()*1.10+0.01)
                new=candidates[rng.choice(eligible)]
            else: new=candidates[0]
            err=np.sum((new.astype(np.float32)-old)**2,axis=2)
            use=np.ones((patch,patch),bool)
            if x: use[:,:overlap]&=cut(err[:,:overlap])
            if y: use[:overlap,:]&=cut(err[:overlap,:].T).T
            old[use]=new[use]
    return canvas[:size,:size]


def stats(a,lag=408):
    z=a.astype(np.float32)@np.array([.2126,.7152,.0722],np.float32)
    def corr(x,y):
        return float(np.corrcoef(x.ravel(),y.ravel())[0,1])
    return {'lag_x':round(corr(z[:,lag:],z[:,:-lag]),4),'lag_y':round(corr(z[lag:],z[:-lag]),4),
            'luma_sd':round(float(z.std()),3),'edge_mae':round(float((np.abs(np.diff(z,axis=0)).mean()+np.abs(np.diff(z,axis=1)).mean())/2),3)}


def transition(src):
    """Directional periodic-plus-smooth correction: periodic y, reflecting x.
    Correct only tangent boundary; no across-material wrapping or blur.
    Distribute boundary mismatch with a Poisson solve, rather than a column
    ramp that creates long vertical streaks.
    """
    a=src.astype(np.float64); h,w,_=a.shape
    v=np.zeros_like(a); v[0]=a[-1]-a[0];v[-1]=-v[0]
    den=2*np.cos(2*np.pi*np.arange(h)/h)[:,None]+2*np.cos(np.pi*np.arange(w)/w)[None,:]-4
    den[0,0]=1
    coeff=fft(dct(v,axis=1,type=2,norm='ortho'),axis=0)/den[:,:,None]
    coeff[0,0]=0
    smooth=idct(ifft(coeff,axis=0).real,axis=1,type=2,norm='ortho')
    return np.clip(np.rint(a-smooth),0,255).astype(np.uint8)


def main():
    p=argparse.ArgumentParser(); p.add_argument('--at07',type=Path,required=True);p.add_argument('--at08',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args()
    a.out.mkdir(parents=True,exist_ok=True)
    rows=[]; images=[]
    for id in ('NG01','NG02','NG06'):
        path=next(x for x in a.at07.glob(id+'*.png') if not x.stem.endswith('_repeat'))
        src=np.asarray(Image.open(path).convert('RGB')); assert src.shape==(408,408,3)
        old=np.tile(src,(3,3,1)); t=time.perf_counter(); new=quilt(src)
        elapsed=time.perf_counter()-t
        Image.fromarray(new).save(a.out/(id+'_quilt.png'))
        rows.append({'id':id,'source_sha256':sha(path),'repeat':stats(old),'quilt':stats(new),'seconds':round(elapsed,3)})
        images.append((id,old,new))
    master=Image.open(a.at08).convert('RGB'); assert master.size==(1254,1254)
    page=np.zeros((1248,1248,3),np.uint8); transitions=[]
    names=['grass_soil','moss_soil','soil_ochre_path','grass_path','moss_slate','gravel_path','slate_gravel','grass_moss','soil_slate']
    for i,name in enumerate(names):
        r,c=divmod(i,3); x,y=c*418+5,r*418+5
        src=np.asarray(master.crop((x,y,x+408,y+408))); new=transition(src)
        # Wrap along tangent only, edge clamp across the material boundary.
        pad=np.pad(np.pad(new,((4,4),(0,0),(0,0)),mode='wrap'),((0,0),(4,4),(0,0)),mode='edge')
        page[r*416:(r+1)*416,c*416:(c+1)*416]=pad
        def seam(q): return round(float(np.abs(q[-1].astype(float)-q[0]).mean()),3)
        def transverse(q): return round(float(np.abs(q[:,-1].astype(float)-q[:,0]).mean()),3)
        transitions.append({'id':f'NT{i+1:02d}_{name}','rect':[c*416+4,r*416+4,408,408],'tangent_y_before':seam(src),'tangent_y_after':seam(new),'transverse_x_before':transverse(src),'transverse_x_after':transverse(new)})
    outpage=a.out/'AT08_DIRECTIONAL.png';Image.fromarray(page).save(outpage)
    # Show actual 3x3 baseline vs synthesized raster; presentation resampling only.
    sheet=Image.new('RGB',(1024,3*540),(25,29,32)); draw=ImageDraw.Draw(sheet); font=ImageFont.truetype('DejaVuSans.ttf',18)
    for i,(id,old,new) in enumerate(images):
        y=i*540;draw.text((6,y+5),id+' | repeat',font=font,fill='white');draw.text((518,y+5),id+' | min-cut quilting',font=font,fill='white')
        sheet.paste(Image.fromarray(old).resize((512,512)),(0,y+28));sheet.paste(Image.fromarray(new).resize((512,512)),(512,y+28))
    sheet.save(a.out/'AT07_QUILT_COMPARE.jpg',quality=94)
    receipt={'scope':'offline real source benchmark; not Godot render','source_at08_sha256':sha(a.at08),'at08_page_sha256':sha(outpage),'at08_entries':transitions,'at07':rows,'method':'minimum-cost overlap cut, deterministic seed; AT08 mixed-boundary Poisson tangent only; no global blur','status':'candidate'}
    (a.out/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n');print(json.dumps(receipt,indent=2))

if __name__=='__main__':main()
