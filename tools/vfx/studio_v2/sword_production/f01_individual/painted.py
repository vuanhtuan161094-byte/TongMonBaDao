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
    # Preserve the painted contrast, but make the low-luminance face pale
    # champagne and cool ivory, rather than opaque brown. Alpha carries the
    # actual coverage independently of the color grade.
    t=sat((lum-.18)/.82)**.74
    cold=np.array([.49,.34,.17]);warm=np.array([.98,.81,.49]);hot=np.array([1.,.997,.963])
    x=sat(t*1.64)[...,None];z=sat((t-.48)/.52)[...,None]
    rgb=(cold*(1-x)+warm*x)*(1-z)+hot*z
    alpha=sat(a[...,3]*opacity*(.64+.36*t))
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
def strip(u,v):
    return metal(sample(BRUSH,sat(u),sat(v)))
def gauss(v,w):return np.exp(-np.square(v/np.maximum(w,.001)))
def rgba(rgb,a):
    return np.dstack((np.broadcast_to(np.asarray(rgb,dtype=np.float32),(*a.shape,3)),sat(a)))
def lip(u,v,weight,phase=0):
    # Thin, directional, irregularly bright lip. Sample the original brush
    # along its ridge so the high-frequency painted detail remains intact.
    brush=strip(sat(u+.014*np.sin(15*u+phase)),.76+.16*np.sin(np.pi*u+phase))
    light=.73+.27*brush[...,3]
    return rgba((1.,.984,.90),weight*light)
def colored_strip(u,v,alpha,shift=0):
    # The long interior folds follow one material coordinate; they never
    # duplicate the silhouette of the old blade-bearing artwork.
    tex=strip(sat(u+.018*np.sin(9*u+shift)),sat(v+.025*np.sin(12*u+shift)*np.sin(np.pi*sat(v))))
    tex[...,3]*=alpha
    return tex
def placed(a,x,y,w,h,cx=0,cy=0,opacity=1):
    return metal(sample(a,(x-cx)/w+.5,(y-cy)/h+.5),opacity)
def painted(shape,k,x,y,d,taper,end,base):
    u=sat((x+.94)/1.88)
    if shape=="COAT":
        # Three *different* layers around the retained physical blade.
        # Outer translucent silk shell, warm inner qi, and broken ivory edge.
        # The center remains transparent enough to read the actual sword.
        axis=.034*np.sin(5*u)+.019*np.sin(11*u)
        width=.07+.38*taper*(.88+.12*np.sin(8*u+.3))
        v=(y-axis)/width;av=np.abs(v)
        if k==0:
            a=colored_strip(u,.5+.47*v,end*taper*smooth(1.24,.77,av)*(.34+.40*gauss(av-.71,.24)))
            a[...,3]*=.78+.22*np.sin(12*u+1.4*v)**2
            return a
        if k==1:
            ridge=gauss(v-.77,.10)+.66*gauss(v+.76,.13)
            broad=.22*gauss(av-.75,.27)
            return lip(u,v,end*taper*(.86*ridge+broad),.4)
        a=colored_strip(u,.5+.30*v,end*taper*.62*gauss(v-.21*np.sin(11*u),.30),1.1)
        # Negative space in the center shows the sword, not a glowing bar.
        a[...,3]*=.62+.38*np.sin(8*u+v)**2
        return a
    if shape=="RIBBON":
        # One irregularly pitched helix. Perspective broadens the front
        # face, narrows its edge-on sections, and shades the rear face.
        # Independent shell/face/lip layers share the same centerline.
        phase=2*np.pi*(.92*u+.23*u*u+.075)+.20*np.sin(5*u)
        env=taper*(.80+.20*np.sin(np.pi*u))
        phase0=phase+(np.pi if k==1 else 0)
        z=np.cos(phase0)
        center=.47*env*np.sin(phase0)+.025*np.sin(11*u)*env
        width=.060+.165*env*(.44+.56*np.abs(z))
        v=(y-center)/width
        front=smooth(-.48,.50,z)
        if k==2:
            # Front lip only; the rear face is a dark transparent ribbon,
            # not a second equal luminous sine stroke.
            ridge=gauss(v-.66,.115)
            inner=.30*gauss(v-.32,.25)
            return lip(u,v,end*env*(.82*ridge+inner)*(.18+.82*front),1.0)
        alpha=end*env*smooth(1.18,.77,np.abs(v))*(.19+.81*front)
        a=colored_strip(u,.5+.47*v,alpha*(.99 if k==0 else .74),.8+k)
        shade=(.75+.25*front)[...,None]
        a[...,:3]*=shade
        a[...,3]*=.76+.24*np.sin(9*u+v*2.1)**2
        return a
    if shape=="CUT":
        # Thick curved leading sheet with actual source-painted interior
        # and two peeled veils. Separation is in local cross section, not
        # an arbitrary overlapping cloud. Ends taper asymmetrically.
        width=.085+.48*taper*(1.03-.21*u)
        if k==0:
            v=(d+width)/(width+.018)
            cover=smooth(-.02,.14,v)*smooth(1.045,.90,v)
            a=colored_strip(u,v,end*taper*cover*(.67+.26*gauss(v-.76,.23)),.0)
            # Longitudinal highlights on the liquid face keep it distinct
            # from the outer translucent wash.
            lum=gauss(v-(.61+.045*np.sin(13*u)),.10)
            a[...,:3]=sat(a[...,:3]+lum[...,None]*np.array([.08,.12,.18]))
            return a
        if k==1:
            v=(d+width*1.32)/(width*.96)
            cover=smooth(.0,.21,v)*smooth(1.07,.75,v)
            return colored_strip(u,v,end*taper*cover*.49,1.2)
        v=(d+width*1.65)/(width*.88)
        cover=smooth(.03,.28,v)*smooth(1.0,.67,v)
        a=colored_strip(u,v,end*taper*cover*.29,2.3)
        a[...,3]*=.65+.35*np.sin(17*u+3*v)**2
        return a
    if shape=="EDGE":
        # The edge follows the *same* curve, with a white cutting lip
        # and a narrower trailing crest. It is not a separate strike.
        if k==0:
            ridge=gauss(d-.003,.011+.014*taper)
            rim=.30*gauss(d+.015,.036+.010*taper)
            return lip(u,d,end*(.98*ridge+rim),0)
        if k==1:
            a=base.copy()
            a[...,3]*=.64
            a[...,:3]=np.clip(a[...,:3]*np.array([1.0,1.04,1.13]),0,1)
            return a
        local=gauss(u-.71,.16)*gauss(d-.003,.017+.012*taper)
        return lip(u,d,end*local*.89,.9)
    if shape=="SEAL":
        if k==0:
            # Keep the exact source-derived ring but remove the muddy
            # interior: alpha is biased to its elliptical perimeter.
            a=placed(RING,x,y,1.80,.92,0,.035,.83)
            rad=np.hypot(x/.82,(y-.035)/.37)
            a[...,3]*=.22+.78*gauss(rad-.89,.28)
            return a
        a=base.copy();a[...,3]*=.90 if k==1 else .83
        a[...,:3]=sat(a[...,:3]*np.array([1.,1.03,1.12]))
        return a
    if shape=="GATHER":
        if k==0:
            a=placed(CHARGE,x,y,1.75,1.52,0,.015,.82)
            # Outer source flow is translucent; central vein brighter.
            a[...,3]*=.78+.22*gauss(x,.21)
            return a
        if k==1:
            a=placed(CHARGE,x,y,1.19,1.03,0,.01,.91)
            lum=.27*a[...,0]+.53*a[...,1]+.20*a[...,2]
            a[...,3]*=smooth(.64,.95,lum)
            return a
        # Native moving motes provide the actual inward flight.
        return base
    if shape=="CONTACT":
        if k==0:
            a=placed(CONTACT,x,y,1.62,1.46,0,.03,.79)
            return a
        if k==1:
            a=placed(CONTACT,x,y,1.12,1.01,0,.035,.95)
            lum=.26*a[...,0]+.54*a[...,1]+.20*a[...,2]
            a[...,3]*=smooth(.68,.96,lum)
            return a
        return base
    if shape=="DECAY":
        # A peeling piece of the actual stroke, plus separate native
        # debris. The painted residue never produces a fresh impact.
        width=.085+.48*taper*(1.03-.21*u)
        v=(d+width*1.23)/(width*.98)
        patches=smooth(.38,.85,.5+.5*np.sin(29*u+7*d+1.2*k))
        cover=smooth(.0,.20,v)*smooth(1.03,.79,v)
        a=colored_strip(u,v,end*taper*cover*patches*(.58 if k==0 else .33),2+k)
        return a
    return base
