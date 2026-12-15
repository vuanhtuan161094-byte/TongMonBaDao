"""Reproject original painted energy material; no sword creation or replacement.
The two source atlases are immutable, exact historical Git blobs.
"""
from pathlib import Path
import numpy as np
from PIL import Image
import subprocess
ROOT=Path(__file__).resolve().parents[5]
SRC=ROOT/"godot/labs/combat_lab/sword_batch6_20261124/source"
BLOBS={"05":"dc2d24afe23b14cc3df4289a42d526b5ebaa3f68","08":"3e9bc90d21f0b0e08531d894d5c0dd071bd3dc07"}
ATLAS={}
for k,sha in BLOBS.items():
    path=SRC/("sword_"+k+"_24f.png")
    assert subprocess.check_output(["git","hash-object",str(path)],text=True).strip()==sha
    ATLAS[k]=Image.open(path).convert("RGBA")
def sat(v):return np.clip(v,0,1)
def smooth(a,b,v):
    t=sat((v-a)/(b-a));return t*t*(3-2*t)
def cell(k,i):
    im=ATLAS[k];w,h=im.width//4,im.height//6
    return np.asarray(im.crop((i%4*w,i//4*h,(i%4+1)*w,(i//4+1)*h)),dtype=np.float32)/255
def crop(a):
    ys,xs=np.where(a[...,3]>.05);assert len(xs)>20
    return a[max(0,ys.min()-3):min(a.shape[0],ys.max()+4),max(0,xs.min()-3):min(a.shape[1],xs.max()+4)].copy()
def sample(a,u,v):
    h,w=a.shape[:2];valid=(u>=0)&(u<=1)&(v>=0)&(v<=1)
    xx=sat(u)*(w-1);yy=sat(v)*(h-1);ix=xx.astype(np.int32);iy=yy.astype(np.int32)
    jx=np.minimum(ix+1,w-1);jy=np.minimum(iy+1,h-1)
    tx=(xx-ix)[...,None];ty=(yy-iy)[...,None]
    b=(a[iy,ix]*(1-tx)+a[iy,jx]*tx)*(1-ty)+(a[jy,ix]*(1-tx)+a[jy,jx]*tx)*ty
    b[...,3]*=valid
    return b
def metal(a,opacity=1):
    lum=sat(.10*a[...,0]+.70*a[...,1]+.20*a[...,2])
    t=sat((lum-.22)/.78)**.83
    cold=np.array([.32,.20,.09]);warm=np.array([.91,.68,.34]);hot=np.array([1.,.995,.94])
    x=sat(t*1.50)[...,None];z=sat((t-.66)/.34)[...,None]
    rgb=(cold*(1-x)+warm*x)*(1-z)+hot*z
    alpha=sat(a[...,3]*opacity*(.55+.45*t))
    return np.dstack((rgb,alpha))
def blend(a,b):
    A=a[...,3:4];B=b[...,3:4];alpha=B+A*(1-B)
    rgb=(b[...,:3]*B+a[...,:3]*A*(1-B))/np.maximum(alpha,1e-6)
    return np.concatenate((sat(rgb),sat(alpha)),axis=-1)
# The horizontal sword in source 08 is above this selected lower wave.
# Preserve only the translucent painted wake below the blade band.
WAVE=cell("08",12);yy=np.linspace(0,1,WAVE.shape[0],dtype=np.float32)[:,None]
WAVE[...,3]*=smooth(.545,.595,yy);WAVE=crop(WAVE)
# Flatten each painted wave column into a continuous local cross-section.
# Source variation and highlights survive deformation along the new cut.
H,W=WAVE.shape[:2];lo=np.zeros(W);hi=np.zeros(W)
for i in range(W):
    js=np.where(WAVE[:,i,3]>.055)[0]
    lo[i]=js[0] if len(js) else H*.45
    hi[i]=js[-1] if len(js) else H*.55
uu,vv=np.meshgrid(np.linspace(0,1,512),np.linspace(0,1,256))
lx=np.interp(uu*(W-1),np.arange(W),lo)
hx=np.interp(uu*(W-1),np.arange(W),hi)
BRUSH=sample(WAVE,uu,(lx+(hx-lx)*vv)/(H-1))
# No sword-bearing cels used for ring, charge, contact or residue.
CHARGE=crop(cell("05",3))
RING=cell("05",2);yy=np.linspace(0,1,RING.shape[0])[:,None]
RING[...,3]*=smooth(.54,.60,yy);RING=crop(RING)
CONTACT=crop(cell("05",18));DECAY=crop(cell("05",21))
def strip(u,v):return metal(sample(BRUSH,sat(u),sat(v)))
def placed(a,x,y,w,h,cx=0,cy=0,opacity=1):
    return metal(sample(a,(x-cx)/w+.5,(y-cy)/h+.5),opacity)
def painted(shape,k,x,y,d,taper,end,base):
    u=sat((x+.94)/1.88)
    if shape=="COAT":
        w=.055+.26*taper;v=(y-.022*np.sin(5*x))/w
        a=strip(u,.50+.47*v)
        a[...,3]*=end*taper*smooth(1.20,.68,np.abs(v))*(.88 if k==0 else .64)
        if k==1:
            a[...,3]*=np.exp(-((np.abs(v)-.76)/.22)**2)
        elif k==2:
            a[...,3]*=np.exp(-((v-.28*np.sin(11*x))/.38)**2)*.63
        return a
    if shape=="RIBBON":
        phase=2*np.pi*(1.18*u+.08)
        z=np.cos(phase);center=.35*taper*np.sin(phase+(np.pi if k==1 else 0))
        if k==2:center+=.035*taper
        w=.065+.10*taper*(.70+.30*np.abs(z))
        v=(y-center)/w
        a=strip(u,.50+.46*v)
        a[...,3]*=end*taper*smooth(1.20,.70,np.abs(v))*(.30+.70*smooth(-.65,.6,z if k!=1 else -z))
        if k==2:a[...,3]*=np.exp(-((v-.45)/.23)**2)
        return a
    if shape=="CUT":
        width=.08+.43*taper
        # Bright leading face and lower-opacity painted wake share the arc.
        v=(d+width)/(width+.02)
        if k==1:v=(d+width*1.35)/(width*1.18)
        if k==2:v=(d+width*1.62)/(width*1.12)
        a=strip(u,v)
        coverage=smooth(-.06,.11,v)*smooth(1.08,.84,v)
        a[...,3]*=end*taper*coverage*[.94,.64,.40][k]
        return a
    if shape=="EDGE":
        a=base.copy()
        brush=strip(u,.73+.22*np.sin(np.pi*u))
        a[...,3]*=.60+.40*brush[...,3]
        return a
    if shape=="SEAL":
        if k==0:
            a=placed(RING,x,y,1.80,.92,0,.035,.88)
            return a
        # Thin metallic detail remains separate from original painted body.
        a=base.copy();a[...,3]*=.84 if k==1 else .74
        return a
    if shape=="GATHER":
        if k==0:return placed(CHARGE,x,y,1.64,1.47,0,.02,.86)
        if k==1:
            a=placed(CHARGE,x,y,1.25,1.10,0,.02,.82)
            a[...,3]*=smooth(.45,.88,a[...,0])
            return a
        return base
    if shape=="CONTACT":
        if k==0:return placed(CONTACT,x,y,1.62,1.46,0,.03,.82)
        if k==1:
            a=placed(CONTACT,x,y,1.22,1.12,0,.03,.88)
            a[...,3]*=smooth(.55,.94,a[...,0])
            return a
        return base
    if shape=="DECAY":
        a=placed(DECAY,x,y,1.70,1.30,0,.02,.79 if k==0 else .48)
        if k==1:a[...,3]*=.42+.58*np.sin(16*x+5*y)**2
        return a
    return base
