
import os, math, json
from functools import lru_cache
from pathlib import Path
import numpy as np, cv2
from PIL import Image
R=Path(__file__).parent
ACT=Path(os.environ.get("F03_ACTOR_DIR",str(R/'actor_frames')))
ANCH=Path(os.environ.get("F03_ANCHORS",str(R/'anchors.json')))
BG=Path(os.environ.get("F03_BG",str(R/'ground.jpg')))
cv2.setNumThreads(2)
W,H=640,400; X0,Y0=320,170
Y,X=np.mgrid[Y0:Y0+H,X0:X0+W].astype('float32')
def sat(x):return np.clip(x,0,1)
def sm(a,b,x):
    q=sat((x-a)/(b-a));return q*q*(3-2*q)
def env(t,a,b,c,d):return float(sm(a,b,t)*(1-sm(c,d,t)))
def linear(x):return np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4)
def srgb(x):return np.where(x<=.0031308,12.92*x,1.055*np.maximum(x,0)**(1/2.4)-.055)
@lru_cache(maxsize=64)
def atlas(n,i):
    a=np.fromfile(R/f'atlas_{n:02d}.rgb',np.uint8).reshape(1280,1280,3)
    y,x=divmod(i,4)
    p=a[y*320:y*320+320,x*320:x*320+320].max(2).astype('float32')/255
    return p
# A warped artist pigment provides microstructure; analytic flow field controls advection.
# Broad low-density coverage and independent high-energy filaments never form a solid blade.
pig=atlas(5,5)
pig=cv2.GaussianBlur(pig,(0,0),.65)
# use the real texture intensity as a periodic, directional density perturbation
tex=cv2.resize(pig,(256,256))
def texture(u,v,t):
    xx=((u*230-t*185)%255).astype('float32')
    yy=((v*96+128+12*np.sin(u*11-t*9))%255).astype('float32')
    return cv2.remap(tex,xx,yy,cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)

# Directionally advected density field with depth slabs. Texture channels control
# broad density, curl/fold, erosion. Original pigment supplies crest accents.
noise_tex=cv2.imread(str(R/'qi_density_flow.png'),cv2.IMREAD_UNCHANGED).astype('float32')[:,:,::-1]/65535
def fld(p,q,w,t,amp=1,bend=0,phase=0,short=0):
    d=np.asarray(q)-p;L=max(1,np.linalg.norm(d));d=d/L
    # Evaluate only the affected rectangle for performance.
    pad=4*w+abs(bend)+12
    x0=max(0,int(min(p[0],q[0])-pad-X0));x1=min(W,int(max(p[0],q[0])+pad-X0)+1)
    y0=max(0,int(min(p[1],q[1])-pad-Y0));y1=min(H,int(max(p[1],q[1])+pad-Y0)+1)
    G=np.zeros((H,W),np.float32);E=G.copy()
    if x1<=x0 or y1<=y0:return G,E
    xx=X[y0:y1,x0:x1];yy=Y[y0:y1,x0:x1]
    ax=((xx-p[0])*d[0]+(yy-p[1])*d[1])/L
    lat=(-(xx-p[0])*d[1]+(yy-p[1])*d[0])
    u=sat(ax);clock=t*3.9+phase*.17
    # broad shoulder, trailing breakup, asymmetric tapered leading pressure.
    envelope=sm(-.07,.19,ax)*(1-sm(.78,1.09,ax))
    width=w*(.19+.81*np.sin(np.pi*(.10+.88*u))**.90)*(1+.13*np.sin(19*u-clock*5))
    center=bend*np.sin(np.pi*u)+w*.12*np.sin(u*12-clock*4)*np.sin(np.pi*u)
    v=(lat-center)/np.maximum(width,1.)
    density=np.zeros_like(u);radiance=density.copy()
    # pseudo-volume integration across five depth slices.
    for z in [-.82,-.43,0.,.43,.82]:
        U=(u*190-clock*47+z*35+phase*9)%256
        V=((v*.50+.5)*150+z*38+10*np.sin(u*11-clock*3))%256
        nt=cv2.remap(noise_tex,U.astype('float32'),V.astype('float32'),cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)
        twist=5.3*u-clock*2.4+z*2.5+nt[:,:,1]*2.0
        warp=.23*np.sin(twist)+.16*(nt[:,:,1]-.5)+.13*z
        r2=((v-warp)/(1.07+.20*np.sin(twist)))**2+z*z
        erosion=sm(.20,.57,nt[:,:,2]+.18*envelope)
        # irregular lobes with a soft density boundary, not a ribbon mesh.
        cloud=sm(1.12,.23,r2)*envelope*(.22+.78*nt[:,:,0])*erosion
        fold=sm(.24,.66,nt[:,:,0]+.16*np.sin(twist))*sm(1.0,.05,r2)
        density+=cloud*.34
        radiance+=cloud*(.10+.78*fold)*.29
    # Concentrated moving energy knots and diffuse inner glow; no drawn filaments.
    inner=np.exp(-((v-.23*np.sin(u*9-clock*4)-.14)/.24)**2)*envelope
    N=cv2.remap(noise_tex,(u*230-clock*68).astype('float32')%256,((v+1)*100+phase*12).astype('float32')%256,cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)[:,:,0]
    radiance+=inner*(.07+.48*sm(.25,.77,N))*.48
    # subtle ridged source pigment, not independent line geometry.
    pat=texture(u,v,t+phase*.14)
    radiance+=density*sm(.025,.40,pat)*.39
    G[y0:y1,x0:x1]=density*amp
    E[y0:y1,x0:x1]=radiance*amp
    return G,E
def sprite(n,i,center,wh,angle=0):
    a=atlas(n,i);w,h=wh
    # crop source pigment bounds for artist-authored contact / spark texture
    ys,xs=np.nonzero(a>.018)
    if len(xs):a=a[max(0,ys.min()-4):ys.max()+5,max(0,xs.min()-4):xs.max()+5]
    co,si=np.cos(angle),np.sin(angle)
    xx=(X-center[0])*co+(Y-center[1])*si; yy=-(X-center[0])*si+(Y-center[1])*co
    return cv2.remap(a,((xx/w+.5)*(a.shape[1]-1)).astype('float32'),((yy/h+.5)*(a.shape[0]-1)).astype('float32'),cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT)
def ring(center,rx,ry,angle,th,amp):
    co,si=np.cos(angle),np.sin(angle)
    xx=(X-center[0])*co+(Y-center[1])*si;yy=-(X-center[0])*si+(Y-center[1])*co
    rr=np.sqrt((xx/max(rx,1))**2+(yy/max(ry,1))**2)
    theta=np.arctan2(yy/ry,xx/rx)
    gap=.55+.45*np.sin(theta*3+rx*.08)**2
    return np.exp(-((rr-1)/max(.025,th/max(rx,1)))**2)*gap*amp
def acc(g,e,gg,ee):
    g+=gg;e+=ee
def fields(i,aa):
    t=i/60.;a=aa[i];p=np.array(a['grip']);tip=np.array(a['tip']);body=np.array(a['bodyA']);B=np.array(a['bodyB'])
    d=B-p;d=d/max(1,np.linalg.norm(d));v=np.array([-d[1],d[0]]);ang=math.atan2(d[1],d[0])
    rear=np.zeros((H,W),np.float32);re=rear.copy();front=rear.copy();fe=rear.copy()
    charge=env(t,.085,.19,.29,.38)
    if charge:
        # convergent curved streamlets around hand, not a flat aura disk.
        for j in range(3):
            s=p-d*(52+j*13)+v*(j-1)*27
            g,e=fld(s,tip+d*9,9+j*2,t,charge*(.65-j*.1),bend=(j-1)*19,phase=j*2)
            acc(rear,re,g,e)
        f=sprite(16,1,tip,(28,28))
        acc(front,fe,f*.18*charge,f*.55*charge)
    mov=env(t,.18,.28,.47,.67)
    if mov:
        prev=np.array(aa[max(0,i-12)]['bodyA'])
        if np.linalg.norm(body-prev)>2:
            for j in range(2):
                start=prev-d*(12+14*j)+v*(j-.5)*8
                end=body-d*8+v*(j-.5)*6
                g,e=fld(start,end,13+5*j,t,mov*(.82-j*.35),bend=(j-.5)*12,phase=j*2)
                acc(rear,re,g,e)
    # release grows from actual hand and blade direction, then a connected stream dissipates.
    power=env(t,.29,.38,.495,.68)
    if power:
        h=float(sm(.29,.48,t));head=p+(B-p)*h+d*(14+18*h)
        origin=p-d*(9+12*h)
        g,e=fld(origin,head,17+4*h,t,power*1.85,bend=5,phase=1.3)
        acc(front,fe,g,e)
        # the original crescent texture, naturally curved, as one small edge near blade only.
        f=sprite(6,min(15,8+int(7*h)),(p+head)*.5,(55+50*h,30+10*h),ang-.50)
        acc(front,fe,f*.12*power,f*.48*power)
    age=t-.48
    if 0<=age<.43:
        hit=np.array(aa[29]['bodyB']);imp=env(age,-.01,.025,.06,.20)
        f=1-math.exp(-9*age)
        core=sprite(16,4+min(3,int(age*26)),hit,(38+28*f,39+28*f),ang)
        acc(front,fe,core*.48*imp,core*1.16*imp)
        for j in range(5):
            theta=ang+(j-2)*.42
            direction=np.array([math.cos(theta),math.sin(theta)])
            end=hit+direction*(24+77*f)
            g,e=fld(hit-direction*9,end,6+3*(j%2),t,env(age,0,.026,.065,.29)*(.80 if j==2 else .45),bend=(j-2)*5,phase=j*1.2)
            acc(front,fe,g,e)
        shock=ring(hit,12+68*f,7+22*f,ang,.9+1.4*f,env(age,0,.035,.075,.30)*.52)
        acc(rear,re,shock*.8,shock*.55)
        sparks=sprite(14,8+min(7,int(age*22)),hit+d*12,(40+106*f,44+67*f),ang)
        acc(front,fe,sparks*.3*env(age,0,.03,.10,.34),sparks*.87*env(age,0,.03,.10,.34))
        rng=np.random.default_rng(477)
        for j in range(15):
            theta=ang+rng.uniform(-1.65,1.65)
            direction=np.array([math.cos(theta),math.sin(theta)])
            life=rng.uniform(.13,.4);speed=rng.uniform(60,180)
            if age>=life:continue
            pos=hit+direction*speed*age+np.array([0,80*age**2])
            g,e=fld(pos-direction*(5+9*(1-age/life)),pos,1.4,t,(1-age/life)*.7,phase=j)
            acc(front,fe,g,e)
    return rear,re,front,fe
def material(g,e):
    # F19-style form-local coverage, selective emission and bounded shoulder.
    alpha=sat(1-np.exp(-g*1.12))
    c=sm(.03,.9,g)
    body=np.stack([.003+.014*c,.027+.12*c,.095+.30*c],-1)
    em=np.maximum(e,0)
    tint=np.stack([.14+.63*sm(.2,1.5,em),.55+.40*sm(.2,1.5,em),.92+.08*sm(.2,1.5,em)],-1)
    light=tint*em[...,None]*.78
    for sig,weight in [(1.2,.10),(3.8,.07),(9,.035)]:
        light+=cv2.GaussianBlur(light,(0,0),sig)*weight
    return body,alpha,light
def add(base,g,e):
    body,a,l=material(g,e)
    x=base*(1-a[...,None])+body*a[...,None]
    # compress only added radiance: avoid whitening the terrain
    return x+(1-x)*(1-np.exp(-l*1.35))
def layer(g,e):
    body,a,l=material(g,e)
    # energy-bearing straight RGBA representation + separate linear emission
    aa=sat(1-(1-a)*np.exp(-l.max(2)))
    rgb=(body*a[...,None]+l)/(np.maximum(aa[...,None],1e-5))
    return Image.fromarray(np.uint8(sat(np.dstack([srgb(sat(rgb)),aa]))*255)),np.uint16(sat(l.max(2))*65535)
def frame(i,aa,bg,actor=True):
    g,e,f,k=fields(i,aa)
    out=linear(np.array(bg,dtype='float32')/255.)
    b=out[Y0:Y0+H,X0:X0+W]
    b[:]=add(b,g,e)
    if actor:
        a=np.array(Image.open(ACT/f'{i:04d}.png').convert('RGBA'),dtype='float32')/255
        a=a[Y0:Y0+H,X0:X0+W]
        # ghost poses retain the actual source matte and form-local tint, not an opaque clone.
        t=i/60;op=env(t,.24,.32,.43,.59)
        if op:
            for lag,m in [(10,.13),(6,.22)]:
                gh=np.array(Image.open(ACT/f'{max(0,i-lag):04d}.png').convert('RGBA'),dtype='float32')/255
                gh=gh[Y0:Y0+H,X0:X0+W]
                x=np.array(aa[max(0,i-lag)]['A'])
                mask=((X-x[0])**2/48**2+(Y-(x[1]-52))**2/75**2)<1
                a0=gh[:,:,3]*m*op*mask
                b[:]=b*(1-a0[...,None])+np.array([.035,.34,.63])*a0[...,None]
        b[:]=b*(1-a[:,:,3:])+linear(a[:,:,:3])*a[:,:,3:]
    b[:]=add(b,f,k)
    return Image.fromarray(np.uint8(sat(srgb(out))*255)),(g,e,f,k)
if __name__=="__main__":
    import sys
    aa=json.loads(ANCH.read_text())
    bg=Image.open(BG).convert('RGB').resize((1280,720))
    frames=R/'frames';frames.mkdir(exist_ok=True)
    indices=list(map(int,sys.argv[1:])) or range(72)
    for i in indices:
        im,ff=frame(i,aa,bg)
        im.save(frames/f'{i:04d}.png')
        if i in [18,24,28,31,36,43]:
            for tag,g,e in [('rear',ff[0],ff[1]),('front',ff[2],ff[3])]:
                rgba,em=layer(g,e);rgba.save(R/f'{i:04d}_{tag}_rgba.png')
                cv2.imwrite(str(R/f'{i:04d}_{tag}_em16.png'),em)
