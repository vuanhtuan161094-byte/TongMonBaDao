from pathlib import Path
import numpy as np, cv2
N=512
w=Path(__file__).parent
def cell(n,i):
    a=np.fromfile(w/f'atlas_{n:02d}.rgb',np.uint8).reshape(1280,1280,3)
    y,x=divmod(i,4)
    return a[y*320:y*320+320,x*320:x*320+320].max(2).astype(np.float32)/255
def make_crescent(i):
    a=cell(6,i)
    return cv2.resize(a,(N,N),interpolation=cv2.INTER_CUBIC).clip(0,1)
def maps(p,style):
    p=np.clip(p,0,1)
    wide=cv2.GaussianBlur(p,(0,0),7 if style=='fan' else 10)
    local=cv2.GaussianBlur(p,(0,0),2.2)
    support=np.clip((wide**.65)*.7+(local**.85)*.55,0,1)
    ridge=np.clip(p*.92+local*.23,0,1)
    return support,ridge
def focus2(i):
    a=cell(6,i)
    rot=cv2.getRotationMatrix2D((160,160),-42,1.)
    # rotate the source slash from lower-left / upper-right to a horizontal direction
    b=cv2.warpAffine(a,rot,(320,320),flags=cv2.INTER_CUBIC).clip(0,1)
    yy,xx=np.mgrid[:320,:320].astype(np.float32)
    weights=b**1.8
    good=weights.sum(0)>.08
    ids=np.flatnonzero(good)
    center=(yy*weights).sum(0)/(weights.sum(0)+1e-6)
    center=np.interp(np.arange(320),ids,center[ids]).astype(np.float32)
    center=cv2.GaussianBlur(center[None,:],(0,0),6)[0]
    u,v=np.meshgrid(np.linspace(ids[0]-5,ids[-1]+5,N,dtype=np.float32),np.linspace(-108,108,N,dtype=np.float32))
    cy=np.interp(u,np.arange(320),center).astype(np.float32)
    uu=(u-u.min())/(u.max()-u.min())
    taper=.20+.80*np.sin(np.pi*(.10+.88*uu))**.6
    p=cv2.remap(b,u,cy+v/taper,cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT)
    return np.clip(p,0,1)

for kind,fn in [('fan',make_crescent),('focus',focus2)]:
    layers=[np.stack(maps(fn(i),kind),-1) for i in range(16)]
    np.savez_compressed(w/f'{kind}_pigment.npz',maps=np.array(layers,dtype=np.float16))

def make_focus(i):
    a=cell(5,i)
    yy,xx=np.mgrid[0:320,0:320].astype(np.float32)
    weight=a**1.6
    cent=(yy*weight).sum(0)/(weight.sum(0)+1e-5)
    good=weight.sum(0)>.07
    cent=np.interp(np.arange(320),np.flatnonzero(good),cent[good])
    cent=cv2.GaussianBlur(cent.astype(np.float32)[None,:],(0,0),5)[0]
    u,v=np.meshgrid(np.linspace(0,319,N,dtype=np.float32),np.linspace(-94,94,N,dtype=np.float32))
    cy=np.interp(u,np.arange(320),cent).astype(np.float32)
    # Keep asymmetric streak details; compress the path without replacing the pigment.
    taper=.48+.5*np.sin(np.pi*(.08+.85*u/319))**.6
    b=cv2.remap(a,u,cy+v/taper,cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT)
    return b
def extra_maps(kind,i):
    a=focus2(i);r=make_focus((i+4)%16)
    y,x=np.mgrid[:N,:N].astype(np.float32);u=x/(N-1);v=(y/(N-1)-.5)*2
    if kind=='counter':
        # compressed leading crest with ragged asymmetric trailing breakup
        taper=.42+.58*u**.6
        z=cv2.remap(a,x,(N/2+(y-N/2)/taper).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT)
        z=z*(.38+.62*u)
        z=np.maximum(z,.22*r*(1-u))
    elif kind=='recall':
        # narrow prior-path echo, with the genuine AT05 moving ridge separated
        # from the condensed AT06 center.
        z=np.maximum(a*.65,r*.52*(.65+.35*np.sin(u*9+i*.3)**2))
        z*=np.clip(1.2-abs(v),0,1)
    else:
        # spirit-anchor release: flowing, diffuse silhouette, less solid core
        z=np.maximum(r*.68,a*.45)
        z*=.55+.45*np.maximum(0,np.sin(u*np.pi))**.6
    return np.stack(maps(z,'focus'),-1)

for kind in ['counter','recall','anchor']:
    np.savez_compressed(w/f'{kind}_pigment.npz',maps=np.array([extra_maps(kind,i) for i in range(16)],dtype=np.float16))
